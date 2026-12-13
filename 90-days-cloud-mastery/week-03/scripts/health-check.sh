#!/usr/bin/env bash
# health-check.sh: print a short health report for a Linux server.
# Usage: ./health-check.sh [url]
# Exit code: 0 if everything is OK, 1 if any check fails.

set -u

DISK_LIMIT=80                       # warn when the root disk is fuller than this (%)
URL="${1:-http://localhost:8080}"   # web address to test; first argument or default
problems=0

echo "Health report for $(hostname) at $(date '+%Y-%m-%d %H:%M:%S')"
echo "------------------------------------------------------------"

# 1. Disk usage of the root file system, as a plain number
disk_used=$(df --output=pcent / | tail -n 1 | tr -dc '0-9')
if [ "$disk_used" -gt "$DISK_LIMIT" ]; then
  echo "[FAIL] Disk: ${disk_used}% used (limit ${DISK_LIMIT}%)"
  problems=$((problems + 1))
else
  echo "[ OK ] Disk: ${disk_used}% used"
fi

# 2. Available memory in MB
mem_available=$(free -m | awk '/^Mem:/ {print $7}')
echo "[INFO] Memory available: ${mem_available} MB"

# 3. Load average compared with CPU count
cpus=$(nproc)
load=$(cut -d ' ' -f 1 /proc/loadavg)
echo "[INFO] Load average (1 min): ${load} on ${cpus} CPUs"

# 4. Is the website answering?
status=$(curl -s -o /dev/null -w '%{http_code}' --max-time 5 "$URL")
if [ "$status" = "200" ]; then
  echo "[ OK ] Website ${URL} returned ${status}"
else
  echo "[FAIL] Website ${URL} returned ${status}"
  problems=$((problems + 1))
fi

echo "------------------------------------------------------------"
if [ "$problems" -eq 0 ]; then
  echo "All checks passed."
  exit 0
else
  echo "${problems} check(s) failed."
  exit 1
fi
