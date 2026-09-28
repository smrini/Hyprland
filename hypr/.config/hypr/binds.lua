-- ~/.config/hypr/binds.lua
-- See https://wiki.hypr.land/Configuring/Basics/Binds/
-- and https://wiki.hypr.land/Configuring/Basics/Dispatchers/

local mainMod = "SUPER"

-- ─── Hyprland ──────────────────────────────────────────────────────────
hl.bind(mainMod .. " + SHIFT + R", hl.dsp.exec_cmd("hyprctl reload"), { description = "Reload Hyprland config" })

-- Window management
hl.bind(mainMod .. " + Q", hl.dsp.window.close(), { description = "Close active window" })
-- hl.bind(mainMod .. " + O", hl.dsp.exit(), { description = "Exit Hyprland" })
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen({ action = "toggle" }), { description = "Toggle fullscreen" })
hl.bind(mainMod .. " + SHIFT + F", hl.dsp.window.float({ action = "toggle" }), { description = "Toggle floating" })
hl.bind(mainMod .. " + P", hl.dsp.window.pseudo(), { description = "Toggle pseudo-tile" })

-- Focus movement
hl.bind(mainMod .. " + H", hl.dsp.focus({ direction = "left" }),  { description = "Move focus to the left window" })
hl.bind(mainMod .. " + J", hl.dsp.focus({ direction = "down" }),  { description = "Move focus to the bottom window" })
hl.bind(mainMod .. " + K", hl.dsp.focus({ direction = "up" }),    { description = "Move focus to the top window" })
hl.bind(mainMod .. " + L", hl.dsp.focus({ direction = "right" }), { description = "Move focus to the right window" })

-- ─── Windows ───────────────────────────────────────────────────────────
hl.bind(mainMod .. " + ALT + H", hl.dsp.window.swap({ direction = "left" }),  { description = "Swap window left" })
hl.bind(mainMod .. " + ALT + J", hl.dsp.window.swap({ direction = "down" }),  { description = "Swap window down" })
hl.bind(mainMod .. " + ALT + K", hl.dsp.window.swap({ direction = "up" }),    { description = "Swap window up" })
hl.bind(mainMod .. " + ALT + L", hl.dsp.window.swap({ direction = "right" }), { description = "Swap window right" })

hl.bind(mainMod .. " + T", hl.dsp.layout("togglesplit"), { description = "Toggle split orientation" })

-- Move/resize windows with mainMod + LMB/RMB and dragging
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true, description = "Move window" })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true, description = "Resize window" })

-- Resize active window
hl.bind(mainMod .. " + code:20",         hl.dsp.window.resize({ x = -100, y = 0 }),   { description = "Expand active window" })
hl.bind(mainMod .. " + code:21",         hl.dsp.window.resize({ x = 100,  y = 0 }),   { description = "Shrink active window" })
hl.bind(mainMod .. " + SHIFT + code:20", hl.dsp.window.resize({ x = 0,    y = -100 }), { description = "Shrink active window" })
hl.bind(mainMod .. " + SHIFT + code:21", hl.dsp.window.resize({ x = 0,    y = 100 }),  { description = "Expand active window" })

-- ─── Workspaces ────────────────────────────────────────────────────────

-- Switch workspace with mainMod + [0-9]
-- Move active window to a workspace with mainMod + SHIFT + [0-9]
for i = 1, 10 do
    local key = i % 10 -- 10 maps to key 0
    hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = i }),
        { description = "Switch to workspace " .. i })
    hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }),
        { description = "Move window to workspace " .. i })
end

-- Scroll through existing workspaces with mainMod + scroll
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }), { description = "Next workspace" })
hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }), { description = "Previous workspace" })

-- ─── Scratchpad terminal ──────────────────────────────────────────────
hl.bind(mainMod .. " + G", hl.dsp.workspace.toggle_special("scratchpad"), { description = "Toggle scratchpad" })
hl.bind(mainMod .. " + SHIFT + G", hl.dsp.window.move({ workspace = "special:scratchpad" }), { description = "Send window to scratchpad" })
hl.bind(mainMod .. " + CTRL + G", hl.dsp.window.move({ workspace = "m+0" }))

