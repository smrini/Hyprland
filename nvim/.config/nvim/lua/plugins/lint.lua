---@type LazySpec
---Linting and diagnostics integration
---Runs linters asynchronously on file changes

return {
	"mfussenegger/nvim-lint",
	event = { "BufReadPre", "BufWritePost" },
	config = function()
		local lint = require("lint")

		lint.linters_by_ft = {
			javascript = { "eslint_d" },
			javascriptreact = { "eslint_d" },
			typescript = { "eslint_d" },
			typescriptreact = { "eslint_d" },
			sh = { "shellcheck" },
			bash = { "shellcheck" },
		}

		-- Run linters automatically after saving and when entering a buffer
		vim.api.nvim_create_autocmd({ "BufWritePost", "BufReadPost", "InsertLeave" }, {
			callback = function()
				lint.try_lint()
			end,
		})
	end,
}
