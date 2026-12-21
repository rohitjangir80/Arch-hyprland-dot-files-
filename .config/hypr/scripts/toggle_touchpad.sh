#!/bin/bash

DEVICE="asuf1204:00-2808:0202-touchpad"

STATE=$(hyprctl getoption "device:$DEVICE:enabled" | awk '/int:/ {print $2}')

if [ "$STATE" = "1" ]; then
    hyprctl keyword "device:$DEVICE:enabled" false
    notify-send "Touchpad" "Disabled"
else
    hyprctl keyword "device:$DEVICE:enabled" true
    notify-send "Touchpad" "Enabled"
fi
