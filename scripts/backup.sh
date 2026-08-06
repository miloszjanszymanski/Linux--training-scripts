#!/bin/bash

set -euo pipefail #-u-blocks undefined variables, -e- fails on any error, pipefail- fails if any command in a pipeline fails

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)" #BASH_SOURCE[0] - path to currently executing script, dirname - parent directory
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

BACKUP_DIRECTORY="$PROJECT_DIR/backups"

LOG_DIRECTORY="$PROJECT_DIR/logs"

LOG_FILE="$LOG_DIRECTORY/backup.log"

CONFIG_FILE="$PROJECT_DIR/config/backup.conf"

if [[ ! -f "$CONFIG_FILE" ]]; then #check conf file presence, -f - file
    echo "Configuration file not found."
    exit 1
fi

source "$CONFIG_FILE"

#check if required variables from config file exist
: "${SOURCE_DIRECTORY:?SOURCE_DIRECTORY is not defined in configuration file}"
: "${RETENTION_DAYS:?RETENTION_DAYS is not defined in configuration file}"
: "${COMPRESSION:?COMPRESSION is not defined in configuration file}"

mkdir -p "$BACKUP_DIRECTORY" #-p - create if it doesn't exist, no error
mkdir -p "$LOG_DIRECTORY"

#function for writing logs
log()
{
    echo "$(date '+%Y-%m-%d %H:%M:%S') - $1" >> "$LOG_FILE"
}

DATE=$(date +"%Y-%m-%d_%H-%M-%S")

ARCHIVE_NAME="backup_${DATE}.tar.${COMPRESSION}"

ARCHIVE_PATH="$BACKUP_DIRECTORY/$ARCHIVE_NAME"

log "----------------------------------------"

log "Starting backup"

if [[ ! -d "$SOURCE_DIRECTORY" ]]; then #check if source directory exists, -d - directory

    log "Source directory not found: $SOURCE_DIRECTORY"

    exit 1

fi

log "Creating archive..."

tar -czf \
"$ARCHIVE_PATH" \
"$SOURCE_DIRECTORY" #-c - create, -z - gzip, -f - file

log "Archive created:"
log "$ARCHIVE_NAME"

log "Removing expired backups..."

find "$BACKUP_DIRECTORY" \
-type f \
-name "*.tar.*" \
-mtime +"$RETENTION_DAYS" \
-delete

log "Backup completed successfully."

echo
echo "Backup completed."
echo "Archive:"
echo "$ARCHIVE_PATH"

exit 0