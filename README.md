## LocalShare

A high-performance cross-platform file sharing application for macOS (Apple Silicon) and Android. Share files seamlessly over your local network (LAN) with blazing-fast transfer speeds.

### Features

- 🚀 **High-Speed Transfers**: Optimized for maximum transfer speed over local networks
- 🔄 **Cross-Platform**: Works between macOS (Apple Silicon) and Android devices
- 📡 **LAN Support**: Transfer files over WiFi or wired connections
- 🎯 **Simple Interface**: Clean, intuitive UI for easy file sharing
- 🔒 **Secure**: Files are transferred directly between devices on your local network
- 📱 **QR Code Sharing**: Quick connection setup with QR codes
- 📂 **All File Types**: Share any type of file - documents, images, videos, archives, etc.
- 📊 **Transfer Progress**: Real-time progress tracking for file transfers

### How It Works

1. **Connect to Network**: Both devices must be on the same local network (WiFi or Ethernet)
2. **Receive Mode**: On the receiving device, tap "Receive Files" to start the server
3. **Send Mode**: On the sending device:
   - Tap "Send Files"
   - Enter the receiver's IP address (shown on receiver screen)
   - Select files to send
   - Tap "Send"
4. **Track Progress**: Monitor transfer progress in real-time
5. **Access Files**: Received files are saved in the LocalShare folder

### Installation

#### Android
1. Install Flutter SDK
2. Clone this repository
3. Run `flutter pub get`
4. Connect your Android device
5. Run `flutter run`

#### macOS (Apple Silicon)
1. Install Flutter SDK
2. Clone this repository
3. Run `flutter pub get`
4. Run `flutter run -d macos`

### Building for Release

#### Android APK
```bash
flutter build apk --release
```

#### macOS App
```bash
flutter build macos --release
```

### Requirements

- **Android**: Android 5.0 (API 21) or higher
- **macOS**: macOS 10.14 or later (Apple Silicon optimized)
- **Network**: Both devices must be on the same local network

### Technical Details

- Built with Flutter for cross-platform compatibility
- Uses HTTP server for file transfers (port 8080)
- Direct peer-to-peer transfer without cloud storage
- Multipart form data for efficient file uploads
- Chunked transfer encoding for large files

### Privacy

LocalShare does not collect or store any personal data. All file transfers happen directly between devices on your local network. No data is sent to external servers or stored in the cloud.

### Troubleshooting

**Connection Issues:**
- Ensure both devices are on the same network
- Check if port 8080 is not blocked by firewall
- Verify the IP address is entered correctly

**Transfer Failures:**
- Check network stability
- Ensure sufficient storage space on receiver
- Try smaller files first to test connectivity

### License

MIT License - Feel free to use and modify as needed

### Contributing

Contributions are welcome! Please feel free to submit a Pull Request.
