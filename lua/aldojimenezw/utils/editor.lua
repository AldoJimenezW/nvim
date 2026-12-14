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

return M
