---Per-server LSP configuration
---Customize settings for specific language servers
local M = {}

---Configure Lua LSP (for editing Neovim config)
---@param on_attach function: on_attach handler
---@param capabilities table: LSP capabilities
function M.lua_ls(on_attach, capabilities)
	return {
		on_attach = on_attach,
		capabilities = capabilities,
		settings = {
			Lua = {
				runtime = { version = "LuaJIT" },
				workspace = {
					checkThirdParty = false,
					library = vim.api.nvim_get_runtime_file("", true),
				},
				diagnostics = {
					globals = { "vim" },
				},
				telemetry = { enable = false },
			},
		},
	}
end

---Configure Emmet (HTML/JSX expansion)
---@param on_attach function: on_attach handler
---@param capabilities table: LSP capabilities
function M.emmet_ls(on_attach, capabilities)
	return {
		on_attach = on_attach,
		capabilities = capabilities,
		filetypes = {
			"html",
			"css",
			"scss",
			"javascript",
			"javascriptreact",
			"typescript",
			"typescriptreact",
			"php",
		},
	}
end

---Configure TypeScript Language Server with Vue support (Hybrid Mode)
---@param on_attach function: on_attach handler
---@param capabilities table: LSP capabilities
function M.ts_ls(on_attach, capabilities)
	return {
		on_attach = on_attach,
		capabilities = capabilities,
		init_options = {
			plugins = {
				{
					name = "@vue/typescript-plugin",
					location = vim.fn.stdpath("data")
						.. "/mason/packages/vue-language-server/node_modules/@vue/language-server",
					languages = { "vue" },
				},
			},
		},
		filetypes = {
			"javascript",
			"typescript",
			"vue",
		},
	}
end

---Configure Vue Language Server for Vue 3 and Nuxt 4 development
---@param on_attach function: on_attach handler
---@param capabilities table: LSP capabilities
function M.vue_ls(on_attach, capabilities)
	return {
		on_attach = on_attach,
		capabilities = capabilities,
		filetypes = {
			"vue",
		},
		init_options = {
			vue = {
				hybridMode = true,
			},
		},
	}
end
---Get basic server config (used for most servers)
---@param on_attach function: on_attach handler
---@param capabilities table: LSP capabilities
function M.basic(on_attach, capabilities)
	return {
		on_attach = on_attach,
		capabilities = capabilities,
	}
end

return M
