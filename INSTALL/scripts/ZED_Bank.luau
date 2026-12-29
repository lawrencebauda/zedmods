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

log_("BUILD 2026-12-30.32: HUD and evacuation in their own files (nothing else changed)") -- raise with every release, tells which files run

local VAULTS = Core.VAULTS

local BUILTIN = {
	{
	  door = { x = -947.54, y = -1089.72, z = 2.58, h = 1.3422 },
	  server = { x = -940.83, y = -1080.94, z = 2.58, h = 6.0457, hit = { x = -940.64, y = -1080.16, z = 3.08 } },
	  pc = { x = -941.61, y = -1082.14, z = 2.58, h = 1.1855 },
	  area = { { x = -938.91, y = -1102.26, z = 2.79 }, { x = -946.25, y = -1099.54, z = 2.65 },
		{ x = -947.12, y = -1088.45, z = 2.16 }, { x = -942.06, y = -1079.73, z = 2.31 },
		{ x = -935.39, y = -1072.39, z = 2.38 }, { x = -928.80, y = -1075.13, z = 2.11 },
		{ x = -929.72, y = -1076.96, z = 2.22 }, { x = -936.43, y = -1091.50, z = 2.65 },
		{ x = -935.41, y = -1092.65, z = 2.10 }, { x = -939.08, y = -1102.37, z = 2.68 } },
	},
	{
	  door = { x = 1704.29, y = 61.10, z = 3.30, h = 0.0486 },
	  server = { x = 1722.99, y = 61.21, z = 3.30, h = 4.7143, hit = { x = 1723.77, y = 61.21, z = 3.80 } },
	  pc = { x = 1722.01, y = 61.50, z = 3.30, h = 0.1092 },
	  area = { { x = 1681.35, y = 60.97, z = 3.27 }, { x = 1680.49, y = 66.35, z = 3.58 },
		{ x = 1684.16, y = 66.18, z = 3.40 }, { x = 1685.14, y = 63.32, z = 3.56 },
		{ x = 1685.43, y = 62.13, z = 3.56 }, { x = 1690.97, y = 62.32, z = 3.38 },
		{ x = 1690.42, y = 65.87, z = 3.24 }, { x = 1712.51, y = 66.37, z = 2.87 },
		{ x = 1713.05, y = 62.53, z = 2.95 }, { x = 1716.85, y = 62.67, z = 3.24 },
		{ x = 1718.65, y = 62.32, z = 3.32 }, { x = 1723.15, y = 62.32, z = 3.44 },
		{ x = 1723.41, y = 59.52, z = 3.44 }, { x = 1728.75, y = 59.49, z = 3.27 },
		{ x = 1729.08, y = 57.04, z = 3.23 }, { x = 1718.39, y = 56.76, z = 2.56 },
		{ x = 1717.08, y = 57.56, z = 2.66 }, { x = 1714.61, y = 57.63, z = 3.15 },
		{ x = 1713.39, y = 57.60, z = 3.11 }, { x = 1712.90, y = 55.12, z = 2.93 },
		{ x = 1707.28, y = 54.76, z = 3.02 }, { x = 1701.86, y = 54.45, z = 2.84 },
		{ x = 1695.32, y = 53.14, z = 2.74 }, { x = 1695.44, y = 49.01, z = 3.38 },
		{ x = 1682.15, y = 49.61, z = 3.09 }, { x = 1682.81, y = 55.43, z = 3.03 },
		{ x = 1682.11, y = 60.26, z = 2.78 }, { x = 1681.59, y = 60.96, z = 2.73 },
		{ x = 1680.88, y = 60.37, z = 2.80 } },
	},
	{
	  door = { x = 1626.97, y = 39.61, z = 3.10, h = 0.1175 },
	  server = { x = 1618.12, y = 48.17, z = 3.13, h = 0.0328, hit = { x = 1618.09, y = 49.02, z = 3.63 } },
	  pc = { x = 1619.15, y = 27.12, z = 3.10, h = 3.3733 },
	  area = { { x = 1650.11, y = 30.65, z = 3.01 }, { x = 1650.21, y = 29.88, z = 3.01 },
		{ x = 1653.68, y = 30.40, z = 3.06 }, { x = 1653.79, y = 25.60, z = 3.20 },
		{ x = 1622.15, y = 23.04, z = 2.60 }, { x = 1621.85, y = 25.98, z = 2.61 },
		{ x = 1610.29, y = 21.87, z = 3.30 }, { x = 1607.65, y = 51.33, z = 2.50 },
		{ x = 1643.68, y = 51.99, z = 1.91 }, { x = 1643.44, y = 40.31, z = 1.18 },
		{ x = 1641.43, y = 42.60, z = 3.11 }, { x = 1643.83, y = 39.85, z = 2.77 },
		{ x = 1645.78, y = 39.49, z = 2.55 }, { x = 1648.72, y = 35.36, z = 2.81 },
		{ x = 1648.93, y = 34.64, z = 2.81 }, { x = 1652.88, y = 35.38, z = 3.31 },
		{ x = 1653.10, y = 33.81, z = 3.40 }, { x = 1649.94, y = 33.53, z = 2.88 },
		{ x = 1650.60, y = 30.70, z = 2.63 } },
	},
	{
	  door = { x = 1398.60, y = 371.78, z = 3.66, h = 1.5694 },
	  server = { x = 1400.57, y = 367.75, z = 3.66, h = 4.5129, hit = { x = 1401.37, y = 367.59, z = 4.16 } },
	  pc = { x = 1396.23, y = 367.72, z = 3.66, h = 0.0600 },
	  fit = { side = 0, up = -0.07, gap = -0.01, yaw = 95, pitch = 0, roll = 270 },
	  area = { { x = 1392.69, y = 352.99, z = 3.88 }, { x = 1403.63, y = 354.20, z = 3.09 },
		{ x = 1407.17, y = 356.92, z = 3.21 }, { x = 1408.93, y = 360.04, z = 3.48 },
		{ x = 1408.60, y = 372.31, z = 3.20 }, { x = 1402.92, y = 371.81, z = 3.36 },
		{ x = 1401.95, y = 373.59, z = 3.21 }, { x = 1392.56, y = 373.39, z = 3.17 },
		{ x = 1393.05, y = 369.70, z = 2.79 }, { x = 1397.49, y = 369.78, z = 3.00 },
		{ x = 1399.29, y = 369.41, z = 3.47 }, { x = 1395.67, y = 368.74, z = 3.56 },
		{ x = 1395.83, y = 363.26, z = 3.61 }, { x = 1395.97, y = 358.17, z = 3.20 },
		{ x = 1395.49, y = 357.16, z = 3.18 }, { x = 1394.85, y = 357.52, z = 3.19 },
		{ x = 1394.79, y = 358.73, z = 3.24 }, { x = 1391.31, y = 358.75, z = 3.63 },
		{ x = 1391.92, y = 352.85, z = 3.65 } },
	},
	{
	  door = { x = 1786.91, y = 1166.22, z = 4.03, h = 0.0847 },
	  server = { x = 1785.20, y = 1160.98, z = 4.05, h = 1.0845, hit = { x = 1784.57, y = 1161.32, z = 4.55 } },
	  pc = { x = 1785.40, y = 1159.04, z = 4.03, h = 1.4474 },
	  area = { { x = 1770.55, y = 1144.03, z = 4.15 }, { x = 1766.49, y = 1148.93, z = 3.77 },
		{ x = 1765.74, y = 1149.58, z = 3.64 }, { x = 1769.13, y = 1152.17, z = 3.65 },
		{ x = 1769.15, y = 1155.44, z = 3.41 }, { x = 1765.26, y = 1156.40, z = 3.47 },
		{ x = 1764.93, y = 1158.98, z = 3.54 }, { x = 1769.39, y = 1158.97, z = 3.66 },
		{ x = 1769.34, y = 1161.59, z = 3.35 }, { x = 1769.29, y = 1165.47, z = 3.54 },
		{ x = 1767.41, y = 1166.94, z = 3.34 }, { x = 1767.33, y = 1168.89, z = 3.52 },
		{ x = 1769.99, y = 1169.10, z = 3.78 }, { x = 1770.22, y = 1174.14, z = 4.08 },
		{ x = 1775.43, y = 1174.65, z = 3.84 }, { x = 1775.43, y = 1170.12, z = 3.92 },
		{ x = 1785.51, y = 1171.19, z = 3.83 }, { x = 1788.02, y = 1171.27, z = 3.94 },
		{ x = 1788.81, y = 1166.48, z = 4.10 }, { x = 1788.81, y = 1147.35, z = 3.79 },
		{ x = 1782.36, y = 1147.10, z = 3.50 }, { x = 1782.30, y = 1142.49, z = 3.82 },
		{ x = 1778.44, y = 1142.70, z = 3.59 }, { x = 1779.00, y = 1146.66, z = 3.47 },
		{ x = 1773.17, y = 1147.15, z = 3.67 }, { x = 1770.68, y = 1144.19, z = 3.72 } },
	},
	{
	  door = { x = -606.76, y = -292.14, z = 3.39, h = 3.1026 },
	  server = { x = -614.00, y = -297.05, z = 3.39, h = 1.7390, hit = { x = -614.79, y = -297.18, z = 3.89 } },
	  pc = { x = -610.19, y = -297.43, z = 3.39, h = 3.1694 },
	  area = { { x = -600.86, y = -308.93, z = 3.28 }, { x = -595.75, y = -311.55, z = 3.15 },
		{ x = -594.30, y = -308.45, z = 3.30 }, { x = -589.22, y = -311.28, z = 3.41 },
		{ x = -588.76, y = -309.17, z = 3.28 }, { x = -586.69, y = -307.07, z = 3.11 },
		{ x = -583.70, y = -306.30, z = 2.97 }, { x = -583.73, y = -304.27, z = 2.89 },
		{ x = -586.72, y = -302.00, z = 3.14 }, { x = -584.19, y = -300.26, z = 2.90 },
		{ x = -583.72, y = -298.10, z = 2.85 }, { x = -586.41, y = -295.64, z = 3.19 },
		{ x = -586.44, y = -293.77, z = 3.00 }, { x = -583.16, y = -293.82, z = 3.17 },
		{ x = -583.99, y = -291.42, z = 3.22 }, { x = -586.37, y = -288.48, z = 3.14 },
		{ x = -586.89, y = -286.97, z = 3.16 }, { x = -591.43, y = -287.29, z = 3.34 },
		{ x = -602.85, y = -287.21, z = 3.55 }, { x = -608.56, y = -287.81, z = 3.19 },
		{ x = -610.70, y = -285.89, z = 3.34 }, { x = -619.43, y = -286.25, z = 3.37 },
		{ x = -619.65, y = -293.51, z = 3.65 }, { x = -614.92, y = -293.04, z = 3.54 },
		{ x = -614.39, y = -298.51, z = 3.50 }, { x = -620.32, y = -299.35, z = 3.34 },
		{ x = -620.26, y = -300.70, z = 3.10 }, { x = -602.24, y = -302.45, z = 3.17 },
		{ x = -599.40, y = -301.97, z = 3.04 }, { x = -597.30, y = -303.54, z = 2.78 },
		{ x = -601.27, y = -304.15, z = 3.17 }, { x = -601.33, y = -309.15, z = 3.30 } },
	},
	{
	  door = { x = -725.24, y = -157.03, z = 2.94, h = 1.6495 },
	  server = { x = -723.98, y = -143.84, z = 2.94, h = 1.3767, hit = { x = -724.76, y = -143.69, z = 3.44 } },
	  pc = { x = -723.04, y = -144.13, z = 2.94, h = 3.4245 },
	  area = { { x = -720.89, y = -173.81, z = 3.25 }, { x = -724.89, y = -173.20, z = 2.77 },
		{ x = -725.96, y = -173.34, z = 2.74 }, { x = -725.30, y = -177.82, z = 2.80 },
		{ x = -730.40, y = -178.27, z = 3.14 }, { x = -729.02, y = -164.82, z = 2.62 },
		{ x = -730.24, y = -163.16, z = 2.80 }, { x = -730.33, y = -141.95, z = 1.57 },
		{ x = -726.71, y = -140.40, z = 2.80 }, { x = -726.67, y = -136.13, z = 3.11 },
		{ x = -722.08, y = -136.12, z = 2.90 }, { x = -722.44, y = -144.58, z = 2.58 },
		{ x = -721.33, y = -145.71, z = 2.34 }, { x = -720.37, y = -148.08, z = 2.56 },
		{ x = -719.29, y = -154.07, z = 2.56 }, { x = -721.00, y = -154.42, z = 2.57 },
		{ x = -720.93, y = -158.33, z = 2.87 }, { x = -720.75, y = -173.71, z = 2.93 } },
	},
	{
	  door = { x = -1740.97, y = -497.27, z = 4.65, h = 1.4768 },
	  server = { x = -1737.90, y = -492.57, z = 4.65, h = 1.6285, hit = { x = -1739.05, y = -492.64, z = 5.15 } },
	  pc = { x = -1737.83, y = -492.58, z = 4.65, h = 1.2775 },
	  area = { { x = -1718.36, y = -490.52, z = 4.83 }, { x = -1719.96, y = -497.82, z = 4.41 },
		{ x = -1716.38, y = -499.78, z = 4.50 }, { x = -1717.10, y = -505.56, z = 4.69 },
		{ x = -1720.46, y = -506.83, z = 4.39 }, { x = -1723.26, y = -513.78, z = 4.77 },
		{ x = -1736.83, y = -510.05, z = 4.15 }, { x = -1742.64, y = -508.98, z = 4.45 },
		{ x = -1738.24, y = -504.77, z = 4.57 }, { x = -1737.15, y = -502.38, z = 4.39 },
		{ x = -1741.68, y = -499.92, z = 4.34 }, { x = -1739.95, y = -493.71, z = 4.73 },
		{ x = -1738.38, y = -493.30, z = 4.24 }, { x = -1738.11, y = -490.29, z = 4.56 },
		{ x = -1729.65, y = -488.34, z = 4.74 }, { x = -1718.11, y = -490.40, z = 4.54 } },
	},
}

