require("mini.icons").setup()
-- Plugins that expect nvim-web-devicons get their icons from mini.icons.
MiniIcons.mock_nvim_web_devicons()

--- Project root name, only when it differs from cwd.
local function root_name()
	local root = aldojimenezw.editor.root()
	if root == vim.fn.getcwd() then
		return ""
	end
	return "󱉭 " .. vim.fs.basename(root)
end

--- File path relative to the project root, keeping the last 3 parts.
local function pretty_path()
	local name = vim.api.nvim_buf_get_name(0)
	if name == "" then
		return ""
	end
	local path = vim.fs.relpath(aldojimenezw.editor.root(), name) or vim.fn.fnamemodify(name, ":~")
	local parts = vim.split(path, "/", { plain = true })
	if #parts > 3 then
		path = "…/" .. table.concat(parts, "/", #parts - 2)
	end
	return path
end

--- Register being recorded into, shown since the command line is hidden.
local function recording()
	local reg = vim.fn.reg_recording()
	return reg ~= "" and "recording @" .. reg or ""
end

require("lualine").setup({
	options = {
		theme = "auto",
		globalstatus = true,
		refresh = {
			events = {
				"WinEnter",
				"BufEnter",
				"BufWritePost",
				"SessionLoadPost",
				"FileChangedShellPost",
				"VimResized",
				"Filetype",
				"CursorMoved",
				"CursorMovedI",
				"ModeChanged",
				"RecordingEnter",
				"RecordingLeave",
			},
		},
	},
	sections = {
		lualine_a = { "mode" },
		lualine_b = { "branch" },
		lualine_c = {
			root_name,
			{ "filetype", icon_only = true, separator = "", padding = { left = 1, right = 0 } },
			pretty_path,
		},
		lualine_x = { recording, "diagnostics", "diff" },
		lualine_y = { "progress" },
		lualine_z = { "location" },
	},
})

require("incline").setup({
	window = {
		placement = { horizontal = "right", vertical = "top" },
	},
	hide = {
		cursorline = "focused_win",
	},
	render = function(props)
		local name = vim.api.nvim_buf_get_name(props.buf)
		local fname = name ~= "" and vim.fs.basename(name) or "[No Name]"
		local icon, icon_hl = MiniIcons.get("file", fname)
		return {
			{ icon, group = icon_hl },
			" ",
			fname,
			vim.bo[props.buf].modified and " [+]" or "",
		}
	end,
})

require("tiny-cmdline").setup({
	position = { x = "50%", y = "20%" },
	-- Align blink.cmp's cmdline menu with the floating cmdline.
	on_reposition = require("tiny-cmdline").adapters.blink,
})
