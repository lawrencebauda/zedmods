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
-- Useful here: inventory item hashes and names -> items.txt, weapons.txt.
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
-- ZED_BankHeist category: Inventory
local Core = require("ZED_Core/ZED_Core")
local LOGS = Core.LOGS -- ZED_Logs.luau is there
local Notice = require("ZED_Core/ZED_Notice")
local Hud = require("ZED_Core/ZED_Hud")
local Shop = require("ZED_Core/ZED_Shop")

return function(page: any): ()
	page:add_action("give_kit", "Give me the vault kit now",
		"Skips Yasmani: the drill and " .. Core.CFG.kit_gift_charges .. " charges, right now.", function()
			if Shop.KIT.drill then
				Notice.show("kit_there", Shop.KIT.charges)
				return
			end
			Shop.YAS.at_counter = false
			Shop.yas_give()
			if LOGS then Core.log("settings: vault kit given from the menu") end
		end)
	page:add_action("return_kit", "Put the vault kit back on the counter",
		"To take it from Yasmani again: you lose the drill and " .. Core.CFG.kit_gift_charges .. " charges.", function()
			if Shop.YAS.take_back() then
				local words = tostring(Core.CFG.renzu_trunk_words or "")
				Shop.KIT.trunk_said = words ~= "" -- said here, not once more at his car
				Shop.save_kit()
				if words ~= "" then Hud.yasmani(words) end -- it lies in his trunk again, he says so
				if LOGS then Core.log("settings: vault kit put back on the counter") end
			else
				Notice.show("kit_missing")
			end
		end)
	page:add_action("finish_first", "Complete the first mission now",
		"Unlocks the big bank: Renzu writes to you and your first breaching charge is ready. Gives you the vault kit too if you do not have it.", function()
			local C = Core.SLOW.charge_shop -- ZED_BigBank.luau
			if not C then
				Notice.show("first_no_big")
				return
			end
			if not C.finish() then
				Notice.show("first_was_done")
				return
			end
			if not Shop.KIT.drill then
				Shop.YAS.at_counter = false
				Shop.yas_give()
			end
			Notice.show("first_done")
			if LOGS then Core.log("settings: first mission completed from the menu") end
		end)
	-- There is no way back from these, so they have to be selected twice: the first time only the text changes, for 6 seconds.
	local waits: { [string]: number }, labels: { [string]: string } = {}, {}
	local function twice(id: string, label: string, again: string, about: string, run: any): ()
		labels[id] = label
		page:add_action(id, label, about .. " Select it twice. There is no way back.", function()
			local Y = Shop.YAS
			if Core.S.mode ~= "idle" or Y.busy or Y.pick or Y.list ~= nil then
				Notice.show("delete_later")
				return
			end
			local sure = waits[id] ~= nil
			waits[id] = if sure then nil else 6.0
			page:set_label(id, sure and label or again)
			if sure then run() end
		end)
	end
	Core.each_frame(function(dt: number)
		for id, left in waits do
			waits[id] = if left > dt then left - dt else nil
			if left <= dt then page:set_label(id, labels[id]) end
		end
	end)
	twice("reset_missions", "Reset mission progress", "Select again to RESET the missions",
		"Starts over: the vault kit lies in Renzu's trunk again, he writes to you again, the first mission has to be done again and the big bank is open again. A breaching charge still waiting for you is gone.", function()
			local C, K = Core.SLOW.charge_shop, Shop.KIT
			if not C then
				Notice.show("first_no_big")
				return
			end
			if not C.reset() then
				Notice.show("reset_later")
				return
			end
			-- HIS MESSAGES COME AGAIN (reported by the owner, build .293: with the drill in her bag nothing popped up, the first message is only for somebody who has none)
			local had = K.drill
			local writes = Shop.start_over(5.0)
			Notice.show("missions_reset")
			if LOGS then Core.log("settings: mission progress reset from the menu, she had the drill: " .. tostring(had) .. ", he writes again: " .. tostring(writes)) end
		end)
	twice("delete_all", "Delete my whole inventory", "Select again to DELETE everything",
		"The drill, all drill charges, breaching charges and bank key cards. Your missions stay done.", function()
			local K, C = Shop.KIT, Core.SLOW.charge_shop
			local charges, more = K.charges, C and C.wipe() or 0
			K.drill, K.charges, K.trunk_said = false, 0, false
			Core.SLOW.history = {} -- or an older save would bring the charges back (ZED_BankState.luau)
			Shop.save_kit()
			Notice.show("inventory_deleted")
			if LOGS then Core.log(string.format("settings: inventory deleted from the menu: the drill, %d charges, %d breaching charges and cards", charges, more)) end
		end)
end
