vim.g.mapleader = " "
vim.g.maplocalleader = " "

vim.o.mouse = ""

-- Scheduled so loading the clipboard provider doesn't slow down startup.
vim.schedule(function()
	vim.o.clipboard = "unnamedplus"
end)

vim.o.tabstop = 2
vim.o.shiftwidth = 2
vim.o.softtabstop = 2
vim.o.expandtab = true
vim.o.smartindent = true

vim.opt.iskeyword:append("-")

vim.o.number = true
vim.o.relativenumber = true
vim.o.cursorline = true
vim.o.wrap = false
vim.o.scrolloff = 10
vim.o.sidescrolloff = 0
vim.o.signcolumn = "yes"
vim.o.cmdheight = 0
vim.o.laststatus = 3
vim.o.winborder = "rounded"
vim.o.pumheight = 10
vim.o.pumblend = 10
vim.o.showmatch = true
vim.o.matchtime = 2
vim.o.title = true
vim.opt.fillchars:append({ diff = "╱" })

-- Remote-plugin providers aren't used by this config.
vim.g.loaded_node_provider = 0
vim.g.loaded_perl_provider = 0
vim.g.loaded_python3_provider = 0
vim.g.loaded_ruby_provider = 0

vim.o.ignorecase = true
vim.o.smartcase = true
vim.opt.path:append("**")
vim.o.wildmode = "longest:full,full"
vim.opt.wildignore:append({ "*/node_modules/*", "*.o", "*.obj", "*.pyc", "*.class", "*.jar" })

vim.o.swapfile = false
vim.o.writebackup = false
vim.o.undofile = true
vim.o.undodir = vim.fn.stdpath("cache") .. "/undodir"
vim.fn.mkdir(vim.o.undodir, "p")

vim.o.updatetime = 300
vim.o.timeoutlen = 500
vim.o.ttimeoutlen = 0

vim.o.splitbelow = true
vim.o.splitright = true

vim.o.foldmethod = "expr"
vim.o.foldexpr = "v:lua.vim.treesitter.foldexpr()"
vim.o.foldlevel = 99

-- Experimental ui2 message UI. Enter moves expanded command output to the pager.
vim.opt.messagesopt:append({ "pager:<CR>", "timeout:5000" })
require("vim._core.ui2").enable({
	msg = {
		targets = {
			default = "msg",
			typed_cmd = "cmd",
			search_count = "cmd",
			search_cmd = "cmd",
			completion = "cmd",
			wildlist = "cmd",
			confirm = "cmd",
			emsg = "pager",
			echoerr = "pager",
			lua_error = "pager",
			rpc_error = "pager",
			list_cmd = "pager",
			verbose = "pager",
			shell_cmd = "pager",
			shell_out = "pager",
			shell_err = "pager",
			shell_ret = "pager",
			progress = "pager",
		},
		msg = { height = 0.3 },
		pager = { height = 0.5 },
	},
})

-- Custom tabline (utils/tabline.lua), shown only with 2 or more tabs.
vim.o.showtabline = 1
vim.o.tabline = "%!v:lua.aldojimenezw.tabline.render()"

-- Diagnostics
local severity = vim.diagnostic.severity
local diagnostic_icons = aldojimenezw.icons.diagnostics
vim.diagnostic.config({
	underline = true,
	update_in_insert = false,
	severity_sort = true,
	virtual_text = { source = "if_many" },
	signs = {
		text = {
			[severity.ERROR] = diagnostic_icons.ERROR,
			[severity.WARN] = diagnostic_icons.WARN,
			[severity.INFO] = diagnostic_icons.INFO,
			[severity.HINT] = diagnostic_icons.HINT,
		},
	},
})
