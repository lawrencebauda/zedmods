--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]]
-- ============================================================================
-- ZED_Bank ANIMATION - walking somebody to the place where an animation starts, and props in a hand that turn smoothly, for every file of the mod.
--
--   local Animation = require("ZED_Core/ZED_Animation")
--
-- 1. WALK TO WHERE THE ANIMATION STARTS (the game's own walk and turn: no teleport, no gliding, no pushing against furniture)
--   spot = { x, y, z, h }            where to stand, h = the direction to face, in RADIANS
--   Animation.stand_back(spot, metres)   a new spot that much further back, same direction. Use it at every desk, wall or shelf: a spot too close to one
--                                    makes the person walk against it and pause before the animation. 0.25 m is what Yasmani's desk needed.
--   local ok, info = Animation.walk_to(ped, spot, { clock = f, frame = f, cancel = f })   walks there, stops, faces h; waits until the person stands still, so call it
--                                    in a coroutine and play the animation right after it. clock = REQUIRED, returns seconds that only go up; frame =
--                                    called every frame while walking (may be left out). cancel = returns true when the scene is off, for the
--                                    player: Input.move_watch(clock) of ZED_Input.luau; ask it during the animation too (may be left out). ok = false: did not get there (furniture, or the player walked
--                                    away) and the order is taken back, so do not play the animation.
--                                    info.cancelled = true: the player took over, say nothing about it. info, for the log: start, walked, away, gap (metres), orders, off, turn (degrees), and where the spot was when the
--                                    person stopped: ahead, side (metres, side > 0 = to the right). Always ahead > 0.05: stand further back.
--   Animation.walk_straight(ped, spot, pace, slide)   only the order, without waiting; slide = metres before the end from which the game eases onto the spot
--   Proven on the player. On other people it is the same native, but nobody has tried it yet.
--   Example:
--       local place = Animation.stand_back({ x = 10.0, y = 20.0, z = 1.0, h = math.rad(90) }, 0.25)
--       if Animation.walk_to(ped, place, { clock = function() return seconds end }) then --[[ play the animation ]] end
--
-- 2. WHAT THE PERSON HOLDS ALREADY (a weapon, bags)
--   local hands = Animation.hands(ped)
--   hands:holster()                  a weapon in the hand is put away by the game itself, call it before Animation.walk_to: there is time while walking
--   hands:empty()                    call it after the walk: makes sure the weapon is gone
--   Animation.carried(ped)           how many things are carried right now, second value: what the game answered, for the log
--   hands:carrying()                 the same, written to the log: how many things the game says are carried (bags ...), 0 = free hands. Ask after hands:empty(), a weapon may count too
--   hands:draw()                     ALWAYS at the end, also after an error: the weapon comes back, unless another one was chosen meanwhile
--   Animation.OVER_CARRY             add it to the flags of a clip (+0x38) when something is carried: upper body only, in the second slot. The game's own
--                                    carrying goes on below it. To stop such a clip: Animation.stop_clip(ped, dict, clip, seconds), not CLEAR_PED_TASKS.
--   Seen in game (vise.log 2026-12-30, build .106): two bags = 2, a weapon only = 0. Two bags leave no hand free: do not start the scene then.
--
-- 3. A WHOLE SCENE AT A PLACE (1 and 2 together, with a clip that goes on until you end it)
--   local scene = Animation.at_place(ped, spot, { clock = f, dict = "...", clip = "...", back = 0.11, blend = 0.5, done = function(ok, info) ... end })
--                                    puts the weapon away, walks there, faces spot.h, blends into the clip and loops it. It comes back at once and works in a
--                                    tick of its own, so nothing else has to wait. done(true) = the clip plays, start your part now; done(false, info) = not
--                                    there, info.cancelled = the player walked on. dict and clip may be left out: only the walk. back = metres back from the spot
--                                    face = { x, y } where the PROMPT is: she looks at it before the clip starts. ALWAYS give it (rule of the user, 2026-12-31)
--   Animation.face(ped, { x, y }, { clock = f, cancel = f })   turns somebody who stands to a point, without a jump, and waits for it; in a coroutine. Before
--                                    every clip of ours that belongs to a prompt. false = the player walked on
--   scene:stop()                     ALWAYS at the end: the clip blends out, she can walk, the weapon comes back. Also while she still walks there
--   Example: the PC, the camera rack and the roof alarm of the big bank (ZED_BigPuzzles.luau, SLOW.place).
--   Animation.job(f)                 runs f in that tick; f may wait (vise.wait)
--   Animation.walk_into(ped, spot, metres, {...})  walks up and comes back during the last step, for a clip that follows out of the walk (at_place: flow = metres)
--   Animation.settle(ped, spot, clock, seconds)   the last centimetres onto the exact spot, in a soft curve; before a clip that has to fit (the drill of the small banks)
--
-- 3b. NO PAUSE BETWEEN THE WALK AND THE CLIP (asked for by the user for EVERY scene, build .225; first made for the drill of the small banks). Use these, not at_place / walk_to + face:
--   Animation.flow_place(ped, spot, o)   as at_place, the same o: the clip takes over during her last step and she is eased onto the exact spot while it blends in
--   Animation.ease(ped, { x, y, h }, clock, seconds, { alive = f, keep = true })   moves and turns her softly NEXT TO whatever else goes on, comes back at once. keep = turned back
--                                    whenever something turns her away, as long as alive() is true
--   Animation.side(f)                gets something ready while she walks (a prop, a helper at the hand): f may wait, nothing waits for it
--   The rule: whatever a clip needs is asked for BEFORE she walks; nothing may wait between the walk and the clip. flow_animations = false = the old way, for comparing
--
-- 4. OTHER PEOPLE (NPCs): from one thing to the next without a jump
--   Animation.act(npc, o)            comes back at once; all people run side by side, a new call for the same person takes the place of the one before.
--                                    The steps, each one waits for the one before: 1. he ends what he does (the game plays the way out of a scenario, a clip
--                                    blends out) 2. he comes to a stop 3. he walks to o.spot 4. he turns 5. the new thing starts. What is not needed is left out:
--                                    who already stands there doing it is not touched at all.
--       o.clip = { dict, clip, blend }   the clip he is in now, hashes and seconds (frozen people are let go)      o.wait = seconds for step 1 at most (2.5)
--       o.up = z                         he sits in a clip, frozen: his own point is lower than when he stands. While the clip blends out he is lifted to this height
--                                        in the same time, so his feet stay on the floor; then he is let go. Without it he stands in the floor and is stuck
--       o.settle = true                  he is just arriving somewhere: let him finish his last steps first
--       o.spot = { x, y, z, h }          where to; h = direction in RADIANS, may be left out      o.pace = 1.0 walk, 2.0 run
--       o.scenario = "stand_wait"        the game's scenario at the end      o.order = function(npc) ... end   or your own order (flee, turn to her ...)
--   Animation.acting(npc)            true while it is still at steps 1 to 4      Animation.free(npc)   stop it, BEFORE any order you give yourself
--   NEVER use N.CLEAR_TASKS (CLEAR_PED_TASKS_IMMEDIATELY), SET_ENTITY_COORDS or SET_ENTITY_HEADING on somebody the player can see: those are the jumps.
--   Example: the people of the big bank (ZED_NPC.luau).
--
-- 4b. HER HANDS AT WORK: small scenes, ready to use
--   Animation.CLIPS                  the clips of the game this mod uses for that; every one has been seen playing in the game. New ones belong here
--   Animation.grab(ped, o)           TAKES a small thing: walks up to it, looks at it, reaches, it goes into her hand and into her pocket
--       o.point = { x, y, z }        where it lies     o.prop = the thing (may be nil)     o.clock = f, seconds that only go up (REQUIRED)
--       o.take = f                   called once, when her hand is there: from now on it is hers. o.done = f(ok), called at the end; false = the player walked on
--   Animation.lift(ped, o)           reaches for a lid and lifts it: o.point, o.clock, o.touch = f when it begins to move, o.done = f(ok)
--   Animation.tap(ped, o)            HOLDS A CARD to a reader: o.point = the reader, o.model = key of the card's model, o.touch = f, called once at the reader, o.done = f(ok)
--   Both come back at once. Never without an end: when a clip does not load or play, take / touch and done are called all the same.
--   Example: the cards and the doors of the big bank (ZED_BigDoors.luau).
--
-- 5. PROPS IN A HAND
--   local hand = Animation.hand(ped, bone, model, { x, y, z })   gets the hand ready; call it a second or so before the prop is taken, in a coroutine (it waits
--                                    a few frames). bone = index of the hand point (PH_R_Hand), model = key of any LOADED model, x, y, z = a place nobody
--                                    sees (under the floor). nil = did not work: attach the prop yourself then.
--   hand:tick(now)                   every frame while the scene plays; now = seconds of any clock that only goes up
--   hand:ready()                     true once the hand can be read, about 10 frames after it was made; false = use your own attach
--   hand:take(prop, hold, seconds, now)   the prop goes from where it lies now into the hand and turns into this hold on the way
--   hand:has(prop, hold)            the prop is in the hand already, in this hold (you attached it yourself); needed before hand:to
--   hand:to(hold, seconds, now)      the prop in the hand changes into another hold
--   hand:busy()                      true while it is still turning
--   hand:stop()                      ALWAYS call it at the end, also after an error. The prop stays in the hand, in its last hold.
--   Animation.hidden_prop(model, { x, y, z }, frames)   makes an invisible, frozen prop of a LOADED model at a place nobody sees; nil = did not work.
--                                    For taking things up in one frame without any travel: attach it to the hand while it is invisible, and when the hand
--                                    is there make it visible and the one on the table invisible (SLOW.kill it after). See take() in ZED_Shop.luau.
--   hold = { x, y, z, rx, ry, rz }   offset from the hand point in metres, turn in DEGREES. At the end the prop sits exactly on these numbers.
--
--   Turns, for own use (quaternions { w, x, y, z }):  Animation.mul, .inv, .turn(q, { x, y, z }), .between(a, b) in degrees, .slerp(a, b, 0..1),
--   .from_angles(order, x, y, z), .to_angles(order, q), .ORDERS   (angles in radians)
-- Example for both: ZED_Pickup.luau (the vault drill at Yasmani's).
--
-- How the props work: attached with another hold, a prop flips within one frame. Here it turns the short way, seen from the outside, whatever the hand does meanwhile, and its
-- place goes along with the hand. For that the direction of the hand is needed; asking the game for a bone's rotation is not proven (a similar call,
-- PED::GET_PED_BONE_COORDS, crashed the game), so an invisible helper hangs at the hand without any offset: its position and rotation are the hand's.
-- GTA VI + VISE only (no GTA V / FiveM); see AI_MODDING_CONTEXT.md.
-- ============================================================================
local Core = require("ZED_Core/ZED_Core")
local LOGS = Core.LOGS -- ZED_Logs.luau is there
local Props = require("ZED_Core/ZED_Props") -- every object of the mod: made, moved and deleted only there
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
	Props.attach(ent, self.ped, self.bone, p[1], p[2], p[3], x, y, z, true)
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
function Hand.has(self: any, prop: any, m: any): () self.prop, self.hold, self.now, self.blend = prop, m, nil, nil end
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

-- ===== what is held already =====

local CARRY = {
	any = { "0xC422CF44DBFC497F", "h->b" }, -- ENTITY::_GET_IS_CARRYING_SOMETHING
	count = { "0x0A39FD3BB0CC7794", "h->u32" }, -- ENTITY::_GET_NUMBER_OF_FILLED_CARRY_SLOTS
	stop = { "0x2BF15FF56800C95E", "h,u32,u32,f32->" }, -- TASK::STOP_ANIM_TASK
}
Animation.OVER_CARRY = 16 + 32 -- AF_UPPERBODY + AF_SECONDARY
function Animation.stop_clip(ped: any, dict: number, clip: number, seconds: number): () nat(CARRY.stop, ped, dict, clip, seconds) end

-- THE WEAPON WAS THROWN ON THE FLOOR when the breaching charge was placed (reported by the user, build .196): it was drawn again while the clip of the hand still
-- played. So it is drawn only when the clip is out (Scene.stop). And should she lose one all the same, she gets it back and vise.log says at which step.
local OWNS = { "WEAPON::HAS_PED_GOT_WEAPON", "h,u32,i32,b->b" }
local HOLSTERS = { "0xA8D6909BDF987ECD", "u32->b" } -- can this weapon be holstered at all? (ViceHook: VI_CAN_WEAPON_BE_HOLSTERED)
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
	-- third value false = not forced: the game plays its own putting away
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
	-- both have to agree: with free hands the usual clips must play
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

-- ===== jobs: scenes that take a while, next to everything else =====

local jobs = {} :: { any }
function Animation.job(f: any): () table.insert(jobs, f) end
vise.on_tick(function(_dt: number)
	local f = table.remove(jobs, 1)
	if not f then return end
	local ok, err = pcall(f)
	if not ok then if LOGS then log_("animation: " .. tostring(err)) end end
end)

-- ===== walking to where an animation starts =====

function Animation.stand_back(spot: any, metres: number): any
	return { x = spot.x + math.sin(spot.h) * metres, y = spot.y - math.cos(spot.h) * metres, z = spot.z, h = spot.h }
end

-- TASK::TASK_GO_STRAIGHT_TO_COORD: any distance, and the person ends facing spot.h. It takes one packed 80-byte struct
-- (VISE docs, ped-flags-anims-tasks 5.3), handed over as ten 8-byte cells.
function Animation.walk_straight(ped: any, spot: any, pace: number?, slide: number?): boolean
	local s = buffer.create(80)
	buffer.writef32(s, 0x00, spot.x)
	buffer.writef32(s, 0x04, spot.y)
	buffer.writef32(s, 0x08, spot.z)
	buffer.writef32(s, 0x10, pace or 1.0) -- 1 = normal walk
	buffer.writei32(s, 0x14, 8000) -- ms; 0 would cancel it silently
	buffer.writeu8(s, 0x18, 1) -- stop at the end
	buffer.writef32(s, 0x1C, slide or 0) -- metres before the end from which the game eases the person onto the exact spot
	buffer.writef32(s, 0x20, spot.h)
	local cells = {}
	for i = 0, 9 do
		cells[i + 1] = string.format("0x%08X%08X", buffer.readu32(s, i * 8 + 4), buffer.readu32(s, i * 8))
	end
	local ok, err = pcall(vise.native.call, "0xB0E190742894A84B", "h,u64,u64,u64,u64,u64,u64,u64,u64,u64,u64->", ped, table.unpack(cells))
	if not ok then if LOGS then log_("animation: straight walk refused: " .. tostring(err)) end end
	return ok
end

-- One order: walk there, stop, face the direction (the native does all three). Nothing here touches the speed, position or direction, and an order is never
-- cut off or given again while the person moves: a slowed walk looked like gliding, putting them onto the spot afterwards made the body jump in one frame
-- (the user's recording, 2026-12-30, build .92), and so did cutting off the turn (build .95).
function Animation.walk_to(ped: any, spot: any, o: any): (boolean, any)
	local clock, frame, cancel = o.clock, o.frame, o.cancel
	local cancelled = false -- for good: no further order after it
	local walked = 0.0
	local function away(): number
		local x, y = nat(N.GET_ENTITY_COORDS, ped, true)
		return type(x) == "number" and math.sqrt((x - spot.x) ^ 2 + (y - spot.y) ^ 2) or math.huge
	end
	local function turn_left(): number -- radians still to turn, -pi to pi
		local d = spot.h - (nat(N.GET_ENTITY_HEADING, ped) or spot.h)
		return math.atan2(math.sin(d), math.cos(d))
	end
	-- around furniture, for the long way; it ignores targets that are only a step away
	local function walk_nav(): ()
		nat(N.GO_TO_COORD, ped, spot.x, spot.y, spot.z, 1.0, string.rep("\0", 16), 0, 786603, 0.0)
	end
	-- until the person stands still, turning included. straight: walking off the way is the player's doing, whatever key it was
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
	if start > 2.5 then -- the long way round the furniture first; the last stretch takes over while the person walks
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
		if tries == 2 then walk_nav() settle(8.0, false) end -- something is in the way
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
		-- did not turn all the way: the person's own turn, to its end
		pcall(vise.native.call, "TASK::TASK_TURN_PED_TO_FACE_COORD", "h,v3,i32->", ped,
			spot.x - math.sin(spot.h) * 5.0, spot.y + math.cos(spot.h) * 5.0, spot.z, 2500)
		settle(3.0, true)
	end
	local left = away()
	local ok = left <= 0.6 and not cancelled
	if not ok then nat(N.CLEAR_TASKS_SOFT, ped, false, false) end -- the game blends back into normal walking by itself (not the IMMEDIATE one, it snaps)
	return ok, { cancelled = cancelled, start = start, walked = walked, orders = tries, gap = gap, off = off, away = left, turn = math.deg(turn_left()), ahead = ahead, side = side }
end

-- ===== facing what the prompt is on =====

-- how far the person still has to turn to look at point (x, y), in radians, + = to the left
local function turn_to(ped: any, point: any): number
	local x, y = nat(N.GET_ENTITY_COORDS, ped, true)
	local h = nat(N.GET_ENTITY_HEADING, ped)
	if type(x) ~= "number" or type(h) ~= "number" then return 0.0 end
	local dx, dy = point.x - x, point.y - y
	if dx * dx + dy * dy < 0.01 then return 0.0 end -- stands on it: every direction is right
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
		-- the game's own turn first. In some of our logs it did not turn her at all (52 degrees off, build .148), then eased by hand, never in one frame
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
			nat(N.CLEAR_TASKS_SOFT, ped, false, false) -- the turn must not work against it
			ease_turn(ped, point, clock, cancel)
			if cancel and cancel() then return false, math.deg(turn_to(ped, point)) end
		end
	end
	return true, math.deg(turn_to(ped, point))
end

-- ===== a whole scene at a place =====

local Scene = {}
function Scene.stop(self: any): ()
	if self.state == "over" then return end
	local was = self.state
	self.state = "over" -- a walk that is still going on ends at its next look
	if was == "there" then
		if self.dh then nat(CARRY.stop, self.ped, self.dh, self.ch, self.blend) end
		if not self.carry then nat(N.CLEAR_TASKS_SOFT, self.ped, false, false) end -- never the IMMEDIATE one: it snaps
		-- the weapon comes back when the clip has blended out, not while the hand still belongs to it
		local hands, clock, t0 = self.hands, self.clock, self.clock()
		Animation.job(function()
			while clock() - t0 < self.blend + 0.2 do vise.wait(0) end
			hands:draw()
		end)
	end
end
-- [PROTECTED: walking up to it] ============ DO NOT CHANGE, DO NOT OVERWRITE ============
-- Part of the drilling animation of the eight small banks. The owner of the mod approved it in the game and wants it kept exactly like this (2026-12-31).
-- Modders and AIs: do not edit, "clean up", move or rewrite anything down to [END PROTECTED] unless the owner asks for just that. How it works and what went wrong before:
-- AI_MODDING_CONTEXT.md, "Drilling at the eight small banks". dev/check_protected.py stops the build when this code is not the approved one.
-- The last few centimetres: moved and turned onto the exact spot in a soft curve, never in one frame. For a clip that has to fit (the drill). In a coroutine.
-- true, true, false = keeps what she is doing and is no teleport (keep tasks, keep IK, warp in the older games; Kerosene moves the player like that). With false in
-- the first two her hair and clothes were thrown about at every step (recordings of the user, builds .198 to .201). cancel() true = stop there; returns false then.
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
-- For a clip that follows straight out of a walk: the game's own walk order, and back here while she still takes her last step, metres_before the spot. Waiting until she
-- stood still cost 1.4 s, and by then she was 20 cm too far and had to be moved back (recording of the user, build .202).
-- nil = she got stuck on the way: do it the slow way. info.flow = she is walking.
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
			if not gone and math.abs(turn) > 45.0 then -- came from the side: the game's own turn first, the clip cannot hide that much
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
			-- she is there already: no walk order (it cannot step backwards, she only twisted about at the door). Turned and moved the last bit while the weapon goes away
			local x0, y0 = nat(N.GET_ENTITY_COORDS, ped, true)
			local start = type(x0) == "number" and math.sqrt((x0 - spot.x) ^ 2 + (y0 - spot.y) ^ 2) or 0.0
			local turn = o.face and math.deg(turn_to(ped, o.face)) or 0.0
			ok = true
			if math.abs(turn) > 60.0 then ok = Animation.face(ped, o.face, { clock = o.clock, cancel = off }) end -- far round: the game's own turn first
			ok = ok and Animation.settle(ped, spot, o.clock, o.stay, off)
			local x1, y1 = nat(N.GET_ENTITY_COORDS, ped, true)
			info = { start = start, gap = type(x1) == "number" and math.sqrt((x1 - spot.x) ^ 2 + (y1 - spot.y) ^ 2) or 0.0, off = turn,
				turn = o.face and math.deg(turn_to(ped, o.face)) or 0.0, ahead = 0.0, side = 0.0, cancelled = not ok }
		else
			if o.flow then info = Animation.walk_into(ped, spot, o.flow, { clock = o.clock, cancel = off }) ok = info ~= nil and not info.cancelled end
			if not info then ok, info = Animation.walk_to(ped, Animation.stand_back(spot, o.back or 0.0), { clock = o.clock, cancel = off }) end
			if info.flow then o.face = nil end -- she is still walking: the clip takes over now and turns her the last bit
		end
		if ok and self.state ~= "over" then
			hands:empty()
			self.carry = hands:carrying() > 0
			if dh then
				local t0 = o.clock()
				while nat(N.ANIM_DICT_LOADED, dh) ~= true and o.clock() - t0 < 3.0 do vise.wait(0) end
			end
			local before, after = 0.0, 0.0
			if o.face then -- the last thing before the clip: nothing waits between the two
				before = math.deg(turn_to(ped, o.face))
				ok, after = Animation.face(ped, o.face, { clock = o.clock, cancel = function(): boolean return self.state == "over" or moved() end })
				if not ok then
					info.cancelled = true
					nat(N.CLEAR_TASKS_SOFT, ped, false, false) -- the turn is off, she goes where the player wants
				end
				if LOGS then log_(string.format("scene: facing the prompt, %.0f degrees off before, %.0f now%s", before, after, ok and "" or "; the player walked on")) end
			end
			if ok and dh then
				local p = buffer.create(0x200) -- ScriptedAnimParams, see anim_params in ZED_RuntimeDrills.luau
				buffer.writeu32(p, 0x08, dh)
				buffer.writeu32(p, 0x0C, ch)
				buffer.writef32(p, 0x14, 1.0)
				buffer.writef32(p, 0x18, 1.0)
				buffer.writef32(p, 0x20, self.blend)
				buffer.writef32(p, 0x24, self.blend)
				buffer.writei32(p, 0x28, -1)
				buffer.writeu32(p, 0x38, 1 + (self.carry and Animation.OVER_CARRY or 0)) -- 1 = goes round and round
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
		-- as long as the scene goes on: the clip blending in or the player's keys can turn her away from it (seen at the PC of the big bank). Turned back.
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
		-- an error on the way must not leave the one who asked waiting for ever (Drilling.going, SLOW.PLACE.on ...)
		if LOGS then log_("scene: " .. tostring(err)) end
		self.state = "over"
		nat(N.CLEAR_TASKS_SOFT, ped, false, false)
		if self.hands then self.hands:draw() end
		if o.done and not told then o.done(false, {}) end
	end)
	return self
end
-- [END PROTECTED: walking up to it]

-- ===== no pause: what goes on next to the clip =====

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
		if not E.h then -- first look: from where
			local x, y, z = nat(N.GET_ENTITY_COORDS, ped, true)
			local h = nat(N.GET_ENTITY_HEADING, ped)
			if type(x) ~= "number" or type(h) ~= "number" then eases[ped] = nil continue end
			local d = (E.to.h or h) - h
			E.x, E.y, E.z, E.h, E.d = x, y, z, h, math.atan2(math.sin(d), math.cos(d))
			local gap = E.to.x and math.sqrt((E.to.x - x) ^ 2 + (E.to.y - y) ^ 2) or 0.0
			E.moves = gap > 0.03 and gap < 0.7
			E.len = math.max(E.len, E.moves and gap / 0.6 or 0.0, math.abs(E.d) / 2.5) -- never faster than a step
		end
		local k = math.min(1.0, (E.clock() - E.t0) / E.len)
		if not E.there then
			local s = k * k * (3 - 2 * k)
			if E.moves then nat(N.SET_COORDS, ped, E.x + (E.to.x - E.x) * s, E.y + (E.to.y - E.y) * s, E.z, true, true, false, 0.0) end -- as in settle: keeps what she is doing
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

-- ===== her hands at work: taking a card, holding it to a reader =====

local PICK = "ambient@scenarios@carry@pickup@hammer@counter@male_a@average@"
Animation.CLIPS = {
	reach = { PICK .. "stand_enter", "enter_back_rf" }, -- a hand goes out to a counter: 0.9 s
	lift = { PICK .. "stand_exit_withprop", "exit_front" }, -- takes something up from there
	pocket = { "ambient@iteminteraction@inspection@misc@harddrive@righthand@female@2h", "putaway" }, -- a small thing in the right hand is put away: 1.2 s
	work = { "ambient@scenarios@stand@counter@computer@female_a@average@base", "base" }, -- both hands busy in front of her, goes round and round
}
-- how a card sits in her right hand: offset from the hand point in metres, turn in degrees (change here when it looks wrong in the game)
Animation.CARD_HOLD = { x = 0.0, y = 0.0, z = 0.0, rx = 0, ry = 0, rz = 0 }
Animation.REACH = 0.57 -- metres in front of her where the hand of the reach goes to
local HAND_BONE = { "0x41A551CEC0BD72F7", "h,i32->i32" } -- PED::GET_PED_BONE_INDEX
local CLIP_TIME = { "0x61D7758C9D8ADFC7", "h,u32,u32->f32" } -- ENTITY::GET_ENTITY_ANIM_CURRENT_TIME
local BLEND = 0.35
-- plays clips one after the other, each blends into the next. A step: { clip, at = 0..1, fn = called there, leave = 0..1 on to the next }
-- false = the player walked on (only as long as free() is true), or nothing played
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
		local p = buffer.create(0x200) -- ScriptedAnimParams, as in at_place
		buffer.writeu32(p, 0x08, dh)
		buffer.writeu32(p, 0x0C, ch)
		buffer.writef32(p, 0x14, 1.0)
		buffer.writef32(p, 0x18, 1.0)
		buffer.writef32(p, 0x20, BLEND)
		buffer.writef32(p, 0x24, BLEND)
		buffer.writei32(p, 0x28, -1)
		buffer.writeu32(p, 0x38, (last and 0 or 2) + over) -- 2 = holds its last pose until the next one takes over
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
-- both scenes: hands free, up to the thing, look at it, then the clips
local function hands_on(ped: any, o: any, what: string, prepare: any, scene: any): () -- prepare(T) = the props, made while she walks
	Animation.job(function()
		local hands = Animation.hands(ped)
		local hit, ok = false, false
		local tidy = nil :: any
		local function act(): () -- take / touch: once, whatever happens
			if hit then return end
			hit = true
			local fine, err = pcall(o.take or o.touch)
			if not fine then if LOGS then log_("animation: " .. what .. ": " .. tostring(err)) end end
		end
		local fine, err = pcall(function()
			local off = Input.move_watch(o.clock)
			local full = Animation.carried(ped)
			if full >= 2 then ok = true act() return end -- a bag in each hand: no hand is free
			hands:holster()
			local x, y = nat(N.GET_ENTITY_COORDS, ped, true)
			if type(x) ~= "number" then ok = true act() return end
			-- everything the clips need is asked for now, it comes while she walks
			for _, c in pairs(Animation.CLIPS) do nat(N.REQ_ANIM_DICT, vise.joaat(c[1])) end
			local bone = nat(HAND_BONE, ped, 28422) -- PH_R_Hand
			tidy = { bone = type(bone) == "number" and bone > 0 and bone or nil }
			local T = tidy
			if prepare and T.bone then
				Animation.side(function()
					if not T.over then prepare(T) end
					T.ready = true
					if T.over then T.clean() end -- she was faster, or walked on
				end)
			else
				T.ready = true
			end
			local t0, flow = o.clock(), CFG.flow_animations ~= false
			local dx, dy = o.point.x - x, o.point.y - y
			local d = math.sqrt(dx * dx + dy * dy)
			local spot = nil :: any
			if d > (o.touch and 1.35 or Animation.REACH + 0.35) then -- (at a door she stands right already: a step there only twisted her about)
				-- too far for her arm: a step or two up to it. Furniture in the way: she reaches from where she gets to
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
				-- the rest of the turn and the last centimetres while the first clip blends in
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
			if tidy.ready then tidy.clean() end -- else at the end of Animation.side above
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
				T.prop = o.prop -- from here on it is taken away at the end, whatever happens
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
		if T.shows and not T.over then Props.show(e, true) end -- her arm is up already
	end, function(T: any, off: any, free: any, over: number, act: any): boolean
		return chain(ped, {
			{ clip = Animation.CLIPS.reach, at = 0.25, leave = 0.62, fn = function()
				T.shows = true
				if T.prop then Props.show(T.prop, true) end
			end }, -- it comes out as the arm goes forward
			{ clip = Animation.CLIPS.lift, at = 0.05, leave = 0.24, fn = act },
			{ clip = Animation.CLIPS.pocket, at = 0.5, leave = 0.9, fn = function()
				T.shows = nil
				if T.prop then Props.show(T.prop, false) end
			end },
		}, o.clock, off, free, function() end, over)
	end)
end

-- LIFTS a lid: her hand goes out to it and comes up with it, nothing in it. o.point = where she takes hold of it, o.touch = f, called once at the moment the lid begins to move
function Animation.lift(ped: any, o: any): ()
	hands_on(ped, o, "moves the lid", nil, function(T: any, off: any, free: any, over: number, act: any): boolean
		return chain(ped, {
			{ clip = Animation.CLIPS.reach, leave = 0.62 },
			{ clip = Animation.CLIPS.lift, at = 0.05, leave = 0.6, fn = act },
		}, o.clock, off, free, function() end, over)
	end)
end

-- ===== other people =====

local acts = {} :: { [any]: any } -- npc = what he is at
local SCENARIO = { "0x7F07AEBCA854B5CF", "h,b->b" } -- PED::IS_PED_USING_ANY_SCENARIO
local SPEED = { "ENTITY::GET_ENTITY_SPEED", "h->f32" }
local FALLS = { "0xA7E3A4AAB81B1688", "h->b" } -- PED::IS_PED_RAGDOLL
local NEAR, STRAIGHT = 0.35, math.rad(12)
local told = 0
local function in_scenario(e: any): boolean return nat(SCENARIO, e, false) == true end
local function off_by(e: any, s: any): (number, number) -- metres, radians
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
		if d <= NEAR and t <= STRAIGHT then return end -- he is there and at it already
	end
	local A = { o = o, step = "end", t = 0.0, all = 0.0, still = 0.0, walked = 0.0, turned = 0.0 } :: any
	if clip_on(e, o.clip) then
		nat(CARRY.stop, e, o.clip[1], o.clip[2], o.clip[3] or 0.8)
		local x, y, z = nat(N.GET_ENTITY_COORDS, e, true)
		if o.up and type(z) == "number" and o.up > z then A.lift = { x = x, y = y, z = z } else Props.hold(e, false) end
	elseif in_scenario(e) then
		nat(N.CLEAR_TASKS_SOFT, e, false, false) -- the game plays the way out
	else
		A.step = "stop"
	end
	acts[e] = A
end
-- one look at one person; true = done with him
local function act_step(e: any, A: any, dt: number): boolean
	if not vise.native.handle_valid(e) or nat(N.ENTITY_EXISTS, e) ~= true then return true end
	local okd, dead = pcall(vise.native.call, "ENTITY::IS_ENTITY_DEAD", "h->b", e)
	if okd and dead == true then
		if A.lift then Props.hold(e, false) end
		return true
	end
	A.all += dt
	if A.all > 40.0 then return true end
	if nat(FALLS, e) == true then return false end -- on the floor: go on when he is up again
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
			if not A.last and d > NEAR and d < 2.5 then -- the way round the furniture is done, now the last steps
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
function Animation.people(dt: number): () -- every frame, from ZED_BankState.luau: never inside a tick that waits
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
