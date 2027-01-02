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
-- Useful here: map/blip coordinates -> locations.txt, locations_surveyed.txt; prop model names -> objects.txt.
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
-- ZED_BankHeist map placements: bank responses, boundaries, blips and active red zones.
local Core = require("ZED_Core/ZED_Core") -- the mother file: settings, natives, log, helpers
local LOGS = Core.LOGS -- ZED_Logs.luau is there
local Hud = require("ZED_Core/ZED_Hud")
local DeathSquad = require("ZED_Core/ZED_DeathSquad")

return function()
 local CFG, log_ = Core.CFG, Core.log
 local LOOK, TEXT, VAULTS, SLOW = Hud.LOOK, Hud.TEXT, Core.VAULTS, Core.SLOW
function SLOW.response_clear(i: number)
	local R = SLOW.heist.responses[i]
	if not R then return end
	SLOW.heist.responses[i] = nil
	DeathSquad.delete(R)
end
-- Time is up for units that came without a red zone (an alarm without a countdown): they leave like the others, they used to be forgotten here.
function SLOW.response_retire(i: number)
	local R = SLOW.heist.responses[i]
	if not R then return end
	if SLOW.heist.zones[i] then SLOW.response_clear(i) return end
	SLOW.heist.responses[i] = nil
	R.blips = R.blips or {}
	SLOW.heist.zones[i] = R
	SLOW.zone_retire(i)
end
function SLOW.response_make(i: number)
	if not VAULTS[i] then return end
	-- A response is single-flight per bank. Repeated alarm callbacks must not
	-- discard an in-progress async spawn and start another cruiser request.
	local existing = SLOW.heist.responses[i]
	if existing then return existing end
	local cx, cy, cz, r = SLOW.redzone_coords(i)
	local response = { i = i, x = cx, y = cy, z = cz, r = r, left = CFG.red_zone_seconds,
		spawn_cooldown = 0.0, dispatch_destinations = {}, officers = {}, cruisers = {}, cops = {} }
	SLOW.heist.responses[i] = response
	return response
end
function SLOW.zone_retire(i: number)
	local Z = SLOW.heist.zones[i]
	if not Z or Z.retreating then return end
	Z.retreating = true
	Z.retreat_elapsed = 0.0
	DeathSquad.withdraw(Z)
	for _, id in ipairs(Z.blips or {}) do DeathSquad.blip_away(id) end
	table.clear(Z.blips)
	local stars = tonumber(Core.nat(Core.N.GET_WANTED, SLOW.ped)) or 0
	if stars > 0 then if LOGS then log_(string.format("red zone expired: bank=%d; she has %d stars, the units stay in pursuit", i, stars)) end return end
	if LOGS then log_(string.format("red zone expired: bank=%d; scene closed, cruisers/drivers withdrawing (despawn %.0fm), helicopter (despawn %.0fm)",
		i, tonumber(CFG.zone_cruiser_despawn_distance) or 175.0, tonumber(CFG.zone_despawn_distance) or 450.0)) end
end
function SLOW.zone_clear(only: number?)
	for vi, Z in pairs(SLOW.heist.zones) do
		if not only or vi == only then
			DeathSquad.delete(Z)
			SLOW.heist.zones[vi] = nil
		end
	end
	if not only then
		for i in pairs(SLOW.heist.responses) do SLOW.response_clear(i) end
		if Core.ESP then Core.ESP.units_clear() end
	end
end
function SLOW.redzone_coords(i: number)
	local v = VAULTS[i]
	local cx, cy, cz, r = v and v.door.x or 0, v and v.door.y or 0, v and v.door.z or 0, CFG.bank_radius
	if v and v.area and #v.area >= 3 then
		cx, cy, r = 0, 0, 0
		for _, q in ipairs(v.area) do cx += q.x / #v.area; cy += q.y / #v.area end
		for _, q in ipairs(v.area) do r = math.max(r, math.sqrt((q.x - cx) ^ 2 + (q.y - cy) ^ 2)) end
	end
	local rz = CFG.redzone_banks and CFG.redzone_banks[i]
	if type(rz) == "table" then
		cx = rz.x or cx; cy = rz.y or cy; cz = rz.z or cz; r = rz.r or r
	end
	return cx, cy, cz, r