local function load_vaults(): ()
	local ok, saved = pcall(vise.storage.get, "vaults")
	saved = (ok and type(saved) == "table") and saved or {}
	-- Keep the original table identity: runtime modules close over VAULTS.
	-- Reassigning VAULTS here leaves those modules holding an empty stale table.
	table.clear(VAULTS)
	for _, b in ipairs(BUILTIN) do VAULTS[#VAULTS + 1] = b end
end

local function save_vaults(): ()
	pcall(vise.storage.set, "vaults", VAULTS)
end

local function nearest_vault(x: number, y: number, z: number, maxd: number)
	local best, bi, bd = nil, nil, maxd
	for i = 1, #VAULTS do
		local d = VAULTS[i].door
		local dd = dist(x, y, z, d.x, d.y, d.z)
		if dd < bd then best, bi, bd = VAULTS[i], i, dd end
	end
	return best, bi, bd
end

local save_state: () -> ()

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

local KIT = { drill = false, charges = 0, texted = false }
local KIT_T = 0.0
local SHOP = nil
local WALLET = 0x96F2DE61

local function save_kit(): ()
	pcall(vise.storage.set, "kit", KIT)
	local pv = (SLOW and SLOW.paid_vaults) or {}
	pcall(vise.storage.set, "paid_vaults", pv)
	if SHOP then pcall(vise.storage.set, "shop", SHOP) end
end

local function load_kit(): ()
	local ok, k = pcall(vise.storage.get, "kit")
	if ok and type(k) == "table" then
		KIT.drill = k.drill == true
		KIT.charges = tonumber(k.charges) or 0
		KIT.texted = k.texted == true
	end
	local okp, pv = pcall(vise.storage.get, "paid_vaults")
	if SLOW then
		if okp and type(pv) == "table" then
			SLOW.paid_vaults = pv
		else
			SLOW.paid_vaults = {}
		end
	end
	local ok2, sh = pcall(vise.storage.get, "shop")
	if ok2 and type(sh) == "table" and type(sh.x) == "number" then SHOP = sh end
	if SHOP == nil or SHOP.sign then SHOP = { x = -1220.53, y = 84.14, z = 1.06 } end
end

local UI_KEEP = 0.0
local YAS = { take = nil :: any, buy = nil :: any, talk = nil :: any, greeted = false, list = nil :: any, pick = false, at_counter = false,
	packs = nil :: any }

local function money(n: number): string
	local s = tostring(math.floor(n))
	local out = s:reverse():gsub("(%d%d%d)", "%1,"):reverse()
	if out:sub(1, 1) == "," then out = out:sub(2) end
	return "$" .. out
end

local function yas_say(line: string): ()
	local sub = (vise :: any).subtitle
	if type(sub) == "table" and type(sub.show) == "function" then
		local ms = math.clamp(#line * 70, 3000, 9000)
		local ok, handle = pcall(sub.show, "Yasmani: " .. line, ms)
		if ok and type(handle) == "number" and handle ~= 0 then return end
		log_("native subtitle refused: " .. tostring(handle))
	else
		log_("Yasmani (no native subtitles in this VISE): " .. line)
	end
end

local function yas_give(): ()
	if KIT.drill then return end
	KIT.drill = true
	KIT.charges = KIT.charges + CFG.kit_gift_charges
	KIT.texted = true
	save_kit()
	if YAS.at_counter then
		YAS.pick = true
		return
	end
	yas_say(TEXT.yas_kit)
	pcall(function()
		local ped = nat(N.PLAYER_PED_ID)
		local px, py, pz = nat(N.GET_ENTITY_COORDS, ped, true)
		if type(px) == "number" and type(vise.audio) == "table" and type(vise.audio.play_at) == "function" then
			vise.audio.play_at("ZED_Bank_sounds/drill_start.wav", px, py, pz, { near = 2, far = 20, volume = 0.8 })
		end
	end)
	if UI then
		ACQ.title, ACQ.sub = "VAULT KIT ACQUIRED", string.format("DRILL + %d CHARGES", CFG.kit_gift_charges)
		ACQ.t = ACQ.len
	else
		toast(string.format(TEXT.got_kit, CFG.kit_gift_charges))
	end
end

-- takes the price from the wallet first and BuckMe covers the rest.
-- BuckMe goes through the game's own transaction (VISE::_BANK_DEBIT, needs VISE 0.9.7 or newer).
-- returns "ok", "poor", "unread" or "failed"
local function verified_bank_refund(amount: number, before_balance: number?): boolean
	if amount <= 0 then return true end
	local ok_b, bal_before = pcall(vise.native.call, "VISE::_GET_BANK_BALANCE", "u32->i64", 0)
	local start_bal = before_balance or ((ok_b and tonumber(bal_before)) or -1)
	for attempt = 1, 2 do
		pcall(vise.native.call, "VISE::_BANK_CREDIT", "i64->i64", amount)
		local ok_a, bal_after = pcall(vise.native.call, "VISE::_GET_BANK_BALANCE", "u32->i64", 0)
		local after_bal = ok_a and tonumber(bal_after) or -1
		if start_bal >= 0 and after_bal >= start_bal + amount then
			return true
		end
		log_(string.format("refund verification failed (attempt %d): expected +%d, got %d -> %d",
			attempt, amount, start_bal, after_bal))
	end
	return false
end

function YAS.pay(price: number): string
	local cash = nat(N.ADD_CASH, WALLET, 0)
	if type(cash) ~= "number" or cash < 0 then return "unread" end
	local from_cash = math.min(cash, price)
	local from_bank = price - from_cash
	if from_bank > 0 then
		local okb, bank = pcall(vise.native.call, "VISE::_GET_BANK_BALANCE", "u32->i64", 0)
		bank = okb and tonumber(bank) or -1
		if bank < 0 then
			log_("BuckMe balance could not be read")
			return if CFG.fix.enabled and CFG.fix.bank_message then "bank_unread" else "poor"
		end
		if bank < from_bank then return "poor" end
		local okd, paid = pcall(vise.native.call, "VISE::_BANK_DEBIT", "i64->i64", from_bank)
		if not okd or tonumber(paid) ~= from_bank then
			log_("BuckMe debit failed: " .. tostring(paid))
			-- the balance shows what was really taken, even when the call itself errored
			local got = okd and tonumber(paid) or 0
			local oka, after = pcall(vise.native.call, "VISE::_GET_BANK_BALANCE", "u32->i64", 0)
			if oka and tonumber(after) then got = bank - tonumber(after) end
			if got > 0 and CFG.fix.enabled and CFG.fix.refund then
				verified_bank_refund(got, oka and tonumber(after) or nil)
			end
			return "failed"
		end
	end
	if from_cash > 0 then
		local after = nat(N.ADD_CASH, WALLET, -from_cash)
		if type(after) ~= "number" or after < 0 then
			-- put the BuckMe part back
			if from_bank > 0 then verified_bank_refund(from_bank, nil) end
			return "failed"
		end
	end
	return "ok"
end

local function yas_buy(i: number): ()
	local pack = CFG.charge_packs[i]
	if not pack then return end
	local n, price = pack[1], pack[2]
	local result = YAS.pay(price)
	if result == "bank_unread" then
		ACQ.tell(TEXT.purchase_failed, TEXT.bank_unread, true, TEXT.bank_unread)
	elseif result == "unread" then
		ACQ.tell(TEXT.purchase_failed, TEXT.no_cash_read, true, TEXT.no_cash_read_long)
	elseif result == "poor" then
		yas_say(TEXT.yas_broke_a .. money(price) .. TEXT.yas_broke_b)
		ACQ.tell(TEXT.not_enough, money(price) .. TEXT.needed, true, TEXT.not_enough_long .. money(price) .. TEXT.needed_long)
	elseif result == "ok" then
		KIT.charges = KIT.charges + n
		save_kit()
		yas_say(TEXT.yas_thanks)
		ACQ.tell(string.format(TEXT.bought_title, n), string.format(TEXT.bought_sub, KIT.charges), false,
			string.format(TEXT.bought_long, n, KIT.charges))
	else
		ACQ.tell(TEXT.purchase_failed, nil, true, TEXT.purchase_no)
	end
end

local function yas_shop_close(): ()
	if YAS.packs then
		for _, h in ipairs(YAS.packs) do pcall(function() h:hide() end) end
	end
	YAS.list = nil
end

-- each pack has its own key / button, so the price always matches the pick
local function yas_open_list(): ()
	if not UI or YAS.list then return end
	local ok, err = pcall(function()
		if not YAS.packs then
			local keys, pads = { "1", "2", "3" }, { "A", "X", "Y" }
			local n = math.min(3, #CFG.charge_packs)
			YAS.packs = {}
			for i = 1, n do
				local act = "ZED_Bank_pack" .. i
				UI.input.bind(act, { keys[i] }, { pads[i] }, keys[i], pads[i])
				if i == 1 then UI.input.bind("ZED_Bank_leave", { "BACKSPACE", "RMB" }, { "B" }, "BKSP", "B") end
				local pk = CFG.charge_packs[i]
				YAS.packs[i] = UI.hold(act, string.format("%d Drill Charges   %s", pk[1], money(pk[2])), {
					time = 0.5, block = true, cap_top = -2000,
					on_done = function()
						yas_shop_close()
						yas_buy(i)
					end,
				})
			end
			YAS.packs[n + 1] = UI.hold("ZED_Bank_leave", "Leave", { time = 0.3, block = true, cap_top = -2000, on_done = yas_shop_close })
		end
		for _, h in ipairs(YAS.packs) do
			h:show()
			h.progress, h.armed = 0, false
		end
	end)
	if not ok then
		log_("charges rows did not open: " .. tostring(err))
		ACQ.tell("Yasmani's list did not open", nil, true, "Yasmani's charges did not open (" .. tostring(err) .. ").")
		return
	end
	YAS.list = "packs"
	yas_say(string.format(TEXT.yas_menu_say, KIT.charges, KIT.charges == 1 and "" or "s"))
end

local function yas_tick(near: boolean, at_spot: boolean, buy_hold: boolean): ()
	if not UI then return end
	pcall(function()
		local up = (UI.look.hints.cap_top or 991) - 220
		YAS.take = YAS.take or UI.hold("extra", TEXT.btn_take_kit, { time = 1.0, on_done = yas_give, cap_top = up })
		YAS.buy = YAS.buy or UI.hold("extra", TEXT.btn_buy, { time = 0.6, on_done = yas_open_list, cap_top = up })
		local want_take = near and at_spot and KIT.texted and not KIT.drill
		local want_buy = near and buy_hold and KIT.drill and YAS.list == nil and not YAS.pick and ACQ.t <= 0
		if want_take then YAS.take:show() else YAS.take:hide() end
		if want_buy then YAS.buy:show() else YAS.buy:hide() end
		if near and not YAS.greeted and KIT.texted then
			YAS.greeted = true
			yas_say(KIT.drill and TEXT.yas_again or TEXT.yas_first)
		elseif not near then
			YAS.greeted = false
		end
		if not near and YAS.list == "packs" then yas_shop_close() end
	end)
end

local PHONE_CANDIDATES = { 0x7F8BA80D, 0x86F5101F, 0x03731E31, 0x810F3C3C }

local function phone_words(hash: number): boolean
	local ok, shown = pcall(vise.native.call, "VISE::_SET_TEXT_LABEL", "u32,str->b", hash, CFG.yasmani_words)
	return ok and shown == true
end

local function phone_text(): boolean
	if not CFG.phone_text then return false end
	local okp, had = pcall(vise.storage.get, "phone_msg")
	if okp and type(had) == "number" then
		log_(string.format("phone text 0x%08X is already in the phone - not adding another", had))
		return true
	end
	for _, hash in ipairs(PHONE_CANDIDATES) do
		local labelled = phone_words(hash)
		if not labelled then
			log_(string.format("phone text 0x%08X: our words cannot be put on it here - card notice only", hash))
			return false
		end
		local ok, added = pcall(vise.native.call, "VISE::_ADD_TEXT_MESSAGE", "u32->b", hash)
		log_(string.format("phone text 0x%08X: words %s, added %s", hash, tostring(labelled), tostring(added)))
		if not ok then
			log_("phone text: this VISE cannot add text messages - card notice only")
			if labelled then pcall(vise.native.call, "VISE::_CLEAR_TEXT_LABEL", "u32->b", hash) end
			return false
		end
		if added == true then
			pcall(vise.storage.set, "phone_msg", hash)
			return true
		end
		if labelled then pcall(vise.native.call, "VISE::_CLEAR_TEXT_LABEL", "u32->b", hash) end
	end
	return false
end

local PHONE_LABEL_DONE = false
local function phone_relabel(): ()
	if PHONE_LABEL_DONE then return end
	PHONE_LABEL_DONE = true
	if not CFG.phone_text then return end
	local ok, h = pcall(vise.storage.get, "phone_msg")
	if ok and type(h) == "number" then
		log_(string.format("phone text 0x%08X: our words again: %s", h, tostring(phone_words(h))))
	end
end

local SLOW = Core.SLOW
local function is_jason(ped): boolean
	SLOW.jn -= 1
	if SLOW.jn > 0 then return SLOW.jv end
	SLOW.jn = 30
	local m = nat(N.GET_ENTITY_MODEL, ped)
	SLOW.jv = type(m) == "string" and string.upper(string.sub(m, 3)) == string.upper(string.sub(CFG.jason_model, 3))
	return SLOW.jv
end

local function hex16(b): string
	local t = {}
	for i = 0, buffer.len(b) - 1 do t[#t + 1] = string.format("%02x", buffer.readu8(b, i)) end
	return table.concat(t)
end

local DOOR_KEYS = { "0x6019027016986FC1", "0xEE9320A659DC5F42", "0x88F8E77793317CE0", "0xAC811E2FB2108556" }

local LAST_HIT = nil
local DOOR_RAY_FLAGS: number? = nil

local function find_door(ped, door)
	local rad = type(door.h) == "number" and door.h or 0
	local fx, fy = -math.sin(rad), math.cos(rad)
	local sx, sy, sz = door.x, door.y, door.z + 0.5
	local ex, ey, ez = sx + fx * CFG.door_ray_length, sy + fy * CFG.door_ray_length, sz
	local flags = DOOR_RAY_FLAGS or 16
	local probe = nat(N.LOS_PROBE, sx, sy, sz, ex, ey, ez, flags, ped, 4)
	if type(probe) ~= "number" or probe == 0 then
		log_("door ray: no probe handle")
		return nil
	end
	local hit = buffer.create(64)
	local hpos = buffer.create(64)
	local hnorm = buffer.create(64)
	local hent = buffer.create(16)
	local status = nat(N.SHAPE_RESULT, probe, hit, hpos, hnorm, hent, false)
	local did = buffer.readi32(hit, 0)
	local ent = buffer.tostring(hent)
	log_(string.format("door ray flags=" .. tostring(flags) .. ": status=%s hit=%d at (%.2f, %.2f, %.2f) entity_valid=%s",
		tostring(status), did, buffer.readf32(hpos, 0), buffer.readf32(hpos, 4), buffer.readf32(hpos, 8),
		tostring(vise.native.handle_valid(ent))))
	log_("door ray: raw entity bytes " .. hex16(hent) .. "  raw hit " .. hex16(hit):sub(1, 16))
	LAST_HIT = { buffer.readf32(hpos, 0), buffer.readf32(hpos, 4), buffer.readf32(hpos, 8) }
	if did ~= 0 and vise.native.handle_valid(ent) then
		local model = nat(N.GET_ENTITY_MODEL, ent)
		log_("door ray: hit entity model " .. tostring(model))
		return ent, model
	end
	return nil
end

local function aim_ray(ped)
	local cx, cy, cz = nat(N.CAM_COORD)
	local rx, _, rz = nat(N.CAM_ROT, 2)
	if type(cx) ~= "number" or type(rx) ~= "number" then return nil end
	if math.abs(rx) > 6.3 or math.abs(rz) > 6.3 then rx, rz = math.rad(rx), math.rad(rz) end
	local dx, dy, dz = -math.sin(rz) * math.cos(rx), math.cos(rz) * math.cos(rx), math.sin(rx)
	local probe = nat(N.LOS_PROBE, cx, cy, cz, cx + dx * 40, cy + dy * 40, cz + dz * 40, -1, ped, 4)
	if type(probe) ~= "number" or probe == 0 then return nil end
	local hit, hpos, hnorm, hent = buffer.create(64), buffer.create(64), buffer.create(64), buffer.create(16)
	nat(N.SHAPE_RESULT, probe, hit, hpos, hnorm, hent, false)
	if buffer.readi32(hit, 0) == 0 then return nil end
	local pos = { x = buffer.readf32(hpos, 0), y = buffer.readf32(hpos, 4), z = buffer.readf32(hpos, 8) }
	local ent = buffer.tostring(hent)
	local model = vise.native.handle_valid(ent) and nat(N.GET_ENTITY_MODEL, ent) or nil
	return model, pos
end

local OPENED = {}

local function load_vault_interior(v): ()
	local ix, iy, iz
	if v.inside then
		ix, iy, iz = v.inside.x, v.inside.y, v.inside.z
	else
		local rad = type(v.door.h) == "number" and v.door.h or 0
		ix, iy, iz = v.door.x - math.sin(rad) * 3.0, v.door.y + math.cos(rad) * 3.0, v.door.z
	end
	local int = nat(N.INTERIOR_AT, ix, iy, iz)
	log_(string.format("vault interior at (%.1f, %.1f, %.1f) = %s", ix, iy, iz, tostring(int)))
	if type(int) ~= "number" or int == 0 then return end
	nat(N.PIN_INTERIOR, int)
	for t = 1, 90 do
		if nat(N.INTERIOR_READY, int) == true then
			log_("vault interior ready after " .. t .. " tick(s)")
			return
		end
		vise.wait(0)
	end
	log_("vault interior not ready after 90 ticks")
end

local function find_door_by_model(door)
	for i = 1, #DOOR_KEYS do
		local k = DOOR_KEYS[i]
		if nat(N.OBJ_EXISTS, door.x, door.y, door.z, 5.0, k, false) == true then
			local ent = nat(N.CLOSEST_OBJ, door.x, door.y, door.z, 5.0, k, "0x0000000000000000", false)
			log_("door by model " .. k .. ": present, handle_valid=" .. tostring(ent ~= nil and vise.native.handle_valid(ent)))
			if ent ~= nil and vise.native.handle_valid(ent) then return ent, k end
		end
	end
	return nil
end

local function find_server(ped, v)
	if not v.server then return nil end
	DOOR_RAY_FLAGS = -1
	local ent = find_door(ped, v.server)
	DOOR_RAY_FLAGS = nil
	return ent
end

local SWING_DEFAULT = -1
local DOOR_KEEP_T = 0
local LAST_DOOR_REC = nil

local function open_door(ped, door, v): boolean
	local sign = (v and v.swing) or SWING_DEFAULT
	DOOR_RAY_FLAGS = -1
	local ent, model = find_door(ped, door)
	DOOR_RAY_FLAGS = nil
	if not ent then
		if v then load_vault_interior(v) end
		ent, model = find_door_by_model(door)
	end
	if not ent then
		ACQ.tell("No vault door found", "In front of the door spot", true, "Could not find the vault door in front of the door spot.")
		return false
	end
	local rx, ry, rz = nat(N.GET_ROT, ent, 2)
	if type(rx) ~= "number" then rx, ry, rz = 0.0, 0.0, 0.0 end
	local rec = { ent = ent, rot = { rx, ry, rz }, hidden = false }
	OPENED[#OPENED + 1] = rec

	if CFG.door_system then
		local id = nat(N.DOOR_FROM_ENTITY, ent)
		if type(id) == "string" and id ~= "0x0000000000000000" and id ~= "0" then
			SLOW.shut_note(v, id, nat(SLOW.N_DOOR_IS_LOCKED, id) == true)
			nat(N.DOOR_FLAGS, id, true, 1, 0, 0)
			vise.wait(0)
			vise.wait(0)
			local r0 = nat(N.DOOR_GET_RATIO, id)
			if type(r0) ~= "number" then r0 = 0.0 end
			nat(N.DOOR_SET_RATIO, id, sign * 1.0, false, 2)
			local moved_ds, r = false, r0
			for _ = 1, 240 do
				vise.wait(0)
				local rr = nat(N.DOOR_GET_RATIO, id)
				if type(rr) == "number" then r = rr end
				if math.abs(r - r0) > 0.02 then moved_ds = true break end
			end
			log_(string.format("door system: id %s ratio %.2f -> %.2f (target %.0f) moved=%s", id, r0, r, sign, tostring(moved_ds)))
			if moved_ds then
				rec.door_id = id
				rec.sign = sign
				rec.vault = v
				LAST_DOOR_REC = rec
				return true
			end
			nat(N.DOOR_SET_RATIO, id, r0, false, 2)
		else
			log_("door system: no door id for this entity (" .. tostring(id) .. ")")
		end
	end

	local function yaw_moved(): (boolean, number?)
		local _, _, nz = nat(N.GET_ROT, ent, 2)
		if type(nz) ~= "number" then return false, nil end
		if CFG.rot_radians then
			return math.abs(((nz - rz + 3 * math.pi) % (2 * math.pi)) - math.pi) > math.rad(20), nz
		end
		return math.abs(((nz - rz + 540) % 360) - 180) > 20, nz
	end

	local moved, nz = false, nil
	if CFG.door_try_push then
	nat(N.FREEZE, ent, false)
	nat(N.SET_DYNAMIC, ent, true)
	nat(N.ACT_PHYSICS, ent)
	local rad = door.h
	local fx, fy = -math.sin(rad), math.cos(rad)
	for _, dir in ipairs({ -1.0, 1.0 }) do
		for _, side in ipairs({ 0.6, -0.6 }) do
			for t = 1, 12 do
				nat(N.APPLY_FORCE, ent, 1, fx * dir * CFG.door_push, fy * dir * CFG.door_push, 0.0,
					side, 0.0, 0.0, 0, false, true, true, false, true)
				vise.wait(0)
			end
			moved, nz = yaw_moved()
			log_(string.format("door push dir=%.0f side=%.1f -> yaw %s (moved=%s)", dir, side, tostring(nz), tostring(moved)))
			if moved then break end
		end
		if moved then break end
	end

	end
	if moved then nat(N.FREEZE, ent, true) end
	log_(string.format("door swing: yaw %.1f -> %s (moved=%s, model %s)", rz, tostring(nz), tostring(moved), tostring(model)))
	if not moved and CFG.door_hold_open then
		rec.hold = { rx, ry, rz }
		rec.target = rz + sign * (CFG.rot_radians and math.rad(CFG.door_swing_deg) or CFG.door_swing_deg)
		rec.base = rz
		rec.vault = v
		LAST_DOOR_REC = rec
		nat(N.SET_COLLISION, ent, false, false, false)
		log_("door: holding it open by re-applying the rotation every tick (test)")
		return true
	end
	if not moved and CFG.door_hide_fallback then
		nat(N.SET_COLLISION, ent, false, false, false)
		nat(N.SET_VISIBLE, ent, false)
		rec.hidden = true
		log_("door: swing did not stick - hidden and collision off")
	end
	return true
end

local DrillModule = require("ZED_Bank_runtime_drills")
local Drill = DrillModule({})
local DRILL_DICT, DRILL_CLIPS = Drill.DRILL_DICT, Drill.DRILL_CLIPS
local DRILL_ENTER, DRILL_EXIT = Drill.DRILL_ENTER, Drill.DRILL_EXIT
local j32, ANIM_VARIANTS, ANIM_BLEND = Drill.j32, Drill.ANIM_VARIANTS, Drill.ANIM_BLEND
local anim_params, ANIM_STATE = Drill.anim_params, Drill.ANIM_STATE
local wait_clip, play_drill_anim = Drill.wait_clip, Drill.play_drill_anim

local DRILL_PROP_KEY = "0x608107FCED69F20E"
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
		LAST_HIT = nil
		DOOR_RAY_FLAGS = -1
		find_door(ped, { x = ox, y = oy, z = oz, h = ANCHOR.h })
		DOOR_RAY_FLAGS = nil
		local hp = LAST_HIT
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
	save_kit()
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

local function in_area(area: any, x: number, y: number, z: number): boolean
	local n = #area
	local lo, hi = math.huge, -math.huge
	for i = 1, n do lo, hi = math.min(lo, area[i].z), math.max(hi, area[i].z) end
	if z < lo - 1.5 or z > hi + 6.0 then return false end
	local inside = false
	local j = n
	for i = 1, n do
		local a, b = area[i], area[j]
		if (a.y > y) ~= (b.y > y) and x < (b.x - a.x) * (y - a.y) / (b.y - a.y) + a.x then inside = not inside end
		j = i
	end
	return inside
end

local INB = { vi = 0, n = 0, inside = false, door_int = {} :: { [number]: number } }

local D_HD2 = "ambient@iteminteraction@inspection@misc@harddrive@righthand@female@2h"
N.ANIM_TIME = { "0x61D7758C9D8ADFC7", "h,u32,u32->f32" }
local function anim_once(ped, dict: string, clip: string, at: number?, fn: (() -> ())?, cut: boolean?): (boolean, number)
	local dh, ch = j32(dict), j32(clip)
	nat(N.REQ_ANIM_DICT, dh)
	for _ = 1, 120 do
		if nat(N.ANIM_DICT_LOADED, dh) == true then break end
		vise.wait(0)
	end
	nat(N.PLAY_SCRIPTED_ANIM, ped, anim_params(dh, ch, { name = "once", dur = -1, flags = 0 }))
	local n, seen, done = 0, false, fn == nil
	for f = 1, 480 do
		vise.wait(0)
		local on = nat(N.IS_PLAYING_ANIM, ped, dh, ch, 3) == true
		if on then
			seen = true
			n = f
			if not done then
				local ph = nat(N.ANIM_TIME, ped, dh, ch)
				if type(ph) == "number" and ph >= (at or 0.5) then
					done = true
					log_(string.format("anim: %s phase %.2f at frame %d", clip, ph, f))
					pcall(fn :: any)
					if cut then return true, f end
				end
			end
		elseif seen or f > 20 then break end
	end
	if not done and fn then pcall(fn) end
	return seen, n
end
N.PED_BONE = { "0x41A551CEC0BD72F7", "h,i32->i32" }
N.BONE_BY_NAME = { "0x3893EDB145357016", "h,u32->i32" }
N.ATTACH = { "0x54F86920946442C7", "h,h,i32,v3,v3,b,b,b,b,i32->" }
local HAND = { ent = nil :: any, bone = -1, grab = false :: any, mode = "carry",
	fits = {
		carry = { x = -0.10, y = 0.0, z = 0.35, rx = -75, ry = -15, rz = 30 },
		look = { x = 0.12, y = 0.02, z = -0.05, rx = -90, ry = -60, rz = 30 },
	} :: any, fit = nil :: any }
HAND.fit = HAND.fits.carry
local function hand_bone(ped): number
	local tries = {
		{ "GET_PED_BONE_INDEX 28422 (PH_R_Hand)", function() return nat(N.PED_BONE, ped, 28422) end },
		{ "GET_PED_BONE_INDEX 57005 (SKEL_R_Hand)", function() return nat(N.PED_BONE, ped, 57005) end },
		{ "BY_NAME PH_R_Hand", function() return nat(N.BONE_BY_NAME, ped, vise.joaat("PH_R_Hand")) end },
		{ "BY_NAME SKEL_R_Hand", function() return nat(N.BONE_BY_NAME, ped, vise.joaat("SKEL_R_Hand")) end },
	}
	local pick = -1
	for _, t in ipairs(tries) do
		local ok, b = pcall(t[2])
		log_(string.format("hand drill: %s -> %s", t[1], tostring(ok and b or "error")))
		if pick < 1 and ok and type(b) == "number" and b > 0 then pick = b end
	end
	return pick
end
local function hand_attach(ped): ()
	if not HAND.ent or HAND.bone < 1 then return end
	local f = HAND.fit
	nat(N.ATTACH, HAND.ent, ped, HAND.bone, f.x, f.y, f.z, f.rx, f.ry, f.rz, false, false, false, true, 2)
end
local function hand_use(mode: string, ped): ()
	HAND.mode = mode
	HAND.fit = HAND.fits[mode]
	hand_attach(ped)
end
local function hand_remove(): ()
	local h = HAND.ent
	HAND.ent = nil
	if h and vise.native.handle_valid(h) and nat(N.ENTITY_EXISTS, h) == true then
		nat(N.DELETE_OBJECT, buffer.fromstring(h))
	end
end
local COUNTER = { ent = nil :: any, kit = false, retry = 0.0, base = nil :: any,
	fit = { fwd = 0.57, side = -0.04, up = -0.13, yaw = 75, pitch = -270, roll = 0 } }
local PICK_SPOT: any = { x = -1220.5557, y = 84.1378, z = 1.0563, h = 3.3055 }
local function pickup_snap(ped): ()
	if not PICK_SPOT then return end
	nat(N.SET_COORDS, ped, PICK_SPOT.x, PICK_SPOT.y, PICK_SPOT.z, false, false, false, 0.0)
	nat(N.SET_ENTITY_HEADING, ped, PICK_SPOT.h)
end
local function counter_remove(): ()
	local h = COUNTER.ent
	COUNTER.ent = nil
	COUNTER.kit = false
	if h and vise.native.handle_valid(h) and nat(N.ENTITY_EXISTS, h) == true then
		nat(N.DELETE_OBJECT, buffer.fromstring(h))
	end
end
local function counter_pose(ped): ()
	local h = COUNTER.ent
	if not h then return end
	local x, y, z = nat(N.GET_ENTITY_COORDS, ped, true)
	local hd = nat(N.GET_ENTITY_HEADING, ped) or 0.0
	if type(x) ~= "number" then return end
	if COUNTER.base == nil then COUNTER.base = PICK_SPOT or { x = x, y = y, z = z, h = hd } end
	local b = COUNTER.base
	local f = COUNTER.fit
	local fx, fy = -math.sin(b.h), math.cos(b.h)
	local rx, ry = math.cos(b.h), math.sin(b.h)
	nat(N.SET_COORDS, h, b.x + fx * f.fwd + rx * f.side, b.y + fy * f.fwd + ry * f.side, b.z + f.up, false, false, false, 0.0)
	nat(N.SET_ROT, h, math.rad(f.pitch), math.rad(f.roll), b.h + math.rad(f.yaw), 2, false)
end
local function drills_sweep(x: number, y: number, z: number, r: number): number
	local n = 0
	for _ = 1, 10 do
		local h = nat(N.CLOSEST_OBJ, x, y, z, r, DRILL_PROP_KEY, "0x0000000000000000", false)
			or nat(N.CLOSEST_OBJ, x, y, z, r, DRILL_PROP_KEY, "0x0000000000000000", true)
		if not (h and vise.native.handle_valid(h) and nat(N.ENTITY_EXISTS, h) == true) then break end
		nat(N.DELETE_OBJECT, buffer.fromstring(h))
		n += 1
		vise.wait(0)
	end
	if n > 0 then log_(string.format("pickup: removed %d leftover drill(s)", n)) end
	return n
end
local T_ENTER = "ambient@scenarios@carry@pickup@hammer@counter@male_a@average@stand_enter"
local T_BASE = "ambient@scenarios@carry@pickup@hammer@counter@male_a@average@base"
local T_EXIT = "ambient@scenarios@carry@pickup@hammer@counter@male_a@average@stand_exit_withprop"
local TOOL = { side = "enter_back_rf", grab_at = 0.40, lift_fit = "look", cut = false }
COUNTER.spawn = function(ped): boolean
	local p = PICK_SPOT
	if not p then return false end
	drills_sweep(p.x, p.y, p.z + 0.5, 4.0)
	nat(N.REQ_MODEL, DRILL_PROP_KEY, false)
	for _ = 1, 120 do
		if nat(N.MODEL_LOADED, DRILL_PROP_KEY) == true then break end
		vise.wait(0)
	end
	local r = nat(N.CREATE_OBJECT, DRILL_PROP_KEY, p.x, p.y, p.z + 1.0, false)
	if r ~= 1 then
		COUNTER.fails = (COUNTER.fails or 0) + 1
		if COUNTER.fails == 1 or COUNTER.fails % 20 == 0 then
			log_(string.format("pickup: VISE refused the counter drill spawn (%s), try %d", tostring(r), COUNTER.fails))
		end
		return false
	end
	for _ = 1, 180 do
		vise.wait(0)
		local h = nat(N.CLOSEST_OBJ, p.x, p.y, p.z + 1.0, 1.5, DRILL_PROP_KEY, "0x0000000000000000", true)
			or nat(N.CLOSEST_OBJ, p.x, p.y, p.z + 1.0, 1.5, DRILL_PROP_KEY, "0x0000000000000000", false)
		if h and vise.native.handle_valid(h) then
			COUNTER.ent = h
			COUNTER.kit = true
			COUNTER.base = p
			nat(N.SET_COLLISION, h, false, false, false)
			nat(N.FREEZE, h, true)
			counter_pose(ped)
			log_("pickup: the drill is on Yasmani's counter")
			return true
		end
	end
	log_("pickup: counter drill not found after the spawn")
	return false
end
COUNTER.pickup = function(ped): boolean
	if not COUNTER.ent then return false end
	pickup_snap(ped)
	HAND.bone = hand_bone(ped)
	local function grab()
		local h = COUNTER.ent
		COUNTER.ent = nil
		COUNTER.kit = false
		if h then
			nat(N.FREEZE, h, false)
			HAND.ent = h
			hand_use(TOOL.lift_fit, ped)
		end
	end
	do
		local dicts = { T_ENTER, T_BASE, T_EXIT, D_HD2 }
		for _, d in ipairs(dicts) do nat(N.REQ_ANIM_DICT, j32(d)) end
		for _ = 1, 240 do
			local all = true
			for _, d in ipairs(dicts) do
				if nat(N.ANIM_DICT_LOADED, j32(d)) ~= true then all = false end
			end
			if all then break end
			vise.wait(0)
		end
	end
	yas_say(TEXT.yas_careful)
	local steps = TOOL.grab_at < 0
		and { { T_ENTER, TOOL.side }, { T_BASE, "base", 0.95, grab }, { T_EXIT, "exit_front" } }
		or { { T_ENTER, TOOL.side }, { T_BASE, "base" }, { T_EXIT, "exit_front", TOOL.grab_at, grab, TOOL.cut } }
	for _, st in ipairs(steps) do
		local ok, frames = anim_once(ped, st[1], st[2], st[3], st[4], st[5])
		log_(string.format("pickup: %s played=%s, ~%d frames", st[2], tostring(ok), frames))
	end
	if not HAND.ent then grab() end
	hand_use("look", ped)
	local function rev()
		local px, py, pz = nat(N.GET_ENTITY_COORDS, ped, true)
		if type(px) == "number" and type(vise.audio) == "table" then
			pcall(vise.audio.play_at, "ZED_Bank_sounds/drill_start.wav", px, py, pz + 1.0, { near = 2, far = 20, volume = 0.8 })
		end
	end
	for _, st in ipairs({ { D_HD2, "base" }, { D_HD2, "flip_to_back", 0.3, rev }, { D_HD2, "flipped_base" }, { D_HD2, "flip_to_front" } }) do
		local ok, frames = anim_once(ped, st[1], st[2], st[3], st[4])
		log_(string.format("pickup: look %s played=%s, ~%d frames", st[2], tostring(ok), frames))
		if not ok then break end
	end
	hand_use("look", ped)
	anim_once(ped, D_HD2, "putaway", 0.5, function() hand_remove() end)
	hand_remove()
	return true
end

local MAP = { grab = false, page = "main", on = false, sel = 1, fire = nil :: string?, status = {} :: { string }, bank = "" }

local SCAN_ACC = 0.0
-- the VAULT box starts at the vault's door spot and runs into the vault (the way the door spot faces)
function SLOW.in_box(v, x: number, y: number, z: number): boolean
	local h = type(v.door.h) == "number" and v.door.h or 0
	local bx, by, bz = SLOW.center(v, "box")
	local dx, dy = x - bx, y - by
	local fwd = -dx * math.sin(h) + dy * math.cos(h)
	local side = dx * math.cos(h) + dy * math.sin(h)
	return fwd >= CFG.protect_start and fwd <= CFG.protect_start + CFG.protect_depth
		and math.abs(side - CFG.protect_side) <= CFG.protect_width / 2 and math.abs(z - bz) <= 2.0
end

local GUARD = { on = false, t = 0.0, n = 0, hold = false, max = 5 }
N.SET_MAX_WANTED = { "0x11DC91E6D75B42D3", "i32->" }
N.GET_MAX_WANTED = { "0x1D4867B52FB3052E", "->i32" }

local function in_bank_interior(vi: number, v, x: number, y: number, z: number): boolean
	if v.area and #v.area >= 3 then
		return in_area(v.area, x, y, z) or dist(x, y, z, v.door.x, v.door.y, v.door.z) <= 4.0
	end
	INB.n = INB.n + 1
	if INB.vi == vi and INB.n % 30 ~= 0 then return INB.inside end
	INB.vi = vi
	local di = INB.door_int[vi]
	if di == nil then
		di = nat(N.INTERIOR_AT, v.door.x, v.door.y, v.door.z)
		di = type(di) == "number" and di or 0
		INB.door_int[vi] = di
	end
	if di ~= 0 then
		local pi = nat(N.INTERIOR_AT, x, y, z)
		INB.inside = pi == di
	else
		INB.inside = dist(x, y, z, v.door.x, v.door.y, v.door.z) <= 20.0
	end
	return INB.inside
end

-- XYZ of a boundary's centre: its location plus the offset set in the menu (v.off)
function SLOW.center(v, key: string): (number, number, number)
	local base = (key == "pc" and v.pc) or v.door
	local o = v.off and v.off[key]
	return base.x + (o and o.x or 0), base.y + (o and o.y or 0), base.z + (o and o.z or 0)
end
function SLOW.spot(v, key: string): any
	local x, y, z = SLOW.center(v, key)
	return { x = x, y = y, z = z }
end
function SLOW.to(v, key: string, x: number, y: number, z: number): number
	local cx, cy, cz = SLOW.center(v, key)
	return dist(x, y, z, cx, cy, cz)
end

-- the red bank boundary: the vault's area points (the white outline). The yellow drill ring also
-- counts, because some door spots sit just outside their area. No area points: bank_radius circle.
function SLOW.in_bank(v, x: number, y: number, z: number): boolean
	if v.area and #v.area >= 3 then
		return in_area(v.area, x, y, z) or SLOW.to(v, "door", x, y, z) <= CFG.door_radius
	end
	return SLOW.to(v, "bank", x, y, z) <= CFG.bank_radius
end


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
SLOW.cooldown = {} :: { [string]: number }
do
	local ok, t = pcall(vise.storage.get, "cooldown")
	if ok and type(t) == "table" then SLOW.cooldown = t end
end
local function safe_now(): number
	if os and type(os.time) == "function" then return os.time() end
	if os and type(os.clock) == "function" then return math.floor(os.clock()) end
	return math.floor((SLOW and SLOW.t) or 0)
end

function SLOW.cooling(vi: number): number
	if not SLOW.fixed("cooldown") then return 0 end
	return math.max(0, (SLOW.cooldown[tostring(vi)] or 0) - safe_now())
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

Hud.timer(YAS, money) -- countdown, Yasmani's list
Hud.helicopter() -- marker at the edge of the screen
Hud.overlay(nearest_vault) -- boundaries, CFG.debug_key

save_state = function(): ()
	local a, f = {}, {}
	for i, on in pairs(S.alarm_off) do if on then a[#a + 1] = i end end
	for i, on in pairs(S.footage_off) do if on then f[#f + 1] = i end end
	pcall(vise.storage.set, "state", { alarm_off = a, footage_off = f })
end
local function load_state(): ()
	-- by default every game start begins with the alarms armed and the cameras recording
	if not CFG.remember_security then return end
	local ok, st = pcall(vise.storage.get, "state")
	if ok and type(st) == "table" then
		for _, i in ipairs(st.alarm_off or {}) do S.alarm_off[i] = true end
		for _, i in ipairs(st.footage_off or {}) do S.footage_off[i] = true end
	end
end
local STORY = { done = false, t = 10.0, after = nil :: any, before = nil :: any, clear = 0, said = false }
function STORY.past(dt: number): boolean
	if STORY.done then return true end
	STORY.t += dt
	if STORY.t < 10.0 then return false end
	STORY.t = 0.0
	local st = (vise :: any).story
	local function give_up(why: string): boolean
		if not STORY.said then
			STORY.said = true
			log_("story check off (" .. why .. "): Yasmani gets in touch on the timer")
		end
		STORY.done = true
		return true
	end
	if type(st) ~= "table" or type(st.list_missions) ~= "function" or type(st.flow_active_count) ~= "function" then
		return give_up("this VISE has no story reading")
	end
	if not STORY.after then
		local ok, list = pcall(st.list_missions)
		if not ok or type(list) ~= "table" then return give_up("no mission list") end
		local after, before, n = {}, {}, 0
		for _, e in ipairs(list) do
			if type(e) == "table" and type(e.node) == "number" and type(e.chapter) == "number" then
				if e.chapter >= 5 or e.title == "Sunset" or e.title == "Starting From Zero" then
					after[e.node] = true
					n += 1
				elseif e.category == "Story" then
					before[e.node] = e.title or true
				end
			end
		end
		if n == 0 then return give_up("VCIA Takedown's later missions not found") end
		STORY.after, STORY.before = after, before
	end
	local okc, count = pcall(st.flow_active_count)
	if not okc or type(count) ~= "number" then return false end
	local open_before = false
	for i = 0, count - 1 do
		local okn, h = pcall(st.flow_active_node, i)
		if okn and STORY.after[h] then
			STORY.done = true
			log_(string.format("story: past VCIA Takedown (active node 0x%08X) - Yasmani gets in touch in %d s", h,
				math.floor(CFG.yasmani_text_after)))
			SLOW.save_settings()
			return true
		end
		if okn and STORY.before[h] then
			open_before = true
			STORY.blocker = h
		end
	end
	local okm, in_mission = pcall(st.is_mission_active)
	if open_before or (okm and in_mission == true) then
		STORY.clear = 0
		STORY.waits = (STORY.waits or 0) + 1
		if STORY.waits == 30 and open_before then
			local t = STORY.before[STORY.blocker]
			log_(string.format("story: still before VCIA Takedown - open main mission 0x%08X (%s). Already past it? "
				.. "VISE menu > Bank Heist Mod > skip the mission check", STORY.blocker or 0, type(t) == "string" and t or "no title"))
		end
		return false
	end
	STORY.clear = (STORY.clear or 0) + 1
	if STORY.clear >= 3 then
		STORY.done = true
		log_(string.format("story: no mission up to VCIA Takedown open (%d active nodes) - Yasmani gets in touch in %d s",
			count, math.floor(CFG.yasmani_text_after)))
		SLOW.save_settings()
		return true
	end
	return false
end

-- Vault doors close again (adapted from Bank Heist Mod by SIEMIPIER, changed): after a robbery the
-- opened door used to stay open for the rest of the session, so the bank could not be drilled twice.
-- Once the player is further than CFG.leave_radius the door swings shut (and is re-locked if it was
-- locked before). The opened door ids are kept in storage so a reload still closes them.
SLOW.shut = {} :: any
SLOW.N_DOOR_IS_LOCKED = { "0x3ADEA79DDF95AD81", "u64->b" }
function SLOW.shut_save(): ()
	local out = {}
	for vi, d in SLOW.shut do out[#out + 1] = { vi = vi, id = d.id, locked = d.locked } end
	pcall(vise.storage.set, "zed_doors_open", out)
end
function SLOW.shut_note(v: any, id: string, locked: boolean): ()
	local vi = v and table.find(VAULTS, v)
	if not vi then return end
	local old = SLOW.shut[vi]
	SLOW.shut[vi] = { id = id, locked = locked or (old ~= nil and old.locked), n = 0 }
	SLOW.shut_save()
end
do
	local ok, d = pcall(vise.storage.get, "zed_doors_open")
	if ok and type(d) == "table" then
		for _, o in d do
			if type(o) == "table" and type(o.vi) == "number" and type(o.id) == "string" then SLOW.shut[o.vi] = { id = o.id, locked = o.locked == true, n = 0 } end
		end
	end
end
function SLOW.shut_far(x: number, y: number, z: number): ()
	for i = #OPENED, 1, -1 do
		local r: any = OPENED[i]
		local d = r.vault and r.vault.door
		if d and dist(x, y, z, d.x, d.y, d.z) > CFG.leave_radius then
			if r.door_id then
				nat(N.DOOR_SET_RATIO, r.door_id, 0.0, false, 2)
			elseif vise.native.handle_valid(r.ent) and nat(N.ENTITY_EXISTS, r.ent) == true then
				nat(N.FREEZE, r.ent, false)
				nat(N.SET_COLLISION, r.ent, true, true, true)
				nat(N.SET_VISIBLE, r.ent, true)
			end
			table.remove(OPENED, i)
			log_("vault door: you left the bank, it closes again")
		end
	end
end
function SLOW.shut_near(vi: number, near: number): ()
	local d = SLOW.shut[vi]
	if not d or S.robbed[vi] or S.pending_open == vi or S.mode ~= "idle" then return end
	for _, r in OPENED do if (r :: any).door_id == d.id then return end end
	local r = nat(N.DOOR_GET_RATIO, d.id)
	if type(r) == "number" and math.abs(r) > 0.02 and d.n < 80 then
		if d.n % 4 == 0 then nat(N.DOOR_SET_RATIO, d.id, 0.0, false, 2) end
		d.n += 1
		return
	end
	if near > 12.0 then return end
	if d.locked then nat(N.DOOR_FLAGS, d.id, true, 1, 1, 0) end
	log_(string.format("vault %d door: closed again, ratio %s", vi, tostring(r)))
	SLOW.shut[vi] = nil
	SLOW.shut_save()
end
-- After a clean getaway the game counts the bank as robbed too, like after its own heists
-- (adapted, changed, from Bank Heist Mod v1.1.0 by SIEMIPIER). Toggle: CFG.close_robbed_bank (default on).
-- Natives from the reference: NEAREST_SITE, SITE_INFO (u32,buf->b), SITE_STATE (u32,i32->); site kind 0x3A15DB98 = bank,
-- state 3 = robbed. Skipped when the nearest site belongs to a bank next door, or is not a bank.
SLOW.close = {} :: { [number]: any }
SLOW.site_of = {} :: { [number]: number }
SLOW.BANK_SITE, SLOW.SITE_ROBBED = 0x3A15DB98, 3
SLOW.N_SITE_INFO = { "0x31A680B23ADA811A", "u32,buf->b" }
SLOW.N_SITE_STATE = { "0x4BE4B4294A8DD724", "u32,i32->" }
function SLOW.site_info(id: number)
	local b = buffer.create(1024)
	if nat(SLOW.N_SITE_INFO, id, b) ~= true then return nil, nil end
	return buffer.readu32(b, 32), buffer.readu32(b, 36), buffer.readf32(b, 8), buffer.readf32(b, 12)
end
function SLOW.neighbour(vi: number, sx: number, sy: number): boolean
	local d = VAULTS[vi].door
	local mine = (d.x - sx) ^ 2 + (d.y - sy) ^ 2
	for i = 1, #VAULTS do
		local o = VAULTS[i].door
		local gap = (o.x - sx) ^ 2 + (o.y - sy) ^ 2
		if i ~= vi and gap < mine and gap < 10000 then return true end
	end
	return false
end
function SLOW.site_remember(vi: number): ()
	local d = VAULTS[vi] and VAULTS[vi].door
	if not d then return end
	local id = nat(N.NEAREST_SITE, d.x, d.y, d.z, 100.0, false, false)
	if type(id) == "number" and id > 0 and id < 4294967295 then
		SLOW.site_of[vi] = id
		local kind, state = SLOW.site_info(id)
		log_(string.format("robbery site of vault %d: %d, kind 0x%08X, state %s", vi, id, tonumber(kind) or 0, tostring(state)))
	end
end
function SLOW.close_bank(vi: number): ()
	if CFG.close_robbed_bank == false then return end
	local d = VAULTS[vi] and VAULTS[vi].door
	if d and (d.x + 960) ^ 2 + (d.y + 1240) ^ 2 < 3600 then return end -- the Big One manages its own closing
	if not SLOW.site_of[vi] then SLOW.site_remember(vi) end
	local id = SLOW.site_of[vi]
	if id then SLOW.close[vi] = { id = id, n = 0 } else log_("close bank " .. vi .. ": no robbery site found") end
end
function SLOW.close_tick(dt: number): ()
	SLOW.close_t = (SLOW.close_t or 0) - dt
	if SLOW.close_t > 0 then return end
	SLOW.close_t = 1.0
	for vi, c in pairs(SLOW.close) do
		c.n += 1
		local kind, before, sx, sy = SLOW.site_info(c.id)
		if kind then
			SLOW.close[vi] = nil
			SLOW.site_of[vi] = nil
			if SLOW.neighbour(vi, sx, sy) then
				log_("close bank " .. vi .. ": site " .. c.id .. " belongs to the bank next door, left open")
			elseif kind ~= SLOW.BANK_SITE then
				log_(string.format("close bank %d: site %d is not a bank (0x%08X)", vi, c.id, kind))
			elseif before == SLOW.SITE_ROBBED then
				log_("close bank " .. vi .. ": the game has it as robbed already")
			else
				nat(SLOW.N_SITE_STATE, c.id, SLOW.SITE_ROBBED)
				local _, after = SLOW.site_info(c.id)
				log_("close bank " .. vi .. ": site " .. c.id .. " state " .. tostring(before) .. " -> " .. tostring(after))
			end
		elseif c.n >= 60 then
			SLOW.close[vi] = nil
			log_("close bank " .. vi .. ": site " .. c.id .. " did not answer, left as it is")
		end
	end
end
-- During a game (story) mission the mod stays out of the way: no prompts, no wanted cap. A robbery that is already
-- running goes on. Adapted (changed) from Bank Heist Mod v1.1.0 by SIEMIPIER. Toggle: CFG.pause_in_missions (default on).
function SLOW.mission_pause(dt: number): boolean
	SLOW.mclock = (SLOW.mclock or 0) + dt
	SLOW.mission_t = (SLOW.mission_t or 0) - dt
	if SLOW.mission_t <= 0 then
		SLOW.mission_t = 0.5
		local st = (vise :: any).story
		if CFG.pause_in_missions ~= false and type(st) == "table" and type(st.is_mission_active) == "function" then
			local ok, on = pcall(st.is_mission_active)
			if ok and on == true then SLOW.mission_seen = SLOW.mclock end
		end
	end
	local busy = SLOW.mission_seen ~= nil and SLOW.mclock - SLOW.mission_seen < 3.0
	if SLOW.paused then
		if busy then return true end
		SLOW.paused = false
		log_("mission over: mod resumed")
		return false
	end
	if not busy or S.mode ~= "idle" or S.pending_open or next(S.robbed) ~= nil or HACK.on then return false end
	if SLOW.absolve_wait or (SLOW.clean_left or 0) > 0 or next(S.alarm_off) ~= nil or next(S.footage_off) ~= nil then return false end
	SLOW.paused = true
	log_("mission active: mod paused")
	if GUARD.hold then
		GUARD.hold = false
		nat(N.SET_MAX_WANTED, GUARD.max)
	end
	if GUARD.on then
		GUARD.on = false
		pcall(vise.storage.set, "alarm_guard", 0)
	end
	CustomPrompt.drop_all()
	pcall(yas_shop_close)
	pcall(yas_tick, false, false, false)
	S.hud_lines, STATUS.lines, STATUS.badges = {}, {}, nil
	ACQ.t, ACQ.m.t, S.toast_t, S.obj_t = 0, 0, 0, 0
	return true
end
SLOW.dopen = {}
function SLOW.door_open(ped, vi: number, v, dt: number): boolean
	local c = SLOW.dopen[vi]
	if not c then c = { t = 0.0, open = false }; SLOW.dopen[vi] = c end
	c.t -= dt
	if c.t > 0 then return c.open end
	c.t = 1.0
	DOOR_RAY_FLAGS = -1
	local ent = find_door(ped, v.door)
	DOOR_RAY_FLAGS = nil
	local id = ent and nat(N.DOOR_FROM_ENTITY, ent)
	if type(id) ~= "string" or id == "0x0000000000000000" or id == "0" then c.open = false return false end
	local r = nat(N.DOOR_GET_RATIO, id)
	local open = type(r) == "number" and math.abs(r) > 0.2
	if open ~= c.open then log_(string.format("vault %d door: open ratio %.2f (%s)", vi, r, open and "already open" or "closed")) end
	c.open = open
	return open
end
SLOW.N_INCIDENT = { "0xC6083B9EAAA46238", "h,i32,b->i32" }
SLOW.N_INCIDENT_OK = { "0x2BEDDB95C60D4E45", "i32,b->b" }
SLOW.N_DELETE_INCIDENT = { "0x9551F511A302F0F2", "i32->" }
SLOW.N_CANCEL_REPORTS = { "0x898F4E904B06F050", "->" }
SLOW.N_END_RESPONSE = { "0x9016459C981FF906", "h->" }
SLOW.N_CRIME_AREA = { "0xDF2317713B018019", "h,i32->b" }
SLOW.N_DISCARD_CRIMES = { "0x26C0FED09E467C98", "h->" }
SLOW.N_CLEAR_RECORD = { "0xDE5E897C76041647", "h,b->" }
function SLOW.absolve_tick(ped): ()
	if S.job_wanted then SLOW.absolve_wait = false; SLOW.clean_left = 0 return end
	local w = nat(N.GET_WANTED, ped)
	if type(w) == "number" and w > 0 then S.job_wanted = true; SLOW.absolve_wait = false return end
	if nat(N.WITNESSES, ped) == true then return end
	SLOW.absolve_wait = false
	SLOW.clean_crimes(ped, "nobody after you")
	SLOW.clean_left = 15
end
function SLOW.clean_again(ped, dt: number): ()
	if S.job_wanted then SLOW.clean_left = 0 return end
	SLOW.clean_t = (SLOW.clean_t or 0) + dt
	if SLOW.clean_t < 2.0 then return end
	SLOW.clean_t = 0.0
	SLOW.clean_left -= 1
	local w = nat(N.GET_WANTED, ped)
	if type(w) == "number" and w > 0 then S.job_wanted = true; SLOW.clean_left = 0 return end
	SLOW.LOGQ = true
	SLOW.clean_crimes(ped, "late check")
	SLOW.LOGQ = nil
end
function SLOW.clean_crimes(ped, why: string): ()
	local stars = nat(N.GET_WANTED, ped)
	if type(stars) == "number" and stars > 0 then return end
	nat(N.ABSOLVE, ped, 0, false)
	local function areas(): string
		local t = {}
		for ft = 0, 3 do t[#t + 1] = tostring(nat(SLOW.N_CRIME_AREA, ped, ft)) end
		return table.concat(t, "/")
	end
	local before = areas()
	nat(SLOW.N_DISCARD_CRIMES, ped)
	nat(SLOW.N_CLEAR_RECORD, ped, true)
	nat(SLOW.N_CANCEL_REPORTS)
	nat(SLOW.N_END_RESPONSE, ped)
	local gone = {}
	for kind = 0, 3 do
		for _, inactive in { false, true } do
			local id = nat(SLOW.N_INCIDENT, ped, kind, inactive)
			if type(id) == "number" and id > 0 and nat(SLOW.N_INCIDENT_OK, id, inactive) == true then
				nat(SLOW.N_DELETE_INCIDENT, id)
				gone[#gone + 1] = string.format("%d", id)
			end
		end
	end
	if #gone > 0 then log_("getaway: police call-out(s) removed: " .. table.concat(gone, ", ")) end
	if not SLOW.LOGQ or #gone > 0 then
		log_("getaway: witnesses and crimes cleared (" .. why .. "); in a crime area " .. before .. " -> " .. areas())
	end
end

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
	if SHOP and dist(x, y, z, SHOP.x, SHOP.y, SHOP.z) <= FAR.r then return false end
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

local function kit_text_tick(dt: number): ()
	if not CFG.kit_required then return end
	if not KIT.texted and not KIT.drill and (not CFG.kit_after_story or STORY.past(dt)) then
		KIT_T = KIT_T + dt
		if KIT_T >= CFG.yasmani_text_after then
			KIT.texted = true
			save_kit()
			if CFG.phone_text then phone_text() end
			notice("Yasmani", CFG.yasmani_words)
		end
	end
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
local BIG = require("ZED_Bank_big_adapter")({
	KIT = KIT, SHOP = SHOP,
	anim_once = anim_once, anim_params = anim_params, j32 = j32,
	yas_say = yas_say, get_shop = function() return SHOP end,
})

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
		kit_text_tick(dt or 0)
		if not MAP.on then return end
		FAR.on, FAR.t = false, 0.0
	end
	MAP.fire = nil

	phone_relabel()
	if CFG.kit_required then
		kit_text_tick(dt or 0)
		local near_shop = SHOP ~= nil and S.mode == "idle"
			and dist(x, y, z, SHOP.x, SHOP.y, SHOP.z) <= (SHOP.sign and 12.0 or CFG.shop_radius)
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
				counter_remove()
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
					pcall(hand_remove)
					pcall(counter_remove)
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
						save_kit()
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
							save_kit()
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
						save_vaults()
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
							LAST_HIT = nil
							DOOR_RAY_FLAGS = -1
							find_door(ped, { x = sx, y = sy, z = sz, h = v.door.h })
							DOOR_RAY_FLAGS = nil
							local hp = LAST_HIT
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
						save_kit()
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
				ent = find_server(ped, bv)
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
			local m, hp = aim_ray(ped)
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

load_vaults()
SLOW.xyz_load()
load_state()
pcall(vise.storage.set, "alarm_guard", 0)
load_kit()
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

-- fixes: on/off key, and rolling the kit back when an older save is loaded
function SLOW.save_heat()
	if not SLOW.heat_loaded or not SLOW.fixed("save_heat") then return end
	-- Persist the configured duration so a CFG edit can invalidate stale saved countdowns.
	local out = { clock = SLOW.game_time(), timer_duration = CFG.heist_seconds, red_zone_duration = CFG.red_zone_seconds, zones = {}, timers = {}, timer_sound_played = Sound.TIMER.played, timer_sound_vi = Sound.TIMER.vi }
	for i, Z in pairs(SLOW.heist.zones) do
		if not Z.big_one then table.insert(out.zones, { i = i, left = Z.left, triggered = Z.triggered }) end
	end
	for i, left in pairs(SLOW.heist.timers) do
		table.insert(out.timers, { i = i, left = left })
	end
	pcall(vise.storage.set, "heat", out)
end
function SLOW.load_heat()
	SLOW.heat_loaded = true
	if not SLOW.fixed("save_heat") then return end
	local ok, h = pcall(vise.storage.get, "heat")
	if not ok or type(h) ~= "table" then return end
	local now = SLOW.game_time()
	if not now or not h.clock or math.abs(now - h.clock) > 60 then
		return -- different save after restart
	end
	local duration_changed = tonumber(h.timer_duration) ~= tonumber(CFG.heist_seconds)
	for _, e in h.timers or {} do
		if VAULTS[e.i] then
			local restored_left = duration_changed and math.max(0, tonumber(CFG.heist_seconds) or 0) or tonumber(e.left)
			if restored_left and restored_left > 0 then
				SLOW.heist.timers[e.i], SLOW.heist.seen[e.i] = restored_left, true
			end
		end
	end
	if duration_changed then
		log_(string.format("heist timer: saved duration %s s -> CFG.heist_seconds %s s; active countdown rebased",
			tostring(h.timer_duration or "legacy"), tostring(CFG.heist_seconds)))
	end
	-- A restored countdown must not replay timer.wav merely because the script restarted.
	Sound.TIMER.id = nil
	Sound.TIMER.played = h.timer_sound_played == true
	Sound.TIMER.vi = h.timer_sound_vi
	-- A changed configured red-zone lifetime must also update zones restored
	-- from persistent heat state; otherwise their saved old countdown wins.
	local red_zone_duration_changed = tonumber(h.red_zone_duration) ~= tonumber(CFG.red_zone_seconds)
	for _, e in h.zones or {} do
		SLOW.zone_make(e.i)
		local Z = SLOW.heist.zones[e.i]
		if Z then
			Z.left = red_zone_duration_changed and math.max(1, tonumber(CFG.red_zone_seconds) or 600) or e.left
			Z.triggered, Z.flips = e.triggered, 0
		end
	end
	if red_zone_duration_changed then
		log_(string.format("red-zone timer: saved duration %s s -> CFG.red_zone_seconds %s s; active zones rebased",
			tostring(h.red_zone_duration or "legacy"), tostring(CFG.red_zone_seconds)))
	end
end
function SLOW.clear_heat()
	-- Stop active ZED_BankHeist audio handles when an older save is restored.
	pcall(Sound.timer_stop)
	pcall(Sound.alarm_stop)
	pcall(Sound.hack_stop)
	pcall(Sound.stop)
	local T = SLOW.heist
	for _, t in { T.timers, T.fires, T.seen, T.rung, S.robbed, S.alarm_off, S.footage_off, S.vault_progress } do table.clear(t) end
	T.vi, T.focus, T.guard_bank = nil, nil, nil
	table.clear(SLOW.evac)
	table.clear(SLOW.cooldown)
	pcall(vise.storage.set, "cooldown", SLOW.cooldown)
	SLOW.zone_clear()
	SLOW.save_heat()
end
-- game date and time in seconds; a loaded save moves it
function SLOW.game_time(): number?
	local v = {}
	for k, name in { "YEAR", "MONTH", "DAY_OF_MONTH", "HOURS", "MINUTES", "SECONDS" } do
		local ok, n = pcall(vise.native.call, "CLOCK::GET_CLOCK_" .. name, "->i32")
		if not ok or type(n) ~= "number" then return nil end
		v[k] = n
	end
	return (((v[1] * 372 + v[2] * 31 + v[3]) * 24 + v[4]) * 60 + v[5]) * 60 + v[6]
end
function SLOW.history_load()
	if SLOW.history then return end
	local ok, h = pcall(vise.storage.get, "kit_history_v2")
	SLOW.history = if ok and type(h) == "table" then h else {}
end
function SLOW.record()
	local now = SLOW.game_time()
	if not now then return end
	SLOW.history_load()
	table.insert(SLOW.history, { t = now, charges = KIT.charges, drill = KIT.drill })
	if #SLOW.history > 200 then table.remove(SLOW.history, 1) end
	pcall(vise.storage.set, "kit_history_v2", SLOW.history)
end
function SLOW.restore(now: number)
	local best = nil
	for _, e in SLOW.history do
		if e.t <= now and (not best or e.t >= best.t) then best = e end
	end
	if not best then return end
	if math.abs(now - best.t) > 86400 * 7 then return end -- ignore unrelated save branches
	KIT.charges, KIT.drill = best.charges, best.drill
	SLOW.switch_t = 0.0
	pcall(vise.storage.set, "kit", KIT)
	log_("save-load fix: kit set to " .. best.charges .. " charges")
end
-- every purchase and use is written down with its game time, the moment it happens
local plain_save_kit = save_kit
save_kit = function()
	plain_save_kit()
	SLOW.record()
end
SLOW.watch_t, SLOW.heat_t, SLOW.switch_t = 0.0, 0.0, 0.0
vise.on_tick(function(dt: number)
	dt = dt or 0
	if CFG.fix_toggle_key ~= "" and SLOW.key_just(CFG.fix_toggle_key) then
		CFG.fix.enabled = not CFG.fix.enabled
		notice("ZED_BankHeist", CFG.fix.enabled and "Fixes on" or "Fixes off")
	end
	SLOW.watch_t += dt
	if SLOW.watch_t < 0.25 then return end
	local step = SLOW.watch_t
	SLOW.watch_t = 0.0
	if not vise.native.available() then return end
	if not SLOW.heat_loaded then SLOW.load_heat() end
	SLOW.heat_t += step
	if SLOW.heat_t >= 2.0 then
		SLOW.heat_t = 0.0
		SLOW.save_heat()
	end
	local ped = player()
	SLOW.switch_t = math.max(0, SLOW.switch_t - step)
	if ped and SLOW.watch_ped and ped ~= SLOW.watch_ped then SLOW.switch_t = 30.0 end
	SLOW.watch_ped = ped or SLOW.watch_ped
	if not SLOW.fixed("save_load") then SLOW.clock = nil return end
	local now = SLOW.game_time()
	if not now then
		if not SLOW.no_clock then log_("save-load fix: the game clock cannot be read on this VISE") end
		SLOW.no_clock = true
		return
	end
	SLOW.history_load()
	if #SLOW.history == 0 then SLOW.record() end
	local last = SLOW.clock
	if not last then
		for _, e in SLOW.history do last = e.t end
	end
	SLOW.clock = now
	if not last then return end
	if now < last - CFG.load_rewind_seconds then
		SLOW.restore(now)
		SLOW.clear_heat() -- an older save: that robbery has not happened yet
	elseif SLOW.fixed("newer_save") and SLOW.switch_t > 0 and now > last + CFG.load_forward_minutes * 60 then
		SLOW.restore(now)
	end
end)

vise.log(string.format("[ZED_BankHeist] ZED_BankHeist v%s loaded (%s build). %d vault(s).%s%s", MOD_VERSION,
	RELEASE and "public" or "dev", #VAULTS, CFG.mapping_menu and (" " .. CFG.map_key .. ": mapping menu.") or "",
	CFG.dev_keys and " Ctrl+Numpad7 save door spot, 8 save server spot, 1 save security PC spot, 6 find alarm box, 3 flip swing, 9 forget, 0 reset this bank, + Yasmani counter, - test kit, * reset robbery cooldown." or ""))
