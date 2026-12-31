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
-- Useful here: Big One props/peds -> objects.txt, peds.txt; loot item hashes -> items.txt; weapon hashes -> weapons.txt.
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
-- ZED_BankHeist Big One runtime adapter.
-- Isolates mission state from the eight-bank robbery/deployment state.
-- Ported from SIEMIPIER/Bank-Heist-Mod 1.1.0; original credit is retained
-- in ZED_BigHeist.luau and ZED_BigWords.luau.
--
-- The upstream companion bhm-heist.asi is NOT bundled. Whole-stack bag hooks
-- and its plugin-side bag accounting therefore remain unavailable unless the
-- user separately installs a compatible companion. Core mission interactions
-- (cards, roof alarm, server room, elevator, basement breach, NPCs and loot)
-- are driven by the Luau module.

local Core = require("ZED_Core/ZED_Core") -- the mother file: settings, natives, log, helpers
local DeathSquad = require("ZED_Core/ZED_DeathSquad")
local Notice = require("ZED_Core/ZED_Notice")
local Prompts = require("ZED_Core/ZED_Prompts")
require("ZED_Core/ZED_Own") -- SLOW.MINE, SLOW.kill, SLOW.fresh_closest
local Input = require("ZED_Core/ZED_Input")
local Focus = require("ZED_Core/ZED_Focus")
local Hud = require("ZED_Core/ZED_Hud")
local Shop = require("ZED_Core/ZED_Shop")
local Drill = require("ZED_Core/ZED_RuntimeDrills")()
local Sound = require("ZED_Core/ZED_Sound")
local NPC = require("ZED_Core/ZED_NPC") -- customers, staff, guards, witnesses

