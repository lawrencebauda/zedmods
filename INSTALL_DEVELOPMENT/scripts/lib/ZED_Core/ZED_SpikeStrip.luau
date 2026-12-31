-- ============================================================================
-- ZED_Bank SPIKE STRIP - our own: a police cruiser gets in front of her and drops a spike strip from its rear (asked for by the user, 2026-12-31).
-- The game has no such thing for its police; what is the game's: the strip itself (a prop), the tyres and how a car drives without them.
--
--   local Spikes = require("ZED_Core/ZED_SpikeStrip")           only ZED_DeathSquad.luau uses it
--   Spikes.lead(zone, car, gear, her, dt)    every frame for every car in a chase. true = this one is at it, no PIT now
--   Spikes.tick(her_car, dt)                 every frame: the strips on the road, her tyres, the clean-up
--   Spikes.down                              the strips that lie on the road
--
-- HOW IT GOES:  passes    a cruiser drives beside her until it is in front, then into her lane
--               drops     only far enough ahead that she can still steer around it (0.9 s, at least 16 m). Only now the strip is made, no car carries one
--                         (wished by the user, it costs nothing until then). Hidden until all of it is there, some frames later: it falls and unfolds across the lane
--               hits      every wheel of hers that rolls over it loses its tyre, no other one. Police tyres are run-flat, the cruisers behind her do not care
-- Settings: zone_spikes* in ZED_Settings.luau. vise.log: lines with "spikes:".
-- Adapted for GTA VI + VISE only (no GTA V / FiveM); read AI_MODDING_CONTEXT.md before changing a native.
-- ============================================================================
local Core = require("ZED_Core/ZED_Core")
local Props = require("ZED_Core/ZED_Props") -- every object of the mod: made, moved and deleted there
local Sound = require("ZED_Core/ZED_Sound")
local CFG, N, nat, log_, SLOW = Core.CFG, Core.N, Core.nat, Core.log, Core.SLOW

local Spikes = { down = {} :: { any }, going = {} :: { any }, fails = 0 } :: any

Spikes.MODEL = "prop_am_ld_stinger_01a" -- Kerosene's list of the props in the game (data/objects.txt)
Spikes.WIDE = 4.6 -- metres of road it covers: as many pieces side by side as that takes, three at most
Spikes.AHEAD = { secs = 0.9, min = 16.0, max = 32.0 } -- so far in front of her it is dropped
Spikes.STAY = { still = 30.0, hit = 10.0 } -- seconds it lies there: untouched, driven over. Never taken away while she looks at it from near
-- where the wheels of a car are from its middle: to the right, forwards; and the number the game has for the tyre
Spikes.WHEELS = { { -0.82, 1.45, 0 }, { 0.82, 1.45, 1 }, { -0.82, -1.40, 4 }, { 0.82, -1.40, 5 } }
local FORWARD = { "ENTITY::GET_ENTITY_FORWARD_VECTOR", "h->v3" }
local ALL_WHEELS = { "VEHICLE::IS_VEHICLE_ON_ALL_WHEELS", "h->b" }
local CAN_BURST = { "0x04A118052839F2CC", "h->b" } -- VEHICLE::GET_VEHICLE_TYRES_CAN_BURST
local IS_BURST = { "0x0522993D57192214", "h,i32,b->b" } -- VEHICLE::IS_VEHICLE_TYRE_BURST
local BURST = { "0x7EBEF0D1E7E88C8D", "h,i32,b,f32->" } -- VEHICLE::SET_VEHICLE_TYRE_BURST
local ABOVE_GROUND = { "0x5F709C16F2C4A451", "h,b->f32" } -- ENTITY::GET_ENTITY_HEIGHT_ABOVE_GROUND
local ON_SCREEN = { "0x272487E09EC3EA2A", "h->b" } -- ENTITY::IS_ENTITY_ON_SCREEN

