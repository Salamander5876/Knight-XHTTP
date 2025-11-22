# Knight-XHTTP Client User Guide

## Installation

### Windows

1. Download `knight-xhttp-windows-amd64.exe` from [Releases](https://github.com/Salamander5876/Knight-XHTTP/releases)
2. Run the installer
3. Follow installation wizard
4. Launch Knight-XHTTP from Start Menu

### Linux

```bash
# Download and extract
wget https://github.com/Salamander5876/Knight-XHTTP/releases/download/v1.0.0/knight-xhttp-linux-amd64.tar.gz
tar -xzf knight-xhttp-linux-amd64.tar.gz

# Make executable
chmod +x knight-xhttp

# Run
./knight-xhttp
```

For system-wide installation:
```bash
sudo mv knight-xhttp /usr/local/bin/
sudo chmod +x /usr/local/bin/knight-xhttp
```

### macOS

1. Download `knight-xhttp-darwin-amd64.dmg` (Intel) or `knight-xhttp-darwin-arm64.dmg` (Apple Silicon)
2. Open DMG file
3. Drag Knight-XHTTP to Applications folder
4. Launch from Applications

## Quick Start

### 1. Import Server Configuration

You can import server configuration in three ways:

#### Method A: Connection String
1. Open Knight-XHTTP
2. Go to **Profiles** tab
3. Click **Add Profile**
4. Paste your `vless://` connection string
5. Click **Import**

#### Method B: QR Code
1. Go to **Profiles** tab
2. Click **Scan QR Code**
3. Point camera at server QR code
4. Configuration imported automatically

#### Method C: JSON File
1. Save server configuration as JSON file
2. Go to **Profiles** tab
3. Click **Import from File**
4. Select your JSON file

### 2. Connect to Server

1. Go to **Connection** tab
2. Select your profile from dropdown
3. Click **Connect** button
4. Wait for connection to establish
5. Green status indicator shows you're connected

### 3. Verify Connection

Check connection status:
- Status indicator in top-right corner
- **Statistics** tab shows real-time traffic
- Test by visiting https://whatismyipaddress.com

## Features

### Connection Panel

- **Quick Connect**: One-click connection to selected profile
- **Auto-Reconnect**: Automatically reconnects if connection drops
- **Profile Selection**: Choose from multiple server profiles
- **Connection Status**: Real-time connection status indicator

### Profiles Management

- **Add Profile**: Import new server configurations
- **Edit Profile**: Modify existing profiles
- **Delete Profile**: Remove unwanted profiles
- **Export Profile**: Share configuration with others

### Statistics

Real-time connection metrics:
- **Upload Speed**: Current upload rate
- **Download Speed**: Current download rate
- **Total Traffic**: Cumulative data transferred
- **Latency**: Ping time to server
- **Connection Time**: Duration of current session

### Settings

#### Connection Settings
- **Auto-connect on startup**: Connect automatically when app starts
- **Kill Switch**: Block all traffic if VPN disconnects
- **System Proxy**: Configure system-wide proxy automatically

#### Network Settings
- **Custom DNS**: Use custom DNS servers
- **Split Tunneling**: Route specific apps through VPN
- **Proxy Ports**: Configure local SOCKS5/HTTP ports

#### Advanced Settings
- **Log Level**: Control logging verbosity
- **Connection Timeout**: Adjust timeout settings
- **Buffer Size**: Tune performance parameters

## Using the VPN

### System-Wide VPN

Enable **System Proxy** in Settings to route all system traffic through VPN.

### Application-Specific VPN

Configure individual applications to use local proxy:

- **SOCKS5**: `127.0.0.1:10808`
- **HTTP**: `127.0.0.1:10809`

#### Browser Configuration

**Firefox**:
1. Settings → Network Settings
2. Manual proxy configuration
3. SOCKS Host: `127.0.0.1` Port: `10808`
4. Select "SOCKS v5"

**Chrome/Edge**:
Use system proxy or configure via command line:
```bash
chrome.exe --proxy-server="socks5://127.0.0.1:10808"
```

### Split Tunneling

Route specific applications through VPN:

1. Go to **Settings** → **Split Tunneling**
2. Enable split tunneling
3. Select mode:
   - **Whitelist**: Only selected apps use VPN
   - **Blacklist**: All apps except selected use VPN
4. Add applications to list

## Troubleshooting

### Connection Fails

**Check server status**:
- Verify server is running: `systemctl status xray`
- Test server connectivity: `ping YOUR_SERVER_IP`

**Check firewall**:
- Ensure port 443 is open
- Disable local firewall temporarily to test

**Verify configuration**:
- Ensure UUID matches server
- Check server address and port
- Verify protocol settings

### Slow Connection

**Optimize settings**:
1. Try different server location
2. Check server load in Statistics
3. Adjust buffer size in Advanced settings

**Check network**:
- Test base internet speed
- Verify no local bandwidth limits
- Check server bandwidth

### Application Won't Start

**Windows**:
- Run as Administrator
- Check antivirus isn't blocking
- Verify .NET runtime installed

**Linux**:
```bash
# Check permissions
chmod +x knight-xhttp

# Check dependencies
ldd knight-xhttp

# Run with debug logging
./knight-xhttp --debug
```

**macOS**:
- Allow in Security & Privacy settings
- Grant necessary permissions (Network)
- Check Console.app for errors

### Logs and Debugging

View application logs:

**Windows**: `%APPDATA%\knight-xhttp\logs\`
**Linux**: `~/.knight-xhttp/logs/`
**macOS**: `~/Library/Logs/knight-xhttp/`

Enable debug mode:
```bash
knight-xhttp --debug
```

## Advanced Usage

### Command Line Options

```bash
knight-xhttp [options]

Options:
  --config PATH     Use custom config file
  --debug           Enable debug logging
  --no-gui          Run in headless mode
  --profile NAME    Auto-connect to profile
  --help            Show help message
```

### Configuration File

Config location:
- **Windows**: `%APPDATA%\knight-xhttp\config.json`
- **Linux**: `~/.knight-xhttp/config.json`
- **macOS**: `~/Library/Application Support/knight-xhttp/config.json`

### API Access

Knight-XHTTP exposes a local REST API:

```bash
# Get status
curl http://127.0.0.1:9090/api/status

# Get statistics
curl http://127.0.0.1:9090/api/stats

# Connect
curl -X POST http://127.0.0.1:9090/api/connect -d '{"profile":"Server1"}'

# Disconnect
curl -X POST http://127.0.0.1:9090/api/disconnect
```

## Tips and Best Practices

### Security
- ✅ Use strong, unique passwords
- ✅ Enable Kill Switch to prevent leaks
- ✅ Keep software updated
- ✅ Don't share credentials
- ❌ Don't use public WiFi without VPN

### Performance
- Use server closest to you for best speed
- Enable BBR on server for better throughput
- Close unnecessary applications
- Monitor Statistics tab for issues

### Privacy
- Clear browser cache/cookies regularly
- Use private browsing mode
- Verify IP address after connecting
- Check for DNS leaks: https://dnsleaktest.com

## FAQ

**Q: What is VLESS + XHTTP?**
A: Latest VPN protocol combining VLESS efficiency with XHTTP transport for maximum stealth.

**Q: Is this free?**
A: Client is free. You need your own VPS server (typically $5-10/month).

**Q: Can I use multiple servers?**
A: Yes! Add multiple profiles and switch between them.

**Q: Does this work in China?**
A: XHTTP + Reality is designed to bypass advanced censorship, but effectiveness varies.

**Q: Is it secure?**
A: Yes. Uses TLS 1.3 encryption with Reality protocol masquerading.

**Q: Can I use this for torrenting?**
A: Check your VPS provider's ToS. Configure split tunneling to route only torrent client.

## Support

- **Documentation**: https://github.com/Salamander5876/Knight-XHTTP/wiki
- **GitHub Issues**: https://github.com/Salamander5876/Knight-XHTTP/issues
- **Community**: https://github.com/Salamander5876/Knight-XHTTP/discussions
