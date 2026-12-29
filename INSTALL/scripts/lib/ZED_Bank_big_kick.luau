-- ============================================================================
-- ZED_BankHeist, GTA VI (single-player) + VISE. NOT a GTA V / FiveM script. See AI_MODDING_CONTEXT.md.
-- KICK RECORDER. The game's own door kick is engine code: no native starts it on a door the game seals, and the clip has no known name.
-- So the kick is recorded where it can be seen: the bone rotations of the player's skeleton while she kicks a normal door, read with
-- vise.memory (reads are checked by VISE and cannot crash the game). vise.anim.pose plays them back on doors that get our KICK DOOR prompt.
--   big_one.kick_recorder = true   record every kick with the game's BREAK OPEN (R) and write calls, handles and motion to vise.log
--   big_one.kick_replay = true     play the newest recording when KICK DOOR is pressed
-- Layout, build 1.0.2.1 (VISE docs re-deep/skeleton-pose, wardrobe-ped-models 1.3, core/include/vise/entity_pools.hpp):
--   ped pool  image+0xABB6918 -> { items +0, size +8, capacity +12 }; ped +0x30 type 3, +0x70 position in its 32 m sector, +0x7C sector
--   skeleton  *(*(ped+0xF0)+0x10): +0 bone array, +0x14 groups, +0x18 group pointers (u16 bones at +0x6C), +0x1D8 posed bones
--   bone      slot*0x30: rotation f32[4], position f32[4]; slot of each bone: i16 at array + posed*0x60 + 0x30
-- Seen in game 2026-12-30: calls, handles and tasks are logged; this skeleton path is wrong for the player, see skeleton() for the search.
-- UNVERIFIED: whether the search finds it, and how the replay looks.
-- ============================================================================
return function(E: any): ()
local CFG, N, SLOW, LOGN, log_, nat = E.CFG, E.N, E.SLOW, E.LOGN, E.log_, E.nat
local K = { ring = {}, out = {}, t = 0 } :: any
SLOW.KICK = K
local STEP, SLOTS, MAX_CHARS = 45, 256, 22000
local ABC = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+-"

local function mem(at: number, size: number): any
	if type(at) ~= "number" or at < 65536 then return nil end
	local ok, b = pcall((vise :: any).memory.read, at, size)
	return ok and b or nil
end
local function ptr(b: any, off: number): number return buffer.readu32(b, off + 4) * 4294967296 + buffer.readu32(b, off) end
local function clock(): number
	local ok, v = pcall(vise.native.call, "MISC::GET_GAME_TIMER", "->i32")
	return ok and tonumber(v) or 0
