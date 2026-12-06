#!/bin/bash
STATE_FILE="$HOME/.cache/nightmode_state"
STATE=$(cat "$STATE_FILE" 2>/dev/null)

if [[ "$STATE" == "on" ]]; then
    hyprctl hyprsunset identity
    echo "off" > "$STATE_FILE"
else
    hyprctl hyprsunset temperature 4000
    echo "on" > "$STATE_FILE"
fi

pkill -RTMIN+8 waybar
