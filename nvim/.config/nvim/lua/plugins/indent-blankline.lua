---@type LazySpec
---Indent guide display
---Vertical lines showing indentation levels

return {
	"lukas-reineke/indent-blankline.nvim",
	main = "ibl",
	event = { "BufReadPost", "BufNewFile" },
	opts = {
		indent = {
			char = "│",
			tab_char = "│",
		},
		scope = {
			enabled = true,
			show_start = true,
			show_end = false,
		},
		exclude = {
			filetypes = {
				"help",
				"dashboard",
				"NvimTree",
				"lazy",
				"mason",
				"notify",
				"toggleterm",
				"TelescopePrompt",
			},
		},
	},
}
