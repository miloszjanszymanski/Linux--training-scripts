#!/usr/bin/env bash 
#run env app to fins bash interprete (script can run on any system with bash)

set -euo pipefail

DOWNLOADS_DIR="${DOWNLOADS_DIR:-$HOME/Downloads}" #use default value if present and set, if not - use provided
DATE_FOLDER_NAME="$(date +'%d-%m-%Y')" # after ,,+,, we define what type of date data we need
TARGET_DIR="${DOWNLOADS_DIR}/${DATE_FOLDER_NAME}"

DATE_PATTERN='^[0-9]{2}-[0-9]{2}-[0-9]{4}$' #define regex pattern

if [[ ! -d "$DOWNLOADS_DIR" ]]; then #check presence of downloads dir
    echo "Error: directory '$DOWNLOADS_DIR' is not present." >&2  #>&2 - sending response to stderr (standar eror stream), not regular output
    exit 1
fi

mkdir -p "$TARGET_DIR" # -p create parent directories if needed, do nothing if dir exists
echo "Target folder: $TARGET_DIR"

should_skip() {
    local item_name="$1" #local variable, use first argument passed to should_skip

    if [[ "$item_name" == "$DATE_FOLDER_NAME" ]]; then
        return 0
    fi

    if [[ "$item_name" =~ $DATE_PATTERN ]]; then
        return 0
    fi

    return 1
}
moved_count=0
skipped_count=0

for item in "$DOWNLOADS_DIR"/*; do
    item_name="$(basename "$item")"
    if should_skip "$item_name"; then
        echo "Skipping: $item_name"
        ((skipped_count++)) || true
        continue
    fi

    mv -- "$item" "$TARGET_DIR"/
    echo "Moved: $item_name"
    ((moved_count++)) || true
done

echo
echo "Moved: $moved_count, skipped: $skipped_count."
echo "All files and directories moved to: $TARGET_DIR"
#TODO
#add automatic execution on system startup on certain days (cron job)
#add skipping mechansm of previously created directories with date pattern in name (regex)
