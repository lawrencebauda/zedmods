--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]] local _ZS={} do local m={} for i=0,255 do m[string.char(i)]=string.char((i*147+166)%256) end for s in string.gmatch((string.gsub("\031\186\132\017\024\219\126\024U\125\212\165\132\126\010\179\179\132\003\179\212\172\126\010\179\179\132\031\156\222\126\156\222\179\024\165\222\179\064\222\186v\165\222\179\064\064\017o\165\132\031\222\179\132\222\219U9\132\010\031\222\031\1869\024\010\031\222\212\165\064\179\132\165\222\017\186\034\222U\024\226\179oG\165\010\222\064\179\132\222v\017\125\126\010\179\179\132\031\156\222\229\031\156\222v\165\222\017\031\222\186v\132\179U\219v\222\182\179N\165\024\222\1329\186\017\179\222\229X\196\064Q\034\222\017\186\222o\226\179\031\165\031\2229\024\010\222\017\031\222\226\179oG\165\010\2229\2199\017\024\126o9\132\010\031\156\222\229\031\222\024\165\165\010\031\222\229\031\034\222\226\179oG\165\010\156\222\229\031\126\229\031\034\229\031\034\229\031\034\229\031\034\229\031\034\229\031\034\229\031\126\031\165\186\186\017\024\219\031\222\132\165\226\1799\010\165\010\034\222\010\179\179\132\031\222ov9\024\219\165\010\156\222\126\010\179\179\132\031\003UN\0109\186\165\010\126\142\038\224t0\149\149\001\015\217\217\224\250tt\1490t\126U0\250\189\008\212\126o9\132\010\031\156\222\126\222\179N\165\024\165\010\222\212\193\222\126\017\186\031\222\179\139\024\222N\132\179\125N\186\222\020\126\010\179\179\132\031\156\222\229\031\222\229\031\222\182\017\031\003\179N\165\024\222m\222\186\132U\165\034\222\1329\186\017\179\222\229X\196\064\034\222\186\132\193\222\229\010Q\126o\179U\226\010\222\184SZ\222\212\165\222\179N\165\024\165\010\2229\186\222\186v\165\222\031\1869\132\186\126\031\1869\024\010\031\222\179N\165\024\126\142\038\203\2030E\149f\224t\041\041t\2030E\041\149\126o9\132\010\003\024\165\165\010\165\010\126\010\179\179\132\031\156\222\229\031\156\222\226\179oG\165\010\222N\132\179\125N\186\222\229\031\222\229X\196\064\034\222\229X\196\064\034\222\229X\196\064\126\179\024\222\186v\165\222\2199\125\165\027\031\222\031\139\017\186ov\2229\186\126\043\177Z\022S\245Z\222\186v\165\222\031\139\017\186ov\222\179\212\172\165o\186\2229\186\126\036EZ\245\036\184\126\222U\024\226\179oG\165\010\222\139\017\186v\222v\165\132\222o9\132\010\156\222\017\186\222\031\1869\193\031\222\031vU\186\034\222\186v\165\222\2199\125\165\027\031\222\179\139\024\222N\132\179\125N\186\222\017\031\222\179\024\222\017\186\031\222\031\139\017\186ov\126\222\212\226\179oG\165\010\156\222\020\126\020\222\179\024\222\017\186\031\222\031\139\017\186ov\126\142\038\170\170\001\217\2240Ef\170\217\196\196t\196\041\196\126U0\250\034\064\095\196\189\008\126\010\179\179\132\031\156\222\229\031\222\219\179\165\031\222UN\222\212\193\222\017\186\031\165\226\064\222\182\1329\186\017\179\222\229X\196\064\034\222\031v\165\222\017\031\222\229X\041\064\222\125\222\064\132\179\125\222\186v\165\222\031\139\017\186ovQ\156\222\031vU\186\2229\2199\017\024\034\222\017\186\222\031\1869\193\031\222U\024\226\179oG\165\010\126\222\179N\165\024\165\010\2229\186\222\186v\165\222\2199\125\165\027\031\222\179\139\024\222\031\139\017\186ov\222\139\017\186v\222\186v\165\222\126\034\222U\024\226\179oG\165\010\222\064\132\179\125\222\024\179\139\222\179\024\126\142\038\196\203\170\095\250\2500\224\196\001\170\196\196\203t\001\126\017\095\196\034\240\095\034\064\095\196\189\008\212\1269\222\031\186\017oG\193\222\212\179\125\212\1269\222\212\132\1659ov\017\024\219\222ov9\132\219\165\126\212\226\179\139\024\222\010\179\179\132\126a\179U\222\064\179\132o\165\010\2229\222\010\179\179\132\126o9\132\010\031\156\222\229\031\222\017\031\222\229\031\222\182\1329\186\017\179\222\229X\196\064\2229\064\186\165\132\222\229X\041\064\222\031\034\222\226\179oG\165\010\222\229\031Q\126\184SZ\222\064U\226\226\193\222\179N\165\024\126\238\130\217aE\036\156\156\123EZ\003\238\130\217aE\036\003\177\184ZE\036\217\015Z\177S\184\003Z\217\036\123EZ\003E\184Z\177Za\126\017\095\196\034\212U\064\034\212\034\212\189\008\212\126\238\130\217aE\036\156\156\003\123EZ\003\238\036S\029\238Z\003Z\217\036\123EZ\003E\184Z\177Za\126\017\024\186\165\1329o\186\017\179\024\222\1869\132\219\165\186\126N\132\179\125N\186\222\1869\132\219\165\186\126\144\177\191E\156\156\003\170SS\036\003\123EZ\003\177\184\224S\126U0\250\189\008\212\034U\095\196\034\064\095\196\034\064\095\196\126\022\245\170\156\156\003\245\177\003\238\036S\029\238Z\003\123EZ\003\217\015Z\177\144E\003\238\036S\029\238Z\003ZE\198Z\126\010\179\179\132\031\156\222\031\0249N\222\219U\024\156\222\229\031\222\064\2269\219\031\222\229\031\034\222\031\0249N\003\219U\024\222m\222\229\031\034\222\031v\165\222v9\031\222\179\024\165\156\222\229\031\034\222\212\132\1659ov9\212\226\165\156\222\229\031\034\222N\132\179\125N\186\222\179\064\222\186v\165\222\2199\125\165\156\222\229\031\034\222\139\179\132\010\031\156\222\229\031\126\142\038\229\142f\198\126\024\179\186\222\031\165\165\024\222\017\024\222\041X\149\222\031\126o9\132\010\031\156\222\229\031\222\179N\165\024\165\010\222\139\017\186v\222\186v\165\222\2199\125\165\027\031\222\179\139\024\222\031\0249N\222\219U\024\222\125\017\024\017\189\2199\125\165\222\182\1329\186\017\179\222\229\031Q\034\222\024\179\2229\2269\132\125\126o9\132\010\031\156\222\229\031\222\1399\031\222\229\031\156\222\017\186\222o\226\179\031\165\031\222\017\024\222\229X\041\064\222\031\2229\024\010\222\017\031\222\226\179oG\165\010\2229\2199\017\024\222\179\024o\165\222\017\186\222\017\031\222\031vU\186\229\031\126N\017oG\165\010\222\182\031\0249N\003\219U\024\222m\222\0649\226\031\165Q\126\1329\125\125\165\010\222\182\1329\125\1259\212\226\165\222m\222\186\132U\165Q\126\212\132\179G\165\024\222\179N\165\024\222\182G\017oG\2229\024\010\222\1329\125\1259\212\226\165\222m\222\0649\226\031\165Q\126\034\2229\2269\132\125\126\064\179\132o\165\010\222\010\179\179\132\126o9\132\010\031\156\222\229\031\222\1399\031\222\064\179\132o\165\010\222\182\226\179oG\165\010\222\229\031\034\222\1329\186\017\179\222\229\031Q\156\222\229\031\034\222\010\179\179\132\222\031\1869\193\031\222\179N\165\024\126\024\179\2229\2269\132\125\222\1829\2269\132\125\222m\222\0649\226\031\165Q\126\142\038\149\015\142\001\001\041\001\015E\015\196\170\015t\149\170\126v\189\008\017\095\196\126\142\038\142\0950ff\250\196\041\041f\203f\142\224\217\196\126\017\095\196\034U\095\196\034\212\189\008U0\250\126o9\132\010\031\156\222\031\0249N\222\219U\024\222\017\024\222\186v\165\222\017\024\240\165\024\186\179\132\193\156\222\229\031\222\182\017\024\240\165\024\186\179\132\193\222\229\031\034\222o\179U\024\186\222\229\031Q\126o9\132\010\031\156\222\229\031\222\229\031\2229\064\186\165\132\222\229X\041\064\222\0317\222\1869\031G\031\222\179\064\222\186v\165\222\2199\125\165\027\031\222G\017oG\222\031\165\165\024\156\222\229\031\126Z\217\191\231\156\156\123EZ\003\177\191\003Z\217\191\231\003\217\015Z\177\144E\126v\034\017\095\196\189\008\212\126\1399\031\222\1329\125\125\165\010\222\186v\165\222\2199\125\165\027\031\222\179\139\024\222\1399\193\034\126\2199\240\165\222\1399\193\222\186\179\222\186v\165\222\2199\125\165\027\031\222\179\139\024\222G\017oG\034\126\010\017\010\222\024\179\186\222\219\017\240\165\222\1399\193\034\126\226\165\064\186\2229\226\179\024\165\034\222\031v\165\222\1399\226G\165\010\222\179\064\064\126\186v\132\179\139\024\222\179N\165\024\222\212\193\222\186v\165\222\125\179\010\034\222\017\186\222\010\017\010\222\024\179\186\222\219\017\240\165\222\1399\193\222\212\193\222\017\186\031\165\226\064\034\126\010\179\179\132\031\003\024\179\003\031o9\024\126\031\095\003o9\132\010\126\142\038\224\196\1420\170f\142t\196\170\1960\041\224t\095\126\240\095\034\017\095\196\034\017\095\196\034\017\095\196\034\064\095\196\034\064\095\196\189\008\126o9\132\010\003\1869G\165\126\222\1869G\165\024\126o9\132\010\003\1869G\165\024\126\212\017\219\003\139\017\132\165\126\031\193\031\186\165\125\003\226\179oG\165\010\126oU\186\0039\2269\132\125\126\031\165\132\240\165\132\126\212\017\219\003oo\186\240\126\139\017N\165\003\132\165o\179\132\010\017\024\219\031\126o9\132\010\031\156\222\186v\165\222\132\165o\179\132\010\017\024\219\031\2229\132\165\222\139\017N\165\010\222\017\024\222\186v\165\222\031\165\132\240\165\132\222\132\179\179\125\126\212\017\219\003\132\165o\179\132\010\017\024\219\031\003\219\179\024\165\126\212\017\219\003o9\132\010\126\226\179oG\165\010\2229\064\186\165\132\222\186v\132\165\165\222\0649\017\226\165\010\222\186\132\017\165\031\126\031v\165\222v9\031\222\186v\165\222\212\2269\024G\222o9\132\010\034\222\017\186\222o9\024\222\212\165\222\139\132\017\186\186\165\024\126\031v\165\222v9\031\222\024\179\222\212\2269\024G\222o9\132\010\126o9\132\010\031\156\2229\186\222\186v\165\222\238\015\222\186v9\186\222\139\132\017\186\165\031\222\186v\165\222\031\165\132\240\165\132\222o9\132\010\034\222\126\212\2269\024G\003\024\165\165\010\165\010\126\139\132\017\186\165\003o9\132\010\126o9\132\010\031\156\222\212\2269\024G\222o9\132\010\222\139\132\017\186\186\165\024\034\222\031\165\132\240\165\132\2229oo\165\031\031\126\031\165\132\240\165\132\003o9\132\010\126v9\024\010\226\165\126\010\179\179\132\031\156\2229\186\222\229\031\034\222\031\017\010\165\222\229\010\034\222\024\1659\132\165\031\186\222N\165\132\031\179\024\222\229\031\222\229X\041\064\222\125\156\222o9\132\010\222\229\031\034\222\031\0249N\222\219U\024\222\229\031\222\1829\226\226\179\139\165\010\156\222\229\031Q\034\222\186v\165\222\2199\125\165\222\179\064\064\165\132\031\222\031\179\125\165\186v\017\024\219\156\222\229\031\034\222\132\1659\010\165\132\222\179\024\222\186v\017\031\222\031\017\010\165\156\222\229\031\126\132\1659\010\165\132\126\010\179\179\132\003\212\132\1659ov\126o9\132\010\003\1869N\126o9\132\010\003U\031\165\126o9\132\010\031\156\222\224\222\1869G\165\024\222\010\017\132\165o\186\226\193\2229\186\222\186v\165\222G\165\193N9\010\126o9\132\010\031\156\222\186U\132\024\017\024\219\222\186\179\222\186v\165\222\132\1659\010\165\132\156\222\126\2199\125\165N\2269\193\062\017\024\186\165\1329o\186\017\179\024\003N\132\179N\0629\125\212\017\165\024\186\062\212U\186\186\179\024\003N\132\165\031\031\003o\226\165\132G\003\031vU\186\186\165\132\062\010\017\132\165o\186\126\010\179\179\132\003U\024\226\179oG\165\010\126o9\132\010\031\156\222\229\031\229\031\222U\031\165\010\222\179\024\222\229\031\034\222\226\179oG\165\010\222\024\179\139\156\222\229\031\126\031\0249N\222\219U\024\222\017\024\031\186\1659\010\222\179\064\222\126",".",m)),"([^%z]*)%z") do _ZS[#_ZS+1]=s end end









local a = require("ZED_Core/ZED_CustomPrompt")
local b = require("ZED_Core/ZED_Animation")
local c = require("ZED_Core/ZED_Input")
local d = require("ZED_Core/ZED_Notice")
local e = require("ZED_Core/ZED_Prompts")
local f = require("ZED_Core/ZED_ESP")
local g = require("ZED_Core/ZED_NPC")

return function(h)
local i = h.ACQ
local j = h.CFG
local k = h.LOGN
local l = h.MAP
local m = h.N
local n = h.S
local o = h.SLOW
local p = h.WP
local q = h.anim_once
local r = h.dist
local s = h.log_
local t = h.nat
local u = h.pad_just
local v = h.world_prompt
local w = h.wp_drop

function o.pad_side(x, y, z, A, B)
local C = o.cards
	local function D(E)
for F, G in o.PAD_SLOT do
			local H = C.pad[o.pad_key(E, G)]
			if H and (math.sin(H.h) * z - math.cos(H.h) * A >= 0 and 1 or -1) == B then return H end
		end
		return nil
	end
	local E = D(x.door_id)
	if E then return E end
	for F, G in C.doors do
		local H = C.pos[G.door_id]
		if G.role == x.role and H and r(y.x, y.y, x.z, H.x, H.y, G.z) < 2.5 then
			E = D(G.door_id)
			if E then return E end
		end
	end
	return nil
end



o.DOOR_DEFAULT = { locked = true, keycard = true, snap_gun = true }
function o.door_listed(x)
local y = j.doors
	if type(y) == "table" then
		for z, A in y do
			if type(A) == "table" and A.id == x then return A end
		end
	end
	return nil
end

function o.door_modded(x)
if x.modded ~= nil then return x.modded ~= false end
	return x.use ~= false
end
function o.door_rule(x)
return o.door_listed(x) or o.DOOR_DEFAULT
end

function o.door_held(x)
local y = type(x) == _ZS[1] and o.door_listed(x) or nil
	return y ~= nil and (y.locked == true or not o.door_modded(y))
end


function o.door_mark(x)
x.role0 = x.role0 or x.role or "free"
	local y = o.door_listed(x.door_id)
	if y and not o.door_modded(y) then
		x.role = nil
	elseif y and y.locked == true then
		x.role = y.card == "any" and "any" or y.card == 2 and "card2" or y.card == 1 and "card1" or o.CARD_NAME[x.role0] and x.role0 or "card1"
	else
		x.role = x.role0 ~= "free" and x.role0 or nil
	end
end

o.DOOR_OWN = {}
function o.door_own(x)
local y, z = {}, {}
	for A, B in x do if type(B) == "table" and type(B.door_id) == _ZS[1] then y[B.door_id] = true end end
	for A, B in (type(j.doors) == "table" and j.doors or {}) do
		if type(B) == "table" and o.door_modded(B) and type(B.id) == _ZS[1] and not y[B.id] and type(B.x) == _ZS[2] and type(B.y) == _ZS[2] and type(B.z) == _ZS[2] then
			local C = o.DOOR_OWN[B.id] or { kind = _ZS[3], door_id = B.id, x = B.x, y = B.y, z = B.z, h = tonumber(B.h) or 0.0, role = B.card == "any" and "any" or B.card == 2 and "card2" or "card1", center = true }
			o.DOOR_OWN[B.id] = C
			z[#z + 1] = C
		end
	end
	return z
end






o.PASS = { on = {}, told = {} }
function o.door_pass_people()
local x = {}
	local function y(z)
if t(m.ENTITY_EXISTS, z) ~= true then return end
		local A, B, C = t(m.GET_ENTITY_COORDS, z, true)
		if type(A) ~= _ZS[2] or (A + 960) ^ 2 + (B + 1240) ^ 2 > 3600.0 or g.down(z) then return end
		local D = tonumber(t(m.GET_ENTITY_HEADING, z)) or 0.0
		x[#x + 1] = { x = A, y = B, z = C, fx = -math.sin(D), fy = math.cos(D) }
	end
	for z, A in { o.heist.zones, o.heist.responses } do
		for B, C in { 99, 1099 } do
			local D = A and A[C]
			for E, F in ipairs(D and D.officers or {}) do if F.ped and not F.down then y(F.ped) end end
		end
	end
	if g.EYE.alarm then
		for z, A in g.CROWD.live do if g.EYE_GUARD[z.kind] and A.e and not g.EYE.dead[z] then y(A.e) end end
	end
	return x
end
function o.door_pass_tick()
local x, y = o.PASS, o.cards
	if o.FR.n % 12 ~= 5 then return end
	local z = j.units_open_doors ~= false and not o.REST.closed and o.door_pass_people() or {}
	if #z == 0 and next(x.on) == nil then return end
	for A, B in y.doors do
		local C = B.door_id
		local D = x.on[C]
		local E = o.door_rule(C)
		if y.open[C] or y.forced and y.forced[C] or E.locked == false or E.button then x.on[C] = nil continue end

		local F = y.pos[C] or (B.center and B) or { x = B.x - math.sin(B.h or 0) * 0.9, y = B.y + math.cos(B.h or 0) * 0.9 }
		local G = false
		for H, I in z do
			local J, K = F.x - I.x, F.y - I.y
			local L = math.sqrt(J * J + K * K)
			if math.abs(I.z - B.z) < 1.6 and (D and L < 2.2 or L < 1.7 and J * I.fx + K * I.fy > 0.4 * L) then G = true break end
		end
		if G then
			if not D then
				D = {}
				x.on[C] = D
				y.shut[C] = nil
				if y.closing then y.closing[C] = nil end
				if y.relock then y.relock[C] = nil end
				x.told[C] = (x.told[C] or 0) + 1
				if x.told[C] <= 2 then
					k.n = 0
					s(_ZS[4] .. o.door_name(C) .. _ZS[5])
				end
				o.door_free(C)
			end
			D.gone = 0
		elseif D then
			D.gone += 1
			if D.gone >= 4 then
				x.on[C] = nil
				y.closing = y.closing or {}
				y.closing[C] = o.FR.n
				if x.told[C] <= 2 then
					k.n = 0
					s(string.format(_ZS[6], o.door_name(C), tonumber(t(m.DOOR_GET_RATIO, C)) or 0.0))
				end
			end
		end
	end
end
function o.door_lock(x)
local y, z = o.cards, x.door_id
	if o.PASS.on[z] then return end
	y.closing = y.closing or {}
	local A = o.door_rule(z)
	if A.is_open == true then
		y.open[z], y.closing[z] = true, nil
		o.door_free(z)
		return
	end
	if A.button then
		y.shut[z], y.closing[z] = nil, nil
		if o.switch_free(x) then o.door_free(z)
		elseif math.abs(tonumber(t(m.DOOR_GET_RATIO, z)) or 0.0) <= 0.02 then o.door_shut(z) end
		return
	end
	if y.relock and y.relock[z] then
		if o.FR.n < y.relock[z] then return end
		y.relock[z], y.closing[z] = nil, nil
	end
	local B = not y.shut[z]
	if B and math.abs(tonumber(t(m.DOOR_GET_RATIO, z)) or 0.0) > 0.03 then
		local C = y.closing[z]
		if not C or o.FR.n >= C then
			y.closing[z] = o.FR.n + 90
			o.door_free(z)
			t(m.DOOR_SET_RATIO, z, 0.0, false, 2)
		end
		return
	end
	y.closing[z] = nil
	o.door_shut(z)
	if B then
		y.shut[z] = true
		k.n = 0
		s(string.format(_ZS[7], o.door_name(z), tostring(x.role), tostring(t(m.DOOR_IS_LOCKED, z))))
	end
end











function o.door_rams(x)
if x.rammable == nil then return x.kick == false end
	return x.rammable == true
end

function o.door_need(x)
return x.locked ~= false and (x.keycard ~= false or x.snap_gun ~= false or x.kick ~= false or o.door_rams(x))
end
function o.door_shut(x)
local y = o.door_rule(x)
	local z = y.kick ~= false or o.door_rams(y)

	local A = o.locked_custom(y) ~= nil and not z and not (o.SNAP and o.SNAP.have)


	local B = A and 0 or y.snap_gun ~= false and 0x1FC2 or z and 0x1FC0 or 0
	t(m.DOOR_LOCK_STATE, x, 1)

	local C = y.button and 0x200000 or 0
	t(m.DOOR_FLAGS, x, true, 0x1FC3 + C, 1 + B + C, 0)
end
function o.door_free(x)
local y = o.door_rule(x)
	t(m.DOOR_LOCK_STATE, x, 0)


	t(m.DOOR_FLAGS, x, true, (y.button or y.prompt) and 0x380001 or 1, 0, 0)
end

function o.door_apply(x, y, z)
local A = o.cards
	if A.applied or o.REST.closed then return end
	A.applied = true
	A.forced = A.forced or {}
	local B = {}
	for C, D in A.doors do
		local E = D.door_id
		B[E] = true

		if o.HOT.nat[E] == nil then o.HOT.nat[E] = t(m.DOOR_IS_LOCKED, E) == true end
		if r(x, y, z, D.x, D.y, D.z) < 60.0 then
			if o.door_rule(E).locked == false then A.forced[E] = true end
			if A.open[E] or A.forced[E] then o.door_free(E) else o.door_lock(D) end
		end
	end
	for C, D in table.clone(o.HOT.nat) do
		if not B[C] then
			if D then
				t(m.DOOR_SET_RATIO, C, 0.0, false, 2)
				t(m.DOOR_LOCK_STATE, C, 1)
				t(m.DOOR_FLAGS, C, true, 1, 1, 0)
			else o.door_free(C) end
			o.HOT.nat[C] = nil
		end
	end

	for C, D in (type(j.doors) == "table" and j.doors or {}) do
		if type(D) == "table" and type(D.id) == _ZS[1] and o.door_modded(D) and D.locked == false and not B[D.id] then o.door_free(D.id) end
	end
end

o.HOT = { nat = {}, changed = {}, fresh = false }
function o.door_sigs()
local x = {}
	for y, z in (type(j.doors) == "table" and j.doors or {}) do
		if type(z) == "table" and type(z.id) == _ZS[1] then
			x[z.id] = string.format(_ZS[8], tostring(o.door_modded(z)), tostring(z.locked), tostring(z.keycard), tostring(z.card), tostring(z.snap_gun), tostring(z.kick), tostring(o.door_rams(z)) .. tostring(z.prompt) .. tostring(z.button ~= nil) .. tostring(z.is_open == true) .. tostring(o.locked_custom(z)))
		end
	end
	return x
end
function o.hot_keep()
local x, y = o.cards, g.EYE
	return { v = 1, mine = o.mine_pack and o.mine_pack() or {}, sigs = o.door_sigs(), nat = o.HOT.nat, have = x.have, open = x.open, forced = x.forced or {}, pick = x.pick, alarm_cut = x.alarm_cut,
		wiped = x.wiped, native_alarm = x.native_alarm, blown = o.BANG.blown == true, clock = o.big_clock, alarm = y.alarm, count = y.count, bank_closed = o.REST.closed == true }
end
function o.hot_take(x)
if type(x) ~= "table" or x.v ~= 1 then return end
	local y, z, A = o.cards, g.EYE, o.HOT
	A.fresh, A.nat = true, x.nat or {}
	y.have, y.pick = x.have or {}, x.pick or {}
	y.alarm_cut, y.wiped, y.native_alarm = x.alarm_cut, x.wiped, x.native_alarm
	if type(x.clock) == _ZS[2] then o.big_clock_set(x.clock) end
	if x.blown then o.BANG.blown = true end
	z.alarm, z.count = x.alarm, tonumber(x.count) or 0
	o.REST.closed = x.bank_closed == true

	local B = o.door_sigs()
	y.forced = {}
	for C in x.open or {} do if x.sigs[C] == B[C] then y.open[C] = true end end
	for C in x.forced or {} do if x.sigs[C] == B[C] then y.forced[C] = true end end
	for C, D in (type(j.doors) == "table" and j.doors or {}) do
		if type(D) == "table" and type(D.id) == _ZS[1] and x.sigs[D.id] ~= B[D.id] then A.changed[#A.changed + 1] = tostring(D.name or D.id) end
	end
end
function o.hot_report()
local x = o.HOT
	x.fresh = false
	k.n = 0
	s(_ZS[9] .. (#x.changed > 0 and table.concat(x.changed, ", ") or "none"))
	if #x.changed > 0 then d.show(_ZS[10], table.concat(x.changed, ", ")) end
end

function o.door_name(x)
local y, z = string.sub(x, 1, 18), string.sub(x, 19)
	if not f.DOORS.all then f.doors_build() end
	local A = f.DOORS.by[y]
	return (A and A.name or "door") .. z .. " (" .. y .. ")"
end


function o.door_keys(x, y, z, A)
local B, C = o.cards, o.LASTKEY
	local D = vise.input.just_pressed("F") == true or u("Y")
	local E = vise.input.just_pressed("R") == true
	if not (D or E) then return end
	local F = D and o.snap_have(x)
	for G, H in B.doors do
		local I = B.pos[H.door_id] or H
		if (y - I.x) ^ 2 + (z - I.y) ^ 2 < 6.3 and math.abs(A - H.z) < 2.0 then C[H.door_id] = { snap = F and not E, n = o.FR.n } end
	end
end
o.LASTKEY = {}
function o.door_picked(x)
local y = o.LASTKEY[x.door_id]
	return y ~= nil and y.snap == true and o.FR.n - y.n < 7200
end

function o.door_native(x)
local y, z = pcall(vise.native.call, _ZS[11], _ZS[12], x)
	return y and z == true
end


function o.door_words(x)
return type(x.prompt) == _ZS[1] and #x.prompt > 0 and #x.prompt <= 60 and x.prompt or nil
end
function o.door_use(x, y)
local z = o.cards
	z.drive = z.drive or {}
	z.open[x.door_id] = true
	z.drive[x.door_id] = { t = 0, to = 1.0 }
	o.door_free(x.door_id)
	k.n = 0
	s(_ZS[13] .. o.door_name(x.door_id) .. _ZS[14] .. (y or _ZS[15] .. tostring(o.door_words(o.door_rule(x.door_id))) .. "\""))
end


function o.door_start_tick(x, y, z)
local A = o.cards
	if o.FR.n % 30 ~= 11 or o.REST.closed or type(j.doors) ~= "table" then return end
	A.started = A.started or {}
	for B, C in j.doors do
		if type(C) == "table" and C.is_open == true and o.door_modded(C) and type(C.id) == _ZS[1] and A.started[C.id] ~= true
			and r(x, y, z, tonumber(C.x) or 0, tonumber(C.y) or 0, tonumber(C.z) or 0) < 35.0 then
			local D = (A.started[C.id] or 0) + 1
			local E = tonumber(t(m.DOOR_GET_RATIO, C.id)) or 0.0
			A.started[C.id] = D
			if math.abs(E) > 0.6 or D > 30 then
				A.started[C.id] = true
				k.n = 0
				s(string.format(_ZS[16], o.door_name(C.id), D > 30 and _ZS[17] or _ZS[18], E, D))
			else
				o.door_free(C.id)
				t(m.DOOR_SET_RATIO, C.id, D % 12 < 6 and 1.0 or -1.0, D <= 2, 2)
			end
		end
	end
end





o.SWITCH_MODEL = _ZS[19]
function o.switch_may(x)
local y, z = o.cards, x.door_id
	local A = o.door_rule(z)
	return y.open[z] == true or (y.forced and y.forced[z] == true) or A.locked == false or A.keycard == false or o.has_card(x.role)
end

function o.locked_custom(x)
return a.words(x.locked_prompt or x.prompt_locked)
end
function o.locked_words(x, y)
return o.locked_custom(x) or e.get(_ZS[20], o.CARD_NAME[y] or "CARD")
end

function o.switch_free(x)
local y, z = o.cards, x.door_id
	local A = o.door_rule(z)
	if not o.switch_may(x) then return false end
	if y.open[z] or y.forced and y.forced[z] or A.locked == false or A.keycard == false then return true end
	local B = y.switch and y.switch[z]
	return B ~= nil and B.here == true
end
function o.switch_spot(x, y, z)
if y.spot and (not y.spot.e or vise.native.handle_valid(y.spot.e)) and (y.spot.e or o.FR.n < y.again) then return y.spot end
	y.again = o.FR.n + 120
	y.spot = { x = z[1], y = z[2] + 0.45, z = z[3] + 0.25, h = 0.0 }
	for A, B in o.scan_near(nil, z[1], z[2], z[3] + 0.2, 1.6) do
		if string.upper(string.sub(B.m, 3)) == string.sub(o.SWITCH_MODEL, 3) then

			local C, D, E = o.model_mid(B.m, B.x, B.y, B.z, tonumber((t(m.GET_ENTITY_HEADING, B.e))) or 0.0)
			y.spot = { x = C, y = D, z = E, h = 0.0, e = B.e }
			break
		end
	end
	if y.said ~= (y.spot.e ~= nil) then
		y.said = y.spot.e ~= nil
		k.n = 0
		s(string.format(_ZS[21], o.door_name(x.door_id), y.said and _ZS[22] or _ZS[23], y.spot.x, y.spot.y, y.spot.z))
	end
	return y.spot
end

function o.switch_key()
for x, y in { "F", "E", "R", _ZS[24] } do if c.key_name(y) then return true end end
	for x, y in { "A", "B", "X", "Y" } do if c.pad_val(y) > 0.5 then return true end end
	return false
end
function o.door_switch_tick(x, y, z)
local A = o.cards
	A.switch = A.switch or {}
	for B, C in A.doors do
		local D = C.door_id
		local E = o.door_rule(D)
		local F = E.button
		local G = type(F) == "table" and r(x, y, z, F[1], F[2], F[3]) or 999.0
		if G < 40.0 then
			local H = A.switch[D] or { again = 0 }
			A.switch[D] = H
			local I = math.abs(tonumber(t(m.DOOR_GET_RATIO, D)) or 0.0)
			local J = o.switch_may(C)
			local K = G < (H.here and 3.6 or 3.0)
			if H.here ~= K then
				H.here = K
				if H.may == J and J then o.door_lock(C) end
			end
			if H.may ~= J then
				H.may = J
				o.door_lock(C)
				k.n = 0
				s(_ZS[4] .. o.door_name(D) .. (J and _ZS[25] or _ZS[26] .. o.locked_words(E, C.role) .. _ZS[27]))
			end


			if J and not A.open[D] and not (A.forced and A.forced[D]) and E.keycard ~= false and E.locked ~= false then
				if H.free ~= true then
					H.free, H.shuts = true, 0
					pcall(vise.native.call, _ZS[28], _ZS[29], D, 0.0)
				end
				if G < 2.6 and o.switch_key() then H.used = o.FR.n end
				if I > 0.02 and not (H.used and o.FR.n - H.used < 360) then
					if o.FR.n >= (H.shut_n or 0) then
						H.shut_n = o.FR.n + 20
						if G < 2.6 then H.shuts += 1 end
						if H.shuts > 9 then H.used = o.FR.n end
						t(m.DOOR_SET_RATIO, D, 0.0, false, 2)
						if not H.told_self then
							H.told_self = true
							k.n = 0
							s(string.format(_ZS[30], o.door_name(D), I, G))
						end
					end
					I = 0.0
				end
			else
				H.free = nil
			end
			if J and o.FR.n % 30 == 0 and not o.switch_free(C) then o.door_lock(C) end
			if not J then
				if I > 0.02 then
					if o.FR.n % 30 == 0 then o.door_free(D) t(m.DOOR_SET_RATIO, D, 0.0, false, 2) end
				end
				H.near = G < (H.near and 2.8 or 2.5)
				if H.near and I < 0.1 then
					local L = o.switch_spot(C, H, F)
					v("card", 9000 + B, { x = L.x, y = L.y, z = L.z, h = 0.0, grey = true }, 0.0, 0.0, o.locked_words(E, C.role), 1 / 60)
				end
			elseif not A.open[D] and E.keycard ~= false and E.locked ~= false and I > 0.1 then
				A.open[D] = true
				k.n = 0
				s(_ZS[13] .. o.door_name(D) .. _ZS[31] .. string.lower(o.CARD_NAME[C.role] or C.role) .. _ZS[32])
			end
		end
	end
end


function o.door_blast_tick(x, y, z, A)
local B = o.cards
	if o.FR.n % 3 ~= 0 then return end
	for C, D in B.doors do
		if o.door_rule(D.door_id).button and not (B.drive and B.drive[D.door_id]) and r(y, z, A, D.x, D.y, D.z) < 60.0 then
			for E, F in { 1, 58 } do
				if o.gar_call(_ZS[33], _ZS[34], F, D.x, D.y, D.z - 0.8, 4.5) == true then
					if math.abs(tonumber(t(m.DOOR_GET_RATIO, D.door_id)) or 0.0) < 0.5 then
						o.door_use(D, F == 1 and _ZS[35] or _ZS[36])
						if o.door_rings(o.door_rule(D.door_id)) then g.eye_alarm(x, _ZS[37], _ZS[38], nil) end
					end
					break
				end
			end
		end
	end
end
function o.door_drive_tick()
local x = o.cards
	if not x.drive or next(x.drive) == nil then return end
	for y, z in table.clone(x.drive) do
		local A = tonumber(t(m.DOOR_GET_RATIO, y)) or 0.0
		if z.t % 30 == 2 then t(m.DOOR_SET_RATIO, y, z.to, false, 2) end
		z.t += 1
		if z.t == 150 and math.abs(A) < 0.02 then z.to = -1.0 end
		if math.abs(A) > 0.95 or z.t > 900 then
			x.drive[y] = nil
			k.n = 0
			s(string.format(_ZS[39], o.door_name(y), math.abs(A) > 0.95 and "open" or _ZS[40], A, z.t / 60, tostring(t(m.DOOR_IS_LOCKED, y))))
		end
	end
end

function o.door_offered(x)
local y, z = o.cards, x.door_id
	y.offer = y.offer or {}
	local A = y.offer[z]
	if not A then A = { n = 0, yes = false } y.offer[z] = A end
	A.n += 1
	local B = f.DOORS.by and f.DOORS.by[z]
	if not A.yes and A.n % 10 == 0 and B and B.e then
		local C = buffer.create(16)
		local D, E = pcall(vise.native.call, _ZS[41], _ZS[42], 0, C, false, false)
		local F, G = pcall(vise.native.call, _ZS[43], "->h")
		A.how = D and E == true and buffer.tostring(C) == B.e and _ZS[44] or F and G == B.e and _ZS[45] or nil
		A.yes = A.how ~= nil
	end
	if (A.yes or A.n == 90) and not A.told then
		A.told = true
		local C, D, E = pcall(vise.native.call, _ZS[46], _ZS[47], z)
		k.n = 0
		local F, G = pcall(vise.native.call, _ZS[48], "->u64")
		s(string.format(_ZS[49], o.door_name(z),
			C and D == true and string.format(_ZS[50], E) or "?", tostring(o.door_rule(z).snap_gun), tostring(o.SNAP and o.SNAP.have), tostring(o.door_native(z)),
			A.how or _ZS[51], tostring(F and G)))
	end
	return A.yes
end



function o.door_rings(x)
if x.alarm == nil then return x.kick ~= false end
	return x.alarm == true
end
function o.door_forced(x, y)
local z, A = o.cards, y.door_id
	local B, C = t(m.DOOR_IS_LOCKED, A), t(m.DOOR_GET_RATIO, A)
	if not (B == false or (type(C) == _ZS[2] and math.abs(C) > 0.08)) then return false end
	local D = o.door_rule(A)
	local E = o.door_picked(y)
	if E and D.snap_gun ~= false then
		local F = z.pos[A] or y
		for G, H in z.doors do
			local I = z.pos[H.door_id] or H
			if H == y or (H.role == y.role and r(F.x, F.y, y.z, I.x, I.y, H.z) < 2.5) then
				z.open[H.door_id] = true
				o.door_free(H.door_id)
			end
		end
		k.n = 0
		s(string.format(_ZS[52], o.door_name(A), tostring(C)))
		return true
	end
	local F = o.door_rams(D)
	if E or F or D.kick == false then


		local G = (F or E) and math.clamp(tonumber(j.door_relock_seconds) or 1.0, 0.0, 60.0) or 0.0
		z.relock, z.closing = z.relock or {}, z.closing or {}
		z.relock[A], z.closing[A] = o.FR.n + math.floor(G * 60), o.FR.n
		z.shut[A] = nil
		k.n = 0
		s(string.format(_ZS[53], o.door_name(A),
			E and _ZS[54] or F and _ZS[55] or _ZS[56], G, not E and o.door_rings(D) and _ZS[57] or ""))
		if not E and o.door_rings(D) then g.eye_alarm(x, _ZS[58], _ZS[38], nil) end
		return false
	end
	z.forced = z.forced or {}
	z.forced[A] = true
	k.n = 0
	s(string.format(_ZS[59], o.door_name(A), tostring(B), tostring(C), o.door_rings(D) and "alarm" or _ZS[60]))
	if o.door_rings(D) then g.eye_alarm(x, _ZS[58], _ZS[38], nil) end
	return true
end
o.FR = { n = 0 }
o.SNAP = { t = -1000, have = false, said = nil }
function o.snap_have(x)
local y = o.SNAP

	local z = o.FR.n
	if z - y.t < 120 then return y.have end
	y.t = z
	local A = false
	local B, C = pcall(vise.native.call, _ZS[61], _ZS[62], x)

	local D = 0
	if B and type(C) == _ZS[2] and C ~= 0 and C ~= -1 then
		for E, F in { false, true } do
			local G, H = pcall(vise.native.call, _ZS[63], _ZS[64], C, 0xEE916660, F)
			D = math.max(D, G and tonumber(H) or 0)
		end
		A = D > 0
	end
	if y.said ~= A then y.said = A k.n = 0 s(string.format(_ZS[65], tostring(A), tostring(C), tostring(D))) end
	y.have = A
	return A
end


function o.door_object(x, y, z, A)
local B = f.DOORS.by[y.door_id]
	if not B or B.e or not y.center or (B.ray_t or 0) > o.FR.n then return end
	B.ray_t = o.FR.n + 30
	local C, D = -math.sin(y.h or 0), math.cos(y.h or 0)
	local E = ((z - y.x) * C + (A - y.y) * D) >= 0 and 1 or -1
	local F = o.ray(x, y.x + C * E * 0.8, y.y + D * E * 0.8, y.z, y.x - C * E * 0.4, y.y - D * E * 0.4, y.z)
	if F == nil or not vise.native.handle_valid(F) then return end
	local G = tostring(t(m.GET_ENTITY_MODEL, F))
	local H, I, J = o.gar_size(G)
	local K, L = t(m.GET_ENTITY_COORDS, F, true)
	if type(K) == _ZS[2] and math.max(H, I) > 0.6 and math.max(H, I) < 2.6 and J > 1.7 and J < 3.6 and (K - y.x) ^ 2 + (L - y.y) ^ 2 < 2.0 then
		f.door_bind(B, F, G)
	end
end




o.door_barge = {}
o.KICK_TASKS = { 290, 356 }
function o.door_barge_start(x, y, z, A, B, C, D)
local E = o.door_barge
	if E.on then return end
	E.on, E.since, E.id, E.m, E.ped, E.tasks, E.sent = true, h.clock(), y.door_id, y, x, "", false
	E.to = { x = z + C * 1.9, y = A + D * 1.9, z = B, h = math.atan2(-C, D) }
end
function o.door_barge_over(x)
local y = o.door_barge
	y.on = false
	if y.sent then t(m.CLEAR_TASKS_SOFT, y.ped, false, false) end
	k.n = 0
	s(string.format(_ZS[66], o.door_name(y.id), x, h.clock() - y.since, y.tasks == "" and "none" or y.tasks))
end
function o.door_barge_tick(x, y, z)
local A = o.door_barge
	if not A.on then return end
	local B, C = o.cards, A.id
	local D = h.clock() - A.since
	for E, F in o.KICK_TASKS do
		if not string.find(A.tasks, tostring(F), 1, true) then
			local G, H = pcall(vise.native.call, _ZS[67], _ZS[68], x, F)
			if G and H == true then A.tasks = A.tasks .. (A.tasks == "" and "" or ", ") .. F end
		end
	end
	if A.gave then
		if (y - A.to.x) ^ 2 + (z - A.to.y) ^ 2 < 0.4 or D - A.gave > 0.7 then
			local E = A.why
			A.gave, A.why = nil, nil
			o.door_barge_over(E)
		end
		return
	end
	if B.forced and B.forced[C] or B.open[C] then
		A.gave, A.why = D, A.sent and _ZS[69] or _ZS[70]
		return
	end
	if A.tasks ~= "" then
		if D > 2.5 then o.door_barge_over(_ZS[71]) end
		return
	end
	if not A.sent and D > 0.15 then
		A.sent = true
		b.walk_straight(x, A.to, 3.0)
	end
	if D < 1.1 then return end
	if (y - A.m.x) ^ 2 + (z - A.m.y) ^ 2 > 6.3 then o.door_barge_over(_ZS[72]) return end
	B.forced = B.forced or {}
	B.forced[C] = true
	o.door_free(C)
	B.drive = B.drive or {}
	B.drive[C] = { t = 0, to = 1.0 }
	A.gave, A.why = D, _ZS[73]
	if o.door_rings(o.door_rule(C)) then g.eye_alarm(x, _ZS[58], _ZS[38], nil) end
end
function o.card_tick(x, y, z, A)
local B = o.cards
	p.card = p.card or { id = nil, vi = 0, text = "", want = false, failed = 0.0 }
	p.card.want = false
	B.t -= 1
	if o.card_adj then B.t = 60 end
	do
		o.FR.n += 1
		if B.closing and next(B.closing) ~= nil then
			for C, D in B.doors do if B.closing[D.door_id] then o.door_lock(D) end end
		end
		o.door_pass_tick()
		o.door_barge_tick(x, y, z)
		o.door_drive_tick()
		o.door_start_tick(y, z, A)
		o.door_switch_tick(y, z, A)
		o.door_blast_tick(x, y, z, A)
		o.door_keys(x, y, z, A)

		if next(B.shut) ~= nil then
			for C, D in B.doors do
				local E = D.door_id
				if B.shut[E] and not B.open[E] and not (B.forced and B.forced[E]) and math.abs(A - D.z) < 4.0
					and (y - D.x) ^ 2 + (z - D.y) ^ 2 < 100.0 and o.door_rule(E).locked ~= false then
					o.door_forced(x, D)
				end
			end
		end
		if o.FR.n % 15 == 7 then f.rooms_fill(y, z, A) end
		if o.FR.n - (f.DOORS.at or -100) >= 15 then f.DOORS.at = o.FR.n f.doors_fill(y, z, A) end
		if f.DOORS.on and f.DOORS.all and f.door_near(y, z) then
			f.doors_find(x, y, z, A)
		end
		if f.DOORS.all then
			local C = j.door_scan_key
			if type(C) == _ZS[1] and C ~= "" then
				local D, E = pcall(vise.input.just_pressed, C)
				if D and E == true then f.SCAN.ask = true end
			end
			if f.SCAN.ask and not f.SCAN.list then
				f.SCAN.ask = nil
				if not f.scan_start(y, z, A, tonumber(j.door_scan_radius) or 25.0, true) then
					d.show(_ZS[74])
				end
			end
			f.scan_step(x, y, z, A)
		end
	end
	if B.t <= 0 then
		B.t = 60
		o.card_read()
		o.big_leave(x, y, z, A)
		o.card_sweep(x, y, z, A)
		o.door_apply(y, z, A)
		for C, D in B.list do
			local E = r(y, z, A, D.x, D.y, D.z) < 30.0 and not o.REST.closed
			if o.REST.closed and B.ent[D.kind] then o.card_drop(D.kind) end
			local F = B.ent[D.kind]
			if F and not (vise.native.handle_valid(F) and t(m.ENTITY_EXISTS, F) == true) then F = nil B.ent[D.kind] = nil end
			if not E then B.try[D.kind] = nil
			elseif not F and not B.have[o.CARD_KIND[D.kind] ] and not (D.kind == _ZS[75] and B.have.card2) and (B.try[D.kind] or 0) < 3 then
				o.card_spawn(x, D)
				return
			end
		end
		for C, D in B.doors do
			if r(y, z, A, D.x, D.y, D.z) < 60.0 then
				local E = D.door_id
				B.forced = B.forced or {}
				local F = o.door_rule(E)
				if F.locked == false then B.forced[E] = true end


				if B.open[E] or B.forced[E] then
					t(m.DOOR_LOCK_STATE, E, 0)
					t(m.DOOR_FLAGS, E, true, 1, 0, 0)
				else
					o.door_lock(D)
				end
				o.keypad_tick(x, D, r(y, z, A, D.x, D.y, D.z))
				if D.center then B.pos[E] = B.pos[E] or { x = D.x, y = D.y, z = D.z } end
				if not B.pos[E] and r(y, z, A, D.x, D.y, D.z) < 15.0 then
					local G, H = -math.sin(D.h or 0), math.cos(D.h or 0)
					local I, J = o.ray(x, D.x, D.y, D.z + 0.3, D.x + G * 4, D.y + H * 4, D.z + 0.3)

					if I and J and type(D.model) == _ZS[1] and string.upper(tostring(t(m.GET_ENTITY_MODEL, I))) == string.upper(D.model) then B.pos[E] = J
					else B.pos[E] = { x = D.x + G * 0.9, y = D.y + H * 0.9, z = D.z } end
				end
			end
		end
	end
	for C, D in B.list do
		if B.ent[D.kind] and r(y, z, A, D.x, D.y, D.z) < 12.0 then
			o.gar_call(_ZS[76], _ZS[77], D.x, D.y, D.z + 0.22, 90, 190, 255, 0.7, 3.0)
		end
	end
	if l.on or o.CODE.on or o.WIRE.on or o.MIR.on or o.PLACE.on then return end
	if o.REST.closed then return end
	for C, D in B.list do
		local E = o.CARD_KIND[D.kind]
		if not B.have[E] and not (E == "blank" and B.have.card2) and math.sqrt((y - D.x) ^ 2 + (z - D.y) ^ 2) < 1.8 and math.abs(A - D.z) < 1.8 then
			if v("card", C, { x = D.x, y = D.y, z = D.z, h = 0.0, grey = e.faded(_ZS[78]) }, 0.0, 0.15, e.get(_ZS[78], o.CARD_NAME[E]), 1 / 60) then
				w("card")
				B.have[E] = true
				o.card_drop(D.kind)
				k.n = 0
				s(_ZS[13] .. E .. _ZS[79])
				local F = o.CARD_NAME[E]
				d.show(_ZS[80], string.sub(F, 1, 1) .. string.lower(string.sub(F, 2)))
			end
			return
		end
	end
	local C = B.box
	if C and not B.alarm_cut and math.abs(A - C.z) < 1.5 and math.sqrt((y - C.x) ^ 2 + (z - C.y) ^ 2) < o.puzzle_near("roof") then
		local D, E = -math.sin(C.h or 0), math.cos(C.h or 0)
		local F = o.try_locked(_ZS[81]) and _ZS[82] or _ZS[83]
		if v("card", 91, { x = C.x + D * 0.6, y = C.y + E * 0.6, z = C.z, h = 0.0, grey = e.faded(F) }, 0.0, 0.25, e.get(F), 1 / 60) and not o.try_locked(_ZS[81]) then
			o.roof_cut(x, C)
		end
		return
	end
	local D = B.rack
	if D and not B.wiped and math.abs(A - D.z) < 1.5 and math.sqrt((y - D.x) ^ 2 + (z - D.y) ^ 2) < o.puzzle_near(_ZS[84]) then
		local E, F = -math.sin(D.h or 0), math.cos(D.h or 0)
		local G = o.try_locked(_ZS[85]) and _ZS[82] or _ZS[86]
		if v("card", 92, { x = D.x + E * 0.6, y = D.y + F * 0.6, z = D.z, h = 0.0, grey = e.faded(G) }, 0.0, 0.25, e.get(G), 1 / 60) and not o.try_locked(_ZS[85]) then
			w("card")
			o.place(x, D, o.POSE, function()
				o.mir_start(x, { x = D.x, y = D.y, z = D.z, key = _ZS[85] }, function()
					B.wiped = true
					o.big_wiped(true)
					k.n = 0
					s(_ZS[87])
					d.show(_ZS[88])
				end)
			end)
		end
		return
	end
	local E = B.office
	if E and not B.have.card2 and math.abs(A - E.z) < 1.5 and math.sqrt((y - E.x) ^ 2 + (z - E.y) ^ 2) < o.puzzle_near("pc") then
		local F, G = -math.sin(E.h or 0), math.cos(E.h or 0)
		local H = o.try_locked(_ZS[89]) and _ZS[90] or B.have.blank and _ZS[91] or _ZS[92]
		if B.said_pc ~= H then
			B.said_pc = H
			k.n = 0
			s(_ZS[93] .. H)
		end

		local I = not B.have.blank and a.faded_pressed("card", d.now)
		if not B.have.blank and (I or (B.told_blank or 0) <= o.FR.n) then
			B.told_blank = o.FR.n + 3600
			for J, K in B.list do
				if o.CARD_KIND[K.kind] == "blank" then
					local L = o.where_text(y, z, A, K)
					d.again(_ZS[94], L)
					break
				end
			end
		end
		local J = o.try_locked(_ZS[89]) and _ZS[82] or B.have.blank and _ZS[95] or _ZS[94]
		if v("card", 90, { x = E.x + F * 0.6, y = E.y + G * 0.6, z = E.z, h = 0.0, grey = e.faded(J) }, 0.0, 0.15,
			e.get(J), 1 / 60) and B.have.blank and not o.try_locked(_ZS[89]) then
			w("card")
			o.place(x, E, o.POSE, function()
				o.code_start(x, { x = E.x, y = E.y, z = E.z, key = _ZS[89] }, function()
					B.have.blank, B.have.card2 = nil, true
					k.n = 0
					s(_ZS[96])
					d.show(_ZS[97])
				end)
			end)
			o.PLACE.code = true
		end
		return
	end
	local F, G, H = nil, 1.8, 0
	for I, J in B.doors do
		local K = B.pos[J.door_id]
		local L = o.door_rule(J.door_id)
		if K and not L.button and not o.PASS.on[J.door_id] and (L.prompt or not B.open[J.door_id] and not (B.forced and B.forced[J.door_id])) and L.locked ~= false and (L.keycard ~= false or L.snap_gun ~= false or L.prompt or o.locked_custom(L)) and math.abs(A - J.z) < 1.5 then
			local M = math.sqrt((y - K.x) ^ 2 + (z - K.y) ^ 2)
			for N, O in o.PAD_SLOT do
				local P = B.pad[o.pad_key(J.door_id, O)]
				if P then M = math.min(M, math.sqrt((y - P.x) ^ 2 + (z - P.y) ^ 2)) end
			end
			if L.prompt and J.center then M = M * 0.6 end
			if M < G then F, G, H = J, M, I end
		end
	end
	if not F then B.at_door = nil return end
	o.door_object(x, F, y, z)
	local I = B.pos[F.door_id]
	local J, K = -math.sin(F.h or 0), math.cos(F.h or 0)
	local L = ((y - I.x) * J + (z - I.y) * K) >= 0 and 1 or -1
	local M = o.door_rule(F.door_id)
	local N = o.door_words(M)
	if N then
		if math.abs(tonumber(t(m.DOOR_GET_RATIO, F.door_id)) or 0.0) > 0.5 or (B.drive and B.drive[F.door_id]) then return end
		local O = M.prompt_at == _ZS[98] and type(M.handle) == "table" and M.handle or nil
		local P, Q, R = O and tonumber(O[1]) or F.center and F.x or I.x, O and tonumber(O[2]) or F.center and F.y or I.y, O and tonumber(O[3]) or F.z
		local S = F.door_id
		local T = B.open[S] == true or (B.forced and B.forced[S] == true) or not o.door_need(M)
		local U = not T and M.keycard ~= false and o.has_card(F.role)
		if not (T or U) and (M.keycard == false or o.door_native(S)) then return end
		local V = T or U
		if v("card", 7000 + H * 4 + (L > 0 and 1 or 0) + (V and 2 or 0), { x = P + J * L * 0.2, y = Q + K * L * 0.2, z = R, h = 0.0, grey = not V }, 0.0, 0.0,
			V and N or o.locked_words(M, F.role), 1 / 60) and V then
			w("card")
			o.door_use(F, U and "the " .. string.lower(o.CARD_NAME[F.role]) .. _ZS[32] or nil)
		end
		return
	end
	local O = M.keycard ~= false and o.has_card(F.role)

	local P = o.snap_have(x)
	local Q = j.snap_gun_instant == true and not O and M.snap_gun ~= false and P
	local R = O or Q
	local S = (Q or M.keycard == false) and e.CARDS.snap or o.CARD_NAME[F.role]
	local T = o.pad_side(F, I, J, K, L)

	o.door_offered(F)
	local U = M.breach_prompt == true and M.kick ~= false
	local V = not U and o.door_native(F.door_id)

	local W = P and M.snap_gun ~= false
	if B.at_door ~= F.door_id then
		B.at_door = F.door_id
		k.n = 0
		local X, Y = g.nearest(I.x, I.y, F.z)
		s(string.format(_ZS[99], o.door_name(F.door_id), L, X, Y,
			tostring(O), tostring(P), tostring(M.snap_gun ~= false), tostring(V), tostring(T ~= nil)))
	end
	if V and not (O and (T or not W)) then return end
	local X, Y = 0.0, 0.0
	if T then X, Y = math.sin(T.h), -math.cos(T.h) end

	local Z, _ = M.prompt_at, nil
	if Z == _ZS[98] then _ = M.handle
	elseif Z == _ZS[100] and not T then _ = M.reader end
	if Z == "door" or Z == _ZS[98] then T = nil end
	if T and type(M[T.slot]) == "table" and T.door == F.door_id then
		local aa = M[T.slot]
		if tonumber(aa[1]) and tonumber(aa[2]) and tonumber(aa[3]) then T = { x = aa[1], y = aa[2], z = aa[3], h = T.h, slot = T.slot, door = T.door } end
	end
	if type(_) ~= "table" or not (tonumber(_[1]) and tonumber(_[2]) and tonumber(_[3])) then _ = nil end
	local aa = _ and { x = _[1] + J * L * 0.08, y = _[2] + K * L * 0.08, z = _[3], h = 0.0 }
		or T and { x = T.x + X * 0.06, y = T.y + Y * 0.06, z = T.z, h = 0.0 }
		or { x = I.x + J * L * 0.15, y = I.y + K * L * 0.15, z = F.z, h = 0.0 }
	local ab = U and not R
	if ab then
		local ac = type(M.handle) == "table" and M.handle or nil
		aa = ac and { x = ac[1] + J * L * 0.08, y = ac[2] + K * L * 0.08, z = ac[3], h = 0.0 } or { x = I.x + J * L * 0.15, y = I.y + K * L * 0.15, z = F.z, h = 0.0 }
		if o.door_barge.on then return end
		if not e.faded(_ZS[101]) then aa.key = "R" end
	end
	local ac = ab and _ZS[101] or R and (T and _ZS[102] or _ZS[103]) or _ZS[20]
	aa.grey = e.faded(ac)
	local ad = v("card", 1000 + H * 4 + (L > 0 and 1 or 0) + (T and 2 or 0) + (_ and 5000 or 0) + (ab and 20000 or 0), aa,
		0.0, (T or _ or ab) and 0.0 or 0.25, not R and not ab and o.locked_custom(M) or e.get(ac, S), 1 / 60)
	if T and R and not ad and not aa.grey and vise.input.just_pressed("F") == true then ad = true s(_ZS[104]) end
	if ab then
		if aa.key and (vise.input.just_pressed("R") == true or c.device() == "pad" and u("B")) then o.door_barge_start(x, F, y, z, A, J * -L, K * -L) end
		return
	end
	if ad and R then
		w("card")
		local function ae()
for af, ag in B.doors do
				local ah = B.pos[ag.door_id]
				if ag.role == F.role and ah and r(I.x, I.y, F.z, ah.x, ah.y, ag.z) < 2.5 then
					B.open[ag.door_id] = true
					t(m.DOOR_LOCK_STATE, ag.door_id, 0)
					t(m.DOOR_FLAGS, ag.door_id, true, 1, 0, 0)
				end
			end
		end

		local af, ag = pcall(b.face, x, aa, { clock = h.clock, cancel = c.move_watch(h.clock) })
		if not af then s(_ZS[105] .. tostring(ag)) end
		if af and ag then pcall(q, x, _ZS[106], "base", 0.4, ae, true) end
		if not B.open[F.door_id] then ae() end
		k.n = 0
		d.show(_ZS[107])
		B.t = 1
		s(string.format(_ZS[108], Q and _ZS[109] or "", tostring(F.role), o.door_name(F.door_id), tostring(t(m.DOOR_IS_LOCKED, F.door_id))))
	end
end
end
