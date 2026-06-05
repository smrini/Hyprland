---@class Options
---Neovim editor options and settings
---Configures tabs, numbers, search, persistence, and visual settings

local opt = vim.opt

-- Indentation (2 spaces for JS/TS/HTML/CSS, 4 for PHP/Java — LSP will override per filetype later)
opt.tabstop = 2
opt.shiftwidth = 2
opt.expandtab = true
opt.smartindent = true

-- Line numbers
opt.number = true
opt.relativenumber = true   -- relative numbers for fast j/k jumps

-- Search
opt.ignorecase = true
opt.smartcase = true        -- case-sensitive only if you type a capital
opt.hlsearch = false        -- don't keep matches highlighted after search

-- Appearance
opt.termguicolors = true    -- full 24-bit color in kitty
opt.signcolumn = "yes"      -- always show the gutter (won't jump when LSP adds signs)
opt.cursorline = true
opt.scrolloff = 8           -- keep 8 lines above/below cursor
opt.wrap = false

-- Splits open the way you expect
opt.splitright = true
opt.splitbelow = true

-- Clipboard — uses wl-clipboard automatically
opt.clipboard = "unnamedplus"

-- Files
opt.swapfile = false
opt.backup = false
opt.undofile = true         -- persistent undo across sessions
opt.undodir = vim.fn.stdpath("data") .. "/undo"

-- Performance
opt.updatetime = 200        -- faster CursorHold events (used by LSP later)
opt.timeoutlen = 300        -- ms to wait for which-key to show

-- Neovim 0.10+
opt.smoothscroll = true
