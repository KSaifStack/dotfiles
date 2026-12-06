#!/bin/bash
if pgrep -x wf-recorder > /dev/null; then
    pkill -INT -x wf-recorder
    notify-send "Screen Recording" "Stopped"
else
    mkdir -p ~/Videos
    FILENAME="$HOME/Videos/recording-$(date +%Y%m%d-%H%M%S).mp4"
    notify-send "Screen Recording" "Started: $(basename "$FILENAME")"
    wf-recorder -o DP-2 -f "$FILENAME" &
    disown
fi
