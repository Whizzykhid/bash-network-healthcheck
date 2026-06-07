#!/bin/bash

# Network Health Check Script
# This script performs various network connectivity checks and generates a report

REPORT_FILE="network_report.txt"

# Function to print section headers
print_header() {
    echo "================================"
    echo "$1"
    echo "================================"
}

# Function to append to report file
append_report() {
    echo "$1" >> "$REPORT_FILE"
}

# Clear previous report file
> "$REPORT_FILE"

echo "Starting Network Health Check..."
echo ""

# ============================================
# 1. DISPLAY SERVER INFORMATION
# ============================================
print_header "SERVER INFORMATION"

HOSTNAME=$(hostname)
USER_NAME=$(whoami)
DATE_TIME=$(date)

echo "Hostname: $HOSTNAME"
echo "Current User: $USER_NAME"
echo "Date and Time: $DATE_TIME"
echo ""

append_report "SERVER INFORMATION"
append_report "================================"
append_report "Hostname: $HOSTNAME"
append_report "Current User: $USER_NAME"
append_report "Date and Time: $DATE_TIME"
append_report ""

# ============================================
# 2. DISPLAY NETWORK INFORMATION
# ============================================
print_header "NETWORK INFORMATION"

# Get IP Address (compatible with Linux and macOS)
if command -v hostname &> /dev/null; then
    IP_ADDRESS=$(hostname -I | awk '{print $1}')
    if [ -z "$IP_ADDRESS" ]; then
        IP_ADDRESS=$(ifconfig 2>/dev/null | grep "inet " | grep -v 127.0.0.1 | awk '{print $2}' | head -1)
    fi
fi

# Get Default Gateway
DEFAULT_GATEWAY=$(ip route | grep default | awk '{print $3}' 2>/dev/null || netstat -rn | grep '^0.0.0.0' | awk '{print $2}' 2>/dev/null)

# Get DNS Server
DNS_SERVER=$(grep -m 1 "nameserver" /etc/resolv.conf 2>/dev/null | awk '{print $2}')

echo "IP Address: ${IP_ADDRESS:-Not available}"
echo "Default Gateway: ${DEFAULT_GATEWAY:-Not available}"
echo "DNS Server: ${DNS_SERVER:-Not available}"
echo ""

append_report "NETWORK INFORMATION"
append_report "================================"
append_report "IP Address: ${IP_ADDRESS:-Not available}"
append_report "Default Gateway: ${DEFAULT_GATEWAY:-Not available}"
append_report "DNS Server: ${DNS_SERVER:-Not available}"
append_report ""

# ============================================
# 3. CHECK INTERNET CONNECTIVITY
# ============================================
print_header "INTERNET CONNECTIVITY CHECK"

PING_HOST="8.8.8.8"
PING_COUNT=1
TIMEOUT=5

if ping -c $PING_COUNT -W $TIMEOUT $PING_HOST &> /dev/null; then
    INTERNET_STATUS="UP"
    echo "Internet Connectivity: $INTERNET_STATUS"
else
    INTERNET_STATUS="DOWN"
    echo "Internet Connectivity: $INTERNET_STATUS"
fi
echo ""

append_report "INTERNET CONNECTIVITY CHECK"
append_report "================================"
append_report "Target: $PING_HOST"
append_report "Internet Connectivity: $INTERNET_STATUS"
append_report ""

# ============================================
# 4. CHECK DNS RESOLUTION
# ============================================
print_header "DNS RESOLUTION CHECK"

DNS_TARGET="google.com"

if nslookup $DNS_TARGET &> /dev/null || host $DNS_TARGET &> /dev/null; then
    DNS_STATUS="WORKING"
    echo "DNS Resolution: $DNS_STATUS"
else
    DNS_STATUS="FAILED"
    echo "DNS Resolution: $DNS_STATUS"
fi
echo ""

append_report "DNS RESOLUTION CHECK"
append_report "================================"
append_report "Target: $DNS_TARGET"
append_report "DNS Resolution: $DNS_STATUS"
append_report ""

# ============================================
# 5. CHECK WEBSITE AVAILABILITY
# ============================================
print_header "WEBSITE AVAILABILITY CHECK"

WEBSITES=("google.com" "github.com" "amazon.com")
TIMEOUT_CURL=5

append_report "WEBSITE AVAILABILITY CHECK"
append_report "================================"

for site in "${WEBSITES[@]}"; do
    if curl -s -o /dev/null -w "%{http_code}" --max-time $TIMEOUT_CURL --connect-timeout $TIMEOUT_CURL "http://$site" 2>/dev/null | grep -q "200\|301\|302"; then
        STATUS="UP"
    else
        STATUS="DOWN"
    fi
    echo "$site : $STATUS"
    append_report "$site : $STATUS"
done

echo ""
append_report ""

# ============================================
# 6. SUMMARY
# ============================================
print_header "HEALTH CHECK SUMMARY"

append_report "HEALTH CHECK SUMMARY"
append_report "================================"
append_report "Internet Connectivity: $INTERNET_STATUS"
append_report "DNS Resolution: $DNS_STATUS"
append_report "Report Generated: $(date)"
append_report ""

# Final status message
if [ "$INTERNET_STATUS" = "UP" ] && [ "$DNS_STATUS" = "WORKING" ]; then
    echo "Overall Status: HEALTHY ✓"
    append_report "Overall Status: HEALTHY"
else
    echo "Overall Status: ISSUES DETECTED ⚠"
    append_report "Overall Status: ISSUES DETECTED"
fi

echo "Report saved to: $REPORT_FILE"
echo ""
echo "Network health check completed!"
