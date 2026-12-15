local map = vim.keymap.set

-- Snacks words
map("n", "]]", function()
	Snacks.words.jump(vim.v.count1)
end, { desc = "Next reference" })
map("n", "[[", function()
	Snacks.words.jump(-vim.v.count1)
end, { desc = "Previous reference" })

-- Snacks picker
map("n", ";f", function()
	Snacks.picker.files({ hidden = true })
end, { desc = "Find files" })
map("n", ";r", function()
	Snacks.picker.grep({ hidden = true })
end, { desc = "Live grep" })
map("n", ";;", function()
	Snacks.picker.resume()
end, { desc = "Resume last picker" })
map("n", "\\\\", function()
	Snacks.picker.buffers({ jump = { reuse_win = true } })
end, { desc = "Buffers" })
map("n", ";e", function()
	Snacks.picker.diagnostics()
end, { desc = "Diagnostics" })
map("n", ";n", function()
	Snacks.picker.notifications()
end, { desc = "Notification history" })
map("n", ";h", function()
	Snacks.picker.git_diff()
end, { desc = "Git hunks" })

-- Oil
map("n", "sf", function()
	require("oil").open_float(nil, { preview = {} })
end, { desc = "File explorer" })
vim.api.nvim_create_autocmd("FileType", {
	group = vim.api.nvim_create_augroup("aldojimenezw.keymaps.oil", { clear = true }),
	pattern = "oil",
	desc = "Oil buffer keymaps",
	callback = function(args)
		local oil = require("oil")
		map("n", "h", oil.open, { buffer = args.buf, desc = "Parent directory" })
		map("n", "q", oil.close, { buffer = args.buf, desc = "Close oil" })
	end,
})

-- LSP

--- TypeScript: skip the .d.ts and go to the real source. Other languages: implementation.
local function goto_source_definition()
	local client = vim.lsp.get_clients({ bufnr = 0, name = "vtsls" })[1]
	if not client then
		return Snacks.picker.lsp_implementations()
	end
	local params = vim.lsp.util.make_position_params(0, client.offset_encoding)
	client:exec_cmd({
		title = "Go to source definition",
		command = "typescript.goToSourceDefinition",
		arguments = { params.textDocument.uri, params.position },
	}, { bufnr = 0 }, function(err, result)
		if err then
			return vim.notify(err.message, vim.log.levels.ERROR)
		end
		if not result or vim.tbl_isempty(result) then
			return vim.notify("No source definition found", vim.log.levels.WARN)
		end
		if #result == 1 then
			return vim.lsp.util.show_document(result[1], client.offset_encoding, { focus = true })
		end
		vim.fn.setqflist({}, " ", {
			title = "Source definitions",
			items = vim.lsp.util.locations_to_items(result, client.offset_encoding),
		})
		Snacks.picker.qflist()
	end)
end

vim.api.nvim_create_autocmd("LspAttach", {
	group = vim.api.nvim_create_augroup("aldojimenezw.keymaps.lsp", { clear = true }),
	desc = "LSP keymaps",
	callback = function(args)
		local function bmap(mode, lhs, rhs, desc)
			-- nowait: buffer-local maps win over Neovim's default gr* maps without a delay.
			map(mode, lhs, rhs, { buffer = args.buf, desc = desc, nowait = true })
		end
		bmap("n", "gd", function()
			Snacks.picker.lsp_definitions()
		end, "Go to definition")
		bmap("n", "gD", function()
			Snacks.picker.lsp_declarations()
		end, "Go to declaration")
		bmap("n", "gy", function()
			Snacks.picker.lsp_type_definitions()
		end, "Go to type definition")
		bmap("n", "gr", function()
			Snacks.picker.lsp_references()
		end, "References")
		bmap("n", "gI", goto_source_definition, "Go to source definition / implementation")
		bmap("n", ";c", function()
			Snacks.picker.lsp_incoming_calls()
		end, "Incoming calls")
		bmap("n", "K", vim.lsp.buf.hover, "Hover docs")
		bmap("n", "gK", vim.lsp.buf.signature_help, "Signature help")
		bmap("i", "<C-k>", vim.lsp.buf.signature_help, "Signature help")
		bmap("n", "<C-j>", function()
			vim.diagnostic.jump({ count = 1, float = true })
		end, "Next diagnostic")
		bmap({ "n", "x" }, "<leader>ca", vim.lsp.buf.code_action, "Code actions")
		bmap("n", "<leader>cr", vim.lsp.buf.rename, "Rename symbol")
		bmap("n", "<leader>cR", function()
			Snacks.rename.rename_file()
		end, "Rename file")
		bmap("n", "<leader>cl", "<cmd>checkhealth vim.lsp<CR>", "LSP info")
	end,
})

