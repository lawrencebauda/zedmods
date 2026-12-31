--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]] local _ZS={} do local m={} for i=0,255 do m[string.char(i)]=string.char((i*95+149)%256) end for s in string.gmatch((string.gsub("\199\032\040S0CuS\129\199v\137\129uS\129\199vC\129uS\129\199v\137SuS\129\199vCSu\018\172C\242\1370u\002\164\032\180C0u\161C\172\180\199n\1370u\018C0\180\1290u\134\005\129\172f\199\226u\145\032\180\137\2260\199\2260u\145\032\180\137\226\013f\242\234ucP\161\064c\231u\177\037\212\177v\064\037u\177\037\212\177v\177\134\126\231u\177\037\212\177v\169P\239\161u\177\037\212\177vc\204\142\045\161u\2340\156Sf\180C\145u",".",m)),"([^%z]*)%z") do _ZS[#_ZS+1]=s end end
















require("ZED_Core/ZED_Core")
local a = {}

function a.key_vk(b)
local c, d = pcall(vise.input.is_key_down, b)
	return c and d == true
end
function a.key_name(b)
local c, d = pcall(vise.input.is_down, b)
	return c and d == true
end
function a.key_just(b)
local c, d = pcall(vise.input.just_pressed, b)
	return c and d == true
end

function a.pad_on()
local b, c = pcall(vise.input.pad_connected)
	return b and c == true
end
function a.pad_down(b)
if not a.pad_on() then return false end
	local c, d = pcall(vise.input.pad_is_down, b)
	return c and d == true
end
function a.pad_just(b)
if not a.pad_on() then return false end
	local c, d = pcall(vise.input.pad_just_pressed, b)
	return c and d == true
end
function a.pad_axis(b)
if not a.pad_on() then return 0 end
	local c, d = pcall(vise.input.pad_axis, b)
	return (c and type(d) == _ZS[1]) and d or 0
end
function a.pad_val(b)
if b == "LT" or b == "RT" or b == "L2" or b == "R2" then return math.clamp(a.pad_axis(b), 0, 1) end
	return a.pad_down(b) and 1 or 0
end
a.GLYPH = { LT = _ZS[2], RT = _ZS[3], LB = _ZS[4], RB = _ZS[5], A = "btn_a", B = "btn_b", X = "btn_x", Y = "btn_y" }
a.PS = { A = "Cross", B = _ZS[6], X = _ZS[7], Y = _ZS[8], LB = "L1", RB = "R1", LT = "L2", RT = "R2",
	LS = "L3", RS = "R3", BACK = _ZS[9], START = _ZS[10] }
function a.pad_label(b)
local c, d = pcall((vise.input ).pad_type)
	if c and (d == _ZS[11] or d == _ZS[12]) and a.PS[b] then return a.PS[b] end
	return b
end



a.KEY_NAMES = { "W", "A", "S", "D", "E", "F", "Q", "X", "R", "C", "V", "Z", "G", "T", "P", "I", "J", "K", "L", "1", "2", "3", "4", "5", "SPACE", "SHIFT",
	"CTRL", "ALT", "TAB", _ZS[13], "BACK", "ESC", "UP", "DOWN", "LEFT", "RIGHT", "LMB", "RMB", "MMB" }
local b = { 0x57, 0x41, 0x53, 0x44, 0x45, 0x46, 0x51, 0x58, 0x52, 0x43, 0x56, 0x5A, 0x47, 0x54, 0x50, 0x49, 0x4A, 0x4B, 0x4C, 0x31, 0x32, 0x33, 0x34, 0x35,
	0x20, 0x10, 0x11, 0x12, 0x09, 0x0D, 0x08, 0x1B, 0x26, 0x28, 0x25, 0x27, 0x01, 0x02, 0x04 }
local c = { "A", "B", "X", "Y", "LB", "RB", "LS", "RS", _ZS[14], _ZS[15], _ZS[16], _ZS[17] }
local d = { now = _ZS[18], since_key = 0.0 }
function a.poll(e)
d.since_key += e
	for f, g in ipairs(b) do
		if a.key_vk(g) then
			d.now, d.since_key = _ZS[18], 0.0
			return
		end
	end
	if d.since_key < 0.5 or d.now == "pad" and a.pad_on() then return end
	if not a.pad_on() then
		d.now = _ZS[18]
		return
	end
	for f, g in ipairs(c) do
		if a.pad_down(g) then d.now = "pad" return end
	end
	for f, g in ipairs({ "LX", "LY", "LT", "RT" }) do
		if math.abs(a.pad_axis(g)) > 0.5 then d.now = "pad" return end
	end
end
function a.moving()
for e, f in ipairs({ 0x57, 0x41, 0x53, 0x44 }) do
		if a.key_vk(f) then return true end
	end
	return math.abs(a.pad_axis("LX")) > 0.35 or math.abs(a.pad_axis("LY")) > 0.35
end
function a.move_watch(e)
local f, g = e(), false
	return function()
if not a.moving() then
			g = true
			return false
		end
		return g or e() - f > 0.6
	end
end

function a.focus()
return a.key_vk(0x02) or a.key_name("RMB") or a.pad_val("LT") > 0.3
end
function a.device()return d.now end

function a.btn(e, f)
return d.now == "pad" and a.pad_label(f) or e
end

return a
