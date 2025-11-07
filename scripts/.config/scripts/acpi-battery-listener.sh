#!/bin/bash
# ACPI event listener for instant battery notifications
# This monitors ACPI events in real-time

export DISPLAY=:0
export DBUS_SESSION_BUS_ADDRESS="unix:path=/run/user/$(id -u)/bus"

# Listen to ACPI events and trigger battery notification script
acpi_listen | while IFS= read -r event; do
    case "$event" in
        *"ac_adapter"*|*"battery"*|*"BAT0"*)
            # Small delay to let the kernel update battery status
            sleep 0.5
            ~/.config/scripts/battery-notify.sh &
            ;;
    esac
done