-- Formatting works without a language server, so it's global.
map({ "n", "x" }, "<leader>f", function()
	require("conform").format({ lsp_format = "fallback" })
end, { desc = "Format" })

-- Git

--- Open the file as of the commit that last touched the cursor line, in a new tab.
local function open_line_commit()
	local file = vim.api.nvim_buf_get_name(0)
	local lnum = vim.api.nvim_win_get_cursor(0)[1]
	local out = vim.system(
		{ "git", "blame", "--porcelain", "-L", lnum .. "," .. lnum, "--", vim.fs.basename(file) },
		{ cwd = vim.fs.dirname(file), text = true }
	):wait()
	if out.code ~= 0 then
		return vim.notify(vim.trim(out.stderr), vim.log.levels.ERROR)
	end
	local sha, orig_lnum = out.stdout:match("^(%x+) (%d+)")
	if not sha or sha:match("^0+$") then
		return vim.notify("Line is not committed yet", vim.log.levels.WARN)
	end
	-- Path at that commit, relative to the repo root (handles renames).
	local path = out.stdout:match("\nfilename ([^\n]+)")
	require("gitsigns").show(sha .. ":" .. path, { open = "tabnew" }, function(err)
		if err then
			return vim.notify(err, vim.log.levels.ERROR)
		end
		vim.schedule(function()
			pcall(vim.api.nvim_win_set_cursor, 0, { tonumber(orig_lnum), 0 })
		end)
	end)
end

map("n", "<leader>gb", function()
	require("gitsigns").blame_line({ full = true })
end, { desc = "Blame line" })
map("n", "<leader>gB", function()
	require("gitsigns").blame()
end, { desc = "Blame buffer" })
map("n", "<leader>go", open_line_commit, { desc = "Open file at line's last commit" })
map("n", "<leader>gs", function()
	local gs = require("gitsigns")
	-- Hunks are unstaged changes; with none left, unstage the buffer instead.
	if #(gs.get_hunks() or {}) > 0 then
		gs.stage_buffer()
	else
		gs.reset_buffer_index()
	end
end, { desc = "Stage / unstage buffer" })
map("n", "<leader>gh", function()
	require("gitsigns").stage_hunk()
end, { desc = "Stage / unstage hunk" })

-- Diff overlay
map("n", "<leader>gd", function()
	MiniDiff.toggle_overlay()
end, { desc = "Toggle diff overlay" })
map("n", "]c", function()
	-- Keep the built-in ]c in diff mode.
	if vim.wo.diff then
		return vim.cmd.normal({ vim.v.count1 .. "]c", bang = true })
	end
	MiniDiff.goto_hunk("next", { n_times = vim.v.count1 })
end, { desc = "Next hunk" })
map("n", "[c", function()
	if vim.wo.diff then
		return vim.cmd.normal({ vim.v.count1 .. "[c", bang = true })
	end
	MiniDiff.goto_hunk("prev", { n_times = vim.v.count1 })
end, { desc = "Previous hunk" })

-- Diff view (codediff)
map("n", "<leader>dv", function()
	-- In a codediff tab, close it the way its own `q` does; otherwise open it.
	if require("codediff").get_session() then
		require("codediff.ui.lifecycle").close()
	else
		vim.cmd("CodeDiff")
	end
end, { desc = "Toggle diff view" })
map("n", "<leader>dh", "<cmd>CodeDiff history %<CR>", { desc = "File history" })
map("n", "<leader>dH", "<cmd>CodeDiff history<CR>", { desc = "Repo history" })

-- Lazygit: remember the window so lazygit's `e` opens the file there (~/.config/lazygit/config.yml).
map("n", ";g", function()
	vim.g.lazygit_origin_win = vim.api.nvim_get_current_win()
	Snacks.lazygit()
end, { desc = "Lazygit" })
