-- ============================================================================
-- ZED_Bank BIG ONE: PEOPLE - customers, tellers, office workers and guards: placing them, walking, sitting; what the guards see, warning, chasing, the alarm.
--   SLOW.npc_tick(...)  every tick: the people        SLOW.eye_tick(...)  every tick: what they notice
--   SLOW.eye_alarm(who, why, text, ...)  sets off the alarm        SLOW.EYE_FREE  rooms where she may be
-- Adapted (changed) from Bank Heist Mod v1.1.0 by SIEMIPIER (https://github.com/SIEMIPIER/Bank-Heist-Mod). GTA VI + VISE only, see AI_MODDING_CONTEXT.md.
-- A part of the Big One: only ZED_BigHeist.luau loads it, with E = what the adapter hands over. SLOW, CFG and N are the Big One's OWN
-- tables (settings: big_one in ZED_Settings.luau), not the ones of the eight small banks. Everything here hangs on SLOW, so the parts
-- call each other through it: SLOW.door_name(id), SLOW.cards.have, ...
-- ============================================================================
return function(E: any): ()
local Notice = require("ZED_Core/ZED_Notice")
local DeathSquad = require("ZED_Core/ZED_DeathSquad")
local Animation = require("ZED_Core/ZED_Animation") -- Animation.act: from one thing to the next without a jump
local ACQ = E.ACQ
local CFG = E.CFG
local LOGN = E.LOGN
local MAP = E.MAP
local N = E.N
local SLOW = E.SLOW
local anim_params = E.anim_params
local dist = E.dist
local log_ = E.log_
local nat = E.nat

SLOW.NPC = { live = {}, t = 0, show = true } :: any
SLOW.NPC_TYPES = {
	guard = { "Guard", { "s_m_x_aa_securityguardbank_00", "s_f_x_aa_securityguardbank_00", "s_m_x_aa_securityguard_00", "s_f_x_aa_securityguard_00",
		"s_m_x_aa_privatesecurityhighend_00", "g_m_m_penthouse_security_00" }, "stand_guard_unarmed" },
	patrol = { "Walking guard", { "s_m_x_aa_securityguardbank_00", "s_f_x_aa_securityguardbank_00", "s_m_x_aa_securityguard_00", "s_f_x_aa_securityguard_00",
		"s_m_x_aa_privatesecurityhighend_00", "g_m_m_penthouse_security_00" }, "stand_guard_unarmed" },
	teller = { "Bank teller", { "s_f_x_aa_banktellerhigh_00", "s_m_x_aa_banktellerhigh_00", "s_f_x_aa_banktellermid_00", "s_m_x_aa_banktellermid_00",
		"s_f_x_aa_banktellerlow_00", "s_m_x_aa_banktellerlow_00" }, "stand_wait" },
	office = { "Office worker", { "s_f_x_aa_officeworkermid_00", "s_m_x_aa_officeworkermid_00", "a_f_m_aa_corporate_formal_mixed_high_00",
		"a_m_m_aa_corporate_formal_mixed_high_00", "s_f_x_aa_officeworkercasual_00", "s_m_x_aa_officeworkercasual_00", "s_f_x_aa_cleaner_00" }, "stand_wait" },
	customer = { "Customer", { "a_f_x_aa_daywearelegant_mixed_mixed_high_00", "a_m_x_aa_daywearelegant_mixed_mixed_high_00", "a_f_x_aa_genpop_casual_mixed_mid_00",
		"a_m_x_aa_genpop_casual_mixed_mid_00", "a_f_x_aa_shopping_mixed_mixed_high_00", "a_m_x_aa_shopping_mixed_mixed_high_00",
		"a_m_x_aa_tourist_mixed_mixed_mid_00" }, "stand_wait" },
	swat = { "SWAT", { "s_m_x_aa_armoredswat_00", "s_m_x_aa_lightarmoredswat_00" }, "stand_guard_rifle" },
} :: any
function SLOW.npc_load(): any
	local P = SLOW.NPC
	if P.list then return P.list end
	local ok, d = SLOW.heist_data("heist_npcs")
	P.list = {}
	if ok and type(d) == "table" then
		if d.show == false then P.show = false end
		P.react = d.react == true
		if P.react then P.walk = true end
		for _, n in (type(d.list) == "table" and d.list or {}) do
			if type(n) == "table" and type(n.x) == "number" and SLOW.NPC_TYPES[n.kind or ""] then
				if n.chair and not n.chair.m then n.chair.m = "0x9C964090313290C2" end
				table.insert(P.list, n)
			end
		end
		-- Customers used to stand frozen where they spawned. Give each one a loop through the OTHER customers' spots
		-- (all standing places in the lobby, so the nav-mesh path is known good) and back home. Tellers, guards and
		-- office staff are untouched: tellers keep their banking posts. Switch: big_one.wander_customers.
		if CFG.wander_customers ~= false then
			local spots = {}
			for _, n in P.list do
				if n.kind == "customer" and not n.chair and not n.route then spots[#spots + 1] = n end
			end
			for i, n in spots do
				local route = {}
				for k = 1, math.min(3, #spots - 1) do
					local o = spots[(i + k * 3 - 1) % #spots + 1]
					if o ~= n then route[#route + 1] = { x = o.x, y = o.y, z = o.z } end
				end
				if #route > 0 then n.route = route end
			end
		end
	end
	return P.list
end
function SLOW.npc_looks(n: any): any return SLOW.NPC_TYPES[n.kind][2] end
function SLOW.npc_name(n: any): string
	local k, all = 0, SLOW.npc_load()
	for _, o in all do
		if o.kind == n.kind then k += 1 end
		if o == n then break end
	end
	return SLOW.NPC_TYPES[n.kind][1] .. " " .. k
end
function SLOW.npc_ok(e: any): boolean
	return e ~= nil and vise.native.handle_valid(e) and nat(N.ENTITY_EXISTS, e) == true
end
function SLOW.npc_drop(n: any): ()
	local L = SLOW.NPC.live[n]
	SLOW.NPC.live[n] = nil
	if L then Animation.free(L.e) SLOW.kill(L.e, true) end
end
-- back to his place and what he did there, on his own feet
function SLOW.npc_back(n: any, L: any): ()
	local act = n.act or SLOW.NPC_TYPES[n.kind][3]
	Animation.act(L.e, { spot = { x = n.x, y = n.y, z = n.z, h = n.h }, scenario = act ~= "still" and act or nil,
		order = act == "still" and function(e: any) SLOW.gar_call("0x126CE6A66E641EC1", "h,i32->", e, -1) end or nil })
end
-- only for somebody who was just made: he is PUT there
function SLOW.npc_act(n: any): ()
	local L = SLOW.NPC.live[n]
	if not L or not SLOW.npc_ok(L.e) then return end
	if n.chair then
		SLOW.npc_seat(n)
		SLOW.npc_sit_pose(n, L)
		return
	end
	L.sit = nil
	nat(N.CLEAR_TASKS, L.e, false, false)
	nat(N.SET_COORDS, L.e, n.x, n.y, n.z, false, false, false, 0.0)
	nat(N.SET_ENTITY_HEADING, L.e, n.h)
	local act = n.act or SLOW.NPC_TYPES[n.kind][3]
	nat(N.FREEZE, L.e, false)
	if act == "still" then
		SLOW.gar_call("0x126CE6A66E641EC1", "h,i32->", L.e, -1)
	else
		SLOW.gar_call("0xEDD6EAB0ADB4ABC9", "h,u32,i32,b,u32,f32,b->", L.e, vise.joaat(act), -1, true, 0, n.h, false)
	end
end
SLOW.SIT = {
	desk = { f = "ambient@scenarios@itemuse@sit@chair@attable@feettogether@handsontable@female_a@average@base",
		m = "ambient@scenarios@itemuse@sit@chair@attable@feettogether@handsontable@male_a@average@base" },
	easy = { f = "ambient@scenarios@itemuse@sit@chair@leanback@legscrossed@rlegoverlleg@bhandsonbthighs@female_a@base",
		m = "ambient@scenarios@itemuse@sit@chair@leanback@feettogether@bhandsonbthighs@male_a@base" },
} :: any
function SLOW.npc_seats(): any
	local P = SLOW.NPC
	if not P.seats then
		local ok, d = SLOW.heist_data("heist_seats")
		P.seats = ok and type(d) == "table" and d or {}
		for k, o in table.clone(P.seats) do if type(o) ~= "table" or (o.u == 1 and o.f == 0 and o.s == 0) then P.seats[k] = nil end end
	end
	return P.seats
end
function SLOW.npc_seat(n: any): ()
	local c = n.chair
	local o = SLOW.npc_seats()[c.m or "any"] or { f = 0.0, s = 0.0, u = 0.0, t = 0.0 }
	local fx, fy = -math.sin(c.h), math.cos(c.h)
	n.x, n.y, n.z = c.x + fx * o.f + fy * o.s, c.y + fy * o.f - fx * o.s, c.z + o.u
	n.h = (c.h + o.t) % (2 * math.pi)
end
function SLOW.npc_head(e: any): number?
	local ok, i = pcall(nat, N.PED_BONE, e, 31086)
	if not ok or type(i) ~= "number" or i < 0 then return nil end
	local ok2, _, _, bz = pcall(vise.native.call, "0xCB97E35A7D305AF1", "h,i32->v3", e, i)
	local _, _, z = nat(N.GET_ENTITY_COORDS, e, true)
	if not ok2 or type(bz) ~= "number" or type(z) ~= "number" or bz == 0 then return nil end
	return bz - z
end
function SLOW.npc_sit_pose(n: any, L: any): ()
	local looks = SLOW.npc_looks(n)
	local name = looks[((n.look or 1) - 1) % #looks + 1]
	local woman = string.sub(name, 2, 4) == "_f_"
	local act = n.act or (n.kind == "customer" and "sit_chair" or "sit_chair_atdesk_computer")
	local set = act == "sit_chair" and SLOW.SIT.easy or SLOW.SIT.desk
	local dh, ch = vise.joaat(woman and set.f or set.m), vise.joaat("base")
	nat(N.REQ_ANIM_DICT, dh)
	for _ = 1, 120 do
		if nat(N.ANIM_DICT_LOADED, dh) == true then break end
		vise.wait(0)
	end
	LOGN.n = 0
	if nat(N.ANIM_DICT_LOADED, dh) ~= true then log_("people: " .. SLOW.npc_name(n) .. ": the sitting pose did not load") return end
	L.dh, L.ch = dh, ch
	local ways = { "clip, held", "clip, free", "clip, whole body", "scenario" }
	local first = SLOW.SIT.way or 1
	for k = 0, #ways - 1 do
		local w = (first - 1 + k) % #ways + 1
		if not SLOW.npc_ok(L.e) then return end
		nat(N.CLEAR_TASKS, L.e, false, false)
		nat(N.FREEZE, L.e, w == 1)
		nat(N.SET_COORDS, L.e, n.x, n.y, n.z, false, false, false, 0.0)
		nat(N.SET_ENTITY_HEADING, L.e, n.h)
		local sure = SLOW.SIT.way == w
		for _ = 1, sure and 8 or 25 do vise.wait(0) end
		if not SLOW.npc_ok(L.e) then return end
		local h0 = L.stand or SLOW.npc_head(L.e)
		if h0 and h0 > 0.5 then L.stand = h0 end
		if w == 4 then
			SLOW.gar_call("0xEDD6EAB0ADB4ABC9", "h,u32,i32,b,u32,f32,b->", L.e, vise.joaat(act), -1, true, 0, n.h, false)
		else
			local prm = anim_params(dh, ch, { name = "sit", dur = -1, flags = 1 })
			if w == 3 then
				buffer.writef32(prm, 0x50, -1.0)
				buffer.writeu32(prm, 0x38, 9)
			end
			nat(N.PLAY_SCRIPTED_ANIM, L.e, prm)
		end
		if sure and w < 4 then
			vise.wait(0)
			L.sit = true
			return
		end
		local on1, on2 = false, false
		for f = 1, 70 do
			vise.wait(0)
			if f == 15 and w < 4 then on1 = nat(N.IS_PLAYING_ANIM, L.e, dh, ch, 3) == true end
		end
		if not SLOW.npc_ok(L.e) then return end
		if w < 4 then on2 = nat(N.IS_PLAYING_ANIM, L.e, dh, ch, 3) == true end
		local h1 = SLOW.npc_head(L.e)
		local _, _, z1 = nat(N.GET_ENTITY_COORDS, L.e, true)
		local low = h1 ~= nil and h1 < (L.stand or 0.65) - 0.15
		LOGN.n = 0
		log_(string.format("people: %s (%s), sitting by %s: playing %s, then %s; head %.2f before, %.2f after, body moved %.2f: %s", SLOW.npc_name(n), woman and "woman" or "man",
			ways[w], tostring(on1), tostring(on2), h0 or -9, h1 or -9, (tonumber(z1) or n.z) - n.z, low and "sits" or h1 == nil and on2 and "sits, as far as I can tell" or "does not sit"))
		if low or (h1 == nil and on2) then
			SLOW.SIT.way = w
			L.sit = w < 4
			return
		end
	end
	SLOW.say_dev("dev_not_sitting", SLOW.npc_name(n))
end
function SLOW.npc_sit_again(n: any, L: any, now: boolean?): ()
	if not L.sit or not L.dh or not SLOW.npc_ok(L.e) then return end
	local prm = anim_params(L.dh, L.ch, { name = "sit", dur = -1, flags = SLOW.SIT.way == 3 and 9 or 1 })
	buffer.writef32(prm, 0x20, 0.6) -- the game let him do something else: sit down again slowly
	if SLOW.SIT.way == 3 then buffer.writef32(prm, 0x50, -1.0) end
	if now then buffer.writef32(prm, 0x20, 0.0) buffer.writef32(prm, 0x50, 0.0) end
	nat(N.PLAY_SCRIPTED_ANIM, L.e, prm)
end
-- old = who stood there before we made ours: never one of them
function SLOW.npc_find(ped, n: any, key: string, old: any): any
	local function ours(e: any): boolean return SLOW.MINE[e] == true or old ~= nil and not old[e] end
	local function taken(e: any): boolean
		for _, L in SLOW.NPC.live do if L.e == e then return true end end
		return e == ped
	end
	for _, o in SLOW.scan_near(ped, n.x, n.y, n.z, 1.6, true) do
		if "0x" .. string.upper(string.sub(o.m, 3)) == key and not taken(o.e) and ours(o.e) then return o.e end
	end
	local out = buffer.create(16)
	local ok, hit = pcall(vise.native.call, "PED::GET_CLOSEST_PED", "v3,f32,b,b,buf,b,b,b,b->b", n.x, n.y, n.z, 1.6, true, true, out, false, false, false, false)
	if ok and hit == true then
		local e = buffer.tostring(out)
		if vise.native.handle_valid(e) and not taken(e) and SLOW.model_of(e) == key and ours(e) then return e end
	end
	return nil
end
function SLOW.npc_spawn(ped, n: any): ()
	local P = SLOW.NPC
	local L = P.live[n] or { try = 0 }
	P.live[n] = L
	L.try += 1
	local looks = SLOW.npc_looks(n)
	local name = looks[((n.look or 1) - 1) % #looks + 1]
	local key = "0x" .. string.upper(string.sub(tostring(vise.mm3_64(name)), 3))
	nat(N.REQ_MODEL, key, false)
	for _ = 1, 180 do
		if nat(N.MODEL_LOADED, key) == true then break end
		vise.wait(0)
	end
	local loaded, why = nat(N.MODEL_LOADED, key) == true, ""
	L.e = SLOW.npc_find(ped, n, key, L.old)
	if loaded and not L.e then
		L.old = L.old or SLOW.seen_near(ped, n.x, n.y, n.z, 6.0)
		local ok, yes = pcall(vise.native.call, "VISE::_CREATE_PED", "u64,v3,f32->i32", key, n.x, n.y, n.chair and n.chair.z or n.z - 1.0, n.h)
		why = ok and tostring(yes) or tostring(yes)
		if ok and yes == 1 then
			for f = 1, 180 do
				vise.wait(0)
				if f % 2 == 0 then L.e = SLOW.npc_find(ped, n, key, L.old) end
				if L.e then break end
			end
		end
	end
	pcall(vise.native.call, "STREAMING::SET_MODEL_AS_NO_LONGER_NEEDED", "u64->", key)
	if L.e then SLOW.MINE[L.e], L.old = true, nil end
	LOGN.n = 0
	log_(string.format("people: %s (%s) at %.2f, %.2f, %.2f: %s", SLOW.npc_name(n), name, n.x, n.y, n.z,
		L.e and "there" or not loaded and "the look did not load" or "did not spawn, answer " .. why))
	if L.e and P.live[n] ~= L then
		SLOW.kill(L.e, true)
		return
	end
	if not L.e then return end
	L.try = 0
	nat(N.SET_VISIBLE, L.e, true)
	SLOW.gar_call("0xE2618458F20896D4", "h,i32,b->", L.e, 255, false)
	pcall(vise.native.call, "ENTITY::SET_ENTITY_AS_MISSION_ENTITY", "h,b,b->", L.e, true, true)
	-- Everybody keeps the game's own reactions (greeting, provoking, being bumped), also on a chair: npc_tick seats them again when needed.
	SLOW.gar_call("0x9268240B607556B2", "h,b->", L.e, false)
	SLOW.npc_act(n)
end
function SLOW.npc_near(ped, r: number, kind: string?): any
	local x, y, z = nat(N.GET_ENTITY_COORDS, ped, true)
	local best, bd = nil, r
	for _, n in SLOW.npc_load() do
		local d = dist(x, y, z, n.x, n.y, n.z)
		if d < bd and (not kind or n.kind == kind) then best, bd = n, d end
	end
	return best
end
function SLOW.npc_walk(n: any, L: any, dt: number): ()
	local route = n.route or {}
	if #route == 0 then return end
	if not L.i then L.i, L.wait, L.go = 1, 0.0, nil end
	local q = L.i > #route and n or route[L.i]
	local ex, ey, ez = nat(N.GET_ENTITY_COORDS, L.e, true)
	if type(ex) ~= "number" then return end
	if L.wait > 0 then L.wait -= dt return end
	if L.off then -- he is leaving what he did, the walk starts after it
		if Animation.acting(L.e) then return end
		L.off = nil
		L.go, L.sx, L.sy = 0.0, ex, ey
	end
	if not L.go then
		L.off = true
		Animation.act(L.e, { order = function(e: any)
			local ok, why = pcall(vise.native.call, "0x8705C177A43BB734", "h,v3,f32,h,b,u32,f32->", e, q.x, q.y, q.z, 1.0, string.rep("\0", 16), false, 0, -1.0)
			if not ok then log_("people: walking order failed: " .. tostring(why)) end
		end })
		return
	end
	L.go += dt
	local there = math.sqrt((ex - q.x) ^ 2 + (ey - q.y) ^ 2) < 1.0
	if there or L.go > 45.0 or (L.go > 6.0 and L.go < 6.5 and math.sqrt((ex - L.sx) ^ 2 + (ey - L.sy) ^ 2) < 0.4) then
		LOGN.n = 0
		if L.said == nil or not there then L.said = true log_(string.format("people: %s %s point %d after %.0f s", SLOW.npc_name(n), there and "reached" or "did not get to", L.i, L.go)) end
		if not there and not L.told then L.told = true SLOW.say_dev("dev_no_way", SLOW.npc_name(n), L.i) end
		L.i, L.go, L.wait = L.i % (#route + 1) + 1, nil, there and 3.0 or 1.0
		if there and n.kind ~= "patrol" and n.kind ~= "guard" then
			L.wait = 5.0 + math.random() * 9.0
			local act = n.act or SLOW.NPC_TYPES[n.kind][3]
			-- his last steps first; at his own place he turns the way he stood
			if act ~= "still" then Animation.act(L.e, { settle = true, scenario = act, spot = q == n and { x = n.x, y = n.y, z = n.z, h = n.h } or nil }) end
		end
	end
end
SLOW.EYE = { t = 0.0, shot = 0.0, count = 0, dead = {}, seen_t = 0.0, away = 0.0 } :: any
SLOW.EYE_FREE = { public = true, stairs = true, outside = true }
SLOW.EYE_GUARD = { guard = true, patrol = true, swat = true }
-- The ped's own voice: PLAY_PED_AMBIENT_SPEECH_NATIVE with the request layout from the VISE doc ambient-speech-1.0.2.1.md.
-- Contexts heard in game (doc, section 3): taunt 0x7544FF0B, insult 0xA2BF3AD2. The ped needs an ambient voice; a ped
-- whose voice bank lacks the context stays silent, which the game does not report.
SLOW.VOICE = { taunt = 0x7544FF0B, insult = 0xA2BF3AD2 } :: any
function SLOW.speak(who: any, context: number): any
	if CFG.ped_voices == false then return nil end
	local L = SLOW.NPC.live[who]
	if not L or not SLOW.npc_ok(L.e) then return nil end
	local req = buffer.create(0x48)
	buffer.writeu32(req, 0x10, context)
	buffer.writeu32(req, 0x14, 1)
	buffer.writei32(req, 0x18, -1)
	buffer.writeu32(req, 0x1C, 0xA7D938A5)
	buffer.writeu32(req, 0x24, 4)
	buffer.writeu32(req, 0x28, 2)
	buffer.writeu32(req, 0x40, 2)
	buffer.writeu32(req, 0x44, 0x00010101)
	local ok, res = pcall(vise.native.call, "0xD72BDB9D71FB0122", "h,buf->b", L.e, req)
	SLOW.VOICE.n = (SLOW.VOICE.n or 0) + 1
	if SLOW.VOICE.n <= 6 then LOGN.n = 0 log_(string.format("people: %s speaks (context 0x%08X): call %s, answer %s", SLOW.npc_name(who), context, tostring(ok), tostring(res))) end
	return ok and res == true
end
-- TALKING TO PEOPLE is left to the game (Greet / Provoke, its own answers, faces and gestures): no lines, subtitles or orders from the mod.
-- This only reads and logs, so a silent person can be explained: may he be talked to, has he a voice, did the game let him respond.
SLOW.TALK = { told = 0 } :: any
function SLOW.npc_talk(ped, x: number, y: number, z: number): ()
	local T, best, bd = SLOW.TALK, nil, 3.0
	if T.told >= 40 then return end
	for n, L in SLOW.NPC.live do
		if L.e and SLOW.npc_ok(L.e) then
			local ex, ey, ez = nat(N.GET_ENTITY_COORDS, L.e, true)
			if type(ex) == "number" and math.abs(ez - z) < 1.8 then
				local d = math.sqrt((ex - x) ^ 2 + (ey - y) ^ 2)
				if d < bd then best, bd = n, d end
			end
		end
	end
	if not best then return end
	local L = SLOW.NPC.live[best]
	if not L.asked then
		L.asked = true
		T.told += 1
		LOGN.n = 0
		log_(string.format("people: %s: the game lets her talk to him: %s, voice: %s, speech off: %s", SLOW.npc_name(best),
			tostring(SLOW.gar_call("0xFD2A24DE2B008690", "h->b", L.e)), -- _GET_IS_PED_ALLOWED_TO_INTERACT
			tostring(SLOW.gar_call("0xAB0564C417F0A05F", "h->u64", L.e)), -- GET_AMBIENT_VOICE_NAME_HASH, zero = no voice
			tostring(SLOW.gar_call("0x95D3C0006CD3D2F6", "h->b", L.e)))) -- IS_AMBIENT_SPEECH_DISABLED
	end
	local how = SLOW.gar_call("0x14C1554868ED714E", "h,h->b", L.e, ped) == true and "greeting" -- GET_IS_PED_RESPONDING_TO_POSITIVE_INTERACTION
		or SLOW.gar_call("0x1991F7DB3CDE4539", "h,h->b", L.e, ped) == true and "provocation" or nil -- ..._NEGATIVE_INTERACTION
	local line = how and tonumber(SLOW.gar_call("0x56C92433B5671DD7", "h->u32", L.e)) or 0 -- _GET_PLAYING_SPEECH_CONTEXT
	if how and (L.resp ~= how or (line ~= 0 and L.line ~= line)) then
		T.told += 1
		LOGN.n = 0
		log_(string.format("people: %s responds to her %s (game), says 0x%08X", SLOW.npc_name(best), how, line))
		L.line = line
	end
	L.resp = how
end
-- A warning is only the ped's own game voice (no subtitle): the harder line first when she was warned before.
function SLOW.eye_say(who: any, hard: boolean): ()
	local V = SLOW.VOICE
	if not SLOW.speak(who, hard and V.insult or V.taunt) then SLOW.speak(who, hard and V.taunt or V.insult) end
end
function SLOW.eye_reset(why: string): ()
	local E, P = SLOW.EYE, SLOW.NPC
	for _, n in SLOW.npc_load() do SLOW.npc_drop(n) end
	P.live, P.t = {}, 0
	E.alarm, E.who, E.count, E.dead, E.grace, E.seen_t, E.shot = nil, nil, 0, {}, nil, 0.0, 0.0
	E.call, E.last = nil, nil
	LOGN.n = 0
	log_("eyes: back to normal, " .. why)
end
function SLOW.eye_zone(x: number, y: number, z: number): (boolean, string)
	local r = SLOW.room_near(x, y, z)
	if r then return SLOW.EYE_FREE[r.kind] == true, r.kind end
	return z > 3.0 and z < 8.0, "no room"
end
-- Lets a seated guard go. He sits frozen in a looping clip (that is what holds him on the chair), so nothing the game wants him
-- to do can start until the clip has blended out and he is unfrozen. The chair stops colliding, or he would stay wedged in it.
function SLOW.npc_rise(n: any, L: any, why: string): boolean
	if not L.sit or not SLOW.npc_ok(L.e) then return false end
	L.sit, L.rise, L.up = nil, 0.9, true
	Animation.free(L.e)
	local c = n.chair
	if c and c.m then
		local seat = nat(N.CLOSEST_OBJ, c.x, c.y, c.z, 1.0, c.m, "0x0000000000000000", false)
		if seat ~= nil and vise.native.handle_valid(seat) then
			nat(N.FREEZE, seat, true)
			nat(N.SET_COLLISION, seat, false, false, false)
		end
	end
	nat(N.STOP_ANIM_TASK, L.e, L.dh, L.ch, 0.8)
	nat(N.FREEZE, L.e, false)
	LOGN.n = 0
	log_("people: " .. SLOW.npc_name(n) .. " gets up from the chair (" .. why .. ")")
	return true
end
function SLOW.eye_order(ped, n: any, L: any): ()
	if not SLOW.npc_ok(L.e) then return end
	local guard = SLOW.EYE_GUARD[n.kind] == true
	-- A guard still falling or on the floor after a punch is not ordered yet (the alarm loop asks again every 0.15 s):
	-- clearing his tasks mid-fall made him snap upright. Once he is up, the combat task replaces his old one smoothly.
	if guard and SLOW.gar_call("0xA7E3A4AAB81B1688", "h->b", L.e) == true then return end
	if guard and (L.rise or SLOW.npc_rise(n, L, "alarm")) then return end -- ordered as soon as he stands
	local calm = L.sit
	L.busy, L.sit, L.order_t = true, nil, 6.0
	Animation.free(L.e)
	if guard then
		nat(N.FREEZE, L.e, false)
		SLOW.gar_call("0x9268240B607556B2", "h,b->", L.e, false)
		if not L.gun then
			L.gun = true
			pcall(vise.native.call, "WEAPON::_GIVE_WEAPON_COLLECTION_TO_PED", "h,u32,u32->", L.e, 0xADBC0C67, 0x066532DD)
		end
		L.mode, L.lost, L.look, L.goal = "ready", 0.0, 0.0, nil -- what he does now is decided in eye_hunt, by what he can see
	else
		local cower = calm or math.random() < 0.35
		if not calm then nat(N.FREEZE, L.e, false) end
		Animation.act(L.e, { wait = 0.9, clip = calm and { L.dh, L.ch, 0.6 } or nil, order = function(e: any)
			if cower then pcall(vise.native.call, "TASK::TASK_COWER", "h,i32,h,i32->", e, -1, ped, 0)
			else pcall(vise.native.call, "TASK::TASK_FLEE_PED", "h,h,i32,u64->", e, ped, 0, "0x0000000000000000") end
		end })
	end
end
-- A guard after the alarm: the model of the responding officers at the other banks (lib/ZED_Core/ZED_DeathSquad.luau, pursuit).
--   sees her          -> handed to the game's own police AI ONCE (alert, keep task, combat). Never ordered again while engaged: repeating the
--                        order restarted the task, and the game's curious / search / engage states never ran.
--   sight lost        -> the game keeps searching on its own for guard_lost_seconds, then the pursuit is over
--   pursuit over      -> investigates where she was last seen or heard, then searches the area around it
--   stars cleared     -> after guard_calm_seconds back to his post; from then on he only attacks in restricted areas
-- A guard who has not seen her is never ordered to fight (that made them shoot at walls).
function SLOW.eye_go(L: any, x: number, y: number, z: number, pace: number): ()
	local ok, why = pcall(vise.native.call, "0x8705C177A43BB734", "h,v3,f32,h,b,u32,f32->", L.e, x, y, z, pace, string.rep("\0", 16), false, 0, -1.0)
	if not ok then log_("eyes: search order failed: " .. tostring(why)) end
end
function SLOW.eye_hunt(ped, n: any, L: any, x: number, y: number, z: number, ex: number, ey: number, ez: number, step: number, free: boolean): ()
	local E = SLOW.EYE
	L.look = (L.look or 0) - step
	if L.look > 0 then return end
	L.look = 0.3
	if SLOW.gar_call("0xA7E3A4AAB81B1688", "h->b", L.e) == true then return end -- falling or on the floor
	local calm = E.starred == true and (E.clear or 0) >= (tonumber(CFG.guard_calm_seconds) or 8.0)
	local dx, dy = x - ex, y - ey
	local d = math.sqrt(dx * dx + dy * dy)
	local sees = false
	if d < (tonumber(CFG.guard_sight_range) or 45.0) and math.abs(z - ez) < 4.0 and not (calm and free) then
		local h = tonumber(nat(N.GET_ENTITY_HEADING, L.e)) or 0.0
		if L.mode == "engaged" or d < 8.0 or (dx * -math.sin(h) + dy * math.cos(h)) / d > 0.0 then
			local ok, clear = pcall(vise.native.call, "ENTITY::HAS_ENTITY_CLEAR_LOS_TO_ENTITY", "h,h,b,b->b", L.e, ped, true, true)
			sees = ok and clear == true
		end
	end
	local name = SLOW.npc_name(n)
	if sees then
		E.last, L.lost = { x = x, y = y, z = z }, 0.0
		local hand = L.mode ~= "engaged"
		if not hand then
			-- only if the game itself dropped the fight for 5 s although he sees her
			local ok, on = pcall(vise.native.call, "PED::IS_PED_IN_COMBAT", "h,h->b", L.e, ped)
			L.idle = ok and on ~= true and (L.idle or 0) + 0.3 or 0.0
			hand = L.idle >= 5.0
		end
		if hand then
			pcall(vise.native.call, "PED::SET_PED_ALERTNESS", "h,i32->", L.e, 3)
			pcall(vise.native.call, "PED::SET_PED_KEEP_TASK", "h,b->", L.e, true)
			pcall(vise.native.call, "PED::SET_PED_MOVE_RATE_OVERRIDE", "h,f32->", L.e, 1.0)
			local ok, why = pcall(vise.native.call, "TASK::TASK_COMBAT_PED", "h,h,u32,i32,i32,i32->", L.e, ped, 0, 0, 0, 0)
			LOGN.n = 0
			log_(ok and string.format("eyes: %s sees her at %.0f m, the game's police AI takes over%s", name, d, L.mode == "engaged" and " again" or "") or "eyes: fighting order failed: " .. tostring(why))
			L.mode, L.idle, L.goal = "engaged", 0.0, nil
		end
		return
	end
	if L.mode == "engaged" then
		L.lost = (L.lost or 0) + 0.3
		if not calm and L.lost < (tonumber(CFG.guard_lost_seconds) or 12.0) then return end
		LOGN.n = 0
		log_("eyes: " .. name .. (calm and ": the stars are gone, pursuit over" or ": pursuit over, sight lost, he checks where she was last seen"))
		pcall(vise.native.call, "PED::SET_PED_KEEP_TASK", "h,b->", L.e, false)
		L.mode, L.goal = "hunt", nil
	end
	L.wait_t = (L.wait_t or 0) - 0.3
	if calm then
		if L.mode ~= "post" then
			L.mode, L.goal = "post", nil
			if dist(ex, ey, ez, n.x, n.y, n.z) > 2.0 then SLOW.eye_go(L, n.x, n.y, n.z, 1.0) end
		end
		return
	end
	local T, G = E.last, L.goal
	if not T then return end
	if not G or L.mode == "post" or (dist(G.x, G.y, G.z, T.x, T.y, T.z) > 3.0 and L.wait_t <= 0) then
		L.mode, L.goal, L.wait_t, L.way = "hunt", T, 2.0, 0.0
		SLOW.eye_go(L, T.x, T.y, T.z, 2.0)
		return
	end
	L.way = (L.way or 0) + 0.3
	if (L.mode == "hunt" and (dist(ex, ey, ez, T.x, T.y, T.z) < 3.0 or L.way > 25.0)) or (L.mode == "search" and L.way > 24.0) then
		L.mode, L.way = "search", 0.0
		-- searching = the officers' foot patrol, in a smaller circle: around the last sighting, or around himself if he could not get there
		local near = dist(ex, ey, ez, T.x, T.y, T.z) < 12.0
		pcall(vise.native.call, "TASK::TASK_WANDER_IN_AREA", "h,v3,f32,f32,f32,b->", L.e, near and T.x or ex, near and T.y or ey, near and T.z or ez, 12.0, 2.0, 10.0, false)
	end
end
-- The game's own robbery-site alarm (siren, bank lockdown) for the Big One, once per run, unless the alarm was cut at the
-- security PC. Same native the eight banks use (_TRIGGER_ROBBERY_SITE_ALARM, u32 site id from the nearest robbery site).
function SLOW.native_alarm(): ()
	local C = SLOW.cards
	if C.native_alarm then return end
	local site = nat({ "0x9CC1940246AC4957", "v3,f32,b,b->u32" }, -966.0, -1242.0, 0.0, 120.0, false, false)
	LOGN.n = 0
	if type(site) == "number" and site > 0 and site < 4294967295 then
		C.native_alarm = true
		nat({ "0x458EBEB961382E0A", "u32->" }, site)
		log_("Big One: the game's own bank alarm triggered, site " .. tostring(site))
	else
		log_("Big One: no robbery site found for the game's own alarm (" .. tostring(site) .. ")")
	end
end
function SLOW.eye_alarm(ped, why: string, line: string, who: any): ()
	local E, P = SLOW.EYE, SLOW.NPC
	DeathSquad.big_alarm(why) -- every alarm, also the second one and also with the alarm box cut
	if E.alarm then return end
	E.alarm, E.who = why, nil
	local lx, ly, lz = nat(N.GET_ENTITY_COORDS, ped, true)
	E.starred, E.clear = nil, 0.0
	E.last = type(lx) == "number" and type(ly) == "number" and type(lz) == "number" and { x = lx, y = ly, z = lz } or nil -- the alarm tells where
	local cut = SLOW.cards.alarm_cut == true
	LOGN.n = 0
	log_(string.format("eyes: ALARM, %s, noticed by %s, alarm cut: %s, highest stars allowed: %s", why, who and SLOW.npc_name(who) or "?", tostring(cut), tostring(nat(N.GET_MAX_WANTED))))
	Notice.show("trouble") -- the game's own notice, the same as at the small banks; the reason stands in the log above
	if not cut then SLOW.native_alarm() end
	if not cut then
		local w = nat(N.GET_WANTED, ped)
		if type(w) ~= "number" or w < CFG.wanted_on_alarm then nat(N.SET_WANTED, ped, CFG.wanted_on_alarm) end
	end
	for n, L in P.live do if not E.dead[n] then SLOW.eye_order(ped, n, L) end end
end
function SLOW.eye_may(n: any, d: number): boolean
	if not SLOW.NPC.react then return true end
	if SLOW.EYE.alarm then return SLOW.EYE_GUARD[n.kind] == true and d > 12.0 end
	return n.kind ~= "swat"
end
function SLOW.eye_back(): ()
	local E = SLOW.EYE
	local n = E.who
	E.who, E.grace, E.seen_t, E.away = nil, nil, 0.0, 0.0
	local L = n and SLOW.NPC.live[n]
	if L and not E.dead[n] then
		L.busy, L.go, L.off = nil, nil, nil
		if not (SLOW.NPC.walk and n.route and #n.route > 0) and not n.chair and SLOW.npc_ok(L.e) then SLOW.npc_back(n, L) end
		if L.up and SLOW.npc_ok(L.e) then -- he got up for her: keep watch next to the chair in the game's own guard stance
			Animation.act(L.e, { settle = true, scenario = "stand_guard_unarmed" })
		end
	end
end
SLOW.EYE_TIME = { gun = 3.5, body = 3.5, noise = 2.5, hurt = 2.0 } :: any
SLOW.EYE_STUN = {} :: any
for _, w in { "weapon_stungun", "weapon_stungun_mp", "weapon_stungun_01", "weapon_taser", "weapon_pistol_stungun", "weapon_stun_gun" } do SLOW.EYE_STUN[vise.joaat(w)] = true end
function SLOW.eye_quiet(ped): boolean
	local w = nat(N.GET_SELECTED_WEAPON, ped)
	local sil = SLOW.gar_call("0x272EFAD142263DCA", "h->b", ped) == true
	local quiet = sil or SLOW.EYE_STUN[w] == true
	if SLOW.EYE.said ~= w then
		SLOW.EYE.said = w
		log_(string.format("eyes: she shoots, weapon 0x%08X, silenced: %s, counts as %s", tonumber(w) or 0, tostring(sil), quiet and "quiet" or "loud"))
	end
	return quiet
end
-- The next four are adapted from Bank Heist Mod v1.1.5 by SIEMIPIER.
-- one is stopped and somebody else is about to call as well: tell her
function SLOW.eye_more(n: any, L: any): ()
	local E = SLOW.EYE
	if E.alarm or not L.fear then return end
	for k, o in SLOW.NPC.live do
		if k ~= n and o.fear and not o.out and not E.dead[k] and SLOW.npc_ok(o.e) then
			Notice.show("stop_them_too")
			return
		end
	end
end
-- on the floor through her but not dead: he does not call anybody. Incapacitated or ragdoll. (IS_PED_IN_WRITHE, 0xD91829BF21492ADE, crashes inside the game, see ZED_Evacuation.luau.)
SLOW.DOWN = { "0x2BFDD4D201674F42", "0xA7E3A4AAB81B1688" }
function SLOW.eye_down(ped, L: any): boolean
	if not L.hit then
		L.hit = SLOW.gar_call("0xEEBC537984918413", "h,h,b,b->b", L.e, ped, true, true) == true or nil
		if not L.hit then return false end
	end
	for _, hash in ipairs(SLOW.DOWN) do
		if SLOW.gar_call(hash, "h->b", L.e) == true then return true end
	end
	return false
end
function SLOW.eye_dirty(): boolean
	local E = SLOW.EYE
	return E.alarm ~= nil or E.count > 0 or next(E.dead) ~= nil or E.call ~= nil
end
-- she died, or is suddenly somewhere else: the people of the bank start over, nobody shoots on sight when she comes back
SLOW.EYE_LAST = {} :: any
function SLOW.eye_fell(ped, x: number, y: number): ()
	local F = SLOW.EYE_LAST
	local far = F.x and (x - F.x) ^ 2 + (y - F.y) ^ 2 > 3600
	F.x, F.y = x, y
	if not F.down and not SLOW.eye_dirty() then return end
	local ok, dead = pcall(vise.native.call, "ENTITY::IS_ENTITY_DEAD", "h->b", ped)
	if ok and dead == true then F.down = true return end
	if F.down or far then
		SLOW.eye_reset(F.down and "she is back on her feet" or "she is somewhere else now")
		F.down = nil
	end
end
-- She walks into a part of the bank where she may not be: two notices of the game, the second one when the first has faded out. Again after ten seconds
-- outside; the second one only once per visit. Nothing while she is wanted or the alarm is on: she knows by then.
SLOW.SIGN = { inside = false, out = 99.0, wait = nil, told = false } :: any
SLOW.SIGN_GAP = 1.0
function SLOW.eye_sign(free: boolean, loud: boolean, step: number): ()
	local G = SLOW.SIGN
	if free then
		G.out += step
		G.wait = nil -- she is out again before the second one came
		if G.out > 10.0 then G.inside = false end
		return
	end
	G.out = 0.0
	if loud then
		G.inside, G.wait = true, nil
	elseif not G.inside then
		G.inside = true
		G.wait = not G.told and (tonumber(Notice.LIST.restricted.seconds) or 5.0) + SLOW.SIGN_GAP or nil
		Notice.show("restricted")
	elseif G.wait then
		G.wait -= step
		if G.wait <= 0 then
			G.wait, G.told = nil, true
			Notice.show("restricted_witness")
		end
	end
end
function SLOW.eye_tick(ped, x: number, y: number, z: number, dt: number): ()
	local E, P = SLOW.EYE, SLOW.NPC
	if not P.react or not P.show then return end
	local first = SLOW.npc_load()[1]
	if not first then return end
	if dist(x, y, z, first.x, first.y, first.z) > CFG.leave_radius * 2 then
		if E.alarm or E.count > 0 or next(E.dead) ~= nil then SLOW.eye_reset("she left the bank") end
		SLOW.SIGN.inside, SLOW.SIGN.told, SLOW.SIGN.wait = false, false, nil
		return
	end
	if MAP.on or SLOW.npc_adj then return end
	if nat(N.SHOOTING, ped) == true then
		if E.shot <= 0 then E.quiet = SLOW.eye_quiet(ped) end
		E.shot = 0.6
	end
	E.t += dt
	if E.t < 0.15 then return end
	local step = E.t
	E.t = 0.0
	local shot, boom = E.shot > 0, E.boom
	E.shot, E.boom = math.max(0, E.shot - step), nil
	local gun = nat(N.GET_SELECTED_WEAPON, ped)
	local armed = type(gun) == "number" and gun ~= 0 and gun ~= 0xA2719263
	local free, kind = SLOW.eye_zone(x, y, z)
	local seen = nil
	local hot = (tonumber(nat(N.GET_WANTED, ped)) or 0) > 0 or SLOW.BANG.loud ~= nil
	if E.alarm then -- stars seen since the alarm, and for how long they are gone again
		if (tonumber(nat(N.GET_WANTED, ped)) or 0) > 0 then E.starred, E.clear = true, 0.0 else E.clear = (E.clear or 0) + step end
	end
	if not SLOW.REST.closed then SLOW.eye_sign(free, hot or E.alarm ~= nil, step) end
	local caller = E.call and P.live[E.call]
	if E.call and (not caller or E.dead[E.call] or not SLOW.npc_ok(caller.e)) then E.call = nil end
	for n, L in P.live do
		if not SLOW.npc_ok(L.e) or E.dead[n] then continue end
		local ex, ey, ez = nat(N.GET_ENTITY_COORDS, L.e, true)
		if type(ex) ~= "number" then continue end
		local ok, dead = pcall(vise.native.call, "ENTITY::IS_ENTITY_DEAD", "h->b", L.e)
		if ok and dead == true then
			E.dead[n] = { x = ex, y = ey, z = ez, e = L.e }
			L.busy, L.sit = true, nil
			Animation.free(L.e)
			LOGN.n = 0
			log_("eyes: " .. SLOW.npc_name(n) .. " is dead")
			if E.call == n then E.call = nil end
			for _, o in P.live do if o.fear and o.full and o.bad ~= "noise" then o.fear = o.full end end
			if E.who == n then E.who, E.grace, E.seen_t, E.away = nil, nil, 0.0, 0.0 end
			SLOW.eye_more(n, L)
			continue
		end
		if SLOW.gar_call("0x4BEC7117B045331C", "h,i32->b", L.e, 0) == true or SLOW.eye_down(ped, L) then
			if E.call == n then E.call = nil end
			if not L.out then
				L.out = true
				for _, o in P.live do if o.fear and o.full and o.bad ~= "noise" then o.fear = o.full end end
				SLOW.eye_more(n, L)
			end
			continue
		end
		L.out = nil
		if L.sit and hot and SLOW.EYE_GUARD[n.kind] then SLOW.npc_rise(n, L, "police or vault alarm") end
		if L.rise then
			L.rise -= step
			if L.rise <= 0 then
				L.rise = nil
				-- the clip should have blended out by now; if it did not, once more
				if nat(N.IS_PLAYING_ANIM, L.e, L.dh, L.ch, 3) == true then nat(N.CLEAR_TASKS_SOFT, L.e, false, false) end
				if not E.alarm then pcall(vise.native.call, "TASK::TASK_TURN_PED_TO_FACE_ENTITY", "h,h,i32,f32,f32,f32->", L.e, ped, 2000, 0.0, 0.0, 0.0) end
			end
		end
		if E.alarm then
			if not L.busy then SLOW.eye_order(ped, n, L)
			elseif SLOW.EYE_GUARD[n.kind] then
				if shot and not E.quiet then E.last = { x = x, y = y, z = z } end -- loud shots give her away
				if not L.mode then SLOW.eye_order(ped, n, L) else SLOW.eye_hunt(ped, n, L, x, y, z, ex, ey, ez, step, free) end
			end
			continue
		end
		local guard = SLOW.EYE_GUARD[n.kind] == true
		local h = tonumber(nat(N.GET_ENTITY_HEADING, L.e)) or 0.0
		local fx, fy = -math.sin(h), math.cos(h)
		local function sees(px: number, py: number, pz: number, far: number, what: any): boolean
			local dx, dy = px - ex, py - ey
			local d = math.sqrt(dx * dx + dy * dy)
			if d > far or math.abs(pz - ez) > 2.3 then return false end
			if d > 1.5 and (dx * fx + dy * fy) / d < 0.3 then return false end
			local okl, clear = pcall(vise.native.call, "ENTITY::HAS_ENTITY_CLEAR_LOS_TO_ENTITY", "h,h,b,b->b", L.e, what, true, true)
			return okl and clear == true
		end
		local bad, line = nil, nil
		local d = dist(x, y, z, ex, ey, ez)
		local heard = shot and (not E.quiet and d < 40.0 and math.abs(z - ez) < 6.0)
		if shot and E.quiet and d < 7.0 and math.abs(z - ez) < 2.3 then
			local okl, clear = pcall(vise.native.call, "ENTITY::HAS_ENTITY_CLEAR_LOS_TO_ENTITY", "h,h,b,b->b", L.e, ped, true, true)
			heard = okl and clear == true
		end
		if SLOW.gar_call("0xEEBC537984918413", "h,h,b,b->b", L.e, ped, true, true) == true then bad, line = "hurt", "Someone got hurt and called for help"
		elseif heard or (boom and d < 30.0) then bad, line = "noise", shot and "Shots were heard" or "The blast was heard"
		elseif d < 18.0 and sees(x, y, z, 18.0, ped) then
			if armed then bad, line = "gun", "Someone saw your gun"
			elseif not free and (guard or n.kind == "office") and (seen == nil or guard) then seen = n end
			if guard and not free and L.sit then SLOW.npc_rise(n, L, "sees her") end
		end
		if not bad then
			for _, b in E.dead do
				if SLOW.npc_ok(b.e) and sees(b.x, b.y, ez, 12.0, b.e) and math.abs(b.z - ez) < 2.3 then bad, line = "body", "A body was found" break end
			end
		end
		if bad then
			if not L.fear then
				L.fear = (SLOW.EYE_TIME[bad] or 2.0) + (guard and 0.0 or 1.0)
				L.full = L.fear
				LOGN.n = 0
				log_(string.format("eyes: %s noticed (%s), alarm in %.1f s if nobody stops him", SLOW.npc_name(n), bad, L.fear))
				if guard then SLOW.npc_rise(n, L, "noticed: " .. bad) end
				-- Standing guards are left alone here: the game's own security behaviour (scenario + its hit reactions) handles a punch.
				-- Clearing their tasks made a punched guard drop and snap straight back up.
				if not E.call then
					E.call = n
					SLOW.eye_say(n, bad == "gun")
					Notice.show("stop_them")
				end
			end
			if not L.busy and not guard then
				L.busy = true
				if not L.sit then Animation.act(L.e, { wait = 0.9, order = function(e: any) SLOW.gar_call("0x865806EF0D154CE6", "h,i32,h,i32,i32->", e, 4000, ped, 0, 0) end }) end
			end
			L.bad, L.line = bad, line
		end
		if L.fear and L.bad == "noise" then L.fear -= step
		elseif L.fear then
			if not E.call then
				E.call = n
				L.fear = L.full
				log_(string.format("eyes: %s calls it in now, %.1f s", SLOW.npc_name(n), L.fear))
			end
			if E.call == n then L.fear -= step end
		end
		if L.fear and L.fear <= 0 then SLOW.eye_alarm(ped, L.bad, L.line, n) return end
	end
	if E.alarm or E.call then return end
	if not E.who then SLOW.npc_talk(ped, x, y, z) end
	if seen and not E.who then
		E.seen_t += step
		if E.seen_t < 0.45 then return end
		E.count += 1
		E.who, E.away = seen, 0.0
		local guard = SLOW.EYE_GUARD[seen.kind] == true
		E.grace = (({ 9.0, 7.0, 5.0 })[E.count] or 4.0) + (guard and 0.0 or 5.0)
		if SLOW.CODE.on or SLOW.WIRE.on or SLOW.MIR.on then E.grace = math.min(E.grace, 3.0) end
		local L = P.live[seen]
		if L then
			if not guard then
				L.busy, L.go, L.off = true, nil, nil
				if not L.sit then
					Animation.act(L.e, { wait = 1.5, order = function(e: any)
						pcall(vise.native.call, "TASK::TASK_TURN_PED_TO_FACE_ENTITY", "h,h,i32,f32,f32,f32->", e, ped, -1, 0.0, 0.0, 0.0)
					end })
				end
			end
		end
		SLOW.eye_say(seen, E.count > 1)
		SLOW.SIGN.wait = nil -- she finds out right now what the second notice says
		Notice.show("seen")
		LOGN.n = 0
		log_(string.format("eyes: %s warns her (%s), warning %d, %.1f s", SLOW.npc_name(seen), kind, E.count, E.grace))
	elseif E.who then
		if free then
			E.away += step
			if E.away > 2.0 then log_("eyes: she left in time") SLOW.eye_back() end
		elseif seen then
			E.away = 0.0
			E.grace -= step
			if E.grace <= 0 then SLOW.eye_alarm(ped, "trespassing in: " .. kind, "You did not leave", E.who) end
		else
			E.away += step * 0.25
			if E.away > 2.5 then log_("eyes: lost sight of her") SLOW.eye_back() end
		end
	else E.seen_t = math.max(0, E.seen_t - step) end
end
function SLOW.npc_tick(ped, x: number, y: number, z: number, dt: number): ()
	local P = SLOW.NPC
	local list = SLOW.npc_load()
	if MAP.on and MAP.page == "npc" or SLOW.npc_adj then
		local n = SLOW.npc_adj and SLOW.npc_adj.n or SLOW.npc_near(ped, 6.0)
		if n then SLOW.gar_call("0xF206D80B2D261FB3", "v3,i32,i32,i32,f32,f32->", n.x, n.y, n.z + 1.15, 90, 190, 255, 1.2, 3.0) end
		local w = P.cur
		if w and w.route then
			for _, q in w.route do SLOW.gar_call("0xF206D80B2D261FB3", "v3,i32,i32,i32,f32,f32->", q.x, q.y, q.z - 0.7, 255, 190, 60, 1.0, 1.6) end
		end
	end
	if not P.show then return end
	if SLOW.REST.closed then
		for n in table.clone(P.live) do SLOW.npc_drop(n) end
		return
	end
	if P.walk then
		for n, L in P.live do if n.route and #n.route > 0 and not n.chair and not L.busy and SLOW.npc_ok(L.e) and SLOW.npc_adj == nil then SLOW.npc_walk(n, L, dt) end end
	end
	P.t -= 1
	if P.t > 0 or SLOW.npc_adj then return end
	-- Re-check every 3 frames (was 20): each pass spawns one person, so 20 frames made a 20-person bank take ~7 s to fill.
	P.t = 3
	local rank, order = {}, {}
	for _, n in list do order[#order + 1] = { n = n, d = math.sqrt((x - n.x) ^ 2 + (y - n.y) ^ 2) + 3.0 * math.abs(z - (n.chair and n.chair.z + 1.0 or n.z)) } end
	table.sort(order, function(a, b) return a.d < b.d end)
	for i, o in order do rank[o.n] = i end
	local okr, room = pcall(vise.native.call, "0x356EA71DCEC88712", "->i32")
	local full = okr and type(room) == "number" and room > 0 and room < 12
	if okr and room ~= P.room and (P.room == nil or full ~= P.full) then LOGN.n = 0 log_("people: free places in the game: " .. tostring(room)) end
	P.room, P.full = room, full
	for _, o in order do
		local n = o.n
		local d, L = dist(x, y, z, n.x, n.y, n.z), P.live[n]
		if L and L.e and not SLOW.npc_ok(L.e) then L.e, L.i, L.go, L.off = nil, nil, nil, nil end
		if L and L.sit and L.e and nat(N.IS_PLAYING_ANIM, L.e, L.dh, L.ch, 3) ~= true and (L.again or 0) < 20 then
			L.again = (L.again or 0) + 1
			SLOW.npc_sit_again(n, L)
		end
		if d > 65.0 or rank[n] > 46 then
			if L then SLOW.npc_drop(n) end
		elseif d < 45.0 and rank[n] <= 40 and not full and not (L and L.e) and not SLOW.EYE.dead[n] and SLOW.eye_may(n, d) and (L == nil or L.try < 3) and (math.abs(z - n.z) > 1.8 or math.sqrt((x - n.x) ^ 2 + (y - n.y) ^ 2) > (n.chair and 0.5 or 1.1)) then
			SLOW.npc_spawn(ped, n)
			return
		end
	end
end
end
