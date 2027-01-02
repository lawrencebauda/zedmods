--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]]
local Core = require("ZED_Core/ZED_Core")

local Props = require("ZED_Core/ZED_Props")
local Notice = require("ZED_Core/ZED_Notice")
local Animation = require("ZED_Core/ZED_Animation")
local DeathSquad = require("ZED_Core/ZED_DeathSquad")
local Hud = require("ZED_Core/ZED_Hud")
local Input = require("ZED_Core/ZED_Input")
local NpcDirector = require("npc_director")
local CFG, N, nat, dist, player = Core.CFG, Core.N, Core.nat, Core.dist, Core.player
local SLOW, S, VAULTS = Core.SLOW, Core.S, Core.VAULTS
local NPC = {} :: any

function NPC.ok(e: any): boolean
	return e ~= nil and vise.native.handle_valid(e) and nat(N.ENTITY_EXISTS, e) == true
end
local function dead(e: any): any
	local ok, yes = pcall(vise.native.call, "ENTITY::IS_ENTITY_DEAD", "h->b", e)
	return if ok then yes == true else nil
end
function NPC.alive(e: any): boolean return type(e) == "string" and NPC.ok(e) and dead(e) == false end

function NPC.knocked(e: any): boolean
	local ok, health = pcall(vise.native.call, "ENTITY::GET_ENTITY_HEALTH", "h->i32", e)
	return ok and type(health) == "number" and health > 0 and health <= 10
end
function NPC.down(e: any): boolean return NPC.ok(e) and (dead(e) == true or nat(N.INCAPACITATED, e) == true or NPC.knocked(e)) end

NPC.HEROES = {} :: { [string]: string }
for model, name in { ["0xFBF1DAE41545B75D"] = "Jason", ["0xB7431D4F0C0A634F"] = "Jason", ["0x6B13B6B43F959856"] = "Lucia", ["0xA6B910D64A400959"] = "Lucia" } do NPC.HEROES[Core.model_key(model)] = name end
function NPC.hero(e: any): string?
	local model = nat(N.GET_ENTITY_MODEL, e)
	return model ~= nil and NPC.HEROES[Core.model_key(model)] or nil
end
function NPC.falls(e: any): boolean return nat({ "0xA7E3A4AAB81B1688", "h->b" }, e) == true end

function NPC.fell(G: any): () G.fell, G.fell_told, G.lies, G.runs = true, nil, nil, 0 end
function NPC.wounded(e: any, G: any, her: any): boolean
	if NPC.falls(e) or nat(N.INCAPACITATED, e) == true then
		NPC.fell(G)
		return true
	end
	if not G.fell then return false end
	local ok, on = pcall(vise.native.call, "PED::IS_PED_IN_COMBAT", "h,h->b", e, her)
	local speed = tonumber(nat(SLOW.N_GET_ENTITY_SPEED, e)) or 0.0
	G.runs = speed > 0.9 and (G.runs or 0) + 1 or 0
	if ok and on == true and speed > 0.9 or G.runs >= 3 then
		G.fell, G.lies = nil, nil
		return false
	end

	if NPC.fleeing(e) or G.lies then G.lies = true return true end
	if G.fell_told and (G.wait_t or 0.0) <= 0.5 and not (ok and on == true) then G.lies = true return true end
	return false
end
function NPC.in_scenario(e: any): boolean return nat({ "0x7F07AEBCA854B5CF", "h,b->b" }, e, false) == true end
function NPC.fleeing(e: any): boolean return nat({ "PED::IS_PED_FLEEING", "h->b" }, e) == true end

function NPC.let_go(e: any): () nat(N.CLEAR_TASKS_SOFT, e, false, false) end
function NPC.go(e: any, x: number, y: number, z: number, pace: number): boolean
	return (pcall(vise.native.call, "0x8705C177A43BB734", "h,v3,f32,h,b,u32,f32->", e, x, y, z, pace, string.rep("\0", 16), false, 0, -1.0))
end

function NPC.sees(e: any, her: any, up: number?): boolean
	local ex, ey, ez = nat(N.GET_ENTITY_COORDS, e, true)
	local x, y, z = nat(N.GET_ENTITY_COORDS, her, true)
	if type(ex) ~= "number" or type(x) ~= "number" or math.abs(z - ez) > (up or 3.0) then return false end
	local dx, dy = x - ex, y - ey
	local d, h = math.sqrt(dx * dx + dy * dy), tonumber(nat(N.GET_ENTITY_HEADING, e)) or 0.0
	if d > 3.0 and (dx * -math.sin(h) + dy * math.cos(h)) / d < 0.3 then return false end
	local ok, clear = pcall(vise.native.call, "ENTITY::HAS_ENTITY_CLEAR_LOS_TO_ENTITY", "h,h,b,b->b", e, her, true, true)
	return ok and clear == true
end

NPC.BRAVE_ON = { 7, 17, 43, 48 }
NPC.BRAVE_OFF = { 8, 15, 90, 145, 161 }
function NPC.brave(e: any): ()
	for _, a in NPC.BRAVE_ON do pcall(vise.native.call, "PED::SET_PED_COMBAT_ATTRIBUTES", "h,i32,b->", e, a, true) end
	for _, a in NPC.BRAVE_OFF do pcall(vise.native.call, "PED::SET_PED_COMBAT_ATTRIBUTES", "h,i32,b->", e, a, false) end
	pcall(vise.native.call, "PED::SET_COMBAT_FLOAT", "h,i32,f32->", e, 8, 0.0)
	pcall(vise.native.call, "PED::SET_PED_COMBAT_MOVEMENT", "h,i32->", e, 2)
end

function NPC.guard_gun(G: any, name: string): ()
	local out = buffer.create(8)
	local ok, got = pcall(vise.native.call, "WEAPON::GET_CURRENT_PED_WEAPON", "h,buf,i32,b->b", G.e, out, 0, true)
	local w = ok and got ~= nil and buffer.readu32(out, 0) or 1
	if w ~= 0 and w ~= 0xA2719263 and w ~= 0x5595784F then
		if G.holds ~= w then
			G.holds = w
			G.holds_n = (G.holds_n or 0) + 1
			
		end
		G.bare = 0.0
		return
	end
	G.bare = (G.bare or 0.0) + 0.3
	if G.bare < 1.0 then return end
	G.bare = -0.6
	local gun = tonumber(CFG.zone_cop_weapon_hash) or 0x29EB8AE0
	local okh, has = pcall(vise.native.call, "WEAPON::HAS_PED_GOT_WEAPON", "h,u32,i32,b->b", G.e, gun, 0, false)
	if okh and has == true then
		pcall(vise.native.call, "WEAPON::SET_CURRENT_PED_WEAPON", "h,u32,b,i32,b,b,i32->", G.e, gun, true, 0, false, false, 0)
	elseif (G.given or 0) < 3 then
		G.given = (G.given or 0) + 1
		local okg, took = pcall(vise.native.call, "VISE::_GIVE_ITEM_TO_PED", "h,u32,i32->i32", G.e, gun, 1)
		pcall(vise.native.call, "WEAPON::_SET_PED_INFINITE_AMMO_ALL", "h,b->", G.e, true)
		
	end
end

NPC.GUARD = {} :: any
function NPC.guard_hunt(ped: any, G: any, K: any, x: number, y: number, z: number, ex: number, ey: number, ez: number): ()
	local R = NPC.GUARD
	if NPC.wounded(G.e, G, ped) then
		if G.lies and not G.lies_said then
			G.lies_said = true
			
		end
		G.wait_t = math.max(0.0, (G.wait_t or 0.0) - 0.3)
		return
	end
	if K.calm and K.blind then
		if G.mode ~= "post" then
			
			pcall(vise.native.call, "PED::SET_PED_KEEP_TASK", "h,b->", G.e, false)
			if G.firm then
				G.firm = nil
				pcall(vise.native.call, "PED::SET_BLOCKING_OF_NON_TEMPORARY_EVENTS", "h,b->", G.e, false)
			end
			G.mode, G.way = "post", 0.0
			if dist(ex, ey, ez, K.home.x, K.home.y, K.home.z) > 2.0 then NPC.go(G.e, K.home.x, K.home.y, K.home.z, 1.0) end
		end
		G.way = (G.way or 0) + 0.3
		return
	end
	if not G.nature then
		G.nature = true
		NPC.brave(G.e)
	end
	local ok, on = pcall(vise.native.call, "PED::IS_PED_IN_COMBAT", "h,h->b", G.e, ped)
	local fights = ok and on == true
	if not fights then
		local okm, m = pcall(vise.native.call, "PED::IS_PED_IN_MELEE_COMBAT", "h->b", G.e)
		fights = okm and m == true
	end
	NPC.guard_gun(G, K.name)
	G.wait_t = math.max(0.0, (G.wait_t or 0.0) - 0.3)
	local sees = not K.blind and dist(ex, ey, ez, x, y, z) < (tonumber(R.guard_sight_range) or 45.0) and NPC.sees(G.e, ped)
	if sees then G.last = { x = x, y = y, z = z } end
	if fights then
		G.mode, G.lost = "engaged", 0.0
		return
	end
	if sees then
		if G.wait_t > 0.0 then return end
		G.wait_t = (G.told_n or 0) < 3 and 6.0 or 12.0
		pcall(vise.native.call, "PED::SET_PED_ALERTNESS", "h,i32->", G.e, 3)
		pcall(vise.native.call, "PED::SET_PED_KEEP_TASK", "h,b->", G.e, true)

		local fled = NPC.fleeing(G.e)
		if fled then
			G.firm = true
			NPC.let_go(G.e)
			NPC.brave(G.e)
			pcall(vise.native.call, "PED::SET_BLOCKING_OF_NON_TEMPORARY_EVENTS", "h,b->", G.e, true)
		end
		local okc, why = pcall(vise.native.call, "TASK::TASK_COMBAT_PED", "h,h,u32,i32,i32,i32->", G.e, ped, 0, 16, 0, 0)
		G.told_n = (G.told_n or 0) + 1
		if G.fell then G.fell_told = true end
		
		G.mode, G.lost = "engaged", 0.0
		return
	end
	if G.mode == "engaged" then
		G.lost = (G.lost or 0) + 0.3
		if G.lost < (tonumber(R.guard_lost_seconds) or 12.0) then return end
	end
	if G.mode ~= "looks" and G.last then
		G.mode = "looks"
		local oki, why = pcall(vise.native.call, "0xF2D80404A37AEBAB", "h,v3,i32,i32->", G.e, G.last.x, G.last.y, G.last.z, 0, 0)
		
	end
end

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

local function evac_is_exempt(ped: string): boolean
	if ped == NPC.RENZU.ped then return true end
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

NPC.DUCK = 0.35
local function evac_flee(ped: string, duck: boolean?): ()
	if duck then
		pcall(vise.native.call, "TASK::TASK_COWER", "h,i32,h,i32->", ped, -1, SLOW.ped, 0)
		return
	end
	pcall(vise.native.call, "PED::SET_BLOCKING_OF_NON_TEMPORARY_EVENTS", "h,b->", ped, false)
	pcall(NpcDirector.set_flee_from_player, ped, SLOW.ped, 0)
end

local function evac_begin(ped: string, state: any): ()
	pcall(vise.native.call, "PED::SET_BLOCKING_OF_NON_TEMPORARY_EVENTS", "h,b->", ped, false)
	if NPC.in_scenario(ped) then
		NPC.let_go(ped)
		state.leaving = 0.0
	else
		evac_flee(ped, state.duck)
	end
end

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

NPC.guards = {} :: { [string]: any }
NPC.guards_t, NPC.guards_clear = 0.0, 0.0
local function evac_alert_guard(bank_index: number, v: any, guard: string): ()
	if NPC.guards[guard] then return end
	local x, y, z = nat(N.GET_ENTITY_COORDS, guard, true)
	if type(x) ~= "number" then return end
	pcall(vise.native.call, "PED::SET_BLOCKING_OF_NON_TEMPORARY_EVENTS", "h,b->", guard, false)
	if NPC.in_scenario(guard) then NPC.let_go(guard) end
	local h = tonumber(nat(N.GET_ENTITY_HEADING, guard)) or 0.0
	local n = 1
	for _ in pairs(NPC.guards) do n += 1 end
	NPC.guards[guard] = { e = guard, bank = bank_index, home = { x = x, y = y, z = z, h = h }, name = "guard " .. n .. " of bank " .. bank_index, look = 0.3,
		last = v.door and { x = v.door.x, y = v.door.y, z = v.door.z } or nil }
	
end
function NPC.guards_tick(ped: any, x: number, y: number, z: number, stars: number, dt: number): ()
	if next(NPC.guards) == nil then
		NPC.guards_clear = 0.0
		return
	end
	NPC.guards_clear = if stars > 0 then 0.0 else NPC.guards_clear + dt
	NPC.guards_t += dt
	if NPC.guards_t < 0.3 then return end
	NPC.guards_t = 0.0
	for guard, G in pairs(NPC.guards) do
		local v = VAULTS[G.bank]
		if not v or not NPC.alive(guard) then
			NPC.guards[guard] = nil
			continue
		end
		if NPC.falls(guard) or NPC.down(guard) then NPC.fell(G) continue end
		local ex, ey, ez = nat(N.GET_ENTITY_COORDS, guard, true)
		if type(ex) ~= "number" then continue end
		local Z = SLOW.heist.zones[G.bank]
		local red = Z ~= nil and not Z.retreating
		local near = red and (x - Z.x) ^ 2 + (y - Z.y) ^ 2 <= Z.r * Z.r or SLOW.in_bank(v, x, y, z)
		local calm = not red and NPC.guards_clear >= (tonumber(NPC.GUARD.guard_calm_seconds) or 8.0)

		NPC.guard_hunt(ped, G, { name = G.name, home = G.home, calm = calm, blind = calm or not near and stars == 0 }, x, y, z, ex, ey, ez)
		if calm and G.mode == "post" and (dist(ex, ey, ez, G.home.x, G.home.y, G.home.z) <= 2.0 or G.way > 45.0) then
			NPC.guards[guard] = nil
			pcall(vise.native.call, "PED::SET_PED_KEEP_TASK", "h,b->", guard, false)
			Animation.act(guard, { settle = true, scenario = "stand_guard_unarmed", spot = G.way <= 45.0 and G.home or nil })
			
		end
	end
end

