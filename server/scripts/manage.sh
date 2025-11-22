#!/bin/bash

# Knight-XHTTP Server Management Script
# Manage users, view stats, update system

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Configuration
INSTALL_DIR="/usr/local/etc/xray"
CONFIG_FILE="${INSTALL_DIR}/config.json"
ENV_FILE="/root/.knight-xhttp-env"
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

# Load environment variables
load_env() {
    if [[ -f "$ENV_FILE" ]]; then
        source "$ENV_FILE"
    else
        print_msg $RED "Environment file not found. Please run install.sh first."
        exit 1
    fi
}

# Show main menu
show_menu() {
    clear
    print_msg $BLUE "═══════════════════════════════════════════════════════════════"
    print_msg $BLUE "           Knight-XHTTP Server Management"
    print_msg $BLUE "═══════════════════════════════════════════════════════════════"
    echo ""
    print_msg $GREEN "1. Show connection information"
    print_msg $GREEN "2. Add new user"
    print_msg $GREEN "3. Remove user"
    print_msg $GREEN "4. List all users"
    print_msg $GREEN "5. View server status"
    print_msg $GREEN "6. View real-time logs"
    print_msg $GREEN "7. View connection statistics"
    print_msg $GREEN "8. Update Xray-core"
    print_msg $GREEN "9. Backup configuration"
    print_msg $GREEN "10. Restore configuration"
    print_msg $GREEN "11. Restart Xray service"
    print_msg $GREEN "12. Uninstall Knight-XHTTP"
    print_msg $RED "0. Exit"
    echo ""
    print_msg $YELLOW "Enter your choice: "
}

# Show connection info
show_connection_info() {
    if [[ -f /root/knight-xhttp-info.txt ]]; then
        cat /root/knight-xhttp-info.txt
        echo ""

        # Show QR code
        print_msg $BLUE "QR Code:"
        local connection_string=$(grep "vless://" /root/knight-xhttp-info.txt)
        qrencode -t ANSIUTF8 "$connection_string"
    else
        print_msg $RED "Connection info file not found"
    fi

    echo ""
    read -p "Press Enter to continue..."
}

# Add new user
add_user() {
    print_msg $BLUE "Adding new user..."
    echo ""

    read -p "Enter username: " username

    if [[ -z "$username" ]]; then
        print_msg $RED "Username cannot be empty"
        return
    fi

    # Generate new UUID
    local new_uuid=$(cat /proc/sys/kernel/random/uuid)

    # Add user to config using jq
    jq --arg uuid "$new_uuid" \
       '.inbounds[0].settings.clients += [{"id": $uuid, "flow": ""}]' \
       "$CONFIG_FILE" > "${CONFIG_FILE}.tmp" && mv "${CONFIG_FILE}.tmp" "$CONFIG_FILE"

    # Generate connection string
    local dest_site=$(jq -r '.inbounds[0].streamSettings.realitySettings.serverNames[0]' "$CONFIG_FILE")
    local connection_string="vless://${new_uuid}@${SERVER_IP}:${PORT}?encryption=none&security=reality&sni=${dest_site}&fp=chrome&pbk=${PUBLIC_KEY}&sid=${SHORT_ID}&type=xhttp&host=${dest_site}&path=%2F#Knight-XHTTP-${username}"

    # Save user info
    mkdir -p /root/knight-xhttp-users
    cat > "/root/knight-xhttp-users/${username}.txt" <<EOF
Username: ${username}
UUID: ${new_uuid}
Created: $(date)

Connection String:
${connection_string}
EOF

    # Restart service
    systemctl restart xray

    print_msg $GREEN "User '${username}' added successfully!"
    echo ""
    print_msg $YELLOW "UUID: ${new_uuid}"
    echo ""
    print_msg $YELLOW "Connection String:"
    echo "${connection_string}"
    echo ""
    print_msg $BLUE "QR Code:"
    qrencode -t ANSIUTF8 "$connection_string"
    echo ""
    print_msg $NC "User info saved to: /root/knight-xhttp-users/${username}.txt"
    echo ""
    read -p "Press Enter to continue..."
}

