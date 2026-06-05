#!/bin/bash

WALLDIR="$HOME/Pictures/Wallpapers"
HYPRLOCK_CONF="$HOME/.config/hypr/hyprlock.conf"

# Fast image selection
IMG=$(find "$WALLDIR" -type f \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" -o -iname "*.webp" \) | shuf -n1)
[[ -z "$IMG" ]] && exit 1

# Keep hyprlock's background image in sync with the selected wallpaper
if [[ -f "$HYPRLOCK_CONF" ]]; then
    tmpfile=$(mktemp)
    awk -v img="$IMG" '
        BEGIN { updated = 0 }
        {
            if ($0 ~ /^[[:space:]]*path[[:space:]]*=/) {
                print "    path = " img
                updated = 1
                next
            }
            print
        }
        END {
            if (!updated) {
                exit 1
            }
        }
    ' "$HYPRLOCK_CONF" > "$tmpfile" && mv "$tmpfile" "$HYPRLOCK_CONF" || rm -f "$tmpfile"
fi

# Set wallpaper and generate theme in parallel
{
    awww img "$IMG" --transition-type wipe --transition-duration 1.5 &
    
    # Generate theme with matugen using config file
    matugen image "$IMG" --source-color-index 0 --config ~/.config/matugen/config.toml &
    
    wait
}

# Wait a moment for Matugen to finish and post-hooks to execute
sleep 0.5

# Reload additional services and fallback reloads (in case post-hooks fail)
hyprctl dispatch reload 2>/dev/null &
{
    pkill -SIGUSR2 waybar 2>/dev/null &
    pgrep swaync >/dev/null && swaync-client -R 2>/dev/null &
    pkill -SIGUSR1 kitty 2>/dev/null &

    hyprctl reload 2>/dev/null &
    
    wait
} 2>/dev/null

# Enhanced notification with theme info
notify-send -i $IMG "  Wallpaper" "  Theme Updated" -a " Wallpaper" -t 3000 &
