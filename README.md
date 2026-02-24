System Health Monitor
A Bash script for Ubuntu/Linux that monitors CPU, RAM, Disk, and Network usage from
the terminal. Designed as a lightweight, no-dependency alternative to GUI tools — perfect
for headless servers or quick checks.

Features
CPU Usage — real-time usage % with top processes
RAM Usage — total, used, and free memory breakdown
Disk Usage — checks all mounted partitions
Network Info — active interfaces, IPs, and TCP connections
Color-coded alerts — Green / Yellow / Red based on thresholds
Auto-logging — saves every run to ~/system_health.log
Configurable thresholds — easy to customize at the top of the script

Getting Started
Prerequisites
Ubuntu 20.04+ (or any Debian-based Linux distro)
Bash 4.0+
bc package (usually pre-installed — install with sudo apt install bc )
Installation

# Clone the repo
git clone https://github.com/LorenzoFalcon/system-health-monitor.git
# Move into the project folder
cd system-health-monitor

# Make the script executable
chmod +x system_health.sh
# Run it!
./system_health.sh

Configuration
Open system_health.sh and edit the thresholds at the top of the file:
CPU_THRESHOLD=80 # Alert when CPU usage hits 80%
RAM_THRESHOLD=80 # Alert when RAM usage hits 80%
DISK_THRESHOLD=90 # Alert when any disk hits 90% full
Change these numbers to whatever makes sense for your system.

Automate It with Cron (Optional)
Want it to run automatically every hour? Add it to your crontab:

Project Structure
system-health-monitor/
├── system_health.sh # Main script
└── README.md # This file

What I Learned Building This
Reading system stats using Linux commands: top , free , df , ip , ss , ps
Bash scripting: functions, variables, loops, conditionals
Using awk and grep to parse command output
Writing clean, commented, readable shell scripts

Sample Output
HEALTH — 2024-01-15 14:32:01
=============================
[OK] CPU Usage: 12%
[WARN] RAM Usage: 76% — Getting high (threshold: 80%)
[OK] Disk Usage (/) : 45%
[UP] eth0 — 192.168.1.10/24
Active TCP Connections: 8

Future Ideas
Email/SMS alerts when thresholds are exceeded
HTML report generation
Support for monitoring remote servers over SSH
Telegram bot notifications

Author
Lorenzo Falcon
Help Desk Technician | Aspiring Systems/Security Admin
CompTIA Security+ (In Progress)

