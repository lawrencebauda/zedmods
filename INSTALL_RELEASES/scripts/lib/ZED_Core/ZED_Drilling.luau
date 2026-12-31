--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]] local _ZS={} do local m={} for i=0,255 do m[string.char(i)]=string.char((i*163+87)%256) end for s in string.gmatch((string.gsub("\143\041\198\231\231X\231\008\008\019X\143\041\198\231\231C\041\008\063XJ\253\198\063C\253J\242y\154\041C\143\041\198\231\231\163\041\008\063n\063\198\008\253\163J\253\198\063\193\163C\143\154\176\041\154\1544C\041n\143\198n\2534C\143\041\198\231\231\193\1634\187\154\1634\063n\253\1434\163n\063\163\063\187\154\163\143\008\008\041\039\163\218\061i\165\163\242\163\165\041\008\242\163\063\187\154\163\154kn\132\063\1634\019\008\063\039\1634J\041\165n\132\154\163\2184C\218\061i\165\163\242\163\165\041\008\242\163\063\187\154\163UnJ\231\063\2404\1634\019\008\063C\253\008\063\163\165\008J\253\143C\143\041\198\231\231\193\163C\143\041\198\231\231\193\1634\187\154\163\143\198\143\163\253\008\063\163\176\154\063\163\063\008\163\063\187\154\1634\019\008\063\163yv\163\187\154\0414\154\231\165\039\163\154n4\154\143\163\063\187\154\041\154C\143\041\198\231\231\163\019\041\008\019\193\163\245f\212\058\193\193X\036\201\058\014\223\058X\168\025q\058\036\223\163\253\008\063\163nUn\198\231ny\231\154\163\251\245f\212\058\163\008\231\143\154\041\163\063\187n\253\163S\061\138\061i\006C\220\253\154\154\231\193\1634\198\143\154\096nv4\163\132\008\041\041\154\132\063\198\008\253\163\218\061i\165\163\242C\220\253\154\154\231\193\163\242\008U\154\143\163\165\041\008\242\163\218\061i\165\163\063\008\163\218\061i\165\163\242C\143\041\198\231\231\163\019\041\008\019\193\1634J\041\165n\132\154\163\218\061i\165\163\242\163n\187\154n\143C\143\041\198\231\231\163\019\041\008\019\193\1634\019n\096\253\163\041\154\030J\1544\063\163\041\154\165J4\154\143C\143\041\198\231\231\163\019\041\008\019\193\163\019\231n\132\154\143\163n\063\163\251\218\061i\165\039\163\218\061i\165\039\163\218\061i\165\006C\143\041\198\231\231\163\019\041\008\019\193\163\008\096\253\163\132\231\198\019\163\019\231nv\198\253\176\226C\143\041\198\231\231\163\019\041\008\019\193\1634\019n\096\253\154\143\163\008y\209\154\132\063\163\253\008\063\163\165\008J\253\143C\143\041\198\231\231X4\198\143\154C\143\041\198\231\231XJ\019C\143\041\198\231\231X\176n\019C\143\041\198\231\231Xvn\096C\143\041\198\231\231X\019\198\063\132\187C\143\041\198\231\231X\041\008\231\231C\132n\253\132\154\231C\143\041\198\231\231X\209n\242\242\154\143C\063\187\154\163\143\041\198\231\231\163\209n\242\242\154\143C\163\2182\163\251\061\028\006\218\061\248\207C\143\041\198\231\231X4\063\008\019\019\154\143X\096\187vC\143\041\198\231\231X4\063\008\019\019\154\143C\132\008\008\231\143\008\096\253CUnJ\231\063\163C\163\1984\163\008\019\154\253C",".",m)),"([^%z]*)%z") do _ZS[#_ZS+1]=s end end














local a = require("ZED_Core/ZED_Core")
local b = require("ZED_Core/ZED_Notice")
local c = require("ZED_Core/ZED_Props")
local d = require("ZED_Core/ZED_Input")
local e = require("ZED_Core/ZED_Animation")
local f = require("ZED_Core/ZED_Sound")
local g = require("ZED_Core/ZED_Hud")
local h = require("ZED_Core/ZED_Shop")
local i = require("ZED_Core/ZED_Vaults")
local j = require("ZED_Core/ZED_RuntimeDrills")()
local k, l, m, n = a.CFG, a.N, a.log, a.nat
local o, p, q = a.SLOW, a.S, a.VAULTS
local r, s, t, u = g.UI, g.TEXT, g.ACQ, g.toast
local v, w = h.KIT, i.find_door
local x, y, z, A = j.DRILL_DICT, j.DRILL_EXIT, j.j32, j.ANIM_BLEND
local B, C, D = j.anim_params, j.ANIM_STATE, j.wait_clip
local E = a.DRILL_PROP_KEY
local F = {}

local G = _ZS[1]
local H = { ent = nil, at = nil, fresh = nil }
F.anchor = nil
local function I(J, K, L)
local M = F.anchor
local N, O = -math.sin(M.h), math.cos(M.h)
	local P, Q = math.cos(M.h), math.sin(M.h)
	return M.x + P * J + N * K, M.y + Q * J + O * K, M.z + L
end

local J= nil
do
	local K, L = pcall(vise.storage.get, _ZS[2])
	if K and L == "deg" then J = true else J = false end
end
local function K(L, M)
local N = M + math.rad(k.drill_yaw)
	n(l.SET_ENTITY_HEADING, L, N)
	if k.drill_pitch == 0 and k.drill_roll == 0 then return end
	if J == nil then
		vise.wait(0)
		local O, P, Q = n(l.GET_ROT, L, 2)
		local R = math.deg(N)
		if type(Q) == _ZS[3] then
			local S = (Q - R) % 360
			if math.abs(Q) > 6.3 or ((S < 2 or S > 358) and math.abs(R) > 20) then
				J = true
			elseif math.abs(math.abs((Q - N + math.pi) % (2 * math.pi) - math.pi)) < 0.03 and math.abs(N) > 0.4 then
				J = false
			end
			if J ~= nil then
				pcall(vise.storage.set, _ZS[2], J and "deg" or "rad")
				m(_ZS[4] .. (J and _ZS[5] or _ZS[6]))
			end
		end
	end
	local P = J ~= false
	local Q = P and math.deg(N) or N
	local R, S = k.drill_pitch, k.drill_roll
	if not P then R, S = math.rad(R), math.rad(S) end
	pcall(vise.native.call, l.SET_ROT[1], l.SET_ROT[2], L, R, S, Q, 2, true)
end

function F.clock()return C.clock or 0 end



function F.stand(L, M)
local N = M.door.h
	local P, Q, R = n(l.GET_ENTITY_COORDS, L, true)
	if type(P) ~= _ZS[3] then return nil end
	local S = M.door.z or R
	local T = k.stand_side + (k.enter_anim and k.enter_side or 0)
	local U, V = M.door.x + math.cos(N) * T, M.door.y + math.sin(N) * T
	i.last_hit = nil
	i.ray_flags = -1
	w(L, { x = U, y = V, z = S, h = N })
	i.ray_flags = nil
	local W = i.last_hit
	if W and (W[1] ~= 0 or W[2] ~= 0) then
		local X, Y = W[1] - U, W[2] - V
		local Z = math.sqrt(X * X + Y * Y)
		if Z > 0.05 and Z < 3.0 then
			local _ = ((k.kneel_dist or 0.5) + (k.enter_anim and k.walk_in or 0)) / Z
			return { x = W[1] - X * _, y = W[2] - Y * _, z = S, h = N, surface = Z }
		end
	end
	local X = k.drill_anim and tonumber(k.anim_back) or 0.0
	return { x = U + math.sin(N) * X, y = V - math.cos(N) * X, z = S, h = N }
end
function F.scene(L, M, N)
if F.going then return end
	local P = F.stand(L, M)
	if not P then return end
	F.going = true
	F.at = e.at_place(L, P, {
		clock = F.clock, blend = 0.3, face = { x = P.x - math.sin(P.h) * 0.8, y = P.y + math.cos(P.h) * 0.8, z = P.z },
		done = function(Q, R)
			if Q then
				m(string.format(_ZS[7], R.gap or 0.0, P.surface and string.format(_ZS[8], P.surface) or _ZS[9]))
				if k.enter_anim or not k.drill_anim then e.settle(L, P, F.clock, 0.3)
				else C.kneel_to = P end
				local S, T = pcall(N)
				if not S then m(_ZS[10] .. tostring(T)) F.scene_end() end
			else
				F.at = nil
				local S, T = n(l.GET_ENTITY_COORDS, L, true)
				if not R.cancelled and type(S) == _ZS[3] and (S - P.x) ^ 2 + (T - P.y) ^ 2 < 2.25 then

					m(_ZS[11])
					local U = e.hands(L)
					U:holster()
					e.settle(L, P, F.clock, 0.7)
					U:empty()
					F.at = { stop = function(V)
n(l.CLEAR_TASKS_SOFT, L, false, false)
						local W = F.clock()
						e.job(function()
							while F.clock() - W < 0.5 do vise.wait(0) end
							U:draw()
						end)
					end }
					local V, W = pcall(N)
					if not V then m(_ZS[10] .. tostring(W)) F.scene_end() end
				end
			end
			F.going = false
		end,
	})
end
function F.scene_end()
local L = F.at
	F.at = nil
	if L then L:stop() end
end

local function L(M)
if not k.drill_prop then return end
	if not c.can_make() then
		m(_ZS[12])
		return
	end
	do
		local N, P, Q = n(l.GET_ENTITY_COORDS, M, true)
		if type(N) ~= _ZS[3] then return end
		local R = F.anchor and F.anchor.h or (n(l.GET_ENTITY_HEADING, M) or 0.0)
		F.anchor = { x = N, y = P, z = Q, h = R }
		local S = p.vault and q[p.vault]
		if S then
			local T, U = math.cos(S.door.h), math.sin(S.door.h)
			local V = (N - S.door.x) * T + (P - S.door.y) * U - k.stand_side
			if math.abs(V) > 0.05 then
				F.anchor.x, F.anchor.y, F.anchor.h = N - V * T, P - V * U, S.door.h
				e.settle(M, { x = F.anchor.x, y = F.anchor.y, h = S.door.h }, F.clock, 0.25)
				if C.playing and C.clip ~= "" then
					n(l.PLAY_SCRIPTED_ANIM, M, B(z(x), z(C.clip), { name = "loop", dur = -1, flags = 1 }))
				end
				m(string.format(_ZS[13], -V))
			end
		end
	end
	local N, P, Q = I(k.drill_side, k.drill_fwd, k.drill_up)
	local R, S, T = F.anchor.x, F.anchor.y, F.anchor.z
	do
		i.last_hit = nil
		i.ray_flags = -1
		w(M, { x = R, y = S, z = T, h = F.anchor.h })
		i.ray_flags = nil
		local U = i.last_hit
		if U and (U[1] ~= 0 or U[2] ~= 0) then
			local V, W = U[1] - R, U[2] - S
			local X = math.sqrt(V * V + W * W)
			if X > 0.1 and X < 2.5 then
				N, P = U[1] - V / X * k.drill_gap, U[2] - W / X * k.drill_gap
				if k.kneel_dist and math.abs(X - k.kneel_dist) > 0.15 then
					local Y, Z = U[1] - V / X * k.kneel_dist, U[2] - W / X * k.kneel_dist
					e.settle(M, { x = Y, y = Z, h = F.anchor.h }, F.clock, 0.25)
					F.anchor.x, F.anchor.y = Y, Z
					if C.playing and C.clip ~= "" then
						n(l.PLAY_SCRIPTED_ANIM, M, B(z(x), z(C.clip), { name = "loop", dur = -1, flags = 1 }))
					end
					m(string.format(_ZS[14], X, k.kneel_dist))
				end
				N, P = N + math.cos(F.anchor.h) * k.drill_side, P + math.sin(F.anchor.h) * k.drill_side
				m(string.format(_ZS[15], X))
			end
		end
	end
	local U = o.closest_old(N, P, Q, 0.3, E)
	if not c.make(E, N, P, Q) then
		m(_ZS[16])
		return
	end
	for V = 1, 180 do
		vise.wait(0)
		local W = o.fresh_closest(N, P, Q, 0.3, E, U)
		if W then
			H.ent, H.at = W, { N, P, Q }
			c.hold(W, true)
			K(W, F.anchor.h)
			c.solid(W, false)
			n(l.PLAY_SCRIPTED_ANIM, W, B(z(x), z(G), { name = "loop", dur = -1, flags = 1 }))
			m(string.format(_ZS[17], N, P, Q))
			for X = 1, 10 do vise.wait(0) end
			m(_ZS[18] .. tostring(n(l.IS_PLAYING_ANIM, W, z(x), z(G), 3)))
			H.fresh = true
			return
		end
	end
	m(_ZS[19])
end

local M = {}
local function N()
M = { side = k.drill_side, up = k.drill_up, gap = k.drill_gap, yaw = k.drill_yaw,
		pitch = k.drill_pitch, roll = k.drill_roll }
end
local function P(Q)
local R = (Q and type(Q.fit) == "table") and Q.fit or M
	for S, T in pairs({ side = _ZS[20], up = _ZS[21], gap = _ZS[22], yaw = _ZS[23], pitch = _ZS[24], roll = _ZS[25] }) do
		local U = R[S]
		k[T] = type(U) == _ZS[3] and U or M[S]
	end
end

local function Q()
local R = H.ent
	H.ent = nil
	o.kill(R)
end

local function R(S, T)
Q()
	if C.playing and S then
		local U = z(x)
		if not T then n(l.STOP_ANIM_TASK, S, U, z(C.clip), A) end
		if T then
			n(l.PLAY_SCRIPTED_ANIM, S, B(U, z(y), { name = "exit", dur = -1, flags = 0 }))
			local V = (F.anchor and F.anchor.h) or C.heading
			D(S, U, z(y), 0.95, T == _ZS[26] and k.cancel_exit_seconds or 4.0, V)
		end
	end
	C.playing = false
	C.heading = nil
	F.anchor = nil
end

local S = { a = 0.0, b = 0.0, za = 0.5, zb = 0.5, da = 1, db = -1, heat = 0.0, jam = 0.0, ina = false, inb = false, pad = nil }
local T = 12345
local function U()
T = (T * 1103515245 + 12345) % 2147483648
	return T / 2147483648
end

local V = 0
local function W(X)
local Y, Z = H.ent, H.at
	if not (Y and Z) or k.drill_shake <= 0 then return end
	V = V + 1
	local _ = X and k.drill_shake or 0
	local aa = (U() - 0.5) * 2 * _
	local ab = (U() - 0.5) * 2 * _
	local ac = (U() - 0.5) * 2 * _
	n(l.SET_COORDS, Y, Z[1] + aa, Z[2] + ab, Z[3] + ac, false, false, false, 0.0)
end

local function aa()
S.a, S.b = 0.0, 0.0
	S.za, S.zb = 0.3 + U() * 0.4, 0.3 + U() * 0.4
	S.da = (U() < 0.5) and -1 or 1
	S.db = (U() < 0.5) and -1 or 1
	S.heat, S.jam = 0.0, 0.0
end

local function ab(ac)
local X = k.mg_zone / 2
	local Y = d.key_name(k.key_ring_left) or (k.mg_mouse and d.key_vk(0x02))
	local Z = d.key_name(k.key_ring_right) or (k.mg_mouse and d.key_vk(0x01))
	local _, ad = o.pad_val(k.pad_ring_left), o.pad_val(k.pad_ring_right)
	local function ae(af, ag)
local ah = ag - af
		local ai = k.mg_pad_follow * ac
		if math.abs(ah) <= ai then return ag end
		return af + (ah > 0 and ai or -ai)
	end
	if _ > 0.02 and not Y then S.a = ae(S.a, _)
	else S.a = math.clamp(S.a + (Y and k.mg_rise or -k.mg_fall) * ac, 0, 1) end
	if ad > 0.02 and not Z then S.b = ae(S.b, ad)
	else S.b = math.clamp(S.b + (Z and k.mg_rise or -k.mg_fall) * ac, 0, 1) end
	S.pressing = Y or Z or _ > 0.02 or ad > 0.02
	if Y or Z then S.pad = false elseif (_ > 0.02 or ad > 0.02) and d.device() == "pad" then S.pad = true end
	S.za = S.za + S.da * k.mg_drift * ac
	S.zb = S.zb + S.db * k.mg_drift * 1.3 * ac
	if S.za < X or S.za > 1 - X or U() < 0.15 * ac then S.da = -S.da end
	if S.zb < X or S.zb > 1 - X or U() < 0.15 * ac then S.db = -S.db end
	S.za = math.clamp(S.za, X, 1 - X)
	S.zb = math.clamp(S.zb, X, 1 - X)
	S.ina = math.abs(S.a - S.za) <= X
	S.inb = math.abs(S.b - S.zb) <= X
	if S.jam > 0 then
		S.jam = S.jam - ac
		return s.drill_jam_wait
	end
	if S.ina and S.inb then
		p.progress = math.min(1.0, p.progress + ac / k.mg_seconds)
		S.heat = math.max(0, S.heat - k.mg_heat_down * ac)
	else
		local af = (S.ina and 0 or 1) + (S.inb and 0 or 1)
		S.heat = S.heat + k.mg_heat_up * af * ac
		if S.heat >= 1 then
			S.heat = 0
			S.jam = k.mg_jam_seconds
			S.jammed_now = true
			p.progress = math.max(0, p.progress - 0.10)
			if not (r and k.native_gauges) then b.show(_ZS[27]) else m(_ZS[28]) end
		end
	end
	return string.format(s.drill_progress, math.floor(p.progress * 100),
		d.btn(k.key_ring_left, k.pad_ring_left), d.btn(k.key_ring_right, k.pad_ring_right), d.btn(k.key_stop, k.pad_stop))
end

local function ac(ad, ae, af)
f.stop()
	local ag = af == true and ad ~= nil and C.playing
	R(ad, ag and _ZS[26])
	if ag then
		n(l.STOP_ANIM_TASK, ad, z(x), z(y), A)
	end
	if F.at then F.scene_end()
	elseif ad then n(l.CLEAR_TASKS_SOFT, ad, false, false) end
	p.mode = "idle"
	p.vault = nil
	if ae ~= "" then
		local ah = string.match(ae, _ZS[29])
		if ah then b.show(_ZS[30], (string.gsub(ah, "%.$", ""))) else b.show(_ZS[31]) end
	end
end

local function ad(ae, af)
local ag = q[af]
	f.stop()

	f.success(ag.door.x, ag.door.y, ag.door.z)
	e.job(function()
		vise.wait(0)
		f.success_flush()
	end)
	R(ae, true)
	if k.drill_anim then
		n(l.STOP_ANIM_TASK, ae, z(x), z(y), A)
	else
		n(l.CLEAR_TASKS_SOFT, ae, false, false)
	end
	F.scene_end()
	o.paid_vaults = o.paid_vaults or {}
	if k.kit_required and not o.paid_vaults[tostring(af)] then
		v.charges = math.max(0, v.charges - 1)
	end
	o.paid_vaults[tostring(af)] = nil
	o.paid = nil
	p.vault_progress[af] = nil
	h.save_kit()
	o.cooldown[tostring(af)] = k.robbery_cooldown_seconds
	pcall(vise.storage.set, _ZS[32], o.cooldown)
	m(_ZS[33] .. af .. _ZS[34])
	p.robbed[af] = true
	o.first_start(af)
	p.pending_open = af
	p.mode = "idle"
	p.vault = nil
	p.progress = 0.0
end

F.PROP = H
F.MG = S
F.load_drill_fit = N
F.use_drill_fit = P
F.spawn_drill_prop = L
F.remove_drill_prop = Q
F.shake_drill = W
F.mg_reset = aa
F.mg_tick = ab
F.stop_drilling = ac
F.open_vault = ad
f.drill_at = function()return H.at end
return F
