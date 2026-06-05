# Neovim Configuration

A modern, modular Neovim configuration using **lazy.nvim** plugin manager with **treesitter** syntax highlighting, **LSP** language servers, and curated plugins for productive development.

## Quick Start

```bash
# Clone/use this configuration
cp -r ~/.config/nvim ~/.config/nvim.bak  # Backup existing config
# Place this repo at ~/.config/nvim

# Start Neovim
nvim
```

Neovim will:
1. Automatically bootstrap lazy.nvim
2. Install all plugins
3. Install LSP servers via mason.nvim
4. Install treesitter parsers
5. Load all configuration

## Configuration Architecture

```
~/.config/nvim/
├── init.lua                 ← Entry point (loads config modules in order)
├── lua/
│   ├── core/                ← Shared utilities & constants
│   │   ├── constants.lua    ← LSP servers, formatters, parsers
│   │   └── utils.lua        ← Common functions (map, notify, etc)
│   ├── config/              ← Core Neovim configuration
│   │   ├── autocmds/        ← Autocommands
│   │   │   ├── init.lua
│   │   │   ├── formatting.lua  (auto-save)
│   │   │   └── treesitter.lua  (highlighting)
│   │   ├── keymaps/         ← Keybindings
│   │   │   ├── init.lua
│   │   │   ├── general.lua
│   │   │   └── plugins.lua
│   │   ├── lsp/             ← Language servers
│   │   │   ├── init.lua     (orchestrator)
│   │   │   ├── handlers.lua (on_attach, diagnostics)
│   │   │   └── servers.lua  (per-server configs)
│   │   ├── options.lua      ← Vim settings
│   │   ├── lazy.lua         ← Plugin manager bootstrap
│   │   └── autocmds.lua     ← Loader for autocommand modules
│   └── plugins/             ← Plugin specifications
│       ├── treesitter.lua
│       ├── lspconfig.lua
│       ├── cmp.lua
│       ├── telescope.lua
│       ├── conform.lua
│       └── ... (23 total plugins)
├── lazy-lock.json           ← Locked plugin versions
└── README.md                ← This file
```

## Key Features

### ⌨️ Keybindings

**General Navigation**
- `jk` - Exit insert mode
- `Ctrl+hjkl` - Move between windows (tmux-like)
- `Ctrl+u/d` - Scroll centered
- `<leader>s` - Save file
- `<leader>q` - Quit

**File Navigation**
- `<leader>ff` - Find files (telescope)
- `<leader>fg` - Live grep (telescope)
- `<leader>fb` - Find buffers (telescope)
- `<leader>fh` - Help tags
- `<leader>fr` - Recent files
- `<leader>fc` - Find word under cursor

**Editor**
- `<leader>e` - Toggle file tree (nvim-tree)
- `<leader>ef` - Find current file in tree
- `<leader>fm` - Format file (conform)
- `<leader>?` - Show keybindings (which-key)

**LSP (when LSP is attached)**
- `gd` - Go to definition
- `gD` - Go to declaration
- `gr` - Find references
- `gi` - Go to implementation
- `K` - Hover documentation
- `<leader>rn` - Rename symbol
- `<leader>ca` - Code actions
- `<leader>d` - Show line diagnostics
- `[d` / `]d` - Previous/next diagnostic

### 🎨 UI & Theme

- **Colorscheme**: Tokyonight (moon variant)
- **Statusline**: Lualine with git status & diagnostics
- **Tabline**: Bufferline showing open buffers
- **Icons**: nvim-web-devicons for file types
- **Indent guides**: indent-blankline with custom styling

### 🔧 Language Support

**13 LSP Servers**:
- ts_ls (TypeScript/JavaScript)
- lua_ls (Lua)
- html, cssls, tailwindcss
- emmet_ls (HTML/JSX)
- intelephense (PHP)
- jdtls (Java)
- bashls (Bash)
- jsonls (JSON)
- dockerls (Docker)
- docker_compose_language_service
- sqlls (SQL)

**4 Code Formatters**:
- prettier (JS/TS/HTML/CSS/JSON/MD/PHP)
- stylua (Lua)
- shfmt (Bash/Shell/Zsh)
- taplo (TOML)

**20 Treesitter Parsers**:
lua, vim, vimdoc, javascript, typescript, tsx, html, css, json, php, java, bash, zsh, dockerfile, sql, toml, markdown, markdown_inline, regex, rasi

### ⚡ Core Plugins

| Plugin | Purpose |
|--------|---------|
| **treesitter** | Syntax highlighting via incremental parsing |
| **nvim-cmp** | Autocompletion (LSP + snippets + buffer) |
| **telescope** | Fuzzy finder for files, buffers, grep |
| **lspconfig** | Language server protocol setup |
| **conform** | Code formatting |
| **mason** | LSP/formatter/linter installer |
| **nvim-tree** | File explorer sidebar |
| **lualine** | Statusline |
| **which-key** | Keybinding guide |
| **gitsigns** | Git diff indicators |
| **comment.nvim** | Toggle comments (gc) |
| **harpoon** | Quick file navigation |
| **todo-comments** | Highlight TODO/FIXME/HACK |

