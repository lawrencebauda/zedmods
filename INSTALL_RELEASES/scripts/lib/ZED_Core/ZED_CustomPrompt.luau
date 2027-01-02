--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]]
local CustomPrompt = {}

CustomPrompt.LOOK = {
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
	screen_x = 0.5, screen_y = 0.86,
	range_extra = 0.2,
}

local slots: { [string]: any } = {}
CustomPrompt.slots = slots
local WORLD_TO_SCREEN = { "GRAPHICS::GET_SCREEN_COORD_FROM_WORLD_COORD", "v3,buf,buf->b" }
local Core = require("ZED_Core/ZED_Core")

local Input = require("ZED_Core/ZED_Input")
local CFG, N, nat, player = Core.CFG, Core.N, Core.nat, Core.player
local Lib: any = nil
do
	local ok, m = pcall(require, "prompt_helpers")
	if ok and type(m) == "table" then Lib = m end
end

function CustomPrompt.ready(): boolean
	return Lib ~= nil
end
function CustomPrompt.slot(name: string): any
	local P = slots[name]
	if not P then
		P = { id = nil, vi = 0, text = "", want = false, failed = 0.0 }
		slots[name] = P
	end
	return P
end
function CustomPrompt.drop(name: string): ()
	local P = CustomPrompt.slot(name)
	if P.id and Lib then pcall(Lib.remove, P.id) end
	P.id, P.vi, P.text = nil, 0, ""
end

