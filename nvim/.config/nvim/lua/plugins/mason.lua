---@type LazySpec
---Language server, formatter, and linter installer
---Manages installation of LSP servers, debuggers, and formatters

return {
  {
    "williamboman/mason.nvim",
    build = ":MasonUpdate",
    opts = {
      ui = {
        icons = {
          package_installed = "✓",
          package_pending = "➜",
          package_uninstalled = "✗",
        },
      },
    },
  },
  {
    "williamboman/mason-lspconfig.nvim",
    dependencies = { "williamboman/mason.nvim" },
    opts = {
      ensure_installed = {
        "ts_ls",            -- TypeScript / JavaScript
        "html",             -- HTML
        "cssls",            -- CSS / SCSS / Less
        "tailwindcss",      -- Tailwind CSS
        "emmet_ls",         -- Emmet (HTML/JSX expansion)
        "intelephense",     -- PHP / Laravel
        "jdtls",            -- Java
        "lua_ls",           -- Lua (for your Neovim config)
        "bashls",           -- Bash / shell scripts
        "jsonls",           -- JSON
        "dockerls",         -- Dockerfile
        "docker_compose_language_service", -- docker-compose.yml
        "sqlls",            -- SQL
      },
      automatic_installation = true,
    },
  },
}
