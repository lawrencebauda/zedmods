--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]] local _ZS={} do local m={} for i=0,255 do m[string.char(i)]=string.char((i*49+220)%256) end for s in string.gmatch((string.gsub("2\233af\217vd\1492\029a\149\024\029\0032\190\132\024L\217\132L\1492\008\132\029G\132v\217\149\008\132\139\029\024L\132\153\242\148\170\132\008\217\123v\217\217G\132\003\170\132\217vv\003v\153GdP\132\024\003\003\132a\2337L\190\132\212v\003\212G\1327L\1492\123\217\132\024L\217\029v\132L\003\144\008\132\149\024\132\00327\217d\1492\029a\149\024\029\0032\190\1322\003\132L\217\144\212\217v\132\149\024\132\024L\217\132L\1492\008P\132\212v\003\212G\1327L\1492\123\217\132\024L\217\029v\132L\003\144\008\132\149\024\132\00327\217d\148\092\023\21666\023\138\216\216\232F\138\023\216\237K\138d\148\092\148u\007\237\138\232\007FF\148\023\023KK\237\216dL\033\002\233\0076d\148\0926F\138e\169\138\138\169z\028\148\148\023\237\169\185dLP\233\0076P\233\0076P\170\0076\033\002dk\185u\180\227\018\190\190\044u\039\243\180\185\232\243\091\227\248\243k\185u\180\227\018dLP\233\0076P\029\0076Pf\033\002fd\148\092u\028\232z\237\148\237F\232\138\237\028K\185\023\232d\233\0076\033\002fdL\1492\008G\190\132\139\217\149\212\0032\132\148\092\153\148\028\060\132\029G\1322\003\132\144\0032\123\217v\132L\217vG\132\149\170\024\217v\190\132\153GdL\1492\008G\190\132\139\217\149\212\0032\132\148\092\153\148\028\060\132\212\233\024\132\149\139\149\045\132\153GP\1327\1492\132f\217\132L\003\144G\024\217v\217\008\190\132\153Gd\149\024\132\00327\217P\132\029\024\132\139\149G\132G\024\029\144\144\132\0292\132\024L\217\132L\1492\008\132\149\170\024\217v\132\024L\217\132\139\149\144\191df\045\132\024L\217\132\123\149a\217d\212\233\024\024\0292\123\132\029\024\132\149\139\149\045d7\149vv\045\0292\123\132G\003a\217\024L\0292\123\1321\132\153GP\132\170\029\144\144\217\008\1327\149vv\045\132G\144\003\024G\1321\132\153GdL\1492\008G\190\132d\024L\217\132G7\2172\217d\154\253\039\185\190\190\243\091\253\154\185\243\253\248\185A\243\248\227\243\180\185\232dLP\233\0076P\029\0076\033\002\029\0076d\1492\029a\149\024\029\0032\190\132d\148\092\153\148\028\060\153\148\028\060d\148\092F\148\185e\237\148K\2166\028\237\216u\028\216FdLP\233z\216P\233z\216P\233z\216P\233z\216P\233z\216P\233z\216P\233z\216P\233z\216P\233z\216P\233z\216\033\002d\1492\029a\149\024\029\0032\190\132G\024v\149\029\123L\024\132\139\149\144\191\132v\217\170\233G\217\008\190\132d\248u\039\159\190\190\248u\039\159\243\248\201V\018\243\180\185\232\243\248\227\243\138u\023\185\243\023\227\227V\232dLP\186\007P\029\0076\033\002dG7\2172\217\190\132\170\1497\0292\123\132\024L\217\132\212v\003a\212\024P\132\153\242\148\170\132\008\217\123v\217\217G\132\003\170\170\132f\217\170\003v\217P\132\153\242\148\170\1322\003\139\153Gd\143\132\024L\217\132\212\144\149\045\217v\132\139\149\144\191\217\008\132\0032dG7\2172\217\190\132\153GP\132G\024\149v\024\217\008\132\153\2426\170\132a\132\149\139\149\045P\132G\024\003\212\212\217\008\132\153\2426\170\132a\132\1492\008\132\153\242\148\170\132\008\217\123v\217\217G\132\003\170\170P\1322\003\139\132\153\242\148\170\132\008\217\123v\217\217G\143\132\024L\217\132G\212\003\024\132\139\149G\132\153\2426\170\132a\132\149L\217\149\008P\132\153\2426\170\132a\132\024\003\132\024L\217\132v\029\123L\024\153Gd\018\227\248\132\024L\217v\217dG7\2172\217\190\132\024\233v2\217\008\132\153\242\148\170\132\008\217\123v\217\217G\132\149\139\149\045\132\170v\003a\132\024L\217\132\212v\003a\212\024\132\008\233v\0292\123\132\024L\217\1327\144\029\212P\132\024\233v2\217\008\132f\1497\191dG7\2172\217\190\132d\148\092K\138\148Ku\185F\023u\028\169\216F\169\023\138dLPf\033\002fd\185\018\248\253\248\013\190\190\091\185\248\243\185\018\248\253\248\013\243\039\180\185\185\232dL\033\002\170\0076d\148\092uK\185\007u\216uuF\028eFez\028\028d\185\018\248\253\248\013\190\190\253\039\243\185\018\248\253\248\013\243\232\185u\232d\148\092\185\232\232z\185uF\148u\232F\216uF\023\237dLP\233\0076P\029\0076PfP\233\0076P\170\0076Pf\033\002d\1492\029a\149\024\029\0032\190\1322\2127\190\132\2172\008\217\008\132\139L\149\024\132L\217\132\008\029\008\132\0292\132\153\242e\170\132GP\132\139\149\144\191\217\008\132\153\242e\170\132aP\132\024\233v2\217\008\132\153\242\148\170\132\008\217\123v\217\217GP\132\024L\2172\132\153GdL\029G\1322\217\092\024\132\003v\008\217vd\1492\029a\149\024\029\0032\190\1322\2127\190\132d",".",m)),"([^%z]*)%z") do _ZS[#_ZS+1]=s end end





















































































local a = require("ZED_Core/ZED_Core")
local b = require("ZED_Core/ZED_Props")
local c, d, e, f = a.N, a.nat, a.log, a.SLOW

local g = require("ZED_Core/ZED_Input")
local h = {}

local function i(j, k)
return { j[1] * k[1] - j[2] * k[2] - j[3] * k[3] - j[4] * k[4], j[1] * k[2] + j[2] * k[1] + j[3] * k[4] - j[4] * k[3],
		j[1] * k[3] - j[2] * k[4] + j[3] * k[1] + j[4] * k[2], j[1] * k[4] + j[2] * k[3] - j[3] * k[2] + j[4] * k[1] }
end
local function j(k)return { k[1], -k[2], -k[3], -k[4] } end
local function k(l, m)return l[1] * m[1] + l[2] * m[2] + l[3] * m[3] + l[4] * m[4] end
local function l(m, n)
local o = i(i(m, { 0, n[1], n[2], n[3] }), j(m))
	return { o[2], o[3], o[4] }
end
local function m(n, o)return math.deg(2 * math.acos(math.clamp(math.abs(k(n, o)), 0, 1))) end
local function n(o, p, q)
local r = math.clamp(k(o, p), -1, 1)
	local s = math.acos(r)
	local t, u = 1 - q, q
	if math.sin(s) > 0.001 then t, u = math.sin((1 - q) * s) / math.sin(s), math.sin(q * s) / math.sin(s) end
	local v = {}
	for w = 1, 4 do v[w] = o[w] * t + p[w] * u end
	local w = math.sqrt(k(v, v))
	if w < 0.0001 then return o end
	for x = 1, 4 do v[x] = v[x] / w end
	return v
end

local o = { { 3, 1, 2 }, { 3, 2, 1 }, { 1, 2, 3 }, { 1, 3, 2 }, { 2, 1, 3 }, { 2, 3, 1 } }
local function p(q, r, s, t)
local u, v = { r, s, t }, { 1, 0, 0, 0 }
	for w, x in ipairs(q) do
		local y = { math.cos(u[x] / 2), 0, 0, 0 }
		y[x + 1] = math.sin(u[x] / 2)
		v = i(v, y)
	end
	return v
end
local function q(r, s)
local t = { l(s, { 1, 0, 0 }), l(s, { 0, 1, 0 }), l(s, { 0, 0, 1 }) }
	local u, v, w = r[1], r[2], r[3]
	local x = (v - u) % 3 == 1 and 1 or -1
	local y = {}
	y[u] = math.atan2(-x * t[w][v], t[w][w])
	y[v] = math.asin(math.clamp(x * t[w][u], -1, 1))
	y[w] = math.atan2(-x * t[v][u], t[u][u])
	return y[1], y[2], y[3]
end

h.mul, h.inv, h.turn, h.between, h.slerp = i, j, l, m, n
h.from_angles, h.to_angles, h.ORDERS = p, q, o


local r = { math.rad(-15), math.rad(-135), math.rad(15) }

local s = {}
local function t(u, v, w, x, y, z)
b.attach(v, u.ped, u.bone, w[1], w[2], w[3], x, y, z, true)
end

local function u(v, w)
local x, y, z = d(c.GET_ENTITY_COORDS, w, true)
	local A, B, C = d(c.GET_ROT, w, 2)
	if type(x) ~= _ZS[1] or type(A) ~= _ZS[1] then return nil, nil end
	return { x, y, z }, p(v.order, A, B, C)
end
local function v(w, x)
return { x.x, x.y, x.z }, p(w.order, math.rad(x.rx), math.rad(x.ry), math.rad(x.rz))
end
local function w(x, y)
t(x, x.prop, { y.x, y.y, y.z }, math.rad(y.rx), math.rad(y.ry), math.rad(y.rz))
end


local function x(y)
if y.prop and vise.native.handle_valid(y.prop) and d(c.ENTITY_EXISTS, y.prop) == true then return true end
	y.prop, y.blend, y.now = nil, nil, nil
	return false
end

function s.ready(y)return y.order ~= nil and y.ent ~= nil end
function s.busy(y)return y.blend ~= nil end
function s.stop(y)
if y.blend and x(y) then w(y, y.blend.m) end
	y.blend, y.prop, y.order = nil, nil, nil
	f.kill(y.ent)
	y.ent = nil
end


local function y(z, A)
local B = z.blend
	if not B or not x(z) then return end
	local C, D = u(z, z.ent)
	if not C then return end
	local E = math.clamp((A - B.t) / B.len, 0, 1)
	if E >= 1 then
		z.blend, z.now = nil, nil
		w(z, B.m)
		return
	end
	E = E * E * (3 - 2 * E)
	local F, G = v(z, B.m)
	local H = i(D, G)

	if k(H, B.last or B.way) < 0 then H = { -H[1], -H[2], -H[3], -H[4] } end
	B.last = H
	local I, J = n(B.way, H, E), l(D, F)
	local K = {}
	for L = 1, 3 do
		local M = B.place and B.place[L] - C[L] or B.off[L]
		K[L] = M + (J[L] - M) * E
	end
	local L = j(D)
	local M, N = l(L, K), i(L, I)
	z.now = { M, N }
	t(z, z.prop, M, q(z.order, N))
end

function s.take(z, A, B, C, D)
if not z:ready() then return false end
	local E, F = u(z, A)
	if not E then return false end
	z.prop, z.hold, z.now = A, B, nil
	z.blend = { m = B, len = math.max(0.01, C), t = D, place = E, way = F }
	y(z, D)
	return true
end
function s.has(z, A, B)z.prop, z.hold, z.now, z.blend = A, B, nil, nil end
function s.to(z, A, B, C)
if not z:ready() or not x(z) then return false end
	local D, E = u(z, z.ent)
	if not D then return false end
	local F, G = v(z, z.hold)
	if z.now then F, G = z.now[1], z.now[2] end
	z.hold = A
	z.blend = { m = A, len = math.max(0.01, B), t = C, off = l(E, F), way = i(E, G) }
	y(z, C)
	return true
end
function s.tick(z, A)
if not z.ent then return end
	z.frames += 1

	if z.frames == 6 then
		z.rest = { d(c.GET_ROT, z.ent, 2) }
		t(z, z.ent, { 0, 0, 0 }, r[1], r[2], r[3])
	elseif z.frames == 9 then
		local B, C = z.rest, { d(c.GET_ROT, z.ent, 2) }
		t(z, z.ent, { 0, 0, 0 }, 0, 0, 0)
		local D, E = 999, nil
		if type(B[1]) == _ZS[1] and type(C[1]) == _ZS[1] then
			for F, G in ipairs(o) do
				local H = m(p(G, C[1], C[2], C[3]), i(p(G, B[1], B[2], B[3]), p(G, r[1], r[2], r[3])))
				if H < D then D, E = H, G end
				if F == 1 and H < 20 then break end
			end
		end
		e(string.format(_ZS[2], D, D < 20 and "" or _ZS[3]))
		if D < 20 then z.order = E else z:stop() end
		return
	end
	y(z, A)
end

function h.hidden_prop(z, A, B)
local C, D, E = A[1], A[2], A[3]
	local F = f.closest_old(C, D, E, 0.9, z)
	if not b.make(z, C, D, E) then return nil end
	for G = 1, B or 45 do
		vise.wait(0)
		local H = f.fresh_closest(C, D, E, 0.9, z, F)
		if H then
			b.show(H, false)
			b.solid(H, false)
			b.hold(H, true)
			return H
		end
	end
	return nil
end

function h.hand(z, A, B, C)
if type(A) ~= _ZS[1] or A < 1 then return nil end
	local D, E, F = C[1], C[2], C[3]
	local G = f.closest_old(D, E, F, 0.9, B)
	if not b.make(B, D, E, F) then return nil end
	for H = 1, 45 do
		vise.wait(0)
		local I = f.fresh_closest(D, E, F, 0.9, B, G)
		if I then
			b.show(I, false)
			b.solid(I, false)
			local J = { ped = z, bone = A, ent = I, frames = 0 }
for K, L in pairs(s) do J[K] = L end
			t(J, I, { 0, 0, 0 }, 0, 0, 0)
			return J
		end
	end
	e(_ZS[4])
	return nil
end



local z = {
	any = { _ZS[5], "h->b" },
	count = { _ZS[6], _ZS[7] },
	stop = { _ZS[8], _ZS[9] },
}
h.OVER_CARRY = 16 + 32
function h.stop_clip(A, B, C, D)d(z.stop, A, B, C, D) end



local A = { _ZS[10], _ZS[11] }
local B = { _ZS[12], _ZS[13] }
local C = {}
function C.check(D, E)
if not D.weapon or D.lost then return end
	if d(A, D.ped, D.weapon, 0, false) == false then
		D.lost = true
		e(string.format(_ZS[14], D.weapon, E))
	end
end
local function D(E)
local F = d(c.GET_SELECTED_WEAPON, E.ped)
	return type(F) == _ZS[1] and F ~= 0 and F ~= E.none and F or nil
end
function C.holster(E)
E.weapon = D(E)

	if E.weapon then
		E.holsters = d(B, E.weapon)
		d(c.SET_CURRENT_WEAPON, E.ped, E.none, false, 0, false, false, 0)
	end
end
function C.empty(E)
local F = D(E)
	if not E.weapon and not F then return end
	E.weapon = E.weapon or F
	if F then d(c.SET_CURRENT_WEAPON, E.ped, E.none, true, 0, false, false, 0) end
	e(string.format(_ZS[15], E.weapon, F and _ZS[16] or _ZS[17], tostring(E.holsters)))
	E:check(_ZS[18])
end
function h.carried(E)
local F, G = d(z.any, E), d(z.count, E)

	return F == true and type(G) == _ZS[1] and G > 0 and G < 10 and G or 0,
		string.format(_ZS[19], tostring(F), tostring(G))
end
function C.carrying(E)
local F, G = h.carried(E.ped)
	e(_ZS[20] .. G)
	return F
end
function C.draw(E)
E:check(_ZS[21])
	local F = E.weapon
	if E.lost and F then pcall(vise.native.call, _ZS[22], _ZS[23], E.ped, F, 1) end
	E.weapon, E.lost = nil, nil
	if F and not D(E) then d(c.SET_CURRENT_WEAPON, E.ped, F, false, 0, false, false, 0) end
end
function h.hands(E)
local F = d(c.UNARMED_HASH, E)
	local G = { ped = E, none = type(F) == _ZS[1] and F ~= 0 and F or 0xA2719263 }
for H, I in pairs(C) do G[H] = I end
	return G
end



local E = {}
function h.job(F)table.insert(E, F) end
vise.on_tick(function(F)
	local G = table.remove(E, 1)
	if not G then return end
	local H, I = pcall(G)
	if not H then e(_ZS[24] .. tostring(I)) end
end)



function h.stand_back(F, G)
return { x = F.x + math.sin(F.h) * G, y = F.y - math.cos(F.h) * G, z = F.z, h = F.h }
end



function h.walk_straight(F, G, H, I)
local J = buffer.create(80)
	buffer.writef32(J, 0x00, G.x)
	buffer.writef32(J, 0x04, G.y)
	buffer.writef32(J, 0x08, G.z)
	buffer.writef32(J, 0x10, H or 1.0)
	buffer.writei32(J, 0x14, 8000)
	buffer.writeu8(J, 0x18, 1)
	buffer.writef32(J, 0x1C, I or 0)
	buffer.writef32(J, 0x20, G.h)
	local K = {}
	for L = 0, 9 do
		K[L + 1] = string.format(_ZS[25], buffer.readu32(J, L * 8 + 4), buffer.readu32(J, L * 8))
	end
	local L, M = pcall(vise.native.call, _ZS[26], _ZS[27], F, table.unpack(K))
	if not L then e(_ZS[28] .. tostring(M)) end
	return L
end




function h.walk_to(F, G, H)
local I, J, K = H.clock, H.frame, H.cancel
	local L = false
	local M = 0.0
	local function N()
local O, P = d(c.GET_ENTITY_COORDS, F, true)
		return type(O) == _ZS[1] and math.sqrt((O - G.x) ^ 2 + (P - G.y) ^ 2) or math.huge
	end
	local function O()
local P = G.h - (d(c.GET_ENTITY_HEADING, F) or G.h)
		return math.atan2(math.sin(P), math.cos(P))
	end

	local function P()
d(c.GO_TO_COORD, F, G.x, G.y, G.z, 1.0, string.rep("\0", 16), 0, 786603, 0.0)
	end

	local function Q(R, S)
local T, U, V, W = I(), 0.0, false, math.huge
		local X, Y = d(c.GET_ENTITY_COORDS, F, true)
		local Z, _ = O(), I()
		while I() - T < R do
			vise.wait(0)
			if J then J() end
			local aa = N()
			W = math.min(W, aa)
			if K and K() or S and aa > W + 0.5 then
				L = true
				return
			end
			local ab, ac = d(c.GET_ENTITY_COORDS, F, true)
			local ad, ae = O(), I()
			local af = ae - _
			if af > 0 and type(ab) == _ZS[1] and type(X) == _ZS[1] then
				local ag = math.sqrt((ab - X) ^ 2 + (ac - Y) ^ 2)
				if ag / af > 0.04 or math.abs(math.atan2(math.sin(ad - Z), math.cos(ad - Z))) / af > 0.08 then
					U, V = 0.0, true
					M += ag
				else
					U += af
				end
				if U >= (V and 0.25 or 1.0) then return end
				X, Y, Z, _ = ab, ac, ad, ae
			end
		end
	end
	local aa = N()
	if aa > 2.5 then
		P()
		local ab = I()
		while I() - ab < 10.0 and N() > 1.6 and not L do
			vise.wait(0)
			L = K ~= nil and K() == true
		end
	end
	local ab = 0
	while not L and ab < 2 and (ab == 0 or N() > 0.35) do
		ab += 1
		if ab == 2 then P() Q(8.0, false) end
		if not L then
			h.walk_straight(F, G, 1.0, 0.25)
			Q(8.0, true)
		end
	end
	local ac, ad = N(), math.deg(O())
	local ae, af = d(c.GET_ENTITY_COORDS, F, true)
	local ag, R = G.x - (tonumber(ae) or G.x), G.y - (tonumber(af) or G.y)
	local S, T = R * math.cos(G.h) - ag * math.sin(G.h), ag * math.cos(G.h) + R * math.sin(G.h)
	if not L and ac <= 0.6 and math.abs(ad) > 12.0 then

		pcall(vise.native.call, _ZS[29], _ZS[30], F,
			G.x - math.sin(G.h) * 5.0, G.y + math.cos(G.h) * 5.0, G.z, 2500)
		Q(3.0, true)
	end
	local U = N()
	local V = U <= 0.6 and not L
	if not V then d(c.CLEAR_TASKS_SOFT, F, false, false) end
	return V, { cancelled = L, start = aa, walked = M, orders = ab, gap = ac, off = ad, away = U, turn = math.deg(O()), ahead = S, side = T }
end




local function aa(ab, ac)
local ad, ae = d(c.GET_ENTITY_COORDS, ab, true)
	local af = d(c.GET_ENTITY_HEADING, ab)
	if type(ad) ~= _ZS[1] or type(af) ~= _ZS[1] then return 0.0 end
	local ag, F = ac.x - ad, ac.y - ae
	if ag * ag + F * F < 0.01 then return 0.0 end
	local G = math.atan2(-ag, F) - af
	return math.atan2(math.sin(G), math.cos(G))
end
local function ab(ac, ad, ae, af)
local ag, F, G = d(c.GET_ENTITY_HEADING, ac), aa(ac, ad), ae()
	if type(ag) ~= _ZS[1] then return end
	local H = math.clamp(math.abs(F) / 2.5, 0.15, 1.2)
	for I = 1, 300 do
		if af and af() then return end
		local J = math.min(1.0, (ae() - G) / H)
		d(c.SET_ENTITY_HEADING, ac, ag + F * J * J * (3 - 2 * J))
		if J >= 1.0 then return end
		vise.wait(0)
	end
end
local ac = math.rad(4)
function h.face(ad, ae, af)
local ag, F = af.clock, af.cancel
	if math.abs(aa(ad, ae)) > ac then

		pcall(vise.native.call, _ZS[29], _ZS[30], ad, ae.x, ae.y, ae.z or 0.0, 1500)
		local G, H, I = ag(), aa(ad, ae), ag()
		for J = 1, 400 do
			vise.wait(0)
			if F and F() then return false, math.deg(aa(ad, ae)) end
			local K, L = ag(), aa(ad, ae)
			if math.abs(L - H) > 0.01 then H, I = L, K end
			if math.abs(L) <= ac or K - I > 0.35 or K - G > 1.6 then break end
		end
		if math.abs(aa(ad, ae)) > ac then
			d(c.CLEAR_TASKS_SOFT, ad, false, false)
			ab(ad, ae, ag, F)
			if F and F() then return false, math.deg(aa(ad, ae)) end
		end
	end
	return true, math.deg(aa(ad, ae))
end



local ad = {}
function ad.stop(ae)
if ae.state == "over" then return end
	local af = ae.state
	ae.state = "over"
	if af == "there" then
		if ae.dh then d(z.stop, ae.ped, ae.dh, ae.ch, ae.blend) end
		if not ae.carry then d(c.CLEAR_TASKS_SOFT, ae.ped, false, false) end

		local ag, F, G = ae.hands, ae.clock, ae.clock()
		h.job(function()
			while F() - G < ae.blend + 0.2 do vise.wait(0) end
			ag:draw()
		end)
	end
end

function h.settle(ae, af, ag, F)
local G, H, I = d(c.GET_ENTITY_COORDS, ae, true)
	local J = d(c.GET_ENTITY_HEADING, ae)
	if type(G) ~= _ZS[1] or type(J) ~= _ZS[1] then return end
	local K = (af.h or J) - J
	K = math.atan2(math.sin(K), math.cos(K))
	local L = ag()
	for M = 1, 300 do
		local N = math.min(1.0, (ag() - L) / math.max(F, 0.05))
		local O = N * N * (3 - 2 * N)
		d(c.SET_COORDS, ae, G + (af.x - G) * O, H + (af.y - H) * O, I, false, false, false, 0.0)
		d(c.SET_ENTITY_HEADING, ae, J + K * O)
		if N >= 1.0 then return end
		vise.wait(0)
	end
end
function h.at_place(ae, af, ag)
local F = { ped = ae, state = "walks", blend = ag.blend or 0.5, clock = ag.clock }
for G, H in pairs(ad) do F[G] = H end
	local G = g.move_watch(ag.clock)
	local H = false
	local function I()
local J = h.hands(ae)
		F.hands = J
		J:holster()
		local K, L = ag.dict and vise.joaat(ag.dict) or nil, ag.clip and vise.joaat(ag.clip) or nil
		if K then d(c.REQ_ANIM_DICT, K) end
		local M, N = h.walk_to(ae, h.stand_back(af, ag.back or 0.0), {
			clock = ag.clock,
			cancel = function()return F.state == "over" or G() end,
		})
		if M and F.state ~= "over" then
			J:empty()
			F.carry = J:carrying() > 0
			if K then
				local O = ag.clock()
				while d(c.ANIM_DICT_LOADED, K) ~= true and ag.clock() - O < 3.0 do vise.wait(0) end
			end
			local O, P = 0.0, 0.0
			if ag.face then
				O = math.deg(aa(ae, ag.face))
				M, P = h.face(ae, ag.face, { clock = ag.clock, cancel = function()return F.state == "over" or G() end })
				if not M then
					N.cancelled = true
					d(c.CLEAR_TASKS_SOFT, ae, false, false)
				end
				e(string.format(_ZS[31], O, P, M and "" or _ZS[32]))
			end
			if M and K then
				local Q = buffer.create(0x200)
				buffer.writeu32(Q, 0x08, K)
				buffer.writeu32(Q, 0x0C, L)
				buffer.writef32(Q, 0x14, 1.0)
				buffer.writef32(Q, 0x18, 1.0)
				buffer.writef32(Q, 0x20, F.blend)
				buffer.writef32(Q, 0x24, F.blend)
				buffer.writei32(Q, 0x28, -1)
				buffer.writeu32(Q, 0x38, 1 + (F.carry and h.OVER_CARRY or 0))
				buffer.writef32(Q, 0x50, F.blend)
				d(c.PLAY_SCRIPTED_ANIM, ae, Q)
				F.dh, F.ch = K, L
			end
			if M and F.state ~= "over" then F.state = "there" end
		end
		if not M or F.state ~= "there" then
			M = false
			F.state = "over"
			J:draw()
		end
		e(string.format(_ZS[33],
			M and "there" or _ZS[34], N.start, N.gap, N.off, N.turn, N.ahead, N.side, N.cancelled and _ZS[32] or ""))
		H = true
		if ag.done then ag.done(M, N) end

		if M and K and ag.face then
			local O, P = ag.clock(), 0
			while F.state == "there" do
				vise.wait(0)
				if ag.clock() - O >= 0.1 then
					O = ag.clock()
					local Q = math.abs(math.deg(aa(ae, ag.face)))
					if Q > 4.0 and F.state == "there" then
						P += 1
						if P <= 3 then e(string.format(_ZS[35], Q)) end
						ab(ae, ag.face, ag.clock, function()return F.state ~= "there" end)
					end
				end
			end
		end
	end
	h.job(function()
		local J, K = pcall(I)
		if J then return end

		e(_ZS[36] .. tostring(K))
		F.state = "over"
		d(c.CLEAR_TASKS_SOFT, ae, false, false)
		if F.hands then F.hands:draw() end
		if ag.done and not H then ag.done(false, {}) end
	end)
	return F
end



local ae = {}
local af = { _ZS[37], _ZS[38] }
local ag = { _ZS[39], _ZS[40] }
local F = { _ZS[41], "h->b" }
local G, H = 0.35, math.rad(12)
local I = 0
local function J(K)return d(af, K, false) == true end
local function K(L, M)
local N, O = d(c.GET_ENTITY_COORDS, L, true)
	local P = M and type(N) == _ZS[1] and math.sqrt((N - M.x) ^ 2 + (O - M.y) ^ 2) or 0.0
	local Q = M and M.h and M.h - (tonumber(d(c.GET_ENTITY_HEADING, L)) or M.h) or 0.0
	return P, math.abs(math.atan2(math.sin(Q), math.cos(Q)))
end
local function L(M, N)return N ~= nil and d(c.IS_PLAYING_ANIM, M, N[1], N[2], 3) == true end
function h.free(M)
if M == nil then return end
	if ae[M] and ae[M].lift then b.hold(M, false) end
	ae[M] = nil
end
function h.acting(M)return M ~= nil and ae[M] ~= nil end
function h.act(M, N)
if M == nil then return end
	h.free(M)
	if N.spot and not N.clip and not N.settle and N.scenario and J(M) then
		local O, P = K(M, N.spot)
		if O <= G and P <= H then return end
	end
	local O = { o = N, step = "end", t = 0.0, all = 0.0, still = 0.0, walked = 0.0, turned = 0.0 }
if L(M, N.clip) then
		d(z.stop, M, N.clip[1], N.clip[2], N.clip[3] or 0.8)
		local P, Q, R = d(c.GET_ENTITY_COORDS, M, true)
		if N.up and type(R) == _ZS[1] and N.up > R then O.lift = { x = P, y = Q, z = R } else b.hold(M, false) end
	elseif J(M) then
		d(c.CLEAR_TASKS_SOFT, M, false, false)
	else
		O.step = "stop"
	end
	ae[M] = O
end

local function M(N, O, P)
if not vise.native.handle_valid(N) or d(c.ENTITY_EXISTS, N) ~= true then return true end
	local Q, R = pcall(vise.native.call, _ZS[42], "h->b", N)
	if Q and R == true then
		if O.lift then b.hold(N, false) end
		return true
	end
	O.all += P
	if O.all > 40.0 then return true end
	if d(F, N) == true then return false end
	local S = O.o
	O.t += P
	if O.step == "end" and O.lift then
		local T = math.min(1.0, O.t / (S.clip[3] or 0.8))
		d(c.SET_COORDS, N, O.lift.x, O.lift.y, O.lift.z + (S.up - O.lift.z) * T * T * (3 - 2 * T), false, false, false, 0.0)
		if T < 1.0 then return false end
		O.lift = nil
		b.hold(N, false)
	end
	if O.step == "end" then
		if O.t < (S.wait or 2.5) and (L(N, S.clip) or J(N)) then return false end
		O.left, O.step, O.t = O.t, "stop", 0.0
	end
	if O.step == "stop" then
		if S.settle then
			local T = tonumber(d(ag, N)) or 0.0
			O.still = T < 0.15 and O.still + P or 0.0
			if O.still < 0.2 and O.t < 2.5 then return false end
		end
		local T = K(N, S.spot)
		if T > G then
			O.walked = T
			if T > 2.5 then d(c.GO_TO_COORD, N, S.spot.x, S.spot.y, S.spot.z, S.pace or 1.0, string.rep("\0", 16), 0, 786603, 0.0)
			else h.walk_straight(N, { x = S.spot.x, y = S.spot.y, z = S.spot.z, h = S.spot.h or tonumber(d(c.GET_ENTITY_HEADING, N)) or 0.0 }, S.pace or 1.0, 0.25) O.last = true end
		end
		O.step, O.t, O.still = "walk", 0.0, 0.0
	end
	if O.step == "walk" then
		if O.walked > 0 then
			local T = K(N, S.spot)
			local U = tonumber(d(ag, N)) or 0.0
			O.still = U < 0.15 and O.still + P or 0.0
			if O.t < 20.0 and O.still < (T <= G and 0.2 or 1.5) then return false end
			if not O.last and T > G and T < 2.5 then
				O.last, O.t, O.still = true, 0.0, 0.0
				h.walk_straight(N, { x = S.spot.x, y = S.spot.y, z = S.spot.z, h = S.spot.h or 0.0 }, S.pace or 1.0, 0.25)
				return false
			end
		end
		local T, U = K(N, S.spot)
		if U > H then
			O.turned = math.deg(U)
			local V, W, X = d(c.GET_ENTITY_COORDS, N, true)
			if type(V) == _ZS[1] then
				pcall(vise.native.call, _ZS[29], _ZS[30], N, V - math.sin(S.spot.h) * 5.0, W + math.cos(S.spot.h) * 5.0, X, 2500)
			end
		end
		O.step, O.t = "turn", 0.0
	end
	if O.turned > 0 and O.t < 2.8 then
		local T, U = K(N, S.spot)
		if U > H then return false end
	end
	if S.order then
		local T, U = pcall(S.order, N)
		if not T then e(_ZS[24] .. tostring(U)) end
	elseif S.scenario then
		d({ _ZS[43], _ZS[44] }, N, vise.joaat(S.scenario), -1, true, 0, tonumber(d(c.GET_ENTITY_HEADING, N)) or 0.0, false)
	end
	if I < 15 and (O.left or O.walked > 0 or O.turned > 0) then
		I += 1
		e(string.format(_ZS[45], O.left or 0.0, O.walked, O.turned, S.scenario or _ZS[46]))
	end
	return true
end
function h.people(N)
if next(ae) == nil or not vise.native.available() then return end
	for O, P in pairs(table.clone(ae)) do
		if ae[O] == P then
			local Q, R = pcall(M, O, P, N)
			if not Q then e(_ZS[47] .. tostring(R)) end
			if (not Q or R) and ae[O] == P then ae[O] = nil end
		end
	end
end

return h
