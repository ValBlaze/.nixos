local waywall = require("waywall")
local helpers = require("waywall.helpers")
local utils = require("utils")

WAYWALL_CONFIG_PATH = os.getenv("XDG_CONFIG_HOME") .. "/waywall/"

NORMAL_SENS, TALL_SENS = 4.39040021, 0.29617377

RESOLUTIONS = {
	NORMAL = { W = 1920, H = 1080 },
	THIN = { W = 340, H = 1080 },
	TALL = { W = 384, H = 16384 },
	WIDE = { W = 1920, H = 300 },
}
RESIZE_ANIMATIONS = true

local config = {
	theme = {
		background = "#000000FF",
		background_png = WAYWALL_CONFIG_PATH .. "resources/background.png",

		cursor_theme = "",
		cursor_icon = "",
		cursor_size = 0,

		ninb_anchor = {
			position = "topright", -- topleft, top, topright, left, right, bottomleft, bottomright
			x = 0,
			y = 126, -- offset
		},
		-- Requires that your compositor supports the alpha_modifier_v1 protocol.
		ninb_opacity = 1.0,
	},

	input = {
		-- XKB keymap options
		layout = "",
		model = "",
		rules = "",
		variant = "",
		options = "",

		-- Key/button remappings
		remaps = {},

		-- Key repeat
		repeat_rate = -1, -- let the compositor decide.
		repeat_delay = -1,

		-- Mouse options
		sensitivity = NORMAL_SENS, -- when Raw Input is disabled ingame.
		raw_sensitivity = NORMAL_SENS, -- when Raw Input is enabled or when playing on new versions (≥ 26.3).
		confine_pointer = false,
	},

	-- Set a custom game resolution while in fullscreen mode.
	window = {
		fullscreen_width = 0,
		fullscreen_height = 0,
	},

	experimental = {
		debug = false,
		jit = false,
		tearing = true,
	},

	actions = utils.actions({
		-- Resolution macros
		["*-Alt_L"] = {
			function()
				utils.toggle_resolution(RESOLUTIONS.THIN)
			end,
			ingame_only = true,
		},
		["*-F4"] = {
			function()
				utils.toggle_resolution(RESOLUTIONS.TALL)
			end,
			f3_safe = true,
		},
		["*-B"] = {
			function()
				utils.toggle_resolution(RESOLUTIONS.WIDE)
			end,
			ingame_only = true,
			f3_safe = true,
		},

		["Control-F"] = waywall.toggle_fullscreen,
		["*-Delete"] = utils.toggle_ninbot,
	}),
}

require("shaders")(config)

waywall.listen("state", function()
	local state = waywall.state()
	if state.screen ~= "inworld" then
		utils.toggle_resolution(RESOLUTIONS.NORMAL)
	end
end)

return config