# Remove user
remove_user() {
    print_msg $BLUE "Remove user..."
    echo ""

    # List users
    local users=$(jq -r '.inbounds[0].settings.clients[].id' "$CONFIG_FILE")
    if [[ -z "$users" ]]; then
        print_msg $RED "No users found"
        read -p "Press Enter to continue..."
        return
    fi

    echo "Current users (UUIDs):"
    echo "$users" | nl
    echo ""

    read -p "Enter UUID to remove: " uuid

    if [[ -z "$uuid" ]]; then
        print_msg $RED "UUID cannot be empty"
        return
    fi

    # Remove user from config
    jq --arg uuid "$uuid" \
       '.inbounds[0].settings.clients = [.inbounds[0].settings.clients[] | select(.id != $uuid)]' \
       "$CONFIG_FILE" > "${CONFIG_FILE}.tmp" && mv "${CONFIG_FILE}.tmp" "$CONFIG_FILE"

    # Restart service
    systemctl restart xray

    print_msg $GREEN "User removed successfully!"
    echo ""
    read -p "Press Enter to continue..."
}

# List all users
list_users() {
    print_msg $BLUE "Current users:"
    echo ""

    local count=1
    jq -r '.inbounds[0].settings.clients[].id' "$CONFIG_FILE" | while read uuid; do
        echo "${count}. UUID: ${uuid}"
        ((count++))
    done

    echo ""
    local total=$(jq '.inbounds[0].settings.clients | length' "$CONFIG_FILE")
    print_msg $GREEN "Total users: ${total}"

    echo ""
    read -p "Press Enter to continue..."
}

# View server status
view_status() {
    print_msg $BLUE "Server Status:"
    echo ""

    systemctl status xray --no-pager

    echo ""
    print_msg $BLUE "System Resources:"
    echo ""

    # CPU usage
    local cpu_usage=$(top -bn1 | grep "Cpu(s)" | sed "s/.*, *\([0-9.]*\)%* id.*/\1/" | awk '{print 100 - $1}')
    print_msg $NC "CPU Usage: ${cpu_usage}%"

    # Memory usage
    local mem_info=$(free -m | awk 'NR==2{printf "Memory Usage: %sMB / %sMB (%.2f%%)", $3,$2,$3*100/$2 }')
    print_msg $NC "$mem_info"

    # Disk usage
    local disk_info=$(df -h / | awk 'NR==2{printf "Disk Usage: %s / %s (%s)", $3,$2,$5}')
    print_msg $NC "$disk_info"

    # Network stats
    echo ""
    print_msg $BLUE "Network Statistics:"
    ss -s

    echo ""
    read -p "Press Enter to continue..."
}

# View real-time logs
view_logs() {
    print_msg $BLUE "Viewing real-time logs (Ctrl+C to exit)..."
    echo ""
    sleep 2

    journalctl -u xray -f
}

