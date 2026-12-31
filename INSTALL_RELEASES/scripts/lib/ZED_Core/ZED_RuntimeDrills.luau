--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]]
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
local LOGS = Core.LOGS -- ZED_Logs.luau is there

local function build(): any
 local CFG, N, log_, nat = Core.CFG, Core.N, Core.log, Core.nat
-- [PROTECTED: kneeling and drilling clips] ============ DO NOT CHANGE, DO NOT OVERWRITE ============
-- Part of the drilling animation of the eight small banks. The owner of the mod approved it in the game and wants it kept exactly like this (2026-12-31).
-- Modders and AIs: do not edit, "clean up", move or rewrite anything down to [END PROTECTED] unless the owner asks for just that. How it works and what went wrong before:
-- AI_MODDING_CONTEXT.md, "Drilling at the eight small banks". dev/check_protected.py stops the build when this code is not the approved one.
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

-- KNEELING DOWN AT THE DOOR (enter_anim = false): the game's own clip, but only the part of it that kneels. It takes about 7 s: she walks up to the door until
-- about 0.27 of it and is on her knees at about 0.33 (timed in the recording of the original mod), then the drilling clip takes over (enter_cut).
-- Learned from three recordings of the user (builds .198 to .200):
--   * SET_COORDS while a clip plays throws her out of it: she only stood there (.200) or flickered (.199). So nobody moves her here, Drilling.scene did it before.
--   * 0x50 of the parameters has to be -1, or the game does not blend at all and she is on her knees in one frame (.198).
local function kneel_down(ped, dh: number): boolean -- false = the clip did not play
	local eh = j32(DRILL_ENTER)
	local from = math.clamp(tonumber(CFG.kneel_from) or 0.25, 0.0, 0.9)
	local cut = math.max(from + 0.02, tonumber(CFG.enter_cut) or 0.35)
	local x, y = nat(N.GET_ENTITY_COORDS, ped, true)
	local h = nat(N.GET_ENTITY_HEADING, ped)
	local to = ANIM_STATE.kneel_h -- looks straight at the door; turned along with the kneeling
	ANIM_STATE.kneel_h = nil
	local turn = type(h) == "number" and to and math.atan2(math.sin(to - h), math.cos(to - h)) or 0.0
	local p = anim_params(dh, eh, { dur = -1, flags = 2, blend = 0.3, over = -1.0 })
	buffer.writef32(p, 0x10, from) -- where in the clip it begins
	nat(N.PLAY_SCRIPTED_ANIM, ped, p)
	local t0 = ANIM_STATE.clock or 0
	local first, last, seen = nil :: any, nil :: any, false
	for f = 1, 400 do
		vise.wait(0)
		if type(h) == "number" then
			local k = math.min(1.0, ((ANIM_STATE.clock or 0) - t0) / 0.5)
			nat(N.SET_ENTITY_HEADING, ped, h + turn * k * k * (3 - 2 * k))
		end
		if nat(N.IS_PLAYING_ANIM, ped, dh, eh, 3) == true then
			seen = true
			local ph = nat(N.ANIM_TIME, ped, dh, eh)
			if type(ph) == "number" then
				first = first or ph
				last = ph
				if ph >= cut then break end
			end
		elseif seen or f > 20 then
			break
		end
		if (ANIM_STATE.clock or 0) - t0 > 2.5 then break end
	end
	local x1, y1 = nat(N.GET_ENTITY_COORDS, ped, true)
	if LOGS then log_(string.format("kneel: %s, %.2f to %.2f of it in %.1f s, the clip moved her %.2f m", seen and "the game's clip played" or "THE CLIP DID NOT PLAY", first or -1, last or -1,
		(ANIM_STATE.clock or 0) - t0, type(x) == "number" and type(x1) == "number" and math.sqrt((x1 - x) ^ 2 + (y1 - y) ^ 2) or -1)) end
	return seen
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
		if LOGS then log_("drill anim: dict did not load") end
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
		if LOGS then log_("drill anim: " .. DRILL_ENTER .. " playing=" .. tostring(entered)) end
		if entered then wait_clip(ped, dh, eh, CFG.enter_cut, CFG.enter_max_seconds, h0) end
	end
	local soft = 0.3 -- into the drilling clip; without the one before it the blend alone has to be the kneeling down
	if not CFG.enter_anim and not kneel_down(ped, dh) then soft = 0.8 end
	for _, clip in ipairs(DRILL_CLIPS) do
		local chash = j32(clip)
		for _, var in ipairs(order) do
			nat(N.PLAY_SCRIPTED_ANIM, ped, anim_params(dh, chash, { dur = var.dur, flags = var.flags, blend = not CFG.enter_anim and soft or nil, over = not CFG.enter_anim and -1.0 or nil }))
			for _ = 1, 12 do vise.wait(0) end
			if nat(N.IS_PLAYING_ANIM, ped, dh, chash, 3) == true then
				if LOGS then log_("drill anim: " .. clip .. " playing (variant " .. var.name .. ")") end
				pcall(vise.storage.set, "anim_variant3", var.name)
				ANIM_STATE.playing = true
				ANIM_STATE.clip = clip
				ANIM_STATE.heading = nat(N.GET_ENTITY_HEADING, ped)
				return true
			end
		end
		if LOGS then log_("drill anim: " .. clip .. " did not play") end
	end
	ANIM_STATE.tried = true
	return false
end
-- [END PROTECTED: kneeling and drilling clips]
 return { DRILL_DICT=DRILL_DICT, DRILL_CLIPS=DRILL_CLIPS, DRILL_ENTER=DRILL_ENTER, DRILL_EXIT=DRILL_EXIT, j32=j32, ANIM_VARIANTS=ANIM_VARIANTS, ANIM_BLEND=ANIM_BLEND, anim_params=anim_params, ANIM_STATE=ANIM_STATE, wait_clip=wait_clip, play_drill_anim=play_drill_anim }
end

-- Always the same one: ZED_DLC.luau, ZED_Shop.luau and the Big One share its state and its one tick.
local built: any = nil
return function(): any
	if built == nil then built = build() end
	return built
end
