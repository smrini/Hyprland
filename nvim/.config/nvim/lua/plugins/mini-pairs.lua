---@type LazySpec
---Auto-pairing for brackets and quotes
---Lightweight alternative to nvim-autopairs

return {
  "echasnovski/mini.pairs",
  version = "*",
  event = "InsertEnter",
  opts = {
    modes = { insert = true, command = false, terminal = false },
    skip_next = [=[[%w%%%'%[%"%.%`%$]]=],
    skip_ts = { "string" },
    skip_unbalanced = true,
    markdown = true,
  },
}