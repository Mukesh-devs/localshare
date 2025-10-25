# LocalShare - Connection Troubleshooting Guide

## 🔧 Common Connection Issues & Solutions

### Issue 1: macOS "Operation not permitted" Error

**Error Message:**
```
Error: SocketException: Connection failed (OS Error: Operation not permitted, errno = 1)
```

**Solutions:**

✅ **1. Reinstall the Updated App**
The latest build includes network entitlements. Reinstall:
```bash
# Remove old version
rm -rf /Applications/localshare.app

# Install new version with network permissions
cp -r build/macos/Build/Products/Release/localshare.app /Applications/
open /Applications/localshare.app
```

✅ **2. Grant Network Permissions**
When you first run the app, macOS will ask for network permissions:
- Click **"Allow"** when prompted for network access
- Go to **System Settings → Privacy & Security → Network**
- Ensure LocalShare is checked/enabled

✅ **3. Allow Firewall Access**
- Go to **System Settings → Network → Firewall** (if enabled)
- Click **Options** or **Firewall Options**
- Find "localshare" and set to **Allow incoming connections**
- If not listed, click **+** and add `/Applications/localshare.app`

✅ **4. Disable VPN temporarily**
VPNs can block local network connections:
```bash
# Check if VPN is active
scutil --nc list
```
Disconnect VPN while using LocalShare

---

### Issue 2: Android "Connection refused" Error

**Error Message:**
```
Error: SocketException: Connection refused (OS Error: Connection refused, errno = 111)
```

**Solutions:**

✅ **1. Verify Both Devices on Same Network**
```
macOS device: 10.24.25.105
Android device: 10.24.25.122
```
Both devices should have IPs in the same subnet (10.24.25.x) ✅

✅ **2. Check macOS Firewall**
On the receiving Mac:
```bash
# Check firewall status
sudo /usr/libexec/ApplicationFirewall/socketfilterfw --getglobalstate

# If enabled, allow LocalShare
sudo /usr/libexec/ApplicationFirewall/socketfilterfw --add /Applications/localshare.app
sudo /usr/libexec/ApplicationFirewall/socketfilterfw --unblock /Applications/localshare.app
```

✅ **3. Test Port 8080 Manually**
On macOS (receiving device):
```bash
# Start a simple test server
python3 -m http.server 8080
```

On Android, use a browser and try: `http://10.24.25.105:8080`
- If this works → LocalShare app issue
- If this fails → Network/firewall issue

✅ **4. Reinstall Updated APK**
Transfer and install the latest APK:
```bash
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

✅ **5. Grant Android Permissions**
On Android device:
- Open **Settings → Apps → LocalShare**
- Grant all permissions (Storage, Network, Files)
- Clear app cache and restart

---

## 🔍 Step-by-Step Connection Test

### On macOS (Receiver):

**Step 1:** Launch LocalShare
```bash
open /Applications/localshare.app
```

**Step 2:** Click "Receive Files"
- Note the IP address shown (e.g., `10.24.25.105:8080`)
- Server should show "Server started successfully"

**Step 3:** Verify server is running
```bash
# Open new terminal
lsof -i :8080
```
You should see LocalShare listening on port 8080

**Step 4:** Test local access
```bash
curl http://localhost:8080
# or
curl http://10.24.25.105:8080
```

### On Android (Sender):

**Step 1:** Launch LocalShare

**Step 2:** Click "Send Files"

**Step 3:** Enter receiver's IP: `10.24.25.105`

**Step 4:** Select files and send

---

## 🌐 Network Diagnostics

### Check Network Connectivity

**From macOS to Android:**
```bash
ping 10.24.25.122
```

**From Android to macOS:**
Install a terminal app (Termux) and run:
```bash
ping 10.24.25.105
```

Both should respond with 0% packet loss.

### Check Port Connectivity

**On macOS (test if port 8080 is reachable):**
```bash
# Install nmap if needed
brew install nmap

# Scan from another device
nmap -p 8080 10.24.25.105
```

Should show: `8080/tcp open http-proxy`

---

## 🔒 Firewall Configuration

### macOS Firewall Rules

**Option 1: Allow through GUI**
1. System Settings → Network → Firewall
2. Click "Options"
3. Add localshare.app
4. Set to "Allow incoming connections"

**Option 2: Command Line**
```bash
# Check firewall status
sudo /usr/libexec/ApplicationFirewall/socketfilterfw --getglobalstate

