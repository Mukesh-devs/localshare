# LocalShare - Deployment Guide

## 📦 Build Artifacts

Your LocalShare app has been successfully built for both platforms!

### ✅ Android APK
**Location:** `build/app/outputs/flutter-apk/app-release.apk`
**Size:** 20.8 MB
**Min Android Version:** Android 5.0 (API 21) and above

### ✅ macOS App
**Location:** `build/macos/Build/Products/Release/localshare.app`
**Architecture:** Apple Silicon (ARM64)
**Min macOS Version:** macOS 10.14+

---

## 📱 Installing on Android

### Method 1: Direct Transfer
1. Copy `build/app/outputs/flutter-apk/app-release.apk` to your Android device
2. On your device, navigate to the APK file using a file manager
3. Tap the APK to install
4. If prompted, enable "Install from Unknown Sources" in Settings
5. Complete the installation

### Method 2: ADB Install
```bash
# Connect your Android device via USB with USB debugging enabled
adb install build/app/outputs/flutter-apk/app-release.apk
```

### Method 3: Upload to Cloud
Upload the APK to Google Drive, Dropbox, or any cloud service, then download and install on your Android device.

---

## 💻 Installing on macOS

### Current Mac (Apple Silicon)
The app is already built and ready to use:

```bash
# Option 1: Open directly
open build/macos/Build/Products/Release/localshare.app

# Option 2: Copy to Applications folder
cp -r build/macos/Build/Products/Release/localshare.app /Applications/

# Then launch from Applications folder
open /Applications/localshare.app
```

### Distribute to Other Macs

#### For Personal Use (Unsigned):
1. Zip the app:
   ```bash
   cd build/macos/Build/Products/Release/
   zip -r LocalShare.zip localshare.app
   ```

2. Transfer `LocalShare.zip` to another Mac

3. On the target Mac, unzip and move to Applications:
   ```bash
   unzip LocalShare.zip
   mv localshare.app /Applications/
   ```

4. **First Launch:** Right-click the app → "Open" → Confirm to bypass Gatekeeper

#### For Distribution (Requires Apple Developer Account):
To distribute to other users without security warnings, you'll need to:
1. Sign up for Apple Developer Program ($99/year)
2. Code sign the app with your Developer ID
3. Notarize the app with Apple

---

## 🚀 Quick Start After Installation

### On the Receiving Device:
1. Launch LocalShare
2. Tap **"Receive Files"**
3. Note the IP address displayed (e.g., `192.168.1.100:8080`)
4. Optionally, share the QR code shown

### On the Sending Device:
1. Launch LocalShare
2. Tap **"Send Files"**
3. Enter the receiver's IP address
4. Tap **"Pick Files"** to select files
5. Tap **"Send"** to transfer

---

## 🔧 Rebuilding the Apps

### Android APK:
```bash
cd /Users/mukesh/lab/projects/LocalShare
flutter build apk --release
```
Output: `build/app/outputs/flutter-apk/app-release.apk`

### macOS App:
```bash
cd /Users/mukesh/lab/projects/LocalShare
flutter build macos --release
```
Output: `build/macos/Build/Products/Release/localshare.app`

### Build Both:
```bash
flutter build apk --release && flutter build macos --release
```

---

## 📊 Build Information

| Platform | Build Type | Size | Target |
|----------|-----------|------|--------|
| Android  | Release APK | 20.8 MB | ARM, ARM64, x86_64 |
| macOS    | Release App | ~50 MB | Apple Silicon (ARM64) |

---

## 🌐 Network Requirements

- **Both devices must be on the same local network** (WiFi or Ethernet)
- **Firewall:** Port 8080 must be accessible on the receiving device
- **WiFi:** 5GHz WiFi recommended for best transfer speeds
- **Wired:** Ethernet connection provides fastest speeds

---

## 🔒 Permissions Required

### Android:
- Internet access
- Network state
- WiFi state
- Storage (read/write)
- Camera (for QR code scanning - optional)

### macOS:
- Network access
- File system access (prompted on first use)

---

## 🐛 Troubleshooting

### "App from unidentified developer" on macOS:
Right-click the app → "Open" → Confirm to trust

### Android "App not installed":
1. Enable "Install from Unknown Sources" in Settings → Security
2. Ensure you have enough storage space

### Can't connect between devices:
1. Verify both devices are on the same network
2. Check firewall settings (allow port 8080)
3. Try disabling VPN if active
4. Restart both apps

### Transfer speed is slow:
1. Use 5GHz WiFi instead of 2.4GHz
2. Move closer to WiFi router
3. Close other apps using network
4. Try wired Ethernet if available

---

## 📦 Creating Distribution Packages

### Android: App Bundle for Play Store
```bash
flutter build appbundle --release
```
Output: `build/app/outputs/bundle/release/app-release.aab`

### macOS: DMG Installer
```bash
# Install create-dmg
brew install create-dmg

# Create DMG
create-dmg \
  --volname "LocalShare Installer" \
  --window-pos 200 120 \
  --window-size 800 400 \
  --icon-size 100 \
  --app-drop-link 600 185 \
  LocalShare-v1.0.0.dmg \
  build/macos/Build/Products/Release/localshare.app
```

---

## 🔄 Version Updates

Current version: **1.0.0+1**

To update version for new releases:
1. Edit `pubspec.yaml` → Change `version: 1.0.0+1` to `1.0.1+2`
2. Rebuild both platforms
3. Distribute new builds

---

## 📝 Notes

- APK is **unsigned** - for personal use only
- For Play Store distribution, you need to sign the APK/AAB
- macOS app is **unsigned** - requires Gatekeeper override on first launch
- For Mac App Store distribution, you need Apple Developer account and app signing

---

## ✨ Features

✅ High-speed file transfer over LAN  
✅ No internet required  
✅ No file size limits  
✅ Multiple file support  
✅ Transfer progress tracking  
✅ QR code for easy connection  
✅ Works on WiFi and Ethernet  
✅ Cross-platform (Android ↔ macOS)  
✅ Modern Material Design 3 UI  
✅ Dark mode support  

---

**Enjoy fast, local file sharing with LocalShare! 🚀**
