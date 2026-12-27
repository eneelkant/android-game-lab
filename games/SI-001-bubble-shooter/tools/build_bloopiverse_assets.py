#!/usr/bin/env python3
"""Rebuild Bloopiverse visual assets for SI-001 Bloop Pop.

Requires: Pillow, and official character reference JPGs.
Re-run after updating refs; preserves Phaser atlas frame *names*.
"""
from __future__ import annotations

import json
import math
import os
import random
import shutil
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = Path(__file__).resolve().parents[1]
ASSETS = ROOT / "Android Studio Code/app/src/main/assets/assets"
CHAR_DIR = ASSETS / "bloopiverse"
STORE = ROOT / "store-assets"
REFS = Path(os.environ.get(
    "BLOOPIVERSE_REFS",
    "/home/ubuntu/.cursor/projects/workspace/assets",
))
SHEET = REFS / "4fbe92fd-ef01-4874-97a9-3328f625318b.jpg"
GROUP = REFS / "de8c7feb-c598-4d46-9275-78d49207f4a0.jpg"

COLORS = {
    "tiko": (0x3D, 0xD6, 0xE8),
    "toko": (0xFF, 0x8A, 0x2B),
    "bloo": (0x9B, 0x5C, 0xE8),
    "momo": (0xFF, 0x6B, 0xA8),
    "zuzu": (0x8B, 0xD9, 0x3A),
}
EXTRA = {
    "b6": (0xFF, 0xD1, 0x3A),
    "b7": (0x4A, 0x8C, 0xFF),
    "b8": (0xFF, 0x4D, 0x6D),
    "b9": (0xB8, 0x6B, 0xFF),
}


def circle_mask(size: int, soft: int = 1) -> Image.Image:
    m = Image.new("L", (size, size), 0)
    ImageDraw.Draw(m).ellipse((soft, soft, size - 1 - soft, size - 1 - soft), fill=255)
    return m.filter(ImageFilter.GaussianBlur(0.6)) if soft else m


