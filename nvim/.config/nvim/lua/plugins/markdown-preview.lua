---@type LazySpec
---Preview markdown files in browser
---Pure Lua, zero npm dependencies — maintained fork of the now-unmaintained
---iamcco/markdown-preview.nvim. Also renders Mermaid diagrams and KaTeX math.

return {
	"selimacerbas/markdown-preview.nvim",
	dependencies = { "selimacerbas/live-server.nvim" },
	ft = { "markdown" },
	cmd = {
		"MarkdownPreview",
		"MarkdownPreviewStop",
		"MarkdownPreviewRefresh",
	},
	keys = {
		{ "<leader>mp", "<cmd>MarkdownPreview<cr>", ft = "markdown", desc = "Markdown preview: start" },
		{ "<leader>mS", "<cmd>MarkdownPreviewStop<cr>", ft = "markdown", desc = "Markdown preview: stop" },
		{ "<leader>mr", "<cmd>MarkdownPreviewRefresh<cr>", ft = "markdown", desc = "Markdown preview: refresh" },
	},
	opts = {
		instance_mode = "takeover", -- one shared browser tab; use "multi" for one tab per instance
		port = 0,
		open_browser = true,
		default_theme = "dark",
		debounce_ms = 300,
	},
	config = function(_, opts)
		require("markdown_preview").setup(opts)
	end,
}
