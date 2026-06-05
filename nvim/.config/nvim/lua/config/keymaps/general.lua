---General keymaps (window navigation, search, editing)
local utils = require("core.utils")

-- Better escape
utils.map("i", "jk", "<ESC>", "Exit insert mode")

-- Save with leader+s
utils.map("n", "<leader>s", ":w<CR>", "Save file")

-- Quit
utils.map("n", "<leader>q", ":q<CR>", "Quit")

-- Move between windows with Ctrl+hjkl (same as tmux muscle memory)
utils.map("n", "<C-h>", "<C-w>h", "Window left")
utils.map("n", "<C-j>", "<C-w>j", "Window down")
utils.map("n", "<C-k>", "<C-w>k", "Window up")
utils.map("n", "<C-l>", "<C-w>l", "Window right")

-- Move selected lines up/down in visual mode
utils.map("v", "J", ":m '>+1<CR>gv=gv", "Move lines down")
utils.map("v", "K", ":m '<-2<CR>gv=gv", "Move lines up")

-- Keep cursor centered when scrolling
utils.map("n", "<C-d>", "<C-d>zz", "Scroll down centered")
utils.map("n", "<C-u>", "<C-u>zz", "Scroll up centered")

-- Clear search highlight (commented: conflicts with Esc)
utils.map("n", "<Esc>", ":noh<CR>", "Clear search highlight")

-- Better indenting in visual mode (stays selected)
utils.map("v", "<", "<gv", "Indent left")
utils.map("v", ">", ">gv", "Indent right")

-- Paste without losing register
utils.map("x", "<leader>p", '"_dP', "Paste without overwriting register")
