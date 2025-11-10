#!/bin/bash

# Rofi Power Menu

if [ -z "$1" ]; then
    # Show power options
    echo "Shutdown"
    echo "Reboot"
    echo "Suspend"
    echo "Lock"
    echo "Logout"
    exit 0
fi

# Execute selected action
case "$1" in
    "Shutdown")
        systemctl poweroff
        ;;
    "Reboot")
        systemctl reboot
        ;;
    "Suspend")
        systemctl suspend
        ;;
    "Lock")
        hyprlock
        ;;
    "Logout")
        hyprctl dispatch exit
        ;;
esac
