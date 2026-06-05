---@class Autocmds
---Load all autocommand modules
---Autocommands are organized by feature/concern

-- Auto-save on focus loss and buffer leave
require("config.autocmds.formatting")

-- Treesitter highlighting initialization (runs after treesitter plugin loads)
require("config.autocmds.treesitter")

-- Highlight when yanking (copying) text
require("config.autocmds.highlight")
