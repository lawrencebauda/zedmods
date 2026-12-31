--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]] local _ZS={} do local m={} for i=0,255 do m[string.char(i)]=string.char((i*149+13)%256) end for s in string.gmatch((string.gsub("\157\200\224\193\248\145g\023\236\126f\200\0239\007\009\040\064w\007Z\181\007\184\093Q\181\007\224\007\004\157\059\007\184\093\215\181\007\059\248r\145\248\248N\007\236\157\007Z\157\248\007\181\145\004\224\248\227\007\184Ng\004\224\193\236\248\157\011\167N\126\248\157\004\145\236ZN\167\126\004\145\145\188\167\023\236\126f\200\023\167\047\004\224\224\248\145\167\126Z\200\157\011\248\145\167\224\004\035\248\138\004\167\004\133\248\145\004r\248\167gN\011\004\157\059\138\248\157\011\248\145g\248\157\011\248\145\138\193\004\126f\138\145\181gN\011\004\157\059\138\248\255\236\011\138B\236\011\047\023\145Z\023g\248\255\236\011\138\181\145Z\157\011g\023\200\011\004B\004\188g\126\004\157\126\248\035\035\248\059g\023\236\126f\200\0239\007\011\047\248\007\023\236\126f\160\200\023\007\126\035\236\023N\007\059\236\059\007\157Z\011\007\035Z\004\059gX\253kLk\02899\210Xk\138\162\186\241\131\155\138w\186\174LkL\186\253\138\186\021\138X\253kLk\028\138\033\186\253Xg\047\227\236\014Q\160\045\133\014g\157\004\011\200\145\004\035g\184N\007\004\011\007\184\093Q\181g\023\236\126f\200\0239\007\011\047\248\007\023\035\004\188\248\145\007\224Z\133\248\059\007\047\248\145\007\004\011\007\184\093Q\181\007Z\181\007\184N\227\007\126\004\157\126\248\035\035\248\059g\023\236\126f\200\0239\007\184N\007\004\011\007\184\093Q\181\007Z\181\007\184N\184Ng\059\145\236\035\035\007NB\004\023\023\248\059\007\239\011\004\193\035\248\007\160\045\007\047\004\157\059\172g\059\145\236\035\035\007\011\004f\248\157g\059\145\236\035\035\007\023\200\011\007\004B\004\188g\227\007\047\004\157\059\007\184\093Q\181\007\224\007\004B\004\188\227\007\126\035ZN\248N\011\007\184\093Q\181\007\224g\023\236\126f\200\0239\007g\007\059\236\059\007\157Z\011\007\023\035\004\188g\023\236\126f\200\0239\007\184N\007\023\035\004\188\248\059\007\157\004\011\200\145\004\035\035\188\227\007\184\093\148\181\007N\227\007Z\157\007\011Z\007\011\047\248\007\157\248\255\011\007\004\011\007\184\093Q\181g\004\224\193\236\248\157\011\167N\126\248\157\004\145\236ZN\167\126\004\145\145\188\167\023\200\011\059ZB\157\167\047\004\224\224\248\145\167\126Z\200\157\011\248\145\167\224\004\035\248\138\004\167\004\133\248\145\004r\248\167gN\011\004\157\059\138\248\255\236\011gN\011\004\157\059\138\248\157\011\248\145\138B\236\011\047\023\145Z\023g\023\236\126f\200\0239\007\011\047\248\007\023\200\011\160\059ZB\157\007\126\035\236\023N\007\059\236\059\007\157Z\011\007\035Z\004\059\227\007\200N\236\157r\007\011\047\248\007\157Z\145\224\004\035\007\023\236\126f\200\023\007\126\035\236\023Ng\145\248\133\248\145N\248g\023\236\126f\200\0239\007\059\145\236\035\035\007\011\004f\248\157\007\236\157\007\184N\007\004\011\007\184\093Q\181\007\239\184N\172\227\007\047\004\157\059\007\184\093Q\181\007\224\007\004B\004\188\227\007\126\035ZN\248N\011\007\184\093Q\181\007\224g\047\004\157\059\007\145\248\004\126\047\248\059\007\236\011g\035\004\011\248N\011\007\224Z\224\248\157\011g\023\236\126f\200\0239\007\184N\007\023\035\004\188\248\059\007\193\004\126fB\004\145\059NgwX\15599\174Xk\138wX\155\138\064d\095\138\064\186\229X\138\033\131X\253\155\138\241dkL\186g\047\227\181\014Q\160\045gwX\15599\138\222\131Xd\241\138wX\155\138\064d\095\138\064\186\229X\138\033\131X\253\155\138\241dkL\186g\004\224\193\236\248\157\011\167N\126\248\157\004\145\236ZN\167\126\004\145\145\188\167g\167\047\004\224\224\248\145\167\126Z\200\157\011\248\145\167\224\004\035\248\138\004\167\004\133\248\145\004r\248\167g\023\236\126f\200\023gZ\157\007\011\047\248\007B\004\188\007\011Z\007\011\047\248\007\059\248Nfg\023\236\126f\200\0239\007\004\011\007\011\047\248\007\059\248Nf\227\007N\011\004\145\011\248\059\007\184\093Q\181\007\224\007\004B\004\188\227\007B\004\035f\248\059\007\184\093Q\181\007\224\007\236\157\007\184\059\007Z\145\059\248\145\239N\172\227\007N\011Z\023\023\248\059\007\184\093Q\181\007\224\007\004\157\059\007\184\093\215\181\007\059\248r\145\248\248N\007Z\181\181\227\007\157ZB\007\184\093Q\181\007\224\007\004\157\059\007\184\093\215\181\007\059\248r\145\248\248N\246\007\011\047\248\007N\023Z\011\007B\004N\007\184\093Q\181\007\224\007\004\047\248\004\059\227\007\184\093Q\181\007\224\007\011Z\007\047\248\145\007\145\236r\047\011\227\007\184\093Q\181\007\224\007\193\004\126f\007\181\145Z\224\007\011\047\248\007\059\248Nf\184Ng\246\007\011\047\248\007\023\035\004\188\248\145\007\224Z\133\248\059\007\047\248\145\227\007\126\004\157\126\248\035\035\248\059g\023\236\126f\200\0239\007\181\004\126\236\157r\007\011\047\248\007\059\145\236\035\035\227\007\184\093\215\181\007\059\248r\145\248\248N\007Z\181\181g\184\093\148\181\007\2249\007\184\093Q\181g\023\200\011\059ZB\157gN\011\145\004\236r\047\011g\004\145Z\200\157\059gN\011\248\023\007\193\004\126fg\023\236\126f\200\0239\007\126Z\200\035\059\007\157Z\011\007\145\248\004\126\047\007\011\047\248\007\059\248Nf\227\007\184\093Q\181\007\224\007N\047Z\145\011\007\239N\011\004\145\011\248\059\007\184\093Q\181\007\224\007\004B\004\188\227\007B\004\035f\248\059\007\184\093Q\181\007\224\172g\023\236\126f\200\0239\007\004\011\007\011\047\248\007\059\248Nf\007\239\184N\172\227\007N\011\004\145\011\248\059\007\184\093Q\181\007\224\007\004B\004\188\227\007B\004\035f\248\059\007\184\093Q\181\007\224\227\007\004\145\145\236\133\248\059\007\004\011\007\184\093Q\181\007\224\026N\227\007N\011Z\023\023\248\059\007\184\093Q\181\007\224\007\004\157\059\007\184\093\215\181\007\059\248r\145\248\248N\007Z\181\181g\023\236\126f\200\0239\007N\023\248\248\059\007Z\157\007\011\047\248\007B\004\188\007\236\157\007\224\026N9\007\184N\246\007\126\200\145\133\248\059\007\236\1579\007\184Ng\023\236\126f\200\0239\007N\011\004\145\011\236\157r\007\011\047\248\007\004\157\236\224\004\011\236Z\157\007\184\093\014\181\007\224\007\004\157\059\007\184\093\148\181\007\059\248r\145\248\248N\007Z\181\181\007\011\047\248\007N\023Z\011\007\239\035\236\157\248\059\007\200\023\007\184\059\007\011\236\224\248\239N\172\172g",".",m)),"([^%z]*)%z") do _ZS[#_ZS+1]=s end end












local a = require("ZED_Core/ZED_Core")
local b = require("ZED_Core/ZED_RuntimeDrills")()
local c, d, e, f, g = a.CFG, a.N, a.nat, a.log, a.dist
local h = require("ZED_Core/ZED_Animation")
local i, j, k = b.j32, b.ANIM_STATE, b.anim_params

return function(l, m)
	local n, o, p = m.HAND, m.PICK_SPOT, m.D_HD2






	local q = {}
local function r(s, t)
if c.logging == false then return end
		local u, v = e(d.GET_ENTITY_COORDS, s, true)
		local w, x = e(d.GET_ENTITY_HEADING, s), j.clock or 0
		if type(u) ~= _ZS[1] or type(w) ~= _ZS[1] then return end
		if q.x and x - q.t < 0.2 then
			local y = math.sqrt((u - q.x) ^ 2 + (v - q.y) ^ 2)
			local z = math.abs(math.deg(math.atan2(math.sin(w - q.h), math.cos(w - q.h))))
			if y > 0.08 or z > 12 then f(string.format(_ZS[2], y, z, t)) end
		end
		q.x, q.y, q.h, q.t = u, v, w, x
	end
	local function s()
return math.clamp(tonumber(c.kit_pickup_stand_back) or 0.25, 0.0, 0.4)
	end

	local t = nil
local function u()return math.clamp(tonumber(c.kit_pickup_blend) or 0.5, 0.1, 1.0) end
	l.hold_end = function()
if t then t:stop() end
		t = nil
	end

	l.native_take = function(v, w, x, y, z)

local A, B, C = z and h.OVER_CARRY or 0, 0, 0
		local D = false
		local function E()
if D or not (y and y()) then return false end
			if z then
				if C ~= 0 then h.stop_clip(v, B, C, u()) end
			else
				e(d.CLEAR_TASKS_SOFT, v, false, false)
			end
			l.hold_end()
			return true
		end
		local F = _ZS[3]
		local G = u()
		local H = {
			{ dict = F .. _ZS[4], clip = _ZS[5] },

			{ dict = F .. _ZS[6], clip = _ZS[7], at = 0.20, reach = true, fn = w, leave = 0.26 },
			{ dict = p, clip = _ZS[8], at = 0.5, fn = x },
		}
		for I, J in ipairs(H) do e(d.REQ_ANIM_DICT, i(J.dict)) end
		local I = false
		for J = 1, 240 do
			I = true
			for K, L in ipairs(H) do I = I and e(d.ANIM_DICT_LOADED, i(L.dict)) == true end
			if I then break end
			vise.wait(0)
			if E() then return false, _ZS[9] end
		end
		if not I then f(_ZS[10]) return false end
		local function J()
if not l.ent or n.bone < 1 then return nil end
			local K, L, M, N = pcall(vise.native.call, _ZS[11], _ZS[12], v, n.bone)
			local O, P, Q = e(d.GET_ENTITY_COORDS, l.ent, true)
			if not K or type(L) ~= _ZS[1] or type(O) ~= _ZS[1] then return nil end
			return g(L, M, N, O, P, Q)
		end
		l.hold_end()
		if o then t = h.hand(v, n.bone, m.key, { o.x, o.y, o.z - 2.0 }) end
		if E() then return false, _ZS[9] end
		for K, L in ipairs(H) do
			local M = K == #H
			local N, O = i(L.dict), i(L.clip)

			local P = k(N, O, { name = _ZS[13], dur = -1, flags = (M and 0 or 2) + A })
			B, C = N, O
			buffer.writef32(P, 0x20, G)
			buffer.writef32(P, 0x24, G)
			buffer.writef32(P, 0x50, G)
			e(d.PLAY_SCRIPTED_ANIM, v, P)
			if M then
				if t and t:to(l.hold_put, G, j.clock or 0) then
					n.custom = l.hold_put
				else
					l.switch_to_put(v)
				end
			end
			local Q, R, S, T, U = j.clock or 0, false, L.fn == nil, math.huge, nil
local V, W, X = nil , 0.0, 0.0
			for Y = 1, 900 do
				vise.wait(0)
				if j.each then j.each() end
				r(v, string.format(_ZS[14], L.clip, X))
				if E() then
					f(string.format(_ZS[15], X, L.clip))
					return false, _ZS[9]
				end
				local Z = j.clock or 0
				if t then t:tick(Z) end
				if Z - Q > 8.0 then break end
				if e(d.IS_PLAYING_ANIM, v, N, O, 3) == true then
					R = true
					X = tonumber(e(d.ANIM_TIME, v, N, O)) or X
					if not V then V, W = X, Z end
					local _ = false
					if not S and L.reach then
						U = J()
						if U and U < T then T = U end
						_ = U ~= nil and T < 0.30 + s() and U > T + 0.02
					end
					if not S and (_ or X >= L.at) then
						S, D = true, true
						local aa = L.fn == w and l.twin ~= nil
						local ab = L.fn == w and not aa and t and l.ent and t:take(l.ent, l.hold_take, 0.35, Z)
						L.fn()
						if aa and t and n.ent then t:has(n.ent, l.hold_take) end
						if ab then t:tick(Z) end
						f(string.format(_ZS[16], L.reach and (aa and _ZS[17] or _ZS[18]) or _ZS[19], X, L.clip,
							U and string.format(_ZS[20], U, T) or ""))
					end

					local aa = Z - W
					local ab = aa > 0.15 and (X - V) / aa or 0
					if not M and S and (X >= (L.leave or 0.985) or ab > 0 and (1.0 - X) / ab <= G) then break end
				elseif R or Y > 20 then
					break
				end
			end
			if not R then f(_ZS[21] .. L.clip .. _ZS[22]) l.hold_end() return false end
			if not S then D = true L.fn() end
			f(string.format(_ZS[23], L.clip, (j.clock or 0) - Q, X))
		end
		l.hold_end()
		return true
	end



	l.reverse_take = function(aa, ab)
local v = _ZS[24]
		local w = {
			{ dict = v .. _ZS[25], clip = _ZS[7] },
			{ dict = v .. _ZS[26], clip = _ZS[5], lift = true },
		}
		for x, y in ipairs(w) do e(d.REQ_ANIM_DICT, i(y.dict)) end
		local x = false
		for y = 1, 240 do
			x = e(d.ANIM_DICT_LOADED, i(w[1].dict)) == true and e(d.ANIM_DICT_LOADED, i(w[2].dict)) == true
			if x then break end
			vise.wait(0)
		end
		if not x then
			f(_ZS[27])
			return false
		end
		local y = math.clamp(tonumber(c.kit_pickup_reverse_time) or 1.5, 0.3, 5.0)
		local function z(A, B, C)
local D = k(i(A.dict), i(A.clip), { name = _ZS[28], dur = -1, flags = 2 })
			buffer.writef32(D, 0x10, B)
			buffer.writef32(D, 0x14, 0.001)
			buffer.writef32(D, 0x20, C)
			buffer.writef32(D, 0x50, C)
			e(d.PLAY_SCRIPTED_ANIM, aa, D)
		end

		local function A()
if not l.ent or n.bone < 1 then return nil end
			local B, C, D, E = pcall(vise.native.call, _ZS[11], _ZS[12], aa, n.bone)
			local F, G, H = e(d.GET_ENTITY_COORDS, l.ent, true)
			if not B or type(C) ~= _ZS[1] or type(F) ~= _ZS[1] then return nil end
			return g(C, D, E, F, G, H)
		end


		local B = math.clamp(c.kit_pickup_reach_start or 0.7, 0.2, 0.99)
		local C = math.clamp(c.kit_pickup_ease or 0.5, 0.1, 2.0)
		z(w[1], B, C)
		local D = j.clock or 0
		while (j.clock or 0) - D < C + 0.08 do vise.wait(0) end
		local E, F = false, math.huge
		local G = c.kit_pickup_grab_at or 0.9
		local H = math.clamp(c.kit_pickup_lift_end or 0.35, 0.0, 0.8)
		for I, J in ipairs(w) do
			local K = j.clock or 0
			while true do
				local L = (j.clock or 0) - K

				if not J.lift then L = L < 0.3 and L * L / 0.6 or L - 0.15 end
				local M = (J.lift and 1.0 or B) - L / y
				if M <= 0 then break end
				M = math.clamp(M, 0.01, 0.99)
				if J.lift and M < H then break end
				z(J, M, 0.0)
				if not E then

					local N = A()
					if N and N < F then F = N end
					local O = N ~= nil and F < 0.45 and N > F + 0.02
					if O or (J.lift and M <= G) then
						E = true
						ab()
						f(string.format(_ZS[29], J.clip, M,
							O and _ZS[30] or _ZS[31], N or -1, F))
					end
				end
				vise.wait(0)
			end
			f(string.format(_ZS[32], J.clip))
		end
		return true
	end


	l.hold_take = { x = 0.10, y = 0.08, z = 0.20, rx = -15, ry = -135, rz = 15 }
	l.hold_put = { x = -0.04, y = 0.12, z = -0.02, rx = 95, ry = -160, rz = -165 }

	l.switch_to_put = function(aa)
local ab, v = j.clock or 0, math.clamp(c.kit_pickup_blend or 0.5, 0.1, 2.0)
		j.each = function()
			if (j.clock or 0) - ab < v / 2 then return end
			j.each = nil
			n.custom = l.hold_put
			m.hand_attach(aa)
		end
	end


	l.pace = function(aa, ab)
if ab then
			pcall(vise.native.call, _ZS[33], _ZS[34], aa, ab)
		else
			pcall(vise.native.call, _ZS[35], "h->", aa)
		end
	end

	l.walk_up = function(aa, ab)
local v = o
		if not v then return true end

		local function w(x, y, z)
for A, B in ipairs({ y, z }) do e(d.REQ_ANIM_DICT, i(_ZS[36] .. x .. _ZS[37] .. B)) end
			e(d.REQ_ANIM_DICT, i(p))
		end
		if c.kit_pickup_reverse == false then


			w(_ZS[38], _ZS[4], _ZS[6])
			local x, y = h.walk_to(aa, h.stand_back(v, s()), {
				clock = function()return j.clock or 0 end,
				frame = function()r(aa, _ZS[39]) end,
				cancel = ab,
			})
			f(string.format(_ZS[40],
				y.start, y.walked, y.orders, y.gap, y.off, y.away, y.turn, y.ahead, y.side, s(),
				y.cancelled and _ZS[41] or ""))
			if x then
				local z, A = h.face(aa, { x = v.x - math.sin(v.h) * l.fit.fwd, y = v.y + math.cos(v.h) * l.fit.fwd, z = v.z },
					{ clock = function()return j.clock or 0 end, cancel = ab })
				f(string.format(_ZS[42], A))
				if not z then return false, _ZS[9] end
			end
			return x, y.cancelled and _ZS[9] or nil
		end
		local function x()return j.clock or 0 end
		local function y()
local z, A = e(d.GET_ENTITY_COORDS, aa, true)
			return type(z) == _ZS[1] and math.sqrt((z - v.x) ^ 2 + (A - v.y) ^ 2) or math.huge
		end
		local function z()
local A = v.h - (e(d.GET_ENTITY_HEADING, aa) or v.h)
			return math.atan2(math.sin(A), math.cos(A))
		end

		local function A()
e(d.GO_TO_COORD, aa, v.x, v.y, v.z, 1.0, string.rep("\0", 16), 0, 786603, 0.0)
		end
		local function B(C, D, E, F, G)
h.walk_straight(aa, { x = C, y = D, z = v.z, h = E }, F, G)
		end

		local C, D = 0.0, 0.0
		local E = math.clamp(c.kit_pickup_slow_from or 1.6, 0.2, 4.0)
		local F = math.clamp(c.kit_pickup_slowest or 0.4, 0.2, 1.0)
		local function G(H)return F + (1.0 - F) * math.clamp(H / E, 0, 1) end
		local H, I = {}, { 1.2, 0.9, 0.6, 0.3 }

		local function J(K, L)
local M, N, O = x(), x(), false
			local P, Q = e(d.GET_ENTITY_COORDS, aa, true)
			local R = z()
			while x() - M < 10.0 and not K() do
				if L then
					local S = L()
					l.pace(aa, G(S))
					while I[1] and S <= I[1] do
						table.insert(H, string.format(_ZS[43], (table.remove(I, 1) ), D))
					end
				end
				local S = x()
				vise.wait(0)
				local T, U = e(d.GET_ENTITY_COORDS, aa, true)
				local V = z()
				if type(T) == _ZS[1] and type(P) == _ZS[1] then
					local W = math.sqrt((T - P) ^ 2 + (U - Q) ^ 2)
					if W > 0.005 or math.abs(V - R) > 0.01 then
						N, O = x(), true
						C += W
					end
					if x() > S then D += (W / (x() - S) - D) * 0.3 end
				end
				P, Q, R = T, U, V
				if x() - N > (O and 0.35 or 1.5) then break end
			end
		end


		local K = math.huge
		local function L()
local M = y()
			K = math.min(K, M)
			return M <= 0.08 or (K < 0.35 and M > K + 0.02)
		end


		local M = false
		local function N()
local O, P = -math.sin(v.h), math.cos(v.h)
			local Q, R = e(d.GET_ENTITY_COORDS, aa, true)
			local S = y()
			if type(Q) == _ZS[1] and S > 0.3 and ((v.x - Q) * O + (v.y - R) * P) / S < 0.87 then
				M = true
				local T = math.clamp(S * 0.6, 0.35, 0.8)
				local U, V = v.x - O * T, v.y - P * T
				local function W()
local X, Y = e(d.GET_ENTITY_COORDS, aa, true)
					return type(X) == _ZS[1] and math.sqrt((X - U) ^ 2 + (Y - V) ^ 2) or 0
				end
				B(U, V, v.h, G(W() + T))
				J(function() return W() <= 0.25 end, function() return W() + T end)
			end
			K = math.huge
			B(v.x, v.y, v.h, G(y()))
			if y() > E * 0.5 then
				J(function() return y() <= E * 0.5 end, y)
				B(v.x, v.y, v.h, G(y()))
			end
			if y() > E * 0.25 then
				J(function() return y() <= E * 0.25 end, y)
				B(v.x, v.y, v.h, F)
			end
			J(L, y)
			e(d.CLEAR_TASKS_SOFT, aa, false, false)
			l.pace(aa, nil)
		end
		w(_ZS[44], _ZS[25], _ZS[26])

		local O, P, Q = y(), 0.25, _ZS[45]
		if O > E + 0.5 then
			A()
			J(function() return y() <= E + 0.2 end)
		end
		if y() > 0.08 then N() end
		local R = D
		if y() > P then
			Q = _ZS[46]
			K = math.huge
			A()
			J(L, y)
			l.pace(aa, nil)
		end
		if y() > P and y() <= 1.5 then
			Q = _ZS[47]
			B(v.x + math.sin(v.h) * 0.8, v.y - math.cos(v.h) * 0.8, v.h)
			J(function() return false end)
			N()
		end
		local S = y()
		e(d.CLEAR_TASKS_SOFT, aa, false, false)
		if S > 0.6 then
			f(string.format(_ZS[48], S, O, C))
			return false
		end


		local T, U = y(), math.deg(z())
		local function V()
local W, X, Y = e(d.GET_ENTITY_COORDS, aa, true)
			if type(W) ~= _ZS[1] then return end
			local Z, _ = e(d.GET_ENTITY_HEADING, aa) or v.h, z()
			local ac, ad = math.clamp(math.max(y() / 0.3, math.abs(_) / 1.2), 0.15, 2.0), x()
			while true do
				local ae = math.min(1, (x() - ad) / ac)
				local af = ae * ae * (3 - 2 * ae)
				e(d.SET_COORDS, aa, W + (v.x - W) * af, X + (v.y - X) * af, Y + (v.z - Y) * af, false, false, false, 0.0)
				e(d.SET_ENTITY_HEADING, aa, Z + _ * af)
				if ae >= 1 then break end
				vise.wait(0)
			end
		end

		local ac = math.clamp(c.kit_pickup_pause or 0.35, 0.0, 3.0)
		local ad = 0
		repeat
			if y() > 0.01 or math.abs(z()) > 0.01 then V() end
			ad += 1
			local ae = x()
			while x() - ae < ac do vise.wait(0) end
			local af = y() <= 0.02 and math.abs(z()) <= 0.02
		until af or ad >= 3
		f(string.format(_ZS[49],
			Q, O, C, R, T, U))
		f(string.format(_ZS[50], table.concat(H, ", "), tostring(M)))
		f(string.format(_ZS[51],
			y(), math.deg(z()), ad))
		return true
	end
end
