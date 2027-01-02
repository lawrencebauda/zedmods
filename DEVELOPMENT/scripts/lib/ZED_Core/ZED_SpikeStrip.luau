--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]]
-- ============================================================================
-- ZED_Bank SPIKE STRIP - our own: a police cruiser gets in front of her and drops a spike strip from its rear (asked for by the user, 2026-12-31).
-- The game has no such thing for its police; what is the game's: the strip itself (a prop), the tyres and how a car drives without them.
--
--   local Spikes = require("ZED_Core/ZED_SpikeStrip")           only ZED_DeathSquad.luau uses it
--   Spikes.lead(zone, car, gear, her, dt)    every frame for every car in a chase. true = this one is at it, no PIT now
--   Spikes.tick(her_car, dt)                 every frame: the strips on the road, her tyres, the clean-up
--   Spikes.down                              the strips that lie on the road
--
-- HER OWN (asked for by the user): at the wheel of one of OUR cruisers, no other police car, key_spikes drops one behind her. It takes the tyres of
-- every car that rolls over it, only our cruisers take no damage.
--
-- HOW IT GOES:  passes    a cruiser drives beside her until it is in front, then into her lane
--               drops     each cruiser has zone_spikes_ammo of them; only far enough ahead that she can still steer around it (0.9 s, at least 16 m). Only now the strip is made, no car carries one
--                         (wished by the user, it costs nothing until then). Hidden until all of it is there, some frames later: it falls and unfolds across the lane
--               hits      every wheel of hers that rolls over it loses its tyre, no other one. Police tyres are run-flat, the cruisers behind her do not care
-- Settings: zone_spikes* in ZED_Settings.luau. vise.log: lines with "spikes:".
-- Adapted for GTA VI + VISE only (no GTA V / FiveM); read AI_MODDING_CONTEXT.md before changing a native.
-- ============================================================================
local Core = require("ZED_Core/ZED_Core")
local LOGS = Core.LOGS -- ZED_Logs.luau is there
local Props = require("ZED_Core/ZED_Props") -- every object of the mod: made, moved and deleted there
local Sound = require("ZED_Core/ZED_Sound")
local Input = require("ZED_Core/ZED_Input")
local CustomPrompt = require("ZED_Core/ZED_CustomPrompt")
local Prompts = require("ZED_Core/ZED_Prompts")
local CFG, N, nat, log_, SLOW = Core.CFG, Core.N, Core.nat, Core.log, Core.SLOW

local Spikes = { down = {} :: { any }, going = {} :: { any }, fails = 0, dq = {} :: { [any]: boolean } } :: any

Spikes.MODEL = "prop_am_ld_stinger_01a" -- Kerosene's list of the props in the game (data/objects.txt)
-- WHERE IT LANDS: all numbers stand in ZED_Settings.luau, zone_spikes_ahead_seconds / _min / _max, zone_spikes_width, zone_spikes_behind. How high the road is there the game itself says,
-- for every piece: ground() below. No physics: it is put there and stays. LIFT = metres above the road
local function number(key: string, usual: number, lo: number, hi: number): number return math.clamp(tonumber(CFG[key]) or usual, lo, hi) end
function Spikes.behind(): number return number("zone_spikes_behind", 2.7, 2.0, 6.0) end
-- how far in front of her (middle to middle) the cruiser has to be: from her front bumper to the strip, and from there to its own middle
Spikes.NOSE = 2.3
function Spikes.need(v: number): number
	local lo = number("zone_spikes_ahead_min", 7.0, 4.0, 60.0)
	return math.clamp(v * number("zone_spikes_ahead_seconds", 0.4, 0.1, 3.0), lo, math.max(lo, number("zone_spikes_ahead_max", 20.0, 4.0, 120.0))) + Spikes.NOSE + Spikes.behind()
end
Spikes.LIFT = 0.01
Spikes.STAY = { still = 30.0, hit = 10.0 } -- seconds it lies there: untouched, driven over. Never taken away while she looks at it from near
-- where the wheels of a car are from its middle: to the right, forwards; and the number the game has for the tyre
Spikes.WHEELS = { { -0.82, 1.45, 0 }, { 0.82, 1.45, 1 }, { -0.82, -1.40, 4 }, { 0.82, -1.40, 5 } }
local FORWARD = { "ENTITY::GET_ENTITY_FORWARD_VECTOR", "h->v3" }
local ALL_WHEELS = { "VEHICLE::IS_VEHICLE_ON_ALL_WHEELS", "h->b" }
local CAN_BURST = { "0x04A118052839F2CC", "h->b" } -- VEHICLE::GET_VEHICLE_TYRES_CAN_BURST
local IS_BURST = { "0x0522993D57192214", "h,i32,b->b" } -- VEHICLE::IS_VEHICLE_TYRE_BURST
local BURST = { "0x7EBEF0D1E7E88C8D", "h,i32,b,f32->" } -- VEHICLE::SET_VEHICLE_TYRE_BURST
local SET_CAN_BURST = { "VEHICLE::SET_VEHICLE_TYRES_CAN_BURST", "h,b->" }
local ABOVE_GROUND = { "0x5F709C16F2C4A451", "h,b->f32" } -- ENTITY::GET_ENTITY_HEIGHT_ABOVE_GROUND
local GROUND = { "0x9CE61954D5D63565", "v3,buf,buf->b" } -- MISC::GET_GROUND_Z_AND_NORMAL_FOR_3D_COORD
local ON_GROUND = { "0x11DF055CA757AF15", "h,b,b->b" } -- OBJECT::PLACE_OBJECT_ON_GROUND_PROPERLY
local ON_SCREEN = { "0x272487E09EC3EA2A", "h->b" } -- ENTITY::IS_ENTITY_ON_SCREEN

