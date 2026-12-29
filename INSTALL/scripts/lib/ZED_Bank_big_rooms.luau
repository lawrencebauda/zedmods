-- ============================================================================
-- ZED_Bank BIG ONE: ROOMS - which room she is in and who may be there, the dotted room borders (room_esp), the card finder, the badges.
--   SLOW.room_at(x, y, z) / room_near(x, y, z)  the room, .kind = public, staff, office, security, ...        SLOW.where_text(...)  "17 m, this floor"
-- Adapted (changed) from Bank Heist Mod v1.1.0 by SIEMIPIER (https://github.com/SIEMIPIER/Bank-Heist-Mod). GTA VI + VISE only, see AI_MODDING_CONTEXT.md.
-- A part of the Big One: only ZED_Bank_big_heist.luau loads it, with E = what the adapter hands over. SLOW, CFG and N are the Big One's OWN
-- tables (settings: big_one in ZED_Bank_settings.luau), not the ones of the eight small banks. Everything here hangs on SLOW, so the parts
-- call each other through it: SLOW.door_name(id), SLOW.cards.have, ...
-- ============================================================================
return function(E: any): ()
local CFG = E.CFG
local KIT = E.KIT
local LOGN = E.LOGN
local S = E.S
local SLOW = E.SLOW
local STATUS = E.STATUS
local UI = E.UI
local VAULTS = E.VAULTS
local log_ = E.log_
local nearest_vault = E.nearest_vault

SLOW.ROOM = { dots = {}, always = false, t = 0 } :: any
SLOW.ROOM_NAME = { public = "Public room", staff = "Staff only", office = "Office", security = "Security office", server = "Server room", vault = "Vault",
	garage = "Garage", stairs = "Public stairs", backstairs = "Staff stairs", roof = "Roof", outside = "Outside" } :: any
function SLOW.room_load(): any
	local R = SLOW.ROOM
	if R.list then return R.list end
	local ok, d = SLOW.heist_data("heist_rooms")
	R.list = {}
	for _, r in (ok and type(d) == "table" and d or {}) do
		if type(r) == "table" and type(r.pts) == "table" and SLOW.ROOM_NAME[r.kind or ""] then table.insert(R.list, r) end
	end
	return R.list
end
function SLOW.room_at(x: number, y: number, z: number): any
	local best, size = nil, 1e9
	for _, r in SLOW.room_load() do
		local lo, hi = r.z, r.z
		for _, a in r.pts do if a.z then lo, hi = math.min(lo, a.z), math.max(hi, a.z) end end
		if #r.pts >= 3 and z > lo - 1.0 and z < hi + (hi - lo > 1.5 and 0.6 or 2.8) then
			local inside, area, j = false, 0.0, #r.pts
			for i = 1, #r.pts do
				local a, b = r.pts[i], r.pts[j]
				if (a.y > y) ~= (b.y > y) and x < (b.x - a.x) * (y - a.y) / (b.y - a.y) + a.x then inside = not inside end
				area += (b.x + a.x) * (b.y - a.y)
				j = i
			end
			area = math.abs(area) / 2
			if inside and area < size then best, size = r, area end
		end
	end
	return best
end
function SLOW.room_near(x: number, y: number, z: number): any
	local r = SLOW.room_at(x, y, z)
	if r then return r end
	local best, bd = nil, 1.2
	for _, o in SLOW.room_load() do
		if #o.pts >= 3 and z > o.z - 1.5 and z < o.z + 2.8 then
			for i, a in o.pts do
				local b = o.pts[i % #o.pts + 1]
				local dx, dy = b.x - a.x, b.y - a.y
				local t = math.clamp(((x - a.x) * dx + (y - a.y) * dy) / math.max(dx * dx + dy * dy, 0.001), 0, 1)
				local d = math.sqrt((a.x + t * dx - x) ^ 2 + (a.y + t * dy - y) ^ 2)
				if d < bd then best, bd = o, d end
			end
		end
	end
	return best
end
-- BOUNDARY ESP (big_one.room_esp): the outline of every room the guards go by, as dots on the floor in the colour of its kind, plus the police
-- red zone around the bank. The dots stand 12 cm inside their room, so two rooms sharing a wall show two lines. Drawn by the HUD callback
-- of lib/ZED_Bank_runtime_cop_deployments.luau (SLOW.room_esp_data); here only the nearest dots are picked, four times a second.
SLOW.ROOM_ESP = { list = {}, labels = {}, on = false } :: any
function SLOW.room_esp_build(): ()
	local R = SLOW.ROOM_ESP
	R.all = {}
	local function row(kind: string, z: number, pts: any, gap: number, inset: number): ()
		local area = 0.0
		for i, a in pts do
			local b = pts[i % #pts + 1]
			area += a.x * b.y - b.x * a.y
		end
		local s = area >= 0 and 1 or -1 -- which side of an edge is inside
		local dots = {}
		for i, a in pts do
			local b = pts[i % #pts + 1]
			local dx, dy = b.x - a.x, b.y - a.y
			local len = math.sqrt(dx * dx + dy * dy)
			local n = math.max(1, math.floor(len / gap + 0.5))
			for k = 0, len > 0.05 and n - 1 or -1 do
				local t = (k + 0.5) / n
				dots[#dots + 1] = { x = a.x + dx * t - dy / len * s * inset, y = a.y + dy * t + dx / len * s * inset, z = (a.z or z) + ((b.z or z) - (a.z or z)) * t - 0.9, kind = kind }
			end
		end
		R.all[#R.all + 1] = { kind = kind, z = z, dots = dots }
	end
	for _, r in SLOW.room_load() do
		if #r.pts >= 3 then row(r.kind, r.z, r.pts, 0.8, 0.12) end
	end
	local ring = {}
	for i = 1, 48 do ring[i] = { x = -960.6 + 45.0 * math.cos(i / 24 * math.pi), y = -1241.0 + 45.0 * math.sin(i / 24 * math.pi) } end
	row("redzone", 5.6, ring, 3.0, 0.0)
end
-- CARD FINDER (big_one.card_esp): the cards she still needs and the computer that writes the blank one, with distance and floor.
function SLOW.where_text(x: number, y: number, z: number, m: any): string
	local up = m.z - z
	return string.format("%d m, %s", math.floor(math.sqrt((m.x - x) ^ 2 + (m.y - y) ^ 2) + 0.5), up > 2.6 and "upstairs" or up < -2.6 and "downstairs" or "this floor")
end
function SLOW.card_goals(x: number, y: number, z: number): any
	local C, out = SLOW.cards, {}
	if CFG.card_esp ~= true or SLOW.REST.closed then return out end
	for _, m in C.list or {} do
		local role = SLOW.CARD_KIND[m.kind]
		if role and not C.have[role] and not (role == "blank" and C.have.card2) then
			out[#out + 1] = { x = m.x, y = m.y, z = m.z + 0.25, name = SLOW.CARD_NAME[role], text = SLOW.where_text(x, y, z, m) }
		end
	end
	if C.office and C.have.blank and not C.have.card2 then
		out[#out + 1] = { x = C.office.x, y = C.office.y, z = C.office.z + 0.3, name = "CARD WRITER", text = SLOW.where_text(x, y, z, C.office) }
	end
	return out
end
function SLOW.room_esp_fill(x: number, y: number, z: number): ()
	local R = SLOW.ROOM_ESP
	R.items = (x + 960.6) ^ 2 + (y + 1241.0) ^ 2 < 3600.0 and SLOW.card_goals(x, y, z) or {}
	R.on = CFG.room_esp == true
	local root = getmetatable(SLOW :: any)
	root = root and root.__index
	if type(root) == "table" then root.room_esp_data = R end
	if not R.on then R.list, R.labels = {}, {} return end
	if not R.all then SLOW.room_esp_build() end
	local range = tonumber(CFG.room_esp_range) or 25.0
	local list, labels = {}, {}
	for _, r in R.all do
		if math.abs(z - r.z) < 2.6 or r.kind == "redzone" then
			local reach = r.kind == "redzone" and 60.0 or range
			local near = nil
			for _, d in r.dots do
				local gap = math.sqrt((d.x - x) ^ 2 + (d.y - y) ^ 2)
				if gap < reach then
					d.d = gap
					list[#list + 1] = d
					if not near or gap < near.d then near = d end
				end
			end
			if near and near.d < 14.0 then labels[#labels + 1] = { x = near.x, y = near.y, z = near.z + 1.0, d = near.d, kind = r.kind, name = r.kind == "redzone" and "Red zone" or SLOW.ROOM_NAME[r.kind] } end
		end
	end
	table.sort(list, function(a, b) return a.d < b.d end)
	table.sort(labels, function(a, b) return a.d < b.d end)
	R.list, R.labels = list, labels
	local here = SLOW.room_near(x, y, z)
	local free = SLOW.eye_zone(x, y, z)
	R.here, R.free = here and here.kind or nil, free
	R.name = here and SLOW.ROOM_NAME[here.kind] or "No room"
	if not R.told then
		R.told = true
		LOGN.n = 0
		log_(string.format("boundary ESP: %d rooms mapped, %d dots near her, she is in: %s (%s)", #R.all - 1, #list, R.name, free and "allowed" or "restricted"))
	end
end
SLOW.BIG_BADGE = { n = 0, room = nil, st = { alarm = false, cctv = false, drill = nil } } :: any
function SLOW.big_badges(x: number, y: number, z: number): ()
	local B, C = SLOW.BIG_BADGE, SLOW.cards
	B.n -= 1
	if B.n <= 0 then
		B.n = 15
		local r = SLOW.room_near(x, y, z)
		B.room = r and r.kind ~= "outside" and r or nil
		B.vi = nil
		local _, vi = nearest_vault(x, y, z, 150.0)
		local v, b = vi and VAULTS[vi], C.box
		if v and b and #SLOW.room_load() > 0 and (v.door.x - b.x) ^ 2 + (v.door.y - b.y) ^ 2 < 2500 then B.vi = vi end
	end
	if not B.room and B.vi then STATUS.badges = nil end
	if not B.room or not CFG.status_badges or not UI then return end
	B.st.alarm = C.alarm_cut ~= true and not (B.vi and S.alarm_off[B.vi])
	B.st.cctv = C.wiped ~= true and not (B.vi and S.footage_off[B.vi])
	B.st.drill = CFG.kit_required and (KIT.drill and KIT.charges or -1) or nil
	STATUS.badges = B.st
end
end