end
-- PROTECTED RED-ZONE BLINK IMPLEMENTATION:
-- Keep the original BLIP_ADD_FOR_RADIUS handle for the full zone lifetime.
-- GTA VI's verified blip_modifier_hidden modifier hides/shows that same handle;
-- never remove/recreate the active wanted-radius circle during either blink.
local REDZONE_HIDDEN_MODIFIER = 0xB946AEF0 -- joaat("blip_modifier_hidden")
local function zone_blip_set_hidden(Z: any, hidden: boolean): boolean
	if not Z or type(Z.blips) ~= "table" then return false end
	local changed = false
	for _, id in ipairs(Z.blips) do
		if type(id) == "number" and id > 0 then
			local native = hidden and "MAP::BLIP_ADD_MODIFIER" or "MAP::BLIP_REMOVE_MODIFIER"
			local ok, result = pcall(vise.native.call, native, "i32,u32->b", id, REDZONE_HIDDEN_MODIFIER)
			changed = changed or (ok and result ~= false)
		end
	end
	Z.blip_hidden = hidden
	return changed
end

function SLOW.zone_appear_blink(Z: any, dt: number)
	if not Z or Z.appear_blink_done or not Z.appear_blink_active then return end
	Z.appear_blink_elapsed = (Z.appear_blink_elapsed or 0.0) + math.max(0.0, tonumber(dt) or 0.0)
	local interval = math.max(0.08, tonumber(CFG.zone_appear_blink_speed) or 0.20)
	local count = math.max(0, math.floor(tonumber(CFG.zone_appear_blink_count) or 2))
	if count == 0 then Z.appear_blink_active = false; Z.appear_blink_done = true; return end
	while Z.appear_blink_active and Z.appear_blink_elapsed >= interval do
		Z.appear_blink_elapsed -= interval
		if not Z.appear_blink_hidden then
			zone_blip_set_hidden(Z, true)
			Z.appear_blink_hidden = true
			if LOGS then log_(string.format("red-zone arrival blink: bank=%d hidden cadence=%.2fs (same blip)", Z.i, interval)) end
		else
			zone_blip_set_hidden(Z, false)
			Z.appear_blink_hidden = false
			Z.appear_blink_cycles = (Z.appear_blink_cycles or 0) + 1
			if LOGS then log_(string.format("red-zone arrival blink: bank=%d visible cycle=%d/%d cadence=%.2fs (same blip)", Z.i, Z.appear_blink_cycles, count, interval)) end
			if Z.appear_blink_cycles >= count then
				Z.appear_blink_active = false
				Z.appear_blink_done = true
				if LOGS then log_(string.format("red-zone arrival blink complete: bank=%d cycles=%d; blip handle retained", Z.i, count)) end
			end
		end
	end
end

-- Blink the same active native radius blip during the final four seconds.
function SLOW.zone_blink(Z: any, dt: number)
	if not Z or type(Z.left) ~= "number" then return end
	local start_at = math.max(0.0, tonumber(CFG.zone_blink_start) or 4.0)
	if Z.left > start_at then
		Z.blink_started = false
		Z.blink_elapsed = 0.0
		return
	end
	if not Z.blink_started then
		Z.blink_started = true
		Z.blink_elapsed = 0.0
		Z.blink_hidden = false
		if LOGS then log_(string.format("red-zone blink started: bank=%d remaining=%.2fs", Z.i, Z.left)) end
	end
	Z.blink_elapsed = (Z.blink_elapsed or 0.0) + math.max(0.0, tonumber(dt) or 0.0)
	local urgent = Z.left <= 2.0
	local interval = urgent
		and math.max(0.08, tonumber(CFG.zone_blink_urgent_speed) or 0.12)
		or math.max(0.08, tonumber(CFG.zone_blink_speed) or 0.35)
	if Z.blink_elapsed < interval then return end
	Z.blink_elapsed -= interval
	if not Z.blink_hidden then
		zone_blip_set_hidden(Z, true)
		Z.blink_hidden = true
		if LOGS then log_(string.format("red-zone blink: bank=%d hidden remaining=%.2fs cadence=%.2fs (same blip)", Z.i, Z.left, interval)) end
	else
		zone_blip_set_hidden(Z, false)
		Z.blink_hidden = false
		if LOGS then log_(string.format("red-zone blink: bank=%d visible remaining=%.2fs cadence=%.2fs (same blip)", Z.i, Z.left, interval)) end
	end
