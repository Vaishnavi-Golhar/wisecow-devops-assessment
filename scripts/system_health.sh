#!/bin/bash

echo "=================================="
echo "       SYSTEM HEALTH MONITOR"
echo "=================================="

# CPU Usage
echo ""
echo "CPU Usage:"
CPU_USAGE=$(top -bn1 | grep "Cpu(s)" | awk '{print 100 - $8}')
echo "CPU Usage: ${CPU_USAGE}%"

# Memory Usage
echo ""
echo "Memory Usage:"
free -h

MEMORY_USAGE=$(free | awk '/Mem:/ {printf "%.2f", $3/$2 * 100}')
echo "Memory Usage: ${MEMORY_USAGE}%"

# Disk Usage
echo ""
echo "Disk Usage:"
df -h /

DISK_USAGE=$(df / | awk 'NR==2 {print $5}' | tr -d '%')
echo "Disk Usage: ${DISK_USAGE}%"

# Top 5 CPU-consuming processes
echo ""
echo "Top 5 CPU-consuming Processes:"
ps -eo pid,comm,%cpu,%mem --sort=-%cpu | head -6

# Alerts
echo ""
echo "Health Alerts:"

if awk "BEGIN {exit !($CPU_USAGE > 80)}"; then
    echo "WARNING: High CPU usage!"
else
    echo "CPU usage is normal."
fi

if awk "BEGIN {exit !($MEMORY_USAGE > 80)}"; then
    echo "WARNING: High Memory usage!"
else
    echo "Memory usage is normal."
fi

if [ "$DISK_USAGE" -gt 80 ]; then
    echo "WARNING: High Disk usage!"
else
    echo "Disk usage is normal."
fi

echo ""
echo "=================================="
echo "       HEALTH CHECK COMPLETED"
echo "=================================="
