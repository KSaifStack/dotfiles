#!/bin/bash

get_tooltip() {
  VOL=$(pactl get-sink-volume @DEFAULT_SINK@ | grep -oP '\d+(?=%)' | head -1)
  MIC=$(pactl get-source-volume @DEFAULT_SOURCE@ | grep -oP '\d+(?=%)' | head -1)
  echo " Volume: ${VOL}%  |   Mic: ${MIC}%"
}

TOOLTIP=$(get_tooltip)
LAST_UPDATE=0

cava -p ~/.config/cava/config-waybar | sed -u \
  -e 's/0/▁/g' -e 's/1/▂/g' -e 's/2/▃/g' \
  -e 's/3/▄/g' -e 's/4/▅/g' -e 's/5/▆/g' \
  -e 's/6/▇/g' -e 's/7/█/g' \
  -e 's/;//g' | while IFS= read -r line; do
    NOW=$(date +%s)
    if (( NOW - LAST_UPDATE >= 2 )); then
      TOOLTIP=$(get_tooltip)
      LAST_UPDATE=$NOW
    fi
    printf '{"text":"%s","tooltip":"%s"}\n' "$line" "$TOOLTIP"
  done
