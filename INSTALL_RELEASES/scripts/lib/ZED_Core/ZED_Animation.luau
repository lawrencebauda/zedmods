-- ============================================================================
-- ZED_Bank ANIMATION - props in a person's hand that turn smoothly from one hold to the next, for every file of the mod.
--
--   local Animation = require("ZED_Core/ZED_Animation")
--   local hand = Animation.hand(ped, bone, model, { x, y, z })   gets the hand ready; call it a second or so before the prop is taken, in a coroutine (it waits
--                                    a few frames). bone = index of the hand point (PH_R_Hand), model = key of any LOADED model, x, y, z = a place nobody
--                                    sees (under the floor). nil = did not work: attach the prop yourself then.
--   hand:tick(now)                   every frame while the scene plays; now = seconds of any clock that only goes up
--   hand:ready()                     true once the hand can be read, about 10 frames after it was made; false = use your own attach
--   hand:take(prop, hold, seconds, now)   the prop goes from where it lies now into the hand and turns into this hold on the way
--   hand:to(hold, seconds, now)      the prop in the hand changes into another hold
--   hand:busy()                      true while it is still turning
--   hand:stop()                      ALWAYS call it at the end, also after an error. The prop stays in the hand, in its last hold.
--   hold = { x, y, z, rx, ry, rz }   offset from the hand point in metres, turn in DEGREES. At the end the prop sits exactly on these numbers.
--
--   Turns, for own use (quaternions { w, x, y, z }):  Animation.mul, .inv, .turn(q, { x, y, z }), .between(a, b) in degrees, .slerp(a, b, 0..1),
--   .from_angles(order, x, y, z), .to_angles(order, q), .ORDERS   (angles in radians)
-- Example: ZED_Pickup.luau (the vault drill at Yasmani's).
--
-- How: attached with another hold, a prop flips within one frame. Here it turns the short way, seen from the outside, whatever the hand does meanwhile, and its
-- place goes along with the hand. For that the direction of the hand is needed; asking the game for a bone's rotation is not proven (a similar call,
-- PED::GET_PED_BONE_COORDS, crashed the game), so an invisible helper hangs at the hand without any offset: its position and rotation are the hand's.
-- GTA VI + VISE only (no GTA V / FiveM); see AI_MODDING_CONTEXT.md.
-- ============================================================================
local Core = require("ZED_Core/ZED_Core")
require("ZED_Core/ZED_Own") -- SLOW.MINE, SLOW.kill, SLOW.fresh_closest
local N, nat, log_, SLOW = Core.N, Core.nat, Core.log, Core.SLOW

local Animation = {}
local ATTACH = { "0x54F86920946442C7", "h,h,i32,v3,v3,b,b,b,b,i32->" } -- ENTITY::ATTACH_ENTITY_TO_ENTITY, angles in radians

local function mul(a: any, b: any): any
	return { a[1] * b[1] - a[2] * b[2] - a[3] * b[3] - a[4] * b[4], a[1] * b[2] + a[2] * b[1] + a[3] * b[4] - a[4] * b[3],
		a[1] * b[3] - a[2] * b[4] + a[3] * b[1] + a[4] * b[2], a[1] * b[4] + a[2] * b[3] - a[3] * b[2] + a[4] * b[1] }
end
local function inv(q: any): any return { q[1], -q[2], -q[3], -q[4] } end
local function dot(a: any, b: any): number return a[1] * b[1] + a[2] * b[2] + a[3] * b[3] + a[4] * b[4] end
local function turn(q: any, v: any): any
	local r = mul(mul(q, { 0, v[1], v[2], v[3] }), inv(q))
	return { r[2], r[3], r[4] }
