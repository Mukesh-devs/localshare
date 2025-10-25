# App Icon Setup Guide

## Quick Setup (After adding icon image)

1. **Place your icon** (1024x1024 PNG) at: `assets/app_icon.png`

2. **Install dependencies**:
   ```bash
   flutter pub get
   ```

3. **Generate icons**:
   ```bash
   flutter pub run flutter_launcher_icons
   ```

4. **Done!** The icons will be automatically placed in:
   - `android/app/src/main/res/mipmap-*/`
   - `macos/Runner/Assets.xcassets/AppIcon.appiconset/`

## Icon Requirements

- **Size**: 1024x1024 pixels minimum
- **Format**: PNG with transparency (recommended)
- **Design**: Simple, recognizable, works at small sizes

## Method 2: Manual Setup

### Android

1. Create icons in these sizes:
   - mdpi: 48x48
   - hdpi: 72x72
   - xhdpi: 96x96
   - xxhdpi: 144x144
   - xxxhdpi: 192x192

2. Place in: `android/app/src/main/res/mipmap-{density}/ic_launcher.png`

### macOS

1. Open: `macos/Runner/Assets.xcassets/AppIcon.appiconset/`
2. Replace icon files (16x16 to 1024x1024)
3. Update `Contents.json` if needed

## Troubleshooting

If icons don't update:
- Clean build: `flutter clean && flutter pub get`
- Uninstall app from device/emulator
- Rebuild: `flutter run`