local SEAT = { "VEHICLE::GET_PED_IN_VEHICLE_SEAT", "h,i32->h" }
local NEAREST = { "VISE::_POOL_FIND_NEAREST", "i32,f32,f32,f32,f32,h->h" } -- 1 = vehicles
-- A TYRE OVER THE STRIP BLOWS OUT, down to the rim at once (wished by the user, build .254; before, it only lost its air). Third value of the game's call = onRim. spikes_blow_tyres = false: only flat
local function blows(): boolean return CFG.spikes_blow_tyres ~= false end
local function burst(car: any, tyre: number): () pcall(vise.native.call, BURST[1], BURST[2], car, tyre, blows(), 1000.0) end
local function there(e: any): boolean return e ~= nil and nat(N.ENTITY_EXISTS, e) == true end
local said = 0
local function say(text: string): ()
	if said < 150 then
		said += 1
		if LOGS then log_("spikes: " .. text) end
	end
end

-- THE MODEL: is it there, and how is it built? Which of its sides is the long one, the game says.
local M = nil :: any
local function model(dt: number): any
	if M and (M.ok or M.bad) then return M.ok and M or nil end
	if not M then
		local ok, key = pcall(vise.mm3_64, Spikes.MODEL)
		M = { key = ok and type(key) == "string" and key or nil, t = 0.0 }
		if not M.key or not Props.can_make() then
			M.bad = true
			if LOGS then say("not possible with this VISE") end
			return nil
		end
		Props.want(M.key)
	end
	M.t += dt
	if not Props.loaded(M.key) then
		if M.t > 20.0 then
			M.bad = true
			if LOGS then say("the game does not load " .. Spikes.MODEL .. ", no spike strips") end
		end
		return nil
	end
	local a, b = buffer.create(32), buffer.create(32)
	pcall(vise.native.call, "0x2FAB58182347222A", "u64,buf,buf->", M.key, a, b) -- MISC::GET_MODEL_DIMENSIONS
	local x0, y0, z0, x1, y1 = buffer.readf32(a, 0), buffer.readf32(a, 4), buffer.readf32(a, 8), buffer.readf32(b, 0), buffer.readf32(b, 4)
	local w, d = x1 - x0, y1 - y0
	if math.max(w, d) < 0.2 or math.max(w, d) > 12.0 then
		M.bad = true
		if LOGS then say(string.format("%s has no usable size (%.2f x %.2f m)", Spikes.MODEL, w, d)) end
		return nil
	end
	M.turned = d > w -- its long side is its y axis: it is turned a quarter
	M.len = math.max(w, d)
	M.n = math.clamp(math.ceil(number("zone_spikes_width", 4.6, 1.5, 5.7) / M.len - 0.15), 1, 3)
	M.mx, M.my, M.low = (x0 + x1) / 2, (y0 + y1) / 2, z0
	M.ok = true
	if LOGS then say(string.format("%s is %.2f x %.2f m, %d side by side", Spikes.MODEL, w, d, M.n)) end
	return M
end

local function kill(list: any): ()
	for _, e in ipairs(list) do Props.kill(e) end
	table.clear(list)
end