def draw_glossy_orb(size: int, base_rgb: tuple[int, int, int], highlight=(255, 255, 255, 180)) -> Image.Image:
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    d.ellipse((1, 1, size - 2, size - 2), fill=(20, 30, 50, 255))
    pad = 3
    for i in range(size // 2, 0, -1):
        t = i / (size / 2)
        shade = 0.55 + 0.45 * t
        r, g, b = (int(base_rgb[0] * shade), int(base_rgb[1] * shade), int(base_rgb[2] * shade))
        ox = int((1 - t) * size * 0.08)
        oy = int((1 - t) * size * 0.08)
        d.ellipse((pad + ox, pad + oy, size - pad - ox + size // 20, size - pad - oy + size // 20), fill=(r, g, b, 255))
    spec = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    sd = ImageDraw.Draw(spec)
    sx, sy, sw, sh = size * 0.22, size * 0.18, size * 0.38, size * 0.28
    sd.ellipse((sx, sy, sx + sw, sy + sh), fill=highlight)
    img = Image.alpha_composite(img, spec.filter(ImageFilter.GaussianBlur(size * 0.04)))
    ImageDraw.Draw(img).ellipse((size * 0.55, size * 0.28, size * 0.62, size * 0.34), fill=(255, 255, 255, 160))
    return img


def remove_near_cream(im: Image.Image) -> Image.Image:
    im = im.convert("RGBA")
    px = im.load()
    w, h = im.size
    for y in range(h):
        for x in range(w):
            r, g, b, a = px[x, y]
            if r > 220 and g > 210 and b > 190 and abs(r - g) < 40 and abs(g - b) < 50:
                px[x, y] = (r, g, b, 0)
            elif r > 245 and g > 235 and b > 180 and b < 230:
                px[x, y] = (r, g, b, 0)
    return im


def crop_character(sheet: Image.Image, box, out_size=240) -> Image.Image:
    c = remove_near_cream(sheet.crop(box))
    bbox = c.getbbox()
    if bbox:
        c = c.crop(bbox)
    w, h = c.size
    side = max(w, h)
    sq = Image.new("RGBA", (side, side), (0, 0, 0, 0))
    sq.paste(c, ((side - w) // 2, (side - h) // 2), c)
    return sq.resize((out_size, out_size), Image.Resampling.LANCZOS)


def make_char_bubble(char_img: Image.Image, base_rgb, size=60) -> Image.Image:
    orb = draw_glossy_orb(size, base_rgb)
    face_size = int(size * 0.78)
    face = char_img.resize((face_size, face_size), Image.Resampling.LANCZOS)
    face_c = Image.new("RGBA", (face_size, face_size), (0, 0, 0, 0))
    face_c.paste(face, (0, 0), face)
    ox = (size - face_size) // 2
    oy = (size - face_size) // 2 - 1
    orb.paste(face_c, (ox, oy), face_c)
    rim = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    ImageDraw.Draw(rim).ellipse((2, 2, size - 3, size - 3), outline=(255, 255, 255, 90), width=2)
    return Image.alpha_composite(orb, rim)


def make_star_bubble(base_rgb, size=60, motif="star") -> Image.Image:
    orb = draw_glossy_orb(size, base_rgb)
    d = ImageDraw.Draw(orb)
    cx = cy = size / 2
    if motif == "star":
        pts = []
        for i in range(10):
            ang = -math.pi / 2 + i * math.pi / 5
            rad = size * 0.28 if i % 2 == 0 else size * 0.12
            pts.append((cx + rad * math.cos(ang), cy + rad * math.sin(ang)))
        d.polygon(pts, fill=(255, 255, 255, 210))
    elif motif == "heart":
        d.ellipse((size * 0.28, size * 0.32, size * 0.48, size * 0.52), fill=(255, 255, 255, 200))
        d.ellipse((size * 0.42, size * 0.32, size * 0.62, size * 0.52), fill=(255, 255, 255, 200))
        d.polygon([(size * 0.28, size * 0.42), (size * 0.62, size * 0.42), (size * 0.45, size * 0.68)], fill=(255, 255, 255, 200))
    elif motif == "spark":
        d.ellipse((size * 0.35, size * 0.35, size * 0.65, size * 0.65), fill=(255, 255, 255, 160))
        d.line([(size * 0.5, size * 0.22), (size * 0.5, size * 0.78)], fill=(255, 255, 255, 180), width=3)
        d.line([(size * 0.22, size * 0.5), (size * 0.78, size * 0.5)], fill=(255, 255, 255, 180), width=3)
    else:
        d.ellipse((size * 0.28, size * 0.28, size * 0.72, size * 0.72), fill=(255, 255, 255, 190))
        d.ellipse((size * 0.38, size * 0.24, size * 0.82, size * 0.68), fill=(*base_rgb, 255))
    return orb


def rounded_panel(w, h, fill, border, radius=28):
    im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.rounded_rectangle((0, 0, w - 1, h - 1), radius=radius, fill=border)
    d.rounded_rectangle((4, 4, w - 5, h - 5), radius=radius - 4, fill=fill)
    gloss = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    ImageDraw.Draw(gloss).rounded_rectangle((8, 8, w - 9, h // 2), radius=radius - 6, fill=(255, 255, 255, 45))
    return Image.alpha_composite(im, gloss.filter(ImageFilter.GaussianBlur(2)))


def banner_text(w, h, text, palette):
    im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    im = Image.alpha_composite(im, rounded_panel(w, h, (45, 35, 80, 235), (255, 255, 255, 70), 24))
    d = ImageDraw.Draw(im)
    try:
        font = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 52)
    except OSError:
        font = ImageFont.load_default()
    bbox = d.textbbox((0, 0), text, font=font)
    tw, th = bbox[2] - bbox[0], bbox[3] - bbox[1]
    x, y = (w - tw) // 2, (h - th) // 2 - 4
    d.text((x + 3, y + 3), text, font=font, fill=(20, 15, 40, 180))
    cursor = x
    for i, ch in enumerate(text):
        d.text((cursor, y), ch, font=font, fill=palette[i % len(palette)])
        cursor += d.textbbox((0, 0), ch, font=font)[2]
    return im


def jelly_button(w, h, base, icon="none", label=None):
    im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.rounded_rectangle((3, 5, w - 1, h - 1), radius=min(w, h) // 5, fill=(30, 40, 60, 100))
    d.rounded_rectangle((0, 0, w - 4, h - 6), radius=min(w, h) // 5, fill=(20, 30, 50, 255))
    d.rounded_rectangle((4, 3, w - 8, h - 10), radius=min(w, h) // 5 - 2, fill=base)
    gloss = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    ImageDraw.Draw(gloss).rounded_rectangle((8, 6, w - 14, h // 2 - 4), radius=min(w, h) // 6, fill=(255, 255, 255, 70))
    im = Image.alpha_composite(im, gloss.filter(ImageFilter.GaussianBlur(1.5)))
    d = ImageDraw.Draw(im)
    cx, cy = w // 2 - 2, h // 2 - 4
    if icon == "play":
        d.polygon([(cx - 12, cy - 20), (cx - 12, cy + 20), (cx + 22, cy)], fill=(255, 255, 255, 240))
    elif icon == "button" and label:
        try:
            f = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 36)
        except OSError:
            f = ImageFont.load_default()
        bbox = d.textbbox((0, 0), label, font=f)
        tw, th = bbox[2] - bbox[0], bbox[3] - bbox[1]
        d.text(((w - tw) // 2 - 2, (h - th) // 2 - 6), label, font=f, fill=(255, 255, 255, 255))
    elif icon in {"settings", "sound", "scores", "menu", "ok", "no"}:
        # simplified glyphs — full set generated by build run
        d.ellipse((cx - 16, cy - 16, cx + 16, cy + 16), outline=(255, 255, 255, 240), width=5)
    return im


def main() -> None:
    random.seed(42)
    CHAR_DIR.mkdir(parents=True, exist_ok=True)
    STORE.mkdir(parents=True, exist_ok=True)
    sheet = Image.open(SHEET).convert("RGBA")
    W, H = sheet.size
    band_top, band_bot = int(H * 0.30), int(H * 0.68)
    names = ["tiko", "toko", "bloo", "momo", "zuzu"]
    chars = {}
    for i, name in enumerate(names):
        box = (int(i * W / 5) + 8, band_top, int((i + 1) * W / 5) - 8, band_bot)
        chars[name] = crop_character(sheet, box)
        chars[name].save(CHAR_DIR / f"{name}.png")

    logo = remove_near_cream(sheet.crop((int(W * 0.18), int(H * 0.02), int(W * 0.82), int(H * 0.28))))
    if logo.getbbox():
        logo = logo.crop(logo.getbbox())
    logo.save(CHAR_DIR / "logo.png")

    group = Image.open(GROUP).convert("RGBA")
    gp = group.load()
    for y in range(group.size[1]):
        for x in range(group.size[0]):
            r, g, b, a = gp[x, y]
            if r > 245 and g > 245 and b > 245:
                gp[x, y] = (r, g, b, 0)
    group = group.crop(group.getbbox())
    group.save(CHAR_DIR / "group.png")

    print("Characters + logo exported. Re-run full pack logic from agent session or extend this script.")
    print(f"Wrote cutouts to {CHAR_DIR}")


if __name__ == "__main__":
    main()
