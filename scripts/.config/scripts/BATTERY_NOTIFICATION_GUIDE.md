# Battery Notification Setup Guide

A complete guide to setting up instant, event-driven battery notifications on Linux with ACPI.

## 📋 Table of Contents

1. [Overview](#overview)
2. [Prerequisites](#prerequisites)
3. [Installation Steps](#installation-steps)
4. [Configuration](#configuration)
5. [Testing](#testing)
6. [Troubleshooting](#troubleshooting)
7. [Customization](#customization)

---

## Overview

This guide sets up a battery notification system that:
- **Responds instantly** to power events (plug/unplug) using ACPI
- **Monitors battery levels** with periodic checks
- **Sends desktop notifications** for charging, discharging, low, critical, and full battery states
- **Prevents notification spam** by tracking state changes

### How It Works

```
ACPI Event (plug/unplug) → acpid → acpi_listen → battery-notify.sh → notify-send → Notification
      OR
Timer (every 5 min) → systemd timer → battery-notify.sh → notify-send → Notification
```

---

## Prerequisites

### Required Packages

```bash
# On Arch Linux
sudo pacman -S acpid libnotify

# On Debian/Ubuntu
sudo apt install acpid libnotify-bin

# On Fedora
sudo dnf install acpid libnotify
```

### Required Components

- **acpid**: Daemon that listens to ACPI events from hardware
- **libnotify**: Provides `notify-send` command for desktop notifications
- **systemd**: For running services and timers (standard on most Linux systems)
- **Notification daemon**: One of these must be running:
  - `swaync` (Sway Notification Center - for Wayland)
  - `dunst` (minimal notification daemon)
  - `mako` (Wayland notification daemon)
  - Desktop environment's built-in daemon (GNOME, KDE, etc.)

### Check Your Battery Path

```bash
# Find your battery device
ls /sys/class/power_supply/

# Common outputs:
# - BAT0, BAT1 (for batteries)
# - ADP0, ADP1, AC, ACAD (for AC adapter)
```

**Note:** If your battery is not `BAT0`, you'll need to adjust the scripts accordingly.

---

## Installation Steps

### Step 1: Install ACPI Daemon

The ACPI daemon (`acpid`) listens to hardware events from your motherboard's ACPI firmware.

```bash
# Install acpid
sudo pacman -S acpid

# Enable and start the service
sudo systemctl enable --now acpid

# Verify it's running
sudo systemctl status acpid
```

**Why this step?**  
Without `acpid`, your system won't be able to listen to power events like plugging/unplugging the AC adapter. This is what makes notifications instant instead of delayed.

---

### Step 2: Create the Battery Notification Script

Create the main script that checks battery status and sends notifications.

```bash
# Create scripts directory if it doesn't exist
mkdir -p ~/.config/scripts

# Create the script
nano ~/.config/scripts/battery-notify.sh
```

**Paste this content:**

```bash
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
```

**Make it executable:**

```bash
chmod +x ~/.config/scripts/battery-notify.sh
```

**What this script does:**
- **Lines 6-9**: Configuration variables you can customize (battery thresholds)
- **Line 12**: State file location to prevent duplicate notifications
- **Lines 15-16**: Export display/dbus variables so notifications work when triggered by system services
- **Lines 19-23**: Verify battery exists at the expected path
- **Lines 26-27**: Read current battery capacity and charging status from kernel
- **Lines 30-31**: Read previous state from file
- **Lines 37-42**: Function to send notifications with different urgency levels
- **Lines 45-96**: Logic for each battery state with duplicate prevention
- **Line 99**: Save current state for next run

---

### Step 3: Create the ACPI Event Listener

This script listens to ACPI events in real-time for instant notifications.

```bash
nano ~/.config/scripts/acpi-battery-listener.sh
```

**Paste this content:**

```bash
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
```

**Make it executable:**

```bash
chmod +x ~/.config/scripts/acpi-battery-listener.sh
```

**What this script does:**
- **Lines 5-6**: Set up environment for notifications to work
- **Line 9**: `acpi_listen` blocks and waits for ACPI events
- **Lines 10-16**: When an event matches AC adapter or battery, run the notification script
- **Line 13**: Small delay to ensure kernel updates battery status before we read it
- **Line 14**: Run notification script in background (&) so we can continue listening

---

### Step 4: Create Systemd Services

Systemd will manage running these scripts automatically.

#### 4a. Create the Battery Notification Service

This service runs the notification script once when triggered.

```bash
mkdir -p ~/.config/systemd/user
nano ~/.config/systemd/user/battery-notify.service
```

**Paste this content:**

```ini
[Unit]
Description=Battery notification service

[Service]
Type=oneshot
ExecStart=%h/.config/scripts/battery-notify.sh
```

**What each line means:**
- `[Unit]`: Metadata section
- `Description`: Human-readable description
- `[Service]`: Service behavior section
- `Type=oneshot`: Run once and exit (not a long-running daemon)
- `ExecStart=%h/...`: Command to run (%h expands to home directory)

---

#### 4b. Create the ACPI Listener Service

This service keeps the ACPI listener running continuously.

```bash
nano ~/.config/systemd/user/acpi-battery-listener.service
```

**Paste this content:**

```ini
[Unit]
Description=ACPI battery event listener
After=graphical-session.target

[Service]
Type=simple
ExecStart=%h/.config/scripts/acpi-battery-listener.sh
Restart=always
RestartSec=3

[Install]
WantedBy=default.target
```

**What each line means:**
- `After=graphical-session.target`: Wait for GUI to be ready before starting
- `Type=simple`: Long-running service
- `Restart=always`: Automatically restart if it crashes
- `RestartSec=3`: Wait 3 seconds before restarting
- `WantedBy=default.target`: Start when user session starts

---

#### 4c. Create the Periodic Check Timer

This timer checks battery level every 5 minutes for low/critical warnings.

```bash
nano ~/.config/systemd/user/battery-notify.timer
```

**Paste this content:**

```ini
[Unit]
Description=Battery level check timer (for low/critical warnings)
Requires=battery-notify.service

[Timer]
OnBootSec=2min
OnUnitActiveSec=5min
AccuracySec=1min

[Install]
WantedBy=timers.target
```

**What each line means:**
- `Requires=battery-notify.service`: This timer triggers that service
- `OnBootSec=2min`: First run 2 minutes after boot
- `OnUnitActiveSec=5min`: Run every 5 minutes after that
- `AccuracySec=1min`: Allow up to 1 minute timing variance (saves power)
- `WantedBy=timers.target`: Start when timers are activated

---

### Step 5: Enable and Start Services

Reload systemd and enable the services.

```bash
# Reload systemd user daemon
systemctl --user daemon-reload

# Enable and start the ACPI listener (instant notifications)
systemctl --user enable --now acpi-battery-listener.service

# Enable and start the timer (periodic checks)
systemctl --user enable --now battery-notify.timer
```

**What this does:**
- `daemon-reload`: Tell systemd about new service files
- `enable`: Make services start automatically on boot
- `--now`: Also start them immediately
- `--user`: Run as user services (not system-wide)

---

## Testing

### Test the Script Manually

```bash
# Run the notification script directly
~/.config/scripts/battery-notify.sh
```

You should see a notification about your current battery state.

### Check Service Status

```bash
# Check ACPI listener is running
systemctl --user status acpi-battery-listener.service

# Check timer is active
systemctl --user status battery-notify.timer

# View logs
journalctl --user -u acpi-battery-listener.service -f
```

### Test Real Events

1. **Plug in your charger** → Should get instant "Battery Charging" notification
2. **Unplug charger** → Should get instant "On Battery Power" notification
3. **Let battery charge to 95%+** → Should get "Battery Full" notification
4. **Let battery drop to 20%** → Should get "Low Battery" warning
5. **Let battery drop to 10%** → Should get "Critical Battery" alert

---

## Troubleshooting

### No Notifications Appear

**Check notification daemon is running:**
```bash
# For swaync
pgrep -a swaync

# For dunst
pgrep -a dunst

# For mako
pgrep -a mako
```

**Test notify-send directly:**
```bash
notify-send "Test" "This is a test notification"
```

If this doesn't work, your notification daemon isn't running or configured properly.

---

### Wrong Battery Path

**Find your battery:**
```bash
ls /sys/class/power_supply/
```

**Update the script:**
Edit `~/.config/scripts/battery-notify.sh` and change:
```bash
BATTERY_PATH="/sys/class/power_supply/BAT1"  # or whatever yours is
```

---

### ACPI Events Not Working

**Check acpid is running:**
```bash
sudo systemctl status acpid
```

**Test ACPI events manually:**
```bash
# Run for 30 seconds and try unplugging/plugging charger
timeout 30 acpi_listen
```

You should see events like:
```
ac_adapter ACPI0003:00 00000080 00000000
battery BAT0 00000080 00000001
```

If you see nothing, your hardware might not support ACPI or it's disabled in BIOS.

---

### Service Won't Start

**Check for errors:**
```bash
systemctl --user status acpi-battery-listener.service
journalctl --user -u acpi-battery-listener.service -n 50
```

**Common issues:**
- Script not executable: `chmod +x ~/.config/scripts/*.sh`
- Script path wrong: Check `ExecStart` in service files
- Missing dependencies: Install `acpid` and `libnotify`

---

### Notifications Too Frequent

The script has built-in duplicate prevention, but if you still get spam:

**Increase timer interval:**
Edit `~/.config/systemd/user/battery-notify.timer`:
```ini
OnUnitActiveSec=10min  # Change from 5min to 10min
```

**Reload and restart:**
```bash
systemctl --user daemon-reload
systemctl --user restart battery-notify.timer
```

---

## Configuration

### Customize Battery Thresholds

Edit `~/.config/scripts/battery-notify.sh`:

```bash
# Default values
LOW_THRESHOLD=20       # Warning at 20%
CRITICAL_THRESHOLD=10  # Critical at 10%
FULL_THRESHOLD=95      # Full at 95%

# Example: More conservative
LOW_THRESHOLD=30       # Warning at 30%
CRITICAL_THRESHOLD=15  # Critical at 15%
FULL_THRESHOLD=90      # Full at 90%
```

After editing, reload:
```bash
systemctl --user restart acpi-battery-listener.service
```

---

### Change Notification Icons

The script uses these icon names with fallback support:
- `battery` - Generic battery icon (most compatible)
- `battery-full` - Full battery icon

**Icon fallback strategy:**
The script tries icons in this order:
1. Specific icon name (e.g., `battery-charging-symbolic`)
2. Non-symbolic version (e.g., `battery-charging`)
3. Generic `battery` icon
4. No icon (notification still shows)

This ensures notifications always work, even if your icon theme doesn't have all battery icons.

**To change icons**, edit the `send_notification` calls in the script:
```bash
send_notification "normal" "your-icon-name" "Title" "Message"
```

**Find available icons:**
```bash
# Test if an icon works
notify-send -i "battery-charging" "Test" "Does this show an icon?"

# List battery icons in your theme
find /usr/share/icons -name "*battery*.png" -o -name "*battery*.svg" | head -20
```

**Note:** Icon availability depends on your icon theme. The generic `battery` icon works on most systems.

---

### Change Notification Duration

Edit the `send_notification` function:
```bash
notify-send -u "$urgency" -i "$icon" -t 10000 "$title" "$message"  # 10 seconds
```

- `-t 5000` = 5 seconds (default)
- `-t 0` = Never auto-dismiss
- `-t 10000` = 10 seconds

---

### Add Sound Alerts

Install a sound player and modify `send_notification`:

```bash
send_notification() {
    local urgency="$1"
    local icon="$2"
    local title="$3"
    local message="$4"
    
    notify-send -u "$urgency" -i "$icon" -t 5000 "$title" "$message"
    
    # Add sound for critical alerts
    if [[ "$urgency" == "critical" ]]; then
        paplay /usr/share/sounds/freedesktop/stereo/alarm-clock-elapsed.oga &
    fi
}
```

---

### Disable Specific Notifications

Comment out sections you don't want in `battery-notify.sh`:

```bash
# Disable "battery full" notification
# if [[ $CAPACITY -ge $FULL_THRESHOLD ]] && [[ "$PREV_STATE" != "Charging-full" ]]; then
#     send_notification "normal" "battery-full-charged" \
#         "Battery Full" \
#         "Battery is fully charged (${CAPACITY}%)\nYou can unplug the charger"
#     CURRENT_STATE="Charging-full"
# fi
```

---

## Advanced: Multiple Batteries

If you have multiple batteries (common on some laptops):

```bash
# Check both batteries
for BATTERY in BAT0 BAT1; do
    BATTERY_PATH="/sys/class/power_supply/$BATTERY"
    if [[ -d "$BATTERY_PATH" ]]; then
        # ... rest of script logic ...
    fi
done
```

Or create separate scripts/services for each battery.

---

## Uninstallation

To remove the battery notification system:

```bash
# Stop and disable services
systemctl --user stop acpi-battery-listener.service battery-notify.timer
systemctl --user disable acpi-battery-listener.service battery-notify.timer

# Remove service files
rm ~/.config/systemd/user/battery-notify.service
rm ~/.config/systemd/user/battery-notify.timer
rm ~/.config/systemd/user/acpi-battery-listener.service

# Remove scripts
rm ~/.config/scripts/battery-notify.sh
rm ~/.config/scripts/acpi-battery-listener.sh

# Reload systemd
systemctl --user daemon-reload

# Optional: Remove acpid if not needed for other purposes
sudo systemctl stop acpid
sudo systemctl disable acpid
sudo pacman -R acpid  # or your package manager
```

---

## Summary of Components

| Component | Purpose | Trigger |
|-----------|---------|---------|
| `acpid` | System daemon listening to hardware ACPI events | Always running (system service) |
| `acpi-battery-listener.sh` | Listens to acpid events and triggers notifications | ACPI event (instant) |
| `battery-notify.sh` | Main script that checks battery and sends notifications | Called by listener or timer |
| `acpi-battery-listener.service` | Keeps listener script running | Starts with user session |
| `battery-notify.timer` | Periodic check for battery levels | Every 5 minutes |
| `battery-notify.service` | Runs notification script once | Triggered by timer or listener |

---

## Why This Architecture?

**Two-pronged approach:**

1. **ACPI Listener** (instant, event-driven)
   - Responds to plug/unplug immediately
   - No CPU usage when idle
   - Perfect for state changes (charging ↔ discharging)

2. **Timer** (periodic, poll-based)
   - Necessary for capacity-based warnings
   - ACPI doesn't always fire events for gradual capacity changes
   - Low overhead (runs every 5 minutes)

This combination gives you:
- ✅ Instant notifications for state changes
- ✅ Regular low/critical battery warnings
- ✅ Minimal CPU/power usage
- ✅ No missed events

---

## Further Reading

- [ACPI Specification](https://uefi.org/specifications)
- [systemd Service Documentation](https://www.freedesktop.org/software/systemd/man/systemd.service.html)
- [Desktop Notifications Specification](https://specifications.freedesktop.org/notification-spec/latest/)
- [upower Documentation](https://upower.freedesktop.org/) - Alternative battery monitoring tool

---

**Made with ❤️ for Linux power users**

*Last updated: November 2025*
