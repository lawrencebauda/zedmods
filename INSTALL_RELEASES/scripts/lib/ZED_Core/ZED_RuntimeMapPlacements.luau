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
local Hud = require("ZED_Core/ZED_Hud")

return function(E)
 local CFG, log_ = Core.CFG, Core.log
 local LOOK, TEXT, VAULTS, SLOW = Hud.LOOK, Hud.TEXT, Core.VAULTS, Core.SLOW
 local debug_cop_esp_clear = E.COP.debug_cop_esp_clear
 local zone_helicopter_delete = E.COP.zone_helicopter_delete
-- Deletes everything a zone or response has out: finished units, a unit half spawned, the helicopter, the map marks.
local function units_delete(Z: any): ()
	local P = Z.spawn_state
	Z.spawn_state = nil
	if P then
		for _, req in { P.vehicle_req or 0, P.ped_req or 0, P.partner_req or 0 } do SLOW.unit_adopt(req) end
	end
	zone_helicopter_delete(Z.helicopter)
	Z.helicopter = nil
	for _, H in ipairs(Z.wrecks or {}) do zone_helicopter_delete(H) end
	Z.wrecks = nil
	local deleted = {}
	local function delete_entity(entity)
		if entity and not deleted[entity] then
			deleted[entity] = true
			pcall(vise.native.call, SLOW.N_DELETE_ENTITY[1], SLOW.N_DELETE_ENTITY[2], buffer.fromstring(entity))
		end
	end
	if P then delete_entity(P.driver); delete_entity(P.vehicle) end
	for _, O in ipairs(Z.officers or {}) do delete_entity(O.ped); delete_entity(O.vehicle) end
	for _, entity in ipairs(Z.cops or {}) do delete_entity(entity) end
	for _, entity in ipairs(Z.cruisers or {}) do delete_entity(entity) end
	for _, id in ipairs(Z.blips or {}) do
		local b = buffer.create(4)
		buffer.writei32(b, 0, id)
		pcall(vise.native.call, "MAP::REMOVE_BLIP", "buf->", b)
	end
	Z.blips = {}
end
function SLOW.response_clear(i: number)
	local R = SLOW.heist.responses[i]
	if not R then return end
	SLOW.heist.responses[i] = nil
	units_delete(R)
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
	if Z.spawn_state then
		local P = Z.spawn_state
		for _, req in { P.vehicle_req or 0, P.ped_req or 0, P.partner_req or 0 } do SLOW.unit_adopt(req) end
		-- Keep any entity that completed its async spawn in the retirement tracker.
		if P.vehicle then
			Z.cruisers = Z.cruisers or {}
			table.insert(Z.cruisers, P.vehicle)
		end
		if P.driver then
			Z.cops = Z.cops or {}
			table.insert(Z.cops, P.driver)
			if P.vehicle and not P.officer_recorded then
				-- he sits in his cruiser already: he drives home like the others
				Z.officers = Z.officers or {}
				table.insert(Z.officers, { ped = P.driver, vehicle = P.vehicle, vehicle_model = P.vehicle_model, phase = "driving", timer = 0.0, patrol_timer = 0.0 })
			end
		end
		Z.spawn_state = nil
	end
	for _, id in ipairs(Z.blips or {}) do
		local b = buffer.create(4)
		buffer.writei32(b, 0, id)
		pcall(vise.native.call, "MAP::REMOVE_BLIP", "buf->", b)
	end
	table.clear(Z.blips)
	local stars = tonumber(Core.nat(Core.N.GET_WANTED, SLOW.ped)) or 0
	if stars > 0 then log_(string.format("red zone expired: bank=%d; she has %d stars, the units stay in pursuit", i, stars)) return end
	log_(string.format("red zone expired: bank=%d; scene closed, cruisers/drivers withdrawing (despawn %.0fm), helicopter (despawn %.0fm)",
		i, tonumber(CFG.zone_cruiser_despawn_distance) or 175.0, tonumber(CFG.zone_despawn_distance) or 450.0))
