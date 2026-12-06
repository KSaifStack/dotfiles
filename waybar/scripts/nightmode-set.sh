#!/bin/bash
VALUE="$1"
STATE_FILE="$HOME/.cache/nightmode_state"

if [[ "$VALUE" == "off" ]]; then
    hyprctl hyprsunset identity
    echo "off" > "$STATE_FILE"
else
    hyprctl hyprsunset temperature "$VALUE"
    echo "$VALUE" > "$STATE_FILE"
fi

pkill -RTMIN+8 waybar
