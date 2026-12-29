-- BHM map placements: bank responses, boundaries, blips and active red zones.
return function(E)
 local CFG, LOOK, TEXT, log_, VAULTS, SLOW = E.CFG, E.LOOK, E.TEXT, E.log_, E.VAULTS, E.SLOW
 local debug_cop_esp_clear = E.COP.debug_cop_esp_clear
 local tracked_release = E.COP.tracked_release
 local zone_helicopter_delete = E.COP.zone_helicopter_delete
function SLOW.response_clear(i: number)
	local R = SLOW.heist.responses[i]
	if not R then return end
	if R.spawn_state then
		tracked_release(R.spawn_state.vehicle_req)
		tracked_release(R.spawn_state.ped_req)
	end
	SLOW.heist.responses[i] = nil
end
function SLOW.response_make(i: number)
	if not VAULTS[i] then return end
	SLOW.response_clear(i)
	local cx, cy, cz, r = SLOW.redzone_coords(i)
	SLOW.heist.responses[i] = { i = i, x = cx, y = cy, z = cz, r = r, left = CFG.red_zone_seconds,
		spawn_cooldown = 0.0, dispatch_destinations = {}, officers = {} }
end
function SLOW.zone_retire(i: number)
	local Z = SLOW.heist.zones[i]
	if not Z or Z.retreating then return end
	Z.retreating = true
	Z.retreat_elapsed = 0.0
	if Z.spawn_state then
		local P = Z.spawn_state
		tracked_release(P.vehicle_req)
		tracked_release(P.ped_req)
		-- Keep any entity that completed its async spawn in the retirement tracker.
		if P.vehicle then
			Z.cruisers = Z.cruisers or {}
			table.insert(Z.cruisers, P.vehicle)
		end
		if P.driver then
			Z.cops = Z.cops or {}
			table.insert(Z.cops, P.driver)
		end
		Z.spawn_state = nil
	end
	for _, id in ipairs(Z.blips or {}) do
		local b = buffer.create(4)
		buffer.writei32(b, 0, id)
		pcall(vise.native.call, "MAP::REMOVE_BLIP", "buf->", b)
	end
	table.clear(Z.blips)
	log_(string.format("[bhm] red zone expired: bank=%d; scene closed, responding units withdrawing (despawn distance %.0fm)",
		i, tonumber(CFG.zone_despawn_distance) or 450.0))
end
function SLOW.zone_clear(only: number?)
	for vi, Z in pairs(SLOW.heist.zones) do
		if not only or vi == only then
			if Z.spawn_state then
				tracked_release(Z.spawn_state.vehicle_req)
				tracked_release(Z.spawn_state.ped_req)
			end
			zone_helicopter_delete(Z.helicopter)
			Z.helicopter = nil
			local deleted = {}
			local function delete_entity(entity)
				if entity and not deleted[entity] then
					deleted[entity] = true
					pcall(vise.native.call, SLOW.N_DELETE_ENTITY[1], SLOW.N_DELETE_ENTITY[2], buffer.fromstring(entity))
				end
			end
			for _, O in ipairs(Z.officers or {}) do delete_entity(O.ped); delete_entity(O.vehicle) end
			for _, entity in ipairs(Z.cops or {}) do delete_entity(entity) end
			for _, entity in ipairs(Z.cruisers or {}) do delete_entity(entity) end
			for _, id in ipairs(Z.blips or {}) do
				local b = buffer.create(4)
				buffer.writei32(b, 0, id)
				pcall(vise.native.call, "MAP::REMOVE_BLIP", "buf->", b)
			end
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
-- The active circle is a native BLIP_ADD_FOR_RADIUS handle. The current VISE
-- wrapper/build has no verified visibility-toggle for this radius blip, so a
-- blink intentionally removes the current handle and recreates the same circle
-- through Z.show(). A new numeric blip ID on each visible phase is expected;
-- this is cadence-bounded (arrival + final-four-second warning), NOT per-tick
-- recreation. Do not replace this with an unverified native or alter cadence
-- without preserving the native wanted-radius style and the 30-second lifetime.

