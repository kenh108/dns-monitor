#!/bin/bash

DEFAULT_INTERVAL=5
CRON_MINUTE="${CHECK_INTERVAL:-$DEFAULT_INTERVAL}"

if ! echo "$CRON_MINUTE" | grep -q '^[0-9]\+$' ||  [ "$CRON_MINUTE" -lt 1 ] || [ "$CRON_MINUTE" -gt 59 ]; then
    echo "Invalid interval, using default: $DEFAULT_INTERVAL"
    CRON_MINUTE=$DEFAULT_INTERVAL
else
    echo "Using interval: $CRON_MINUTE"
fi

echo "Setting up timezone: $TZ"
cp /usr/share/zoneinfo/$TZ /etc/localtime 2>/dev/null || true
echo $TZ /etc/timezone

echo "Setting up cron schedule..."
echo "*/$CRON_MINUTE * * * * /usr/local/bin/check-dns.sh >> /proc/1/fd/1 2>&1" > /etc/crontabs/root

echo "Running initial DNS check..."
/usr/local/bin/check-dns.sh

echo "Starting cron daemon..."
crond -f
