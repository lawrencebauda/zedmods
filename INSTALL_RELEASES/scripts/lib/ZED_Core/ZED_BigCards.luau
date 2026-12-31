--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]] local _ZS={} do local m={} for i=0,255 do m[string.char(i)]=string.char((i*185+46)%256) end for s in string.gmatch((string.gsub("\018\154\061H\216\191\1986\227\043\180\043\061Z\198\155O\173b\201\255d\237l\130\237o\093\255d\147v\035b\018\154O\061O\191\180\0616Z6\173\180O6\209\0366b\201\255d\237l\130\212\046K\064\165b\018\154H\227\173\22766\180\180\198\018Z\209Z\2096Hb\201\255d\237l\130\237od\136odb\018\154O\180\155\180\216\227\209\043\061O\043\209\2096O\198b\165o\035\093Kd\230\130\155b\018\154O\191\043\043OZH\180O\180\216\191\180\043HHb\165o\035\093Kd\230\130\036b\018\154\036\227\036\155\043\155\209Z\036O\018\191\043\018\209\227b\165o\035\093Kd\230\130\173b\018\1546\180\043\209H\227\227\216\198O6\209\191\155\209\173b\165o\035\093Kd\230\1306b\018\154\216H\155\018\0366\216\216\209H\209H6\191\018\209b\165o\035\093Kd\230\130\191b\018\154\191\191\173O\216\209\043\227\198O\209\155O\198\155\180bs\198\130\093Kd\230b\018\154\036\180\198H\180\061\216\227\209\191\036\180\198\216\227\036b\212K\064\165\130\093Kd\230b\237\1559\093Kd\230b\018\154\061\061\173O6\180\191\209\180\209\061O6\036\043\180b\010\238\248\173\036w\144b\212\147\129\130\212K\064\165l\130\212K\093\165\130v\201\130v\010o\130\237vKdv\238\130b\212\147\1299\017\147dob\212\147\1299\093\093v\136b\212\147\1299\093Kd\230b\237\010o\130\046o\248v\130v\010o\130\212K\064\165b\093Kd\230\237l\130v\010o\130K\046Kd\183\130\147\237\130\093\255v\130\201\064\130v\010o\130d\201\201\248bK\046Kd\1839\093\255vb\010o\147\237v9\183Kd\165\237b\010o\147\237v9\248\147\1549\046o\136o\046\237b\237od\136odb\237\2099\093Kd\230b\093Kd\230\237l\130\183Kd\165\237\130\093\010K\064\129o\230\130v\201\130v\010o\130v\017\201\130\046o\136o\046\237b\237H9\093\010Kd\129ob\064\255\183\212odb\237\1919\237od\136odb\237\0369K\046Kd\183b\23769\201\248\248\147\093ob\230\201\201d9\201\212\028b\237vd\147\064\129b\018\154\018\018\018\018\018\018\018\018\018\018\018\018\018\018\018\018b\047\000\036\248\130\047\000\036\248\130\047\000\036\248b\093Kd\2309\046K\237vb\093Kd\230\237l\130\047\237\130\046\147o\237\130\201\064\130\237R\201v\130\047\230\130\201\248\130\047\230b\018\154\180\209\061\216\018\018\043\043\173\191\061\036Z6H\061b\018\154\043\036O\198\209Z\209\036\155\043Z\173\216H\180\227b\093\046\201\237o\237vb\018\154\173\180\216\180\061\018\061\198\198\227\173\155Z\198\180\036b\010w\144\255\173\036b\165o\035RK\230\130\237oKd\093\010l\130\047\237\130\237\147\172o\130\047\000\036\248\130\154\130\047\000\036\248\130\154\130\047\000\036\248\238\130\147\064vodK\093v\147\201\064\130\047\237b\237\183K\046\046\130\201\212\028o\093v\130\017\147v\010\130K\130Rd\201\183Rvb\018\154\036\216\043\180\191Z\155Z\036\1736\209\036\036\036\043b\255H6\238\212\255\248\238\212\255\248w\144b\018\154Z\018\173\198\061\061O\209H\216\209\173O\061O\180b\018\154\155\018O\198\227\180\216\036\036\216\155\209\2096\209\061b\018\154\227\0186\209H\043\191\173\061\036HH\216\191\198Hb\018\1546Z\227O\173\198\209\209\227\180\061\209O\180H\216b\018\154O\198OH6O\061\209\018H\180\043O\1556\018b\018\154\209\209\198H\0436\2166OO\216\209\155\061\061\036bv\010o\130\129K\183oA\237\238\130\047\000\036\248\130\154\130\047\000\036\248\130\154\130\047\000\036\248\130\183b\010o\147\237v9doK\230odb\018\154\036\061\216\209\018\216\036\216\018\061H\216\191\173ZZb\018\154\216\036\018H\198Z\018\180\036\198\036H\155\216\180\173b\136\173\238\147\173\036\238\147\173\036\238\147\173\036\238\248\173\036\238\248\173\036w\144b\018\154Z\227\018\227\198O\061\191\061\018\061\209\191H\209\043b\136\173\238\248\173\036\238\255H6\238\212w\144b\018\154\0186\061\173\180\180\198\227\216\227H\209\180\2096\061b\136\173\238\248\173\036\238\255H6\238\212\238\212w\144b\018\154\2096H\191\155\036\227\036\061H\198\227\018\191\061\173b\018\154\043\216\155\061H\0366\0616Z\1736\173\155\227Ob\018\154\191\216\173\018O\227\018\155\173O6\216\173\043\036\209b\130\047\237\047\237\130\047\000\036\248\130\183b\130\202v\010o\130\129K\183oA\237\238\130\010\147\230\230o\064SbdoK\230odl\130b\130\201\046\230\130\201\064o\202\237S\130do\183\201\136o\230lb\201\255d\130doK\230od\130\147\237\130v\010odob\201\255d\130doK\230od\130\147\237\130\064\201v\130\147\064\237vK\046\046o\230\130\201d\130\230\147\230\130\064\201v\130\237RK\017\064\238\130v\010o\130\129K\183oA\237\130\165o\035RK\230\130\237vK\035\237bv\010o\130\183\201\230o\046\130\230\147\230\130\064\201v\130\046\201K\230\238\130vd\035\130bK\237\165o\230\130\248\201d\238\130\212\255v\130\064\201v\130v\010odo\130\035ov\238\130vd\035\130bv\010o\130\129K\183oA\237b\130doK\230od\130R\046K\093o\230\130\202b\046\201\093\165o\230bS\238\130\165o\035RK\230\130\230oRv\010\130\047\000\173\248\238\130doK\230od\130\047\000\036\248\130\154\130\047\000\036\248\130\154\130\047\000\036\248b\165o\035RK\2309\183\201\230obdoK\230odbdoK\230od\036b\201v\010od\130\237\147\230ob\165o\035RK\230l\130\064\201\064o\130\064o\154v\130v\201\130b\165o\035RK\230l\130\047\237\130\064o\154v\130v\201\130\047\237\130\202\047\237S\238\130\201d\147\129\147\064\130\047\000\036\248\238\130\047\000\036\248\238\130\047\000\036\248\130\010oK\230\147\064\129\130\047\000\036\248\238\130\183\147\230\230\046o\130\047\000\036\248\238\130\047\000\036\248\238\130\047\000\036\248bv\010o\130\129K\183oA\237\130\201\017\064b\165o\035RK\230\130Kv\130b\093Kd\230\237l\130\201\255d\130\201\017\064\130\183\201\230o\046\130\248\201d\130b\130\230\147\230\130\064\201v\130\046\201K\230\238\130\255\237\147\064\129\130v\010o\130\129K\183oA\237\130\165o\035\093Kd\230b\093Kd\230\237l\130\047\237\130KRRoKdo\230\130K\248vod\130\047\230\130\248dK\183o\237b\093Kd\230\237l\130\047\237\130\064\201v\130\248\201\255\064\230\130K\248vod\130\093doKvol\130\183\201\230o\046\130\047\237\130\046\201K\230o\230\130\047\237\238\130\093doKvo\130K\064\237\017odo\230\130\047\237\238\130\047\230\130\201\212\028o\093v\202\237S\130\017\147v\010\147\064\130\155\000\191\130\183b\093Kd\230\237l\130\047\237\130\202\047\237S\130Kv\130\047\000\036\248\238\130\047\000\036\248\238\130\047\000\036\248l\130\047\237\238\130\237\147\172o\130\047\000\173\248\130\154\130\047\000\173\248\130\154\130\047\000\173\248b\230\147\230\130\064\201v\130\237RK\017\064b",".",m)),"([^%z]*)%z") do _ZS[#_ZS+1]=s end end








return function(a)
local b = require("ZED_Core/ZED_Focus")
local c = require("ZED_Core/ZED_Props")
local d = require("ZED_Core/ZED_Notice")
local e = require("ZED_Core/ZED_Prompts")
local f = require("ZED_Core/ZED_NPC")
local g = a.ACQ
local h = a.CFG
local i = a.LOGN
local j = a.N
local k = a.S
local l = a.SLOW
local m = a.VAULTS
local n = a.dist
local o = a.log_
local p = a.nat
local q = a.save_state
local r = a.wp_drop

l.CARD_KIND = { s1_card = "card1", s3_card = "blank" }
l.CARD_NAME = { card1 = e.CARDS.card1, card2 = e.CARDS.card2, blank = e.CARDS.blank, any = e.CARDS.any }

function l.has_card(s)
local t = l.cards.have
	if s == "any" then return t.card1 == true or t.card2 == true end
	return t[s] == true
end
l.CARD_LOOKS = {
	{ _ZS[1], _ZS[2], own = true },
	{ _ZS[3], _ZS[4], own = true },
	{ _ZS[5], _ZS[6], own = true },
	{ _ZS[7], _ZS[8] },
	{ _ZS[9], _ZS[10] },
	{ _ZS[11], _ZS[12] },
	{ _ZS[13], _ZS[14] },
	{ _ZS[15], _ZS[16] },
	{ _ZS[17], _ZS[18] },
	{ _ZS[19], _ZS[20] },
}
l.CARD_PLAN_B = 4
function l.card_look(s)
if l.cards.fall[s.kind] then return l.CARD_PLAN_B end
	if s.skin then for t, u in l.CARD_LOOKS do if u[1] == s.skin then return t end end end
	return s.kind == _ZS[21] and 1 or 2
end
l.cards = { all = {}, pick = {}, swept = {}, t = 0, have = {}, open = {}, shut = {}, pos = {}, ent = {}, try = {}, list = {}, doors = {}, fall = {}, pad = {}, pad_n = {} }

b.watch("cards", function()return l.cards.ent end, h)
function l.card_drop(s)
local t = l.cards
	local u = t.ent[s]
	b.drop(u)
	t.ent[s], t.try[s] = nil, nil
	if t.old then t.old[s] = nil end
	l.kill(u)
end
function l.card_pose(s, t)
local u = l.CARD_LOOKS[l.card_look(s)]
	local v, w, x = l.gar_size(u[1])
	if u.own then v, w, x = 0.086, 0.054, 0.001 end
	p(j.SET_COORDS, t, s.x, s.y, s.z + 0.01, false, false, false, 0.0)
	local y, z = 0.0, 0.0
	if w < v and w < x then y = math.pi / 2 elseif v < w and v < x then z = math.pi / 2 end
	if s.up == true then y += math.pi / 2 end
	p(j.SET_ROT, t, y, z, s.h or 0.0, 2, false)
	l.gar_call(_ZS[22], _ZS[23], t, 1.6)
end
function l.big_fresh(s)
local t = l.cards
	i.n = 0
	o(_ZS[24] .. s)
	l.REST.wiped, l.NAT.base = t.wiped == true, nil
	l.NAT.got = 0
	t.have, t.open, t.shut, t.try, t.fall, t.forced, t.native_alarm = {}, {}, {}, {}, {}, {}, nil
	t.closing, t.relock, t.drive, t.started, t.switch = {}, {}, {}, {}, {}
	for u in l.CARD_KIND do l.card_mix(u) end
	for u, v in { _ZS[25], _ZS[26], _ZS[27] } do l.TRY[v] = nil end
	l.try_save()
	if f.CROWD.react then f.eye_reset(s) end
	l.WIRE.hits, l.WIRE.w = 0, nil
	t.alarm_cut, t.wiped = nil, nil
	l.big_clock_set(nil)
	l.song_stop()
	l.roof_alarm(false)
	l.big_wiped(false)
	if l.BANG.blown then t.reshut = true end
end
function l.big_leave(s, t, u, v)
local w, x = l.cards, l.cards.box or l.cards.charge
	if not x then return end
	local y = n(t, u, v, x.x, x.y, x.z)
	if y > h.leave_radius * 2 then
		if next(w.have) ~= nil or next(w.open) ~= nil or w.alarm_cut or w.wiped or (l.NAT.got or 0) > 0 or (l.BANG.blown and not w.reshut) then l.big_fresh(_ZS[28]) end
	elseif w.reshut and y < 60.0 then
		w.reshut = nil
		l.bang_shut(s)
	end
end
function l.roof_alarm(s)
local t = l.cards
	local u = t.box
	if not u then return end
	for v, w in m do
		if w.door and (w.door.x - u.x) ^ 2 + (w.door.y - u.y) ^ 2 < 2500 then
			if w.pc then w.pc.r = -1 end
			if s ~= nil and (k.alarm_off[v] == true) ~= s then
				k.alarm_off[v] = s or nil
				q()
			end
		end
	end
end
function l.big_wiped(s)
local t = l.cards
	local u = t.rack or t.box
	if not u or s == nil then return end
	for v, w in m do
		if w.door and (w.door.x - u.x) ^ 2 + (w.door.y - u.y) ^ 2 < 2500 and (k.footage_off[v] == true) ~= s then
			k.footage_off[v] = s or nil
			q()
		end
	end
end
function l.roof_cut(s, t)
local u = l.cards
	r("card")
	l.place(s, t, l.WIRE_CLIP, function()
		l.wire_start(s, { x = t.x, y = t.y, z = t.z, key = _ZS[25] }, function()
			u.alarm_cut = true
			local v = tonumber(h.big_heist_seconds) or 300
			if v > 0 and not f.EYE.alarm then l.big_clock_set(v) end
			l.roof_alarm(true)
			i.n = 0
			o(_ZS[29])
			d.show(_ZS[30])
		end)
	end)
end
function l.card_read()
local s = l.cards
	local t, u = l.heist_data(_ZS[31])
	s.list, s.doors, s.all = {}, {}, {}
	if not t or type(u) ~= "table" then return end
	local v, w = l.heist_data(_ZS[32])
	if not (v and w == true) then
		local x = nil
		for y, z in u do
			if type(z) == "table" then
				if z.role == "card3" or z.role == "card2" then z.role = "card1"
				elseif z.role == _ZS[33] then z.role = "card2" end
				if z.kind == _ZS[34] then x = z end
			end
		end
		if x then
			for y = #u, 1, -1 do if type(u[y]) == "table" and u[y].kind == _ZS[21] then table.remove(u, y) end end
			x.kind = _ZS[21]
		end
		pcall(vise.storage.set, _ZS[31], u)
		pcall(vise.storage.set, _ZS[32], true)
		o(_ZS[35])
	end
	s.office, s.box, s.rack, s.charge = nil, nil, nil, nil
	for x, y in u do if type(y) == "table" and y.kind == _ZS[36] and type(y.x) == _ZS[37] then s.charge = y end end
	for x, y in u do if type(y) == "table" and y.kind == _ZS[38] and type(y.x) == _ZS[37] then s.rack = y end end
	for x, y in u do if type(y) == "table" and y.kind == _ZS[39] and type(y.x) == _ZS[37] then s.box = y end end
	if s.box and not s.fresh then
		s.fresh = true
		if not s.alarm_cut then l.roof_alarm(false) end
		if not s.wiped then l.big_wiped(false) end
	end
	l.big_wiped(s.wiped == true and true or nil)
	l.roof_alarm(s.alarm_cut == true and true or nil)
	for x, y in u do if type(y) == "table" and y.kind == _ZS[40] and type(y.x) == _ZS[37] then s.office = y end end
	for x, y in u do
		if type(y) == "table" and type(y.x) == _ZS[37] then
			if l.CARD_KIND[y.kind] and y.aim then table.insert(s.all, y)
			elseif y.kind == _ZS[41] and type(y.door_id) == _ZS[42] and y.door_id ~= _ZS[43] and y.door_id ~= "nil" then
				l.door_mark(y)
				if l.CARD_NAME[y.role or ""] then table.insert(s.doors, y) end
			end
		end
	end
	for x, y in l.door_own(u) do table.insert(s.doors, y) end
	for x in l.CARD_KIND do
		local y, z = l.card_spots(x), nil
		for A, B in y do if l.card_key(B) == s.pick[x] then z = B end end
		if not z and #y > 0 then z = l.card_mix(x) end
		if z then table.insert(s.list, z) end
	end
end
function l.card_key(s)return string.format(_ZS[44], s.x, s.y, s.z) end
function l.card_spots(s)
local t = {}
	for u, v in l.cards.all do if v.kind == s then table.insert(t, v) end end
	return t
end
function l.card_mix(s)
local t = l.cards
	local u = l.card_spots(s)
	if #u == 0 then return nil end
	local v, w = pcall(vise.storage.get, _ZS[45])
	w = v and type(w) == "table" and w or {}
	local x = math.random(#u)
	if #u > 1 and l.card_key(u[x]) == w[s] then x = (x - 1 + math.random(#u - 1)) % #u + 1 end
	t.pick[s] = l.card_key(u[x])
	w[s] = t.pick[s]
	pcall(vise.storage.set, _ZS[45], w)
	l.card_drop(s)
	t.swept = {}
	o(string.format(_ZS[46], s, x, #u))
	return u[x]
end
function l.card_sweep(s, t, u, v)
local w = l.cards
	for x, y in w.all do
		local z = y.kind .. l.card_key(y)
		if not w.swept[z] and l.card_key(y) ~= w.pick[y.kind] and n(t, u, v, y.x, y.y, y.z) < 25.0 then
			w.swept[z] = true
			for A, B in l.scan_near(s, y.x, y.y, y.z, 0.4) do
				local C = "0x" .. string.upper(string.sub(B.m, 3))
				for D, E in l.CARD_LOOKS do
					if C == E[1] and B.e ~= w.ent.s1_card and B.e ~= w.ent.s3_card then l.kill(B.e) end
				end
			end
		end
	end
end
l.KEYPADS = { [_ZS[47]] = true, [_ZS[48]] = true }
function l.keypad_find(s, t)
for u, v in l.scan_near(s, t.x, t.y, t.z, 2.6) do
		local w = "0x" .. string.upper(string.sub(v.m, 3))
		if l.KEYPADS[w] then return { e = v.e, x = v.x, y = v.y, z = v.z, m = w, how = "list" } end
	end
	for u in l.KEYPADS do
		if p(j.OBJ_EXISTS, t.x, t.y, t.z, 2.6, u, false) == true then
			local v = c.near(t.x, t.y, t.z, 2.6, u)
			if v ~= nil and vise.native.handle_valid(v) then
				local w, x, y = p(j.GET_ENTITY_COORDS, v, true)
				if type(w) == _ZS[37] then return { e = v, x = w, y = x, z = y, m = u, how = _ZS[49] } end
			end
		end
	end
	if t.center then return nil end
	local u, v, w = 0, nil, {}
	for x = -0.1, 0.7, 0.1 do
		for y = -72, 72, 3 do
			local z = (t.h or 0) + math.rad(y)
			local A, B = l.ray(s, t.x, t.y, t.z + x, t.x - math.sin(z) * 2.6, t.y + math.cos(z) * 2.6, t.z + x)
			if A and B and not w[A] then
				w[A] = true
				local C = l.model_of(A)
				if l.KEYPADS[C] then return { e = A, x = B.x, y = B.y, z = B.z, m = C, how = "ray" } end
				local D, E, F = l.gar_size(C)
				local G = tostring(l.gar_call(_ZS[50], _ZS[51], A))
				i.n = 0
				o(string.format(_ZS[52], C, D, E, F, G))
				if not v and D < 0.4 and E < 0.4 and F < 0.4 and F > 0.05 and G ~= "0" and G ~= "nil" then
					v = { e = A, x = B.x, y = B.y, z = B.z, m = C, how = _ZS[53] }
				end
			end
			u += 1
			if u % 20 == 0 then vise.wait(0) end
		end
	end
	return v
end
function l.model_mid(s, t, u, v, w)
local x, y = buffer.create(32), buffer.create(32)
	pcall(vise.native.call, _ZS[54], _ZS[55], s, x, y)
	local z, A = (buffer.readf32(x, 0) + buffer.readf32(y, 0)) / 2, (buffer.readf32(x, 4) + buffer.readf32(y, 4)) / 2
	local B, C = math.cos(w), math.sin(w)
	return t + z * B - A * C, u + z * C + A * B, v + (buffer.readf32(x, 8) + buffer.readf32(y, 8)) / 2
end
l.READER = { locked = _ZS[56], open = _ZS[57], game = _ZS[58],
	models = { inter = _ZS[58], pad2 = _ZS[48], scan = _ZS[59], fob = _ZS[60], fob2 = _ZS[61] } }
function l.flat_pose(s, t, u, v, w, x, y)
local z, A = buffer.create(32), buffer.create(32)
	pcall(vise.native.call, _ZS[54], _ZS[55], t, z, A)
	local B, C, D = buffer.readf32(z, 0), buffer.readf32(z, 4), buffer.readf32(z, 8)
	local E, F, G = buffer.readf32(A, 0), buffer.readf32(A, 4), buffer.readf32(A, 8)
	local H, I, J = E - B, F - C, G - D
	local K, L, M = (B + E) / 2, (C + F) / 2, (D + G) / 2
	local N, O = -math.sin(v), math.cos(v)
	local P, Q, R, S, T = v, 0.0, 0.0, 0.0, 0.0
	if y == true or (y == nil and J <= I) then
		if x then P = v + math.pi end
		local U = w == x
		Q = U and -math.pi / 2 or math.pi / 2
		R = w and G or -D
		S = U and L or -L
	else
		if w then P = v + math.pi end
		R = w and F or -C
		S = x and M or -M
		if x then T, K = math.pi, -K end
	end
	local U, V = math.cos(P), math.sin(P)
	p(j.SET_COORDS, s, u.x + N * R - U * K, u.y + O * R - V * K, u.z + S, false, false, false, 0.0)
	p(j.SET_ROT, s, Q, T, P % (2 * math.pi), 2, false)
	return string.format(_ZS[62], H, I, J)
end
function l.reader_look()
local s = l.READER
	if not s.look then
		local t, u = l.heist_data(_ZS[63])
		s.look = t and type(u) == "table" and u.m and u.m ~= "black" and u.key ~= _ZS[64] and { m = u.m, key = u.key, own = u.m == "own", back = u.back == true, down = u.down == true } or { m = "own", own = true, back = true, down = false }
		s.models.pick = s.look.key
		s.game = s.models[s.look.m] or s.game
	end
	return s.look
end
function l.reader_pose(s)
local t = l.reader_look()
	local u = (s.h + math.pi) % (2 * math.pi)
	if s.copy_key == l.READER.game then
		s.size = l.flat_pose(s.copy, s.copy_key, s, u, t.back, t.down)
	else
		p(j.SET_COORDS, s.copy, s.x, s.y, s.z, false, false, false, 0.0)
		p(j.SET_ENTITY_HEADING, s.copy, u)
	end
end
function l.reader_lights(s, t, u)
local v = l.cards
	local w = 0
	for x, y in v.pad do
		if w < 4 and y.copy and y.copy_key == l.READER.game and n(s, t, u, y.x, y.y, y.z) < 7.0 then
			w += 1
			local z = v.open[y.door or x] == true
			l.gar_call(_ZS[65], _ZS[66], y.x + math.sin(y.h) * 0.1, y.y - math.cos(y.h) * 0.1, y.z + 0.03,
				z and 40 or 255, z and 255 or 30, z and 70 or 25, 0.8, 0.45)
		end
	end
end
function l.keypad_show(s, t, u)
if not t.m then return end
	if u then
		pcall(vise.native.call, _ZS[67], _ZS[68], t.ox, t.oy, t.oz, 0.6, t.m, false)
	else
		pcall(vise.native.call, _ZS[69], _ZS[70], t.ox, t.oy, t.oz, 0.6, t.m, true, false)
	end
	for v, w in l.scan_near(s, t.ox, t.oy, t.oz, 0.5) do
		if c.is(w.m, t.m) and not c.made(w.e) then
			c.show(w.e, u)
			c.solid(w.e, u)
		end
	end
end
l.READER.was = { _ZS[64], _ZS[71], _ZS[72], _ZS[73] }
function l.keypad_clean(s, t, u, v)
local w = l.READER
	local x, y = 0, ""
	for z = 1, 4 do
		local A = false
		for B, C in l.scan_near(s, t.x, t.y, t.z, 0.6, true) do
			local D = "0x" .. string.upper(string.sub(C.m, 3))
			local E = D == w.locked or D == w.open
			for F, G in w.models do if D == G then E = true end end
			for F, G in w.was do if D == G then E = true end end
			for F, G in l.cards.pad do if G.copy == C.e then E = false end end
			if not E or C.e == u or C.e == v then continue end
			local F = c.made(C.e)
			local G, H, I = l.model_mid(D, C.x, C.y, C.z, tonumber(p(j.GET_ENTITY_HEADING, C.e)) or 0.0)
			local J = math.min(n(G, H, I, t.x, t.y, t.z), n(C.x, C.y, C.z, t.x, t.y, t.z))
			if not F and (J > 0.09 or D == t.m) then continue end
			if l.kill(C.e) then
				A = true
			elseif not l.HID[C.e] then
				l.HID[C.e] = true
				c.show(C.e, false)
				c.solid(C.e, false)
			end
			if not (t.hid and t.hid[C.e]) then
				t.hid = t.hid or {}
				t.hid[C.e] = true
				x += 1
				y ..= string.format(_ZS[74], D, l.HID[C.e] and _ZS[75] or "", J)
			end
		end
		if not A then break end
	end
	if x > 0 then i.n = 0 o(_ZS[76] .. x .. _ZS[77] .. y) end
end
function l.keypad_swap(s, t, u)
local v = not l.reader_look().own and l.READER.game or u and l.READER.open or l.READER.locked
	if t.copy and not (vise.native.handle_valid(t.copy) and p(j.ENTITY_EXISTS, t.copy) == true) then t.copy, t.copy_key = nil, nil end
	if t.copy and t.copy_key == v then
		l.keypad_show(s, t, false)
		l.keypad_clean(s, t, t.copy, nil)
		return _ZS[78]
	end
	if (t.tries or 0) >= 6 then
		if not t.copy then l.keypad_show(s, t, true) end
		return _ZS[79]
	end
	t.tries = (t.tries or 0) + 1
	c.want(v)
	local w = false
	for x = 1, 120 do
		w = c.loaded(v)
		if w then break end
		vise.wait(0)
	end
	if not w then
		if not t.copy then l.keypad_show(s, t, true) end
		return _ZS[80] .. t.tries
	end
	local x, y = 0.0, 0.0
	if not t.fixed then
		local z, A = l.gar_size(t.m)
		x = A
		y = math.clamp(x / 2, 0.0, 0.05)
	end
	local z, A, B = t.x - math.sin(t.h) * y, t.y + math.cos(t.h) * y, t.z
	local C = t.copy
	local D = nil
	t.old = t.old or l.seen_near(s, z, A, B, 2.5)
	c.make(v, z, A, B)
	for E = 1, 45 do
		vise.wait(0)
		for F, G in l.scan_near(s, z, A, B, 1.5, true) do
			if c.is(G.m, v) and not t.old[G.e] and not l.MINE[G.e] and c.made(G.e) then
				D = G.e
				l.MINE[D] = true
				break
			end
		end
		if D then break end
	end
	if not D then return _ZS[81] .. t.tries end
	t.old = nil
	l.keypad_clean(s, t, D, C)
	if C ~= D then l.kill(C) end
	t.copy, t.copy_key, t.tries = D, v, 0
	c.hold(D, true)
	if v == l.READER.game then
		l.reader_pose({ copy = D, copy_key = v, x = z, y = A, z = B, h = t.h })
	else
		p(j.SET_COORDS, D, z, A, B, false, false, false, 0.0)
		p(j.SET_ENTITY_HEADING, D, (t.h + math.pi) % (2 * math.pi))
	end
	l.keypad_show(s, t, false)
	local E, F, G = l.gar_size(v)
	return (v == l.READER.game and _ZS[82] or "our") .. _ZS[83] .. (u and "open" or _ZS[84]) .. string.format(_ZS[85], x, E, F, G)
end
function l.keypad_mode()
local s, t = l.heist_data(_ZS[86])
	return s and t == "off" and "off" or "swap"
end
l.PAD_SLOT = { _ZS[87], _ZS[88] }
function l.pad_key(s, t)
return t == _ZS[88] and s .. "#2" or s
end
function l.pad_second(s, t, u)
for v, w in l.scan_near(s, t.x, t.y, t.z, 3.2) do
		local x = "0x" .. string.upper(string.sub(w.m, 3))
		if not l.KEYPADS[x] or c.made(w.e) then continue end
		local y = tonumber(p(j.GET_ENTITY_HEADING, w.e)) or 0.0
		local z, A, B = l.model_mid(x, w.x, w.y, w.z, y)
		if math.cos(y - u.h) > -0.7 or n(z, A, B, u.x, u.y, u.z) > 2.2 then continue end
		local C = true
		for D, E in l.cards.pad do if n(z, A, B, E.x, E.y, E.z) < 0.2 then C = false end end
		if C then return { m = x, x = z, y = A, z = B, ox = w.x, oy = w.y, oz = w.z, h = y, how = _ZS[89] } end
	end
	return nil
end
function l.keypad_tick(s, t, u)
for v, w in l.PAD_SLOT do l.keypad_side(s, t, u, w) end
end
function l.keypad_side(s, t, u, v)
local w = l.cards
	local x = t.door_id
	local y = l.pad_key(x, v)
	local z = w.pad[y]
	if not z and t[v] then
		local A = t[v]
		z = { fixed = true, m = A.m, x = A.x, y = A.y, z = A.z, ox = A.ox, oy = A.oy, oz = A.oz, h = (A.h + math.pi) % (2 * math.pi), door = x, slot = v }
		w.pad[y] = z
	end
	if not z then
		if u > 12.0 then w.pad_n[y] = 0 return end
		if u > 4.0 or (w.pad_n[y] or 0) >= 2 then return end
		local A = w.pad[x]
		if v == _ZS[88] and not A then return end
		w.pad_n[y] = (w.pad_n[y] or 0) + 1
		if v == _ZS[88] then
			z = l.pad_second(s, t, A)
			if not z then return end
			i.n = 0
		else
			z = l.keypad_find(s, t)
			i.n = 0
			if not z then o(_ZS[90] .. l.door_name(x)) return end
			local B, C, D = p(j.GET_ENTITY_COORDS, z.e, true)
			z.ox, z.oy, z.oz = tonumber(B) or z.x, tonumber(C) or z.y, tonumber(D) or z.z
			z.h = tonumber(p(j.GET_ENTITY_HEADING, z.e)) or 0.0
			z.x, z.y, z.z = l.model_mid(z.m, z.ox, z.oy, z.oz, z.h)
			z.e = nil
			for E, F in w.pad do if n(z.x, z.y, z.z, F.x, F.y, F.z) < 0.2 then return end end
		end
		z.door, z.slot = x, v
		w.pad[y] = z
		o(string.format(_ZS[91], z.m, l.door_name(x), z.how,
			z.ox, z.oy, z.oz, z.h, z.x, z.y, z.z))
	end
	if u > 20.0 then return end
	local A
	if z.fixed or l.keypad_mode() == "swap" then
		A = l.keypad_swap(s, z, w.open[x] == true)
	else
		A = _ZS[92]
	end
	z.n = (z.n or 0) + 1
	if A ~= z.say and z.n < 40 then
		z.say = A
		i.n = 0
		o(_ZS[93] .. l.door_name(y) .. ": " .. A)
	end
end
function l.card_spawn(s, t)
local u = l.cards
	local v = l.CARD_LOOKS[l.card_look(t)][1]
	u.try[t.kind] = (u.try[t.kind] or 0) + 1


	local w = l.CARD_LOOKS[l.card_look(t)].own and l.CARD_OWN_MISSING == true
	if not w then
		c.want(v)
		for x = 1, 90 do
			if c.loaded(v) then break end
			vise.wait(0)
		end
	end
	if l.CARD_LOOKS[l.card_look(t)].own and (w or not c.loaded(v)) then
		l.CARD_OWN_MISSING = true
		i.n = 0
		o(_ZS[94] .. t.kind .. _ZS[95])
		u.fall[t.kind] = true
		v = l.CARD_LOOKS[l.CARD_PLAN_B][1]
		c.want(v)
		for x = 1, 90 do
			if c.loaded(v) then break end
			vise.wait(0)
		end
	end
	local x, y, z = l.gar_size(v)
	u.old = u.old or {}
	local function A()
local B = u.old[t.kind]
		for C, D in l.scan_near(s, t.x, t.y, t.z, 0.6, true) do
			if c.is(D.m, v) and (l.MINE[D.e] or B and not B[D.e] and c.made(D.e)) then
				l.MINE[D.e] = true
				return D.e
			end
		end
		return nil
	end
	for B, C in l.scan_near(s, t.x, t.y, t.z, 0.6) do
		local D = "0x" .. string.upper(string.sub(C.m, 3))
		for E, F in l.CARD_LOOKS do
			if D == F[1] and D ~= v then l.kill(C.e) end
		end
	end
	local B = A()
	local C, D = nil, c.loaded(v)
	if not B then
		u.old[t.kind] = u.old[t.kind] or l.seen_near(s, t.x, t.y, t.z, 1.5)
		C = c.make(v, t.x, t.y, t.z + 0.02)

		local E = 0
		for F = 1, 30 do
			vise.wait(0)
			E = F
			B = A()
			if B then break end
		end
		if B then i.n = 0 o(string.format(_ZS[96], t.kind, E)) end
	end
	if not B then

		local E = l.scan_near(s, t.x, t.y, t.z, 1.5)
		i.n = 0
		o(string.format(_ZS[97], t.kind,
			v, tostring(D), tostring(C), #E))
	end
	if B then
		u.ent[t.kind], u.old[t.kind] = B, nil
		c.hold(B, true)
		c.solid(B, false)
		l.card_pose(t, B)
	end
	i.n = 0
	o(string.format(_ZS[98], t.kind, l.CARD_LOOKS[l.card_look(t)][2], t.x, t.y, t.z, B and "there" or _ZS[99], x, y, z))
end
end
