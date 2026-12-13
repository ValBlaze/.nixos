local helpers = require("waywall.helpers")

-- ==== SETTINGS ====
local TEXT_BORDER_WIDTH = 2

local RESOLUTION_BORDER_COLOR = "FDADC7"
local RESOLUTION_BORDER_WIDTH = 1

local E_COUNT = {
	SRC = { x = 13, y = 37, w = 25, h = 9 },
	X = 1215,
	Y = 670,
	SCALE = 8,
	TEXT_COLOR = "#FFFFFF",
	BORDER_COLOR = "#000000",
}

local PIE = {
	-- Relative to the bottom right corner of the screen.
	-- E.g. X = 100, Y = 100 means 100 px left, 100 px up.
	RELATIVE_SRC = { X = 329, Y = 400, W = 318, H = 160 },
	X = 1200,
	Y = 425,
	DIAMETER = 236,
	BORDER_COLOR = "#FFFFFF",
	BORDER_WIDTH = 2, -- plus 1px of padding for AA
}

-- SRC for one line. The vertex shader will scan
-- other lines depending on the ROW_HEIGHT and ROW_COUNT.
local PIE_PERCENT_RELATIVE_SRC = { X = 93, Y = 221, W = 13, H = 9 }

local PIE_ROW_HEIGHT = 8
local PIE_ROW_COUNT = 5

local PIE_TEXT = {
	BLOCK_ENTITIES_PERCENT = {
		RESOLUTIONS = { RESOLUTIONS.THIN, RESOLUTIONS.TALL },
		RELATIVE_SRC = PIE_PERCENT_RELATIVE_SRC,
		X = 1318,
		Y = 475,
		SCALE = 8,
		SRC_COLOR = "#E96D4D",
		TEXT_COLOR = "#F3A94E",
		BORDER_COLOR = "#5A360E",
	},
	UNSPECIFIED_PERCENT = {
		RESOLUTIONS = { RESOLUTIONS.THIN, RESOLUTIONS.TALL },
		RELATIVE_SRC = PIE_PERCENT_RELATIVE_SRC,
		X = 1318,
		Y = 539,
		SCALE = 8,
		SRC_COLOR = "#45CB65",
		TEXT_COLOR = "#45CB65",
		BORDER_COLOR = "#335830",
	},
	MOB_SPAWNER_PERCENT = {
		RESOLUTIONS = { RESOLUTIONS.NORMAL },
		RELATIVE_SRC = { X = 93, Y = 221, W = 27, H = 9 },
		X = 1643,
		Y = 725,
		SCALE = 8,
		SRC_COLOR = "#4DE1CA",
		TEXT_COLOR = "#4DE1CA",
		BORDER_COLOR = "#000000",
	},
}

local MEASURING_WINDOW = {
	SRC = { W = 30, H = 580 },
	X = 30,
	Y = 340,
	SIZE = 10,
	OVERLAY_PATH = WAYWALL_CONFIG_PATH .. "resources/measuring_overlay.png",
	BORDER_PATH = WAYWALL_CONFIG_PATH .. "resources/measuring_border.png",
}

-- ==== HELPERS ====
local function relative_src(res, src)
	return {
		x = res.W - src.X,
		y = res.H - src.Y,
		w = src.W,
		h = src.H,
	}
end

local function read_file(name)
	local file = assert(io.open(WAYWALL_CONFIG_PATH .. name, "r"))
	local data = file:read("*a")
	file:close()
	return data
end

