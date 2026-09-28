-- ~/.config/hypr/theme.lua
-- Look and feel — see https://wiki.hypr.land/Configuring/Basics/Variables/

local colors = require("colors")

hl.config({
    general = {
        gaps_in = 5,
        gaps_out = 8,
        border_size = 2,
        col = {
            active_border = colors.primary,
            inactive_border = colors.surface,
        },

        -- Set to true to enable resizing windows by clicking and dragging on borders and gaps
        resize_on_border = false,

        -- Please see https://wiki.hypr.land/Configuring/Advanced-and-Cool/Tearing/ before you turn this on
        allow_tearing = false,

        layout = "dwindle",
    },

    -- https://wiki.hypr.land/Configuring/Basics/Variables/#decoration
    decoration = {
        rounding = 10,
        rounding_power = 2,

        -- Change transparency of focused and unfocused windows
        active_opacity = 1.0,
        inactive_opacity = 1.0,

        shadow = {
            enabled = true,
            range = 4,
            render_power = 3,
            color = "rgba(1a1a1aee)",
        },

        -- https://wiki.hypr.land/Configuring/Basics/Variables/#blur
        blur = {
            enabled = true,
            size = 3,
            passes = 1,
            vibrancy = 0.1696,
        },
    },

    -- https://wiki.hypr.land/Configuring/Advanced-and-Cool/Animations/
    animations = {
        enabled = true,
    },
})

-- Enhanced curves for smoother, more polished animations
hl.curve("easeOutQuint", { type = "bezier", points = { { 0.22, 1 }, { 0.36, 1 } } })
hl.curve("easeInOutCubic", { type = "bezier", points = { { 0.65, 0 }, { 0.35, 1 } } })
hl.curve("easeOutExpo", { type = "bezier", points = { { 0.16, 1 }, { 0.3, 1 } } })
hl.curve("easeInOutQuart", { type = "bezier", points = { { 0.76, 0 }, { 0.24, 1 } } })
hl.curve("linear", { type = "bezier", points = { { 0, 0 }, { 1, 1 } } })
hl.curve("almostLinear", { type = "bezier", points = { { 0.5, 0.5 }, { 0.75, 1 } } })
hl.curve("quick", { type = "bezier", points = { { 0.1, 0 }, { 0.2, 1 } } })
hl.curve("smoothIn", { type = "bezier", points = { { 0.25, 0.46 }, { 0.45, 0.94 } } })
hl.curve("smoothOut", { type = "bezier", points = { { 0.55, 0.06 }, { 0.68, 0.19 } } })

-- Enhanced animations for a premium feel
hl.animation({ leaf = "global", enabled = true, speed = 8, bezier = "default" })
hl.animation({ leaf = "border", enabled = true, speed = 10, bezier = "easeOutQuint" })
hl.animation({ leaf = "windows", enabled = true, speed = 6, bezier = "easeOutExpo", style = "popin 90%" })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 6, bezier = "easeOutExpo", style = "popin 90%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 5, bezier = "easeInOutQuart", style = "popin 80%" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 5, bezier = "easeOutExpo" })
hl.animation({ leaf = "fadeIn", enabled = true, speed = 8, bezier = "smoothIn" })
hl.animation({ leaf = "fadeOut", enabled = true, speed = 6, bezier = "smoothOut" })
hl.animation({ leaf = "fade", enabled = true, speed = 8, bezier = "easeOutQuint" })
hl.animation({ leaf = "layers", enabled = true, speed = 10, bezier = "easeOutExpo" })
hl.animation({ leaf = "layersIn", enabled = true, speed = 8, bezier = "easeOutExpo", style = "slide" })
hl.animation({ leaf = "layersOut", enabled = true, speed = 6, bezier = "easeInOutQuart", style = "slide" })
hl.animation({ leaf = "fadeLayersIn", enabled = true, speed = 8, bezier = "smoothIn" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 6, bezier = "smoothOut" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 6, bezier = "easeOutExpo", style = "slide" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 6, bezier = "easeOutExpo", style = "slidevert" })

-- See https://wiki.hypr.land/Configuring/Layouts/Dwindle-Layout/ for more
hl.config({
    dwindle = {
        preserve_split = true,
    },
})

-- See https://wiki.hypr.land/Configuring/Layouts/Master-Layout/ for more
hl.config({
    master = {
        new_status = "master",
    },
})

-- https://wiki.hypr.land/Configuring/Basics/Variables/#misc
hl.config({
    misc = {
        force_default_wallpaper = 1,  -- Set to 0 or 1 to disable the anime mascot wallpapers
        disable_hyprland_logo = true, -- If true disables the random hyprland logo / anime girl background :(
    },
})
