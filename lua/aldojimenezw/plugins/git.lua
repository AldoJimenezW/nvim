require("gitsigns").setup()

-- Fork (craftzdog/mini.diff, feat/grouping): "hunk" overlay groups changes like `git diff`.
require("mini.diff").setup({
	view = {
		-- No gutter marks of its own (gitsigns draws the bar) and no colored
		-- line numbers: blank signs, below gitsigns' priority.
		style = "sign",
		signs = { add = " ", change = " ", delete = " " },
		priority = 1,
		overlay_style = "hunk",
	},
	-- Keymaps live in plugins/keymaps.lua.
	mappings = {
		apply = "",
		reset = "",
		textobject = "",
		goto_first = "",
		goto_prev = "",
		goto_next = "",
		goto_last = "",
	},
})

-- Side-by-side diffs and history (:CodeDiff, :CodeDiff history).
require("codediff").setup({
	explorer = {
		view_mode = "tree",
		width = 50,
		auto_open_on_cursor = true,
		line_stats = { enabled = true },
	},
	diff = {
		-- Compact mode (toggle with gc): only changes plus 8 context lines.
		compact_context_lines = 8,
		compact_sync_folds = true,
	},
})
