---@type LazySpec
---Comment/uncomment code with gc motions
---Toggle comments for lines and selections

return {
  "numToStr/Comment.nvim",
  dependencies = {
    "JoosepAlviste/nvim-ts-context-commentstring",
  },
  event = { "BufReadPre", "BufNewFile" },
  config = function()
    require("Comment").setup({
      pre_hook = require(
        "ts_context_commentstring.integrations.comment_nvim"
      ).create_pre_hook(),
    })
  end,
}