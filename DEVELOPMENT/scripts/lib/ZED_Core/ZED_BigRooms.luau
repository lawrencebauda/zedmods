--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]]
-- ============================================================================
-- ZED_Bank BIG ONE: ROOMS - which room she is in and who may be there, the badges.
--   SLOW.room_at(x, y, z) / room_near(x, y, z)  the room, .kind = public, staff, office, security, ...        SLOW.where_text(...)  "17 m, this floor"
-- Adapted (changed) from Bank Heist Mod v1.1.0 by SIEMIPIER (https://github.com/SIEMIPIER/Bank-Heist-Mod). GTA VI + VISE only, see AI_MODDING_CONTEXT.md.
-- A part of the Big One: only ZED_BigHeist.luau loads it, with E = what the adapter hands over. SLOW, CFG and N are the Big One's OWN
-- tables (settings: big_one in ZED_Settings.luau), not the ones of the eight small banks. Everything here hangs on SLOW, so the parts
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
-- how far, and which floor
function SLOW.where_text(x: number, y: number, z: number, m: any): string
	local up = m.z - z
	return string.format("%d m, %s", math.floor(math.sqrt((m.x - x) ^ 2 + (m.y - y) ^ 2) + 0.5), up > 2.6 and "upstairs" or up < -2.6 and "downstairs" or "this floor")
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
