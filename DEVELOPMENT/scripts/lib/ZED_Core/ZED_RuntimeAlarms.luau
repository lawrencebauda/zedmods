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
-- Useful here: alarm/PC props -> objects.txt; bank coordinates -> locations.txt.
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
-- ZED_BankHeist alarm transition and dispatch trigger.
local Core = require("ZED_Core/ZED_Core") -- the mother file: settings, natives, log, helpers
local LOGS = Core.LOGS -- ZED_Logs.luau is there
local Sound = require("ZED_Core/ZED_Sound")
local NPC = require("ZED_Core/ZED_NPC") -- customers, staff, guards, witnesses

return function(E)
 local VAULTS, S, SLOW, save_state = Core.VAULTS, Core.S, Core.SLOW, E.save_state
 local log_, snd_alarm = Core.log, Sound.alarm
function SLOW.trip_vault_alarm(vi: number, ped: any, x: number, y: number, z: number, quiet: boolean?, from_zone: boolean?): ()
	local T = SLOW.heist
	-- One authoritative transition per vault; duplicate callers cannot restart
	-- evacuation, sounds, dispatch, or persistence.
	if type(vi) ~= "number" or vi % 1 ~= 0 or not VAULTS[vi] then return end
	-- Walking into the active red zone is an intentional repeat alarm;
	-- suppress only duplicate non-zone transitions after the vault rang.
	if T.rung[vi] and not from_zone then return end
	-- Start evacuation on the first alarm only. Red-zone re-entry may
	-- intentionally retrigger the alarm, but must not reset civilian tracking,
	-- restart the discovery window, or rescan/reissue the initial evacuation.
	-- A new robbery clears NPC.evac separately when its state is initialized.
	NPC.evacuate(vi)
	if LOGS then log_("bank alarm: vault " .. vi) end
	if not quiet then -- quiet: no bank_zone.wav
		local rv = VAULTS[vi]
		if rv and rv.door then
			snd_alarm(rv.door.x, rv.door.y, rv.door.z)
		else
			snd_alarm(x, y, z)
		end
	end
	local other = from_zone and SLOW.fixed("no_interference") and next(T.timers) ~= nil and not T.timers[vi]
	if not T.rung[vi] or from_zone then SLOW.first_alarm(vi, x, y, from_zone == true) end -- also when she walks back into the zone later
	T.timers[vi], T.rung[vi] = nil, true
	if not other then
		T.focus = vi
		T.fires[vi] = 1.2 -- wait for the alarm blocker to switch off
	end
	S.alarm_off[vi] = nil
	if not T.zones[vi] and not T.responses[vi] then
		SLOW.response_make(vi)
	end
	save_state()
end
end
