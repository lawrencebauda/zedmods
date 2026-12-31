--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]]
local Core = require("ZED_Core/ZED_Core")
local LOGS = Core.LOGS
local Props = require("ZED_Core/ZED_Props")
local N, nat, log_, SLOW = Core.N, Core.nat, Core.log, Core.SLOW

local Input = require("ZED_Core/ZED_Input")
local Animation = {}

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
local function slerp(a: any, b: any, s: number): any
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

local TRY = { math.rad(-15), math.rad(-135), math.rad(15) }

local Hand = {}
local function attach(self: any, ent: any, p: any, x: number, y: number, z: number): ()
	Props.attach(ent, self.ped, self.bone, p[1], p[2], p[3], x, y, z, true)
end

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
	step(self, now)
	return true
end
function Hand.has(self: any, prop: any, m: any): () self.prop, self.hold, self.now, self.blend = prop, m, nil, nil end
function Hand.to(self: any, m: any, seconds: number, now: number): boolean
	if not self:ready() or not there(self) then return false end
	local place, way = read(self, self.ent)
	if not place then return false end
	local p, q = wanted(self, self.hold)
	if self.now then p, q = self.now[1], self.now[2] end
	self.hold = m
	self.blend = { m = m, len = math.max(0.01, seconds), t = now, off = turn(way, p), way = mul(way, q) }
	step(self, now)
	return true
end
function Hand.tick(self: any, now: number): ()
	if not self.ent then return end
	self.frames += 1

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
				if i == 1 and off < 20 then break end
			end
		end
		if LOGS then log_(string.format("animation: the hand is read with %.0f degrees of error%s", best, best < 20 and "" or ", too much: props change their hold at once")) end
		if best < 20 then self.order = found else self:stop() end
		return
	end
	step(self, now)
end

function Animation.hidden_prop(model: string, place: any, frames: number?): any
	local x, y, z = place[1], place[2], place[3]
	local old = SLOW.closest_old(x, y, z, 0.9, model)
	if not Props.make(model, x, y, z) then return nil end
	for _ = 1, frames or 45 do
		vise.wait(0)
		local e = SLOW.fresh_closest(x, y, z, 0.9, model, old)
		if e then
			Props.show(e, false)
			Props.solid(e, false)
			Props.hold(e, true)
			return e
		end
	end
	return nil
end

function Animation.hand(ped: any, bone: number, model: string, hidden: any): any
	if type(bone) ~= "number" or bone < 1 then return nil end
	local x, y, z = hidden[1], hidden[2], hidden[3]
	local old = SLOW.closest_old(x, y, z, 0.9, model)
	if not Props.make(model, x, y, z) then return nil end
	for _ = 1, 45 do
		vise.wait(0)
		local e = SLOW.fresh_closest(x, y, z, 0.9, model, old)
		if e then
			Props.show(e, false)
			Props.solid(e, false)
			local self = { ped = ped, bone = bone, ent = e, frames = 0 } :: any
			for name, f in pairs(Hand) do self[name] = f end
			attach(self, e, { 0, 0, 0 }, 0, 0, 0)
			return self
		end
	end
	if LOGS then log_("animation: no helper at the hand, props change their hold at once") end
	return nil
end

local CARRY = {
	any = { "0xC422CF44DBFC497F", "h->b" },
	count = { "0x0A39FD3BB0CC7794", "h->u32" },
	stop = { "0x2BF15FF56800C95E", "h,u32,u32,f32->" },
}
Animation.OVER_CARRY = 16 + 32
function Animation.stop_clip(ped: any, dict: number, clip: number, seconds: number): () nat(CARRY.stop, ped, dict, clip, seconds) end

local OWNS = { "WEAPON::HAS_PED_GOT_WEAPON", "h,u32,i32,b->b" }
local HOLSTERS = { "0xA8D6909BDF987ECD", "u32->b" }
local Hands = {}
function Hands.check(self: any, step: string): ()
	if not self.weapon or self.lost then return end
	if nat(OWNS, self.ped, self.weapon, 0, false) == false then
		self.lost = true
		if LOGS then log_(string.format("hands: weapon 0x%08X is no longer hers after: %s", self.weapon, step)) end
	end
end
local function selected(self: any): number?
	local w = nat(N.GET_SELECTED_WEAPON, self.ped)
	return type(w) == "number" and w ~= 0 and w ~= self.none and w or nil
end
function Hands.holster(self: any): ()
	self.weapon = selected(self)

	if self.weapon then
		self.holsters = nat(HOLSTERS, self.weapon)
		nat(N.SET_CURRENT_WEAPON, self.ped, self.none, false, 0, false, false, 0)
	end
end
function Hands.empty(self: any): ()
	local w = selected(self)
	if not self.weapon and not w then return end
	self.weapon = self.weapon or w
	if w then nat(N.SET_CURRENT_WEAPON, self.ped, self.none, true, 0, false, false, 0) end
	if LOGS then log_(string.format("hands: weapon 0x%08X put away %s, can be holstered: %s", self.weapon, w and "at once, it was still in the hand after the walk" or "by the game", tostring(self.holsters))) end
	self:check("putting it away")
end
function Animation.carried(ped: any): (number, string)
	local any, n = nat(CARRY.any, ped), nat(CARRY.count, ped)

	return any == true and type(n) == "number" and n > 0 and n < 10 and n or 0,
		string.format("carrying something = %s, filled carry slots = %s", tostring(any), tostring(n))
