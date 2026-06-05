# Keybindings Reference

## Quick Reference

### General Navigation

| Key | Action |
|-----|--------|
| `jk` | Exit insert mode |
| `Ctrl+h` | Move to left window |
| `Ctrl+j` | Move to bottom window |
| `Ctrl+k` | Move to top window |
| `Ctrl+l` | Move to right window |
| `Ctrl+u` | Scroll up (centered) |
| `Ctrl+d` | Scroll down (centered) |

### File & Buffer Operations

| Key | Action |
|-----|--------|
| `<leader>s` | Save file |
| `<leader>q` | Quit |
| `<leader>e` | Toggle file tree |
| `<leader>ef` | Find current file in tree |

### Fuzzy Finding (Telescope)

| Key | Action |
|-----|--------|
| `<leader>ff` | Find files |
| `<leader>fg` | Live grep (search in files) |
| `<leader>fb` | Find buffers |
| `<leader>fh` | Help tags |
| `<leader>fr` | Recent files |
| `<leader>fc` | Find word under cursor |

### Code Editing

| Key | Action |
|-----|--------|
| `gcc` | Toggle comment on current line |
| `gc` + motion | Toggle comment with motion (e.g., `gcap` for paragraph) |
| `gbc` | Block comment current line |
| `<leader>fm` | Format file |
| `<leader>?` | Show keybindings |

### Visual Mode

| Key | Action |
|-----|--------|
| `J` | Move lines down |
| `K` | Move lines up |
| `<` | Indent left (stays selected) |
| `>` | Indent right (stays selected) |
| `<leader>p` | Paste without overwriting register |

---

## Language Server (LSP)

