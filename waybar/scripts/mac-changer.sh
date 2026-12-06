#!/bin/bash
INTERFACE="wlp6s0"

# Use pkexec to bundle the root actions under a single GUI password prompt
pkexec sh -c "ip link set dev $INTERFACE down && macchanger -r $INTERFACE && ip link set dev $INTERFACE up"

# Notify you of the status based on whether you typed the password or cancelled
if [ $? -eq 0 ]; then
    notify-send "MAC Address Changed" "Your Wi-Fi MAC address (wlp6s0) has been randomized." -i network-wireless
else
    notify-send "Action Cancelled" "MAC address change aborted." -i dialog-error
fi