end
function Hands.carrying(self: any): number
	local n, says = Animation.carried(self.ped)
	if LOGS then log_("hands: " .. says) end
	return n
end
function Hands.draw(self: any): ()
	self:check("the scene")
	local w = self.weapon
	if self.lost and w then pcall(vise.native.call, "VISE::_GIVE_ITEM_TO_PED", "h,u32,i32->i32", self.ped, w, 1) end
	self.weapon, self.lost = nil, nil
	if w and not selected(self) then nat(N.SET_CURRENT_WEAPON, self.ped, w, false, 0, false, false, 0) end
end
function Animation.hands(ped: any): any
	local none = nat(N.UNARMED_HASH, ped)
	local self = { ped = ped, none = type(none) == "number" and none ~= 0 and none or 0xA2719263 } :: any
	for name, f in pairs(Hands) do self[name] = f end
	return self
end

local jobs = {} :: { any }
function Animation.job(f: any): () table.insert(jobs, f) end
vise.on_tick(function(_dt: number)
	local f = table.remove(jobs, 1)
	if not f then return end
	local ok, err = pcall(f)
	if not ok then if LOGS then log_("animation: " .. tostring(err)) end end
end)

function Animation.stand_back(spot: any, metres: number): any
	return { x = spot.x + math.sin(spot.h) * metres, y = spot.y - math.cos(spot.h) * metres, z = spot.z, h = spot.h }
end

function Animation.walk_straight(ped: any, spot: any, pace: number?, slide: number?): boolean
	local s = buffer.create(80)
	buffer.writef32(s, 0x00, spot.x)
	buffer.writef32(s, 0x04, spot.y)
	buffer.writef32(s, 0x08, spot.z)
	buffer.writef32(s, 0x10, pace or 1.0)
	buffer.writei32(s, 0x14, 8000)
	buffer.writeu8(s, 0x18, 1)
	buffer.writef32(s, 0x1C, slide or 0)
	buffer.writef32(s, 0x20, spot.h)
	local cells = {}
	for i = 0, 9 do
		cells[i + 1] = string.format("0x%08X%08X", buffer.readu32(s, i * 8 + 4), buffer.readu32(s, i * 8))
	end
	local ok, err = pcall(vise.native.call, "0xB0E190742894A84B", "h,u64,u64,u64,u64,u64,u64,u64,u64,u64,u64->", ped, table.unpack(cells))
	if not ok then if LOGS then log_("animation: straight walk refused: " .. tostring(err)) end end
	return ok
end

function Animation.walk_to(ped: any, spot: any, o: any): (boolean, any)
	local clock, frame, cancel = o.clock, o.frame, o.cancel
	local cancelled = false
	local walked = 0.0
	local function away(): number
		local x, y = nat(N.GET_ENTITY_COORDS, ped, true)
		return type(x) == "number" and math.sqrt((x - spot.x) ^ 2 + (y - spot.y) ^ 2) or math.huge
	end
	local function turn_left(): number
		local d = spot.h - (nat(N.GET_ENTITY_HEADING, ped) or spot.h)
		return math.atan2(math.sin(d), math.cos(d))
	end

	local function walk_nav(): ()
		nat(N.GO_TO_COORD, ped, spot.x, spot.y, spot.z, 1.0, string.rep("\0", 16), 0, 786603, 0.0)
	end

	local function settle(limit: number, straight: boolean): ()
		local t0, still, going, near = clock(), 0.0, false, math.huge
		local lx, ly = nat(N.GET_ENTITY_COORDS, ped, true)
		local lh, lc = turn_left(), clock()
		while clock() - t0 < limit do
			vise.wait(0)
			if frame then frame() end
			local d = away()
			near = math.min(near, d)
			if cancel and cancel() or straight and d > near + 0.5 then
				cancelled = true
				return
			end
			local x, y = nat(N.GET_ENTITY_COORDS, ped, true)
			local h, c = turn_left(), clock()
			local dt = c - lc
			if dt > 0 and type(x) == "number" and type(lx) == "number" then
				local move = math.sqrt((x - lx) ^ 2 + (y - ly) ^ 2)
				if move / dt > 0.04 or math.abs(math.atan2(math.sin(h - lh), math.cos(h - lh))) / dt > 0.08 then
					still, going = 0.0, true
					walked += move
				else
					still += dt
				end
				if still >= (going and 0.25 or 1.0) then return end
				lx, ly, lh, lc = x, y, h, c
			end
		end
	end
	local start = away()
	if start > 2.5 then
		walk_nav()
		local t0 = clock()
		while clock() - t0 < 10.0 and away() > 1.6 and not cancelled do
			vise.wait(0)
			cancelled = cancel ~= nil and cancel() == true
		end
	end
	local tries = 0
	while not cancelled and tries < 2 and (tries == 0 or away() > 0.35) do
		tries += 1
		if tries == 2 then walk_nav() settle(8.0, false) end
		if not cancelled then
			Animation.walk_straight(ped, spot, 1.0, 0.25)
			settle(8.0, true)
		end
	end
	local gap, off = away(), math.deg(turn_left())
	local px, py = nat(N.GET_ENTITY_COORDS, ped, true)
	local dx, dy = spot.x - (tonumber(px) or spot.x), spot.y - (tonumber(py) or spot.y)
	local ahead, side = dy * math.cos(spot.h) - dx * math.sin(spot.h), dx * math.cos(spot.h) + dy * math.sin(spot.h)
	if not cancelled and gap <= 0.6 and math.abs(off) > 12.0 then

		pcall(vise.native.call, "TASK::TASK_TURN_PED_TO_FACE_COORD", "h,v3,i32->", ped,
			spot.x - math.sin(spot.h) * 5.0, spot.y + math.cos(spot.h) * 5.0, spot.z, 2500)
		settle(3.0, true)
	end
	local left = away()
	local ok = left <= 0.6 and not cancelled
	if not ok then nat(N.CLEAR_TASKS_SOFT, ped, false, false) end
	return ok, { cancelled = cancelled, start = start, walked = walked, orders = tries, gap = gap, off = off, away = left, turn = math.deg(turn_left()), ahead = ahead, side = side }
