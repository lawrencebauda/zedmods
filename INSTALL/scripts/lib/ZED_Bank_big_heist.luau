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
-- Useful here: Big One props/peds/vehicles -> objects.txt, peds.txt, vehicles.txt; loot items -> items.txt; coordinates -> locations.txt.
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
-- ZED_BankHeist Sinfrontera Big One port, adapted from Bank Heist Mod 1.1.0.
-- Original source: https://github.com/SIEMIPIER/Bank-Heist-Mod
-- Original author credit retained. This module is a factory and MUST be initialized
-- through the ZED Big One adapter; do not load it directly or merge its state into
-- the existing eight-bank SLOW namespace.
local CustomPrompt = require("ZED_Bank_custom_prompt") -- every prompt of the mod

return function(E: any): ()
local ACQ = E.ACQ
local ANIM_BLEND = E.ANIM_BLEND
local CFG = E.CFG
local KIT = E.KIT
local LOGN = E.LOGN
local MAP = E.MAP
local N = E.N
local RELEASE = E.RELEASE
local S = E.S
local SLOW = E.SLOW
local STATUS = E.STATUS
local TR = E.TR
local UI = E.UI
local UI_KEEP = E.UI_KEEP
local VAULTS = E.VAULTS
local WP = E.WP
local YAS = E.YAS
local anim_once = E.anim_once
local anim_params = E.anim_params
local dist = E.dist
local j32 = E.j32
local log_ = E.log_
local nat = E.nat
local nearest_vault = E.nearest_vault
local notice = E.notice
local pad_axis = E.pad_axis
local pad_down = E.pad_down
local pad_just = E.pad_just
local pad_on = E.pad_on
local player = E.player
local save_kit = E.save_kit
local save_state = E.save_state
local toast = E.toast
local world_prompt = E.world_prompt
local wp_drop = E.wp_drop
local yas_say = E.yas_say
SLOW.banked, SLOW.vm_lost, SLOW.vm_lost_n = {} :: any, {} :: any, {} :: any
pcall(function() vise.events.on("bhm_heist_stack", function(d: any)
	if type(d) == "table" and tonumber(d.id) then SLOW.banked[tonumber(d.id)] = tonumber(d.n) or 1 end
end) end)
function SLOW.stack_tick(): ()
	SLOW.sg_n = (SLOW.sg_n or 0) + 1
	if SLOW.sg_n % 10 ~= 0 then return end
	local ped = player()
	if not ped then return end
	local px, py, pz = nat(N.GET_ENTITY_COORDS, ped, true)
	if type(px) ~= "number" then return end
	local changed, waits = false, false
	for i = #SLOW.sg, 1, -1 do
		local g = SLOW.sg[i]
		local left = {}
		for _, o in g do
			if vise.native.handle_valid(o.e) and nat(N.ENTITY_EXISTS, o.e) == true then left[#left + 1] = o end
		end
		if #left == #g then continue end
		local f, n = g[1], SLOW.sg_no[g] and SLOW.banked[SLOW.sg_no[g]]
		local function rest(): number
			for _, o in left do nat(N.DELETE_OBJECT, buffer.fromstring(o.e)) end
			table.remove(SLOW.sg, i)
			changed = true
			return #left
		end
		local function took(): ()
			if f.spot and f.pile then
				SLOW.vm_took[f.spot] = SLOW.vm_took[f.spot] or {}
				SLOW.vm_took[f.spot][f.pile + 1] = true
			end
		end
		if n then
			local d = rest()
			took()
			SLOW.nat_got(n * 4000)
			log_(string.format("whole stacks: %d pieces banked, %d removed here; %d stacks left", n, d, #SLOW.sg))
		elseif f.x and dist(px, py, pz, f.x, f.y, f.z) > 3.5 then
			local d = rest()
			if f.spot then SLOW.vm_lost[f.spot] = true end
			LOGN.n = 0
			log_(string.format("vault money: a stack of table %s went by itself (%d pieces were left), it comes back", tostring(f.spot), d))
		else
			SLOW.sg_wait[g] = (SLOW.sg_wait[g] or 0) + 1
			waits = true
			if SLOW.sg_wait[g] >= 12 then
				SLOW.sg_wait[g] = nil
				LOGN.n = 0
				log_(string.format("whole stacks: %d piece(s) gone, nothing banked for this stack: %d stay", #g - #left, #left))
				if #left == 0 then rest() took()
				else
					table.clear(g :: any)
					SLOW.sg_no[g] = nil
					for k, o in left do g[k] = o end
					changed = true
				end
			end
		end
	end
	if changed then SLOW.stack_save() end
	if waits and (vise :: any).events then pcall(vise.events.emit, "bhm_heist", { ask = "1" }) end
end
SLOW.BUILT = {} :: any
function SLOW.heist_data(k: string): (boolean, any)
	if not RELEASE then
		local ok, v = pcall(vise.storage.get, k)
		if ok and v ~= nil then return true, v end
	end
	return true, SLOW.BUILT[k]
end
SLOW.BUILT.heist_marks = {
	{door_id="0xAFCA04AAA63095FE",h=1.3729,kind="door_obj",model="0x6A875A7B934CF8CB",x=-942.061,y=-1250.122,z=4.919},
	{door_id="0x4F87F04A02F6797F",h=1.2577,kind="door_obj",model="0x776FF18B7D8F42CA",x=-942.388,y=-1249.427,z=4.919},
	{door_id="0xE51D3E2AC63E1A06",h=0.9761,kind="door_obj",model="0x6A875A7B934CF8CB",x=-941.765,y=-1248.122,z=4.919},
	{door_id="0xE12AD4A2DF65331D",h=1.2218,kind="door_obj",model="0x776FF18B7D8F42CA",x=-940.628,y=-1245.991,z=4.919},
	{door_id="0x3CD636624D9C8DF9",h=1.4938,kind="door_obj",model="0x6A875A7B934CF8CB",x=-941.178,y=-1246.11,z=4.919},
	{door_id="0x9DD21EB3DF735384",h=1.8227,kind="door_obj",model="0x6A875A7B934CF8CB",x=-943.048,y=-1252.179,z=4.919},
	{door_id="0xF3F618B969EFC704",h=1.533,kind="door_obj",model="0x787C8E79D295C844",x=-943.048,y=-1252.179,z=4.919},
	{door_id="0x998B059845224740",h=0.8163,kind="door_obj",model="0x776FF18B7D8F42CA",x=-943.141,y=-1251.517,z=4.919},
	{door_id="0xB878EF67EC6782A1",h=2.89,kind="door_obj",model="0x47E8D1C8CC31B892",reader={h=5.9341,x=-979.875,y=-1242.693,z=45.734},role="card1",x=-978.556,y=-1242.84,z=45.538},
	{h=1.252,kind="s2_alarm",x=-983.595,y=-1233.914,z=51.717},
	{h=3.0114,kind="s4_office",x=-969.549,y=-1232.692,z=-0.176},
	{door_id="0x297343510066462D",h=5.9328,kind="door_obj",model="0xA33D245F64A18E91",role="card1",x=-965.636,y=-1237.003,z=-0.176},
	{door_id="0xDCF99067DB82602A",h=0.2536,kind="door_obj",model="0x274FC1187CE420DE",role="card1",x=-965.861,y=-1236.486,z=-0.176},
	{h=2.8248,kind="s5_server",x=-977.813,y=-1251.842,z=-0.176},
	{h=4.6359,kind="s6_charge",x=-964.378,y=-1239.6,z=-0.176},
	{h=0.0372,kind="garage_btn",x=-962.618,y=-1214.483,z=-1.13},
	{door_id="0xFF6A138D1BA5A908",h=2.7925,kind="door_obj",model="0x776FF18B7D8F42CA",role="open",x=-956.879,y=-1217.215,z=4.89},
	{door_id="0x97D4948F31F54438",h=2.1193,kind="door_obj",model="0x6A875A7B934CF8CB",role="open",x=-956.516,y=-1217.939,z=4.894},
	{aim=true,h=1.0712,kind="s1_card",look=1,skin="0xC6F5D49ABAC8D1E3",x=-989.23,y=-1250.532,z=5.581},
	{door_id="0x3795C6E77E92B97F",h=5.933,kind="door_obj",model="0x34C15115888BC6B2",reader={h=2.7913,m="0xB7CF00AA35C2846C",ox=-968.227,oy=-1261.319,oz=4.68,x=-968.237,y=-1261.316,z=5.949},reader2={h=5.9329,m="0x74651292C6D905C3",ox=-968.095,oy=-1261.126,oz=4.681,x=-968.095,y=-1261.127,z=5.881},role="card1",x=-967.719,y=-1262.072,z=5.623},
	{door_id="0xEC5AB3AA45A75C61",h=5.9328,kind="door_obj",model="0x05B9ED29B7CCAD3C",reader={h=2.7913,x=-983.009,y=-1239.178,z=5.726},role="card1",x=-984.383,y=-1239.571,z=5.623},
	{door_id="0x48A9767753BFA9F2",h=3.1198,kind="door_obj",model="0xBDC525B136897A0E",reader={h=5.9329,x=-982.5,y=-1239.254,z=0.085},role="card1",x=-983.446,y=-1238.361,z=-0.175},
	{door_id="0x71EA9FE67FC66AB3",h=5.5626,kind="door_obj",model="0x274FC1187CE420DE",role="card1",x=-975.928,y=-1242.369,z=-0.176},
	{door_id="0x5B4A4FB0F2B71D41",h=5.9329,kind="door_obj",model="0xA33D245F64A18E91",reader={h=2.7913,m="0xB7CF00AA35C2846C",ox=-976.973,oy=-1241.517,oz=-1.118,x=-976.982,y=-1241.511,z=0.151},role="card1",x=-976.646,y=-1242.485,z=-0.176},
	{door_id="0x67EF44D47631B019",h=0.1465,kind="door_obj",model="0xDA9918279DEC0014",reader={h=2.7913,m="0xB7CF00AA35C2846C",ox=-972.085,oy=-1233.719,oz=-1.117,x=-972.096,y=-1233.72,z=0.152},role="card1",x=-972.672,y=-1233.879,z=-0.176},
	{door_id="0x1834F2DFE7389791",h=6.1453,kind="door_obj",model="0xA33D245F64A18E91",reader={h=2.7913,m="0xB7CF00AA35C2846C",ox=-969.641,oy=-1243.235,oz=-1.118,x=-969.653,y=-1243.236,z=0.151},reader2={h=5.9329,m="0xB7CF00AA35C2846C",ox=-969.536,oy=-1242.952,oz=-1.117,x=-969.527,y=-1242.957,z=0.152},role="card1",x=-969.018,y=-1243.612,z=-0.176},
	{door_id="0xD642DE00A0013BD6",h=3.2663,kind="door_obj",model="0xDA9918279DEC0014",reader={h=5.9329,x=-969.005,y=-1229.733,z=-0.061},role="card1",x=-968.258,y=-1229.881,z=-0.158},
	{door_id="0x0F8A961FBD25E117",h=1.3445,kind="door_obj",model="0xF364A8A2FFC31C95",role="card2",x=-974.132,y=-1252.38,z=-0.176},
	{door_id="0xE40F84F197C16C80",h=1.2205,kind="door_obj",model="0xC5A84FD817039CE9",reader={h=4.3621,x=-974.989,y=-1253.161,z=0.086},role="card2",x=-973.687,y=-1251.886,z=-0.176},
	{aim=true,h=4.3586,kind="s3_card",x=-955.917,y=-1250.427,z=-0.455},
	{door_id="0x78BC048F40BFE264",h=2.7913,kind="door_obj",model="0x6C67DA0C1DDA48AF",role="open",x=-950.152,y=-1255.865,z=4.904},
	{aim=true,h=5.2455,kind="s1_card",skin="0xC6F5D49ABAC8D1E3",x=-956.186,y=-1253.876,z=13.432},
	{aim=true,h=1.7448,kind="s1_card",skin="0xC6F5D49ABAC8D1E3",x=-968.898,y=-1253.843,z=13.434},
	{aim=true,h=5.4933,kind="s1_card",skin="0xC6F5D49ABAC8D1E3",x=-954.624,y=-1249.04,z=9.405},
	{aim=true,h=5.3895,kind="s1_card",skin="0xC6F5D49ABAC8D1E3",x=-949.898,y=-1237.948,z=9.438},
	{aim=true,h=3.3054,kind="s3_card",x=-971.281,y=-1238.607,z=-0.366},
	{aim=true,h=3.3906,kind="s3_card",x=-970.838,y=-1232.538,z=-0.368},
	{aim=true,h=0.6144,kind="s3_card",x=-963.704,y=-1247.815,z=-0.213},
	{door_id="0xC74907AC49F4933E",h=2.7913,kind="door_obj",model="0x274FC1187CE420DE",role="card1",x=-967.604,y=-1242.784,z=-0.176}
}
SLOW.BUILT.heist_npcs = { show = true, react = true, list = {
	{chair={h=0.1711,m="0x9C964090313290C2",x=-961.874,y=-1255.046,z=4.688},h=6.2797,kind="teller",look=1,x=-961.932,y=-1255.001,z=4.808},
	{chair={h=0.1733,m="0x9C964090313290C2",x=-960.079,y=-1250.303,z=4.688},h=6.282,kind="teller",look=2,x=-960.138,y=-1250.258,z=4.808},
	{h=4.7145,kind="teller",look=3,x=-964.572,y=-1240.741,z=5.624},
	{h=3.0568,kind="teller",look=4,x=-965.996,y=-1241.402,z=5.624},
	{h=5.9653,kind="teller",look=1,x=-968.066,y=-1253.865,z=5.624},
	{h=0.1351,kind="teller",look=2,x=-971.733,y=-1252.407,z=5.624},
	{h=3.0248,kind="customer",look=1,x=-966.934,y=-1251.151,z=5.63},
	{h=2.9915,kind="customer",look=2,x=-966.56,y=-1249.47,z=5.631},
	{h=2.0052,kind="customer",look=3,x=-966.147,y=-1248.146,z=5.624},
	{h=2.7679,kind="customer",look=4,x=-970.59,y=-1249.418,z=5.63},
	{h=2.8948,kind="customer",look=1,x=-969.579,y=-1246.994,z=5.624},
	{h=3.3012,kind="customer",look=2,x=-968.179,y=-1246.001,z=5.624},
	{h=0.7209,kind="customer",look=3,x=-962.527,y=-1242.786,z=5.624},
	{h=0.8632,kind="customer",look=4,x=-964.899,y=-1244.387,z=5.624},
	{chair={h=3.0286,m="0x10F529429AAF74C7",x=-960.099,y=-1247.989,z=4.688},h=2.9413,kind="customer",look=1,x=-960.189,y=-1248.196,z=4.828},
	{chair={h=3.3149,m="0x10F529429AAF74C7",x=-962.641,y=-1252.952,z=4.688},h=3.2276,kind="customer",look=2,x=-962.668,y=-1253.176,z=4.828},
	{h=5.5675,kind="guard",look=1,x=-973.934,y=-1249.349,z=5.624},
	{h=5.495,kind="guard",look=2,x=-964.818,y=-1252.082,z=5.625},
	{h=4.458,kind="guard",look=3,x=-956.305,y=-1247.216,z=5.63},
	{h=4.0076,kind="guard",look=4,x=-953.788,y=-1241.436,z=5.627},
	{h=4.99,kind="guard",look=1,x=-974.55,y=-1237.422,z=5.624},
	{h=4.2592,kind="guard",look=2,x=-971.141,y=-1226.173,z=9.624},
	{h=2.9546,kind="guard",look=3,x=-960.233,y=-1233.894,z=9.625},
	{h=4.2226,kind="guard",look=4,x=-976.528,y=-1245.449,z=9.624},
	{h=5.9385,kind="guard",look=1,x=-978.414,y=-1247.585,z=13.624},
	{h=3.8341,kind="guard",look=2,x=-969.157,y=-1230.875,z=13.624},
	{h=1.0076,kind="office",look=1,route={{x=-957.689,y=-1254.266,z=9.624},{x=-956.515,y=-1250.93,z=9.624},{x=-958.363,y=-1248.668,z=9.624},{x=-962.553,y=-1252.094,z=9.624},{x=-968.722,y=-1250.11,z=9.625},{x=-969.669,y=-1254.462,z=9.624}},x=-954.959,y=-1255.156,z=9.624},
	{h=4.7854,kind="office",look=2,route={{x=-949.049,y=-1240.775,z=9.624},{x=-944.961,y=-1242.691,z=9.484},{x=-946.008,y=-1245.645,z=9.817},{x=-947.345,y=-1249.06,z=9.508},{x=-948.748,y=-1251.907,z=9.462},{x=-952.386,y=-1251.011,z=9.551},{x=-955.47,y=-1249.902,z=9.624},{x=-958.358,y=-1248.419,z=9.624},{x=-957.329,y=-1245.284,z=9.624},{x=-955.743,y=-1240.242,z=9.626},{x=-951.507,y=-1239.568,z=9.624}},x=-949.89,y=-1239.466,z=9.624},
	{h=4.3499,kind="office",look=3,x=-976.277,y=-1225.891,z=9.624},
	{h=6.0537,kind="office",look=4,route={{x=-967.018,y=-1253.655,z=13.624},{x=-966.031,y=-1250.859,z=13.624},{x=-962.548,y=-1251.94,z=13.624},{x=-960.147,y=-1253.535,z=13.786},{x=-955.739,y=-1254.742,z=13.624},{x=-954.559,y=-1254.361,z=13.624}},x=-968.801,y=-1256.066,z=13.624},
	{h=4.2607,kind="office",look=1,route={{x=-969.524,y=-1252.156,z=13.624},{x=-966.369,y=-1253.152,z=13.625},{x=-966.55,y=-1250.939,z=13.624},{x=-969.293,y=-1249.291,z=13.624},{x=-974.325,y=-1247.492,z=13.618},{x=-977.436,y=-1244.876,z=13.623},{x=-975.498,y=-1240.039,z=13.624},{x=-973.205,y=-1233.639,z=13.624},{x=-971.089,y=-1228.356,z=13.625},{x=-970.857,y=-1226.866,z=13.624},{x=-973.209,y=-1226.299,z=13.624},{x=-976.704,y=-1226.375,z=13.603}},x=-972.366,y=-1251.402,z=13.624},
	{act="stand_guard_rifle",h=4.5134,kind="guard",look=1,x=-959.999,y=-1250.014,z=48.689},
	{act="stand_guard_rifle",h=1.3348,kind="guard",look=2,x=-968.319,y=-1247.964,z=48.721},
	{h=5.9993,kind="patrol",look=1,route={{x=-957.32,y=-1233.828,z=48.693},{x=-956.65,y=-1237.923,z=48.693},{x=-957.891,y=-1244.538,z=48.693},{x=-960.246,y=-1248.607,z=48.694},{x=-964.751,y=-1248.576,z=48.669},{x=-968.946,y=-1250.498,z=48.715},{x=-965.099,y=-1252.965,z=47.536},{x=-961.861,y=-1254.52,z=45.493},{x=-963.691,y=-1258.419,z=45.513},{x=-968.272,y=-1255.798,z=45.516},{x=-973.434,y=-1254.301,z=45.509},{x=-977.917,y=-1251.752,z=45.538},{x=-976.976,y=-1246.683,z=45.525},{x=-973.749,y=-1245.769,z=45.528},{x=-970.817,y=-1242.672,z=45.514},{x=-970.664,y=-1238.426,z=45.53}},x=-959.815,y=-1232.526,z=48.693},
	{h=3.4756,kind="patrol",look=6,route={{x=-982.762,y=-1243.338,z=5.623},{x=-983.51,y=-1246.894,z=5.623},{x=-984.549,y=-1250.204,z=5.611},{x=-985.101,y=-1251.925,z=5.612},{x=-988.852,y=-1250.548,z=5.623},{x=-985.992,y=-1251.618,z=5.623},{x=-986.823,y=-1255.259,z=5.589},{x=-985.726,y=-1256.775,z=5.623},{x=-980.877,y=-1258.558,z=5.624},{x=-976.838,y=-1259.824,z=5.625},{x=-972.036,y=-1261.566,z=5.625},{x=-967.216,y=-1263.462,z=5.626},{x=-962.455,y=-1265.28,z=5.62},{x=-964.596,y=-1263.803,z=5.623},{x=-969.244,y=-1262.056,z=5.625},{x=-974.331,y=-1260.092,z=5.625},{x=-979.049,y=-1258.28,z=5.623},{x=-984.394,y=-1256.986,z=5.625},{x=-985.31,y=-1252.566,z=5.624},{x=-983.835,y=-1248.185,z=5.625},{x=-982.206,y=-1243.957,z=5.623},{x=-984.027,y=-1240.044,z=5.612}},x=-984.601,y=-1240.068,z=5.623},
	{chair={h=5.2348,m="0x9C964090313290C2",x=-971.764,y=-1239.972,z=-1.118},h=5.0602,kind="guard",look=1,x=-971.741,y=-1239.902,z=-0.998},
	{act="stand_guard_rifle",h=0.5823,kind="guard",look=6,x=-965.876,y=-1243.675,z=-0.176},
	{act="stand_guard_rifle",h=1.9084,kind="guard",look=6,x=-963.667,y=-1237.603,z=-0.176},
	{act="lean_wall_back_cellphone",h=0.4742,kind="guard",look=4,x=-959.57,y=-1226.119,z=-1.13},
	{act="stand_guard_rifle",h=5.2517,kind="guard",look=5,x=-966.937,y=-1235.057,z=-0.176},
	{h=1.908,kind="guard",look=2,x=-967.798,y=-1231.052,z=-0.179},
	{act="stand_guard_rifle",h=5.2312,kind="guard",look=5,x=-974.11,y=-1253.626,z=-0.179}
} }
SLOW.BUILT.heist_rooms = {
	{kind="public",pts={{x=-945.37,y=-1254.84},{x=-945.43,y=-1254.87},{x=-949.55,y=-1256.44},{x=-951.24,y=-1255.83},{x=-961,y=-1258.96},{x=-966.33,y=-1257.02},{x=-980.52,y=-1251.3},{x=-981.2,y=-1247.02},{x=-979.5,y=-1242.48},{x=-974.94,y=-1229.87},{x=-973.27,y=-1225.31},{x=-969.94,y=-1222.27},{x=-963.51,y=-1225.16},{x=-960.36,y=-1217.23},{x=-954.33,y=-1219.63},{x=-956.64,y=-1227.64},{x=-950.31,y=-1229.58},{x=-951.47,y=-1232.9},{x=-954.33,y=-1240.15},{x=-948.95,y=-1242.98},{x=-947,y=-1240.44},{x=-940.68,y=-1242.51}},z=4.904},
	{kind="staff",pts={{x=-982.51,y=-1239.75},{x=-982.82,y=-1239.85},{x=-982.75,y=-1241.09},{x=-980.02,y=-1241.7},{x=-984.92,y=-1254.82},{x=-980.02,y=-1253.39},{x=-975.52,y=-1254.68},{x=-969.53,y=-1256.57},{x=-959.37,y=-1260.58},{x=-960.64,y=-1267.34},{x=-988.65,y=-1257.11},{x=-988.09,y=-1252.66},{x=-989.51,y=-1252.27},{x=-987.96,y=-1245.52},{x=-985.15,y=-1238.81}},z=5.623},
	{kind="public",pts={{x=-978.67,y=-1243.53},{x=-979.78,y=-1247.21},{x=-979.41,y=-1248.21},{x=-977.64,y=-1252.35},{x=-975.09,y=-1253},{x=-966.71,y=-1255.42},{x=-966.19,y=-1256.54},{x=-963.79,y=-1257.41},{x=-962.43,y=-1254.18},{x=-959.64,y=-1255.34},{x=-957.08,y=-1247.77},{x=-955.3,y=-1247.57},{x=-953.22,y=-1248.41},{x=-950.54,y=-1242.27},{x=-954.19,y=-1241.19},{x=-951.39,y=-1232.77},{x=-954.63,y=-1231.96},{x=-953.2,y=-1228.62},{x=-955.66,y=-1227.72},{x=-957.57,y=-1228.22},{x=-964.26,y=-1225.48},{x=-967.16,y=-1223.64},{x=-968.46,y=-1226.76},{x=-971.08,y=-1225.63}},z=9.624},
	{kind="staff",pts={{x=-981.3,y=-1241.99},{x=-981.19,y=-1241.68},{x=-985.46,y=-1240.36},{x=-984.01,y=-1235.69},{x=-980.38,y=-1237.23}},z=9.623},
	{kind="staff",pts={{x=-968.21,y=-1256.44},{x=-973.9,y=-1254.08},{x=-975.57,y=-1253.83},{x=-984.26,y=-1251.89},{x=-982.95,y=-1257.38},{x=-976.7,y=-1257.09},{x=-968.3,y=-1259.85},{x=-965.61,y=-1262.18},{x=-964.09,y=-1257.98}},z=10.271},
	{kind="office",pts={{x=-958.72,y=-1254.77},{x=-958.62,y=-1254.61},{x=-954.16,y=-1255.56},{x=-952.32,y=-1250.55},{x=-956.27,y=-1248.86}},z=9.624},
	{kind="office",pts={{x=-952.39,y=-1240.12},{x=-948.91,y=-1241.25},{x=-947.25,y=-1235.82},{x=-950.48,y=-1233.84}},z=9.624},
	{kind="office",pts={{x=-953.12,y=-1227.77},{x=-951.95,y=-1223.64},{x=-962.46,y=-1221.19},{x=-967.65,y=-1216.23},{x=-971.62,y=-1218.41},{x=-966.63,y=-1222.63},{x=-972.45,y=-1219.51},{x=-964.59,y=-1223.78}},z=9.624},
	{kind="office",pts={{x=-972.86,y=-1225.8},{x=-976.56,y=-1225.57},{x=-978.25,y=-1231.1},{x=-974.47,y=-1231.79}},z=9.624},
	{kind="public",pts={{x=-963.73,y=-1257.43},{x=-962.56,y=-1254.16},{x=-959.67,y=-1255.43},{x=-956.84,y=-1247.55},{x=-953.45,y=-1248.25},{x=-950.8,y=-1242.18},{x=-954,y=-1241.09},{x=-951.81,y=-1233.06},{x=-954.7,y=-1231.82},{x=-953.45,y=-1229.09},{x=-955.64,y=-1227.92},{x=-957.19,y=-1231.55},{x=-965.44,y=-1228.56},{x=-964.82,y=-1224.37},{x=-967.15,y=-1223.64},{x=-968.33,y=-1226.78},{x=-971.21,y=-1225.73},{x=-976.94,y=-1241.39},{x=-979.58,y=-1240.31},{x=-980.67,y=-1242.94},{x=-978.29,y=-1244.08},{x=-979.21,y=-1247.98},{x=-977.58,y=-1252.19},{x=-975.2,y=-1253.14},{x=-973.99,y=-1249.8},{x=-964.91,y=-1252.58},{x=-965.69,y=-1256.16}},z=13.624},
	{kind="office",pts={{x=-958.21,y=-1255.09},{x=-954.11,y=-1255.42},{x=-952.49,y=-1250.8},{x=-956.52,y=-1248.9}},z=13.624},
	{kind="office",pts={{x=-953.24,y=-1239.91},{x=-949.1,y=-1241.48},{x=-947.5,y=-1235.68},{x=-950.87,y=-1233.78}},z=13.624},
	{kind="office",pts={{x=-957.98,y=-1230.33},{x=-956.49,y=-1226.11},{x=-963.25,y=-1224.33},{x=-964.48,y=-1227.37}},z=13.624},
	{kind="office",pts={{x=-972.69,y=-1225.87},{x=-976.51,y=-1225.23},{x=-978.6,y=-1230.97},{x=-974.72,y=-1231.92}},z=13.624},
	{kind="staff",pts={{x=-980.68,y=-1240.34},{x=-980.39,y=-1237.52},{x=-984.32,y=-1236.31},{x=-985.97,y=-1240},{x=-981.18,y=-1242.07}},z=13.623},
	{kind="roof",pts={{x=-979.42,y=-1231.88},{x=-975.05,y=-1234.35},{x=-977.89,y=-1243.16},{x=-990.98,y=-1256.29},{x=-987.74,y=-1259.22},{x=-958.13,y=-1270.01},{x=-955.22,y=-1268.31},{x=-949.94,y=-1254.12},{x=-939.64,y=-1225.49},{x=-941.19,y=-1222.03},{x=-971.79,y=-1210.99},{x=-974.83,y=-1212.09},{x=-980.56,y=-1226.54},{x=-986.09,y=-1242.4},{x=-990.71,y=-1255.13}},z=45.538},
	{kind="roof",pts={{x=-969.75,y=-1251.89},{x=-959.87,y=-1256.18},{x=-951.59,y=-1233.95},{x=-966.65,y=-1228.94},{x=-974.83,y=-1249.44}},z=48.679},
	{kind="roof",pts={{x=-969.99,y=-1231.66},{x=-974.63,y=-1244.28},{x=-985.98,y=-1239.75},{x=-981.68,y=-1228.15}},z=51.618},
	{kind="staff",pts={{x=-974.03,y=-1233.6},{x=-967.39,y=-1212.77},{x=-951.25,y=-1218.46},{x=-954.62,y=-1227.75},{x=-960.03,y=-1226.31},{x=-963.89,y=-1236.16},{x=-966.04,y=-1243.84},{x=-967.68,y=-1246.46},{x=-959.45,y=-1249.29},{x=-957.93,y=-1247.95},{x=-952.45,y=-1234.93},{x=-961.74,y=-1232.08},{x=-960.69,y=-1229.32},{x=-949.59,y=-1233.73},{x=-955.12,y=-1248.39},{x=-957.13,y=-1253.73},{x=-958.98,y=-1259.02},{x=-959.97,y=-1261.19},{x=-966.49,y=-1259.08},{x=-969.48,y=-1257.15},{x=-974.59,y=-1254.45},{x=-973.39,y=-1250.01},{x=-971.71,y=-1251.03},{x=-971.29,y=-1248.01},{x=-979.3,y=-1244.61},{x=-986.54,y=-1241.1},{x=-985.18,y=-1238.47},{x=-982.13,y=-1231.13},{x=-978.49,y=-1232.1},{x=-981.27,y=-1239.25},{x=-981.99,y=-1239.99},{x=-978.77,y=-1241.83},{x=-976.44,y=-1241.35},{x=-974.28,y=-1234.19}},z=-0.229},
	{kind="vault",pts={{x=-962.19,y=-1238.39},{x=-955.66,y=-1240.59},{x=-958,y=-1247.27},{x=-964.98,y=-1244.74}},z=-0.382},
	{kind="vault",pts={{x=-970.27,y=-1256.56},{x=-974.15,y=-1254.85},{x=-975.62,y=-1258.51},{x=-971.03,y=-1259.84}},z=5.819},
	{kind="staff",pts={{x=-980.96,y=-1239.24},{x=-984.9,y=-1238.12},{x=-978.66,y=-1232.07},{x=-982.46,y=-1230.6}},z=5.62},
	{kind="server",pts={{x=-976.18,y=-1255.85},{x=-983.69,y=-1253.65},{x=-980.5,y=-1246.09},{x=-973.26,y=-1248.06}},z=-0.305},
	{kind="public",pts={{x=-962.2,y=-1235.9},{x=-965.01,y=-1234.89},{x=-964.24,y=-1233.57},{x=-962.17,y=-1234.44}},z=7.799},
	{kind="public",pts={{x=-968.81,y=-1244.95},{x=-966.43,y=-1245.8},{x=-966.61,y=-1246.93},{x=-968.27,y=-1246.17}},z=11.619}
}
SLOW.BUILT.heist_seats = {["0x10F529429AAF74C7"]={f=0.216,s=0.066,t=-0.087,u=0.14},["0x9C964090313290C2"]={f=0.055,s=-0.05,t=-0.175,u=0.12}}
SLOW.BUILT.heist_reader = {back=true,down=false,m="fob",own=false}
SLOW.BUILT.heist_lift = {grey=false,id=636500556,level=5}
SLOW.BUILT.garage_prop = {h=5.9341,id="0x1E595BE4F4838117",model="0xB2EFDA3CC04CCBD2",size_h=4.478,x=-959.277,y=-1215.243,z=-2.063}
SLOW.BUILT.heist_fix_levels = true
SLOW.BUILT.keypad_mode = "swap"
SLOW.VM_KEY, SLOW.VM_BASE = "0xBDC9610CA967B2BB", "0x084638FBEBC5B0B0"
SLOW.VM_MAX, SLOW.vm_took = 300, {} :: any
function SLOW.vm_need(s: any): number
	local n = (s.n or 10) * 5
	for _ in SLOW.vm_took[s.id] or {} do n -= 5 end
	return n
end
SLOW.vm_base, SLOW.hid_e, SLOW.hid_n, SLOW.vm_chk = {} :: any, {} :: any, {} :: any, {} :: any
function SLOW.vm_dims(): (number, number, number, number)
	local a, b = buffer.create(32), buffer.create(32)
	pcall(vise.native.call, "0x2FAB58182347222A", "u64,buf,buf->", SLOW.VM_KEY, a, b)
	local w = buffer.readf32(b, 0) - buffer.readf32(a, 0)
	local d = buffer.readf32(b, 4) - buffer.readf32(a, 4)
	local h = buffer.readf32(b, 8) - buffer.readf32(a, 8)
	local low = buffer.readf32(a, 8)
	local ok = w > 0.03 and w < 0.5 and d > 0.03 and d < 0.5 and h > 0.01 and h < 0.2 and math.abs(low) < 0.2
	if not SLOW.vm_told then
		SLOW.vm_told = true
		log_(string.format("vault money: piece size %.3f x %.3f x %.3f, lowest %.3f%s", w, d, h, low, ok and "" or " - not usable, using guesses"))
	end
	if not ok then return 0.16, 0.10, 0.04, 0.0 end
	return w, d, h, low
end
SLOW.VM_FIXED = {
	{ id = 1, n = 10, x = -960.903, y = -1242.541, z = -0.319, h = 4.340 },
	{ id = 2, n = 10, x = -961.118, y = -1242.126, z = -0.319, h = 4.340 },
	{ id = 3, n = 10, x = -959.966, y = -1243.266, z = -0.319, h = 6.005 },
	{ id = 4, n = 10, x = -961.470, y = -1245.458, z = -0.294, h = 2.879 },
	{ id = 5, n = 10, x = -959.697, y = -1241.973, z = -0.319, h = 2.791 },
	{ id = 6, n = 10, x = -959.866, y = -1239.169, z = -0.282, h = 5.914 },
	{ id = 7, n = 10, x = -973.598, y = -1255.840, z = 5.677, h = 0.395 },
}
SLOW.HID_FIXED = {
	{ k = "0xD3D3CFCA17D54A6D -960.03 -1241.92 -0.12", m = "0xD3D3CFCA17D54A6D", x = -960.029, y = -1241.921, z = -0.124, ax = -959.461, ay = -1239.610, az = 0.835 },
}
function SLOW.vm_spots(): { any }
	local ok, t = SLOW.heist_data("money_spots")
	return ok and type(t) == "table" and t or table.clone(SLOW.VM_FIXED)
end
function SLOW.vm_trail(what: string): ()
	local n = 0
	for _, g in SLOW.sg or {} do n += #g end
	SLOW.vm_step = (SLOW.vm_step or 0) + 1
	pcall(vise.storage.set, "vm_trail", string.format("step %d: %s (%d pieces out)", SLOW.vm_step, what, n))
end
function SLOW.vm_wipe(ped, s: any): number
	local n = 0
	local function del(e: any): ()
		if vise.native.handle_valid(e) and nat(N.ENTITY_EXISTS, e) == true then
			if nat(N.IS_ATTACHED, e) == true then nat(N.DETACH, e, false, false) end
			nat(N.DELETE_OBJECT, buffer.fromstring(e))
			n += 1
			if n % 10 == 0 then vise.wait(0) end
		end
	end
	SLOW.vm_trail("clearing table " .. s.id)
	local mine = {}
	for i = #(SLOW.sg or {}), 1, -1 do
		if SLOW.sg[i][1].spot == s.id then mine[#mine + 1] = table.remove(SLOW.sg, i) end
	end
	for _, g in mine do for _, o in g do del(o.e) end end
	local bases = {}
	if SLOW.vm_base[s.id] then bases[1] = SLOW.vm_base[s.id] end
	for _, o in SLOW.scan_near(ped, s.x, s.y, s.z - 1.0, 0.4) do
		if "0x" .. string.upper(string.sub(o.m, 3)) == SLOW.VM_BASE and nat(N.IS_MISSION_ENT, o.e) == true then
			local mine = true
			for id, b in SLOW.vm_base do if b == o.e and id ~= s.id then mine = false end end
			if mine then bases[#bases + 1] = o.e end
		end
	end
	for _, b in bases do
		for _, o in SLOW.scan_near(ped, s.x, s.y, s.z, 1.0) do
			if "0x" .. string.upper(string.sub(o.m, 3)) == SLOW.VM_KEY and nat(N.IS_ATTACHED, o.e) == true
				and nat(N.ATTACHED_TO, o.e) == b then del(o.e) end
		end
		vise.wait(0)
		del(b)
	end
	SLOW.vm_base[s.id] = nil
	if n > 0 then vise.wait(0) end
	return n
end
function SLOW.vm_seat(s: any, pile: number, layer: number): (number, number, number, number)
	local w, d, h, low = SLOW.vm_dims()
	local turn = w < d
	local across = (turn and w or d) + (s.wide and 0.10 or 0.012)
	local deep = (turn and d or w) + (s.wide and 0.16 or 0.02)
	local n = s.n or 10
	local cols = n <= 3 and n or math.ceil(n / 2)
	local row = pile // cols
	local inrow = row == 0 and cols or n - cols
	return (pile % cols - (inrow - 1) / 2) * across, (n <= 3 and 0 or row - 0.5) * deep, 1.0 - low + layer * h, turn and 0.0 or math.pi / 2
end
function SLOW.vm_reseat(s: any): ()
	local base = SLOW.vm_base[s.id]
	if not base or not vise.native.handle_valid(base) or nat(N.ENTITY_EXISTS, base) ~= true then return end
	nat(N.SET_COORDS, base, s.x, s.y, s.z - 1.0, false, false, false, 0.0)
	nat(N.SET_ENTITY_HEADING, base, s.h)
	for _, g in SLOW.sg or {} do
		if g[1].spot == s.id then
			for _, o in g do
				if vise.native.handle_valid(o.e) and nat(N.IS_ATTACHED, o.e) == true then
					local ox, oy, oz, rz = SLOW.vm_seat(s, o.pile, o.layer)
					nat(N.ATTACH, o.e, base, 0, ox, oy, oz, 0.0, 0.0, rz, false, false, false, false, 2)
				end
			end
		end
	end
end
function SLOW.ray(ped, ax: number, ay: number, az: number, bx: number, by: number, bz: number): (any, any)
	local best, bd = nil, 1e9
	local pos = nil
	for _, flags in { 16, -1 } do
		local probe = nat(N.LOS_PROBE, ax, ay, az, bx, by, bz, flags, ped, 4)
		if type(probe) == "number" and probe ~= 0 then
			local hit, hp, hn, he = buffer.create(64), buffer.create(64), buffer.create(64), buffer.create(16)
			nat(N.SHAPE_RESULT, probe, hit, hp, hn, he, false)
			local e = buffer.tostring(he)
			if buffer.readi32(hit, 0) ~= 0 then
				local x, y, z = buffer.readf32(hp, 0), buffer.readf32(hp, 4), buffer.readf32(hp, 8)
				local d = dist(ax, ay, az, x, y, z)
				if vise.native.handle_valid(e) and d < bd then
					best, bd, pos = e, d, { x = x, y = y, z = z }
				end
			end
		end
	end
	return best, pos
end
function SLOW.model_of(e: any): string
	local m = nat(N.GET_ENTITY_MODEL, e)
	return type(m) == "string" and "0x" .. string.upper(string.sub(m, 3)) or "?"
end
SLOW.HIDE_R = 1.0
function SLOW.hide_apply(ped, p: any): ()
	pcall(vise.native.call, "0x04C3BBD9F967B74C", "v3,f32,u64,b,b->", p.x, p.y, p.z, SLOW.HIDE_R, p.m, true, false)
	local e = SLOW.ray(ped, p.ax, p.ay, p.az, p.x + (p.x - p.ax) * 0.1, p.y + (p.y - p.ay) * 0.1, p.z + (p.z - p.az) * 0.1)
	if e and SLOW.model_of(e) == p.m then
		nat(N.SET_VISIBLE, e, false)
		nat(N.SET_COLLISION, e, false, false, false)
		SLOW.hid_e[p.k] = e
	end
end
function SLOW.hide_tick(ped, x: number, y: number, z: number): ()
	for _, p in SLOW.hide_list() do
		if dist(x, y, z, p.x, p.y, p.z) < 25.0 then
			SLOW.hid_n[p.k] = (SLOW.hid_n[p.k] or 0) + 1
			if SLOW.hid_n[p.k] <= 3 or SLOW.hid_n[p.k] % 10 == 0 then SLOW.hide_apply(ped, p) end
		else
			SLOW.hid_n[p.k] = nil
		end
	end
end
function SLOW.hide_list(): { any }
	local ok, t = SLOW.heist_data("hidden_props")
	return ok and type(t) == "table" and t or table.clone(SLOW.HID_FIXED)
end
function SLOW.vm_put(ped, s: any): number
	SLOW.sg = SLOW.sg or {}
	local wiped = SLOW.vm_wipe(ped, s)
	for _, k in { SLOW.VM_KEY, SLOW.VM_BASE } do nat(N.REQ_MODEL, k, false) end
	for _ = 1, 120 do
		if nat(N.MODEL_LOADED, SLOW.VM_KEY) == true and nat(N.MODEL_LOADED, SLOW.VM_BASE) == true then break end
		vise.wait(0)
	end
	local bz = s.z - 1.0
	local base = nil
	for try = 0, 59 do
		if try % 15 == 0 then nat(N.CREATE_OBJECT, SLOW.VM_BASE, s.x, s.y, bz, false) end
		vise.wait(0)
		for _, o in SLOW.scan_near(ped, s.x, s.y, bz, 0.4) do
			if "0x" .. string.upper(string.sub(o.m, 3)) == SLOW.VM_BASE and nat(N.IS_MISSION_ENT, o.e) == true then
				local taken = false
				for _, b in SLOW.vm_base do if b == o.e then taken = true end end
				if not taken then base = o.e break end
			end
		end
		if base then break end
	end
	if not base then log_("vault money: the holder did not spawn at table " .. s.id) return 0 end
	SLOW.vm_base[s.id] = base
	nat(N.FREEZE, base, true)
	nat(N.SET_COLLISION, base, false, false, false)
	nat(N.SET_VISIBLE, base, false)
	nat(N.SET_COORDS, base, s.x, s.y, bz, false, false, false, 0.0)
	nat(N.SET_ENTITY_HEADING, base, s.h)
	local _, _, h = SLOW.vm_dims()
	local total, tries = 0, 0
	local ch, sh = math.cos(s.h), math.sin(s.h)
	local need = SLOW.vm_need(s)
	for pile = 0, (s.n or 10) - 1 do
		if SLOW.vm_took[s.id] and SLOW.vm_took[s.id][pile + 1] then continue end
		local ox, oy = SLOW.vm_seat(s, pile, 0)
		local wx, wy = s.x + ox * ch - oy * sh, s.y + ox * sh + oy * ch
		local g = {} :: { any }
		SLOW.vm_trail(string.format("table %d, pile %d", s.id, pile + 1))
		for round = 1, 6 do
			for k = #g, 4 do nat(N.CREATE_OBJECT, SLOW.VM_KEY, wx, wy, s.z + 0.05 + k * (h + 0.01), false) end
			tries += 1
			for _ = 1, 8 do
				vise.wait(0)
				for _, o in SLOW.scan_near(ped, wx, wy, s.z + 0.12, 0.45) do
					if #g < 5 and "0x" .. string.upper(string.sub(o.m, 3)) == SLOW.VM_KEY
						and nat(N.IS_MISSION_ENT, o.e) == true and nat(N.IS_ATTACHED, o.e) ~= true then
						local px, py, pz, rz = SLOW.vm_seat(s, pile, #g)
						nat(N.ATTACH, o.e, base, 0, px, py, pz, 0.0, 0.0, rz, false, false, false, false, 2)
						local t = {}
						for b = 1, 16 do t[b] = string.format("%02X", string.byte(o.e, b) or 0) end
						g[#g + 1] = { e = o.e, spot = s.id, pile = pile, layer = #g, x = wx, y = wy, z = s.z, item = SLOW.SG_ITEM.BDC9610CA967B2BB, hex = table.concat(t) }
					end
				end
				if #g >= 5 then break end
			end
			if #g >= 5 then break end
		end
		total += #g
		if #g > 0 then table.insert(SLOW.sg, g) end
	end
	vise.wait(0)
	SLOW.vm_trail("table " .. s.id .. " built")
	local extra = 0
	for _, o in SLOW.scan_near(ped, s.x, s.y, s.z, 1.0) do
		if "0x" .. string.upper(string.sub(o.m, 3)) == SLOW.VM_KEY and nat(N.IS_MISSION_ENT, o.e) == true and nat(N.IS_ATTACHED, o.e) ~= true then
			nat(N.DELETE_OBJECT, buffer.fromstring(o.e))
			extra += 1
		end
	end
	SLOW.stack_save()
	SLOW.vm_chk[s.id] = { try = SLOW.vm_chk[s.id] and SLOW.vm_chk[s.id].try or 0, built = true, need = need }
	LOGN.n = 0
	log_(string.format("vault money: table %d: %d of %d pieces ($%d), %d rounds, %d old and %d late pieces removed", s.id, total, need, total * 4000, tries, wiped, extra))
	return total
end
function SLOW.vm_check(ped, s: any): ()
	local c = SLOW.vm_chk[s.id]
	local base = SLOW.vm_base[s.id]
	local all, gone, loose, off = 0, 0, 0, 0
	local ch, sh = math.cos(s.h), math.sin(s.h)
	for _, g in SLOW.sg or {} do
		if g[1].spot == s.id then
			for _, o in g do
				all += 1
				if not vise.native.handle_valid(o.e) or nat(N.ENTITY_EXISTS, o.e) ~= true then gone += 1
				elseif nat(N.IS_ATTACHED, o.e) ~= true then loose += 1
				else
					local ox, oy, oz = SLOW.vm_seat(s, o.pile, o.layer)
					local x, y, z = nat(N.GET_ENTITY_COORDS, o.e, true)
					if type(x) ~= "number" or dist(x, y, z, s.x + ox * ch - oy * sh, s.y + ox * sh + oy * ch, s.z - 1.0 + oz) > 0.03 then off += 1 end
				end
			end
		end
	end
	if c.built then gone += math.max(0, c.need - all) end
	LOGN.n = 0
	log_(string.format("vault money: check table %d: %d pieces, %d gone, %d loose, %d out of place, holder %s", s.id, all, gone, loose, off,
		base and nat(N.ENTITY_EXISTS, base) == true and "ok" or "missing"))
	if gone + loose + off == 0 or c.try >= 3 then SLOW.vm_chk[s.id] = nil return end
	c.try += 1
	if c.try == 1 and gone + loose == 0 then
		SLOW.vm_reseat(s)
	else
		SLOW.vm_put(ped, s)
	end
	SLOW.vm_chk[s.id] = c
end
function SLOW.vm_open(s: any, x: number, y: number, z: number): boolean
	local m, V = SLOW.cards.charge, SLOW.BANG
	if s.z > 2.0 or not m or V.blown or V.t or (MAP.on and MAP.page == "money") then return true end
	return ((KIT :: any).breach or 0) > 0 and dist(x, y, z, m.x, m.y, m.z) < 9.0 or SLOW.bang_ratio() > 0.1
end
function SLOW.vm_tick(ped, x: number, y: number, z: number): ()
	if not SLOW.vm_clean then
		local okt, last = pcall(vise.storage.get, "vm_trail")
		LOGN.n = 0
		if okt and last ~= nil then log_("vault money: the last session ended at " .. tostring(last)) end
	end
	if not SLOW.vm_clean then
		SLOW.vm_clean = true
		pcall(vise.storage.set, "stack_groups", "")
		SLOW.stack_save()
		SLOW.vm_busy = true
		local n = 0
		for _, s in SLOW.vm_spots() do
			if dist(x, y, z, s.x, s.y, s.z) < 40.0 then
				local okw, w = pcall(SLOW.vm_wipe, ped, s)
				if okw and type(w) == "number" then n += w end
			end
		end
		SLOW.vm_busy = false
		LOGN.n = 0
		if n > 0 then log_(string.format("vault money: %d objects from before the reload removed", n)) end
		return
	end
	SLOW.vm_done = SLOW.vm_done or {}
	if SLOW.vm_busy then return end
	if SLOW.REST.closed then
		for _, s in SLOW.vm_spots() do
			if SLOW.vm_base[s.id] then
				SLOW.vm_busy = true
				local ok, err = pcall(SLOW.vm_wipe, ped, s)
				SLOW.stack_save()
				SLOW.vm_busy = false
				SLOW.vm_done[s.id], SLOW.vm_chk[s.id] = nil, nil
				if not ok then log_("vault money: " .. tostring(err)) end
				return
			end
		end
		return
	end
	for _, s in SLOW.vm_spots() do
		if SLOW.vm_chk[s.id] and dist(x, y, z, s.x, s.y, s.z) < 20.0 then
			SLOW.vm_busy = true
			local ok, err = pcall(SLOW.vm_check, ped, s)
			SLOW.vm_busy = false
			if not ok then SLOW.vm_chk[s.id] = nil log_("vault money: " .. tostring(err)) end
		end
	end
	for id in SLOW.vm_lost do
		SLOW.vm_lost[id] = nil
		SLOW.vm_lost_n[id] = (SLOW.vm_lost_n[id] or 0) + 1
		if SLOW.vm_lost_n[id] > 4 then continue end
		for _, s in SLOW.vm_spots() do
			if s.id == id then
				SLOW.vm_busy = true
				pcall(SLOW.vm_wipe, ped, s)
				SLOW.stack_save()
				SLOW.vm_busy = false
				SLOW.vm_done[id], SLOW.vm_chk[id] = nil, nil
			end
		end
		return
	end
	local spots = SLOW.vm_spots()
	local live, best, bd = 0, nil, 20.0
	for _, g in SLOW.sg or {} do live += #g end
	for _, s in spots do
		local here = math.abs(z - s.z) < 3.0
		if SLOW.vm_done[s.id] and not here and SLOW.vm_base[s.id] then
			SLOW.vm_busy = true
			pcall(SLOW.vm_wipe, ped, s)
			SLOW.stack_save()
			SLOW.vm_busy = false
			SLOW.vm_done[s.id], SLOW.vm_chk[s.id] = nil, nil
			LOGN.n = 0
			log_(string.format("vault money: table %d put away (other floor), $%d left on it", s.id, SLOW.vm_need(s) * 4000))
			live = 0
			for _, g in SLOW.sg or {} do live += #g end
		end
		local d = dist(x, y, z, s.x, s.y, s.z)
		if not SLOW.vm_done[s.id] and here and SLOW.vm_need(s) > 0 and d < bd and SLOW.vm_open(s, x, y, z) then best, bd = s, d end
	end
	if not best then return end
	if live + SLOW.vm_need(best) > SLOW.VM_MAX then
		if SLOW.vm_full ~= live then
			SLOW.vm_full = live
			LOGN.n = 0
			log_(string.format("vault money: table %d waits, %d pieces are out (limit %d)", best.id, live, SLOW.VM_MAX))
		end
		return
	end
	SLOW.vm_done[best.id], SLOW.vm_busy = true, true
	local ok, err = pcall(SLOW.vm_put, ped, best)
	SLOW.vm_busy = false
	if not ok then log_("vault money: " .. tostring(err)) end
end
SLOW.CARD_KIND = { s1_card = "card1", s3_card = "blank" }
SLOW.CARD_NAME = { card1 = "SECURITY CARD", card2 = "SERVER CARD", blank = "BLANK CARD", any = "BANK CARD" }
-- Does she carry the card for this role? "any" (card = "any" on a door) = one of the two access cards; the blank one opens nothing.
function SLOW.has_card(role: string): boolean
	local have = SLOW.cards.have
	if role == "any" then return have.card1 == true or have.card2 == true end
	return have[role] == true
end
SLOW.CARD_LOOKS = {
	{ "0xC6F5D49ABAC8D1E3", "ours: security", own = true },
	{ "0xECE5BC4843BE4724", "ours: blank", own = true },
	{ "0x693944BBD0878746", "ours: server", own = true },
	{ "0xEB1BF97ACEA774ED", "keycard 1" },
	{ "0xE5AAE86BEBF5BA66", "keycard 2" },
	{ "0x2921A1782E05A079", "keycard 3" },
	{ "0x4BA7699FDE475173", "keycard 4" },
	{ "0xF61024FF76764507", "keycard 5" },
	{ "0x553EF7A9DE71ED1B", "ID card" },
	{ "0x2BD6BCF9752BDF92", "bank card" },
} :: { any }
SLOW.CARD_PLAN_B = 4
function SLOW.card_look(m: any): number
	if SLOW.cards.fall[m.kind] then return SLOW.CARD_PLAN_B end
	if m.skin then for n, l in SLOW.CARD_LOOKS do if l[1] == m.skin then return n end end end
	return m.kind == "s1_card" and 1 or 2
end
SLOW.cards = { all = {}, pick = {}, swept = {}, t = 0, have = {}, open = {}, shut = {}, pos = {}, ent = {}, try = {}, list = {}, doors = {}, fall = {}, pad = {}, pad_n = {} } :: any
function SLOW.card_drop(kind: string): ()
	local C = SLOW.cards
	local e = C.ent[kind]
	C.ent[kind], C.try[kind] = nil, nil
	if e and vise.native.handle_valid(e) and nat(N.ENTITY_EXISTS, e) == true then nat(N.DELETE_OBJECT, buffer.fromstring(e)) end
end
function SLOW.card_pose(m: any, e: any): ()
	local L = SLOW.CARD_LOOKS[SLOW.card_look(m)]
	local w, d, h = SLOW.gar_size(L[1])
	if L.own then w, d, h = 0.086, 0.054, 0.001 end
	nat(N.SET_COORDS, e, m.x, m.y, m.z + 0.01, false, false, false, 0.0)
	local pitch, roll = 0.0, 0.0
	if d < w and d < h then pitch = math.pi / 2 elseif w < d and w < h then roll = math.pi / 2 end
	if m.up == true then pitch += math.pi / 2 end
	nat(N.SET_ROT, e, pitch, roll, m.h or 0.0, 2, false)
	SLOW.gar_call("0xCC3E4B57B7CE42AB", "h,f32->", e, 1.6)
end
function SLOW.big_fresh(why: string): ()
	local C = SLOW.cards
	LOGN.n = 0
	log_("big bank: back to the start, " .. why)
	SLOW.REST.wiped, SLOW.NAT.base = C.wiped == true, nil
	SLOW.NAT.got = 0
	C.have, C.open, C.shut, C.try, C.fall, C.forced, C.native_alarm = {}, {}, {}, {}, {}, {}, nil
	C.closing, C.relock, C.drive, C.started, C.switch = {}, {}, {}, {}, {}
	for kind in SLOW.CARD_KIND do SLOW.card_mix(kind) end
	for _, k in { "big_wire", "big_cctv", "big_card" } do SLOW.TRY[k] = nil end
	SLOW.try_save()
	if SLOW.NPC.react then SLOW.eye_reset(why) end
	SLOW.WIRE.hits, SLOW.WIRE.w = 0, nil
	C.alarm_cut, C.wiped = nil, nil
	SLOW.song_stop()
	SLOW.roof_alarm(false)
	SLOW.big_wiped(false)
	if SLOW.BANG.blown then C.reshut = true end
end
function SLOW.big_leave(ped, x: number, y: number, z: number): ()
	local C, b = SLOW.cards, SLOW.cards.box or SLOW.cards.charge
	if not b then return end
	local d = dist(x, y, z, b.x, b.y, b.z)
	if d > CFG.leave_radius * 2 then
		if next(C.have) ~= nil or next(C.open) ~= nil or C.alarm_cut or C.wiped or (SLOW.NAT.got or 0) > 0 or (SLOW.BANG.blown and not C.reshut) then SLOW.big_fresh("she left the bank") end
	elseif C.reshut and d < 60.0 then
		C.reshut = nil
		SLOW.bang_shut(ped)
	end
end
function SLOW.roof_alarm(cut: boolean?): ()
	local C = SLOW.cards
	local b = C.box
	if not b then return end
	for i, v in VAULTS do
		if v.door and (v.door.x - b.x) ^ 2 + (v.door.y - b.y) ^ 2 < 2500 then
			if v.pc then v.pc.r = -1 end
			if cut ~= nil and (S.alarm_off[i] == true) ~= cut then
				S.alarm_off[i] = cut or nil
				save_state()
			end
		end
	end
end
function SLOW.big_wiped(on: boolean?): ()
	local C = SLOW.cards
	local b = C.rack or C.box
	if not b or on == nil then return end
	for i, v in VAULTS do
		if v.door and (v.door.x - b.x) ^ 2 + (v.door.y - b.y) ^ 2 < 2500 and (S.footage_off[i] == true) ~= on then
			S.footage_off[i] = on or nil
			save_state()
		end
	end
end
function SLOW.roof_cut(ped, b: any): ()
	local C = SLOW.cards
	wp_drop("card")
	nat(N.SET_CURRENT_WEAPON, ped, 0xA2719263, true, 0, false, false, 0)
	nat(N.SET_COORDS, ped, b.x, b.y, b.z, false, false, false, 0.0)
	nat(N.SET_ENTITY_HEADING, ped, b.h or 0.0)
	SLOW.wire_start(ped, { x = b.x, y = b.y, z = b.z, key = "big_wire" }, function()
		C.alarm_cut = true
		SLOW.roof_alarm(true)
		LOGN.n = 0
		log_("cards: the alarm is cut on the roof")
		ACQ.tell("Alarm cut", "The vaults are silent now", false, "The alarm is cut. The vaults are silent now.")
	end)
end
function SLOW.card_read(): ()
	local C = SLOW.cards
	local ok, marks = SLOW.heist_data("heist_marks")
	C.list, C.doors, C.all = {}, {}, {}
	if not ok or type(marks) ~= "table" then return end
	local okf, fixed = SLOW.heist_data("heist_fix_levels")
	if not (okf and fixed == true) then
		local moved = nil
		for _, m in marks do
			if type(m) == "table" then
				if m.role == "card3" or m.role == "card2" then m.role = "card1"
				elseif m.role == "server" then m.role = "card2" end
				if m.kind == "s7_card" then moved = m end
			end
		end
		if moved then
			for i = #marks, 1, -1 do if type(marks[i]) == "table" and marks[i].kind == "s1_card" then table.remove(marks, i) end end
			moved.kind = "s1_card"
		end
		pcall(vise.storage.set, "heist_marks", marks)
		pcall(vise.storage.set, "heist_fix_levels", true)
		log_("cards: marks changed to the two levels")
	end
	C.office, C.box, C.rack, C.charge = nil, nil, nil, nil
	for _, m in marks do if type(m) == "table" and m.kind == "s6_charge" and type(m.x) == "number" then C.charge = m end end
	for _, m in marks do if type(m) == "table" and m.kind == "s5_server" and type(m.x) == "number" then C.rack = m end end
	for _, m in marks do if type(m) == "table" and m.kind == "s2_alarm" and type(m.x) == "number" then C.box = m end end
	if C.box and not C.fresh then
		C.fresh = true
		if not C.alarm_cut then SLOW.roof_alarm(false) end
		if not C.wiped then SLOW.big_wiped(false) end
	end
	SLOW.big_wiped(C.wiped == true and true or nil)
	SLOW.roof_alarm(C.alarm_cut == true and true or nil)
	for _, m in marks do if type(m) == "table" and m.kind == "s4_office" and type(m.x) == "number" then C.office = m end end
	for _, m in marks do
		if type(m) == "table" and type(m.x) == "number" then
			if SLOW.CARD_KIND[m.kind] and m.aim then table.insert(C.all, m)
			elseif m.kind == "door_obj" and type(m.door_id) == "string" and m.door_id ~= "0x0000000000000000" and m.door_id ~= "nil" then
				SLOW.door_mark(m)
				if SLOW.CARD_NAME[m.role or ""] then table.insert(C.doors, m) end
			end
		end
	end
	for _, m in SLOW.door_own(marks) do table.insert(C.doors, m) end
	for kind in SLOW.CARD_KIND do
		local mine, at = SLOW.card_spots(kind), nil
		for _, m in mine do if SLOW.card_key(m) == C.pick[kind] then at = m end end
		if not at and #mine > 0 then at = SLOW.card_mix(kind) end
		if at then table.insert(C.list, at) end
	end
end
function SLOW.card_key(m: any): string return string.format("%.2f %.2f %.2f", m.x, m.y, m.z) end
function SLOW.card_spots(kind: string): any
	local out = {}
	for _, m in SLOW.cards.all do if m.kind == kind then table.insert(out, m) end end
	return out
end
function SLOW.card_mix(kind: string): any
	local C = SLOW.cards
	local mine = SLOW.card_spots(kind)
	if #mine == 0 then return nil end
	local ok, last = pcall(vise.storage.get, "card_last")
	last = ok and type(last) == "table" and last or {}
	local n = math.random(#mine)
	if #mine > 1 and SLOW.card_key(mine[n]) == last[kind] then n = (n - 1 + math.random(#mine - 1)) % #mine + 1 end
	C.pick[kind] = SLOW.card_key(mine[n])
	last[kind] = C.pick[kind]
	pcall(vise.storage.set, "card_last", last)
	SLOW.card_drop(kind)
	C.swept = {}
	log_(string.format("cards: %s lies on spot %d of %d", kind, n, #mine))
	return mine[n]
end
function SLOW.card_sweep(ped, x: number, y: number, z: number): ()
	local C = SLOW.cards
	for _, m in C.all do
		local k = m.kind .. SLOW.card_key(m)
		if not C.swept[k] and SLOW.card_key(m) ~= C.pick[m.kind] and dist(x, y, z, m.x, m.y, m.z) < 25.0 then
			C.swept[k] = true
			for _, o in SLOW.scan_near(ped, m.x, m.y, m.z, 0.4) do
				local mk = "0x" .. string.upper(string.sub(o.m, 3))
				for _, l in SLOW.CARD_LOOKS do
					if mk == l[1] and o.e ~= C.ent.s1_card and o.e ~= C.ent.s3_card and nat(N.IS_MISSION_ENT, o.e) == true then nat(N.DELETE_OBJECT, buffer.fromstring(o.e)) end
				end
			end
		end
	end
end
SLOW.KEYPADS = { ["0xB7CF00AA35C2846C"] = true, ["0xA2ED78721A83F6B9"] = true }
function SLOW.keypad_find(ped, m: any): any
	for _, o in SLOW.scan_near(ped, m.x, m.y, m.z, 2.6) do
		local k = "0x" .. string.upper(string.sub(o.m, 3))
		if SLOW.KEYPADS[k] then return { e = o.e, x = o.x, y = o.y, z = o.z, m = k, how = "list" } end
	end
	for k in SLOW.KEYPADS do
		if nat(N.OBJ_EXISTS, m.x, m.y, m.z, 2.6, k, false) == true then
			local e = nat(N.CLOSEST_OBJ, m.x, m.y, m.z, 2.6, k, "0x0000000000000000", false)
			if e ~= nil and vise.native.handle_valid(e) then
				local ex, ey, ez = nat(N.GET_ENTITY_COORDS, e, true)
				if type(ex) == "number" then return { e = e, x = ex, y = ey, z = ez, m = k, how = "closest" } end
			end
		end
	end
	if m.center then return nil end -- a door added from the scan: the object list above has already told there is no reader
	local n, small, seen = 0, nil, {}
	for up = -0.1, 0.7, 0.1 do
		for deg = -72, 72, 3 do
			local a = (m.h or 0) + math.rad(deg)
			local e, hp = SLOW.ray(ped, m.x, m.y, m.z + up, m.x - math.sin(a) * 2.6, m.y + math.cos(a) * 2.6, m.z + up)
			if e and hp and not seen[e] then
				seen[e] = true
				local k = SLOW.model_of(e)
				if SLOW.KEYPADS[k] then return { e = e, x = hp.x, y = hp.y, z = hp.z, m = k, how = "ray" } end
				local w, d, h = SLOW.gar_size(k)
				local link = tostring(SLOW.gar_call("0x3BFBC0CDD9318DB2", "h->u32", e))
				LOGN.n = 0
				log_(string.format("keypad search: %s size %.2f x %.2f x %.2f, interaction %s", k, w, d, h, link))
				if not small and w < 0.4 and d < 0.4 and h < 0.4 and h > 0.05 and link ~= "0" and link ~= "nil" then
					small = { e = e, x = hp.x, y = hp.y, z = hp.z, m = k, how = "small object with a prompt" }
				end
			end
			n += 1
			if n % 20 == 0 then vise.wait(0) end
		end
	end
	return small
end
function SLOW.model_mid(k: string, x: number, y: number, z: number, h: number): (number, number, number)
	local a, b = buffer.create(32), buffer.create(32)
	pcall(vise.native.call, "0x2FAB58182347222A", "u64,buf,buf->", k, a, b)
	local cx, cy = (buffer.readf32(a, 0) + buffer.readf32(b, 0)) / 2, (buffer.readf32(a, 4) + buffer.readf32(b, 4)) / 2
	local ch, sh = math.cos(h), math.sin(h)
	return x + cx * ch - cy * sh, y + cx * sh + cy * ch, z + (buffer.readf32(a, 8) + buffer.readf32(b, 8)) / 2
end
SLOW.READER = { locked = "0x803DCCE76F73ECEB", open = "0x10ED9BF22F17747C", game = "0x90476A53C266F5D6",
	models = { inter = "0x90476A53C266F5D6", pad2 = "0xA2ED78721A83F6B9", scan = "0x489E3D779BC7EB6F", fob = "0xEDE64EC706BAE140", fob2 = "0x77D6A4F4EEF71CC2" } } :: any
function SLOW.flat_pose(e: any, key: string, p: any, out: number, back: boolean, down: boolean, lay: boolean?): string
	local a, b = buffer.create(32), buffer.create(32)
	pcall(vise.native.call, "0x2FAB58182347222A", "u64,buf,buf->", key, a, b)
	local x0, y0, z0 = buffer.readf32(a, 0), buffer.readf32(a, 4), buffer.readf32(a, 8)
	local x1, y1, z1 = buffer.readf32(b, 0), buffer.readf32(b, 4), buffer.readf32(b, 8)
	local w, d, t = x1 - x0, y1 - y0, z1 - z0
	local cx, cy, cz = (x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2
	local ox, oy = -math.sin(out), math.cos(out)
	local yaw, pitch, off, up, roll = out, 0.0, 0.0, 0.0, 0.0
	if lay == true or (lay == nil and t <= d) then
		if down then yaw = out + math.pi end
		local tipped = back == down
		pitch = tipped and -math.pi / 2 or math.pi / 2
		off = back and z1 or -z0
		up = tipped and cy or -cy
	else
		if back then yaw = out + math.pi end
		off = back and y1 or -y0
		up = down and cz or -cz
		if down then roll, cx = math.pi, -cx end
	end
	local sx, sy = math.cos(yaw), math.sin(yaw)
	nat(N.SET_COORDS, e, p.x + ox * off - sx * cx, p.y + oy * off - sy * cx, p.z + up, false, false, false, 0.0)
	nat(N.SET_ROT, e, pitch, roll, yaw % (2 * math.pi), 2, false)
	return string.format("the game's, %.2f x %.2f x %.2f m", w, d, t)
end
function SLOW.reader_look(): any
	local R = SLOW.READER
	if not R.look then
		local ok, d = SLOW.heist_data("heist_reader")
		R.look = ok and type(d) == "table" and d.m and d.m ~= "black" and d.key ~= "0x2CF70F2F0C6F5388" and { m = d.m, key = d.key, own = d.m == "own", back = d.back == true, down = d.down == true } or { m = "own", own = true, back = true, down = false }
		R.models.pick = R.look.key
		R.game = R.models[R.look.m] or R.game
	end
	return R.look
end
function SLOW.reader_pose(P: any): ()
	local L = SLOW.reader_look()
	local out = (P.h + math.pi) % (2 * math.pi)
	if P.copy_key == SLOW.READER.game then
		P.size = SLOW.flat_pose(P.copy, P.copy_key, P, out, L.back, L.down)
	else
		nat(N.SET_COORDS, P.copy, P.x, P.y, P.z, false, false, false, 0.0)
		nat(N.SET_ENTITY_HEADING, P.copy, out)
	end
end
function SLOW.reader_lights(x: number, y: number, z: number): ()
	local C = SLOW.cards
	local n = 0
	for id, P in C.pad do
		if n < 4 and P.copy and P.copy_key == SLOW.READER.game and dist(x, y, z, P.x, P.y, P.z) < 7.0 then
			n += 1
			local open = C.open[P.door or id] == true
			SLOW.gar_call("0xF206D80B2D261FB3", "v3,i32,i32,i32,f32,f32->", P.x + math.sin(P.h) * 0.1, P.y - math.cos(P.h) * 0.1, P.z + 0.03,
				open and 40 or 255, open and 255 or 30, open and 70 or 25, 0.8, 0.45)
		end
	end
end
function SLOW.keypad_show(ped, P: any, on: boolean): ()
	if not P.m then return end
	if on then
		pcall(vise.native.call, "0x8909DEC5C0C7567A", "v3,f32,u64,b->", P.ox, P.oy, P.oz, 0.6, P.m, false)
	else
		pcall(vise.native.call, "0x04C3BBD9F967B74C", "v3,f32,u64,b,b->", P.ox, P.oy, P.oz, 0.6, P.m, true, false)
	end
	for _, o in SLOW.scan_near(ped, P.ox, P.oy, P.oz, 0.5) do
		if "0x" .. string.upper(string.sub(o.m, 3)) == P.m and nat(N.IS_MISSION_ENT, o.e) ~= true then
			nat(N.SET_VISIBLE, o.e, on)
			nat(N.SET_COLLISION, o.e, on, on, false)
		end
	end
end
SLOW.READER.was = { "0x2CF70F2F0C6F5388", "0x74651292C6D905C3", "0xAF1C624C4834319E", "0x5F30E9013E4F3A27" }
function SLOW.keypad_clean(ped, P: any, keep: any, old: any): ()
	local R = SLOW.READER
	local n, tell = 0, ""
	for _ = 1, 4 do
		local more = false
		for _, o in SLOW.scan_near(ped, P.x, P.y, P.z, 0.6) do
			local k = "0x" .. string.upper(string.sub(o.m, 3))
			local ours = k == R.locked or k == R.open
			for _, m in R.models do if k == m then ours = true end end
			for _, m in R.was do if k == m then ours = true end end
			for _, Q in SLOW.cards.pad do if Q.copy == o.e then ours = false end end
			if not ours or o.e == keep or o.e == old then continue end
			local mis = nat(N.IS_MISSION_ENT, o.e) == true
			local mx, my, mz = SLOW.model_mid(k, o.x, o.y, o.z, tonumber(nat(N.GET_ENTITY_HEADING, o.e)) or 0.0)
			local d = math.min(dist(mx, my, mz, P.x, P.y, P.z), dist(o.x, o.y, o.z, P.x, P.y, P.z))
			if not mis and (d > 0.09 or k == P.m) then continue end
			if not mis then pcall(vise.native.call, "ENTITY::SET_ENTITY_AS_MISSION_ENTITY", "h,b,b->", o.e, true, true) end
			nat(N.DELETE_OBJECT, buffer.fromstring(o.e))
			if vise.native.handle_valid(o.e) and nat(N.ENTITY_EXISTS, o.e) == true then
				nat(N.SET_VISIBLE, o.e, false)
				nat(N.SET_COLLISION, o.e, false, false, false)
			else
				more = true
			end
			if not (P.hid and P.hid[o.e]) then
				P.hid = P.hid or {}
				P.hid[o.e] = true
				n += 1
				tell ..= string.format(" %s%s %.2f m", k, mis and "" or " (not marked as ours)", d)
			end
		end
		if not more then break end
	end
	if n > 0 then LOGN.n = 0 log_("reader: " .. n .. " old one(s) removed:" .. tell) end
end
function SLOW.keypad_swap(ped, P: any, open: boolean): string
	local key = not SLOW.reader_look().own and SLOW.READER.game or open and SLOW.READER.open or SLOW.READER.locked
	if P.copy and not (vise.native.handle_valid(P.copy) and nat(N.ENTITY_EXISTS, P.copy) == true) then P.copy, P.copy_key = nil, nil end
	if P.copy and P.copy_key == key then
		SLOW.keypad_show(ped, P, false)
		SLOW.keypad_clean(ped, P, P.copy, nil)
		return "our reader is there"
	end
	if (P.tries or 0) >= 6 then
		if not P.copy then SLOW.keypad_show(ped, P, true) end
		return "our reader is not installed or did not spawn, the game's keypad stays"
	end
	P.tries = (P.tries or 0) + 1
	nat(N.REQ_MODEL, key, false)
	local loaded = false
	for _ = 1, 120 do
		loaded = nat(N.MODEL_LOADED, key) == true
		if loaded then break end
		vise.wait(0)
	end
	if not loaded then
		if not P.copy then SLOW.keypad_show(ped, P, true) end
		return "the model did not load, try " .. P.tries
	end
	local depth, back = 0.0, 0.0
	if not P.fixed then
		local _, dd = SLOW.gar_size(P.m)
		depth = dd
		back = math.clamp(depth / 2, 0.0, 0.05)
	end
	local x, y, z = P.x - math.sin(P.h) * back, P.y + math.cos(P.h) * back, P.z
	local old = P.copy
	local found = nil
	nat(N.CREATE_OBJECT, key, x, y, z, false)
	for _ = 1, 45 do
		vise.wait(0)
		for _, o in SLOW.scan_near(ped, x, y, z, 1.5) do
			if "0x" .. string.upper(string.sub(o.m, 3)) == key and nat(N.IS_MISSION_ENT, o.e) == true then found = o.e end
		end
		if found then break end
	end
	if not found then return "asked for, but not there yet, try " .. P.tries end
	SLOW.keypad_clean(ped, P, found, old)
	if old and old ~= found then nat(N.DELETE_OBJECT, buffer.fromstring(old)) end
	P.copy, P.copy_key, P.tries = found, key, 0
	nat(N.FREEZE, found, true)
	if key == SLOW.READER.game then
		SLOW.reader_pose({ copy = found, copy_key = key, x = x, y = y, z = z, h = P.h })
	else
		nat(N.SET_COORDS, found, x, y, z, false, false, false, 0.0)
		nat(N.SET_ENTITY_HEADING, found, (P.h + math.pi) % (2 * math.pi))
	end
	SLOW.keypad_show(ped, P, false)
	local rw, rd, rh = SLOW.gar_size(key)
	return (key == SLOW.READER.game and "the game's" or "our") .. " reader placed (" .. (open and "open" or "locked") .. string.format("), keypad depth %.3f, reader %.2f x %.2f x %.2f", depth, rw, rd, rh)
end
function SLOW.keypad_mode(): string
	local ok, v = SLOW.heist_data("keypad_mode")
	return ok and v == "off" and "off" or "swap"
end
SLOW.PAD_SLOT = { "reader", "reader2" }
function SLOW.pad_key(id: string, slot: string): string
	return slot == "reader2" and id .. "#2" or id
end
function SLOW.pad_second(ped, m: any, first: any): any
	for _, o in SLOW.scan_near(ped, m.x, m.y, m.z, 3.2) do
		local k = "0x" .. string.upper(string.sub(o.m, 3))
		if not SLOW.KEYPADS[k] or nat(N.IS_MISSION_ENT, o.e) == true then continue end
		local h = tonumber(nat(N.GET_ENTITY_HEADING, o.e)) or 0.0
		local x, y, z = SLOW.model_mid(k, o.x, o.y, o.z, h)
		if math.cos(h - first.h) > -0.7 or dist(x, y, z, first.x, first.y, first.z) > 2.2 then continue end
		local free = true
		for _, Q in SLOW.cards.pad do if dist(x, y, z, Q.x, Q.y, Q.z) < 0.2 then free = false end end
		if free then return { m = k, x = x, y = y, z = z, ox = o.x, oy = o.y, oz = o.z, h = h, how = "other side" } end
	end
	return nil
end
function SLOW.keypad_tick(ped, m: any, near: number): ()
	for _, slot in SLOW.PAD_SLOT do SLOW.keypad_side(ped, m, near, slot) end
end
function SLOW.keypad_side(ped, m: any, near: number, slot: string): ()
	local C = SLOW.cards
	local id = m.door_id
	local key = SLOW.pad_key(id, slot)
	local P = C.pad[key]
	if not P and m[slot] then
		local R = m[slot]
		P = { fixed = true, m = R.m, x = R.x, y = R.y, z = R.z, ox = R.ox, oy = R.oy, oz = R.oz, h = (R.h + math.pi) % (2 * math.pi), door = id, slot = slot }
		C.pad[key] = P
	end
	if not P then
		if near > 12.0 then C.pad_n[key] = 0 return end
		if near > 4.0 or (C.pad_n[key] or 0) >= 2 then return end
		local first = C.pad[id]
		if slot == "reader2" and not first then return end
		C.pad_n[key] = (C.pad_n[key] or 0) + 1
		if slot == "reader2" then
			P = SLOW.pad_second(ped, m, first)
			if not P then return end
			LOGN.n = 0
		else
			P = SLOW.keypad_find(ped, m)
			LOGN.n = 0
			if not P then log_("keypad: none next to " .. SLOW.door_name(id)) return end
			local ex, ey, ez = nat(N.GET_ENTITY_COORDS, P.e, true)
			P.ox, P.oy, P.oz = tonumber(ex) or P.x, tonumber(ey) or P.y, tonumber(ez) or P.z
			P.h = tonumber(nat(N.GET_ENTITY_HEADING, P.e)) or 0.0
			P.x, P.y, P.z = SLOW.model_mid(P.m, P.ox, P.oy, P.oz, P.h)
			P.e = nil
			for _, Q in C.pad do if dist(P.x, P.y, P.z, Q.x, Q.y, Q.z) < 0.2 then return end end
		end
		P.door, P.slot = id, slot
		C.pad[key] = P
		log_(string.format("keypad: %s next to %s (%s), origin %.2f, %.2f, %.2f heading %.2f, middle %.2f, %.2f, %.2f", P.m, SLOW.door_name(id), P.how,
			P.ox, P.oy, P.oz, P.h, P.x, P.y, P.z))
	end
	if near > 20.0 then return end
	local say
	if P.fixed or SLOW.keypad_mode() == "swap" then
		say = SLOW.keypad_swap(ped, P, C.open[id] == true)
	else
		say = "the game's own"
	end
	P.n = (P.n or 0) + 1
	if say ~= P.say and P.n < 40 then
		P.say = say
		LOGN.n = 0
		log_("keypad at " .. SLOW.door_name(key) .. ": " .. say)
	end
end
function SLOW.card_spawn(ped, m: any): ()
	local C = SLOW.cards
	local key = SLOW.CARD_LOOKS[SLOW.card_look(m)][1]
	C.try[m.kind] = (C.try[m.kind] or 0) + 1
	-- Our custom card models only exist when the card archive is installed. After one failed load, skip the
	-- 90-frame wait for them for the rest of the session and go straight to the game's keycard.
	local own_skip = SLOW.CARD_LOOKS[SLOW.card_look(m)].own and SLOW.CARD_OWN_MISSING == true
	if not own_skip then
		nat(N.REQ_MODEL, key, false)
		for _ = 1, 90 do
			if nat(N.MODEL_LOADED, key) == true then break end
			vise.wait(0)
		end
	end
	if SLOW.CARD_LOOKS[SLOW.card_look(m)].own and (own_skip or nat(N.MODEL_LOADED, key) ~= true) then
		SLOW.CARD_OWN_MISSING = true
		LOGN.n = 0
		log_("cards: our own model for " .. m.kind .. " did not load, using the game's keycard")
		C.fall[m.kind] = true
		key = SLOW.CARD_LOOKS[SLOW.CARD_PLAN_B][1]
		nat(N.REQ_MODEL, key, false)
		for _ = 1, 90 do
			if nat(N.MODEL_LOADED, key) == true then break end
			vise.wait(0)
		end
	end
	local w, d, h = SLOW.gar_size(key)
	local function find(): any
		for _, o in SLOW.scan_near(ped, m.x, m.y, m.z, 0.6) do
			if "0x" .. string.upper(string.sub(o.m, 3)) == key and nat(N.IS_MISSION_ENT, o.e) == true then return o.e end
		end
		return nil
	end
	for _, o in SLOW.scan_near(ped, m.x, m.y, m.z, 0.6) do
		local k = "0x" .. string.upper(string.sub(o.m, 3))
		for _, l in SLOW.CARD_LOOKS do
			if k == l[1] and k ~= key and nat(N.IS_MISSION_ENT, o.e) == true then nat(N.DELETE_OBJECT, buffer.fromstring(o.e)) end
		end
	end
	local e = find()
	local made, loaded_now = nil, nat(N.MODEL_LOADED, key) == true
	if not e then
		made = nat(N.CREATE_OBJECT, key, m.x, m.y, m.z + 0.02, false)
		-- The create call only queues the object: look for it for a moment.
		local waited = 0
		for f = 1, 30 do
			vise.wait(0)
			waited = f
			e = find()
			if e then break end
		end
		if e then LOGN.n = 0 log_(string.format("cards: %s appeared after %d frames", m.kind, waited)) end
	end
	if not e then
		-- Why a card is missing: was the model loaded, did the create call answer 1, and what does the scan see there?
		local near = SLOW.scan_near(ped, m.x, m.y, m.z, 1.5)
		LOGN.n = 0
		log_(string.format("cards: %s not found after create: model %s loaded %s, create answered %s, %d object(s) within 1.5 m", m.kind,
			key, tostring(loaded_now), tostring(made), #near))
	end
	if e then
		C.ent[m.kind] = e
		nat(N.FREEZE, e, true)
		nat(N.SET_COLLISION, e, false, false, false)
		SLOW.card_pose(m, e)
	end
	LOGN.n = 0
	log_(string.format("cards: %s (%s) at %.2f, %.2f, %.2f: %s, size %.3f x %.3f x %.3f", m.kind, SLOW.CARD_LOOKS[SLOW.card_look(m)][2], m.x, m.y, m.z, e and "there" or "did not spawn", w, d, h))
end
function SLOW.gar_call(h: string, sig: string, ...): any
	local ok, v = pcall(vise.native.call, h, sig, ...)
	return ok and v or nil
end
SLOW.DEV = { pad = nil, force = nil } :: any
SLOW.DEV_KEYS = { 0x57, 0x41, 0x53, 0x44, 0x25, 0x26, 0x27, 0x28, 0x45, 0x46, 0x51, 0x58, 0x20, 0x0D, 0x10, 0x01, 0x02 }
SLOW.DEV_PADS = { "A", "B", "X", "Y", "LB", "RB", "LS", "RS", "DPAD_UP", "DPAD_DOWN", "DPAD_LEFT", "DPAD_RIGHT" }
function SLOW.dev_tick(): ()
	local D = SLOW.DEV
	if not pad_on() then D.pad = false return end
	if D.pad == nil then D.pad = true end
	for _, b in SLOW.DEV_PADS do if pad_down(b) then D.pad = true return end end
	for _, a in { "LX", "LY", "RX", "RY", "LT", "RT" } do if math.abs(pad_axis(a)) > 0.4 then D.pad = true return end end
	for _, k in SLOW.DEV_KEYS do if vise.input.is_key_down(k) == true then D.pad = false return end end
end
function SLOW.dev_kind(): string
	local D = SLOW.DEV
	if D.force then return D.force end
	if not D.pad then return "key" end
	local ok, t = pcall((vise.input :: any).pad_type)
	return ok and (t == "dualsense" or t == "dualshock") and "ps" or "pad"
end
function SLOW.nav(G: any, dt: number, every: number): (boolean, boolean, boolean, boolean)
	G.hold = G.hold or {}
	local lx, ly = pad_axis("LX"), pad_axis("LY")
	local function go(n: string, vk1: number, vk2: number, b: string, stick: boolean): boolean
		if not (vise.input.is_key_down(vk1) == true or vise.input.is_key_down(vk2) == true or pad_down(b) or stick) then
			G.hold[n] = nil
			return false
		end
		if not G.hold[n] then G.hold[n] = 0.28 return true end
		G.hold[n] -= dt
		if G.hold[n] <= 0 then G.hold[n] = every return true end
		return false
	end
	local side = math.abs(lx) > math.abs(ly)
	return go("u", 0x57, 0x26, "DPAD_UP", ly > 0.55 and not side), go("d", 0x53, 0x28, "DPAD_DOWN", ly < -0.55 and not side),
		go("l", 0x41, 0x25, "DPAD_LEFT", lx < -0.55 and side), go("r", 0x44, 0x27, "DPAD_RIGHT", lx > 0.55 and side)
end
function SLOW.button(Draw: any, kind: string, item: any, x: number?, y: number, h: number): number
	local DARK, FACE = { 28, 28, 33, 1 }, { 244, 246, 248, 1 }
	if kind == "key" then
		local size = h * 0.42 / 0.7
		local w = math.max(h, (Draw.measure and Draw.measure(item.key, size, "heavy") or #item.key * size * 0.55) + h * 0.7)
		if x then
			Draw.rect(x, y, w, h, FACE)
			Draw.rect(x, y + h - 3, w, 3, { 160, 168, 178, 1 })
			Draw.text(item.key, x + w / 2, y + h * 0.27, { size = size, face = "heavy", capline = true, align = "center", color = DARK })
		end
		return w
	end
	if not x then return h end
	local cx, cy = math.floor(x + h / 2), math.floor(y + h / 2)
	if item.pad == "DPAD" then
		local a = math.floor(h * 0.17)
		Draw.rect(cx - a, y, a * 2, h, FACE)
		Draw.rect(x, cy - a, h, a * 2, FACE)
		return h
	end
	if kind == "pad" then
		Draw.icon("btn_" .. string.lower(item.pad), x, y, h, h, { 255, 255, 255, 1 })
		return h
	end
	Draw.shape("circle", x, y, h, h, { 58, 62, 72, 1 })
	local r, t = math.floor(h * 0.24), 3
	if item.pad == "A" then
		for i = -4, 4 do
			local o = math.floor(i * r / 4 + 0.5)
			Draw.rect(cx + o - 1, cy + o - 1, t, t, { 124, 178, 232, 1 })
			if i ~= 0 then Draw.rect(cx + o - 1, cy - o - 1, t, t, { 124, 178, 232, 1 }) end
		end
	elseif item.pad == "B" then
		Draw.shape("ring", cx - r - 1, cy - r - 1, r * 2 + 3, r * 2 + 3, { 240, 110, 100, 1 })
	end
	return h
end
function SLOW.hints(Draw: any, mid: number, y: number, items: any): ()
	local kind = SLOW.dev_kind()
	local h, cap = 30, 13
	local size = cap / 0.7
	local w, wide = {}, 0
	for i, it in items do
		w[i] = { SLOW.button(Draw, kind, it, nil, y, h), Draw.measure and Draw.measure(TR.t(it.text), size, "condensed") or #it.text * size * 0.5 }
		wide += w[i][1] + 10 + w[i][2] + (i < #items and 34 or 0)
	end
	local x = math.floor(mid - wide / 2)
	for i, it in items do
		SLOW.button(Draw, kind, it, x, y, h)
		x += w[i][1] + 10
		Draw.text(TR.t(it.text), x, y + (h - cap) / 2, { size = size, face = "condensed", capline = true, align = "left", color = { 240, 244, 248, 1 } })
		x += w[i][2] + 34
	end
end
function SLOW.gun_away(ped): ()
	local gun = nat(N.GET_SELECTED_WEAPON, ped)
	SLOW.game_gun = type(gun) == "number" and gun ~= 0 and gun ~= 0xA2719263 and gun or nil
end
function SLOW.gun_back(ped): ()
	if SLOW.game_gun then nat(N.SET_CURRENT_WEAPON, ped, SLOW.game_gun, true, 0, false, false, 0) end
	SLOW.game_gun = nil
end
SLOW.TRY = {} :: any
do
	local ok, d = pcall(vise.storage.get, "mg_tries")
	if ok and type(d) == "table" then
		for k, e in d do if type(k) == "string" and type(e) == "table" and type(e.n) == "number" and type(e.x) == "number" then SLOW.TRY[k] = e end end
	end
end
function SLOW.try_save(): () pcall(vise.storage.set, "mg_tries", SLOW.TRY) end
function SLOW.try_at(at: any): any
	if not at.key then at.key = "test" SLOW.TRY.test = nil end
	local e = SLOW.TRY[at.key]
	if not e then e = { n = 0, x = at.x, y = at.y, z = at.z } SLOW.TRY[at.key] = e end
	return e
end
function SLOW.try_lost(at: any): number
	local e = SLOW.try_at(at)
	e.n += 1
	e.left = nil
	if at.key == "test" and e.n >= 3 then SLOW.TRY.test = nil return 3 end
	SLOW.try_save()
	return e.n
end
function SLOW.try_won(at: any): () SLOW.TRY[at.key] = nil SLOW.try_save() end
function SLOW.try_left(at: any, left: number): ()
	SLOW.try_at(at).left = math.max(left, 3.0)
	SLOW.try_save()
end
function SLOW.try_locked(key: string): boolean
	local e = SLOW.TRY[key]
	return e ~= nil and e.n >= 3
end
function SLOW.try_far(x: number, y: number, z: number): ()
	for k, e in table.clone(SLOW.TRY) do
		if dist(x, y, z, e.x, e.y, e.z) > CFG.leave_radius * 2 then
			if e.n >= 3 then log_("minigame " .. k .. ": unlocked again, you left the bank") end
			SLOW.TRY[k] = nil
			SLOW.try_save()
		end
	end
end
SLOW.CODE = { on = false, lost = 0, cols = 8, rows = 6, time = 60.0 } :: any
function SLOW.code_pair(not_these: any): number
	for _ = 1, 50 do
		local v = math.random(0, 99)
		local ok = true
		for _, c in not_these do if c == v then ok = false end end
		if ok then return v end
	end
	return 0
end
function SLOW.code_free(): number
	local G = SLOW.CODE
	for _ = 1, 200 do
		local i = math.random(#G.cell)
		if not G.part[i] and i ~= G.at_i then return i end
	end
	return 1
end
function SLOW.code_new(): ()
	local G = SLOW.CODE
	G.code, G.got, G.cell, G.part, G.new, G.life = {}, {}, {}, {}, {}, {}
	for i = 1, 4 do G.code[i] = SLOW.code_pair(G.code) end
	for i = 1, G.cols * G.rows do G.cell[i], G.new[i] = SLOW.code_pair(G.code), 0.0 end
	G.at_i = (math.floor(G.rows / 2) - 1) * G.cols + math.floor(G.cols / 2)
	for k = 1, 4 do
		local i = SLOW.code_free()
		G.cell[i], G.part[i], G.life[k] = G.code[k], k, 3.0 + k * 0.9
	end
	G.left, G.mix, G.state, G.t, G.bad = G.time, 0.5, "play", 0.0, 0.0
end
function SLOW.code_start(ped, at: any, done: any, fail: any?): ()
	local G = SLOW.CODE
	SLOW.code_new()
	G.fail, G.alarm = fail, nil
	local e = SLOW.try_at(at)
	G.lost, G.left = e.n, e.left or G.time
	SLOW.gun_away(ped)
	G.on, G.at, G.done, G.posed, G.wait, G.hold = true, at, done, false, 0.25, {}
	nat(N.SET_CURRENT_WEAPON, ped, 0xA2719263, true, 0, false, false, 0)
	nat(N.REQ_ANIM_DICT, j32(SLOW.POSE))
	log_("code game: started, rounds lost so far: " .. G.lost)
end
function SLOW.code_stop(ped): ()
	local G = SLOW.CODE
	if not G.on then return end
	G.on = false
	if G.state == "play" then SLOW.try_left(G.at, G.left) end
	if G.posed then
		nat(N.STOP_ANIM_TASK, ped, j32(SLOW.POSE), j32("base"), ANIM_BLEND)
		nat(N.CLEAR_TASKS, ped, false, false)
	end
	G.posed = false
	SLOW.gun_back(ped)
end
function SLOW.code_press(): ()
	local G = SLOW.CODE
	local k = G.part[G.at_i]
	if k and not G.got[k] then
		G.got[k] = G.at_i
		for i = 1, 4 do if not G.got[i] then return end end
		G.state, G.t = "win", 2.0
		LOGN.n = 0
		log_(string.format("code game: solved with %.0f s left, rounds lost before: %d", G.left, G.lost))
	elseif not k then
		G.left = math.max(0, G.left - 4)
		G.bad = 0.4
	end
end
function SLOW.code_lost(ped): ()
	local G = SLOW.CODE
	G.lost = SLOW.try_lost(G.at)
	G.state, G.t = "lost", 2.4
	LOGN.n = 0
	log_("code game: round lost, " .. G.lost .. " of 3")
	if G.lost < 3 then return end
	G.alarm = true
	if G.fail then G.fail() return end
	do
		nat(N.SET_WANTED, ped, CFG.wanted_on_alarm)
		ACQ.say("Alarm", "Too many failed tries", true)
	end
end
function SLOW.code_field(dt: number): ()
	local G = SLOW.CODE
	for i = 1, #G.new do G.new[i] = math.max(0, G.new[i] - dt) end
	G.mix -= dt
	if G.mix <= 0 then
		G.mix = 0.45
		for _ = 1, 9 do
			local i = SLOW.code_free()
			G.cell[i], G.new[i] = SLOW.code_pair(G.code), 0.25
		end
	end
	for k = 1, 4 do
		if not G.got[k] then
			G.life[k] -= dt
			if G.life[k] <= 0 then
				G.life[k] = 4.5 + math.random() * 1.5
				for i, w in G.part do
					if w == k then
						G.part[i] = nil
						G.cell[i], G.new[i] = SLOW.code_pair(G.code), 0.25
						break
					end
				end
				local i = SLOW.code_free()
				G.cell[i], G.part[i], G.new[i] = G.code[k], k, 0.25
			end
		end
	end
end
function SLOW.code_tick(ped, x: number, y: number, z: number, dt: number): ()
	local G = SLOW.CODE
	if not G.on then return end
	UI_KEEP.t = math.max(UI_KEEP.t, 1.0)
	if MAP.on or math.abs(x - G.at.x) + math.abs(y - G.at.y) > 2.5 or math.abs(z - G.at.z) > 2.0 then SLOW.code_stop(ped) return end
	if not G.posed and nat(N.ANIM_DICT_LOADED, j32(SLOW.POSE)) == true then
		G.posed = true
		nat(N.PLAY_SCRIPTED_ANIM, ped, anim_params(j32(SLOW.POSE), j32("base"), { name = "loop", dur = -1, flags = 1 }))
	end
	for _, c in { "INPUT_PHONE", "INPUT_ATTACK", "INPUT_AIM", "INPUT_JUMP", "INPUT_ENTER", "INPUT_RELOAD", "INPUT_COVER", "INPUT_SELECT_WEAPON" } do
		SLOW.gar_call("0xF863094301664992", "i32,u32,b->", 0, j32(c), true)
	end
	if G.wait > 0 then G.wait -= dt return end
	if G.state ~= "play" then
		G.t -= dt
		if G.t > 0 then return end
		if G.state == "win" then
			local done = G.done
			SLOW.code_stop(ped)
			SLOW.try_won(G.at)
			if done then done() end
		elseif G.alarm then
			G.alarm = nil
			SLOW.code_stop(ped)
		else
			SLOW.code_new()
		end
		return
	end
	local function kp(k: string, b: string?): boolean return vise.input.just_pressed(k) == true or (b ~= nil and pad_just(b)) end
	if kp("X", "B") then SLOW.code_stop(ped) return end
	G.bad = math.max(0, G.bad - dt)
	SLOW.code_field(dt)
	local c, r = (G.at_i - 1) % G.cols, math.floor((G.at_i - 1) / G.cols)
	local up, down, left, right = SLOW.nav(G, dt, 0.08)
	if left then c = (c - 1) % G.cols end
	if right then c = (c + 1) % G.cols end
	if up then r = (r - 1) % G.rows end
	if down then r = (r + 1) % G.rows end
	G.at_i = r * G.cols + c + 1
	if kp("ENTER", "A") or kp("SPACE") then SLOW.code_press() end
	if G.state ~= "play" then return end
	G.left -= dt
	if G.left <= 0 then G.left = 0 SLOW.code_lost(ped) end
end
function SLOW.code_draw(Draw: any): ()
	local G = SLOW.CODE
	if not G.on or not G.code then return end
	local W, H = 760, 640
	local x0, y0 = Draw.width() / 2 - W / 2, 1080 / 2 - H / 2
	local GREEN, INK, DIM, RED = { 46, 160, 84, 1 }, { 240, 244, 248, 1 }, { 120, 134, 150, 1 }, { 206, 58, 54, 1 }
	local LINE = { 90, 200, 210, 1 }
	local function text(str: string, x: number, y: number, size: number, col: any, align: string?, face: string?): ()
		Draw.text(TR.t(str), x, y, { size = size / 0.7, face = face or "condensed", capline = true, color = col, align = align or "left" })
	end
	Draw.rect(x0, y0, W, H, { 9, 14, 22, 0.94 })
	Draw.rect(x0, y0, W, 4, LINE)
	text("FIND THE CODE", x0 + 40, y0 + 30, 20, INK)
	for i = 1, 3 do Draw.rect(x0 + W - 40 - (4 - i) * 34 + 8, y0 + 36, 26, 8, (G.alarm or i <= G.lost) and RED or { 62, 68, 80, 1 }) end
	for k = 1, 4 do
		local bx = x0 + W / 2 - 230 + (k - 1) * 120
		Draw.rect(bx, y0 + 76, 100, 62, G.got[k] and GREEN or { 30, 42, 58, 1 })
		text(string.format("%02d", G.code[k]), bx + 50, y0 + 93, 28, INK, "center", "heavy")
	end
	local p = math.clamp(G.left / G.time, 0, 1)
	Draw.rect(x0 + 40, y0 + 156, W - 80, 8, { 36, 44, 56, 1 })
	if p > 0 then Draw.rect(x0 + 40, y0 + 156, (W - 80) * p, 8, (G.bad > 0 or p < 0.25) and RED or LINE) end
	if G.state ~= "play" then
		local win = G.state == "win"
		text(win and "ACCESS GRANTED" or G.alarm and "SYSTEM LOCKED" or "TOO SLOW", x0 + W / 2, y0 + 340, 34, win and { 90, 220, 130, 1 } or RED, "center")
		if not win and not G.alarm then text("NEW CODE COMING", x0 + W / 2, y0 + 396, 14, DIM, "center") end
		return
	end
	local cw, ch = 85, 58
	for i, v in G.cell do
		local c, r = (i - 1) % G.cols, math.floor((i - 1) / G.cols)
		local cx, cy = x0 + 40 + c * cw, y0 + 190 + r * ch
		local k = G.part[i]
		local locked = k and G.got[k] == i
		if locked then Draw.rect(cx + 4, cy + 4, cw - 8, ch - 8, GREEN) end
		if i == G.at_i then
			local col = G.bad > 0 and RED or INK
			Draw.rect(cx + 2, cy + 2, cw - 4, 3, col)
			Draw.rect(cx + 2, cy + ch - 5, cw - 4, 3, col)
			Draw.rect(cx + 2, cy + 2, 3, ch - 4, col)
			Draw.rect(cx + cw - 5, cy + 2, 3, ch - 4, col)
		end
		text(string.format("%02d", v), cx + cw / 2, cy + ch / 2 - 10, 20, (locked or i == G.at_i) and INK or G.new[i] > 0 and LINE or DIM, "center", "heavy")
	end
	SLOW.hints(Draw, x0 + W / 2, y0 + H - 60, { { key = "WASD", pad = "DPAD", text = "MOVE" }, { key = "ENTER", pad = "A", text = "LOCK IN" }, { key = "X", pad = "B", text = "LEAVE" } })
end
SLOW.WIRE = { on = false, hits = 0 } :: any
SLOW.WIRE_CLIP = "gameplay@interaction_prop@ambient@button_press_clerk_shutter@direct"
function SLOW.wire_new(): ()
	local G = SLOW.WIRE
	G.w, G.sel, G.flash, G.state, G.t = {}, 1, 0.0, "play", 0.0
	local ends = { 1, 2, 3, 4, 5 }
	for i = 1, 5 do
		G.w[i] = { cut = false, live = true, t = 0.6 + math.random() * 1.6, old = 0.0, to = table.remove(ends, math.random(#ends)), run = math.random() }
	end
end
function SLOW.wire_start(ped, at: any, done: any): ()
	local G = SLOW.WIRE
	if not G.w or G.state ~= "play" then SLOW.wire_new() end
	G.on, G.at, G.done, G.posed, G.wait = true, at, done, false, 0.25
	nat(N.SET_CURRENT_WEAPON, ped, 0xA2719263, true, 0, false, false, 0)
	nat(N.REQ_ANIM_DICT, j32(SLOW.WIRE_CLIP))
	local e = SLOW.try_at(at)
	G.hits = e.n
	log_("wire game: started, shocks so far: " .. G.hits)
end
function SLOW.wire_stop(ped): ()
	local G = SLOW.WIRE
	if not G.on then return end
	G.on = false
	if G.posed then
		nat(N.STOP_ANIM_TASK, ped, j32(SLOW.WIRE_CLIP), j32("base"), ANIM_BLEND)
		nat(N.CLEAR_TASKS, ped, false, false)
	end
	G.posed = false
end
function SLOW.wire_cut(ped): ()
	local G = SLOW.WIRE
	local w = G.w[G.sel]
	if w.cut then return end
	local left = 0
	if not w.live or w.old > 0 then
		w.cut = true
		for _, o in G.w do if not o.cut then left += 1 end end
		if left == 0 then
			G.state, G.t = "win", 1.6
			LOGN.n = 0
			log_("wire game: solved, shocks: " .. G.hits)
			return
		end
		for _ = 1, 5 do
			if not G.w[G.sel].cut then break end
			G.sel = G.sel % 5 + 1
		end
		return
	end
	G.hits = SLOW.try_lost(G.at)
	G.flash = 0.5
	if G.hits < 3 then return end
	G.state, G.t = "lost", 2.4
	LOGN.n = 0
	log_("wire game: third shock, the alarm goes off")
	nat(N.SET_WANTED, ped, CFG.wanted_on_alarm)
	ACQ.say("Alarm", "Wrong wire", true)
end
function SLOW.wire_tick(ped, x: number, y: number, z: number, dt: number): ()
	local G = SLOW.WIRE
	if not G.on then return end
	UI_KEEP.t = math.max(UI_KEEP.t, 1.0)
	if MAP.on or math.abs(x - G.at.x) + math.abs(y - G.at.y) > 2.5 or math.abs(z - G.at.z) > 2.0 then SLOW.wire_stop(ped) return end
	if not G.posed and nat(N.ANIM_DICT_LOADED, j32(SLOW.WIRE_CLIP)) == true then
		G.posed = true
		nat(N.PLAY_SCRIPTED_ANIM, ped, anim_params(j32(SLOW.WIRE_CLIP), j32("base"), { name = "loop", dur = -1, flags = 1 }))
	end
	for _, c in { "INPUT_PHONE", "INPUT_ATTACK", "INPUT_AIM", "INPUT_JUMP", "INPUT_ENTER", "INPUT_RELOAD", "INPUT_COVER" } do
		SLOW.gar_call("0xF863094301664992", "i32,u32,b->", 0, j32(c), true)
	end
	if G.wait > 0 then G.wait -= dt return end
	if G.state ~= "play" then
		G.t -= dt
		if G.t > 0 then return end
		local win = G.state == "win"
		local done = G.done
		SLOW.wire_stop(ped)
		G.w = nil
		if win then SLOW.try_won(G.at) end
		if win and done then done() end
		return
	end
	local cuts = 0
	for _, w in G.w do if w.cut then cuts += 1 end end
	for _, w in G.w do
		if not w.cut then
			w.t -= dt
			w.old = math.max(0, w.old - dt)
			w.run = (w.run + dt * 0.9) % 1
			if w.t <= 0 then
				w.live = not w.live
				w.old = w.live and 0.07 or 0.0
				w.t = w.live and (0.9 + math.random() * 1.2) or (1.15 - cuts * 0.1)
			end
		end
	end
	G.flash = math.max(0, G.flash - dt)
	local function kp(k: string, b: string?): boolean return vise.input.just_pressed(k) == true or (b ~= nil and pad_just(b)) end
	if kp("X", "B") then SLOW.wire_stop(ped) return end
	local up, down = SLOW.nav(G, dt, 0.16)
	if up then G.sel = (G.sel - 2) % 5 + 1 end
	if down then G.sel = G.sel % 5 + 1 end
	if G.flash <= 0 and (kp("ENTER", "A") or kp("SPACE")) then SLOW.wire_cut(ped) end
end
SLOW.WIRE_COL = { { 214, 72, 64 }, { 70, 130, 220 }, { 226, 186, 60 }, { 220, 224, 230 }, { 178, 96, 200 } }
function SLOW.wire_draw(Draw: any): ()
	local G = SLOW.WIRE
	if not G.on or not G.w then return end
	local W, H = 760, 560
	local x0, y0 = Draw.width() / 2 - W / 2, 1080 / 2 - H / 2
	local INK, GREEN, RED, OFF = { 240, 244, 248, 1 }, { 70, 220, 120, 1 }, { 226, 58, 52, 1 }, { 58, 64, 74, 1 }
	local function text(str: string, x: number, y: number, size: number, col: any, align: string?): ()
		Draw.text(TR.t(str), x, y, { size = size / 0.7, face = "condensed", capline = true, color = col, align = align or "left" })
	end
	Draw.rect(x0, y0, W, H, { 30, 33, 38, 0.96 })
	Draw.rect(x0 + 14, y0 + 14, W - 28, H - 28, { 14, 16, 20, 1 })
	if G.flash > 0 then Draw.rect(x0 + 14, y0 + 14, W - 28, H - 28, { 255, 120, 90, G.flash * 0.7 }) end
	text("CUT ON GREEN", x0 + 40, y0 + 38, 20, INK)
	for i = 1, 3 do Draw.rect(x0 + W - 40 - (4 - i) * 34 + 8, y0 + 44, 26, 8, i <= G.hits and RED or OFF) end
	if G.state ~= "play" then
		local win = G.state == "win"
		text(win and "ALARM CUT" or "ALARM TRIGGERED", x0 + W / 2, y0 + 260, 34, win and GREEN or RED, "center")
		return
	end
	local xa, xd = math.floor(x0 + 116), math.floor(x0 + W - 60)
	local function row(i: number): number return math.floor(y0 + 112 + (i - 1) * 74) end
	local order = { 3, 1, 4, 2, 5 }
	for pass = 1, 2 do
	for i, w in G.w do
		local sel = i == G.sel
		if (pass == 2) ~= sel then continue end
		local c = SLOW.WIRE_COL[i]
		local ya, yb = row(i), row(w.to) + 30
		local lane = xa + 180 + order[i] * 50
		local k = w.cut and 0.4 or sel and 1 or 0.75
		local col = { math.floor(c[1] * k), math.floor(c[2] * k), math.floor(c[3] * k), 1 }
		local th = sel and not w.cut and 12 or 8
		local top, bot = math.min(ya, yb), math.max(ya, yb)
		if w.cut then
			Draw.rect(xa, ya - th / 2, 70, th, col)
			Draw.rect(xa + 110, ya - th / 2, lane - xa - 110, th, col)
		else
			Draw.rect(xa, ya - th / 2, lane - xa, th, col)
		end
		Draw.rect(lane - th / 2, top - th / 2, th, bot - top + th, col)
		Draw.rect(lane, yb - th / 2, xd - lane, th, col)
		if w.live and not w.cut then
			local l1, l2, l3 = lane - xa, bot - top, xd - lane
			local p = w.run * (l1 + l2 + l3)
			local px, py = xa + p, ya
			if p > l1 + l2 then px, py = lane + (p - l1 - l2), yb
			elseif p > l1 then px, py = lane, ya + (yb > ya and 1 or -1) * (p - l1) end
			Draw.rect(math.floor(px) - 7, math.floor(py) - 7, 14, 14, { 255, 255, 235, 1 })
		end
		Draw.rect(xd, yb - 10, 14, 20, OFF)
		Draw.shape("circle", x0 + 62, ya - 17, 34, 34, w.cut and OFF or w.live and RED or GREEN)
		if sel then
			Draw.rect(x0 + 34, ya - 26, 5, 52, INK)
			if not w.cut then Draw.rect(xa + 88, ya - 20, 4, 40, INK) end
		end
	end
	end
	SLOW.hints(Draw, x0 + W / 2, y0 + H - 64, { { key = "W / S", pad = "DPAD", text = "WIRE" }, { key = "ENTER", pad = "A", text = "CUT" }, { key = "X", pad = "B", text = "LEAVE" } })
end
SLOW.MIR = { on = false, cols = 9, rows = 6, time = 60.0, tries = 0 } :: any
SLOW.MIR_DIR = { { 1, 0 }, { 0, 1 }, { -1, 0 }, { 0, -1 } }
function SLOW.mir_turn(d: number, m: number): number
	if m == 1 then return ({ 4, 3, 2, 1 })[d] end
	return ({ 2, 1, 4, 3 })[d]
end
function SLOW.mir_trace(): ({ any }, boolean)
	local G = SLOW.MIR
	local c, r, d = 1, G.inrow, 1
	local pts, seen = { { 0, r } }, {}
	for _ = 1, 200 do
		if c < 1 or c > G.cols or r < 1 or r > G.rows then
			pts[#pts + 1] = { c, r }
			return pts, c == G.out[1] and r == G.out[2]
		end
		local m = G.grid[(r - 1) * G.cols + c]
		if m then
			local key = ((r - 1) * G.cols + c) * 8 + d
			if seen[key] then return pts, false end
			seen[key] = true
			pts[#pts + 1] = { c, r }
			d = SLOW.mir_turn(d, m)
		end
		c, r = c + SLOW.MIR_DIR[d][1], r + SLOW.MIR_DIR[d][2]
	end
	return pts, false
end
function SLOW.mir_step(from: any, dc: number, dr: number): any
	local G = SLOW.MIR
	local best, bs = nil, 1e9
	for _, m in G.list do
		local a = (m[1] - from[1]) * dc + (m[2] - from[2]) * dr
		local b = math.abs((m[1] - from[1]) * dr) + math.abs((m[2] - from[2]) * dc)
		if a > 0 and a + b * 2.2 < bs then best, bs = m, a + b * 2.2 end
	end
	return best
end
function SLOW.mir_easy(): boolean
	local G = SLOW.MIR
	local es = {}
	for e in G.grid do es[#es + 1] = e end
	local easy = false
	for i = 1, #es do
		G.grid[es[i]] = 3 - G.grid[es[i]]
		for k = i, #es do
			if k > i then G.grid[es[k]] = 3 - G.grid[es[k]] end
			local _, hit = SLOW.mir_trace()
			if k > i then G.grid[es[k]] = 3 - G.grid[es[k]] end
			if hit then easy = true break end
		end
		G.grid[es[i]] = 3 - G.grid[es[i]]
		if easy then return true end
	end
	return false
end
function SLOW.mir_try(turns: number): boolean
	local G = SLOW.MIR
	G.inrow = math.random(1, G.rows)
	local way, grid = {}, {}
	local c, r, d = 1, G.inrow, 1
	local function id(a: number, b: number): number return (b - 1) * G.cols + a end
	for t = 1, turns do
		local go = math.random(1, 4)
		for _ = 1, go do
			if grid[id(c, r)] then return false end
			way[id(c, r)] = true
			c, r = c + SLOW.MIR_DIR[d][1], r + SLOW.MIR_DIR[d][2]
			if c < 1 or c > G.cols or r < 1 or r > G.rows then return false end
		end
		if way[id(c, r)] or grid[id(c, r)] then return false end
		local m = math.random(1, 2)
		grid[id(c, r)] = m
		d = SLOW.mir_turn(d, m)
		c, r = c + SLOW.MIR_DIR[d][1], r + SLOW.MIR_DIR[d][2]
		if t < turns and (c < 1 or c > G.cols or r < 1 or r > G.rows) then return false end
	end
	while c >= 1 and c <= G.cols and r >= 1 and r <= G.rows do
		if grid[id(c, r)] then return false end
		way[id(c, r)] = true
		c, r = c + SLOW.MIR_DIR[d][1], r + SLOW.MIR_DIR[d][2]
	end
	if c < 1 then return false end
	G.out, G.grid = { c, r }, grid
	local extra = 0
	for _ = 1, 60 do
		local e = math.random(G.cols * G.rows)
		if extra < 4 and not grid[e] and not way[e] then grid[e] = math.random(1, 2) extra += 1 end
	end
	G.list = {}
	for e in grid do G.list[#G.list + 1] = { (e - 1) % G.cols + 1, math.floor((e - 1) / G.cols) + 1 } end
	local pts, ok = SLOW.mir_trace()
	if not ok or #pts < turns + 2 then return false end
	local reach, open = { [1] = true }, { 1 }
	while #open > 0 do
		local m = G.list[table.remove(open)]
		for _, v in SLOW.MIR_DIR do
			local n = SLOW.mir_step(m, v[1], v[2])
			if n then
				local i = table.find(G.list, n)
				if i and not reach[i] then reach[i] = true open[#open + 1] = i end
			end
		end
	end
	for i in G.list do if not reach[i] then return false end end
	for _ = 1, 20 do
		local wrong = 0
		for e, m in grid do
			local n = math.random(1, 2)
			if n ~= m and not way[e] then wrong += 1 end
			grid[e] = n
		end
		local _, done = SLOW.mir_trace()
		if not done and wrong >= 3 and not SLOW.mir_easy() then return true end
	end
	return false
end
-- Puzzle generation is deliberately incremental: never spend thousands of
-- random retries inside the key-press callback / one game tick.
function SLOW.mir_new(): ()
	local G = SLOW.MIR
	G.grid, G.list, G.sel, G.out = nil, nil, nil, nil
	G.tries, G.left, G.state, G.t = 0, G.time, "loading", 0.0
end
function SLOW.mir_fallback(): ()
	local G = SLOW.MIR
	-- Guaranteed two-turn route: enter from the left at row 3, turn down at
	-- (3,3), then turn right at (3,5) and exit on row 5. Extra mirrors are
	-- distractions only; the solution path remains valid and deterministic.
	G.inrow, G.out = 3, { G.cols + 1, 5 }
	G.grid = {
		[(3 - 1) * G.cols + 3] = 2,
		[(5 - 1) * G.cols + 3] = 2,
		[(1 - 1) * G.cols + 6] = 1,
		[(2 - 1) * G.cols + 8] = 2,
		[(6 - 1) * G.cols + 2] = 1,
		[(6 - 1) * G.cols + 7] = 2,
	}
	G.list = {}
	for e in G.grid do G.list[#G.list + 1] = { (e - 1) % G.cols + 1, math.floor((e - 1) / G.cols) + 1 } end
	table.sort(G.list, function(a, b) return (a[2] - 1) * G.cols + a[1] < (b[2] - 1) * G.cols + b[1] end)
end
function SLOW.mir_start(ped, at: any, done: any): ()
	local G = SLOW.MIR
	SLOW.mir_new()
	SLOW.gun_away(ped)
	local e = SLOW.try_at(at)
	G.lost, G.left = e.n, e.left or G.time
	G.on, G.at, G.done, G.posed, G.wait = true, at, done, false, 0.25
	nat(N.SET_CURRENT_WEAPON, ped, 0xA2719263, true, 0, false, false, 0)
	nat(N.REQ_ANIM_DICT, j32(SLOW.POSE))
	log_("mirror game: started, " .. #G.list .. " mirrors")
end
function SLOW.mir_stop(ped): ()
	local G = SLOW.MIR
	if not G.on then return end
	G.on = false
	if G.state == "play" then SLOW.try_left(G.at, G.left) end
	if G.posed then
		nat(N.STOP_ANIM_TASK, ped, j32(SLOW.POSE), j32("base"), ANIM_BLEND)
		nat(N.CLEAR_TASKS, ped, false, false)
	end
	G.posed = false
	SLOW.gun_back(ped)
end
function SLOW.mir_tick(ped, x: number, y: number, z: number, dt: number): ()
	local G = SLOW.MIR
	if not G.on then return end
	UI_KEEP.t = math.max(UI_KEEP.t, 1.0)
	if MAP.on or math.abs(x - G.at.x) + math.abs(y - G.at.y) > 2.5 or math.abs(z - G.at.z) > 2.0 then SLOW.mir_stop(ped) return end
	if G.state == "loading" then
		if vise.input.just_pressed("X") == true or pad_just("B") then SLOW.mir_stop(ped) return end
		local ready = false
		-- A tiny fixed budget per frame keeps generation from blocking input,
		-- rendering, or the rest of the VISE script tick.
		for _ = 1, 2 do
			G.tries += 1
			if SLOW.mir_try(6) then ready = true break end
			if G.tries >= 48 then
				SLOW.mir_fallback()
				ready = true
				log_("mirror game: bounded generator used safe fallback")
				break
			end
		end
		if ready then
			G.sel, G.left, G.state, G.t = G.list[1], G.time, "play", 0.0
			local pts = SLOW.mir_trace()
			for _, m in G.list do if pts[2] and m[1] == pts[2][1] and m[2] == pts[2][2] then G.sel = m end end
			log_("mirror game: puzzle ready after " .. G.tries .. " bounded attempt(s)")
		end
		return
	end
	if not G.posed and nat(N.ANIM_DICT_LOADED, j32(SLOW.POSE)) == true then
		G.posed = true
		nat(N.PLAY_SCRIPTED_ANIM, ped, anim_params(j32(SLOW.POSE), j32("base"), { name = "loop", dur = -1, flags = 1 }))
	end
	for _, c in { "INPUT_PHONE", "INPUT_ATTACK", "INPUT_AIM", "INPUT_JUMP", "INPUT_ENTER", "INPUT_RELOAD", "INPUT_COVER" } do
		SLOW.gar_call("0xF863094301664992", "i32,u32,b->", 0, j32(c), true)
	end
	if G.wait > 0 then G.wait -= dt return end
	if G.state ~= "play" then
		G.t -= dt
		if G.t > 0 then return end
		local win, done = G.state == "win", G.done
		SLOW.mir_stop(ped)
		if win then SLOW.try_won(G.at) end
		if win and done then done() end
		return
	end
	local function kp(k: string, b: string?): boolean return vise.input.just_pressed(k) == true or (b ~= nil and pad_just(b)) end
	if kp("X", "B") then SLOW.mir_stop(ped) return end
	local to = nil
	local up, down, left, right = SLOW.nav(G, dt, 0.18)
	if up then to = SLOW.mir_step(G.sel, 0, -1) end
	if down then to = SLOW.mir_step(G.sel, 0, 1) end
	if left then to = SLOW.mir_step(G.sel, -1, 0) end
	if right then to = SLOW.mir_step(G.sel, 1, 0) end
	G.sel = to or G.sel
	if kp("ENTER", "A") or kp("SPACE") then
		local e = (G.sel[2] - 1) * G.cols + G.sel[1]
		G.grid[e] = 3 - G.grid[e]
		local _, hit = SLOW.mir_trace()
		if hit then
			G.state, G.t = "win", 1.8
			LOGN.n = 0
			log_(string.format("mirror game: solved with %.0f s left", G.left))
			return
		end
	end
	G.left -= dt
	if G.left <= 0 then
		G.left, G.state, G.t = 0, "lost", 2.2
		LOGN.n = 0
		G.lost = SLOW.try_lost(G.at)
		log_("mirror game: out of time, " .. G.lost .. " of 3")
	end
end
-- Reuse the original ZED circular ring atlas for the camera-chip loading state.
-- The atlas is shared visually with the established drill gauge; decode one texture
-- per HUD draw to avoid introducing a startup hitch.
local MIR_LOAD_RING = { fill = nil :: any, zone = nil :: any, next = 1, wait = 0.0, phase = 0.0 }
local MIR_RING_FILES = {
	{ key = "fill", file = "ZED_Bank_images/ring_fill.png", name = "ZED_Bank_ring_fill" },
	{ key = "zone", file = "ZED_Bank_images/ring_zone.png", name = "ZED_Bank_ring_zone" },
}
local MIR_RING_COLOR = { 0, 0, 0, 1 }
local MIR_RING_UV = { 0, 0, 0, 0 }
local function mir_ring_cell(Draw: any, pic: any, x: number, y: number, R: number, q: number, anchor: number, n: number, k: number, alpha: number, color: any): ()
	if k < 1 then return end
	local idx = (q * 2 + anchor) * n + (k - 1)
	local u1, v1 = ((idx % 16) * 128 + 2) / 2048, ((idx // 16) * 128 + 2) / 2048
	MIR_RING_COLOR[1], MIR_RING_COLOR[2], MIR_RING_COLOR[3], MIR_RING_COLOR[4] = color[1], color[2], color[3], (color[4] or 1) * alpha
	MIR_RING_UV[1], MIR_RING_UV[2], MIR_RING_UV[3], MIR_RING_UV[4] = u1, v1, u1 + 124 / 2048, v1 + 124 / 2048
	Draw.image(pic, x, y, R, R, MIR_RING_COLOR, MIR_RING_UV)
end
local function mir_ring_arc(Draw: any, pic: any, cx: number, cy: number, R: number, f0: number, f1: number, color: any, alpha: number): ()
	local n = 32
	for q = 0, 3 do
		local qa = q * 0.25
		local a, b = math.max(f0, qa), math.min(f1, qa + 0.25)
		if b - a > 1e-4 then
			local len = (b - a) * 4
			local count = len * n
			local whole = math.floor(count)
			local frac = count - whole
			local x = (q == 2 or q == 3) and cx - R or cx
			local y = (q == 0 or q == 3) and cy - R or cy
			mir_ring_cell(Draw, pic, x, y, R, q, (a <= qa + 1e-6) and 0 or 1, n, math.min(whole, n), alpha, color)
			if frac > 0.01 and whole < n then mir_ring_cell(Draw, pic, x, y, R, q, (a <= qa + 1e-6) and 0 or 1, n, whole + 1, alpha * frac, color) end
		end
	end
end
local function mir_ring_load_one(): ()
	-- Prefer the main HUD's already-loaded atlases (decoded once, same textures).
	local shared = SLOW.GRING
	if shared and shared.fill and shared.zone then
		MIR_LOAD_RING.fill, MIR_LOAD_RING.zone = shared.fill, shared.zone
		MIR_LOAD_RING.next = #MIR_RING_FILES + 1
		return
	end
	if SLOW.ring_ready then
		pcall(SLOW.ring_ready, 1 / 60)
		return
	end
	if MIR_LOAD_RING.next > #MIR_RING_FILES then return end
	local g = (vise :: any).gameui
	if not (g and g.picture_load) then MIR_LOAD_RING.next = #MIR_RING_FILES + 1 return end
	local item = MIR_RING_FILES[MIR_LOAD_RING.next]
	local ok, key = pcall(g.picture_load, item.file, item.name)
	if ok and type(key) == "string" then
		MIR_LOAD_RING[item.key] = { key = key, name = item.name }
		MIR_LOAD_RING.next += 1
	else
		MIR_LOAD_RING.next += 1
		log_("[ZED_BankHeist] original loading ring texture unavailable: " .. item.file)
	end
end
function SLOW.mir_draw(Draw: any): ()
	local G = SLOW.MIR
	if not G.on then return end
	local cell = 72
	if G.state == "loading" then
		mir_ring_load_one()
		MIR_LOAD_RING.phase = (MIR_LOAD_RING.phase + 0.012) % 1
		local cx, cy = Draw.width() / 2, 1080 / 2
		local progress = math.clamp(G.tries / 48, 0, 1)
		local R, size = 62, 124
		local WHITE = { 242, 242, 246, 1 }
		local PINK = { 244, 92, 166, 1 }
		local MUTED = { 160, 160, 172, 1 }
		Draw.shape("circle", cx - 48, cy - 48, 96, 96, { 10, 10, 14, 0.78 })
		if MIR_LOAD_RING.fill then
			mir_ring_arc(Draw, MIR_LOAD_RING.fill, cx, cy, R, 0, 1, { 74, 74, 84, 1 }, 0.92)
			if progress > 0 then mir_ring_arc(Draw, MIR_LOAD_RING.fill, cx, cy, R, 0, progress, PINK, 1) end
		else
			Draw.shape("ring", cx - 54, cy - 54, 108, 108, { 74, 74, 84, 1 })
			if progress > 0 then Draw.shape("ring", cx - 54, cy - 54, 108, 108, PINK) end
		end
		if MIR_LOAD_RING.zone then
			local q = math.floor(MIR_LOAD_RING.phase * 4) * 0.25
			mir_ring_arc(Draw, MIR_LOAD_RING.zone, cx, cy, R, q + 0.025, q + 0.105, WHITE, 0.95)
		end
		local pct = math.floor(progress * 100)
		Draw.text(tostring(pct) .. "%", cx, cy - 13, { size = 25, face = "heavy", align = "center", color = WHITE })
		Draw.text("CAMERA ACCESS", cx, cy + 91, { size = 19, face = "condensed", align = "center", capline = true, color = WHITE })
		Draw.text("INITIALIZING MIRROR ROUTING", cx, cy + 119, { size = 13, face = "condensed", align = "center", capline = true, color = MUTED })
		Draw.text("KEEP POSITION  /  X TO CANCEL", cx, cy + 151, { size = 12, face = "condensed", align = "center", color = MUTED })
		return
	end
	if not G.grid then return end
	local W, H = cell * G.cols + 190, cell * G.rows + 190
	local x0, y0 = math.floor(Draw.width() / 2 - W / 2), math.floor(1080 / 2 - H / 2)
	local INK, GREEN, RED, LINE = { 240, 244, 248, 1 }, { 70, 220, 120, 1 }, { 226, 58, 52, 1 }, { 90, 200, 210, 1 }
	local function text(str: string, x: number, y: number, size: number, col: any, align: string?): ()
		Draw.text(TR.t(str), x, y, { size = size / 0.7, face = "condensed", capline = true, color = col, align = align or "left" })
	end
	Draw.rect(x0, y0, W, H, { 9, 14, 22, 0.95 })
	Draw.rect(x0, y0, W, 4, LINE)
	text("REACH THE CAMERA CHIP", x0 + 40, y0 + 28, 20, INK)
	for i = 1, 3 do Draw.rect(x0 + W - 40 - (4 - i) * 34 + 8, y0 + 34, 26, 8, i <= (G.lost or 0) and RED or { 62, 68, 80, 1 }) end
	local p = math.clamp(G.left / G.time, 0, 1)
	Draw.rect(x0 + 40, y0 + 66, W - 80, 8, { 36, 44, 56, 1 })
	if p > 0 then Draw.rect(x0 + 40, y0 + 66, math.floor((W - 80) * p), 8, p < 0.25 and RED or LINE) end
	local gx, gy = x0 + 95, y0 + 98
	local function mid(c: number, r: number): (number, number) return gx + (c - 1) * cell + cell / 2, gy + (r - 1) * cell + cell / 2 end
	Draw.rect(gx, gy, cell * G.cols, cell * G.rows, { 16, 23, 34, 1 })
	for i = 1, G.cols - 1 do Draw.rect(gx + i * cell, gy, 1, cell * G.rows, { 30, 40, 54, 1 }) end
	for i = 1, G.rows - 1 do Draw.rect(gx, gy + i * cell, cell * G.cols, 1, { 30, 40, 54, 1 }) end
	local win = G.state == "win"
	local sx, sy = mid(G.sel[1], G.sel[2])
	Draw.rect(sx - 33, sy - 33, 66, 66, { 40, 58, 78, 1 })
	Draw.rect(sx - 33, sy + 30, 66, 4, LINE)
	local pts = SLOW.mir_trace()
	for pass = 1, 2 do
		local th = pass == 1 and 10 or 4
		local col = win and (pass == 1 and { 24, 110, 62, 1 } or { 150, 255, 190, 1 }) or (pass == 1 and { 130, 26, 30, 1 } or { 255, 120, 110, 1 })
		for i = 1, #pts - 1 do
			local ax, ay = mid(pts[i][1], pts[i][2])
			local bx, by = mid(pts[i + 1][1], pts[i + 1][2])
			ax, bx = math.clamp(ax, gx - 26, gx + cell * G.cols + 26), math.clamp(bx, gx - 26, gx + cell * G.cols + 26)
			ay, by = math.clamp(ay, gy - 14, gy + cell * G.rows + 14), math.clamp(by, gy - 14, gy + cell * G.rows + 14)
			Draw.rect(math.min(ax, bx) - th / 2, math.min(ay, by) - th / 2, math.abs(bx - ax) + th, math.abs(by - ay) + th, col)
		end
	end
	local ix, iy = mid(0, G.inrow)
	Draw.rect(ix - 16, iy - 18, 32, 36, { 120, 134, 150, 1 })
	Draw.rect(ix + 16, iy - 7, 10, 14, RED)
	local ox, oy = mid(G.out[1], G.out[2])
	oy = math.clamp(oy, gy - 16, gy + cell * G.rows + 16)
	ox = math.clamp(ox, gx, gx + cell * G.cols + 34)
	Draw.rect(ox - 17, oy - 17, 34, 34, win and GREEN or { 226, 186, 60, 1 })
	Draw.rect(ox - 9, oy - 9, 18, 18, { 16, 23, 34, 1 })
	for e, m in G.grid do
		local cx, cy = mid((e - 1) % G.cols + 1, math.floor((e - 1) / G.cols) + 1)
		local col = (cx == sx and cy == sy) and { 255, 255, 255, 1 } or { 150, 186, 206, 1 }
		for i = -4, 4 do Draw.rect(cx + i * 5 - 4, cy + (m == 1 and -i or i) * 5 - 4, 8, 8, col) end
	end
	if win or G.state == "lost" then
		Draw.rect(x0 + 60, y0 + H / 2 - 44, W - 120, 88, { 9, 14, 22, 0.95 })
		text(win and "RECORDINGS WIPED" or (G.lost or 0) >= 3 and "SYSTEM LOCKED" or "CAMERAS STILL ON", x0 + W / 2, y0 + H / 2 - 16, 32, win and GREEN or RED, "center")
	end
	SLOW.hints(Draw, x0 + W / 2, y0 + H - 50, { { key = "WASD", pad = "DPAD", text = "MIRROR" }, { key = "ENTER", pad = "A", text = "TURN" }, { key = "X", pad = "B", text = "LEAVE" } })
end
function SLOW.pad_side(best: any, q: any, fx: number, fy: number, side: number): any
	local C = SLOW.cards
	local function on(id: string): any
		for _, sl in SLOW.PAD_SLOT do
			local P = C.pad[SLOW.pad_key(id, sl)]
			if P and (math.sin(P.h) * fx - math.cos(P.h) * fy >= 0 and 1 or -1) == side then return P end
		end
		return nil
	end
	local P = on(best.door_id)
	if P then return P end
	for _, m in C.doors do
		local o = C.pos[m.door_id]
		if m.role == best.role and o and dist(q.x, q.y, best.z, o.x, o.y, m.z) < 2.5 then
			P = on(m.door_id)
			if P then return P end
		end
	end
	return nil
end
-- Snap Gun (item 0xEE916660, Kerosene items.txt): opens any locked card door (never the vault) without a card.
-- Natives from the VISE docs: _INVENTORY_GET_INVENTORY_ID_FROM_PED h->i32, _INVENTORY_GET_ITEM_QUANTITY_WITH_ITEMID i32,u32,b->u64.
-- Per-door rules come from settings big_one.doors (locked / keycard / snap_gun per door id). Missing door = all true.
SLOW.DOOR_DEFAULT = { locked = true, keycard = true, snap_gun = true } :: any
function SLOW.door_listed(id: string): any
	local list = CFG.doors
	if type(list) == "table" then
		for _, d in list do
			if type(d) == "table" and d.id == id then return d end
		end
	end
	return nil
end
function SLOW.door_rule(id: string): any
	return SLOW.door_listed(id) or SLOW.DOOR_DEFAULT
end
-- true = the settings list wants this door locked, so the free-door loop in the adapter must not unlock it
function SLOW.door_held(id: any): boolean
	local r = type(id) == "string" and SLOW.door_listed(id) or nil
	return r ~= nil and (r.locked == true or r.use == false)
end
-- Gives a door mark the card level the settings list asks for. A door that is free by default (entrances) joins the card
-- doors only while its line says locked = true.
function SLOW.door_mark(m: any): ()
	m.role0 = m.role0 or m.role or "free"
	local r = SLOW.door_listed(m.door_id)
	if r and r.use == false then
		m.role = nil -- left to the game
	elseif r and r.locked == true then
		m.role = r.card == "any" and "any" or r.card == 2 and "card2" or r.card == 1 and "card1" or SLOW.CARD_NAME[m.role0] and m.role0 or "card1"
	else
		m.role = m.role0 ~= "free" and m.role0 or nil
	end
end
-- Doors the user added to big_one.doors that have no mark in heist_marks (for example an X door copied from the log).
SLOW.DOOR_OWN = {} :: any
function SLOW.door_own(marks: any): any
	local known, out = {}, {}
	for _, m in marks do if type(m) == "table" and type(m.door_id) == "string" then known[m.door_id] = true end end
	for _, d in (type(CFG.doors) == "table" and CFG.doors or {}) do
		if type(d) == "table" and d.use ~= false and type(d.id) == "string" and not known[d.id] and type(d.x) == "number" and type(d.y) == "number" and type(d.z) == "number" then
			local m = SLOW.DOOR_OWN[d.id] or { kind = "door_obj", door_id = d.id, x = d.x, y = d.y, z = d.z, h = tonumber(d.h) or 0.0, role = d.card == "any" and "any" or d.card == 2 and "card2" or "card1", center = true }
			SLOW.DOOR_OWN[d.id] = m
			out[#out + 1] = m
		end
	end
	return out
end
-- Locks a door. One that hangs open is swung shut first and locked as soon as it is there; nothing waits for it meanwhile.
function SLOW.door_lock(m: any): ()
	local C, id = SLOW.cards, m.door_id
	C.closing = C.closing or {}
	local rule = SLOW.door_rule(id)
	if rule.is_open == true then -- starts open: never locked, door_start_tick swings it open
		C.open[id], C.closing[id] = true, nil
		SLOW.door_free(id)
		return
	end
	if rule.button then -- a door with a switch of the game: open to use with access, else blocked (door_switch_tick does the rest)
		C.shut[id], C.closing[id] = nil, nil
		if SLOW.switch_may(m) then SLOW.door_free(id)
		elseif math.abs(tonumber(nat(N.DOOR_GET_RATIO, id)) or 0.0) <= 0.02 then SLOW.door_shut(id) end
		return
	end
	if C.relock and C.relock[id] then -- rammed a moment ago: it stays open until its time is up
		if SLOW.FR.n < C.relock[id] then return end
		C.relock[id], C.closing[id] = nil, nil
	end
	local first = not C.shut[id]
	if first and math.abs(tonumber(nat(N.DOOR_GET_RATIO, id)) or 0.0) > 0.03 then
		local at = C.closing[id]
		if not at or SLOW.FR.n >= at then
			C.closing[id] = SLOW.FR.n + 90
			SLOW.door_free(id) -- a door flagged as locked refuses to swing
			nat(N.DOOR_SET_RATIO, id, 0.0, false, 2)
		end
		return
	end
	C.closing[id] = nil
	SLOW.door_shut(id)
	if first then
		C.shut[id] = true
		LOGN.n = 0
		log_(string.format("cards: %s needs %s, locked: %s", SLOW.door_name(id), tostring(m.role), tostring(nat(N.DOOR_IS_LOCKED, id))))
	end
end
-- Lock request with the door kind that belongs to the switches. Raw flags measured in this bank: 0x..1FC3 = the game offers its own snap gun
-- (mini-game) and BREAK OPEN, as on burgled houses (seen working on D3, D4); 0x..1FC1 = only BREAK OPEN; 0x..0001 = sealed, no prompt, does
-- not give way. ALL these bits are named every time: the game keeps bits that a new request does not mention, so D9 / D10 stayed breakable
-- after snap_gun was switched off (log 2026-12-30).
--   snap_gun = true                                  0x1FC3 (the game offers both; it cannot offer its snap gun without BREAK OPEN)
--   snap_gun = false, kick or rammable = true        0x1FC1 (only broken open)
--   snap_gun = false, kick = false, rammable = false 0x0001 sealed: does not give way
-- What happens once it gave way is decided in door_forced: rammable = true -> closes and is locked again as soon as it is shut;
-- kick = true -> alarm, and without rammable it stays open.
-- rammable = true / false. A line without it (older settings file) counts as rammable when kick = false.
function SLOW.door_rams(rule: any): boolean
	if rule.rammable == nil then return rule.kick == false end
	return rule.rammable == true
end
-- Does the line ask for anything before the door opens? With a prompt or wall button and everything switched off it is free from the start.
function SLOW.door_need(rule: any): boolean
	return rule.locked ~= false and (rule.keycard ~= false or rule.snap_gun ~= false or rule.kick ~= false or SLOW.door_rams(rule))
end
function SLOW.door_shut(id: string): ()
	local rule = SLOW.door_rule(id)
	local breaks = rule.kick ~= false or SLOW.door_rams(rule)
	-- own words on a door that only the snap gun opens, and she has none: sealed, else the game would still offer BREAK OPEN beside them
	local waits = SLOW.locked_custom(rule) ~= nil and not breaks and not (SLOW.SNAP and SLOW.SNAP.have)
	local kind = waits and 0 or rule.snap_gun ~= false and 0x1FC2 or breaks and 0x1FC0 or 0
	nat(N.DOOR_LOCK_STATE, id, 1)
	-- 0x200000 goes with the lock in the game's own scripts (VISE notes); with it the game's switch is dead and shows no prompt
	local more = rule.button and 0x200000 or 0
	nat(N.DOOR_FLAGS, id, true, 0x1FC3 + more, 1 + kind + more, 0)
end
function SLOW.door_free(id: string): ()
	local rule = SLOW.door_rule(id)
	nat(N.DOOR_LOCK_STATE, id, 0)
	-- Garage doors and doors with a prompt of their own also need the bits 0x380000 cleared, else they stay blocked and the game's wall button
	-- does nothing. Adapted (changed) from Bank Heist Mod v1.1.0 by SIEMIPIER (gar_free).
	nat(N.DOOR_FLAGS, id, true, (rule.button or rule.prompt) and 0x380001 or 1, 0, 0)
end
-- Once after every start or hot reload: brings all doors near the player to what the settings say, in this very frame.
function SLOW.door_apply(x: number, y: number, z: number): ()
	local C = SLOW.cards
	if C.applied or SLOW.REST.closed then return end
	C.applied = true
	C.forced = C.forced or {}
	local held = {}
	for _, m in C.doors do
		local id = m.door_id
		held[id] = true
		-- remember how the game had a door before the mod took it over, to give it back when "use" goes to false again
		if SLOW.HOT.nat[id] == nil then SLOW.HOT.nat[id] = nat(N.DOOR_IS_LOCKED, id) == true end
		if dist(x, y, z, m.x, m.y, m.z) < 60.0 then
			if SLOW.door_rule(id).locked == false then C.forced[id] = true end
			if C.open[id] or C.forced[id] then SLOW.door_free(id) else SLOW.door_lock(m) end
		end
	end
	for id, was_locked in table.clone(SLOW.HOT.nat) do
		if not held[id] then
			if was_locked then
				nat(N.DOOR_SET_RATIO, id, 0.0, false, 2)
				nat(N.DOOR_LOCK_STATE, id, 1)
				nat(N.DOOR_FLAGS, id, true, 1, 1, 0) -- given back to the game: plain lock, nothing else asked for
			else SLOW.door_free(id) end
			SLOW.HOT.nat[id] = nil
		end
	end
	-- entrances and other free doors that were locked by the old settings
	for _, d in (type(CFG.doors) == "table" and CFG.doors or {}) do
		if type(d) == "table" and type(d.id) == "string" and d.use ~= false and d.locked == false and not held[d.id] then SLOW.door_free(d.id) end
	end
end
-- HOT RELOAD. Saving ZED_Bank_settings.luau restarts the script; these hand the running heist over, so only edited doors change.
SLOW.HOT = { nat = {}, changed = {}, fresh = false } :: any
function SLOW.door_sigs(): any
	local out = {}
	for _, d in (type(CFG.doors) == "table" and CFG.doors or {}) do
		if type(d) == "table" and type(d.id) == "string" then
			out[d.id] = string.format("%s,%s,%s,%s,%s,%s,%s", tostring(d.use ~= false), tostring(d.locked), tostring(d.keycard), tostring(d.card), tostring(d.snap_gun), tostring(d.kick), tostring(SLOW.door_rams(d)) .. tostring(d.prompt) .. tostring(d.button ~= nil) .. tostring(d.is_open == true) .. tostring(SLOW.locked_custom(d)))
		end
	end
	return out
end
function SLOW.hot_keep(): any
	local C, E = SLOW.cards, SLOW.EYE
	return { v = 1, sigs = SLOW.door_sigs(), nat = SLOW.HOT.nat, have = C.have, open = C.open, forced = C.forced or {}, pick = C.pick, alarm_cut = C.alarm_cut,
		wiped = C.wiped, native_alarm = C.native_alarm, blown = SLOW.BANG.blown == true, alarm = E.alarm, count = E.count, bank_closed = SLOW.REST.closed == true }
end
function SLOW.hot_take(old: any): ()
	if type(old) ~= "table" or old.v ~= 1 then return end
	local C, E, H = SLOW.cards, SLOW.EYE, SLOW.HOT
	H.fresh, H.nat = true, old.nat or {}
	C.have, C.pick = old.have or {}, old.pick or {}
	C.alarm_cut, C.wiped, C.native_alarm = old.alarm_cut, old.wiped, old.native_alarm
	if old.blown then SLOW.BANG.blown = true end
	E.alarm, E.count = old.alarm, tonumber(old.count) or 0
	SLOW.REST.closed = old.bank_closed == true
	-- a door whose line was edited starts over with its new settings; every other door stays opened / kicked as it was
	local now = SLOW.door_sigs()
	C.forced = {}
	for id in old.open or {} do if old.sigs[id] == now[id] then C.open[id] = true end end
	for id in old.forced or {} do if old.sigs[id] == now[id] then C.forced[id] = true end end
	for _, d in (type(CFG.doors) == "table" and CFG.doors or {}) do
		if type(d) == "table" and type(d.id) == "string" and old.sigs[d.id] ~= now[d.id] then H.changed[#H.changed + 1] = tostring(d.name or d.id) end
	end
end
function SLOW.hot_report(): ()
	local H = SLOW.HOT
	H.fresh = false
	LOGN.n = 0
	log_("settings reloaded, doors changed: " .. (#H.changed > 0 and table.concat(H.changed, ", ") or "none"))
	if #H.changed > 0 then ACQ.tell("Doors updated", #H.changed <= 6 and table.concat(H.changed, ", ") or #H.changed .. " doors", false, "Doors updated: " .. table.concat(H.changed, ", ")) end
end
-- "D5 (0x5B4A4FB0F2B71D41)": the long number is the game's own id of that one door; D5 is its name in the settings list.
function SLOW.door_name(key: string): string
	local id, rest = string.sub(key, 1, 18), string.sub(key, 19)
	if not SLOW.DESP.all then SLOW.door_esp_build() end
	local rec = SLOW.DESP.by[id]
	return (rec and rec.name or "door") .. rest .. " (" .. id .. ")"
end
-- Doors the game lets her break open have the game's OWN prompts: USE SNAP GUN (F, with its mini-game) and BREAK OPEN (R). Which one opened
-- the door is told by the last of the two buttons she pressed at it. Pad: Y uses, anything else counts as a kick.
function SLOW.door_keys(ped, x: number, y: number, z: number): ()
	local C, K = SLOW.cards, SLOW.LASTKEY
	local used = vise.input.just_pressed("F") == true or pad_just("Y")
	local kick = vise.input.just_pressed("R") == true
	if not (used or kick) then return end
	local gun = used and SLOW.snap_have(ped) -- asked now: the game may use it up
	for _, m in C.doors do
		local q = C.pos[m.door_id] or m
		if (x - q.x) ^ 2 + (y - q.y) ^ 2 < 6.3 and math.abs(z - m.z) < 2.0 then K[m.door_id] = { snap = gun and not kick, n = SLOW.FR.n } end
	end
end
SLOW.LASTKEY = {} :: any
function SLOW.door_picked(m: any): boolean
	local k = SLOW.LASTKEY[m.door_id]
	return k ~= nil and k.snap == true and SLOW.FR.n - k.n < 7200
end
-- Does the game itself offer its prompts on this locked door? (OBJECT::_IS_BREACHABLE_DOOR)
function SLOW.door_native(id: string): boolean
	local ok, can = pcall(vise.native.call, "0xFB6559CAAF4BB56B", "u64->b", id)
	return ok and can == true
end
-- prompt = "OPEN" (any words) on a door line: the door shows exactly that and opens when it is used, no card or tool needed (X2, the garage
-- door). It is unlocked and driven open the way the VISE notes opened a garage: lock request cleared, then the open ratio set.
function SLOW.door_words(rule: any): string?
	return type(rule.prompt) == "string" and #rule.prompt > 0 and #rule.prompt <= 60 and rule.prompt or nil
end
function SLOW.door_use(m: any, why: string?): ()
	local C = SLOW.cards
	C.drive = C.drive or {}
	C.open[m.door_id] = true -- unlocked from now on: the wall button works, and the prompt comes back whenever the door is shut
	C.drive[m.door_id] = { t = 0, to = 1.0 }
	SLOW.door_free(m.door_id)
	LOGN.n = 0
	log_("cards: " .. SLOW.door_name(m.door_id) .. " opened by " .. (why or "its own prompt \"" .. tostring(SLOW.door_words(SLOW.door_rule(m.door_id))) .. "\""))
end
-- is_open = true: the door stands open when the heist starts (and after saving the settings). A door without its object loaded does not move,
-- so this waits until she is near and looks at the result: at once first, then swinging, then the other way round.
function SLOW.door_start_tick(x: number, y: number, z: number): ()
	local C = SLOW.cards
	if SLOW.FR.n % 30 ~= 11 or SLOW.REST.closed or type(CFG.doors) ~= "table" then return end
	C.started = C.started or {}
	for _, d in CFG.doors do
		if type(d) == "table" and d.is_open == true and d.use ~= false and type(d.id) == "string" and C.started[d.id] ~= true
			and dist(x, y, z, tonumber(d.x) or 0, tonumber(d.y) or 0, tonumber(d.z) or 0) < 35.0 then
			local n = (C.started[d.id] or 0) + 1
			local r = tonumber(nat(N.DOOR_GET_RATIO, d.id)) or 0.0
			C.started[d.id] = n
			if math.abs(r) > 0.6 or n > 30 then
				C.started[d.id] = true
				LOGN.n = 0
				log_(string.format("doors: %s %s (is_open = true, ratio %.2f, try %d)", SLOW.door_name(d.id), n > 30 and "could NOT be opened at the start" or "stands open", r, n))
			else
				SLOW.door_free(d.id)
				nat(N.DOOR_SET_RATIO, d.id, n % 12 < 6 and 1.0 or -1.0, n <= 2, 2)
			end
		end
	end
end
-- Doors with a switch of the game (button = { x, y, z }; X2 = prop_am_door_rollerswitch_01a).
-- With access: the game's own OPEN prompt on that switch, nothing from us. The first opening unlocks the door for good.
-- Without: the door is blocked, which takes the game's prompt away, and locked_prompt ("BANK CARD NEEDED") hangs faded on the same switch object.
-- Why not the game's prompt itself: its words can only be changed with its id, which the game does not hand out, and VISE warns that guessed ids
-- froze the game. Switching off its buttons (PAD::DISABLE_CONTROL_ACTION) did not stop it either (vise.log 2026-12-30, build .22).
SLOW.SWITCH_MODEL = "0x776E58FB11B76E15"
function SLOW.switch_may(m: any): boolean
	local C, id = SLOW.cards, m.door_id
	local rule = SLOW.door_rule(id)
	return C.open[id] == true or (C.forced and C.forced[id] == true) or rule.locked == false or rule.keycard == false or SLOW.has_card(m.role)
end
-- locked_prompt = "BANK CARD NEEDED": these words, faded, while nothing opens the door for her. "auto", "nil", "" or no such entry = nil here.
function SLOW.locked_custom(rule: any): string?
	return CustomPrompt.words(rule.locked_prompt or rule.prompt_locked) -- second: the name it had in build .23
end
function SLOW.locked_words(rule: any, role: string): string
	return SLOW.locked_custom(rule) or (SLOW.CARD_NAME[role] or "CARD") .. " NEEDED"
end
function SLOW.switch_spot(m: any, W: any, b: any): any
	if W.spot and (not W.spot.e or vise.native.handle_valid(W.spot.e)) and (W.spot.e or SLOW.FR.n < W.again) then return W.spot end
	W.again = SLOW.FR.n + 120
	W.spot = { x = b[1], y = b[2] + 0.45, z = b[3] + 0.25, h = 0.0 }
	for _, o in SLOW.scan_near(nil, b[1], b[2], b[3] + 0.2, 1.6) do
		if string.upper(string.sub(o.m, 3)) == string.sub(SLOW.SWITCH_MODEL, 3) then 
			-- its own position is at the floor (z -2.07), the button hangs 1.2 m above: take the middle of the model
			local mx, my, mz = SLOW.model_mid(o.m, o.x, o.y, o.z, tonumber((nat(N.GET_ENTITY_HEADING, o.e))) or 0.0)
			W.spot = { x = mx, y = my, z = mz, h = 0.0, e = o.e }
			break
		end
	end
	if W.said ~= (W.spot.e ~= nil) then
		W.said = W.spot.e ~= nil
		LOGN.n = 0
		log_(string.format("doors: %s: locked prompt %s %.2f, %.2f, %.2f", SLOW.door_name(m.door_id), W.said and "on the game's switch at" or "WITHOUT the switch object at", W.spot.x, W.spot.y, W.spot.z))
	end
	return W.spot
end
function SLOW.door_switch_tick(x: number, y: number, z: number): ()
	local C = SLOW.cards
	C.switch = C.switch or {}
	for n, m in C.doors do
		local id = m.door_id
		local rule = SLOW.door_rule(id)
		local b = rule.button
		local far = type(b) == "table" and dist(x, y, z, b[1], b[2], b[3]) or 999.0
		if far < 40.0 then
			local W = C.switch[id] or { again = 0 }
			C.switch[id] = W
			local ratio = math.abs(tonumber(nat(N.DOOR_GET_RATIO, id)) or 0.0)
			local may = SLOW.switch_may(m)
			if W.may ~= may then -- card taken: at once, not at the next round of the door loop
				W.may = may
				SLOW.door_lock(m)
				LOGN.n = 0
				log_("doors: " .. SLOW.door_name(id) .. (may and " free: the game's own prompt is on its switch" or " blocked: \"" .. SLOW.locked_words(rule, m.role) .. "\" on its switch"))
			end
			if not may then
				if ratio > 0.02 then
					if SLOW.FR.n % 30 == 0 then SLOW.door_free(id) nat(N.DOOR_SET_RATIO, id, 0.0, false, 2) end -- a locked door refuses to move; locked again once shut
				end
				W.near = far < (W.near and 2.8 or 2.5) -- a little wider going out, no blinking on the edge
				if W.near and ratio < 0.1 then
					local spot = SLOW.switch_spot(m, W, b)
					world_prompt("card", 9000 + n, { x = spot.x, y = spot.y, z = spot.z, h = 0.0, grey = true }, 0.0, 0.0, SLOW.locked_words(rule, m.role), 1 / 60)
				end
			elseif not C.open[id] and rule.keycard ~= false and rule.locked ~= false and ratio > 0.1 then
				C.open[id] = true
				LOGN.n = 0
				log_("cards: " .. SLOW.door_name(id) .. " opened at the game's own switch with the " .. string.lower(SLOW.CARD_NAME[m.role] or m.role) .. ", unlocked from now on")
			end
		end
	end
end
-- A sticky bomb (tag 1) or breaching charge (tag 58) going off at a door with a wall button opens it too, as in the original
-- (gar_tick of Bank Heist Mod v1.1.0 by SIEMIPIER, changed).
function SLOW.door_blast_tick(x: number, y: number, z: number): ()
	local C = SLOW.cards
	if SLOW.FR.n % 3 ~= 0 then return end
	for _, m in C.doors do
		if SLOW.door_rule(m.door_id).button and not (C.drive and C.drive[m.door_id]) and dist(x, y, z, m.x, m.y, m.z) < 60.0 then
			for _, tag in { 1, 58 } do
				if SLOW.gar_call("0x27D3446F29D227B9", "i32,v3,f32->b", tag, m.x, m.y, m.z - 0.8, 4.5) == true then
					if math.abs(tonumber(nat(N.DOOR_GET_RATIO, m.door_id)) or 0.0) < 0.5 then SLOW.door_use(m, tag == 1 and "a sticky bomb" or "a breaching charge") end
					break
				end
			end
		end
	end
end
function SLOW.door_drive_tick(): ()
	local C = SLOW.cards
	if not C.drive or next(C.drive) == nil then return end
	for id, D in table.clone(C.drive) do
		local r = tonumber(nat(N.DOOR_GET_RATIO, id)) or 0.0
		if D.t % 30 == 2 then nat(N.DOOR_SET_RATIO, id, D.to, false, 2) end -- first asked two frames after the unlocking
		D.t += 1
		if D.t == 150 and math.abs(r) < 0.02 then D.to = -1.0 end -- did not move in 2.5 s: the other way round
		if math.abs(r) > 0.95 or D.t > 900 then
			C.drive[id] = nil
			LOGN.n = 0
			log_(string.format("cards: %s is %s (ratio %.2f after %.1f s, locked %s)", SLOW.door_name(id), math.abs(r) > 0.95 and "open" or "NOT fully open", r, D.t / 60, tostring(nat(N.DOOR_IS_LOCKED, id))))
		end
	end
end
-- Is a prompt of the game really on this door now? The door is then what the player interacts with. Asked every 10 frames at the nearest door.
function SLOW.door_offered(m: any): boolean
	local C, id = SLOW.cards, m.door_id
	C.offer = C.offer or {}
	local O = C.offer[id]
	if not O then O = { n = 0, yes = false } C.offer[id] = O end
	O.n += 1
	local rec = SLOW.DESP.by and SLOW.DESP.by[id]
	if not O.yes and O.n % 10 == 0 and rec and rec.e then
		local out = buffer.create(16)
		local ok, hit = pcall(vise.native.call, "PLAYER::GET_PLAYER_INTERACTION_TARGET_ENTITY", "i32,buf,b,b->b", 0, out, false, false)
		local ok2, aim = pcall(vise.native.call, "PLAYER::_GET_PROMPT_TARGET_ENTITY", "->h")
		O.how = ok and hit == true and buffer.tostring(out) == rec.e and "interaction target" or ok2 and aim == rec.e and "prompt target" or nil
		O.yes = O.how ~= nil
	end
	if (O.yes or O.n == 90) and not O.told then
		O.told = true
		local ok, found, flags = pcall(vise.native.call, "VISE::_DOOR_GET_INFO", "u64->b,u32,f32,f32", id)
		LOGN.n = 0
		log_(string.format("doors: snap gun: %s flags %s, snap_gun = %s, she has one: %s, breachable: %s, prompt of the game: %s", SLOW.door_name(id),
			ok and found == true and string.format("0x%08X", flags) or "?", tostring(SLOW.door_rule(id).snap_gun), tostring(SLOW.SNAP and SLOW.SNAP.have), tostring(SLOW.door_native(id)),
			O.how or "not seen in 1.5 s"))
	end
	return O.yes
end
-- A locked door found unlocked or swung open without our card / snap gun flow was kicked. kick = false: shut and lock it
-- again, no alarm. Otherwise it stays open and the alarm goes off. Returns true when the door is now open for good.
function SLOW.door_forced(ped, m: any): boolean
	local C, id = SLOW.cards, m.door_id
	local is_locked, ratio = nat(N.DOOR_IS_LOCKED, id), nat(N.DOOR_GET_RATIO, id)
	if not (is_locked == false or (type(ratio) == "number" and math.abs(ratio) > 0.08)) then return false end
	local rule = SLOW.door_rule(id)
	local picked = SLOW.door_picked(m)
	if picked and rule.snap_gun ~= false then
		local a = C.pos[id] or m
		for _, o in C.doors do -- both leaves of a double door
			local p = C.pos[o.door_id] or o
			if o == m or (o.role == m.role and dist(a.x, a.y, m.z, p.x, p.y, o.z) < 2.5) then
				C.open[o.door_id] = true
				SLOW.door_free(o.door_id)
			end
		end
		LOGN.n = 0
		log_(string.format("cards: %s opened with the game's own snap gun mini-game (ratio %s), no alarm", SLOW.door_name(id), tostring(ratio)))
		return true
	end
	local rams = SLOW.door_rams(rule)
	if picked or rams or rule.kick == false then
		-- It gave way, but not for good: it closes and is locked the moment it is back in its place (door_lock runs every frame while C.closing is
		-- set). Rammable: after door_relock_seconds. Not allowed at all (only possible with snap_gun = true): at once.
		local secs = (rams or picked) and math.clamp(tonumber(CFG.door_relock_seconds) or 1.0, 0.0, 60.0) or 0.0
		C.relock, C.closing = C.relock or {}, C.closing or {}
		C.relock[id], C.closing[id] = SLOW.FR.n + math.floor(secs * 60), SLOW.FR.n
		C.shut[id] = nil
		LOGN.n = 0
		log_(string.format("cards: %s was %s: it closes in %.1f s and is locked again once it is shut%s", SLOW.door_name(id),
			picked and "picked (snap_gun = false)" or rams and "rammed (rammable = true)" or "broken open (kick and rammable = false)", secs, not picked and rule.kick ~= false and ", alarm" or ""))
		if not picked and rule.kick ~= false then SLOW.eye_alarm(ped, "forced door", "You forced a door", nil) end
		return false
	end
	C.forced = C.forced or {}
	C.forced[id] = true
	LOGN.n = 0
	log_(string.format("cards: %s was forced (locked %s, ratio %s): alarm, door stays open", SLOW.door_name(id), tostring(is_locked), tostring(ratio)))
	SLOW.eye_alarm(ped, "forced door", "You forced a door", nil)
	return true
end
-- Door ESP (big_one.door_esp): EVERY known door of the Big One, not only the card doors.
--   D1..D25 = the heist doors, X1..X77 = the other doors of the building: the names in big_one.doors (settings file);
--   V1 = the basement vault; X78.. = any further door the scan finds in the game's own door registry (see door_reg_*).
-- LOCKED / UNLOCKED / OPEN is read live from the game. "offset" = middle of the real door object minus its mark in heist_marks.
SLOW.DESP = { list = {}, all = nil, by = {}, models = {}, kind = 0, wait = 0, extra = 0, passes = 0 } :: any
function SLOW.door_near(x: number, y: number): boolean
	return (x + 966) ^ 2 + (y + 1242) ^ 2 < 6400
end
function SLOW.door_esp_build(): ()
	local D = SLOW.DESP
	D.all = {}
	local ok, marks = SLOW.heist_data("heist_marks")
	if not ok or type(marks) ~= "table" then marks = {} end
	local number = {}
	for n, d in (type(CFG.doors) == "table" and CFG.doors or {}) do if type(d) == "table" and d.id then number[d.id] = n end end
	local free = 0
	for _, n in number do free = math.max(free, n) end
	local function add(id: string, name: string, m: any, kind: string): any
		local rec = { id = id, name = name, m = m, kind = kind }
		D.all[#D.all + 1], D.by[id] = rec, rec
		return rec
	end
	for _, m in marks do
		if type(m) == "table" and m.kind == "door_obj" and type(m.x) == "number" and type(m.door_id) == "string"
			and #m.door_id > 3 and m.door_id ~= "0x0000000000000000" and not D.by[m.door_id] then
			if type(m.model) == "string" and #m.model > 3 then D.models[string.upper(string.sub(m.model, 3))] = true end
			local n = number[m.door_id]
			if not n then free += 1 n = free end
			local r = SLOW.door_listed(m.door_id)
			SLOW.door_mark(m)
			add(m.door_id, r and type(r.name) == "string" and r.name or "D" .. n, m, r and r.use == false and "game" or SLOW.CARD_NAME[m.role or ""] and "card" or "free")
		end
	end
	for _, m in SLOW.door_own(marks) do
		local r = SLOW.door_listed(m.door_id)
		add(m.door_id, r and type(r.name) == "string" and r.name or "D" .. (number[m.door_id] or 0), m, "card")
	end
	for _, m in marks do
		if type(m) == "table" and m.kind == "s6_charge" and type(m.x) == "number" then
			D.models["35B017BFD2270403"] = true
			add(SLOW.BANG.id, "V1", { x = m.x, y = m.y, z = m.z, h = m.h, model = "0x35B017BFD2270403" }, "vault")
			break
		end
	end
	-- use = false: the door stays the way the game has it, the ESP only shows it
	for _, d in (type(CFG.doors) == "table" and CFG.doors or {}) do
		if type(d) == "table" and d.use == false and type(d.id) == "string" and not D.by[d.id] and type(d.x) == "number" and type(d.y) == "number" and type(d.z) == "number" then
			add(d.id, type(d.name) == "string" and d.name or "X", { x = d.x, y = d.y, z = d.z, h = tonumber(d.h) or 0.0, center = true }, "game")
		end
	end
end
-- What opens the door while it is locked. Kicking is the game's own action on any locked card door; the vault only takes the charge.
function SLOW.door_opens(rec: any): (string, boolean)
	if rec.kind == "vault" then return "CHARGE ONLY", false end
	if rec.kind == "new" then return SLOW.door_kickable(rec.flags) and "KICK / NOT IN LIST" or "SEALED / NOT IN LIST", false end
	if rec.kind == "game" then -- second value: can it be opened without a card (orange instead of red in the ESP)
		local kick = SLOW.door_rule(rec.id).kick ~= false
		return kick and "KICK" or "SEALED", kick
	end
	if rec.kind ~= "card" then return "NO KEY", false end
	local r, how = SLOW.door_rule(rec.id), {}
	if r.button then
		local asks = r.locked ~= false and r.keycard ~= false and not SLOW.cards.open[rec.id]
		return asks and (rec.m.role == "any" and "ANY CARD" or rec.m.role == "card2" and "SERVER CARD" or "SEC CARD") .. " AT THE SWITCH" or "THE GAME'S SWITCH", not asks
	end
	if SLOW.door_words(r) then
		local open = string.upper(SLOW.door_words(r))
		if not SLOW.door_need(r) or SLOW.cards.open[rec.id] then return "PROMPT: " .. open, true end
		return (r.keycard ~= false and (rec.m.role == "any" and "ANY CARD" or rec.m.role == "card2" and "SERVER CARD" or "SEC CARD") or "LOCKED") .. ", THEN " .. open, r.snap_gun ~= false or r.kick ~= false
	end
	if r.keycard ~= false then how[#how + 1] = rec.m.role == "any" and "ANY CARD" or rec.m.role == "card2" and "SERVER CARD" or "SEC CARD" end
	if r.snap_gun ~= false then how[#how + 1] = "SNAP" end
	if r.kick ~= false then how[#how + 1] = "KICK" end
	if SLOW.door_rams(r) then how[#how + 1] = "RAM" end
	if #how == 0 then how[1] = "NOTHING" end
	return table.concat(how, " / "), r.snap_gun ~= false or r.kick ~= false or SLOW.door_rams(r)
end
-- Ties a door object to its line. Only objects whose MODEL is a known bank door model may be asked for a door id: the VISE
-- docs warn that _GET_DOOR_FROM_ENTITY can fault on an object that is not a door.
function SLOW.door_claim(e: any): ()
	local D = SLOW.DESP
	if e == nil or not vise.native.handle_valid(e) then return end
	local model = tostring(nat(N.GET_ENTITY_MODEL, e))
	if not D.models[string.upper(string.sub(model, 3))] then return end
	local id = nat(N.DOOR_FROM_ENTITY, e)
	if type(id) ~= "string" or id == "0x0000000000000000" then return end
	id = "0x" .. string.upper(string.sub(id, 3))
	local rec = D.by[id]
	if rec then SLOW.door_bind(rec, e, model) end
end
-- Remembers the object of a door and where the middle of its model is.
function SLOW.door_bind(rec: any, e: any, model: string): ()
	if rec.e ~= e then
		rec.e, rec.model = e, model
		local lo, hi = buffer.create(32), buffer.create(32)
		if pcall(vise.native.call, "0x2FAB58182347222A", "u64,buf,buf->", model, lo, hi) then
			rec.lo = { buffer.readf32(lo, 0), buffer.readf32(lo, 4), buffer.readf32(lo, 8) }
			rec.hi = { buffer.readf32(hi, 0), buffer.readf32(hi, 4), buffer.readf32(hi, 8) }
			rec.mid = { (buffer.readf32(lo, 0) + buffer.readf32(hi, 0)) / 2, (buffer.readf32(lo, 4) + buffer.readf32(hi, 4)) / 2,
				(buffer.readf32(lo, 8) + buffer.readf32(hi, 8)) / 2 }
		end
	end
	-- compare the handle point of the settings list with the real door model
	if rec.lo and not rec.told and rec.kind ~= "vault" then
		rec.told = true
		local r = SLOW.door_listed(rec.id)
		local hx = math.abs(rec.lo[1]) > math.abs(rec.hi[1]) and rec.lo[1] + 0.1 or rec.hi[1] - 0.1
		local wx, wy, wz = nat(N.OFFSET_IN_WORLD, e, hx, (rec.lo[2] + rec.hi[2]) / 2, rec.lo[3] + 1.0)
		local g = r and r.handle
		if type(wx) == "number" and type(wy) == "number" and type(wz) == "number" and math.abs(tonumber(nat(N.DOOR_GET_RATIO, rec.id)) or 0.0) < 0.02
			and not (type(g) == "table" and dist(wx, wy, wz, tonumber(g[1]) or 0, tonumber(g[2]) or 0, tonumber(g[3]) or 0) < 0.15) then
			LOGN.n = 0
			log_(string.format("doors: handle of %s: the door model puts it at { %.2f, %.2f, %.2f }", tostring(rec.name), wx, wy, wz))
		end
	end
end
-- One listed door every 6 frames: its model next to its mark, else what the ray from the mark hits (the 45 m bulk scan matched none).
function SLOW.door_esp_find(ped, x: number, y: number, z: number): ()
	local D = SLOW.DESP
	if SLOW.FR.n % 6 ~= 0 then return end
	for _ = 1, #D.all do
		D.next = (D.next or 0) % #D.all + 1
		local rec = D.all[D.next]
		local m = rec.m
		if not rec.e and type(m.model) == "string" and #m.model > 3 and dist(x, y, z, m.x, m.y, m.z) < 45.0 then
			SLOW.door_claim(nat(N.CLOSEST_OBJ, m.x, m.y, m.z, 2.6, m.model, "0x0000000000000000", false))
			if not rec.e then
				local h = tonumber(m.h) or 0.0
				SLOW.door_claim((SLOW.ray(ped, m.x, m.y, m.z + 0.3, m.x - math.sin(h) * 4, m.y + math.cos(h) * 4, m.z + 0.3)))
			end
			return
		end
	end
end
-- DOOR SCAN. Every door of the map stands in one registry of the game (VISE docs, re-deep/world-doors-1.0.2.1.md): door id ->
-- record with the lock flags and the object. It is only READ here, with vise.memory; no door native is called on unknown objects.
-- Layout of build 1.0.2.1: count block at image+0x7C22880, object pool pointer at image+0xABBE2E8.
SLOW.REG = { wait = 60 } :: any
function SLOW.door_kickable(flags: number?): boolean
	-- all of 0x10C0 must be set: kickable doors read 0x..1FC3 far away and 0x..10C3 close by. A single stray bit (0x01000201) is not enough.
	return flags ~= nil and bit32.band(flags, 0x10C0) == 0x10C0
end
function SLOW.mem(at: number, size: number): any
	local ok, b = pcall((vise :: any).memory.read, at, size)
	return ok and b or nil
end
function SLOW.mem_ptr(b: any, off: number): number
	return buffer.readu32(b, off + 4) * 4294967296 + buffer.readu32(b, off)
end
-- Starts one pass around a point. by_key = the player asked for it: every door in the sphere is written to the log.
function SLOW.door_reg_start(x: number, y: number, z: number, radius: number, by_key: boolean): boolean
	local R = SLOW.REG
	if R.off then return false end
	if not R.base then
		local ok, v = pcall(vise.native.call, "VISE::_GAME_IMAGE_BASE", "->u64")
		R.base = ok and type((vise :: any).memory) == "table" and tonumber(v) or nil
	end
	local head = R.base and SLOW.mem(R.base + 0x7C22880, 16)
	local pool = R.base and SLOW.mem(R.base + 0xABBE2E8, 8)
	local groups, count = head and buffer.readu32(head, 0) or 0, head and buffer.readu32(head, 4) or 0
	local first = head and SLOW.mem_ptr(head, 8) or 0
	local ph = pool and SLOW.mem(SLOW.mem_ptr(pool, 0), 0x38)
	if groups < 1 or groups > 65536 or bit32.band(groups, groups - 1) ~= 0 or count > groups * 16 or first < 65536 or not ph then
		R.off = true
		LOGN.n = 0
		log_(string.format("doors: SCAN UNAVAILABLE in this game / VISE build (image base %s, %d groups, %d doors)", tostring(R.base), groups, count))
		return false
	end
	R.items, R.stride, R.cap = SLOW.mem_ptr(ph, 0), buffer.readu32(ph, 8), buffer.readu32(ph, 12)
	R.slots, R.mask = SLOW.mem_ptr(ph, 0x28), buffer.readu32(ph, 0x30)
	local list = {}
	for g = 0, groups - 1, 15 do
		local n = math.min(15, groups - g)
		local b = SLOW.mem(first + g * 0x110, n * 0x110)
		if b then
			for k = 0, n - 1 do
				for i = 0, 15 do
					local ctrl, at = buffer.readu8(b, k * 0x110 + i), k * 0x110 + 16 + i * 16
					local lo = buffer.readu32(b, at)
					if ctrl < 128 and ctrl == bit32.band(lo, 0x7F) then
						list[#list + 1] = { lo = lo, hi = buffer.readu32(b, at + 4), rec = SLOW.mem_ptr(b, at + 8) }
					end
				end
			end
		end
	end
	R.list, R.at, R.hits, R.key = list, 0, {}, by_key
	R.x, R.y, R.z, R.r = x, y, z, radius
	return true
end
function SLOW.door_reg_step(ped, x: number, y: number, z: number): ()
	local R, D = SLOW.REG, SLOW.DESP
	-- one waiting door per frame: find its object, then its middle, heading and (new doors) the line for the settings file
	local rec = R.queue and table.remove(R.queue)
	if rec then SLOW.door_reg_bind(rec) end
	if not R.list then
		if R.off or CFG.door_scan_auto == false then return end
		R.wait -= 1
		if R.wait > 0 then return end
		R.wait = 300
		if CFG.door_scan_auto ~= false and SLOW.door_near(x, y) then SLOW.door_reg_start(x, y, z, tonumber(CFG.door_esp_range) or 80.0, false) end
		return
	end
	for _ = 1, 120 do
		if R.at >= #R.list then break end
		R.at += 1
		local d = R.list[R.at]
		local b = d.rec > 65536 and SLOW.mem(d.rec, 0x38)
		if b and buffer.readu32(b, 0x10) == d.lo and buffer.readu32(b, 0x14) == d.hi then
			local h = buffer.readu32(b, 0x2C)
			local idx = bit32.band(h, 0x1FFFF)
			local slot = idx < R.cap and SLOW.mem(R.slots + idx * 4, 4)
			local word = slot and buffer.readu32(slot, 0) or 0
			if slot and bit32.band(word, R.mask) == R.mask and bit32.band(word, 0x07FE0000) == bit32.band(h, 0xFFFE0000) then
				local o = SLOW.mem(R.items + idx * R.stride, 0x80)
				if o and buffer.readu8(o, 0x30) == 4 then
					local ox = buffer.readf32(o, 0x70) + 32.0 * buffer.readi16(o, 0x7C)
					local oy = buffer.readf32(o, 0x74) + 32.0 * buffer.readi16(o, 0x7E)
					local oz = buffer.readf32(o, 0x78)
					if dist(R.x, R.y, R.z, ox, oy, oz) <= R.r then
						R.hits[#R.hits + 1] = { id = string.format("0x%08X%08X", d.hi, d.lo), x = ox, y = oy, z = oz, flags = buffer.readu32(b, 0x34) }
					end
				end
			end
		end
	end
	if R.at < #R.list then return end
	-- pass finished
	local total, new, known = #R.list, 0, 0
	R.list = nil
	R.queue = R.queue or {}
	if not R.names then
		local ok, had = pcall(vise.storage.get, "zed_big_door_names")
		R.names = ok and type(had) == "table" and had or {}
	end
	local top = 0
	for _, n in R.names do top = math.max(top, tonumber(n) or 0) end
	for _, d in (type(CFG.doors) == "table" and CFG.doors or {}) do
		if type(d) == "table" and type(d.name) == "string" then top = math.max(top, tonumber(string.match(d.name, "^X(%d+)$")) or 0) end
	end
	local saved = false
	for _, hit in R.hits do
		local r = D.by[hit.id]
		if not r and (R.key or (hit.x + 966) ^ 2 + (hit.y + 1242) ^ 2 < 2500) then
			if not R.names[hit.id] then top += 1 R.names[hit.id] = top saved = true end
			r = { id = hit.id, name = "X" .. tostring(R.names[hit.id]), kind = "new", fresh = true, m = { x = hit.x, y = hit.y, z = hit.z + 1.0, h = 0.0, center = true } }
			D.all[#D.all + 1], D.by[hit.id] = r, r
			D.extra += 1
			new += 1
		end
		if r then
			known += 1
			r.flags, r.ox, r.oy, r.oz = hit.flags, hit.x, hit.y, hit.z
			if R.key then r.report = true end
			if (not r.e or r.report) and not table.find(R.queue, r) then table.insert(R.queue, r) end
		end
	end
	if saved then pcall(vise.storage.set, "zed_big_door_names", R.names) end
	D.passes += 1
	if R.key or new > 0 then
		LOGN.n = 0
		log_(string.format("doors: SCAN of %.0f m around %.1f, %.1f, %.1f: %d door(s), %d new (the game knows %d on the map)", R.r, R.x, R.y, R.z, #R.hits, new, total))
	end
	if R.key then ACQ.tell("Door scan", string.format("%d doors within %d m, %d new", #R.hits, R.r, new), false, string.format("Door scan: %d doors, %d new. The list is in vise.log.", #R.hits, new)) end
end
function SLOW.door_reg_bind(rec: any): ()
	local ok, e = pcall(vise.native.call, "VISE::_POOL_FIND_NEAREST", "i32,f32,f32,f32,f32->h", 2, rec.ox, rec.oy, rec.oz, 0.1)
	if ok and e ~= nil and vise.native.handle_valid(e) then
		SLOW.door_bind(rec, e, tostring(nat(N.GET_ENTITY_MODEL, e)))
		if rec.m.center and rec.kind == "new" then
			local mid = rec.mid or { 0.0, 0.0, 1.0 }
			local cx, cy, cz = nat(N.OFFSET_IN_WORLD, e, mid[1], mid[2], mid[3])
			if type(cx) == "number" and type(cy) == "number" and type(cz) == "number" then rec.m.x, rec.m.y, rec.m.z = cx, cy, cz end
			rec.m.h = tonumber(nat(N.GET_ENTITY_HEADING, e)) or 0.0
		end
	end
	if not rec.fresh and not rec.report then return end
	local listed = SLOW.door_listed(rec.id) ~= nil or rec.kind == "vault"
	local locked = bit32.band(rec.flags or 0, 1) == 1
	LOGN.n = 0
	if listed then
		log_(string.format("doors: scan: %s already in the list, id %s, %s, flags 0x%08X, at %.2f, %.2f, %.2f", rec.name, rec.id, locked and "locked" or "unlocked", rec.flags or 0, rec.ox, rec.oy, rec.oz))
	else
		log_(string.format('doors: scan: NEW, paste into big_one.doors: { id = "%s", name = "%s", use = false, locked = %s, keycard = true, card = 1, snap_gun = true, kick = %s, rammable = false, x = %.3f, y = %.3f, z = %.3f, h = %.4f },',
			rec.id, rec.name, tostring(locked), tostring(not locked or SLOW.door_kickable(rec.flags)), rec.m.x, rec.m.y, rec.m.z, rec.m.h))
		log_(string.format("doors: scan: %s flags 0x%08X, model %s", rec.name, rec.flags or 0, tostring(rec.model)))
	end
	rec.fresh, rec.report = nil, nil
end
function SLOW.door_esp_fill(x: number, y: number, z: number): ()
	local C, D = SLOW.cards, SLOW.DESP
	D.on = CFG.door_esp == true
	if not D.on then D.list = {} return end
	if not D.all then SLOW.door_esp_build() end
	local list, range = {}, tonumber(CFG.door_esp_range) or 80.0
	D.detail = tonumber(CFG.door_esp_label_range) or 12.0
	D.fills = (D.fills or 0) + 1
	for n, rec in D.all do
		local m = rec.m
		local gap = dist(x, y, z, m.x, m.y, m.z)
		if gap >= range or (CFG.door_esp_same_floor == true and math.abs(z - m.z) > 2.5) then
			rec.row = nil
		elseif rec.row and gap > 20.0 and (D.fills + n) % 4 ~= 0 then
			rec.row.d = dist(x, y, z, rec.row.x, rec.row.y, rec.row.z - 0.65)
			list[#list + 1] = rec.row
		else
			local h = tonumber(m.h) or 0.0
			local wx, wy, wz = m.x - math.sin(h) * 0.9, m.y + math.cos(h) * 0.9, m.z + 0.2
			if m.center then wx, wy, wz = m.x, m.y, m.z end
			if rec.e and not (vise.native.handle_valid(rec.e) and nat(N.ENTITY_EXISTS, rec.e) == true) then rec.e = nil end
			if rec.e then
				local mid = rec.mid or { 0.0, 0.0, 1.0 }
				local ox, oy, oz = nat(N.OFFSET_IN_WORLD, rec.e, mid[1], mid[2], mid[3])
				if type(ox) == "number" and type(oy) == "number" and type(oz) == "number" then
					wx, wy, wz = ox, oy, oz
					-- the offset is measured once, while the door still hangs shut
					rec.off = rec.off or { ox - m.x, oy - m.y, oz - m.z }
				end
			end
			local locked = nat(N.DOOR_IS_LOCKED, rec.id) == true
			local ratio = math.abs(tonumber(nat(N.DOOR_GET_RATIO, rec.id)) or 0.0)
			if rec.kind == "vault" then locked = ratio <= 0.08 end -- its lock flag reads "unlocked" while it is shut; only the charge moves it
			local state = ratio > 0.08 and "OPEN" or locked and "LOCKED" or "UNLOCKED"
			local opens, snap = SLOW.door_opens(rec)
			local kicked = rec.kind == "card" and C.forced and C.forced[rec.id] == true and SLOW.door_rule(rec.id).locked ~= false
			if kicked then state = state .. " KICKED" end
			local d = dist(x, y, z, wx, wy, wz)
			local off = rec.off
			list[#list + 1] = { x = wx, y = wy, z = wz + 0.65, d = d, -- above the handle, clear of the prompts
				 open = not (locked and ratio <= 0.08), snap = snap,
				name = rec.name, text = rec.name .. " " .. state, line2 = (locked or rec.kind == "card") and opens or rec.kind == "new" and "NOT IN LIST" or "FREE",
				line3 = string.format("%.1f %.1f %.1f", wx, wy, wz),
				line4 = off and string.format("OFF %.1f %.1f %.1f", off[1], off[2], off[3]) or "OFF ?" }
			rec.row = list[#list]
			-- one full line per door in the log, again only when its state changes (not for the doors the mod leaves alone)
			local mark_state = tostring(locked) .. tostring(kicked == true) .. tostring(rec.off ~= nil)
			if rec.kind ~= "game" and rec.logged ~= mark_state and (rec.e or D.passes > 1) then
				rec.logged = mark_state
				LOGN.n = 0
				log_(string.format("doors: %s id %s %s | opens with: %s | mark %.2f, %.2f, %.2f heading %.2f | door %.2f, %.2f, %.2f | offset %s | object %s", rec.name, rec.id, state,
					list[#list].line2, m.x, m.y, m.z, h, wx, wy, wz, off and string.format("%.2f, %.2f, %.2f", off[1], off[2], off[3]) or "unknown",
					rec.e and tostring(rec.model) or "not matched yet"))
			end
		end
	end
	table.sort(list, function(a, b) return a.d < b.d end)
	D.list = list
end
-- Drawing: the label list is shared with the root script (SLOW.door_esp_data); lib/ZED_Bank_runtime_cop_deployments.luau
-- projects it and draws it in the same HUD callback as the responding-unit ESP (the method that is known to work).
do
	-- This lib's SLOW is the Big One table that inherits the root one; the HUD code reads the root table.
	local mt = getmetatable(SLOW :: any)
	local root = mt and mt.__index
	if type(root) == "table" then root.door_esp_data = SLOW.DESP else log_("doors: no root table for the ESP list") end
end
SLOW.FR = { n = 0 } :: any
SLOW.SNAP = { t = -1000, have = false, said = nil } :: any
function SLOW.snap_have(ped): boolean
	local S = SLOW.SNAP
	-- No os library in this runtime (os is nil): count frames instead (about 2 s at 60 fps).
	local now = SLOW.FR.n
	if now - S.t < 120 then return S.have end
	S.t = now
	local have = false
	local ok, inv = pcall(vise.native.call, "0x5C09919CEC2DCB5D", "h->i32", ped)
	-- The player's inventory id is 0xC0xxxxxx, a NEGATIVE number as i32: only 0 and -1 mean "none".
	local count = 0
	if ok and type(inv) == "number" and inv ~= 0 and inv ~= -1 then
		for _, hidden in { false, true } do
			local ok2, q = pcall(vise.native.call, "0x0368842118780FA2", "i32,u32,b->u64", inv, 0xEE916660, hidden)
			count = math.max(count, ok2 and tonumber(q) or 0)
		end
		have = count > 0
	end
	if S.said ~= have then S.said = have LOGN.n = 0 log_(string.format("cards: snap gun in the inventory: %s (inventory %s, count %s)", tostring(have), tostring(inv), tostring(count))) end
	S.have = have
	return have
end
-- Doors from the scan are listed by the middle of the door only. Their object is what a short ray through that middle hits; it has to
-- be as big as a door leaf and hang next to that spot.
function SLOW.door_object(ped, m: any, x: number, y: number): ()
	local rec = SLOW.DESP.by[m.door_id]
	if not rec or rec.e or not m.center or (rec.ray_t or 0) > SLOW.FR.n then return end
	rec.ray_t = SLOW.FR.n + 30
	local fx, fy = -math.sin(m.h or 0), math.cos(m.h or 0)
	local side = ((x - m.x) * fx + (y - m.y) * fy) >= 0 and 1 or -1
	local e = SLOW.ray(ped, m.x + fx * side * 0.8, m.y + fy * side * 0.8, m.z, m.x - fx * side * 0.4, m.y - fy * side * 0.4, m.z)
	if e == nil or not vise.native.handle_valid(e) then return end
	local model = tostring(nat(N.GET_ENTITY_MODEL, e))
	local w, d, h = SLOW.gar_size(model)
	local ex, ey = nat(N.GET_ENTITY_COORDS, e, true)
	if type(ex) == "number" and math.max(w, d) > 0.6 and math.max(w, d) < 2.6 and h > 1.7 and h < 3.6 and (ex - m.x) ^ 2 + (ey - m.y) ^ 2 < 2.0 then
		SLOW.door_bind(rec, e, model)
	end
end
function SLOW.card_tick(ped, x: number, y: number, z: number): ()
	local C = SLOW.cards
	WP.card = WP.card or { id = nil, vi = 0, text = "", want = false, failed = 0.0 }
	WP.card.want = false
	C.t -= 1
	if SLOW.card_adj then C.t = 60 end
	do
		SLOW.FR.n += 1
		if C.closing and next(C.closing) ~= nil then
			for _, m in C.doors do if C.closing[m.door_id] then SLOW.door_lock(m) end end
		end
		SLOW.door_drive_tick()
		SLOW.door_start_tick(x, y, z)
		SLOW.door_switch_tick(x, y, z)
		SLOW.door_blast_tick(x, y, z)
		SLOW.door_keys(ped, x, y, z)
		-- Kick/ram check every frame for doors within 10 m (the 1 s door loop below was far too slow for the alarm).
		if next(C.shut) ~= nil then
			for _, m in C.doors do
				local id = m.door_id
				if C.shut[id] and not C.open[id] and not (C.forced and C.forced[id]) and math.abs(z - m.z) < 4.0
					and (x - m.x) ^ 2 + (y - m.y) ^ 2 < 100.0 and SLOW.door_rule(id).locked ~= false then
					SLOW.door_forced(ped, m)
				end
			end
		end
		if SLOW.FR.n % 15 == 7 then SLOW.room_esp_fill(x, y, z) end
		if SLOW.FR.n - (SLOW.DESP.at or -100) >= 15 then SLOW.DESP.at = SLOW.FR.n SLOW.door_esp_fill(x, y, z) end
		if SLOW.DESP.on and SLOW.DESP.all and SLOW.door_near(x, y) then
			SLOW.door_esp_find(ped, x, y, z)
		end
		if SLOW.DESP.all then
			local key = CFG.door_scan_key
			if type(key) == "string" and key ~= "" then
				local okk, hit = pcall(vise.input.just_pressed, key)
				if okk and hit == true then SLOW.REG.ask = true end
			end
			if SLOW.REG.ask and not SLOW.REG.list then
				SLOW.REG.ask = nil
				if not SLOW.door_reg_start(x, y, z, tonumber(CFG.door_scan_radius) or 25.0, true) then
					ACQ.tell("Door scan", "Not available in this build", true, "The door scan is not available in this build.")
				end
			end
			SLOW.door_reg_step(ped, x, y, z)
		end
	end
	if C.t <= 0 then
		C.t = 60
		SLOW.card_read()
		SLOW.big_leave(ped, x, y, z)
		SLOW.card_sweep(ped, x, y, z)
		SLOW.door_apply(x, y, z)
		for _, m in C.list do
			local near = dist(x, y, z, m.x, m.y, m.z) < 30.0 and not SLOW.REST.closed
			if SLOW.REST.closed and C.ent[m.kind] then SLOW.card_drop(m.kind) end
			local e = C.ent[m.kind]
			if e and not (vise.native.handle_valid(e) and nat(N.ENTITY_EXISTS, e) == true) then e = nil C.ent[m.kind] = nil end
			if not near then C.try[m.kind] = nil
			elseif not e and not C.have[SLOW.CARD_KIND[m.kind]] and not (m.kind == "s3_card" and C.have.card2) and (C.try[m.kind] or 0) < 3 then
				SLOW.card_spawn(ped, m)
				return
			end
		end
		for _, m in C.doors do
			if dist(x, y, z, m.x, m.y, m.z) < 60.0 then
				local id = m.door_id
				C.forced = C.forced or {}
				local rule = SLOW.door_rule(id)
				if rule.locked == false then C.forced[id] = true end
				-- Kicked doors are caught by the per-frame check above (within 10 m). Farther away a door that reads unlocked only
				-- streamed out and back in: lock it again below instead of raising a false alarm.
				if C.open[id] or C.forced[id] then
					nat(N.DOOR_LOCK_STATE, id, 0)
					nat(N.DOOR_FLAGS, id, true, 1, 0, 0)
				else
					SLOW.door_lock(m)
				end
				SLOW.keypad_tick(ped, m, dist(x, y, z, m.x, m.y, m.z))
				if m.center then C.pos[id] = C.pos[id] or { x = m.x, y = m.y, z = m.z } end
				if not C.pos[id] and dist(x, y, z, m.x, m.y, m.z) < 15.0 then
					local fx, fy = -math.sin(m.h or 0), math.cos(m.h or 0)
					local e, hp = SLOW.ray(ped, m.x, m.y, m.z + 0.3, m.x + fx * 4, m.y + fy * 4, m.z + 0.3)
					if e and hp and nat(N.DOOR_FROM_ENTITY, e) == id then C.pos[id] = hp
					else C.pos[id] = { x = m.x + fx * 0.9, y = m.y + fy * 0.9, z = m.z } end
				end
			end
		end
	end
	for _, m in C.list do
		if C.ent[m.kind] and dist(x, y, z, m.x, m.y, m.z) < 12.0 then
			SLOW.gar_call("0xF206D80B2D261FB3", "v3,i32,i32,i32,f32,f32->", m.x, m.y, m.z + 0.22, 90, 190, 255, 0.7, 3.0)
		end
	end
	if MAP.on or SLOW.CODE.on or SLOW.WIRE.on or SLOW.MIR.on then return end
	if SLOW.REST.closed then return end
	for n, m in C.list do
		local role = SLOW.CARD_KIND[m.kind]
		if not C.have[role] and not (role == "blank" and C.have.card2) and math.sqrt((x - m.x) ^ 2 + (y - m.y) ^ 2) < 1.8 and math.abs(z - m.z) < 1.8 then
			if world_prompt("card", n, { x = m.x, y = m.y, z = m.z, h = 0.0 }, 0.0, 0.15, "TAKE " .. SLOW.CARD_NAME[role], 1 / 60) then
				wp_drop("card")
				C.have[role] = true
				SLOW.card_drop(m.kind)
				LOGN.n = 0
				log_("cards: " .. role .. " taken")
				ACQ.tell(SLOW.CARD_NAME[role], "Taken", true, SLOW.CARD_NAME[role] .. " taken.")
			end
			return
		end
	end
	local box = C.box
	if box and not C.alarm_cut and math.abs(z - box.z) < 1.5 and math.sqrt((x - box.x) ^ 2 + (y - box.y) ^ 2) < 1.4 then
		local fx, fy = -math.sin(box.h or 0), math.cos(box.h or 0)
		if world_prompt("card", 91, { x = box.x + fx * 0.6, y = box.y + fy * 0.6, z = box.z, h = 0.0, grey = SLOW.try_locked("big_wire") }, 0.0, 0.25, SLOW.try_locked("big_wire") and "SYSTEM LOCKED" or "CUT THE ALARM", 1 / 60) and not SLOW.try_locked("big_wire") then
			SLOW.roof_cut(ped, box)
		end
		return
	end
	local rack = C.rack
	if rack and not C.wiped and math.abs(z - rack.z) < 1.5 and math.sqrt((x - rack.x) ^ 2 + (y - rack.y) ^ 2) < 1.4 then
		local fx, fy = -math.sin(rack.h or 0), math.cos(rack.h or 0)
		if world_prompt("card", 92, { x = rack.x + fx * 0.6, y = rack.y + fy * 0.6, z = rack.z, h = 0.0, grey = SLOW.try_locked("big_cctv") }, 0.0, 0.25, SLOW.try_locked("big_cctv") and "SYSTEM LOCKED" or "WIPE THE RECORDINGS", 1 / 60) and not SLOW.try_locked("big_cctv") then
			wp_drop("card")
			nat(N.SET_COORDS, ped, rack.x, rack.y, rack.z, false, false, false, 0.0)
			nat(N.SET_ENTITY_HEADING, ped, rack.h or 0.0)
			SLOW.mir_start(ped, { x = rack.x, y = rack.y, z = rack.z, key = "big_cctv" }, function()
				C.wiped = true
				SLOW.big_wiped(true)
				LOGN.n = 0
				log_("cards: the recordings are wiped in the server room")
				ACQ.tell("Recordings destroyed", "Cloud CCTV wiped", false, "Recordings destroyed.")
			end)
		end
		return
	end
	local off = C.office
	if off and not C.have.card2 and math.abs(z - off.z) < 1.5 and math.sqrt((x - off.x) ^ 2 + (y - off.y) ^ 2) < 1.3 then
		local fx, fy = -math.sin(off.h or 0), math.cos(off.h or 0)
		if not C.have.blank and (C.told_blank or 0) <= SLOW.FR.n then -- once a minute: what is missing and where it lies
			C.told_blank = SLOW.FR.n + 3600
			for _, m in C.list do
				if SLOW.CARD_KIND[m.kind] == "blank" then
					local w = SLOW.where_text(x, y, z, m)
					ACQ.tell("Blank card needed", "It lies " .. w, true, "This computer writes the server card. Find the blank keycard first: " .. w .. ".")
				end
			end
		end
		if world_prompt("card", 90, { x = off.x + fx * 0.6, y = off.y + fy * 0.6, z = off.z, h = 0.0, grey = not C.have.blank or SLOW.try_locked("big_card") }, 0.0, 0.15,
			SLOW.try_locked("big_card") and "SYSTEM LOCKED" or C.have.blank and "WRITE THE SERVER CARD" or "BLANK CARD NEEDED", 1 / 60) and C.have.blank and not SLOW.try_locked("big_card") then
			wp_drop("card")
			nat(N.SET_COORDS, ped, off.x, off.y, off.z, false, false, false, 0.0)
			nat(N.SET_ENTITY_HEADING, ped, off.h or 0.0)
			SLOW.code_start(ped, { x = off.x, y = off.y, z = off.z, key = "big_card" }, function()
				C.have.blank, C.have.card2 = nil, true
				LOGN.n = 0
				log_("cards: blank card written, server access")
				ACQ.tell("SERVER CARD", "Level 2 access", true, "The blank card now has server access.")
			end)
		end
		return
	end
	local best, bd, bn = nil, 1.8, 0
	for n, m in C.doors do
		local q = C.pos[m.door_id]
		local r = SLOW.door_rule(m.door_id)
		if q and not r.button and (r.prompt or not C.open[m.door_id] and not (C.forced and C.forced[m.door_id])) and r.locked ~= false and (r.keycard ~= false or r.snap_gun ~= false or r.prompt or SLOW.locked_custom(r)) and math.abs(z - m.z) < 1.5 then
			local d = math.sqrt((x - q.x) ^ 2 + (y - q.y) ^ 2)
			for _, sl in SLOW.PAD_SLOT do
				local k = C.pad[SLOW.pad_key(m.door_id, sl)]
				if k then d = math.min(d, math.sqrt((x - k.x) ^ 2 + (y - k.y) ^ 2)) end
			end
			if r.prompt and m.center then d = d * 0.6 end -- a garage door is wide: 3 m from its middle still count
			if d < bd then best, bd, bn = m, d, n end
		end
	end
	if not best then return end
	SLOW.door_object(ped, best, x, y)
	local q = C.pos[best.door_id]
	local fx, fy = -math.sin(best.h or 0), math.cos(best.h or 0)
	local side = ((x - q.x) * fx + (y - q.y) * fy) >= 0 and 1 or -1
	local rule = SLOW.door_rule(best.door_id)
	local words = SLOW.door_words(rule)
	if words then
		if math.abs(tonumber(nat(N.DOOR_GET_RATIO, best.door_id)) or 0.0) > 0.5 or (C.drive and C.drive[best.door_id]) then return end -- open or opening
		local g = rule.prompt_at == "handle" and type(rule.handle) == "table" and rule.handle or nil
		local px, py, pz = g and tonumber(g[1]) or best.center and best.x or q.x, g and tonumber(g[2]) or best.center and best.y or q.y, g and tonumber(g[3]) or best.z
		local id = best.door_id
		local ready = C.open[id] == true or (C.forced and C.forced[id] == true) or not SLOW.door_need(rule) -- already unlocked, or nothing asked for
		local holds = not ready and rule.keycard ~= false and SLOW.has_card(best.role)
		if not (ready or holds) and (rule.keycard == false or SLOW.door_native(id)) then return end -- the game's own prompts (snap gun, break open) are there
		local go = ready or holds
		if world_prompt("card", 7000 + bn * 4 + (side > 0 and 1 or 0) + (go and 2 or 0), { x = px + fx * side * 0.2, y = py + fy * side * 0.2, z = pz, h = 0.0, grey = not go }, 0.0, 0.0,
			go and words or SLOW.locked_words(rule, best.role), 1 / 60) and go then
			wp_drop("card")
			SLOW.door_use(best, holds and "the " .. string.lower(SLOW.CARD_NAME[best.role]) .. ", unlocked from now on" or nil)
		end
		return
	end
	local card = rule.keycard ~= false and SLOW.has_card(best.role)
	-- snap_gun = true means the GAME's snap gun with its mini-game. The mod's own instant one only with big_one.snap_gun_instant = true.
	local gun = SLOW.snap_have(ped)
	local snap = CFG.snap_gun_instant == true and not card and rule.snap_gun ~= false and gun
	local have = card or snap
	local name = snap and "SNAP GUN" or (rule.keycard == false and "SNAP GUN" or SLOW.CARD_NAME[best.role])
	local pad = SLOW.pad_side(best, q, fx, fy, side)
	-- The game's own prompts are on this door: nothing from us there. Only a card is still tapped, at the reader next to the door.
	SLOW.door_offered(best) -- only writes to vise.log
	local native = SLOW.door_native(best.door_id)
	if native and not (card and (pad or not gun)) then return end
	local lx, ly = 0.0, 0.0
	if pad then lx, ly = math.sin(pad.h), -math.cos(pad.h) end
	-- anchor points of the settings list: prompt_at, handle, reader, reader2
	local at, given = rule.prompt_at, nil
	if at == "handle" then given = rule.handle
	elseif at == "reader" and not pad then given = rule.reader end
	if at == "door" or at == "handle" then pad = nil end
	if pad and type(rule[pad.slot]) == "table" and pad.door == best.door_id then
		local g = rule[pad.slot]
		if tonumber(g[1]) and tonumber(g[2]) and tonumber(g[3]) then pad = { x = g[1], y = g[2], z = g[3], h = pad.h, slot = pad.slot, door = pad.door } end
	end
	if type(given) ~= "table" or not (tonumber(given[1]) and tonumber(given[2]) and tonumber(given[3])) then given = nil end
	local spot = given and { x = given[1] + fx * side * 0.08, y = given[2] + fy * side * 0.08, z = given[3], h = 0.0 }
		or pad and { x = pad.x + lx * 0.06, y = pad.y + ly * 0.06, z = pad.z, h = 0.0 }
		or { x = q.x + fx * side * 0.15, y = q.y + fy * side * 0.15, z = best.z, h = 0.0 }
	spot.grey = not have
	local hit = world_prompt("card", 1000 + bn * 4 + (side > 0 and 1 or 0) + (pad and 2 or 0) + (given and 5000 or 0), spot,
		0.0, (pad or given) and 0.0 or 0.25, have and ((pad and "TAP " or "USE ") .. name) or (SLOW.locked_custom(rule) or name .. " NEEDED"), 1 / 60)
	if pad and have and not hit and vise.input.just_pressed("F") == true then hit = true log_("cards: F taken directly at the keypad") end
	if hit and have then
		wp_drop("card")
		local function unlock(): ()
			for _, m in C.doors do
				local o = C.pos[m.door_id]
				if m.role == best.role and o and dist(q.x, q.y, best.z, o.x, o.y, m.z) < 2.5 then
					C.open[m.door_id] = true
					nat(N.DOOR_LOCK_STATE, m.door_id, 0)
					nat(N.DOOR_FLAGS, m.door_id, true, 1, 0, 0)
				end
			end
		end
		local to = pad or q
		nat(N.SET_ENTITY_HEADING, ped, math.atan2(-(to.x - x), to.y - y) % (2 * math.pi))
		pcall(anim_once, ped, "gameplay@interaction_prop@ambient@button_press_clerk_shutter@direct", "base", 0.4, unlock, true)
		if not C.open[best.door_id] then unlock() end
		LOGN.n = 0
		ACQ.tell("Door unlocked", snap and "With the snap gun" or best.role == "any" and "With a bank card" or best.role == "card2" and "With the server card" or "With the security card", false, "Door unlocked.")
		C.t = 1
		log_(string.format("cards: %s%s used on %s, locked now: %s", snap and "snap gun instead of " or "", tostring(best.role), SLOW.door_name(best.door_id), tostring(nat(N.DOOR_IS_LOCKED, best.door_id))))
	end
end
SLOW.ICON = { cams = { "0x079C51C137F8B7AF", "0x0851F3CE07336BD8", "0x0DBB54B0E7CB4895", "0x2B4C9BB29B6B2FD2", "0x2FB2CA84ED501FEE", "0x3142D7F86EBD196B",
	"0x3922D4C307C838DF", "0x4B8E332D11BCDE52", "0x8F4D00657C5FF577", "0xA106BF227F316DB5", "0xE3AE032C9DD1E87F", "0xED0081B4F2435A9D", "0xF031198594174B3B" }, n = 0 } :: any
SLOW.LIFT = { t = 0, bright = 5, vault = 0, roof = 6 } :: any
function SLOW.lift_save(): ()
	local L = SLOW.LIFT
	pcall(vise.storage.set, "heist_lift", { id = L.known, level = L.bright, grey = L.grey })
end
function SLOW.lift_floors(on: boolean): ()
	local L = SLOW.LIFT
	if not L.known then return end
	SLOW.gar_call("0x4DF095208267EDC3", "i32->", L.known)
	SLOW.gar_call("0xC40C9383829F8F61", "i32,b->", L.known, not on and L.grey == true)
	for _, f in { L.vault, L.roof } do
		if not on then pcall(vise.native.call, "0x9742203B2FF3D67C", "i32,i32->", L.known, f) end
	end
	L.set = on
end
function SLOW.lift_tick(ped, x: number, y: number, z: number): ()
	local L = SLOW.LIFT
	if (x + 965) ^ 2 + (y + 1240) ^ 2 > 4900 then L.inside, L.cx = false, nil return end
	if not L.read then
		L.read = true
		local ok, d = SLOW.heist_data("heist_lift")
		if ok and type(d) == "table" then
			L.known, L.grey = tonumber(d.id), d.grey == true
			L.bright = tonumber(d.level) or L.bright
		end
	end
	L.t -= 1
	if L.t <= 0 then
		L.t = 10
		local id = tonumber(SLOW.gar_call("0x48E254F24539F00A", "v3->i32", x, y, z)) or 0
		if id == 0 or id == -1 then id = L.known or 0 end
		local inside = id ~= 0 and SLOW.gar_call("0x692C9A9B3B0DACE6", "i32,h->b", id, ped) == true
		L.cx = nil
		if id ~= 0 and (inside or id == L.known) then
			local car = SLOW.gar_call("0x4AA9A66CA9376574", "i32->h", id)
			if type(car) == "string" and vise.native.handle_valid(car) and nat(N.ENTITY_EXISTS, car) == true then
				local cx, cy, cz = nat(N.GET_ENTITY_COORDS, car, true)
				if type(cx) == "number" then L.cx, L.cy, L.cz = cx, cy, cz end
			end
		end
		if inside and not L.inside then
			local f = tonumber(SLOW.gar_call("0x3E6850828449100F", "i32->i32", id))
			L.known = id
			if f and z < 2.5 then L.vault = f elseif f and z > 40 then L.roof = f end
			SLOW.lift_save()
			L.set, L.nag = nil, nil
			LOGN.n = 0
			log_(string.format("elevator: 0x%08X, got in at %.2f, %.2f, %.2f on floor %s, vault is floor %d, roof is floor %d, car at %s", id % 4294967296, x, y, z,
				tostring(f), L.vault, L.roof, L.cx and string.format("%.2f, %.2f, %.2f", L.cx, L.cy, L.cz) or "?"))
		end
		L.inside = inside
		local card = SLOW.cards.have.card1 == true or SLOW.cards.have.card2 == true
		if inside then
			if L.set ~= card then SLOW.lift_floors(card) end
			if not card and not L.nag then L.nag = true ACQ.tell("Security card needed", "For the roof and the vault", true, "Roof and vault need the security card.") end
		elseif L.set == false and card then
			SLOW.lift_floors(true)
		end
	end
	if L.bright <= 0 then return end
	local lx, ly = nil, nil
	if L.inside then lx, ly = L.cx or x, L.cy or y
	elseif L.cx and (x - L.cx) ^ 2 + (y - L.cy) ^ 2 < 64 and math.abs(L.cz - z) < 2.5 then lx, ly = L.cx, L.cy end
	if lx and ly then SLOW.gar_call("0xF206D80B2D261FB3", "v3,i32,i32,i32,f32,f32->", lx, ly, z + 0.85, 255, 214, 165, 0.5 * 1.9 ^ L.bright, 6.0) end
end
SLOW.ROOM = { dots = {}, always = false, t = 0 } :: any
SLOW.ROOM_NAME = { public = "Public room", staff = "Staff only", office = "Office", security = "Security office", server = "Server room", vault = "Vault",
	garage = "Garage", stairs = "Public stairs", backstairs = "Staff stairs", roof = "Roof", outside = "Outside" } :: any
function SLOW.room_load(): any
	local R = SLOW.ROOM
	if R.list then return R.list end
	local ok, d = SLOW.heist_data("heist_rooms")
	R.list = {}
	for _, r in (ok and type(d) == "table" and d or {}) do
		if type(r) == "table" and type(r.pts) == "table" and SLOW.ROOM_NAME[r.kind or ""] then table.insert(R.list, r) end
	end
	return R.list
end
function SLOW.room_at(x: number, y: number, z: number): any
	local best, size = nil, 1e9
	for _, r in SLOW.room_load() do
		local lo, hi = r.z, r.z
		for _, a in r.pts do if a.z then lo, hi = math.min(lo, a.z), math.max(hi, a.z) end end
		if #r.pts >= 3 and z > lo - 1.0 and z < hi + (hi - lo > 1.5 and 0.6 or 2.8) then
			local inside, area, j = false, 0.0, #r.pts
			for i = 1, #r.pts do
				local a, b = r.pts[i], r.pts[j]
				if (a.y > y) ~= (b.y > y) and x < (b.x - a.x) * (y - a.y) / (b.y - a.y) + a.x then inside = not inside end
				area += (b.x + a.x) * (b.y - a.y)
				j = i
			end
			area = math.abs(area) / 2
			if inside and area < size then best, size = r, area end
		end
	end
	return best
end
function SLOW.room_near(x: number, y: number, z: number): any
	local r = SLOW.room_at(x, y, z)
	if r then return r end
	local best, bd = nil, 1.2
	for _, o in SLOW.room_load() do
		if #o.pts >= 3 and z > o.z - 1.5 and z < o.z + 2.8 then
			for i, a in o.pts do
				local b = o.pts[i % #o.pts + 1]
				local dx, dy = b.x - a.x, b.y - a.y
				local t = math.clamp(((x - a.x) * dx + (y - a.y) * dy) / math.max(dx * dx + dy * dy, 0.001), 0, 1)
				local d = math.sqrt((a.x + t * dx - x) ^ 2 + (a.y + t * dy - y) ^ 2)
				if d < bd then best, bd = o, d end
			end
		end
	end
	return best
end
-- BOUNDARY ESP (big_one.room_esp): the outline of every room the guards go by, as dots on the floor in the colour of its kind, plus the police
-- red zone around the bank. The dots stand 12 cm inside their room, so two rooms sharing a wall show two lines. Drawn by the HUD callback
-- of lib/ZED_Bank_runtime_cop_deployments.luau (SLOW.room_esp_data); here only the nearest dots are picked, four times a second.
SLOW.ROOM_ESP = { list = {}, labels = {}, on = false } :: any
function SLOW.room_esp_build(): ()
	local R = SLOW.ROOM_ESP
	R.all = {}
	local function row(kind: string, z: number, pts: any, gap: number, inset: number): ()
		local area = 0.0
		for i, a in pts do
			local b = pts[i % #pts + 1]
			area += a.x * b.y - b.x * a.y
		end
		local s = area >= 0 and 1 or -1 -- which side of an edge is inside
		local dots = {}
		for i, a in pts do
			local b = pts[i % #pts + 1]
			local dx, dy = b.x - a.x, b.y - a.y
			local len = math.sqrt(dx * dx + dy * dy)
			local n = math.max(1, math.floor(len / gap + 0.5))
			for k = 0, len > 0.05 and n - 1 or -1 do
				local t = (k + 0.5) / n
				dots[#dots + 1] = { x = a.x + dx * t - dy / len * s * inset, y = a.y + dy * t + dx / len * s * inset, z = (a.z or z) + ((b.z or z) - (a.z or z)) * t - 0.9, kind = kind }
			end
		end
		R.all[#R.all + 1] = { kind = kind, z = z, dots = dots }
	end
	for _, r in SLOW.room_load() do
		if #r.pts >= 3 then row(r.kind, r.z, r.pts, 0.8, 0.12) end
	end
	local ring = {}
	for i = 1, 48 do ring[i] = { x = -960.6 + 45.0 * math.cos(i / 24 * math.pi), y = -1241.0 + 45.0 * math.sin(i / 24 * math.pi) } end
	row("redzone", 5.6, ring, 3.0, 0.0)
end
-- CARD FINDER (big_one.card_esp): the cards she still needs and the computer that writes the blank one, with distance and floor.
function SLOW.where_text(x: number, y: number, z: number, m: any): string
	local up = m.z - z
	return string.format("%d m, %s", math.floor(math.sqrt((m.x - x) ^ 2 + (m.y - y) ^ 2) + 0.5), up > 2.6 and "upstairs" or up < -2.6 and "downstairs" or "this floor")
end
function SLOW.card_goals(x: number, y: number, z: number): any
	local C, out = SLOW.cards, {}
	if CFG.card_esp ~= true or SLOW.REST.closed then return out end
	for _, m in C.list or {} do
		local role = SLOW.CARD_KIND[m.kind]
		if role and not C.have[role] and not (role == "blank" and C.have.card2) then
			out[#out + 1] = { x = m.x, y = m.y, z = m.z + 0.25, name = SLOW.CARD_NAME[role], text = SLOW.where_text(x, y, z, m) }
		end
	end
	if C.office and C.have.blank and not C.have.card2 then
		out[#out + 1] = { x = C.office.x, y = C.office.y, z = C.office.z + 0.3, name = "CARD WRITER", text = SLOW.where_text(x, y, z, C.office) }
	end
	return out
end
function SLOW.room_esp_fill(x: number, y: number, z: number): ()
	local R = SLOW.ROOM_ESP
	R.items = (x + 960.6) ^ 2 + (y + 1241.0) ^ 2 < 3600.0 and SLOW.card_goals(x, y, z) or {}
	R.on = CFG.room_esp == true
	local root = getmetatable(SLOW :: any)
	root = root and root.__index
	if type(root) == "table" then root.room_esp_data = R end
	if not R.on then R.list, R.labels = {}, {} return end
	if not R.all then SLOW.room_esp_build() end
	local range = tonumber(CFG.room_esp_range) or 25.0
	local list, labels = {}, {}
	for _, r in R.all do
		if math.abs(z - r.z) < 2.6 or r.kind == "redzone" then
			local reach = r.kind == "redzone" and 60.0 or range
			local near = nil
			for _, d in r.dots do
				local gap = math.sqrt((d.x - x) ^ 2 + (d.y - y) ^ 2)
				if gap < reach then
					d.d = gap
					list[#list + 1] = d
					if not near or gap < near.d then near = d end
				end
			end
			if near and near.d < 14.0 then labels[#labels + 1] = { x = near.x, y = near.y, z = near.z + 1.0, d = near.d, kind = r.kind, name = r.kind == "redzone" and "Red zone" or SLOW.ROOM_NAME[r.kind] } end
		end
	end
	table.sort(list, function(a, b) return a.d < b.d end)
	table.sort(labels, function(a, b) return a.d < b.d end)
	R.list, R.labels = list, labels
	local here = SLOW.room_near(x, y, z)
	local free = SLOW.eye_zone(x, y, z)
	R.here, R.free = here and here.kind or nil, free
	R.name = here and SLOW.ROOM_NAME[here.kind] or "No room"
	if not R.told then
		R.told = true
		LOGN.n = 0
		log_(string.format("boundary ESP: %d rooms mapped, %d dots near her, she is in: %s (%s)", #R.all - 1, #list, R.name, free and "allowed" or "restricted"))
	end
end
SLOW.BIG_BADGE = { n = 0, room = nil, st = { alarm = false, cctv = false, drill = nil } } :: any
function SLOW.big_badges(x: number, y: number, z: number): ()
	local B, C = SLOW.BIG_BADGE, SLOW.cards
	B.n -= 1
	if B.n <= 0 then
		B.n = 15
		local r = SLOW.room_near(x, y, z)
		B.room = r and r.kind ~= "outside" and r or nil
		B.vi = nil
		local _, vi = nearest_vault(x, y, z, 150.0)
		local v, b = vi and VAULTS[vi], C.box
		if v and b and #SLOW.room_load() > 0 and (v.door.x - b.x) ^ 2 + (v.door.y - b.y) ^ 2 < 2500 then B.vi = vi end
	end
	if not B.room and B.vi then STATUS.badges = nil end
	if not B.room or not CFG.status_badges or not UI then return end
	B.st.alarm = C.alarm_cut ~= true and not (B.vi and S.alarm_off[B.vi])
	B.st.cctv = C.wiped ~= true and not (B.vi and S.footage_off[B.vi])
	B.st.drill = CFG.kit_required and (KIT.drill and KIT.charges or -1) or nil
	STATUS.badges = B.st
end
SLOW.NPC = { live = {}, t = 0, show = true } :: any
SLOW.NPC_TYPES = {
	guard = { "Guard", { "s_m_x_aa_securityguardbank_00", "s_f_x_aa_securityguardbank_00", "s_m_x_aa_securityguard_00", "s_f_x_aa_securityguard_00",
		"s_m_x_aa_privatesecurityhighend_00", "g_m_m_penthouse_security_00" }, "stand_guard_unarmed" },
	patrol = { "Walking guard", { "s_m_x_aa_securityguardbank_00", "s_f_x_aa_securityguardbank_00", "s_m_x_aa_securityguard_00", "s_f_x_aa_securityguard_00",
		"s_m_x_aa_privatesecurityhighend_00", "g_m_m_penthouse_security_00" }, "stand_guard_unarmed" },
	teller = { "Bank teller", { "s_f_x_aa_banktellerhigh_00", "s_m_x_aa_banktellerhigh_00", "s_f_x_aa_banktellermid_00", "s_m_x_aa_banktellermid_00",
		"s_f_x_aa_banktellerlow_00", "s_m_x_aa_banktellerlow_00" }, "stand_wait" },
	office = { "Office worker", { "s_f_x_aa_officeworkermid_00", "s_m_x_aa_officeworkermid_00", "a_f_m_aa_corporate_formal_mixed_high_00",
		"a_m_m_aa_corporate_formal_mixed_high_00", "s_f_x_aa_officeworkercasual_00", "s_m_x_aa_officeworkercasual_00", "s_f_x_aa_cleaner_00" }, "stand_wait" },
	customer = { "Customer", { "a_f_x_aa_daywearelegant_mixed_mixed_high_00", "a_m_x_aa_daywearelegant_mixed_mixed_high_00", "a_f_x_aa_genpop_casual_mixed_mid_00",
		"a_m_x_aa_genpop_casual_mixed_mid_00", "a_f_x_aa_shopping_mixed_mixed_high_00", "a_m_x_aa_shopping_mixed_mixed_high_00",
		"a_m_x_aa_tourist_mixed_mixed_mid_00" }, "stand_wait" },
	swat = { "SWAT", { "s_m_x_aa_armoredswat_00", "s_m_x_aa_lightarmoredswat_00" }, "stand_guard_rifle" },
} :: any
function SLOW.npc_load(): any
	local P = SLOW.NPC
	if P.list then return P.list end
	local ok, d = SLOW.heist_data("heist_npcs")
	P.list = {}
	if ok and type(d) == "table" then
		if d.show == false then P.show = false end
		P.react = d.react == true
		if P.react then P.walk = true end
		for _, n in (type(d.list) == "table" and d.list or {}) do
			if type(n) == "table" and type(n.x) == "number" and SLOW.NPC_TYPES[n.kind or ""] then
				if n.chair and not n.chair.m then n.chair.m = "0x9C964090313290C2" end
				table.insert(P.list, n)
			end
		end
		-- Customers used to stand frozen where they spawned. Give each one a loop through the OTHER customers' spots
		-- (all standing places in the lobby, so the nav-mesh path is known good) and back home. Tellers, guards and
		-- office staff are untouched: tellers keep their banking posts. Switch: big_one.wander_customers.
		if CFG.wander_customers ~= false then
			local spots = {}
			for _, n in P.list do
				if n.kind == "customer" and not n.chair and not n.route then spots[#spots + 1] = n end
			end
			for i, n in spots do
				local route = {}
				for k = 1, math.min(3, #spots - 1) do
					local o = spots[(i + k * 3 - 1) % #spots + 1]
					if o ~= n then route[#route + 1] = { x = o.x, y = o.y, z = o.z } end
				end
				if #route > 0 then n.route = route end
			end
		end
	end
	return P.list
end
function SLOW.npc_looks(n: any): any return SLOW.NPC_TYPES[n.kind][2] end
function SLOW.npc_name(n: any): string
	local k, all = 0, SLOW.npc_load()
	for _, o in all do
		if o.kind == n.kind then k += 1 end
		if o == n then break end
	end
	return SLOW.NPC_TYPES[n.kind][1] .. " " .. k
end
function SLOW.npc_ok(e: any): boolean
	return e ~= nil and vise.native.handle_valid(e) and nat(N.ENTITY_EXISTS, e) == true
end
function SLOW.npc_drop(n: any): ()
	local L = SLOW.NPC.live[n]
	SLOW.NPC.live[n] = nil
	if L and SLOW.npc_ok(L.e) then pcall(vise.native.call, "PED::DELETE_PED", "buf->", buffer.fromstring(L.e)) end
end
function SLOW.npc_act(n: any): ()
	local L = SLOW.NPC.live[n]
	if not L or not SLOW.npc_ok(L.e) then return end
	if n.chair then
		SLOW.npc_seat(n)
		SLOW.npc_sit_pose(n, L)
		return
	end
	L.sit = nil
	nat(N.CLEAR_TASKS, L.e, false, false)
	nat(N.SET_COORDS, L.e, n.x, n.y, n.z, false, false, false, 0.0)
	nat(N.SET_ENTITY_HEADING, L.e, n.h)
	local act = n.act or SLOW.NPC_TYPES[n.kind][3]
	nat(N.FREEZE, L.e, false)
	if act == "still" then
		SLOW.gar_call("0x126CE6A66E641EC1", "h,i32->", L.e, -1)
	else
		SLOW.gar_call("0xEDD6EAB0ADB4ABC9", "h,u32,i32,b,u32,f32,b->", L.e, vise.joaat(act), -1, true, 0, n.h, false)
	end
end
SLOW.SIT = {
	desk = { f = "ambient@scenarios@itemuse@sit@chair@attable@feettogether@handsontable@female_a@average@base",
		m = "ambient@scenarios@itemuse@sit@chair@attable@feettogether@handsontable@male_a@average@base" },
	easy = { f = "ambient@scenarios@itemuse@sit@chair@leanback@legscrossed@rlegoverlleg@bhandsonbthighs@female_a@base",
		m = "ambient@scenarios@itemuse@sit@chair@leanback@feettogether@bhandsonbthighs@male_a@base" },
} :: any
function SLOW.npc_seats(): any
	local P = SLOW.NPC
	if not P.seats then
		local ok, d = SLOW.heist_data("heist_seats")
		P.seats = ok and type(d) == "table" and d or {}
		for k, o in table.clone(P.seats) do if type(o) ~= "table" or (o.u == 1 and o.f == 0 and o.s == 0) then P.seats[k] = nil end end
	end
	return P.seats
end
function SLOW.npc_seat(n: any): ()
	local c = n.chair
	local o = SLOW.npc_seats()[c.m or "any"] or { f = 0.0, s = 0.0, u = 0.0, t = 0.0 }
	local fx, fy = -math.sin(c.h), math.cos(c.h)
	n.x, n.y, n.z = c.x + fx * o.f + fy * o.s, c.y + fy * o.f - fx * o.s, c.z + o.u
	n.h = (c.h + o.t) % (2 * math.pi)
end
function SLOW.npc_head(e: any): number?
	local ok, i = pcall(nat, N.PED_BONE, e, 31086)
	if not ok or type(i) ~= "number" or i < 0 then return nil end
	local ok2, _, _, bz = pcall(vise.native.call, "0xCB97E35A7D305AF1", "h,i32->v3", e, i)
	local _, _, z = nat(N.GET_ENTITY_COORDS, e, true)
	if not ok2 or type(bz) ~= "number" or type(z) ~= "number" or bz == 0 then return nil end
	return bz - z
end
function SLOW.npc_sit_pose(n: any, L: any): ()
	local looks = SLOW.npc_looks(n)
	local name = looks[((n.look or 1) - 1) % #looks + 1]
	local woman = string.sub(name, 2, 4) == "_f_"
	local act = n.act or (n.kind == "customer" and "sit_chair" or "sit_chair_atdesk_computer")
	local set = act == "sit_chair" and SLOW.SIT.easy or SLOW.SIT.desk
	local dh, ch = vise.joaat(woman and set.f or set.m), vise.joaat("base")
	nat(N.REQ_ANIM_DICT, dh)
	for _ = 1, 120 do
		if nat(N.ANIM_DICT_LOADED, dh) == true then break end
		vise.wait(0)
	end
	LOGN.n = 0
	if nat(N.ANIM_DICT_LOADED, dh) ~= true then log_("people: " .. SLOW.npc_name(n) .. ": the sitting pose did not load") return end
	L.dh, L.ch = dh, ch
	local ways = { "clip, held", "clip, free", "clip, whole body", "scenario" }
	local first = SLOW.SIT.way or 1
	for k = 0, #ways - 1 do
		local w = (first - 1 + k) % #ways + 1
		if not SLOW.npc_ok(L.e) then return end
		nat(N.CLEAR_TASKS, L.e, false, false)
		nat(N.FREEZE, L.e, w == 1)
		nat(N.SET_COORDS, L.e, n.x, n.y, n.z, false, false, false, 0.0)
		nat(N.SET_ENTITY_HEADING, L.e, n.h)
		local sure = SLOW.SIT.way == w
		for _ = 1, sure and 8 or 25 do vise.wait(0) end
		if not SLOW.npc_ok(L.e) then return end
		local h0 = L.stand or SLOW.npc_head(L.e)
		if h0 and h0 > 0.5 then L.stand = h0 end
		if w == 4 then
			SLOW.gar_call("0xEDD6EAB0ADB4ABC9", "h,u32,i32,b,u32,f32,b->", L.e, vise.joaat(act), -1, true, 0, n.h, false)
		else
			local prm = anim_params(dh, ch, { name = "sit", dur = -1, flags = 1 })
			if w == 3 then
				buffer.writef32(prm, 0x50, -1.0)
				buffer.writeu32(prm, 0x38, 9)
			end
			nat(N.PLAY_SCRIPTED_ANIM, L.e, prm)
		end
		if sure and w < 4 then
			vise.wait(0)
			L.sit = true
			return
		end
		local on1, on2 = false, false
		for f = 1, 70 do
			vise.wait(0)
			if f == 15 and w < 4 then on1 = nat(N.IS_PLAYING_ANIM, L.e, dh, ch, 3) == true end
		end
		if not SLOW.npc_ok(L.e) then return end
		if w < 4 then on2 = nat(N.IS_PLAYING_ANIM, L.e, dh, ch, 3) == true end
		local h1 = SLOW.npc_head(L.e)
		local _, _, z1 = nat(N.GET_ENTITY_COORDS, L.e, true)
		local low = h1 ~= nil and h1 < (L.stand or 0.65) - 0.15
		LOGN.n = 0
		log_(string.format("people: %s (%s), sitting by %s: playing %s, then %s; head %.2f before, %.2f after, body moved %.2f: %s", SLOW.npc_name(n), woman and "woman" or "man",
			ways[w], tostring(on1), tostring(on2), h0 or -9, h1 or -9, (tonumber(z1) or n.z) - n.z, low and "sits" or h1 == nil and on2 and "sits, as far as I can tell" or "does not sit"))
		if low or (h1 == nil and on2) then
			SLOW.SIT.way = w
			L.sit = w < 4
			return
		end
	end
	SLOW.say_dev(SLOW.npc_name(n) .. " does not sit yet. Written to vise.log.")
end
function SLOW.npc_sit_again(n: any, L: any, now: boolean?): ()
	if not L.sit or not L.dh or not SLOW.npc_ok(L.e) then return end
	local prm = anim_params(L.dh, L.ch, { name = "sit", dur = -1, flags = SLOW.SIT.way == 3 and 9 or 1 })
	if SLOW.SIT.way == 3 then buffer.writef32(prm, 0x50, -1.0) end
	if now then buffer.writef32(prm, 0x20, 0.0) buffer.writef32(prm, 0x50, 0.0) end
	nat(N.PLAY_SCRIPTED_ANIM, L.e, prm)
end
function SLOW.npc_find(ped, n: any, key: string, ours: boolean): any
	local function taken(e: any): boolean
		for _, L in SLOW.NPC.live do if L.e == e then return true end end
		return e == ped
	end
	for _, o in SLOW.scan_near(ped, n.x, n.y, n.z, 1.6) do
		if "0x" .. string.upper(string.sub(o.m, 3)) == key and not taken(o.e) and (not ours or nat(N.IS_MISSION_ENT, o.e) == true) then return o.e end
	end
	local out = buffer.create(16)
	local ok, hit = pcall(vise.native.call, "PED::GET_CLOSEST_PED", "v3,f32,b,b,buf,b,b,b,b->b", n.x, n.y, n.z, 1.6, true, true, out, false, false, false, false)
	if ok and hit == true then
		local e = buffer.tostring(out)
		if vise.native.handle_valid(e) and not taken(e) and SLOW.model_of(e) == key and (not ours or nat(N.IS_MISSION_ENT, e) == true) then return e end
	end
	return nil
end
function SLOW.npc_spawn(ped, n: any): ()
	local P = SLOW.NPC
	local L = P.live[n] or { try = 0 }
	P.live[n] = L
	L.try += 1
	local looks = SLOW.npc_looks(n)
	local name = looks[((n.look or 1) - 1) % #looks + 1]
	local key = "0x" .. string.upper(string.sub(tostring(vise.mm3_64(name)), 3))
	nat(N.REQ_MODEL, key, false)
	for _ = 1, 180 do
		if nat(N.MODEL_LOADED, key) == true then break end
		vise.wait(0)
	end
	local loaded, why = nat(N.MODEL_LOADED, key) == true, ""
	L.e = SLOW.npc_find(ped, n, key, true)
	if loaded and not L.e then
		local ok, yes = pcall(vise.native.call, "VISE::_CREATE_PED", "u64,v3,f32->i32", key, n.x, n.y, n.chair and n.chair.z or n.z - 1.0, n.h)
		why = ok and tostring(yes) or tostring(yes)
		if ok and yes == 1 then
			for f = 1, 180 do
				vise.wait(0)
				if f % 2 == 0 then L.e = SLOW.npc_find(ped, n, key, false) end
				if L.e then break end
			end
		end
	end
	pcall(vise.native.call, "STREAMING::SET_MODEL_AS_NO_LONGER_NEEDED", "u64->", key)
	LOGN.n = 0
	log_(string.format("people: %s (%s) at %.2f, %.2f, %.2f: %s", SLOW.npc_name(n), name, n.x, n.y, n.z,
		L.e and "there" or not loaded and "the look did not load" or "did not spawn, answer " .. why))
	if L.e and P.live[n] ~= L then
		pcall(vise.native.call, "PED::DELETE_PED", "buf->", buffer.fromstring(L.e))
		return
	end
	if not L.e then return end
	L.try = 0
	nat(N.SET_VISIBLE, L.e, true)
	SLOW.gar_call("0xE2618458F20896D4", "h,i32,b->", L.e, 255, false)
	pcall(vise.native.call, "ENTITY::SET_ENTITY_AS_MISSION_ENTITY", "h,b,b->", L.e, true, true)
	-- Everybody keeps the game's own reactions (greeting, provoking, being bumped), also on a chair: npc_tick seats them again when needed.
	SLOW.gar_call("0x9268240B607556B2", "h,b->", L.e, false)
	SLOW.npc_act(n)
end
function SLOW.npc_near(ped, r: number, kind: string?): any
	local x, y, z = nat(N.GET_ENTITY_COORDS, ped, true)
	local best, bd = nil, r
	for _, n in SLOW.npc_load() do
		local d = dist(x, y, z, n.x, n.y, n.z)
		if d < bd and (not kind or n.kind == kind) then best, bd = n, d end
	end
	return best
end
function SLOW.npc_walk(n: any, L: any, dt: number): ()
	local route = n.route or {}
	if #route == 0 then return end
	if not L.i then L.i, L.wait, L.go = 1, 0.0, nil end
	local q = L.i > #route and n or route[L.i]
	local ex, ey, ez = nat(N.GET_ENTITY_COORDS, L.e, true)
	if type(ex) ~= "number" then return end
	if L.wait > 0 then L.wait -= dt return end
	if not L.go then
		L.go, L.sx, L.sy = 0.0, ex, ey
		nat(N.CLEAR_TASKS, L.e, false, false)
		local ok, why = pcall(vise.native.call, "0x8705C177A43BB734", "h,v3,f32,h,b,u32,f32->", L.e, q.x, q.y, q.z, 1.0, string.rep("\0", 16), false, 0, -1.0)
		if not ok then log_("people: walking order failed: " .. tostring(why)) end
	end
	L.go += dt
	local there = math.sqrt((ex - q.x) ^ 2 + (ey - q.y) ^ 2) < 1.0
	if there or L.go > 45.0 or (L.go > 6.0 and L.go < 6.5 and math.sqrt((ex - L.sx) ^ 2 + (ey - L.sy) ^ 2) < 0.4) then
		LOGN.n = 0
		if L.said == nil or not there then L.said = true log_(string.format("people: %s %s point %d after %.0f s", SLOW.npc_name(n), there and "reached" or "did not get to", L.i, L.go)) end
		if not there and not L.told then L.told = true SLOW.say_dev(SLOW.npc_name(n) .. " can't get to point " .. L.i .. ".") end
		L.i, L.go, L.wait = L.i % (#route + 1) + 1, nil, there and 3.0 or 1.0
		if there and n.kind ~= "patrol" and n.kind ~= "guard" then
			L.wait = 5.0 + math.random() * 9.0
			local act = n.act or SLOW.NPC_TYPES[n.kind][3]
			if act ~= "still" then
				SLOW.gar_call("0xEDD6EAB0ADB4ABC9", "h,u32,i32,b,u32,f32,b->", L.e, vise.joaat(act), -1, true, 0, tonumber(nat(N.GET_ENTITY_HEADING, L.e)) or n.h, false)
			end
		end
	end
end
SLOW.EYE = { t = 0.0, shot = 0.0, count = 0, dead = {}, seen_t = 0.0, away = 0.0 } :: any
SLOW.EYE_FREE = { public = true, stairs = true, outside = true }
SLOW.EYE_GUARD = { guard = true, patrol = true, swat = true }
-- The ped's own voice: PLAY_PED_AMBIENT_SPEECH_NATIVE with the request layout from the VISE doc ambient-speech-1.0.2.1.md.
-- Contexts heard in game (doc, section 3): taunt 0x7544FF0B, insult 0xA2BF3AD2. The ped needs an ambient voice; a ped
-- whose voice bank lacks the context stays silent, which the game does not report.
SLOW.VOICE = { taunt = 0x7544FF0B, insult = 0xA2BF3AD2 } :: any
function SLOW.speak(who: any, context: number): any
	if CFG.ped_voices == false then return nil end
	local L = SLOW.NPC.live[who]
	if not L or not SLOW.npc_ok(L.e) then return nil end
	local req = buffer.create(0x48)
	buffer.writeu32(req, 0x10, context)
	buffer.writeu32(req, 0x14, 1)
	buffer.writei32(req, 0x18, -1)
	buffer.writeu32(req, 0x1C, 0xA7D938A5)
	buffer.writeu32(req, 0x24, 4)
	buffer.writeu32(req, 0x28, 2)
	buffer.writeu32(req, 0x40, 2)
	buffer.writeu32(req, 0x44, 0x00010101)
	local ok, res = pcall(vise.native.call, "0xD72BDB9D71FB0122", "h,buf->b", L.e, req)
	SLOW.VOICE.n = (SLOW.VOICE.n or 0) + 1
	if SLOW.VOICE.n <= 6 then LOGN.n = 0 log_(string.format("people: %s speaks (context 0x%08X): call %s, answer %s", SLOW.npc_name(who), context, tostring(ok), tostring(res))) end
	return ok and res == true
end
-- TALKING TO PEOPLE is left to the game (Greet / Provoke, its own answers, faces and gestures): no lines, subtitles or orders from the mod.
-- This only reads and logs, so a silent person can be explained: may he be talked to, has he a voice, did the game let him respond.
SLOW.TALK = { told = 0 } :: any
function SLOW.npc_talk(ped, x: number, y: number, z: number): ()
	local T, best, bd = SLOW.TALK, nil, 3.0
	if T.told >= 40 then return end
	for n, L in SLOW.NPC.live do
		if L.e and SLOW.npc_ok(L.e) then
			local ex, ey, ez = nat(N.GET_ENTITY_COORDS, L.e, true)
			if type(ex) == "number" and math.abs(ez - z) < 1.8 then
				local d = math.sqrt((ex - x) ^ 2 + (ey - y) ^ 2)
				if d < bd then best, bd = n, d end
			end
		end
	end
	if not best then return end
	local L = SLOW.NPC.live[best]
	if not L.asked then
		L.asked = true
		T.told += 1
		LOGN.n = 0
		log_(string.format("people: %s: the game lets her talk to him: %s, voice: %s, speech off: %s", SLOW.npc_name(best),
			tostring(SLOW.gar_call("0xFD2A24DE2B008690", "h->b", L.e)), -- _GET_IS_PED_ALLOWED_TO_INTERACT
			tostring(SLOW.gar_call("0xAB0564C417F0A05F", "h->u64", L.e)), -- GET_AMBIENT_VOICE_NAME_HASH, zero = no voice
			tostring(SLOW.gar_call("0x95D3C0006CD3D2F6", "h->b", L.e)))) -- IS_AMBIENT_SPEECH_DISABLED
	end
	local how = SLOW.gar_call("0x14C1554868ED714E", "h,h->b", L.e, ped) == true and "greeting" -- GET_IS_PED_RESPONDING_TO_POSITIVE_INTERACTION
		or SLOW.gar_call("0x1991F7DB3CDE4539", "h,h->b", L.e, ped) == true and "provocation" or nil -- ..._NEGATIVE_INTERACTION
	local line = how and tonumber(SLOW.gar_call("0x56C92433B5671DD7", "h->u32", L.e)) or 0 -- _GET_PLAYING_SPEECH_CONTEXT
	if how and (L.resp ~= how or (line ~= 0 and L.line ~= line)) then
		T.told += 1
		LOGN.n = 0
		log_(string.format("people: %s responds to her %s (game), says 0x%08X", SLOW.npc_name(best), how, line))
		L.line = line
	end
	L.resp = how
end
-- A warning is only the ped's own game voice (no subtitle): the harder line first when she was warned before.
function SLOW.eye_say(who: any, hard: boolean): ()
	local V = SLOW.VOICE
	if not SLOW.speak(who, hard and V.insult or V.taunt) then SLOW.speak(who, hard and V.taunt or V.insult) end
end
function SLOW.eye_reset(why: string): ()
	local E, P = SLOW.EYE, SLOW.NPC
	for _, n in SLOW.npc_load() do SLOW.npc_drop(n) end
	P.live, P.t = {}, 0
	E.alarm, E.who, E.count, E.dead, E.grace, E.seen_t, E.shot = nil, nil, 0, {}, nil, 0.0, 0.0
	E.call, E.last = nil, nil
	LOGN.n = 0
	log_("eyes: back to normal, " .. why)
end
function SLOW.eye_zone(x: number, y: number, z: number): (boolean, string)
	local r = SLOW.room_near(x, y, z)
	if r then return SLOW.EYE_FREE[r.kind] == true, r.kind end
	return z > 3.0 and z < 8.0, "no room"
end
-- Lets a seated guard go. He sits frozen in a looping clip (that is what holds him on the chair), so nothing the game wants him
-- to do can start until the clip has blended out and he is unfrozen. The chair stops colliding, or he would stay wedged in it.
function SLOW.npc_rise(n: any, L: any, why: string): boolean
	if not L.sit or not SLOW.npc_ok(L.e) then return false end
	L.sit, L.rise, L.up = nil, 0.5, true
	local c = n.chair
	if c and c.m then
		local seat = nat(N.CLOSEST_OBJ, c.x, c.y, c.z, 1.0, c.m, "0x0000000000000000", false)
		if seat ~= nil and vise.native.handle_valid(seat) then
			nat(N.FREEZE, seat, true)
			nat(N.SET_COLLISION, seat, false, false, false)
		end
	end
	nat(N.STOP_ANIM_TASK, L.e, L.dh, L.ch, 0.4)
	nat(N.FREEZE, L.e, false)
	LOGN.n = 0
	log_("people: " .. SLOW.npc_name(n) .. " gets up from the chair (" .. why .. ")")
	return true
end
function SLOW.eye_order(ped, n: any, L: any): ()
	if not SLOW.npc_ok(L.e) then return end
	local guard = SLOW.EYE_GUARD[n.kind] == true
	-- A guard still falling or on the floor after a punch is not ordered yet (the alarm loop asks again every 0.15 s):
	-- clearing his tasks mid-fall made him snap upright. Once he is up, the combat task replaces his old one smoothly.
	if guard and SLOW.gar_call("0xA7E3A4AAB81B1688", "h->b", L.e) == true then return end
	if guard and (L.rise or SLOW.npc_rise(n, L, "alarm")) then return end -- ordered as soon as he stands
	local calm = L.sit
	L.busy, L.sit, L.order_t = true, nil, 6.0
	nat(N.FREEZE, L.e, false)
	if not guard then nat(N.CLEAR_TASKS, L.e, false, false) end
	if SLOW.EYE_GUARD[n.kind] then
		SLOW.gar_call("0x9268240B607556B2", "h,b->", L.e, false)
		if not L.gun then
			L.gun = true
			pcall(vise.native.call, "WEAPON::_GIVE_WEAPON_COLLECTION_TO_PED", "h,u32,u32->", L.e, 0xADBC0C67, 0x066532DD)
		end
		L.mode, L.lost, L.look, L.goal = "ready", 0.0, 0.0, nil -- what he does now is decided in eye_hunt, by what he can see
	elseif calm or math.random() < 0.35 then
		pcall(vise.native.call, "TASK::TASK_COWER", "h,i32,h,i32->", L.e, -1, ped, 0)
	else
		pcall(vise.native.call, "TASK::TASK_FLEE_PED", "h,h,i32,u64->", L.e, ped, 0, "0x0000000000000000")
	end
end
-- A guard after the alarm: the model of the responding officers at the other banks (lib/ZED_Bank_runtime_cop_deployments.luau, pursuit).
--   sees her          -> handed to the game's own police AI ONCE (alert, keep task, combat). Never ordered again while engaged: repeating the
--                        order restarted the task, and the game's curious / search / engage states never ran.
--   sight lost        -> the game keeps searching on its own for guard_lost_seconds, then the pursuit is over
--   pursuit over      -> investigates where she was last seen or heard, then searches the area around it
--   stars cleared     -> after guard_calm_seconds back to his post; from then on he only attacks in restricted areas
-- A guard who has not seen her is never ordered to fight (that made them shoot at walls).
function SLOW.eye_go(L: any, x: number, y: number, z: number, pace: number): ()
	local ok, why = pcall(vise.native.call, "0x8705C177A43BB734", "h,v3,f32,h,b,u32,f32->", L.e, x, y, z, pace, string.rep("\0", 16), false, 0, -1.0)
	if not ok then log_("eyes: search order failed: " .. tostring(why)) end
end
function SLOW.eye_hunt(ped, n: any, L: any, x: number, y: number, z: number, ex: number, ey: number, ez: number, step: number, free: boolean): ()
	local E = SLOW.EYE
	L.look = (L.look or 0) - step
	if L.look > 0 then return end
	L.look = 0.3
	if SLOW.gar_call("0xA7E3A4AAB81B1688", "h->b", L.e) == true then return end -- falling or on the floor
	local calm = E.starred == true and (E.clear or 0) >= (tonumber(CFG.guard_calm_seconds) or 8.0)
	local dx, dy = x - ex, y - ey
	local d = math.sqrt(dx * dx + dy * dy)
	local sees = false
	if d < (tonumber(CFG.guard_sight_range) or 45.0) and math.abs(z - ez) < 4.0 and not (calm and free) then
		local h = tonumber(nat(N.GET_ENTITY_HEADING, L.e)) or 0.0
		if L.mode == "engaged" or d < 8.0 or (dx * -math.sin(h) + dy * math.cos(h)) / d > 0.0 then
			local ok, clear = pcall(vise.native.call, "ENTITY::HAS_ENTITY_CLEAR_LOS_TO_ENTITY", "h,h,b,b->b", L.e, ped, true, true)
			sees = ok and clear == true
		end
	end
	local name = SLOW.npc_name(n)
	if sees then
		E.last, L.lost = { x = x, y = y, z = z }, 0.0
		local hand = L.mode ~= "engaged"
		if not hand then
			-- only if the game itself dropped the fight for 5 s although he sees her
			local ok, on = pcall(vise.native.call, "PED::IS_PED_IN_COMBAT", "h,h->b", L.e, ped)
			L.idle = ok and on ~= true and (L.idle or 0) + 0.3 or 0.0
			hand = L.idle >= 5.0
		end
		if hand then
			pcall(vise.native.call, "PED::SET_PED_ALERTNESS", "h,i32->", L.e, 3)
			pcall(vise.native.call, "PED::SET_PED_KEEP_TASK", "h,b->", L.e, true)
			pcall(vise.native.call, "PED::SET_PED_MOVE_RATE_OVERRIDE", "h,f32->", L.e, 1.0)
			local ok, why = pcall(vise.native.call, "TASK::TASK_COMBAT_PED", "h,h,u32,i32,i32,i32->", L.e, ped, 0, 0, 0, 0)
			LOGN.n = 0
			log_(ok and string.format("eyes: %s sees her at %.0f m, the game's police AI takes over%s", name, d, L.mode == "engaged" and " again" or "") or "eyes: fighting order failed: " .. tostring(why))
			L.mode, L.idle, L.goal = "engaged", 0.0, nil
		end
		return
	end
	if L.mode == "engaged" then
		L.lost = (L.lost or 0) + 0.3
		if not calm and L.lost < (tonumber(CFG.guard_lost_seconds) or 12.0) then return end
		LOGN.n = 0
		log_("eyes: " .. name .. (calm and ": the stars are gone, pursuit over" or ": pursuit over, sight lost, he checks where she was last seen"))
		pcall(vise.native.call, "PED::SET_PED_KEEP_TASK", "h,b->", L.e, false)
		L.mode, L.goal = "hunt", nil
	end
	L.wait_t = (L.wait_t or 0) - 0.3
	if calm then
		if L.mode ~= "post" then
			L.mode, L.goal = "post", nil
			if dist(ex, ey, ez, n.x, n.y, n.z) > 2.0 then SLOW.eye_go(L, n.x, n.y, n.z, 1.0) end
		end
		return
	end
	local T, G = E.last, L.goal
	if not T then return end
	if not G or L.mode == "post" or (dist(G.x, G.y, G.z, T.x, T.y, T.z) > 3.0 and L.wait_t <= 0) then
		L.mode, L.goal, L.wait_t, L.way = "hunt", T, 2.0, 0.0
		SLOW.eye_go(L, T.x, T.y, T.z, 2.0)
		return
	end
	L.way = (L.way or 0) + 0.3
	if (L.mode == "hunt" and (dist(ex, ey, ez, T.x, T.y, T.z) < 3.0 or L.way > 25.0)) or (L.mode == "search" and L.way > 24.0) then
		L.mode, L.way = "search", 0.0
		-- searching = the officers' foot patrol, in a smaller circle: around the last sighting, or around himself if he could not get there
		local near = dist(ex, ey, ez, T.x, T.y, T.z) < 12.0
		pcall(vise.native.call, "TASK::TASK_WANDER_IN_AREA", "h,v3,f32,f32,f32,b->", L.e, near and T.x or ex, near and T.y or ey, near and T.z or ez, 12.0, 2.0, 10.0, false)
	end
end
-- The game's own robbery-site alarm (siren, bank lockdown) for the Big One, once per run, unless the alarm was cut at the
-- security PC. Same native the eight banks use (_TRIGGER_ROBBERY_SITE_ALARM, u32 site id from the nearest robbery site).
function SLOW.native_alarm(): ()
	local C = SLOW.cards
	if C.native_alarm then return end
	local site = nat({ "0x9CC1940246AC4957", "v3,f32,b,b->u32" }, -966.0, -1242.0, 0.0, 120.0, false, false)
	LOGN.n = 0
	if type(site) == "number" and site > 0 and site < 4294967295 then
		C.native_alarm = true
		nat({ "0x458EBEB961382E0A", "u32->" }, site)
		log_("Big One: the game's own bank alarm triggered, site " .. tostring(site))
	else
		log_("Big One: no robbery site found for the game's own alarm (" .. tostring(site) .. ")")
	end
end
function SLOW.eye_alarm(ped, why: string, line: string, who: any): ()
	local E, P = SLOW.EYE, SLOW.NPC
	if E.alarm then return end
	E.alarm, E.who = why, nil
	local lx, ly, lz = nat(N.GET_ENTITY_COORDS, ped, true)
	E.starred, E.clear = nil, 0.0
	E.last = type(lx) == "number" and type(ly) == "number" and type(lz) == "number" and { x = lx, y = ly, z = lz } or nil -- the alarm tells where
	local cut = SLOW.cards.alarm_cut == true
	LOGN.n = 0
	log_(string.format("eyes: ALARM, %s, noticed by %s, alarm cut: %s, highest stars allowed: %s", why, who and SLOW.npc_name(who) or "?", tostring(cut), tostring(nat(N.GET_MAX_WANTED))))
	ACQ.tell(cut and "The guards are after you" or "Alarm", line, true, "Alarm: " .. line)
	if not cut then SLOW.native_alarm() end
	if not cut then
		local w = nat(N.GET_WANTED, ped)
		if type(w) ~= "number" or w < CFG.wanted_on_alarm then nat(N.SET_WANTED, ped, CFG.wanted_on_alarm) end
	end
	for n, L in P.live do if not E.dead[n] then SLOW.eye_order(ped, n, L) end end
end
function SLOW.eye_may(n: any, d: number): boolean
	if not SLOW.NPC.react then return true end
	if SLOW.EYE.alarm then return SLOW.EYE_GUARD[n.kind] == true and d > 12.0 end
	return n.kind ~= "swat"
end
function SLOW.eye_back(): ()
	local E = SLOW.EYE
	local n = E.who
	E.who, E.grace, E.seen_t, E.away = nil, nil, 0.0, 0.0
	local L = n and SLOW.NPC.live[n]
	if L and not E.dead[n] then
		L.busy, L.go = nil, nil
		if not (SLOW.NPC.walk and n.route and #n.route > 0) and not n.chair then SLOW.npc_act(n) end
		if L.up and SLOW.npc_ok(L.e) then -- he got up for her: keep watch next to the chair in the game's own guard stance
			SLOW.gar_call("0xEDD6EAB0ADB4ABC9", "h,u32,i32,b,u32,f32,b->", L.e, vise.joaat("stand_guard_unarmed"), -1, true, 0, tonumber(nat(N.GET_ENTITY_HEADING, L.e)) or n.h, false)
		end
	end
end
SLOW.EYE_TIME = { gun = 3.5, body = 3.5, noise = 2.5, hurt = 2.0 } :: any
SLOW.EYE_STUN = {} :: any
for _, w in { "weapon_stungun", "weapon_stungun_mp", "weapon_stungun_01", "weapon_taser", "weapon_pistol_stungun", "weapon_stun_gun" } do SLOW.EYE_STUN[vise.joaat(w)] = true end
function SLOW.eye_quiet(ped): boolean
	local w = nat(N.GET_SELECTED_WEAPON, ped)
	local sil = SLOW.gar_call("0x272EFAD142263DCA", "h->b", ped) == true
	local quiet = sil or SLOW.EYE_STUN[w] == true
	if SLOW.EYE.said ~= w then
		SLOW.EYE.said = w
		log_(string.format("eyes: she shoots, weapon 0x%08X, silenced: %s, counts as %s", tonumber(w) or 0, tostring(sil), quiet and "quiet" or "loud"))
	end
	return quiet
end
function SLOW.eye_tick(ped, x: number, y: number, z: number, dt: number): ()
	local E, P = SLOW.EYE, SLOW.NPC
	if not P.react or not P.show then return end
	local first = SLOW.npc_load()[1]
	if not first then return end
	if dist(x, y, z, first.x, first.y, first.z) > CFG.leave_radius * 2 then
		if E.alarm or E.count > 0 or next(E.dead) ~= nil then SLOW.eye_reset("she left the bank") end
		return
	end
	if MAP.on or SLOW.npc_adj then return end
	if nat(N.SHOOTING, ped) == true then
		if E.shot <= 0 then E.quiet = SLOW.eye_quiet(ped) end
		E.shot = 0.6
	end
	E.t += dt
	if E.t < 0.15 then return end
	local step = E.t
	E.t = 0.0
	local shot, boom = E.shot > 0, E.boom
	E.shot, E.boom = math.max(0, E.shot - step), nil
	local gun = nat(N.GET_SELECTED_WEAPON, ped)
	local armed = type(gun) == "number" and gun ~= 0 and gun ~= 0xA2719263
	local free, kind = SLOW.eye_zone(x, y, z)
	local seen = nil
	local hot = (tonumber(nat(N.GET_WANTED, ped)) or 0) > 0 or SLOW.BANG.loud ~= nil
	if E.alarm then -- stars seen since the alarm, and for how long they are gone again
		if (tonumber(nat(N.GET_WANTED, ped)) or 0) > 0 then E.starred, E.clear = true, 0.0 else E.clear = (E.clear or 0) + step end
	end
	local caller = E.call and P.live[E.call]
	if E.call and (not caller or E.dead[E.call] or not SLOW.npc_ok(caller.e)) then E.call = nil end
	for n, L in P.live do
		if not SLOW.npc_ok(L.e) or E.dead[n] then continue end
		local ex, ey, ez = nat(N.GET_ENTITY_COORDS, L.e, true)
		if type(ex) ~= "number" then continue end
		local ok, dead = pcall(vise.native.call, "ENTITY::IS_ENTITY_DEAD", "h->b", L.e)
		if ok and dead == true then
			E.dead[n] = { x = ex, y = ey, z = ez, e = L.e }
			L.busy, L.sit = true, nil
			LOGN.n = 0
			log_("eyes: " .. SLOW.npc_name(n) .. " is dead")
			if E.call == n then E.call = nil end
			for _, o in P.live do if o.fear and o.full and o.bad ~= "noise" then o.fear = o.full end end
			if E.who == n then E.who, E.grace, E.seen_t, E.away = nil, nil, 0.0, 0.0 end
			continue
		end
		if SLOW.gar_call("0x4BEC7117B045331C", "h,i32->b", L.e, 0) == true then
			if E.call == n then E.call = nil end
			if not L.out then
				L.out = true
				for _, o in P.live do if o.fear and o.full and o.bad ~= "noise" then o.fear = o.full end end
			end
			continue
		end
		L.out = nil
		if L.sit and hot and SLOW.EYE_GUARD[n.kind] then SLOW.npc_rise(n, L, "police or vault alarm") end
		if L.rise then
			L.rise -= step
			if L.rise <= 0 then
				L.rise = nil
				-- the clip should have blended out by now; only if it did not, end it the hard way
				if nat(N.IS_PLAYING_ANIM, L.e, L.dh, L.ch, 3) == true then nat(N.CLEAR_TASKS, L.e, false, false) end
				if not E.alarm then pcall(vise.native.call, "TASK::TASK_TURN_PED_TO_FACE_ENTITY", "h,h,i32,f32,f32,f32->", L.e, ped, 2000, 0.0, 0.0, 0.0) end
			end
		end
		if E.alarm then
			if not L.busy then SLOW.eye_order(ped, n, L)
			elseif SLOW.EYE_GUARD[n.kind] then
				if shot and not E.quiet then E.last = { x = x, y = y, z = z } end -- loud shots give her away
				if not L.mode then SLOW.eye_order(ped, n, L) else SLOW.eye_hunt(ped, n, L, x, y, z, ex, ey, ez, step, free) end
			end
			continue
		end
		local guard = SLOW.EYE_GUARD[n.kind] == true
		local h = tonumber(nat(N.GET_ENTITY_HEADING, L.e)) or 0.0
		local fx, fy = -math.sin(h), math.cos(h)
		local function sees(px: number, py: number, pz: number, far: number, what: any): boolean
			local dx, dy = px - ex, py - ey
			local d = math.sqrt(dx * dx + dy * dy)
			if d > far or math.abs(pz - ez) > 2.3 then return false end
			if d > 1.5 and (dx * fx + dy * fy) / d < 0.3 then return false end
			local okl, clear = pcall(vise.native.call, "ENTITY::HAS_ENTITY_CLEAR_LOS_TO_ENTITY", "h,h,b,b->b", L.e, what, true, true)
			return okl and clear == true
		end
		local bad, line = nil, nil
		local d = dist(x, y, z, ex, ey, ez)
		local heard = shot and (not E.quiet and d < 40.0 and math.abs(z - ez) < 6.0)
		if shot and E.quiet and d < 7.0 and math.abs(z - ez) < 2.3 then
			local okl, clear = pcall(vise.native.call, "ENTITY::HAS_ENTITY_CLEAR_LOS_TO_ENTITY", "h,h,b,b->b", L.e, ped, true, true)
			heard = okl and clear == true
		end
		if SLOW.gar_call("0xEEBC537984918413", "h,h,b,b->b", L.e, ped, true, true) == true then bad, line = "hurt", "Someone got hurt and called for help"
		elseif heard or (boom and d < 30.0) then bad, line = "noise", shot and "Shots were heard" or "The blast was heard"
		elseif d < 18.0 and sees(x, y, z, 18.0, ped) then
			if armed then bad, line = "gun", "Someone saw your gun"
			elseif not free and (guard or n.kind == "office") and (seen == nil or guard) then seen = n end
			if guard and not free and L.sit then SLOW.npc_rise(n, L, "sees her") end
		end
		if not bad then
			for _, b in E.dead do
				if SLOW.npc_ok(b.e) and sees(b.x, b.y, ez, 12.0, b.e) and math.abs(b.z - ez) < 2.3 then bad, line = "body", "A body was found" break end
			end
		end
		if bad then
			if not L.fear then
				L.fear = (SLOW.EYE_TIME[bad] or 2.0) + (guard and 0.0 or 1.0)
				L.full = L.fear
				LOGN.n = 0
				log_(string.format("eyes: %s noticed (%s), alarm in %.1f s if nobody stops him", SLOW.npc_name(n), bad, L.fear))
				if guard then SLOW.npc_rise(n, L, "noticed: " .. bad) end
				-- Standing guards are left alone here: the game's own security behaviour (scenario + its hit reactions) handles a punch.
				-- Clearing their tasks made a punched guard drop and snap straight back up.
				if not E.call then
					E.call = n
					SLOW.eye_say(n, bad == "gun")
					ACQ.tell("Stop them", "They are calling it in", true, "Stop them before they call it in.")
				end
			end
			if not L.busy and not guard then
				L.busy = true
				if not L.sit then nat(N.CLEAR_TASKS, L.e, false, false) SLOW.gar_call("0x865806EF0D154CE6", "h,i32,h,i32,i32->", L.e, 4000, ped, 0, 0) end
			end
			L.bad, L.line = bad, line
		end
		if L.fear and L.bad == "noise" then L.fear -= step
		elseif L.fear then
			if not E.call then
				E.call = n
				L.fear = L.full
				log_(string.format("eyes: %s calls it in now, %.1f s", SLOW.npc_name(n), L.fear))
			end
			if E.call == n then L.fear -= step end
		end
		if L.fear and L.fear <= 0 then SLOW.eye_alarm(ped, L.bad, L.line, n) return end
	end
	if E.alarm or E.call then return end
	if not E.who then SLOW.npc_talk(ped, x, y, z) end
	if seen and not E.who then
		E.seen_t += step
		if E.seen_t < 0.45 then return end
		E.count += 1
		E.who, E.away = seen, 0.0
		local guard = SLOW.EYE_GUARD[seen.kind] == true
		E.grace = (({ 9.0, 7.0, 5.0 })[E.count] or 4.0) + (guard and 0.0 or 5.0)
		if SLOW.CODE.on or SLOW.WIRE.on or SLOW.MIR.on then E.grace = math.min(E.grace, 3.0) end
		local L = P.live[seen]
		if L then
			if not guard then
				L.busy, L.go = true, nil
				if not L.sit then
					nat(N.CLEAR_TASKS, L.e, false, false)
					pcall(vise.native.call, "TASK::TASK_TURN_PED_TO_FACE_ENTITY", "h,h,i32,f32,f32,f32->", L.e, ped, -1, 0.0, 0.0, 0.0)
				end
			end
		end
		SLOW.eye_say(seen, E.count > 1)
		ACQ.tell("Restricted area", "Get out of here", true, "Restricted area.")
		LOGN.n = 0
		log_(string.format("eyes: %s warns her (%s), warning %d, %.1f s", SLOW.npc_name(seen), kind, E.count, E.grace))
	elseif E.who then
		if free then
			E.away += step
			if E.away > 2.0 then log_("eyes: she left in time") SLOW.eye_back() end
		elseif seen then
			E.away = 0.0
			E.grace -= step
			if E.grace <= 0 then SLOW.eye_alarm(ped, "trespassing in: " .. kind, "You did not leave", E.who) end
		else
			E.away += step * 0.25
			if E.away > 2.5 then log_("eyes: lost sight of her") SLOW.eye_back() end
		end
	else E.seen_t = math.max(0, E.seen_t - step) end
end
function SLOW.npc_tick(ped, x: number, y: number, z: number, dt: number): ()
	local P = SLOW.NPC
	local list = SLOW.npc_load()
	if MAP.on and MAP.page == "npc" or SLOW.npc_adj then
		local n = SLOW.npc_adj and SLOW.npc_adj.n or SLOW.npc_near(ped, 6.0)
		if n then SLOW.gar_call("0xF206D80B2D261FB3", "v3,i32,i32,i32,f32,f32->", n.x, n.y, n.z + 1.15, 90, 190, 255, 1.2, 3.0) end
		local w = P.cur
		if w and w.route then
			for _, q in w.route do SLOW.gar_call("0xF206D80B2D261FB3", "v3,i32,i32,i32,f32,f32->", q.x, q.y, q.z - 0.7, 255, 190, 60, 1.0, 1.6) end
		end
	end
	if not P.show then return end
	if SLOW.REST.closed then
		for n in table.clone(P.live) do SLOW.npc_drop(n) end
		return
	end
	if P.walk then
		for n, L in P.live do if n.route and #n.route > 0 and not n.chair and not L.busy and SLOW.npc_ok(L.e) and SLOW.npc_adj == nil then SLOW.npc_walk(n, L, dt) end end
	end
	P.t -= 1
	if P.t > 0 or SLOW.npc_adj then return end
	-- Re-check every 3 frames (was 20): each pass spawns one person, so 20 frames made a 20-person bank take ~7 s to fill.
	P.t = 3
	local rank, order = {}, {}
	for _, n in list do order[#order + 1] = { n = n, d = math.sqrt((x - n.x) ^ 2 + (y - n.y) ^ 2) + 3.0 * math.abs(z - (n.chair and n.chair.z + 1.0 or n.z)) } end
	table.sort(order, function(a, b) return a.d < b.d end)
	for i, o in order do rank[o.n] = i end
	local okr, room = pcall(vise.native.call, "0x356EA71DCEC88712", "->i32")
	local full = okr and type(room) == "number" and room > 0 and room < 12
	if okr and room ~= P.room and (P.room == nil or full ~= P.full) then LOGN.n = 0 log_("people: free places in the game: " .. tostring(room)) end
	P.room, P.full = room, full
	for _, o in order do
		local n = o.n
		local d, L = dist(x, y, z, n.x, n.y, n.z), P.live[n]
		if L and L.e and not SLOW.npc_ok(L.e) then L.e, L.i, L.go = nil, nil, nil end
		if L and L.sit and L.e and nat(N.IS_PLAYING_ANIM, L.e, L.dh, L.ch, 3) ~= true and (L.again or 0) < 20 then
			L.again = (L.again or 0) + 1
			SLOW.npc_sit_again(n, L)
		end
		if d > 65.0 or rank[n] > 46 then
			if L then SLOW.npc_drop(n) end
		elseif d < 45.0 and rank[n] <= 40 and not full and not (L and L.e) and not SLOW.EYE.dead[n] and SLOW.eye_may(n, d) and (L == nil or L.try < 3) and (math.abs(z - n.z) > 1.8 or math.sqrt((x - n.x) ^ 2 + (y - n.y) ^ 2) > (n.chair and 0.5 or 1.1)) then
			SLOW.npc_spawn(ped, n)
			return
		end
	end
end
SLOW.BANG = { id = "0x2CBB0CADF6E3B17B", key = "0xB2B62A11DCDF59C3", own = "0xB104056CCBBF555F", game = "0xB2B62A11DCDF59C3", secs = 10.0, chk = 0 } :: any
function SLOW.breach_ready(): ()
	local K = KIT :: any
	K.big = true
	if not K.gift then K.gift, K.order = true, (K.order or 0) + 1 end
	save_kit()
	YAS.packs = nil
	SLOW.yas_text(SLOW.BIG_WORDS)
	log_("breach: Yasmani sells the breaching charge now")
end
function SLOW.breach_soon(): ()
	local K = KIT :: any
	if K.big or K.soon or not KIT.drill then
		log_("breach: no second message now (" .. (K.big and "he already sells the charge" or K.soon and "it is on its way" or "she has no drill") .. ")")
		return
	end
	K.soon = true
	save_kit()
	log_("breach: first vault done, Yasmani writes soon")
end
SLOW.soon_t, SLOW.soon_n = 40.0, 0.0
function SLOW.breach_wait(dt: number): ()
	local K = KIT :: any
	if not K.soon or K.big then return end
	SLOW.soon_n += dt
	if SLOW.soon_n < 1.0 then return end
	local ped = player()
	if ped and (tonumber(nat(N.GET_WANTED, ped)) or 0) == 0 and S.mode == "idle" then SLOW.soon_t -= SLOW.soon_n end
	SLOW.soon_n = 0.0
	if SLOW.soon_t <= 0 then
		SLOW.soon_t = 40.0
		K.soon = false
		SLOW.breach_ready()
	end
end
function SLOW.breach_take(): ()
	local K = KIT :: any
	K.breach, K.order = (K.breach or 0) + (K.order or 0), 0
	save_kit()
	log_("breach: charge taken from his counter, she has " .. K.breach)
	if YAS.at_counter then YAS.pick = true else SLOW.breach_taken() end
end
function SLOW.breach_taken(): ()
	yas_say("Stick it on, then run. I mean it.")
	ACQ.tell("BREACHING CHARGE ACQUIRED", TR.f("YOU HAVE %d", (KIT :: any).breach or 0), false, "You have the breaching charge.")
end
SLOW.PH = { msg = { 0x7F8BA80D, 0x86F5101F } } :: any
function SLOW.yas_chat(n: number, words: string): boolean
	local h = SLOW.PH.msg[n]
	local ok, set = pcall(vise.native.call, "VISE::_SET_TEXT_LABEL", "u32,str->b", h, TR.t(words))
	if not (ok and set == true) then log_("phone: his words cannot be put on the message") return false end
	local okg, had = pcall(vise.storage.get, "phone_chat")
	had = okg and type(had) == "table" and had or {}
	if had["m" .. n] then return true end
	local oka, added = pcall(vise.native.call, "VISE::_ADD_TEXT_MESSAGE", "u32->b", h)
	log_(string.format("phone: message %d into his chat: %s", n, tostring(oka and added)))
	if oka and added == true then
		had["m" .. n] = true
		pcall(vise.storage.set, "phone_chat", had)
		return true
	end
	pcall(vise.native.call, "VISE::_CLEAR_TEXT_LABEL", "u32->b", h)
	return false
end
function SLOW.yas_text(words: string): ()
	local n = words == SLOW.BIG_WORDS and 2 or 1
	local okc, chat = pcall(vise.storage.get, "phone_real_chat")
	if okc and chat == true then SLOW.yas_chat(n, words) end
	local function z(t: string): buffer
		local b = buffer.create(#t + 1)
		buffer.writestring(b, 0, t)
		return b
	end
	local ok, id = pcall(vise.native.call, "VISE::_PHONE_NOTIFY", "u32,buf,buf,buf,u32,u64,u32->u32",
		vise.joaat("bhm_yasmani"), z("Yasmani"), z("Yasmani"), z(TR.t(words)), 1, 0, 8000)
	local shown = ok and type(id) == "number" and id > 0
	log_("phone: banner " .. (shown and "shown" or "not shown (" .. tostring(id) .. "), card notice instead"))
	if not shown then notice("Yasmani", words) end
end
function SLOW.phone_words(): ()
	local ok, had = pcall(vise.storage.get, "phone_chat")
	if not ok or type(had) ~= "table" then return end
	for n, w in { CFG.yasmani_words, SLOW.BIG_WORDS } do
		if had["m" .. n] then pcall(vise.native.call, "VISE::_SET_TEXT_LABEL", "u32,str->b", SLOW.PH.msg[n], TR.t(w)) end
	end
end
SLOW.BIG_WORDS = "Heard about the vault. Nice work. I got something bigger for you now, come by."
function SLOW.bang_ratio(): number
	return math.abs(tonumber(nat(N.DOOR_GET_RATIO, SLOW.BANG.id)) or 0)
end
function SLOW.bang_look(): any
	local V = SLOW.BANG
	if not V.look then
		local ok, d = pcall(vise.storage.get, "heist_charge")
		V.look = ok and type(d) == "table" and { v = 2, own = d.own == true, back = d.v == 2 and d.back == true, down = d.v == 2 and d.down == true, up = d.v == 2 and d.up == true } or { v = 2, own = false, back = false, down = false, up = false }
	end
	V.key = V.look.own and V.own or V.game
	return V.look
end
function SLOW.bang_pose(e: any, p: any): string
	local V = SLOW.BANG
	local K = SLOW.bang_look()
	local out = (p.h + math.pi) % (2 * math.pi)
	if K.own then
		nat(N.SET_COORDS, e, p.x, p.y, p.z, false, false, false, 0.0)
		nat(N.SET_ENTITY_HEADING, e, out)
		return "our own"
	end
	return SLOW.flat_pose(e, V.key, p, out, K.up == K.back, K.down, K.up)
end
function SLOW.bang_find(ped, p: any): any
	for _, o in SLOW.scan_near(ped, p.x, p.y, p.z, 0.8) do
		if "0x" .. string.upper(string.sub(o.m, 3)) == SLOW.BANG.key and nat(N.IS_MISSION_ENT, o.e) == true then return o.e end
	end
	return nil
end
function SLOW.bang_remove(ped): ()
	local V = SLOW.BANG
	local e = V.ent
	if not (e and vise.native.handle_valid(e) and nat(N.ENTITY_EXISTS, e) == true) then e = V.at and SLOW.bang_find(ped, V.at) or nil end
	if e then nat(N.DELETE_OBJECT, buffer.fromstring(e)) end
	V.ent = nil
end
function SLOW.bang_spot(ped, m: any): any
	local h = m.h or 0.0
	local fx, fy, up = -math.sin(h), math.cos(h), 0.25
	local function probe(side: number): any
		local ax, ay = m.x + fy * side, m.y - fx * side
		local _, hp = SLOW.ray(ped, ax, ay, m.z + up, ax + fx * 2.5, ay + fy * 2.5, m.z + up)
		return hp
	end
	local a, l, r = probe(0), probe(-0.12), probe(0.12)
	local p = { x = m.x + fx * 0.7, y = m.y + fy * 0.7, z = m.z + up, h = h, hit = a ~= nil }
	if a then p.x, p.y = a.x, a.y end
	if l and r then
		local flat = math.atan2(r.y - l.y, r.x - l.x)
		local off = (flat - h + math.pi) % (2 * math.pi) - math.pi
		if math.abs(off) < 0.5 then p.h = flat end
	end
	return p
end
function SLOW.bang_alpha(a: number): ()
	if SLOW.BANG.ent then SLOW.gar_call("0xE2618458F20896D4", "h,i32,b->", SLOW.BANG.ent, a, false) end
end
function SLOW.bang_ghost(ped, m: any): ()
	local V = SLOW.BANG
	V.tries = (V.tries or 0) + 1
	local p = SLOW.bang_spot(ped, m)
	V.at = p
	SLOW.bang_look()
	local how = ""
	nat(N.REQ_MODEL, V.key, false)
	for _ = 1, 90 do
		if nat(N.MODEL_LOADED, V.key) == true then break end
		vise.wait(0)
	end
	V.loaded = nat(N.MODEL_LOADED, V.key) == true
	if V.loaded then
		V.ent = SLOW.bang_find(ped, p)
		if not V.ent then
			nat(N.CREATE_OBJECT, V.key, p.x, p.y, p.z, false)
			for _ = 1, 30 do
				vise.wait(0)
				V.ent = SLOW.bang_find(ped, p)
				if V.ent then break end
			end
		end
	end
	if V.ent then
		nat(N.FREEZE, V.ent, true)
		nat(N.SET_COLLISION, V.ent, false, false, false)
		how = SLOW.bang_pose(V.ent, p)
		SLOW.bang_alpha(110)
	end
	LOGN.n = 0
	log_(string.format("breach: door face %s at %.2f, %.2f, %.2f, heading %.2f, preview %s (%s)", p.hit and "found" or "not found", p.x, p.y, p.z, p.h,
		V.ent and "there" or V.loaded and "did not spawn" or "not loaded", how))
	if not V.loaded and not V.told then
		V.told = true
		SLOW.say_dev(not V.look.own and "The game's charge did not load. Pick our own one in F9." or "The charge model is not loaded. Close the game completely and start it again.")
	end
end
function SLOW.bang_place(ped, m: any): ()
	local V, K = SLOW.BANG, KIT :: any
	V.busy = true
	wp_drop("card")
	nat(N.SET_CURRENT_WEAPON, ped, 0xA2719263, true, 0, false, false, 0)
	nat(N.SET_COORDS, ped, m.x, m.y, m.z, false, false, false, 0.0)
	nat(N.SET_ENTITY_HEADING, ped, m.h or 0.0)
	vise.wait(0)
	V.at = V.at or SLOW.bang_spot(ped, m)
	pcall(anim_once, ped, "gameplay@interaction_prop@ambient@button_press_clerk_shutter@direct", "base", 0.4, function() SLOW.bang_alpha(255) end, true)
	K.breach = math.max(0, (K.breach or 0) - 1)
	save_kit()
	V.t, V.busy = V.secs, nil
	LOGN.n = 0
	log_("breach: charge armed, model " .. (V.ent and "there" or "missing"))
	ACQ.tell("Charge armed", "Get away from the door", true, "Charge armed. Get away from the door!")
end
function SLOW.bang_blow(ped): ()
	local V, C = SLOW.BANG, SLOW.cards
	local p = V.at
	V.t, V.blown, V.opening, V.dir, V.tries = nil, true, 600, 1.0, 0
	SLOW.bang_remove(ped)
	SLOW.EYE.boom = true
	local ok, why = pcall(vise.native.call, "0x6256DACF8290A709", "v3,i32,f32,b,b,f32->", p.x + math.sin(p.h) * 0.1, p.y - math.cos(p.h) * 0.1, p.z, 58, 1.0, true, false, 1.0)
	LOGN.n = 0
	log_("breach: explosion " .. (ok and "called" or "failed: " .. tostring(why)))
	if C.alarm_cut then
		ACQ.tell("Vault open", "The alarm stayed silent", false, "The vault is open. The alarm stayed silent.")
	else
		nat(N.SET_WANTED, ped, CFG.wanted_on_alarm)
		V.loud, V.loud_t, V.loud_n = 12.0, 1.0, 0
		ACQ.tell("Vault open", "The alarm went off", true, "The vault is open and the alarm went off!")
	end
end
function SLOW.bang_shut(ped): ()
	local V = SLOW.BANG
	SLOW.bang_remove(ped)
	V.t, V.blown, V.opening, V.tries, V.loud = nil, nil, nil, 0, nil
	nat(N.DOOR_SET_RATIO, V.id, 0.0, false, 2)
	V.shutting = 180
	SLOW.song_stop()
end
function SLOW.bang_loud(ped, dt: number): ()
	local V = SLOW.BANG
	V.loud -= dt
	V.loud_t -= dt
	if V.loud_t > 0 then return end
	V.loud_t = 1.0
	local cap, w = tonumber(nat(N.GET_MAX_WANTED)), tonumber(nat(N.GET_WANTED, ped)) or 0
	LOGN.n = 0
	log_(string.format("breach: police check: stars %d, highest allowed %s, score %s, asked again %d times", w, tostring(cap), tostring(nat(N.WANTED_SCORE, ped)), V.loud_n))
	if cap == 0 then
		V.loud = nil
		SLOW.say_dev("The wanted level is locked at 0. Is Never Wanted on in the VISE menu?")
	elseif w < CFG.wanted_on_alarm then
		V.loud_n += 1
		nat(N.SET_WANTED, ped, CFG.wanted_on_alarm)
	end
	if V.loud and V.loud <= 0 then V.loud = nil end
end
function SLOW.bang_tick(ped, x: number, y: number, z: number, dt: number): ()
	local V = SLOW.BANG
	if V.loud then SLOW.bang_loud(ped, dt) end
	if V.t then
		V.t -= dt
		local p = V.at
		if math.sin(V.t * (V.t < 3 and 22 or 9)) > 0 then
			SLOW.gar_call("0xF206D80B2D261FB3", "v3,i32,i32,i32,f32,f32->", p.x + math.sin(p.h) * 0.25, p.y - math.cos(p.h) * 0.25, p.z, 255, 30, 20, 1.2, 5.0)
		end
		if V.t <= 0 then SLOW.bang_blow(ped) end
		return
	end
	if V.opening then
		V.opening -= 1
		if V.opening % 30 == 29 then
			nat(N.DOOR_LOCK_STATE, V.id, 0)
			nat(N.DOOR_FLAGS, V.id, true, 0x380001, 0, 0)
			nat(N.DOOR_SET_RATIO, V.id, V.dir, false, 2)
		end
		if V.opening == 420 and SLOW.bang_ratio() < 0.04 then V.dir = -1.0 log_("breach: did not move, trying the other way") end
		if V.opening <= 0 then
			V.opening = nil
			LOGN.n = 0
			log_(string.format("breach: door ratio %.2f, locked %s", SLOW.bang_ratio(), tostring(nat(N.DOOR_IS_LOCKED, V.id))))
		end
		return
	end
	if V.shutting then
		V.shutting -= 1
		if V.shutting % 30 == 0 then nat(N.DOOR_SET_RATIO, V.id, 0.0, false, 2) end
		if V.shutting <= 0 then
			V.shutting = nil
			nat(N.DOOR_LOCK_STATE, V.id, 1)
			nat(N.DOOR_FLAGS, V.id, true, 1, 1, 0)
			LOGN.n = 0
			log_(string.format("breach: door closed again, ratio %.2f, locked %s", SLOW.bang_ratio(), tostring(nat(N.DOOR_IS_LOCKED, V.id))))
		end
		return
	end
	if V.blown then
		V.chk -= 1
		if V.chk <= 0 then
			V.chk = 20
			local m = SLOW.cards.charge
			if m and dist(x, y, z, m.x, m.y, m.z) < 60.0 then
				if SLOW.bang_ratio() < 0.9 then
					nat(N.DOOR_LOCK_STATE, V.id, 0)
					nat(N.DOOR_FLAGS, V.id, true, 0x380001, 0, 0)
				end
				nat(N.DOOR_SET_RATIO, V.id, V.dir, false, 2)
			end
		end
		return
	end
	WP.bang = WP.bang or { id = nil, vi = 0, text = "", want = false, failed = 0.0 }
	WP.bang.want = false
	local m = SLOW.cards.charge
	if not m or V.busy then return end
	if SLOW.REST.closed then if V.ent then SLOW.bang_remove(ped) end return end
	local d = dist(x, y, z, m.x, m.y, m.z)
	if d > 14.0 then V.tries = 0 end
	V.chk -= 1
	if V.chk <= 0 then V.chk = 30 V.closed = d < 20.0 and SLOW.bang_ratio() < 0.04 end
	local have = ((KIT :: any).breach or 0) > 0
	if V.ent and (not have or not V.closed or d > 14.0) then SLOW.bang_remove(ped) end
	if have and V.closed and d < 9.0 then
		if not V.ent and (V.tries or 0) < 3 then
			V.busy = true
			local ok, err = pcall(SLOW.bang_ghost, ped, m)
			V.busy = nil
			if not ok then log_("breach: preview: " .. tostring(err)) end
			return
		end
		local p = V.at
		if p then
			SLOW.gar_call("0xF206D80B2D261FB3", "v3,i32,i32,i32,f32,f32->", p.x + math.sin(p.h) * 0.3, p.y - math.cos(p.h) * 0.3, p.z, 90, 190, 255, 0.6, 2.5)
		end
	end
	if MAP.on or SLOW.CODE.on or SLOW.WIRE.on or SLOW.MIR.on or not V.closed then return end
	if math.abs(z - m.z) > 1.5 or math.sqrt((x - m.x) ^ 2 + (y - m.y) ^ 2) > 1.5 then return end
	local fx, fy = -math.sin(m.h or 0), math.cos(m.h or 0)
	if world_prompt("bang", 1, { x = m.x + fx * 0.55, y = m.y + fy * 0.55, z = m.z, h = 0.0 }, 0.0, 0.25,
		have and "PLACE THE CHARGE" or "BREACHING CHARGE NEEDED", 1 / 60) and have then
		wp_drop("bang")
		SLOW.bang_place(ped, m)
	end
end
function SLOW.bang_draw(Draw: any): ()
	local t = SLOW.BANG.t
	if not t then return end
	local mid = Draw.width() / 2
	Draw.rect(mid - 110, 120, 220, 92, { 10, 12, 20, 0.8 })
	Draw.rect(mid - 110, 120, math.floor(220 * math.clamp(t / SLOW.BANG.secs, 0, 1)), 4, { 226, 58, 52, 1 })
	Draw.text(TR.t("GET AWAY"), mid, 138, { size = 13 / 0.7, face = "condensed", capline = true, color = { 240, 244, 248, 1 }, align = "center" })
	Draw.text(tostring(math.max(0, math.ceil(t))), mid, 164, { size = 34 / 0.7, face = "heavy", capline = true, color = { 226, 58, 52, 1 }, align = "center" })
end
SLOW.SONG = { id = "0x2CBB0CADF6E3B17B", t = 0 } :: any
function SLOW.say_dev(msg: string): () if RELEASE then log_(msg) else toast(msg) end end
function SLOW.ear(): ()
	local cx, cy, cz = nat(N.CAM_COORD)
	local _, _, hz = nat(N.CAM_ROT, 2)
	if type(cx) == "number" and type(hz) == "number" then pcall(vise.audio.listener, cx, cy, cz, hz) end
end
function SLOW.song_play(x: number, y: number, z: number): boolean
	if not CFG.vault_music or type(vise.audio) ~= "table" or type(vise.audio.play_at) ~= "function" then return false end
	SLOW.SONG.voice = nil
	SLOW.ear()
	local path = type(CFG.vault_music_path) == "string" and CFG.vault_music_path or "ZED_Bank_sounds/vault_song.wav"
	local paths = { path }
	if string.sub(path, -4) == ".wav" then table.insert(paths, string.sub(path, 1, -5) .. ".opus") end
	for _, candidate in paths do
		local ok, v = pcall(vise.audio.play_at, candidate, x, y, z + 1.5, { near = 18, far = 80, volume = CFG.vault_music_volume })
		if ok and type(v) == "number" and v ~= 0 then SLOW.SONG.voice = v break end
	end
	LOGN.n = 0
	log_("vault song: " .. (SLOW.SONG.voice and ("playing " .. path) or ("not played (check custom file path: " .. path .. ")")))
	return SLOW.SONG.voice ~= nil
end
function SLOW.song_there(): boolean
	if type(vise.audio) ~= "table" or type(vise.audio.play_at) ~= "function" then return false end
	for _, ext in { ".wav", ".opus" } do
		local ok, v = pcall(vise.audio.play_at, "bhm_sounds/vault_song" .. ext, 0.0, 0.0, -500.0, { near = 1, far = 2, volume = 0.0 })
		if ok and type(v) == "number" and v ~= 0 then
			pcall(vise.audio.stop, v)
			return true
		end
	end
	return false
end
function SLOW.song_stop(): ()
	local V = SLOW.SONG
	if V.voice then pcall(vise.audio.stop, V.voice) end
	V.voice, V.done = nil, nil
end
function SLOW.song_tick(x: number, y: number, z: number): ()
	local V = SLOW.SONG
	if V.voice then SLOW.ear() end
	V.t -= 1
	if V.t > 0 then return end
	V.t = 10
	if V.voice then
		local ok, on = pcall(vise.audio.playing, V.voice)
		if ok and on == false then V.voice = nil end
	end
	local dx, dy = x + 964.38, y + 1239.6
	if dx * dx + dy * dy > 1600 or math.abs(z + 0.2) > 3.0 then V.out = nil return end
	local fwd, side = dx * 0.940 - dy * 0.342, dx * 0.342 + dy * 0.940
	local inside = fwd > 1.5 and fwd < 12.0 and math.abs(side) < 7.0
	if inside and V.out and not V.done then
		V.done = true
		SLOW.song_play(-960.6, -1241.0, -0.2)
	end
	V.out = not inside
end
SLOW.CLOSED_TIP = { r = 110.0 } :: any
function SLOW.closed_tip(x: number, y: number): ()
	SLOW.CLOSED_TIP.near = (x + 960) ^ 2 + (y + 1240) ^ 2 < SLOW.CLOSED_TIP.r ^ 2
end
SLOW.MARK = { styles = { bank = 0x50E51B78, high = 0x7FA1D5F3 }, name = 0xD47021CF, x = -940.5, y = -1249.0, z = 5.0, cx = -966.0, cy = -1242.0, t = 0.0 } :: any
function SLOW.mark_there(id: any, place: boolean?): boolean
	if type(id) ~= "number" or id == 0 or SLOW.gar_call("0xBF7F4C4E327D05E8", "i32->b", id) ~= true then return false end
	if not place then return true end
	local M = SLOW.MARK
	local ok, x, y = pcall(vise.native.call, "0x684259FCDFE3CE68", "i32->v3", id)
	if not ok or type(x) ~= "number" or type(y) ~= "number" then return false end
	return math.abs(x - M.x) < 3.0 and math.abs(y - M.y) < 3.0 or math.abs(x - M.cx) < 3.0 and math.abs(y - M.cy) < 3.0
end
function SLOW.mark_drop(): ()
	local M = SLOW.MARK
	if M.id then
		local b = buffer.create(16)
		buffer.writei32(b, 0, M.id)
		pcall(vise.native.call, "0xB8555AB50D3C3625", "buf->", b)
		local left = SLOW.mark_there(M.id)
		LOGN.n = 0
		log_("map: the bank's marker " .. (left and "could not be removed" or "removed"))
		if left then return end
		M.id = nil
		pcall(vise.storage.set, "big_mark", { look = M.look })
	end
	if M.vol then
		pcall(vise.native.call, "0xA3B9C5ACBC079810", "i32->", M.vol)
		M.vol = nil
	end
end
function SLOW.mark_make(style: number): any
	local M = SLOW.MARK
	if M.vol then pcall(vise.native.call, "0xA3B9C5ACBC079810", "i32->", M.vol) M.vol = nil end
	local ok, v = pcall(vise.native.call, "0xE5062379AFDFDD05", "u32,v3,v3,v3->i32", 0x9FDE1AC6, M.cx, M.cy, 5.0, 0.0, 0.0, math.rad(-20), 58.0, 62.0, 40.0)
	if ok and type(v) == "number" and v ~= 0 then
		M.vol = v
		local okb, id = pcall(vise.native.call, "0x5CBBC18F5910F3AB", "u32,i32,b->i32", style, v, false)
		if okb and type(id) == "number" and id ~= 0 then return id end
	end
	local okc, id = pcall(vise.native.call, "0x09692FFDAAB262AC", "u32,v3->i32", style, M.x, M.y, M.z)
	return okc and type(id) == "number" and id ~= 0 and id or nil
end
function SLOW.mark_tick(dt: number): ()
	local M = SLOW.MARK
	M.t -= dt
	if M.t > 0 then return end
	M.t = 5.0
	if not M.look then
		local ok, d = pcall(vise.storage.get, "big_mark")
		d = ok and type(d) == "table" and d or {}
		M.look = d.look or "high"
		if SLOW.mark_there(d.id, true) then
			M.id = d.id
			SLOW.mark_drop()
		end
	end
	if M.look == "off" then
		if M.id then SLOW.mark_drop() end
		return
	end
	if SLOW.mark_there(M.id) then return end
	local id = SLOW.mark_make(M.styles[M.look] or M.styles.high)
	LOGN.n = 0
	if not id then
		M.t = 60.0
		log_("map: no marker for the big bank")
		return
	end
	M.id = id
	pcall(vise.native.call, "0xDDBB343E2839E45E", "i32,u32->", id, M.name)
	pcall(vise.storage.set, "big_mark", { look = M.look, id = id })
	log_(string.format("map: the big bank is marked, look %s, number %d, box %s", M.look, id, tostring(M.vol)))
end
SLOW.NAT = { t = 0.0, lit = 0x1FB50A82, desc = vise.joaat("bhm_big_card"), pick = nil } :: any
SLOW.NAT.banks = { 0xC55CCA6C, 0x07B6E194, 0xF11A988D, 0x7E8E1A62, 0x9DAAA2F6, 0x22C7CE5A, 0x6F955EDD, 0x2B180578, 0x0C2F516B, 0xB23735CD, 0x1566072A, 0xE9F95DF9, 0x4E0EF11D, 0x1DCAC6D7, 0xA1EAC464, 0x03AA7058, 0x2B79E9B6, 0xED362A35, 0xA973392D, 0x9B0E2588 }
SLOW.NAT.words = "The city's main bank. The marked bills lie in a vault in the basement. You need ~b~keycards~b~ and a ~b~breaching charge~b~."
end
