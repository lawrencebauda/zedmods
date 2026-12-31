--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]] local _ZS={} do local m={} for i=0,255 do m[string.char(i)]=string.char((i*233+159)%256) end for s in string.gmatch((string.gsub("\125\214\203f\136\192P\191\214\091Er\202\185\148\225P\024\217\203Pf\247\125r\091\202\217\125\214\203f\136\217P\191\214\091Er\202\185\093\091r\024\180\217\203r\247\236\217\203Pf\247\125r\091\202\217\125\058r\136\247P\180\013\058\036\180\183\2170\047\047\217\203\202\217\125\214\047rfE\013\060\217\203r\247\236\217\203Pf\247\125r\091\202\217EP\136\058\036\217\091\214\158r\058\247\180\217r\036\013\058\191\214\183\185\203Pf\247\125r\091\202\217P\191\214\091Er\202\217\185\202r\180\158r\247\058\192EPf\125\185\148\225P\024\217\170r\180\158r\247\058H\180\217\158\214\180\180r\136\214\217\161\047\058\091\180\013\217\203r\247\236\005\217EPf\125\250\1850\247E\202\217\013\225\214\217\169\058\036\013f\091\214\217r\247\125\217\013\225\214\217\013\214q\013\180\005\217\247P\013\225\058\247\136\217\058\180\217\136\058\191\214\247\217P\091\217\180r\191\214\125\183\217\004EP\180\214\217\013\225\214\217\158\214\247f\217\013P\217\180\214\214\217\058\013\183\185\202r\180\158r\247\058\192\203r\247\236\180\185\148\225P\024\217\170r\180\158r\247\058H\180\217\158\214\180\180r\136\214\217\161\013\225\091\214\214\217\203r\247\236\180\250\185\036r\091\125\192\047P\036f\180\185\171r\247\236\217\036r\091\125\180\217\058\247\217\015P\036f\180\227\217\247\214q\013\217EPP\236\185hP\214\180\217\013\225\091Pf\136\225\217\013\225\214\217t\038\217EPP\236\180\217\013\225\214\217\136r\158\214\217\225r\180\217\047P\091\217\015P\036f\180\183\217\237\214EE\217\024\225\058\036\225\217\247f\158\203\214\091\217\047\058\013\180\005\217P\091\217\180\214\013\217\036r\091\125\192\047P\036f\180\192EPP\236\183\185\171r\247\236\217\036r\091\125\180\217\058\247\217\015P\036f\180\227\217EPP\236\217\185",".",m)),"([^%z]*)%z") do _ZS[#_ZS+1]=s end end

































































local a = require("ZED_Core/ZED_Core")
local b = require("ZED_Core/ZED_ESP")
local c = require("ZED_Core/ZED_Hud")
local d = require("ZED_Core/ZED_Focus")

return function(e)
e:add_toggle(_ZS[1], _ZS[2],
		_ZS[3],
		b.borders == true, function(f)
			b.borders = f
			a.SLOW.save_settings()
			a.log(_ZS[4] .. (f and "on" or "off"))
		end)
	if a.CFG.debug_esp == true then
		e:add_action(_ZS[5], _ZS[6],
			_ZS[7], function() c.yasmani(a.CFG.yasmani_loud) end)
		e:add_action(_ZS[8], _ZS[9],
			_ZS[7], function() c.yasmani(a.CFG.yasmani_banks) end)
		e:add_action(_ZS[10], _ZS[11],
			_ZS[12], function()
				local f = d.next_look()
				pcall(function() e:set_label(_ZS[10], _ZS[13] .. f) end)
			end)
	end
end