end

local function turn_to(ped: any, point: any): number
	local x, y = nat(N.GET_ENTITY_COORDS, ped, true)
	local h = nat(N.GET_ENTITY_HEADING, ped)
	if type(x) ~= "number" or type(h) ~= "number" then return 0.0 end
	local dx, dy = point.x - x, point.y - y
	if dx * dx + dy * dy < 0.01 then return 0.0 end
	local d = math.atan2(-dx, dy) - h
	return math.atan2(math.sin(d), math.cos(d))
end
local function ease_turn(ped: any, point: any, clock: any, cancel: any): ()
	local h0, d, t0 = nat(N.GET_ENTITY_HEADING, ped), turn_to(ped, point), clock()
	if type(h0) ~= "number" then return end
	local len = math.clamp(math.abs(d) / 2.5, 0.15, 1.2)
	for _ = 1, 300 do
		if cancel and cancel() then return end
		local k = math.min(1.0, (clock() - t0) / len)
		nat(N.SET_ENTITY_HEADING, ped, h0 + d * k * k * (3 - 2 * k))
		if k >= 1.0 then return end
		vise.wait(0)
	end
end
local FACING = math.rad(4)
function Animation.face(ped: any, point: any, o: any): (boolean, number)
	local clock, cancel = o.clock, o.cancel
	if math.abs(turn_to(ped, point)) > FACING then

		pcall(vise.native.call, "TASK::TASK_TURN_PED_TO_FACE_COORD", "h,v3,i32->", ped, point.x, point.y, point.z or 0.0, 1500)
		local t0, last, still = clock(), turn_to(ped, point), clock()
		for _ = 1, 400 do
			vise.wait(0)
			if cancel and cancel() then return false, math.deg(turn_to(ped, point)) end
			local now, d = clock(), turn_to(ped, point)
			if math.abs(d - last) > 0.01 then last, still = d, now end
			if math.abs(d) <= FACING or now - still > 0.35 or now - t0 > 1.6 then break end
		end
		if math.abs(turn_to(ped, point)) > FACING then
			nat(N.CLEAR_TASKS_SOFT, ped, false, false)
			ease_turn(ped, point, clock, cancel)
			if cancel and cancel() then return false, math.deg(turn_to(ped, point)) end
		end
	end
	return true, math.deg(turn_to(ped, point))
end

local Scene = {}
function Scene.stop(self: any): ()
	if self.state == "over" then return end
	local was = self.state
	self.state = "over"
	if was == "there" then
		if self.dh then nat(CARRY.stop, self.ped, self.dh, self.ch, self.blend) end
		if not self.carry then nat(N.CLEAR_TASKS_SOFT, self.ped, false, false) end

		local hands, clock, t0 = self.hands, self.clock, self.clock()
		Animation.job(function()
			while clock() - t0 < self.blend + 0.2 do vise.wait(0) end
			hands:draw()
		end)
	end
end

function Animation.settle(ped: any, spot: any, clock: any, seconds: number, cancel: any): boolean
	local x, y, z = nat(N.GET_ENTITY_COORDS, ped, true)
	local h = nat(N.GET_ENTITY_HEADING, ped)
	if type(x) ~= "number" or type(h) ~= "number" then return true end
	local d = (spot.h or h) - h
	d = math.atan2(math.sin(d), math.cos(d))
	local moves = (spot.x - x) ^ 2 + (spot.y - y) ^ 2 > 0.0009
	local t0 = clock()
	for _ = 1, 600 do
		if cancel and cancel() then return false end
		local k = math.min(1.0, (clock() - t0) / math.max(seconds, 0.05))
		local s = k * k * (3 - 2 * k)
		if moves then nat(N.SET_COORDS, ped, x + (spot.x - x) * s, y + (spot.y - y) * s, z, true, true, false, 0.0) end
		if math.abs(d) > 0.01 then nat(N.SET_ENTITY_HEADING, ped, h + d * s) end
		if k >= 1.0 then break end
		vise.wait(0)
	end
	return true
end