local function hex_to_vec(hex)
	local channels = {}

	for pair in hex:gmatch("%x%x") do
		channels[#channels + 1] = string.format("%.8f", tonumber(pair, 16) / 255)
	end

	if #channels == 3 then
		channels[4] = "1.0"
	end

	return "vec4(" .. table.concat(channels, ", ") .. ")"
end

local function compile_text(frag, src, text_color, border_color, border_width)
	frag = frag:gsub("__TEXT_COLOR__", hex_to_vec(text_color))
	frag = frag:gsub("__BORDER_COLOR__", hex_to_vec(border_color))
	frag = frag:gsub("__BORDER_WIDTH__", tostring(border_width))

	frag = frag:gsub("__SRC_MIN_X__", tostring(src.x + 0.5))
	frag = frag:gsub("__SRC_MIN_Y__", tostring(src.y + 0.5))
	frag = frag:gsub("__SRC_MAX_X__", tostring(src.x + src.w - 0.5))
	frag = frag:gsub("__SRC_MAX_Y__", tostring(src.y + src.h - 0.5))

	return frag
end

local function compile_pie_text(vertex, fragment, text)
	local src = text.RELATIVE_SRC

	vertex = vertex:gsub("__SCALE__", string.format("%.8f", text.SCALE))
	vertex = vertex:gsub("__SRC_COLOR__", hex_to_vec(text.SRC_COLOR))
	vertex = vertex:gsub("__BORDER_WIDTH__", tostring(TEXT_BORDER_WIDTH))

	vertex = vertex:gsub("__RELATIVE_SRC__", string.format("vec2(%.1f, %.1f)", src.X, src.Y))
	vertex = vertex:gsub("__SRC_SIZE__", string.format("vec2(%.1f, %.1f)", src.W, src.H))

	vertex = vertex:gsub("__ROW_HEIGHT__", tostring(PIE_ROW_HEIGHT))
	vertex = vertex:gsub("__ROW_COUNT__", tostring(PIE_ROW_COUNT))

	fragment = fragment:gsub("__SRC_COLOR__", hex_to_vec(text.SRC_COLOR))
	fragment = fragment:gsub("__TEXT_COLOR__", hex_to_vec(text.TEXT_COLOR))
	fragment = fragment:gsub("__BORDER_COLOR__", hex_to_vec(text.BORDER_COLOR))
	fragment = fragment:gsub("__BORDER_WIDTH__", tostring(TEXT_BORDER_WIDTH))

	return {
		vertex = vertex,
		fragment = fragment,
	}
end

return function(config)
	-- ==== SHADERS ====
	local general_vertex = read_file("shaders/general.vert")
	local pie_text_vertex = read_file("shaders/pie_text.vert")
	local text_frag = read_file("shaders/text.frag")
	local pie_text_frag = read_file("shaders/pie_text.frag")
	local solid_color_frag = read_file("shaders/solid_color.frag")

	local resolution_border_frag = solid_color_frag:gsub("__COLOR__", hex_to_vec(RESOLUTION_BORDER_COLOR))

	local pie_border_frag = read_file("shaders/pie_border.frag")
	pie_border_frag = pie_border_frag:gsub("__BORDER_COLOR__", hex_to_vec(PIE.BORDER_COLOR))
	pie_border_frag = pie_border_frag:gsub("__BORDER_WIDTH__", string.format("%.1f", PIE.BORDER_WIDTH))
	pie_border_frag = pie_border_frag:gsub("__DIAMETER__", string.format("%.1f", PIE.DIAMETER))

	config.shaders = {
		["e_count"] = {
			vertex = general_vertex,
			fragment = compile_text(
				text_frag,
				E_COUNT.SRC,
				E_COUNT.TEXT_COLOR,
				E_COUNT.BORDER_COLOR,
				TEXT_BORDER_WIDTH
			),
		},
		["resolution_border"] = {
			vertex = general_vertex,
			fragment = resolution_border_frag,
		},
		["pie_chart"] = {
			vertex = general_vertex,
			fragment = read_file("shaders/pie_chart.frag"),
		},
		["pie_border"] = {
			vertex = general_vertex,
			fragment = pie_border_frag,
		},
	}

	for name, text in pairs(PIE_TEXT) do
		config.shaders[name] = compile_pie_text(pie_text_vertex, pie_text_frag, text)
	end

	-- ==== MIRRORS ====
	-- Vertical resolution borders
	for _, res in ipairs({ RESOLUTIONS.THIN, RESOLUTIONS.TALL }) do
		local left = (RESOLUTIONS.NORMAL.W - res.W) / 2
		local right = (RESOLUTIONS.NORMAL.W + res.W) / 2

		for _, x in ipairs({ left - RESOLUTION_BORDER_WIDTH, right }) do
			helpers.res_mirror({
				src = { x = 0, y = 0, w = 1, h = 1 },
				dst = {
					x = x,
					y = 0,
					w = RESOLUTION_BORDER_WIDTH,
					h = res.H,
				},
				depth = 2,
				shader = "resolution_border",
			}, res.W, res.H)
		end
	end

	-- Horizontal resolution borders
	local wide = RESOLUTIONS.WIDE
	local top = (RESOLUTIONS.NORMAL.H - wide.H) / 2
	local bottom = (RESOLUTIONS.NORMAL.H + wide.H) / 2

	for _, y in ipairs({ top - RESOLUTION_BORDER_WIDTH, bottom }) do
		helpers.res_mirror({
			src = { x = 0, y = 0, w = 1, h = 1 },
			dst = {
				x = 0,
				y = y,
				w = wide.W,
				h = RESOLUTION_BORDER_WIDTH,
			},
			depth = 2,
			shader = "resolution_border",
		}, wide.W, wide.H)
	end

	helpers.res_mirror({})

	-- Measuring window
	helpers.res_mirror({
		src = {
			x = (RESOLUTIONS.TALL.W - MEASURING_WINDOW.SRC.W) / 2,
			y = (RESOLUTIONS.TALL.H - MEASURING_WINDOW.SRC.H) / 2,
			w = MEASURING_WINDOW.SRC.W,
			h = MEASURING_WINDOW.SRC.H,
		},
		dst = {
			x = MEASURING_WINDOW.X,
			y = MEASURING_WINDOW.Y,
			w = 70 * MEASURING_WINDOW.SIZE,
			h = 40 * MEASURING_WINDOW.SIZE,
		},
		depth = 2,
	}, RESOLUTIONS.TALL.W, RESOLUTIONS.TALL.H)

	-- Measuring overlay
	helpers.res_image(MEASURING_WINDOW.OVERLAY_PATH, {
		dst = {
			x = MEASURING_WINDOW.X,
			y = MEASURING_WINDOW.Y,
			w = 70 * MEASURING_WINDOW.SIZE,
			h = 40 * MEASURING_WINDOW.SIZE,
		},
		depth = 3,
	}, RESOLUTIONS.TALL.W, RESOLUTIONS.TALL.H)

	-- Measuring border
	helpers.res_image(MEASURING_WINDOW.BORDER_PATH, {
		dst = {
			x = 0,
			y = 0,
			w = RESOLUTIONS.NORMAL.W,
			h = RESOLUTIONS.NORMAL.H,
		},
		depth = 3,
	}, RESOLUTIONS.TALL.W, RESOLUTIONS.TALL.H)

	-- Pie text
	for name, text in pairs(PIE_TEXT) do
		for _, res in ipairs(text.RESOLUTIONS) do
			local width = res == RESOLUTIONS.NORMAL and 0 or res.W
			local height = res == RESOLUTIONS.NORMAL and 0 or res.H

			helpers.res_mirror({
				src = relative_src(res, text.RELATIVE_SRC),
				dst = {
					x = text.X,
					y = text.Y,
					w = text.RELATIVE_SRC.W * text.SCALE,
					h = text.RELATIVE_SRC.H * text.SCALE,
				},
				depth = 3,
				shader = name,
			}, width, height)
		end
	end

	for _, res in ipairs({ RESOLUTIONS.THIN, RESOLUTIONS.TALL }) do
		-- E-count
		helpers.res_mirror({
			src = E_COUNT.SRC,
			dst = {
				x = E_COUNT.X,
				y = E_COUNT.Y,
				w = E_COUNT.SRC.w * E_COUNT.SCALE,
				h = E_COUNT.SRC.h * E_COUNT.SCALE,
			},
			depth = 2,
			shader = "e_count",
		}, res.W, res.H)

		-- Pie chart
		helpers.res_mirror({
			src = relative_src(res, PIE.RELATIVE_SRC),
			dst = {
				x = PIE.X,
				y = PIE.Y,
				w = PIE.DIAMETER,
				h = PIE.DIAMETER,
			},
			depth = 2,
			shader = "pie_chart",
		}, res.W, res.H)

		-- Pie border
		local pie_padding = PIE.BORDER_WIDTH + 1

		helpers.res_mirror({
			src = { -- Position of [0] to detect open pie chart
				x = res.W - 324,
				y = res.H - 413,
				w = 1,
				h = 1,
			},
			dst = {
				x = PIE.X - pie_padding,
				y = PIE.Y - pie_padding,
				w = PIE.DIAMETER + pie_padding * 2,
				h = PIE.DIAMETER + pie_padding * 2,
			},
			depth = 3,
			shader = "pie_border",
		}, res.W, res.H)
	end
end
