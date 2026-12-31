--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]] local _ZS={} do local m={} for i=0,255 do m[string.char(i)]=string.char((i*59+2)%256) end for s in string.gmatch((string.gsub("\127\240\205\010re\179\227\040\040\127\153\214G\227\179\240\153\153\036G\179\023\023\240\166G\140\240\0231G\175\023\240\062\166G\179\023\023\240\166\026\028\131\222\032\041\236\222\032\041\236\209\244\032\026jPw\145j6G\210\249\158j\249PC\026C6P\197\132\223\026\132\041\145\032\249P\026\062\227re\140\214\026\019\249\1326\249P\026\123\136\153\166G\192\045\132\171r\249\197C6az\236\045\006\249\006zjPw\145j6z\0969C\096z\006P\045\015\132z\0456z9\196\144\236\222z9\196\144\236\222z9\196\144\236z\018C\019P\249\249\132z9\196\144\236\222z9\196\144\236\005\222z9C\026\019w\1326Pw\158\158\249P\040z\015wP\006Czw\132\158\245\026\171\249\245\032w\045P\006\040z\015\1976\210z6\210\249z\171\249\245z\032w\002\026",".",m)),"([^%z]*)%z") do _ZS[#_ZS+1]=s end end
















local a = {}


a.LOOK = {
	key = "F",
	key_box = 29,
	text_height = 19,
	gap = 9,
	outline = 1.6,
	key_color = { 92, 96, 100, 0.95 },
	text_color = { 112, 110, 108, 1.0 },
	ink_color = { 12, 12, 14, 0.9 },
	lit_key = { 236, 238, 240, 1.0 }, lit_text = { 250, 250, 250, 1.0 },
	held = 0.45,
	fade_in = 0.15, fade_out = 0.4,
	range = 1.5,
	range_extra = 0.2,
}


local b= {}
a.slots = b
local c = { _ZS[1], _ZS[2] }
local d = require("ZED_Core/ZED_Core")
local e = require("ZED_Core/ZED_Input")
local f, g, h, i = d.CFG, d.N, d.nat, d.player
local j= nil
do
	local k, l = pcall(require, _ZS[3])
	if k and type(l) == "table" then j = l end
end


function a.ready()
return j ~= nil
end
function a.slot(k)
local l = b[k]
	if not l then
		l = { id = nil, vi = 0, text = "", want = false, failed = 0.0 }
		b[k] = l
	end
	return l
end
function a.drop(k)
local l = a.slot(k)
	if l.id and j then pcall(j.remove, l.id) end
	l.id, l.vi, l.text = nil, 0, ""
end

function a.each()
local k = {}
	for l, m in pairs(b) do
		if m.at and (m.id or m.fade and (m.fade.left or 0) > 0) then k[#k + 1] = { slot = l, x = m.at.x, y = m.at.y, z = m.at.z, text = m.at.text } end
	end
	return k
end
function a.drop_all()
for k, l in pairs(b) do if l.id then a.drop(k) end end
end

function a.sweep()
for k, l in pairs(b) do
		if not l.want then
			if l.id then a.drop(k) end
			if l.fade then l.fade.left = math.min(l.fade.left, 8) end
		end
	end
end

function a.words(k)
if type(k) ~= _ZS[4] or #k == 0 or #k > 60 or string.lower(k) == "auto" or string.lower(k) == "nil" then return nil end
	return k
end



function a.show(k, l, m, n, o, p, q)
local r = a.slot(k)
	r.want = true
	if not j or not m or not m.z then return false end
	local s = m.h or 0.0
	local t, u = m.x - math.sin(s) * n, m.y + math.cos(s) * n
	r.at = { x = t, y = u, z = m.z + o, text = p }

	if m.key ~= nil or m.grey == true and f.prompt_grey ~= "off" then
		if r.id then a.drop(k) end
		local v = r.fade

		if v and v.x and (v.a or 0.0) > 0.0 and (v.x - t) ^ 2 + (v.y - u) ^ 2 + (v.z - m.z - o) ^ 2 > 0.25 then
			v.left = 0
			r.old, r.fade = v, nil
		end
		r.fade = r.fade or {}
		r.fade.key = m.grey ~= true and m.key or nil

		r.fade.x, r.fade.y, r.fade.z, r.fade.text, r.fade.left = t, u, m.z + o, p, 90
		return false
	end
	if r.fade then r.fade.left, r.fade.a = 0, 0.0 end
	if r.id and (r.vi ~= l or not j.exists(r.id)) then a.drop(k) end
	if not r.id then
		r.failed -= q
		if r.failed > 0 then return false end
		local v, w = pcall(j.at, t, u, m.z + o, p)
		if v and type(w) == _ZS[5] then
			r.id, r.vi, r.text = w, l, p
		else
			r.failed = 2.0
			return false
		end
	elseif r.text ~= p then
		pcall(j.set_text, r.id, p)
		r.text = p
	end
	local v, w = pcall(j.pressed, r.id)
	return v and w == true and m.grey ~= true
end




a.PRESS_GAP = 1.5
function a.faded_pressed(k, l)
local m = a.slot(k)
	local n = e.key_name(a.LOOK.key) or e.pad_down("Y")
	local o = n and m.was_down == false
	m.was_down = n
	if not o or l < (m.press_next or 0.0) or not (m.fade and (m.fade.a or 0.0) > 0.3) then return false end
	m.press_next = l + a.PRESS_GAP
	return true
end



local k = { pad = false, quiet = 0 }
local function l()
for m, n in { "A", "B", "X", "Y" } do
		if e.pad_down(n) then return true end
	end
	return false
end
local function m()
for n, o in { "W", "A", "S", "D", "E", "R", "SPACE", _ZS[6], a.LOOK.key } do
		if e.key_name(o) then
			k.pad, k.quiet = false, 0
			return false
		end
	end
	k.quiet += 1
	if k.quiet > 60 and not k.pad and e.pad_on() then
		k.pad = math.abs(e.pad_axis("LX")) > 0.4 or math.abs(e.pad_axis("LY")) > 0.4 or l()
	end
	return k.pad
end


local n, o = buffer.create(4), buffer.create(4)
local p= nil
function a.draw(q, r)
local s = math.clamp(tonumber(r) or 1 / 60, 0.0, 0.1)
	local t = a.LOOK
	local u = q.count()
	local v = m()
	local w = e.key_name(t.key) or v and l()
	local x, y, z= nil, nil, nil
	local A = {}
	for B, C in pairs(b) do
		if C.fade then A[#A + 1] = C.fade end
		if C.old then
			A[#A + 1] = C.old
			if (C.old.a or 0.0) <= 0.0 then C.old = nil end
		end
	end
	for B, C in A do
		if C and (C.left > 0 or (C.a or 0.0) > 0.0) then
			if x == nil then
				local D = i()
				if D ~= nil then x, y, z = h(g.GET_ENTITY_COORDS, D, true) end
			end
			C.left = math.max(0, C.left - 1)

			local D = (tonumber(f.faded_prompt_range) or t.range) + (C.near and t.range_extra or 0.0)
			C.near = type(x) == _ZS[5] and math.abs(z - C.z) < 2.0 and (x - C.x) ^ 2 + (y - C.y) ^ 2 < D * D
			C.a = math.clamp((C.a or 0.0) + (C.left > 0 and C.near and s / math.max(t.fade_in, 0.01) or -s / math.max(t.fade_out, 0.01)), 0.0, 1.0)
			C.press = math.clamp((C.press or 0.0) + (w and 0.34 or -0.2), 0.0, 1.0)
		end
		if C and (C.a or 0.0) > 0.0 then
			local D, E = pcall(vise.native.call, c[1], c[2], C.x, C.y, C.z, n, o)
			local F, G = buffer.readf32(n, 0), buffer.readf32(o, 0)
			if D and E == true and F > 0 and F < 1 and G > 0 and G < 1 then
				local H = 1.0 - (1.0 - t.held) * C.press
				local I = C.key ~= nil
				local function J(K)
return { K[1] * H, K[2] * H, K[3] * H, K[4] * C.a }
				end
				local K = J(t.ink_color)
				local L = q.height() / 1080
				local M, N, O = t.key_box * L, t.text_height * L, t.outline * L
				p = p or q.cap_size(N, "heavy")
				local P, Q = F * q.width(), G * q.height()
				if not v then
					q.round_rect(P - M / 2 - 2 * L, Q - M / 2 - 2 * L, M + 4 * L, M + 4 * L, 7 * L, K)
					q.round_rect(P - M / 2, Q - M / 2, M, M, 5 * L, J(I and t.lit_key or t.key_color))
					q.text(C.key or t.key, P, Q - N * 0.45, { size = p * 0.9, face = "heavy", align = _ZS[7], capline = true, color = K })
				end
				local R, S = P + M / 2 + t.gap * L, Q - N / 2
				for T, U in { { -O, -O }, { O, -O }, { -O, O }, { O, O } } do
					q.text(C.text, R + U[1], S + U[2], { size = p, face = "heavy", capline = true, color = K })
				end
				q.text(C.text, R, S, { size = p, face = "heavy", capline = true, color = J(I and t.lit_text or t.text_color) })
				if C.said ~= C.text and f.logging ~= false then
					C.said = C.text
					pcall(vise.log, string.format(_ZS[8], C.text, C.x, C.y, C.z, F, G,
						v and _ZS[9] or _ZS[10]))
				end
			end
		end
	end
	return q.count() - u
end

return a