## How It Works

### Startup Sequence

```
nvim starts
  ↓
init.lua
  ├─ config.keymaps      (sets leader key = " ", loads keymaps)
  ├─ config.options      (vim settings: tabs, numbers, search, etc)
  ├─ config.lazy         (bootstraps lazy.nvim, loads plugins)
  │   └─ plugins/        (23 plugins load)
  │       ├─ treesitter (auto-installs 17 parsers)
  │       ├─ lspconfig (calls config/lsp.setup())
  │       └─ [21 others]
  └─ config.autocmds     (sets up autocommands)
      ├─ autocmds/formatting.lua   (auto-save)
      └─ autocmds/treesitter.lua   (highlighting)
```

### Adding New Keymaps

1. Edit `lua/config/keymaps/general.lua`
2. Use `utils.map(mode, key, action, description)`
3. Description automatically shows in which-key

```lua
-- Example:
utils.map("n", "<leader>x", ":SomeCommand<CR>", "Do something")
```

### Adding New LSP Server

1. Edit `lua/core/constants.lua`
2. Add server name to `M.lsp_servers` list
3. (Optional) Add custom config in `lua/config/lsp/servers.lua`

```lua
-- In constants.lua:
M.lsp_servers = {
  "ts_ls",
  "rust_analyzer",  -- Add here
}

-- In servers.lua (optional for custom settings):
function M.rust_analyzer(on_attach, capabilities)
  return {
    on_attach = on_attach,
    capabilities = capabilities,
    settings = { ... }
  }
end
```

### Adding New Plugin

1. Create file in `lua/plugins/yourplugin.lua`
2. Return lazy.nvim spec:

```lua
---@type LazySpec
---Your plugin description
return {
  "owner/plugin-name",
  event = "VeryLazy",  -- or event/cmd/keys for lazy loading
  config = function()
    -- Setup code
  end,
}
```

## File Organization Benefits

| Principle | Implementation |
|-----------|-----------------|
| **Modularity** | Code organized by concern (lsp, keymaps, autocmds) |
| **Reusability** | Utils module for common patterns |
| **Centralization** | Constants file for easy config updates |
| **Lazy Loading** | Plugins load only when needed |
| **Documentation** | Every file has clear purpose + comments |
| **Extensibility** | Easy to add keymaps, servers, or plugins |

## Customization

### Change Leader Key

Edit `lua/core/constants.lua`:
```lua
M.leader = " "  -- Change " " to any key
```

### Change Colorscheme

Edit `lua/plugins/colorscheme.lua`:
```lua
style = "moon"  -- Options: night, storm, moon, day
```

### Customize LSP Diagnostics

Edit `lua/config/lsp/handlers.lua`:
```lua
function M.configure_diagnostics()
  vim.diagnostic.config({
    virtual_text = true,  -- Show errors inline
    signs = true,         -- Show in gutter
    underline = true,     -- Underline errors
  })
end
```

### Add New Formatter

Edit `lua/core/constants.lua`:
```lua
M.formatters = {
  rust = { "rustfmt" },  -- Add this
}
```

Then add to `lua/plugins/conform.lua`:
```lua
formatters_by_ft = {
  rust = { "rustfmt" },
}
```

## Troubleshooting

### Treesitter highlighting not working

1. Check health: `:checkhealth nvim-treesitter`
2. Install parsers: `:TSInstall language_name`
3. Enable highlighting: `:set termguicolors`

### LSP not attaching

1. Check health: `:checkhealth lsp`
2. Verify server is installed: `:Mason`
3. Check logs: `:LspLog`

### Plugins not loading

1. Check lazy status: `:Lazy`
2. View errors: `:Lazy log`
3. Sync plugins: `:Lazy sync`

## Performance Tips

- Plugins use lazy loading (event/cmd/keys) for speed
- Syntax highlighting uses treesitter (faster than regex)
- LSP diagnostics only on current line + hover
- Statusline only updates when needed
- Scrolling smooth but performant

## Requirements

- Neovim 0.9.0+ (0.12.0+ recommended for best compatibility)
- Tree-sitter CLI 0.26.0+
- C compiler (for native plugins)
- Git (for plugin management)
- Nerd font (for icons) - optional but recommended

## Extensions

This config is designed to be extended. You can:

- Add more keymaps in `lua/config/keymaps/`
- Add more autocommands in `lua/config/autocmds/`
- Add more LSP servers in `lua/core/constants.lua`
- Add more utilities in `lua/core/utils.lua`
- Add more plugins in `lua/plugins/`

## Credits

- **lazy.nvim** - Plugin manager
- **treesitter** - Syntax highlighting
- **Neovim LSP** - Native language server support
- **tokyonight** - Color scheme

## License

MIT - Feel free to use and modify as needed