function Animation.walk_into(ped: any, spot: any, metres_before: number, o: any): any
	local fx, fy = -math.sin(spot.h), math.cos(spot.h)
	local function look(): (number, number, number)
		local x, y = nat(N.GET_ENTITY_COORDS, ped, true)
		if type(x) ~= "number" then return 9.0, 9.0, 9.0 end
		local dx, dy = spot.x - x, spot.y - y
		return dx * fx + dy * fy, dx * fy - dy * fx, math.sqrt(dx * dx + dy * dy)
	end
	local start = select(3, look())
	if start > 2.5 then return nil end
	Animation.walk_straight(ped, spot, 1.0, 0.0)
	local t0, still, last, lc = o.clock(), 0.0, start, o.clock()
	for _ = 1, 900 do
		vise.wait(0)
		local ahead, side, d = look()
		local now = o.clock()
		local flow = ahead <= metres_before and d < 0.6
		local gone = o.cancel()
		if flow or gone then
			if gone then nat(N.CLEAR_TASKS_SOFT, ped, false, false) end
			local h = nat(N.GET_ENTITY_HEADING, ped)
			local turn = type(h) == "number" and math.deg(math.atan2(math.sin(spot.h - h), math.cos(spot.h - h))) or 0.0
			if not gone and math.abs(turn) > 45.0 then
				gone = not Animation.face(ped, { x = spot.x + fx * 50.0, y = spot.y + fy * 50.0, z = spot.z }, { clock = o.clock, cancel = o.cancel })
			end
			return { start = start, gap = d, off = turn, turn = turn, ahead = ahead, side = side, cancelled = gone, flow = not gone, walked = now - t0 }
		end
		still = math.abs(d - last) > 0.03 * (now - lc) and 0.0 or still + (now - lc)
		last, lc = d, now
		if still > 0.7 or now - t0 > 5.0 then return nil end
	end
	return nil
end
function Animation.at_place(ped: any, spot: any, o: any): any
	local self = { ped = ped, state = "walks", blend = o.blend or 0.5, clock = o.clock } :: any
	for name, f in pairs(Scene) do self[name] = f end
	local moved = Input.move_watch(o.clock)
	local told = false
	local function whole(): ()
		local hands = Animation.hands(ped)
		self.hands = hands
		hands:holster()
		local dh, ch = o.dict and vise.joaat(o.dict) or nil, o.clip and vise.joaat(o.clip) or nil
		if dh then nat(N.REQ_ANIM_DICT, dh) end
		local function off(): boolean return self.state == "over" or moved() end
		local ok, info
		if o.stay then

			local x0, y0 = nat(N.GET_ENTITY_COORDS, ped, true)
			local start = type(x0) == "number" and math.sqrt((x0 - spot.x) ^ 2 + (y0 - spot.y) ^ 2) or 0.0
			local turn = o.face and math.deg(turn_to(ped, o.face)) or 0.0
			ok = true
			if math.abs(turn) > 60.0 then ok = Animation.face(ped, o.face, { clock = o.clock, cancel = off }) end
			ok = ok and Animation.settle(ped, spot, o.clock, o.stay, off)
			local x1, y1 = nat(N.GET_ENTITY_COORDS, ped, true)
			info = { start = start, gap = type(x1) == "number" and math.sqrt((x1 - spot.x) ^ 2 + (y1 - spot.y) ^ 2) or 0.0, off = turn,
				turn = o.face and math.deg(turn_to(ped, o.face)) or 0.0, ahead = 0.0, side = 0.0, cancelled = not ok }
		else
			if o.flow then info = Animation.walk_into(ped, spot, o.flow, { clock = o.clock, cancel = off }) ok = info ~= nil and not info.cancelled end
			if not info then ok, info = Animation.walk_to(ped, Animation.stand_back(spot, o.back or 0.0), { clock = o.clock, cancel = off }) end
			if info.flow then o.face = nil end
		end
		if ok and self.state ~= "over" then
			hands:empty()
			self.carry = hands:carrying() > 0
			if dh then
				local t0 = o.clock()
				while nat(N.ANIM_DICT_LOADED, dh) ~= true and o.clock() - t0 < 3.0 do vise.wait(0) end
			end
			local before, after = 0.0, 0.0
			if o.face then
				before = math.deg(turn_to(ped, o.face))
				ok, after = Animation.face(ped, o.face, { clock = o.clock, cancel = function(): boolean return self.state == "over" or moved() end })
				if not ok then
					info.cancelled = true
					nat(N.CLEAR_TASKS_SOFT, ped, false, false)
				end
				if LOGS then log_(string.format("scene: facing the prompt, %.0f degrees off before, %.0f now%s", before, after, ok and "" or "; the player walked on")) end
			end
			if ok and dh then
				local p = buffer.create(0x200)
				buffer.writeu32(p, 0x08, dh)
				buffer.writeu32(p, 0x0C, ch)
				buffer.writef32(p, 0x14, 1.0)
				buffer.writef32(p, 0x18, 1.0)
				buffer.writef32(p, 0x20, self.blend)
				buffer.writef32(p, 0x24, self.blend)
				buffer.writei32(p, 0x28, -1)
				buffer.writeu32(p, 0x38, 1 + (self.carry and Animation.OVER_CARRY or 0))
				buffer.writef32(p, 0x50, self.blend)
				nat(N.PLAY_SCRIPTED_ANIM, ped, p)
				self.dh, self.ch = dh, ch
			end
			if ok and self.state ~= "over" then self.state = "there" end
		end
		if not ok or self.state ~= "there" then
			ok = false
			self.state = "over"
			hands:draw()
		end
		if LOGS then log_(string.format("scene: %s, started %.2f m away, stopped %.2f m and %.0f degrees off, now %.0f degrees; the spot was %.2f m ahead, %.2f m to the right%s",
			ok and "there" or "NOT there", info.start, info.gap, info.off, info.turn, info.ahead, info.side, info.cancelled and "; the player walked on" or "")) end
		told = true
		if o.done then o.done(ok, info) end

		if ok and dh and o.face then
			local t0, n = o.clock(), 0
			while self.state == "there" do
				vise.wait(0)
				if o.clock() - t0 >= 0.1 then
					t0 = o.clock()
					local off = math.abs(math.deg(turn_to(ped, o.face)))
					if off > 4.0 and self.state == "there" then
						n += 1
						if n <= 3 then if LOGS then log_(string.format("scene: turned %.0f degrees away from the prompt during the clip, turned back", off)) end end
						ease_turn(ped, o.face, o.clock, function(): boolean return self.state ~= "there" end)
					end
				end
			end
		end
	end
	Animation.job(function()
		local fine, err = pcall(whole)
		if fine then return end

		if LOGS then log_("scene: " .. tostring(err)) end
		self.state = "over"
		nat(N.CLEAR_TASKS_SOFT, ped, false, false)
		if self.hands then self.hands:draw() end
		if o.done and not told then o.done(false, {}) end
	end)
	return self
