--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]] local _ZS={} do local m={} for i=0,255 do m[string.char(i)]=string.char((i*183+83)%256) end for s in string.gmatch((string.gsub("\011\003\025\144\137\137\011\144\130\151\1655\158\032\137\018\060\137\187i\217\126bp\147Q\155\042b\224\182b\189\154\155\224\126\175\175\224\155\231\147\126\155i\217\126bp\147\154\189\140\155p\147b\217\140\126\155\189\196\252\187\155\211\224\147\126\155pb\182\126\155i\126\133\196\217\126\155\147\154\224\155\182\126\224\224b\140\126\218\187i\217\126bp\147Q\155\189\196\155\224\126p\196\189w\155\182\126\224\224b\140\126\155\189\196\252\155\211\187\147\126\155b\175\217\126bw\010\155\224\126\175\175\224\155\231\147\126\155p\147b\217\140\126\187\154\231\155\154\224\155\196\189\155\154\231\224\155\252b\010\187\224\147\126\155\147b\224\155\189\196\155w\217\154\175\175\187i\217\126bp\147Q\155\182\154\224\224\154\196\189\155\018\155w\196\189\126\155b\189w\155\224b\245\126w\155\211\187\218\239\155\042b\224\182b\189\154\155\252\217\154\231\126\224\155\252\147\126\189\155\224\147\126\155\147b\224\155\189\196\155\224\231b\217\224\155b\189\010\155\182\196\217\126\187i\217\126bp\147Q\155p\147b\217\140\126\155\231b\168\126\189\155\133\217\196\182\155\147\154\224\155p\196\238\189\231\126\217\239\155\224\147\126\155\147b\224\155\187\021\186\000\158QQT\000\158\007T\007\158\035\007T\207\130\137\158\207\187\238\032\025\239\224\231\217\246mi\187\203\147\196\189\126Q\155\147\154\224\155\252\196\217w\224\155pb\189\189\196\231\155i\126\155\203\238\231\155\196\189\155\231\147\126\155\182\126\224\224b\140\126\187\203\147\196\189\126Tp\147b\231\187\021\186\000\158QQT\130\151\151T\007\158\035\007T\214\158\000\000\130\172\158\187\238\032\025\246mi\187\203\147\196\189\126Q\155\182\126\224\224b\140\126\155\190w\155\154\189\231\196\155\147\154\224\155p\147b\231Q\155\190\224\187\021\186\000\158QQT\144\207\158\130\249T\007\158\035\007T\207\130\137\158\207\187\186\155\147\126b\217w\155\010\196\238\155\175\196\245\126\155\140\196\154\189\140\155\175\196\238w\187\186\204\245\126\155\140\196\231\155\224\196\182\126\231\147\154\189\140\155i\154\140\140\126\217\155\010\196\238\155\182\154\140\147\231\155\175\154\168\126\187\144\196\182\126\155\231\196\155\182\010\155\224\203\196\231\239\155\186\204\175\175\155\147b\189w\155\154\231\155\196\245\126\217\155\231\196\155\010\196\238\187\186\155\168\189\196\252\155\010\196\238\155b\217\126\155\231\147\126\155\196\189\126\155\147\154\231\231\154\189\140\155\231\147\196\224\126\155ib\189\168\224\187\144\196\182\126\155\231\196\155\182\010\155\224\203\196\231\187\186\155\147b\245\126\155\224\196\182\126\231\147\154\189\140\155i\126\231\231\126\217\155\133\196\217\155\010\196\238\187\010b\224\182b\189\154T\187\224\231\217\154\189\140\187\203\147\196\189\126T\217\126b\175Tp\147b\231\187\147\126\154\224\231Tp\147b\217\140\126\187\196\238\217\155\196\252\189\187\011\003\0395\165\018\060J\158\011\165\025\165J\025\130\151\151\187\011\003\032\137\151J\011\032\039\060\046\130\032\144\060C\144J\187\011\003\151\158\032\158J\032\011\039\165\158\039\046\144\046\018\025\187\011\003J\151\165\018C\025\130\039\130\032\018\032\158\046\060\137\187\011\003J\011\0605\165\039\039\060\011\046\018\018\16555\032\187\147\239\238\032\025\239i\246m\187\011\003\032\046\137\011\018\060\137\165\151\025\025\060\011\039\011\032\187i\217\126bp\147Q\155\231\147\126\155w\196\196\217\155\133\126\175\231\155\133\217\196\182\155\175\126\133\231\155\231\196\155\217\154\140\147\231\155\211\182\126\231\217\126\224\218Q\155\190\224X\155\190w\155\133\175b\231\155\203\175bp\126\224\239\155\190\224\187\231\147\126\155p\147b\217\140\126\155\140\196\126\224\155\190\253\025\133\155\182\155\231\196\155\231\147\126\155\217\154\140\147\231\239\155\190\253\025\133\155\182\155\238\203\239\155\190\253\025\133\155\182\155b\147\126bw\187\189\196\189\126Q\155\231\147\126\155\182\154ww\175\126\155\154\224\155\238\224\126w\187\011\003\158\0255\018C\039\046C\165\025\011CJ5\151\039\187\147\239\154\032\025\239i\246m\187i\217\126bp\147Q\155w\196\196\217\155\133bp\126\155\190\224\155b\231\155\190\253\025\133\239\155\190\253\025\133\239\155\190\253\025\133\239\155\147\126bw\154\189\140\155\190\253\025\133\239\155\203\217\126\245\154\126\252\155\190\224\155\211\190\224\218\187\189\196\231\155\133\196\238\189w\187w\154w\155\189\196\231\155\224\203b\252\189\187\189\196\231\155\175\196bw\126w\187w\126\245Tp\147b\217\140\126T\140b\182\126\187w\126\245Tp\147b\217\140\126T\196\252\189\187\140b\182\126\203\175b\010\123\154\189\231\126\217bp\231\154\196\189T\203\217\196\203\123b\182i\154\126\189\231\123i\238\231\231\196\189T\203\217\126\224\224Tp\175\126\217\168T\224\147\238\231\231\126\217\123w\154\217\126p\231\187i\217\126bp\147Q\155p\147b\217\140\126\155b\217\182\126w\239\155\182\196w\126\175\155\187\182\154\224\224\154\189\140\187p\147b\217\140\126Tb\217\182\126w\187\011\0035\025\0465\151\130\144\165C\025J\011\130\060\011J\187\245\032\239\154\032\025\239\133\032\025\239i\239i\239\133\032\025\246m\187i\217\126bp\147Q\155\126\003\203\175\196\224\154\196\189\155\187pb\175\175\126w\187\133b\154\175\126wQ\155\187i\154\140T\245b\238\175\231T\224\154\175\126\189\231\187\231\217\196\238i\175\126\187i\217\126bp\147Q\155\203\196\175\154p\126\155p\147\126p\168Q\155\224\231b\217\224\155\190w\239\155\147\154\140\147\126\224\231\155b\175\175\196\252\126w\155\190\224\239\155\224p\196\217\126\155\190\224\239\155b\224\168\126w\155b\140b\154\189\155\190w\155\231\154\182\126\224\187w\126\245T\189\196T\224\231b\217\224\187\011\003\165\025\0115\151C\011\137\025\151\0255\018\165\137\032\187\245\032\239\154\032\025\239\154\032\025\239\154\032\025\239\133\032\025\239\133\032\025\246m\187i\217\126bp\147Q\155w\154w\155\189\196\231\155\182\196\245\126\239\155\231\217\010\154\189\140\155\231\147\126\155\196\231\147\126\217\155\252b\010\187i\217\126bp\147Q\155w\196\196\217\155\217b\231\154\196\155\190\253\025\133\239\155\175\196p\168\126w\155\190\224\187i\217\126bp\147Q\155w\196\196\217\155p\175\196\224\126w\155b\140b\154\189\239\155\217b\231\154\196\155\190\253\025\133\239\155\175\196p\168\126w\155\190\224\187i\217\126bp\147Q\155\203\217\126\245\154\126\252Q\155\187\203\175bp\126Tp\147b\217\140\126\187p\147b\217\140\126T\189\126\126w\126w\187\172\158\007\155\130\028\130\042\187p\196\189w\126\189\224\126w\187p\126\189\231\126\217\187",".",m)),"([^%z]*)%z") do _ZS[#_ZS+1]=s end end







return function(a)
local b = require("ZED_Core/ZED_Core")
local c = require("ZED_Core/ZED_Props")
local d = require("ZED_Core/ZED_Notice")
local e = require("ZED_Core/ZED_Prompts")
local f = require("ZED_Core/ZED_Hud")
local g = require("ZED_Core/ZED_NPC")
local h = a.ACQ
local i = a.CFG
local j = a.KIT
local k = a.LOGN
local l = a.MAP
local m = a.N
local n = a.S
local o = a.SLOW
local p = a.TR
local q = a.WP
local r = a.YAS
local s = a.anim_once
local t = a.dist
local u = a.log_
local v = a.nat
local w = a.notice
local x = a.player
local y = a.save_kit
local z = a.world_prompt
local A = a.wp_drop

o.BANG = { id = _ZS[1], key = c.KEY.charge, own = c.KEY.charge_own, game = c.KEY.charge, secs = 10.0, chk = 0 }
function o.breach_ready(B)
local C = j
C.big, C.soon = true, false
	if not C.gift then C.gift, C.order = true, (C.order or 0) + 1 end
	y()
	r.packs = nil
	if not B then o.yas_after() end
	u(_ZS[2] .. (if B then _ZS[3] else ""))
end
function o.breach_soon(B)
local C = j
if C.big or C.soon or not j.drill then
		u(_ZS[4] .. (C.big and _ZS[5] or C.soon and _ZS[6] or _ZS[7]) .. ")")
		return
	end
	C.soon, C.way = true, B
	y()
	u(_ZS[8] .. tostring(B) .. _ZS[9])
end
local B = 3.0
o.soon_t, o.soon_n = B, 0.0
function o.breach_wait(C)
local D = j
if not D.soon or D.big then return end
	o.soon_n += C
	if o.soon_n < 1.0 then return end
	local E = x()

	if not E or tonumber(v(m.GET_WANTED, E)) ~= 0 then
		o.soon_t = B
	elseif b.S.mode == "idle" and next(b.S.robbed) == nil then
		o.soon_t -= o.soon_n
	end
	o.soon_n = 0.0
	if o.soon_t <= 0 then
		o.soon_t = B
		D.soon = false
		o.breach_ready()
	end
end
function o.breach_take()
local C = j
o.breach_n = math.max(1, C.order or 0)
	C.breach, C.order = (C.breach or 0) + (C.order or 0), 0
	y()
	u(_ZS[10] .. C.breach)
	if r.at_counter then r.pick = true else o.breach_taken() end
end
function o.breach_taken()
f.item(string.format(f.TEXT.breach_added, o.breach_n or 1))
end
o.PH = { msg = { 0x7F8BA80D, 0x86F5101F } }
function o.yas_chat(C, D)
local E = o.PH.msg[C]
	local F, G = pcall(vise.native.call, _ZS[11], _ZS[12], E, p.t(D))
	if not (F and G == true) then u(_ZS[13]) return false end
	local H, I = pcall(vise.storage.get, _ZS[14])
	I = H and type(I) == "table" and I or {}
	if I["m" .. C] then return true end
	local J, K = pcall(vise.native.call, _ZS[15], _ZS[16], E)
	u(string.format(_ZS[17], C, tostring(J and K)))
	if J and K == true then
		I["m" .. C] = true
		pcall(vise.storage.set, _ZS[14], I)
		return true
	end
	pcall(vise.native.call, _ZS[18], _ZS[16], E)
	return false
end
function o.phone_words()
local C, D = pcall(vise.storage.get, _ZS[14])
	if not C or type(D) ~= "table" then return end
	for E, F in { i.yasmani_words, o.BIG_WORDS } do
		if D["m" .. E] then pcall(vise.native.call, _ZS[11], _ZS[12], o.PH.msg[E], p.t(F)) end
	end
end

local C = {
	loud = { _ZS[19], _ZS[20], _ZS[21] },
	banks = { _ZS[22], _ZS[23], _ZS[24] },
}
local function D()
local E = (j ).way == "banks" and "banks" or "loud"
	local F, G = (b.CFG )[_ZS[25] .. E], {}
	for H, I in ipairs(type(F) == "table" and #F > 0 and F or C[E]) do if type(I) == _ZS[26] and I ~= "" then G[#G + 1] = p.t(I) end end
	return #G > 0 and G or C[E]
end
o.BIG_WORDS = table.concat(D(), ". ") .. "."
function o.yas_after()
o.BIG_WORDS = table.concat(D(), ". ") .. "."
	local E, F = pcall(vise.storage.get, _ZS[27])
	if E and F == true then o.yas_chat(2, o.BIG_WORDS) end
	f.yasmani(D())
end
function o.bang_ratio()
return math.abs(tonumber(v(m.DOOR_GET_RATIO, o.BANG.id)) or 0)
end
function o.bang_look()
local E = o.BANG
	if not E.look then
		local F, G = pcall(vise.storage.get, _ZS[28])
		E.look = F and type(G) == "table" and { v = 2, own = G.own == true, back = G.v == 2 and G.back == true, down = G.v == 2 and G.down == true, up = G.v == 2 and G.up == true } or { v = 2, own = false, back = false, down = false, up = false }
	end
	E.key = E.look.own and E.own or E.game
	return E.look
end
function o.bang_pose(E, F)
local G = o.BANG
	local H = o.bang_look()
	local I = (F.h + math.pi) % (2 * math.pi)
	if H.own then
		v(m.SET_COORDS, E, F.x, F.y, F.z, false, false, false, 0.0)
		v(m.SET_ENTITY_HEADING, E, I)
		return _ZS[29]
	end
	return o.flat_pose(E, G.key, F, I, H.up == H.back, H.down, H.up)
end


function o.bang_safe(E)
if not E or not vise.native.handle_valid(E) or v(m.ENTITY_EXISTS, E) ~= true then return end
	for F, G in {
		{ _ZS[30], "h,b->", false },
		{ _ZS[31], "h,b->", true },
		{ _ZS[32], "h,b->", true },
		{ _ZS[33], "h,b->", true },
	} do pcall(vise.native.call, G[1], G[2], E, G[3]) end
	pcall(vise.native.call, _ZS[34], _ZS[35], E, 0xFF, false)
	c.hold(E, true)
	c.solid(E, false)
end
function o.bang_find(E, F)
local G = o.BANG.old
	for H, I in o.scan_near(E, F.x, F.y, F.z, 0.8, true) do
		if c.is(I.m, o.BANG.key) and (o.MINE[I.e] or G and not G[I.e] and c.made(I.e)) then
			o.MINE[I.e] = true
			return I.e
		end
	end
	return nil
end
function o.bang_remove(E)
local F = o.BANG
	local G = F.ent
	if not (G and vise.native.handle_valid(G) and v(m.ENTITY_EXISTS, G) == true) then G = F.at and o.bang_find(E, F.at) or nil end
	o.kill(G)
	F.ent, F.old = nil, nil
end
function o.bang_spot(E, F)
local G = F.h or 0.0
	local H, I, J = -math.sin(G), math.cos(G), 0.25
	local function K(L)
local M, N = F.x + I * L, F.y - H * L
		local O, P = o.ray(E, M, N, F.z + J, M + H * 2.5, N + I * 2.5, F.z + J)
		return P
	end
	local L, M, N = K(0), K(-0.12), K(0.12)
	local O = { x = F.x + H * 0.7, y = F.y + I * 0.7, z = F.z + J, h = G, hit = L ~= nil }
	if L then O.x, O.y = L.x, L.y end
	if M and N then
		local P = math.atan2(N.y - M.y, N.x - M.x)
		local Q = (P - G + math.pi) % (2 * math.pi) - math.pi
		if math.abs(Q) < 0.5 then O.h = P end
	end
	return O
end



o.BANG_DOOR = _ZS[36]
function o.bang_plate(E, F)
local G = F.h or 0.0
	local H, I = -math.sin(G), math.cos(G)
	local function J(K, L)
local M, N, O = F.x + I * K, F.y - H * K, F.z + L
		local P, Q = o.ray(E, M, N, O, M + H * 1.8, N + I * 1.8, O)
		if not P or not Q or o.model_of(P) ~= o.BANG_DOOR then return nil end
		return (Q.x - M) * H + (Q.y - N) * I
	end
	local K, L, M = {}, {}, -9.0
	for N, O in { 0.25, 0.45, 0.05 } do
		for P = -6, 6 do
			local Q = P * 0.12
			local R = J(Q, O)
			if O == 0.25 then L[#L + 1] = R and string.format("%.2f", R) or "-" end
			if R then
				local S, T, U = R, R, true
				for V, W in { { -0.08, 0.0 }, { 0.08, 0.0 }, { 0.0, -0.08 }, { 0.0, 0.08 } } do
					local X = J(Q + W[1], O + W[2])
					if not X then U = false break end
					S, T = math.min(S, X), math.max(T, X)
				end
				if U and T - S < 0.03 then
					K[#K + 1] = { s = Q, up = O, d = R }
					M = math.max(M, R)
				end
			end
			vise.wait(0)
		end
	end
	local N = nil
	for O, P in K do
		P.far = math.abs(P.s) + math.abs(P.up - 0.25) * 0.8
		if P.d > M - 0.05 and (not N or P.far < N.far) then N = P end
	end
	k.n = 0
	u(string.format(_ZS[37], table.concat(L, " "), #K,
		N and string.format(_ZS[38], N.s, N.up, N.d) or _ZS[39]))
	if not N then return nil end
	return { x = F.x + I * N.s + H * N.d, y = F.y - H * N.s + I * N.d, z = F.z + N.up, h = G, s = N.s, hit = true }
end
function o.bang_alpha(E)
if o.BANG.ent then o.gar_call(_ZS[40], _ZS[41], o.BANG.ent, E, false) end
end
function o.bang_ghost(E, F)
local G = o.BANG
	G.tries = (G.tries or 0) + 1
	if G.plate == nil then G.plate = o.bang_plate(E, F) or false end
	local H = G.plate or o.bang_spot(E, F)
	G.at = H
	o.bang_look()
	local I = ""
	c.want(G.key)
	for J = 1, 90 do
		if c.loaded(G.key) then break end
		vise.wait(0)
	end
	G.loaded = c.loaded(G.key)
	if G.loaded then
		G.ent = o.bang_find(E, H)
		if not G.ent then
			G.old = G.old or o.seen_near(E, H.x, H.y, H.z, 2.0)
			c.make(G.key, H.x, H.y, H.z)
			for J = 1, 30 do
				vise.wait(0)
				G.ent = o.bang_find(E, H)
				if G.ent then break end
			end
		end
	end
	if G.ent then
		o.bang_safe(G.ent)
		I = o.bang_pose(G.ent, H)
		o.bang_safe(G.ent)
		o.bang_alpha(110)
	end
	k.n = 0
	u(string.format(_ZS[42], H.hit and "found" or _ZS[43], H.x, H.y, H.z, H.h,
		G.ent and "there" or G.loaded and _ZS[44] or _ZS[45], I))
	if not G.loaded and not G.told then
		G.told = true
		o.say_dev(not G.look.own and _ZS[46] or _ZS[47])
	end
end
function o.bang_place(E, F)
local G, H = o.BANG, j
G.busy = true
	A("card")

	local I = G.at and G.at.s or 0.0
	local J = F.h or 0.0
	local K = { x = F.x + math.cos(J) * I, y = F.y + math.sin(J) * I, z = F.z, h = J }
	o.place(E, K, nil, function()
		G.at = G.at or G.plate or o.bang_spot(E, F)

		pcall(s, E, _ZS[48], "base", 0.4, function() o.bang_alpha(255) end, false)
		H.breach = math.max(0, (H.breach or 0) - 1)
		y()
		G.t, G.busy, G.safe_t = G.secs, nil, 0.0
		o.bang_safe(G.ent)
		k.n = 0
		u(_ZS[49] .. (G.ent and "there" or _ZS[50]))
		d.show(_ZS[51])
		o.place_end()
	end, function() G.busy = nil end)
end
function o.bang_blow(E)
local F, G = o.BANG, o.cards
	local H = F.at
	F.t, F.blown, F.opening, F.dir, F.tries = nil, true, 600, 1.0, 0
	o.bang_remove(E)
	g.EYE.boom = true
	local I, J = pcall(vise.native.call, _ZS[52], _ZS[53], H.x + math.sin(H.h) * 0.1, H.y - math.cos(H.h) * 0.1, H.z, 58, 1.0, true, false, 1.0)
	k.n = 0
	u(_ZS[54] .. (I and _ZS[55] or _ZS[56] .. tostring(J)))
	if G.alarm_cut then
		d.show(_ZS[57])
	else
		v(m.SET_WANTED, E, i.wanted_on_alarm)
		F.loud, F.loud_t, F.loud_n = 12.0, 1.0, 0
		d.show(_ZS[58])
	end
end
function o.bang_shut(E)
local F = o.BANG
	o.bang_remove(E)
	F.t, F.blown, F.opening, F.tries, F.loud = nil, nil, nil, 0, nil
	v(m.DOOR_SET_RATIO, F.id, 0.0, false, 2)
	F.shutting = 180
	o.song_stop()
end
function o.bang_loud(E, F)
local G = o.BANG
	G.loud -= F
	G.loud_t -= F
	if G.loud_t > 0 then return end
	G.loud_t = 1.0
	local H, I = tonumber(v(m.GET_MAX_WANTED)), tonumber(v(m.GET_WANTED, E)) or 0
	k.n = 0
	u(string.format(_ZS[59], I, tostring(H), tostring(v(m.WANTED_SCORE, E)), G.loud_n))
	if H == 0 then
		G.loud = nil
		o.say_dev(_ZS[60])
	elseif I < i.wanted_on_alarm then
		G.loud_n += 1
		v(m.SET_WANTED, E, i.wanted_on_alarm)
	end
	if G.loud and G.loud <= 0 then G.loud = nil end
end
function o.bang_tick(E, F, G, H, I)
local J = o.BANG
	if J.loud then o.bang_loud(E, I) end
	if J.t then
		J.t -= I
		local K = J.at
		J.safe_t = (J.safe_t or 0.0) - I
		if J.safe_t <= 0 then
			J.safe_t = 0.5
			o.bang_safe(J.ent)
		end
		if math.sin(J.t * (J.t < 3 and 22 or 9)) > 0 then
			o.gar_call(_ZS[61], _ZS[62], K.x + math.sin(K.h) * 0.25, K.y - math.cos(K.h) * 0.25, K.z, 255, 30, 20, 1.2, 5.0)
		end
		if J.t <= 0 then o.bang_blow(E) end
		return
	end
	if J.opening then
		J.opening -= 1
		if J.opening % 30 == 29 then
			v(m.DOOR_LOCK_STATE, J.id, 0)
			v(m.DOOR_FLAGS, J.id, true, 0x380001, 0, 0)
			v(m.DOOR_SET_RATIO, J.id, J.dir, false, 2)
		end
		if J.opening == 420 and o.bang_ratio() < 0.04 then J.dir = -1.0 u(_ZS[63]) end
		if J.opening <= 0 then
			J.opening = nil
			k.n = 0
			u(string.format(_ZS[64], o.bang_ratio(), tostring(v(m.DOOR_IS_LOCKED, J.id))))
		end
		return
	end
	if J.shutting then
		J.shutting -= 1
		if J.shutting % 30 == 0 then v(m.DOOR_SET_RATIO, J.id, 0.0, false, 2) end
		if J.shutting <= 0 then
			J.shutting = nil
			v(m.DOOR_LOCK_STATE, J.id, 1)
			v(m.DOOR_FLAGS, J.id, true, 1, 1, 0)
			k.n = 0
			u(string.format(_ZS[65], o.bang_ratio(), tostring(v(m.DOOR_IS_LOCKED, J.id))))
		end
		return
	end
	if J.blown then
		J.chk -= 1
		if J.chk <= 0 then
			J.chk = 20
			local K = o.cards.charge
			if K and t(F, G, H, K.x, K.y, K.z) < 60.0 then
				if o.bang_ratio() < 0.9 then
					v(m.DOOR_LOCK_STATE, J.id, 0)
					v(m.DOOR_FLAGS, J.id, true, 0x380001, 0, 0)
				end
				v(m.DOOR_SET_RATIO, J.id, J.dir, false, 2)
			end
		end
		return
	end
	q.bang = q.bang or { id = nil, vi = 0, text = "", want = false, failed = 0.0 }
	q.bang.want = false
	local K = o.cards.charge
	if not K or J.busy then return end
	if o.REST.closed then if J.ent then o.bang_remove(E) end return end
	local L = t(F, G, H, K.x, K.y, K.z)
	if L > 14.0 then J.tries = 0 end
	J.chk -= 1
	if J.chk <= 0 then J.chk = 30 J.closed = L < 20.0 and o.bang_ratio() < 0.04 end
	local M = ((j ).breach or 0) > 0
	if J.ent and (not M or not J.closed or L > 14.0) then o.bang_remove(E) end
	if M and J.closed and L < 9.0 then
		if not J.ent and (J.tries or 0) < 3 then
			J.busy = true
			local N, O = pcall(o.bang_ghost, E, K)
			J.busy = nil
			if not N then u(_ZS[66] .. tostring(O)) end
			return
		end
		local N = J.at
		if N then
			o.gar_call(_ZS[61], _ZS[62], N.x + math.sin(N.h) * 0.3, N.y - math.cos(N.h) * 0.3, N.z, 90, 190, 255, 0.6, 2.5)
		end
	end
	if l.on or o.CODE.on or o.WIRE.on or o.MIR.on or not J.closed then return end
	if math.abs(H - K.z) > 1.5 or math.sqrt((F - K.x) ^ 2 + (G - K.y) ^ 2) > 1.5 then return end
	local N, O = -math.sin(K.h or 0), math.cos(K.h or 0)
	local P = M and _ZS[67] or _ZS[68]
	local Q = J.at and J.at.s and { x = J.at.x - N * 0.08, y = J.at.y - O * 0.08, z = J.at.z - 0.25, h = 0.0 } or { x = K.x + N * 0.55, y = K.y + O * 0.55, z = K.z, h = 0.0 }
	Q.grey = e.faded(P)
	if z("bang", 1, Q, 0.0, 0.25,
		e.get(P), 1 / 60) and M then
		A("bang")
		o.bang_place(E, K)
	end
end
function o.bang_draw(E)
local F = o.BANG.t
	if not F then return end
	local G = E.width() / 2
	E.rect(G - 110, 120, 220, 92, { 10, 12, 20, 0.8 })
	E.rect(G - 110, 120, math.floor(220 * math.clamp(F / o.BANG.secs, 0, 1)), 4, { 226, 58, 52, 1 })
	E.text(p.t(_ZS[69]), G, 138, { size = 13 / 0.7, face = _ZS[70], capline = true, color = { 240, 244, 248, 1 }, align = _ZS[71] })
	local H = { size = 34 / 0.7, digit = 23, mark = 11, face = _ZS[70], color = { 226, 58, 52 }, a = 1.0, capline = true }
	f.clock(E, F, G - f.clock_width(H) / 2, 164, H)
end
end
