#!/bin/bash

# Custom Rofi Run Menu - Only shows commands you define
# Add your custom commands here in the format: "Display Name|command"

# Define your custom commands
commands=(
    " ifconfig|kitty --hold -e ifconfig"
    # System commands that show output and wait
    " Disk Usage|kitty --hold -e df -h"
    " Memory Info|kitty --hold -e free -h"
    " CPU Info|kitty --hold -e lscpu"

    # Launch GUI apps
    " Firefox|firefox"
    " Discord|discord"
    " Spotify|spotify"

    # Run scripts
    " My Script|/path/to/your/script.sh"

    # Terminal programs (interactive)
    " Text Editor|kitty -e nvim"
    " Package Manager|kitty -e yay"
    " Pacsea|kitty -e pacsea"

    # Commands with pipes/complex syntax
    " Search Files|kitty --hold -e sh -c 'find ~ -type f | head -20'"

    " Network Manager|kitty -e impala"
    " Bluetooth|kitty -e bluetuith"
    " System Monitor|kitty -e btop"
    " File Explorer|kitty -e yazi"
    " Clipboard History|cliphist list | rofi -dmenu | cliphist decode | wl-copy"
    " Wallpaper|~/.config/scripts/switch-wallpaper.sh"
    " Lock Screen|hyprlock"
    " Logout|hyprctl dispatch exit"
    " Reboot|systemctl reboot"
    " Shutdown|systemctl poweroff"
)

# If no argument is passed, show the list
if [ -z "$1" ]; then
    for cmd in "${commands[@]}"; do
        # Extract just the display name (before |)
        echo "${cmd%%|*}"
    done
    exit 0
fi

# If an argument is passed, execute the matching command
selected="$1"
for cmd in "${commands[@]}"; do
    display="${cmd%%|*}"
    command="${cmd##*|}"
    if [ "$display" = "$selected" ]; then
        # Execute the command (the coproc will make rofi exit immediately)
        coproc ( eval "$command" > /dev/null 2>&1 & )
        exit 0
    fi
done
