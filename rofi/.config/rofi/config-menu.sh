#!/bin/bash
# ─────────────────────────────────────────────────────────────────────────────
# Rofi Dynamic Config Menu
# Scans a directory, supports manual entries, blacklisting, dir switching.
# ─────────────────────────────────────────────────────────────────────────────
EDITOR="kitty -e nvim"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OVERRIDES_FILE="$SCRIPT_DIR/config-menu.overrides"
DEFAULT_SCAN_DIR="$HOME/.config"

# ─── PARSE ARGUMENTS ─────────────────────────────────────────────────────────
SCAN_DIR="$DEFAULT_SCAN_DIR"
if [[ "$1" == "--dir" && -n "$2" ]]; then
    SCAN_DIR="$2"
    shift 2
fi

# ─── LOAD OVERRIDES ──────────────────────────────────────────────────────────
# [scan_dir]          — default scan directory
# [blacklist]         — "dirname" or "dirname/filename" (case-insensitive)
# [add:CategoryName]  — Label|~/path  extra entries (category matched case-insensitively)
declare -A BLACKLIST
declare -A EXTRA_ENTRIES   # keys stored lowercase
FILE_SCAN_DIR=""

if [[ -f "$OVERRIDES_FILE" ]]; then
    current_section=""
    while IFS= read -r line || [[ -n "$line" ]]; do
        line="${line%%#*}"                         # strip comments
        line="${line#"${line%%[!$' \t']*}"}"       # strip leading whitespace
        line="${line%"${line##*[!$' \t']}"}"       # strip trailing whitespace
        [[ -z "$line" ]] && continue

        if [[ "$line" =~ ^\[blacklist\]$ ]]; then
            current_section="blacklist"
        elif [[ "$line" =~ ^\[add:(.+)\]$ ]]; then
            current_section="add:${BASH_REMATCH[1],,}"   # store key lowercase
        elif [[ "$line" =~ ^\[scan_dir\]$ ]]; then
            current_section="scan_dir"
        elif [[ "$current_section" == "blacklist" ]]; then
            BLACKLIST["${line,,}"]=1               # store lowercase
        elif [[ "$current_section" == "scan_dir" ]]; then
            [[ "$SCAN_DIR" == "$DEFAULT_SCAN_DIR" ]] && FILE_SCAN_DIR="${line/#\~/$HOME}"
        elif [[ "$current_section" == add:* ]]; then
            cat_key="${current_section#add:}"      # already lowercase
            EXTRA_ENTRIES["$cat_key"]+=$'\n'"$line"
        fi
    done < "$OVERRIDES_FILE"
fi

[[ -n "$FILE_SCAN_DIR" ]] && SCAN_DIR="$FILE_SCAN_DIR"
SCAN_DIR="${SCAN_DIR/#\~/$HOME}"

# ─── HELPERS ─────────────────────────────────────────────────────────────────

is_blacklisted() { [[ -n "${BLACKLIST[${1,,}]+x}" ]]; }

strip_spaces() {
    local v="$1"
    v="${v#"${v%%[! ]*}"}"    # leading
    v="${v%"${v##*[! ]}"}"    # trailing
    echo "$v"
}

pretty_name() { local n="$1"; echo "${n^}"; }

open_file() {
    local filepath="${1/#\~/$HOME}"
    coproc ( $EDITOR "$filepath" > /dev/null 2>&1 )
}

# ─── MAIN MENU ───────────────────────────────────────────────────────────────

show_main_menu() {
    local shown_cats=()

    # 1. Auto-scanned top-level dirs
    while IFS= read -r -d '' entry; do
        name="$(basename "$entry")"
        is_blacklisted "$name" && continue
        echo "$(pretty_name "$name")"
        shown_cats+=("${name,,}")
    done < <(find -L "$SCAN_DIR" -mindepth 1 -maxdepth 1 -type d -print0 2>/dev/null | sort -z)

    # 2. Extra-only categories (not a real dir)
    for cat_key in "${!EXTRA_ENTRIES[@]}"; do
        local already=0
        for s in "${shown_cats[@]}"; do [[ "$s" == "$cat_key" ]] && already=1 && break; done
        (( already )) && continue
        is_blacklisted "$cat_key" && continue
        echo "$(pretty_name "$cat_key")"
    done | sort

    # 3. Root-level files in SCAN_DIR
    while IFS= read -r -d '' entry; do
        name="$(basename "$entry")"
        is_blacklisted "$name" && continue
        echo "  $name|$entry"
    done < <(find -L "$SCAN_DIR" -mindepth 1 -maxdepth 1 -type f -print0 2>/dev/null | sort -z)

    echo "───────────────────────────────────────────"
    echo "󰷎  Change directory"
}

# ─── SUBMENU ─────────────────────────────────────────────────────────────────

show_submenu() {
    local raw_cat="$1"          # the actual dirname (lowercase, as on disk)
    local cat_dir="$SCAN_DIR/$raw_cat"

    echo "← Back"

    # Auto-scan dir
    if [[ -d "$cat_dir" ]]; then
        while IFS= read -r -d '' entry; do
            name="$(basename "$entry")"
            is_blacklisted "$raw_cat/$name" && continue
            if [[ -d "$entry" ]]; then
                echo "  $name/|$entry"
            else
                echo "  $name|$entry"
            fi
        done < <(find -L "$cat_dir" -mindepth 1 -maxdepth 1 \( -type f -o -type d \) -print0 2>/dev/null | sort -z)
    fi

    # Manual extras
    local cat_key="${raw_cat,,}"
    if [[ -n "${EXTRA_ENTRIES[$cat_key]+x}" ]]; then
        while IFS= read -r extra_line; do
            [[ -z "$extra_line" ]] && continue
            label="${extra_line%%|*}"
            is_blacklisted "$raw_cat/$label" && continue
            echo "  $extra_line"
        done <<< "${EXTRA_ENTRIES[$cat_key]}"
    fi
}

# ─── DIR PICKER ──────────────────────────────────────────────────────────────

show_dir_picker() {
    echo "← Back"
    echo "  ✏  Enter path manually"
    echo "─────────────────────"
    echo "  $HOME/.config"
    echo "  $HOME"
    echo "  /etc"
    while IFS= read -r -d '' d; do
        name="$(basename "$d")"
        [[ "$name" == .* ]] && continue
        echo "  $d"
    done < <(find -L "$HOME" -mindepth 1 -maxdepth 1 -type d -print0 2>/dev/null | sort -z)
}

# ─── ROUTING ─────────────────────────────────────────────────────────────────

# File/dir open — contains "|"
if [[ "$1" == *"|"* ]]; then
    open_file "${1##*|}"
    exit 0
fi

# Change directory entry
if [[ "$1" == "󰷎  Change directory" ]]; then
    show_dir_picker
    exit 0
fi

# Dir picker responses
if [[ "$ROFI_INFO" == "dirpicker" ]]; then
    chosen="$(strip_spaces "$1")"
    case "$chosen" in
        "← Back")       exec "$0" --dir "$SCAN_DIR" ;;
        "✏  Enter path manually")
            new_dir=$(rofi -dmenu -p "Scan directory:" -theme-str 'window {width:600px;}')
            [[ -n "$new_dir" ]] && exec "$0" --dir "$new_dir"
            exec "$0" --dir "$SCAN_DIR"
            ;;
        *)
            [[ -d "$chosen" ]] && exec "$0" --dir "$chosen"
            exec "$0" --dir "$SCAN_DIR"
            ;;
    esac
