require("mini.icons").setup()
-- Plugins that expect nvim-web-devicons get their icons from mini.icons.
MiniIcons.mock_nvim_web_devicons()

require("tiny-cmdline").setup({
	position = { x = "50%", y = "20%" },
})
