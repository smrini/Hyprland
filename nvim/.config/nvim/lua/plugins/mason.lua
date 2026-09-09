---@type LazySpec
---Language server, formatter, and linter installer
---Manages installation of LSP servers, debuggers, and formatters

return {
	{
		"williamboman/mason.nvim",
		build = ":MasonUpdate",
		opts = {
			ui = {
				icons = {
					package_installed = "✓",
					package_pending = "➜",
					package_uninstalled = "✗",
				},
			},
		},
	},
	{
		"williamboman/mason-lspconfig.nvim",
		dependencies = { "williamboman/mason.nvim" },
		opts = {
			ensure_installed = {
				"ts_ls",
				"vue_ls",
				"html",
				"cssls",
				"tailwindcss",
				"emmet_ls",
				"intelephense",
				"jdtls",
				"lua_ls",
				"bashls",
				"jsonls",
				"dockerls",
				"docker_compose_language_service",
				"sqlls",
			},
			automatic_enable = false,
		},
	},
}
