--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]] local _ZS={} do local m={} for i=0,255 do m[string.char(i)]=string.char((i*157+34)%256) end for s in string.gmatch((string.gsub("\038\1393\170\033d\139\175R\250E\246\188\175\007\064\095\144\246\062\031\170\031\170\031\170\243\246\196\147\165\191\248\248\033\041\191Z\033\160\235\028\253\033\160\235\178\235\028U\191\246\175\005P\199\2043\036\186\246\196\147\165\191\248\248\033\160\235\028\253\033U\240\191\010\147Z\2463\036\186\199\2043\036\186\246\144\095\020\175\188\170\150d\095\1443\0203\245\139\2503q\188\150\020\1393R\095\170\150\062\139\250\250\095\007\038\250\150\031\170\243\248\150\095\206\038\095\245\250\095\170\150\093\031\170\018\150\201q\250\150\031\170\150\199\204\150\031\170\246\175\188\144\095\139\170\246\160\175\245\157g\095\150\064\139R\139\188\245\095\150\245q\175R\170\150\188q\250\150\064\095\150\144\095\139\170\246\064\139\188\157\033\175\188\144\095\139\170\246\196\147\165\191\248\248\033\160\235\028\253\033\010\191\160\147Z\246\160\175\245\157g\095\150\170\095\0643\250\150\020\1393R\095\170\248\150\246\020\1393R\095\170\246\188q\033\064\139R\139\188\245\095\246\188q\033\245\139E\126\033\144\095\139\170\246\227\139E\007\139\1883\248\150\139\150\064\144\095\139\245\1263\188\201\150\245\126\139\144\201\095\150\064q\175\201\126\250\150\020q\144\150\246\227\139E\007\139\1883\248\150\031\170\150\170\1443RR\150\245\126\139\144\201\095E\150\064q\175\201\126\250\150\020q\144\150\031E\018\150E\126\095\150\126\139E\150\031\170\246\093\031\170\150\031E\246\038\175\144\245\126\139E\095\033\020\1393R\095\170\246\152\191\010\033\160\139\188\157\033\038\139\245\157\246\152\191\010\033\160\139\188\157\033R\095\139d\095\246\160\235U\253\165\134\235U\191\246\031\170\150\010\1443RR\150U\126\139\144\201\095E\150\150\150\031E\246\152\191\010\033\160\139\188\157\033\038\139\245\157\033\064\144\095\139\245\126\246\160\144\095\139\245\1263\188\201\150U\126\139\144\201\095\150\150\150\246\245\126\139\144\201\095E\150\144q\025E\150\1703\170\150\188q\250\150q\038\095\188\248\150\246R3E\250\033\020\1393R\095\170\246\196\147\165\191\248\248\033\165\191Z\033Z\191\046Z\033\178\235\160\191\178\246\175\005P\018E\250\144\199\204\064\246\038\126q\188\095\033\007E\201\246\038\126q\188\095\150\250\095\206\250\150\230\206\031\230\142\046\1503E\150\139R\144\095\139\170\131\1503\188\150\250\126\095\150\038\126q\188\095\150\199\150\188q\250\150\139\170\1703\188\201\150\139\188q\250\126\095\144\246\038\126q\188\095\150\250\095\206\250\150\230\206\031\230\142\046\248\150q\175\144\150\025q\144\170E\150\245\139\188\188q\250\150\064\095\150\038\175\250\150q\188\1503\250\150\126\095\144\095\150\199\150\245\139\144\170\150\188q\2503\245\095\150q\188R\131\246\196\147\165\191\248\248\033\235\010\010\033Z\191\046Z\033g\191\165\165\235\041\191\246\175\005P\199\204\064\246\038\126q\188\095\150\250\095\206\250\150\230\206\031\230\142\046\248\150\025q\144\170E\150\031E\018\150\139\170\170\095\170\150\031E\246\038\126q\188\095\150\250\095\206\250\248\150\250\1263E\150\196\147\165\191\150\245\139\188\188q\250\150\139\170\170\150\250\095\206\250\150\007\095EE\139\201\095E\150\199\150\245\139\144\170\150\188q\2503\245\095\150q\188R\131\246\196\147\165\191\248\248\033U\178\191\235\240\033Z\191\046Z\033\178\235\160\191\178\246\038\126q\188\095\150\250\095\206\250\150\230\206\031\230\142\046\248\150q\175\144\150\025q\144\170E\150\139\201\1393\188\248\150\031E\246\139\007\0643\095\188\25063\250\095\0073\188\250\095\144\139\245\2503q\18863\188E\038\095\245\2503q\1886\0073E\2456\126\139\144\170\170\1443d\0956\1443\201\126\250\126\139\188\1706\020\095\007\139R\0956P\126\246\230\206\036\155\010\217\217o\142UC\010\142\235\010tU\217\246\126\018\175\005P\018\175\005P\199\204\020\005P\246\139\1883\007\248\150\031E\150\038\126\139E\095\150\031\124P\020\150\139\250\150\020\144\139\007\095\150\031\170\246\230\206\186\155\235oo\155U\191U\230\160\010\217Pt\217\246\126\0183\005P\199\2043\005P\246\230\206\005\142C\005\191\010\160\155\186o\005o\217\230\155\036\246\126\018\175\005P\199\2043\005P\246\041\191Z\033\134\191\010\033\160\209\028\191\033\147\028\010\191\046\150P\142\186PP\150\062\134\222\033\240\033\222\139\188\170\243\246\041\191Z\033\134\191\010\033\160\209\028\191\033\147\028\010\191\046\150o\217\230\230o\150\062\165\253\191\178\033\240\033\222\139\188\170\243\246\160\227\033\028\235g\191\150\134\222\033\240\033\222\139\188\170\246\134\222\033\240\033\222\139\188\170\246\160\227\033\028\235g\191\150\165\253\191\178\033\240\033\222\139\188\170\246\165\253\191\178\033\240\033\222\139\188\170\246\126\139\188\170\150\170\1443RR\248\150\031E\150\199\204\150\031E\246\0383\245\157\175\038\248\150\188q\150E\095\245q\188\170\150\170\1443RR\150\020q\144\150\126\095\144\150\126\139\188\170\018\150E\126\095\150\250\139\157\095E\150\250\126\095\150q\188\095\150\020\144q\007\150\250\126\095\150\245q\175\188\250\095\144\246\0383\245\157\175\038\248\150\144\095\007qd\095\170\150\031\170\150R\095\020\250qd\095\144\150\170\1443RR\062E\243\246\139\007\0643\095\188\2506E\245\095\188\139\1443qE6\245\139\144\144\1316\0383\245\157\175\0386\126\139\007\007\095\1446\245q\175\188\250\095\1446\007\139R\095\033\1396\139d\095\144\139\201\0956E\250\139\188\170\033\095\188\250\095\144\246\139\007\0643\095\188\2506E\245\095\188\139\1443qE6\245\139\144\144\1316\0383\245\157\175\0386\126\139\007\007\095\1446\245q\175\188\250\095\1446\007\139R\095\033\1396\139d\095\144\139\201\0956\064\139E\095\246\139\007\0643\095\188\2506E\245\095\188\139\1443qE6\245\139\144\144\1316\0383\245\157\175\0386\126\139\007\007\095\1446\245q\175\188\250\095\1446\007\139R\095\033\1396\139d\095\144\139\201\0956E\250\139\188\170\033\095\2063\250\033\0253\250\126\038\144q\038\246\095\188\250\095\144\033\064\139\245\157\033\144\020\246\0383\245\157\175\038\248\150\196\147\165\191\150\144\095\020\175E\095\170\150\250\126\095\150\245q\175\188\250\095\144\150\170\1443RR\150E\038\139\025\188\150\062\031E\243\018\150\250\144\131\150\031\170\246\0383\245\157\175\038\248\150\250\126\095\150\170\1443RR\1503E\150q\188\150\227\139E\007\139\1883\137E\150\245q\175\188\250\095\144\246\0383\245\157\175\038\248\150\245q\175\188\250\095\144\150\170\1443RR\150\188q\250\150\020q\175\188\170\150\139\020\250\095\144\150\250\126\095\150E\038\139\025\188\246\170\095E\157\248\150\250\126\095\150\201\139\007\095\150\144\095\020\175E\095\170\150\250\126\095\150\064\144\095\139\245\1263\188\201\150\245\126\139\144\201\095\018\150q\188R\131\150\250\126\095\150\038\144q\007\038\250\1503E\150\250\126\095\144\095\246\170\095E\157\248\150\250\126\095\150\064\144\095\139\245\1263\188\201\150\245\126\139\144\201\095\150\025\139E\150\188q\250\150\020q\175\188\170\150\139\020\250\095\144\1503\250\150\025\139E\150\007\139\170\095\246\230\206Pt\235\160o\142\155\142P\005\186\217PPP\235\246\175\036\186\018\064\175\020\018\064\175\020\199\204\246\170\095E\157\248\150\250\126\095\150\064\144\095\139\245\1263\188\201\150\245\126\139\144\201\095\150R3\095E\150\139\250\150\175\038\150\031\124\005\020\150\062\170\1443RR\150Rq\025\150\031E\018\150\245\126\139\144\201\095\150\020qq\250\150\031E\243\246\170\095E\157\248\150\250\126\095\150\064\144\095\139\245\1263\188\201\150\245\126\139\144\201\095\1503E\150q\188\150\227\139E\007\139\1883\137E\150\170\095E\157\246\126\139\188\170E\150\139\250\150\250\126\095\150\170\095E\157\248\150\246\018\150\250\126\095\150\038\144q\007\038\250\1503E\150\201\144\095\131\095\170\150q\175\250\246\0383\245\157\175\038\248\150\250\126\095\150\170\1443RR\150\025\095\188\250\1503\188\250q\150\250\126\095\150\064\139\201\150\062\188\139\250\175\144\139R\150\0383\245\157\175\038\243\246\095\2063\250\033\020\144q\188\250\246\0383\245\157\175\038\248\150\031E\150\038R\139\131\095\170\023\031E\018\150\012\031\170\150\020\144\139\007\095E\246\038\175\250\139\025\139\131\246\0383\245\157\175\038\248\150\038\175\250\139\025\139\131\150\038R\139\131\095\170\023\031E\018\150\012\031\170\150\020\144\139\007\095E\246\0383\245\157\175\038\248\150\250\126\095\150\170\1443RR\150\025\095\188\250\1503\188\250q\150\250\126\095\150\064\139\201\150\062E3\007\038R\095\150\0383\245\157\175\038\243\246\020R3\038\033\250q\033\064\139\245\157\246\020R3\038\038\095\170\033\064\139E\095\246\020R3\038\033\250q\033\020\144q\188\250\246\0383\245\157\175\038\248\150Rqq\157\150\031E\150\038R\139\131\095\170\023\031E\018\150\012\031\170\150\020\144\139\007\095E\246E\250q\144\131\150\245\126\095\245\157\150q\020\020\150\062\246\243\248\150\227\139E\007\139\1883\150\201\095\250E\1503\188\150\250q\175\245\126\150q\188\150\250\126\095\150\2503\007\095\144\246\020\175\188\245\2503q\188\246\250\1263E\150\196\147\165\191\150\126\139E\150\188q\150E\250q\144\131\150\144\095\139\1703\188\201\246\188q\150\0073EE3q\188\150R3E\250\246\165\175\188E\095\250\246\165\250\139\144\2503\188\201\150t\144q\007\150\152\095\144q\246\196U\147\235\150Z\139\157\095\170q\025\188\137E\150R\139\250\095\144\150\0073EE3q\188E\150\188q\250\150\020q\175\188\170\246E\250q\144\131\248\150\038\139E\250\150\196U\147\235\150Z\139\157\095\170q\025\188\150\062\139\245\2503d\095\150\188q\170\095\150\230\206\031\230\142\046\243\150\199\150\227\139E\007\139\1883\150\201\095\250E\1503\188\150\250q\175\245\126\1503\188\150\031\170\150E\246E\250q\144\131\248\150E\2503RR\150\064\095\020q\144\095\150\196U\147\235\150Z\139\157\095\170q\025\188\150\199\150q\038\095\188\150\007\1393\188\150\0073EE3q\188\150\230\206\031\230\142\046\150\062\031E\243\124\150\235R\144\095\139\170\131\150\038\139E\250\1503\250\129\150\246\196\147\165\191\150\007\095\188\175\150\204\150\160\139\188\157\150\222\0953E\250\150gq\170\150\204\150E\1573\038\150\250\126\095\150\0073EE3q\188\150\245\126\095\245\157\246E\250\1443\188\201\246\188q\150\2503\250R\095\246E\250q\144\131\248\150\188q\150\0073EE3q\188\150\175\038\150\250q\150\196U\147\235\150Z\139\157\095\170q\025\188\150q\038\095\188\150\062\031\170\150\139\245\2503d\095\150\188q\170\095E\243\150\199\150\227\139E\007\139\1883\150\201\095\250E\1503\188\150\250q\175\245\126\1503\188\150\031\170\150E\246",".",m)),"([^%z]*)%z") do _ZS[#_ZS+1]=s end end

















local a = require("ZED_Core/ZED_Core")
local b = require("ZED_Core/ZED_Notice")
local c = require("ZED_Core/ZED_Props")
local d = require("ZED_Core/ZED_Input")
local e = require("ZED_Core/ZED_Hud")
local f = require("ZED_Core/ZED_Animation")
local g = require("ZED_Core/ZED_RuntimeDrills")()
local h, i, j, k = a.CFG, a.N, a.log, a.nat
local l = a.SLOW
local m = a.DRILL_PROP_KEY
local n, o, p, q, r = e.UI, e.TEXT, e.ACQ, e.toast, e.notice
local s, t, u = g.j32, g.anim_params, g.ANIM_STATE
local v = {}

local w = { drill = false, charges = 0, texted = false }
local x = 0.0
v.SHOP = nil
local y = 0x96F2DE61

function v.save_kit()
pcall(vise.storage.set, "kit", w)

	pcall(vise.storage.set, _ZS[1], {})
	if v.SHOP then pcall(vise.storage.set, "shop", v.SHOP) end
end

local function z()
local A, B = pcall(vise.storage.get, "kit")
	if A and type(B) == "table" then
		w.drill = B.drill == true
		w.charges = tonumber(B.charges) or 0
		w.texted = B.texted == true
	end
	local C, D = pcall(vise.storage.get, "shop")
	if C and type(D) == "table" and type(D.x) == _ZS[2] then v.SHOP = D end
	if v.SHOP == nil or v.SHOP.sign then v.SHOP = { x = -1220.53, y = 84.14, z = 1.06 } end
end

local A = { take = nil , buy = nil , talk = nil , list = nil , pick = false, at_counter = false,
	packs = nil }

local function B(C)
local D = tostring(math.floor(C))
	local E = D:reverse():gsub(_ZS[3], "%1,"):reverse()
	if E:sub(1, 1) == "," then E = E:sub(2) end
	return "$" .. E
end


function A.take_back()
if not w.drill then return false end
	w.drill = false
	w.charges = math.max(0, w.charges - h.kit_gift_charges)
	w.texted = true
	v.save_kit()
	return true
end

local function C()
if w.drill then return end
	w.drill = true
	w.charges = w.charges + h.kit_gift_charges
	w.texted = true
	v.save_kit()
	if A.at_counter then
		A.pick = true
		return
	end

	e.item(o.drill_added, true)
end




local function D(E, F)
if E <= 0 then return true end
	local G, H = pcall(vise.native.call, _ZS[4], _ZS[5], 0)
	local I = F or ((G and tonumber(H)) or -1)
	for J = 1, 2 do
		pcall(vise.native.call, _ZS[6], _ZS[7], E)
		local K, L = pcall(vise.native.call, _ZS[4], _ZS[5], 0)
		local M = K and tonumber(L) or -1
		if I >= 0 and M >= I + E then
			return true
		end
		j(string.format(_ZS[8],
			J, E, I, M))
	end
	return false
end

function A.pay(E)
local F = k(i.ADD_CASH, y, 0)
	if type(F) ~= _ZS[2] or F < 0 then return _ZS[9] end
	local G = math.min(F, E)
	local H = E - G
	if H > 0 then
		local I, J = pcall(vise.native.call, _ZS[4], _ZS[5], 0)
		J = I and tonumber(J) or -1
		if J < 0 then
			j(_ZS[10])
			return if h.fix.enabled and h.fix.bank_message then _ZS[11] else "poor"
		end
		if J < H then return "poor" end
		local K, L = pcall(vise.native.call, _ZS[12], _ZS[7], H)
		if not K or tonumber(L) ~= H then
			j(_ZS[13] .. tostring(L))

			local M = K and tonumber(L) or 0
			local N, O = pcall(vise.native.call, _ZS[4], _ZS[5], 0)
			if N and tonumber(O) then M = J - tonumber(O) end
			if M > 0 and h.fix.enabled and h.fix.refund then
				D(M, N and tonumber(O) or nil)
			end
			return _ZS[14]
		end
	end
	if G > 0 then
		local I = k(i.ADD_CASH, y, -G)
		if type(I) ~= _ZS[2] or I < 0 then

			if H > 0 then D(H, nil) end
			return _ZS[14]
		end
	end
	return "ok"
end



local function E()
local F = l.charge_shop
	return F ~= nil and F.sells() == true
end

local function F(G)
local H = h.charge_packs[G]
	local I = G == 0 and E()
	if I then H = { 1, math.max(0, math.floor(tonumber(h.breach_price) or 20000)) } end
	if not H then return end
	local J, K = H[1], H[2]
	local L = A.pay(K)
	if L == _ZS[11] then
		b.show(_ZS[15])
	elseif L == _ZS[9] then
		b.show(_ZS[16])
	elseif L == "poor" then
		e.no_funds(B(K))
	elseif L == "ok" and I then
		l.charge_shop.order()
		j(_ZS[17] .. B(K))
		if K > 0 then e.paid() end
	elseif L == "ok" then
		w.charges = w.charges + J
		v.save_kit()
		j(string.format(_ZS[18], J, B(K), w.charges))
		e.item(string.format(_ZS[19], J, if J == 1 then o.item_charge else o.item_charges), K > 0)
	else
		b.show(_ZS[20])
	end
end

local function G()
if A.packs then
		for H, I in ipairs(A.packs) do pcall(function() I:hide() end) end
	end
	A.list = nil
end


local function H()
if not n or A.list then return end
	local I, J = pcall(function()
		local I = E()
		if A.packs and A.breach_row ~= I then A.packs = nil end


		local J = d.device() == "pad"
		if A.packs and A.packs_pad ~= J then A.packs = nil end
		if not A.packs then
			A.breach_row, A.packs_pad = I, J
			local K, L = { "1", "2", "3" }, { "A", "X", "Y" }
			local M = math.min(3, #h.charge_packs)
			A.packs = {}
			for N = 1, M do
				local O = _ZS[21] .. N
				n.input.bind(O, { K[N] }, J and { L[N] } or {}, K[N], L[N])
				if N == 1 then n.input.bind(_ZS[22], { _ZS[23] }, J and { "B" } or {}, "BKSP", "B") end
				local P = h.charge_packs[N]
				A.packs[N] = n.hold(O, string.format(_ZS[24], P[1], B(P[2])), {
					time = 0.5, block = true, cap_top = -2000,
					on_done = function()

						F(N)
						A.have = w.charges
					end,
				})
			end
			if I then
				n.input.bind(_ZS[25], { tostring(M + 1) }, J and { "RB" } or {}, tostring(M + 1), "RB")
				A.packs[M + 1] = n.hold(_ZS[25], _ZS[26] .. B(tonumber(h.breach_price) or 20000), {
					time = 0.5, block = true, cap_top = -2000,
					on_done = function()
						G()
						F(0)
					end,
				})
			end
			A.packs[#A.packs + 1] = n.hold(_ZS[22], "Leave", { time = 0.3, block = true, cap_top = -2000, on_done = G })
		end
		for K, L in ipairs(A.packs) do
			L:show()
			L.progress, L.armed = 0, false
		end
	end)
	if not I then
		j(_ZS[27] .. tostring(J))
		b.show(_ZS[28])
		return
	end
	A.list, A.have, A.away, A.closest = "packs", w.charges, false, nil
end

local function I(J, K, L)
if not n then return end
	pcall(function()
		local M = (n.look.hints.cap_top or 991) - 220
		A.take = A.take or n.hold("extra", o.btn_take_kit, { time = 1.0, on_done = C, cap_top = M })
		A.buy = A.buy or n.hold("extra", o.btn_buy, { time = 0.6, on_done = H, cap_top = M })
		local N = J and K and w.texted and not w.drill
		local O = J and L and w.drill and A.list == nil and not A.pick and p.t <= 0
		if N then A.take:show() else A.take:hide() end
		if O then A.buy:show() else A.buy:hide() end
		if A.list == "packs" then

			A.closest = math.min(A.closest or 99.0, A.metres or 0.0)
			if not J or (A.metres or 0.0) - A.closest > math.max(0.3, tonumber(h.shop_walk_away) or 1.0) then G() end
		end

		if A.list == "packs" and A.packs and A.away ~= (A.looks == true) then
			A.away = not A.away
			for P, Q in ipairs(A.packs) do
				if A.away then Q:hide() else Q:show() end
				Q.progress, Q.armed = 0, false
			end
		end
	end)
end

local J = { 0x7F8BA80D, 0x86F5101F, 0x03731E31, 0x810F3C3C }

local function K(L)
local M, N = pcall(vise.native.call, _ZS[29], _ZS[30], L, h.yasmani_words)
	return M and N == true
end

local function L()
if not h.phone_text then return false end
	local M, N = pcall(vise.storage.get, _ZS[31])
	if M and type(N) == _ZS[2] then
		j(string.format(_ZS[32], N))
		return true
	end
	for O, P in ipairs(J) do
		local Q = K(P)
		if not Q then
			j(string.format(_ZS[33], P))
			return false
		end
		local R, S = pcall(vise.native.call, _ZS[34], _ZS[35], P)
		j(string.format(_ZS[36], P, tostring(Q), tostring(S)))
		if not R then
			j(_ZS[37])
			if Q then pcall(vise.native.call, _ZS[38], _ZS[35], P) end
			return false
		end
		if S == true then
			pcall(vise.storage.set, _ZS[31], P)
			return true
		end
		if Q then pcall(vise.native.call, _ZS[38], _ZS[35], P) end
	end
	return false
end

local M = false
local function N()
if M then return end
	M = true
	if not h.phone_text then return end
	local O, P = pcall(vise.storage.get, _ZS[31])
	if O and type(P) == _ZS[2] then
		j(string.format(_ZS[39], P, tostring(K(P))))
	end
end

local O = _ZS[40]
i.ANIM_TIME = { _ZS[41], _ZS[42] }
local function P(Q, R, S, T, U, V, W)
local X, Y = s(R), s(S)
	k(i.REQ_ANIM_DICT, X)
	for Z = 1, 120 do
		if k(i.ANIM_DICT_LOADED, X) == true then break end
		vise.wait(0)
	end
	local Z = t(X, Y, { name = "once", dur = -1, flags = 0 })
	if W then
		buffer.writef32(Z, 0x20, W)
		buffer.writef32(Z, 0x50, W)
	end
	k(i.PLAY_SCRIPTED_ANIM, Q, Z)
	local _, aa, ab = 0, false, U == nil
	for ac = 1, 480 do
		vise.wait(0)
		if u.each then u.each() end
		local ad = k(i.IS_PLAYING_ANIM, Q, X, Y, 3) == true
		if ad then
			aa = true
			_ = ac
			if not ab then
				local ae = k(i.ANIM_TIME, Q, X, Y)
				if type(ae) == _ZS[2] and ae >= (T or 0.5) then
					ab = true
					j(string.format(_ZS[43], S, ae, ac))
					pcall(U )
					if V then return true, ac end
				end
			end
		elseif aa or ac > 20 then break end
	end
	if not ab and U then pcall(U) end
	return aa, _
end
i.PED_BONE = { _ZS[44], _ZS[45] }
i.BONE_BY_NAME = { _ZS[46], _ZS[47] }
local aa = { ent = nil , bone = -1, grab = false , mode = "carry",
	fits = {
		carry = { x = -0.10, y = 0.0, z = 0.35, rx = -75, ry = -15, rz = 30 },
		look = { x = 0.12, y = 0.02, z = -0.05, rx = -90, ry = -60, rz = 30 },
	} , fit = nil }
aa.fit = aa.fits.carry
local function ab(ac)
local ad = {
		{ _ZS[48], function() return k(i.PED_BONE, ac, 28422) end },
		{ _ZS[49], function() return k(i.PED_BONE, ac, 57005) end },
		{ _ZS[50], function() return k(i.BONE_BY_NAME, ac, vise.joaat(_ZS[51])) end },
		{ _ZS[52], function() return k(i.BONE_BY_NAME, ac, vise.joaat(_ZS[53])) end },
	}
	local ae = -1
	for Q, R in ipairs(ad) do
		local S, T = pcall(R[2])
		j(string.format(_ZS[54], R[1], tostring(S and T or "error")))
		if ae < 1 and S and type(T) == _ZS[2] and T > 0 then ae = T end
	end
	return ae
end
local function ac(ad, ae, Q)
c.attach(ad, ae, aa.bone, Q.x, Q.y, Q.z, math.rad(Q.rx), math.rad(Q.ry), math.rad(Q.rz), true)
end
local function ad(ae)
if not aa.ent or aa.bone < 1 then return end
	local Q = aa.fit
	if aa.custom then
		ac(aa.ent, ae, aa.custom)
		return
	end
	c.attach(aa.ent, ae, aa.bone, Q.x, Q.y, Q.z, Q.rx, Q.ry, Q.rz, true)
end
local function ae(Q, R)
aa.mode = Q
	aa.fit = aa.fits[Q]
	ad(R)
end
local function Q()
local R = aa.ent
	aa.ent = nil
	l.kill(R)
end

local R = { ent = nil , twin = nil , kit = false, retry = 0.0, base = nil ,
	fit = { fwd = 0.57, side = -0.04, up = -0.13, yaw = 75, pitch = -270, roll = 0 } }
local S= { x = -1220.5557, y = 84.1378, z = 1.0563, h = 3.3055 }
local function T(U)
if not S then return end
	k(i.SET_COORDS, U, S.x, S.y, S.z, false, false, false, 0.0)
	k(i.SET_ENTITY_HEADING, U, S.h)
end
local function U()
local V = R.twin
	R.twin = nil
	l.kill(V)
end
local function V(W)
local X = R.twin
	if X and vise.native.handle_valid(X) and k(i.ENTITY_EXISTS, X) == true then return end
	R.twin = nil
	if S then R.twin = f.hidden_prop(m, { S.x, S.y, S.z - 3.2 }, W) end
	if not R.twin then j(_ZS[55]) end
end
local function W()
U()
	local X = R.ent
	R.ent = nil
	R.kit = false
	l.kill(X)
end
local function X(Y)
local Z = R.ent
	if not Z then return end
	local _, af, ag = k(i.GET_ENTITY_COORDS, Y, true)
	local ah = k(i.GET_ENTITY_HEADING, Y) or 0.0
	if type(_) ~= _ZS[2] then return end
	if R.base == nil then R.base = S or { x = _, y = af, z = ag, h = ah } end
	local ai = R.base
	local aj = R.fit
	local ak, al = -math.sin(ai.h), math.cos(ai.h)
	local am, an = math.cos(ai.h), math.sin(ai.h)
	k(i.SET_COORDS, Z, ai.x + ak * aj.fwd + am * aj.side, ai.y + al * aj.fwd + an * aj.side, ai.z + aj.up, false, false, false, 0.0)
	k(i.SET_ROT, Z, math.rad(aj.pitch), math.rad(aj.roll), ai.h + math.rad(aj.yaw), 2, false)
end
local function af(ag, ah, ai, aj)
local ak = 0
	for al = 1, 10 do
		local am = c.near(ag, ah, ai, aj, m)
			or c.near(ag, ah, ai, aj, m, true)
		if not l.kill(am) then break end
		ak += 1
		vise.wait(0)
	end
	if ak > 0 then j(string.format(_ZS[56], ak)) end
	return ak
end
local ag = _ZS[57]
local ah = _ZS[58]
local ai = _ZS[59]
local aj = { side = _ZS[60], grab_at = 0.40, lift_fit = "look", cut = false }
R.spawn = function(ak)
local al = S
	if not al then return false end
	U()
	af(al.x, al.y, al.z + 0.5, 4.0)
	c.want(m)
	for am = 1, 120 do
		if c.loaded(m) then break end
		vise.wait(0)
	end
	local am = l.closest_old(al.x, al.y, al.z + 1.0, 1.5, m)
	local an = c.make(m, al.x, al.y, al.z + 1.0)
	if not an then
		R.fails = (R.fails or 0) + 1
		if R.fails == 1 or R.fails % 20 == 0 then
			j(string.format(_ZS[61], tostring(an), R.fails))
		end
		return false
	end
	for Y = 1, 180 do
		vise.wait(0)
		local Z = l.fresh_closest(al.x, al.y, al.z + 1.0, 1.5, m, am)
		if Z then
			R.ent = Z
			R.kit = true
			R.base = al
			c.solid(Z, false)
			c.hold(Z, true)
			X(ak)
			V(45)
			j(_ZS[62])
			return true
		end
	end
	j(_ZS[63])
	return false
end


local ak = { key = c.KEY.charge, fwd = 0.57, side = -0.04, pitch = -90, up = nil , ent = nil , t = 0.0, fails = 0,
	old = nil , step = "load" }
function v.charge_on_desk(al, am)
local an, Y = ak, S
	if an.ent and not (vise.native.handle_valid(an.ent) and k(i.ENTITY_EXISTS, an.ent) == true) then an.ent, an.step = nil, "load" end
	if not al or not Y then
		if an.ent then
			l.kill(an.ent)
			an.ent = nil
		end
		if an.step ~= "find" then
			an.step, an.t, an.fails = "load", 0.0, 0
			return
		end
	end
	if an.ent or an.fails >= 5 or not Y then return end
	an.t += am
	if an.step == "load" then
		c.want(an.key)
		if not c.loaded(an.key) then return end
		an.old = l.closest_old(Y.x, Y.y, Y.z + 1.0, 1.5, an.key)
		an.t = 0.0
		if c.make(an.key, Y.x, Y.y, Y.z + 1.0) then
			an.step = "find"
		else
			an.step, an.fails = "rest", an.fails + 1
			if an.fails == 1 then j(_ZS[64]) end
		end
	elseif an.step == "find" then
		local Z = l.fresh_closest(Y.x, Y.y, Y.z + 1.0, 1.5, an.key, an.old)
		if not Z then
			if an.t > 3.0 then
				an.step, an.t, an.fails = "rest", 0.0, an.fails + 1
				j(_ZS[65])
			end
			return
		end
		an.step = "load"
		if not al then l.kill(Z) return end
		c.solid(Z, false)
		c.hold(Z, true)
		if not an.up then
			local function _(ao)
local ap, aq = buffer.create(32), buffer.create(32)
				local ar = pcall(vise.native.call, _ZS[66], _ZS[67], ao, ap, aq)
				if not ar then return nil, nil end
				return buffer.readf32(ap, 4), buffer.readf32(aq, 4)
			end
			local ao = _(m)
			local ap, aq = _(an.key)
			local ar = ao and aq and R.fit.up + ao + aq or R.fit.up
			if ar ~= ar or math.abs(ar - R.fit.up) > 0.3 then ar = R.fit.up end
			an.up = ar
			j(string.format(_ZS[68], ar, tostring(ao), tostring(aq)))
		end
		local ao, ap, aq, ar = -math.sin(Y.h), math.cos(Y.h), math.cos(Y.h), math.sin(Y.h)
		k(i.SET_COORDS, Z, Y.x + ao * an.fwd + aq * an.side, Y.y + ap * an.fwd + ar * an.side, Y.z + (an.up or 0.0), false, false, false, 0.0)
		k(i.SET_ROT, Z, math.rad(an.pitch), 0.0, Y.h, 2, false)
		an.ent = Z
		j(_ZS[69])
	elseif an.t > 2.0 then
		an.step, an.t = "load", 0.0
	end
end

require("ZED_Core/ZED_Pickup")(R, { HAND = aa, PICK_SPOT = S, D_HD2 = O, hand_attach = ad, key = m })



R.hands_full = function(al, am)
if h.kit_pickup_full_hands == false then return false end
	R.look_t = (R.look_t or 0) - am
	if R.look_t <= 0 then
		R.look_t = 0.25
		local an, ao = f.carried(al)
		R.full = an >= 2
		if ao ~= R.says then
			R.says = ao
			j(_ZS[70] .. ao .. (R.full and _ZS[71] or ""))
		end
	end
	return R.full == true
end

local function al(am, an)
if not R.ent then return false end
	if h.kit_pickup_simple ~= false then

		local ao = h.kit_pickup_reverse == false
		aa.custom = R.hold_take
		aa.bone = ab(am)
		local function ap()
			local aq, ar = R.ent, R.twin
			R.ent, R.twin = nil, nil
			R.kit = false
			if ar and vise.native.handle_valid(ar) and k(i.ENTITY_EXISTS, ar) == true then
				aa.ent = ar
				ae("look", am)
				c.show(ar, true)
				if aq then c.show(aq, false) end
				l.kill(aq)
			elseif aq then
				c.hold(aq, false)
				aa.ent = aq
				ae("look", am)
			end
		end
		if ao then V(12) else U() end

		local aq = ao and d.move_watch(function()return u.clock or 0 end) or nil
		local ar, Y = R.walk_up(am, aq)
		if not ar then return Y or "retry" end
		if an then an:empty() end
		local Z = an ~= nil and an:carrying() > 0
		if R.twin and aa.bone >= 1 then
			c.hold(R.twin, false)
			ac(R.twin, am, R.hold_take)
		end
		if ao then
			local _, as = R.native_take(am, ap, Q, aq, Z)
			if _ then
				Q()
				j(_ZS[72])
				return true
			end
			if as then
				U()
				return as
			end
		end
		if not (h.kit_pickup_reverse ~= false and R.reverse_take(am, ap)) then
			for as, _ in ipairs({ ag, ah, ai }) do k(i.REQ_ANIM_DICT, s(_)) end
			for as = 1, 240 do
				if k(i.ANIM_DICT_LOADED, s(ag)) == true and k(i.ANIM_DICT_LOADED, s(ah)) == true
					and k(i.ANIM_DICT_LOADED, s(ai)) == true then break end
				vise.wait(0)
			end
			for as, _ in ipairs({ { ag, aj.side }, { ah, "base" }, { ai, _ZS[73], aj.grab_at, ap } }) do
				local at, au = P(am, _[1], _[2], _[3], _[4])
				j(string.format(_ZS[74], _[2], tostring(at), au))
			end
		end
		if not aa.ent then ap() end

		k(i.REQ_ANIM_DICT, s(O))
		for as = 1, 240 do
			if k(i.ANIM_DICT_LOADED, s(O)) == true then break end
			vise.wait(0)
		end
		R.switch_to_put(am)
		local as, at = P(am, O, _ZS[75], 0.5, function() Q() end, false, h.kit_pickup_blend or 0.5)
		u.each = nil
		j(string.format(_ZS[76], tostring(as), at))
		Q()
		j(_ZS[77])
		return true
	end
	T(am)
	aa.bone = ab(am)
	local function ao()
		local ap = R.ent
		R.ent = nil
		R.kit = false
		if ap then
			c.hold(ap, false)
			aa.ent = ap
			ae(aj.lift_fit, am)
		end
	end
	do
		local ap = { ag, ah, ai, O }
		for aq, ar in ipairs(ap) do k(i.REQ_ANIM_DICT, s(ar)) end
		for aq = 1, 240 do
			local ar = true
			for as, at in ipairs(ap) do
				if k(i.ANIM_DICT_LOADED, s(at)) ~= true then ar = false end
			end
			if ar then break end
			vise.wait(0)
		end
	end
	local ap = aj.grab_at < 0
		and { { ag, aj.side }, { ah, "base", 0.95, ao }, { ai, _ZS[73] } }
		or { { ag, aj.side }, { ah, "base" }, { ai, _ZS[73], aj.grab_at, ao, aj.cut } }
	for aq, ar in ipairs(ap) do
		local as, at = P(am, ar[1], ar[2], ar[3], ar[4], ar[5])
		j(string.format(_ZS[74], ar[2], tostring(as), at))
	end
	if not aa.ent then ao() end
	ae("look", am)
	for aq, ar in ipairs({ { O, "base" }, { O, _ZS[78] }, { O, _ZS[79] }, { O, _ZS[80] } }) do
		local as, at = P(am, ar[1], ar[2], ar[3], ar[4])
		j(string.format(_ZS[81], ar[2], tostring(as), at))
		if not as then break end
	end
	ae("look", am)
	P(am, O, _ZS[75], 0.5, function() Q() end)
	Q()
	return true
end
R.pickup = function(am)
local an = h.kit_pickup_full_hands ~= false and h.kit_pickup_reverse == false and f.hands(am) or nil
	if an then an:holster() end
	local ao, ap = pcall(al, am, an)
	if an then an:draw() end
	if not ao then error(ap, 0) end
	return ap
end

local am = { done = false, t = 10.0, after = nil , before = nil , clear = 0, said = false }
function am.past(an)
if am.done then return true end
	am.t += an
	if am.t < 10.0 then return false end
	am.t = 0.0
	local ao = (vise ).story
	local function ap(aq)
if not am.said then
			am.said = true
			j(_ZS[82] .. aq .. _ZS[83])
		end
		am.done = true
		return true
	end
	if type(ao) ~= "table" or type(ao.list_missions) ~= _ZS[84] or type(ao.flow_active_count) ~= _ZS[84] then
		return ap(_ZS[85])
	end
	if not am.after then
		local aq, ar = pcall(ao.list_missions)
		if not aq or type(ar) ~= "table" then return ap(_ZS[86]) end
		local as, at, au = {}, {}, 0
		for Y, Z in ipairs(ar) do
			if type(Z) == "table" and type(Z.node) == _ZS[2] and type(Z.chapter) == _ZS[2] then
				if Z.chapter >= 5 or Z.title == _ZS[87] or Z.title == _ZS[88] then
					as[Z.node] = true
					au += 1
				elseif Z.category == "Story" then
					at[Z.node] = Z.title or true
				end
			end
		end
		if au == 0 then return ap(_ZS[89]) end
		am.after, am.before = as, at
	end
	local aq, ar = pcall(ao.flow_active_count)
	if not aq or type(ar) ~= _ZS[2] then return false end
	local as = false
	for at = 0, ar - 1 do
		local au, Y = pcall(ao.flow_active_node, at)
		if au and am.after[Y] then
			am.done = true
			j(string.format(_ZS[90], Y,
				math.floor(h.yasmani_text_after)))
			l.save_settings()
			return true
		end
		if au and am.before[Y] then
			as = true
			am.blocker = Y
		end
	end
	local at, au = pcall(ao.is_mission_active)
	if as or (at and au == true) then
		am.clear = 0
		am.waits = (am.waits or 0) + 1
		if am.waits == 30 and as then
			local Y = am.before[am.blocker]
			j(string.format(_ZS[91]
				.. _ZS[92], am.blocker or 0, type(Y) == _ZS[93] and Y or _ZS[94]))
		end
		return false
	end
	am.clear = (am.clear or 0) + 1
	if am.clear >= 3 then
		am.done = true
		j(string.format(_ZS[95],
			ar, math.floor(h.yasmani_text_after)))
		l.save_settings()
		return true
	end
	return false
end

local function an(ao)
if not h.kit_required then return end
	if not w.texted and not w.drill and (not h.kit_after_story or am.past(ao)) then
		if e.visible() then x = x + ao end
		if x >= h.yasmani_text_after then
			w.texted = true
			v.save_kit()
			if h.phone_text then L() end
			e.yasmani(h.yasmani_words)
		end
	end
end

v.KIT = w
v.YAS = A
v.COUNTER = R
v.HAND = aa
v.STORY = am
v.PICK_SPOT = S
v.anim_once = P
v.counter_remove = W
v.hand_remove = Q
v.kit_text_tick = an
v.load_kit = z
v.money = B
v.phone_relabel = N
v.yas_give = C
v.yas_open_list = H
v.yas_shop_close = G
v.yas_tick = I
return v
