-- ============================================================================
-- ZED_Bank BANK STATE - what stays when a robbery is over or the game is loaded again: robbed and closed banks, cooldown, countdowns and red zones,
-- alarms and cameras that are off, crimes after a clean getaway, the kit after loading an older save; the pause during story missions.
--
--   local State = require("ZED_Core/ZED_BankState")
--   State.save_state() / State.load_state()   alarms and cameras that are off
--   State.GUARD                               the wanted cap (.on, .hold, .max)
--   State.watch()                             once at the end of ZED_Bank.luau: saves the heat, notices a loaded save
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
local Sound = require("ZED_Core/ZED_Sound")
local Hud = require("ZED_Core/ZED_Hud")
local CustomPrompt = require("ZED_Core/ZED_CustomPrompt")
local Shop = require("ZED_Core/ZED_Shop")
local CFG, N, log_, nat, player = Core.CFG, Core.N, Core.log, Core.nat, Core.player
local SLOW, S, VAULTS = Core.SLOW, Core.S, Core.VAULTS
local STATUS, HACK, ACQ, notice = Hud.STATUS, Hud.HACK, Hud.ACQ, Hud.notice
local KIT, yas_shop_close, yas_tick = Shop.KIT, Shop.yas_shop_close, Shop.yas_tick
local State = {} :: any

local GUARD = { on = false, t = 0.0, n = 0, hold = false, max = 5 }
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
		log_(string.format("robbery site of vault %d: %d, kind 0x%08X, state %s", vi, id, tonumber(kind) or 0, tostring(state)))
	end
end
function SLOW.close_bank(vi: number): ()
	if CFG.close_robbed_bank == false then return end
	local d = VAULTS[vi] and VAULTS[vi].door
	if d and (d.x + 960) ^ 2 + (d.y + 1240) ^ 2 < 3600 then return end -- the Big One manages its own closing
	if not SLOW.site_of[vi] then SLOW.site_remember(vi) end
	local id = SLOW.site_of[vi]
	if id then SLOW.close[vi] = { id = id, n = 0 } else log_("close bank " .. vi .. ": no robbery site found") end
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
				log_("close bank " .. vi .. ": site " .. c.id .. " belongs to the bank next door, left open")
			elseif kind ~= SLOW.BANK_SITE then
				log_(string.format("close bank %d: site %d is not a bank (0x%08X)", vi, c.id, kind))
			elseif before == SLOW.SITE_ROBBED then
				log_("close bank " .. vi .. ": the game has it as robbed already")
			else
				nat(SLOW.N_SITE_STATE, c.id, SLOW.SITE_ROBBED)
				local _, after = SLOW.site_info(c.id)
				log_("close bank " .. vi .. ": site " .. c.id .. " state " .. tostring(before) .. " -> " .. tostring(after))
			end
		elseif c.n >= 60 then
			SLOW.close[vi] = nil
			log_("close bank " .. vi .. ": site " .. c.id .. " did not answer, left as it is")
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
		log_("mission over: mod resumed")
		return false
	end
	if not busy or S.mode ~= "idle" or S.pending_open or next(S.robbed) ~= nil or HACK.on then return false end
	if SLOW.absolve_wait or (SLOW.clean_left or 0) > 0 or next(S.alarm_off) ~= nil or next(S.footage_off) ~= nil then return false end
	SLOW.paused = true
	log_("mission active: mod paused")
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
	SLOW.witness = nil
	table.clear(SLOW.evac)
	pcall(Sound.timer_stop)
	pcall(Sound.alarm_stop)
	if out > 0 then log_("clean-up: a story mission starts, the police units of " .. out .. " bank(s) are taken away") end
	if GUARD.hold then
		GUARD.hold = false
		nat(N.SET_MAX_WANTED, GUARD.max)
	end
	if GUARD.on then
		GUARD.on = false
		pcall(vise.storage.set, "alarm_guard", 0)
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
	if #gone > 0 then log_("getaway: police call-out(s) removed: " .. table.concat(gone, ", ")) end
	if not SLOW.LOGQ or #gone > 0 then
		log_("getaway: witnesses and crimes cleared (" .. why .. "); in a crime area " .. before .. " -> " .. areas())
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
	log_("timer expired with her outside the red zone of bank " .. vi .. ": no stars for this alarm (she had " .. SLOW.out.base .. ")")