-- Launch kitty scratchpad with: mainMod + `
hl.bind(mainMod .. " + grave", hl.dsp.exec_cmd("kitty --class=scratchpad --title scratchpad"), { description = "Open scratchpad terminal" })

-- ─── System Control ───────────────────────────────────────────────────

-- Brightness
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("brightnessctl set +5%"), { description = "Brightness up 5%" })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl set 5%-"), { description = "Brightness down 5%" })

-- Volume
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+"),   { description = "Volume up 5%" })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),   { description = "Volume down 5%" })
hl.bind("XF86AudioMute",        hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),  { description = "Toggle mute" })
hl.bind("XF86AudioMicMute",     hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),{ description = "Toggle mic mute" })

-- Precise 1% multimedia adjustments with Alt modifier
hl.bind("ALT + XF86AudioRaiseVolume",   hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 1%+"), { locked = true, description = "Volume up 1%" })
hl.bind("ALT + XF86AudioLowerVolume",   hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 1%-"), { locked = true, description = "Volume down 1%" })
hl.bind("ALT + XF86MonBrightnessUp",    hl.dsp.exec_cmd("brightnessctl set 1%+"),                     { locked = true, description = "Brightness up 1%" })
hl.bind("ALT + XF86MonBrightnessDown",  hl.dsp.exec_cmd("brightnessctl set 1%-"),                     { locked = true, description = "Brightness down 1%" })

-- Touchpad
hl.bind(mainMod .. " + escape", hl.dsp.exec_cmd('hyprctl keyword "device[syna3602:00-093a:0255-touchpad]:enabled" false'))
hl.bind(mainMod .. " + SHIFT + escape", hl.dsp.exec_cmd('hyprctl keyword "device[syna3602:00-093a:0255-touchpad]:enabled" true'))

-- ─── System Utilities ─────────────────────────────────────────────────

-- Wallpaper switcher
hl.bind(mainMod .. " + W", hl.dsp.exec_cmd("~/.config/scripts/switch-wallpaper.sh"), { description = "Switch wallpaper" })

-- Lock Display
hl.bind(mainMod .. " + A", hl.dsp.exec_cmd("hyprlock"), { description = "Lock screen" })

-- Screenshots
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.exec_cmd("pkill slurp || hyprshot -m window"), { description = "Screenshot window" })
hl.bind(mainMod .. " + CTRL + S",  hl.dsp.exec_cmd("pkill slurp || hyprshot -m output"), { description = "Screenshot monitor" })
hl.bind(mainMod .. " + S",         hl.dsp.exec_cmd("pkill slurp || hyprshot -m region"), { description = "Screenshot region" })

-- Quick tools
hl.bind(mainMod .. " + SHIFT + W", hl.dsp.exec_cmd("kitty --class=scratchpad --title scratchpad -e impala"),    { description = "Wi-Fi manager" })
hl.bind(mainMod .. " + SHIFT + M", hl.dsp.exec_cmd("kitty --class=scratchpad --title scratchpad -e btop"),      { description = "System monitor" })
hl.bind(mainMod .. " + SHIFT + B", hl.dsp.exec_cmd("kitty --class=scratchpad --title scratchpad -e bluetuith"), { description = "Bluetooth manager" })

-- Keybinds viewer
hl.bind(mainMod .. " + slash", hl.dsp.exec_cmd('pkill rofi || rofi -modi "keybinds:~/.config/rofi/keybinds.sh" -show keybinds -theme ~/.config/rofi/keybinds.rasi'), { description = "Show keybinds" })

-- Clipboard manager
hl.bind(mainMod .. " + V",       hl.dsp.exec_cmd("pkill rofi || ~/.config/rofi/cliphist-menu.sh"),               { description = "Open clipboard history" })
hl.bind(mainMod .. " + ALT + V", hl.dsp.exec_cmd("kitty --class=scratchpad --title ClipBoard -e clipse"))

-- ─── Notifications ────────────────────────────────────────────────────

-- Toggle notification center
hl.bind(mainMod .. " + N", hl.dsp.exec_cmd("swaync-client -t -sw"), { description = "Toggle notification center" })

-- Notification controls
hl.bind(mainMod .. " + SHIFT + D", hl.dsp.exec_cmd("swaync-client -d"),                        { description = "Toggle Do Not Disturb" })
hl.bind(mainMod .. " + CTRL + D",  hl.dsp.exec_cmd("swaync-client -C"),                         { description = "Close all notifications" })
hl.bind(mainMod .. " + D",         hl.dsp.exec_cmd("swaync-client -d && swaync-client -cp"),    { description = "Dismiss popup notifications" })

-- ─── Apps ─────────────────────────────────────────────────────────────

-- Launch apps
hl.bind(mainMod .. " + Return", hl.dsp.exec_cmd("kitty"), { description = "Launch terminal (kitty)" })

-- Open VS Code
hl.bind(mainMod .. " + C", hl.dsp.exec_cmd("code --ozone-platform=wayland --enable-features=WaylandWindowDecorations"), { description = "Open VS Code" })

-- GUI file manager keybind
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd("thunar"), { description = "Open file manager" })

-- Terminal file explorer keybind
hl.bind(mainMod .. " + Y", hl.dsp.exec_cmd("kitty -e yazi"), { description = "Open terminal file explorer" })

-- Zen Browser keybind
hl.bind(mainMod .. " + B", hl.dsp.exec_cmd("zen-browser"), { description = "Open browser" })

-- Primary app launcher with toggle functionality
hl.bind(mainMod .. " + SPACE", hl.dsp.exec_cmd("pkill rofi || rofi -show drun"), { description = "App launcher" })

-- ─── Touchpad gestures ───────────────────────────────────────────────────
hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })                       -- Switch workspaces
hl.gesture({ fingers = 3, direction = "horizontal", mods = mainMod, action = "move" })             -- Move window to workspace
hl.gesture({ fingers = 3, direction = "up", action = "fullscreen" })                               -- Toggle fullscreen
hl.gesture({ fingers = 3, direction = "down", action = "float" })                                  -- Toggle floating
hl.gesture({ fingers = 4, direction = "down", action = "close" })                                  -- Close window
