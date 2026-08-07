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
log "Users with login shells:"
awk -F: '$7 !~ "/nologin|false/" {print $1 " - " $7}' /etc/passwd # looking for 7th column - abs path to shell, if it does not contain /nologin or /false, print username and shell path, /nologin|false/ - regex - first or second option
log ""
log "Users with UID >= 1000:"
awk -F: '$3 >= 1000 {print $1 " UID:" $3}' /etc/passwd #looking for UIDs greateer or equal to 1000 - values 1000 or greater are regular users
log ""
log "Users with sudo privileges:"

if [[ -f /etc/group ]] #check if /etc/group file exists
then

    grep sudo /etc/group || log "No sudo group found" #search /etc/group for ,,sudo,,, if not found - log info
fi

log ""
log "Home directory permissions:"

for directory in /home/* #iterate through all directories in /home and check
do

    if [[ -d "$directory" ]]
    then

        ls -ld "$directory" #display detailed info about directory, "$directory" - handle direcory names with spaces

    fi

done
log ""
log "Audit completed."
echo "User audit report created:"
echo "$REPORT_FILE"