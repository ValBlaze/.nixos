-- NOTE: test
require("mini.ai").setup()
require("mini.cursorword").setup()
require("mini.diff").setup({
	view = {
		style = "sign",
		signs = { add = "│", change = "│", delete = "-" },
	},
})
require("mini.git").setup()
require("mini.icons").setup()
require("mini.misc").setup()
require("mini.pairs").setup()
require("mini.sessions").setup()
require("mini.surround").setup()

local hipatterns = require("mini.hipatterns")
hipatterns.setup({
	highlighters = {
		hex_color = hipatterns.gen_highlighter.hex_color(),
	},
})

MiniIcons.mock_nvim_web_devicons()
MiniIcons.tweak_lsp_kind()
MiniMisc.setup_restore_cursor()
MiniMisc.setup_termbg_sync()