end
local function between(a: any, b: any): number return math.deg(2 * math.acos(math.clamp(math.abs(dot(a, b)), 0, 1))) end
local function slerp(a: any, b: any, s: number): any -- the way round is the caller's choice (sign of b)
	local c = math.clamp(dot(a, b), -1, 1)
	local w = math.acos(c)
	local k1, k2 = 1 - s, s
	if math.sin(w) > 0.001 then k1, k2 = math.sin((1 - s) * w) / math.sin(w), math.sin(s * w) / math.sin(w) end
	local q = {}
	for i = 1, 4 do q[i] = a[i] * k1 + b[i] * k2 end
	local n = math.sqrt(dot(q, q))
	if n < 0.0001 then return a end
	for i = 1, 4 do q[i] = q[i] / n end
	return q
end
-- three angles <-> a turn, for an order of the axes; { 3, 1, 2 } = about z, then x, then y (order 2 of the natives)
local ORDERS = { { 3, 1, 2 }, { 3, 2, 1 }, { 1, 2, 3 }, { 1, 3, 2 }, { 2, 1, 3 }, { 2, 3, 1 } }
local function from_angles(o: any, x: number, y: number, z: number): any
	local a, q = { x, y, z }, { 1, 0, 0, 0 }
	for _, axis in ipairs(o) do
		local e = { math.cos(a[axis] / 2), 0, 0, 0 }
		e[axis + 1] = math.sin(a[axis] / 2)
		q = mul(q, e)
	end
	return q
end
local function to_angles(o: any, q: any): (number, number, number)
	local c = { turn(q, { 1, 0, 0 }), turn(q, { 0, 1, 0 }), turn(q, { 0, 0, 1 }) }
	local i, j, k = o[1], o[2], o[3]
	local e = (j - i) % 3 == 1 and 1 or -1
	local a = {}
	a[i] = math.atan2(-e * c[k][j], c[k][k])
	a[j] = math.asin(math.clamp(e * c[k][i], -1, 1))
	a[k] = math.atan2(-e * c[j][i], c[i][i])
	return a[1], a[2], a[3]
end

Animation.mul, Animation.inv, Animation.turn, Animation.between, Animation.slerp = mul, inv, turn, between, slerp
Animation.from_angles, Animation.to_angles, Animation.ORDERS = from_angles, to_angles, ORDERS

-- the turn used to find out which order of the axes the game means
local TRY = { math.rad(-15), math.rad(-135), math.rad(15) }

local Hand = {}
local function attach(self: any, ent: any, p: any, x: number, y: number, z: number): ()
	nat(ATTACH, ent, self.ped, self.bone, p[1], p[2], p[3], x, y, z, false, false, false, true, 2)
end
-- place and turn of an object in the world
local function read(self: any, ent: any): (any, any)
	local x, y, z = nat(N.GET_ENTITY_COORDS, ent, true)
	local a, b, c = nat(N.GET_ROT, ent, 2)
	if type(x) ~= "number" or type(a) ~= "number" then return nil, nil end
	return { x, y, z }, from_angles(self.order, a, b, c)
end
local function wanted(self: any, m: any): (any, any)
	return { m.x, m.y, m.z }, from_angles(self.order, math.rad(m.rx), math.rad(m.ry), math.rad(m.rz))
end
local function exact(self: any, m: any): ()
	attach(self, self.prop, { m.x, m.y, m.z }, math.rad(m.rx), math.rad(m.ry), math.rad(m.rz))
end

-- a prop that somebody has taken away meanwhile is forgotten
local function there(self: any): boolean
	if self.prop and vise.native.handle_valid(self.prop) and nat(N.ENTITY_EXISTS, self.prop) == true then return true end
	self.prop, self.blend, self.now = nil, nil, nil
	return false
end

function Hand.ready(self: any): boolean return self.order ~= nil and self.ent ~= nil end
function Hand.busy(self: any): boolean return self.blend ~= nil end
function Hand.stop(self: any): ()
	if self.blend and there(self) then exact(self, self.blend.m) end
	self.blend, self.prop, self.order = nil, nil, nil
	SLOW.kill(self.ent)
	self.ent = nil
end

