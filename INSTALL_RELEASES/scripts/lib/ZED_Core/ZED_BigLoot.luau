--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]] local _ZS={} do local m={} for i=0,255 do m[string.char(i)]=string.char((i*3+17)%256) end for s in string.gmatch((string.gsub("wp\204\201\033\005t\202\031\028xc\005\033\029\028\005\033\202u\005\027\204\031q\201\028\005\034pv\005\033p\030\028\031\009\005\165wp\204\201\033\005t\202\031\028xc\005\027\204\031q\201\028\005\092q\005\034pv\005\033p\030\028\031\005\199\203\202t\005\204\031q\028\203\005\202\033\029\028\203v\009\005\092v\005q\202\028v\005\031\202\033\005\029\028\201u\092v\165\009\005\033\029\028\005\202\033\029\028\203\005\202\031\028\005\199\203\202t\005\031\202\034\005\202\031\165\027\029t\026\029\028\200v\033\026v\033p\198\030\165\031\204t\027\028\203\165\034\029\202\201\028\005v\033p\198\030vc\005\092q\005u\200\028\198\028v\005\027p\031\030\028q\009\005\092q\005\203\028t\202w\028q\005\029\028\203\028\014\005\092q\005v\033p\198\030v\005\201\028\199\033\165wp\204\201\033\005t\202\031\028xc\005p\005v\033p\198\030\005\202\199\005\033p\027\201\028\005\092v\005\034\028\031\033\005\027x\005\200\033v\028\201\199\005\093\092q\005u\200\028\198\028v\005\034\028\203\028\005\201\028\199\033\008\009\005\200\033\005\198\202t\028v\005\027p\198\030\165\034\029\202\201\028\005v\033p\198\030vc\005\092q\005u\200\028\198\028\093v\008\005r\202\031\028\009\005\031\202\033\029\200\031r\005\027p\031\030\028q\005\199\202\203\005\033\029\200v\005v\033p\198\030c\005\092q\005v\033px\165\027\029t\026\029\028\200v\033\165wp\204\201\033\005t\202\031\028xc\005\028\031\202\204r\029\005\201\202\202v\028\005\027\204\031q\201\028v\009\005\033\029\028\005\202\033\029\028\203\005u\200\201\028v\005v\033px\005v\033p\198\030\028q\005p\031q\005\198p\031\005\027\028\005\033p\030\028\031\005\033\029\028\203\028\165wp\204\201\033\005t\202\031\028xc\005u\200\201\028\005\092q\005\202\199\005\033p\027\201\028\005\092v\005\027\028\201\202\031rv\005\033\202\005\033\029\028\005rpt\028\178v\005u\029xv\200\198v\005\031\202\034\009\005\092q\005\027\204\031q\201\028v\005\093\092v\008\165\181\205\011b\017\182aa\183g\011\184\017\011\011b\187\184\165\200\182\011\009w\182\009\199\182\011\180\015\027\165p\005\027\201pv\033\165v\029\028\005p\200tv\005p\033\005\200\033\165\181\205\011g\016\187\012\013\096\013\011\182ab\011\011\011\016\165\204\183a\009\027\204\199\009\027\204\199\180\015\165wp\204\201\033\005t\202\031\028xc\005u\200\028\198\028\005v\200\035\028\005\092\095\182\199\005\205\005\092\095\182\199\005\205\005\092\095\182\199\009\005\201\202\034\028v\033\005\092\095\182\199\092v\165\005\180\005\031\202\033\005\204vp\027\201\028\009\005\204v\200\031r\005r\204\028vv\028v\165\181\205\017\182\017\182fgf\016\096b\017\012a\016\183\017\005\180\184\183\181\095\181\182\005\180\096\011a\096\095\184\011\005\180\181\095\096\011\165\181\205\017\182\017\182fgf\016\096b\017\012a\016\183\017\165t\202\031\028x\026vu\202\033v\165wt\026\033\203p\200\201\165v\033\028u\005\092qc\005\092v\005\093\092q\005u\200\028\198\028v\005\202\204\033\008\165\198\201\028p\203\200\031r\005\033p\027\201\028\005\165v\033\203\200\031r\165\181\205\181af\182\187\187\017\184g\184\183b\187baf\165w\182\009\199\182\011\009\204\183a\009\027\009\027\180\015\165\029\200qq\028\031\026u\203\202uv\165wp\204\201\033\005t\202\031\028xc\005\033\029\028\005\029\202\201q\028\203\005q\200q\005\031\202\033\005vup\034\031\005p\033\005\033p\027\201\028\005\165\033p\027\201\028\005\092q\009\005u\200\201\028\005\092q\165\033p\027\201\028\005\165\005\027\204\200\201\033\165wp\204\201\033\005t\202\031\028xc\005\033p\027\201\028\005\092qc\005\092q\005\202\199\005\092q\005u\200\028\198\028v\005\093\177\092q\008\009\005\092q\005\203\202\204\031qv\009\005\092q\005\202\201q\005p\031q\005\092q\005\201p\033\028\005u\200\028\198\028v\005\203\028t\202w\028q\165wp\204\201\033\005t\202\031\028xc\005\198\029\028\198\030\005\033p\027\201\028\005\092qc\005\092q\005u\200\028\198\028v\009\005\092q\005r\202\031\028\009\005\092q\005\201\202\202v\028\009\005\092q\005\202\204\033\005\202\199\005u\201p\198\028\009\005\029\202\201q\028\203\005\092v\165t\200vv\200\031r\165\023h\022\188cc\026\021jji\026\018\188\193\026f\016\021\016fh\193\024\165\200\182\011\180\015\200\182\011\165\023h\022\188cc\026\021jji\026\018\188\193\026fjl\191\193\165wp\204\201\033\005t\202\031\028xc\005\033\029\028\005\201pv\033\005v\028vv\200\202\031\005\028\031q\028q\005p\033\005\165v\033p\198\030\026r\203\202\204uv\165wp\204\201\033\005t\202\031\028xc\005\092q\005\202\027s\028\198\033v\005\199\203\202t\005\027\028\199\202\203\028\005\033\029\028\005\203\028\201\202pq\005\203\028t\202w\028q\165wp\204\201\033\005t\202\031\028xc\005\165wp\204\201\033\005t\202\031\028xc\005\033p\027\201\028\005\092q\005u\204\033\005p\034px\005\093\202\033\029\028\203\005\199\201\202\202\203\008\009\005\177\092q\005\201\028\199\033\005\202\031\005\200\033\165wp\204\201\033\005t\202\031\028xc\005\033p\027\201\028\005\092q\005\034p\200\033v\009\005\092q\005u\200\028\198\028v\005p\203\028\005\202\204\033\005\093\201\200t\200\033\005\092q\008\165wp\204\201\033\005t\202\031\028xc\005\033p\027\201\028\005\092q\005\034p\200\033v\009\005\033\029\028\005rpt\028\005\029pv\005\092q\005\202\199\005\092q\005u\201p\198\028v\005\199\202\203\005\202\027s\028\198\033v\005\199\203\028\028\165",".",m)),"([^%z]*)%z") do _ZS[#_ZS+1]=s end end








local a = require("ZED_Core/ZED_Input")
local b = require("ZED_Core/ZED_Props")
return function(c)
local d = c.CFG
local e = c.KIT
local f = c.LOGN
local g = c.MAP
local h = c.N
local i = c.SLOW
local j = c.dist
local k = c.log_
local l = c.nat
local m = c.player

i.banked, i.vm_lost, i.vm_lost_n = {} , {} , {}




i.vm_way = 1
function i.vm_block(n, o)
if not b.TAKE[i.vm_way] or (n.off == true) == o then return end
	b.takeable(n.e, not o, i.vm_way)
	n.off = o
end
function i.vm_tops(n, o)
for p, q in ipairs(o) do i.vm_block(q, not n.free and p < #o) end
end
function i.vm_taken(n, o)
if n.free or o.seen_gone or not b.TAKE[i.vm_way] then return end
	o.seen_gone = true
	if not o.off then
		if not i.vm_way_ok then
			i.vm_way_ok = true
			f.n = 0
			k(_ZS[1] .. b.TAKE[i.vm_way][1])
		end
		return
	end
	f.n = 0
	k(string.format(_ZS[2], (o.layer or 0) + 1, b.TAKE[i.vm_way][1], i.vm_way < #b.TAKE and _ZS[3] or ""))
	for p, q in i.sg do for r, s in ipairs(q) do if s ~= o then i.vm_block(s, false) end end end
	i.vm_way, i.vm_way_ok = i.vm_way + 1, nil
end
pcall(function() vise.events.on(_ZS[4], function(n)
	if type(n) == "table" and tonumber(n.id) then i.banked[tonumber(n.id)] = tonumber(n.n) or 1 end
end) end)
function i.stack_tick()
i.sg_n = (i.sg_n or 0) + 1
	if i.sg_n % 10 ~= 0 then return end
	local n = m()
	if not n then return end
	local o, p, q = l(h.GET_ENTITY_COORDS, n, true)
	if type(o) ~= _ZS[5] then return end
	local r, s = false, false
	for t = #i.sg, 1, -1 do
		local u = i.sg[t]
		local v, w = {}, nil
for x, y in ipairs(u) do
			if vise.native.handle_valid(y.e) and l(h.ENTITY_EXISTS, y.e) == true then
				v[#v + 1] = y
				if u.free then
					local z, A, B = l(h.GET_ENTITY_COORDS, y.e, true)
					if type(z) == _ZS[5] then y.x, y.y, y.z = z, A, B end
				end
			else
				w = w or y
				i.vm_taken(u, y)
			end
		end
		i.vm_tops(u, v)
		if #v == #u then continue end
		local x, y = u[1], i.sg_no[u] and i.banked[i.sg_no[u] ]
		local function z()
for A, B in v do i.kill(B.e) end
			table.remove(i.sg, t)
			r = true
			return #v
		end
		local function A()
if x.spot and x.pile then
				i.vm_took[x.spot] = i.vm_took[x.spot] or {}
				i.vm_took[x.spot][x.pile + 1] = true
			end
		end
		if y then
			local B = z()
			A()
			i.nat_got(y * 4000)
			k(string.format(_ZS[6], y, B, #i.sg))
		elseif w and w.x and j(o, p, q, w.x, w.y, w.z) > 3.5 then
			local B = z()
			if x.spot then i.vm_lost[x.spot] = true end
			f.n = 0
			k(string.format(_ZS[7], tostring(x.spot), B))
		else
			i.sg_wait[u] = (i.sg_wait[u] or 0) + 1
			s = true
			if i.sg_wait[u] >= 12 then
				i.sg_wait[u] = nil
				f.n = 0
				k(string.format(_ZS[8], #u - #v, #v))
				if #v == 0 then z() A()
				else
					local B = u.free
					table.clear(u )
					u.free = B
					i.sg_no[u] = nil
					for C, D in v do u[C] = D end
					r = true
				end
			end
		end
	end
	if r then i.stack_save() end
	if s and (vise ).events then pcall(vise.events.emit, _ZS[9], { ask = "1" }) end
end
function i.vm_need(n)
local o = (n.n or 10) * 5
	for p in i.vm_took[n.id] or {} do o -= 5 end
	return o
end




function i.vm_solid(n)b.tough(n) end


function i.vm_loose()
local n = 0
	for o, p in i.sg or {} do if p.free then n += #p end end
	return n
end
function i.vm_release(n, o)
if n.free then return end
	if i.vm_loose() + #n > (tonumber(d.vault_money_loose) or 15) then
		if not i.vm_enough then
			i.vm_enough = true
			f.n = 0
			k(_ZS[10])
		end
		return
	end
	n.free = true
	local p = 0
	for q, r in n do
		if type(r) == "table" and r.e and vise.native.handle_valid(r.e) and l(h.ENTITY_EXISTS, r.e) == true then
			b.loose(r.e)
			p += 1
		end
	end
	i.vm_freed = (i.vm_freed or 0) + 1
	if i.vm_freed <= 12 then
		f.n = 0
		k(string.format(_ZS[11], (n[1] and n[1].pile or 0) + 1, tostring(n[1] and n[1].spot), p, o))
	end
end
function i.vm_physics(n, o, p, q, r)
i.vm_look = (i.vm_look or 0.0) - r
	if i.vm_look > 0 or i.vm_busy or not i.sg or #i.sg == 0 then return end
	i.vm_look = 0.15
	local s, t = {}, {}
	for u, v in i.sg do
		local w = v[1]
		if w and not v.free and j(o, p, q, w.x, w.y, w.z) < 12.0 then
			s[w.spot] = w
			t[#t + 1] = v
		end
	end
	if #t == 0 then return end
	for u, v in s do
		local w, x = pcall(vise.native.call, _ZS[12], _ZS[13], -1, v.x, v.y, v.z, 4.0)
		if w and x == true then
			for y, z in t do if z[1].spot == u then i.vm_release(z, _ZS[14]) end end
			return
		end
	end
	local u = tonumber(l(h.GET_SELECTED_WEAPON, n)) or 0
	if u == 0 or u == 0xA2719263 then return end

	if not (a.focus() or l(h.SHOOTING, n) == true) then return end
	local v, w, x = l(h.CAM_COORD)
	local y, z, A = l(h.CAM_ROT, 2)
	if type(v) ~= _ZS[5] or type(y) ~= _ZS[5] or type(A) ~= _ZS[5] then return end
	if math.abs(y) > 6.3 or math.abs(A) > 6.3 then y, A = math.rad(y), math.rad(A) end
	local B = math.cos(y) * 14.0
	local C = i.ray(n, v, w, x, v - math.sin(A) * B, w + math.cos(A) * B, x + math.sin(y) * 14.0)
	if not C then return end
	for D, E in t do
		for F, G in E do
			if type(G) == "table" and G.e == C then
				i.vm_release(E, _ZS[15])
				return
			end
		end
	end
end
i.vm_base, i.hid_e, i.hid_n, i.vm_chk = {} , {} , {} , {}
function i.vm_dims()
local n, o = buffer.create(32), buffer.create(32)
	pcall(vise.native.call, _ZS[16], _ZS[17], i.VM_KEY, n, o)
	local p = buffer.readf32(o, 0) - buffer.readf32(n, 0)
	local q = buffer.readf32(o, 4) - buffer.readf32(n, 4)
	local r = buffer.readf32(o, 8) - buffer.readf32(n, 8)
	local s = buffer.readf32(n, 8)
	local t = p > 0.03 and p < 0.5 and q > 0.03 and q < 0.5 and r > 0.01 and r < 0.2 and math.abs(s) < 0.2
	if not i.vm_told then
		i.vm_told = true
		k(string.format(_ZS[18], p, q, r, s, t and "" or _ZS[19]))
	end
	if not t then return 0.16, 0.10, 0.04, 0.0 end
	return p, q, r, s
end
i.VM_FIXED = {
	{ id = 1, n = 10, x = -960.903, y = -1242.541, z = -0.319, h = 4.340 },
	{ id = 2, n = 10, x = -961.118, y = -1242.126, z = -0.319, h = 4.340 },
	{ id = 3, n = 10, x = -959.966, y = -1243.266, z = -0.319, h = 6.005 },
	{ id = 4, n = 10, x = -961.470, y = -1245.458, z = -0.294, h = 2.879 },
	{ id = 5, n = 10, x = -959.697, y = -1241.973, z = -0.319, h = 2.791 },
	{ id = 6, n = 10, x = -959.866, y = -1239.169, z = -0.282, h = 5.914 },
	{ id = 7, n = 10, x = -973.598, y = -1255.840, z = 5.677, h = 0.395 },
}
i.HID_FIXED = {
	{ k = _ZS[20], m = _ZS[21], x = -960.029, y = -1241.921, z = -0.124, ax = -959.461, ay = -1239.610, az = 0.835 },
}
function i.vm_spots()
local n, o = i.heist_data(_ZS[22])
	return n and type(o) == "table" and o or table.clone(i.VM_FIXED)
end
function i.vm_trail(n)
local o = 0
	for p, q in i.sg or {} do o += #q end
	i.vm_step = (i.vm_step or 0) + 1
	pcall(vise.storage.set, _ZS[23], string.format(_ZS[24], i.vm_step, n, o))
end
function i.vm_wipe(n, o)
local p = 0
	local function q(r)
if i.kill(r) then
			p += 1
			if p % 10 == 0 then vise.wait(0) end
		end
	end
	i.vm_trail(_ZS[25] .. o.id)
	local r = {}
	for s = #(i.sg or {}), 1, -1 do
		if i.sg[s][1].spot == o.id then r[#r + 1] = table.remove(i.sg, s) end
	end
	for s, t in r do for u, v in ipairs(t) do q(v.e) end end
	for s, t in i.scan_near(n, o.x, o.y, o.z, 3.0) do
		if b.is(t.m, i.VM_KEY) and i.MINE[t.e] and not b.attached(t.e) then
			local u = false
			for v, w in i.sg or {} do for x, y in ipairs(w) do u = u or y.e == t.e end end
			if not u then q(t.e) end
		end
	end
	local s = {}
	if i.vm_base[o.id] then s[1] = i.vm_base[o.id] end
	for t, u in i.scan_near(n, o.x, o.y, o.z - 1.0, 0.4) do
		if b.is(u.m, i.VM_BASE) and i.MINE[u.e] then
			local v = true
			for w, x in i.vm_base do if x == u.e and w ~= o.id then v = false end end
			if v then s[#s + 1] = u.e end
		end
	end
	for t, u in s do
		for v, w in i.scan_near(n, o.x, o.y, o.z, 1.0) do
			if b.is(w.m, i.VM_KEY) and b.attached(w.e)
				and b.holder(w.e) == u then q(w.e) end
		end
		vise.wait(0)
		q(u)
	end
	i.vm_base[o.id] = nil
	if p > 0 then vise.wait(0) end
	return p
end
function i.vm_seat(n, o, p)
local q, r, s, t = i.vm_dims()
	local u = q < r
	local v = (u and q or r) + (n.wide and 0.10 or 0.012)
	local w = (u and r or q) + (n.wide and 0.16 or 0.02)
	local x = n.n or 10
	local y = x <= 3 and x or math.ceil(x / 2)
	local z = o // y
	local A = z == 0 and y or x - y
	return (o % y - (A - 1) / 2) * v, (x <= 3 and 0 or z - 0.5) * w, 1.0 - t + p * s, u and 0.0 or math.pi / 2
end
function i.vm_reseat(n)
local o = i.vm_base[n.id]
	if not o or not vise.native.handle_valid(o) or l(h.ENTITY_EXISTS, o) ~= true then return end
	l(h.SET_COORDS, o, n.x, n.y, n.z - 1.0, false, false, false, 0.0)
	l(h.SET_ENTITY_HEADING, o, n.h)
	for p, q in i.sg or {} do
		if q[1].spot == n.id and not q.free then
			for r, s in ipairs(q) do
				if vise.native.handle_valid(s.e) and b.attached(s.e) then
					local t, u, v, w = i.vm_seat(n, s.pile, s.layer)
					b.attach(s.e, o, 0, t, u, v, 0.0, 0.0, w)
				end
			end
		end
	end
end
function i.ray(n, o, p, q, r, s, t)
local u, v = nil, 1e9
	local w = nil
	for x, y in { 16, -1 } do
		local z = l(h.LOS_PROBE, o, p, q, r, s, t, y, n, 4)
		if type(z) == _ZS[5] and z ~= 0 then
			local A, B, C, D = buffer.create(64), buffer.create(64), buffer.create(64), buffer.create(16)
			l(h.SHAPE_RESULT, z, A, B, C, D, false)
			local E = buffer.tostring(D)
			if buffer.readi32(A, 0) ~= 0 then
				local F, G, H = buffer.readf32(B, 0), buffer.readf32(B, 4), buffer.readf32(B, 8)
				local I = j(o, p, q, F, G, H)
				if vise.native.handle_valid(E) and I < v then
					u, v, w = E, I, { x = F, y = G, z = H }
				end
			end
		end
	end
	return u, w
end
function i.model_of(n)
local o = l(h.GET_ENTITY_MODEL, n)
	return type(o) == _ZS[26] and "0x" .. string.upper(string.sub(o, 3)) or "?"
end
i.HIDE_R = 1.0
function i.hide_apply(n, o)
pcall(vise.native.call, _ZS[27], _ZS[28], o.x, o.y, o.z, i.HIDE_R, o.m, true, false)
	local p = i.ray(n, o.ax, o.ay, o.az, o.x + (o.x - o.ax) * 0.1, o.y + (o.y - o.ay) * 0.1, o.z + (o.z - o.az) * 0.1)
	if p and i.model_of(p) == o.m then
		b.show(p, false)
		b.solid(p, false)
		i.hid_e[o.k] = p
	end
end
function i.hide_tick(n, o, p, q)
for r, s in i.hide_list() do
		if j(o, p, q, s.x, s.y, s.z) < 25.0 then
			i.hid_n[s.k] = (i.hid_n[s.k] or 0) + 1
			if i.hid_n[s.k] <= 3 or i.hid_n[s.k] % 10 == 0 then i.hide_apply(n, s) end
		else
			i.hid_n[s.k] = nil
		end
	end
end
function i.hide_list()
local n, o = i.heist_data(_ZS[29])
	return n and type(o) == "table" and o or table.clone(i.HID_FIXED)
end
function i.vm_put(n, o)
i.sg = i.sg or {}
	local p = i.vm_wipe(n, o)
	i.vm_old = i.vm_old or {}
	local q = i.vm_old[o.id] or i.seen_near(n, o.x, o.y, o.z, 3.0)
	i.vm_old[o.id] = q
	for r, s in { i.VM_KEY, i.VM_BASE } do b.want(s) end
	for r = 1, 120 do
		if b.loaded(i.VM_KEY) and b.loaded(i.VM_BASE) then break end
		vise.wait(0)
	end
	local r = o.z - 1.0
	local s = nil
	for t = 0, 59 do
		if t % 15 == 0 then b.make(i.VM_BASE, o.x, o.y, r) end
		vise.wait(0)
		for u, v in i.scan_near(n, o.x, o.y, r, 0.4) do
			if b.is(v.m, i.VM_BASE) and not q[v.e] and b.made(v.e) then
				local w = false
				for x, y in i.vm_base do if y == v.e then w = true end end
				if not w then s = v.e break end
			end
		end
		if s then break end
	end
	if not s then k(_ZS[30] .. o.id) return 0 end
	i.vm_base[o.id], i.vm_old[o.id] = s, nil
	i.MINE[s] = true
	b.hold(s, true)
	b.solid(s, false)
	b.show(s, false)
	l(h.SET_COORDS, s, o.x, o.y, r, false, false, false, 0.0)
	l(h.SET_ENTITY_HEADING, s, o.h)
	local t, u, v = i.vm_dims()
	local w, x = 0, 0
	local y, z = math.cos(o.h), math.sin(o.h)
	local A = i.vm_need(o)
	for B = 0, (o.n or 10) - 1 do
		if i.vm_took[o.id] and i.vm_took[o.id][B + 1] then continue end
		local C, D = i.vm_seat(o, B, 0)
		local E, F = o.x + C * y - D * z, o.y + C * z + D * y
		local G = {}
i.vm_trail(string.format(_ZS[31], o.id, B + 1))
		for H = 1, 6 do
			for I = #G, 4 do b.make(i.VM_KEY, E, F, o.z + 0.05 + I * (v + 0.01)) end
			x += 1
			for I = 1, 8 do
				vise.wait(0)
				for J, K in i.scan_near(n, E, F, o.z + 0.12, 0.45) do
					if #G < 5 and b.is(K.m, i.VM_KEY) and not q[K.e]
						and b.made(K.e) and not b.attached(K.e) then
						i.MINE[K.e] = true
						i.vm_solid(K.e)
						local L, M, N, O = i.vm_seat(o, B, #G)
						b.attach(K.e, s, 0, L, M, N, 0.0, 0.0, O)
						local P = {}
						for Q = 1, 16 do P[Q] = string.format("%02X", string.byte(K.e, Q) or 0) end
						G[#G + 1] = { e = K.e, spot = o.id, pile = B, layer = #G, x = E, y = F, z = o.z, item = i.SG_ITEM.BDC9610CA967B2BB, hex = table.concat(P) }
					end
				end
				if #G >= 5 then break end
			end
			if #G >= 5 then break end
		end
		w += #G
		if #G > 0 then table.insert(i.sg, G) end
	end
	vise.wait(0)
	i.vm_trail(_ZS[32] .. o.id .. _ZS[33])
	local B = 0
	for C, D in i.scan_near(n, o.x, o.y, o.z, 1.0) do
		if b.is(D.m, i.VM_KEY) and not q[D.e] and b.made(D.e) and not b.attached(D.e) then
			i.MINE[D.e] = true
			i.kill(D.e)
			B += 1
		end
	end
	i.stack_save()
	i.vm_chk[o.id] = { try = i.vm_chk[o.id] and i.vm_chk[o.id].try or 0, built = true, need = A }
	f.n = 0
	k(string.format(_ZS[34], o.id, w, A, w * 4000, x, p, B))
	return w
end
function i.vm_check(n, o)
local p = i.vm_chk[o.id]
	local q = i.vm_base[o.id]
	local r, s, u, v = 0, 0, 0, 0
	local w, x = math.cos(o.h), math.sin(o.h)
	for y, z in i.sg or {} do
		if z[1].spot == o.id then
			for A, B in ipairs(z) do
				r += 1
				if not vise.native.handle_valid(B.e) or l(h.ENTITY_EXISTS, B.e) ~= true then s += 1
				elseif z.free then
				elseif not b.attached(B.e) then u += 1
				else
					local C, D, E = i.vm_seat(o, B.pile, B.layer)
					local F, G, H = l(h.GET_ENTITY_COORDS, B.e, true)
					if type(F) ~= _ZS[5] or j(F, G, H, o.x + C * w - D * x, o.y + C * x + D * w, o.z - 1.0 + E) > 0.03 then v += 1 end
				end
			end
		end
	end
	if p.built then s += math.max(0, p.need - r) end
	f.n = 0
	k(string.format(_ZS[35], o.id, r, s, u, v,
		q and l(h.ENTITY_EXISTS, q) == true and "ok" or _ZS[36]))
	if s + u + v == 0 or p.try >= 3 then i.vm_chk[o.id] = nil return end
	p.try += 1
	if p.try == 1 and s + u == 0 then
		i.vm_reseat(o)
	else
		i.vm_put(n, o)
	end
	i.vm_chk[o.id] = p
end
function i.vm_open(n, o, p, q)
local r, s = i.cards.charge, i.BANG
	if n.z > 2.0 or not r or s.blown or s.t or (g.on and g.page == "money") then return true end
	return ((e ).breach or 0) > 0 and j(o, p, q, r.x, r.y, r.z) < 9.0 or i.bang_ratio() > 0.1
end
i.VM_KEEP = 80
function i.vm_room()
local n, o = pcall(vise.native.call, _ZS[37], _ZS[38], 2)
	local p, q = pcall(vise.native.call, _ZS[39], _ZS[38], 2)
	if not n or not p or type(o) ~= _ZS[5] or type(q) ~= _ZS[5] or o <= 0 then return nil, nil end
	return o - q, o
end
function i.vm_tick(n, o, p, q)
if not i.vm_clean then
		local r, s = pcall(vise.storage.get, _ZS[23])
		f.n = 0
		if r and s ~= nil then k(_ZS[40] .. tostring(s)) end
	end
	if not i.vm_clean then
		i.vm_clean = true
		pcall(vise.storage.set, _ZS[41], "")
		i.stack_save()
		i.vm_busy = true
		local r = 0
		for s, u in i.vm_spots() do
			if j(o, p, q, u.x, u.y, u.z) < 40.0 then
				local v, w = pcall(i.vm_wipe, n, u)
				if v and type(w) == _ZS[5] then r += w end
			end
		end
		i.vm_busy = false
		f.n = 0
		if r > 0 then k(string.format(_ZS[42], r)) end
		return
	end
	i.vm_done = i.vm_done or {}
	if i.vm_busy then return end
	if i.REST.closed then
		for r, s in i.vm_spots() do
			if i.vm_base[s.id] then
				i.vm_busy = true
				local u, v = pcall(i.vm_wipe, n, s)
				i.stack_save()
				i.vm_busy = false
				i.vm_done[s.id], i.vm_chk[s.id] = nil, nil
				if not u then k(_ZS[43] .. tostring(v)) end
				return
			end
		end
		return
	end
	if i.CODE.on or i.WIRE.on or i.MIR.on then return end
	for r, s in i.vm_spots() do
		if i.vm_chk[s.id] and j(o, p, q, s.x, s.y, s.z) < 20.0 then
			i.vm_busy = true
			local u, v = pcall(i.vm_check, n, s)
			i.vm_busy = false
			if not u then i.vm_chk[s.id] = nil k(_ZS[43] .. tostring(v)) end
		end
	end
	for r in i.vm_lost do
		i.vm_lost[r] = nil
		i.vm_lost_n[r] = (i.vm_lost_n[r] or 0) + 1
		if i.vm_lost_n[r] > 4 then continue end
		for s, u in i.vm_spots() do
			if u.id == r then
				i.vm_busy = true
				pcall(i.vm_wipe, n, u)
				i.stack_save()
				i.vm_busy = false
				i.vm_done[r], i.vm_chk[r] = nil, nil
			end
		end
		return
	end
	local r = i.vm_spots()
	local s, u, v = 0, nil, 20.0
	for w, x in i.sg or {} do s += #x end
	for w, x in r do
		local y = math.abs(q - x.z) < 3.0
		if i.vm_done[x.id] and not y and i.vm_base[x.id] then
			i.vm_busy = true
			pcall(i.vm_wipe, n, x)
			i.stack_save()
			i.vm_busy = false
			i.vm_done[x.id], i.vm_chk[x.id] = nil, nil
			f.n = 0
			k(string.format(_ZS[44], x.id, i.vm_need(x) * 4000))
			s = 0
			for z, A in i.sg or {} do s += #A end
		end
		local z = j(o, p, q, x.x, x.y, x.z)
		if not i.vm_done[x.id] and y and i.vm_need(x) > 0 and z < v and i.vm_open(x, o, p, q) then u, v = x, z end
	end
	if not u then return end
	if s + i.vm_need(u) > i.VM_MAX then
		if i.vm_full ~= s then
			i.vm_full = s
			f.n = 0
			k(string.format(_ZS[45], u.id, s, i.VM_MAX))
		end
		return
	end

	local w, x = i.vm_room()
	if w and w - i.vm_need(u) - 1 < i.VM_KEEP then
		if i.vm_tight ~= s then
			i.vm_tight = s
			f.n = 0
			k(string.format(_ZS[46], u.id, w, x or 0))
		end
		return
	end
	i.vm_tight = nil
	i.vm_done[u.id], i.vm_busy = true, true
	local y, z = pcall(i.vm_put, n, u)
	i.vm_busy = false
	if not y then k(_ZS[43] .. tostring(z)) end
end
end
