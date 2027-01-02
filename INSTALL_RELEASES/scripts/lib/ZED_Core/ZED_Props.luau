--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]]
local Core = require("ZED_Core/ZED_Core")

local N, nat, SLOW = Core.N, Core.nat, Core.SLOW
local Props = {}

Props.KEY = {
	drill = Core.DRILL_PROP_KEY,
	charge = "0xB2B62A11DCDF59C3",
	charge_own = "0xB104056CCBBF555F",
	cash = "0xBDC9610CA967B2BB",
	holder = "0x084638FBEBC5B0B0",
}
local NO_HANDLE = "0x0000000000000000"
N.ATTACH = { "0x54F86920946442C7", "h,h,i32,v3,v3,b,b,b,b,i32->" }
N.DETACH = { "0x4071352C9B321629", "h,b,b->" }
N.IS_ATTACHED = { "0x40A63F48119529C5", "h->b" }
N.ATTACHED_TO = { "0x75A99B7EA928EC77", "h->h" }
N.IS_MISSION_ENT = { "0xB24B442EEC7E6F09", "h->b" }

function Props.is(model: any, key: string): boolean return "0x" .. string.upper(string.sub(tostring(model), 3)) == key end
function Props.want(key: string): () nat(N.REQ_MODEL, key, false) end
function Props.loaded(key: string): boolean return nat(N.MODEL_LOADED, key) == true end
function Props.valid(key: string): boolean
	local ok, is = pcall(vise.native.call, "STREAMING::IS_MODEL_VALID", "u64->b", key)
	return ok and is == true
end
function Props.load(key: string, frames: number?): boolean
	Props.want(key)
	for _ = 1, frames or 90 do
		if Props.loaded(key) then return true end
		vise.wait(0)
	end
	return Props.loaded(key)
end
function Props.can_make(): boolean

	local ok, res = pcall(vise.native.resolve, "VISE::_CREATE_OBJECT")
	return ok and res ~= nil and res ~= false
end

local ROOM = { free = nil :: number?, all = nil :: number?, want = 0.0, t = 0.0, age = 99.0, lowest = 9999 } :: any
Props.ROOM = ROOM
pcall(function() vise.events.on("ZED_DLC_room_said", function(d: any)
	local free, all = type(d) == "table" and tonumber(d.free), type(d) == "table" and tonumber(d.all)
	if not free or not all or free < 0 or all <= 0 then ROOM.free, ROOM.all = nil, nil return end
	ROOM.free, ROOM.all, ROOM.age, ROOM.said = free, all, 0.0, d
	if free < ROOM.lowest and (free < 60 or ROOM.lowest == 9999) then
		ROOM.lowest = free

	end
end) end)
Core.each_frame(function(dt: number)
	ROOM.age += dt
	if ROOM.want <= 0.0 then return end
	ROOM.want -= dt
	ROOM.t -= dt
	if ROOM.t > 0.0 then return end
	ROOM.t = 0.5
	pcall(vise.events.emit, "ZED_DLC_room", {})
end)
function Props.room(): (number?, number?)
	ROOM.want = 5.0
	if ROOM.age > 3.0 then return nil, nil end
	return ROOM.free, ROOM.all
end
function Props.make(key: string, x: number, y: number, z: number): boolean return nat(N.CREATE_OBJECT, key, x, y, z, false) == 1 end
function Props.made(e: any): boolean return nat(N.IS_MISSION_ENT, e) == true end
function Props.near(x: number, y: number, z: number, r: number, key: string, script: boolean?): any return nat(N.CLOSEST_OBJ, x, y, z, r, key, NO_HANDLE, script == true) end
function Props.hold(e: any, on: boolean): () nat(N.FREEZE, e, on) end
function Props.show(e: any, on: boolean): () nat(N.SET_VISIBLE, e, on) end
function Props.solid(e: any, on: boolean, keep: boolean?): () nat(N.SET_COLLISION, e, on, on, keep == true) end
function Props.still(e: any): ()
	Props.hold(e, true)
	Props.solid(e, false)
end
function Props.ghost(e: any): ()
	Props.still(e)
	Props.show(e, false)
end
function Props.attach(e: any, to: any, bone: number, x: number, y: number, z: number, rx: number, ry: number, rz: number, carried: boolean?): ()
	nat(N.ATTACH, e, to, bone, x, y, z, rx, ry, rz, false, false, false, carried == true, 2)
end
function Props.detach(e: any, a: boolean, b: boolean): () nat(N.DETACH, e, a, b) end
function Props.attached(e: any): boolean return nat(N.IS_ATTACHED, e) == true end
function Props.holder(e: any): any return nat(N.ATTACHED_TO, e) end
function Props.tough(e: any): () pcall(vise.native.call, "0x46F179E0F2F92ADD", "h,b->", e, false) end
function Props.loose(e: any): ()
	Props.detach(e, true, true)
	Props.solid(e, true)
	Props.hold(e, false)
	pcall(vise.native.call, "0x09931CBB0403BB8C", "h,b->", e, true)
	pcall(vise.native.call, "0x0F1DF8CF8EFCEE52", "h->", e)
