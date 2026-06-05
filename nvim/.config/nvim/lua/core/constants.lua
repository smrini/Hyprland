---@class Constants
---Configuration constants extracted from plugin specs and config files
local M = {}

-- Leader key
M.leader = " "
M.maplocalleader = " "

-- UI/Appearance
M.ui = {
  colorscheme = "tokyonight",
  colorscheme_style = "moon",
  indent_guides = {
    char = "▏",
  },
}

-- LSP Servers
M.lsp_servers = {
  "ts_ls",                            -- TypeScript / JavaScript
  "html",                             -- HTML
  "cssls",                            -- CSS / SCSS / Less
  "tailwindcss",                      -- Tailwind CSS
  "emmet_ls",                         -- Emmet (HTML/JSX expansion)
  "intelephense",                     -- PHP / Laravel
  "jdtls",                            -- Java
  "lua_ls",                           -- Lua
  "bashls",                           -- Bash / shell scripts
  "jsonls",                           -- JSON
  "dockerls",                         -- Dockerfile
  "docker_compose_language_service",  -- docker-compose.yml
  "sqlls",                            -- SQL
}

-- Formatters by filetype
M.formatters = {
  javascript = { "prettier" },
  javascriptreact = { "prettier" },
  typescript = { "prettier" },
  typescriptreact = { "prettier" },
  html = { "prettier" },
  css = { "prettier" },
  scss = { "prettier" },
  json = { "prettier" },
  markdown = { "prettier" },
  php = { "prettier" },
  lua = { "stylua" },
  sh = { "shfmt" },
  bash = { "shfmt" },
  zsh = { "shfmt" },
  toml = { "taplo" },
}

-- Treesitter parsers to auto-install
M.treesitter_parsers = {
  "lua",
  "vim",
  "vimdoc",
  "javascript",
  "typescript",
  "tsx",
  "html",
  "css",
  "json",
  "php",
  "java",
  "bash",
  "zsh",
  "dockerfile",
  "sql",
  "toml",
  "markdown",
  "markdown_inline",
  "regex",
  "rasi",
}

-- Telescope ignore patterns
M.telescope_ignore = {
  "node_modules",
  ".git/",
  "dist/",
  "build/",
  ".next/",
  "vendor/",
  "*.lock",
}

-- Treesitter/highlight specific filetypes
M.highlight_filetypes = {
  "javascript",
  "typescript",
  "tsx",
  "html",
  "css",
  "json",
  "yaml",
  "php",
  "java",
  "dockerfile",
  "markdown",
  "python",
  "lua",
  "c",
  "cpp",
  "rust",
  "bash",
  "zsh",
  "toml",
  "rasi",
}

-- File extensions to treat as certain filetypes
M.file_extensions = {
  ps1 = "powershell",
  [".env"] = "bash",
}

return M
