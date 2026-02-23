#!/bin/bash

echo "Setting up timezone: $TZ"
cp /usr/share/zoneinfo/$TZ /etc/localtime 2>/dev/null || true
echo $TZ /etc/timezone

echo "Setting up cron schedule..."
echo "*/1 * * * * /usr/local/bin/check-dns.sh >> /proc/1/fd/1 2>&1" > /etc/crontabs/root

echo "Running initial DNS check..."
/usr/local/bin/check-dns.sh

echo "Starting cron daemon..."
crond -f
