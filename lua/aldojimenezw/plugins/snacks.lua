require("snacks").setup({
	notifier = { enabled = true },
	picker = { enabled = true },
	indent = { enabled = true },
	statuscolumn = { enabled = true },
	words = { enabled = true },
	lazygit = {
		theme = {
			activeBorderColor = { fg = "WarningMsg", bold = true },
		},
	},
	-- Scrolling should feel instant.
	scroll = { enabled = false },
})
