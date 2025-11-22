# Knight-XHTTP Quick Start Guide

Get up and running with Knight-XHTTP in 5 minutes!

## 📋 Prerequisites

### Server Requirements
- VPS with Ubuntu 20.04+ or Debian 11+
- Public IP address
- Root/sudo access
- At least 512MB RAM

### Client Requirements
- Windows 10+, Linux, or macOS 10.15+
- 256MB free RAM
- Internet connection

## 🚀 Server Setup (3 minutes)

### 1. Connect to Your VPS

```bash
ssh root@YOUR_VPS_IP
```

### 2. Run Installation Script

```bash
wget -O install.sh https://raw.githubusercontent.com/yourusername/knight-xhttp/main/server/scripts/install.sh
chmod +x install.sh
sudo ./install.sh
```

### 3. Save Connection Info

After installation completes, you'll see:
- ✅ Connection string (starts with `vless://`)
- ✅ QR code
- ✅ Server details

**Important**: Save the connection string or take a screenshot of the QR code!

Connection info is saved to `/root/knight-xhttp-info.txt`

## 💻 Client Setup (2 minutes)

### Windows

1. **Download**
   - Get latest release: [knight-xhttp-windows.exe](https://github.com/yourusername/knight-xhttp/releases)

2. **Install**
   - Run the installer
   - Follow installation wizard

3. **Launch**
   - Open Knight-XHTTP from Start Menu

### Linux

```bash
# Download
wget https://github.com/yourusername/knight-xhttp/releases/latest/download/knight-xhttp-linux-amd64.tar.gz

# Extract
tar -xzf knight-xhttp-linux-amd64.tar.gz

# Make executable
chmod +x knight-xhttp

# Run
./knight-xhttp
```

### macOS

1. Download DMG for your Mac:
   - [Intel](https://github.com/yourusername/knight-xhttp/releases/latest/download/knight-xhttp-darwin-amd64.dmg)
   - [Apple Silicon](https://github.com/yourusername/knight-xhttp/releases/latest/download/knight-xhttp-darwin-arm64.dmg)

2. Open DMG and drag to Applications

3. Launch from Applications folder

## 🔗 Connect to VPN

### Method 1: Connection String (Recommended)

1. Open Knight-XHTTP client
2. Click **Profiles** tab
3. Click **➕ Add Profile**
4. Paste your `vless://` connection string
5. Click **Import**
6. Go to **Connection** tab
7. Select your profile
8. Click **🔒 Connect**

### Method 2: QR Code

1. Click **Profiles** → **Scan QR Code**
2. Show the QR code from server installation
3. Configuration imported automatically
4. Connect from **Connection** tab

### Method 3: JSON Config

1. Copy `/root/knight-xhttp-client.json` from server
2. Click **Profiles** → **Import from File**
3. Select the JSON file
4. Connect from **Connection** tab

## ✅ Verify Connection

### Check Status
- Green indicator in top-right = Connected ✅
- Red indicator = Disconnected ❌

### Test Your IP
Visit: https://whatismyipaddress.com

Should show your VPS IP address, not your real IP.

### Check Speed
Go to **Statistics** tab to see:
- Upload/download speeds
- Total data transferred
- Connection latency

## 🎯 Common Tasks

### View Server Status

```bash
# On your VPS
sudo systemctl status xray
```

### View Server Logs

```bash
sudo journalctl -u xray -f
```

### Server Management

```bash
# On your VPS
sudo ./manage.sh
```

Menu options:
1. Show connection info
2. Add new user
3. Remove user
4. List users
5. View server status
6. View real-time logs
7. View statistics
8. Update Xray-core
9. Backup configuration
10. Restore configuration
11. Restart service
12. Uninstall

### Add Another User (Server)

```bash
sudo ./manage.sh
# Select option 2: Add new user
# Enter username
# Save the generated connection string
```

## 🔧 Troubleshooting

### Can't Connect

**Server-side checks**:
```bash
# Is Xray running?
sudo systemctl status xray

# Is port open?
sudo ufw status

# Test port
sudo lsof -i :443
```

**Client-side checks**:
- Verify connection string is correct
- Check server IP is accessible: `ping YOUR_VPS_IP`
- Try different network (mobile hotspot)

### Slow Speed

**Optimize server**:
```bash
# BBR should be enabled automatically
# Verify:
sysctl net.ipv4.tcp_congestion_control
# Should return: bbr
```

**Optimize client**:
- Choose server closer to you
- Close unnecessary applications
- Check **Statistics** tab for issues

### Connection Drops

**Enable Auto-Reconnect**:
1. Go to **Settings** tab
2. Enable **Auto-connect on startup**
3. Enable **Kill Switch** (optional)

**Check server stability**:
```bash
# On VPS
uptime
free -h
```

## 📱 Mobile Setup

For iOS/Android, use compatible clients:
- **iOS**: Shadowrocket, Stash
- **Android**: v2rayNG, SagerNet

Import the same `vless://` connection string.

## 🛡️ Security Tips

✅ **Do**:
- Use strong VPS password
- Enable firewall
- Regular updates
- Enable Kill Switch
- Use DNS over HTTPS

❌ **Don't**:
- Share your connection string publicly
- Use same config on many devices
- Ignore security updates
- Connect to untrusted networks without VPN

## 📚 Next Steps

- [Read full documentation](docs/README.md)
- [Server installation guide](docs/server-installation.md)
- [Client user guide](docs/client-guide.md)
- [Troubleshooting guide](docs/troubleshooting.md)

## 💬 Get Help

- **GitHub Issues**: https://github.com/yourusername/knight-xhttp/issues
- **Documentation**: https://github.com/yourusername/knight-xhttp/wiki
- **Email**: support@knight-xhttp.com

## 🎉 You're All Set!

Enjoy secure, private browsing with Knight-XHTTP!

---

**Pro Tips**:
- Bookmark your server IP for easy access
- Keep backups of your configuration
- Monitor server resources in busy times
- Join our community for tips and updates
