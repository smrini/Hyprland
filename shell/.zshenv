#!/usr/bin/env zsh
# User environment file sourced on all zsh invocations
# Keep only safe, non-interactive-producing exports here.

# Editor / pager / browser defaults
export EDITOR="kitty -e nvim"
export VISUAL="code"
export TERMINAL="code"
export PAGER=${PAGER:-less}
export BROWSER=${BROWSER:-zen}

# Less configuration
export LESS='-R -i -w -M -z-4'
export LESSHISTFILE=-

# XDG Base Directory Specification
export XDG_CONFIG_HOME=$HOME/.config
export XDG_DATA_HOME=$HOME/.local/share
export XDG_CACHE_HOME=$HOME/.cache
export XDG_STATE_HOME=$HOME/.local/state

# Hyprland / Wayland specific
export XDG_CURRENT_DESKTOP=Hyprland
export XDG_SESSION_DESKTOP=Hyprland
export XDG_SESSION_TYPE=wayland
export QT_QPA_PLATFORM=wayland
export QT_WAYLAND_DISABLE_WINDOWDECORATION=1
export MOZ_ENABLE_WAYLAND=1
export CLUTTER_BACKEND=wayland
export SDL_VIDEODRIVER=wayland

# Terminal emulator preferences (help Thunar/exo choose a terminal)
# Set these to your preferred terminal. Common values: kitty, alacritty, foot, wezterm, gnome-terminal
export TERMINAL=${TERMINAL:-kitty}
export TERMINAL_EMULATOR=${TERMINAL_EMULATOR:-kitty}

# Development tools
export MANPATH=/usr/local/man:${MANPATH}
export PKG_CONFIG_PATH=/usr/local/lib/pkgconfig:${PKG_CONFIG_PATH}

# End of dotfiles copy of .zshenv

# XDG base dirs — needed for app overrides in ~/.local/share/applications/
export XDG_DATA_DIRS="${XDG_DATA_HOME:-$HOME/.local/share}:/usr/local/share:/usr/share"

export PATH="$PATH:/home/smrini/.cargo/bin"