end

local CFG = Core.CFG
local sides = {} :: { any }
function Animation.side(f: any): () table.insert(sides, f) end
vise.on_tick(function(_dt: number)
	local f = table.remove(sides, 1)
	if not f then return end
	local ok, err = pcall(f)
	if not ok then if LOGS then log_("animation: beside it: " .. tostring(err)) end end
end)
local eases = {} :: { [any]: any }
function Animation.ease(ped: any, to: any, clock: any, seconds: number, o: any?): ()
	eases[ped] = { to = to, clock = clock, len = math.max(0.05, seconds), t0 = clock(), alive = o and o.alive, keep = o and o.keep }
end
Core.each_frame(function(_dt: number)
	if next(eases) == nil then return end
	for ped, E in pairs(table.clone(eases)) do
		if E.alive and not E.alive() then eases[ped] = nil continue end
		if not E.h then
			local x, y, z = nat(N.GET_ENTITY_COORDS, ped, true)
			local h = nat(N.GET_ENTITY_HEADING, ped)
			if type(x) ~= "number" or type(h) ~= "number" then eases[ped] = nil continue end
			local d = (E.to.h or h) - h
			E.x, E.y, E.z, E.h, E.d = x, y, z, h, math.atan2(math.sin(d), math.cos(d))
			local gap = E.to.x and math.sqrt((E.to.x - x) ^ 2 + (E.to.y - y) ^ 2) or 0.0
			E.moves = gap > 0.03 and gap < 0.7
			E.len = math.max(E.len, E.moves and gap / 0.6 or 0.0, math.abs(E.d) / 2.5)
		end
		local k = math.min(1.0, (E.clock() - E.t0) / E.len)
		if not E.there then
			local s = k * k * (3 - 2 * k)
			if E.moves then nat(N.SET_COORDS, ped, E.x + (E.to.x - E.x) * s, E.y + (E.to.y - E.y) * s, E.z, true, true, false, 0.0) end
			if math.abs(E.d) > 0.01 then nat(N.SET_ENTITY_HEADING, ped, E.h + E.d * s) end
			if k >= 1.0 then
				if not E.keep or not E.to.h then eases[ped] = nil continue end
				E.there, E.look = true, E.clock()
			end
		elseif E.clock() - E.look >= 0.1 then
			E.look = E.clock()
			local h = nat(N.GET_ENTITY_HEADING, ped)
			if type(h) == "number" and math.abs(math.atan2(math.sin(E.to.h - h), math.cos(E.to.h - h))) > math.rad(4) then
				eases[ped] = { to = { h = E.to.h }, clock = E.clock, len = 0.15, t0 = E.clock(), alive = E.alive, keep = true }
			end
		end
	end
end)
function Animation.flow_place(ped: any, spot: any, o: any): any
	if CFG.flow_animations == false then return Animation.at_place(ped, spot, o) end
	local to = Animation.stand_back(spot, o.back or 0.0)
	local t0 = o.clock()
	local self = nil :: any
	self = Animation.at_place(ped, to, { clock = o.clock, dict = o.dict, clip = o.clip, blend = o.blend, face = o.face, flow = 0.15, done = function(ok: boolean, info: any)
		if ok and info.flow then
			Animation.ease(ped, { x = to.x, y = to.y, h = to.h }, o.clock, 0.4, { keep = o.dict ~= nil, alive = function(): boolean return self == nil or self.state == "there" end })
			if LOGS then log_(string.format("animation: no pause, the clip took over %.1f s after the button, %.2f m before the spot, %.0f degrees to turn", o.clock() - t0, info.gap, info.turn)) end
		end
		if o.done then o.done(ok, info) end
	end })
	return self
end

local PICK = "ambient@scenarios@carry@pickup@hammer@counter@male_a@average@"
Animation.CLIPS = {
	reach = { PICK .. "stand_enter", "enter_back_rf" },
	lift = { PICK .. "stand_exit_withprop", "exit_front" },
	pocket = { "ambient@iteminteraction@inspection@misc@harddrive@righthand@female@2h", "putaway" },
	work = { "ambient@scenarios@stand@counter@computer@female_a@average@base", "base" },
}

