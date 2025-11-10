#!/bin/bash

# Rofi Config File Menu with Submenus
# Opens configuration files in your editor

EDITOR="code"

# Check if we're in a submenu (second argument from rofi)
ROFI_INFO="$ROFI_INFO"

if [ -z "$1" ]; then
    # Show main menu
    echo "Hyprland"
    echo "Waybar"
    echo "Rofi"
    echo "Kitty"
    echo "Swaync"
    echo "Scripts"
    echo "GTK"
    echo "Other"
    exit 0
fi

# Check if selection contains a file path (has |)
if [[ "$1" == *"|"* ]]; then
    # Extract path from selection (after |)
    filepath="${1##*|}"
    # Expand ~ to home directory
    filepath="${filepath/#\~/$HOME}"
    
    # Open in editor (detached so rofi closes)
    coproc ( $EDITOR "$filepath" > /dev/null 2>&1 & )
    exit 0
fi

# Show submenu based on category selection
case "$1" in
    "Hyprland")
        echo "← Back"
        echo "Main Config|~/.config/hypr/hyprland.conf"
        echo "Keybinds|~/.config/hypr/binds.conf"
        echo "Windows|~/.config/hypr/windows.conf"
        echo "Startup|~/.config/hypr/startup.conf"
        echo "Monitors|~/.config/hypr/monitors.conf"
        echo "Input|~/.config/hypr/input.conf"
        echo "Theme|~/.config/hypr/theme.conf"
        echo "Colors|~/.config/hypr/colors.conf"
        echo "Hyprlock|~/.config/hypr/hyprlock.conf"
        echo "Hypridle|~/.config/hypr/hypridle.conf"
        ;;
    "Waybar")
        echo "← Back"
        echo "Config|~/.config/waybar/config"
        echo "Style|~/.config/waybar/style.css"
        echo "Colors|~/.config/waybar/colors.css"
        ;;
    "Rofi")
        echo "← Back"
        echo "Main Config|~/.config/rofi/config.rasi"
        echo "Colors|~/.config/rofi/colors.rasi"
        echo "Clipboard Theme|~/.config/rofi/cliphist.rasi"
        echo "Custom Run Script|~/.config/rofi/custom-run.sh"
        echo "Config Menu Script|~/.config/rofi/config-menu.sh"
        ;;
    "Kitty")
        echo "← Back"
        echo "Main Config|~/.config/kitty/kitty.conf"
        echo "Colors|~/.config/kitty/colors.conf"
        ;;
    "Swaync")
        echo "← Back"
        echo "Config|~/.config/swaync/config.json"
        echo "Style|~/.config/swaync/style.css"
        ;;
    "Scripts")
        echo "← Back"
        echo "Wallpaper Switcher|~/.config/scripts/switch-wallpaper.sh"
        echo "Battery Notify|~/.config/scripts/battery-notify.sh"
        ;;
    "GTK")
        echo "← Back"
        echo "GTK-3.0 CSS|~/.config/gtk-3.0/gtk.css"
        echo "GTK-3.0 Settings|~/.config/gtk-3.0/settings.ini"
        echo "GTK-4.0 CSS|~/.config/gtk-4.0/gtk.css"
        echo "GTK-4.0 Settings|~/.config/gtk-4.0/settings.ini"
        ;;
    "Other")
        echo "← Back"
        echo "Yazi|~/.config/yazi/yazi.toml"
        echo "Matugen|~/.config/matugen/config.toml"
        echo "Zsh|~/.zshrc"
        echo "Btop|~/.config/btop/btop.conf"
        ;;
    "← Back")
        # Return to main menu
        exec "$0"
        ;;
esac
