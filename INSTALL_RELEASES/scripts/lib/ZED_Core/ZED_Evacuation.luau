-- ============================================================================
-- ZED_Bank EVACUATION - what the people in a bank do at the alarm: customers flee, tellers come to her and look, security guards fight.
--
--   require("ZED_Core/ZED_Evacuation")            once; it adds to the shared table Core.SLOW:
--   SLOW.evac_start(bank)                     the alarm of this bank went off
--   SLOW.evac_tick(dt)                        every tick
--   SLOW.guard_hostile_tick(ped, x, y, z, wanted, dt)   guards attack a wanted player nearby
--   SLOW.evac[bank]                           who is on the way out (nil = nothing going on)
-- It uses SLOW.center and SLOW.in_bank (ZED_Bank.luau) and SLOW.heist.zones. Switches: civilian_* in ZED_Settings.luau.
-- The people of the Big One have their own code in ZED_BigPeople.luau.
-- GTA VI + VISE only (no GTA V / FiveM); see AI_MODDING_CONTEXT.md. Bank Heist Mod by SIEMIPIER (https://github.com/SIEMIPIER/Bank-Heist-Mod) is the origin
-- of parts of this code, changed for ZED_BankHeist.
-- ============================================================================
local Core = require("ZED_Core/ZED_Core")
local DeathSquad = require("ZED_Core/ZED_DeathSquad")
local NpcDirector = require("npc_director") -- VISE standard library; verified in v1.2.1
local CFG, N, log_, nat, dist, player = Core.CFG, Core.N, Core.log, Core.nat, Core.dist, Core.player
local SLOW, VAULTS = Core.SLOW, Core.VAULTS

-- ============================================================================
-- Civilian bank-alarm evacuation (VISE v1.2.0 NPC behavior handling)
-- ============================================================================
-- Alarm activation is the ONLY entry point. Merely entering/loading a bank does
-- not start evacuation. Both bank security guard models are explicitly exempt.
-- Model keys compare by a normalised form: any case, any "0x" padding, string or number.
SLOW.evac_norm = function(hash: any): string
	local text = string.upper(tostring(hash))
	text = string.gsub(text, "^0X0*", "0X")
	return text
end
local SECURITY_GUARD_MODEL_HASHES: { [string]: boolean } = {}
for _, model_name in {
	"s_f_x_aa_securityguardbank_00",
	"s_m_x_aa_securityguardbank_00",
} do
	local ok_hash, hash = pcall(vise.mm3_64, model_name)
	if ok_hash and type(hash) == "string" then
		SECURITY_GUARD_MODEL_HASHES[SLOW.evac_norm(hash)] = true
	end
end

-- Bank tellers (VISE ped catalog, "Service & Workers") are scripted counter staff:
-- they do not flee at the alarm, they come to her and look (evac_teller).
local BANK_TELLER_HASHES: { [string]: boolean } = {}
for _, model_name in {
	"s_f_x_aa_banktellerhigh_00", "s_f_x_aa_banktellerlow_00", "s_f_x_aa_banktellermid_00",
	"s_f_x_aa_fleecabankteller_00", "s_m_x_aa_banktellerhigh_00", "s_m_x_aa_banktellerlow_00",
	"s_m_x_aa_banktellermid_00", "s_m_x_aa_fleecabankteller_00",
} do
	local ok_hash, hash = pcall(vise.mm3_64, model_name)
	if ok_hash and type(hash) == "string" then BANK_TELLER_HASHES[SLOW.evac_norm(hash)] = true end
end

SLOW.evac = SLOW.evac or {}

local function evac_valid_ped(ped: string): boolean
	if type(ped) ~= "string" or not vise.native.handle_valid(ped) then return false end
	local ok, exists = pcall(vise.native.call, "ENTITY::DOES_ENTITY_EXIST", "h->b", ped)
	if not ok or exists ~= true then return false end
	local ok_dead, dead = pcall(vise.native.call, "ENTITY::IS_ENTITY_DEAD", "h->b", ped)
	return ok_dead and dead ~= true
end

-- LEFT ALONE: whoever was hurt by her, knocked out, shot down or fell. No order at all: a knocked out person (health 10) stands up again as soon as
-- his tasks are cleared or he gets a new one (tested by Kerosene, research/sandbox/NOTES.md; seen here in build .85).
-- SLOW.evac_fallen[ped] = why; it stays that way for the whole evacuation (the game's own flags go on and off while he lies there).
-- ONLY calls that are proven in the game: TASK::IS_PED_IN_WRITHE and PED::GET_PED_BONE_COORDS crashed inside the game on people of the bank, and it
-- froze right after (vise.log 2026-12-30, build .84). Never ask them about other people.
SLOW.evac_fallen = {} :: { [string]: string }
local function evac_on_floor(ped: string): boolean
	if SLOW.evac_fallen[ped] then return true end
	local why = nil
	local okh, health = pcall(vise.native.call, "ENTITY::GET_ENTITY_HEALTH", "h->i32", ped)
	if okh and type(health) == "number" and health > 0 and health <= 10 then
		why = "knocked out"
	elseif nat(SLOW.N_INCAPACITATED, ped) == true then
		why = "shot down"
	else
		local ok, falls = pcall(vise.native.call, "0xA7E3A4AAB81B1688", "h->b", ped) -- PED::IS_PED_RAGDOLL
		if ok and falls == true then
			why = "fell"
		elseif type(SLOW.ped) == "string" then
			-- ENTITY::HAS_ENTITY_BEEN_DAMAGED_BY_ENTITY
			local okd, hit = pcall(vise.native.call, "0xEEBC537984918413", "h,h,b,b->b", ped, SLOW.ped, true, false)
			if okd and hit == true then why = "hurt by her" end
		end
	end
	if why then SLOW.evac_fallen[ped] = why end
	return why ~= nil
end
-- sits or stands in one of the game's scenarios (chair, queue, counter)
local function evac_in_scenario(ped: string): boolean
	local ok, on = pcall(vise.native.call, "0x7F07AEBCA854B5CF", "h,b->b", ped, false) -- PED::IS_PED_USING_ANY_SCENARIO
	return ok and on == true
end
local function evac_still(ped: string): boolean
	local ok, speed = pcall(vise.native.call, SLOW.N_GET_ENTITY_SPEED[1], SLOW.N_GET_ENTITY_SPEED[2], ped)
	return ok and type(speed) == "number" and speed < 0.3
end
-- for the log: how many were left alone and why
local function evac_alone(): string
	local n, by = 0, {}
	for _, why in pairs(SLOW.evac_fallen) do n += 1; by[why] = (by[why] or 0) + 1 end
	local list = {}
	for why, k in pairs(by) do list[#list + 1] = k .. " " .. why end
	return n .. (if n > 0 then " (" .. table.concat(list, ", ") .. ")" else "")
end

local function evac_is_exempt(ped: string): boolean
	local model = nat(N.GET_ENTITY_MODEL, ped)
	return model ~= nil and SECURITY_GUARD_MODEL_HASHES[SLOW.evac_norm(model)] == true
end

local function evac_inside_active_zone(bank_index: number, px: number, py: number): boolean
	local Z = SLOW.heist and SLOW.heist.zones and SLOW.heist.zones[bank_index]
	if not Z or CFG.civilian_redzone_reentry_block ~= true then return false end
	local dx, dy = px - Z.x, py - Z.y
	return dx * dx + dy * dy <= Z.r * Z.r
end

local function evac_is_teller(ped: string): boolean
	local model = nat(N.GET_ENTITY_MODEL, ped)
	return model ~= nil and BANK_TELLER_HASHES[SLOW.evac_norm(model)] == true
end

-- Nav-mesh walk out of the bank (TASK::TASK_GO_TO_COORD_ANY_MEANS, h,v3,f32,h,b,u32,f32->, verified
-- in VISE's native table): unlike TASK_GO_STRAIGHT_TO_COORD it paths AROUND chairs, counters and
-- furniture, which is what left seated customers frozen in front of their chair and counter staff
-- at the till. Targets a point `distance` m past the bank door, away from the bank centre.
function SLOW.evac_walk_out(ped: string, v: any, distance: number): boolean
	if not (v and v.door) then return false end
	local cx, cy = SLOW.center(v, "bank")
	local dx, dy = v.door.x - cx, v.door.y - cy
	local len = math.max(1.0, math.sqrt(dx * dx + dy * dy))
	local tx, ty, tz = v.door.x + dx / len * distance, v.door.y + dy / len * distance, v.door.z
	local ok = pcall(vise.native.call, "TASK::TASK_GO_TO_COORD_ANY_MEANS", "h,v3,f32,h,b,u32,f32->",
		ped, tx, ty, tz, 2.0, string.rep("\0", 16), false, 786603, 0.0)
	if not ok then
		ok = pcall(vise.native.call, "TASK::TASK_GO_STRAIGHT_TO_COORD", "h,f32,f32,f32,f32,i32,f32->",
			ped, tx, ty, tz, 2.0, -1, 0.0)
	end
	if ok then pcall(vise.native.call, "PED::SET_PED_KEEP_TASK", "h,b->", ped, true) end
	return ok
end

-- ORDERS. Only the game's own tasks, nobody's animation is cut off (no CLEAR_PED_TASKS_IMMEDIATELY anywhere): the game plays the way out of a chair or
-- from the counter, and blends into running or walking by itself.
local function evac_fleeing(ped: string): boolean
	local ok, on = pcall(vise.native.call, "PED::IS_PED_FLEEING", "h->b", ped)
	return ok and on == true
end
-- the soft one, the game blends out of what he does. NOT N.CLEAR_TASKS: that is CLEAR_PED_TASKS_IMMEDIATELY, which snaps.
local function evac_soft_clear(ped: string): ()
	pcall(vise.native.call, "TASK::CLEAR_PED_TASKS", "h,b,b->", ped, false, false)
end
-- customers: away from her (TASK::TASK_FLEE_PED)
local function evac_flee(ped: string): ()
	pcall(vise.native.call, "PED::SET_BLOCKING_OF_NON_TEMPORARY_EVENTS", "h,b->", ped, false)
	pcall(NpcDirector.set_flee_from_player, ped, SLOW.ped, 0)
end
-- first step for both: whoever sits or stands in a scenario ends it first, with the game's own exit; state.leaving = how long he has been at it
local function evac_begin(ped: string, state: any): ()
	pcall(vise.native.call, "PED::SET_BLOCKING_OF_NON_TEMPORARY_EVENTS", "h,b->", ped, false)
	if evac_in_scenario(ped) then
		evac_soft_clear(ped)
		state.leaving = 0.0
	elseif not state.teller then
		evac_flee(ped)
	end
end
-- BANK TELLERS (by their model) do not flee: they walk up to her and look what is going on. They stop a few steps away, each a bit further than the
-- one before. When a shot scares them the game lets them run, and they are left to it. When she is out of the bank they stay where they are.
local function evac_teller(ped: string, state: any, bank_index: number, v: any, px: number, py: number, pz: number, elapsed: number): ()
	if evac_fleeing(ped) then state.scared = true end
	if state.scared then return end
	local x, y, z = nat(N.GET_ENTITY_COORDS, SLOW.ped, true)
	if type(x) ~= "number" or not SLOW.in_bank(v, x, y, z) then return end
	local d = dist(px, py, pz, x, y, z)
	local stop = 2.5 + 0.7 * (((state.number or 1) - 1) % 4)
	if d <= stop then
		if not state.there then
			state.there, state.tx = true, nil
			pcall(vise.native.call, "TASK::TASK_TURN_PED_TO_FACE_COORD", "h,v3,i32->", ped, x, y, z, -1) -- ends the walk as well
		end
		return
	end
	if state.there and d <= stop + 2.0 then return end -- she moved a little: he stays
	state.there = nil
	if not state.begun then
		state.begun = true
		evac_begin(ped, state) -- leaves the counter first
		if state.leaving then return end
	end
	state.still = if evac_still(ped) then (state.still or 0.0) + elapsed else 0.0
	-- a new order only when she has gone somewhere else, or (three times) when he does not get going
	local moved = not state.tx or (x - state.tx) ^ 2 + (y - state.ty) ^ 2 > 9.0
	local stuck = state.still >= 3.0 and (state.tries or 0) < 3
	if not moved and not stuck then return end
	if stuck then state.tries, state.still = (state.tries or 0) + 1, 0.0 end
	state.tx, state.ty = x, y
	pcall(vise.native.call, "TASK::TASK_GO_TO_COORD_ANY_MEANS", "h,v3,f32,h,b,u32,f32->", ped, x, y, z, 1.0, string.rep("\0", 16), false, 0, -1.0)
end
-- customers, twice a second: true = he is out of here, no more orders
local function evac_customer(ped: string, state: any, v: any, inside: boolean, elapsed: number): boolean
	local flees = evac_fleeing(ped)
	if not inside then
		if not flees then
			pcall(vise.native.call, "PED::SET_PED_KEEP_TASK", "h,b->", ped, false)
			pcall(NpcDirector.set_ambient_wander, ped)
		end
		return true
	end
	state.age = (state.age or 0.0) + elapsed
	if flees then
		-- runs, but finds no way out of the building: show him the door, once
		if state.age >= 12.0 and not state.door then
			state.door = true
			SLOW.evac_walk_out(ped, v, 22.0)
		end
		return false
	end
	state.still = if evac_still(ped) then (state.still or 0.0) + elapsed else 0.0
	if state.still >= 2.5 and (state.tries or 0) < 3 then
		state.still, state.tries = 0.0, (state.tries or 0) + 1
		if evac_in_scenario(ped) then evac_begin(ped, state) elseif state.tries == 2 then SLOW.evac_walk_out(ped, v, 22.0) else evac_flee(ped) end
	end
	return false
end

-- Bank security guards are exempt from fleeing but must react to the native alarm:
-- inside the bank with the player they engage; otherwise they rush to the vault
-- door to investigate. Re-evaluated at most every few seconds per guard.
local function evac_alert_guard(bank_index: number, v: any, guard: string): ()
	local E = SLOW.evac[bank_index]
	if not E then return end
	E.guards = E.guards or {}
	local G = E.guards[guard]
	if G and G.t < 4.0 then return end
	if evac_on_floor(guard) then return end
	local gx, gy, gz = nat(N.GET_ENTITY_COORDS, guard, true)
	if type(gx) ~= "number" then return end
	pcall(vise.native.call, "PED::SET_BLOCKING_OF_NON_TEMPORARY_EVENTS", "h,b->", guard, false)
	local me = SLOW.ped
	local mx, my, mz = nat(N.GET_ENTITY_COORDS, me, true)
	local player_in_bank = type(mx) == "number" and (SLOW.in_bank(v, mx, my, mz) or evac_inside_active_zone(bank_index, mx, my))
	if player_in_bank and type(me) == "string" then
		local okc, fights = pcall(vise.native.call, "PED::IS_PED_IN_COMBAT", "h,h->b", guard, me)
		if okc and fights == true then E.guards[guard] = { t = 0.0 } return end -- he is at it already: the same order again would restart his animation
	end
	if player_in_bank and type(me) == "string" and NpcDirector.set_combat_target(guard, me) then
		if not G then log_("bank security: guard alerted by native alarm, engaging player; bank=" .. tostring(bank_index)) end
	elseif v.door then
		if not G and evac_in_scenario(guard) then evac_soft_clear(guard) end
		pcall(vise.native.call, "TASK::TASK_GO_STRAIGHT_TO_COORD", "h,f32,f32,f32,f32,i32,f32->",
			guard, v.door.x, v.door.y, v.door.z, 2.0, -1, 0.0)
		if not G then log_("bank security: guard alerted by native alarm, investigating vault; bank=" .. tostring(bank_index)) end
	end
	E.guards[guard] = { t = 0.0 }
end

local function evac_add_candidate(bank_index: number, v: any, ped: string): ()
	local E = SLOW.evac[bank_index]
	if not E or E.peds[ped] or not evac_valid_ped(ped) then return end
	local px, py, pz = nat(N.GET_ENTITY_COORDS, ped, true)
	if type(px) ~= "number" then return end
	-- The player and the responding police are never evacuated.
	if ped == player() then return end
	local model = nat(N.GET_ENTITY_MODEL, ped)
	if DeathSquad.is_ours(model) then return end
	-- The checks below ignore the height: nobody in the air over the bank (helicopters) or high up in a building.
	local _, _, bank_z = SLOW.center(v, "bank")
	if type(pz) == "number" and pz > bank_z + 12.0 then return end
	local ZP = SLOW.heist and SLOW.heist.zones and SLOW.heist.zones[bank_index]
	if ZP and ZP.cops then
		for _, cop in ipairs(ZP.cops) do if cop == ped then return end end
	end
	local teller = evac_is_teller(ped)
	local inside = SLOW.in_bank(v, px, py, pz) or evac_inside_active_zone(bank_index, px, py)
	if not inside and teller then
		-- Counter staff can stand just outside the walkable bank polygon (behind the counter):
		-- a teller anywhere near the bank is still bank staff and must leave.
		local cx, cy = SLOW.center(v, "bank")
		inside = (px - cx) ^ 2 + (py - cy) ^ 2 <= 30.0 * 30.0
	end
	-- Diagnostic (rate-limited by log_): what the discovery probes actually find.
	if CFG.logging ~= false then log_(string.format("civilian evacuation probe: bank=%d model=%s teller=%s guard=%s inside=%s",
		bank_index, SLOW.evac_norm(nat(N.GET_ENTITY_MODEL, ped)), tostring(teller), tostring(evac_is_exempt(ped)), tostring(inside))) end
	if not inside then return end
	if evac_on_floor(ped) then return end -- looked at again at the next scan: when he got up by himself he leaves like the others
	if evac_is_exempt(ped) then evac_alert_guard(bank_index, v, ped) return end
	if E.count >= (CFG.civilian_evacuation_max_peds or 64) then return end
	local state = { check = 0.0, teller = teller }
	if teller then
		E.tellers = (E.tellers or 0) + 1
		state.number = E.tellers
		log_("civilian evacuation: bank teller goes to look what she is doing; bank=" .. tostring(bank_index))
	end
	if not teller then evac_begin(ped, state) end
	E.peds[ped] = state
	E.count += 1
end

local function evac_scan_seed(bank_index: number, v: any, x: number, y: number, z: number, radius: number?): ()
	local closest = buffer.create(16)
	local ok_closest, found = pcall(
		vise.native.call,
		"PED::GET_CLOSEST_PED",
		"v3,f32,b,b,buf,b,b,b,b->b",
		x, y, z, radius or CFG.civilian_evacuation_scan_radius or 55.0,
		true, true, closest, false, false, false, false
	)
	if not ok_closest or found ~= true then
		-- Fall back to the flag set used before (p4/p5 false) in case it reaches different peds.
		ok_closest, found = pcall(
			vise.native.call,
			"PED::GET_CLOSEST_PED",
			"v3,f32,b,b,buf,b,b,b,b->b",
			x, y, z, radius or CFG.civilian_evacuation_scan_radius or 55.0,
			false, false, closest, false, false, false, false
		)
	end
	if not ok_closest or found ~= true then return end
	local seed = buffer.tostring(closest)
	if not vise.native.handle_valid(seed) then return end

	-- GTA VI entity handles are 16-byte scrGuids. GET_PED_NEARBY_PEDS writes
	-- a capacity-prefixed array into this aligned VISE buffer.
	local max_peds = math.min(64, math.max(1, CFG.civilian_evacuation_max_peds or 64))
	-- The first i32 is the array capacity; returned 16-byte VISE handles
	-- begin immediately after that 4-byte header (not at a padded 16-byte offset).
	local nearby = buffer.create(4 + max_peds * 16)
	buffer.writei32(nearby, 0, max_peds)
	local ok_nearby, count = pcall(
		vise.native.call,
		"PED::GET_PED_NEARBY_PEDS",
		"h,buf,i32->i32",
		seed, nearby, -1
	)
	if not ok_nearby or type(count) ~= "number" then return end
	count = math.min(max_peds, math.max(0, math.floor(count)))
	-- Bound expensive per-candidate validation/task work. Later scan passes
	-- revisit the same seed and discover additional peds without one-frame bursts.
	-- Already-tracked peds are skipped for free (they must not consume the
	-- budget, or later peds - counter staff - are never reached).
	local E = SLOW.evac[bank_index]
	local fresh = 0
	for index = 0, count - 1 do
		local ped = buffer.readstring(nearby, 4 + index * 16, 16)
		if vise.native.handle_valid(ped) and not (E and E.peds[ped]) then
			evac_add_candidate(bank_index, v, ped)
			fresh += 1
			if fresh >= 8 then break end
		end
	end
	evac_add_candidate(bank_index, v, seed)
end

local function evac_scan_active_zone(bank_index: number, tile_index: number): ()
	local Z = SLOW.heist and SLOW.heist.zones and SLOW.heist.zones[bank_index]
	local v = VAULTS[bank_index]
	if not Z or not v then return end
	-- Spread the nine overlapping searches across scan intervals. This covers
	-- the complete red-zone footprint without issuing nine native scans at once.
	local radius = math.max(0.0, Z.r or 0.0) * 0.68
	local offsets = {
		{ 0.0, 0.0 }, { radius, 0.0 }, { -radius, 0.0 },
		{ 0.0, radius }, { 0.0, -radius },
		{ radius * 0.7071, radius * 0.7071 },
		{ -radius * 0.7071, radius * 0.7071 },
		{ radius * 0.7071, -radius * 0.7071 },
		{ -radius * 0.7071, -radius * 0.7071 },
	}
	local offset = offsets[((tile_index - 1) % #offsets) + 1]
	evac_scan_seed(bank_index, v, Z.x + offset[1], Z.y + offset[2], Z.z)
end

local function evac_scan_bank(bank_index: number): ()
	local v = VAULTS[bank_index]
	local E = SLOW.evac[bank_index]
	if not v or not E then return end
	-- Build bank-relative seeds once, then scan one seed per interval. The old
	-- implementation queried every boundary vertex in one tick and repeated
	-- that entire sweep every 0.75s, producing large Luau/native-call bursts.
	if not E.scan_points then
		local cx, cy, cz = SLOW.center(v, "bank")
		local points = { { x = cx, y = cy, z = cz } }
		if v.area then
			for _, point in ipairs(v.area) do
				table.insert(points, { x = point.x, y = point.y, z = point.z })
			end
		end
		table.insert(points, { x = v.door.x, y = v.door.y, z = v.door.z })
		-- GET_CLOSEST_PED (and the nearby-ped array, which scripts cannot read) only
		-- ever yields ONE ped per call, so a single wide seed finds just the nearest
		-- civilian. Add a fine grid of small-radius probes over the bank footprint so
		-- seated customers and counter staff are each the "closest ped" to some probe.
		local minx, maxx, miny, maxy = cx - 10.0, cx + 10.0, cy - 10.0, cy + 10.0
		for _, pt in ipairs(points) do
			minx, maxx = math.min(minx, pt.x), math.max(maxx, pt.x)
			miny, maxy = math.min(miny, pt.y), math.max(maxy, pt.y)
		end
		local step_m, grid = 3.0, {}
		local gx = minx
		while gx <= maxx and #grid < 200 do
			local gy = miny
			while gy <= maxy and #grid < 200 do
				if SLOW.in_bank(v, gx, gy, cz) then table.insert(grid, { x = gx, y = gy, z = cz, r = 2.2 }) end
				gy += step_m
			end
			gx += step_m
		end
		for _, pt in ipairs(grid) do table.insert(points, pt) end
		E.scan_points = points
		E.scan_index = 1
	end
	local points = E.scan_points
	if #points == 0 then return end
	-- Three probes per pass keeps native bursts small while covering the footprint
	-- within the initial window and the red-zone scan cadence.
	-- Small probe radius (2.2 m on a 3 m grid): the closest ped to a probe is then a DIFFERENT ped
	-- from probe to probe, so already-ordered civilians stop shadowing the ones behind them.
	-- The first sweep after the alarm runs 8 probes per pass, then 3 while the zone stays active.
	for _ = 1, (E.scan_left or 0) > 0 and 8 or 3 do
		local index = math.max(1, math.min(#points, E.scan_index or 1))
		local point = points[index]
		E.scan_index = (index % #points) + 1
		evac_scan_seed(bank_index, v, point.x, point.y, point.z, point.r)
	end
end

function SLOW.evac_start(bank_index: number): ()
	if CFG.civilian_evacuation ~= true or SLOW.evac[bank_index] then return end
	if not VAULTS[bank_index] then return end
	SLOW.evac[bank_index] = {
		peds = {},
		count = 0,
		scan_left = math.max(0.0, CFG.civilian_evacuation_scan_seconds or 8.0),
		scan_accum = 0.0,
		scan_turn = false,
		zone_scan_index = 1,
	}
	log_("civilian evacuation started for bank " .. tostring(bank_index) .. " (bank guards alerted, not evacuated)")
	evac_scan_bank(bank_index)
end

-- Bank security guards react directly to an actively wanted player.
-- Runs on a coarse cadence and only scans while wanted, keeping idle cost negligible.
SLOW.guard_hostile = SLOW.guard_hostile or { scan = 0.0, engaged = {} :: { [string]: boolean } }
function SLOW.guard_hostile_tick(player_ped: string, px: number, py: number, pz: number, active: boolean, dt: number): ()
	if not active then
		table.clear(SLOW.guard_hostile.engaged)
		SLOW.guard_hostile.scan = 0.0
		return
	end
	local H = SLOW.guard_hostile
	H.scan = (H.scan or 0.0) + math.max(0.0, dt or 0.0)
	if H.scan < 0.5 then return end
	H.scan = 0.0
	local closest = buffer.create(16)
	local ok, found = pcall(vise.native.call, "PED::GET_CLOSEST_PED",
		"v3,f32,b,b,buf,b,b,b,b->b", px, py, pz, 35.0,
		false, false, closest, false, false, false, false)
	if not ok or found ~= true then return end
	local seed = buffer.tostring(closest)
	if not vise.native.handle_valid(seed) then return end
	local function engage_guard(guard: string): ()
		if H.engaged[guard] or not evac_valid_ped(guard) or not evac_is_exempt(guard) or evac_on_floor(guard) then return end
		local gx, gy, gz = nat(N.GET_ENTITY_COORDS, guard, true)
		if type(gx) ~= "number" or dist(px, py, pz, gx, gy, gz) > 35.0 then return end
		if NpcDirector.set_combat_target(guard, player_ped) then
			H.engaged[guard] = true
			log_("bank security: guard engaged wanted player")
		end
	end
	engage_guard(seed)
	local max_peds = 64
	local nearby = buffer.create(4 + max_peds * 16)
	buffer.writei32(nearby, 0, max_peds)
	local ok_nearby, count = pcall(vise.native.call, "PED::GET_PED_NEARBY_PEDS", "h,buf,i32->i32", seed, nearby, -1)
	if not ok_nearby or type(count) ~= "number" then return end
	count = math.min(max_peds, math.max(0, math.floor(count)))
	for index = 0, count - 1 do
		local guard = buffer.readstring(nearby, 4 + index * 16, 16)
		if vise.native.handle_valid(guard) then engage_guard(guard) end
	end
end

-- Ped-pool sweep (replaces manual probing): VISE exposes the game's live ped pool through
-- VISE::_POOL_SNAPSHOT (i32 kind -> i32 count) and VISE::_POOL_SNAPSHOT_AT (i32 kind, i32 index -> h),
-- kind 0 = peds (the natives behind VISE's world_helpers.get_all_peds). Every ped near the bank is
-- tested against the bank boundary / red zone and evacuated, tellers and seated staff included;
-- security guards go to evac_alert_guard instead. A window of peds is processed per call so a busy
-- street never costs a frame. Returns false when the pool natives are unavailable (probe fallback).
function SLOW.evac_scan_pool(bank_index: number): boolean
	if SLOW.evac_pool_ok == false then return false end
	local v = VAULTS[bank_index]
	local E = SLOW.evac[bank_index]
	if not v or not E then return false end
	local ok_count, count = pcall(vise.native.call, "VISE::_POOL_SNAPSHOT", "i32->i32", 0)
	if not ok_count or type(count) ~= "number" then
		SLOW.evac_pool_ok = false
		log_("civilian evacuation: ped pool natives unavailable (" .. tostring(count) .. "); using proximity probes instead")
		return false
	end
	count = math.floor(count)
	if count <= 0 then return true end
	if SLOW.evac_pool_ok == nil then
		SLOW.evac_pool_ok = true
		log_(string.format("civilian evacuation: scanning the live ped pool (%d peds) instead of probing", count))
	end
	local cx, cy = SLOW.center(v, "bank")
	local radius = math.max(40.0, (SLOW.heist and SLOW.heist.zones and SLOW.heist.zones[bank_index] and SLOW.heist.zones[bank_index].r or 0.0) + 15.0)
	local first = (E.pool_cursor or 0) % count
	local window = math.min(count, 48)
	for k = 0, window - 1 do
		local index = (first + k) % count
		local ok_at, ped = pcall(vise.native.call, "VISE::_POOL_SNAPSHOT_AT", "i32,i32->h", 0, index)
		if ok_at and type(ped) == "string" and vise.native.handle_valid(ped) and not E.peds[ped] then
			local px, py = nat(N.GET_ENTITY_COORDS, ped, true)
			if type(px) == "number" and (px - cx) ^ 2 + (py - cy) ^ 2 <= radius * radius then
				evac_add_candidate(bank_index, v, ped)
			end
		end
	end
	E.pool_cursor = (first + window) % count
	E.pool_seen = math.max(E.pool_seen or 0, count)
	return true
end

function SLOW.evac_tick(dt: number): ()
	if CFG.civilian_evacuation ~= true then return end
	local step = math.max(0.0, dt or 0.0)
	for bank_index, E in pairs(SLOW.evac) do
		local v = VAULTS[bank_index]
		if not v then
			SLOW.evac[bank_index] = nil
		else
			local Z = SLOW.heist and SLOW.heist.zones and SLOW.heist.zones[bank_index]
			-- THE END: the red zone is over (or there was none, one minute after the alarm). Whoever is still on the way out goes back to normal
			-- life. Without this the bank counted as being evacuated for good, and the next robbery there sent nobody out.
			E.age = (E.age or 0.0) + step
			if E.scan_left <= 0 and (Z ~= nil and Z.retreating or (Z == nil and E.age >= 60.0)) then
				local left = 0
				for ped in pairs(E.peds) do
					if evac_valid_ped(ped) and not evac_on_floor(ped) and not evac_fleeing(ped) then
						left += 1
						pcall(vise.native.call, "PED::SET_PED_KEEP_TASK", "h,b->", ped, false)
						pcall(NpcDirector.set_ambient_wander, ped)
					end
				end
				SLOW.evac[bank_index] = nil
				log_(string.format("clean-up: evacuation of bank %s is over, %d people go back to normal, left alone: %s", tostring(bank_index), left, evac_alone()))
				table.clear(SLOW.evac_fallen)
				continue
			end
			local redzone_active = Z ~= nil and not Z.retreating and CFG.civilian_redzone_reentry_block == true
			E.scan_accum += step
			local scan_interval = CFG.civilian_evacuation_scan_interval or 0.75
			if redzone_active then scan_interval = math.min(scan_interval, 0.4) end
			if SLOW.evac_pool_ok ~= false then scan_interval = math.min(scan_interval, 0.25) end
			if E.scan_accum >= scan_interval and (E.scan_left > 0 or redzone_active) then
				E.scan_accum -= scan_interval
				if E.scan_left > 0 then E.scan_left = math.max(0.0, E.scan_left - scan_interval) end
				if E.scan_left <= 0 and not E.window_logged then
					E.window_logged = true
					local guards = 0
					for _ in pairs(E.guards or {}) do guards += 1 end
					log_(string.format("civilian evacuation: initial discovery window closed bank=%d civilians=%d guards_alerted=%d ped_pool=%d left alone=%s",
						bank_index, E.count, guards, E.pool_seen or 0, evac_alone()))
				end
				if SLOW.evac_scan_pool(bank_index) then
					-- Ped-pool sweep covered the whole bank + red zone this pass; no probes needed.
				elseif redzone_active then
					-- Alternate bank and zone seeds: never sweep every bank vertex and
					-- a red-zone tile in the same frame.
					-- While the red zone is active the bank footprint is scanned every
					-- other pass for good (not only during the discovery window), so
					-- ambient peds that walk in are caught and ordered out again.
					E.scan_turn = not E.scan_turn
					if E.scan_turn then
						evac_scan_bank(bank_index)
					else
						evac_scan_active_zone(bank_index, E.zone_scan_index or 1)
						E.zone_scan_index = ((E.zone_scan_index or 1) % 9) + 1
					end
				elseif E.scan_left > 0 then
					evac_scan_bank(bank_index)
				end
			end
			if E.guards then
				for g, G in pairs(E.guards) do
					G.t += step
					if G.t > 30.0 then E.guards[g] = nil end
				end
			end
			-- Spread entity validity/coordinate/task natives across frames. The
			-- previous all-at-once 0.5s sweep could issue 100+ native calls in one
			-- tick when 64 civilians were tracked.
			local checked = 0
			for ped, state in pairs(E.peds) do
				state.check = (state.check or 0.0) + step
				if state.check >= 0.5 and checked < 6 then
					checked += 1
					local elapsed = state.check
					state.check = 0.0
					if not evac_valid_ped(ped) then
						E.peds[ped] = nil
						E.count = math.max(0, E.count - 1)
					elseif evac_on_floor(ped) then
						state.still = 0.0 -- shot or fell on the way: he stays where he lies
					elseif state.leaving then
						-- the game plays the way out of the chair or from the counter; then the order itself (or after 5 s, whatever he does)
						state.leaving += elapsed
						if not evac_in_scenario(ped) or state.leaving >= 5.0 then
							state.leaving = nil
							if not state.teller then evac_flee(ped) end
						end
					else
						local px, py, pz = nat(N.GET_ENTITY_COORDS, ped, true)
						if type(px) == "number" then
							if state.teller then
								evac_teller(ped, state, bank_index, v, px, py, pz, elapsed)
							elseif evac_customer(ped, state, v, SLOW.in_bank(v, px, py, pz) or evac_inside_active_zone(bank_index, px, py), elapsed) then
								E.peds[ped] = nil
								E.count = math.max(0, E.count - 1)
							end
						end
					end
				end
			end
		end
	end
end

return SLOW
