--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]]
local Core = require("ZED_Core/ZED_Core")
local LOGS = Core.LOGS
local Notice = require("ZED_Core/ZED_Notice")
local Hud = require("ZED_Core/ZED_Hud")
local Shop = require("ZED_Core/ZED_Shop")

return function(page: any): ()
	page:add_action("give_kit", "Give me the vault kit now",
		"Skips Yasmani: the drill and " .. Core.CFG.kit_gift_charges .. " charges, right now.", function()
			if Shop.KIT.drill then
				Notice.show("kit_there", Shop.KIT.charges)
				return
			end
			Shop.YAS.at_counter = false
			Shop.yas_give()
			if LOGS then Core.log("settings: vault kit given from the menu") end
		end)
	page:add_action("return_kit", "Put the vault kit back on the counter",
		"To take it from Yasmani again: you lose the drill and " .. Core.CFG.kit_gift_charges .. " charges.", function()
			if Shop.YAS.take_back() then
				Hud.yasmani(Core.CFG.yasmani_words)
				if LOGS then Core.log("settings: vault kit put back on the counter") end
			else
				Notice.show("kit_missing")
			end
		end)
end
