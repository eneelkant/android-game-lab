# Bloop Pop — Publishing preparation

## App identity

| Field | Value |
|-------|--------|
| Display name | **Bloop Pop** |
| Studio | Bloopiverse Studio |
| Internal folder | `games/SI-001-bubble-shooter` |
| Version | `1.1.0-bloopiverse` (versionCode 3) |
| Package ID | `com.burhanstore.bubblereward` *(unchanged — change only with your approval)* |
| Privacy | https://eneelkant.github.io/android-game-lab/privacy/si-001-bubble-comet.html |

## Store assets (draft)

Located in `store-assets/`:

- `ic_launcher.png` — 512×512 launcher
- `feature_graphic.png` — 1024×500 Play feature graphic
- `screenshots/` — phone captures from web preview

## Build steps

1. Open `Android Studio Code/` in Android Studio.
2. Sync Gradle; resolve any local SDK prompts.
3. Build **release** APK/AAB (`Build > Generate Signed Bundle / APK`).
4. Confirm AdMob IDs remain test/sample until you approve production ads.
5. Attach privacy URL above in Play Console.

## Explicitly not done (needs your approval)

- Play Store submission / overwrite of a live listing
- Changing `applicationId`
- Enabling production AdMob units
- Paid services

## QA performed

- Phaser game loads via local HTTP (`python3 -m http.server` on assets)
- Menu shows BLOOPIVERSE + BLOOP POP + five official characters
- Play enters Level 1; character bubbles render; shoot/pop works
- No Phaser crash; Android bridge safely no-ops in browser
