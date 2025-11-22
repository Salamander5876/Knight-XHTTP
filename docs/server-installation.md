# Knight-XHTTP Server Installation Guide

## Prerequisites

- VPS with Ubuntu 20.04/22.04 or Debian 11/12
- Root or sudo access
- At least 512MB RAM
- 10GB disk space
- Public IP address

## Quick Installation

The fastest way to install Knight-XHTTP server:

```bash
wget -O install.sh https://raw.githubusercontent.com/Salamander5876/Knight-XHTTP/main/server/scripts/install.sh
chmod +x install.sh
sudo ./install.sh
```

## What Gets Installed

The installation script will:

1. ✅ Update system packages
2. ✅ Install dependencies (curl, wget, unzip, qrencode, etc.)
3. ✅ Install latest Xray-core
4. ✅ Generate security keys and credentials
5. ✅ Configure VLESS + XHTTP + Reality protocol
6. ✅ Set up firewall rules (UFW)
7. ✅ Optimize system for VPN performance (BBR, TCP tuning)
8. ✅ Configure log rotation
9. ✅ Create systemd service
10. ✅ Display connection information and QR code

## Manual Installation Steps

If you prefer manual installation:

### 1. Install Dependencies

```bash
sudo apt update && sudo apt upgrade -y
sudo apt install -y curl wget unzip tar gzip qrencode jq ufw fail2ban ca-certificates openssl
```

### 2. Install Xray-core

```bash
bash -c "$(curl -L https://github.com/XTLS/Xray-install/raw/main/install-release.sh)" @ install
```

### 3. Configure Xray

Create `/usr/local/etc/xray/config.json` with your VLESS + XHTTP configuration.

### 4. Start Xray Service

```bash
sudo systemctl enable xray
sudo systemctl start xray
```

## Post-Installation

### Getting Connection Information

After installation, all connection details are saved in:
- `/root/knight-xhttp-info.txt` - Full connection information
- `/root/knight-xhttp-client.json` - Client configuration JSON
- `/root/.knight-xhttp-env` - Environment variables

View connection info:
```bash
cat /root/knight-xhttp-info.txt
```

### Managing the Service

```bash
# Check status
sudo systemctl status xray

# View logs
sudo journalctl -u xray -f

# Restart service
sudo systemctl restart xray

# Stop service
sudo systemctl stop xray
```

### Server Management

Use the management script for advanced operations:

```bash
sudo ./manage.sh
```

This provides a menu for:
- Adding/removing users
- Viewing statistics
- Updating Xray-core
- Backup/restore configuration

## Firewall Configuration

The installation automatically configures UFW:

```bash
# View firewall status
sudo ufw status

# Allow additional ports if needed
sudo ufw allow 8080/tcp
```

## Security Hardening

Additional security recommendations:

### 1. Change SSH Port

Edit `/etc/ssh/sshd_config`:
```
Port 2222
```

Then restart SSH:
```bash
sudo systemctl restart sshd
sudo ufw allow 2222/tcp
```

### 2. Enable Fail2Ban

Fail2Ban is installed automatically. Check status:
```bash
sudo systemctl status fail2ban
```

### 3. Regular Updates

Set up automatic security updates:
```bash
sudo apt install unattended-upgrades
sudo dpkg-reconfigure -plow unattended-upgrades
```

## Troubleshooting

### Xray Won't Start

Check logs:
```bash
sudo journalctl -u xray -n 50 --no-pager
```

Validate configuration:
```bash
xray run -test -c /usr/local/etc/xray/config.json
```

### Port Already in Use

Check what's using port 443:
```bash
sudo lsof -i :443
```

### Connection Issues

1. Verify Xray is running: `systemctl status xray`
2. Check firewall: `sudo ufw status`
3. Test port connectivity: `telnet YOUR_IP 443`
4. Review Xray logs: `journalctl -u xray -f`

## Performance Optimization

### BBR Congestion Control

Verify BBR is enabled:
```bash
sysctl net.ipv4.tcp_congestion_control
```

Should return: `net.ipv4.tcp_congestion_control = bbr`

### Monitor Performance

```bash
# CPU usage
top

# Memory usage
free -h

# Network stats
ss -s

# Disk I/O
iostat
```

## Updating Xray-core

Using management script:
```bash
sudo ./manage.sh
# Select option 8: Update Xray-core
```

Or manually:
```bash
bash -c "$(curl -L https://github.com/XTLS/Xray-install/raw/main/install-release.sh)" @ install
sudo systemctl restart xray
```

## Uninstallation

To completely remove Knight-XHTTP:

```bash
sudo ./uninstall.sh
```

Or via management script:
```bash
sudo ./manage.sh
# Select option 12: Uninstall
```

## Support

For issues and questions:
- GitHub Issues: https://github.com/Salamander5876/Knight-XHTTP/issues
- Documentation: https://github.com/Salamander5876/Knight-XHTTP/wiki
