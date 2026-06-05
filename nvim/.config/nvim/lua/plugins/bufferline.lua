---@type LazySpec
---Tabline showing open buffers
---Enhanced tab bar with buffer navigation

return {
	"akinsho/bufferline.nvim",
	version = "*",
	dependencies = { "nvim-tree/nvim-web-devicons" },
	event = "VeryLazy",
	keys = {
		{ "<leader>bp", "<cmd>BufferLinePick<cr>", desc = "Pick buffer" },
		{ "<leader>bc", "<cmd>BufferLinePickClose<cr>", desc = "Pick buffer to close" },
		{ "<leader>bh", "<cmd>BufferLineCloseLeft<cr>", desc = "Close buffers to the left" },
		{ "<leader>bl", "<cmd>BufferLineCloseRight<cr>", desc = "Close buffers to the right" },
		{ "[b", "<cmd>BufferLineCyclePrev<cr>", desc = "Prev buffer" },
		{ "]b", "<cmd>BufferLineCycleNext<cr>", desc = "Next buffer" },
	},
	opts = {
		options = {
			mode = "buffers",
			numbers = "none",
			close_command = "bdelete! %d",
			diagnostics = "nvim_lsp",
			diagnostics_indicator = function(_, _, diag)
				local icons = { error = " ", warning = " " }
				local ret = (diag.error and icons.error .. diag.error .. " " or "")
					.. (diag.warning and icons.warning .. diag.warning or "")
				return vim.trim(ret)
			end,
			offsets = {
				{
					filetype = "NvimTree",
					text = "File Explorer",
					text_align = "center",
					separator = true,
				},
			},
			show_buffer_close_icons = true,
			show_close_icon = false,
			separator_style = "slant",
			always_show_bufferline = true,
		},
	},
}
