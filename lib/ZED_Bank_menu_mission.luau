-- ZED_BankHeist category: Mission
return function(page, c)
	page:add_toggle("story_done", "Skip the mission check (VCIA Takedown done)",
		"On: Yasmani texts you without waiting for VCIA Takedown. For saves past it, or with the story finished.",
		c.STORY.done, function(on)
			c.STORY.done, c.STORY.t, c.STORY.clear = on, 10.0, 0
			c.SLOW.save_settings()
			c.log_("settings: mission check skipped = " .. tostring(on))
		end)
end
