#!/bin/bash

ALERT_EMAIL="${ALERT_EMAIL:-admin@example.com}"
CHECK_INTERVAL="${CHECK_INTERVAL:-60}"
SERVICE_NAME="${SERVICE_NAME:-api}"
HEALTH_URL="${HEALTH_URL:-http://localhost:5000/health}"
MAX_RETRIES=3

check_service() {
    local status
    status=$(curl -s -o /dev/null -w "%{http_code}" "$HEALTH_URL" 2>/dev/null)
    
    if [ "$status" = "200" ]; then
        echo "[$(date)] $SERVICE_NAME is healthy"
        return 0
    else
        echo "[$(date)] $SERVICE_NAME is DOWN (HTTP $status)"
        return 1
    fi
}

restart_service() {
    echo "[$(date)] Attempting to restart $SERVICE_NAME..."
    sudo systemctl restart "$SERVICE_NAME" 2>/dev/null || true
    sleep 5
    
    if check_service; then
        echo "[$(date)] $SERVICE_NAME restarted successfully"
        return 0
    else
        echo "[$(date)] Failed to restart $SERVICE_NAME"
        return 1
    fi
}

main() {
    local retry_count=0
    
    while true; do
        if check_service; then
            retry_count=0
        else
            retry_count=$((retry_count + 1))
            
            if [ "$retry_count" -ge "$MAX_RETRIES" ]; then
                echo "[$(date)] Alert: $SERVICE_NAME failed after $MAX_RETRIES attempts"
                restart_service
                retry_count=0
            fi
        fi
        
        sleep "$CHECK_INTERVAL"
    done
}

main
