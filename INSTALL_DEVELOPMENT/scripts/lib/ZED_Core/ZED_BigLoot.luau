-- ============================================================================
-- ZED_Bank BIG ONE: LOOT - the money and gems in the vault: placing the stacks, taking them, what is gone, what comes back.
--   SLOW.vm_tick(...)  the piles on the tables        SLOW.stack_tick()  whole stacks taken        SLOW.hide_tick(...)  objects of the game that are in the way
--   SLOW.ray(ped, x, y, z, x2, y2, z2)  first object on a line        SLOW.model_of(entity)
-- Adapted (changed) from Bank Heist Mod v1.1.0 by SIEMIPIER (https://github.com/SIEMIPIER/Bank-Heist-Mod). GTA VI + VISE only, see AI_MODDING_CONTEXT.md.
-- A part of the Big One: only ZED_BigHeist.luau loads it, with E = what the adapter hands over. SLOW, CFG and N are the Big One's OWN
-- tables (settings: big_one in ZED_Settings.luau), not the ones of the eight small banks. Everything here hangs on SLOW, so the parts
-- call each other through it: SLOW.door_name(id), SLOW.cards.have, ...
-- ============================================================================
local Input = require("ZED_Core/ZED_Input")
return function(E: any): ()
local CFG = E.CFG
local KIT = E.KIT
local LOGN = E.LOGN
local MAP = E.MAP
local N = E.N
local SLOW = E.SLOW
local dist = E.dist
local log_ = E.log_
local nat = E.nat
local player = E.player

SLOW.banked, SLOW.vm_lost, SLOW.vm_lost_n = {} :: any, {} :: any, {} :: any
-- FROM THE TOP DOWN (asked for by the user, 2026-12-31). The game's own prompt takes any bundle of a pile, from the middle as well. So a bundle with another one on
-- top of it is switched off for the prompt, and on again when it has become the top one. A switch on the object itself, set once, no call per frame.
-- The first call is only named by reverse engineering (VISE, discovered-unnamed-natives.md). So it is checked: if a bundle that is switched off gets
-- taken all the same, the second one is used from then on. Loose bundles (shots, blasts) can all be taken.
SLOW.VM_BLOCK = { { "ENTITY::_BLOCK_ENTITY_INTERACTION", "0x6B50ABCAE5A23505" }, { "OBJECT::BLOCK_PICKUP_FROM_PLAYER_COLLECTION", "0x8F449242470AF9DF" } }
SLOW.vm_way = 1
function SLOW.vm_block(o: any, on: boolean): ()
	local way = SLOW.VM_BLOCK[SLOW.vm_way]
	if not way or (o.off == true) == on then return end
	if on or o.off then pcall(vise.native.call, way[2], "h,b->", o.e, on) end
	o.off = on
end
function SLOW.vm_tops(g: any, left: any): () -- left = the bundles of this pile that are still there, the lowest first
	for i, o in ipairs(left) do SLOW.vm_block(o, not g.free and i < #left) end
end
function SLOW.vm_taken(g: any, o: any): () -- a bundle is gone from its pile: was it one she could take?
	if g.free or o.seen_gone or not SLOW.VM_BLOCK[SLOW.vm_way] then return end
	o.seen_gone = true
	if not o.off then
		if not SLOW.vm_way_ok then
			SLOW.vm_way_ok = true
			LOGN.n = 0
			log_("vault money: the top bundle was taken, " .. SLOW.VM_BLOCK[SLOW.vm_way][1])
		end
		return
	end
	LOGN.n = 0
	log_(string.format("vault money: bundle %d was taken from under others, %s does not help%s", (o.layer or 0) + 1, SLOW.VM_BLOCK[SLOW.vm_way][1], SLOW.vm_way < #SLOW.VM_BLOCK and ", the other one from now on" or ""))
	for _, h in SLOW.sg do for _, q in ipairs(h) do if q ~= o then SLOW.vm_block(q, false) end end end
	SLOW.vm_way, SLOW.vm_way_ok = SLOW.vm_way + 1, nil
end
pcall(function() vise.events.on("bhm_heist_stack", function(d: any)
	if type(d) == "table" and tonumber(d.id) then SLOW.banked[tonumber(d.id)] = tonumber(d.n) or 1 end
end) end)
function SLOW.stack_tick(): ()
	SLOW.sg_n = (SLOW.sg_n or 0) + 1
	if SLOW.sg_n % 10 ~= 0 then return end
	local ped = player()
	if not ped then return end
	local px, py, pz = nat(N.GET_ENTITY_COORDS, ped, true)
	if type(px) ~= "number" then return end
	local changed, waits = false, false
	for i = #SLOW.sg, 1, -1 do
		local g = SLOW.sg[i]
		local left, lost = {}, nil :: any
		for _, o in ipairs(g) do
			if vise.native.handle_valid(o.e) and nat(N.ENTITY_EXISTS, o.e) == true then
				left[#left + 1] = o
				if g.free then -- it may lie somewhere else by now
					local ox, oy, oz = nat(N.GET_ENTITY_COORDS, o.e, true)
					if type(ox) == "number" then o.x, o.y, o.z = ox, oy, oz end
				end
			else
				lost = lost or o
				SLOW.vm_taken(g, o)
			end
		end
		SLOW.vm_tops(g, left)
		if #left == #g then continue end
		local f, n = g[1], SLOW.sg_no[g] and SLOW.banked[SLOW.sg_no[g]]
		local function rest(): number
			for _, o in left do SLOW.kill(o.e) end
			table.remove(SLOW.sg, i)
			changed = true
			return #left
		end
		local function took(): ()
			if f.spot and f.pile then
				SLOW.vm_took[f.spot] = SLOW.vm_took[f.spot] or {}
				SLOW.vm_took[f.spot][f.pile + 1] = true
			end
		end
		if n then
			local d = rest()
			took()
			SLOW.nat_got(n * 4000)
			log_(string.format("whole stacks: %d pieces banked, %d removed here; %d stacks left", n, d, #SLOW.sg))
		elseif lost and lost.x and dist(px, py, pz, lost.x, lost.y, lost.z) > 3.5 then
			local d = rest()
			if f.spot then SLOW.vm_lost[f.spot] = true end
			LOGN.n = 0
			log_(string.format("vault money: a stack of table %s went by itself (%d pieces were left), it comes back", tostring(f.spot), d))
		else
			SLOW.sg_wait[g] = (SLOW.sg_wait[g] or 0) + 1
			waits = true
			if SLOW.sg_wait[g] >= 12 then
				SLOW.sg_wait[g] = nil
				LOGN.n = 0
				log_(string.format("whole stacks: %d piece(s) gone, nothing banked for this stack: %d stay", #g - #left, #left))
				if #left == 0 then rest() took()
				else
					local free = g.free
					table.clear(g :: any)
					g.free = free
					SLOW.sg_no[g] = nil
					for k, o in left do g[k] = o end
					changed = true
				end
			end
		end
	end
	if changed then SLOW.stack_save() end
	if waits and (vise :: any).events then pcall(vise.events.emit, "bhm_heist", { ask = "1" }) end
end
function SLOW.vm_need(s: any): number
	local n = (s.n or 10) * 5
	for _ in SLOW.vm_took[s.id] or {} do n -= 5 end
	return n
end
-- THE GAME'S OWN PHYSICS (asked for by the user, 2026-12-31). The piles stand still, attached to an invisible holder: 300 loose bundles would cost too much. A bundle
-- like that cannot fall over, and after a bullet it could not be taken any more (reported by the user). So: bullets do not damage them, and the pile she aims a
-- weapon at, or that stands in a blast, is let go BEFORE it is hit. From then on its bundles are ordinary objects of the game, the same as the cash in the
-- lockers: they fall, fly and lie around by the game's physics and are taken with the game's own prompt.
function SLOW.vm_solid(e: any): () pcall(vise.native.call, "0x46F179E0F2F92ADD", "h,b->", e, false) end -- ENTITY::SET_ENTITY_CAN_BE_DAMAGED
-- Never more than vault_money_loose loose bundles at a time (settings, big_one): each one costs physics and has a pick-up prompt of its own. When that many lie
-- around already the other piles stay where they are, they can be taken there; as soon as she takes loose ones there is room again.
function SLOW.vm_loose(): number
	local n = 0
	for _, g in SLOW.sg or {} do if g.free then n += #g end end
	return n
end
function SLOW.vm_release(g: any, why: string): ()
	if g.free then return end
	if SLOW.vm_loose() + #g > (tonumber(CFG.vault_money_loose) or 15) then
		if not SLOW.vm_enough then
			SLOW.vm_enough = true
			LOGN.n = 0
			log_("vault money: enough loose bundles, the other piles stay stacked and can be taken there")
		end
		return
	end
	g.free = true
	local n = 0
	for _, o in g do
		if type(o) == "table" and o.e and vise.native.handle_valid(o.e) and nat(N.ENTITY_EXISTS, o.e) == true then
			nat(N.DETACH, o.e, true, true)
			nat(N.SET_COLLISION, o.e, true, true, false)
			nat(N.FREEZE, o.e, false)
			pcall(vise.native.call, "0x09931CBB0403BB8C", "h,b->", o.e, true) -- ENTITY::SET_ENTITY_DYNAMIC
			pcall(vise.native.call, "0x0F1DF8CF8EFCEE52", "h->", o.e) -- PHYSICS::ACTIVATE_PHYSICS
			n += 1
		end
	end
	SLOW.vm_freed = (SLOW.vm_freed or 0) + 1
	if SLOW.vm_freed <= 12 then
		LOGN.n = 0
		log_(string.format("vault money: pile %d of table %s belongs to the game's physics now, %d bundles (%s)", (g[1] and g[1].pile or 0) + 1, tostring(g[1] and g[1].spot), n, why))
	end
end
function SLOW.vm_physics(ped, x: number, y: number, z: number, dt: number): ()
	SLOW.vm_look = (SLOW.vm_look or 0.0) - dt
	if SLOW.vm_look > 0 or SLOW.vm_busy or not SLOW.sg or #SLOW.sg == 0 then return end
	SLOW.vm_look = 0.15
	local near, piles = {}, {}
	for _, g in SLOW.sg do
		local o = g[1]
		if o and not g.free and dist(x, y, z, o.x, o.y, o.z) < 12.0 then
			near[o.spot] = o
			piles[#piles + 1] = g
		end
	end
	if #piles == 0 then return end
	for spot, o in near do -- a blast at this table (FIRE::IS_EXPLOSION_IN_SPHERE, -1 = of any kind)
		local ok, boom = pcall(vise.native.call, "0x27D3446F29D227B9", "i32,v3,f32->b", -1, o.x, o.y, o.z, 4.0)
		if ok and boom == true then
			for _, g in piles do if g[1].spot == spot then SLOW.vm_release(g, "a blast") end end
			return
		end
	end
	local gun = tonumber(nat(N.GET_SELECTED_WEAPON, ped)) or 0
	if gun == 0 or gun == 0xA2719263 then return end
	-- she really aims or fires; a weapon in her hand alone let go of every pile she looked at (vise.log, build .174)
	if not (Input.focus() or nat(N.SHOOTING, ped) == true) then return end
	local cx, cy, cz = nat(N.CAM_COORD)
	local rx, _, rz = nat(N.CAM_ROT, 2)
	if type(cx) ~= "number" or type(rx) ~= "number" or type(rz) ~= "number" then return end
	if math.abs(rx) > 6.3 or math.abs(rz) > 6.3 then rx, rz = math.rad(rx), math.rad(rz) end
	local c = math.cos(rx) * 14.0
	local e = SLOW.ray(ped, cx, cy, cz, cx - math.sin(rz) * c, cy + math.cos(rz) * c, cz + math.sin(rx) * 14.0)
	if not e then return end
	for _, g in piles do
		for _, o in g do
			if type(o) == "table" and o.e == e then
				SLOW.vm_release(g, "she aims at it")
				return
			end
		end
	end
end
SLOW.vm_base, SLOW.hid_e, SLOW.hid_n, SLOW.vm_chk = {} :: any, {} :: any, {} :: any, {} :: any
function SLOW.vm_dims(): (number, number, number, number)
	local a, b = buffer.create(32), buffer.create(32)
	pcall(vise.native.call, "0x2FAB58182347222A", "u64,buf,buf->", SLOW.VM_KEY, a, b)
	local w = buffer.readf32(b, 0) - buffer.readf32(a, 0)
	local d = buffer.readf32(b, 4) - buffer.readf32(a, 4)
	local h = buffer.readf32(b, 8) - buffer.readf32(a, 8)
	local low = buffer.readf32(a, 8)
	local ok = w > 0.03 and w < 0.5 and d > 0.03 and d < 0.5 and h > 0.01 and h < 0.2 and math.abs(low) < 0.2
	if not SLOW.vm_told then
		SLOW.vm_told = true
		log_(string.format("vault money: piece size %.3f x %.3f x %.3f, lowest %.3f%s", w, d, h, low, ok and "" or " - not usable, using guesses"))
	end
	if not ok then return 0.16, 0.10, 0.04, 0.0 end
	return w, d, h, low
end
SLOW.VM_FIXED = {
	{ id = 1, n = 10, x = -960.903, y = -1242.541, z = -0.319, h = 4.340 },
	{ id = 2, n = 10, x = -961.118, y = -1242.126, z = -0.319, h = 4.340 },
	{ id = 3, n = 10, x = -959.966, y = -1243.266, z = -0.319, h = 6.005 },
	{ id = 4, n = 10, x = -961.470, y = -1245.458, z = -0.294, h = 2.879 },
	{ id = 5, n = 10, x = -959.697, y = -1241.973, z = -0.319, h = 2.791 },
	{ id = 6, n = 10, x = -959.866, y = -1239.169, z = -0.282, h = 5.914 },
	{ id = 7, n = 10, x = -973.598, y = -1255.840, z = 5.677, h = 0.395 },
}
SLOW.HID_FIXED = {
	{ k = "0xD3D3CFCA17D54A6D -960.03 -1241.92 -0.12", m = "0xD3D3CFCA17D54A6D", x = -960.029, y = -1241.921, z = -0.124, ax = -959.461, ay = -1239.610, az = 0.835 },
}
function SLOW.vm_spots(): { any }
	local ok, t = SLOW.heist_data("money_spots")
	return ok and type(t) == "table" and t or table.clone(SLOW.VM_FIXED)
end
function SLOW.vm_trail(what: string): ()
	local n = 0
	for _, g in SLOW.sg or {} do n += #g end
	SLOW.vm_step = (SLOW.vm_step or 0) + 1
	pcall(vise.storage.set, "vm_trail", string.format("step %d: %s (%d pieces out)", SLOW.vm_step, what, n))
end
function SLOW.vm_wipe(ped, s: any): number
	local n = 0
	local function del(e: any): ()
		if SLOW.kill(e) then
			n += 1
			if n % 10 == 0 then vise.wait(0) end
		end
	end
	SLOW.vm_trail("clearing table " .. s.id)
	local mine = {}
	for i = #(SLOW.sg or {}), 1, -1 do
		if SLOW.sg[i][1].spot == s.id then mine[#mine + 1] = table.remove(SLOW.sg, i) end
	end
	for _, g in mine do for _, o in ipairs(g) do del(o.e) end end
	for _, o in SLOW.scan_near(ped, s.x, s.y, s.z, 3.0) do -- loose ones of ours from before a reload
		if "0x" .. string.upper(string.sub(o.m, 3)) == SLOW.VM_KEY and SLOW.MINE[o.e] and nat(N.IS_ATTACHED, o.e) ~= true then
			local known = false
			for _, g in SLOW.sg or {} do for _, p in ipairs(g) do known = known or p.e == o.e end end
			if not known then del(o.e) end
		end
	end
	local bases = {}
	if SLOW.vm_base[s.id] then bases[1] = SLOW.vm_base[s.id] end
	for _, o in SLOW.scan_near(ped, s.x, s.y, s.z - 1.0, 0.4) do
		if "0x" .. string.upper(string.sub(o.m, 3)) == SLOW.VM_BASE and SLOW.MINE[o.e] then
			local mine = true
			for id, b in SLOW.vm_base do if b == o.e and id ~= s.id then mine = false end end
			if mine then bases[#bases + 1] = o.e end
		end
	end
	for _, b in bases do
		for _, o in SLOW.scan_near(ped, s.x, s.y, s.z, 1.0) do
			if "0x" .. string.upper(string.sub(o.m, 3)) == SLOW.VM_KEY and nat(N.IS_ATTACHED, o.e) == true
				and nat(N.ATTACHED_TO, o.e) == b then del(o.e) end
		end
		vise.wait(0)
		del(b)
	end
	SLOW.vm_base[s.id] = nil
	if n > 0 then vise.wait(0) end
	return n
end
function SLOW.vm_seat(s: any, pile: number, layer: number): (number, number, number, number)
	local w, d, h, low = SLOW.vm_dims()
	local turn = w < d
	local across = (turn and w or d) + (s.wide and 0.10 or 0.012)
	local deep = (turn and d or w) + (s.wide and 0.16 or 0.02)
	local n = s.n or 10
	local cols = n <= 3 and n or math.ceil(n / 2)
	local row = pile // cols
	local inrow = row == 0 and cols or n - cols
	return (pile % cols - (inrow - 1) / 2) * across, (n <= 3 and 0 or row - 0.5) * deep, 1.0 - low + layer * h, turn and 0.0 or math.pi / 2
end
function SLOW.vm_reseat(s: any): ()
	local base = SLOW.vm_base[s.id]
	if not base or not vise.native.handle_valid(base) or nat(N.ENTITY_EXISTS, base) ~= true then return end
	nat(N.SET_COORDS, base, s.x, s.y, s.z - 1.0, false, false, false, 0.0)
	nat(N.SET_ENTITY_HEADING, base, s.h)
	for _, g in SLOW.sg or {} do
		if g[1].spot == s.id and not g.free then
			for _, o in ipairs(g) do
				if vise.native.handle_valid(o.e) and nat(N.IS_ATTACHED, o.e) == true then
					local ox, oy, oz, rz = SLOW.vm_seat(s, o.pile, o.layer)
					nat(N.ATTACH, o.e, base, 0, ox, oy, oz, 0.0, 0.0, rz, false, false, false, false, 2)
				end
			end
		end
	end
end
function SLOW.ray(ped, ax: number, ay: number, az: number, bx: number, by: number, bz: number): (any, any)
	local best, bd = nil, 1e9
	local pos = nil
	for _, flags in { 16, -1 } do
		local probe = nat(N.LOS_PROBE, ax, ay, az, bx, by, bz, flags, ped, 4)
		if type(probe) == "number" and probe ~= 0 then
			local hit, hp, hn, he = buffer.create(64), buffer.create(64), buffer.create(64), buffer.create(16)
			nat(N.SHAPE_RESULT, probe, hit, hp, hn, he, false)
			local e = buffer.tostring(he)
			if buffer.readi32(hit, 0) ~= 0 then
				local x, y, z = buffer.readf32(hp, 0), buffer.readf32(hp, 4), buffer.readf32(hp, 8)
				local d = dist(ax, ay, az, x, y, z)
				if vise.native.handle_valid(e) and d < bd then
					best, bd, pos = e, d, { x = x, y = y, z = z }
				end
			end
		end
	end
	return best, pos
end
function SLOW.model_of(e: any): string
	local m = nat(N.GET_ENTITY_MODEL, e)
	return type(m) == "string" and "0x" .. string.upper(string.sub(m, 3)) or "?"
end
SLOW.HIDE_R = 1.0
function SLOW.hide_apply(ped, p: any): ()
	pcall(vise.native.call, "0x04C3BBD9F967B74C", "v3,f32,u64,b,b->", p.x, p.y, p.z, SLOW.HIDE_R, p.m, true, false)
	local e = SLOW.ray(ped, p.ax, p.ay, p.az, p.x + (p.x - p.ax) * 0.1, p.y + (p.y - p.ay) * 0.1, p.z + (p.z - p.az) * 0.1)
	if e and SLOW.model_of(e) == p.m then
		nat(N.SET_VISIBLE, e, false)
		nat(N.SET_COLLISION, e, false, false, false)
		SLOW.hid_e[p.k] = e
	end
end
function SLOW.hide_tick(ped, x: number, y: number, z: number): ()
	for _, p in SLOW.hide_list() do
		if dist(x, y, z, p.x, p.y, p.z) < 25.0 then
			SLOW.hid_n[p.k] = (SLOW.hid_n[p.k] or 0) + 1
			if SLOW.hid_n[p.k] <= 3 or SLOW.hid_n[p.k] % 10 == 0 then SLOW.hide_apply(ped, p) end
		else
			SLOW.hid_n[p.k] = nil
		end
	end
end
function SLOW.hide_list(): { any }
	local ok, t = SLOW.heist_data("hidden_props")
	return ok and type(t) == "table" and t or table.clone(SLOW.HID_FIXED)
end
function SLOW.vm_put(ped, s: any): number
	SLOW.sg = SLOW.sg or {}
	local wiped = SLOW.vm_wipe(ped, s)
	SLOW.vm_old = SLOW.vm_old or {}
	local old = SLOW.vm_old[s.id] or SLOW.seen_near(ped, s.x, s.y, s.z, 3.0) -- the game's own things here, never ours
	SLOW.vm_old[s.id] = old
	for _, k in { SLOW.VM_KEY, SLOW.VM_BASE } do nat(N.REQ_MODEL, k, false) end
	for _ = 1, 120 do
		if nat(N.MODEL_LOADED, SLOW.VM_KEY) == true and nat(N.MODEL_LOADED, SLOW.VM_BASE) == true then break end
		vise.wait(0)
	end
	local bz = s.z - 1.0
	local base = nil
	for try = 0, 59 do
		if try % 15 == 0 then nat(N.CREATE_OBJECT, SLOW.VM_BASE, s.x, s.y, bz, false) end
		vise.wait(0)
		for _, o in SLOW.scan_near(ped, s.x, s.y, bz, 0.4) do
			if "0x" .. string.upper(string.sub(o.m, 3)) == SLOW.VM_BASE and not old[o.e] and nat(N.IS_MISSION_ENT, o.e) == true then
				local taken = false
				for _, b in SLOW.vm_base do if b == o.e then taken = true end end
				if not taken then base = o.e break end
			end
		end
		if base then break end
	end
	if not base then log_("vault money: the holder did not spawn at table " .. s.id) return 0 end
	SLOW.vm_base[s.id], SLOW.vm_old[s.id] = base, nil
	SLOW.MINE[base] = true
	nat(N.FREEZE, base, true)
	nat(N.SET_COLLISION, base, false, false, false)
	nat(N.SET_VISIBLE, base, false)
	nat(N.SET_COORDS, base, s.x, s.y, bz, false, false, false, 0.0)
	nat(N.SET_ENTITY_HEADING, base, s.h)
	local _, _, h = SLOW.vm_dims()
	local total, tries = 0, 0
	local ch, sh = math.cos(s.h), math.sin(s.h)
	local need = SLOW.vm_need(s)
	for pile = 0, (s.n or 10) - 1 do
		if SLOW.vm_took[s.id] and SLOW.vm_took[s.id][pile + 1] then continue end
		local ox, oy = SLOW.vm_seat(s, pile, 0)
		local wx, wy = s.x + ox * ch - oy * sh, s.y + ox * sh + oy * ch
		local g = {} :: { any }
		SLOW.vm_trail(string.format("table %d, pile %d", s.id, pile + 1))
		for round = 1, 6 do
			for k = #g, 4 do nat(N.CREATE_OBJECT, SLOW.VM_KEY, wx, wy, s.z + 0.05 + k * (h + 0.01), false) end
			tries += 1
			for _ = 1, 8 do
				vise.wait(0)
				for _, o in SLOW.scan_near(ped, wx, wy, s.z + 0.12, 0.45) do
					if #g < 5 and "0x" .. string.upper(string.sub(o.m, 3)) == SLOW.VM_KEY and not old[o.e]
						and nat(N.IS_MISSION_ENT, o.e) == true and nat(N.IS_ATTACHED, o.e) ~= true then
						SLOW.MINE[o.e] = true
						SLOW.vm_solid(o.e)
						local px, py, pz, rz = SLOW.vm_seat(s, pile, #g)
						nat(N.ATTACH, o.e, base, 0, px, py, pz, 0.0, 0.0, rz, false, false, false, false, 2)
						local t = {}
						for b = 1, 16 do t[b] = string.format("%02X", string.byte(o.e, b) or 0) end
						g[#g + 1] = { e = o.e, spot = s.id, pile = pile, layer = #g, x = wx, y = wy, z = s.z, item = SLOW.SG_ITEM.BDC9610CA967B2BB, hex = table.concat(t) }
					end
				end
				if #g >= 5 then break end
			end
			if #g >= 5 then break end
		end
		total += #g
		if #g > 0 then table.insert(SLOW.sg, g) end
	end
	vise.wait(0)
	SLOW.vm_trail("table " .. s.id .. " built")
	local extra = 0
	for _, o in SLOW.scan_near(ped, s.x, s.y, s.z, 1.0) do
		if "0x" .. string.upper(string.sub(o.m, 3)) == SLOW.VM_KEY and not old[o.e] and nat(N.IS_MISSION_ENT, o.e) == true and nat(N.IS_ATTACHED, o.e) ~= true then
			SLOW.MINE[o.e] = true
			SLOW.kill(o.e)
			extra += 1
		end
	end
	SLOW.stack_save()
	SLOW.vm_chk[s.id] = { try = SLOW.vm_chk[s.id] and SLOW.vm_chk[s.id].try or 0, built = true, need = need }
	LOGN.n = 0
	log_(string.format("vault money: table %d: %d of %d pieces ($%d), %d rounds, %d old and %d late pieces removed", s.id, total, need, total * 4000, tries, wiped, extra))
	return total
end
function SLOW.vm_check(ped, s: any): ()
	local c = SLOW.vm_chk[s.id]
	local base = SLOW.vm_base[s.id]
	local all, gone, loose, off = 0, 0, 0, 0
	local ch, sh = math.cos(s.h), math.sin(s.h)
	for _, g in SLOW.sg or {} do
		if g[1].spot == s.id then
			for _, o in ipairs(g) do
				all += 1
				if not vise.native.handle_valid(o.e) or nat(N.ENTITY_EXISTS, o.e) ~= true then gone += 1
				elseif g.free then -- she touched it already: it lies where the game lets it lie
				elseif nat(N.IS_ATTACHED, o.e) ~= true then loose += 1
				else
					local ox, oy, oz = SLOW.vm_seat(s, o.pile, o.layer)
					local x, y, z = nat(N.GET_ENTITY_COORDS, o.e, true)
					if type(x) ~= "number" or dist(x, y, z, s.x + ox * ch - oy * sh, s.y + ox * sh + oy * ch, s.z - 1.0 + oz) > 0.03 then off += 1 end
				end
			end
		end
	end
	if c.built then gone += math.max(0, c.need - all) end
	LOGN.n = 0
	log_(string.format("vault money: check table %d: %d pieces, %d gone, %d loose, %d out of place, holder %s", s.id, all, gone, loose, off,
		base and nat(N.ENTITY_EXISTS, base) == true and "ok" or "missing"))
	if gone + loose + off == 0 or c.try >= 3 then SLOW.vm_chk[s.id] = nil return end
	c.try += 1
	if c.try == 1 and gone + loose == 0 then
		SLOW.vm_reseat(s)
	else
		SLOW.vm_put(ped, s)
	end
	SLOW.vm_chk[s.id] = c
end
function SLOW.vm_open(s: any, x: number, y: number, z: number): boolean
	local m, V = SLOW.cards.charge, SLOW.BANG
	if s.z > 2.0 or not m or V.blown or V.t or (MAP.on and MAP.page == "money") then return true end
	return ((KIT :: any).breach or 0) > 0 and dist(x, y, z, m.x, m.y, m.z) < 9.0 or SLOW.bang_ratio() > 0.1
end
SLOW.VM_KEEP = 80
function SLOW.vm_room(): (number?, number?)
	local ok, all = pcall(vise.native.call, "VISE::_POOL_GET_CAPACITY", "i32->i32", 2)
	local ok2, used = pcall(vise.native.call, "VISE::_POOL_GET_COUNT", "i32->i32", 2)
	if not ok or not ok2 or type(all) ~= "number" or type(used) ~= "number" or all <= 0 then return nil, nil end
	return all - used, all
end
function SLOW.vm_tick(ped, x: number, y: number, z: number): ()
	if not SLOW.vm_clean then
		local okt, last = pcall(vise.storage.get, "vm_trail")
		LOGN.n = 0
		if okt and last ~= nil then log_("vault money: the last session ended at " .. tostring(last)) end
	end
	if not SLOW.vm_clean then
		SLOW.vm_clean = true
		pcall(vise.storage.set, "stack_groups", "")
		SLOW.stack_save()
		SLOW.vm_busy = true
		local n = 0
		for _, s in SLOW.vm_spots() do
			if dist(x, y, z, s.x, s.y, s.z) < 40.0 then
				local okw, w = pcall(SLOW.vm_wipe, ped, s)
				if okw and type(w) == "number" then n += w end
			end
		end
		SLOW.vm_busy = false
		LOGN.n = 0
		if n > 0 then log_(string.format("vault money: %d objects from before the reload removed", n)) end
		return
	end
	SLOW.vm_done = SLOW.vm_done or {}
	if SLOW.vm_busy then return end
	if SLOW.REST.closed then
		for _, s in SLOW.vm_spots() do
			if SLOW.vm_base[s.id] then
				SLOW.vm_busy = true
				local ok, err = pcall(SLOW.vm_wipe, ped, s)
				SLOW.stack_save()
				SLOW.vm_busy = false
				SLOW.vm_done[s.id], SLOW.vm_chk[s.id] = nil, nil
				if not ok then log_("vault money: " .. tostring(err)) end
				return
			end
		end
		return
	end
	if SLOW.CODE.on or SLOW.WIRE.on or SLOW.MIR.on then return end -- not while she plays a puzzle: building the money stutters
	for _, s in SLOW.vm_spots() do
		if SLOW.vm_chk[s.id] and dist(x, y, z, s.x, s.y, s.z) < 20.0 then
			SLOW.vm_busy = true
			local ok, err = pcall(SLOW.vm_check, ped, s)
			SLOW.vm_busy = false
			if not ok then SLOW.vm_chk[s.id] = nil log_("vault money: " .. tostring(err)) end
		end
	end
	for id in SLOW.vm_lost do
		SLOW.vm_lost[id] = nil
		SLOW.vm_lost_n[id] = (SLOW.vm_lost_n[id] or 0) + 1
		if SLOW.vm_lost_n[id] > 4 then continue end
		for _, s in SLOW.vm_spots() do
			if s.id == id then
				SLOW.vm_busy = true
				pcall(SLOW.vm_wipe, ped, s)
				SLOW.stack_save()
				SLOW.vm_busy = false
				SLOW.vm_done[id], SLOW.vm_chk[id] = nil, nil
			end
		end
		return
	end
	local spots = SLOW.vm_spots()
	local live, best, bd = 0, nil, 20.0
	for _, g in SLOW.sg or {} do live += #g end
	for _, s in spots do
		local here = math.abs(z - s.z) < 3.0
		if SLOW.vm_done[s.id] and not here and SLOW.vm_base[s.id] then
			SLOW.vm_busy = true
			pcall(SLOW.vm_wipe, ped, s)
			SLOW.stack_save()
			SLOW.vm_busy = false
			SLOW.vm_done[s.id], SLOW.vm_chk[s.id] = nil, nil
			LOGN.n = 0
			log_(string.format("vault money: table %d put away (other floor), $%d left on it", s.id, SLOW.vm_need(s) * 4000))
			live = 0
			for _, g in SLOW.sg or {} do live += #g end
		end
		local d = dist(x, y, z, s.x, s.y, s.z)
		if not SLOW.vm_done[s.id] and here and SLOW.vm_need(s) > 0 and d < bd and SLOW.vm_open(s, x, y, z) then best, bd = s, d end
	end
	if not best then return end
	if live + SLOW.vm_need(best) > SLOW.VM_MAX then
		if SLOW.vm_full ~= live then
			SLOW.vm_full = live
			LOGN.n = 0
			log_(string.format("vault money: table %d waits, %d pieces are out (limit %d)", best.id, live, SLOW.VM_MAX))
		end
		return
	end
	-- the game has room for a fixed number of objects: with fewer than VM_KEEP left over the table waits
	local room, all = SLOW.vm_room()
	if room and room - SLOW.vm_need(best) - 1 < SLOW.VM_KEEP then
		if SLOW.vm_tight ~= live then
			SLOW.vm_tight = live
			LOGN.n = 0
			log_(string.format("vault money: table %d waits, the game has %d of %d places for objects free", best.id, room, all or 0))
		end
		return
	end
	SLOW.vm_tight = nil
	SLOW.vm_done[best.id], SLOW.vm_busy = true, true
	local ok, err = pcall(SLOW.vm_put, ped, best)
	SLOW.vm_busy = false
	if not ok then log_("vault money: " .. tostring(err)) end
end
end
