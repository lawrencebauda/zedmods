--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]] local _ZS={} do local m={} for i=0,255 do m[string.char(i)]=string.char((i*45+244)%256) end for s in string.gmatch((string.gsub("\219\1396i\236\128\2130\252\139G\162\128A\139\128\247i\162\128\2136A\139\128iG\162\252\139i\247\037\236\247\196\1396\230\2366\252i\031Q\247\219Az\213\247\1396A\139\179i\162\031\18806iXX\247XGG\236\247X\037\139iA\18806iXX\247\037\219\213\247i0X\213\247X\037\139iA\18806iXX\247\230A\219\213\247i0X\213\247X\037\139iA\18806iXX\247\213\162\128\2136\247X\037\139iA\18806iXX\247\213\020i\128\247X\037\139iA\188\162\037\253\230\2136\188\172\020\161\0475\155\161\064\161\161F\212QFQ\138\212\212\188\179\162\213\213X\030\0920Go\162\092i\162\092\149bQz\092\219\092\132\1490\092\236i\139\128\0376\213\219\041\024\092\149b\246z\092\253\092A\1620\092\149b\172z\0920\213\0316\213\213\219\092G\162\128G\092\128\196\213\092\213\020A\139\128\092\219\236G\128\092G\162\092\128\196\213\092oA\185\18806iXX\092A\162i\253\030\0920i\139\128\0920i0\092\162G\128\092XGA0\188A\162i\253\247\202A6iA\162\128\155\188\219\1286i\162\031\18806iXX\092A\162i\253\030\092\188\092\236XA\185i\162\031\013\188\092\236XA\185i\162\031\092\132\202A6iA\162\128\092\188\0920i0\092\162G\128\092\236XA\185\188",".",m)),"([^%z]*)%z") do _ZS[#_ZS+1]=s end end

































































local a = require("ZED_Core/ZED_Core")

local function b()
local c, d, e, f = a.CFG, a.N, a.log, a.nat
local g = _ZS[1]
local h = { _ZS[2], _ZS[3], _ZS[4] }
local i = _ZS[5]
local j = _ZS[6]

local function k(l)
local m = vise.joaat(l)
	if m < 0 then m = m + 4294967296 end
	return m
end

local l = {
	{ name = "loop", dur = -1, flags = 1 },
	{ name = "hold", dur = -1, flags = 2 },
}
local m = 0.25

local function n(o, p, q)
local r = buffer.create(0x200)
	buffer.writeu32(r, 0x08, o)
	buffer.writeu32(r, 0x0C, p)
	buffer.writef32(r, 0x10, 0.0)
	buffer.writef32(r, 0x14, 1.0)
	buffer.writef32(r, 0x18, 1.0)
	local s = q.blend or m
	buffer.writef32(r, 0x20, s)
	buffer.writef32(r, 0x24, s)
	buffer.writei32(r, 0x28, q.dur)
	buffer.writeu32(r, 0x38, q.flags)
	buffer.writef32(r, 0x50, q.over or s)
	return r
end

local o = { playing = false, tried = false, clip = "" }

vise.on_tick(function(p)
	o.clock = (o.clock or 0) + (p or 0)
end)


local function p(q, r, s, t, u, v)

local w, x = o.clock or 0, 0
	while (o.clock or 0) - w < u and x < 600 do
		vise.wait(0)
		x += 1
		if type(v) == _ZS[7] then f(d.SET_ENTITY_HEADING, q, v) end
		if f(d.IS_PLAYING_ANIM, q, r, s, 3) ~= true then
			if x > 20 then break end
		else
			local y = f(d.ANIM_TIME, q, r, s)
			if type(y) == _ZS[7] and y >= t then break end
		end
	end
end





local q = { _ZS[8], "h->b" }
local function r(s, t)
local u = o.kneel_to
	o.kneel_to = nil
	local v = k(j)
	local function w(x, y)
local z = n(t, v, { dur = -1, flags = 2, blend = y, over = y > 0 and -1.0 or 0.0 })
		buffer.writef32(z, 0x10, x)
		buffer.writef32(z, 0x14, 0.001)
		f(d.PLAY_SCRIPTED_ANIM, s, z)
	end
	local x, y, z = f(d.GET_ENTITY_COORDS, s, true)
	local A = f(d.GET_ENTITY_HEADING, s)
	local B = u and type(x) == _ZS[7] and type(A) == _ZS[7]
	local C = B and math.atan2(math.sin(u.h - A), math.cos(u.h - A)) or 0.0
	local D, E = math.clamp(tonumber(c.kneel_from) or 0.9, 0.3, 0.98), 0.25
	local F = math.clamp(tonumber(c.kneel_seconds) or 1.6, 0.4, 5.0)
	w(D, E)
	local G, H = o.clock or 0, 0
	while H < 900 do
		vise.wait(0)
		H += 1
		if f(q, s) == true then break end
		local I = (o.clock or 0) - G
		local J = math.min(1.0, I / (E + F))
		if B then
			local K = J * J * (3 - 2 * J)
			f(d.SET_COORDS, s, x + (u.x - x) * K, y + (u.y - y) * K, z, false, false, false, 0.0)
			f(d.SET_ENTITY_HEADING, s, A + C * K)
		end
		if I > E then
			local K = math.min(1.0, (I - E) / F)
			w(math.max(0.01, D * (1.0 - K * K * (3 - 2 * K))), 0.0)
		end
		if J >= 1.0 then break end
	end
	e(string.format(_ZS[9], (o.clock or 0) - G, H,
		B and math.sqrt((u.x - x) ^ 2 + (u.y - y) ^ 2) or 0.0, math.deg(C)))
end

local function s(t)
o.playing = false
	if not c.drill_anim then return false end
	local u = k(g)
	f(d.REQ_ANIM_DICT, u)
	local v = false
	for w = 1, 120 do
		if f(d.ANIM_DICT_LOADED, u) == true then v = true break end
		vise.wait(0)
	end
	if not v then
		e(_ZS[10])
		return false
	end
	local w = {}
	local x, y = pcall(vise.storage.get, _ZS[11])
	if x and type(y) == _ZS[12] then
		for z, A in ipairs(l) do if A.name == y then w[#w + 1] = A end end
	end
	if #w == 0 then w = l end
	if c.enter_anim then
		local z = k(i)
		local A = f(d.GET_ENTITY_HEADING, t)
		f(d.PLAY_SCRIPTED_ANIM, t, n(u, z, { name = "enter", dur = -1, flags = 2 }))
		for B = 1, 12 do vise.wait(0) end
		local B = f(d.IS_PLAYING_ANIM, t, u, z, 3) == true
		e(_ZS[13] .. i .. _ZS[14] .. tostring(B))
		if B then p(t, u, z, c.enter_cut, c.enter_max_seconds, A) end
	end
	if not c.enter_anim then r(t, u) end
	for z, A in ipairs(h) do
		local B = k(A)
		for C, D in ipairs(w) do
			f(d.PLAY_SCRIPTED_ANIM, t, n(u, B, { dur = D.dur, flags = D.flags, over = not c.enter_anim and -1.0 or nil }))
			for E = 1, 12 do vise.wait(0) end
			if f(d.IS_PLAYING_ANIM, t, u, B, 3) == true then
				e(_ZS[13] .. A .. _ZS[15] .. D.name .. ")")
				pcall(vise.storage.set, _ZS[11], D.name)
				o.playing = true
				o.clip = A
				o.heading = f(d.GET_ENTITY_HEADING, t)
				return true
			end
		end
		e(_ZS[13] .. A .. _ZS[16])
	end
	o.tried = true
	return false
end
 return { DRILL_DICT=g, DRILL_CLIPS=h, DRILL_ENTER=i, DRILL_EXIT=j, j32=k, ANIM_VARIANTS=l, ANIM_BLEND=m, anim_params=n, ANIM_STATE=o, wait_clip=p, play_drill_anim=s }
end


local c= nil
return function()
if c == nil then c = b() end
	return c
end