end
local function say(text: string): () K.out[#K.out + 1] = text end
local function wrap(a: number): number return (a + math.pi) % (2 * math.pi) - math.pi end
local function hex(h: any): string
	if type(h) ~= "string" then return tostring(h) end
	local s = ""
	for i = 1, #h do s = s .. string.format("%02X", string.byte(h, i)) end
	return s
end
local function fail(why: string): any
	if K.why ~= why then K.why = why say("kick recorder: " .. why) end
	return nil
end

-- The search below runs in small slices (one per tick): done in one go it cost 35 ms.
local function slice(): ()
	K.work = (K.work or 0) + 1
	if K.work % 24 == 0 then coroutine.yield() end
end
-- The player's CPed: the ped of the game's pool that stands where the player stands.
local function find_ped(): number?
	if not K.base then
		local ok, v = pcall(vise.native.call, "VISE::_GAME_IMAGE_BASE", "->u64")
		K.base = ok and tonumber(v) or nil
		if not K.base then return fail("no image base in this VISE build") end
	end
	local head = mem(K.base + 0xABB6918, 8)
	local pool = head and mem(ptr(head, 0), 16)
	if not pool then return fail("ped pool not readable") end
	local items, size, cap = ptr(pool, 0), buffer.readu32(pool, 8), buffer.readu32(pool, 12)
	if size ~= 0x100 or cap < 1 or cap > 8192 then return fail(string.format("ped pool looks different (size %d, capacity %d)", size, cap)) end
	local best, gap = nil, 0.6
	for i = 0, cap - 1, 16 do
		local n = math.min(16, cap - i)
		coroutine.yield()
		local x, y, z = K.x, K.y, K.z
		local b = mem(items + i * size, n * size)
		if b then
			for k = 0, n - 1 do
				local o = k * size
				if buffer.readu8(b, o + 0x30) == 3 then
					local wx = buffer.readf32(b, o + 0x70) + 32.0 * buffer.readi16(b, o + 0x7C)
					local wy = buffer.readf32(b, o + 0x74) + 32.0 * buffer.readi16(b, o + 0x7E)
					local d = math.abs(wx - x) + math.abs(wy - y) + math.abs(buffer.readf32(b, o + 0x78) - z) * 0.3
					if d < gap then best, gap = items + (i + k) * size, d end
				end
			end
		end
	end
	return best or fail("the player was not found in the ped pool")
end
-- Is there a skeleton at this address? Its bone groups must add up to the bone count VISE gives for her.
local function check(at: number, want: number): any
	slice()
	if at < 0x10000 or at > 0x7FFFFFFFFFFF or at % 8 ~= 0 then return nil end
	local st = mem(at, 0x1E0)
	if not st then return nil end
	local groups, posed, bones = buffer.readu32(st, 0x14), buffer.readu32(st, 0x1D8), 0
	if groups < 1 or groups > 56 or posed < 20 or posed > want then return nil end
	for g = 0, groups - 1 do
		local c = mem(ptr(st, 0x18 + g * 8) + 0x6C, 2)
		if not c then return nil end
		bones = bones + buffer.readu16(c, 0)
	end
	if bones ~= want then return nil end
	local array, n = ptr(st, 0), math.min(bones, 1024)
	local slots = mem(array + posed * 0x60 + 0x30, n * 2)
	if not slots then return nil end
	local map = {}
	for i = 0, n - 1 do
		local s = buffer.readi16(slots, i * 2)
		if s < -1 or s >= posed then return nil end
		if s >= 0 and s < SLOTS then map[s] = i end
	end
	return { state = at, array = array, posed = posed, bones = bones, map = map }
end
-- The documented path first. The player's went nowhere (log 2026-12-30), so then every pointer in her CPed is followed: one step, two
-- steps, and through +0x170 / +0x1A0, the fields the game's own lookup uses for its other kind of skeleton. Read only.
local function skeleton(ped: any): any
	local okc, want = pcall(vise.native.call, "VISE::_PED_BONE_COUNT", "h->i32", ped)
	want = okc and tonumber(want) or 0
	if want < 20 then return fail("VISE gives no bone count for the player") end
	K.cped = find_ped()
	if not K.cped then return nil end
	local head = mem(K.cped, 0x100)
	if not head then return fail("player not readable") end
	local function found(S: any, way: string): any
		say(string.format("kick recorder: skeleton found by %s, %d bones, %d posed", way, S.bones, S.posed))
		return S
	end
	local a = mem(ptr(head, 0xF0) + 0x10, 8)
	local S = a and check(ptr(a, 0), want)
	if S then return found(S, "ped+F0 +10") end
	local seen = {}
	local function scan(at: number, size: number, way: string): any
		if at < 0x10000 or at > 0x7FFFFFFFFFFF or at % 8 ~= 0 or seen[at] then return nil end
		if at >= K.base and at < K.base + 0xB06D000 then return nil end -- the exe itself: code tables, no objects
		seen[at] = true
		local b = mem(at, size)
		if not b then return nil end
		for o = 0, size - 8, 8 do
			local p = ptr(b, o)
			if p > 0x10000 and p < 0x7FFFFFFFFFFF and p % 8 == 0 and not (p >= K.base and p < K.base + 0xB06D000) and not seen["s" .. p] then
				seen["s" .. p] = true
				local T = check(p, want)
				if T then return found(T, string.format("%s +%X", way, o)) end
			end
		end
		return nil
	end
	for o = 0, 0xF8, 8 do
		local p = ptr(head, o)
		local T = check(p, want) or scan(p, 0x200, string.format("ped+%X", o))
		if T then return T end
		for _, f in { 0x170, 0x1A0 } do
			local q = p > 0x10000 and p < 0x7FFFFFFFFFFF and mem(p + f, 8)
			local U = q and scan(ptr(q, 0), 0x400, string.format("ped+%X +%X", o, f))
			if U then return U end
		end
	end
	local dump = {}
	for o = 0, 0xF8, 8 do dump[#dump + 1] = string.format("%X", ptr(head, o)) end
	say(string.format("kick recorder: ped 0x%X (%d bones, image 0x%X): %s", K.cped, want, K.base, table.concat(dump, " ")))
	return fail("no skeleton found, motion cannot be recorded; the search is off until the next start")
end
local function sample(ped: any, now: number, x: number, y: number, z: number, id: string): any
	local S = K.skel
	local st = S and mem(S.state, 8)
	local live = st and mem(S.state + 0x1D8, 4)
	if not live or ptr(st, 0) ~= S.array or buffer.readu32(live, 0) ~= S.posed then
		K.ring, K.skel = {}, nil
		if K.dead or (K.retry or 0) > now then return nil end
		if type(coroutine) ~= "table" then K.dead = true return fail("no coroutines in this Luau") end
		K.job = coroutine.create(function() return skeleton(ped) end)
		return nil
	end
	local parts, left = {}, math.min(S.posed, SLOTS)
	for p = 0, 3 do
		local n = math.min(left - p * 64, 64)
		if n <= 0 then break end
		local b = mem(S.array + p * 64 * 0x30, n * 0x30)
		if not b then K.skel = nil return nil end
		parts[p] = b
	end
	return { t = now, parts = parts, n = left, x = x, y = y, z = z, h = tonumber(nat(N.GET_ENTITY_HEADING, ped)) or 0.0, ratio = tonumber(nat(N.DOOR_GET_RATIO, id)) or 0.0 }
end
local function rot(s: any, slot: number): (number, number, number, number)
	local b, o = s.parts[slot // 64], (slot % 64) * 0x30
	return buffer.readf32(b, o), buffer.readf32(b, o + 4), buffer.readf32(b, o + 8), buffer.readf32(b, o + 12)
end
local function pos(s: any, slot: number): (number, number, number)
	local b, o = s.parts[slot // 64], (slot % 64) * 0x30 + 16
	return buffer.readf32(b, o), buffer.readf32(b, o + 4), buffer.readf32(b, o + 8)
end

-- 12 bits per number, two letters. Rotations -1..1, positions -2..2 m.
local function put(v: number, span: number): string
	local q = v == v and math.floor((math.max(-span, math.min(span, v)) / span + 1) * 2047.5 + 0.5) or 2048
	return string.sub(ABC, q // 64 + 1, q // 64 + 1) .. string.sub(ABC, q % 64 + 1, q % 64 + 1)
end
local BACK = {}
for i = 1, 64 do BACK[string.byte(ABC, i)] = i - 1 end
local function get(s: string, at: number, span: number): number
	return ((BACK[string.byte(s, at)] * 64 + BACK[string.byte(s, at + 1)]) / 2047.5 - 1) * span
end

-- Which way a ped faces to look at the door from its side.
local function facing(m: any, x: number, y: number): number
	local q = SLOW.cards.pos[m.door_id] or m
	local fx, fy = -math.sin(m.h or 0), math.cos(m.h or 0)
	local side = ((x - q.x) * fx + (y - q.y) * fy) >= 0 and 1 or -1
	return math.atan2(fx * side, -fy * side)
end

local function finish(): ()
	local R = K.rec
	K.rec = nil
	local from = math.max(R.press - STEP, R.hit - 1600)
	local list = {}
	for _, s in R.list do if s.t >= from then list[#list + 1] = s end end
	if #list < 8 then say(string.format("kick recorder: only %d pictures of the kick at %s, not stored", #list, R.name)) return end
	local S, move, shift = R.skel, {}, {}
	for slot, bone in S.map do
		if slot < list[1].n then
			local ax, ay, az, aw = rot(list[1], slot)
			local px, py, pz = pos(list[1], slot)
			local most, far, good = 0.0, 0.0, true
			for _, s in list do
				local bx, by, bz, bw = rot(s, slot)
				local len = bx * bx + by * by + bz * bz + bw * bw
				if not (len > 0.9 and len < 1.1) then good = false break end
				most = math.max(most, 1.0 - math.min(1.0, math.abs(ax * bx + ay * by + az * bz + aw * bw)))
				local cx, cy, cz = pos(s, slot)
				far = math.max(far, math.abs(cx - px), math.abs(cy - py), math.abs(cz - pz))
			end
			if good and most > 0.00005 then move[#move + 1] = { slot = slot, bone = bone, by = most } end
			if good and far > 0.005 and far < 2.0 then shift[#shift + 1] = { slot = slot, bone = bone, by = far } end
		end
	end
	table.sort(move, function(a, b) return a.by > b.by end)
	table.sort(shift, function(a, b) return a.by > b.by end)
	local np = math.min(#shift, 6)
	local nr = math.min(#move, 80, math.floor((MAX_CHARS / #list - np * 6) / 8))
	if nr < 10 then say(string.format("kick recorder: only %d bones moved at %s, not stored (skeleton 0x%X)", #move, R.name, S.state)) return end
	local out = { v = 1, door = R.name, bones = {}, pbones = {}, t = {}, hit = R.hit - list[1].t, count = S.bones, turn = 0.0, data = "" } :: any
	for i = 1, nr do out.bones[i] = move[i].bone end
	for i = 1, np do out.pbones[i] = shift[i].bone end
	local text = {}
	for f, s in list do
		out.t[f] = s.t - list[1].t
		for i = 1, nr do
			local a, b, c, d = rot(s, move[i].slot)
			text[#text + 1] = put(a, 1) .. put(b, 1) .. put(c, 1) .. put(d, 1)
		end
		for i = 1, np do
			local a, b, c = pos(s, shift[i].slot)
			text[#text + 1] = put(a, 2) .. put(b, 2) .. put(c, 2)
		end
	end
	out.data = table.concat(text)
	out.turn = wrap(list[1].h - facing(R.m, list[1].x, list[1].y))
	K.tape, K.play_tape = out, nil
	local ok, kept = pcall(vise.storage.set, "zed_big_kick", out)
	local a, b = list[1], list[#list]
	say(string.format("kick recorder: STORED, %s, %d pictures in %d ms, door gives way at %d ms, %d bones (%d move) + %d positions, saved: %s",
		R.name, #list, out.t[#list], out.hit, nr, #move, np, tostring(ok and kept)))
	say(string.format("kick tape: she moved %.2f, %.2f, %.2f and turned %.2f, stood %.2f m from the door, turned %.2f away from it", b.x - a.x, b.y - a.y, b.z - a.z,
		wrap(b.h - a.h), math.sqrt((a.x - R.m.x) ^ 2 + (a.y - R.m.y) ^ 2), out.turn))
	say("kick tape times: " .. table.concat(out.t, ","))
	say("kick tape bones: " .. table.concat(out.bones, ","))
	say("kick tape positions: " .. table.concat(out.pbones, ","))
	for i = 1, #out.data, 240 do say(string.format("kick tape data %03d: %s", (i - 1) // 240 + 1, string.sub(out.data, i, i + 239))) end
end

-- Which numbered tasks run on her. The numbers have no names here; the ones that appear with the kick are the kick.
local function tasks(ped: any, now: number, count: number): ()
	K.on = K.on or {}
	for _ = 1, count do
		K.task = ((K.task or -1) + 1) % 512
		local ok, v = pcall(vise.native.call, "TASK::GET_IS_TASK_ACTIVE", "h,i32->b", ped, K.task)
		if not ok then K.no_tasks = true say("kick recorder: GET_IS_TASK_ACTIVE failed: " .. tostring(v)) return end
		if (v == true) ~= (K.on[K.task] == true) then
			K.on[K.task] = v == true or nil
			if K.press then say(string.format("kick call: %+d ms GET_IS_TASK_ACTIVE(%d) = %s", now - K.press, K.task, tostring(v))) end
		end
		if K.task == 511 then K.swept = true end
	end
end
local function watch(ped: any, m: any, now: number): ()
	local id = m.door_id
	local said = K.said
	local function note(name: string, v: any): ()
		local s = tostring(v)
		if said[name] ~= s then said[name] = s say(string.format("kick call: %+d ms %s = %s", now - K.press, name, s)) end
	end
	local function ask(name: string, sig: string, ...): ()
		local ok, v = pcall(vise.native.call, name, sig, ...)
		if ok then note(name, v) else note(name, "failed: " .. tostring(v)) end
	end
	note("DOOR_IS_LOCKED", nat(N.DOOR_IS_LOCKED, id))
	note("DOOR_GET_RATIO", string.format("%.1f", tonumber(nat(N.DOOR_GET_RATIO, id)) or 0.0))
	ask("PED::IS_PED_OPENING_DOOR", "h->b", ped)
	ask("OBJECT::_IS_PED_USING_DOOR", "u64->b", id)
	if not K.no_tasks then tasks(ped, now, 64) end
end

-- The door loop saw a door give way that was not opened by us.
function K.hit(ped: any, m: any): ()
	if CFG.kick_recorder ~= true or K.rec then return end
	local now = clock()
	if not K.press or now - K.press > 3000 then
		say("kick recorder: " .. SLOW.door_name(m.door_id) .. " gave way without BREAK OPEN (R): not recorded as a kick")
		return
	end
	say(string.format("kick call: %+d ms the door gives way: %s", now - K.press, SLOW.door_name(m.door_id)))
	if not K.skel or #K.ring < 4 then say("kick recorder: no motion recorded (skeleton not readable)") return end
	local list = {}
	for _, s in K.ring do list[#list + 1] = s end
	K.rec = { m = m, name = SLOW.door_name(m.door_id), hit = now, press = K.press, stop = now + 700, list = list, skel = K.skel }
end

function K.stop(ped: any): ()
	K.now = nil
	pcall((vise :: any).anim.pose.clear, ped)
end
-- Plays the recording; on_hit runs when the foot reaches the door. False: nothing to play, open the door the plain way.
function K.play(ped: any, m: any, x: number, y: number, on_hit: any): boolean
	if CFG.kick_replay == false or K.now then return false end
	if not K.tape then
		local ok, had = pcall(vise.storage.get, "zed_big_kick")
		K.tape = ok and type(had) == "table" and had.v == 1 and type(had.data) == "string" and had or nil
	end
	local T = K.tape
	if not T then say("kick replay: nothing recorded yet, kick a normal door with BREAK OPEN first") return false end
	if not K.play_tape then
		local frames, at = {}, 1
		local ok = pcall(function()
			for f = 1, #T.t do
				local row = {}
				for _ = 1, #T.bones * 4 do row[#row + 1] = get(T.data, at, 1) at = at + 2 end
				for _ = 1, #T.pbones * 3 do row[#row + 1] = get(T.data, at, 2) at = at + 2 end
				frames[f] = row
			end
		end)
		if not ok then K.tape = nil say("kick replay: the stored recording is damaged") return false end
		local rows, by = {}, {}
		for _, bone in T.bones do
			local r = { bone = bone, rot = { x = 0, y = 0, z = 0, w = 1 } }
			rows[#rows + 1] = r
			by[bone] = r
		end
		for _, bone in T.pbones do
			if not by[bone] then
				by[bone] = { bone = bone }
				rows[#rows + 1] = by[bone]
			end
			by[bone].pos = { x = 0, y = 0, z = 0 }
		end
		K.play_tape = { frames = frames, rows = rows, by = by }
	end
	nat(N.SET_ENTITY_HEADING, ped, (facing(m, x, y) + (tonumber(T.turn) or 0.0)) % (2 * math.pi))
	K.now = { from = clock(), f = 1, m = m, on_hit = on_hit }
	if not K.play_tick(ped) then return false end
	K.now.begun = true
	say(string.format("kick replay: %s, recording of %s", SLOW.door_name(m.door_id), tostring(T.door)))
	return true
end
function K.play_tick(ped: any): boolean
	local P, T, B = K.now, K.tape, K.play_tape
	local t, last = clock() - P.from, T.t[#T.t]
	if t >= T.hit and P.on_hit then
		local fn = P.on_hit
		P.on_hit = nil
		pcall(fn)
	end
	if t >= last or t < 0 then
		local fn = P.on_hit
		K.stop(ped)
		if fn then pcall(fn) end
		return true
	end
	while P.f < #T.t - 1 and T.t[P.f + 1] <= t do P.f = P.f + 1 end
	local a, b = B.frames[P.f], B.frames[P.f + 1]
	local k = math.max(0.0, math.min(1.0, (t - T.t[P.f]) / math.max(1, T.t[P.f + 1] - T.t[P.f])))
	for i = 1, #T.bones do
		local o, r = (i - 1) * 4, B.rows[i].rot
		local same = a[o + 1] * b[o + 1] + a[o + 2] * b[o + 2] + a[o + 3] * b[o + 3] + a[o + 4] * b[o + 4] >= 0 and 1 or -1
		local qx, qy = a[o + 1] * (1 - k) + b[o + 1] * k * same, a[o + 2] * (1 - k) + b[o + 2] * k * same
		local qz, qw = a[o + 3] * (1 - k) + b[o + 3] * k * same, a[o + 4] * (1 - k) + b[o + 4] * k * same
		local len = math.max(0.001, math.sqrt(qx * qx + qy * qy + qz * qz + qw * qw))
		r.x, r.y, r.z, r.w = qx / len, qy / len, qz / len, qw / len
	end
	for i = 1, #T.pbones do
		local o, r = #T.bones * 4 + (i - 1) * 3, B.by[T.pbones[i]].pos
		r.x, r.y, r.z = a[o + 1] * (1 - k) + b[o + 1] * k, a[o + 2] * (1 - k) + b[o + 2] * k, a[o + 3] * (1 - k) + b[o + 3] * k
	end
	-- in within 0.12 s, out over the last 0.25 s; ttl: the pose ends by itself should this script stop
	local weight = math.max(0.02, math.min(1.0, t / 120, (last - t) / 250))
	local ok, done, why = pcall((vise :: any).anim.pose.set_many, ped, B.rows, { weight = weight, ttl = 250 })
	if not ok or done ~= true then
		say("kick replay: the pose was refused: " .. tostring(ok and why or done))
		local fn = P.begun and P.on_hit -- refused at the very start: play() answers false and the caller opens the door
		K.stop(ped)
		if fn then pcall(fn) end
		return false
	end
	return true
end

function K.tick(ped: any, x: number, y: number, z: number): ()
	for _ = 1, 2 do
		if #K.out == 0 then break end
		LOGN.n = 0
		log_(table.remove(K.out, 1))
	end
	if K.now then K.play_tick(ped) return end
	if CFG.kick_recorder ~= true then return end
	local C, m, near = SLOW.cards, K.rec and K.rec.m, 2.4
	if not m then
		for _, o in C.doors do
			local id = o.door_id
			local q = C.pos[id] or o
			local d = math.sqrt((x - q.x) ^ 2 + (y - q.y) ^ 2)
			if d < near and math.abs(z - o.z) < 1.8 and C.shut[id] and not C.open[id] and not (C.forced and C.forced[id]) and not SLOW.SEALED[id]
				and SLOW.door_rule(id).kick ~= false then m, near = o, d end
		end
	end
	if not m then
		if #K.ring > 0 then K.ring = {} end
		K.press = nil
		return
	end
	local now = clock()
	K.x, K.y, K.z = x, y, z
	if K.job then
		local okj, S = coroutine.resume(K.job)
		if not okj then K.job, K.dead = nil, true say("kick recorder: search failed: " .. tostring(S))
		elseif coroutine.status(K.job) == "dead" then
			K.job, K.skel, K.retry = nil, S, now + 5000
			if not S then K.dead = true end
		end
	end
	if not K.swept and not K.no_tasks then tasks(ped, now, 16) end
	local okk, r = pcall(vise.input.just_pressed, "R")
	if okk and r == true and not K.rec then
		K.press, K.said = now, {}
		local rec = SLOW.DESP.by and SLOW.DESP.by[m.door_id]
		say(string.format("kick call: BREAK OPEN pressed at %s, door object %s model %s, player %s, at %.2f, %.2f, %.2f heading %.2f", SLOW.door_name(m.door_id),
			hex(rec and rec.e), tostring(rec and rec.model), hex(ped), x, y, z, tonumber(nat(N.GET_ENTITY_HEADING, ped)) or 0.0))
	end
	if K.press and now - K.press < 3500 then watch(ped, m, now) elseif not K.rec then K.press = nil end
	if K.job or K.dead then return end
	if now - (K.t or 0) >= STEP or now < (K.t or 0) then
		K.t = now
		local s = sample(ped, now, x, y, z, m.door_id)
		if s then
			if K.rec then K.rec.list[#K.rec.list + 1] = s else
				K.ring[#K.ring + 1] = s
				if #K.ring > 60 then table.remove(K.ring, 1) end
			end
		end
	end
	if K.rec and now >= K.rec.stop then finish() K.ring, K.press = {}, nil end
end
end
