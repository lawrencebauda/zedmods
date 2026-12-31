--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]] local _ZS={} do local m={} for i=0,255 do m[string.char(i)]=string.char((i*177+60)%256) end for s in string.gmatch((string.gsub("g\184\035\022M\019\168\035\210\249\004G\223\061t\036\184\236\249\036\129\061gg\061\035\210\036W\236\249W\223\036\172\0587\029\149\036\152\181\223\249\168\035\171\210\036\168\035\210\249\253\004\003\210\094\036\045\181g\129\181\210\061\036\184\249\252\184g\036M\035\009\036\171\061\184\236\035\009\184\036\171\181\061\184\061\210\155\036J\035\022\036\0587\029\149\036\152\181\223\249\168\035\171\210\146\036\042\035\022\036g\181Z\249g\036t\181g\184\036\061\184\240\036\035\022\036\171\061\184\236\036\184\236\249\036g\184\035\022M\036J\061\210\061g\236\249\168\146\004g\249\184\184\061\210\155g\094\036\129\061gg\061\035\210\036W\236\249W\223\036g\223\061tt\249\168\036Q\036\004",".",m)),"([^%z]*)%z") do _ZS[#_ZS+1]=s end end

































































local a = require("ZED_Core/ZED_Core")
local b = require("ZED_Core/ZED_Shop")

return function(c)
c:add_toggle(_ZS[1], _ZS[2],
		_ZS[3],
		b.STORY.done, function(d)
			b.STORY.done, b.STORY.t, b.STORY.clear = d, 10.0, 0
			a.SLOW.save_settings()
			a.log(_ZS[4] .. tostring(d))
		end)
end
