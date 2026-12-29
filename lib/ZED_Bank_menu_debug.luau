-- ZED_BankHeist category: Debug & Visuals
return function(page, c)
	page:add_toggle("debug_overlay", "Show boundary debug overlay",
		"Draws bank boundary diagnostics. Off by default; bank boundary logic remains active.",
		c.SLOW.debug == true, function(on)
			c.SLOW.debug = on
			c.SLOW.save_settings()
			c.log_("boundary overlay " .. (on and "on" or "off"))
		end)
end