end
-- DO NOT DISABLE THIS: creates the active red-zone state and its required minimap blip/circle.
function SLOW.zone_make(i: number)
	local v = VAULTS[i]
	if not v or CFG.red_zone_seconds <= 0 then return end
	-- Do not recreate an already-active zone: doing so resets its lifetime and
	-- can keep the same red zone alive indefinitely when multiple events fire.
	local existing = SLOW.heist.zones[i]
	if existing and existing.retreating then
		-- the units of the robbery before are still on their way home (or after her): they go on doing that under another number
		if SLOW.heist.zones[i + 1000] then SLOW.zone_clear(i + 1000) end
		SLOW.heist.zones[i + 1000], SLOW.heist.zones[i] = existing, nil
		if LOGS then log_("clean-up: bank " .. i .. " is robbed again, the units of the time before leave on their own") end
	elseif existing then
		return existing
	end
	-- Preserve a response that may already have an async cruiser/helicopter
	-- request in flight. Remove it from the response registry before zone_clear
	-- so single-zone cleanup cannot release its request IDs.
	local pending_response = SLOW.heist.responses[i]
	if pending_response then SLOW.heist.responses[i] = nil end
	SLOW.zone_clear(if SLOW.fixed("multi_zone") then i else nil)
	local cx, cy, cz, r = SLOW.redzone_coords(i)
	local Z = { i = i, x = cx, y = cy, z = cz, r = r, left = CFG.red_zone_seconds, armed = false, triggered = false,
		blips = {} :: { number }, dispatch_destinations = pending_response and pending_response.dispatch_destinations or {},
		officers = pending_response and pending_response.officers or {},
		cruisers = pending_response and pending_response.cruisers or {},
		cops = pending_response and pending_response.cops or {},
		spawn_state = pending_response and pending_response.spawn_state or nil,
		spawn_cooldown = pending_response and pending_response.spawn_cooldown or 0.0,
		spawn_angle = pending_response and pending_response.spawn_angle or 0.0,
		helicopter = pending_response and pending_response.helicopter or nil,
		wrecks = pending_response and pending_response.wrecks or nil,
		wreck_seen = pending_response and pending_response.wreck_seen or nil,
		helicopter_cooldown = pending_response and pending_response.helicopter_cooldown or 0.0 }
	if pending_response then
		if LOGS then log_(string.format("bank response transferred into red-zone state; bank=%d cruiser_spawn_in_flight=%s helicopter_active=%s",
			i, tostring(Z.spawn_state ~= nil), tostring(Z.helicopter ~= nil))) end
	end
	local function red(what: string, ok: boolean, id: any)
		if not ok or type(id) ~= "number" or id == 0 then
			if LOGS then log_("red zone: " .. what .. " was not made: " .. tostring(id)) end
			return
		end
		table.insert(Z.blips, id)
		if LOGS then log_(string.format("red zone: %s %d, radius %.0f m, lifetime %.1f s", what, id, r, Z.left)) end
		-- a name for the map's hover label (without one it shows an empty black box)
		if not SLOW.zone_key then
			local ok_key, key, why = pcall(function() return vise.gameui.text_key(TEXT.zone_name) end)
			if ok_key and type(key) == "number" then
				SLOW.zone_key = key
			else
				if LOGS then log_("red zone: no name text: " .. tostring(if ok_key then why else key)) end
			end
		end
		if SLOW.zone_key then
			pcall(vise.native.call, "MAP::_BLIP_SET_TEXT_BY_HASH", "i32,u32->", id, SLOW.zone_key)
		end
	end
	-- the game's own police wanted area style (blip_style_wanted_radius): a circle, no pin
	-- DO NOT DISABLE THIS: the active red-zone minimap circle is required gameplay feedback.
	Z.show = function()
		red("circle", pcall(vise.native.call, "MAP::BLIP_ADD_FOR_RADIUS", "u32,v3,f32,b->i32", LOOK.zone_style, cx, cy, cz, r, false))
	end
	Z.show()
	-- Two initial hide/show cycles; cadence and count are configured in ZED_Alarms.luau.
	Z.appear_blink_active = (tonumber(CFG.zone_appear_blink_count) or 2) > 0
	Z.appear_blink_done = not Z.appear_blink_active
	Z.appear_blink_elapsed, Z.appear_blink_hidden, Z.appear_blink_cycles = 0.0, false, 0
	-- Expiry warning starts separately in the final four seconds.
	Z.flip_t, Z.blink_hidden = 0, false
	Z.patrol_t = CFG.zone_patrol_refresh or 6.0
	Z.spawn_cooldown = 0.0
	SLOW.heist.zones[i] = Z
	if SLOW.save_heat then SLOW.save_heat() end
