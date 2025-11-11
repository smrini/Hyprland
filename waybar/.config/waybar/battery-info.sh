#!/bin/bash

# Waybar Battery Info with Unplug Tracking
# Optimized for efficiency

STATE_FILE="/tmp/battery-unplug-state"
TIME_HISTORY_FILE="/tmp/battery-time-history"
BAT_PATH="/sys/class/power_supply/BAT0"

# Read all battery info in one go (reduces disk I/O)
read -r CAPACITY < "$BAT_PATH/capacity" 2>/dev/null || CAPACITY=0
read -r STATUS < "$BAT_PATH/status" 2>/dev/null || STATUS="Unknown"
read -r POWER_NOW < "$BAT_PATH/power_now" 2>/dev/null || POWER_NOW=0
read -r ENERGY_NOW < "$BAT_PATH/energy_now" 2>/dev/null || ENERGY_NOW=0
read -r ENERGY_FULL < "$BAT_PATH/energy_full" 2>/dev/null || ENERGY_FULL=0

# Calculate time remaining
if [ "$POWER_NOW" -gt 0 ]; then
    if [ "$STATUS" = "Discharging" ]; then
        TIME_REMAINING_MIN=$((ENERGY_NOW * 60 / POWER_NOW))
    elif [ "$STATUS" = "Charging" ]; then
        TIME_REMAINING_MIN=$(((ENERGY_FULL - ENERGY_NOW) * 60 / POWER_NOW))
    else
        TIME_REMAINING_MIN=0
    fi
    
    # Simplified smoothing - use last 6 readings instead of 12
    if [ -f "$TIME_HISTORY_FILE" ]; then
        # Use tail to keep only last 5 lines, then append new one
        tail -n 5 "$TIME_HISTORY_FILE" > "${TIME_HISTORY_FILE}.tmp"
        echo "$TIME_REMAINING_MIN" >> "${TIME_HISTORY_FILE}.tmp"
        mv "${TIME_HISTORY_FILE}.tmp" "$TIME_HISTORY_FILE"
    else
        echo "$TIME_REMAINING_MIN" > "$TIME_HISTORY_FILE"
    fi
    
    # Simple average without sorting (much faster)
    SUM=0
    COUNT=0
    while IFS= read -r val; do
        SUM=$((SUM + val))
        COUNT=$((COUNT + 1))
    done < "$TIME_HISTORY_FILE"
    
    TIME_REMAINING_MIN=$((SUM / COUNT))
    
    # Format time
    if [ $TIME_REMAINING_MIN -gt 60 ]; then
        TIME_REMAINING="$((TIME_REMAINING_MIN / 60))h $((TIME_REMAINING_MIN % 60))m"
    else
        TIME_REMAINING="${TIME_REMAINING_MIN}m"
    fi
else
    TIME_REMAINING="N/A"
    [ -f "$TIME_HISTORY_FILE" ] && rm -f "$TIME_HISTORY_FILE"
fi

# Initialize state file if needed
if [ ! -s "$STATE_FILE" ]; then
    if [ "$STATUS" = "Discharging" ]; then
        printf "%s:%s:%s\n" "$(date +%s)" "$CAPACITY" "$STATUS" > "$STATE_FILE"
    else
        echo "0:0:$STATUS" > "$STATE_FILE"
    fi
fi

# Read previous state (single read operation)
IFS=':' read -r UNPLUG_TIME UNPLUG_CAPACITY PREV_STATUS < "$STATE_FILE"

# Handle corrupted state
[ -z "$PREV_STATUS" ] && PREV_STATUS="$STATUS" && UNPLUG_TIME=0 && UNPLUG_CAPACITY=0

# Detect state changes and update file
if [[ "$PREV_STATUS" =~ ^(Charging|Full|Not\ charging)$ ]] && [ "$STATUS" = "Discharging" ]; then
    # Just unplugged
    printf "%s:%s:%s\n" "$(date +%s)" "$CAPACITY" "$STATUS" > "$STATE_FILE"
    UNPLUG_TIME=$(date +%s)
    UNPLUG_CAPACITY=$CAPACITY
