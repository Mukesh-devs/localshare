# LocalShare - User Guide

## Quick Start Guide

### Overview
LocalShare is a high-performance file sharing application that allows you to transfer files between macOS (Apple Silicon) and Android devices over your local network (WiFi or Ethernet).

## Installation

### For Android
1. Open the project in VS Code or Android Studio
2. Connect your Android device via USB or use an emulator
3. Run: `flutter run -d <device-id>`
4. Or build APK: `flutter build apk --release`
5. Install the APK on your Android device

### For macOS (Apple Silicon)
1. Open the project in VS Code or Xcode
2. Run: `flutter run -d macos`
3. Or build app: `flutter build macos --release`
4. The app will be in `build/macos/Build/Products/Release/`

## Usage Instructions

### Step 1: Connect to Network
**Both devices must be on the same network!**

- Connect both devices to the same WiFi network
- Or connect via Ethernet (for even faster speeds)
- The app will automatically detect your IP address

### Step 2: Receiving Files

**On the receiving device:**

1. Open LocalShare app
2. Tap **"Receive Files"** button
3. The app will display your IP address (e.g., 192.168.1.100)
4. **Important**: Keep this screen open while receiving
5. Optional: Show the QR code to the sender for quick connection

**What you'll see:**
- Server Running indicator (green)
- Your IP address in large text
- QR code for easy scanning
- List of received files below

### Step 3: Sending Files

**On the sending device:**

1. Open LocalShare app
2. Tap **"Send Files"** button
3. Enter the receiver's IP address (shown on receiver's screen)
   - Example: `192.168.1.100`
4. Tap **"Select Files"** to choose files
   - You can select multiple files
5. Review selected files
6. Tap **"Send"** to start transfer

**Progress Tracking:**
- See real-time transfer progress
- Transfer speed and percentage
- Completion status for each file

### Step 4: Access Received Files

**On Android:**
- Files are saved in: `Documents/LocalShare/`
- Tap on a received file to open it
- Use file manager to access files

**On macOS:**
- Files are saved in: `~/Documents/LocalShare/`
- Tap on a received file to open it
- Use Finder to access files

## Performance Tips

### For Maximum Speed:

1. **Use 5GHz WiFi** (not 2.4GHz)
   - Provides significantly faster speeds
   - Less interference

2. **Use Wired Connection** (Ethernet)
   - Best performance
   - Most stable connection

3. **Close Other Apps**
   - Free up network bandwidth
   - Reduce CPU usage

4. **Stay Close to Router**
   - Stronger signal
   - Better speeds

5. **Disable VPN**
   - VPNs can slow down local transfers
   - Not needed for local network

## Expected Transfer Speeds

**WiFi (5GHz):**
- Typical: 20-40 MB/s
- Good: 40-70 MB/s
- Excellent: 70-100+ MB/s

**WiFi (2.4GHz):**
- Typical: 5-15 MB/s

**Ethernet (Gigabit):**
- Typical: 50-100 MB/s
- Excellent: 100-125 MB/s

## Troubleshooting

### "No Network Connection" Error
**Solution:**
- Ensure WiFi is enabled and connected
- Check if you're connected to a network
- Tap "Retry" to refresh network info

### Cannot Connect Between Devices
**Check:**
1. Both devices on same network?
2. IP address entered correctly?
3. Receiver app running and showing "Server Running"?
4. Firewall not blocking port 8080?

**Try:**
- Restart both apps
- Reconnect to WiFi
- Check router settings (AP isolation should be OFF)

### Transfer Speed is Slow
**Solutions:**
1. Move closer to WiFi router
2. Switch to 5GHz WiFi band
3. Use Ethernet cable
4. Close other apps using network
5. Check if other devices are using bandwidth

### "Invalid IP Address" Error
**Check:**
- IP format is correct (e.g., 192.168.1.100)
- No extra spaces or characters
- Numbers are between 0-255
- Has exactly 4 numbers separated by dots

### Transfer Fails or Stops
**Try:**
1. Keep screen awake during transfer
2. Don't close the app
3. Ensure stable network connection
4. Check available storage space
5. Try smaller files first

### File Won't Open After Transfer
**Check:**
- File transferred completely (100%)
- You have app to open that file type
- File wasn't corrupted during transfer
- Try re-transferring the file

## Features Explained

### Network Information Card
- Shows your current network name (WiFi SSID)
- Displays your local IP address
- Refresh button to update network info

### Send Files Screen
- IP input with validation
- Multiple file selection
- File list with sizes
- Real-time transfer progress
- Cancel option

### Receive Files Screen
- Server status indicator
- IP address display
- QR code for quick sharing
- List of received files
- File management (open/delete)

### File Management
- View all received files
- Tap to open files
- Long-press for options
- Delete unwanted files
- See file sizes and dates

## Security & Privacy

### Your Data is Safe
- **No cloud storage**: Files transfer directly between devices
- **Local network only**: No internet connection needed
- **No account required**: No sign-up or login
- **No tracking**: No analytics or data collection
- **No ads**: Clean, ad-free experience

### Network Security
- Transfers only work on your local network
- Devices must be on same WiFi/network
- Port 8080 used for communication
- Consider using a password-protected WiFi network

## Advanced Tips

### For IT Professionals

**Port Configuration:**
- Default port: 8080
- Protocol: HTTP
- Method: Multipart form data

**Network Requirements:**
- IPv4 addressing
- No AP isolation
- Port 8080 not blocked
- Multicast enabled (for discovery)

**Firewall Settings:**
- Allow incoming on port 8080
- Allow outgoing on port 8080
- Both TCP connections

### For Developers

**Project Structure:**
```
lib/
  ├── main.dart
  ├── screens/
  │   ├── home_screen.dart
  │   ├── send_screen.dart
  │   └── receive_screen.dart
  └── services/
      ├── network_service.dart
      └── file_transfer_service.dart
```

**Key Technologies:**
- Flutter 3.13+
- Dio for HTTP transfers
- Shelf for HTTP server
- Provider for state management

## FAQ

**Q: Do I need internet connection?**
A: No! LocalShare works entirely on your local network without internet.

**Q: What file types are supported?**
A: All file types - documents, images, videos, archives, etc.

**Q: Is there a file size limit?**
A: No hard limit, but very large files (>5GB) may take time. 

**Q: Can I send multiple files at once?**
A: Yes! Select multiple files before sending.

**Q: Will it work on public WiFi?**
A: May not work due to AP isolation on public networks.

**Q: Do both devices need the app?**
A: Yes, both sender and receiver need LocalShare installed.

**Q: Can I send files to multiple devices?**
A: One at a time. Send to one device, then another.

**Q: What happens if transfer is interrupted?**
A: Partial file may be saved. Re-transfer the file.

## Support

### Getting Help
1. Check this guide first
2. Review troubleshooting section
3. Check app permissions
4. Restart app and try again

### Reporting Issues
When reporting issues, include:
- Device model and OS version
- Network type (WiFi/Ethernet)
- Error message if any
- Steps to reproduce

## Version History

### Version 1.0.0
- Initial release
- macOS (Apple Silicon) support
- Android support
- High-speed file transfers
- QR code sharing
- Real-time progress tracking

## Contact & Feedback

Your feedback helps improve LocalShare!
- Report bugs
- Suggest features
- Share your experience

---

**Thank you for using LocalShare!**

Enjoy fast, secure file sharing between your devices.