end

-- The red circle of the big bank on the map, the same look as at the small ones.
local function big_circle(Z: any): ()
	local ok, id = pcall(vise.native.call, "MAP::BLIP_ADD_FOR_RADIUS", "u32,v3,f32,b->i32", LOOK.zone_style, Z.x, Z.y, Z.z, Z.red, false)
	if ok and type(id) == "number" and id ~= 0 then
		table.insert(Z.blips, id)
		if LOGS then log_(string.format("red zone: big bank, circle %d, radius %.0f m", id, Z.red)) end
		if not SLOW.zone_key then
			local ok_key, key = pcall(function() return vise.gameui.text_key(TEXT.zone_name) end)
			if ok_key and type(key) == "number" then SLOW.zone_key = key end
		end
		if SLOW.zone_key then pcall(vise.native.call, "MAP::_BLIP_SET_TEXT_BY_HASH", "i32,u32->", id, SLOW.zone_key) end
	else
		if LOGS then log_("Big One red zone: native radius blip was not created: " .. tostring(id)) end
	end
end
-- HER STARS STAY (wished by the user): once she has them at the big bank they do not go while she is in its red zone (all of it, wished for build .311), or within 300 m of it when the red zone is over. Further away the game decides, as
-- everywhere: that is how she gets rid of them. Dead, arrested or suddenly somewhere else = it is over. A trainer that takes them away again and again wins.
function SLOW.big_stars(Z: any, x: number, y: number, wanted: number, dt: number): ()
	if CFG.big_stars_stay == false or Z.quiet or Z.no_more then return end
	local K = Z.kept or { most = 0, gone = 0.0, n = 0, t = 0.0 }
	Z.kept = K
	local jumped = K.x and (x - K.x) ^ 2 + (y - K.y) ^ 2 > 3600.0
	K.x, K.y = x, y
	K.t += dt
	if K.t > 60.0 then K.t, K.n = 0.0, 0 end
	local ok, dead = pcall(vise.native.call, "ENTITY::IS_ENTITY_DEAD", "h->b", SLOW.ped)
	if jumped or SLOW.fell or ok and dead == true then K.most, K.gone = 0, 0.0 return end -- SLOW.fell = dead or arrested a moment ago
	if (x - Z.x) ^ 2 + (y - Z.y) ^ 2 > (if Z.retreating then 300.0 else math.max(300.0, Z.red or 0.0)) ^ 2 then K.most, K.gone = wanted, 0.0 return end
	K.most = math.max(K.most, wanted)
	local top = tonumber(Core.nat(Core.N.GET_MAX_WANTED)) or 0
	if top > 0 then K.most = math.min(K.most, top) end -- never more than the limit below allows
	if wanted >= K.most then K.gone = 0.0 return end -- fewer stars than before counts as well, not only none (build .311)
	K.gone += dt
	if K.gone < 1.0 or K.n >= 5 then return end
	K.gone, K.n = 0.0, K.n + 1
	Core.nat(Core.N.SET_WANTED, SLOW.ped, K.most)
	if K.n <= 2 or K.n == 5 then if LOGS then log_(string.format("red zone: big bank, her stars went from %d to %d near it, given back%s", K.most, wanted, K.n == 5 and " for the last time in this minute" or "")) end end
