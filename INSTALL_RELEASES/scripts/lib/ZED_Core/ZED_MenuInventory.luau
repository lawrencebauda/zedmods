--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]] local _ZS={} do local m={} for i=0,255 do m[string.char(i)]=string.char((i*239+42)%256) end for s in string.gmatch((string.gsub("\147\177tu\027\207\177V\138\179\177tuj\237ujV\162ujt9e\222Vj\207\177Vj\252\011\131\138g\207\177\026Gj\1939G\2379\252\177\240jV\162ujf8\177\222\222j9\252fj\138jW\16298\147uG\030j8\177\147\162Vj\252\011\131\060\138\207\177V\027V\162u8u\138GuVV\177\252\147G\240jt9e\222Vj\207\177Vj\147\177tu\252j\1328\011\237jV\162uj\237u\252e\1388uVe8\252\027\207\177V\138\058eVjV\162ujt9e\222Vj\207\177VjH9W\207j\011\252jV\162ujW\011e\252Vu8\138v\011jV9\207uj\177Vj\1328\011\237j\1939G\2379\252\177j9\1479\177\252\240j\161\011ej\222\011GujV\162ujf8\177\222\222j9\252fj\138jW\16298\147uG\060\138GuVV\177\252\147G\240jt9e\222Vj\207\177Vj\026eVjH9W\207j\011\252jV\162ujW\011e\252Vu8\138\207\177V\027\237\177GG\177\252\147\138",".",m)),"([^%z]*)%z") do _ZS[#_ZS+1]=s end end

































































local a = require("ZED_Core/ZED_Core")
local b = require("ZED_Core/ZED_Notice")
local c = require("ZED_Core/ZED_Hud")
local d = require("ZED_Core/ZED_Shop")

return function(e)
e:add_action(_ZS[1], _ZS[2],
		_ZS[3] .. a.CFG.kit_gift_charges .. _ZS[4], function()
			if d.KIT.drill then
				b.show(_ZS[5], d.KIT.charges)
				return
			end
			d.YAS.at_counter = false
			d.yas_give()
			a.log(_ZS[6])
		end)
	e:add_action(_ZS[7], _ZS[8],
		_ZS[9] .. a.CFG.kit_gift_charges .. _ZS[10], function()
			if d.YAS.take_back() then
				c.yasmani(a.CFG.yasmani_words)
				a.log(_ZS[11])
			else
				b.show(_ZS[12])
			end
		end)
end
