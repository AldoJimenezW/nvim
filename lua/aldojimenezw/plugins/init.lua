vim.pack.add({
	"https://github.com/gbprod/nord.nvim",
	"https://github.com/nvim-mini/mini.icons",
	"https://github.com/nvim-lualine/lualine.nvim",
	"https://github.com/b0o/incline.nvim",
	"https://github.com/folke/snacks.nvim",
	"https://github.com/stevearc/oil.nvim",
	"https://github.com/rachartier/tiny-cmdline.nvim",
})

require("aldojimenezw.plugins.colorscheme")
require("aldojimenezw.plugins.snacks")
require("aldojimenezw.plugins.ui")
require("aldojimenezw.plugins.navigation")

require("aldojimenezw.plugins.keymaps")
