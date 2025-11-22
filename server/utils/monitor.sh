#!/bin/bash

# Knight-XHTTP Monitoring Script
# Can be run via cron for alerts

LOG_FILE="/var/log/knight-xhttp-monitor.log"
ENV_FILE="/root/.knight-xhttp-env"

# Load config
if [[ -f "$ENV_FILE" ]]; then
    source "$ENV_FILE"
fi

# Check if Xray is running
if ! systemctl is-active --quiet xray; then
    echo "[$(date)] ERROR: Xray service is not running!" >> "$LOG_FILE"
    systemctl restart xray
    echo "[$(date)] INFO: Attempted to restart Xray" >> "$LOG_FILE"
fi

# Check disk space
disk_usage=$(df / | awk 'NR==2 {print $5}' | sed 's/%//')
if [[ $disk_usage -gt 90 ]]; then
    echo "[$(date)] WARNING: Disk usage is at ${disk_usage}%" >> "$LOG_FILE"
fi

# Check memory usage
mem_usage=$(free | awk 'NR==2 {printf "%.0f", $3*100/$2}')
if [[ $mem_usage -gt 90 ]]; then
    echo "[$(date)] WARNING: Memory usage is at ${mem_usage}%" >> "$LOG_FILE"
fi

# Check if port is listening
if ! ss -tln | grep -q ":${PORT:-443} "; then
    echo "[$(date)] ERROR: Port ${PORT:-443} is not listening!" >> "$LOG_FILE"
fi

echo "[$(date)] INFO: Health check completed" >> "$LOG_FILE"
