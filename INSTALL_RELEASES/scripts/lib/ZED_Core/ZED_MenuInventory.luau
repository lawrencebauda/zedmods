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
				local words = tostring(Core.CFG.renzu_trunk_words or "")
				Shop.KIT.trunk_said = words ~= ""
				Shop.save_kit()
				if words ~= "" then Hud.yasmani(words) end

			else
				Notice.show("kit_missing")
			end
		end)
	page:add_action("finish_first", "Complete the first mission now",
		"Unlocks the big bank: Renzu writes to you and your first breaching charge is ready. Gives you the vault kit too if you do not have it.", function()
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

	local waits: { [string]: number }, labels: { [string]: string } = {}, {}
	local function twice(id: string, label: string, again: string, about: string, run: any): ()
		labels[id] = label
		page:add_action(id, label, about .. " Select it twice. There is no way back.", function()
			local Y = Shop.YAS
			if Core.S.mode ~= "idle" or Y.busy or Y.pick or Y.list ~= nil then
				Notice.show("delete_later")
				return
			end
			local sure = waits[id] ~= nil
			waits[id] = if sure then nil else 6.0
			page:set_label(id, sure and label or again)
			if sure then run() end
		end)
	end
	Core.each_frame(function(dt: number)
		for id, left in waits do
			waits[id] = if left > dt then left - dt else nil
			if left <= dt then page:set_label(id, labels[id]) end
		end
	end)
	twice("reset_missions", "Reset mission progress", "Select again to RESET the missions",
		"Starts over: the vault kit lies in Renzu's trunk again, he writes to you again, the first mission has to be done again and the big bank is open again. A breaching charge still waiting for you is gone.", function()
			local C, K = Core.SLOW.charge_shop, Shop.KIT
			if not C then
				Notice.show("first_no_big")
				return
			end
			if not C.reset() then
				Notice.show("reset_later")
				return
			end

			local writes = Shop.start_over(5.0)
			Notice.show("missions_reset")

		end)
	twice("delete_all", "Delete my whole inventory", "Select again to DELETE everything",
		"The drill, all drill charges, breaching charges and bank key cards. Your missions stay done.", function()
			local K, C = Shop.KIT, Core.SLOW.charge_shop
			local charges, more = K.charges, C and C.wipe() or 0
			K.drill, K.charges, K.trunk_said = false, 0, false
			Core.SLOW.history = {}
			Shop.save_kit()
			Notice.show("inventory_deleted")

		end)
end
