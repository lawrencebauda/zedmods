--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]]
-- ============================================================================
-- ZED_Bank NPC - how everybody in the banks behaves: customers, tellers, office workers, guards, witnesses. All of it is in this file, the others call it.
-- NOT here: our police units, they have their own (ZED_DeathSquad.luau).
--
--   local NPC = require("ZED_Core/ZED_NPC")
-- 1. FOR EVERYBODY
--   NPC.ok(npc) / alive(npc)         there / there and not dead          NPC.down(npc)      dead, down, knocked out  NPC.falls(npc)   falling or on the floor
--   NPC.in_scenario(npc)             sits or stands in a pose of the game      NPC.fleeing(npc)       NPC.let_go(npc)   ends it softly
--   NPC.go(npc, x, y, z, pace)       walks there, around the furniture        NPC.guard_hunt(...)   a guard after the alarm: fights, searches, goes back
--   From one thing to the next without a jump: Animation.act in ZED_Animation.luau
-- 2. THE EIGHT SMALL BANKS
--   NPC.evacuate(bank)               the alarm went off: customers flee, tellers duck or flee, guards fight          NPC.evac[bank]   nil = nothing going on
--   NPC.evac_tick(dt)                every tick                          NPC.guards_tick(ped, x, y, z, stars, dt)   the guards after the alarm
-- 3. WITNESSES
--   NPC.witness_tick(ped, dt)        true = the bank's alarm may ring    NPC.witness         the case that is running, nil = nobody
-- 4. THE BIG BANK
--   NPC.big_one(E)                   once, from ZED_BigBank.luau. Then:
--   NPC.tick(...) / eye_tick(...)    every tick: who is there, walks, sits / what they notice          NPC.CROWD.live   everybody who is there now
--   NPC.eye_alarm(ped, why, text, who)   sets off the alarm              NPC.eye_reset("why")   back to normal        NPC.eye_zone(x, y, z)   may she be here?
--   NPC.EYE                          what they know: .alarm .who .count  NPC.EYE_FREE        rooms where she may be
--
-- Switches in ZED_Settings.luau: civilian_* (small banks), wander_customers, ped_voices, guard_* (big_one). Places of the people: ZED_BigData.luau.
-- GTA VI + VISE only (no GTA V / FiveM); see AI_MODDING_CONTEXT.md. Parts adapted (changed) from Bank Heist Mod by SIEMIPIER
-- (https://github.com/SIEMIPIER/Bank-Heist-Mod).
-- ============================================================================
local Core = require("ZED_Core/ZED_Core")
local LOGS = Core.LOGS -- ZED_Logs.luau is there
local Props = require("ZED_Core/ZED_Props") -- every object of the mod: made, moved and deleted only there
local Notice = require("ZED_Core/ZED_Notice")
local Animation = require("ZED_Core/ZED_Animation")
local DeathSquad = require("ZED_Core/ZED_DeathSquad")
local Hud = require("ZED_Core/ZED_Hud")
local Input = require("ZED_Core/ZED_Input")
local NpcDirector = require("npc_director") -- VISE standard library; verified in v1.2.1
local CFG, N, log_, nat, dist, player = Core.CFG, Core.N, Core.log, Core.nat, Core.dist, Core.player
local SLOW, S, VAULTS = Core.SLOW, Core.S, Core.VAULTS
local NPC = {} :: any

-- ===== 1. FOR EVERYBODY =====
-- NEVER ask TASK::IS_PED_IN_WRITHE (0xD91829BF21492ADE) or PED::GET_PED_BONE_COORDS (0xBF1794B1E83F8039) about other people: both crashed the game.
function NPC.ok(e: any): boolean
	return e ~= nil and vise.native.handle_valid(e) and nat(N.ENTITY_EXISTS, e) == true
end
local function dead(e: any): any -- nil = the game did not answer
	local ok, yes = pcall(vise.native.call, "ENTITY::IS_ENTITY_DEAD", "h->b", e)
	return if ok then yes == true else nil
end
function NPC.alive(e: any): boolean return type(e) == "string" and NPC.ok(e) and dead(e) == false end
-- knocked out: the game leaves him at health 10 and calls him neither dead nor incapacitated. An order would make him stand up again.
function NPC.knocked(e: any): boolean
	local ok, health = pcall(vise.native.call, "ENTITY::GET_ENTITY_HEALTH", "h->i32", e)
	return ok and type(health) == "number" and health > 0 and health <= 10
end
function NPC.down(e: any): boolean return NPC.ok(e) and (dead(e) == true or nat(N.INCAPACITATED, e) == true or NPC.knocked(e)) end
-- JASON AND LUCIA, whichever of them is not played just now (reported by the user, vise.log of build .247: Jason stood in bank 3 and was sent out like a customer). Nobody of the bank, so no
-- order, no evacuation, no witness. By their models (VISE: player-swap-and-mods-1.0.2.1.md, trainer.cpp), so it also holds after switching from one to the other.
NPC.HEROES = {} :: { [string]: string }
for model, name in { ["0xFBF1DAE41545B75D"] = "Jason", ["0xB7431D4F0C0A634F"] = "Jason", ["0x6B13B6B43F959856"] = "Lucia", ["0xA6B910D64A400959"] = "Lucia" } do NPC.HEROES[Core.model_key(model)] = name end
function NPC.hero(e: any): string? -- "Jason", "Lucia" or nil
	local model = nat(N.GET_ENTITY_MODEL, e)
	return model ~= nil and NPC.HEROES[Core.model_key(model)] or nil
end
function NPC.falls(e: any): boolean return nat({ "0xA7E3A4AAB81B1688", "h->b" }, e) == true end -- PED::IS_PED_RAGDOLL
-- SHOT DOWN BUT AWAKE: he lies wounded, holds himself and tries to crawl away. The game calls him neither incapacitated nor ragdoll nor fighting then, only "fleeing", and every order (fight,
-- go and look, take a pistol) makes him begin his animation again (reported by the user, vise.log of build .235: guard 18, orders 2 to 5). So: he was on the floor once, does not fight
-- and hardly moves = he lies there. Three looks in a row faster than a slow walk, or fighting again = he is up.
-- NOT PED::_IN_DOWNED_MOTION_STATE: its name is a guess, and a question like it (IS_PED_IN_WRITHE) has crashed the game.
-- G = the memory about this guard. Call it with every look, also while he falls.
function NPC.fell(G: any): () G.fell, G.fell_told, G.lies, G.runs = true, nil, nil, 0 end -- he is falling, or down: what he does after that is looked at anew
function NPC.wounded(e: any, G: any, her: any): boolean
	if NPC.falls(e) or nat(N.INCAPACITATED, e) == true then
		NPC.fell(G)
		return true
	end
	if not G.fell then return false end
	local ok, on = pcall(vise.native.call, "PED::IS_PED_IN_COMBAT", "h,h->b", e, her)
	local speed = tonumber(nat(SLOW.N_GET_ENTITY_SPEED, e)) or 0.0
	G.runs = speed > 0.9 and (G.runs or 0) + 1 or 0
	if ok and on == true and speed > 0.9 or G.runs >= 3 then
		G.fell, G.lies = nil, nil
		return false
	end
	-- not "fleeing" and he may only have been punched over: he gets one order; if he still lies there after it he is wounded as well
	if NPC.fleeing(e) or G.lies then G.lies = true return true end
	if G.fell_told and (G.wait_t or 0.0) <= 0.5 and not (ok and on == true) then G.lies = true return true end
	return false
end
function NPC.in_scenario(e: any): boolean return nat({ "0x7F07AEBCA854B5CF", "h,b->b" }, e, false) == true end -- PED::IS_PED_USING_ANY_SCENARIO
function NPC.fleeing(e: any): boolean return nat({ "PED::IS_PED_FLEEING", "h->b" }, e) == true end
-- the soft one, the game blends out of what he does. NOT N.CLEAR_TASKS: that is CLEAR_PED_TASKS_IMMEDIATELY, which snaps.
function NPC.let_go(e: any): () nat(N.CLEAR_TASKS_SOFT, e, false, false) end
function NPC.go(e: any, x: number, y: number, z: number, pace: number): boolean -- TASK::TASK_GO_TO_COORD_ANY_MEANS
	return (pcall(vise.native.call, "0x8705C177A43BB734", "h,v3,f32,h,b,u32,f32->", e, x, y, z, pace, string.rep("\0", 16), false, 0, -1.0))
end
-- DOES HE SEE HER? A free line from him to her (the game's own test) AND she is in front of him, or closer than 3 m. Both the lines the game offers for this
-- were tried in build .170 and cannot carry it alone (vise.log 2026-12-31): PED::_CAN_PED_SEE_TARGET_ENTITY never said yes, not even at 3 m, and
-- PED::CAN_PED_IN_COMBAT_SEE_TARGET said yes through a wall and no to a guard 5 m in front of her. (Up to build .169 a guard also "knew" that she was in the
-- bank: that was the noticing through walls.)
-- up = how many metres higher or lower than he she may be (nil = 3, one floor)
function NPC.sees(e: any, her: any, up: number?): boolean
	local ex, ey, ez = nat(N.GET_ENTITY_COORDS, e, true)
	local x, y, z = nat(N.GET_ENTITY_COORDS, her, true)
	if type(ex) ~= "number" or type(x) ~= "number" or math.abs(z - ez) > (up or 3.0) then return false end
	local dx, dy = x - ex, y - ey
	local d, h = math.sqrt(dx * dx + dy * dy), tonumber(nat(N.GET_ENTITY_HEADING, e)) or 0.0
	if d > 3.0 and (dx * -math.sin(h) + dy * math.cos(h)) / d < 0.3 then return false end
	local ok, clear = pcall(vise.native.call, "ENTITY::HAS_ENTITY_CLEAR_LOS_TO_ENTITY", "h,h,b,b->b", e, her, true, true)
	return ok and clear == true
end
-- NO GUARD RUNS AWAY (reported by the user: the penthouse security). The game's guard models may be "overwhelmed" and flee when they are few (found by
-- Kerosene, src/bodyguards.cpp; the numbers: src/builds/b1794606036.h). Only his own combat settings, once; how he fights stays the game's business.
NPC.BRAVE_ON = { 7, 17, 43, 48 } -- AlwaysFight, CanChaseTargetOnFoot, DisableFleeFromCombat, DisablePinnedDown
NPC.BRAVE_OFF = { 8, 15, 90, 145, 161 } -- AlwaysFlee, CanBeOverwhelmed, QuitWhenTargetFlees..., FleeIfAmbientAndInDifferentInterior..., IntimidatedWhenDisarmed
function NPC.brave(e: any): ()
	for _, a in NPC.BRAVE_ON do pcall(vise.native.call, "PED::SET_PED_COMBAT_ATTRIBUTES", "h,i32,b->", e, a, true) end
	for _, a in NPC.BRAVE_OFF do pcall(vise.native.call, "PED::SET_PED_COMBAT_ATTRIBUTES", "h,i32,b->", e, a, false) end
	pcall(vise.native.call, "PED::SET_COMBAT_FLOAT", "h,i32,f32->", e, 8, 0.0) -- ChanceOfLastManFleeFromCombat
	pcall(vise.native.call, "PED::SET_PED_COMBAT_MOVEMENT", "h,i32->", e, 2) -- WillAdvance
end
-- WHAT HE HAS IN HIS HANDS, the same way as with our officers (Squad.keep_armed): read with WEAPON::GET_CURRENT_PED_WEAPON. The weapon of the guards is still on its
-- way when the alarm goes off, and not every model takes it. Owns he the pistol, he draws it; if not he gets one, and draws it at the next look: it needs a
-- moment to arrive. (Build .172 gave and drew it in the same moment, so he stood there with bare hands; vise.log 2026-12-31.)
function NPC.guard_gun(G: any, name: string): ()
	local out = buffer.create(8)
	local ok, got = pcall(vise.native.call, "WEAPON::GET_CURRENT_PED_WEAPON", "h,buf,i32,b->b", G.e, out, 0, true)
	local w = ok and got ~= nil and buffer.readu32(out, 0) or 1
	if w ~= 0 and w ~= 0xA2719263 and w ~= 0x5595784F then
		if G.holds ~= w then
			G.holds = w
			G.holds_n = (G.holds_n or 0) + 1
			if G.holds_n <= 2 then if LOGS then log_(string.format("guards: %s has weapon 0x%08X in his hands", name, w)) end end
		end
		G.bare = 0.0
		return
	end
	G.bare = (G.bare or 0.0) + 0.3
	if G.bare < 1.0 then return end
	G.bare = -0.6
	local gun = tonumber(CFG.zone_cop_weapon_hash) or 0x29EB8AE0
	local okh, has = pcall(vise.native.call, "WEAPON::HAS_PED_GOT_WEAPON", "h,u32,i32,b->b", G.e, gun, 0, false)
	if okh and has == true then
		pcall(vise.native.call, "WEAPON::SET_CURRENT_PED_WEAPON", "h,u32,b,i32,b,b,i32->", G.e, gun, true, 0, false, false, 0)
	elseif (G.given or 0) < 3 then
		G.given = (G.given or 0) + 1
		local okg, took = pcall(vise.native.call, "VISE::_GIVE_ITEM_TO_PED", "h,u32,i32->i32", G.e, gun, 1)
		pcall(vise.native.call, "WEAPON::_SET_PED_INFINITE_AMMO_ALL", "h,b->", G.e, true)
		if LOGS then log_(string.format("guards: %s has nothing in his hands, he gets a pistol (given: %s)", name, tostring(okg and took))) end
	end
end
-- A GUARD AFTER THE ALARM, the same in all banks: the game's own AI (as wished by the user, 2026-12-31). Four orders, each given once and all of them the game's:
--   he sees her (NPC.sees)                      TASK_COMBAT_PED. From here on fighting, cover, searching is the game's business, with or without sight of her
--   the alarm, and he does not see her          TASK_INVESTIGATE where it went off
--   the game has ended his fight                guard_lost_seconds later: TASK_INVESTIGATE where he himself saw her last
--   K.calm = red zone over and stars gone       back to his post
-- G = what we know of this guard. K = { name, home = {x,y,z}, calm, blind = he does not care for her now }. G.last = the last place HE knows, nobody tells him more.
NPC.GUARD = {} :: any -- guard_* of ZED_Settings.luau (big_one), set in NPC.big_one
function NPC.guard_hunt(ped: any, G: any, K: any, x: number, y: number, z: number, ex: number, ey: number, ez: number): ()
	local R = NPC.GUARD
	if NPC.wounded(G.e, G, ped) then -- no orders, no pistol: he is left alone
		if G.lies and not G.lies_said then
			G.lies_said = true
			if LOGS then log_("guards: " .. K.name .. " lies wounded, no more orders for him") end
		end
		G.wait_t = math.max(0.0, (G.wait_t or 0.0) - 0.3)
		return
	end
	if K.calm and K.blind then
		if G.mode ~= "post" then
			if G.mode then if LOGS then log_("guards: " .. K.name .. ": it is over, back to his post") end end
			pcall(vise.native.call, "PED::SET_PED_KEEP_TASK", "h,b->", G.e, false)
			if G.firm then -- he may be startled again
				G.firm = nil
				pcall(vise.native.call, "PED::SET_BLOCKING_OF_NON_TEMPORARY_EVENTS", "h,b->", G.e, false)
			end
			G.mode, G.way = "post", 0.0
			if dist(ex, ey, ez, K.home.x, K.home.y, K.home.z) > 2.0 then NPC.go(G.e, K.home.x, K.home.y, K.home.z, 1.0) end
		end
		G.way = (G.way or 0) + 0.3
		return
	end
	if not G.nature then
		G.nature = true
		NPC.brave(G.e)
	end
	local ok, on = pcall(vise.native.call, "PED::IS_PED_IN_COMBAT", "h,h->b", G.e, ped)
	local fights = ok and on == true
	if not fights then -- with fists it is a fight as well
		local okm, m = pcall(vise.native.call, "PED::IS_PED_IN_MELEE_COMBAT", "h->b", G.e)
		fights = okm and m == true
	end
	NPC.guard_gun(G, K.name) -- since the alarm, also while he only goes and looks
	G.wait_t = math.max(0.0, (G.wait_t or 0.0) - 0.3)
	local sees = not K.blind and dist(ex, ey, ez, x, y, z) < (tonumber(R.guard_sight_range) or 45.0) and NPC.sees(G.e, ped)
	if sees then G.last = { x = x, y = y, z = z } end
	if fights then
		G.mode, G.lost = "engaged", 0.0
		return
	end
	if sees then
		if G.wait_t > 0.0 then return end
		G.wait_t = (G.told_n or 0) < 3 and 6.0 or 12.0 -- the order needs a moment; and never again and again, that would restart it
		pcall(vise.native.call, "PED::SET_PED_ALERTNESS", "h,i32->", G.e, 3)
		pcall(vise.native.call, "PED::SET_PED_KEEP_TASK", "h,b->", G.e, true)
		-- He runs away although he has his order (vise.log of .177 and .180: guards 5, 10, 18, walking guard 2): the shots startle him again and again and the game puts
		-- that before the order. He lets go of it, and from then on nothing startles him out of his fight. Only guards who really ran; ends with the alarm.
		local fled = NPC.fleeing(G.e)
		if fled then
			G.firm = true
			NPC.let_go(G.e)
			NPC.brave(G.e)
			pcall(vise.native.call, "PED::SET_BLOCKING_OF_NON_TEMPORARY_EVENTS", "h,b->", G.e, true)
		end
		local okc, why = pcall(vise.native.call, "TASK::TASK_COMBAT_PED", "h,h,u32,i32,i32,i32->", G.e, ped, 0, 16, 0, 0) -- 16: how VISE itself does it (npc_director.luau). With 0 the order was taken and he stood 2 m in front of her, 16 times
		G.told_n = (G.told_n or 0) + 1
		if G.fell then G.fell_told = true end
		if G.told_n <= 5 then if LOGS then log_(okc and string.format("guards: %s sees her at %.0f m, the game's police AI takes over%s", K.name, dist(ex, ey, ez, x, y, z),
			G.told_n > 1 and string.format(" (order %d, he flees: %s, his weapon 0x%08X)", G.told_n, tostring(fled), G.holds or 0) or "") or "guards: fighting order failed: " .. tostring(why)) end end
		G.mode, G.lost = "engaged", 0.0
		return
	end
	if G.mode == "engaged" then
		G.lost = (G.lost or 0) + 0.3
		if G.lost < (tonumber(R.guard_lost_seconds) or 12.0) then return end
	end
	if G.mode ~= "looks" and G.last then
		G.mode = "looks"
		local oki, why = pcall(vise.native.call, "0xF2D80404A37AEBAB", "h,v3,i32,i32->", G.e, G.last.x, G.last.y, G.last.z, 0, 0) -- TASK::TASK_INVESTIGATE
		if LOGS then log_(string.format("guards: %s goes and looks, %.0f m (TASK_INVESTIGATE: %s)", K.name, dist(ex, ey, ez, G.last.x, G.last.y, G.last.z), oki and "accepted" or tostring(why))) end
	end
end

-- ===== 2. THE EIGHT SMALL BANKS =====
-- ============================================================================
-- Civilian bank-alarm evacuation (VISE v1.2.0 NPC behavior handling)
-- ============================================================================
-- Alarm activation is the ONLY entry point. Merely entering/loading a bank does
-- not start evacuation. Both bank security guard models are explicitly exempt.
local SECURITY_GUARD_MODEL_HASHES: { [string]: boolean } = {}
for _, model_name in {
	"s_f_x_aa_securityguardbank_00",
	"s_m_x_aa_securityguardbank_00",
} do
	local ok_hash, hash = pcall(vise.mm3_64, model_name)
	if ok_hash and type(hash) == "string" then
		SECURITY_GUARD_MODEL_HASHES[Core.model_key(hash)] = true
	end
end

-- Bank tellers (VISE ped catalog, "Service & Workers") are scripted counter staff:
-- at the alarm about a third of them duck, the others flee like the customers (NPC.DUCK).
local BANK_TELLER_HASHES: { [string]: boolean } = {}
for _, model_name in {
	"s_f_x_aa_banktellerhigh_00", "s_f_x_aa_banktellerlow_00", "s_f_x_aa_banktellermid_00",
	"s_f_x_aa_fleecabankteller_00", "s_m_x_aa_banktellerhigh_00", "s_m_x_aa_banktellerlow_00",
	"s_m_x_aa_banktellermid_00", "s_m_x_aa_fleecabankteller_00",
} do
	local ok_hash, hash = pcall(vise.mm3_64, model_name)
	if ok_hash and type(hash) == "string" then BANK_TELLER_HASHES[Core.model_key(hash)] = true end
end

NPC.evac = {} :: any

-- LEFT ALONE: whoever was hurt by her, knocked out, shot down or fell. No order at all: a knocked out person (health 10) stands up again as soon as
-- his tasks are cleared or he gets a new one (tested by Kerosene, research/sandbox/NOTES.md; seen here in build .85).
-- NPC.evac_fallen[ped] = why; it stays that way for the whole evacuation (the game's own flags go on and off while he lies there).
-- ONLY calls that are proven in the game: TASK::IS_PED_IN_WRITHE and PED::GET_PED_BONE_COORDS crashed inside the game on people of the bank, and it
-- froze right after (vise.log 2026-12-30, build .84). Never ask them about other people.
NPC.evac_fallen = {} :: { [string]: string }
local function evac_on_floor(ped: string): boolean
	if NPC.evac_fallen[ped] then return true end
	local why = nil
	local okh, health = pcall(vise.native.call, "ENTITY::GET_ENTITY_HEALTH", "h->i32", ped)
	if okh and type(health) == "number" and health > 0 and health <= 10 then
		why = "knocked out"
	elseif nat(N.INCAPACITATED, ped) == true then
		why = "shot down"
	else
		if NPC.falls(ped) then
			why = "fell"
		elseif type(SLOW.ped) == "string" then
			-- ENTITY::HAS_ENTITY_BEEN_DAMAGED_BY_ENTITY
			local okd, hit = pcall(vise.native.call, "0xEEBC537984918413", "h,h,b,b->b", ped, SLOW.ped, true, false)
			if okd and hit == true then why = "hurt by her" end
		end
	end
	if why then NPC.evac_fallen[ped] = why end
	return why ~= nil
end
local function evac_still(ped: string): boolean
	local ok, speed = pcall(vise.native.call, SLOW.N_GET_ENTITY_SPEED[1], SLOW.N_GET_ENTITY_SPEED[2], ped)
	return ok and type(speed) == "number" and speed < 0.3
end
-- for the log: how many were left alone and why
local function evac_alone(): string
	local n, by = 0, {}
	for _, why in pairs(NPC.evac_fallen) do n += 1; by[why] = (by[why] or 0) + 1 end
	local list = {}
	for why, k in pairs(by) do list[#list + 1] = k .. " " .. why end
	return n .. (if n > 0 then " (" .. table.concat(list, ", ") .. ")" else "")
end

local function evac_is_exempt(ped: string): boolean
	if ped == NPC.RENZU.ped then return true end -- he never leaves his car
	local model = nat(N.GET_ENTITY_MODEL, ped)
	return model ~= nil and SECURITY_GUARD_MODEL_HASHES[Core.model_key(model)] == true
end

local function evac_inside_active_zone(bank_index: number, px: number, py: number): boolean
	local Z = SLOW.heist and SLOW.heist.zones and SLOW.heist.zones[bank_index]
	if not Z or CFG.civilian_redzone_reentry_block ~= true then return false end
	local dx, dy = px - Z.x, py - Z.y
	return dx * dx + dy * dy <= Z.r * Z.r
end

local function evac_is_teller(ped: string): boolean
	local model = nat(N.GET_ENTITY_MODEL, ped)
	return model ~= nil and BANK_TELLER_HASHES[Core.model_key(model)] == true
end

-- Nav-mesh walk out of the bank (TASK::TASK_GO_TO_COORD_ANY_MEANS, h,v3,f32,h,b,u32,f32->, verified
-- in VISE's native table): unlike TASK_GO_STRAIGHT_TO_COORD it paths AROUND chairs, counters and
-- furniture, which is what left seated customers frozen in front of their chair and counter staff
-- at the till. Targets a point `distance` m past the bank door, away from the bank centre.
function NPC.evac_walk_out(ped: string, v: any, distance: number): boolean
	if not (v and v.door) then return false end
	local cx, cy = SLOW.center(v, "bank")
	local dx, dy = v.door.x - cx, v.door.y - cy
	local len = math.max(1.0, math.sqrt(dx * dx + dy * dy))
	local tx, ty, tz = v.door.x + dx / len * distance, v.door.y + dy / len * distance, v.door.z
	local ok = pcall(vise.native.call, "TASK::TASK_GO_TO_COORD_ANY_MEANS", "h,v3,f32,h,b,u32,f32->",
		ped, tx, ty, tz, 2.0, string.rep("\0", 16), false, 786603, 0.0)
	if not ok then
		ok = pcall(vise.native.call, "TASK::TASK_GO_STRAIGHT_TO_COORD", "h,f32,f32,f32,f32,i32,f32->",
			ped, tx, ty, tz, 2.0, -1, 0.0)
	end
	if ok then pcall(vise.native.call, "PED::SET_PED_KEEP_TASK", "h,b->", ped, true) end
	return ok
end

-- ORDERS. Only the game's own tasks, nobody's animation is cut off (no CLEAR_PED_TASKS_IMMEDIATELY anywhere): the game plays the way out of a chair or
-- from the counter, and blends into running or walking by itself.
-- customers: away from her (TASK::TASK_FLEE_PED)
NPC.DUCK = 0.35 -- how many tellers duck, the same as everybody at the big bank
local function evac_flee(ped: string, duck: boolean?): ()
	if duck then
		pcall(vise.native.call, "TASK::TASK_COWER", "h,i32,h,i32->", ped, -1, SLOW.ped, 0)
		return
	end
	pcall(vise.native.call, "PED::SET_BLOCKING_OF_NON_TEMPORARY_EVENTS", "h,b->", ped, false)
	pcall(NpcDirector.set_flee_from_player, ped, SLOW.ped, 0)
end
-- first step for both: whoever sits or stands in a scenario ends it first, with the game's own exit; state.leaving = how long he has been at it
local function evac_begin(ped: string, state: any): ()
	pcall(vise.native.call, "PED::SET_BLOCKING_OF_NON_TEMPORARY_EVENTS", "h,b->", ped, false)
	if NPC.in_scenario(ped) then
		NPC.let_go(ped)
		state.leaving = 0.0
	else
		evac_flee(ped, state.duck)
	end
end
-- customers and tellers, twice a second: true = he is out of here, no more orders
local function evac_customer(ped: string, state: any, v: any, inside: boolean, elapsed: number): boolean
	local flees = NPC.fleeing(ped)
	if not inside then
		if not flees then
			pcall(vise.native.call, "PED::SET_PED_KEEP_TASK", "h,b->", ped, false)
			pcall(NpcDirector.set_ambient_wander, ped)
		end
		return true
	end
	state.age = (state.age or 0.0) + elapsed
	if flees then
		-- runs, but finds no way out of the building: show him the door, once
		if state.age >= 12.0 and not state.door then
			state.door = true
			NPC.evac_walk_out(ped, v, 22.0)
		end
		return false
	end
	state.still = if evac_still(ped) then (state.still or 0.0) + elapsed else 0.0
	if state.still >= 2.5 and (state.tries or 0) < 3 then
		state.still, state.tries = 0.0, (state.tries or 0) + 1
		if NPC.in_scenario(ped) then evac_begin(ped, state) elseif state.tries == 2 then NPC.evac_walk_out(ped, v, 22.0) else evac_flee(ped) end
	end
	return false
end

-- THE GUARDS OF A SMALL BANK after its alarm: NPC.guard_hunt, like those of the big bank. They are the game's own people with their own weapons.
-- NPC.guards[ped] = what we know of each, from the alarm until he is back at his post. Nobody saw her yet: they check the vault first.
NPC.guards = {} :: { [string]: any }
NPC.guards_t, NPC.guards_clear = 0.0, 0.0
local function evac_alert_guard(bank_index: number, v: any, guard: string): ()
	if NPC.guards[guard] then return end
	local x, y, z = nat(N.GET_ENTITY_COORDS, guard, true)
	if type(x) ~= "number" then return end
	pcall(vise.native.call, "PED::SET_BLOCKING_OF_NON_TEMPORARY_EVENTS", "h,b->", guard, false)
	if NPC.in_scenario(guard) then NPC.let_go(guard) end
	local h = tonumber(nat(N.GET_ENTITY_HEADING, guard)) or 0.0
	local n = 1
	for _ in pairs(NPC.guards) do n += 1 end
	NPC.guards[guard] = { e = guard, bank = bank_index, home = { x = x, y = y, z = z, h = h }, name = "guard " .. n .. " of bank " .. bank_index, look = 0.3,
		last = v.door and { x = v.door.x, y = v.door.y, z = v.door.z } or nil }
	if LOGS then log_("guards: " .. NPC.guards[guard].name .. " heard the alarm") end
end
function NPC.guards_tick(ped: any, x: number, y: number, z: number, stars: number, dt: number): ()
	if next(NPC.guards) == nil then
		NPC.guards_clear = 0.0
		return
	end
	NPC.guards_clear = if stars > 0 then 0.0 else NPC.guards_clear + dt
	NPC.guards_t += dt
	if NPC.guards_t < 0.3 then return end
	NPC.guards_t = 0.0
	for guard, G in pairs(NPC.guards) do
		local v = VAULTS[G.bank]
		if not v or not NPC.alive(guard) then
			NPC.guards[guard] = nil
			continue
		end
		if NPC.falls(guard) or NPC.down(guard) then NPC.fell(G) continue end -- on the floor: no orders
		local ex, ey, ez = nat(N.GET_ENTITY_COORDS, guard, true)
		if type(ex) ~= "number" then continue end
		local Z = SLOW.heist.zones[G.bank]
		local red = Z ~= nil and not Z.retreating
		local near = red and (x - Z.x) ^ 2 + (y - Z.y) ^ 2 <= Z.r * Z.r or SLOW.in_bank(v, x, y, z)
		local calm = not red and NPC.guards_clear >= (tonumber(NPC.GUARD.guard_calm_seconds) or 8.0)
		-- outside and without stars she got away: he does not know that it was her
		NPC.guard_hunt(ped, G, { name = G.name, home = G.home, calm = calm, blind = calm or not near and stars == 0 }, x, y, z, ex, ey, ez)
		if calm and G.mode == "post" and (dist(ex, ey, ez, G.home.x, G.home.y, G.home.z) <= 2.0 or G.way > 45.0) then
			NPC.guards[guard] = nil
			pcall(vise.native.call, "PED::SET_PED_KEEP_TASK", "h,b->", guard, false)
			Animation.act(guard, { settle = true, scenario = "stand_guard_unarmed", spot = G.way <= 45.0 and G.home or nil })
			if LOGS then log_("guards: " .. G.name .. " is back at his post") end
		end
	end
end

local function evac_add_candidate(bank_index: number, v: any, ped: string): ()
	local E = NPC.evac[bank_index]
	if not E or E.peds[ped] or not NPC.alive(ped) then return end
	local px, py, pz = nat(N.GET_ENTITY_COORDS, ped, true)
	if type(px) ~= "number" then return end
	-- The player and the responding police are never evacuated.
	if ped == player() then return end
	local model = nat(N.GET_ENTITY_MODEL, ped)
	if DeathSquad.is_ours(model) then return end
	local hero = NPC.hero(ped)
	if hero then
		if not E.hero then
			E.hero = true
			if LOGS then log_("civilian evacuation: " .. hero .. " is with her, left alone; bank=" .. tostring(bank_index)) end
		end
		return
	end
	-- The checks below ignore the height: nobody in the air over the bank (helicopters) or high up in a building.
	local _, _, bank_z = SLOW.center(v, "bank")
	if type(pz) == "number" and pz > bank_z + 12.0 then return end
	local ZP = SLOW.heist and SLOW.heist.zones and SLOW.heist.zones[bank_index]
	if ZP and ZP.cops then
		for _, cop in ipairs(ZP.cops) do if cop == ped then return end end
	end
	local teller = evac_is_teller(ped)
	local inside = SLOW.in_bank(v, px, py, pz) or evac_inside_active_zone(bank_index, px, py)
	if not inside and teller then
		-- Counter staff can stand just outside the walkable bank polygon (behind the counter):
		-- a teller anywhere near the bank is still bank staff and must leave.
		local cx, cy = SLOW.center(v, "bank")
		inside = (px - cx) ^ 2 + (py - cy) ^ 2 <= 30.0 * 30.0
	end
	-- Diagnostic (rate-limited by log_): what the discovery probes actually find.
	if LOGS then log_(string.format("civilian evacuation probe: bank=%d model=%s teller=%s guard=%s inside=%s",
		bank_index, Core.model_key(nat(N.GET_ENTITY_MODEL, ped)), tostring(teller), tostring(evac_is_exempt(ped)), tostring(inside))) end
	if not inside then return end
	if evac_on_floor(ped) then return end -- looked at again at the next scan: when he got up by himself he leaves like the others
	if evac_is_exempt(ped) then evac_alert_guard(bank_index, v, ped) return end
	if CFG.civilian_evacuation ~= true or E.count >= (CFG.civilian_evacuation_max_peds or 64) then return end
	local state = { check = 0.0, teller = teller, duck = teller and math.random() < NPC.DUCK }
	if teller then if LOGS then log_("civilian evacuation: bank teller " .. (if state.duck then "ducks" else "flees") .. "; bank=" .. tostring(bank_index)) end end
	evac_begin(ped, state)
	E.peds[ped] = state
	E.count += 1
end

local function evac_scan_seed(bank_index: number, v: any, x: number, y: number, z: number, radius: number?): ()
	local closest = buffer.create(16)
	local ok_closest, found = pcall(
		vise.native.call,
		"PED::GET_CLOSEST_PED",
		"v3,f32,b,b,buf,b,b,b,b->b",
		x, y, z, radius or CFG.civilian_evacuation_scan_radius or 55.0,
		true, true, closest, false, false, false, false
	)
	if not ok_closest or found ~= true then
		-- Fall back to the flag set used before (p4/p5 false) in case it reaches different peds.
		ok_closest, found = pcall(
			vise.native.call,
			"PED::GET_CLOSEST_PED",
			"v3,f32,b,b,buf,b,b,b,b->b",
			x, y, z, radius or CFG.civilian_evacuation_scan_radius or 55.0,
			false, false, closest, false, false, false, false
		)
	end
	if not ok_closest or found ~= true then return end
	local seed = buffer.tostring(closest)
	if not vise.native.handle_valid(seed) then return end

	-- GTA VI entity handles are 16-byte scrGuids. GET_PED_NEARBY_PEDS writes
	-- a capacity-prefixed array into this aligned VISE buffer.
	local max_peds = math.min(64, math.max(1, CFG.civilian_evacuation_max_peds or 64))
	-- The first i32 is the array capacity; returned 16-byte VISE handles
	-- begin immediately after that 4-byte header (not at a padded 16-byte offset).
	local nearby = buffer.create(4 + max_peds * 16)
	buffer.writei32(nearby, 0, max_peds)
	local ok_nearby, count = pcall(
		vise.native.call,
		"PED::GET_PED_NEARBY_PEDS",
		"h,buf,i32->i32",
		seed, nearby, -1
	)
	if not ok_nearby or type(count) ~= "number" then return end
	count = math.min(max_peds, math.max(0, math.floor(count)))
	-- Bound expensive per-candidate validation/task work. Later scan passes
	-- revisit the same seed and discover additional peds without one-frame bursts.
	-- Already-tracked peds are skipped for free (they must not consume the
	-- budget, or later peds - counter staff - are never reached).
	local E = NPC.evac[bank_index]
	local fresh = 0
	for index = 0, count - 1 do
		local ped = buffer.readstring(nearby, 4 + index * 16, 16)
		if vise.native.handle_valid(ped) and not (E and E.peds[ped]) then
			evac_add_candidate(bank_index, v, ped)
			fresh += 1
			if fresh >= 8 then break end
		end
	end
	evac_add_candidate(bank_index, v, seed)
end

local function evac_scan_active_zone(bank_index: number, tile_index: number): ()
	local Z = SLOW.heist and SLOW.heist.zones and SLOW.heist.zones[bank_index]
	local v = VAULTS[bank_index]
	if not Z or not v then return end
	-- Spread the nine overlapping searches across scan intervals. This covers
	-- the complete red-zone footprint without issuing nine native scans at once.
	local radius = math.max(0.0, Z.r or 0.0) * 0.68
	local offsets = {
		{ 0.0, 0.0 }, { radius, 0.0 }, { -radius, 0.0 },
		{ 0.0, radius }, { 0.0, -radius },
		{ radius * 0.7071, radius * 0.7071 },
		{ -radius * 0.7071, radius * 0.7071 },
		{ radius * 0.7071, -radius * 0.7071 },
		{ -radius * 0.7071, -radius * 0.7071 },
	}
	local offset = offsets[((tile_index - 1) % #offsets) + 1]
	evac_scan_seed(bank_index, v, Z.x + offset[1], Z.y + offset[2], Z.z)
end

local function evac_scan_bank(bank_index: number): ()
	local v = VAULTS[bank_index]
	local E = NPC.evac[bank_index]
	if not v or not E then return end
	-- Build bank-relative seeds once, then scan one seed per interval. The old
	-- implementation queried every boundary vertex in one tick and repeated
	-- that entire sweep every 0.75s, producing large Luau/native-call bursts.
	if not E.scan_points then
		local cx, cy, cz = SLOW.center(v, "bank")
		local points = { { x = cx, y = cy, z = cz } }
		if v.area then
			for _, point in ipairs(v.area) do
				table.insert(points, { x = point.x, y = point.y, z = point.z })
			end
		end
		table.insert(points, { x = v.door.x, y = v.door.y, z = v.door.z })
		-- GET_CLOSEST_PED (and the nearby-ped array, which scripts cannot read) only
		-- ever yields ONE ped per call, so a single wide seed finds just the nearest
		-- civilian. Add a fine grid of small-radius probes over the bank footprint so
		-- seated customers and counter staff are each the "closest ped" to some probe.
		local minx, maxx, miny, maxy = cx - 10.0, cx + 10.0, cy - 10.0, cy + 10.0
		for _, pt in ipairs(points) do
			minx, maxx = math.min(minx, pt.x), math.max(maxx, pt.x)
			miny, maxy = math.min(miny, pt.y), math.max(maxy, pt.y)
		end
		local step_m, grid = 3.0, {}
		local gx = minx
		while gx <= maxx and #grid < 200 do
			local gy = miny
			while gy <= maxy and #grid < 200 do
				if SLOW.in_bank(v, gx, gy, cz) then table.insert(grid, { x = gx, y = gy, z = cz, r = 2.2 }) end
				gy += step_m
			end
			gx += step_m
		end
		for _, pt in ipairs(grid) do table.insert(points, pt) end
		E.scan_points = points
		E.scan_index = 1
	end
	local points = E.scan_points
	if #points == 0 then return end
	-- Three probes per pass keeps native bursts small while covering the footprint
	-- within the initial window and the red-zone scan cadence.
	-- Small probe radius (2.2 m on a 3 m grid): the closest ped to a probe is then a DIFFERENT ped
	-- from probe to probe, so already-ordered civilians stop shadowing the ones behind them.
	-- The first sweep after the alarm runs 8 probes per pass, then 3 while the zone stays active.
	for _ = 1, (E.scan_left or 0) > 0 and 8 or 3 do
		local index = math.max(1, math.min(#points, E.scan_index or 1))
		local point = points[index]
		E.scan_index = (index % #points) + 1
		evac_scan_seed(bank_index, v, point.x, point.y, point.z, point.r)
	end
end

function NPC.evacuate(bank_index: number): ()
	if NPC.evac[bank_index] then return end -- with civilian_evacuation = false only the guards react
	if not VAULTS[bank_index] then return end
	NPC.evac[bank_index] = {
		peds = {},
		count = 0,
		scan_left = math.max(0.0, CFG.civilian_evacuation_scan_seconds or 8.0),
		scan_accum = 0.0,
		scan_turn = false,
		zone_scan_index = 1,
	}
	if LOGS then log_("civilian evacuation started for bank " .. tostring(bank_index) .. " (bank guards alerted, not evacuated)") end
	evac_scan_bank(bank_index)
end

-- Ped-pool sweep (replaces manual probing): VISE exposes the game's live ped pool through
-- VISE::_POOL_SNAPSHOT (i32 kind -> i32 count) and VISE::_POOL_SNAPSHOT_AT (i32 kind, i32 index -> h),
-- kind 0 = peds (the natives behind VISE's world_helpers.get_all_peds). Every ped near the bank is
-- tested against the bank boundary / red zone and evacuated, tellers and seated staff included;
-- security guards go to evac_alert_guard instead. A window of peds is processed per call so a busy
-- street never costs a frame. Returns false when the pool natives are unavailable (probe fallback).
function NPC.evac_scan_pool(bank_index: number): boolean
	if NPC.evac_pool_ok == false then return false end
	local v = VAULTS[bank_index]
	local E = NPC.evac[bank_index]
	if not v or not E then return false end
	local ok_count, count = pcall(vise.native.call, "VISE::_POOL_SNAPSHOT", "i32->i32", 0)
	if not ok_count or type(count) ~= "number" then
		NPC.evac_pool_ok = false
		if LOGS then log_("civilian evacuation: ped pool natives unavailable (" .. tostring(count) .. "); using proximity probes instead") end
		return false
	end
	count = math.floor(count)
	if count <= 0 then return true end
	if NPC.evac_pool_ok == nil then
		NPC.evac_pool_ok = true
		if LOGS then log_(string.format("civilian evacuation: scanning the live ped pool (%d peds) instead of probing", count)) end
	end
	local cx, cy = SLOW.center(v, "bank")
	local radius = math.max(40.0, (SLOW.heist and SLOW.heist.zones and SLOW.heist.zones[bank_index] and SLOW.heist.zones[bank_index].r or 0.0) + 15.0)
	local first = (E.pool_cursor or 0) % count
	local window = math.min(count, 48)
	for k = 0, window - 1 do
		local index = (first + k) % count
		local ok_at, ped = pcall(vise.native.call, "VISE::_POOL_SNAPSHOT_AT", "i32,i32->h", 0, index)
		if ok_at and type(ped) == "string" and vise.native.handle_valid(ped) and not E.peds[ped] then
			local px, py = nat(N.GET_ENTITY_COORDS, ped, true)
			if type(px) == "number" and (px - cx) ^ 2 + (py - cy) ^ 2 <= radius * radius then
				evac_add_candidate(bank_index, v, ped)
			end
		end
	end
	E.pool_cursor = (first + window) % count
	E.pool_seen = math.max(E.pool_seen or 0, count)
	return true
end

function NPC.evac_tick(dt: number): ()
	local step = math.max(0.0, dt or 0.0)
	for bank_index, E in pairs(NPC.evac) do
		local v = VAULTS[bank_index]
		if not v then
			NPC.evac[bank_index] = nil
		else
			local Z = SLOW.heist and SLOW.heist.zones and SLOW.heist.zones[bank_index]
			-- THE END: the red zone is over (or there was none, one minute after the alarm). Whoever is still on the way out goes back to normal
			-- life. Without this the bank counted as being evacuated for good, and the next robbery there sent nobody out.
			E.age = (E.age or 0.0) + step
			if E.scan_left <= 0 and (Z ~= nil and Z.retreating or (Z == nil and E.age >= 60.0)) then
				local left = 0
				for ped in pairs(E.peds) do
					if NPC.alive(ped) and not evac_on_floor(ped) and not NPC.fleeing(ped) then
						left += 1
						pcall(vise.native.call, "PED::SET_PED_KEEP_TASK", "h,b->", ped, false)
						pcall(NpcDirector.set_ambient_wander, ped)
					end
				end
				NPC.evac[bank_index] = nil
				if LOGS then log_(string.format("clean-up: evacuation of bank %s is over, %d people go back to normal, left alone: %s", tostring(bank_index), left, evac_alone())) end
				table.clear(NPC.evac_fallen)
				continue
			end
			local redzone_active = Z ~= nil and not Z.retreating and CFG.civilian_redzone_reentry_block == true
			E.scan_accum += step
			local scan_interval = CFG.civilian_evacuation_scan_interval or 0.75
			if redzone_active then scan_interval = math.min(scan_interval, 0.4) end
			if NPC.evac_pool_ok ~= false then scan_interval = math.min(scan_interval, 0.25) end
			if E.scan_accum >= scan_interval and (E.scan_left > 0 or redzone_active) then
				E.scan_accum -= scan_interval
				if E.scan_left > 0 then E.scan_left = math.max(0.0, E.scan_left - scan_interval) end
				if E.scan_left <= 0 and not E.window_logged then
					E.window_logged = true
					local guards = 0
					for _ in pairs(NPC.guards) do guards += 1 end
					if LOGS then log_(string.format("civilian evacuation: initial discovery window closed bank=%d civilians=%d guards_alerted=%d ped_pool=%d left alone=%s",
						bank_index, E.count, guards, E.pool_seen or 0, evac_alone())) end
				end
				if NPC.evac_scan_pool(bank_index) then
					-- Ped-pool sweep covered the whole bank + red zone this pass; no probes needed.
				elseif redzone_active then
					-- Alternate bank and zone seeds: never sweep every bank vertex and
					-- a red-zone tile in the same frame.
					-- While the red zone is active the bank footprint is scanned every
					-- other pass for good (not only during the discovery window), so
					-- ambient peds that walk in are caught and ordered out again.
					E.scan_turn = not E.scan_turn
					if E.scan_turn then
						evac_scan_bank(bank_index)
					else
						evac_scan_active_zone(bank_index, E.zone_scan_index or 1)
						E.zone_scan_index = ((E.zone_scan_index or 1) % 9) + 1
					end
				elseif E.scan_left > 0 then
					evac_scan_bank(bank_index)
				end
			end
			-- Spread entity validity/coordinate/task natives across frames. The
			-- previous all-at-once 0.5s sweep could issue 100+ native calls in one
			-- tick when 64 civilians were tracked.
			local checked = 0
			for ped, state in pairs(E.peds) do
				state.check = (state.check or 0.0) + step
				if state.check >= 0.5 and checked < 6 then
					checked += 1
					local elapsed = state.check
					state.check = 0.0
					if not NPC.alive(ped) then
						E.peds[ped] = nil
						E.count = math.max(0, E.count - 1)
					elseif evac_on_floor(ped) then
						state.still = 0.0 -- shot or fell on the way: he stays where he lies
					elseif state.leaving then
						-- the game plays the way out of the chair or from the counter; then the order itself (or after 5 s, whatever he does)
						state.leaving += elapsed
						if not NPC.in_scenario(ped) or state.leaving >= 5.0 then
							state.leaving = nil
							evac_flee(ped, state.duck)
						end
					else
						local px, py, pz = nat(N.GET_ENTITY_COORDS, ped, true)
						if type(px) == "number" then
							local cx, cy = SLOW.center(v, "bank")
							local inside = SLOW.in_bank(v, px, py, pz) or evac_inside_active_zone(bank_index, px, py)
								or state.teller and (px - cx) ^ 2 + (py - cy) ^ 2 <= 30.0 * 30.0 -- behind the counter is outside the outline
							if state.duck then
								-- he stays where he is until it is over
							elseif evac_customer(ped, state, v, inside, elapsed) then
								E.peds[ped] = nil
								E.count = math.max(0, E.count - 1)
							end
						end
					end
				end
			end
		end
	end
end

-- ===== 3. WITNESSES: who may ring the bank's alarm while the countdown runs =====
-- The rule: alarm cut at the security PC and the countdown running = the game's own alarm stays silent, unless somebody saw her and is about to report
-- it. Then the alarm is free. Kill or knock out that person before the report is through, and it stays silent again.
-- How it knows: LAW::ARE_WITNESSES_ACTIVE(ped) is true while somebody is about to report her. The people near the bank are noted at that moment;
-- when it turns false, one of them dead or incapacitated = stopped in time. New stars = the report got through.
NPC.witness = nil :: any

local NEAR = 60.0 -- m around the bank's centre
local MOST = 96 -- people noted at most

-- notes everybody near the bank who is still on their feet, 48 people of the pool per tick; starts over 2 s after it is through
local function look_around(W: any, me: string, dt: number): ()
	if W.n >= MOST then return end
	if W.left <= 0 then
		W.wait += dt
		if W.wait < 2.0 then return end
		W.at, W.left, W.wait = 0, 1, 0.0
	end
	local ok, count = pcall(vise.native.call, "VISE::_POOL_SNAPSHOT", "i32->i32", 0)
	if not ok or type(count) ~= "number" or count < 1 then
		W.left = 0
		return
	end
	if W.at == 0 then W.left = count end
	local cx, cy = W.x, W.y
	for _ = 1, 48 do
		if W.left <= 0 or W.at >= count or W.n >= MOST then
			W.left = 0
			return
		end
		local oka, p = pcall(vise.native.call, "VISE::_POOL_SNAPSHOT_AT", "i32,i32->h", 0, W.at)
		W.at += 1
		W.left -= 1
		if oka and type(p) == "string" and p ~= me and W.people[p] == nil and vise.native.handle_valid(p) then
			local px, py = nat(N.GET_ENTITY_COORDS, p, true)
			if type(px) == "number" and (px - cx) ^ 2 + (py - cy) ^ 2 <= NEAR * NEAR and not NPC.down(p) and not NPC.hero(p) then -- her partner is no witness
				W.people[p] = true
				W.n += 1
			end
		end
	end
end

local function stopped(W: any): number
	local n = 0
	for p in pairs(W.people) do
		if NPC.down(p) then n += 1 end
	end
	return n
end

-- One case, for every bank. W = { x, y = the bank, stars = hers when it began, people, n, at, left, wait, gone }. Returns what became of it:
-- "through" (new stars), "seen" (somebody is still about to report), "stopped" (one of them is down), "nobody" (5 s and no report), "waits"
function NPC.case_new(x: number, y: number, stars: number): any
	return { x = x, y = y, stars = stars, people = {}, n = 0, at = 0, left = 1, wait = 0.0, gone = 0.0 }
end
function NPC.case_tick(W: any, ped: any, seen: boolean, stars: number, dt: number): string
	if stars > W.stars then return "through" end
	if seen then
		W.gone = 0.0
		look_around(W, ped, dt)
		return "seen"
	end
	W.gone += dt
	W.down = stopped(W)
	if W.down > 0 then
		if stars == 0 then SLOW.clean_crimes(ped, "the witness is out of action") end
		return "stopped"
	end
	return if W.gone >= 5.0 then "nobody" else "waits"
end
function NPC.witness_tick(ped: any, dt: number): boolean
	local T = SLOW.heist
	local vi = T.vi and T.timers[T.vi] and T.vi or next(T.timers)
	if not vi or not VAULTS[vi] then
		NPC.witness = nil
		return false
	end
	local W = NPC.witness
	if W and W.vi ~= vi then W, NPC.witness = nil, nil end
	if W and W.reported then return true end
	local seen = nat(N.WITNESSES, ped) == true
	local stars = tonumber(nat(N.GET_WANTED, ped)) or 0
	if not W then
		if not seen then return false end
		local at = SLOW.at
		if not at or SLOW.to(VAULTS[vi], "leave", at.x, at.y, at.z) > Core.CFG.leave_radius then return false end -- somebody far from this bank
		local cx, cy = SLOW.center(VAULTS[vi], "bank")
		W = NPC.case_new(cx, cy, stars)
		W.vi = vi
		NPC.witness = W
		if LOGS then log_("witness: somebody saw her at bank " .. vi .. " and is about to report it; the bank alarm can ring now") end
	end
	local what = NPC.case_tick(W, ped, seen, stars, dt)
	if what == "through" then
		-- ring the bank's alarm, the game's own try may have been held back a moment ago
		W.reported = true
		T.fires[vi] = T.fires[vi] or 1.2
		if LOGS then log_(string.format("witness: the report got through (%d stars), the bank alarm rings", stars)) end
	elseif what == "stopped" then
		NPC.witness = nil
		S.reported = false
		if LOGS then log_(string.format("witness: stopped before the report (%d down); the bank alarm stays silent", W.down)) end
		return false
	elseif what == "nobody" then
		NPC.witness = nil
		if LOGS then log_("witness: nobody reported her; the bank alarm stays silent") end
		return false
	end
	return true
end

-- ===== 4. THE BIG BANK: people, what the guards see, warning, chasing, the alarm =====
-- E = what ZED_BigBank.luau hands to every part of the Big One. SLOW, CFG and N are the big bank's OWN tables in here, not the ones above.
function NPC.big_one(E: any): ()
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
NPC.GUARD = CFG
-- the person of the bank who stands nearest to a place: name, metres (for vise.log)
function NPC.nearest(x: number, y: number, z: number): (string, number)
	local best, bd = "nobody", 99.0
	for n, L in NPC.CROWD.live do
		if not NPC.ok(L.e) then continue end
		local ex, ey, ez = nat(N.GET_ENTITY_COORDS, L.e, true)
		if type(ex) == "number" and math.abs(ez - z) < 2.0 then
			local d = math.sqrt((x - ex) ^ 2 + (y - ey) ^ 2)
			if d < bd then best, bd = NPC.name(n), d end
		end
	end
	return best, bd
end

NPC.CROWD = { live = {}, t = 0, show = true } :: any
NPC.TYPES = {
	guard = { "Guard", { "s_m_x_aa_securityguardbank_00", "s_f_x_aa_securityguardbank_00", "s_m_x_aa_securityguard_00", "s_f_x_aa_securityguard_00",
		"s_m_x_aa_privatesecurityhighend_00" }, "stand_guard_unarmed" },
	patrol = { "Walking guard", { "s_m_x_aa_securityguardbank_00", "s_f_x_aa_securityguardbank_00", "s_m_x_aa_securityguard_00", "s_f_x_aa_securityguard_00",
		"s_m_x_aa_privatesecurityhighend_00" }, "stand_guard_unarmed" },
	teller = { "Bank teller", { "s_f_x_aa_banktellerhigh_00", "s_m_x_aa_banktellerhigh_00", "s_f_x_aa_banktellermid_00", "s_m_x_aa_banktellermid_00",
		"s_f_x_aa_banktellerlow_00", "s_m_x_aa_banktellerlow_00" }, "stand_wait" },
	office = { "Office worker", { "s_f_x_aa_officeworkermid_00", "s_m_x_aa_officeworkermid_00", "a_f_m_aa_corporate_formal_mixed_high_00",
		"a_m_m_aa_corporate_formal_mixed_high_00", "s_f_x_aa_officeworkercasual_00", "s_m_x_aa_officeworkercasual_00", "s_f_x_aa_cleaner_00" }, "stand_wait" },
	customer = { "Customer", { "a_f_x_aa_daywearelegant_mixed_mixed_high_00", "a_m_x_aa_daywearelegant_mixed_mixed_high_00", "a_f_x_aa_genpop_casual_mixed_mid_00",
		"a_m_x_aa_genpop_casual_mixed_mid_00", "a_f_x_aa_shopping_mixed_mixed_high_00", "a_m_x_aa_shopping_mixed_mixed_high_00",
		"a_m_x_aa_tourist_mixed_mixed_mid_00" }, "stand_wait" },
	swat = { "SWAT", { "s_m_x_aa_armoredswat_00", "s_m_x_aa_lightarmoredswat_00" }, "stand_guard_rifle" },
} :: any
-- SAVED PEOPLE: whole looks with their car. Renzu stands in the world: NPC.RENZU at the end of this file. Given by the owner from Kerosene (Model Changer > Wear Their Look, "Wearing"), build .267, new clothes in build .292; the
-- numbers behind the names are those of Kerosene's catalog (src/wardrobe_catalog.inc), each name was there exactly once. To dress a person made from the model: load every piece, then
-- INVENTORY::_APPLY_INVENTORY_ITEM_TO_PED (0x33E80177B03DA5B6, "h,u64,i32,b->b": person, piece, 0xFF0F0401, true). piece = pack and item as one number, "0x" .. pack .. item; no pack given = 44E21C90,
-- the game's own clothes. own = already on the model when it is made, nothing to put on. off = pieces of the model that he does not wear: the game's names of the kinds, or one piece by its number.
NPC.SAVED = {
	renzu = { name = "Renzu", model = "cs_tal_sk", key = "0xB946CB1AE368E75F", wear = {
		{ slot = "haircolor", item = 0x416ACA84, name = "Ash Blonde (#2)" },
		{ slot = "beardcolor", item = 0x922B201D, name = "Intense Jet Black (#2), facial hair" },
		{ slot = "hair", item = 0x963F2722, name = "Flowing Off-Center Part" },
		{ slot = "shades", item = 0x65271A3D, name = "Rectangle Aviators (Black & Brown)" },
		{ slot = "pants", item = 0xF1C72AB8, name = "Relaxed Pressed Crease Pants (Black #2)" },
		{ slot = "hoodies", item = 0xE063E588, name = "Heat Pullover Hoodie (Light Gray Heather Melange)" },
		{ slot = "shoes", item = 0xB6DBB704, name = "Sessanta Nove High Tops (Gray Patterned)" },
		{ slot = "hats", item = 0x422F937E, name = "VC Stylized Cap (White & Blue)" },
		{ slot = "0x2F4A4518", item = 0xEDEC524E, name = "piece, not removable", own = true },
		{ slot = "0x4B4F3E06", item = 0xE19C2C7E, name = "piece, not removable", own = true },
	}, off = { "gloves", 0x3D087751, "watches" },
	-- his car: the owner's own Thrax, written down by the vehicle logger (vise.log of build .269). parts = { slot, part, what it is }; fit one with VEHICLE::_ADD_MOD_ITEM_TO_VEHICLE ("h,u32,b->": car, part, false)
	car = { model = "thrax", key = "0x98616824B640027A", plate = "BOB  RU", kit = 0xAB03AD79, trunk = "front", -- its lid "behind" (5) is the one over the nose: the engine is at the back (the owner's picture, build .283)
		-- the factory versions of this car (Kerosene, data/vehicle_parts.txt): a paint the game refuses on its own comes with one of them
		presets = { 0xFE87BF74, 0x8DF61C55, 0x46D282BF, 0xA9F344B2, 0xF030C1EE, 0x01EB6563, 0xB9880468, 0x632A1649, 0x75E93BC7, 0x87BEDF72, 0x98470086 }, parts = {
		{ 0x90C4FF07, 0x93184C07, "Tires: Tyre Race 1" }, -- a whole set, so it comes first: the single pieces of the tires follow it (these 6 from the log of the owner's black Thrax, build .274)
		{ 0xBF7DCC43, 0xB8F23806, "Bulletproof glass" }, -- not on the owner's car: wished for this one, build .275
		{ 0x5FBD8E4D, 0x9AF48061, "Rims: SOB Deep Multispokes" }, -- from the owner's pictures of Kerosene's mod shop, build .273
		{ 0xACE68306, 0xFCCB5EA3, "Sheen of paint 1" },
		{ 0x7F520968, 0x7256CBC1, "Sheen of paint 2" },
		{ 0x05271C29, 0xC034E258, "Sheen of paint 3" },
		{ 0x68DBE4F2, 0xD8882D17, "Sheen of paint 4" },
		{ 0x32A87BF6, 0xBADDC54B, "Colour of the interior" },
		{ 0x1324C9DA, 0x05F7B77F, "Engine" },
		{ 0x03BC4FB4, 0x20D4DD0A, "Transmission" },
		{ 0xE6DE018F, 0x5AAC579B, "Suspension" },
		{ 0xCF237743, 0x587B20F4, "Nitrous / Boost" },
		{ 0xFB1F80FF, 0x7D4602ED, "Engine Tune" },
		{ 0xDA2AA669, 0x03B0DBD7, "Induction" },
		{ 0x39D5E253, 0xABF42764, "Rim Size" },
		{ 0xAFF34718, 0x8436FB70, "Wheel Width" },
		{ 0xF75A745A, 0x75DACCA4, "Camber (Front)" },
		{ 0x96C92330, 0xB7A12501, "Camber (Rear)" },
		{ 0x7C20A488, 0x33224FEE, "Track Width (Rear)" },
		{ 0x3DB98196, 0x3D7C5D6D, "Rim Offset (Rear)" },
		{ 0x17937B6A, 0x2A442D77, "Tire Sidewall" },
		{ 0x892F1B11, 0x7C226A9E, "Tire Tread" },
		{ 0x40665BB5, 0x899A9B73, "Tire Grip" },
		{ 0x1E262ED5, 0x19EDC355, "Tire Lettering" },
		{ 0x07BE9004, 0x6ECB0F56, "Center Caps" },
		{ 0x814A6407, 0x752077DC, "Brake Discs" },
		{ 0xE2F7859B, 0xE60939AE, "Calipers" },
		{ 0xDDB76582, 0xC613411D, "Caliper Stickers" },
		{ 0xFDB508CB, 0x7EDEED60, "Primary Paint" },
		{ 0x96853611, 0xF4C66348, "Secondary Paint" },
		{ 0x5A3D8325, 0x5ABD7FEF, "Pearlescent / Third Paint" },
		{ 0xE2A9482F, 0xB6831B62, "Fourth Paint" },
		{ 0x805D8F10, 0xB96B3FAB, "Livery / Wrap" },
		{ 0x46268FEE, 0x6DAA28BF, "Livery Layer 2" },
		{ 0xFA976E8F, 0x70E4D4CF, "Partner Tags" },
		{ 0x659DA09B, 0xC248C010, "Hood" },
		{ 0x2A1B3FE0, 0xAC33F140, "Exhaust Flames" },
		{ 0x1EAD7C99, 0x23EC9125, "Headlight Tint" },
		{ 0x75139CD6, 0x3D6B5B2B, "Window Tint (Front)" },
		{ 0x1466F110, 0x951D9C0C, "Windscreen Tint" },
		{ 0x312AAB15, 0xDE6C6DB6, "Window Tint (Rear)" },
		{ 0x40C38113, 0x83F17461, "Rear Windscreen Tint" },
		{ 0xA008B82C, 0x19F49B7B, "Window Tint 1" },
		{ 0x8ECA95B0, 0x876F6D18, "Window Tint 2" },
		{ 0xA6C3459D, 0x01477E15, "Window Tint 3" },
		{ 0x6E24E5B7, 0x960BAE2B, "Radio" },
		{ 0x75939B79, 0xF3228B66, "Wear" },
		{ 0x5F826643, 0xB2C8126D, "Wear Lock" },
	} } },
} :: any
function NPC.load(): any
	local P = NPC.CROWD
	if P.list then return P.list end
	local ok, d = SLOW.heist_data("heist_npcs")
	P.list = {}
	if ok and type(d) == "table" then
		if d.show == false then P.show = false end
		P.react = d.react == true
		if P.react then P.walk = true end
		for _, n in (type(d.list) == "table" and d.list or {}) do
			if type(n) == "table" and type(n.x) == "number" and NPC.TYPES[n.kind or ""] then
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
function NPC.looks(n: any): any return NPC.TYPES[n.kind][2] end
function NPC.name(n: any): string
	local k, all = 0, NPC.load()
	for _, o in all do
		if o.kind == n.kind then k += 1 end
		if o == n then break end
	end
	return NPC.TYPES[n.kind][1] .. " " .. k
end
-- NOBODY APPEARS BEFORE HER EYES (wished by the user, build .242). Customers, staff and guards of the big bank were put on their places one by one, the nearest first, whether she looked
-- there or not. Now a place is only filled while it is out of the picture (with a reserve of 60 degrees to each side, she may be turning) or behind a wall or floor. So that the bank is not
-- empty when she comes in, they start farther away (people_from). Up to 45 m glass does not hide anybody; farther away it does: that is how the hall fills while she comes along the street.
local FADED = { "0x20D007B80AB8D37F", "->b" } -- CAMERA::IS_SCREEN_FADED_OUT
local function wall(ped: any, ax: number, ay: number, az: number, bx: number, by: number, bz: number, glass: boolean): boolean? -- between a and b? glass = it counts as a wall. nil = no answer
	local probe = nat(N.LOS_PROBE, ax, ay, az, bx, by, bz, 1, ped, glass and 4 or 7)
	if type(probe) ~= "number" or probe == 0 then return nil end
	local hit, hp, hn, he = buffer.create(64), buffer.create(64), buffer.create(64), buffer.create(16)
	nat(N.SHAPE_RESULT, probe, hit, hp, hn, he, false)
	return buffer.readi32(hit, 0) ~= 0
end
function NPC.shown(ped: any, x: number, y: number, z: number): boolean -- would she see somebody there? z = the middle of him
	if CFG.people_hidden == false or nat(FADED) == true then return false end
	if not DeathSquad.in_view(x, y, z, 1.2) then return false end
	local cx, cy, cz = nat(N.CAM_COORD)
	if type(cx) ~= "number" then return false end
	local glass = dist(cx, cy, cz, x, y, z) > 45.0
	for _, up in { 0.7, -0.6 } do -- head and legs
		if wall(ped, cx, cy, cz, x, y, z + up, glass) ~= true then return true end
	end
	return false
end
function NPC.drop(n: any): ()
	local L = NPC.CROWD.live[n]
	NPC.CROWD.live[n] = nil
	if L then Animation.free(L.e) SLOW.kill(L.e, true) end
end
-- back to his place and what he did there, on his own feet
function NPC.back(n: any, L: any): ()
	local act = n.act or NPC.TYPES[n.kind][3]
	Animation.act(L.e, { spot = { x = n.x, y = n.y, z = n.z, h = n.h }, scenario = act ~= "still" and act or nil,
		order = act == "still" and function(e: any) SLOW.gar_call("0x126CE6A66E641EC1", "h,i32->", e, -1) end or nil })
end
-- only for somebody who was just made: he is PUT there
function NPC.place(n: any): ()
	local L = NPC.CROWD.live[n]
	if not L or not NPC.ok(L.e) then return end
	if n.chair then
		NPC.seat(n)
		NPC.sit_pose(n, L)
		return
	end
	L.sit = nil
	nat(N.CLEAR_TASKS, L.e, false, false)
	nat(N.SET_COORDS, L.e, n.x, n.y, n.z, false, false, false, 0.0)
	nat(N.SET_ENTITY_HEADING, L.e, n.h)
	local act = n.act or NPC.TYPES[n.kind][3]
	Props.hold(L.e, false)
	if act == "still" then
		SLOW.gar_call("0x126CE6A66E641EC1", "h,i32->", L.e, -1)
	else
		SLOW.gar_call("0xEDD6EAB0ADB4ABC9", "h,u32,i32,b,u32,f32,b->", L.e, vise.joaat(act), -1, true, 0, n.h, false)
	end
end
NPC.SIT = {
	desk = { f = "ambient@scenarios@itemuse@sit@chair@attable@feettogether@handsontable@female_a@average@base",
		m = "ambient@scenarios@itemuse@sit@chair@attable@feettogether@handsontable@male_a@average@base" },
	easy = { f = "ambient@scenarios@itemuse@sit@chair@leanback@legscrossed@rlegoverlleg@bhandsonbthighs@female_a@base",
		m = "ambient@scenarios@itemuse@sit@chair@leanback@feettogether@bhandsonbthighs@male_a@base" },
} :: any
function NPC.seats(): any
	local P = NPC.CROWD
	if not P.seats then
		local ok, d = SLOW.heist_data("heist_seats")
		P.seats = ok and type(d) == "table" and d or {}
		for k, o in table.clone(P.seats) do if type(o) ~= "table" or (o.u == 1 and o.f == 0 and o.s == 0) then P.seats[k] = nil end end
	end
	return P.seats
end
function NPC.seat(n: any): ()
	local c = n.chair
	local o = NPC.seats()[c.m or "any"] or { f = 0.0, s = 0.0, u = 0.0, t = 0.0 }
	local fx, fy = -math.sin(c.h), math.cos(c.h)
	n.x, n.y, n.z = c.x + fx * o.f + fy * o.s, c.y + fy * o.f - fx * o.s, c.z + o.u
	n.h = (c.h + o.t) % (2 * math.pi)
end
function NPC.head(e: any): number?
	local ok, i = pcall(nat, N.PED_BONE, e, 31086)
	if not ok or type(i) ~= "number" or i < 0 then return nil end
	local ok2, _, _, bz = pcall(vise.native.call, "0xCB97E35A7D305AF1", "h,i32->v3", e, i)
	local _, _, z = nat(N.GET_ENTITY_COORDS, e, true)
	if not ok2 or type(bz) ~= "number" or type(z) ~= "number" or bz == 0 then return nil end
	return bz - z
end
function NPC.sit_pose(n: any, L: any): ()
	local looks = NPC.looks(n)
	local name = looks[((n.look or 1) - 1) % #looks + 1]
	local woman = string.sub(name, 2, 4) == "_f_"
	local act = n.act or (n.kind == "customer" and "sit_chair" or "sit_chair_atdesk_computer")
	local set = act == "sit_chair" and NPC.SIT.easy or NPC.SIT.desk
	local dh, ch = vise.joaat(woman and set.f or set.m), vise.joaat("base")
	nat(N.REQ_ANIM_DICT, dh)
	for _ = 1, 120 do
		if nat(N.ANIM_DICT_LOADED, dh) == true then break end
		vise.wait(0)
	end
	LOGN.n = 0
	if nat(N.ANIM_DICT_LOADED, dh) ~= true then if LOGS then log_("people: " .. NPC.name(n) .. ": the sitting pose did not load") end return end
	L.dh, L.ch = dh, ch
	local ways = { "clip, held", "clip, free", "clip, whole body", "scenario" }
	local first = NPC.SIT.way or 1
	for k = 0, #ways - 1 do
		local w = (first - 1 + k) % #ways + 1
		if not NPC.ok(L.e) then return end
		nat(N.CLEAR_TASKS, L.e, false, false)
		Props.hold(L.e, w == 1)
		nat(N.SET_COORDS, L.e, n.x, n.y, n.z, false, false, false, 0.0)
		nat(N.SET_ENTITY_HEADING, L.e, n.h)
		local sure = NPC.SIT.way == w
		for _ = 1, sure and 8 or 25 do vise.wait(0) end
		if not NPC.ok(L.e) then return end
		local h0 = L.stand or NPC.head(L.e)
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
		if not NPC.ok(L.e) then return end
		if w < 4 then on2 = nat(N.IS_PLAYING_ANIM, L.e, dh, ch, 3) == true end
		local h1 = NPC.head(L.e)
		local _, _, z1 = nat(N.GET_ENTITY_COORDS, L.e, true)
		local low = h1 ~= nil and h1 < (L.stand or 0.65) - 0.15
		LOGN.n = 0
		if LOGS then log_(string.format("people: %s (%s), sitting by %s: playing %s, then %s; head %.2f before, %.2f after, body moved %.2f: %s", NPC.name(n), woman and "woman" or "man",
			ways[w], tostring(on1), tostring(on2), h0 or -9, h1 or -9, (tonumber(z1) or n.z) - n.z, low and "sits" or h1 == nil and on2 and "sits, as far as I can tell" or "does not sit")) end
		if low or (h1 == nil and on2) then
			NPC.SIT.way = w
			L.sit = w < 4
			return
		end
	end
	SLOW.say_dev("dev_not_sitting", NPC.name(n))
end
function NPC.sit_again(n: any, L: any, now: boolean?): ()
	if not L.sit or not L.dh or not NPC.ok(L.e) then return end
	local prm = anim_params(L.dh, L.ch, { name = "sit", dur = -1, flags = NPC.SIT.way == 3 and 9 or 1 })
	buffer.writef32(prm, 0x20, 0.6) -- the game let him do something else: sit down again slowly
	if NPC.SIT.way == 3 then buffer.writef32(prm, 0x50, -1.0) end
	if now then buffer.writef32(prm, 0x20, 0.0) buffer.writef32(prm, 0x50, 0.0) end
	nat(N.PLAY_SCRIPTED_ANIM, L.e, prm)
end
-- old = who stood there before we made ours: never one of them
function NPC.find(ped, n: any, key: string, old: any): any
	local function ours(e: any): boolean return SLOW.MINE[e] == true or old ~= nil and not old[e] end
	local function taken(e: any): boolean
		for _, L in NPC.CROWD.live do if L.e == e then return true end end
		return e == ped
	end
	for _, o in SLOW.scan_near(ped, n.x, n.y, n.z, 1.6, true) do
		if Props.is(o.m, key) and not taken(o.e) and ours(o.e) then return o.e end
	end
	local out = buffer.create(16)
	local ok, hit = pcall(vise.native.call, "PED::GET_CLOSEST_PED", "v3,f32,b,b,buf,b,b,b,b->b", n.x, n.y, n.z, 1.6, true, true, out, false, false, false, false)
	if ok and hit == true then
		local e = buffer.tostring(out)
		if vise.native.handle_valid(e) and not taken(e) and SLOW.model_of(e) == key and ours(e) then return e end
	end
	return nil
end
function NPC.spawn(ped, n: any): ()
	local P = NPC.CROWD
	local L = P.live[n] or { try = 0 }
	P.live[n] = L
	L.try += 1
	local looks = NPC.looks(n)
	local name = looks[((n.look or 1) - 1) % #looks + 1]
	local key = "0x" .. string.upper(string.sub(tostring(vise.mm3_64(name)), 3))
	Props.want(key)
	for _ = 1, 180 do
		if Props.loaded(key) then break end
		vise.wait(0)
	end
	local loaded, why = Props.loaded(key), ""
	if NPC.shown(ped, n.x, n.y, n.z) then -- she has turned this way while his look was loading
		L.try -= 1
		pcall(vise.native.call, "STREAMING::SET_MODEL_AS_NO_LONGER_NEEDED", "u64->", key)
		return
	end
	L.e = NPC.find(ped, n, key, L.old)
	if loaded and not L.e then
		L.old = L.old or SLOW.seen_near(ped, n.x, n.y, n.z, 6.0)
		local ok, yes = pcall(vise.native.call, "VISE::_CREATE_PED", "u64,v3,f32->i32", key, n.x, n.y, n.chair and n.chair.z or n.z - 1.0, n.h)
		why = ok and tostring(yes) or tostring(yes)
		if ok and yes == 1 then
			for f = 1, 180 do
				vise.wait(0)
				if f % 2 == 0 then L.e = NPC.find(ped, n, key, L.old) end
				if L.e then break end
			end
		end
	end
	pcall(vise.native.call, "STREAMING::SET_MODEL_AS_NO_LONGER_NEEDED", "u64->", key)
	if L.e then SLOW.MINE[L.e], L.old = true, nil end
	LOGN.n = 0
	if LOGS then log_(string.format("people: %s (%s) at %.2f, %.2f, %.2f: %s", NPC.name(n), name, n.x, n.y, n.z,
		L.e and "there" or not loaded and "the look did not load" or "did not spawn, answer " .. why)) end
	if L.e and P.live[n] ~= L then
		SLOW.kill(L.e, true)
		return
	end
	if not L.e then return end
	L.try = 0
	Props.show(L.e, true)
	SLOW.gar_call("0xE2618458F20896D4", "h,i32,b->", L.e, 255, false)
	pcall(vise.native.call, "ENTITY::SET_ENTITY_AS_MISSION_ENTITY", "h,b,b->", L.e, true, true)
	-- Everybody keeps the game's own reactions (greeting, provoking, being bumped), also on a chair: npc_tick seats them again when needed.
	SLOW.gar_call("0x9268240B607556B2", "h,b->", L.e, false)
	NPC.place(n)
end
function NPC.near(ped, r: number, kind: string?): any
	local x, y, z = nat(N.GET_ENTITY_COORDS, ped, true)
	local best, bd = nil, r
	for _, n in NPC.load() do
		local d = dist(x, y, z, n.x, n.y, n.z)
		if d < bd and (not kind or n.kind == kind) then best, bd = n, d end
	end
	return best
end
function NPC.walk(n: any, L: any, dt: number): ()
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
			if not NPC.go(e, q.x, q.y, q.z, 1.0) then if LOGS then log_("people: walking order failed") end end
		end })
		return
	end
	L.go += dt
	local there = math.sqrt((ex - q.x) ^ 2 + (ey - q.y) ^ 2) < 1.0
	if there or L.go > 45.0 or (L.go > 6.0 and L.go < 6.5 and math.sqrt((ex - L.sx) ^ 2 + (ey - L.sy) ^ 2) < 0.4) then
		LOGN.n = 0
		if L.said == nil or not there then L.said = true if LOGS then log_(string.format("people: %s %s point %d after %.0f s", NPC.name(n), there and "reached" or "did not get to", L.i, L.go)) end end
		if not there and not L.told then L.told = true SLOW.say_dev("dev_no_way", NPC.name(n), L.i) end
		L.i, L.go, L.wait = L.i % (#route + 1) + 1, nil, there and 3.0 or 1.0
		if there and n.kind ~= "patrol" and n.kind ~= "guard" then
			L.wait = 5.0 + math.random() * 9.0
			local act = n.act or NPC.TYPES[n.kind][3]
			-- his last steps first; at his own place he turns the way he stood
			if act ~= "still" then Animation.act(L.e, { settle = true, scenario = act, spot = q == n and { x = n.x, y = n.y, z = n.z, h = n.h } or nil }) end
		end
	end
end
NPC.EYE = { t = 0.0, shot = 0.0, count = 0, dead = {}, seen_t = 0.0, away = 0.0 } :: any
NPC.EYE_FREE = { public = true, stairs = true, outside = true }
NPC.EYE_GUARD = { guard = true, patrol = true, swat = true }
-- The ped's own voice: PLAY_PED_AMBIENT_SPEECH_NATIVE with the request layout from the VISE doc ambient-speech-1.0.2.1.md.
-- Contexts heard in game (doc, section 3): taunt 0x7544FF0B, insult 0xA2BF3AD2. The ped needs an ambient voice; a ped
-- whose voice bank lacks the context stays silent, which the game does not report.
NPC.VOICE = { taunt = 0x7544FF0B, insult = 0xA2BF3AD2 } :: any
-- NOBODY EVER SAID A WORD (reported by the user, build .264: on the roof they only ring the alarm). All logs: the game refused both lines every time, from every guard (80 of 80): as the doc says, the
-- call takes only "default level" lines. So the next ways are tried, one every 0.4 seconds while he warns her, until the GAME says that he is talking; that one is kept for all later warnings
-- (saved). The ways: the same lines with the game's "force" parameters, and lines for intruders by name. A line's number is the unfinished one-at-a-time hash of its name (checked: generic_greet,
-- greet_friendly). Which of them exist is not known, so vise.log says which was heard, or that none was.
local function line_hash(name: string): number
	local h = 0
	for i = 1, #name do
		h = bit32.band(h + string.byte(name, i), 0xFFFFFFFF)
		h = bit32.band(h + bit32.lshift(h, 10), 0xFFFFFFFF)
		h = bit32.bxor(h, bit32.rshift(h, 6))
	end
	return h
end
NPC.LINES = { ways = {}, i = 0, t = 0.0, who = nil, good = nil, tried = 0 } :: any
for _, p in { 0xF85DD899, 0xA7D938A5, 0x3CA9FB81 } do -- force, what the game's scripts pass, standard
	for _, c in { 0xA2BF3AD2, 0x7544FF0B } do NPC.LINES.ways[#NPC.LINES.ways + 1] = { c, p } end
end
for _, name in { "provoke_trespass", "trespass", "trespassing", "trespass_warning", "warning_trespass", "guard_trespass", "provoke_generic", "generic_warning", "criminal_warning", "challenge_threaten", "generic_insult_high",
	"generic_insult_med", "generic_insult", "generic_threaten", "threaten", "warning", "get_out", "leave_area", "stay_back" } do
	for _, p in { 0xF85DD899, 0xA7D938A5 } do NPC.LINES.ways[#NPC.LINES.ways + 1] = { line_hash(name), p } end
end
function NPC.speak_tick(ped: any, dt: number): () -- every frame, while somebody warns her
	local V = NPC.LINES
	local who = V.who
	if not who then return end
	local L = NPC.CROWD.live[who]
	if CFG.ped_voices == false or not L or not NPC.ok(L.e) then V.who = nil return end
	V.t -= dt
	if V.t > 0.0 then return end
	V.t = 0.4
	if V.asked and (tonumber(SLOW.gar_call("0x56C92433B5671DD7", "h->u32", L.e)) or 0) ~= 0 then -- he talks
		if V.good ~= V.asked then
			V.good = V.asked
			pcall(vise.storage.set, "guard_line", V.good)
			if LOGS then log_(string.format("people: %s was HEARD, way %d: line 0x%08X, parameters 0x%08X", NPC.name(who), V.good, V.ways[V.good][1], V.ways[V.good][2])) end
		end
		V.who, V.asked = nil, nil
		return
	end
	V.n += 1
	if V.n > 24 then
		V.who, V.asked = nil, nil
		if LOGS then log_(string.format("people: %s: no line was heard, tried up to way %d of %d", NPC.name(who), V.i, #V.ways)) end
		return
	end
	if V.good and V.n <= 2 then V.asked = V.good else V.i = V.i % #V.ways + 1 V.asked = V.i end
	NPC.speak(who, V.ways[V.asked][1], V.ways[V.asked][2], ped)
end
function NPC.speak(who: any, context: number, params: number?, to: any): any
	if CFG.ped_voices == false then return nil end
	local L = NPC.CROWD.live[who]
	if not L or not NPC.ok(L.e) then return nil end
	local req = buffer.create(0x48)
	buffer.writeu32(req, 0x10, context)
	buffer.writeu32(req, 0x14, 1)
	buffer.writei32(req, 0x18, -1)
	buffer.writeu32(req, 0x1C, params or 0xA7D938A5)
	if type(to) == "string" and #to == 16 then buffer.writestring(req, 0x2C, to) end -- whom he speaks to
	buffer.writeu32(req, 0x24, 4)
	buffer.writeu32(req, 0x28, 2)
	buffer.writeu32(req, 0x40, 2)
	buffer.writeu32(req, 0x44, 0x00010101)
	local ok, res = pcall(vise.native.call, "0xD72BDB9D71FB0122", "h,buf->b", L.e, req)
	NPC.VOICE.n = (NPC.VOICE.n or 0) + 1
	if NPC.VOICE.n <= 6 then LOGN.n = 0 if LOGS then log_(string.format("people: %s speaks (context 0x%08X): call %s, answer %s", NPC.name(who), context, tostring(ok), tostring(res))) end end
	return ok and res == true
end
-- TALKING TO PEOPLE is left to the game (Greet / Provoke, its own answers, faces and gestures): no lines, subtitles or orders from the mod.
-- This only reads and logs, so a silent person can be explained: may he be talked to, has he a voice, did the game let him respond.
NPC.TALK = { told = 0 } :: any
function NPC.talk(ped, x: number, y: number, z: number): ()
	local T, best, bd = NPC.TALK, nil, 3.0
	if T.told >= 40 then return end
	for n, L in NPC.CROWD.live do
		if L.e and NPC.ok(L.e) then
			local ex, ey, ez = nat(N.GET_ENTITY_COORDS, L.e, true)
			if type(ex) == "number" and math.abs(ez - z) < 1.8 then
				local d = math.sqrt((ex - x) ^ 2 + (ey - y) ^ 2)
				if d < bd then best, bd = n, d end
			end
		end
	end
	if not best then return end
	local L = NPC.CROWD.live[best]
	if not L.asked then
		L.asked = true
		T.told += 1
		LOGN.n = 0
		if LOGS then log_(string.format("people: %s: the game lets her talk to him: %s, voice: %s, speech off: %s", NPC.name(best),
			tostring(SLOW.gar_call("0xFD2A24DE2B008690", "h->b", L.e)), -- _GET_IS_PED_ALLOWED_TO_INTERACT
			tostring(SLOW.gar_call("0xAB0564C417F0A05F", "h->u64", L.e)), -- GET_AMBIENT_VOICE_NAME_HASH, zero = no voice
			tostring(SLOW.gar_call("0x95D3C0006CD3D2F6", "h->b", L.e)))) end -- IS_AMBIENT_SPEECH_DISABLED
	end
	local how = SLOW.gar_call("0x14C1554868ED714E", "h,h->b", L.e, ped) == true and "greeting" -- GET_IS_PED_RESPONDING_TO_POSITIVE_INTERACTION
		or SLOW.gar_call("0x1991F7DB3CDE4539", "h,h->b", L.e, ped) == true and "provocation" or nil -- ..._NEGATIVE_INTERACTION
	local line = how and tonumber(SLOW.gar_call("0x56C92433B5671DD7", "h->u32", L.e)) or 0 -- _GET_PLAYING_SPEECH_CONTEXT
	if how and (L.resp ~= how or (line ~= 0 and L.line ~= line)) then
		T.told += 1
		LOGN.n = 0
		if LOGS then log_(string.format("people: %s responds to her %s (game), says 0x%08X", NPC.name(best), how, line)) end
		L.line = line
	end
	L.resp = how
end
-- A warning is only the ped's own game voice (no subtitle): the harder line first when she was warned before.
function NPC.eye_say(who: any, hard: boolean): ()
	local V = NPC.LINES
	if V.good == nil then
		local ok, was = pcall(vise.storage.get, "guard_line")
		V.good = ok and type(was) == "number" and V.ways[was] and was or nil
	end
	V.who, V.hard, V.n, V.t, V.asked = who, hard, 0, 0.0, nil
end
function NPC.eye_reset(why: string): ()
	local E, P = NPC.EYE, NPC.CROWD
	for _, n in NPC.load() do NPC.drop(n) end
	P.live, P.t = {}, 0
	E.alarm, E.who, E.count, E.dead, E.grace, E.seen_t, E.shot = nil, nil, 0, {}, nil, 0.0, 0.0
	E.case, E.last, E.stir = nil, nil, nil
	LOGN.n = 0
	if LOGS then log_("eyes: back to normal, " .. why) end
end
-- MAY SHE BE HERE? Restricted is only what is mapped as restricted, on its own floor. Up to build .191 every place that is not on the map counted as restricted
-- unless it lay as high as the lobby, and a staff room reached 2.8 m above its floor: stairs between two floors and the moving elevator were "restricted"
-- (reported by the user).
NPC.FLOOR = 1.3 -- metres above or below the floor of a room that still are this room; more = she is on some stairs
function NPC.eye_zone(x: number, y: number, z: number): (boolean, string)
	local E = NPC.EYE
	if SLOW.LIFT and SLOW.LIFT.inside then E.last_free = true return true, "elevator" end
	local r = SLOW.room_at(x, y, z)
	if r and (NPC.EYE_FREE[r.kind] or math.abs(z - r.z) <= NPC.FLOOR) then
		E.last_free = NPC.EYE_FREE[r.kind] == true
		return E.last_free, r.kind
	end
	-- not mapped: a doorway or a corner of the restricted room she was in still belongs to it, everything else is free
	if E.last_free == false then
		local near = SLOW.room_near(x, y, z)
		if near and not NPC.EYE_FREE[near.kind] and math.abs(z - near.z) <= NPC.FLOOR then return false, near.kind end
		E.last_free = nil
	end
	return true, "no room"
end
-- Somebody who sits gets up, all of it through Animation.act: the clip blends out while he is lifted to standing height (he sat 0.94 m lower: up to build .171
-- he stood in the floor after that and was stuck in place, reported by the user), then one step out of the chair, to the right, the left or the back,
-- whichever works. The chair stops colliding meanwhile. L.rise = seconds he has been at it, nil = done; nobody gives him an order before that.
NPC.OUT = { { 0.0, 0.8 }, { 0.0, -0.8 }, { -0.9, 0.0 } } -- metres ahead, to the right
function NPC.rise_step(n: any, L: any, way: number): ()
	local c, o = n.chair or n, NPC.OUT[way]
	local fx, fy = -math.sin(c.h), math.cos(c.h)
	local z = n.chair and c.z + 0.94 or n.z
	Animation.act(L.e, { clip = way == 1 and { L.dh, L.ch, 0.9 } or nil, up = way == 1 and z or nil, wait = 1.4, pace = 1.0,
		spot = { x = n.x + fx * o[1] + fy * o[2], y = n.y + fy * o[1] - fx * o[2], z = z },
		order = function(e: any)
			local x, y = nat(N.GET_ENTITY_COORDS, e, true)
			local out = type(x) == "number" and (x - n.x) ^ 2 + (y - n.y) ^ 2 > 0.16
			if not out and way < #NPC.OUT and L.rise then
				return NPC.rise_step(n, L, way + 1)
			end
			LOGN.n = 0
			if LOGS then log_(string.format("people: %s %s", NPC.name(n), out and "is out of the chair, way " .. way or "did not get away from the chair")) end
			L.risen = true
		end })
end
function NPC.rise(n: any, L: any, why: string): boolean
	if not L.sit or not NPC.ok(L.e) then return false end
	L.sit, L.rise, L.risen, L.up = nil, 0.0, nil, true
	local c = n.chair
	if c and c.m then
		local seat = Props.near(c.x, c.y, c.z, 1.0, c.m)
		if seat ~= nil and vise.native.handle_valid(seat) then
			Props.hold(seat, true)
			Props.solid(seat, false)
		end
	end
	LOGN.n = 0
	if LOGS then log_("people: " .. NPC.name(n) .. " gets up from the chair (" .. why .. ")") end
	NPC.rise_step(n, L, 1)
	return true
end
function NPC.eye_order(ped, n: any, L: any): ()
	if not NPC.ok(L.e) then return end
	local guard = NPC.EYE_GUARD[n.kind] == true
	-- A guard still falling or on the floor after a punch is not ordered yet (the alarm loop asks again every 0.15 s):
	-- clearing his tasks mid-fall made him snap upright. Once he is up, the combat task replaces his old one smoothly.
	if guard and (NPC.falls(L.e) or NPC.down(L.e) or L.lies) then return end
	local sat = L.sit
	if L.rise or NPC.rise(n, L, "alarm") then -- ordered as soon as he stands
		L.calm = L.calm or sat
		return
	end
	local calm = L.calm
	L.guards = nil
	L.busy, L.sit, L.order_t = true, nil, 6.0
	Animation.free(L.e)
	if guard then
		Props.hold(L.e, false)
		SLOW.gar_call("0x9268240B607556B2", "h,b->", L.e, false)
		if not L.gun then
			L.gun = true
			pcall(vise.native.call, "WEAPON::_GIVE_WEAPON_COLLECTION_TO_PED", "h,u32,u32->", L.e, 0xADBC0C67, 0x066532DD)
		end
		L.mode, L.lost, L.look, L.wait_t = "ready", 0.0, 0.0, 0.0 -- what he does now is decided in eye_hunt, by what he can see
		L.last = NPC.EYE.last -- where the alarm went off
	else
		local cower = calm or math.random() < 0.35
		Props.hold(L.e, false)
		Animation.act(L.e, { wait = 0.9, order = function(e: any)
			if cower then pcall(vise.native.call, "TASK::TASK_COWER", "h,i32,h,i32->", e, -1, ped, 0)
			else pcall(vise.native.call, "TASK::TASK_FLEE_PED", "h,h,i32,u64->", e, ped, 0, "0x0000000000000000") end
		end })
	end
end
-- NOBODY IN THE SAME PLACE (reported by the user: some ducked at the same coordinates). After the alarm, twice a second: two who are not on the move and nearer to each other than
-- people_apart: the one who comes later in the list gets up, goes a step or two to a free place in the same room and ducks there. Three times at most for one person.
function NPC.apart(ped: any, step: number): ()
	local E, need = NPC.EYE, math.clamp(tonumber(CFG.people_apart) or 0.9, 0.0, 2.0)
	E.apart_t = (E.apart_t or 0.0) - step
	if need <= 0.0 or E.apart_t > 0.0 then return end
	E.apart_t = 0.5
	local at = {}
	for _, n in NPC.load() do
		local L = NPC.CROWD.live[n]
		if L and NPC.ok(L.e) and not E.dead[n] and not L.out then
			local x, y, z = nat(N.GET_ENTITY_COORDS, L.e, true)
			if type(x) == "number" then
				at[#at + 1] = { n = n, L = L, x = x, y = y, z = z, still = (tonumber(nat({ "ENTITY::GET_ENTITY_SPEED", "h->f32" }, L.e)) or 0.0) < 0.4 }
			end
		end
	end
	local function free(x: number, y: number, z: number, me: any): boolean
		for _, o in at do if o ~= me and math.abs(o.z - z) < 1.5 and (o.x - x) ^ 2 + (o.y - y) ^ 2 < (need + 0.1) ^ 2 then return false end end
		return true
	end
	for i, a in at do
		local L = a.L
		if not a.still or L.rise or L.sit or NPC.EYE_GUARD[a.n.kind] or NPC.falls(L.e) or Animation.acting(L.e) or (L.moved or 0) >= 3 then continue end
		local near = false
		for j = 1, i - 1 do
			local b = at[j]
			near = near or b.still and math.abs(b.z - a.z) < 1.5 and (b.x - a.x) ^ 2 + (b.y - a.y) ^ 2 < need * need
		end
		if not near then continue end
		L.moved = (L.moved or 0) + 1
		local room = SLOW.room_at(a.x, a.y, a.z)
		local turn = math.random() * 6.28
		for k = 0, 15 do
			local r, w = need + (k < 8 and 0.3 or 1.0), turn + k * 0.785
			local x, y = a.x + math.cos(w) * r, a.y + math.sin(w) * r
			if free(x, y, a.z, a) and SLOW.room_at(x, y, a.z) == room and SLOW.ray(L.e, a.x, a.y, a.z, x + math.cos(w) * 0.3, y + math.sin(w) * 0.3, a.z) == nil then
				a.x, a.y = x, y
				if L.moved == 1 then if LOGS then log_("people: " .. NPC.name(a.n) .. " ducks in somebody else's place, goes a step aside") end end
				Animation.act(L.e, { wait = 0.6, pace = 2.0, spot = { x = x, y = y, z = a.z }, order = function(e: any)
					pcall(vise.native.call, "TASK::TASK_COWER", "h,i32,h,i32->", e, -1, ped, 0)
				end })
				break
			end
		end
	end
end
-- a guard after the alarm: NPC.guard_hunt in part 1. Back at his post he only attacks in restricted areas.
function NPC.eye_hunt(ped, n: any, L: any, x: number, y: number, z: number, ex: number, ey: number, ez: number, step: number, free: boolean): ()
	local E = NPC.EYE
	L.look = (L.look or 0) - step
	if L.look > 0 then return end
	L.look = 0.3
	if NPC.falls(L.e) or NPC.down(L.e) then NPC.fell(L) return end -- falling, on the floor, knocked out: no orders
	-- as at the small banks: the red zone is over AND the stars are gone for guard_calm_seconds
	local Z = SLOW.heist.zones[99]
	local calm = not (Z and not Z.retreating) and (E.clear or 0) >= (tonumber(CFG.guard_calm_seconds) or 8.0)
	-- how well he aims (guard_accuracy, 1-100; 0 = the game decides). Read back now and then: the game puts its own value back
	local aim = math.floor(math.clamp(tonumber(CFG.guard_accuracy) or 65, 0, 100))
	L.aim_t = (L.aim_t or 0.0) - 0.3
	if aim > 0 and L.aim_t <= 0 then
		L.aim_t = 1.5
		local ok, has = pcall(vise.native.call, "PED::GET_PED_ACCURACY", "h->i32", L.e)
		if not ok or type(has) ~= "number" or math.abs(has - aim) > 1 then
			local set = pcall(vise.native.call, "PED::SET_PED_ACCURACY", "h,i32->", L.e, aim)
			if not L.aim_said then
				L.aim_said = true
				if LOGS then log_(string.format("guards: aim of %s: was %s, set to %d (accepted=%s)", NPC.name(n), tostring(has), aim, tostring(set))) end
			end
		end
	end
	NPC.guard_hunt(ped, L, { name = NPC.name(n), home = n, calm = calm, blind = calm and free }, x, y, z, ex, ey, ez)
end
-- The game's own robbery-site alarm (siren, bank lockdown) for the Big One, once per run, unless the alarm was cut at the
-- security PC. Same native the eight banks use (_TRIGGER_ROBBERY_SITE_ALARM, u32 site id from the nearest robbery site).
-- again = a door was forced or the vault blown: it rings also when it has rung before and when the box on the roof is cut (big_cut_keeps_quiet), at most every 3 seconds
function NPC.bank_alarm(again: boolean?): ()
	local C = SLOW.cards
	local now = SLOW.FR and SLOW.FR.n or 0
	if again and C.alarm_cut and CFG.big_cut_keeps_quiet == true then return end
	if C.native_alarm and (not again or NPC.rang and now >= NPC.rang and now - NPC.rang < 180) then return end
	NPC.rang = now
	local site = nat({ "0x9CC1940246AC4957", "v3,f32,b,b->u32" }, -966.0, -1242.0, 0.0, 120.0, false, false)
	LOGN.n = 0
	if type(site) == "number" and site > 0 and site < 4294967295 then
		C.native_alarm = true
		nat({ "0x458EBEB961382E0A", "u32->" }, site)
		if LOGS then log_("Big One: the game's own bank alarm triggered, site " .. tostring(site)) end
	else
		if LOGS then log_("Big One: no robbery site found for the game's own alarm (" .. tostring(site) .. ")") end
	end
end
function NPC.eye_alarm(ped, why: string, line: string, who: any): ()
	local E, P = NPC.EYE, NPC.CROWD
	local loud = why == "forced door" or why == "blown door"
	local cut = SLOW.cards.alarm_cut == true and not (loud and CFG.big_cut_keeps_quiet ~= true)
	DeathSquad.big_alarm(why, cut) -- every alarm, also the second one and also with the alarm box cut
	SLOW.big_clock_set(nil) -- no countdown any more
	local lx, ly, lz = nat(N.GET_ENTITY_COORDS, ped, true)
	E.clear, E.case = 0.0, nil
	E.last = type(lx) == "number" and type(ly) == "number" and type(lz) == "number" and { x = lx, y = ly, z = lz } or nil -- the alarm tells where
	if E.alarm then
		if loud then NPC.bank_alarm(true) end
		return
	end
	E.alarm, E.who = why, nil
	LOGN.n = 0
	if LOGS then log_(string.format("eyes: ALARM, %s, noticed by %s, alarm cut: %s, highest stars allowed: %s", why, who and NPC.name(who) or "?", tostring(cut), tostring(nat(N.GET_MAX_WANTED)))) end
	Notice.show("trouble") -- the game's own notice, the same as at the small banks; the reason stands in the log above
	if not cut then NPC.bank_alarm(loud) end
	if not cut then
		local w = nat(N.GET_WANTED, ped)
		if type(w) ~= "number" or w < CFG.wanted_on_alarm then SLOW.call_police(ped, CFG.wanted_on_alarm) end
	end
	for n, L in P.live do if not E.dead[n] then NPC.eye_order(ped, n, L) end end
end
function NPC.eye_may(n: any, d: number): boolean
	if not NPC.CROWD.react then return true end
	if NPC.EYE.alarm then return NPC.EYE_GUARD[n.kind] == true and d > 12.0 end
	return n.kind ~= "swat"
end
function NPC.eye_back(): ()
	local E = NPC.EYE
	local n = E.who
	E.who, E.grace, E.seen_t, E.away = nil, nil, 0.0, 0.0
	local L = n and NPC.CROWD.live[n]
	if L and not E.dead[n] then
		L.guards = nil
		L.busy, L.go, L.off = nil, nil, nil
		if not (NPC.CROWD.walk and n.route and #n.route > 0) and not n.chair and NPC.ok(L.e) then NPC.back(n, L) end
		if L.up and NPC.ok(L.e) then -- he got up for her: keep watch next to the chair in the game's own guard stance
			Animation.act(L.e, { settle = true, scenario = "stand_guard_unarmed" })
		end
	end
end
NPC.BLAST = 2.5 -- seconds from the blast of her charge to the alarm, for a guard who hears it (30 m); the others need a second more
NPC.EYE_STUN = {} :: any
for _, w in { "weapon_stungun", "weapon_stungun_mp", "weapon_stungun_01", "weapon_taser", "weapon_pistol_stungun", "weapon_stun_gun" } do NPC.EYE_STUN[vise.joaat(w)] = true end
function NPC.eye_quiet(ped): boolean
	local w = nat(N.GET_SELECTED_WEAPON, ped)
	local sil = SLOW.gar_call("0x272EFAD142263DCA", "h->b", ped) == true
	local quiet = sil or NPC.EYE_STUN[w] == true
	if NPC.EYE.said ~= w then
		NPC.EYE.said = w
		if LOGS then log_(string.format("eyes: she shoots, weapon 0x%08X, silenced: %s, counts as %s", tonumber(w) or 0, tostring(sil), quiet and "quiet" or "loud")) end
	end
	return quiet
end
-- The next three are adapted from Bank Heist Mod v1.1.5 by SIEMIPIER.
-- on the floor through her but not dead: he does not call anybody. Incapacitated or ragdoll. (IS_PED_IN_WRITHE, 0xD91829BF21492ADE, crashes inside the game, see NPC.evac_fallen.)
function NPC.eye_down(ped, L: any): boolean
	if not L.hit then
		L.hit = SLOW.gar_call("0xEEBC537984918413", "h,h,b,b->b", L.e, ped, true, true) == true or nil
		if not L.hit then return false end
	end
	if nat(N.INCAPACITATED, L.e) == true or NPC.falls(L.e) then NPC.fell(L) return true end
	return NPC.knocked(L.e) or L.fell == true and NPC.wounded(L.e, L, ped)
end
function NPC.eye_dirty(): boolean
	local E = NPC.EYE
	return E.alarm ~= nil or E.count > 0 or next(E.dead) ~= nil or E.case ~= nil
end
-- she died, or is suddenly somewhere else: the people of the bank start over, nobody shoots on sight when she comes back
NPC.EYE_LAST = {} :: any
function NPC.eye_fell(ped, x: number, y: number): ()
	local F = NPC.EYE_LAST
	local far = F.x and (x - F.x) ^ 2 + (y - F.y) ^ 2 > 3600
	F.x, F.y = x, y
	if not F.down and not NPC.eye_dirty() then return end
	local ok, dead = pcall(vise.native.call, "ENTITY::IS_ENTITY_DEAD", "h->b", ped)
	if ok and dead == true then F.down = true return end
	if F.down or far then
		NPC.eye_reset(F.down and "she is back on her feet" or "she is somewhere else now")
		F.down = nil
	end
end
-- She walks into a part of the bank where she may not be: two notices of the game, the second one when the first has faded out. Again after ten seconds
-- outside; the second one only once per visit. Nothing while she is wanted or the alarm is on: she knows by then.
NPC.SIGN = { inside = false, out = 99.0, wait = nil, told = false } :: any
NPC.SIGN_GAP = 1.0
function NPC.eye_sign(free: boolean, loud: boolean, step: number): ()
	local G = NPC.SIGN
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
		G.wait = not G.told and (tonumber(Notice.LIST.restricted.seconds) or 5.0) + NPC.SIGN_GAP or nil
		Notice.show("restricted")
	elseif G.wait then
		G.wait -= step
		if G.wait <= 0 then
			G.wait, G.told = nil, true
			Notice.show("restricted_witness")
		end
	end
end
-- GUARDS IN A RESTRICTED ROOM PROTECT IT (reported by the user: the penthouse security took no notice of her. They have no voice, so their warning was silent,
-- and nobody else did anything). Every guard who sees her there stops what he does and turns to her; the one who warns her walks up to her as well. They stay on her
-- until she has been out of their sight, or in an allowed room, for WATCH seconds, then they go back. The alarm takes over as before when she does not leave.
NPC.WATCH = 3.0
function NPC.eye_guard(ped, n: any, L: any, sees: boolean, x: number, y: number, z: number, ex: number, ey: number, ez: number, step: number): ()
	if L.rise or L.sit or NPC.falls(L.e) or NPC.down(L.e) then return end
	local G = L.guards
	if not G then
		if not sees then return end
		if L.busy then return end
		G = { t = 0.0, turn = 0.0, go = 0.0 }
		L.guards = G
		L.busy, L.go, L.off = true, nil, nil
		Animation.free(L.e)
		NPC.let_go(L.e)
		if LOGS then log_("eyes: " .. NPC.name(n) .. " has his eyes on her") end
	end
	G.t = if sees then 0.0 else G.t + step
	if G.t >= NPC.WATCH then
		L.guards, L.busy = nil, nil
		if NPC.EYE.who == n then L.busy = true return end -- he still warns her: NPC.eye_back sends him home
		if not (NPC.CROWD.walk and n.route and #n.route > 0) and not n.chair then NPC.back(n, L) end
		return
	end
	if not sees then return end
	G.turn -= step
	G.go -= step
	local dx, dy = x - ex, y - ey
	local d = math.sqrt(dx * dx + dy * dy)
	if NPC.EYE.who == n and d > 3.5 then
		if CFG.guard_native ~= false then -- THE GAME'S OWN (rule of the user, build .265): alert, and TASK_INVESTIGATE to where she is; again only when she has moved on. How he goes, looks and talks is its business
			G.look = (G.look or 0.0) - step
			if not G.at or G.look <= 0.0 and ((x - G.at.x) ^ 2 + (y - G.at.y) ^ 2 + (z - G.at.z) ^ 2 > 9.0 or G.look < -8.0) then
				G.at, G.look, G.turn = { x = x, y = y, z = z }, 2.0, 2.0
				pcall(vise.native.call, "PED::SET_PED_ALERTNESS", "h,i32->", L.e, 2)
				local ok, why = pcall(vise.native.call, "0xF2D80404A37AEBAB", "h,v3,i32,i32->", L.e, x, y, z, 0, 0) -- TASK::TASK_INVESTIGATE
				if not G.said then
					G.said = true
					if LOGS then log_(string.format("eyes: %s investigates, the game's own order, %.0f m (%s)", NPC.name(n), d, ok and "accepted" or tostring(why))) end
				end
			end
		elseif G.go <= 0 then -- up to two metres in front of her
			G.go, G.turn = 1.5, 1.5
			NPC.go(L.e, x - dx / d * 2.0, y - dy / d * 2.0, z, ez > 40.0 and d > 6.0 and 2.0 or 1.0) -- the roof is wide: he runs
		end
	elseif G.turn <= 0 then
		G.turn = 1.0
		local h = tonumber(nat(N.GET_ENTITY_HEADING, L.e)) or 0.0
		if d > 0.3 and (dx * -math.sin(h) + dy * math.cos(h)) / d < 0.9 then
			pcall(vise.native.call, "TASK::TASK_TURN_PED_TO_FACE_ENTITY", "h,h,i32,f32,f32,f32->", L.e, ped, 2000, 0.0, 0.0, 0.0)
		end
	end
end
function NPC.eye_tick(ped, x: number, y: number, z: number, dt: number): ()
	local E, P = NPC.EYE, NPC.CROWD
	if not P.react or not P.show then return end
	local first = NPC.load()[1]
	if not first then return end
	if dist(x, y, z, first.x, first.y, first.z) > CFG.leave_radius * 2 then
		if E.alarm or E.count > 0 or next(E.dead) ~= nil then NPC.eye_reset("she left the bank") end
		NPC.SIGN.inside, NPC.SIGN.told, NPC.SIGN.wait = false, false, nil
		return
	end
	if MAP.on or NPC.adj then return end
	if nat(N.SHOOTING, ped) == true then
		if E.shot <= 0 then E.quiet = NPC.eye_quiet(ped) end
		E.shot = 0.6
	end
	E.t += dt
	if E.t < 0.15 then return end
	local step = E.t
	E.t = 0.0
	local shot, boom = E.shot > 0, E.boom
	E.shot, E.boom = math.max(0, E.shot - step), nil
	-- WHO MAY CALL THE POLICE: only the witnesses of the GAME, as at the small banks (wished by the user, 2026-12-31). A gun in her hand, shots, silenced ones,
	-- people hurt, a body: whether somebody saw it and reports it is the game's business. The report got through = new stars = the alarm. Stopped before
	-- that = silence. Ours are only: the warnings in restricted rooms, doors with alarm = true, the blast of her charge, the countdown (ZED_BigCards.luau).
	local witness, stars = nat(N.WITNESSES, ped) == true, tonumber(nat(N.GET_WANTED, ped)) or 0
	local home = SLOW.room_at(x, y, z) ~= nil
	if not E.alarm and (E.case or witness and home) then
		if not E.case then
			E.case = NPC.case_new(-960.0, -1240.0, stars)
			if LOGS then log_("eyes: the game has a witness who is about to report her") end
		end
		local what = NPC.case_tick(E.case, ped, witness, stars, step)
		if what == "through" then
			NPC.eye_alarm(ped, "reported by a witness", "", nil)
		elseif what == "stopped" or what == "nobody" then
			if LOGS then log_(what == "stopped" and string.format("eyes: the witness was stopped (%d down), the alarm stays silent", E.case.down) or "eyes: nobody reported her, the alarm stays silent") end
			E.case = nil
		end
	end
	-- the game's own people run by themselves when they are scared: nobody orders them back to work meanwhile
	if shot or witness or E.case then E.stir = 15.0 elseif E.stir then E.stir = E.stir > step and E.stir - step or nil end
	local free, kind = NPC.eye_zone(x, y, z)
	local seen, seen_d = nil :: any, 0.0
	-- DOES THE GAME ITSELF CALL THIS TRESPASSING? Then it is its business alone: its guards, its witnesses, its stars (they ring the alarm above). Asked every 3 seconds where she may not be
	E.area_t = (E.area_t or 0.0) - step
	if free then E.area = nil
	elseif E.area_t <= 0.0 and CFG.guard_native ~= false then
		E.area_t = 3.0
		local ok, is = pcall(vise.native.call, "LAW::_IS_TRESPASSING_IN_ANY_AREA", "h,i32->b", ped, 0)
		local own = ok and is == true
		if E.area_was ~= own then
			if LOGS then log_(string.format("eyes: in %s the game itself says trespassing: %s", kind, ok and tostring(is) or "no answer")) end
		end
		E.area, E.area_was = own, own
	end
	-- the roof is one open place on three levels (45.5, 48.7 and 51.7 m): with one floor and 18 m, as in the rooms, nobody up there ever saw her at the alarm box (reported by the user)
	local open = kind == "roof"
	local reach = open and math.clamp(tonumber(CFG.guard_roof_range) or 30.0, 5.0, 60.0) or 18.0
	local up = open and math.clamp(tonumber(CFG.guard_roof_height) or 8.0, 3.0, 20.0) or 3.0
	E.tell_t = (E.tell_t or 0.0) - step
	local tells = LOGS and open and not E.alarm and E.tell_t <= 0.0 -- every 10 s on the roof: what each guard there sees
	if tells then E.tell_t = 10.0 end
	local hot = stars > 0 or SLOW.BANG.loud ~= nil
	E.clear = stars > 0 and 0.0 or (E.clear or 0) + step -- how long the stars are gone
	if not SLOW.REST.closed then NPC.eye_sign(free, hot or E.alarm ~= nil, step) end
	for n, L in P.live do
		if not NPC.ok(L.e) or E.dead[n] then continue end
		local ex, ey, ez = nat(N.GET_ENTITY_COORDS, L.e, true)
		if type(ex) ~= "number" then continue end
		local ok, dead = pcall(vise.native.call, "ENTITY::IS_ENTITY_DEAD", "h->b", L.e)
		if ok and dead == true then
			E.dead[n] = { x = ex, y = ey, z = ez, e = L.e }
			L.busy, L.sit = true, nil
			Animation.free(L.e)
			LOGN.n = 0
			if LOGS then log_("eyes: " .. NPC.name(n) .. " is dead") end
			if E.who == n then E.who, E.grace, E.seen_t, E.away = nil, nil, 0.0, 0.0 end
			continue
		end
		if SLOW.gar_call("0x4BEC7117B045331C", "h,i32->b", L.e, 0) == true or NPC.eye_down(ped, L) then
			if not L.out then if LOGS then log_("eyes: " .. NPC.name(n) .. " is down") end end
			L.out, L.go, L.off = true, nil, nil
			continue
		end
		L.out = nil
		if L.sit and hot and NPC.EYE_GUARD[n.kind] then NPC.rise(n, L, "police or vault alarm") end
		if L.rise then
			L.rise += step
			if L.risen or L.rise > 12.0 then
				L.rise, L.risen = nil, nil
				if not E.alarm and NPC.EYE_GUARD[n.kind] then pcall(vise.native.call, "TASK::TASK_TURN_PED_TO_FACE_ENTITY", "h,h,i32,f32,f32,f32->", L.e, ped, 2000, 0.0, 0.0, 0.0) end
			end
		end
		if E.alarm then
			if not L.busy then NPC.eye_order(ped, n, L)
			elseif NPC.EYE_GUARD[n.kind] then
				if not L.mode then NPC.eye_order(ped, n, L) else NPC.eye_hunt(ped, n, L, x, y, z, ex, ey, ez, step, free) end
			end
			continue
		end
		local guard = NPC.EYE_GUARD[n.kind] == true
		local d = dist(x, y, z, ex, ey, ez)
		-- who sits is held on the chair by our clip: let go, or the game could not make him run or fight
		if L.sit and (shot and not E.quiet and d < 40.0 and math.abs(z - ez) < 6.0 or SLOW.gar_call("0xEEBC537984918413", "h,h,b,b->b", L.e, ped, true, true) == true) then
			NPC.rise(n, L, "shots, or hurt")
		end
		if L.rise then
			-- getting up: left alone
		elseif E.stir and not guard then
			if NPC.fleeing(L.e) then
				if not L.scared then
					L.scared, L.busy, L.sit, L.go, L.off = true, true, nil, nil, nil
					Animation.free(L.e)
				end
			end
		elseif L.scared then
			L.scared, L.busy = nil, nil
			if not (P.walk and n.route and #n.route > 0) and not n.chair then NPC.back(n, L) end
		end
		local eyes = not free and not L.scared and (guard or n.kind == "office") and d < reach and NPC.sees(L.e, ped, up)
		if tells and guard and ez > 40.0 then if LOGS then log_(string.format("eyes: on the roof, %s is %.0f m away, she is %+.1f m higher, he sees her: %s", NPC.name(n), d, z - ez, tostring(eyes))) end end
		if eyes then
			if seen == nil or guard and (NPC.EYE_GUARD[seen.kind] ~= true or d < seen_d) then seen, seen_d = n, d end -- the nearest guard warns her
			if guard and L.sit then NPC.rise(n, L, "sees her") end
		end
		if guard then NPC.eye_guard(ped, n, L, eyes, x, y, z, ex, ey, ez, step) end
		if boom and d < 30.0 and not L.fear then
			L.fear = NPC.BLAST + (guard and 0.0 or 1.0)
			if LOGS then log_(string.format("eyes: %s heard the blast, alarm in %.1f s", NPC.name(n), L.fear)) end
		end
		if L.fear then
			L.fear -= step
			if L.fear <= 0 then
				L.fear = nil
				NPC.eye_alarm(ped, "blast", "", n)
				return
			end
		end
	end
	if E.alarm then NPC.apart(ped, step) return end
	if not E.who then NPC.talk(ped, x, y, z) end
	if seen and not E.who then
		E.seen_t += step
		if E.seen_t < 0.45 then return end
		E.count += 1
		E.who, E.away = seen, 0.0
		local guard = NPC.EYE_GUARD[seen.kind] == true
		E.grace = (({ 9.0, 7.0, 5.0 })[E.count] or 4.0) + (guard and 0.0 or 5.0)
		if kind == "roof" then E.grace = math.max(E.grace, math.clamp(tonumber(CFG.guard_roof_warning) or 12.0, 3.0, 60.0)) end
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
		NPC.eye_say(seen, E.count > 1)
		NPC.SIGN.wait = nil -- she finds out right now what the second notice says
		LOGN.n = 0
		if LOGS then log_(string.format("eyes: %s warns her (%s), warning %d, %.1f s", NPC.name(seen), kind, E.count, E.grace)) end
	elseif E.who then
		if free then
			E.away += step
			if E.away > 2.0 then if LOGS then log_("eyes: she left in time") end NPC.eye_back() end
		elseif seen then
			E.away = 0.0
			E.grace -= step
			if E.grace <= 0 and not E.area and not E.case then NPC.eye_alarm(ped, "trespassing in: " .. kind, "You did not leave", E.who) end -- not while the game deals with it itself
		else
			E.away += step * 0.25
			if E.away > 2.5 then if LOGS then log_("eyes: lost sight of her") end NPC.eye_back() end
		end
	else E.seen_t = math.max(0, E.seen_t - step) end
end
function NPC.tick(ped, x: number, y: number, z: number, dt: number): ()
	local P = NPC.CROWD
	NPC.speak_tick(ped, dt)
	local list = NPC.load()
	if MAP.on and MAP.page == "npc" or NPC.adj then
		local n = NPC.adj and NPC.adj.n or NPC.near(ped, 6.0)
		if n then SLOW.gar_call("0xF206D80B2D261FB3", "v3,i32,i32,i32,f32,f32->", n.x, n.y, n.z + 1.15, 90, 190, 255, 1.2, 3.0) end
		local w = P.cur
		if w and w.route then
			for _, q in w.route do SLOW.gar_call("0xF206D80B2D261FB3", "v3,i32,i32,i32,f32,f32->", q.x, q.y, q.z - 0.7, 255, 190, 60, 1.0, 1.6) end
		end
	end
	if not P.show then return end
	if SLOW.REST.closed then
		for n in table.clone(P.live) do NPC.drop(n) end
		return
	end
	if P.walk then
		for n, L in P.live do if n.route and #n.route > 0 and not n.chair and not L.busy and not L.out and NPC.ok(L.e) and NPC.adj == nil then NPC.walk(n, L, dt) end end
	end
	P.t -= 1
	if P.t > 0 or NPC.adj then return end
	-- Re-check every 3 frames (was 20): each pass spawns one person, so 20 frames made a 20-person bank take ~7 s to fill.
	P.t = 3
	local rank, order = {}, {}
	for _, n in list do order[#order + 1] = { n = n, d = math.sqrt((x - n.x) ^ 2 + (y - n.y) ^ 2) + 3.0 * math.abs(z - (n.chair and n.chair.z + 1.0 or n.z)) } end
	table.sort(order, function(a, b) return a.d < b.d end)
	for i, o in order do rank[o.n] = i end
	local okr, room = pcall(vise.native.call, "0x356EA71DCEC88712", "->i32")
	local full = okr and type(room) == "number" and room > 0 and room < 12
	if okr and room ~= P.room and (P.room == nil or full ~= P.full) then LOGN.n = 0 if LOGS then log_("people: free places in the game: " .. tostring(room)) end end
	P.room, P.full = room, full
	local from = math.clamp(tonumber(CFG.people_from) or 70.0, 30.0, 100.0)
	local looks = 0
	P.pass = (P.pass or 0) + 1
	for _, o in order do
		local n = o.n
		local d, L = dist(x, y, z, n.x, n.y, n.z), P.live[n]
		if L and L.e and not NPC.ok(L.e) then L.e, L.i, L.go, L.off = nil, nil, nil, nil end
		if L and L.sit and L.e and nat(N.IS_PLAYING_ANIM, L.e, L.dh, L.ch, 3) ~= true and (L.again or 0) < 20 then
			L.again = (L.again or 0) + 1
			NPC.sit_again(n, L)
		end
		if d > from + 20.0 or rank[n] > 46 then
			if L then -- he does not vanish before her eyes either
				local lx, ly, lz = nil :: any, nil :: any, nil :: any
				if L.e and d < 150.0 then lx, ly, lz = nat(N.GET_ENTITY_COORDS, L.e, true) end
				if type(lx) ~= "number" or not NPC.shown(ped, lx, ly, lz) then NPC.drop(n) end
			end
		elseif d < from and rank[n] <= 40 and not full and not (L and L.e) and not NPC.EYE.dead[n] and NPC.eye_may(n, d) and (L == nil or L.try < 3) and (math.abs(z - n.z) > 1.8 or math.sqrt((x - n.x) ^ 2 + (y - n.y) ^ 2) > (n.chair and 0.5 or 1.1)) then
			-- four places are looked at in a pass, the next four in the next one, so everybody has his turn within half a second: the questions cost something
			P.seen = P.seen or {}
			if looks >= 4 or (P.seen[n] or 0) > P.pass then continue end
			looks += 1
			P.seen[n] = P.pass + math.ceil(#order / 4)
			if NPC.shown(ped, n.x, n.y, n.z) then continue end
			-- far away the building may not be there yet, he would fall through its floor
			if d > 45.0 and wall(ped, n.x, n.y, n.z + 0.3, n.x, n.y, n.z - 1.8, true) ~= true then continue end
			NPC.spawn(ped, n)
			return
		end
	end
end
end

-- RENZU (wished by the owner, build .271): he sits in his parked Thrax at one place of the map, always. Nobody can hurt him or the car, move it, open it or take it: NPC.RENZU.steps, one small step a
-- frame, never waits (Core.each_frame). He is put there while she is not looking and taken away when she is far off. at = HIS place in the seat, as the owner stood there; the car is moved until he sits on it.
NPC.RENZU = { at = { x = -1207.60, y = 90.80, z = 0.28, h = 3.13 }, near = 160.0, far = 230.0, state = "none", t = 0.0, n = 0, rest = 0.0, look = 0.0 } :: any
-- clothes of the model that make room for his own: the game's names of the pieces; hair and its colour are taken out one by one
local ROOM = { jackets = { "jackets", "coats" }, shirts = { "shirts", "tshirts" }, hats = { "hats", "helmets" },
	hoodies = { "jackets", "coats", "vests", "gilets", "shirts", "tshirts", "tanktops", "sweatshirts", "hoodies" }, pants = { "pants" }, shoes = { "shoes" }, shades = { "shades" }, watches = { "watches" } }
local ROOM_ITEM = { hair = 0xA2375F54, haircolor = 0x2A47DE63 }
-- his head, eyes, teeth, body and colours: never to be lost, or a part of him would be missing
local BODY_ITEMS = { [0x74C4CDB9] = true, [0x9BB292B4] = true, [0xBF43D9DD] = true, [0x4F547CF3] = true, [0x8C352341] = true, [0x6326FDCB] = true, [0x95CA904F] = true, [0x73C1EDB8] = true,
	[0x776B20B8] = true, [0xD7C4B34F] = true, [0x72C83830] = true }
local function rz(name: string, sig: string, ...: any): any
	local ok, a, b = pcall(vise.native.call, name, sig, ...)
	if ok then return a, b end
	return nil
end
local function there(e: any): boolean return type(e) == "string" and vise.native.handle_valid(e) and nat(N.ENTITY_EXISTS, e) == true end
local function pair(w: any): string return string.format("0x%08X%08X", w.pack or 0x44E21C90, w.item) end
local function items_of(c: number): { string }
	local out = {}
	for i = 0, 99 do
		local v = rz("VISE::_GET_OUTFIT_COLLECTION_ITEM", "i32,i32->u64", c, i)
		if type(v) ~= "string" or tonumber(string.sub(v, 3), 16) == 0 then break end
		out[#out + 1] = v
	end
	return out
end
local function low(v: string): number return tonumber(string.sub(v, -8), 16) or 0 end
function NPC.renzu_drop(why: string): ()
	local Z = NPC.RENZU
	for _, c in { Z.coll or false, Z.try or false } do if c then rz("MISC::_RELEASE_OUTFIT_COLLECTION", "i32->", c) end end
	if Z.req then DeathSquad.unit_adopt(Z.req) end
	if there(Z.ped) then DeathSquad.erase(Z.ped) end
	if there(Z.car) then DeathSquad.erase(Z.car) end
	if Z.car and why ~= "" then if LOGS then log_("Renzu: taken away, " .. why) end end
	Z.car, Z.ped, Z.req, Z.coll, Z.try, Z.state, Z.t, Z.n, Z.rest = nil, nil, nil, nil, nil, "none", 0.0, 0, 5.0
	Z.spot, Z.dress, Z.work, Z.version = nil, nil, nil, nil
	Z.health, Z.hurt, Z.mark_t, Z.fists = nil, nil, nil, nil
	Z.no_gun, Z.strip, Z.hands = nil, nil, nil
	Z.talk, Z.chase, Z.swing, Z.plates, Z.moves = nil, nil, nil, nil, nil
	Z.counter, Z.left, Z.kit = nil, nil, nil
	Z.loose, Z.settled, Z.lids, Z.shot, Z.calm, Z.hangs, Z.retell, Z.hang_t = nil, nil, nil, nil, nil, nil, nil, nil
	Z.way, Z.lies, Z.downs, Z.tell, Z.ranks = nil, nil, nil, nil, nil
	if Z.radio then require("ZED_Core/ZED_Sound").radio_stop() end
	Z.radio, Z.radio_t = nil, nil
	Z.title, Z.title_t, Z.title_n = nil, nil, nil
end
-- nobody hurts, opens, drives or tows it, and nothing moves it
function NPC.renzu_safe(): ()
	local Z = NPC.RENZU
	local car, him = Z.car, Z.ped
	for _, e in { car or false, him or false } do
		if e then
			rz("0x46F179E0F2F92ADD", "h,b->", e, false) -- ENTITY::SET_ENTITY_CAN_BE_DAMAGED
			rz("0x3BD903475A3C78C9", "h,b->", e, true) -- ENTITY::SET_ENTITY_INVINCIBLE
			rz("0x9076F4470511F663", "h,u32,b->", e, 0xFF, false) -- ENTITY::SET_ENTITY_PROOFS: bullets, fire, blasts ...
		end
	end
	if car then
		if not Z.loose then Props.hold(car, true) end
		for _, c in {
			{ "VEHICLE::SET_VEHICLE_STRONG", true }, { "VEHICLE::SET_VEHICLE_CAN_BE_VISIBLY_DAMAGED", false }, { "VEHICLE::_SET_VEHICLE_DEFORMATION_DISABLED", true },
			{ "VEHICLE::SET_VEHICLE_TYRES_CAN_BURST", false }, { "VEHICLE::SET_VEHICLE_WHEELS_CAN_BREAK", false }, { "VEHICLE::SET_VEHICLE_CAN_BREAK", false },
			{ "VEHICLE::_SHIELD_VEHICLE_PROOFS", false }, -- the other way round: false = protected (VISE, vehicle-physics-controls)
			{ "VEHICLE::SET_DISABLE_VEHICLE_PETROL_TANK_DAMAGE", true }, { "VEHICLE::SET_DISABLE_VEHICLE_PETROL_TANK_FIRES", true },
			{ "VEHICLE::_SET_VEHICLE_NEVER_UNLOCKS", true }, { "VEHICLE::SET_VEHICLE_NOT_STEALABLE_AMBIENTLY", true }, { "VEHICLE::SET_VEHICLE_DISABLE_TOWING", true },
			{ "VEHICLE::SET_VEHICLE_IS_CONSIDERED_BY_PLAYER", false }, -- the game does not offer it to her at all
		} do rz(c[1], "h,b->", car, c[2]) end
		if Z.state ~= "out" and Z.state ~= "back" then rz("VEHICLE::SET_VEHICLE_DOORS_LOCKED", "h,i32->", car, 2) end -- then he himself needs the door
		if Z.state == "there" and rz("VEHICLE::_ARE_ALL_VEHICLE_WINDOWS_UNBROKEN", "h->b", car) == false then rz("VEHICLE::SET_VEHICLE_FIXED", "h->", car) end -- a cracked pane is whole again
		rz("VEHICLE::SET_VEHICLE_ENGINE_ON", "h,b,b,b->", car, false, true, true)
	end
	if him then
		if CFG.renzu_native_voice ~= true then NPC.renzu_mute(him) end
		rz("PED::SET_BLOCKING_OF_NON_TEMPORARY_EVENTS", "h,b->", him, true) -- nothing around him makes him run
		local out = Z.state == "out" or Z.state == "stares" or Z.state == "fight" or Z.state == "back"
		if not out then NPC.renzu_firm(him) -- out of his car: renzu_lies, every frame
		elseif CFG.renzu_stands == false and not Z.lies then
			rz("PED::SET_PED_CAN_RAGDOLL", "h,b->", him, true)
			rz("PED::CLEAR_RAGDOLL_BLOCKING_FLAGS", "h,i32->", him, 0x3FFFF)
		end
		if CFG.renzu_stands ~= false then rz("PED::SET_PED_CAN_BE_INCAPACITATED", "h,b->", him, false) end
		rz("PED::SET_PED_DIES_WHEN_INJURED", "h,b->", him, false)
		for _, flag in { 32, 46, 125, 140, 215 } do rz("PED::SET_PED_CONFIG_FLAG", "h,i32,b->", him, flag, true) end -- StayInCarOnJack (215) and its company: nobody pulls him out
	end
end
local function renzu_dress(Z: any, L: any, dt: number): boolean -- one step a frame, true = finished
	local D = Z.dress
	if not D then
		D = { i = 0, take = {}, no = {}, t = 0.0, step = "ask", wear = {} }
		for _, w in L.wear do if not w.own then D.wear[#D.wear + 1] = w end end
		Z.dress = D
		Z.coll = rz("MISC::_REQUEST_OUTFIT_COLLECTION", "->i32")
		if type(Z.coll) ~= "number" or rz("MISC::_COPY_PED_OUTFIT_TO_COLLECTION", "h,i32->b", Z.ped, Z.coll) ~= true then
			if LOGS then log_("Renzu: his look could not be read, he keeps the clothes of the model") end
			return true
		end
		D.was = items_of(Z.coll)
		local was = table.concat(D.was, " ")
		if LOGS then log_(string.format("Renzu: the model comes with %d pieces: %s", #D.was, was)) end
		return false
	end
	if D.step == "ask" then -- does the game have this piece? Tried in a list of its own, so that nothing of his goes for a piece that does not come
		D.i += 1
		local w = D.wear[D.i]
		if not w then D.step = "swap" return false end
		Z.try = rz("MISC::_REQUEST_OUTFIT_COLLECTION", "->i32")
		local has = type(Z.try) == "number" and rz("MISC::_INSERT_OUTFIT_COLLECTION_ITEM", "i32,u64->b", Z.try, pair(w)) == true
		if Z.try then rz("MISC::_RELEASE_OUTFIT_COLLECTION", "i32->", Z.try) end
		Z.try = nil
		local L2 = has and D.take or D.no
		L2[#L2 + 1] = w
		return false
	elseif D.step == "swap" then
		for _, w in D.take do
			if ROOM_ITEM[w.slot] then rz("MISC::_REMOVE_OUTFIT_COLLECTION_ITEM", "i32,u32->b", Z.coll, ROOM_ITEM[w.slot]) end
			for _, tag in ROOM[w.slot] or {} do
				for _ = 1, 6 do if rz("MISC::_REMOVE_OUTFIT_COLLECTION_ITEMS_WITH_TAG", "i32,u32->b", Z.coll, vise.joaat(tag)) ~= true then break end end
			end
		end
		for _, o in L.off or {} do
			if type(o) == "number" then rz("MISC::_REMOVE_OUTFIT_COLLECTION_ITEM", "i32,u32->b", Z.coll, o)
			else rz("MISC::_REMOVE_OUTFIT_COLLECTION_ITEMS_WITH_TAG", "i32,u32->b", Z.coll, vise.joaat(o)) end
		end
		local left = {}
		for _, v in items_of(Z.coll) do left[low(v)] = true end
		for _, v in D.was do if BODY_ITEMS[low(v)] and not left[low(v)] then rz("MISC::_INSERT_OUTFIT_COLLECTION_ITEM", "i32,u64->b", Z.coll, v) end end
		for _, w in D.take do rz("MISC::_INSERT_OUTFIT_COLLECTION_ITEM", "i32,u64->b", Z.coll, pair(w)) end
		if #D.take == 0 or rz("VISE::_LOAD_OUTFIT_COLLECTION", "i32->b", Z.coll) ~= true then
			if LOGS then log_("Renzu: the game did not load his clothes, he keeps those of the model; pieces it knows: " .. #D.take) end
			return true
		end
		D.step = "load"
		return false
	elseif D.step == "load" then
		D.t += dt
		D.req = D.req or rz("MISC::_GET_APPEARANCE_OF_OUTFIT_COLLECTION", "i32->h", Z.coll)
		if D.req and rz("MISC::_HAS_OUTFIT_REQUEST_LOADED", "h->b", D.req) == true then
			rz("INVENTORY::_APPLY_INVENTORY_ITEM_TO_PED", "h,h,b->b", Z.ped, D.req, false)
			D.step, D.t = "check", 0.0
		elseif D.t > 8.0 then
			if LOGS then log_("Renzu: his clothes did not load in 8 s, he keeps those of the model") end
			return true
		end
		return false
	end
	D.t += dt
	if D.t < 1.0 then return false end
	local now, on, off = rz("MISC::_REQUEST_OUTFIT_COLLECTION", "->i32"), 0, {}
	if type(now) == "number" then
		rz("MISC::_COPY_PED_OUTFIT_TO_COLLECTION", "h,i32->b", Z.ped, now)
		local has = {}
		for _, v in items_of(now) do has[low(v)] = true end
		local mine, stays = {}, {}
		for _, w in L.wear do mine[w.item] = true end
		for id in has do if not mine[id] and not BODY_ITEMS[id] then stays[#stays + 1] = string.format("%08X", id) end end
		if LOGS then log_("Renzu: still on him from the model: " .. (#stays > 0 and table.concat(stays, " ") or "nothing but his body")) end
		for _, w in D.wear do if has[w.item] then on += 1 else off[#off + 1] = w.name end end
		rz("MISC::_RELEASE_OUTFIT_COLLECTION", "i32->", now)
	end
	local refused = {}
	for _, w in D.no do refused[#refused + 1] = w.name end
	if LOGS then log_(string.format("Renzu: %d of %d pieces of his own are on; missing: %s; the game does not know: %s", on, #D.wear, #off > 0 and table.concat(off, ", ") or "none",
		#refused > 0 and table.concat(refused, ", ") or "none")) end
	return true
end
local STEP: { [string]: any } = {}
-- HIS PLACE STAYS FREE (reported by the owner, build .282: a van of the game stood there after loading). The game parks no cars there any more, and one that stands there already is taken away: only an empty
-- one of the game's own. Never her car, one with somebody in it, or one that a script or another mod has made.
local function renzu_reserve(Z: any, free: boolean): ()
	local p = Z.at
	rz("VEHICLE::SET_ALL_VEHICLE_GENERATORS_ACTIVE_IN_AREA", "v3,v3,b->", p.x - 1.9, p.y - 5.2, p.z - 3.0, p.x + 1.7, p.y + 5.2, p.z + 3.0, free)
end
NPC.renzu_reserve = renzu_reserve
local function renzu_taker(Z: any, her: any): any -- the car on his place
	local p = Z.at
	local fx, fy = -math.sin(p.h), math.cos(p.h)
	local function on_it(e: any): boolean
		if not there(e) then return false end
		local x, y = nat(N.GET_ENTITY_COORDS, e, true)
		if type(x) ~= "number" then return false end
		local dx, dy = x - p.x, y - p.y
		return math.abs(dx * fx + dy * fy) < 5.4 and math.abs(dx * fy - dy * fx) < 2.1
	end
	for _, k in { 0.0, 2.2, -2.2 } do
		local x, y = p.x + fx * k, p.y + fy * k
		local e = rz("0xC9BAE7E4AD0BA2FC", "v3,f32,u64,i32->h", x, y, p.z, 2.4, "0x0000000000000000", 127) -- VEHICLE::GET_CLOSEST_VEHICLE
		if on_it(e) then return e end
		-- and a line from above, which only meets vehicles (2)
		local probe = nat(N.LOS_PROBE, x, y, p.z + 4.0, x, y, p.z - 0.3, 2, her, 7)
		if type(probe) == "number" and probe ~= 0 then
			local hit, hp, hn, he = buffer.create(64), buffer.create(64), buffer.create(64), buffer.create(16)
			nat(N.SHAPE_RESULT, probe, hit, hp, hn, he, false)
			e = buffer.tostring(he)
			if buffer.readi32(hit, 0) ~= 0 and on_it(e) then return e end
		end
	end
	return nil
end
local function renzu_clear(Z: any, car: any, her: any): string? -- nil = it goes; else why it may not
	if car == rz("PLAYER::GET_PLAYERS_LAST_VEHICLE", "->h") or car == rz("PED::GET_VEHICLE_PED_IS_USING", "h,b->h", her, false) then return "it is hers" end
	if Props.made(car) then return "a script or another mod has made it" end
	for seat = -1, 6 do if there(rz("VEHICLE::GET_PED_IN_VEHICLE_SEAT", "h,i32->h", car, seat)) then return "somebody sits in it" end end
	rz("ENTITY::SET_ENTITY_AS_MISSION_ENTITY", "h,b,b->", car, true, true) -- or the game does not let it go
	DeathSquad.erase(car)
	return nil
end
function STEP.none(Z: any, L: any, dt: number, d: number, her: any): ()
	Z.rest -= dt
	if Z.rest > 0 or SLOW.paused then return end
	Z.rest = 0.5
	if d < 400.0 and (Z.reserved or 0) <= 0 then
		Z.reserved = 60 -- half seconds: said again twice a minute
		renzu_reserve(Z, false)
	end
	Z.reserved = (Z.reserved or 0) - 1
	if d > Z.near then return end
	local p = Z.at
	-- never before her eyes, never onto her. Only when the game has just been loaded, he may take his place at once: she may have been put down right beside it
	local loading = not Z.been and (Z.age or 0.0) < 60.0
	if d < 3.4 or not loading and (d < 5.0 or d < 110.0 and NPC.shown(her, p.x, p.y, p.z + 0.5)) then return end
	local other = renzu_taker(Z, her)
	if other then
		local why = renzu_clear(Z, other, her)
		if not Z.full then if LOGS then log_("Renzu: another car stands on his place, " .. (why and "it stays: " .. why or "it is taken away")) end end
		Z.full = why ~= nil
		return -- looked at again in half a second
	end
	Z.full = false
	local req = rz(DeathSquad.N_CREATE_VEHICLE_TRACKED[1], DeathSquad.N_CREATE_VEHICLE_TRACKED[2], L.car.key, p.x, p.y, p.z + 0.1, p.h)
	if type(req) ~= "number" or req == 0 then Z.rest = 20.0 return end
	Z.req, Z.state, Z.t, Z.been = req, "car", 0.0, true
end
local function made(Z: any, dt: number): any -- what was asked for, once it is there; false = it does not come
	Z.t += dt
	local state, e = rz(DeathSquad.N_CREATE_RESULT[1], DeathSquad.N_CREATE_RESULT[2], Z.req)
	if state == 2 or state == 3 then
		rz(DeathSquad.N_CREATE_RELEASE[1], DeathSquad.N_CREATE_RELEASE[2], Z.req)
		Z.req = nil
		return state == 2 and there(e) and e or false
	end
	if Z.t > 25.0 then return false end -- NPC.renzu_drop waits for it and deletes it
	return nil
end
function STEP.car(Z: any, L: any, dt: number): ()
	local e = made(Z, dt)
	if e == nil then return end
	if not e then NPC.renzu_drop("") Z.rest = 30.0 if LOGS then log_("Renzu: his car did not come") end return end
	Z.car, Z.state, Z.n, Z.t = e, "parts", 0, 0.0
	rz("ENTITY::SET_ENTITY_AS_MISSION_ENTITY", "h,b,b->", e, true, true)
	NPC.renzu_safe()
end
-- every slot of the mod shops (Kerosene, data/vehicle_parts.txt) but the rims and the plate. What is empty on the owner's car is emptied on his as well: the new car brings parts of its own, a red
-- paint and a big wing among them (reported by the owner, build .271). In Kerosene's order (vehsaved.cpp): out with the strange ones, his own parts, the paint last; then it is looked at again, as
-- one part can bring or take others, five times at most.
-- The first line: paint1_specular to paint5_specular, the sheen of each paint, and the colour of the interior. No mod shop list has them: the new car kept its red or grey sheen in there
-- over the owner's black paint (build .271 and .272).
local CAR_SLOTS = [[
ACE68306 7F520968 05271C29 68DBE4F2 69D2023B 32A87BF6
1324C9DA 3A25339A 03BC4FB4 E6DE018F CF237743 FB1F80FF 76694229 C496B855 9C0E774C 473253EA DA2AA669 BA5DEDEE 8A4A3454 46E7A30F 235E97C9 3BE36A74 21637767 895FE9CB 3850B474 8A9ADBB6 53964537
6D5207FA 845694EE 2B3E2378 EFF9F698 70CC453C 011A656D F58F0E57 39D5E253 C603838C 8CBB1281 AFF34718 5B3D6626 3E67C803 22102152 F75A745A 96C92330 2709D15C 45331854 7C20A488 6132676B 53C722E4
3DB98196 8B99C9BC E2CC7268 79259AC6 5DABD1FE D2BA6A19 90C4FF07 113E14BB 17937B6A 892F1B11 40665BB5 BCBDA116 1E262ED5 07BE9004 9A861297 607F6345 E3BFB1AC 69916BD7 814A6407 E2F7859B DDB76582
EC1EC086 13A1A102 7280F71F FDB508CB 96853611 5A3D8325 E2A9482F CA4430C4 6111A819 0EE0D415 AF7C31EC 6B7CD98D FCC27E2B 45080836 1B060A0C 805D8F10 46268FEE D2D6ADDC CA4AD6F8 22C10B34 FA976E8F
316CE5E1 1A98695D CBA0B672 578DE5E6 0DE015EA D73595A6 2F888063 9DC13F7C 62193769 87367F06 6C5A65DF 0E13A5CB A8729566 39352203 7FB0F9CC 655AFDAE 573F2FF0 5D86BFB4 B341236F AE6293FD 574AC2CD
6AE72F96 9128A436 12E67559 9D8534A4 90F3C780 24976C6B 129C95B7 F7BA2819 A111027A 19B52CA7 EE4632B2 32E44EFB 2B768E01 97B2584C D1588A4A 659DA09B B55E9119 E7A4B1F5 8D48FD33 A0E3AB7F 8CB81681
EF9F3DC2 BC96A7E5 87C4912B F6A0EA1C EE6777A4 7057084C 661831AD 8D608FF1 1C9DD6FE D450D996 6A3DB192 3F7F3587 A49E0F7D 80116E55 2A1B3FE0 232D2B5F 63E56DDF A657751C 11AF89BA BF7DCC43 E03DFE17
5A6D7716 1E614435 439FDDAC 253270AB 4149E54F 1EAD7C99 95786AEB A3F3538A 75139CD6 1466F110 312AAB15 40C38113 8148C386 A008B82C 8ECA95B0 A6C3459D 8FA5BFC6 216993EA F977AF0D 74D5E091 6EFC5677
4C41A65E 172FEB5A 6E24E5B7 AC89920D FC3062EC 3C382D35 FB653F49 7E462AEC 3957BE3F 8C570222 290F4879 89FF4ACF 3DF45510 6BB95519 DCCA0177 6DA00764 EEBEF1A2 18824E6B 3BA81545 3BE4D2CC F634926D
C120C701 C6475E18 D71712C2 75939B79 5F826643]]
local PAINT = { [0xFDB508CB] = true, [0x96853611] = true, [0x5A3D8325] = true, [0xE2A9482F] = true, [0xCA4430C4] = true,
	[0xACE68306] = true, [0x7F520968] = true, [0x05271C29] = true, [0x68DBE4F2] = true, [0x32A87BF6] = true } -- and their sheens
local PAINT4, RIMS = 0xE2A9482F, 0x5FBD8E4D
local function slot_now(Z: any, slot: number): number
	local v = tonumber(rz(DeathSquad.N_SLOT_ITEM[1], DeathSquad.N_SLOT_ITEM[2], Z.car, slot)) or 0
	return (v == 0xFFFFFFFF or v == slot) and 0 or v
end
local function renzu_him(Z: any, L: any): ()
	local p = Z.at
	local req = rz(DeathSquad.N_CREATE_PED_TRACKED[1], DeathSquad.N_CREATE_PED_TRACKED[2], L.key, p.x + 2.5, p.y, p.z + 0.5, p.h)
	if type(req) ~= "number" or req == 0 then NPC.renzu_drop("he himself was refused") Z.rest = 30.0 return end
	Z.req, Z.state, Z.t = req, "him", 0.0
end
-- his plate. Read back and written again whenever it is not his: fitting the parts gave the car a new one (seen in the owner's picture, build .283)
function NPC.renzu_plate(Z: any, L: any): ()
	local want = string.gsub(L.car.plate, "%s+", "")
	local buf = buffer.create(64)
	local n = math.clamp(tonumber(rz("VISE::_GET_VEHICLE_PLATE_TEXT", "h,buf,i32->i32", Z.car, buf, 64)) or 0, 0, 32)
	local has = string.gsub(string.match(buffer.readstring(buf, 0, n), "^[%w%s]*") or "", "%s+", "")
	if has == want then return end
	rz("VISE::_SET_VEHICLE_PLATE_TEXT", "h,buf->b", Z.car, buffer.fromstring(L.car.plate .. "\0"))
	Z.plates = (Z.plates or 0) + 1
	if Z.plates <= 4 then
		if LOGS then log_(string.format("Renzu: his plate was \"%s\", now \"%s\" again", has, L.car.plate)) end
	end
end
function STEP.parts(Z: any, L: any, dt: number): () -- six frames for the car to be whole; then a few slots a frame
	Z.n += 1
	local W = Z.work
	if Z.n < 7 then return end
	if not W then
		-- first the factory version that brings his fourth paint (side band, vents): the game does not take that one by itself
		local V = Z.version or { i = 0, wait = 0, said = {} }
		Z.version = V
		if V.wait > 0 then V.wait -= 1 return end
		local want = 0
		for _, q in L.car.parts do if q[1] == PAINT4 then want = q[2] end end
		local has = slot_now(Z, PAINT4)
		if V.i > 0 and V.i <= #L.car.presets then V.said[#V.said + 1] = string.format("%08X: %08X", L.car.presets[V.i], has) end
		if has ~= want and V.i < #L.car.presets then
			V.i += 1
			rz("VEHICLE::_APPLY_VEHICLE_PRESET_BY_HASH", "h,u32->", Z.car, L.car.presets[V.i])
			V.wait = 10
			return
		end
		local said = table.concat(V.said, ", ")
		if LOGS then log_(string.format("Renzu: fourth paint %08X %s; factory versions tried and their fourth paint: %s", want, has == want and "is on" or "came with none of them", said)) end
		W = { list = {}, i = 0, look = 1, wrong = {}, wait = 0 }
		local his = {}
		for _, q in L.car.parts do his[q[1]] = q[2] end
		for h in string.gmatch(CAR_SLOTS, "%x+") do
			local s = tonumber(h, 16) :: number
			if not his[s] then W.list[#W.list + 1] = { s, 0 } end
		end
		for _, q in L.car.parts do if not PAINT[q[1]] then W.list[#W.list + 1] = { q[1], q[2] } end end
		for _, q in L.car.parts do if PAINT[q[1]] then W.list[#W.list + 1] = { q[1], q[2] } end end
		Z.work, W.rims = W, slot_now(Z, RIMS)
		-- the plate at once: the game draws it in the first moment
		NPC.renzu_plate(Z, L)
		rz("VEHICLE::SET_VEHICLE_DIRT_LEVEL", "h,f32->", Z.car, 0.0)
	end
	if W.wait > 0 then W.wait -= 1 return end
	if not W.fix then -- looking: 20 slots a frame
		for _ = 1, 20 do
			W.i += 1
			local q = W.list[W.i]
			if not q then break end
			local cur = slot_now(Z, q[1])
			if cur ~= q[2] and not (q[1] == 0x90C4FF07 and W.look > 1) then W.wrong[#W.wrong + 1] = { q[1], q[2], cur } end
		end
		if W.i < #W.list then return end
		local t = {}
		for _, q in W.wrong do t[#t + 1] = string.format("%08X %08X->%08X", q[1], q[3], q[2]) end
		for from = 1, math.max(1, #t), 8 do
			local line = table.concat(t, ", ", from, math.min(#t, from + 7))
			if LOGS then log_(string.format("Renzu: his %s, look %d: %d of %d slots are not as they should be: %s", L.car.model, W.look, #t, #W.list, line)) end
		end
		if #W.wrong == 0 or W.look > 5 then
			if slot_now(Z, RIMS) == 0 and W.rims ~= 0 then rz("VEHICLE::_ADD_MOD_ITEM_TO_VEHICLE", "h,u32,b->", Z.car, W.rims, false) end -- never a car without wheels
			Z.work, Z.version = nil, nil
			renzu_him(Z, L)
			return
		end
		W.fix = 0
		return
	end
	W.fix += 1 -- changing: one slot, then two frames for the game
	local q = W.wrong[W.fix]
	if not q then
		W.fix, W.i, W.wrong, W.look, W.wait = nil, 0, {}, W.look + 1, 36
		return
	end
	local cur = slot_now(Z, q[1])
	if cur == q[2] then return end
	if cur ~= 0 then rz("VEHICLE::_REMOVE_MOD_ITEM_FROM_VEHICLE", "h,u32->", Z.car, cur) end
	if q[2] ~= 0 then rz("VEHICLE::_ADD_MOD_ITEM_TO_VEHICLE", "h,u32,b->", Z.car, q[2], false) end
	W.wait = 2
end
local function renzu_sits(Z: any): boolean return rz("PED::IS_PED_IN_VEHICLE", "h,h,b,b,b->b", Z.ped, Z.car, false, false, false) == true end
function STEP.him(Z: any, L: any, dt: number): ()
	local e = made(Z, dt)
	if e == nil then return end
	if not e then NPC.renzu_drop("he himself did not come") Z.rest = 30.0 return end
	Z.ped, Z.state, Z.n = e, "seat", 0
	rz("ENTITY::SET_ENTITY_AS_MISSION_ENTITY", "h,b,b->", e, true, true)
	NPC.renzu_safe()
	rz(DeathSquad.N_SET_PED_INTO_VEH[1], DeathSquad.N_SET_PED_INTO_VEH[2], e, Z.car, -1)
	Props.show(e, true)
end
function STEP.seat(Z: any): () -- once he sits: the car goes where HE is on the spot that was given, to the centimetre
	Z.n += 1
	if Z.n <= 4 then rz("WEAPON::_REMOVE_PED_WEAPONS_OF_TYPE", "h,i32,u64->", Z.ped, Z.n, 0) end -- he fights with his fists; one call a frame, they are heavy
	if Z.n < 30 then return end
	local p = Z.at
	local hx, hy, hz = nat(N.GET_ENTITY_COORDS, Z.ped, true)
	local cx, cy, cz = nat(N.GET_ENTITY_COORDS, Z.car, true)
	if type(hx) ~= "number" or type(cx) ~= "number" then return end
	local dx, dy, dz = p.x - hx, p.y - hy, p.z - hz
	local fits = renzu_sits(Z) and dx * dx + dy * dy < 4.0 and math.abs(dz) < 1.2
	if not fits then dx, dy, dz = 0.0, 0.0, 0.0 end
	Z.spot = { x = cx + dx, y = cy + dy, z = cz + dz }
	nat(N.SET_COORDS, Z.car, Z.spot.x, Z.spot.y, Z.spot.z, false, false, false, 0.0)
	nat(N.SET_ENTITY_HEADING, Z.car, p.h)
	Props.hold(Z.car, true)
	Z.spot.x, Z.spot.y, Z.spot.z = nat(N.GET_ENTITY_COORDS, Z.car, true)
	Z.state, Z.dress, Z.look = "dress", nil, 0.0
	if LOGS then log_(string.format("Renzu: in his car, moved by %.2f, %.2f, %.2f to the place given%s", dx, dy, dz, fits and "" or " (he did not sit right, it stays where it was)")) end
end
function STEP.dress(Z: any, L: any, dt: number): ()
	if not renzu_dress(Z, L, dt) then return end
	if Z.coll then rz("MISC::_RELEASE_OUTFIT_COLLECTION", "i32->", Z.coll) end
	Z.coll, Z.dress, Z.state = nil, nil, "there"
end
function STEP.there(): () end
-- HE FIGHTS BACK (wished by the owner, build .275). Whoever punches, shoots, bombs or burns him or his car gets him: he gets out and comes with his fists, the game's own fight (TASK_COMBAT_PED); his first
-- punch that lands kills her. His godmode hides every hit from the game's damage records, so it is looked for where it comes from: her gun fires while she aims at the car, a blast or a fire at it, her attack button while she stands beside it.
-- Once she is dead or far away he walks back, sits down again and the car is as before.
local OUT, CLOSE, AWAY = 6.0, 1.9, 70.0 -- seconds to get out; metres for a punch; farther than this he gives up
local function beside(Z: any, x: number, y: number, z: number): number -- metres from the sides of the car, 0 = on it
	local p = Z.spot
	local dx, dy, s, c = x - p.x, y - p.y, math.sin(Z.at.h), math.cos(Z.at.h)
	local along, across = math.abs(-dx * s + dy * c) - 2.4, math.abs(dx * c + dy * s) - 1.1
	local up = math.max(0.0, math.abs(z - p.z - 0.5) - 1.0)
	return math.sqrt(math.max(0.0, along) ^ 2 + math.max(0.0, across) ^ 2 + up ^ 2)
end
-- does the line from the camera, where she aims, go through the car? (Where a bullet lands cannot be read from a script: WEAPON::GET_PED_LAST_WEAPON_IMPACT_COORD wants a pointer, VISE gives none. So
-- build .275 never noticed a shot.)
local function aims_at(Z: any): boolean
	local cx, cy, cz = nat(N.CAM_COORD)
	local ok, pitch, _, yaw = pcall(nat, N.CAM_ROT, 2)
	if type(cx) ~= "number" or not ok or type(pitch) ~= "number" or type(yaw) ~= "number" then return false end
	if math.abs(yaw) > 6.3 or math.abs(pitch) > 1.6 then pitch, yaw = math.rad(pitch), math.rad(yaw) end
	local vx, vy, vz = -math.sin(yaw) * math.cos(pitch), math.cos(yaw) * math.cos(pitch), math.sin(pitch)
	local p, s, c = Z.spot, math.sin(Z.at.h), math.cos(Z.at.h)
	local dx, dy, dz = cx - p.x, cy - p.y, cz - p.z
	local from = { dx * c + dy * s, -dx * s + dy * c, dz } -- across, along, up
	local way = { vx * c + vy * s, -vx * s + vy * c, vz }
	local low, high, t0, t1 = { -1.25, -2.55, -0.7 }, { 1.25, 2.55, 1.35 }, 0.0, 150.0
	for k = 1, 3 do
		if math.abs(way[k]) < 1e-5 then
			if from[k] < low[k] or from[k] > high[k] then return false end
		else
			local a, b = (low[k] - from[k]) / way[k], (high[k] - from[k]) / way[k]
			t0, t1 = math.max(t0, math.min(a, b)), math.min(t1, math.max(a, b))
		end
	end
	return t0 <= t1
end
local ATTACK = { 0x07CE1E61, 0xB2F377E8, vise.joaat("INPUT_MELEE_ATTACK_LIGHT"), vise.joaat("INPUT_MELEE_ATTACK_HEAVY"), vise.joaat("INPUT_MELEE_ATTACK") } -- INPUT_ATTACK, melee (VISE, ui_kit_game.luau)
local function strikes(): string? -- the attack button, this moment; which of them told it
	if Input.key_just("LMB") then return "mouse" end
	for _, k in ATTACK do
		if rz("PAD::IS_CONTROL_JUST_PRESSED", "i32,u32->b", 0, k) == true then return string.format("control %08X", k) end
	end
	if Input.pad_just("B") or Input.pad_just("RT") or Input.pad_just("R2") then return "pad" end
	return nil
end
local told = 0
function NPC.renzu_hit(Z: any, her: any, x: number, y: number, z: number, d: number, dt: number): string?
	Z.calm = (Z.calm or 0.0) + dt -- since he sits there quietly: the attack that ended the last fight is not a new one
	if rz("PED::IS_PED_SHOOTING", "h->b", her) == true then
		local on = aims_at(Z)
		if not Z.was_shot then
			told += 1
			if told <= 12 then
				if LOGS then log_(string.format("Renzu: she fires, %.1f m away, aimed at his car: %s", d, tostring(on))) end
			end
		end
		Z.was_shot = true
		if on then return "she shot at him" end
	else Z.was_shot = false end
	local near = beside(Z, x, y, z)
	if near < CLOSE and Z.calm > 0.5 and require("ZED_Core/ZED_Shop").YAS.list == nil and nat(SLOW.N_IN_VEHICLE, her, false) ~= true then
		if rz("PED::IS_PED_IN_MELEE_COMBAT", "h->b", her) == true and rz("PED::GET_MELEE_TARGET_FOR_PED", "h->h", her) == Z.ped then return "she punched him" end
		-- A BUTTON ALONE IS NO PUNCH (reported by the owner, build .283: B on the controller beside the car was enough). It has to be followed by one: within a second the game calls it melee combat, which it
		-- also does for a punch at a car (Kerosene, sandbox.cpp, Super Punch), or a melee action begins that was not there before.
		local acts = rz("PED::IS_PED_PERFORMING_MELEE_ACTION", "h,i32,u32->b", her, 0, 0) == true
		local how = strikes()
		if how then
			local h = tonumber(nat(N.GET_ENTITY_HEADING, her)) or 0.0
			local dx, dy = Z.spot.x - x, Z.spot.y - y
			local facing = (-math.sin(h) * dx + math.cos(h) * dy) / math.max(0.01, math.sqrt(dx * dx + dy * dy))
			if near < 1.5 and facing > 0.1 then Z.swing = { t = 1.0, how = how, acts = Z.acted == true } end
		end
		Z.acted = acts
		local W = Z.swing
		if W then
			W.t -= dt
			local melee = rz("PED::IS_PED_IN_MELEE_COMBAT", "h->b", her) == true
			local hit = melee and "melee combat" or acts and not W.acts and "a melee action" or nil
			if hit or W.t <= 0 then
				Z.swing = nil
				told += 1
				if told <= 12 then
					if LOGS then log_(string.format("Renzu: she pressed attack (%s) %.2f m from his car, %s", W.how, near, hit and "a punch: " .. hit or "but no punch followed")) end
				end
				if hit then return "she punched his car" end
			end
		end
	else Z.swing = nil end
	Z.smell = (Z.smell or 0.0) - dt
	if Z.smell <= 0 and d < 60.0 then
		Z.smell = 0.1
		local p = Z.spot
		if rz("0x27D3446F29D227B9", "i32,v3,f32->b", -1, p.x, p.y, p.z, 4.5) == true then return "a blast at his car" end -- FIRE::IS_EXPLOSION_IN_SPHERE, -1 = of any kind
		if (tonumber(rz("FIRE::GET_NUMBER_OF_FIRES_IN_RANGE", "v3,f32->i32", p.x, p.y, p.z, 3.0)) or 0) > 0 then return "fire at his car" end
	end
	return nil
end
-- HOW HE FIGHTS (reported by the owner, build .299: weak, a coward, still after a weapon). Three things were wrong. 1. TASK_COMBAT_PED puts the profile of his model over everything that was set before it
-- (found by Kerosene, src/bodyguards.cpp, chaseFight), so ours comes AFTER the order, and again every second. 2. That profile keeps its distance (MinimumDistanceToTarget, 7 m in the game's files),
-- waits, looks for cover and is frightened by bullets. 3. Strength, grit and melee stamina are attributes of their own. Numbers: Kerosene, src/builds/b1794606036.h, read from the game and seen in it.
local FIGHT_ON = { 7, 16, 17, 23, 38, 42, 43, 48, 50, 54, 85 } -- AlwaysFight, CanCharge, CanChaseTargetOnFoot, CanFightArmedPedsWhenNotArmed, DisableBulletReactions, DisableEntryReactions, DisableFleeFromCombat, DisablePinnedDown, DisableReactToBuddyShot, DisableSeekDueToLineOfSight, PreferMelee
local FIGHT_OFF = { 8, 13, 15, 19, 22, 25, 64, 65, 76, 78, 90, 102, 115, 122, 123, 124, 145, 161 } -- AlwaysFlee, CanArrest, CanBeOverwhelmed, CanCommandeerVehicles, CanExecuteTarget, CanInvestigate, FleeIf..., MaintainMinDistanceToTarget, OpenCombatWhenDefensive..., QuitWhenTargetFlees..., UseCover, UseVehicle, (Wait)ToFlee..., IntimidatedWhenDisarmed
local FIGHT_NUMBERS = { { 7, 0.0 }, { 8, 0.0 }, { 12, 0.0 }, { 44, 0.0 }, { 48, -1.0 }, { 50, -1.0 }, { 55, 0.0 }, { 61, 0.0 }, { 62, 0.0 }, { 69, 0.0 } } -- BulletReactionChance, ChanceOfLastManFlee, DisarmWhenShotChance, MinimumDistanceToTarget, PinnedDown..., StartStandAndFireDistance, TriggerChargeTime far / near, StumbleOnShotAtChance
-- vise.log of build .300: the four attributes were 0 and stayed 0. A rank stands under a maximum of its own (Kerosene, research/training: 30 over 0, 31 over 1), so the maximums come first. His moves are
-- hers: the brawling style is the list of punches, kicks and grapples a ped knows, people of the street have "bs_ai" (Kerosene, src/asplayer.cpp, which carries the same things from one ped to another).
local STRONG = { 31, 32, 25, 26, 1, 2, 19, 20 } -- maximum of stamina and melee stamina, how fast they come back, then stamina, melee stamina, strength, grit
local function renzu_ranks(him: any): string
	local out = {}
	for i, k in STRONG do out[i] = k .. "=" .. tostring(rz("ATTRIBUTE::GET_ATTRIBUTE_RANK", "h,i32->i32", him, k)) end
	return table.concat(out, " ")
end
local function renzu_strong(Z: any, skill: number): ()
	local her = nat(N.PLAYER_PED_ID)
	if not there(her) then return end
	Z.ranks = renzu_ranks(Z.ped)
	for _, k in STRONG do
		local hers = tonumber(rz("ATTRIBUTE::GET_ATTRIBUTE_RANK", "h,i32->i32", her, k)) or 0
		local want = (k == 25 or k == 26) and hers or math.max(hers, math.floor(100 * skill))
		if want > 0 and want <= 1000 then rz("ATTRIBUTE::SET_ATTRIBUTE_BASE_RANK", "h,i32,i32->", Z.ped, k, want) end
	end
	local moves, his = nil :: any, rz("PED::_GET_PED_BRAWLING_STYLE", "h->u32", Z.ped)
	if CFG.renzu_her_moves ~= false then moves = rz("PED::_GET_PED_BRAWLING_STYLE", "h->u32", her) end
	if type(moves) == "number" and moves ~= 0 and moves ~= his then rz("PED::_SET_PED_BRAWLING_STYLE", "h,u32->", Z.ped, moves) end
	local theirs = LOGS and renzu_ranks(her) or ""
	if LOGS then log_(string.format("Renzu: fighting style was %s, hers is %s; her attributes %s", tostring(his), tostring(moves), theirs)) end
end
local function renzu_fists(Z: any): ()
	local skill = math.clamp(tonumber(CFG.renzu_fist_skill) or 1.0, 0.0, 1.0)
	rz("PED::SET_PED_COMBAT_ABILITY", "h,i32->", Z.ped, skill > 0.66 and 2 or skill > 0.33 and 1 or 0)
	rz("PED::SET_COMBAT_FLOAT", "h,i32,f32->", Z.ped, 20, skill) -- FightProficiency
	rz("PED::SET_PED_COMBAT_MOVEMENT", "h,i32->", Z.ped, 2) -- WillAdvance
	rz("PED::SET_PED_COMBAT_RANGE", "h,i32->", Z.ped, 0) -- Near
	rz("PED::SET_PED_TARGET_LOSS_RESPONSE", "h,i32->", Z.ped, 1) -- NeverLoseTarget
	for _, v in FIGHT_ON do rz("PED::SET_PED_COMBAT_ATTRIBUTES", "h,i32,b->", Z.ped, v, true) end
	for _, v in FIGHT_OFF do rz("PED::SET_PED_COMBAT_ATTRIBUTES", "h,i32,b->", Z.ped, v, false) end
	for _, v in FIGHT_NUMBERS do rz("PED::SET_COMBAT_FLOAT", "h,i32,f32->", Z.ped, v[1], v[2]) end
	Z.fists = (tonumber(Z.fists) or 0) + 1
	if Z.fists == 1 then renzu_strong(Z, skill)
	elseif Z.fists == 2 then
		local style, now = LOGS and rz("PED::_GET_PED_BRAWLING_STYLE", "h->u32", Z.ped), LOGS and renzu_ranks(Z.ped) or ""
		if LOGS then log_(string.format("Renzu: a second later his style is %s, his attributes were %s, are %s", tostring(style), tostring(Z.ranks), now)) end
	end
end
-- ON HIS FEET (reported by the owner, build .299: he went down and stood straight up from one frame to the next). "Cannot fall" was said again only every few seconds, but heavy fire clears it (Kerosene,
-- src/bodyguards.cpp, brace): he fell, and the next time it was said he was upright at once. So it is said every frame while he is out. Should he lie there all the same, nothing is said and no order is
-- given until he has got up by himself.
local FALLS = 0x3EFFF -- what may not knock him down: bullets, cars, fire, shocks, her, blasts, blows, falls, water, smoke ... (eRagdollBlockingFlags, VISE)
local function renzu_firm(him: any): ()
	rz("PED::SET_PED_CAN_RAGDOLL", "h,b->", him, false)
	rz("PED::SET_PED_CAN_RAGDOLL_FROM_PLAYER_IMPACT", "h,b->", him, false)
	rz("PED::SET_RAGDOLL_BLOCKING_FLAGS", "h,i32->", him, FALLS)
end
NPC.renzu_firm = renzu_firm
local function renzu_lies(Z: any, dt: number): boolean -- every frame while he is out; true = he is on the ground or getting up
	local how = NPC.falls(Z.ped) and "ragdoll" or nat(N.INCAPACITATED, Z.ped) == true and "incapacitated" or nil
	if how then
		if not Z.lies then
			Z.downs = (Z.downs or 0) + 1
			if Z.downs <= 6 then if LOGS then log_("Renzu: he is on the ground (" .. how .. "), he gets up by himself") end end
		end
		Z.lies = 0.0
		return true
	end
	if Z.lies then
		Z.lies += dt
		if Z.lies < 1.2 then return true end -- the game's own getting up
		Z.lies, Z.way, Z.order, Z.retell = nil, nil, 0.0, true
	end
	if CFG.renzu_stands ~= false then renzu_firm(Z.ped) end
	return false
end
-- ONLY HIS FISTS (reported by the owner, build .297: he kept running to a gun that lay on the ground). Attribute 134 = AllowPickupBetterWeapons, on by default; the game's own missions switch it off for
-- people who are not to fetch a gun. It was off already (vise.log of build .299), and he took a stun gun all the same. So also ped flag 197 = BlockWeaponSwitching (number and name: VISE, seen in the game by
-- Kerosene), and the fight itself starts only beside her (STEP.fight). 6 = AlwaysEquipBestWeapon. Should he hold something all the same, it is taken from him, one call a frame, and he goes on with his fists.
local function renzu_no_gun(Z: any): ()
	local off = CFG.renzu_only_fists ~= false
	local was = nil :: any
	if Z.no_gun == nil then was = rz("PED::_GET_PED_COMBAT_ATTRIBUTE", "h,i32->b", Z.ped, 134) end
	rz("PED::SET_PED_COMBAT_ATTRIBUTES", "h,i32,b->", Z.ped, 134, not off)
	if off then rz("PED::SET_PED_COMBAT_ATTRIBUTES", "h,i32,b->", Z.ped, 6, false) end
	rz("PED::SET_PED_CONFIG_FLAG", "h,i32,b->", Z.ped, 197, off and not Z.strip)
	if Z.no_gun ~= nil then return end
	Z.no_gun = off
	local now = rz("PED::_GET_PED_COMBAT_ATTRIBUTE", "h,i32->b", Z.ped, 134)
	if LOGS then log_("Renzu: may he fetch a gun from the ground? was " .. tostring(was) .. ", is " .. tostring(now)) end
end
local function renzu_hands(Z: any, dt: number): boolean -- true = a gun is being taken from him
	if CFG.renzu_only_fists == false then return false end
	if Z.strip then
		Z.strip += 1
		if Z.strip <= 4 then rz("WEAPON::_REMOVE_PED_WEAPONS_OF_TYPE", "h,i32,u64->", Z.ped, Z.strip, 0) return true end
		Z.strip = nil
		nat(N.SET_CURRENT_WEAPON, Z.ped, tonumber(nat(N.UNARMED_HASH, Z.ped)) or 0xA2719263, true, 0, false, false, 0)
		renzu_no_gun(Z)
		Z.order, Z.retell = 0.0, true -- whatever he was told is told again
		return false
	end
	Z.hands = (Z.hands or 0.0) - dt
	if Z.hands > 0 then return false end
	Z.hands = 0.25
	local out = buffer.create(8)
	local got = rz("WEAPON::GET_CURRENT_PED_WEAPON", "h,buf,i32,b->b", Z.ped, out, 0, true)
	local w = got ~= nil and buffer.readu32(out, 0) or 0
	if w == 0 or w == 0xA2719263 or w == 0x5595784F then return false end
	Z.strip, Z.hands = 0, 1.0
	rz("PED::SET_PED_CONFIG_FLAG", "h,i32,b->", Z.ped, 197, false) -- or his fists could not be put up again
	if LOGS then log_(string.format("Renzu: he has weapon 0x%08X in his hands, it is taken from him", w)) end
	return true
end
local function renzu_attack(Z: any, her: any): ()
	rz("TASK::TASK_COMBAT_PED", "h,h,u32,i32,i32,i32->", Z.ped, her, 0, 16, 0, 0)
	renzu_fists(Z) -- after the order, it brings the profile of his model along
	renzu_no_gun(Z)
	Z.order, Z.way = 1.0, "hits"
end
-- He runs straight at her, as fast as the game lets him (1 walk, 2 run, 3 sprint), and nothing on the way is of interest to him: this is no fight for the game yet, so it does not think about cover or guns.
local BESIDE, LOST = 3.0, 4.5 -- metres: from here on he fights, farther than that he runs again
local function renzu_chase(Z: any, her: any): ()
	rz("TASK::TASK_FOLLOW_TO_OFFSET_OF_ENTITY", "h,h,v3,f32,i32,f32,b,b,b,b,b->", Z.ped, her, 0.0, 0.5, 0.0, math.clamp(tonumber(CFG.renzu_chase_speed) or 3.0, 1.0, 3.0), -1, 0.75, true, false, false, false, false)
	Z.order, Z.way = 1.0, "runs"
end
-- WHAT HE SAYS: renzu_lines in ZED_Settings.luau, one row = one line with all that belongs to it, also when he gets out and when he comes (wished by the owner, build .281). All rows of a scenario are
-- said, from top to bottom. A new line: the recording into ZED_Sounds (mono), python3 dev/make_echo.py for its echoes, a row in the settings.
local function secs(v: any, most: number): number return math.clamp(tonumber(v) or 0.0, 0.0, most) end
local function renzu_rows(scenario: string): { any }
	local out = {}
	for _, q in type(CFG.renzu_lines) == "table" and CFG.renzu_lines or {} do
		if type(q) == "table" and q.scenario == scenario and type(q.file) == "string" then out[#out + 1] = q end
	end
	return out
end
-- when he gets out and when he comes after her, in seconds from now, out of the rows of this scenario
function NPC.renzu_plan(scenario: string): (number, number)
	local t, get_out, chase = 0.0, nil :: number?, nil :: number?
	for _, q in renzu_rows(scenario) do
		t += secs(q.delay, 60.0)
		if not get_out and type(q.get_out) == "number" then get_out = t + secs(q.get_out, 60.0) end
		if not chase and type(q.chase) == "number" then chase = t + secs(q.chase, 60.0) end
		t += secs(q.length, 30.0)
	end
	return get_out or 0.0, chase or 0.0
end
local CATEGORY: { [string]: string } = { ["she shot at him"] = "shot", ["she punched him"] = "punched", ["she punched his car"] = "punched", ["a blast at his car"] = "bombed", ["fire at his car"] = "burned" }
-- the shop behind him and the other side of the street, both run north to south: the x of each front
local FRONTS = { { file = "_WALL", x = -1212.5, loud = 0.4 }, { file = "_STREET", x = -1188.0, loud = 0.45 } }
function NPC.renzu_say(Z: any, category: string): () -- starts a category; what he was saying before is over
	local lines = renzu_rows(category)
	if #lines == 0 or CFG.renzu_voice == false then return end
	Z.talk = { name = category, lines = lines, i = 0, t = secs(lines[1].delay, 60.0) }
end
function NPC.renzu_talk(Z: any, d: number, dt: number): () -- every frame: the next line, once the one before is over
	local T, him = Z.talk, Z.ped
	if not T then return end
	T.t -= dt
	if T.t > 0 then return end
	T.i += 1
	local q = T.lines[T.i]
	if not q or not there(him) then Z.talk = nil return end
	local length, after = secs(q.length, 30.0), T.lines[T.i + 1]
	local gap = after and secs(after.delay, 60.0) or 0.0
	T.t = length + gap
	-- the voice is heard from him, the words are the game's own subtitle (VISE::_SHOW_SUBTITLE), at the bottom like for everybody else
	local heard = require("ZED_Core/ZED_Sound").voice(q.file, function()
		if not there(him) then return nil end
		local x, y, z = nat(N.GET_ENTITY_COORDS, him, true)
		if type(x) ~= "number" then return nil end
		return x, y, z + 0.6
	end, (tonumber(CFG.renzu_voice_volume) or 1.0) * (tonumber(q.volume) or 1.0), CFG.renzu_voice_8d ~= false and FRONTS or nil, q.near, q.far)
	local red = tostring(CFG.renzu_name_color or "")
	local name = red ~= "" and red .. "Renzu:~s~" or "Renzu:" -- ~s~ = back to the usual colour. Not proven for subtitles: shows the game the signs themselves, renzu_name_color = ""
	local shown = nil
	if d < 50.0 and type(q.text) == "string" and q.text ~= "" then shown = rz("VISE::_SHOW_SUBTITLE", "buf,i32->u32", buffer.fromstring(name .. " " .. q.text .. "\0"), math.floor((length + 0.35) * 1000)) end
	if LOGS then log_(string.format("Renzu: says \"%s\" (%s, %d of %d), sound: %s, subtitle: %s", tostring(q.text), T.name, T.i, #T.lines, tostring(heard), tostring(shown))) end
end
-- ONLY HIS OWN LINES (wished by the owner, build .282): the voice the game gives his model is off, its greetings, curses and groans. Muted again with every renzu_safe; a line the game starts all the same is
-- cut (Kerosene, restricted.cpp, found that it does). His own lines are no speech of the game, so nothing of this touches them.
local function renzu_mute(him: any): ()
	rz("AUDIO::STOP_PED_SPEAKING", "h,b->", him, true)
	rz("AUDIO::DISABLE_PED_PAIN_AUDIO", "h,b->", him, true)
end
NPC.renzu_mute = renzu_mute
local function renzu_hush(Z: any, dt: number): ()
	Z.hush = (Z.hush or 0.0) - dt
	if Z.hush > 0 then return end
	Z.hush = 0.1
	if rz("AUDIO::IS_ANY_SPEECH_PLAYING", "h->b", Z.ped) == true then rz("AUDIO::STOP_CURRENT_PLAYING_SPEECH", "h,i32->", Z.ped, 0) end
end
function NPC.renzu_angry(Z: any, her: any, why: string): ()
	local scenario = CATEGORY[why] or ""
	local get_out, chase = NPC.renzu_plan(scenario)
	if LOGS then log_(string.format("Renzu: %s (%s), he gets out after %.1f s and comes after %.1f s", why, scenario, get_out, chase)) end
	Z.state, Z.t, Z.chase = "provoked", get_out, chase
	NPC.renzu_say(Z, scenario)
end
-- the scene, timed by the rows of renzu_lines: he stays in his seat, gets out, stands there and looks at her, then comes
function STEP.provoked(Z: any, L: any, dt: number, d: number, her: any): ()
	Z.t -= dt
	if Z.t > 0 then return end
	Z.state, Z.t, Z.order, Z.gone = "out", 0.0, 0.0, 0.0
	rz("ENTITY::CLEAR_ENTITY_LAST_DAMAGE_ENTITY", "h->", her) -- only a punch from now on counts
	Z.health, Z.hurt, Z.mark_t, Z.missed = nil, nil, nil, 0
	rz("VEHICLE::SET_VEHICLE_DOORS_LOCKED", "h,i32->", Z.car, 1) -- or he could not get out; she still cannot get in
	nat(N.SET_CURRENT_WEAPON, Z.ped, tonumber(nat(N.UNARMED_HASH, Z.ped)) or 0xA2719263, true, 0, false, false, 0)
	NPC.brave(Z.ped)
	renzu_no_gun(Z)
	Z.way, Z.lies, Z.downs = nil, nil, 0
	rz(DeathSquad.N_TASK_LEAVE_ANY_VEHICLE[1], DeathSquad.N_TASK_LEAVE_ANY_VEHICLE[2], Z.ped, 0, 0)
end
local function her_dead(her: any): boolean return dead(her) == true end
function STEP.out(Z: any, L: any, dt: number, d: number, her: any): ()
	Z.t += dt
	local inside = renzu_sits(Z)
	if inside and Z.t < OUT or not inside and renzu_lies(Z, dt) then return end
	if inside then -- the door does not let him: he is put beside it
		nat(N.CLEAR_TASKS, Z.ped, false, false)
		nat(N.SET_COORDS, Z.ped, Z.spot.x - math.cos(Z.at.h) * 1.8, Z.spot.y - math.sin(Z.at.h) * 1.8, Z.spot.z + 0.2, false, false, false, 0.0)
	elseif Z.t < 0.5 then return end
	Z.state, Z.t = "stares", math.max(0.0, Z.chase or 0.0)
	if Z.t > 0 then rz("TASK::TASK_TURN_PED_TO_FACE_ENTITY", "h,h,i32,f32,f32,f32->", Z.ped, her, math.floor(Z.t * 1000) + 500, 0.0, 0.0, 0.0) end
end
function STEP.stares(Z: any, L: any, dt: number, d: number, her: any): ()
	Z.t -= dt
	if renzu_lies(Z, dt) then return end
	if Z.t > 0 then return end
	if LOGS then log_("Renzu: now he comes after her") end
	Z.state, Z.t, Z.order, Z.way = "fight", 0.0, 0.0, nil
end
-- DID HIS PUNCH LAND? (reported by the owner, build .294: she got out of the way and was dead all the same.) The game's "she was damaged by him" alone is no hit: a brush of his arm sets it too and
-- costs no health (measured in the game by Kerosene, sandbox.cpp, Super Punch: on the frame a punch lands, the health drops and the mark turns on). So both have to come together, within a quarter of a
-- second. A mark without lost health is wiped, or it would make the next scratch from anybody else deadly. Gives the health it cost her, or nil.
local TOGETHER = 0.25
local function renzu_landed(Z: any, her: any, apart: number, dt: number): number?
	local now = tonumber(rz("ENTITY::GET_ENTITY_HEALTH", "h->i32", her))
	if not now then return nil end
	local lost = Z.health and Z.health - now or 0
	Z.health = now
	if lost > 0 then Z.hurt = { t = TOGETHER, n = lost } elseif Z.hurt then
		Z.hurt.t -= dt
		if Z.hurt.t <= 0 then Z.hurt = nil end
	end
	if rz("0xEEBC537984918413", "h,h,b,b->b", her, Z.ped, true, false) ~= true then Z.mark_t = nil return nil end -- ENTITY::HAS_ENTITY_BEEN_DAMAGED_BY_ENTITY
	if Z.hurt and apart < 3.0 then return Z.hurt.n end
	Z.mark_t = (Z.mark_t or 0.0) + dt
	if Z.mark_t > TOGETHER then
		Z.mark_t = nil
		rz("ENTITY::CLEAR_ENTITY_LAST_DAMAGE_ENTITY", "h->", her)
		Z.missed = (Z.missed or 0) + 1
		if Z.missed <= 6 then if LOGS then log_(string.format("Renzu: his punch did not land, she lost no health (%.2f m away)", apart)) end end
	end
	return nil
end
function STEP.fight(Z: any, L: any, dt: number, d: number, her: any): ()
	Z.t += dt
	local lies = renzu_lies(Z, dt)
	if not lies then renzu_hands(Z, dt) end
	if her_dead(her) then
		Z.gone += dt
		if Z.gone < 4.0 then return end
	else
		local hx, hy, hz = nat(N.GET_ENTITY_COORDS, Z.ped, true)
		local x, y, z = nat(N.GET_ENTITY_COORDS, her, true)
		local apart = type(hx) == "number" and type(x) == "number" and dist(x, y, z, hx, hy, hz) or 0.0
		local cost = CFG.renzu_one_punch ~= false and renzu_landed(Z, her, apart, dt) or nil
		if cost then
			if LOGS then log_(string.format("Renzu: his punch landed (%d health, %.2f m away), she is dead", cost, apart)) end
			rz("ENTITY::SET_ENTITY_HEALTH", "h,i32,h,b,b->", her, 0, Z.ped, false, false)
			NPC.renzu_say(Z, "killed")
			return
		end
		Z.gone = (d > AWAY or apart > AWAY) and Z.gone + dt or 0.0
		if Z.gone < 3.0 then
			Z.order -= dt
			Z.tell = (Z.tell or 0.0) + dt
			if Z.tell >= 5.0 then
				Z.tell = 0.0
				local busy = LOGS and rz("PED::IS_PED_IN_COMBAT", "h,h->b", Z.ped, her)
				if LOGS then log_(string.format("Renzu: %.0f s after her, %.1f m away, %s, in the game's fight: %s, punches that missed: %d", Z.t, apart, tostring(Z.way), tostring(busy), Z.missed or 0)) end
			end
			if lies or Z.strip then return end
			local runs = apart > (Z.way == "hits" and LOST or BESIDE)
			if runs then
				if Z.way ~= "runs" or Z.order <= 0 then renzu_chase(Z, her) end
			elseif Z.way ~= "hits" or Z.order <= 0 then
				if Z.way ~= "hits" or Z.retell or rz("PED::IS_PED_IN_COMBAT", "h,h->b", Z.ped, her) ~= true then renzu_attack(Z, her)
				else
					Z.order = 1.0
					renzu_fists(Z)
					renzu_no_gun(Z)
				end
				Z.retell = nil
			end
			return
		end
	end
	if LOGS then log_("Renzu: it is over, he goes back to his car") end
	Z.state, Z.t, Z.order, Z.gone = "back", 0.0, 0.0, 0.0
	nat(N.CLEAR_TASKS_SOFT, Z.ped, false, false)
	rz("VEHICLE::SET_VEHICLE_DOORS_LOCKED", "h,i32->", Z.car, 1)
end
function STEP.back(Z: any, L: any, dt: number): ()
	Z.t += dt
	if Z.t < 30.0 and renzu_lies(Z, dt) then return end
	renzu_hands(Z, dt)
	Z.order -= dt
	local sits = renzu_sits(Z)
	if not sits and Z.t > 30.0 then -- something is in his way
		rz(DeathSquad.N_SET_PED_INTO_VEH[1], DeathSquad.N_SET_PED_INTO_VEH[2], Z.ped, Z.car, -1)
		sits = true
	end
	if sits then
		Z.state, Z.calm, Z.shot = "there", 0.0, 0.0
		NPC.renzu_safe()
		NPC.renzu_say(Z, "back")
		if LOGS then log_("Renzu: he sits in his car again") end
	elseif Z.order <= 0 then
		Z.order = 10.0
		rz("TASK::TASK_ENTER_VEHICLE", "h,h,i32,i32,f32,i32->", Z.ped, Z.car, 20000, -1, 2.0, 0)
	end
end
-- HIS TRUNK (wished by the owner): she may open and shut it, the doors stay locked. 4 = the lid in front, 5 = the one behind; the prompt is at the end of the car where there is one.
-- THE LID MOVES (reported by the owner, build .284: it was open or shut from one frame to the next). The game swings a door with its physics, and his car is held still, so nothing swings. So its angle is
-- given frame by frame (SET_VEHICLE_DOOR_CONTROL). Should the lid not follow that, the car is let go for the moment, brake on, and the game swings it by itself.
local OPENS, SHUTS = 1.15, 0.85 -- seconds
local lid_clock = 0.0
local function lid_ratio(Z: any, door: number): number return tonumber(rz("VEHICLE::GET_VEHICLE_DOOR_ANGLE_RATIO", "h,i32->f32", Z.car, door)) or 0.0 end
local function renzu_lid(Z: any, dt: number): ()
	lid_clock += dt
	local M = Z.moves
	if not M then return end
	if not M.go then
		M.wait = (M.wait or 0.0) + dt
		if M.wait > 12.0 then Z.moves = nil end -- her hand never came: the prompt is there again
		return
	end
	M.t += dt
	local k = math.clamp(M.t / (M.open and OPENS or SHUTS), 0.0, 1.0)
	if M.free then -- the game swings it
		local r = lid_ratio(Z, M.door)
		if M.t < 3.0 and (M.open and r < 0.97 or not M.open and r > 0.02) then return end
		Z.loose = nil
		Props.hold(Z.car, true)
		nat(N.SET_COORDS, Z.car, Z.spot.x, Z.spot.y, Z.spot.z, false, false, false, 0.0)
		nat(N.SET_ENTITY_HEADING, Z.car, Z.at.h)
		Z.moves = nil
		return
	end
	-- up: quick at first, then softly to its stop; down: it falls faster and faster
	local want = M.open and 1.0 - (1.0 - k) ^ 2.2 or 1.0 - k ^ 1.8
	want = M.from + ((M.open and 1.0 or 0.0) - M.from) * (M.open and want or 1.0 - want)
	rz("VEHICLE::SET_VEHICLE_DOOR_CONTROL", "h,i32,i32,f32->", Z.car, M.door, 1, want)
	if not M.seen and math.abs(want - M.from) > 0.45 then
		M.seen = true
		local r = lid_ratio(Z, M.door)
		local follows = math.abs(r - want) < 0.25
		if LOGS then log_(string.format("Renzu: the lid of his trunk: wanted %.2f, is %.2f, %s", want, r, follows and "it follows" or "the game swings it instead")) end
		if not follows then
			M.free, M.t = true, 0.0
			Z.loose = { t = 0.0, z = Z.spot.z, still = 0.0, lid = true }
			rz("VEHICLE::SET_VEHICLE_HANDBRAKE", "h,b->", Z.car, true)
			Props.hold(Z.car, false)
			if M.open then rz("VEHICLE::SET_VEHICLE_DOOR_OPEN", "h,i32,b,b->", Z.car, M.door, false, false)
			else rz("VEHICLE::SET_VEHICLE_DOOR_SHUT", "h,i32,b->", Z.car, M.door, false) end
			return
		end
	end
	if k < 1.0 then return end
	if not M.open then rz("VEHICLE::SET_VEHICLE_DOOR_SHUT", "h,i32,b->", Z.car, M.door, true) end -- into its lock
	Z.moves = nil
end
local function renzu_trunk(Z: any, x: number, y: number, z: number, dt: number): ()
	if CFG.renzu_trunk == false then return end
	local CustomPrompt, Prompts = require("ZED_Core/ZED_CustomPrompt"), require("ZED_Core/ZED_Prompts")
	if not Z.lids then
		Z.lids = {}
		for _, door in { 5, 4 } do Z.lids[door] = rz("VEHICLE::_DOES_VEHICLE_HAVE_DOOR", "h,i32->b", Z.car, door) == true end
		if LOGS then log_(string.format("Renzu: his car has a lid in front: %s, behind: %s", tostring(Z.lids[4]), tostring(Z.lids[5]))) end
	end
	local fx, fy, p = -math.sin(Z.at.h), math.cos(Z.at.h), Z.spot
	Z.counter = nil
	local best, near = nil :: any, 1.8
	for door, has in pairs(Z.lids) do
		local k = (door == 5 and NPC.SAVED.renzu.car.trunk ~= "front") and -2.6 or 2.25
		local d = dist(x, y, z, p.x + fx * k, p.y + fy * k, p.z + 0.6)
		if has and d < near then best, near = { door = door, x = p.x + fx * k, y = p.y + fy * k }, d end
	end
	if not best then
		if Z.lid then CustomPrompt.drop("renzu_trunk") end
		Z.lid = nil
		return
	end
	Z.lid = best.door
	if Z.moves or require("ZED_Core/ZED_Shop").YAS.busy then CustomPrompt.drop("renzu_trunk") return end -- busy: she takes the drill out, the lid stays up
	local open = lid_ratio(Z, best.door) > 0.3
	-- THE SHOP IS IN HIS TRUNK (wished by the owner, build .286): ZED_DLC.luau shows its prompt and opens the list, as long as this stands here.
	-- THE KEYS (reported by the owner, build .286: the shop opened when the trunk was to be closed): the key that opens the trunk always closes it again, also while the list is open, which then goes away.
	-- The shop has a key of its own, key_trunk_shop. On a controller the list itself uses that button, so the trunk has no prompt as long as the list is open.
	local Shop = require("ZED_Core/ZED_Shop")
	Z.counter = { x = best.x, y = best.y, z = p.z, m = near, open = open }
	if Shop.YAS.list ~= nil and Input.device() == "pad" then CustomPrompt.drop("renzu_trunk") return end
	local word = open and "trunk_shut" or "trunk_open"
	if not CustomPrompt.show("renzu_trunk", 1, { x = best.x, y = best.y, z = p.z, h = 0.0, grey = Prompts.faded(word) }, 0.0, 0.5, Prompts.get(word), dt) then return end
	NPC.renzu_move_lid(Z, best, not open)
end
function NPC.renzu_move_lid(Z: any, best: any, up: boolean, alone: boolean?): () -- alone = without her hand
	local p = Z.spot
	local M = { door = best.door, open = up, t = 0.0, from = lid_ratio(Z, best.door), go = false }
	Z.moves = M
	local her = alone ~= true and player() or nil
	if CFG.card_animations == false or not her then M.go = true return end
	-- her hand first, the lid goes with it. Walks she on, it stays as it is
	Animation.lift(her, { point = { x = best.x, y = best.y, z = p.z + 0.35 }, clock = function(): number return lid_clock end, touch = function() M.go = true end,
		done = function(ok: boolean) if not M.go and Z.moves == M then Z.moves = nil end end })
end
-- ON ITS WHEELS (reported by the owner, build .273: the tires stuck in the asphalt). The car was held still before its springs had carried it once. So it is let go for a moment, brake on, as soon as the
-- road around it is loaded, and held again where it comes to rest. Falls it, it goes back.
-- WHERE THE DRILL LIES IN HIS TRUNK. Measured in the game along the middle of the car (recording of build .286, AIM of the ESP): front 2.29 m before its middle, edge of the trunk 0.26 m above the car's
-- own point, floor 0.16 m, back wall 1.54 m before the middle. So the drill lies 1.86 m before it, and she stands 0.57 m from it like at Yasmani's counter (the clips are made for that).
function NPC.renzu_kit(): any -- nil = his car does not stand there yet
	local Z = NPC.RENZU
	if not Z.settled or not Z.spot or not there(Z.car) then return nil end
	local p, k = Z.spot, 1.86 + 0.57
	if not Z.kit or Z.kit.from ~= p.z then
		Z.kit = { x = p.x - math.sin(Z.at.h) * k, y = p.y + math.cos(Z.at.h) * k, z = p.z + 0.64, h = (Z.at.h + math.pi) % (2 * math.pi), floor = p.z + 0.17, from = p.z }
	end
	return Z.kit
end
function NPC.renzu_ajar(): boolean -- his trunk is not shut
	local Z = NPC.RENZU
	return Z.moves ~= nil or there(Z.car) and lid_ratio(Z, Z.lids and Z.lids[5] and 5 or 4) > 0.03
end
function NPC.renzu_sells(): boolean return CFG.shop_in_trunk ~= false and CFG.renzu ~= false and CFG.renzu_trunk ~= false end
local function renzu_lid_alone(Z: any, d: number, dt: number): () -- she left it open and is gone
	Z.left = d > 6.0 and (Z.left or 0.0) + dt or 0.0
	if Z.left < 1.0 or Z.moves or not Z.lids or d > 60.0 then return end
	Z.left = -4.0 -- asked again after five seconds
	for door, has in pairs(Z.lids) do
		if has and lid_ratio(Z, door) > 0.3 then NPC.renzu_move_lid(Z, { door = door, x = 0.0, y = 0.0 }, false, true) return end
	end
end
-- HIS SPRINGS (reported by the owner, build .297, screenshot: the car stood high on hanging wheels). A thing that was held still is asleep for the game: let go, it stayed up where it had been lifted to,
-- and was held again right there (the log said so: 0.120 m higher, just what it was lifted). So it is woken like the vault money (Props.loose), held again only after it has really moved and its springs
-- are at rest, and not put anywhere after that, a car that is put somewhere starts with its wheels hanging.
local LIFT = 0.12
local function renzu_wake(Z: any): ()
	Props.hold(Z.car, false)
	rz("0x09931CBB0403BB8C", "h,b->", Z.car, true) -- ENTITY::SET_ENTITY_DYNAMIC
	rz("0x0F1DF8CF8EFCEE52", "h->", Z.car) -- PHYSICS::ACTIVATE_PHYSICS
end
local function renzu_settle(Z: any, dt: number, d: number): ()
	if Z.moves then return end
	if Z.settled and not Z.loose then -- done, unless it did not work: then twice more when she is near, with half a minute between (he does not notice her meanwhile)
		if not Z.hangs or Z.hangs > 2 or d > 40.0 then return end
		Z.hang_t = (Z.hang_t or 0.0) + dt
		if Z.hang_t < 30.0 then return end
		Z.hang_t = 0.0
	end
	if not Z.loose then
		if rz("ENTITY::HAS_COLLISION_LOADED_AROUND_ENTITY", "h->b", Z.car) ~= true then return end
		Z.loose = { t = 0.0, z = Z.spot.z, still = 0.0, kick = 0.0 }
		rz("VEHICLE::SET_VEHICLE_HANDBRAKE", "h,b->", Z.car, true)
		Props.hold(Z.car, false)
		nat(N.SET_COORDS, Z.car, Z.spot.x, Z.spot.y, Z.spot.z + LIFT, false, false, false, 0.0)
		renzu_wake(Z)
		return
	end
	local W = Z.loose
	W.t += dt
	local x, y, z = nat(N.GET_ENTITY_COORDS, Z.car, true)
	if type(z) ~= "number" then return end
	W.still = math.abs(z - W.z) < 0.002 and W.still + dt or 0.0
	W.z = z
	if not W.fell then
		W.fell = W.t > 0.05 and math.abs(z - Z.spot.z - LIFT) > 0.01 -- down, or up where the road is higher
		W.kick += dt
		if not W.fell and W.kick > 0.5 then
			W.kick = 0.0
			if W.t > 1.4 and not W.put then -- it sleeps on: the game puts it on its wheels itself
				W.put = true
				rz("VEHICLE::SET_VEHICLE_ON_GROUND_PROPERLY", "h,b,i32,b->b", Z.car, false, 0, false)
			end
			renzu_wake(Z)
		end
	end
	local off = dist(x, y, z, Z.spot.x, Z.spot.y, Z.spot.z)
	if off < 0.8 and W.t < (W.fell and 5.0 or 3.0) and (not W.fell or W.t < 1.5 or W.still < 0.4) then return end
	Props.hold(Z.car, true)
	Z.loose, Z.settled = nil, true
	if off < 0.8 and W.fell then
		Z.hangs = nil
		if LOGS then log_(string.format("Renzu: his car stands on its wheels, it came down %.3f m of the %.2f m it was lifted, %.1f s%s, %+.3f m from the height before", Z.spot.z + LIFT - z, LIFT, W.t, W.put and " (put there by the game)" or "", z - Z.spot.z)) end
		local more = math.clamp(tonumber(CFG.renzu_car_height) or 0.0, -0.3, 0.3)
		Z.spot.x, Z.spot.y, Z.spot.z = x, y, z + more
		if more == 0.0 then return end
	else
		Z.hangs = (Z.hangs or 0) + 1 -- once more when she is near
		if LOGS then log_(string.format("Renzu: his car did not come to rest (it moved: %s, %.2f m off), it is held as before", tostring(W.fell), off)) end
	end
	nat(N.SET_COORDS, Z.car, Z.spot.x, Z.spot.y, Z.spot.z, false, false, false, 0.0)
	nat(N.SET_ENTITY_HEADING, Z.car, Z.at.h)
end
-- HIS NAME WHEN SHE LOOKS AT HIM (wished by the owner: the game wrote "DJ" beside the button, what his model is). The game has a native with which its scripts give one single person another title there,
-- ENTITY::_SET_PROMPT_CHARACTER_HASH_FOR_ENTITY (build .305; found by ViceNET, plugin/src/focusname.h), and VISE makes a text of the game out of our words. Nobody else's title changes.
-- Up to .304 the words of his label were replaced, but the game gave none for him (log of the owner).
local function renzu_name(Z: any, d: number, dt: number): ()
	Z.title_t = (Z.title_t or 0.0) - dt
	if Z.title_t > 0 or not Z.ped or d > 40.0 then return end
	Z.title_t = 2.0
	local words = string.sub(tostring(CFG.renzu_shown_name or ""), 1, 60)
	if words == "" then
		if Z.title then rz("ENTITY::_CLEAR_PROMPT_CHARACTER_HASH_FOR_ENTITY", "h->", Z.ped) end
		Z.title = nil
		return
	end
	local K = NPC.RENZU_TITLE
	if K.words ~= words then
		local ok, key, why = pcall(function() return (vise :: any).gameui.text_key(words) end)
		if not ok or type(key) ~= "number" or key == 0 then
			if LOGS then log_("Renzu: no text for his name (" .. tostring(if ok then why else key) .. ")") end
			Z.title_t = 30.0
			return
		end
		K.words, K.key = words, key % 4294967296
	end
	local now = rz("ENTITY::_GET_ENTITY_LABEL_HASH", "h->i32", Z.ped)
	if type(now) == "number" and now % 4294967296 == K.key and Z.title == K.key then return end -- it is still there
	Z.title_n = if Z.title == K.key then (Z.title_n or 0) + 1 else 0
	if Z.title_n > 5 then Z.title_t = 30.0 end -- it cannot be read back: now and then is enough
	rz("ENTITY::_SET_PROMPT_CHARACTER_HASH_FOR_ENTITY", "h,u32->", Z.ped, K.key)
	local back = LOGS and rz("ENTITY::_GET_ENTITY_LABEL_HASH", "h->i32", Z.ped)
	if Z.title_n == 0 then
		if LOGS then log_(string.format("Renzu: his title for the game is \"%s\" now (text %08X; before: %s, read back: %s)", words, K.key, tostring(now), tostring(back))) end
	end
	Z.title = K.key
end
NPC.RENZU_TITLE = {} :: any
-- HIS CAR RADIO (build .302): on while she is near, off when she is gone; each time from another place of the song
local function renzu_radio(Z: any, d: number, dt: number): ()
	local Sound = require("ZED_Core/ZED_Sound")
	local far = math.clamp(tonumber(CFG.renzu_radio_far) or 35.0, 8.0, 200.0)
	if CFG.renzu_radio == false or not Z.car or Z.state == "none" or Z.state == "car" or d > far + 10.0 then
		if Z.radio then
			Z.radio = nil
			Sound.radio_stop()
			if LOGS then log_("radio: off") end
		end
		return
	end
	Z.radio_t = (Z.radio_t or 0.0) - dt
	if Z.radio and Sound.radio_plays() or Z.radio_t > 0 or d > far or not Z.settled then return end
	Z.radio_t = 5.0 -- it cannot play: asked again later
	if rz("AUDIO::_GET_ENTITY_RADIO_IS_ON", "h,b->b", Z.car, false) == true then rz("AUDIO::_TURN_ENTITY_RADIO_OFF", "h,b->b", Z.car, true) end -- the game's own stations, or there are two songs
	local car = Z.car
	Z.radio = Sound.radio(function()
		if not there(car) then return nil end
		local x, y, z = nat(N.GET_ENTITY_COORDS, car, true)
		if type(x) ~= "number" then return nil end
		return x, y, z + 0.3
	end, tonumber(CFG.renzu_radio_volume) or 0.7, math.clamp(tonumber(CFG.renzu_radio_near) or 3.0, 0.5, 50.0), far, tonumber(CFG.renzu_radio_rest) or 60.0) or nil
end
function NPC.renzu_tick(dt: number): ()
	local Z, L = NPC.RENZU, NPC.SAVED.renzu
	if not vise.native.available() then return end
	if CFG.renzu == false then
		if Z.state ~= "none" then NPC.renzu_drop("switched off") end
		if Z.reserved then Z.reserved = nil renzu_reserve(Z, true) end
		return
	end
	local her = player()
	if not her then return end
	Z.age = (Z.age or 0.0) + dt -- since she is in the world
	if Z.state == "none" and Z.rest > 0 then Z.rest -= dt return end
	local x, y, z = nat(N.GET_ENTITY_COORDS, her, true)
	if type(x) ~= "number" then return end
	local d = dist(x, y, z, Z.at.x, Z.at.y, Z.at.z)
	if Z.state ~= "none" and d > Z.far then NPC.renzu_drop("she is far away") return end
	if Z.car and not there(Z.car) or Z.ped and not there(Z.ped) then NPC.renzu_drop("the game took him or his car") return end
	NPC.renzu_talk(Z, d, dt)
	renzu_radio(Z, d, dt)
	renzu_name(Z, d, dt)
	if Z.ped and d < 60.0 and CFG.renzu_native_voice ~= true then renzu_hush(Z, dt) end
	if Z.chase and Z.state ~= "stares" then Z.chase -= dt end -- runs from the moment she provoked him
	STEP[Z.state](Z, L, dt, d, her)
	if not Z.spot or not Z.car or not Z.ped or Z.state == "none" then return end
	-- she cannot get in, whatever she tries
	if d < 8.0 then
		if rz("PED::GET_VEHICLE_PED_IS_ENTERING", "h,b->h", her, false) == Z.car then nat(N.CLEAR_TASKS_SOFT, her, false, false) end
		if rz("PED::IS_PED_IN_VEHICLE", "h,h,b,b,b->b", her, Z.car, false, false, false) == true then
			nat(N.CLEAR_TASKS, her, false, false)
			nat(N.SET_COORDS, her, Z.at.x + 2.2, Z.at.y, Z.at.z + 0.3, false, false, false, 0.0)
			if LOGS then log_("Renzu: she was in his car, put out again") end
		end
	end
	local out = Z.state == "out" or Z.state == "stares" or Z.state == "fight" or Z.state == "back"
	if Z.state == "there" then
		renzu_settle(Z, dt, d)
		if not Z.loose and d < 120.0 and CFG.renzu_fights ~= false and not SLOW.paused and not her_dead(her) then
			local why = NPC.renzu_hit(Z, her, x, y, z, d, dt)
			if why then
				NPC.renzu_angry(Z, her, why)
				return
			end
		end
	end
	if not out and d < 8.0 and nat(SLOW.N_IN_VEHICLE, her, false) ~= true then renzu_trunk(Z, x, y, z, dt)
	else
		Z.counter = nil
		if Z.lid then
			Z.lid = nil
			require("ZED_Core/ZED_CustomPrompt").drop("renzu_trunk")
		end
	end
	if not out and Z.spot then renzu_lid_alone(Z, d, dt) end
	if Z.car and Z.spot then renzu_lid(Z, dt) end
	if Z.loose then return end
	Z.look -= dt
	if Z.look > 0 then return end
	Z.look = d < 40.0 and 0.25 or 1.0
	Z.again = (Z.again or 0) + 1
	if Z.again % 8 == 0 then NPC.renzu_plate(Z, L) end
	if Z.again % 8 == 0 then NPC.renzu_safe()
	else
		Props.hold(Z.car, true)
		if Z.state ~= "out" and Z.state ~= "back" then rz("VEHICLE::SET_VEHICLE_DOORS_LOCKED", "h,i32->", Z.car, 2) end
	end
	local thief = rz("PED::GET_PEDS_JACKER", "h->h", Z.ped)
	if there(thief) and not out then nat(N.CLEAR_TASKS_SOFT, thief, false, false) end
	if not out and not renzu_sits(Z) then rz(DeathSquad.N_SET_PED_INTO_VEH[1], DeathSquad.N_SET_PED_INTO_VEH[2], Z.ped, Z.car, -1) end
	local cx, cy, cz = nat(N.GET_ENTITY_COORDS, Z.car, true)
	if type(cx) == "number" and dist(cx, cy, cz, Z.spot.x, Z.spot.y, Z.spot.z) > 0.05 then
		nat(N.SET_COORDS, Z.car, Z.spot.x, Z.spot.y, Z.spot.z, false, false, false, 0.0)
		nat(N.SET_ENTITY_HEADING, Z.car, Z.at.h)
	end
end
Core.each_frame(NPC.renzu_tick)

-- HIS ICON ON THE MINIMAP AND THE MAP (wished by the owner, build .295): the owner's picture as a map icon of the game. Always there: on him, wherever he goes (build .296), and at his car while he
-- himself is not put there yet. Made like the icons of the officers (ZED_DeathSquad.luau): VISE's sprite_add and style_add, then a blip of the game, moved along with him.
-- WHERE THE GAME DRAWS IT: the parent style decides. BLIP_STYLE_PLAYER_MARKER (0x25ED0947) is on the big map and on the minimap, in the full size (VISE, docs/re-deep/blips-and-cash), but also
-- in the picture of the world (build .295, screenshot of the owner). blip_style_cop_persistent, the one of the officers, is small and not on the big map (build .296, screenshot of the owner).
-- As long as she has no drill he is the target of a mission (wished by the owner, build .304), made like the game's own missions make theirs: blip_style_objective with blip_modifier_radar_edge_always
-- (both in the scripts of its missions), so he stays at the edge of the minimap from anywhere. blip_modifier_long_range, theirs as well, takes the mark in the world off.
-- Once she has the drill it is the player marker. The game keeps that one on the edge of the minimap up to about 300 m (reported by the owner, build .305), so further away than renzu_blip_near it gets the
-- game's own blip_modifier_pause_map_only: then it is only on the big map (VISE, docs/re-deep/blips-and-cash, seen in the game). The mark in the world is taken off it with the game's own blip_modifier_medium_range: it sets only that mark to "none" (seen in the game by another mod).
local MARK = { t = 0.0, n = 0, lost = 0, parent = 0x25ED0947, no_world = 0x9048DBB1, image = "ZED_Images/renzu_blip.png",
	aim_parent = 0x1857A152, aim_edge = 0x32850803, aim_no_world = 0x707A120F, hidden = 0xB946AEF0, map_only = 0xB170E8AF, fresh = true, beat = 0.0, styles = {} } :: any
NPC.RENZU.mark = MARK
local function mark_there(): boolean -- the game gives numbers out again: it is ours only if it stands where it was put
	local ok, x, y = pcall(vise.native.call, "MAP::GET_BLIP_COORDS", "i32->v3", MARK.id)
	return ok and type(x) == "number" and math.abs(x - MARK.x) < 3.0 and math.abs(y - MARK.y) < 3.0
end
function NPC.renzu_mark_drop(): ()
	if not MARK.id then return end
	if mark_there() then
		-- hidden first and off the edge: the game may take a while to let go of it (ZED_DeathSquad.luau, blip_away)
		if MARK.aim then pcall(vise.native.call, "MAP::BLIP_REMOVE_MODIFIER", "i32,u32->b", MARK.id, MARK.aim_edge) end
		pcall(vise.native.call, "MAP::BLIP_ADD_MODIFIER", "i32,u32->b", MARK.id, MARK.hidden)
		DeathSquad.blip_away(MARK.id)
	end
	if LOGS then log_("Renzu: his map icon " .. MARK.id .. " is taken away" .. (if DeathSquad.going_blips[MARK.id] then ", the game still has to let go of it" else "")) end
	MARK.id, MARK.lost, MARK.dark = nil, 0, false
end
local function mark_style(aim: boolean): number?
	local size = math.clamp(tonumber(CFG.renzu_blip_size) or 1.0, 0.5, 2.0)
	if MARK.size ~= size then MARK.styles, MARK.size = {}, size end
	local kind = if aim then "zed_renzu_target" else "zed_renzu"
	local parent = if aim then MARK.aim_parent else MARK.parent
	if MARK.styles[kind] then return MARK.styles[kind] end
	local ok, sprite, why = pcall(function() return (vise :: any).gameui.map.sprite_add("zed_renzu", { image = MARK.image, frame = "none" }) end)
	if not ok or type(sprite) ~= "number" or sprite <= 0 then
		if LOGS then log_("Renzu: " .. MARK.image .. " cannot be a map icon (" .. tostring(if ok then why else sprite) .. ")") end
		return nil
	end
	local ok2, style, why2 = pcall(function() return (vise :: any).gameui.map.style_add(kind, { parent = parent, sprite = sprite, sprite_color = 0xFFFFFF, size = size }) end)
	if not ok2 or type(style) ~= "number" or style <= 0 then
		if LOGS then log_("Renzu: no map style with the picture (" .. tostring(if ok2 then why2 else style) .. ")") end
		return nil
	end
	MARK.styles[kind] = style
	if LOGS then log_(string.format("Renzu: %s is his map icon, like the game's style %08X, size %.2f", MARK.image, parent, size)) end
	return style
end
-- where he is; his place in the car while he is not there
local function mark_place(): (number, number, number)
	local Z = NPC.RENZU
	if there(Z.ped) then
		local x, y, z = nat(N.GET_ENTITY_COORDS, Z.ped, true)
		if type(x) == "number" and (x ~= 0 or y ~= 0) then return x, y, z end
	end
	return Z.at.x, Z.at.y, Z.at.z
end
local function mark_world(): () -- with every new icon, and when the setting was changed
	local want = CFG.renzu_blip_world == true
	if MARK.world == want then return end
	local ok, done = pcall(vise.native.call, if want then "MAP::BLIP_REMOVE_MODIFIER" else "MAP::BLIP_ADD_MODIFIER", "i32,u32->b", MARK.id, if MARK.aim then MARK.aim_no_world else MARK.no_world)
	MARK.world = want
	if LOGS then log_("Renzu: his icon in the world " .. (if want then "is on" else "is off") .. " (the game answers " .. tostring(done) .. (if ok then ")" else ", failed)")) end
end
local function mark_move(): ()
	local x, y, z = mark_place()
	if math.abs(x - MARK.x) + math.abs(y - MARK.y) + math.abs(z - MARK.z) < 0.05 then return end
	MARK.x, MARK.y, MARK.z = x, y, z
	rz(DeathSquad.N_SET_BLIP_COORDS[1], DeathSquad.N_SET_BLIP_COORDS[2], MARK.id, x, y, z)
end
-- not the target: on the minimap only while she is near him, never stuck to its edge; on the big map always
local function mark_near(): ()
	local far = tonumber(CFG.renzu_blip_near) or 40.0
	local only = false
	if far > 0 and not MARK.aim then
		local x, y, z = nat(N.GET_ENTITY_COORDS, player(), true)
		if type(x) ~= "number" then return end
		only = dist(x, y, z, MARK.x, MARK.y, MARK.z) > far + (if MARK.only then 0.0 else 5.0)
	end
	if MARK.only == only then return end
	MARK.only = only
	local ok, done = pcall(vise.native.call, if only then "MAP::BLIP_ADD_MODIFIER" else "MAP::BLIP_REMOVE_MODIFIER", "i32,u32->b", MARK.id, MARK.map_only)
	if LOGS then log_("Renzu: his icon is " .. (if only then "only on the big map, she is far from him" else "on the minimap too, she is near him") .. " (the game answers " .. tostring(ok and done) .. ")") end
end
-- may it be seen, and is he the target? No message yet = no icon: it comes with the second one, the one that says where he is (or that one still waits for a menu or a black screen to go).
local function mark_wanted(): (boolean, boolean)
	local KIT, card = require("ZED_Core/ZED_Shop").KIT, Hud.CARD
	if CFG.kit_required == false then return true, false end -- no drill to fetch, so he never writes
	local seen = CFG.renzu_blip_after_text == false or KIT.drill or (KIT.texted and (MARK.id ~= nil or not card.after and (card.t <= 0 or card.t < card.len)))
	return seen, CFG.renzu_blip_until_drill ~= false and not KIT.drill and not MARK.no_aim
end
-- it blinks when it appears: the game's own blip_modifier_hidden, on and off, like the red zone does
local function mark_dark(dark: boolean): ()
	if MARK.dark == dark then return end
	MARK.dark = dark
	pcall(vise.native.call, if dark then "MAP::BLIP_ADD_MODIFIER" else "MAP::BLIP_REMOVE_MODIFIER", "i32,u32->b", MARK.id, MARK.hidden)
end
local function mark_blink(dt: number): ()
	MARK.beat -= dt
	if MARK.beat > 0 then return end
	MARK.beat = math.clamp(tonumber(CFG.renzu_blip_blink_speed) or 0.35, 0.1, 2.0)
	if not Hud.visible() then return end -- a black screen: it waits
	MARK.blink -= MARK.beat
	mark_dark(MARK.blink > 0 and not MARK.dark)
	if MARK.blink > 0 then return end
	MARK.blink = nil
	if LOGS then log_("Renzu: his map icon has blinked, it stays on now") end
end
function NPC.renzu_mark(dt: number): ()
	MARK.t -= dt
	if MARK.id and MARK.blink and MARK.lost == 0 then mark_blink(dt) end
	local state = NPC.RENZU.state
	if MARK.id and MARK.lost == 0 and (state == "out" or state == "stares" or state == "fight" or state == "back") then mark_move() end -- on his feet: every frame
	if MARK.t > 0 then return end
	MARK.t = 1.0
	if not vise.native.available() then return end
	local seen, aim = mark_wanted()
	if CFG.renzu == false or CFG.renzu_blip == false or not seen then
		NPC.renzu_mark_drop()
		MARK.fresh = true -- it blinks when it comes
		return
	end
	if not player() then return end
	if MARK.id and MARK.aim ~= aim then NPC.renzu_mark_drop() end -- she has the drill now, or not any more: the other icon
	if MARK.id then
		if mark_there() then
			MARK.lost = 0
			mark_world()
			mark_move()
			mark_near()
			return
		end
		MARK.lost += 1
		if MARK.lost < 3 then return end -- while the game loads it may not answer
		if LOGS then log_("Renzu: the game took his map icon " .. MARK.id .. " away") end
		MARK.id, MARK.lost = nil, 0
	end
	if MARK.n >= 5 then return end -- five tries without one: not on this game or VISE
	local style = mark_style(aim)
	local x, y, z = mark_place()
	local ok, id = false, nil :: any
	if style then ok, id = pcall(vise.native.call, DeathSquad.N_BLIP_ADD_FOR_COORDS[1], DeathSquad.N_BLIP_ADD_FOR_COORDS[2], style, x, y, z) end
	if not ok or type(id) ~= "number" or id <= 0 then
		MARK.n += 1
		MARK.t = 5.0
		if LOGS then log_("Renzu: no map icon (try " .. MARK.n .. "): " .. tostring(id)) end
		if aim and MARK.n >= 3 then MARK.no_aim, MARK.n = true, 0 end -- three times not as a target: then the icon he always has
		return
	end
	MARK.id, MARK.n, MARK.x, MARK.y, MARK.z = id, 0, x, y, z
	DeathSquad.going_blips[id] = nil -- the game gives numbers out again
	MARK.aim, MARK.dark, MARK.only = aim, false, false
	MARK.world = true -- a new icon of this style has one
	mark_world()
	local edge: any = nil
	if aim then
		local _, done = pcall(vise.native.call, "MAP::BLIP_ADD_MODIFIER", "i32,u32->b", id, MARK.aim_edge)
		edge = done
	end
	mark_near()
	if MARK.fresh then
		local long = math.clamp(tonumber(CFG.renzu_blip_blink) or 6.0, 0.0, 60.0)
		MARK.fresh, MARK.beat, MARK.blink = false, 0.0, if long > 0 then long else nil
	end
	if MARK.key == nil then -- his name on the map
		local okk, key = pcall(function() return (vise :: any).gameui.text_key("Renzu") end)
		MARK.key = if okk and type(key) == "number" then key else 0
	end
	if MARK.key ~= 0 then pcall(vise.native.call, "MAP::_BLIP_SET_TEXT_BY_HASH", "i32,u32->", id, MARK.key) end
	if LOGS then log_("Renzu: map icon " .. id .. " is on" .. (if aim then ", a target until she has the drill (stays at the edge: " .. tostring(edge) .. ")" else "")) end
end
Core.each_frame(NPC.renzu_mark)

return NPC