end

Props.TAKE = { { "OBJECT::BLOCK_PICKUP_FROM_PLAYER_COLLECTION", "0x8F449242470AF9DF" }, { "ENTITY::_BLOCK_ENTITY_INTERACTION", "0x6B50ABCAE5A23505" } }
function Props.takeable(e: any, on: boolean, way: number): ()
	local T = Props.TAKE[way]
	if T then pcall(vise.native.call, T[2], "h,b->", e, not on) end
end

function Props.scan(ped: any, x: number, y: number, z: number, radius: number, all: boolean?): { any }
	local found, seen = {}, {}
	for kind = 0, 4 do
		local set = nat(N.ITEMSET_NEW, true)
		if set == nil then continue end
		nat(N.NEAR_POINT, x, y, z, radius, set, kind)
		for index = 0, math.min(tonumber(nat(N.ITEMSET_SIZE, set)) or 0, 400) - 1 do
			local item = nat(N.ITEMSET_AT, index, set)
			local e = item ~= nil and nat(N.ITEM_ENTITY, item) or nil
			if e == nil or e == ped or not vise.native.handle_valid(e) then continue end
			local model = tostring(nat(N.GET_ENTITY_MODEL, e))
			local ex, ey, ez = nat(N.GET_ENTITY_COORDS, e, true)
			ex, ey, ez = tonumber(ex) or 0, tonumber(ey) or 0, tonumber(ez) or 0
			local key = not all and string.format("%s %.3f %.3f %.3f", model, ex, ey, ez) or nil
			if key and seen[key] then continue end
			if key then seen[key] = true end
			found[#found + 1] = { e = e, m = model, x = ex, y = ey, z = ez, d = Core.dist(x, y, z, ex, ey, ez) }
		end
		nat(N.ITEMSET_FREE, set)
	end
	table.sort(found, function(a, b) return a.d < b.d end)
	return found
end

function Props.seen(ped: any, x: number, y: number, z: number, radius: number): any
	local t = {}
	for _, o in ipairs(Props.scan(ped, x, y, z, radius, true)) do t[o.e] = true end
	return t
end
function Props.size(model: string): (number, number, number)
	local lo, hi = buffer.create(32), buffer.create(32)
	pcall(vise.native.call, "0x2FAB58182347222A", "u64,buf,buf->", model, lo, hi)
	return buffer.readf32(hi, 0) - buffer.readf32(lo, 0), buffer.readf32(hi, 4) - buffer.readf32(lo, 4), buffer.readf32(hi, 8) - buffer.readf32(lo, 8)
end

SLOW.MINE = {} :: { [any]: boolean }
SLOW.HID = {} :: { [any]: boolean }

function SLOW.mine_pack(): { string }
	local list = {}
	for e in pairs(SLOW.MINE) do
		if type(e) == "string" and vise.native.handle_valid(e) then
			local t = {}
			for i = 1, #e do t[i] = string.format("%02X", string.byte(e, i)) end
			list[#list + 1] = table.concat(t)
		end
	end
	return list
end
pcall(function()
	local old = Core.CFG.hot_state
	for _, h in ipairs(type(old) == "table" and type(old.mine) == "table" and old.mine or {}) do
		local e = string.gsub(h, "%x%x", function(b) return string.char(tonumber(b, 16) :: number) end)
		SLOW.MINE[e] = true
	end
end)

function SLOW.kill(e: any, person: boolean?): boolean
	if e == nil or not SLOW.MINE[e] then return false end
	SLOW.MINE[e] = nil
	if not (vise.native.handle_valid(e) and nat(N.ENTITY_EXISTS, e) == true) then return false end
	if Props.attached(e) then Props.detach(e, false, false) end
	if person then
		pcall(vise.native.call, "PED::DELETE_PED", "buf->", buffer.fromstring(e))
	else
		nat(N.DELETE_OBJECT, buffer.fromstring(e))
	end
	return true
end

function SLOW.kill_all(): number
	local list, n = {}, 0
	for e in pairs(SLOW.MINE) do list[#list + 1] = e end
	for _, e in ipairs(list) do if SLOW.kill(e) then n += 1 end end

	return n
end

function SLOW.closest_old(x: number, y: number, z: number, r: number, key: string): any
	local t = {}
	for _, script in ipairs({ true, false }) do
		local h = Props.near(x, y, z, r, key, script)
		if h then t[h] = true end
	end
	return t
end
function SLOW.fresh_closest(x: number, y: number, z: number, r: number, key: string, old: any): any
	for _, script in ipairs({ true, false }) do
		local h = Props.near(x, y, z, r, key, script)
		if h and vise.native.handle_valid(h) and not old[h] then
			SLOW.MINE[h] = true
			return h
		end
	end
	return nil
end

Props.kill, Props.kill_all, Props.before, Props.new = SLOW.kill, SLOW.kill_all, SLOW.closest_old, SLOW.fresh_closest
return Props
