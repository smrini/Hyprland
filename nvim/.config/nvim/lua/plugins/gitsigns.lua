---@type LazySpec
---Git diff indicators and operations
---Shows changed lines, hunks, and blame information

return {
	"lewis6991/gitsigns.nvim",
	event = { "BufReadPre", "BufNewFile" },
	opts = {
		signs = {
			add = { text = "┃" },
			change = { text = "┃" },
			delete = { text = "_" },
			topdelete = { text = "‾" },
			changedelete = { text = "~" },
			untracked = { text = "┆" },
		},
		signs_staged = {
			add = { text = "┃" },
			change = { text = "┃" },
			delete = { text = "_" },
			topdelete = { text = "‾" },
			changedelete = { text = "~" },
		},
		signs_staged_enable = true,
		current_line_blame = false,
		current_line_blame_opts = {
			virt_text = true,
			virt_text_pos = "eol",
			delay = 800,
		},
		on_attach = function(bufnr)
			local gs = require("gitsigns")
			local map = vim.keymap.set

			local function opts(desc)
				return { buffer = bufnr, silent = true, desc = desc }
			end

			-- Navigation
			map("n", "]h", function()
				if vim.wo.diff then
					vim.cmd.normal({ "]c", bang = true })
				else
					gs.nav_hunk("next")
				end
			end, opts("Next hunk"))

			map("n", "[h", function()
				if vim.wo.diff then
					vim.cmd.normal({ "[c", bang = true })
				else
					gs.nav_hunk("prev")
				end
			end, opts("Prev hunk"))

			-- Staging and resetting
			map("n", "<leader>hs", gs.stage_hunk, opts("Stage hunk"))
			map("n", "<leader>hr", gs.reset_hunk, opts("Reset hunk"))
			map("n", "<leader>hS", gs.stage_buffer, opts("Stage buffer"))
			map("n", "<leader>hR", gs.reset_buffer, opts("Reset buffer"))
			map("n", "<leader>hu", gs.undo_stage_hunk, opts("Undo stage hunk"))

			-- Stage/reset in visual mode (only selected lines)
			map("v", "<leader>hs", function()
				gs.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
			end, opts("Stage selected lines"))

			map("v", "<leader>hr", function()
				gs.reset_hunk({ vim.fn.line("."), vim.fn.line("v") })
			end, opts("Reset selected lines"))

			-- Inspection
			map("n", "<leader>hp", gs.preview_hunk, opts("Preview hunk"))
			map("n", "<leader>hb", gs.blame_line, opts("Blame line"))
			map("n", "<leader>hB", function()
				gs.blame_line({ full = true })
			end, opts("Blame line (full)"))
			map("n", "<leader>hd", gs.diffthis, opts("Diff this"))
			map("n", "<leader>hD", function()
				gs.diffthis("~")
			end, opts("Diff against last commit"))

			-- Toggle inline blame
			map("n", "<leader>tb", gs.toggle_current_line_blame, opts("Toggle line blame"))

			-- Text objects: select a hunk as a motion target
			map({ "o", "x" }, "ih", ":<C-U>Gitsigns select_hunk<CR>", opts("Select hunk"))
		end,
	},
}
