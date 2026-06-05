---@class Keymaps
---Load all keymap modules
local constants = require("core.constants")

-- Set leader keys
vim.g.mapleader = constants.leader
vim.g.maplocalleader = constants.maplocalleader

-- Load keymap groups
require("config.keymaps.general")   -- Window nav, search, editing
require("config.keymaps.plugins")   -- Reference file for plugin keymaps

-- Note: Plugin-specific keymaps are defined in individual plugin specs
-- via the 'keys' option in their lazy.nvim configuration