When LSP is attached to a buffer (you'll see "LSP" in statusline):

| Key | Action |
|-----|--------|
| `gd` | Go to definition |
| `gD` | Go to declaration |
| `gr` | Find references |
| `gi` | Go to implementation |
| `K` | Hover documentation |
| `<leader>rn` | Rename symbol |
| `<leader>ca` | Code actions |
| `<leader>d` | Show line diagnostics in float window |
| `[d` | Jump to previous diagnostic |
| `]d` | Jump to next diagnostic |

---

## Autocompletion (nvim-cmp)

When completion menu is open (shows [LSP], [Snip], [Buf], [Path]):

| Key | Action |
|-----|--------|
| `Ctrl+j` | Select next item |
| `Ctrl+k` | Select previous item |
| `Ctrl+b` | Scroll documentation up |
| `Ctrl+f` | Scroll documentation down |
| `Ctrl+Space` | Manually trigger completion |
| `Ctrl+e` | Close completion menu |
| `Tab` | Select next item or expand snippet |
| `Shift+Tab` | Select previous item or jump to previous snippet |
| `Enter` | Confirm selection without auto-selecting |

---

## Command Mode

When in command mode (`:` prompt):

| Key | Action |
|-----|--------|
| `Ctrl+Space` | Trigger command completion |

---

## File Tree (nvim-tree)

| Key | Action |
|-----|--------|
| `<leader>e` | Toggle file tree on/off |
| `<leader>ef` | Find and focus current file in tree |

When tree is focused, use nvim-tree defaults (`:h nvim-tree` for full list).

---

## Quick Navigation (Harpoon)

Mark files for quick access:

| Key | Action |
|-----|--------|
| `<leader>ha` | Add current file to harpoon list |
| `<leader>hh` | Toggle harpoon menu |
| `<leader>1` | Jump to harpoon file 1 |
| `<leader>2` | Jump to harpoon file 2 |
| `<leader>3` | Jump to harpoon file 3 |
| `<leader>4` | Jump to harpoon file 4 |
| `<leader>5` | Jump to harpoon file 5 |
| `<leader>hn` | Jump to next file in harpoon list |
| `<leader>hp` | Jump to previous file in harpoon list |

---

## Which-key Menu

When you press leader and wait (300ms), which-key shows available commands:

| Key | Action |
|-----|--------|
| `<leader>?` | Manually show which-key for current buffer |

---

## Customizing Keybindings

### Add a New Keymap

Edit `lua/config/keymaps/general.lua`:

```lua
utils.map("n", "<leader>x", ":CustomCommand<CR>", "Description")
```

Or in a plugin file using lazy.nvim `keys`:

```lua
keys = {
  { "<leader>x", function() require("plugin").action() end, desc = "Do action" }
}
```

### Available Modes

| Mode | Meaning |
|------|---------|
| `n` | Normal mode |
| `i` | Insert mode |
| `v` | Visual mode |
| `x` | Visual block mode |
| `c` | Command mode |
| `s` | Select mode |

### Map Examples

```lua
-- Simple command
utils.map("n", "<leader>x", ":PluginCommand<CR>", "Run command")

-- Function call
utils.map("n", "<leader>x", function() vim.cmd.PluginCommand() end, "Run command")

-- With options
utils.map("n", "<leader>x", function() vim.cmd.PluginCommand() end, "Run command", {
  noremap = true,
  silent = true,
  buffer = bufnr  -- Buffer-local keymap
})

-- Multiple modes
utils.map({"n", "v"}, "<leader>x", ":SomeCommand<CR>", "In normal and visual")
```

---

## Tips & Tricks

### Comment/Uncomment Code
```
In normal mode:
  gcc        -- Toggle comment on current line
  gc2j       -- Toggle comment on this line and next (gc + motion)
  
In visual mode:
  gc         -- Toggle comment on selection
```

### Find in Project
```
<leader>fg  -- Live grep to search everywhere
<leader>ff  -- Find specific file by name
```

### Rename Variable
```
1. Place cursor on variable name
2. Press <leader>rn
3. Type new name
4. Press Enter
```

### Mark Files for Quick Access (Harpoon)
```
1. Open a file you use frequently
2. Press <leader>ha to add it
3. Add up to 5 files
4. Use <leader>1 through <leader>5 to jump instantly
```

### Show Errors
```
<leader>d  -- Float window with current line errors
]d         -- Jump to next error
[d         -- Jump to previous error
```

### Format Code
```
<leader>fm  -- Format current file (uses prettier/stylua/shfmt)
```

### Quick Navigation
```
<leader>ff  -- Find any file
<leader>fb  -- Switch to recent buffer
Ctrl+hjkl   -- Jump between windows (fast)
```

### LSP Code Actions
```
1. Place cursor on error/warning
2. Press <leader>ca
3. Select action from menu
```

---

## Terminal

### Open Terminal

| Key | Action |
|-----|--------|
| `<leader>tt` | Float terminal |
| `<leader>th` | Horizontal split terminal |
| `<leader>tv` | Vertical split terminal |
| `Ctrl+\` | Toggle terminal (inside terminal: `<Esc>` to exit) |

---

## Useful Commands

Beyond keybindings, useful Neovim commands:

```
:Mason                 -- Manage LSP servers, formatters
:MasonUpdate           -- Update all tools
:checkhealth lsp       -- Diagnose LSP issues
:checkhealth nvim-treesitter -- Check treesitter
:LspInfo               -- Show attached servers
:LspLog                -- View LSP debug log
:Lazy                  -- Plugin manager
:Telescope builtin     -- Browse all builtin telescope pickers
:IndentBlanklineToggle -- Toggle indent guides
```

---

## Context-Aware Keybindings

Some keybindings change behavior based on context:

| Context | Keymap | Behavior |
|---------|--------|----------|
| Normal/Visual mode | `<Tab>` | Indent right |
| Insert mode | `<Tab>` | Smart indent (may expand to spaces based on settings) |
| Completion menu | `<Tab>` | Select next completion or expand snippet |
| Snippet active | `<Tab>` | Jump to next placeholder in snippet |
| Snippet active | `<Shift+Tab>` | Jump to previous placeholder in snippet |
| Terminal mode | `<Esc>` | Exit terminal mode (return to normal mode) |
| Terminal mode | `Ctrl+hjkl` | Navigate between windows from terminal |

---

## Learning Keybindings

1. **Start with essentials**: 
   - `jk` (escape)
   - `Ctrl+hjkl` (window navigation)
   - `<leader>ff` (find files)
   
2. **Add gradually**: Learn one or two new keys per day

3. **Use which-key**: Press `<leader>` and wait (~300ms) to see available commands

4. **Check with `:map`**: 
   - `:nmap <leader>` - All normal mode leader bindings
   - `:imap jk` - Insert mode bindings
   - `:vmap <leader>` - Visual mode leader bindings

---

## Conflicts

If you have conflicts with existing keybindings:

1. Check what's mapped: `:nmap <C-x>` (or `imap`, `vmap`, etc)
2. Remove mapping: `:nunmap <C-x>`
3. Edit config file to prevent re-mapping
4. Restart Neovim

---

## Standard Vim Keybindings (Still Available)

These standard vim keybindings still work:

| Key | Action |
|-----|--------|
| `w` | Move word forward |
| `b` | Move word backward |
| `e` | End of word |
| `^` | Start of line |
| `$` | End of line |
| `0` | First column |
| `}` | Next paragraph |
| `{` | Previous paragraph |
| `gg` | Start of file |
| `G` | End of file |
| `%` | Jump to matching bracket |

Plus all standard vim commands: `dd`, `yy`, `cc`, `x`, `~`, `.`, etc.
