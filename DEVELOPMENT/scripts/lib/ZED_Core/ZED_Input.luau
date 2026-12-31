--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]]
-- ============================================================================
-- ZED_Bank INPUT - keyboard and controller, for every file of the mod:
--
--   local Input = require("ZED_Core/ZED_Input")
--   Input.key_name("F")   held now          Input.key_just("F")   pressed this moment      Input.key_vk(0x01)  by Windows key number
--   Input.pad_on()        a controller is reported (VISE also says so for keyboard players)
--   Input.pad_down("A")   held now          Input.pad_just("A")   pressed this moment      Input.pad_axis("LX")  -1 .. 1
--   Input.pad_val("LT")   0 .. 1, triggers and buttons alike
--   Input.device()        "keyboard" or "pad": what she really plays with (VISE's keyboard plugin looks like a controller)
--   Input.moving()        W A S D or the left stick: the player moves the character
--   Input.move_watch(clock)   returns a function that says true once the player takes over a scene by moving. Keys still held from walking up to it do
--                         not count for the first 0.6 s. clock = function, seconds that only go up
--   Input.focus()         right mouse button or LT held: the game shows its own choices at the lower right
--   Input.btn("F", "A")   the name to show in a text: key or controller button, whichever she plays with
-- GTA VI + VISE only (no GTA V / FiveM); see AI_MODDING_CONTEXT.md. Bank Heist Mod by SIEMIPIER (https://github.com/SIEMIPIER/Bank-Heist-Mod) is the origin
-- of parts of this code, changed for ZED_BankHeist.
-- ============================================================================
require("ZED_Core/ZED_Core") -- brings math.clamp where VISE has none
local Input = {} :: any

function Input.key_vk(vk: number): boolean
	local ok, down = pcall(vise.input.is_key_down, vk)
	return ok and down == true
end
function Input.key_name(name: string): boolean
	local ok, down = pcall(vise.input.is_down, name)
	return ok and down == true
end
function Input.key_just(name: string): boolean
	local ok, j = pcall(vise.input.just_pressed, name)
	return ok and j == true
end

function Input.pad_on(): boolean
	local ok, c = pcall(vise.input.pad_connected)
	return ok and c == true
end
function Input.pad_down(b: string): boolean
	if not Input.pad_on() then return false end
	local ok, d = pcall(vise.input.pad_is_down, b)
	return ok and d == true
end
function Input.pad_just(b: string): boolean
	if not Input.pad_on() then return false end
	local ok, d = pcall(vise.input.pad_just_pressed, b)
	return ok and d == true
end
function Input.pad_axis(a: string): number
	if not Input.pad_on() then return 0 end
	local ok, v = pcall(vise.input.pad_axis, a)
	return (ok and type(v) == "number") and v or 0
end
function Input.pad_val(b: string): number
	if b == "LT" or b == "RT" or b == "L2" or b == "R2" then return math.clamp(Input.pad_axis(b), 0, 1) end
	return Input.pad_down(b) and 1 or 0
end
Input.GLYPH = { LT = "btn_lt", RT = "btn_rt", LB = "btn_lb", RB = "btn_rb", A = "btn_a", B = "btn_b", X = "btn_x", Y = "btn_y" }
Input.PS = { A = "Cross", B = "Circle", X = "Square", Y = "Triangle", LB = "L1", RB = "R1", LT = "L2", RT = "R2",
	LS = "L3", RS = "R3", BACK = "Create", START = "Options" }
function Input.pad_label(b: string): string
	local okt, t = pcall((vise.input :: any).pad_type)
	if okt and (t == "dualsense" or t == "dualshock") and Input.PS[b] then return Input.PS[b] end
	return b
end
-- WHICH DEVICE SHE PLAYS WITH, the one answer for every prompt and picture of the mod. VISE's own mouse and keyboard plugin (vise-mnk.asi) plays an
-- Xbox controller: W is a stick, Shift is A, F is Y, the mouse buttons are triggers. So a controller that is "connected" or "pressed" says nothing
-- as long as a key is down. It counts only when nothing on the keyboard or mouse has been pressed for half a second.
Input.KEY_NAMES = { "W", "A", "S", "D", "E", "F", "Q", "X", "R", "C", "V", "Z", "G", "T", "P", "I", "J", "K", "L", "1", "2", "3", "4", "5", "SPACE", "SHIFT",
	"CTRL", "ALT", "TAB", "RETURN", "BACK", "ESC", "UP", "DOWN", "LEFT", "RIGHT", "LMB", "RMB", "MMB" }
local KEYS = { 0x57, 0x41, 0x53, 0x44, 0x45, 0x46, 0x51, 0x58, 0x52, 0x43, 0x56, 0x5A, 0x47, 0x54, 0x50, 0x49, 0x4A, 0x4B, 0x4C, 0x31, 0x32, 0x33, 0x34, 0x35,
	0x20, 0x10, 0x11, 0x12, 0x09, 0x0D, 0x08, 0x1B, 0x26, 0x28, 0x25, 0x27, 0x01, 0x02, 0x04 }
local PADS = { "A", "B", "X", "Y", "LB", "RB", "LS", "RS", "DPAD_UP", "DPAD_DOWN", "DPAD_LEFT", "DPAD_RIGHT" }
local DEVICE = { now = "keyboard", since_key = 0.0 }
function Input.poll(dt: number): () -- once per tick, from ZED_DLC.luau
	DEVICE.since_key += dt
	for _, vk in ipairs(KEYS) do
		if Input.key_vk(vk) then
			DEVICE.now, DEVICE.since_key = "keyboard", 0.0
			return
		end
	end
	if DEVICE.since_key < 0.5 or DEVICE.now == "pad" and Input.pad_on() then return end
	if not Input.pad_on() then
		DEVICE.now = "keyboard"
		return
	end
	for _, b in ipairs(PADS) do
		if Input.pad_down(b) then DEVICE.now = "pad" return end
	end
	for _, a in ipairs({ "LX", "LY", "LT", "RT" }) do -- not the right stick: mouse look is on it
		if math.abs(Input.pad_axis(a)) > 0.5 then DEVICE.now = "pad" return end
	end
end
function Input.moving(): boolean
	for _, vk in ipairs({ 0x57, 0x41, 0x53, 0x44 }) do
		if Input.key_vk(vk) then return true end
	end
	return math.abs(Input.pad_axis("LX")) > 0.35 or math.abs(Input.pad_axis("LY")) > 0.35
end
function Input.move_watch(clock: any): any
	local t0, fresh = clock(), false
	return function(): boolean
		if not Input.moving() then
			fresh = true
			return false
		end
		return fresh or clock() - t0 > 0.6
	end
end
-- She looks at somebody: right mouse button (LT / L2) held. The game then shows its own choices at the lower right, so what this mod draws there fades out.
function Input.focus(): boolean
	return Input.key_vk(0x02) or Input.key_name("RMB") or Input.pad_val("LT") > 0.3
end
function Input.device(): string return DEVICE.now end -- "keyboard" or "pad"
-- prompts show the keyboard key unless she plays with a controller
function Input.btn(key: string, pad: string): string
	return DEVICE.now == "pad" and Input.pad_label(pad) or key
end

return Input
