# LocalShare - Development & Testing Guide

## Project Overview

LocalShare is a cross-platform file sharing application built with Flutter that enables high-speed file transfers between macOS (Apple Silicon) and Android devices over local networks.

## Tech Stack

### Frontend Framework
- **Flutter 3.13.6**: Cross-platform UI framework
- **Dart 3.1.3**: Programming language

### State Management
- **Provider**: Simple and efficient state management
- Reactive UI updates
- Network and transfer state tracking

### Networking
- **Dio 5.4.0**: HTTP client for file uploads
  - Progress tracking
  - Cancel support
  - Chunked transfer encoding
- **network_info_plus**: Network detection
  - IP address detection
  - WiFi information
  - Network state monitoring

### File Transfer
- **HTTP Server**: Native Dart HttpServer
  - Port 8080
  - Multipart form data parsing
  - Direct peer-to-peer transfer
- **Optimizations**:
  - Stream-based transfers
  - Keep-alive connections
  - 10-minute timeouts for large files

### File Management
- **file_picker**: File selection
- **path_provider**: Directory access
- **open_filex**: File opening
- **path**: Path manipulation

### Additional Features
- **qr_flutter**: QR code generation
- **permission_handler**: Runtime permissions

## Architecture

```
LocalShare/
├── lib/
│   ├── main.dart                 # App entry point
│   ├── screens/
│   │   ├── home_screen.dart      # Main navigation
│   │   ├── send_screen.dart      # File sending UI
│   │   └── receive_screen.dart   # File receiving UI
│   └── services/
│       ├── network_service.dart  # Network detection
│       └── file_transfer_service.dart  # Transfer logic
├── android/                      # Android config
├── macos/                        # macOS config
└── assets/                       # App resources
```

## How It Works

### File Transfer Protocol

1. **Receiver starts HTTP server** on port 8080
2. **Sender uploads file** via HTTP POST with multipart/form-data
3. **Server receives** and saves file to LocalShare directory
4. **Progress tracking** via Dio's onSendProgress callback

### Network Discovery

1. **Auto-detection** of local IP address
2. **Multiple fallback methods** for IP detection
3. **QR code** for easy IP sharing
4. **Manual IP entry** as fallback

## Development Setup

### Prerequisites
- Flutter SDK 3.13+ installed
- For Android: Android Studio with SDK
- For macOS: Xcode 15+ (for macOS builds)
- Git for version control

### Initial Setup

```bash
# Clone/navigate to project
cd /Users/mukesh/lab/projects/LocalShare

# Install dependencies
flutter pub get

# Accept Android licenses (if needed)
flutter doctor --android-licenses

# Check setup
flutter doctor
```

### Running the App

#### On Android Device/Emulator
```bash
# List devices
flutter devices

# Run on specific device
flutter run -d <device-id>

# Run in release mode
flutter run --release
```

#### On macOS
```bash
# Run on macOS
flutter run -d macos

# Run in release mode
flutter run -d macos --release
```

## Building for Production

### Android APK
```bash
# Build release APK
flutter build apk --release

# Output: build/app/outputs/flutter-apk/app-release.apk

# Build app bundle (for Play Store)
flutter build appbundle --release
```

### macOS App
```bash
# Build release app
flutter build macos --release

# Output: build/macos/Build/Products/Release/local_share.app

# Create DMG (optional)
# Use create-dmg or similar tool
```

## Testing Instructions

### Unit Testing

**Test Network Service:**
```dart
// Test IP address detection
// Test IP validation
// Test network state changes
```

**Test File Transfer Service:**
```dart
// Test server start/stop
// Test file upload
// Test progress tracking
// Test error handling
```

### Integration Testing

**Test Complete Transfer Flow:**

1. **Setup**:
   - Two devices on same network
   - App installed on both

2. **Test Receive**:
   - Start receiver
   - Verify server starts
   - Check IP display
   - Verify QR code

3. **Test Send**:
   - Enter receiver IP
   - Select test files (various sizes)
   - Send files
   - Verify progress updates
   - Check completion status

4. **Verify Files**:
   - Check received files
   - Verify file integrity
   - Test file opening

### Performance Testing

**Test Transfer Speeds:**

1. **Small files** (< 1 MB):
   - Should transfer instantly
   - Verify progress tracking

2. **Medium files** (1-100 MB):
   - Monitor transfer speed
   - Check progress accuracy

3. **Large files** (100 MB - 1 GB):
   - Test sustained speeds
   - Verify no memory issues
   - Check timeout handling

4. **Multiple files**:
   - Sequential transfer
   - Progress for each file

**Network Conditions:**
- Test on 2.4GHz WiFi
- Test on 5GHz WiFi
- Test on Ethernet
- Test with poor signal

