#!/bin/bash

set -euo pipefail #-u-blocks undefined variables, -e- fails on any error, pipefail- fails if any command in a pipeline fails

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)" #BASH_SOURCE[0] - path to currently executing script, dirname - parent directory, entire line - absolute path to script location
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

CONFIG_FILE="$PROJECT_DIR/config/log_analyzer.conf"

REPORT_DIR="$PROJECT_DIR/reports"
REPORT_FILE="$REPORT_DIR/log_analysis.txt"

FAILED_LOGIN_WINDOW_SECONDS=300  # 5 minutes
FAILED_LOGIN_THRESHOLD=3         # alert if MORE than this many attempts in the window

mkdir -p "$REPORT_DIR"

source "$CONFIG_FILE"

log()
{
    echo "$1" >> "$REPORT_FILE"
}

> "$REPORT_FILE" #remove existing content of file

log "========================================"
log "Linux Log Analysis"
log "Generated: $(date)"
log "========================================"
log ""

if [[ ! -f "$LOG_FILE" ]] #check if log file does not exist
then
    log "Log file not found."
    exit 1
fi

log "Analyzed file:"
log "$LOG_FILE"
log ""

TOTAL_LINES=$(wc -l < "$LOG_FILE")
log "Total lines: $TOTAL_LINES"
log ""

ERROR_LINES="$(grep -i "error" "$LOG_FILE" || true)" #looking for ,,error,, in log file, -i - no case sensitivity
ERROR_COUNT=0
log "Errors:"
if [[ -z "$ERROR_LINES" ]]; then #if there is no error lines from grep, -z - check if string is empty
    log "No errors found."
else
    ERROR_COUNT=$(echo "$ERROR_LINES" | wc -l)
    log "$ERROR_LINES"
fi
log ""

WARNING_LINES="$(grep -i "warning" "$LOG_FILE" || true)"
WARNING_COUNT=0
log "Warnings:"
if [[ -z "$WARNING_LINES" ]]; then
    log "No warnings found."
else
    WARNING_COUNT=$(echo "$WARNING_LINES" | wc -l)
    log "$WARNING_LINES"
fi
log ""

log "Summary"
log "========================================"
log "Total lines analyzed:      $TOTAL_LINES"
log "Errors found:               $ERROR_COUNT"
log "Warnings found:              $WARNING_COUNT"

#checking failed  login attempts timestamp - display time if more that 3 failed attempts in short period of time, 