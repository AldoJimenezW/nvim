vim.loader.enable()

_G.aldojimenezw = require("aldojimenezw.utils")

require("aldojimenezw.config.options")
require("aldojimenezw.config.keymaps")
require("aldojimenezw.config.autocmds")
require("aldojimenezw.config.commands")
require("aldojimenezw.config.workarounds")

require("aldojimenezw.plugins")
