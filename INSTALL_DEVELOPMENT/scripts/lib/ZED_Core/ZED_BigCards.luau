-- ============================================================================
-- ZED_Bank BIG ONE: CARDS AND READERS - the keycards that lie around, picking them up, the keypads and card readers next to the doors, the roof alarm box.
--   SLOW.cards.have.card1 / card2 / blank      what she carries        SLOW.has_card("card1" | "card2" | "any")
--   SLOW.CARD_NAME[role]  words        SLOW.card_spawn(...)  puts a card down        SLOW.keypad_tick / keypad_swap  the readers and their lights
-- Adapted (changed) from Bank Heist Mod v1.1.0 by SIEMIPIER (https://github.com/SIEMIPIER/Bank-Heist-Mod). GTA VI + VISE only, see AI_MODDING_CONTEXT.md.
-- A part of the Big One: only ZED_BigHeist.luau loads it, with E = what the adapter hands over. SLOW, CFG and N are the Big One's OWN
-- tables (settings: big_one in ZED_Settings.luau), not the ones of the eight small banks. Everything here hangs on SLOW, so the parts
-- call each other through it: SLOW.door_name(id), SLOW.cards.have, ...
-- ============================================================================
return function(E: any): ()
local Core = require("ZED_Core/ZED_Core")
local Notice = require("ZED_Core/ZED_Notice")
local NPC = require("ZED_Core/ZED_NPC") -- customers, staff, guards, witnesses
local ACQ = E.ACQ
local CFG = E.CFG
local LOGN = E.LOGN
local N = E.N
local S = E.S
local SLOW = E.SLOW
local VAULTS = E.VAULTS
local dist = E.dist
local log_ = E.log_
local nat = E.nat
local save_state = E.save_state
local wp_drop = E.wp_drop

SLOW.CARD_KIND = { s1_card = "card1", s3_card = "blank" }
SLOW.CARD_NAME = { card1 = "SECURITY CARD", card2 = "SERVER CARD", blank = "BLANK CARD", any = "BANK CARD" }
-- Does she carry the card for this role? "any" (card = "any" on a door) = one of the two access cards; the blank one opens nothing.
function SLOW.has_card(role: string): boolean
	local have = SLOW.cards.have
	if role == "any" then return have.card1 == true or have.card2 == true end
	return have[role] == true
end
SLOW.CARD_LOOKS = {
	{ "0xC6F5D49ABAC8D1E3", "ours: security", own = true },
	{ "0xECE5BC4843BE4724", "ours: blank", own = true },
	{ "0x693944BBD0878746", "ours: server", own = true },
	{ "0xEB1BF97ACEA774ED", "keycard 1" },
	{ "0xE5AAE86BEBF5BA66", "keycard 2" },
	{ "0x2921A1782E05A079", "keycard 3" },
	{ "0x4BA7699FDE475173", "keycard 4" },
	{ "0xF61024FF76764507", "keycard 5" },
	{ "0x553EF7A9DE71ED1B", "ID card" },
	{ "0x2BD6BCF9752BDF92", "bank card" },
} :: { any }
SLOW.CARD_PLAN_B = 4
function SLOW.card_look(m: any): number
	if SLOW.cards.fall[m.kind] then return SLOW.CARD_PLAN_B end
	if m.skin then for n, l in SLOW.CARD_LOOKS do if l[1] == m.skin then return n end end end
	return m.kind == "s1_card" and 1 or 2
end
SLOW.cards = { all = {}, pick = {}, swept = {}, t = 0, have = {}, open = {}, shut = {}, pos = {}, ent = {}, try = {}, list = {}, doors = {}, fall = {}, pad = {}, pad_n = {} } :: any
-- THE CARDS IN FOCUS (as wished by the user 2026-12-31): while the game shows its Focus view, the cards join the game's own "entity masks", the looks it
-- gives people and things then, also through walls. Natives: VISE docs, re-shards/hud-ui-camera and combat-weapons-law.
-- card_focus_look = number of the look in the game's list (CPlayerFocusSpecialAbility, EntityMaskProfiles): 1 default, 2 interactable, 3 discoverable,
-- 4 studied, 5 enemy ... 35; 0 = off. Look 2 is SEEN in game (build .160, slow motion while aiming).
-- WHICH FOCUS: aiming in slow motion is the special ability, slot 0 (seen). The dark blue view without aiming is not; which of the other signals says
-- so is not known yet, so all of them are asked and written to the log. One that is true from the start does not count until it was false once.
local FOCUS_ON, FOCUSING = { "PLAYER::IS_SPECIAL_ABILITY_ACTIVE", "h,i32->b" }, { "PLAYER::_IS_PLAYER_INTERACTIVE_FOCUSING", "i32->b" }
local MASK_ADD, MASK_OFF = { "GRAPHICS::_ADD_ENTITY_TO_ENTITY_MASK", "h,i32->" }, { "GRAPHICS::_REMOVE_ENTITY_FROM_ENTITY_MASK", "h->" }
local FOCUS_TARGET = { "ENTITY::_SET_ENTITY_IS_FOCUS_TARGET", "h,b->" }
SLOW.CARD_FOCUS = { on = {}, ringed = {}, active = false, said = 0, sig = {} } :: any -- on[card] = the look it has now
local SIGNALS = {
	{ "special ability 0 (aiming)", function(ped: any): any return nat(FOCUS_ON, ped, 0) end },
	{ "special ability 1", function(ped: any): any return nat(FOCUS_ON, ped, 1) end },
	{ "special ability 2", function(ped: any): any return nat(FOCUS_ON, ped, 2) end },
	{ "special ability 3", function(ped: any): any return nat(FOCUS_ON, ped, 3) end },
	{ "interactive focus", function(_: any): any return nat(FOCUSING, 0) end },
} :: any
local function focus_view(ped: any): boolean
	local F, any_ = SLOW.CARD_FOCUS, false
	for n, s in ipairs(SIGNALS) do
		local G = F.sig[n]
		if not G then G = { armed = n == 1, was = nil, said = 0 } F.sig[n] = G end
		local now = s[2](ped) == true
		if not now then G.armed = true end
		if now ~= G.was and G.said < 6 and (now or G.was ~= nil) then
			G.said += 1
			LOGN.n = 0
			log_("cards: focus signal " .. s[1] .. (now and " on" or " off") .. (now and not G.armed and " (from the start, does not count)" or ""))
		end
		G.was = now
		any_ = any_ or now and G.armed
	end
	return any_
end
-- THE RING that pulses around some things in Focus is an effect the game itself puts on them (EntityVFXConfig in the same file: seen up to 10 m). No native is
-- documented that asks for it, so these are candidates: what they do to a card is NOT known yet. card_focus_ring = 0 (none) to 6. The testing version's
-- menu goes through them, each one on a freshly made card; the name is in the log before the call.
local RINGS = {
	{ "PLAYER::_REGISTER_ENTITY_INTERACTIVE_FOCUS", "h->u32" },
	{ "ENTITY::_REGISTER_LOOTABLE_ENTITY", "h->b" },
	{ "OBJECT::_SET_OBJECT_TARGETTABLE_FOCUS", "h,b,b->", true, false },
	{ "ENTITY::_SET_CARRIABLE_PICKUP_LIGHT", "h,b->", true },
	{ "ENTITY::_SET_ENTITY_OBJECT_INTERACTION_FLAG", "h,b->", true },
	{ "GRAPHICS::_SET_HIGHLIGHT_FOR_ENTITY", "h,b,v3->", true, 0.6, 0.5, 1.0 },
} :: any
local function ring_on(e: any): ()
	local F = SLOW.CARD_FOCUS
	local n = math.clamp(math.floor(tonumber(F.ring or CFG.card_focus_ring) or 0), 0, #RINGS)
	if n == 0 or F.ringed[e] == n then return end
	F.ringed[e] = n
	local R = RINGS[n]
	LOGN.n = 0
	log_(string.format("cards: ring test %d, %s", n, R[1]))
	local ok, got = pcall(vise.native.call, R[1], R[2], e, table.unpack(R, 3))
	log_(string.format("cards: ring test %d: %s, %s", n, ok and "taken" or "refused", tostring(got)))
end
local function focus_off(e: any): ()
	local F = SLOW.CARD_FOCUS
	if e == nil or not F.on[e] then return end
	F.on[e] = nil
	if not (vise.native.handle_valid(e) and nat(N.ENTITY_EXISTS, e) == true) then return end
	nat(MASK_OFF, e)
	nat(FOCUS_TARGET, e, false)
end
Core.SLOW.card_focus = function(ped: any): () -- every frame, from ZED_BankState.luau: a tick that never waits
	local F, C = SLOW.CARD_FOCUS, SLOW.cards
	if next(C.ent) == nil and next(F.on) == nil then return end
	local look = math.clamp(math.floor(tonumber(F.look or CFG.card_focus_look) or 2), 0, 35)
	local active = look > 0 and ped ~= nil and next(C.ent) ~= nil and (focus_view(ped) or F.always == true)
	if active ~= F.active then
		F.active = active
		F.said += 1
		if F.said <= 6 then
			LOGN.n = 0
			log_("cards: focus " .. (active and "on, the cards get look " .. look or "off"))
		end
	end
	for _, e in pairs(C.ent) do
		if F.ringed[e] == nil or F.ring then
			if vise.native.handle_valid(e) and nat(N.ENTITY_EXISTS, e) == true then ring_on(e) end
			F.ringed[e] = F.ringed[e] or 0
		end
	end
	if not active then
		if next(F.on) ~= nil then for e in pairs(table.clone(F.on)) do focus_off(e) end end
		return
	end
	for _, e in pairs(C.ent) do
		if F.on[e] ~= look and vise.native.handle_valid(e) and nat(N.ENTITY_EXISTS, e) == true then
			if F.on[e] then nat(MASK_OFF, e) end
			F.on[e] = look
			nat(MASK_ADD, e, look)
			nat(FOCUS_TARGET, e, true)
		end
	end
end
-- the testing version's menu
Core.SLOW.card_focus_next = function(): number -- the next look
	local F = SLOW.CARD_FOCUS
	F.look = math.floor(tonumber(F.look or CFG.card_focus_look) or 2) % 35 + 1
	LOGN.n = 0
	log_("cards: look in focus is now " .. F.look)
	return F.look
end
Core.SLOW.card_focus_always = function(): boolean -- the look without any focus
	local F = SLOW.CARD_FOCUS
	F.always = not F.always
	LOGN.n = 0
	log_("cards: look always on: " .. tostring(F.always))
	return F.always
end
Core.SLOW.card_ring_next = function(): number -- the next candidate for the ring, on new cards; 0 = none
	local F = SLOW.CARD_FOCUS
	F.ring = (math.floor(tonumber(F.ring or CFG.card_focus_ring) or 0) + 1) % (#RINGS + 1)
	table.clear(F.ringed)
	for _, kind in { "s1_card", "s3_card" } do if SLOW.cards.ent[kind] then SLOW.card_drop(kind) end end
	return F.ring
end
function SLOW.card_drop(kind: string): ()
	local C = SLOW.cards
	local e = C.ent[kind]
	focus_off(e)
	if e ~= nil then SLOW.CARD_FOCUS.ringed[e] = nil end
	C.ent[kind], C.try[kind] = nil, nil
	if C.old then C.old[kind] = nil end
	SLOW.kill(e)
end
function SLOW.card_pose(m: any, e: any): ()
	local L = SLOW.CARD_LOOKS[SLOW.card_look(m)]
	local w, d, h = SLOW.gar_size(L[1])
	if L.own then w, d, h = 0.086, 0.054, 0.001 end
	nat(N.SET_COORDS, e, m.x, m.y, m.z + 0.01, false, false, false, 0.0)
	local pitch, roll = 0.0, 0.0
	if d < w and d < h then pitch = math.pi / 2 elseif w < d and w < h then roll = math.pi / 2 end
	if m.up == true then pitch += math.pi / 2 end
	nat(N.SET_ROT, e, pitch, roll, m.h or 0.0, 2, false)
	SLOW.gar_call("0xCC3E4B57B7CE42AB", "h,f32->", e, 1.6)
end
function SLOW.big_fresh(why: string): ()
	local C = SLOW.cards
	LOGN.n = 0
	log_("big bank: back to the start, " .. why)
	SLOW.REST.wiped, SLOW.NAT.base = C.wiped == true, nil
	SLOW.NAT.got = 0
	C.have, C.open, C.shut, C.try, C.fall, C.forced, C.native_alarm = {}, {}, {}, {}, {}, {}, nil
	C.closing, C.relock, C.drive, C.started, C.switch = {}, {}, {}, {}, {}
	for kind in SLOW.CARD_KIND do SLOW.card_mix(kind) end
	for _, k in { "big_wire", "big_cctv", "big_card" } do SLOW.TRY[k] = nil end
	SLOW.try_save()
	if NPC.CROWD.react then NPC.eye_reset(why) end
	SLOW.WIRE.hits, SLOW.WIRE.w = 0, nil
	C.alarm_cut, C.wiped = nil, nil
	SLOW.song_stop()
	SLOW.roof_alarm(false)
	SLOW.big_wiped(false)
	if SLOW.BANG.blown then C.reshut = true end
end
function SLOW.big_leave(ped, x: number, y: number, z: number): ()
	local C, b = SLOW.cards, SLOW.cards.box or SLOW.cards.charge
	if not b then return end
	local d = dist(x, y, z, b.x, b.y, b.z)
	if d > CFG.leave_radius * 2 then
		if next(C.have) ~= nil or next(C.open) ~= nil or C.alarm_cut or C.wiped or (SLOW.NAT.got or 0) > 0 or (SLOW.BANG.blown and not C.reshut) then SLOW.big_fresh("she left the bank") end
	elseif C.reshut and d < 60.0 then
		C.reshut = nil
		SLOW.bang_shut(ped)
	end
end
function SLOW.roof_alarm(cut: boolean?): ()
	local C = SLOW.cards
	local b = C.box
	if not b then return end
	for i, v in VAULTS do
		if v.door and (v.door.x - b.x) ^ 2 + (v.door.y - b.y) ^ 2 < 2500 then
			if v.pc then v.pc.r = -1 end
			if cut ~= nil and (S.alarm_off[i] == true) ~= cut then
				S.alarm_off[i] = cut or nil
				save_state()
			end
		end
	end
end
function SLOW.big_wiped(on: boolean?): ()
	local C = SLOW.cards
	local b = C.rack or C.box
	if not b or on == nil then return end
	for i, v in VAULTS do
		if v.door and (v.door.x - b.x) ^ 2 + (v.door.y - b.y) ^ 2 < 2500 and (S.footage_off[i] == true) ~= on then
			S.footage_off[i] = on or nil
			save_state()
		end
	end
end
function SLOW.roof_cut(ped, b: any): ()
	local C = SLOW.cards
	wp_drop("card")
	SLOW.place(ped, b, SLOW.WIRE_CLIP, function()
		SLOW.wire_start(ped, { x = b.x, y = b.y, z = b.z, key = "big_wire" }, function()
			C.alarm_cut = true
			SLOW.roof_alarm(true)
			LOGN.n = 0
			log_("cards: the alarm is cut on the roof")
			Notice.show("alarm_cut")
		end)
	end)
end
function SLOW.card_read(): ()
	local C = SLOW.cards
	local ok, marks = SLOW.heist_data("heist_marks")
	C.list, C.doors, C.all = {}, {}, {}
	if not ok or type(marks) ~= "table" then return end
	local okf, fixed = SLOW.heist_data("heist_fix_levels")
	if not (okf and fixed == true) then
		local moved = nil
		for _, m in marks do
			if type(m) == "table" then
				if m.role == "card3" or m.role == "card2" then m.role = "card1"
				elseif m.role == "server" then m.role = "card2" end
				if m.kind == "s7_card" then moved = m end
			end
		end
		if moved then
			for i = #marks, 1, -1 do if type(marks[i]) == "table" and marks[i].kind == "s1_card" then table.remove(marks, i) end end
			moved.kind = "s1_card"
		end
		pcall(vise.storage.set, "heist_marks", marks)
		pcall(vise.storage.set, "heist_fix_levels", true)
		log_("cards: marks changed to the two levels")
	end
	C.office, C.box, C.rack, C.charge = nil, nil, nil, nil
	for _, m in marks do if type(m) == "table" and m.kind == "s6_charge" and type(m.x) == "number" then C.charge = m end end
	for _, m in marks do if type(m) == "table" and m.kind == "s5_server" and type(m.x) == "number" then C.rack = m end end
	for _, m in marks do if type(m) == "table" and m.kind == "s2_alarm" and type(m.x) == "number" then C.box = m end end
	if C.box and not C.fresh then
		C.fresh = true
		if not C.alarm_cut then SLOW.roof_alarm(false) end
		if not C.wiped then SLOW.big_wiped(false) end
	end
	SLOW.big_wiped(C.wiped == true and true or nil)
	SLOW.roof_alarm(C.alarm_cut == true and true or nil)
	for _, m in marks do if type(m) == "table" and m.kind == "s4_office" and type(m.x) == "number" then C.office = m end end
	for _, m in marks do
		if type(m) == "table" and type(m.x) == "number" then
			if SLOW.CARD_KIND[m.kind] and m.aim then table.insert(C.all, m)
			elseif m.kind == "door_obj" and type(m.door_id) == "string" and m.door_id ~= "0x0000000000000000" and m.door_id ~= "nil" then
				SLOW.door_mark(m)
				if SLOW.CARD_NAME[m.role or ""] then table.insert(C.doors, m) end
			end
		end
	end
	for _, m in SLOW.door_own(marks) do table.insert(C.doors, m) end
	for kind in SLOW.CARD_KIND do
		local mine, at = SLOW.card_spots(kind), nil
		for _, m in mine do if SLOW.card_key(m) == C.pick[kind] then at = m end end
		if not at and #mine > 0 then at = SLOW.card_mix(kind) end
		if at then table.insert(C.list, at) end
	end
end
function SLOW.card_key(m: any): string return string.format("%.2f %.2f %.2f", m.x, m.y, m.z) end
function SLOW.card_spots(kind: string): any
	local out = {}
	for _, m in SLOW.cards.all do if m.kind == kind then table.insert(out, m) end end
	return out
end
function SLOW.card_mix(kind: string): any
	local C = SLOW.cards
	local mine = SLOW.card_spots(kind)
	if #mine == 0 then return nil end
	local ok, last = pcall(vise.storage.get, "card_last")
	last = ok and type(last) == "table" and last or {}
	local n = math.random(#mine)
	if #mine > 1 and SLOW.card_key(mine[n]) == last[kind] then n = (n - 1 + math.random(#mine - 1)) % #mine + 1 end
	C.pick[kind] = SLOW.card_key(mine[n])
	last[kind] = C.pick[kind]
	pcall(vise.storage.set, "card_last", last)
	SLOW.card_drop(kind)
	C.swept = {}
	log_(string.format("cards: %s lies on spot %d of %d", kind, n, #mine))
	return mine[n]
end
function SLOW.card_sweep(ped, x: number, y: number, z: number): ()
	local C = SLOW.cards
	for _, m in C.all do
		local k = m.kind .. SLOW.card_key(m)
		if not C.swept[k] and SLOW.card_key(m) ~= C.pick[m.kind] and dist(x, y, z, m.x, m.y, m.z) < 25.0 then
			C.swept[k] = true
			for _, o in SLOW.scan_near(ped, m.x, m.y, m.z, 0.4) do
				local mk = "0x" .. string.upper(string.sub(o.m, 3))
				for _, l in SLOW.CARD_LOOKS do
					if mk == l[1] and o.e ~= C.ent.s1_card and o.e ~= C.ent.s3_card then SLOW.kill(o.e) end
				end
			end
		end
	end
end
SLOW.KEYPADS = { ["0xB7CF00AA35C2846C"] = true, ["0xA2ED78721A83F6B9"] = true }
function SLOW.keypad_find(ped, m: any): any
	for _, o in SLOW.scan_near(ped, m.x, m.y, m.z, 2.6) do
		local k = "0x" .. string.upper(string.sub(o.m, 3))
		if SLOW.KEYPADS[k] then return { e = o.e, x = o.x, y = o.y, z = o.z, m = k, how = "list" } end
	end
	for k in SLOW.KEYPADS do
		if nat(N.OBJ_EXISTS, m.x, m.y, m.z, 2.6, k, false) == true then
			local e = nat(N.CLOSEST_OBJ, m.x, m.y, m.z, 2.6, k, "0x0000000000000000", false)
			if e ~= nil and vise.native.handle_valid(e) then
				local ex, ey, ez = nat(N.GET_ENTITY_COORDS, e, true)
				if type(ex) == "number" then return { e = e, x = ex, y = ey, z = ez, m = k, how = "closest" } end
			end
		end
	end
	if m.center then return nil end -- a door added from the scan: the object list above has already told there is no reader
	local n, small, seen = 0, nil, {}
	for up = -0.1, 0.7, 0.1 do
		for deg = -72, 72, 3 do
			local a = (m.h or 0) + math.rad(deg)
			local e, hp = SLOW.ray(ped, m.x, m.y, m.z + up, m.x - math.sin(a) * 2.6, m.y + math.cos(a) * 2.6, m.z + up)
			if e and hp and not seen[e] then
				seen[e] = true
				local k = SLOW.model_of(e)
				if SLOW.KEYPADS[k] then return { e = e, x = hp.x, y = hp.y, z = hp.z, m = k, how = "ray" } end
				local w, d, h = SLOW.gar_size(k)
				local link = tostring(SLOW.gar_call("0x3BFBC0CDD9318DB2", "h->u32", e))
				LOGN.n = 0
				log_(string.format("keypad search: %s size %.2f x %.2f x %.2f, interaction %s", k, w, d, h, link))
				if not small and w < 0.4 and d < 0.4 and h < 0.4 and h > 0.05 and link ~= "0" and link ~= "nil" then
					small = { e = e, x = hp.x, y = hp.y, z = hp.z, m = k, how = "small object with a prompt" }
				end
			end
			n += 1
			if n % 20 == 0 then vise.wait(0) end
		end
	end
	return small
end
function SLOW.model_mid(k: string, x: number, y: number, z: number, h: number): (number, number, number)
	local a, b = buffer.create(32), buffer.create(32)
	pcall(vise.native.call, "0x2FAB58182347222A", "u64,buf,buf->", k, a, b)
	local cx, cy = (buffer.readf32(a, 0) + buffer.readf32(b, 0)) / 2, (buffer.readf32(a, 4) + buffer.readf32(b, 4)) / 2
	local ch, sh = math.cos(h), math.sin(h)
	return x + cx * ch - cy * sh, y + cx * sh + cy * ch, z + (buffer.readf32(a, 8) + buffer.readf32(b, 8)) / 2
end
SLOW.READER = { locked = "0x803DCCE76F73ECEB", open = "0x10ED9BF22F17747C", game = "0x90476A53C266F5D6",
	models = { inter = "0x90476A53C266F5D6", pad2 = "0xA2ED78721A83F6B9", scan = "0x489E3D779BC7EB6F", fob = "0xEDE64EC706BAE140", fob2 = "0x77D6A4F4EEF71CC2" } } :: any
function SLOW.flat_pose(e: any, key: string, p: any, out: number, back: boolean, down: boolean, lay: boolean?): string
	local a, b = buffer.create(32), buffer.create(32)
	pcall(vise.native.call, "0x2FAB58182347222A", "u64,buf,buf->", key, a, b)
	local x0, y0, z0 = buffer.readf32(a, 0), buffer.readf32(a, 4), buffer.readf32(a, 8)
	local x1, y1, z1 = buffer.readf32(b, 0), buffer.readf32(b, 4), buffer.readf32(b, 8)
	local w, d, t = x1 - x0, y1 - y0, z1 - z0
	local cx, cy, cz = (x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2
	local ox, oy = -math.sin(out), math.cos(out)
	local yaw, pitch, off, up, roll = out, 0.0, 0.0, 0.0, 0.0
	if lay == true or (lay == nil and t <= d) then
		if down then yaw = out + math.pi end
		local tipped = back == down
		pitch = tipped and -math.pi / 2 or math.pi / 2
		off = back and z1 or -z0
		up = tipped and cy or -cy
	else
		if back then yaw = out + math.pi end
		off = back and y1 or -y0
		up = down and cz or -cz
		if down then roll, cx = math.pi, -cx end
	end
	local sx, sy = math.cos(yaw), math.sin(yaw)
	nat(N.SET_COORDS, e, p.x + ox * off - sx * cx, p.y + oy * off - sy * cx, p.z + up, false, false, false, 0.0)
	nat(N.SET_ROT, e, pitch, roll, yaw % (2 * math.pi), 2, false)
	return string.format("the game's, %.2f x %.2f x %.2f m", w, d, t)
end
function SLOW.reader_look(): any
	local R = SLOW.READER
	if not R.look then
		local ok, d = SLOW.heist_data("heist_reader")
		R.look = ok and type(d) == "table" and d.m and d.m ~= "black" and d.key ~= "0x2CF70F2F0C6F5388" and { m = d.m, key = d.key, own = d.m == "own", back = d.back == true, down = d.down == true } or { m = "own", own = true, back = true, down = false }
		R.models.pick = R.look.key
		R.game = R.models[R.look.m] or R.game
	end
	return R.look
end
function SLOW.reader_pose(P: any): ()
	local L = SLOW.reader_look()
	local out = (P.h + math.pi) % (2 * math.pi)
	if P.copy_key == SLOW.READER.game then
		P.size = SLOW.flat_pose(P.copy, P.copy_key, P, out, L.back, L.down)
	else
		nat(N.SET_COORDS, P.copy, P.x, P.y, P.z, false, false, false, 0.0)
		nat(N.SET_ENTITY_HEADING, P.copy, out)
	end
end
function SLOW.reader_lights(x: number, y: number, z: number): ()
	local C = SLOW.cards
	local n = 0
	for id, P in C.pad do
		if n < 4 and P.copy and P.copy_key == SLOW.READER.game and dist(x, y, z, P.x, P.y, P.z) < 7.0 then
			n += 1
			local open = C.open[P.door or id] == true
			SLOW.gar_call("0xF206D80B2D261FB3", "v3,i32,i32,i32,f32,f32->", P.x + math.sin(P.h) * 0.1, P.y - math.cos(P.h) * 0.1, P.z + 0.03,
				open and 40 or 255, open and 255 or 30, open and 70 or 25, 0.8, 0.45)
		end
	end
end
function SLOW.keypad_show(ped, P: any, on: boolean): ()
	if not P.m then return end
	if on then
		pcall(vise.native.call, "0x8909DEC5C0C7567A", "v3,f32,u64,b->", P.ox, P.oy, P.oz, 0.6, P.m, false)
	else
		pcall(vise.native.call, "0x04C3BBD9F967B74C", "v3,f32,u64,b,b->", P.ox, P.oy, P.oz, 0.6, P.m, true, false)
	end
	for _, o in SLOW.scan_near(ped, P.ox, P.oy, P.oz, 0.5) do
		if "0x" .. string.upper(string.sub(o.m, 3)) == P.m and nat(N.IS_MISSION_ENT, o.e) ~= true then
			nat(N.SET_VISIBLE, o.e, on)
			nat(N.SET_COLLISION, o.e, on, on, false)
		end
	end
end
SLOW.READER.was = { "0x2CF70F2F0C6F5388", "0x74651292C6D905C3", "0xAF1C624C4834319E", "0x5F30E9013E4F3A27" }
function SLOW.keypad_clean(ped, P: any, keep: any, old: any): ()
	local R = SLOW.READER
	local n, tell = 0, ""
	for _ = 1, 4 do
		local more = false
		for _, o in SLOW.scan_near(ped, P.x, P.y, P.z, 0.6, true) do
			local k = "0x" .. string.upper(string.sub(o.m, 3))
			local ours = k == R.locked or k == R.open
			for _, m in R.models do if k == m then ours = true end end
			for _, m in R.was do if k == m then ours = true end end
			for _, Q in SLOW.cards.pad do if Q.copy == o.e then ours = false end end
			if not ours or o.e == keep or o.e == old then continue end
			local mis = nat(N.IS_MISSION_ENT, o.e) == true
			local mx, my, mz = SLOW.model_mid(k, o.x, o.y, o.z, tonumber(nat(N.GET_ENTITY_HEADING, o.e)) or 0.0)
			local d = math.min(dist(mx, my, mz, P.x, P.y, P.z), dist(o.x, o.y, o.z, P.x, P.y, P.z))
			if not mis and (d > 0.09 or k == P.m) then continue end
			if SLOW.kill(o.e) then
				more = true
			elseif not SLOW.HID[o.e] then -- the game's own: never deleted, only out of sight
				SLOW.HID[o.e] = true
				nat(N.SET_VISIBLE, o.e, false)
				nat(N.SET_COLLISION, o.e, false, false, false)
			end
			if not (P.hid and P.hid[o.e]) then
				P.hid = P.hid or {}
				P.hid[o.e] = true
				n += 1
				tell ..= string.format(" %s%s %.2f m", k, SLOW.HID[o.e] and " (the game's, hidden)" or "", d)
			end
		end
		if not more then break end
	end
	if n > 0 then LOGN.n = 0 log_("reader: " .. n .. " old one(s) removed:" .. tell) end
end
function SLOW.keypad_swap(ped, P: any, open: boolean): string
	local key = not SLOW.reader_look().own and SLOW.READER.game or open and SLOW.READER.open or SLOW.READER.locked
	if P.copy and not (vise.native.handle_valid(P.copy) and nat(N.ENTITY_EXISTS, P.copy) == true) then P.copy, P.copy_key = nil, nil end
	if P.copy and P.copy_key == key then
		SLOW.keypad_show(ped, P, false)
		SLOW.keypad_clean(ped, P, P.copy, nil)
		return "our reader is there"
	end
	if (P.tries or 0) >= 6 then
		if not P.copy then SLOW.keypad_show(ped, P, true) end
		return "our reader is not installed or did not spawn, the game's keypad stays"
	end
	P.tries = (P.tries or 0) + 1
	nat(N.REQ_MODEL, key, false)
	local loaded = false
	for _ = 1, 120 do
		loaded = nat(N.MODEL_LOADED, key) == true
		if loaded then break end
		vise.wait(0)
	end
	if not loaded then
		if not P.copy then SLOW.keypad_show(ped, P, true) end
		return "the model did not load, try " .. P.tries
	end
	local depth, back = 0.0, 0.0
	if not P.fixed then
		local _, dd = SLOW.gar_size(P.m)
		depth = dd
		back = math.clamp(depth / 2, 0.0, 0.05)
	end
	local x, y, z = P.x - math.sin(P.h) * back, P.y + math.cos(P.h) * back, P.z
	local old = P.copy
	local found = nil
	P.old = P.old or SLOW.seen_near(ped, x, y, z, 2.5)
	nat(N.CREATE_OBJECT, key, x, y, z, false)
	for _ = 1, 45 do
		vise.wait(0)
		for _, o in SLOW.scan_near(ped, x, y, z, 1.5, true) do
			if "0x" .. string.upper(string.sub(o.m, 3)) == key and not P.old[o.e] and not SLOW.MINE[o.e] and nat(N.IS_MISSION_ENT, o.e) == true then
				found = o.e
				SLOW.MINE[found] = true
				break
			end
		end
		if found then break end
	end
	if not found then return "asked for, but not there yet, try " .. P.tries end
	P.old = nil
	SLOW.keypad_clean(ped, P, found, old)
	if old ~= found then SLOW.kill(old) end
	P.copy, P.copy_key, P.tries = found, key, 0
	nat(N.FREEZE, found, true)
	if key == SLOW.READER.game then
		SLOW.reader_pose({ copy = found, copy_key = key, x = x, y = y, z = z, h = P.h })
	else
		nat(N.SET_COORDS, found, x, y, z, false, false, false, 0.0)
		nat(N.SET_ENTITY_HEADING, found, (P.h + math.pi) % (2 * math.pi))
	end
	SLOW.keypad_show(ped, P, false)
	local rw, rd, rh = SLOW.gar_size(key)
	return (key == SLOW.READER.game and "the game's" or "our") .. " reader placed (" .. (open and "open" or "locked") .. string.format("), keypad depth %.3f, reader %.2f x %.2f x %.2f", depth, rw, rd, rh)
end
function SLOW.keypad_mode(): string
	local ok, v = SLOW.heist_data("keypad_mode")
	return ok and v == "off" and "off" or "swap"
end
SLOW.PAD_SLOT = { "reader", "reader2" }
function SLOW.pad_key(id: string, slot: string): string
	return slot == "reader2" and id .. "#2" or id
end
function SLOW.pad_second(ped, m: any, first: any): any
	for _, o in SLOW.scan_near(ped, m.x, m.y, m.z, 3.2) do
		local k = "0x" .. string.upper(string.sub(o.m, 3))
		if not SLOW.KEYPADS[k] or nat(N.IS_MISSION_ENT, o.e) == true then continue end
		local h = tonumber(nat(N.GET_ENTITY_HEADING, o.e)) or 0.0
		local x, y, z = SLOW.model_mid(k, o.x, o.y, o.z, h)
		if math.cos(h - first.h) > -0.7 or dist(x, y, z, first.x, first.y, first.z) > 2.2 then continue end
		local free = true
		for _, Q in SLOW.cards.pad do if dist(x, y, z, Q.x, Q.y, Q.z) < 0.2 then free = false end end
		if free then return { m = k, x = x, y = y, z = z, ox = o.x, oy = o.y, oz = o.z, h = h, how = "other side" } end
	end
	return nil
end
function SLOW.keypad_tick(ped, m: any, near: number): ()
	for _, slot in SLOW.PAD_SLOT do SLOW.keypad_side(ped, m, near, slot) end
end
function SLOW.keypad_side(ped, m: any, near: number, slot: string): ()
	local C = SLOW.cards
	local id = m.door_id
	local key = SLOW.pad_key(id, slot)
	local P = C.pad[key]
	if not P and m[slot] then
		local R = m[slot]
		P = { fixed = true, m = R.m, x = R.x, y = R.y, z = R.z, ox = R.ox, oy = R.oy, oz = R.oz, h = (R.h + math.pi) % (2 * math.pi), door = id, slot = slot }
		C.pad[key] = P
	end
	if not P then
		if near > 12.0 then C.pad_n[key] = 0 return end
		if near > 4.0 or (C.pad_n[key] or 0) >= 2 then return end
		local first = C.pad[id]
		if slot == "reader2" and not first then return end
		C.pad_n[key] = (C.pad_n[key] or 0) + 1
		if slot == "reader2" then
			P = SLOW.pad_second(ped, m, first)
			if not P then return end
			LOGN.n = 0
		else
			P = SLOW.keypad_find(ped, m)
			LOGN.n = 0
			if not P then log_("keypad: none next to " .. SLOW.door_name(id)) return end
			local ex, ey, ez = nat(N.GET_ENTITY_COORDS, P.e, true)
			P.ox, P.oy, P.oz = tonumber(ex) or P.x, tonumber(ey) or P.y, tonumber(ez) or P.z
			P.h = tonumber(nat(N.GET_ENTITY_HEADING, P.e)) or 0.0
			P.x, P.y, P.z = SLOW.model_mid(P.m, P.ox, P.oy, P.oz, P.h)
			P.e = nil
			for _, Q in C.pad do if dist(P.x, P.y, P.z, Q.x, Q.y, Q.z) < 0.2 then return end end
		end
		P.door, P.slot = id, slot
		C.pad[key] = P
		log_(string.format("keypad: %s next to %s (%s), origin %.2f, %.2f, %.2f heading %.2f, middle %.2f, %.2f, %.2f", P.m, SLOW.door_name(id), P.how,
			P.ox, P.oy, P.oz, P.h, P.x, P.y, P.z))
	end
	if near > 20.0 then return end
	local say
	if P.fixed or SLOW.keypad_mode() == "swap" then
		say = SLOW.keypad_swap(ped, P, C.open[id] == true)
	else
		say = "the game's own"
	end
	P.n = (P.n or 0) + 1
	if say ~= P.say and P.n < 40 then
		P.say = say
		LOGN.n = 0
		log_("keypad at " .. SLOW.door_name(key) .. ": " .. say)
	end
end
function SLOW.card_spawn(ped, m: any): ()
	local C = SLOW.cards
	local key = SLOW.CARD_LOOKS[SLOW.card_look(m)][1]
	C.try[m.kind] = (C.try[m.kind] or 0) + 1
	-- Our custom card models only exist when the card archive is installed. After one failed load, skip the
	-- 90-frame wait for them for the rest of the session and go straight to the game's keycard.
	local own_skip = SLOW.CARD_LOOKS[SLOW.card_look(m)].own and SLOW.CARD_OWN_MISSING == true
	if not own_skip then
		nat(N.REQ_MODEL, key, false)
		for _ = 1, 90 do
			if nat(N.MODEL_LOADED, key) == true then break end
			vise.wait(0)
		end
	end
	if SLOW.CARD_LOOKS[SLOW.card_look(m)].own and (own_skip or nat(N.MODEL_LOADED, key) ~= true) then
		SLOW.CARD_OWN_MISSING = true
		LOGN.n = 0
		log_("cards: our own model for " .. m.kind .. " did not load, using the game's keycard")
		C.fall[m.kind] = true
		key = SLOW.CARD_LOOKS[SLOW.CARD_PLAN_B][1]
		nat(N.REQ_MODEL, key, false)
		for _ = 1, 90 do
			if nat(N.MODEL_LOADED, key) == true then break end
			vise.wait(0)
		end
	end
	local w, d, h = SLOW.gar_size(key)
	C.old = C.old or {}
	local function find(): any
		local old = C.old[m.kind]
		for _, o in SLOW.scan_near(ped, m.x, m.y, m.z, 0.6, true) do
			if "0x" .. string.upper(string.sub(o.m, 3)) == key and (SLOW.MINE[o.e] or old and not old[o.e] and nat(N.IS_MISSION_ENT, o.e) == true) then
				SLOW.MINE[o.e] = true
				return o.e
			end
		end
		return nil
	end
	for _, o in SLOW.scan_near(ped, m.x, m.y, m.z, 0.6) do
		local k = "0x" .. string.upper(string.sub(o.m, 3))
		for _, l in SLOW.CARD_LOOKS do
			if k == l[1] and k ~= key then SLOW.kill(o.e) end
		end
	end
	local e = find()
	local made, loaded_now = nil, nat(N.MODEL_LOADED, key) == true
	if not e then
		C.old[m.kind] = C.old[m.kind] or SLOW.seen_near(ped, m.x, m.y, m.z, 1.5)
		made = nat(N.CREATE_OBJECT, key, m.x, m.y, m.z + 0.02, false)
		-- The create call only queues the object: look for it for a moment.
		local waited = 0
		for f = 1, 30 do
			vise.wait(0)
			waited = f
			e = find()
			if e then break end
		end
		if e then LOGN.n = 0 log_(string.format("cards: %s appeared after %d frames", m.kind, waited)) end
	end
	if not e then
		-- Why a card is missing: was the model loaded, did the create call answer 1, and what does the scan see there?
		local near = SLOW.scan_near(ped, m.x, m.y, m.z, 1.5)
		LOGN.n = 0
		log_(string.format("cards: %s not found after create: model %s loaded %s, create answered %s, %d object(s) within 1.5 m", m.kind,
			key, tostring(loaded_now), tostring(made), #near))
	end
	if e then
		C.ent[m.kind], C.old[m.kind] = e, nil
		nat(N.FREEZE, e, true)
		nat(N.SET_COLLISION, e, false, false, false)
		SLOW.card_pose(m, e)
	end
	LOGN.n = 0
	log_(string.format("cards: %s (%s) at %.2f, %.2f, %.2f: %s, size %.3f x %.3f x %.3f", m.kind, SLOW.CARD_LOOKS[SLOW.card_look(m)][2], m.x, m.y, m.z, e and "there" or "did not spawn", w, d, h))
end
end
