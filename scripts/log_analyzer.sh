#!/bin/bash

set -euo pipefail #-u-blocks undefined variables, -e- fails on any error, pipefail- fails if any command in a pipeline fails

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)" #BASH_SOURCE[0] - path to currently executing script, dirname - parent directory, entire line - absolute path to script location
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

CONFIG_FILE="$PROJECT_DIR/config/log_analyzer.conf"

REPORT_DIR="$PROJECT_DIR/reports"
REPORT_FILE="$REPORT_DIR/log_analysis.txt"

mkdir -p "$REPORT_DIR"

source "$CONFIG_FILE"

log()
{
    echo "$1" >> "$REPORT_FILE"
}

> "$REPORT_FILE" #remove existing conternt of file 

log "========================================"
log "Linux Log Analysis"
log "Generated: date"
log "========================================"
log ""

if [[ ! -f "$LOG_FILE" ]] #check if log file does not exists
then
    log "Log file not found."
    exit 1
fi

log "Analyzed file:"
log "$LOG_FILE"

log ""

log "Total lines:"
wc -l "$LOG_FILE" #count lines in log file

log ""

log "Errors:"
grep -i "error" "$LOG_FILE" || true #looking for ,,error,, in log file, -i - no case sensitivity
log ""

log "Warnings:"
grep -i "warning" "$LOG_FILE" || true 

log ""

log "Failed SSH logins:"
grep "Failed password" "$LOG_FILE" || true #looking for ,,failed password,, in log file
log ""




#add some sort of summary of analysis, maybe simple chart??  
#checking failed  login attempts timestamp - display time if more that 3 failed attempts in short period of time, 
# handle case that there is no errors/ warining/ failed sssh logins - display info about  that