function CustomPrompt.each(): any
	local out = {}
	for name, P in pairs(slots) do
		if P.at and (P.id or P.fade and (P.fade.left or 0) > 0) then out[#out + 1] = { slot = name, x = P.at.x, y = P.at.y, z = P.at.z, text = P.at.text } end
	end
	return out
end
function CustomPrompt.drop_all(): ()
	for name, P in pairs(slots) do if P.id then CustomPrompt.drop(name) end end
end

function CustomPrompt.sweep(): ()
	for name, P in pairs(slots) do
		if not P.want and not (CustomPrompt.hold and string.sub(name, 1, #CustomPrompt.hold) == CustomPrompt.hold) then
			if P.id then CustomPrompt.drop(name) end
			if P.fade then P.fade.left = math.min(P.fade.left, 8) end
		end
	end
end

function CustomPrompt.words(w: any): string?
	if type(w) ~= "string" or #w == 0 or #w > 60 or string.lower(w) == "auto" or string.lower(w) == "nil" then return nil end
	return w
end

function CustomPrompt.show(name: string, vi: number, spot: any, ahead: number, up: number, text: string, dt: number): boolean
	local P = CustomPrompt.slot(name)
	P.want = true
	if not Lib or not spot or not spot.z then return false end
	local h = spot.h or 0.0
	local px, py = spot.x - math.sin(h) * ahead, spot.y + math.cos(h) * ahead
	P.at = { x = px, y = py, z = spot.z + up, text = text }

	if spot.key ~= nil or spot.grey == true and CFG.prompt_grey ~= "off" then
		if P.id then CustomPrompt.drop(name) end
		local F = P.fade

		if F and F.x and (F.a or 0.0) > 0.0 and (F.x - px) ^ 2 + (F.y - py) ^ 2 + (F.z - spot.z - up) ^ 2 > 0.25 then
			F.left = 0
			P.old, P.fade = F, nil
		end
		P.fade = P.fade or {}
		P.fade.key = spot.grey ~= true and spot.key or nil
		P.fade.pad = spot.grey ~= true and spot.pad or nil
		P.fade.row = spot.row
		P.fade.reach = spot.reach

		P.fade.x, P.fade.y, P.fade.z, P.fade.text, P.fade.left = px, py, spot.z + up, text, 90
		return false
	end
	if P.fade then P.fade.left, P.fade.a = 0, 0.0 end
	if P.id and (P.vi ~= vi or not Lib.exists(P.id)) then CustomPrompt.drop(name) end
	if not P.id then
		P.failed -= dt
		if P.failed > 0 then return false end
		local ok, id = pcall(Lib.at, px, py, spot.z + up, text)
		if ok and type(id) == "number" then
			P.id, P.vi, P.text = id, vi, text
		else
			P.failed = 2.0
			return false
		end
	elseif P.text ~= text then
		pcall(Lib.set_text, P.id, text)
		P.text = text
	end
	local ok, pressed = pcall(Lib.pressed, P.id)
	return ok and pressed == true and spot.grey ~= true
end

local fixed = {} :: { [string]: any }
function CustomPrompt.screen(name: string, key: string, pad: string, text: string, faded: boolean?): ()
	local F = fixed[name] or { a = 0.0, dim = faded and 1.0 or 0.0, press = 0.0 }
	fixed[name] = F
	F.key, F.pad, F.text, F.faded, F.left = key, pad, text, faded == true, 0.25
end

local rest = nil :: any
function CustomPrompt.after(fn: any): () rest = fn end
function CustomPrompt.start(UI: any, SLOW: any): ()
	if not UI then return end
	UI.hud(function(dt: number)
		if SLOW.big_puzzle then return end
		if UI.busy and UI.busy() then return end
		local ok, spent = pcall(CustomPrompt.draw, UI.draw, dt)
		if rest then rest(UI.draw, dt, ok, spent) end
	end)
end
function CustomPrompt.awake(): boolean return next(fixed) ~= nil end

CustomPrompt.PRESS_GAP = 1.5
function CustomPrompt.faded_pressed(name: string, now: number): boolean
	local P = CustomPrompt.slot(name)
	local down = Input.key_name(CustomPrompt.LOOK.key) or Input.pad_down("Y")
	local new = down and P.was_down == false
	P.was_down = down
	if not new or now < (P.press_next or 0.0) or not (P.fade and (P.fade.a or 0.0) > 0.3) then return false end
	P.press_next = now + CustomPrompt.PRESS_GAP
	return true
end

local HAND = { pad = false, quiet = 0 }
local function face_down(): boolean
	for _, b in { "A", "B", "X", "Y" } do
		if Input.pad_down(b) then return true end
	end
	return false
end
local function on_pad(): boolean
	for _, k in { "W", "A", "S", "D", "E", "R", "SPACE", "LSHIFT", CustomPrompt.LOOK.key } do
		if Input.key_name(k) then
			HAND.pad, HAND.quiet = false, 0
			return false
		end
	end
	HAND.quiet += 1
	if HAND.quiet > 60 and not HAND.pad and Input.pad_on() then
		HAND.pad = math.abs(Input.pad_axis("LX")) > 0.4 or math.abs(Input.pad_axis("LY")) > 0.4 or face_down()
	end
	return HAND.pad
end

local fx, fy = buffer.create(4), buffer.create(4)
local heavy: number? = nil

local function paint(Draw: any, words: string, key: string?, cx: number, cy: number, alpha: number, press: number, bright: number, wide: number?): ()
	local L = CustomPrompt.LOOK
	local lit = 1.0 - (1.0 - L.held) * press
	local function tint(c: any): any return { c[1] * lit, c[2] * lit, c[3] * lit, c[4] * alpha } end
	local function mix(p: any, q: any): any
		return tint({ p[1] + (q[1] - p[1]) * bright, p[2] + (q[2] - p[2]) * bright, p[3] + (q[3] - p[3]) * bright, p[4] + (q[4] - p[4]) * bright })
	end
	local ink = tint(L.ink_color)
	local k = Draw.height() / 1080
	local side, cap, o = L.key_box * k, L.text_height * k, L.outline * k
	local w = wide or side
	heavy = heavy or Draw.cap_size(cap, "heavy")
	if key then
		Draw.round_rect(cx - w / 2 - 2 * k, cy - side / 2 - 2 * k, w + 4 * k, side + 4 * k, 7 * k, ink)
		Draw.round_rect(cx - w / 2, cy - side / 2, w, side, 5 * k, mix(L.key_color, L.lit_key))
		Draw.text(key, cx, cy - cap * 0.45, { size = heavy * 0.9, face = "heavy", align = "center", capline = true, color = ink })
	end
	local x, y = cx + w / 2 + L.gap * k, cy - cap / 2
	for _, s in { { -o, -o }, { o, -o }, { -o, o }, { o, o } } do
		Draw.text(words, x + s[1], y + s[2], { size = heavy, face = "heavy", capline = true, color = ink })
	end
	Draw.text(words, x, y, { size = heavy, face = "heavy", capline = true, color = mix(L.text_color, L.lit_text) })
end
local function draw_fixed(Draw: any, step: number, pad: boolean): ()
	local L = CustomPrompt.LOOK
	local row = 0
	for name, F in pairs(fixed) do
		F.left -= step
		F.a = math.clamp(F.a + (F.left > 0 and step / math.max(L.fade_in, 0.01) or -step / math.max(L.fade_out, 0.01)), 0.0, 1.0)
		if F.left <= 0 and F.a <= 0.0 then fixed[name] = nil continue end
		F.dim = math.clamp(F.dim + (F.faded and step or -step) / 0.2, 0.0, 1.0)
		local on_pad_now = F.pad ~= "" and (pad or F.key == "")
		local down = F.key ~= "" and Input.key_name(F.key) or F.pad ~= "" and Input.pad_down(F.pad)
		F.press = math.clamp(F.press + (down and 0.34 or -0.2), 0.0, 1.0)
		local k = Draw.height() / 1080
		local size = Draw.cap_size(L.text_height * k, "heavy")
		local key = on_pad_now and Input.pad_label(F.pad) or F.key
		local side = L.key_box * k
		local w = #key > 1 and math.max(side, Draw.measure(key, size * 0.9, "heavy") + 14 * k) or side
		local whole = w + L.gap * k + Draw.measure(F.text, size, "heavy")
		paint(Draw, F.text, key, Draw.width() * L.screen_x - whole / 2 + w / 2, Draw.height() * L.screen_y - row * 44 * k, F.a, F.press, 1.0 - F.dim, w)
		row += 1
	end
end
function CustomPrompt.draw(Draw: any, dt: number?): number
	local step = math.clamp(tonumber(dt) or 1 / 60, 0.0, 0.1)
	local L = CustomPrompt.LOOK
	local before = Draw.count()
	local pad = on_pad()
	local held = Input.key_name(L.key) or pad and face_down()
	local mx: any, my: any, mz: any = nil, nil, nil
	local list = {}
	for _, P in pairs(slots) do
		if P.fade then list[#list + 1] = P.fade end
		if P.old then
			list[#list + 1] = P.old
			if (P.old.a or 0.0) <= 0.0 then P.old = nil end
		end
	end
	for _, F in list do
		if F and (F.left > 0 or (F.a or 0.0) > 0.0) then
			if mx == nil then
				local ped = player()
				if ped ~= nil then mx, my, mz = nat(N.GET_ENTITY_COORDS, ped, true) end
			end
			F.left = math.max(0, F.left - 1)

			local reach = math.max(tonumber(CFG.faded_prompt_range) or L.range, F.reach or 0.0) + (F.near and L.range_extra or 0.0)
			F.near = type(mx) == "number" and math.abs(mz - F.z) < 2.0 and (mx - F.x) ^ 2 + (my - F.y) ^ 2 < reach * reach
			F.a = math.clamp((F.a or 0.0) + (F.left > 0 and F.near and step / math.max(L.fade_in, 0.01) or -step / math.max(L.fade_out, 0.01)), 0.0, 1.0)

			local down = held
			if F.key then down = Input.key_name(F.key) or pad and (F.pad and Input.pad_down(F.pad) or not F.pad and face_down()) end
			F.press = math.clamp((F.press or 0.0) + (down and 0.34 or -0.2), 0.0, 1.0)
		end
		if F and (F.a or 0.0) > 0.0 then
			local ok, vis = pcall(vise.native.call, WORLD_TO_SCREEN[1], WORLD_TO_SCREEN[2], F.x, F.y, F.z, fx, fy)
			local px, py = buffer.readf32(fx, 0), buffer.readf32(fy, 0)
			if ok and vis == true and px > 0 and px < 1 and py > 0 and py < 1 then
				local bright = F.key ~= nil and 1.0 or 0.0
				local k = Draw.height() / 1080
				local key, wide = not pad and (F.key or L.key) or nil, nil :: number?
				if pad and F.pad then key = string.gsub(Input.pad_label(F.pad), "DPAD_", "D-PAD ") end
				if key and #key > 1 then wide = math.max(L.key_box * k, Draw.measure(key, Draw.cap_size(L.text_height * k, "heavy") * 0.9, "heavy") + 14 * k) end
				local cx = px * Draw.width() + (wide and (wide - L.key_box * k) / 2 or 0.0)
				paint(Draw, F.text, key, cx, py * Draw.height() + (F.row or 0) * 44 * k, F.a, F.press, bright, wide)

			end
		end
	end
	draw_fixed(Draw, step, pad)
	return Draw.count() - before
end

return CustomPrompt
