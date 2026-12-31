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
-- Useful here: drill/door props -> objects.txt; item hashes -> items.txt.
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
-- GTA VI MOD — AI / MODDER CONTEXT (AUTHORITATIVE)
-- This project is a GRAND THEFT AUTO VI single-player mod built for VISE.
-- Target GTA VI APIs, natives, hashes, task behavior, entity handles and VISE
-- SDK/runtime only. THIS IS NOT A GTA V MOD.
-- Never import GTA V/FiveM natives, namespaces, hashes, signatures, offsets,
-- scripting assumptions or documentation as implementation references.
-- Before changing code, inspect this repository's GTA VI VISE bindings and
-- existing wrappers, preserve ZED_BankHeist integrations, and verify that any
-- proposed native/signature is valid for the targeted GTA VI runtime.
-- Treat GTA V examples as incompatible unless independently verified for GTA VI.
-- ============================================================================
-- ============================================================================
-- GTA VI MOD — AI / MODDER CONTEXT (AUTHORITATIVE)
-- This project is a GRAND THEFT AUTO VI single-player mod built for VISE.
-- Target GTA VI APIs, natives, hashes, task behavior, entity handles and VISE
-- SDK/runtime only. THIS IS NOT A GTA V MOD.
-- Never import GTA V/FiveM natives, namespaces, hashes, signatures, offsets,
-- scripting assumptions or documentation as implementation references.
-- Before changing code, inspect this repository's GTA VI VISE bindings and
-- existing wrappers, preserve ZED_BankHeist integrations, and verify that any
-- proposed native/signature is valid for the targeted GTA VI runtime.
-- Treat GTA V examples as incompatible unless independently verified for GTA VI.
-- ============================================================================
-- ZED_BankHeist runtime drill-animation subsystem.
local Core = require("ZED_Core/ZED_Core") -- the mother file: settings, natives, log, helpers

local function build(): any
 local CFG, N, log_, nat = Core.CFG, Core.N, Core.log, Core.nat
local DRILL_DICT = "scripted@contact_interaction@ci_up_hcrbpr@ig1_safe_cracking"
local DRILL_CLIPS = { "drill_loop_lucia", "drill_use_idle_lucia", "drill_base_idle_lucia" }
local DRILL_ENTER = "drill_enter_lucia"
local DRILL_EXIT = "drill_exit_lucia"

local function j32(str: string): number
	local h = vise.joaat(str)
	if h < 0 then h = h + 4294967296 end
	return h
end

local ANIM_VARIANTS = {
	{ name = "loop", dur = -1, flags = 1 },
	{ name = "hold", dur = -1, flags = 2 },
}
local ANIM_BLEND = 0.25

local function anim_params(dict: number, clip: number, var): buffer
	local p = buffer.create(0x200)
	buffer.writeu32(p, 0x08, dict)
	buffer.writeu32(p, 0x0C, clip)
	buffer.writef32(p, 0x10, 0.0)
	buffer.writef32(p, 0x14, 1.0)
	buffer.writef32(p, 0x18, 1.0)
	local blend = var.blend or ANIM_BLEND
	buffer.writef32(p, 0x20, blend)
	buffer.writef32(p, 0x24, blend)
	buffer.writei32(p, 0x28, var.dur)
	buffer.writeu32(p, 0x38, var.flags)
	buffer.writef32(p, 0x50, var.over or blend)
	return p
end

local ANIM_STATE = { playing = false, tried = false, clip = "" }

vise.on_tick(function(dt: number)
	ANIM_STATE.clock = (ANIM_STATE.clock or 0) + (dt or 0)
end)

-- wait until a clip reaches stop_at (0-1) or max_s seconds pass, keeping Lucia on heading h
local function wait_clip(ped, dh: number, ch: number, stop_at: number, max_s: number, h: any): ()
	-- time comes from the game tick; the frame cap guarantees the wait ends even if the tick clock stops
	local t0, f = ANIM_STATE.clock or 0, 0
	while (ANIM_STATE.clock or 0) - t0 < max_s and f < 600 do
		vise.wait(0)
		f += 1
		if type(h) == "number" then nat(N.SET_ENTITY_HEADING, ped, h) end
		if nat(N.IS_PLAYING_ANIM, ped, dh, ch, 3) ~= true then
			if f > 20 then break end
		else
			local ph = nat(N.ANIM_TIME, ped, dh, ch)
			if type(ph) == "number" and ph >= stop_at then break end
		end
	end
end