elif [ "$STATUS" != "Discharging" ]; then
    # Plugged in
    echo "0:0:$STATUS" > "$STATE_FILE"
    UNPLUG_TIME=0
    UNPLUG_CAPACITY=0
else
    # Still discharging - only update if status changed
    [ "$PREV_STATUS" != "$STATUS" ] && printf "%s:%s:%s\n" "$UNPLUG_TIME" "$UNPLUG_CAPACITY" "$STATUS" > "$STATE_FILE"
fi

# Calculate time since unplug (only if needed)
if [ "$UNPLUG_TIME" -gt 0 ]; then
    ELAPSED=$(($(date +%s) - UNPLUG_TIME))
    if [ $ELAPSED -ge 3600 ]; then
        TIME_SINCE="$((ELAPSED / 3600))h $((ELAPSED % 3600 / 60))m"
    else
        TIME_SINCE="$((ELAPSED / 60))m"
    fi
else
    TIME_SINCE="N/A"
fi

# Choose icon based on capacity
if [ "$STATUS" = "Charging" ]; then
    ICON=""
elif [ "$STATUS" = "Full" ]; then
    ICON="󰁹"
elif [ $CAPACITY -ge 90 ]; then
    ICON="󰁹"
elif [ $CAPACITY -ge 80 ]; then
    ICON="󰂂"
elif [ $CAPACITY -ge 70 ]; then
    ICON="󰂁"
elif [ $CAPACITY -ge 60 ]; then
    ICON="󰂀"
elif [ $CAPACITY -ge 50 ]; then
    ICON="󰁿"
elif [ $CAPACITY -ge 40 ]; then
    ICON="󰁾"
elif [ $CAPACITY -ge 30 ]; then
    ICON="󰁽"
elif [ $CAPACITY -ge 20 ]; then
    ICON="󰁼"
elif [ $CAPACITY -ge 10 ]; then
    ICON="󰁻"
else
    ICON="󰂃"
fi

# Determine CSS class
if [ $CAPACITY -le 10 ]; then
    CLASS="critical"
elif [ $CAPACITY -le 30 ]; then
    CLASS="warning"
elif [ "$STATUS" = "Charging" ]; then
    CLASS="charging"
else
    CLASS="normal"
fi

# Build tooltip
if [ "$STATUS" = "Discharging" ]; then
    if [ "$UNPLUG_TIME" -gt 0 ]; then
        TOOLTIP="Running on battery for: $TIME_SINCE\nUnplugged at: ${UNPLUG_CAPACITY}%\nCurrent: ${CAPACITY}%\nTime remaining: $TIME_REMAINING"
    else
        # No unplug tracking, but still show useful info
        TOOLTIP="Status: Discharging\nBattery: ${CAPACITY}%\nTime remaining: $TIME_REMAINING"
    fi
elif [ "$STATUS" = "Charging" ]; then
    TOOLTIP="Status: Charging\nCurrent: ${CAPACITY}%\nTime to full: $TIME_REMAINING"
elif [ "$STATUS" = "Full" ]; then
    TOOLTIP="Status: Battery Full\nCharge: ${CAPACITY}%"
elif [ "$STATUS" = "Not charging" ]; then
    TOOLTIP="Status: Not charging (Plugged in)\nBattery: ${CAPACITY}%"
else
    TOOLTIP="Status: $STATUS\nBattery: ${CAPACITY}%"
fi

# Output JSON for Waybar (single printf is faster than echo with escaping)
printf '{"text":"%s %d%%", "tooltip":"%s", "class":"%s", "percentage":%d}\n' \
    "$ICON" "$CAPACITY" "$TOOLTIP" "$CLASS" "$CAPACITY"
