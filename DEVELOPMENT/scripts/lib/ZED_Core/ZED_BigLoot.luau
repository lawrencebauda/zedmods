--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]]
-- ============================================================================
-- ZED_Bank BIG ONE: LOOT - the money and gems in the vault: placing the stacks, taking them, what is gone, what comes back.
--   SLOW.vm_tick(...)  the piles on the tables        SLOW.stack_tick()  whole stacks taken        SLOW.hide_tick(...)  objects of the game that are in the way
--   SLOW.ray(ped, x, y, z, x2, y2, z2)  first object on a line        SLOW.model_of(entity)
-- Adapted (changed) from Bank Heist Mod v1.1.0 by SIEMIPIER (https://github.com/SIEMIPIER/Bank-Heist-Mod). GTA VI + VISE only, see AI_MODDING_CONTEXT.md.
-- A part of the big bank: only ZED_BigBank.luau loads it, with E = what it hands over. SLOW, CFG and N are the Big One's OWN
-- tables (settings: big_one in ZED_Settings.luau), not the ones of the eight small banks. Everything here hangs on SLOW, so the parts
-- call each other through it: SLOW.door_name(id), SLOW.cards.have, ...
-- ============================================================================
local LOGS = require("ZED_Core/ZED_Core").LOGS -- ZED_Logs.luau is there
local Core = require("ZED_Core/ZED_Core")
local Input = require("ZED_Core/ZED_Input")
local Props = require("ZED_Core/ZED_Props") -- every object of the mod: made, moved and deleted only there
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
-- which bundle in the bag belongs to which pile; piles nobody has to wait for any more
SLOW.SG_ITEM = { BDC9610CA967B2BB = "7465B636", ["96CBFC2474941578"] = "26A61AB8", CD618C56171950A2 = "59D07DB0" }
SLOW.sg_no, SLOW.sg_wait = setmetatable({}, { __mode = "k" }) :: any, setmetatable({}, { __mode = "k" }) :: any
-- THE BAG (reported by the user, build .261: money from the vault made a second bag and she dropped the first). plugins/ZED_DLC.asi keeps the bag big and puts a whole pile into it at once; for that
-- it has to know which bundles are one pile, and be told once a second that she is here. Both were lost when the two plugins became one (build .238). After bhm.luau of Bank Heist Mod.
local BAG = { t = 0.0, on = false, inside = 0, first = true }
function SLOW.stack_tell(): ()
	if CFG.big_bag == false then return end
	local part, out = {}, {}
	for _, g in SLOW.sg or {} do
		if not g[1] or g.free then continue end -- bundles that lie about loose are taken one by one
		if not SLOW.sg_no[g] then
			SLOW.sg_id = (SLOW.sg_id or 0) + 1
			SLOW.sg_no[g] = SLOW.sg_id
		end
		local t = {}
		for _, o in ipairs(g) do t[#t + 1] = o.hex end
		part[#part + 1] = string.format("%X=%s:%s", SLOW.sg_no[g], g[1].item, table.concat(t, ","))
		if #part >= 20 then out[#out + 1] = table.concat(part, ";") part = {} end
	end
	out[#out + 1] = table.concat(part, ";")
	for k, w in out do pcall(vise.events.emit, "ZED_DLC_stacks", { s = k == 1 and "1" or nil, g = w, e = k == #out and "1" or nil, h = BAG.first and k == 1 and "1" or nil }) end
	BAG.first = false
end
function SLOW.bag_say(): () -- also brings the plugin's answers
	BAG.t = 0.0
	local room = BAG.inside < math.max(20000, tonumber(CFG.big_bag_max) or 140000) - 19999
	pcall(vise.events.emit, "ZED_DLC_bag", { bag = not BAG.on and "0" or room and "1" or "2" })
end
function SLOW.bag_got(money: number): ()
	BAG.inside += money
	if LOGS then log_(string.format("bag: $%d of $%d in this bag", BAG.inside, CFG.big_bag_max or 140000)) end
end
pcall(function() vise.events.on("ZED_DLC_new_bag", function()
	BAG.inside = 0
	if LOGS then log_("bag: the game has made a new bag") end
end) end)
Core.each_frame(function(dt: number)
	BAG.t += dt
	if BAG.t < 1.0 or not SLOW.ped then return end
	local x, y = nat(N.GET_ENTITY_COORDS, SLOW.ped, true)
	local here = CFG.big_bag ~= false and not SLOW.paused and type(x) == "number" and (x + 960) ^ 2 + (y + 1240) ^ 2 < 10000
	if not here and not BAG.on then BAG.t = 0.0 return end
	BAG.on = here
	SLOW.bag_say()
end)
function SLOW.stack_save(): ()
	local groups = {}
	for _, group in SLOW.sg or {} do
		local pieces = {}
		for _, object in ipairs(group) do pieces[#pieces + 1] = object.hex end
		if group[1] then groups[#groups + 1] = { item = group[1].item, pieces = pieces } end
	end
	SLOW.stack_tell()
	pcall(vise.storage.set, "zed_big_stacks", groups)
end

SLOW.banked, SLOW.vm_lost, SLOW.vm_lost_n = {} :: any, {} :: any, {} :: any
SLOW.vm_left = {} :: any -- [table][pile] = how many bundles she has left there, of a pile she has begun
-- FROM THE TOP DOWN (asked for by the user, 2026-12-31). The game's own prompt takes any bundle of a pile, from the middle as well. So a bundle with another one on
-- top of it is switched off for the prompt, and on again when it has become the top one. A switch on the object itself, set once, no call per frame.
-- The game has two calls for that (Props.TAKE), known only from reverse engineering. So it is checked: if a bundle that is switched off gets
-- taken all the same, the second one is used from then on. Loose bundles (shots, blasts) can all be taken.
SLOW.vm_way = 1
function SLOW.vm_block(o: any, on: boolean): ()
	if not Props.TAKE[SLOW.vm_way] or (o.off == true) == on then return end
	Props.takeable(o.e, not on, SLOW.vm_way)
	o.off = on
end
function SLOW.vm_tops(g: any, left: any): () -- left = the bundles of this pile that are still there, the lowest first
	for i, o in ipairs(left) do SLOW.vm_block(o, not g.free and i < #left) end
end
function SLOW.vm_taken(g: any, o: any): () -- a bundle is gone from its pile: was it one she could take?
	if g.free or o.seen_gone or not Props.TAKE[SLOW.vm_way] then return end
	o.seen_gone = true
	if not o.off then
		if not SLOW.vm_way_ok then
			SLOW.vm_way_ok = true
			LOGN.n = 0
			if LOGS then log_("vault money: the top bundle was taken, " .. Props.TAKE[SLOW.vm_way][1]) end
		end
		return
	end
	LOGN.n = 0
	if LOGS then log_(string.format("vault money: bundle %d was taken from under others, %s does not help%s", (o.layer or 0) + 1, Props.TAKE[SLOW.vm_way][1], SLOW.vm_way < #Props.TAKE and ", the other one from now on" or "")) end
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
		local left, lost, hers = {}, nil :: any, false
		for _, o in ipairs(g) do
			if vise.native.handle_valid(o.e) and nat(N.ENTITY_EXISTS, o.e) == true then
				left[#left + 1] = o
				if g.free then -- it may lie somewhere else by now
					local ox, oy, oz = nat(N.GET_ENTITY_COORDS, o.e, true)
					if type(ox) == "number" then o.x, o.y, o.z = ox, oy, oz end
				end
			else
				lost = lost or o
				-- WHO HAS IT? Asked once, at the moment it is gone: she stood at it = she took it. Asked only later, when she had walked on already, a pile she had emptied herself "went by itself" and
				-- the whole table was filled again (vise.log of build .257: 27 bundles for free)
				if o.hers == nil then o.hers = type(o.x) == "number" and dist(px, py, pz, o.x, o.y, o.z) <= 3.5 end
				hers = hers or o.hers
				SLOW.vm_taken(g, o)
			end
		end
		SLOW.vm_tops(g, left)
		if #left == #g then continue end
		local f, n = g[1], SLOW.sg_no[g] and SLOW.banked[SLOW.sg_no[g]]
		if hers and f.spot and f.pile then -- what she has left of it, noted at once: a table that is built again gets no more than that
			SLOW.vm_left[f.spot] = SLOW.vm_left[f.spot] or {}
			SLOW.vm_left[f.spot][f.pile + 1] = #left
		end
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
			SLOW.bag_got(n * 4000)
			if LOGS then log_(string.format("whole stacks: %d pieces banked, %d removed here; %d stacks left", n, d, #SLOW.sg)) end
			if LOGS then Core.Logs.pick(player(), Props.ROOM.said) end
		elseif lost and lost.x and not hers then
			local d = rest()
			if f.spot then SLOW.vm_lost[f.spot] = true end
			LOGN.n = 0
			if LOGS then log_(string.format("vault money: a stack of table %s went by itself (%d pieces were left), it comes back", tostring(f.spot), d)) end
		else
			SLOW.sg_wait[g] = (SLOW.sg_wait[g] or 0) + 1
			waits = true
			if SLOW.sg_wait[g] >= 12 then
				SLOW.sg_wait[g] = nil
				LOGN.n = 0
				if LOGS then log_(string.format("whole stacks: %d piece(s) gone, nothing banked for this stack: %d stay", #g - #left, #left)) end
				if hers then SLOW.bag_got((#g - #left) * 4000) end
				if LOGS then Core.Logs.pick(player(), Props.ROOM.said) end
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
	if waits then SLOW.bag_say() end -- the plugin answers: was it a whole pile?
end
function SLOW.vm_need(s: any): number
	local n = (s.n or 10) * 5
	local took = SLOW.vm_took[s.id] or {}
	for _ in took do n -= 5 end
	for pile, left in SLOW.vm_left[s.id] or {} do if not took[pile] then n -= 5 - left end end
	return n
end
-- THE GAME'S OWN PHYSICS (asked for by the user, 2026-12-31). The piles stand still, attached to an invisible holder: 300 loose bundles would cost too much. A bundle
-- like that cannot fall over, and after a bullet it could not be taken any more (reported by the user). So: bullets do not damage them, and the pile she aims a
-- weapon at, or that stands in a blast, is let go BEFORE it is hit. From then on its bundles are ordinary objects of the game, the same as the cash in the
-- lockers: they fall, fly and lie around by the game's physics and are taken with the game's own prompt.
function SLOW.vm_solid(e: any): () Props.tough(e) end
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
			if LOGS then log_("vault money: enough loose bundles, the other piles stay stacked and can be taken there") end
		end
		return
	end
	g.free = true
	local n = 0
	for _, o in g do
		if type(o) == "table" and o.e and vise.native.handle_valid(o.e) and nat(N.ENTITY_EXISTS, o.e) == true then
			Props.loose(o.e)
			n += 1
		end
	end
	SLOW.vm_freed = (SLOW.vm_freed or 0) + 1
	if SLOW.vm_freed <= 12 then
		LOGN.n = 0
		if LOGS then log_(string.format("vault money: pile %d of table %s belongs to the game's physics now, %d bundles (%s)", (g[1] and g[1].pile or 0) + 1, tostring(g[1] and g[1].spot), n, why)) end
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
		if LOGS then log_(string.format("vault money: piece size %.3f x %.3f x %.3f, lowest %.3f%s", w, d, h, low, ok and "" or " - not usable, using guesses")) end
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
-- HOW MUCH MAY LIE THERE AT ONCE (adapted from Bank Heist Mod v1.1.6 by SIEMIPIER). The game holds about 400 things made by mods and missions together, and some PCs went down while the last
-- tables were being filled. So the money, our people, cards, officers, cruisers and strips are counted together (mod_things_most); a table that does not fit waits. low_spec = one table at a time.
function SLOW.made_others(): number
	local n = 0
	for _, L in require("ZED_Core/ZED_NPC").CROWD.live do if L.e then n += 1 end end
	local C = SLOW.cards
	if C then
		for _ in C.ent or {} do n += 1 end
		for _, P in C.pad or {} do if P.e then n += 1 end end
	end
	for _, list in { Core.SLOW.heist.zones, Core.SLOW.heist.responses } do
		for _, Z in pairs(list) do n += #(Z.cops or {}) + #(Z.cruisers or {}) + (Z.helicopter and 3 or 0) end
	end
	for _, D in require("ZED_Core/ZED_SpikeStrip").down do n += #D.parts end
	return n
end
-- Since build .307 the plugin reads how many places the game really has left (Props.room). So many stay free, or a table waits: for the police that is still to come, for the game itself, and for the bag and what else
-- the game needs to take the money. Without the plugin's answer it is counted as before.
local KEEP, TIGHT, LAST = 70, 40, 22 -- below TIGHT a table she does not see is put away again, below LAST any
function SLOW.vm_fits(live: number, need: number): boolean
	local free = Props.room()
	if free and free - need - 1 < (live == 0 and TIGHT or math.clamp(tonumber(Core.CFG.mod_room_keep) or KEEP, TIGHT, 200)) then return false end
	if Core.CFG.low_spec == true then return live <= 10 end
	if live == 0 then return true end -- one table always
	if free then return live + need <= SLOW.VM_MAX end
	return live + need <= SLOW.VM_MAX and live + need + SLOW.made_others() <= math.clamp(tonumber(Core.CFG.mod_things_most) or 280, 150, 400)
end
-- THE GAME WENT DOWN WHILE A TABLE WAS BEING FILLED (the last note in the storage is in the middle of one): from now on fewer bundles at once on this PC. Another number in
-- vault_money_most starts from there again.
function SLOW.vm_learn(last: any): ()
	local most = math.clamp(math.floor(tonumber(Core.CFG.vault_money_most) or 300), 50, 300)
	local ok, had = pcall(vise.storage.get, "vm_cap")
	local cap = ok and type(had) == "table" and had.most == most and tonumber(had.cap) or most
	local n = tonumber(string.match(tostring(last), "^step %d+: table %d+, pile %d+ %((%d+) pieces out%)"))
	if n then
		cap = math.min(cap, math.max(100, math.floor((n - 1) / 50) * 50))
		pcall(vise.storage.set, "vm_cap", { cap = cap, most = most })
		pcall(vise.storage.set, "vm_trail", "seen")
	end
	SLOW.VM_MAX = math.clamp(cap, 50, 300)
	LOGN.n = 0
	if SLOW.VM_MAX < most then if LOGS then log_(string.format("vault money: the game went down while a table was being filled, at most %d bundles at once on this PC from now on", SLOW.VM_MAX)) end end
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
		if Props.is(o.m, SLOW.VM_KEY) and SLOW.MINE[o.e] and not Props.attached(o.e) then
			local known = false
			for _, g in SLOW.sg or {} do for _, p in ipairs(g) do known = known or p.e == o.e end end
			if not known then del(o.e) end
		end
	end
	local bases = {}
	if SLOW.vm_base[s.id] then bases[1] = SLOW.vm_base[s.id] end
	for _, o in SLOW.scan_near(ped, s.x, s.y, s.z - 1.0, 0.4) do
		if Props.is(o.m, SLOW.VM_BASE) and SLOW.MINE[o.e] then
			local mine = true
			for id, b in SLOW.vm_base do if b == o.e and id ~= s.id then mine = false end end
			if mine then bases[#bases + 1] = o.e end
		end
	end
	for _, b in bases do
		for _, o in SLOW.scan_near(ped, s.x, s.y, s.z, 1.0) do
			if Props.is(o.m, SLOW.VM_KEY) and Props.attached(o.e)
				and Props.holder(o.e) == b then del(o.e) end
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
				if vise.native.handle_valid(o.e) and Props.attached(o.e) then
					local ox, oy, oz, rz = SLOW.vm_seat(s, o.pile, o.layer)
					Props.attach(o.e, base, 0, ox, oy, oz, 0.0, 0.0, rz)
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
		Props.show(e, false)
		Props.solid(e, false)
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
	for _, k in { SLOW.VM_KEY, SLOW.VM_BASE } do Props.want(k) end
	for _ = 1, 120 do
		if Props.loaded(SLOW.VM_KEY) and Props.loaded(SLOW.VM_BASE) then break end
		vise.wait(0)
	end
	local bz = s.z - 1.0
	local base = nil
	for try = 0, 59 do
		if try % 15 == 0 then Props.make(SLOW.VM_BASE, s.x, s.y, bz) end
		vise.wait(0)
		for _, o in SLOW.scan_near(ped, s.x, s.y, bz, 0.4) do
			if Props.is(o.m, SLOW.VM_BASE) and not old[o.e] and Props.made(o.e) then
				local taken = false
				for _, b in SLOW.vm_base do if b == o.e then taken = true end end
				if not taken then base = o.e break end
			end
		end
		if base then break end
	end
	if not base then if LOGS then log_("vault money: the holder did not spawn at table " .. s.id) end return 0 end
	SLOW.vm_base[s.id], SLOW.vm_old[s.id] = base, nil
	SLOW.MINE[base] = true
	Props.hold(base, true)
	Props.solid(base, false)
	Props.show(base, false)
	nat(N.SET_COORDS, base, s.x, s.y, bz, false, false, false, 0.0)
	nat(N.SET_ENTITY_HEADING, base, s.h)
	local _, _, h = SLOW.vm_dims()
	local total, tries = 0, 0
	local ch, sh = math.cos(s.h), math.sin(s.h)
	local need = SLOW.vm_need(s)
	for pile = 0, (s.n or 10) - 1 do
		if SLOW.vm_took[s.id] and SLOW.vm_took[s.id][pile + 1] or SLOW.vm_left[s.id] and SLOW.vm_left[s.id][pile + 1] == 0 then continue end
		local ox, oy = SLOW.vm_seat(s, pile, 0)
		local wx, wy = s.x + ox * ch - oy * sh, s.y + ox * sh + oy * ch
		local g = {} :: { any }
		local most = math.clamp(SLOW.vm_left[s.id] and SLOW.vm_left[s.id][pile + 1] or 5, 1, 5)
		for _ = 1, 7200 do -- she has opened a puzzle meanwhile: it goes on when she is done
			if not (SLOW.CODE.on or SLOW.WIRE.on or SLOW.MIR.on) then break end
			vise.wait(0)
		end
		SLOW.vm_trail(string.format("table %d, pile %d", s.id, pile + 1))
		for round = 1, 6 do
			for k = #g, most - 1 do Props.make(SLOW.VM_KEY, wx, wy, s.z + 0.05 + k * (h + 0.01)) end
			tries += 1
			for _ = 1, 45 do -- (8 up to build .255: a slow PC needs longer, and then twice as many were made)
				vise.wait(0)
				pcall(SLOW.stack_tick) -- nothing else of the bank runs while a table is filled: what she takes from another one meanwhile is noticed here
				for _, o in SLOW.scan_near(ped, wx, wy, s.z + 0.12, 0.45) do
					if #g < most and Props.is(o.m, SLOW.VM_KEY) and not old[o.e]
						and Props.made(o.e) and not Props.attached(o.e) then
						SLOW.MINE[o.e] = true
						SLOW.vm_solid(o.e)
						local px, py, pz, rz = SLOW.vm_seat(s, pile, #g)
						Props.attach(o.e, base, 0, px, py, pz, 0.0, 0.0, rz)
						local t = {}
						for b = 1, 16 do t[b] = string.format("%02X", string.byte(o.e, b) or 0) end
						g[#g + 1] = { e = o.e, spot = s.id, pile = pile, layer = #g, x = wx, y = wy, z = s.z, item = SLOW.SG_ITEM.BDC9610CA967B2BB, hex = table.concat(t) }
					end
				end
				if #g >= most then break end
			end
			if #g >= most then break end
		end
		total += #g
		if #g > 0 then table.insert(SLOW.sg, g) end
	end
	vise.wait(0)
	SLOW.vm_trail("table " .. s.id .. " built")
	local extra = 0
	for _, o in SLOW.scan_near(ped, s.x, s.y, s.z, 1.0) do
		if Props.is(o.m, SLOW.VM_KEY) and not old[o.e] and Props.made(o.e) and not Props.attached(o.e) then
			SLOW.MINE[o.e] = true
			SLOW.kill(o.e)
			extra += 1
		end
	end
	SLOW.stack_save()
	SLOW.vm_chk[s.id] = { try = SLOW.vm_chk[s.id] and SLOW.vm_chk[s.id].try or 0, built = true, need = need }
	LOGN.n = 0
	if LOGS then log_(string.format("vault money: table %d: %d of %d pieces ($%d), %d rounds, %d old and %d late pieces removed", s.id, total, need, total * 4000, tries, wiped, extra)) end
	return total
end
function SLOW.vm_check(ped, s: any): ()
	local c = SLOW.vm_chk[s.id]
	local base = SLOW.vm_base[s.id]
	local all, gone, loose, off = 0, 0, 0, 0
	local ch, sh = math.cos(s.h), math.sin(s.h)
	local px, py, pz = nat(N.GET_ENTITY_COORDS, ped, true)
	local near = type(px) == "number" and dist(px, py, pz, s.x, s.y, s.z) < 3.5
	for _, g in SLOW.sg or {} do
		if g[1].spot == s.id then
			if near then -- she is taking something from it right now: never rebuilt then, that could take a bundle out of her hands. Looked at again later
				for _, o in ipairs(g) do if not vise.native.handle_valid(o.e) or nat(N.ENTITY_EXISTS, o.e) ~= true then return end end
			end
			for _, o in ipairs(g) do
				all += 1
				if not vise.native.handle_valid(o.e) or nat(N.ENTITY_EXISTS, o.e) ~= true then gone += 1
				elseif g.free then -- she touched it already: it lies where the game lets it lie
				elseif not Props.attached(o.e) then loose += 1
				else
					local ox, oy, oz = SLOW.vm_seat(s, o.pile, o.layer)
					local x, y, z = nat(N.GET_ENTITY_COORDS, o.e, true)
					if type(x) ~= "number" or dist(x, y, z, s.x + ox * ch - oy * sh, s.y + ox * sh + oy * ch, s.z - 1.0 + oz) > 0.03 then off += 1 end
				end
			end
		end
	end
	if c.built then gone += math.max(0, math.min(c.need, SLOW.vm_need(s)) - all) end -- what she has taken since is not missing
	LOGN.n = 0
	if LOGS then log_(string.format("vault money: check table %d: %d pieces, %d gone, %d loose, %d out of place, holder %s", s.id, all, gone, loose, off,
		base and nat(N.ENTITY_EXISTS, base) == true and "ok" or "missing")) end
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
	if MAP.on and MAP.page == "money" then return true end
	if s.z > 2.0 then -- the vault upstairs: its money is only there once its door (X29) has been opened, or she is in there some other way
		SLOW.up_open = SLOW.up_open or math.abs(tonumber(nat(N.DOOR_GET_RATIO, SLOW.UP_DOOR)) or 0.0) > 0.1 or dist(x, y, z, s.x, s.y, s.z) < 3.0
		return SLOW.up_open == true
	end
	if not m or V.blown or V.t then return true end
	return ((KIT :: any).breach or 0) > 0 and dist(x, y, z, m.x, m.y, m.z) < 9.0 or SLOW.bang_ratio() > 0.1
end
SLOW.VM_KEEP = 80
SLOW.UP_DOOR = "0xA79C5AEEB358755F"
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
		if okt and last ~= nil then if LOGS then log_("vault money: the last session ended at " .. tostring(last)) end end
		SLOW.vm_learn(okt and last or nil)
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
		if n > 0 then if LOGS then log_(string.format("vault money: %d objects from before the reload removed", n)) end end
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
				if not ok then if LOGS then log_("vault money: " .. tostring(err)) end end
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
			if not ok then SLOW.vm_chk[s.id] = nil if LOGS then log_("vault money: " .. tostring(err)) end end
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
	local free, all_ = Props.room()
	if free and free < TIGHT and live > 50 then -- nearly full: before the game stops itself, the farthest table goes and comes back when there is room
		local go, far = nil, 0.0
		for _, s in spots do
			if SLOW.vm_base[s.id] then
				local d = dist(x, y, z, s.x, s.y, s.z)
				local ok, seen = pcall(vise.native.call, "CAMERA::IS_SPHERE_VISIBLE", "v3,f32->b", s.x, s.y, s.z, 0.6)
				if d > far and (free < LAST or d > 2.5 and ok and seen ~= true) then go, far = s, d end
			end
		end
		if go then
			SLOW.vm_busy = true
			pcall(SLOW.vm_wipe, ped, go)
			SLOW.stack_save()
			SLOW.vm_busy = false
			SLOW.vm_done[go.id], SLOW.vm_chk[go.id] = nil, nil
			LOGN.n = 0
			if LOGS then log_(string.format("vault money: table %d put away, only %d of %d places are free in the game; $%d left on it", go.id, free, all_ or 0, SLOW.vm_need(go) * 4000)) end
			return
		end
	end
	for _, s in spots do
		local here = math.abs(z - s.z) < 3.0
		local shut = here and s.z > 2.0 and not SLOW.vm_open(s, x, y, z)
		if SLOW.vm_done[s.id] and (not here or shut) and SLOW.vm_base[s.id] then
			SLOW.vm_busy = true
			pcall(SLOW.vm_wipe, ped, s)
			SLOW.stack_save()
			SLOW.vm_busy = false
			SLOW.vm_done[s.id], SLOW.vm_chk[s.id] = nil, nil
			LOGN.n = 0
			if LOGS then log_(string.format("vault money: table %d put away (%s), $%d left on it", s.id, shut and "its vault is shut" or "other floor", SLOW.vm_need(s) * 4000)) end
			live = 0
			for _, g in SLOW.sg or {} do live += #g end
		end
		local d = dist(x, y, z, s.x, s.y, s.z)
		if not SLOW.vm_done[s.id] and here and SLOW.vm_need(s) > 0 and d < bd and SLOW.vm_open(s, x, y, z) then best, bd = s, d end
	end
	if not best then return end
	if not SLOW.vm_fits(live, SLOW.vm_need(best)) then
		if SLOW.vm_full ~= live then
			SLOW.vm_full = live
			LOGN.n = 0
			local others, limit = SLOW.made_others(), Core.CFG.low_spec == true and "one table at a time" or "limit " .. SLOW.VM_MAX
			if LOGS then log_(string.format("vault money: table %d waits, %d bundles and %d other things of ours are out (%s), places free in the game: %s", best.id, live, others, limit, tostring(free))) end
		end
		return
	end
	-- the game has room for a fixed number of objects: with fewer than VM_KEEP left over the table waits
	local room, all = SLOW.vm_room()
	if room and room - SLOW.vm_need(best) - 1 < SLOW.VM_KEEP then
		if SLOW.vm_tight ~= live then
			SLOW.vm_tight = live
			LOGN.n = 0
			if LOGS then log_(string.format("vault money: table %d waits, the game has %d of %d places for objects free", best.id, room, all or 0)) end
		end
		return
	end
	SLOW.vm_tight = nil
	SLOW.vm_done[best.id], SLOW.vm_busy = true, true
	local ok, err = pcall(SLOW.vm_put, ped, best)
	SLOW.vm_busy = false
	if not ok then if LOGS then log_("vault money: " .. tostring(err)) end end
end

-- ===== LOOT IN THE SMALL LOCKERS of the vault: she shoots one open, and sometimes something lies in it =====
local function aim_ray(ped: any): (string?, any)
	local cx, cy, cz = nat(N.CAM_COORD)
	local rx, _, rz = nat(N.CAM_ROT, 2)
	if type(cx) ~= "number" or type(rx) ~= "number" then return nil, nil end
	if math.abs(rx) > 6.3 or math.abs(rz) > 6.3 then rx, rz = math.rad(rx), math.rad(rz) end
	local dx, dy, dz = -math.sin(rz) * math.cos(rx), math.cos(rz) * math.cos(rx), math.sin(rx)
	local probe = nat(N.LOS_PROBE, cx, cy, cz, cx + dx * 40, cy + dy * 40, cz + dz * 40, -1, ped, 4)
	if type(probe) ~= "number" or probe == 0 then return nil, nil end
	local hit, hpos, hnorm, hent = buffer.create(64), buffer.create(64), buffer.create(64), buffer.create(16)
	nat(N.SHAPE_RESULT, probe, hit, hpos, hnorm, hent, false)
	if buffer.readi32(hit, 0) == 0 then return nil, nil end
	local pos = { x = buffer.readf32(hpos, 0), y = buffer.readf32(hpos, 4), z = buffer.readf32(hpos, 8) }
	local ent = buffer.tostring(hent)
	local model = vise.native.handle_valid(ent) and nat(N.GET_ENTITY_MODEL, ent) or nil
	return type(model) == "string" and "0x" .. string.upper(string.sub(model, 3)) or nil, pos
end
SLOW.FILL = { q = {} :: { any }, spots = {} :: { any }, made = {} :: { any }, asked = false,
	wall = "0xAC811E2FB2108556", boxes = { "0xE4A78CEC641A1112", "0xA46BCC5B8CC063F4" },
	cash = "0xCD618C56171950A2", gems = "0x69C287D1C3AEC28E",
	loot = {
		"0xC7C9683ED955DFAE", "0x30310B5AE0CB1AA4", "0xC5A418B61A19EE87", "0xD9D20D66C1F566C0", "0xD3D3CFCA17D54A6D", "0x7C2A6834E8126EBC",
		"0xCFC2061A2F863A6C", "0x04AEB13B59C6E82E", "0x5BB1AE42914D08D8", "0x431D7D57B87B378B", "0x2575665343C693A1", "0x027F7D402D6E72C6",
		"0x511584C421A8E33D", "0xABBC0CD7075A8806", "0x1C98EAD6BDF2E1C0", "0x157AF4612453B94D", "0xE80FA4F45C021B76", "0x5470C83CD5D34AB5",
		"0xEFFFD54F1D2716A5", "0x87404901322AE615", "0xB8F7F201163058E3", "0x02F0A54EDC3001D2", "0xA696888355E27D7A", "0x835467D409DEC45F",
		"0xA52EB6EE3D6D2989", "0x4AC0C875D0CA22B7", "0x6AEB78E1D02E5460", "0x7B6FEE9FCA26241B", "0x8670CFF00E6A21A2", "0x12607DC663ABA62B",
		"0x553E0B96439B7133", "0xA58F01EEDEA115E1", "0x36B249628227C613", "0xC8EBED70ABE6C7A3", "0x6E0051F4509277B7", "0x96CBFC2474941578",
		"0xBDC9610CA967B2BB", "0xCD618C56171950A2", "0xBD2A16E130122F21", "0x12ED3C80EFE31982", "0xDFBAD4AE3DE8D159", "0xC245A457A083B27E",
		"0xD272163847A7E566", "0x700A7B9C80F38305", "0x016D1AEB8A3E48D9", "0xE9B93D92C153ECB5", "0x3599C138B724163D", "0xC02B1330023C3C80",
		"0x33812FEADA58AB2F", "0xCBB396010E97BBD7", "0x53F5C08B01E85891", "0x9DD354F039C69EC7", "0xDDDCF9C971EFC8D6", "0x43D7F2A355812703",
		"0x99B4D5245434442A", "0x984F3DE9F93EE2CD", "0x4622341466E1FC28", "0x6CE1C77FC589BB0A", "0xAB291F1A62BEA86E", "0xB70B0947AD626E7B",
		"0xFD9524DB2F9E8205", "0x4BE895B7477AA36D", "0xDB571EC1D236377B", "0x6617D8869E9FB710", "0x69C287D1C3AEC28E", "0xEDE127ABF12E9D32",
		"0x829A6A27DD16B256", "0xEAC5CEF31D1D305D", "0x61BB9BF638014684", "0xC6A6113C2A8959A1", "0xAC5D0B28C1F6FA64", "0x45075705CC9B5130",
		"0x74EFFD6EDC188807", "0xE469D8051CD462C4", "0xF1F19320D4AE81EE", "0xB1DD460FE6E62BEF", "0xFA161DCB900A9258", "0xC8BBEB480E43AB44",
		"0x948126A18D535287", "0x6B8A49D58760F47B", "0x874395619D7154EA", "0x65D943A461954265", "0xCD54D8DFD62038EC", "0x5C326CD71A2E708D",
		"0xE6CF196F34C8891E", "0xE3827BCEDEDAF9E6", "0x62A5397F8EF19F47", "0xFEB687F05F668B2D", "0x3ACB277CF79A37B2", "0x39C1F616D04E11E6",
		"0xEC2CD56AA352595B", "0xC2AF22DA1DFBF013", "0xC25BCF927B3C3022", "0xE8F3AE49843C38A3", "0x2DA4072112343E0F", "0xAE5B79177A968498",
		"0x4C2D6B9B0289C890", "0x0B3602A3CBB4B3C7", "0xBFBE1F3F93A833CE", "0xFF8B3E411C1167FA", "0xC96D64D0BC1F5C56", "0x213AA1F7B0845B0B",
		"0x4A543B4CBC6C0C83", "0x7D70BEC5A5387907", "0xDE13AF301EE7E397", "0x411529DFA70F0826", "0x2BB078243368D79B", "0x9BC373C8FACDF075",
		"0x1C2DD82D1452E9FB", "0x925FE2D690EE519F", "0xC14E0D0278ACCDA4", "0x95AF6A8E855DF338", "0x6035749AC4139137", "0x41054BB62A72C184",
		"0x7C5A02ED6570C399", "0x1E9400161524EE6D", "0x1C855826A2F5AFD2", "0xAC1E7338AB198C8E", "0xE26DFC73F93B57C0", "0x2404839A23947A30",
		"0x9BCBE90817360D1A", "0x236919E55A2F6956", "0x30F7B02D4308A168", "0x98D776DCAB6FE0ED", "0x9AFAF447BC1C96CE", "0xFBE7A0A7D75D8BCB",
		"0xFBC74DA20F40423A", "0x6BE6672496CB1ADA", "0xEDF226BDECAD13E9", "0x9DC39A3EE8BFF591", "0x7028CDB93BB82548", "0xEE2D64A931532A79",
		"0xAC0D7BEF9C9804C7", "0x3262AF799F4256B0", "0x780D34CA17DD268C", "0xCED5A017FA6A2C9F", "0x9BDEAD2FDBB494AB", "0x52D38534A0CBDA9D",
		"0x87158C198ED5847D", "0xB8332A1FE58BBBE5", "0xF638699B0D21B98E", "0x767D8C9098EBA3AE", "0x0B27F31D60A35201", "0x8BC412577E254F4D",
		"0x3CD0FB9012983D63", "0x573170C776ED1B37", "0x2695DBAD08642C13", "0xCD9EBF3EB5AFC126", "0x3599B79B4F0E2AB1", "0xF1245EA5F5417FCB",
		"0xABAA2C79CB0F5EDC", "0xABAA27E4E327F32C", "0x74755A92DD1AF8E8", "0xA518D6DC1179B9BE", "0xBB5ED1E0C1B81E14", "0x9299CB3BAF0623E0",
		"0x10971A2D91887CE8", "0xECB750FA16E48A15", "0xCA3D1140C610471F", "0x80939A7D642026F0", "0xCF401F1574C4DCCC", "0xEA25E4FF5818FB02",
		"0x6015259DC161C3B1", "0x381ABB59DEFECB36", "0xDEBC49E32D51FEA7", "0x81D1446432C248DA", "0x15139100C3264604", "0xA9D07EFF4C8C2BD3",
		"0xFBD6767189E79FD7", "0xCC49653CA89E7856", "0x0C8BD86BA2414B35", "0x6ECA459002E6AB17", "0xB133DD68681E47E6", "0x00F9A4E7D615EFAB",
		"0x52A8146D048E377F", "0x3678CF35C3A425B8", "0x6C00709E9E7EA450", "0xE0E79A942FE47901", "0xEB20CCF9E20A45E8", "0x487BEFFAF4956610",
		"0x02EE69B8D83DC9AD", "0xEAE8E3A3756BD62E", "0x416271DB8B6E1F37", "0x5ED0DE1F61F75D51", "0xA6F23023D0252F8E", "0xAF67CE8A6A4FDB04",
		"0xC1E86424F1CECDCB", "0xB3378AB85DE9E166", "0xB2C19A7049F9C5AB", "0x50FFEDFD1E072396", "0xF13972907929244D", "0xF40688934D08F508",
		"0x8F60140FF705A341", "0xFAC30A996732A3F1", "0xC278E526D92A4F0C", "0xEAC83181A182AAAE", "0x469760037144CCB4", "0x482B36F9313E2381",
		"0x32A76E4D3DC29C0E", "0xBB57A5ECE4B7BDC1", "0xA72C773CC75195F6", "0xEC04EA63BEC22302", "0x47F147C481712832", "0x44E32B2C09F77DEE",
		"0x9A4384230EBB2B11", "0x3AF8F7FDB4624662", "0xB5830C0B19B19B15", "0x31A39E901CF8A1E0", "0x3D4E6BAB298C4404", "0x6400BAAC1F0E6FCC",
		"0xDF1B1A0786278C9C", "0xE8FDDEEB91AE4AF3", "0x6141F469A30D7A68", "0xD39A6963F2650FB5", "0xE21E936483AAA52E", "0x7475CF12A70F63A0",
		"0xBD1A9B240250278D", "0x550AFCF066DFCD33", "0xB99790C7B0BD7BE9", "0x7795F744C7EA9EAB", "0x1B5C3BB49E81530B", "0x5C9FFF05286B9054",
		"0x5028F5B83E364D18", "0x6B58CA7138F6819A", "0x7A14F2F38548AEB7", "0x6B9EF4A0594238CC", "0x4D59533840BD4C6D", "0x6F30E2D2D291506E",
		"0xCD86B441BF06884A", "0x7DAF62A15C4762F4", "0x89BFA0CC9F8FEE26", "0xE021D46233012D51", "0x19B6868FF30B2A5C", "0x38D594D67231B5E3",
		"0xBE5DF6901672317A", "0x892FA7F8E9AF9CA9", "0xBEE66D3D1E04FBD2", "0x2ED3EE33ED341BB8", "0x0A72316A154ED3DC", "0x0BFF230EA48D183A",
		"0x75E5091F00937DAB", "0x9B3B085FA81A1E2C", "0xEF0E41BF77FF0880", "0xF39C66B122D440B1", "0x0F9AD4AE26839A80", "0x88D08EC933D1A04C",
		"0x43B79C4FE23EC459", "0xA3C3545CDECDAA3C", "0x01562FD6ACE829C9", "0xE2DE160ED8CD10C7", "0xA1D4316986F67948", "0x3C9505901757566A",
		"0x3CE38E8B9614E598", "0x5F99F9E7ED86C391", "0xDC7CE92A3A44B3DE", "0x2035B2DB76704308", "0xD7A291FA6F10405B", "0x9D2F2608BEE30465",
		"0x4F90BA394C93F049", "0x1BA065CABD498193", "0xD2CC05B1FD0C4990", "0xDB074155EC59BB12", "0x084A601BAD8B21BA", "0x684E9E02C2D3DADF",
		"0x65DD0D4A9217254B", "0xFAD3AA4D58CAA593", "0x66F7326C4DA64C21", "0x1CF5FF086CF6A253", "0x27D177B62588F5C5", "0xF3A314AE974B8C75",
	 } }
function SLOW.fill_clear(): ()
	for _, o in ipairs(SLOW.FILL.made) do
		SLOW.kill(o.ent)
	end
	SLOW.FILL.q, SLOW.FILL.spots, SLOW.FILL.made = {}, {}, {}
end
function SLOW.fill_near(o: any): any
	for _, c in ipairs(SLOW.scan_near(player(), o.x, o.y, o.z, 0.8, true)) do
		if string.lower(c.m) == string.lower(o.key) and not o.old[c.e] and not SLOW.MINE[c.e] then
			SLOW.MINE[c.e] = true
			return c.e
		end
	end
	return nil
end
function SLOW.fill_shot(p: any): ()
	local F = SLOW.FILL
	if #F.q < 20 then F.q[#F.q + 1] = { x = p.x, y = p.y, z = p.z, t = 1.0, tries = 0 } end
	if not F.asked then
		F.asked = true
		Props.want(F.cash)
		Props.want(F.gems)
	end
end
function SLOW.fill_ray(ped, q: any, x: number, y: number, z: number): (string?, any, any)
	local dx, dy, dz = q.x - x, q.y - y, q.z - (z + 0.5)
	local k = 1 + 0.4 / math.max(0.3, math.sqrt(dx * dx + dy * dy + dz * dz))
	local probe = nat(N.LOS_PROBE, x, y, z + 0.5, x + dx * k, y + dy * k, z + 0.5 + dz * k, -1, ped, 4)
	if type(probe) ~= "number" or probe == 0 then return nil, nil, nil end
	local hit, hpos, hnorm, hent = buffer.create(64), buffer.create(64), buffer.create(64), buffer.create(16)
	nat(N.SHAPE_RESULT, probe, hit, hpos, hnorm, hent, false)
	local e = buffer.tostring(hent)
	if buffer.readi32(hit, 0) == 0 or not vise.native.handle_valid(e) then return nil, nil, nil end
	local m = nat(N.GET_ENTITY_MODEL, e)
	return type(m) == "string" and "0x" .. string.upper(string.sub(m, 3)) or nil,
		{ x = buffer.readf32(hpos, 0), y = buffer.readf32(hpos, 4), z = buffer.readf32(hpos, 8) }, e
end
function SLOW.fill_open(ped, q: any, x: number, y: number, z: number): boolean
	local F = SLOW.FILL
	if not q.at then
		local m, at, e = SLOW.fill_ray(ped, q, x, y, z)
		for _, k in ipairs(F.loot) do
			if k == m then if LOGS then log_("locker: already full, seen " .. k) end return true end
		end
		local box = m == F.boxes[1] or m == F.boxes[2]
		if not at or (m ~= F.wall and not box) then
			q.tries += 1
			q.t = 0.5
			if q.tries >= 8 then if LOGS then log_("locker: view blocked by " .. tostring(m)) end return true end
			return false
		end
		for _, s in ipairs(F.spots) do
			if dist(s.x, s.y, s.z, q.x, q.y, q.z) < 0.2 then return true end
		end
		F.spots[#F.spots + 1] = q
		local deep = dist(q.x, q.y, q.z, at.x, at.y, at.z)
		q.at = { x = q.x, y = q.y, z = q.z }
		q.hole = m == F.wall and deep > 0.08 and deep < 0.8 and { x = at.x, y = at.y, z = at.z } or nil
		if LOGS then log_(string.format("locker %d: ray hits %s, %.2f m behind the shot", #F.spots, box and "its door" or "the wall", deep)) end
	end
	local at = q.at
	local where = string.format("shot (%.2f, %.2f, %.2f)", q.x, q.y, q.z)
	local from = q.k or 1
	for i = from, math.min(#F.loot, from + 44) do
		local k = F.loot[i]
		if nat(N.OBJ_EXISTS, at.x, at.y, at.z, 0.25, k, false) == true then
			if LOGS then log_("locker: already full, " .. k .. ", " .. where) end
			return true
		end
	end
	q.k = from + 45
	if q.k <= #F.loot then return false end
	if q.roll == nil then q.roll, q.gems = math.random() < CFG.locker_fill, math.random() < CFG.locker_gems end
	if #F.made >= CFG.locker_max then if LOGS then log_("locker: enough loot for this vault") end return true end
	if not q.roll then if LOGS then log_("locker: stays empty, " .. where) end return true end
	local gems = q.gems
	local key = gems and F.gems or F.cash
	if not Props.loaded(key) then if LOGS then log_("locker: model not loaded yet") end q.t = 0.5 q.tries += 1 return q.tries >= 8 end
	local dx, dy = x - at.x, y - at.y
	local d = math.max(0.1, math.sqrt(dx * dx + dy * dy))
	local o = { x = at.x + dx / d * 0.15, y = at.y + dy / d * 0.15, z = at.z + 0.05, key = key, t = 0.3, n = 0 } :: any
	if q.hole then o.x, o.y, o.z = (at.x + q.hole.x) / 2, (at.y + q.hole.y) / 2, at.z end
	o.old = SLOW.seen_near(ped, o.x, o.y, o.z, 1.5)
	local ok = Props.make(key, o.x, o.y, o.z)
	if LOGS then log_("locker: " .. (gems and "gems" or "cash") .. " created=" .. tostring(ok) .. ", " .. where) end
	if ok then F.made[#F.made + 1] = o end
	return true
end
function SLOW.fill_tick(ped, x: number, y: number, z: number, dt: number): ()
	local F = SLOW.FILL
	for i = #F.q, 1, -1 do
		local q = F.q[i]
		q.t -= dt
		if q.t <= 0 and SLOW.fill_open(ped, q, x, y, z) then table.remove(F.q, i) end
	end
	for _, o in ipairs(F.made) do
		if not o.done then
			o.t -= dt
			if o.t <= 0 then
				o.t = 1.0
				if not o.ent then
					o.ent = SLOW.fill_near(o)
					o.n += 1
					if not o.ent and o.n >= 5 then o.done = true if LOGS then log_("locker: object not found") end end
				elseif not vise.native.handle_valid(o.ent) or nat(N.ENTITY_EXISTS, o.ent) ~= true then
					o.ent, o.done = nil, true
					if LOGS then log_("locker: object taken") end
				elseif not o.told then
					o.told = true
					SLOW.vm_solid(o.ent)
					local ex, ey, ez = nat(N.GET_ENTITY_COORDS, o.ent, true)
					if type(ex) == "number" then if LOGS then log_(string.format("locker: object asked (%.2f, %.2f, %.2f), rests at (%.2f, %.2f, %.2f)", o.x, o.y, o.z, ex, ey, ez)) end end
				end
			end
		end
	end
end
function SLOW.fill_scan(ped: any, x: number, y: number, z: number, dt: number): ()
	if SLOW.BANG and SLOW.BANG.blown and not SLOW.REST.closed then
		if nat(N.SHOOTING, ped) == true then
			local model, hit = aim_ray(ped)
			if hit and model == SLOW.FILL.wall then SLOW.fill_shot(hit) end
		end
		SLOW.fill_tick(ped, x, y, z, dt)
	end
end
end
