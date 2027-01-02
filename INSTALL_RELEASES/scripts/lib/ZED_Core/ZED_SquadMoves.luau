--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]]
local Core = require("ZED_Core/ZED_Core")

local Props = require("ZED_Core/ZED_Props")
local CustomPrompt = require("ZED_Core/ZED_CustomPrompt")
local Prompts = require("ZED_Core/ZED_Prompts")
local Spikes = require("ZED_Core/ZED_SpikeStrip")
local CFG, N, nat, dist, player, ncall, SLOW = Core.CFG, Core.N, Core.nat, Core.dist, Core.player, Core.ncall, Core.SLOW

return function(Squad: any, X: any): ()

local RAGDOLL, FLEES = { "0xA7E3A4AAB81B1688", "h->b" }, { "PED::IS_PED_FLEEING", "h->b" }
local lie_said = 0
local function lie_say(text: string): ()
	if lie_said < 40 then
		lie_said += 1

	end
end
function Squad.lies(O: any): boolean
	local F = O.floor
	return F ~= nil and F.free <= 0.0
end
function Squad.floor_look(step: number): ()
	local her = player()
	for _, list in { SLOW.heist.zones, SLOW.heist.responses } do
		for _, Z in pairs(list) do
			for _, O in ipairs(Z.officers or {}) do
				local F = O.floor
				if not O.ped or not X.exists(O.ped) or nat(SLOW.N_IN_VEHICLE, O.ped, false) == true then
					O.floor = nil
					continue
				end
				if O.down or nat(RAGDOLL, O.ped) == true or nat(N.INCAPACITATED, O.ped) == true then
					if not F then
						F = { t = 0.0, runs = 0, free = 0.0 }
						O.floor = F
					end
					F.t, F.runs, F.free = 0.0, 0, 0.0
					continue
				end
				if not F then continue end
				F.t += step
				F.free = math.max(0.0, F.free - step)
				local speed = tonumber(nat(SLOW.N_GET_ENTITY_SPEED, O.ped)) or 0.0
				F.runs = speed > 0.9 and F.runs + 1 or 0
				if F.runs >= 3 then
					O.floor = nil
					if F.told then lie_say("one is on the move again, he goes on") end
					if O.owed then
						O.owed = nil
						if her and O.phase == "combat" and not O.lift and not O.vault then X.pursue(Z, O, her, "he is up again", true) end
					end
				elseif F.t >= 2.0 and not F.told then
					F.told = true
					F.flees = nat(FLEES, O.ped) == true

				elseif F.t >= 12.0 and not F.tried then
					F.tried = true
					if nat(FLEES, O.ped) ~= true then
						F.free = 1.5

					end
				end
			end
		end
	end
end

local ALL_WHEELS = { "VEHICLE::IS_VEHICLE_ON_ALL_WHEELS", "h->b" }
local ENGINE, BODY = { "0xBC4DDF7E6F240053", "h->f32" }, { "0x81CC3E91BDEEC47A", "h->f32" }
local SET_ENGINE = "0x74B9AB107423A466"
local BENDS = "0x900563B76B45FEF7"

function Squad.engine(G: any): number
	if CFG.cruiser_damaged_engine == false then return 1.0 end
	return math.clamp(((G.eng or 1.0) - 0.1) / 0.5, 0.0, 1.0)
end
local function damage(Z: any, car: any, G: any): ()
	local e, b = tonumber(nat(ENGINE, car)), tonumber(nat(BODY, car))
	if not e or e > 1.01 then return end
	b = b and b <= 1.01 and b or 1.0
	local strong = math.clamp(tonumber(CFG.strength_cruiser) or 1.0, 0.1, 20.0)
	if not G.eng then
		G.eng, G.game_e, G.game_b = math.max(e, 0.0), e, b
		if strong ~= 1.0 then pcall(ncall, BENDS, "h,f32->", car, math.clamp(1.0 / strong, 0.05, 3.0)) end
	end

	local lost = (math.max(0.0, G.game_e - e) + math.max(0.0, G.game_b - b) * 0.5) / strong
	G.game_e, G.game_b = e, b

	local crash = 0.0
	if G.crash and G.crash.t <= 0.0 then
		local dv = G.crash.most
		G.crash = nil
		crash = 0.65 * (math.max(0.0, dv - 3.0) / 27.0) ^ 1.3 * math.clamp(tonumber(CFG.cruiser_crash_damage) or 1.0, 0.0, 10.0) / strong

	end
	lost = math.max(lost, crash)
	if lost <= 0.0005 then return end

	G.eng = math.max(0.0, G.eng - lost)

	if strong > 1.0 and G.eng - e > 0.05 then
		pcall(ncall, SET_ENGINE, "h,f32->", car, G.eng)
		G.game_e = tonumber(nat(ENGINE, car)) or G.eng
	end
	if CFG.cruiser_damaged_engine == false then return end

	if math.abs(Squad.engine(G) - (G.eng_set or 1.0)) > 0.05 then
		G.eng_set = Squad.engine(G)
		Squad.set_gear(car, G)
	end
end
local function crash_look(car: any, G: any, dt: number): ()
	local vx, vy = nat(SLOW.N_ENTITY_VELOCITY, car, false)
	if type(vx) ~= "number" then return end
	local v = math.sqrt(vx * vx + vy * vy)

	if G.crash and G.crash.t > 0.0 then
		G.crash.t -= dt
		G.crash.most = math.max(G.crash.most, G.crash.v - v)
	end
	if G.was_v and G.was_v - v > 2.5 + 30.0 * dt then
		if not G.crash and not G.rail and not G.far then G.crash = { t = 0.2, v = G.was_v, most = G.was_v - v } end
		if G.hit <= 0.0 then G.hits = (G.hits or 0) + 1 end
		G.hit = math.clamp(tonumber(CFG.cruiser_hit_pause) or 1.0, 0.0, 5.0)
	end
	G.was_v = v
end
local function engine_off(car: any): ()
	pcall(ncall, SET_ENGINE, "h,f32->", car, 0.0)
	pcall(ncall, Squad.N_SET_VEHICLE_ENGINE_ON[1], Squad.N_SET_VEHICLE_ENGINE_ON[2], car, false, true, true)
	pcall(ncall, "VEHICLE::SET_VEHICLE_UNDRIVEABLE", "h,b->", car, true)
end
local function fails(G: any): boolean
	return CFG.cruiser_damaged_engine ~= false and (G.eng or 1.0) <= math.clamp(tonumber(CFG.cruiser_engine_fails_at) or 0.15, 0.0, 0.9)
end
local function keep_engine(car: any, G: any): ()
	local e = tonumber(nat(ENGINE, car))
	if not e or e > 1.01 then return end
	G.eng = e > 0.0 and 1.0 or 0.0
	if e > 0.0 and e < 0.98 then pcall(ncall, SET_ENGINE, "h,f32->", car, 1.0) end
end
local function done_for(Z: any, car: any, G: any, why: string): ()
	G.over, G.pit, G.lines, G.rail, G.far, G.help = true, nil, false, nil, false, false
	Spikes.stop(Z, car, why)
	pcall(ncall, "VEHICLE::SET_VEHICLE_CHEAT_POWER_INCREASE", "h,f32->", car, 0.0)

end
function Squad.car_state(Z: any, car: any, G: any, dt: number): ()
	G.hit, G.air = math.max(0.0, (G.hit or 0.0) - dt), G.air or 0.0
	if G.over then return end
	local takes = CFG.cruiser_crash_own_drivers == true
	if takes then crash_look(car, G, dt) end
	G.air = nat(ALL_WHEELS, car) == true and 0.0 or G.air + dt
	if G.air > 4.0 and (G.was_v or 0.0) < 4.0 then return done_for(Z, car, G, "on its roof or its side") end
	G.look_t = (G.look_t or 0.0) - dt
	if G.look_t > 0.0 then return end
	G.look_t = 0.33
	if takes then damage(Z, car, G) else keep_engine(car, G) end
	if fails(G) then
		engine_off(car)
		done_for(Z, car, G, "engine dead")
	end
end

Squad.ours = {} :: any
local hers, hers_t = nil :: any, 0.0
local SEAT = { "VEHICLE::GET_PED_IN_VEHICLE_SEAT", "h,i32->h" }

Squad.N_IS_LAW_CAR = { "VEHICLE::_IS_LAW_ENFORCEMENT_VEHICLE", "h->b" }
function Squad.heli_badge(heli: any, first: boolean): ()
	if CFG.zone_helicopter_police == false or not heli then return end
	if first then pcall(ncall, Squad.N_APPLY_VEHICLE_PRESET[1], Squad.N_APPLY_VEHICLE_PRESET[2], heli, 0xFB5578D8) end
	pcall(ncall, "VEHICLE::_SET_LAW_IGNORE_VEHICLE", "h,b->", heli, true)
	local ok, law = pcall(ncall, Squad.N_IS_LAW_CAR[1], Squad.N_IS_LAW_CAR[2], heli)

end
function Squad.stolen_gear(car: any, G: any): ()
	local left = Squad.engine(G)
	pcall(ncall, "VEHICLE::MODIFY_VEHICLE_TOP_SPEED", "h,f32->", car, math.clamp(tonumber(CFG.cruiser_stolen_power) or 0.0, -90.0, 100.0) * left - 70.0 * (1.0 - left))
	pcall(ncall, "VEHICLE::SET_VEHICLE_CHEAT_POWER_INCREASE", "h,f32->", car, math.clamp(tonumber(CFG.cruiser_stolen_pull) or 1.1, 0.0, 3.0) * left)
	pcall(ncall, Squad.N_DRIVER_TUNE[1], Squad.N_DRIVER_TUNE[2], car, 1.0, 1.0, 1.0)
end

Squad.SHOP = {
	{ 0x1324C9DA, 0xEAB2BA57 },
	{ 0x03BC4FB4, 0x20D4DD0A },
	{ 0xBA5DEDEE, 0x15420FD1 },
	{ 0x235E97C9, 0x0B40BE95 },
	{ 0x845694EE, 0x9DE4BB8E },
	{ 0xFB1F80FF, 0x988E30A9 },
	{ 0x40665BB5, 0x39F64F9C },
	{ 0xF6A0EA1C, 0x1C328111 },
}

