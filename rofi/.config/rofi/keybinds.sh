#!/usr/bin/env bash
# Rofi Keybinds Viewer - serves pre-generated cache for instant display

BINDS_FILE="$HOME/.config/hypr/binds.conf"
CACHE_FILE="${XDG_CACHE_HOME:-$HOME/.cache}/rofi-keybinds.txt"
GENERATE_SCRIPT="$HOME/.config/rofi/keybinds-generate.sh"

# If an option is selected (second pass), do nothing (read-only viewer)
if [ -n "$1" ]; then
    exit 0
fi

# Regenerate cache if missing or binds.conf is newer
if [[ ! -f "$CACHE_FILE" || "$BINDS_FILE" -nt "$CACHE_FILE" ]]; then
    bash "$GENERATE_SCRIPT"
fi

cat "$CACHE_FILE"
