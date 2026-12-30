-- ============================================================================
-- ZED_Bank PICKUP - taking the vault drill from Yasmani's counter: the walk up to the counter, slowing down, reaching for the drill (the put-down
-- animation run backwards), how it sits in her hand.
-- CONTRIBUTED BY sanjooo-wav - thank you! https://github.com/sanjooo-wav, commit 5f9c59d of https://github.com/sanjooo-wav/zedmods
--
-- Only ZED_Shop.luau loads it; it adds to Shop.COUNTER:
--   COUNTER.walk_up(ped)              she walks to the counter and lines up; false = could not get there
--   COUNTER.native_take(ped, take, put)  the game's own pick-up clips, blended into each other (kit_pickup_reverse = false, how it is used)
--   COUNTER.reverse_take(ped, take)   reach and lift; take() is called when her hand is at the drill
--   COUNTER.switch_to_put(ped)        the drill turns in her hand while she puts it away       COUNTER.pace(ped, rate | nil)   her walking speed
-- The whole scene is COUNTER.pickup in ZED_Shop.luau. Timing: kit_pickup_* in ZED_Settings.luau.
-- GTA VI + VISE only (no GTA V / FiveM); see AI_MODDING_CONTEXT.md.
-- ============================================================================
local Core = require("ZED_Core/ZED_Core")
local Drill = require("ZED_Core/ZED_RuntimeDrills")()
local CFG, N, nat, log_, dist = Core.CFG, Core.N, Core.nat, Core.log, Core.dist
local Animation = require("ZED_Core/ZED_Animation")
local j32, ANIM_STATE, anim_params = Drill.j32, Drill.ANIM_STATE, Drill.anim_params