# List apps
sudo /usr/libexec/ApplicationFirewall/socketfilterfw --listapps

# Add LocalShare
sudo /usr/libexec/ApplicationFirewall/socketfilterfw --add /Applications/localshare.app

# Allow incoming connections
sudo /usr/libexec/ApplicationFirewall/socketfilterfw --unblock /Applications/localshare.app

# Restart firewall (if needed)
sudo /usr/libexec/ApplicationFirewall/socketfilterfw --setglobalstate off
sudo /usr/libexec/ApplicationFirewall/socketfilterfw --setglobalstate on
```

### Android Network Settings

1. **Check WiFi:** Settings → WiFi → Verify connected to same network
2. **Disable Mobile Data:** Ensure only WiFi is active
3. **Battery Optimization:** Disable for LocalShare to prevent connection drops
4. **Private DNS:** Disable if enabled (Settings → Network → Private DNS → Off)

---

## ⚡ Quick Fix Checklist

### Before Every Transfer:

- [ ] Both devices on same WiFi network
- [ ] VPN disabled on both devices  
- [ ] Mobile data disabled on Android
- [ ] Firewall allows LocalShare on macOS
- [ ] Port 8080 not used by other apps
- [ ] LocalShare has all permissions granted
- [ ] Using correct IP address format: `10.24.25.105` (no http://, no :8080)

### If Still Not Working:

1. **Restart both apps completely**
   - Force quit and relaunch
   
2. **Restart WiFi on both devices**
   - Toggle WiFi off/on
   
3. **Try reversed roles**
   - Make Android the receiver
   - Make macOS the sender
   
4. **Check router settings**
   - Disable AP Isolation
   - Disable Guest Network isolation
   - Ensure both devices on same subnet

5. **Use Ethernet if available**
   - Wired connections are more reliable

---

## 🐛 Debug Mode

### Enable Verbose Logging

**macOS - View Console Logs:**
```bash
# Run app from terminal to see logs
/Applications/localshare.app/Contents/MacOS/localshare
```

**Android - View Logcat:**
```bash
# Connect via USB with debugging enabled
adb logcat | grep -i "localshare\|flutter"
```

### Test Server Manually

**macOS - Start test HTTP server:**
```bash
python3 << 'EOF'
from http.server import HTTPServer, SimpleHTTPRequestHandler
import socket

hostname = socket.gethostbyname(socket.gethostname())
print(f"Server starting on {hostname}:8080")

server = HTTPServer(('0.0.0.0', 8080), SimpleHTTPRequestHandler)
print("Server is running...")
server.serve_forever()
EOF
```

Then test from Android browser: `http://10.24.25.105:8080`

---

## 📱 Alternative Connection Methods

### If Direct Connection Fails:

**Option 1: Use Hotspot**
- Create hotspot on macOS
- Connect Android to that hotspot
- Note new IP addresses

**Option 2: USB Tethering**
- Connect Android to Mac via USB
- Enable USB tethering on Android
- Use tethered network for transfer

**Option 3: Bluetooth (slower)**
- Pair devices via Bluetooth
- Use system sharing features

---

## ✅ Successful Connection Indicators

You know it's working when:

✅ Receiver shows: "Server started on 10.24.25.105:8080"
✅ Sender can enter IP without immediate error
✅ File picker opens after entering IP
✅ Progress bar appears during transfer
✅ File appears in receiver's LocalShare folder

---

## 🆘 Still Having Issues?

### Gather This Info:

1. **macOS Version:** `sw_vers`
2. **Android Version:** Settings → About Phone
3. **WiFi Network Name:** Same on both?
4. **Router Model:** What router are you using?
5. **Error Message:** Exact text of error
6. **IP Addresses:** Both devices
7. **Firewall Status:** Enabled/disabled?

### Common Router Issues:

- **AP Isolation enabled:** Prevents devices from seeing each other
- **Guest Network:** Devices on guest networks often can't communicate
- **VLANs:** Multiple networks on same WiFi
- **Proxy/Filtering:** Corporate/school networks may block

---

## 🎉 Success Tips

Once connected successfully:

- **Save IP addresses** for quick access
- **Keep both apps open** during transfer
- **Use 5GHz WiFi** for faster speeds
- **Stay close to router** for stability
- **Avoid concurrent transfers** to prevent slowdown

---

**For more help, check the main README.md and USER_GUIDE.md**
