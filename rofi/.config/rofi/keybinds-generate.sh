#!/usr/bin/env bash
# Generates the keybinds cache from binds.conf
# Reads inline # comments at the end of each bind line as the description

BINDS_FILE="$HOME/.config/hypr/binds.conf"
CACHE_FILE="${XDG_CACHE_HOME:-$HOME/.cache}/rofi-keybinds.txt"

print_section() {
    local title=" $1 "
    local prefix="─────"
    local total=75
    local trailing=$(( total - ${#prefix} - ${#title} ))
    local suffix=$(printf '─%.0s' $(seq 1 $trailing))
    echo ""
    echo "${prefix}${title}${suffix}"
}

{
    while IFS= read -r line; do
        [[ -z "$line" ]] && continue
        [[ "$line" =~ ^\$mod ]] && continue

        # Section header comments (# ─── Title ───)
        if [[ "$line" =~ ^#[[:space:]]*─+ ]]; then
            section=$(echo "$line" | sed 's/#[[:space:]]*─\+[[:space:]]*//' | sed 's/[[:space:]]*─\+[[:space:]]*$//')
            # Skip gestures section — handled separately at the end
            [[ "$section" =~ [Gg]esture ]] && continue
            [[ -n "$section" ]] && print_section "$section"
            continue
        fi

        # Skip pure comment lines
        [[ "$line" =~ ^[[:space:]]*# ]] && continue

        # Only process bind lines
        [[ "$line" =~ ^bind[a-z]*[[:space:]]*= ]] || continue

        # Skip plain bindm (no description) and all mouse button binds
        [[ "$line" =~ ^bindm[[:space:]]*= ]] && continue
        [[ "$line" =~ mouse:[0-9] ]] && continue

        # Extract inline comment as description
        if [[ "$line" =~ \#[[:space:]]*(.+)$ ]]; then
            desc="${BASH_REMATCH[1]}"
        else
            # For bindd/bindeld/bindmd: use the built-in description field (3rd comma field)
            if [[ "$line" =~ ^bind(d|eld|md)[[:space:]]*= ]]; then
                parts=$(echo "$line" | sed 's/^bind[a-z]*[[:space:]]*=[[:space:]]*//')
                desc=$(echo "$parts" | cut -d',' -f3 | xargs)
            else
                # No comment and no built-in description — skip
                continue
            fi
        fi

        # Extract modifier + key (first two comma-separated fields after the = )
        parts=$(echo "$line" | sed 's/^bind[a-z]*[[:space:]]*=[[:space:]]*//')
        mods=$(echo "$parts" | cut -d',' -f1 | xargs)
        key=$(echo "$parts"  | cut -d',' -f2 | xargs)

        # Normalize media key names
        key=$(echo "$key" \
            | sed 's/XF86MonBrightnessUp/BrightnessUp/g' \
            | sed 's/XF86MonBrightnessDown/BrightnessDown/g' \
            | sed 's/XF86AudioRaiseVolume/VolumeUp/g' \
            | sed 's/XF86AudioLowerVolume/VolumeDown/g' \
            | sed 's/XF86AudioMute/VolumeMute/g' \
            | sed 's/XF86AudioMicMute/MicMute/g' \
            | sed 's/code:20/Minus/g' \
            | sed 's/code:21/Equal/g' \
            | sed 's/mouse_down/ScrollDown/g' \
            | sed 's/mouse_up/ScrollUp/g')

        # Normalize combo: replace all spaces between tokens with +, then clean up
        combo=$(echo "$mods $key" \
            | sed 's/\$mod/SUPER/g' \
            | xargs \
            | sed 's/ /+/g')

        printf "  %-32s  %s\n" "$combo" "$desc"

    done < "$BINDS_FILE"

    # ── Gestures ──
    print_section "Touchpad Gestures"
    while IFS= read -r line; do
        [[ "$line" =~ ^gesture[[:space:]]*= ]] || continue

        # Extract inline comment
        if [[ "$line" =~ \#[[:space:]]*(.+)$ ]]; then
            desc="${BASH_REMATCH[1]}"
        else
            continue
        fi

        # Extract gesture fields: fingers, direction, and optional mod
        parts=$(echo "$line" | sed 's/^gesture[[:space:]]*=[[:space:]]*//' | sed 's/[[:space:]]*#.*//')
        fingers=$(echo "$parts" | cut -d',' -f1 | xargs)
        direction=$(echo "$parts" | cut -d',' -f2 | xargs)

        # Check if a modifier is present (mod: field)
        if echo "$parts" | grep -q 'mod:'; then
            mod=$(echo "$parts" | sed 's/.*mod:[[:space:]]*//' | cut -d',' -f1 | xargs | sed 's/\$mod/SUPER/g')
            combo="${fingers}-finger ${direction} (hold ${mod})"
        else
            combo="${fingers}-finger ${direction}"
        fi

        printf "  %-32s  %s\n" "$combo" "$desc"

    done < "$BINDS_FILE"

} > "$CACHE_FILE"