local function there(e: any): boolean return e ~= nil and nat(N.ENTITY_EXISTS, e) == true end
local said = 0
local function say(text: string): ()
	if said < 60 then
		said += 1
		log_("spikes: " .. text)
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
			say("not possible with this VISE")
			return nil
		end
		Props.want(M.key)
	end
	M.t += dt
	if not Props.loaded(M.key) then
		if M.t > 20.0 then
			M.bad = true
			say("the game does not load " .. Spikes.MODEL .. ", no spike strips")
		end
		return nil
	end
	local a, b = buffer.create(32), buffer.create(32)
	pcall(vise.native.call, "0x2FAB58182347222A", "u64,buf,buf->", M.key, a, b) -- MISC::GET_MODEL_DIMENSIONS
	local x0, y0, z0, x1, y1 = buffer.readf32(a, 0), buffer.readf32(a, 4), buffer.readf32(a, 8), buffer.readf32(b, 0), buffer.readf32(b, 4)
	local w, d = x1 - x0, y1 - y0
	if math.max(w, d) < 0.2 or math.max(w, d) > 12.0 then
		M.bad = true
		say(string.format("%s has no usable size (%.2f x %.2f m)", Spikes.MODEL, w, d))
		return nil
	end
	M.turned = d > w -- its long side is its y axis: it is turned a quarter
	M.len = math.max(w, d)
	M.n = math.clamp(math.ceil(Spikes.WIDE / M.len - 0.15), 1, 3)
	M.mx, M.my, M.low = (x0 + x1) / 2, (y0 + y1) / 2, z0
	M.ok = true
	say(string.format("%s is %.2f x %.2f m, %d side by side", Spikes.MODEL, w, d, M.n))
	return M
end

local function kill(list: any): ()
	for _, e in ipairs(list) do Props.kill(e) end
	table.clear(list)
end

