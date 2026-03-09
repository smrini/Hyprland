#!/usr/bin/env zsh
# Dotfiles copy of .zprofile
# Exec Hyprland directly after autologin
if [[ -z $DISPLAY && -z $SSH_CONNECTION ]]; then
    start-hyprland > /dev/null 2>&1
fi