Animation.CARD_HOLD = { x = 0.0, y = 0.0, z = 0.0, rx = 0, ry = 0, rz = 0 }
Animation.REACH = 0.57
local HAND_BONE = { "0x41A551CEC0BD72F7", "h,i32->i32" }
local CLIP_TIME = { "0x61D7758C9D8ADFC7", "h,u32,u32->f32" }
local BLEND = 0.35

local function chain(ped: any, steps: any, clock: any, off: any, free: any, each: any, over: number): boolean
	local t0 = clock()
	for _, s in ipairs(steps) do nat(N.REQ_ANIM_DICT, vise.joaat(s.clip[1])) end
	while true do
		local ready = true
		for _, s in ipairs(steps) do ready = ready and nat(N.ANIM_DICT_LOADED, vise.joaat(s.clip[1])) == true end
		if ready then break end
		if clock() - t0 > 3.0 then if LOGS then log_("animation: the clips for her hands did not load") end return true end
		if off() then return false end
		vise.wait(0)
	end
	for i, s in ipairs(steps) do
		local dh, ch, last = vise.joaat(s.clip[1]), vise.joaat(s.clip[2]), i == #steps
		local p = buffer.create(0x200)
		buffer.writeu32(p, 0x08, dh)
		buffer.writeu32(p, 0x0C, ch)
		buffer.writef32(p, 0x14, 1.0)
		buffer.writef32(p, 0x18, 1.0)
		buffer.writef32(p, 0x20, BLEND)
		buffer.writef32(p, 0x24, BLEND)
		buffer.writei32(p, 0x28, -1)
		buffer.writeu32(p, 0x38, (last and 0 or 2) + over)
		buffer.writef32(p, 0x50, BLEND)
		nat(N.PLAY_SCRIPTED_ANIM, ped, p)
		local from, seen, done = clock(), false, s.fn == nil
		while clock() - from < 4.0 do
			vise.wait(0)
			each()
			if free() and off() then
				if over > 0 then Animation.stop_clip(ped, dh, ch, BLEND) else nat(N.CLEAR_TASKS_SOFT, ped, false, false) end
				return false
			end
			if nat(N.IS_PLAYING_ANIM, ped, dh, ch, 3) == true then
				seen = true
				local at = tonumber(nat(CLIP_TIME, ped, dh, ch)) or 0.0
				if not done and at >= (s.at or 0.5) then done = true s.fn() end
				if done and at >= (s.leave or 0.97) then break end
			elseif seen or clock() - from > 0.6 then
				break
			end
		end
		if not done then s.fn() end
		if not seen then if LOGS then log_("animation: " .. s.clip[2] .. " did not play") end break end
	end
	return true
end

local function hands_on(ped: any, o: any, what: string, prepare: any, scene: any): ()
	Animation.job(function()
		local hands = Animation.hands(ped)
		local hit, ok = false, false
		local tidy = nil :: any
		local function act(): ()
			if hit then return end
			hit = true
			local fine, err = pcall(o.take or o.touch)
			if not fine then if LOGS then log_("animation: " .. what .. ": " .. tostring(err)) end end
		end
		local fine, err = pcall(function()
			local off = Input.move_watch(o.clock)
			local full = Animation.carried(ped)
			if full >= 2 then ok = true act() return end
			hands:holster()
			local x, y = nat(N.GET_ENTITY_COORDS, ped, true)
			if type(x) ~= "number" then ok = true act() return end

			for _, c in pairs(Animation.CLIPS) do nat(N.REQ_ANIM_DICT, vise.joaat(c[1])) end
			local bone = nat(HAND_BONE, ped, 28422)
			tidy = { bone = type(bone) == "number" and bone > 0 and bone or nil }
			local T = tidy
			if prepare and T.bone then
				Animation.side(function()
					if not T.over then prepare(T) end
					T.ready = true
					if T.over then T.clean() end
				end)
			else
				T.ready = true
			end
			local t0, flow = o.clock(), CFG.flow_animations ~= false
			local dx, dy = o.point.x - x, o.point.y - y
			local d = math.sqrt(dx * dx + dy * dy)
			local spot = nil :: any
			if d > (o.touch and 1.35 or Animation.REACH + 0.35) then

				spot = { x = o.point.x - dx / d * Animation.REACH, y = o.point.y - dy / d * Animation.REACH, z = o.point.z, h = math.atan2(-dx, dy) }
				local info = flow and Animation.walk_into(ped, spot, 0.2, { clock = o.clock, cancel = off }) or nil
				if info and info.cancelled then return end
				if not info then
					local there, w = Animation.walk_to(ped, spot, { clock = o.clock, cancel = off })
					if not there and w and w.cancelled then return end
					spot = nil
				end
			end
			if flow and (spot or math.abs(turn_to(ped, o.point)) < math.rad(45)) then

				local px, py = nat(N.GET_ENTITY_COORDS, ped, true)
				local h = spot and spot.h or type(px) == "number" and math.atan2(-(o.point.x - px), o.point.y - py) or nil
				Animation.ease(ped, { x = spot and spot.x, y = spot and spot.y, h = h }, o.clock, 0.35, { alive = function(): boolean return not T.over end })
			elseif not Animation.face(ped, o.point, { clock = o.clock, cancel = off }) and off() then
				return
			end
			hands:empty()
			if LOGS then log_(string.format("animation: %s: the clip starts %.1f s after the button", what, o.clock() - t0)) end
			ok = scene(T, off, function(): boolean return not hit end, full > 0 and Animation.OVER_CARRY or 0, act)
		end)
		if not fine then
			if LOGS then log_("animation: " .. what .. ": " .. tostring(err)) end
			nat(N.CLEAR_TASKS_SOFT, ped, false, false)
			ok = true
		end
		if ok then act() end
		if tidy then
			tidy.over = true
			tidy.clean = function(): ()
				if tidy.hand then tidy.hand:stop() end
				if tidy.prop then SLOW.kill(tidy.prop) end
				tidy.hand, tidy.prop = nil, nil
			end
			if tidy.ready then tidy.clean() end
		end
		hands:draw()
		if LOGS then log_(string.format("animation: %s: %s", what, hit and "done" or "the player walked on")) end
		if o.done then pcall(o.done, hit) end
	end)