end
-- NO SIX STARS FOR THE BIG BANK (wished by the user, build .261). From her first star there on the game may give her big_star_cap at most. Once she has that many a clock runs for
-- big_star_cap_minutes; then the limit goes and the game decides. All stars gone for ten seconds = over, the next robbery begins anew. Its own clock on every frame: the red zone may be long gone by then.
local TOP = { on = false, done = false, t = nil :: number?, gone = 0.0, look = 0.0, was = nil :: number? }
local function top_off(why: string): ()
	if not TOP.on then return end
	TOP.on = false
	local now = tonumber(Core.nat(Core.N.GET_MAX_WANTED)) or 0
	if now > 0 then Core.nat(Core.N.SET_MAX_WANTED, math.max(TOP.was or 6, 6)) end -- 0 = a small bank holds it just now
	if LOGS then log_("big bank: the limit for her stars is off, " .. why) end
end
SLOW.big_star_free = top_off
Core.each_frame(function(dt: number)
	if SLOW.paused or not SLOW.ped then return end
	-- EVERY FRAME while it holds (reported by the user, build .265: six stars all the same): giving stars raises the game's highest level by itself, and other mods may raise it too
	if TOP.on then
		local cap = math.clamp(math.floor(tonumber(CFG.big_star_cap) or 5), 1, 5)
		local high, now = tonumber(Core.nat(Core.N.GET_MAX_WANTED)) or 0, tonumber(Core.nat(Core.N.GET_WANTED, SLOW.ped)) or 0
		if high > cap or now > cap then
			Core.nat(Core.N.SET_MAX_WANTED, cap)
			if now > cap then Core.nat(Core.N.SET_WANTED, SLOW.ped, cap) end
			TOP.n = (TOP.n or 0) + 1
			if TOP.n <= 12 then if LOGS then log_(string.format("big bank: stars held at %d: she had %d, the game allowed %d (%d)", cap, now, high, TOP.n)) end end
		end
	end
	TOP.look += dt
	if TOP.look < 0.25 then return end
	local step = TOP.look
	TOP.look = 0.0
	local most = math.clamp(math.floor(tonumber(CFG.big_star_cap) or 5), 0, 5)
	if most == 0 then top_off("switched off") return end
	local Z = SLOW.heist.zones[99]
	if not TOP.on and not TOP.done and not Z then return end
	local w = tonumber(Core.nat(Core.N.GET_WANTED, SLOW.ped)) or 0
	if w <= 0 then
		TOP.gone += step
		if TOP.gone >= 10.0 then
			top_off("her stars are gone")
			TOP.done, TOP.t, TOP.was = false, nil, nil
		end
		return
	end
	TOP.gone = 0.0
	if TOP.done then return end
	if not TOP.on then
		TOP.on, TOP.t = true, nil
		if LOGS then log_(string.format("big bank: at most %d stars for this one", most)) end
	end
	local max = tonumber(Core.nat(Core.N.GET_MAX_WANTED)) or 0
	if max > most then
		TOP.was = max
		Core.nat(Core.N.SET_MAX_WANTED, most)
	end
	if w > most then Core.nat(Core.N.SET_WANTED, SLOW.ped, most) end
	if w >= most and not TOP.t then
		TOP.t = math.clamp(tonumber(CFG.big_star_cap_minutes) or 15.0, 0.0, 240.0) * 60.0
		if LOGS then log_(string.format("big bank: %d stars, the limit holds for %.0f more minutes", most, TOP.t / 60.0)) end
	end
	if TOP.t then
		TOP.t -= step
		if TOP.t <= 0.0 then
			TOP.done = true
			top_off("its time is over, the game decides now")
		end
	end
end)
-- Every tick of the active zone of the big bank. It stays as long as she is wanted near the bank (zone_big_hold), as the replacements for fallen officers do,
-- and then runs out with its last seconds of blinking. Once a second: is the circle still on the map? Taken away by the game = made again, three times.
function SLOW.zone_big_tick(Z: any, x: number, y: number, wanted: number, dt: number): ()
	local last = math.max(1.0, tonumber(CFG.zone_blink_start) or 4.0) + 0.5
	if CFG.zone_big_hold ~= false and Z.left < last and not Z.blink_started and (wanted > 0 or Z.kept and Z.kept.most > 0) and (x - Z.x) ^ 2 + (y - Z.y) ^ 2 <= math.max(300.0, Z.red) ^ 2 then
		if not Z.held then
			Z.held = true
			if LOGS then log_("red zone: big bank, it stays while she is wanted near the bank") end
		end
		Z.left = last
	end
	Z.circle_t = (Z.circle_t or 0.0) + dt
	if Z.circle_t < 1.0 or not Z.appear_blink_done or Z.blink_started then return end
	Z.circle_t = 0.0
	local id = Z.blips[1]
	local ok, bx, by = false, nil :: any, nil :: any
	if id then ok, bx, by = pcall(vise.native.call, "MAP::GET_BLIP_COORDS", "i32->v3", id) end
	local there = ok and type(bx) == "number" and (bx ~= 0 or by ~= 0)
	if there ~= Z.circle_there then
		Z.circle_there = there
		if LOGS then log_("red zone: big bank, circle " .. tostring(id) .. (there and " is on the map" or " is NOT on the map")) end
	end
	if not there and (Z.circle_new or 0) < 3 then
		Z.circle_new = (Z.circle_new or 0) + 1
		if id then
			local b = buffer.create(4)
			buffer.writei32(b, 0, id)
			pcall(vise.native.call, "MAP::REMOVE_BLIP", "buf->", b)
		end
		table.clear(Z.blips)
		big_circle(Z)
	end