### Manual Testing Checklist

#### Network Detection
- [ ] App detects WiFi network
- [ ] Displays correct IP address
- [ ] Shows WiFi name
- [ ] Handles no network gracefully
- [ ] Refresh works correctly

#### Receive Screen
- [ ] Server starts successfully
- [ ] IP address displayed
- [ ] QR code generated
- [ ] Server status indicator works
- [ ] File list updates
- [ ] Files can be opened
- [ ] Files can be deleted

#### Send Screen
- [ ] IP input validation works
- [ ] File picker opens
- [ ] Multiple file selection
- [ ] File list displays correctly
- [ ] Send button enabled/disabled
- [ ] Progress shows correctly
- [ ] Success/error messages

#### Edge Cases
- [ ] Invalid IP address
- [ ] Network disconnection during transfer
- [ ] App backgrounded during transfer
- [ ] Very large files (2GB+)
- [ ] Special characters in filenames
- [ ] Disk full on receiver
- [ ] Cancel during transfer

## Performance Optimization

### Current Optimizations

1. **Stream-based Transfers**:
   - No full file loading into memory
   - Chunk-by-chunk transfer
   - Lower memory usage

2. **Connection Management**:
   - Keep-alive enabled
   - Extended timeouts for large files
   - Connection pooling via Dio

3. **Progress Tracking**:
   - Minimal UI updates
   - Efficient state management
   - No blocking operations

### Further Optimization Ideas

1. **Compression** (optional):
   - Compress before transfer
   - Decompress on receive
   - Trade-off: CPU vs bandwidth

2. **Parallel Transfers**:
   - Send multiple files simultaneously
   - Requires connection pooling
   - May saturate bandwidth

3. **Resume Support**:
   - Range requests
   - Partial file tracking
   - Checksum verification

4. **Discovery Protocol**:
   - Auto-discover devices
   - No manual IP entry
   - mDNS/Bonjour

## Debugging

### Enable Verbose Logging

In `main.dart`:
```dart
void main() {
  debugPrint('=== LocalShare Started ===');
  runApp(const MyApp());
}
```

### Network Issues

Check IP detection:
```dart
print('WiFi Name: ${await networkInfo.getWifiName()}');
print('WiFi IP: ${await networkInfo.getWifiIP()}');
```

### Transfer Issues

Log transfer details:
```dart
print('Sending: $fileName ($fileSize bytes)');
print('To: http://$targetIp:$defaultPort/upload');
```

### Common Issues

1. **Port 8080 in use**:
   - Change `defaultPort` constant
   - Update both sender/receiver

2. **Firewall blocking**:
   - Allow port 8080
   - Check macOS firewall settings

3. **AP Isolation**:
   - Disable on router
   - Or use different network

## Code Quality

### Linting
```bash
# Run analyzer
flutter analyze

# Format code
flutter format lib/
```

### Best Practices
- Follow Flutter style guide
- Use const constructors
- Dispose resources properly
- Handle errors gracefully
- Use type-safe code

## Deployment

### Android

**Signing the APK:**
1. Create keystore
2. Update `android/app/build.gradle`
3. Build signed APK

**Play Store:**
1. Build app bundle
2. Create Play Console account
3. Upload and configure
4. Submit for review

### macOS

**Code Signing:**
1. Get Apple Developer account
2. Create certificates
3. Configure signing in Xcode

**App Store:**
1. Prepare app metadata
2. Create App Store Connect listing
3. Upload via Transporter
4. Submit for review

**Direct Distribution:**
1. Build release app
2. Create DMG installer
3. Notarize with Apple
4. Distribute via website

## Maintenance

### Updating Dependencies
```bash
# Check outdated packages
flutter pub outdated

# Update packages
flutter pub upgrade

# Update Flutter
flutter upgrade
```

### Version Management

Update in `pubspec.yaml`:
```yaml
version: 1.0.0+1  # version+build number
```

## Support & Contribution

### Reporting Bugs
Include:
- Device and OS version
- Steps to reproduce
- Expected vs actual behavior
- Screenshots if applicable

### Contributing
1. Fork repository
2. Create feature branch
3. Make changes
4. Test thoroughly
5. Submit pull request

## License

MIT License - See LICENSE file for details

---

## Quick Commands Reference

```bash
# Development
flutter run                    # Run on connected device
flutter run -d macos          # Run on macOS
flutter run --release         # Run in release mode

# Building
flutter build apk --release   # Android APK
flutter build macos --release # macOS app

# Testing
flutter test                  # Run tests
flutter analyze              # Static analysis
flutter format lib/          # Format code

# Maintenance
flutter clean                # Clean build
flutter pub get              # Get dependencies
flutter doctor               # Check setup
```

---

**Happy coding! 🚀**
