#!/usr/bin/env bash
# Clipboard history menu with pin/unpin and clear-all support

CLEAR_LABEL="󰃢  Clear all clipboard history"
# PIN_FILE stores sha256 hashes of pinned content (one per line)
PIN_FILE="${XDG_DATA_HOME:-$HOME/.local/share}/cliphist-pins"
# PINNED_CONTENT_DIR stores the actual raw bytes of each pinned entry
PINNED_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/cliphist-pinned"
mkdir -p "$(dirname "$PIN_FILE")" "$PINNED_DIR"
touch "$PIN_FILE"

# Hash the decoded content of a cliphist entry by its raw line
entry_hash() {
    echo "$1" | cliphist decode | sha256sum | cut -d' ' -f1
}

show_menu() {
    mapfile -t pinned_hashes < "$PIN_FILE"

    declare -a display_lines=()
    declare -a raw_lines=()
    declare -a entry_hashes=()

    # Pre-compute hash → raw entry map from current cliphist list
    while IFS= read -r entry; do
        h=$(entry_hash "$entry")
        entry_hashes+=("$h")
        raw_lines+=("$entry")
    done < <(cliphist list)

    # Separate into pinned (top) and unpinned (bottom)
    declare -a pinned_display=()
    declare -a pinned_raw=()
    declare -a pinned_hashes_found=()
    declare -a unpinned_display=()
    declare -a unpinned_raw=()
    declare -a unpinned_hashes=()

    for i in "${!raw_lines[@]}"; do
        entry="${raw_lines[$i]}"
        h="${entry_hashes[$i]}"
        content=$(echo "$entry" | cut -f2-)
        is_pinned=false
        for ph in "${pinned_hashes[@]}"; do
            if [[ "$ph" == "$h" ]]; then
                is_pinned=true
                break
            fi
        done
        if $is_pinned; then
            pinned_display+=("󰐃  $content")
            pinned_raw+=("$entry")
            pinned_hashes_found+=("$h")
        else
            unpinned_display+=("$content")
            unpinned_raw+=("$entry")
            unpinned_hashes+=("$h")
        fi
    done

    # Merge for rofi display
    declare -a all_display=("${pinned_display[@]}" "${unpinned_display[@]}")
    declare -a all_raw=("${pinned_raw[@]}" "${unpinned_raw[@]}")
    declare -a all_hashes=("${pinned_hashes_found[@]}" "${unpinned_hashes[@]}")
    declare -a all_pinned_flags=()
    for _ in "${pinned_display[@]}"; do all_pinned_flags+=(true); done
    for _ in "${unpinned_display[@]}"; do all_pinned_flags+=(false); done

    menu_input="$CLEAR_LABEL"$'\n'
    for line in "${all_display[@]}"; do
        menu_input+="$line"$'\n'
    done

    selected=$(echo -n "$menu_input" \
        | rofi -dmenu \
               -p "Clipboard" \
               -kb-custom-1 "alt+p" \
               -theme ~/.config/rofi/cliphist.rasi
    )
    rofi_exit=$?

    [[ -z "$selected" ]] && return 1

    # Find index of selected item
    sel_idx=-1
    for i in "${!all_display[@]}"; do
        if [[ "${all_display[$i]}" == "$selected" ]]; then
            sel_idx=$i
            break
        fi
    done

    # Alt+P — toggle pin by content hash
    if [[ $rofi_exit -eq 10 ]]; then
        [[ $sel_idx -lt 0 ]] && return 0  # clear label selected, ignore
        h="${all_hashes[$sel_idx]}"
        raw="${all_raw[$sel_idx]}"

        if grep -qx "$h" "$PIN_FILE" 2>/dev/null; then
            # Unpin: remove hash and saved content file
            grep -vx "$h" "$PIN_FILE" > "${PIN_FILE}.tmp" && mv "${PIN_FILE}.tmp" "$PIN_FILE"
            rm -f "$PINNED_DIR/$h"
            notify-send -i edit-pin "Clipboard" "Entry unpinned"
        else
            # Pin: save hash and a copy of the decoded content
            echo "$h" >> "$PIN_FILE"
            echo "$raw" | cliphist decode > "$PINNED_DIR/$h"
            notify-send -i edit-pin "Clipboard" "Entry pinned"
        fi
        return 0  # reopen menu
    fi

    # Clear all (re-inject pinned entries from saved content files)
    if [[ "$selected" == "$CLEAR_LABEL" ]]; then
        mapfile -t pinned_hashes < "$PIN_FILE"
        if [[ ${#pinned_hashes[@]} -gt 0 ]]; then
            cliphist wipe
            # Re-store from saved content files (not from cliphist — avoids ID race)
            for h in "${pinned_hashes[@]}"; do
                [[ -f "$PINNED_DIR/$h" ]] && cat "$PINNED_DIR/$h" | cliphist store
            done
        else
            cliphist wipe
        fi
        notify-send -i edit-clear "Clipboard" "History cleared (pinned entries kept)"
        return 1
    fi

    # Normal selection — decode and copy
    [[ $sel_idx -ge 0 ]] && echo "${all_raw[$sel_idx]}" | cliphist decode | wl-copy
    return 1
}

while show_menu; do :; done
