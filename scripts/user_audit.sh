#!/bin/bash

set -euo pipefail #-u-blocks undefined variables, -e- fails on any error, pipefail- fails if any command in a pipeline fails

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)" #BASH_SOURCE[0] - path to currently executing script, dirname - parent directory
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
REPORT_DIRECTORY="$PROJECT_DIR/reports"
REPORT_FILE="$REPORT_DIRECTORY/user_audit_report.txt"

mkdir -p "$REPORT_DIRECTORY"

log()
{
    echo "$1" >> "$REPORT_FILE"
}

> "$REPORT_FILE" #remove existing conternt of file 

DATE=$(date '+%Y-%m-%d %H:%M:%S')

log "Linux User Audit Report"
log "Generated: $DATE"
log ""
log "Current user:"
whoami
log ""
log "All local users:"
awk -F: '{print $1}' /etc/passwd # awk -text processing, -F: - set : separator, $1 - 1st column
log ""
#add users without blocked shell check
#add sorting UUID greater that 1000
#add sudo users check
# add home dir permisions check (for loop ???)
# finish loging

