local function mini_icon(ctx)
	return require("mini.icons").get("lsp", ctx.kind)
end

require("blink.cmp").setup({
	keymap = { preset = "enter" },
	completion = {
		accept = {
			auto_brackets = { enabled = true },
		},
		documentation = {
			auto_show = true,
			auto_show_delay_ms = 200,
		},
		menu = {
			draw = {
				treesitter = { "lsp" },
				components = {
					kind_icon = {
						text = function(ctx)
							return (mini_icon(ctx))
						end,
						highlight = function(ctx)
							return select(2, mini_icon(ctx))
						end,
					},
					kind = {
						highlight = function(ctx)
							return select(2, mini_icon(ctx))
						end,
					},
				},
			},
		},
		-- Copilot shows inline suggestions; two ghost texts would clash.
		ghost_text = { enabled = false },
	},
	cmdline = {
		completion = {
			menu = {
				auto_show = function()
					return vim.fn.getcmdtype() == ":"
				end,
			},
			list = {
				selection = { preselect = false },
			},
			ghost_text = { enabled = false },
		},
	},
})
