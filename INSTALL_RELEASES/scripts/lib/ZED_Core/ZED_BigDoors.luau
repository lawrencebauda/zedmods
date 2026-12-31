--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]]
local CustomPrompt = require("ZED_Core/ZED_CustomPrompt")
local Animation = require("ZED_Core/ZED_Animation")
local Focus = require("ZED_Core/ZED_Focus")
local Input = require("ZED_Core/ZED_Input")
local Notice = require("ZED_Core/ZED_Notice")
local Prompts = require("ZED_Core/ZED_Prompts")
local Core = require("ZED_Core/ZED_Core")
local LOGS = Core.LOGS
local DoorList = require("ZED_Core/ZED_DoorList")
local NPC = require("ZED_Core/ZED_NPC")

return function(E: any): ()
local ACQ = E.ACQ
local CFG = E.CFG
local LOGN = E.LOGN
local MAP = E.MAP
local N = E.N
local S = E.S
local SLOW = E.SLOW
local WP = E.WP
local dist = E.dist
local log_ = E.log_
local nat = E.nat
local pad_just = E.pad_just
local world_prompt = E.world_prompt
local wp_drop = E.wp_drop

function SLOW.pad_side(best: any, q: any, fx: number, fy: number, side: number): any
	local C = SLOW.cards
	local function on(id: string): any
		for _, sl in SLOW.PAD_SLOT do
			local P = C.pad[SLOW.pad_key(id, sl)]
			if P and (math.sin(P.h) * fx - math.cos(P.h) * fy >= 0 and 1 or -1) == side then return P end
		end
		return nil
	end
	local P = on(best.door_id)
	if P then return P end
	for _, m in C.doors do
		local o = C.pos[m.door_id]
		if m.role == best.role and o and dist(q.x, q.y, best.z, o.x, o.y, m.z) < 2.5 then
			P = on(m.door_id)
			if P then return P end
		end
	end
	return nil
end

SLOW.DOOR_DEFAULT = { locked = true, keycard = true, snap_gun = true } :: any

local INDEX = { list = nil :: any, n = 0, by = {} :: { [string]: any } }
function SLOW.door_listed(id: string): any
	local list = CFG.doors
	if type(list) == "table" then
		if Core.CFG.door_index ~= false then
			if INDEX.list ~= list or INDEX.n ~= #list then
				INDEX.list, INDEX.n, INDEX.by = list, #list, {}
				for _, d in list do if type(d) == "table" and type(d.id) == "string" and INDEX.by[d.id] == nil then INDEX.by[d.id] = d end end
			end
			return INDEX.by[id]
		end
		for _, d in list do
			if type(d) == "table" and d.id == id then return d end
		end
	end
	return nil
end

function SLOW.door_modded(d: any): boolean
	if d.modded ~= nil then return d.modded ~= false end
	return d.use ~= false
end
function SLOW.door_rule(id: string): any
	return SLOW.door_listed(id) or SLOW.DOOR_DEFAULT
end

function SLOW.door_held(id: any): boolean
	local r = type(id) == "string" and SLOW.door_listed(id) or nil
	return r ~= nil and (r.locked == true or not SLOW.door_modded(r))
end

function SLOW.door_mark(m: any): ()
	m.role0 = m.role0 or m.role or "free"
	local r = SLOW.door_listed(m.door_id)
	if r and not SLOW.door_modded(r) then
		m.role = nil
	elseif r and r.locked == true then
		m.role = r.card == "any" and "any" or r.card == 2 and "card2" or r.card == 1 and "card1" or SLOW.CARD_NAME[m.role0] and m.role0 or "card1"
	else
		m.role = m.role0 ~= "free" and m.role0 or nil
	end
end

