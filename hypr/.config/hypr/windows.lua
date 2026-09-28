-- ~/.config/hypr/windows.lua
-- Window rules — see https://wiki.hypr.land/Configuring/Basics/Window-Rules/

-- ── Scratchpad Terminal ─────────────────────────────
hl.window_rule({
    name = "scratchpad",
    match = { class = "^(scratchpad)$" },
    float = true,
    center = true,
    size = "1000 650",
})

-- ── Thunar Dialog Rules ─────────────────────────────
hl.window_rule({
    name = "thunar-rename",
    match = { class = "^(thunar)$", title = "^(Rename.*)" },
    float = true,
    center = true,
})

hl.window_rule({
    name = "thunar-progress",
    match = { class = "^(thunar)$", title = "^(File Operation Progress|.*Progress.*)" },
    float = true,
    center = true,
})

hl.window_rule({
    name = "thunar-properties",
    match = { class = "^(thunar)$", title = "^(.*Properties.*)" },
    float = true,
    center = true,
})

hl.window_rule({
    name = "thunar-create-folder",
    match = { class = "^(thunar)$", title = "^(Create Folder)" },
    float = true,
    center = true,
})

hl.window_rule({
    name = "thunar-confirm",
    match = { class = "^(thunar)$", title = "^(Confirm.*)" },
    float = true,
    center = true,
})

hl.window_rule({
    name = "thunar-copy-move",
    match = { class = "^(thunar)$", title = "^(.*Copying.*|.*Moving.*)" },
    float = true,
    center = true,
})

-- ── File Picker Dialog Rules ─────────────────────────────
hl.window_rule({
    name = "file-picker-open",
    match = { title = "^(.*Open File.*|.*Open Folder.*)$" },
    float = true,
    center = true,
    size = "900 700",
})

hl.window_rule({
    name = "file-picker-upload",
    match = { title = "^(.*File Upload.*|.*Folder Upload.*)$" },
    float = true,
    center = true,
    size = "900 700",
})

hl.window_rule({
    name = "file-picker-save",
    match = { title = "^(.*Save As.*|.*Save File.*)$" },
    float = true,
    center = true,
    size = "900 700",
})

-- ── Floating Windows ────────────────────────────────
hl.window_rule({
    name = "floating-window",
    match = { tag = "floating-window" },
    float = true,
    center = true,
    size = "900 700",
})

-- ── Picture-in-Picture ──────────────────────────────
hl.window_rule({
    name = "pip",
    match = { title = "^(Picture-in-Picture)$" },
    float = true,
    pin = true,
    size = "250 250",
    move = "74% 74%",
})

-- ── Eye of GNOME ────────────────────────────────────
hl.window_rule({
    name = "eog",
    match = { class = "^(org.gnome.eog)$" },
    float = true,
    center = true,
    stay_focused = true,
})
