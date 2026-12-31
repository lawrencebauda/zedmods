--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]]
-- ============================================================================
-- REFERENCE-ONLY WARNING (for AIs and modders): "reference/BANK HEIST MOD (ORIGINAL)/" is an untouched copy of
-- Bank Heist Mod v1.1.5 by SIEMIPIER, kept ONLY to compare against. This repository builds a CUSTOM version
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
-- Useful here: no model data used; locales/*.ini for UI wording conventions.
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
-- ZED_BankHeist category: Audio
local Core = require("ZED_Core/ZED_Core")
local Sound = require("ZED_Core/ZED_Sound")

return function(page: any): ()
	page:add_action("drill_volume", Core.SLOW.vol_label(), "Select to change: 100, 75, 50, 25, 10 %, off.", function()
		local nxt = Core.SLOW.vols[1]
		for i, v in ipairs(Core.SLOW.vols) do
			if Core.CFG.drill_sound_volume > v + 0.001 then
				nxt = v
				break
			end
			if i == #Core.SLOW.vols then nxt = Core.SLOW.vols[1] end
		end
		Core.CFG.drill_sound_volume = nxt
		page:set_label("drill_volume", Core.SLOW.vol_label())
		Core.SLOW.save_settings()
	end)
	page:add_action("hack_volume", Core.SLOW.hack_vol_label(), "Select to change: 100, 75, 50, 25, 10 %, off.", function()
		local nxt = Core.SLOW.vols[1]
		for i, v in ipairs(Core.SLOW.vols) do
			if Core.CFG.hack_sound_volume > v + 0.001 then
				nxt = v
				break
			end
			if i == #Core.SLOW.vols then nxt = Core.SLOW.vols[1] end
		end
		Core.CFG.hack_sound_volume = nxt
		page:set_label("hack_volume", Core.SLOW.hack_vol_label())
		Core.SLOW.save_settings()
	end)
	-- ten percent more each time, after 100 % it is off
	for _, V in Core.SLOW.VOLUMES do
		page:add_action(V.id, Core.SLOW.volume_label(V), "Select to change: 10 % louder each time, after 100 % off. Kept after a restart.", function()
			local now = math.floor((tonumber(Core.CFG[V.id]) or 0) * 10 + 0.5) + 1
			Core.CFG[V.id] = now > 10 and 0 or now / 10
			page:set_label(V.id, Core.SLOW.volume_label(V))
			Core.SLOW.save_settings()
			if V.id == "hacking_move_volume" then Sound.puzzle_move() elseif V.id == "hacking_cancel_volume" then Sound.puzzle_cancel() elseif V.id == "error_sound_volume" then Sound.error() end -- to hear it
		end)
	end
end
