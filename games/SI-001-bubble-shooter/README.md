# SI-001 — Bloop Pop (Bloopiverse Studio)

Family-friendly bubble shooter rebranded with the official **Bloopiverse** characters (Tiko, Toko, Bloo, Momo, Zuzu).

## Gameplay (unchanged)

- Aim and shoot matching colored bubbles to clear clusters
- Puzzle and Arcade modes, levels from `assets/js/levels.js`
- Power-ups: freeze and special bubbles
- Scoring, win/lose dialogs, settings and sound toggles

## Stack

- **Android** shell (`Android Studio Code/`) with WebView
- **Phaser** HTML5 game under `app/src/main/assets/`
- Existing SFX: pop, button, movedown, error

## Bloopiverse transform

| Area | Change |
|------|--------|
| Bubbles `b1`–`b5` | Official character face bubbles (Tiko→Zuzu) |
| Bubbles `b6`–`b9` | Candy motif orbs (star/spark/heart/moon) — no new monsters |
| Background | Cream sky, stars, soft clouds, Tiko peek |
| Menu / UI | BLOOPIVERSE logo + **BLOOP POP** title, jelly buttons |
| Win / Lose | Colorful Bloopiverse banners |
| Branding | App name **Bloop Pop**, splash credit, icons, store art |

Character cutouts live in `Android Studio Code/app/src/main/assets/assets/bloopiverse/`.

## Local web preview

```bash
cd "Android Studio Code/app/src/main/assets"
python3 -m http.server 8765
# open http://127.0.0.1:8765/js/index.html
```

## Android build

Open `Android Studio Code/` in Android Studio, sync Gradle, run on a device/emulator.

**Do not** submit to Play Store or flip production ads without explicit approval.

## Store package

See `store-assets/` for launcher icon and feature graphic drafts.