function SLOW.zone_appear_blink(Z, dt: number)
	if not Z or Z.appear_blink_done or not Z.appear_blink_active then return end
	Z.appear_blink_elapsed = (Z.appear_blink_elapsed or 0.0) + math.max(0.0, tonumber(dt) or 0.0)
	local interval = math.max(0.08, tonumber(CFG.zone_appear_blink_speed) or 0.20)
	local count = math.max(0, math.floor(tonumber(CFG.zone_appear_blink_count) or 2))
	if count == 0 then Z.appear_blink_active = false; Z.appear_blink_done = true; return end
	while Z.appear_blink_active and Z.appear_blink_elapsed >= interval do
		Z.appear_blink_elapsed -= interval
		if not Z.appear_blink_hidden then
			for _, id in ipairs(Z.blips) do
				local b = buffer.create(4)
				buffer.writei32(b, 0, id)
				local ok, err = pcall(vise.native.call, "MAP::REMOVE_BLIP", "buf->", b)
				if not ok then log_("[bhm] red-zone arrival blink remove failed: " .. tostring(err)) end
			end
			table.clear(Z.blips)
			Z.appear_blink_hidden = true
			log_(string.format("[bhm] red-zone arrival blink: bank=%d hidden cadence=%.2fs", Z.i, interval))
		else
			Z.appear_blink_hidden = false
			if type(Z.show) == "function" then Z.show() end
			Z.appear_blink_cycles = (Z.appear_blink_cycles or 0) + 1
			log_(string.format("[bhm] red-zone arrival blink: bank=%d visible cycle=%d/%d cadence=%.2fs", Z.i, Z.appear_blink_cycles, count, interval))
			if Z.appear_blink_cycles >= count then
				Z.appear_blink_active = false
				Z.appear_blink_done = true
				log_(string.format("[bhm] red-zone arrival blink complete: bank=%d cycles=%d", Z.i, count))
			end
		end
	end
end
-- Blink the active red-zone circle during its final four seconds.
-- Use the zone's own countdown (not wall-clock time), and log each visual
-- transition so the runtime log proves whether the warning phase is reached.
function SLOW.zone_blink(Z, dt: number)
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
		log_(string.format("[bhm] red-zone blink started: bank=%d remaining=%.2fs", Z.i, Z.left))
	end
	Z.blink_elapsed = (Z.blink_elapsed or 0.0) + math.max(0.0, tonumber(dt) or 0.0)
	local urgent = Z.left <= 2.0
	local interval = urgent
		and math.max(0.08, tonumber(CFG.zone_blink_urgent_speed) or 0.12)
		or math.max(0.08, tonumber(CFG.zone_blink_speed) or 0.35)
	if Z.blink_elapsed < interval then return end
	Z.blink_elapsed -= interval
	if not Z.blink_hidden then
		-- Hide the current native radius blip.
		for _, id in ipairs(Z.blips) do
			local b = buffer.create(4)
			buffer.writei32(b, 0, id)
			local ok, err = pcall(vise.native.call, "MAP::REMOVE_BLIP", "buf->", b)
			if not ok then log_("[bhm] red-zone blink remove failed: " .. tostring(err)) end
		end
		table.clear(Z.blips)
		Z.blink_hidden = true
		log_(string.format("[bhm] red-zone blink: bank=%d hidden remaining=%.2fs cadence=%.2fs", Z.i, Z.left, interval))
	else
		-- Restore the native radius circle using the exact same bank boundary.
		Z.blink_hidden = false
		if type(Z.show) == "function" then
			Z.show()
			log_(string.format("[bhm] red-zone blink: bank=%d visible remaining=%.2fs cadence=%.2fs", Z.i, Z.left, interval))
		else
			log_(string.format("[bhm] red-zone blink restore failed: bank=%d (missing show callback)", Z.i))
		end
	end
end
-- DO NOT DISABLE THIS: creates the active red-zone state and its required minimap blip/circle.
function SLOW.zone_make(i: number)
	local v = VAULTS[i]
	if not v or CFG.red_zone_seconds <= 0 then return end
	-- Do not recreate an already-active zone: doing so resets its lifetime and
	-- can keep the same red zone alive indefinitely when multiple events fire.
	local existing = SLOW.heist.zones[i]
	if existing then
		return existing
	end
	SLOW.zone_clear(if SLOW.fixed("multi_zone") then i else nil)
	local cx, cy, cz, r = SLOW.redzone_coords(i)
	local Z = { i = i, x = cx, y = cy, z = cz, r = r, left = CFG.red_zone_seconds, armed = false, triggered = false, blips = {} :: { number }, dispatch_destinations = {}, officers = {} }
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
	-- Two initial hide/show cycles; cadence and count are configured in ZED_Bank_alarms.luau.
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

end
