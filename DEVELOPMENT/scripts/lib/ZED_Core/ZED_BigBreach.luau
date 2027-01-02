--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]]
-- ============================================================================
-- ZED_Bank BIG ONE: BREACH - the breaching charge: Yasmani sells it, placing it on the vault door, the countdown, the blast, the loud part after it.
--   SLOW.bang_tick(...)  every tick        SLOW.bang_draw(...)  the countdown        SLOW.breach_ready() / breach_take()  getting the charge
-- Adapted (changed) from Bank Heist Mod v1.1.0 by SIEMIPIER (https://github.com/SIEMIPIER/Bank-Heist-Mod). GTA VI + VISE only, see AI_MODDING_CONTEXT.md.
-- A part of the big bank: only ZED_BigBank.luau loads it, with E = what it hands over. SLOW, CFG and N are the Big One's OWN
-- tables (settings: big_one in ZED_Settings.luau), not the ones of the eight small banks. Everything here hangs on SLOW, so the parts
-- call each other through it: SLOW.door_name(id), SLOW.cards.have, ...
-- ============================================================================
return function(E: any): ()
local Core = require("ZED_Core/ZED_Core")
local LOGS = Core.LOGS -- ZED_Logs.luau is there
local Props = require("ZED_Core/ZED_Props") -- every object of the mod: made, moved and deleted only there
local Notice = require("ZED_Core/ZED_Notice")
local Prompts = require("ZED_Core/ZED_Prompts")
local Hud = require("ZED_Core/ZED_Hud")
local NPC = require("ZED_Core/ZED_NPC") -- customers, staff, guards, witnesses
local ACQ = E.ACQ
local CFG = E.CFG
local KIT = E.KIT
local LOGN = E.LOGN
local MAP = E.MAP
local N = E.N
local S = E.S
local SLOW = E.SLOW
local TR = E.TR
local WP = E.WP
local YAS = E.YAS
local anim_once = E.anim_once
local dist = E.dist
local log_ = E.log_
local nat = E.nat
local notice = E.notice
local player = E.player
local save_kit = E.save_kit
local world_prompt = E.world_prompt
local wp_drop = E.wp_drop

SLOW.BANG = { id = "0x2CBB0CADF6E3B17B", key = Props.KEY.charge, own = Props.KEY.charge_own, game = Props.KEY.charge, secs = 10.0, chk = 0 } :: any
function SLOW.breach_ready(quiet: boolean?): ()
	local K = KIT :: any
	K.big, K.soon = true, false
	if not K.gift then K.gift, K.order = true, (K.order or 0) + 1 end
	save_kit()
	YAS.packs = nil
	if not quiet then SLOW.yas_after() end
	if LOGS then log_("breach: Yasmani sells the breaching charge now" .. (if quiet then " (she came before his message)" else "")) end
end
function SLOW.breach_soon(way: string?): () -- way = how she did it: "loud" or "banks", for his words
	local K = KIT :: any
	if K.big or K.soon or not KIT.drill then
		if LOGS then log_("breach: no second message now (" .. (K.big and "he already sells the charge" or K.soon and "it is on its way" or "she has no drill") .. ")") end
		return
	end
	K.soon, K.way = true, way
	save_kit()
	if LOGS then log_("breach: mission 1 done and saved (" .. tostring(way) .. "), Renzu writes when she has no stars any more") end
end
local WAIT = 3.0 -- so many seconds without a star, then he writes
SLOW.soon_t, SLOW.soon_n = WAIT, 0.0
function SLOW.breach_wait(dt: number): ()
	local K = KIT :: any
	if not K.soon or K.big then return end
	SLOW.soon_n += dt
	if SLOW.soon_n < 1.0 then return end
	local ped = player()
	-- his message waits until she has left the bank and has lost ALL her stars (as wished, 2026-12-31); a new star starts the wait over
	if not ped or tonumber(nat(N.GET_WANTED, ped)) ~= 0 then
		SLOW.soon_t = WAIT
	elseif Core.S.mode == "idle" and next(Core.S.robbed) == nil then
		SLOW.soon_t -= SLOW.soon_n
	end
	SLOW.soon_n = 0.0
	if SLOW.soon_t <= 0 then
		SLOW.soon_t = WAIT
		K.soon = false
		SLOW.breach_ready()
	end
end
function SLOW.breach_take(): ()
	local K = KIT :: any
	SLOW.breach_n = math.max(1, K.order or 0)
	K.breach, K.order = (K.breach or 0) + (K.order or 0), 0
	save_kit()
	if LOGS then log_("breach: charge taken from his counter, she has " .. K.breach) end
	if YAS.at_counter then YAS.pick = true else SLOW.breach_taken() end
end
function SLOW.breach_taken(): ()
	Hud.item(string.format(Hud.TEXT.breach_added, SLOW.breach_n or 1))
end
SLOW.PH = { msg = { 0x7F8BA80D, 0x86F5101F } } :: any
function SLOW.yas_chat(n: number, words: string): boolean
	local h = SLOW.PH.msg[n]
	local ok, set = pcall(vise.native.call, "VISE::_SET_TEXT_LABEL", "u32,str->b", h, TR.t(words))
	if not (ok and set == true) then if LOGS then log_("phone: his words cannot be put on the message") end return false end
	local okg, had = pcall(vise.storage.get, "phone_chat")
	had = okg and type(had) == "table" and had or {}
	if had["m" .. n] then return true end
	local oka, added = pcall(vise.native.call, "VISE::_ADD_TEXT_MESSAGE", "u32->b", h)
	if LOGS then log_(string.format("phone: message %d into his chat: %s", n, tostring(oka and added))) end
	if oka and added == true then
		had["m" .. n] = true
		pcall(vise.storage.set, "phone_chat", had)
		return true
	end
	pcall(vise.native.call, "VISE::_CLEAR_TEXT_LABEL", "u32->b", h)
	return false
end
function SLOW.phone_words(): ()
	local ok, had = pcall(vise.storage.get, "phone_chat")
	if not ok or type(had) ~= "table" then return end
	for n, w in { CFG.yasmani_words, SLOW.BIG_WORDS } do
		if had["m" .. n] then pcall(vise.native.call, "VISE::_SET_TEXT_LABEL", "u32,str->b", SLOW.PH.msg[n], TR.t(w)) end
	end
end
-- his message after mission 1 (yasmani_loud, yasmani_banks in ZED_Settings.luau): his picture and one bubble, text after text
local TEXTS = {
	loud = { "I heard you love going loud", "I've got something bigger you might like", "Come to my spot, I'll hand it over to you" },
	banks = { "I know you are the one hitting those banks", "Come to my spot", "I have something better for you" },
}
local function his_texts(): { string }
	local way = (KIT :: any).way == "banks" and "banks" or "loud"
	local own, out = (Core.CFG :: any)["yasmani_" .. way], {}
	for _, text in ipairs(type(own) == "table" and #own > 0 and own or TEXTS[way]) do if type(text) == "string" and text ~= "" then out[#out + 1] = TR.t(text) end end
	return #out > 0 and out or TEXTS[way]
end
SLOW.BIG_WORDS = table.concat(his_texts(), ". ") .. "." -- the same in one piece, for his chat in the phone (phone_real_chat)
function SLOW.yas_after(): ()
	SLOW.BIG_WORDS = table.concat(his_texts(), ". ") .. "."
	local okc, chat = pcall(vise.storage.get, "phone_real_chat")
	if okc and chat == true then SLOW.yas_chat(2, SLOW.BIG_WORDS) end
	Hud.yasmani(his_texts())
end
function SLOW.bang_ratio(): number
	return math.abs(tonumber(nat(N.DOOR_GET_RATIO, SLOW.BANG.id)) or 0)
end
function SLOW.bang_look(): any
	local V = SLOW.BANG
	if not V.look then
		local ok, d = pcall(vise.storage.get, "heist_charge")
		V.look = ok and type(d) == "table" and { v = 2, own = d.own == true, back = d.v == 2 and d.back == true, down = d.v == 2 and d.down == true, up = d.v == 2 and d.up == true } or { v = 2, own = false, back = false, down = false, up = false }
	end
	V.key = V.look.own and V.own or V.game
	return V.look
end
function SLOW.bang_pose(e: any, p: any): string
	local V = SLOW.BANG
	local K = SLOW.bang_look()
	local out = (p.h + math.pi) % (2 * math.pi)
	if K.own then
		nat(N.SET_COORDS, e, p.x, p.y, p.z, false, false, false, 0.0)
		nat(N.SET_ENTITY_HEADING, e, out)
		return "our own"
	end
	return SLOW.flat_pose(e, V.key, p, out, K.up == K.back, K.down, K.up)
end
-- ONLY THE TIMER SETS IT OFF (reported by the user: a shot at it made it explode). The game's charge is an explosive of its own. So nothing may hurt it: no
-- damage, proof against everything, no breaking, and shots go through it. Said again while it ticks, the game can put its own back.
function SLOW.bang_safe(e: any): ()
	if not e or not vise.native.handle_valid(e) or nat(N.ENTITY_EXISTS, e) ~= true then return end
	for _, c in {
		{ "0x46F179E0F2F92ADD", "h,b->", false }, -- ENTITY::SET_ENTITY_CAN_BE_DAMAGED
		{ "0x3BD903475A3C78C9", "h,b->", true }, -- ENTITY::SET_ENTITY_INVINCIBLE
		{ "0xDE3E9304FE45C512", "h,b->", true }, -- PHYSICS::SET_DISABLE_FRAG_DAMAGE
		{ "0x9DF182A4A313E57B", "h,b->", true }, -- PHYSICS::SET_DISABLE_BREAKING
	} do pcall(vise.native.call, c[1], c[2], e, c[3]) end
	pcall(vise.native.call, "0x9076F4470511F663", "h,u32,b->", e, 0xFF, false) -- ENTITY::SET_ENTITY_PROOFS: bullets, fire, blasts ...
	Props.hold(e, true)
	Props.solid(e, false)
end
function SLOW.bang_find(ped, p: any): any
	local old = SLOW.BANG.old
	for _, o in SLOW.scan_near(ped, p.x, p.y, p.z, 0.8, true) do
		if Props.is(o.m, SLOW.BANG.key) and (SLOW.MINE[o.e] or old and not old[o.e] and Props.made(o.e)) then
			SLOW.MINE[o.e] = true
			return o.e
		end
	end
	return nil
end
function SLOW.bang_remove(ped): ()
	local V = SLOW.BANG
	local e = V.ent
	if not (e and vise.native.handle_valid(e) and nat(N.ENTITY_EXISTS, e) == true) then e = V.at and SLOW.bang_find(ped, V.at) or nil end
	SLOW.kill(e)
	V.ent, V.old = nil, nil
end
function SLOW.bang_spot(ped, m: any): any
	local h = m.h or 0.0
	local fx, fy, up = -math.sin(h), math.cos(h), 0.25
	local function probe(side: number): any
		local ax, ay = m.x + fy * side, m.y - fx * side
		local _, hp = SLOW.ray(ped, ax, ay, m.z + up, ax + fx * 2.5, ay + fy * 2.5, m.z + up)
		return hp
	end
	local a, l, r = probe(0), probe(-0.12), probe(0.12)
	local p = { x = m.x + fx * 0.7, y = m.y + fy * 0.7, z = m.z + up, h = h, hit = a ~= nil }
	if a then p.x, p.y = a.x, a.y end
	if l and r then
		local flat = math.atan2(r.y - l.y, r.x - l.x)
		local off = (flat - h + math.pi) % (2 * math.pi) - math.pi
		if math.abs(off) < 0.5 then p.h = flat end
	end
	return p
end
-- WHERE ON THE DOOR. One ray straight ahead met the big wheel in the middle: the charge hung in the air in front of it (picture of the user, build .196; the log
-- told its face 16 degrees off, a round thing). So the door is felt once with rays, to both sides and a little up and down, and the charge goes on the flat plate behind the
-- wheel, as near to the middle as there is one. Only the vault door itself counts. May wait; done once, the closed door does not move.
SLOW.BANG_DOOR = "0x35B017BFD2270403"
function SLOW.bang_plate(ped, m: any): any
	local h = m.h or 0.0
	local fx, fy = -math.sin(h), math.cos(h)
	local function depth(s: number, up: number): number?
		local ax, ay, az = m.x + fy * s, m.y - fx * s, m.z + up
		local e, hp = SLOW.ray(ped, ax, ay, az, ax + fx * 1.8, ay + fy * 1.8, az)
		if not e or not hp or SLOW.model_of(e) ~= SLOW.BANG_DOOR then return nil end
		return (hp.x - ax) * fx + (hp.y - ay) * fy
	end
	local flats, row, deep = {}, {}, -9.0
	for _, up in { 0.25, 0.45, 0.05 } do
		for i = -6, 6 do
			local s = i * 0.12
			local d = depth(s, up)
			if up == 0.25 then row[#row + 1] = d and string.format("%.2f", d) or "-" end
			if d then
				local lo, hi, all = d, d, true
				for _, o in { { -0.08, 0.0 }, { 0.08, 0.0 }, { 0.0, -0.08 }, { 0.0, 0.08 } } do
					local q = depth(s + o[1], up + o[2])
					if not q then all = false break end
					lo, hi = math.min(lo, q), math.max(hi, q)
				end
				if all and hi - lo < 0.03 then
					flats[#flats + 1] = { s = s, up = up, d = d }
					deep = math.max(deep, d)
				end
			end
			vise.wait(0)
		end
	end
	local best = nil
	for _, p in flats do
		p.far = math.abs(p.s) + math.abs(p.up - 0.25) * 0.8
		if p.d > deep - 0.05 and (not best or p.far < best.far) then best = p end
	end
	LOGN.n = 0
	if LOGS then log_(string.format("breach: the door felt from left to right (metres): %s; %d flat places, %s", table.concat(row, " "), #flats,
		best and string.format("the charge goes %.2f m to the right, %.2f m up, %.2f m ahead", best.s, best.up, best.d) or "none: the middle is used")) end
	if not best then return nil end
	return { x = m.x + fy * best.s + fx * best.d, y = m.y - fx * best.s + fy * best.d, z = m.z + best.up, h = h, s = best.s, hit = true }
end
function SLOW.bang_alpha(a: number): ()
	if SLOW.BANG.ent then SLOW.gar_call("0xE2618458F20896D4", "h,i32,b->", SLOW.BANG.ent, a, false) end
end
function SLOW.bang_ghost(ped, m: any): ()
	local V = SLOW.BANG
	V.tries = (V.tries or 0) + 1
	if V.plate == nil then V.plate = SLOW.bang_plate(ped, m) or false end
	local p = V.plate or SLOW.bang_spot(ped, m)
	V.at = p
	SLOW.bang_look()
	local how = ""
	Props.want(V.key)
	for _ = 1, 90 do
		if Props.loaded(V.key) then break end
		vise.wait(0)
	end
	V.loaded = Props.loaded(V.key)
	if V.loaded then
		V.ent = SLOW.bang_find(ped, p)
		if not V.ent then
			V.old = V.old or SLOW.seen_near(ped, p.x, p.y, p.z, 2.0)
			Props.make(V.key, p.x, p.y, p.z)
			for _ = 1, 30 do
				vise.wait(0)
				V.ent = SLOW.bang_find(ped, p)
				if V.ent then break end
			end
		end
	end
	if V.ent then
		SLOW.bang_safe(V.ent)
		how = SLOW.bang_pose(V.ent, p)
		SLOW.bang_safe(V.ent)
		SLOW.bang_alpha(110)
	end
	LOGN.n = 0
	if LOGS then log_(string.format("breach: door face %s at %.2f, %.2f, %.2f, heading %.2f, preview %s (%s)", p.hit and "found" or "not found", p.x, p.y, p.z, p.h,
		V.ent and "there" or V.loaded and "did not spawn" or "not loaded", how)) end
	if not V.loaded and not V.told then
		V.told = true
		SLOW.say_dev(not V.look.own and "dev_charge_game" or "dev_charge_own")
	end
end
function SLOW.bang_place(ped, m: any): ()
	local V, K = SLOW.BANG, KIT :: any
	V.busy, V.busy_t = true, 0.0
	wp_drop("card")
	-- she stands in front of the place where it goes
	local s = V.at and V.at.s or 0.0
	local h = m.h or 0.0
	local stand = { x = m.x + math.cos(h) * s, y = m.y + math.sin(h) * s, z = m.z, h = h }
	nat(N.REQ_ANIM_DICT, vise.joaat("gameplay@interaction_prop@ambient@button_press_clerk_shutter@direct")) -- it comes while she walks: no pause before the clip
	SLOW.place(ped, stand, nil, function()
		V.at = V.at or V.plate or SLOW.bang_spot(ped, m)
		-- the whole clip, to its end: the weapon is still holstered, it comes back after the scene
		pcall(anim_once, ped, "gameplay@interaction_prop@ambient@button_press_clerk_shutter@direct", "base", 0.4, function() SLOW.bang_alpha(255) end, false)
		K.breach = math.max(0, (K.breach or 0) - 1)
		save_kit()
		V.t, V.busy, V.safe_t = V.secs, nil, 0.0
		SLOW.bang_safe(V.ent)
		LOGN.n = 0
		local who = LOGS and NPC.hero(ped)
		if LOGS then log_("breach: charge armed by " .. tostring(who) .. ", model " .. (V.ent and "there" or "missing")) end
		Notice.show("charge_armed")
		SLOW.place_end()
	end, function() V.busy = nil end)
end
function SLOW.bang_blow(ped): ()
	local V, C = SLOW.BANG, SLOW.cards
	local p = V.at
	V.t, V.blown, V.opening, V.dir, V.tries = nil, true, 600, 1.0, 0
	SLOW.bang_remove(ped)
	NPC.EYE.boom = true
	local ok, why = pcall(vise.native.call, "0x6256DACF8290A709", "v3,i32,f32,b,b,f32->", p.x + math.sin(p.h) * 0.1, p.y - math.cos(p.h) * 0.1, p.z, 58, 1.0, true, false, 1.0)
	LOGN.n = 0
	if LOGS then log_("breach: explosion " .. (ok and "called" or "failed: " .. tostring(why))) end
	NPC.bank_alarm(true) -- with every blast at the vault, whether it has rung before or not (wished by the user, build .265)
	if C.alarm_cut and CFG.big_cut_keeps_quiet == true then
		Notice.show("big_vault_silent")
	else
		SLOW.call_police(ped, CFG.wanted_on_alarm)
		V.loud, V.loud_t, V.loud_n = 12.0, 1.0, 0
	end
end
function SLOW.bang_shut(ped): ()
	local V = SLOW.BANG
	SLOW.bang_remove(ped)
	V.t, V.blown, V.opening, V.tries, V.loud = nil, nil, nil, 0, nil
	nat(N.DOOR_SET_RATIO, V.id, 0.0, false, 2)
	V.shutting = 180
	SLOW.song_stop()
end
function SLOW.bang_loud(ped, dt: number): ()
	local V = SLOW.BANG
	V.loud -= dt
	V.loud_t -= dt
	if V.loud_t > 0 then return end
	V.loud_t = 1.0
	local cap, w = tonumber(nat(N.GET_MAX_WANTED)), tonumber(nat(N.GET_WANTED, ped)) or 0
	LOGN.n = 0
	if LOGS then log_(string.format("breach: police check: stars %d, highest allowed %s, score %s, asked again %d times", w, tostring(cap), tostring(nat(N.WANTED_SCORE, ped)), V.loud_n)) end
	if cap == 0 then
		V.loud = nil
		SLOW.say_dev("dev_no_stars")
	elseif w < CFG.wanted_on_alarm then
		V.loud_n += 1
		SLOW.call_police(ped, CFG.wanted_on_alarm)
	end
	if V.loud and V.loud <= 0 then V.loud = nil end
end
-- ONLY THE BREACHING CHARGE OPENS IT (reported by the user, build .307: a C4 did). The game's own lock on this door gives way to any blast. So twice a second it gets the lock that does not (0x1FC3 -> 1, see
-- SLOW.door_shut), and if it has moved all the same it is shut again. What the game had is given back once she is away.
function SLOW.bang_unseal(): () -- also when the bank is closed or the script ends: a story mission may need the door
	local V = SLOW.BANG
	if V.had then nat(N.DOOR_FLAGS, V.id, true, 0x1FC3, V.had, 0) end
	V.had = nil
end
function SLOW.bang_seal(x: number, y: number, z: number): ()
	local V, m = SLOW.BANG, SLOW.cards.charge
	if not m or MAP.on then return end
	V.seal_n = (V.seal_n or 0) + 1
	if V.seal_n % 30 ~= 1 then return end
	if dist(x, y, z, m.x, m.y, m.z) > 60.0 then
		SLOW.bang_unseal()
		return
	end
	if not V.had then
		local ok, found, flags = pcall(vise.native.call, "VISE::_DOOR_GET_INFO", "u64->b,u32,f32,f32", V.id)
		if not ok or found ~= true or type(flags) ~= "number" then return end -- not loaded yet
		V.had = bit32.band(flags, 0x1FC3)
		LOGN.n = 0
		if LOGS then log_(string.format("breach: the vault door had the flags 0x%08X, only the breaching charge opens it now", flags)) end
	end
	local open = SLOW.bang_ratio() > 0.04
	nat(N.DOOR_LOCK_STATE, V.id, 1)
	nat(N.DOOR_FLAGS, V.id, true, open and 0x381FC3 or 0x1FC3, 1, 0) -- 0x380000: what a door that was broken open keeps
	if open then
		nat(N.DOOR_SET_RATIO, V.id, 0.0, false, 2)
		LOGN.n = 0
		if LOGS then log_("breach: the vault door gave way without a breaching charge, it is shut again") end
	end
end
function SLOW.bang_tick(ped, x: number, y: number, z: number, dt: number): ()
	local V = SLOW.BANG
	if V.loud then SLOW.bang_loud(ped, dt) end
	if V.t then
		V.t -= dt
		local p = V.at
		V.safe_t = (V.safe_t or 0.0) - dt
		if V.safe_t <= 0 then
			V.safe_t = 0.5
			SLOW.bang_safe(V.ent)
		end
		if math.sin(V.t * (V.t < 3 and 22 or 9)) > 0 then
			SLOW.gar_call("0xF206D80B2D261FB3", "v3,i32,i32,i32,f32,f32->", p.x + math.sin(p.h) * 0.25, p.y - math.cos(p.h) * 0.25, p.z, 255, 30, 20, 1.2, 5.0)
		end
		if V.t <= 0 then SLOW.bang_blow(ped) end
		return
	end
	if V.opening then
		V.opening -= 1
		if V.opening % 30 == 29 then
			nat(N.DOOR_LOCK_STATE, V.id, 0)
			nat(N.DOOR_FLAGS, V.id, true, 0x380001, 0, 0)
			nat(N.DOOR_SET_RATIO, V.id, V.dir, false, 2)
		end
		if V.opening == 420 and SLOW.bang_ratio() < 0.04 then V.dir = -1.0 if LOGS then log_("breach: did not move, trying the other way") end end
		if V.opening <= 0 then
			V.opening = nil
			LOGN.n = 0
			if LOGS then log_(string.format("breach: door ratio %.2f, locked %s", SLOW.bang_ratio(), tostring(nat(N.DOOR_IS_LOCKED, V.id)))) end
		end
		return
	end
	if V.shutting then
		V.shutting -= 1
		if V.shutting % 30 == 0 then nat(N.DOOR_SET_RATIO, V.id, 0.0, false, 2) end
		if V.shutting <= 0 then
			V.shutting = nil
			nat(N.DOOR_LOCK_STATE, V.id, 1)
			nat(N.DOOR_FLAGS, V.id, true, 1, 1, 0)
			LOGN.n = 0
			if LOGS then log_(string.format("breach: door closed again, ratio %.2f, locked %s", SLOW.bang_ratio(), tostring(nat(N.DOOR_IS_LOCKED, V.id)))) end
		end
		return
	end
	if V.blown then
		V.chk -= 1
		if V.chk <= 0 then
			V.chk = 20
			local m = SLOW.cards.charge
			if m and dist(x, y, z, m.x, m.y, m.z) < 60.0 then
				if SLOW.bang_ratio() < 0.9 then
					nat(N.DOOR_LOCK_STATE, V.id, 0)
					nat(N.DOOR_FLAGS, V.id, true, 0x380001, 0, 0)
				end
				nat(N.DOOR_SET_RATIO, V.id, V.dir, false, 2)
			end
		end
		return
	end
	SLOW.bang_seal(x, y, z)
	WP.bang = WP.bang or { id = nil, vi = 0, text = "", want = false, failed = 0.0 }
	WP.bang.want = false
	local m = SLOW.cards.charge
	if V.busy then -- she or he walks there and sets it. Broken off without a word (another character, a hit): free again after 12 seconds, for whoever is played then
		V.busy_t = (V.busy_t or 0.0) + dt
		if V.busy_t > 12.0 then
			V.busy = nil
			pcall(SLOW.place_end)
			LOGN.n = 0
			if LOGS then log_("breach: placing was broken off, it can be placed again") end
		end
	end
	if not m or V.busy then return end
	if SLOW.REST.closed then if V.ent then SLOW.bang_remove(ped) end return end
	local d = dist(x, y, z, m.x, m.y, m.z)
	if d > 14.0 then V.tries = 0 end
	V.chk -= 1
	if V.chk <= 0 then V.chk = 30 V.closed = d < 20.0 and SLOW.bang_ratio() < 0.04 end
	local have = ((KIT :: any).breach or 0) > 0
	if V.ent and (not have or not V.closed or d > 14.0) then SLOW.bang_remove(ped) end
	if have and V.closed and d < 9.0 then
		if not V.ent and (V.tries or 0) < 3 then
			V.busy = true
			local ok, err = pcall(SLOW.bang_ghost, ped, m)
			V.busy = nil
			if not ok then if LOGS then log_("breach: preview: " .. tostring(err)) end end
			return
		end
		local p = V.at
		if p then
			SLOW.gar_call("0xF206D80B2D261FB3", "v3,i32,i32,i32,f32,f32->", p.x + math.sin(p.h) * 0.3, p.y - math.cos(p.h) * 0.3, p.z, 90, 190, 255, 0.6, 2.5)
		end
	end
	if MAP.on or SLOW.CODE.on or SLOW.WIRE.on or SLOW.MIR.on or not V.closed then return end
	if math.abs(z - m.z) > 1.5 or math.sqrt((x - m.x) ^ 2 + (y - m.y) ^ 2) > 1.5 then return end
	local fx, fy = -math.sin(m.h or 0), math.cos(m.h or 0)
	local key = have and "place_charge" or "charge_needed"
	local at = V.at and V.at.s and { x = V.at.x - fx * 0.08, y = V.at.y - fy * 0.08, z = V.at.z - 0.25, h = 0.0 } or { x = m.x + fx * 0.55, y = m.y + fy * 0.55, z = m.z, h = 0.0 }
	at.grey = Prompts.faded(key)
	if world_prompt("bang", 1, at, 0.0, 0.25,
		Prompts.get(key), 1 / 60) and have then
		wp_drop("bang")
		SLOW.bang_place(ped, m)
	end
end
function SLOW.bang_draw(Draw: any): ()
	local t = SLOW.BANG.t
	if not t then return end
	local mid = Draw.width() / 2
	Draw.rect(mid - 110, 120, 220, 92, { 10, 12, 20, 0.8 })
	Draw.rect(mid - 110, 120, math.floor(220 * math.clamp(t / SLOW.BANG.secs, 0, 1)), 4, { 226, 58, 52, 1 })
	Draw.text(TR.t("GET AWAY"), mid, 138, { size = 13 / 0.7, face = "condensed", capline = true, color = { 240, 244, 248, 1 }, align = "center" })
	local o = { size = 34 / 0.7, digit = 23, mark = 11, face = "condensed", color = { 226, 58, 52 }, a = 1.0, capline = true }
	Hud.clock(Draw, t, mid - Hud.clock_width(o) / 2, 164, o)
end
end
