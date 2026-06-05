---@type LazySpec
---Autocompletion with LuaSnip integration for code snippets & boilerplate
---Provides code completion from LSP, snippets, buffer, and path sources
---
---BOILERPLATE & SNIPPETS:
---  - LuaSnip: Snippet engine (handles placeholders, tab-stops, etc)
---  - friendly-snippets: Pre-made templates (html, jsx, tsconfig, dockerfile, etc)
---  - Usage: Type snippet name (e.g. "html", "react"), press Tab to expand
---  - Custom snippets: Add .lua files to ~/.config/nvim/snippets/ folder
---
---PRIORITY: LSP (1000) > Snippets (750) > Buffer (500) > Path (250)
---NAVIGATION: Ctrl+j/k, Tab/Shift-Tab moves through items, Tab also jumps through snippet placeholders
---TRIGGER: Type text and press Ctrl+Space to manually trigger completion
---COMMON SNIPPETS:
---  html, jsx, tsx, json, dockerfile, tsconfig, package.json, lua, bash, etc

return {
  "hrsh7th/nvim-cmp",
  event = "InsertEnter",
  dependencies = {
    "hrsh7th/cmp-nvim-lsp",      -- LSP completions
    "hrsh7th/cmp-buffer",        -- words from current buffer
    "hrsh7th/cmp-path",          -- filesystem paths
    "hrsh7th/cmp-cmdline",       -- command-line completions
    "L3MON4D3/LuaSnip",          -- snippet engine
    "saadparwaiz1/cmp_luasnip",  -- connects LuaSnip to cmp
    "rafamadriz/friendly-snippets", -- a large library of pre-written snippets
  },
  config = function()
    local cmp = require("cmp")
    local luasnip = require("luasnip")

    -- Load the friendly-snippets library into LuaSnip
    require("luasnip.loaders.from_vscode").lazy_load()

    cmp.setup({
      snippet = {
        expand = function(args)
          luasnip.lsp_expand(args.body)
        end,
      },

      mapping = cmp.mapping.preset.insert({
        -- Navigation in completion menu
        ["<C-k>"]     = cmp.mapping.select_prev_item(),
        ["<C-j>"]     = cmp.mapping.select_next_item(),
        
        -- Documentation scrolling
        ["<C-b>"]     = cmp.mapping.scroll_docs(-4),
        ["<C-f>"]     = cmp.mapping.scroll_docs(4),
        
        -- Completion control
        ["<C-Space>"] = cmp.mapping.complete(),           -- Manually trigger
        ["<C-e>"]     = cmp.mapping.abort(),              -- Abort completion
        ["<CR>"]      = cmp.mapping.confirm({ select = false }), -- Confirm without auto-select
        
        -- Tab/Shift-Tab for navigation and snippet jumping
        ["<Tab>"]     = cmp.mapping(function(fallback)
          if cmp.visible() then
            cmp.select_next_item()
          elseif luasnip.expand_or_jumpable() then
            luasnip.expand_or_jump()
          else
            fallback()
          end
        end, { "i", "s" }),
        ["<S-Tab>"]   = cmp.mapping(function(fallback)
          if cmp.visible() then
            cmp.select_prev_item()
          elseif luasnip.jumpable(-1) then
            luasnip.jump(-1)
          else
            fallback()
          end
        end, { "i", "s" }),
      }),

      -- Completion sources in priority order
      sources = cmp.config.sources({
        { name = "nvim_lsp", priority = 1000 },  -- LSP completions (highest)
        { name = "luasnip",  priority = 750 },   -- Snippets
        { name = "buffer",   priority = 500 },   -- Buffer words
        { name = "path",     priority = 250 },   -- File paths (lowest)
      }),

      -- Show source labels in completion menu
      -- [Snip] = pre-written templates (boilerplate code, like VS Code's !)
      formatting = {
        format = function(entry, item)
          local source_names = {
            nvim_lsp = "[LSP]",
            luasnip  = "[Snip]",  -- Snippets (boilerplate: html, jsx, dockerfile, etc)
            buffer   = "[Buf]",
            path     = "[Path]",
          }
          item.menu = source_names[entry.source.name] or ""
          return item
        end,
      },

      -- Bordered windows for completion and documentation
      window = {
        completion    = cmp.config.window.bordered(),
        documentation = cmp.config.window.bordered(),
      },

      -- Show ghost text preview of completion
      experimental = {
        ghost_text = true,
      },
    })

    -- Cmdline completions for / (search) - complete from buffer words
    cmp.setup.cmdline("/", {
      mapping = cmp.mapping.preset.cmdline(),
      sources = { { name = "buffer" } },
    })

    -- Cmdline completions for : (commands) - complete commands and file paths
    cmp.setup.cmdline(":", {
      mapping = cmp.mapping.preset.cmdline(),
      sources = cmp.config.sources(
        { { name = "path" } },
        { { name = "cmdline" } }
      ),
    })

    -- Update capabilities so LSP servers send richer completion data
    local capabilities = require("cmp_nvim_lsp").default_capabilities()
    vim.lsp.config("*", { capabilities = capabilities })
  end,
}
