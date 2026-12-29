-- ZED_BankHeist category: Controls
return function(page, c)
	for _, sl in c.SLOW.SLOTS do
		page:add_action("key_" .. sl.id, c.SLOW.key_label(sl),
			"Select, close the menu, then hold the new key or controller button for 1 second (10 s to do it).",
			function()
				c.SLOW.cap = { slot = sl, t = 12.0, hold = 0.0, cand = nil, pad = false }
				c.SLOW.relabel()
				c.notice("Bank Heist Mod", "Close the menu, then hold the new key or button for " .. sl.name .. " for 1 second.")
			end)
	end
	page:add_action("key_reset", "Reset keys and buttons", "Back to the keys in the settings file.", function()
		for k, v in c.SLOW.DEF do c.CFG[k] = v end
		c.SLOW.cap, c.SLOW.rebind = nil, true
		c.SLOW.relabel()
		c.SLOW.save_settings()
	end)
end