-- the pieces of a strip that has just been dropped: made all at once, under the road, so nobody sees them before they are hidden. true = all there
local function make(L: any, dt: number): boolean
	local m = L.m
	if not L.old then
		L.old, L.wait = Props.before(L.x, L.y, L.z, 60.0, m.key), 0.0
		for i = 1, m.n do
			local off = (i - (m.n + 1) / 2) * m.len
			if not Props.make(m.key, L.x + L.ax * off, L.y + L.ay * off, L.z - 6.0) then L.failed = true end
		end
		return false
	end
	L.wait += dt
	while #L.parts < m.n do
		local e = Props.new(L.x, L.y, L.z, 60.0, m.key, L.old)
		if not e then break end
		L.old[e] = true
		Props.ghost(e)
		L.parts[#L.parts + 1] = e
	end
	if #L.parts >= m.n then return true end
	if L.wait > 1.5 then L.failed = true end
	return false
end

-- a piece where it belongs: q = 0 folded up behind the car, 1 = lies across the lane
local function put(L: any, q: number): ()
	local m = L.m
	for i, e in ipairs(L.parts) do
		local off = (i - (#L.parts + 1) / 2) * m.len * q
		local x, y = L.x + L.ax * off, L.y + L.ay * off
		local h = L.h + (m.turned and math.pi / 2 or 0.0)
		local c, s = math.cos(h), math.sin(h)
		x, y = x - (m.mx * c - m.my * s), y - (m.mx * s + m.my * c)
		local z = L.z - m.low + 0.01 + 0.45 * (1 - q) ^ 2
		nat(N.SET_COORDS, e, x, y, z, false, false, false, 0.0)
		nat(N.SET_ROT, e, m.turned and 0.0 or L.pitch, m.turned and -L.pitch or 0.0, h % (2 * math.pi), 2, false)
	end
end

-- DROPS it from the rear of the car
local function drop(car: any, m: any, H: any, along: number): boolean
	local x, y, z = nat(N.GET_ENTITY_COORDS, car, true)
	local fx, fy = nat(FORWARD, car)
	local up = nat(ABOVE_GROUND, car, false)
	local pitch = nat(N.GET_ROT, car, 2)
	if type(x) ~= "number" or type(fx) ~= "number" then return false end
	local h = math.atan2(-fx, fy) -- the way its nose points
	pitch = math.clamp(tonumber(pitch) or 0.0, -0.4, 0.4)
	up = math.clamp(tonumber(up) or 0.5, 0.0, 1.5)
	local L = { parts = {}, m = m, t = 0.0, pitch = pitch, h = h, x = x - fx * 2.7, y = y - fy * 2.7, z = z - up - 2.7 * math.tan(pitch), was = {}, hit = 0 } :: any
	L.fx, L.fy = -math.sin(h), math.cos(h) -- along the road
	L.ax, L.ay = math.cos(h), math.sin(h) -- across it
	L.half = m.n * m.len / 2
	table.insert(Spikes.down, L)
	say(string.format("a cruiser drops them %.0f m in front of her, she %.0f km/h, %.1f m of road", along, H.v * 3.6, L.half * 2))
	return true
end

-- WHO GOES IN FRONT, and the way there. J = the job, one per zone at a time.
function Spikes.lead(Z: any, car: any, G: any, H: any, dt: number): boolean
	if CFG.zone_spikes == false then return false end
	local J = Z.spikes
	if not J then
		J = { off = tonumber(CFG.zone_spikes_first) or 12.0 }
		Z.spikes = J
	end
	Spikes.going[Z] = J
	if J.stamp ~= SLOW.frames then -- once a frame, whichever car asks first
		J.stamp = SLOW.frames
		J.off = math.max(0.0, J.off - dt)
		-- is she driving straight on?
		local turn = J.fx and math.abs(J.fx * H.fy - J.fy * H.fx) / dt or 0.0
		J.fx, J.fy = H.fx, H.fy
		J.straight = turn < 0.25 and (J.straight or 0.0) + dt or 0.0
	end
	if M and M.bad or Spikes.fails >= 3 then return false end
	if J.car and J.car ~= car then
		if there(J.car) then return false end
		J.car = nil
	end
	local x, y, z = nat(N.GET_ENTITY_COORDS, car, true)
	local fx, fy = nat(FORWARD, car)
	local vx, vy, vz = nat(SLOW.N_ENTITY_VELOCITY, car, false)
	if type(x) ~= "number" or type(fx) ~= "number" or type(vx) ~= "number" then return false end
	local rx, ry = x - H.x, y - H.y
	local along, side = rx * H.fx + ry * H.fy, rx * H.fy - ry * H.fx -- plus = in front of her; plus = on her right
	local v = vx * H.fx + vy * H.fy
	local fits = H.v >= 12.0 and fx * H.fx + fy * H.fy > 0.8 and math.abs(z - H.z) < 3.0 and math.abs(side) < 10.0 and along > -30.0 and along < 45.0
	if not J.car then
		if J.off > 0.0 or J.straight < 1.0 or not fits or v < H.v - 10.0 or G.pit or nat(ALL_WHEELS, car) ~= true then return false end
		J.car, J.t, J.by = car, 0.0, side >= 0.0 and 1.0 or -1.0
		say(string.format("a cruiser %.0f m %s her wants to get in front of her to drop a spike strip", math.abs(along), along < 0 and "behind" or "in front of"))
	end
	J.t += dt
	if J.t > 9.0 or not fits then -- it did not work out: another one tries it soon
		J.car, J.off = nil, 5.0
		return false
	end
	local m = model(dt) -- the first time the game loads it while the cruiser is on its way
	local need = math.clamp(H.v * Spikes.AHEAD.secs, Spikes.AHEAD.min, Spikes.AHEAD.max)
	if m and along >= need and math.abs(side) < 1.8 and J.straight > 0.3 then
		drop(car, m, H, along)
		J.car, J.off = nil, math.max(5.0, tonumber(CFG.zone_spikes_again) or 25.0)
		return true
	end
	if nat(ALL_WHEELS, car) ~= true then return true end
	-- beside her until it is well in front, then into her lane
	local want = along < 7.5 and J.by * 3.4 or 0.0
	local go = H.v + (along < need + 4.0 and 12.0 or 0.0)
	local more = math.clamp(go - v, -8.0 * dt, 15.0 * dt)
	local across = vx * H.fy - vy * H.fx
	local shift = math.clamp(math.clamp((want - side) * 1.6, -5.0, 5.0) - across, -14.0 * dt, 14.0 * dt)
	pcall(vise.native.call, "ENTITY::SET_ENTITY_VELOCITY", "h,v3->", car, vx + H.fx * more + H.fy * shift, vy + H.fy * more - H.fx * shift, vz or 0.0)
	return true
end

-- HITS: which of her wheels has rolled over it since the last frame?
local function wheels(L: any, her: any): ()
	local x, y, z = nat(N.GET_ENTITY_COORDS, her, true)
	local fx, fy = nat(FORWARD, her)
	if type(x) ~= "number" or type(fx) ~= "number" or math.abs(z - L.z) > 1.8 or (x - L.x) ^ 2 + (y - L.y) ^ 2 > 900.0 then
		table.clear(L.was)
		return
	end
	for _, w in ipairs(Spikes.WHEELS) do
		local px, py = x + fx * w[2] + fy * w[1] - L.x, y + fy * w[2] - fx * w[1] - L.y
		local d, a = px * L.fx + py * L.fy, px * L.ax + py * L.ay
		local was = L.was[w[3]]
		L.was[w[3]] = d
		if was and (was < 0) == (d < 0) and math.abs(d) > 0.2 or not was and math.abs(d) > 0.2 or math.abs(a) > L.half + 0.1 then continue end
		if L.had and L.had[w[3]] then continue end
		L.had = L.had or {}
		L.had[w[3]] = true
		if L.hit == 0 then L.t = math.max(L.t, 0.5) end
		L.hit += 1
		L.hit_t = 0.0
		if nat(CAN_BURST, her) == false then
			if not L.proof then say("she drove over them, but her tyres cannot burst (a trainer, or bulletproof tyres)") end
			L.proof = true
		else
			pcall(vise.native.call, BURST[1], BURST[2], her, w[3], false, 1000.0)
			say(string.format("her tyre %d is over them, burst now: %s", w[3], tostring(nat(IS_BURST, her, w[3], false))))
		end
	end
end
function Spikes.tick(her: any, dt: number): ()
	for Z, J in pairs(Spikes.going) do -- a job whose zone or car is gone, or that nobody goes on with
		if J.car and (J.stamp or 0) < (SLOW.frames or 0) - 30 then J.car, J.off = nil, 5.0 end
		if (J.stamp or 0) < (SLOW.frames or 0) - 3600 then Spikes.going[Z] = nil end
	end
	for i = #Spikes.down, 1, -1 do
		local L = Spikes.down[i]
		if not L.ready then
			if L.failed then
				Spikes.fails += 1
				say("the game did not make the strip")
				kill(L.parts)
				table.remove(Spikes.down, i)
				continue
			end
			if not make(L, dt) then continue end
			L.ready = true
			put(L, 0.0)
			for _, e in ipairs(L.parts) do Props.show(e, true) end -- now it can be seen, and heard
			Sound.spikes(L.x, L.y, L.z)
		end
		L.t += dt
		if L.t < 0.35 + dt then put(L, math.clamp(L.t / 0.35, 0.0, 1.0)) end
		if L.hit_t then L.hit_t += dt end
		if there(her) then wheels(L, her) end
		if L.t > Spikes.STAY.still or (L.hit_t or 0.0) > Spikes.STAY.hit then
			L.look = (L.look or 0.0) - dt
			if L.look <= 0.0 then
				L.look = 0.5
				local x, y = nat(N.GET_ENTITY_COORDS, Core.player(), true)
				local near = type(x) == "number" and (x - L.x) ^ 2 + (y - L.y) ^ 2 < 60.0 ^ 2
				if not there(L.parts[1]) or not (near and nat(ON_SCREEN, L.parts[1]) == true) then
					kill(L.parts)
					table.remove(Spikes.down, i)
				end
			end
		end
	end
end

return Spikes
