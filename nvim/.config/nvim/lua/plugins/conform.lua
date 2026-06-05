---@type LazySpec
---Code formatter integration
---Supports prettier, stylua, shfmt, and other formatters per filetype

return {
  "stevearc/conform.nvim",
  event = { "BufWritePre" },
  cmd = { "ConformInfo" },
  keys = {
    {
      "<leader>fm",
      function()
        require("conform").format({ async = true, lsp_fallback = true })
      end,
      desc = "Format file",
    },
  },
  opts = {
    formatters_by_ft = {
      javascript      = { "prettier" },
      javascriptreact = { "prettier" },
      typescript      = { "prettier" },
      typescriptreact = { "prettier" },
      html            = { "prettier" },
      css             = { "prettier" },
      scss            = { "prettier" },
      json            = { "prettier" },
      markdown        = { "prettier" },
      php             = { "prettier" },
      lua             = { "stylua" },
      sh              = { "shfmt" },
      bash            = { "shfmt" },
      zsh             = { "shfmt" },
      toml            = { "taplo" },
    },
    format_on_save = {
      timeout_ms = 500,
      lsp_fallback = true,
    },
  },
}
