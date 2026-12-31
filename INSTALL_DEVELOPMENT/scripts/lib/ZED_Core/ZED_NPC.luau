-- ============================================================================
-- ZED_Bank NPC - how everybody in the banks behaves: customers, tellers, office workers, guards, witnesses. All of it is in this file, the others call it.
-- NOT here: our police units, they have their own (ZED_DeathSquad.luau).
--
--   local NPC = require("ZED_Core/ZED_NPC")
-- 1. FOR EVERYBODY
--   NPC.ok(npc) / alive(npc)         there / there and not dead          NPC.down(npc)      dead or shot down      NPC.falls(npc)   falling or on the floor
--   NPC.in_scenario(npc)             sits or stands in a pose of the game      NPC.fleeing(npc)       NPC.let_go(npc)   ends it softly
--   NPC.go(npc, x, y, z, pace)       walks there, around the furniture
--   From one thing to the next without a jump: Animation.act in ZED_Animation.luau
-- 2. THE EIGHT SMALL BANKS
--   NPC.evacuate(bank)               the alarm went off: customers flee, tellers come and look, guards fight          NPC.evac[bank]   nil = nothing going on
--   NPC.evac_tick(dt)                every tick                          NPC.guards_tick(ped, x, y, z, wanted, dt)   guards attack her when she is wanted
-- 3. WITNESSES
--   NPC.witness_tick(ped, dt)        true = the bank's alarm may ring    NPC.witness         the case that is running, nil = nobody
-- 4. THE BIG BANK
--   NPC.big_one(E)                   once, from ZED_BigHeist.luau. Then:
--   NPC.tick(...) / eye_tick(...)    every tick: who is there, walks, sits / what they notice          NPC.CROWD.live   everybody who is there now
--   NPC.eye_alarm(ped, why, text, who)   sets off the alarm              NPC.eye_reset("why")   back to normal        NPC.eye_zone(x, y, z)   may she be here?
--   NPC.EYE                          what they know: .alarm .who .count  NPC.EYE_FREE        rooms where she may be
--
-- Switches in ZED_Settings.luau: civilian_* (small banks), wander_customers, ped_voices, guard_* (big_one). Places of the people: ZED_BigData.luau.
-- GTA VI + VISE only (no GTA V / FiveM); see AI_MODDING_CONTEXT.md. Parts adapted (changed) from Bank Heist Mod by SIEMIPIER
-- (https://github.com/SIEMIPIER/Bank-Heist-Mod).
-- ============================================================================
local Core = require("ZED_Core/ZED_Core")
local Notice = require("ZED_Core/ZED_Notice")
local Animation = require("ZED_Core/ZED_Animation")
local DeathSquad = require("ZED_Core/ZED_DeathSquad")
local NpcDirector = require("npc_director") -- VISE standard library; verified in v1.2.1
local CFG, N, log_, nat, dist, player = Core.CFG, Core.N, Core.log, Core.nat, Core.dist, Core.player
local SLOW, S, VAULTS = Core.SLOW, Core.S, Core.VAULTS
local NPC = {} :: any

-- ===== 1. FOR EVERYBODY =====
-- NEVER ask TASK::IS_PED_IN_WRITHE (0xD91829BF21492ADE) or PED::GET_PED_BONE_COORDS (0xBF1794B1E83F8039) about other people: both crashed the game.
function NPC.ok(e: any): boolean
	return e ~= nil and vise.native.handle_valid(e) and nat(N.ENTITY_EXISTS, e) == true
end
local function dead(e: any): any -- nil = the game did not answer
	local ok, yes = pcall(vise.native.call, "ENTITY::IS_ENTITY_DEAD", "h->b", e)
	return if ok then yes == true else nil
end
function NPC.alive(e: any): boolean return type(e) == "string" and NPC.ok(e) and dead(e) == false end
function NPC.down(e: any): boolean return NPC.ok(e) and (dead(e) == true or nat(N.INCAPACITATED, e) == true) end
function NPC.falls(e: any): boolean return nat({ "0xA7E3A4AAB81B1688", "h->b" }, e) == true end -- PED::IS_PED_RAGDOLL
function NPC.in_scenario(e: any): boolean return nat({ "0x7F07AEBCA854B5CF", "h,b->b" }, e, false) == true end -- PED::IS_PED_USING_ANY_SCENARIO
function NPC.fleeing(e: any): boolean return nat({ "PED::IS_PED_FLEEING", "h->b" }, e) == true end
-- the soft one, the game blends out of what he does. NOT N.CLEAR_TASKS: that is CLEAR_PED_TASKS_IMMEDIATELY, which snaps.
function NPC.let_go(e: any): () nat(N.CLEAR_TASKS_SOFT, e, false, false) end
function NPC.go(e: any, x: number, y: number, z: number, pace: number): boolean -- TASK::TASK_GO_TO_COORD_ANY_MEANS
	return (pcall(vise.native.call, "0x8705C177A43BB734", "h,v3,f32,h,b,u32,f32->", e, x, y, z, pace, string.rep("\0", 16), false, 0, -1.0))
end

-- ===== 2. THE EIGHT SMALL BANKS =====
-- ============================================================================
-- Civilian bank-alarm evacuation (VISE v1.2.0 NPC behavior handling)
-- ============================================================================
-- Alarm activation is the ONLY entry point. Merely entering/loading a bank does
-- not start evacuation. Both bank security guard models are explicitly exempt.
local SECURITY_GUARD_MODEL_HASHES: { [string]: boolean } = {}
for _, model_name in {
	"s_f_x_aa_securityguardbank_00",
	"s_m_x_aa_securityguardbank_00",
} do
	local ok_hash, hash = pcall(vise.mm3_64, model_name)
	if ok_hash and type(hash) == "string" then
		SECURITY_GUARD_MODEL_HASHES[Core.model_key(hash)] = true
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
	if ok_hash and type(hash) == "string" then BANK_TELLER_HASHES[Core.model_key(hash)] = true end
end

NPC.evac = {} :: any

-- LEFT ALONE: whoever was hurt by her, knocked out, shot down or fell. No order at all: a knocked out person (health 10) stands up again as soon as
-- his tasks are cleared or he gets a new one (tested by Kerosene, research/sandbox/NOTES.md; seen here in build .85).
-- NPC.evac_fallen[ped] = why; it stays that way for the whole evacuation (the game's own flags go on and off while he lies there).
-- ONLY calls that are proven in the game: TASK::IS_PED_IN_WRITHE and PED::GET_PED_BONE_COORDS crashed inside the game on people of the bank, and it
-- froze right after (vise.log 2026-12-30, build .84). Never ask them about other people.
NPC.evac_fallen = {} :: { [string]: string }
local function evac_on_floor(ped: string): boolean
	if NPC.evac_fallen[ped] then return true end
	local why = nil
	local okh, health = pcall(vise.native.call, "ENTITY::GET_ENTITY_HEALTH", "h->i32", ped)
	if okh and type(health) == "number" and health > 0 and health <= 10 then
		why = "knocked out"
	elseif nat(N.INCAPACITATED, ped) == true then
		why = "shot down"
	else
		if NPC.falls(ped) then
			why = "fell"
		elseif type(SLOW.ped) == "string" then
			-- ENTITY::HAS_ENTITY_BEEN_DAMAGED_BY_ENTITY
			local okd, hit = pcall(vise.native.call, "0xEEBC537984918413", "h,h,b,b->b", ped, SLOW.ped, true, false)
			if okd and hit == true then why = "hurt by her" end
		end
	end
	if why then NPC.evac_fallen[ped] = why end
	return why ~= nil
end
local function evac_still(ped: string): boolean
	local ok, speed = pcall(vise.native.call, SLOW.N_GET_ENTITY_SPEED[1], SLOW.N_GET_ENTITY_SPEED[2], ped)
	return ok and type(speed) == "number" and speed < 0.3
end
-- for the log: how many were left alone and why
local function evac_alone(): string
	local n, by = 0, {}
	for _, why in pairs(NPC.evac_fallen) do n += 1; by[why] = (by[why] or 0) + 1 end
	local list = {}
	for why, k in pairs(by) do list[#list + 1] = k .. " " .. why end
	return n .. (if n > 0 then " (" .. table.concat(list, ", ") .. ")" else "")
end

local function evac_is_exempt(ped: string): boolean
	local model = nat(N.GET_ENTITY_MODEL, ped)
	return model ~= nil and SECURITY_GUARD_MODEL_HASHES[Core.model_key(model)] == true
end

local function evac_inside_active_zone(bank_index: number, px: number, py: number): boolean
	local Z = SLOW.heist and SLOW.heist.zones and SLOW.heist.zones[bank_index]
	if not Z or CFG.civilian_redzone_reentry_block ~= true then return false end
	local dx, dy = px - Z.x, py - Z.y
	return dx * dx + dy * dy <= Z.r * Z.r
end

local function evac_is_teller(ped: string): boolean
	local model = nat(N.GET_ENTITY_MODEL, ped)
	return model ~= nil and BANK_TELLER_HASHES[Core.model_key(model)] == true
end

-- Nav-mesh walk out of the bank (TASK::TASK_GO_TO_COORD_ANY_MEANS, h,v3,f32,h,b,u32,f32->, verified
-- in VISE's native table): unlike TASK_GO_STRAIGHT_TO_COORD it paths AROUND chairs, counters and
-- furniture, which is what left seated customers frozen in front of their chair and counter staff
-- at the till. Targets a point `distance` m past the bank door, away from the bank centre.
function NPC.evac_walk_out(ped: string, v: any, distance: number): boolean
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
-- customers: away from her (TASK::TASK_FLEE_PED)
local function evac_flee(ped: string): ()
	pcall(vise.native.call, "PED::SET_BLOCKING_OF_NON_TEMPORARY_EVENTS", "h,b->", ped, false)
	pcall(NpcDirector.set_flee_from_player, ped, SLOW.ped, 0)
end
-- first step for both: whoever sits or stands in a scenario ends it first, with the game's own exit; state.leaving = how long he has been at it
local function evac_begin(ped: string, state: any): ()
	pcall(vise.native.call, "PED::SET_BLOCKING_OF_NON_TEMPORARY_EVENTS", "h,b->", ped, false)
	if NPC.in_scenario(ped) then
		NPC.let_go(ped)
		state.leaving = 0.0
	elseif not state.teller then
		evac_flee(ped)
	end
end
-- BANK TELLERS (by their model) do not flee: they walk up to her and look what is going on. They stop a few steps away, each a bit further than the
-- one before. When a shot scares them the game lets them run, and they are left to it. When she is out of the bank they stay where they are.
local function evac_teller(ped: string, state: any, bank_index: number, v: any, px: number, py: number, pz: number, elapsed: number): ()
	if NPC.fleeing(ped) then state.scared = true end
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
	NPC.go(ped, x, y, z, 1.0)
end
-- customers, twice a second: true = he is out of here, no more orders
local function evac_customer(ped: string, state: any, v: any, inside: boolean, elapsed: number): boolean
	local flees = NPC.fleeing(ped)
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
			NPC.evac_walk_out(ped, v, 22.0)
		end
		return false
	end
	state.still = if evac_still(ped) then (state.still or 0.0) + elapsed else 0.0
	if state.still >= 2.5 and (state.tries or 0) < 3 then
		state.still, state.tries = 0.0, (state.tries or 0) + 1
		if NPC.in_scenario(ped) then evac_begin(ped, state) elseif state.tries == 2 then NPC.evac_walk_out(ped, v, 22.0) else evac_flee(ped) end
	end
	return false
end

-- Bank security guards are exempt from fleeing but must react to the native alarm:
-- inside the bank with the player they engage; otherwise they rush to the vault
-- door to investigate. Re-evaluated at most every few seconds per guard.
local function evac_alert_guard(bank_index: number, v: any, guard: string): ()
	local E = NPC.evac[bank_index]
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
		if not G and NPC.in_scenario(guard) then NPC.let_go(guard) end
		pcall(vise.native.call, "TASK::TASK_GO_STRAIGHT_TO_COORD", "h,f32,f32,f32,f32,i32,f32->",
			guard, v.door.x, v.door.y, v.door.z, 2.0, -1, 0.0)
		if not G then log_("bank security: guard alerted by native alarm, investigating vault; bank=" .. tostring(bank_index)) end
	end
	E.guards[guard] = { t = 0.0 }
end

local function evac_add_candidate(bank_index: number, v: any, ped: string): ()
	local E = NPC.evac[bank_index]
	if not E or E.peds[ped] or not NPC.alive(ped) then return end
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
		bank_index, Core.model_key(nat(N.GET_ENTITY_MODEL, ped)), tostring(teller), tostring(evac_is_exempt(ped)), tostring(inside))) end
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
	local E = NPC.evac[bank_index]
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
	local E = NPC.evac[bank_index]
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

function NPC.evacuate(bank_index: number): ()
	if CFG.civilian_evacuation ~= true or NPC.evac[bank_index] then return end
	if not VAULTS[bank_index] then return end
	NPC.evac[bank_index] = {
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
NPC.guards = { scan = 0.0, engaged = {} :: { [string]: boolean } }
function NPC.guards_tick(player_ped: string, px: number, py: number, pz: number, active: boolean, dt: number): ()
	if not active then
		table.clear(NPC.guards.engaged)
		NPC.guards.scan = 0.0
		return
	end
	local H = NPC.guards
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
		if H.engaged[guard] or not NPC.alive(guard) or not evac_is_exempt(guard) or evac_on_floor(guard) then return end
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
function NPC.evac_scan_pool(bank_index: number): boolean
	if NPC.evac_pool_ok == false then return false end
	local v = VAULTS[bank_index]
	local E = NPC.evac[bank_index]
	if not v or not E then return false end
	local ok_count, count = pcall(vise.native.call, "VISE::_POOL_SNAPSHOT", "i32->i32", 0)
	if not ok_count or type(count) ~= "number" then
		NPC.evac_pool_ok = false
		log_("civilian evacuation: ped pool natives unavailable (" .. tostring(count) .. "); using proximity probes instead")
		return false
	end
	count = math.floor(count)
	if count <= 0 then return true end
	if NPC.evac_pool_ok == nil then
		NPC.evac_pool_ok = true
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

function NPC.evac_tick(dt: number): ()
	if CFG.civilian_evacuation ~= true then return end
	local step = math.max(0.0, dt or 0.0)
	for bank_index, E in pairs(NPC.evac) do
		local v = VAULTS[bank_index]
		if not v then
			NPC.evac[bank_index] = nil
		else
			local Z = SLOW.heist and SLOW.heist.zones and SLOW.heist.zones[bank_index]
			-- THE END: the red zone is over (or there was none, one minute after the alarm). Whoever is still on the way out goes back to normal
			-- life. Without this the bank counted as being evacuated for good, and the next robbery there sent nobody out.
			E.age = (E.age or 0.0) + step
			if E.scan_left <= 0 and (Z ~= nil and Z.retreating or (Z == nil and E.age >= 60.0)) then
				local left = 0
				for ped in pairs(E.peds) do
					if NPC.alive(ped) and not evac_on_floor(ped) and not NPC.fleeing(ped) then
						left += 1
						pcall(vise.native.call, "PED::SET_PED_KEEP_TASK", "h,b->", ped, false)
						pcall(NpcDirector.set_ambient_wander, ped)
					end
				end
				NPC.evac[bank_index] = nil
				log_(string.format("clean-up: evacuation of bank %s is over, %d people go back to normal, left alone: %s", tostring(bank_index), left, evac_alone()))
				table.clear(NPC.evac_fallen)
				continue
			end
			local redzone_active = Z ~= nil and not Z.retreating and CFG.civilian_redzone_reentry_block == true
			E.scan_accum += step
			local scan_interval = CFG.civilian_evacuation_scan_interval or 0.75
			if redzone_active then scan_interval = math.min(scan_interval, 0.4) end
			if NPC.evac_pool_ok ~= false then scan_interval = math.min(scan_interval, 0.25) end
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
				if NPC.evac_scan_pool(bank_index) then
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
					if not NPC.alive(ped) then
						E.peds[ped] = nil
						E.count = math.max(0, E.count - 1)
					elseif evac_on_floor(ped) then
						state.still = 0.0 -- shot or fell on the way: he stays where he lies
					elseif state.leaving then
						-- the game plays the way out of the chair or from the counter; then the order itself (or after 5 s, whatever he does)
						state.leaving += elapsed
						if not NPC.in_scenario(ped) or state.leaving >= 5.0 then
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

-- ===== 3. WITNESSES: who may ring the bank's alarm while the countdown runs =====
-- The rule: alarm cut at the security PC and the countdown running = the game's own alarm stays silent, unless somebody saw her and is about to report
-- it. Then the alarm is free. Kill or knock out that person before the report is through, and it stays silent again.
-- How it knows: LAW::ARE_WITNESSES_ACTIVE(ped) is true while somebody is about to report her. The people near the bank are noted at that moment;
-- when it turns false, one of them dead or incapacitated = stopped in time. New stars = the report got through.
NPC.witness = nil :: any

local NEAR = 60.0 -- m around the bank's centre
local MOST = 96 -- people noted at most

-- notes everybody near the bank who is still on their feet, 48 people of the pool per tick; starts over 2 s after it is through
local function look_around(W: any, me: string, dt: number): ()
	if W.n >= MOST then return end
	if W.left <= 0 then
		W.wait += dt
		if W.wait < 2.0 then return end
		W.at, W.left, W.wait = 0, 1, 0.0
	end
	local ok, count = pcall(vise.native.call, "VISE::_POOL_SNAPSHOT", "i32->i32", 0)
	if not ok or type(count) ~= "number" or count < 1 then
		W.left = 0
		return
	end
	if W.at == 0 then W.left = count end
	local cx, cy = SLOW.center(VAULTS[W.vi], "bank")
	for _ = 1, 48 do
		if W.left <= 0 or W.at >= count or W.n >= MOST then
			W.left = 0
			return
		end
		local oka, p = pcall(vise.native.call, "VISE::_POOL_SNAPSHOT_AT", "i32,i32->h", 0, W.at)
		W.at += 1
		W.left -= 1
		if oka and type(p) == "string" and p ~= me and W.people[p] == nil and vise.native.handle_valid(p) then
			local px, py = nat(N.GET_ENTITY_COORDS, p, true)
			if type(px) == "number" and (px - cx) ^ 2 + (py - cy) ^ 2 <= NEAR * NEAR and not NPC.down(p) then
				W.people[p] = true
				W.n += 1
			end
		end
	end
end

local function stopped(W: any): number
	local n = 0
	for p in pairs(W.people) do
		if NPC.down(p) then n += 1 end
	end
	return n
end

function NPC.witness_tick(ped: any, dt: number): boolean
	local T = SLOW.heist
	local vi = T.vi and T.timers[T.vi] and T.vi or next(T.timers)
	if not vi or not VAULTS[vi] then
		NPC.witness = nil
		return false
	end
	local W = NPC.witness
	if W and W.vi ~= vi then W, NPC.witness = nil, nil end
	if W and W.reported then return true end
	local seen = nat(N.WITNESSES, ped) == true
	local stars = tonumber(nat(N.GET_WANTED, ped)) or 0
	if not W then
		if not seen then return false end
		local at = SLOW.at
		if not at or SLOW.to(VAULTS[vi], "leave", at.x, at.y, at.z) > Core.CFG.leave_radius then return false end -- somebody far from this bank
		W = { vi = vi, stars = stars, people = {}, n = 0, at = 0, left = 1, wait = 0.0, gone = 0.0 }
		NPC.witness = W
		log_("witness: somebody saw her at bank " .. vi .. " and is about to report it; the bank alarm can ring now")
	end
	if stars > W.stars then
		-- the report is through: ring the bank's alarm, the game's own try may have been held back a moment ago
		W.reported = true
		T.fires[vi] = T.fires[vi] or 1.2
		log_(string.format("witness: the report got through (%d stars), the bank alarm rings", stars))
		return true
	end
	if seen then
		W.gone = 0.0
		look_around(W, ped, dt)
		return true
	end
	W.gone += dt
	local n = stopped(W)
	if n > 0 then
		NPC.witness = nil
		S.reported = false
		if stars == 0 then SLOW.clean_crimes(ped, "the witness is out of action") end
		log_(string.format("witness: stopped before the report (%d down); the bank alarm stays silent", n))
		return false
	end
	if W.gone >= 5.0 then
		NPC.witness = nil
		log_("witness: nobody reported her; the bank alarm stays silent")
		return false
	end
	return true
end

-- ===== 4. THE BIG BANK: people, what the guards see, warning, chasing, the alarm =====
-- E = what ZED_BigAdapter.luau hands to every part of the Big One. SLOW, CFG and N are the big bank's OWN tables in here, not the ones above.
function NPC.big_one(E: any): ()
local ACQ = E.ACQ
local CFG = E.CFG
local LOGN = E.LOGN
local MAP = E.MAP
local N = E.N
local SLOW = E.SLOW
local anim_params = E.anim_params
local dist = E.dist
local log_ = E.log_
local nat = E.nat

NPC.CROWD = { live = {}, t = 0, show = true } :: any
NPC.TYPES = {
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
function NPC.load(): any
	local P = NPC.CROWD
	if P.list then return P.list end
	local ok, d = SLOW.heist_data("heist_npcs")
	P.list = {}
	if ok and type(d) == "table" then
		if d.show == false then P.show = false end
		P.react = d.react == true
		if P.react then P.walk = true end
		for _, n in (type(d.list) == "table" and d.list or {}) do
			if type(n) == "table" and type(n.x) == "number" and NPC.TYPES[n.kind or ""] then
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
function NPC.looks(n: any): any return NPC.TYPES[n.kind][2] end
function NPC.name(n: any): string
	local k, all = 0, NPC.load()
	for _, o in all do
		if o.kind == n.kind then k += 1 end
		if o == n then break end
	end
	return NPC.TYPES[n.kind][1] .. " " .. k
end
function NPC.drop(n: any): ()
	local L = NPC.CROWD.live[n]
	NPC.CROWD.live[n] = nil
	if L then Animation.free(L.e) SLOW.kill(L.e, true) end
end
-- back to his place and what he did there, on his own feet
function NPC.back(n: any, L: any): ()
	local act = n.act or NPC.TYPES[n.kind][3]
	Animation.act(L.e, { spot = { x = n.x, y = n.y, z = n.z, h = n.h }, scenario = act ~= "still" and act or nil,
		order = act == "still" and function(e: any) SLOW.gar_call("0x126CE6A66E641EC1", "h,i32->", e, -1) end or nil })
end
-- only for somebody who was just made: he is PUT there
function NPC.place(n: any): ()
	local L = NPC.CROWD.live[n]
	if not L or not NPC.ok(L.e) then return end
	if n.chair then
		NPC.seat(n)
		NPC.sit_pose(n, L)
		return
	end
	L.sit = nil
	nat(N.CLEAR_TASKS, L.e, false, false)
	nat(N.SET_COORDS, L.e, n.x, n.y, n.z, false, false, false, 0.0)
	nat(N.SET_ENTITY_HEADING, L.e, n.h)
	local act = n.act or NPC.TYPES[n.kind][3]
	nat(N.FREEZE, L.e, false)
	if act == "still" then
		SLOW.gar_call("0x126CE6A66E641EC1", "h,i32->", L.e, -1)
	else
		SLOW.gar_call("0xEDD6EAB0ADB4ABC9", "h,u32,i32,b,u32,f32,b->", L.e, vise.joaat(act), -1, true, 0, n.h, false)
	end
end
NPC.SIT = {
	desk = { f = "ambient@scenarios@itemuse@sit@chair@attable@feettogether@handsontable@female_a@average@base",
		m = "ambient@scenarios@itemuse@sit@chair@attable@feettogether@handsontable@male_a@average@base" },
	easy = { f = "ambient@scenarios@itemuse@sit@chair@leanback@legscrossed@rlegoverlleg@bhandsonbthighs@female_a@base",
		m = "ambient@scenarios@itemuse@sit@chair@leanback@feettogether@bhandsonbthighs@male_a@base" },
} :: any
function NPC.seats(): any
	local P = NPC.CROWD
	if not P.seats then
		local ok, d = SLOW.heist_data("heist_seats")
		P.seats = ok and type(d) == "table" and d or {}
		for k, o in table.clone(P.seats) do if type(o) ~= "table" or (o.u == 1 and o.f == 0 and o.s == 0) then P.seats[k] = nil end end
	end
	return P.seats
end
function NPC.seat(n: any): ()
	local c = n.chair
	local o = NPC.seats()[c.m or "any"] or { f = 0.0, s = 0.0, u = 0.0, t = 0.0 }
	local fx, fy = -math.sin(c.h), math.cos(c.h)
	n.x, n.y, n.z = c.x + fx * o.f + fy * o.s, c.y + fy * o.f - fx * o.s, c.z + o.u
	n.h = (c.h + o.t) % (2 * math.pi)
end
function NPC.head(e: any): number?
	local ok, i = pcall(nat, N.PED_BONE, e, 31086)
	if not ok or type(i) ~= "number" or i < 0 then return nil end
	local ok2, _, _, bz = pcall(vise.native.call, "0xCB97E35A7D305AF1", "h,i32->v3", e, i)
	local _, _, z = nat(N.GET_ENTITY_COORDS, e, true)
	if not ok2 or type(bz) ~= "number" or type(z) ~= "number" or bz == 0 then return nil end
	return bz - z
end
function NPC.sit_pose(n: any, L: any): ()
	local looks = NPC.looks(n)
	local name = looks[((n.look or 1) - 1) % #looks + 1]
	local woman = string.sub(name, 2, 4) == "_f_"
	local act = n.act or (n.kind == "customer" and "sit_chair" or "sit_chair_atdesk_computer")
	local set = act == "sit_chair" and NPC.SIT.easy or NPC.SIT.desk
	local dh, ch = vise.joaat(woman and set.f or set.m), vise.joaat("base")
	nat(N.REQ_ANIM_DICT, dh)
	for _ = 1, 120 do
		if nat(N.ANIM_DICT_LOADED, dh) == true then break end
		vise.wait(0)
	end
	LOGN.n = 0
	if nat(N.ANIM_DICT_LOADED, dh) ~= true then log_("people: " .. NPC.name(n) .. ": the sitting pose did not load") return end
	L.dh, L.ch = dh, ch
	local ways = { "clip, held", "clip, free", "clip, whole body", "scenario" }
	local first = NPC.SIT.way or 1
	for k = 0, #ways - 1 do
		local w = (first - 1 + k) % #ways + 1
		if not NPC.ok(L.e) then return end
		nat(N.CLEAR_TASKS, L.e, false, false)
		nat(N.FREEZE, L.e, w == 1)
		nat(N.SET_COORDS, L.e, n.x, n.y, n.z, false, false, false, 0.0)
		nat(N.SET_ENTITY_HEADING, L.e, n.h)
		local sure = NPC.SIT.way == w
		for _ = 1, sure and 8 or 25 do vise.wait(0) end
		if not NPC.ok(L.e) then return end
		local h0 = L.stand or NPC.head(L.e)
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
		if not NPC.ok(L.e) then return end
		if w < 4 then on2 = nat(N.IS_PLAYING_ANIM, L.e, dh, ch, 3) == true end
		local h1 = NPC.head(L.e)
		local _, _, z1 = nat(N.GET_ENTITY_COORDS, L.e, true)
		local low = h1 ~= nil and h1 < (L.stand or 0.65) - 0.15
		LOGN.n = 0
		log_(string.format("people: %s (%s), sitting by %s: playing %s, then %s; head %.2f before, %.2f after, body moved %.2f: %s", NPC.name(n), woman and "woman" or "man",
			ways[w], tostring(on1), tostring(on2), h0 or -9, h1 or -9, (tonumber(z1) or n.z) - n.z, low and "sits" or h1 == nil and on2 and "sits, as far as I can tell" or "does not sit"))
		if low or (h1 == nil and on2) then
			NPC.SIT.way = w
			L.sit = w < 4
			return
		end
	end
	SLOW.say_dev("dev_not_sitting", NPC.name(n))
end
function NPC.sit_again(n: any, L: any, now: boolean?): ()
	if not L.sit or not L.dh or not NPC.ok(L.e) then return end
	local prm = anim_params(L.dh, L.ch, { name = "sit", dur = -1, flags = NPC.SIT.way == 3 and 9 or 1 })
	buffer.writef32(prm, 0x20, 0.6) -- the game let him do something else: sit down again slowly
	if NPC.SIT.way == 3 then buffer.writef32(prm, 0x50, -1.0) end
	if now then buffer.writef32(prm, 0x20, 0.0) buffer.writef32(prm, 0x50, 0.0) end
	nat(N.PLAY_SCRIPTED_ANIM, L.e, prm)
end
-- old = who stood there before we made ours: never one of them
function NPC.find(ped, n: any, key: string, old: any): any
	local function ours(e: any): boolean return SLOW.MINE[e] == true or old ~= nil and not old[e] end
	local function taken(e: any): boolean
		for _, L in NPC.CROWD.live do if L.e == e then return true end end
		return e == ped
	end
	for _, o in SLOW.scan_near(ped, n.x, n.y, n.z, 1.6, true) do
		if "0x" .. string.upper(string.sub(o.m, 3)) == key and not taken(o.e) and ours(o.e) then return o.e end
	end
	local out = buffer.create(16)
	local ok, hit = pcall(vise.native.call, "PED::GET_CLOSEST_PED", "v3,f32,b,b,buf,b,b,b,b->b", n.x, n.y, n.z, 1.6, true, true, out, false, false, false, false)
	if ok and hit == true then
		local e = buffer.tostring(out)
		if vise.native.handle_valid(e) and not taken(e) and SLOW.model_of(e) == key and ours(e) then return e end
	end
	return nil
end
function NPC.spawn(ped, n: any): ()
	local P = NPC.CROWD
	local L = P.live[n] or { try = 0 }
	P.live[n] = L
	L.try += 1
	local looks = NPC.looks(n)
	local name = looks[((n.look or 1) - 1) % #looks + 1]
	local key = "0x" .. string.upper(string.sub(tostring(vise.mm3_64(name)), 3))
	nat(N.REQ_MODEL, key, false)
	for _ = 1, 180 do
		if nat(N.MODEL_LOADED, key) == true then break end
		vise.wait(0)
	end
	local loaded, why = nat(N.MODEL_LOADED, key) == true, ""
	L.e = NPC.find(ped, n, key, L.old)
	if loaded and not L.e then
		L.old = L.old or SLOW.seen_near(ped, n.x, n.y, n.z, 6.0)
		local ok, yes = pcall(vise.native.call, "VISE::_CREATE_PED", "u64,v3,f32->i32", key, n.x, n.y, n.chair and n.chair.z or n.z - 1.0, n.h)
		why = ok and tostring(yes) or tostring(yes)
		if ok and yes == 1 then
			for f = 1, 180 do
				vise.wait(0)
				if f % 2 == 0 then L.e = NPC.find(ped, n, key, L.old) end
				if L.e then break end
			end
		end
	end
	pcall(vise.native.call, "STREAMING::SET_MODEL_AS_NO_LONGER_NEEDED", "u64->", key)
	if L.e then SLOW.MINE[L.e], L.old = true, nil end
	LOGN.n = 0
	log_(string.format("people: %s (%s) at %.2f, %.2f, %.2f: %s", NPC.name(n), name, n.x, n.y, n.z,
		L.e and "there" or not loaded and "the look did not load" or "did not spawn, answer " .. why))
	if L.e and P.live[n] ~= L then
		SLOW.kill(L.e, true)
		return
	end
	if not L.e then return end
	L.try = 0
	nat(N.SET_VISIBLE, L.e, true)
	SLOW.gar_call("0xE2618458F20896D4", "h,i32,b->", L.e, 255, false)
	pcall(vise.native.call, "ENTITY::SET_ENTITY_AS_MISSION_ENTITY", "h,b,b->", L.e, true, true)
	-- Everybody keeps the game's own reactions (greeting, provoking, being bumped), also on a chair: npc_tick seats them again when needed.
	SLOW.gar_call("0x9268240B607556B2", "h,b->", L.e, false)
	NPC.place(n)
end
function NPC.near(ped, r: number, kind: string?): any
	local x, y, z = nat(N.GET_ENTITY_COORDS, ped, true)
	local best, bd = nil, r
	for _, n in NPC.load() do
		local d = dist(x, y, z, n.x, n.y, n.z)
		if d < bd and (not kind or n.kind == kind) then best, bd = n, d end
	end
	return best
end
function NPC.walk(n: any, L: any, dt: number): ()
	local route = n.route or {}
	if #route == 0 then return end
	if not L.i then L.i, L.wait, L.go = 1, 0.0, nil end
	local q = L.i > #route and n or route[L.i]
	local ex, ey, ez = nat(N.GET_ENTITY_COORDS, L.e, true)
	if type(ex) ~= "number" then return end
	if L.wait > 0 then L.wait -= dt return end
	if L.off then -- he is leaving what he did, the walk starts after it
		if Animation.acting(L.e) then return end
		L.off = nil
		L.go, L.sx, L.sy = 0.0, ex, ey
	end
	if not L.go then
		L.off = true
		Animation.act(L.e, { order = function(e: any)
			if not NPC.go(e, q.x, q.y, q.z, 1.0) then log_("people: walking order failed") end
		end })
		return
	end
	L.go += dt
	local there = math.sqrt((ex - q.x) ^ 2 + (ey - q.y) ^ 2) < 1.0
	if there or L.go > 45.0 or (L.go > 6.0 and L.go < 6.5 and math.sqrt((ex - L.sx) ^ 2 + (ey - L.sy) ^ 2) < 0.4) then
		LOGN.n = 0
		if L.said == nil or not there then L.said = true log_(string.format("people: %s %s point %d after %.0f s", NPC.name(n), there and "reached" or "did not get to", L.i, L.go)) end
		if not there and not L.told then L.told = true SLOW.say_dev("dev_no_way", NPC.name(n), L.i) end
		L.i, L.go, L.wait = L.i % (#route + 1) + 1, nil, there and 3.0 or 1.0
		if there and n.kind ~= "patrol" and n.kind ~= "guard" then
			L.wait = 5.0 + math.random() * 9.0
			local act = n.act or NPC.TYPES[n.kind][3]
			-- his last steps first; at his own place he turns the way he stood
			if act ~= "still" then Animation.act(L.e, { settle = true, scenario = act, spot = q == n and { x = n.x, y = n.y, z = n.z, h = n.h } or nil }) end
		end
	end
end
NPC.EYE = { t = 0.0, shot = 0.0, count = 0, dead = {}, seen_t = 0.0, away = 0.0 } :: any
NPC.EYE_FREE = { public = true, stairs = true, outside = true }
NPC.EYE_GUARD = { guard = true, patrol = true, swat = true }
-- The ped's own voice: PLAY_PED_AMBIENT_SPEECH_NATIVE with the request layout from the VISE doc ambient-speech-1.0.2.1.md.
-- Contexts heard in game (doc, section 3): taunt 0x7544FF0B, insult 0xA2BF3AD2. The ped needs an ambient voice; a ped
-- whose voice bank lacks the context stays silent, which the game does not report.
NPC.VOICE = { taunt = 0x7544FF0B, insult = 0xA2BF3AD2 } :: any
function NPC.speak(who: any, context: number): any
	if CFG.ped_voices == false then return nil end
	local L = NPC.CROWD.live[who]
	if not L or not NPC.ok(L.e) then return nil end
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
	NPC.VOICE.n = (NPC.VOICE.n or 0) + 1
	if NPC.VOICE.n <= 6 then LOGN.n = 0 log_(string.format("people: %s speaks (context 0x%08X): call %s, answer %s", NPC.name(who), context, tostring(ok), tostring(res))) end
	return ok and res == true
end
-- TALKING TO PEOPLE is left to the game (Greet / Provoke, its own answers, faces and gestures): no lines, subtitles or orders from the mod.
-- This only reads and logs, so a silent person can be explained: may he be talked to, has he a voice, did the game let him respond.
NPC.TALK = { told = 0 } :: any
function NPC.talk(ped, x: number, y: number, z: number): ()
	local T, best, bd = NPC.TALK, nil, 3.0
	if T.told >= 40 then return end
	for n, L in NPC.CROWD.live do
		if L.e and NPC.ok(L.e) then
			local ex, ey, ez = nat(N.GET_ENTITY_COORDS, L.e, true)
			if type(ex) == "number" and math.abs(ez - z) < 1.8 then
				local d = math.sqrt((ex - x) ^ 2 + (ey - y) ^ 2)
				if d < bd then best, bd = n, d end
			end
		end
	end
	if not best then return end
	local L = NPC.CROWD.live[best]
	if not L.asked then
		L.asked = true
		T.told += 1
		LOGN.n = 0
		log_(string.format("people: %s: the game lets her talk to him: %s, voice: %s, speech off: %s", NPC.name(best),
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
		log_(string.format("people: %s responds to her %s (game), says 0x%08X", NPC.name(best), how, line))
		L.line = line
	end
	L.resp = how
end
-- A warning is only the ped's own game voice (no subtitle): the harder line first when she was warned before.
function NPC.eye_say(who: any, hard: boolean): ()
	local V = NPC.VOICE
	if not NPC.speak(who, hard and V.insult or V.taunt) then NPC.speak(who, hard and V.taunt or V.insult) end
end
function NPC.eye_reset(why: string): ()
	local E, P = NPC.EYE, NPC.CROWD
	for _, n in NPC.load() do NPC.drop(n) end
	P.live, P.t = {}, 0
	E.alarm, E.who, E.count, E.dead, E.grace, E.seen_t, E.shot = nil, nil, 0, {}, nil, 0.0, 0.0
	E.call, E.last = nil, nil
	LOGN.n = 0
	log_("eyes: back to normal, " .. why)
end
function NPC.eye_zone(x: number, y: number, z: number): (boolean, string)
	local r = SLOW.room_near(x, y, z)
	if r then return NPC.EYE_FREE[r.kind] == true, r.kind end
	return z > 3.0 and z < 8.0, "no room"
end
-- Lets a seated guard go. He sits frozen in a looping clip (that is what holds him on the chair), so nothing the game wants him
-- to do can start until the clip has blended out and he is unfrozen. The chair stops colliding, or he would stay wedged in it.
function NPC.rise(n: any, L: any, why: string): boolean
	if not L.sit or not NPC.ok(L.e) then return false end
	L.sit, L.rise, L.up = nil, 0.9, true
	Animation.free(L.e)
	local c = n.chair
	if c and c.m then
		local seat = nat(N.CLOSEST_OBJ, c.x, c.y, c.z, 1.0, c.m, "0x0000000000000000", false)
		if seat ~= nil and vise.native.handle_valid(seat) then
			nat(N.FREEZE, seat, true)
			nat(N.SET_COLLISION, seat, false, false, false)
		end
	end
	nat(N.STOP_ANIM_TASK, L.e, L.dh, L.ch, 0.8)
	nat(N.FREEZE, L.e, false)
	LOGN.n = 0
	log_("people: " .. NPC.name(n) .. " gets up from the chair (" .. why .. ")")
	return true
end
function NPC.eye_order(ped, n: any, L: any): ()
	if not NPC.ok(L.e) then return end
	local guard = NPC.EYE_GUARD[n.kind] == true
	-- A guard still falling or on the floor after a punch is not ordered yet (the alarm loop asks again every 0.15 s):
	-- clearing his tasks mid-fall made him snap upright. Once he is up, the combat task replaces his old one smoothly.
	if guard and NPC.falls(L.e) then return end
	if guard and (L.rise or NPC.rise(n, L, "alarm")) then return end -- ordered as soon as he stands
	local calm = L.sit
	L.busy, L.sit, L.order_t = true, nil, 6.0
	Animation.free(L.e)
	if guard then
		nat(N.FREEZE, L.e, false)
		SLOW.gar_call("0x9268240B607556B2", "h,b->", L.e, false)
		if not L.gun then
			L.gun = true
			pcall(vise.native.call, "WEAPON::_GIVE_WEAPON_COLLECTION_TO_PED", "h,u32,u32->", L.e, 0xADBC0C67, 0x066532DD)
		end
		L.mode, L.lost, L.look, L.goal = "ready", 0.0, 0.0, nil -- what he does now is decided in eye_hunt, by what he can see
	else
		local cower = calm or math.random() < 0.35
		if not calm then nat(N.FREEZE, L.e, false) end
		Animation.act(L.e, { wait = 0.9, clip = calm and { L.dh, L.ch, 0.6 } or nil, order = function(e: any)
			if cower then pcall(vise.native.call, "TASK::TASK_COWER", "h,i32,h,i32->", e, -1, ped, 0)
			else pcall(vise.native.call, "TASK::TASK_FLEE_PED", "h,h,i32,u64->", e, ped, 0, "0x0000000000000000") end
		end })
	end
end
-- A guard after the alarm: the model of the responding officers at the other banks (lib/ZED_Core/ZED_DeathSquad.luau, pursuit).
--   sees her          -> handed to the game's own police AI ONCE (alert, keep task, combat). Never ordered again while engaged: repeating the
--                        order restarted the task, and the game's curious / search / engage states never ran.
--   sight lost        -> the game keeps searching on its own for guard_lost_seconds, then the pursuit is over
--   pursuit over      -> investigates where she was last seen or heard, then searches the area around it
--   stars cleared     -> after guard_calm_seconds back to his post; from then on he only attacks in restricted areas
-- A guard who has not seen her is never ordered to fight (that made them shoot at walls).
function NPC.eye_go(L: any, x: number, y: number, z: number, pace: number): ()
	if not NPC.go(L.e, x, y, z, pace) then log_("eyes: search order failed") end
end
function NPC.eye_hunt(ped, n: any, L: any, x: number, y: number, z: number, ex: number, ey: number, ez: number, step: number, free: boolean): ()
	local E = NPC.EYE
	L.look = (L.look or 0) - step
	if L.look > 0 then return end
	L.look = 0.3
	if NPC.falls(L.e) then return end -- falling or on the floor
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
	local name = NPC.name(n)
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
			if dist(ex, ey, ez, n.x, n.y, n.z) > 2.0 then NPC.eye_go(L, n.x, n.y, n.z, 1.0) end
		end
		return
	end
	local T, G = E.last, L.goal
	if not T then return end
	if not G or L.mode == "post" or (dist(G.x, G.y, G.z, T.x, T.y, T.z) > 3.0 and L.wait_t <= 0) then
		L.mode, L.goal, L.wait_t, L.way = "hunt", T, 2.0, 0.0
		NPC.eye_go(L, T.x, T.y, T.z, 2.0)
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
function NPC.bank_alarm(): ()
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
function NPC.eye_alarm(ped, why: string, line: string, who: any): ()
	local E, P = NPC.EYE, NPC.CROWD
	DeathSquad.big_alarm(why) -- every alarm, also the second one and also with the alarm box cut
	if E.alarm then return end
	E.alarm, E.who = why, nil
	local lx, ly, lz = nat(N.GET_ENTITY_COORDS, ped, true)
	E.starred, E.clear = nil, 0.0
	E.last = type(lx) == "number" and type(ly) == "number" and type(lz) == "number" and { x = lx, y = ly, z = lz } or nil -- the alarm tells where
	local cut = SLOW.cards.alarm_cut == true
	LOGN.n = 0
	log_(string.format("eyes: ALARM, %s, noticed by %s, alarm cut: %s, highest stars allowed: %s", why, who and NPC.name(who) or "?", tostring(cut), tostring(nat(N.GET_MAX_WANTED))))
	Notice.show("trouble") -- the game's own notice, the same as at the small banks; the reason stands in the log above
	if not cut then NPC.bank_alarm() end
	if not cut then
		local w = nat(N.GET_WANTED, ped)
		if type(w) ~= "number" or w < CFG.wanted_on_alarm then nat(N.SET_WANTED, ped, CFG.wanted_on_alarm) end
	end
	for n, L in P.live do if not E.dead[n] then NPC.eye_order(ped, n, L) end end
end
function NPC.eye_may(n: any, d: number): boolean
	if not NPC.CROWD.react then return true end
	if NPC.EYE.alarm then return NPC.EYE_GUARD[n.kind] == true and d > 12.0 end
	return n.kind ~= "swat"
end
function NPC.eye_back(): ()
	local E = NPC.EYE
	local n = E.who
	E.who, E.grace, E.seen_t, E.away = nil, nil, 0.0, 0.0
	local L = n and NPC.CROWD.live[n]
	if L and not E.dead[n] then
		L.busy, L.go, L.off = nil, nil, nil
		if not (NPC.CROWD.walk and n.route and #n.route > 0) and not n.chair and NPC.ok(L.e) then NPC.back(n, L) end
		if L.up and NPC.ok(L.e) then -- he got up for her: keep watch next to the chair in the game's own guard stance
			Animation.act(L.e, { settle = true, scenario = "stand_guard_unarmed" })
		end
	end
end
NPC.EYE_TIME = { gun = 3.5, body = 3.5, noise = 2.5, hurt = 2.0 } :: any
NPC.EYE_STUN = {} :: any
for _, w in { "weapon_stungun", "weapon_stungun_mp", "weapon_stungun_01", "weapon_taser", "weapon_pistol_stungun", "weapon_stun_gun" } do NPC.EYE_STUN[vise.joaat(w)] = true end
function NPC.eye_quiet(ped): boolean
	local w = nat(N.GET_SELECTED_WEAPON, ped)
	local sil = SLOW.gar_call("0x272EFAD142263DCA", "h->b", ped) == true
	local quiet = sil or NPC.EYE_STUN[w] == true
	if NPC.EYE.said ~= w then
		NPC.EYE.said = w
		log_(string.format("eyes: she shoots, weapon 0x%08X, silenced: %s, counts as %s", tonumber(w) or 0, tostring(sil), quiet and "quiet" or "loud"))
	end
	return quiet
end
-- The next three are adapted from Bank Heist Mod v1.1.5 by SIEMIPIER.
-- on the floor through her but not dead: he does not call anybody. Incapacitated or ragdoll. (IS_PED_IN_WRITHE, 0xD91829BF21492ADE, crashes inside the game, see NPC.evac_fallen.)
function NPC.eye_down(ped, L: any): boolean
	if not L.hit then
		L.hit = SLOW.gar_call("0xEEBC537984918413", "h,h,b,b->b", L.e, ped, true, true) == true or nil
		if not L.hit then return false end
	end
	return nat(N.INCAPACITATED, L.e) == true or NPC.falls(L.e)
end
function NPC.eye_dirty(): boolean
	local E = NPC.EYE
	return E.alarm ~= nil or E.count > 0 or next(E.dead) ~= nil or E.call ~= nil
end
-- she died, or is suddenly somewhere else: the people of the bank start over, nobody shoots on sight when she comes back
NPC.EYE_LAST = {} :: any
function NPC.eye_fell(ped, x: number, y: number): ()
	local F = NPC.EYE_LAST
	local far = F.x and (x - F.x) ^ 2 + (y - F.y) ^ 2 > 3600
	F.x, F.y = x, y
	if not F.down and not NPC.eye_dirty() then return end
	local ok, dead = pcall(vise.native.call, "ENTITY::IS_ENTITY_DEAD", "h->b", ped)
	if ok and dead == true then F.down = true return end
	if F.down or far then
		NPC.eye_reset(F.down and "she is back on her feet" or "she is somewhere else now")
		F.down = nil
	end
end
-- She walks into a part of the bank where she may not be: two notices of the game, the second one when the first has faded out. Again after ten seconds
-- outside; the second one only once per visit. Nothing while she is wanted or the alarm is on: she knows by then.
NPC.SIGN = { inside = false, out = 99.0, wait = nil, told = false } :: any
NPC.SIGN_GAP = 1.0
function NPC.eye_sign(free: boolean, loud: boolean, step: number): ()
	local G = NPC.SIGN
	if free then
		G.out += step
		G.wait = nil -- she is out again before the second one came
		if G.out > 10.0 then G.inside = false end
		return
	end
	G.out = 0.0
	if loud then
		G.inside, G.wait = true, nil
	elseif not G.inside then
		G.inside = true
		G.wait = not G.told and (tonumber(Notice.LIST.restricted.seconds) or 5.0) + NPC.SIGN_GAP or nil
		Notice.show("restricted")
	elseif G.wait then
		G.wait -= step
		if G.wait <= 0 then
			G.wait, G.told = nil, true
			Notice.show("restricted_witness")
		end
	end
end
function NPC.eye_tick(ped, x: number, y: number, z: number, dt: number): ()
	local E, P = NPC.EYE, NPC.CROWD
	if not P.react or not P.show then return end
	local first = NPC.load()[1]
	if not first then return end
	if dist(x, y, z, first.x, first.y, first.z) > CFG.leave_radius * 2 then
		if E.alarm or E.count > 0 or next(E.dead) ~= nil then NPC.eye_reset("she left the bank") end
		NPC.SIGN.inside, NPC.SIGN.told, NPC.SIGN.wait = false, false, nil
		return
	end
	if MAP.on or NPC.adj then return end
	if nat(N.SHOOTING, ped) == true then
		if E.shot <= 0 then E.quiet = NPC.eye_quiet(ped) end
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
	-- A GUN IN HER HAND alone sets off nothing (reported by the user): it only counts while the GAME has a witness who is about to report her, the same
	-- question as at the small banks (LAW::ARE_WITNESSES_ACTIVE). Shots, blasts, bodies and people who got hurt still count by themselves.
	local witness = nat(N.WITNESSES, ped) == true -- also when she puts it away: who is reporting her goes on
	E.nobody = if witness then 0.0 else (E.nobody or 0.0) + step -- seconds without one
	if armed and not witness and not E.gun_said then
		E.gun_said = true
		log_("eyes: she has a gun in her hand, the game has no witness: no alarm")
	elseif not armed then
		E.gun_said = nil
	end
	local free, kind = NPC.eye_zone(x, y, z)
	local seen = nil
	local hot = (tonumber(nat(N.GET_WANTED, ped)) or 0) > 0 or SLOW.BANG.loud ~= nil
	if E.alarm then -- stars seen since the alarm, and for how long they are gone again
		if (tonumber(nat(N.GET_WANTED, ped)) or 0) > 0 then E.starred, E.clear = true, 0.0 else E.clear = (E.clear or 0) + step end
	end
	if not SLOW.REST.closed then NPC.eye_sign(free, hot or E.alarm ~= nil, step) end
	local caller = E.call and P.live[E.call]
	if E.call and (not caller or E.dead[E.call] or not NPC.ok(caller.e)) then E.call = nil end
	for n, L in P.live do
		if not NPC.ok(L.e) or E.dead[n] then continue end
		local ex, ey, ez = nat(N.GET_ENTITY_COORDS, L.e, true)
		if type(ex) ~= "number" then continue end
		local ok, dead = pcall(vise.native.call, "ENTITY::IS_ENTITY_DEAD", "h->b", L.e)
		if ok and dead == true then
			E.dead[n] = { x = ex, y = ey, z = ez, e = L.e }
			L.busy, L.sit = true, nil
			Animation.free(L.e)
			LOGN.n = 0
			log_("eyes: " .. NPC.name(n) .. " is dead")
			if E.call == n then E.call = nil end
			for _, o in P.live do if o.fear and o.full and o.bad ~= "noise" then o.fear = o.full end end
			if E.who == n then E.who, E.grace, E.seen_t, E.away = nil, nil, 0.0, 0.0 end
			continue
		end
		if SLOW.gar_call("0x4BEC7117B045331C", "h,i32->b", L.e, 0) == true or NPC.eye_down(ped, L) then
			if E.call == n then E.call = nil end
			if not L.out then
				L.out = true
				for _, o in P.live do if o.fear and o.full and o.bad ~= "noise" then o.fear = o.full end end
			end
			continue
		end
		L.out = nil
		if L.sit and hot and NPC.EYE_GUARD[n.kind] then NPC.rise(n, L, "police or vault alarm") end
		if L.rise then
			L.rise -= step
			if L.rise <= 0 then
				L.rise = nil
				-- the clip should have blended out by now; if it did not, once more
				if nat(N.IS_PLAYING_ANIM, L.e, L.dh, L.ch, 3) == true then nat(N.CLEAR_TASKS_SOFT, L.e, false, false) end
				if not E.alarm then pcall(vise.native.call, "TASK::TASK_TURN_PED_TO_FACE_ENTITY", "h,h,i32,f32,f32,f32->", L.e, ped, 2000, 0.0, 0.0, 0.0) end
			end
		end
		if E.alarm then
			if not L.busy then NPC.eye_order(ped, n, L)
			elseif NPC.EYE_GUARD[n.kind] then
				if shot and not E.quiet then E.last = { x = x, y = y, z = z } end -- loud shots give her away
				if not L.mode then NPC.eye_order(ped, n, L) else NPC.eye_hunt(ped, n, L, x, y, z, ex, ey, ez, step, free) end
			end
			continue
		end
		local guard = NPC.EYE_GUARD[n.kind] == true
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
			if armed and witness then bad, line = "gun", "Someone saw your gun"
			elseif not free and (guard or n.kind == "office") and (seen == nil or guard) then seen = n end
			if guard and not free and L.sit then NPC.rise(n, L, "sees her") end
		end
		if not bad then
			for _, b in E.dead do
				if NPC.ok(b.e) and sees(b.x, b.y, ez, 12.0, b.e) and math.abs(b.z - ez) < 2.3 then bad, line = "body", "A body was found" break end
			end
		end
		if bad then
			if not L.fear then
				L.fear = (NPC.EYE_TIME[bad] or 2.0) + (guard and 0.0 or 1.0)
				L.full = L.fear
				LOGN.n = 0
				log_(string.format("eyes: %s noticed (%s), alarm in %.1f s if nobody stops him", NPC.name(n), bad, L.fear))
				if guard then NPC.rise(n, L, "noticed: " .. bad) end
				-- Standing guards are left alone here: the game's own security behaviour (scenario + its hit reactions) handles a punch.
				-- Clearing their tasks made a punched guard drop and snap straight back up.
				if not E.call then
					E.call = n
					NPC.eye_say(n, bad == "gun")
				end
			end
			if not L.busy and not guard then
				L.busy = true
				if not L.sit then Animation.act(L.e, { wait = 0.9, order = function(e: any) SLOW.gar_call("0x865806EF0D154CE6", "h,i32,h,i32,i32->", e, 4000, ped, 0, 0) end }) end
			end
			L.bad, L.line = bad, line
		end
		if L.fear and L.bad == "gun" and E.nobody > 2.0 then -- the game's witness is gone (stopped, or he let it be): nobody calls because of the gun
			log_("eyes: " .. NPC.name(n) .. " lets it be, the game has no witness any more")
			L.fear, L.full, L.bad, L.line = nil, nil, nil, nil
			if E.call == n then E.call = nil end
			if not guard and L.busy then
				L.busy, L.go, L.off = nil, nil, nil
				if not (P.walk and n.route and #n.route > 0) and not n.chair then NPC.back(n, L) end
			end
		end
		if L.fear and L.bad == "noise" then L.fear -= step
		elseif L.fear then
			if not E.call then
				E.call = n
				L.fear = L.full
				log_(string.format("eyes: %s calls it in now, %.1f s", NPC.name(n), L.fear))
			end
			if E.call == n and (L.bad ~= "gun" or witness) then L.fear -= step end
		end
		if L.fear and L.fear <= 0 then NPC.eye_alarm(ped, L.bad, L.line, n) return end
	end
	if E.alarm or E.call then return end
	if not E.who then NPC.talk(ped, x, y, z) end
	if seen and not E.who then
		E.seen_t += step
		if E.seen_t < 0.45 then return end
		E.count += 1
		E.who, E.away = seen, 0.0
		local guard = NPC.EYE_GUARD[seen.kind] == true
		E.grace = (({ 9.0, 7.0, 5.0 })[E.count] or 4.0) + (guard and 0.0 or 5.0)
		if SLOW.CODE.on or SLOW.WIRE.on or SLOW.MIR.on then E.grace = math.min(E.grace, 3.0) end
		local L = P.live[seen]
		if L then
			if not guard then
				L.busy, L.go, L.off = true, nil, nil
				if not L.sit then
					Animation.act(L.e, { wait = 1.5, order = function(e: any)
						pcall(vise.native.call, "TASK::TASK_TURN_PED_TO_FACE_ENTITY", "h,h,i32,f32,f32,f32->", e, ped, -1, 0.0, 0.0, 0.0)
					end })
				end
			end
		end
		NPC.eye_say(seen, E.count > 1)
		NPC.SIGN.wait = nil -- she finds out right now what the second notice says
		Notice.show("seen")
		LOGN.n = 0
		log_(string.format("eyes: %s warns her (%s), warning %d, %.1f s", NPC.name(seen), kind, E.count, E.grace))
	elseif E.who then
		if free then
			E.away += step
			if E.away > 2.0 then log_("eyes: she left in time") NPC.eye_back() end
		elseif seen then
			E.away = 0.0
			E.grace -= step
			if E.grace <= 0 then NPC.eye_alarm(ped, "trespassing in: " .. kind, "You did not leave", E.who) end
		else
			E.away += step * 0.25
			if E.away > 2.5 then log_("eyes: lost sight of her") NPC.eye_back() end
		end
	else E.seen_t = math.max(0, E.seen_t - step) end
end
function NPC.tick(ped, x: number, y: number, z: number, dt: number): ()
	local P = NPC.CROWD
	local list = NPC.load()
	if MAP.on and MAP.page == "npc" or NPC.adj then
		local n = NPC.adj and NPC.adj.n or NPC.near(ped, 6.0)
		if n then SLOW.gar_call("0xF206D80B2D261FB3", "v3,i32,i32,i32,f32,f32->", n.x, n.y, n.z + 1.15, 90, 190, 255, 1.2, 3.0) end
		local w = P.cur
		if w and w.route then
			for _, q in w.route do SLOW.gar_call("0xF206D80B2D261FB3", "v3,i32,i32,i32,f32,f32->", q.x, q.y, q.z - 0.7, 255, 190, 60, 1.0, 1.6) end
		end
	end
	if not P.show then return end
	if SLOW.REST.closed then
		for n in table.clone(P.live) do NPC.drop(n) end
		return
	end
	if P.walk then
		for n, L in P.live do if n.route and #n.route > 0 and not n.chair and not L.busy and NPC.ok(L.e) and NPC.adj == nil then NPC.walk(n, L, dt) end end
	end
	P.t -= 1
	if P.t > 0 or NPC.adj then return end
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
		if L and L.e and not NPC.ok(L.e) then L.e, L.i, L.go, L.off = nil, nil, nil, nil end
		if L and L.sit and L.e and nat(N.IS_PLAYING_ANIM, L.e, L.dh, L.ch, 3) ~= true and (L.again or 0) < 20 then
			L.again = (L.again or 0) + 1
			NPC.sit_again(n, L)
		end
		if d > 65.0 or rank[n] > 46 then
			if L then NPC.drop(n) end
		elseif d < 45.0 and rank[n] <= 40 and not full and not (L and L.e) and not NPC.EYE.dead[n] and NPC.eye_may(n, d) and (L == nil or L.try < 3) and (math.abs(z - n.z) > 1.8 or math.sqrt((x - n.x) ^ 2 + (y - n.y) ^ 2) > (n.chair and 0.5 or 1.1)) then
			NPC.spawn(ped, n)
			return
		end
	end
end
end

return NPC
