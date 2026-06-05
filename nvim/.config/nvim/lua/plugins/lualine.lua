---@type LazySpec
---Customizable statusline and tabline
---Displays git status, diagnostics, and mode information
return {
	"nvim-lualine/lualine.nvim",
	dependencies = { "nvim-tree/nvim-web-devicons" },
	event = "VeryLazy",
	opts = {
		options = {
			theme = "tokyonight",
			component_separators = { left = "", right = "" },
			section_separators = { left = "", right = "" },
			disabled_filetypes = {
				statusline = { "NvimTree", "lazy", "mason" },
			},
			globalstatus = true,
		},
		sections = {
			lualine_a = { "mode" },
			lualine_b = {
				"branch",
				{
					"diff",
					symbols = { added = " ", modified = " ", removed = " " },
				},
				{
					"diagnostics",
					sources = { "nvim_lsp" },
					symbols = { error = " ", warn = " ", info = " ", hint = " " },
				},
			},
			lualine_c = {
				{
					"filename",
					path = 1, -- 0=filename only, 1=relative path, 2=absolute path
					symbols = {
						modified = "  ",
						readonly = "  ",
						unnamed = " [No Name]",
					},
				},
			},
			lualine_x = { "filetype" },
			lualine_y = { "progress" },
			lualine_z = { "location" },
		},
		inactive_sections = {
			lualine_c = { { "filename", path = 1 } },
			lualine_x = { "location" },
		},
		extensions = { "nvim-tree", "lazy" },
	},
}
