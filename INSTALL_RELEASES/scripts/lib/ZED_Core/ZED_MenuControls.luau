--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]] local _ZS={} do local m={} for i=0,255 do m[string.char(i)]=string.char((i*151+161)%256) end for s in string.gmatch((string.gsub("\030\220\237\220\142\037\045Y\142\237b\254\220Y\037Q\220Y\020\220\059L\045Y\037Q\220\059YQb\237\181Y\037Q\220Y\059\220\154Y\198\220\232Yb\215Y\142b\059\037\215b\237\237\220\215YgL\037\037b\059Y\003b\215Y\240Y\254\220\142b\059\181Y\145\240\201Y\254Y\037bY\181bYx\037\184\123y\198\220\232\242Qb\237\181y\198\220\232\242\215\220\254\220\037y\247\220\254\220\037Y\198\220\232\254Y\064\059\181YgL\037\037b\059\254y\135\064\142\198Y\037bY\037Q\220Y\198\220\232\254Yx\059Y\037Q\220Y\254\220\037\037x\059\042\254Y\003x\237\220\123y",".",m)),"([^%z]*)%z") do _ZS[#_ZS+1]=s end end

































































local a = require("ZED_Core/ZED_Core")
local b = require("ZED_Core/ZED_Notice")
local c = require("ZED_Core/ZED_Hud")

return function(d)
for e, f in a.SLOW.SLOTS do
		d:add_action("key_" .. f.id, a.SLOW.key_label(f),
			_ZS[1],
			function()
				a.SLOW.cap = { slot = f, t = 12.0, hold = 0.0, cand = nil, pad = false }
				a.SLOW.relabel()
				b.show(_ZS[2], f.name)
			end)
	end
	d:add_action(_ZS[3], _ZS[4], _ZS[5], function()
		for e, f in a.SLOW.DEF do a.CFG[e] = f end
		a.SLOW.cap, a.SLOW.rebind = nil, true
		a.SLOW.relabel()
		a.SLOW.save_settings()
	end)
end
