# Knight-XHTTP Deployment Guide

Complete guide for deploying Knight-XHTTP in production.

## Table of Contents
1. [VPS Selection](#vps-selection)
2. [Server Deployment](#server-deployment)
3. [Client Distribution](#client-distribution)
4. [Production Optimization](#production-optimization)
5. [Monitoring & Maintenance](#monitoring--maintenance)
6. [Scaling](#scaling)

## VPS Selection

### Recommended Providers

**Budget-Friendly** ($3-5/month):
- [Vultr](https://vultr.com) - Multiple locations, good performance
- [DigitalOcean](https://digitalocean.com) - Easy to use, reliable
- [Linode](https://linode.com) - Great support, solid network

**Premium** ($10+/month):
- [AWS Lightsail](https://aws.amazon.com/lightsail/) - Amazon's network
- [Google Cloud](https://cloud.google.com) - Google's infrastructure
- [Azure](https://azure.microsoft.com) - Microsoft's cloud

**Privacy-Focused**:
- [Njalla](https://njal.la) - Anonymous registration
- [1984 Hosting](https://1984.hosting) - Privacy-oriented
- [OrangeWebsite](https://orangewebsite.com) - Offshore hosting

### Server Location Selection

Choose based on your needs:

**For China users**:
1. Hong Kong (best latency)
2. Japan (good speed)
3. Singapore (reliable)
4. US West Coast (budget option)

**For Russia users**:
1. Netherlands
2. Germany
3. Finland
4. UK

**For Middle East**:
1. Netherlands
2. Germany
3. France

**General rule**: Closer = faster, but may be more restricted

### Minimum Specifications

**Light use** (1-3 users):
- 1 vCPU
- 512MB RAM
- 10GB SSD
- 500GB bandwidth

**Medium use** (5-10 users):
- 1-2 vCPU
- 1GB RAM
- 20GB SSD
- 1TB bandwidth

**Heavy use** (10+ users):
- 2+ vCPU
- 2GB+ RAM
- 40GB SSD
- 2TB+ bandwidth

## Server Deployment

### Method 1: Automated Script (Recommended)

```bash
# Connect to VPS
ssh root@YOUR_VPS_IP

# Download and run installer
wget https://raw.githubusercontent.com/Salamander5876/Knight-XHTTP/main/server/scripts/install.sh
chmod +x install.sh
./install.sh

# Save the output!
# Connection string and QR code will be displayed
```

### Method 2: Manual Deployment

If you need custom configuration:

```bash
# 1. Update system
apt update && apt upgrade -y

# 2. Install dependencies
apt install -y curl wget unzip qrencode jq ufw fail2ban

# 3. Install Xray
bash -c "$(curl -L https://github.com/XTLS/Xray-install/raw/main/install-release.sh)" @ install

# 4. Create custom config
nano /usr/local/etc/xray/config.json
# Paste your configuration

# 5. Start service
systemctl enable xray
systemctl start xray

# 6. Configure firewall
ufw allow 22/tcp
ufw allow 443/tcp
ufw enable
```

### Post-Installation Security

#### 1. Change SSH Port

```bash
# Edit SSH config
nano /etc/ssh/sshd_config

# Change line:
Port 2222

# Restart SSH
systemctl restart sshd

# Update firewall
ufw allow 2222/tcp
ufw delete allow 22/tcp
```

#### 2. Setup SSH Keys

```bash
# On your local machine
ssh-keygen -t ed25519

# Copy to server
ssh-copy-id -p 2222 root@YOUR_VPS_IP

# Disable password auth
nano /etc/ssh/sshd_config
# Set: PasswordAuthentication no
systemctl restart sshd
```

#### 3. Enable Fail2Ban

```bash
# Configure Fail2Ban for SSH
cat > /etc/fail2ban/jail.local <<EOF
[sshd]
enabled = true
port = 2222
filter = sshd
logpath = /var/log/auth.log
maxretry = 3
bantime = 3600
EOF

systemctl restart fail2ban
```

#### 4. Setup Automatic Updates

```bash
apt install unattended-upgrades
dpkg-reconfigure -plow unattended-upgrades
```

### Production Configuration

#### Optimized Xray Config

```json
{
  "log": {
    "loglevel": "warning",
    "access": "/var/log/xray/access.log",
    "error": "/var/log/xray/error.log"
  },
  "inbounds": [
    {
      "port": 443,
      "protocol": "vless",
      "settings": {
        "clients": [
          {
            "id": "YOUR-UUID-HERE",
            "flow": ""
          }
        ],
        "decryption": "none"
      },
      "streamSettings": {
        "network": "xhttp",
        "security": "reality",
        "realitySettings": {
          "show": false,
          "dest": "www.microsoft.com:443",
          "xver": 0,
          "serverNames": [
            "www.microsoft.com",
            "microsoft.com"
          ],
          "privateKey": "YOUR-PRIVATE-KEY",
          "shortIds": ["YOUR-SHORT-ID"]
        },
        "xhttpSettings": {
          "mode": "auto",
          "host": "www.microsoft.com",
          "path": "/",
          "keepAlivePeriod": 300
        }
      },
      "sniffing": {
        "enabled": true,
        "destOverride": ["http", "tls", "quic"]
      }
    }
  ],
  "outbounds": [
    {
      "protocol": "freedom",
      "tag": "direct",
      "settings": {
        "domainStrategy": "UseIPv4"
      }
    },
    {
      "protocol": "blackhole",
      "tag": "block"
    }
  ],
  "routing": {
    "domainStrategy": "IPIfNonMatch",
    "rules": [
      {
        "type": "field",
        "protocol": ["bittorrent"],
        "outboundTag": "block"
      },
      {
        "type": "field",
        "ip": ["geoip:private"],
        "outboundTag": "block"
      }
    ]
  },
  "policy": {
    "levels": {
      "0": {
        "connIdle": 300,
        "uplinkOnly": 0,
        "downlinkOnly": 0
      }
    },
    "system": {
      "statsInboundUplink": true,
      "statsInboundDownlink": true
    }
  }
}
```

## Client Distribution

### Building Release Binaries

```bash
cd client

# Install dependencies
go mod download
cd frontend && npm install && cd ..

# Build for all platforms
wails build -platform windows/amd64
wails build -platform linux/amd64
wails build -platform darwin/amd64
wails build -platform darwin/arm64
```

### Code Signing

#### Windows

```powershell
# Get code signing certificate
# Sign executable
signtool sign /f certificate.pfx /p password /t http://timestamp.digicert.com knight-xhttp.exe
```

#### macOS

```bash
# Sign with Apple Developer certificate
codesign --deep --force --verify --verbose --sign "Developer ID" knight-xhttp.app

# Notarize
xcrun notarytool submit knight-xhttp.zip --apple-id your@email.com --password app-specific-password --team-id TEAM_ID
```

### Distribution Methods

#### GitHub Releases
1. Tag version: `git tag v1.0.0`
2. Push tag: `git push origin v1.0.0`
3. Create release on GitHub
4. Upload binaries

#### Direct Download
Host binaries on CDN or file hosting:
- Amazon S3
- DigitalOcean Spaces
- Cloudflare R2

#### Package Managers

**Homebrew** (macOS):
```ruby
# Create formula
class KnightXhttp < Formula
  desc "Secure VPN solution"
  homepage "https://knight-xhttp.com"
  url "https://github.com/user/knight-xhttp/releases/download/v1.0.0/knight-xhttp-darwin.tar.gz"
  sha256 "..."

  def install
    bin.install "knight-xhttp"
  end
end
```

**Snap** (Linux):
```yaml
# snapcraft.yaml
name: knight-xhttp
version: '1.0.0'
summary: Secure VPN solution
description: Knight-XHTTP VPN client

apps:
  knight-xhttp:
    command: knight-xhttp
```

## Production Optimization

### Server Optimization

#### System Tuning

```bash
# Add to /etc/sysctl.conf
cat >> /etc/sysctl.conf <<EOF
# Network optimization
net.core.default_qdisc = fq
net.ipv4.tcp_congestion_control = bbr
net.ipv4.tcp_fastopen = 3
net.ipv4.tcp_slow_start_after_idle = 0
net.ipv4.tcp_no_metrics_save = 1

# Buffer sizes
net.core.rmem_max = 134217728
net.core.wmem_max = 134217728
net.ipv4.tcp_rmem = 4096 87380 67108864
net.ipv4.tcp_wmem = 4096 65536 67108864

# Connection limits
net.core.somaxconn = 65535
net.ipv4.tcp_max_syn_backlog = 8192
net.netfilter.nf_conntrack_max = 1000000

# File limits
fs.file-max = 1000000
EOF

# Apply settings
sysctl -p
```

#### Service Limits

```bash
# Create override
mkdir -p /etc/systemd/system/xray.service.d/
cat > /etc/systemd/system/xray.service.d/override.conf <<EOF
[Service]
LimitNOFILE=1000000
LimitNPROC=512
EOF

systemctl daemon-reload
systemctl restart xray
```

### Client Optimization

#### Performance Settings

In client config:
```json
{
  "buffer_size": 32768,
  "connection_timeout": 30,
  "tcp_fast_open": true,
  "tcp_keep_alive": true
}
```

## Monitoring & Maintenance

### Server Monitoring

#### Install Monitoring Script

```bash
# Create monitoring script
cat > /usr/local/bin/xray-monitor.sh <<'EOF'
#!/bin/bash

LOG_FILE="/var/log/xray-monitor.log"

# Check if Xray is running
if ! systemctl is-active --quiet xray; then
    echo "[$(date)] Xray is down, restarting..." >> $LOG_FILE
    systemctl restart xray
fi

# Check disk space
DISK_USAGE=$(df / | awk 'NR==2 {print $5}' | sed 's/%//')
if [ $DISK_USAGE -gt 90 ]; then
    echo "[$(date)] Disk usage critical: ${DISK_USAGE}%" >> $LOG_FILE
fi

# Check memory
MEM_USAGE=$(free | awk 'NR==2 {printf "%.0f", $3*100/$2}')
if [ $MEM_USAGE -gt 90 ]; then
    echo "[$(date)] Memory usage high: ${MEM_USAGE}%" >> $LOG_FILE
fi

echo "[$(date)] Health check OK" >> $LOG_FILE
EOF

chmod +x /usr/local/bin/xray-monitor.sh

# Add to cron
(crontab -l 2>/dev/null; echo "*/5 * * * * /usr/local/bin/xray-monitor.sh") | crontab -
```

#### Log Rotation

Already configured by install script, but verify:

```bash
cat /etc/logrotate.d/xray
```

### Backup & Restore

#### Automated Backups

```bash
# Create backup script
cat > /usr/local/bin/xray-backup.sh <<'EOF'
#!/bin/bash

BACKUP_DIR="/root/xray-backups"
DATE=$(date +%Y%m%d_%H%M%S)

mkdir -p $BACKUP_DIR

tar -czf $BACKUP_DIR/xray-backup-$DATE.tar.gz \
    /usr/local/etc/xray/ \
    /root/.knight-xhttp-env \
    /root/knight-xhttp-info.txt

# Keep only last 7 backups
ls -t $BACKUP_DIR/xray-backup-*.tar.gz | tail -n +8 | xargs rm -f

echo "Backup completed: xray-backup-$DATE.tar.gz"
EOF

chmod +x /usr/local/bin/xray-backup.sh

# Daily backups at 2 AM
(crontab -l 2>/dev/null; echo "0 2 * * * /usr/local/bin/xray-backup.sh") | crontab -
```

### Updates

#### Server Updates

```bash
# Update Xray
bash -c "$(curl -L https://github.com/XTLS/Xray-install/raw/main/install-release.sh)" @ install
systemctl restart xray

# Update system
apt update && apt upgrade -y
```

#### Client Updates

Implement auto-update in client:
- Check GitHub releases API
- Download new version
- Verify signature
- Install update

## Scaling

### Multiple Servers

#### Load Balancing

Use DNS round-robin or HAProxy:

```bash
# Install HAProxy
apt install haproxy

# Configure /etc/haproxy/haproxy.cfg
frontend xhttp
    bind *:443
    mode tcp
    default_backend xray_servers

backend xray_servers
    mode tcp
    balance roundrobin
    server xray1 10.0.1.1:443 check
    server xray2 10.0.1.2:443 check
    server xray3 10.0.1.3:443 check
```

#### Multi-Region Setup

Deploy servers in multiple regions:
- US (East + West)
- Europe (London, Frankfurt)
- Asia (Singapore, Tokyo)

Client selects based on latency.

### High Availability

#### Keepalived Setup

```bash
# Install Keepalived
apt install keepalived

# Configure /etc/keepalived/keepalived.conf
vrrp_instance VI_1 {
    state MASTER
    interface eth0
    virtual_router_id 51
    priority 100
    virtual_ipaddress {
        YOUR_VIP/24
    }
}
```

## Support & Help

For deployment assistance:
- GitHub Issues: https://github.com/Salamander5876/Knight-XHTTP/issues
- Discussions: https://github.com/Salamander5876/Knight-XHTTP/discussions
- Documentation: https://github.com/Salamander5876/Knight-XHTTP/wiki

---

**Good luck with your deployment!** 🚀
