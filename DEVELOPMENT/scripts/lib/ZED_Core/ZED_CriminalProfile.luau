--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]]
-- ============================================================================
-- ZED_Bank CRIMINAL PROFILE - the game's own criminal profile of Jason and Lucia: read it, give points, keep it from Irredeemable. The one file that touches it.
--
--   local Profile = require("ZED_Core/ZED_CriminalProfile")
--   Profile.who()                      the character that is played, or nil when it is neither of the two       Profile.who("lucia") = her, whoever is played
--   Profile.score(who?)                -100 to 10, nil = the game does not say            who = left out: the one that is played (in all of these)
--   Profile.level(who?)                "Professional" (above -11), "Hardened" (above -41), "Violent" (above -71), "Psycho" or "Irredeemable"
--   Profile.irredeemable(who?)         true / false
--   Profile.reward(points, title)      points towards Professional, 10 at most, with its message. false = none given (full, Irredeemable, or the game does not take them)
--   Profile.capped()                   true = right now she cannot become Irredeemable
--   Profile.cap(robbing, setting)      once, while loading: NEVER IRREDEEMABLE FOR THIS ROBBERY. robbing(x, y, z) -> on, near: is she at it, is she close enough to look ten times a
--                                      second. setting = the switch in ZED_Settings.luau. The big bank does it in ZED_BigBank.luau; another bank only needs a call like that.
-- ============================================================================
local Core = require("ZED_Core/ZED_Core")
local Notice = require("ZED_Core/ZED_Notice")
local CFG, N, nat, log_, SLOW, LOGS = Core.CFG, Core.N, Core.nat, Core.log, Core.SLOW, Core.LOGS
local Profile = {} :: any

-- The score and the condition are two things (found by Kerosene, research/temperament and research/criminal, checked in the game there): Psycho is the lowest score, -71 to -100.
-- Irredeemable is no score but condition 3, which the game keeps for good; 0 = normal, 1 and 2 = a cracked Psycho.
N.PRO_WHO = { "0x726FFB7950D1EB82", "->u32" }
N.PRO_GET = { "0xDBC5FD94E329B1B7", "u32->f32" } -- PLAYER::_GET_STORY_CHARACTER_TEMPERAMENT_VALUE
N.PRO_SET = { "0x4FA3A918D3A62600", "u32,f32->" } -- _SET_.._VALUE
N.PRO_BROKEN = { "0x8E7E5529D775CC9F", "u32->i32" } -- _GET_.._CONDITION
N.PRO_BREAK = { "0xB99BA0E3611EFFBB", "i32,i32->" } -- _SET_.._CONDITION
local JASON, LUCIA = vise.joaat("jason"), vise.joaat("lucia")
local IRREDEEMABLE = 3

function Profile.who(name: string?): number?
	if name == "jason" then return JASON end
	if name == "lucia" then return LUCIA end
	local who = nat(N.PRO_WHO)
	if name ~= nil or who ~= JASON and who ~= LUCIA then return nil end
	return who
end
function Profile.score(who: number?): number?
	who = who or Profile.who()
	local score = who and nat(N.PRO_GET, who)
	if type(score) ~= "number" or score ~= score then return nil end
	return score
end
local function condition(who: number): number? -- not with nat: it is asked again right after it was set
	local ok, c = pcall(vise.native.call, N.PRO_BROKEN[1], N.PRO_BROKEN[2], who)
	return ok and type(c) == "number" and c or nil
end
function Profile.irredeemable(who: number?): boolean
	who = who or Profile.who()
	return who ~= nil and (condition(who) or 0) >= IRREDEEMABLE
end
function Profile.level(who: number?): string?
	who = who or Profile.who()
	local score = Profile.score(who)
	if not score then return nil end
	if Profile.irredeemable(who) then return "Irredeemable" end
	if score > -11 then return "Professional" end
	if score > -41 then return "Hardened" end
	return score > -71 and "Violent" or "Psycho"
end

-- Points for a clean getaway. Adapted (changed) from Bank Heist Mod v1.1.0 by SIEMIPIER.
function Profile.reward(points: any, title: string): boolean
	points = tonumber(points) or 0
	if points <= 0 then return false end
	local who = Profile.who()
	local old = Profile.score(who)
	if not who or not old or old >= 10 or Profile.irredeemable(who) then return false end
	nat(N.PRO_SET, who, math.min(10, old + points))
	local new = nat(N.PRO_GET, who)
	if LOGS then log_(string.format("criminal profile (%s): %.1f -> %s", title, old, tostring(new))) end
	if type(new) == "number" and new > old then
		Notice.show("profile", math.max(1, math.floor(new - old + 0.5)))
		return true
	end
	return false
end

-- NEVER IRREDEEMABLE (wished by the user, build .241). The score may fall as it likes, only condition 3 is taken back to what it was, within a tenth of a second. From the moment she is at
-- it, through the whole escape however far and long, until she has had no star for 30 seconds in a row. Then the game decides again, and every new step into the red zone or the building
-- begins it again. was[who] = the condition before; a 3 that she brought along, and everything in a mission of the story, is left alone.
local caps = {} :: { any }
local told = 0
function Profile.capped(): boolean
	for _, C in caps do if C.on then return true end end
	return false
end
local function look(C: any, dt: number): ()
	C.t += dt
	if C.t < (C.near and 0.1 or 1.0) then return end
	local step = C.t
	C.t = 0.0
	if CFG[C.setting] == false or SLOW.paused or not vise.native.available() then
		C.on, C.left = false, 0.0
		table.clear(C.was)
		return
	end
	local ped = Core.player()
	local x, y, z = nil :: any, nil :: any, nil :: any
	if ped then x, y, z = nat(N.GET_ENTITY_COORDS, ped, true) end
	if type(x) ~= "number" then return end
	local on, close = C.robbing(x, y, z)
	if on then C.on, C.left = true, 30.0
	elseif C.on then
		C.left = if (tonumber(nat(N.GET_WANTED, ped)) or 0) > 0 then 30.0 else C.left - step
		C.on = C.left > 0.0
	end
	C.near = close or C.on
	if not C.near then
		table.clear(C.was)
		return
	end
	local who = Profile.who()
	local now = who and condition(who)
	if not who or not now then return end
	local was = C.was[who]
	if now < IRREDEEMABLE then
		C.was[who], C.late = now, 0.0
	elseif was == nil then
		C.was[who] = now
		if LOGS then log_("criminal profile: Irredeemable already before the robbery, left as it is") end
	elseif was < IRREDEEMABLE then
		if C.on then
			local ok, why = pcall(vise.native.call, N.PRO_BREAK[1], N.PRO_BREAK[2], who, was)
			told += 1
			local new = condition(who)
			if told <= 10 then if LOGS then log_(string.format("criminal profile: the game made her Irredeemable, back to Psycho (condition %d -> %s, accepted=%s)", now, tostring(new), ok and "true" or tostring(why))) end end
		else -- close to it, but not at it (yet): 10 seconds for the alarm to come
			C.late += step
			if C.late > 10.0 then C.was[who] = now end
		end
	end
end
function Profile.cap(robbing: any, setting: string): ()
	caps[#caps + 1] = { robbing = robbing, setting = setting, t = 0.0, on = false, near = false, left = 0.0, late = 0.0, was = {} }
end
Core.each_frame(function(dt: number)
	for _, C in caps do
		local ok, why = pcall(look, C, dt)
		if not ok and not C.failed then
			C.failed = true
			if LOGS then log_("criminal profile: " .. tostring(why)) end
		end
	end
end)
return Profile
