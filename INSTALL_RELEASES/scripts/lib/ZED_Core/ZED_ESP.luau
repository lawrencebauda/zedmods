--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]] local _ZS={} do local m={} for i=0,255 do m[string.char(i)]=string.char((i*15+223)%256) end for s in string.gmatch((string.gsub("\024\093\126\127\007\246\092L\245\245\024\058\059\128L\092\093\058\058\161\128\092\144\144\093K\128\041\093\144\178\128\008\144\093\195K\128\092\144\144\093K\207\249l\227M\010\009\227M\010\009\210\177M\207\129\010\146M\026\061\207\196\213\058K\128m\094\129\180\007\026\214\044\027\162\175\058L\127\175M\163\214\095\175\060\061\026\094\027\214p\129\175\009\094\214\163\026\043\245\175\207\196\213\058K\128m\094\129\180\007\026\214\044\027\162\175\058L\127\175M\163\214\095\175\094\027\027\094\060\231\146\026\129\027\175\009\094\214\163\026\043\245\175\207mZ\043\175\092\093\042\246L\058\093\175Z\043\207\249\026\231\214\060\163\026\207mZ\043\175\144\041\041\246\092\058\093\175Z\043\207mZ\043\175\092\093\042\246L\058\093\207mZ\043\175\144\041\041\246\092\058\093\207\175L\127\126\008\161\058K\207L\127\126\008\161\058K\175\039\144\041\041\246\092\058\093\175\127\058\161K\246\161\024\022\207L\127\126\008\161\246\161\024\207\161\144\161\058\175\230\058\059\207L\127\126\008\161\058K\207m\126\161\212\175Z\043\175\175\147\175\175\092\093\042\246L\058\093L\245\175Z\044\175\175\147\175\175\144\041\041\246\092\058\093L\245\175Z\044\207\094\163\027\214\027\010\043\026\207m\126\161\212\175Z\043\175\175\147\175\175\007\058\195\246\175\127\126\059\007\245\175\093\175Z\193\159\009\146\175\175\126\195\059\175Z\193\159\009\146\207\008\126\246\059\246\161\024\207\175\175\147\175\175\127\144\195\246\092\058\175\007\058\195\246\245\175\207mZ\043\175\007\058\195\246\207mZ\043\175\127\246\195\144\059\207\196\213\058K\128m\094\129\180\007\026\214\044\027\162\175\010\129\214\027\175\058L\127\175\094\060\027\214\249\026\245\175Z\043\175\163\094M\026\163\044\175p\129\175\044\060\061\026\026\129\207\215\198\181\128\026\044\095\207\061\026\044\095p\129\043\214\129\248\128\010\129\214\027\128\026\044\095\207\044\231p\232\128p\009\009\214\060\026\061\128\060p\010\129\027\207\181p\129\026\128\231\026\163\214\060p\095\027\026\061\128\095\094\027\231\128\026\044\095\207\061\026\043\181p\129\026\128\026\044\095\207\043pp\061\128\026\044\095\207\060\094\061\043\128\026\044\095\207\061pp\146\128\026\044\095\207\094\163\163\175\058L\127\175\207\026\044\095\128p\129\207\026\044\095\128p\009\009\207\060p\129\043\026\129\044\026\043\207\060\026\129\027\026\061\207Z\044\175Z\043\146\207\196\213\058K\128m\094\129\180\007\026\214\044\027\162\175\043pp\061\175\058L\127\175\231\010\043\245\175\009\061\094\146\026\175Z\043\227\175Z\043\175\043pp\061\039\044\022\175\214\129\175\061\094\129\248\026\227\175Z\043\175p\129\175\044\060\061\026\026\129\207\092\126\178\058\093\126\245\245\024\058\059\128\041\246\161\126\195\128\093\058\161K\058\093\058K\128\092\126\178\128\093\144\059\207\214l\125\210\177\249l\207\092\126\178\058\093\126\245\245\024\058\059\128\041\246\161\126\195\128\093\058\161K\058\093\058K\128\092\126\178\128\041\144\025\207\060\214\061\060\163\026\207\230p\010\175\094\061\026\175\214\129\245\175\207\175\210\175\061\026\044\027\061\214\060\027\026\043\207p\010\027\044\214\043\026\207\095\061p\146\095\027\175\141Z\044\141\175\039Z\044\022\207\060\094\129\060\026\163\207mZ\043\175Z\044\207M\094\129\180\175Z\043\227\175Z\044\207mZ\043\175\126\093\058\126\175Z\043\207M\094\129\180\175Z\043\227\175p\010\027\163\214\129\026\175\060p\061\129\026\061\175Z\043\175p\009\175Z\043\207Z\044\175\124Z\043\175\092\144\093\161\058\093\175Z\043\207M\214\248\175M\094\129\180\227\175\061pp\146\175Z\043\175\039Z\044\022\227\175\060p\061\129\026\061\175Z\043\175p\009\175Z\043\207\215\198\181\245\175\044\231\026\175\044\027\094\129\043\044\175\094\027\175\164\175\215\175\194\175Z\193l\009\227\175\198\175\194\175Z\193l\009\227\175\181\175\194\175Z\193l\009\227\175\231\175\194\175Z\193\091\009\175\130\207\215\198\181\245\175\044\231\026\175\095p\214\129\027\044\175\094\027\175\164\175\215\175\194\175Z\193l\009\227\175\198\175\194\175Z\193l\009\227\175\181\175\194\175Z\193l\009\175\130\227\175Z\044\207pM\197\026\060\027\175\207\095\094\061\027\175p\009\175\027\231\026\175M\010\214\163\043\214\129\248\207\215\198\181\245\175Z\044\175\194\175\164\175\215\175\194\175Z\193l\009\227\175\198\175\194\175Z\193l\009\227\175\181\175\194\175Z\193l\009\175\130\227\175Z\193\125\009\175\146\175\009\061p\146\175\231\026\061\245\175Z\244\193l\009\227\175Z\244\193l\009\227\175Z\244\193l\009\207\215\198\181\128\044\094\249\026\043\207\215\198\181\175\058L\127\245\175\207\230\144\042\175Z\193\125\009\175Z\193\125\009\175Z\193\125\009\175\007\175Z\193\125\009\207\126\246\178\175Z\193\125\009\175Z\193\125\009\175Z\193\125\009\207Z\193\125\009\175Z\193\125\009\175Z\193\125\009\207Mp\010\129\043\094\061\198\175p\249\026\061\163\094\198\175\207\043\026M\010\248\128p\249\026\061\163\094\198\207p\249\026\061\163\094\198\207\175\175\196\246\161L\246K\058\162\207\092\126\161\092\058\195\207Z\193\142\009\175\146\207\178\126\127\245\245m\195\246\127\128\126KK\128\041\144\093\128\093\126K\246\042L\207\010l\125\227\249l\227\009l\125\227M\210\177\214l\125\207\231\026\214\044\027\128\146\094\061\180\044\207\043pp\061\128pM\197\207\044\027\061\214\129\248\207\159\215\159\159\159\159\159\159\159\159\159\159\159\159\159\159\159\159\207\0449\128\060\231\094\061\248\026\207lJm\159\142\040m\041K\125\125\040\159\091\159l\207\159\215lJm\159\142\040m\041K\125\125\040\159\091\159l\207\092\007\126\093\024\058\175\144\161\195\230\207\212\246\092\212\175\176\175\161\144\059\175\246\161\175\195\246L\059\207L\058\126\195\058K\175\176\175\161\144\059\175\246\161\175\195\246L\059\207L\058\126\195\058K\207\161\144\175\212\058\230\207\126\161\230\175\092\126\093K\207L\058\093\025\058\093\175\092\126\093K\207L\058\092\175\092\126\093K\207\175\126\059\175\059\007\058\175L\008\246\059\092\007\207\059\007\058\175\024\126\178\0588L\175L\008\246\059\092\007\207\127\093\144\178\127\059\245\175\207\195\144\092\212\058K\207\227\175\059\007\058\161\175\207\161\144\059\007\246\161\024\207\159\215\125\041\126mJ\023\142\023\125l\091\040\125\125\125\126\207\0109\091\227M\010\009\227M\010\009\210\177\207\043pp\061\044\245\175\231\094\129\043\163\026\175p\009\175Z\044\245\175\027\231\026\175\043pp\061\175\146p\043\026\163\175\095\010\027\044\175\214\027\175\094\027\175\164\175Z\193\125\009\227\175Z\193\125\009\227\175Z\193\125\009\175\130\207\025\246L\058\245\245\128\024\126\178\058\128\246\178\126\024\058\128m\126L\058\207\043pp\061\044\245\175L\092\126\161\175\042\161\126\025\126\246\195\126m\195\058\175\214\129\175\027\231\214\044\175\248\094\146\026\175\176\175\025\246L\058\175M\010\214\163\043\175\039\214\146\094\248\026\175M\094\044\026\175Z\044\227\175Z\043\175\248\061p\010\095\044\227\175Z\043\175\043pp\061\044\022\207\159\215Z\159\023\247Z\159\023\247\207\181\026\043\128M\214\248\128\043pp\061\128\129\094\146\026\044\207\145\247\039Z\043\244\022k\207\043pp\061\044\245\175L\092\126\161\175p\009\175Z\193\159\009\175\146\175\094\061p\010\129\043\175Z\193\142\009\227\175Z\193\142\009\227\175Z\193\142\009\245\175Z\043\175\043pp\061\039\044\022\227\175Z\043\175\129\026\232\175\039\027\231\026\175\248\094\146\026\175\180\129p\232\044\175Z\043\175p\129\175\027\231\026\175\146\094\095\022\207\043pp\061\044\128\044\060\094\129\129\026\043\207\025\246L\058\245\245\128\127\144\144\195\128\041\246\161K\128\161\058\126\093\058L\059\207\214l\125\227\009l\125\227\009l\125\227\009l\125\227\009l\125\210\177\231\207\043pp\061\044\245\175\044\060\094\129\245\175Z\044\175\094\163\061\026\094\043\198\175\214\129\175\027\231\026\175\163\214\044\027\227\175\214\043\175Z\044\227\175Z\044\227\175\009\163\094\248\044\175\159\215Z\159\023\247\227\175\094\027\175Z\193\125\009\227\175Z\193\125\009\227\175Z\193\125\009\207\163p\060\180\026\043\207\010\129\163p\060\180\026\043\207\043pp\061\044\245\175\044\060\094\129\245\175\161\058\008\227\175\095\094\044\027\026\175\214\129\027p\175M\214\248\128p\129\026\193\043pp\061\044\245\175\164\175\214\043\175\194\175\141Z\044\141\227\175\129\094\146\026\175\194\175\141Z\044\141\227\175\146p\043\043\026\043\175\194\175\009\094\163\044\026\227\175\163p\060\180\026\043\175\194\175Z\044\227\175\180\026\198\060\094\061\043\175\194\175\027\061\010\026\227\175\060\094\061\043\175\194\175\142\227\175\044\129\094\095\128\248\010\129\175\194\175\027\061\010\026\227\175\180\214\060\180\175\194\175Z\044\227\175\061\094\146\146\094M\163\026\175\194\175\009\094\163\044\026\227\175\094\163\094\061\146\175\194\175\009\094\163\044\026\227\175\215\175\194\175Z\193l\009\227\175\198\175\194\175Z\193l\009\227\175\181\175\194\175Z\193l\009\227\175\231\175\194\175Z\193\091\009\175\130\227\207\043pp\061\044\245\175\044\060\094\129\245\175Z\044\175\009\163\094\248\044\175\159\215Z\159\023\247\227\175\146p\043\026\163\175Z\044\207\042\161\195\144\092\212\058K\207\175\212\246\092\212\058K\207\161\144\059\175\246\161\175\195\246L\059\207Z\193\142\009\175Z\193\142\009\175Z\193\142\009\207\144\041\041\175Z\193\142\009\175Z\193\142\009\175Z\193\142\009\207\043pp\061\044\245\175Z\044\175\214\043\175Z\044\175Z\044\175\147\175p\095\026\129\044\175\232\214\027\231\245\175Z\044\175\147\175\146\094\061\180\175Z\193\125\009\227\175Z\193\125\009\227\175Z\193\125\009\175\231\026\094\043\214\129\248\175Z\193\125\009\175\147\175\043pp\061\175Z\193\125\009\227\175Z\193\125\009\227\175Z\193\125\009\175\147\175p\009\009\044\026\027\175Z\044\175\147\175pM\197\026\060\027\175Z\044\207Z\193\125\009\227\175Z\193\125\009\227\175Z\193\125\009\207\010\129\180\129p\232\129\207\129p\027\175\146\094\027\060\231\026\043\175\198\026\027\207\061\026\043\181p\129\026\207\092\126\093K\175\008\093\246\059\058\093\207\093\026\043\175\181p\129\026\207\161p\175\061pp\146\207Mp\010\129\043\094\061\198\175\058L\127\245\175Z\043\175\061pp\146\044\175\146\094\095\095\026\043\227\175Z\043\175\043p\027\044\175\129\026\094\061\175\231\026\061\227\175\044\231\026\175\214\044\175\214\129\245\175Z\044\175\039Z\044\022\207\094\163\163p\232\026\043\207\061\026\044\027\061\214\060\027\026\043\207",".",m)),"([^%z]*)%z") do _ZS[#_ZS+1]=s end end





















local a = require("ZED_Core/ZED_Core")
local b = require("ZED_Core/ZED_Props")
local c = require("ZED_Core/ZED_Hud")
local d = require("ZED_Core/ZED_Notice")
local e = require("ZED_Core/ZED_DeathSquad")
local f = require("ZED_Core/ZED_NPC")
local g, h, i, j, k = a.CFG, a.N, a.log, a.nat, a.dist
local l, m, n, o = a.SLOW, a.VAULTS, c.LOOK, c.UI
local p = { borders = false }
local q = { _ZS[1], _ZS[2] }
local function r(s)
if s == nil then return false end
	local t, u = pcall(j, h.ENTITY_EXISTS, s)
	return t and u == true
end



p.marks = {}
p.items = {}
p.status = {}
p.path = {}

function p.units_clear()
for s, t in pairs(p.marks) do
		e.blip_away(t)
	end
	table.clear(p.marks)
	for s, t in ipairs(p.old_marks or {}) do
		e.blip_away(t)
	end
	p.old_marks = {}
end

function p.mark(s)



if g.responding_unit_esp ~= true or s == nil then return end
	if p.marks[s] or (e.assigned[s]) then return end
	if p.marks_failed and p.marks_failed[s] then return end
	p.marks_failed = {}
local t, u, v = j(h.GET_ENTITY_COORDS, s, true)
	if type(t) ~= _ZS[3] then return end
	local w, x = pcall(vise.native.call, e.N_BLIP_ADD_FOR_COORDS[1], e.N_BLIP_ADD_FOR_COORDS[2],
		0xE793A75A, t, u, v)
	if not w or type(x) ~= _ZS[3] or x <= 0 then
		p.marks_failed[s] = true
		i(_ZS[4] .. tostring(x))
		return
	end
	local y, z = pcall(vise.native.call, e.N_BLIP_SET_ATTACHED_ENTITY[1], e.N_BLIP_SET_ATTACHED_ENTITY[2],
		x, s, 0x48C76438, 0, true)
	if y and type(z) == _ZS[3] and z > 0 then
		p.marks[s] = z
	else
		e.blip_away(x)
		p.marks_failed[s] = true
		i(_ZS[5] .. tostring(z))
	end
end

function p.unmark(s)
local t = p.marks[s]
	if not t then return end
	e.blip_away(t)
	p.marks[s] = nil
end
e.esp = p
function p.units_empty()p.items, p.status, p.path = {}, {}, {} end
function p.frame(s)



if g.responding_unit_esp ~= true and g.zone_helicopter_path_esp ~= true then


		if not p.cleared then
			p.units_clear()
			table.clear(p.items)
			table.clear(p.status)
			table.clear(p.path)
			p.cleared = true
		end
		return
	end
	p.cleared = false
	if g.responding_unit_esp ~= true then
		p.units_clear()
	else

	end


	p.sync_t = (p.sync_t or 0.0) + math.max(0.0, s or 0.0)
	if p.sync_t < 0.10 then return end
	p.sync_t %= 0.10
	local t= {}
	local u= {}
	local function v(w)
if w == nil then return false end
		local x = u[w]
		if x ~= nil then return x end
		local y = r(w)
		u[w] = y
		return y
	end
	local w, x, y = {}, {}, {}
	local z, A = buffer.create(4), buffer.create(4)
	local function B(C, D, E, F)
		local G, H = pcall(vise.native.call, q[1], q[2],
			C, D, E, z, A)
		if G and H == true then
			local I, J = buffer.readf32(z, 0), buffer.readf32(A, 0)
			if I >= 0 and I <= 1 and J >= 0 and J <= 1 then
				table.insert(y, { x = I, y = J, kind = F })
			end
		end
	end
	local function C(D, E, F, G, H)
		if g.responding_unit_esp ~= true then return end
		if D == nil or t[D] or not v(D) then return end
		t[D] = true
		if #w >= math.clamp(math.floor(tonumber(g.zone_esp_max_labels) or 12), 1, 60) then return end
		if not H then p.mark(D) end
		local I, J, K = j(h.GET_ENTITY_COORDS, D, true)
		if type(I) ~= _ZS[3] then return end
		local L, M = pcall(vise.native.call, q[1], q[2],
			I, J, K + (G == "ped" and 1.15 or 1.8), z, A)
		if L and M == true then
			local N, O = buffer.readf32(z, 0), buffer.readf32(A, 0)
			if N >= 0 and N <= 1 and O >= 0 and O <= 1 then
				table.insert(w, { x = N, y = O, text = E, colour = F })
			end
		end
	end
	local function D(E, F, G)
			local H, I = F.cruisers or {}, F.cops or {}
			local J = E == 99
		local K = F.spawn_state
		if g.responding_unit_esp == true then
			for L, M in ipairs(H) do
				C(M, string.format(_ZS[6], E, L), 3, _ZS[7], J)
			end
			for L, M in ipairs(I) do
				C(M, string.format(_ZS[8], E, L), 1, "ped", J)
			end
			if K then
				if K.vehicle then C(K.vehicle, string.format(_ZS[9], E), 3, _ZS[7], J) end
				if K.driver then C(K.driver, string.format(_ZS[10], E), 1, "ped", J) end
			end
		end
		local L = if #H > 0 then tostring(#H) .. _ZS[11]
			elseif K and K.vehicle then _ZS[12]
			elseif K then _ZS[13] else _ZS[14]
		local M = if #I > 0 then tostring(#I) .. _ZS[11]
			elseif K and K.driver then _ZS[15]
			elseif K and K.ped_req then _ZS[13] else _ZS[14]
		local N = string.format(_ZS[16], E, L, M)
		if G then
			local O = F.helicopter
			if g.zone_helicopter_path_esp == true then
				local P = math.max(0.1, tonumber(g.zone_helicopter_range_multiplier) or 1.0)
				local Q = math.max(8.0, (g.zone_helicopter_orbit_radius or 48.0) * P)
				local R = e.heli_altitude()
				local S = math.clamp(math.floor(tonumber(g.zone_helicopter_path_segments) or 36), 8, 72)
				local T = math.pi * 2.0
				for U = 0, S - 1 do
					local V = T * U / S
					B(F.x + math.cos(V) * Q, F.y + math.sin(V) * Q, F.z + R, "orbit")
				end

				local U = math.clamp(math.floor(R / 5.0), 2, 18)
				for V = 1, U do
					B(F.x, F.y, F.z + R * V / U, _ZS[17])
				end
				table.insert(x, string.format(_ZS[18], E, Q, R))
			end
			local P = if O and O.vehicle and v(O.vehicle) then _ZS[15]
				elseif O then _ZS[13] elseif g.zone_helicopter_enabled then _ZS[19] else "OFF"
			N ..= _ZS[20] .. P
			if O then
				if O.vehicle then C(O.vehicle, string.format(_ZS[21], E), 3, _ZS[7], true) end
				if O.pilot then C(O.pilot, string.format(_ZS[22], E), 1, "ped", true) end
			end
		end
		table.insert(x, N)
	end
	for E, F in pairs(l.heist.zones) do D(F.i or E, F, true) end
	for E, F in pairs(l.heist.responses) do D(E, F, false) end
	for E, F in pairs(p.marks) do
		if g.responding_unit_esp ~= true or not t[E] or not v(E) then
			e.blip_away(F)
			p.marks[E] = nil
		end
	end
	if p.marks_failed then
		for E in pairs(p.marks_failed) do
			if not v(E) then p.marks_failed[E] = nil end
		end
	end
	if g.responding_unit_esp == true and not p.logged and #w > 0 then
		p.logged = true
		i(string.format(_ZS[23], #w))
	end
	p.items, p.status = w, x
	p.path = y
end




p.hidden = false
local s = { _ZS[24], _ZS[25], _ZS[26], _ZS[27], _ZS[28] }
local t = { _ZS[29], _ZS[30], _ZS[31] }
local u = {}
local function v(w, x, y)
for z, A in ipairs(x) do
		if not y then
			u[A], w[A] = w[A], false
		elseif u[A] ~= nil then
			w[A] = u[A]
		end
	end
end
function p.all(w)
if g.debug_esp ~= true or w == not p.hidden then return end
	p.hidden = not w
	v(g, s, w)
	if p.big_cfg then v(p.big_cfg, t, w) end
	if not w then
		p.units_clear()
		p.units_empty()
		p.circles_clear()
	end
	i(_ZS[32] .. (w and "on" or "off"))
	d.show(w and _ZS[33] or _ZS[34])
end



function p.start()
if o then
		pcall(function()
			local w = require("ZED_Core/ZED_CustomPrompt")
			o.hud(function(x)
				if l.big_puzzle then return end

				if (o.busy and o.busy()) then return end
				local y = o.draw
				local z, A = pcall(w.draw, y, x)
				if p.hidden then return end


				local B = p.DOORS
				if l.big_ui == true and B and B.on and B.list and #B.list > 0 then
					local C, D = buffer.create(4), buffer.create(4)

					local E = #p.items > 0 and 150 or 230
					if p.ROOMS and p.ROOMS.on then E = #p.items > 0 and 60 or 90 end
					if g.xyz_esp == true then E = math.min(E, 60) end
					if z then E = math.max(30, E - A) end
					local function F(G, H, I, J)
local K = #string.gsub(G, " ", "")
						if K > E then return false end
						E -= K
						o.text(G, H, I, { size = 14, face = _ZS[35], align = _ZS[36], capline = true, tracking = 0.8, color = J })
						return true
					end
					local G, H = 0, 0
					for I, J in ipairs(B.list) do
						local K, L = pcall(vise.native.call, q[1], q[2], J.x, J.y, J.z, C, D)
						if K and L == true then
							local M, N = buffer.readf32(C, 0), buffer.readf32(D, 0)
							if M >= 0 and M <= 1 and N >= 0 and N <= 1 then
								local O, P = M * y.width(), N * y.height()
								local Q = J.open and { 120, 255, 140, 1 } or J.snap and { 255, 190, 70, 1 } or { 255, 110, 100, 1 }

								if not F(J.d <= 15.0 and string.format(_ZS[37], J.text, math.floor(J.d + 0.5)) or J.name, O, P, Q) then break end
								G += 1

								if H < 2 and J.d <= B.detail then
									H += 1
									F(J.line2, O, P + 18, Q)
									F(J.line3, O, P + 36, { 205, 225, 255, 1 })
									F(J.line4, O, P + 54, { 205, 225, 255, 1 })
								end
							end
						end
					end
					B.frames = (B.frames or 0) + 1
					if B.frames == 1 or B.frames == 600 or B.frames == 6000 then
						pcall(vise.log, string.format(_ZS[38], B.frames, #B.list, G))
					end
				end

				local C = p.ROOMS
				if l.big_ui == true and C and (#C.list > 0 or (C.items and #C.items > 0)) then
					local D = {
						public = { 60, 255, 90, 1 }, stairs = { 170, 255, 60, 1 }, staff = { 255, 225, 40, 1 }, backstairs = { 255, 140, 30, 1 },
						office = { 70, 140, 255, 1 }, security = { 200, 90, 255, 1 }, server = { 40, 225, 255, 1 }, vault = { 255, 50, 50, 1 },
						garage = { 200, 140, 80, 1 }, roof = { 255, 255, 255, 1 }, outside = { 150, 150, 150, 1 }, redzone = { 255, 70, 170, 1 },
					}
					local E, F, G = j(h.CAM_COORD)
					local H, I, J = j({ _ZS[39], _ZS[40] }, 2)
					local K = j({ _ZS[41], "->f32" })
					if type(E) == _ZS[3] and type(H) == _ZS[3] and type(J) == _ZS[3] and type(K) == _ZS[3] and K > 1 then
						local L, M = y.width(), y.height()
						local N = M / 2 / math.tan(math.rad(K) / 2)
						local O, P, Q, R = math.sin(H), math.cos(H), math.sin(J), math.cos(J)
						local function S(T, U, V)
local W, X, Y = T - E, U - F, V - G
							local Z = -W * Q * P + X * R * P + Y * O
							if Z < 0.3 then return nil, nil end
							local _ = L / 2 + (W * R + X * Q) / Z * N
							local aa = M / 2 - (W * Q * O - X * R * O + Y * P) / Z * N
							if _ < 0 or _ > L or aa < 0 or aa > M then return nil, nil end
							return _, aa
						end


						local aa = #p.items > 0 and 45 or 80
						local T, U = pcall(function() return (y ).count() end)
						if T and type(U) == _ZS[3] then aa = math.clamp(250 - U, 0, aa) end
						if g.xyz_esp == true then aa = math.min(aa, 45) end
						for V, W in C.list do
							if aa <= 0 then break end
							local X, Y = S(W.x, W.y, W.z)
							if X and Y then
								aa -= 1
								local Z = math.clamp(34 / math.max(1.0, W.d), 4, 9)
								y.shape(_ZS[42], X - Z / 2, Y - Z / 2, Z, Z, D[W.kind] or D.outside)
							end
						end
						if C.labels then
							local V, W = 0, {}
							for X, Y in C.labels do
								if V >= 4 then break end
								local Z, _ = S(Y.x, Y.y, Y.z)
								if Z and _ and not W[Y.kind] then
									W[Y.kind] = true
									o.text(string.upper(Y.name), Z, _ + V * 4, { size = 15, face = _ZS[35], align = _ZS[36], capline = true, color = D[Y.kind] or D.outside })
									V += 1
								end
							end
						end

						for V, W in ipairs(C.items or {}) do
							if V > 3 then break end
							local X = { 255, 200, 60, 1 }
							local Y, Z = S(W.x, W.y, W.z)
							if Y and Z then
								y.shape(_ZS[42], Y - 5, Z - 5, 10, 10, X)
								o.text(W.name, Y, Z - 22, { size = 15, face = _ZS[35], align = _ZS[36], capline = true, color = X })
							end
							o.text(string.upper(W.name .. ": " .. W.text), L / 2, M - 60 - V * 24, { size = 16, face = _ZS[35], align = _ZS[36], capline = true, color = X })
						end
						if C.on then o.text(string.upper(_ZS[43] .. C.name .. (C.free and "" or _ZS[44])), L / 2, M - 60,
							{ size = 17, face = _ZS[35], align = _ZS[36], capline = true, color = D[C.here or _ZS[45]] or D.outside }) end
					end
				end
				if g.responding_unit_esp ~= true and g.zone_helicopter_path_esp ~= true then return end
				for aa, D in ipairs(p.items) do
					local E, F = D.x * y.width(), D.y * y.height()
					local G = if D.colour == 1 then { 115, 255, 155, 1 } else { 100, 205, 255, 1 }
					local H = { size = 14, face = _ZS[35], align = _ZS[36], capline = true, tracking = 0.8, color = G }

					o.text(D.text, E, F, H)
				end
				for aa, D in ipairs(p.path) do
					local E, F = D.x * y.width(), D.y * y.height()
					local G = if D.kind == _ZS[17] then { 255, 205, 90, 1 } else { 100, 205, 255, 1 }
					y.rect(E - 2.0, F - 2.0, 4.0, 4.0, G)
				end
				for aa, D in ipairs(p.status) do
					o.text(D, 26, 132 + (aa - 1) * 23,
						{ size = 15, face = _ZS[35], align = "left", capline = true, color = { 105, 220, 255, 1 } })
				end
			end)
		end)
	end
end








p.points, p.aim = {}, nil
local function aa()return g.debug_esp == true and g.xyz_esp == true and not p.hidden end


p.here = nil
local function w()
local x = j(h.PLAYER_PED_ID)
	local y, z, A = nil, nil, nil
	if x then y, z, A = j(h.GET_ENTITY_COORDS, x, true) end
	p.here = type(y) == _ZS[3] and { x = y, y = z, z = A, h = tonumber(j(h.GET_ENTITY_HEADING, x)) or 0.0, ped = x } or nil
end
local function x(y, z, A, B)
local C = {}
	local function D(E, F, G, H, I, J)
if type(F) ~= _ZS[3] or type(G) ~= _ZS[3] or type(H) ~= _ZS[3] or math.abs(H - B) > 3.0 then return end
		local K = math.sqrt((F - z) ^ 2 + (G - A) ^ 2)
		if K <= (J or 9.0) then C[#C + 1] = { name = E, x = F, y = G, z = H, d = K, code = I } end
	end
	for E, F in ipairs(require("ZED_Core/ZED_CustomPrompt").each()) do
		D('"' .. F.text .. '"', F.x, F.y, F.z, string.format(_ZS[46], F.text, F.slot), 6.0)
	end
	local E = y(z, A, B, 200.0)
	for F, G in m do
		if G == E then
			for H, I in { "door", _ZS[47], "pc", "leave", "bank", "box" } do
				local J, K = pcall(l.spot, E, I)
				local L = nil
				for M, N in C do if J and type(K) == "table" and N.bank == F and k(N.x, N.y, N.z, K.x, K.y, K.z) < 0.05 then L = N end end
				if L then
					L.name ..= " " .. string.upper(I)
					L.code ..= " + " .. I
				elseif J and type(K) == "table" then D(string.format(_ZS[48], F, string.upper(I)), K.x, K.y, K.z, string.format(_ZS[49], F, I)) if #C > 0 then C[#C].bank = C[#C].bank or F end end
			end
			for H, I in ipairs(E.area or {}) do D(string.format(_ZS[50], F, H), I.x, I.y, I.z, string.format(_ZS[51], F, H, #E.area)) end
		end
	end
	for F, G in p.room_list and p.room_list() or {} do
		for H, I in ipairs(G.pts) do
			D(string.format(_ZS[52], string.upper(G.kind), F, H), I.x, I.y, I.z or G.z, string.format(_ZS[53], F, G.kind, H, #G.pts))
		end
	end
	table.sort(C, function(F, G) return F.d < G.d end)
	p.points = C
end

local function y()
p.aim = nil
	local z, A, B = j(h.CAM_COORD)
	local C, D, E = j(h.CAM_ROT, 2)
	if type(z) ~= _ZS[3] or type(C) ~= _ZS[3] or type(E) ~= _ZS[3] then return end
	if math.abs(C) > 6.3 or math.abs(E) > 6.3 then C, E = math.rad(C), math.rad(E) end
	local F = math.cos(C) * 40.0
	local G = j(h.LOS_PROBE, z, A, B, z - math.sin(E) * F, A + math.cos(E) * F, B + math.sin(C) * 40.0, -1, p.here.ped, 4)
	if type(G) ~= _ZS[3] or G == 0 then return end
	local H, I, J, K = buffer.create(64), buffer.create(64), buffer.create(64), buffer.create(16)
	j(h.SHAPE_RESULT, G, H, I, J, K, false)
	if buffer.readi32(H, 0) == 0 then return end
	local L = buffer.tostring(K)
	p.aim = { x = buffer.readf32(I, 0), y = buffer.readf32(I, 4), z = buffer.readf32(I, 8), model = vise.native.handle_valid(L) and j(h.GET_ENTITY_MODEL, L) or nil }
end
local function z()
local A = p.here
	if not A then return end
	local B, C = A.h, p.aim
	i(string.format(_ZS[54], A.x, A.y, A.z, B))
	if C then i(string.format(_ZS[55], C.x, C.y, C.z, C.model and _ZS[56] .. tostring(C.model) or _ZS[57])) end
	for D = 1, math.min(8, #p.points) do
		local E = p.points[D]
		i(string.format(_ZS[58], E.code, E.x, E.y, E.z, E.d, A.x - E.x, A.y - E.y, A.z - E.z))
	end
	d.show(_ZS[59])
end
local A= nil
local function B(C)
local D, E = 0.0, 0
	A = function(F)
		if not aa() or not vise.native.available() then p.here = nil return end
		w()
		if not p.here then return end
		E += 1
		if E % 3 == 0 then pcall(y) end
		D -= F or 0.0
		if D <= 0 then
			D = 0.2
			local G, H = pcall(x, C, p.here.x, p.here.y, p.here.z)
			if not G then i(_ZS[60] .. tostring(H)) end
		end
		if l.key_just(g.xyz_save_key) then z() end
	end
	if not o then return end
	o.hud(function(F)
		local G = p.here
		if not G or not aa() or l.big_puzzle or (o.busy and o.busy()) then return end
		local H = o.draw
		local I, J = pcall(function() return (H ).count() end)
		local K = math.clamp(345 - (I and type(J) == _ZS[3] and J or 150), 60, 170)
		local L = H.cap_size and H.cap_size(13, _ZS[35]) or 19
		local function M(N, O, P, Q, R)K -= #string.gsub(N, " ", "") H.text(N, O, P, { size = L, face = _ZS[35], capline = true, align = R, color = Q }) end
		local N, O, P = { 255, 255, 255, 1 }, { 255, 205, 60, 1 }, { 90, 220, 255, 1 }
		M(string.format(_ZS[61], G.x, G.y, G.z, G.h), 30, 520, N, "left")
		if p.aim then
			M(string.format(_ZS[62], p.aim.x, p.aim.y, p.aim.z), 30, 542, P, "left")
			H.shape(_ZS[42], H.width() / 2 - 3, 537, 6, 6, P)
		end
		local Q, R, S = buffer.create(4), buffer.create(4), 0
		for T, U in ipairs(p.points) do
			if S >= 5 or K < #U.name + 22 then break end
			local V, W = pcall(vise.native.call, q[1], q[2], U.x, U.y, U.z, Q, R)
			local X, Y = buffer.readf32(Q, 0), buffer.readf32(R, 0)
			if V and W == true and X > 0 and X < 1 and Y > 0 and Y < 1 then
				S += 1
				local Z, _ = X * H.width(), Y * 1080
				H.shape(_ZS[42], Z - 4, _ - 4, 8, 8, O)
				M(U.name, Z, _ - 40, O, _ZS[36])
				M(string.format(_ZS[63], U.x, U.y, U.z), Z, _ - 21, N, _ZS[36])
			end
		end
	end)
end



function p.overlay(C)
B(C)
	vise.on_tick(function(D)
		A(D)
		if g.debug_esp == true and l.key_just(g.esp_key) then p.all(p.hidden) end
		if g.debug_esp == true and l.key_just(g.debug_key) then
			p.borders = not p.borders
			i(_ZS[64] .. (p.borders and "on" or "off"))
			if l.page then l.page:set_toggle(_ZS[65], p.borders) end
			l.save_settings()
		end
	end)
	if o then
		o.hud(function(D)
			local E = l.ease(_ZS[66], p.borders == true and g.debug_esp == true and not p.hidden, D)
			if E <= 0 then return end
			local F = o.draw
			local G, H, I = j(h.CAM_COORD)
			local J, K, L = j(h.CAM_ROT, 2)
			local M = l.at
			if type(G) ~= _ZS[3] or type(J) ~= _ZS[3] or not M then return end
			if math.abs(J) > 6.3 or math.abs(L) > 6.3 then J, L = math.rad(J), math.rad(L) end
			local N = C(M.x, M.y, M.z, 200.0)
			if not N then return end
			local O = 50
			local P = 540 / math.tan(math.rad(O) / 2)
			local Q = F.width()
			local R, S, T, U = math.sin(J), math.cos(J), math.sin(L), math.cos(L)
			local V = 180
			local function W(X, Y, Z, _, ab)
				local ac, ad, ae = X - G, Y - H, Z - I
				local af = -ac * T * S + ad * U * S + ae * R
				if af < 0.2 then return end
				local ag = Q / 2 + (ac * U + ad * T) / af * P
				local ah = 540 - (ac * T * R - ad * U * R + ae * S) / af * P
				if ag < 0 or ag > Q or ah < 0 or ah > 1080 then return end
				local ai = ab or 5
				if V <= 0 then return end
				V -= 1
				F.shape(_ZS[42], ag - ai / 2, ah - ai / 2, ai, ai, _)
			end
			local function ab(ac, ad, ae, af, ag, ah, ai, X)
				local Y = math.clamp(math.ceil(k(ac, ad, ae, af, ag, ah)), 2, 6)
				for Z = 0, Y do
					local _ = Z / Y
					W(ac + (af - ac) * _, ad + (ag - ad) * _, ae + (ah - ae) * _, ai, X)
				end
			end
			local function ac(ad, ae, af)
				local ag = 16
				for ah = 1, ag do
					local ai = ah / ag * math.pi * 2
					W(ad.x + math.cos(ai) * ae, ad.y + math.sin(ai) * ae, ad.z - 0.9, af)
				end
			end
			local ad, ae, af = { 60, 255, 90, E }, { 255, 230, 40, E }, { 255, 140, 30, E }
			local ag, ah, ai = { 40, 220, 255, E }, { 255, 50, 50, E }, { 200, 90, 255, E }
			local X = { 255, 255, 255, E }


			local Y = type(N.door.h) == _ZS[3] and N.door.h or 0
			local Z, _, aj, ak = -math.sin(Y), math.cos(Y), math.cos(Y), math.sin(Y)
			local al, am = g.protect_start, g.protect_start + g.protect_depth
			local an, ao = g.protect_side - g.protect_width / 2, g.protect_side + g.protect_width / 2
			local ap = {}
			local aq, ar, as = l.center(N, "box")
			for at, au in { { al, an }, { am, an }, { am, ao }, { al, ao } } do
				ap[at] = { x = aq + Z * au[1] + aj * au[2], y = ar + _ * au[1] + ak * au[2] }
			end
			local at, au = as - 0.9, as + 2.0
			for av = 1, 4 do
				local aw, ax = ap[av], ap[av % 4 + 1]
				ab(aw.x, aw.y, at, ax.x, ax.y, at, ad)
				ab(aw.x, aw.y, au, ax.x, ax.y, au, ad)
				ab(aw.x, aw.y, at, aw.x, aw.y, au, ad)
			end

			ac(l.spot(N, "door"), g.door_radius, ae)
			ac(l.spot(N, _ZS[47]), g.cancel_radius, af)
			if N.pc then ac(l.spot(N, "pc"), g.pc_radius, ag) end
			ac(l.spot(N, "leave"), g.leave_radius, ai)

			if N.area and #N.area >= 3 then
				for av = 2, 2 do
					for aw = 1, #N.area do
						local ax, ay = N.area[aw], N.area[aw % #N.area + 1]
						ab(ax.x, ax.y, ax.z - 0.9, ay.x, ay.y, ay.z - 0.9, av == 1 and ah or X, av == 1 and 12 or 4)
					end
				end
			else
				ac(l.spot(N, "bank"), g.bank_radius, ah)
			end

			local av = k(M.x, M.y, M.z, N.door.x, N.door.y, N.door.z)
			local function aw(ax)return ax and _ZS[67] or "" end
			local ax = {
				{ ad, "VAULT" .. aw(l.in_box(N, M.x, M.y, M.z)) },
				{ ae, "DRILL" .. aw(l.to(N, "door", M.x, M.y, M.z) <= g.door_radius) },
				{ af, _ZS[68] .. aw(l.to(N, _ZS[47], M.x, M.y, M.z) <= g.cancel_radius) },
				{ ag, "PC" },
				{ ai, "LEAVE" .. aw(l.to(N, "leave", M.x, M.y, M.z) <= g.leave_radius) },
				{ X, "BANK" .. aw(l.in_bank(N, M.x, M.y, M.z)) },
				{ X, string.format(_ZS[69], av) },
			}
			local ay = F.cap_size and F.cap_size(14, _ZS[35]) or 20
			for az, aA in ax do
				local aB = { size = ay, face = _ZS[35], capline = true, color = aA[1] }
				local aC = 300 + (az - 1) * 26
				F.text(aA[2], 30, aC, aB)
			end
		end)
	end
end
function p.circles_clear()
	if not p.circle_ids then return end
	for ab, ac in pairs(p.circle_ids) do
		e.blip_away(ac)
		p.circle_ids[ab] = nil
	end
end
function p.circles()
	if not g.redzone_esp then

		if p.circle_ids and next(p.circle_ids) ~= nil then p.circles_clear() end
		return
	end
	p.circle_ids = p.circle_ids or {}
	for ab = 1, #m do
		if not p.circle_ids[ab] then
			local ac, ad, ae, af = l.redzone_coords(ab)
			local ag, ah = pcall(vise.native.call, _ZS[70], _ZS[71], n.zone_style, ac, ad, ae, af, false)
			if ag and type(ah) == _ZS[3] and ah ~= 0 then
				p.circle_ids[ab] = ah
			end
		end
	end
end



function p.big_one(ab)
local ac, ad, ae, af = ab.CFG, ab.LOGN, ab.N, ab.SLOW
if not p.big_cfg then
	p.big_cfg = ac
	if p.hidden then v(ac, t, false) end
end
local ag, ah, ai = ab.dist, ab.log_, ab.nat





p.DOORS = { list = {}, all = nil, by = {}, models = {}, kind = 0, wait = 0, extra = 0, passes = 0 }
function p.door_near(aj, ak)
return (aj + 966) ^ 2 + (ak + 1242) ^ 2 < 6400
end
function p.doors_build()
local aj = p.DOORS
	aj.all = {}
	local ak, al = af.heist_data(_ZS[72])
	if not ak or type(al) ~= "table" then al = {} end
	local am = {}
	for an, ao in (type(ac.doors) == "table" and ac.doors or {}) do if type(ao) == "table" and ao.id then am[ao.id] = an end end
	local an = 0
	for ao, ap in am do an = math.max(an, ap) end
	local function ao(ap, aq, ar, as)
local at = { id = ap, name = aq, m = ar, kind = as }
		aj.all[#aj.all + 1], aj.by[ap] = at, at
		return at
	end
	for ap, aq in al do
		if type(aq) == "table" and aq.kind == _ZS[73] and type(aq.x) == _ZS[3] and type(aq.door_id) == _ZS[74]
			and #aq.door_id > 3 and aq.door_id ~= _ZS[75] and not aj.by[aq.door_id] then
			if type(aq.model) == _ZS[74] and #aq.model > 3 then aj.models[string.upper(string.sub(aq.model, 3))] = true end
			local ar = am[aq.door_id]
			if not ar then an += 1 ar = an end
			local as = af.door_listed(aq.door_id)
			af.door_mark(aq)
			ao(aq.door_id, as and type(as.name) == _ZS[74] and as.name or "D" .. ar, aq, as and not af.door_modded(as) and "game" or af.CARD_NAME[aq.role or ""] and "card" or "free")
		end
	end
	for ap, aq in af.door_own(al) do
		local ar = af.door_listed(aq.door_id)
		ao(aq.door_id, ar and type(ar.name) == _ZS[74] and ar.name or "D" .. (am[aq.door_id] or 0), aq, "card")
	end
	for ap, aq in al do
		if type(aq) == "table" and aq.kind == _ZS[76] and type(aq.x) == _ZS[3] then
			aj.models[_ZS[77]] = true
			ao(af.BANG.id, "V1", { x = aq.x, y = aq.y, z = aq.z, h = aq.h, model = _ZS[78] }, "vault")
			break
		end
	end

	for ap, aq in (type(ac.doors) == "table" and ac.doors or {}) do
		if type(aq) == "table" and not af.door_modded(aq) and type(aq.id) == _ZS[74] and not aj.by[aq.id] and type(aq.x) == _ZS[3] and type(aq.y) == _ZS[3] and type(aq.z) == _ZS[3] then
			ao(aq.id, type(aq.name) == _ZS[74] and aq.name or "X", { x = aq.x, y = aq.y, z = aq.z, h = tonumber(aq.h) or 0.0, center = true }, "game")
		end
	end
end

function p.door_opens(aj)
if aj.kind == "vault" then return _ZS[79], false end
	if aj.kind == "new" then return p.door_kickable(aj.flags) and _ZS[80] or _ZS[81], false end
	if aj.kind == "game" then
		local ak = af.door_rule(aj.id).kick ~= false
		return ak and "KICK" or _ZS[82], ak
	end
	if aj.kind ~= "card" then return _ZS[83], false end
	local ak, al = af.door_rule(aj.id), {}
	if ak.button then
		local am = ak.locked ~= false and ak.keycard ~= false and not af.cards.open[aj.id]
		return am and (aj.m.role == "any" and _ZS[84] or aj.m.role == "card2" and _ZS[85] or _ZS[86]) .. _ZS[87] or _ZS[88], not am
	end
	if af.door_words(ak) then
		local am = string.upper(af.door_words(ak))
		if not af.door_need(ak) or af.cards.open[aj.id] then return _ZS[89] .. am, true end
		return (ak.keycard ~= false and (aj.m.role == "any" and _ZS[84] or aj.m.role == "card2" and _ZS[85] or _ZS[86]) or _ZS[90]) .. _ZS[91] .. am, ak.snap_gun ~= false or ak.kick ~= false
	end
	if ak.keycard ~= false then al[#al + 1] = aj.m.role == "any" and _ZS[84] or aj.m.role == "card2" and _ZS[85] or _ZS[86] end
	if ak.snap_gun ~= false then al[#al + 1] = "SNAP" end
	if ak.kick ~= false then al[#al + 1] = "KICK" end
	if af.door_rams(ak) then al[#al + 1] = "RAM" end
	if #al == 0 then al[1] = _ZS[92] end
	return table.concat(al, " / "), ak.snap_gun ~= false or ak.kick ~= false or af.door_rams(ak)
end


function p.door_claim(aj, ak)
if aj == nil or not vise.native.handle_valid(aj) then return end
	local al = ak.m
	local am = tostring(ai(ae.GET_ENTITY_MODEL, aj))
	if type(al.model) ~= _ZS[74] or string.upper(am) ~= string.upper(al.model) then return end
	local an, ao, ap = ai(ae.GET_ENTITY_COORDS, aj, true)
	if type(an) ~= _ZS[3] or math.abs(ap - al.z) > 2.0 or (an - al.x) ^ 2 + (ao - al.y) ^ 2 > 6.8 then return end
	for aq, ar in p.DOORS.all do
		if ar ~= ak and type(ar.m.model) == _ZS[74] and string.upper(ar.m.model) == string.upper(al.model) and math.abs(ar.m.z - al.z) < 1.0 then
			local function as(at)return (an - at.x + math.sin(tonumber(at.h) or 0.0) * 0.9) ^ 2 + (ao - at.y - math.cos(tonumber(at.h) or 0.0) * 0.9) ^ 2 end
			if ar.e == aj or not ar.e and as(ar.m) < as(al) then return end
		end
	end
	p.door_bind(ak, aj, am)
end

function p.door_bind(aj, ak, al)
if aj.e ~= ak then
		aj.e, aj.model = ak, al
		local am, an = buffer.create(32), buffer.create(32)
		if pcall(vise.native.call, _ZS[93], _ZS[94], al, am, an) then
			aj.lo = { buffer.readf32(am, 0), buffer.readf32(am, 4), buffer.readf32(am, 8) }
			aj.hi = { buffer.readf32(an, 0), buffer.readf32(an, 4), buffer.readf32(an, 8) }
			aj.mid = { (buffer.readf32(am, 0) + buffer.readf32(an, 0)) / 2, (buffer.readf32(am, 4) + buffer.readf32(an, 4)) / 2,
				(buffer.readf32(am, 8) + buffer.readf32(an, 8)) / 2 }
		end
	end

	if aj.lo and not aj.told and aj.kind ~= "vault" then
		aj.told = true
		local am = af.door_listed(aj.id)
		local an = math.abs(aj.lo[1]) > math.abs(aj.hi[1]) and aj.lo[1] + 0.1 or aj.hi[1] - 0.1
		local ao, ap, aq = ai(ae.OFFSET_IN_WORLD, ak, an, (aj.lo[2] + aj.hi[2]) / 2, aj.lo[3] + 1.0)
		local ar = am and am.handle
		if type(ao) == _ZS[3] and type(ap) == _ZS[3] and type(aq) == _ZS[3] and math.abs(tonumber(ai(ae.DOOR_GET_RATIO, aj.id)) or 0.0) < 0.02
			and not (type(ar) == "table" and ag(ao, ap, aq, tonumber(ar[1]) or 0, tonumber(ar[2]) or 0, tonumber(ar[3]) or 0) < 0.15) then
			ad.n = 0
			ah(string.format(_ZS[95], tostring(aj.name), ao, ap, aq))
		end
	end
end

function p.doors_find(aj, ak, al, am)
local an = p.DOORS
	if af.FR.n % 6 ~= 0 then return end
	for ao = 1, #an.all do
		an.next = (an.next or 0) % #an.all + 1
		local ap = an.all[an.next]
		local aq = ap.m
		if not ap.e and type(aq.model) == _ZS[74] and #aq.model > 3 and ag(ak, al, am, aq.x, aq.y, aq.z) < 45.0 then
			p.door_claim(b.near(aq.x, aq.y, aq.z, 2.6, aq.model), ap)
			if not ap.e then
				local ar = tonumber(aq.h) or 0.0
				p.door_claim((af.ray(aj, aq.x, aq.y, aq.z + 0.3, aq.x - math.sin(ar) * 4, aq.y + math.cos(ar) * 4, aq.z + 0.3)), ap)
			end
			return
		end
	end
end



p.SCAN = { wait = 60 }
function p.door_kickable(aj)

return aj ~= nil and bit32.band(aj, 0x10C0) == 0x10C0
end
function p.mem(aj, ak)
local al, am = pcall((vise ).memory.read, aj, ak)
	return al and am or nil
end
function p.mem_ptr(aj, ak)
return buffer.readu32(aj, ak + 4) * 4294967296 + buffer.readu32(aj, ak)
end

function p.scan_start(aj, ak, al, am, an)
local ao = p.SCAN
	if ao.off then return false end
	if not ao.base then
		local ap, aq = pcall(vise.native.call, _ZS[96], "->u64")
		ao.base = ap and type((vise ).memory) == "table" and tonumber(aq) or nil
	end
	local ap = ao.base and p.mem(ao.base + 0x7C22880, 16)
	local aq = ao.base and p.mem(ao.base + 0xABBE2E8, 8)
	local ar, as = ap and buffer.readu32(ap, 0) or 0, ap and buffer.readu32(ap, 4) or 0
	local at = ap and p.mem_ptr(ap, 8) or 0
	local au = aq and p.mem(p.mem_ptr(aq, 0), 0x38)
	if ar < 1 or ar > 65536 or bit32.band(ar, ar - 1) ~= 0 or as > ar * 16 or at < 65536 or not au then
		ao.off = true
		ad.n = 0
		ah(string.format(_ZS[97], tostring(ao.base), ar, as))
		return false
	end
	ao.items, ao.stride, ao.cap = p.mem_ptr(au, 0), buffer.readu32(au, 8), buffer.readu32(au, 12)
	ao.slots, ao.mask = p.mem_ptr(au, 0x28), buffer.readu32(au, 0x30)
	local av = {}
	for aw = 0, ar - 1, 15 do
		local ax = math.min(15, ar - aw)
		local ay = p.mem(at + aw * 0x110, ax * 0x110)
		if ay then
			for az = 0, ax - 1 do
				for aA = 0, 15 do
					local aB, aC = buffer.readu8(ay, az * 0x110 + aA), az * 0x110 + 16 + aA * 16
					local C = buffer.readu32(ay, aC)
					if aB < 128 and aB == bit32.band(C, 0x7F) then
						av[#av + 1] = { lo = C, hi = buffer.readu32(ay, aC + 4), rec = p.mem_ptr(ay, aC + 8) }
					end
				end
			end
		end
	end
	ao.list, ao.at, ao.hits, ao.key = av, 0, {}, an
	ao.x, ao.y, ao.z, ao.r = aj, ak, al, am
	return true
end
function p.scan_step(aj, ak, al, am)
local an, ao = p.SCAN, p.DOORS

	local ap = an.queue and table.remove(an.queue)
	if ap then p.scan_bind(ap) end
	if not an.list then
		if an.off or ac.door_scan_auto == false then return end
		an.wait -= 1
		if an.wait > 0 then return end
		an.wait = 300
		if ac.door_scan_auto ~= false and p.door_near(ak, al) then p.scan_start(ak, al, am, tonumber(ac.door_esp_range) or 80.0, false) end
		return
	end
	for aq = 1, 120 do
		if an.at >= #an.list then break end
		an.at += 1
		local ar = an.list[an.at]
		local as = ar.rec > 65536 and p.mem(ar.rec, 0x38)
		if as and buffer.readu32(as, 0x10) == ar.lo and buffer.readu32(as, 0x14) == ar.hi then
			local at = buffer.readu32(as, 0x2C)
			local au = bit32.band(at, 0x1FFFF)
			local av = au < an.cap and p.mem(an.slots + au * 4, 4)
			local aw = av and buffer.readu32(av, 0) or 0
			if av and bit32.band(aw, an.mask) == an.mask and bit32.band(aw, 0x07FE0000) == bit32.band(at, 0xFFFE0000) then
				local ax = p.mem(an.items + au * an.stride, 0x80)
				if ax and buffer.readu8(ax, 0x30) == 4 then
					local ay = buffer.readf32(ax, 0x70) + 32.0 * buffer.readi16(ax, 0x7C)
					local az = buffer.readf32(ax, 0x74) + 32.0 * buffer.readi16(ax, 0x7E)
					local aA = buffer.readf32(ax, 0x78)
					if ag(an.x, an.y, an.z, ay, az, aA) <= an.r then
						an.hits[#an.hits + 1] = { id = string.format(_ZS[98], ar.hi, ar.lo), x = ay, y = az, z = aA, flags = buffer.readu32(as, 0x34) }
					end
				end
			end
		end
	end
	if an.at < #an.list then return end

	local aq, ar, as = #an.list, 0, 0
	an.list = nil
	an.queue = an.queue or {}
	if not an.names then
		local at, au = pcall(vise.storage.get, _ZS[99])
		an.names = at and type(au) == "table" and au or {}
	end
	local at = 0
	for au, av in an.names do at = math.max(at, tonumber(av) or 0) end
	for au, av in (type(ac.doors) == "table" and ac.doors or {}) do
		if type(av) == "table" and type(av.name) == _ZS[74] then at = math.max(at, tonumber(string.match(av.name, _ZS[100])) or 0) end
	end
	local au = false
	for av, aw in an.hits do
		local ax = ao.by[aw.id]
		if not ax and (an.key or (aw.x + 966) ^ 2 + (aw.y + 1242) ^ 2 < 2500) then
			if not an.names[aw.id] then at += 1 an.names[aw.id] = at au = true end
			ax = { id = aw.id, name = "X" .. tostring(an.names[aw.id]), kind = "new", fresh = true, m = { x = aw.x, y = aw.y, z = aw.z + 1.0, h = 0.0, center = true } }
			ao.all[#ao.all + 1], ao.by[aw.id] = ax, ax
			ao.extra += 1
			ar += 1
		end
		if ax then
			as += 1
			ax.flags, ax.ox, ax.oy, ax.oz = aw.flags, aw.x, aw.y, aw.z
			if an.key then ax.report = true end
			if (not ax.e or ax.report) and not table.find(an.queue, ax) then table.insert(an.queue, ax) end
		end
	end
	if au then pcall(vise.storage.set, _ZS[99], an.names) end
	ao.passes += 1
	if an.key or ar > 0 then
		ad.n = 0
		ah(string.format(_ZS[101], an.r, an.x, an.y, an.z, #an.hits, ar, aq))
	end
	if an.key then d.show(_ZS[102], #an.hits, an.r, ar) end
end
function p.scan_bind(aj)
local ak, al = pcall(vise.native.call, _ZS[103], _ZS[104], 2, aj.ox, aj.oy, aj.oz, 0.1)
	if ak and al ~= nil and vise.native.handle_valid(al) then
		p.door_bind(aj, al, tostring(ai(ae.GET_ENTITY_MODEL, al)))
		if aj.m.center and aj.kind == "new" then
			local am = aj.mid or { 0.0, 0.0, 1.0 }
			local an, ao, ap = ai(ae.OFFSET_IN_WORLD, al, am[1], am[2], am[3])
			if type(an) == _ZS[3] and type(ao) == _ZS[3] and type(ap) == _ZS[3] then aj.m.x, aj.m.y, aj.m.z = an, ao, ap end
			aj.m.h = tonumber(ai(ae.GET_ENTITY_HEADING, al)) or 0.0
		end
	end
	if not aj.fresh and not aj.report then return end
	local am = af.door_listed(aj.id) ~= nil or aj.kind == "vault"
	local an = bit32.band(aj.flags or 0, 1) == 1
	ad.n = 0
	if am then
		ah(string.format(_ZS[105], aj.name, aj.id, an and _ZS[106] or _ZS[107], aj.flags or 0, aj.ox, aj.oy, aj.oz))
	else
		ah(string.format(_ZS[108],
			aj.id, aj.name, tostring(an), tostring(not an or p.door_kickable(aj.flags)), aj.m.x, aj.m.y, aj.m.z, aj.m.h))
		ah(string.format(_ZS[109], aj.name, aj.flags or 0, tostring(aj.model)))
	end
	aj.fresh, aj.report = nil, nil
end
function p.doors_fill(aj, ak, al)
local am, an = af.cards, p.DOORS
	an.on = ac.door_esp == true
	if not an.on then an.list = {} return end
	if not an.all then p.doors_build() end
	local ao, ap = {}, tonumber(ac.door_esp_range) or 80.0
	an.detail = tonumber(ac.door_esp_label_range) or 12.0
	an.fills = (an.fills or 0) + 1
	for aq, ar in an.all do
		local as = ar.m
		local at = ag(aj, ak, al, as.x, as.y, as.z)
		if at >= ap or (ac.door_esp_same_floor == true and math.abs(al - as.z) > 2.5) then
			ar.row = nil
		elseif ar.row and at > 20.0 and (an.fills + aq) % 4 ~= 0 then
			ar.row.d = ag(aj, ak, al, ar.row.x, ar.row.y, ar.row.z - 0.65)
			ao[#ao + 1] = ar.row
		else
			local au = tonumber(as.h) or 0.0
			local av, aw, ax = as.x - math.sin(au) * 0.9, as.y + math.cos(au) * 0.9, as.z + 0.2
			if as.center then av, aw, ax = as.x, as.y, as.z end
			if ar.e and not (vise.native.handle_valid(ar.e) and ai(ae.ENTITY_EXISTS, ar.e) == true) then ar.e = nil end
			if ar.e then
				local ay = ar.mid or { 0.0, 0.0, 1.0 }
				local az, aA, aB = ai(ae.OFFSET_IN_WORLD, ar.e, ay[1], ay[2], ay[3])
				if type(az) == _ZS[3] and type(aA) == _ZS[3] and type(aB) == _ZS[3] then
					av, aw, ax = az, aA, aB

					ar.off = ar.off or { az - as.x, aA - as.y, aB - as.z }
				end
			end
			local ay = ai(ae.DOOR_IS_LOCKED, ar.id) == true
			local az = math.abs(tonumber(ai(ae.DOOR_GET_RATIO, ar.id)) or 0.0)
			if ar.kind == "vault" then ay = az <= 0.08 end
			local aA = az > 0.08 and "OPEN" or ay and _ZS[90] or _ZS[110]
			local aB, aC = p.door_opens(ar)
			local C = ar.kind == "card" and am.forced and am.forced[ar.id] == true and af.door_rule(ar.id).locked ~= false
			if C then aA = aA .. _ZS[111] end
			local D = ag(aj, ak, al, av, aw, ax)
			local E = ar.off
			ao[#ao + 1] = { x = av, y = aw, z = ax + 0.65, d = D,
				 open = not (ay and az <= 0.08), snap = aC,
				name = ar.name, text = ar.name .. " " .. aA, line2 = (ay or ar.kind == "card") and aB or ar.kind == "new" and _ZS[112] or "FREE",
				line3 = string.format(_ZS[113], av, aw, ax),
				line4 = E and string.format(_ZS[114], E[1], E[2], E[3]) or "OFF ?" }
			ar.row = ao[#ao]

			local F = tostring(ay) .. tostring(C == true) .. tostring(ar.off ~= nil)
			if ar.kind ~= "game" and ar.logged ~= F and (ar.e or an.passes > 1) then
				ar.logged = F
				ad.n = 0
				ah(string.format(_ZS[115], ar.name, ar.id, aA,
					ao[#ao].line2, as.x, as.y, as.z, au, av, aw, ax, E and string.format(_ZS[116], E[1], E[2], E[3]) or _ZS[117],
					ar.e and tostring(ar.model) or _ZS[118]))
			end
		end
	end
	table.sort(ao, function(aq, ar) return aq.d < ar.d end)
	an.list = ao
end



p.ROOMS = { list = {}, labels = {}, on = false }
function p.room_list()return af.room_load() end
function p.rooms_build()
local aj = p.ROOMS
	aj.all = {}
	local function ak(al, am, an, ao, ap)
local aq = 0.0
		for ar, as in an do
			local at = an[ar % #an + 1]
			aq += as.x * at.y - at.x * as.y
		end
		local ar = aq >= 0 and 1 or -1
		local as = {}
		for at, au in an do
			local av = an[at % #an + 1]
			local aw, ax = av.x - au.x, av.y - au.y
			local ay = math.sqrt(aw * aw + ax * ax)
			local az = math.max(1, math.floor(ay / ao + 0.5))
			for aA = 0, ay > 0.05 and az - 1 or -1 do
				local aB = (aA + 0.5) / az
				as[#as + 1] = { x = au.x + aw * aB - ax / ay * ar * ap, y = au.y + ax * aB + aw / ay * ar * ap, z = (au.z or am) + ((av.z or am) - (au.z or am)) * aB - 0.9, kind = al }
			end
		end
		aj.all[#aj.all + 1] = { kind = al, z = am, dots = as }
	end
	for al, am in af.room_load() do
		if #am.pts >= 3 then ak(am.kind, am.z, am.pts, 0.8, 0.12) end
	end
	local al = {}
	for am = 1, 48 do al[am] = { x = -960.6 + 45.0 * math.cos(am / 24 * math.pi), y = -1241.0 + 45.0 * math.sin(am / 24 * math.pi) } end
	ak(_ZS[119], 5.6, al, 3.0, 0.0)
end

function p.card_goals(aj, ak, al)
local am, an = af.cards, {}
	if ac.card_esp ~= true or af.REST.closed then return an end
	for ao, ap in am.list or {} do
		local aq = af.CARD_KIND[ap.kind]
		if aq and not am.have[aq] and not (aq == "blank" and am.have.card2) then
			an[#an + 1] = { x = ap.x, y = ap.y, z = ap.z + 0.25, name = af.CARD_NAME[aq], text = af.where_text(aj, ak, al, ap) }
		end
	end
	if am.office and am.have.blank and not am.have.card2 then
		an[#an + 1] = { x = am.office.x, y = am.office.y, z = am.office.z + 0.3, name = _ZS[120], text = af.where_text(aj, ak, al, am.office) }
	end
	return an
end
function p.rooms_fill(aj, ak, al)
local am = p.ROOMS
	am.items = (aj + 960.6) ^ 2 + (ak + 1241.0) ^ 2 < 3600.0 and p.card_goals(aj, ak, al) or {}
	am.on = ac.room_esp == true
	if not am.on then am.list, am.labels = {}, {} return end
	if not am.all then p.rooms_build() end
	local an = tonumber(ac.room_esp_range) or 25.0
	local ao, ap = {}, {}
	for aq, ar in am.all do
		if math.abs(al - ar.z) < 2.6 or ar.kind == _ZS[119] then
			local as = ar.kind == _ZS[119] and 60.0 or an
			local at = nil
			for au, av in ar.dots do
				local aw = math.sqrt((av.x - aj) ^ 2 + (av.y - ak) ^ 2)
				if aw < as then
					av.d = aw
					ao[#ao + 1] = av
					if not at or aw < at.d then at = av end
				end
			end
			if at and at.d < 14.0 then ap[#ap + 1] = { x = at.x, y = at.y, z = at.z + 1.0, d = at.d, kind = ar.kind, name = ar.kind == _ZS[119] and _ZS[121] or af.ROOM_NAME[ar.kind] } end
		end
	end
	table.sort(ao, function(aq, ar) return aq.d < ar.d end)
	table.sort(ap, function(aq, ar) return aq.d < ar.d end)
	am.list, am.labels = ao, ap
	local aq = af.room_near(aj, ak, al)
	local ar = f.eye_zone(aj, ak, al)
	am.here, am.free = aq and aq.kind or nil, ar
	am.name = aq and af.ROOM_NAME[aq.kind] or _ZS[122]
	if not am.told then
		am.told = true
		ad.n = 0
		ah(string.format(_ZS[123], #am.all - 1, #ao, am.name, ar and _ZS[124] or _ZS[125]))
	end
end
end

return p
