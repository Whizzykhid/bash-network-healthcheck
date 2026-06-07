# Network Health Check Script

A comprehensive Bash script for monitoring server network connectivity and generating detailed health reports.

## Overview

The `network_health_check.sh` script performs automated network diagnostics and creates a report file with all findings. It's designed for junior DevOps engineers to quickly assess network infrastructure health.

## Features

✓ **Server Information** - Displays hostname, current user, and timestamp  
✓ **Network Information** - Shows IP address, default gateway, and DNS servers  
✓ **Internet Connectivity** - Pings 8.8.8.8 (Google DNS) to verify internet access  
✓ **DNS Resolution** - Tests DNS functionality by resolving google.com  
✓ **Website Availability** - Checks reachability of google.com, github.com, and amazon.com  
✓ **Report Generation** - Saves all results to `network_report.txt` for documentation  

## Requirements

- **Bash 3.0+** (typically pre-installed on Linux and macOS)
- Standard network utilities:
  - `ping` - for connectivity checks
  - `hostname` - for server identification
  - `curl` - for HTTP connectivity testing
  - `nslookup` or `host` - for DNS resolution
  - `ifconfig` or `ip` - for network configuration details

On Linux distributions, most utilities are pre-installed. On macOS, all required tools are included.

## Installation

1. **Download or copy** the script to your desired location:
   ```bash
   cp network_health_check.sh /opt/scripts/
   ```

2. **Make it executable**:
   ```bash
   chmod +x network_health_check.sh
   ```

## Usage

### Basic Usage
Run the script from the command line:
```bash
./network_health_check.sh
```

### Run from any directory
```bash
/opt/scripts/network_health_check.sh
```

### Redirect output to a specific location
```bash
cd /var/log && /opt/scripts/network_health_check.sh
```

## Output

### Console Output
! [Output](screenshots/healthcheck_output.png)

### Report File
A detailed report is automatically saved to `network_report.txt` in the current working directory.

Example `network_report.txt`:
```
SERVER INFORMATION
================================
Hostname: myserver
Current User: admin
Date and Time: Mon Jun  7 13:49:49 UTC 2026

NETWORK INFORMATION
================================
IP Address: 192.168.1.100
Default Gateway: 192.168.1.1
DNS Server: 8.8.8.8

INTERNET CONNECTIVITY CHECK
================================
Target: 8.8.8.8
Internet Connectivity: UP

DNS RESOLUTION CHECK
================================
Target: google.com
DNS Resolution: WORKING

WEBSITE AVAILABILITY CHECK
================================
google.com : UP
github.com : UP
amazon.com : UP

HEALTH CHECK SUMMARY
================================
Internet Connectivity: UP
DNS Resolution: WORKING
Report Generated: Mon Jun  7 13:49:49 UTC 2026
Overall Status: HEALTHY
```

## Scheduling (Cron Jobs)

To run the script automatically at regular intervals, add a cron job:

### Run every hour:
```bash
0 * * * * /opt/scripts/network_health_check.sh
```

### Run every 6 hours:
```bash
0 */6 * * * /opt/scripts/network_health_check.sh
```

### Run daily at 2:00 AM:
```bash
0 2 * * * /opt/scripts/network_health_check.sh
```

**Edit crontab:**
```bash
crontab -e
```

**Important:** Store reports with timestamps to maintain history:
```bash
0 * * * * /opt/scripts/network_health_check.sh && mv network_report.txt /var/log/network_reports/report_$(date +\%Y\%m\%d_\%H\%M\%S).txt
```

## Interpreting Results

### Internet Connectivity
- **UP** - Successfully pinged 8.8.8.8; internet access is available
- **DOWN** - Failed to reach 8.8.8.8; internet connection issue detected

### DNS Resolution
- **WORKING** - Successfully resolved google.com; DNS services are functional
- **FAILED** - Failed to resolve google.com; DNS configuration or service issue

### Website Availability
- **UP** - HTTP response received; website is reachable
- **DOWN** - No response or error received; website is unreachable

### Overall Status
- **HEALTHY ✓** - All critical checks passed (Internet UP and DNS Working)
- **ISSUES DETECTED ⚠** - One or more critical checks failed

## Customization

### Change tested websites
Edit line with `WEBSITES` array:
```bash
WEBSITES=("yoursite1.com" "yoursite2.com" "yoursite3.com")
```

## Troubleshooting

### Script won't execute
```bash
chmod +x network_health_check.sh
```

### Permission denied when writing report
Ensure the directory is writable:
```bash
chmod 755 .
```




