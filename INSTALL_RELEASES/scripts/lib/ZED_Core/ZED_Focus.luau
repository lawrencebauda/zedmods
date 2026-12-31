--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]] local _ZS={} do local m={} for i=0,255 do m[string.char(i)]=string.char((i*181+221)%256) end for s in string.gmatch((string.gsub("\135\019T\012\200\193\009\009\060\094\186\094\135\200\142\060T\019\186T\241\060\019\060\251\012\186T\142\251\0605\200w\063s\220\190\033\016\125\145w\002\193T\135\159\060\142\094\009\009\186T\043\043\186\200M\251\060\251\012\186\251\234\186\200M\251\060\251\012\186\176T\094vw\063s\220\190\033\016\125w\002\193T\135\159\060\142\094\009\009\186\193\200\176\2345\200\186\200M\251\060\251\012\186e\193\234\176\186\200M\251\060\251\012\186\176T\094vw\200M\251\060\251\012\009\009\186\094\200\251\186\200M\251\060\251\012\186\060\094\186e\234\142\152\094\186\251T\193\002\200\251w\005\138\0468\254\009\023\179\138\138\022\023\138\005\023\155\063h\023\046\244a\203\254\023\220\254\023\237\138r\023w\005\138\0468\254\009\023\040\254\023\040\254w\162\179\138rs\023\179\138\138\022\023w\002\193T\135\159\060\142\094\009\009\002\200\251\186\094\142\193\200\200M\186\142\234\234\193\043\186e\193\234\176\186\210\234\193\019\043\186\142\234\234\193\043w\213\190s\1458\005s\1458\005\016\125\145w\2378P\145haw\169\200\043\186\060P\244\162h\254J\046\244a\203\186a\220\237\162\173\039\237\162w\005\138\0468\254\009\023\169\200\043\186\060P\244\162h\254J\046\244a\203\186a\220\237\162\173\039\237\162\023\203\220\203\023\237\138\155\023\179\138\244\203s\023\237\138\023a\220\237\162\254w",".",m)),"([^%z]*)%z") do _ZS[#_ZS+1]=s end end





















local a = require("ZED_Core/ZED_Core")
local b, c, d, e = a.N, a.nat, a.log, a.dist
local f = {}

local g = { _ZS[1], _ZS[2] }
local h, i = { _ZS[3], _ZS[4] }, { _ZS[5], "h->" }
local j = { _ZS[6], "h,b->" }
local k, l = 4, 0.35

local m = {}
local n = {}
local o = nil

local function p(q)return vise.native.handle_valid(q) and c(b.ENTITY_EXISTS, q) == true end
function f.watch(q, r, s)m[q] = { list = r, cfg = s, active = false, said = 0 } end
function f.on(q)
return q ~= nil and (c(g, q, 1) == true or c(g, q, 0) == true)
end
function f.drop(q)
if q == nil or not n[q] then return end
	n[q] = nil
	if not p(q) then return end
	c(i, q)
	c(j, q, false)
end
function f.next_look()
local q = m.cards
	o = math.floor(tonumber(o or q and q.cfg.card_focus_look) or k) % 35 + 1
	d(_ZS[7] .. o)
	return o
end
local q = 0
function f.tick(r)

q += 1
	if q < 3 then return end
	q = 0
	local s = next(n) ~= nil
	for t, u in pairs(m) do s = s or next(u.list() or {}) ~= nil end
	if not s then return end
	local t = nil
for u, v in pairs(m) do
		local w = v.list() or {}
		local x = math.clamp(math.floor(tonumber(o or v.cfg.card_focus_look) or k), 0, 35)
		if next(w) ~= nil and t == nil then t = f.on(r) end
		local y = x > 0 and next(w) ~= nil and t == true
		if y ~= v.active then
			v.active = y
			v.said += 1
			if v.said <= 4 then d(string.format(_ZS[8], u, y and _ZS[9] .. x or "off")) end
		end
		local z = {}
		if y then
			for A, B in pairs(w) do
				z[B] = true
				local C = n[B]
				if (not C or C.look ~= x) and p(B) then
					if C then c(i, B) end
					n[B] = { look = x, kind = u }
					c(h, B, x)
					c(j, B, true)
				end
			end
		end
		local A = {}
		for B, C in pairs(n) do if C.kind == u and not z[B] then A[#A + 1] = B end end
		for B, C in ipairs(A) do f.drop(C) end
	end
end









local r, s, t = 0.62, 7.0, 13.0
local u = { 218, 226, 228 }
local v = {
	{ life = 2.10, every = 1.00, spread = 0.05, from = 0.18, to = 1.00, rows = { 0, 1 }, turn = { 0.62, 0.84 }, fade = { 0.78, 1.00 }, rise = 0.25, strong = 1.00 },
	{ life = 0.62, every = 0.68, spread = 0.12, from = 0.26, to = 1.08, rows = { 2, 3 }, turn = { 0.36, 0.56 }, fade = { 0.72, 1.06 }, rise = 0.05, strong = 1.05 },
}
local function w(x, y, z)return math.clamp((x - y) / (z - y), 0.0, 1.0) end
local x = { _ZS[10], _ZS[11] }
local y, z = buffer.create(4), buffer.create(4)
local A = { of = {}, pic = nil }
local function B(C, D, E)
local F, G = pcall(vise.native.call, x[1], x[2], C, D, E, y, z)
	if not (F and G == true) then return nil, 0.0 end
	return buffer.readf32(y, 0), buffer.readf32(z, 0)
end
local C = {}
for D = 0, 3 do
	for E = 0, 3 do C[D * 4 + E + 1] = { E * 0.25, D * 0.25, (E + 1) * 0.25, (D + 1) * 0.25 } end
end
local D = { u[1], u[2], u[3], 0.0 }
local E = {}
local F = { { 0.25, 0.0, 0.0 }, { 0.0, 0.25, 0.0 }, { 0.0, 0.0, 0.25 } }

local function G(H, I, J, K, L)
local M, N = B(H, I, J)
	if not M then return nil end
	local O = 0.0
	for P, Q in ipairs(F) do
		local R, S = B(H + Q[1], I + Q[2], J + Q[3])
		if not R then return nil end
		O += ((R - M) * K) ^ 2 + ((S - N) * L) ^ 2
	end
	return math.sqrt(O / 2) / 0.25
end
function f.draw(H, I)
local J = A.of
	if next(n) == nil then
		if next(J) ~= nil then table.clear(J) end
		return
	end
	if A.pic == false then return end
	local K, L = 0, 0
	for M, N in pairs(n) do
		local O = m[N.kind].cfg
		local P = math.clamp(tonumber(O.card_focus_ring) or l, 0.0, 3.0)
		if P <= 0 then continue end
		local Q = J[M]
		if not Q then
			Q = { next = { 0.0, 0.4 }, list = {}, look = 0.0, near = 0.0 }
			J[M] = Q
		end
		Q.look -= I
		local R = Q.look <= 0
		if R then
			Q.look = 0.1
			Q.x, Q.y, Q.z = c(b.GET_ENTITY_COORDS, M, true)
			local S, T, U = c(b.CAM_COORD)
			Q.near = type(Q.x) == _ZS[12] and type(S) == _ZS[12] and 1.0 - w(e(Q.x, Q.y, Q.z, S, T, U), s, t) or 0.0
		end
		if Q.near <= 0 then continue end
		if A.pic == nil then
			local S, T = pcall(H.picture, _ZS[13])
			A.pic = S and T or false
			if not A.pic then d(_ZS[14]) end
			return
		end
		if K == 0 then K, L = H.width(), H.height() end
		if R then Q.metre = G(Q.x, Q.y, Q.z, K, L) end
		local S = Q.list
		for T, U in ipairs(v) do
			Q.next[T] -= I
			if Q.next[T] <= 0 then
				Q.next[T] = U.every * (1.0 + U.spread * (2.0 * math.random() - 1.0))
				local V = table.remove(E) or {}
				V.t, V.kind, V.col = 0.0, U, math.random(1, 4)
				S[#S + 1] = V
			end
		end
		for T = #S, 1, -1 do
			local U = S[T]
			U.t += I
			if U.t >= U.kind.life then E[#E + 1] = table.remove(S, T) end
		end
		if not Q.metre then continue end
		local T, U = B(Q.x, Q.y, Q.z)
		if not T then continue end
		local V, W = T * K, U * L
		local X = Q.near * math.clamp(tonumber(O.card_focus_ring_alpha) or 0.17, 0.0, 1.0)
		for Y, Z in ipairs(S) do
			local _ = Z.kind
			local aa = _.from + (_.to - _.from) * Z.t / _.life
			local ab = math.min(P * aa * Q.metre / r, L)
			local ac = X * _.strong * math.min(1.0, Z.t / _.rise) * (1.0 - w(aa, _.fade[1], _.fade[2]))
			local ad = w(aa, _.turn[1], _.turn[2])
			for ae = 1, 2 do
				local af = ac * (ae == 1 and 1.0 - ad or ad)
				if af > 0.006 then
					D[4] = af
					H.image(A.pic, V - ab, W - ab, ab * 2, ab * 2, D, C[_.rows[ae] * 4 + Z.col])
				end
			end
		end
	end
	for aa in pairs(J) do if not n[aa] then J[aa] = nil end end
end

return f