fi

# Back
if [[ "$1" == "← Back" ]]; then
    exec "$0" --dir "$SCAN_DIR"
    exit 0
fi

# Separator / empty
if [[ -z "$1" || "$1" == "───────────────────────────────────────────" ]]; then
    show_main_menu
    exit 0
fi

# Strip ALL leading/trailing spaces from selection
sel="$(strip_spaces "$1")"

# Change directory (after stripping)
if [[ "$sel" == "󰷎  Change directory" ]]; then
    show_dir_picker; exit 0
fi

# Strip trailing slash (shown on dirs)
sel="${sel%/}"

# Resolve to actual dirname on disk (case-insensitive)
# sel might be "Hypr" (pretty), we need to find "hypr" in SCAN_DIR
raw_cat=""

# Exact match first
if [[ -d "$SCAN_DIR/$sel" ]]; then
    raw_cat="$sel"
else
    # Case-insensitive scan
    sel_lower="${sel,,}"
    if [[ -d "$SCAN_DIR/$sel_lower" ]]; then
        raw_cat="$sel_lower"
    else
        # Walk actual dirs for case-insensitive match
        while IFS= read -r -d '' d; do
            dname="$(basename "$d")"
            if [[ "${dname,,}" == "$sel_lower" ]]; then
                raw_cat="$dname"
                break
            fi
        done < <(find -L "$SCAN_DIR" -mindepth 1 -maxdepth 1 -type d -print0 2>/dev/null)
    fi
fi

# Also check extra-only categories
if [[ -z "$raw_cat" ]] && [[ -n "${EXTRA_ENTRIES[${sel,,}]+x}" ]]; then
    raw_cat="${sel,,}"
fi

if [[ -n "$raw_cat" ]]; then
    show_submenu "$raw_cat"
    exit 0
fi

# Fallback
show_main_menu