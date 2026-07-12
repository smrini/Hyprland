---@type LazySpec
---Treesitter syntax highlighting, indentation, and text-objects
---Provides incremental parsing for accurate syntax highlighting and code navigation

return {
	{
		"nvim-treesitter/nvim-treesitter",
		branch = "main",
		lazy = false,
		build = ":TSUpdate",
		config = function()
			-- Disable legacy syntax engine in favor of treesitter
			vim.cmd("syntax off")

			require("nvim-treesitter").setup({
				highlight = {
					enable = true,
					additional_vim_regex_highlighting = false,
				},
				indent = {
					enable = true,
				},
			})

			-- List of parsers to ensure are installed
			local parsers = {
				"lua",
				"vim",
				"vimdoc",
				"javascript",
				"typescript",
				"tsx",
				"html",
				"css",
				"json",
				"php",
				"java",
				"bash",
				"zsh",
				"dockerfile",
				"sql",
				"toml",
				"markdown",
				"markdown_inline",
				"regex",
				"rasi",
        "vue"
			}

			-- Ensure all parsers are installed
			for _, lang in ipairs(parsers) do
				local ok = pcall(vim.treesitter.language.inspect, lang)
				if not ok then
					vim.notify("Installing parser: " .. lang, vim.log.levels.INFO)
					vim.cmd("TSInstall " .. lang)
				end
			end

			-- Treesitter highlighting autocommand is set up by config/autocmds/treesitter.lua
			-- which loads as part of the main config initialization
		end,
	},
}
