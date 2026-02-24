#!/bin/bash
# ============================================================
# system_health.sh — System Health Monitor
# Author: Lorenzo Falcon
# Description: Monitors CPU, RAM, Disk, and Network usage.
# Logs results and alerts when thresholds are hit.
# ============================================================
# --------------------
# CONFIGURATION
# --------------------
# Edit these thresholds to change when alerts trigger (in %)
CPU_THRESHOLD=80
RAM_THRESHOLD=80
DISK_THRESHOLD=90
# Where to save the log file
LOG_FILE="$HOME/system_health.log"
# --------------------
# COLORS (makes output easier to read in terminal)
# --------------------
RED='\033[0;31m'
YELLOW='\033[1;33m'
GREEN='\033[0;32m'
CYAN='\033[0;36m'
BOLD='\033[1m'
RESET='\033[0m'
# --------------------
# HELPER FUNCTIONS
# --------------------
# Get current timestamp
timestamp() {
date +"%Y-%m-%d %H:%M:%S"
}
# Print a section header
print_header() {
echo -e "\n${CYAN}${BOLD}=============================${RESET}"
echo -e "${CYAN}${BOLD} $1${RESET}"
echo -e "${CYAN}${BOLD}=============================${RESET}"

}
# Log a message to both terminal and log file
log() {
echo -e "$1"
# Strip color codes when writing to log file
echo "$1" | sed 's/\x1b\[[0-9;]*m//g' >> "$LOG_FILE"
}
# Compare a value to a threshold and color code it
# Usage: check_threshold <value> <threshold> <label> <unit>
check_threshold() {
local value=$1
local threshold=$2
local label=$3
local unit=$4
if (( $(echo "$value >= $threshold" | bc -l) )); then
log "${RED} [ALERT] $label: ${value}${unit} — Exceeds threshold of ${threshold}${unit}!${RESET}"
elif (( $(echo "$value >= $threshold * 0.75" | bc -l) )); then
log "${YELLOW} [WARN] $label: ${value}${unit} — Getting high (threshold: ${threshold}${unit})${RESET}"
else
log "${GREEN} [OK] $label: ${value}${unit}${RESET}"
fi
}
# --------------------
# MONITORING FUNCTIONS
# --------------------
check_cpu() {
print_header "CPU USAGE"
# Get CPU idle percentage, then calculate usage
# 'top -bn1' runs top once in batch mode, we grep the CPU line
local cpu_idle
cpu_idle=$(top -bn1 | grep "Cpu(s)" | awk '{print $8}' | tr -d '%')
# Handle different versions of top output
if [ -z "$cpu_idle" ]; then
cpu_idle=$(top -bn1 | grep "%Cpu" | awk '{print $8}')
fi
local cpu_usage
cpu_usage=$(echo "100 - $cpu_idle" | bc)
log " Timestamp: $(timestamp)"

check_threshold "$cpu_usage" "$CPU_THRESHOLD" "CPU Usage" "%"
# Show top 3 CPU-hungry processes
log "\n ${BOLD}Top CPU Processes:${RESET}"
ps aux --sort=-%cpu | awk 'NR==2,NR==4 {printf " %-10s %-6s %-s\n", $1, $3"%", $11}' | while read line; do
log " $line"
done
}
check_ram() {
print_header "MEMORY (RAM) USAGE"
# 'free' shows memory in kilobytes
local total used free_mem
total=$(free -m | awk '/^Mem:/ {print $2}')
used=$(free -m | awk '/^Mem:/ {print $3}')
free_mem=$(free -m | awk '/^Mem:/ {print $4}')
# Calculate usage percentage
local ram_usage
ram_usage=$(echo "scale=1; $used * 100 / $total" | bc)
log " Timestamp: $(timestamp)"
log " Total RAM : ${total} MB"
log " Used RAM : ${used} MB"
log " Free RAM : ${free_mem} MB"
check_threshold "$ram_usage" "$RAM_THRESHOLD" "RAM Usage" "%"
# Show top 3 RAM-hungry processes
log "\n ${BOLD}Top Memory Processes:${RESET}"
ps aux --sort=-%mem | awk 'NR==2,NR==4 {printf " %-10s %-6s %-s\n", $1, $4"%", $11}' | while read line; do
log " $line"
done
}
check_disk() {
print_header "DISK USAGE"
log " Timestamp: $(timestamp)"
# Loop through all mounted partitions
# 'df -h' shows disk usage in human readable format
df -h | grep -vE '^Filesystem|tmpfs|cdrom|udev' | while read -r line; do
local mount usage_raw usage
mount=$(echo "$line" | awk '{print $6}')
usage_raw=$(echo "$line" | awk '{print $5}' | tr -d '%')
usage=$(echo "$line" | awk '{print $5}')

local size used_space avail
size=$(echo "$line" | awk '{print $2}')
used_space=$(echo "$line" | awk '{print $3}')
avail=$(echo "$line" | awk '{print $4}')
log "\n Mount: ${BOLD}$mount${RESET}"
log " Size: $size | Used: $used_space | Available: $avail"
check_threshold "$usage_raw" "$DISK_THRESHOLD" "Disk Usage" "%"
done
}
check_network() {
print_header "NETWORK INFO"
log " Timestamp: $(timestamp)"
# Show active network interfaces and their IP addresses
log "\n ${BOLD}Active Interfaces:${RESET}"
ip -br addr show | grep -v "^lo" | while read -r line; do
local iface state ip
iface=$(echo "$line" | awk '{print $1}')
state=$(echo "$line" | awk '{print $2}')
ip=$(echo "$line" | awk '{print $3}')
if [ "$state" == "UP" ]; then
log " ${GREEN}[UP]${RESET} $iface — $ip"
else
log " ${RED}[DOWN]${RESET} $iface"
fi
done
# Show open connections count
local connections
connections=$(ss -t | grep -c ESTAB 2>/dev/null || echo "0")
log "\n Active TCP Connections: ${BOLD}$connections${RESET}"
}
check_uptime() {
print_header "SYSTEM UPTIME"
log " $(uptime -p)"
log " Logged in users: $(who | wc -l)"
}
# --------------------
# MAIN — Runs everything
# --------------------

main() {
# Write a separator to the log file so each run is easy to find
echo "" >> "$LOG_FILE"
echo "======================================================" >> "$LOG_FILE"
echo " HEALTH CHECK — $(timestamp)" >> "$LOG_FILE"
echo "======================================================" >> "$LOG_FILE"
echo -e "${BOLD}${CYAN}"
echo " ██╗ ██╗███████╗ █████╗ ██╗ ████████╗██╗ ██╗"
echo " ██║ ██║██╔════╝██╔══██╗██║ ╚══██╔══╝██║ ██║"
echo " ███████║█████╗ ███████║██║ ██║ ███████║"
echo " ██╔══██║██╔══╝ ██╔══██║██║ ██║ ██╔══██║"
echo " ██║ ██║███████╗██║ ██║███████╗██║ ██║ ██║"
echo " ╚═╝ ╚═╝╚══════╝╚═╝ ╚═╝╚══════╝╚═╝ ╚═╝ ╚═╝"
echo -e " System Health Monitor v1.0${RESET}"
echo -e " ${CYAN}Hostname: $(hostname) | $(timestamp)${RESET}"
check_uptime
check_cpu
check_ram
check_disk
check_network
echo -e "\n${GREEN}${BOLD} Health check complete! Log saved to: $LOG_FILE${RESET}\n"
}
# Run it
main
