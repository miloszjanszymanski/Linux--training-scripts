#!/bin/bash
#########################################
# Linux System Information Script
# Version: 1.0
#########################################

set -e

echo "================================"
echo " Linux System Information"
echo "================================"

echo
echo "Hostname:"
hostname

echo
echo "Operating System:"
cat /etc/os-release | grep PRETTY_NAME

echo
echo "Kernel:"
uname -r

echo
echo "CPU:"
lscpu | grep "Model name"

echo
echo "CPU cores:"
nproc

echo
echo "Memory:"
free -h

echo
echo "Disk usage:"
df -h /

echo
echo "Network:"
ip -br address

echo
echo "Uptime:"
uptime