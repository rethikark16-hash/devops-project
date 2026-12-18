#!/usr/bin/env bash
# Checks disk, memory, CPU and app health. Logs with timestamps.
set -u

LOG_FILE="${LOG_FILE:-$(dirname "$0")/../logs/monitor.log}"
HEALTH_URL="${HEALTH_URL:-http://localhost/health}"
DISK_MAX=80; MEM_MAX=80; CPU_MAX=80

mkdir -p "$(dirname "$LOG_FILE")"
log() { echo "$(date '+%Y-%m-%d %H:%M:%S') [$1] $2" | tee -a "$LOG_FILE"; }

check() {  # name value threshold
  if [ "$2" -ge "$3" ]; then log WARN "$1 usage is $2% (limit $3%)"
  else log INFO "$1 usage is $2%"; fi
}

disk=$(df / --output=pcent | tail -1 | tr -dc '0-9')
mem=$(free | awk '/Mem:/ {printf "%d", $3/$2*100}')
cpu=$(vmstat 1 2 | tail -1 | awk '{print 100-$15}')

check "Disk" "$disk" "$DISK_MAX"
check "Memory" "$mem" "$MEM_MAX"
check "CPU" "$cpu" "$CPU_MAX"

code=$(curl -s -o /dev/null -m 5 -w '%{http_code}' "$HEALTH_URL")
if [ "$code" = "200" ]; then
  log INFO "App healthy (HTTP 200)"
else
  log ERROR "App unhealthy (HTTP ${code:-none})"
  exit 1
fi
