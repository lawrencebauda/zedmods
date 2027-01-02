--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]]
-- ============================================================================
-- ZED_Bank BANK STATE - what stays when a robbery is over or the game is loaded again: robbed and closed banks, cooldown, countdowns and red zones,
-- alarms and cameras that are off, crimes after a clean getaway, the kit after loading an older save; the pause during story missions.
--
--   local State = require("ZED_Core/ZED_BankState")
--   State.save_state() / State.load_state()   alarms and cameras that are off
--   State.GUARD                               the wanted cap (.on, .hold, .max)
--   State.watch()                             once at the end of ZED_DLC.luau: saves the heat, notices a loaded save
--   SLOW.cooling(bank)                        seconds until this bank can be robbed again
--   SLOW.mission_pause(dt)                    true while a story mission keeps the mod quiet
--   SLOW.close_bank(bank), SLOW.close_tick(dt)      the game counts the bank as robbed too
--   SLOW.getaway_start(bank) / getaway_tick / getaway_end   out in time: no stars for the alarm at zero
--   SLOW.first_start(bank) / first_tick / first_fail        the very first bank counts only after a successful getaway
--   SLOW.absolve_tick / clean_again / clean_crimes  no crime left after a clean getaway
--   SLOW.save_heat / load_heat / clear_heat, SLOW.game_time(), SLOW.record(), SLOW.restore(now)
-- Switches: fix = { ... }, robbery_cooldown_seconds, close_robbed_bank, pause_in_missions, remember_security in ZED_Settings.luau.
-- GTA VI + VISE only (no GTA V / FiveM); see AI_MODDING_CONTEXT.md. Bank Heist Mod by SIEMIPIER (https://github.com/SIEMIPIER/Bank-Heist-Mod) is the origin
-- of parts of this code, changed for ZED_BankHeist.
-- ============================================================================
local Core = require("ZED_Core/ZED_Core")
local LOGS = Core.LOGS -- ZED_Logs.luau is there
local Notice = require("ZED_Core/ZED_Notice")
local Profile = require("ZED_Core/ZED_CriminalProfile") -- the game's criminal profile
local Sound = require("ZED_Core/ZED_Sound")
local Hud = require("ZED_Core/ZED_Hud")
local CustomPrompt = require("ZED_Core/ZED_CustomPrompt")
local Shop = require("ZED_Core/ZED_Shop")
local DeathSquad = require("ZED_Core/ZED_DeathSquad")
local Animation = require("ZED_Core/ZED_Animation")
local Focus = require("ZED_Core/ZED_Focus")
local Input = require("ZED_Core/ZED_Input")
local NPC = require("ZED_Core/ZED_NPC") -- customers, staff, guards, witnesses
local Props = require("ZED_Core/ZED_Props")
local CFG, N, log_, nat, player = Core.CFG, Core.N, Core.log, Core.nat, Core.player
local SLOW, S, VAULTS = Core.SLOW, Core.S, Core.VAULTS
local STATUS, HACK, ACQ, notice = Hud.STATUS, Hud.HACK, Hud.ACQ, Hud.notice
local KIT, yas_shop_close, yas_tick = Shop.KIT, Shop.yas_shop_close, Shop.yas_tick
local State = {} :: any

local GUARD = { on = false, t = 0.0, hold = false, max = 5 } :: any
-- To plugins/ZED_DLC.asi: hold the game's own bank alarm back (1, counts for 6 seconds) or let it ring (0). A message, no file: up to build .237 it
-- went through the save file, which was written anew every 2 seconds for it.
function GUARD.tell(hold: number): ()
	pcall(vise.events.emit, "ZED_DLC_guard", { hold = hold })
end
N.SET_MAX_WANTED = { "0x11DC91E6D75B42D3", "i32->" }
N.GET_MAX_WANTED = { "0x1D4867B52FB3052E", "->i32" }

SLOW.cooldown = {} :: { [string]: number }
do
	local ok, t = pcall(vise.storage.get, "cooldown")
	if ok and type(t) == "table" then SLOW.cooldown = t end
end
-- seconds left for every robbed bank, counted down while the game runs (VISE has no os.time: with a point in time to compare against it never ended)
function SLOW.cooling(vi: number): number
	if not SLOW.fixed("cooldown") then return 0 end
	return math.clamp(tonumber(SLOW.cooldown[tostring(vi)]) or 0, 0, math.max(0, CFG.robbery_cooldown_seconds))
end
SLOW.cooldown_t = 0.0
function SLOW.cooldown_tick(dt: number): ()
	if next(SLOW.cooldown) == nil then return end
	for k, left in pairs(SLOW.cooldown) do
		left = math.min(tonumber(left) or 0, CFG.robbery_cooldown_seconds) - dt
		SLOW.cooldown[k] = if left > 0 then left else nil
	end
	SLOW.cooldown_t += dt
	if SLOW.cooldown_t >= 10.0 or next(SLOW.cooldown) == nil then
		SLOW.cooldown_t = 0.0
		pcall(vise.storage.set, "cooldown", SLOW.cooldown)
	end
end

local function save_state(): ()
	local a, f = {}, {}
	for i, on in pairs(S.alarm_off) do if on then a[#a + 1] = i end end
	for i, on in pairs(S.footage_off) do if on then f[#f + 1] = i end end
	pcall(vise.storage.set, "state", { alarm_off = a, footage_off = f })
end
local function load_state(): ()
	-- by default every game start begins with the alarms armed and the cameras recording
	if not CFG.remember_security then return end
	local ok, st = pcall(vise.storage.get, "state")
	if ok and type(st) == "table" then
		for _, i in ipairs(st.alarm_off or {}) do S.alarm_off[i] = true end
		for _, i in ipairs(st.footage_off or {}) do S.footage_off[i] = true end
	end
end

-- After a clean getaway the game counts the bank as robbed too, like after its own heists
-- (adapted, changed, from Bank Heist Mod v1.1.0 by SIEMIPIER). Toggle: CFG.close_robbed_bank (default on).
-- Natives from the reference: NEAREST_SITE, SITE_INFO (u32,buf->b), SITE_STATE (u32,i32->); site kind 0x3A15DB98 = bank,
-- state 3 = robbed. Skipped when the nearest site belongs to a bank next door, or is not a bank.
SLOW.close = {} :: { [number]: any }
SLOW.site_of = {} :: { [number]: number }
SLOW.BANK_SITE, SLOW.SITE_ROBBED = 0x3A15DB98, 3
SLOW.N_SITE_INFO = { "0x31A680B23ADA811A", "u32,buf->b" }
SLOW.N_SITE_STATE = { "0x4BE4B4294A8DD724", "u32,i32->" }
function SLOW.site_info(id: number)
	local b = buffer.create(1024)
	if nat(SLOW.N_SITE_INFO, id, b) ~= true then return nil, nil end
	return buffer.readu32(b, 32), buffer.readu32(b, 36), buffer.readf32(b, 8), buffer.readf32(b, 12)
end
function SLOW.neighbour(vi: number, sx: number, sy: number): boolean
	local d = VAULTS[vi].door
	local mine = (d.x - sx) ^ 2 + (d.y - sy) ^ 2
	for i = 1, #VAULTS do
		local o = VAULTS[i].door
		local gap = (o.x - sx) ^ 2 + (o.y - sy) ^ 2
		if i ~= vi and gap < mine and gap < 10000 then return true end
	end
	return false
end
function SLOW.site_remember(vi: number): ()
	local d = VAULTS[vi] and VAULTS[vi].door
	if not d then return end
	local id = nat(N.NEAREST_SITE, d.x, d.y, d.z, 100.0, false, false)
	if type(id) == "number" and id > 0 and id < 4294967295 then
		SLOW.site_of[vi] = id
		local kind, state = SLOW.site_info(id)
		if LOGS then log_(string.format("robbery site of vault %d: %d, kind 0x%08X, state %s", vi, id, tonumber(kind) or 0, tostring(state))) end
	end
end
function SLOW.close_bank(vi: number): ()
	if CFG.close_robbed_bank == false then return end
	local d = VAULTS[vi] and VAULTS[vi].door
	if d and (d.x + 960) ^ 2 + (d.y + 1240) ^ 2 < 3600 then return end -- the Big One manages its own closing
	if not SLOW.site_of[vi] then SLOW.site_remember(vi) end
	local id = SLOW.site_of[vi]
	if id then SLOW.close[vi] = { id = id, n = 0 } else if LOGS then log_("close bank " .. vi .. ": no robbery site found") end end
end
function SLOW.close_tick(dt: number): ()
	SLOW.close_t = (SLOW.close_t or 0) - dt
	if SLOW.close_t > 0 then return end
	SLOW.close_t = 1.0
	for vi, c in pairs(SLOW.close) do
		c.n += 1
		local kind, before, sx, sy = SLOW.site_info(c.id)
		if kind then
			SLOW.close[vi] = nil
			SLOW.site_of[vi] = nil
			if SLOW.neighbour(vi, sx, sy) then
				if LOGS then log_("close bank " .. vi .. ": site " .. c.id .. " belongs to the bank next door, left open") end
			elseif kind ~= SLOW.BANK_SITE then
				if LOGS then log_(string.format("close bank %d: site %d is not a bank (0x%08X)", vi, c.id, kind)) end
			elseif before == SLOW.SITE_ROBBED then
				if LOGS then log_("close bank " .. vi .. ": the game has it as robbed already") end
			else
				nat(SLOW.N_SITE_STATE, c.id, SLOW.SITE_ROBBED)
				local _, after = SLOW.site_info(c.id)
				if LOGS then log_("close bank " .. vi .. ": site " .. c.id .. " state " .. tostring(before) .. " -> " .. tostring(after)) end
			end
		elseif c.n >= 60 then
			SLOW.close[vi] = nil
			if LOGS then log_("close bank " .. vi .. ": site " .. c.id .. " did not answer, left as it is") end
		end
	end
end
-- During a game (story) mission the mod stays out of the way: no prompts, no wanted cap. A robbery that is already
-- running goes on. Adapted (changed) from Bank Heist Mod v1.1.0 by SIEMIPIER. Toggle: CFG.pause_in_missions (default on).
function SLOW.mission_pause(dt: number): boolean
	SLOW.mclock = (SLOW.mclock or 0) + dt
	SLOW.mission_t = (SLOW.mission_t or 0) - dt
	if SLOW.mission_t <= 0 then
		SLOW.mission_t = 0.5
		local st = (vise :: any).story
		if CFG.pause_in_missions ~= false and type(st) == "table" and type(st.is_mission_active) == "function" then
			local ok, on = pcall(st.is_mission_active)
			if ok and on == true then SLOW.mission_seen = SLOW.mclock end
		end
	end
	local busy = SLOW.mission_seen ~= nil and SLOW.mclock - SLOW.mission_seen < 3.0
	if SLOW.paused then
		if busy then return true end
		SLOW.paused = false
		if LOGS then log_("mission over: mod resumed") end
		return false
	end
	if not busy or S.mode ~= "idle" or S.pending_open or next(S.robbed) ~= nil or HACK.on then return false end
	if SLOW.absolve_wait or (SLOW.clean_left or 0) > 0 or next(S.alarm_off) ~= nil or next(S.footage_off) ~= nil then return false end
	SLOW.paused = true
	if LOGS then log_("mission active: mod paused") end
	-- nobody would look after them during the mission: police units, red zones and the evacuation of the small banks end here
	local out = 0
	for i, Z in pairs(SLOW.heist.zones) do
		if not Z.big_one then
			out += 1
			SLOW.zone_clear(i)
		end
	end
	for i in pairs(SLOW.heist.responses) do
		out += 1
		SLOW.response_clear(i)
	end
	SLOW.getaway_end("a story mission starts")
	NPC.witness = nil
	table.clear(NPC.evac)
	table.clear(NPC.guards)
	pcall(Sound.timer_stop)
	pcall(Sound.alarm_stop)
	if out > 0 then if LOGS then log_("clean-up: a story mission starts, the police units of " .. out .. " bank(s) are taken away") end end
	if GUARD.hold then
		GUARD.hold = false
		nat(N.SET_MAX_WANTED, GUARD.max)
	end
	if GUARD.on then
		GUARD.on = false
		GUARD.tell(0)
	end
	CustomPrompt.drop_all()
	pcall(yas_shop_close)
	pcall(yas_tick, false, false, false)
	S.hud_lines, STATUS.lines, STATUS.badges = {}, {}, nil
	ACQ.t, ACQ.m.t, S.toast_t, S.obj_t = 0, 0, 0, 0
	return true
end

SLOW.N_INCIDENT = { "0xC6083B9EAAA46238", "h,i32,b->i32" }
SLOW.N_INCIDENT_OK = { "0x2BEDDB95C60D4E45", "i32,b->b" }
SLOW.N_DELETE_INCIDENT = { "0x9551F511A302F0F2", "i32->" }
SLOW.N_CANCEL_REPORTS = { "0x898F4E904B06F050", "->" }
SLOW.N_END_RESPONSE = { "0x9016459C981FF906", "h->" }
SLOW.N_CRIME_AREA = { "0xDF2317713B018019", "h,i32->b" }
SLOW.N_DISCARD_CRIMES = { "0x26C0FED09E467C98", "h->" }
SLOW.N_CLEAR_RECORD = { "0xDE5E897C76041647", "h,b->" }
-- A CLEAN GETAWAY FROM A SMALL BANK (as wished by the user, 2026-12-31): the vault open, away from the bank (leave_radius), and NO wanted level from the
-- start of the drilling until then. SLOW.clean[bank] = { who, stars = seconds with stars, bad = why not, out = away }. Not kept over a restart.
SLOW.clean = {} :: { [number]: any }
function SLOW.clean_start(vi: number): () -- the drill is put on the vault, ZED_DLC.luau
	SLOW.clean[vi] = { who = Profile.who(), stars = 0.0, wait = 0.0 }
end
function SLOW.clean_out(vi: number): () -- she has left a robbed bank
	if SLOW.clean[vi] then SLOW.clean[vi].out = true end
end
function SLOW.clean_tick(ped: any, dt: number): () -- every frame, only while a robbery is on
	if next(SLOW.clean) == nil then return end
	local who, stars = Profile.who(), tonumber(nat(N.GET_WANTED, ped)) or 0
	local ok, dead = pcall(vise.native.call, "ENTITY::IS_ENTITY_DEAD", "h->b", ped)
	-- out in time: the stars of the bank's own alarm are taken back in the same moment (getaway_tick), they do not count
	local taken_back = SLOW.out ~= nil and SLOW.out.base == 0
	for vi, C in pairs(SLOW.clean) do
		if C.who ~= who then continue end -- the other one is played: his stars are not hers
		C.stars = if stars > 0 and not taken_back then C.stars + dt else 0.0
		if not C.bad and (C.stars >= 0.4 or ok and dead == true) then
			C.bad = if ok and dead == true then "she died" else "she got a wanted level"
			if LOGS then log_(string.format("clean getaway: not at bank %d, %s", vi, C.bad)) end
		end
		if C.bad and (C.out or not S.robbed[vi] and S.mode ~= "drilling") then
			SLOW.clean[vi] = nil
		elseif C.out then
			C.wait += dt
			if S.reported or nat(N.WITNESSES, ped) == true then
				C.calm = 0.0 -- somebody is still reporting her: it is not decided yet
			else
				C.calm = (C.calm or 0.0) + dt
			end
			if C.calm >= 2.0 then
				SLOW.clean[vi] = nil
				if LOGS then log_(string.format("clean getaway: bank %d, no wanted level from the drill to the way out", vi)) end
				if not Profile.reward(CFG.pro_points, "clean getaway, small bank") then Notice.show("clean_getaway") end
			elseif C.wait > 180.0 then
				SLOW.clean[vi] = nil
			end
		end
	end
end
function SLOW.absolve_tick(ped): ()
	if S.job_wanted then SLOW.absolve_wait = false; SLOW.clean_left = 0 return end
	local w = nat(N.GET_WANTED, ped)
	if type(w) == "number" and w > 0 then S.job_wanted = true; SLOW.absolve_wait = false return end
	if nat(N.WITNESSES, ped) == true then return end
	SLOW.absolve_wait = false
	SLOW.clean_crimes(ped, "nobody after you")
	SLOW.clean_left = 15
end
function SLOW.clean_again(ped, dt: number): ()
	if S.job_wanted then SLOW.clean_left = 0 return end
	SLOW.clean_t = (SLOW.clean_t or 0) + dt
	if SLOW.clean_t < 2.0 then return end
	SLOW.clean_t = 0.0
	SLOW.clean_left -= 1
	local w = nat(N.GET_WANTED, ped)
	if type(w) == "number" and w > 0 then S.job_wanted = true; SLOW.clean_left = 0 return end
	SLOW.LOGQ = true
	SLOW.clean_crimes(ped, "late check")
	SLOW.LOGQ = nil
end
function SLOW.clean_crimes(ped, why: string): ()
	local stars = nat(N.GET_WANTED, ped)
	if type(stars) == "number" and stars > 0 then return end
	nat(N.ABSOLVE, ped, 0, false)
	local function areas(): string
		local t = {}
		for ft = 0, 3 do t[#t + 1] = tostring(nat(SLOW.N_CRIME_AREA, ped, ft)) end
		return table.concat(t, "/")
	end
	local before = areas()
	nat(SLOW.N_DISCARD_CRIMES, ped)
	nat(SLOW.N_CLEAR_RECORD, ped, true)
	nat(SLOW.N_CANCEL_REPORTS)
	nat(SLOW.N_END_RESPONSE, ped)
	local gone = {}
	for kind = 0, 3 do
		for _, inactive in { false, true } do
			local id = nat(SLOW.N_INCIDENT, ped, kind, inactive)
			if type(id) == "number" and id > 0 and nat(SLOW.N_INCIDENT_OK, id, inactive) == true then
				nat(SLOW.N_DELETE_INCIDENT, id)
				gone[#gone + 1] = string.format("%d", id)
			end
		end
	end
	if #gone > 0 then if LOGS then log_("getaway: police call-out(s) removed: " .. table.concat(gone, ", ")) end end
	if not SLOW.LOGQ or #gone > 0 then
		if LOGS then log_("getaway: witnesses and crimes cleared (" .. why .. "); in a crime area " .. before .. " -> " .. areas()) end
	end
end

-- OUT IN TIME: the countdown reached zero while she was outside the red zone. The bank's own alarm goes off all the same, and the
-- GAME then gives her stars for it wherever she is (vise.log 2026-12-30, build .38). As long as the red zone lasts (at most 60 s) the wanted
-- cap stays at the stars she already had (mostly 0) and new ones are taken back; at the end the crimes of this robbery are cleared. It ends early, with stars
-- possible again, when she shoots or walks back into the red zone.
SLOW.out = nil :: any
function SLOW.getaway_start(vi: number): ()
	local m = tonumber(nat(N.GET_MAX_WANTED)) or 0
	SLOW.out = { vi = vi, left = 60.0, max = m > 0 and m or (GUARD.hold and GUARD.max or 5), job = S.job_wanted, taken = 0,
		base = tonumber(nat(N.GET_WANTED, SLOW.ped)) or 0 }
	SLOW.cap_flag = true
	pcall(vise.storage.set, "cap_held", true) -- after a crash the main loop sets the cap back
	nat(N.SET_MAX_WANTED, SLOW.out.base)
	if LOGS then log_("timer expired with her outside the red zone of bank " .. vi .. ": no stars for this alarm (she had " .. SLOW.out.base .. ")") end
end
function SLOW.getaway_end(why: string): ()
	local O = SLOW.out
	if not O then return end
	SLOW.out = nil
	nat(N.SET_MAX_WANTED, O.max)
	if LOGS then log_(string.format("getaway: stars possible again (%s), taken back %d time(s)", why, O.taken)) end
end
-- true while the cap is held
function SLOW.getaway_tick(ped, x: number, y: number, dt: number): boolean
	local O = SLOW.out
	if not O then return false end
	local Z = SLOW.heist.zones[O.vi]
	if nat(N.SHOOTING, ped) == true then SLOW.getaway_end("she shoots") return false end
	if SLOW.heist.zones[99] then SLOW.getaway_end("alarm in the big bank") return false end
	if Z and Z.armed and not Z.retreating and (x - Z.x) ^ 2 + (y - Z.y) ^ 2 <= Z.r * Z.r then
		SLOW.getaway_end("back in the red zone")
		return false
	end
	local stars = tonumber(nat(N.GET_WANTED, ped)) or 0
	if stars > O.base then
		if O.base == 0 then
			nat(N.CLEAR_WANTED, ped)
			S.job_wanted = O.job
		else
			nat(N.SET_WANTED, ped, O.base)
		end
		O.taken += 1
	else
		O.base = stars
	end
	O.left -= dt
	if O.left <= 0 or not Z or Z.retreating then
		SLOW.clean_crimes(ped, "she was outside when the timer ran out")
		SLOW.getaway_end("the red zone is over")
		return false
	end
	nat(N.SET_MAX_WANTED, O.base)
	return true
end

-- MISSION 1. It unlocks the breaching charge for the big bank. Two ways, whichever is done first (as wished by the user, 2026-12-30/31):
-- LOUD, one bank:   1. the vault is drilled open   2. the timer has run out (the alarm rings; without the security PC there is no timer, it rings at once)
--                   3. CFG.first_bank_kills of OUR officers are down BY HER (dead or shot down); the helicopter and its pilot do not count   4. the getaway
-- THREE BANKS:      1. the vault is drilled open   2. the getaway. That is one bank; CFG.first_banks different ones are needed, saved one by one.
-- The getaway: further than CFG.first_bank_getaway_metres from the bank for FIRST_CALM seconds, with or without stars.
-- SLOW.first = the robbery that runs now. .loud = false: the police went home before enough of them were down, only the getaway counts. .counted = this
-- bank has been counted. Dying, being arrested, an older save: this robbery counts for nothing.
-- Switching between Jason and Lucia is fine: the getaway waits while the other one is played and goes on with the one who drilled the vault.
local FIRST_CALM = 3.0
N.WHO = { "0x726FFB7950D1EB82", "->u32" } -- which of the two is played
N.BEING_ARRESTED = { "0x9C3A7C8B37E7C516", "h,b->b" }
SLOW.first = nil :: any
-- one of the eight small banks. The big bank (Sinfrontera) has its own police and never takes part: no mission, no kills, no notice, no map icons.
function SLOW.small_bank(vi: any): boolean
	local d = VAULTS[vi] and VAULTS[vi].door
	return d ~= nil and (d.x + 960) ^ 2 + (d.y + 1240) ^ 2 > 150 * 150
end
function SLOW.first_start(vi: number): ()
	if not SLOW.small_bank(vi) then return end
	local C = SLOW.charge_shop
	if not C or not C.wanted() then return end
	local rang = SLOW.heist.rung[vi] == true or CFG.heist_seconds <= 0
	if not SLOW.heist.rung[vi] then SLOW.killed.n = 0 end -- the timer ran out while she was drilling: who she has killed since then counts
	SLOW.first = { vi = vi, far = 0.0, stars = 0, ped = player(), who = nat(N.WHO), new = 0.0, away = false, rang = rang, gone = 0.0 }
	SLOW.killed.off = false
	if LOGS then log_(string.format("first bank: vault %d is open; the loud way: %s%d officers, getaway; or only the getaway for one of the banks", vi, rang and "" or "the timer has to run out, ",
		math.max(0, SLOW.first_need() - SLOW.killed.n))) end
end
function SLOW.first_fail(why: string): ()
	if not SLOW.first then return end
	SLOW.first = nil
	SLOW.killed.n, SLOW.killed.off = 0, true
	table.clear(SLOW.killed.inside)
	if LOGS then log_("first bank: failed (" .. why .. "), it does not count") end
end
-- our dead officers: n = since the alarm rang, who = every one is counted once
SLOW.killed = { n = 0, who = {} :: { [any]: boolean }, t = 0.0, inside = {} :: { [number]: boolean } } -- inside[bank] = its officers have map icons
function SLOW.first_need(): number
	return if CFG.zone_patrol_enabled then math.max(0, math.floor(tonumber(CFG.first_bank_kills) or 3)) else 0
end
local function dead(ent: any): boolean
	if ent == nil then return false end
	local ok, yes = pcall(vise.native.call, "ENTITY::IS_ENTITY_DEAD", "h->b", ent)
	return ok and yes == true
end
-- HER doing: he was hurt by her (ENTITY::HAS_ENTITY_BEEN_DAMAGED_BY_ENTITY, her car included), or the wreck he was in was. Not: one who was taken away
-- on his way home, died in a crash or was hit by somebody else (vise.log 2026-12-30, build .126: two of them counted).
local function by_her(ent: any): boolean
	if ent == nil or SLOW.ped == nil or nat(N.ENTITY_EXISTS, ent) ~= true then return false end
	return nat({ "0xEEBC537984918413", "h,h,b,b->b" }, ent, SLOW.ped, true, false) == true
end
function SLOW.first_dead(ped: any, car: any?): () -- car = his cruiser
	local K = SLOW.killed
	if ped == nil or K.who[ped] or not (SLOW.charge_shop and SLOW.charge_shop.wanted()) then return end
	if not by_her(ped) and not (car ~= nil and dead(car) and by_her(car)) then
		K.not_hers = K.not_hers or {}
		if not K.not_hers[ped] then
			K.not_hers[ped] = true
			if LOGS then log_("first bank: an officer is down, but not by her: he does not count" .. (if nat(N.ENTITY_EXISTS, ped) == true then "" else " (taken away)")) end
		end
		return
	end
	K.who[ped] = true
	if K.off then return end -- that robbery has failed already
	K.n += 1
	if K.n == SLOW.first_need() then K.full = 4.0 end -- "3/3 officers" stays that long
	if K.n <= SLOW.first_need() then if LOGS then log_(string.format("first bank: officer down, %d of %d", K.n, SLOW.first_need())) end end
end
-- the officers have to be killed now: the alarm has rung, and there are not enough dead ones yet
function SLOW.first_hunt(): boolean
	local C, K, F = SLOW.charge_shop, SLOW.killed, SLOW.first
	if not C or not C.wanted() or K.off or SLOW.paused or K.n >= SLOW.first_need() then return false end
	if F then return F.rang == true and not F.away end
	return next(SLOW.heist.rung) ~= nil -- the time ran out while she is still drilling
end
-- for the line on the screen: killed, needed; nil = nothing to show
function SLOW.first_count(): (number?, number?)
	local K = SLOW.killed
	if SLOW.first_hunt() then return K.n, SLOW.first_need() end
	if (K.full or 0) > 0 then return SLOW.first_need(), SLOW.first_need() end
	return nil, nil
end
function SLOW.in_zone(vi: number, x: number, y: number): boolean
	local cx, cy, _, r = SLOW.redzone_coords(vi)
	return (x - cx) ^ 2 + (y - cy) ^ 2 <= r * r
end
-- she steps into the red zone of a small bank, with or without a new alarm: the officers' map icons show from this moment
function SLOW.zone_entered(vi: number): ()
	if SLOW.killed.inside[vi] or not SLOW.small_bank(vi) then return end
	SLOW.killed.inside[vi], SLOW.killed.t = true, 1.0
	if LOGS then log_("assigned officers: she entered the red zone of bank " .. vi .. ", map icons on") end
end
-- again = it rang before and she walks back into the red zone now: she was outside when the time ran out, from here on it is the same as inside
function SLOW.first_alarm(vi: number, x: number, y: number, again: boolean): ()
	if not SLOW.small_bank(vi) then return end
	local F = SLOW.first
	if F and F.vi == vi and not F.rang then
		F.rang = true
		if LOGS then log_("first bank: the time is up, the police are coming") end
	end
	if again and SLOW.killed.inside[vi] then return end -- she knows already
	if not F and not again then SLOW.killed.off = false end
	SLOW.killed.t = 1.0 -- the icons at the next look, not half a second later
	SLOW.killed.inside[vi] = if SLOW.in_zone(vi, x, y) then true else nil -- the map icons of the officers (every robbery) only show when she was in the bank's zone at that moment
	if again and SLOW.killed.inside[vi] then if LOGS then log_("assigned officers: she entered the red zone of bank " .. vi .. ", map icons on") end end
end

function SLOW.first_look(dt: number): ()
	local C, K, T = SLOW.charge_shop, SLOW.killed, SLOW.heist
	K.full = math.max(0, (K.full or 0) - dt)
	if not C or not C.wanted() then -- the first bank is done: only the icons are left to look after
		K.t += dt
		if K.t >= 0.5 then
			K.t = 0.0
			DeathSquad.icons()
		end
		return
	end
	if not SLOW.first and next(T.rung) == nil then K.n = 0 end
	K.t += dt
	if K.t < 0.5 then return end
	K.t = 0.0
	for _, list in { T.zones, T.responses } do
		for _, Z in pairs(list) do
			if not Z.big_one then
				for _, O in ipairs(Z.officers or {}) do if not K.who[O.ped] and DeathSquad.down(O.ped) then SLOW.first_dead(O.ped, O.vehicle) end end
				-- not the helicopter and not its pilot, also when he got out and stands there with the others
				for _, ped in ipairs(Z.cops or {}) do if not K.who[ped] and not DeathSquad.is_pilot(ped) and DeathSquad.down(ped) then SLOW.first_dead(ped) end end
			end
		end
	end
	DeathSquad.icons()
end
-- SHE DIED OR WAS ARRESTED = OVER (reported by the user, build .309: back from the hospital the red zone of the big bank was still there, its officers as well, and new ones came). Once she is on her feet again
-- without stars every red zone and all of our units go at once. Still wanted = a partner got her up or she broke free: everything goes on.
function SLOW.fell_tick(ped, step: number): () -- four times a second
	if dead(ped) or nat(N.BEING_ARRESTED, ped, true) == true then SLOW.fell = 0.0 return end
	if not SLOW.fell then return end
	SLOW.fell += step
	if (tonumber(nat(N.GET_WANTED, ped)) or 0) > 0 then
		if SLOW.fell > 30.0 then SLOW.fell = nil end
		return
	end
	SLOW.fell = nil
	-- a countdown of a bank she is no longer at ends with it: it went on, and the police came to an empty bank (found before release 1.2)
	local T, x, y, z = SLOW.heist, nat(N.GET_ENTITY_COORDS, ped, true)
	local over = false
	if type(x) == "number" then
		for i in pairs(table.clone(T.timers)) do
			if VAULTS[i] and SLOW.to(VAULTS[i], "leave", x, y, z) > CFG.leave_radius then
				T.timers[i], T.seen[i], S.alarm_off[i], over = nil, nil, nil, true
				if T.focus == i then T.focus = nil end
			end
		end
		if SLOW.big_clock and (x + 960) ^ 2 + (y + 1240) ^ 2 > 100.0 * 100.0 then SLOW.big_clock, over = nil, true end
	end
	if over then
		pcall(Sound.timer_stop)
		save_state()
	end
	if not over and next(T.zones) == nil and next(T.responses) == nil then return end
	SLOW.zone_clear()
	SLOW.save_heat()
	if LOGS then log_("she died or was arrested: the red zones and all of our units are gone") end
end
function SLOW.first_tick(ped, x: number, y: number, z: number, dt: number): ()
	local F = SLOW.first
	if not F then return end
	local who = nat(N.WHO)
	local robber = if who and F.who then who == F.who else ped == F.ped
	if not robber then
		if not F.away then if LOGS then log_("first bank: switched to the other character, the getaway waits") end end
		F.away, F.new = true, 0.0
		return
	end
	if F.away then
		-- back again: the game gives him or her a new body, wait until it is the same one for 2 seconds
		F.new = if ped == F.ped then F.new + dt else 0.0
		F.ped = ped
		if F.new < 2.0 then return end
		F.away, F.new, F.far, F.x, F.stars = false, 0.0, 0.0, nil, 0
		if LOGS then log_("first bank: back with the one who robbed it, the getaway goes on") end
	elseif ped ~= F.ped then
		-- the same character in a new body, without a switch: a save was loaded, or a hospital. A switch on its way looks like that too, for a moment.
		F.new += dt
		if F.new >= 3.0 then SLOW.first_fail("a save was loaded") end
		return
	end
	F.new = 0.0
	if dead(ped) then SLOW.first_fail("she died") return end
	if nat(N.BEING_ARRESTED, ped, true) == true then SLOW.first_fail("arrested") return end
	local stars = tonumber(nat(N.GET_WANTED, ped))
	if not stars then return end
	-- stars gone and somewhere else from one look to the next: she woke up at the police or in a hospital
	if F.x and F.stars > 0 and stars == 0 and (x - F.x) ^ 2 + (y - F.y) ^ 2 > 150 * 150 then SLOW.first_fail("caught") return end
	F.x, F.y, F.stars = x, y, stars
	local far, need = SLOW.to(VAULTS[F.vi], "leave", x, y, z), math.max(CFG.bank_radius, tonumber(CFG.first_bank_getaway_metres) or 300.0)
	F.far = if far > need then (F.far or 0.0) + dt else 0.0 -- seconds she has been far enough away
	-- loud
	if F.loud ~= false and F.rang then -- .rang is set by the alarm (ZED_RuntimeAlarms.luau)
		if SLOW.killed.n >= SLOW.first_need() then
			if not F.run then
				F.run = true
				if LOGS then log_(string.format("first bank: enough officers killed, now she has to get %.0f m away from the bank (%.0f m so far)", need, far)) end
			end
			if F.far >= FIRST_CALM then
				SLOW.first = nil
				if LOGS then log_(string.format("first bank: successful getaway, the loud way (%.0f m away, %d stars)", far, stars)) end
				pcall(SLOW.charge_shop.earned, "loud")
			end
			return
		end
		-- are any of our police left for this bank? They go home some time after the red zone is over.
		local here = SLOW.heist.zones[F.vi] ~= nil or SLOW.heist.responses[F.vi] ~= nil
		F.gone = if here then 0.0 else F.gone + dt
		if F.gone >= 15.0 then
			F.loud = false
			if LOGS then log_(string.format("first bank: the police are gone, only %d of %d officers killed: not the loud way", SLOW.killed.n, SLOW.first_need())) end
			SLOW.killed.n, SLOW.killed.off = 0, true
			table.clear(SLOW.killed.inside)
		end
	end
	-- one of three banks
	if not F.counted and F.far >= FIRST_CALM then
		F.counted = true
		local ok, n, new = pcall(SLOW.charge_shop.robbed, F.vi)
		if not ok then if LOGS then log_("first bank: counting it failed: " .. tostring(n)) end return end
		local all = math.max(1, math.floor(tonumber(CFG.first_banks) or 3))
		if LOGS then log_(string.format("first bank: got away from bank %d (%.0f m, %d stars): %s, %d of %d different banks", F.vi, far, stars, new and "counted" or "was counted before", n, all)) end
		if n >= all then
			SLOW.first = nil
			SLOW.killed.n, SLOW.killed.off = 0, true
			pcall(SLOW.charge_shop.earned, "banks")
			return
		end
		if new and n == 1 then
			Notice.show("bank_first")
			Notice.show_next("bank_first_2")
		end
	end
	if F.counted and F.loud == false then SLOW.first = nil end -- nothing left to wait for
end

-- THE STARS ARE THE GAME'S (as wished, 2026-12-30): the mod gives her CFG.wanted_on_alarm stars when the time runs out with her inside and every time she
-- walks into the active red zone (ZED_DLC.luau). It never takes them away, how long they stay is up to GTA VI. This only writes down what the game's police know while she is still wanted and none of our units is left
-- (vise.log 2026-12-30, build .71: wanted for over two minutes with nobody around).
N.LAW_PURSUERS = { "0x6CD3654A4EA32D06", "h->u32" }
N.LAW_AWARE = { "0xCCDE4ED762A365A5", "h->b" }
SLOW.law_t = 0.0
function SLOW.law_watch(ped, dt: number): ()
	if not LOGS then return end -- it only writes to the log
	SLOW.law_t += dt
	if SLOW.law_t < 15.0 then return end
	SLOW.law_t = 0.0
	local stars = tonumber(nat(N.GET_WANTED, ped)) or 0
	if stars <= 0 or next(SLOW.heist.zones) ~= nil or next(SLOW.heist.responses) ~= nil then return end
	if LOGS then log_(string.format("the game's police: %d stars, %s after her, somebody knows where she is: %s", stars, tostring(nat(N.LAW_PURSUERS, ped)), tostring(nat(N.LAW_AWARE, ped)))) end
end

-- fixes: on/off key, and rolling the kit back when an older save is loaded
function SLOW.save_heat()
	if not SLOW.heat_loaded or not SLOW.fixed("save_heat") then return end
	-- Persist the configured duration so a CFG edit can invalidate stale saved countdowns.
	local out = { clock = SLOW.game_time(), timer_duration = CFG.heist_seconds, red_zone_duration = CFG.red_zone_seconds, zones = {}, timers = {}, timer_sound_played = Sound.TIMER.played, timer_sound_vi = Sound.TIMER.vi }
	for i, Z in pairs(SLOW.heist.zones) do
		if not Z.big_one and not Z.retreating then table.insert(out.zones, { i = i, left = Z.left, triggered = Z.triggered, caught = Z.caught }) end
	end
	for i, left in pairs(SLOW.heist.timers) do
		table.insert(out.timers, { i = i, left = left })
	end
	pcall(vise.storage.set, "heat", out)
end
function SLOW.load_heat()
	SLOW.heat_loaded = true
	if not SLOW.fixed("save_heat") then return end
	local ok, h = pcall(vise.storage.get, "heat")
	if not ok or type(h) ~= "table" then return end
	local now = SLOW.game_time()
	if not now or not h.clock or math.abs(now - h.clock) > 60 then
		return -- different save after restart
	end
	local duration_changed = tonumber(h.timer_duration) ~= tonumber(CFG.heist_seconds)
	for _, e in h.timers or {} do
		if VAULTS[e.i] then
			local restored_left = duration_changed and math.max(0, tonumber(CFG.heist_seconds) or 0) or tonumber(e.left)
			if restored_left and restored_left > 0 then
				SLOW.heist.timers[e.i], SLOW.heist.seen[e.i] = restored_left, true
			end
		end
	end
	if duration_changed then
		if LOGS then log_(string.format("heist timer: saved duration %s s -> CFG.heist_seconds %s s; active countdown rebased",
			tostring(h.timer_duration or "legacy"), tostring(CFG.heist_seconds))) end
	end
	-- A restored countdown must not replay timer.wav merely because the script restarted.
	Sound.TIMER.id = nil
	Sound.TIMER.played = h.timer_sound_played == true
	Sound.TIMER.vi = h.timer_sound_vi
	-- A changed configured red-zone lifetime must also update zones restored
	-- from persistent heat state; otherwise their saved old countdown wins.
	local red_zone_duration_changed = tonumber(h.red_zone_duration) ~= tonumber(CFG.red_zone_seconds)
	for _, e in h.zones or {} do
		local open = VAULTS[e.i] ~= nil and (tonumber(e.left) or 0) > 0
		if open then SLOW.zone_make(e.i) end
		local Z = open and SLOW.heist.zones[e.i] or nil
		if Z then
			Z.left = red_zone_duration_changed and math.max(1, tonumber(CFG.red_zone_seconds) or 600) or e.left
			Z.triggered, Z.caught, Z.flips = e.triggered, e.caught, 0
		end
	end
	if red_zone_duration_changed then
		if LOGS then log_(string.format("red-zone timer: saved duration %s s -> CFG.red_zone_seconds %s s; active zones rebased",
			tostring(h.red_zone_duration or "legacy"), tostring(CFG.red_zone_seconds))) end
	end
end
function SLOW.clear_heat()
	-- Stop active ZED_BankHeist audio handles when an older save is restored.
	pcall(Sound.timer_stop)
	pcall(Sound.alarm_stop)
	pcall(Sound.hack_stop)
	pcall(Sound.stop)
	local T = SLOW.heist
	for _, t in { T.timers, T.fires, T.seen, T.rung, S.robbed, S.alarm_off, S.footage_off, S.vault_progress } do table.clear(t) end
	T.vi, T.focus = nil, nil
	SLOW.first_fail("an older save was loaded")
	table.clear(SLOW.clean)
	table.clear(NPC.evac)
	table.clear(NPC.guards)
	table.clear(SLOW.cooldown)
	pcall(vise.storage.set, "cooldown", SLOW.cooldown)
	SLOW.zone_clear()
	SLOW.save_heat()
end
-- game date and time in seconds; a loaded save moves it
function SLOW.game_time(): number?
	local v = {}
	for k, name in { "YEAR", "MONTH", "DAY_OF_MONTH", "HOURS", "MINUTES", "SECONDS" } do
		local ok, n = pcall(vise.native.call, "CLOCK::GET_CLOCK_" .. name, "->i32")
		if not ok or type(n) ~= "number" then return nil end
		v[k] = n
	end
	return (((v[1] * 372 + v[2] * 31 + v[3]) * 24 + v[4]) * 60 + v[5]) * 60 + v[6]
end
function SLOW.history_load()
	if SLOW.history then return end
	local ok, h = pcall(vise.storage.get, "kit_history_v2")
	SLOW.history = if ok and type(h) == "table" then h else {}
end
function SLOW.record()
	local now = SLOW.game_time()
	if not now then return end
	SLOW.history_load()
	table.insert(SLOW.history, { t = now, charges = KIT.charges, drill = KIT.drill })
	if #SLOW.history > 200 then table.remove(SLOW.history, 1) end
	pcall(vise.storage.set, "kit_history_v2", SLOW.history)
end
function SLOW.restore(now: number)
	local best = nil
	for _, e in SLOW.history do
		if e.t <= now and (not best or e.t >= best.t) then best = e end
	end
	if not best then return end
	if math.abs(now - best.t) > 86400 * 7 then return end -- ignore unrelated save branches
	KIT.charges, KIT.drill = best.charges, best.drill
	SLOW.switch_t = 0.0
	pcall(vise.storage.set, "kit", KIT)
	if LOGS then log_("save-load fix: kit set to " .. best.charges .. " charges") end
end
-- every purchase and use is written down with its game time, the moment it happens
local plain_save_kit = Shop.save_kit
Shop.save_kit = function()
	plain_save_kit()
	SLOW.record()
end
SLOW.watch_t, SLOW.heat_t, SLOW.switch_t = 0.0, 0.0, 0.0
function State.watch(): () -- once, at the end of ZED_DLC.luau: this tick has to run after the main one
-- THE VERY FIRST TIME SHE IS IN A BANK, small or big: two notices, bank_enter and bank_enter_2 in ZED_Notice.luau. Kept in VISE's storage with their words,
-- so an edited text comes once more. No text = nothing happens.
SLOW.entered = { t = 0.0 } :: any
function SLOW.bank_enter(ped: any, step: number): ()
	local W = SLOW.entered
	if W.done or SLOW.paused then return end
	if W.words == nil then
		local one, two = Notice.words("bank_enter"), Notice.words("bank_enter_2")
		W.words = one .. "|" .. two
		local ok, old = pcall(vise.storage.get, "bank_enter")
		W.done = one == "" and two == "" or ok and old == W.words
		if W.done then return end
	end
	local x, y, z = nat(N.GET_ENTITY_COORDS, ped, true)
	if type(x) ~= "number" then return end
	local inside = false
	for i, v in VAULTS do
		if v.door and (x - v.door.x) ^ 2 + (y - v.door.y) ^ 2 < 3600 and SLOW.small_bank(i) then inside = inside or SLOW.in_bank(v, x, y, z) end
	end
	if not inside and SLOW.big_room_at and (x + 960) ^ 2 + (y + 1240) ^ 2 < 6400 then
		local r = SLOW.big_room_at(x, y, z)
		inside = r ~= nil and r.kind ~= "outside" and r.kind ~= "roof"
	end
	W.t = inside and W.t + step or 0.0
	if W.t < 0.5 then return end
	W.done = true
	pcall(vise.storage.set, "bank_enter", W.words)
	if LOGS then log_("first time in a bank: the two notices") end
	if Notice.words("bank_enter") ~= "" then Notice.show("bank_enter") end
	if Notice.words("bank_enter_2") ~= "" then Notice.show_next("bank_enter_2") end
end
-- RUNNING WHILE SHOOTING IN A BANK. Indoors the game moves her by its own slower "Indoors" rules (reported by the user: she could not sprint while shooting in there).
-- Flag 535 of a person tells the game to use its normal rules for the movement keys, as on the street. Found by Kerosene ("Sprint Indoors", Daniel210191, MIT). The
-- game does the rest; its indoor speeds stay. Only near the banks, and taken back when she leaves.
SLOW.GAIT = { flag = 535, ped = nil, n = 0 } :: any
function SLOW.indoors(ped: any): boolean
	local ok, id = pcall(vise.native.call, "INTERIOR::GET_INTERIOR_FROM_ENTITY", "h->i32", ped)
	return ok and type(id) == "number" and id ~= 0
end
local function gait_flag(ped: any): boolean
	local ok, on = pcall(vise.native.call, "PED::GET_PED_CONFIG_FLAG", "h,i32->b", ped, SLOW.GAIT.flag)
	return ok and on == true
end
function SLOW.gait_free(): ()
	local G = SLOW.GAIT
	local ped = G.ped
	G.ped = nil
	if ped and vise.native.handle_valid(ped) and nat(N.ENTITY_EXISTS, ped) == true and gait_flag(ped) then
		pcall(vise.native.call, "PED::SET_PED_CONFIG_FLAG", "h,i32,b->", ped, G.flag, false)
	end
end
function SLOW.gait_tick(ped: any): () -- four times a second
	local G = SLOW.GAIT
	if G.ped and G.ped ~= ped then SLOW.gait_free() end -- the other character
	local x, y, z = nil, nil, nil
	if ped and CFG.sprint_in_banks ~= false then x, y, z = nat(N.GET_ENTITY_COORDS, ped, true) end
	local near = type(x) == "number" and ((x + 960) ^ 2 + (y + 1240) ^ 2 < 3600 or require("ZED_Core/ZED_Vaults").nearest_vault(x, y, z, 40.0) ~= nil)
	-- the game's own answer, or our map of the big bank: in build .194 nothing was switched on in there, and vise.log did not say why
	local id_in = near and SLOW.indoors(ped)
	local mapped = near and SLOW.big_place ~= nil and SLOW.big_place(x, y, z) == "in"
	if near and (G.said ~= (id_in and 1 or 0) + (mapped and 2 or 0)) and (G.says or 0) < 8 then
		G.said, G.says = (id_in and 1 or 0) + (mapped and 2 or 0), (G.says or 0) + 1
		if LOGS then log_(string.format("moving in the bank: the game says indoors: %s, our map: %s, flag on already: %s", tostring(id_in), tostring(mapped), tostring(gait_flag(ped)))) end
	end
	G.inside = near and (id_in or mapped) or false
	if not G.inside then
		if G.ped then SLOW.gait_free() end
		G.no = 0 -- outside: the next visit tries again
		return
	end
	if (G.no or 0) >= 6 then return end -- the game does not take it: no more calls on this visit
	if gait_flag(ped) then return end -- on already: ours, or another mod's, which stays its own
	pcall(vise.native.call, "PED::SET_PED_CONFIG_FLAG", "h,i32,b->", ped, G.flag, true)
	local took = gait_flag(ped)
	if took then G.ped, G.no = ped, 0 else G.no = (G.no or 0) + 1 end
	G.n += 1
	if G.n <= 6 then if LOGS then log_("in the bank: normal movement rules " .. (took and "on, she can sprint while shooting" or "refused by the game")) end end
end
-- SHOOTING ON THE MOVE INDOORS, part two. With the flag on (vise.log, build .195) her legs ran while she stayed on the spot as soon as she fired from the hip
-- (video of the user: 4 m/s before the first shot, then nothing). So exactly then, and only then - inside a bank, a movement key held, firing, not aiming - her
-- speed is looked at; does she stand still, the game is asked to keep her at a run, and if that does not help either, she is moved the way she is
-- steered. The game's collisions stay: no wall is passed. As soon as one of these is over nothing of it is left.
SLOW.N_ENTITY_VELOCITY = { "0x95BE623A0D24F67E", "h,b->v3" } -- ENTITY::GET_ENTITY_SPEED_VECTOR, false = in the world
local PACE = { fire = 0.0, stuck = 0.0, way = 0, t = 0.0, said = 0 } :: any
function SLOW.pace_dir(): (number, number) -- where the player steers, on the ground, length 0 to 1
	local sx, sy = 0.0, 0.0
	if Input.device() == "pad" then sx, sy = Input.pad_axis("LX"), Input.pad_axis("LY")
	else
		sx = (Input.key_vk(0x44) and 1 or 0) - (Input.key_vk(0x41) and 1 or 0)
		sy = (Input.key_vk(0x57) and 1 or 0) - (Input.key_vk(0x53) and 1 or 0)
	end
	local len = math.sqrt(sx * sx + sy * sy)
	if len < 0.3 then return 0.0, 0.0 end
	if len > 1 then sx, sy = sx / len, sy / len end
	local _, _, rz = nat(N.CAM_ROT, 2)
	if type(rz) ~= "number" then return 0.0, 0.0 end
	if math.abs(rz) > 6.3 then rz = math.rad(rz) end
	return sx * math.cos(rz) - sy * math.sin(rz), sx * math.sin(rz) + sy * math.cos(rz)
end
function SLOW.pace_end(ped: any): ()
	if PACE.way > 0 and ped then
		pcall(vise.native.call, "PED::_CLEAR_PED_MIN_MOVE_BLEND_RATIO", "h->", ped)
	end
	PACE.way, PACE.stuck, PACE.t = 0, 0.0, 0.0
end
function SLOW.pace_tick(ped: any, dt: number): () -- every frame, inside a bank
	if not SLOW.GAIT.inside or not ped then
		if PACE.way > 0 then SLOW.pace_end(ped) end
		return
	end
	local pull = Input.key_vk(0x01) or Input.device() == "pad" and Input.pad_axis("RT") > 0.4
	PACE.fire = pull and nat(N.SHOOTING, ped) == true and 0.7 or math.max(0.0, PACE.fire - dt)
	local dx, dy = 0.0, 0.0
	if PACE.fire > 0 and not Input.focus() and not (SLOW.big_puzzle or S.mode == "drilling") then dx, dy = SLOW.pace_dir() end
	if dx == 0 and dy == 0 then
		if PACE.way > 0 or PACE.stuck > 0 then SLOW.pace_end(ped) end
		return
	end
	local speed = tonumber(nat(SLOW.N_GET_ENTITY_SPEED, ped)) or 9.0
	PACE.stuck = speed < 1.0 and PACE.stuck + dt or PACE.way < 2 and 0.0 or PACE.stuck
	if PACE.way == 0 and PACE.stuck > 0.12 then
		PACE.way, PACE.t, PACE.stuck = 1, 0.0, 0.0
		pcall(vise.native.call, "PED::SET_PED_MIN_MOVE_BLEND_RATIO", "h,f32->", ped, 2.0)
	elseif PACE.way == 1 then
		PACE.t += dt
		if PACE.t > 0.2 and PACE.stuck > 0.12 then PACE.way = 2 end
	end
	if PACE.said < 8 and PACE.way ~= PACE.told then
		PACE.told, PACE.said = PACE.way, PACE.said + 1
		if LOGS then log_(string.format("shooting on the move: %.1f m/s, %s", speed, PACE.way == 0 and "she moves by herself" or PACE.way == 1 and "the game is asked to keep her running" or "moved along the way she is steered")) end
	end
	if PACE.way == 2 then
		local v = 3.4
		local _, _, vz = nat(SLOW.N_ENTITY_VELOCITY, ped, false)
		pcall(vise.native.call, "ENTITY::SET_ENTITY_VELOCITY", "h,v3->", ped, dx * v, dy * v, type(vz) == "number" and math.clamp(vz, -5.0, 0.5) or 0.0)
	end
end
-- NO NEW UNIT WHILE THE GAME'S LIST OF THINGS IS NEARLY FULL (build .307, Props.room): a cruiser with two officers takes three places, a helicopter up to four, and some are kept for the game itself. They come a moment
-- later. Around the check of our police and not in it, that part is protected.
do
	local room_for_more, said = DeathSquad.room_for_more, 0
	DeathSquad.room_for_more = function(what: string): boolean
		local free, all = Props.room()
		if free and free < 30 then
			said += 1
			if said <= 20 then if LOGS then log_(string.format("spawn: %s waits, only %d of %d places for things of scripts are free in the game", what, free, all or 0)) end end
			return false
		end
		return room_for_more(what)
	end
end
vise.on_tick(function(dt: number)
	dt = dt or 0
	if CFG.fix_toggle_key ~= "" and SLOW.key_just(CFG.fix_toggle_key) then
		CFG.fix.enabled = not CFG.fix.enabled
		Notice.show(CFG.fix.enabled and "fixes_on" or "fixes_off")
	end
	Notice.tick(dt)
	if next(SLOW.heist.zones) ~= nil then Props.room() end -- keeps the number fresh for room_for_more below
	DeathSquad.watch(dt)
	Animation.people(dt)
	if vise.native.available() then
		local fine, err = pcall(Focus.tick, player())
		if not fine then if LOGS then log_("focus: " .. tostring(err)) end end
		pcall(SLOW.pace_tick, SLOW.watch_ped, dt)
		if SLOW.code_music then pcall(SLOW.code_music, dt) end -- the music of the code puzzle
		if SLOW.big_clock_tick then
			fine, err = pcall(SLOW.big_clock_tick, player(), dt)
			if not fine then if LOGS then log_("big bank countdown: " .. tostring(err)) end end
		end
	end
	SLOW.watch_t += dt
	if SLOW.watch_t < 0.25 then return end
	local step = SLOW.watch_t
	SLOW.watch_t = 0.0
	if not vise.native.available() then return end
	if not SLOW.heat_loaded then SLOW.load_heat() end
	SLOW.heat_t += step
	if SLOW.heat_t >= 2.0 then
		SLOW.heat_t = 0.0
		SLOW.save_heat()
	end
	local ped = player()
	SLOW.switch_t = math.max(0, SLOW.switch_t - step)
	if ped and SLOW.watch_ped and ped ~= SLOW.watch_ped then SLOW.switch_t = 30.0 end
	SLOW.watch_ped = ped or SLOW.watch_ped
	pcall(SLOW.gait_tick, ped)
	SLOW.cooldown_tick(step)
	if SLOW.first and SLOW.first.away then DeathSquad.icons_clear() else SLOW.first_look(step) end
	if ped then SLOW.law_watch(ped, step) SLOW.fell_tick(ped, step) end
	if ped and not SLOW.entered.done then SLOW.bank_enter(ped, step) end
	if ped and SLOW.first then -- here and not in the main tick: that one stands still while police models load
		local px, py, pz = nat(N.GET_ENTITY_COORDS, ped, true)
		if type(px) == "number" then SLOW.first_tick(ped, px, py, pz, step) end
	end
	if not SLOW.fixed("save_load") then SLOW.clock = nil return end
	local now = SLOW.game_time()
	if not now then
		if not SLOW.no_clock then if LOGS then log_("save-load fix: the game clock cannot be read on this VISE") end end
		SLOW.no_clock = true
		return
	end
	SLOW.history_load()
	if #SLOW.history == 0 then SLOW.record() end
	local last = SLOW.clock
	if not last then
		for _, e in SLOW.history do last = e.t end
	end
	SLOW.clock = now
	if not last then return end
	if now < last - CFG.load_rewind_seconds then
		SLOW.restore(now)
		SLOW.clear_heat() -- an older save: that robbery has not happened yet
		if SLOW.big_loaded then pcall(SLOW.big_loaded) end
	elseif SLOW.fixed("newer_save") and SLOW.switch_t > 0 and now > last + CFG.load_forward_minutes * 60 then
		SLOW.restore(now)
	end
end)
end

State.GUARD, State.save_state, State.load_state = GUARD, save_state, load_state
return State