-- KNEELING DOWN AT THE DOOR (enter_anim = false). From standing straight into the kneeling clip she was on her knees from one frame to the next, the game did not blend
-- the two (video of the user, build .198). There is no clip that only kneels down, but the one she stands up with is right there and looks good: shown backwards it is
-- the kneeling down, and it ends in just the pose the drilling clip begins with. The game takes no negative rate, so every frame shows it a little earlier, as the
-- reverse pick-up in ZED_Pickup.luau does (checked in game there). The last centimetres to the exact spot go along with it instead of a push beforehand.
local FALLS = { "0xA7E3A4AAB81B1688", "h->b" } -- PED::IS_PED_RAGDOLL
local function kneel_down(ped, dh: number): ()
	local to = ANIM_STATE.kneel_to
	ANIM_STATE.kneel_to = nil
	local eh = j32(DRILL_EXIT)
	local function show(phase: number, blend: number): ()
		local p = anim_params(dh, eh, { dur = -1, flags = 2, blend = blend, over = blend > 0 and -1.0 or 0.0 })
		buffer.writef32(p, 0x10, phase) -- where in the clip
		buffer.writef32(p, 0x14, 0.001) -- it stands still, the next frame shows the next picture
		nat(N.PLAY_SCRIPTED_ANIM, ped, p)
	end
	local x, y, z = nat(N.GET_ENTITY_COORDS, ped, true)
	local h = nat(N.GET_ENTITY_HEADING, ped)
	local moves = to and type(x) == "number" and type(h) == "number"
	local turn = moves and math.atan2(math.sin(to.h - h), math.cos(to.h - h)) or 0.0
	local from, ease = math.clamp(tonumber(CFG.kneel_from) or 0.9, 0.3, 0.98), 0.25
	local len = math.clamp(tonumber(CFG.kneel_seconds) or 1.6, 0.4, 5.0)
	show(from, ease) -- upright, the end of standing up
	local t0, frames = ANIM_STATE.clock or 0, 0
	while frames < 900 do
		vise.wait(0)
		frames += 1
		if nat(FALLS, ped) == true then break end
		local t = (ANIM_STATE.clock or 0) - t0
		local k = math.min(1.0, t / (ease + len))
		if moves then
			local s = k * k * (3 - 2 * k)
			nat(N.SET_COORDS, ped, x + (to.x - x) * s, y + (to.y - y) * s, z, false, false, false, 0.0)
			nat(N.SET_ENTITY_HEADING, ped, h + turn * s)
		end
		if t > ease then
			local q = math.min(1.0, (t - ease) / len)
			show(math.max(0.01, from * (1.0 - q * q * (3 - 2 * q))), 0.0)
		end
		if k >= 1.0 then break end
	end
	log_(string.format("kneel: down in %.1f s (%d pictures), %.2f m and %.0f degrees onto the exact spot on the way", (ANIM_STATE.clock or 0) - t0, frames,
		moves and math.sqrt((to.x - x) ^ 2 + (to.y - y) ^ 2) or 0.0, math.deg(turn)))
end

local function play_drill_anim(ped): boolean
	ANIM_STATE.playing = false
	if not CFG.drill_anim then return false end
	local dh = j32(DRILL_DICT)
	nat(N.REQ_ANIM_DICT, dh)
	local loaded = false
	for _ = 1, 120 do
		if nat(N.ANIM_DICT_LOADED, dh) == true then loaded = true break end
		vise.wait(0)
	end
	if not loaded then
		log_("drill anim: dict did not load")
		return false
	end
	local order = {}
	local ok, saved = pcall(vise.storage.get, "anim_variant3")
	if ok and type(saved) == "string" then
		for _, var in ipairs(ANIM_VARIANTS) do if var.name == saved then order[#order + 1] = var end end
	end
	if #order == 0 then order = ANIM_VARIANTS end
	if CFG.enter_anim then
		local eh = j32(DRILL_ENTER)
		local h0 = nat(N.GET_ENTITY_HEADING, ped)
		nat(N.PLAY_SCRIPTED_ANIM, ped, anim_params(dh, eh, { name = "enter", dur = -1, flags = 2 }))
		for _ = 1, 12 do vise.wait(0) end
		local entered = nat(N.IS_PLAYING_ANIM, ped, dh, eh, 3) == true
		log_("drill anim: " .. DRILL_ENTER .. " playing=" .. tostring(entered))
		if entered then wait_clip(ped, dh, eh, CFG.enter_cut, CFG.enter_max_seconds, h0) end
	end
	if not CFG.enter_anim then kneel_down(ped, dh) end
	for _, clip in ipairs(DRILL_CLIPS) do
		local chash = j32(clip)
		for _, var in ipairs(order) do
			nat(N.PLAY_SCRIPTED_ANIM, ped, anim_params(dh, chash, { dur = var.dur, flags = var.flags, over = not CFG.enter_anim and -1.0 or nil }))
			for _ = 1, 12 do vise.wait(0) end
			if nat(N.IS_PLAYING_ANIM, ped, dh, chash, 3) == true then
				log_("drill anim: " .. clip .. " playing (variant " .. var.name .. ")")
				pcall(vise.storage.set, "anim_variant3", var.name)
				ANIM_STATE.playing = true
				ANIM_STATE.clip = clip
				ANIM_STATE.heading = nat(N.GET_ENTITY_HEADING, ped)
				return true
			end
		end
		log_("drill anim: " .. clip .. " did not play")
	end
	ANIM_STATE.tried = true
	return false
end
 return { DRILL_DICT=DRILL_DICT, DRILL_CLIPS=DRILL_CLIPS, DRILL_ENTER=DRILL_ENTER, DRILL_EXIT=DRILL_EXIT, j32=j32, ANIM_VARIANTS=ANIM_VARIANTS, ANIM_BLEND=ANIM_BLEND, anim_params=anim_params, ANIM_STATE=ANIM_STATE, wait_clip=wait_clip, play_drill_anim=play_drill_anim }
end

-- Always the same one: ZED_DLC.luau, ZED_Shop.luau and the Big One share its state and its one tick.
local built: any = nil
return function(): any
	if built == nil then built = build() end
	return built
end
