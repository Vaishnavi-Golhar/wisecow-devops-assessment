#!/bin/bash

# Application Health Checker

URL="${1:-https://www.google.com}"

echo "=================================="
echo "     APPLICATION HEALTH CHECK"
echo "=================================="

echo ""
echo "Checking application: $URL"

HTTP_STATUS=$(curl -L -s -o /dev/null -w "%{http_code}" --max-time 10 "$URL")

if [[ "$HTTP_STATUS" -ge 200 && "$HTTP_STATUS" -lt 400 ]]; then
    echo "Application Status: UP"
    echo "HTTP Status Code: $HTTP_STATUS"
else
    echo "Application Status: DOWN"
    echo "HTTP Status Code: $HTTP_STATUS"
fi

echo ""
echo "=================================="
echo "       HEALTH CHECK COMPLETED"
echo "=================================="
