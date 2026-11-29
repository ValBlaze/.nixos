local waywall = require("waywall")
local helpers = require("waywall.helpers")
local Scene = require("waywork.scene")
local Modes = require("waywork.modes")
local Keys = require("waywork.keys")
local Processes = require("waywork.processes")

-- === theme and constants ===
local primary_col, secondary_col = "#ec6e4e", "#E446C4"
local resources_path = os.getenv("XDG_CONFIG_HOME") .. "/waywall/resources/"
local border_paths = {
	tall = resources_path .. "overlay_tall.png",
	thin = resources_path .. "overlay_thin.png",
	wide = resources_path .. "overlay_wide.png",
}

local base_sens = 4.39040021
local tall_sens = 0.29617377

-- === waywall config ===
local config = {
	input = {
		layout = "us",
		repeat_rate = 40,
		repeat_delay = 300,
		remaps = {},
		sensitivity = base_sens,
		confine_pointer = true,
	},
	theme = {
		background = "#000000",
		background_png = resources_path .. "background.png",
		ninb_anchor = {
			position = "topright", -- topleft, top, topright, left, right, bottomleft, bottomright
			x = 0,
			y = 130,
		},
		ninb_opacity = 1.0,
	},
	experimental = { debug = false, jit = false, tearing = false },
}

-- === scene registry ===
local scene = Scene.SceneManager.new(waywall)

-- == thin layout mirrors ==

scene:register("e_counter", {
	kind = "mirror",
	options = { src = { x = 1, y = 37, w = 49, h = 9 }, dst = { x = 1150, y = 300, w = 196, h = 36 } },
	groups = { "thin" },
})
scene:register("thin_pie_all", {
	kind = "mirror",
	options = { src = { x = 10, y = 680, w = 320, h = 170 }, dst = { x = 1150, y = 500, w = 320, h = 325 } },
	groups = { "thin" },
})

--- Thin group, left side percentages dimensions
local tpld = { w = 32, h = 24 }
scene:register("thin_percent_left", {
	kind = "mirror",
	options = {
		src = { x = 248, y = 860, w = tpld.w, h = tpld.h },
		dst = { x = 1150, y = 850, w = tpld.w * 6, h = tpld.h * 6 },
	},
	groups = { "thin" },
})

--- Thin group, right side percentages dimensions
local tprd = { w = 26, h = 24 }
scene:register("thin_percent_right", {
	kind = "mirror",
	options = {
		src = { x = 304, y = 860, w = tprd.w, h = tprd.h },
		dst = { x = 1150 + tpld.w * 6 + 20, y = 850, w = tprd.w * 6, h = tprd.h * 6 },
	},
	groups = { "thin" },
})

-- == tall layout mirrors ==

scene:register("tall_e_counter", {
	kind = "mirror",
	options = { src = { x = 1, y = 37, w = 49, h = 9 }, dst = { x = 1170, y = 300, w = 196, h = 36 } },
	groups = { "tall" },
})
scene:register("tall_pie_all", {
	kind = "mirror",
	options = { src = { x = 54, y = 15984, w = 320, h = 170 }, dst = { x = 1170, y = 500, w = 320, h = 325 } },
	groups = { "tall" },
})

--- Tall percent left side dimensions
local tapld = { w = 32, h = 24 }
scene:register("tall_percent_left", {
	kind = "mirror",
	options = {
		src = { x = 292, y = 16164, w = tapld.w, h = tapld.h },
		dst = { x = 1170, y = 850, w = tapld.w * 6, h = tapld.h * 6 },
	},
	groups = { "tall" },
})

--- Tall percent right side dimensions
local taprd = { w = 26, h = 24 }
scene:register("tall_percent_right", {
	kind = "mirror",
	options = {
		src = { x = 348, y = 16164, w = taprd.w, h = taprd.h },
		dst = { x = 1170 + tapld.w * 6 + 20, y = 850, w = taprd.w * 6, h = taprd.h * 6 },
	},
	groups = { "tall" },
})

-- Boat-eye zoom
scene:register("eye_measure", {
	kind = "mirror",
	options = { src = { x = 162, y = 7902, w = 60, h = 580 }, dst = { x = 30, y = 340, w = 700, h = 400 } },
	groups = { "tall" },
})

-- Overlay image above eye mirror
scene:register("eye_overlay", {
	kind = "image",
	path = resources_path .. "measuring_overlay.png",
	options = { dst = { x = 30, y = 340, w = 700, h = 400 } },
	groups = { "tall" },
})

-- Res borders =
for _, name in ipairs({ "tall", "thin", "wide" }) do
	scene:register(name .. "_border", {
		kind = "image",
		path = border_paths[name],
		options = { dst = { x = 0, y = 0, w = 1920, h = 1080 } },
		groups = { name },
		depth = -1,
	})
end

-- === modes (resolutions + hooks) ===
local mode_manager = Modes.ModeManager.new(waywall)

mode_manager:define("thin", {
	width = 340,
	height = 1080,
	toggle_guard = helpers.ingame_only(function()
		return true
	end),
	on_enter = function()
		-- i.e. enable all scene objects that have the "thin" group assigned
		scene:enable_group("thin", true)
	end,
	on_exit = function()
		scene:enable_group("thin", false)
	end,
})

-- Tall mode has a guard to prevent accidental toggles during gamemode switches
mode_manager:define("tall", {
	width = 384,
	height = 16384,
	toggle_guard = function()
		return not waywall.get_key("F3")
	end,
	on_enter = function()
		scene:enable_group("tall", true)
		waywall.set_sensitivity(tall_sens)
	end,
	on_exit = function()
		scene:enable_group("tall", false)
		waywall.set_sensitivity(0)
	end,
})

mode_manager:define("wide", {
	width = 1920,
	height = 300,
	toggle_guard = helpers.ingame_only(function()
		return not waywall.get_key("F3")
	end),
	on_enter = function()
		scene:enable_group("wide", true)
	end,
	on_exit = function()
		scene:enable_group("wide", false)
	end,
})

local function is_ninbot_running()
	local handle = assert(io.popen("pgrep -fi 'ninjabrain-bot\\.jar'"))

	local result = handle:read("*l")
	handle:close()

	return result ~= nil
end

-- === keybinds ===
local actions = Keys.actions({
	["*-Alt_L"] = function()
		return mode_manager:toggle("thin")
	end,
	["*-F4"] = function()
		return mode_manager:toggle("tall")
	end,
	["*-B"] = function()
		return mode_manager:toggle("wide")
	end,

	["Ctrl-F"] = waywall.toggle_fullscreen,

	["*-Delete"] = function()
		if not is_ninbot_running() then
			waywall.exec("ninjabrain-bot")
			waywall.show_floating(true)
		else
			helpers.toggle_floating()
		end
	end,
})

config.actions = actions

return config
