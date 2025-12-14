#!/bin/bash
# This script wraps youtubeuploader to capture the YouTube URL after upload

# Run youtubeuploader and capture output
OUTPUT=$(./youtubeuploader.exe "$@" 2>&1)
echo "$OUTPUT"

# Extract YouTube URL from output
URL=$(echo "$OUTPUT" | grep -oP 'https://www\.youtube\.com/watch\?v=[a-zA-Z0-9_-]+' | head -1)

if [ ! -z "$URL" ]; then
    # Get current date
    DATE=$(date +%Y-%m-%d)

    # Extract title from arguments (if passed with -title flag)
    TITLE=""
    for i in "$@"; do
        if [[ "$prev" == "-title" ]]; then
            TITLE="$i"
            break
        fi
        prev="$i"
    done

    # If no title found, use default
    if [ -z "$TITLE" ]; then
        TITLE="VOD - $DATE"
    fi

    # Add to JSON file using jq
    if [ -f "vods.json" ]; then
        ./jq.exe --arg url "$URL" --arg title "$TITLE" --arg date "$DATE" \
            '.vods += [{url: $url, title: $title, date: $date, addedAt: (now | todate)}]' \
            vods.json > vods_temp.json && mv vods_temp.json vods.json
    fi

    echo "VOD added to list: $URL"
fi