---@type LazySpec
---Language Server Protocol (LSP) configuration
---Configures 13 LSP servers for code completion, linting, and navigation
---Uses modular configuration from config/lsp/

return {
  "neovim/nvim-lspconfig",
  dependencies = {
    "williamboman/mason.nvim",
    "williamboman/mason-lspconfig.nvim",
  },
  event = { "BufReadPre", "BufNewFile" },
  config = function()
    require("config.lsp").setup()
  end,
}

