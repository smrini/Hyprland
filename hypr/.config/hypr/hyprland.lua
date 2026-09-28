-- ~/.config/hypr/hyprland.lua
-- Main entry point for the Lua config (Hyprland 0.55+).
-- See https://wiki.hypr.land/Configuring/Start/
--
-- Migrated from the old hyprlang hyprland.conf, which sourced:
--   colors.conf, env.conf, monitors.conf, input.conf, binds.conf,
--   theme.conf, windows.conf, startup.conf
--
-- require() looks for files relative to this file's directory, so
-- "env" refers to ~/.config/hypr/env.lua, etc.

require("colors")
require("env")
require("monitors")
require("input")
require("binds")
require("theme")
require("windows")
require("startup")
