--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]] local _ZS={} do local m={} for i=0,255 do m[string.char(i)]=string.char((i*247+176)%256) end for s in string.gmatch((string.gsub("\236\206\207\036\036\009\234y\036\035\235\1790\181\179\036\179\037\092\016\092y\016\037\008\151\178A\179F\016G\128\128d\016\241cd\016c\128d\016\014cd\016G\128\016\243d\016yzz\2420\008\151\037\093\009\234y\036\035\235\1790\181\179\036\179\037\092\016\092y\016\037\008\151\178A\179F\016G\128\016\243\016\036y\035\236\179\206\016\179\151\037\008\016\092\207\235\179d\016\151z\092\179\206\016G\128\128\016\243\016yzz\242\016\125\179\064\092\016\151z\092\179\206\016\151\016\206\179\149\092\151\206\092\2420\008\151\037\093\207\178A\009\235y\234\179\009\234y\036\035\235\1790\008\151\037\093\207\178A\009\037\151\178\037\179\036\009\234y\036\035\235\1790\179\206\206y\206\009\149y\035\178\236\009\234y\036\035\235\1790",".",m)),"([^%z]*)%z") do _ZS[#_ZS+1]=s end end





















































local a = require("ZED_Core/ZED_Core")
local b = require("ZED_Core/ZED_Sound")

return function(c)
c:add_action(_ZS[1], a.SLOW.vol_label(), _ZS[2], function()
		local d = a.SLOW.vols[1]
		for e, f in ipairs(a.SLOW.vols) do
			if a.CFG.drill_sound_volume > f + 0.001 then
				d = f
				break
			end
			if e == #a.SLOW.vols then d = a.SLOW.vols[1] end
		end
		a.CFG.drill_sound_volume = d
		c:set_label(_ZS[1], a.SLOW.vol_label())
		a.SLOW.save_settings()
	end)
	c:add_action(_ZS[3], a.SLOW.hack_vol_label(), _ZS[2], function()
		local d = a.SLOW.vols[1]
		for e, f in ipairs(a.SLOW.vols) do
			if a.CFG.hack_sound_volume > f + 0.001 then
				d = f
				break
			end
			if e == #a.SLOW.vols then d = a.SLOW.vols[1] end
		end
		a.CFG.hack_sound_volume = d
		c:set_label(_ZS[3], a.SLOW.hack_vol_label())
		a.SLOW.save_settings()
	end)

	for d, e in a.SLOW.VOLUMES do
		c:add_action(e.id, a.SLOW.volume_label(e), _ZS[4], function()
			local f = math.floor((tonumber(a.CFG[e.id]) or 0) * 10 + 0.5) + 1
			a.CFG[e.id] = f > 10 and 0 or f / 10
			c:set_label(e.id, a.SLOW.volume_label(e))
			a.SLOW.save_settings()
			if e.id == _ZS[5] then b.puzzle_move() elseif e.id == _ZS[6] then b.puzzle_cancel() elseif e.id == _ZS[7] then b.error() end
		end)
	end
end
