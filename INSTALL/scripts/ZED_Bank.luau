-- ============================================================================
-- REFERENCE-ONLY WARNING (for AIs and modders): "reference/BANK HEIST MOD (ORIGINAL)/" is an untouched copy of
-- Bank Heist Mod v1.1.0 by SIEMIPIER, kept ONLY to compare against. This repository builds a CUSTOM version
-- (ZED_BankHeist). Never edit, load or "restore to match" that folder; differences from it are intentional.
-- Read "reference/BANK HEIST MOD (ORIGINAL)/README.md" and AI_MODDING_CONTEXT.md first.
-- ============================================================================
-- ============================================================================
-- KEROSENE DATABASE REFERENCE (for AIs and modders)
-- Kerosene (https://github.com/ACDevkit/Kerosene, v0.15.0-alpha, GTA VI build 1.0.2.1) ships plain-text game
-- databases that can be READ as reference data. Kerosene is NOT a runtime
-- dependency of this mod; only look values up, then paste them in as constants
-- and verify them in game (the game, not the list, is the final authority).
--   https://raw.githubusercontent.com/ACDevkit/Kerosene/main/data/
--   peds.txt              category|model name            (ped models; key = mm3_64 of the lower-case name)
--   vehicles.txt          category|model name            (all 327 vehicle models)
--   weapons.txt           0xHASH|name|category|maker|class|caliber (+ variant rows)
--   items.txt             0xHASH|name|category|group     (inventory/loot items)
--   objects.txt           category|prop model name       (props seen in game; not exhaustive)
--   vehicle_parts.txt     S|slot hash|group|name, P|item hash|name, K|model|kit|name|presets
--   vehicle_model_parts.txt  model|item hashes           (parts each model's kits use)
--   locations.txt         id|x|y|z|region|district|category|flags|name|area  (map places)
--   locations_surveyed.txt  id|x|y|z|heading             (hotel/door positions)
--   locales/en-US.ini     every English display name and key (other locales alongside)
--   research/*.md         reverse-engineering notes (wanted, heat, vehicles, weapons, bodyguards/POLICE.md ...)
-- Useful here: main script: ped/vehicle/weapon model keys, locations.txt for bank coordinates, locales/en-US.ini for display names.
-- ============================================================================
-- ============================================================================
-- GTA VI + VISE MOD — AI / MODDER CONTEXT (MANDATORY)
-- This is a GRAND THEFT AUTO VI single-player mod built for VISE (VI Script
-- Extender). It is NOT a GTA V, GTA Online, or FiveM mod.
-- Framework: https://github.com/letilav0/VISE
-- ALWAYS check the latest upstream VISE main branch and current SDK/docs before
-- relying on VISE APIs. Do not rely on stale releases, cached examples, or memory.
-- Use GTA VI + current VISE APIs, natives, hashes, signatures, task behavior,
-- entity handles and runtime semantics only; verify before implementing.
-- Never import GTA V/FiveM APIs or assumptions. Preserve existing ZED_BankHeist
-- integrations and flows. Mark unverified behavior honestly.
-- Latest upstream is a moving target: re-check https://github.com/letilav0/VISE
-- for every relevant inquiry; do not treat any recorded commit as permanently latest.
-- ============================================================================
 
-- ============================================================================
-- AI / MAINTAINER REFERENCE — THIS MOD RUNS ON VISE (VI SCRIPT EXTENDER).
-- Framework: https://github.com/letilav0/VISE
-- Current API/types: https://github.com/letilav0/VISE/blob/main/sdk/luau/vise.d.luau
-- Modding guide: https://github.com/letilav0/VISE/blob/main/docs/modding-guide.md
-- Luau cookbook: https://github.com/letilav0/VISE/blob/main/docs/luau-cookbook.md
-- Gameplay libraries: https://github.com/letilav0/VISE/blob/main/docs/gameplay-libs.md
-- GTA VI vehicle paints: https://github.com/letilav0/VISE/blob/main/docs/re-deep/vehicle-paints-cosmetics-1.0.2.1.md
-- Changelog/releases: https://github.com/letilav0/VISE/blob/main/CHANGELOG.md
--
-- MANDATORY FOR EVERY FUTURE AI INQUIRY OR CODE CHANGE:
-- 1) Treat VISE as the actual host/runtime, not generic Lua, ScriptHook-V,
--    FiveM, or GTA V. Before changing any VISE API, native wrapper, signature,
--    lifecycle, module, or behavior, inspect CURRENT VISE main and latest
--    stable release/docs above. Never rely only on old memory or assumptions.
-- 2) Verify exact API names, argument counts, return types, native names and
--    signature slots against the current VISE Luau SDK/types and source.
--    Native calls belong inside vise.on_tick and must use VISE's marshaler.
--    Entity handles are raw 16-byte strings and use the "h" signature slot;
--    do not treat them as ordinary i32 values. Use "buf" only for documented
--    buffer-pointer arguments and preserve the native's exact buffer layout.
-- 3) VISE v1.2.1 reference: vise.audio.play(path) takes ONE argument and
--    returns boolean. vise.audio.play_at(path,x,y,z,opts?) is spatial 3D audio
--    and returns a numeric playback id. 2D play() has no volume parameter;
--    use play_at() when per-sound volume or spatial positioning is required.
--    Re-check the latest SDK because APIs may evolve.
-- 4) Use VISE's built-in Luau hot-reload watcher. Do not invent or call
--    undocumented APIs such as vise.fs, vise.scripts.reload, or vise.on.
--    Add an API only after confirming it exists in current SDK/source.
-- 5) Verify gameplay natives against VISE's current GTA VI build/profile and
--    documented ABI. Preserve pcall/error handling, tick-thread restrictions,
--    cleanup, and native ownership/lifecycle rules. GTA VI 1.0.2.1 removed
--    classic GTA V vehicle colour/mod setters; use catalog-backed mod items
--    only with a verified item hash. Never guess a paint hash.
-- 6) Preserve the protected native helicopter map-blip and red-zone blink
--    implementations unless explicitly asked to change them. Red-zone blinking
--    must retain one BLIP_ADD_FOR_RADIUS handle and toggle GTA VI's verified
--    blip_modifier_hidden (0xB946AEF0) with MAP::BLIP_ADD_MODIFIER /
--    MAP::BLIP_REMOVE_MODIFIER; never remove/recreate the circle per blink.
--    Never replace working native behavior with guessed substitutes.
-- 7) Report implemented, statically/runtime verified, and in-game-unverified
--    work separately. Never claim an untested feature works.
--
-- Latest compatibility audit recorded: VISE v1.2.1 (2026-12-29),
-- upstream main commit add83ec4e47a6b3587b64420a4822de003b539fc.
-- This is an audit marker, NOT a permanent version pin; always re-check VISE.
-- ============================================================================
-- ZED_BankHeist source credit: https://github.com/SIEMIPIER/Bank-Heist-Mod
-- Original Bank Heist Mod source provided by SIEMIPIER; credit retained here.
local RELEASE = true
local MOD_VERSION = "1.0.26"

-- THE MOTHER FILE: settings, natives, log and small helpers live in lib/ZED_Bank_core.luau; every other file requires the same one.
local Core = require("ZED_Bank_core")
local CFG, N, log_, nat, dist, player = Core.CFG, Core.N, Core.log, Core.nat, Core.dist, Core.player
for _, k in ipairs({ "key_ring_left", "key_ring_right", "key_stop", "key_drill", "key_interact" }) do
	CFG[k] = string.upper(tostring(CFG[k] or ""))
end

log_("BUILD 2026-12-30.33: shop, vaults and bank state in their own files (nothing else changed)") -- raise with every release, tells which files run

local VAULTS = Core.VAULTS


local S = Core.S

-- Screen: lib/ZED_Bank_hud.luau (words and layout to edit are at its top). After the key names above are in capitals, it binds one of them.
local Hud = require("ZED_Bank_hud")
local TEXT = Hud.TEXT
local UI, STATUS, HACK, ACQ = Hud.UI, Hud.STATUS, Hud.HACK, Hud.ACQ
local toast, notice = Hud.toast, Hud.notice

-- Every prompt of the mod: lib/ZED_Bank_custom_prompt.luau
local CustomPrompt = require("ZED_Bank_custom_prompt") -- a mistake in that file stops this version here; after a hot reload VISE keeps the running one
if not UI or not CustomPrompt.ready() then
	vise.log("[ZED_BankHeist] ZED_BankHeist needs VISE 0.9 or newer (its ui_kit / prompt_helpers scripts are missing) - not started.")
	return
end
local WP: { [string]: any } = CustomPrompt.slots
for _, name in { "drill", "pc", "kit", "box", "buy" } do CustomPrompt.slot(name) end
local DRILL_P = WP.drill
local wp_drop, world_prompt = CustomPrompt.drop, CustomPrompt.show
local function drill_prompt(vi: number, door: any, text: string, dt: number): boolean
	return world_prompt("drill", vi, door, 0.7, 0.35, text, dt)
end

-- Yasmani: lib/ZED_Bank_shop.luau. Shop.SHOP (where she is) and Shop.save_kit can change, so they are always used through Shop.
local Shop = require("ZED_Bank_shop")
local KIT, YAS, COUNTER, HAND, STORY, PICK_SPOT = Shop.KIT, Shop.YAS, Shop.COUNTER, Shop.HAND, Shop.STORY, Shop.PICK_SPOT
local yas_say, yas_give, yas_tick, yas_open_list = Shop.yas_say, Shop.yas_give, Shop.yas_tick, Shop.yas_open_list
-- The banks and their vault doors: lib/ZED_Bank_vaults.luau
local Vaults = require("ZED_Bank_vaults")
local OPENED, find_door, open_door, nearest_vault = Vaults.OPENED, Vaults.find_door, Vaults.open_door, Vaults.nearest_vault
local in_bank_interior = Vaults.in_bank_interior
local DOOR_KEEP_T = 0
-- Robbed banks, cooldown, heat, getaway, loaded saves: lib/ZED_Bank_bank_state.luau
local State = require("ZED_Bank_bank_state")
local GUARD, save_state = State.GUARD, State.save_state


local UI_KEEP = 0.0
local SLOW = Core.SLOW
local function is_jason(ped): boolean
	SLOW.jn -= 1
	if SLOW.jn > 0 then return SLOW.jv end
	SLOW.jn = 30
	local m = nat(N.GET_ENTITY_MODEL, ped)
	SLOW.jv = type(m) == "string" and string.upper(string.sub(m, 3)) == string.upper(string.sub(CFG.jason_model, 3))
	return SLOW.jv
end

local DrillModule = require("ZED_Bank_runtime_drills")
local Drill = DrillModule()
local DRILL_DICT, DRILL_CLIPS = Drill.DRILL_DICT, Drill.DRILL_CLIPS
local DRILL_ENTER, DRILL_EXIT = Drill.DRILL_ENTER, Drill.DRILL_EXIT
local j32, ANIM_VARIANTS, ANIM_BLEND = Drill.j32, Drill.ANIM_VARIANTS, Drill.ANIM_BLEND
local anim_params, ANIM_STATE = Drill.anim_params, Drill.ANIM_STATE
local wait_clip, play_drill_anim = Drill.wait_clip, Drill.play_drill_anim

local DRILL_PROP_KEY = Core.DRILL_PROP_KEY
local DRILL_PROP_CLIP = "drill_loop_drill"
local PROP = { ent = nil, at = nil, fresh = nil :: boolean? }
local ANCHOR = nil
local function anchor_offset(side: number, fwd: number, up: number): (number, number, number)
	local a = ANCHOR :: any
	local fx, fy = -math.sin(a.h), math.cos(a.h)
	local rx, ry = math.cos(a.h), math.sin(a.h)
	return a.x + rx * side + fx * fwd, a.y + ry * side + fy * fwd, a.z + up
end

local ROT_DEG: boolean? = nil
do
	local ok, u = pcall(vise.storage.get, "rot_unit")
	if ok and u == "deg" then ROT_DEG = true else ROT_DEG = false end
end
local function apply_drill_rot(h, ped_heading: number): ()
	local yaw = ped_heading + math.rad(CFG.drill_yaw)
	nat(N.SET_ENTITY_HEADING, h, yaw)
	if CFG.drill_pitch == 0 and CFG.drill_roll == 0 then return end
	if ROT_DEG == nil then
		vise.wait(0)
		local _, _, rz0 = nat(N.GET_ROT, h, 2)
		local yd = math.deg(yaw)
		if type(rz0) == "number" then
			local dd = (rz0 - yd) % 360
			if math.abs(rz0) > 6.3 or ((dd < 2 or dd > 358) and math.abs(yd) > 20) then
				ROT_DEG = true
			elseif math.abs(math.abs((rz0 - yaw + math.pi) % (2 * math.pi) - math.pi)) < 0.03 and math.abs(yaw) > 0.4 then
				ROT_DEG = false
			end
			if ROT_DEG ~= nil then
				pcall(vise.storage.set, "rot_unit", ROT_DEG and "deg" or "rad")
				log_("drill rotation unit: " .. (ROT_DEG and "degrees" or "radians"))
			end
		end
	end
	local degrees = ROT_DEG ~= false
	local rz = degrees and math.deg(yaw) or yaw
	local pt, rl = CFG.drill_pitch, CFG.drill_roll
	if not degrees then pt, rl = math.rad(pt), math.rad(rl) end
	pcall(vise.native.call, N.SET_ROT[1], N.SET_ROT[2], h, pt, rl, rz, 2, true)
end

local function spawn_drill_prop(ped): ()
	if not CFG.drill_prop then return end
	local okr, res = pcall(vise.native.resolve, "VISE::_CREATE_OBJECT")
	if not okr or not res then
		log_("drill prop: VISE::_CREATE_OBJECT not available (VISE older than 0.5.2)")
		return
	end
	do
		local ax, ay, az = nat(N.GET_ENTITY_COORDS, ped, true)
		if type(ax) ~= "number" then return end
		local hh = ANCHOR and ANCHOR.h or (nat(N.GET_ENTITY_HEADING, ped) or 0.0)
		ANCHOR = { x = ax, y = ay, z = az, h = hh }
		local v = S.vault and VAULTS[S.vault]
		if v then
			local rx, ry = math.cos(v.door.h), math.sin(v.door.h)
			local lat = (ax - v.door.x) * rx + (ay - v.door.y) * ry - CFG.stand_side
			if math.abs(lat) > 0.05 then
				ANCHOR.x, ANCHOR.y, ANCHOR.h = ax - lat * rx, ay - lat * ry, v.door.h
				nat(N.SET_COORDS, ped, ANCHOR.x, ANCHOR.y, az, false, false, false, 0.0)
				nat(N.SET_ENTITY_HEADING, ped, v.door.h)
				if ANIM_STATE.playing and ANIM_STATE.clip ~= "" then
					nat(N.PLAY_SCRIPTED_ANIM, ped, anim_params(j32(DRILL_DICT), j32(ANIM_STATE.clip), { name = "loop", dur = -1, flags = 1 }))
				end
				log_(string.format("kneel: sideways correction %.2f m", -lat))
			end
		end
	end
	local px, py, pz = anchor_offset(CFG.drill_side, CFG.drill_fwd, CFG.drill_up)
	local ox, oy, oz = ANCHOR.x, ANCHOR.y, ANCHOR.z
	do
		Vaults.last_hit = nil
		Vaults.ray_flags = -1
		find_door(ped, { x = ox, y = oy, z = oz, h = ANCHOR.h })
		Vaults.ray_flags = nil
		local hp = Vaults.last_hit
		if hp and (hp[1] ~= 0 or hp[2] ~= 0) then
			local dx, dy = hp[1] - ox, hp[2] - oy
			local d = math.sqrt(dx * dx + dy * dy)
			if d > 0.1 and d < 2.5 then
				px, py = hp[1] - dx / d * CFG.drill_gap, hp[2] - dy / d * CFG.drill_gap
				if CFG.kneel_dist and math.abs(d - CFG.kneel_dist) > 0.15 then
					local kx, ky = hp[1] - dx / d * CFG.kneel_dist, hp[2] - dy / d * CFG.kneel_dist
					nat(N.SET_COORDS, ped, kx, ky, oz, false, false, false, 0.0)
					nat(N.SET_ENTITY_HEADING, ped, ANCHOR.h)
					ANCHOR.x, ANCHOR.y = kx, ky
					if ANIM_STATE.playing and ANIM_STATE.clip ~= "" then
						nat(N.PLAY_SCRIPTED_ANIM, ped, anim_params(j32(DRILL_DICT), j32(ANIM_STATE.clip), { name = "loop", dur = -1, flags = 1 }))
					end
					log_(string.format("kneel: moved from %.2f to %.2f m", d, CFG.kneel_dist))
				end
				px, py = px + math.cos(ANCHOR.h) * CFG.drill_side, py + math.sin(ANCHOR.h) * CFG.drill_side
				log_(string.format("drill prop: surface %.2f m ahead", d))
			end
		end
	end
	if nat(N.CREATE_OBJECT, DRILL_PROP_KEY, px, py, pz, false) ~= 1 then
		log_("drill prop: spawn request refused")
		return
	end
	for _ = 1, 180 do
		vise.wait(0)
		local h = nat(N.CLOSEST_OBJ, px, py, pz, 0.3, DRILL_PROP_KEY, "0x0000000000000000", true)
			or nat(N.CLOSEST_OBJ, px, py, pz, 0.3, DRILL_PROP_KEY, "0x0000000000000000", false)
		if h and vise.native.handle_valid(h) then
			PROP.ent, PROP.at = h, { px, py, pz }
			nat(N.FREEZE, h, true)
			apply_drill_rot(h, ANCHOR.h)
			nat(N.SET_COLLISION, h, false, false, false)
			nat(N.PLAY_SCRIPTED_ANIM, h, anim_params(j32(DRILL_DICT), j32(DRILL_PROP_CLIP), { name = "loop", dur = -1, flags = 1 }))
			log_(string.format("drill prop: placed at (%.2f, %.2f, %.2f)", px, py, pz))
			for _ = 1, 10 do vise.wait(0) end
			log_("drill prop: own clip playing=" .. tostring(nat(N.IS_PLAYING_ANIM, h, j32(DRILL_DICT), j32(DRILL_PROP_CLIP), 3)))
			PROP.fresh = true
			return
		end
	end
	log_("drill prop: spawned object not found")
end

local DEFAULT_FIT = {}
local function load_drill_fit(): ()
	DEFAULT_FIT = { side = CFG.drill_side, up = CFG.drill_up, gap = CFG.drill_gap, yaw = CFG.drill_yaw,
		pitch = CFG.drill_pitch, roll = CFG.drill_roll }
end
local function use_drill_fit(v): ()
	local f = (v and type(v.fit) == "table") and v.fit or DEFAULT_FIT
	for k, c in pairs({ side = "drill_side", up = "drill_up", gap = "drill_gap", yaw = "drill_yaw", pitch = "drill_pitch", roll = "drill_roll" }) do
		local x = f[k]
		CFG[c] = type(x) == "number" and x or DEFAULT_FIT[k]
	end
end

local function remove_drill_prop(): ()
	local h = PROP.ent
	PROP.ent = nil
	if h and vise.native.handle_valid(h) and nat(N.ENTITY_EXISTS, h) == true then
		nat(N.DELETE_OBJECT, buffer.fromstring(h))
	end
end

local function stop_drill_anim(ped, finished: any): ()
	remove_drill_prop()
	if ANIM_STATE.playing and ped then
		local dh = j32(DRILL_DICT)
		if not finished then nat(N.STOP_ANIM_TASK, ped, dh, j32(ANIM_STATE.clip), ANIM_BLEND) end
		if finished then
			nat(N.PLAY_SCRIPTED_ANIM, ped, anim_params(dh, j32(DRILL_EXIT), { name = "exit", dur = -1, flags = 0 }))
			local h = (ANCHOR and ANCHOR.h) or ANIM_STATE.heading
			wait_clip(ped, dh, j32(DRILL_EXIT), 0.95, finished == "cancel" and CFG.cancel_exit_seconds or 4.0, h)
		end
	end
	ANIM_STATE.playing = false
	ANIM_STATE.heading = nil
	ANCHOR = nil
end

local MG = { a = 0.0, b = 0.0, za = 0.5, zb = 0.5, da = 1, db = -1, heat = 0.0, jam = 0.0, ina = false, inb = false, pad = nil :: boolean? }
local RNG = 12345
local function rnd(): number
	RNG = (RNG * 1103515245 + 12345) % 2147483648
	return RNG / 2147483648
end

-- Keyboard and controller: lib/ZED_Bank_input.luau
local Input = require("ZED_Bank_input")
SLOW.key_just, SLOW.pad_val, SLOW.pad_label, SLOW.GLYPH = Input.key_just, Input.pad_val, Input.pad_label, Input.GLYPH

-- Every sound of the bank robberies: lib/ZED_Bank_sound.luau
local Sound = require("ZED_Bank_sound")
Sound.drill_at = function(): any return PROP.at end -- where the drill is, for the drill sounds
local SHAKE_T = 0
local function shake_drill(on: boolean): ()
	local h, p = PROP.ent, PROP.at
	if not (h and p) or CFG.drill_shake <= 0 then return end
	SHAKE_T = SHAKE_T + 1
	local a = on and CFG.drill_shake or 0
	local ox = (rnd() - 0.5) * 2 * a
	local oy = (rnd() - 0.5) * 2 * a
	local oz = (rnd() - 0.5) * 2 * a
	nat(N.SET_COORDS, h, p[1] + ox, p[2] + oy, p[3] + oz, false, false, false, 0.0)
end

local function mg_reset(): ()
	MG.a, MG.b = 0.0, 0.0
	MG.za, MG.zb = 0.3 + rnd() * 0.4, 0.3 + rnd() * 0.4
	MG.da = (rnd() < 0.5) and -1 or 1
	MG.db = (rnd() < 0.5) and -1 or 1
	MG.heat, MG.jam = 0.0, 0.0
end

local function mg_tick(dt: number): string
	local half = CFG.mg_zone / 2
	local left = Input.key_name(CFG.key_ring_left) or (CFG.mg_mouse and Input.key_vk(0x02))
	local right = Input.key_name(CFG.key_ring_right) or (CFG.mg_mouse and Input.key_vk(0x01))
	local lt, rt = SLOW.pad_val(CFG.pad_ring_left), SLOW.pad_val(CFG.pad_ring_right)
	local function follow(cur: number, target: number): number
		local d = target - cur
		local st = CFG.mg_pad_follow * dt
		if math.abs(d) <= st then return target end
		return cur + (d > 0 and st or -st)
	end
	if lt > 0.02 and not left then MG.a = follow(MG.a, lt)
	else MG.a = math.clamp(MG.a + (left and CFG.mg_rise or -CFG.mg_fall) * dt, 0, 1) end
	if rt > 0.02 and not right then MG.b = follow(MG.b, rt)
	else MG.b = math.clamp(MG.b + (right and CFG.mg_rise or -CFG.mg_fall) * dt, 0, 1) end
	MG.pressing = left or right or lt > 0.02 or rt > 0.02
	if left or right then MG.pad = false elseif lt > 0.02 or rt > 0.02 then MG.pad = true end
	MG.za = MG.za + MG.da * CFG.mg_drift * dt
	MG.zb = MG.zb + MG.db * CFG.mg_drift * 1.3 * dt
	if MG.za < half or MG.za > 1 - half or rnd() < 0.15 * dt then MG.da = -MG.da end
	if MG.zb < half or MG.zb > 1 - half or rnd() < 0.15 * dt then MG.db = -MG.db end
	MG.za = math.clamp(MG.za, half, 1 - half)
	MG.zb = math.clamp(MG.zb, half, 1 - half)
	MG.ina = math.abs(MG.a - MG.za) <= half
	MG.inb = math.abs(MG.b - MG.zb) <= half
	if MG.jam > 0 then
		MG.jam = MG.jam - dt
		return TEXT.drill_jam_wait
	end
	if MG.ina and MG.inb then
		S.progress = math.min(1.0, S.progress + dt / CFG.mg_seconds)
		MG.heat = math.max(0, MG.heat - CFG.mg_heat_down * dt)
	else
		local out = (MG.ina and 0 or 1) + (MG.inb and 0 or 1)
		MG.heat = MG.heat + CFG.mg_heat_up * out * dt
		if MG.heat >= 1 then
			MG.heat = 0
			MG.jam = CFG.mg_jam_seconds
			MG.jammed_now = true
			S.progress = math.max(0, S.progress - 0.10)
			if not (UI and CFG.native_gauges) then toast(TEXT.drill_jam_toast) else log_("the drill jammed") end
		end
	end
	return string.format(TEXT.drill_progress, math.floor(S.progress * 100),
		Input.btn(CFG.key_ring_left, CFG.pad_ring_left), Input.btn(CFG.key_ring_right, CFG.pad_ring_right), Input.btn(CFG.key_stop, CFG.pad_stop))
end

Hud.gauges(MG) -- drill rings, hacking, messages

local function stop_drilling(ped, reason: string, graceful: boolean?): ()
	Sound.stop()
	local exit = graceful == true and ped ~= nil and ANIM_STATE.playing
	stop_drill_anim(ped, exit and "cancel")
	if exit then
		nat(N.STOP_ANIM_TASK, ped, j32(DRILL_DICT), j32(DRILL_EXIT), ANIM_BLEND)
	end
	if ped then
		nat(N.CLEAR_TASKS, ped, false, false)
	end
	S.mode = "idle"
	S.vault = nil
	if reason ~= "" then
		local why = string.match(reason, " %- (.+)%.?$")
		ACQ.tell(TEXT.drill_stopped, why and string.gsub(why, "%.$", "") or nil, false, reason)
	end
end

local function open_vault(ped, vi: number): ()
	local v = VAULTS[vi]
	Sound.stop()
	stop_drill_anim(ped, true)
	if CFG.drill_anim then
		nat(N.STOP_ANIM_TASK, ped, j32(DRILL_DICT), j32(DRILL_EXIT), ANIM_BLEND)
	else
		nat(N.CLEAR_TASKS, ped, false, false)
	end
	SLOW.paid_vaults = SLOW.paid_vaults or {}
	if CFG.kit_required and not SLOW.paid_vaults[tostring(vi)] then
		KIT.charges = math.max(0, KIT.charges - 1)
	end
	SLOW.paid_vaults[tostring(vi)] = nil
	SLOW.paid = nil
	S.vault_progress[vi] = nil
	Shop.save_kit()
	local _now = (os and os.time and os.time()) or (os and os.clock and math.floor(os.clock())) or math.floor(SLOW.t or 0)
	SLOW.cooldown[tostring(vi)] = _now + CFG.robbery_cooldown_seconds
	pcall(vise.storage.set, "cooldown", SLOW.cooldown)
	if not S.alarm_off[vi] and not SLOW.heist.rung[vi] then
		-- Opening an armed vault starts the alarm/countdown only. Wanted stars
		-- are granted exclusively by the active red-zone entry handler below.
		ACQ.tell(TEXT.vault_open, TEXT.vault_alarm, true, TEXT.vault_alarm_long)
	else
		ACQ.tell(TEXT.vault_open, TEXT.vault_silent, false, TEXT.vault_silent_long)
	end
	S.robbed[vi] = true
	S.pending_open = vi
	S.mode = "idle"
	S.vault = nil
	S.progress = 0.0
end

local RACK_KEYS = { "0x1D76C3A09945F3A7" }

local MAP = { grab = false, page = "main", on = false, sel = 1, fire = nil :: string?, status = {} :: { string }, bank = "" }

local SCAN_ACC = 0.0
require("ZED_Bank_evacuation") -- SLOW.evac_start, SLOW.evac_tick, SLOW.guard_hostile_tick

function SLOW.native_audit_tick(dt: number): ()
	if CFG.native_call_audit ~= true then
		Core.NATIVE_AUDIT.elapsed, Core.NATIVE_AUDIT.total = 0.0, 0
		table.clear(Core.NATIVE_AUDIT.by_name)
		return
	end
	Core.NATIVE_AUDIT.elapsed += math.max(0.0, dt or 0.0)
	if Core.NATIVE_AUDIT.elapsed < 5.0 then return end
	local elapsed, total = Core.NATIVE_AUDIT.elapsed, Core.NATIVE_AUDIT.total
	local top = {}
	for name, count in pairs(Core.NATIVE_AUDIT.by_name) do table.insert(top, { name = name, count = count }) end
	table.sort(top, function(a, b) return a.count > b.count end)
	local parts = {}
	for i = 1, math.min(5, #top) do parts[i] = string.format("%s=%d", top[i].name, top[i].count) end
	log_(string.format("native audit: %.1fs total=%d top=[%s] (nat wrapper only)", elapsed, total, table.concat(parts, ", ")))
	Core.NATIVE_AUDIT.elapsed, Core.NATIVE_AUDIT.total = 0.0, 0
	table.clear(Core.NATIVE_AUDIT.by_name)
end

-- countdown, bottom right. seen: countdown started. rung: the alarm has gone off (cannot be cut again)
SLOW.heist = { zones = {} :: { [number]: any }, responses = {} :: { [number]: any }, guard_bank = nil :: number?, timers = {} :: { [number]: number }, fires = {} :: { [number]: number }, vi = nil :: number?, left = 0.0, seen = {} :: { [number]: boolean }, rung = {} :: { [number]: boolean },
	focus = nil :: number?, fire = nil :: number?, t = 0.0, w = 0, pin = 0.0, veil = 0.0 }
SLOW.N_TRIGGER_ALARM = { "0x458EBEB961382E0A", "u32->" }
SLOW.N_IN_VEHICLE = { "PED::IS_PED_IN_ANY_VEHICLE", "h,b->b" }
SLOW.N_GET_ENTITY_SPEED = { "ENTITY::GET_ENTITY_SPEED", "h->f32" }
SLOW.N_FORGET = { "0x765EEACC6CBCDD50", "h,u32,h->" }
-- red zone: a red circle on the minimap over the bank. Walking into it: stars and the alarm again
SLOW.fades = {}
-- moves a screen's opacity towards shown (1) or hidden (0) and returns it
function SLOW.ease(key: string, on: boolean, dt: number?): number
	local secs = (on and CFG.fade_in_seconds or CFG.fade_out_seconds) or 0
	local d = secs > 0 and (dt or 0) / secs or 1
	local a = SLOW.fades[key] or 0
	a = if on then math.min(1, a + d) else math.max(0, a - d)
	SLOW.fades[key] = a
	return a
end
function SLOW.dim(c: any, a: number): any
	return { c[1], c[2], c[3], (c[4] or 1) * a }
end
function SLOW.cctv_notice()
	if not CFG.cctv_notice then return end
	local title, text, secs = CFG.cctv_notice_title, CFG.cctv_notice_text, CFG.cctv_notice_seconds
	-- the game's own notice; the mod's text is the fallback
	local ok, id = pcall(function() return (vise :: any).gameui.notice("tip", title, text, nil, secs) end)
	if not (ok and type(id) == "number") then notice(title, text) end
end
function SLOW.fixed(name: string): boolean
	return CFG.fix.enabled == true and CFG.fix[name] == true
end
-- VISE v1.2.0 tracked creation: request IDs are NOT entity handles.
-- _CREATE_RESULT returns the exact 16-byte entity handle once the async spawn is ready.
SLOW.N_CREATE_VEHICLE_TRACKED = { "VISE::_CREATE_VEHICLE_TRACKED", "u64,v3,f32->u32" }
SLOW.N_CREATE_PED_TRACKED = { "VISE::_CREATE_PED_TRACKED", "u64,v3,f32->u32" }
SLOW.N_CREATE_RESULT = { "VISE::_CREATE_RESULT", "u32->i32,h" }
SLOW.N_CREATE_RELEASE = { "VISE::_CREATE_RELEASE", "u32->" }
-- GTA VI 1.0.2.1 native: coordinate-based helicopter mission; extra vectors are native-required.
SLOW.N_TASK_HELI_MISSION = { "0x785D414B252FD61E", "h,h,h,h,v3,i32,f32,f32,f32,i32,f32,i32,v3,v3->" }
SLOW.N_TASK_HELI_CHASE = { "0xC72F525F537C4E24", "h,h,v3->" } -- native autonomous helicopter chase
SLOW.N_SET_VEHICLE_ENGINE_ON = { "0x3465D18749B305EB", "h,b,b,b->" }
SLOW.N_SET_HELI_BLADES_FULL_SPEED = { "0xEF04CB3267A60B06", "h->" }
SLOW.N_DELETE_ENTITY = { "ENTITY::DELETE_ENTITY", "buf->" }
-- GTA VI 1.0.2.1: police look/siren are a vehicle preset plus emergency-siren state.
-- SET_VEHICLE_SIREN is not the GTA V equivalent in this build.
SLOW.N_APPLY_VEHICLE_PRESET = { "0x6641A3E95C5A9BCF", "h,u32->" }
SLOW.N_SET_SPECIAL_LIGHTS = { "0x1B9107B9A2DDFF65", "h,b->" }
SLOW.N_MUTE_SIRENS = { "0xA8F21F3C1960BF50", "h,b->" }
SLOW.N_SET_VEHICLE_LIGHTS = { "VEHICLE::SET_VEHICLE_LIGHTS", "h,i32->" }
SLOW.N_TASK_VEH_DRIVE = { "TASK::TASK_VEHICLE_DRIVE_TO_COORD", "h,h,v3,f32,i32,u64,i32,f32,f32->" }
SLOW.N_TASK_VEH_PARK = { "TASK::TASK_VEHICLE_PARK", "h,h,v3,f32,i32,f32,b->" }
SLOW.N_TASK_LEAVE_ANY_VEHICLE = { "TASK::TASK_LEAVE_ANY_VEHICLE", "h,i32,i32->" }
SLOW.N_TASK_WANDER_IN_AREA = { "TASK::TASK_WANDER_IN_AREA", "h,v3,f32,f32,f32,b->" }
SLOW.N_TASK_COMBAT_PED = { "TASK::TASK_COMBAT_PED", "h,h,i32,i32,i32,i32->" }
SLOW.N_SET_PED_INTO_VEH = { "PED::SET_PED_INTO_VEHICLE", "h,h,i32->" }
SLOW.N_SET_ENTITY_VISIBLE = { "ENTITY::SET_ENTITY_VISIBLE", "h,b->" }
-- GTA VI native's final parameter is an integer (0), not a Lua boolean.
SLOW.N_GET_CLOSEST_VEHICLE_NODE = { "PATH::GET_CLOSEST_VEHICLE_NODE_WITH_HEADING", "v3,buf,buf,i32,f32,i32->b" }
-- GTA VI 1.0.2.1 entity blip native (8 VM arguments, not the legacy GTA V form).
SLOW.N_BLIP_ADD_FOR_ENTITY = { "MAP::BLIP_ADD_FOR_ENTITY", "u32,h,u32,i32,v3,b->i32" } -- GTA VI currently returns 0 from plugin calls; retained only as reference.
SLOW.N_BLIP_ADD_FOR_COORDS = { "MAP::BLIP_ADD_FOR_COORDS", "u32,v3->i32" }
SLOW.N_BLIP_SET_ATTACHED_ENTITY = { "0x62918CED7CBC0752", "i32,h,i32,i32,b->i32" }
SLOW.N_SET_BLIP_COORDS = { "MAP::SET_BLIP_COORDS", "i32,v3->b" }
SLOW.N_SET_BLIP_SPRITE = { "MAP::SET_BLIP_SPRITE", "i32,u32,b->" }
SLOW.N_SET_BLIP_SCALE = { "HUD::SET_BLIP_SCALE", "i32,f32->b" }
SLOW.N_SET_BLIP_FADE = { "HUD::SET_BLIP_FADE", "i32,i32,i32->" }
SLOW.N_DOES_BLIP_EXIST = { "MAP::DOES_BLIP_EXIST", "i32->b" }
SLOW.N_ESP_WORLD_TO_SCREEN = { "GRAPHICS::GET_SCREEN_COORD_FROM_WORLD_COORD", "v3,buf,buf->b" }

-- GTA VI model keys are 64-bit MM3-64 values. The VISE Menu Buffalo preset ID
-- (0x1FD2CC6C) is NOT a vehicle model key; Buffalo's actual model key is 0x4A107770FE63D53A.
local CopDeployments = require("ZED_Bank_runtime_cop_deployments")
local cop_exports = CopDeployments({ MAP=MAP })
local zone_spawn_cruiser = cop_exports.zone_spawn_cruiser
local zone_spawn_helicopter = cop_exports.zone_spawn_helicopter
local zone_retreat_tick = cop_exports.zone_retreat_tick
if type(zone_spawn_cruiser) ~= "function" or type(zone_spawn_helicopter) ~= "function" then
	log_("ERROR: police deployment functions were not exported; patrol dispatch is unavailable")
else
	log_("police deployment exports ready: cruiser + helicopter")
end

local function run_zone_dispatch(kind: string, fn: any, Z: any, ped: any, step: number)
	if type(fn) ~= "function" then
		log_("ERROR: " .. kind .. " dispatch function is unavailable")
		return
	end
	local ok, err = pcall(fn, Z, ped, step)
	if not ok then log_(kind .. " dispatch failed for bank " .. tostring(Z and Z.i) .. ": " .. tostring(err)) end
end
local MapPlacements = require("ZED_Bank_runtime_map_placements")
MapPlacements({ COP=cop_exports })
local AlarmModule = require("ZED_Bank_runtime_alarms")
AlarmModule({ save_state=function() save_state() end })

Hud.timer(YAS, Shop.money) -- countdown, Yasmani's list
Hud.helicopter() -- marker at the edge of the screen
Hud.overlay(nearest_vault) -- boundaries, CFG.debug_key

local FREED_ON_LOAD = false
local shop_line: string? = nil

local FAR = { on = false, t = 1.0, r = 75.0 }
local EMPTY_LINES = {}
local function quiet_here(x: number, y: number, z: number): boolean
	if SLOW.debug then return false end
	if SLOW.heist.vi or SLOW.heist.focus or next(SLOW.heist.zones) ~= nil or next(SLOW.heist.responses) ~= nil or next(SLOW.heist.timers) ~= nil then return false end
	if S.mode ~= "idle" or S.pending_open or HACK.on or HACK.done > 0 or MAP.on or CFG.dev_keys then return false end
	if GUARD.on or GUARD.hold or #OPENED > 0 or ACQ.t > 0 or ACQ.m.t > 0 or S.toast_t > 0 or (S.obj_t or 0) > 0 then return false end
	if next(S.robbed) ~= nil or next(S.alarm_off) ~= nil or next(S.footage_off) ~= nil then return false end
	if YAS.list ~= nil or YAS.pick or COUNTER.ent ~= nil or HAND.ent ~= nil then return false end
	if SLOW.absolve_wait or (SLOW.clean_left or 0) > 0 then return false end
	if nearest_vault(x, y, z, FAR.r) then return false end
	if Shop.SHOP and dist(x, y, z, Shop.SHOP.x, Shop.SHOP.y, Shop.SHOP.z) <= FAR.r then return false end
	if PICK_SPOT and dist(x, y, z, PICK_SPOT.x, PICK_SPOT.y, PICK_SPOT.z) <= FAR.r then return false end
	return true
end

if UI then
	vise.on_tick(function(dt: number)
		UI_KEEP = math.max(0, UI_KEEP - (dt or 0))
		-- FAR.on = none of the 8 ZED vaults (nor the shop) is near. The Big One is not one of those vaults, so without
		-- SLOW.big_ui (set by the Big One adapter) the whole HUD slept there until an alarm or wanted level woke it.
		if FAR.on and UI_KEEP <= 0 and SLOW.big_ui ~= true then return end
		local ui_started = (type(os) == "table" and type(os.clock) == "function") and os.clock() or nil
		pcall(UI.tick, dt)
		if type(ui_started) == "number" and type(os) == "table" and type(os.clock) == "function" then
			local ui_ms = (os.clock() - ui_started) * 1000.0
			if ui_ms >= 5.0 then log_(string.format("[ZED_BankHeist] Luau phase hitch: UI.tick %.2fms", ui_ms)) end
		end
	end)
end

SLOW.vols = { 1.0, 0.75, 0.5, 0.25, 0.1, 0.0 }
SLOW.menu_t = 0.0
SLOW.SLOTS = {
	{ id = "drill", name = "Start drilling" },
	{ id = "ring_left", name = "Left ring" },
	{ id = "ring_right", name = "Right ring" },
	{ id = "stop", name = TEXT.drill_stop_hint },
	{ id = "interact", name = "Interact (Yasmani, alarm, hold-drill)" },
}
SLOW.DEF = {} :: { [string]: string }
for _, sl in SLOW.SLOTS do
	SLOW.DEF["key_" .. sl.id], SLOW.DEF["pad_" .. sl.id] = CFG["key_" .. sl.id], CFG["pad_" .. sl.id]
end
SLOW.KEYS = { "SPACE", "SHIFT", "CTRL", "LALT", "TAB", "CAPSLOCK", "MOUSE3", "MOUSE4", "MOUSE5",
	"NUMPAD0", "NUMPAD1", "NUMPAD2", "NUMPAD3", "NUMPAD4", "NUMPAD5", "NUMPAD6", "NUMPAD7", "NUMPAD8", "NUMPAD9",
	"F1", "F2", "F3", "F4", "F5", "F6", "F7", "F8", "F9", "F10", "F11", "F12" } :: { string }
for c = string.byte("A"), string.byte("Z") do
	local ch = string.char(c)
	if not string.find("WASD", ch, 1, true) then table.insert(SLOW.KEYS, 1, ch) end
end
for d = 0, 9 do table.insert(SLOW.KEYS, tostring(d)) end
SLOW.PADS = { "A", "B", "X", "Y", "LB", "RB", "LT", "RT", "LS", "RS", "DPAD_UP", "DPAD_DOWN", "DPAD_LEFT", "DPAD_RIGHT" }
function SLOW.bind_extra(): ()
	if SLOW.ex_k == CFG.key_interact and SLOW.ex_p == CFG.pad_interact then return end
	SLOW.ex_k, SLOW.ex_p = CFG.key_interact, CFG.pad_interact
	pcall(UI.input.bind, "extra", { CFG.key_interact }, { CFG.pad_interact }, CFG.key_interact, CFG.pad_interact)
end
function SLOW.load_keys(keys: any): ()
	local OLD = { key_ring_left = "Q", key_ring_right = "E", key_stop = "X", key_drill = "F",
		pad_ring_left = "LT", pad_ring_right = "RT", pad_stop = "B", pad_drill = "Y" }
	for k, e in keys do
		if type(k) == "string" and SLOW.DEF[k] ~= nil then
			if type(e) == "table" and type(e.v) == "string" and e.v ~= "" and e.file == SLOW.DEF[k] then
				CFG[k] = e.v
			elseif type(e) == "string" and e ~= "" and e ~= OLD[k] and SLOW.DEF[k] == OLD[k] then
				CFG[k] = e
			end
		end
	end
end
function SLOW.save_settings(): ()
	local keys = {}
	for k, def in SLOW.DEF do
		if CFG[k] ~= def then keys[k] = { v = CFG[k], file = def } end
	end
	pcall(vise.storage.set, "settings", { story_done = STORY.done, drill_volume = CFG.drill_sound_volume, hack_volume = CFG.hack_sound_volume, keys = keys,
		debug_overlay = SLOW.debug == true })
end
function SLOW.vol_label(): string
	local v = CFG.drill_sound_volume
	return v <= 0 and "Drill sound: off" or string.format("Drill sound: %d%%", math.floor(v * 100 + 0.5))
end
function SLOW.hack_vol_label(): string
	local v = CFG.hack_sound_volume
	return v <= 0 and "Hack sound: off" or string.format("Hack sound: %d%%", math.floor(v * 100 + 0.5))
end
function SLOW.key_label(sl: any): string
	if SLOW.cap and SLOW.cap.slot == sl then return sl.name .. ": hold the new key or button..." end
	return string.format("%s: %s  /  %s", sl.name, tostring(CFG["key_" .. sl.id]), SLOW.pad_label(tostring(CFG["pad_" .. sl.id])))
end
function SLOW.relabel(): ()
	local page = SLOW.page
	if not page then return end
	for _, sl in SLOW.SLOTS do page:set_label("key_" .. sl.id, SLOW.key_label(sl)) end
end
SLOW.PAGES = {
	{ id = "door", name = "Vault door (location)", loc = true },
	{ id = "pc", name = "Security PC (location)", loc = true },
	{ id = "server", name = "Server rack (location)", loc = true },
	{ id = "box", name = "Green vault box", sizes = { { "protect_width", "Width", 0.25, 1, 20 }, { "protect_depth", "Depth", 0.25, 1, 20 } } },
	{ id = "door", name = "Yellow drill start ring", sizes = { { "door_radius", "Radius", 0.25, 0.5, 5 } } },
	{ id = "cancel", name = "Orange drill cancel ring", sizes = { { "cancel_radius", "Radius", 0.25, 0.5, 8 } } },
	{ id = "pc", name = "Cyan security PC ring", sizes = { { "pc_radius", "Radius", 0.2, 0.4, 5 } } },
	{ id = "leave", name = "Purple witness ring", sizes = { { "leave_radius", "Radius", 10, 50, 300 } } },
}
SLOW.bank, SLOW.refresh, SLOW.size_def = 1, {}, {}
for _, pg in SLOW.PAGES do
	for _, sz in pg.sizes or {} do SLOW.size_def[sz[1]] = CFG[sz[1]] end
end
function SLOW.redraw(): ()
	for _, f in SLOW.refresh do f() end
end
-- locations move the vault's own point; boundaries only move their offset
function SLOW.move(pg: any, axis: string, d: number): ()
	local v = VAULTS[SLOW.bank]
	if not v then return end
	if pg.loc then
		local t = v[pg.id]
		if not t then return end
		t[axis] += d
		if t.hit then t.hit[axis] += d end
		v.moved = v.moved or {}
		v.moved[pg.id] = v.moved[pg.id] or { x = 0, y = 0, z = 0 }
		v.moved[pg.id][axis] += d
	else
		v.off = v.off or {}
		v.off[pg.id] = v.off[pg.id] or { x = 0, y = 0, z = 0 }
		v.off[pg.id][axis] += d
	end
	SLOW.redraw()
end
function SLOW.value(pg: any, axis: string): string
	local v = VAULTS[SLOW.bank]
	if not v or (pg.id == "pc" and not v.pc) or (pg.loc and not v[pg.id]) then return "-" end
	local t = pg.loc and v[pg.id] or SLOW.spot(v, pg.id)
	return string.format("%.2f", t[axis])
end
function SLOW.xyz_save(): ()
	local out = { sizes = {}, banks = {} }
	for k, def in SLOW.size_def do out.sizes[k] = { v = CFG[k], file = def } end
	for i, v in ipairs(VAULTS) do
		if v.off or v.moved then
			out.banks[tostring(i)] = { off = v.off, moved = v.moved }
			for kind, set in { offset = v.off, moved = v.moved } do
				for name, o in set or {} do
					vise.log(string.format("[ZED_BankHeist] xyz: bank %d %s %s = %.2f, %.2f, %.2f", i, name, kind, o.x, o.y, o.z))
				end
			end
		end
	end
	for k in SLOW.size_def do vise.log(string.format("[ZED_BankHeist] size: %s = %.2f", k, CFG[k])) end
	local ok = pcall(vise.storage.set, "xyz", out)
	notice("ZED_BankHeist", ok and "Positions and sizes saved." or "Could not save.")
end
-- back to the file's values for the selected bank and this page
function SLOW.xyz_reset(pg: any): ()
	local v = VAULTS[SLOW.bank]
	if not v then return end
	if pg.loc then
		local m = v.moved and v.moved[pg.id]
		if m then
			for _, axis in { "x", "y", "z" } do SLOW.move(pg, axis, -m[axis]) end
			v.moved[pg.id] = nil
		end
	elseif v.off then
		v.off[pg.id] = nil
	end
	for _, sz in pg.sizes or {} do CFG[sz[1]] = SLOW.size_def[sz[1]] end
	SLOW.redraw()
end
function SLOW.xyz_load(): ()
	local ok, saved = pcall(vise.storage.get, "xyz")
	if ok and type(saved) == "table" then
		for k, e in saved.sizes or {} do
			if SLOW.size_def[k] and math.abs(e.file - SLOW.size_def[k]) < 0.001 then CFG[k] = e.v end
		end
		for i, b in saved.banks or {} do
			local v = VAULTS[tonumber(i) :: number]
			if v then
				v.off = b.off
				v.moved = b.moved
				for name, m in b.moved or {} do
					local t = v[name]
					if t then
						for _, axis in { "x", "y", "z" } do
							t[axis] += m[axis]
							if t.hit then t.hit[axis] += m[axis] end
						end
					end
				end
			end
		end
	end
	SLOW.redraw()
end
function SLOW.xyz_menu(bridge: any): ()
	for n, pg in SLOW.PAGES do
		local page = bridge:add_menu("ZED_Bank_xyz_" .. n, "ZED_BankHeist: " .. pg.name, "X = east, Y = north, Z = up (metres)")
		local function bank_label(): string return "Bank " .. SLOW.bank .. " of " .. #VAULTS .. " (select to change)" end
		page:add_action("bank", bank_label(), "Which bank's values you are editing.", function()
			SLOW.bank = SLOW.bank % math.max(1, #VAULTS) + 1
			SLOW.redraw()
		end)
		table.insert(SLOW.refresh, function() page:set_label("bank", bank_label()) end)
		local function row(id: string, label: () -> string, run: () -> ())
			page:add_action(id, label(), "Applies at once. Press Save to keep it.", run)
			table.insert(SLOW.refresh, function() page:set_label(id, label()) end)
		end
		for _, axis in { "x", "y", "z" } do
			for _, d in { 0.1, -0.1 } do
				row(axis .. (d > 0 and "_up" or "_down"),
					function() return string.format("%s %s 0.1   (now %s)", string.upper(axis), d > 0 and "+" or "-", SLOW.value(pg, axis)) end,
					function() SLOW.move(pg, axis, d) end)
			end
		end
		for _, sz in pg.sizes or {} do
			local key, name, step, lo, hi = sz[1], sz[2], sz[3], sz[4], sz[5]
			for _, dir in { 1, -1 } do
				row(key .. (dir > 0 and "_up" or "_down"),
					function() return string.format("%s %s %s   (now %.2f, all banks)", name, dir > 0 and "+" or "-", tostring(step), CFG[key]) end,
					function()
						CFG[key] = math.clamp(CFG[key] + dir * step, lo, hi)
						SLOW.redraw()
					end)
			end
		end
		page:add_action("save", "Save", "Keeps all positions and sizes after a restart.", SLOW.xyz_save)
		page:add_action("reset", "Reset this page", "Back to the values in ZED_Bank.luau. Press Save to keep that.", function() SLOW.xyz_reset(pg) end)
	end
end
do
	SLOW.debug = CFG.debug_overlay == true
	local okd, saved = pcall(vise.storage.get, "settings")
	if okd and type(saved) == "table" then
		if saved.story_done == true then STORY.done = true end
		if type(saved.drill_volume) == "number" then CFG.drill_sound_volume = math.clamp(saved.drill_volume, 0, 1) end
		if type(saved.hack_volume) == "number" then CFG.hack_sound_volume = math.clamp(saved.hack_volume, 0, 1) end
		if type(saved.keys) == "table" then SLOW.load_keys(saved.keys) end
		SLOW.bind_extra()
		SLOW.rebind = true
	end
	local okm, MB = pcall(require, "menu_bridge")
	if okm and type(MB) == "table" and type((vise :: any).menu) == "table" then
		local okb, err = pcall(function()
			local bridge = MB.new()
			local page = bridge:add_menu("bank_heist_mod", "ZED_BankHeist", "ZED_BankHeist settings are separated by category.")
			SLOW.bridge, SLOW.page = bridge, page

			-- Category implementations are separate files to keep this entrypoint below VISE's source limit.
			local mission = bridge:add_menu("ZED_Bank_cat_mission", "ZED_BankHeist: Mission", "Story progression and mission access.")
			local inventory = bridge:add_menu("ZED_Bank_cat_inventory", "ZED_BankHeist: Inventory", "Vault equipment and supplies.")
			local audio = bridge:add_menu("ZED_Bank_cat_audio", "ZED_BankHeist: Audio", "Sound volume controls.")
			local debug = bridge:add_menu("ZED_Bank_cat_debug", "ZED_BankHeist: Debug & Visuals", "Diagnostic overlays and visual debugging.")
			local controls = bridge:add_menu("ZED_Bank_cat_controls", "ZED_BankHeist: Controls", "Keyboard and controller bindings.")

			local MissionMenu = require("ZED_Bank_menu_mission")
			local InventoryMenu = require("ZED_Bank_menu_inventory")
			local AudioMenu = require("ZED_Bank_menu_audio")
			local DebugMenu = require("ZED_Bank_menu_debug")
			local ControlsMenu = require("ZED_Bank_menu_controls")
			local menu_context = {
				STORY = STORY, SLOW = SLOW, CFG = CFG, KIT = KIT, YAS = YAS,
				yas_give = yas_give, notice = notice, log_ = log_,
			}
			MissionMenu(mission, menu_context)
			InventoryMenu(inventory, menu_context)
			AudioMenu(audio, menu_context)
			DebugMenu(debug, menu_context)
			ControlsMenu(controls, menu_context)

			SLOW.xyz_menu(bridge)
			bridge:sync(true)
		end)
		if not okb then
			SLOW.bridge, SLOW.page = nil, nil
			log_("settings menu not available: " .. tostring(err))
		end
	end
end
function SLOW.capture_tick(dt: number): ()
	local c = SLOW.cap
	if not c then return end
	c.t -= dt
	if c.t <= 0 then
		SLOW.cap = nil
		SLOW.relabel()
		notice("ZED_BankHeist", "No new key for " .. c.slot.name .. ": it stays " .. tostring(CFG["key_" .. c.slot.id]) .. " / "
			.. tostring(CFG["pad_" .. c.slot.id]) .. ".")
		return
	end
	local found, pad = nil :: string?, false
	for _, k in SLOW.KEYS do
		if Input.key_name(k) then
			found = k
			break
		end
	end
	if not found and Input.pad_on() then
		for _, b in SLOW.PADS do
			if SLOW.pad_val(b) > 0.5 then
				found, pad = b, true
				break
			end
		end
	end
	if found and found == c.cand and pad == c.pad then
		c.hold += dt
	else
		c.cand, c.pad, c.hold = found, pad, 0.0
	end
	if found and c.hold >= 1.0 then
		CFG[(pad and "pad_" or "key_") .. c.slot.id] = found
		SLOW.cap, SLOW.rebind = nil, true
		SLOW.relabel()
		SLOW.save_settings()
		log_("settings: " .. c.slot.name .. " = " .. found)
		notice("ZED_BankHeist", c.slot.name .. " is now " .. found .. ".")
	end
end
function SLOW.menu_tick(dt: number): ()
	local b = SLOW.bridge
	if not b then return end
	SLOW.capture_tick(dt)
	SLOW.bind_extra()
	SLOW.menu_t += dt
	if SLOW.menu_t < 1.0 then return end
	SLOW.menu_t = 0.0
	pcall(function()
		b:poll()
		if SLOW.page then SLOW.page:set_toggle("story_done", STORY.done) end
		b:sync()
	end)
end
function SLOW.pad_log(): ()
	local inp = vise.input :: any
	local okc, c = pcall(inp.pad_connected)
	local function q(f: any): string
		if type(f) ~= "function" then return "?" end
		local ok, v = pcall(f)
		return ok and tostring(v) or "?"
	end
	SLOW.pad_seen = okc and c == true
	log_(string.format("controller: connected=%s backend=%s type=%s name=%s", tostring(okc and c), q(inp.pad_backend),
		q(inp.pad_type), q(inp.pad_name)))
end
pcall(SLOW.pad_log)

-- Sinfrontera Big One adapter: isolated mission state, no access to ZED's
-- eight-bank SLOW/S/KIT/VAULTS tables except the read-only kit entitlement.
local BIG = require("ZED_Bank_big_adapter")()

local function ZED_Bank_perf_clock(): number?
	if type(os) == "table" and type(os.clock) == "function" then
		local ok, value = pcall(os.clock)
		if ok and type(value) == "number" then return value end
	end
	return nil
end
local function ZED_Bank_perf_report(label: string, started: number?): ()
	if started == nil then return end
	local ended = ZED_Bank_perf_clock()
	if ended == nil then return end
	local ms = (ended - started) * 1000.0
	if ms >= 5.0 then
		log_(string.format("[ZED_BankHeist] Luau phase hitch: %s %.2fms", label, ms))
	end
end

vise.on_tick(function(dt: number)
	local main_perf_started = ZED_Bank_perf_clock()
	Sound.probe_tick(dt or 0)
	Sound.success_flush()
	WP.kit.want, WP.buy.want = false, false
	if S.toast_t > 0 then S.toast_t = S.toast_t - (dt or 0) end
	if (S.obj_t or 0) > 0 then S.obj_t -= (dt or 0) end
	local menu_perf_phase = ZED_Bank_perf_clock()
	SLOW.menu_tick(dt or 0)
	ZED_Bank_perf_report("menu and capture", menu_perf_phase)
	if not SLOW.pad_seen and SLOW.menu_t == 0.0 and Input.pad_on() then pcall(SLOW.pad_log) end
	if not vise.native.available() then return end
	local ped = player()
	if not ped then return end
	local x, y, z = nat(N.GET_ENTITY_COORDS, ped, true)
	if type(x) ~= "number" then return end
	-- a loaded save usually gives the player a new ped: forget what belonged to the old world
	if SLOW.ped ~= nil and SLOW.ped ~= ped then
		log_("new player ped (save loaded or character switched): resetting the mod's session state")
		if BIG and BIG.ready then pcall(BIG.player_changed, SLOW.ped) end
		Sound.stop()
		Sound.alarm_stop()
		Sound.hack_stop()
		remove_drill_prop()
		ANIM_STATE.playing, ANIM_STATE.heading, ANCHOR = false, nil, nil
		S.mode, S.vault, S.pending_open, S.progress = "idle", nil, nil, 0.0
		if SLOW.fixed("reset_paid") then SLOW.paid = nil end
		for _, t in { S.server_ent, S.server_looked, OPENED } do table.clear(t) end
		if not SLOW.fixed("keep_heat") then SLOW.clear_heat() end
		HACK.on, HACK.t, HACK.done = false, 0.0, 0.0
		if GUARD.hold then nat(N.SET_MAX_WANTED, GUARD.max) end
		GUARD.on, GUARD.hold = false, false
		pcall(vise.storage.set, "alarm_guard", 0)
		SLOW.absolve_wait, SLOW.clean_left = false, 0
		S.calm = 0.0 -- a switched character must prove it has no stars first
		S.job = nil
		save_state()
	end
	SLOW.ped = ped

	local big_perf_phase = ZED_Bank_perf_clock()
	if BIG and BIG.ready then
		local ok_big, err_big = pcall(BIG.tick, ped, x, y, z, dt or 0)
		if not ok_big then log_("[Big One] tick failed: " .. tostring(err_big)) end
	end
	ZED_Bank_perf_report("Sinfrontera Big One", big_perf_phase)

	if not FREED_ON_LOAD then
		FREED_ON_LOAD = true
		local dh = j32(DRILL_DICT)
		for _, c in ipairs({ DRILL_ENTER, DRILL_EXIT, DRILL_CLIPS[1], DRILL_CLIPS[2], DRILL_CLIPS[3] }) do
			if nat(N.IS_PLAYING_ANIM, ped, dh, j32(c), 3) == true then
				nat(N.CLEAR_TASKS, ped, false, false)
				log_("freed Lucia from a drill clip left over from before the reload")
				break
			end
		end
	end
	if not Core.names_resolved then pcall(Core.resolve_names) end
	if SLOW.mission_pause(dt or 0) then return end
	FAR.t = FAR.t + (dt or 0)
	if FAR.t >= 0.5 then
		FAR.t = 0.0
		local was = FAR.on
		FAR.on = quiet_here(x, y, z)
		if FAR.on and not was then
			CustomPrompt.drop_all()
			pcall(yas_tick, false, false, false)
			S.hud_lines, STATUS.lines, STATUS.badges = EMPTY_LINES, EMPTY_LINES, nil
			SLOW.responding_esp_items, SLOW.responding_esp_status, SLOW.helicopter_path_esp_items = {}, {}, {}
			UI_KEEP = math.max(UI_KEEP, 1.0)
		end
	end
	if FAR.on then
		Shop.kit_text_tick(dt or 0)
		if not MAP.on then return end
		FAR.on, FAR.t = false, 0.0
	end
	MAP.fire = nil

	Shop.phone_relabel()
	if CFG.kit_required then
		Shop.kit_text_tick(dt or 0)
		local near_shop = Shop.SHOP ~= nil and S.mode == "idle"
			and dist(x, y, z, Shop.SHOP.x, Shop.SHOP.y, Shop.SHOP.z) <= (Shop.SHOP.sign and 12.0 or CFG.shop_radius)
		if UI then
			local want_drill = KIT.texted and not KIT.drill and PICK_SPOT ~= nil
				and dist(x, y, z, PICK_SPOT.x, PICK_SPOT.y, PICK_SPOT.z) <= 40.0
			COUNTER.retry = math.max(0, COUNTER.retry - (dt or 0))
			if COUNTER.ent and not (vise.native.handle_valid(COUNTER.ent) and nat(N.ENTITY_EXISTS, COUNTER.ent) == true) then
				COUNTER.ent, COUNTER.kit = nil, false
			end
			if want_drill and not COUNTER.ent and not HAND.ent and COUNTER.retry <= 0 and (COUNTER.fails or 0) < 30 then
				if not COUNTER.spawn(ped) then COUNTER.retry = 1.0 end
			elseif not want_drill and COUNTER.kit and not YAS.pick then
				Shop.counter_remove()
			end
			YAS.at_counter = COUNTER.kit and COUNTER.ent ~= nil
			if YAS.at_counter and near_shop and KIT.texted and not KIT.drill and not YAS.pick then
				world_prompt("kit", 1, PICK_SPOT, COUNTER.fit.fwd, COUNTER.fit.up + 0.15, "TAKE THE VAULT KIT", dt or 0)
				if Input.key_name(CFG.key_interact) or SLOW.pad_val(CFG.pad_interact) > 0.5 then yas_give() end
			end
			if near_shop and KIT.drill and YAS.list == nil and not YAS.pick and ACQ.t <= 0 and PICK_SPOT then
				world_prompt("buy", 1, PICK_SPOT, COUNTER.fit.fwd, COUNTER.fit.up + 0.15, "BUY DRILL CHARGES", dt or 0)
				if Input.key_name(CFG.key_interact) or SLOW.pad_val(CFG.pad_interact) > 0.5 then yas_open_list() end
			end
			local placing = want_drill and not YAS.at_counter and (COUNTER.fails or 0) < 30
			local at_spot = (not YAS.at_counter and not placing)
				or (YAS.at_counter and not WP.kit.id and dist(x, y, z, PICK_SPOT.x, PICK_SPOT.y, PICK_SPOT.z) <= 1.5)
			yas_tick(near_shop, at_spot, not WP.buy.id)
			if YAS.pick then
				YAS.pick = false
				wp_drop("kit")
				if YAS.take then YAS.take:hide() end
				if YAS.buy then YAS.buy:hide() end
				local ok, done = pcall(COUNTER.pickup, ped)
				if not (ok and done) then
					log_("pickup: did not play through (" .. tostring(done) .. ")")
					pcall(Shop.hand_remove)
					pcall(Shop.counter_remove)
				end
				yas_say(TEXT.yas_kit_short)
				ACQ.title, ACQ.sub = "VAULT KIT ACQUIRED", string.format("DRILL + %d CHARGES", CFG.kit_gift_charges)
				ACQ.t = ACQ.len
			end
		elseif near_shop then
				if not KIT.drill then
					shop_line = string.format(TEXT.hint_take, Input.btn(CFG.key_interact, CFG.pad_interact), CFG.kit_gift_charges)
					if (SLOW.key_just(CFG.key_interact) or Input.pad_just(CFG.pad_interact)) then
						KIT.drill = true
						KIT.charges = KIT.charges + CFG.kit_gift_charges
						KIT.texted = true
						Shop.save_kit()
						notice("Yasmani", "Here. The drill stays yours. Charges run out - come back for more.")
					end
				else
					shop_line = string.format((string.gsub(TEXT.hint_buy, "%%s", Input.btn(CFG.key_interact, CFG.pad_interact), 1)),
						CFG.charges_per_pack, CFG.charge_price, KIT.charges)
					if (SLOW.key_just(CFG.key_interact) or Input.pad_just(CFG.pad_interact)) then
						local result = YAS.pay(CFG.charge_price)
						if result == "bank_unread" then
							toast(TEXT.bank_unread)
						elseif result == "unread" then
							toast(TEXT.no_cash_read_long)
						elseif result == "poor" then
							toast(string.format("Not enough money: $%d needed.", CFG.charge_price))
						elseif result == "ok" then
							KIT.charges = KIT.charges + CFG.charges_per_pack
							Shop.save_kit()
							toast(string.format(TEXT.bought_long, CFG.charges_per_pack, KIT.charges))
						else
							toast(TEXT.purchase_no)
						end
					end
				end
			end
		end

	DOOR_KEEP_T = DOOR_KEEP_T + 1
	for i = 1, #OPENED do
		local r = OPENED[i]
		if r.door_id and r.sign and DOOR_KEEP_T % 20 == 0 then
			nat(N.DOOR_SET_RATIO, r.door_id, r.sign * 1.0, false, 2)
		end
		if r.hold and r.target then
			local step = (CFG.rot_radians and math.rad(CFG.door_swing_deg) or CFG.door_swing_deg) / CFG.door_swing_seconds * (dt or 0)
			local d = r.target - r.hold[3]
			if math.abs(d) <= step then r.hold[3] = r.target else r.hold[3] = r.hold[3] + (d > 0 and step or -step) end
		end
		if r.hold then
			pcall(vise.native.call, N.SET_ROT[1], N.SET_ROT[2], r.ent, r.hold[1], r.hold[2], r.hold[3], 2, true)
		end
	end
	for i = #OPENED, 1, -1 do
		local r = OPENED[i]
		if r.closing and r.hold and r.hold[3] == r.target then
			nat(N.SET_COLLISION, r.ent, true, true, true)
			table.remove(OPENED, i)
		end
	end

	if S.pending_open and S.mode == "idle" then
		local pv = VAULTS[S.pending_open]
		if not pv then
			S.pending_open = nil
		else
			local hd = pv.door.h
			local fx, fy = -math.sin(hd), math.cos(hd)
			local rx, ry = math.cos(hd), math.sin(hd)
			local dx, dy = x - pv.door.x, y - pv.door.y
			local ahead, side = dx * fx + dy * fy, dx * rx + dy * ry
			if ahead <= -CFG.open_step_back or math.abs(side) >= 1.3 or dist(x, y, z, pv.door.x, pv.door.y, pv.door.z) > 4 then
				S.pending_open = nil
				local opened = open_door(ped, pv.door, pv)
				if (not opened) and CFG.teleport_fallback and pv.inside then
					nat(N.SET_COORDS, ped, pv.inside.x, pv.inside.y, pv.inside.z, false, false, false, 0.0)
					nat(N.SET_ENTITY_HEADING, ped, pv.inside.h)
				end
			end
		end
	end

	local lines = SLOW.lines
	table.clear(lines)
	STATUS.badges = nil
	WP.drill.want, WP.pc.want, WP.box.want = false, false, false
	if shop_line then lines[#lines + 1] = shop_line end
	shop_line = nil
	local v, vi, vd = nearest_vault(x, y, z, CFG.alarm_link_radius)

	local at_pc = v and v.pc and (not S.alarm_off[vi] or (CFG.pc_wipes_cameras and not S.footage_off[vi]))
		and SLOW.cooling(vi) <= 0
		and not SLOW.heist.rung[vi]
		and S.mode == "idle"
		and SLOW.to(v, "pc", x, y, z) <= (v.pc.r or CFG.pc_radius) + (HACK.on and 0.8 or 0)
	if at_pc and HACK.on then
		HACK.t = HACK.t + (dt or 0) / CFG.pc_seconds
		if HACK.t >= 1 then
			HACK.on, HACK.t, HACK.done = false, 0.0, 1.6
			Sound.hack_stop()
			Sound.success(v.pc.x, v.pc.y, v.pc.z)
			S.alarm_off[vi] = true
			if CFG.pc_wipes_cameras then
				S.footage_off[vi] = true
				ACQ.tell(TEXT.security_off, TEXT.security_off_sub, false, TEXT.security_off_long)
				log_("recordings: wiped at the security PC, vault " .. vi)
			end
			save_state()
			log_("alarm disabled at the security PC, vault " .. vi)
		end
	elseif at_pc then
		local pressed = world_prompt("pc", vi, v.pc, 0, v.pc.auto and 1.0 or 0.3, CFG.pc_wipes_cameras and "DISABLE ALARM AND CAMERAS" or "DISABLE THE VAULT ALARM", dt or 0)
		if pressed then
			HACK.on, HACK.t, HACK.done = true, 0.0, 0.0
			Sound.hack(v.pc.x, v.pc.y, v.pc.z)
		elseif not WP.pc.id then
			if (Input.key_name(CFG.key_interact) or Input.pad_down(CFG.pad_interact)) then
				HACK.on, HACK.t, HACK.done = true, 0.0, 0.0
				Sound.hack(v.pc.x, v.pc.y, v.pc.z)
			else
				lines[#lines + 1] = string.format(CFG.pc_wipes_cameras and TEXT.hint_hack_all or TEXT.hint_hack, Input.btn(CFG.key_interact, CFG.pad_interact))
			end
		end
	elseif HACK.on then
		HACK.on, HACK.t = false, 0.0
		Sound.hack_stop()
		ACQ.tell(TEXT.hack_stop, TEXT.hack_stop_sub, true, TEXT.hack_stop_long)
	end

	if S.mode == "idle" then
		if v and SLOW.to(v, "door", x, y, z) <= (v.auto_door and 2.2 or CFG.door_radius) then
			if S.robbed[vi] then
				lines[#lines + 1] = TEXT.vault_is_open
			elseif SLOW.door_open(ped, vi, v, dt or 0) then
				lines[#lines + 1] = TEXT.vault_already
			elseif is_jason(ped) and not CFG.jason_can_drill then
				lines[#lines + 1] = TEXT.only_lucia
			elseif CFG.kit_required and not KIT.drill then
				lines[#lines + 1] = TEXT.no_drill
			elseif SLOW.cooling(vi) > 0 then
				lines[#lines + 1] = string.format(TEXT.cooldown, math.ceil(SLOW.cooling(vi) / 60))
			elseif CFG.kit_required and KIT.charges < 1 and not (SLOW.paid_vaults and SLOW.paid_vaults[tostring(vi)]) then
				lines[#lines + 1] = TEXT.no_charges
			else
				local pn = CFG.kit_required and KIT.charges or -1
				if pn ~= SLOW.ptext_n then
					SLOW.ptext_n = pn
					SLOW.ptext = TEXT.drill_prompt .. (CFG.kit_required
						and string.format(TEXT.drill_prompt_charges, KIT.charges, KIT.charges == 1 and "" or "S") or "")
				end
				local ptext = SLOW.ptext
				local ppressed = drill_prompt(vi, v.door, ptext, dt or 0)
				if not DRILL_P.id then
					lines[#lines + 1] = string.format(TEXT.hint_drill, Input.btn(CFG.key_drill, CFG.pad_drill))
						.. (CFG.kit_required and string.format("  [%d charge%s]", KIT.charges, KIT.charges == 1 and "" or "s") or "")
				end
				if (ppressed or Input.key_name(CFG.key_drill) or SLOW.pad_val(CFG.pad_drill) > 0.5) then
					if v.auto_door then
						v.door = { x = x, y = y, z = z, h = nat(N.GET_ENTITY_HEADING, ped) or 0.0 }
						v.auto_door = nil
						Vaults.save_vaults()
					end
					if v.door.z then
						nat(N.SET_COORDS, ped, v.door.x, v.door.y, v.door.z, false, false, false, 0.0)
					end
					nat(N.SET_ENTITY_HEADING, ped, v.door.h)
					local placed_start = false
					do
						local sx, sy, sz = nat(N.GET_ENTITY_COORDS, ped, true)
						if type(sx) == "number" then
							-- ignore where the player stood sideways: line up with the vault's door spot
							local rx, ry = math.cos(v.door.h), math.sin(v.door.h)
							local lat = (sx - v.door.x) * rx + (sy - v.door.y) * ry - CFG.stand_side - (CFG.enter_anim and CFG.enter_side or 0)
							sx, sy = sx - lat * rx, sy - lat * ry
							log_(string.format("start: sideways correction %.2f m", -lat))
							Vaults.last_hit = nil
							Vaults.ray_flags = -1
							find_door(ped, { x = sx, y = sy, z = sz, h = v.door.h })
							Vaults.ray_flags = nil
							local hp = Vaults.last_hit
							if hp and (hp[1] ~= 0 or hp[2] ~= 0) then
								local dx, dy = hp[1] - sx, hp[2] - sy
								local d = math.sqrt(dx * dx + dy * dy)
								log_(string.format("start: door surface %.2f m ahead", d))
								if d > 0.05 and d < 3.0 then
									-- without the kneel-down clip nothing walks her forward, so place her at the drilling distance
										local want = (CFG.kneel_dist or 0.5) + (CFG.enter_anim and CFG.walk_in or 0)
									local k = want / d
									nat(N.SET_COORDS, ped, hp[1] - dx * k, hp[2] - dy * k, sz, false, false, false, 0.0)
									nat(N.SET_ENTITY_HEADING, ped, v.door.h)
									placed_start = true
								end
							end
						end
					end
					do
						local before = nat(N.GET_SELECTED_WEAPON, ped)
						local unarmed = nat(N.UNARMED_HASH, ped)
						if type(unarmed) ~= "number" or unarmed == 0 then unarmed = 0xA2719263 end
						if type(before) == "number" and before ~= unarmed then
							nat(N.SET_CURRENT_WEAPON, ped, unarmed, true, 0, false, false, 0)
							log_(string.format("holster: weapon 0x%08X -> 0x%08X", before,
								tonumber(nat(N.GET_SELECTED_WEAPON, ped)) or 0))
						end
					end
					SLOW.paid_vaults = SLOW.paid_vaults or {}
					if S.progress_vault ~= vi then
						if S.progress_vault then
							S.vault_progress[S.progress_vault] = S.progress
						end
						S.progress = S.vault_progress[vi] or 0.0
						S.progress_vault = vi
					end
					if CFG.kit_required and SLOW.fixed("drill_cost") and not SLOW.paid_vaults[tostring(vi)] then
						KIT.charges = math.max(0, KIT.charges - 1)
						SLOW.paid_vaults[tostring(vi)] = true
						SLOW.paid = vi
						Shop.save_kit()
					end
					S.mode = "drilling"
					S.vault = vi
					use_drill_fit(v)
					mg_reset()
					if CFG.drill_anim and CFG.anim_back ~= 0 and not placed_start then
						local bx, by, bz = nat(N.OFFSET_IN_WORLD, ped, 0.0, -CFG.anim_back, 0.0)
						if type(bx) == "number" then
							nat(N.SET_COORDS, ped, bx, by, bz, false, false, false, 0.0)
							nat(N.SET_ENTITY_HEADING, ped, v.door.h)
						end
					end
					do
						local ax, ay, az = nat(N.GET_ENTITY_COORDS, ped, true)
						ANCHOR = type(ax) == "number" and { x = ax, y = ay, z = az, h = v.door.h } or nil
					end
					if play_drill_anim(ped) then
						spawn_drill_prop(ped)
					else
						nat(N.SCENARIO, ped, CFG.weld_scenario, -1, true, 0, v.door.h, false)
					end
					log_(string.format("drilling started at vault %d (anim=%s)", vi, tostring(ANIM_STATE.playing)))
				end
			end
		end
	elseif S.mode == "drilling" then
		local cur = VAULTS[S.vault]
		local lh = ANCHOR and ANCHOR.h or ANIM_STATE.heading
		if CFG.lock_heading and lh and ANIM_STATE.playing then
			local now = nat(N.GET_ENTITY_HEADING, ped)
			if type(now) == "number" then
				local d = math.abs((now - lh + math.pi) % (2 * math.pi) - math.pi)
				if d > 0.05 then
					nat(N.SET_ENTITY_HEADING, ped, lh)
					ANIM_STATE.drift_n = (ANIM_STATE.drift_n or 0) + 1
					if ANIM_STATE.drift_n % 60 == 1 then
						local back = nat(N.GET_ENTITY_HEADING, ped)
						log_(string.format("lucia heading: drifted %d deg, after reset %s", math.floor(math.deg(d) + 0.5),
							type(back) == "number" and string.format("%d deg off", math.floor(math.deg(math.abs((back - lh + math.pi) % (2 * math.pi) - math.pi)) + 0.5)) or "?"))
					end
				end
			end
		end
		if not cur or SLOW.to(cur, "cancel", x, y, z) > CFG.cancel_radius then
			stop_drilling(ped, TEXT.drill_moved)
		elseif (function()
			local clash = SLOW.fixed("key_clash")
			local function hit(k: string): boolean
				return not (clash and string.upper(k) == string.upper(CFG.key_drill)) and Input.key_name(k)
			end
			if hit(CFG.back_key) or hit(CFG.key_stop) then return true end
			for _, k in CFG.stop_keys do
				if hit(k) then return true end
			end
			return Input.pad_just(CFG.pad_stop) and not (clash and CFG.pad_stop == CFG.pad_drill)
		end)() then
			stop_drilling(ped, TEXT.drill_stopped_long, true)
		elseif CFG.drill_minigame then
			local mg_line = mg_tick(dt or 0)
			if not (UI and CFG.native_gauges) then lines[#lines + 1] = mg_line end
			Sound.listener()
			PROP.fresh = nil
			if MG.jammed_now then
				MG.jammed_now = false
				Sound.stop()
				Sound.once("drill_jam")
			end
			local inside = MG.ina and MG.inb
			local want = inside and "drill_run" or "drill_strain"
			if want == Sound.DRILL.want then
				Sound.DRILL.hold = (Sound.DRILL.hold or 0) + (dt or 0)
			else
				Sound.DRILL.want, Sound.DRILL.hold = want, 0
			end
			if MG.jam > 0 then
				Sound.loop("")
			elseif Sound.DRILL.cur == "" then
				Sound.loop("drill_run")
			elseif Sound.DRILL.hold >= CFG.sound_switch_delay then
				Sound.loop(want)
			else
				Sound.loop(Sound.DRILL.cur)
			end
			shake_drill(MG.jam <= 0)
			if S.progress >= 0.05 and not S.alarm_off[S.vault] and not SLOW.heist.rung[S.vault] then
				SLOW.trip_vault_alarm(S.vault, ped, x, y, z, false, false)
				ACQ.tell(TEXT.vault_alarm, nil, true, TEXT.vault_alarm_long)
			end
			if S.progress >= 1.0 then open_vault(ped, S.vault) end
		elseif (Input.key_name(CFG.key_drill) or Input.pad_down(CFG.pad_drill)) then
			S.progress = math.min(1.0, S.progress + (dt or 0) / CFG.drill_seconds)
			SLOW.hold_paused, SLOW.hold_t = false, 0.3
			Sound.listener()
			Sound.loop("drill_run")
			PROP.fresh = nil
			shake_drill(true)
			if ANIM_STATE.playing then
				ANIM_STATE.check = (ANIM_STATE.check or 0) + (dt or 0)
				if ANIM_STATE.check >= 1.0 then
					ANIM_STATE.check = 0
					local dh, ch = j32(DRILL_DICT), j32(ANIM_STATE.clip)
					if nat(N.IS_PLAYING_ANIM, ped, dh, ch, 3) ~= true then
						nat(N.PLAY_SCRIPTED_ANIM, ped, anim_params(dh, ch, { name = "loop", dur = -1, flags = 1 }))
						log_("drill anim: restarted " .. ANIM_STATE.clip)
					end
				end
			end
			if S.progress >= 0.05 and not S.alarm_off[S.vault] and not SLOW.heist.rung[S.vault] then
				SLOW.trip_vault_alarm(S.vault, ped, x, y, z, false, false)
				ACQ.tell(TEXT.vault_alarm, nil, true, TEXT.vault_alarm_long)
			end
			if S.progress >= 1.0 then open_vault(ped, S.vault) end
		else
			SLOW.hold_paused, SLOW.hold_t = true, 0.3
			Sound.stop()
			shake_drill(false)
		end
	end

	local bv, bvi, bd = nearest_vault(x, y, z, CFG.leave_radius + 100)
	local hold_now = false
	do
		local want = bv ~= nil and SLOW.in_bank(bv, x, y, z) and S.alarm_off[bvi] == true
		GUARD.t = GUARD.t + (dt or 0)
		if want and (not GUARD.on or GUARD.t >= 2.0) then
			GUARD.on, GUARD.t, GUARD.n = true, 0.0, GUARD.n + 1
			pcall(vise.storage.set, "alarm_guard", GUARD.n)
		elseif not want and GUARD.on then
			GUARD.on = false
			pcall(vise.storage.set, "alarm_guard", 0)
		end
	end
	if S.reported then
		S.reported_t += (dt or 0)
		-- over once the stars are gone and nobody is still reporting
		if S.reported_t > 5.0 and nat(N.GET_WANTED, ped) == 0 and nat(N.WITNESSES, ped) ~= true then
			S.reported = false
		end
	elseif bv and SLOW.to(bv, "leave", x, y, z) <= CFG.leave_radius and (S.alarm_off[bvi] or S.robbed[bvi]) and nat(N.WITNESSES, ped) == true then
		S.reported, S.reported_t = true, 0.0
		SLOW.absolve_wait, SLOW.clean_left = false, 0
		if GUARD.hold then
			GUARD.hold = false
			nat(N.SET_MAX_WANTED, GUARD.max)
		end
		log_("witness report: protection off, the game decides the wanted level")
	end
	-- how long this character has had no stars; the protection never starts on a wanted player
	S.calm = nat(N.GET_WANTED, ped) == 0 and (S.calm or 0) + (dt or 0) or 0.0
	if bv and SLOW.in_bank(bv, x, y, z) then
		if bv.server and not S.footage_off[bvi] and SCAN_ACC + (dt or 0) >= 0.5 then
			local ent = S.server_ent[bvi]
			if not bv.server.auto and not S.server_looked[bvi] and not (ent and vise.native.handle_valid(ent)) then
				S.server_looked[bvi] = true
				ent = Vaults.find_server(ped, bv)
				S.server_ent[bvi] = ent
			end
			if ent and nat(N.DAMAGED_BY_PED, ent) == true then
				S.footage_off[bvi] = true
				save_state()
				ACQ.tell(TEXT.rec_gone, TEXT.rec_gone_sub, false, TEXT.rec_gone_long)
				log_("recordings: server entity damaged")
			end
		end
		if not S.footage_off[bvi] and nat(N.SHOOTING, ped) == true then
			local m, hp = Vaults.aim_ray(ped)
			local ms = type(m) == "string" and ("0x" .. string.upper(string.sub(m, 3))) or nil
			local is_rack = false
			for _, k in ipairs(RACK_KEYS) do if ms == k then is_rack = true end end
			local sv = bv.server
			if not is_rack and hp and sv and sv.hit and not sv.auto
				and dist(hp.x, hp.y, hp.z, sv.hit.x, sv.hit.y, sv.hit.z) <= 1.0 then is_rack = true end
			if (S.shot_log_t or 0) <= 0 then
				S.shot_log_t = 1.0
				log_(string.format("shot in bank: hit model %s at (%s)", tostring(ms),
					hp and string.format("%.1f, %.1f, %.1f", hp.x, hp.y, hp.z) or "-"))
			end
			if is_rack then
				S.footage_off[bvi] = true
				save_state()
				ACQ.tell(TEXT.rec_gone, TEXT.rec_gone_sub, false, TEXT.rec_gone_long)
				log_("recordings: shot the server rack (" .. tostring(ms) .. ")")
			end
		end
		S.shot_log_t = (S.shot_log_t or 0) - (dt or 0)
		local w = nat(N.GET_WANTED, ped)
		local wit = nat(N.WITNESSES, ped) == true
		if type(w) == "number" and (w ~= S.last_wanted or wit ~= S.last_wit) then
			log_(string.format("bank: wanted %s -> %d, witnesses active=%s, score=%s, alarm %s",
				tostring(S.last_wanted), w, tostring(wit), tostring(nat(N.WANTED_SCORE, ped)),
				S.alarm_off[bvi] and "cut" or "armed"))
			S.last_wanted, S.last_wit = w, wit
		end
		if S.alarm_off[bvi] and not wit and not S.reported and SLOW.in_box(bv, x, y, z) and CFG.hold_wanted
			and w == 0 and (GUARD.hold or S.calm >= 3.0) then
			if not GUARD.hold then
				local m = nat(N.GET_MAX_WANTED)
				GUARD.max = (type(m) == "number" and m > 0) and m or 5
				GUARD.hold = true
				log_(string.format("bank: wanted cap held at 0 (was %d)", GUARD.max))
			end
			nat(N.SET_MAX_WANTED, 0)
			if not SLOW.cap_flag then
				SLOW.cap_flag = true
				pcall(vise.storage.set, "cap_held", true)
			end
			hold_now = true
		end
		if in_bank_interior(bvi, bv, x, y, z) then
			if S.alarm_off[bvi] and not S.reported then S.job = bvi end
			if CFG.status_badges and UI then
				SLOW.badges.alarm = not S.alarm_off[bvi]
				SLOW.badges.cctv = (not S.alarm_off[bvi]) and (not S.footage_off[bvi]) and bv.server ~= nil
				SLOW.badges.drill = CFG.kit_required and (KIT.drill and KIT.charges or -1) or nil
				STATUS.badges = SLOW.badges
			elseif CFG.status_rows then
				lines[#lines + 1] = { "Alarm", S.alarm_off[bvi] and "Cut" or "Armed", not S.alarm_off[bvi] }
				lines[#lines + 1] = { TEXT.row_cctv, S.footage_off[bvi] and TEXT.row_wiped or (bv.server and TEXT.row_recording or TEXT.row_unmapped),
					not S.footage_off[bvi] }
				if CFG.kit_required then
					lines[#lines + 1] = KIT.drill and { TEXT.row_charges, tostring(KIT.charges), KIT.charges < 1 }
						or { "Drill", "None", true }
				end
			end
		end
	end
	SLOW.t += (dt or 0)
	local slow = SLOW.t >= 0.25
	if slow then
		SLOW.t = 0.0
		if #OPENED > 0 then SLOW.shut_far(x, y, z) end
		if bvi and SLOW.shut[bvi] and bd and bd < 40 then SLOW.shut_near(bvi, bd) end
	end
	for pass = 1, slow and 2 or 0 do
		local tbl = pass == 1 and S.alarm_off or S.footage_off
		for i, on in pairs(tbl) do
			local fv = VAULTS[i]
			if on and fv and dist(x, y, z, fv.door.x, fv.door.y, fv.door.z) > CFG.leave_radius * 2 then
				tbl[i] = nil
				save_state()
			end
		end
	end
	for i, done in pairs(slow and S.robbed or EMPTY_LINES) do
		local rv = VAULTS[i]
		if done and rv and SLOW.to(rv, "leave", x, y, z) > CFG.leave_radius then
			S.robbed[i] = nil
			if BIG and BIG.ready then pcall(BIG.breach_soon) end
			if not S.reported and not S.job_wanted then
				SLOW.absolve_wait = true
				if S.footage_off[i] then SLOW.close_bank(i) end
			end
		end
	end

	if next(SLOW.close) then SLOW.close_tick(dt or 0) end
	if SLOW.absolve_wait and slow then SLOW.absolve_tick(ped) end
	if (SLOW.clean_left or 0) > 0 then SLOW.clean_again(ped, dt or 0) end

	SCAN_ACC = SCAN_ACC + (dt or 0)
	if SCAN_ACC >= 0.5 then
		SCAN_ACC = 0.0
	end

	if GUARD.hold and not hold_now then
		GUARD.hold = false
		nat(N.SET_MAX_WANTED, GUARD.max)
		log_(string.format("bank: wanted cap back to %d", GUARD.max))
	end
	-- left the bank after cutting the alarm, no stars and nobody reporting: the police forget you
	local jv = S.job and VAULTS[S.job]
	if slow and jv then
		if S.reported or nat(N.GET_WANTED, ped) ~= 0 then
			S.job = nil
		elseif S.calm >= 3.0 and nat(N.WITNESSES, ped) ~= true and not in_bank_interior(S.job, jv, x, y, z) then
			S.job = nil
			SLOW.clean_crimes(ped, "left the bank unseen")
			SLOW.clean_left = 15
		end
	end
	do
		local T = SLOW.heist
		local got = nat(N.GET_WANTED, ped)
		local w = type(got) == "number" and got or 0
		local step = dt or 0

		-- wanted: nothing may be cleared, now or after the stars are lost
		if w > 0 then S.job_wanted = true; SLOW.absolve_wait, SLOW.clean_left, S.job = false, 0, nil end
		-- Diagnostic all-bank ESP is disabled by default; skip its sync entirely.
		if CFG.redzone_esp == true then SLOW.zone_esp_sync() end

		for i in pairs(T.seen) do
			if not S.alarm_off[i] and not T.rung[i] and not T.timers[i] then T.seen[i] = nil end
		end
		for i in pairs(T.rung) do
			local v = VAULTS[i]
			if w == 0 and (not v or SLOW.to(v, "leave", x, y, z) > CFG.leave_radius * 2) then
				T.rung[i], T.seen[i] = nil, nil
				if T.focus == i then T.focus = nil end
			elseif S.alarm_off[i] then
				S.alarm_off[i] = nil -- an alarm that has gone off cannot be cut again
			end
		end

		if CFG.heist_seconds > 0 and (SLOW.fixed("multi_timer") or next(T.timers) == nil) and bv
			and S.alarm_off[bvi] and not T.seen[bvi] and not T.rung[bvi] and not T.timers[bvi] and SLOW.in_bank(bv, x, y, z) then
			T.timers[bvi], T.focus, T.seen[bvi] = CFG.heist_seconds, bvi, true
		end

		local function ring(i: number, quiet: boolean?, from_zone: boolean?)
			SLOW.trip_vault_alarm(i, ped, x, y, z, quiet, from_zone)
		end

		local inside = bv ~= nil and SLOW.in_bank(bv, x, y, z)
		-- A wanted star from drilling/crimes must not bypass an active vault countdown.
		-- If no countdown is running (e.g. timer disabled), wanted can still trip the alarm.
		if inside and w > 0 and not T.rung[bvi] and S.alarm_off[bvi] and not T.timers[bvi] then
			ring(bvi)
		end
		for i, left in pairs(T.timers) do
			local v = VAULTS[i]
			if not v or (not SLOW.fixed("outrun") and SLOW.to(v, "leave", x, y, z) > CFG.leave_radius) then
				T.timers[i], T.seen[i], S.alarm_off[i] = nil, nil, nil -- got away in time
				if T.focus == i then T.focus = nil end
			elseif left - step > 0 then
				T.timers[i] = left - step
			else
				T.timers[i] = nil
				local outside = not SLOW.in_bank(v, x, y, z)
				-- Timer expiry is one complete security event in either location:
				-- create the active minimap red zone AND trip the bank alarm now.
				-- Previously the outside path made only a zone, while the inside
				-- path made only a response record; neither path did both.
				SLOW.zone_make(i)
				SLOW.cctv_notice()
				local Z = T.zones[i]
				if Z then
					log_(string.format("timer expiry: red-zone state active for bank %d at (%.1f, %.1f), radius %.1f m",
						i, Z.x, Z.y, Z.r))
					local within_zone = math.sqrt((x - Z.x) ^ 2 + (y - Z.y) ^ 2) <= Z.r
					Z.triggered = within_zone -- only mark triggered if expiry already caught the player inside
					Z.armed = not within_zone
					if within_zone then
						-- Already inside the boundary: apply wanted response now.
						local alarm_wanted = math.max(w, CFG.wanted_on_alarm or 4)
						if alarm_wanted > w then
							if GUARD.hold then
								GUARD.hold = false
								nat(N.SET_MAX_WANTED, (type(GUARD.max) == "number" and GUARD.max > 0) and GUARD.max or 5)
								log_("bank alarm: released zero-star wanted cap for vault response")
							end
							nat(N.SET_MAX_WANTED, math.max(5, alarm_wanted))
							nat(N.SET_WANTED, ped, alarm_wanted)
							local applied = tonumber(nat(N.GET_WANTED, ped)) or 0
							log_(string.format("bank alarm: timer expired inside red zone; requested %d wanted stars, game applied %d", alarm_wanted, applied))
						end
					end
				else
					log_(string.format("timer expiry: red-zone creation failed for bank %d (red_zone_seconds=%s)",
						i, tostring(CFG.red_zone_seconds)))
				end
				ring(i)
				if not outside then T.guard_bank = i end
				log_(string.format("[ZED_BankHeist] heist timer expired: bank=%d location=%s red_zone=%s alarm=triggered",
					i, outside and "outside" or "inside", tostring(T.zones[i] ~= nil)))
				if w == 0 and outside and nat(SLOW.N_IN_VEHICLE, ped, false) == true then
					T.veil = 30.0
				end
			end
		end
		-- one timer on screen: the nearest robbed bank
		local near, near_d = nil, math.huge
		for i in pairs(T.timers) do
			local d = SLOW.to(VAULTS[i], "leave", x, y, z)
			if d < near_d then near, near_d = i, d end
		end
		T.vi = near
		if near then T.left = T.timers[near] end
		SLOW.timer_near = near_d <= CFG.timer_show_radius
		-- The warning sound is only valid while the player is physically inside
		-- the bank whose countdown is being displayed. Stop it immediately on exit.
		local timer_inside = near ~= nil and VAULTS[near] ~= nil and SLOW.in_bank(VAULTS[near], x, y, z)
		if near and SLOW.timer_near and timer_inside and T.left <= (CFG.timer_sound_at or 10.0) then
			Sound.timer(near, x, y, z)
		elseif (not near or not SLOW.timer_near or not timer_inside) and Sound.TIMER.played and SLOW.fixed("timer_sound") then
			Sound.timer_stop()
		end
		-- Evacuation is independent of red-zone creation and player distance.
		local perf_phase = ZED_Bank_perf_clock()
		SLOW.evac_tick(step)
		ZED_Bank_perf_report("civilian evacuation", perf_phase)
		-- Guards turn hostile only if the countdown hit zero with the player inside.
		local gb = T.guard_bank
		if gb and not T.rung[gb] then gb, T.guard_bank = nil, nil end
		perf_phase = ZED_Bank_perf_clock()
		SLOW.guard_hostile_tick(ped, x, y, z, gb ~= nil, step)
		ZED_Bank_perf_report("hostile bank guards", perf_phase)
		-- police sent to a bank whose timer ran out with the player inside (no red zone)
		perf_phase = ZED_Bank_perf_clock()
		for i, R in pairs(T.responses) do
			R.left -= step
			if R.left <= 0 or T.zones[i] then
				SLOW.response_clear(i)
			elseif CFG.zone_patrol_enabled then
				-- Inside-bank timer expiry uses a response record rather than a red-zone
				-- record. Run the same native helicopter deployment/update against it so
				-- the patrol Buzzard is not skipped merely because the player stayed inside.
				run_zone_dispatch("cruiser", zone_spawn_cruiser, R, ped, step)
				run_zone_dispatch("helicopter", zone_spawn_helicopter, R, ped, step)
			end
		end
		ZED_Bank_perf_report("response dispatch", perf_phase)
		perf_phase = ZED_Bank_perf_clock()
		for zi, Z in pairs(T.zones) do
			if Z.retreating then
				if type(zone_retreat_tick) == "function" and zone_retreat_tick(Z, ped, step) then
					log_("[ZED_BankHeist] all responding units cleared beyond despawn distance; final cleanup bank=" .. tostring(zi))
					SLOW.zone_clear(zi)
				end
			else
				Z.left -= step
				SLOW.zone_appear_blink(Z, step)
				SLOW.zone_blink(Z, step)
				if Z.left <= 0 then
					SLOW.zone_retire(zi)
				else
				-- Spawn bank patrols as soon as this red zone exists. This runs
				-- regardless of whether the player is inside, outside, or near it.
				-- Spawn coordinates and driving destination are derived only from Z.
				if CFG.zone_patrol_enabled then
					run_zone_dispatch("cruiser", zone_spawn_cruiser, Z, ped, step)
					run_zone_dispatch("helicopter", zone_spawn_helicopter, Z, ped, step)
					-- Preserve the game's native bank/site alarm, but do not create a
					-- player-owned incident that can turn these patrols into pursuits.
					Z.patrol_t = (Z.patrol_t or 0) + step
					if Z.patrol_t >= (CFG.zone_patrol_refresh or 6.0) then
						Z.patrol_t = 0.0
						local zv = VAULTS[Z.i]
						if zv and zv.door and not Z.site_alarm_triggered then
							local site = nat(N.NEAREST_SITE, zv.door.x, zv.door.y, zv.door.z, 60.0, false, false)
							if type(site) == "number" and site ~= 0 then
								nat(SLOW.N_TRIGGER_ALARM, site)
								-- Alarm activation alone must NOT request wanted-level police response.
								-- The existing red-zone entry check below is the sole trigger.
								log_("[ZED_BankHeist] native bank alarm activated; wanted response deferred until red-zone entry")
								Z.site_alarm_triggered = true
							end
						end
					end
				end
				-- 2D radius only so approaching from >15m above/below still triggers
				local within = math.sqrt((x - Z.x) ^ 2 + (y - Z.y) ^ 2) <= Z.r
				if not within then
					Z.armed = true -- someone already inside the circle at zero has to leave it first
				elseif Z.armed then
					Z.armed = false
					-- first entry or re-entry with wanted level below target raises wanted level
					if not Z.triggered or (SLOW.fixed("zone_repeat") and w < CFG.wanted_on_alarm) then
						Z.triggered = true
						nat(N.SET_WANTED, ped, math.max(w, CFG.wanted_on_alarm))
						ring(Z.i, not SLOW.in_bank(VAULTS[Z.i], x, y, z), true)
					end
				end
			end
			end
		end
		ZED_Bank_perf_report("red-zone dispatch and blink", perf_phase)

		local fv = T.focus and VAULTS[T.focus]
		for i, wait in pairs(T.fires) do
			local v = VAULTS[i]
			if wait - step > 0 then
				T.fires[i] = wait - step
			else
				local site = v and nat(N.NEAREST_SITE, v.door.x, v.door.y, v.door.z, 60.0, false, false)
				if type(site) == "number" and site ~= 0 then
					T.fires[i] = nil
					nat(SLOW.N_TRIGGER_ALARM, site)
						-- Native alarm is independent of wanted response. The existing
						-- red-zone entry check is the only place that raises wanted level.
						log_(string.format("bank alarm: triggered site 0x%08X; wanted response deferred until red-zone entry", site))
				else
					log_(string.format("bank alarm: native site lookup failed for bank %d (result=%s); retrying",
						i, tostring(site)))
					T.fires[i] = 0.5 -- retry until bank interior/site streams in
				end
			end
		end
		T.w = w
		T.veil = math.max(0, T.veil - step)
		if fv and T.t >= 0.5 then
			T.t = 0.0
			if T.veil > 0 and w == 0 then nat(SLOW.N_FORGET, ped, 0, string.rep("\0", 16)) end
		end
	end
	-- Diagnostic ESP switches are disabled in the immutable source config above.
	-- Do not write to CFG here: VISE exposes configuration as a read-only table.
	local perf_phase = ZED_Bank_perf_clock()
	cop_exports.responding_unit_esp_sync(dt)
	ZED_Bank_perf_report("responding-unit cleanup and ESP sync", perf_phase)
	SLOW.native_audit_tick(dt)
	SLOW.at = { x = x, y = y, z = z }
	-- repair: a cap left at 0 (reload or crash while protected) would block every star
	if SLOW.cap_flag == nil then
		local okc, c = pcall(vise.storage.get, "cap_held")
		SLOW.cap_flag = okc and c == true
	end
	if SLOW.cap_flag and not hold_now and slow and (tonumber(nat(N.GET_MAX_WANTED)) or 0) > 0 then
		SLOW.cap_flag = false
		pcall(vise.storage.set, "cap_held", false)
	end
	if slow and bv and not hold_now and (SLOW.cap_flag or not SLOW.fixed("wanted_cap")) and nat(N.GET_MAX_WANTED) == 0 then
		nat(N.SET_MAX_WANTED, 5)
		log_("bank: wanted cap was stuck at 0 - set back to 5")
	end
	S.hud_lines = lines
	STATUS.lines = lines
	CustomPrompt.sweep()
	ZED_Bank_perf_report("main tick total", main_perf_started)
end)

Vaults.load_vaults()
SLOW.xyz_load()
State.load_state()
pcall(vise.storage.set, "alarm_guard", 0)
Shop.load_kit()
load_drill_fit()
vise.on_unload(function(reason)
	if BIG and BIG.ready then pcall(BIG.unload) end
	Sound.alarm_stop()
	Sound.hack_stop()
	SLOW.zone_clear()
	if GUARD.hold and vise.native.available() then
		pcall(vise.native.call, N.SET_MAX_WANTED[1], N.SET_MAX_WANTED[2], GUARD.max)
	end
	if vise.native.available() then
		for i = 1, #OPENED do
			local r = OPENED[i]
			if r.hidden or r.hold then
				pcall(vise.native.call, N.SET_COLLISION[1], N.SET_COLLISION[2], r.ent, true, true, true)
				pcall(vise.native.call, N.SET_VISIBLE[1], N.SET_VISIBLE[2], r.ent, true)
			end
		end
	end
	if PROP.ent and vise.native.available() then
		pcall(vise.native.call, N.DELETE_OBJECT[1], N.DELETE_OBJECT[2], buffer.fromstring(PROP.ent))
	end
	if vise.native.available() then
		local busy = HAND.ent ~= nil
		for _, h in ipairs({ COUNTER.ent, HAND.ent }) do
			if h then pcall(vise.native.call, N.DELETE_OBJECT[1], N.DELETE_OBJECT[2], buffer.fromstring(h)) end
		end
		local ped = busy and player() or nil
		if ped then pcall(vise.native.call, N.CLEAR_TASKS[1], N.CLEAR_TASKS[2], ped, false, false) end
	end
	if S.mode == "drilling" and vise.native.available() then
		local ped = player()
		if ped then pcall(vise.native.call, N.CLEAR_TASKS[1], N.CLEAR_TASKS[2], ped, false, false) end
	end
end)

-- VISE's native Luau watcher reloads this entry and scripts/lib dependencies.
-- Do not add a parallel filesystem/reload loop; use the documented VISE watcher.

State.watch()

vise.log(string.format("[ZED_BankHeist] ZED_BankHeist v%s loaded (%s build). %d vault(s).%s%s", MOD_VERSION,
	RELEASE and "public" or "dev", #VAULTS, CFG.mapping_menu and (" " .. CFG.map_key .. ": mapping menu.") or "",
	CFG.dev_keys and " Ctrl+Numpad7 save door spot, 8 save server spot, 1 save security PC spot, 6 find alarm box, 3 flip swing, 9 forget, 0 reset this bank, + Yasmani counter, - test kit, * reset robbery cooldown." or ""))
