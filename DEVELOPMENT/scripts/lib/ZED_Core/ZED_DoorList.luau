--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]]
-- ============================================================================
-- ZED_Bank DOOR LIST - every door of the big bank with its place and its object. The doors themselves (ZED_BigDoors.luau) need it, and the labels in ZED_Debug.luau show it.
--   DoorList.DOORS            .all, .by[door id] = { id, name, kind, m = mark, e = object, model, lo, hi, mid }
--   DoorList.doors_build()    makes the list, once          DoorList.door_bind(rec, object, model)   remembers the object of a door
--   DoorList.big_one(E)       loaded once by ZED_BigBank.luau
-- GTA VI + VISE only (no GTA V / FiveM). Parts adapted (changed) from Bank Heist Mod v1.1.0 by SIEMIPIER (https://github.com/SIEMIPIER/Bank-Heist-Mod).
-- ============================================================================
local Core = require("ZED_Core/ZED_Core")
local DoorList = {} :: any
-- THE LINES OF THE DOOR LIST (ZED_Settings.luau), once after loading. A line has one property for each question (build .244 to .247); in here the answers stand apart, so the doors ask what they
-- always asked: card1, card2 -> card and keycard; locked = "open" -> is_open; kick = "relock" -> rammable; alarm = "blast" -> blast_alarm; mod_words -> breach_prompt, own_prompt, snap_own.
-- Nobody writes those into the list any more: what stands there in the old way is not used, and vise.log says what to write instead. Returns those texts.
local OLD = { { "card", "card1 and card2" }, { "keycard", "card1 and card2" }, { "is_open", 'locked = "open"' }, { "rammable", 'kick = "relock"' }, { "blast_alarm", 'alarm = "blast"' },
	{ "breach_prompt", "mod_words" }, { "own_prompt", "mod_words" }, { "snap_own", "mod_words" }, { "handle2", "handle" }, { "prompt_locked", "locked_prompt" }, { "use", "modded" } }
function DoorList.read(list: any): { string }
	local wrong, old = {}, {} :: { [number]: any } -- old: every old entry is told once, however many doors have it (VISE takes 16 lines while loading)
	if type(list) ~= "table" then return wrong end
	for _, d in list do
		if type(d) ~= "table" or type(d.id) ~= "string" or d.known then continue end
		d.known = true
		local name = tostring(d.name or d.id)
		for k, o in OLD do
			if d[o[1]] ~= nil then
				old[k] = old[k] or { name = name, n = 0 }
				old[k].n += 1
				d[o[1]] = nil
			end
		end
		for _, key in { "card1", "card2", "snap_gun" } do
			if d[key] ~= nil and type(d[key]) ~= "boolean" then
				wrong[#wrong + 1] = string.format("%s: %s = %s is not known, it counts as false", name, key, tostring(d[key]))
				d[key] = false
			end
		end
		local function word(key: string, known: string, other: any): boolean -- is it this word? Something nobody knows becomes "other"
			local v = d[key]
			if type(v) ~= "string" then return false end
			if v == known then return true end
			wrong[#wrong + 1] = string.format('%s: %s = "%s" is not known, it counts as %s', name, key, v, tostring(other))
			d[key] = other
			return false
		end
		d.keycard = d.card1 == true or d.card2 == true
		d.card = d.card2 == true and 2 or 1
		if d.card1 == true and d.card2 == true then d.card = "any" end -- one of the two is enough
		if word("locked", "open", true) then d.locked, d.is_open = false, true end
		d.rammable = word("kick", "relock", false)
		if d.rammable then d.kick = false end
		if word("alarm", "blast", false) then d.alarm, d.blast_alarm = false, true end
		local drawn = d.mod_words == "drawn"
		local own = not drawn and word("mod_words", "game", nil)
		if own or drawn then
			d.breach_prompt = d.kick ~= false
			d.bare_side = d.handle -- the prompt on the side without a card reader
		end
		if own then
			d.own_prompt, d.snap_own = true, d.snap_gun ~= false
			d.snap_gun = false
		end
	end
	local out = {}
	for k, o in OLD do
		if old[k] then out[#out + 1] = string.format("%s%s: %s is an old entry and does nothing, write %s", old[k].name, old[k].n > 1 and string.format(" and %d more", old[k].n - 1) or "", o[1], o[2]) end
	end
	for i, text in ipairs(wrong) do
		if i > 4 then out[#out + 1] = string.format("and %d more mistakes", #wrong - 4) break end
		out[#out + 1] = text
	end
	return out
end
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