end
function SLOW.zone_clear(only: number?)
	for vi, Z in pairs(SLOW.heist.zones) do
		if not only or vi == only then
			units_delete(Z)
			SLOW.heist.zones[vi] = nil
		end
	end
	if not only then
		for i in pairs(SLOW.heist.responses) do SLOW.response_clear(i) end
		debug_cop_esp_clear()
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
function SLOW.zone_esp_clear()
	if not SLOW.esp_blips then return end
	for idx, id in pairs(SLOW.esp_blips) do
		local b = buffer.create(4)
		buffer.writei32(b, 0, id)
		pcall(vise.native.call, "MAP::REMOVE_BLIP", "buf->", b)
		SLOW.esp_blips[idx] = nil
	end
end
function SLOW.zone_esp_sync()
	-- Diagnostic all-bank circles are permanently disabled in the shipped
	-- build. To change this, edit the Luau source; there is no VISE menu toggle.
	CFG.redzone_esp = false
	if not CFG.redzone_esp then
		-- Once cleared, avoid even the cleanup call on every gameplay tick.
		if SLOW.esp_blips and next(SLOW.esp_blips) ~= nil then SLOW.zone_esp_clear() end
		return
	end
	SLOW.esp_blips = SLOW.esp_blips or {}
	for i = 1, #VAULTS do
		if not SLOW.esp_blips[i] then
			local cx, cy, cz, r = SLOW.redzone_coords(i)
			local ok, id = pcall(vise.native.call, "MAP::BLIP_ADD_FOR_RADIUS", "u32,v3,f32,b->i32", LOOK.zone_style, cx, cy, cz, r, false)
			if ok and type(id) == "number" and id ~= 0 then
				SLOW.esp_blips[i] = id
			end
		end
	end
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
			log_(string.format("red-zone arrival blink: bank=%d hidden cadence=%.2fs (same blip)", Z.i, interval))
		else
			zone_blip_set_hidden(Z, false)
			Z.appear_blink_hidden = false
			Z.appear_blink_cycles = (Z.appear_blink_cycles or 0) + 1
			log_(string.format("red-zone arrival blink: bank=%d visible cycle=%d/%d cadence=%.2fs (same blip)", Z.i, Z.appear_blink_cycles, count, interval))
			if Z.appear_blink_cycles >= count then
				Z.appear_blink_active = false
				Z.appear_blink_done = true
				log_(string.format("red-zone arrival blink complete: bank=%d cycles=%d; blip handle retained", Z.i, count))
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
		log_(string.format("red-zone blink started: bank=%d remaining=%.2fs", Z.i, Z.left))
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
		log_(string.format("red-zone blink: bank=%d hidden remaining=%.2fs cadence=%.2fs (same blip)", Z.i, Z.left, interval))
	else
		zone_blip_set_hidden(Z, false)
		Z.blink_hidden = false
		log_(string.format("red-zone blink: bank=%d visible remaining=%.2fs cadence=%.2fs (same blip)", Z.i, Z.left, interval))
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
		log_("clean-up: bank " .. i .. " is robbed again, the units of the time before leave on their own")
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
		log_(string.format("bank response transferred into red-zone state; bank=%d cruiser_spawn_in_flight=%s helicopter_active=%s",
			i, tostring(Z.spawn_state ~= nil), tostring(Z.helicopter ~= nil)))
	end
	local function red(what: string, ok: boolean, id: any)
		if not ok or type(id) ~= "number" or id == 0 then
			log_("red zone: " .. what .. " was not made: " .. tostring(id))
			return
		end
		table.insert(Z.blips, id)
		log_(string.format("red zone: %s %d, radius %.0f m, lifetime %.1f s", what, id, r, Z.left))
		-- a name for the map's hover label (without one it shows an empty black box)
		if not SLOW.zone_key then
			local ok_key, key, why = pcall(function() return vise.gameui.text_key(TEXT.zone_name) end)
			if ok_key and type(key) == "number" then
				SLOW.zone_key = key
			else
				log_("red zone: no name text: " .. tostring(if ok_key then why else key))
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
	local ok, id = pcall(vise.native.call, "MAP::BLIP_ADD_FOR_RADIUS", "u32,v3,f32,b->i32", LOOK.zone_style, Z.x, Z.y, Z.z, Z.r, false)
	if ok and type(id) == "number" and id ~= 0 then
		table.insert(Z.blips, id)
		log_(string.format("red zone: big bank, circle %d, radius %.0f m", id, Z.r))
		if not SLOW.zone_key then
			local ok_key, key = pcall(function() return vise.gameui.text_key(TEXT.zone_name) end)
			if ok_key and type(key) == "number" then SLOW.zone_key = key end
		end
		if SLOW.zone_key then pcall(vise.native.call, "MAP::_BLIP_SET_TEXT_BY_HASH", "i32,u32->", id, SLOW.zone_key) end
	else
		log_("Big One red zone: native radius blip was not created: " .. tostring(id))
	end