local function evac_add_candidate(bank_index: number, v: any, ped: string): ()
	local E = NPC.evac[bank_index]
	if not E or E.peds[ped] or not NPC.alive(ped) then return end
	local px, py, pz = nat(N.GET_ENTITY_COORDS, ped, true)
	if type(px) ~= "number" then return end

	if ped == player() then return end
	local model = nat(N.GET_ENTITY_MODEL, ped)
	if DeathSquad.is_ours(model) then return end
	local hero = NPC.hero(ped)
	if hero then
		if not E.hero then
			E.hero = true
			
		end
		return
	end

	local _, _, bank_z = SLOW.center(v, "bank")
	if type(pz) == "number" and pz > bank_z + 12.0 then return end
	local ZP = SLOW.heist and SLOW.heist.zones and SLOW.heist.zones[bank_index]
	if ZP and ZP.cops then
		for _, cop in ipairs(ZP.cops) do if cop == ped then return end end
	end
	local teller = evac_is_teller(ped)
	local inside = SLOW.in_bank(v, px, py, pz) or evac_inside_active_zone(bank_index, px, py)
	if not inside and teller then

		local cx, cy = SLOW.center(v, "bank")
		inside = (px - cx) ^ 2 + (py - cy) ^ 2 <= 30.0 * 30.0
	end

	
	if not inside then return end
	if evac_on_floor(ped) then return end
	if evac_is_exempt(ped) then evac_alert_guard(bank_index, v, ped) return end
	if CFG.civilian_evacuation ~= true or E.count >= (CFG.civilian_evacuation_max_peds or 64) then return end
	local state = { check = 0.0, teller = teller, duck = teller and math.random() < NPC.DUCK }
	
	evac_begin(ped, state)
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

	local max_peds = math.min(64, math.max(1, CFG.civilian_evacuation_max_peds or 64))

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

	if not E.scan_points then
		local cx, cy, cz = SLOW.center(v, "bank")
		local points = { { x = cx, y = cy, z = cz } }
		if v.area then
			for _, point in ipairs(v.area) do
				table.insert(points, { x = point.x, y = point.y, z = point.z })
			end
		end
		table.insert(points, { x = v.door.x, y = v.door.y, z = v.door.z })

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

	for _ = 1, (E.scan_left or 0) > 0 and 8 or 3 do
		local index = math.max(1, math.min(#points, E.scan_index or 1))
		local point = points[index]
		E.scan_index = (index % #points) + 1
		evac_scan_seed(bank_index, v, point.x, point.y, point.z, point.r)
	end
end

function NPC.evacuate(bank_index: number): ()
	if NPC.evac[bank_index] then return end
	if not VAULTS[bank_index] then return end
	NPC.evac[bank_index] = {
		peds = {},
		count = 0,
		scan_left = math.max(0.0, CFG.civilian_evacuation_scan_seconds or 8.0),
		scan_accum = 0.0,
		scan_turn = false,
		zone_scan_index = 1,
	}
	
	evac_scan_bank(bank_index)
end

function NPC.evac_scan_pool(bank_index: number): boolean
	if NPC.evac_pool_ok == false then return false end
	local v = VAULTS[bank_index]
	local E = NPC.evac[bank_index]
	if not v or not E then return false end
	local ok_count, count = pcall(vise.native.call, "VISE::_POOL_SNAPSHOT", "i32->i32", 0)
	if not ok_count or type(count) ~= "number" then
		NPC.evac_pool_ok = false
		
		return false
	end
	count = math.floor(count)
	if count <= 0 then return true end
	if NPC.evac_pool_ok == nil then
		NPC.evac_pool_ok = true
		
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
	local step = math.max(0.0, dt or 0.0)
	for bank_index, E in pairs(NPC.evac) do
		local v = VAULTS[bank_index]
		if not v then
			NPC.evac[bank_index] = nil
		else
			local Z = SLOW.heist and SLOW.heist.zones and SLOW.heist.zones[bank_index]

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
					for _ in pairs(NPC.guards) do guards += 1 end
					
				end
				if NPC.evac_scan_pool(bank_index) then

				elseif redzone_active then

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
						state.still = 0.0
					elseif state.leaving then

						state.leaving += elapsed
						if not NPC.in_scenario(ped) or state.leaving >= 5.0 then
							state.leaving = nil
							evac_flee(ped, state.duck)
						end
					else
						local px, py, pz = nat(N.GET_ENTITY_COORDS, ped, true)
						if type(px) == "number" then
							local cx, cy = SLOW.center(v, "bank")
							local inside = SLOW.in_bank(v, px, py, pz) or evac_inside_active_zone(bank_index, px, py)
								or state.teller and (px - cx) ^ 2 + (py - cy) ^ 2 <= 30.0 * 30.0
							if state.duck then

							elseif evac_customer(ped, state, v, inside, elapsed) then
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

NPC.witness = nil :: any

local NEAR = 60.0
local MOST = 96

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
	local cx, cy = W.x, W.y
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
			if type(px) == "number" and (px - cx) ^ 2 + (py - cy) ^ 2 <= NEAR * NEAR and not NPC.down(p) and not NPC.hero(p) then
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

function NPC.case_new(x: number, y: number, stars: number): any
	return { x = x, y = y, stars = stars, people = {}, n = 0, at = 0, left = 1, wait = 0.0, gone = 0.0 }
end
function NPC.case_tick(W: any, ped: any, seen: boolean, stars: number, dt: number): string
	if stars > W.stars then return "through" end
	if seen then
		W.gone = 0.0
		look_around(W, ped, dt)
		return "seen"
	end
	W.gone += dt
	W.down = stopped(W)
	if W.down > 0 then
		if stars == 0 then SLOW.clean_crimes(ped, "the witness is out of action") end
		return "stopped"
	end
	return if W.gone >= 5.0 then "nobody" else "waits"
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
		if not at or SLOW.to(VAULTS[vi], "leave", at.x, at.y, at.z) > Core.CFG.leave_radius then return false end
		local cx, cy = SLOW.center(VAULTS[vi], "bank")
		W = NPC.case_new(cx, cy, stars)
		W.vi = vi
		NPC.witness = W
		
	end
	local what = NPC.case_tick(W, ped, seen, stars, dt)
	if what == "through" then

		W.reported = true
		T.fires[vi] = T.fires[vi] or 1.2
		
	elseif what == "stopped" then
		NPC.witness = nil
		S.reported = false
		
		return false
	elseif what == "nobody" then
		NPC.witness = nil
		
		return false
	end
	return true
end

function NPC.big_one(E: any): ()

local CFG = E.CFG
local LOGN = E.LOGN

local N = E.N
local SLOW = E.SLOW
local anim_params = E.anim_params
local dist = E.dist

local nat = E.nat
NPC.GUARD = CFG

function NPC.nearest(x: number, y: number, z: number): (string, number)
	local best, bd = "nobody", 99.0
	for n, L in NPC.CROWD.live do
		if not NPC.ok(L.e) then continue end
		local ex, ey, ez = nat(N.GET_ENTITY_COORDS, L.e, true)
		if type(ex) == "number" and math.abs(ez - z) < 2.0 then
			local d = math.sqrt((x - ex) ^ 2 + (y - ey) ^ 2)
			if d < bd then best, bd = NPC.name(n), d end
		end
	end
	return best, bd
end

NPC.CROWD = { live = {}, t = 0, show = true } :: any
NPC.TYPES = {
	guard = { "Guard", { "s_m_x_aa_securityguardbank_00", "s_f_x_aa_securityguardbank_00", "s_m_x_aa_securityguard_00", "s_f_x_aa_securityguard_00",
		"s_m_x_aa_privatesecurityhighend_00" }, "stand_guard_unarmed" },
	patrol = { "Walking guard", { "s_m_x_aa_securityguardbank_00", "s_f_x_aa_securityguardbank_00", "s_m_x_aa_securityguard_00", "s_f_x_aa_securityguard_00",
		"s_m_x_aa_privatesecurityhighend_00" }, "stand_guard_unarmed" },
	teller = { "Bank teller", { "s_f_x_aa_banktellerhigh_00", "s_m_x_aa_banktellerhigh_00", "s_f_x_aa_banktellermid_00", "s_m_x_aa_banktellermid_00",
		"s_f_x_aa_banktellerlow_00", "s_m_x_aa_banktellerlow_00" }, "stand_wait" },
	office = { "Office worker", { "s_f_x_aa_officeworkermid_00", "s_m_x_aa_officeworkermid_00", "a_f_m_aa_corporate_formal_mixed_high_00",
		"a_m_m_aa_corporate_formal_mixed_high_00", "s_f_x_aa_officeworkercasual_00", "s_m_x_aa_officeworkercasual_00", "s_f_x_aa_cleaner_00" }, "stand_wait" },
	customer = { "Customer", { "a_f_x_aa_daywearelegant_mixed_mixed_high_00", "a_m_x_aa_daywearelegant_mixed_mixed_high_00", "a_f_x_aa_genpop_casual_mixed_mid_00",
		"a_m_x_aa_genpop_casual_mixed_mid_00", "a_f_x_aa_shopping_mixed_mixed_high_00", "a_m_x_aa_shopping_mixed_mixed_high_00",
		"a_m_x_aa_tourist_mixed_mixed_mid_00" }, "stand_wait" },
	swat = { "SWAT", { "s_m_x_aa_armoredswat_00", "s_m_x_aa_lightarmoredswat_00" }, "stand_guard_rifle" },
} :: any

NPC.SAVED = {
	renzu = { name = "Renzu", model = "cs_tal_sk", key = "0xB946CB1AE368E75F", wear = {
		{ slot = "haircolor", item = 0x416ACA84, name = "Ash Blonde (#2)" },
		{ slot = "beardcolor", item = 0x922B201D, name = "Intense Jet Black (#2), facial hair" },
		{ slot = "hair", item = 0x963F2722, name = "Flowing Off-Center Part" },
		{ slot = "shades", item = 0x65271A3D, name = "Rectangle Aviators (Black & Brown)" },
		{ slot = "pants", item = 0xF1C72AB8, name = "Relaxed Pressed Crease Pants (Black #2)" },
		{ slot = "hoodies", item = 0xE063E588, name = "Heat Pullover Hoodie (Light Gray Heather Melange)" },
		{ slot = "shoes", item = 0xB6DBB704, name = "Sessanta Nove High Tops (Gray Patterned)" },
		{ slot = "hats", item = 0x422F937E, name = "VC Stylized Cap (White & Blue)" },
		{ slot = "0x2F4A4518", item = 0xEDEC524E, name = "piece, not removable", own = true },
		{ slot = "0x4B4F3E06", item = 0xE19C2C7E, name = "piece, not removable", own = true },
	}, off = { "gloves", 0x3D087751, "watches" },

	car = { model = "thrax", key = "0x98616824B640027A", plate = "BOB  RU", kit = 0xAB03AD79, trunk = "front",

		presets = { 0xFE87BF74, 0x8DF61C55, 0x46D282BF, 0xA9F344B2, 0xF030C1EE, 0x01EB6563, 0xB9880468, 0x632A1649, 0x75E93BC7, 0x87BEDF72, 0x98470086 }, parts = {
		{ 0x90C4FF07, 0x93184C07, "Tires: Tyre Race 1" },
		{ 0xBF7DCC43, 0xB8F23806, "Bulletproof glass" },
		{ 0x5FBD8E4D, 0x9AF48061, "Rims: SOB Deep Multispokes" },
		{ 0xACE68306, 0xFCCB5EA3, "Sheen of paint 1" },
		{ 0x7F520968, 0x7256CBC1, "Sheen of paint 2" },
		{ 0x05271C29, 0xC034E258, "Sheen of paint 3" },
		{ 0x68DBE4F2, 0xD8882D17, "Sheen of paint 4" },
		{ 0x32A87BF6, 0xBADDC54B, "Colour of the interior" },
		{ 0x1324C9DA, 0x05F7B77F, "Engine" },
		{ 0x03BC4FB4, 0x20D4DD0A, "Transmission" },
		{ 0xE6DE018F, 0x5AAC579B, "Suspension" },
		{ 0xCF237743, 0x587B20F4, "Nitrous / Boost" },
		{ 0xFB1F80FF, 0x7D4602ED, "Engine Tune" },
		{ 0xDA2AA669, 0x03B0DBD7, "Induction" },
		{ 0x39D5E253, 0xABF42764, "Rim Size" },
		{ 0xAFF34718, 0x8436FB70, "Wheel Width" },
		{ 0xF75A745A, 0x75DACCA4, "Camber (Front)" },
		{ 0x96C92330, 0xB7A12501, "Camber (Rear)" },
		{ 0x7C20A488, 0x33224FEE, "Track Width (Rear)" },
		{ 0x3DB98196, 0x3D7C5D6D, "Rim Offset (Rear)" },
		{ 0x17937B6A, 0x2A442D77, "Tire Sidewall" },
		{ 0x892F1B11, 0x7C226A9E, "Tire Tread" },
		{ 0x40665BB5, 0x899A9B73, "Tire Grip" },
		{ 0x1E262ED5, 0x19EDC355, "Tire Lettering" },
		{ 0x07BE9004, 0x6ECB0F56, "Center Caps" },
		{ 0x814A6407, 0x752077DC, "Brake Discs" },
		{ 0xE2F7859B, 0xE60939AE, "Calipers" },
		{ 0xDDB76582, 0xC613411D, "Caliper Stickers" },
		{ 0xFDB508CB, 0x7EDEED60, "Primary Paint" },
		{ 0x96853611, 0xF4C66348, "Secondary Paint" },
		{ 0x5A3D8325, 0x5ABD7FEF, "Pearlescent / Third Paint" },
		{ 0xE2A9482F, 0xB6831B62, "Fourth Paint" },
		{ 0x805D8F10, 0xB96B3FAB, "Livery / Wrap" },
		{ 0x46268FEE, 0x6DAA28BF, "Livery Layer 2" },
		{ 0xFA976E8F, 0x70E4D4CF, "Partner Tags" },
		{ 0x659DA09B, 0xC248C010, "Hood" },
		{ 0x2A1B3FE0, 0xAC33F140, "Exhaust Flames" },
		{ 0x1EAD7C99, 0x23EC9125, "Headlight Tint" },
		{ 0x75139CD6, 0x3D6B5B2B, "Window Tint (Front)" },
		{ 0x1466F110, 0x951D9C0C, "Windscreen Tint" },
		{ 0x312AAB15, 0xDE6C6DB6, "Window Tint (Rear)" },
		{ 0x40C38113, 0x83F17461, "Rear Windscreen Tint" },
		{ 0xA008B82C, 0x19F49B7B, "Window Tint 1" },
		{ 0x8ECA95B0, 0x876F6D18, "Window Tint 2" },
		{ 0xA6C3459D, 0x01477E15, "Window Tint 3" },
		{ 0x6E24E5B7, 0x960BAE2B, "Radio" },
		{ 0x75939B79, 0xF3228B66, "Wear" },
		{ 0x5F826643, 0xB2C8126D, "Wear Lock" },
	} } },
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

local FADED = { "0x20D007B80AB8D37F", "->b" }
local function wall(ped: any, ax: number, ay: number, az: number, bx: number, by: number, bz: number, glass: boolean): boolean?
	local probe = nat(N.LOS_PROBE, ax, ay, az, bx, by, bz, 1, ped, glass and 4 or 7)
	if type(probe) ~= "number" or probe == 0 then return nil end
	local hit, hp, hn, he = buffer.create(64), buffer.create(64), buffer.create(64), buffer.create(16)
	nat(N.SHAPE_RESULT, probe, hit, hp, hn, he, false)
	return buffer.readi32(hit, 0) ~= 0
end
function NPC.shown(ped: any, x: number, y: number, z: number): boolean
	if CFG.people_hidden == false or nat(FADED) == true then return false end
	if not DeathSquad.in_view(x, y, z, 1.2) then return false end
	local cx, cy, cz = nat(N.CAM_COORD)
	if type(cx) ~= "number" then return false end
	local glass = dist(cx, cy, cz, x, y, z) > 45.0
	for _, up in { 0.7, -0.6 } do
		if wall(ped, cx, cy, cz, x, y, z + up, glass) ~= true then return true end
	end
	return false
end
function NPC.drop(n: any): ()
	local L = NPC.CROWD.live[n]
	NPC.CROWD.live[n] = nil
	if L then Animation.free(L.e) SLOW.kill(L.e, true) end
end

function NPC.back(n: any, L: any): ()
	local act = n.act or NPC.TYPES[n.kind][3]
	Animation.act(L.e, { spot = { x = n.x, y = n.y, z = n.z, h = n.h }, scenario = act ~= "still" and act or nil,
		order = act == "still" and function(e: any) SLOW.gar_call("0x126CE6A66E641EC1", "h,i32->", e, -1) end or nil })
end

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
	Props.hold(L.e, false)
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
	if nat(N.ANIM_DICT_LOADED, dh) ~= true then  return end
	L.dh, L.ch = dh, ch
	local ways = { "clip, held", "clip, free", "clip, whole body", "scenario" }
	local first = NPC.SIT.way or 1
	for k = 0, #ways - 1 do
		local w = (first - 1 + k) % #ways + 1
		if not NPC.ok(L.e) then return end
		nat(N.CLEAR_TASKS, L.e, false, false)
		Props.hold(L.e, w == 1)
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
		
		if low or (h1 == nil and on2) then
			NPC.SIT.way = w
			L.sit = w < 4
			return
		end
	end
	
end
function NPC.sit_again(n: any, L: any, now: boolean?): ()
	if not L.sit or not L.dh or not NPC.ok(L.e) then return end
	local prm = anim_params(L.dh, L.ch, { name = "sit", dur = -1, flags = NPC.SIT.way == 3 and 9 or 1 })
	buffer.writef32(prm, 0x20, 0.6)
	if NPC.SIT.way == 3 then buffer.writef32(prm, 0x50, -1.0) end
	if now then buffer.writef32(prm, 0x20, 0.0) buffer.writef32(prm, 0x50, 0.0) end
	nat(N.PLAY_SCRIPTED_ANIM, L.e, prm)
end

function NPC.find(ped, n: any, key: string, old: any): any
	local function ours(e: any): boolean return SLOW.MINE[e] == true or old ~= nil and not old[e] end
	local function taken(e: any): boolean
		for _, L in NPC.CROWD.live do if L.e == e then return true end end
		return e == ped
	end
	for _, o in SLOW.scan_near(ped, n.x, n.y, n.z, 1.6, true) do
		if Props.is(o.m, key) and not taken(o.e) and ours(o.e) then return o.e end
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
	Props.want(key)
	for _ = 1, 180 do
		if Props.loaded(key) then break end
		vise.wait(0)
	end
	local loaded, why = Props.loaded(key), ""
	if NPC.shown(ped, n.x, n.y, n.z) then
		L.try -= 1
		pcall(vise.native.call, "STREAMING::SET_MODEL_AS_NO_LONGER_NEEDED", "u64->", key)
		return
	end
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
	
	if L.e and P.live[n] ~= L then
		SLOW.kill(L.e, true)
		return
	end
	if not L.e then return end
	L.try = 0
	Props.show(L.e, true)
	SLOW.gar_call("0xE2618458F20896D4", "h,i32,b->", L.e, 255, false)
	pcall(vise.native.call, "ENTITY::SET_ENTITY_AS_MISSION_ENTITY", "h,b,b->", L.e, true, true)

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
	if L.off then
		if Animation.acting(L.e) then return end
		L.off = nil
		L.go, L.sx, L.sy = 0.0, ex, ey
	end
	if not L.go then
		L.off = true
		Animation.act(L.e, { order = function(e: any)
			if not NPC.go(e, q.x, q.y, q.z, 1.0) then  end
		end })
		return
	end
	L.go += dt
	local there = math.sqrt((ex - q.x) ^ 2 + (ey - q.y) ^ 2) < 1.0
	if there or L.go > 45.0 or (L.go > 6.0 and L.go < 6.5 and math.sqrt((ex - L.sx) ^ 2 + (ey - L.sy) ^ 2) < 0.4) then
		LOGN.n = 0
		if L.said == nil or not there then L.said = true  end
		if not there and not L.told then L.told = true  end
		L.i, L.go, L.wait = L.i % (#route + 1) + 1, nil, there and 3.0 or 1.0
		if there and n.kind ~= "patrol" and n.kind ~= "guard" then
			L.wait = 5.0 + math.random() * 9.0
			local act = n.act or NPC.TYPES[n.kind][3]

			if act ~= "still" then Animation.act(L.e, { settle = true, scenario = act, spot = q == n and { x = n.x, y = n.y, z = n.z, h = n.h } or nil }) end
		end
	end
end
NPC.EYE = { t = 0.0, shot = 0.0, count = 0, dead = {}, seen_t = 0.0, away = 0.0 } :: any
NPC.EYE_FREE = { public = true, stairs = true, outside = true }
NPC.EYE_GUARD = { guard = true, patrol = true, swat = true }

NPC.VOICE = { taunt = 0x7544FF0B, insult = 0xA2BF3AD2 } :: any

local function line_hash(name: string): number
	local h = 0
	for i = 1, #name do
		h = bit32.band(h + string.byte(name, i), 0xFFFFFFFF)
		h = bit32.band(h + bit32.lshift(h, 10), 0xFFFFFFFF)
		h = bit32.bxor(h, bit32.rshift(h, 6))
	end
	return h
end
NPC.LINES = { ways = {}, i = 0, t = 0.0, who = nil, good = nil, tried = 0 } :: any
for _, p in { 0xF85DD899, 0xA7D938A5, 0x3CA9FB81 } do
	for _, c in { 0xA2BF3AD2, 0x7544FF0B } do NPC.LINES.ways[#NPC.LINES.ways + 1] = { c, p } end
end
for _, name in { "provoke_trespass", "trespass", "trespassing", "trespass_warning", "warning_trespass", "guard_trespass", "provoke_generic", "generic_warning", "criminal_warning", "challenge_threaten", "generic_insult_high",
	"generic_insult_med", "generic_insult", "generic_threaten", "threaten", "warning", "get_out", "leave_area", "stay_back" } do
	for _, p in { 0xF85DD899, 0xA7D938A5 } do NPC.LINES.ways[#NPC.LINES.ways + 1] = { line_hash(name), p } end
end
function NPC.speak_tick(ped: any, dt: number): ()
	local V = NPC.LINES
	local who = V.who
	if not who then return end
	local L = NPC.CROWD.live[who]
	if CFG.ped_voices == false or not L or not NPC.ok(L.e) then V.who = nil return end
	V.t -= dt
	if V.t > 0.0 then return end
	V.t = 0.4
	if V.asked and (tonumber(SLOW.gar_call("0x56C92433B5671DD7", "h->u32", L.e)) or 0) ~= 0 then
		if V.good ~= V.asked then
			V.good = V.asked
			pcall(vise.storage.set, "guard_line", V.good)
			
		end
		V.who, V.asked = nil, nil
		return
	end
	V.n += 1
	if V.n > 24 then
		V.who, V.asked = nil, nil
		
		return
	end
	if V.good and V.n <= 2 then V.asked = V.good else V.i = V.i % #V.ways + 1 V.asked = V.i end
	NPC.speak(who, V.ways[V.asked][1], V.ways[V.asked][2], ped)
end
function NPC.speak(who: any, context: number, params: number?, to: any): any
	if CFG.ped_voices == false then return nil end
	local L = NPC.CROWD.live[who]
	if not L or not NPC.ok(L.e) then return nil end
	local req = buffer.create(0x48)
	buffer.writeu32(req, 0x10, context)
	buffer.writeu32(req, 0x14, 1)
	buffer.writei32(req, 0x18, -1)
	buffer.writeu32(req, 0x1C, params or 0xA7D938A5)
	if type(to) == "string" and #to == 16 then buffer.writestring(req, 0x2C, to) end
	buffer.writeu32(req, 0x24, 4)
	buffer.writeu32(req, 0x28, 2)
	buffer.writeu32(req, 0x40, 2)
	buffer.writeu32(req, 0x44, 0x00010101)
	local ok, res = pcall(vise.native.call, "0xD72BDB9D71FB0122", "h,buf->b", L.e, req)
	NPC.VOICE.n = (NPC.VOICE.n or 0) + 1
	if NPC.VOICE.n <= 6 then LOGN.n = 0  end
	return ok and res == true
end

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
		
	end
	local how = SLOW.gar_call("0x14C1554868ED714E", "h,h->b", L.e, ped) == true and "greeting"
		or SLOW.gar_call("0x1991F7DB3CDE4539", "h,h->b", L.e, ped) == true and "provocation" or nil
	local line = how and tonumber(SLOW.gar_call("0x56C92433B5671DD7", "h->u32", L.e)) or 0
	if how and (L.resp ~= how or (line ~= 0 and L.line ~= line)) then
		T.told += 1
		LOGN.n = 0
		
		L.line = line
	end
	L.resp = how
end

function NPC.eye_say(who: any, hard: boolean): ()
	local V = NPC.LINES
	if V.good == nil then
		local ok, was = pcall(vise.storage.get, "guard_line")
		V.good = ok and type(was) == "number" and V.ways[was] and was or nil
	end
	V.who, V.hard, V.n, V.t, V.asked = who, hard, 0, 0.0, nil
end
function NPC.eye_reset(why: string): ()
	local E, P = NPC.EYE, NPC.CROWD
	for _, n in NPC.load() do NPC.drop(n) end
	P.live, P.t = {}, 0
	E.alarm, E.who, E.count, E.dead, E.grace, E.seen_t, E.shot = nil, nil, 0, {}, nil, 0.0, 0.0
	E.case, E.last, E.stir = nil, nil, nil
	LOGN.n = 0
	
end

NPC.FLOOR = 1.3
function NPC.eye_zone(x: number, y: number, z: number): (boolean, string)
	local E = NPC.EYE
	if SLOW.LIFT and SLOW.LIFT.inside then E.last_free = true return true, "elevator" end
	local r = SLOW.room_at(x, y, z)
	if r and (NPC.EYE_FREE[r.kind] or math.abs(z - r.z) <= NPC.FLOOR) then
		E.last_free = NPC.EYE_FREE[r.kind] == true
		return E.last_free, r.kind
	end

	if E.last_free == false then
		local near = SLOW.room_near(x, y, z)
		if near and not NPC.EYE_FREE[near.kind] and math.abs(z - near.z) <= NPC.FLOOR then return false, near.kind end
		E.last_free = nil
	end
	return true, "no room"
end

NPC.OUT = { { 0.0, 0.8 }, { 0.0, -0.8 }, { -0.9, 0.0 } }
function NPC.rise_step(n: any, L: any, way: number): ()
	local c, o = n.chair or n, NPC.OUT[way]
	local fx, fy = -math.sin(c.h), math.cos(c.h)
	local z = n.chair and c.z + 0.94 or n.z
	Animation.act(L.e, { clip = way == 1 and { L.dh, L.ch, 0.9 } or nil, up = way == 1 and z or nil, wait = 1.4, pace = 1.0,
		spot = { x = n.x + fx * o[1] + fy * o[2], y = n.y + fy * o[1] - fx * o[2], z = z },
		order = function(e: any)
			local x, y = nat(N.GET_ENTITY_COORDS, e, true)
			local out = type(x) == "number" and (x - n.x) ^ 2 + (y - n.y) ^ 2 > 0.16
			if not out and way < #NPC.OUT and L.rise then
				return NPC.rise_step(n, L, way + 1)
			end
			LOGN.n = 0
			
			L.risen = true
		end })
end
function NPC.rise(n: any, L: any, why: string): boolean
	if not L.sit or not NPC.ok(L.e) then return false end
	L.sit, L.rise, L.risen, L.up = nil, 0.0, nil, true
	local c = n.chair
	if c and c.m then
		local seat = Props.near(c.x, c.y, c.z, 1.0, c.m)
		if seat ~= nil and vise.native.handle_valid(seat) then
			Props.hold(seat, true)
			Props.solid(seat, false)
		end
	end
	LOGN.n = 0
	
	NPC.rise_step(n, L, 1)
	return true
end
function NPC.eye_order(ped, n: any, L: any): ()
	if not NPC.ok(L.e) then return end
	local guard = NPC.EYE_GUARD[n.kind] == true

	if guard and (NPC.falls(L.e) or NPC.down(L.e) or L.lies) then return end
	local sat = L.sit
	if L.rise or NPC.rise(n, L, "alarm") then
		L.calm = L.calm or sat
		return
	end
	local calm = L.calm
	L.guards = nil
	L.busy, L.sit, L.order_t = true, nil, 6.0
	Animation.free(L.e)
	if guard then
		Props.hold(L.e, false)
		SLOW.gar_call("0x9268240B607556B2", "h,b->", L.e, false)
		if not L.gun then
			L.gun = true
			pcall(vise.native.call, "WEAPON::_GIVE_WEAPON_COLLECTION_TO_PED", "h,u32,u32->", L.e, 0xADBC0C67, 0x066532DD)
		end
		L.mode, L.lost, L.look, L.wait_t = "ready", 0.0, 0.0, 0.0
		L.last = NPC.EYE.last
	else
		local cower = calm or math.random() < 0.35
		Props.hold(L.e, false)
		Animation.act(L.e, { wait = 0.9, order = function(e: any)
			if cower then pcall(vise.native.call, "TASK::TASK_COWER", "h,i32,h,i32->", e, -1, ped, 0)
			else pcall(vise.native.call, "TASK::TASK_FLEE_PED", "h,h,i32,u64->", e, ped, 0, "0x0000000000000000") end
		end })
	end
end

function NPC.apart(ped: any, step: number): ()
	local E, need = NPC.EYE, math.clamp(tonumber(CFG.people_apart) or 0.9, 0.0, 2.0)
	E.apart_t = (E.apart_t or 0.0) - step
	if need <= 0.0 or E.apart_t > 0.0 then return end
	E.apart_t = 0.5
	local at = {}
	for _, n in NPC.load() do
		local L = NPC.CROWD.live[n]
		if L and NPC.ok(L.e) and not E.dead[n] and not L.out then
			local x, y, z = nat(N.GET_ENTITY_COORDS, L.e, true)
			if type(x) == "number" then
				at[#at + 1] = { n = n, L = L, x = x, y = y, z = z, still = (tonumber(nat({ "ENTITY::GET_ENTITY_SPEED", "h->f32" }, L.e)) or 0.0) < 0.4 }
			end
		end
	end
	local function free(x: number, y: number, z: number, me: any): boolean
		for _, o in at do if o ~= me and math.abs(o.z - z) < 1.5 and (o.x - x) ^ 2 + (o.y - y) ^ 2 < (need + 0.1) ^ 2 then return false end end
		return true
	end
	for i, a in at do
		local L = a.L
		if not a.still or L.rise or L.sit or NPC.EYE_GUARD[a.n.kind] or NPC.falls(L.e) or Animation.acting(L.e) or (L.moved or 0) >= 3 then continue end
		local near = false
		for j = 1, i - 1 do
			local b = at[j]
			near = near or b.still and math.abs(b.z - a.z) < 1.5 and (b.x - a.x) ^ 2 + (b.y - a.y) ^ 2 < need * need
		end
		if not near then continue end
		L.moved = (L.moved or 0) + 1
		local room = SLOW.room_at(a.x, a.y, a.z)
		local turn = math.random() * 6.28
		for k = 0, 15 do
			local r, w = need + (k < 8 and 0.3 or 1.0), turn + k * 0.785
			local x, y = a.x + math.cos(w) * r, a.y + math.sin(w) * r
			if free(x, y, a.z, a) and SLOW.room_at(x, y, a.z) == room and SLOW.ray(L.e, a.x, a.y, a.z, x + math.cos(w) * 0.3, y + math.sin(w) * 0.3, a.z) == nil then
				a.x, a.y = x, y
				
				Animation.act(L.e, { wait = 0.6, pace = 2.0, spot = { x = x, y = y, z = a.z }, order = function(e: any)
					pcall(vise.native.call, "TASK::TASK_COWER", "h,i32,h,i32->", e, -1, ped, 0)
				end })
				break
			end
		end
	end
end

function NPC.eye_hunt(ped, n: any, L: any, x: number, y: number, z: number, ex: number, ey: number, ez: number, step: number, free: boolean): ()
	local E = NPC.EYE
	L.look = (L.look or 0) - step
	if L.look > 0 then return end
	L.look = 0.3
	if NPC.falls(L.e) or NPC.down(L.e) then NPC.fell(L) return end

	local Z = SLOW.heist.zones[99]
	local calm = not (Z and not Z.retreating) and (E.clear or 0) >= (tonumber(CFG.guard_calm_seconds) or 8.0)

	local aim = math.floor(math.clamp(tonumber(CFG.guard_accuracy) or 65, 0, 100))
	L.aim_t = (L.aim_t or 0.0) - 0.3
	if aim > 0 and L.aim_t <= 0 then
		L.aim_t = 1.5
		local ok, has = pcall(vise.native.call, "PED::GET_PED_ACCURACY", "h->i32", L.e)
		if not ok or type(has) ~= "number" or math.abs(has - aim) > 1 then
			local set = pcall(vise.native.call, "PED::SET_PED_ACCURACY", "h,i32->", L.e, aim)
			if not L.aim_said then
				L.aim_said = true
				
			end
		end
	end
	NPC.guard_hunt(ped, L, { name = NPC.name(n), home = n, calm = calm, blind = calm and free }, x, y, z, ex, ey, ez)
end

function NPC.bank_alarm(again: boolean?): ()
	local C = SLOW.cards
	local now = SLOW.FR and SLOW.FR.n or 0
	if again and C.alarm_cut and CFG.big_cut_keeps_quiet == true then return end
	if C.native_alarm and (not again or NPC.rang and now >= NPC.rang and now - NPC.rang < 180) then return end
	NPC.rang = now
	local site = nat({ "0x9CC1940246AC4957", "v3,f32,b,b->u32" }, -966.0, -1242.0, 0.0, 120.0, false, false)
	LOGN.n = 0
	if type(site) == "number" and site > 0 and site < 4294967295 then
		C.native_alarm = true
		nat({ "0x458EBEB961382E0A", "u32->" }, site)
		
	else
		
	end
end
function NPC.eye_alarm(ped, why: string, line: string, who: any): ()
	local E, P = NPC.EYE, NPC.CROWD
	local loud = why == "forced door" or why == "blown door"
	local cut = SLOW.cards.alarm_cut == true and not (loud and CFG.big_cut_keeps_quiet ~= true)
	DeathSquad.big_alarm(why, cut)
	SLOW.big_clock_set(nil)
	local lx, ly, lz = nat(N.GET_ENTITY_COORDS, ped, true)
	E.clear, E.case = 0.0, nil
	E.last = type(lx) == "number" and type(ly) == "number" and type(lz) == "number" and { x = lx, y = ly, z = lz } or nil
	if E.alarm then
		if loud then NPC.bank_alarm(true) end
		return
	end
	E.alarm, E.who = why, nil
	LOGN.n = 0
	
	Notice.show("trouble")
	if not cut then NPC.bank_alarm(loud) end
	if not cut then
		local w = nat(N.GET_WANTED, ped)
		if type(w) ~= "number" or w < CFG.wanted_on_alarm then SLOW.call_police(ped, CFG.wanted_on_alarm) end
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
		L.guards = nil
		L.busy, L.go, L.off = nil, nil, nil
		if not (NPC.CROWD.walk and n.route and #n.route > 0) and not n.chair and NPC.ok(L.e) then NPC.back(n, L) end
		if L.up and NPC.ok(L.e) then
			Animation.act(L.e, { settle = true, scenario = "stand_guard_unarmed" })
		end
	end
end
NPC.BLAST = 2.5
NPC.EYE_STUN = {} :: any
for _, w in { "weapon_stungun", "weapon_stungun_mp", "weapon_stungun_01", "weapon_taser", "weapon_pistol_stungun", "weapon_stun_gun" } do NPC.EYE_STUN[vise.joaat(w)] = true end
function NPC.eye_quiet(ped): boolean
	local w = nat(N.GET_SELECTED_WEAPON, ped)
	local sil = SLOW.gar_call("0x272EFAD142263DCA", "h->b", ped) == true
	local quiet = sil or NPC.EYE_STUN[w] == true
	if NPC.EYE.said ~= w then
		NPC.EYE.said = w
		
	end
	return quiet
end

function NPC.eye_down(ped, L: any): boolean
	if not L.hit then
		L.hit = SLOW.gar_call("0xEEBC537984918413", "h,h,b,b->b", L.e, ped, true, true) == true or nil
		if not L.hit then return false end
	end
	if nat(N.INCAPACITATED, L.e) == true or NPC.falls(L.e) then NPC.fell(L) return true end
	return NPC.knocked(L.e) or L.fell == true and NPC.wounded(L.e, L, ped)
end
function NPC.eye_dirty(): boolean
	local E = NPC.EYE
	return E.alarm ~= nil or E.count > 0 or next(E.dead) ~= nil or E.case ~= nil
end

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

NPC.SIGN = { inside = false, out = 99.0, wait = nil, told = false } :: any
NPC.SIGN_GAP = 1.0
function NPC.eye_sign(free: boolean, loud: boolean, step: number): ()
	local G = NPC.SIGN
	if free then
		G.out += step
		G.wait = nil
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

NPC.WATCH = 3.0
function NPC.eye_guard(ped, n: any, L: any, sees: boolean, x: number, y: number, z: number, ex: number, ey: number, ez: number, step: number): ()
	if L.rise or L.sit or NPC.falls(L.e) or NPC.down(L.e) then return end
	local G = L.guards
	if not G then
		if not sees then return end
		if L.busy then return end
		G = { t = 0.0, turn = 0.0, go = 0.0 }
		L.guards = G
		L.busy, L.go, L.off = true, nil, nil
		Animation.free(L.e)
		NPC.let_go(L.e)
		
	end
	G.t = if sees then 0.0 else G.t + step
	if G.t >= NPC.WATCH then
		L.guards, L.busy = nil, nil
		if NPC.EYE.who == n then L.busy = true return end
		if not (NPC.CROWD.walk and n.route and #n.route > 0) and not n.chair then NPC.back(n, L) end
		return
	end
	if not sees then return end
	G.turn -= step
	G.go -= step
	local dx, dy = x - ex, y - ey
	local d = math.sqrt(dx * dx + dy * dy)
	if NPC.EYE.who == n and d > 3.5 then
		if CFG.guard_native ~= false then
			G.look = (G.look or 0.0) - step
			if not G.at or G.look <= 0.0 and ((x - G.at.x) ^ 2 + (y - G.at.y) ^ 2 + (z - G.at.z) ^ 2 > 9.0 or G.look < -8.0) then
				G.at, G.look, G.turn = { x = x, y = y, z = z }, 2.0, 2.0
				pcall(vise.native.call, "PED::SET_PED_ALERTNESS", "h,i32->", L.e, 2)
				local ok, why = pcall(vise.native.call, "0xF2D80404A37AEBAB", "h,v3,i32,i32->", L.e, x, y, z, 0, 0)
				if not G.said then
					G.said = true
					
				end
			end
		elseif G.go <= 0 then
			G.go, G.turn = 1.5, 1.5
			NPC.go(L.e, x - dx / d * 2.0, y - dy / d * 2.0, z, ez > 40.0 and d > 6.0 and 2.0 or 1.0)
		end
	elseif G.turn <= 0 then
		G.turn = 1.0
		local h = tonumber(nat(N.GET_ENTITY_HEADING, L.e)) or 0.0
		if d > 0.3 and (dx * -math.sin(h) + dy * math.cos(h)) / d < 0.9 then
			pcall(vise.native.call, "TASK::TASK_TURN_PED_TO_FACE_ENTITY", "h,h,i32,f32,f32,f32->", L.e, ped, 2000, 0.0, 0.0, 0.0)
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

	local witness, stars = nat(N.WITNESSES, ped) == true, tonumber(nat(N.GET_WANTED, ped)) or 0
	local home = SLOW.room_at(x, y, z) ~= nil
	if not E.alarm and (E.case or witness and home) then
		if not E.case then
			E.case = NPC.case_new(-960.0, -1240.0, stars)
			
		end
		local what = NPC.case_tick(E.case, ped, witness, stars, step)
		if what == "through" then
			NPC.eye_alarm(ped, "reported by a witness", "", nil)
		elseif what == "stopped" or what == "nobody" then
			
			E.case = nil
		end
	end

	if shot or witness or E.case then E.stir = 15.0 elseif E.stir then E.stir = E.stir > step and E.stir - step or nil end
	local free, kind = NPC.eye_zone(x, y, z)
	local seen, seen_d = nil :: any, 0.0

	E.area_t = (E.area_t or 0.0) - step
	if free then E.area = nil
	elseif E.area_t <= 0.0 and CFG.guard_native ~= false then
		E.area_t = 3.0
		local ok, is = pcall(vise.native.call, "LAW::_IS_TRESPASSING_IN_ANY_AREA", "h,i32->b", ped, 0)
		local own = ok and is == true
		
		E.area, E.area_was = own, own
	end

	local open = kind == "roof"
	local reach = open and math.clamp(tonumber(CFG.guard_roof_range) or 30.0, 5.0, 60.0) or 18.0
	local up = open and math.clamp(tonumber(CFG.guard_roof_height) or 8.0, 3.0, 20.0) or 3.0
	E.tell_t = (E.tell_t or 0.0) - step
	local tells = false
	if tells then E.tell_t = 10.0 end
	local hot = stars > 0 or SLOW.BANG.loud ~= nil
	E.clear = stars > 0 and 0.0 or (E.clear or 0) + step
	if not SLOW.REST.closed then NPC.eye_sign(free, hot or E.alarm ~= nil, step) end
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
			
			if E.who == n then E.who, E.grace, E.seen_t, E.away = nil, nil, 0.0, 0.0 end
			continue
		end
		if SLOW.gar_call("0x4BEC7117B045331C", "h,i32->b", L.e, 0) == true or NPC.eye_down(ped, L) then
			
			L.out, L.go, L.off = true, nil, nil
			continue
		end
		L.out = nil
		if L.sit and hot and NPC.EYE_GUARD[n.kind] then NPC.rise(n, L, "police or vault alarm") end
		if L.rise then
			L.rise += step
			if L.risen or L.rise > 12.0 then
				L.rise, L.risen = nil, nil
				if not E.alarm and NPC.EYE_GUARD[n.kind] then pcall(vise.native.call, "TASK::TASK_TURN_PED_TO_FACE_ENTITY", "h,h,i32,f32,f32,f32->", L.e, ped, 2000, 0.0, 0.0, 0.0) end
			end
		end
		if E.alarm then
			if not L.busy then NPC.eye_order(ped, n, L)
			elseif NPC.EYE_GUARD[n.kind] then
				if not L.mode then NPC.eye_order(ped, n, L) else NPC.eye_hunt(ped, n, L, x, y, z, ex, ey, ez, step, free) end
			end
			continue
		end
		local guard = NPC.EYE_GUARD[n.kind] == true
		local d = dist(x, y, z, ex, ey, ez)

		if L.sit and (shot and not E.quiet and d < 40.0 and math.abs(z - ez) < 6.0 or SLOW.gar_call("0xEEBC537984918413", "h,h,b,b->b", L.e, ped, true, true) == true) then
			NPC.rise(n, L, "shots, or hurt")
		end
		if L.rise then

		elseif E.stir and not guard then
			if NPC.fleeing(L.e) then
				if not L.scared then
					L.scared, L.busy, L.sit, L.go, L.off = true, true, nil, nil, nil
					Animation.free(L.e)
				end
			end
		elseif L.scared then
			L.scared, L.busy = nil, nil
			if not (P.walk and n.route and #n.route > 0) and not n.chair then NPC.back(n, L) end
		end
		local eyes = not free and not L.scared and (guard or n.kind == "office") and d < reach and NPC.sees(L.e, ped, up)
		
		if eyes then
			if seen == nil or guard and (NPC.EYE_GUARD[seen.kind] ~= true or d < seen_d) then seen, seen_d = n, d end
			if guard and L.sit then NPC.rise(n, L, "sees her") end
		end
		if guard then NPC.eye_guard(ped, n, L, eyes, x, y, z, ex, ey, ez, step) end
		if boom and d < 30.0 and not L.fear then
			L.fear = NPC.BLAST + (guard and 0.0 or 1.0)
			
		end
		if L.fear then
			L.fear -= step
			if L.fear <= 0 then
				L.fear = nil
				NPC.eye_alarm(ped, "blast", "", n)
				return
			end
		end
	end
	if E.alarm then NPC.apart(ped, step) return end
	if not E.who then NPC.talk(ped, x, y, z) end
	if seen and not E.who then
		E.seen_t += step
		if E.seen_t < 0.45 then return end
		E.count += 1
		E.who, E.away = seen, 0.0
		local guard = NPC.EYE_GUARD[seen.kind] == true
		E.grace = (({ 9.0, 7.0, 5.0 })[E.count] or 4.0) + (guard and 0.0 or 5.0)
		if kind == "roof" then E.grace = math.max(E.grace, math.clamp(tonumber(CFG.guard_roof_warning) or 12.0, 3.0, 60.0)) end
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
		NPC.SIGN.wait = nil
		LOGN.n = 0
		
	elseif E.who then
		if free then
			E.away += step
			if E.away > 2.0 then  NPC.eye_back() end
		elseif seen then
			E.away = 0.0
			E.grace -= step
			if E.grace <= 0 and not E.area and not E.case then NPC.eye_alarm(ped, "trespassing in: " .. kind, "You did not leave", E.who) end
		else
			E.away += step * 0.25
			if E.away > 2.5 then  NPC.eye_back() end
		end
	else E.seen_t = math.max(0, E.seen_t - step) end
end
function NPC.tick(ped, x: number, y: number, z: number, dt: number): ()
	local P = NPC.CROWD
	NPC.speak_tick(ped, dt)
	local list = NPC.load()
	
	if not P.show then return end
	if SLOW.REST.closed then
		for n in table.clone(P.live) do NPC.drop(n) end
		return
	end
	if P.walk then
		for n, L in P.live do if n.route and #n.route > 0 and not n.chair and not L.busy and not L.out and NPC.ok(L.e) and true then NPC.walk(n, L, dt) end end
	end
	P.t -= 1
	if P.t > 0 or nil then return end

	P.t = 3
	local rank, order = {}, {}
	for _, n in list do order[#order + 1] = { n = n, d = math.sqrt((x - n.x) ^ 2 + (y - n.y) ^ 2) + 3.0 * math.abs(z - (n.chair and n.chair.z + 1.0 or n.z)) } end
	table.sort(order, function(a, b) return a.d < b.d end)
	for i, o in order do rank[o.n] = i end
	local okr, room = pcall(vise.native.call, "0x356EA71DCEC88712", "->i32")
	local full = okr and type(room) == "number" and room > 0 and room < 12
	if okr and room ~= P.room and (P.room == nil or full ~= P.full) then LOGN.n = 0  end
	P.room, P.full = room, full
	local from = math.clamp(tonumber(CFG.people_from) or 70.0, 30.0, 100.0)
	local looks = 0
	P.pass = (P.pass or 0) + 1
	for _, o in order do
		local n = o.n
		local d, L = dist(x, y, z, n.x, n.y, n.z), P.live[n]
		if L and L.e and not NPC.ok(L.e) then L.e, L.i, L.go, L.off = nil, nil, nil, nil end
		if L and L.sit and L.e and nat(N.IS_PLAYING_ANIM, L.e, L.dh, L.ch, 3) ~= true and (L.again or 0) < 20 then
			L.again = (L.again or 0) + 1
			NPC.sit_again(n, L)
		end
		if d > from + 20.0 or rank[n] > 46 then
			if L then
				local lx, ly, lz = nil :: any, nil :: any, nil :: any
				if L.e and d < 150.0 then lx, ly, lz = nat(N.GET_ENTITY_COORDS, L.e, true) end
				if type(lx) ~= "number" or not NPC.shown(ped, lx, ly, lz) then NPC.drop(n) end
			end
		elseif d < from and rank[n] <= 40 and not full and not (L and L.e) and not NPC.EYE.dead[n] and NPC.eye_may(n, d) and (L == nil or L.try < 3) and (math.abs(z - n.z) > 1.8 or math.sqrt((x - n.x) ^ 2 + (y - n.y) ^ 2) > (n.chair and 0.5 or 1.1)) then

			P.seen = P.seen or {}
			if looks >= 4 or (P.seen[n] or 0) > P.pass then continue end
			looks += 1
			P.seen[n] = P.pass + math.ceil(#order / 4)
			if NPC.shown(ped, n.x, n.y, n.z) then continue end

			if d > 45.0 and wall(ped, n.x, n.y, n.z + 0.3, n.x, n.y, n.z - 1.8, true) ~= true then continue end
			NPC.spawn(ped, n)
			return
		end
	end
end
end

NPC.RENZU = { at = { x = -1207.60, y = 90.80, z = 0.28, h = 3.13 }, near = 160.0, far = 230.0, state = "none", t = 0.0, n = 0, rest = 0.0, look = 0.0 } :: any

local ROOM = { jackets = { "jackets", "coats" }, shirts = { "shirts", "tshirts" }, hats = { "hats", "helmets" },
	hoodies = { "jackets", "coats", "vests", "gilets", "shirts", "tshirts", "tanktops", "sweatshirts", "hoodies" }, pants = { "pants" }, shoes = { "shoes" }, shades = { "shades" }, watches = { "watches" } }
local ROOM_ITEM = { hair = 0xA2375F54, haircolor = 0x2A47DE63 }

local BODY_ITEMS = { [0x74C4CDB9] = true, [0x9BB292B4] = true, [0xBF43D9DD] = true, [0x4F547CF3] = true, [0x8C352341] = true, [0x6326FDCB] = true, [0x95CA904F] = true, [0x73C1EDB8] = true,
	[0x776B20B8] = true, [0xD7C4B34F] = true, [0x72C83830] = true }
local function rz(name: string, sig: string, ...: any): any
	local ok, a, b = pcall(vise.native.call, name, sig, ...)
	if ok then return a, b end
	return nil
end
local function there(e: any): boolean return type(e) == "string" and vise.native.handle_valid(e) and nat(N.ENTITY_EXISTS, e) == true end
local function pair(w: any): string return string.format("0x%08X%08X", w.pack or 0x44E21C90, w.item) end
local function items_of(c: number): { string }
	local out = {}
	for i = 0, 99 do
		local v = rz("VISE::_GET_OUTFIT_COLLECTION_ITEM", "i32,i32->u64", c, i)
		if type(v) ~= "string" or tonumber(string.sub(v, 3), 16) == 0 then break end
		out[#out + 1] = v
	end
	return out
end
local function low(v: string): number return tonumber(string.sub(v, -8), 16) or 0 end
function NPC.renzu_drop(why: string): ()
	local Z = NPC.RENZU
	for _, c in { Z.coll or false, Z.try or false } do if c then rz("MISC::_RELEASE_OUTFIT_COLLECTION", "i32->", c) end end
	if Z.req then DeathSquad.unit_adopt(Z.req) end
	if there(Z.ped) then DeathSquad.erase(Z.ped) end
	if there(Z.car) then DeathSquad.erase(Z.car) end
	
	Z.car, Z.ped, Z.req, Z.coll, Z.try, Z.state, Z.t, Z.n, Z.rest = nil, nil, nil, nil, nil, "none", 0.0, 0, 5.0
	Z.spot, Z.dress, Z.work, Z.version = nil, nil, nil, nil
	Z.health, Z.hurt, Z.mark_t, Z.fists = nil, nil, nil, nil
	Z.no_gun, Z.strip, Z.hands = nil, nil, nil
	Z.talk, Z.chase, Z.swing, Z.plates, Z.moves = nil, nil, nil, nil, nil
	Z.counter, Z.left, Z.kit = nil, nil, nil
	Z.loose, Z.settled, Z.lids, Z.shot, Z.calm, Z.hangs, Z.retell, Z.hang_t = nil, nil, nil, nil, nil, nil, nil, nil
	Z.way, Z.lies, Z.downs, Z.tell, Z.ranks = nil, nil, nil, nil, nil
	if Z.radio then require("ZED_Core/ZED_Sound").radio_stop() end
	Z.radio, Z.radio_t = nil, nil
	Z.title, Z.title_t, Z.title_n = nil, nil, nil
end

function NPC.renzu_safe(): ()
	local Z = NPC.RENZU
	local car, him = Z.car, Z.ped
	for _, e in { car or false, him or false } do
		if e then
			rz("0x46F179E0F2F92ADD", "h,b->", e, false)
			rz("0x3BD903475A3C78C9", "h,b->", e, true)
			rz("0x9076F4470511F663", "h,u32,b->", e, 0xFF, false)
		end
	end
	if car then
		if not Z.loose then Props.hold(car, true) end
		for _, c in {
			{ "VEHICLE::SET_VEHICLE_STRONG", true }, { "VEHICLE::SET_VEHICLE_CAN_BE_VISIBLY_DAMAGED", false }, { "VEHICLE::_SET_VEHICLE_DEFORMATION_DISABLED", true },
			{ "VEHICLE::SET_VEHICLE_TYRES_CAN_BURST", false }, { "VEHICLE::SET_VEHICLE_WHEELS_CAN_BREAK", false }, { "VEHICLE::SET_VEHICLE_CAN_BREAK", false },
			{ "VEHICLE::_SHIELD_VEHICLE_PROOFS", false },
			{ "VEHICLE::SET_DISABLE_VEHICLE_PETROL_TANK_DAMAGE", true }, { "VEHICLE::SET_DISABLE_VEHICLE_PETROL_TANK_FIRES", true },
			{ "VEHICLE::_SET_VEHICLE_NEVER_UNLOCKS", true }, { "VEHICLE::SET_VEHICLE_NOT_STEALABLE_AMBIENTLY", true }, { "VEHICLE::SET_VEHICLE_DISABLE_TOWING", true },
			{ "VEHICLE::SET_VEHICLE_IS_CONSIDERED_BY_PLAYER", false },
		} do rz(c[1], "h,b->", car, c[2]) end
		if Z.state ~= "out" and Z.state ~= "back" then rz("VEHICLE::SET_VEHICLE_DOORS_LOCKED", "h,i32->", car, 2) end
		if Z.state == "there" and rz("VEHICLE::_ARE_ALL_VEHICLE_WINDOWS_UNBROKEN", "h->b", car) == false then rz("VEHICLE::SET_VEHICLE_FIXED", "h->", car) end
		rz("VEHICLE::SET_VEHICLE_ENGINE_ON", "h,b,b,b->", car, false, true, true)
	end
	if him then
		if CFG.renzu_native_voice ~= true then NPC.renzu_mute(him) end
		rz("PED::SET_BLOCKING_OF_NON_TEMPORARY_EVENTS", "h,b->", him, true)
		local out = Z.state == "out" or Z.state == "stares" or Z.state == "fight" or Z.state == "back"
		if not out then NPC.renzu_firm(him)
		elseif CFG.renzu_stands == false and not Z.lies then
			rz("PED::SET_PED_CAN_RAGDOLL", "h,b->", him, true)
			rz("PED::CLEAR_RAGDOLL_BLOCKING_FLAGS", "h,i32->", him, 0x3FFFF)
		end
		if CFG.renzu_stands ~= false then rz("PED::SET_PED_CAN_BE_INCAPACITATED", "h,b->", him, false) end
		rz("PED::SET_PED_DIES_WHEN_INJURED", "h,b->", him, false)
		for _, flag in { 32, 46, 125, 140, 215 } do rz("PED::SET_PED_CONFIG_FLAG", "h,i32,b->", him, flag, true) end
	end
end
local function renzu_dress(Z: any, L: any, dt: number): boolean
	local D = Z.dress
	if not D then
		D = { i = 0, take = {}, no = {}, t = 0.0, step = "ask", wear = {} }
		for _, w in L.wear do if not w.own then D.wear[#D.wear + 1] = w end end
		Z.dress = D
		Z.coll = rz("MISC::_REQUEST_OUTFIT_COLLECTION", "->i32")
		if type(Z.coll) ~= "number" or rz("MISC::_COPY_PED_OUTFIT_TO_COLLECTION", "h,i32->b", Z.ped, Z.coll) ~= true then
			
			return true
		end
		D.was = items_of(Z.coll)
		local was = table.concat(D.was, " ")
		
		return false
	end
	if D.step == "ask" then
		D.i += 1
		local w = D.wear[D.i]
		if not w then D.step = "swap" return false end
		Z.try = rz("MISC::_REQUEST_OUTFIT_COLLECTION", "->i32")
		local has = type(Z.try) == "number" and rz("MISC::_INSERT_OUTFIT_COLLECTION_ITEM", "i32,u64->b", Z.try, pair(w)) == true
		if Z.try then rz("MISC::_RELEASE_OUTFIT_COLLECTION", "i32->", Z.try) end
		Z.try = nil
		local L2 = has and D.take or D.no
		L2[#L2 + 1] = w
		return false
	elseif D.step == "swap" then
		for _, w in D.take do
			if ROOM_ITEM[w.slot] then rz("MISC::_REMOVE_OUTFIT_COLLECTION_ITEM", "i32,u32->b", Z.coll, ROOM_ITEM[w.slot]) end
			for _, tag in ROOM[w.slot] or {} do
				for _ = 1, 6 do if rz("MISC::_REMOVE_OUTFIT_COLLECTION_ITEMS_WITH_TAG", "i32,u32->b", Z.coll, vise.joaat(tag)) ~= true then break end end
			end
		end
		for _, o in L.off or {} do
			if type(o) == "number" then rz("MISC::_REMOVE_OUTFIT_COLLECTION_ITEM", "i32,u32->b", Z.coll, o)
			else rz("MISC::_REMOVE_OUTFIT_COLLECTION_ITEMS_WITH_TAG", "i32,u32->b", Z.coll, vise.joaat(o)) end
		end
		local left = {}
		for _, v in items_of(Z.coll) do left[low(v)] = true end
		for _, v in D.was do if BODY_ITEMS[low(v)] and not left[low(v)] then rz("MISC::_INSERT_OUTFIT_COLLECTION_ITEM", "i32,u64->b", Z.coll, v) end end
		for _, w in D.take do rz("MISC::_INSERT_OUTFIT_COLLECTION_ITEM", "i32,u64->b", Z.coll, pair(w)) end
		if #D.take == 0 or rz("VISE::_LOAD_OUTFIT_COLLECTION", "i32->b", Z.coll) ~= true then
			
			return true
		end
		D.step = "load"
		return false
	elseif D.step == "load" then
		D.t += dt
		D.req = D.req or rz("MISC::_GET_APPEARANCE_OF_OUTFIT_COLLECTION", "i32->h", Z.coll)
		if D.req and rz("MISC::_HAS_OUTFIT_REQUEST_LOADED", "h->b", D.req) == true then
			rz("INVENTORY::_APPLY_INVENTORY_ITEM_TO_PED", "h,h,b->b", Z.ped, D.req, false)
			D.step, D.t = "check", 0.0
		elseif D.t > 8.0 then
			
			return true
		end
		return false
	end
	D.t += dt
	if D.t < 1.0 then return false end
	local now, on, off = rz("MISC::_REQUEST_OUTFIT_COLLECTION", "->i32"), 0, {}
	if type(now) == "number" then
		rz("MISC::_COPY_PED_OUTFIT_TO_COLLECTION", "h,i32->b", Z.ped, now)
		local has = {}
		for _, v in items_of(now) do has[low(v)] = true end
		local mine, stays = {}, {}
		for _, w in L.wear do mine[w.item] = true end
		for id in has do if not mine[id] and not BODY_ITEMS[id] then stays[#stays + 1] = string.format("%08X", id) end end
		
		for _, w in D.wear do if has[w.item] then on += 1 else off[#off + 1] = w.name end end
		rz("MISC::_RELEASE_OUTFIT_COLLECTION", "i32->", now)
	end
	local refused = {}
	for _, w in D.no do refused[#refused + 1] = w.name end
	
	return true
end
local STEP: { [string]: any } = {}

local function renzu_reserve(Z: any, free: boolean): ()
	local p = Z.at
	rz("VEHICLE::SET_ALL_VEHICLE_GENERATORS_ACTIVE_IN_AREA", "v3,v3,b->", p.x - 1.9, p.y - 5.2, p.z - 3.0, p.x + 1.7, p.y + 5.2, p.z + 3.0, free)
end
NPC.renzu_reserve = renzu_reserve
local function renzu_taker(Z: any, her: any): any
	local p = Z.at
	local fx, fy = -math.sin(p.h), math.cos(p.h)
	local function on_it(e: any): boolean
		if not there(e) then return false end
		local x, y = nat(N.GET_ENTITY_COORDS, e, true)
		if type(x) ~= "number" then return false end
		local dx, dy = x - p.x, y - p.y
		return math.abs(dx * fx + dy * fy) < 5.4 and math.abs(dx * fy - dy * fx) < 2.1
	end
	for _, k in { 0.0, 2.2, -2.2 } do
		local x, y = p.x + fx * k, p.y + fy * k
		local e = rz("0xC9BAE7E4AD0BA2FC", "v3,f32,u64,i32->h", x, y, p.z, 2.4, "0x0000000000000000", 127)
		if on_it(e) then return e end

		local probe = nat(N.LOS_PROBE, x, y, p.z + 4.0, x, y, p.z - 0.3, 2, her, 7)
		if type(probe) == "number" and probe ~= 0 then
			local hit, hp, hn, he = buffer.create(64), buffer.create(64), buffer.create(64), buffer.create(16)
			nat(N.SHAPE_RESULT, probe, hit, hp, hn, he, false)
			e = buffer.tostring(he)
			if buffer.readi32(hit, 0) ~= 0 and on_it(e) then return e end
		end
	end
	return nil
end
local function renzu_clear(Z: any, car: any, her: any): string?
	if car == rz("PLAYER::GET_PLAYERS_LAST_VEHICLE", "->h") or car == rz("PED::GET_VEHICLE_PED_IS_USING", "h,b->h", her, false) then return "it is hers" end
	if Props.made(car) then return "a script or another mod has made it" end
	for seat = -1, 6 do if there(rz("VEHICLE::GET_PED_IN_VEHICLE_SEAT", "h,i32->h", car, seat)) then return "somebody sits in it" end end
	rz("ENTITY::SET_ENTITY_AS_MISSION_ENTITY", "h,b,b->", car, true, true)
	DeathSquad.erase(car)
	return nil
end
function STEP.none(Z: any, L: any, dt: number, d: number, her: any): ()
	Z.rest -= dt
	if Z.rest > 0 or SLOW.paused then return end
	Z.rest = 0.5
	if d < 400.0 and (Z.reserved or 0) <= 0 then
		Z.reserved = 60
		renzu_reserve(Z, false)
	end
	Z.reserved = (Z.reserved or 0) - 1
	if d > Z.near then return end
	local p = Z.at

	local loading = not Z.been and (Z.age or 0.0) < 60.0
	if d < 3.4 or not loading and (d < 5.0 or d < 110.0 and NPC.shown(her, p.x, p.y, p.z + 0.5)) then return end
	local other = renzu_taker(Z, her)
	if other then
		local why = renzu_clear(Z, other, her)
		
		Z.full = why ~= nil
		return
	end
	Z.full = false
	local req = rz(DeathSquad.N_CREATE_VEHICLE_TRACKED[1], DeathSquad.N_CREATE_VEHICLE_TRACKED[2], L.car.key, p.x, p.y, p.z + 0.1, p.h)
	if type(req) ~= "number" or req == 0 then Z.rest = 20.0 return end
	Z.req, Z.state, Z.t, Z.been = req, "car", 0.0, true
end
local function made(Z: any, dt: number): any
	Z.t += dt
	local state, e = rz(DeathSquad.N_CREATE_RESULT[1], DeathSquad.N_CREATE_RESULT[2], Z.req)
	if state == 2 or state == 3 then
		rz(DeathSquad.N_CREATE_RELEASE[1], DeathSquad.N_CREATE_RELEASE[2], Z.req)
		Z.req = nil
		return state == 2 and there(e) and e or false
	end
	if Z.t > 25.0 then return false end
	return nil
end
function STEP.car(Z: any, L: any, dt: number): ()
	local e = made(Z, dt)
	if e == nil then return end
	if not e then NPC.renzu_drop("") Z.rest = 30.0  return end
	Z.car, Z.state, Z.n, Z.t = e, "parts", 0, 0.0
	rz("ENTITY::SET_ENTITY_AS_MISSION_ENTITY", "h,b,b->", e, true, true)
	NPC.renzu_safe()
end

local CAR_SLOTS = [[
ACE68306 7F520968 05271C29 68DBE4F2 69D2023B 32A87BF6
1324C9DA 3A25339A 03BC4FB4 E6DE018F CF237743 FB1F80FF 76694229 C496B855 9C0E774C 473253EA DA2AA669 BA5DEDEE 8A4A3454 46E7A30F 235E97C9 3BE36A74 21637767 895FE9CB 3850B474 8A9ADBB6 53964537
6D5207FA 845694EE 2B3E2378 EFF9F698 70CC453C 011A656D F58F0E57 39D5E253 C603838C 8CBB1281 AFF34718 5B3D6626 3E67C803 22102152 F75A745A 96C92330 2709D15C 45331854 7C20A488 6132676B 53C722E4
3DB98196 8B99C9BC E2CC7268 79259AC6 5DABD1FE D2BA6A19 90C4FF07 113E14BB 17937B6A 892F1B11 40665BB5 BCBDA116 1E262ED5 07BE9004 9A861297 607F6345 E3BFB1AC 69916BD7 814A6407 E2F7859B DDB76582
EC1EC086 13A1A102 7280F71F FDB508CB 96853611 5A3D8325 E2A9482F CA4430C4 6111A819 0EE0D415 AF7C31EC 6B7CD98D FCC27E2B 45080836 1B060A0C 805D8F10 46268FEE D2D6ADDC CA4AD6F8 22C10B34 FA976E8F
316CE5E1 1A98695D CBA0B672 578DE5E6 0DE015EA D73595A6 2F888063 9DC13F7C 62193769 87367F06 6C5A65DF 0E13A5CB A8729566 39352203 7FB0F9CC 655AFDAE 573F2FF0 5D86BFB4 B341236F AE6293FD 574AC2CD
6AE72F96 9128A436 12E67559 9D8534A4 90F3C780 24976C6B 129C95B7 F7BA2819 A111027A 19B52CA7 EE4632B2 32E44EFB 2B768E01 97B2584C D1588A4A 659DA09B B55E9119 E7A4B1F5 8D48FD33 A0E3AB7F 8CB81681
EF9F3DC2 BC96A7E5 87C4912B F6A0EA1C EE6777A4 7057084C 661831AD 8D608FF1 1C9DD6FE D450D996 6A3DB192 3F7F3587 A49E0F7D 80116E55 2A1B3FE0 232D2B5F 63E56DDF A657751C 11AF89BA BF7DCC43 E03DFE17
5A6D7716 1E614435 439FDDAC 253270AB 4149E54F 1EAD7C99 95786AEB A3F3538A 75139CD6 1466F110 312AAB15 40C38113 8148C386 A008B82C 8ECA95B0 A6C3459D 8FA5BFC6 216993EA F977AF0D 74D5E091 6EFC5677
4C41A65E 172FEB5A 6E24E5B7 AC89920D FC3062EC 3C382D35 FB653F49 7E462AEC 3957BE3F 8C570222 290F4879 89FF4ACF 3DF45510 6BB95519 DCCA0177 6DA00764 EEBEF1A2 18824E6B 3BA81545 3BE4D2CC F634926D
C120C701 C6475E18 D71712C2 75939B79 5F826643]]
local PAINT = { [0xFDB508CB] = true, [0x96853611] = true, [0x5A3D8325] = true, [0xE2A9482F] = true, [0xCA4430C4] = true,
	[0xACE68306] = true, [0x7F520968] = true, [0x05271C29] = true, [0x68DBE4F2] = true, [0x32A87BF6] = true }
local PAINT4, RIMS = 0xE2A9482F, 0x5FBD8E4D
local function slot_now(Z: any, slot: number): number
	local v = tonumber(rz(DeathSquad.N_SLOT_ITEM[1], DeathSquad.N_SLOT_ITEM[2], Z.car, slot)) or 0
	return (v == 0xFFFFFFFF or v == slot) and 0 or v
end
local function renzu_him(Z: any, L: any): ()
	local p = Z.at
	local req = rz(DeathSquad.N_CREATE_PED_TRACKED[1], DeathSquad.N_CREATE_PED_TRACKED[2], L.key, p.x + 2.5, p.y, p.z + 0.5, p.h)
	if type(req) ~= "number" or req == 0 then NPC.renzu_drop("he himself was refused") Z.rest = 30.0 return end
	Z.req, Z.state, Z.t = req, "him", 0.0
end

function NPC.renzu_plate(Z: any, L: any): ()
	local want = string.gsub(L.car.plate, "%s+", "")
	local buf = buffer.create(64)
	local n = math.clamp(tonumber(rz("VISE::_GET_VEHICLE_PLATE_TEXT", "h,buf,i32->i32", Z.car, buf, 64)) or 0, 0, 32)
	local has = string.gsub(string.match(buffer.readstring(buf, 0, n), "^[%w%s]*") or "", "%s+", "")
	if has == want then return end
	rz("VISE::_SET_VEHICLE_PLATE_TEXT", "h,buf->b", Z.car, buffer.fromstring(L.car.plate .. "\0"))
	Z.plates = (Z.plates or 0) + 1
	
end
function STEP.parts(Z: any, L: any, dt: number): ()
	Z.n += 1
	local W = Z.work
	if Z.n < 7 then return end
	if not W then

		local V = Z.version or { i = 0, wait = 0, said = {} }
		Z.version = V
		if V.wait > 0 then V.wait -= 1 return end
		local want = 0
		for _, q in L.car.parts do if q[1] == PAINT4 then want = q[2] end end
		local has = slot_now(Z, PAINT4)
		if V.i > 0 and V.i <= #L.car.presets then V.said[#V.said + 1] = string.format("%08X: %08X", L.car.presets[V.i], has) end
		if has ~= want and V.i < #L.car.presets then
			V.i += 1
			rz("VEHICLE::_APPLY_VEHICLE_PRESET_BY_HASH", "h,u32->", Z.car, L.car.presets[V.i])
			V.wait = 10
			return
		end
		local said = table.concat(V.said, ", ")
		
		W = { list = {}, i = 0, look = 1, wrong = {}, wait = 0 }
		local his = {}
		for _, q in L.car.parts do his[q[1]] = q[2] end
		for h in string.gmatch(CAR_SLOTS, "%x+") do
			local s = tonumber(h, 16) :: number
			if not his[s] then W.list[#W.list + 1] = { s, 0 } end
		end
		for _, q in L.car.parts do if not PAINT[q[1]] then W.list[#W.list + 1] = { q[1], q[2] } end end
		for _, q in L.car.parts do if PAINT[q[1]] then W.list[#W.list + 1] = { q[1], q[2] } end end
		Z.work, W.rims = W, slot_now(Z, RIMS)

		NPC.renzu_plate(Z, L)
		rz("VEHICLE::SET_VEHICLE_DIRT_LEVEL", "h,f32->", Z.car, 0.0)
	end
	if W.wait > 0 then W.wait -= 1 return end
	if not W.fix then
		for _ = 1, 20 do
			W.i += 1
			local q = W.list[W.i]
			if not q then break end
			local cur = slot_now(Z, q[1])
			if cur ~= q[2] and not (q[1] == 0x90C4FF07 and W.look > 1) then W.wrong[#W.wrong + 1] = { q[1], q[2], cur } end
		end
		if W.i < #W.list then return end
		local t = {}
		for _, q in W.wrong do t[#t + 1] = string.format("%08X %08X->%08X", q[1], q[3], q[2]) end
		for from = 1, math.max(1, #t), 8 do
			local line = table.concat(t, ", ", from, math.min(#t, from + 7))
			
		end
		if #W.wrong == 0 or W.look > 5 then
			if slot_now(Z, RIMS) == 0 and W.rims ~= 0 then rz("VEHICLE::_ADD_MOD_ITEM_TO_VEHICLE", "h,u32,b->", Z.car, W.rims, false) end
			Z.work, Z.version = nil, nil
			renzu_him(Z, L)
			return
		end
		W.fix = 0
		return
	end
	W.fix += 1
	local q = W.wrong[W.fix]
	if not q then
		W.fix, W.i, W.wrong, W.look, W.wait = nil, 0, {}, W.look + 1, 36
		return
	end
	local cur = slot_now(Z, q[1])
	if cur == q[2] then return end
	if cur ~= 0 then rz("VEHICLE::_REMOVE_MOD_ITEM_FROM_VEHICLE", "h,u32->", Z.car, cur) end
	if q[2] ~= 0 then rz("VEHICLE::_ADD_MOD_ITEM_TO_VEHICLE", "h,u32,b->", Z.car, q[2], false) end
	W.wait = 2
end
local function renzu_sits(Z: any): boolean return rz("PED::IS_PED_IN_VEHICLE", "h,h,b,b,b->b", Z.ped, Z.car, false, false, false) == true end
function STEP.him(Z: any, L: any, dt: number): ()
	local e = made(Z, dt)
	if e == nil then return end
	if not e then NPC.renzu_drop("he himself did not come") Z.rest = 30.0 return end
	Z.ped, Z.state, Z.n = e, "seat", 0
	rz("ENTITY::SET_ENTITY_AS_MISSION_ENTITY", "h,b,b->", e, true, true)
	NPC.renzu_safe()
	rz(DeathSquad.N_SET_PED_INTO_VEH[1], DeathSquad.N_SET_PED_INTO_VEH[2], e, Z.car, -1)
	Props.show(e, true)
end
function STEP.seat(Z: any): ()
	Z.n += 1
	if Z.n <= 4 then rz("WEAPON::_REMOVE_PED_WEAPONS_OF_TYPE", "h,i32,u64->", Z.ped, Z.n, 0) end
	if Z.n < 30 then return end
	local p = Z.at
	local hx, hy, hz = nat(N.GET_ENTITY_COORDS, Z.ped, true)
	local cx, cy, cz = nat(N.GET_ENTITY_COORDS, Z.car, true)
	if type(hx) ~= "number" or type(cx) ~= "number" then return end
	local dx, dy, dz = p.x - hx, p.y - hy, p.z - hz
	local fits = renzu_sits(Z) and dx * dx + dy * dy < 4.0 and math.abs(dz) < 1.2
	if not fits then dx, dy, dz = 0.0, 0.0, 0.0 end
	Z.spot = { x = cx + dx, y = cy + dy, z = cz + dz }
	nat(N.SET_COORDS, Z.car, Z.spot.x, Z.spot.y, Z.spot.z, false, false, false, 0.0)
	nat(N.SET_ENTITY_HEADING, Z.car, p.h)
	Props.hold(Z.car, true)
	Z.spot.x, Z.spot.y, Z.spot.z = nat(N.GET_ENTITY_COORDS, Z.car, true)
	Z.state, Z.dress, Z.look = "dress", nil, 0.0
	
end
function STEP.dress(Z: any, L: any, dt: number): ()
	if not renzu_dress(Z, L, dt) then return end
	if Z.coll then rz("MISC::_RELEASE_OUTFIT_COLLECTION", "i32->", Z.coll) end
	Z.coll, Z.dress, Z.state = nil, nil, "there"
end
function STEP.there(): () end

local OUT, CLOSE, AWAY = 6.0, 1.9, 70.0
local function beside(Z: any, x: number, y: number, z: number): number
	local p = Z.spot
	local dx, dy, s, c = x - p.x, y - p.y, math.sin(Z.at.h), math.cos(Z.at.h)
	local along, across = math.abs(-dx * s + dy * c) - 2.4, math.abs(dx * c + dy * s) - 1.1
	local up = math.max(0.0, math.abs(z - p.z - 0.5) - 1.0)
	return math.sqrt(math.max(0.0, along) ^ 2 + math.max(0.0, across) ^ 2 + up ^ 2)
end

local function aims_at(Z: any): boolean
	local cx, cy, cz = nat(N.CAM_COORD)
	local ok, pitch, _, yaw = pcall(nat, N.CAM_ROT, 2)
	if type(cx) ~= "number" or not ok or type(pitch) ~= "number" or type(yaw) ~= "number" then return false end
	if math.abs(yaw) > 6.3 or math.abs(pitch) > 1.6 then pitch, yaw = math.rad(pitch), math.rad(yaw) end
	local vx, vy, vz = -math.sin(yaw) * math.cos(pitch), math.cos(yaw) * math.cos(pitch), math.sin(pitch)
	local p, s, c = Z.spot, math.sin(Z.at.h), math.cos(Z.at.h)
	local dx, dy, dz = cx - p.x, cy - p.y, cz - p.z
	local from = { dx * c + dy * s, -dx * s + dy * c, dz }
	local way = { vx * c + vy * s, -vx * s + vy * c, vz }
	local low, high, t0, t1 = { -1.25, -2.55, -0.7 }, { 1.25, 2.55, 1.35 }, 0.0, 150.0
	for k = 1, 3 do
		if math.abs(way[k]) < 1e-5 then
			if from[k] < low[k] or from[k] > high[k] then return false end
		else
			local a, b = (low[k] - from[k]) / way[k], (high[k] - from[k]) / way[k]
			t0, t1 = math.max(t0, math.min(a, b)), math.min(t1, math.max(a, b))
		end
	end
	return t0 <= t1
end
local ATTACK = { 0x07CE1E61, 0xB2F377E8, vise.joaat("INPUT_MELEE_ATTACK_LIGHT"), vise.joaat("INPUT_MELEE_ATTACK_HEAVY"), vise.joaat("INPUT_MELEE_ATTACK") }
local function strikes(): string?
	if Input.key_just("LMB") then return "mouse" end
	for _, k in ATTACK do
		if rz("PAD::IS_CONTROL_JUST_PRESSED", "i32,u32->b", 0, k) == true then return string.format("control %08X", k) end
	end
	if Input.pad_just("B") or Input.pad_just("RT") or Input.pad_just("R2") then return "pad" end
	return nil
end
local told = 0
function NPC.renzu_hit(Z: any, her: any, x: number, y: number, z: number, d: number, dt: number): string?
	Z.calm = (Z.calm or 0.0) + dt
	if rz("PED::IS_PED_SHOOTING", "h->b", her) == true then
		local on = aims_at(Z)
		if not Z.was_shot then
			told += 1
			
		end
		Z.was_shot = true
		if on then return "she shot at him" end
	else Z.was_shot = false end
	local near = beside(Z, x, y, z)
	if near < CLOSE and Z.calm > 0.5 and require("ZED_Core/ZED_Shop").YAS.list == nil and nat(SLOW.N_IN_VEHICLE, her, false) ~= true then
		if rz("PED::IS_PED_IN_MELEE_COMBAT", "h->b", her) == true and rz("PED::GET_MELEE_TARGET_FOR_PED", "h->h", her) == Z.ped then return "she punched him" end

		local acts = rz("PED::IS_PED_PERFORMING_MELEE_ACTION", "h,i32,u32->b", her, 0, 0) == true
		local how = strikes()
		if how then
			local h = tonumber(nat(N.GET_ENTITY_HEADING, her)) or 0.0
			local dx, dy = Z.spot.x - x, Z.spot.y - y
			local facing = (-math.sin(h) * dx + math.cos(h) * dy) / math.max(0.01, math.sqrt(dx * dx + dy * dy))
			if near < 1.5 and facing > 0.1 then Z.swing = { t = 1.0, how = how, acts = Z.acted == true } end
		end
		Z.acted = acts
		local W = Z.swing
		if W then
			W.t -= dt
			local melee = rz("PED::IS_PED_IN_MELEE_COMBAT", "h->b", her) == true
			local hit = melee and "melee combat" or acts and not W.acts and "a melee action" or nil
			if hit or W.t <= 0 then
				Z.swing = nil
				told += 1
				
				if hit then return "she punched his car" end
			end
		end
	else Z.swing = nil end
	Z.smell = (Z.smell or 0.0) - dt
	if Z.smell <= 0 and d < 60.0 then
		Z.smell = 0.1
		local p = Z.spot
		if rz("0x27D3446F29D227B9", "i32,v3,f32->b", -1, p.x, p.y, p.z, 4.5) == true then return "a blast at his car" end
		if (tonumber(rz("FIRE::GET_NUMBER_OF_FIRES_IN_RANGE", "v3,f32->i32", p.x, p.y, p.z, 3.0)) or 0) > 0 then return "fire at his car" end
	end
	return nil
end

local FIGHT_ON = { 7, 16, 17, 23, 38, 42, 43, 48, 50, 54, 85 }
local FIGHT_OFF = { 8, 13, 15, 19, 22, 25, 64, 65, 76, 78, 90, 102, 115, 122, 123, 124, 145, 161 }
local FIGHT_NUMBERS = { { 7, 0.0 }, { 8, 0.0 }, { 12, 0.0 }, { 44, 0.0 }, { 48, -1.0 }, { 50, -1.0 }, { 55, 0.0 }, { 61, 0.0 }, { 62, 0.0 }, { 69, 0.0 } }

local STRONG = { 31, 32, 25, 26, 1, 2, 19, 20 }
local function renzu_ranks(him: any): string
	local out = {}
	for i, k in STRONG do out[i] = k .. "=" .. tostring(rz("ATTRIBUTE::GET_ATTRIBUTE_RANK", "h,i32->i32", him, k)) end
	return table.concat(out, " ")
end
local function renzu_strong(Z: any, skill: number): ()
	local her = nat(N.PLAYER_PED_ID)
	if not there(her) then return end
	Z.ranks = renzu_ranks(Z.ped)
	for _, k in STRONG do
		local hers = tonumber(rz("ATTRIBUTE::GET_ATTRIBUTE_RANK", "h,i32->i32", her, k)) or 0
		local want = (k == 25 or k == 26) and hers or math.max(hers, math.floor(100 * skill))
		if want > 0 and want <= 1000 then rz("ATTRIBUTE::SET_ATTRIBUTE_BASE_RANK", "h,i32,i32->", Z.ped, k, want) end
	end
	local moves, his = nil :: any, rz("PED::_GET_PED_BRAWLING_STYLE", "h->u32", Z.ped)
	if CFG.renzu_her_moves ~= false then moves = rz("PED::_GET_PED_BRAWLING_STYLE", "h->u32", her) end
	if type(moves) == "number" and moves ~= 0 and moves ~= his then rz("PED::_SET_PED_BRAWLING_STYLE", "h,u32->", Z.ped, moves) end
	
	
end
local function renzu_fists(Z: any): ()
	local skill = math.clamp(tonumber(CFG.renzu_fist_skill) or 1.0, 0.0, 1.0)
	rz("PED::SET_PED_COMBAT_ABILITY", "h,i32->", Z.ped, skill > 0.66 and 2 or skill > 0.33 and 1 or 0)
	rz("PED::SET_COMBAT_FLOAT", "h,i32,f32->", Z.ped, 20, skill)
	rz("PED::SET_PED_COMBAT_MOVEMENT", "h,i32->", Z.ped, 2)
	rz("PED::SET_PED_COMBAT_RANGE", "h,i32->", Z.ped, 0)
	rz("PED::SET_PED_TARGET_LOSS_RESPONSE", "h,i32->", Z.ped, 1)
	for _, v in FIGHT_ON do rz("PED::SET_PED_COMBAT_ATTRIBUTES", "h,i32,b->", Z.ped, v, true) end
	for _, v in FIGHT_OFF do rz("PED::SET_PED_COMBAT_ATTRIBUTES", "h,i32,b->", Z.ped, v, false) end
	for _, v in FIGHT_NUMBERS do rz("PED::SET_COMBAT_FLOAT", "h,i32,f32->", Z.ped, v[1], v[2]) end
	Z.fists = (tonumber(Z.fists) or 0) + 1
	if Z.fists == 1 then renzu_strong(Z, skill)
	elseif Z.fists == 2 then
		local style, now = false, ""
		
	end
end

local FALLS = 0x3EFFF
local function renzu_firm(him: any): ()
	rz("PED::SET_PED_CAN_RAGDOLL", "h,b->", him, false)
	rz("PED::SET_PED_CAN_RAGDOLL_FROM_PLAYER_IMPACT", "h,b->", him, false)
	rz("PED::SET_RAGDOLL_BLOCKING_FLAGS", "h,i32->", him, FALLS)
end
NPC.renzu_firm = renzu_firm
local function renzu_lies(Z: any, dt: number): boolean
	local how = NPC.falls(Z.ped) and "ragdoll" or nat(N.INCAPACITATED, Z.ped) == true and "incapacitated" or nil
	if how then
		if not Z.lies then
			Z.downs = (Z.downs or 0) + 1
			
		end
		Z.lies = 0.0
		return true
	end
	if Z.lies then
		Z.lies += dt
		if Z.lies < 1.2 then return true end
		Z.lies, Z.way, Z.order, Z.retell = nil, nil, 0.0, true
	end
	if CFG.renzu_stands ~= false then renzu_firm(Z.ped) end
	return false
end

local function renzu_no_gun(Z: any): ()
	local off = CFG.renzu_only_fists ~= false
	local was = nil :: any
	if Z.no_gun == nil then was = rz("PED::_GET_PED_COMBAT_ATTRIBUTE", "h,i32->b", Z.ped, 134) end
	rz("PED::SET_PED_COMBAT_ATTRIBUTES", "h,i32,b->", Z.ped, 134, not off)
	if off then rz("PED::SET_PED_COMBAT_ATTRIBUTES", "h,i32,b->", Z.ped, 6, false) end
	rz("PED::SET_PED_CONFIG_FLAG", "h,i32,b->", Z.ped, 197, off and not Z.strip)
	if Z.no_gun ~= nil then return end
	Z.no_gun = off
	local now = rz("PED::_GET_PED_COMBAT_ATTRIBUTE", "h,i32->b", Z.ped, 134)
	
end
local function renzu_hands(Z: any, dt: number): boolean
	if CFG.renzu_only_fists == false then return false end
	if Z.strip then
		Z.strip += 1
		if Z.strip <= 4 then rz("WEAPON::_REMOVE_PED_WEAPONS_OF_TYPE", "h,i32,u64->", Z.ped, Z.strip, 0) return true end
		Z.strip = nil
		nat(N.SET_CURRENT_WEAPON, Z.ped, tonumber(nat(N.UNARMED_HASH, Z.ped)) or 0xA2719263, true, 0, false, false, 0)
		renzu_no_gun(Z)
		Z.order, Z.retell = 0.0, true
		return false
	end
	Z.hands = (Z.hands or 0.0) - dt
	if Z.hands > 0 then return false end
	Z.hands = 0.25
	local out = buffer.create(8)
	local got = rz("WEAPON::GET_CURRENT_PED_WEAPON", "h,buf,i32,b->b", Z.ped, out, 0, true)
	local w = got ~= nil and buffer.readu32(out, 0) or 0
	if w == 0 or w == 0xA2719263 or w == 0x5595784F then return false end
	Z.strip, Z.hands = 0, 1.0
	rz("PED::SET_PED_CONFIG_FLAG", "h,i32,b->", Z.ped, 197, false)
	
	return true
end
local function renzu_attack(Z: any, her: any): ()
	rz("TASK::TASK_COMBAT_PED", "h,h,u32,i32,i32,i32->", Z.ped, her, 0, 16, 0, 0)
	renzu_fists(Z)
	renzu_no_gun(Z)
	Z.order, Z.way = 1.0, "hits"
end

local BESIDE, LOST = 3.0, 4.5
local function renzu_chase(Z: any, her: any): ()
	rz("TASK::TASK_FOLLOW_TO_OFFSET_OF_ENTITY", "h,h,v3,f32,i32,f32,b,b,b,b,b->", Z.ped, her, 0.0, 0.5, 0.0, math.clamp(tonumber(CFG.renzu_chase_speed) or 3.0, 1.0, 3.0), -1, 0.75, true, false, false, false, false)
	Z.order, Z.way = 1.0, "runs"
end

local function secs(v: any, most: number): number return math.clamp(tonumber(v) or 0.0, 0.0, most) end
local function renzu_rows(scenario: string): { any }
	local out = {}
	for _, q in type(CFG.renzu_lines) == "table" and CFG.renzu_lines or {} do
		if type(q) == "table" and q.scenario == scenario and type(q.file) == "string" then out[#out + 1] = q end
	end
	return out
end

function NPC.renzu_plan(scenario: string): (number, number)
	local t, get_out, chase = 0.0, nil :: number?, nil :: number?
	for _, q in renzu_rows(scenario) do
		t += secs(q.delay, 60.0)
		if not get_out and type(q.get_out) == "number" then get_out = t + secs(q.get_out, 60.0) end
		if not chase and type(q.chase) == "number" then chase = t + secs(q.chase, 60.0) end
		t += secs(q.length, 30.0)
	end
	return get_out or 0.0, chase or 0.0
end
local CATEGORY: { [string]: string } = { ["she shot at him"] = "shot", ["she punched him"] = "punched", ["she punched his car"] = "punched", ["a blast at his car"] = "bombed", ["fire at his car"] = "burned" }

local FRONTS = { { file = "_WALL", x = -1212.5, loud = 0.4 }, { file = "_STREET", x = -1188.0, loud = 0.45 } }
function NPC.renzu_say(Z: any, category: string): ()
	local lines = renzu_rows(category)
	if #lines == 0 or CFG.renzu_voice == false then return end
	Z.talk = { name = category, lines = lines, i = 0, t = secs(lines[1].delay, 60.0) }
end
function NPC.renzu_talk(Z: any, d: number, dt: number): ()
	local T, him = Z.talk, Z.ped
	if not T then return end
	T.t -= dt
	if T.t > 0 then return end
	T.i += 1
	local q = T.lines[T.i]
	if not q or not there(him) then Z.talk = nil return end
	local length, after = secs(q.length, 30.0), T.lines[T.i + 1]
	local gap = after and secs(after.delay, 60.0) or 0.0
	T.t = length + gap

	local heard = require("ZED_Core/ZED_Sound").voice(q.file, function()
		if not there(him) then return nil end
		local x, y, z = nat(N.GET_ENTITY_COORDS, him, true)
		if type(x) ~= "number" then return nil end
		return x, y, z + 0.6
	end, (tonumber(CFG.renzu_voice_volume) or 1.0) * (tonumber(q.volume) or 1.0), CFG.renzu_voice_8d ~= false and FRONTS or nil, q.near, q.far)
	local red = tostring(CFG.renzu_name_color or "")
	local name = red ~= "" and red .. "Renzu:~s~" or "Renzu:"
	local shown = nil
	if d < 50.0 and type(q.text) == "string" and q.text ~= "" then shown = rz("VISE::_SHOW_SUBTITLE", "buf,i32->u32", buffer.fromstring(name .. " " .. q.text .. "\0"), math.floor((length + 0.35) * 1000)) end
	
end

local function renzu_mute(him: any): ()
	rz("AUDIO::STOP_PED_SPEAKING", "h,b->", him, true)
	rz("AUDIO::DISABLE_PED_PAIN_AUDIO", "h,b->", him, true)
end
NPC.renzu_mute = renzu_mute
local function renzu_hush(Z: any, dt: number): ()
	Z.hush = (Z.hush or 0.0) - dt
	if Z.hush > 0 then return end
	Z.hush = 0.1
	if rz("AUDIO::IS_ANY_SPEECH_PLAYING", "h->b", Z.ped) == true then rz("AUDIO::STOP_CURRENT_PLAYING_SPEECH", "h,i32->", Z.ped, 0) end
end
function NPC.renzu_angry(Z: any, her: any, why: string): ()
	local scenario = CATEGORY[why] or ""
	local get_out, chase = NPC.renzu_plan(scenario)
	
	Z.state, Z.t, Z.chase = "provoked", get_out, chase
	NPC.renzu_say(Z, scenario)
end

function STEP.provoked(Z: any, L: any, dt: number, d: number, her: any): ()
	Z.t -= dt
	if Z.t > 0 then return end
	Z.state, Z.t, Z.order, Z.gone = "out", 0.0, 0.0, 0.0
	rz("ENTITY::CLEAR_ENTITY_LAST_DAMAGE_ENTITY", "h->", her)
	Z.health, Z.hurt, Z.mark_t, Z.missed = nil, nil, nil, 0
	rz("VEHICLE::SET_VEHICLE_DOORS_LOCKED", "h,i32->", Z.car, 1)
	nat(N.SET_CURRENT_WEAPON, Z.ped, tonumber(nat(N.UNARMED_HASH, Z.ped)) or 0xA2719263, true, 0, false, false, 0)
	NPC.brave(Z.ped)
	renzu_no_gun(Z)
	Z.way, Z.lies, Z.downs = nil, nil, 0
	rz(DeathSquad.N_TASK_LEAVE_ANY_VEHICLE[1], DeathSquad.N_TASK_LEAVE_ANY_VEHICLE[2], Z.ped, 0, 0)
end
local function her_dead(her: any): boolean return dead(her) == true end
function STEP.out(Z: any, L: any, dt: number, d: number, her: any): ()
	Z.t += dt
	local inside = renzu_sits(Z)
	if inside and Z.t < OUT or not inside and renzu_lies(Z, dt) then return end
	if inside then
		nat(N.CLEAR_TASKS, Z.ped, false, false)
		nat(N.SET_COORDS, Z.ped, Z.spot.x - math.cos(Z.at.h) * 1.8, Z.spot.y - math.sin(Z.at.h) * 1.8, Z.spot.z + 0.2, false, false, false, 0.0)
	elseif Z.t < 0.5 then return end
	Z.state, Z.t = "stares", math.max(0.0, Z.chase or 0.0)
	if Z.t > 0 then rz("TASK::TASK_TURN_PED_TO_FACE_ENTITY", "h,h,i32,f32,f32,f32->", Z.ped, her, math.floor(Z.t * 1000) + 500, 0.0, 0.0, 0.0) end
end
function STEP.stares(Z: any, L: any, dt: number, d: number, her: any): ()
	Z.t -= dt
	if renzu_lies(Z, dt) then return end
	if Z.t > 0 then return end
	
	Z.state, Z.t, Z.order, Z.way = "fight", 0.0, 0.0, nil
end

local TOGETHER = 0.25
local function renzu_landed(Z: any, her: any, apart: number, dt: number): number?
	local now = tonumber(rz("ENTITY::GET_ENTITY_HEALTH", "h->i32", her))
	if not now then return nil end
	local lost = Z.health and Z.health - now or 0
	Z.health = now
	if lost > 0 then Z.hurt = { t = TOGETHER, n = lost } elseif Z.hurt then
		Z.hurt.t -= dt
		if Z.hurt.t <= 0 then Z.hurt = nil end
	end
	if rz("0xEEBC537984918413", "h,h,b,b->b", her, Z.ped, true, false) ~= true then Z.mark_t = nil return nil end
	if Z.hurt and apart < 3.0 then return Z.hurt.n end
	Z.mark_t = (Z.mark_t or 0.0) + dt
	if Z.mark_t > TOGETHER then
		Z.mark_t = nil
		rz("ENTITY::CLEAR_ENTITY_LAST_DAMAGE_ENTITY", "h->", her)
		Z.missed = (Z.missed or 0) + 1
		
	end
	return nil
end
function STEP.fight(Z: any, L: any, dt: number, d: number, her: any): ()
	Z.t += dt
	local lies = renzu_lies(Z, dt)
	if not lies then renzu_hands(Z, dt) end
	if her_dead(her) then
		Z.gone += dt
		if Z.gone < 4.0 then return end
	else
		local hx, hy, hz = nat(N.GET_ENTITY_COORDS, Z.ped, true)
		local x, y, z = nat(N.GET_ENTITY_COORDS, her, true)
		local apart = type(hx) == "number" and type(x) == "number" and dist(x, y, z, hx, hy, hz) or 0.0
		local cost = CFG.renzu_one_punch ~= false and renzu_landed(Z, her, apart, dt) or nil
		if cost then
			
			rz("ENTITY::SET_ENTITY_HEALTH", "h,i32,h,b,b->", her, 0, Z.ped, false, false)
			NPC.renzu_say(Z, "killed")
			return
		end
		Z.gone = (d > AWAY or apart > AWAY) and Z.gone + dt or 0.0
		if Z.gone < 3.0 then
			Z.order -= dt
			Z.tell = (Z.tell or 0.0) + dt
			if Z.tell >= 5.0 then
				Z.tell = 0.0
				
				
			end
			if lies or Z.strip then return end
			local runs = apart > (Z.way == "hits" and LOST or BESIDE)
			if runs then
				if Z.way ~= "runs" or Z.order <= 0 then renzu_chase(Z, her) end
			elseif Z.way ~= "hits" or Z.order <= 0 then
				if Z.way ~= "hits" or Z.retell or rz("PED::IS_PED_IN_COMBAT", "h,h->b", Z.ped, her) ~= true then renzu_attack(Z, her)
				else
					Z.order = 1.0
					renzu_fists(Z)
					renzu_no_gun(Z)
				end
				Z.retell = nil
			end
			return
		end
	end
	
	Z.state, Z.t, Z.order, Z.gone = "back", 0.0, 0.0, 0.0
	nat(N.CLEAR_TASKS_SOFT, Z.ped, false, false)
	rz("VEHICLE::SET_VEHICLE_DOORS_LOCKED", "h,i32->", Z.car, 1)
end
function STEP.back(Z: any, L: any, dt: number): ()
	Z.t += dt
	if Z.t < 30.0 and renzu_lies(Z, dt) then return end
	renzu_hands(Z, dt)
	Z.order -= dt
	local sits = renzu_sits(Z)
	if not sits and Z.t > 30.0 then
		rz(DeathSquad.N_SET_PED_INTO_VEH[1], DeathSquad.N_SET_PED_INTO_VEH[2], Z.ped, Z.car, -1)
		sits = true
	end
	if sits then
		Z.state, Z.calm, Z.shot = "there", 0.0, 0.0
		NPC.renzu_safe()
		NPC.renzu_say(Z, "back")
		
	elseif Z.order <= 0 then
		Z.order = 10.0
		rz("TASK::TASK_ENTER_VEHICLE", "h,h,i32,i32,f32,i32->", Z.ped, Z.car, 20000, -1, 2.0, 0)
	end
end

local OPENS, SHUTS = 1.15, 0.85
local lid_clock = 0.0
local function lid_ratio(Z: any, door: number): number return tonumber(rz("VEHICLE::GET_VEHICLE_DOOR_ANGLE_RATIO", "h,i32->f32", Z.car, door)) or 0.0 end
local function renzu_lid(Z: any, dt: number): ()
	lid_clock += dt
	local M = Z.moves
	if not M then return end
	if not M.go then
		M.wait = (M.wait or 0.0) + dt
		if M.wait > 12.0 then Z.moves = nil end
		return
	end
	M.t += dt
	local k = math.clamp(M.t / (M.open and OPENS or SHUTS), 0.0, 1.0)
	if M.free then
		local r = lid_ratio(Z, M.door)
		if M.t < 3.0 and (M.open and r < 0.97 or not M.open and r > 0.02) then return end
		Z.loose = nil
		Props.hold(Z.car, true)
		nat(N.SET_COORDS, Z.car, Z.spot.x, Z.spot.y, Z.spot.z, false, false, false, 0.0)
		nat(N.SET_ENTITY_HEADING, Z.car, Z.at.h)
		Z.moves = nil
		return
	end

	local want = M.open and 1.0 - (1.0 - k) ^ 2.2 or 1.0 - k ^ 1.8
	want = M.from + ((M.open and 1.0 or 0.0) - M.from) * (M.open and want or 1.0 - want)
	rz("VEHICLE::SET_VEHICLE_DOOR_CONTROL", "h,i32,i32,f32->", Z.car, M.door, 1, want)
	if not M.seen and math.abs(want - M.from) > 0.45 then
		M.seen = true
		local r = lid_ratio(Z, M.door)
		local follows = math.abs(r - want) < 0.25
		
		if not follows then
			M.free, M.t = true, 0.0
			Z.loose = { t = 0.0, z = Z.spot.z, still = 0.0, lid = true }
			rz("VEHICLE::SET_VEHICLE_HANDBRAKE", "h,b->", Z.car, true)
			Props.hold(Z.car, false)
			if M.open then rz("VEHICLE::SET_VEHICLE_DOOR_OPEN", "h,i32,b,b->", Z.car, M.door, false, false)
			else rz("VEHICLE::SET_VEHICLE_DOOR_SHUT", "h,i32,b->", Z.car, M.door, false) end
			return
		end
	end
	if k < 1.0 then return end
	if not M.open then rz("VEHICLE::SET_VEHICLE_DOOR_SHUT", "h,i32,b->", Z.car, M.door, true) end
	Z.moves = nil
end
local function renzu_trunk(Z: any, x: number, y: number, z: number, dt: number): ()
	if CFG.renzu_trunk == false then return end
	local CustomPrompt, Prompts = require("ZED_Core/ZED_CustomPrompt"), require("ZED_Core/ZED_Prompts")
	if not Z.lids then
		Z.lids = {}
		for _, door in { 5, 4 } do Z.lids[door] = rz("VEHICLE::_DOES_VEHICLE_HAVE_DOOR", "h,i32->b", Z.car, door) == true end
		
	end
	local fx, fy, p = -math.sin(Z.at.h), math.cos(Z.at.h), Z.spot
	Z.counter = nil
	local best, near = nil :: any, 1.8
	for door, has in pairs(Z.lids) do
		local k = (door == 5 and NPC.SAVED.renzu.car.trunk ~= "front") and -2.6 or 2.25
		local d = dist(x, y, z, p.x + fx * k, p.y + fy * k, p.z + 0.6)
		if has and d < near then best, near = { door = door, x = p.x + fx * k, y = p.y + fy * k }, d end
	end
	if not best then
		if Z.lid then CustomPrompt.drop("renzu_trunk") end
		Z.lid = nil
		return
	end
	Z.lid = best.door
	if Z.moves or require("ZED_Core/ZED_Shop").YAS.busy then CustomPrompt.drop("renzu_trunk") return end
	local open = lid_ratio(Z, best.door) > 0.3

	local Shop = require("ZED_Core/ZED_Shop")
	Z.counter = { x = best.x, y = best.y, z = p.z, m = near, open = open }
	if Shop.YAS.list ~= nil and Input.device() == "pad" then CustomPrompt.drop("renzu_trunk") return end
	local word = open and "trunk_shut" or "trunk_open"
	if not CustomPrompt.show("renzu_trunk", 1, { x = best.x, y = best.y, z = p.z, h = 0.0, grey = Prompts.faded(word) }, 0.0, 0.5, Prompts.get(word), dt) then return end
	NPC.renzu_move_lid(Z, best, not open)
end
function NPC.renzu_move_lid(Z: any, best: any, up: boolean, alone: boolean?): ()
	local p = Z.spot
	local M = { door = best.door, open = up, t = 0.0, from = lid_ratio(Z, best.door), go = false }
	Z.moves = M
	local her = alone ~= true and player() or nil
	if CFG.card_animations == false or not her then M.go = true return end

	Animation.lift(her, { point = { x = best.x, y = best.y, z = p.z + 0.35 }, clock = function(): number return lid_clock end, touch = function() M.go = true end,
		done = function(ok: boolean) if not M.go and Z.moves == M then Z.moves = nil end end })
end

function NPC.renzu_kit(): any
	local Z = NPC.RENZU
	if not Z.settled or not Z.spot or not there(Z.car) then return nil end
	local p, k = Z.spot, 1.86 + 0.57
	if not Z.kit or Z.kit.from ~= p.z then
		Z.kit = { x = p.x - math.sin(Z.at.h) * k, y = p.y + math.cos(Z.at.h) * k, z = p.z + 0.64, h = (Z.at.h + math.pi) % (2 * math.pi), floor = p.z + 0.17, from = p.z }
	end
	return Z.kit
end
function NPC.renzu_ajar(): boolean
	local Z = NPC.RENZU
	return Z.moves ~= nil or there(Z.car) and lid_ratio(Z, Z.lids and Z.lids[5] and 5 or 4) > 0.03
end
function NPC.renzu_sells(): boolean return CFG.shop_in_trunk ~= false and CFG.renzu ~= false and CFG.renzu_trunk ~= false end
local function renzu_lid_alone(Z: any, d: number, dt: number): ()
	Z.left = d > 6.0 and (Z.left or 0.0) + dt or 0.0
	if Z.left < 1.0 or Z.moves or not Z.lids or d > 60.0 then return end
	Z.left = -4.0
	for door, has in pairs(Z.lids) do
		if has and lid_ratio(Z, door) > 0.3 then NPC.renzu_move_lid(Z, { door = door, x = 0.0, y = 0.0 }, false, true) return end
	end
end

local LIFT = 0.12
local function renzu_wake(Z: any): ()
	Props.hold(Z.car, false)
	rz("0x09931CBB0403BB8C", "h,b->", Z.car, true)
	rz("0x0F1DF8CF8EFCEE52", "h->", Z.car)
end
local function renzu_settle(Z: any, dt: number, d: number): ()
	if Z.moves then return end
	if Z.settled and not Z.loose then
		if not Z.hangs or Z.hangs > 2 or d > 40.0 then return end
		Z.hang_t = (Z.hang_t or 0.0) + dt
		if Z.hang_t < 30.0 then return end
		Z.hang_t = 0.0
	end
	if not Z.loose then
		if rz("ENTITY::HAS_COLLISION_LOADED_AROUND_ENTITY", "h->b", Z.car) ~= true then return end
		Z.loose = { t = 0.0, z = Z.spot.z, still = 0.0, kick = 0.0 }
		rz("VEHICLE::SET_VEHICLE_HANDBRAKE", "h,b->", Z.car, true)
		Props.hold(Z.car, false)
		nat(N.SET_COORDS, Z.car, Z.spot.x, Z.spot.y, Z.spot.z + LIFT, false, false, false, 0.0)
		renzu_wake(Z)
		return
	end
	local W = Z.loose
	W.t += dt
	local x, y, z = nat(N.GET_ENTITY_COORDS, Z.car, true)
	if type(z) ~= "number" then return end
	W.still = math.abs(z - W.z) < 0.002 and W.still + dt or 0.0
	W.z = z
	if not W.fell then
		W.fell = W.t > 0.05 and math.abs(z - Z.spot.z - LIFT) > 0.01
		W.kick += dt
		if not W.fell and W.kick > 0.5 then
			W.kick = 0.0
			if W.t > 1.4 and not W.put then
				W.put = true
				rz("VEHICLE::SET_VEHICLE_ON_GROUND_PROPERLY", "h,b,i32,b->b", Z.car, false, 0, false)
			end
			renzu_wake(Z)
		end
	end
	local off = dist(x, y, z, Z.spot.x, Z.spot.y, Z.spot.z)
	if off < 0.8 and W.t < (W.fell and 5.0 or 3.0) and (not W.fell or W.t < 1.5 or W.still < 0.4) then return end
	Props.hold(Z.car, true)
	Z.loose, Z.settled = nil, true
	if off < 0.8 and W.fell then
		Z.hangs = nil
		
		local more = math.clamp(tonumber(CFG.renzu_car_height) or 0.0, -0.3, 0.3)
		Z.spot.x, Z.spot.y, Z.spot.z = x, y, z + more
		if more == 0.0 then return end
	else
		Z.hangs = (Z.hangs or 0) + 1
		
	end
	nat(N.SET_COORDS, Z.car, Z.spot.x, Z.spot.y, Z.spot.z, false, false, false, 0.0)
	nat(N.SET_ENTITY_HEADING, Z.car, Z.at.h)
end

local function renzu_name(Z: any, d: number, dt: number): ()
	Z.title_t = (Z.title_t or 0.0) - dt
	if Z.title_t > 0 or not Z.ped or d > 40.0 then return end
	Z.title_t = 2.0
	local words = string.sub(tostring(CFG.renzu_shown_name or ""), 1, 60)
	if words == "" then
		if Z.title then rz("ENTITY::_CLEAR_PROMPT_CHARACTER_HASH_FOR_ENTITY", "h->", Z.ped) end
		Z.title = nil
		return
	end
	local K = NPC.RENZU_TITLE
	if K.words ~= words then
		local ok, key, why = pcall(function() return (vise :: any).gameui.text_key(words) end)
		if not ok or type(key) ~= "number" or key == 0 then
			
			Z.title_t = 30.0
			return
		end
		K.words, K.key = words, key % 4294967296
	end
	local now = rz("ENTITY::_GET_ENTITY_LABEL_HASH", "h->i32", Z.ped)
	if type(now) == "number" and now % 4294967296 == K.key and Z.title == K.key then return end
	Z.title_n = if Z.title == K.key then (Z.title_n or 0) + 1 else 0
	if Z.title_n > 5 then Z.title_t = 30.0 end
	rz("ENTITY::_SET_PROMPT_CHARACTER_HASH_FOR_ENTITY", "h,u32->", Z.ped, K.key)
	
	
	Z.title = K.key
end
NPC.RENZU_TITLE = {} :: any

local function renzu_radio(Z: any, d: number, dt: number): ()
	local Sound = require("ZED_Core/ZED_Sound")
	local far = math.clamp(tonumber(CFG.renzu_radio_far) or 35.0, 8.0, 200.0)
	if CFG.renzu_radio == false or not Z.car or Z.state == "none" or Z.state == "car" or d > far + 10.0 then
		if Z.radio then
			Z.radio = nil
			Sound.radio_stop()
			
		end
		return
	end
	Z.radio_t = (Z.radio_t or 0.0) - dt
	if Z.radio and Sound.radio_plays() or Z.radio_t > 0 or d > far or not Z.settled then return end
	Z.radio_t = 5.0
	if rz("AUDIO::_GET_ENTITY_RADIO_IS_ON", "h,b->b", Z.car, false) == true then rz("AUDIO::_TURN_ENTITY_RADIO_OFF", "h,b->b", Z.car, true) end
	local car = Z.car
	Z.radio = Sound.radio(function()
		if not there(car) then return nil end
		local x, y, z = nat(N.GET_ENTITY_COORDS, car, true)
		if type(x) ~= "number" then return nil end
		return x, y, z + 0.3
	end, tonumber(CFG.renzu_radio_volume) or 0.7, math.clamp(tonumber(CFG.renzu_radio_near) or 3.0, 0.5, 50.0), far, tonumber(CFG.renzu_radio_rest) or 60.0) or nil
end
function NPC.renzu_tick(dt: number): ()
	local Z, L = NPC.RENZU, NPC.SAVED.renzu
	if not vise.native.available() then return end
	if CFG.renzu == false then
		if Z.state ~= "none" then NPC.renzu_drop("switched off") end
		if Z.reserved then Z.reserved = nil renzu_reserve(Z, true) end
		return
	end
	local her = player()
	if not her then return end
	Z.age = (Z.age or 0.0) + dt
	if Z.state == "none" and Z.rest > 0 then Z.rest -= dt return end
	local x, y, z = nat(N.GET_ENTITY_COORDS, her, true)
	if type(x) ~= "number" then return end
	local d = dist(x, y, z, Z.at.x, Z.at.y, Z.at.z)
	if Z.state ~= "none" and d > Z.far then NPC.renzu_drop("she is far away") return end
	if Z.car and not there(Z.car) or Z.ped and not there(Z.ped) then NPC.renzu_drop("the game took him or his car") return end
	NPC.renzu_talk(Z, d, dt)
	renzu_radio(Z, d, dt)
	renzu_name(Z, d, dt)
	if Z.ped and d < 60.0 and CFG.renzu_native_voice ~= true then renzu_hush(Z, dt) end
	if Z.chase and Z.state ~= "stares" then Z.chase -= dt end
	STEP[Z.state](Z, L, dt, d, her)
	if not Z.spot or not Z.car or not Z.ped or Z.state == "none" then return end

	if d < 8.0 then
		if rz("PED::GET_VEHICLE_PED_IS_ENTERING", "h,b->h", her, false) == Z.car then nat(N.CLEAR_TASKS_SOFT, her, false, false) end
		if rz("PED::IS_PED_IN_VEHICLE", "h,h,b,b,b->b", her, Z.car, false, false, false) == true then
			nat(N.CLEAR_TASKS, her, false, false)
			nat(N.SET_COORDS, her, Z.at.x + 2.2, Z.at.y, Z.at.z + 0.3, false, false, false, 0.0)
			
		end
	end
	local out = Z.state == "out" or Z.state == "stares" or Z.state == "fight" or Z.state == "back"
	if Z.state == "there" then
		renzu_settle(Z, dt, d)
		if not Z.loose and d < 120.0 and CFG.renzu_fights ~= false and not SLOW.paused and not her_dead(her) then
			local why = NPC.renzu_hit(Z, her, x, y, z, d, dt)
			if why then
				NPC.renzu_angry(Z, her, why)
				return
			end
		end
	end
	if not out and d < 8.0 and nat(SLOW.N_IN_VEHICLE, her, false) ~= true then renzu_trunk(Z, x, y, z, dt)
	else
		Z.counter = nil
		if Z.lid then
			Z.lid = nil
			require("ZED_Core/ZED_CustomPrompt").drop("renzu_trunk")
		end
	end
	if not out and Z.spot then renzu_lid_alone(Z, d, dt) end
	if Z.car and Z.spot then renzu_lid(Z, dt) end
	if Z.loose then return end
	Z.look -= dt
	if Z.look > 0 then return end
	Z.look = d < 40.0 and 0.25 or 1.0
	Z.again = (Z.again or 0) + 1
	if Z.again % 8 == 0 then NPC.renzu_plate(Z, L) end
	if Z.again % 8 == 0 then NPC.renzu_safe()
	else
		Props.hold(Z.car, true)
		if Z.state ~= "out" and Z.state ~= "back" then rz("VEHICLE::SET_VEHICLE_DOORS_LOCKED", "h,i32->", Z.car, 2) end
	end
	local thief = rz("PED::GET_PEDS_JACKER", "h->h", Z.ped)
	if there(thief) and not out then nat(N.CLEAR_TASKS_SOFT, thief, false, false) end
	if not out and not renzu_sits(Z) then rz(DeathSquad.N_SET_PED_INTO_VEH[1], DeathSquad.N_SET_PED_INTO_VEH[2], Z.ped, Z.car, -1) end
	local cx, cy, cz = nat(N.GET_ENTITY_COORDS, Z.car, true)
	if type(cx) == "number" and dist(cx, cy, cz, Z.spot.x, Z.spot.y, Z.spot.z) > 0.05 then
		nat(N.SET_COORDS, Z.car, Z.spot.x, Z.spot.y, Z.spot.z, false, false, false, 0.0)
		nat(N.SET_ENTITY_HEADING, Z.car, Z.at.h)
	end
end
Core.each_frame(NPC.renzu_tick)

local MARK = { t = 0.0, n = 0, lost = 0, parent = 0x25ED0947, no_world = 0x9048DBB1, image = "ZED_Images/renzu_blip.png",
	aim_parent = 0x1857A152, aim_edge = 0x32850803, aim_no_world = 0x707A120F, hidden = 0xB946AEF0, map_only = 0xB170E8AF, fresh = true, beat = 0.0, styles = {} } :: any
NPC.RENZU.mark = MARK
local function mark_there(): boolean
	local ok, x, y = pcall(vise.native.call, "MAP::GET_BLIP_COORDS", "i32->v3", MARK.id)
	return ok and type(x) == "number" and math.abs(x - MARK.x) < 3.0 and math.abs(y - MARK.y) < 3.0
end
function NPC.renzu_mark_drop(): ()
	if not MARK.id then return end
	if mark_there() then

		if MARK.aim then pcall(vise.native.call, "MAP::BLIP_REMOVE_MODIFIER", "i32,u32->b", MARK.id, MARK.aim_edge) end
		pcall(vise.native.call, "MAP::BLIP_ADD_MODIFIER", "i32,u32->b", MARK.id, MARK.hidden)
		DeathSquad.blip_away(MARK.id)
	end
	
	MARK.id, MARK.lost, MARK.dark = nil, 0, false
end
local function mark_style(aim: boolean): number?
	local size = math.clamp(tonumber(CFG.renzu_blip_size) or 1.0, 0.5, 2.0)
	if MARK.size ~= size then MARK.styles, MARK.size = {}, size end
	local kind = if aim then "zed_renzu_target" else "zed_renzu"
	local parent = if aim then MARK.aim_parent else MARK.parent
	if MARK.styles[kind] then return MARK.styles[kind] end
	local ok, sprite, why = pcall(function() return (vise :: any).gameui.map.sprite_add("zed_renzu", { image = MARK.image, frame = "none" }) end)
	if not ok or type(sprite) ~= "number" or sprite <= 0 then
		
		return nil
	end
	local ok2, style, why2 = pcall(function() return (vise :: any).gameui.map.style_add(kind, { parent = parent, sprite = sprite, sprite_color = 0xFFFFFF, size = size }) end)
	if not ok2 or type(style) ~= "number" or style <= 0 then
		
		return nil
	end
	MARK.styles[kind] = style
	
	return style
end

local function mark_place(): (number, number, number)
	local Z = NPC.RENZU
	if there(Z.ped) then
		local x, y, z = nat(N.GET_ENTITY_COORDS, Z.ped, true)
		if type(x) == "number" and (x ~= 0 or y ~= 0) then return x, y, z end
	end
	return Z.at.x, Z.at.y, Z.at.z
end
local function mark_world(): ()
	local want = CFG.renzu_blip_world == true
	if MARK.world == want then return end
	local ok, done = pcall(vise.native.call, if want then "MAP::BLIP_REMOVE_MODIFIER" else "MAP::BLIP_ADD_MODIFIER", "i32,u32->b", MARK.id, if MARK.aim then MARK.aim_no_world else MARK.no_world)
	MARK.world = want
	
end
local function mark_move(): ()
	local x, y, z = mark_place()
	if math.abs(x - MARK.x) + math.abs(y - MARK.y) + math.abs(z - MARK.z) < 0.05 then return end
	MARK.x, MARK.y, MARK.z = x, y, z
	rz(DeathSquad.N_SET_BLIP_COORDS[1], DeathSquad.N_SET_BLIP_COORDS[2], MARK.id, x, y, z)
end

local function mark_near(): ()
	local far = tonumber(CFG.renzu_blip_near) or 40.0
	local only = false
	if far > 0 and not MARK.aim then
		local x, y, z = nat(N.GET_ENTITY_COORDS, player(), true)
		if type(x) ~= "number" then return end
		only = dist(x, y, z, MARK.x, MARK.y, MARK.z) > far + (if MARK.only then 0.0 else 5.0)
	end
	if MARK.only == only then return end
	MARK.only = only
	local ok, done = pcall(vise.native.call, if only then "MAP::BLIP_ADD_MODIFIER" else "MAP::BLIP_REMOVE_MODIFIER", "i32,u32->b", MARK.id, MARK.map_only)
	
end

local function mark_wanted(): (boolean, boolean)
	local KIT, card = require("ZED_Core/ZED_Shop").KIT, Hud.CARD
	if CFG.kit_required == false then return true, false end
	local seen = CFG.renzu_blip_after_text == false or KIT.drill or (KIT.texted and (MARK.id ~= nil or not card.after and (card.t <= 0 or card.t < card.len)))
	return seen, CFG.renzu_blip_until_drill ~= false and not KIT.drill and not MARK.no_aim
end

local function mark_dark(dark: boolean): ()
	if MARK.dark == dark then return end
	MARK.dark = dark
	pcall(vise.native.call, if dark then "MAP::BLIP_ADD_MODIFIER" else "MAP::BLIP_REMOVE_MODIFIER", "i32,u32->b", MARK.id, MARK.hidden)
end
local function mark_blink(dt: number): ()
	MARK.beat -= dt
	if MARK.beat > 0 then return end
	MARK.beat = math.clamp(tonumber(CFG.renzu_blip_blink_speed) or 0.35, 0.1, 2.0)
	if not Hud.visible() then return end
	MARK.blink -= MARK.beat
	mark_dark(MARK.blink > 0 and not MARK.dark)
	if MARK.blink > 0 then return end
	MARK.blink = nil
	
end
function NPC.renzu_mark(dt: number): ()
	MARK.t -= dt
	if MARK.id and MARK.blink and MARK.lost == 0 then mark_blink(dt) end
	local state = NPC.RENZU.state
	if MARK.id and MARK.lost == 0 and (state == "out" or state == "stares" or state == "fight" or state == "back") then mark_move() end
	if MARK.t > 0 then return end
	MARK.t = 1.0
	if not vise.native.available() then return end
	local seen, aim = mark_wanted()
	if CFG.renzu == false or CFG.renzu_blip == false or not seen then
		NPC.renzu_mark_drop()
		MARK.fresh = true
		return
	end
	if not player() then return end
	if MARK.id and MARK.aim ~= aim then NPC.renzu_mark_drop() end
	if MARK.id then
		if mark_there() then
			MARK.lost = 0
			mark_world()
			mark_move()
			mark_near()
			return
		end
		MARK.lost += 1
		if MARK.lost < 3 then return end
		
		MARK.id, MARK.lost = nil, 0
	end
	if MARK.n >= 5 then return end
	local style = mark_style(aim)
	local x, y, z = mark_place()
	local ok, id = false, nil :: any
	if style then ok, id = pcall(vise.native.call, DeathSquad.N_BLIP_ADD_FOR_COORDS[1], DeathSquad.N_BLIP_ADD_FOR_COORDS[2], style, x, y, z) end
	if not ok or type(id) ~= "number" or id <= 0 then
		MARK.n += 1
		MARK.t = 5.0
		
		if aim and MARK.n >= 3 then MARK.no_aim, MARK.n = true, 0 end
		return
	end
	MARK.id, MARK.n, MARK.x, MARK.y, MARK.z = id, 0, x, y, z
	DeathSquad.going_blips[id] = nil
	MARK.aim, MARK.dark, MARK.only = aim, false, false
	MARK.world = true
	mark_world()
	local edge: any = nil
	if aim then
		local _, done = pcall(vise.native.call, "MAP::BLIP_ADD_MODIFIER", "i32,u32->b", id, MARK.aim_edge)
		edge = done
	end
	mark_near()
	if MARK.fresh then
		local long = math.clamp(tonumber(CFG.renzu_blip_blink) or 6.0, 0.0, 60.0)
		MARK.fresh, MARK.beat, MARK.blink = false, 0.0, if long > 0 then long else nil
	end
	if MARK.key == nil then
		local okk, key = pcall(function() return (vise :: any).gameui.text_key("Renzu") end)
		MARK.key = if okk and type(key) == "number" then key else 0
	end
	if MARK.key ~= 0 then pcall(vise.native.call, "MAP::_BLIP_SET_TEXT_BY_HASH", "i32,u32->", id, MARK.key) end
	
end
Core.each_frame(NPC.renzu_mark)

return NPC
