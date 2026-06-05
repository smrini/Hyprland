---Auto-save on focus loss and when leaving a buffer
---Prevents losing work when switching focus
vim.api.nvim_create_autocmd({ "FocusLost", "BufLeave", "WinLeave" }, {
  callback = function()
    local buf = vim.api.nvim_get_current_buf()
    -- Only save if the buffer is a real file, is modified, and is writable
    if vim.bo[buf].modified and vim.bo[buf].buftype == "" and vim.api.nvim_buf_get_name(buf) ~= "" then
      vim.cmd("silent! write")
    end
  end,
})
