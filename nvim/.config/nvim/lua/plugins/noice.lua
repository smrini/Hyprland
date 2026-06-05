---@type LazySpec
---Message and notification UI improvements
---Enhanced command line and message display
return {
	"folke/noice.nvim",
	event = "VeryLazy",
	dependencies = {
		"MunifTanjim/nui.nvim",
		"rcarriga/nvim-notify",
	},
	opts = {
		cmdline = {
			enabled = true,
			view = "cmdline_popup",
			format = {
				cmdline = { icon = ">" },
				search_down = { icon = " " },
				search_up = { icon = " " },
				filter = { icon = "$" },
				lua = { icon = "" },
				help = { icon = "?" },
			},
		},
		messages = {
			enabled = true,
			view = "notify",
			view_error = "notify",
			view_warn = "notify",
			view_history = "messages",
		},
		popupmenu = {
			enabled = true,
			backend = "nui",
		},
		notify = {
			enabled = true,
			view = "notify",
		},
		lsp = {
			progress = {
				enabled = true,
				throttle = 1000 / 30,
			},
			hover = {
				enabled = true,
			},
			signature = {
				enabled = true,
				auto_open = {
					enabled = true,
					trigger = true,
					luasnip = true,
					throttle = 50,
				},
			},
			message = {
				enabled = true,
				view = "notify",
			},
		},
		routes = {
			-- Send "written" messages to the mini view (bottom right, less intrusive)
			{
				filter = {
					event = "msg_show",
					kind = "",
					find = "written",
				},
				opts = { skip = true },
			},
			-- Skip search count messages ("1/34")
			{
				filter = {
					event = "msg_show",
					kind = "search_count",
				},
				opts = { skip = true },
			},
		},
		presets = {
			bottom_search = false, -- keep search bar at top as a popup
			command_palette = true, -- position cmdline and popupmenu together
			long_message_to_split = true, -- long messages go to a split instead of a popup
			inc_rename = false,
			lsp_doc_border = true, -- add a border to LSP hover docs
		},
	},
	keys = {
		{ "<leader>nl", "<cmd>Noice last<cr>", desc = "Noice: last message" },
		{ "<leader>nh", "<cmd>Noice history<cr>", desc = "Noice: message history" },
		{ "<leader>nd", "<cmd>Noice dismiss<cr>", desc = "Noice: dismiss notifications" },
	},
}
