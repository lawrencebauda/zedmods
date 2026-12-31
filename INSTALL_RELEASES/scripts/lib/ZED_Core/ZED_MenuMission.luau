--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]]
local Core = require("ZED_Core/ZED_Core")
local LOGS = Core.LOGS
local Shop = require("ZED_Core/ZED_Shop")

return function(page: any): ()
	page:add_toggle("story_done", "Skip the mission check (VCIA Takedown done)",
		"On: Yasmani texts you without waiting for VCIA Takedown. For saves past it, or with the story finished.",
		Shop.STORY.done, function(on)
			Shop.STORY.done, Shop.STORY.t, Shop.STORY.clear = on, 10.0, 0
			Core.SLOW.save_settings()
			if LOGS then Core.log("settings: mission check skipped = " .. tostring(on)) end
		end)
end
