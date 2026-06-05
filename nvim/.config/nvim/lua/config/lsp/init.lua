---@class LSPConfig
---Main LSP setup and configuration orchestrator
local M = {}

local constants = require("core.constants")
local handlers = require("config.lsp.handlers")
local servers = require("config.lsp.servers")

---Initialize LSP configuration
---Called from lspconfig plugin spec
function M.setup()
  -- Configure diagnostic display
  handlers.configure_diagnostics()

  -- Get shared capabilities and handlers
  local capabilities = handlers.get_capabilities()
  local on_attach = handlers.on_attach

  -- Configure all basic servers
  for _, server in ipairs(constants.lsp_servers) do
    local config = servers.basic(on_attach, capabilities)

    -- Override with custom config if exists
    if servers[server] then
      config = servers[server](on_attach, capabilities)
    end

    vim.lsp.config(server, config)
  end

  -- Enable all configured servers
  vim.lsp.enable(constants.lsp_servers)
end

return M
