-- ZED_BankHeist category: Audio
return function(page, c)
	page:add_action("drill_volume", c.SLOW.vol_label(), "Select to change: 100, 75, 50, 25, 10 %, off.", function()
		local nxt = c.SLOW.vols[1]
		for i, v in ipairs(c.SLOW.vols) do
			if c.CFG.drill_sound_volume > v + 0.001 then
				nxt = v
				break
			end
			if i == #c.SLOW.vols then nxt = c.SLOW.vols[1] end
		end
		c.CFG.drill_sound_volume = nxt
		page:set_label("drill_volume", c.SLOW.vol_label())
		c.SLOW.save_settings()
	end)
	page:add_action("hack_volume", c.SLOW.hack_vol_label(), "Select to change: 100, 75, 50, 25, 10 %, off.", function()
		local nxt = c.SLOW.vols[1]
		for i, v in ipairs(c.SLOW.vols) do
			if c.CFG.hack_sound_volume > v + 0.001 then
				nxt = v
				break
			end
			if i == #c.SLOW.vols then nxt = c.SLOW.vols[1] end
		end
		c.CFG.hack_sound_volume = nxt
		page:set_label("hack_volume", c.SLOW.hack_vol_label())
		c.SLOW.save_settings()
	end)
end
