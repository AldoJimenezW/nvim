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

return M
