#!/bin/bash

WALLDIR="$HOME/Pictures/wallpapers"

# Fast image selection
IMG=$(find "$WALLDIR" -type f \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" -o -iname "*.webp" \) | shuf -n1)
[[ -z "$IMG" ]] && exit 1

# Set wallpaper and generate theme in parallel
{
    swww img "$IMG" --transition-type wipe --transition-duration 1.5 &
    
    # Generate theme with matugen using config file
    matugen image "$IMG" --config ~/.config/matugen/config.toml 2>/dev/null &
    
    wait
}

# Wait a moment for Matugen to finish and post-hooks to execute
sleep 0.5

# Reload additional services and fallback reloads (in case post-hooks fail)
{
    hyprctl reload 2>/dev/null &
    pkill -SIGUSR2 waybar 2>/dev/null &
    pgrep swaync >/dev/null && swaync-client -R 2>/dev/null &
    pkill -SIGUSR1 kitty 2>/dev/null &
    pgrep rofi >/dev/null && pkill rofi 2>/dev/null &
    pgrep yazi >/dev/null && pkill -USR1 yazi 2>/dev/null &
    pgrep btop >/dev/null && pkill -USR1 btop 2>/dev/null &
    if command -v gsettings >/dev/null 2>&1; then
        gsettings set org.gnome.desktop.interface gtk-theme '' 2>/dev/null
        sleep 0.1
        gsettings set org.gnome.desktop.interface gtk-theme 'Adwaita-dark' 2>/dev/null &
    fi
    if [[ -n "$QT_QPA_PLATFORMTHEME" ]]; then
        export QT_QPA_PLATFORMTHEME="$QT_QPA_PLATFORMTHEME"
    fi
    
    wait
} 2>/dev/null

# Enhanced notification with theme info
notify-send -t 3000 -i "$IMG" "Theme Updated" "Wallpaper: $(basename "$IMG")\nTheme regenerated for all applications" &
