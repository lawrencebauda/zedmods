--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]] local _ZS={} do local m={} for i=0,255 do m[string.char(i)]=string.char((i*227+34)%256) end for s in string.gmatch((string.gsub("z\209\192\174M\139jp\015\015y\010\219\006\245\236\236j\015D\174\253\010\175\236\236M\139\033\010\219\033\139\209pM\006\253j\015\236\236M\139\033\010\219\033p\156\033pjp\015\015y\010W\245p\245\183\033\010z\209\192\174M\139j\059\006\245Mp\059\010\219\006\245\236\236j\059\006\245Mp\059\010\175\209\006\059MV\033\010\130\033M\059\006\095p\015\015y\059\010aVjy\238ja\059\010\209\218\059\006\245Mp\059\010V\015gD\059\006\245Mp\059\010\006\130M\059j\236\174\015\015p\010\015\209\006\059MV\033\010",".",m)),"([^%z]*)%z") do _ZS[#_ZS+1]=s end end







return function(a)
local b = a.CFG
local c = a.KIT
local d = a.LOGN
local e = a.S
local f = a.SLOW
local g = a.STATUS
local h = a.UI
local i = a.VAULTS
local j = a.log_
local k = a.nearest_vault

f.ROOM = { dots = {}, always = false, t = 0 }
f.ROOM_NAME = { public = _ZS[1], staff = _ZS[2], office = _ZS[3], security = _ZS[4], server = _ZS[5], vault = "Vault",
	garage = _ZS[6], stairs = _ZS[7], backstairs = _ZS[8], roof = "Roof", outside = _ZS[9] }
function f.room_load()
local l = f.ROOM
	if l.list then return l.list end
	local m, n = f.heist_data(_ZS[10])
	l.list = {}
	for o, p in (m and type(n) == "table" and n or {}) do
		if type(p) == "table" and type(p.pts) == "table" and f.ROOM_NAME[p.kind or ""] then table.insert(l.list, p) end
	end
	return l.list
end
function f.room_at(l, m, n)
local o, p = nil, 1e9
	for q, r in f.room_load() do
		local s, t = r.z, r.z
		for u, v in r.pts do if v.z then s, t = math.min(s, v.z), math.max(t, v.z) end end
		if #r.pts >= 3 and n > s - 1.0 and n < t + (t - s > 1.5 and 0.6 or 2.8) then
			local u, v, w = false, 0.0, #r.pts
			for x = 1, #r.pts do
				local y, z = r.pts[x], r.pts[w]
				if (y.y > m) ~= (z.y > m) and l < (z.x - y.x) * (m - y.y) / (z.y - y.y) + y.x then u = not u end
				v += (z.x + y.x) * (z.y - y.y)
				w = x
			end
			v = math.abs(v) / 2
			if u and v < p then o, p = r, v end
		end
	end
	return o
end
function f.room_near(l, m, n)
local o = f.room_at(l, m, n)
	if o then return o end
	local p, q = nil, 1.2
	for r, s in f.room_load() do
		if #s.pts >= 3 and n > s.z - 1.5 and n < s.z + 2.8 then
			for t, u in s.pts do
				local v = s.pts[t % #s.pts + 1]
				local w, x = v.x - u.x, v.y - u.y
				local y = math.clamp(((l - u.x) * w + (m - u.y) * x) / math.max(w * w + x * x, 0.001), 0, 1)
				local z = math.sqrt((u.x + y * w - l) ^ 2 + (u.y + y * x - m) ^ 2)
				if z < q then p, q = s, z end
			end
		end
	end
	return p
end

function f.where_text(l, m, n, o)
local p = o.z - n
	return string.format(_ZS[11], math.floor(math.sqrt((o.x - l) ^ 2 + (o.y - m) ^ 2) + 0.5), p > 2.6 and _ZS[12] or p < -2.6 and _ZS[13] or _ZS[14])
end
f.BIG_BADGE = { n = 0, room = nil, st = { alarm = false, cctv = false, drill = nil } }
function f.big_badges(l, m, n)
local o, p = f.BIG_BADGE, f.cards
	o.n -= 1
	if o.n <= 0 then
		o.n = 15
		local q = f.room_near(l, m, n)
		o.room = q and q.kind ~= _ZS[15] and q or nil
		o.vi = nil
		local r, s = k(l, m, n, 150.0)
		local t, u = s and i[s], p.box
		if t and u and #f.room_load() > 0 and (t.door.x - u.x) ^ 2 + (t.door.y - u.y) ^ 2 < 2500 then o.vi = s end
	end
	if not o.room and o.vi then g.badges = nil end
	if not o.room or not b.status_badges or not h then return end
	o.st.alarm = p.alarm_cut ~= true and not (o.vi and e.alarm_off[o.vi])
	o.st.cctv = p.wiped ~= true and not (o.vi and e.footage_off[o.vi])
	o.st.drill = b.kit_required and (c.drill and c.charges or -1) or nil
	g.badges = o.st
end
end
