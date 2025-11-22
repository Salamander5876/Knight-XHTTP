# Knight-XHTTP Troubleshooting Guide

## Server Issues

### Xray Service Won't Start

**Symptoms**: `systemctl status xray` shows failed or inactive

**Solutions**:

1. **Check configuration syntax**:
```bash
xray run -test -c /usr/local/etc/xray/config.json
```

2. **View error logs**:
```bash
sudo journalctl -u xray -n 50 --no-pager
```

3. **Common issues**:
   - Invalid JSON syntax
   - Missing private key
   - Port already in use
   - Permissions issues

4. **Fix permissions**:
```bash
sudo chown -R nobody:nogroup /usr/local/etc/xray
sudo chmod 755 /usr/local/etc/xray
sudo chmod 644 /usr/local/etc/xray/config.json
```

### Port 443 Already in Use

**Check what's using the port**:
```bash
sudo lsof -i :443
sudo netstat -tulpn | grep :443
```

**Common culprits**:
- Nginx/Apache web server
- Another VPN service
- Certbot standalone

**Solutions**:

1. **Stop conflicting service**:
```bash
sudo systemctl stop nginx
sudo systemctl disable nginx
```

2. **Use different port**:
Edit `/usr/local/etc/xray/config.json` and change port to 8443 or other

3. **Configure port forwarding** if using non-standard port

### Firewall Blocking Connections

**Check firewall status**:
```bash
sudo ufw status verbose
```

**Allow Xray port**:
```bash
sudo ufw allow 443/tcp
sudo ufw reload
```

**Disable firewall temporarily** (for testing):
```bash
sudo ufw disable
# Test connection
sudo ufw enable  # Re-enable after testing
```

### High CPU/Memory Usage

**Monitor resources**:
```bash
top -p $(pgrep xray)
```

**Solutions**:

1. **Check for DDoS**:
```bash
sudo netstat -ntu | awk '{print $5}' | cut -d: -f1 | sort | uniq -c | sort -n
```

2. **Limit connections** in config:
```json
"policy": {
  "levels": {
    "0": {
      "connIdle": 300,
      "downlinkOnly": 0,
      "handshake": 4,
      "uplinkOnly": 0
    }
  }
}
```

3. **Upgrade VPS** if consistently high usage

### Connection Drops Frequently

**Possible causes**:
- VPS network issues
- DPI interference
- Resource exhaustion

**Debugging**:

1. **Check system logs**:
```bash
sudo dmesg | tail -50
```

2. **Monitor network**:
```bash
sudo tcpdump -i eth0 port 443 -n
```

3. **Test server stability**:
```bash
ping -c 100 8.8.8.8
```

4. **Adjust keepalive** in config:
```json
"xhttpSettings": {
  "mode": "auto",
  "keepAlivePeriod": 300
}
```

## Client Issues

### Can't Connect to Server

**Checklist**:
- [ ] Server is running: `systemctl status xray`
- [ ] Firewall allows traffic
- [ ] Correct server IP/port
- [ ] Valid UUID
- [ ] Correct protocol settings

**Test server connectivity**:
```bash
# From your local machine
telnet SERVER_IP 443
curl -v https://SERVER_IP
```

**Verify configuration matches**:
- UUID identical on client and server
- Port matches
- Protocol settings correct
- Security settings match

### "Connection Timeout" Error

**Causes**:
- Server unreachable
- Firewall blocking
- ISP blocking
- DNS issues

**Solutions**:

1. **Test basic connectivity**:
```bash
ping SERVER_IP
traceroute SERVER_IP
```

2. **Try different DNS**:
Change to Cloudflare DNS (1.1.1.1) or Google DNS (8.8.8.8)

3. **Check ISP blocking**:
- Try mobile hotspot
- Test from different network

4. **Increase timeout** in client settings

### Slow Connection Speed

**Diagnose**:

1. **Test baseline speed**:
```bash
# Without VPN
speedtest-cli

# With VPN
speedtest-cli
```

2. **Check server load**:
```bash
# On server
uptime
iostat
```

**Optimize**:

1. **Server-side**:
```bash
# Enable BBR
echo "net.core.default_qdisc=fq" | sudo tee -a /etc/sysctl.conf
echo "net.ipv4.tcp_congestion_control=bbr" | sudo tee -a /etc/sysctl.conf
sudo sysctl -p
```

2. **Client-side**:
- Close unnecessary applications
- Disable antivirus scanning
- Try wired connection

3. **Choose closer server**:
Lower latency = better speed

### Client Application Won't Start

#### Windows