-- one frame of the turning
local function step(self: any, now: number): ()
	local b = self.blend
	if not b or not there(self) then return end
	local place, way = read(self, self.ent)
	if not place then return end
	local s = math.clamp((now - b.t) / b.len, 0, 1)
	if s >= 1 then
		self.blend, self.now = nil, nil
		exact(self, b.m)
		return
	end
	s = s * s * (3 - 2 * s)
	local p, q = wanted(self, b.m)
	local goal = mul(way, q)
	-- the short way round at the start; after that the same way on, also when the hand turns past the half
	if dot(goal, b.last or b.way) < 0 then goal = { -goal[1], -goal[2], -goal[3], -goal[4] } end
	b.last = goal
	local is, reach = slerp(b.way, goal, s), turn(way, p)
	local d = {}
	for i = 1, 3 do
		local from = b.place and b.place[i] - place[i] or b.off[i]
		d[i] = from + (reach[i] - from) * s
	end
	local back = inv(way)
	local lp, lq = turn(back, d), mul(back, is)
	self.now = { lp, lq }
	attach(self, self.prop, lp, to_angles(self.order, lq))
end

function Hand.take(self: any, prop: any, m: any, seconds: number, now: number): boolean
	if not self:ready() then return false end
	local place, way = read(self, prop)
	if not place then return false end
	self.prop, self.hold, self.now = prop, m, nil
	self.blend = { m = m, len = math.max(0.01, seconds), t = now, place = place, way = way }
	step(self, now) -- in the same frame: it is never seen in the new hold before it has turned there
	return true
end
function Hand.to(self: any, m: any, seconds: number, now: number): boolean
	if not self:ready() or not there(self) then return false end
	local place, way = read(self, self.ent)
	if not place then return false end
	local p, q = wanted(self, self.hold)
	if self.now then p, q = self.now[1], self.now[2] end -- still turning into the last one: goes on from there
	self.hold = m
	self.blend = { m = m, len = math.max(0.01, seconds), t = now, off = turn(way, p), way = mul(way, q) }
	step(self, now)
	return true
end
function Hand.tick(self: any, now: number): ()
	if not self.ent then return end
	self.frames += 1
	-- which order of the axes the game means: tried out once on the helper
	if self.frames == 6 then
		self.rest = { nat(N.GET_ROT, self.ent, 2) }
		attach(self, self.ent, { 0, 0, 0 }, TRY[1], TRY[2], TRY[3])
	elseif self.frames == 9 then
		local r, s = self.rest, { nat(N.GET_ROT, self.ent, 2) }
		attach(self, self.ent, { 0, 0, 0 }, 0, 0, 0)
		local best, found = 999, nil
		if type(r[1]) == "number" and type(s[1]) == "number" then
			for i, o in ipairs(ORDERS) do
				local off = between(from_angles(o, s[1], s[2], s[3]), mul(from_angles(o, r[1], r[2], r[3]), from_angles(o, TRY[1], TRY[2], TRY[3])))
				if off < best then best, found = off, o end
				if i == 1 and off < 20 then break end -- the usual one fits
			end
		end
		log_(string.format("animation: the hand is read with %.0f degrees of error%s", best, best < 20 and "" or ", too much: props change their hold at once"))
		if best < 20 then self.order = found else self:stop() end
		return
	end
	step(self, now)
end

function Animation.hand(ped: any, bone: number, model: string, hidden: any): any
	if type(bone) ~= "number" or bone < 1 then return nil end
	local x, y, z = hidden[1], hidden[2], hidden[3]
	local old = SLOW.closest_old(x, y, z, 0.9, model)
	if nat(N.CREATE_OBJECT, model, x, y, z, false) ~= 1 then return nil end
	for _ = 1, 45 do
		vise.wait(0)
		local e = SLOW.fresh_closest(x, y, z, 0.9, model, old)
		if e then
			nat(N.SET_VISIBLE, e, false)
			nat(N.SET_COLLISION, e, false, false, false)
			local self = { ped = ped, bone = bone, ent = e, frames = 0 } :: any
			for name, f in pairs(Hand) do self[name] = f end
			attach(self, e, { 0, 0, 0 }, 0, 0, 0)
			return self
		end
	end
	log_("animation: no helper at the hand, props change their hold at once")
	return nil
end

return Animation