return function(): any
	local ROOT_SLOW = Core.SLOW
	local ROOT_N = Core.N
	local BIG_CFG = {
		kit_required = true,
		leave_radius = 120.0,
		status_badges = false,
		wanted_on_alarm = 4,
		big_heist_seconds = 300,
		guard_accuracy = 65,
		units_open_doors = true,
		vault_money_loose = 15,
		vault_music = false,
		vault_music_volume = 0.6,
		vault_music_path = "ZED_Sounds/vault_song.wav", -- replace with your own supported audio file
		yasmani_words = "Got something for you to pick up at the store.",
		locker_fill = 0.5,
		locker_max = 10,
		locker_gems = 0.8,
		pro_points_big = 10,
		big_closed_days = 3,
		language_key = "F10",
		music_key = "F11",
		music_select_key = "F12",
		music_choices = {
			"ZED_Sounds/vault_song.wav",
			"ZED_Sounds/vault_song_2.wav",
			"ZED_Sounds/vault_song_3.wav",
			"ZED_Sounds/vault_song_4.wav",
		},
	}
	-- Overrides from the single settings file (section big_one); built-in values stay if it is missing.
	do
		local ok_set, settings = pcall(require, "ZED_Core/ZED_Settings")
		if ok_set and type(settings) == "table" and type(settings.big_one) == "table" then
			for key, value in pairs(settings.big_one) do BIG_CFG[key] = value end
		end
		if Core.CFG.debug_esp ~= true then BIG_CFG.door_esp, BIG_CFG.card_esp, BIG_CFG.room_esp = false, false, false end -- general.debug_esp, the one switch
	end
	local BIG_S = {
		mode = "idle",
		alarm_off = {},
		footage_off = {},
		robbed = {},
		vault_progress = {},
	}
	local BIG_LOGN = { n = 0 }
	local BIG_STATUS = { lines = {}, badges = nil }
	local BIG_MAP = { on = false, page = "main", sel = 1, status = {} }
	local BIG_YAS = { at_counter = false, pick = false }
	local BIG_UI_KEEP = { t = 0.0 }
	local BIG_VAULTS = {} -- deliberately no alias to ZED's eight vaults
	local BIG_WP = {}
	local BIG_KIT = setmetatable({}, {
		__index = function(_, key)
			-- Reuse the player's existing drill/charge entitlement as read-only
			-- input. Big One's breach progression is stored in its own key.
			if key == "drill" or key == "charges" or key == "texted" then
				return Shop.KIT[key]
			end
			return nil
		end,
	}) :: any

	local function big_log(message: string): ()
		Core.log("[Big One] " .. tostring(message))
	end
	local function persist_kit(): ()
		local out = {}
		for key, value in pairs(BIG_KIT) do out[key] = value end
		pcall(vise.storage.set, "zed_big_kit", out)
	end
	local ok_kit, saved_kit = pcall(vise.storage.get, "zed_big_kit")
	if ok_kit and type(saved_kit) == "table" then
		for key, value in pairs(saved_kit) do BIG_KIT[key] = value end
	end
	local ok_music, saved_music = pcall(vise.storage.get, "zed_big_music")
	if ok_music and type(saved_music) == "table" then
		if type(saved_music.enabled) == "boolean" then BIG_CFG.vault_music = saved_music.enabled end
		if type(saved_music.path) == "string" and saved_music.path ~= "" then BIG_CFG.vault_music_path = (string.gsub(saved_music.path, "^ZED_Bank_sounds/", "ZED_Sounds/")) end -- the folder was renamed
	end

	local BIG_N = setmetatable({}, { __index = ROOT_N }) :: any
	-- Exact upstream signatures for the six native entries absent from ZED's table.
	BIG_N.ATTACHED_TO = { "0x75A99B7EA928EC77", "h->h" }
	BIG_N.DETACH = { "0x4071352C9B321629", "h,b,b->" }
	BIG_N.DOOR_IS_LOCKED = { "0x3ADEA79DDF95AD81", "u64->b" }
	BIG_N.DOOR_LOCK_STATE = { "0x1DE879FD25AF2169", "u64,i32->" }
	-- Object scan (SLOW.scan_near). These six were never defined, so every scan at the Big One returned nothing: keycards,
	-- keypads and vault money were created but never "found". Hashes: VISE docs (ITEMSETS::*, MISC::_GET_ENTITY_FROM_ITEM,
	-- ENTITY::_GET_ENTITIES_NEAR_POINT). Signatures adapted from Bank Heist Mod v1.1.0 by SIEMIPIER.
	BIG_N.ITEMSET_NEW = { "0xCCDFF9A55E50E9F7", "b->u64" }
	BIG_N.ITEMSET_FREE = { "0xEFAB646D8ED43960", "u64->" }
	BIG_N.ITEMSET_SIZE = { "0x539FE756AA0D1C8A", "u64->i32" }
	BIG_N.ITEMSET_AT = { "0xF05489EDD8A5D1D3", "i32,u64->u64" }
	BIG_N.ITEM_ENTITY = { "0x2B1050F111FB3F50", "u64->h" }
	BIG_N.NEAR_POINT = { "0xF9ACE1E1A64A83B4", "v3,f32,u64,i32->i32" }
	BIG_N.IS_ATTACHED = { "0x40A63F48119529C5", "h->b" }
	BIG_N.IS_MISSION_ENT = { "0xB24B442EEC7E6F09", "h->b" }

	local last_x, last_y, last_z = nil, nil, nil
	local function big_nat(entry: any, ...): (any, any, any)
		local _ped, requested_wanted = ...
		local a, b, c = Core.nat(entry, ...)
		local wanted = tonumber(requested_wanted)
		if entry and BIG_N and BIG_N.SET_WANTED and entry[1] == BIG_N.SET_WANTED[1]
			and wanted and wanted > 0 and type(last_x) == "number" and (last_x + 960) ^ 2 + (last_y + 1240) ^ 2 < 160000 then
			local ok, zone = DeathSquad.to_big_bank()
			if not ok then big_log("ZED deployment handoff failed: " .. tostring(zone)) end
		end
		return a, b, c
	end
	local BIG_SLOW = setmetatable({}, { __index = ROOT_SLOW }) :: any
	BIG_SLOW.HEIST = { err = {}, calm = 0.0 }
	function ROOT_SLOW.big_room_at(x: number, y: number, z: number): any return BIG_SLOW.room_at(x, y, z) end
	-- "in" = in the building (roof and lift included), "out" = a mapped place outside, "none" = no mapped place here
	function ROOT_SLOW.big_place(x: number, y: number, z: number): string
		if (x + 960) ^ 2 + (y + 1240) ^ 2 > 6400 then return "out" end
		local r = BIG_SLOW.room_near(x, y, z)
		return r == nil and "none" or r.kind == "outside" and "out" or "in"
	end
	-- THE COUNTDOWN after the alarm box on the roof is cut (big_heist_seconds), like after the security PC of a small bank: at zero the alarm rings anyway,
	-- without siren and stars. ROOT_SLOW.big_clock = seconds left, nil = none; it ends with any alarm and when the bank starts over.
	function BIG_SLOW.big_clock_set(seconds: number?): ()
		ROOT_SLOW.big_clock = seconds
	end
	-- every frame, from ZED_BankState.luau: the Big One's own tick stands still while models load
	function ROOT_SLOW.big_clock_tick(ped: any, dt: number): ()
		local left = ROOT_SLOW.big_clock
		if not left then
			if Sound.TIMER.vi == 99 then Sound.timer_stop() end
			return
		end
		if ROOT_SLOW.paused or not ped then return end
		left -= dt
		ROOT_SLOW.big_clock = left
		if left <= 0 then
			big_log("the countdown is over, the alarm rings")
			ROOT_SLOW.big_clock = nil
			NPC.eye_alarm(ped, "the time is up", "", nil)
		elseif left <= (Core.CFG.timer_sound_at or 10.0) then
			local x, y, z = Core.nat(ROOT_N.GET_ENTITY_COORDS, ped, true)
			if type(x) == "number" and BIG_SLOW.room_at(x, y, z) ~= nil then Sound.timer(99, x, y, z)
			elseif Sound.TIMER.vi == 99 then Sound.timer_stop() end
		end
	end
	-- the game's own alarm, without ours: her first stars while she is inside
	function BIG_SLOW.alarm_stars(ped: any, x: number, y: number, z: number): ()
		local H = BIG_SLOW.HEIST
		local w = tonumber(Core.nat(ROOT_N.GET_WANTED, ped)) or 0
		if w > 0 and H.stars == 0 and BIG_SLOW.room_at(x, y, z) ~= nil then
			if NPC.CROWD.react and not BIG_SLOW.REST.closed then NPC.eye_alarm(ped, "the game gave her stars in the bank", "", nil)
			else DeathSquad.big_alarm("the game gave her stars in the bank") end
		end
		H.stars = w
	end
	-- Startup audit: every N.* key the Big One code uses must resolve (BIG_N falls back to the main script's N).
	-- A missing one makes nat() return nil and logs "native entry is nil"; this names it instead.
	do
		local missing = {}
		for _, key in { "ANIM_DICT_LOADED", "ATTACH", "ATTACHED_TO", "CAM_COORD", "CAM_ROT", "CLEAR_TASKS", "CLOSEST_OBJ", "CREATE_OBJECT", "DELETE_OBJECT", "DETACH", "DOOR_FLAGS", "DOOR_FROM_ENTITY", "DOOR_GET_RATIO", "DOOR_IS_LOCKED", "DOOR_LOCK_STATE", "DOOR_SET_RATIO", "ENTITY_EXISTS", "FREEZE", "GET_ENTITY_COORDS", "GET_ENTITY_HEADING", "GET_ENTITY_MODEL", "GET_MAX_WANTED", "GET_SELECTED_WEAPON", "GET_WANTED", "IS_ATTACHED", "IS_MISSION_ENT", "ITEMSET_AT", "ITEMSET_FREE", "ITEMSET_NEW", "ITEMSET_SIZE", "ITEM_ENTITY", "NEAR_POINT", "OFFSET_IN_WORLD", "IS_PLAYING_ANIM", "LOS_PROBE", "MODEL_LOADED", "OBJ_EXISTS", "PED_BONE", "PLAY_SCRIPTED_ANIM", "REQ_ANIM_DICT", "REQ_MODEL", "SET_COLLISION", "SET_COORDS", "SET_CURRENT_WEAPON", "SET_ENTITY_HEADING", "SET_ROT", "SET_VISIBLE", "SET_WANTED", "SHAPE_RESULT", "SHOOTING", "STOP_ANIM_TASK", "WANTED_SCORE" } do
			if BIG_N[key] == nil then missing[#missing + 1] = key end
		end
		if #missing > 0 then big_log("native table audit: undefined N keys: " .. table.concat(missing, ", ")) end
	end
	-- Robbery/reopen state read all over the Big One (card, vault money, breach, mission NPCs): closed =
	-- the bank is shut after a robbery until the game-clock reopen; at/clean/rewarded/away/wiped are set later.
	BIG_SLOW.REST = { closed = false, rewarded = false }
	-- Values the vault money and the PC pose need; they were never defined here, so vm_tick stopped with "index nil with
	-- 'BDC9610CA967B2BB'". Adapted from Bank Heist Mod v1.1.0 by SIEMIPIER.
	BIG_SLOW.SG_ITEM = { BDC9610CA967B2BB = "7465B636", ["96CBFC2474941578"] = "26A61AB8", CD618C56171950A2 = "59D07DB0" }
	BIG_SLOW.sg_no, BIG_SLOW.sg_wait = setmetatable({}, { __mode = "k" }) :: any, setmetatable({}, { __mode = "k" }) :: any
	BIG_SLOW.POSE = BIG_SLOW.POSE or "ambient@scenarios@stand@counter@computer@female_a@average@base"
	function BIG_SLOW.heist_near(x: number, y: number): boolean
		return (x + 960) ^ 2 + (y + 1240) ^ 2 < 160000
	end
	function BIG_SLOW.heist_try(what: string, callback: any, ...): boolean
		local ok, err = pcall(callback, ...)
		if not ok and BIG_SLOW.HEIST.err[what] ~= tostring(err) then
			BIG_SLOW.HEIST.err[what] = tostring(err)
			BIG_LOGN.n = 0
			big_log(what .. ": " .. tostring(err))
		end
		return ok
	end
	-- The original plugin-side bag bridge is an optional ASI integration.
	-- Do not call the ZED police/deployment loop from this mission namespace.
	function BIG_SLOW.nat_tick(_dt: number, _x: number, _y: number, _z: number): () end
	-- The garage door (X2) is handled by the door list: button / prompt, see SLOW.door_free, door_blast_tick in the heist lib. The generic
	-- door-mark scanner is not required; card_tick owns the mission doors.
	function BIG_SLOW.gar_tick(_ped: any, _x: number, _y: number, _z: number): () end
	function BIG_SLOW.heist_doors(_x: number, _y: number, _z: number): () end

	-- ours or the game's: one list for the whole mod, see ZED_Own.luau
	BIG_SLOW.MINE, BIG_SLOW.HID, BIG_SLOW.kill = Core.SLOW.MINE, Core.SLOW.HID, Core.SLOW.kill
	BIG_SLOW.mine_pack = Core.SLOW.mine_pack
	-- everything that is there already, before we make something: { [entity] = true }
	function BIG_SLOW.seen_near(ped: any, x: number, y: number, z: number, radius: number): any
		local t = {}
		for _, o in ipairs(BIG_SLOW.scan_near(ped, x, y, z, radius, true)) do t[o.e] = true end
		return t
	end
	-- all = also a second one of the same model on exactly the same spot
	function BIG_SLOW.scan_near(ped: any, x: number, y: number, z: number, radius: number, all: boolean?): { any }
		
		local found, seen = {}, {}
		for kind = 0, 4 do
			local set = Core.nat(BIG_N.ITEMSET_NEW, true)
			if set ~= nil then
				Core.nat(BIG_N.NEAR_POINT, x, y, z, radius, set, kind)
				local count = tonumber(Core.nat(BIG_N.ITEMSET_SIZE, set)) or 0
				for index = 0, math.min(count, 400) - 1 do
					local item = Core.nat(BIG_N.ITEMSET_AT, index, set)
					local entity = item ~= nil and Core.nat(BIG_N.ITEM_ENTITY, item) or nil
					if entity ~= nil and vise.native.handle_valid(entity) then
						local model = tostring(Core.nat(BIG_N.GET_ENTITY_MODEL, entity))
						local ex, ey, ez = Core.nat(BIG_N.GET_ENTITY_COORDS, entity, true)
						ex, ey, ez = tonumber(ex) or 0, tonumber(ey) or 0, tonumber(ez) or 0
						local key = not all and string.format("%s %.3f %.3f %.3f", model, ex, ey, ez) or nil
						if entity ~= ped and (all or not seen[key]) then
							if key then seen[key] = true end
							found[#found + 1] = { e = entity, m = model, x = ex, y = ey, z = ez,
								d = Core.dist(x, y, z, ex, ey, ez) }
						end
					end
				end
				Core.nat(BIG_N.ITEMSET_FREE, set)
			end
		end
		table.sort(found, function(a, b) return a.d < b.d end)
		return found
	end
	function BIG_SLOW.gar_size(model: string): (number, number, number)
		local minimum, maximum = buffer.create(32), buffer.create(32)
		pcall(vise.native.call, "0x2FAB58182347222A", "u64,buf,buf->", model, minimum, maximum)
		return buffer.readf32(maximum, 0) - buffer.readf32(minimum, 0),
			buffer.readf32(maximum, 4) - buffer.readf32(minimum, 4),
			buffer.readf32(maximum, 8) - buffer.readf32(minimum, 8)
	end
	function BIG_SLOW.nat_got(amount: number): ()
		BIG_SLOW.NAT.got = (BIG_SLOW.NAT.got or 0) + amount
		BIG_SLOW.NAT.t = 0.0
		big_log(string.format("vault loot accounted: $%d", amount))
	end
	function BIG_SLOW.stack_save(): ()
		local groups = {}
		for _, group in BIG_SLOW.sg or {} do
			local pieces = {}
			for _, object in ipairs(group) do pieces[#pieces + 1] = object.hex end
			if group[1] then groups[#groups + 1] = { item = group[1].item, pieces = pieces } end
		end
		pcall(vise.storage.set, "zed_big_stacks", groups)
	end


	-- Ported locker loot system. It only scans the Sinfrontera vault after its breach.
	do
		local SLOW, CFG, N = BIG_SLOW, BIG_CFG, BIG_N
		local nat, dist, log_ = Core.nat, Core.dist, big_log
	local function aim_ray(ped: any): (string?, any)
		local cx, cy, cz = nat(N.CAM_COORD)
		local rx, _, rz = nat(N.CAM_ROT, 2)
		if type(cx) ~= "number" or type(rx) ~= "number" then return nil, nil end
		if math.abs(rx) > 6.3 or math.abs(rz) > 6.3 then rx, rz = math.rad(rx), math.rad(rz) end
		local dx, dy, dz = -math.sin(rz) * math.cos(rx), math.cos(rz) * math.cos(rx), math.sin(rx)
		local probe = nat(N.LOS_PROBE, cx, cy, cz, cx + dx * 40, cy + dy * 40, cz + dz * 40, -1, ped, 4)
		if type(probe) ~= "number" or probe == 0 then return nil, nil end
		local hit, hpos, hnorm, hent = buffer.create(64), buffer.create(64), buffer.create(64), buffer.create(16)
		nat(N.SHAPE_RESULT, probe, hit, hpos, hnorm, hent, false)
		if buffer.readi32(hit, 0) == 0 then return nil, nil end
		local pos = { x = buffer.readf32(hpos, 0), y = buffer.readf32(hpos, 4), z = buffer.readf32(hpos, 8) }
		local ent = buffer.tostring(hent)
		local model = vise.native.handle_valid(ent) and nat(N.GET_ENTITY_MODEL, ent) or nil
		return type(model) == "string" and "0x" .. string.upper(string.sub(model, 3)) or nil, pos
	end
SLOW.FILL = { q = {} :: { any }, spots = {} :: { any }, made = {} :: { any }, asked = false,
	wall = "0xAC811E2FB2108556", boxes = { "0xE4A78CEC641A1112", "0xA46BCC5B8CC063F4" },
	cash = "0xCD618C56171950A2", gems = "0x69C287D1C3AEC28E",
	loot = {
		"0xC7C9683ED955DFAE", "0x30310B5AE0CB1AA4", "0xC5A418B61A19EE87", "0xD9D20D66C1F566C0", "0xD3D3CFCA17D54A6D", "0x7C2A6834E8126EBC",
		"0xCFC2061A2F863A6C", "0x04AEB13B59C6E82E", "0x5BB1AE42914D08D8", "0x431D7D57B87B378B", "0x2575665343C693A1", "0x027F7D402D6E72C6",
		"0x511584C421A8E33D", "0xABBC0CD7075A8806", "0x1C98EAD6BDF2E1C0", "0x157AF4612453B94D", "0xE80FA4F45C021B76", "0x5470C83CD5D34AB5",
		"0xEFFFD54F1D2716A5", "0x87404901322AE615", "0xB8F7F201163058E3", "0x02F0A54EDC3001D2", "0xA696888355E27D7A", "0x835467D409DEC45F",
		"0xA52EB6EE3D6D2989", "0x4AC0C875D0CA22B7", "0x6AEB78E1D02E5460", "0x7B6FEE9FCA26241B", "0x8670CFF00E6A21A2", "0x12607DC663ABA62B",
		"0x553E0B96439B7133", "0xA58F01EEDEA115E1", "0x36B249628227C613", "0xC8EBED70ABE6C7A3", "0x6E0051F4509277B7", "0x96CBFC2474941578",
		"0xBDC9610CA967B2BB", "0xCD618C56171950A2", "0xBD2A16E130122F21", "0x12ED3C80EFE31982", "0xDFBAD4AE3DE8D159", "0xC245A457A083B27E",
		"0xD272163847A7E566", "0x700A7B9C80F38305", "0x016D1AEB8A3E48D9", "0xE9B93D92C153ECB5", "0x3599C138B724163D", "0xC02B1330023C3C80",
		"0x33812FEADA58AB2F", "0xCBB396010E97BBD7", "0x53F5C08B01E85891", "0x9DD354F039C69EC7", "0xDDDCF9C971EFC8D6", "0x43D7F2A355812703",
		"0x99B4D5245434442A", "0x984F3DE9F93EE2CD", "0x4622341466E1FC28", "0x6CE1C77FC589BB0A", "0xAB291F1A62BEA86E", "0xB70B0947AD626E7B",
		"0xFD9524DB2F9E8205", "0x4BE895B7477AA36D", "0xDB571EC1D236377B", "0x6617D8869E9FB710", "0x69C287D1C3AEC28E", "0xEDE127ABF12E9D32",
		"0x829A6A27DD16B256", "0xEAC5CEF31D1D305D", "0x61BB9BF638014684", "0xC6A6113C2A8959A1", "0xAC5D0B28C1F6FA64", "0x45075705CC9B5130",
		"0x74EFFD6EDC188807", "0xE469D8051CD462C4", "0xF1F19320D4AE81EE", "0xB1DD460FE6E62BEF", "0xFA161DCB900A9258", "0xC8BBEB480E43AB44",
		"0x948126A18D535287", "0x6B8A49D58760F47B", "0x874395619D7154EA", "0x65D943A461954265", "0xCD54D8DFD62038EC", "0x5C326CD71A2E708D",
		"0xE6CF196F34C8891E", "0xE3827BCEDEDAF9E6", "0x62A5397F8EF19F47", "0xFEB687F05F668B2D", "0x3ACB277CF79A37B2", "0x39C1F616D04E11E6",
		"0xEC2CD56AA352595B", "0xC2AF22DA1DFBF013", "0xC25BCF927B3C3022", "0xE8F3AE49843C38A3", "0x2DA4072112343E0F", "0xAE5B79177A968498",
		"0x4C2D6B9B0289C890", "0x0B3602A3CBB4B3C7", "0xBFBE1F3F93A833CE", "0xFF8B3E411C1167FA", "0xC96D64D0BC1F5C56", "0x213AA1F7B0845B0B",
		"0x4A543B4CBC6C0C83", "0x7D70BEC5A5387907", "0xDE13AF301EE7E397", "0x411529DFA70F0826", "0x2BB078243368D79B", "0x9BC373C8FACDF075",
		"0x1C2DD82D1452E9FB", "0x925FE2D690EE519F", "0xC14E0D0278ACCDA4", "0x95AF6A8E855DF338", "0x6035749AC4139137", "0x41054BB62A72C184",
		"0x7C5A02ED6570C399", "0x1E9400161524EE6D", "0x1C855826A2F5AFD2", "0xAC1E7338AB198C8E", "0xE26DFC73F93B57C0", "0x2404839A23947A30",
		"0x9BCBE90817360D1A", "0x236919E55A2F6956", "0x30F7B02D4308A168", "0x98D776DCAB6FE0ED", "0x9AFAF447BC1C96CE", "0xFBE7A0A7D75D8BCB",
		"0xFBC74DA20F40423A", "0x6BE6672496CB1ADA", "0xEDF226BDECAD13E9", "0x9DC39A3EE8BFF591", "0x7028CDB93BB82548", "0xEE2D64A931532A79",
		"0xAC0D7BEF9C9804C7", "0x3262AF799F4256B0", "0x780D34CA17DD268C", "0xCED5A017FA6A2C9F", "0x9BDEAD2FDBB494AB", "0x52D38534A0CBDA9D",
		"0x87158C198ED5847D", "0xB8332A1FE58BBBE5", "0xF638699B0D21B98E", "0x767D8C9098EBA3AE", "0x0B27F31D60A35201", "0x8BC412577E254F4D",
		"0x3CD0FB9012983D63", "0x573170C776ED1B37", "0x2695DBAD08642C13", "0xCD9EBF3EB5AFC126", "0x3599B79B4F0E2AB1", "0xF1245EA5F5417FCB",
		"0xABAA2C79CB0F5EDC", "0xABAA27E4E327F32C", "0x74755A92DD1AF8E8", "0xA518D6DC1179B9BE", "0xBB5ED1E0C1B81E14", "0x9299CB3BAF0623E0",
		"0x10971A2D91887CE8", "0xECB750FA16E48A15", "0xCA3D1140C610471F", "0x80939A7D642026F0", "0xCF401F1574C4DCCC", "0xEA25E4FF5818FB02",
		"0x6015259DC161C3B1", "0x381ABB59DEFECB36", "0xDEBC49E32D51FEA7", "0x81D1446432C248DA", "0x15139100C3264604", "0xA9D07EFF4C8C2BD3",
		"0xFBD6767189E79FD7", "0xCC49653CA89E7856", "0x0C8BD86BA2414B35", "0x6ECA459002E6AB17", "0xB133DD68681E47E6", "0x00F9A4E7D615EFAB",
		"0x52A8146D048E377F", "0x3678CF35C3A425B8", "0x6C00709E9E7EA450", "0xE0E79A942FE47901", "0xEB20CCF9E20A45E8", "0x487BEFFAF4956610",
		"0x02EE69B8D83DC9AD", "0xEAE8E3A3756BD62E", "0x416271DB8B6E1F37", "0x5ED0DE1F61F75D51", "0xA6F23023D0252F8E", "0xAF67CE8A6A4FDB04",
		"0xC1E86424F1CECDCB", "0xB3378AB85DE9E166", "0xB2C19A7049F9C5AB", "0x50FFEDFD1E072396", "0xF13972907929244D", "0xF40688934D08F508",
		"0x8F60140FF705A341", "0xFAC30A996732A3F1", "0xC278E526D92A4F0C", "0xEAC83181A182AAAE", "0x469760037144CCB4", "0x482B36F9313E2381",
		"0x32A76E4D3DC29C0E", "0xBB57A5ECE4B7BDC1", "0xA72C773CC75195F6", "0xEC04EA63BEC22302", "0x47F147C481712832", "0x44E32B2C09F77DEE",
		"0x9A4384230EBB2B11", "0x3AF8F7FDB4624662", "0xB5830C0B19B19B15", "0x31A39E901CF8A1E0", "0x3D4E6BAB298C4404", "0x6400BAAC1F0E6FCC",
		"0xDF1B1A0786278C9C", "0xE8FDDEEB91AE4AF3", "0x6141F469A30D7A68", "0xD39A6963F2650FB5", "0xE21E936483AAA52E", "0x7475CF12A70F63A0",
		"0xBD1A9B240250278D", "0x550AFCF066DFCD33", "0xB99790C7B0BD7BE9", "0x7795F744C7EA9EAB", "0x1B5C3BB49E81530B", "0x5C9FFF05286B9054",
		"0x5028F5B83E364D18", "0x6B58CA7138F6819A", "0x7A14F2F38548AEB7", "0x6B9EF4A0594238CC", "0x4D59533840BD4C6D", "0x6F30E2D2D291506E",
		"0xCD86B441BF06884A", "0x7DAF62A15C4762F4", "0x89BFA0CC9F8FEE26", "0xE021D46233012D51", "0x19B6868FF30B2A5C", "0x38D594D67231B5E3",
		"0xBE5DF6901672317A", "0x892FA7F8E9AF9CA9", "0xBEE66D3D1E04FBD2", "0x2ED3EE33ED341BB8", "0x0A72316A154ED3DC", "0x0BFF230EA48D183A",
		"0x75E5091F00937DAB", "0x9B3B085FA81A1E2C", "0xEF0E41BF77FF0880", "0xF39C66B122D440B1", "0x0F9AD4AE26839A80", "0x88D08EC933D1A04C",
		"0x43B79C4FE23EC459", "0xA3C3545CDECDAA3C", "0x01562FD6ACE829C9", "0xE2DE160ED8CD10C7", "0xA1D4316986F67948", "0x3C9505901757566A",
		"0x3CE38E8B9614E598", "0x5F99F9E7ED86C391", "0xDC7CE92A3A44B3DE", "0x2035B2DB76704308", "0xD7A291FA6F10405B", "0x9D2F2608BEE30465",
		"0x4F90BA394C93F049", "0x1BA065CABD498193", "0xD2CC05B1FD0C4990", "0xDB074155EC59BB12", "0x084A601BAD8B21BA", "0x684E9E02C2D3DADF",
		"0x65DD0D4A9217254B", "0xFAD3AA4D58CAA593", "0x66F7326C4DA64C21", "0x1CF5FF086CF6A253", "0x27D177B62588F5C5", "0xF3A314AE974B8C75",
	 } }
function SLOW.fill_clear(): ()
	for _, o in ipairs(SLOW.FILL.made) do
		SLOW.kill(o.ent)
	end
	SLOW.FILL.q, SLOW.FILL.spots, SLOW.FILL.made = {}, {}, {}
end
function SLOW.fill_near(o: any): any
	for _, c in ipairs(SLOW.scan_near(Core.player(), o.x, o.y, o.z, 0.8, true)) do
		if string.lower(c.m) == string.lower(o.key) and not o.old[c.e] and not SLOW.MINE[c.e] then
			SLOW.MINE[c.e] = true
			return c.e
		end
	end
	return nil
end
function SLOW.fill_shot(p: any): ()
	local F = SLOW.FILL
	if #F.q < 20 then F.q[#F.q + 1] = { x = p.x, y = p.y, z = p.z, t = 1.0, tries = 0 } end
	if not F.asked then
		F.asked = true
		nat(N.REQ_MODEL, F.cash, false)
		nat(N.REQ_MODEL, F.gems, false)
	end
end
function SLOW.fill_ray(ped, q: any, x: number, y: number, z: number): (string?, any, any)
	local dx, dy, dz = q.x - x, q.y - y, q.z - (z + 0.5)
	local k = 1 + 0.4 / math.max(0.3, math.sqrt(dx * dx + dy * dy + dz * dz))
	local probe = nat(N.LOS_PROBE, x, y, z + 0.5, x + dx * k, y + dy * k, z + 0.5 + dz * k, -1, ped, 4)
	if type(probe) ~= "number" or probe == 0 then return nil, nil, nil end
	local hit, hpos, hnorm, hent = buffer.create(64), buffer.create(64), buffer.create(64), buffer.create(16)
	nat(N.SHAPE_RESULT, probe, hit, hpos, hnorm, hent, false)
	local e = buffer.tostring(hent)
	if buffer.readi32(hit, 0) == 0 or not vise.native.handle_valid(e) then return nil, nil, nil end
	local m = nat(N.GET_ENTITY_MODEL, e)
	return type(m) == "string" and "0x" .. string.upper(string.sub(m, 3)) or nil,
		{ x = buffer.readf32(hpos, 0), y = buffer.readf32(hpos, 4), z = buffer.readf32(hpos, 8) }, e
end
function SLOW.fill_open(ped, q: any, x: number, y: number, z: number): boolean
	local F = SLOW.FILL
	if not q.at then
		local m, at, e = SLOW.fill_ray(ped, q, x, y, z)
		for _, k in ipairs(F.loot) do
			if k == m then log_("locker: already full, seen " .. k) return true end
		end
		local box = m == F.boxes[1] or m == F.boxes[2]
		if not at or (m ~= F.wall and not box) then
			q.tries += 1
			q.t = 0.5
			if q.tries >= 8 then log_("locker: view blocked by " .. tostring(m)) return true end
			return false
		end
		for _, s in ipairs(F.spots) do
			if dist(s.x, s.y, s.z, q.x, q.y, q.z) < 0.2 then return true end
		end
		F.spots[#F.spots + 1] = q
		local deep = dist(q.x, q.y, q.z, at.x, at.y, at.z)
		q.at = { x = q.x, y = q.y, z = q.z }
		q.hole = m == F.wall and deep > 0.08 and deep < 0.8 and { x = at.x, y = at.y, z = at.z } or nil
		log_(string.format("locker %d: ray hits %s, %.2f m behind the shot", #F.spots, box and "its door" or "the wall", deep))
	end
	local at = q.at
	local where = string.format("shot (%.2f, %.2f, %.2f)", q.x, q.y, q.z)
	local from = q.k or 1
	for i = from, math.min(#F.loot, from + 44) do
		local k = F.loot[i]
		if nat(N.OBJ_EXISTS, at.x, at.y, at.z, 0.25, k, false) == true then
			log_("locker: already full, " .. k .. ", " .. where)
			return true
		end
	end
	q.k = from + 45
	if q.k <= #F.loot then return false end
	if q.roll == nil then q.roll, q.gems = math.random() < CFG.locker_fill, math.random() < CFG.locker_gems end
	if #F.made >= CFG.locker_max then log_("locker: enough loot for this vault") return true end
	if not q.roll then log_("locker: stays empty, " .. where) return true end
	local gems = q.gems
	local key = gems and F.gems or F.cash
	if nat(N.MODEL_LOADED, key) ~= true then log_("locker: model not loaded yet") q.t = 0.5 q.tries += 1 return q.tries >= 8 end
	local dx, dy = x - at.x, y - at.y
	local d = math.max(0.1, math.sqrt(dx * dx + dy * dy))
	local o = { x = at.x + dx / d * 0.15, y = at.y + dy / d * 0.15, z = at.z + 0.05, key = key, t = 0.3, n = 0 } :: any
	if q.hole then o.x, o.y, o.z = (at.x + q.hole.x) / 2, (at.y + q.hole.y) / 2, at.z end
	o.old = SLOW.seen_near(ped, o.x, o.y, o.z, 1.5)
	local ok = nat(N.CREATE_OBJECT, key, o.x, o.y, o.z, false) == 1
	log_("locker: " .. (gems and "gems" or "cash") .. " created=" .. tostring(ok) .. ", " .. where)
	if ok then F.made[#F.made + 1] = o end
	return true
end
function SLOW.fill_tick(ped, x: number, y: number, z: number, dt: number): ()
	local F = SLOW.FILL
	for i = #F.q, 1, -1 do
		local q = F.q[i]
		q.t -= dt
		if q.t <= 0 and SLOW.fill_open(ped, q, x, y, z) then table.remove(F.q, i) end
	end
	for _, o in ipairs(F.made) do
		if not o.done then
			o.t -= dt
			if o.t <= 0 then
				o.t = 1.0
				if not o.ent then
					o.ent = SLOW.fill_near(o)
					o.n += 1
					if not o.ent and o.n >= 5 then o.done = true log_("locker: object not found") end
				elseif not vise.native.handle_valid(o.ent) or nat(N.ENTITY_EXISTS, o.ent) ~= true then
					o.ent, o.done = nil, true
					log_("locker: object taken")
				elseif not o.told then
					o.told = true
					SLOW.vm_solid(o.ent)
					local ex, ey, ez = nat(N.GET_ENTITY_COORDS, o.ent, true)
					if type(ex) == "number" then log_(string.format("locker: object asked (%.2f, %.2f, %.2f), rests at (%.2f, %.2f, %.2f)", o.x, o.y, o.z, ex, ey, ez)) end
				end
			end
		end
	end
end


		function SLOW.fill_scan(ped: any, x: number, y: number, z: number, dt: number): ()
			if SLOW.BANG and SLOW.BANG.blown and not SLOW.REST.closed then
				if nat(N.SHOOTING, ped) == true then
					local model, hit = aim_ray(ped)
					if hit and model == SLOW.FILL.wall then SLOW.fill_shot(hit) end
				end
				SLOW.fill_tick(ped, x, y, z, dt)
			end
		end
	end
	-- Prompts: lib/ZED_Core/ZED_CustomPrompt.luau, the Big One has its own places there ("big_...").
	local CustomPrompt = require("ZED_Core/ZED_CustomPrompt")
	local function wp_slot(key: string): any
		return CustomPrompt.slot("big_" .. key)
	end
	setmetatable(BIG_WP, {
		__index = function(_, key) return wp_slot(tostring(key)) end,
		__newindex = function(_, key, value) CustomPrompt.slots["big_" .. tostring(key)] = value end,
	})
	local function big_world_prompt(slot: string, vi: number, spot: any, ahead: number, up: number, label: string, dt: number): boolean
		return CustomPrompt.show("big_" .. slot, vi, spot, ahead, up, label, dt)
	end
	local function big_wp_drop(slot: string): ()
		CustomPrompt.drop("big_" .. slot)
	end

	local TR: any = {
		lang = "en",
		col = { de = 1, fr = 2, es = 3 },
		order = { "en", "de", "fr", "es" },
		names = { en = "English", de = "Deutsch", fr = "Français", es = "Español" },
		plain = { ["Ä"] = "AE", ["Ö"] = "OE", ["Ü"] = "UE", ["ä"] = "ae", ["ö"] = "oe", ["ü"] = "ue", ["ß"] = "ss",
			["É"] = "E", ["È"] = "E", ["Ê"] = "E", ["À"] = "A", ["Â"] = "A", ["Ç"] = "C", ["Î"] = "I", ["Ô"] = "O",
			["Û"] = "U", ["é"] = "e", ["è"] = "e", ["ê"] = "e", ["ë"] = "e", ["à"] = "a", ["â"] = "a", ["ç"] = "c",
			["î"] = "i", ["ï"] = "i", ["ô"] = "o", ["ù"] = "u", ["û"] = "u", ["Á"] = "A", ["Í"] = "I", ["Ó"] = "O",
			["Ú"] = "U", ["Ñ"] = "N", ["á"] = "a", ["í"] = "i", ["ó"] = "o", ["ú"] = "u", ["ñ"] = "n", ["¿"] = "", ["¡"] = "" },
	}
	require("ZED_Core/ZED_BigWords")({ TR = TR })
	function TR.t(source: string): string
		local column = TR.col[TR.lang]
		local row = column and TR.words[source]
		if not row then return source end
		return row[column]
	end
	function TR.f(source: string, ...): string return string.format(TR.t(source), ...) end
	function TR.n(one: string, many: string, amount: number): string return amount == 1 and TR.t(one) or TR.f(many, amount) end
	function TR.up(source: string): string return string.upper(source) end
	local ok_lang, saved_lang = pcall(vise.storage.get, "zed_big_language")
	if ok_lang and type(saved_lang) == "string" and table.find(TR.order, saved_lang) then
		TR.lang = saved_lang
	end -- default English; do not invoke natives during script initialization

	local ACQ = {}
	function ACQ.say(title: string, message: string?, warning: boolean?): ()
		Hud.notice(title, (message or ""), warning == true)
	end
	Notice.translate = function(text: string): string return TR.t(text) end
	function ACQ.tell(title: string, subtitle: string?, warning: boolean?, plain: string): ()
		Hud.notice(title, plain or subtitle or "", warning == true)
	end
	local function big_save_state(): ()
		local alarm, footage = {}, {}
		for index, enabled in pairs(BIG_S.alarm_off) do if enabled then alarm[#alarm + 1] = index end end
		for index, enabled in pairs(BIG_S.footage_off) do if enabled then footage[#footage + 1] = index end end
		pcall(vise.storage.set, "zed_big_state", { alarm_off = alarm, footage_off = footage })
	end
	local ok_state, saved_state = pcall(vise.storage.get, "zed_big_state")
	if ok_state and type(saved_state) == "table" then
		for _, index in saved_state.alarm_off or {} do BIG_S.alarm_off[index] = true end
		for _, index in saved_state.footage_off or {} do BIG_S.footage_off[index] = true end
	end

	local function dist(ax: number, ay: number, az: number, bx: number, by: number, bz: number): number
		return Core.dist(ax, ay, az, bx, by, bz)
	end
	local E_BIG = {
		ACQ = ACQ, ANIM_BLEND = 0.25, CFG = BIG_CFG, KIT = BIG_KIT, LOGN = BIG_LOGN, MAP = BIG_MAP,
		N = BIG_N, RELEASE = true, S = BIG_S, SLOW = BIG_SLOW, STATUS = BIG_STATUS, TR = TR,
		clock = function(): number return Drill.ANIM_STATE.clock or 0 end,
		UI = nil, UI_KEEP = BIG_UI_KEEP, VAULTS = BIG_VAULTS, WP = BIG_WP, YAS = BIG_YAS,
		anim_once = Shop.anim_once, anim_params = Drill.anim_params, dist = dist, j32 = Drill.j32,
		log_ = big_log, nat = big_nat, nearest_vault = function(...) return nil, nil, math.huge end,
		notice = function(title, message) Hud.notice(title, message) end,
		pad_axis = Input.pad_axis, pad_down = Input.pad_down, pad_just = Input.pad_just, pad_on = Input.pad_on,
		player = Core.player, save_kit = persist_kit, save_state = big_save_state,
		toast = Hud.toast, world_prompt = big_world_prompt, wp_drop = big_wp_drop,
	}
	local ok_module, module_or_error = pcall(require, "ZED_Core/ZED_BigHeist")
	if not ok_module or type(module_or_error) ~= "function" then
		big_log("module load failed: " .. tostring(module_or_error))
		return { tick = function() end, unload = function() end, ready = false }
	end
	local ok_init, init_error = pcall(module_or_error, E_BIG)
	if not ok_init then
		big_log("module initialization failed: " .. tostring(init_error))
		return { tick = function() end, unload = function() end, ready = false }
	end
	-- The puzzles and the countdown of the breaching charge on the screen. One by one and caught: the kit switches a drawing that fails off for good.
	if Hud.UI then
		local said = {}
		pcall(Hud.UI.hud, function(dt: number)
			local fine, why = pcall(Focus.draw, Hud.UI.draw, dt or 0.0)
			if not fine and not said.focus then
				said.focus = true
				big_log("screen: focus: " .. tostring(why))
			end
			for name, on in { code_draw = BIG_SLOW.CODE.on, wire_draw = BIG_SLOW.WIRE.on, mir_draw = BIG_SLOW.MIR.on, bang_draw = BIG_SLOW.BANG.t ~= nil } do
				if on then
					local ok, err = pcall(BIG_SLOW[name], Hud.UI.draw)
					if not ok and not said[name] then
						said[name] = true
						big_log("screen: " .. name .. ": " .. tostring(err))
					end
				end
			end
		end)
	end
	-- Hot reload: progress of the running heist and the door settings go over to the next version.
	pcall(BIG_SLOW.hot_take, type(Core.CFG) == "table" and Core.CFG.hot_state or nil)
	pcall(function() (vise :: any).hot.keep(BIG_SLOW.hot_keep) end)
	big_log("Sinfrontera mission module initialized in isolated state")


	-- Big One closure, clean-getaway criminal-profile reward and three-day reset.
	BIG_SLOW.MODS = {}
	for _, word in { "clock", "unavailable", "decay", "locked", "complete" } do
		BIG_SLOW.MODS[#BIG_SLOW.MODS + 1] = vise.joaat("blip_modifier_" .. word)
	end
	function BIG_SLOW.game_minute(): number?
		local function clock(hash: string): number? return tonumber(BIG_SLOW.gar_call(hash, "->i32") or 0) end
		local year = clock("0x73B5B7451EC9235D") or 0
		local month = (clock("0x86154E53D2BB1703") or 0) + 1
		local day = clock("0x3ABB7F5A20D02869") or 0
		if year < 1900 then return nil end
		if month <= 2 then year -= 1 month += 12 end
		local days = 365 * year + year // 4 - year // 100 + year // 400 + (153 * (month - 3) + 2) // 5 + day
		return days * 1440 + (clock("0x3D4E6E6637D30DF7") or 0) * 60 + (clock("0x47DC2440B1E9DDCE") or 0)
	end
	function BIG_SLOW.rest_save(): ()
		local took = {}
		for spot, piles in BIG_SLOW.vm_took or {} do
			for pile in piles do took[#took + 1] = { s = spot, p = pile } end
		end
		pcall(vise.storage.set, "zed_big_robbed", {
			at = BIG_SLOW.REST.at, took = took, clean = BIG_SLOW.REST.clean == true,
			rewarded = BIG_SLOW.REST.rewarded == true,
		})
	end
	function BIG_SLOW.big_away(): ()
		local V, ped = BIG_SLOW.REST, Core.player()
		if not ped then return end
		local ok_dead, is_dead = pcall(vise.native.call, "ENTITY::IS_ENTITY_DEAD", "h->b", ped)
		if ok_dead and is_dead == true then
			V.away, V.rewarded = nil, true
			BIG_SLOW.rest_save()
			big_log("Big One: no getaway, player died")
			return
		end
		if (tonumber(Core.nat(BIG_N.GET_WANTED, ped)) or 0) > 0 or Core.nat(BIG_N.WITNESSES, ped) == true then return end
		V.away = nil
		if not V.clean then
			Notice.show("getaway")
			V.rewarded = true
			BIG_SLOW.rest_save()
			return
		end
		if type(ROOT_SLOW.clean_crimes) == "function" then pcall(ROOT_SLOW.clean_crimes, ped, "Big One clean getaway") end
		ROOT_SLOW.clean_left = 15
		if not ROOT_SLOW.reward(BIG_CFG.pro_points_big, "Big One clean getaway") then
			Notice.show("clean_getaway")
		end
		V.rewarded = true
		BIG_SLOW.rest_save()
	end
	function BIG_SLOW.rest_end(reason: string): ()
		local V = BIG_SLOW.REST
		V.at, V.closed, V.away, V.rewarded = nil, false, nil, false
		BIG_SLOW.NAT.got, BIG_SLOW.NAT.base = 0, nil
		BIG_SLOW.vm_done, BIG_SLOW.vm_took, BIG_SLOW.vm_chk, BIG_SLOW.vm_lost_n = {}, {}, {}, {}
		BIG_SLOW.rest_save()
		big_log("Sinfrontera bank reopened: " .. reason)
		local ped = Core.player()
		if ped and BIG_SLOW.vm_spots then
			for _, spot in BIG_SLOW.vm_spots() do
				if BIG_SLOW.vm_base and BIG_SLOW.vm_base[spot.id] then pcall(BIG_SLOW.vm_wipe, ped, spot) end
			end
		end
		if BIG_SLOW.fill_clear then pcall(BIG_SLOW.fill_clear) end
	end
	function BIG_SLOW.rest_tick(x: number, y: number, z: number, near: boolean): ()
		local V = BIG_SLOW.REST
		local now = BIG_SLOW.game_minute()
		if not now then return end
		if V.at == nil and not V.read then
			V.read = true
			local ok, data = pcall(vise.storage.get, "zed_big_robbed")
			if ok and type(data) == "table" and type(data.at) == "number" then
				V.at, V.clean, V.rewarded = data.at, data.clean == true, data.rewarded == true
				for _, entry in type(data.took) == "table" and data.took or {} do
					BIG_SLOW.vm_took[entry.s] = BIG_SLOW.vm_took[entry.s] or {}
					BIG_SLOW.vm_took[entry.s][entry.p] = true
				end
			end
		end
		if not V.at and next(BIG_SLOW.vm_took) ~= nil and not near then
			V.at = now
			V.clean = V.wiped == true or BIG_SLOW.cards.wiped == true
			V.away, V.rewarded = true, false
			BIG_SLOW.rest_save()
			if BIG_SLOW.fill_clear then pcall(BIG_SLOW.fill_clear) end
			big_log("Big One robbed; bank closed for " .. BIG_CFG.big_closed_days .. " in-game days")
		end
		if V.at and now < V.at then BIG_SLOW.rest_end("an older save was loaded") end
		if V.at and now - V.at >= BIG_CFG.big_closed_days * 1440 and not near then BIG_SLOW.rest_end("the closure period expired") end
		if near then V.wiped = nil elseif V.at and not V.rewarded then V.away = true end
		if V.away then BIG_SLOW.big_away() end
		V.closed = V.at ~= nil
	end
	function BIG_SLOW.nat_tick(dt: number, x: number, y: number, z: number): ()
		local T = BIG_SLOW.NAT
		T.t = (T.t or 0) - dt
		if T.t > 0 then return end
		T.t = 1.0
		local radius = BIG_CFG.leave_radius * 2
		local near = (x + 960) ^ 2 + (y + 1240) ^ 2 < radius * radius
		BIG_SLOW.rest_tick(x, y, z, near)
	end
	-- Generic mission-door locking from the upstream runtime, scoped to Big One marks only.
	BIG_SLOW.KEEP_SKIP = { ["0x35B017BFD2270403"] = true }
	BIG_CFG.door_ray_length = 3.0
	local function big_find_door(ped: any, door: any): any
		local heading = type(door.h) == "number" and door.h or 0.0
		local fx, fy = -math.sin(heading), math.cos(heading)
		local sx, sy, sz = door.x, door.y, door.z + 0.5
		local probe = big_nat(BIG_N.LOS_PROBE, sx, sy, sz,
			sx + fx * BIG_CFG.door_ray_length, sy + fy * BIG_CFG.door_ray_length, sz, -1, ped, 4)
		if type(probe) ~= "number" or probe == 0 then return nil end
		local hit, hpos, hnorm, hent = buffer.create(64), buffer.create(64), buffer.create(64), buffer.create(16)
		big_nat(BIG_N.SHAPE_RESULT, probe, hit, hpos, hnorm, hent, false)
		local entity = buffer.tostring(hent)
		if buffer.readi32(hit, 0) ~= 0 and vise.native.handle_valid(entity) then return entity end
		-- The ray fails while the door's collision is still streaming in. Fall back to the door's own model near the mark.
		if type(door.model) == "string" and door.model ~= "nil" then
			local near = big_nat(BIG_N.CLOSEST_OBJ, door.x, door.y, door.z, 2.6, door.model, "0x0000000000000000", false)
			if near and vise.native.handle_valid(near) then return near end
		end
		return nil
	end
	function BIG_SLOW.heist_doors(px: number, py: number, pz: number): ()
		BIG_SLOW.door_marks_t = (BIG_SLOW.door_marks_t or 0) - 1
		if not BIG_SLOW.door_marks or BIG_SLOW.door_marks_t <= 0 then
			local ok_marks, marks = BIG_SLOW.heist_data("heist_marks")
			BIG_SLOW.door_marks, BIG_SLOW.door_marks_t = {}, 5
			if ok_marks and type(marks) == "table" then
				for _, mark in marks do
					if type(mark) == "table" and mark.kind == "door_obj" and type(mark.model) == "string"
						and mark.model ~= "nil" and not BIG_SLOW.KEEP_SKIP[mark.model]
						and mark.action ~= "lock" and not BIG_SLOW.CARD_NAME[mark.role or ""] and not BIG_SLOW.door_held(mark.door_id)
						and type(mark.x) == "number" then
						table.insert(BIG_SLOW.door_marks, mark)
					end
				end
			end
		end
		BIG_SLOW.door_seen, BIG_SLOW.door_ids = BIG_SLOW.door_seen or {}, BIG_SLOW.door_ids or {}
		BIG_SLOW.door_reray = (BIG_SLOW.door_reray or 0) - 1
		if BIG_SLOW.door_reray <= 0 then BIG_SLOW.door_reray = 30 BIG_SLOW.door_ids = {} end
		local ped = Core.player()
		for index, mark in BIG_SLOW.door_marks do
			if Core.dist(px, py, pz, mark.x, mark.y, mark.z) < 60 then
				local id, state = BIG_SLOW.door_ids[index], nil
				if not id then
					local entity = big_find_door(ped, { x = mark.x, y = mark.y, z = mark.z, h = type(mark.h) == "number" and mark.h or 0 })
					if entity then
						local door_id = big_nat(BIG_N.DOOR_FROM_ENTITY, entity)
						if type(door_id) == "string" and door_id ~= "0x0000000000000000" then
							id = door_id
							BIG_SLOW.door_ids[index] = id
						else
							state = "found, but no door id (" .. tostring(door_id) .. ")"
						end
					else
						state = "not found by mission door ray or by model yet (still streaming, retrying)"
					end
				end
				local fx, fy = px + 966.0, py + 1242.0
				local inside = math.abs(fx * 0.940 - fy * 0.342) < 28.0 and math.abs(fx * 0.342 + fy * 0.940) < 30.0
				if id and BIG_SLOW.REST.closed and not inside and mark.z > 4.0 and mark.z < 8.0 then
					if big_nat(BIG_N.DOOR_IS_LOCKED, id) ~= true then big_nat(BIG_N.DOOR_SET_RATIO, id, 0.0, false, 2) end
					big_nat(BIG_N.DOOR_LOCK_STATE, id, 1)
					big_nat(BIG_N.DOOR_FLAGS, id, true, 1, 1, 0)
					state = "bank closed, locked"
				elseif id then
					local locked = big_nat(BIG_N.DOOR_IS_LOCKED, id)
					big_nat(BIG_N.DOOR_LOCK_STATE, id, 0)
					big_nat(BIG_N.DOOR_FLAGS, id, true, 1, 0, 0)
					state = "id " .. tostring(id) .. ", was locked: " .. tostring(locked)
				end
				if BIG_SLOW.door_seen[index] ~= state then
					BIG_SLOW.door_seen[index] = state
					big_log(string.format("mission doors: mark %d (%.1f, %.1f): %s", index, mark.x, mark.y, tostring(state)))
				end
			end
		end
	end
	local function set_language(): ()
		local current = table.find(TR.order, TR.lang) or 1
		TR.lang = TR.order[current % #TR.order + 1]
		pcall(vise.storage.set, "zed_big_language", TR.lang)
		Notice.show("language", TR.names[TR.lang])
	end
	local function restart_music(): ()
		pcall(BIG_SLOW.song_stop)
		if BIG_SLOW.SONG then BIG_SLOW.SONG.out, BIG_SLOW.SONG.t = true, 0 end
	end
	local function toggle_music(): ()
		BIG_CFG.vault_music = not BIG_CFG.vault_music
		if BIG_CFG.vault_music then restart_music() else pcall(BIG_SLOW.song_stop) end
		pcall(vise.storage.set, "zed_big_music", { enabled = BIG_CFG.vault_music, path = BIG_CFG.vault_music_path })
		Notice.show(BIG_CFG.vault_music and "music_on" or "music_off")
	end
	local function cycle_music(): ()
		local current = table.find(BIG_CFG.music_choices, BIG_CFG.vault_music_path) or 1
		BIG_CFG.vault_music_path = BIG_CFG.music_choices[current % #BIG_CFG.music_choices + 1]
		restart_music()
		pcall(vise.storage.set, "zed_big_music", { enabled = BIG_CFG.vault_music, path = BIG_CFG.vault_music_path })
		Notice.show("music_picked", BIG_CFG.vault_music_path)
	end
	local function tick(ped: any, x: number, y: number, z: number, dt: number): ()
		dt = math.max(0, math.min(tonumber(dt) or 0, 0.25))
		last_x, last_y, last_z = x, y, z
		local ok_language_key, language_pressed = pcall(vise.input.just_pressed, BIG_CFG.language_key)
		local ok_music_key, music_pressed = pcall(vise.input.just_pressed, BIG_CFG.music_key)
		local ok_select_key, select_pressed = pcall(vise.input.just_pressed, BIG_CFG.music_select_key)
		if ok_language_key and language_pressed == true then set_language() end
		if ok_music_key and music_pressed == true then toggle_music() end
		if ok_select_key and select_pressed == true then cycle_music() end
		pcall(BIG_SLOW.breach_wait, dt)
		pcall(BIG_SLOW.nat_tick, dt, x, y, z)
		if BIG_SLOW.HOT.fresh then pcall(BIG_SLOW.hot_report) end
		local H = BIG_SLOW.HEIST
		-- far away: a puzzle that was locked after three failed tries can be tried again
		H.try_t = (H.try_t or 0.0) + dt
		if H.try_t >= 1.0 then
			H.try_t = 0.0
			if next(BIG_SLOW.TRY) ~= nil then pcall(BIG_SLOW.try_far, x, y, z) end
		end
		if BIG_SLOW.heist_near(x, y) then H.calm = 8.0 else H.calm = math.max(0.0, H.calm - dt) end
		ROOT_SLOW.big_ui = (x + 960) ^ 2 + (y + 1240) ^ 2 < 22500 -- within 150 m: keep our HUD drawing
		pcall(BIG_SLOW.mark_tick, dt)
		-- The breaching charge on Yasmani's counter. BEFORE the return below: his shop is more than a kilometre from the bank, further down this never
		-- ran there and nobody could pick a charge up (up to build .48).
		local shop = Shop.SHOP
		if BIG_KIT.soon and BIG_KIT.big ~= true and BIG_KIT.drill and type(shop) == "table" and dist(x, y, z, shop.x, shop.y, shop.z) <= 3.0 then
			pcall(BIG_SLOW.breach_ready, true) -- she stands in front of him before his message came: he offers it right away
		end
		local waits, desk = (tonumber(BIG_KIT.order) or 0) > 0 and BIG_KIT.drill == true, Shop.PICK_SPOT
		pcall(Shop.charge_on_desk, waits and dist(x, y, z, desk.x, desk.y, desk.z) <= 40.0, dt)
		if waits and type(shop) == "table" and dist(x, y, z, shop.x, shop.y, shop.z) <= 3.0
			and Shop.YAS.list == nil and not Shop.YAS.pick then
			-- PICK_SPOT and not the shop's own place: that one has no heading, so the prompt hung in the room behind her (up to build .156)
			local at = { x = desk.x, y = desk.y, z = desk.z, h = desk.h, grey = Prompts.faded("take_charge") }
			if big_world_prompt("charge", 1, at, Shop.COUNTER.fit.fwd, Shop.COUNTER.fit.up + 0.15, Prompts.get("take_charge"), dt) then
				big_wp_drop("charge")
				local ok, err = pcall(BIG_SLOW.breach_take)
				if not ok then big_log("breach: taking the charge: " .. tostring(err)) end
			end
		end
		if NPC.CROWD and NPC.CROWD.react then pcall(NPC.eye_fell, ped, x, y) end
		if H.calm <= 0 then
			ROOT_SLOW.big_puzzle = false
			BIG_SLOW.CODE.on = false -- far away: nothing of it goes on, its music neither
			return
		end
		local function run(label: string, fn: any, ...): boolean
			local ok, err = pcall(fn, ...)
			if not ok and H.err[label] ~= tostring(err) then H.err[label] = tostring(err) big_log(label .. ": " .. tostring(err)) end
			return ok
		end
		-- The optional ASI bag bridge and upstream garage helper are intentionally
		-- not called. They are not needed for the core Big One access progression.
		run("cards", BIG_SLOW.card_tick, ped, x, y, z)
		run("alarm", BIG_SLOW.alarm_stars, ped, x, y, z)
		-- The main script only clears unused prompts near its own vaults, so at the Big One an old door prompt stayed registered after
		-- she walked away and kept hiding the game's kick prompt.
		if BIG_WP.card.id and not BIG_WP.card.want then big_wp_drop("card") end
		if not run("wire puzzle", BIG_SLOW.wire_tick, ped, x, y, z, dt) then
			BIG_SLOW.WIRE.on = false
			BIG_SLOW.place_end()
		end
		-- Up to build .107 only the wires ran: the code (server card) and the mirrors (recordings) were started, never ran and never ended, and as
		-- long as one is on card_tick shows no prompt at all. So no server card, and X2 kept its BANK CARD NEEDED.
		if BIG_SLOW.CODE.on or BIG_SLOW.WIRE.on or BIG_SLOW.MIR.on then pcall(BIG_SLOW.dev_tick) end
		if not run("code puzzle", BIG_SLOW.code_tick, ped, x, y, z, dt) then
			BIG_SLOW.CODE.on = false
			BIG_SLOW.place_end()
		end
		if not run("mirror puzzle", BIG_SLOW.mir_tick, ped, x, y, z, dt) then
			BIG_SLOW.MIR.on = false
			BIG_SLOW.place_end()
		end
		-- the debug labels wait meanwhile: with them the screen is over the game's 400 pictures and parts of the puzzle would be missing (log of build .108)
		ROOT_SLOW.big_puzzle = BIG_SLOW.CODE.on or BIG_SLOW.WIRE.on or BIG_SLOW.MIR.on
		pcall(BIG_SLOW.reader_lights, x, y, z)
		run("elevator", BIG_SLOW.lift_tick, ped, x, y, z, dt)
		if not run("basement breach", BIG_SLOW.bang_tick, ped, x, y, z, dt) then BIG_SLOW.BANG.busy = nil end
		pcall(BIG_SLOW.song_tick, x, y, z)
		run("guards and staff", NPC.eye_tick, ped, x, y, z, dt)
		pcall(BIG_SLOW.closed_tip, x, y)
		if BIG_SLOW.sg and #BIG_SLOW.sg > 0 then run("loot stacks", BIG_SLOW.stack_tick) end
		if BIG_SLOW.sg and #BIG_SLOW.sg > 0 then run("vault money, physics", BIG_SLOW.vm_physics, ped, x, y, z, dt) end
		run("mission NPCs", NPC.tick, ped, x, y, z, dt)
		run("locker loot", BIG_SLOW.fill_scan, ped, x, y, z, dt)
		BIG_SLOW.door_t = (BIG_SLOW.door_t or 0) + dt
		if BIG_SLOW.door_t >= 2.0 then
			BIG_SLOW.door_t = 0.0
			pcall(BIG_SLOW.heist_doors, x, y, z)
			pcall(BIG_SLOW.hide_tick, ped, x, y, z)
			if not BIG_SLOW.vm_adj then run("basement loot", BIG_SLOW.vm_tick, ped, x, y, z) end
		end
	end
	local function unload(cleanup_ped: any?): ()
		local current_ped = cleanup_ped or Core.player()
		if current_ped then
			for name in NPC.CROWD and NPC.CROWD.live or {} do pcall(NPC.drop, name) end
			for kind in BIG_SLOW.CARD_KIND or {} do pcall(BIG_SLOW.card_drop, kind) end
			if BIG_SLOW.vm_spots and BIG_SLOW.vm_base then
				for _, spot in BIG_SLOW.vm_spots() do
					if BIG_SLOW.vm_base[spot.id] then pcall(BIG_SLOW.vm_wipe, current_ped, spot) end
				end
			end
			pcall(BIG_SLOW.place_end) -- not left standing at a PC
			pcall(BIG_SLOW.bang_remove, current_ped)
			for _, pad in BIG_SLOW.cards and BIG_SLOW.cards.pad or {} do
				pcall(BIG_SLOW.kill, pad.copy)
				pad.copy, pad.copy_key = nil, nil
				pcall(BIG_SLOW.keypad_show, current_ped, pad, true)
			end
			if BIG_SLOW.LIFT and BIG_SLOW.LIFT.set == false then pcall(BIG_SLOW.lift_floors, true) end
		end
		-- what of the game's was only out of sight comes back
		for e in pairs(BIG_SLOW.HID) do
			if vise.native.handle_valid(e) and Core.nat(BIG_N.ENTITY_EXISTS, e) == true then
				Core.nat(BIG_N.SET_VISIBLE, e, true)
				Core.nat(BIG_N.SET_COLLISION, e, true, true, false)
			end
		end
		table.clear(BIG_SLOW.HID)
		pcall(BIG_SLOW.song_stop)
		if BIG_SLOW.fill_clear then pcall(BIG_SLOW.fill_clear) end
		pcall(BIG_SLOW.mark_drop)
		pcall(big_wp_drop, "card")
		pcall(big_wp_drop, "bang")
		pcall(big_wp_drop, "charge")
		big_save_state()
		persist_kit()
		big_log("mission-owned NPCs, prompts, audio and map marker cleaned up")
	end
	local function player_changed(previous_ped: any?): ()
		unload(previous_ped)
		pcall(Core.SLOW.zone_clear, 99)
		pcall(BIG_SLOW.big_fresh, "player character changed")
		BIG_SLOW.HEIST.calm = 0.0
	end
	-- an older save was loaded (ZED_BankState.luau noticed the clock going back): cards, guards, alarm and doors start over
	Core.SLOW.big_loaded = function(): ()
		local C = BIG_SLOW.cards
		if NPC.eye_dirty() or next(C.have) ~= nil or next(C.open) ~= nil or C.alarm_cut or C.wiped or (BIG_SLOW.NAT.got or 0) > 0 or BIG_SLOW.BANG.blown then
			BIG_SLOW.big_fresh("a save was loaded")
		end
	end
	-- what Yasmani's list (ZED_Shop.luau) needs to sell more breaching charges after the first free one
	Core.SLOW.charge_shop = {
		sells = function(): boolean return BIG_KIT.big == true end,
		wanted = function(): boolean return BIG_KIT.big ~= true and BIG_KIT.soon ~= true end, -- not earned yet
		earned = function(way: string?): () if BIG_KIT.big ~= true and BIG_KIT.soon ~= true then BIG_SLOW.breach_soon(way) end end,
		-- she got away from small bank vi: how many different ones by now, and whether this one is new
		robbed = function(vi: number): (number, boolean)
			local banks = type(BIG_KIT.banks) == "table" and BIG_KIT.banks or {}
			local new = banks["b" .. vi] ~= true
			banks["b" .. vi] = true
			BIG_KIT.banks = banks
			if new then persist_kit() end
			local n = 0
			for _ in pairs(banks) do n += 1 end
			return n, new
		end,
		waiting = function(): boolean return (tonumber(BIG_KIT.order) or 0) > 0 end,
		order = function(): ()
			BIG_KIT.order = (tonumber(BIG_KIT.order) or 0) + 1
			persist_kit()
			big_log("breach: a charge was bought, " .. BIG_KIT.order .. " on his counter, she carries " .. tostring(BIG_KIT.breach or 0))
		end,
	}
	return {
		ready = true,
		tick = tick,
		unload = unload,
		player_changed = player_changed,
		set_language = set_language,
		set_music_path = function(path: string)
			if type(path) ~= "string" or path == "" then return false end
			BIG_CFG.vault_music_path = path
			pcall(vise.storage.set, "zed_big_music", { enabled = BIG_CFG.vault_music, path = path })
			return true
		end,
	}
end
