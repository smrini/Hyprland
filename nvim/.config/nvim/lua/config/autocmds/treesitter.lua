---Treesitter highlighting initialization
---Attaches treesitter syntax highlighting to new buffers
---Skips special UI filetypes that don't have parsers

-- Filetypes to skip (no parsers or special UI windows)
local skip_filetypes = {
  "notify",           -- noice.nvim notifications
  "noice",            -- noice.nvim UI
  "NvimTree",         -- file explorer
  "lazy",             -- lazy.nvim UI
  "mason",            -- mason.nvim UI
  "help",             -- help buffers
  "qf",               -- quickfix window
  "lspinfo",          -- LSP info
  "lsp-installer",    -- LSP installer
  "null-ls-info",     -- null-ls info
  "spectre_panel",    -- spectre search panel
  "toggleterm",       -- terminal
  "fugitive",         -- git
  "fugitiveblame",    -- git blame
  "DiffviewFiles",    -- diffview
  "DiffviewFileHistor",
}

vim.api.nvim_create_autocmd("FileType", {
  pattern = "*",
  callback = function(ev)
    -- Skip filetypes that don't have parsers
    if vim.tbl_contains(skip_filetypes, vim.bo[ev.buf].filetype) then
      return
    end

    local ok, err = pcall(vim.treesitter.start, ev.buf)
    if not ok then
      vim.notify(
        "Failed to start treesitter for filetype: " .. vim.bo[ev.buf].filetype,
        vim.log.levels.DEBUG
      )
    end
  end,
})
