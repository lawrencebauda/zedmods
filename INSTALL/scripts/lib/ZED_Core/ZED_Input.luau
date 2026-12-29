-- ============================================================================
-- ZED_Bank INPUT - keyboard and controller, for every file of the mod:
--
--   local Input = require("ZED_Core/ZED_Input")
--   Input.key_name("F")   held now          Input.key_just("F")   pressed this moment      Input.key_vk(0x01)  by Windows key number
--   Input.pad_on()        a controller is reported (VISE also says so for keyboard players)
--   Input.pad_down("A")   held now          Input.pad_just("A")   pressed this moment      Input.pad_axis("LX")  -1 .. 1
--   Input.pad_val("LT")   0 .. 1, triggers and buttons alike
--   Input.btn("F", "A")   the name to show in a text: key or controller button, whichever was used last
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
local last_pad = false
-- prompts show the keyboard key unless a controller button was the last thing pressed
function Input.btn(key: string, pad: string): string
	for _, k in { "W", "A", "S", "D", "E", "F", "Q", "X", key } do
		if Input.key_name(k) then last_pad = false break end
	end
	if Input.pad_on() then
		for _, b in { "A", "B", "X", "Y", "LB", "RB", "LT", "RT", pad } do
			if Input.pad_down(b) then last_pad = true break end
		end
	end
	return (last_pad and Input.pad_on()) and Input.pad_label(pad) or key
end

return Input
