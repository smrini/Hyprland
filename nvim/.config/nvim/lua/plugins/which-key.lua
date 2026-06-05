---@type LazySpec
---Keybinding guide with command palette
---Shows available commands after leader key press

return {
  "folke/which-key.nvim",
  event = "VeryLazy",
  opts = {
    delay = 300,
  },
  keys = {
    {
      "<leader>?",
      function() require("which-key").show({ global = false }) end,
      desc = "Buffer keymaps",
    },
  },
}