**"Missing DLL" errors**:
1. Install [Visual C++ Redistributable](https://aka.ms/vs/17/release/vc_redist.x64.exe)
2. Restart computer

**Blocked by antivirus**:
1. Add exception in Windows Defender
2. Add exception in antivirus software

**Permission denied**:
1. Right-click Knight-XHTTP
2. Select "Run as Administrator"

#### Linux

**Library errors**:
```bash
# Check missing libraries
ldd knight-xhttp

# Install missing dependencies (Ubuntu/Debian)
sudo apt install libgtk-3-0 libwebkit2gtk-4.0-37
```

**Permission errors**:
```bash
chmod +x knight-xhttp
```

**AppArmor/SELinux blocking**:
```bash
# Temporarily disable (Ubuntu)
sudo systemctl stop apparmor

# Add exception
sudo aa-complain knight-xhttp
```

#### macOS

**"Cannot open because developer cannot be verified"**:
1. Right-click Knight-XHTTP
2. Select "Open"
3. Click "Open" in dialog

Or via Terminal:
```bash
xattr -cr /Applications/Knight-XHTTP.app
```

**Permission errors**:
Grant network permissions in System Preferences → Security & Privacy

### System Proxy Not Working

**Windows**:

1. **Check proxy settings**:
   - Settings → Network & Internet → Proxy
   - Should show `127.0.0.1:10809`

2. **Reset proxy**:
```cmd
netsh winhttp reset proxy
```

3. **Manual configuration**:
```cmd
netsh winhttp set proxy 127.0.0.1:10809
```

**Linux**:

1. **Check environment variables**:
```bash
echo $http_proxy
echo $https_proxy
```

2. **Set manually**:
```bash
export http_proxy="http://127.0.0.1:10809"
export https_proxy="http://127.0.0.1:10809"
```

3. **GNOME/KDE**:
Configure in system settings → Network → Proxy

**macOS**:

1. System Preferences → Network
2. Select active network
3. Advanced → Proxies
4. Enable Web Proxy/Secure Web Proxy
5. Set to `127.0.0.1:10809`

### DNS Leaks

**Test for leaks**:
Visit https://dnsleaktest.com while connected

**Fix**:

1. **Use custom DNS** in settings:
   - Cloudflare: `1.1.1.1`
   - Google: `8.8.8.8`
   - Quad9: `9.9.9.9`

2. **Enable DNS over HTTPS**:
In browser settings, enable DoH

3. **Server-side DNS**:
Add to Xray config:
```json
"dns": {
  "servers": [
    "1.1.1.1",
    "8.8.8.8"
  ]
}
```

## Advanced Diagnostics

### Capture Xray Traffic

**Server-side**:
```bash
sudo tcpdump -i eth0 -w capture.pcap port 443
```

**Analyze with Wireshark**:
```bash
wireshark capture.pcap
```

### Debug Logging

**Enable debug mode**:

Server (`/usr/local/etc/xray/config.json`):
```json
"log": {
  "loglevel": "debug",
  "access": "/var/log/xray/access.log",
  "error": "/var/log/xray/error.log"
}
```

Client:
```bash
knight-xhttp --debug
```

**View logs**:
```bash
# Server
tail -f /var/log/xray/error.log

# Client (location varies by OS)
tail -f ~/.knight-xhttp/logs/app.log
```

### Test Configuration

**Server**:
```bash
# Test config without starting
xray run -test -c /usr/local/etc/xray/config.json

# Test with verbose output
xray run -c /usr/local/etc/xray/config.json -loglevel debug
```

**Client**:
Use built-in connection test feature in UI

### Network Diagnostics

**MTU issues**:
```bash
# Find optimal MTU
ping -M do -s 1472 SERVER_IP

# Set MTU (if needed)
sudo ip link set dev eth0 mtu 1400
```

**Routing issues**:
```bash
# Check routing table
ip route show

# Trace route
traceroute SERVER_IP
mtr SERVER_IP
```

## Common Error Messages

### "UUID format invalid"
- Ensure UUID is valid RFC 4122 format
- Check for extra spaces or characters
- Generate new UUID: `cat /proc/sys/kernel/random/uuid`

### "TLS handshake timeout"
- Verify Reality public key matches server
- Check server name (SNI) is correct
- Ensure system time is synchronized

### "Connection reset by peer"
- Server may be down
- Firewall dropping packets
- DPI detection (try different dest site)

### "Too many open files"
Server needs higher limits:
```bash
# Temporary
ulimit -n 65535

# Permanent
echo "* soft nofile 65535" | sudo tee -a /etc/security/limits.conf
echo "* hard nofile 65535" | sudo tee -a /etc/security/limits.conf
```

## Getting Help

If issues persist:

1. **Gather information**:
   - OS version
   - Client version
   - Server configuration (sanitized)
   - Error messages
   - Logs

2. **Search existing issues**:
   https://github.com/Salamander5876/Knight-XHTTP/issues

3. **Create new issue** with:
   - Clear description
   - Steps to reproduce
   - Expected vs actual behavior
   - Relevant logs
   - System information

4. **Community support**:
   - Discussions: https://github.com/Salamander5876/Knight-XHTTP/discussions

## Preventive Measures

### Regular Maintenance

**Server**:
```bash
# Weekly tasks
sudo apt update && sudo apt upgrade -y
./manage.sh  # Option 9: Backup
./manage.sh  # Option 8: Update Xray

# Monitor logs
tail -100 /var/log/xray/access.log
```

**Client**:
- Check for updates weekly
- Clear cache monthly
- Backup profiles

### Monitoring

Set up monitoring script (server):
```bash
# Add to crontab
*/5 * * * * /root/monitor.sh
```

Monitor script checks:
- Xray service status
- Port accessibility
- Resource usage
- Log for errors

### Security

- Change default ports
- Use strong UUIDs
- Enable fail2ban
- Regular security updates
- Monitor access logs for suspicious activity

---

**Still having issues?** Open an issue: https://github.com/Salamander5876/Knight-XHTTP/issues