local function shop_tick(car: any, G: any, dt: number): ()
	if CFG.cruiser_stolen_parts == false or G.shop == "done" then return end
	local J = G.shop or { i = 0, t = 0.0 }
	G.shop = J
	J.t -= dt
	if J.t > 0.0 then return end
	J.t = 0.15
	J.i += 1
	local part = Squad.SHOP[(J.i - 1) % #Squad.SHOP + 1]
	if J.i > #Squad.SHOP * 2 then
		G.shop = "done"
		if Squad.tune then pcall(Squad.tune, car) end
		G.weak_t = 0.0

		return
	end
	local ok, cur = pcall(ncall, "VEHICLE::_GET_CURRENT_MOD_ITEM_IN_SLOT_ON_VEHICLE", "h,u32->u32", car, part[1])
	if ok and cur == part[2] then return end
	if ok and type(cur) == "number" and cur ~= 0 and cur ~= 0xFFFFFFFF and cur ~= part[1] then pcall(ncall, "VEHICLE::_REMOVE_MOD_ITEM_FROM_VEHICLE", "h,u32->", car, cur) end
	pcall(ncall, "VEHICLE::_ADD_MOD_ITEM_TO_VEHICLE", "h,u32,b->", car, part[2], false)
end

local function stolen_cap(car: any, G: any, dt: number): ()
	if CFG.cruiser_stolen_parts ~= false and G.shop ~= "done" then return end
	G.cap_t = (G.cap_t or 0.0) - dt
	if G.cap_t > 0.0 then return end
	G.cap_t = 2.0
	local own = math.clamp(tonumber(CFG.cruiser_stolen_speed) or 0.0, 0.0, 400.0) / 3.6
	local ok, est = pcall(ncall, "VEHICLE::GET_VEHICLE_ESTIMATED_MAX_SPEED", "h->f32", car)
	local most = own > 0.0 and own or ok and type(est) == "number" and est == est and est > 30.0 and est < 120.0 and est or nil
	if most then pcall(ncall, "VEHICLE::SET_VEHICLE_MAX_SPEED", "h,f32->", car, most) end
	if G.cap ~= most then
		G.cap = most

	end
end

local NOBODY = string.rep("\0", 16)
local function disown(car: any, dt: number): ()
	for _, list in { SLOW.heist.zones, SLOW.heist.responses } do
		for _, Z in pairs(list) do
			if Z.gears then Z.gears[car] = nil end
			for _, O in ipairs(Z.officers or {}) do
				if O.vehicle ~= car then continue end
				O.board = nil
				local ok, v = pcall(ncall, "PED::GET_VEHICLE_PED_IS_USING", "h,b->h", O.ped, false)
				if not O.down and X.exists(O.ped) and ok and v == car and nat(SLOW.N_IN_VEHICLE, O.ped, false) == true then
					O.out_t = (O.out_t or 0.0) - dt
					if O.out_t <= 0.0 then
						O.out_t = 3.0
						pcall(ncall, Squad.N_TASK_LEAVE_ANY_VEHICLE[1], Squad.N_TASK_LEAVE_ANY_VEHICLE[2], O.ped, 0, 0)
					end
				else
					O.vehicle = NOBODY
					if not O.down and O.phase == "combat" and not O.lift and not O.vault and X.exists(O.ped) then X.pursue(Z, O, player(), "she has his car", true) end
				end
			end
		end
	end
end
local function officer_at(ped: any): boolean
	for _, list in { SLOW.heist.zones, SLOW.heist.responses } do
		for _, Z in pairs(list) do for _, O in ipairs(Z.officers or {}) do if O.ped == ped then return true end end end
	end
	return false
end
local function her_cruiser(dt: number): any
	hers_t -= dt
	if hers_t > 0.0 then return hers end
	hers_t = 0.25
	if next(Squad.ours) == nil then return nil end
	local me, car = player(), nil :: any
	if me and nat(SLOW.N_IN_VEHICLE, me, false) == true then
		local ok, v = pcall(ncall, "PED::GET_VEHICLE_PED_IS_USING", "h,b->h", me, false)
		if ok and v and Squad.ours[v] then
			local driver = nat(SEAT, v, -1)
			if driver == me or type(driver) == "string" and X.exists(driver) and not officer_at(driver) then car = v end
		end
	end
	if not car then
		for c in pairs(Squad.ours) do
			if not X.exists(c) then Squad.ours[c] = nil end
		end
		return nil
	end
	local G = type(Squad.ours[car]) == "table" and Squad.ours[car] or { n = 1, no_pull = true }
	Squad.ours[car] = G
	if not hers or hers.car ~= car then
		G.was_v, G.crash, G.hit, G.weak_t = nil, nil, 0.0, 0.0

	end
	disown(car, 0.25)
	return { car = car, G = G }
end
Core.each_frame(function(dt: number)
	if SLOW.paused or dt <= 0.0 then return end
	local before = hers
	hers = her_cruiser(dt)
	if before and (not hers or hers.car ~= before.car) then
		before.G.cap_t = nil
		if before.G.cap and X.exists(before.car) then pcall(ncall, "VEHICLE::SET_VEHICLE_MAX_SPEED", "h,f32->", before.car, 134.0) end
	end
	if before and (not hers or hers.car ~= before.car) and Squad.regear then Squad.regear[before.car] = true end
	if not hers or hers.G.over or not X.exists(hers.car) then return end
	local car, G = hers.car, hers.G
	if CFG.cruiser_stolen_nerf ~= false then
		G.stolen = true
		G.weak_t = (G.weak_t or 0.0) - dt
		if G.weak_t <= 0.0 then
			G.weak_t = 3.0
			Squad.stolen_gear(car, G)
		end
		shop_tick(car, G, dt)
		stolen_cap(car, G, dt)
		local v = tonumber(nat(SLOW.N_GET_ENTITY_SPEED, car)) or 0.0
		if v < 0.5 then G.run = 0.0
		elseif G.run then
			G.run += dt
			if v >= 27.8 then
				G.runs = (G.runs or 0) + 1

				G.run = nil
			end
		end
	else G.stolen = nil end
	crash_look(car, G, math.min(dt, 0.1))
	G.look_t = (G.look_t or 0.0) - dt
	if G.look_t > 0.0 then return end
	G.look_t = 0.33
	damage({ i = "hers" }, car, G)
	if fails(G) then
		G.over = true
		engine_off(car)

	end
end)
function Squad.get_out(Z: any, O: any, her: any): ()
	if O.out_for == O.vehicle then return end
	if nat(SLOW.N_IN_VEHICLE, O.ped, false) == true then
		if (Squad.car_speed(O.ped) or 0.0) < 3.0 then pcall(ncall, Squad.N_TASK_LEAVE_ANY_VEHICLE[1], Squad.N_TASK_LEAVE_ANY_VEHICLE[2], O.ped, 0, 0) end
		return
	end
	O.out_for, O.board = O.vehicle, nil
	if her and O.phase == "combat" then X.pursue(Z, O, her, "his car is done for") end
end

Squad.LIFT = { id = 0xD72E9CC2 - 0x100000000, lobby = 1, roof = 6, x = -975.22, y = -1234.97, z = 5.62,
	fx = 0.94, fy = -0.34,
	up = { -980.38, -1233.02, 45.54 }, land = { -978.56, -1242.84, 45.54 },
	camp = 0.0, off = 0.0, said = 0 }

local function lift_ask(hash: string, sig: string, ...: any): any
	local ok, r = pcall(ncall, hash, sig, ...)
	return ok and r or nil
end
local function lift_send(floor: number): () lift_ask("0x44237F5568BF8AB6", "i32,i32,b->", Squad.LIFT.id, floor, true) end
local function lift_floor(): number? return tonumber(lift_ask("0x3E6850828449100F", "i32->i32", Squad.LIFT.id)) end
local function lift_doors(): number return tonumber(lift_ask("0x94EEF9AB986182A1", "i32->f32", Squad.LIFT.id)) or 0.0 end
local function lift_car(): (number?, number, number)
	local car = lift_ask("0x4AA9A66CA9376574", "i32->h", Squad.LIFT.id)
	if type(car) ~= "string" or not vise.native.handle_valid(car) or not X.exists(car) then return nil, 0.0, 0.0 end
	return nat(N.GET_ENTITY_COORDS, car, true)
end
local function lift_go(ped: any, x: number, y: number, z: number, pace: number): ()
	pcall(ncall, "0x8705C177A43BB734", "h,v3,f32,h,b,u32,f32->", ped, x, y, z, pace, string.rep("\0", 16), false, 0, -1.0)
end
function Squad.lift_tick(step: number): ()
	local L = Squad.LIFT
	local Z, her = SLOW.heist.zones[99], player()
	local hx, hy, hz = nil :: any, nil :: any, nil :: any
	if her then hx, hy, hz = nat(N.GET_ENTITY_COORDS, her, true) end
	local on = Z and type(hx) == "number" and not SLOW.paused and CFG.zone_big_elevator ~= false and not Z.retreating and X.stars(Z, her) > 0
		and hz > 40.0 and (hx + 965.0) ^ 2 + (hy + 1240.0) ^ 2 < 3600.0
	L.camp = on and L.camp + step or 0.0
	L.off = math.max(0.0, L.off - step)
	local function free(O: any, why: string): ()
		O.lift = nil
		if Z and her and X.exists(O.ped) and not O.down then X.pursue(Z, O, her, why, true) end
	end
	local R = L.run
	if not R then
		if L.camp < math.max(0.0, tonumber(CFG.zone_big_elevator_seconds) or 10.0) or not on or L.off > 0.0 then return end
		L.off = 3.0
		local near = {}
		for _, O in ipairs(Z.officers or {}) do
			if O.down or O.marksman or O.phase ~= "combat" or not O.arm_done or Squad.lies(O) or not X.exists(O.ped) or Squad.down(O.ped) or nat(SLOW.N_IN_VEHICLE, O.ped, false) == true then continue end
			local x, y, z = nat(N.GET_ENTITY_COORDS, O.ped, true)
			if type(x) == "number" and z < 40.0 then near[#near + 1] = { O = O, d = dist(x, y, z, L.x, L.y, L.z) } end
		end
		if #near == 0 then return end
		table.sort(near, function(a, b) return a.d < b.d end)
		R = { list = {}, step = "walk", t = 0.0, again = 0.0 }
		for i = 1, math.min(#near, math.clamp(math.floor(tonumber(CFG.zone_big_elevator_officers) or 3), 1, 4)) do
			local O = near[i].O
			O.vault, O.lift = nil, true
			local across = (i - 2) * 0.8
			table.insert(R.list, { O = O, x = L.x + L.fx * 2.2 - L.fy * across, y = L.y + L.fy * 2.2 + L.fx * across })
			nat(N.CLEAR_TASKS_SOFT, O.ped, false, false)
			lift_go(O.ped, R.list[i].x, R.list[i].y, L.z, 2.0)
		end
		L.run = R

		return
	end

	for i = #R.list, 1, -1 do
		local O = R.list[i].O
		if O.down or Squad.lies(O) or not X.exists(O.ped) or Squad.down(O.ped) then
			O.lift = nil
			table.remove(R.list, i)
		end
	end
	local function stop(why: string, wait: number): ()
		for _, P in ipairs(R.list) do free(P.O, why) end

		L.run, L.off = nil, wait
	end
	if #R.list == 0 then return stop("nobody is left of them", 5.0) end

	if R.step ~= "ride" and (not on or lift_ask("0x692C9A9B3B0DACE6", "i32,h->b", L.id, her) == true) then return stop(on and "she is in it herself" or "she is not up there any more", 5.0) end
	R.t += step
	R.again += step
	local function next_step(name: string): () R.step, R.t, R.again = name, 0.0, 0.0 end
	if R.step == "walk" or R.step == "call" then
		local here = 0
		for _, P in ipairs(R.list) do
			local x, y, z = nat(N.GET_ENTITY_COORDS, P.O.ped, true)
			P.near = type(x) == "number" and (x - P.x) ^ 2 + (y - P.y) ^ 2 < 6.0 and math.abs(z - L.z) < 1.5
			if P.near then here += 1
			elseif R.again >= 4.0 then lift_go(P.O.ped, P.x, P.y, L.z, 2.0) end
		end
		if R.again >= 4.0 then R.again = 0.0 end
		if R.step == "walk" then
			if here == #R.list or here > 0 and R.t > 30.0 then
				for i = #R.list, 1, -1 do
					if not R.list[i].near then free(table.remove(R.list, i).O, "") end
				end
				lift_ask("0x4DF095208267EDC3", "i32->", L.id)
				lift_send(L.lobby)
				next_step("call")
			elseif R.t > 60.0 then return stop("they do not get to the elevator", 30.0) end
		else
			local open = lift_floor() == L.lobby and lift_doors() > 0.5
			if open or R.t > 20.0 then

				local cx, cy = lift_car()
				if not open or not cx or (cx - L.x) ^ 2 + (cy - L.y) ^ 2 > 9.0 then cx, cy = L.x, L.y end
				if open then
					for i, P in ipairs(R.list) do
						nat(N.CLEAR_TASKS_SOFT, P.O.ped, false, false)
						lift_go(P.O.ped, cx :: number + (i - 2) * 0.3, cy + (i - 2) * -0.45, L.z, 1.0)
					end
				end
				next_step(open and "board" or "ride")
			end
		end
	elseif R.step == "board" then
		local inside = 0
		for _, P in ipairs(R.list) do if lift_ask("0x692C9A9B3B0DACE6", "i32,h->b", L.id, P.O.ped) == true then inside += 1 end end
		if inside == #R.list or R.t > 8.0 then

			lift_send(L.roof)
			next_step("ride")
		end
	elseif R.step == "ride" then
		local there = lift_floor() == L.roof
		if there and R.t > 3.0 or R.t > 40.0 then
			local cx, cy, cz = lift_car()
			local shut = there and lift_doors() < 0.2
			if not there or not cx or cz < 40.0 then cx, cy, cz = L.up[1], L.up[2], L.up[3] - 0.94 end
			local rode, put = 0, 0
			for i, P in ipairs(R.list) do
				local _, _, z = nat(N.GET_ENTITY_COORDS, P.O.ped, true)
				if type(z) == "number" and z > 40.0 then rode += 1 continue end

				local a = there and (shut or not Squad.in_view(cx :: number, cy, cz + 1.0, 1.5)) and { cx, cy, cz + 0.94 } or L.land
				if not Squad.in_view(a[1], a[2], a[3], 1.5) or a ~= L.land and shut then
					nat(N.SET_COORDS, P.O.ped, a[1] + (i - 2) * 0.35, a[2] + (i - 2) * -0.35, a[3], false, false, false, 0.0)
					put += 1
				end
			end
			if rode + put < #R.list and R.t < 60.0 then return end

			for _, P in ipairs(R.list) do free(P.O, "came up with the elevator") end
			L.watch = { list = R.list, t = 0.0 }
			L.run, L.off = nil, math.max(5.0, tonumber(CFG.zone_big_elevator_again) or 20.0)
		end
	end
end

function Squad.lift_after(step: number): ()
	local W = Squad.LIFT.watch
	if not W then return end
	W.t += step
	if W.t < 10.0 then return end
	Squad.LIFT.watch = nil
	local u, a = Squad.LIFT.up, Squad.LIFT.land
	for i, P in ipairs(W.list) do
		if not X.exists(P.O.ped) or P.O.down then continue end
		local x, y, z = nat(N.GET_ENTITY_COORDS, P.O.ped, true)
		if type(x) == "number" and z > 40.0 and (x - u[1]) ^ 2 + (y - u[2]) ^ 2 < 2.5 and not Squad.in_view(a[1], a[2], a[3], 1.5) and X.unseen(P.O.ped, 0.0) then
			nat(N.SET_COORDS, P.O.ped, a[1] + (i - 2) * 0.35, a[2] + (i - 2) * -0.35, a[3], false, false, false, 0.0)

		end
	end
end

function Squad.vault_open(): boolean return CFG.zone_big_vault_push ~= false and SLOW.big_vault_open ~= nil and SLOW.big_vault_open() == true end
function Squad.vault_push(Z: any): number
	if not Z.marks or not Squad.vault_open() then return 1.0 end
	if not Z.vault_hot then
		Z.vault_hot = true
		local level = math.clamp(math.floor(tonumber(CFG.zone_big_vault_level) or 2), 0, 4)
		Z.heat = math.max(Z.heat or 0.0, level * math.max(5.0, tonumber(CFG.zone_big_harder_seconds) or 45.0))
		Z.vault_more = math.clamp(math.floor(tonumber(CFG.zone_big_vault_extra) or 2), 0, 6)
		Z.marks_free += Z.vault_more

	end
	return math.clamp(tonumber(CFG.zone_big_vault_speed) or 2.0, 1.0, 5.0)
end
Squad.DEEP = { all = 0.0, zone = nil :: any, off = 0.0, t = 0.0, said = 0, list = {} :: { any },
	doors = { { -938.0, -1249.0, 4.9 }, { -957.0, -1219.0, 5.0 } },
	hall = { { -964.8, -1251.4, 5.62 }, { -973.0, -1249.4, 5.62 }, { -966.0, -1247.0, 5.62 } } }

local function deep_go(P: any, x: number, y: number, z: number): ()
	P.x, P.y, P.z, P.still, P.order = x, y, z, 0.0, 0.0
	nat(N.CLEAR_TASKS_SOFT, P.O.ped, false, false)
	lift_go(P.O.ped, x, y, z, Squad.DEEP.hot and 3.0 or 2.0)
end
local function deep_inside(P: any, hx: number, hy: number, hz: number): boolean
	local h = Squad.DEEP.hall[P.n % #Squad.DEEP.hall + 1]
	local _, _, oz = nat(N.GET_ENTITY_COORDS, P.O.ped, true)

	local floor = hz < 2.0 and type(oz) == "number" and oz > 2.5 and nat(N.HAS_CLEAR_LOS, P.O.ped, player(), true, true) ~= true
	if not floor and (not X.unseen(P.O.ped, 0.0) or Squad.in_view(h[1], h[2], h[3], 1.5)) then return false end
	nat(N.CLEAR_TASKS_SOFT, P.O.ped, false, false)
	nat(N.SET_COORDS, P.O.ped, h[1], h[2], h[3], false, false, false, 0.0)
	P.step, P.fails, P.px = "her", 0, nil
	deep_go(P, hx, hy, hz)
	return true
end
local function deep_stage(P: any, x: number, y: number, z: number, hx: number, hy: number, hz: number): ()
	local D = Squad.DEEP
	local place = SLOW.big_place(x, y, z)
	if z < 2.5 and (place == "in" or place == "none" and z < 1.0) then P.step = "her"
	elseif P.step == nil then
		local h = D.hall[1]
		P.step = SLOW.big_place(x, y, z) == "in" and (dist(x, y, z, h[1], h[2], h[3]) < 22.0 and "her" or "hall") or "door"
	end

	if D.hot and P.step == "door" and deep_inside(P, hx, hy, hz) then return end
	if P.step == "door" then
		local best, bd = D.doors[1], 1e9
		for i, d in D.doors do
			local far = (d[1] - x) ^ 2 + (d[2] - y) ^ 2
			if far < bd and i ~= P.not_door then best, bd, P.door = d, far, i end
		end
		deep_go(P, best[1], best[2], best[3])
	elseif P.step == "hall" then
		local h = D.hall[P.n % #D.hall + 1]
		deep_go(P, h[1], h[2], h[3])
	else
		deep_go(P, hx, hy, hz)
	end
end

local function deep_bold(O: any): ()
	for _, a in { 7, 17, 43, 48, 80 } do pcall(ncall, "PED::SET_PED_COMBAT_ATTRIBUTES", "h,i32,b->", O.ped, a, true) end
	pcall(ncall, "PED::SET_PED_COMBAT_MOVEMENT", "h,i32->", O.ped, 2)
	O.press_was = O.press_was or {}
	for _, id in { 61, 62, 44 } do
		if O.press_was[id] == nil then
			local ok, v = pcall(ncall, "PED::GET_COMBAT_FLOAT", "h,i32->f32", O.ped, id)
			O.press_was[id] = ok and type(v) == "number" and v == v and v > 0 and v or false
		end
		if O.press_was[id] then pcall(ncall, "PED::SET_COMBAT_FLOAT", "h,i32,f32->", O.ped, id, O.press_was[id] * (Squad.DEEP.hot and 0.15 or 0.35)) end
	end
end

local function zone_seen(Z: any, her: any, inside: boolean, z: number?): ()
	local D = Squad.DEEP
	if not inside or CFG.big_zone_seen == false or (tonumber(nat(N.GET_WANTED, her)) or 0) <= 0 then
		if D.lit then
			D.lit = nil

		end
		return
	end
	local ok, why = pcall(ncall, N.REPORT_POLICE_SPOTTED_PLAYER[1], N.REPORT_POLICE_SPOTTED_PLAYER[2], her, 0)
	if not D.lit then
		D.lit = true

	end
end

local function deep_wait(full: number): number
	local over = tonumber(CFG.zone_big_basement_faster) or 120.0
	if over <= 0.0 then return full end
	local least = math.min(full, math.max(3.0, tonumber(CFG.zone_big_basement_least) or 3.0))
	return full - (full - least) * math.min(1.0, Squad.DEEP.all / over) ^ 2
end
function Squad.deep_tick(dt: number): ()
	local D = Squad.DEEP
	D.t += dt
	if D.t < 1.0 or SLOW.paused then return end
	local step = D.t
	D.t = 0.0
	local Z, her = SLOW.heist.zones[99], player()
	local hx, hy, hz = nil :: any, nil :: any, nil :: any
	if her then hx, hy, hz = nat(N.GET_ENTITY_COORDS, her, true) end

	local inside = Z and type(hx) == "number" and type(Z.x) == "number" and type(Z.r) == "number" and not Z.retreating and (hx - Z.x) ^ 2 + (hy - Z.y) ^ 2 <= (Z.red or Z.r) ^ 2
	zone_seen(Z, her, inside == true, hz)
	local under = inside and hz < 2.0 and SLOW.big_place(hx, hy, hz) ~= "out"
	D.away = under and 0.0 or (D.away or 99.0) + step
	local on = Z and type(hx) == "number" and CFG.zone_big_basement ~= false and not Z.retreating and not Z.far and X.stars(Z, her) > 0 and D.away < 4.0
	if D.zone ~= Z or not Z or Z.retreating then D.zone, D.all, D.off = Z, 0.0, 0.0 end
	if on and D.away <= 0.0 then D.all += step end
	D.hot = Z ~= nil and Squad.vault_open()
	local hurry = D.hot and math.clamp(tonumber(CFG.zone_big_vault_speed) or 2.0, 1.0, 5.0) or 1.0
	D.off = math.max(0.0, D.off - step * hurry)
	for i = #D.list, 1, -1 do
		local P = D.list[i]
		local O = P.O
		local function out(why: string?): ()
			O.lift, O.push = nil, nil
			table.remove(D.list, i)
			if why and Z and her then X.pursue(Z, O, her, why, true) end
		end
		if O.down or Squad.lies(O) or not X.exists(O.ped) or Squad.down(O.ped) then out() continue end
		if not on then out("she is not down there any more") continue end
		local x, y, z = nat(N.GET_ENTITY_COORDS, O.ped, true)
		if type(x) ~= "number" then continue end
		local d = dist(x, y, z, hx, hy, hz)
		if d < 4.0 or d < 45.0 and nat(N.HAS_CLEAR_LOS, O.ped, her, true, true) == true then

			deep_bold(O)
			out("he sees her in the basement")
			continue
		end
		P.t += step
		P.order += step
		P.still = P.px and (x - P.px) ^ 2 + (y - P.py) ^ 2 + (z - P.pz) ^ 2 < 0.25 and P.still + step or 0.0
		P.px, P.py, P.pz = x, y, z
		local near = (x - P.x) ^ 2 + (y - P.y) ^ 2 < 12.0 and math.abs(z - P.z) < 1.8
		if P.step ~= "her" and near then
			P.step, P.fails = P.step == "door" and "hall" or "her", 0
			deep_stage(P, x, y, z, hx, hy, hz)
		elseif P.still >= 5.0 then
			P.fails += 1
			if P.step ~= "her" and P.fails >= 2 then
				if deep_inside(P, hx, hy, hz) then

				elseif P.fails >= 5 then out("he does not get in") end
			elseif P.fails >= 4 then

				O.push_off = 45.0 / hurry
				out("he does not get down there")
			else
				P.not_door = P.step == "door" and P.door or nil
				deep_stage(P, x, y, z, hx, hy, hz)
			end
		elseif P.step == "her" and P.order >= 4.0 and (hx - P.x) ^ 2 + (hy - P.y) ^ 2 + (hz - P.z) ^ 2 > 9.0 then
			deep_go(P, hx, hy, hz)
		end
	end
	if Z then for _, O in ipairs(Z.officers or {}) do if O.push_off then O.push_off = O.push_off > step and O.push_off - step or nil end end end
	local most = math.clamp(math.floor(D.hot and tonumber(CFG.zone_big_vault_officers) or tonumber(CFG.zone_big_basement_officers) or 3), 1, 8)
	if not on or D.off > 0.0 or #D.list >= most or not D.hot and D.all < math.max(0.0, tonumber(CFG.zone_big_basement_seconds) or 10.0) then return end
	local free, here = {}, 0
	for _, O in ipairs(Z.officers or {}) do
		if O.down or O.lift or O.vault or not X.exists(O.ped) then continue end
		local x, y, z = nat(N.GET_ENTITY_COORDS, O.ped, true)
		if type(x) == "number" and z < 2.5 and dist(x, y, z, hx, hy, hz) < 30.0 and not Squad.down(O.ped) then here += 1 end
	end
	most -= here
	if #D.list >= most then return end
	for _, O in ipairs(Z.officers or {}) do
		if O.down or O.marksman or O.lift or O.push_off or O.phase ~= "combat" and not (D.hot and O.phase == "patrol") or not O.arm_done or Squad.lies(O) or not X.exists(O.ped) or Squad.down(O.ped) or nat(SLOW.N_IN_VEHICLE, O.ped, false) == true then continue end
		local x, y, z = nat(N.GET_ENTITY_COORDS, O.ped, true)
		if type(x) ~= "number" then continue end
		local d = dist(x, y, z, hx, hy, hz)
		if d < 4.0 or d < 45.0 and nat(N.HAS_CLEAR_LOS, O.ped, her, true, true) == true then continue end
		if d < 130.0 then free[#free + 1] = { O = O, d = d + (z > 2.5 and 15.0 or 0.0), x = x, y = y, z = z } end
	end
	if #free == 0 then return end
	table.sort(free, function(a, b) return a.d < b.d end)
	local sent = 0
	for i = 1, math.min(#free, most - #D.list, #D.hall) do
		local F = free[i]
		local P = { O = F.O, n = i, t = 0.0, fails = 0, still = 0.0, order = 0.0 }
		if F.O.phase == "patrol" then X.pursue(Z, F.O, her, "the vault is open", true) end
		F.O.vault, F.O.lift, F.O.push = nil, true, true
		table.insert(D.list, P)
		deep_stage(P, F.x, F.y, F.z, hx, hy, hz)
		sent += 1
	end
	D.off = deep_wait(math.max(3.0, tonumber(CFG.zone_big_basement_again) or 15.0))

end

local lift_tick = Squad.lift_tick
function Squad.lift_tick(step: number): ()
	lift_tick(step)
	Squad.deep_tick(step)
end

Squad.flashes = {} :: { any }
local FL = { key = nil :: any, near = 6.0, far = 26.0, fuse = 1.3, off = 6.0, said = 0, tag = 53 }
local RIGHT_HAND = { "0x41A551CEC0BD72F7", "h,i32->i32" }

function Squad.flash_look(step: number): ()
	FL.off = math.max(0.0, FL.off - step)
	local her = player()
	if CFG.zone_flash == false or CFG.zone_flash_throw == false or SLOW.paused or not her or not Props.can_make() then return end
	local hx, hy, hz = nat(N.GET_ENTITY_COORDS, her, true)
	if type(hx) ~= "number" then return end
	local drives = nat(SLOW.N_IN_VEHICLE, her, false) == true
	local best, best_d, best_Z = nil :: any, FL.far, nil :: any
	for _, Z in pairs(SLOW.heist.zones) do
		if Z.retreating or drives or X.stars(Z, her) <= 0 then continue end
		for _, O in ipairs(Z.officers or {}) do
			O.flash_wait = math.max(0.0, (O.flash_wait or 0.0) - step)
			if O.down or O.lift or O.phase ~= "combat" or not O.arm_done or not X.exists(O.ped) then continue end
			local x, y, z = nat(N.GET_ENTITY_COORDS, O.ped, true)
			if type(x) ~= "number" then continue end
			local d = dist(x, y, z, hx, hy, hz)
			if d > 45.0 then O.saw = nil continue end
			if nat(N.HAS_CLEAR_LOS, O.ped, her, true, true) == true then O.saw = { x = hx, y = hy, z = hz, t = 0.0 }
			elseif O.saw then
				O.saw.t += step
				if O.saw.t > math.max(0.0, tonumber(CFG.zone_flash_memory) or 8.0) then O.saw = nil end
			end
			local W = O.saw
			if not W or FL.off > 0.0 or O.marksman or O.flash_wait > 0.0 or Squad.lies(O) or nat(SLOW.N_IN_VEHICLE, O.ped, false) == true or Squad.down(O.ped) then continue end
			local far = dist(x, y, z, W.x, W.y, W.z)
			if far > FL.near and far < best_d and math.abs(W.z - z) < 5.0 then best, best_d, best_Z = O, far, Z end
		end
	end
	if not best then return end
	FL.key = FL.key or vise.mm3_64("prop_am_energy_blackdragon_can_01a")
	Props.want(FL.key)
	if not Props.loaded(FL.key) then return end
	local x, y, z = nat(N.GET_ENTITY_COORDS, best.ped, true)
	local bone = tonumber(nat(RIGHT_HAND, best.ped, 28422)) or 0
	local px, py, pz = nil :: any, nil :: any, nil :: any
	if bone > 0 then px, py, pz = nat({ "ENTITY::GET_WORLD_POSITION_OF_ENTITY_BONE", "h,i32->v3" }, best.ped, bone) end
	if type(px) ~= "number" or dist(px, py, pz, x, y, z) > 2.0 then px, py, pz = x, y, z + 0.6 end

	local W = best.saw
	local a, r = math.atan2(y - W.y, x - W.x) + (math.random() - 0.5) * 2.0, 1.2 + math.random() * 1.6
	local tx, ty, tz = W.x + math.cos(a) * r, W.y + math.sin(a) * r, W.z - 0.92

	local probe = nat(N.LOS_PROBE, px, py, pz + 0.3, tx, ty, tz + 0.6, 1, best.ped, 4)
	if type(probe) == "number" and probe ~= 0 then
		local hit, hp, hn, he = buffer.create(64), buffer.create(64), buffer.create(64), buffer.create(16)
		nat(N.SHAPE_RESULT, probe, hit, hp, hn, he, false)
		if buffer.readi32(hit, 0) ~= 0 then
			FL.off = 1.0
			return
		end
	end
	local F = { t = 0.0, x = px, y = py, z = pz, tx = tx, ty = ty, tz = tz, len = math.clamp(best_d / 13.0, 0.5, 1.6), up = math.clamp(best_d * 0.09, 0.4, 1.4) } :: any

	F.mx, F.my, F.mz = px, py, z - 3.0
	F.old = Props.before(F.mx, F.my, F.mz, 1.0, FL.key)
	if not Props.make(FL.key, F.mx, F.my, F.mz) then FL.off = 10.0 return end
	table.insert(Squad.flashes, F)
	FL.off = math.max(3.0, tonumber(CFG.zone_flash_every) or 12.0)
	best.flash_wait = math.max(FL.off, tonumber(CFG.zone_flash_again) or 20.0)

end
function Squad.flash_fly(dt: number): ()
	for i = #Squad.flashes, 1, -1 do
		local F = Squad.flashes[i]
		F.wait = (F.wait or 0.0) + dt
		if not F.e then
			F.e = Props.new(F.mx, F.my, F.mz, 1.0, FL.key, F.old)
			if F.e then Props.still(F.e)
			elseif F.wait > 1.0 then
				table.remove(Squad.flashes, i)

			end
			if not F.e then continue end
		end
		F.t += dt
		local q = math.min(1.0, F.t / F.len)
		if q < 1.0 or not F.lies then
			nat(N.SET_COORDS, F.e, F.x + (F.tx - F.x) * q, F.y + (F.ty - F.y) * q, F.z + (F.tz - F.z) * q + 4.0 * F.up * q * (1.0 - q), false, false, false, 0.0)
			nat(N.SET_ROT, F.e, (F.t * 9.0) % 6.28, math.pi / 2, 0.0, 2, false)
			F.lies = q >= 1.0
		end
		if F.t >= F.len + FL.fuse then
			table.remove(Squad.flashes, i)
			Props.kill(F.e)
			local ok, err = pcall(ncall, "0x6256DACF8290A709", "v3,i32,f32,b,b,f32->", F.tx, F.ty, F.tz + 0.15, FL.tag, 1.0, true, false, 0.4)

		end
	end
end

local NOBODY = string.rep("\0", 16)
local SEATED = { "PED::IS_PED_IN_VEHICLE", "h,h,b,b,b->b" }

local gun_way = 3

function Squad.gun_reach(): number return math.clamp(tonumber(CFG.zone_big_helicopter_range_feet) or 600.0, 50.0, 3000.0) * 0.3048 end
function Squad.gunners_gone(H: any): ()
	if H.gun_req then Squad.unit_adopt(H.gun_req) end
	H.gun_req = nil
	for _, O in ipairs(H.gunners or {}) do if X.exists(O.ped) then Squad.erase(O.ped) end end
	H.gunners = nil
end
local function gunner_shoots(H: any, O: any, her: any, d: number, x: number, y: number, z: number, hx: number, hy: number, hz: number): ()
	local w = tonumber(CFG.zone_big_ff50_weapon) or 0xF6F083A9
	local tx, ty, tz = hx, hy, hz + 0.25
	if math.random() * 100.0 >= math.clamp(tonumber(CFG.zone_big_ff50_accuracy) or 80, 0, 100) then
		local a, r = math.random() * 6.28, 0.9 + math.random() * 1.6
		tx, ty = tx + math.cos(a) * r, ty + math.sin(a) * r
	end
	local dx, dy, dz = (tx - x) / d, (ty - y) / d, (tz - z) / d
	if not Squad.fused("gunner shot") then return end

	pcall(ncall, "0x389F90D37989AB34", "v3,v3,i32,b,u32,h,b,f32,b->", x + dx * 3.0, y + dy * 3.0, z + dz * 3.0, tx, ty, tz,
		math.floor(math.clamp(tonumber(CFG.zone_big_helicopter_damage) or 45, 0, 500)), true, w, NOBODY, true, 300.0, false)
	O.fired = (O.fired or 0) + 1

end
function Squad.gunners(Z: any, H: any, her: any, dt: number): ()
	local want = math.clamp(math.floor(tonumber(CFG.zone_big_helicopter_gunners) or 2), 0, 2)
	if want == 0 or H.down or not H.pilot or not X.exists(H.vehicle) then return end
	H.gunners = H.gunners or {}
	H.gun_t = (H.gun_t or 0.0) + dt

	if #H.gunners < want and (H.gun_fails or 0) < 4 and H.gun_t >= 0.5 then
		if not H.gun_req then
			local x, y, z = nat(N.GET_ENTITY_COORDS, H.vehicle, true)
			if type(x) ~= "number" then return end
			H.gun_t = 0.0
			local ok, req = pcall(ncall, Squad.N_CREATE_PED_TRACKED[1], Squad.N_CREATE_PED_TRACKED[2], X.model(), x, y, z + 3.0, 0.0)
			if ok and type(req) == "number" and req ~= 0 then H.gun_req = req else H.gun_fails = (H.gun_fails or 0) + 1 end
		else
			local state, ped = X.poll(H.gun_req)
			if state == "ready" then
				H.gun_req, H.gun_t = nil, 0.0
				local seat = 1
				for _, G in ipairs(H.gunners) do if G.seat == seat then seat = 2 end end
				pcall(ncall, Squad.N_SET_PED_INTO_VEH[1], Squad.N_SET_PED_INTO_VEH[2], ped, H.vehicle, seat)
				pcall(ncall, Squad.N_SET_ENTITY_VISIBLE[1], Squad.N_SET_ENTITY_VISIBLE[2], ped, true)
				pcall(ncall, "PED::SET_PED_KEEP_TASK", "h,b->", ped, true)
				for a, on in { [75] = false, [61] = true, [7] = true, [43] = true } do
					pcall(ncall, "PED::SET_PED_COMBAT_ATTRIBUTES", "h,i32,b->", ped, a, on)
				end
				table.insert(H.gunners, { ped = ped, vehicle = H.vehicle, marksman = true, gunner = true, seat = seat, phase = "gunner", way = gun_way, t = 0.0, order = 0.0 })
			elseif state == "failed" then
				H.gun_req, H.gun_t, H.gun_fails = nil, 0.0, (H.gun_fails or 0) + 1
			end
		end
	end
	local hx, hy, hz = nil :: any, nil :: any, nil :: any
	if her and X.exists(her) then hx, hy, hz = nat(N.GET_ENTITY_COORDS, her, true) end
	local wanted = type(hx) == "number" and X.stars(Z, her) > 0
	local reach = Squad.gun_reach()
	local gap = math.max(1.0, tonumber(CFG.zone_big_ff50_shot_seconds) or 2.0)
	for i = #H.gunners, 1, -1 do
		local O = H.gunners[i]
		O.look = (O.look or 0.0) + dt
		O.since = (O.since or 0.0) + dt
		if O.look < 0.25 then continue end
		local step = O.look
		O.look = 0.0
		if not X.exists(O.ped) then table.remove(H.gunners, i) H.gun_fails = 4 continue end

		O.down_n = (O.dead or Squad.down(O.ped)) and (O.down_n or 0) + 1 or 0
		if O.down_n > 0 then
			if O.down_n == 12 then
				O.dead, O.dead_t = true, 0.0

			end
			if O.dead then
				local again = tonumber(CFG.zone_big_helicopter_gunner_again) or 30.0
				O.dead_t += step
				if again > 0.0 and O.dead_t >= again and not H.leaving then
					Squad.erase(O.ped)
					table.remove(H.gunners, i)
					H.gun_t = 0.0

				end
			end
			continue
		end
		X.arm(Z, O, step)

		O.seat_t = (O.seat_t or 0.0) + step
		if not O.seated and O.seat_t >= 0.6 then
			O.seat_t = 0.0
			local ok, sits = pcall(ncall, SEATED[1], SEATED[2], O.ped, H.vehicle, false, false, false)
			if ok and sits == true then
				O.seated = true

			else
				O.seat_n = (O.seat_n or 0) + 1
				if O.seat_n > 5 then

					Squad.erase(O.ped)
					table.remove(H.gunners, i)
					H.gun_fails = 4
					continue
				end
				O.seat = ({ 1, 2, 0, 3, 4 })[(O.seat + O.seat_n) % 5 + 1]
				pcall(ncall, Squad.N_SET_PED_INTO_VEH[1], Squad.N_SET_PED_INTO_VEH[2], O.ped, H.vehicle, O.seat)
			end
		end
		if not wanted or not O.seated or not O.arm_done or H.leaving then O.on = nil continue end
		local x, y, z = nat(N.GET_ENTITY_COORDS, O.ped, true)
		if type(x) ~= "number" then continue end
		local d = math.max(1.0, dist(x, y, z, hx, hy, hz))
		local sees = d <= reach and nat(N.HAS_CLEAR_LOS, O.ped, her, true, true) == true
		O.order -= step
		if O.way == 3 and not O.on then
			O.on = true
			pcall(ncall, Squad.N_TASK_COMBAT_PED[1], Squad.N_TASK_COMBAT_PED[2], O.ped, her, 0, 0, 0, 0)
		end
		if O.way < 3 and (O.order <= 0.0 or not O.on) then
			local fights = O.on and O.way == 1 and nat({ "PED::IS_PED_IN_COMBAT", "h,h->b" }, O.ped, her) == true
			O.order, O.on = 6.0, true
			if fights then

			elseif O.way == 1 then pcall(ncall, Squad.N_TASK_COMBAT_PED[1], Squad.N_TASK_COMBAT_PED[2], O.ped, her, 0, 0, 0, 0)
			else pcall(ncall, "TASK::TASK_VEHICLE_SHOOT_AT_PED", "h,h,f32->", O.ped, her, 20.0) end
		end

		local shots = O.ammo and O.ammo.n or 0
		if shots > (O.shots or 0) or nat(N.SHOOTING, O.ped) == true then
			O.shots = shots
			if not O.works then
				O.works = true
				gun_way = O.way

			end
			O.t = 0.0
			if O.way == 3 then O.way = 1 end
		end
		O.t = sees and O.t + step or O.t
		if O.t >= 8.0 and O.way < 3 and not O.works then
			O.way, O.t, O.order = O.way + 1, 0.0, 0.0
			gun_way = math.max(gun_way, O.way)

		elseif O.works and O.t >= 30.0 then
			O.works, O.t = nil, 0.0
		end
		if O.way == 3 and sees and O.since >= gap + (O.wait or 0.0) then
			O.since, O.wait = 0.0, math.random() * 1.5
			gunner_shoots(H, O, her, d, x, y, z, hx, hy, hz)
		end
	end
end

function Squad.heli_again(Z: any): number
	local full = math.clamp(tonumber(CFG.zone_big_helicopter_again) or 60.0, 5.0, 3600.0)
	return math.max(math.min(12.0, full), full * Squad.HARD[math.clamp(math.max(Z.level or 0, (Z.helis_lost or 0) - 1), 0, #Squad.HARD)].again)
end

local radio_t = 0.0
function Squad.radio_hush(off: boolean): ()
	if off ~= (Squad.radio_off == true) then
		Squad.radio_off = off
		pcall(ncall, "0x363CA2A4A1B8B6E3", "b->", not off)

	elseif off then pcall(ncall, "0x363CA2A4A1B8B6E3", "b->", false) end
	if off then pcall(ncall, "AUDIO::CANCEL_ALL_POLICE_REPORTS", "->") end
end
Core.each_frame(function(dt: number)
	radio_t += dt
	if radio_t < 1.0 then return end
	radio_t = 0.0
	local flies = false
	if CFG.zone_helicopter_radio ~= true and not SLOW.paused then
		for _, list in { SLOW.heist.zones, SLOW.heist.responses } do
			for _, Z in pairs(list) do flies = flies or Z.helicopter ~= nil and Z.helicopter.vehicle ~= nil end
		end
	end
	if flies or Squad.radio_off then Squad.radio_hush(flies) end
end)

function Squad.big_chase(Z: any, her: any): boolean
	if Z.i ~= 99 or not her or Z.no_more or (tonumber(nat(N.GET_WANTED, her)) or 0) <= 0 then return false end
	return Z.road_car ~= nil or Z.far ~= nil
end

local ROOFS = { "0x12754704D63DB404", "f32,f32->f32" }
local function roof(x: number, y: number): number?
	local h = nat(ROOFS, x, y)
	return type(h) == "number" and h == h and h > -200.0 and h < 2000.0 and h or nil
end

local function her_way(H: any, x: number, y: number, z: number): any
	local W = H.way
	local last = W and W[#W]
	if not W or (x - last.x) ^ 2 + (y - last.y) ^ 2 > 80.0 * 80.0 then
		H.way = { { x = x, y = y, z = z } }
		return H.way
	end
	if (x - last.x) ^ 2 + (y - last.y) ^ 2 >= 36.0 then
		W[#W + 1] = { x = x, y = y, z = z }
		if #W > 40 then table.remove(W, 1) end
	end
	return W
end
function Squad.heli_follow(Z: any, H: any, her: any, dt: number): ()
	local x, y, z = nat(N.GET_ENTITY_COORDS, her, true)
	local hx, hy, hz = nat(N.GET_ENTITY_COORDS, H.vehicle, true)
	if type(x) ~= "number" or type(hx) ~= "number" or H.lost or dt <= 0.0 then return end
	local vx, vy = nat(SLOW.N_ENTITY_VELOCITY, her, false)
	if type(vx) ~= "number" then vx, vy = 0.0, 0.0 end
	local wx, wy, wz = nat(SLOW.N_ENTITY_VELOCITY, H.vehicle, false)
	if type(wx) ~= "number" then return end
	local hers = math.sqrt(vx * vx + vy * vy)

	local W = her_way(H, x, y, z)
	local near, nearest = nil :: any, 45.0 * 45.0
	for i, P in ipairs(W) do
		local d = (P.x - hx) ^ 2 + (P.y - hy) ^ 2
		if d <= nearest then near, nearest = i, d end
	end
	local to_her = math.sqrt((x - hx) ^ 2 + (y - hy) ^ 2)
	if to_her < 45.0 then near = near or #W end

	local off = tonumber(CFG.zone_big_helicopter_follow_distance) or 40.0
	off = off < 1.0 and 0.0 or math.clamp(off, 15.0, 120.0)
	H.calm = hers < 3.0 and (H.calm or 0.0) + dt or hers > 6.0 and 0.0 or H.calm or 0.0

	if off > 0.0 and H.calm > 1.5 then
		H.ring_t = (H.ring_t or 0.0) - dt
		if H.ring_t <= 0.0 then
			H.ring_t = 1.0
			local most, now, best = nil :: number?, math.atan2(hy - y, hx - x), 9.0
			H.free = nil
			for i = 0, 11 do
				local a = i * math.pi / 6
				local h = roof(x + math.cos(a) * off, y + math.sin(a) * off)
				if h then most = math.max(most or h, h) end
				local turn = math.abs(math.atan2(math.sin(a - now), math.cos(a - now)))
				if (not h or h < z + 20.0) and turn < best then best, H.free = turn, a end
			end
			H.ring = most or -1000.0
		end
	else H.ring_t = 0.0 end
	local rings = off > 0.0 and H.calm > 1.5 and (H.ring or 1000.0) + 15.0 <= z + 90.0
	local sx, sy, mx, my = nil :: number?, 0.0, 0.0, 0.0
	if rings and to_her < off + 60.0 then
		local a = math.atan2(hy - y, hx - x)
		local lead = a + 0.35
		sx, sy, mx, my = x + math.cos(lead) * off, y + math.sin(lead) * off, 0.0, 0.0
	elseif off > 0.0 then
		local left, px, py = off, x, y
		for i = #W, 1, -1 do
			local qx, qy = W[i].x, W[i].y
			local l = math.sqrt((qx - px) ^ 2 + (qy - py) ^ 2)
			if l > 0.5 then
				mx, my = (px - qx) / l * hers, (py - qy) / l * hers
				if l >= left then
					px, py, left = px + (qx - px) * left / l, py + (qy - py) * left / l, 0.0
					break
				end
			end
			left, px, py = left - l, qx, qy
		end
		sx, sy = px, py
		if H.calm > 1.5 and left > off * 0.5 and H.free then sx, sy = x + math.cos(H.free) * off, y + math.sin(H.free) * off end
	end
	local tx, ty, tz = x, y, z
	if near and to_her > 12.0 then
		local P = W[math.min(#W, near + 1 + math.floor(math.sqrt(wx * wx + wy * wy) / 16.0))]
		if P then tx, ty, tz = P.x, P.y, math.max(P.z, z) end
	end

	local up = math.clamp(tonumber(CFG.zone_big_helicopter_follow_height) or 45.0, 25.0, 150.0)
	tz += up
	H.roof_t = (H.roof_t or 1.0) + dt
	if H.roof_t >= 0.25 then
		H.roof_t = 0.0
		local most = nil :: number?
		for i = 0, 4 do
			local h = roof(hx + wx * i * 0.8, hy + wy * i * 0.8)
			if h then most = math.max(most or h, h) end
		end
		H.roof = most
	end
	if rings then tz = math.max(tz, (H.ring or z) + 15.0) end
	if not near then tz = math.clamp(H.roof and H.roof + 15.0 or z + 90.0, tz, z + 250.0) end
	if (hx - Z.x) ^ 2 + (hy - Z.y) ^ 2 < 55.0 * 55.0 then tz = math.max(tz, Z.z + Squad.heli_altitude(Z)) end
	if not near and nat(Squad.N_COLLIDED, H.vehicle) == true then H.touched = 3.0 end
	H.touched = math.max(0.0, (H.touched or 0.0) - dt)
	if H.touched > 0.0 then tz = math.max(tz, hz + 20.0) end
	local under = nat(Squad.N_ABOVE_GROUND, H.vehicle, false)
	if type(under) == "number" and under < 18.0 then tz = math.max(tz, hz + 10.0) end
	if H.low ~= true then
		H.low = true
		nat(Squad.N_NO_ROOF_HEIGHT, H.vehicle, true)
	end

	H.follow_t = (H.follow_t or 99.0) + dt
	local far = H.follow_x == nil or (x - H.follow_x) ^ 2 + (y - H.follow_y) ^ 2 >= 20.0 * 20.0 or math.abs(tz - (H.follow_z or tz)) > 12.0
	if H.follow_t >= 8.0 or far and H.follow_t >= 1.0 then
		local first = H.follow_x == nil or H.follow_t >= 99.0
		H.follow_t, H.follow_x, H.follow_y, H.follow_z = 0.0, x, y, tz
		if first then
			pcall(ncall, "PED::SET_BLOCKING_OF_NON_TEMPORARY_EVENTS", "h,b->", H.pilot, true)
			pcall(ncall, "PED::SET_PED_KEEP_TASK", "h,b->", H.pilot, true)
			for _, a in { 7, 43 } do pcall(ncall, "PED::SET_PED_COMBAT_ATTRIBUTES", "h,i32,b->", H.pilot, a, true) end
		end
		local speed = math.clamp(hers * 1.3 + 15.0, 25.0, 80.0)
		local none = string.rep(string.char(0), 16)
		pcall(ncall, Squad.N_TASK_HELI_MISSION[1], Squad.N_TASK_HELI_MISSION[2], H.pilot, H.vehicle, none, none, x, y, tz, 4, speed, 30.0, -1.0, math.max(20, math.floor(tz)), -1.0, 16,
			0.0, 0.0, 0.0, 0.0, 0.0, 0.0)
	end

	local C = H.fly
	if not C or (C.x - wx) ^ 2 + (C.y - wy) ^ 2 > 15.0 * 15.0 or math.abs(C.z - wz) > 15.0 then
		C = { x = wx, y = wy, z = math.clamp(wz, -20.0, 20.0) }
		H.fly = C
	end
	local dx, dy = tx - hx, ty - hy
	local d = math.sqrt(dx * dx + dy * dy)
	local go = math.min(95.0, math.max(0.0, to_her - 20.0) * 0.6 + hers)
	if to_her < 25.0 then go = math.min(go, hers) end
	if off > 0.0 then go = math.min(go, math.max(55.0, hers + 12.0)) end
	local bx, by = 0.0, 0.0
	if d > 3.0 and to_her > 12.0 then bx, by = dx / d * go, dy / d * go elseif hers > 1.0 then bx, by = vx * 0.9, vy * 0.9 end
	if sx then
		local ex, ey = sx - hx, sy - hy
		local e = math.sqrt(ex * ex + ey * ey)
		if rings then
			local q = e > 0.5 and math.min(9.0, e * 0.8) / e or 0.0
			bx, by = ex * q, ey * q
		elseif e < 14.0 or not near and e < 45.0 then
			bx, by = mx + ex * 0.6, my + ey * 0.6
		end
	end

	if off > 0.0 and near and not rings then
		local P, Q, V = W[near], W[math.min(#W, near + 1)], nil :: any
		for i = near + 2, math.min(#W, near + 9) do
			V = W[i]
			local ux, uy, wx2, wy2 = Q.x - P.x, Q.y - P.y, V.x - W[i - 1].x, V.y - W[i - 1].y
			local lu, lw = math.sqrt(ux * ux + uy * uy), math.sqrt(wx2 * wx2 + wy2 * wy2)
			if lu > 0.1 and lw > 0.1 and (ux * wx2 + uy * wy2) / (lu * lw) < 0.75 then
				local b = math.sqrt(bx * bx + by * by)
				local may = math.max(14.0, math.sqrt(14.0 * 14.0 + 2.0 * 16.0 * math.max(0.0, (i - near - 2) * 6.0)))
				if b > may then bx, by = bx / b * may, by / b * may end
				break
			end
		end
	end

	if off > 0.0 then
		H.eye_t = (H.eye_t or 0.0) - dt
		if H.eye_t <= 0.0 then
			H.eye_t = 0.1
			H.under, H.ahead = roof(hx, hy), nil
			for i = 1, 5 do
				local h = roof(hx + C.x * i * 0.4, hy + C.y * i * 0.4)
				local k = roof(hx + bx * i * 0.25, hy + by * i * 0.25)
				if h and h > hz - 4.0 then H.ahead = math.max(H.ahead or h, h) end
				if k and k > hz - 4.0 then H.ahead = math.max(H.ahead or k, k) end
			end
		end
	end
	local most = 20.0 * dt
	if off > 0.0 then
		if H.under and H.under > z + 3.0 then tz = math.max(tz, H.under + 12.0) end
		if H.ahead then
			tz = math.max(tz, H.ahead + 12.0)
			bx, by, most = 0.0, 0.0, 34.0 * dt
		end
	end
	local ax, ay = bx - C.x, by - C.y
	local l = math.sqrt(ax * ax + ay * ay)
	if l > most then ax, ay = ax / l * most, ay / l * most end
	C.x, C.y = C.x + ax, C.y + ay
	C.z += math.clamp(math.clamp((tz - hz) * 0.6, -22.0, 14.0) - C.z, -16.0 * dt, 16.0 * dt)
	pcall(ncall, "ENTITY::SET_ENTITY_VELOCITY", "h,v3->", H.vehicle, C.x, C.y, C.z)

	H.told_t = (H.told_t or 8.0) + dt
	if H.told_t >= 10.0 and (H.told_n or 0) < 40 then
		H.told_t, H.told_n = 0.0, (H.told_n or 0) + 1

	end
end

function Squad.chase_limit(Z: any, her: any, live: number, dt: number): boolean
	local x, y = nil :: any, nil :: any
	if her and X.exists(her) then x, y = nat(N.GET_ENTITY_COORDS, her, true) end
	local wide = math.clamp(tonumber(CFG.zone_big_chase_distance) or 100.0, 50.0, 1000.0)
	local d = type(x) == "number" and math.sqrt((x - Z.x) ^ 2 + (y - Z.y) ^ 2) or 0.0
	local on = d > (Z.chasing and wide - 20.0 or wide) and (tonumber(nat(N.GET_WANTED, her)) or 0) > 0
	if on ~= (Z.chasing == true) then
		Z.chasing, Z.chase_gap = on, 0.0

	end
	Z.chase_gap = (Z.chase_gap or 0.0) + dt
	if not on then return false end
	return live >= math.clamp(math.floor(tonumber(CFG.zone_big_chase_cruisers) or 6), 0, 12) or Z.chase_gap < math.max(1.0, tonumber(CFG.zone_big_chase_again) or 30.0)
end

function Squad.fast_car(Z: any, v: number, dt: number): ()
	Z.her_top = math.max(v, (Z.her_top or 0.0) - 4.0 * dt)
	if CFG.zone_fast_cars == false then Z.fast, Z.reach, Z.pause = 0.0, nil, nil return end
	local from = math.clamp(tonumber(CFG.zone_fast_from) or 160.0, 0.0, 500.0)
	local k = math.clamp((Z.her_top * 3.6 - from) / 60.0, 0.0, 1.0)
	local reach, rest = tonumber(CFG.zone_escape_distance) or 300.0, tonumber(CFG.zone_band_rest) or 10.0
	Z.fast = k
	Z.reach = reach + math.max(0.0, (tonumber(CFG.zone_fast_distance) or 500.0) - reach) * k
	Z.pause = rest + math.min(0.0, math.max(0.0, tonumber(CFG.zone_fast_rest) or 4.0) - rest) * k
end

local sent_t = 999.0
Core.each_frame(function(dt: number) if not SLOW.paused then sent_t += dt end end)
local function make_room(Z: any, x: number, y: number, z: number): number
	local far = math.max(450.0, (tonumber(CFG.zone_fast_distance) or 500.0) + 50.0)
	local live, n = {}, 0
	for i = #(Z.officers or {}), 1, -1 do
		local O = Z.officers[i]
		if O.down or not X.exists(O.ped) then continue end
		local ox, oy, oz = nat(N.GET_ENTITY_COORDS, O.ped, true)
		if type(ox) == "number" and dist(ox, oy, oz, x, y, z) > far and X.unseen(O.ped, far) and not (Z.spawn_state and Z.spawn_state.vehicle == O.vehicle) then
			if O.partner_rec then O.partner_rec.partner, O.partner_rec.leader = false, nil end
			Squad.erase(O.ped)
			table.remove(Z.officers, i)
		elseif O.vehicle and not live[O.vehicle] then
			live[O.vehicle] = true
			n += 1
		end
	end
	for i = #(Z.cruisers or {}), 1, -1 do
		local car = Z.cruisers[i]
		if not live[car] and not (Z.spawn_state and Z.spawn_state.vehicle == car) and X.exists(car) and X.unseen(car, 60.0) and car ~= Squad.her_car() then
			Squad.erase(car)
			table.remove(Z.cruisers, i)
		end
	end
	return n
end

local ride = nil :: any
function Squad.ride(her: any): any
	if not her then return nil end
	if nat(SLOW.N_IN_VEHICLE, her, false) == true then
		local ok, v = pcall(ncall, "PED::GET_VEHICLE_PED_IS_USING", "h,b->h", her, false)
		if ok and v and X.exists(v) then ride = v return v end
	end
	if ride and X.exists(ride) and (tonumber(nat(SLOW.N_GET_ENTITY_SPEED, ride)) or 0.0) > 4.0 then
		local x, y, z = nat(N.GET_ENTITY_COORDS, her, true)
		local cx, cy, cz = nat(N.GET_ENTITY_COORDS, ride, true)
		if type(x) == "number" and type(cx) == "number" and dist(x, y, z, cx, cy, cz) < 2.6 then return ride end
	end
	ride = nil
	return nil
end

local who, since = nil :: any, 0.0
function Squad.handover(her: any, dt: number): ()
	if not her then return end
	if who == nil then who = her return end
	if who == her then since = 0.0 return end
	since += dt
	if since < 0.5 then return end
	who, since, ride = her, 0.0, nil
	local n = 0
	for _, list in { SLOW.heist.zones, SLOW.heist.responses } do
		for _, Z in pairs(list) do
			Z.trail, Z.road_car, Z.her_was = nil, nil, nil
			for _, G in pairs(Z.gears or {}) do G.order, G.rail, G.pit, G.order_t, G.slow = nil, nil, nil, 0.0, 0.0 end
			if Z.helicopter then Z.helicopter.flight_mode, Z.helicopter.target_ped = nil, nil end
			if X.stars(Z, her) <= 0 then continue end
			for _, O in ipairs(Z.officers or {}) do
				if O.phase == "combat" and not O.down and not O.lift and not O.vault and X.exists(O.ped) then
					X.pursue(Z, O, her, "she is the other character now", true)
					n += 1
				end
			end
		end
	end

end

local Trunk = { sets = { 0xBD4D6DA8, 0xD162A6AC, 0x13531AF3, 0xD989D296, 0x0D89461C }, zombix = 0x2D06662E, cars = {} :: any, t = 0.0, at = nil :: any, open = {} :: any,
	keys = { "0x4436D42CE653B23C", "0x4DB6C93F5D4A56F6", "0x2789529865D53B4E", "0xC02A6676CD0FD867", "0xCA9223713F6EC255", "0xB1DBBDCB99195042" },
	key = nil :: string? }
Squad.Trunk = Trunk

local function lamps(car: any, T: any): ()
	local cur = tonumber(nat(Squad.N_SLOT_ITEM, car, 0x1E614435)) or 0
	local none = cur == 0 or cur == 0xFFFFFFFF or cur == 0x1E614435
	if none then pcall(ncall, "VEHICLE::_ADD_MOD_ITEM_TO_VEHICLE", "h,u32,b->", car, 0xECEABCD5, false) end
	pcall(ncall, "VEHICLE::_SET_VEHICLE_LIGHTS_FORCED_OFF", "h,b->", car, false)
	pcall(ncall, "VEHICLE::_SET_VEHICLE_CAN_OPERATE_LIGHTS", "h,b->", car, true)
	if T.n == 3 and (Trunk.told or 0) < 8 then
		Trunk.told = (Trunk.told or 0) + 1
		local _, left = pcall(ncall, "VEHICLE::GET_IS_LEFT_VEHICLE_HEADLIGHT_DAMAGED", "h->b", car)
		local _, right = pcall(ncall, "VEHICLE::GET_IS_RIGHT_VEHICLE_HEADLIGHT_DAMAGED", "h->b", car)

	end
end
local function trunk_fit(car: any, T: any): ()
	T.n += 1
	lamps(car, T)
	if CFG.cruiser_trunk_cargo ~= false then
		local slot = tonumber(nat(Squad.N_ITEM_SLOT, T.set)) or 0
		if slot <= 0 or slot >= 0xFFFFFFFF then slot = 0xD450D996 end
		local ok, cur = pcall(ncall, "VEHICLE::_GET_CURRENT_MOD_ITEM_IN_SLOT_ON_VEHICLE", "h,u32->u32", car, slot)
		T.fits = ok and cur == T.set
		if not T.fits then
			if ok and type(cur) == "number" and cur ~= 0 and cur ~= 0xFFFFFFFF and cur ~= slot then pcall(ncall, "VEHICLE::_REMOVE_MOD_ITEM_FROM_VEHICLE", "h,u32->", car, cur) end
			pcall(ncall, "VEHICLE::_ADD_MOD_ITEM_TO_VEHICLE", "h,u32,b->", car, T.set, false)
		end
	end
	if T.n >= 4 then
		T.fit = true

	end
end
local function zombix(): number
	local ok, inv = pcall(ncall, "INVENTORY::_INVENTORY_GET_INVENTORY_ID_FROM_PED", "h->i32", player())
	if not ok or type(inv) ~= "number" then return -1 end
	local ok2, n = pcall(ncall, "INVENTORY::_INVENTORY_GET_ITEM_QUANTITY_WITH_ITEMID", "i32,u32,b->u32", inv, Trunk.zombix, false)
	return ok2 and tonumber(n) or -1
end
local function trunk_fill(car: any, T: any): ()
	T.items = T.items or {}
	local W = T.make
	if W then
		W.t += 0.1
		local e = Props.new(W.x, W.y, W.z, 1.2, Trunk.key, W.old)
		if e then
			T.make = nil
			table.insert(T.items, e)
			Props.attach(e, car, 0, (#T.items - (T.left + 1) * 0.5) * 0.16, -1.85, 0.28, 0.0, 0.0, 0.6)

		elseif W.t > 3.0 then
			T.make, T.fails = nil, (T.fails or 0) + 1
		end
		return
	end
	if #T.items >= T.left or (T.fails or 0) >= 3 then return end
	if not Trunk.key then
		for _, k in Trunk.keys do if Props.valid(k) then Trunk.key = k break end end

		if not Trunk.key then T.fails = 3 return end
	end
	if not Props.loaded(Trunk.key) then Props.want(Trunk.key) return end
	local x, y, z = nat(N.GET_ENTITY_COORDS, car, true)
	if type(x) ~= "number" then return end
	T.make = { x = x, y = y, z = z + 1.4, t = 0.0, old = Props.before(x, y, z + 1.4, 1.2, Trunk.key) }
	if not Props.make(Trunk.key, x, y, z + 1.4) then T.make, T.fails = nil, (T.fails or 0) + 1 end
end
local function trunk_empty(T: any): ()
	for _, e in ipairs(T.items or {}) do Props.kill(e) end
	T.items, T.make = nil, nil
end
local function trunk_leave(): ()
	if not Trunk.at then return end
	Trunk.at = nil
	CustomPrompt.drop("trunk")
end
Core.each_frame(function(dt: number)
	if SLOW.paused or dt <= 0.0 then return end
	Trunk.slow = (Trunk.slow or 0.0) + dt
	if Trunk.slow >= 0.1 then
		Trunk.slow = 0.0
		if Trunk.owed then
			Trunk.owed.t += 0.1
			if Trunk.owed.t >= 1.5 then
				local now = zombix()
				local O = Trunk.owed.O
				local missing = Trunk.owed.n - math.max(0, now - O.had)
				if missing > 0 then pcall(ncall, "VISE::_GIVE_ITEM_TO_PED", "h,u32,i32->i32", player(), Trunk.zombix, missing) end

				O.had = now + math.max(0, missing)
				Trunk.owed = nil
			end
		end
		for car, O in pairs(Trunk.open) do
			local T = Trunk.cars[car]
			if not T or not X.exists(car) then
				if T then trunk_empty(T) end
				Trunk.open[car] = nil
				continue
			end
			trunk_fill(car, T)
			for i = #(T.items or {}), 1, -1 do
				local e = T.items[i]
				if not vise.native.handle_valid(e) or not X.exists(e) then
					table.remove(T.items, i)
					T.left -= 1
					local W = Trunk.owed or { O = O, n = 0 }
					W.n, W.t = W.n + 1, 0.0
					Trunk.owed = W
				end
			end
			local me = player()
			local x, y, z = nat(N.GET_ENTITY_COORDS, car, true)
			local hx, hy, hz = nil :: any, nil :: any, nil :: any
			if me then hx, hy, hz = nat(N.GET_ENTITY_COORDS, me, true) end
			local near = type(x) == "number" and type(hx) == "number" and dist(x, y, z, hx, hy, hz) < 7.0 and nat(SLOW.N_IN_VEHICLE, me, false) ~= true
			O.t = near and T.left > 0 and 0.0 or O.t + 0.1
			if O.t >= (near and 6.0 or 2.0) then
				pcall(ncall, "VEHICLE::SET_VEHICLE_DOOR_SHUT", "h,i32,b->", car, 5, false)
				trunk_empty(T)
				Trunk.open[car] = nil
			end
		end
	end
	Trunk.t += dt
	if Trunk.t >= 0.5 then
		Trunk.t = 0.0
		for car in pairs(Trunk.cars) do if not X.exists(car) then Trunk.cars[car] = nil end end
		if next(Squad.ours) == nil then trunk_leave() return end
		local me = player()
		local x, y, z = nil :: any, nil :: any, nil :: any
		if me then x, y, z = nat(N.GET_ENTITY_COORDS, me, true) end
		local afoot = type(x) == "number" and nat(SLOW.N_IN_VEHICLE, me, false) ~= true
		local most = math.clamp(math.floor(tonumber(CFG.cruiser_trunk_zombix) or 1), 0, 5)
		local best, near = nil :: any, 2.2
		for car in pairs(Squad.ours) do
			if not X.exists(car) then continue end
			local T = Trunk.cars[car]
			if not T then
				Trunk.turn = (Trunk.turn or 0) % #Trunk.sets + 1
				T = { set = Trunk.sets[Trunk.turn], n = 0, fit = false, left = most }
				Trunk.cars[car] = T
				continue
			end
			if not T.fit then trunk_fit(car, T) end
			if not afoot or T.left <= 0 or Trunk.open[car] then continue end
			local cx, cy, cz = nat(N.GET_ENTITY_COORDS, car, true)
			if type(cx) ~= "number" or dist(x, y, z, cx, cy, cz) > 6.0 then continue end
			local fx, fy = nat({ "ENTITY::GET_ENTITY_FORWARD_VECTOR", "h->v3" }, car)
			if type(fx) ~= "number" or (tonumber(nat(SLOW.N_GET_ENTITY_SPEED, car)) or 0.0) > 0.5 then continue end
			local driver = nat(SEAT, car, -1)
			if type(driver) == "string" and X.exists(driver) then continue end
			local sx, sy = cx - fx * 2.6, cy - fy * 2.6
			local d = dist(x, y, z, sx, sy, cz)

			if d < 3.0 then
				local okr, ratio = pcall(ncall, "VEHICLE::GET_VEHICLE_DOOR_ANGLE_RATIO", "h,i32->f32", car, 5)
				if okr and type(ratio) == "number" and ratio > 0.3 then Trunk.open[car] = { t = 0.0, had = zombix() } continue end
			end
			if d < near then best, near = { car = car, x = sx, y = sy, z = cz }, d end
		end
		if best then Trunk.at = best else trunk_leave() end
	end
	local A = Trunk.at
	if not A then return end
	if not CustomPrompt.show("trunk", 1, { x = A.x, y = A.y, z = A.z, h = 0.0, grey = Prompts.faded("trunk_open") }, 0.0, 0.35, Prompts.get("trunk_open"), dt) then return end
	trunk_leave()
	pcall(ncall, "VEHICLE::SET_VEHICLE_DOOR_OPEN", "h,i32,b,b->", A.car, 5, false, false)
	Trunk.open[A.car] = { t = 0.0, had = zombix() }
end)

Core.each_frame(function(dt: number)
	if SLOW.paused or dt <= 0.0 or CFG.zone_helicopter_searchlight == false then return end
	for _, list in { SLOW.heist.zones, SLOW.heist.responses } do
		for _, Z in pairs(list) do
			local H = Z.helicopter
			if not H or not H.vehicle or not H.pilot or H.down or not X.exists(H.vehicle) then continue end
			H.lamp_t = (H.lamp_t or 1.0) - dt
			if H.lamp_t > 0.0 then continue end
			H.lamp_t = 3.0

			H.lamp_n = (H.lamp_n or 0) + 1
			if H.lamp_n <= 3 then pcall(ncall, "VEHICLE::_ADD_MOD_ITEM_TO_VEHICLE", "h,u32,b->", H.vehicle, 0x4B4B5159, false) end
			local hour = tonumber(nat({ "CLOCK::GET_CLOCK_HOURS", "->i32" })) or 12
			local dark = hour >= 20 or hour < 6
			local ok, on = pcall(ncall, "VEHICLE::IS_VEHICLE_SEARCHLIGHT_ON", "h->b", H.vehicle)
			if ok and (on == true) ~= dark then pcall(ncall, "VEHICLE::SET_VEHICLE_SEARCHLIGHT", "h,b,b,b->", H.vehicle, dark, true, false) end

			if H.flight_mode == "follow" then
				H.aim_t = (H.aim_t or 99.0) + 3.0
				local her = player()
				if her and (H.aim_t >= 15.0 or H.aim_at ~= her) then
					H.aim_t, H.aim_at = 0.0, her
					local okc, why = pcall(ncall, Squad.N_TASK_HELI_CHASE[1], Squad.N_TASK_HELI_CHASE[2], H.pilot, her, 0.0, -30.0, 45.0)
					if not H.aim_said then
						H.aim_said = true

					end
				end
			else H.aim_at = nil end
			if dark and H.lamp_n >= 3 and not H.lamp_said then
				H.lamp_said = true
				local _, has = pcall(ncall, "VEHICLE::_DOES_VEHICLE_HAVE_A_SEARCHLIGHT", "h->b", H.vehicle)

			end
		end
	end
end)

local hold_t = 0.0
Core.each_frame(function(dt: number)
	local k = math.clamp(tonumber(CFG.player_car_grip) or 0.8, 0.0, 2.0)
	if k <= 0.0 or SLOW.paused or dt <= 0.0 then return end
	local car = hers and hers.car
	if not car then
		if next(SLOW.heist.zones) == nil and next(SLOW.heist.responses) == nil then return end
		local me = player()
		if not me or (tonumber(nat(N.GET_WANTED, me)) or 0) <= 0 or nat(SLOW.N_IN_VEHICLE, me, false) ~= true then return end
		car = Squad.ride(me)
	end
	if not car or not X.exists(car) or nat(ALL_WHEELS, car) ~= true then return end
	hold_t -= dt
	if hold_t <= 0.0 then
		hold_t = 1.0
		pcall(ncall, "VEHICLE::SET_VEHICLE_REDUCE_GRIP", "h,b->", car, false)
	end
	local full = math.min(1.0, (tonumber(nat(SLOW.N_GET_ENTITY_SPEED, car)) or 0.0) / 20.0)
	if full > 0.1 then pcall(ncall, Squad.N_PRESS[1], Squad.N_PRESS[2], car, 1, 0.0, 0.0, -k * 9.81 * full * full * math.min(dt, 0.1), 0, true, true, false) end
end)
function Squad.her_car(): any
	local me = player()
	if not me or nat(SLOW.N_IN_VEHICLE, me, false) ~= true then return nil end
	local ok, v = pcall(ncall, "PED::GET_VEHICLE_PED_IS_USING", "h,b->h", me, false)
	return ok and v or nil
end
function Squad.comeback(Z: any, her: any, dt: number): boolean
	local A = Z.again or { clear = 0.0, look = 0.0, live = 0 }
	Z.again = A
	local most = math.floor(tonumber(CFG.zone_cruisers_max) or 3)
	if A.over or CFG.zone_return == false or most <= 0 then A.on = false return false end
	A.first = A.first or Z.retreating == true or #Z.cruisers >= most
	local x, y, z = nil :: any, nil :: any, nil :: any
	if her and X.exists(her) then x, y, z = nat(N.GET_ENTITY_COORDS, her, true) end
	if type(x) ~= "number" then return false end
	local stars = CFG.zone_player_engage and tonumber(nat(N.GET_WANTED, her)) or 0
	if stars > 0 then A.on, A.clear = true, 0.0
	elseif A.on then
		A.clear += dt
		if A.clear >= (tonumber(CFG.zone_pursuit_stars_clear_seconds) or 8.0) then
			A.on, A.over, A.go, Z.far = false, true, false, nil

			return false
		end
	end
	if A.on and A.first and not A.go and stars >= math.clamp(math.floor(tonumber(CFG.zone_return_stars) or 5), 1, 5) then
		A.go, A.went = true, true
		if Z.spawn_state and Z.spawn_state.driver then Z.spawn_state = nil end

	end
	if not A.go then return false end
	Z.far = { x = x, y = y, z = z }
	if Z.spawn_state then
		if A.sent ~= Z.spawn_state then A.sent, sent_t = Z.spawn_state, 0.0 end
		return true
	end
	A.look -= dt
	if A.look <= 0.0 then
		A.look = 1.0
		A.live = make_room(Z, x, y, z)
	end
	return stars > 0 and A.live < math.clamp(math.floor(tonumber(CFG.zone_return_cruisers) or 3), 0, 12) and sent_t >= math.max(5.0, tonumber(CFG.zone_return_seconds) or 30.0)
end

end
