#!/bin/bash

# Knight-XHTTP Uninstallation Script

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

print_msg() {
    local color=$1
    shift
    echo -e "${color}$@${NC}"
}

check_root() {
    if [[ $EUID -ne 0 ]]; then
        print_msg $RED "This script must be run as root (use sudo)"
        exit 1
    fi
}

main() {
    clear
    print_msg $RED "═══════════════════════════════════════════════════════════════"
    print_msg $RED "           Knight-XHTTP Uninstallation"
    print_msg $RED "═══════════════════════════════════════════════════════════════"
    echo ""

    check_root

    print_msg $YELLOW "⚠️  This will remove:"
    print_msg $NC "  - Xray-core"
    print_msg $NC "  - All configurations"
    print_msg $NC "  - All user data"
    print_msg $NC "  - Firewall rules"
    print_msg $NC "  - Log files"
    echo ""

    read -p "Type 'DELETE' to confirm uninstallation: " confirm

    if [[ "$confirm" != "DELETE" ]]; then
        print_msg $GREEN "Uninstallation cancelled"
        exit 0
    fi

    print_msg $BLUE "Creating final backup..."
    mkdir -p /root/knight-xhttp-final-backup
    cp -r /usr/local/etc/xray /root/knight-xhttp-final-backup/ 2>/dev/null || true
    cp /root/.knight-xhttp-env /root/knight-xhttp-final-backup/ 2>/dev/null || true
    cp /root/knight-xhttp-info.txt /root/knight-xhttp-final-backup/ 2>/dev/null || true

    print_msg $BLUE "Stopping Xray service..."
    systemctl stop xray 2>/dev/null || true
    systemctl disable xray 2>/dev/null || true

    print_msg $BLUE "Removing Xray-core..."
    bash -c "$(curl -L https://github.com/XTLS/Xray-install/raw/main/install-release.sh)" @ remove --purge 2>/dev/null || true

    print_msg $BLUE "Removing configurations and data..."
    rm -rf /usr/local/etc/xray
    rm -rf /var/log/xray
    rm -f /root/.knight-xhttp-env
    rm -f /root/knight-xhttp-info.txt
    rm -f /root/knight-xhttp-client.json
    rm -rf /root/knight-xhttp-users/
    rm -rf /root/knight-xhttp-backups/

    print_msg $BLUE "Removing firewall rules..."
    if command -v ufw &> /dev/null; then
        ufw delete allow 443/tcp 2>/dev/null || true
    fi

    print_msg $BLUE "Cleaning up system optimizations..."
    sed -i '/# Knight-XHTTP Optimizations/,+13d' /etc/sysctl.conf 2>/dev/null || true

    print_msg $GREEN "═══════════════════════════════════════════════════════════════"
    print_msg $GREEN "Uninstallation completed!"
    print_msg $GREEN "═══════════════════════════════════════════════════════════════"
    echo ""
    print_msg $YELLOW "Final backup saved to: /root/knight-xhttp-final-backup/"
    echo ""
}

main