SLOW.DOOR_OWN = {} :: any
function SLOW.door_own(marks: any): any
	local known, out = {}, {}
	for _, m in marks do if type(m) == "table" and type(m.door_id) == "string" then known[m.door_id] = true end end
	for _, d in (type(CFG.doors) == "table" and CFG.doors or {}) do
		if type(d) == "table" and SLOW.door_modded(d) and type(d.id) == "string" and not known[d.id] and type(d.x) == "number" and type(d.y) == "number" and type(d.z) == "number" then
			local m = SLOW.DOOR_OWN[d.id] or { kind = "door_obj", door_id = d.id, x = d.x, y = d.y, z = d.z, h = tonumber(d.h) or 0.0, role = d.card == "any" and "any" or d.card == 2 and "card2" or "card1", center = true }
			SLOW.DOOR_OWN[d.id] = m
			out[#out + 1] = m
		end
	end
	return out
end

SLOW.PASS = { on = {}, told = {} } :: any
function SLOW.door_pass_people(): { any }
	local list = {}
	local function add(e: any): ()
		if nat(N.ENTITY_EXISTS, e) ~= true then return end
		local x, y, z = nat(N.GET_ENTITY_COORDS, e, true)
		if type(x) ~= "number" or (x + 960) ^ 2 + (y + 1240) ^ 2 > 3600.0 or NPC.down(e) then return end
		local h = tonumber(nat(N.GET_ENTITY_HEADING, e)) or 0.0
		list[#list + 1] = { x = x, y = y, z = z, fx = -math.sin(h), fy = math.cos(h) }
	end
	for _, units in { SLOW.heist.zones, SLOW.heist.responses } do
		for _, k in { 99, 1099 } do
			local Z = units and units[k]
			for _, O in ipairs(Z and Z.officers or {}) do if O.ped and not O.down then add(O.ped) end end
		end
	end
	if NPC.EYE.alarm then
		for n, L in NPC.CROWD.live do if NPC.EYE_GUARD[n.kind] and L.e and not NPC.EYE.dead[n] then add(L.e) end end
	end
	return list
end
function SLOW.door_pass_tick(): ()
	local P, C = SLOW.PASS, SLOW.cards
	if SLOW.FR.n % 12 ~= 5 then return end
	local people = CFG.units_open_doors ~= false and not SLOW.REST.closed and SLOW.door_pass_people() or {}
	if #people == 0 and next(P.on) == nil then return end
	for _, m in C.doors do
		local id = m.door_id
		local on = P.on[id]
		local rule = SLOW.door_rule(id)
		if C.open[id] or C.forced and C.forced[id] or rule.locked == false or rule.button then P.on[id] = nil continue end

		local q = C.pos[id] or (m.center and m) or { x = m.x - math.sin(m.h or 0) * 0.9, y = m.y + math.cos(m.h or 0) * 0.9 }
		local there = false
		for _, w in people do
			local dx, dy = q.x - w.x, q.y - w.y
			local d = math.sqrt(dx * dx + dy * dy)
			if math.abs(w.z - m.z) < 1.6 and (on and d < 2.2 or d < 1.7 and dx * w.fx + dy * w.fy > 0.4 * d) then there = true break end
		end
		if there then
			if not on then
				on = {}
				P.on[id] = on
				C.shut[id] = nil
				if C.closing then C.closing[id] = nil end
				if C.relock then C.relock[id] = nil end
				P.told[id] = (P.told[id] or 0) + 1
				if P.told[id] <= 2 then
					LOGN.n = 0
					if LOGS then log_("doors: " .. SLOW.door_name(id) .. ": one of the officers or guards stands before it, unlocked for him") end
				end
				SLOW.door_free(id)
			end
			on.gone = 0
		elseif on then
			on.gone += 1
			if on.gone >= 4 then
				P.on[id] = nil
				C.closing = C.closing or {}
				C.closing[id] = SLOW.FR.n
				if P.told[id] <= 2 then
					LOGN.n = 0
					if LOGS then log_(string.format("doors: %s: he is through (open ratio %.2f), it closes and is locked again", SLOW.door_name(id), tonumber(nat(N.DOOR_GET_RATIO, id)) or 0.0)) end
				end
			end
		end
	end
end
function SLOW.door_lock(m: any): ()
	local C, id = SLOW.cards, m.door_id
	if SLOW.PASS.on[id] then return end
	C.closing = C.closing or {}
	local rule = SLOW.door_rule(id)
	if rule.is_open == true then
		C.open[id], C.closing[id] = true, nil
		SLOW.door_free(id)
		return
	end
	if rule.button then
		C.shut[id], C.closing[id] = nil, nil
		if SLOW.switch_free(m) then SLOW.door_free(id)
		elseif math.abs(tonumber(nat(N.DOOR_GET_RATIO, id)) or 0.0) <= 0.02 then SLOW.door_shut(id) end
		return
	end
	if C.relock and C.relock[id] then
		if SLOW.FR.n < C.relock[id] then return end
		C.relock[id], C.closing[id] = nil, nil
	end
	local first = not C.shut[id]
	if first and math.abs(tonumber(nat(N.DOOR_GET_RATIO, id)) or 0.0) > 0.03 then
		local at = C.closing[id]
		if not at or SLOW.FR.n >= at then
			C.closing[id] = SLOW.FR.n + 90
			SLOW.door_free(id)
			nat(N.DOOR_SET_RATIO, id, 0.0, false, 2)
		end
		return
	end
	C.closing[id] = nil
	SLOW.door_shut(id)
	if first then
		C.shut[id] = true
		LOGN.n = 0
		if LOGS then log_(string.format("cards: %s needs %s, locked: %s", SLOW.door_name(id), tostring(m.role), tostring(nat(N.DOOR_IS_LOCKED, id)))) end
	end
end

function SLOW.door_rams(rule: any): boolean
	if rule.rammable == nil then return rule.kick == false end
	return rule.rammable == true
end

function SLOW.door_need(rule: any): boolean
	return rule.locked ~= false and (rule.keycard ~= false or rule.snap_gun ~= false or rule.kick ~= false or SLOW.door_rams(rule))
end
function SLOW.door_shut(id: string): ()
	local rule = SLOW.door_rule(id)
	local breaks = rule.kick ~= false or SLOW.door_rams(rule)

	local waits = SLOW.locked_custom(rule) ~= nil and not breaks and not (SLOW.SNAP and SLOW.SNAP.have)

	local kind = (waits or rule.own_prompt == true) and 0 or rule.snap_gun ~= false and 0x1FC2 or breaks and 0x1FC0 or 0
	nat(N.DOOR_LOCK_STATE, id, 1)

	local more = rule.button and 0x200000 or 0
	nat(N.DOOR_FLAGS, id, true, 0x1FC3 + more, 1 + kind + more, 0)
end
function SLOW.door_free(id: string): ()
	local rule = SLOW.door_rule(id)
	nat(N.DOOR_LOCK_STATE, id, 0)

	nat(N.DOOR_FLAGS, id, true, (rule.button or rule.prompt) and 0x380001 or 1, 0, 0)
end

function SLOW.door_apply(x: number, y: number, z: number): ()
	local C = SLOW.cards
	if C.applied or SLOW.REST.closed then return end
	C.applied = true
	C.forced = C.forced or {}
	local held = {}
	for _, m in C.doors do
		local id = m.door_id
		held[id] = true

		if SLOW.HOT.nat[id] == nil then SLOW.HOT.nat[id] = nat(N.DOOR_IS_LOCKED, id) == true end
		if dist(x, y, z, m.x, m.y, m.z) < 60.0 then
			if SLOW.door_rule(id).locked == false then C.forced[id] = true end
			if C.open[id] or C.forced[id] then SLOW.door_free(id) else SLOW.door_lock(m) end
		end
	end
	for id, was_locked in table.clone(SLOW.HOT.nat) do
		if not held[id] then
			if was_locked then
				nat(N.DOOR_SET_RATIO, id, 0.0, false, 2)
				nat(N.DOOR_LOCK_STATE, id, 1)
				nat(N.DOOR_FLAGS, id, true, 1, 1, 0)
			else SLOW.door_free(id) end
			SLOW.HOT.nat[id] = nil
		end
	end

	for _, d in (type(CFG.doors) == "table" and CFG.doors or {}) do
		if type(d) == "table" and type(d.id) == "string" and SLOW.door_modded(d) and d.locked == false and not held[d.id] then SLOW.door_free(d.id) end
	end
end

SLOW.HOT = { nat = {}, changed = {}, fresh = false } :: any
function SLOW.door_sigs(): any
	local out = {}
	for _, d in (type(CFG.doors) == "table" and CFG.doors or {}) do
		if type(d) == "table" and type(d.id) == "string" then
			out[d.id] = string.format("%s,%s,%s,%s,%s,%s,%s", tostring(SLOW.door_modded(d)), tostring(d.locked), tostring(d.keycard), tostring(d.card), tostring(d.snap_gun), tostring(d.kick), tostring(SLOW.door_rams(d)) .. tostring(d.prompt) .. tostring(d.button ~= nil) .. tostring(d.is_open == true) .. tostring(SLOW.locked_custom(d)))
		end
	end
	return out
end
function SLOW.hot_keep(): any
	local C, E = SLOW.cards, NPC.EYE
	return { v = 1, mine = SLOW.mine_pack and SLOW.mine_pack() or {}, sigs = SLOW.door_sigs(), nat = SLOW.HOT.nat, have = C.have, open = C.open, forced = C.forced or {}, pick = C.pick, alarm_cut = C.alarm_cut,
		wiped = C.wiped, native_alarm = C.native_alarm, blown = SLOW.BANG.blown == true, clock = SLOW.big_clock, alarm = E.alarm, count = E.count, bank_closed = SLOW.REST.closed == true }
end
function SLOW.hot_take(old: any): ()
	if type(old) ~= "table" or old.v ~= 1 then return end
	local C, E, H = SLOW.cards, NPC.EYE, SLOW.HOT
	H.fresh, H.nat = true, old.nat or {}
	C.have, C.pick = old.have or {}, old.pick or {}
	C.alarm_cut, C.wiped, C.native_alarm = old.alarm_cut, old.wiped, old.native_alarm
	if type(old.clock) == "number" then SLOW.big_clock_set(old.clock) end
	if old.blown then SLOW.BANG.blown = true end
	E.alarm, E.count = old.alarm, tonumber(old.count) or 0
	SLOW.REST.closed = old.bank_closed == true

	local now = SLOW.door_sigs()
	C.forced = {}
	for id in old.open or {} do if old.sigs[id] == now[id] then C.open[id] = true end end
	for id in old.forced or {} do if old.sigs[id] == now[id] then C.forced[id] = true end end
	for _, d in (type(CFG.doors) == "table" and CFG.doors or {}) do
		if type(d) == "table" and type(d.id) == "string" and old.sigs[d.id] ~= now[d.id] then H.changed[#H.changed + 1] = tostring(d.name or d.id) end
	end
end
function SLOW.hot_report(): ()
	local H = SLOW.HOT
	H.fresh = false
	LOGN.n = 0
	if LOGS then log_("settings reloaded, doors changed: " .. (#H.changed > 0 and table.concat(H.changed, ", ") or "none")) end
	if #H.changed > 0 then Notice.show("doors_updated", table.concat(H.changed, ", ")) end
end

function SLOW.door_name(key: string): string
	local id, rest = string.sub(key, 1, 18), string.sub(key, 19)
	if not DoorList.DOORS.all then DoorList.doors_build() end
	local rec = DoorList.DOORS.by[id]
	return (rec and rec.name or "door") .. rest .. " (" .. id .. ")"
end

function SLOW.door_keys(ped, x: number, y: number, z: number): ()
	local C, K = SLOW.cards, SLOW.LASTKEY
	local used = vise.input.just_pressed("F") == true or pad_just("Y")
	local kick = vise.input.just_pressed("R") == true
	if not (used or kick) then return end
	local gun = used and SLOW.snap_have(ped)
	for _, m in C.doors do
		local q = C.pos[m.door_id] or m
		if (x - q.x) ^ 2 + (y - q.y) ^ 2 < 6.3 and math.abs(z - m.z) < 2.0 then K[m.door_id] = { snap = gun and not kick, n = SLOW.FR.n } end
	end
end
SLOW.LASTKEY = {} :: any
function SLOW.door_picked(m: any): boolean
	local k = SLOW.LASTKEY[m.door_id]
	return k ~= nil and k.snap == true and SLOW.FR.n - k.n < 7200
end

function SLOW.door_native(id: string): boolean
	local ok, can = pcall(vise.native.call, "0xFB6559CAAF4BB56B", "u64->b", id)
	return ok and can == true
end

function SLOW.door_words(rule: any): string?
	return type(rule.prompt) == "string" and #rule.prompt > 0 and #rule.prompt <= 60 and rule.prompt or nil
end
function SLOW.door_use(m: any, why: string?): ()
	local C = SLOW.cards
	C.drive = C.drive or {}
	C.open[m.door_id] = true
	C.drive[m.door_id] = { t = 0, to = 1.0 }
	SLOW.door_free(m.door_id)
	LOGN.n = 0
	if LOGS then log_("cards: " .. SLOW.door_name(m.door_id) .. " opened by " .. (why or "its own prompt \"" .. tostring(SLOW.door_words(SLOW.door_rule(m.door_id))) .. "\"")) end
end

function SLOW.door_start_tick(x: number, y: number, z: number): ()
	local C = SLOW.cards
	if SLOW.FR.n % 30 ~= 11 or SLOW.REST.closed or type(CFG.doors) ~= "table" then return end
	C.started = C.started or {}
	for _, d in CFG.doors do
		if type(d) == "table" and d.is_open == true and SLOW.door_modded(d) and type(d.id) == "string" and C.started[d.id] ~= true
			and dist(x, y, z, tonumber(d.x) or 0, tonumber(d.y) or 0, tonumber(d.z) or 0) < 35.0 then
			local n = (C.started[d.id] or 0) + 1
			local r = tonumber(nat(N.DOOR_GET_RATIO, d.id)) or 0.0
			C.started[d.id] = n
			if math.abs(r) > 0.6 or n > 30 then
				C.started[d.id] = true
				LOGN.n = 0
				if LOGS then log_(string.format("doors: %s %s (is_open = true, ratio %.2f, try %d)", SLOW.door_name(d.id), n > 30 and "could NOT be opened at the start" or "stands open", r, n)) end
			else
				SLOW.door_free(d.id)
				nat(N.DOOR_SET_RATIO, d.id, n % 12 < 6 and 1.0 or -1.0, n <= 2, 2)
			end
		end
	end
end

SLOW.SWITCH_MODEL = "0x776E58FB11B76E15"
function SLOW.switch_may(m: any): boolean
	local C, id = SLOW.cards, m.door_id
	local rule = SLOW.door_rule(id)
	return C.open[id] == true or (C.forced and C.forced[id] == true) or rule.locked == false or rule.keycard == false or SLOW.has_card(m.role)
end

function SLOW.locked_custom(rule: any): string?
	return CustomPrompt.words(rule.locked_prompt or rule.prompt_locked)
end
function SLOW.locked_words(rule: any, role: string): string
	return SLOW.locked_custom(rule) or Prompts.get("card_needed", SLOW.CARD_NAME[role] or "CARD")
end

function SLOW.switch_free(m: any): boolean
	local C, id = SLOW.cards, m.door_id
	local rule = SLOW.door_rule(id)
	if not SLOW.switch_may(m) then return false end
	if C.open[id] or C.forced and C.forced[id] or rule.locked == false or rule.keycard == false then return true end
	local W = C.switch and C.switch[id]
	return W ~= nil and W.here == true
end
function SLOW.switch_spot(m: any, W: any, b: any): any
	if W.spot and (not W.spot.e or vise.native.handle_valid(W.spot.e)) and (W.spot.e or SLOW.FR.n < W.again) then return W.spot end
	W.again = SLOW.FR.n + 120
	W.spot = { x = b[1], y = b[2] + 0.45, z = b[3] + 0.25, h = 0.0 }
	for _, o in SLOW.scan_near(nil, b[1], b[2], b[3] + 0.2, 1.6) do
		if string.upper(string.sub(o.m, 3)) == string.sub(SLOW.SWITCH_MODEL, 3) then

			local mx, my, mz = SLOW.model_mid(o.m, o.x, o.y, o.z, tonumber((nat(N.GET_ENTITY_HEADING, o.e))) or 0.0)
			W.spot = { x = mx, y = my, z = mz, h = 0.0, e = o.e }
			break
		end
	end
	if W.said ~= (W.spot.e ~= nil) then
		W.said = W.spot.e ~= nil
		LOGN.n = 0
		if LOGS then log_(string.format("doors: %s: locked prompt %s %.2f, %.2f, %.2f", SLOW.door_name(m.door_id), W.said and "on the game's switch at" or "WITHOUT the switch object at", W.spot.x, W.spot.y, W.spot.z)) end
	end
	return W.spot
end

function SLOW.switch_key(): boolean
	for _, k in { "F", "E", "R", "RETURN" } do if Input.key_name(k) then return true end end
	for _, k in { "A", "B", "X", "Y" } do if Input.pad_val(k) > 0.5 then return true end end
	return false
end
function SLOW.door_switch_tick(x: number, y: number, z: number): ()
	local C = SLOW.cards
	C.switch = C.switch or {}
	for n, m in C.doors do
		local id = m.door_id
		local rule = SLOW.door_rule(id)
		local b = rule.button
		local far = type(b) == "table" and dist(x, y, z, b[1], b[2], b[3]) or 999.0
		if far < 40.0 then
			local W = C.switch[id] or { again = 0 }
			C.switch[id] = W
			local ratio = math.abs(tonumber(nat(N.DOOR_GET_RATIO, id)) or 0.0)
			local may = SLOW.switch_may(m)
			local here = far < (W.here and 3.6 or 3.0)
			if W.here ~= here then
				W.here = here
				if W.may == may and may then SLOW.door_lock(m) end
			end
			if W.may ~= may then
				W.may = may
				SLOW.door_lock(m)
				LOGN.n = 0
				if LOGS then log_("doors: " .. SLOW.door_name(id) .. (may and " unlocked with her card: it stays shut, the game's own prompt is on its switch" or " blocked: \"" .. SLOW.locked_words(rule, m.role) .. "\" on its switch")) end
			end

			if may and not C.open[id] and not (C.forced and C.forced[id]) and rule.keycard ~= false and rule.locked ~= false then
				if W.free ~= true then
					W.free, W.shuts = true, 0
					pcall(vise.native.call, "0xDD9AF6E8DA22B212", "u64,f32->", id, 0.0)
				end
				if far < 2.6 and SLOW.switch_key() then W.used = SLOW.FR.n end
				if ratio > 0.02 and not (W.used and SLOW.FR.n - W.used < 360) then
					if SLOW.FR.n >= (W.shut_n or 0) then
						W.shut_n = SLOW.FR.n + 20
						if far < 2.6 then W.shuts += 1 end
						if W.shuts > 9 then W.used = SLOW.FR.n end
						nat(N.DOOR_SET_RATIO, id, 0.0, false, 2)
						if not W.told_self then
							W.told_self = true
							LOGN.n = 0
							if LOGS then log_(string.format("doors: %s goes up by itself (ratio %.2f, she is %.1f m from the switch): shut again, it stays unlocked", SLOW.door_name(id), ratio, far)) end
						end
					end
					ratio = 0.0
				end
			else
				W.free = nil
			end
			if may and SLOW.FR.n % 30 == 0 and not SLOW.switch_free(m) then SLOW.door_lock(m) end
			if not may then
				if ratio > 0.02 then
					if SLOW.FR.n % 30 == 0 then SLOW.door_free(id) nat(N.DOOR_SET_RATIO, id, 0.0, false, 2) end
				end
				W.near = far < (W.near and 2.8 or 2.5)
				if W.near and ratio < 0.1 then
					local spot = SLOW.switch_spot(m, W, b)
					world_prompt("card", 9000 + n, { x = spot.x, y = spot.y, z = spot.z, h = 0.0, grey = true }, 0.0, 0.0, SLOW.locked_words(rule, m.role), 1 / 60)
				end
			elseif not C.open[id] and rule.keycard ~= false and rule.locked ~= false and ratio > 0.1 then
				C.open[id] = true
				LOGN.n = 0
				if LOGS then log_("cards: " .. SLOW.door_name(id) .. " opened at the game's own switch with the " .. string.lower(SLOW.CARD_NAME[m.role] or m.role) .. ", unlocked from now on") end
			end
		end
	end
end

function SLOW.door_blast_tick(ped, x: number, y: number, z: number): ()
	local C = SLOW.cards
	if SLOW.FR.n % 3 ~= 0 then return end
	for _, m in C.doors do
		if SLOW.door_rule(m.door_id).button and not (C.drive and C.drive[m.door_id]) and dist(x, y, z, m.x, m.y, m.z) < 60.0 then
			for _, tag in { 1, 58 } do
				if SLOW.gar_call("0x27D3446F29D227B9", "i32,v3,f32->b", tag, m.x, m.y, m.z - 0.8, 4.5) == true then
					if math.abs(tonumber(nat(N.DOOR_GET_RATIO, m.door_id)) or 0.0) < 0.5 then
						SLOW.door_use(m, tag == 1 and "a sticky bomb" or "a breaching charge")
						local rule = SLOW.door_rule(m.door_id)

						if rule.blast_alarm == true or rule.blast_alarm == nil and SLOW.door_rings(rule) then NPC.eye_alarm(ped, "blown door", "You forced a door", nil) end
					end
					break
				end
			end
		end
	end
end
function SLOW.door_drive_tick(): ()
	local C = SLOW.cards
	if not C.drive or next(C.drive) == nil then return end
	for id, D in table.clone(C.drive) do
		local r = tonumber(nat(N.DOOR_GET_RATIO, id)) or 0.0
		if D.t % 30 == 2 then nat(N.DOOR_SET_RATIO, id, D.to, false, 2) end
		D.t += 1
		if D.t == 150 and math.abs(r) < 0.02 then D.to = -1.0 end
		if math.abs(r) > 0.95 or D.t > 900 then
			C.drive[id] = nil
			LOGN.n = 0
			if LOGS then log_(string.format("cards: %s is %s (ratio %.2f after %.1f s, locked %s)", SLOW.door_name(id), math.abs(r) > 0.95 and "open" or "NOT fully open", r, D.t / 60, tostring(nat(N.DOOR_IS_LOCKED, id)))) end
		end
	end
end

function SLOW.door_offered(m: any): boolean
	local C, id = SLOW.cards, m.door_id
	C.offer = C.offer or {}
	local O = C.offer[id]
	if not O then O = { n = 0, yes = false } C.offer[id] = O end
	O.n += 1
	local rec = DoorList.DOORS.by and DoorList.DOORS.by[id]
	if not O.yes and O.n % 10 == 0 and rec and rec.e then
		local out = buffer.create(16)
		local ok, hit = pcall(vise.native.call, "PLAYER::GET_PLAYER_INTERACTION_TARGET_ENTITY", "i32,buf,b,b->b", 0, out, false, false)
		local ok2, aim = pcall(vise.native.call, "PLAYER::_GET_PROMPT_TARGET_ENTITY", "->h")
		O.how = ok and hit == true and buffer.tostring(out) == rec.e and "interaction target" or ok2 and aim == rec.e and "prompt target" or nil
		O.yes = O.how ~= nil
	end
	if (O.yes or O.n == 90) and not O.told then
		O.told = true
		local ok, found, flags = pcall(vise.native.call, "VISE::_DOOR_GET_INFO", "u64->b,u32,f32,f32", id)
		LOGN.n = 0
		local okt, words = pcall(vise.native.call, "HUD::_UI_PROMPT_GET_ACTIVE_PROMPT_TEXT", "->u64")
		if LOGS then log_(string.format("doors: snap gun: %s flags %s, snap_gun = %s, she has one: %s, breachable: %s, prompt of the game: %s, words: %s", SLOW.door_name(id),
			ok and found == true and string.format("0x%08X", flags) or "?", tostring(SLOW.door_rule(id).snap_gun), tostring(SLOW.SNAP and SLOW.SNAP.have), tostring(SLOW.door_native(id)),
			O.how or "not seen in 1.5 s", tostring(okt and words))) end
	end
	return O.yes
end

function SLOW.door_rings(rule: any): boolean
	if rule.alarm == nil then return rule.kick ~= false end
	return rule.alarm == true
end
function SLOW.door_forced(ped, m: any): boolean
	local C, id = SLOW.cards, m.door_id
	local is_locked, ratio = nat(N.DOOR_IS_LOCKED, id), nat(N.DOOR_GET_RATIO, id)
	if not (is_locked == false or (type(ratio) == "number" and math.abs(ratio) > 0.08)) then return false end
	local rule = SLOW.door_rule(id)
	local picked = SLOW.door_picked(m)
	if picked and rule.snap_gun ~= false then
		local a = C.pos[id] or m
		for _, o in C.doors do
			local p = C.pos[o.door_id] or o
			if o == m or (o.role == m.role and dist(a.x, a.y, m.z, p.x, p.y, o.z) < 2.5) then
				C.open[o.door_id] = true
				SLOW.door_free(o.door_id)
			end
		end
		LOGN.n = 0
		if LOGS then log_(string.format("cards: %s opened with the game's own snap gun mini-game (ratio %s), no alarm", SLOW.door_name(id), tostring(ratio))) end
		return true
	end
	local rams = SLOW.door_rams(rule)
	if picked or rams or rule.kick == false then

		local secs = (rams or picked) and math.clamp(tonumber(CFG.door_relock_seconds) or 1.0, 0.0, 60.0) or 0.0
		C.relock, C.closing = C.relock or {}, C.closing or {}
		C.relock[id], C.closing[id] = SLOW.FR.n + math.floor(secs * 60), SLOW.FR.n
		C.shut[id] = nil
		LOGN.n = 0
		if LOGS then log_(string.format("cards: %s was %s: it closes in %.1f s and is locked again once it is shut%s", SLOW.door_name(id),
			picked and "picked (snap_gun = false)" or rams and "rammed (rammable = true)" or "broken open (kick and rammable = false)", secs, not picked and SLOW.door_rings(rule) and ", alarm" or "")) end
		if not picked and SLOW.door_rings(rule) then NPC.eye_alarm(ped, "forced door", "You forced a door", nil) end
		return false
	end
	C.forced = C.forced or {}
	C.forced[id] = true
	LOGN.n = 0
	if LOGS then log_(string.format("cards: %s was forced (locked %s, ratio %s): %s, door stays open", SLOW.door_name(id), tostring(is_locked), tostring(ratio), SLOW.door_rings(rule) and "alarm" or "no alarm (alarm = false)")) end
	if SLOW.door_rings(rule) then NPC.eye_alarm(ped, "forced door", "You forced a door", nil) end
	return true
end
SLOW.FR = { n = 0 } :: any
SLOW.SNAP = { t = -1000, have = false, said = nil } :: any
function SLOW.snap_have(ped): boolean
	local S = SLOW.SNAP

	local now = SLOW.FR.n
	if now - S.t < 120 then return S.have end
	S.t = now
	local have = false
	local ok, inv = pcall(vise.native.call, "0x5C09919CEC2DCB5D", "h->i32", ped)

	local count = 0
	if ok and type(inv) == "number" and inv ~= 0 and inv ~= -1 then
		for _, hidden in { false, true } do
			local ok2, q = pcall(vise.native.call, "0x0368842118780FA2", "i32,u32,b->u64", inv, 0xEE916660, hidden)
			count = math.max(count, ok2 and tonumber(q) or 0)
		end
		have = count > 0
	end
	if S.said ~= have then S.said = have LOGN.n = 0 if LOGS then log_(string.format("cards: snap gun in the inventory: %s (inventory %s, count %s)", tostring(have), tostring(inv), tostring(count))) end end
	S.have = have
	return have
end

function SLOW.door_object(ped, m: any, x: number, y: number): ()
	local rec = DoorList.DOORS.by[m.door_id]
	if not rec or rec.e or not m.center or (rec.ray_t or 0) > SLOW.FR.n then return end
	rec.ray_t = SLOW.FR.n + 30
	local fx, fy = -math.sin(m.h or 0), math.cos(m.h or 0)
	local side = ((x - m.x) * fx + (y - m.y) * fy) >= 0 and 1 or -1
	local e = SLOW.ray(ped, m.x + fx * side * 0.8, m.y + fy * side * 0.8, m.z, m.x - fx * side * 0.4, m.y - fy * side * 0.4, m.z)
	if e == nil or not vise.native.handle_valid(e) then return end
	local model = tostring(nat(N.GET_ENTITY_MODEL, e))
	local w, d, h = SLOW.gar_size(model)
	local ex, ey = nat(N.GET_ENTITY_COORDS, e, true)
	if type(ex) == "number" and math.max(w, d) > 0.6 and math.max(w, d) < 2.6 and h > 1.7 and h < 3.6 and (ex - m.x) ^ 2 + (ey - m.y) ^ 2 < 2.0 then
		(Core.ESP or DoorList).door_bind(rec, e, model)
	end
end

SLOW.door_barge = {} :: any
SLOW.KICK_TASKS = { 290, 356 }
function SLOW.door_barge_start(ped, m: any, x: number, y: number, z: number, dx: number, dy: number): ()
	local B = SLOW.door_barge
	if B.on then return end
	B.on, B.since, B.id, B.m, B.ped, B.tasks, B.sent = true, E.clock(), m.door_id, m, ped, "", false
	B.to = { x = x + dx * 1.9, y = y + dy * 1.9, z = z, h = math.atan2(-dx, dy) }
end
function SLOW.door_barge_over(why: string): ()
	local B = SLOW.door_barge
	B.on = false
	if B.sent then nat(N.CLEAR_TASKS_SOFT, B.ped, false, false) end
	LOGN.n = 0
	if LOGS then log_(string.format("cards: %s %s after %.1f s; tasks of the game's kick seen: %s", SLOW.door_name(B.id), why, E.clock() - B.since, B.tasks == "" and "none" or B.tasks)) end
end
function SLOW.door_barge_tick(ped, x: number, y: number): ()
	local B = SLOW.door_barge
	if not B.on then return end
	local C, id = SLOW.cards, B.id
	local t = E.clock() - B.since
	for _, k in SLOW.KICK_TASKS do
		if not string.find(B.tasks, tostring(k), 1, true) then
			local ok, on = pcall(vise.native.call, "TASK::GET_IS_TASK_ACTIVE", "h,i32->b", ped, k)
			if ok and on == true then B.tasks = B.tasks .. (B.tasks == "" and "" or ", ") .. k end
		end
	end
	if B.gave then
		if (x - B.to.x) ^ 2 + (y - B.to.y) ^ 2 < 0.4 or t - B.gave > 0.7 then
			local why = B.why
			B.gave, B.why = nil, nil
			SLOW.door_barge_over(why)
		end
		return
	end
	if C.forced and C.forced[id] or C.open[id] then
		B.gave, B.why = t, B.sent and "was rammed the game's own way," or "gave way to the game's own kick,"
		return
	end
	if B.tasks ~= "" then
		if t > 2.5 then SLOW.door_barge_over("did not give way,") end
		return
	end
	if not B.sent and t > 0.15 then
		B.sent = true
		Animation.walk_straight(ped, B.to, 3.0)
	end
	if t < 1.1 then return end
	if (x - B.m.x) ^ 2 + (y - B.m.y) ^ 2 > 6.3 then SLOW.door_barge_over("left alone, she walked off") return end
	C.forced = C.forced or {}
	C.forced[id] = true
	SLOW.door_free(id)
	C.drive = C.drive or {}
	C.drive[id] = { t = 0, to = 1.0 }
	B.gave, B.why = t, "thrown open by the mod, it did not give way by itself,"
	if SLOW.door_rings(SLOW.door_rule(id)) then NPC.eye_alarm(ped, "forced door", "You forced a door", nil) end
end
function SLOW.card_tick(ped, x: number, y: number, z: number): ()
	local C = SLOW.cards
	WP.card = WP.card or { id = nil, vi = 0, text = "", want = false, failed = 0.0 }
	WP.card.want = false
	C.t -= 1
	if SLOW.card_adj then C.t = 60 end
	do
		SLOW.FR.n += 1
		if C.closing and next(C.closing) ~= nil then
			for _, m in C.doors do if C.closing[m.door_id] then SLOW.door_lock(m) end end
		end
		SLOW.door_pass_tick()
		SLOW.door_barge_tick(ped, x, y)
		SLOW.door_drive_tick()
		SLOW.door_start_tick(x, y, z)
		SLOW.door_switch_tick(x, y, z)
		SLOW.door_blast_tick(ped, x, y, z)
		SLOW.door_keys(ped, x, y, z)

		if next(C.shut) ~= nil then
			for _, m in C.doors do
				local id = m.door_id
				if C.shut[id] and not C.open[id] and not (C.forced and C.forced[id]) and math.abs(z - m.z) < 4.0
					and (x - m.x) ^ 2 + (y - m.y) ^ 2 < 100.0 and SLOW.door_rule(id).locked ~= false then
					SLOW.door_forced(ped, m)
				end
			end
		end
		if Core.ESP then Core.ESP.doors_tick(ped, x, y, z) end
	end

	local steps = Core.CFG.big_bank_in_steps ~= false
	if C.t <= 0 then
		C.t = 60
		SLOW.doing = "cards and locks"
		SLOW.card_read()
		SLOW.big_leave(ped, x, y, z)
		SLOW.door_apply(x, y, z)
		C.round = C.round or { sweep = true, n = 0 }
	end
	local Q = C.round
	if Q and Q.sweep then
		SLOW.doing = "looks for old cards"
		if SLOW.card_sweep(ped, x, y, z, steps) ~= false then Q.sweep = false end
	end
	if Q and not Q.sweep and Q.n == 0 then
		Q.n = 1
		SLOW.doing = "puts the cards down"
		for _, m in C.list do
			local near = dist(x, y, z, m.x, m.y, m.z) < 30.0 and not SLOW.REST.closed
			if SLOW.REST.closed and C.ent[m.kind] then SLOW.card_drop(m.kind) end
			local e = C.ent[m.kind]
			if e and not (vise.native.handle_valid(e) and nat(N.ENTITY_EXISTS, e) == true) then e = nil C.ent[m.kind] = nil end
			if not near then C.try[m.kind] = nil
			elseif not e and not C.have[SLOW.CARD_KIND[m.kind]] and not (m.kind == "s3_card" and C.have.card2) and (C.try[m.kind] or 0) < 3 then
				C.round = nil
				SLOW.card_spawn(ped, m)
				return
			end
		end
	end
	if Q and Q.n > 0 then
		local last = steps and math.min(Q.n + 1, #C.doors) or #C.doors
		for n = Q.n, last do
			local m = C.doors[n]
			SLOW.doing = "locks and readers, door " .. n
			if dist(x, y, z, m.x, m.y, m.z) < 60.0 then
				local id = m.door_id
				C.forced = C.forced or {}
				local rule = SLOW.door_rule(id)
				if rule.locked == false then C.forced[id] = true end

				if C.open[id] or C.forced[id] then
					nat(N.DOOR_LOCK_STATE, id, 0)
					nat(N.DOOR_FLAGS, id, true, 1, 0, 0)
				else
					SLOW.door_lock(m)
				end
				SLOW.keypad_tick(ped, m, dist(x, y, z, m.x, m.y, m.z))
				if m.center then C.pos[id] = C.pos[id] or { x = m.x, y = m.y, z = m.z } end
				if not C.pos[id] and dist(x, y, z, m.x, m.y, m.z) < 15.0 then
					local fx, fy = -math.sin(m.h or 0), math.cos(m.h or 0)
					local e, hp = SLOW.ray(ped, m.x, m.y, m.z + 0.3, m.x + fx * 4, m.y + fy * 4, m.z + 0.3)

					if e and hp and type(m.model) == "string" and string.upper(tostring(nat(N.GET_ENTITY_MODEL, e))) == string.upper(m.model) then C.pos[id] = hp
					else C.pos[id] = { x = m.x + fx * 0.9, y = m.y + fy * 0.9, z = m.z } end
				end
			end
		end
		Q.n = last + 1
		if last >= #C.doors then C.round = nil end
	end
	for _, m in C.list do
		if C.ent[m.kind] and dist(x, y, z, m.x, m.y, m.z) < 12.0 then
			SLOW.gar_call("0xF206D80B2D261FB3", "v3,i32,i32,i32,f32,f32->", m.x, m.y, m.z + 0.22, 90, 190, 255, 0.7, 3.0)
		end
	end
	if MAP.on or SLOW.CODE.on or SLOW.WIRE.on or SLOW.MIR.on or SLOW.PLACE.on or (C.busy or 0.0) > E.clock() then return end
	if SLOW.REST.closed then return end
	for n, m in C.list do
		local role = SLOW.CARD_KIND[m.kind]
		if not C.have[role] and not (role == "blank" and C.have.card2) and math.sqrt((x - m.x) ^ 2 + (y - m.y) ^ 2) < 1.8 and math.abs(z - m.z) < 1.8 then
			if world_prompt("card", n, { x = m.x, y = m.y, z = m.z, h = 0.0, grey = Prompts.faded("card_take") }, 0.0, 0.15, Prompts.get("card_take", SLOW.CARD_NAME[role]), 1 / 60) then
				wp_drop("card")
				local e = C.ent[m.kind]
				local function take(): ()
					C.have[role] = true
					if e and C.ent[m.kind] == e and CFG.card_animations ~= false then
						Focus.drop(e)
						C.ent[m.kind], C.try[m.kind] = nil, nil
						if C.old then C.old[m.kind] = nil end
					else
						SLOW.card_drop(m.kind)
					end
					LOGN.n = 0
					if LOGS then log_("cards: " .. role .. " taken") end
					local card = SLOW.CARD_NAME[role]
					Notice.show("card_taken", string.sub(card, 1, 1) .. string.lower(string.sub(card, 2)))
				end
				if CFG.card_animations == false then take() return end
				C.busy = E.clock() + 15.0
				Animation.grab(ped, { point = { x = m.x, y = m.y, z = m.z }, prop = e, model = e and SLOW.CARD_LOOKS[SLOW.card_look(m)][1] or nil, clock = E.clock, take = take,
					done = function(_ok: boolean) C.busy = nil end })
			end
			return
		end
	end
	local box = C.box
	if box and not C.alarm_cut and math.abs(z - box.z) < 1.5 and math.sqrt((x - box.x) ^ 2 + (y - box.y) ^ 2) < SLOW.puzzle_near("roof") then
		local fx, fy = -math.sin(box.h or 0), math.cos(box.h or 0)
		local key = SLOW.try_locked("big_wire") and "system_locked" or "cut_alarm"
		if world_prompt("card", 91, { x = box.x + fx * 0.6, y = box.y + fy * 0.6, z = box.z, h = 0.0, grey = Prompts.faded(key) }, 0.0, 0.25, Prompts.get(key), 1 / 60) and not SLOW.try_locked("big_wire") then
			SLOW.roof_cut(ped, box)
		end
		return
	end
	local rack = C.rack
	if rack and not C.wiped and math.abs(z - rack.z) < 1.5 and math.sqrt((x - rack.x) ^ 2 + (y - rack.y) ^ 2) < SLOW.puzzle_near("server") then
		local fx, fy = -math.sin(rack.h or 0), math.cos(rack.h or 0)
		local key = SLOW.try_locked("big_cctv") and "system_locked" or "wipe_recordings"
		if world_prompt("card", 92, { x = rack.x + fx * 0.6, y = rack.y + fy * 0.6, z = rack.z, h = 0.0, grey = Prompts.faded(key) }, 0.0, 0.25, Prompts.get(key), 1 / 60) and not SLOW.try_locked("big_cctv") then
			wp_drop("card")
			SLOW.place(ped, rack, SLOW.POSE, function()
				SLOW.mir_start(ped, { x = rack.x, y = rack.y, z = rack.z, key = "big_cctv" }, function()
					C.wiped = true
					SLOW.big_wiped(true)
					LOGN.n = 0
					if LOGS then log_("cards: the recordings are wiped in the server room") end
					Notice.show("big_recordings_gone")
				end)
			end)
		end
		return
	end
	local off = C.office
	if off and not C.have.card2 and math.abs(z - off.z) < 1.5 and math.sqrt((x - off.x) ^ 2 + (y - off.y) ^ 2) < SLOW.puzzle_near("pc") then
		local fx, fy = -math.sin(off.h or 0), math.cos(off.h or 0)
		local say = SLOW.try_locked("big_card") and "locked after three failed tries" or C.have.blank and "she has the blank card, it can be written" or "she has no blank card"
		if C.said_pc ~= say then
			C.said_pc = say
			LOGN.n = 0
			if LOGS then log_("cards: at the PC that writes the server card, " .. say) end
		end

		local asks = not C.have.blank and CustomPrompt.faded_pressed("card", Notice.now)
		if not C.have.blank and (asks or (C.told_blank or 0) <= SLOW.FR.n) then
			C.told_blank = SLOW.FR.n + 3600
			for _, m in C.list do
				if SLOW.CARD_KIND[m.kind] == "blank" then
					local w = SLOW.where_text(x, y, z, m)
					Notice.again("blank_needed", w)
					break
				end
			end
		end
		local key = SLOW.try_locked("big_card") and "system_locked" or C.have.blank and "write_card" or "blank_needed"
		if world_prompt("card", 90, { x = off.x + fx * 0.6, y = off.y + fy * 0.6, z = off.z, h = 0.0, grey = Prompts.faded(key) }, 0.0, 0.15,
			Prompts.get(key), 1 / 60) and C.have.blank and not SLOW.try_locked("big_card") then
			wp_drop("card")
			SLOW.place(ped, off, SLOW.POSE, function()
				SLOW.code_start(ped, { x = off.x, y = off.y, z = off.z, key = "big_card" }, function()
					C.have.blank, C.have.card2 = nil, true
					LOGN.n = 0
					if LOGS then log_("cards: blank card written, server access") end
					Notice.show("server_card")
				end)
			end)
			SLOW.PLACE.code = true
		end
		return
	end
	local radius = math.clamp(tonumber(CFG.card_reader_radius) or 1.8, 0.5, 4.0)
	local best, bd, bn = nil, radius, 0
	for n, m in C.doors do
		local q = C.pos[m.door_id]
		local r = SLOW.door_rule(m.door_id)
		if q and not r.button and not SLOW.PASS.on[m.door_id] and (r.prompt or not C.open[m.door_id] and not (C.forced and C.forced[m.door_id])) and r.locked ~= false and (r.keycard ~= false or r.snap_gun ~= false or r.prompt or SLOW.locked_custom(r)) and math.abs(z - m.z) < 1.5 then
			local d = math.sqrt((x - q.x) ^ 2 + (y - q.y) ^ 2)
			for _, sl in SLOW.PAD_SLOT do
				local k = C.pad[SLOW.pad_key(m.door_id, sl)]
				if k then d = math.min(d, math.sqrt((x - k.x) ^ 2 + (y - k.y) ^ 2)) end
			end
			local h2 = r.bare_side
			if type(h2) == "table" and tonumber(h2[1]) and tonumber(h2[2]) then d = math.min(d, math.sqrt((x - h2[1]) ^ 2 + (y - h2[2]) ^ 2)) end
			if r.prompt and m.center then d = d * 0.6 end
			if d < bd then best, bd, bn = m, d, n end
		end
	end
	if not best then C.at_door = nil return end
	SLOW.door_object(ped, best, x, y)
	local q = C.pos[best.door_id]
	local fx, fy = -math.sin(best.h or 0), math.cos(best.h or 0)
	local side = ((x - q.x) * fx + (y - q.y) * fy) >= 0 and 1 or -1
	local rule = SLOW.door_rule(best.door_id)
	local words = SLOW.door_words(rule)
	if words then
		if math.abs(tonumber(nat(N.DOOR_GET_RATIO, best.door_id)) or 0.0) > 0.5 or (C.drive and C.drive[best.door_id]) then return end
		local g = rule.prompt_at == "handle" and type(rule.handle) == "table" and rule.handle or nil
		local px, py, pz = g and tonumber(g[1]) or best.center and best.x or q.x, g and tonumber(g[2]) or best.center and best.y or q.y, g and tonumber(g[3]) or best.z
		local id = best.door_id
		local ready = C.open[id] == true or (C.forced and C.forced[id] == true) or not SLOW.door_need(rule)
		local holds = not ready and rule.keycard ~= false and SLOW.has_card(best.role)
		if not (ready or holds) and (rule.keycard == false or SLOW.door_native(id)) then return end
		local go = ready or holds
		if world_prompt("card", 7000 + bn * 4 + (side > 0 and 1 or 0) + (go and 2 or 0), { x = px + fx * side * 0.2, y = py + fy * side * 0.2, z = pz, h = 0.0, grey = not go }, 0.0, 0.0,
			go and words or SLOW.locked_words(rule, best.role), 1 / 60) and go then
			wp_drop("card")
			SLOW.door_use(best, holds and "the " .. string.lower(SLOW.CARD_NAME[best.role]) .. ", unlocked from now on" or nil)
		end
		return
	end
	local card = rule.keycard ~= false and SLOW.has_card(best.role)

	local gun = SLOW.snap_have(ped)
	local snap = not card and gun and (CFG.snap_gun_instant == true and rule.snap_gun ~= false or rule.snap_own == true)
	local have = card or snap
	local name = (snap or rule.keycard == false) and Prompts.CARDS.snap or SLOW.CARD_NAME[best.role]
	local pad = SLOW.pad_side(best, q, fx, fy, side)

	if LOGS then SLOW.door_offered(best) end
	local own = rule.breach_prompt == true and rule.kick ~= false

	local sealed = rule.snap_gun == false and rule.kick == false and not SLOW.door_rams(rule)
	local native = not own and not sealed and SLOW.door_native(best.door_id)

	local picks = gun and rule.snap_gun ~= false
	if C.at_door ~= best.door_id then
		C.at_door = best.door_id
		LOGN.n = 0
		local who, far = NPC.nearest(q.x, q.y, best.z)
		if LOGS then log_(string.format("doors: at %s, side %d, nearest person %s %.1f m: card %s, snap gun %s (allowed: %s), the game offers something: %s, reader on this side: %s", SLOW.door_name(best.door_id), side, who, far,
			tostring(card), tostring(gun), tostring(rule.snap_gun ~= false), tostring(native), tostring(pad ~= nil))) end
	end
	if native and not (card and (pad or not picks)) then return end
	local lx, ly = 0.0, 0.0
	if pad then lx, ly = math.sin(pad.h), -math.cos(pad.h) end

	local at, given = rule.prompt_at, nil
	local bare = pad == nil
	if at == "handle" then given = rule.handle
	elseif at == "reader" and not pad then given = rule.reader end
	if at == "door" or at == "handle" then pad = nil end
	if pad and type(rule[pad.slot]) == "table" and pad.door == best.door_id then
		local g = rule[pad.slot]
		if tonumber(g[1]) and tonumber(g[2]) and tonumber(g[3]) then pad = { x = g[1], y = g[2], z = g[3], h = pad.h, slot = pad.slot, door = pad.door } end
	end
	local h2, rd = rule.bare_side, rule.reader
	if bare and at ~= "door" and type(h2) == "table" and tonumber(h2[1]) and tonumber(h2[2]) then

		if type(rd) ~= "table" or not (tonumber(rd[1]) and tonumber(rd[2])) or ((h2[1] - rd[1]) * fx + (h2[2] - rd[2]) * fy >= 0 and 1 or -1) == side then given = h2 end
	end
	if not pad and rule.own_prompt == true then given = rule.handle end
	if type(given) ~= "table" or not (tonumber(given[1]) and tonumber(given[2]) and tonumber(given[3])) then given = nil end
	local spot = given and { x = given[1] + fx * side * 0.08, y = given[2] + fy * side * 0.08, z = given[3], h = 0.0 }
		or pad and { x = pad.x + lx * 0.06, y = pad.y + ly * 0.06, z = pad.z, h = 0.0 }
		or { x = q.x + fx * side * 0.15, y = q.y + fy * side * 0.15, z = best.z, h = 0.0 }
	local breach = own and not have
	if breach then
		local g = type(rule.handle) == "table" and rule.mod_words ~= "drawn" and rule.handle or nil
		spot = g and { x = g[1] + fx * side * 0.08, y = g[2] + fy * side * 0.08, z = g[3], h = 0.0 } or { x = q.x + fx * side * 0.15, y = q.y + fy * side * 0.15, z = best.z, h = 0.0 }
		if SLOW.door_barge.on then return end
		if rule.own_prompt ~= true and not Prompts.faded("door_breach") then spot.key = "R" end
	end
	local key = breach and "door_breach" or have and (pad and "card_tap" or "card_use") or "card_needed"
	spot.grey, spot.reach = Prompts.faded(key), radius - 0.3
	local hit = world_prompt("card", 1000 + bn * 4 + (side > 0 and 1 or 0) + (pad and 2 or 0) + (given and 5000 or 0) + (breach and 20000 or 0), spot,
		0.0, (pad or given or breach) and 0.0 or 0.25, not have and not breach and SLOW.locked_custom(rule) or Prompts.get(key, name), 1 / 60)
	if pad and have and not hit and not spot.grey and vise.input.just_pressed("F") == true then hit = true if LOGS then log_("cards: F taken directly at the keypad") end end
	if breach then
		if hit and rule.own_prompt == true or spot.key and (vise.input.just_pressed("R") == true or Input.device() == "pad" and pad_just("B")) then SLOW.door_barge_start(ped, best, x, y, z, fx * -side, fy * -side) end
		return
	end
	if hit and have then
		wp_drop("card")
		local function unlock(): ()
			for _, m in C.doors do
				local o = C.pos[m.door_id]
				if m.role == best.role and o and dist(q.x, q.y, best.z, o.x, o.y, m.z) < 2.5 then
					C.open[m.door_id] = true
					nat(N.DOOR_LOCK_STATE, m.door_id, 0)
					nat(N.DOOR_FLAGS, m.door_id, true, 1, 0, 0)
				end
			end
		end
		local door, role = best.door_id, best.role
		local function opened(): ()
			if not C.open[door] then unlock() end
			LOGN.n = 0
			Notice.show("door_unlocked")
			C.t = 1
			if LOGS then log_(string.format("cards: %s%s used on %s, locked now: %s", snap and "snap gun instead of " or "", tostring(role), SLOW.door_name(door), tostring(nat(N.DOOR_IS_LOCKED, door)))) end
		end
		if CFG.card_animations == false then opened() return end
		C.busy = E.clock() + 15.0
		Animation.tap(ped, { point = { x = spot.x, y = spot.y, z = spot.z }, model = not snap and SLOW.CARD_LOOKS[SLOW.CARD_PLAN_B][1] or nil, clock = E.clock, touch = opened, done = function(ok: boolean)
			C.busy = nil
			if not ok then opened() end
		end })
	end
end

local MARKS = { list = nil, n = 0, rounds = 0, seen = {} } :: any
local SKIP = { ["0x35B017BFD2270403"] = true }
function SLOW.marks_step(px: number, py: number, pz: number): ()
	if MARKS.n >= #(MARKS.list or {}) then
		MARKS.n = 0
		MARKS.rounds -= 1
		if not MARKS.list or MARKS.rounds <= 0 then
			MARKS.list, MARKS.rounds = {}, 5
			local ok, marks = SLOW.heist_data("heist_marks")
			for _, m in ok and type(marks) == "table" and marks or {} do
				if type(m) == "table" and m.kind == "door_obj" and type(m.model) == "string" and m.model ~= "nil" and not SKIP[m.model] and m.action ~= "lock"
					and not SLOW.CARD_NAME[m.role or ""] and not SLOW.door_held(m.door_id) and type(m.x) == "number" and type(m.door_id) == "string" and #m.door_id > 3 then
					table.insert(MARKS.list, m)
				end
			end
		end
	end
	MARKS.n += 1
	local m = MARKS.list[MARKS.n]
	if not m or dist(px, py, pz, m.x, m.y, m.z) >= 60 then return end
	local id, state = m.door_id, nil
	local fx, fy = px + 966.0, py + 1242.0
	local inside = math.abs(fx * 0.940 - fy * 0.342) < 28.0 and math.abs(fx * 0.342 + fy * 0.940) < 30.0
	local locked = nat(N.DOOR_IS_LOCKED, id)
	if SLOW.REST.closed and not inside and m.z > 4.0 and m.z < 8.0 then
		if locked ~= true then nat(N.DOOR_SET_RATIO, id, 0.0, false, 2) end
		nat(N.DOOR_LOCK_STATE, id, 1)
		nat(N.DOOR_FLAGS, id, true, 1, 1, 0)
		state = "bank closed, locked"
	else
		nat(N.DOOR_LOCK_STATE, id, 0)
		nat(N.DOOR_FLAGS, id, true, 1, 0, 0)
		state = "id " .. tostring(id) .. ", was locked: " .. tostring(locked)
	end
	if MARKS.seen[m] ~= state then
		MARKS.seen[m] = state
		if LOGS then log_(string.format("mission doors: mark %d (%.1f, %.1f): %s", MARKS.n, m.x, m.y, tostring(state))) end
	end
end
end
