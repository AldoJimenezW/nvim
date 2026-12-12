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
