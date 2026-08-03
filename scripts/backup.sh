#!/bin/bash

set -euo pipefail #-u-blocks undefined variables, -e- fails on any error, pipefail- fails if any command in a pipeline fails

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)" #BASH_SOURCE[0] - path to currently executing script, dirname - parent directory
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

CONFIG_FILE="$PROJECT_DIR/config/backup.conf"

if [[ ! -f "$CONFIG_FILE" ]]; then #check conf file presence, -f - file
    echo "Configuration file not found."
    exit 1
fi

source "$CONFIG_FILE"

mkdir -p "$BACKUP_DIRECTORY" #-p - create if it doesn't exist, no error
mkdir -p "$(dirname "$LOG_FILE")"

DATE=$(date +"%Y-%m-%d_%H-%M-%S")
ARCHIVE_NAME="backup_${DATE}.tar.${COMPRESSION}"

echo "----------------------------------------" >> "$LOG_FILE"
echo "$(date) Starting backup" >> "$LOG_FILE"

if [[ ! -d "$SOURCE_DIRECTORY" ]]; then #check if source directory exists, -d - directory
    echo "$(date) Source directory not found." >> "$LOG_FILE"
    exit 1
fi

echo "$(date) Creating archive..." >> "$LOG_FILE"

tar -czf \ 
"$BACKUP_DIRECTORY/$ARCHIVE_NAME" \
"$SOURCE_DIRECTORY" #-c - create, -z - gzip, -f - file

echo "$(date) Archive created:" >> "$LOG_FILE"
echo "$ARCHIVE_NAME" >> "$LOG_FILE"

echo "$(date) Removing expired backups..." >> "$LOG_FILE"

find "$BACKUP_DIRECTORY" \
-type f \
-name "*.tar.gz" \
-mtime +"$RETENTION_DAYS" \
-delete

echo "$(date) Backup completed successfully." >> "$LOG_FILE"

echo
echo "Backup completed."
echo "Archive:"
echo "$BACKUP_DIRECTORY/$ARCHIVE_NAME"