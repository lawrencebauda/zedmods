-- ============================================================================
-- ZED_Bank BIG ONE: DOOR ESP - the list of every door with its state, and finding doors of the game that are not in the list (door_esp* in the settings).
--   SLOW.DESP  the list; ZED_RuntimeCopDeployments.luau draws it        SLOW.door_reg_*  reads the game's own door register (read only)
-- Adapted (changed) from Bank Heist Mod v1.1.0 by SIEMIPIER (https://github.com/SIEMIPIER/Bank-Heist-Mod). GTA VI + VISE only, see AI_MODDING_CONTEXT.md.
-- A part of the Big One: only ZED_BigHeist.luau loads it, with E = what the adapter hands over. SLOW, CFG and N are the Big One's OWN
-- tables (settings: big_one in ZED_Settings.luau), not the ones of the eight small banks. Everything here hangs on SLOW, so the parts
-- call each other through it: SLOW.door_name(id), SLOW.cards.have, ...
-- ============================================================================
return function(E: any): ()
local ACQ = E.ACQ
local CFG = E.CFG
local LOGN = E.LOGN
local N = E.N
local SLOW = E.SLOW
local dist = E.dist
local log_ = E.log_
local nat = E.nat

-- Door ESP (big_one.door_esp): EVERY known door of the Big One, not only the card doors.
--   D1..D25 = the heist doors, X1..X77 = the other doors of the building: the names in big_one.doors (settings file);
--   V1 = the basement vault; X78.. = any further door the scan finds in the game's own door registry (see door_reg_*).
-- LOCKED / UNLOCKED / OPEN is read live from the game. "offset" = middle of the real door object minus its mark in heist_marks.
SLOW.DESP = { list = {}, all = nil, by = {}, models = {}, kind = 0, wait = 0, extra = 0, passes = 0 } :: any
function SLOW.door_near(x: number, y: number): boolean
	return (x + 966) ^ 2 + (y + 1242) ^ 2 < 6400
end
function SLOW.door_esp_build(): ()
	local D = SLOW.DESP
	D.all = {}
	local ok, marks = SLOW.heist_data("heist_marks")
	if not ok or type(marks) ~= "table" then marks = {} end
	local number = {}
	for n, d in (type(CFG.doors) == "table" and CFG.doors or {}) do if type(d) == "table" and d.id then number[d.id] = n end end
	local free = 0
	for _, n in number do free = math.max(free, n) end
	local function add(id: string, name: string, m: any, kind: string): any
		local rec = { id = id, name = name, m = m, kind = kind }
		D.all[#D.all + 1], D.by[id] = rec, rec
		return rec
	end
	for _, m in marks do
		if type(m) == "table" and m.kind == "door_obj" and type(m.x) == "number" and type(m.door_id) == "string"
			and #m.door_id > 3 and m.door_id ~= "0x0000000000000000" and not D.by[m.door_id] then
			if type(m.model) == "string" and #m.model > 3 then D.models[string.upper(string.sub(m.model, 3))] = true end
			local n = number[m.door_id]
			if not n then free += 1 n = free end
			local r = SLOW.door_listed(m.door_id)
			SLOW.door_mark(m)
			add(m.door_id, r and type(r.name) == "string" and r.name or "D" .. n, m, r and not SLOW.door_modded(r) and "game" or SLOW.CARD_NAME[m.role or ""] and "card" or "free")
		end
	end
	for _, m in SLOW.door_own(marks) do
		local r = SLOW.door_listed(m.door_id)
		add(m.door_id, r and type(r.name) == "string" and r.name or "D" .. (number[m.door_id] or 0), m, "card")
	end
	for _, m in marks do
		if type(m) == "table" and m.kind == "s6_charge" and type(m.x) == "number" then
			D.models["35B017BFD2270403"] = true
			add(SLOW.BANG.id, "V1", { x = m.x, y = m.y, z = m.z, h = m.h, model = "0x35B017BFD2270403" }, "vault")
			break
		end
	end
	-- modded = false: the door stays the way the game has it, the ESP only shows it
	for _, d in (type(CFG.doors) == "table" and CFG.doors or {}) do
		if type(d) == "table" and not SLOW.door_modded(d) and type(d.id) == "string" and not D.by[d.id] and type(d.x) == "number" and type(d.y) == "number" and type(d.z) == "number" then
			add(d.id, type(d.name) == "string" and d.name or "X", { x = d.x, y = d.y, z = d.z, h = tonumber(d.h) or 0.0, center = true }, "game")
		end
	end
end
-- What opens the door while it is locked. Kicking is the game's own action on any locked card door; the vault only takes the charge.
function SLOW.door_opens(rec: any): (string, boolean)
	if rec.kind == "vault" then return "CHARGE ONLY", false end
	if rec.kind == "new" then return SLOW.door_kickable(rec.flags) and "KICK / NOT IN LIST" or "SEALED / NOT IN LIST", false end
	if rec.kind == "game" then -- second value: can it be opened without a card (orange instead of red in the ESP)
		local kick = SLOW.door_rule(rec.id).kick ~= false
		return kick and "KICK" or "SEALED", kick
	end
	if rec.kind ~= "card" then return "NO KEY", false end
	local r, how = SLOW.door_rule(rec.id), {}
	if r.button then
		local asks = r.locked ~= false and r.keycard ~= false and not SLOW.cards.open[rec.id]
		return asks and (rec.m.role == "any" and "ANY CARD" or rec.m.role == "card2" and "SERVER CARD" or "SEC CARD") .. " AT THE SWITCH" or "THE GAME'S SWITCH", not asks
	end
	if SLOW.door_words(r) then
		local open = string.upper(SLOW.door_words(r))
		if not SLOW.door_need(r) or SLOW.cards.open[rec.id] then return "PROMPT: " .. open, true end
		return (r.keycard ~= false and (rec.m.role == "any" and "ANY CARD" or rec.m.role == "card2" and "SERVER CARD" or "SEC CARD") or "LOCKED") .. ", THEN " .. open, r.snap_gun ~= false or r.kick ~= false
	end
	if r.keycard ~= false then how[#how + 1] = rec.m.role == "any" and "ANY CARD" or rec.m.role == "card2" and "SERVER CARD" or "SEC CARD" end
	if r.snap_gun ~= false then how[#how + 1] = "SNAP" end
	if r.kick ~= false then how[#how + 1] = "KICK" end
	if SLOW.door_rams(r) then how[#how + 1] = "RAM" end
	if #how == 0 then how[1] = "NOTHING" end
	return table.concat(how, " / "), r.snap_gun ~= false or r.kick ~= false or SLOW.door_rams(r)
end
-- Ties a door object to its line. Only objects whose MODEL is a known bank door model may be asked for a door id: the VISE
-- docs warn that _GET_DOOR_FROM_ENTITY can fault on an object that is not a door.
function SLOW.door_claim(e: any): ()
	local D = SLOW.DESP
	if e == nil or not vise.native.handle_valid(e) then return end
	local model = tostring(nat(N.GET_ENTITY_MODEL, e))
	if not D.models[string.upper(string.sub(model, 3))] then return end
	local id = nat(N.DOOR_FROM_ENTITY, e)
	if type(id) ~= "string" or id == "0x0000000000000000" then return end
	id = "0x" .. string.upper(string.sub(id, 3))
	local rec = D.by[id]
	if rec then SLOW.door_bind(rec, e, model) end
end
-- Remembers the object of a door and where the middle of its model is.
function SLOW.door_bind(rec: any, e: any, model: string): ()
	if rec.e ~= e then
		rec.e, rec.model = e, model
		local lo, hi = buffer.create(32), buffer.create(32)
		if pcall(vise.native.call, "0x2FAB58182347222A", "u64,buf,buf->", model, lo, hi) then
			rec.lo = { buffer.readf32(lo, 0), buffer.readf32(lo, 4), buffer.readf32(lo, 8) }
			rec.hi = { buffer.readf32(hi, 0), buffer.readf32(hi, 4), buffer.readf32(hi, 8) }
			rec.mid = { (buffer.readf32(lo, 0) + buffer.readf32(hi, 0)) / 2, (buffer.readf32(lo, 4) + buffer.readf32(hi, 4)) / 2,
				(buffer.readf32(lo, 8) + buffer.readf32(hi, 8)) / 2 }
		end
	end
	-- compare the handle point of the settings list with the real door model
	if rec.lo and not rec.told and rec.kind ~= "vault" then
		rec.told = true
		local r = SLOW.door_listed(rec.id)
		local hx = math.abs(rec.lo[1]) > math.abs(rec.hi[1]) and rec.lo[1] + 0.1 or rec.hi[1] - 0.1
		local wx, wy, wz = nat(N.OFFSET_IN_WORLD, e, hx, (rec.lo[2] + rec.hi[2]) / 2, rec.lo[3] + 1.0)
		local g = r and r.handle
		if type(wx) == "number" and type(wy) == "number" and type(wz) == "number" and math.abs(tonumber(nat(N.DOOR_GET_RATIO, rec.id)) or 0.0) < 0.02
			and not (type(g) == "table" and dist(wx, wy, wz, tonumber(g[1]) or 0, tonumber(g[2]) or 0, tonumber(g[3]) or 0) < 0.15) then
			LOGN.n = 0
			log_(string.format("doors: handle of %s: the door model puts it at { %.2f, %.2f, %.2f }", tostring(rec.name), wx, wy, wz))
		end
	end
end
-- One listed door every 6 frames: its model next to its mark, else what the ray from the mark hits (the 45 m bulk scan matched none).
function SLOW.door_esp_find(ped, x: number, y: number, z: number): ()
	local D = SLOW.DESP
	if SLOW.FR.n % 6 ~= 0 then return end
	for _ = 1, #D.all do
		D.next = (D.next or 0) % #D.all + 1
		local rec = D.all[D.next]
		local m = rec.m
		if not rec.e and type(m.model) == "string" and #m.model > 3 and dist(x, y, z, m.x, m.y, m.z) < 45.0 then
			SLOW.door_claim(nat(N.CLOSEST_OBJ, m.x, m.y, m.z, 2.6, m.model, "0x0000000000000000", false))
			if not rec.e then
				local h = tonumber(m.h) or 0.0
				SLOW.door_claim((SLOW.ray(ped, m.x, m.y, m.z + 0.3, m.x - math.sin(h) * 4, m.y + math.cos(h) * 4, m.z + 0.3)))
			end
			return
		end
	end
end
-- DOOR SCAN. Every door of the map stands in one registry of the game (VISE docs, re-deep/world-doors-1.0.2.1.md): door id ->
-- record with the lock flags and the object. It is only READ here, with vise.memory; no door native is called on unknown objects.
-- Layout of build 1.0.2.1: count block at image+0x7C22880, object pool pointer at image+0xABBE2E8.
SLOW.REG = { wait = 60 } :: any
function SLOW.door_kickable(flags: number?): boolean
	-- all of 0x10C0 must be set: kickable doors read 0x..1FC3 far away and 0x..10C3 close by. A single stray bit (0x01000201) is not enough.
	return flags ~= nil and bit32.band(flags, 0x10C0) == 0x10C0
end
function SLOW.mem(at: number, size: number): any
	local ok, b = pcall((vise :: any).memory.read, at, size)
	return ok and b or nil
end
function SLOW.mem_ptr(b: any, off: number): number
	return buffer.readu32(b, off + 4) * 4294967296 + buffer.readu32(b, off)
end
-- Starts one pass around a point. by_key = the player asked for it: every door in the sphere is written to the log.
function SLOW.door_reg_start(x: number, y: number, z: number, radius: number, by_key: boolean): boolean
	local R = SLOW.REG
	if R.off then return false end
	if not R.base then
		local ok, v = pcall(vise.native.call, "VISE::_GAME_IMAGE_BASE", "->u64")
		R.base = ok and type((vise :: any).memory) == "table" and tonumber(v) or nil
	end
	local head = R.base and SLOW.mem(R.base + 0x7C22880, 16)
	local pool = R.base and SLOW.mem(R.base + 0xABBE2E8, 8)
	local groups, count = head and buffer.readu32(head, 0) or 0, head and buffer.readu32(head, 4) or 0
	local first = head and SLOW.mem_ptr(head, 8) or 0
	local ph = pool and SLOW.mem(SLOW.mem_ptr(pool, 0), 0x38)
	if groups < 1 or groups > 65536 or bit32.band(groups, groups - 1) ~= 0 or count > groups * 16 or first < 65536 or not ph then
		R.off = true
		LOGN.n = 0
		log_(string.format("doors: SCAN UNAVAILABLE in this game / VISE build (image base %s, %d groups, %d doors)", tostring(R.base), groups, count))
		return false
	end
	R.items, R.stride, R.cap = SLOW.mem_ptr(ph, 0), buffer.readu32(ph, 8), buffer.readu32(ph, 12)
	R.slots, R.mask = SLOW.mem_ptr(ph, 0x28), buffer.readu32(ph, 0x30)
	local list = {}
	for g = 0, groups - 1, 15 do
		local n = math.min(15, groups - g)
		local b = SLOW.mem(first + g * 0x110, n * 0x110)
		if b then
			for k = 0, n - 1 do
				for i = 0, 15 do
					local ctrl, at = buffer.readu8(b, k * 0x110 + i), k * 0x110 + 16 + i * 16
					local lo = buffer.readu32(b, at)
					if ctrl < 128 and ctrl == bit32.band(lo, 0x7F) then
						list[#list + 1] = { lo = lo, hi = buffer.readu32(b, at + 4), rec = SLOW.mem_ptr(b, at + 8) }
					end
				end
			end
		end
	end
	R.list, R.at, R.hits, R.key = list, 0, {}, by_key
	R.x, R.y, R.z, R.r = x, y, z, radius
	return true
end
function SLOW.door_reg_step(ped, x: number, y: number, z: number): ()
	local R, D = SLOW.REG, SLOW.DESP
	-- one waiting door per frame: find its object, then its middle, heading and (new doors) the line for the settings file
	local rec = R.queue and table.remove(R.queue)
	if rec then SLOW.door_reg_bind(rec) end
	if not R.list then
		if R.off or CFG.door_scan_auto == false then return end
		R.wait -= 1
		if R.wait > 0 then return end
		R.wait = 300
		if CFG.door_scan_auto ~= false and SLOW.door_near(x, y) then SLOW.door_reg_start(x, y, z, tonumber(CFG.door_esp_range) or 80.0, false) end
		return
	end
	for _ = 1, 120 do
		if R.at >= #R.list then break end
		R.at += 1
		local d = R.list[R.at]
		local b = d.rec > 65536 and SLOW.mem(d.rec, 0x38)
		if b and buffer.readu32(b, 0x10) == d.lo and buffer.readu32(b, 0x14) == d.hi then
			local h = buffer.readu32(b, 0x2C)
			local idx = bit32.band(h, 0x1FFFF)
			local slot = idx < R.cap and SLOW.mem(R.slots + idx * 4, 4)
			local word = slot and buffer.readu32(slot, 0) or 0
			if slot and bit32.band(word, R.mask) == R.mask and bit32.band(word, 0x07FE0000) == bit32.band(h, 0xFFFE0000) then
				local o = SLOW.mem(R.items + idx * R.stride, 0x80)
				if o and buffer.readu8(o, 0x30) == 4 then
					local ox = buffer.readf32(o, 0x70) + 32.0 * buffer.readi16(o, 0x7C)
					local oy = buffer.readf32(o, 0x74) + 32.0 * buffer.readi16(o, 0x7E)
					local oz = buffer.readf32(o, 0x78)
					if dist(R.x, R.y, R.z, ox, oy, oz) <= R.r then
						R.hits[#R.hits + 1] = { id = string.format("0x%08X%08X", d.hi, d.lo), x = ox, y = oy, z = oz, flags = buffer.readu32(b, 0x34) }
					end
				end
			end
		end
	end
	if R.at < #R.list then return end
	-- pass finished
	local total, new, known = #R.list, 0, 0
	R.list = nil
	R.queue = R.queue or {}
	if not R.names then
		local ok, had = pcall(vise.storage.get, "zed_big_door_names")
		R.names = ok and type(had) == "table" and had or {}
	end
	local top = 0
	for _, n in R.names do top = math.max(top, tonumber(n) or 0) end
	for _, d in (type(CFG.doors) == "table" and CFG.doors or {}) do
		if type(d) == "table" and type(d.name) == "string" then top = math.max(top, tonumber(string.match(d.name, "^X(%d+)$")) or 0) end
	end
	local saved = false
	for _, hit in R.hits do
		local r = D.by[hit.id]
		if not r and (R.key or (hit.x + 966) ^ 2 + (hit.y + 1242) ^ 2 < 2500) then
			if not R.names[hit.id] then top += 1 R.names[hit.id] = top saved = true end
			r = { id = hit.id, name = "X" .. tostring(R.names[hit.id]), kind = "new", fresh = true, m = { x = hit.x, y = hit.y, z = hit.z + 1.0, h = 0.0, center = true } }
			D.all[#D.all + 1], D.by[hit.id] = r, r
			D.extra += 1
			new += 1
		end
		if r then
			known += 1
			r.flags, r.ox, r.oy, r.oz = hit.flags, hit.x, hit.y, hit.z
			if R.key then r.report = true end
			if (not r.e or r.report) and not table.find(R.queue, r) then table.insert(R.queue, r) end
		end
	end
	if saved then pcall(vise.storage.set, "zed_big_door_names", R.names) end
	D.passes += 1
	if R.key or new > 0 then
		LOGN.n = 0
		log_(string.format("doors: SCAN of %.0f m around %.1f, %.1f, %.1f: %d door(s), %d new (the game knows %d on the map)", R.r, R.x, R.y, R.z, #R.hits, new, total))
	end
	if R.key then ACQ.tell("Door scan", string.format("%d doors within %d m, %d new", #R.hits, R.r, new), false, string.format("Door scan: %d doors, %d new. The list is in vise.log.", #R.hits, new)) end
end
function SLOW.door_reg_bind(rec: any): ()
	local ok, e = pcall(vise.native.call, "VISE::_POOL_FIND_NEAREST", "i32,f32,f32,f32,f32->h", 2, rec.ox, rec.oy, rec.oz, 0.1)
	if ok and e ~= nil and vise.native.handle_valid(e) then
		SLOW.door_bind(rec, e, tostring(nat(N.GET_ENTITY_MODEL, e)))
		if rec.m.center and rec.kind == "new" then
			local mid = rec.mid or { 0.0, 0.0, 1.0 }
			local cx, cy, cz = nat(N.OFFSET_IN_WORLD, e, mid[1], mid[2], mid[3])
			if type(cx) == "number" and type(cy) == "number" and type(cz) == "number" then rec.m.x, rec.m.y, rec.m.z = cx, cy, cz end
			rec.m.h = tonumber(nat(N.GET_ENTITY_HEADING, e)) or 0.0
		end
	end
	if not rec.fresh and not rec.report then return end
	local listed = SLOW.door_listed(rec.id) ~= nil or rec.kind == "vault"
	local locked = bit32.band(rec.flags or 0, 1) == 1
	LOGN.n = 0
	if listed then
		log_(string.format("doors: scan: %s already in the list, id %s, %s, flags 0x%08X, at %.2f, %.2f, %.2f", rec.name, rec.id, locked and "locked" or "unlocked", rec.flags or 0, rec.ox, rec.oy, rec.oz))
	else
		log_(string.format('doors: scan: NEW, paste into big_one.doors: { id = "%s", name = "%s", modded = false, locked = %s, keycard = true, card = 1, snap_gun = true, kick = %s, rammable = false, alarm = false, x = %.3f, y = %.3f, z = %.3f, h = %.4f },',
			rec.id, rec.name, tostring(locked), tostring(not locked or SLOW.door_kickable(rec.flags)), rec.m.x, rec.m.y, rec.m.z, rec.m.h))
		log_(string.format("doors: scan: %s flags 0x%08X, model %s", rec.name, rec.flags or 0, tostring(rec.model)))
	end
	rec.fresh, rec.report = nil, nil
end
function SLOW.door_esp_fill(x: number, y: number, z: number): ()
	local C, D = SLOW.cards, SLOW.DESP
	D.on = CFG.door_esp == true
	if not D.on then D.list = {} return end
	if not D.all then SLOW.door_esp_build() end
	local list, range = {}, tonumber(CFG.door_esp_range) or 80.0
	D.detail = tonumber(CFG.door_esp_label_range) or 12.0
	D.fills = (D.fills or 0) + 1
	for n, rec in D.all do
		local m = rec.m
		local gap = dist(x, y, z, m.x, m.y, m.z)
		if gap >= range or (CFG.door_esp_same_floor == true and math.abs(z - m.z) > 2.5) then
			rec.row = nil
		elseif rec.row and gap > 20.0 and (D.fills + n) % 4 ~= 0 then
			rec.row.d = dist(x, y, z, rec.row.x, rec.row.y, rec.row.z - 0.65)
			list[#list + 1] = rec.row
		else
			local h = tonumber(m.h) or 0.0
			local wx, wy, wz = m.x - math.sin(h) * 0.9, m.y + math.cos(h) * 0.9, m.z + 0.2
			if m.center then wx, wy, wz = m.x, m.y, m.z end
			if rec.e and not (vise.native.handle_valid(rec.e) and nat(N.ENTITY_EXISTS, rec.e) == true) then rec.e = nil end
			if rec.e then
				local mid = rec.mid or { 0.0, 0.0, 1.0 }
				local ox, oy, oz = nat(N.OFFSET_IN_WORLD, rec.e, mid[1], mid[2], mid[3])
				if type(ox) == "number" and type(oy) == "number" and type(oz) == "number" then
					wx, wy, wz = ox, oy, oz
					-- the offset is measured once, while the door still hangs shut
					rec.off = rec.off or { ox - m.x, oy - m.y, oz - m.z }
				end
			end
			local locked = nat(N.DOOR_IS_LOCKED, rec.id) == true
			local ratio = math.abs(tonumber(nat(N.DOOR_GET_RATIO, rec.id)) or 0.0)
			if rec.kind == "vault" then locked = ratio <= 0.08 end -- its lock flag reads "unlocked" while it is shut; only the charge moves it
			local state = ratio > 0.08 and "OPEN" or locked and "LOCKED" or "UNLOCKED"
			local opens, snap = SLOW.door_opens(rec)
			local kicked = rec.kind == "card" and C.forced and C.forced[rec.id] == true and SLOW.door_rule(rec.id).locked ~= false
			if kicked then state = state .. " KICKED" end
			local d = dist(x, y, z, wx, wy, wz)
			local off = rec.off
			list[#list + 1] = { x = wx, y = wy, z = wz + 0.65, d = d, -- above the handle, clear of the prompts
				 open = not (locked and ratio <= 0.08), snap = snap,
				name = rec.name, text = rec.name .. " " .. state, line2 = (locked or rec.kind == "card") and opens or rec.kind == "new" and "NOT IN LIST" or "FREE",
				line3 = string.format("%.1f %.1f %.1f", wx, wy, wz),
				line4 = off and string.format("OFF %.1f %.1f %.1f", off[1], off[2], off[3]) or "OFF ?" }
			rec.row = list[#list]
			-- one full line per door in the log, again only when its state changes (not for the doors the mod leaves alone)
			local mark_state = tostring(locked) .. tostring(kicked == true) .. tostring(rec.off ~= nil)
			if rec.kind ~= "game" and rec.logged ~= mark_state and (rec.e or D.passes > 1) then
				rec.logged = mark_state
				LOGN.n = 0
				log_(string.format("doors: %s id %s %s | opens with: %s | mark %.2f, %.2f, %.2f heading %.2f | door %.2f, %.2f, %.2f | offset %s | object %s", rec.name, rec.id, state,
					list[#list].line2, m.x, m.y, m.z, h, wx, wy, wz, off and string.format("%.2f, %.2f, %.2f", off[1], off[2], off[3]) or "unknown",
					rec.e and tostring(rec.model) or "not matched yet"))
			end
		end
	end
	table.sort(list, function(a, b) return a.d < b.d end)
	D.list = list
end
-- Drawing: the label list is shared with the root script (SLOW.door_esp_data); lib/ZED_Core/ZED_RuntimeCopDeployments.luau
-- projects it and draws it in the same HUD callback as the responding-unit ESP (the method that is known to work).
do
	-- This lib's SLOW is the Big One table that inherits the root one; the HUD code reads the root table.
	local mt = getmetatable(SLOW :: any)
	local root = mt and mt.__index
	if type(root) == "table" then root.door_esp_data = SLOW.DESP else log_("doors: no root table for the ESP list") end
end
end
