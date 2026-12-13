local waywall = require("waywall")
local utils = require("utils")

return function(config)
	waywall.listen("load", function()
		if os.getenv("WAYWALL_NINBOT_STARTED") then
			return
		end

		waywall.sleep(10000)
		utils.toggle_ninbot()

		os.setenv("WAYWALL_NINBOT_STARTED", "1")
	end)

	waywall.listen("state", function()
		local state = waywall.state()
		if state.inworld == "unpaused" then
			return
		end

		local active_width, active_height = waywall.active_res()
		local is_tall = (active_width == RESOLUTIONS.TALL.W) and (active_height == RESOLUTIONS.TALL.H)

		if is_tall and state.inworld ~= "menu" then
			return
		end

		utils.toggle_resolution({ W = 0, H = 0 })
	end)

	waywall.listen("resolution", function()
		print("Active resolution:", waywall.active_res())
	end)
end
