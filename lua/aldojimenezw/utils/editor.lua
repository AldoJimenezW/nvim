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

local short_lang = {
	typescriptreact = "tsx",
	javascriptreact = "jsx",
	typescript = "ts",
	javascript = "js",
}

--- Copy the Visual selection as a Markdown code block with Inkdrop-style
--- `filename="..."` and `line=...` attributes.
function M.copy_code_block()
	local mode = vim.fn.mode()
	local vpos, cpos = vim.fn.getpos("v"), vim.fn.getpos(".")
	local lines = vim.fn.getregion(vpos, cpos, { type = mode })
	local start_line = math.min(vpos[2], cpos[2])
	vim.api.nvim_feedkeys(vim.keycode("<Esc>"), "n", false)

	local name = vim.api.nvim_buf_get_name(0)
	local file = name ~= "" and (vim.fs.relpath(vim.fn.getcwd(), name) or vim.fn.fnamemodify(name, ":~")) or "[No Name]"
	local lang = short_lang[vim.bo.filetype] or vim.bo.filetype
	local text = ('```%s filename="%s" line=%d\n%s\n```'):format(lang, file, start_line, table.concat(lines, "\n"))
	vim.fn.setreg("+", text)
	vim.notify(("Copied %d line%s from %s#L%d"):format(#lines, #lines == 1 and "" or "s", file, start_line))
end

--- Open the project's package.json (nearest one upward) in a centered 80% float.
function M.open_package_json()
	local start = vim.api.nvim_buf_get_name(0)
	start = start ~= "" and vim.fs.dirname(start) or vim.fn.getcwd()
	local path = vim.fs.find("package.json", { path = start, upward = true })[1]
	if not path then
		return vim.notify("No package.json found", vim.log.levels.WARN)
	end
	local buf = vim.fn.bufadd(path)
	vim.bo[buf].buflisted = true
	local width = math.floor(vim.o.columns * 0.8)
	local height = math.floor(vim.o.lines * 0.8)
	vim.api.nvim_open_win(buf, true, {
		relative = "editor",
		width = width,
		height = height,
		col = math.floor((vim.o.columns - width) / 2),
		row = math.floor((vim.o.lines - height) / 2),
		title = " " .. vim.fn.fnamemodify(path, ":~:.") .. " ",
		title_pos = "center",
	})
end

return M