# View connection statistics
view_stats() {
    print_msg $BLUE "Connection Statistics:"
    echo ""

    # Active connections
    local connections=$(ss -tn | grep ":${PORT}" | grep ESTAB | wc -l)
    print_msg $GREEN "Active connections: ${connections}"

    # Today's log entries
    if [[ -f "${LOG_DIR}/access.log" ]]; then
        local today=$(date +%Y/%m/%d)
        local today_connections=$(grep "$today" "${LOG_DIR}/access.log" 2>/dev/null | wc -l)
        print_msg $GREEN "Today's connections: ${today_connections}"
    fi

    # Log file sizes
    echo ""
    print_msg $BLUE "Log file sizes:"
    du -sh ${LOG_DIR}/* 2>/dev/null || print_msg $YELLOW "No log files found"

    # Top 10 recent connections
    echo ""
    print_msg $BLUE "Recent connections (last 10):"
    if [[ -f "${LOG_DIR}/access.log" ]]; then
        tail -n 10 "${LOG_DIR}/access.log"
    else
        print_msg $YELLOW "No access log found"
    fi

    echo ""
    read -p "Press Enter to continue..."
}

# Update Xray-core
update_xray() {
    print_msg $BLUE "Updating Xray-core..."
    echo ""

    # Backup current config
    cp "$CONFIG_FILE" "${CONFIG_FILE}.backup.$(date +%Y%m%d_%H%M%S)"

    # Run update
    bash -c "$(curl -L https://github.com/XTLS/Xray-install/raw/main/install-release.sh)" @ install

    # Restart service
    systemctl restart xray

    # Show new version
    local version=$(xray version | head -n 1)
    print_msg $GREEN "Xray updated to: $version"

    echo ""
    read -p "Press Enter to continue..."
}

# Backup configuration
backup_config() {
    print_msg $BLUE "Backing up configuration..."
    echo ""

    local backup_dir="/root/knight-xhttp-backups"
    local backup_file="${backup_dir}/backup_$(date +%Y%m%d_%H%M%S).tar.gz"

    mkdir -p "$backup_dir"

    tar -czf "$backup_file" \
        "$CONFIG_FILE" \
        "$ENV_FILE" \
        /root/knight-xhttp-info.txt \
        /root/knight-xhttp-client.json \
        /root/knight-xhttp-users/ 2>/dev/null || true

    print_msg $GREEN "Backup created: $backup_file"

    # List all backups
    echo ""
    print_msg $BLUE "Available backups:"
    ls -lh "$backup_dir"

    echo ""
    read -p "Press Enter to continue..."
}

# Restore configuration
restore_config() {
    print_msg $BLUE "Restore configuration from backup..."
    echo ""

    local backup_dir="/root/knight-xhttp-backups"

    if [[ ! -d "$backup_dir" ]] || [[ -z "$(ls -A $backup_dir)" ]]; then
        print_msg $RED "No backups found"
        read -p "Press Enter to continue..."
        return
    fi

    # List backups
    print_msg $YELLOW "Available backups:"
    ls -1 "$backup_dir" | nl
    echo ""

    read -p "Enter backup filename: " backup_file

    if [[ ! -f "${backup_dir}/${backup_file}" ]]; then
        print_msg $RED "Backup file not found"
        read -p "Press Enter to continue..."
        return
    fi

    # Extract backup
    tar -xzf "${backup_dir}/${backup_file}" -C /

    # Restart service
    systemctl restart xray

    print_msg $GREEN "Configuration restored successfully!"

    echo ""
    read -p "Press Enter to continue..."
}

# Restart Xray service
restart_service() {
    print_msg $BLUE "Restarting Xray service..."

    systemctl restart xray
    sleep 2

    if systemctl is-active --quiet xray; then
        print_msg $GREEN "Xray service restarted successfully"
    else
        print_msg $RED "Failed to restart Xray service"
        print_msg $YELLOW "Check logs: journalctl -u xray -n 50"
    fi

    echo ""
    read -p "Press Enter to continue..."
}

# Uninstall Knight-XHTTP
uninstall() {
    print_msg $RED "⚠️  WARNING: This will completely remove Knight-XHTTP!"
    echo ""
    read -p "Are you sure? (type 'yes' to confirm): " confirm

    if [[ "$confirm" != "yes" ]]; then
        print_msg $YELLOW "Uninstall cancelled"
        return
    fi

    print_msg $BLUE "Uninstalling..."

    # Stop and disable service
    systemctl stop xray
    systemctl disable xray

    # Run official uninstall script
    bash -c "$(curl -L https://github.com/XTLS/Xray-install/raw/main/install-release.sh)" @ remove

    # Remove configurations
    rm -rf "$INSTALL_DIR"
    rm -rf "$LOG_DIR"
    rm -f "$ENV_FILE"
    rm -f /root/knight-xhttp-info.txt
    rm -f /root/knight-xhttp-client.json
    rm -rf /root/knight-xhttp-users/
    rm -rf /root/knight-xhttp-backups/

    # Remove firewall rules
    ufw delete allow ${PORT}/tcp 2>/dev/null || true

    print_msg $GREEN "Knight-XHTTP uninstalled successfully"

    exit 0
}

# Main loop
main() {
    check_root
    load_env

    while true; do
        show_menu
        read -r choice

        case $choice in
            1) show_connection_info ;;
            2) add_user ;;
            3) remove_user ;;
            4) list_users ;;
            5) view_status ;;
            6) view_logs ;;
            7) view_stats ;;
            8) update_xray ;;
            9) backup_config ;;
            10) restore_config ;;
            11) restart_service ;;
            12) uninstall ;;
            0) print_msg $GREEN "Goodbye!"; exit 0 ;;
            *) print_msg $RED "Invalid choice. Please try again."; sleep 2 ;;
        esac
    done
}

# Run main function
main