end
function SLOW.getaway_end(why: string): ()
	local O = SLOW.out
	if not O then return end
	SLOW.out = nil
	nat(N.SET_MAX_WANTED, O.max)
	log_(string.format("getaway: stars possible again (%s), taken back %d time(s)", why, O.taken))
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

-- The very first bank. It unlocks the breaching charge for the big bank, and is saved, only when all of this is done, with any of the eight banks:
--   1. the vault is drilled open        2. the timer has run out (the alarm rings; without the security PC there is no timer, it rings at once)
--   3. CFG.first_bank_kills of OUR officers are dead, the helicopter's pilot counts as one (shot down = he is dead)
--   4. a clean getaway: out of the bank's red zone with no stars for FIRST_CALM seconds
-- Dying, being arrested, an older save, or the police going home before enough of them are dead: it does not count, the next robbery can.
-- Switching between Jason and Lucia is fine: the getaway waits while the other one is played and goes on with the one who drilled the vault.
local FIRST_CALM = 5.0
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
	SLOW.first = { vi = vi, calm = 0.0, stars = 0, ped = player(), who = nat(N.WHO), new = 0.0, away = false, rang = rang, gone = 0.0 }
	SLOW.killed.off = false
	log_(string.format("first bank: vault %d is open; still to do: %s%d officers, getaway", vi, rang and "" or "the timer has to run out, ",
		math.max(0, SLOW.first_need() - SLOW.killed.n)))
end
function SLOW.first_fail(why: string): ()
	if not SLOW.first then return end
	SLOW.first = nil
	SLOW.killed.n, SLOW.killed.off = 0, true
	table.clear(SLOW.killed.inside)
	log_("first bank: failed (" .. why .. "), it does not count")
end
-- our dead officers: n = since the alarm rang, who = every one is counted once
SLOW.killed = { n = 0, who = {} :: { [any]: boolean }, t = 0.0, inside = {} :: { [number]: boolean } } -- inside[bank] = its officers have map icons
function SLOW.first_need(): number
	return if CFG.zone_patrol_enabled then math.max(0, math.floor(tonumber(CFG.first_bank_kills) or 3)) else 0
end
function SLOW.first_dead(ped: any): ()
	local K = SLOW.killed
	if ped == nil or K.who[ped] or not (SLOW.charge_shop and SLOW.charge_shop.wanted()) then return end
	K.who[ped] = true
	if K.off then return end -- that robbery has failed already
	K.n += 1
	if K.n == SLOW.first_need() then K.full = 4.0 end -- "3/3 officers" stays that long
	if K.n <= SLOW.first_need() then log_(string.format("first bank: officer killed, %d of %d", K.n, SLOW.first_need())) end
