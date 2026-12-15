local M = {}

--- Delete every listed buffer that no window shows, skipping unsaved ones.
function M.close_hidden_buffers()
	local closed = 0
	for _, info in ipairs(vim.fn.getbufinfo({ buflisted = 1 })) do
		if #info.windows == 0 and info.changed == 0 then
			if pcall(vim.cmd.bdelete, info.bufnr) then
				closed = closed + 1
			end
		end
	end
	vim.notify(("Closed %d hidden buffer%s"):format(closed, closed == 1 and "" or "s"))
end

local root_markers = { ".git", "lua", "package.json", "Makefile", "Cargo.toml", "go.mod", "pyproject.toml" }

--- Project root of a buffer: the nearest folder upward holding a root marker, else cwd.
---@param buf? integer
---@return string
function M.root(buf)
	return vim.fs.root(buf or 0, root_markers) or vim.fn.getcwd()
end

--- Copy the current file's path with `#L<line>` to the clipboard, for pointing an agent at a line.
---@param absolute? boolean Absolute path instead of relative to cwd.
function M.copy_path(absolute)
	local name = vim.api.nvim_buf_get_name(0)
	if name == "" then
		return vim.notify("Buffer has no file", vim.log.levels.WARN)
	end
	local path = absolute and vim.fs.normalize(vim.fn.fnamemodify(name, ":p"))
		or vim.fs.relpath(vim.fn.getcwd(), name)
		or vim.fn.fnamemodify(name, ":~")
	local text = ("%s#L%d"):format(path, vim.api.nvim_win_get_cursor(0)[1])
	vim.fn.setreg("+", text)
	vim.notify("Copied " .. text)
end

return M
