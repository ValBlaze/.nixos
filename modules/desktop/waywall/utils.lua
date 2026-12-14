local waywall = require("waywall")
local helpers = require("waywall.helpers")

local M = {}

---@class ActionEntry
---@field [1] function The callback function.
---
--- Ignore the keypress if F3 is held down.
--- Prevents hotkeys from overriding Minecraft F3 debug shortcuts (e.g., F3+B, F3+F).
---@field f3_safe? boolean
---
---@field ingame_only? boolean Only trigger when you are in a world and not in any menu.

--- Builds a waywall actions table with optional safety wrappers.
---@param list table<string, function|ActionEntry>
---@return table<string, function>
function M.actions(list)
	local actions = {}

	for key, entry in pairs(list) do
		local action = type(entry) == "function" and entry or entry[1]

		if type(entry) == "table" then
			if entry.f3_safe then
				local prev_action = action
				action = function()
					if waywall.get_key("F3") then
						return false
					end
					prev_action()
				end
			end

			if entry.ingame_only then
				action = helpers.ingame_only(action)
			end
		end

		actions[key] = action
	end

	return actions
end

local function is_ninbot_running()
	local handle = assert(io.popen("pgrep -fi 'ninjabrain-bot\\.jar'"))

	local result = handle:read("*l")
	handle:close()

	return result ~= nil
end

function M.toggle_ninbot()
	if not is_ninbot_running() then
		waywall.exec(
			("java -Dawt.useSystemAAFontSettings=on -Dswing.aatext=true -Dswing.defaultlaf=javax.swing.plaf.metal.MetalLookAndFeel -jar %s"):format(
				WAYWALL_CONFIG_PATH .. "resources/ninjabrain-bot.jar"
			)
		)
		waywall.show_floating(true)
	else
		helpers.toggle_floating()
	end
end

function M.set_sensitivity(sensitivity)
	waywall.set_sensitivity(sensitivity)
	waywall.set_raw_sensitivity(sensitivity)
end

function M.toggle_resolution(resolution)
	local width, height = resolution.W, resolution.H
	local active_width, active_height = waywall.active_res()

	if active_width == width and active_height == height then
		if RESIZE_ANIMATIONS then
			os.execute('echo "0x0" > ' .. RESOLUTION_FILE)
			waywall.sleep(17)
		end
		waywall.set_resolution(0, 0)
		M.set_sensitivity(NORMAL_SENS)
	else
		if RESIZE_ANIMATIONS then
			os.execute(string.format('echo "%dx%d" > ' .. RESOLUTION_FILE, width, height))
			waywall.sleep(17)
		end
		waywall.set_resolution(width, height)

		if resolution == RESOLUTIONS.TALL then
			M.set_sensitivity(TALL_SENS)
		else
			M.set_sensitivity(NORMAL_SENS)
		end
	end
end

local function quit()
	for _, key in ipairs({
		"Esc",
		"Esc",
		"Tab",
		"Space",
		"Esc",
		"Tab",
		"Tab",
		"Tab",
		"Tab",
		"Tab",
		"Tab",
		"Tab",
		"Tab",
		"Space",
	}) do
		waywall.press_key(key)
	end
end

function M.mpk()
	if waywall.state().screen == "inworld" then
		quit()
		waywall.sleep(300)
	end
	if waywall.state().screen == "title" then
		for _, key in ipairs({
			"Esc",
			"Esc",
			"Tab",
			"Space",
			"Backspace",
			"Tab",
			"Tab",
			"Tab",
			"Space",
			"Tab",
			"Space",
			"Space",
			"Tab",
			"Tab",
			"Tab",
			"Tab",
			"Tab",
			"Tab",
			"Space",
		}) do
			waywall.press_key(key)
			waywall.sleep(10)
		end
	end
end

return M