-- the pieces of a strip that has just been dropped: made all at once, under the road, so nobody sees them before they are hidden. true = all there.
-- Each one at a spot of its own, six metres from the next, and looked for THERE: the game only ever tells the nearest one, so with all of them in one place it named the
-- first again and again and the strip never got ready (vise.log, build .214: three times B, no strip). Not there after 0.6 s: once more, on the road.
local function make(L: any, dt: number): boolean
	local m = L.m
	local function ask(P: any, z: number): ()
		P.z, P.old = z, Props.before(P.x, P.y, z, 2.8, m.key)
		if Props.make(m.key, P.x, P.y, z) then P.asked = true else P.no = true end
	end
	if not L.spots then
		L.spots, L.wait = {}, 0.0
		for i = 1, m.n do
			local off = (i - (m.n + 1) / 2) * 6.0
			local P = { x = L.x + L.ax * off, y = L.y + L.ay * off } :: any
			L.spots[i] = P
			ask(P, L.z - 3.0)
		end
		return false
	end
	L.wait += dt
	local all = true
	for _, P in ipairs(L.spots) do
		if not P.e and P.asked then
			local e = Props.new(P.x, P.y, P.z, 2.8, m.key, P.old)
			if e then
				P.e = e
				Props.ghost(e)
				L.parts[#L.parts + 1] = e
			elseif L.wait > 0.6 and not P.second then
				P.second = true
				ask(P, L.z + 0.3)
			end
		end
		all = all and P.e ~= nil
	end
	if not all and L.wait > 2.0 then
		local no = 0
		for _, P in ipairs(L.spots) do if P.no then no += 1 end end
		if LOGS then say(string.format("%d of %d pieces are there, %d refused by the game", #L.parts, m.n, no)) end
		if #L.parts > 0 then -- better a short one than none
			L.half = #L.parts * m.len / 2
			return true
		end
		L.failed = true
	end
	return all
end

-- THE ROAD under a point, looked for downwards from zfrom: its height and which way it leans (the normal). nil = none found.
-- Up to build .219 the height was worked out from the car: its middle minus the game's "height above ground". That put the strip deep under the road (reported by the user).
local function ground(x: number, y: number, zfrom: number): (number?, number, number, number)
	local out, n = buffer.create(16), buffer.create(16)
	if nat(GROUND, x, y, zfrom, out, n) ~= true then return nil, 0.0, 0.0, 1.0 end
	local z, nx, ny, nz = buffer.readf32(out, 0), buffer.readf32(n, 0), buffer.readf32(n, 4), buffer.readf32(n, 8)
	if math.abs(z - zfrom) > 6.0 then return nil, 0.0, 0.0, 1.0 end
	if nz < 0.5 then nx, ny, nz = 0.0, 0.0, 1.0 end
	return z, nx, ny, nz
end
-- a piece where it belongs: q = 0 folded up behind the car, 1 = lies across the lane, each piece on its own bit of road
local function put(L: any, q: number): ()
	local m = L.m
	local count = #L.parts
	for i, e in ipairs(L.parts) do
		local at = (i - (count + 1) / 2) * m.len
		local G = L.road[i]
		if not G then
			local z, nx, ny, nz = ground(L.x + L.ax * at, L.y + L.ay * at, L.from)
			-- how much the road rises forwards and to the right
			G = { z = z or L.z, found = z ~= nil, f = -(nx * L.fx + ny * L.fy) / nz, a = -(nx * L.ax + ny * L.ay) / nz }
			L.road[i] = G
		end
		local x, y = L.x + L.ax * at * q, L.y + L.ay * at * q
		local h = L.h + (m.turned and math.pi / 2 or 0.0)
		local c, s = math.cos(h), math.sin(h)
		x, y = x - (m.mx * c - m.my * s), y - (m.mx * s + m.my * c)
		local z = L.z + (G.z - L.z) * q - m.low + Spikes.LIFT + 0.45 * (1 - q) ^ 2
		local f, a = math.clamp(math.atan(G.f), -0.5, 0.5), math.clamp(math.atan(G.a), -0.5, 0.5)
		nat(N.SET_COORDS, e, x, y, z, false, false, false, 0.0)
		if m.turned then nat(N.SET_ROT, e, -a, -f, h % (2 * math.pi), 2, false) else nat(N.SET_ROT, e, f, -a, h % (2 * math.pi), 2, false) end
		if q >= 1.0 and not G.done then
			G.done = true
			if not G.found then nat(ON_GROUND, e, false, false) end -- no road found: the game puts it down itself
			local _, _, now = nat(N.GET_ENTITY_COORDS, e, true)
			if LOGS then say(string.format("piece %d lies at %.2f %.2f %.2f, the road there is at %s, the car's middle was at %.2f, \"height above ground\" %.2f", i, x, y, tonumber(now) or z,
				G.found and string.format("%.2f", G.z) or "not found", L.car_z, L.up)) end
		end
	end
end

-- DROPS it from the rear of the car
local function drop(car: any, m: any): any -- the strip, nil = it did not work
	local x, y, z = nat(N.GET_ENTITY_COORDS, car, true)
	local fx, fy = nat(FORWARD, car)
	if type(x) ~= "number" or type(fx) ~= "number" then return nil end
	local h = math.atan2(-fx, fy) -- the way its nose points
	local back = Spikes.behind()
	local bx, by = x - fx * back, y - fy * back
	local from = z + 1.0 -- looked for from here downwards: under a bridge it is not the road above
	local road = ground(bx, by, from) or ground(x, y, from) or z
	local L = { parts = {}, m = m, t = 0.0, h = h, x = bx, y = by, z = road, from = from, road = {}, car_z = z, up = tonumber(nat(ABOVE_GROUND, car, false)) or -1.0, cars = {}, hit = 0, check = {} } :: any
	L.fx, L.fy = -math.sin(h), math.cos(h) -- along the road
	L.ax, L.ay = math.cos(h), math.sin(h) -- across it
	L.half = m.n * m.len / 2
	table.insert(Spikes.down, L)
	return L
end

-- HOW MANY A CRUISER HAS LEFT. One of ours that she has stolen has only what its officers have not used.
Spikes.used = {} :: { [any]: number }
function Spikes.left(car: any, setting: any): number -- 0 in the settings = no limit
	local most = math.floor(tonumber(setting) or 3)
	return most <= 0 and 99 or math.max(0, most - (Spikes.used[car] or 0))
end
local function spent(car: any): () Spikes.used[car] = (Spikes.used[car] or 0) + 1 end

-- THE WAY THERE: more speed ahead (to v) and to her right, its nose follows. Never more in a frame than a very strong car could do, seen from the speed it REALLY has: up to build
-- .222 it was told its speed outright, so nothing it hit could slow it down and everything flew away (reported by the user). Sideways it has to be more than the tyres hold (about
-- 10 m/s2): with less, all cruisers stayed behind her (build .213).
local function drive(car: any, D: any, H: any, v: number, side: number, want: number, me: any, dt: number): ()
	local quick, across = math.max(14.0, H.v * 0.3) * me.boost, 30.0
	local a, s = me.vx * H.fx + me.vy * H.fy, me.vx * H.fy - me.vy * H.fx -- what it has now: ahead, to her right
	local ws = math.clamp((want - side) * 2.0, -5.5, 5.5)
	D.v = a + math.clamp(v - a, -12.0 * dt, quick * dt)
	D.s = s + math.clamp(ws - s, -across * dt, across * dt)
	local tx, ty = H.fx * D.v + H.fy * D.s, H.fy * D.v - H.fx * D.s
	pcall(vise.native.call, "ENTITY::SET_ENTITY_VELOCITY", "h,v3->", car, tx, ty, me.vz) -- up and down is the road's business
	local wx, wy = H.fx * D.v + H.fy * ws, H.fy * D.v - H.fx * ws -- the way it wants to go: its nose goes there, so the tyres help
	local turn = math.atan2(wx * me.fy - wy * me.fx, wx * me.fx + wy * me.fy) -- plus = to the right of its nose
	pcall(vise.native.call, "ENTITY::SET_ENTITY_ANGULAR_VELOCITY", "h,v3->", car, 0.0, 0.0, -math.clamp(turn * 8.0, -3.0, 3.0))
end
-- SOMEBODY IN THE WAY? Looks at the road ahead of it, near and further away in turn, every 0.05 s. Gives how fast it may go so that it does not hit him, 999 = free
local function blocked(car: any, D: any, her: any, x: number, y: number, z: number, me: any, dt: number): number
	D.look = (D.look or 0.0) - dt
	D.slow = D.slow or {}
	if D.look <= 0.0 then
		D.look, D.turn = 0.05, (D.turn or 0) % 3 + 1
		local i = D.turn
		D.slow[i] = nil
		local v = math.sqrt(me.vx * me.vx + me.vy * me.vy)
		if v < 3.0 then return 999.0 end
		local dx, dy = me.vx / v, me.vy / v
		local mid, r = ({ 9.0, 26.0, 50.0 })[i], ({ 7.0, 11.0, 14.0 })[i] -- 2 to 64 m ahead; the car itself is never inside
		if i > 1 and v * 1.7 < mid - r then return math.min(D.slow[1] or 999.0, D.slow[2] or 999.0, D.slow[3] or 999.0) end
		local c = nat(NEAREST, 1, x + dx * mid, y + dy * mid, z, r, her) -- not her: she is right beside it
		if type(c) == "string" and vise.native.handle_valid(c) and c ~= car and c ~= her then
			local ox, oy, oz = nat(N.GET_ENTITY_COORDS, c, true)
			local ux, uy = nat(SLOW.N_ENTITY_VELOCITY, c, false)
			if type(ox) == "number" and math.abs(oz - z) < 4.0 then
				if type(ux) ~= "number" then ux, uy = 0.0, 0.0 end
				local ahead, off = (ox - x) * dx + (oy - y) * dy, math.abs((ox - x) * dy - (oy - y) * dx)
				if ahead > 2.0 and off < 2.4 then D.slow[i] = math.max(0.0, ux * dx + uy * dy) + math.sqrt(2.0 * 9.0 * math.max(0.0, ahead - 7.0)) end
			end
		end
	end
	return math.min(D.slow[1] or 999.0, D.slow[2] or 999.0, D.slow[3] or 999.0)
end
local function shut(J: any): () J.car, J.guard, J.lost = nil, nil, 0.0 end
-- the car is out of it: on its roof, engine dead
function Spikes.stop(Z: any, car: any, why: string): ()
	local J = Z.spikes
	if not J then return end
	if J.peel and J.peel.car == car then J.peel = nil end
	if J.guard and J.guard.car == car then J.guard = nil end
	if J.car == car then
		if LOGS then say("he gives it up: " .. why) end
		J.off = 3.0
		shut(J)
	end
end
-- it has hit something or is off its wheels: nothing moves it now, the job waits for a second or so
function Spikes.wait(Z: any, car: any, G: any, dt: number): ()
	local J = Z.spikes
	if not J then return end
	if J.peel and J.peel.car == car then J.peel = nil end
	if J.guard and J.guard.car == car then J.guard = nil end
	if J.car ~= car then return end
	J.stamp = SLOW.frames
	J.t += dt
	J.crash = (J.crash or 0.0) + dt
	if G.air > 1.0 or J.crash > 2.5 then Spikes.stop(Z, car, G.air > 1.0 and "his car has turned over" or "he has hit too much") end
end

-- WHO GOES IN FRONT, and the way there. J = the job, one per zone at a time.
--   1. passes: out to the side, a boost (zone_spikes_boost), past her nose           2. a second one closes the other side of her lane, so she cannot simply swerve
--   3. cuts in where she WILL be (in a bend she comes further round), drops          4. peels off to the side, at speed, so it is out of the way
-- 2 and 4 = zone_spikes_tactics. AIM: zone_spikes_accuracy out of 100 are laid across her path, the others beside it. Steering around one is still hers to do.
function Spikes.lead(Z: any, car: any, G: any, H: any, dt: number): boolean
	if CFG.zone_spikes == false then return false end
	local J = Z.spikes
	if not J then
		J = { off = tonumber(CFG.zone_spikes_first) or 12.0, lost = 0.0 }
		Z.spikes = J
	end
	Spikes.going[Z] = J
	if J.stamp ~= SLOW.frames then -- once a frame, whichever car asks first
		J.stamp = SLOW.frames
		J.off = math.max(0.0, J.off - dt)
		-- is she driving straight on? bend = how fast she turns, plus = to her right
		local bend = J.fx and (J.fy * H.fx - J.fx * H.fy) / dt or 0.0
		J.fx, J.fy = H.fx, H.fy
		J.bend = (J.bend or 0.0) + (math.clamp(bend, -1.0, 1.0) - (J.bend or 0.0)) * math.min(1.0, 8.0 * dt)
		J.straight = math.abs(bend) < 0.45 and (J.straight or 0.0) + dt or 0.0
	end
	if M and M.bad or Spikes.fails >= 6 then return false end
	if J.car and J.car ~= car and not there(J.car) then shut(J) end
	local tactics = CFG.zone_spikes_tactics ~= false
	local peel = J.peel and J.peel.car == car and J.peel or nil
	local helps = tactics and J.car and J.car ~= car and (J.guard == nil or J.guard.car == car)
	if J.car and J.car ~= car and not helps and not peel then return false end
	local x, y, z = nat(N.GET_ENTITY_COORDS, car, true)
	local fx, fy = nat(FORWARD, car)
	local vx, vy, vz = nat(SLOW.N_ENTITY_VELOCITY, car, false)
	if type(x) ~= "number" or type(fx) ~= "number" or type(vx) ~= "number" then return false end
	local rx, ry = x - H.x, y - H.y
	local along, side = rx * H.fx + ry * H.fy, rx * H.fy - ry * H.fx -- plus = in front of her; plus = on her right
	local v, real = vx * H.fx + vy * H.fy, math.sqrt(vx * vx + vy * vy)
	local same = fx * H.fx + fy * H.fy
	local me = { fx = fx, fy = fy, vx = vx, vy = vy, vz = tonumber(vz) or 0.0, boost = math.clamp(tonumber(CFG.zone_spikes_boost) or 1.0, 0.3, 3.0) }
	-- 4. off to the side after the drop
	if peel then
		peel.t -= dt
		if peel.t <= 0.0 or same < 0.6 or real < 4.0 or nat(ALL_WHEELS, car) ~= true then J.peel = nil return false end
		drive(car, peel, H, math.max(H.v, 3.0) + 9.0, side, peel.side, me, dt)
		return true
	end
	-- uphill 40 m further on is much higher than 3 m: with a fixed limit most of them were called off for nothing (vise.log, build .221)
	local level = math.abs(z - H.z) < 3.0 + 0.2 * math.abs(along)
	-- 2. the one beside her
	if helps then
		local on = J.along and J.along > -4.0 and level and same > 0.8 and along > -30.0 and along < 4.0 and math.abs(side) < 8.0 and H.v > 6.0 and not G.pit and nat(ALL_WHEELS, car) == true
		if not on then
			if J.guard then J.guard = nil end
			return false
		end
		local D = J.guard
		if not D then
			D = { car = car, v = math.max(v, 3.0), s = 0.0 }
			J.guard = D
		end
		local out = side * -J.by > 2.3 -- on his side of her already
		local go = if out or along < -8.5 then H.v + math.clamp((-1.5 - along) * 0.8, -6.0, 9.0) else H.v - 1.5 -- never into her from behind
		drive(car, D, H, math.max(math.min(go, blocked(car, D, Z.road_car, x, y, z, me, dt)), 0.0), side, -J.by * 3.5, me, dt)
		return true
	end
	-- how fast she drives does not matter (wished by the user), only that she does not reverse
	local fits = H.v > 0.5 and same > 0.65 and level and math.abs(side) < 12.0 and along > -60.0 and along < 70.0
	if not J.car then
		if J.off > 0.0 or J.straight < 0.3 or not fits or v < H.v - 20.0 or G.pit or nat(ALL_WHEELS, car) ~= true or (G.eng or 1.0) < 0.45 and CFG.cruiser_damaged_engine ~= false or Spikes.left(car, CFG.zone_spikes_ammo) <= 0 then return false end
		J.car, J.t, J.lost, J.guard, J.crash, J.stands, J.slow = car, 0.0, 0.0, nil, 0.0, 0.0, nil
		J.by = (side >= 0.0 and 1.0 or -1.0) * (J.flip and -1.0 or 1.0) -- the last one did not get past on that side: the other one
		J.v, J.s = math.max(v, 3.0), 0.0
		J.good = math.random() * 100.0 < math.clamp(tonumber(CFG.zone_spikes_accuracy) or 80.0, 0.0, 100.0)
		if LOGS then say(string.format("a cruiser %.0f m %s her wants to get in front of her to drop a spike strip, it has %d left, he aims %s", math.abs(along), along < 0 and "behind" or "in front of",
			Spikes.left(car, CFG.zone_spikes_ammo), J.good and "well" or "badly")) end
	end
	J.t += dt
	J.along = along
	J.lost = fits and 0.0 or (J.lost or 0.0) + dt -- a short moment (a bump, a corner, she brakes) does not end it
	if J.t > 14.0 or J.lost > 1.5 then -- it did not work out: another one tries it soon
		if LOGS then say(string.format("he did not make it: %s after %.1f s, %.0f m %s her, %.1f m to the side, %.1f m higher, he %.0f and she %.0f km/h, %.0f degrees apart, strip %s", fits and "too long" or "lost her", J.t,
			math.abs(along), along < 0 and "behind" or "in front of", side, z - H.z, v * 3.6, H.v * 3.6, math.deg(math.acos(math.clamp(same, -1.0, 1.0))), M and M.ok and "ready" or "not loaded")) end
		J.off, J.flip = 3.0, not J.flip
		shut(J)
		return false
	end
	local m = model(dt) -- the first time the game loads it while the cruiser is on its way
	if not fits then
		J.v, J.s = math.max(v, 3.0), 0.0
		return false -- the game's driver has it for that moment
	end
	local need = Spikes.need(H.v)
	-- 3. where she will be when she gets there: to the side of straight ahead, in the bend she drives now
	local secs = math.clamp(along / math.max(H.v, 3.0), 0.0, 1.2)
	local aim = math.clamp(0.5 * J.bend * H.v * secs * secs, -2.5, 2.5)
	local beside = m and m.n * m.len / 2 + 1.1 or 4.0 -- so far to the side none of her wheels touches it
	if not J.good then aim += J.by * (beside + 0.4) end
	if m and along >= need and along <= need + 3.0 and math.abs(side - aim) < 1.2 and (J.good or math.abs(side) >= beside) and J.straight > 0.1 then
		local off = Spikes.NOSE + Spikes.behind()
		local is, wanted = along - off, need - off
		if drop(car, m) then
			spent(car)
			if LOGS then say(string.format("a cruiser drops them %.0f m in front of her bumper (wanted %.0f), %.1f m to the side (%s), she %.0f km/h, %.1f m of road, it has %d left", is, wanted, side, J.good and "in her way" or "badly aimed", H.v * 3.6,
				m.n * m.len, Spikes.left(car, CFG.zone_spikes_ammo))) end
			if tactics then J.peel = { car = car, t = 1.6, v = J.v, s = J.s, side = side + J.by * 4.0 } end
		end
		J.off = math.max(5.0, tonumber(CFG.zone_spikes_again) or 25.0)
		shut(J)
		return true
	end
	-- 1. behind her it first gets out to the side, only then it speeds up; past her nose it moves into her lane
	local out = math.abs(side) > 2.3 or along > 6.0
	local go = H.v
	if along < -7.5 and not out then go = H.v + 6.0 -- close up while it gets out
	elseif not out then go = H.v - 1.0 -- right behind her bumper: not into her
	elseif along < need + 0.5 then -- the faster she is, the faster it has to be to get past her; but it arrives at the place for the drop, it does not shoot past it (51 m instead of 45, vise.log of build .250)
		go = H.v + math.min(math.max(14.0, H.v * 0.35) * me.boost, 1.0 + math.sqrt(2.0 * 9.0 * math.max(0.0, need + 0.5 - along)))
	elseif along > need + 2.0 then go = H.v - math.clamp((along - need) * 0.7, 0.0, 8.0) end -- too far ahead: it lets her come nearer
	-- traffic in the way: he brakes behind it instead of ramming it aside, and gives up when it does not get out of the way
	local slow = blocked(car, J, Z.road_car, x, y, z, me, dt)
	if slow < go then
		go = slow
		J.stands = (J.stands or 0.0) + dt
		if J.stands > 3.0 then
			Spikes.stop(Z, car, "traffic is in his way")
			return false
		end
	end
	drive(car, J, H, math.clamp(go, 0.0, 115.0), side, along < 7.5 and J.by * 3.6 or aim, me, dt)
	return true
end

-- OUR OWN CRUISERS, by the car itself, not by its model: the game and trainers have the same Buffalo. Remembered for as long as the car is there, also when its bank
-- has long been quiet again. (Their tyres are bulletproof, see cruiser_tune in ZED_DeathSquad.luau.)
local function dq_look(): ()
	for _, list in { SLOW.heist.zones, SLOW.heist.responses } do
		for _, Z in pairs(list) do
			for _, c in ipairs(Z.cruisers or {}) do Spikes.dq[c] = true end
		end
	end
	for c in pairs(Spikes.dq) do if not there(c) then Spikes.dq[c], Spikes.used[c] = nil, nil end end
end
-- HER CAR: which of its wheels have rolled over it since the last frame? Wheel by wheel, so she can still get past with two of them.
local function wheels(L: any, car: any): ()
	if Spikes.dq[car] then -- OUR CRUISERS TAKE NO DAMAGE FROM ANY STRIP, also the one she has stolen (wished by the user)
		if not L.told then
			L.told = true
			if LOGS then say("she sits in one of our cruisers: no strip does anything to it") end
		end
		return
	end
	local x, y, z = nat(N.GET_ENTITY_COORDS, car, true)
	local fx, fy = nat(FORWARD, car)
	if type(x) ~= "number" or type(fx) ~= "number" or math.abs(z - L.z) > 3.0 or (x - L.x) ^ 2 + (y - L.y) ^ 2 > 900.0 then
		L.cars[car] = nil
		return
	end
	local C = L.cars[car] or {}
	L.cars[car] = C
	C.was, C.had = C.was or {}, C.had or {} -- she may have got into one that was only another car before
	local md, ma = (x - L.x) * L.fx + (y - L.y) * L.fy, (x - L.x) * L.ax + (y - L.y) * L.ay
	local driver = nat(SEAT, car, -1)
	local beside = type(driver) == "string" and there(driver) and driver ~= Core.player() -- somebody else drives: her partner
	if C.md and (C.md < 0) ~= (md < 0) and not L.told then
		L.told = true
		local bursts = nat(CAN_BURST, car) ~= false
		if LOGS then say(string.format("her car passes the strip %.1f m from its middle (it reaches %.1f m), %s drives, its tyres can burst: %s", math.abs(ma), L.half, beside and "her partner" or "she", tostring(bursts))) end
	end
	C.md = md
	for _, w in ipairs(Spikes.WHEELS) do
		local px, py = x + fx * w[2] + fy * w[1] - L.x, y + fy * w[2] - fx * w[1] - L.y
		local d, a = px * L.fx + py * L.fy, px * L.ax + py * L.ay
		local was = C.was[w[3]]
		C.was[w[3]] = d
		if was and (was < 0) == (d < 0) and math.abs(d) > 0.2 or not was and math.abs(d) > 0.2 or math.abs(a) > L.half + 0.1 then continue end
		if C.had[w[3]] then continue end
		C.had[w[3]] = true
		if L.hit == 0 then L.t = math.max(L.t, 0.5) end
		L.hit += 1
		L.hit_t = 0.0
		if beside and nat(CAN_BURST, car) == false then pcall(vise.native.call, SET_CAN_BURST[1], SET_CAN_BURST[2], car, true) end -- a car her partner drives may be protected by the game
		if not beside and nat(CAN_BURST, car) == false then
			if not C.proof then if LOGS then say("her tyres are over them, but they cannot burst (a trainer, or bulletproof tyres)") end end
			C.proof = true
		else
			burst(car, w[3])
			table.insert(L.check, { car = car, tyre = w[3], t = 0.0, n = 1 })
		end
	end
end
-- IS THE TYRE REALLY FLAT? The game needs a moment, so it is asked 0.3 s later (asked at once it nearly always said no, vise.log of build .219). Not flat: once more, harder.
local AGAIN = { { false, 1.0 }, { true, 1000.0 } } -- down to the rim or not, how much damage
local BLOW = { { false, 1000.0 }, { true, 1000.0 } } -- not down to the rim at once: first flat, then the rest
local function check(L: any, dt: number): ()
	local done = blows() and "BLOWN to the rim" or "flat"
	for i = #L.check, 1, -1 do
		local C = L.check[i]
		C.t += dt
		if C.t < 0.3 then continue end
		local flat = there(C.car) and nat(IS_BURST, C.car, C.tyre, blows()) == true -- blown: only all the way down counts
		local more = not flat and there(C.car) and (blows() and BLOW or AGAIN)[C.n]
		if more then
			C.t, C.n = 0.0, C.n + 1
			pcall(vise.native.call, BURST[1], BURST[2], C.car, C.tyre, more[1], more[2])
		else
			table.remove(L.check, i)
			if C.of then -- a car: one line for the tyres that touched it in the same frame
				local K = C.of
				K.flat += flat and 1 or 0
				K.left -= 1
				if K.left == 0 then if LOGS then say(string.format("%s: %d of %d tyres %s", K.name, K.flat, K.all, done)) end end
			else
				if LOGS then say(string.format("her tyre %d was over them: %s (try %d)", C.tyre, flat and done or "NOT " .. done, C.n)) end
			end
		end
	end
end
-- her strip: EVERY car near it, our cruisers as well (they take no damage unless spikes_hit_dq is on, but the log says that they drove over it). The game only tells the nearest car to a point, except one. Up to build .227 that was asked at the strip alone: a parked car or one of our cruisers standing
-- there hid everybody who really drove over it (reported by the user: the first strip did nothing). So it is asked at a net of points up and down the road, a few in each frame.
local NET = {} :: { any }
for _, a in { -2.0, 2.0 } do
	for _, d in { 3.0, 8.0, 14.0, 21.0 } do
		NET[#NET + 1] = { d, a } -- from the strip along the road to both sides, across it
		NET[#NET + 1] = { -d, a }
	end
end
local function saw(L: any, car: any, her: any): ()
	if type(car) == "string" and car ~= her and car ~= L.own and not L.cars[car] and vise.native.handle_valid(car) then
		L.cars[car] = {}
		L.seen = (L.seen or 0) + 1
	end
end
-- ALL cars within 30 m, whoever stands in front of whom (the net alone only ever tells the nearest one to a point: our own cruisers hid the police car beside them). Ten times a second.
local function everybody(L: any, her: any): ()
	local set = nat(N.ITEMSET_NEW, true)
	if set == nil then return end
	nat(N.NEAR_POINT, L.x, L.y, L.z + 0.6, 30.0, set, 2) -- 2 = vehicles
	for i = 0, math.min(tonumber(nat(N.ITEMSET_SIZE, set)) or 0, 60) - 1 do
		local item = nat(N.ITEMSET_AT, i, set)
		if item ~= nil then saw(L, nat(N.ITEM_ENTITY, item), her) end
	end
	nat(N.ITEMSET_FREE, set)
end
-- EVERYBODY ELSE, wheel by wheel like her own car (wished by the user, build .254 -> .255): only the tyres that roll over the strip, so they can still save some by steering around it. From .237 to
-- .254 whoever touched it lost all of them. A wheel is over it = it lies on the strip now, or it has crossed it since the last frame (then the place where it crossed counts, not where it is).
-- Where the wheels are, from the size of the model: a lorry has them further out than a car, a motorbike has two.
local SPOTS = {} :: { [string]: any }
local function spots(car: any): any
	local key = tostring(nat(N.GET_ENTITY_MODEL, car))
	if SPOTS[key] then return SPOTS[key] end
	local out = Spikes.WHEELS
	local a, b = buffer.create(32), buffer.create(32)
	if pcall(vise.native.call, "0x2FAB58182347222A", "u64,buf,buf->", key, a, b) then -- MISC::GET_MODEL_DIMENSIONS
		local w, y0, y1 = buffer.readf32(b, 0) - buffer.readf32(a, 0), buffer.readf32(a, 4), buffer.readf32(b, 4)
		local len, mid = y1 - y0, (y0 + y1) / 2
		if w > 0.3 and w < 5.0 and len > 1.2 and len < 25.0 then
			local front, rear = mid + len * 0.30, mid - len * 0.29
			if w < 1.3 and len < 3.0 then out = { { 0.0, front, 0 }, { 0.0, rear, 4 } }
			else
				local s = math.clamp(w * 0.41, 0.65, 1.2)
				out = { { -s, front, 0 }, { s, front, 1 }, { -s, rear, 4 }, { s, rear, 5 } }
				if len > 7.0 then
					out[5], out[6] = { -s, rear + 1.3, 2 }, { s, rear + 1.3, 3 } -- a third axle, where there is one
				end
			end
		end
	end
	SPOTS[key] = out
	return out
end
local function rolls(L: any, car: any): ()
	local C = L.cars[car]
	if C.done then return end
	local x, y, z = nat(N.GET_ENTITY_COORDS, car, true)
	local fx, fy = nat(FORWARD, car)
	if type(x) ~= "number" or type(fx) ~= "number" then return end
	if math.abs(z - L.z) > 3.0 or (x - L.x) ^ 2 + (y - L.y) ^ 2 > 2500.0 then L.cars[car] = nil return end
	C.was, C.side, C.had = C.was or {}, C.side or {}, C.had or {}
	local now = nil :: any -- the tyres that have touched it in this frame
	for _, w in ipairs(spots(car)) do
		local tyre = w[3]
		local px, py = x + fx * w[2] + fy * w[1] - L.x, y + fy * w[2] - fx * w[1] - L.y
		local d, a = px * L.fx + py * L.fy, px * L.ax + py * L.ay
		local was_d, was_a = C.was[tyre], C.side[tyre]
		C.was[tyre], C.side[tyre] = d, a
		if C.had[tyre] then continue end
		local on = math.abs(d) <= 0.2 and math.abs(a) <= L.half + 0.1
		if not on and was_d and (was_d < 0) ~= (d < 0) then on = math.abs(was_a + (a - was_a) * was_d / (was_d - d)) <= L.half + 0.1 end
		if on then
			C.had[tyre] = true
			now = now or {}
			now[#now + 1] = tyre
		end
	end
	if not now then return end
	if Spikes.dq[car] and CFG.spikes_hit_dq ~= true then -- OUR CRUISERS TAKE NO DAMAGE FROM ANY STRIP (wished by the user)
		C.done = true
		L.immune = (L.immune or 0) + 1
		return
	end
	if Spikes.dq[car] then pcall(vise.native.call, SET_CAN_BURST[1], SET_CAN_BURST[2], car, true) end -- they are bulletproof
	if L.hit == 0 then L.t = math.max(L.t, 0.5) end
	L.hit_t = 0.0
	if not C.n then
		L.hit += 1
		C.n = L.hit
	end
	local name = ""
	if LOGS then name = string.format("car %d over it, model %s, %.0f km/h, tyre %s", C.n, tostring(nat(N.GET_ENTITY_MODEL, car)), (tonumber(nat(SLOW.N_GET_ENTITY_SPEED, car)) or 0.0) * 3.6, table.concat(now, " ")) end
	if nat(CAN_BURST, car) == false then
		C.done = true
		if LOGS then say(name .. ": its tyres cannot burst (bulletproof)") end
		return
	end
	local K = { name = name, flat = 0, left = #now, all = #now }
	for _, tyre in now do
		burst(car, tyre)
		table.insert(L.check, { car = car, tyre = tyre, t = 0.0, n = 1, of = K })
	end
end
local function others(L: any, her: any, dt: number): ()
	local none = her or string.rep("\0", 16)
	for _ = 1, 4 do -- all sixteen within four frames
		L.net = (L.net or 0) % #NET + 1
		local P = NET[L.net]
		saw(L, nat(NEAREST, 1, L.x + L.fx * P[1] + L.ax * P[2], L.y + L.fy * P[1] + L.ay * P[2], L.z + 0.6, 5.5, none), her)
	end
	L.all_t = (L.all_t or 0.0) - dt
	if L.all_t <= 0.0 then
		L.all_t = 0.1
		everybody(L, her)
	end
	for car in pairs(L.cars) do
		if car ~= her then
			if there(car) then rolls(L, car) else L.cars[car] = nil end
		end
	end
end

-- HER KEY. Is she at the wheel of one of our cruisers?
local PLAYER = { off = 0.0, look = 0.0, car = nil :: any, want = 0.0 } :: any
local function her_cruiser(): any
	if next(Spikes.dq) == nil then return nil end
	local ped = Core.player()
	if ped == nil or nat(SLOW.N_IN_VEHICLE, ped, false) ~= true then return nil end
	local ok, car = pcall(vise.native.call, "PED::GET_VEHICLE_PED_IS_USING", "h,b->h", ped, false)
	if not ok or not Spikes.dq[car] then return nil end
	local driver = nat(SEAT, car, -1) -- herself, or her partner while she sits beside him and shoots (wished by the user)
	if type(driver) ~= "string" or driver ~= ped and not there(driver) then return nil end
	return car
end
local function player_tick(dt: number): ()
	local P = PLAYER
	P.off, P.want, P.look = math.max(0.0, P.off - dt), math.max(0.0, P.want - dt), P.look - dt
	if CFG.key_spikes == "" and CFG.pad_spikes == "" or SLOW.paused or M and M.bad or Spikes.fails >= 6 then return end
	if P.look <= 0.0 then -- twice a second
		P.look = 0.5
		dq_look()
		P.car = her_cruiser()
		if P.car then
			model(0.5) -- so that it is there when she presses
		end
	end
	if not P.car then return end
	local ped = Core.player()
	if not ped or nat({ "ENTITY::IS_ENTITY_DEAD", "h->b" }, ped) == true or nat(Core.N.BEING_ARRESTED, ped, true) == true then P.want = 0.0 return end -- not on the WASTED or BUSTED screen
	local left = Spikes.left(P.car, CFG.spikes_key_ammo)
	if CFG.spikes_prompt ~= false then -- faded until the next one is ready; none left = it fades away (wished by the user)
		if left > 0 then CustomPrompt.screen("spikes", CFG.key_spikes, CFG.pad_spikes, Prompts.get("spikes_drop"), P.off > 0.0 or Prompts.faded("spikes_drop")) end
	end
	if left <= 0 then return end
	if CFG.key_spikes ~= "" and Input.key_just(CFG.key_spikes) or CFG.pad_spikes ~= "" and Input.pad_just(CFG.pad_spikes) then P.want = 1.5 end -- the first one may still have to load
	if P.want <= 0.0 or P.off > 0.0 then return end
	local m = model(dt)
	if not m or not there(P.car) then return end
	P.want = 0.0
	local L = drop(P.car, m)
	if L then
		L.mine, L.own = true, P.car
		spent(P.car)
		P.off = math.max(1.0, tonumber(CFG.spikes_key_again) or 5.0)
		if LOGS then say(string.format("she drops them behind her cruiser, %.1f m of road", L.half * 2)) end
	end
end
function Spikes.tick(her: any, dt: number): ()
	player_tick(dt)
	for Z, J in pairs(Spikes.going) do -- a job whose zone or car is gone, or that nobody goes on with
		if J.car and (J.stamp or 0) < (SLOW.frames or 0) - 30 then
			J.off = 5.0
			shut(J)
			if LOGS then say("he gave it up: the chase order ended, or he was far behind") end
		end
		if (J.stamp or 0) < (SLOW.frames or 0) - 3600 then Spikes.going[Z] = nil end
	end
	for i = #Spikes.down, 1, -1 do
		local L = Spikes.down[i]
		if not L.ready then
			if L.failed then
				Spikes.fails += 1
				if LOGS then say("the game did not make the strip") end
				kill(L.parts)
				table.remove(Spikes.down, i)
				continue
			end
			L.made_t = (L.made_t or 0.0) + dt
			if not make(L, dt) then
				if L.mine then others(L, her or PLAYER.car, dt) end -- the game needs a moment to make it, the first time longer: who drives over it meanwhile is hit as well
				if not L.mine and there(her) then wheels(L, her) end -- the same for her: with 20 m instead of 45 she can be there before it is
				continue
			end
			L.ready = true
			if LOGS then say(string.format("%s is there after %.2f s, %d cars near it so far", L.mine and "hers" or "the strip", L.made_t, L.seen or 0)) end
			Spikes.fails = 0
			put(L, 0.0)
			for _, e in ipairs(L.parts) do Props.show(e, true) end -- now it can be seen, and heard
			Sound.spikes(L.x, L.y, L.z)
		end
		L.t += dt
		if L.t < 0.35 + dt then put(L, math.clamp(L.t / 0.35, 0.0, 1.0)) end
		if L.hit_t then L.hit_t += dt end
		check(L, dt)
		if there(her) then wheels(L, her) end
		if L.mine then others(L, her, dt) end
		if L.t > Spikes.STAY.still or (L.hit_t or 0.0) > Spikes.STAY.hit then
			L.look = (L.look or 0.0) - dt
			if L.look <= 0.0 then
				L.look = 0.5
				local x, y = nat(N.GET_ENTITY_COORDS, Core.player(), true)
				local near = type(x) == "number" and (x - L.x) ^ 2 + (y - L.y) ^ 2 < 60.0 ^ 2
				if not there(L.parts[1]) or not (near and nat(ON_SCREEN, L.parts[1]) == true) then
					if L.mine then
						local n, flat = 0, 0
						for _, C in pairs(L.cars) do n += 1 end
						if LOGS then say(string.format("hers is gone: %d cars drove over it, %d of our own cruisers drove over it%s, %d cars were near it at the end", L.hit, L.immune or 0,
							CFG.spikes_hit_dq == true and "" or " (they take no damage: spikes_hit_dq = false)", n)) end
					end
					kill(L.parts)
					table.remove(Spikes.down, i)
				end
			end
		end
	end
end

return Spikes
