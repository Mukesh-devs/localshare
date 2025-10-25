# Network Connection Troubleshooting Guide

## Your Errors

### macOS (Receiver):
```
Error: DioException [connection error]: The connection errored: Connection failed
Error: SocketException: Connection failed (OS Error: Operation not permitted, errno = 1), 
address = 10.24.25.105, port = 8080
```

### Android (Sender):
```
Error: DioException [connection error]: The connection errored: Connection refused
Error: SocketException: Connection refused (OS Error: Connection refused, errno = 111), 
address = 10.24.25.122, port = 52232
```

---

## ✅ Solution Steps

### Step 1: Install Updated Builds

**IMPORTANT:** You need to install the NEW builds that include network permissions!

#### macOS (New build created at 21:49):
```bash
# First, completely remove the old app
rm -rf /Applications/localshare.app

# Install the NEW build with network entitlements
cp -r build/macos/Build/Products/Release/localshare.app /Applications/

# Launch it
open /Applications/localshare.app
```

#### Android (New build created at 21:50):
```bash
# Uninstall old version first
adb uninstall com.localshare.localshare

# Install NEW version
adb install build/app/outputs/flutter-apk/app-release.apk
```

Or manually:
1. Uninstall LocalShare from your Android device
2. Transfer the NEW APK: `build/app/outputs/flutter-apk/app-release.apk`
3. Install it

---

### Step 2: Configure macOS Firewall

The "Operation not permitted" error means macOS firewall is blocking the app.

#### Option A: Allow Through Firewall (Recommended)
1. Open **System Preferences** → **Security & Privacy** → **Firewall**
2. Click **Firewall Options**
3. Click **+** to add an application
4. Navigate to `/Applications/localshare.app`
5. Click **Add**
6. Set to **Allow incoming connections**
7. Click **OK**

#### Option B: Temporarily Disable Firewall (Testing Only)
1. Open **System Preferences** → **Security & Privacy** → **Firewall**
2. Click lock icon and authenticate
3. Click **Turn Off Firewall**
4. Test the app
5. **Re-enable after testing!**

---

### Step 3: Verify Network Connection

Both devices MUST be on the same network!

#### Check on macOS:
```bash
# Get your IP address
ifconfig | grep "inet " | grep -v 127.0.0.1

# Should show something like: inet 10.24.25.105
```

#### Check on Android:
1. Open **Settings** → **WiFi**
2. Tap on connected network
3. Check IP address (should start with same numbers as Mac, e.g., 10.24.25.xxx)

#### Verify they're on same subnet:
- macOS IP: `10.24.25.105` ✅
- Android IP: `10.24.25.122` ✅
- Both start with `10.24.25` → Same network! ✅

---

### Step 4: Test the Connection

#### On macOS (Receiver):
1. Launch the NEW LocalShare app
2. Tap **"Receive Files"**
3. Note the IP shown (e.g., `10.24.25.105:8080`)
4. **Check if server started successfully** - it should show "Server running"

#### Test Server from Terminal:
```bash
# On the Mac, test if port 8080 is listening
lsof -i :8080

# Should show: localsh (PID) ... TCP *:http-alt (LISTEN)
```

#### On Android (Sender):
1. Launch LocalShare
2. Tap **"Send Files"**
3. Enter Mac's IP: `10.24.25.105`
4. Select a small file first (test with a small file)
5. Tap **"Send"**

---

## 🔍 Diagnosing Specific Errors

### "Operation not permitted" (errno = 1)
**Cause:** macOS firewall blocking the app OR missing network entitlements

**Solutions:**
1. ✅ Install the NEW build (created at 21:49) - has entitlements
2. ✅ Add to firewall exceptions (see Step 2)
3. Check Console.app for sandboxing errors:
   ```bash
   log show --predicate 'process == "localshare"' --last 5m | grep sandbox
   ```

### "Connection refused" (errno = 111)
**Cause:** Server not running OR wrong IP address OR firewall blocking

**Solutions:**
1. ✅ Verify server is actually running on macOS
2. ✅ Double-check IP address matches exactly
3. ✅ Try pinging the Mac from Android:
   - Install **Ping** app from Play Store
   - Ping `10.24.25.105`
   - Should get replies

---

## 🧪 Step-by-Step Testing

### Test 1: Verify Server Starts
```bash
# On macOS, check the logs
log stream --predicate 'process == "localshare"' --level debug

# Look for: "Server started at http://10.24.25.105:8080"
```

### Test 2: Test from Mac to Mac
```bash
# While server is running on LocalShare:
curl http://localhost:8080/ping

# Should return: pong
```

### Test 3: Test from Mac to Mac (via IP)
```bash
# Replace with YOUR Mac's IP:
curl http://10.24.25.105:8080/ping

# Should return: pong
```

### Test 4: Test from Android
If the Mac tests work but Android doesn't:
1. Check Android app has INTERNET permission
2. Check both devices are on WiFi (not cellular)
3. Try restarting Android WiFi

---

## 🔧 Advanced Troubleshooting

### Check if Port 8080 is Already in Use
```bash
# On macOS:
lsof -i :8080

# If another app is using it, kill it or change LocalShare port
```

### Verify Network Connectivity
```bash
# On macOS, ping Android:
ping 10.24.25.122

# Should get replies
```

### Check macOS Security Settings
```bash
# See if app is sandboxed correctly:
codesign -d --entitlements - /Applications/localshare.app

# Should show network.server and network.client = true
```

### Test with Different Network
If nothing works:
1. Create a WiFi hotspot on Mac
2. Connect Android to Mac's hotspot
3. Try again

---

## 📋 Checklist

Before asking for help, verify:

- [ ] Both apps are the NEW builds (Oct 23 21:49-21:50)
- [ ] Old apps were completely uninstalled
- [ ] Both devices on same WiFi network
- [ ] macOS firewall allows LocalShare
- [ ] Server shows "Server running" on receive screen
- [ ] IP addresses are in same subnet (e.g., 10.24.25.xxx)
- [ ] `curl http://localhost:8080/ping` works on Mac
- [ ] No VPN running on either device
- [ ] No other app using port 8080

---

## 🚀 Quick Fix (Most Common)

**90% of connection issues are solved by:**

1. **Uninstall old versions completely**
2. **Install NEW builds** (created at 21:49-21:50)
3. **Allow through macOS firewall**
4. **Restart both apps**

---

## 📞 If Still Not Working

Provide this information:

1. macOS version: `sw_vers`
2. Android version
3. Network info:
   ```bash
   # On Mac:
   ifconfig en0 | grep inet
   networksetup -listallhardwareports
   ```
4. Firewall status:
   ```bash
   # On Mac:
   sudo /usr/libexec/ApplicationFirewall/socketfilterfw --getglobalstate
   ```
5. Port test:
   ```bash
   lsof -i :8080
   curl http://localhost:8080/ping
   ```
6. Console errors:
   ```bash
   log show --predicate 'process == "localshare"' --last 5m
   ```

---

## 💡 Alternative: Use Different Port

If port 8080 is blocked, you can modify the code to use a different port:

Edit `lib/services/file_transfer_service.dart`:
```dart
static const int defaultPort = 8888;  // Change from 8080
```

Then rebuild both apps.

---

**Most likely fix: Install the NEW builds and configure macOS firewall!** 🔥
