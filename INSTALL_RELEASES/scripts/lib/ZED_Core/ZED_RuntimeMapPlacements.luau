--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]]
local Core = require("ZED_Core/ZED_Core")

local Hud = require("ZED_Core/ZED_Hud")
local DeathSquad = require("ZED_Core/ZED_DeathSquad")

return function()
 local CFG = Core.CFG
 local LOOK, TEXT, VAULTS, SLOW = Hud.LOOK, Hud.TEXT, Core.VAULTS, Core.SLOW
function SLOW.response_clear(i: number)
	local R = SLOW.heist.responses[i]
	if not R then return end
	SLOW.heist.responses[i] = nil
	DeathSquad.delete(R)
end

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
	if stars > 0 then  return end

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

local REDZONE_HIDDEN_MODIFIER = 0xB946AEF0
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

		else
			zone_blip_set_hidden(Z, false)
			Z.appear_blink_hidden = false
			Z.appear_blink_cycles = (Z.appear_blink_cycles or 0) + 1

			if Z.appear_blink_cycles >= count then
				Z.appear_blink_active = false
				Z.appear_blink_done = true

			end
		end
	end
end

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

	else
		zone_blip_set_hidden(Z, false)
		Z.blink_hidden = false

	end
end

function SLOW.zone_make(i: number)
	local v = VAULTS[i]
	if not v or CFG.red_zone_seconds <= 0 then return end

	local existing = SLOW.heist.zones[i]
	if existing and existing.retreating then

		if SLOW.heist.zones[i + 1000] then SLOW.zone_clear(i + 1000) end
		SLOW.heist.zones[i + 1000], SLOW.heist.zones[i] = existing, nil

	elseif existing then
		return existing
	end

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

	local function red(what: string, ok: boolean, id: any)
		if not ok or type(id) ~= "number" or id == 0 then

			return
		end
		table.insert(Z.blips, id)

		if not SLOW.zone_key then
			local ok_key, key, why = pcall(function() return vise.gameui.text_key(TEXT.zone_name) end)
			if ok_key and type(key) == "number" then
				SLOW.zone_key = key
			else

			end
		end
		if SLOW.zone_key then
			pcall(vise.native.call, "MAP::_BLIP_SET_TEXT_BY_HASH", "i32,u32->", id, SLOW.zone_key)
		end
	end

	Z.show = function()
		red("circle", pcall(vise.native.call, "MAP::BLIP_ADD_FOR_RADIUS", "u32,v3,f32,b->i32", LOOK.zone_style, cx, cy, cz, r, false))
	end
	Z.show()

	Z.appear_blink_active = (tonumber(CFG.zone_appear_blink_count) or 2) > 0
	Z.appear_blink_done = not Z.appear_blink_active
	Z.appear_blink_elapsed, Z.appear_blink_hidden, Z.appear_blink_cycles = 0.0, false, 0

	Z.flip_t, Z.blink_hidden = 0, false
	Z.patrol_t = CFG.zone_patrol_refresh or 6.0
	Z.spawn_cooldown = 0.0
	SLOW.heist.zones[i] = Z
	if SLOW.save_heat then SLOW.save_heat() end
end

local function big_circle(Z: any): ()
	local ok, id = pcall(vise.native.call, "MAP::BLIP_ADD_FOR_RADIUS", "u32,v3,f32,b->i32", LOOK.zone_style, Z.x, Z.y, Z.z, Z.red, false)
	if ok and type(id) == "number" and id ~= 0 then
		table.insert(Z.blips, id)

		if not SLOW.zone_key then
			local ok_key, key = pcall(function() return vise.gameui.text_key(TEXT.zone_name) end)
			if ok_key and type(key) == "number" then SLOW.zone_key = key end
		end
		if SLOW.zone_key then pcall(vise.native.call, "MAP::_BLIP_SET_TEXT_BY_HASH", "i32,u32->", id, SLOW.zone_key) end
	else

	end
end

