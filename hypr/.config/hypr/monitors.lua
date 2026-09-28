-- ~/.config/hypr/monitors.lua
-- See https://wiki.hypr.land/Configuring/Basics/Monitors/

-- Fallback for any other monitors
hl.monitor({
    output = "",
    mode = "preferred",
    position = "auto",
    scale = 1.25,
})

-- Laptop display (eDP-1)
hl.monitor({
    output = "eDP-1",
    mode = "2160x1440@60",
    position = "0x0",
    scale = 1.25,
})

-- HDMI external display (HDMI-A-1) - positioned to the right
hl.monitor({
    output = "HDMI-A-1",
    mode = "2560x1440@144",
    position = "2160x0",
    scale = 1.0666667,
})