end
function Animation.grab(ped: any, o: any): ()
	hands_on(ped, o, "takes it", o.prop and o.model and function(T: any): ()
		T.hand = Animation.hand(ped, T.bone, o.model, { o.point.x, o.point.y, o.point.z - 3.0 })
	end, function(T: any, off: any, free: any, over: number, act: any): boolean
		local function each(): () if T.hand then T.hand:tick(o.clock()) end end
		return chain(ped, {
			{ clip = Animation.CLIPS.reach, leave = 0.62 },
			{ clip = Animation.CLIPS.lift, at = 0.06, leave = 0.26, fn = function()
				act()
				if not o.prop or not vise.native.handle_valid(o.prop) or nat(N.ENTITY_EXISTS, o.prop) ~= true then return end
				T.prop = o.prop
				local H = Animation.CARD_HOLD
				if T.bone then
					Props.hold(o.prop, false)
					if not (T.hand and T.hand:take(o.prop, H, 0.2, o.clock())) then Props.attach(o.prop, ped, T.bone, H.x, H.y, H.z, math.rad(H.rx), math.rad(H.ry), math.rad(H.rz), true) end
				else
					Props.show(o.prop, false)
				end
			end },
			{ clip = Animation.CLIPS.pocket, at = 0.5, leave = 0.9, fn = function() if T.prop then Props.show(T.prop, false) end end },
		}, o.clock, off, free, each, over)
	end)
end
function Animation.tap(ped: any, o: any): ()
	hands_on(ped, o, "holds the card to the reader", o.model and function(T: any): ()
		local e = Props.load(o.model, 30) and Animation.hidden_prop(o.model, { o.point.x, o.point.y, o.point.z - 3.0 }, 20) or nil
		if not e then return end
		local H = Animation.CARD_HOLD
		Props.hold(e, false)
		Props.attach(e, ped, T.bone, H.x, H.y, H.z, math.rad(H.rx), math.rad(H.ry), math.rad(H.rz), true)
		T.prop = e
		if T.shows and not T.over then Props.show(e, true) end
	end, function(T: any, off: any, free: any, over: number, act: any): boolean
		return chain(ped, {
			{ clip = Animation.CLIPS.reach, at = 0.25, leave = 0.62, fn = function()
				T.shows = true
				if T.prop then Props.show(T.prop, true) end
			end },
			{ clip = Animation.CLIPS.lift, at = 0.05, leave = 0.24, fn = act },
			{ clip = Animation.CLIPS.pocket, at = 0.5, leave = 0.9, fn = function()
				T.shows = nil
				if T.prop then Props.show(T.prop, false) end
			end },
		}, o.clock, off, free, function() end, over)
	end)
end

local acts = {} :: { [any]: any }
local SCENARIO = { "0x7F07AEBCA854B5CF", "h,b->b" }
local SPEED = { "ENTITY::GET_ENTITY_SPEED", "h->f32" }
local FALLS = { "0xA7E3A4AAB81B1688", "h->b" }
local NEAR, STRAIGHT = 0.35, math.rad(12)
local told = 0
local function in_scenario(e: any): boolean return nat(SCENARIO, e, false) == true end
local function off_by(e: any, s: any): (number, number)
	local ex, ey = nat(N.GET_ENTITY_COORDS, e, true)
	local d = s and type(ex) == "number" and math.sqrt((ex - s.x) ^ 2 + (ey - s.y) ^ 2) or 0.0
	local t = s and s.h and s.h - (tonumber(nat(N.GET_ENTITY_HEADING, e)) or s.h) or 0.0
	return d, math.abs(math.atan2(math.sin(t), math.cos(t)))
end
local function clip_on(e: any, c: any): boolean return c ~= nil and nat(N.IS_PLAYING_ANIM, e, c[1], c[2], 3) == true end
function Animation.free(e: any): ()
	if e == nil then return end
	if acts[e] and acts[e].lift then Props.hold(e, false) end
	acts[e] = nil
