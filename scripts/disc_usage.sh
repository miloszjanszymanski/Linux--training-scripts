#!/bin/bash

set -e #exit on any error

THRESHOLD=80

LOG_DIR="../logs"
LOG_FILE="$LOG_DIR/disk_usage.log"


mkdir -p "$LOG_DIR" #create if not present, no error if present

#function definition
check_disk() 
{

usage=$(df / | awk 'NR==2 {print $5}' | sed 's/%//') #df - info about disk space/ file system, awk - processing text in columns, NR=2 - number of record, $5 - fifth column, sed 's/%//' - remove %, removing % for further step - compare to THRESHOLD

echo "$(date) - Disk usage: ${usage}%" >> "$LOG_FILE" #compare and add result to existing log file, >> appends


if [ "$usage" -ge "$THRESHOLD" ] # -ge - greater of equal to
then

    echo "WARNING: Disk usage above ${THRESHOLD}%"

    echo "$(date) WARNING: Disk usage above threshold" \
    >> "$LOG_FILE"

else

    echo "Disk usage OK: ${usage}%"

fi

}

check_disk #function call