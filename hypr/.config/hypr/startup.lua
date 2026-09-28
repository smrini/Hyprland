-- ~/.config/hypr/startup.lua
-- See https://wiki.hypr.land/Configuring/Basics/Autostart/

hl.on("hyprland.start", function()
    -- Initialize wallpaper daemon
    hl.exec_cmd("awww-daemon")
    hl.exec_cmd("hyprlock")

    -- Auto-start essential services
    hl.exec_cmd("dbus-update-activation-environment --systemd --all")
    hl.exec_cmd("systemctl --user import-environment WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
    hl.exec_cmd("/usr/lib/soteria-polkit/soteria")

    -- Start Waybar
    hl.exec_cmd("waybar")

    -- Pre-generate keybinds cache for instant rofi keybinds viewer
    hl.exec_cmd("bash ~/.config/rofi/keybinds-generate.sh")
    -- hl.exec_cmd("waybar --output eDP-1")
    -- hl.exec_cmd("waybar --output HDMI-A-1")

    -- Start notification daemon
    hl.exec_cmd("swaync")

    -- idling manager
    hl.exec_cmd("hypridle")

    -- Start clipboard history daemon
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")
    hl.exec_cmd("clipse -listen")

    -- Auto-mount removable media
    hl.exec_cmd("udiskie --automount --notify --tray")

    hl.exec_cmd("gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'")
end)
