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
-- Useful here: drill/door props -> objects.txt; item hashes (charges, drill) -> items.txt.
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
-- ZED_BankHeist configuration module: ZED_Drills
return {
	stand_side = 0.0,              -- shift Lucia and the drill sideways at the door, metres (+ = her right)
	enter_anim = false,             -- true = first the clip that walks her up to the door and down on her knees; false = she kneels down right at the door
	kneel_from = 0.25, -- (enter_anim = false) where in the kneel-down clip she begins; it ends at enter_cut. Lower = more of the step before it, higher = less
	enter_side = -0.55,            -- where the kneel-down starts, metres from the drill spot (- = her left); cancels its drift
	enter_cut = 0.35,              -- how much of the kneel-down clip plays before drilling (0-1)
	enter_max_seconds = 3.0,       -- never wait longer than this for the kneel-down
	cancel_exit_seconds = 4,     -- stand-up time on cancel before you get control back
	drill_seconds = 15.0,          -- time to hold F until the vault opens (only without the minigame)
	door_radius = 1.5,             -- how close to the vault's door spot Lucia must stand to start drilling
	cancel_radius = 2.0,           -- walking further than this from the door stops the drill
	drill_anim = true,             -- play the heist drilling animation on Lucia; falls back to the weld pose
	drill_minigame = false,         -- the drill minigame; false = just hold the drill key (key_drill)
	mg_seconds = 40.0 / 3,             -- drilling time with both needles in their zones the whole time
	mg_zone = 0.34,                -- size of the pink zones (part of the gauge)
	mg_drift = 0.05,               -- how fast the zones wander
	mg_rise = 0.40,                -- needle speed up while its button is held
	mg_fall = 0.28,                -- needle speed down while it is not
	mg_heat_up = 0.15,             -- heat per second for each needle outside its zone
	mg_heat_down = 0.20,           -- cooling per second while both needles are inside
	mg_mouse = false,              -- also use the mouse buttons (off: the left button would fire a weapon in hand)
	key_ring_left = "Q",           -- presses the left drill ring
	key_ring_right = "E",          -- presses the right drill ring
	key_drill = "F",               -- starts the drill at the door (the game's prompt works as well)
	pad_ring_left = "LT",
	pad_ring_right = "RT",
	mg_pad_follow = 3.0,           -- how fast a needle follows its controller trigger
	drill_shake = 0.004,           -- how much the drill vibrates while it runs, in metres (0 = off)
}
