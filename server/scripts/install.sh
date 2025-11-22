#!/bin/bash

# Knight-XHTTP Server Installation Script
# Automated deployment of VLESS + XHTTP on Ubuntu/Debian

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
XRAY_VERSION="latest"
INSTALL_DIR="/usr/local/etc/xray"
CONFIG_FILE="${INSTALL_DIR}/config.json"
SERVICE_FILE="/etc/systemd/system/xray.service"
LOG_DIR="/var/log/xray"

# Print colored message
print_msg() {
    local color=$1
    shift
    echo -e "${color}$@${NC}"
}

# Check if running as root
check_root() {
    if [[ $EUID -ne 0 ]]; then
        print_msg $RED "This script must be run as root (use sudo)"
        exit 1
    fi
}

# Detect OS
detect_os() {
    if [[ -f /etc/os-release ]]; then
        . /etc/os-release
        OS=$ID
        VER=$VERSION_ID
    else
        print_msg $RED "Cannot detect OS. Supported: Ubuntu 20.04+, Debian 11+"
        exit 1
    fi

    if [[ "$OS" != "ubuntu" && "$OS" != "debian" ]]; then
        print_msg $RED "Unsupported OS: $OS. Please use Ubuntu or Debian."
        exit 1
    fi

    print_msg $GREEN "Detected OS: $OS $VER"
}

# Check system requirements
check_requirements() {
    print_msg $BLUE "Checking system requirements..."

    # Check CPU
    cpu_cores=$(nproc)
    if [[ $cpu_cores -lt 1 ]]; then
        print_msg $RED "Insufficient CPU cores. Minimum: 1"
        exit 1
    fi

    # Check RAM
    total_ram=$(free -m | awk '/^Mem:/{print $2}')
    if [[ $total_ram -lt 512 ]]; then
        print_msg $YELLOW "Warning: RAM is less than 512MB. Performance may be affected."
    fi

    # Check disk space
    free_space=$(df / | awk 'NR==2 {print $4}')
    if [[ $free_space -lt 1048576 ]]; then  # 1GB in KB
        print_msg $RED "Insufficient disk space. Minimum: 1GB free"
        exit 1
    fi

    print_msg $GREEN "System requirements check passed"
}

# Install dependencies
install_dependencies() {
    print_msg $BLUE "Installing dependencies..."

    apt-get update -qq
    apt-get install -y curl wget unzip tar gzip qrencode jq ufw fail2ban \
        ca-certificates openssl socat cron nginx-light > /dev/null 2>&1

    print_msg $GREEN "Dependencies installed"
}

# Install Xray-core
install_xray() {
    print_msg $BLUE "Installing Xray-core..."

    # Download and run official install script
    bash -c "$(curl -L https://github.com/XTLS/Xray-install/raw/main/install-release.sh)" @ install

    # Create directories
    mkdir -p $INSTALL_DIR
    mkdir -p $LOG_DIR

    # Verify installation
    if ! command -v xray &> /dev/null; then
        print_msg $RED "Xray installation failed"
        exit 1
    fi

    local version=$(xray version | head -n 1)
    print_msg $GREEN "Xray installed: $version"
}

# Generate UUID
generate_uuid() {
    cat /proc/sys/kernel/random/uuid
}

# Generate random short ID (hex, 2-16 chars)
generate_short_id() {
    openssl rand -hex 8
}

# Generate X25519 key pair
generate_x25519_keys() {
    xray x25519
}