end
-- Every tick of the active zone of the big bank. It stays as long as she is wanted near the bank (zone_big_hold), as the replacements for fallen officers do,
-- and then runs out with its last seconds of blinking. Once a second: is the circle still on the map? Taken away by the game = made again, three times.
function SLOW.zone_big_tick(Z: any, x: number, y: number, wanted: number, dt: number): ()
	local last = math.max(1.0, tonumber(CFG.zone_blink_start) or 4.0) + 0.5
	if CFG.zone_big_hold ~= false and Z.left < last and not Z.blink_started and wanted > 0 and (x - Z.x) ^ 2 + (y - Z.y) ^ 2 <= 300.0 * 300.0 then
		if not Z.held then
			Z.held = true
			log_("red zone: big bank, it stays while she is wanted near the bank")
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
		log_("red zone: big bank, circle " .. tostring(id) .. (there and " is on the map" or " is NOT on the map"))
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
	if CFG.red_zone_seconds <= 0 then return nil end
	local existing = SLOW.heist.zones[i]
	if existing and existing.retreating then
		for _, O in ipairs(existing.officers or {}) do
			if O.pursuing == true and not O.down then return existing end -- they are after her: on the scene already, and the fallen are replaced
		end
		-- the units of the alarm before are on their way home: they go on doing that under another number, new ones come
		if SLOW.heist.zones[i + 1000] then SLOW.zone_clear(i + 1000) end
		SLOW.heist.zones[i + 1000], SLOW.heist.zones[i] = existing, nil
		existing.no_more = true
		log_("Big One: a new alarm while the units of the last one leave, new ones are sent")
	elseif existing then
		return existing
	end
	local Z = {
		i = i, x = cx, y = cy, z = cz, r = radius,
		left = CFG.red_zone_seconds, armed = false, triggered = false,
		big_one = true, blips = {}, dispatch_destinations = {},
		officers = {}, cruisers = {}, cops = {}, spawn_state = nil,
		spawn_cooldown = 0.0, spawn_angle = 0.0, helicopter = nil,
		helicopter_cooldown = 0.0,
	}
	local within = math.sqrt((px - cx) ^ 2 + (py - cy) ^ 2) <= radius
	Z.triggered, Z.armed = within, not within
	big_circle(Z)
	Z.appear_blink_active = (tonumber(CFG.zone_appear_blink_count) or 2) > 0
	Z.appear_blink_done = not Z.appear_blink_active
	Z.appear_blink_elapsed, Z.appear_blink_hidden, Z.appear_blink_cycles = 0.0, false, 0
	Z.flip_t, Z.blink_hidden = 0, false
	Z.patrol_t = CFG.zone_patrol_refresh or 6.0
	SLOW.heist.zones[i] = Z
	log_(string.format("Big One dispatched through ZED red-zone lifecycle: id=%d centre=(%.1f, %.1f) radius=%.1f lifetime=%.1f",
		i, cx, cy, radius, Z.left))
	return Z
end

end
