local M = {}

-- Nord palette.
local nord1 = "#3B4252"
local nord4 = "#D8DEE9"
local yellow = "#EBCB8B"

-- Lower-right and lower-left triangles: each tab is a trapezoid, wider at the bottom.
local sep_left = "\u{E0BA}"
local sep_right = "\u{E0B8}"
local pad = "   "
local max_len = 20
local cut_len = 17

local function set_highlights()
	local hl = vim.api.nvim_set_hl
	hl(0, "TabLineActive", { fg = nord1, bg = yellow, bold = true })
	hl(0, "TabLineActiveSep", { fg = yellow })
	hl(0, "TabLineInactive", { fg = nord4, bg = nord1 })
	hl(0, "TabLineInactiveSep", { fg = nord1 })
	hl(0, "TabLineFill", {})
end

set_highlights()
vim.api.nvim_create_autocmd("ColorScheme", {
	group = vim.api.nvim_create_augroup("aldojimenezw.tabline", { clear = true }),
	desc = "Reapply tabline highlights",
	callback = set_highlights,
})

--- Label for a tab: its active window's file name, with icon and unsaved marker.
---@param tab integer
---@return string
local function label(tab)
	local buf = vim.api.nvim_win_get_buf(vim.api.nvim_tabpage_get_win(tab))
	local name = vim.api.nvim_buf_get_name(buf)
	local modified = vim.bo[buf].modified and "[+] " or ""

	if vim.bo[buf].buftype == "terminal" then
		return modified .. "[Terminal]"
	end
	if name == "" then
		return modified .. "[No Name]"
	end
	if vim.bo[buf].filetype == "oil" then
		-- oil:///home/me/foo/ -> ~/foo, cut from the left when long.
		local dir = vim.fn.fnamemodify(name:gsub("^oil://", ""):gsub("(.)/$", "%1"), ":~")
		if vim.fn.strchars(dir) > max_len then
			dir = "..." .. vim.fn.strcharpart(dir, vim.fn.strchars(dir) - cut_len)
		end
		return modified .. dir
	end

	local fname = vim.fn.fnamemodify(name, ":t")
	local icon = _G.MiniIcons and (MiniIcons.get("file", fname)) .. " " or ""
	if vim.fn.strchars(fname) > max_len then
		fname = vim.fn.strcharpart(fname, 0, cut_len) .. "..."
	end
	return modified .. icon .. fname
end

--- Render the tabline; used as `%!v:lua.aldojimenezw.tabline.render()`.
---@return string
function M.render()
	local current = vim.api.nvim_get_current_tabpage()
	local parts = {}
	for _, tab in ipairs(vim.api.nvim_list_tabpages()) do
		local group = tab == current and "TabLineActive" or "TabLineInactive"
		local text = label(tab):gsub("%%", "%%%%")
		table.insert(
			parts,
			("%%#%sSep#%s%%#%s#%s%s%s%%#%sSep#%s"):format(group, sep_left, group, pad, text, pad, group, sep_right)
		)
	end
	return table.concat(parts) .. "%#TabLineFill#"
end

return M