# Get server IP
get_server_ip() {
    # Try multiple methods to get public IP
    local ip=$(curl -s -4 https://api.ipify.org 2>/dev/null)
    if [[ -z "$ip" ]]; then
        ip=$(curl -s -4 http://ifconfig.me 2>/dev/null)
    fi
    if [[ -z "$ip" ]]; then
        ip=$(wget -qO- -4 http://ipecho.net/plain 2>/dev/null)
    fi
    echo "$ip"
}

# Configure Xray with VLESS + XHTTP
configure_xray() {
    print_msg $BLUE "Configuring Xray with VLESS + XHTTP..."

    # Generate credentials
    local UUID=$(generate_uuid)
    local SHORT_ID=$(generate_short_id)

    # Generate key pair
    print_msg $YELLOW "Generating X25519 key pair..."
    local KEYS=$(generate_x25519_keys)
    local PRIVATE_KEY=$(echo "$KEYS" | grep "Private key:" | awk '{print $3}')
    local PUBLIC_KEY=$(echo "$KEYS" | grep "Public key:" | awk '{print $3}')

    # Get server IP
    local SERVER_IP=$(get_server_ip)

    # Server port
    local PORT=443

    # Target for masquerading (popular site)
    local DEST_SITE="www.microsoft.com"
    local DEST_PORT=443

    # Create Xray server configuration
    cat > $CONFIG_FILE <<EOF
{
  "log": {
    "loglevel": "warning",
    "access": "${LOG_DIR}/access.log",
    "error": "${LOG_DIR}/error.log"
  },
  "inbounds": [
    {
      "port": ${PORT},
      "protocol": "vless",
      "settings": {
        "clients": [
          {
            "id": "${UUID}",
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
          "dest": "${DEST_SITE}:${DEST_PORT}",
          "xver": 0,
          "serverNames": [
            "${DEST_SITE}",
            "microsoft.com"
          ],
          "privateKey": "${PRIVATE_KEY}",
          "shortIds": [
            "${SHORT_ID}",
            ""
          ]
        },
        "xhttpSettings": {
          "mode": "auto",
          "host": "${DEST_SITE}",
          "path": "/",
          "keepAlivePeriod": 300,
          "noGRPCHeader": false
        }
      },
      "sniffing": {
        "enabled": true,
        "destOverride": [
          "http",
          "tls",
          "quic"
        ]
      }
    }
  ],
  "outbounds": [
    {
      "protocol": "freedom",
      "tag": "direct"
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
        "ip": [
          "geoip:private"
        ],
        "outboundTag": "block"
      }
    ]
  }
}
EOF

    # Save client configuration
    local CLIENT_CONFIG="/root/knight-xhttp-client.json"
    cat > $CLIENT_CONFIG <<EOF
{
  "name": "Knight-XHTTP Server",
  "server": "${SERVER_IP}",
  "server_port": ${PORT},
  "uuid": "${UUID}",
  "protocol": "vless",
  "network": "xhttp",
  "security": "reality",
  "reality": {
    "public_key": "${PUBLIC_KEY}",
    "short_id": "${SHORT_ID}",
    "server_name": "${DEST_SITE}",
    "fingerprint": "chrome"
  },
  "xhttp": {
    "mode": "auto",
    "host": "${DEST_SITE}",
    "path": "/"
  }
}
EOF

    # Generate connection string
    local CONNECTION_STRING="vless://${UUID}@${SERVER_IP}:${PORT}?encryption=none&security=reality&sni=${DEST_SITE}&fp=chrome&pbk=${PUBLIC_KEY}&sid=${SHORT_ID}&type=xhttp&host=${DEST_SITE}&path=%2F#Knight-XHTTP"

    # Save connection info
    cat > /root/knight-xhttp-info.txt <<EOF
═══════════════════════════════════════════════════════════════
           KNIGHT-XHTTP SERVER INSTALLATION COMPLETE
═══════════════════════════════════════════════════════════════

Server IP:      ${SERVER_IP}
Port:           ${PORT}
Protocol:       VLESS + XHTTP + Reality
UUID:           ${UUID}
Public Key:     ${PUBLIC_KEY}
Short ID:       ${SHORT_ID}
Server Name:    ${DEST_SITE}

═══════════════════════════════════════════════════════════════
                    CONNECTION STRING
═══════════════════════════════════════════════════════════════

${CONNECTION_STRING}

═══════════════════════════════════════════════════════════════

Client configuration saved to: ${CLIENT_CONFIG}

Import this connection string into your Knight-XHTTP client
or scan the QR code below:

EOF

    print_msg $GREEN "Xray configuration created"

    # Store credentials for later use
    echo "UUID=${UUID}" > /root/.knight-xhttp-env
    echo "PUBLIC_KEY=${PUBLIC_KEY}" >> /root/.knight-xhttp-env
    echo "PRIVATE_KEY=${PRIVATE_KEY}" >> /root/.knight-xhttp-env
    echo "SHORT_ID=${SHORT_ID}" >> /root/.knight-xhttp-env
    echo "SERVER_IP=${SERVER_IP}" >> /root/.knight-xhttp-env
    echo "PORT=${PORT}" >> /root/.knight-xhttp-env

    # Export for use in this script
    export UUID PUBLIC_KEY PRIVATE_KEY SHORT_ID SERVER_IP PORT CONNECTION_STRING
}

# Configure systemd service
configure_systemd() {
    print_msg $BLUE "Configuring systemd service..."

    # Service should already be created by install script, but ensure it's correct
    systemctl daemon-reload
    systemctl enable xray
    systemctl restart xray

    # Wait a moment for service to start
    sleep 2

    # Check if service is running
    if systemctl is-active --quiet xray; then
        print_msg $GREEN "Xray service is running"
    else
        print_msg $RED "Xray service failed to start. Check logs: journalctl -u xray -n 50"
        exit 1
    fi
}

# Configure firewall
configure_firewall() {
    print_msg $BLUE "Configuring firewall..."

    # Enable UFW if not already enabled
    if ! ufw status | grep -q "Status: active"; then
        ufw --force enable
    fi

    # Allow SSH (prevent lockout)
    ufw allow ssh
    ufw allow 22/tcp

    # Allow Xray port
    ufw allow ${PORT}/tcp

    # Reload UFW
    ufw --force reload

    print_msg $GREEN "Firewall configured"
}

# Optimize system for VPN
optimize_system() {
    print_msg $BLUE "Optimizing system for VPN performance..."

    # BBR congestion control
    if ! grep -q "net.core.default_qdisc=fq" /etc/sysctl.conf; then
        cat >> /etc/sysctl.conf <<EOF

# Knight-XHTTP Optimizations
net.core.default_qdisc=fq
net.ipv4.tcp_congestion_control=bbr
net.ipv4.tcp_fastopen=3
net.ipv4.tcp_slow_start_after_idle=0
net.ipv4.tcp_no_metrics_save=1
net.ipv4.ip_forward=1
net.core.rmem_max=134217728
net.core.wmem_max=134217728
net.ipv4.tcp_rmem=4096 87380 67108864
net.ipv4.tcp_wmem=4096 65536 67108864
net.ipv4.tcp_mtu_probing=1
EOF
        sysctl -p > /dev/null 2>&1
    fi

    print_msg $GREEN "System optimized"
}

# Setup log rotation
setup_log_rotation() {
    print_msg $BLUE "Setting up log rotation..."

    cat > /etc/logrotate.d/xray <<EOF
${LOG_DIR}/*.log {
    daily
    rotate 7
    compress
    delaycompress
    missingok
    notifempty
    create 0640 nobody nogroup
    sharedscripts
    postrotate
        systemctl reload xray > /dev/null 2>&1 || true
    endscript
}
EOF

    print_msg $GREEN "Log rotation configured"
}

# Display connection info
display_info() {
    clear
    cat /root/knight-xhttp-info.txt

    # Generate and display QR code
    print_msg $BLUE "QR Code for mobile import:"
    echo ""
    qrencode -t ANSIUTF8 "$CONNECTION_STRING"
    echo ""

    print_msg $GREEN "═══════════════════════════════════════════════════════════════"
    print_msg $YELLOW "Management Commands:"
    print_msg $NC "  - View status:    systemctl status xray"
    print_msg $NC "  - View logs:      journalctl -u xray -f"
    print_msg $NC "  - Restart:        systemctl restart xray"
    print_msg $NC "  - Stop:           systemctl stop xray"
    print_msg $GREEN "═══════════════════════════════════════════════════════════════"
    print_msg $YELLOW "Configuration files:"
    print_msg $NC "  - Server config:  ${CONFIG_FILE}"
    print_msg $NC "  - Client config:  /root/knight-xhttp-client.json"
    print_msg $NC "  - Connection info: /root/knight-xhttp-info.txt"
    print_msg $GREEN "═══════════════════════════════════════════════════════════════"
    print_msg $YELLOW "Next steps:"
    print_msg $NC "  1. Download Knight-XHTTP client for your OS"
    print_msg $NC "  2. Import the connection string or scan QR code"
    print_msg $NC "  3. Connect and enjoy secure browsing!"
    print_msg $GREEN "═══════════════════════════════════════════════════════════════"
}

# Main installation flow
main() {
    clear
    print_msg $BLUE "═══════════════════════════════════════════════════════════════"
    print_msg $BLUE "        Knight-XHTTP Server Installation Script"
    print_msg $BLUE "           VLESS + XHTTP + Reality Protocol"
    print_msg $BLUE "═══════════════════════════════════════════════════════════════"
    echo ""

    check_root
    detect_os
    check_requirements

    print_msg $YELLOW "Starting installation..."
    echo ""

    install_dependencies
    install_xray
    configure_xray
    configure_systemd
    configure_firewall
    optimize_system
    setup_log_rotation

    print_msg $GREEN "Installation completed successfully!"
    sleep 2

    display_info
}

# Run main function
main
