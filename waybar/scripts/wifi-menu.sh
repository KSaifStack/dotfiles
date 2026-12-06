#!/bin/bash
LOCK=$'\uf023'

get_wifi_icon() {
    local signal=$1
    if (( signal >= 80 )); then echo "󰤨"
    elif (( signal >= 60 )); then echo "󰤥"
    elif (( signal >= 40 )); then echo "󰤢"
    elif (( signal >= 20 )); then echo "󰤟"
    else echo "󰤯"
    fi
}

mapfile -t raw < <(nmcli -t -f IN-USE,SSID,SECURITY,SIGNAL device wifi list | sort -t: -k4 -rn | awk -F: '!seen[$2]++')

declare -a display
declare -A lookup
active_index=-1
i=0

for line in "${raw[@]}"; do
    IFS=: read -r inuse ssid sec signal <<< "$line"
    [[ -z "$ssid" ]] && continue
    wifi_icon=$(get_wifi_icon "$signal")
    if [[ "$sec" == "--" || -z "$sec" ]]; then
        lock_icon="  "
    else
        lock_icon="$LOCK "
    fi
    label=$(printf "%s %s %-22s %3s%%" "$wifi_icon" "$lock_icon" "$ssid" "$signal")
    display+=("$label")
    lookup["$label"]="$ssid"
    [[ "$inuse" == "*" ]] && active_index=$i
    ((i++))
done

THEME_ARGS=(-theme-str 'listview {columns: 1; lines: 7;} window {location: northeast; anchor: northeast; x-offset: -10px; y-offset: 30px; width: 300px;} element {padding: 5px 8px;} * {font: "JetBrainsMono Nerd Font 12";}')

if [[ $active_index -ge 0 ]]; then
    chosen=$(printf "%s\n" "${display[@]}" | rofi -dmenu -p "Wi-Fi" -a "$active_index" "${THEME_ARGS[@]}")
else
    chosen=$(printf "%s\n" "${display[@]}" | rofi -dmenu -p "Wi-Fi" "${THEME_ARGS[@]}")
fi

[[ -z "$chosen" ]] && exit 0
ssid="${lookup[$chosen]}"
[[ -z "$ssid" ]] && exit 0

if nmcli -t -f NAME connection show | grep -qx "$ssid"; then
    nmcli connection up "$ssid"
    notify-send "Wi-Fi" "Connected to $ssid"
else
    password=$(rofi -dmenu -p "Password for $ssid" -password "${THEME_ARGS[@]}")
    if nmcli device wifi connect "$ssid" password "$password" > /dev/null 2>&1; then
        notify-send "Wi-Fi" "Connected to $ssid"
    else
        notify-send "Wi-Fi" "Failed to connect to $ssid"
    fi
fi
