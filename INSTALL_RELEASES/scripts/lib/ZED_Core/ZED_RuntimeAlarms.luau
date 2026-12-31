--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]] local _ZS={} do local m={} for i=0,255 do m[string.char(i)]=string.char((i*177+31)%256) end for s in string.gmatch((string.gsub("\2556\1743\038C13\226\255\012Q\226\093\226C\174\139Q\135\2266\093\229Q1\255P\064j\255\229\038Cw\038C\038\255\132\0381",".",m)),"([^%z]*)%z") do _ZS[#_ZS+1]=s end end

































































local a = require("ZED_Core/ZED_Core")
local b = require("ZED_Core/ZED_Sound")
local c = require("ZED_Core/ZED_NPC")

return function(d)
 local e, f, g, h = a.VAULTS, a.S, a.SLOW, d.save_state
 local i, j = a.log, b.alarm
function g.trip_vault_alarm(k, l, m, n, o, p, q)
local r = g.heist


	if type(k) ~= _ZS[1] or k % 1 ~= 0 or not e[k] then return end


	if r.rung[k] and not q then return end




	c.evacuate(k)
	i(_ZS[2] .. k)
	if not p then
		local s = e[k]
		if s and s.door then
			j(s.door.x, s.door.y, s.door.z)
		else
			j(m, n, o)
		end
	end
	local s = q and g.fixed(_ZS[3]) and next(r.timers) ~= nil and not r.timers[k]
	if not r.rung[k] or q then g.first_alarm(k, m, n, q == true) end
	r.timers[k], r.rung[k] = nil, true
	if not s then
		r.focus = k
		r.fires[k] = 1.2
	end
	f.alarm_off[k] = nil
	if not r.zones[k] and not r.responses[k] then
		g.response_make(k)
	end
	h()
end
end
