#!/bin/bash
# cluster.skill — Quick Cluster Health Check
#
# Usage: ./health-check.sh <username> <cluster-ip>
# Example: ./health-check.sh rc 10.0.0.1
#
# This script runs a quick health check on your HPC cluster and reports:
# - Uptime and load
# - Disk usage on key mount points
# - LSF queue status
# - Node availability

set -e

USERNAME="${1:?Usage: $0 <username> <cluster-ip>}"
CLUSTER_IP="${2:?Usage: $0 <username> <cluster-ip>}"

echo "=== CLUSTER HEALTH CHECK ==="
echo "Target: ${USERNAME}@${CLUSTER_IP}"
echo "Time: $(date)"
echo ""

ssh "${USERNAME}@${CLUSTER_IP}" '
echo "=== UPTIME ==="
uptime

echo ""
echo "=== DISK USAGE ==="
df -h / /home /nfshome /gpfsHOME 2>/dev/null || df -h / /home 2>/dev/null

echo ""
echo "=== QUEUE STATUS ==="
# Source LSF profile if available
if [ -f /gpfsHOME/proc/lsf/conf/profile.lsf ]; then
    . /gpfsHOME/proc/lsf/conf/profile.lsf 2>/dev/null
fi
bqueues 2>/dev/null || echo "LSF not available or bqueues not found"

echo ""
echo "=== NODE STATUS ==="
bhosts 2>/dev/null | head -30 || echo "LSF not available or bhosts not found"

echo ""
echo "=== RECENT JOBS (last 20) ==="
bjobs -w 2>/dev/null | head -20 || echo "LSF not available or bjobs not found"

echo ""
echo "=== MEMORY (MB) ==="
free -m 2>/dev/null | head -3

echo ""
echo "=== HEALTH CHECK COMPLETE ==="
'
