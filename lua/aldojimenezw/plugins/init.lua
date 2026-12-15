-- Build hooks. Registered before vim.pack.add so they also run on install.
vim.api.nvim_create_autocmd("PackChanged", {
	group = vim.api.nvim_create_augroup("aldojimenezw.pack", { clear = true }),
	desc = "Run plugin build steps after install or update",
	callback = function(ev)
		local name, kind = ev.data.spec.name, ev.data.kind
		if name == "nvim-treesitter" and (kind == "install" or kind == "update") then
			-- Keep parsers in sync with the plugin version.
			if not ev.data.active then
				vim.cmd.packadd("nvim-treesitter")
			end
			vim.cmd("TSUpdate")
		end
	end,
})

vim.pack.add({
	"https://github.com/gbprod/nord.nvim",
	"https://github.com/nvim-mini/mini.icons",
	"https://github.com/nvim-lualine/lualine.nvim",
	"https://github.com/b0o/incline.nvim",
	"https://github.com/folke/snacks.nvim",
	"https://github.com/stevearc/oil.nvim",
	{ src = "https://github.com/nvim-treesitter/nvim-treesitter", version = "main" },
	"https://github.com/nvim-lua/plenary.nvim",
	"https://github.com/folke/todo-comments.nvim",
	"https://github.com/brenoprata10/nvim-highlight-colors",
	"https://github.com/mason-org/mason.nvim",
	"https://github.com/WhoIsSethDaniel/mason-tool-installer.nvim",
	"https://github.com/neovim/nvim-lspconfig",
	{ src = "https://github.com/saghen/blink.cmp", version = vim.version.range("^1") },
	"https://github.com/nvim-mini/mini.pairs",
	"https://github.com/stevearc/conform.nvim",
	"https://github.com/lewis6991/gitsigns.nvim",
	{ src = "https://github.com/craftzdog/mini.diff", version = "feat/grouping" },
	"https://github.com/esmuellert/codediff.nvim",
	"https://github.com/rachartier/tiny-cmdline.nvim",
})

require("aldojimenezw.plugins.colorscheme")
require("aldojimenezw.plugins.snacks")
require("aldojimenezw.plugins.ui")
require("aldojimenezw.plugins.navigation")
require("aldojimenezw.plugins.treesitter")
require("aldojimenezw.plugins.highlights")
require("aldojimenezw.plugins.completion")
require("aldojimenezw.plugins.editor")
require("aldojimenezw.plugins.formatting")
require("aldojimenezw.plugins.git")
require("aldojimenezw.plugins.lsp")

require("aldojimenezw.plugins.keymaps")
