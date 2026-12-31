--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]] local _ZS={} do local m={} for i=0,255 do m[string.char(i)]=string.char((i*3+207)%256) end for s in string.gmatch((string.gsub("\135\226\134\223\14025\1402\187\135\226\134\223\1403\224\2204\187\039\043\038\0390\130\043\187\039\043\038\0390\039\128\216\213\187\039\043\038\0390\127\210\125\215\187\039\043\038\0390\129\126\040\211\215\187\2202572\225\187\220\222\225\220\2232\187\220\2245\13525\1402\135\187\140\220252y\027\187\209\038\124\212\044\043\038\124\210\187\126\213\043\130\2150\042\128\045\2100\127\129\187\126\213\043\130\2150\042\128\045\2100\130\039\187\126\213\043\130\2150\042\128\045\2100\130\0430\128\213\127\046\187\126\213\043\130\2150\042\128\045\2100\039\128\216\2130\128\213\127\046\187\126\213\043\130\2150\042\128\045\2100\127\210\125\2150\128\213\127\046\187\126\213\043\130\2150\042\128\045\2100\129\126\040\211\2150\128\213\127\046\187\126\213\043\130\2150\044\043\129\126\213\215\187\126\213\043\130\2150\039\130\124\212\187\126\213\043\130\2150\041\130\042\043\187\126\213\043\130\2150\124\128\213\215\210\131\2150\038\187\126\213\043\130\2150\124\128\213\215\210\131\2150\209\187\126\213\043\130\2150\124\128\213\215\210\131\2150\131\187\126\213\043\130\2150\124\128\213\215\210\131\2150\046\187\203\227\125\035\205\204\203\206w\204\203v\205\205w\206\206\033\187\222\204\033\031\226\204\033\0311\202\037\187\126\213\043\130\2150\043\211\128\213\210\187\126\213\043\130\2150\038\215\215\038\124\212\187\126\213\043\130\2150\038\126\042\187\126\213\043\130\2150\210\213\215\210\129\187\126\213\043\130\2150\129\210\127\128\038\039\187\126\213\043\130\2150\124\128\045\210\129\187\126\213\043\130\2150\044\210\127\210\124\2150\216\210\038\043\128\213\187\210\213\215\126\215\046yy\040\210\2150\210\213\215\126\215\0460\211\210\038\127\215\211\1873\202\037\222\204\033\187\043\210\039yy0\040\210\2150\043\210\0390\215\128\215\038\1270\038\129\042\128\130\129\1873\202\037\221\204\033\1875\226\13812\225\18732\134\22373\027r\135\027\202\037\027r\135\187\134\225\138\224\226\225\027ruv\221\027\202\037\027ruv\221\187\138\13607\225\2222\140\187\1407\225\2225\136\187\138\2225\222\136\134\1382\027\187y\027\2265\223\224\22042\135\027\134\136\134\2225\031\027\142\224\226\027\2232\2217\027732\0271\13454\187\139\22699\22320\1870\225\134\135\222\226\140\187\220\224\1352\027\136\134\1382y\027\1407\134\22572\135\031\027\225\224\2265\135\140\027\223\224\1407\027\140\224\027\221\134\225y\027\187\220\224\1352\027\136\134\1382y\027\140\224\223\1412\135\0278\22273\027ru\203\221\027\140\027\2232\2217\031\027\225\224\2265\135\140\027\223\224\1407\02712\221\224\2252y\027r\135\187\220\224\1352\027\136\134\1382y\027\225\224\2265\135\027\223\224\1407\031\027\1877\225\224\2261\2232\187\220\224\1352\027\136\134\1382y\027\14032\0278\134\140\0273\226\2257\027s\187\030\031\027\220\223\224\1402\135\031\027\14032\027\222\140\027\221\22522\027\134\136\134\2225\187\220\224\1352\027\136\134\1382y\027\14032\0271\225\22442\027\224\221\221\027732\027\1345\222\138\1347\222\2245\031\027\220\223\224\1402\135\187\203v\033\204w\034\205x\035\206\038\209\124\039\210\125\187\125\126\213\039\027\215\211\210\027\124\128\039\210\187\038\124\124\210\044\044\027\040\129\038\213\215\210\039\187\044\046\044\215\210\042\027\127\128\124\212\210\039\187\215\128\128\027\044\127\128\216\187\213\210\216\027\124\128\039\210\027\124\128\042\126\213\040\187\038\129\129\128\216\044\187\136\134\1382\139\223\134\142\123\222572\225\134\2207\222\22450\139\225\224\139\123\134\1381\222257\1231\22677\22450\139\2252\140\1400\220\2232\22540\1403\226772\225\123\135\222\2252\2207\1878\222\2252\027\136\134\1382y\027\1407\134\22572\135\031\027\1403\224\2204\140\027\140\224\027\221\134\225y\027\1878\222\2252\027\136\134\1382y\027\140\224\223\1412\135\031\027\1403\224\2204\140y\027\1878\222\2252\027\136\134\1382y\02773\222\225\135\027\1403\224\2204\031\027732\027\134\223\134\225\138\027\136\2242\140\027\224\221\221\187\124\130\215\027\128\213\027\040\129\210\210\213\187\038\127\038\129\042\027\124\130\215\187\038\127\038\129\042\027\215\129\126\040\040\210\129\210\039\187\223\224\134\135\2225\136\187\138\222\225\225\224\225\027\136\134\1382y\027\1407\134\22572\135\187\1402\225\1412\225\187\138\222\225\225\224\225\027\136\134\1382y\0271\224\2265\1352\135\027\136252\225\1347\224\225\027\226\1402\135\027\140\134\2212\027\221\134\223\2231\134\2204\187\138\222\225\225\224\225\027\136\134\1382y\027\139\22699\2232\027\2252\134\135\142\027\134\22172\225\027\187\0271\224\2265\1352\135\027\134772\138\1397s\140\030\187\138\222\225\225\224\225\027\136\134\1382y\027\140\224\223\1412\135\0278\22273\027ru\203\221\027\140\027\2232\2217\187\138\222\225\225\224\225\027\136\134\1382y\027\224\2267\027\224\221\0277\222\1382\031\027\187\217\210\0390\126\138\134\1362\140\032\225\2225\1360\221\222\223\223u\1395\136\187\217\210\0390\209\134540\225\2225\1360\221\222\223\223\187\217\210\0390\126\138\134\1362\140\032\225\2225\13609\22452u\1395\136\187\217\210\0390\209\134540\225\2225\13609\22452\187\132\217\210\0390\209\13454\2112\222\1407\218\027\224\225\222\136\2225\134\223\027\223\224\134\135\2225\136\027\225\2225\136\02772\2277\226\2252\027\2265\134\141\134\222\223\1341\2232y\027\187\124\038\042\210\129\038\027\038\124\124\210\044\044\187\126\213\126\215\126\038\127\126\217\126\213\040\027\042\126\129\129\128\129\027\129\128\130\215\126\213\040\187\212\210\210\043\027\043\128\044\126\215\126\128\213\027\027\032\027\027\131\027\215\128\027\124\038\213\124\210\127\187\129\210\038\124\211\027\215\211\210\027\124\038\042\210\129\038\027\124\211\126\043\187\129\210\124\128\129\039\126\213\040\044\027\216\126\043\210\039\187\124\038\042\210\129\038\044\027\044\215\126\127\127\027\128\213\187",".",m)),"([^%z]*)%z") do _ZS[#_ZS+1]=s end end








local a = require("ZED_Core/ZED_Input")
local b = require("ZED_Core/ZED_Prompts").KEYS
local c = require("ZED_Core/ZED_Notice")
local d = require("ZED_Core/ZED_Animation")
local e = require("ZED_Core/ZED_Sound")
local f = require("ZED_Core/ZED_Core")

return function(g)
local h = g.ACQ
local i = g.CFG
local j = g.LOGN
local k = g.MAP
local l = g.N
local m = g.SLOW
local n = g.TR
local o = g.UI_KEEP
local p = g.dist
local q = g.j32
local r = g.log_
local s = g.nat
local t = g.pad_axis
local u = g.pad_down
local v = g.pad_just
local w = g.pad_on

function m.gar_call(x, y, ...)
local z, A = pcall(vise.native.call, x, y, ...)
	return z and A or nil
end
m.DEV = { pad = nil, force = nil }
function m.dev_tick()
m.DEV.pad = a.device() == "pad"
end
function m.dev_kind()
local x = m.DEV
	if x.force then return x.force end
	if not x.pad then return "key" end
	local y, z = pcall((vise.input ).pad_type)
	return y and (z == _ZS[1] or z == _ZS[2]) and "ps" or "pad"
end
function m.nav(x, y, z, A)
x.hold = x.hold or {}
	local B, C = t("LX"), t("LY")


	local D = A == true and a.device() ~= "pad"
	if D then B, C = 0.0, 0.0 end
	local function E(F, G, H, I, J)
if not (vise.input.is_key_down(G) == true or vise.input.is_key_down(H) == true or not D and u(I) or J) then
			x.hold[F] = nil
			return false
		end
		if not x.hold[F] then x.hold[F] = 0.28 return true end
		x.hold[F] -= y
		if x.hold[F] <= 0 then x.hold[F] = z return true end
		return false
	end
	local F = math.abs(B) > math.abs(C)
	local G = A and 0x26 or nil
	return E("u", G or 0x57, 0x26, _ZS[3], C > 0.55 and not F), E("d", G and 0x28 or 0x53, 0x28, _ZS[4], C < -0.55 and not F),
		E("l", G and 0x25 or 0x41, 0x25, _ZS[5], B < -0.55 and F), E("r", G and 0x27 or 0x44, 0x27, _ZS[6], B > 0.55 and F)
end
function m.button(x, y, z, A, B, C)
local D, E = { 28, 28, 33, 1 }, { 244, 246, 248, 1 }
	if y == "key" then
		local F = C * 0.42 / 0.7
		local G = math.max(C, (x.measure and x.measure(z.key, F, "heavy") or #z.key * F * 0.55) + C * 0.7)
		if A then
			x.rect(A, B, G, C, E)
			x.rect(A, B + C - 3, G, 3, { 160, 168, 178, 1 })
			x.text(z.key, A + G / 2, B + C * 0.27, { size = F, face = "heavy", capline = true, align = _ZS[7], color = D })
		end
		return G
	end
	if not A then return C end
	local F, G = math.floor(A + C / 2), math.floor(B + C / 2)
	if z.pad == "DPAD" then
		local H = math.floor(C * 0.17)
		x.rect(F - H, B, H * 2, C, E)
		x.rect(A, G - H, C, H * 2, E)
		return C
	end
	if y == "pad" then
		x.icon("btn_" .. string.lower(z.pad), A, B, C, C, { 255, 255, 255, 1 })
		return C
	end
	x.shape(_ZS[8], A, B, C, C, { 58, 62, 72, 1 })
	local H, I = math.floor(C * 0.24), 3
	if z.pad == "A" then
		for J = -4, 4 do
			local K = math.floor(J * H / 4 + 0.5)
			x.rect(F + K - 1, G + K - 1, I, I, { 124, 178, 232, 1 })
			if J ~= 0 then x.rect(F + K - 1, G - K - 1, I, I, { 124, 178, 232, 1 }) end
		end
	elseif z.pad == "B" then
		x.shape("ring", F - H - 1, G - H - 1, H * 2 + 3, H * 2 + 3, { 240, 110, 100, 1 })
	end
	return C
end
function m.hints(x, y, z, A)
local B = m.dev_kind()
	local C, D = 30, 13
	local E = D / 0.7
	local F, G = {}, 0
	for H, I in A do
		F[H] = { m.button(x, B, I, nil, z, C), x.measure and x.measure(n.t(I.text), E, _ZS[9]) or #I.text * E * 0.5 }
		G += F[H][1] + 10 + F[H][2] + (H < #A and 34 or 0)
	end
	local H = math.floor(y - G / 2)
	for I, J in A do
		m.button(x, B, J, H, z, C)
		H += F[I][1] + 10
		x.text(n.t(J.text), H, z + (C - D) / 2, { size = E, face = _ZS[9], capline = true, align = "left", color = { 240, 244, 248, 1 } })
		H += F[I][2] + 34
	end
end

m.PLACE = { on = false, scene = nil }
function m.place(x, y, z, A, B)
local C = m.PLACE
	if C.on then return end
	m.place_end()
	C.on = true
	local D = y.h or 0.0
	C.scene = d.at_place(x, { x = y.x, y = y.y, z = y.z, h = D }, {
		face = { x = y.x - math.sin(D) * 0.6, y = y.y + math.cos(D) * 0.6, z = y.z },
		clock = g.clock, dict = z, clip = z and "base" or nil, back = math.clamp(tonumber(i.puzzle_stand_back) or 0.11, 0.0, 0.4), blend = 0.5,
		done = function(E, F)
			C.on = false
			if E then
				local G, H = pcall(A)
				if G then return end
				r(_ZS[10] .. tostring(H))
				m.place_end()
			end
			if B then B() end
		end,
	})
end
function m.place_end()
local x = m.PLACE.scene
	m.PLACE.scene, m.PLACE.on, m.PLACE.code = nil, false, nil
	if x then x:stop() end
end



function m.pad_press(x)return v(x) and a.device() == "pad" end
function m.leave_now()return a.key_just(_ZS[11]) or m.pad_press("B") end



m.MOVES = { _ZS[12], _ZS[13], _ZS[14], _ZS[15], _ZS[16], _ZS[17], _ZS[18], _ZS[19], _ZS[20] }
m.ON_ARROWS = { _ZS[21], _ZS[22], _ZS[23], _ZS[24] }
function m.arrow_down()
for x = 0x25, 0x28 do if vise.input.is_key_down(x) == true then return true end end
	return false
end
function m.hold_still(x)
local function y(z)m.gar_call(_ZS[25], _ZS[26], 0, q(z), true) end
	local z = x == true and m.arrow_down()
	if x ~= true or z or a.device() == "pad" then for A, B in m.MOVES do y(B) end end
	if z then for A, B in m.ON_ARROWS do y(B) end end
	for A, B in { _ZS[27], _ZS[28], _ZS[29], _ZS[30], _ZS[31], _ZS[32], _ZS[33] } do
		y(B)
	end
end

m.HURT = { ped = nil, health = nil, armour = nil }
function m.was_hurt(x)
local y = m.HURT
	local z, A = pcall(vise.native.call, _ZS[34], _ZS[35], x)
	local B, C = pcall(vise.native.call, _ZS[36], _ZS[37], x)
	A = z and type(A) == _ZS[38] and A or nil
	C = B and type(C) == _ZS[38] and C or nil
	local D = nil
	if y.ped == x then
		if A and y.health and A < y.health then D = string.format(_ZS[39], y.health, A)
		elseif C and y.armour and C < y.armour - 0.01 then D = string.format(_ZS[40], y.armour, C) end
	end
	y.ped, y.health, y.armour = x, A, C
	return D ~= nil, D
end
function m.gun_away(x)
local y = s(l.GET_SELECTED_WEAPON, x)
	m.game_gun = type(y) == _ZS[38] and y ~= 0 and y ~= 0xA2719263 and y or nil
end
function m.gun_back(x)
if m.game_gun then s(l.SET_CURRENT_WEAPON, x, m.game_gun, true, 0, false, false, 0) end
	m.game_gun = nil
end
m.TRY = {}
do
	local x, y = pcall(vise.storage.get, _ZS[41])
	if x and type(y) == "table" then
		for z, A in y do if type(z) == _ZS[42] and type(A) == "table" and type(A.n) == _ZS[38] and type(A.x) == _ZS[38] then m.TRY[z] = A end end
	end
end
function m.try_save()pcall(vise.storage.set, _ZS[41], m.TRY) end
function m.try_at(x)
if not x.key then x.key = "test" m.TRY.test = nil end
	local y = m.TRY[x.key]
	if not y then y = { n = 0, x = x.x, y = x.y, z = x.z } m.TRY[x.key] = y end
	return y
end
function m.try_lost(x)
local y = m.try_at(x)
	y.n += 1
	y.left = nil
	if x.key == "test" and y.n >= 3 then m.TRY.test = nil return 3 end
	m.try_save()
	return y.n
end
function m.try_won(x)m.TRY[x.key] = nil m.try_save() end
function m.try_left(x, y)
m.try_at(x).left = math.max(y, 3.0)
	m.try_save()
end
function m.try_locked(x)
local y = m.TRY[x]
	return y ~= nil and y.n >= 3
end
function m.try_far(x, y, z)
for A, B in table.clone(m.TRY) do
		if p(x, y, z, B.x, B.y, B.z) > i.leave_radius * 2 then
			if B.n >= 3 then r(_ZS[43] .. A .. _ZS[44]) end
			m.TRY[A] = nil
			m.try_save()
		end
	end
end

local x = { pc = 1.3, server = 1.4, roof = 1.4 }
function m.puzzle_near(y)
return math.clamp(tonumber(i[_ZS[45] .. y .. _ZS[46]]) or x[y], 0.5, 5.0)
end
function m.puzzle_far(y)
return math.clamp(tonumber(i.puzzle_leave_radius) or 2.5, m.puzzle_near(y) + 0.5, 10.0)
end
m.CODE = { on = false, lost = 0, cols = 5, rows = 6, time = 60.0 }

function f.SLOW.code_music(y)
local z = m.CODE
	e.puzzle(z.on and not z.outro and not f.SLOW.paused, y)
end
function m.code_pair(y)
for z = 1, 50 do
		local A = math.random(0, 99)
		local B = true
		for C, D in y do if D == A then B = false end end
		if B then return A end
	end
	return 0
end
function m.code_free()
local y = m.CODE
	for z = 1, 200 do
		local A = math.random(#y.cell)
		if not y.part[A] and A ~= y.at_i then return A end
	end
	return 1
end
function m.code_new()
local y = m.CODE
	y.cols = math.clamp(math.floor(tonumber(i.puzzle_lanes) or 5), 4, 8)
	y.code, y.got, y.cell, y.part, y.new, y.life = {}, {}, {}, {}, {}, {}
	for z = 1, 4 do y.code[z] = m.code_pair(y.code) end
	for z = 1, y.cols * y.rows do y.cell[z], y.new[z] = m.code_pair(y.code), 0.0 end
	y.at_i = (math.floor(y.rows / 2) - 1) * y.cols + math.ceil(y.cols / 2)
	for z = 1, 4 do
		local A = m.code_free()
		y.cell[A], y.part[A], y.life[z] = y.code[z], z, 3.0 + z * 0.9
	end
	y.left, y.mix, y.state, y.t, y.bad = y.time, 0.5, "play", 0.0, 0.0
end
function m.code_start(y, z, A, B)
local C = m.CODE
	m.code_new()
	C.fail, C.alarm = B, nil
	local D = m.try_at(z)
	C.lost, C.left = D.n, D.left or C.time
	m.gun_away(y)
	C.on, C.at, C.done, C.wait, C.hold = true, z, A, 0.25, {}
	C.intro_len = math.clamp(tonumber(i.puzzle_glitch_seconds) or 0.9, 0.0, 5.0)
	C.intro, C.outro = C.intro_len, nil
	C.walks = a.move_watch(g.clock)
	C.posed = m.PLACE.scene ~= nil
	s(l.SET_CURRENT_WEAPON, y, 0xA2719263, true, 0, false, false, 0)
	r(_ZS[47] .. C.lost)
end
function m.code_stop(y)
local z = m.CODE
	if not z.on then return end
	z.on, z.outro = false, nil
	if z.state == "play" then m.try_left(z.at, z.left) end
	m.place_end()
	m.gun_back(y)
end

function m.code_cancel(y)
local z = m.CODE
	if z.outro then return end
	e.puzzle_cancel()
	z.outro_len = math.clamp(tonumber(i.puzzle_glitch_out_seconds) or 0.5, 0.0, 3.0)
	if z.outro_len <= 0 then m.code_stop(y) return end
	z.outro = z.outro_len
	if z.intro > 0 then z.outro = z.outro_len * math.clamp(1 - z.intro / z.intro_len, 0.1, 1) end
	z.intro = 0.0
end
function m.code_press()
local y = m.CODE
	local z = y.part[y.at_i]
	if z and not y.got[z] then
		y.got[z] = y.at_i
		for A = 1, 4 do if not y.got[A] then return end end
		y.state, y.t = "win", 2.0
		j.n = 0
		r(string.format(_ZS[48], y.left, y.lost))
	elseif not z then
		y.left = math.max(0, y.left - 4)
		y.bad = 0.4
		e.error()
	end
end
function m.code_lost(y)
local z = m.CODE
	z.lost = m.try_lost(z.at)
	z.state, z.t = "lost", 2.4
	j.n = 0
	r(_ZS[49] .. z.lost .. " of 3")
	if z.lost < 3 then return end
	z.alarm = true
	if z.fail then z.fail() return end
	do
		s(l.SET_WANTED, y, i.wanted_on_alarm)
		c.show(_ZS[50])
	end
end
function m.code_field(y)
local z = m.CODE
	for A = 1, #z.new do z.new[A] = math.max(0, z.new[A] - y) end
	z.mix -= y
	if z.mix <= 0 then
		z.mix = 0.45
		for A = 1, math.max(4, math.floor(#z.cell * 0.19 + 0.5)) do
			local B = m.code_free()
			z.cell[B], z.new[B] = m.code_pair(z.code), 0.25
		end
	end
	for A = 1, 4 do
		if not z.got[A] then
			z.life[A] -= y
			if z.life[A] <= 0 then
				z.life[A] = 4.5 + math.random() * 1.5
				for B, C in z.part do
					if C == A then
						z.part[B] = nil
						z.cell[B], z.new[B] = m.code_pair(z.code), 0.25
						break
					end
				end
				local B = m.code_free()
				z.cell[B], z.part[B], z.new[B] = z.code[A], A, 0.25
			end
		end
	end
end
function m.code_tick(y, z, A, B, C)
local D = m.CODE
	local E = m.PLACE.on and m.PLACE.code == true
	if not D.on and not E then m.HURT.ped = nil return end

	local F, G = m.was_hurt(y)
	if F then
		j.n = 0
		r(_ZS[51] .. tostring(G) .. _ZS[52])
		if m.PLACE.scene then m.PLACE.scene.blend = 0.12 end
		m.HURT.ped = nil
		if not D.on then m.place_end() return end
		local H, I = D.state == "win", D.done
		D.alarm = nil
		m.code_stop(y)
		if H then
			m.try_won(D.at)
			if I then I() end
		end
		return
	end
	if not D.on then return end
	o.t = math.max(o.t, 1.0)
	local H = math.sqrt((z - D.at.x) ^ 2 + (A - D.at.y) ^ 2)
	if k.on or H > 12.0 or math.abs(B - D.at.z) > 2.0 then m.code_stop(y) return end
	if H > m.puzzle_far("pc") and not D.outro then m.code_cancel(y) end
	if not D.on then return end
	m.hold_still(true)

	local I = m.PLACE.scene
	if not D.outro and (a.device() ~= "pad" and not m.arrow_down() and D.walks() or I and I.state == "over" or D.posed and not I) then
		r(_ZS[53])
		m.code_cancel(y)
		if not D.on then return end
		m.place_end()
	end
	if D.outro then
		D.outro -= C
		if D.outro <= 0 then m.code_stop(y) end
		return
	end
	if D.intro > 0 then
		D.intro -= C
		if m.leave_now() then m.code_cancel(y) end
		return
	end
	if D.wait > 0 then D.wait -= C return end
	if D.state ~= "play" then
		D.t -= C
		if D.t > 0 then return end
		if D.state == "win" then
			local J = D.done
			m.code_stop(y)
			m.try_won(D.at)
			if J then J() end
		elseif D.alarm then
			D.alarm = nil
			m.code_stop(y)
		else
			m.code_new()
		end
		return
	end
	local function J(K, L)return vise.input.just_pressed(K) == true or (L ~= nil and m.pad_press(L)) end
	if m.leave_now() then m.code_cancel(y) return end
	D.bad = math.max(0, D.bad - C)
	m.code_field(C)
	local K, L = (D.at_i - 1) % D.cols, math.floor((D.at_i - 1) / D.cols)
	local M, N, O, P = m.nav(D, C, 0.08, true)
	if O then K = (K - 1) % D.cols end
	if P then K = (K + 1) % D.cols end
	if M then L = (L - 1) % D.rows end
	if N then L = (L + 1) % D.rows end
	local Q = L * D.cols + K + 1
	if Q ~= D.at_i then e.puzzle_move() end
	D.at_i = Q
	if J("ENTER", "A") then m.code_press() end
	if D.state ~= "play" then return end
	D.left -= C
	if D.left <= 0 then D.left = 0 m.code_lost(y) end
end



function m.glitch(y, z, A, B, C, D)
local E = math.floor(z * (m.CODE.outro and m.CODE.outro_len or m.CODE.intro_len) * 20)
	local function F(G)
local H = math.sin(G * 12.9898 + E * 78.233) * 43758.5453
		return H - math.floor(H)
	end
	local G = math.clamp(z / 0.22, 0.012, 1)
	G = G * G * (3 - 2 * G)
	local H, I = B + D / 2 - D / 2 * G, B + D / 2 + D / 2 * G
	local J = (1 - math.clamp((z - 0.15) / 0.85, 0, 1)) ^ 1.3
	local K = 40
	local function L(M)
local N = math.floor((M - B) / K)
		return F(N) < 0.15 + 0.5 * J and (F(N + 50) - 0.5) * 200 * J or 0
	end
	local M = _ZS[54]
	local N = { width = y.width }
	function N.rect(O, P, Q, R, S)
local T = P
		while T < P + R do
			local U = math.min(P + R, B + (math.floor((T - B) / K) + 1) * K)
			local V, W = math.max(T, H), math.min(U, I)
			if W > V then y.rect(O + L(T + 0.5), V, Q, W - V, S) end
			T = U
		end
	end

	function N.number(O, P)
local Q = 0.55 + 0.4 * ((math.sin(O * 91.7) * 43758.5) % 1)
		if z >= Q then return P, 0.0 end
		return string.format("%02d", math.floor(F(O * 3 + 700) * 100) % 100), (F(O * 5 + 900) - 0.5) * 14 * math.max(J, 0.25)
	end
	function N.text(O, P, Q, R)
if Q < H or Q + R.size * 0.7 > I then return end
		local S = {}
		for T = 1, #O do
			local U = string.sub(O, T, T)
			if string.byte(U) < 128 and U ~= " " and F(T * 7 + P + Q * 3) < J * 0.8 then
				local V = math.floor(F(T * 13 + P * 5 + Q) * 16) % 16 + 1
				U = string.sub(M, V, V)
			end
			S[T] = U
		end
		local T, U = table.concat(S), P + L(Q)
		local V = 9 * J
		if V > 0.8 and R.size > 27 and (Q < B + 160 or F(P + Q) < 0.2) then
			local W = table.clone(R)
			W.color = { 255, 40, 70, 0.65 }
			y.text(T, U - V, Q, W)
			W.color = { 40, 220, 255, 0.65 }
			y.text(T, U + V, Q, W)
		end
		y.text(T, U, Q, R)
	end

	function N.over()
for O = 1, math.floor(16 * J) do
			local P = B + F(O + 200) * D
			local Q = 2 + F(O + 300) * 9
			local R = 20 + F(O + 400) * 180
			local S = A + F(O + 500) * (C - R)
			local T = O % 3 == 0 and { 255, 40, 70, 0.55 } or O % 3 == 1 and { 40, 220, 255, 0.55 } or { 240, 244, 248, 0.35 }
			if P > H and P + Q < I then y.rect(S, P, R, Q, T) end
		end
		if z < 0.3 then
			local O = 1 - z / 0.3
			y.rect(A - 20 * O, H - 2, C + 40 * O, 3, { 170, 240, 248, O })
			y.rect(A - 20 * O, I - 1, C + 40 * O, 3, { 170, 240, 248, O })
		end
	end
	return N
end
function m.code_draw(y)
local z = m.CODE
	if not z.on or not z.code then return end
	local A, B = 85, 58
	local C, D = math.max(560, z.cols * A + 80), 640
	local E, F = y.width() / 2 - C / 2, 1080 / 2 - D / 2
	local G = nil
	if z.outro or (z.intro or 0) > 0 then
		G = m.glitch(y, math.clamp(z.outro and z.outro / z.outro_len or 1 - z.intro / z.intro_len, 0, 1), E, F, C, D)
		y = G
	end
	local H, I, J, K = { 46, 160, 84, 1 }, { 240, 244, 248, 1 }, { 120, 134, 150, 1 }, { 206, 58, 54, 1 }
	local L = { 90, 200, 210, 1 }
	local function M(N, O, P, Q, R, S, T)
y.text(n.t(N), O, P, { size = Q / 0.7, face = T or _ZS[9], capline = true, color = R, align = S or "left" })
	end
	y.rect(E, F, C, D, { 9, 14, 22, 0.94 })
	y.rect(E, F, C, 4, L)
	M(_ZS[55], E + 40, F + 30, 20, I)
	for N = 1, 3 do y.rect(E + C - 40 - (4 - N) * 34 + 8, F + 36, 26, 8, (z.alarm or N <= z.lost) and K or { 62, 68, 80, 1 }) end
	for N = 1, 4 do
		local O = E + C / 2 - 230 + (N - 1) * 120
		y.rect(O, F + 76, 100, 62, z.got[N] and H or { 30, 42, 58, 1 })
		local P, Q = string.format("%02d", z.code[N]), 0.0
		if G then P, Q = G.number(N + 100, P) end
		M(P, O + 50 + Q, F + 93, 28, I, _ZS[7], "heavy")
	end
	local N = math.clamp(z.left / z.time, 0, 1)
	y.rect(E + 40, F + 156, C - 80, 8, { 36, 44, 56, 1 })
	if N > 0 then y.rect(E + 40, F + 156, (C - 80) * N, 8, (z.bad > 0 or N < 0.25) and K or L) end
	if z.state ~= "play" then
		local O = z.state == "win"
		M(O and _ZS[56] or z.alarm and _ZS[57] or _ZS[58], E + C / 2, F + 340, 34, O and { 90, 220, 130, 1 } or K, _ZS[7])
		if not O and not z.alarm then M(_ZS[59], E + C / 2, F + 396, 14, J, _ZS[7]) end
		return
	end
	local O = E + C / 2 - z.cols * A / 2
	for P, Q in z.cell do
		local R, S = (P - 1) % z.cols, math.floor((P - 1) / z.cols)
		local T, U = O + R * A, F + 190 + S * B
		local V = z.part[P]
		local W = V and z.got[V] == P
		if W then y.rect(T + 4, U + 4, A - 8, B - 8, H) end
		if P == z.at_i then
			local X = z.bad > 0 and K or I
			y.rect(T + 2, U + 2, A - 4, 3, X)
			y.rect(T + 2, U + B - 5, A - 4, 3, X)
			y.rect(T + 2, U + 2, 3, B - 4, X)
			y.rect(T + A - 5, U + 2, 3, B - 4, X)
		end
		local X, Y = string.format("%02d", Q), 0.0
		if G then X, Y = G.number(P, X) end
		M(X, T + A / 2 + Y, U + B / 2 - 10, 20, (W or P == z.at_i) and I or z.new[P] > 0 and L or J, _ZS[7], "heavy")
	end
	if G then G.over() return end
	m.hints(y, E + C / 2, F + D - 60, { { key = _ZS[60], pad = "DPAD", text = b.code_move }, { key = "ENTER", pad = "A", text = b.code_lock }, { key = _ZS[11], pad = "B", text = b.leave } })
end
m.WIRE = { on = false, hits = 0 }
m.WIRE_CLIP = _ZS[61]
function m.wire_new()
local y = m.WIRE
	y.w, y.sel, y.flash, y.state, y.t = {}, 1, 0.0, "play", 0.0
	local z = { 1, 2, 3, 4, 5 }
	for A = 1, 5 do
		y.w[A] = { cut = false, live = true, t = 0.6 + math.random() * 1.6, old = 0.0, to = table.remove(z, math.random(#z)), run = math.random() }
	end
end
function m.wire_start(y, z, A)
local B = m.WIRE
	if not B.w or B.state ~= "play" then m.wire_new() end
	B.on, B.at, B.done, B.wait = true, z, A, 0.25
	s(l.SET_CURRENT_WEAPON, y, 0xA2719263, true, 0, false, false, 0)
	local C = m.try_at(z)
	B.hits = C.n
	r(_ZS[62] .. B.hits)
end
function m.wire_stop(y)
local z = m.WIRE
	if not z.on then return end
	z.on = false
	m.place_end()
end
function m.wire_cut(y)
local z = m.WIRE
	local A = z.w[z.sel]
	if A.cut then return end
	local B = 0
	if not A.live or A.old > 0 then
		A.cut = true
		for C, D in z.w do if not D.cut then B += 1 end end
		if B == 0 then
			z.state, z.t = "win", 1.6
			j.n = 0
			r(_ZS[63] .. z.hits)
			return
		end
		for C = 1, 5 do
			if not z.w[z.sel].cut then break end
			z.sel = z.sel % 5 + 1
		end
		return
	end
	z.hits = m.try_lost(z.at)
	z.flash = 0.5
	if z.hits < 3 then return end
	z.state, z.t = "lost", 2.4
	j.n = 0
	r(_ZS[64])
	s(l.SET_WANTED, y, i.wanted_on_alarm)
	c.show(_ZS[50])
end
function m.wire_tick(y, z, A, B, C)
local D = m.WIRE
	if not D.on then return end
	o.t = math.max(o.t, 1.0)
	if k.on or math.sqrt((z - D.at.x) ^ 2 + (A - D.at.y) ^ 2) > m.puzzle_far("roof") or math.abs(B - D.at.z) > 2.0 then m.wire_stop(y) return end
	m.hold_still()
	if D.wait > 0 then D.wait -= C return end
	if D.state ~= "play" then
		D.t -= C
		if D.t > 0 then return end
		local E = D.state == "win"
		local F = D.done
		m.wire_stop(y)
		D.w = nil
		if E then m.try_won(D.at) end
		if E and F then F() end
		return
	end
	local E = 0
	for F, G in D.w do if G.cut then E += 1 end end
	for F, G in D.w do
		if not G.cut then
			G.t -= C
			G.old = math.max(0, G.old - C)
			G.run = (G.run + C * 0.9) % 1
			if G.t <= 0 then
				G.live = not G.live
				G.old = G.live and 0.07 or 0.0
				G.t = G.live and (0.9 + math.random() * 1.2) or (1.15 - E * 0.1)
			end
		end
	end
	D.flash = math.max(0, D.flash - C)
	local function F(G, H)return vise.input.just_pressed(G) == true or (H ~= nil and m.pad_press(H)) end
	if m.leave_now() then m.wire_stop(y) return end
	local G, H = m.nav(D, C, 0.16)
	if G then D.sel = (D.sel - 2) % 5 + 1 end
	if H then D.sel = D.sel % 5 + 1 end
	if D.flash <= 0 and (F("ENTER", "A") or F("SPACE")) then m.wire_cut(y) end
end
m.WIRE_COL = { { 214, 72, 64 }, { 70, 130, 220 }, { 226, 186, 60 }, { 220, 224, 230 }, { 178, 96, 200 } }
function m.wire_draw(y)
local z = m.WIRE
	if not z.on or not z.w then return end
	local A, B = 760, 560
	local C, D = y.width() / 2 - A / 2, 1080 / 2 - B / 2
	local E, F, G, H = { 240, 244, 248, 1 }, { 70, 220, 120, 1 }, { 226, 58, 52, 1 }, { 58, 64, 74, 1 }
	local function I(J, K, L, M, N, O)
y.text(n.t(J), K, L, { size = M / 0.7, face = _ZS[9], capline = true, color = N, align = O or "left" })
	end
	y.rect(C, D, A, B, { 30, 33, 38, 0.96 })
	y.rect(C + 14, D + 14, A - 28, B - 28, { 14, 16, 20, 1 })
	if z.flash > 0 then y.rect(C + 14, D + 14, A - 28, B - 28, { 255, 120, 90, z.flash * 0.7 }) end
	I(_ZS[65], C + 40, D + 38, 20, E)
	for J = 1, 3 do y.rect(C + A - 40 - (4 - J) * 34 + 8, D + 44, 26, 8, J <= z.hits and G or H) end
	if z.state ~= "play" then
		local J = z.state == "win"
		I(J and _ZS[66] or _ZS[67], C + A / 2, D + 260, 34, J and F or G, _ZS[7])
		return
	end
	local J, K = math.floor(C + 116), math.floor(C + A - 60)
	local function L(M)return math.floor(D + 112 + (M - 1) * 74) end
	local M = { 3, 1, 4, 2, 5 }
	for N = 1, 2 do
	for O, P in z.w do
		local Q = O == z.sel
		if (N == 2) ~= Q then continue end
		local R = m.WIRE_COL[O]
		local S, T = L(O), L(P.to) + 30
		local U = J + 180 + M[O] * 50
		local V = P.cut and 0.4 or Q and 1 or 0.75
		local W = { math.floor(R[1] * V), math.floor(R[2] * V), math.floor(R[3] * V), 1 }
		local X = Q and not P.cut and 12 or 8
		local Y, Z = math.min(S, T), math.max(S, T)
		if P.cut then
			y.rect(J, S - X / 2, 70, X, W)
			y.rect(J + 110, S - X / 2, U - J - 110, X, W)
		else
			y.rect(J, S - X / 2, U - J, X, W)
		end
		y.rect(U - X / 2, Y - X / 2, X, Z - Y + X, W)
		y.rect(U, T - X / 2, K - U, X, W)
		if P.live and not P.cut then
			local _, aa, ab = U - J, Z - Y, K - U
			local ac = P.run * (_ + aa + ab)
			local ad, ae = J + ac, S
			if ac > _ + aa then ad, ae = U + (ac - _ - aa), T
			elseif ac > _ then ad, ae = U, S + (T > S and 1 or -1) * (ac - _) end
			y.rect(math.floor(ad) - 7, math.floor(ae) - 7, 14, 14, { 255, 255, 235, 1 })
		end
		y.rect(K, T - 10, 14, 20, H)
		y.shape(_ZS[8], C + 62, S - 17, 34, 34, P.cut and H or P.live and G or F)
		if Q then
			y.rect(C + 34, S - 26, 5, 52, E)
			if not P.cut then y.rect(J + 88, S - 20, 4, 40, E) end
		end
	end
	end
	m.hints(y, C + A / 2, D + B - 64, { { key = "W / S", pad = "DPAD", text = b.wire_pick }, { key = "ENTER", pad = "A", text = b.wire_cut }, { key = _ZS[11], pad = "B", text = b.leave } })
end
m.MIR = { on = false, cols = 9, rows = 6, time = 60.0, tries = 0 }
m.MIR_DIR = { { 1, 0 }, { 0, 1 }, { -1, 0 }, { 0, -1 } }
function m.mir_turn(aa, ab)
if ab == 1 then return ({ 4, 3, 2, 1 })[aa] end
	return ({ 2, 1, 4, 3 })[aa]
end
function m.mir_trace()
local aa = m.MIR
	local ab, ac, ad = 1, aa.inrow, 1
	local ae, y = { { 0, ac } }, {}
	for z = 1, 200 do
		if ab < 1 or ab > aa.cols or ac < 1 or ac > aa.rows then
			ae[#ae + 1] = { ab, ac }
			return ae, ab == aa.out[1] and ac == aa.out[2]
		end
		local A = aa.grid[(ac - 1) * aa.cols + ab]
		if A then
			local B = ((ac - 1) * aa.cols + ab) * 8 + ad
			if y[B] then return ae, false end
			y[B] = true
			ae[#ae + 1] = { ab, ac }
			ad = m.mir_turn(ad, A)
		end
		ab, ac = ab + m.MIR_DIR[ad][1], ac + m.MIR_DIR[ad][2]
	end
	return ae, false
end
function m.mir_step(aa, ab, ac)
local ad = m.MIR
	local ae, y = nil, 1e9
	for z, A in ad.list do
		local B = (A[1] - aa[1]) * ab + (A[2] - aa[2]) * ac
		local C = math.abs((A[1] - aa[1]) * ac) + math.abs((A[2] - aa[2]) * ab)
		if B > 0 and B + C * 2.2 < y then ae, y = A, B + C * 2.2 end
	end
	return ae
end
function m.mir_easy()
local aa = m.MIR
	local ab = {}
	for ac in aa.grid do ab[#ab + 1] = ac end
	local ac = false
	for ad = 1, #ab do
		aa.grid[ab[ad] ] = 3 - aa.grid[ab[ad] ]
		for ae = ad, #ab do
			if ae > ad then aa.grid[ab[ae] ] = 3 - aa.grid[ab[ae] ] end
			local y, z = m.mir_trace()
			if ae > ad then aa.grid[ab[ae] ] = 3 - aa.grid[ab[ae] ] end
			if z then ac = true break end
		end
		aa.grid[ab[ad] ] = 3 - aa.grid[ab[ad] ]
		if ac then return true end
	end
	return false
end
function m.mir_try(aa)
local ab = m.MIR
	ab.inrow = math.random(1, ab.rows)
	local ac, ad = {}, {}
	local ae, y, z = 1, ab.inrow, 1
	local function A(B, C)return (C - 1) * ab.cols + B end
	for B = 1, aa do
		local C = math.random(1, 4)
		for D = 1, C do
			if ad[A(ae, y)] then return false end
			ac[A(ae, y)] = true
			ae, y = ae + m.MIR_DIR[z][1], y + m.MIR_DIR[z][2]
			if ae < 1 or ae > ab.cols or y < 1 or y > ab.rows then return false end
		end
		if ac[A(ae, y)] or ad[A(ae, y)] then return false end
		local D = math.random(1, 2)
		ad[A(ae, y)] = D
		z = m.mir_turn(z, D)
		ae, y = ae + m.MIR_DIR[z][1], y + m.MIR_DIR[z][2]
		if B < aa and (ae < 1 or ae > ab.cols or y < 1 or y > ab.rows) then return false end
	end
	while ae >= 1 and ae <= ab.cols and y >= 1 and y <= ab.rows do
		if ad[A(ae, y)] then return false end
		ac[A(ae, y)] = true
		ae, y = ae + m.MIR_DIR[z][1], y + m.MIR_DIR[z][2]
	end
	if ae < 1 then return false end
	ab.out, ab.grid = { ae, y }, ad
	local B = 0
	for C = 1, 60 do
		local D = math.random(ab.cols * ab.rows)
		if B < 4 and not ad[D] and not ac[D] then ad[D] = math.random(1, 2) B += 1 end
	end
	ab.list = {}
	for C in ad do ab.list[#ab.list + 1] = { (C - 1) % ab.cols + 1, math.floor((C - 1) / ab.cols) + 1 } end
	local C, D = m.mir_trace()
	if not D or #C < aa + 2 then return false end
	local E, F = { [1] = true }, { 1 }
	while #F > 0 do
		local G = ab.list[table.remove(F)]
		for H, I in m.MIR_DIR do
			local J = m.mir_step(G, I[1], I[2])
			if J then
				local K = table.find(ab.list, J)
				if K and not E[K] then E[K] = true F[#F + 1] = K end
			end
		end
	end
	for G in ab.list do if not E[G] then return false end end
	for G = 1, 20 do
		local H = 0
		for I, J in ad do
			local K = math.random(1, 2)
			if K ~= J and not ac[I] then H += 1 end
			ad[I] = K
		end
		local I, J = m.mir_trace()
		if not J and H >= 3 and not m.mir_easy() then return true end
	end
	return false
end


function m.mir_new()
local aa = m.MIR
	aa.grid, aa.list, aa.sel, aa.out = nil, nil, nil, nil
	aa.tries, aa.left, aa.state, aa.t = 0, aa.time, _ZS[68], 0.0
end
function m.mir_fallback()
local aa = m.MIR



	aa.inrow, aa.out = 3, { aa.cols + 1, 5 }
	aa.grid = {
		[(3 - 1) * aa.cols + 3] = 2,
		[(5 - 1) * aa.cols + 3] = 2,
		[(1 - 1) * aa.cols + 6] = 1,
		[(2 - 1) * aa.cols + 8] = 2,
		[(6 - 1) * aa.cols + 2] = 1,
		[(6 - 1) * aa.cols + 7] = 2,
	}
	aa.list = {}
	for ab in aa.grid do aa.list[#aa.list + 1] = { (ab - 1) % aa.cols + 1, math.floor((ab - 1) / aa.cols) + 1 } end
	table.sort(aa.list, function(ab, ac) return (ab[2] - 1) * aa.cols + ab[1] < (ac[2] - 1) * aa.cols + ac[1] end)
end
function m.mir_start(aa, ab, ac)
local ad = m.MIR
	m.mir_new()
	m.gun_away(aa)
	local ae = m.try_at(ab)
	ad.lost, ad.left = ae.n, ae.left or ad.time
	ad.on, ad.at, ad.done, ad.wait = true, ab, ac, 0.25
	s(l.SET_CURRENT_WEAPON, aa, 0xA2719263, true, 0, false, false, 0)
	r(_ZS[69])
end
function m.mir_stop(aa)
local ab = m.MIR
	if not ab.on then return end
	ab.on = false
	if ab.state == "play" then m.try_left(ab.at, ab.left) end
	m.place_end()
	m.gun_back(aa)
end
function m.mir_tick(aa, ab, ac, ad, ae)
local y = m.MIR
	if not y.on then return end
	o.t = math.max(o.t, 1.0)
	if k.on or math.sqrt((ab - y.at.x) ^ 2 + (ac - y.at.y) ^ 2) > m.puzzle_far(_ZS[70]) or math.abs(ad - y.at.z) > 2.0 then m.mir_stop(aa) return end
	if y.state == _ZS[68] then
		if m.leave_now() then m.mir_stop(aa) return end
		local z = false


		for A = 1, 2 do
			y.tries += 1
			if m.mir_try(6) then z = true break end
			if y.tries >= 48 then
				m.mir_fallback()
				z = true
				r(_ZS[71])
				break
			end
		end
		if z then
			y.sel, y.left, y.state, y.t = y.list[1], y.time, "play", 0.0
			local A = m.mir_trace()
			for B, C in y.list do if A[2] and C[1] == A[2][1] and C[2] == A[2][2] then y.sel = C end end
			r(_ZS[72] .. y.tries .. _ZS[73])
		end
		return
	end
	m.hold_still()
	if y.wait > 0 then y.wait -= ae return end
	if y.state ~= "play" then
		y.t -= ae
		if y.t > 0 then return end
		local z, A = y.state == "win", y.done
		m.mir_stop(aa)
		if z then m.try_won(y.at) end
		if z and A then A() end
		return
	end
	local function z(A, B)return vise.input.just_pressed(A) == true or (B ~= nil and m.pad_press(B)) end
	if m.leave_now() then m.mir_stop(aa) return end
	local A = nil
	local B, C, D, E = m.nav(y, ae, 0.18)
	if B then A = m.mir_step(y.sel, 0, -1) end
	if C then A = m.mir_step(y.sel, 0, 1) end
	if D then A = m.mir_step(y.sel, -1, 0) end
	if E then A = m.mir_step(y.sel, 1, 0) end
	y.sel = A or y.sel
	if z("ENTER", "A") or z("SPACE") then
		local F = (y.sel[2] - 1) * y.cols + y.sel[1]
		y.grid[F] = 3 - y.grid[F]
		local G, H = m.mir_trace()
		if H then
			y.state, y.t = "win", 1.8
			j.n = 0
			r(string.format(_ZS[74], y.left))
			return
		end
	end
	y.left -= ae
	if y.left <= 0 then
		y.left, y.state, y.t = 0, "lost", 2.2
		j.n = 0
		y.lost = m.try_lost(y.at)
		r(_ZS[75] .. y.lost .. " of 3")
	end
end



local aa = { fill = nil , zone = nil , next = 1, wait = 0.0, phase = 0.0 }
local ab = {
	{ key = "fill", file = _ZS[76], name = _ZS[77] },
	{ key = "zone", file = _ZS[78], name = _ZS[79] },
}
local ac = { 0, 0, 0, 1 }
local ad = { 0, 0, 0, 0 }
local function ae(y, z, A, B, C, D, E, F, G, H, I)
if G < 1 then return end
	local J = (D * 2 + E) * F + (G - 1)
	local K, L = ((J % 16) * 128 + 2) / 2048, ((J // 16) * 128 + 2) / 2048
	ac[1], ac[2], ac[3], ac[4] = I[1], I[2], I[3], (I[4] or 1) * H
	ad[1], ad[2], ad[3], ad[4] = K, L, K + 124 / 2048, L + 124 / 2048
	y.image(z, A, B, C, C, ac, ad)
end
local function y(z, A, B, C, D, E, F, G, H)
local I = 32
	for J = 0, 3 do
		local K = J * 0.25
		local L, M = math.max(E, K), math.min(F, K + 0.25)
		if M - L > 1e-4 then
			local N = (M - L) * 4
			local O = N * I
			local P = math.floor(O)
			local Q = O - P
			local R = (J == 2 or J == 3) and B - D or B
			local S = (J == 0 or J == 3) and C - D or C
			ae(z, A, R, S, D, J, (L <= K + 1e-6) and 0 or 1, I, math.min(P, I), H, G)
			if Q > 0.01 and P < I then ae(z, A, R, S, D, J, (L <= K + 1e-6) and 0 or 1, I, P + 1, H * Q, G) end
		end
	end
end
local function z()

local A = m.GRING
	if A and A.fill and A.zone then
		aa.fill, aa.zone = A.fill, A.zone
		aa.next = #ab + 1
		return
	end
	if m.ring_ready then
		pcall(m.ring_ready, 1 / 60)
		return
	end
	if aa.next > #ab then return end
	local B = (vise ).gameui
	if not (B and B.picture_load) then aa.next = #ab + 1 return end
	local C = ab[aa.next]
	local D, E = pcall(B.picture_load, C.file, C.name)
	if D and type(E) == _ZS[42] then
		aa[C.key] = { key = E, name = C.name }
		aa.next += 1
	else
		aa.next += 1
		r(_ZS[80] .. C.file)
	end
end
function m.mir_draw(A)
local B = m.MIR
	if not B.on then return end
	local C = 72
	if B.state == _ZS[68] then
		z()
		aa.phase = (aa.phase + 0.012) % 1
		local D, E = A.width() / 2, 1080 / 2
		local F = math.clamp(B.tries / 48, 0, 1)
		local G, H = 62, 124
		local I = { 242, 242, 246, 1 }
		local J = { 244, 92, 166, 1 }
		local K = { 160, 160, 172, 1 }
		A.shape(_ZS[8], D - 48, E - 48, 96, 96, { 10, 10, 14, 0.78 })
		if aa.fill then
			y(A, aa.fill, D, E, G, 0, 1, { 74, 74, 84, 1 }, 0.92)
			if F > 0 then y(A, aa.fill, D, E, G, 0, F, J, 1) end
		else
			A.shape("ring", D - 54, E - 54, 108, 108, { 74, 74, 84, 1 })
			if F > 0 then A.shape("ring", D - 54, E - 54, 108, 108, J) end
		end
		if aa.zone then
			local L = math.floor(aa.phase * 4) * 0.25
			y(A, aa.zone, D, E, G, L + 0.025, L + 0.105, I, 0.95)
		end
		local L = math.floor(F * 100)
		A.text(tostring(L) .. "%", D, E - 13, { size = 25, face = "heavy", align = _ZS[7], color = I })
		A.text(_ZS[81], D, E + 91, { size = 19, face = _ZS[9], align = _ZS[7], capline = true, color = I })
		A.text(_ZS[82], D, E + 119, { size = 13, face = _ZS[9], align = _ZS[7], capline = true, color = K })
		A.text(_ZS[83], D, E + 151, { size = 12, face = _ZS[9], align = _ZS[7], color = K })
		return
	end
	if not B.grid then return end
	local D, E = C * B.cols + 190, C * B.rows + 190
	local F, G = math.floor(A.width() / 2 - D / 2), math.floor(1080 / 2 - E / 2)
	local H, I, J, K = { 240, 244, 248, 1 }, { 70, 220, 120, 1 }, { 226, 58, 52, 1 }, { 90, 200, 210, 1 }
	local function L(M, N, O, P, Q, R)
A.text(n.t(M), N, O, { size = P / 0.7, face = _ZS[9], capline = true, color = Q, align = R or "left" })
	end
	A.rect(F, G, D, E, { 9, 14, 22, 0.95 })
	A.rect(F, G, D, 4, K)
	L(_ZS[84], F + 40, G + 28, 20, H)
	for M = 1, 3 do A.rect(F + D - 40 - (4 - M) * 34 + 8, G + 34, 26, 8, M <= (B.lost or 0) and J or { 62, 68, 80, 1 }) end
	local M = math.clamp(B.left / B.time, 0, 1)
	A.rect(F + 40, G + 66, D - 80, 8, { 36, 44, 56, 1 })
	if M > 0 then A.rect(F + 40, G + 66, math.floor((D - 80) * M), 8, M < 0.25 and J or K) end
	local N, O = F + 95, G + 98
	local function P(Q, R)return N + (Q - 1) * C + C / 2, O + (R - 1) * C + C / 2 end
	A.rect(N, O, C * B.cols, C * B.rows, { 16, 23, 34, 1 })
	for Q = 1, B.cols - 1 do A.rect(N + Q * C, O, 1, C * B.rows, { 30, 40, 54, 1 }) end
	for Q = 1, B.rows - 1 do A.rect(N, O + Q * C, C * B.cols, 1, { 30, 40, 54, 1 }) end
	local Q = B.state == "win"
	local R, S = P(B.sel[1], B.sel[2])
	A.rect(R - 33, S - 33, 66, 66, { 40, 58, 78, 1 })
	A.rect(R - 33, S + 30, 66, 4, K)
	local T = m.mir_trace()
	for U = 1, 2 do
		local V = U == 1 and 10 or 4
		local W = Q and (U == 1 and { 24, 110, 62, 1 } or { 150, 255, 190, 1 }) or (U == 1 and { 130, 26, 30, 1 } or { 255, 120, 110, 1 })
		for X = 1, #T - 1 do
			local Y, Z = P(T[X][1], T[X][2])
			local _, af = P(T[X + 1][1], T[X + 1][2])
			Y, _ = math.clamp(Y, N - 26, N + C * B.cols + 26), math.clamp(_, N - 26, N + C * B.cols + 26)
			Z, af = math.clamp(Z, O - 14, O + C * B.rows + 14), math.clamp(af, O - 14, O + C * B.rows + 14)
			A.rect(math.min(Y, _) - V / 2, math.min(Z, af) - V / 2, math.abs(_ - Y) + V, math.abs(af - Z) + V, W)
		end
	end
	local af, U = P(0, B.inrow)
	A.rect(af - 16, U - 18, 32, 36, { 120, 134, 150, 1 })
	A.rect(af + 16, U - 7, 10, 14, J)
	local V, W = P(B.out[1], B.out[2])
	W = math.clamp(W, O - 16, O + C * B.rows + 16)
	V = math.clamp(V, N, N + C * B.cols + 34)
	A.rect(V - 17, W - 17, 34, 34, Q and I or { 226, 186, 60, 1 })
	A.rect(V - 9, W - 9, 18, 18, { 16, 23, 34, 1 })
	for X, Y in B.grid do
		local Z, _ = P((X - 1) % B.cols + 1, math.floor((X - 1) / B.cols) + 1)
		local ag = (Z == R and _ == S) and { 255, 255, 255, 1 } or { 150, 186, 206, 1 }
		for ah = -4, 4 do A.rect(Z + ah * 5 - 4, _ + (Y == 1 and -ah or ah) * 5 - 4, 8, 8, ag) end
	end
	if Q or B.state == "lost" then
		A.rect(F + 60, G + E / 2 - 44, D - 120, 88, { 9, 14, 22, 0.95 })
		L(Q and _ZS[85] or (B.lost or 0) >= 3 and _ZS[57] or _ZS[86], F + D / 2, G + E / 2 - 16, 32, Q and I or J, _ZS[7])
	end
	m.hints(A, F + D / 2, G + E - 50, { { key = "WASD", pad = "DPAD", text = b.mirror_pick }, { key = "ENTER", pad = "A", text = b.mirror_turn }, { key = _ZS[11], pad = "B", text = b.leave } })
end
end
