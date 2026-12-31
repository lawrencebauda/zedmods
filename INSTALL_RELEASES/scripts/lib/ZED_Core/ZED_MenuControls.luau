--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]]
local Core = require("ZED_Core/ZED_Core")
local Notice = require("ZED_Core/ZED_Notice")
local Hud = require("ZED_Core/ZED_Hud")

return function(page: any): ()
	for _, sl in Core.SLOW.SLOTS do
		page:add_action("key_" .. sl.id, Core.SLOW.key_label(sl),
			"Select, close the menu, then hold the new key or controller button for 1 second (10 s to do it).",
			function()
				Core.SLOW.cap = { slot = sl, t = 12.0, hold = 0.0, cand = nil, pad = false }
				Core.SLOW.relabel()
				Notice.show("key_hold", sl.name)
			end)
	end
	page:add_action("key_reset", "Reset keys and buttons", "Back to the keys in the settings file.", function()
		for k, v in Core.SLOW.DEF do Core.CFG[k] = v end
		Core.SLOW.cap, Core.SLOW.rebind = nil, true
		Core.SLOW.relabel()
		Core.SLOW.save_settings()
	end)
end
