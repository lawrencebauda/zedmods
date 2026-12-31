--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]]
-- ============================================================================
-- ZED_Bank DOOR LIST - every door of the big bank with its place and its object. The doors themselves (ZED_BigDoors.luau) need it, and the labels in ZED_Debug.luau show it.
--   DoorList.DOORS            .all, .by[door id] = { id, name, kind, m = mark, e = object, model, lo, hi, mid }
--   DoorList.doors_build()    makes the list, once          DoorList.door_bind(rec, object, model)   remembers the object of a door
--   DoorList.big_one(E)       loaded once by ZED_BigHeist.luau
-- GTA VI + VISE only (no GTA V / FiveM). Parts adapted (changed) from Bank Heist Mod v1.1.0 by SIEMIPIER (https://github.com/SIEMIPIER/Bank-Heist-Mod).
-- ============================================================================
local Core = require("ZED_Core/ZED_Core")
local DoorList = {} :: any
function DoorList.big_one(E: any): ()
local CFG, SLOW = E.CFG, E.SLOW
DoorList.DOORS = { list = {}, all = nil, by = {}, models = {}, kind = 0, wait = 0, extra = 0, passes = 0 } :: any
function DoorList.doors_build(): ()
	local D = DoorList.DOORS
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
	-- modded = false: the door stays the way the game has it, the DoorList only shows it
	for _, d in (type(CFG.doors) == "table" and CFG.doors or {}) do
		if type(d) == "table" and not SLOW.door_modded(d) and type(d.id) == "string" and not D.by[d.id] and type(d.x) == "number" and type(d.y) == "number" and type(d.z) == "number" then
			add(d.id, type(d.name) == "string" and d.name or "X", { x = d.x, y = d.y, z = d.z, h = tonumber(d.h) or 0.0, center = true }, "game")
		end
	end
end
-- Remembers the object of a door and where the middle of its model is.
function DoorList.door_bind(rec: any, e: any, model: string): ()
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
end
if Core.ESP then Core.ESP.big_one(E) end -- the labels, only with ZED_Debug.luau
end
return DoorList
