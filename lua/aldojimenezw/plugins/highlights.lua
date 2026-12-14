require("todo-comments").setup()

require("nvim-highlight-colors").setup({
	render = "background",
	enable_hex = true,
	enable_short_hex = true,
	enable_rgb = true,
	enable_hsl = true,
	enable_ansi = true,
	enable_var_usage = true,
	enable_named_colors = false,
	enable_tailwind = false,
})

-- nvim-highlight-colors paints colors; don't let LSP paint them a second time.
vim.lsp.document_color.enable(false)
