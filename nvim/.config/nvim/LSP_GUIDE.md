# LSP Configuration Guide

## Overview

The LSP (Language Server Protocol) configuration is modular and extensible. It's split into 3 files:

- **`config/lsp/init.lua`** - Orchestrator that ties everything together
- **`config/lsp/handlers.lua`** - on_attach hook, diagnostics, capabilities
- **`config/lsp/servers.lua`** - Per-server custom configurations

## How It Works

### Step 1: Plugin Initialization (plugins/lspconfig.lua)

```lua
config = function()
  require("config.lsp").setup()  -- Calls our setup function
end
```

When lspconfig plugin loads, it calls our setup orchestrator.

### Step 2: Setup Orchestration (config/lsp/init.lua)

```lua
function M.setup()
  -- 1. Configure global diagnostics
  handlers.configure_diagnostics()
  
  -- 2. Get shared capabilities and handlers
  capabilities = handlers.get_capabilities()
  on_attach = handlers.on_attach
  
  -- 3. Loop through all LSP servers from constants
  for _, server in ipairs(constants.lsp_servers) do
    -- Get basic config
    config = servers.basic(on_attach, capabilities)
    
    -- Override if custom config exists
    if servers[server] then
      config = servers[server](on_attach, capabilities)
    end
    
    -- Register server
    vim.lsp.config(server, config)
  end
  
  -- 4. Enable all servers
  vim.lsp.enable(constants.lsp_servers)
end
```

### Step 3: Event Handler (config/lsp/handlers.lua)

When a file opens and LSP attaches, `on_attach` is called:

```lua
function M.on_attach(_, bufnr)
  -- Set up buffer-local keymaps
  utils.map("n", "gd", vim.lsp.buf.definition, "Go to definition", {buffer = bufnr})
  -- ... 9 more keymaps
end
```

### Step 4: Per-Server Config (config/lsp/servers.lua)

For servers that need custom settings:

```lua
function M.lua_ls(on_attach, capabilities)
  return {
    on_attach = on_attach,
    capabilities = capabilities,
    settings = {
      Lua = {
        runtime = { version = "LuaJIT" },
        workspace = { library = vim.api.nvim_get_runtime_file("", true) },
        diagnostics = { globals = { "vim" } },
      }
    }
  }
end
```

## Adding a New LSP Server

### Example: Add Rust Analyzer

**Step 1**: Edit `lua/core/constants.lua`

```lua
M.lsp_servers = {
  "ts_ls",
  "lua_ls",
  "rust_analyzer",  -- Add this
}
```

**Step 2** (Optional): Add custom config in `lua/config/lsp/servers.lua`

```lua
function M.rust_analyzer(on_attach, capabilities)
  return {
    on_attach = on_attach,
    capabilities = capabilities,
    settings = {
      ["rust-analyzer"] = {
        checkOnSave = {
          command = "clippy",
        },
      },
    },
  }
end
```

**Step 3**: Restart Neovim

Mason automatically installs rust-analyzer, and config/lsp.setup() configures it.

## Modifying Diagnostics

Edit `lua/config/lsp/handlers.lua`:

```lua
function M.configure_diagnostics()
  vim.diagnostic.config({
    virtual_text = true,           -- Show error text inline
    signs = true,                  -- Show signs in gutter
    underline = true,              -- Underline errors
    update_in_insert = false,      -- Don't update while typing
    severity_sort = true,          -- Sort by severity
    float = {
      border = "rounded",
      source = true,               -- Show which server reported it
    },
  })
end
```

## Modifying Keymaps

Edit `lua/config/lsp/handlers.lua` in the `on_attach` function:

```lua
function M.on_attach(_, bufnr)
  local utils = require("core.utils")
  local opts = { buffer = bufnr, silent = true }

  -- Add new keymap:
  utils.map("n", "<leader>d", vim.diagnostic.open_float, "Show diagnostics", opts)
  
  -- Or override existing:
  utils.map("n", "gd", function()
    -- Custom definition logic
  end, "Go to definition", opts)
end
```

## Server List (13 Total)

| Server | Purpose | Docs |
|--------|---------|------|
| ts_ls | TypeScript / JavaScript | https://github.com/typescript-language-server/typescript-language-server |
| html | HTML / templates | https://github.com/neovim/nvim-lspconfig/blob/master/lua/lspconfig/server_configurations/html.lua |
| cssls | CSS / SCSS / Less | https://github.com/hrsh7th/vscode-langservers-extracted |
| tailwindcss | Tailwind CSS completion | https://github.com/tailwindlabs/tailwindcss-intellisense |
| emmet_ls | HTML/JSX expansion | https://github.com/aca/emmet-ls |
| intelephense | PHP / Laravel | https://intelephense.com |
| jdtls | Java | https://github.com/eclipse/eclipse.jdt.ls |
| lua_ls | Lua / Neovim config | https://github.com/LuaLS/lua-language-server |
| bashls | Bash / Shell scripts | https://github.com/bash-lsp/bash-language-server |
| jsonls | JSON | https://github.com/hrsh7th/vscode-langservers-extracted |
| dockerls | Dockerfile | https://github.com/rcjsuen/dockerfile-language-server-nodejs |
| docker_compose_language_service | docker-compose.yml | https://github.com/microsoft/compose-language-service |
| sqlls | SQL | https://github.com/joe-re/sql-language-server |

## Debug LSP

**Check what server is attached**:
```lua
:lua print(vim.lsp.get_active_clients()[1].name)
```

**View LSP logs**:
```
:LspLog
```

**Check server health**:
```
:checkhealth lsp
```

**Enable debug logging**:
```lua
-- Add to init.lua temporarily
vim.lsp.set_log_level("debug")
```

## Capabilities

Capabilities tell the server what Neovim can do. Enhanced by cmp plugin:

```lua
function M.get_capabilities()
  return vim.lsp.protocol.make_client_capabilities()
  -- cmp adds: textDocument.completion
end
```

This enables:
- Code completion
- Signature help
- Code snippets
- Snippet support

## Troubleshooting

### Server not starting
```lua
:Mason  -- Check if installed
:LspInfo -- Check if enabled
```

### Diagnostics not showing
```lua
:lua print(vim.diagnostic.is_disabled(0))
:lua vim.diagnostic.enable()
```

### Wrong version of server
```
:MasonUpdate  -- Update all tools
```

### Need server-specific settings
Check lspconfig docs: https://github.com/neovim/nvim-lspconfig/tree/master/lua/lspconfig/server_configurations