end
function Animation.acting(e: any): boolean return e ~= nil and acts[e] ~= nil end
function Animation.act(e: any, o: any): ()
	if e == nil then return end
	Animation.free(e)
	if o.spot and not o.clip and not o.settle and o.scenario and in_scenario(e) then
		local d, t = off_by(e, o.spot)
		if d <= NEAR and t <= STRAIGHT then return end
	end
	local A = { o = o, step = "end", t = 0.0, all = 0.0, still = 0.0, walked = 0.0, turned = 0.0 } :: any
	if clip_on(e, o.clip) then
		nat(CARRY.stop, e, o.clip[1], o.clip[2], o.clip[3] or 0.8)
		local x, y, z = nat(N.GET_ENTITY_COORDS, e, true)
		if o.up and type(z) == "number" and o.up > z then A.lift = { x = x, y = y, z = z } else Props.hold(e, false) end
	elseif in_scenario(e) then
		nat(N.CLEAR_TASKS_SOFT, e, false, false)
	else
		A.step = "stop"
	end
	acts[e] = A
end

local function act_step(e: any, A: any, dt: number): boolean
	if not vise.native.handle_valid(e) or nat(N.ENTITY_EXISTS, e) ~= true then return true end
	local okd, dead = pcall(vise.native.call, "ENTITY::IS_ENTITY_DEAD", "h->b", e)
	if okd and dead == true then
		if A.lift then Props.hold(e, false) end
		return true
	end
	A.all += dt
	if A.all > 40.0 then return true end
	if nat(FALLS, e) == true then return false end
	local o = A.o
	A.t += dt
	if A.step == "end" and A.lift then
		local p = math.min(1.0, A.t / (o.clip[3] or 0.8))
		nat(N.SET_COORDS, e, A.lift.x, A.lift.y, A.lift.z + (o.up - A.lift.z) * p * p * (3 - 2 * p), false, false, false, 0.0)
		if p < 1.0 then return false end
		A.lift = nil
		Props.hold(e, false)
	end
	if A.step == "end" then
		if A.t < (o.wait or 2.5) and (clip_on(e, o.clip) or in_scenario(e)) then return false end
		A.left, A.step, A.t = A.t, "stop", 0.0
	end
	if A.step == "stop" then
		if o.settle then
			local v = tonumber(nat(SPEED, e)) or 0.0
			A.still = v < 0.15 and A.still + dt or 0.0
			if A.still < 0.2 and A.t < 2.5 then return false end
		end
		local d = off_by(e, o.spot)
		if d > NEAR then
			A.walked = d
			if d > 2.5 then nat(N.GO_TO_COORD, e, o.spot.x, o.spot.y, o.spot.z, o.pace or 1.0, string.rep("\0", 16), 0, 786603, 0.0)
			else Animation.walk_straight(e, { x = o.spot.x, y = o.spot.y, z = o.spot.z, h = o.spot.h or tonumber(nat(N.GET_ENTITY_HEADING, e)) or 0.0 }, o.pace or 1.0, 0.25) A.last = true end
		end
		A.step, A.t, A.still = "walk", 0.0, 0.0
	end
	if A.step == "walk" then
		if A.walked > 0 then
			local d = off_by(e, o.spot)
			local v = tonumber(nat(SPEED, e)) or 0.0
			A.still = v < 0.15 and A.still + dt or 0.0
			if A.t < 20.0 and A.still < (d <= NEAR and 0.2 or 1.5) then return false end
			if not A.last and d > NEAR and d < 2.5 then
				A.last, A.t, A.still = true, 0.0, 0.0
				Animation.walk_straight(e, { x = o.spot.x, y = o.spot.y, z = o.spot.z, h = o.spot.h or 0.0 }, o.pace or 1.0, 0.25)
				return false
			end
		end
		local _, t = off_by(e, o.spot)
		if t > STRAIGHT then
			A.turned = math.deg(t)
			local ex, ey, ez = nat(N.GET_ENTITY_COORDS, e, true)
			if type(ex) == "number" then
				pcall(vise.native.call, "TASK::TASK_TURN_PED_TO_FACE_COORD", "h,v3,i32->", e, ex - math.sin(o.spot.h) * 5.0, ey + math.cos(o.spot.h) * 5.0, ez, 2500)
			end
		end
		A.step, A.t = "turn", 0.0
	end
	if A.turned > 0 and A.t < 2.8 then
		local _, t = off_by(e, o.spot)
		if t > STRAIGHT then return false end
	end
	if o.order then
		local ok, err = pcall(o.order, e)
		if not ok then if LOGS then log_("animation: " .. tostring(err)) end end
	elseif o.scenario then
		nat({ "0xEDD6EAB0ADB4ABC9", "h,u32,i32,b,u32,f32,b->" }, e, vise.joaat(o.scenario), -1, true, 0, tonumber(nat(N.GET_ENTITY_HEADING, e)) or 0.0, false)
	end
	if told < 15 and (A.left or A.walked > 0 or A.turned > 0) then
		told += 1
		if LOGS then log_(string.format("animation: npc: ended what he did in %.1f s, walked %.1f m, turned %.0f degrees, then %s", A.left or 0.0, A.walked, A.turned, o.scenario or "his next order")) end
	end
	return true
end
function Animation.people(dt: number): ()
	if next(acts) == nil or not vise.native.available() then return end
	for e, A in pairs(table.clone(acts)) do
		if acts[e] == A then
			local ok, over = pcall(act_step, e, A, dt)
			if not ok then if LOGS then log_("animation: npc: " .. tostring(over)) end end
			if (not ok or over) and acts[e] == A then acts[e] = nil end
		end
	end
end

return Animation
