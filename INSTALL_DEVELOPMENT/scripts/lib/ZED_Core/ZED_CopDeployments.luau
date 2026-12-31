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
-- Useful here: cruiser/officer/helicopter models -> vehicles.txt, peds.txt (SWAT & Tactical); weapon hashes -> weapons.txt; armour/engine parts -> vehicle_parts.txt, vehicle_model_parts.txt.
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
-- ZED_BankHeist configuration module: ZED_CopDeployments
-- [PROTECTED: fallback numbers of our police] ============ DO NOT CHANGE, DO NOT OVERWRITE ============
-- As of build .211, kept like this by wish of the owner (2026-12-31): see the top of ZED_DeathSquad.luau and AI_MODDING_CONTEXT.md, "Our police".
return {
	zone_patrol_enabled = true,    -- dispatch native cops toward the bank when the alarm trips
	responding_unit_esp = true, -- ESP TOGGLE (true/false, this file only): labels + map blips on police officers, cruisers and the helicopter. Set false to turn off.
	civilian_evacuation = true, -- evacuate civilians only after the bank alarm actually trips
	civilian_evacuation_scan_radius = 55.0, -- radius used to locate nearby ambient peds around each bank
	civilian_evacuation_scan_seconds = 8.0, -- keep discovering civilians briefly after alarm activation
	civilian_evacuation_scan_interval = 0.75, -- seconds between discovery passes
	civilian_evacuation_max_peds = 64, -- per-bank tracking cap
	civilian_redzone_reentry_block = true, -- repeatedly drive civilians back out while the bank red zone is active
	zone_patrol_refresh = 5.0,     -- seconds between police patrol/response dispatches in an active red zone
	zone_cruisers_max = 4,         -- max active cruiser responses per red zone
	zone_partner_chance = 0.5,     -- chance (0-1) that a cruiser carries a second officer (backup) in the passenger seat
	zone_cop_weapon = true,        -- officers carry the Fairview Kalinga .50 instead of the stock pistol
	zone_cop_weapon_hash = 0x29EB8AE0, -- weapon item hash (Klose K17 would be 0x5875B5DC)
	zone_recognize_range = 60.0, -- SMALL BANKS: metres within which an officer who sees you while you have stars recognizes you: then HE shows on the minimap, the others when they see you themselves; 0 = off
	zone_big_extra = 4, -- BIG BANK only: this many officers more than at the small banks, two in a car
	zone_big_ff50_chance = 0.45, -- BIG BANK only: chance (0-1) that an officer carries the FF-50, a heavy sniper rifle. Only those show on the minimap there
	zone_big_ff50_max = 3, -- BIG BANK only: at most this many officers with the FF-50 at the same time
	zone_big_ff50_weapon = 0xF6F083A9, -- Fairview FF-50
	zone_big_ff50_accuracy = 80, -- BIG BANK only: how well they aim, 1 to 100 (100 = never misses, the game's characters have 10 to 45, ours read 45); 0 = the game decides
	zone_big_ff50_range_feet = 350.0, -- BIG BANK only: feet from which an officer with the FF-50 shoots at most (350 ft = 107 m); 0 = the game decides
	zone_big_ff50_shot_seconds = 2.0, -- BIG BANK only: officers with the FF-50 have ONE round per reload; at least this many seconds between two shots; 0 = full magazines
	zone_big_again = 60.0, -- BIG BANK only: seconds until ANY officer who fell is replaced, each one for himself, as long as you have stars
	zone_flash = true, -- ALL BANKS: every officer of ours has one flash grenade in his pocket; using it is up to the game's own AI; false = none
	zone_flash_again = 20.0, -- seconds until he has a new one; 0 = only one
	zone_big_harder = true, -- BIG BANK only: after its alarm, the longer you stay inside the harder it gets: better aim, faster replacements, more officers who push harder; false = always the same
	zone_big_harder_seconds = 45, -- BIG BANK only: seconds inside for one level, there are 4
	zone_big_vault_patrol = 2, -- BIG BANK only: this many officers go down and patrol the underground around the vault while they do not see you; 0 = none
	zone_big_hunt = true, -- BIG BANK only: true = after its alarm our officers stay after you until your stars are gone, wherever you go, and new ones join near you; false = replacements only near the bank
	zone_big_hold = true, -- BIG BANK only: true = its red zone stays as long as you are wanted near the bank; false = it ends after red_zone_seconds like the others
	zone_cruiser_upgrade = true,   -- pursuit-grade cruisers: tougher body, bulletproof run-flat tyres, more power
	zone_cruiser_power_pct = 60.0, -- MODIFY_VEHICLE_TOP_SPEED percent: extra engine torque / shorter gearing (0-100)
	zone_driver_skill = true, -- ALL BANKS: our officers drive as well as the game lets anybody drive; false = like any driver
	zone_driver_boldness = 1.0, -- 0 = careful to 1 = takes every gap
	zone_driver_corners = 1.0, -- how fast they take corners in a chase: higher = faster, but they crash more often (0.5 to 1.5)
	zone_driver_grip = 1.0, -- how well their cars hold the road in a chase: 0 = like any car, 2 = as if on rails (0 to 3)
	zone_far_corners = 2.2, -- far behind you and out of your sight they take corners this much faster than normal and hold the road as if on rails (1 to 4); 0 = off
	zone_far_speed = 300.0, -- far behind you and out of your sight they follow the line you drove, every corner exactly, at up to this many km/h (at most 300); 0 = off
	zone_cruiser_catch_up = true, -- the further behind you, the faster they catch up, also where you can see them (then only on straights, with normal corners)
	zone_cruiser_pull = 1.0, -- how much of the extra pull their cars get: 0 = none, 2 = double (0 to 3)
	zone_back_to_car = true, -- you drive off: officers on foot run back to their car and follow you
	zone_ramming = true, -- a car chase: they stay in their cars, keep right behind you and ram you; false = they stop, get out and shoot
	zone_pit = true, -- cars close behind you go for a rear corner of your car and spin you (PIT), or shove you from behind
	zone_pit_force = 1.0, -- how hard: 0.5 = gentle, 2 = brutal (0 to 3)
	zone_spikes = true, -- in a chase one of their cruisers gets in front of you and drops a spike strip from its rear; you cannot see it before. false = never
	zone_spikes_first = 12.0, -- seconds of chase before the first one
	zone_spikes_again = 25.0, -- seconds until the next one
	zone_radio_calls = true, -- the game's own police radio while our officers are after you: what you look like, what you drive, where you are
	zone_radio_seconds = 16.0, -- seconds between two radio calls (at least 8)
	zone_despawn_distance = 450.0, -- helicopter cleanup distance from the player
	zone_leave_timeout = 120.0, -- units that still have not got away after this many seconds are taken away as soon as you do not look (40 m or more)
	zone_cruiser_despawn_distance = 175.0, -- despawn each withdrawing cruiser and its driver at this distance
	zone_helicopter_enabled = true, -- spawn one native police helicopter to patrol each active bank red zone
	zone_helicopter_relief = true, -- once the game's own police helicopter is there and after you, ours flies away; false = both stay
	zone_helicopter_model = "0x964E35F77D2E6F77", -- buzzard (MM3-64 model key; VISE Menu vehicle model name: buzzard)
	zone_helicopter_range_multiplier = 1.0, -- HELICOPTER FLIGHT RANGE: scales horizontal spawn distance and patrol-orbit radius (1.0 = default, 2.0 = 2x, 0.5 = half)
	zone_helicopter_spawn_radius = 90.0, -- base distance outside the red-zone centre; scaled by zone_helicopter_range_multiplier
	zone_helicopter_spawn_altitude = 30.0, -- initial airborne spawn height above the bank centre
	zone_helicopter_speed = 20.0, -- patrol cruise speed (m/s)
	zone_helicopter_orbit_radius = 48.0, -- exact horizontal radius around the bank centre (metres)
	zone_helicopter_altitude = 18.0, -- PATROL HEIGHT above the bank (metres); ESP uses the same
	zone_helicopter_low_patrol = true, -- really fly that low near the bank: without it the pilot AI stays above every roof around (59-92 m); false = the game's safe height
	zone_helicopter_match_native = false, -- true = measure the game's own police helicopters and patrol at their average height if that is lower
	zone_helicopter_max_height = 30, -- flight height the game may use for the patrol over the bank (at least patrol height + 10)
	zone_helicopter_path_esp = false, -- DEBUG ESP: projected helicopter route/altitude dots; KEEP DISABLED for performance
	zone_helicopter_path_segments = 36, -- number of dots around the projected orbit (8-72)
	zone_helicopter_sight_range = 450.0, -- maximum distance at which the pilot can visually identify the wanted player
	zone_helicopter_suspicion_seconds = 1.5, -- continuous clear sight required before the pilot reports the player to native police AI
	zone_helicopter_marker_fade_start = 250.0, -- begin shrinking the helicopter HUD marker beyond this distance (metres)
	zone_helicopter_marker_fade_end = 450.0, -- remove the helicopter HUD marker at or beyond this distance (metres)
	zone_cruiser_spawn_dist = 45.0, -- distance outside the red zone to spawn responding cruisers
	zone_cruiser_speed = 60.0, -- emergency response speed in m/s (216 km/h); aggressive bank response
	zone_cruiser_driving_style = 786740, -- aggressive emergency response: ignore traffic lights (256), do not stop for vehicles/peds (1/2 cleared), swerve around vehicles (4), steer around peds (16) and objects (32), use shortcuts (262144), change lanes around obstructions (524288)
	zone_cruiser_stop_range = 2.0, -- stop close to the assigned bank-side node instead of braking several metres early
	zone_parking_radius = 7.0, -- PARKING RADIUS: preferred road-node distance in metres from bank centre
	zone_parking_offset = 4.0, -- move final parking target toward the red-zone centre to pull the cruiser off the road edge
	zone_parking_separation = 15.0, -- minimum metres between cruiser parking nodes so units do not share an endpoint
	zone_arrival_radius = 10.0, -- dismount only when cruiser is within this many metres of its assigned parking node
	zone_foot_patrol_refresh = 24.0, -- seconds between foot patrol task refreshes
	zone_foot_patrol_move_rate = 1.15, -- jog pace for officers patrolling an active alarm scene
	zone_player_engage = true, -- engage wanted players inside this active red zone
}
-- [END PROTECTED: fallback numbers of our police]
