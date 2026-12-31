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
-- The parts, each in its own file. In this file: the lift, the vault music, the marker on the map.
-- The ORDER matters: later parts use what earlier ones set up.
local PARTS = {
	require("ZED_Core/ZED_BigData"),
	require("ZED_Core/ZED_BigLoot"),
	require("ZED_Core/ZED_BigCards"),
	require("ZED_Core/ZED_BigPuzzles"),
	require("ZED_Core/ZED_BigDoors"),
	require("ZED_Core/ZED_DoorList").big_one, -- and the labels of ZED_Debug.luau, if it is there
	require("ZED_Core/ZED_BigRooms"),
	require("ZED_Core/ZED_NPC").big_one,
	require("ZED_Core/ZED_BigBreach"),
}

local LOGS = require("ZED_Core/ZED_Core").LOGS -- ZED_Logs.luau is there
return function(E: any): ()
local Notice = require("ZED_Core/ZED_Notice")
local ACQ = E.ACQ
local CFG = E.CFG
local LOGN = E.LOGN
local N = E.N
local RELEASE = E.RELEASE
local SLOW = E.SLOW
local log_ = E.log_
local nat = E.nat
local toast = E.toast

for _, part in ipairs(PARTS) do part(E) end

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
function SLOW.lift_tick(ped, x: number, y: number, z: number, dt: number): ()
	local L = SLOW.LIFT
	if (x + 965) ^ 2 + (y + 1240) ^ 2 > 4900 then L.inside, L.cx, L.nag, L.out = false, nil, nil, 0.0 return end
	L.look = (L.look or 0.0) + dt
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
			L.set = nil
			LOGN.n = 0
			if LOGS then log_(string.format("elevator: 0x%08X, got in at %.2f, %.2f, %.2f on floor %s, vault is floor %d, roof is floor %d, car at %s", id % 4294967296, x, y, z,
				tostring(f), L.vault, L.roof, L.cx and string.format("%.2f, %.2f, %.2f", L.cx, L.cy, L.cz) or "?")) end
		end
		L.inside = inside
		-- the notice about the card: once per visit. A new visit = she was out on the street for 10 s (as wished by the user)
		local r = not inside and z < 12.0 and SLOW.room_near(x, y, z) or nil
		L.out = if inside or z >= 12.0 or r and r.kind ~= "outside" then 0.0 else (L.out or 0.0) + L.look
		L.look = 0.0
		if L.out >= 10.0 then L.nag = nil end
		local card = SLOW.cards.have.card1 == true or SLOW.cards.have.card2 == true
		if inside then
			if L.set ~= card then SLOW.lift_floors(card) end
			if not card and not L.nag then L.nag = true Notice.show("security_needed") end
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
SLOW.SONG = { id = "0x2CBB0CADF6E3B17B", t = 0 } :: any
-- name = a notice of ZED_Notice.luau; in the release only in the log
function SLOW.say_dev(name: string, ...: any): ()
	if RELEASE then
		if LOGS then log_(Notice.words(name, ...)) end
	else
		Notice.show(name, ...)
	end
end
function SLOW.ear(): ()
	local cx, cy, cz = nat(N.CAM_COORD)
	local _, _, hz = nat(N.CAM_ROT, 2)
	if type(cx) == "number" and type(hz) == "number" then pcall(vise.audio.listener, cx, cy, cz, hz) end
end
function SLOW.song_play(x: number, y: number, z: number): boolean
	if not CFG.vault_music or type(vise.audio) ~= "table" or type(vise.audio.play_at) ~= "function" then return false end
	SLOW.SONG.voice = nil
	SLOW.ear()
	local path = type(CFG.vault_music_path) == "string" and CFG.vault_music_path or "ZED_Sounds/vault_song.wav"
	local paths = { path }
	if string.sub(path, -4) == ".wav" then table.insert(paths, string.sub(path, 1, -5) .. ".opus") end
	for _, candidate in paths do
		local ok, v = pcall(vise.audio.play_at, candidate, x, y, z + 1.5, { near = 18, far = 80, volume = CFG.vault_music_volume })
		if ok and type(v) == "number" and v ~= 0 then SLOW.SONG.voice = v break end
	end
	LOGN.n = 0
	if LOGS then log_("vault song: " .. (SLOW.SONG.voice and ("playing " .. path) or ("not played (check custom file path: " .. path .. ")"))) end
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
		if LOGS then log_("map: the bank's marker " .. (left and "could not be removed" or "removed")) end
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
		if LOGS then log_("map: no marker for the big bank") end
		return
	end
	M.id = id
	pcall(vise.native.call, "0xDDBB343E2839E45E", "i32,u32->", id, M.name)
	pcall(vise.storage.set, "big_mark", { look = M.look, id = id })
	if LOGS then log_(string.format("map: the big bank is marked, look %s, number %d, box %s", M.look, id, tostring(M.vol))) end
end
SLOW.NAT = { t = 0.0, lit = 0x1FB50A82, desc = vise.joaat("bhm_big_card"), pick = nil } :: any
SLOW.NAT.banks = { 0xC55CCA6C, 0x07B6E194, 0xF11A988D, 0x7E8E1A62, 0x9DAAA2F6, 0x22C7CE5A, 0x6F955EDD, 0x2B180578, 0x0C2F516B, 0xB23735CD, 0x1566072A, 0xE9F95DF9, 0x4E0EF11D, 0x1DCAC6D7, 0xA1EAC464, 0x03AA7058, 0x2B79E9B6, 0xED362A35, 0xA973392D, 0x9B0E2588 }
SLOW.NAT.words = "The city's main bank. The marked bills lie in a vault in the basement. You need ~b~keycards~b~ and a ~b~breaching charge~b~."
end