return function(COUNTER, c)
	local HAND, PICK_SPOT, D_HD2 = c.HAND, c.PICK_SPOT, c.D_HD2

	-- THE NATURAL WAY (kit_pickup_reverse = false): the game's own pick-up clips (scenario carry_pickup_hammer_counter) and the put-away, each played
	-- forward by the game itself at its own speed. The next clip starts while the last one still has kit_pickup_blend seconds to go, and the game blends
	-- the two: she never stops in between and never falls back into the standing pose. take() when her hand is at the drill, put() when it is in the bag.
	-- (The scenario itself would do the same, but it puts a hammer into her hand.) false = the clips did not load or play.
	-- for the log only: says so when her body jumps from one frame to the next while the scene plays
	local jump = {} :: any
	local function watch(ped, what: string): ()
		if CFG.logging == false then return end
		local x, y = nat(N.GET_ENTITY_COORDS, ped, true)
		local h, now = nat(N.GET_ENTITY_HEADING, ped), ANIM_STATE.clock or 0
		if type(x) ~= "number" or type(h) ~= "number" then return end
		if jump.x and now - jump.t < 0.2 then
			local d = math.sqrt((x - jump.x) ^ 2 + (y - jump.y) ^ 2)
			local a = math.abs(math.deg(math.atan2(math.sin(h - jump.h), math.cos(h - jump.h))))
			if d > 0.08 or a > 12 then log_(string.format("pickup: JUMP of %.2f m and %.0f degrees in one frame, %s", d, a, what)) end
		end
		jump.x, jump.y, jump.h, jump.t = x, y, h, now
	end
	local function stand_back(): number -- metres
		return math.clamp(tonumber(CFG.kit_pickup_stand_back) or 0.25, 0.0, 0.4)
	end
	-- The drill turns smoothly from the desk into hold_take and from there into hold_put (below, set by eye and unchanged), see ZED_Animation.luau.
	local hand = nil :: any
	COUNTER.hold_end = function(): ()
		if hand then hand:stop() end
		hand = nil
	end
	COUNTER.native_take = function(ped, take: () -> (), put: () -> ()): boolean
		local root = "ambient@scenarios@carry@pickup@hammer@counter@male_a@average@"
		local blend = math.clamp(tonumber(CFG.kit_pickup_blend) or 0.5, 0.1, 1.0)
		local steps = {
			{ dict = root .. "stand_enter", clip = "enter_back_rf" },
			-- at = the latest moment for taking it; leave = the drill is up: from here the clip lowers the arm to walk off, the put-away would raise it again
			{ dict = root .. "stand_exit_withprop", clip = "exit_front", at = 0.20, reach = true, fn = take, leave = 0.26 },
			{ dict = D_HD2, clip = "putaway", at = 0.5, fn = put },
		}
		for _, st in ipairs(steps) do nat(N.REQ_ANIM_DICT, j32(st.dict)) end
		local ready = false
		for _ = 1, 240 do
			ready = true
			for _, st in ipairs(steps) do ready = ready and nat(N.ANIM_DICT_LOADED, j32(st.dict)) == true end
			if ready then break end
			vise.wait(0)
		end
		if not ready then log_("pickup: the pick-up clips did not load") return false end
		local function reach(): number?
			if not COUNTER.ent or HAND.bone < 1 then return nil end
			local ok, bx, by, bz = pcall(vise.native.call, "ENTITY::GET_WORLD_POSITION_OF_ENTITY_BONE", "h,i32->v3", ped, HAND.bone)
			local dx, dy, dz = nat(N.GET_ENTITY_COORDS, COUNTER.ent, true)
			if not ok or type(bx) ~= "number" or type(dx) ~= "number" then return nil end
			return dist(bx, by, bz, dx, dy, dz)
		end
		COUNTER.hold_end()
		if PICK_SPOT then hand = Animation.hand(ped, HAND.bone, c.key, { PICK_SPOT.x, PICK_SPOT.y, PICK_SPOT.z - 2.0 }) end
		for i, st in ipairs(steps) do
			local last = i == #steps
			local dh, ch = j32(st.dict), j32(st.clip)
			-- flag 2 = stays in its last pose until the next one takes over; the last clip ends by itself and she stands as always
			local p = anim_params(dh, ch, { name = "natural", dur = -1, flags = last and 0 or 2 })
			buffer.writef32(p, 0x20, blend) -- seconds to blend in, out
			buffer.writef32(p, 0x24, blend)
			buffer.writef32(p, 0x50, blend)
			nat(N.PLAY_SCRIPTED_ANIM, ped, p)
			if last then -- hold_take -> hold_put
				if hand and hand:to(COUNTER.hold_put, blend, ANIM_STATE.clock or 0) then
					HAND.custom = COUNTER.hold_put
				else
					COUNTER.switch_to_put(ped) -- the old way: at once, halfway through the blend
				end
			end
			local t0, seen, done, best, d = ANIM_STATE.clock or 0, false, st.fn == nil, math.huge, nil :: any
			local p0, c0, phase = nil :: any, 0.0, 0.0
			for f = 1, 900 do
				vise.wait(0)
				if ANIM_STATE.each then ANIM_STATE.each() end
				watch(ped, string.format("%s at %.2f", st.clip, phase))
				local now = ANIM_STATE.clock or 0
				if hand then hand:tick(now) end
				if now - t0 > 8.0 then break end
				if nat(N.IS_PLAYING_ANIM, ped, dh, ch, 3) == true then
					seen = true
					phase = tonumber(nat(N.ANIM_TIME, ped, dh, ch)) or phase
					if not p0 then p0, c0 = phase, now end
					local leaving = false
					if not done and st.reach then
						d = reach()
						if d and d < best then best = d end
						leaving = d ~= nil and best < 0.30 + stand_back() and d > best + 0.02
					end
					if not done and (leaving or phase >= st.at) then
						done = true
						local turns = st.fn == take and hand and COUNTER.ent and hand:take(COUNTER.ent, COUNTER.hold_take, 0.35, now)
						st.fn()
						if turns then hand:tick(now) end -- st.fn has put it into hold_take at once: back to where it still is, before anybody sees it
						log_(string.format("pickup: %s at %.2f of %s%s", st.reach and "drill taken" or "drill put away", phase, st.clip,
							d and string.format(", hand %.2f m away, closest %.2f m", d, best) or ""))
					end
					-- seconds this clip still has, from how fast it runs
					local run = now - c0
					local rate = run > 0.15 and (phase - p0) / run or 0
					if not last and done and (phase >= (st.leave or 0.985) or rate > 0 and (1.0 - phase) / rate <= blend) then break end
				elseif seen or f > 20 then
					break
				end
			end
			if not seen then log_("pickup: " .. st.clip .. " did not play") COUNTER.hold_end() return false end
			if not done then st.fn() end
			log_(string.format("pickup: %s played naturally, %.1f s, on to the next at %.2f", st.clip, (ANIM_STATE.clock or 0) - t0, phase))
		end
		COUNTER.hold_end()
		return true
	end

	-- The put-down (scenario carry_putdown_hammer_counter) run backwards = a pick-up. The game ignores a negative
	-- playback rate, so every frame shows the clip a little earlier (checked in game with Animations menu, test 4).
	COUNTER.reverse_take = function(ped, take: () -> ()): boolean
		local root = "ambient@scenarios@carry@putdown@hammer@counter@male_a@average@"
		local steps = {
			{ dict = root .. "stand_exit", clip = "exit_front" }, -- backwards: the hand goes to the counter
			{ dict = root .. "stand_enter_withprop", clip = "enter_back_rf", lift = true }, -- backwards: lift
		}
		for _, st in ipairs(steps) do nat(N.REQ_ANIM_DICT, j32(st.dict)) end
		local ready = false
		for _ = 1, 240 do
			ready = nat(N.ANIM_DICT_LOADED, j32(steps[1].dict)) == true and nat(N.ANIM_DICT_LOADED, j32(steps[2].dict)) == true
			if ready then break end
			vise.wait(0)
		end
		if not ready then
			log_("pickup: the put-down clips did not load, using the normal pickup clips")
			return false
		end
		local len = math.clamp(tonumber(CFG.kit_pickup_reverse_time) or 1.5, 0.3, 5.0)
		local function show(st, phase: number, blend: number): ()
			local p = anim_params(j32(st.dict), j32(st.clip), { name = "reverse", dur = -1, flags = 2 })
			buffer.writef32(p, 0x10, phase) -- start phase
			buffer.writef32(p, 0x14, 0.001) -- playback rate
			buffer.writef32(p, 0x20, blend)
			buffer.writef32(p, 0x50, blend)
			nat(N.PLAY_SCRIPTED_ANIM, ped, p)
		end
		-- metres between her hand and the drill, nil when either is unknown
		local function reach(): number?
			if not COUNTER.ent or HAND.bone < 1 then return nil end
			local ok, bx, by, bz = pcall(vise.native.call, "ENTITY::GET_WORLD_POSITION_OF_ENTITY_BONE", "h,i32->v3", ped, HAND.bone)
			local dx, dy, dz = nat(N.GET_ENTITY_COORDS, COUNTER.ent, true)
			if not ok or type(bx) ~= "number" or type(dx) ~= "number" then return nil end
			return dist(bx, by, bz, dx, dy, dz)
		end
		-- Ease from standing straight into the reach: the clip's end is a step away from the counter, so start part-way in.
		-- The blend must be finished before the next frame is shown, else the rest of it is cut off (a visible snap).
		local first = math.clamp(CFG.kit_pickup_reach_start or 0.7, 0.2, 0.99)
		local ease = math.clamp(CFG.kit_pickup_ease or 0.5, 0.1, 2.0)
		show(steps[1], first, ease)
		local e0 = ANIM_STATE.clock or 0
		while (ANIM_STATE.clock or 0) - e0 < ease + 0.08 do vise.wait(0) end
		local taken, best = false, math.huge
		local latest = CFG.kit_pickup_grab_at or 0.9
		local lift_end = math.clamp(CFG.kit_pickup_lift_end or 0.35, 0.0, 0.8)
		for _, st in ipairs(steps) do
			local t0 = ANIM_STATE.clock or 0
			while true do
				local run = (ANIM_STATE.clock or 0) - t0
				-- the reach picks up speed from the held first frame
				if not st.lift then run = run < 0.3 and run * run / 0.6 or run - 0.15 end
				local phase = (st.lift and 1.0 or first) - run / len
				if phase <= 0 then break end
				phase = math.clamp(phase, 0.01, 0.99)
				if st.lift and phase < lift_end then break end -- the rest only walks her backwards
				show(st, phase, 0.0)
				if not taken then
					-- take the drill when her hand was closest and starts to leave it again; "latest" is the safety net
					local d = reach()
					if d and d < best then best = d end
					local leaving = d ~= nil and best < 0.45 and d > best + 0.02
					if leaving or (st.lift and phase <= latest) then
						taken = true
						take()
						log_(string.format("pickup: drill taken in %s at %.2f (%s), hand %.2f m away, closest %.2f m", st.clip, phase,
							leaving and "hand reached it" or "latest moment", d or -1, best))
					end
				end
				vise.wait(0)
			end
			log_(string.format("pickup: %s played backwards", st.clip))
		end
		return true
	end
	-- How the drill sits in her hand (offset from PH_R_Hand in metres, turn in degrees), set by eye in game. That hand
	-- point turns between the two animations, so each has its own.
	COUNTER.hold_take = { x = 0.10, y = 0.08, z = 0.20, rx = -15, ry = -135, rz = 15 }
	COUNTER.hold_put = { x = -0.04, y = 0.12, z = -0.02, rx = 95, ry = -160, rz = -165 }
	-- Halfway through the blend into the put-away, change to its hold (once: moving there in steps makes the drill tumble).
	COUNTER.switch_to_put = function(ped): ()
		local t0, len = ANIM_STATE.clock or 0, math.clamp(CFG.kit_pickup_blend or 0.5, 0.1, 2.0)
		ANIM_STATE.each = function()
			if (ANIM_STATE.clock or 0) - t0 < len / 2 then return end
			ANIM_STATE.each = nil
			HAND.custom = COUNTER.hold_put
			c.hand_attach(ped)
		end
	end
	-- Highest walking pace of the player, 1 = normal walk; nil gives it back to the game. (The move rate override did not
	-- slow her down at all: she still arrived at 1.2-1.6 m/s.)
	COUNTER.pace = function(ped, rate: number?): ()
		if rate then
			pcall(vise.native.call, "PED::SET_PED_MAX_MOVE_BLEND_RATIO", "h,f32->", ped, rate)
		else
			pcall(vise.native.call, "PED::_CLEAR_PED_MAX_MOVE_BLEND_RATIO", "h->", ped)
		end
	end
	-- Walks the player to the pickup spot and turns them to the desk, no teleport. False when they could not get there.
	COUNTER.walk_up = function(ped): boolean
		local spot = PICK_SPOT
		if not spot then return true end
		if CFG.kit_pickup_reverse == false then
			-- She stands a little further back than the spot the drill is placed from: there she walked against the desk, stopped 0.06 to 0.24 m short of it in
			-- every log and kept pushing. The drill itself stays where it is.
			local back = stand_back()
			spot = { x = PICK_SPOT.x + math.sin(PICK_SPOT.h) * back, y = PICK_SPOT.y - math.cos(PICK_SPOT.h) * back, z = PICK_SPOT.z, h = PICK_SPOT.h }
		end
		local function clock(): number return ANIM_STATE.clock or 0 end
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
		-- TASK::TASK_GO_STRAIGHT_TO_COORD: any distance, and she ends facing h. It takes one packed 80-byte struct
		-- (VISE docs, ped-flags-anims-tasks 5.3), handed over as ten 8-byte cells.
		local function walk_straight(x: number, y: number, h: number, pace: number?, slide: number?): ()
			local s = buffer.create(80)
			buffer.writef32(s, 0x00, x)
			buffer.writef32(s, 0x04, y)
			buffer.writef32(s, 0x08, spot.z)
			buffer.writef32(s, 0x10, pace or 1.0) -- 1 = normal walk
			buffer.writei32(s, 0x14, 8000) -- ms; 0 would cancel it silently
			buffer.writeu8(s, 0x18, 1) -- stop at the end
			buffer.writef32(s, 0x1C, slide or 0) -- metres before the end from which the game eases her onto the exact spot
			buffer.writef32(s, 0x20, h)
			local cells = {}
			for i = 0, 9 do
				cells[i + 1] = string.format("0x%08X%08X", buffer.readu32(s, i * 8 + 4), buffer.readu32(s, i * 8))
			end
			local ok, err = pcall(vise.native.call, "0xB0E190742894A84B", "h,u64,u64,u64,u64,u64,u64,u64,u64,u64,u64->", ped, table.unpack(cells))
			if not ok then log_("pickup: straight walk refused: " .. tostring(err)) end
		end
		-- Waits for a walk order: until done() or until she has stopped moving and turning. She gets time for the first step.
		local walked, speed = 0.0, 0.0
		local slow_from = math.clamp(CFG.kit_pickup_slow_from or 1.6, 0.2, 4.0)
		local slowest = math.clamp(CFG.kit_pickup_slowest or 0.4, 0.2, 1.0)
		local function pace_at(d: number): number return slowest + (1.0 - slowest) * math.clamp(d / slow_from, 0, 1) end
		local speeds, marks = {}, { 1.2, 0.9, 0.6, 0.3 } -- for the log: her real speed at these distances
		-- left(): metres still to walk; given, she gets slower the less is left
		local function wait_walk(done: () -> boolean, left: (() -> number)?): ()
			local t0, active, going = clock(), clock(), false
			local lx, ly = nat(N.GET_ENTITY_COORDS, ped, true)
			local lh = turn_left()
			while clock() - t0 < 10.0 and not done() do
				if left then
					local d = left()
					COUNTER.pace(ped, pace_at(d))
					while marks[1] and d <= marks[1] do
						table.insert(speeds, string.format("%.1f m: %.2f", table.remove(marks, 1) :: number, speed))
					end
				end
				local c = clock()
				vise.wait(0)
				local x, y = nat(N.GET_ENTITY_COORDS, ped, true)
				local h = turn_left()
				if type(x) == "number" and type(lx) == "number" then
					local step = math.sqrt((x - lx) ^ 2 + (y - ly) ^ 2)
					if step > 0.005 or math.abs(h - lh) > 0.01 then
						active, going = clock(), true
						walked += step
					end
					if clock() > c then speed += (step / (clock() - c) - speed) * 0.3 end
				end
				lx, ly, lh = x, y, h
				if clock() - active > (going and 0.35 or 1.5) then break end
			end
		end
		-- At the spot, or just past the closest she gets to it: stop there, never walk on to come back.
		-- The direction does not matter here, step 2 turns her.
		local closest = math.huge
		local function there(): boolean
			local d = away()
			closest = math.min(closest, d)
			return d <= 0.08 or (closest < 0.35 and d > closest + 0.02)
		end
		-- Coming from the side she first heads for a point behind the spot and curves in from there, so she already turns to
		-- the desk while walking. The pace of the order itself drops too, not only the cap.
		local curved = false
		local function walk_up_slowly(): ()
			local fx, fy = -math.sin(spot.h), math.cos(spot.h) -- towards the desk
			local x, y = nat(N.GET_ENTITY_COORDS, ped, true)
			local d = away()
			if type(x) == "number" and d > 0.3 and ((spot.x - x) * fx + (spot.y - y) * fy) / d < 0.87 then -- over 30 degrees off
				curved = true
				local back = math.clamp(d * 0.6, 0.35, 0.8)
				local vx, vy = spot.x - fx * back, spot.y - fy * back
				local function to_via(): number
					local px, py = nat(N.GET_ENTITY_COORDS, ped, true)
					return type(px) == "number" and math.sqrt((px - vx) ^ 2 + (py - vy) ^ 2) or 0
				end
				walk_straight(vx, vy, spot.h, pace_at(to_via() + back))
				wait_walk(function() return to_via() <= 0.25 end, function() return to_via() + back end)
			end
			closest = math.huge
			walk_straight(spot.x, spot.y, spot.h, pace_at(away()))
			if away() > slow_from * 0.5 then
				wait_walk(function() return away() <= slow_from * 0.5 end, away)
				walk_straight(spot.x, spot.y, spot.h, pace_at(away()))
			end
			if away() > slow_from * 0.25 then
				wait_walk(function() return away() <= slow_from * 0.25 end, away)
				walk_straight(spot.x, spot.y, spot.h, slowest)
			end
			wait_walk(there, away)
			nat(N.CLEAR_TASKS_SOFT, ped, false, false)
			COUNTER.pace(ped, nil)
		end
		-- load the clips while she walks, so she does not stand waiting for them at the desk
		local natural, walked_n = CFG.kit_pickup_reverse == false, 0.0
		for _, d in ipairs(natural and { "stand_enter", "stand_exit_withprop" } or { "stand_exit", "stand_enter_withprop" }) do
			nat(N.REQ_ANIM_DICT, j32("ambient@scenarios@carry@" .. (natural and "pickup" or "putdown") .. "@hammer@counter@male_a@average@" .. d))
		end
		nat(N.REQ_ANIM_DICT, j32(D_HD2))
		if natural then
			-- THE GAME WALKS HER. One order: walk there, stop, face the desk (TASK::TASK_GO_STRAIGHT_TO_COORD does all three). Nothing here touches her speed,
			-- position or direction, and an order is never cut off or given again while she moves: the slowed walk looked like gliding, and putting her
			-- onto the spot afterwards made her body jump in one frame (the user's recording, 2026-12-30, build .92).
			local function settle(limit: number): () -- until she stands still, turning included
				local t0, still, going = clock(), 0.0, false
				local lx, ly = nat(N.GET_ENTITY_COORDS, ped, true)
				local lh, lc = turn_left(), clock()
				while clock() - t0 < limit do
					vise.wait(0)
					watch(ped, "on the way to the desk")
					local x, y = nat(N.GET_ENTITY_COORDS, ped, true)
					local h, c = turn_left(), clock()
					local dt = c - lc
					if dt > 0 and type(x) == "number" and type(lx) == "number" then
						local step = math.sqrt((x - lx) ^ 2 + (y - ly) ^ 2)
						if step / dt > 0.04 or math.abs(math.atan2(math.sin(h - lh), math.cos(h - lh))) / dt > 0.08 then
							still, going = 0.0, true
							walked_n += step
						else
							still += dt
						end
						if still >= (going and 0.25 or 1.0) then return end
						lx, ly, lh, lc = x, y, h, c
					end
				end
			end
			local start = away()
			if start > 2.5 then -- the long way round the furniture first; the last stretch takes over while she walks
				walk_nav()
				local t0 = clock()
				while clock() - t0 < 10.0 and away() > 1.6 do vise.wait(0) end
			end
			local tries = 0
			repeat
				tries += 1
				if tries == 2 then walk_nav() settle(8.0) end -- something is in the way
				walk_straight(spot.x, spot.y, spot.h, 1.0, 0.25)
				settle(8.0)
			until away() <= 0.35 or tries >= 2
			local gap, off = away(), math.deg(turn_left())
			local px, py = nat(N.GET_ENTITY_COORDS, ped, true)
			local dx, dy = spot.x - (tonumber(px) or spot.x), spot.y - (tonumber(py) or spot.y)
			local ahead, side = dy * math.cos(spot.h) - dx * math.sin(spot.h), dx * math.cos(spot.h) + dy * math.sin(spot.h) -- the log only
			if gap <= 0.6 and math.abs(off) > 12.0 then
				-- did not turn all the way: her own turn, to its end
				pcall(vise.native.call, "TASK::TASK_TURN_PED_TO_FACE_COORD", "h,v3,i32->", ped,
					spot.x - math.sin(spot.h) * 5.0, spot.y + math.cos(spot.h) * 5.0, spot.z, 2500)
				settle(3.0)
			end
			log_(string.format("pickup: at the desk, started %.2f m away, walked %.2f m in %d order(s), stopped %.2f m and %.0f degrees off, now %.2f m and %.0f degrees; the spot was %.2f m ahead, %.2f m to her right, %.2f m back from the desk",
				start, walked_n, tries, gap, off, away(), math.deg(turn_left()), ahead, side, stand_back()))
			if away() > 0.6 then
				nat(N.CLEAR_TASKS_SOFT, ped, false, false)
				return false
			end
			return true
		end
		-- 1. always walk, however close she is; the last metre is a straight walk that ends facing the desk
		local start, near, how = away(), 0.25, "straight"
		if start > slow_from + 0.5 then
			walk_nav()
			wait_walk(function() return away() <= slow_from + 0.2 end)
		end
		if away() > 0.08 then walk_up_slowly() end
		local arrive = speed
		if away() > near then -- did not get there: once around the furniture
			how = "around"
			closest = math.huge
			walk_nav()
			wait_walk(there, away)
			COUNTER.pace(ped, nil)
		end
		if away() > near and away() <= 1.5 then -- too close for a step: one step back from the desk, then walk up
			how = "step back"
			walk_straight(spot.x + math.sin(spot.h) * 0.8, spot.y - math.cos(spot.h) * 0.8, spot.h)
			wait_walk(function() return false end)
			walk_up_slowly()
		end
		local left = away()
		nat(N.CLEAR_TASKS_SOFT, ped, false, false) -- the walk is over, it must not fight the turn or the animation
		if left > 0.6 then
			log_(string.format("pickup: could not reach the desk, %.2f m short (started %.2f m away, walked %.2f m)", left, start, walked))
			return false
		end
		-- 2. onto the exact spot and direction of the animation, in one eased movement right as she stops. (The game's own
		-- turn, TASK_ACHIEVE_HEADING, never turned her in any log.)
		local gap, off = away(), math.deg(turn_left())
		local function line_up(): ()
			local x0, y0, z0 = nat(N.GET_ENTITY_COORDS, ped, true)
			if type(x0) ~= "number" then return end
			local h0, dh = nat(N.GET_ENTITY_HEADING, ped) or spot.h, turn_left()
			local len, t0 = math.clamp(math.max(away() / 0.3, math.abs(dh) / 1.2), 0.15, 2.0), clock()
			while true do
				local k = math.min(1, (clock() - t0) / len)
				local s = k * k * (3 - 2 * k)
				nat(N.SET_COORDS, ped, x0 + (spot.x - x0) * s, y0 + (spot.y - y0) * s, z0 + (spot.z - z0) * s, false, false, false, 0.0)
				nat(N.SET_ENTITY_HEADING, ped, h0 + dh * s)
				if k >= 1 then break end
				vise.wait(0)
			end
		end
		-- 3. she must then stand there, exactly, for a short pause; if she still drifts off, line up again
		local pause = math.clamp(CFG.kit_pickup_pause or 0.35, 0.0, 3.0)
		local tries = 0
		repeat
			if away() > 0.01 or math.abs(turn_left()) > 0.01 then line_up() end
			tries += 1
			local t0 = clock()
			while clock() - t0 < pause do vise.wait(0) end
			local exact = away() <= 0.02 and math.abs(turn_left()) <= 0.02
		until exact or tries >= 3
		log_(string.format("pickup: at the desk (%s), started %.2f m away, walked %.2f m, arrived at %.2f m/s, stopped %.2f m and %.0f degrees off",
			how, start, walked, arrive, gap, off))
		log_(string.format("pickup: speed on the way in m/s: %s; curved in: %s", table.concat(speeds, ", "), tostring(curved)))
		log_(string.format("pickup: starting the animation %.3f m and %.1f degrees off the spot (lined up %d time(s))",
			away(), math.deg(turn_left()), tries))
		return true
	end
end
