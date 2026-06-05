---@type LazySpec
---Toggleable terminal windows
---Quick access to terminal without leaving editor
return {
	"akinsho/toggleterm.nvim",
	version = "*",
	keys = {
		{ "<leader>tt", "<cmd>ToggleTerm direction=float<cr>", desc = "Float terminal" },
		{ "<leader>th", "<cmd>ToggleTerm direction=horizontal<cr>", desc = "Horizontal terminal" },
		{ "<leader>tv", "<cmd>ToggleTerm direction=vertical<cr>", desc = "Vertical terminal" },
	},
	config = function()
		require("toggleterm").setup({
			size = function(term)
				if term.direction == "horizontal" then
					return 15
				elseif term.direction == "vertical" then
					return math.floor(vim.o.columns * 0.4)
				end
			end,
			open_mapping = [[<C-\>]],
			hide_numbers = true,
			shade_terminals = false,
			start_in_insert = true,
			insert_mappings = true,
			persist_size = true,
			direction = "float",
			close_on_exit = true,
			float_opts = {
				border = "curved",
				winblend = 7,
			},
		})

		-- Terminal navigation: escape terminal mode and move between windows
		local function set_terminal_keymaps()
			local opts = { buffer = 0, silent = true }
			-- Exit terminal and close it on <Esc>
			vim.keymap.set("t", "<esc>", [[<C-\><C-n><CR>]], opts)
			vim.keymap.set("t", "<C-h>", [[<Cmd>wincmd h<CR>]], opts)
			vim.keymap.set("t", "<C-j>", [[<Cmd>wincmd j<CR>]], opts)
			vim.keymap.set("t", "<C-k>", [[<Cmd>wincmd k<CR>]], opts)
			vim.keymap.set("t", "<C-l>", [[<Cmd>wincmd l<CR>]], opts)
		end

		vim.api.nvim_create_autocmd("TermOpen", {
			pattern = "term://*toggleterm#*",
			callback = set_terminal_keymaps,
		})

		-- Lazygit dedicated floating terminal
		local Terminal = require("toggleterm.terminal").Terminal
		local lazygit = Terminal:new({
			cmd = "lazygit",
			dir = "git_dir",
			direction = "float",
			float_opts = {
				border = "curved",
			},
			on_open = function(term)
				vim.cmd("startinsert!")
				vim.keymap.set("n", "q", function()
					term:toggle()
				end, { buffer = term.bufnr, silent = true })
			end,
			on_close = function()
				vim.cmd("startinsert!")
			end,
			count = 99,
		})

		vim.keymap.set("n", "<leader>gg", function()
			lazygit:toggle()
		end, { silent = true, desc = "Lazygit" })
	end,
}
