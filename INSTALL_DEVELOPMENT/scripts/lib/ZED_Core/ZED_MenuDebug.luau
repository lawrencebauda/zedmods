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
-- Useful here: model names/keys for debug spawns -> peds.txt, vehicles.txt, objects.txt, weapons.txt.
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
-- ZED_BankHeist category: Debug & Visuals
local Core = require("ZED_Core/ZED_Core")
local ESP = require("ZED_Core/ZED_ESP")
local Hud = require("ZED_Core/ZED_Hud")

return function(page: any): ()
	page:add_toggle("debug_overlay", "Show boundary debug overlay",
		"Draws bank boundary diagnostics. Off by default; bank boundary logic remains active.",
		ESP.borders == true, function(on)
			ESP.borders = on
			Core.SLOW.save_settings()
			Core.log("boundary overlay " .. (on and "on" or "off"))
		end)
	if Core.CFG.debug_esp == true then -- testing copy only
		page:add_action("yasmani_loud", "Show Yasmani's message (first bank, loud)",
			"Only the picture and the texts, nothing is given or saved. Close the menu to see it.", function() Hud.yasmani(Core.CFG.yasmani_loud) end)
		page:add_action("yasmani_banks", "Show Yasmani's message (three banks)",
			"Only the picture and the texts, nothing is given or saved. Close the menu to see it.", function() Hud.yasmani(Core.CFG.yasmani_banks) end)
		local function step(id: string, label: string, help: string, words: any): ()
			page:add_action(id, label, help, function()
				if not Core.SLOW.card_focus_next then return end
				local text = words()
				pcall(function() page:set_label(id, text) end)
			end)
		end
		step("card_ring", "Bank cards in Focus: next ring test", "Six ways to ask the game for the pulsing ring, one at a time. Stand near a card, wait 2 seconds, use Focus. Tell which number shows it.",
			function() return "Bank cards in Focus: ring test " .. Core.SLOW.card_ring_next() .. " of 6" end)
		step("card_focus", "Bank cards in Focus: next look", "Goes through the 35 looks the game has for Focus. Tell which number fits, or set card_focus_look.",
			function() return "Bank cards in Focus: look " .. Core.SLOW.card_focus_next() end)
		step("card_always", "Bank cards: look always on", "Shows the look without Focus as well, only to see what it does then.",
			function() return "Bank cards: look always " .. (Core.SLOW.card_focus_always() and "ON" or "off") end)
	end
end
