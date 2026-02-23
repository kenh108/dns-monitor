#!/bin/bash

STATE_FILE="/var/state/dns_status"

TELEGRAM_BOT_TOKEN="${TELEGRAM_BOT_TOKEN:-}"
TELEGRAM_CHAT_ID="${TELEGRAM_CHAT_ID:-}"

get_last_status() {
    if [ -f "$STATE_FILE" ]; then
        cat "$STATE_FILE"
    ## if file doesn't exist as is case on startup, assume working
    #else
    #    echo "WORKING"
    #fi
    else
        echo "UNKNOWN"
    fi
}

save_status() {
    echo "$1" > "$STATE_FILE"
}

timestamp() {
    date "+%Y-%m-%d %H:%M:%S %Z"
}

send_telegram() {
    local message="$1"

    if [ -z "$TELEGRAM_BOT_TOKEN" ] || [ -z "$TELEGRAM_CHAT_ID" ]; then
        echo "Telegram not configured - would send: $message"
        return 0
    fi

    curl -s -X POST "https://api.telegram.org/bot${TELEGRAM_BOT_TOKEN}/sendMessage" \
         -d chat_id="${TELEGRAM_CHAT_ID}" \
         -d text="${message}" \
         -d parse_mode="HTML" > /dev/null

    if [ $? -eq 0 ]; then
        echo "Telegram notification sent"
    else
        echo "Failed to send Telegram notification"
    fi
}

echo "$(timestamp) - Running DNS check"

# Test network connectivity with ip address
if ping -c 1 -W 3 8.8.8.8 > /dev/null 2>&1; then
    echo "Network connectivity: PASS"
    
    # Test container dns with domain
    if dig +short +timeout=2 -t A google.com > /dev/null 2>&1; then
        echo "Container DNS: PASS"
        current_status="WORKING"
    else
        echo "Container DNS: FAIL"
        current_status="DEGRADED"
    fi
else
    echo "Network connectivity: FAIL"
    current_status="BROKEN"
fi

last_status=$(get_last_status)
echo "Last status: $last_status"
echo "Current status: $current_status"

if [ "$current_status" != "$last_status" ]; then
    echo "Status changed: $last_status -> $current_status"
    
    resolv_conf=$(cat /etc/resolv.conf 2>/dev/null || echo "Unable to read resolv.conf")

    message="<b>DNS Monitor Alert</b>

Status: <u>$last_status</u> -> <u>$current_status</u>
Time: $(timestamp)

/etc/resolv.conf:
<code>$resolv_conf</code>"
    
    send_telegram "$message"

    save_status "$current_status"
else
    echo "Status unchanged"
fi

echo "$(timestamp) - Check complete"
echo "---"
