#!/bin/bash
STATE_FILE="$HOME/.cache/nightmode_state"
STATE=$(cat "$STATE_FILE" 2>/dev/null)
MOON=$'\uf186'
SUN=$'\uf185'

if [[ -z "$STATE" || "$STATE" == "off" ]]; then
    echo "{\"text\": \"$SUN\", \"class\": \"inactive\", \"tooltip\": \"Night mode: off\"}"
else
    echo "{\"text\": \"$MOON ${STATE}K\", \"class\": \"active\", \"tooltip\": \"Night mode: ${STATE}K\"}"
fi
