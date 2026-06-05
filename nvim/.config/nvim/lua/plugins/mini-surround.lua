---@type LazySpec
---Surround text with brackets, quotes, tags
---Add, delete, and replace surrounding characters

return {
	"nvim-mini/mini.surround",
	event = { "BufReadPost", "BufNewFile" },
	opts = {
		mappings = {
			add = "gsa", -- add surrounding
			delete = "gsd", -- delete surrounding
			replace = "gsr", -- replace surrounding
			find = "gsf", -- find surrounding (right)
			find_left = "gsF", -- find surrounding (left)
			highlight = "gsh", -- highlight surrounding
			update_n_lines = "gsn", -- update search range
		},
		n_lines = 20,
		respect_selection_type = true,
	},
}
