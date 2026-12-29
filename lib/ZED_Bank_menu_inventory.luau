-- ZED_BankHeist category: Inventory
return function(page, c)
	page:add_action("give_kit", "Give me the vault kit now",
		"Skips Yasmani: the drill and " .. c.CFG.kit_gift_charges .. " charges, right now.", function()
			if c.KIT.drill then
				c.notice("Bank Heist Mod", "You already have the vault kit (" .. c.KIT.charges .. " charges).")
				return
			end
			c.YAS.at_counter = false
			c.yas_give()
			c.log_("settings: vault kit given from the menu")
		end)
end
