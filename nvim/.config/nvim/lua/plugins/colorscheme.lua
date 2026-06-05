---@type LazySpec
---Tokyonight color scheme
---Modern dark theme with moon variant

return {
	"folke/tokyonight.nvim",
	lazy = false,
	priority = 1000,
	config = function()
		require("tokyonight").setup({
			style = "moon", -- night | storm | moon | day
			transparent = false, -- set true if you want a transparent background
			terminal_colors = true, -- applies the theme to kitty's terminal colors too
			styles = {
				comments = { italic = true },
				keywords = { italic = true },
				functions = {},
				variables = {},
				sidebars = "dark", -- nvim-tree and similar sidebars use a darker shade
				floats = "dark", -- floating windows (LSP hover, diagnostics) use a darker shade
			},
			on_highlights = function(hl, c)
				-- Make the current line number more visible
				hl.CursorLineNr = { fg = c.orange, bold = true }
				-- Thinner indent guides (used in Step 4)
				hl.IblIndent = { fg = c.dark3 }
				hl.IblScope = { fg = c.blue2 }
			end,
		})
		vim.cmd.colorscheme("tokyonight")
	end,
}
