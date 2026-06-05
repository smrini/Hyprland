---@class Utils
---Utility functions for common patterns
local M = {}

---Safely require a module with error handling
---@param module string: Module name to require
---@return any: Module or nil if failed
function M.safe_require(module)
	local ok, result = pcall(require, module)
	if not ok then
		vim.notify("Failed to load " .. module .. ": " .. tostring(result), vim.log.levels.ERROR)
		return nil
	end
	return result
end

---Merge two option tables (used in keymaps and plugin configs)
---@param base table: Base options table
---@param overrides table: Options to override/add
---@return table: Merged table
function M.merge_opts(base, overrides)
	return vim.tbl_extend("force", base, overrides)
end

---Check if a command exists in Neovim
---@param cmd string: Command name
---@return boolean: True if command exists
function M.cmd_exists(cmd)
	return vim.fn.exists(":" .. cmd) == 2
end

---Try to start treesitter with error handling
---@param buf number: Buffer number
---@param notify boolean: Whether to show notifications
function M.safe_treesitter_start(buf, notify)
	notify = notify == nil and true or notify
	local ok, err = pcall(vim.treesitter.start, buf)
	if not ok and notify then
		vim.notify("Treesitter failed for buffer: " .. tostring(err), vim.log.levels.DEBUG)
	end
	return ok
end

---Map a key with consistent formatting
---@param mode string|table: Mode(s) (n, i, v, etc)
---@param lhs string: Left-hand side (key)
---@param rhs string|function: Right-hand side (command or function)
---@param desc string: Description for which-key
---@param opts table: Additional options
function M.map(mode, lhs, rhs, desc, opts)
	opts = opts or {}
	opts.desc = desc
	vim.keymap.set(mode, lhs, rhs, opts)
end

---Notify user with consistent formatting
---@param msg string: Message to show
---@param level number: vim.log.levels.INFO|WARN|ERROR|DEBUG
---@param title string: Optional title
function M.notify(msg, level, title)
	level = level or vim.log.levels.INFO
	title = title or "Nvim"
	vim.notify(msg, level, { title = title })
end

return M