end

-- Dedicated Big One red zone. It shares ZED's existing zone lifecycle and
-- cruiser/helicopter dispatcher, but never aliases a normal bank index or
-- calls zone_clear(), so the eight-bank scenarios remain untouched.
function SLOW.zone_make_at(i: number, cx: number, cy: number, cz: number, radius: number, px: number, py: number)
	local lasts = tonumber(CFG.big_red_zone_seconds) or CFG.red_zone_seconds -- its own time (wished by the user)
	if lasts <= 0 then return nil end
	local existing = SLOW.heist.zones[i]
	if existing and existing.retreating then
		if DeathSquad.after_her(existing) or existing.hunt == true then -- after her already, and the fallen are replaced
			existing.hunt, existing.hunt_clear = true, 0.0
			return existing
		end
		-- the units of the alarm before are on their way home: they go on doing that under another number, new ones come
		if SLOW.heist.zones[i + 1000] then SLOW.zone_clear(i + 1000) end
		SLOW.heist.zones[i + 1000], SLOW.heist.zones[i] = existing, nil
		existing.no_more = true
		if LOGS then log_("Big One: a new alarm while the units of the last one leave, new ones are sent") end
	elseif existing then
		return existing
	end
	local Z = {
		i = i, x = cx, y = cy, z = cz, r = radius, -- r = the scene: where the units park and start
		-- red = the red zone for her: two miles, but only the scene itself when she has cut the alarm box (rule of the user, build .309)
		red = if SLOW.big_alarm_cut and SLOW.big_alarm_cut() then radius else math.max(radius, tonumber(CFG.big_red_zone_metres) or 3219.0),
		left = lasts, armed = false, triggered = false,
		big_one = true, blips = {}, dispatch_destinations = {},
		officers = {}, cruisers = {}, cops = {}, spawn_state = nil,
		spawn_cooldown = 0.0, spawn_angle = 0.0, helicopter = nil,
		helicopter_cooldown = 0.0,
	}
	local metres = math.sqrt((px - cx) ^ 2 + (py - cy) ^ 2)
	Z.triggered, Z.armed = metres <= Z.red, metres > Z.red
	big_circle(Z)
	Z.appear_blink_active = (tonumber(CFG.zone_appear_blink_count) or 2) > 0
	Z.appear_blink_done = not Z.appear_blink_active
	Z.appear_blink_elapsed, Z.appear_blink_hidden, Z.appear_blink_cycles = 0.0, false, 0
	Z.flip_t, Z.blink_hidden = 0, false
	Z.patrol_t = CFG.zone_patrol_refresh or 6.0
	SLOW.heist.zones[i] = Z
	if LOGS then log_(string.format("Big One dispatched through ZED red-zone lifecycle: id=%d centre=(%.1f, %.1f) radius=%.1f lifetime=%.1f",
		i, cx, cy, radius, Z.left)) end
	return Z
end

end