function SLOW.big_stars(Z: any, x: number, y: number, wanted: number, dt: number): ()
	if CFG.big_stars_stay == false or Z.quiet or Z.no_more then return end
	local K = Z.kept or { most = 0, gone = 0.0, n = 0, t = 0.0 }
	Z.kept = K
	local jumped = K.x and (x - K.x) ^ 2 + (y - K.y) ^ 2 > 3600.0
	K.x, K.y = x, y
	K.t += dt
	if K.t > 60.0 then K.t, K.n = 0.0, 0 end
	local ok, dead = pcall(vise.native.call, "ENTITY::IS_ENTITY_DEAD", "h->b", SLOW.ped)
	if jumped or SLOW.fell or ok and dead == true then K.most, K.gone = 0, 0.0 return end
	if (x - Z.x) ^ 2 + (y - Z.y) ^ 2 > (if Z.retreating then 300.0 else math.max(300.0, Z.red or 0.0)) ^ 2 then K.most, K.gone = wanted, 0.0 return end
	K.most = math.max(K.most, wanted)
	local top = tonumber(Core.nat(Core.N.GET_MAX_WANTED)) or 0
	if top > 0 then K.most = math.min(K.most, top) end
	if wanted >= K.most then K.gone = 0.0 return end
	K.gone += dt
	if K.gone < 1.0 or K.n >= 5 then return end
	K.gone, K.n = 0.0, K.n + 1
	Core.nat(Core.N.SET_WANTED, SLOW.ped, K.most)

end

local TOP = { on = false, done = false, t = nil :: number?, gone = 0.0, look = 0.0, was = nil :: number? }
local function top_off(why: string): ()
	if not TOP.on then return end
	TOP.on = false
	local now = tonumber(Core.nat(Core.N.GET_MAX_WANTED)) or 0
	if now > 0 then Core.nat(Core.N.SET_MAX_WANTED, math.max(TOP.was or 6, 6)) end

end
SLOW.big_star_free = top_off
Core.each_frame(function(dt: number)
	if SLOW.paused or not SLOW.ped then return end

	if TOP.on then
		local cap = math.clamp(math.floor(tonumber(CFG.big_star_cap) or 5), 1, 5)
		local high, now = tonumber(Core.nat(Core.N.GET_MAX_WANTED)) or 0, tonumber(Core.nat(Core.N.GET_WANTED, SLOW.ped)) or 0
		if high > cap or now > cap then
			Core.nat(Core.N.SET_MAX_WANTED, cap)
			if now > cap then Core.nat(Core.N.SET_WANTED, SLOW.ped, cap) end
			TOP.n = (TOP.n or 0) + 1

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

	end
	local max = tonumber(Core.nat(Core.N.GET_MAX_WANTED)) or 0
	if max > most then
		TOP.was = max
		Core.nat(Core.N.SET_MAX_WANTED, most)
	end
	if w > most then Core.nat(Core.N.SET_WANTED, SLOW.ped, most) end
	if w >= most and not TOP.t then
		TOP.t = math.clamp(tonumber(CFG.big_star_cap_minutes) or 15.0, 0.0, 240.0) * 60.0

	end
	if TOP.t then
		TOP.t -= step
		if TOP.t <= 0.0 then
			TOP.done = true
			top_off("its time is over, the game decides now")
		end
	end
end)

function SLOW.zone_big_tick(Z: any, x: number, y: number, wanted: number, dt: number): ()
	local last = math.max(1.0, tonumber(CFG.zone_blink_start) or 4.0) + 0.5
	if CFG.zone_big_hold ~= false and Z.left < last and not Z.blink_started and (wanted > 0 or Z.kept and Z.kept.most > 0) and (x - Z.x) ^ 2 + (y - Z.y) ^ 2 <= math.max(300.0, Z.red) ^ 2 then
		if not Z.held then
			Z.held = true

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

function SLOW.zone_make_at(i: number, cx: number, cy: number, cz: number, radius: number, px: number, py: number)
	local lasts = tonumber(CFG.big_red_zone_seconds) or CFG.red_zone_seconds
	if lasts <= 0 then return nil end
	local existing = SLOW.heist.zones[i]
	if existing and existing.retreating then
		if DeathSquad.after_her(existing) or existing.hunt == true then
			existing.hunt, existing.hunt_clear = true, 0.0
			return existing
		end

		if SLOW.heist.zones[i + 1000] then SLOW.zone_clear(i + 1000) end
		SLOW.heist.zones[i + 1000], SLOW.heist.zones[i] = existing, nil
		existing.no_more = true

	elseif existing then
		return existing
	end
	local Z = {
		i = i, x = cx, y = cy, z = cz, r = radius,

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

	return Z
end

end
