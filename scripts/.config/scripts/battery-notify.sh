#!/bin/bash
# Battery notification script for different states
# Monitors: charging, discharging, full, low, and critical battery
# Triggered by udev events for instant notifications

# Configuration
BATTERY_PATH="/sys/class/power_supply/BAT0"
LOW_THRESHOLD=20
CRITICAL_THRESHOLD=10
FULL_THRESHOLD=95

# State file to prevent duplicate notifications
STATE_FILE="${XDG_RUNTIME_DIR:-/run/user/$UID}/battery_notification_state"

# Get the user's display and dbus session for notifications
export DISPLAY=:0
export DBUS_SESSION_BUS_ADDRESS="unix:path=/run/user/$(id -u)/bus"

# Check if battery exists
if [[ ! -d "$BATTERY_PATH" ]]; then
    echo "Battery not found at $BATTERY_PATH"
    exit 1
fi

# Read battery information
CAPACITY=$(cat "$BATTERY_PATH/capacity" 2>/dev/null || echo "0")
STATUS=$(cat "$BATTERY_PATH/status" 2>/dev/null || echo "Unknown")

# Read previous state
PREV_STATE=""
[[ -f "$STATE_FILE" ]] && PREV_STATE=$(cat "$STATE_FILE")

# Determine current state
CURRENT_STATE="$STATUS-$CAPACITY"

# Function to send notification with icon fallback
send_notification() {
    local urgency="$1"
    local icon="$2"
    local title="$3"
    local message="$4"
    
    # Try multiple icon strategies:
    # 1. Try symbolic icon (modern)
    # 2. Try non-symbolic version
    # 3. Try generic battery icon
    # 4. Use notification without icon as last resort
    notify-send -u "$urgency" -i "$icon" -a "Battery Monitor" -t 5000 "$title" "$message" 2>/dev/null || \
    notify-send -u "$urgency" -i "${icon%-symbolic}" -a "Battery Monitor" -t 5000 "$title" "$message" 2>/dev/null || \
    notify-send -u "$urgency" -i "battery" -a "Battery Monitor" -t 5000 "$title" "$message" 2>/dev/null || \
    notify-send -u "$urgency" -a "Battery Monitor" -t 5000 "$title" "$message"
}

# Check battery status and send appropriate notifications
case "$STATUS" in
    "Charging")
        # Only notify on state change to charging
        if [[ "$PREV_STATE" != "Charging"* ]]; then
            send_notification "normal" "battery" \
                "Battery Charging" \
                "Battery is now charging\nCurrent level: ${CAPACITY}%"
        fi
        
        # Notify when battery is full while charging
        if [[ $CAPACITY -ge $FULL_THRESHOLD ]] && [[ "$PREV_STATE" != "Charging-full" ]]; then
            send_notification "normal" "battery-full" \
                "Battery Full" \
                "Battery is fully charged (${CAPACITY}%)\nYou can unplug the charger"
            CURRENT_STATE="Charging-full"
        fi
        ;;
        
    "Discharging")
        # Notify when starting to discharge
        if [[ "$PREV_STATE" == "Charging"* ]] || [[ "$PREV_STATE" == "Full"* ]]; then
            send_notification "low" "battery" \
                "On Battery Power" \
                "Disconnected from AC power\nBattery level: ${CAPACITY}%"
        fi
        
        # Low battery warning
        if [[ $CAPACITY -le $LOW_THRESHOLD ]] && [[ $CAPACITY -gt $CRITICAL_THRESHOLD ]]; then
            if [[ "$PREV_STATE" != "Discharging-low" ]]; then
                send_notification "normal" "battery" \
                    "Low Battery" \
                    "Battery level is low: ${CAPACITY}%\nPlease connect to power soon"
                CURRENT_STATE="Discharging-low"
            fi
        fi
        
        # Critical battery warning
        if [[ $CAPACITY -le $CRITICAL_THRESHOLD ]]; then
            if [[ "$PREV_STATE" != "Discharging-critical" ]]; then
                send_notification "critical" "battery" \
                    "Critical Battery Level!" \
                    "Battery critically low: ${CAPACITY}%\nConnect to power immediately!"
                CURRENT_STATE="Discharging-critical"
            fi
        fi
        ;;
        
    "Full")
        # Notify when battery reaches full
        if [[ "$PREV_STATE" != "Full" ]]; then
            send_notification "normal" "battery-full" \
                "Battery Full" \
                "Battery is fully charged (${CAPACITY}%)"
        fi
        ;;
        
    "Not charging")
        # Battery plugged in but not charging (usually at 100%)
        if [[ "$PREV_STATE" != "Not charging" ]] && [[ $CAPACITY -ge 95 ]]; then
            send_notification "low" "battery-full" \
                "Battery Full" \
                "Battery is full and not charging (${CAPACITY}%)"
        fi
        ;;
esac

# Save current state
echo "$CURRENT_STATE" > "$STATE_FILE"
