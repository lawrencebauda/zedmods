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
-- THANKS to sanjooo-wav (https://github.com/sanjooo-wav) for contributing commits to this mod (https://github.com/sanjooo-wav/zedmods):
-- the scene of taking the vault drill from Yasmani's counter (lib/ZED_Core/ZED_Pickup.luau).
local RELEASE = true
local MOD_VERSION = "1.0.26"

-- THE MOTHER FILE: settings, natives, log and small helpers live in lib/ZED_Core/ZED_Core.luau; every other file requires the same one.
local Core = require("ZED_Core/ZED_Core")
local CFG, N, log_, nat, dist, player = Core.CFG, Core.N, Core.log, Core.nat, Core.dist, Core.player
for _, k in ipairs({ "key_ring_left", "key_ring_right", "key_stop", "key_drill", "key_interact" }) do
	CFG[k] = string.upper(tostring(CFG[k] or ""))
end

vise.log("[ZED_BankHeist] BUILD 2026-12-30.116: big bank: officers with the FF-50 aim better, their map icons move every frame") -- raise with every release, tells which files run

local VAULTS = Core.VAULTS


local S = Core.S

-- Screen: lib/ZED_Core/ZED_Hud.luau (words and layout to edit are at its top). After the key names above are in capitals, it binds one of them.
local Hud = require("ZED_Core/ZED_Hud")
local TEXT = Hud.TEXT
local UI, STATUS, HACK, ACQ = Hud.UI, Hud.STATUS, Hud.HACK, Hud.ACQ
local toast, notice = Hud.toast, Hud.notice

-- Every prompt of the mod: lib/ZED_Core/ZED_CustomPrompt.luau
local CustomPrompt = require("ZED_Core/ZED_CustomPrompt") -- a mistake in that file stops this version here; after a hot reload VISE keeps the running one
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

-- Yasmani: lib/ZED_Core/ZED_Shop.luau. Shop.SHOP (where she is) and Shop.save_kit can change, so they are always used through Shop.
local Shop = require("ZED_Core/ZED_Shop")
local KIT, YAS, COUNTER, HAND, PICK_SPOT = Shop.KIT, Shop.YAS, Shop.COUNTER, Shop.HAND, Shop.PICK_SPOT
local yas_give, yas_tick, yas_open_list = Shop.yas_give, Shop.yas_tick, Shop.yas_open_list
-- The banks and their vault doors: lib/ZED_Core/ZED_Vaults.luau
local Vaults = require("ZED_Core/ZED_Vaults")
local OPENED, find_door, open_door, nearest_vault = Vaults.OPENED, Vaults.find_door, Vaults.open_door, Vaults.nearest_vault
local in_bank_interior = Vaults.in_bank_interior
local DOOR_KEEP_T = 0
-- Robbed banks, cooldown, heat, getaway, loaded saves: lib/ZED_Core/ZED_BankState.luau
local State = require("ZED_Core/ZED_BankState")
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

local DrillModule = require("ZED_Core/ZED_RuntimeDrills")
local Drill = DrillModule()
local DRILL_DICT, DRILL_CLIPS = Drill.DRILL_DICT, Drill.DRILL_CLIPS
local DRILL_ENTER, DRILL_EXIT = Drill.DRILL_ENTER, Drill.DRILL_EXIT
local j32 = Drill.j32
local anim_params, ANIM_STATE = Drill.anim_params, Drill.ANIM_STATE
local play_drill_anim = Drill.play_drill_anim

-- Keyboard and controller: lib/ZED_Core/ZED_Input.luau
local Input = require("ZED_Core/ZED_Input")
SLOW.key_just, SLOW.pad_val, SLOW.pad_label, SLOW.GLYPH = Input.key_just, Input.pad_val, Input.pad_label, Input.GLYPH

-- Every sound of the bank robberies: lib/ZED_Core/ZED_Sound.luau
local Sound = require("ZED_Core/ZED_Sound")

-- The drill, her drilling, the two rings: lib/ZED_Core/ZED_Drilling.luau. Drilling.anchor (where she kneels) changes, so it is always read there.
local Drilling = require("ZED_Core/ZED_Drilling")
local PROP, MG = Drilling.PROP, Drilling.MG
Hud.gauges(MG) -- drill rings, hacking, messages

local RACK_KEYS = { "0x1D76C3A09945F3A7" }

local MAP = { grab = false, page = "main", on = false, sel = 1, fire = nil :: string?, status = {} :: { string }, bank = "" }

local SCAN_ACC = 0.0
require("ZED_Core/ZED_Evacuation") -- SLOW.evac_start, SLOW.evac_tick, SLOW.guard_hostile_tick
require("ZED_Core/ZED_Witness") -- SLOW.witness_tick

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
local CopDeployments = require("ZED_Core/ZED_RuntimeCopDeployments")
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
local MapPlacements = require("ZED_Core/ZED_RuntimeMapPlacements")
MapPlacements({ COP=cop_exports })
local AlarmModule = require("ZED_Core/ZED_RuntimeAlarms")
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
	if next(SLOW.evac) ~= nil or #SLOW.unit_orphans > 0 then return false end
	if S.mode ~= "idle" or S.pending_open or HACK.on or HACK.done > 0 or MAP.on or CFG.dev_keys then return false end
	if GUARD.on or GUARD.hold or #OPENED > 0 or ACQ.t > 0 or ACQ.m.t > 0 or Hud.CARD.t > 0 or S.toast_t > 0 or (S.obj_t or 0) > 0 then return false end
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

require("ZED_Core/ZED_Menu") -- SLOW.menu_tick, SLOW.save_settings, SLOW.xyz_load

-- Sinfrontera Big One adapter: isolated mission state, no access to ZED's
-- eight-bank SLOW/S/KIT/VAULTS tables except the read-only kit entitlement.
local BIG = require("ZED_Core/ZED_BigAdapter")()

local function ZED_Bank_perf_clock(): number?
	if CFG.logging == false then return nil end -- only for the log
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
	Input.poll(dt or 0)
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
		Drilling.remove_drill_prop()
		ANIM_STATE.playing, ANIM_STATE.heading, Drilling.anchor = false, nil, nil
		S.mode, S.vault, S.pending_open, S.progress = "idle", nil, nil, 0.0
		if SLOW.fixed("reset_paid") then SLOW.paid = nil end
		for _, t in { S.server_ent, S.server_looked, OPENED } do table.clear(t) end
		if not SLOW.fixed("keep_heat") then SLOW.clear_heat() end
		HACK.on, HACK.t, HACK.done = false, 0.0, 0.0
		if GUARD.hold then nat(N.SET_MAX_WANTED, GUARD.max) end
		SLOW.getaway_end("new player ped")
		SLOW.witness = nil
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
		-- once near she stays near for another 0.3 m: on the edge the game's prompt would be made and removed again and again
		local near_shop = Shop.SHOP ~= nil and S.mode == "idle"
			and dist(x, y, z, Shop.SHOP.x, Shop.SHOP.y, Shop.SHOP.z) <= (Shop.SHOP.sign and 12.0 or CFG.shop_radius) + (YAS.near and 0.3 or 0.0)
		YAS.near = near_shop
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
				YAS.full = COUNTER.hands_full(ped, dt or 0) -- two bags: greyed out, cannot be used
				world_prompt("kit", 1, { x = PICK_SPOT.x, y = PICK_SPOT.y, z = PICK_SPOT.z, h = PICK_SPOT.h, grey = YAS.full }, COUNTER.fit.fwd, COUNTER.fit.up + 0.15,
					"TAKE THE VAULT KIT", dt or 0)
				if YAS.full then
					-- the drill stays where it is until she puts a bag down
				elseif Input.key_name(CFG.key_interact) or SLOW.pad_val(CFG.pad_interact) > 0.5 then yas_give() end
			end
			-- a breaching charge on his counter: first its own prompt (ZED_BigAdapter.luau), both would listen to the same key
			local charge_here = SLOW.charge_shop ~= nil and SLOW.charge_shop.waiting()
			if near_shop and KIT.drill and YAS.list == nil and not YAS.pick and ACQ.t <= 0 and PICK_SPOT and not charge_here then
				world_prompt("buy", 1, PICK_SPOT, COUNTER.fit.fwd, COUNTER.fit.up + 0.15, "BUY DRILL CHARGES", dt or 0)
				if Input.key_name(CFG.key_interact) or SLOW.pad_val(CFG.pad_interact) > 0.5 then yas_open_list() end
			end
			local placing = want_drill and not YAS.at_counter and (COUNTER.fails or 0) < 30
			local at_spot = (not YAS.at_counter and not placing)
				or (YAS.at_counter and not YAS.full and not WP.kit.id and dist(x, y, z, PICK_SPOT.x, PICK_SPOT.y, PICK_SPOT.z) <= 1.5)
			YAS.metres = Shop.SHOP and dist(x, y, z, Shop.SHOP.x, Shop.SHOP.y, Shop.SHOP.z) or 0.0
			yas_tick(near_shop, at_spot, not WP.buy.id and not charge_here)
			if YAS.pick then
				YAS.pick = false
				wp_drop("kit")
				if YAS.take then YAS.take:hide() end
				if YAS.buy then YAS.buy:hide() end
				local ok, done = pcall(COUNTER.pickup, ped)
				COUNTER.pace(ped, nil) -- also after an error: she must never stay slow
				ANIM_STATE.each, HAND.custom = nil, nil
				pcall(COUNTER.hold_end) -- also after an error
				if not (ok and done) then
					log_("pickup: did not play through (" .. tostring(done) .. ")")
					pcall(Shop.hand_remove)
					pcall(Shop.counter_remove)
				end
				if done ~= "retry" and done ~= "cancelled" and Shop.KIT.drill then Hud.item(Hud.TEXT.drill_added, true) end -- like "+1 Drill Charge", with its sound
				if ok and (done == "retry" or done == "cancelled") then
					YAS.take_back() -- the desk was out of reach, or the player walked on: the drill stays there and can be taken again
					if done == "retry" then toast("Get closer to the desk") end
				end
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
							Hud.no_funds("$" .. tostring(CFG.charge_price))
						elseif result == "ok" then
							KIT.charges = KIT.charges + CFG.charges_per_pack
							Shop.save_kit()
							Hud.item(string.format("+%d %s", CFG.charges_per_pack, if CFG.charges_per_pack == 1 then TEXT.item_charge else TEXT.item_charges), true)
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
					Drilling.use_drill_fit(v)
					Drilling.mg_reset()
					if CFG.drill_anim and CFG.anim_back ~= 0 and not placed_start then
						local bx, by, bz = nat(N.OFFSET_IN_WORLD, ped, 0.0, -CFG.anim_back, 0.0)
						if type(bx) == "number" then
							nat(N.SET_COORDS, ped, bx, by, bz, false, false, false, 0.0)
							nat(N.SET_ENTITY_HEADING, ped, v.door.h)
						end
					end
					do
						local ax, ay, az = nat(N.GET_ENTITY_COORDS, ped, true)
						Drilling.anchor = type(ax) == "number" and { x = ax, y = ay, z = az, h = v.door.h } or nil
					end
					if play_drill_anim(ped) then
						Drilling.spawn_drill_prop(ped)
					else
						nat(N.SCENARIO, ped, CFG.weld_scenario, -1, true, 0, v.door.h, false)
					end
					log_(string.format("drilling started at vault %d (anim=%s)", vi, tostring(ANIM_STATE.playing)))
				end
			end
		end
	elseif S.mode == "drilling" then
		local cur = VAULTS[S.vault]
		local lh = Drilling.anchor and Drilling.anchor.h or ANIM_STATE.heading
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
			Drilling.stop_drilling(ped, TEXT.drill_moved)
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
			Drilling.stop_drilling(ped, TEXT.drill_stopped_long, true)
		elseif CFG.drill_minigame then
			local mg_line = Drilling.mg_tick(dt or 0)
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
			Drilling.shake_drill(MG.jam <= 0)
			if S.progress >= 0.05 and not S.alarm_off[S.vault] and not SLOW.heist.rung[S.vault] and not SLOW.heist.timers[S.vault] then
				SLOW.heist.timers[S.vault] = 0.0 -- no security PC: as if the countdown ran out now (below, this tick): red zone, stars, alarm, police
				ACQ.tell(TEXT.vault_alarm, nil, true, TEXT.vault_alarm_long)
			end
			if S.progress >= 1.0 then Drilling.open_vault(ped, S.vault) end
		elseif (Input.key_name(CFG.key_drill) or Input.pad_down(CFG.pad_drill)) then
			S.progress = math.min(1.0, S.progress + (dt or 0) / CFG.drill_seconds)
			SLOW.hold_paused, SLOW.hold_t = false, 0.3
			Sound.listener()
			Sound.loop("drill_run")
			PROP.fresh = nil
			Drilling.shake_drill(true)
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
			if S.progress >= 0.05 and not S.alarm_off[S.vault] and not SLOW.heist.rung[S.vault] and not SLOW.heist.timers[S.vault] then
				SLOW.heist.timers[S.vault] = 0.0 -- no security PC: as if the countdown ran out now (below, this tick): red zone, stars, alarm, police
				ACQ.tell(TEXT.vault_alarm, nil, true, TEXT.vault_alarm_long)
			end
			if S.progress >= 1.0 then Drilling.open_vault(ped, S.vault) end
		else
			SLOW.hold_paused, SLOW.hold_t = true, 0.3
			Sound.stop()
			Drilling.shake_drill(false)
		end
	end

	local bv, bvi, bd = nearest_vault(x, y, z, CFG.leave_radius + 100)
	local hold_now = false
	do
		-- The bank's own alarm stays silent until the countdown reaches zero: inside the bank with the alarm cut, and everywhere else as long as a
		-- countdown runs. Up to build .39 this ended at the bank's door, and the game rang the alarm with time left.
		-- Exceptions: somebody saw her and is about to report it (ZED_Witness.luau), another bank whose alarm is armed, and the mod itself about to
		-- ring an alarm (T.fires).
		local want
		if SLOW.witness_tick(ped, dt or 0) or next(SLOW.heist.fires) ~= nil then
			want = false
		elseif bv and SLOW.in_bank(bv, x, y, z) then
			want = S.alarm_off[bvi] == true
		else
			want = next(SLOW.heist.timers) ~= nil
		end
		GUARD.t = GUARD.t + (dt or 0)
		if want and (not GUARD.on or GUARD.t >= 2.0) then
			if not GUARD.on then log_("bank alarm: the game's own alarm is held back (alarm cut, countdown running)") end
			GUARD.on, GUARD.t, GUARD.n = true, 0.0, GUARD.n + 1
			pcall(vise.storage.set, "alarm_guard", GUARD.n)
		elseif not want and GUARD.on then
			GUARD.on = false
			pcall(vise.storage.set, "alarm_guard", 0)
			log_("bank alarm: the game's own alarm can ring again")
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
				if not SLOW.first_told(i, x, y) then SLOW.cctv_notice() end -- else the notice about the officers comes with the alarm
				local Z = T.zones[i]
				if Z then
					log_(string.format("timer expiry: red-zone state active for bank %d at (%.1f, %.1f), radius %.1f m",
						i, Z.x, Z.y, Z.r))
					-- in the bank zone = in the building or in the circle around it
					local within_zone = not outside or math.sqrt((x - Z.x) ^ 2 + (y - Z.y) ^ 2) <= Z.r
					Z.caught = within_zone -- she was in the zone at zero and gets her stars now
					Z.triggered = within_zone -- only mark triggered if expiry already caught the player inside
					Z.armed = not within_zone
					if not within_zone then
						SLOW.getaway_start(i) -- out in time: the game's own stars for this alarm are held back
					end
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
				SLOW.response_retire(i)
			elseif CFG.zone_patrol_enabled then
				-- Inside-bank timer expiry uses a response record rather than a red-zone
				-- record. Run the same native helicopter deployment/update against it so
				-- the patrol Buzzard is not skipped merely because the player stayed inside.
				run_zone_dispatch("cruiser", zone_spawn_cruiser, R, ped, step)
				run_zone_dispatch("helicopter", zone_spawn_helicopter, R, ped, step)
			end
		end
		ZED_Bank_perf_report("response dispatch", perf_phase)
		if SLOW.getaway_tick(ped, x, y, step) then hold_now = true end -- before the zones: walking back in ends it and gives the stars
		perf_phase = ZED_Bank_perf_clock()
		for zi, Z in pairs(T.zones) do
			if Z.retreating then
				if type(zone_retreat_tick) == "function" and zone_retreat_tick(Z, ped, step) then
					log_("[ZED_BankHeist] all responding units cleared beyond despawn distance; final cleanup bank=" .. tostring(zi))
					SLOW.zone_clear(zi)
				end
			else
				Z.left -= step
				if Z.big_one then SLOW.zone_big_tick(Z, x, y, w, step) end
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
					-- every time she walks in while the zone is active: the stars of a bank alarm, and the alarm again. Not while she still has them.
					if not Z.triggered or w < CFG.wanted_on_alarm then
						Z.triggered = true
						if w < CFG.wanted_on_alarm then nat(N.SET_WANTED, ped, CFG.wanted_on_alarm) end
						log_(string.format("red zone: she walked in at bank %s, %d stars", tostring(Z.i), math.max(w, CFG.wanted_on_alarm)))
						if VAULTS[Z.i] then ring(Z.i, not SLOW.in_bank(VAULTS[Z.i], x, y, z), true) end -- 99 = the big bank, it has its own alarm
					end
					SLOW.zone_entered(Z.i)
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
Drilling.load_drill_fit()
vise.on_unload(function(reason)
	pcall(SLOW.assigned_clear)
	if BIG and BIG.ready then pcall(BIG.unload) end
	pcall(vise.storage.set, "alarm_guard", 0) -- the plugin lets the game's alarms ring again at once
	pcall(Sound.stop)
	pcall(Sound.timer_stop)
	Sound.alarm_stop()
	Sound.hack_stop()
	if vise.native.available() then pcall(SLOW.getaway_end, "script unloaded") end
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
		pcall(SLOW.kill, PROP.ent)
	end
	if vise.native.available() then
		local busy = HAND.ent ~= nil
		for _, h in ipairs({ COUNTER.ent, HAND.ent }) do
			pcall(SLOW.kill, h)
		end
		pcall(SLOW.kill_all) -- what is still left of ours: a script that is being stopped cannot wait, so a long clean-up above ends half way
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
