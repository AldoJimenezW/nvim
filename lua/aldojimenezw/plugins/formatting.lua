local oxfmt_configs = { ".oxfmtrc.json", ".oxfmtrc.jsonc", "oxfmt.config.ts", "oxfmt.config.mts" }
local vite_configs = { "vite.config.ts", "vite.config.js" }

--- True when the project has an oxfmt config, so prettier projects keep their formatter.
---@param dir string
local function has_oxfmt_config(dir)
	if vim.fs.find(oxfmt_configs, { path = dir, upward = true })[1] then
		return true
	end
	-- A vite.config only counts when it's Vite+ (which configures oxfmt).
	local vite = vim.fs.find(vite_configs, { path = dir, upward = true })[1]
	if vite then
		local file = io.open(vite)
		if file then
			local content = file:read("*a")
			file:close()
			return content:find("vite-plus", 1, true) ~= nil
		end
	end
	return false
end

local web = { "oxfmt", "prettierd", "prettier", stop_after_first = true }

require("conform").setup({
	formatters_by_ft = {
		javascript = web,
		typescript = web,
		javascriptreact = web,
		typescriptreact = web,
		json = web,
		css = web,
		scss = web,
		less = web,
		html = web,
		markdown = web,
		mdx = web,
		["markdown.mdx"] = web,
		yaml = web,
		lua = { "stylua" },
		sh = { "shfmt" },
		fish = { "fish_indent" },
	},
	formatters = {
		oxfmt = {
			condition = function(_, ctx)
				return has_oxfmt_config(ctx.dirname)
			end,
		},
	},
	format_on_save = function(bufnr)
		if vim.b[bufnr].disable_autoformat then
			return
		end
		return { timeout_ms = 1000, lsp_format = "fallback" }
	end,
})
