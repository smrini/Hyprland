---LSP event handlers and diagnostic configuration
---Keymaps and configs that apply to all LSP servers
local M = {}

---On attach handler - sets up keymaps for LSP
---@param _ any: client
---@param bufnr number: buffer number
function M.on_attach(_, bufnr)
  local utils = require("core.utils")
  local opts = { buffer = bufnr, silent = true }

  utils.map("n", "gd", vim.lsp.buf.definition, "Go to definition", opts)
  utils.map("n", "gD", vim.lsp.buf.declaration, "Go to declaration", opts)
  utils.map("n", "gr", vim.lsp.buf.references, "Find references", opts)
  utils.map("n", "gi", vim.lsp.buf.implementation, "Go to implementation", opts)
  utils.map("n", "K", vim.lsp.buf.hover, "Hover documentation", opts)
  utils.map("n", "<leader>rn", vim.lsp.buf.rename, "Rename symbol", opts)
  utils.map("n", "<leader>ca", vim.lsp.buf.code_action, "Code actions", opts)
  utils.map("n", "<leader>d", vim.diagnostic.open_float, "Line diagnostics", opts)
  utils.map("n", "[d", function()
    vim.diagnostic.jump({ count = -1 })
  end, "Previous diagnostic", opts)
  utils.map("n", "]d", function()
    vim.diagnostic.jump({ count = 1 })
  end, "Next diagnostic", opts)
end

---Configure diagnostic display
function M.configure_diagnostics()
  vim.diagnostic.config({
    virtual_text = true,
    signs = true,
    underline = true,
    update_in_insert = false,
    severity_sort = true,
    float = {
      border = "rounded",
      source = true,
    },
  })
end

---Get default LSP capabilities (enhanced by cmp)
---@return table: Capabilities table
function M.get_capabilities()
  return vim.lsp.protocol.make_client_capabilities()
end

return M
