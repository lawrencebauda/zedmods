--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]]
-- ============================================================================
-- ZED_Bank BIG ONE: PUZZLES - writing the server card (code), cutting the alarm (wires), wiping the cameras (mirrors); three tries each; the key hints below them.
--   SLOW.code_start / wire_start / mir_start(ped, spot, on_win)        *_tick every tick, *_draw on the HUD        SLOW.try_locked(key)
--   SLOW.gar_call(hash, signature, ...)  a native that is not in N, without an error when it fails
-- Adapted (changed) from Bank Heist Mod v1.1.0 by SIEMIPIER (https://github.com/SIEMIPIER/Bank-Heist-Mod). GTA VI + VISE only, see AI_MODDING_CONTEXT.md.
-- A part of the big bank: only ZED_BigBank.luau loads it, with E = what it hands over. SLOW, CFG and N are the Big One's OWN
-- tables (settings: big_one in ZED_Settings.luau), not the ones of the eight small banks. Everything here hangs on SLOW, so the parts
-- call each other through it: SLOW.door_name(id), SLOW.cards.have, ...
-- ============================================================================
local Input = require("ZED_Core/ZED_Input")
local KEYS = require("ZED_Core/ZED_Prompts").KEYS
local Notice = require("ZED_Core/ZED_Notice")
local Animation = require("ZED_Core/ZED_Animation")
local Sound = require("ZED_Core/ZED_Sound")
local Core = require("ZED_Core/ZED_Core")
local LOGS = Core.LOGS -- ZED_Logs.luau is there
local Hud = require("ZED_Core/ZED_Hud")

return function(E: any): ()
local ACQ = E.ACQ
local CFG = E.CFG
local LOGN = E.LOGN
local MAP = E.MAP
local N = E.N
local SLOW = E.SLOW
local TR = E.TR
local UI_KEEP = E.UI_KEEP
local dist = E.dist
local j32 = E.j32
local log_ = E.log_
local nat = E.nat
local pad_axis = E.pad_axis
local pad_down = E.pad_down
local pad_just = E.pad_just
local pad_on = E.pad_on

function SLOW.gar_call(h: string, sig: string, ...): any
	local ok, v = pcall(vise.native.call, h, sig, ...)
	return ok and v or nil
end
SLOW.DEV = { pad = nil, force = nil } :: any
function SLOW.dev_tick(): ()
	SLOW.DEV.pad = Input.device() == "pad" -- ZED_Input.luau; VISE's keyboard plugin looks like a controller
end
function SLOW.dev_kind(): string
	local D = SLOW.DEV
	if D.force then return D.force end
	if not D.pad then return "key" end
	local ok, t = pcall((vise.input :: any).pad_type)
	return ok and (t == "dualsense" or t == "dualshock") and "ps" or "pad"
end
function SLOW.nav(G: any, dt: number, every: number, arrows: boolean?): (boolean, boolean, boolean, boolean)
	G.hold = G.hold or {}
	local lx, ly = pad_axis("LX"), pad_axis("LY")
	-- VISE plays a controller for the keyboard: W A S D come in as its left stick. With the arrow keys alone (code puzzle) that must not move the marker
	-- (reported by the user, build .189).
	local keyboard = arrows == true and Input.device() ~= "pad"
	if keyboard then lx, ly = 0.0, 0.0 end
	local function go(n: string, vk1: number, vk2: number, b: string, stick: boolean): boolean
		if not (vise.input.is_key_down(vk1) == true or vise.input.is_key_down(vk2) == true or not keyboard and pad_down(b) or stick) then
			G.hold[n] = nil
			return false
		end
		if not G.hold[n] then G.hold[n] = 0.28 return true end
		G.hold[n] -= dt
		if G.hold[n] <= 0 then G.hold[n] = every return true end
		return false
	end
	local side = math.abs(lx) > math.abs(ly)
	local a = arrows and 0x26 or nil -- the arrow keys alone, or W A S D as well
	return go("u", a or 0x57, 0x26, "DPAD_UP", ly > 0.55 and not side), go("d", a and 0x28 or 0x53, 0x28, "DPAD_DOWN", ly < -0.55 and not side),
		go("l", a and 0x25 or 0x41, 0x25, "DPAD_LEFT", lx < -0.55 and side), go("r", a and 0x27 or 0x44, 0x27, "DPAD_RIGHT", lx > 0.55 and side)
end
function SLOW.button(Draw: any, kind: string, item: any, x: number?, y: number, h: number): number
	local DARK, FACE = { 28, 28, 33, 1 }, { 244, 246, 248, 1 }
	if kind == "key" then
		local size = h * 0.42 / 0.7
		local w = math.max(h, (Draw.measure and Draw.measure(item.key, size, "heavy") or #item.key * size * 0.55) + h * 0.7)
		if x then
			Draw.rect(x, y, w, h, FACE)
			Draw.rect(x, y + h - 3, w, 3, { 160, 168, 178, 1 })
			Draw.text(item.key, x + w / 2, y + h * 0.27, { size = size, face = "heavy", capline = true, align = "center", color = DARK })
		end
		return w
	end
	if not x then return h end
	local cx, cy = math.floor(x + h / 2), math.floor(y + h / 2)
	if item.pad == "DPAD" then
		local a = math.floor(h * 0.17)
		Draw.rect(cx - a, y, a * 2, h, FACE)
		Draw.rect(x, cy - a, h, a * 2, FACE)
		return h
	end
	if kind == "pad" then
		Draw.icon("btn_" .. string.lower(item.pad), x, y, h, h, { 255, 255, 255, 1 })
		return h
	end
	Draw.shape("circle", x, y, h, h, { 58, 62, 72, 1 })
	local r, t = math.floor(h * 0.24), 3
	if item.pad == "A" then
		for i = -4, 4 do
			local o = math.floor(i * r / 4 + 0.5)
			Draw.rect(cx + o - 1, cy + o - 1, t, t, { 124, 178, 232, 1 })
			if i ~= 0 then Draw.rect(cx + o - 1, cy - o - 1, t, t, { 124, 178, 232, 1 }) end
		end
	elseif item.pad == "B" then
		Draw.shape("ring", cx - r - 1, cy - r - 1, r * 2 + 3, r * 2 + 3, { 240, 110, 100, 1 })
	end
	return h
end
function SLOW.hints(Draw: any, mid: number, y: number, items: any): ()
	local kind = SLOW.dev_kind()
	local h, cap = 30, 13
	local size = cap / 0.7
	local w, wide = {}, 0
	for i, it in items do
		w[i] = { SLOW.button(Draw, kind, it, nil, y, h), Draw.measure and Draw.measure(TR.t(it.text), size, "condensed") or #it.text * size * 0.5 }
		wide += w[i][1] + 10 + w[i][2] + (i < #items and 34 or 0)
	end
	local x = math.floor(mid - wide / 2)
	for i, it in items do
		SLOW.button(Draw, kind, it, x, y, h)
		x += w[i][1] + 10
		Draw.text(TR.t(it.text), x, y + (h - cap) / 2, { size = size, face = "condensed", capline = true, align = "left", color = { 240, 244, 248, 1 } })
		x += w[i][2] + 34
	end
end
-- SHE STANDS AT IT: walks to the spot, turns, the pose blends in, then start() (Animation.at_place). While she is on her way no prompt of ours shows.
SLOW.PLACE = { on = false, scene = nil } :: any
function SLOW.place(ped, m: any, dict: string?, start: any, fail: any?): ()
	local P = SLOW.PLACE
	if P.on then if fail then fail() end return end -- somebody still walks to another place: say so, or the caller waits for ever
	SLOW.place_end()
	P.on = true
	local h = m.h or 0.0
	P.scene = Animation.flow_place(ped, { x = m.x, y = m.y, z = m.z, h = h }, {
		face = { x = m.x - math.sin(h) * 0.6, y = m.y + math.cos(h) * 0.6, z = m.z }, -- all prompts of these places hang there
		clock = E.clock, dict = dict, clip = dict and "base" or nil, back = math.clamp(tonumber(CFG.puzzle_stand_back) or 0.11, 0.0, 0.4), blend = 0.5,
		done = function(ok: boolean, _info: any)
			P.on = false
			if ok then
				local fine, err = pcall(start)
				if fine then return end
				if LOGS then log_("scene: " .. tostring(err)) end
				-- it broke off while it opened: nothing of it stays, or the puzzle goes on without her standing at it and her keys stay off (reported by the user, build .233)
				SLOW.CODE.on, SLOW.WIRE.on, SLOW.MIR.on = false, false, false
				local s = P.scene
				if not pcall(SLOW.place_end) then -- not even that: the clip goes round and round, it must be told to end
					P.scene, P.on, P.code = nil, false, nil
					if s then s.state = "over" end
					if s and s.dh then pcall(Animation.stop_clip, ped, s.dh, s.ch, 0.5) end
					pcall(nat, N.CLEAR_TASKS_SOFT, ped, false, false)
				end
			end
			if fail then fail() end
		end,
	})
end
function SLOW.place_end(): ()
	local s = SLOW.PLACE.scene
	SLOW.PLACE.scene, SLOW.PLACE.on, SLOW.PLACE.code = nil, false, nil
	if s then s:stop() end
end
-- every frame of a puzzle: the keys that play it (W A S D) must not walk her away from it. Backspace ends the puzzle.
-- (leave_now: Backspace or B on a controller; the key drawn on the screen stands in the three SLOW.hints lines)
-- only a real controller's buttons: VISE makes A of Shift and B of R as well
function SLOW.pad_press(b: string): boolean return pad_just(b) and Input.device() == "pad" end
function SLOW.leave_now(): boolean return Input.key_just("BACKSPACE") or SLOW.pad_press("B") end
-- walk = true (code puzzle, played with the arrow keys): walking, running, crouching and jumping stay hers. Only while one of the arrows is down everything that may lie on
-- it is off: movement (for who has bound it there), the phone and the context buttons (VISE, mnk-controls.md: Up = phone, Right = context action). With a
-- controller the stick moves the marker, so she stands still as in the other puzzles.
SLOW.MOVES = { "INPUT_MOVE_LR", "INPUT_MOVE_UD", "INPUT_MOVE_UP_ONLY", "INPUT_MOVE_DOWN_ONLY", "INPUT_MOVE_LEFT_ONLY", "INPUT_MOVE_RIGHT_ONLY", "INPUT_SPRINT", "INPUT_DUCK", "INPUT_JUMP" }
SLOW.ON_ARROWS = { "INPUT_CONTEXT_A", "INPUT_CONTEXT_B", "INPUT_CONTEXT_X", "INPUT_CONTEXT_Y" }
function SLOW.arrow_down(): boolean
	for vk = 0x25, 0x28 do if vise.input.is_key_down(vk) == true then return true end end
	return false
end
function SLOW.hold_still(walk: boolean?): ()
	local function off(c: string): () SLOW.gar_call("0xF863094301664992", "i32,u32,b->", 0, j32(c), true) end
	local arrow = walk == true and SLOW.arrow_down()
	if walk ~= true or arrow or Input.device() == "pad" then for _, c in SLOW.MOVES do off(c) end end
	if arrow then for _, c in SLOW.ON_ARROWS do off(c) end end
	for _, c in { "INPUT_PHONE", "INPUT_ATTACK", "INPUT_AIM", "INPUT_ENTER", "INPUT_RELOAD", "INPUT_COVER", "INPUT_SELECT_WEAPON" } do
		off(c)
	end
end
-- SHE IS HURT: true in the frame in which she has lost health or armour since the look before. Asked every frame while a puzzle is on (code_tick).
SLOW.HURT = { ped = nil, health = nil, armour = nil } :: any
function SLOW.was_hurt(ped): (boolean, string?)
	local U = SLOW.HURT
	local ok1, health = pcall(vise.native.call, "ENTITY::GET_ENTITY_HEALTH", "h->i32", ped)
	local ok2, armour = pcall(vise.native.call, "PED::_GET_PED_TOTAL_ARMOUR", "h->f32", ped) -- a vest takes the hit first: her health does not move then
	health = ok1 and type(health) == "number" and health or nil
	armour = ok2 and type(armour) == "number" and armour or nil
	local why = nil
	if U.ped == ped then
		if health and U.health and health < U.health then why = string.format("health %d -> %d", U.health, health)
		elseif armour and U.armour and armour < U.armour - 0.01 then why = string.format("armour %.1f -> %.1f", U.armour, armour) end
	end
	U.ped, U.health, U.armour = ped, health, armour
	return why ~= nil, why
end
function SLOW.gun_away(ped): ()
	local gun = nat(N.GET_SELECTED_WEAPON, ped)
	SLOW.game_gun = type(gun) == "number" and gun ~= 0 and gun ~= 0xA2719263 and gun or nil
end
function SLOW.gun_back(ped): ()
	if SLOW.game_gun then nat(N.SET_CURRENT_WEAPON, ped, SLOW.game_gun, true, 0, false, false, 0) end
	SLOW.game_gun = nil
end
SLOW.TRY = {} :: any
do
	local ok, d = pcall(vise.storage.get, "mg_tries")
	if ok and type(d) == "table" then
		for k, e in d do if type(k) == "string" and type(e) == "table" and type(e.n) == "number" and type(e.x) == "number" then SLOW.TRY[k] = e end end
	end
end
function SLOW.try_save(): () pcall(vise.storage.set, "mg_tries", SLOW.TRY) end
function SLOW.try_at(at: any): any
	if not at.key then at.key = "test" SLOW.TRY.test = nil end
	local e = SLOW.TRY[at.key]
	if not e then e = { n = 0, x = at.x, y = at.y, z = at.z } SLOW.TRY[at.key] = e end
	return e
end
function SLOW.try_lost(at: any): number
	local e = SLOW.try_at(at)
	e.n += 1
	e.left = nil
	if at.key == "test" and e.n >= 3 then SLOW.TRY.test = nil return 3 end
	SLOW.try_save()
	return e.n
end
function SLOW.try_won(at: any): () SLOW.TRY[at.key] = nil SLOW.try_save() end
function SLOW.try_left(at: any, left: number): ()
	SLOW.try_at(at).left = math.max(left, 3.0)
	SLOW.try_save()
end
function SLOW.try_locked(key: string): boolean
	local e = SLOW.TRY[key]
	return e ~= nil and e.n >= 3
end
function SLOW.try_far(x: number, y: number, z: number): ()
	for k, e in table.clone(SLOW.TRY) do
		if dist(x, y, z, e.x, e.y, e.z) > CFG.leave_radius * 2 then
			if e.n >= 3 then if LOGS then log_("minigame " .. k .. ": unlocked again, you left the bank") end end
			SLOW.TRY[k] = nil
			SLOW.try_save()
		end
	end
end
-- how near she must be for the prompt of a puzzle ("pc", "server", "roof"), and how far she may walk from it before it closes: puzzle_*_radius in the settings
local START = { pc = 1.3, server = 1.4, roof = 1.4 }
function SLOW.puzzle_near(what: string): number
	return math.clamp(tonumber(CFG["puzzle_" .. what .. "_radius"]) or START[what], 0.5, 5.0)
end
function SLOW.puzzle_far(what: string): number -- always half a metre more than the start, or it would close at once
	return math.clamp(tonumber(CFG.puzzle_leave_radius) or 2.5, SLOW.puzzle_near(what) + 0.5, 10.0)
end
SLOW.CODE = { on = false, lost = 0, cols = 5, rows = 6, time = 60.0 } :: any
-- its music; every frame from ZED_BankState.luau, because the Big One's own tick stands still while models load
function Core.SLOW.code_music(dt: number): ()
	local G, W = SLOW.CODE, SLOW.WIRE -- the alarm box on the roof has the same (wished by the user)
	Sound.puzzle((G.on and not G.outro or W.on and not W.outro) and not Core.SLOW.paused, dt)
end
function SLOW.code_pair(not_these: any): number
	for _ = 1, 50 do
		local v = math.random(0, 99)
		local ok = true
		for _, c in not_these do if c == v then ok = false end end
		if ok then return v end
	end
	return 0
end
function SLOW.code_free(): number
	local G = SLOW.CODE
	for _ = 1, 200 do
		local i = math.random(#G.cell)
		if not G.part[i] and i ~= G.at_i then return i end
	end
	return 1
end
function SLOW.code_new(): ()
	local G = SLOW.CODE
	G.cols = math.clamp(math.floor(tonumber(CFG.puzzle_lanes) or 5), 4, 8)
	G.code, G.got, G.cell, G.part, G.new, G.life = {}, {}, {}, {}, {}, {}
	for i = 1, 4 do G.code[i] = SLOW.code_pair(G.code) end
	for i = 1, G.cols * G.rows do G.cell[i], G.new[i] = SLOW.code_pair(G.code), 0.0 end
	G.at_i = (math.floor(G.rows / 2) - 1) * G.cols + math.ceil(G.cols / 2)
	for k = 1, 4 do
		local i = SLOW.code_free()
		G.cell[i], G.part[i], G.life[k] = G.code[k], k, 3.0 + k * 0.9
	end
	G.left, G.mix, G.state, G.t, G.bad = G.time, 0.5, "play", 0.0, 0.0
end
function SLOW.code_start(ped, at: any, done: any, fail: any?): ()
	local G = SLOW.CODE
	SLOW.code_new()
	G.fail, G.alarm = fail, nil
	local e = SLOW.try_at(at)
	G.lost, G.left = e.n, e.left or G.time
	SLOW.gun_away(ped)
	G.on, G.at, G.done, G.wait, G.hold = true, at, done, 0.25, {}
	G.intro_len = math.clamp(tonumber(CFG.puzzle_glitch_seconds) or 0.9, 0.0, 5.0)
	G.intro, G.outro = G.intro_len, nil
	G.walks = Input.move_watch(E.clock)
	G.posed = SLOW.PLACE.scene ~= nil
	nat(N.SET_CURRENT_WEAPON, ped, 0xA2719263, true, 0, false, false, 0)
	if LOGS then log_("code game: started, rounds lost so far: " .. G.lost) end
end
function SLOW.code_stop(ped): ()
	local G = SLOW.CODE
	if not G.on then return end
	G.on, G.outro = false, nil
	if G.state == "play" then SLOW.try_left(G.at, G.left) end
	SLOW.place_end()
	SLOW.gun_back(ped)
end
-- SHE LEAVES IT (Backspace or B): its sound, and the picture falls apart the way it came. Her time stands still; hurt or pushed away it closes at once as before.
function SLOW.code_cancel(ped): ()
	local G = SLOW.CODE
	if G.outro then return end
	if G.state ~= "win" then Sound.puzzle_cancel() end
	G.outro_len = math.clamp(tonumber(CFG.puzzle_glitch_out_seconds) or 0.5, 0.0, 3.0)
	if G.outro_len <= 0 and G.state ~= "win" then SLOW.code_stop(ped) return end
	G.outro = G.outro_len
	if G.intro > 0 then G.outro = G.outro_len * math.clamp(1 - G.intro / G.intro_len, 0.1, 1) end -- left while it still came: from there back
	G.intro = 0.0
end
function SLOW.code_press(): ()
	local G = SLOW.CODE
	local k = G.part[G.at_i]
	if k and not G.got[k] then
		G.got[k] = G.at_i
		for i = 1, 4 do if not G.got[i] then return end end
		G.state, G.t = "win", 2.0
		LOGN.n = 0
		if LOGS then log_(string.format("code game: solved with %.0f s left, rounds lost before: %d", G.left, G.lost)) end
	elseif not k then
		G.left = math.max(0, G.left - 4)
		G.bad = 0.4
		Sound.error()
	end
end
function SLOW.code_lost(ped): ()
	local G = SLOW.CODE
	G.lost = SLOW.try_lost(G.at)
	G.state, G.t = "lost", 2.4
	LOGN.n = 0
	if LOGS then log_("code game: round lost, " .. G.lost .. " of 3") end
	if G.lost < 3 then return end
	G.alarm = true
	if G.fail then G.fail() return end
	do
		SLOW.call_police(ped, CFG.wanted_on_alarm)
		Notice.show("trouble")
	end
end
function SLOW.code_field(dt: number): ()
	local G = SLOW.CODE
	for i = 1, #G.new do G.new[i] = math.max(0, G.new[i] - dt) end
	G.mix -= dt
	if G.mix <= 0 then
		G.mix = 0.45
		for _ = 1, math.max(4, math.floor(#G.cell * 0.19 + 0.5)) do -- about every fifth number
			local i = SLOW.code_free()
			G.cell[i], G.new[i] = SLOW.code_pair(G.code), 0.25
		end
	end
	for k = 1, 4 do
		if not G.got[k] then
			G.life[k] -= dt
			if G.life[k] <= 0 then
				G.life[k] = 4.5 + math.random() * 1.5
				for i, w in G.part do
					if w == k then
						G.part[i] = nil
						G.cell[i], G.new[i] = SLOW.code_pair(G.code), 0.25
						break
					end
				end
				local i = SLOW.code_free()
				G.cell[i], G.part[i], G.new[i] = G.code[k], k, 0.25
			end
		end
	end
end
function SLOW.code_tick(ped, x: number, y: number, z: number, dt: number): ()
	local G = SLOW.CODE
	local comes = SLOW.PLACE.on and SLOW.PLACE.code == true -- she is on her way to the PC
	if not G.on and not comes then SLOW.HURT.ped = nil return end
	-- ANY DAMAGE ends it at once: the puzzle closes, the pose lets go quickly, her gun and all controls are back. The time she had left is kept.
	local hurt, how = SLOW.was_hurt(ped)
	if hurt then
		LOGN.n = 0
		if LOGS then log_("code game: she was hurt (" .. tostring(how) .. "), closed, she is free again") end
		if SLOW.PLACE.scene then SLOW.PLACE.scene.blend = 0.12 end
		SLOW.HURT.ped = nil
		if not G.on then SLOW.place_end() return end
		local won, done = G.state == "win", G.done
		G.alarm = nil
		SLOW.code_stop(ped)
		if won then -- solved already, only "ACCESS GRANTED" was still on the screen
			SLOW.try_won(G.at)
			if done then done() end
		end
		return
	end
	if not G.on then return end
	UI_KEEP.t = math.max(UI_KEEP.t, 1.0)
	local away = math.sqrt((x - G.at.x) ^ 2 + (y - G.at.y) ^ 2)
	if MAP.on or away > 12.0 or math.abs(z - G.at.z) > 2.0 then SLOW.code_stop(ped) return end
	if away > SLOW.puzzle_far("pc") and not G.outro then SLOW.code_cancel(ped) end -- walked away: that is leaving it, too
	if not G.on then return end
	SLOW.hold_still(true)
	-- SHE BREAKS OFF THE ANIMATION: walking away from it, or the pose has ended some other way (pushed over). That ends the puzzle at once, like Backspace.
	local scene = SLOW.PLACE.scene
	if not G.outro and (Input.device() ~= "pad" and not SLOW.arrow_down() and G.walks() or scene and scene.state == "over" or G.posed and not scene) then
		if LOGS then log_("code game: she broke off the animation, closed") end
		SLOW.code_cancel(ped)
		if not G.on then return end
		SLOW.place_end() -- she can walk while the picture falls apart
	end
	if G.outro then
		G.outro -= dt
		if G.outro > 0 then
			if G.state ~= "lost" then SLOW.code_field(dt) end
			return
		end
		local won, done = G.state == "win", G.done
		SLOW.code_stop(ped)
		G.alarm = nil
		if won then
			SLOW.try_won(G.at)
			if done then done() end
		end
		return
	end
	-- THE NUMBERS NEVER STAND STILL, under the glitch as well (reported by the user: it froze as long as the glitch played). Only the time waits for its end.
	if G.intro > 0 then -- the glitch: no time runs, only leaving works
		G.intro -= dt
		SLOW.code_field(dt)
		if SLOW.leave_now() then SLOW.code_cancel(ped) end
		return
	end
	if G.wait > 0 then
		G.wait -= dt
		SLOW.code_field(dt)
		return
	end
	if G.state ~= "play" then
		G.t -= dt
		if G.state == "win" then SLOW.code_field(dt) end -- the numbers run on behind ACCESS GRANTED
		if G.t > 0 then return end
		if G.state == "win" or G.alarm then -- solved or locked: it goes with the glitch, as at the alarm box on the roof (wished by the user); what it opens comes after that, above
			G.outro_len = math.clamp(tonumber(CFG.puzzle_glitch_out_seconds) or 0.5, 0.0, 3.0)
			G.outro = G.outro_len
		else
			SLOW.code_new()
		end
		return
	end
	local function kp(k: string, b: string?): boolean return vise.input.just_pressed(k) == true or (b ~= nil and SLOW.pad_press(b)) end
	if SLOW.leave_now() then SLOW.code_cancel(ped) return end
	G.bad = math.max(0, G.bad - dt)
	SLOW.code_field(dt)
	local c, r = (G.at_i - 1) % G.cols, math.floor((G.at_i - 1) / G.cols)
	local up, down, left, right = SLOW.nav(G, dt, 0.08, true)
	if left then c = (c - 1) % G.cols end
	if right then c = (c + 1) % G.cols end
	if up then r = (r - 1) % G.rows end
	if down then r = (r + 1) % G.rows end
	local to = r * G.cols + c + 1
	if to ~= G.at_i then Sound.puzzle_move() end
	G.at_i = to
	if kp("ENTER", "A") then SLOW.code_press() end -- not Space: that is her jump
	if G.state ~= "play" then return end
	G.left -= dt
	if G.left <= 0 then G.left = 0 SLOW.code_lost(ped) end
end
-- THE GLITCH (puzzle_glitch_seconds): Hud.glitch in ZED_Hud.luau, the loading rings of the small banks have the same
function SLOW.glitch(Draw: any, q: number, x0: number, y0: number, W: number, H: number): any
	return Hud.glitch(Draw, q, SLOW.CODE.outro and SLOW.CODE.outro_len or SLOW.CODE.intro_len, x0, y0, W, H)
end
function SLOW.code_draw(Draw: any): ()
	local G = SLOW.CODE
	if not G.on or not G.code then return end
	local cw, ch = 85, 58
	local W, H = math.max(560, G.cols * cw + 80), 640
	local x0, y0 = Draw.width() / 2 - W / 2, 1080 / 2 - H / 2
	local glitch = nil
	if G.outro or (G.intro or 0) > 0 then -- leaving: the same backwards
		glitch = SLOW.glitch(Draw, math.clamp(G.outro and G.outro / math.max(G.outro_len, 0.01) or 1 - G.intro / G.intro_len, 0, 1), x0, y0, W, H)
		Draw = glitch
	end
	local GREEN, INK, DIM, RED = { 46, 160, 84, 1 }, { 240, 244, 248, 1 }, { 120, 134, 150, 1 }, { 206, 58, 54, 1 }
	local LINE = { 90, 200, 210, 1 }
	local function text(str: string, x: number, y: number, size: number, col: any, align: string?, face: string?): ()
		Draw.text(TR.t(str), x, y, { size = size / 0.7, face = face or "condensed", capline = true, color = col, align = align or "left" })
	end
	Draw.rect(x0, y0, W, H, { 9, 14, 22, 0.94 })
	Draw.rect(x0, y0, W, 4, LINE)
	text("FIND THE CODE", x0 + 40, y0 + 30, 20, INK)
	for i = 1, 3 do Draw.rect(x0 + W - 40 - (4 - i) * 34 + 8, y0 + 36, 26, 8, (G.alarm or i <= G.lost) and RED or { 62, 68, 80, 1 }) end
	for k = 1, 4 do
		local bx = x0 + W / 2 - 230 + (k - 1) * 120
		Draw.rect(bx, y0 + 76, 100, 62, G.got[k] and GREEN or { 30, 42, 58, 1 })
		local num, jump = string.format("%02d", G.code[k]), 0.0
		if glitch then num, jump = glitch.number(k + 100, num) end
		text(num, bx + 50 + jump, y0 + 93, 28, INK, "center", "heavy")
	end
	local p = math.clamp(G.left / G.time, 0, 1)
	Draw.rect(x0 + 40, y0 + 156, W - 80, 8, { 36, 44, 56, 1 })
	if p > 0 then Draw.rect(x0 + 40, y0 + 156, (W - 80) * p, 8, (G.bad > 0 or p < 0.25) and RED or LINE) end
	local win = G.state == "win"
	if G.state ~= "play" and not win then
		text(G.alarm and "SYSTEM LOCKED" or "TOO SLOW", x0 + W / 2, y0 + 340, 34, RED, "center")
		if not G.alarm then text("NEW CODE COMING", x0 + W / 2, y0 + 396, 14, DIM, "center") end
		if glitch then glitch.over() end
		return
	end
	local gx = x0 + W / 2 - G.cols * cw / 2 -- the lanes stand in the middle
	for i, v in G.cell do
		local c, r = (i - 1) % G.cols, math.floor((i - 1) / G.cols)
		local cx, cy = gx + c * cw, y0 + 190 + r * ch
		local k = G.part[i]
		local locked = k and G.got[k] == i
		if locked then Draw.rect(cx + 4, cy + 4, cw - 8, ch - 8, GREEN) end
		if i == G.at_i and not win then
			local col = G.bad > 0 and RED or INK
			Draw.rect(cx + 2, cy + 2, cw - 4, 3, col)
			Draw.rect(cx + 2, cy + ch - 5, cw - 4, 3, col)
			Draw.rect(cx + 2, cy + 2, 3, ch - 4, col)
			Draw.rect(cx + cw - 5, cy + 2, 3, ch - 4, col)
		end
		local num, jump = string.format("%02d", v), 0.0
		if glitch then num, jump = glitch.number(i, num) end
		text(num, cx + cw / 2 + jump, cy + ch / 2 - 10, 20, (locked or i == G.at_i) and INK or G.new[i] > 0 and LINE or DIM, "center", "heavy")
	end
	if win then -- over the numbers, which run on
		Draw.rect(x0 + 40, y0 + 316, W - 80, 78, { 9, 14, 22, 0.95 })
		text("ACCESS GRANTED", x0 + W / 2, y0 + 340, 34, { 90, 220, 130, 1 }, "center")
	end
	if glitch then glitch.over() return end
	if win then return end
	SLOW.hints(Draw, x0 + W / 2, y0 + H - 60, { { key = "ARROWS", pad = "DPAD", text = KEYS.code_move }, { key = "ENTER", pad = "A", text = KEYS.code_lock }, { key = "BACKSPACE", pad = "B", text = KEYS.leave } })
end
SLOW.WIRE = { on = false, hits = 0 } :: any
SLOW.WIRE_CLIP = Animation.CLIPS.work[1] -- was the clip for a button under a counter, over and over: looked funny at the alarm box (reported by the user)
function SLOW.wire_new(): ()
	local G = SLOW.WIRE
	G.w, G.sel, G.flash, G.state, G.t = {}, 1, 0.0, "play", 0.0
	local ends = { 1, 2, 3, 4, 5 }
	for i = 1, 5 do
		G.w[i] = { cut = false, live = true, t = 0.6 + math.random() * 1.6, old = 0.0, to = table.remove(ends, math.random(#ends)), run = math.random() }
	end
end
function SLOW.wire_start(ped, at: any, done: any): ()
	local G = SLOW.WIRE
	if not G.w or G.state ~= "play" then SLOW.wire_new() end
	G.on, G.at, G.done, G.wait = true, at, done, 0.25
	G.intro_len = math.clamp(tonumber(CFG.puzzle_glitch_seconds) or 0.9, 0.0, 5.0)
	G.intro, G.outro = G.intro_len, nil
	nat(N.SET_CURRENT_WEAPON, ped, 0xA2719263, true, 0, false, false, 0)
	local e = SLOW.try_at(at)
	G.hits = e.n
	if LOGS then log_("wire game: started, shocks so far: " .. G.hits) end
end
function SLOW.wire_stop(ped): ()
	local G = SLOW.WIRE
	if not G.on then return end
	G.on = false
	SLOW.place_end()
end
-- she leaves it: the sound and the glitch backwards, as at the security PC (SLOW.code_cancel)
function SLOW.wire_cancel(ped): ()
	local G = SLOW.WIRE
	if G.outro then return end
	Sound.puzzle_cancel()
	G.outro_len = math.clamp(tonumber(CFG.puzzle_glitch_out_seconds) or 0.5, 0.0, 3.0)
	if G.outro_len <= 0 then SLOW.wire_stop(ped) return end
	G.outro = G.outro_len
	if G.intro > 0 then G.outro = G.outro_len * math.clamp(1 - G.intro / G.intro_len, 0.1, 1) end
	G.intro = 0.0
end
function SLOW.wire_cut(ped): ()
	local G = SLOW.WIRE
	local w = G.w[G.sel]
	if w.cut then return end
	local left = 0
	if not w.live or w.old > 0 then
		w.cut = true
		for _, o in G.w do if not o.cut then left += 1 end end
		if left == 0 then
			G.state, G.t = "win", 1.6
			LOGN.n = 0
			if LOGS then log_("wire game: solved, shocks: " .. G.hits) end
			return
		end
		for _ = 1, 5 do
			if not G.w[G.sel].cut then break end
			G.sel = G.sel % 5 + 1
		end
		return
	end
	G.hits = SLOW.try_lost(G.at)
	G.flash = 0.5
	Sound.error()
	if G.hits < 3 then return end
	G.state, G.t = "lost", 2.4
	LOGN.n = 0
	if LOGS then log_("wire game: third shock, the alarm goes off") end
	SLOW.call_police(ped, CFG.wanted_on_alarm)
	Notice.show("trouble")
end
-- the wires go live and dead by themselves and the current runs in them: always, under the glitch as well (reported by the user: it froze as long as the glitch played)
function SLOW.wire_run(dt: number): ()
	local G = SLOW.WIRE
	if not G.w then return end
	local cuts = 0
	for _, w in G.w do if w.cut then cuts += 1 end end
	for _, w in G.w do
		if not w.cut then
			w.t -= dt
			w.old = math.max(0, w.old - dt)
			w.run = (w.run + dt * 0.9) % 1
			if w.t <= 0 then
				w.live = not w.live
				w.old = w.live and 0.07 or 0.0
				w.t = w.live and (0.9 + math.random() * 1.2) or (1.15 - cuts * 0.1)
			end
		end
	end
end
function SLOW.wire_tick(ped, x: number, y: number, z: number, dt: number): ()
	local G = SLOW.WIRE
	if not G.on then return end
	UI_KEEP.t = math.max(UI_KEEP.t, 1.0)
	if MAP.on or math.sqrt((x - G.at.x) ^ 2 + (y - G.at.y) ^ 2) > SLOW.puzzle_far("roof") + 2.0 or math.abs(z - G.at.z) > 2.0 then SLOW.wire_stop(ped) return end
	if G.state == "play" and math.sqrt((x - G.at.x) ^ 2 + (y - G.at.y) ^ 2) > SLOW.puzzle_far("roof") then SLOW.wire_cancel(ped) end -- walked away: that is leaving it, too
	if not G.on then return end
	SLOW.hold_still()
	if G.outro then
		G.outro -= dt
		if G.outro > 0 then
			if G.state == "play" then SLOW.wire_run(dt) end
			return
		end
		local won, done = G.state == "win", G.done
		if G.state ~= "play" then G.w = nil end
		SLOW.wire_stop(ped)
		if won then
			SLOW.try_won(G.at)
			if done then done() end
		end
		return
	end
	if G.intro > 0 then -- the glitch: only leaving works
		G.intro -= dt
		SLOW.wire_run(dt)
		if SLOW.leave_now() then SLOW.wire_cancel(ped) end
		return
	end
	if G.wait > 0 then
		G.wait -= dt
		SLOW.wire_run(dt)
		return
	end
	if G.state ~= "play" then
		G.t -= dt
		if G.t > 0 then return end
		G.outro_len = math.clamp(tonumber(CFG.puzzle_glitch_out_seconds) or 0.5, 0.0, 3.0)
		G.outro = G.outro_len -- it goes with the glitch as well when it is solved or lost (wished by the user); what it opens comes after that, above
		return
	end
	SLOW.wire_run(dt)
	G.flash = math.max(0, G.flash - dt)
	local function kp(k: string, b: string?): boolean return vise.input.just_pressed(k) == true or (b ~= nil and SLOW.pad_press(b)) end
	if SLOW.leave_now() then SLOW.wire_cancel(ped) return end
	local up, down = SLOW.nav(G, dt, 0.16)
	if up or down then Sound.puzzle_move() end
	if up then G.sel = (G.sel - 2) % 5 + 1 end
	if down then G.sel = G.sel % 5 + 1 end
	if G.flash <= 0 and (kp("ENTER", "A") or kp("SPACE")) then SLOW.wire_cut(ped) end
end
SLOW.WIRE_COL = { { 214, 72, 64 }, { 70, 130, 220 }, { 226, 186, 60 }, { 220, 224, 230 }, { 178, 96, 200 } }
function SLOW.wire_draw(Draw: any): ()
	local G = SLOW.WIRE
	if not G.on or not G.w then return end
	local W, H = 760, 560
	local x0, y0 = Draw.width() / 2 - W / 2, 1080 / 2 - H / 2
	local glitch = nil
	if G.outro or (G.intro or 0) > 0 then -- the same as the code puzzle: it comes with the glitch and goes with it backwards
		glitch = Hud.glitch(Draw, math.clamp(G.outro and G.outro / math.max(G.outro_len, 0.01) or 1 - G.intro / G.intro_len, 0, 1), G.outro and G.outro_len or G.intro_len, x0, y0, W, H)
		Draw = glitch
	end
	local INK, GREEN, RED, OFF = { 240, 244, 248, 1 }, { 70, 220, 120, 1 }, { 226, 58, 52, 1 }, { 58, 64, 74, 1 }
	local function text(str: string, x: number, y: number, size: number, col: any, align: string?): ()
		Draw.text(TR.t(str), x, y, { size = size / 0.7, face = "condensed", capline = true, color = col, align = align or "left" })
	end
	Draw.rect(x0, y0, W, H, { 30, 33, 38, 0.96 })
	Draw.rect(x0 + 14, y0 + 14, W - 28, H - 28, { 14, 16, 20, 1 })
	if G.flash > 0 then Draw.rect(x0 + 14, y0 + 14, W - 28, H - 28, { 255, 120, 90, G.flash * 0.7 }) end
	text("CUT ON GREEN", x0 + 40, y0 + 38, 20, INK)
	for i = 1, 3 do Draw.rect(x0 + W - 40 - (4 - i) * 34 + 8, y0 + 44, 26, 8, i <= G.hits and RED or OFF) end
	if G.state ~= "play" then
		local win = G.state == "win"
		text(win and "ALARM CUT" or "ALARM TRIGGERED", x0 + W / 2, y0 + 260, 34, win and GREEN or RED, "center")
		if glitch then glitch.over() end
		return
	end
	local xa, xd = math.floor(x0 + 116), math.floor(x0 + W - 60)
	local function row(i: number): number return math.floor(y0 + 112 + (i - 1) * 74) end
	local order = { 3, 1, 4, 2, 5 }
	for pass = 1, 2 do
	for i, w in G.w do
		local sel = i == G.sel
		if (pass == 2) ~= sel then continue end
		local c = SLOW.WIRE_COL[i]
		local ya, yb = row(i), row(w.to) + 30
		local lane = xa + 180 + order[i] * 50
		local k = w.cut and 0.4 or sel and 1 or 0.75
		local col = { math.floor(c[1] * k), math.floor(c[2] * k), math.floor(c[3] * k), 1 }
		local th = sel and not w.cut and 12 or 8
		local top, bot = math.min(ya, yb), math.max(ya, yb)
		if w.cut then
			Draw.rect(xa, ya - th / 2, 70, th, col)
			Draw.rect(xa + 110, ya - th / 2, lane - xa - 110, th, col)
		else
			Draw.rect(xa, ya - th / 2, lane - xa, th, col)
		end
		Draw.rect(lane - th / 2, top - th / 2, th, bot - top + th, col)
		Draw.rect(lane, yb - th / 2, xd - lane, th, col)
		if w.live and not w.cut then
			local l1, l2, l3 = lane - xa, bot - top, xd - lane
			local p = w.run * (l1 + l2 + l3)
			local px, py = xa + p, ya
			if p > l1 + l2 then px, py = lane + (p - l1 - l2), yb
			elseif p > l1 then px, py = lane, ya + (yb > ya and 1 or -1) * (p - l1) end
			Draw.rect(math.floor(px) - 7, math.floor(py) - 7, 14, 14, { 255, 255, 235, 1 })
		end
		Draw.rect(xd, yb - 10, 14, 20, OFF)
		Draw.shape("circle", x0 + 62, ya - 17, 34, 34, w.cut and OFF or w.live and RED or GREEN)
		if sel then
			Draw.rect(x0 + 34, ya - 26, 5, 52, INK)
			if not w.cut then Draw.rect(xa + 88, ya - 20, 4, 40, INK) end
		end
	end
	end
	if glitch then glitch.over() return end
	SLOW.hints(Draw, x0 + W / 2, y0 + H - 64, { { key = "W / S", pad = "DPAD", text = KEYS.wire_pick }, { key = "ENTER", pad = "A", text = KEYS.wire_cut }, { key = "BACKSPACE", pad = "B", text = KEYS.leave } })
end
SLOW.MIR = { on = false, cols = 9, rows = 6, time = 60.0, tries = 0 } :: any
SLOW.MIR_DIR = { { 1, 0 }, { 0, 1 }, { -1, 0 }, { 0, -1 } }
function SLOW.mir_turn(d: number, m: number): number
	if m == 1 then return ({ 4, 3, 2, 1 })[d] end
	return ({ 2, 1, 4, 3 })[d]
end
function SLOW.mir_trace(): ({ any }, boolean)
	local G = SLOW.MIR
	local c, r, d = 1, G.inrow, 1
	local pts, seen = { { 0, r } }, {}
	for _ = 1, 200 do
		if c < 1 or c > G.cols or r < 1 or r > G.rows then
			pts[#pts + 1] = { c, r }
			return pts, c == G.out[1] and r == G.out[2]
		end
		local m = G.grid[(r - 1) * G.cols + c]
		if m then
			local key = ((r - 1) * G.cols + c) * 8 + d
			if seen[key] then return pts, false end
			seen[key] = true
			pts[#pts + 1] = { c, r }
			d = SLOW.mir_turn(d, m)
		end
		c, r = c + SLOW.MIR_DIR[d][1], r + SLOW.MIR_DIR[d][2]
	end
	return pts, false
end
function SLOW.mir_step(from: any, dc: number, dr: number): any
	local G = SLOW.MIR
	local best, bs = nil, 1e9
	for _, m in G.list do
		local a = (m[1] - from[1]) * dc + (m[2] - from[2]) * dr
		local b = math.abs((m[1] - from[1]) * dr) + math.abs((m[2] - from[2]) * dc)
		if a > 0 and a + b * 2.2 < bs then best, bs = m, a + b * 2.2 end
	end
	return best
end
function SLOW.mir_easy(): boolean
	local G = SLOW.MIR
	local es = {}
	for e in G.grid do es[#es + 1] = e end
	local easy = false
	for i = 1, #es do
		G.grid[es[i]] = 3 - G.grid[es[i]]
		for k = i, #es do
			if k > i then G.grid[es[k]] = 3 - G.grid[es[k]] end
			local _, hit = SLOW.mir_trace()
			if k > i then G.grid[es[k]] = 3 - G.grid[es[k]] end
			if hit then easy = true break end
		end
		G.grid[es[i]] = 3 - G.grid[es[i]]
		if easy then return true end
	end
	return false
end
function SLOW.mir_try(turns: number): boolean
	local G = SLOW.MIR
	G.inrow = math.random(1, G.rows)
	local way, grid = {}, {}
	local c, r, d = 1, G.inrow, 1
	local function id(a: number, b: number): number return (b - 1) * G.cols + a end
	for t = 1, turns do
		local go = math.random(1, 4)
		for _ = 1, go do
			if grid[id(c, r)] then return false end
			way[id(c, r)] = true
			c, r = c + SLOW.MIR_DIR[d][1], r + SLOW.MIR_DIR[d][2]
			if c < 1 or c > G.cols or r < 1 or r > G.rows then return false end
		end
		if way[id(c, r)] or grid[id(c, r)] then return false end
		local m = math.random(1, 2)
		grid[id(c, r)] = m
		d = SLOW.mir_turn(d, m)
		c, r = c + SLOW.MIR_DIR[d][1], r + SLOW.MIR_DIR[d][2]
		if t < turns and (c < 1 or c > G.cols or r < 1 or r > G.rows) then return false end
	end
	while c >= 1 and c <= G.cols and r >= 1 and r <= G.rows do
		if grid[id(c, r)] then return false end
		way[id(c, r)] = true
		c, r = c + SLOW.MIR_DIR[d][1], r + SLOW.MIR_DIR[d][2]
	end
	if c < 1 then return false end
	G.out, G.grid = { c, r }, grid
	local extra = 0
	for _ = 1, 60 do
		local e = math.random(G.cols * G.rows)
		if extra < 4 and not grid[e] and not way[e] then grid[e] = math.random(1, 2) extra += 1 end
	end
	G.list = {}
	for e in grid do G.list[#G.list + 1] = { (e - 1) % G.cols + 1, math.floor((e - 1) / G.cols) + 1 } end
	local pts, ok = SLOW.mir_trace()
	if not ok or #pts < turns + 2 then return false end
	local reach, open = { [1] = true }, { 1 }
	while #open > 0 do
		local m = G.list[table.remove(open)]
		for _, v in SLOW.MIR_DIR do
			local n = SLOW.mir_step(m, v[1], v[2])
			if n then
				local i = table.find(G.list, n)
				if i and not reach[i] then reach[i] = true open[#open + 1] = i end
			end
		end
	end
	for i in G.list do if not reach[i] then return false end end
	for _ = 1, 20 do
		local wrong = 0
		for e, m in grid do
			local n = math.random(1, 2)
			if n ~= m and not way[e] then wrong += 1 end
			grid[e] = n
		end
		local _, done = SLOW.mir_trace()
		if not done and wrong >= 3 and not SLOW.mir_easy() then return true end
	end
	return false
end
-- Puzzle generation is deliberately incremental: never spend thousands of
-- random retries inside the key-press callback / one game tick.
function SLOW.mir_new(): ()
	local G = SLOW.MIR
	G.grid, G.list, G.sel, G.out = nil, nil, nil, nil
	G.tries, G.left, G.state, G.t = 0, G.time, "loading", 0.0
end
function SLOW.mir_fallback(): ()
	local G = SLOW.MIR
	-- Guaranteed two-turn route: enter from the left at row 3, turn down at
	-- (3,3), then turn right at (3,5) and exit on row 5. Extra mirrors are
	-- distractions only; the solution path remains valid and deterministic.
	G.inrow, G.out = 3, { G.cols + 1, 5 }
	G.grid = {
		[(3 - 1) * G.cols + 3] = 2,
		[(5 - 1) * G.cols + 3] = 2,
		[(1 - 1) * G.cols + 6] = 1,
		[(2 - 1) * G.cols + 8] = 2,
		[(6 - 1) * G.cols + 2] = 1,
		[(6 - 1) * G.cols + 7] = 2,
	}
	G.list = {}
	for e in G.grid do G.list[#G.list + 1] = { (e - 1) % G.cols + 1, math.floor((e - 1) / G.cols) + 1 } end
	table.sort(G.list, function(a, b) return (a[2] - 1) * G.cols + a[1] < (b[2] - 1) * G.cols + b[1] end)
end
function SLOW.mir_start(ped, at: any, done: any): ()
	local G = SLOW.MIR
	SLOW.mir_new()
	SLOW.gun_away(ped)
	local e = SLOW.try_at(at)
	G.lost, G.left = e.n, e.left or G.time
	G.on, G.at, G.done, G.wait = true, at, done, 0.25
	G.intro_len, G.intro, G.outro = math.clamp(tonumber(CFG.puzzle_glitch_seconds) or 0.9, 0.0, 5.0), 0.0, nil -- the intro begins when they are set up
	nat(N.SET_CURRENT_WEAPON, ped, 0xA2719263, true, 0, false, false, 0)
	if LOGS then log_("mirror game: started") end -- the mirrors are set up later, in mir_tick
end
function SLOW.mir_stop(ped): ()
	local G = SLOW.MIR
	if not G.on then return end
	G.on = false
	if G.state == "play" then SLOW.try_left(G.at, G.left) end
	SLOW.place_end()
	SLOW.gun_back(ped)
end
-- she leaves it: the sound and the glitch backwards, as at the other two
function SLOW.mir_cancel(ped): ()
	local G = SLOW.MIR
	if G.outro then return end
	if G.state ~= "win" then Sound.puzzle_cancel() end
	G.outro_len = math.clamp(tonumber(CFG.puzzle_glitch_out_seconds) or 0.5, 0.0, 3.0)
	G.outro = G.outro_len
	if G.intro > 0 then G.outro = G.outro_len * math.clamp(1 - G.intro / G.intro_len, 0.1, 1) end
	G.intro = 0.0
end
function SLOW.mir_tick(ped, x: number, y: number, z: number, dt: number): ()
	local G = SLOW.MIR
	if not G.on then return end
	UI_KEEP.t = math.max(UI_KEEP.t, 1.0)
	local away = math.sqrt((x - G.at.x) ^ 2 + (y - G.at.y) ^ 2)
	if MAP.on or away > SLOW.puzzle_far("server") + 2.0 or math.abs(z - G.at.z) > 2.0 then SLOW.mir_stop(ped) return end
	if away > SLOW.puzzle_far("server") then
		if G.state == "loading" then SLOW.mir_stop(ped) return end
		SLOW.mir_cancel(ped)
	end
	if G.state == "loading" then
		if SLOW.leave_now() then SLOW.mir_stop(ped) return end
		local ready = false
		-- A tiny fixed budget per frame keeps generation from blocking input,
		-- rendering, or the rest of the VISE script tick.
		for _ = 1, 2 do
			G.tries += 1
			if SLOW.mir_try(6) then ready = true break end
			if G.tries >= 48 then
				SLOW.mir_fallback()
				ready = true
				if LOGS then log_("mirror game: bounded generator used safe fallback") end
				break
			end
		end
		if ready then
			G.sel, G.left, G.state, G.t = G.list[1], G.time, "play", 0.0
			local pts = SLOW.mir_trace()
			for _, m in G.list do if pts[2] and m[1] == pts[2][1] and m[2] == pts[2][2] then G.sel = m end end
			G.intro = G.intro_len
			if LOGS then log_("mirror game: puzzle ready after " .. G.tries .. " bounded attempt(s)") end
		end
		return
	end
	SLOW.hold_still()
	G.run = ((G.run or 0.0) + dt * 0.45) % 1 -- the light that runs along the laser, under the glitch as well
	if G.outro then
		G.outro -= dt
		if G.outro > 0 then return end
		local win, done = G.state == "win", G.done
		SLOW.mir_stop(ped)
		G.outro = nil
		if win then SLOW.try_won(G.at) end
		if win and done then done() end
		return
	end
	if G.intro > 0 then -- the glitch: no time runs, only leaving works
		G.intro -= dt
		if SLOW.leave_now() then SLOW.mir_cancel(ped) end
		return
	end
	if G.wait > 0 then G.wait -= dt return end
	if G.state ~= "play" then
		G.t -= dt
		if G.t > 0 then return end
		G.outro_len = math.clamp(tonumber(CFG.puzzle_glitch_out_seconds) or 0.5, 0.0, 3.0)
		G.outro = G.outro_len -- solved or lost: it goes with the glitch (wished by the user); what it opens comes after that, above
		return
	end
	local function kp(k: string, b: string?): boolean return vise.input.just_pressed(k) == true or (b ~= nil and SLOW.pad_press(b)) end
	if SLOW.leave_now() then SLOW.mir_cancel(ped) return end
	local to = nil
	local up, down, left, right = SLOW.nav(G, dt, 0.18)
	if up then to = SLOW.mir_step(G.sel, 0, -1) end
	if down then to = SLOW.mir_step(G.sel, 0, 1) end
	if left then to = SLOW.mir_step(G.sel, -1, 0) end
	if right then to = SLOW.mir_step(G.sel, 1, 0) end
	G.sel = to or G.sel
	if kp("ENTER", "A") or kp("SPACE") then
		local e = (G.sel[2] - 1) * G.cols + G.sel[1]
		G.grid[e] = 3 - G.grid[e]
		local _, hit = SLOW.mir_trace()
		if hit then
			G.state, G.t = "win", 1.8
			LOGN.n = 0
			if LOGS then log_(string.format("mirror game: solved with %.0f s left", G.left)) end
			return
		end
	end
	G.left -= dt
	if G.left <= 0 then
		G.left, G.state, G.t = 0, "lost", 2.2
		LOGN.n = 0
		G.lost = SLOW.try_lost(G.at)
		if LOGS then log_("mirror game: out of time, " .. G.lost .. " of 3") end
	end
end
-- Reuse the original ZED circular ring atlas for the camera-chip loading state.
-- The atlas is shared visually with the established drill gauge; decode one texture
-- per HUD draw to avoid introducing a startup hitch.
local MIR_LOAD_RING = { fill = nil :: any, zone = nil :: any, next = 1, wait = 0.0, phase = 0.0 }
local MIR_RING_FILES = {
	{ key = "fill", file = "ZED_Images/ring_fill.png", name = "ZED_Bank_ring_fill" },
	{ key = "zone", file = "ZED_Images/ring_zone.png", name = "ZED_Bank_ring_zone" },
}
local MIR_RING_COLOR = { 0, 0, 0, 1 }
local MIR_RING_UV = { 0, 0, 0, 0 }
local function mir_ring_cell(Draw: any, pic: any, x: number, y: number, R: number, q: number, anchor: number, n: number, k: number, alpha: number, color: any): ()
	if k < 1 then return end
	local idx = (q * 2 + anchor) * n + (k - 1)
	local u1, v1 = ((idx % 16) * 128 + 2) / 2048, ((idx // 16) * 128 + 2) / 2048
	MIR_RING_COLOR[1], MIR_RING_COLOR[2], MIR_RING_COLOR[3], MIR_RING_COLOR[4] = color[1], color[2], color[3], (color[4] or 1) * alpha
	MIR_RING_UV[1], MIR_RING_UV[2], MIR_RING_UV[3], MIR_RING_UV[4] = u1, v1, u1 + 124 / 2048, v1 + 124 / 2048
	Draw.image(pic, x, y, R, R, MIR_RING_COLOR, MIR_RING_UV)
end
local function mir_ring_arc(Draw: any, pic: any, cx: number, cy: number, R: number, f0: number, f1: number, color: any, alpha: number): ()
	local n = 32
	for q = 0, 3 do
		local qa = q * 0.25
		local a, b = math.max(f0, qa), math.min(f1, qa + 0.25)
		if b - a > 1e-4 then
			local len = (b - a) * 4
			local count = len * n
			local whole = math.floor(count)
			local frac = count - whole
			local x = (q == 2 or q == 3) and cx - R or cx
			local y = (q == 0 or q == 3) and cy - R or cy
			mir_ring_cell(Draw, pic, x, y, R, q, (a <= qa + 1e-6) and 0 or 1, n, math.min(whole, n), alpha, color)
			if frac > 0.01 and whole < n then mir_ring_cell(Draw, pic, x, y, R, q, (a <= qa + 1e-6) and 0 or 1, n, whole + 1, alpha * frac, color) end
		end
	end
end
local function mir_ring_load_one(): ()
	-- Prefer the main HUD's already-loaded atlases (decoded once, same textures).
	local shared = SLOW.GRING
	if shared and shared.fill and shared.zone then
		MIR_LOAD_RING.fill, MIR_LOAD_RING.zone = shared.fill, shared.zone
		MIR_LOAD_RING.next = #MIR_RING_FILES + 1
		return
	end
	if SLOW.ring_ready then
		pcall(SLOW.ring_ready, 1 / 60)
		return
	end
	if MIR_LOAD_RING.next > #MIR_RING_FILES then return end
	local g = (vise :: any).gameui
	if not (g and g.picture_load) then MIR_LOAD_RING.next = #MIR_RING_FILES + 1 return end
	local item = MIR_RING_FILES[MIR_LOAD_RING.next]
	local ok, key = pcall(g.picture_load, item.file, item.name)
	if ok and type(key) == "string" then
		MIR_LOAD_RING[item.key] = { key = key, name = item.name }
		MIR_LOAD_RING.next += 1
	else
		MIR_LOAD_RING.next += 1
		if LOGS then log_("[ZED_BankHeist] original loading ring texture unavailable: " .. item.file) end
	end
end
function SLOW.mir_draw(Draw: any): ()
	local G = SLOW.MIR
	if not G.on then return end
	local cell = 72
	if G.state == "loading" then
		mir_ring_load_one()
		MIR_LOAD_RING.phase = (MIR_LOAD_RING.phase + 0.012) % 1
		local cx, cy = Draw.width() / 2, 1080 / 2
		local progress = math.clamp(G.tries / 48, 0, 1)
		local R, size = 62, 124
		local WHITE = { 242, 242, 246, 1 }
		local PINK = { 244, 92, 166, 1 }
		local MUTED = { 160, 160, 172, 1 }
		Draw.shape("circle", cx - 48, cy - 48, 96, 96, { 10, 10, 14, 0.78 })
		if MIR_LOAD_RING.fill then
			mir_ring_arc(Draw, MIR_LOAD_RING.fill, cx, cy, R, 0, 1, { 74, 74, 84, 1 }, 0.92)
			if progress > 0 then mir_ring_arc(Draw, MIR_LOAD_RING.fill, cx, cy, R, 0, progress, PINK, 1) end
		else
			Draw.shape("ring", cx - 54, cy - 54, 108, 108, { 74, 74, 84, 1 })
			if progress > 0 then Draw.shape("ring", cx - 54, cy - 54, 108, 108, PINK) end
		end
		if MIR_LOAD_RING.zone then
			local q = math.floor(MIR_LOAD_RING.phase * 4) * 0.25
			mir_ring_arc(Draw, MIR_LOAD_RING.zone, cx, cy, R, q + 0.025, q + 0.105, WHITE, 0.95)
		end
		local pct = math.floor(progress * 100)
		Draw.text(tostring(pct) .. "%", cx, cy - 13, { size = 25, face = "heavy", align = "center", color = WHITE })
		Draw.text("CAMERA ACCESS", cx, cy + 91, { size = 19, face = "condensed", align = "center", capline = true, color = WHITE })
		Draw.text("INITIALIZING MIRROR ROUTING", cx, cy + 119, { size = 13, face = "condensed", align = "center", capline = true, color = MUTED })
		Draw.text("KEEP POSITION  /  X TO CANCEL", cx, cy + 151, { size = 12, face = "condensed", align = "center", color = MUTED })
		return
	end
	if not G.grid then return end
	local W, H = cell * G.cols + 190, cell * G.rows + 190
	local x0, y0 = math.floor(Draw.width() / 2 - W / 2), math.floor(1080 / 2 - H / 2)
	local glitch = nil
	if G.outro or (G.intro or 0) > 0 then -- the same as the other two: it comes with the glitch and goes with it backwards
		glitch = Hud.glitch(Draw, math.clamp(G.outro and G.outro / math.max(G.outro_len, 0.01) or 1 - G.intro / G.intro_len, 0, 1), G.outro and G.outro_len or G.intro_len, x0, y0, W, H)
		Draw = glitch
	end
	local INK, GREEN, RED, LINE = { 240, 244, 248, 1 }, { 70, 220, 120, 1 }, { 226, 58, 52, 1 }, { 90, 200, 210, 1 }
	local function text(str: string, x: number, y: number, size: number, col: any, align: string?): ()
		Draw.text(TR.t(str), x, y, { size = size / 0.7, face = "condensed", capline = true, color = col, align = align or "left" })
	end
	Draw.rect(x0, y0, W, H, { 9, 14, 22, 0.95 })
	Draw.rect(x0, y0, W, 4, LINE)
	text("REACH THE CAMERA CHIP", x0 + 40, y0 + 28, 20, INK)
	for i = 1, 3 do Draw.rect(x0 + W - 40 - (4 - i) * 34 + 8, y0 + 34, 26, 8, i <= (G.lost or 0) and RED or { 62, 68, 80, 1 }) end
	local p = math.clamp(G.left / G.time, 0, 1)
	Draw.rect(x0 + 40, y0 + 66, W - 80, 8, { 36, 44, 56, 1 })
	if p > 0 then Draw.rect(x0 + 40, y0 + 66, math.floor((W - 80) * p), 8, p < 0.25 and RED or LINE) end
	local gx, gy = x0 + 95, y0 + 98
	local function mid(c: number, r: number): (number, number) return gx + (c - 1) * cell + cell / 2, gy + (r - 1) * cell + cell / 2 end
	Draw.rect(gx, gy, cell * G.cols, cell * G.rows, { 16, 23, 34, 1 })
	for i = 1, G.cols - 1 do Draw.rect(gx + i * cell, gy, 1, cell * G.rows, { 30, 40, 54, 1 }) end
	for i = 1, G.rows - 1 do Draw.rect(gx, gy + i * cell, cell * G.cols, 1, { 30, 40, 54, 1 }) end
	local win = G.state == "win"
	local sx, sy = mid(G.sel[1], G.sel[2])
	Draw.rect(sx - 33, sy - 33, 66, 66, { 40, 58, 78, 1 })
	Draw.rect(sx - 33, sy + 30, 66, 4, LINE)
	local pts = SLOW.mir_trace()
	for pass = 1, 2 do
		local th = pass == 1 and 10 or 4
		local col = win and (pass == 1 and { 24, 110, 62, 1 } or { 150, 255, 190, 1 }) or (pass == 1 and { 130, 26, 30, 1 } or { 255, 120, 110, 1 })
		for i = 1, #pts - 1 do
			local ax, ay = mid(pts[i][1], pts[i][2])
			local bx, by = mid(pts[i + 1][1], pts[i + 1][2])
			ax, bx = math.clamp(ax, gx - 26, gx + cell * G.cols + 26), math.clamp(bx, gx - 26, gx + cell * G.cols + 26)
			ay, by = math.clamp(ay, gy - 14, gy + cell * G.rows + 14), math.clamp(by, gy - 14, gy + cell * G.rows + 14)
			Draw.rect(math.min(ax, bx) - th / 2, math.min(ay, by) - th / 2, math.abs(bx - ax) + th, math.abs(by - ay) + th, col)
		end
	end
	do -- the light that runs along the laser: something moves here too, always
		local long, at = 0.0, {}
		for i, q in pts do
			local ax, ay = mid(q[1], q[2])
			at[i] = { math.clamp(ax, gx - 26, gx + cell * G.cols + 26), math.clamp(ay, gy - 14, gy + cell * G.rows + 14) }
			if i > 1 then long += math.abs(at[i][1] - at[i - 1][1]) + math.abs(at[i][2] - at[i - 1][2]) end
		end
		for k = 0, 2 do
			local left = (((G.run or 0.0) + k / 3) % 1) * long
			for i = 2, #at do
				local a, b = at[i - 1], at[i]
				local l = math.abs(b[1] - a[1]) + math.abs(b[2] - a[2])
				if left <= l and l > 0 then
					Draw.rect(a[1] + (b[1] - a[1]) * left / l - 5, a[2] + (b[2] - a[2]) * left / l - 5, 10, 10, win and { 225, 255, 235, 1 } or { 255, 235, 225, 1 })
					break
				end
				left -= l
			end
		end
	end
	local ix, iy = mid(0, G.inrow)
	Draw.rect(ix - 16, iy - 18, 32, 36, { 120, 134, 150, 1 })
	Draw.rect(ix + 16, iy - 7, 10, 14, RED)
	local ox, oy = mid(G.out[1], G.out[2])
	oy = math.clamp(oy, gy - 16, gy + cell * G.rows + 16)
	ox = math.clamp(ox, gx, gx + cell * G.cols + 34)
	Draw.rect(ox - 17, oy - 17, 34, 34, win and GREEN or { 226, 186, 60, 1 })
	Draw.rect(ox - 9, oy - 9, 18, 18, { 16, 23, 34, 1 })
	for e, m in G.grid do
		local cx, cy = mid((e - 1) % G.cols + 1, math.floor((e - 1) / G.cols) + 1)
		local col = (cx == sx and cy == sy) and { 255, 255, 255, 1 } or { 150, 186, 206, 1 }
		for i = -4, 4 do Draw.rect(cx + i * 5 - 4, cy + (m == 1 and -i or i) * 5 - 4, 8, 8, col) end
	end
	if win or G.state == "lost" then
		Draw.rect(x0 + 60, y0 + H / 2 - 44, W - 120, 88, { 9, 14, 22, 0.95 })
		text(win and "RECORDINGS WIPED" or (G.lost or 0) >= 3 and "SYSTEM LOCKED" or "CAMERAS STILL ON", x0 + W / 2, y0 + H / 2 - 16, 32, win and GREEN or RED, "center")
	end
	if glitch then glitch.over() return end
	SLOW.hints(Draw, x0 + W / 2, y0 + H - 50, { { key = "WASD", pad = "DPAD", text = KEYS.mirror_pick }, { key = "ENTER", pad = "A", text = KEYS.mirror_turn }, { key = "BACKSPACE", pad = "B", text = KEYS.leave } })
end
end