end
local function dead(ent: any): boolean
	if ent == nil then return false end
	local ok, yes = pcall(vise.native.call, "ENTITY::IS_ENTITY_DEAD", "h->b", ent)
	return ok and yes == true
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
-- the alarm of a bank rings. True when the notice about the officers is shown (she is in the bank's zone).
function SLOW.first_told(vi: number, x: number, y: number): boolean
	local C = SLOW.charge_shop
	return C ~= nil and C.wanted() and SLOW.killed.n < SLOW.first_need() and SLOW.small_bank(vi) and SLOW.in_zone(vi, x, y)
end
function SLOW.in_zone(vi: number, x: number, y: number): boolean
	local cx, cy, _, r = SLOW.redzone_coords(vi)
	return (x - cx) ^ 2 + (y - cy) ^ 2 <= r * r
end
-- she steps into the red zone of a small bank, with or without a new alarm: the officers' map icons show from this moment
function SLOW.zone_entered(vi: number): ()
	if SLOW.killed.inside[vi] or not SLOW.small_bank(vi) then return end
	SLOW.killed.inside[vi], SLOW.killed.t = true, 1.0
	log_("assigned officers: she entered the red zone of bank " .. vi .. ", map icons on")
end
-- again = it rang before and she walks back into the red zone now: she was outside when the time ran out, from here on it is the same as inside
function SLOW.first_alarm(vi: number, x: number, y: number, again: boolean): ()
	if not SLOW.small_bank(vi) then return end
	SLOW.cold_start(vi)
	local F = SLOW.first
	if F and F.vi == vi and not F.rang then
		F.rang = true
		log_("first bank: the time is up, the police are coming")
	end
	if again and SLOW.killed.inside[vi] then return end -- she knows already
	if not F and not again then SLOW.killed.off = false end
	SLOW.killed.t = 1.0 -- the icons at the next look, not half a second later
	SLOW.killed.inside[vi] = if SLOW.in_zone(vi, x, y) then true else nil -- the map icons of the officers (every robbery) only show when she was in the bank's zone at that moment
	if again and SLOW.killed.inside[vi] then log_("assigned officers: she entered the red zone of bank " .. vi .. ", map icons on") end
	if not SLOW.first_told(vi, x, y) or SLOW.killed.off then return end -- the notice: first bank only
	local ok, id = pcall(function() return (vise :: any).gameui.notice("tip", "", Hud.TEXT.trouble, nil, 8) end)
	if not (ok and type(id) == "number") then notice("", Hud.TEXT.trouble) end
	log_("first bank: told her to kill the assigned officers")
end

-- RED MAP ICONS for the assigned officers (not for the helicopter, it has its own icon): on every one of them until he is dead or gone,
-- also after enough of them are dead and after the getaway, when the time ran out with her in the bank's zone (SLOW.killed.inside[bank]).
-- 1. the picture Hud.LOOK.officer_image (bounty.png) as a map icon of our own: VISE's map.sprite_add + map.style_add, a blip at his place that is moved
--    along with him. Its parent style decides WHERE the game draws it: VISE's default one (safehouse) also put it into the picture of the world near her
--    (build .66), so it is the police style of the helicopter's icon, which is only on the map.
-- 2. when VISE or the game does not take that, the game's own red person. The way Kerosene
-- (ACDevkit, visuals.cpp) makes them, seen on the screen there: blip_style_heat_vehicle (dark red, stays) + the person icon, made at his place, then tied
-- to him. An own red map style of VISE on top of the police style was accepted by the game and never drew (build .64, vise.log 2026-12-30).
SLOW.assigned = {} :: { [any]: any } -- officer = { id, tied, t, tries }
local function blip_away(id: number): ()
	local b = buffer.create(4)
	buffer.writei32(b, 0, id)
	pcall(vise.native.call, "MAP::REMOVE_BLIP", "buf->", b)
end
-- MAP::DOES_BLIP_EXIST does not answer for these (see the helicopter's icon): one that is gone has no place
local function blip_there(id: number): boolean
	local ok, x, y = pcall(vise.native.call, "MAP::GET_BLIP_COORDS", "i32->v3", id)
	return ok and type(x) == "number" and (x ~= 0 or y ~= 0)
end
function SLOW.assigned_clear(): ()
	for _, B in pairs(SLOW.assigned) do if B.id then blip_away(B.id) end end
	table.clear(SLOW.assigned)
end
-- the style with our picture, nil = not to be had
local function picture_style(): number?
	local A = SLOW.assigned_look
	if not A then A = { tries = 0 } SLOW.assigned_look = A end
	if A.style or A.tries >= 3 or (Hud.LOOK.officer_image or "") == "" then return A.style end
	A.tries += 1
	local ok, sprite, why = pcall(function() return (vise :: any).gameui.map.sprite_add("zed_officer", { image = Hud.LOOK.officer_image, frame = "none" }) end)
	if not ok or type(sprite) ~= "number" or sprite <= 0 then
		log_("assigned officers: " .. Hud.LOOK.officer_image .. " cannot be a map icon (" .. tostring(if ok then why else sprite) .. ")")
		return nil
	end
	local ok2, style, why2 = pcall(function() return (vise :: any).gameui.map.style_add("zed_officer", { parent = Hud.LOOK.officer_parent, sprite = sprite, sprite_color = 0xFFFFFF, size = Hud.LOOK.officer_size }) end)
	if not ok2 or type(style) ~= "number" or style <= 0 then
		log_("assigned officers: no map style with the picture (" .. tostring(if ok2 then why2 else style) .. ")")
		return nil
	end
	A.style = style
	log_("assigned officers: " .. Hud.LOOK.officer_image .. " is their map icon")
	return style
end
-- the name on the pause map
local function blip_name(id: number): ()
	if not SLOW.officer_key then
		local ok, key = pcall(function() return (vise :: any).gameui.text_key(Hud.TEXT.officer_name) end)
		SLOW.officer_key = if ok and type(key) == "number" then key else 0
	end
	if SLOW.officer_key ~= 0 then pcall(vise.native.call, "MAP::_BLIP_SET_TEXT_BY_HASH", "i32,u32->", id, SLOW.officer_key) end
end
local function assigned_make(ped: any, B: any, tie: boolean): ()
	-- first take away the debug label's police icon: two on one officer, and removing one took both
	local other = SLOW.responding_unit_blips and SLOW.responding_unit_blips[ped]
	if other then blip_away(other) SLOW.responding_unit_blips[ped] = nil end
	B.id, B.tied, B.t = nil, false, 0.0
	B.tries += 1
	local x, y, z = nat(N.GET_ENTITY_COORDS, ped, true)
	if type(x) ~= "number" then return end
	local own = if B.tries <= 1 then picture_style() else nil -- taken away once: the game's own icon the next time
	if own then
		local ok, id = pcall(vise.native.call, SLOW.N_BLIP_ADD_FOR_COORDS[1], SLOW.N_BLIP_ADD_FOR_COORDS[2], own, x, y, z)
		if ok and type(id) == "number" and id > 0 then
			B.id = id
			blip_name(id)
			log_("assigned officers: map icon " .. id .. " with the picture, moved along with him")
			return
		end
		log_("assigned officers: no map icon with the picture: " .. tostring(id))
	end
	local function make(): number?
		local ok, id = pcall(vise.native.call, SLOW.N_BLIP_ADD_FOR_COORDS[1], SLOW.N_BLIP_ADD_FOR_COORDS[2], Hud.LOOK.officer_style, x, y, z)
		if not ok or type(id) ~= "number" or id <= 0 then
			log_("assigned officers: no map icon: " .. tostring(id))
			return nil
		end
		pcall(vise.native.call, SLOW.N_SET_BLIP_SPRITE[1], SLOW.N_SET_BLIP_SPRITE[2], id, Hud.LOOK.officer_icon, true)
		if Hud.LOOK.officer_size ~= 1.0 then pcall(vise.native.call, SLOW.N_SET_BLIP_SCALE[1], SLOW.N_SET_BLIP_SCALE[2], id, Hud.LOOK.officer_size) end
		return id
	end
	B.id = make()
	if B.id and tie then
		local ok, id = pcall(vise.native.call, SLOW.N_BLIP_SET_ATTACHED_ENTITY[1], SLOW.N_BLIP_SET_ATTACHED_ENTITY[2], B.id, ped, 0x48C76438, 0, true)
		if ok and type(id) == "number" and id > 0 then
			B.id, B.tied = id, true
		elseif not blip_there(B.id) then
			B.id = make() -- the failed tie took it along
		end
	end
	if B.id then blip_name(B.id) end
	log_(string.format("assigned officers: red map icon %s, %s (try %d)", tostring(B.id), if B.tied then "tied to him" else "moved along with him", B.tries))
end
-- ten times a second: icons that are not tied are moved, ones that the game took away are made again
local function assigned_follow(dt: number): ()
	for ped, B in pairs(SLOW.assigned) do
		B.t += dt
		if B.id and not B.tied then
			local x, y, z = nat(N.GET_ENTITY_COORDS, ped, true)
			if type(x) == "number" then pcall(vise.native.call, SLOW.N_SET_BLIP_COORDS[1], SLOW.N_SET_BLIP_COORDS[2], B.id, x, y, z) end
		end
		if B.t >= 1.0 then
			B.t = 0.0
			if (not B.id or not blip_there(B.id)) and B.tries < 4 then
				if B.id then log_("assigned officers: the game took map icon " .. B.id .. " away") end
				assigned_make(ped, B, false)
			end
		end
	end
end
local function assigned_tick(): ()
	local inside = SLOW.killed.inside
	if next(inside) == nil or SLOW.paused then
		if next(SLOW.assigned) ~= nil then SLOW.assigned_clear() end
		return
	end
	local units = {} :: { [number]: boolean }
	local here = {} :: { [any]: boolean }
	for _, list in { SLOW.heist.zones, SLOW.heist.responses } do
		for _, Z in pairs(list) do
			if not Z.big_one and inside[Z.i] then
				units[Z.i] = true
				local pilot = Z.helicopter and Z.helicopter.pilot
				for _, O in ipairs(Z.officers or {}) do if O.ped then here[O.ped] = true end end
				for _, ped in ipairs(Z.cops or {}) do here[ped] = true end
				if pilot then here[pilot] = nil end
			end
		end
	end
	for ped in pairs(here) do
		if SLOW.killed.who[ped] or nat(N.ENTITY_EXISTS, ped) ~= true or dead(ped) then here[ped] = nil end
	end
	for vi in pairs(inside) do if not units[vi] then inside[vi] = nil end end -- all of them have gone home
	for ped, B in pairs(SLOW.assigned) do
		if not here[ped] then
			if B.id then blip_away(B.id) end
			SLOW.assigned[ped] = nil
		end
	end
	for ped in pairs(here) do
		if not SLOW.assigned[ped] then
			SLOW.assigned[ped] = { tries = 0 }
			assigned_make(ped, SLOW.assigned[ped], true)
		end
	end
end
function SLOW.first_look(dt: number): ()
	local C, K, T = SLOW.charge_shop, SLOW.killed, SLOW.heist
	K.full = math.max(0, (K.full or 0) - dt)
	if not C or not C.wanted() then -- the first bank is done: only the icons are left to look after
		K.t += dt
		if K.t >= 0.5 then
			K.t = 0.0
			assigned_tick()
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
				for _, O in ipairs(Z.officers or {}) do if not K.who[O.ped] and dead(O.ped) then SLOW.first_dead(O.ped) end end
				for _, ped in ipairs(Z.cops or {}) do if not K.who[ped] and dead(ped) then SLOW.first_dead(ped) end end
				local H = Z.helicopter
				if H and H.pilot and H.vehicle and not K.who[H.pilot] and (dead(H.pilot) or dead(H.vehicle)) then SLOW.first_dead(H.pilot) end
			end
		end
	end
	assigned_tick()
end
function SLOW.first_tick(ped, x: number, y: number, z: number, dt: number): ()
	local F = SLOW.first
	if not F then return end
	local who = nat(N.WHO)
	local robber = if who and F.who then who == F.who else ped == F.ped
	if not robber then
		if not F.away then log_("first bank: switched to the other character, the getaway waits") end
		F.away, F.new = true, 0.0
		return
	end
	if F.away then
		-- back again: the game gives him or her a new body, wait until it is the same one for 2 seconds
		F.new = if ped == F.ped then F.new + dt else 0.0
		F.ped = ped
		if F.new < 2.0 then return end
		F.away, F.new, F.calm, F.x, F.stars = false, 0.0, 0.0, nil, 0
		log_("first bank: back with the one who robbed it, the getaway goes on")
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
	if stars > 0 and not F.chased then
		F.chased = true
		log_("first bank: wanted, she has to lose the stars")
	end
	if not F.rang then F.calm = 0.0 return end -- set by the alarm (ZED_RuntimeAlarms.luau)
	if SLOW.killed.n < SLOW.first_need() then
		F.calm = 0.0
		-- are any of our police left for this bank? They go home some time after the red zone is over.
		local here = SLOW.heist.zones[F.vi] ~= nil or SLOW.heist.responses[F.vi] ~= nil
		F.gone = if here then 0.0 else F.gone + dt
		if F.gone >= 15.0 then SLOW.first_fail(string.format("the police are gone, only %d of %d officers killed", SLOW.killed.n, SLOW.first_need())) end
		return
	end
	local cx, cy, _, r = SLOW.redzone_coords(F.vi)
	local out = SLOW.to(VAULTS[F.vi], "leave", x, y, z) > CFG.leave_radius and (x - cx) ^ 2 + (y - cy) ^ 2 > r * r
	F.calm = if out and stars == 0 then F.calm + dt else 0.0
	if F.calm < FIRST_CALM then return end
	SLOW.first = nil
	log_("first bank: successful getaway (" .. (if F.chased then "lost the stars" else "never wanted") .. ")")
	pcall(SLOW.charge_shop.earned)
end

-- COLD TRAIL: stars that a bank robbery gave her can stay for good although nobody is after her any more (vise.log 2026-12-30, build .71: all our police
-- gone, over two minutes later still wanted; she had switched character in between). When none of our units is left, she is away from the bank and the
-- game counts no police after her (or none that know where she is) for CFG.wanted_cold_seconds, the stars go. Only for stars of the eight small banks.
-- What GTA VI calls heat (the search area and red stars after the wanted stars) is the game's own; no native ends it.
N.LAW_PURSUERS = { "0x6CD3654A4EA32D06", "h->u32" }
N.LAW_AWARE = { "0xCCDE4ED762A365A5", "h->b" }
SLOW.cold = nil :: any
function SLOW.cold_start(vi: number): () -- its alarm rings, stars from now on are this robbery's
	SLOW.cold = { vi = vi, who = nat(N.WHO), t = 0.0, none = 0.0, say = 0.0, tries = 0 }
end
function SLOW.cold_tick(ped, x: number, y: number, z: number, dt: number): ()
	local C = SLOW.cold
	if not C or SLOW.paused or (tonumber(CFG.wanted_cold_seconds) or 0) <= 0 then return end
	if C.who and nat(N.WHO) ~= C.who then return end -- the other one is played, these are not his or her stars
	local stars = tonumber(nat(N.GET_WANTED, ped))
	if not stars then return end
	if stars == 0 then
		C.none += dt
		if C.none >= 60.0 then SLOW.cold = nil end
		return
	end
	C.none = 0.0
	local units = 0
	for _, list in { SLOW.heist.zones, SLOW.heist.responses } do
		for _, Z in pairs(list) do
			if not Z.retreating and not Z.big_one then units += 1 end -- a red zone still running
			for _, O in ipairs(Z.officers or {}) do if O.ped and not O.down and nat(N.ENTITY_EXISTS, O.ped) == true and not dead(O.ped) then units += 1 end end
			if Z.helicopter and not Z.helicopter.down then units += 1 end
		end
	end
	local far = SLOW.to(VAULTS[C.vi], "leave", x, y, z)
	local pursuers, aware = tonumber(nat(N.LAW_PURSUERS, ped)), nat(N.LAW_AWARE, ped)
	local cold = units == 0 and far > CFG.leave_radius and nat(N.SHOOTING, ped) ~= true and (pursuers == 0 or aware == false)
	C.t = if cold then C.t + dt else 0.0
	C.say -= dt
	if C.say <= 0 and units == 0 then
		C.say = 15.0
		log_(string.format("cold trail: %d stars, police after her %s, somebody knows where she is %s, %.0f m from the bank, cold for %.0f of %.0f s", stars,
			tostring(pursuers), tostring(aware), far, C.t, CFG.wanted_cold_seconds))
	end
	if C.t < CFG.wanted_cold_seconds then return end
	C.t = CFG.wanted_cold_seconds - 5.0 -- should they stay: once more in 5 s
	C.tries += 1
	nat(N.CLEAR_WANTED, ped)
	local left = tonumber(nat(N.GET_WANTED, ped)) or 0
	log_(string.format("cold trail: nobody is after her any more, stars taken away: %d -> %d (try %d)", stars, left, C.tries))
	if left == 0 then SLOW.clean_crimes(ped, "the trail is cold") end
	if C.tries >= 6 then SLOW.cold = nil end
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
		log_(string.format("heist timer: saved duration %s s -> CFG.heist_seconds %s s; active countdown rebased",
			tostring(h.timer_duration or "legacy"), tostring(CFG.heist_seconds)))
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
		log_(string.format("red-zone timer: saved duration %s s -> CFG.red_zone_seconds %s s; active zones rebased",
			tostring(h.red_zone_duration or "legacy"), tostring(CFG.red_zone_seconds)))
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
	T.vi, T.focus, T.guard_bank = nil, nil, nil
	SLOW.first_fail("an older save was loaded")
	SLOW.cold = nil
	table.clear(SLOW.evac)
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
	log_("save-load fix: kit set to " .. best.charges .. " charges")
end
-- every purchase and use is written down with its game time, the moment it happens
local plain_save_kit = Shop.save_kit
Shop.save_kit = function()
	plain_save_kit()
	SLOW.record()
end
SLOW.watch_t, SLOW.heat_t, SLOW.switch_t = 0.0, 0.0, 0.0
function State.watch(): () -- once, at the end of ZED_Bank.luau: this tick has to run after the main one
vise.on_tick(function(dt: number)
	dt = dt or 0
	if CFG.fix_toggle_key ~= "" and SLOW.key_just(CFG.fix_toggle_key) then
		CFG.fix.enabled = not CFG.fix.enabled
		notice("ZED_BankHeist", CFG.fix.enabled and "Fixes on" or "Fixes off")
	end
	if next(SLOW.assigned) ~= nil then
		SLOW.follow_t = (SLOW.follow_t or 0.0) + dt
		if SLOW.follow_t >= 0.1 and vise.native.available() then
			assigned_follow(SLOW.follow_t)
			SLOW.follow_t = 0.0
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
	SLOW.cooldown_tick(step)
	if SLOW.first and SLOW.first.away then SLOW.assigned_clear() else SLOW.first_look(step) end
	if ped and (SLOW.first or SLOW.cold) then -- here and not in the main tick: that one stands still while police models load
		local px, py, pz = nat(N.GET_ENTITY_COORDS, ped, true)
		if type(px) == "number" then
			SLOW.first_tick(ped, px, py, pz, step)
			SLOW.cold_tick(ped, px, py, pz, step)
		end
	end
	if not SLOW.fixed("save_load") then SLOW.clock = nil return end
	local now = SLOW.game_time()
	if not now then
		if not SLOW.no_clock then log_("save-load fix: the game clock cannot be read on this VISE") end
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
	elseif SLOW.fixed("newer_save") and SLOW.switch_t > 0 and now > last + CFG.load_forward_minutes * 60 then
		SLOW.restore(now)
	end
end)
end

State.GUARD, State.save_state, State.load_state = GUARD, save_state, load_state
return State
