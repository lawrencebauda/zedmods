--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]]
local Core = require("ZED_Core/ZED_Core")
local Sound = require("ZED_Core/ZED_Sound")

return function(page: any): ()
	page:add_action("drill_volume", Core.SLOW.vol_label(), "Select to change: 100, 75, 50, 25, 10 %, off.", function()
		local nxt = Core.SLOW.vols[1]
		for i, v in ipairs(Core.SLOW.vols) do
			if Core.CFG.drill_sound_volume > v + 0.001 then
				nxt = v
				break
			end
			if i == #Core.SLOW.vols then nxt = Core.SLOW.vols[1] end
		end
		Core.CFG.drill_sound_volume = nxt
		page:set_label("drill_volume", Core.SLOW.vol_label())
		Core.SLOW.save_settings()
	end)
	page:add_action("hack_volume", Core.SLOW.hack_vol_label(), "Select to change: 100, 75, 50, 25, 10 %, off.", function()
		local nxt = Core.SLOW.vols[1]
		for i, v in ipairs(Core.SLOW.vols) do
			if Core.CFG.hack_sound_volume > v + 0.001 then
				nxt = v
				break
			end
			if i == #Core.SLOW.vols then nxt = Core.SLOW.vols[1] end
		end
		Core.CFG.hack_sound_volume = nxt
		page:set_label("hack_volume", Core.SLOW.hack_vol_label())
		Core.SLOW.save_settings()
	end)

	for _, V in Core.SLOW.VOLUMES do
		page:add_action(V.id, Core.SLOW.volume_label(V), "Select to change: 10 % louder each time, after 100 % off. Kept after a restart.", function()
			local now = math.floor((tonumber(Core.CFG[V.id]) or 0) * 10 + 0.5) + 1
			Core.CFG[V.id] = now > 10 and 0 or now / 10
			page:set_label(V.id, Core.SLOW.volume_label(V))
			Core.SLOW.save_settings()
			if V.id == "hacking_move_volume" then Sound.puzzle_move() elseif V.id == "hacking_cancel_volume" then Sound.puzzle_cancel() elseif V.id == "error_sound_volume" then Sound.error() end
		end)
	end
end
