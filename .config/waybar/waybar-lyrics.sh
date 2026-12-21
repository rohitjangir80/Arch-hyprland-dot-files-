#!/usr/bin/env bash

# Kill existing instances if reloaded
pkill -f "sptlrx pipe" 2>/dev/null

# Monitor MPRIS playback state and stream current lyric line
sptlrx pipe --format '{"text": "{{.Word}}", "tooltip": "{{.Word}}"}' 2>/dev/null | while read -r line; do
    status=$(playerctl status 2>/dev/null)
    if [ "$status" = "Playing" ]; then
        echo "$line"
    else
        echo '{"text": "", "tooltip": "Paused"}'
    fi
done
