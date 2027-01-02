--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]]
local Core = require("ZED_Core/ZED_Core")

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

		end)
	page:add_action("return_kit", "Put the vault kit back on the counter",
		"To take it from Yasmani again: you lose the drill and " .. Core.CFG.kit_gift_charges .. " charges.", function()
			if Shop.YAS.take_back() then
				Hud.yasmani(Core.CFG.yasmani_words)

			else
				Notice.show("kit_missing")
			end
		end)
	page:add_action("finish_first", "Complete the first mission now",
		"Unlocks the big bank: Yasmani writes to you and your first breaching charge is ready. Gives you the vault kit too if you do not have it.", function()
			local C = Core.SLOW.charge_shop
			if not C then
				Notice.show("first_no_big")
				return
			end
			if not C.finish() then
				Notice.show("first_was_done")
				return
			end
			if not Shop.KIT.drill then
				Shop.YAS.at_counter = false
				Shop.yas_give()
			end
			Notice.show("first_done")

		end)

	local LABEL, sure = "Delete my whole inventory", 0.0
	page:add_action("delete_all", LABEL,
		"The drill, all drill charges, breaching charges and bank key cards. Your missions stay done. Select it twice. There is no way back.", function()
			local Y = Shop.YAS
			if Core.S.mode ~= "idle" or Y.busy or Y.pick or Y.list ~= nil then
				Notice.show("delete_later")
				return
			end
			if sure <= 0 then
				sure = 6.0
				page:set_label("delete_all", "Select again to DELETE everything")
				return
			end
			sure = 0.0
			page:set_label("delete_all", LABEL)
			local K, C = Shop.KIT, Core.SLOW.charge_shop
			local charges, more = K.charges, C and C.wipe() or 0
			K.drill, K.charges = false, 0
			Core.SLOW.history = {}
			Shop.save_kit()
			Notice.show("inventory_deleted")

		end)
	Core.each_frame(function(dt: number)
		if sure <= 0 then return end
		sure -= dt
		if sure <= 0 then page:set_label("delete_all", LABEL) end
	end)
end
