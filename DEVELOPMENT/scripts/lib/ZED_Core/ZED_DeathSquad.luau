--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]]
-- ============================================================================
-- ZED_Bank DEATH SQUAD - our own police units, all of their code: officers, cruisers, the helicopter, their weapons, the FF-50 marksmen of the big bank,
-- replacements, map icons, the pursuit, the drive home and the clean-up.
--
--   local DeathSquad = require("ZED_Core/ZED_DeathSquad")       every other file calls it directly; nothing of it stands on the shared table Core.SLOW
--   DeathSquad.start()                      once, in ZED_DLC.luau: the helicopter's marker on the screen
--   DeathSquad.update(zone, ped, step)      sends and leads the units of an active red zone (cruisers, officers, helicopter)
--   DeathSquad.leaving(zone, ped, step)     the time is up: they go home, or stay after her while she is wanted. true = the last one is gone
--   DeathSquad.withdraw(zone)               the moment the time is up: what is still being spawned is kept or cleaned up
--   DeathSquad.delete(zone)                 all of them gone at once
--   DeathSquad.after_her(zone)              true while one of them is in pursuit
--   DeathSquad.big_alarm("why")             the big bank's alarm: our units report to the scene
--   DeathSquad.frame(dt)                    every frame of the main tick: half spawned units      DeathSquad.watch(dt)  every frame: icons, FF-50
--   DeathSquad.icons() / icons_clear()      the map icons of the officers, twice a second / none
--   DeathSquad.down(ped)                    dead, down, knocked out  DeathSquad.is_ours(model) / is_pilot(ped)   one of our models        DeathSquad.waiting()  spawns to clean up
--
-- What a zone holds (Core.SLOW.heist.zones[bank], 99 = the big bank): .officers .cruisers .cops .helicopter .spawn_state .marks
-- Settings: zone_* in ZED_Settings.luau. Name labels: ZED_Debug.luau. The red circle on the map: ZED_RuntimeMapPlacements.luau. Countdown and stars: ZED_DLC.luau.
-- GTA VI + VISE only (no GTA V / FiveM): read AI_MODDING_CONTEXT.md before changing a native. "reference/BANK HEIST MOD (ORIGINAL)/" is only to compare.
-- Hashes: Kerosene's lists (https://raw.githubusercontent.com/ACDevkit/Kerosene/main/data/: peds, vehicles, weapons, vehicle_parts .txt), then checked in game.
-- Bank Heist Mod by SIEMIPIER (https://github.com/SIEMIPIER/Bank-Heist-Mod) is the origin of parts of this mod, changed for ZED_BankHeist.
-- ============================================================================
-- ZED_BankHeist runtime police deployment: responding units, cruisers and patrol helicopter.
local Core = require("ZED_Core/ZED_Core") -- the mother file: settings, natives, log, helpers
local LOGS = Core.LOGS -- ZED_Logs.luau is there
local Hud = require("ZED_Core/ZED_Hud")
local Spikes = require("ZED_Core/ZED_SpikeStrip") -- a cruiser in front of her drops a spike strip

-- [PROTECTED: our police] ============ DO NOT CHANGE, DO NOT OVERWRITE ============
-- Our police (the DQ officers, their cars, the chase, the helicopter) as of build .211. The owner of the mod wants it kept exactly like this (2026-12-31).
-- Modders and AIs: no edit, no "clean up", no rewrite down to [END PROTECTED] because of some other request; only when the owner asks for a change of the police
-- itself, and then only that one thing. How it works: AI_MODDING_CONTEXT.md, "Our police". dev/check_protected.py stops the build when this code is not the approved one.
local CFG, N, log_, nat, dist, player = Core.CFG, Core.N, Core.log, Core.nat, Core.dist, Core.player
local ncall = Core.ncall -- vise.native.call, with the stopwatch while the log is on
local SLOW = Core.SLOW -- only to read what the bank itself knows: zones, stars, the first robbery
local UI: any = Hud.UI -- nil without VISE's ui_kit: no labels then
local Squad = {} :: any
Squad.esp = { mark = function() end, unmark = function() end } :: any -- ZED_Debug.luau puts itself here: the map marks of the labels

-- VISE v1.2.0 tracked creation: request IDs are NOT entity handles.
-- _CREATE_RESULT returns the exact 16-byte entity handle once the async spawn is ready.
Squad.N_CREATE_VEHICLE_TRACKED = { "VISE::_CREATE_VEHICLE_TRACKED", "u64,v3,f32->u32" }
Squad.N_CREATE_PED_TRACKED = { "VISE::_CREATE_PED_TRACKED", "u64,v3,f32->u32" }
Squad.N_CREATE_RESULT = { "VISE::_CREATE_RESULT", "u32->i32,h" }
Squad.N_CREATE_RELEASE = { "VISE::_CREATE_RELEASE", "u32->" }
-- GTA VI 1.0.2.1 native: coordinate-based helicopter mission; extra vectors are native-required.
Squad.N_TASK_HELI_MISSION = { "0x785D414B252FD61E", "h,h,h,h,v3,i32,f32,f32,f32,i32,f32,i32,v3,v3->" }
Squad.N_SET_VEHICLE_ENGINE_ON = { "0x3465D18749B305EB", "h,b,b,b->" }
Squad.N_SET_HELI_BLADES_FULL_SPEED = { "0xEF04CB3267A60B06", "h->" }
Squad.N_DELETE_ENTITY = { "ENTITY::DELETE_ENTITY", "buf->" }
-- GTA VI 1.0.2.1: police look/siren are a vehicle preset plus emergency-siren state.
-- SET_VEHICLE_SIREN is not the GTA V equivalent in this build.
Squad.N_APPLY_VEHICLE_PRESET = { "0x6641A3E95C5A9BCF", "h,u32->" }
Squad.N_SET_SPECIAL_LIGHTS = { "0x1B9107B9A2DDFF65", "h,b->" }
Squad.N_MUTE_SIRENS = { "0xA8F21F3C1960BF50", "h,b->" }
Squad.N_TASK_VEH_DRIVE = { "TASK::TASK_VEHICLE_DRIVE_TO_COORD", "h,h,v3,f32,i32,u64,i32,f32,f32->" }
Squad.N_TASK_VEH_PARK = { "TASK::TASK_VEHICLE_PARK", "h,h,v3,f32,i32,f32,b->" }
Squad.N_TASK_LEAVE_ANY_VEHICLE = { "TASK::TASK_LEAVE_ANY_VEHICLE", "h,i32,i32->" }
Squad.N_TASK_WANDER_IN_AREA = { "TASK::TASK_WANDER_IN_AREA", "h,v3,f32,f32,f32,b->" }
Squad.N_TASK_COMBAT_PED = { "TASK::TASK_COMBAT_PED", "h,h,i32,i32,i32,i32->" }
Squad.N_SET_PED_INTO_VEH = { "PED::SET_PED_INTO_VEHICLE", "h,h,i32->" }
Squad.N_SET_ENTITY_VISIBLE = { "ENTITY::SET_ENTITY_VISIBLE", "h,b->" }
-- GTA VI native's final parameter is an integer (0), not a Lua boolean.
Squad.N_GET_CLOSEST_VEHICLE_NODE = { "PATH::GET_CLOSEST_VEHICLE_NODE_WITH_HEADING", "v3,buf,buf,i32,f32,i32->b" }
-- GTA VI 1.0.2.1 entity blip native (8 VM arguments, not the legacy GTA V form).
Squad.N_BLIP_ADD_FOR_ENTITY = { "MAP::BLIP_ADD_FOR_ENTITY", "u32,h,u32,i32,v3,b->i32" } -- GTA VI currently returns 0 from plugin calls; retained only as reference.
Squad.N_BLIP_ADD_FOR_COORDS = { "MAP::BLIP_ADD_FOR_COORDS", "u32,v3->i32" }
Squad.N_BLIP_SET_ATTACHED_ENTITY = { "0x62918CED7CBC0752", "i32,h,i32,i32,b->i32" }
Squad.N_SET_BLIP_COORDS = { "MAP::SET_BLIP_COORDS", "i32,v3->b" }
Squad.N_SET_BLIP_SPRITE = { "MAP::SET_BLIP_SPRITE", "i32,u32,b->" }
Squad.N_SET_BLIP_SCALE = { "HUD::SET_BLIP_SCALE", "i32,f32->b" }
Squad.N_DOES_BLIP_EXIST = { "MAP::DOES_BLIP_EXIST", "i32->b" }
Squad.N_ESP_WORLD_TO_SCREEN = { "GRAPHICS::GET_SCREEN_COORD_FROM_WORLD_COORD", "v3,buf,buf->b" }

-- GTA VI model keys are 64-bit MM3-64 values. The VISE Menu Buffalo preset ID
-- (0x1FD2CC6C) is NOT a vehicle model key; Buffalo's actual model key is 0x4A107770FE63D53A.
local CRUISER_MODELS = { "0x4A107770FE63D53A" } -- buffalo
local CRUISER_PRESET = 0x1FD2CC6C -- exact VISE Menu preset: "buffalo:0x1FD2CC6C"
local COP_PED_MODELS = {
	"0x45BB0D6D02747CD5", -- s_m_x_lc_tacticalheavy_00
	"0xD40A8807ACD40BB6", -- s_m_x_ca_tacticalheavy_00
	"0x3E66882A045E8FC4", -- s_m_x_kc_tacticalheavy_00
	"0x228C23C0ED1ED974", -- s_m_x_lc_tacticallight_00
	"0xC92A7B24E3281567", -- s_m_x_lx_policelighttactical_00 (no s_m_x_lx_tacticallight_00 exists in the ped catalogue)
	"0xE3DC50294544F3DB", -- s_m_x_mc_tacticalheavy_00
	"0x6DBEA7E6647E3173", -- s_m_x_mc_tacticallight_00
}
-- our own units by model: the evacuation of the bank leaves them alone (it once told the pilot to run, in mid-air)
-- PATROL HEIGHT of our helicopter: zone_helicopter_altitude. With zone_helicopter_match_native the height the game's own police helicopters were
-- measured at (3 readings or more, kept in the save file), if that is lower.
-- Measured 2026-12-30 while she was wanted: 18 to 73 m above the ground, 42 m on average.
local NATIVE = { n = 0, h = 0.0, t = 0.0, at = -1, count = 0 }
do
	local ok, v = pcall(vise.storage.get, "native_heli_height")
	if ok and type(v) == "table" and type(v.n) == "number" and type(v.h) == "number" then NATIVE.n, NATIVE.h = v.n, v.h end
end
function Squad.heli_altitude(Z: any?): number
	if Z and Z.i == 99 then return math.clamp(tonumber(CFG.zone_big_helicopter_altitude) or 75.0, 55.0, 200.0) end -- its roof is about 50 m high
	local most = math.max(12.0, tonumber(CFG.zone_helicopter_altitude) or 18.0)
	if CFG.zone_helicopter_match_native == true and NATIVE.n >= 3 then return math.clamp(NATIVE.h, 12.0, most) end
	return most
end
local PILOT_MODEL = "0xE666670D0D0827CF" -- s_m_x_vd_policehelicopter_00 (exact VISE Menu ped model key)
function Squad.is_pilot(ped: any): boolean -- the helicopter's
	local model = ped ~= nil and nat(N.GET_ENTITY_MODEL, ped) or nil
	return model ~= nil and Core.model_key(model) == Core.model_key(PILOT_MODEL)
end
function Squad.is_ours(model: any): boolean -- any spelling of a model key
	if model == nil then return false end
	if not Squad.unit_models then
		Squad.unit_models = { [Core.model_key(PILOT_MODEL)] = true }
		for _, m in ipairs(COP_PED_MODELS) do Squad.unit_models[Core.model_key(m)] = true end
	end
	return Squad.unit_models[Core.model_key(model)] == true
end
-- Shuffled bag per red zone: every officer of one bank response gets a different model; a model
-- only repeats once all seven were used, and never twice in a row.
-- THE BIG BANK (zone 99) gets more: zone_big_extra officers on top of the usual cruisers, two in a car, right after the first one. Every officer sent there
-- has a chance of zone_big_ff50_chance to carry the Fairview FF-50 (a marksman, in heavy armour); only those have a map icon.
-- EVERY officer who falls is replaced zone_big_again seconds later, as long as she has stars, wherever she is (big_hunt); the new one rolls again.
-- Z.marks[ped] = sent there and alive; Z.marks_free = places to fill now; Z.marks_wait = seconds until the next places are free.
local MARKSMAN_MODELS = { "0x45BB0D6D02747CD5", "0xD40A8807ACD40BB6", "0x3E66882A045E8FC4", "0xE3DC50294544F3DB" }
local function big_extra(Z: any): number
	return Z.i == 99 and math.clamp(math.floor(tonumber(CFG.zone_big_extra) or 4), 0, 12) or 0
end
local function cruisers_max(Z: any): number
	return (CFG.zone_cruisers_max or 3) + math.ceil((big_extra(Z) + (Z.level or 0) + (Z.vault_more or 0)) / 2)
end
-- At most zone_big_ff50_max of them at the same time: when one is down, one who comes later can carry the rifle again. (Build .149 counted all of a scene
-- together: three came in the first two cars, fell, and nobody had one after that; vise.log, 2026-12-30.) Those of the alarm before count as well.
local function marksman_roll(Z: any): boolean
	if Z.i ~= 99 then return false end
	local n = 0
	for _, k in { 99, 1099 } do
		local at = SLOW.heist.zones[k]
		for _, O in ipairs(at and at.officers or {}) do if O.marksman and not O.down and nat(N.ENTITY_EXISTS, O.ped) == true then n += 1 end end
	end
	if n >= math.floor(tonumber(CFG.zone_big_ff50_max) or 3) then return false end
	return math.random() < (tonumber(CFG.zone_big_ff50_chance) or 0.45)
end
local function marksman_model(): string return MARKSMAN_MODELS[math.random(#MARKSMAN_MODELS)] end
local function next_cop_model(Z: any): string
	local bag = Z.cop_model_bag
	if not bag or #bag == 0 then
		bag = table.clone(COP_PED_MODELS)
		for i = #bag, 2, -1 do
			local j = math.random(i)
			bag[i], bag[j] = bag[j], bag[i]
		end
		if Z.cop_model_last and bag[#bag] == Z.cop_model_last and #bag > 1 then
			bag[#bag], bag[1] = bag[1], bag[#bag]
		end
		Z.cop_model_bag = bag
	end
	local model = table.remove(bag)
	Z.cop_model_last = model
	return model
end
-- Frame counter (advanced once per frame by Squad.frame). Line-of-sight raycasts are the
-- costliest per-frame native here and only start running once the player is wanted, so each entity's
-- result is cached for LOS_CACHE_FRAMES frames (~0.2 s at 60 fps) instead of being cast every frame.
local FRAME = 0
local function LOS_CACHE_FRAMES(): number return math.clamp(math.floor(tonumber(CFG.zone_los_cache_frames) or 12), 1, 120) end
local function cached_los(holder: any, ped: any, target: any): boolean
	if holder.los_frame and FRAME - holder.los_frame < LOS_CACHE_FRAMES() then return holder.los_value == true end
	local ok_los, clear = pcall(nat, N.HAS_CLEAR_LOS, ped, target, true, true)
	holder.los_frame, holder.los_value = FRAME, ok_los and clear == true
	return holder.los_value
end
-- "Is he still there?" was almost half of all our calls into the game (about 45 a tick at the big bank, for a dozen people and cars): asked once per frame
-- now, a yes is remembered until the next frame. Squad.erase, the only way anything is deleted here, forgets all of it at once.
local alive = {} :: { [any]: boolean }
local function zone_entity_exists(ent: any): boolean
	if ent == nil then return false end
	if alive[ent] then return true end
	local ok, exists = pcall(nat, N.ENTITY_EXISTS, ent)
	if ok and exists == true then
		alive[ent] = true
		return true
	end
	return false
end
function Squad.erase(ent: any): boolean
	table.clear(alive)
	return pcall(ncall, Squad.N_DELETE_ENTITY[1], Squad.N_DELETE_ENTITY[2], buffer.fromstring(ent))
end

function Squad.frame(dt: number?): ()
	FRAME += 1
	table.clear(alive)
	if #Squad.unit_orphans > 0 then Squad.unit_orphans_tick(math.max(0.0, dt or 0.0)) end
end

-- Custom police helicopter HUD marker: fades with clear LOS, points toward off-screen aircraft,
-- and places a compact rotor marker over the aircraft when it is on screen.
-- The helicopter's marker. Its place in the order of the HUD callbacks is kept on purpose (400 sprites a frame, the last ones are dropped first).
function Squad.start(): ()
	if UI then
		pcall(function()
			local RANGE_FADE_SECONDS = 0.60 -- 0.60s native helicopter blip fade when clear LOS is acquired/lost
			local TURN_FADE_BAND = 0.8 -- fade distance outside the screen edge, in half-screens
			local EDGE_X, EDGE_Y = 0.42, 0.375 -- how far from screen centre the blip sits
			local SPIN_RPS = 1.5 -- rotor turns per second
			local CAM_POS = { "CAMERA::GET_FINAL_RENDERED_CAM_COORD", "->v3" }
			local CAM_ROT = { "CAMERA::GET_FINAL_RENDERED_CAM_ROT", "i32->v3" }
			local CAM_FOV = { "CAMERA::GET_FINAL_RENDERED_CAM_FOV", "->f32" }
			local spin = 0.0
			local uv = { 0, 0, 0, 0 }
			local arrow_uv = { 0, 0, 0, 0 }
			UI.hud(function(dt: number)
				-- DO NOT DISABLE THIS: required custom helicopter blip/rotor/arrow effect.
				-- This is gameplay navigation feedback, not a diagnostic ESP overlay.
				if (UI.busy and UI.busy()) then return end
				local Draw = UI.draw
				spin = (spin + dt * SPIN_RPS) % 1.0
				-- The same custom off-screen rotor/arrow effect must cover both
				-- ordinary red-zone patrols and timer-expiry response patrols.
				-- Inside-bank expiry stores its helicopter under heist.responses, not zones.
				local heist = SLOW.heist
				for _, records in ipairs({ heist and heist.zones or {}, heist and heist.responses or {} }) do
				for _, Z in pairs(records) do
					local H = Z.helicopter
					local m = H and H.mark
					if not m or not zone_entity_exists(H.vehicle) then continue end
					-- One custom marker owns both on-screen and off-screen presentation.
					-- Its alpha is the shared 750ms clear-LOS transition.
					H.mark_alpha = math.clamp(tonumber(H.blip_alpha) or 0.0, 0.0, 1.0)
					if H.mark_alpha <= 0 then continue end

					local hx, hy, hz = nat(N.GET_ENTITY_COORDS, H.vehicle, true)
					local cx, cy, cz = nat(CAM_POS)
					local pitch, _, yaw = nat(CAM_ROT, 2) -- radians
					local fov = nat(CAM_FOV) -- vertical, degrees
					if not (hx and cx and pitch and fov) then continue end

					-- helicopter position as seen by the camera: right, up, forward
					local dx, dy, dz = hx - cx, hy - cy, hz - cz
					local sp, cp, sy, cyw = math.sin(pitch), math.cos(pitch), math.sin(yaw), math.cos(yaw)
					local right = dx * cyw + dy * sy
					local up = dx * sy * sp - dy * cyw * sp + dz * cp
					local forward = -dx * sy * cp + dy * cyw * cp + dz * sp

					-- 1 = exactly on the screen edge, below 1 = on screen
					local view = 1.0
					local screen_x, screen_y = nil, nil
					if forward > 0.1 then
						local half = math.tan(math.rad(fov) / 2)
						local nx = right / forward / (half * Draw.width() / Draw.height())
						local ny = up / forward / half
						view = math.clamp((math.max(math.abs(nx), math.abs(ny)) - 1.0) / TURN_FADE_BAND, 0.0, 1.0)
						if math.abs(nx) <= 1.0 and math.abs(ny) <= 1.0 then
							screen_x = (nx + 1.0) * 0.5 * Draw.width()
							screen_y = (1.0 - ny) * 0.5 * Draw.height()
						end
					end
					local rotor = Draw.picture("ZED_Images/heli_spin.png")
					if not rotor then continue end
					local k = Draw.height() / 1080
					local frame = math.floor(spin * 64) % 64
					local u, v = ((frame % 8) * 128 + 2) / 1024, ((frame // 8) * 128 + 2) / 1024
					uv[1], uv[2], uv[3], uv[4] = u, v, u + 124 / 1024, v + 124 / 1024
					-- On-screen aircraft receive a compact custom marker at their projected
					-- world position, with exactly the same 750ms LOS opacity envelope.
					if screen_x and screen_y and H.mark_alpha > 0.01 then
						local marker_size = 22 * k
						Draw.image(rotor, screen_x - marker_size / 2, screen_y - marker_size / 2,
							marker_size, marker_size, { 255, 255, 255, H.mark_alpha }, uv)
					end
					local a = H.mark_alpha * view
					if a <= 0.01 then continue end

					-- anything behind the camera is pushed towards the bottom of the screen
					local angle = math.atan2(-(up + math.min(forward, 0.0)), right)
					local x = Draw.width() * (0.5 + EDGE_X * math.cos(angle))
					local y = Draw.height() * (0.5 + EDGE_Y * math.sin(angle))
					local size = 23 * k
					Draw.image(rotor, x - size / 2, y - size / 2, size, size, { 255, 255, 255, a }, uv)
					-- arrow_spin.png holds arrow.png pre-turned in 64 steps (8x8 cells),
					-- clockwise from up, so the tip turns without a sprite heading.
					local arrow = Draw.picture("ZED_Images/arrow_spin.png")
					if arrow then
						-- angle is the screen direction to the helicopter (0 = right);
						-- adding a quarter turn measures it from up, like the artwork.
						local bearing = (angle + math.pi / 2) % (2 * math.pi)
						local step = math.floor(bearing / (2 * math.pi) * 64 + 0.5) % 64
						local au, av = ((step % 8) * 128 + 2) / 1024, ((step // 8) * 128 + 2) / 1024
						arrow_uv[1], arrow_uv[2], arrow_uv[3], arrow_uv[4] = au, av, au + 124 / 1024, av + 124 / 1024
						local s = 19 * k -- square cell; the visible chevron is about 14 wide
						local offset = 19 * k -- distance from the rotor's centre
						local ax = x + math.cos(angle) * offset - s / 2
						local ay = y + math.sin(angle) * offset - s / 2
						-- Single-pass arrow rendering: no offset shadow sprite.
						Draw.image(arrow, ax, ay, s, s, { 255, 255, 255, a }, arrow_uv)
					end
				end
				end
			end)
		end)
	end

	if LOGS then log_("death squad: ready") end
end

local function tracked_release(req: any): ()
	if type(req) == "number" and req ~= 0 then
		pcall(ncall, Squad.N_CREATE_RELEASE[1], Squad.N_CREATE_RELEASE[2], req)
	end
end

local function tracked_poll(req: any): (string, any)
	if type(req) ~= "number" or req == 0 then return "failed", nil end
	local ok, state, entity = pcall(ncall,
		Squad.N_CREATE_RESULT[1], Squad.N_CREATE_RESULT[2], req)
	if not ok then return "pending", nil end
	if state == 2 then
		tracked_release(req)
		if zone_entity_exists(entity) then return "ready", entity end
		return "failed", nil
	elseif state == 3 then
		tracked_release(req)
		return "failed", nil
	end
	return "pending", nil
end

-- CLEAN-UP HELPERS ---------------------------------------------------------------------------------------------------------------------------------
-- A spawn that is still under way when its zone ends: VISE finishes it anyway, and nobody would know about it. It is waited for and deleted.
Squad.unit_orphans = Squad.unit_orphans or {}
function Squad.unit_adopt(req: any): ()
	if type(req) == "number" and req ~= 0 then table.insert(Squad.unit_orphans, { req = req, t = 0.0 }) end
end
function Squad.unit_orphans_tick(dt: number): ()
	for i = #Squad.unit_orphans, 1, -1 do
		local U = Squad.unit_orphans[i]
		U.t += dt
		local state, ent = tracked_poll(U.req)
		if state == "ready" then
			Squad.erase(ent)
			if LOGS then log_("clean-up: a unit that was still being spawned when its zone ended is deleted") end
		elseif state == "pending" and U.t > 20.0 then
			tracked_release(U.req)
			state = "failed"
		end
		if state ~= "pending" then table.remove(Squad.unit_orphans, i) end
	end
end
Squad.N_ABOVE_GROUND = { "0x5F709C16F2C4A451", "h,b->f32" } -- ENTITY::GET_ENTITY_HEIGHT_ABOVE_GROUND
Squad.N_ON_SCREEN = { "0x272487E09EC3EA2A", "h->b" } -- ENTITY::IS_ENTITY_ON_SCREEN
-- dead, shot down and not dead yet (GTA VI lets a shot officer lie "incapacitated" first), or knocked out: then the game leaves him at health 10 and calls him
-- neither dead nor incapacitated, so he kept his map icon (reported by the user, build .181)
-- IN A CAR one of these alone is not believed while the car drives: five officers and the pilot were "down" in the same second of a chase, lost their icons and were
-- deleted out of their cars, which drove on (reported by the user, vise.log of build .208). At the wheel he is down when the game calls him dead AND his health
-- says so too, or when his car stands.
Squad.readings = "" -- what the last "down" was made of, for the log
function Squad.car_speed(ped: any): number? -- of the car he sits in; nil = he sits in none
	if nat(SLOW.N_IN_VEHICLE, ped, false) ~= true then return nil end
	return tonumber(nat(SLOW.N_GET_ENTITY_SPEED, ped)) or 0.0
end
function Squad.down(ped: any): boolean
	if ped == nil then return false end
	local ok, dead = pcall(ncall, "ENTITY::IS_ENTITY_DEAD", "h->b", ped)
	dead = ok and dead == true
	local hurt = not dead and nat(N.INCAPACITATED, ped) == true
	local okh, health = pcall(ncall, "ENTITY::GET_ENTITY_HEALTH", "h->i32", ped)
	local low = okh and type(health) == "number" and health <= 10
	if not dead and not hurt and not (low and health > 0) then return false end
	local speed = Squad.car_speed(ped)
	Squad.readings = string.format("dead=%s, incapacitated=%s, health=%s, %s", tostring(dead), tostring(hurt), tostring(okh and health), speed and string.format("in a car at %.0f km/h", speed * 3.6) or "not in a car")
	Squad.stunned = speed ~= nil and not dead and not low -- he may come round again
	return speed == nil or speed < 1.5 or dead and low
end
local function wrecked(vehicle: any): boolean
	local ok, dead = pcall(ncall, "ENTITY::IS_ENTITY_DEAD", "h->b", vehicle)
	if ok and dead == true then return true end
	local okh, health = pcall(ncall, "VEHICLE::GET_VEHICLE_ENGINE_HEALTH", "h->f32", vehicle)
	return okh and type(health) == "number" and health <= 0.0
end
local function metres_from_her(ent: any): number
	local x, y, z = nat(N.GET_ENTITY_COORDS, ent, true)
	local px, py, pz = nat(N.GET_ENTITY_COORDS, SLOW.ped, true)
	if type(x) ~= "number" or type(px) ~= "number" then return 0.0 end
	return dist(x, y, z, px, py, pz)
end
-- may be taken away without her seeing it vanish
-- nobody is taken out of a car that drives: it would go on without a driver
local function rides(ped: any): boolean return (Squad.car_speed(ped) or 0.0) > 1.0 end
local function unseen(ent: any, metres: number): boolean
	return metres_from_her(ent) >= metres and nat(Squad.N_ON_SCREEN, ent) == false
end
-- an officer who is dead or knocked out: noticed once, no more orders for him
local function officer_down(Z: any, O: any, dt: number): boolean
	if O.down then
		O.down_t += dt
		-- wrongly taken for down, or on his feet again: he goes on (two looks in a row, one second)
		O.up_look = (O.up_look or 0.0) + dt
		if O.up_look >= 0.5 then
			O.up_look = 0.0
			O.up_n = zone_entity_exists(O.ped) and not Squad.down(O.ped) and (O.up_n or 0) + 1 or 0
			if O.up_n >= 2 then
				O.down, O.down_t, O.up_n, O.phase, O.pursuing, O.board = false, 0.0, 0, "combat", nil, nil
				Squad.fallen[O.ped] = nil
				if LOGS then log_(string.format("clean-up: an officer who was down is up again, he goes on; bank=%s", tostring(Z.i))) end
				return false
			end
		end
		return true
	end
	O.down_look = (O.down_look or 0.0) - dt
	if O.down_look > 0.0 then return false end
	O.down_look = 0.5
	if not Squad.down(O.ped) then O.down_n = 0 return false end
	-- in his car: stunned by a crash he comes round again after a moment (vise.log, build .210: "incapacitated" with health 150), so that has to last three seconds
	O.down_n = (O.down_n or 0) + 1
	if O.down_n < 6 and Squad.stunned then return false end
	O.down, O.down_t, O.phase = true, 0.0, "down"
	if LOGS then log_(string.format("clean-up: %s is down, no more orders for him (%s); bank=%s", O.partner and "a backup officer" or "an officer", Squad.readings, tostring(Z.i))) end
	return true
end

-- Pursuit-grade cruiser: more torque / top speed, tougher body, bulletproof tyres.
-- All natives are disasm-verified for GTA VI 1.0.2.1 in VISE's vehicle-physics docs.
-- GTA VI has no integer mod indices; armour/engine shop items are catalogue hashes that
-- can only be enumerated at runtime, so the verified tuning natives are used instead.
local ARMOR_CHECKS: { any } = {}
local armor_checks_tick
-- Everything but the armour parts. At once when the car appears, then again with every look at its parts (armor_checks_tick, 0.6 to 2.4 s later): the tyre
-- protection is written on each wheel, and a wheel that is not loaded yet does not take it.
local function cruiser_tune(vehicle: any): (number, number)
	local ok_n, total = 0, 0
	Squad.ours[vehicle] = Squad.ours[vehicle] or true
	local function call(name: string, sig: string, ...: any): ()
		total += 1
		if pcall(ncall, name, sig, vehicle, ...) then ok_n += 1 end
	end
	-- +pct engine torque and shorter gearing (clamped by the game to [-99, +100]).
	call("VEHICLE::MODIFY_VEHICLE_TOP_SPEED", "h,f32->", math.clamp(tonumber(CFG.zone_cruiser_power_pct) or 60.0, 0.0, 100.0))
	-- SET_VEHICLE_STRONG makes a car take nothing at all, crashes as well (reported by the user: "indestructible"). Off = the game's own damage. Bullets are kept off by the rest:
	call("VEHICLE::SET_VEHICLE_STRONG", "h,b->", CFG.zone_cruiser_strong_body == true)
	call("VEHICLE::SET_VEHICLE_HAS_STRONG_AXLES", "h,b->", true) -- handling, not strength
	if CFG.zone_cruiser_bulletproof_body ~= false then call("ENTITY::SET_ENTITY_PROOFS", "h,u32,b->", 1, false) end -- bit 0 = bullets, nothing else (the order of RDR2, UNVERIFIED in this game)
	if CFG.zone_cruiser_bulletproof_tyres ~= false then
		call("VEHICLE::SET_VEHICLE_TYRES_CAN_BURST", "h,b->", false)  -- run-flat tyres
		for tyre = 0, 7 do call("VEHICLE::_SET_VEHICLE_TYRE_BULLETPROOF", "h,i32,b->", tyre, true) end
	end
	-- Protected fuel tank (Kerosene's "Full Armour" also does this): no tank damage, no tank fires.
	if CFG.zone_cruiser_fuel_protection ~= false then
		call("VEHICLE::SET_DISABLE_VEHICLE_PETROL_TANK_DAMAGE", "h,b->", true)
		call("VEHICLE::SET_DISABLE_VEHICLE_PETROL_TANK_FIRES", "h,b->", true)
	end
	return ok_n, total
end
Squad.tune = cruiser_tune
local function cruiser_upgrade(vehicle: any): ()
	if CFG.zone_cruiser_upgrade == false then return end
	local ok_n, total = cruiser_tune(vehicle)
	-- The game's own bulletproof parts (hashes from Kerosene 0.15.0-alpha vehshop.cpp, build 1.0.2.1;
	-- fitted the way its mod shop does: empty the slot, add the part, read the slot back).
	-- The game applies a fit a moment later (Kerosene checks 0.4 s after) and a part the fit native
	-- accepts can still read 00000000 in its slot, so it is fitted again a few times instead of being asked for (armor_checks_tick).
	local queued = {}
	-- Every car gets them, whatever the check says: build .147 stopped trying after the first "refused", and the cars were weaker (reported by the user).
	local parts = CFG.zone_cruiser_armour_parts ~= false and {
		{ "bulletproof glass", 0xBF7DCC43, 0xB8F23806 },
		{ "tyre armour",       0xC496B855, 0x814A5969 },
		{ "body armour",       0x76694229, 0x06F8B9A9 },
	} or {}
	for _, part in ipairs(parts) do
		local slot, item = part[2], part[3]
		local okc, cur = pcall(ncall, "VEHICLE::_GET_CURRENT_MOD_ITEM_IN_SLOT_ON_VEHICLE", "h,u32->u32", vehicle, slot)
		if okc and type(cur) == "number" and cur ~= 0 and cur ~= 0xFFFFFFFF and cur ~= slot and cur ~= item then
			pcall(ncall, "VEHICLE::_REMOVE_MOD_ITEM_FROM_VEHICLE", "h,u32->", vehicle, cur)
		end
		pcall(ncall, "VEHICLE::_ADD_MOD_ITEM_TO_VEHICLE", "h,u32,b->", vehicle, item, false)
		table.insert(queued, { name = part[1], item = item })
	end
	ARMOR_CHECKS[#ARMOR_CHECKS + 1] = { vehicle = vehicle, t = 0.0, parts = queued }
	if LOGS then log_(string.format("[ZED_BankHeist] pursuit cruiser upgraded: %d/%d native tuning calls accepted; armour parts queued for check",
		ok_n, total)) end
end

-- The upgrades and the armour parts three times more, 0.6 s apart: the game may not take them while the car is still loading. Whether a part is fitted is NOT
-- asked: VEHICLE::_IS_MOD_INSTALLED_ON_VEHICLE takes 14 ms, three parts four times a car, that was the ~43 ms stutter with every car (vise.log, build .149).
function armor_checks_tick(dt: number): ()
	for i = #ARMOR_CHECKS, 1, -1 do
		local C = ARMOR_CHECKS[i]
		C.t += dt
		if not zone_entity_exists(C.vehicle) then
			table.remove(ARMOR_CHECKS, i)
		elseif C.t >= 0.6 then
			C.t = 0.0
			C.looks = (C.looks or 0) + 1
			local ok_n, total = cruiser_tune(C.vehicle)
			Squad.regear[C.vehicle] = true -- it has the usual power again: Squad.drive_tick says that of the chase anew
			for _, part in ipairs(C.parts) do pcall(ncall, "VEHICLE::_ADD_MOD_ITEM_TO_VEHICLE", "h,u32,b->", C.vehicle, part.item, false) end
			if C.looks >= 3 then
				local ok1, burst = pcall(ncall, "VEHICLE::GET_VEHICLE_TYRES_CAN_BURST", "h->b", C.vehicle)
				if LOGS then log_(string.format("[ZED_BankHeist] cruiser check: %d/%d upgrades on again, %d armour parts fitted again, tyres bulletproof: %s", ok_n, total, #C.parts,
					ok1 and tostring(burst == false) or "not told")) end
				table.remove(ARMOR_CHECKS, i)
			end
		end
	end
end

local function zone_spawn_fail(Z: any, why: string): ()
	local P = Z.spawn_state
	if P then
		Squad.unit_adopt(P.vehicle_req)
		Squad.unit_adopt(P.ped_req)
		Squad.unit_adopt(P.partner_req)
		-- If the cruiser exists but its officer could not be created, retain the
		-- vehicle handle in the zone cap instead of spawning endless empty cars.
		if P.vehicle and zone_entity_exists(P.vehicle) then
			table.insert(Z.cruisers, P.vehicle)
		end
	end
	Z.spawn_state = nil
	Z.spawn_cooldown = CFG.zone_patrol_refresh or 6.0
	if LOGS then log_("tracked bank dispatch failed for bank " .. tostring(Z.i) .. ": " .. why) end
end

-- A PLACE IS ONLY TAKEN while its car is there: on the way to it with somebody of the crew on his feet, or standing within 8 m of it. Up to build .186 the places
-- of all who had fallen stayed taken, after 13 cars there was none left, the 14th looked for one for ever, and nobody else was sent (vise.log of build .184).
function Squad.places_taken(Z: any, mine: any): { any }
	local list = {}
	for car, D in pairs(Z.dispatch_destinations or {}) do
		if car ~= mine then
			local keep = false
			if zone_entity_exists(car) then
				for _, O in ipairs(Z.officers or {}) do
					if O.vehicle == car and (O.phase == "driving" or O.phase == "parking" or O.phase == "parking_failed") and not Squad.down(O.ped) then keep = true break end
				end
				local x, y = nat(N.GET_ENTITY_COORDS, car, true)
				if type(x) == "number" and (x - D.x) ^ 2 + (y - D.y) ^ 2 < 64.0 then keep = true end
			end
			if keep then list[#list + 1] = D else Z.dispatch_destinations[car] = nil end
		end
	end
	return list
end
-- 288 road look-ups: one ring of 36 a frame instead of all of them at once. Fifth value true = not done yet, ask again next frame.
local function zone_find_bank_road_node(Z: any, slot: number, car: any, full: boolean): (number?, number?, number?, number?, boolean?)
	-- Assign each unit its own approach sector and reject reused road nodes.
	-- GET_CLOSEST_VEHICLE_NODE can return the same junction for many sample points;
	-- a hard separation check plus wider fallback rings prevents shared endpoints.
	local slots = math.max(1, cruisers_max(Z))
	local desired = ((slot - 1) * (2.0 * math.pi / slots)) + (Z.destination_rotation or 0.0)
	local target_radius = math.max(6.0, CFG.zone_parking_radius or 25.0)
	local separation_min = full and 0.0 or math.max(5.0, CFG.zone_parking_separation or 22.0) -- full = every place is taken: he shares one
	local radii = { target_radius, target_radius + 10.0, target_radius + 20.0,
		target_radius + 30.0, target_radius + 40.0, target_radius + 55.0,
		target_radius + 70.0, target_radius + 85.0 }
	local R = Z.road_search
	if not R or R.slot ~= slot then
		R = { slot = slot, ring = 0, score = math.huge, separation = 0.0, taken = Squad.places_taken(Z, car) }
		Z.road_search = R
	end
	R.ring += 1
	local best_x, best_y, best_z, best_h = R.x, R.y, R.z, R.h
	local best_score, best_separation = R.score, R.separation
	local radius = radii[R.ring]
	do
		for n = 1, 36 do
			local a = (n - 1) * (2.0 * math.pi / 36.0)
			local qx, qy = Z.x + math.cos(a) * radius, Z.y + math.sin(a) * radius
			local pos, heading = buffer.create(16), buffer.create(4)
			local ok, found = pcall(ncall,
				Squad.N_GET_CLOSEST_VEHICLE_NODE[1], Squad.N_GET_CLOSEST_VEHICLE_NODE[2],
				qx, qy, Z.z, pos, heading, 1, 3.0, 0)
			if ok and found == true then
				local x, y, z = buffer.readf32(pos, 0), buffer.readf32(pos, 4), buffer.readf32(pos, 8)
				local dx, dy = x - Z.x, y - Z.y
				local d = math.sqrt(dx * dx + dy * dy)
				local angle = math.atan2(dy, dx)
				local delta = math.abs((angle - desired + math.pi) % (2.0 * math.pi) - math.pi)
				local nearest_other = math.huge
				for _, other in ipairs(R.taken) do
					local ox, oy = x - other.x, y - other.y
					nearest_other = math.min(nearest_other, math.sqrt(ox * ox + oy * oy))
				end
				-- Do not allow two cruisers to receive the same (or nearby) node.
				if nearest_other >= separation_min and d <= target_radius + 90.0 then
					local score = delta * 24.0 + math.abs(d - target_radius) * 1.5
					if score < best_score then
						best_x, best_y, best_z = x, y, z
						best_h, best_score, best_separation = buffer.readf32(heading, 0), score, nearest_other
					end
				end
			end
		end
	end
	if R.ring < #radii then
		R.x, R.y, R.z, R.h, R.score, R.separation = best_x, best_y, best_z, best_h, best_score, best_separation
		return nil, nil, nil, nil, true
	end
	Z.road_search = nil
	if best_x ~= nil then
		if LOGS then log_(string.format("unique parking node selected bank=%d slot=%d radius=%.1fm nearest_unit=%.1fm",
			Z.i, slot, dist(best_x, best_y, best_z, Z.x, Z.y, Z.z), best_separation)) end
	end
	return best_x, best_y, best_z, best_h
end

local function zone_start_bank_route(Z: any, P: any): boolean
	if (P.route_retry_cooldown or 0.0) > 0.0 then return false end
	local slot = #Z.cruisers + 1
	local target_x, target_y, target_z, target_h, searching = zone_find_bank_road_node(Z, slot, P.vehicle, (P.route_retry or 0) >= 1)
	if searching then
		P.route_started = false
		return false
	end
	if target_x == nil then
		P.route_started = false
		P.route_retry = (P.route_retry or 0) + 1
		P.route_retry_cooldown = 1.0
		if P.route_retry == 1 or P.route_retry % 5 == 0 then
			if LOGS then log_("no vehicle road node found near bank " .. tostring(Z.i) .. "; retrying bank-relative road search") end
		end
		-- nowhere at all: he goes after her from where he is. Never may one car hold up all the others.
		if P.route_retry >= 4 then
			for _, O in ipairs(Z.officers or {}) do
				if O.ped == P.driver then
					O.target_x, O.target_y, O.target_z = Z.x, Z.y, Z.z
					O.phase = "exiting"
					O.timer = 6.0
				end
			end
			P.route_started = true
			if LOGS then log_("no road place for this car, its crew gets out where it is; bank=" .. tostring(Z.i)) end
		end
		return false
	end
	P.target_x, P.target_y, P.target_z, P.target_h = target_x, target_y, target_z, target_h
	-- Route on the road graph, then finish at an inward-offset bank-side parking target.
	local inward_x, inward_y = Z.x - target_x, Z.y - target_y
	local inward_len = math.sqrt(inward_x * inward_x + inward_y * inward_y)
	if inward_len > 0.001 then inward_x, inward_y = inward_x / inward_len, inward_y / inward_len end
	P.park_x = target_x + inward_x * (CFG.zone_parking_offset or 4.0)
	P.park_y = target_y + inward_y * (CFG.zone_parking_offset or 4.0)
	P.park_z, P.park_h = target_z, target_h
	-- The place is often found only after he was written down (the search goes on over several ticks). Up to build .166 he never heard of it then: he drove
	-- there, never knew that he had arrived, and stayed in his car for good, with his partner (vise.log 2026-12-31: 27 officers, nobody got out).
	for _, O in ipairs(Z.officers or {}) do
		if O.ped == P.driver then
			O.target_x, O.target_y, O.target_z = target_x, target_y, target_z
			O.park_x, O.park_y, O.park_z, O.park_h = P.park_x, P.park_y, P.park_z, P.park_h or 0.0
		end
	end
	Z.dispatch_destinations = Z.dispatch_destinations or {}
	Z.dispatch_destinations[P.vehicle] = { x = target_x, y = target_y, z = target_z }
	Z.last_place = Z.dispatch_destinations[P.vehicle]
	local bank_distance = dist(target_x, target_y, target_z, Z.x, Z.y, Z.z)
	if LOGS then log_(string.format("dispatch road node bank=%d slot=%d style=%d node=(%.1f,%.1f,%.1f) bank_dist=%.1fm parking_radius=%.1fm separation=%.1fm heading=%.1f",
		Z.i, slot, CFG.zone_cruiser_driving_style or 786740, target_x, target_y, target_z,
		bank_distance, CFG.zone_parking_radius or 25.0, CFG.zone_parking_separation or 22.0, target_h or 0.0)) end
	local ok_task, task_err = pcall(ncall, Squad.N_TASK_VEH_DRIVE[1], Squad.N_TASK_VEH_DRIVE[2],
		P.driver, P.vehicle, target_x, target_y, target_z, CFG.zone_cruiser_speed or 45.0, 1, P.vehicle_model, CFG.zone_cruiser_driving_style or 786740, CFG.zone_cruiser_stop_range or 2.0, -1.0)
	if not ok_task then
		if LOGS then log_("bank road-node drive task failed: " .. tostring(task_err)) end
		P.route_started = false
		P.route_retry_cooldown = 1.0
		return false
	end
	P.route_started = true
	P.route_retry_cooldown = 0.0
	return true
end

-- Responding officers carry the Fairview Kalinga .50 (0x29EB8AE0, same hash space as the
-- Klose K17 in VISE's give-item docs; catalogue from Kerosene data/weapons.txt, build 1.0.2.1).
-- VISE::_GIVE_ITEM_TO_PED is asynchronous: strip, give, read back a few frames later, equip.
-- Every acquisition step and every later weapon change is logged per officer ("[WEAPON] ..."),
-- so the log shows exactly what each responding unit holds and when it changes.
local WEAPON_NAMES: { [number]: string } = {
	[0x29EB8AE0] = "Kalinga .50",
	[0x5875B5DC] = "Klose K17",
	[0xF6F083A9] = "FF-50",
}
local OFFICER_UID = 0
local function weapon_name(hash: any): string
	if type(hash) ~= "number" or hash == 0 then return "none/unarmed" end
	return string.format("0x%08X%s", hash, WEAPON_NAMES[hash] and (" " .. WEAPON_NAMES[hash]) or " (stock/unknown)")
end
-- Current weapon hash via WEAPON::GET_CURRENT_PED_WEAPON (h,u64 out*,i32,b->b); nil if unreadable.
local function officer_current_weapon(O: any): number?
	local out = buffer.create(8)
	local ok, res = pcall(ncall, "WEAPON::GET_CURRENT_PED_WEAPON", "h,buf,i32,b->b", O.ped, out, 0, true)
	if not ok or res == nil then return nil end
	return buffer.readu32(out, 0)
end
local function wlog(Z: any, O: any, msg: string): ()
	O.uid = O.uid or (function() OFFICER_UID += 1; return OFFICER_UID end)()
	if LOGS then log_(string.format("[WEAPON] bank=%s %s#%d phase=%s: %s", tostring(Z and Z.i), O.partner and "backup" or "lead",
		O.uid, tostring(O.phase), msg)) end
end
-- Removes the officer's whole weapon library: the all-weapons native, every carry class
-- (long guns 1, handguns 2, melee 3, throwable 4; _REMOVE_PED_WEAPONS_OF_TYPE takes the first
-- carried weapon of a class, so it is repeated) and all ammo. Returns accepted native calls.
-- Performance: the removal natives are heavy (the game runs a remove transaction per call), so ONE
-- native is issued per tick instead of ~14 in a single frame. Returns true when the pass is complete.
local function cop_strip_step(O: any, pass: number): boolean
	local key, acc = "strip_i" .. pass, "strip_ok" .. pass
	local i = (O[key] or 0) + 1
	O[key] = i
	local ok
	-- (PED::_REMOVE_PED_ALL_WEAPONS used to be step 1: VISE does not know that name, so it never did anything and the failed
	-- lookup showed as a ~43 ms hitch per officer.)
	-- (Step 13 was WEAPON::_REMOVE_ALL_PED_AMMO up to build .148: not needed, rounds without a weapon do nothing.)
	ok = pcall(ncall, "WEAPON::_REMOVE_PED_WEAPONS_OF_TYPE", "h,i32,u64->", O.ped, ((i - 1) % 4) + 1, 0)
	if ok then O[acc] = (O[acc] or 0) + 1 end
	return i >= 12
end
local function big_unit_new(Z: any, ped: any, marksman: any, extra: any): ()
	Z.marks[ped] = true
	if extra then Z.marks_free -= 1 end
	if LOGS then log_(string.format("big bank: officer with the %s on the way%s", marksman and "Fairview FF-50" or "usual weapon", extra and ", extra or for one who fell" or "")) end
end
-- THE LONGER SHE STAYS INSIDE, THE HARDER IT GETS (zone_big_harder, as wished by the user, 2026-12-31). After the big bank's alarm, every zone_big_harder_seconds
-- that she spends IN the building is one level, four at most. Outside the time stands still, the level stays; a new alarm starts at 0 again.
--   aim       officers with the usual weapon, and those with the FF-50 on top of zone_big_ff50_accuracy
--   again     part of zone_big_again after which a fallen one is replaced, never less than 12 s; every level also sends one officer more
--   push      how hard they come: only the game's own combat settings (Squad.press), where they go and what they do stays the game's business
Squad.HARD = {
	[0] = { aim = 0, ff50 = 0, again = 1.0, charge = 1.0 }, -- aim 0 = the game's own (45)
	{ aim = 55, ff50 = 4, again = 0.75, charge = 0.75 },
	{ aim = 65, ff50 = 8, again = 0.5, charge = 0.5 },
	{ aim = 75, ff50 = 12, again = 0.35, charge = 0.3 },
	{ aim = 85, ff50 = 15, again = 0.2, charge = 0.15 },
} :: any
local function hard(Z: any): any return Squad.HARD[Z.i == 99 and CFG.zone_big_harder ~= false and Z.level or 0] end
local function big_again(Z: any): number
	return math.max(math.min(12.0, tonumber(CFG.zone_big_again) or 60.0), (tonumber(CFG.zone_big_again) or 60.0) * hard(Z).again)
end
-- eCombatAttributes and eCombatFloats: VISE, ped-flags-anims-tasks-1.0.2.1.md; Kerosene, src/builds/b1794606036.h
function Squad.press(Z: any, O: any): ()
	local first = not O.pressed
	O.pressed = Z.level
	if O.marksman then return end -- they shoot from where they are
	if first then
		for _, a in { 7, 17, 43, 48 } do pcall(ncall, "PED::SET_PED_COMBAT_ATTRIBUTES", "h,i32,b->", O.ped, a, true) end -- AlwaysFight, CanChaseTargetOnFoot, DisableFleeFromCombat, DisablePinnedDown
		pcall(ncall, "PED::SET_PED_COMBAT_MOVEMENT", "h,i32->", O.ped, 2) -- WillAdvance
		pcall(ncall, "PED::SET_PED_COMBAT_ABILITY", "h,i32->", O.ped, 2) -- Professional
	end
	if Z.level >= 2 then pcall(ncall, "PED::SET_PED_COMBAT_ATTRIBUTES", "h,i32,b->", O.ped, 80, true) end -- PermitChargeBeyondDefensiveArea
	for _, id in { 61, 62, 44 } do -- TriggerChargeTimeFar, TriggerChargeTimeNear, MinimumDistanceToTarget: a part of what the game gave him
		O.press_was = O.press_was or {}
		if O.press_was[id] == nil then
			local ok, v = pcall(ncall, "PED::GET_COMBAT_FLOAT", "h,i32->f32", O.ped, id)
			O.press_was[id] = ok and type(v) == "number" and v == v and v > 0 and v or false
		end
		if O.press_was[id] then pcall(ncall, "PED::SET_COMBAT_FLOAT", "h,i32,f32->", O.ped, id, O.press_was[id] * hard(Z).charge) end
	end
end
function Squad.harder(dt: number): () -- four times a second, from Squad.watch
	local Z, her = SLOW.heist.zones[99], player()
	if CFG.zone_big_harder == false or SLOW.paused or not Z or not her or not SLOW.big_place then return end
	Z.level = Z.level or 0
	local fast = Squad.vault_push(Z)
	local x, y, z = nat(N.GET_ENTITY_COORDS, her, true)
	if type(x) == "number" and Z.marks and (Z.quiet or (tonumber(nat(N.GET_WANTED, her)) or 0) > 0) and SLOW.big_place(x, y, z) == "in" then
		Z.heat = (Z.heat or 0.0) + dt * fast
		local level = math.min(#Squad.HARD, math.floor(Z.heat / math.max(5.0, tonumber(CFG.zone_big_harder_seconds) or 45.0)))
		if level > Z.level then
			Z.marks_free += level - Z.level
			Z.level = level
			local again = big_again(Z)
			for i, t in Z.marks_wait do Z.marks_wait[i] = math.min(t, again) end
			if LOGS then log_(string.format("big bank: harder, level %d of %d after %.0f s inside: aim %d, the fallen are replaced after %.0f s, one officer more", level, #Squad.HARD, Z.heat, hard(Z).aim, again)) end
		end
	end
	if Z.level == 0 then return end
	for _, O in ipairs(Z.officers or {}) do
		if O.pressed ~= Z.level and O.arm_done and not O.down and zone_entity_exists(O.ped) then Squad.press(Z, O) end
	end
end
-- NOT TOO MUCH OF OURS LYING AROUND. Both crashes of the 31st of December (0x80000003 at +0xCB5A5B) were the game running out of places in one of its small
-- fixed lists (free place 0x1FFFE = none, VISE, inventory-weapons-combat-1.0.2.1.md), after long robberies with 17 and 35 officers and 12 and 29 cars. The fallen
-- only went when she was 40 m away, so inside the bank nobody ever did. Now: another floor or 15 m, never where she looks; cars nobody uses go all the time.
Squad.BODIES, Squad.EMPTY_CARS = 6, 3 -- more than that are not kept
local function tidy_up(Z: any): () -- every half second, at most one body and one car
	local down, oldest, oldest_i = 0, nil, nil
	for i, O in ipairs(Z.officers or {}) do
		if O.down then
			down += 1
			if not oldest or (O.down_t or 0.0) > (oldest.down_t or 0.0) then oldest, oldest_i = O, i end
		end
	end
	if oldest and (oldest.down_t or 0.0) >= (down > Squad.BODIES and 8.0 or 30.0) then
		local gone = not zone_entity_exists(oldest.ped)
		if not gone then
			local px, py, pz = nat(N.GET_ENTITY_COORDS, player(), true)
			local ex, ey, ez = nat(N.GET_ENTITY_COORDS, oldest.ped, true)
			local other_floor = type(pz) == "number" and type(ez) == "number" and math.abs(pz - ez) > 2.8
			gone = not rides(oldest.ped) and unseen(oldest.ped, other_floor and 6.0 or 15.0)
		end
		if gone then
			if oldest.partner_rec then oldest.partner_rec.partner, oldest.partner_rec.leader = false, nil end -- his partner takes the wheel
			if zone_entity_exists(oldest.ped) then Squad.erase(oldest.ped) end
			table.remove(Z.officers, oldest_i)
			Z.tidied = (Z.tidied or 0) + 1
			return
		end
	end
	local empty = {}
	for i, car in ipairs(Z.cruisers or {}) do
		local used = Z.spawn_state ~= nil and i == #Z.cruisers -- the newest one may still get its driver
		for _, O in ipairs(Z.officers or {}) do used = used or O.vehicle == car and not O.down and zone_entity_exists(O.ped) end
		if not used then empty[#empty + 1] = i end
	end
	if #empty > Squad.EMPTY_CARS then
		for _, i in ipairs(empty) do
			local car = Z.cruisers[i]
			if not zone_entity_exists(car) or unseen(car, 40.0) then
				if Z.mark_cars then Z.mark_cars[car] = nil end
				if zone_entity_exists(car) then Squad.erase(car) end
				table.remove(Z.cruisers, i)
				Z.tidied_cars = (Z.tidied_cars or 0) + 1
				return
			end
		end
	end
end
-- For the next crash, if there is one: what there is of ours, once every 20 s.
local function stock(Z: any, step: number): ()
	Z.stock_t = (Z.stock_t or 0.0) + step
	if Z.stock_t < 20.0 then return end
	Z.stock_t = 0.0
	local up, down, mine = 0, 0, 0
	for _, O in ipairs(Z.officers or {}) do if O.down then down += 1 else up += 1 end end
	for _ in pairs(SLOW.MINE or {}) do mine += 1 end
	local pool = {}
	for kind = 0, 2 do
		local ok, n = pcall(ncall, "VISE::_POOL_GET_COUNT", "i32->i32", kind)
		pool[kind] = ok and type(n) == "number" and n or -1
	end
	Z.stock_n = (Z.stock_n or 0) + 1
	if LOGS then log_(string.format("stock %d: officers %d up, %d down (%d taken away), cars %d (%d taken away), wrecks %d, our objects %d | the game: %d people, %d vehicles, %d objects", Z.stock_n,
		up, down, Z.tidied or 0, #(Z.cruisers or {}), Z.tidied_cars or 0, #(Z.wrecks or {}), mine, pool[0], pool[1], pool[2])) end
end
-- who fell, whose time is up; returns the places to fill now
local function big_units_tick(Z: any, step: number): number
	if not Z.marks then Z.marks, Z.marks_wait, Z.marks_free = {}, {}, big_extra(Z) end
	for i = #Z.marks_wait, 1, -1 do
		Z.marks_wait[i] -= step
		if Z.marks_wait[i] <= 0 then
			table.remove(Z.marks_wait, i)
			Z.marks_free += 1
		end
	end
	stock(Z, step)
	Z.marks_look = (Z.marks_look or 0.0) - step
	if Z.marks_look <= 0.0 then
		Z.marks_look = 0.5
		for ped in pairs(Z.marks) do
			if not zone_entity_exists(ped) or Squad.down(ped) then
				Z.marks[ped] = nil
				local again = big_again(Z)
				table.insert(Z.marks_wait, again)
				if LOGS then log_(string.format("big bank: an officer is down, the next one is sent in %.0f s", again)) end
			end
		end
		tidy_up(Z)
	end
	return Z.marks_free
end
-- The aim of the officers with the FF-50 (zone_big_ff50_accuracy, 0-100). Once a second it is read back, and set again where the game has put its own.
-- the officers of a zone and the two with an FF-50 in its helicopter (Squad.gunners, ZED_SquadMoves.luau): aim, range and rounds are the same for them
function Squad.rifles(Z: any): any
	local G = Z and Z.helicopter and Z.helicopter.gunners
	if not G or #G == 0 then return Z and Z.officers or {} end
	local all = table.clone(Z.officers or {})
	for _, O in ipairs(G) do all[#all + 1] = O end
	return all
end
local function marksman_aim(Z: any, step: number): ()
	Z.aim_t = (Z.aim_t or 0.0) + step
	if Z.aim_t < 1.0 then return end
	Z.aim_t = 0.0
	local rifle, H = math.floor(math.clamp(tonumber(CFG.zone_big_ff50_accuracy) or 80, 0, 100)), hard(Z)
	if rifle > 0 then rifle = math.max(rifle, math.min(95, rifle + H.ff50)) end
	for _, O in ipairs(Squad.rifles(Z)) do
		local want = O.marksman and rifle or H.aim -- 0 = the game's own aim
		if want > 0 and not O.down and zone_entity_exists(O.ped) then
			local ok, has = pcall(ncall, "PED::GET_PED_ACCURACY", "h->i32", O.ped)
			if not ok or type(has) ~= "number" or math.abs(has - want) > 1 then
				local set = pcall(ncall, "PED::SET_PED_ACCURACY", "h,i32->", O.ped, want)
				O.aim_n = (O.aim_n or 0) + 1
				if O.aim_n <= 2 or O.aim_was ~= want then
					O.aim_was = want
					local ok2, now = pcall(ncall, "PED::GET_PED_ACCURACY", "h->i32", O.ped)
					if LOGS then wlog(Z, O, string.format("aim: was %s, set to %d (accepted=%s), reads %s", tostring(has), want, tostring(set), ok2 and tostring(now) or "nothing")) end
				end
			end
		end
	end
end
-- HOW FAR the officers with the FF-50 shoot at most (zone_big_ff50_range_feet): the game's own combat value MaxShootingDistance (eCombatFloats 30, VISE:
-- docs/re-deep/ped-flags-anims-tasks-1.0.2.1.md). Looked at once a second, set again where the game has put its own back.
Squad.MAX_SHOOTING_DISTANCE = 30
local function marksman_range(Z: any, step: number): ()
	Z.range_t = (Z.range_t or 0.0) + step
	if Z.range_t < 1.0 then return end
	Z.range_t = 0.0
	local want = math.clamp(tonumber(CFG.zone_big_ff50_range_feet) or 350.0, 0.0, 3000.0) * 0.3048 -- the game counts in metres
	if want <= 0 then return end -- 0 = the game decides
	for _, O in ipairs(Squad.rifles(Z)) do
		local want = O.gunner and Squad.gun_reach() or want -- up there it is further
		if O.marksman and not O.down and zone_entity_exists(O.ped) then
			local function read(): number?
				local ok, m = pcall(ncall, "PED::GET_COMBAT_FLOAT", "h,i32->f32", O.ped, Squad.MAX_SHOOTING_DISTANCE)
				return ok and type(m) == "number" and m or nil
			end
			local has = read()
			if has and math.abs(has - want) > 0.5 and (O.range_n or 0) < 200 then
				local set = pcall(ncall, "PED::SET_COMBAT_FLOAT", "h,i32,f32->", O.ped, Squad.MAX_SHOOTING_DISTANCE, want)
				O.range_n = (O.range_n or 0) + 1
				if O.range_n <= 2 then
					local ok1, sees = pcall(ncall, "PED::_GET_PED_SEEING_RANGE", "h->f32", O.ped)
					local ok2, class = pcall(ncall, "PED::GET_PED_COMBAT_RANGE", "h->i32", O.ped)
					if LOGS then wlog(Z, O, string.format("firing range: was %.1f m, set to %.1f m (accepted=%s), reads %s; he sees %s m, combat range class %s", has, want,
						tostring(set), tostring(read()), ok1 and tostring(sees) or "?", ok2 and tostring(class) or "?")) end
				end
			elseif not O.range_said then
				O.range_said = true
				if not has then if LOGS then wlog(Z, O, "firing range: the game does not tell it, left alone") end
				elseif not O.range_n then if LOGS then wlog(Z, O, string.format("firing range: %.0f m already, left alone", has)) end end
			end
		end
	end
end
-- ONE ROUND AT A TIME for the officers with the FF-50. They own TEN rounds, no endless ammo: a reserve in the pocket, so the game never thinks the rifle is
-- empty. (Builds .146 to .148 gave exactly one: after each shot they owned 0 for a moment, and some threw the empty rifle away, reported by the user.)
-- Whatever a reload puts into the magazine is cut to ONE at the next look; the one that was fired is given back.
-- zone_big_ff50_shot_seconds: at least that long between two shots; who reloads faster gets his round when the time is up. 0 = full magazines, endless ammo.
-- The magazine never holds more than he owns (vise.log, build .145), and the game books ammunition a few frames later: ask once, then wait
-- (VISE, scripts/examples/test_custom_weapon_mod.luau).
-- Dropping, holstering and picking up are the game's business, nothing here touches them. Lost the rifle while he still stands: he gets another one (up to build .167 he went on with a Kalinga .50). He keeps his map icon until he is down.
local function clip_guid(ped: any): any
	local guid = buffer.create(16) -- SET_AMMO_IN_CLIP takes the weapon's inventory id, NEVER the weapon hash: that crashes (VISE, luau-cookbook.md)
	local ok, got = pcall(ncall, "WEAPON::_GET_CURRENT_PED_WEAPON_GUID", "h,buf->b", ped, guid)
	return ok and got == true and guid or nil
end
local function clip_read(ped: any, guid: any): number?
	local out = buffer.create(4)
	local ok, got = pcall(ncall, "WEAPON::GET_AMMO_IN_CLIP_BY_INVENTORY_UID", "h,buf,buf->b", ped, out, guid)
	return ok and got == true and buffer.readi32(out, 0) or nil
end
local function clip_set(ped: any, guid: any, n: number): boolean
	local ok, got = pcall(ncall, "WEAPON::SET_AMMO_IN_CLIP", "h,buf,i32->b", ped, guid, n)
	return ok and got == true
end
local AMMO_REASON = 0xE5191663 -- the same as VISE's example
local function ammo_kind(ped: any, weapon: number): number?
	local ok, k = pcall(ncall, "0xCD94608B80152C74", "h,u32->u32", ped, weapon) -- WEAPON::GET_PED_AMMO_TYPE_FROM_WEAPON
	if ok and type(k) == "number" and k ~= 0 then return k end
	ok, k = pcall(ncall, "WEAPON::_GET_DEFAULT_AMMO_TYPE_FOR_WEAPON", "u32->u32", weapon)
	return ok and type(k) == "number" and k ~= 0 and k or nil
end
local function ammo_count(ped: any, kind: number): number?
	local ok, n = pcall(ncall, "0xAA86B93EC62DDFCE", "h,u32->i32", ped, kind) -- WEAPON::GET_PED_AMMO_BY_TYPE
	return ok and type(n) == "number" and n or nil
end
Squad.FF50_OWNS = 10 -- (2 up to build .159: some put the empty rifle away and went for her with their fists)
Squad.ff50 = {} :: { [any]: boolean } -- everybody who carries one: his map icon hangs on this, not on the red zone
function Squad.marksman_fire(dt: number): ()
	local gap = math.clamp(tonumber(CFG.zone_big_ff50_shot_seconds) or 2.0, 0.0, 30.0)
	local ff50 = tonumber(CFG.zone_big_ff50_weapon) or 0xF6F083A9
	Squad.ff50_waits = false
	for _, k in { 99, 1099 } do
		local Z = SLOW.heist.zones[k]
		for _, O in ipairs(Squad.rifles(Z)) do
			if O.marksman and O.ped and not O.down and not O.gunner then Squad.ff50[O.ped] = true end -- (the helicopter has its own icon)
			if gap <= 0 or not (O.marksman and O.arm_done and not O.down and zone_entity_exists(O.ped)) then continue end
			local A = O.ammo
			if not A then
				A = { kind = ammo_kind(O.ped, ff50), since = 99.0, asked = 99.0, tries = 0, n = 0, look = 0.0 }
				O.ammo = A
				pcall(ncall, "WEAPON::_SET_PED_INFINITE_AMMO_CLIP", "h,b->", O.ped, false)
			end
			A.since += dt
			A.asked += dt
			A.look += dt
			-- down: from here on the game alone decides what happens to his rifle, he drops it and she can take it. (Build .149 forbade him to drop anything,
			-- so some kept it in their hands and it could not be looted; reported by the user.)
			if Squad.down(O.ped) then
				Squad.ff50[O.ped] = nil
				continue
			end
			local total = A.kind and ammo_count(O.ped, A.kind) or nil
			local holds = officer_current_weapon(O) == ff50
			local guid = holds and clip_guid(O.ped) or nil
			local loaded = guid and clip_read(O.ped, guid) or nil
			-- does he still have it?
			if A.look >= 0.5 and not Squad.lies(O) then -- not while he lies wounded: a rifle pushed into his hands makes him begin his animation again
				A.look = 0.0
				local ok, has = pcall(ncall, "WEAPON::HAS_PED_GOT_WEAPON", "h,u32,i32,b->b", O.ped, ff50, 0, false)
				A.gone = ok and has ~= true and (A.gone or 0) + 1 or 0
				if ok and has == true then O.back_n = 0 end
				if A.gone >= 2 and (O.back_n or 0) < 3 then
					-- LOST: he gets another one, so whoever came with an FF-50 keeps one until he is down (wished by the user, 2026-12-31). Three times in a row
					-- without success = the usual weapon, below
					O.back_n = (O.back_n or 0) + 1
					O.ammo = nil -- his rounds are booked anew; endless ammo until then
					pcall(ncall, "WEAPON::_SET_PED_INFINITE_AMMO_ALL", "h,b->", O.ped, true)
					local ok2, took = pcall(ncall, "VISE::_GIVE_ITEM_TO_PED", "h,u32,i32->i32", O.ped, ff50, 1)
					pcall(ncall, "WEAPON::SET_CURRENT_PED_WEAPON", "h,u32,b,i32,b,b,i32->", O.ped, ff50, true, 0, false, false, 0)
					if LOGS then wlog(Z, O, string.format("his FF-50 is gone (he owned %s rounds), he gets another one (given: %s)", tostring(total), tostring(ok2 and took))) end
					continue
				elseif A.gone >= 2 then
					local second = tonumber(CFG.zone_cop_weapon_hash) or 0x29EB8AE0
					O.marksman, O.ammo = nil, nil -- Squad.ff50 stays: his icon is there until he is down
					pcall(ncall, "WEAPON::_SET_PED_INFINITE_AMMO_ALL", "h,b->", O.ped, true) -- no rifle any more: the pistol must not be empty
					local ok2, took = pcall(ncall, "VISE::_GIVE_ITEM_TO_PED", "h,u32,i32->i32", O.ped, second, 1)
					pcall(ncall, "WEAPON::SET_CURRENT_PED_WEAPON", "h,u32,b,i32,b,b,i32->", O.ped, second, true, 0, false, false, 0)
					O.arm_done, O.arm_given, O.arm_tries, O.arm_t = false, true, 1, 1.0 -- cop_arm_tick looks half a second later whether he has it
					if LOGS then wlog(Z, O, string.format("his FF-50 is gone (he owned %s rounds), he switches to %s (given: %s)", tostring(total), weapon_name(second), tostring(ok2 and took))) end
					continue
				end
			end
			if not A.ready_to_go then
				-- his rounds are on the way; until they are there he has endless ammo (marksman_ammo), but an empty magazine
				if total and total > 0 then
					A.ready_to_go, A.last, A.since = true, total, 0.0 -- the first wait starts now: he may have fired already
					Squad.ff50_waits = true
					pcall(ncall, "WEAPON::_SET_PED_INFINITE_AMMO_ALL", "h,b->", O.ped, false)
					if LOGS then wlog(Z, O, string.format("one round at a time: he owns %d", total)) end
				elseif not A.kind or A.tries >= 4 and A.asked >= 2.0 then
					-- never an FF-50 that fires as fast as it likes, never an officer without a shot: the weapon all the others carry
					O.marksman, O.ammo, Squad.ff50[O.ped] = nil, nil, nil
					O.arm_done, O.arm_given, O.arm_tries, O.arm_t = false, false, 0, 0.0
					O.arm_stripped, O.arm_stripped2, O.strip_i1, O.strip_i2 = nil, nil, nil, nil -- the FF-50 goes first
					pcall(ncall, "WEAPON::_SET_PED_INFINITE_AMMO_ALL", "h,b->", O.ped, false)
					if LOGS then wlog(Z, O, "the game does not give him rounds (kind " .. tostring(A.kind) .. "), he gets the usual weapon") end
				else
					if A.asked >= 2.0 then
						A.asked = 0.0
						A.tries += 1
						pcall(ncall, "WEAPON::SET_PED_AMMO_BY_TYPE", "h,u32,i32,u32->", O.ped, A.kind, Squad.FF50_OWNS, AMMO_REASON)
					end
					if guid and (loaded or 0) > 0 then clip_set(O.ped, guid, 0) end
				end
				continue
			end
			-- a shot: the one round in his magazine is gone; or he owns one less and there is still one in it (he fired before it was cut to one)
			if A.armed == true and loaded == 0 or A.armed ~= true and (loaded or 1) > 0 and total and A.last and total < A.last then
				A.n += 1
				if A.n <= 6 or A.since < gap - 0.2 and A.n <= 40 then
					local x1, y1, z1 = nat(N.GET_ENTITY_COORDS, O.ped, true)
					local x2, y2, z2 = nat(N.GET_ENTITY_COORDS, player(), true)
					if LOGS then wlog(Z, O, string.format("shot %d from %.0f ft, %s, he owns %s", A.n,
						type(x1) == "number" and type(x2) == "number" and dist(x1, y1, z1, x2, y2, z2) / 0.3048 or -1,
						A.n > 1 and string.format("%.1f s after the last", A.since) or "his first", tostring(total))) end
				end
				A.since, A.armed, A.owed = 0.0, false, false
			end
			A.last = total
			if A.since < gap then Squad.ff50_waits = true end
			if total and total ~= Squad.FF50_OWNS and A.asked >= 1.0 then
				A.asked = 0.0
				pcall(ncall, "WEAPON::SET_PED_AMMO_BY_TYPE", "h,u32,i32,u32->", O.ped, A.kind, Squad.FF50_OWNS, AMMO_REASON)
			end
			if loaded then
				if loaded > 0 and A.since < gap then -- reloaded already: his round waits
					clip_set(O.ped, guid, 0)
					A.armed, A.owed = false, true
				elseif loaded > 1 or loaded == 0 and A.owed and A.since >= gap then
					clip_set(O.ped, guid, 1)
					A.armed, A.owed = true, false
					if not A.said_clip then
						A.said_clip = true
						if LOGS then wlog(Z, O, string.format("magazine: %d rounds, set to 1, reads %s, he owns %s", loaded, tostring(clip_read(O.ped, guid)), tostring(total))) end
					end
				elseif loaded == 1 then
					A.armed = true
				end
			end
		end
	end
end
local function marksman_ammo(O: any, weapon: number): string
	if (tonumber(CFG.zone_big_ff50_shot_seconds) or 2.0) > 0 then -- his rounds come from Squad.marksman_fire; endless until they are booked: never a rifle without ammo
		pcall(ncall, "WEAPON::_SET_PED_INFINITE_AMMO_ALL", "h,b->", O.ped, true)
		return ""
	end
	local ok, kind = pcall(ncall, "0xCD94608B80152C74", "h,u32->u32", O.ped, weapon) -- WEAPON::GET_PED_AMMO_TYPE_FROM_WEAPON
	local ok2, n = pcall(ncall, "0xAA86B93EC62DDFCE", "h,u32->i32", O.ped, ok and type(kind) == "number" and kind or 0) -- WEAPON::GET_PED_AMMO_BY_TYPE
	if ok and ok2 and type(n) == "number" and n > 0 then return ", " .. n .. " rounds" end
	local ok3 = pcall(ncall, "0xB97496400434A90C", "h,b->", O.ped, true) -- WEAPON::SET_PED_INFINITE_AMMO_ALL: the loadout strip took his ammo
	return string.format(", rounds read as %s, endless ammo asked for (accepted=%s)", tostring(n), tostring(ok3))
end
local function cop_arm_tick(Z: any, O: any, dt: number): ()
	if CFG.zone_cop_weapon == false then return end
	local weapon = O.marksman and (tonumber(CFG.zone_big_ff50_weapon) or 0xF6F083A9) or tonumber(CFG.zone_cop_weapon_hash) or 0x29EB8AE0
	-- Transition monitor: poll every 1.5 s and log each change of the held weapon.
	O.w_poll = (O.w_poll or 0.0) + dt
	if O.w_poll >= 1.5 then
		O.w_poll = 0.0
		local cur = officer_current_weapon(O)
		if cur == nil then
			if not O.w_unreadable then O.w_unreadable = true; if LOGS then wlog(Z, O, "current weapon unreadable (GET_CURRENT_PED_WEAPON refused)") end end
		elseif cur ~= O.w_last then
			if LOGS then wlog(Z, O, string.format("weapon transition: %s -> %s", O.w_last == nil and "(first read)" or weapon_name(O.w_last), weapon_name(cur))) end
			O.w_last = cur
		end
	end
	if O.arm_done then return end
	O.arm_t = (O.arm_t or 0.0) + dt
	-- Strip the default loadout first (PED::_REMOVE_PED_ALL_WEAPONS h,b,b->; the two flags'
	-- meaning is undocumented, so both are passed true), then give the Kalinga half a second later.
	if not O.arm_stripped then
		if O.strip_before == nil then O.strip_before = officer_current_weapon(O) or false end
		if cop_strip_step(O, 1) then
			if LOGS then wlog(Z, O, string.format("FULL loadout strip pass 1 (%d native removals accepted, spread over frames); held before strip: %s",
				O.strip_ok1 or 0, weapon_name(O.strip_before or nil))) end
			O.arm_stripped, O.arm_t = true, 0.0
		end
		return
	end
	-- Second sweep just before the give: catches anything the first pass queued/finished late.
	if not O.arm_stripped2 and O.arm_t >= 0.4 then
		if cop_strip_step(O, 2) then
			O.arm_stripped2 = true
			if LOGS then wlog(Z, O, string.format("FULL loadout strip pass 2 (%d native removals accepted); held now: %s",
				O.strip_ok2 or 0, weapon_name(officer_current_weapon(O)))) end
		end
		return
	end
	if not O.arm_stripped2 then return end
	if not O.arm_given and O.arm_t < 0.5 then return end
	if not O.arm_given then
		local ok, accepted = pcall(ncall, "VISE::_GIVE_ITEM_TO_PED", "h,u32,i32->i32", O.ped, weapon, 1)
		O.arm_given, O.arm_t, O.arm_tries = true, 0.0, (O.arm_tries or 0) + 1
		if LOGS then wlog(Z, O, string.format("give %s requested (attempt %d, call ok=%s, game accepted=%s)", weapon_name(weapon), O.arm_tries, tostring(ok), tostring(accepted))) end
		if not ok or accepted == 0 then
			O.arm_given = false
			if O.arm_tries >= 3 and O.marksman then O.marksman, O.arm_tries = nil, 0 -- the usual weapon then
			else O.arm_done = O.arm_tries >= 3 end
		end
		return
	end
	if O.arm_t < 1.5 then return end
	O.arm_t = 0.0
	local okh, has = pcall(ncall, "WEAPON::HAS_PED_GOT_WEAPON", "h,u32,i32,b->b", O.ped, weapon, 0, false)
	if LOGS then wlog(Z, O, string.format("acquisition check: HAS_PED_GOT_WEAPON(%s)=%s", weapon_name(weapon), okh and tostring(has) or "call failed")) end
	if okh and has == true then
		if CFG.zone_flash ~= false and not O.has_flash then -- one flash grenade each, before his own weapon goes into his hands
			local okf, gotf = pcall(ncall, "VISE::_GIVE_ITEM_TO_PED", "h,u32,i32->i32", O.ped, Squad.FLASH, 1)
			O.has_flash = okf and gotf ~= 0
			if LOGS then wlog(Z, O, "flash grenade: " .. (O.has_flash and "he has one" or "the game did not give him one")) end
		end
		local oke = pcall(ncall, "WEAPON::SET_CURRENT_PED_WEAPON", "h,u32,b,i32,b,b,i32->", O.ped, weapon, true, 0, false, false, 0)
		O.arm_done = true
		if not O.marksman then pcall(ncall, "WEAPON::_SET_PED_INFINITE_AMMO_ALL", "h,b->", O.ped, true) end -- given without spare rounds: with an empty pistol they fought with their fists
		local rounds = O.marksman and marksman_ammo(O, weapon) or "" -- it gives him his rounds: not inside the log line, the release has none
		if LOGS then wlog(Z, O, string.format("armed: %s acquired, equip requested (accepted=%s)%s", weapon_name(weapon), tostring(oke), rounds)) end
	elseif O.marksman and (O.arm_tries or 0) >= 3 then
		O.marksman, O.arm_given, O.arm_tries = nil, false, 0 -- never without a weapon: then the one all the others carry
		if LOGS then wlog(Z, O, "the game did not give him the FF-50, he gets the usual weapon") end
	elseif (O.arm_tries or 0) >= 3 then
		O.arm_done = true
		if LOGS then wlog(Z, O, "weapon swap UNCONFIRMED after 3 attempts; officer keeps whatever the game gave them") end
	else
		O.arm_given = false
	end
end

-- FLASH GRENADES (zone_flash, as wished by the user 2026-12-31): the game's own, 0x82ACE2D4 (Kerosene, data/weapons.txt), one for each officer.
-- Using it is the game's own business: builds .169 ordered a throw (_TASK_FORCE_SHOOT_AT_COORD_WHILE_AIMING), nobody threw (vise.log, 5 of 5) and he stood still
-- for three seconds. Squad.left_alone writes it to the log when one is gone from somebody's pocket: twice in all logs up to build .221. So most throws are ours: ZED_SquadMoves.luau.
Squad.FLASH = 0x82ACE2D4

-- NOBODY FIGHTS WITH HIS FISTS (reported by the user): an officer on foot who is after her and has had nothing in his hands for a moment is told to
-- draw the weapon he owns, or gets the usual one when he owns none. Everything else (dropping, holstering, cover, aiming) stays the game's business.
local EMPTY = { [0] = true, [0xA2719263] = true, [0x5595784F] = true } -- unarmed; the last one is what the game reads for our officers without a weapon
local IS_RAGDOLL = { "0xA7E3A4AAB81B1688", "h->b" }
function Squad.keep_armed(dt: number): ()
	local big = SLOW.heist.zones[99]
	if CFG.zone_cop_weapon == false or SLOW.paused or not (big and big.quiet) and (tonumber(nat(N.GET_WANTED, player())) or 0) < 2 then return end
	local rifle, usual = tonumber(CFG.zone_big_ff50_weapon) or 0xF6F083A9, tonumber(CFG.zone_cop_weapon_hash) or 0x29EB8AE0
	for _, list in { SLOW.heist.zones, SLOW.heist.responses } do
		for _, Z in pairs(list) do
			for _, O in ipairs(Z.officers or {}) do
				-- the ones with the FF-50 have it in their hands as soon as they stand next to their car, whatever they do
				if not O.arm_done or O.down or O.phase ~= "combat" and not O.marksman or not zone_entity_exists(O.ped) or not EMPTY[officer_current_weapon(O) or 1]
					or nat(SLOW.N_IN_VEHICLE, O.ped, false) == true or Squad.lies(O) or nat(IS_RAGDOLL, O.ped) == true or Squad.down(O.ped) then
					O.bare_t = 0.0
					continue
				end
				O.bare_t = (O.bare_t or 0.0) + dt
				if O.bare_t < (O.marksman and 0.25 or 0.75) then continue end
				O.bare_t = O.marksman and -1.0 or -1.5 -- time to draw before the next look
				local weapon = O.marksman and rifle or usual
				local ok, has = pcall(ncall, "WEAPON::HAS_PED_GOT_WEAPON", "h,u32,i32,b->b", O.ped, weapon, 0, false)
				if ok and has == true then
					if not O.marksman then pcall(ncall, "WEAPON::_SET_PED_INFINITE_AMMO_ALL", "h,b->", O.ped, true) end
					pcall(ncall, "WEAPON::SET_CURRENT_PED_WEAPON", "h,u32,b,i32,b,b,i32->", O.ped, weapon, true, 0, false, false, 0)
				elseif not O.marksman then -- (a lost FF-50: Squad.marksman_fire sees it and gives him the usual one)
					pcall(ncall, "VISE::_GIVE_ITEM_TO_PED", "h,u32,i32->i32", O.ped, weapon, 1)
				end
				O.bare_n = (O.bare_n or 0) + 1
				if O.bare_n <= (O.marksman and 12 or 3) then if LOGS then wlog(Z, O, string.format("bare hands in a fight: %s", ok and has == true and "he draws his " .. weapon_name(weapon) or O.marksman and "his FF-50 is gone" or "he gets a " .. weapon_name(weapon))) end end
			end
		end
	end
end

-- The hand-over of one officer to the game's own police AI: TASK_COMBAT_PED once, then hands off. Issued again and again it restarts the task, and
-- the officer never gets to his own curious / search / engage states. Works on foot and at the wheel.
local function officer_pursue(Z: any, O: any, player_ped: any, why: string, silent: boolean?): boolean
	if Squad.lies(O) then -- on the floor: he gets it when he is up again (Squad.floor_look)
		O.phase, O.patrol_timer, O.clear_t, O.owed = "combat", 0.0, 0.0, true
		return true
	end
	pcall(ncall, "PED::SET_PED_ALERTNESS", "h,i32->", O.ped, 3)
	pcall(ncall, "PED::SET_PED_KEEP_TASK", "h,b->", O.ped, true)
	pcall(ncall, "PED::SET_PED_MOVE_RATE_OVERRIDE", "h,f32->", O.ped, 1.0)
	if not O.nature then -- two of the game's own combat settings, once: he may charge, and goes forward when there is no cover (VISE: eCombatAttributes)
		O.nature = true
		for _, a in { 16, 96 } do pcall(ncall, "PED::SET_PED_COMBAT_ATTRIBUTES", "h,i32,b->", O.ped, a, true) end -- CanCharge, SwitchToAdvanceIfCantFindCover
	end
	local ok = pcall(ncall, Squad.N_TASK_COMBAT_PED[1], Squad.N_TASK_COMBAT_PED[2], O.ped, player_ped, 0, 0, 0, 0)
	if ok then O.phase, O.patrol_timer, O.clear_t = "combat", 0.0, 0.0 end
	if not silent then if LOGS then log_(string.format("pursuit: %s handed to the game's police AI (%s, accepted=%s); bank=%d",
		O.partner and "backup officer" or "officer", why, tostring(ok), Z.i)) end end
	return ok
end
-- still sitting in his own cruiser?
local function officer_in_cruiser(O: any): boolean
	if not zone_entity_exists(O.vehicle) then return false end
	local ok, inside = pcall(ncall, "PED::IS_PED_IN_VEHICLE", "h,h,b,b,b->b", O.ped, O.vehicle, false, false, false)
	return ok and inside == true
end

-- HE GETS OUT WHERE HIS CAR STANDS when it does not reach its parking place (blocked by other cars). Near the bank: 4 s without moving or 45 s on the way.
-- Further away he is sent on again.
local function car_stuck(Z: any, O: any, step: number): boolean
	local x, y = nat(N.GET_ENTITY_COORDS, O.vehicle, true)
	local ok, speed = pcall(ncall, SLOW.N_GET_ENTITY_SPEED[1], SLOW.N_GET_ENTITY_SPEED[2], O.vehicle)
	if type(x) ~= "number" or not ok or type(speed) ~= "number" then return false end
	O.car_still = speed < 1.0 and (O.car_still or 0.0) + step or 0.0
	local metres = math.sqrt((x - Z.x) ^ 2 + (y - Z.y) ^ 2)
	if metres <= (Z.r or 25.0) + 65.0 and (O.car_still >= 4.0 or O.timer >= 45.0) then
		pcall(ncall, Squad.N_TASK_LEAVE_ANY_VEHICLE[1], Squad.N_TASK_LEAVE_ANY_VEHICLE[2], O.ped, 0, 0)
		O.phase, O.timer, O.car_still = "exiting", 0.0, 0.0
		if LOGS then log_(string.format("cruiser does not get to its parking place, he gets out here, %.0f m from the bank; bank=%d", metres, Z.i)) end
		return true
	end
	if O.car_still >= 8.0 and O.phase == "driving" then
		O.car_still = 0.0
		pcall(ncall, Squad.N_TASK_VEH_DRIVE[1], Squad.N_TASK_VEH_DRIVE[2], O.ped, O.vehicle, O.target_x, O.target_y, O.target_z, CFG.zone_cruiser_speed or 45.0, 1,
			O.vehicle_model or 0x4A107770FE63D53A, CFG.zone_cruiser_driving_style or 786740, CFG.zone_cruiser_stop_range or 2.0, -1.0)
	end
	return false
end
-- her stars; Z.quiet = the big bank's alarm with its box cut: no stars, but our officers go after her all the same while she is in the red zone
local function stars_for(Z: any, ped: any): number
	local w = tonumber(nat(N.GET_WANTED, ped)) or 0
	if w > 0 or not Z.quiet or Z.retreating then return w end
	local x, y = nat(N.GET_ENTITY_COORDS, ped, true)
	return type(x) == "number" and (x - Z.x) ^ 2 + (y - Z.y) ^ 2 <= (Z.red or Z.r) ^ 2 and 1 or 0
end
local function zone_update_officers(Z: any, player_ped: any, step: number): ()
	Z.officers = Z.officers or {}
	armor_checks_tick(math.max(0.0, step or 0.0))
	local px, py, pz = nil, nil, nil
	local wanted = 0
	if player_ped and zone_entity_exists(player_ped) then
		px, py, pz = nat(N.GET_ENTITY_COORDS, player_ped, true)
		wanted = stars_for(Z, player_ped)
	end
	local player_in_zone = px ~= nil and math.sqrt((px - Z.x) ^ 2 + (py - Z.y) ^ 2) <= (Z.r or 0)
	-- She is wanted and getting away (out of the zone, or in a vehicle): officers still on the way do not drive on to the bank, they go after her.
	local getting_away = CFG.zone_player_engage and wanted > 0 and px ~= nil
		and (not player_in_zone or nat(SLOW.N_IN_VEHICLE, player_ped, false) == true)
	for idx = #Z.officers, 1, -1 do
		local O = Z.officers[idx]
		if not zone_entity_exists(O.ped) then
			table.remove(Z.officers, idx)
		elseif not officer_down(Z, O, math.max(0.0, step or 0.0)) then
			O.timer = (O.timer or 0.0) + math.max(0.0, step or 0.0)
			O.patrol_timer = (O.patrol_timer or 0.0) + math.max(0.0, step or 0.0)
			cop_arm_tick(Z, O, math.max(0.0, step or 0.0))
			if getting_away and O.phase ~= "combat" and O.phase ~= "patrol" and O.phase ~= "exiting"
				and officer_pursue(Z, O, player_ped, "she is getting away") then
				-- he is after her now, no parking at the bank
			elseif O.partner then
				-- Backup officer: rides in the passenger seat, gets out when the lead
				-- officer's cruiser has parked and the lead is on foot, then patrols/engages.
				local lead_phase = O.leader and O.leader.phase
				if O.phase == "riding" and (lead_phase == "exiting" or lead_phase == "patrol" or lead_phase == "combat" or lead_phase == "down") then
					pcall(ncall, Squad.N_TASK_LEAVE_ANY_VEHICLE[1], Squad.N_TASK_LEAVE_ANY_VEHICLE[2], O.ped, 0, 0)
					O.phase, O.timer = "exiting", 0.0
				elseif O.phase == "exiting" then
					if nat(SLOW.N_IN_VEHICLE, O.ped, false) ~= true then
						O.phase, O.timer, O.patrol_timer = "patrol", 0.0, (CFG.zone_foot_patrol_refresh or 24.0)
						if LOGS then log_(string.format("backup officer on foot after cruiser dismount bank=%d", Z.i)) end
					elseif O.timer >= 6.0 then
						pcall(ncall, Squad.N_TASK_LEAVE_ANY_VEHICLE[1], Squad.N_TASK_LEAVE_ANY_VEHICLE[2], O.ped, 0, 0)
						O.timer = 0.0
					end
				end
			elseif (O.phase == "driving" and O.target_x or O.phase == "parking") and car_stuck(Z, O, math.max(0.0, step or 0.0)) then
				-- he is getting out
			elseif O.phase == "driving" and O.target_x then
				local vx, vy, vz = nat(N.GET_ENTITY_COORDS, O.vehicle, true)
				if type(vx) == "number" and dist(vx, vy, vz, O.target_x, O.target_y, O.target_z) <= math.max(12.0, (CFG.zone_arrival_radius or 10.0) + 3.0) then
					-- Stable pre-merge arrival flow: reach the assigned road node,
					-- then let the cruiser complete its bank-side parking task.
					local ok_park, park_err = pcall(ncall, Squad.N_TASK_VEH_PARK[1], Squad.N_TASK_VEH_PARK[2],
						O.ped, O.vehicle, O.park_x or O.target_x, O.park_y or O.target_y, O.park_z or O.target_z, O.park_h or 0.0, 1, 2.0, true)
					if ok_park then
						O.phase, O.timer = "parking", 0.0
						if LOGS then log_(string.format("cruiser entering bank-side final park bank=%d target=(%.1f,%.1f,%.1f)", Z.i, O.park_x or O.target_x, O.park_y or O.target_y, O.park_z or O.target_z)) end
					else
						if LOGS then log_("final park task failed; officer remains in cruiser: " .. tostring(park_err)) end
						O.phase, O.timer = "parking_failed", 0.0
					end
				end
			elseif O.phase == "parking" then
				local vx, vy, vz = nat(N.GET_ENTITY_COORDS, O.vehicle, true)
				if type(vx) == "number" and dist(vx, vy, vz, O.park_x or O.target_x, O.park_y or O.target_y, O.park_z or O.target_z) <= (CFG.zone_arrival_radius or 10.0) then
					-- Match the stable build: once the cruiser reaches its assigned
					-- parking radius, request a natural dismount. Do not gate this on
					-- a speed probe that can leave an otherwise-arrived officer seated.
					local ok_leave = pcall(ncall, Squad.N_TASK_LEAVE_ANY_VEHICLE[1], Squad.N_TASK_LEAVE_ANY_VEHICLE[2], O.ped, 0, 0)
					if ok_leave then
						O.phase, O.timer = "exiting", 0.0
						if LOGS then log_(string.format("cruiser parked bank-side; dismount requested bank=%d", Z.i)) end
					end
				elseif O.timer >= 18.0 then
					O.phase, O.timer = "parking_failed", 0.0
					if LOGS then log_("final park task timed out; officer remains in cruiser") end
				end
			elseif O.phase == "parking_failed" then
				-- Keep the officer in the vehicle instead of abandoning it in traffic.
				if O.timer >= 10.0 then O.phase, O.timer = "parking", 0.0 end
			elseif O.phase == "exiting" then
				if nat(SLOW.N_IN_VEHICLE, O.ped, false) ~= true then
					O.phase, O.timer, O.patrol_timer = "patrol", 0.0, (CFG.zone_foot_patrol_refresh or 24.0)
					if LOGS then log_(string.format("officer confirmed on foot after cruiser dismount bank=%d", Z.i)) end
				elseif O.timer >= 6.0 then
					-- Stable retry interval avoids continually resetting the exit animation.
					pcall(ncall, Squad.N_TASK_LEAVE_ANY_VEHICLE[1], Squad.N_TASK_LEAVE_ANY_VEHICLE[2], O.ped, 0, 0)
					O.timer = 0.0
				end
			end
			if O.phase == "patrol" or O.phase == "combat" then
				-- A wanted player can be outside the red-zone radius after earning stars elsewhere;
				-- responding officers must still pursue instead of reverting to local patrol.
				if CFG.zone_player_engage and wanted > 0 then
					-- Hand the officer to GTA's native combat/awareness AI ONCE. Re-issuing
					-- TASK_COMBAT_PED every few seconds restarted the task and officers never
					-- reached their curious/search/engage states even with clear line of sight.
					O.clear_t = 0.0
					if O.phase ~= "combat" and player_ped and zone_entity_exists(player_ped) then
						officer_pursue(Z, O, player_ped, "wanted player")
					end
				elseif O.phase == "combat" and (O.clear_t or 0.0) < (tonumber(CFG.zone_pursuit_stars_clear_seconds) or 8.0) then
					O.clear_t = (O.clear_t or 0.0) + math.max(0.0, step or 0.0) -- the game can drop the stars for a moment
				elseif O.phase == "combat" and officer_in_cruiser(O) then
					-- the pursuit is over and he sits in his cruiser: back to the bank
					if O.partner then
						nat(N.CLEAR_TASKS_SOFT, O.ped, true, false)
						O.phase, O.timer = "riding", 0.0
					elseif O.target_x then
						local ok_back = pcall(ncall, Squad.N_TASK_VEH_DRIVE[1], Squad.N_TASK_VEH_DRIVE[2],
							O.ped, O.vehicle, O.target_x, O.target_y, O.target_z, CFG.zone_cruiser_speed or 45.0, 1,
							O.vehicle_model or 0x4A107770FE63D53A, CFG.zone_cruiser_driving_style or 786740, CFG.zone_cruiser_stop_range or 2.0, -1.0)
						if ok_back then
							O.phase, O.timer = "driving", 0.0
							if LOGS then log_("pursuit over: cruiser drives back to the bank; bank=" .. tostring(Z.i)) end
						end
					end
				elseif not Squad.lies(O) and (O.phase ~= "patrol" or O.patrol_timer >= (CFG.zone_foot_patrol_refresh or 24.0)) then
					local radius = math.max(20.0, (Z.r or 25.0) + 8.0)
					-- Preserve the requested purposeful jog for officers patrolling the active scene.
					pcall(ncall, "PED::SET_PED_MOVE_RATE_OVERRIDE", "h,f32->", O.ped, CFG.zone_foot_patrol_move_rate or 1.15)
					local ok_patrol = pcall(ncall, Squad.N_TASK_WANDER_IN_AREA[1], Squad.N_TASK_WANDER_IN_AREA[2], O.ped, Z.x, Z.y, Z.z, radius, 2.0, 10.0, false)
					if ok_patrol then O.phase, O.patrol_timer = "patrol", 0.0 end
				end
			end
		end
	end
end

-- NOBODY STANDS AROUND: how he fights, searches and goes in is the game's own police AI alone, nothing here steers him (wished by the user, 2026-12-31;
-- build .167 sent them from room to room, and they stood still at locked doors). Only when the GAME has ended his fight, he stands still for eight seconds
-- and she still has stars, he gets back to work: the first time as a policeman of the game (TASK::TASK_POLICE), the next time with the fighting order.
function Squad.left_alone(dt: number): ()
	Squad.alone_t = (Squad.alone_t or 0.0) + dt
	if Squad.alone_t < 1.0 or SLOW.paused then return end
	local step, her = Squad.alone_t, player()
	Squad.alone_t = 0.0
	if not her then return end
	for _, list in { SLOW.heist.zones, SLOW.heist.responses } do
		for _, Z in pairs(list) do
			local stars = nil
			for _, O in ipairs(Z.officers or {}) do
				if O.phase ~= "combat" or O.down or O.vault or O.lift or Squad.lies(O) or not zone_entity_exists(O.ped) then continue end
				stars = stars or stars_for(Z, her)
				if O.has_flash then
					local okf, has = pcall(ncall, "WEAPON::HAS_PED_GOT_WEAPON", "h,u32,i32,b->b", O.ped, Squad.FLASH, 0, false)
					if okf and has ~= true then
						O.has_flash, O.flash_t, O.flash_n = false, 0.0, (O.flash_n or 0) + 1
						if LOGS then wlog(Z, O, "flash grenade: he has used it, by himself") end
					end
				elseif O.flash_n and CFG.zone_flash ~= false then -- used: a new one after a while (reported by the user: each threw one and that was it)
					O.flash_t = (O.flash_t or 0.0) + step
					local again = tonumber(CFG.zone_flash_again) or 20.0
					if again > 0 and O.flash_t >= again and EMPTY[officer_current_weapon(O) or 1] ~= true then
						O.flash_t = 0.0
						local okg, got = pcall(ncall, "VISE::_GIVE_ITEM_TO_PED", "h,u32,i32->i32", O.ped, Squad.FLASH, 1)
						O.has_flash = okg and got ~= 0
						if O.flash_n <= 3 then if LOGS then wlog(Z, O, string.format("flash grenade: a new one, number %d (%s)", O.flash_n + 1, O.has_flash and "he has it" or "the game did not give it")) end end
					end
				end
				local ok, fights = pcall(ncall, "PED::IS_PED_IN_COMBAT", "h,h->b", O.ped, her)
				local ok2, speed = pcall(ncall, SLOW.N_GET_ENTITY_SPEED[1], SLOW.N_GET_ENTITY_SPEED[2], O.ped)
				if stars <= 0 or O.board or not ok or fights == true or not ok2 or type(speed) ~= "number" or speed > 0.3 or nat(SLOW.N_IN_VEHICLE, O.ped, false) == true then
					O.idle_t = 0.0
					continue
				end
				O.idle_t = (O.idle_t or 0.0) + step
				if O.idle_t < 8.0 then continue end
				O.idle_t, O.idle_n = 0.0, (O.idle_n or 0) + 1
				local how = O.idle_n % 2 == 1 and "TASK_POLICE" or "TASK_COMBAT_PED"
				local taken = nil
				if how == "TASK_POLICE" then
					local okp, answer = pcall(ncall, Squad.N_TASK_POLICE[1], Squad.N_TASK_POLICE[2], O.ped, false)
					taken = okp and answer
				else
					taken = officer_pursue(Z, O, her, "", true)
				end
				if O.idle_n <= 4 then
					if LOGS then wlog(Z, O, string.format("the game ended his fight and he stands still, %.0f m from her: %s (%s)", metres_from_her(O.ped), how, tostring(taken))) end
				end
			end
		end
	end
end

-- THE VAULT PATROL, big bank only (zone_big_vault_patrol, as wished by the user, 2026-12-31): so many officers on foot who do not see her go down and walk from
-- place to place around the vault. Whoever sees her, or stands next to her, is handed back to the game's police AI at once; the next one takes his place.
-- The places are standing places of the bank's guards. Locked doors open for them (ZED_BigDoors.luau, units_open_doors).
Squad.VAULT = { { -967.8, -1231.1 }, { -966.9, -1235.1 }, { -963.7, -1237.6 }, { -965.9, -1243.7 }, { -974.1, -1253.6 } }
Squad.VAULT_IN = { -960.2, -1242.7 } -- inside the vault, once its door is open
Squad.VAULT_DOOR = "0x2CBB0CADF6E3B17B"
local function vault_go(O: any, pace: number): ()
	local V = O.vault
	local p = Squad.VAULT[V.n] or Squad.VAULT_IN
	V.x, V.y, V.still, V.wait = p[1], p[2], 0.0, 0.0
	nat(N.CLEAR_TASKS_SOFT, O.ped, false, false)
	pcall(ncall, "0x8705C177A43BB734", "h,v3,f32,h,b,u32,f32->", O.ped, V.x, V.y, -0.18, pace, string.rep("\0", 16), false, 0, -1.0) -- TASK::TASK_GO_TO_COORD_ANY_MEANS
end
function Squad.vault_patrol(dt: number): () -- four times a second, from Squad.watch
	Squad.vault_t = (Squad.vault_t or 0.0) + dt
	if Squad.vault_t < 1.0 or SLOW.paused then return end
	local step = Squad.vault_t
	Squad.vault_t = 0.0
	local Z, her = SLOW.heist.zones[99], player()
	local want = math.clamp(math.floor(tonumber(CFG.zone_big_vault_patrol) or 2), 0, 8)
	if not Z or not her then return end
	local on = want > 0 and not Z.retreating and not Z.far and stars_for(Z, her) > 0
	local hx, hy, hz = nat(N.GET_ENTITY_COORDS, her, true)
	if type(hx) ~= "number" then return end
	local ok, r = pcall(ncall, "0x568293CB26F4DBBC", "u64->f32", Squad.VAULT_DOOR) -- OBJECT::_GET_DOOR_OPEN_RATIO
	local places = #Squad.VAULT + (ok and type(r) == "number" and math.abs(r) > 0.5 and 1 or 0)
	local n, best, best_d = 0, nil, 90.0
	for _, O in ipairs(Z.officers or {}) do
		if O.down or Squad.lies(O) or not zone_entity_exists(O.ped) or Squad.down(O.ped) then O.vault = nil continue end
		O.vault_off = math.max(0.0, (O.vault_off or 0.0) - step)
		if not O.vault and (n >= want or not on or O.marksman or O.lift or O.phase ~= "combat" or O.vault_off > 0.0 or not O.arm_done) then continue end
		local x, y, z = nat(N.GET_ENTITY_COORDS, O.ped, true)
		if type(x) ~= "number" then continue end
		local d = dist(x, y, z, hx, hy, hz)
		local sees = d < 4.0 or d < 45.0 and nat(N.HAS_CLEAR_LOS, O.ped, her, true, true) == true
		local V = O.vault
		if V then
			if sees or not on or V.fails >= 4 then
				O.vault, O.vault_off = nil, sees and 15.0 or 60.0
				if on then officer_pursue(Z, O, her, "", true) end -- without stars the zone's own patrol takes over
				if (Z.vault_said or 0) < 12 then
					Z.vault_said = (Z.vault_said or 0) + 1
					if LOGS then log_(string.format("vault patrol: %s (%s, after %.0f s, %d places)", not on and "over" or sees and "he sees her, the game's police AI takes over" or "he does not get there, back to the others",
						string.format("%.0f, %.0f, %.1f", x, y, z), V.t, V.seen)) end
				end
				continue
			end
			n += 1
			V.t += step
			if (x - V.x) ^ 2 + (y - V.y) ^ 2 < 4.0 and math.abs(z + 0.2) < 1.8 then
				V.wait += step
				if V.wait >= 4.0 then
					V.seen, V.fails, V.n = V.seen + 1, 0, V.n % places + 1
					vault_go(O, 1.0)
				end
			else
				V.still = V.px and (x - V.px) ^ 2 + (y - V.py) ^ 2 < 0.2 and V.still + step or 0.0
				if V.still >= 7.0 then -- something holds him up: another place
					V.fails, V.n = V.fails + 1, V.n % places + 1
					vault_go(O, V.seen > 0 and 1.0 or 2.0)
				end
			end
			V.px, V.py = x, y
		elseif not sees and nat(SLOW.N_IN_VEHICLE, O.ped, false) ~= true then
			local far = math.sqrt((x + 967.0) ^ 2 + (y + 1240.0) ^ 2)
			if far < best_d then best, best_d = O, far end
		end
	end
	if best and n < want then -- one at a time
		best.vault = { n = (Z.vault_next or 0) % #Squad.VAULT + 1, t = 0.0, seen = 0, fails = 0, still = 0.0, wait = 0.0 }
		Z.vault_next = (Z.vault_next or 0) + 2
		vault_go(best, 2.0)
		if (Z.vault_said or 0) < 12 then
			Z.vault_said = (Z.vault_said or 0) + 1
			if LOGS then log_(string.format("vault patrol: an officer goes down, %.0f m to go (%d of %d)", best_d, n + 1, want)) end
		end
	end
end

require("ZED_Core/ZED_SquadMoves")(Squad, { pursue = officer_pursue, stars = stars_for, exists = zone_entity_exists, unseen = unseen, arm = cop_arm_tick, poll = tracked_poll, model = marksman_model }) -- the elevator to the roof, flash grenades

-- THE HUNT, big bank only (zone_big_hunt, as wished by the user 2026-12-31): from its alarm on until ALL her stars are gone our units stay after her,
-- wherever she goes, next to the game's own police. Who falls is replaced (zone_big_again), who is left behind too (LEFT_AGAIN), and as soon as she is
-- FAR from the bank the new ones start on a road near her, out of her view, and go straight after her.
-- Z.hunt = true while it lasts, false when it is over (a star she gets later for something else does not start it again; a new alarm does).
-- Z.far = where she is, while that is far from the bank.
local FAR, LEFT, LEFT_AGAIN = 150.0, 400.0, 10.0 -- metres from the bank, metres behind her, seconds
local function big_hunt(Z: any, player_ped: any, step: number): ()
	if Z.i ~= 99 or Z.no_more then return end
	local x, y, z = nil :: any, nil :: any, nil :: any
	if player_ped and zone_entity_exists(player_ped) then x, y, z = nat(N.GET_ENTITY_COORDS, player_ped, true) end
	local wanted = type(x) == "number" and CFG.zone_player_engage and tonumber(nat(N.GET_WANTED, player_ped)) or 0
	if CFG.zone_big_hunt == false then -- as before: only near the bank
		Z.hunt, Z.far = wanted > 0 and (x - Z.x) ^ 2 + (y - Z.y) ^ 2 <= 300.0 * 300.0, nil
		return
	end
	if wanted > 0 then
		Z.hunt_clear = 0.0
		if not Z.retreating and Z.hunt ~= true then
			Z.hunt = true
			if LOGS then log_("big bank: the hunt is on, our units stay after her until her stars are gone") end
		end
	elseif Z.hunt then
		Z.hunt_clear = (Z.hunt_clear or 0.0) + step -- the game can drop the stars for a moment
		if Z.hunt_clear >= (tonumber(CFG.zone_pursuit_stars_clear_seconds) or 8.0) then
			Z.hunt = false
			if LOGS then log_("big bank: her stars are gone, the hunt is over") end
		end
	end
	local far = Z.hunt == true and wanted > 0 and (x - Z.x) ^ 2 + (y - Z.y) ^ 2 > FAR * FAR
	Z.far = far and { x = x, y = y, z = z } or nil
	if not far or not Z.marks then return end
	Z.left_look = (Z.left_look or 0.0) - step
	if Z.left_look > 0.0 then return end
	Z.left_look = 1.0
	local n, cars = 0, {}
	for idx = #(Z.officers or {}), 1, -1 do
		local O = Z.officers[idx]
		if not O.down and zone_entity_exists(O.ped) and not (Z.spawn_state and Z.spawn_state.vehicle == O.vehicle) and metres_from_her(O.ped) > LEFT and unseen(O.ped, LEFT) then
			if O.partner_rec then O.partner_rec.partner, O.partner_rec.leader = false, nil end
			if Z.marks[O.ped] then
				Z.marks[O.ped] = nil
				table.insert(Z.marks_wait, LEFT_AGAIN)
			end
			if O.vehicle then cars[O.vehicle] = true end
			Squad.erase(O.ped)
			table.remove(Z.officers, idx)
			n += 1
		end
	end
	if n == 0 then return end
	for idx = #(Z.cruisers or {}), 1, -1 do
		local car, used = Z.cruisers[idx], false
		for _, O in ipairs(Z.officers) do used = used or O.vehicle == car and not O.down end
		if cars[car] and not used and unseen(car, 100.0) then
			if Z.mark_cars then Z.mark_cars[car] = nil end
			Squad.erase(car)
			table.remove(Z.cruisers, idx)
		end
	end
	if LOGS then log_(string.format("big bank: %d officer(s) more than %.0f m behind her, others take over near her in %.0f s", n, LEFT, LEFT_AGAIN)) end
end
-- A road near her for a car that joins the hunt: 110 to 230 m away and out of her view. x, y, z, heading (towards her along the road); nil = none now
function Squad.road_near_her(Z: any): (number?, number?, number?, number?)
	local at = Z.far
	if not at then return nil end
	for _ = 1, 8 do -- eight tries a time, the next ones go on from there
		Z.road_n = (Z.road_n or math.random(0, 23)) + 1
		local a, r = Z.road_n * 2.399963, 130.0 + (Z.road_n % 3) * 40.0 -- the golden angle: spread all around her
		local pos, heading = buffer.create(16), buffer.create(4)
		local ok, found = pcall(ncall, Squad.N_GET_CLOSEST_VEHICLE_NODE[1], Squad.N_GET_CLOSEST_VEHICLE_NODE[2],
			at.x + math.cos(a) * r, at.y + math.sin(a) * r, at.z, pos, heading, 1, 3.0, 0)
		if ok and found == true then
			local x, y, z = buffer.readf32(pos, 0), buffer.readf32(pos, 4), buffer.readf32(pos, 8)
			local d = math.sqrt((x - at.x) ^ 2 + (y - at.y) ^ 2)
			if d >= 90.0 and d <= 260.0 and not Squad.in_view(x, y, z, 6.0) then
				local h = buffer.readf32(heading, 0)
				if -math.sin(h) * (at.x - x) + math.cos(h) * (at.y - y) < 0 then h += math.pi end -- the road goes both ways
				return x, y, z, math.atan2(math.sin(h), math.cos(h))
			end
		end
	end
	return nil
end

local function zone_retreat_tick(Z: any, player_ped: any, step: number): boolean
	if not Z or not Z.retreating then return false end
	big_hunt(Z, player_ped, math.max(0.0, tonumber(step) or 0.0))
	Z.retreat_elapsed = (Z.retreat_elapsed or 0.0) + math.max(0.0, tonumber(step) or 0.0)
	local px, py, pz = nil, nil, nil
	if player_ped and zone_entity_exists(player_ped) then px, py, pz = nat(N.GET_ENTITY_COORDS, player_ped, true) end
	-- the chase goes on after the red zone: nobody called this here, so there were no more chase orders and no radio (vise.log, build .207)
	Squad.drive_tick(Z, player_ped, math.max(0.0, tonumber(step) or 0.0))
	local threshold = math.max(100.0, tonumber(CFG.zone_despawn_distance) or 450.0)
	-- Ground responders have a shorter cleanup radius than the helicopter.
	local cruiser_threshold = math.max(50.0, tonumber(CFG.zone_cruiser_despawn_distance) or 175.0)
	local function distance_from_player(entity)
		if not entity or not zone_entity_exists(entity) then return math.huge end
		local x, y, z = nat(N.GET_ENTITY_COORDS, entity, true)
		if type(x) ~= "number" or type(y) ~= "number" or type(z) ~= "number" then return 0.0 end
		if type(px) ~= "number" or type(py) ~= "number" or type(pz) ~= "number" then return 0.0 end
		return dist(x, y, z, px, py, pz)
	end
	local function delete_entity(entity)
		if entity and zone_entity_exists(entity) then
			Squad.erase(entity)
		end
	end
	local function retreat_target(entity, extra)
		local x, y, z = nat(N.GET_ENTITY_COORDS, entity, true)
		local origin_x, origin_y = px or Z.x, py or Z.y
		local dx, dy = x - origin_x, y - origin_y
		local length = math.sqrt(dx * dx + dy * dy)
		if length < 1.0 then dx, dy = x - Z.x, y - Z.y; length = math.sqrt(dx * dx + dy * dy) end
		if length < 1.0 then dx, dy, length = 1.0, 0.0, 1.0 end
		dx, dy = dx / length, dy / length

		-- A radial point can land inside a building, behind a blocked road, or
		-- somewhere the vehicle pathfinder cannot reach. Resolve the withdrawal
		-- destination onto the road graph and choose the farthest valid outward
		-- node, rather than repeatedly sending stalled cruisers to the same
		-- arbitrary off-road coordinate.
		local best_x, best_y, best_z, best_distance = nil, nil, nil, -1.0
		local current_player_distance = distance_from_player(entity)
		local distances = { 260.0, 480.0, math.max(520.0, tonumber(extra) or 650.0) }
		for _, distance in ipairs(distances) do
			local qx, qy = origin_x + dx * distance, origin_y + dy * distance
			local pos, heading = buffer.create(16), buffer.create(4)
			local ok, found = pcall(ncall,
				Squad.N_GET_CLOSEST_VEHICLE_NODE[1], Squad.N_GET_CLOSEST_VEHICLE_NODE[2],
				qx, qy, z, pos, heading, 1, 3.0, 0)
			if ok and found == true then
				local nx, ny, nz = buffer.readf32(pos, 0), buffer.readf32(pos, 4), buffer.readf32(pos, 8)
				local player_distance = dist(nx, ny, nz, origin_x, origin_y, pz or z)
				local vehicle_distance = dist(nx, ny, nz, x, y, z)
				if player_distance >= current_player_distance + 80.0 and vehicle_distance >= 60.0
					and player_distance > best_distance then
					best_x, best_y, best_z, best_distance = nx, ny, nz, player_distance
				end
			end
		end
		if best_x then
			return best_x, best_y, best_z
		end
		-- Keep the old radial fallback if the native road-node lookup fails.
		return x + dx * (tonumber(extra) or 650.0), y + dy * (tonumber(extra) or 650.0), z
	end
	-- Seat state independent of handle-string equality. PED::IS_PED_IN_VEHICLE
	-- (h,h,b,b,b->b) and VEHICLE::IS_VEHICLE_SEAT_FREE (h,i32->b) are both
	-- disasm-verified for GTA VI 1.0.2.1 in the VISE natives table. Returns
	-- (ped_inside_cruiser, cruiser_driver_seat_taken) or (false, false).
	local function native_seat_state(O: any): (boolean, boolean)
		local in_ok, inside = pcall(ncall, "PED::IS_PED_IN_VEHICLE", "h,h,b,b,b->b",
			O.ped, O.vehicle, false, false, false)
		if not (in_ok and inside == true) then return false, false end
		local free_ok, free = pcall(ncall, "VEHICLE::IS_VEHICLE_SEAT_FREE", "h,i32->b", O.vehicle, -1)
		return true, free_ok and free == false
	end
	local pending = false
	-- LAST RESORT: nobody has been after her for zone_leave_timeout seconds and somebody still has not got away (blocked, stuck, no way to the
	-- car): he and his cruiser are taken away as soon as she does not look and is 40 m or more away.
	local overdue = (Z.home_t or 0.0) >= math.max(20.0, tonumber(CFG.zone_leave_timeout) or 120.0)
	local busy = false
	for idx = #(Z.officers or {}), 1, -1 do
		local O = Z.officers[idx]
		if zone_entity_exists(O.ped) and officer_down(Z, O, math.max(0.0, tonumber(step) or 0.0)) then
			O.pursuing = false
			if O.partner_rec then O.partner_rec.partner, O.partner_rec.leader = false, nil end -- his partner takes the wheel
			if not rides(O.ped) and (O.down_t >= 10.0 and distance_from_player(O.ped) >= cruiser_threshold or (O.down_t >= 60.0 and unseen(O.ped, 40.0))) then
				delete_entity(O.ped)
				table.remove(Z.officers, idx)
				if LOGS then log_("clean-up: officer who was down taken away; bank=" .. tostring(Z.i)) end
			else
				pending = true
			end
			continue
		end
		if overdue and O.pursuing ~= true and zone_entity_exists(O.ped) and unseen(O.ped, 40.0)
			and (not zone_entity_exists(O.vehicle) or unseen(O.vehicle, 40.0)) then
			delete_entity(O.ped)
			table.remove(Z.officers, idx)
			if LOGS then log_(string.format("clean-up: officer did not get away in %.0f s, taken away out of her sight; bank=%s", Z.home_t, tostring(Z.i))) end
			continue
		end
		if Squad.lies(O) then pending = true continue end -- wounded: he cannot go home
		local officer_exists = zone_entity_exists(O.ped)
		local vehicle_exists = zone_entity_exists(O.vehicle)
		local officer_distance = officer_exists and distance_from_player(O.ped) or math.huge
		-- LIVE PURSUIT OVERRIDE: as long as she is wanted, the end of the red zone ends nothing: the officer stays with the game's police AI, with or
		-- without sight of her (searching is the game's business). He goes home when the stars have been gone for zone_pursuit_stars_clear_seconds,
		-- or when she has left him further behind than zone_despawn_distance.
		local pursuing = false
		if officer_exists and px ~= nil and player_ped then
			local wanted_now = CFG.zone_player_engage and tonumber(nat(N.GET_WANTED, player_ped)) or 0
			if wanted_now > 0 and officer_distance < threshold then
				O.pursuit_lost = 0.0
				if not O.pursuit_engaged then
					-- one who is after her already keeps his task, the others get it now
					if O.phase == "combat" or officer_pursue(Z, O, player_ped, "the red zone is over, she is still wanted") then
						O.pursuit_engaged = true
						-- Drop any half-finished withdrawal so it restarts clean afterwards.
						O.retreat_boarding, O.retreat_walking, O.retreat_driving = false, false, false
						O.retreat_boarding_attempts, O.retreat_target_x = 0, nil
					end
				end
				pursuing = O.pursuit_engaged == true
			elseif wanted_now == 0 and O.pursuit_engaged then
				O.pursuit_lost = (O.pursuit_lost or 0.0) + math.max(0.0, tonumber(step) or 0.0)
				pursuing = (O.pursuit_lost or 0.0) < (tonumber(CFG.zone_pursuit_stars_clear_seconds) or 8.0)
			end
			if O.pursuit_engaged and not pursuing then
				-- Pursuit over: resume the normal evacuation from scratch.
				O.pursuit_engaged, O.pursuit_lost = false, 0.0
				O.retreat_timer, O.retreat_boarding_timer = 0.0, 0.0
				O.phase = "patrol" -- a new pursuit needs a new hand-over
				nat(N.CLEAR_TASKS_SOFT, O.ped, true, false) -- also for a backup officer who is already back in his seat
				if LOGS then log_("pursuit ended; officer resumes withdrawal; bank=" .. tostring(Z.i)) end
			end
		end
		O.pursuing = pursuing
		busy = busy or pursuing
		-- Do not apply the 175m cleanup to a responder who has not boarded yet:
		-- the player may be far from the bank, making the spawned cruiser appear
		-- outside the cleanup radius before the natural enter-vehicle task finishes.
		-- Keep the pair alive through boarding; cleanup becomes eligible after a
		-- confirmed withdrawal drive, the on-foot fallback, or vehicle loss.
		local cleanup_ready = O.retreat_driving == true or O.retreat_walking == true or not vehicle_exists
		if not officer_exists or (officer_distance >= cruiser_threshold and cleanup_ready and not pursuing) then
			delete_entity(O.ped)
			table.remove(Z.officers, idx)
			if LOGS then log_(string.format("withdrawing cruiser driver despawned beyond %.0fm from player; bank=%d", cruiser_threshold, Z.i)) end
		elseif pursuing then
			pending = true
			O.retreat_task = true
		elseif O.partner then
			-- Backup officer during the withdrawal: climb back into the passenger seat
			-- (natural enter task, retried every 7 s), then ride out with the lead; if the
			-- cruiser is gone or 20 s pass without success, walk away on foot.
			pending = true
			O.retreat_timer = (O.retreat_timer or 0.0) + math.max(0.0, tonumber(step) or 0.0)
			O.retreat_boarding_timer = (O.retreat_boarding_timer or 0.0) + math.max(0.0, tonumber(step) or 0.0)
			local lead = O.leader
			O.retreat_driving = lead ~= nil and lead.retreat_driving == true
			local inside = false
			if vehicle_exists then
				local in_ok, is_in = pcall(ncall, "PED::IS_PED_IN_VEHICLE", "h,h,b,b,b->b", O.ped, O.vehicle, false, false, false)
				inside = in_ok and is_in == true
			end
			O.seated = inside
			if inside then
				O.retreat_boarding = false
			elseif vehicle_exists and not O.retreat_walking and O.retreat_timer < 20.0 then
				if not O.retreat_boarding or O.retreat_boarding_timer >= 7.0 then
					local e_ok = pcall(ncall, "TASK::TASK_ENTER_VEHICLE", "h,h,i32,i32,f32,i32->", O.ped, O.vehicle, 8000, 0, 2.0, 0)
					O.retreat_boarding, O.retreat_boarding_timer = e_ok, 0.0
				end
			elseif not O.retreat_walking then
				local tx, ty, tz = retreat_target(O.ped, 500.0)
				local w_ok = pcall(ncall, "TASK::TASK_GO_STRAIGHT_TO_COORD", "h,f32,f32,f32,f32,i32,f32->", O.ped, tx, ty, tz, 2.5, -1, 0.0)
				O.retreat_walking = w_ok
				if LOGS then log_("backup officer withdrawal on foot; bank=" .. tostring(Z.i)) end
			end
			O.retreat_task = true
		else
			pending = true
			O.retreat_timer = (O.retreat_timer or 0.0) + math.max(0.0, tonumber(step) or 0.0)
			-- IS_PED_IN_ANY_VEHICLE is not enough here: it can be true for a
			-- passenger or for an officer who entered a different traffic vehicle.
			-- Confirm this officer is in THIS tracked cruiser and occupies its driver seat.
			local in_vehicle = false
			if zone_entity_exists(O.vehicle) and zone_entity_exists(O.ped) then
				local vehicle_ok, ped_vehicle = pcall(ncall,
					"PED::GET_VEHICLE_PED_IS_USING", "h,b->h", O.ped, false)
				local driver_ok, driver_ped = pcall(ncall,
					"VEHICLE::GET_PED_IN_VEHICLE_SEAT", "h,i32->h", O.vehicle, -1)
				in_vehicle = vehicle_ok and driver_ok and ped_vehicle == O.vehicle and driver_ped == O.ped
				if not in_vehicle then
					-- Handle-string comparison can miss an officer who really is at the wheel.
					local inside, seat_taken = native_seat_state(O)
					if inside and seat_taken then
						in_vehicle = true
						if not O.retreat_seat_fallback_logged then
							O.retreat_seat_fallback_logged = true
							if LOGS then log_(string.format("cruiser withdrawal: driver confirmed by native seat check (handle compare failed: vehicle_ok=%s driver_ok=%s); bank=%d",
								tostring(vehicle_ok), tostring(driver_ok), Z.i)) end
						end
					end
				end
				if vehicle_ok and ped_vehicle == O.vehicle and not driver_ok and not O.retreat_driver_check_warning then
					O.retreat_driver_check_warning = true
					if LOGS then log_("cruiser withdrawal: driver-seat verification unavailable; holding evacuation until confirmed; bank=" .. tostring(Z.i)) end
				elseif driver_ok then
					O.retreat_driver_check_warning = false
				end
				if ped_vehicle == O.vehicle and driver_ok and driver_ped ~= O.ped and not O.retreat_seat_warning then
					O.retreat_seat_warning = true
					if LOGS then log_("cruiser withdrawal: officer is in the tracked cruiser but not the driver seat; bank=" .. tostring(Z.i)) end
				elseif vehicle_ok and ped_vehicle ~= O.vehicle and not O.retreat_vehicle_warning then
					O.retreat_vehicle_warning = true
					if LOGS then log_("cruiser withdrawal: officer is not inside the tracked cruiser; boarding task required; bank=" .. tostring(Z.i)) end
				end
			end
			if in_vehicle then
				O.retreat_boarding, O.retreat_boarding_timer, O.retreat_walking, O.retreat_boarding_attempted = false, 0.0, false, false
				-- A successful native call only means the task was accepted; it does
				-- not prove the cruiser is moving. Track real speed and displacement.
				local delta = math.max(0.0, tonumber(step) or 0.0)
				O.retreat_drive_retry = (O.retreat_drive_retry or 0.0) + delta
				O.retreat_route_retry_cooldown = math.max(0.0, (O.retreat_route_retry_cooldown or 0.0) - delta)
				O.retreat_progress_sample_timer = (O.retreat_progress_sample_timer or 0.0) + delta
				local vx, vy, vz = nat(N.GET_ENTITY_COORDS, O.vehicle, true)
				local speed_ok, speed = pcall(ncall,
					SLOW.N_GET_ENTITY_SPEED[1], SLOW.N_GET_ENTITY_SPEED[2], O.vehicle)
				local actual_speed = speed_ok and tonumber(speed) or 0.0
				if actual_speed < 0.5 then
					O.retreat_stationary_timer = (O.retreat_stationary_timer or 0.0) + delta
				else
					O.retreat_stationary_timer = 0.0
					if actual_speed > 3.0 then O.retreat_stationary_count = 0 end
				end
				local player_distance = distance_from_player(O.vehicle)
				-- Hold one road-node destination for the whole withdrawal. Comparing
				-- player distance frame-to-frame was defective: a 3m change in one
				-- frame is virtually impossible, so every cruiser looked stuck and
				-- had its active drive task repeatedly replaced.
				-- Wait (up to 12 s) for the backup officer to climb back in before driving off.
				local Pr = O.partner_rec
				if Pr and not Pr.seated and not Pr.retreat_walking and zone_entity_exists(Pr.ped) and (O.retreat_hold or 0.0) < (tonumber(CFG.zone_partner_board_wait) or 12.0) then
					O.retreat_hold = (O.retreat_hold or 0.0) + delta
					O.retreat_driving = false
					O.retreat_task = true
					continue
				end
				local tx, ty, tz = O.retreat_target_x, O.retreat_target_y, O.retreat_target_z
				if type(tx) ~= "number" or type(ty) ~= "number" or type(tz) ~= "number" then
					tx, ty, tz = retreat_target(O.vehicle, 700.0)
					O.retreat_target_x, O.retreat_target_y, O.retreat_target_z = tx, ty, tz
					O.retreat_last_target_distance = dist(vx, vy, vz, tx, ty, tz)
					O.retreat_progress_sample_timer = 0.0
				end
				local target_distance = dist(vx, vy, vz, tx, ty, tz)
				if O.retreat_progress_sample_timer >= 2.0 then
					local previous = tonumber(O.retreat_last_target_distance)
					if previous and target_distance <= previous - 4.0 then
						O.retreat_progress_timer = 0.0
					else
						O.retreat_progress_timer = (O.retreat_progress_timer or 0.0) + O.retreat_progress_sample_timer
					end
					O.retreat_last_target_distance = target_distance
					O.retreat_progress_sample_timer = 0.0
				end
				-- Once the cruiser reaches its current road node, or makes no
				-- meaningful progress for eight seconds, choose a new outward node.
				local reached_target = target_distance <= 28.0
				local stuck = (O.retreat_progress_timer or 0.0) >= 8.0
				local stationary = (O.retreat_stationary_timer or 0.0) >= 3.0
				O.retreat_reverse_t = math.max(0.0, (O.retreat_reverse_t or 0.0) - delta)
				if O.retreat_reverse_t > 0.0 then
					-- Backing out of a wedge: let the reverse task run; re-route when it ends.
					O.retreat_driving = false
					O.retreat_route_retry_cooldown = 0.0
				elseif (O.retreat_stationary_count or 0) >= 4 and (O.retreat_reverse_tries or 0) < 3 then
					-- Route reissues and new nodes did not free the cruiser: reverse out.
					-- TASK_VEHICLE_DRIVE_TO_COORD mode 2 = reverse (VISE re-docs: auto-ORs DF_DriveInReverse).
					O.retreat_stationary_count = 0
					O.retreat_reverse_tries = (O.retreat_reverse_tries or 0) + 1
					local bx, by, bz = nat(N.OFFSET_IN_WORLD, O.vehicle, 0.0, -14.0, 0.0)
					if type(bx) == "number" then
						local r_ok, r_res = pcall(ncall, Squad.N_TASK_VEH_DRIVE[1], Squad.N_TASK_VEH_DRIVE[2],
							O.ped, O.vehicle, bx, by, bz, 6.0, 2, O.vehicle_model or 0x4A107770FE63D53A,
							CFG.zone_cruiser_driving_style or 786740, 2.0, -1.0)
						O.retreat_reverse_t = 3.0
						O.retreat_stationary_timer = 0.0
						if LOGS then log_(string.format("cruiser withdrawal: wedged; reversing out (try %d, accepted=%s); bank=%d",
							O.retreat_reverse_tries, tostring(r_ok and r_res ~= false), Z.i)) end
					end
				elseif (not O.retreat_driving and O.retreat_route_retry_cooldown <= 0.0)
					or stationary or stuck or reached_target then
					-- Reissue the same route after a short stationary stall. Only
					-- choose a new road node after the longer no-progress timeout.
					if stationary then O.retreat_stationary_count = (O.retreat_stationary_count or 0) + 1 end
					-- A cruiser still motionless after two reissues is blocked: pick a new node.
					if stuck or reached_target or (O.retreat_stationary_count or 0) == 2 then
						if stuck or reached_target then O.retreat_stationary_count = 0 end
						tx, ty, tz = retreat_target(O.vehicle, 900.0)
						O.retreat_target_x, O.retreat_target_y, O.retreat_target_z = tx, ty, tz
					end
					local engine_ok, engine_result = pcall(ncall,
						Squad.N_SET_VEHICLE_ENGINE_ON[1], Squad.N_SET_VEHICLE_ENGINE_ON[2],
						O.vehicle, true, true, false)
					local call_ok, drive_result = pcall(ncall, Squad.N_TASK_VEH_DRIVE[1], Squad.N_TASK_VEH_DRIVE[2],
						O.ped, O.vehicle, tx, ty, tz, CFG.zone_cruiser_speed or 45.0, 1, O.vehicle_model or 0x4A107770FE63D53A,
						CFG.zone_cruiser_driving_style or 786740, 2.0, -1.0)
					local accepted = call_ok and drive_result ~= false
					O.retreat_driving = accepted
					O.retreat_route_retry_cooldown = accepted and 0.0 or 1.5
					O.retreat_drive_retry = 0.0
					O.retreat_stationary_timer = 0.0
					O.retreat_progress_timer = 0.0
					O.retreat_progress_sample_timer = 0.0
					O.retreat_last_target_distance = dist(vx, vy, vz, tx, ty, tz)
					if LOGS then log_("cruiser withdrawal route " .. (accepted and "issued" or ("failed: " .. tostring(drive_result)))
						.. string.format("; bank=%d speed=%.2fm/s stationary=%s stuck=%s engine=%s target=%.1fm",
							Z.i, actual_speed, tostring(stationary), tostring(stuck), tostring(engine_ok and engine_result ~= false), O.retreat_last_target_distance)) end
				elseif O.retreat_drive_retry >= 5.0 then
					O.retreat_drive_retry = 0.0
					if LOGS then log_(string.format("cruiser withdrawal movement bank=%d speed=%.2fm/s player_distance=%.1fm target_distance=%.1fm",
						Z.i, actual_speed, player_distance, target_distance)) end
				end
			else
				O.retreat_driving = false
				O.retreat_boarding_timer = (O.retreat_boarding_timer or 0.0) + math.max(0.0, tonumber(step) or 0.0)
				if zone_entity_exists(O.vehicle) and zone_entity_exists(O.ped) then
					-- Match the proven pre-merge boarding lifecycle: let GTA's
					-- enter-vehicle task play naturally. Never teleport or instantly
					-- clear the officer's task; reissuing too often resets the animation.
					local vehicle_ok, ped_vehicle = pcall(ncall,
						"PED::GET_VEHICLE_PED_IS_USING", "h,b->h", O.ped, false)
					local driver_ok, driver_ped = pcall(ncall,
						"VEHICLE::GET_PED_IN_VEHICLE_SEAT", "h,i32->h", O.vehicle, -1)
					local seated_in_cruiser = vehicle_ok and ped_vehicle == O.vehicle
					local confirmed_driver = seated_in_cruiser and driver_ok and driver_ped == O.ped
					if not confirmed_driver then
						local inside, seat_taken = native_seat_state(O)
						if inside then
							seated_in_cruiser = true
							-- Only one officer is assigned to each cruiser, so an occupied
							-- driver seat with this officer inside is this officer.
							if seat_taken then confirmed_driver = true end
						end
					end
					if confirmed_driver then
						O.retreat_boarding, O.retreat_boarding_timer = false, 0.0
						O.retreat_boarding_attempts = 0
						O.retreat_passenger_exit_issued = false
					elseif seated_in_cruiser and driver_ok and driver_ped ~= O.ped then
						-- The officer entered the assigned cruiser as a passenger.
						-- Exit normally, then retry the driver's seat.
						if not O.retreat_passenger_exit_issued or O.retreat_boarding_timer >= 2.0 then
							local leave_ok = pcall(ncall,
								"TASK::TASK_LEAVE_VEHICLE", "h,h,i32->", O.ped, O.vehicle, 0)
							if not leave_ok then
								leave_ok = pcall(ncall,
									Squad.N_TASK_LEAVE_ANY_VEHICLE[1], Squad.N_TASK_LEAVE_ANY_VEHICLE[2], O.ped, 0, 0)
							end
							O.retreat_passenger_exit_issued = leave_ok
							O.retreat_boarding_timer = 0.0
						end
					elseif not seated_in_cruiser then
						-- Six-argument GTA VI task. Allow seven seconds for the
						-- approach + door/seat animation before retrying.
						-- Issue once, then give the task a 3 s grace window before the
						-- activity query may declare it dead (a task started this frame is
						-- not reliably reported active yet). Reissuing every frame
						-- restarted the animation and officers never boarded.
						if (O.retreat_boarding_attempts or 0) >= 3 and not O.retreat_stall_logged then
							O.retreat_stall_logged = true
							if LOGS then log_(string.format("cruiser withdrawal: boarding stalled; vehicle_ok=%s same_vehicle=%s driver_ok=%s task160=%s bank=%d",
								tostring(vehicle_ok), tostring(vehicle_ok and ped_vehicle == O.vehicle),
								tostring(driver_ok), tostring(O.retreat_boarding), Z.i)) end
						end
						local first_issue = (O.retreat_boarding_attempts or 0) == 0
						if first_issue or O.retreat_boarding_timer >= (O.retreat_boarding and 7.0 or 3.0) then
							local enter_ok, enter_result = pcall(ncall,
								"TASK::TASK_ENTER_VEHICLE", "h,h,i32,i32,f32,i32->",
								O.ped, O.vehicle, 8000, -1, 2.0, 0)
							O.retreat_boarding = enter_ok and enter_result ~= false
							O.retreat_boarding_timer = 0.0
							O.retreat_boarding_attempts = (O.retreat_boarding_attempts or 0) + 1
							if LOGS then log_("cruiser withdrawal boarding "
								.. (O.retreat_boarding and "task issued" or ("failed: " .. tostring(enter_result)))
								.. string.format("; bank=%d attempt=%d", Z.i, O.retreat_boarding_attempts)) end
						end
						-- The native task call returning successfully only means GTA accepted
						-- the request. It does NOT mean the enter-vehicle task is still
						-- active. Check task 160 (enter vehicle) before deciding whether
						-- to keep waiting; otherwise an accepted-but-aborted task leaves
						-- retreat_boarding=true forever and suppresses the stable fallback.
						-- (PED::GET_IS_TASK_ACTIVE is not a name VISE knows; it always failed and this check did the work.)
						local task_query_ok, enter_task_active = pcall(ncall,
							"PED::IS_PED_GETTING_INTO_A_VEHICLE", "h->b", O.ped)
						if task_query_ok then
							O.retreat_boarding = enter_task_active == true or O.retreat_boarding_timer < 3.0
					elseif not O.retreat_task_query_warning then
						O.retreat_task_query_warning = true
						if LOGS then log_("cruiser withdrawal: enter-task activity query unavailable; 20s fallback will prevent a stranded officer; bank=" .. tostring(Z.i)) end
					end
					-- After 20 seconds, only keep waiting if GTA confirms that the
					-- boarding task is genuinely active. Never warp or force-seat.
					if O.retreat_timer >= 20.0 and (not task_query_ok or enter_task_active ~= true)
						and not O.retreat_walking then
							local tx, ty, tz = retreat_target(O.ped, 500.0)
							local walk_ok, walk_err = pcall(ncall,
								"TASK::TASK_GO_STRAIGHT_TO_COORD", "h,f32,f32,f32,f32,i32,f32->",
								O.ped, tx, ty, tz, 2.5, -1, 0.0)
							O.retreat_walking = walk_ok and walk_err ~= false
							O.retreat_boarding = false
							if LOGS then log_("officer withdrawal on-foot task "
								.. (O.retreat_walking and "issued after inactive boarding task" or ("failed: " .. tostring(walk_err)))
								.. "; bank=" .. tostring(Z.i)) end
						end
					end
				else
					-- If the assigned cruiser no longer exists, do not strand the
					-- officer: evacuate on foot so the existing ped cleanup can finish.
					if not O.retreat_walking then
						local tx, ty, tz = retreat_target(O.ped, 500.0)
						local walk_ok, walk_err = pcall(ncall, "TASK::TASK_GO_STRAIGHT_TO_COORD",
							"h,f32,f32,f32,f32,i32,f32->", O.ped, tx, ty, tz, 2.5, -1, 0.0)
						O.retreat_walking = walk_ok and walk_err ~= false
						if LOGS then log_("cruiser unavailable; officer on-foot evacuation "
							.. (O.retreat_walking and "issued" or ("failed: " .. tostring(walk_err))) .. "; bank=" .. tostring(Z.i)) end
					end
				end
			end
			O.retreat_task = true
		end
	end
	for idx = #(Z.cruisers or {}), 1, -1 do
		local vehicle = Z.cruisers[idx]
		local vehicle_exists = zone_entity_exists(vehicle)
		local vehicle_distance = vehicle_exists and distance_from_player(vehicle) or math.huge
		local boarding_in_progress = false
		for _, O in ipairs(Z.officers or {}) do
			if O.vehicle == vehicle and zone_entity_exists(O.ped) and not O.down
				and (O.pursuing == true or (O.retreat_driving ~= true and O.retreat_walking ~= true)) then
				boarding_in_progress = true
				break
			end
		end
		-- A distant spawn is not an evacuated cruiser. Never delete its vehicle
		-- while its assigned officer is still approaching/boarding it.
		if not vehicle_exists or (vehicle_distance >= cruiser_threshold and not boarding_in_progress)
			or (overdue and not boarding_in_progress and unseen(vehicle, 40.0)) then
			delete_entity(vehicle)
			table.remove(Z.cruisers, idx)
			if LOGS then log_(string.format("withdrawing cruiser despawned beyond %.0fm from player; bank=%d", cruiser_threshold, Z.i)) end
		else
			pending = true
		end
	end
	for idx = #(Z.cops or {}), 1, -1 do
		local ped = Z.cops[idx]
		local assigned = false
		for _, O in ipairs(Z.officers or {}) do assigned = assigned or O.ped == ped end
		if not zone_entity_exists(ped) or distance_from_player(ped) >= threshold
			or (not assigned and (overdue or Squad.down(ped)) and not rides(ped) and unseen(ped, 40.0)) then
			delete_entity(ped); table.remove(Z.cops, idx)
		else
			pending = true
		end
	end
	local H = Z.helicopter
	if Squad.heli_wrecks(Z, math.max(0.0, tonumber(step) or 0.0)) then pending = true end
	-- Shot down and she still has stars: ONE more comes after the red zone too, as long as she is near the bank.
	local again = CFG.zone_helicopter_enabled and CFG.zone_player_engage and px ~= nil and (tonumber(nat(N.GET_WANTED, player_ped)) or 0) > 0
		and (Z.i == 99 and Z.hunt == true and not Z.no_more or (px - Z.x) ^ 2 + (py - Z.y) ^ 2 <= 300.0 * 300.0)
	local always = Z.i == 99 and Z.hunt == true -- the big bank: a new one every time, wherever she is, as long as the hunt is on
	if not H and again and (always or Z.wreck_seen and not Z.heli_again) then
		pending = true
		Squad.heli_tick(Z, player_ped, step) -- counts the seconds down, then asks for it
		if Z.helicopter then Z.heli_again = true end
		H = nil
	elseif H and again and (always or Z.heli_again) and (not H.vehicle or not H.pilot) then
		pending = true
		Squad.heli_tick(Z, player_ped, step) -- on its way in
		H = nil
	end
	if H and (not H.vehicle or not H.pilot) then
		Squad.heli_delete(H) -- it had not even taken off yet
		Z.helicopter, H = nil, nil
	end
	if H then
		if zone_entity_exists(H.vehicle) and Squad.heli_down(Z, H, math.max(0.0, tonumber(step) or 0.0)) then
			pending = true
		elseif not zone_entity_exists(H.vehicle) or distance_from_player(H.vehicle) >= threshold
			or (overdue and H.retreat_task and unseen(H.vehicle, 100.0)) then
			delete_entity(H.pilot)
			Squad.gunners_gone(H)
			delete_entity(H.vehicle)
			if H.map_blip and H.map_blip > 0 then Squad.blip_away(H.map_blip) end
			Z.helicopter = nil
			if Z.i == 99 then Z.helicopter_cooldown = Squad.heli_again(Z) end
			if LOGS then log_(string.format("withdrawing helicopter despawned beyond %.0fm from player; bank=%d", threshold, Z.i)) end
		else
			pending = true
			-- The end of the red zone does not end a live pursuit: while she is wanted (plus 8 s) everything goes on as in the active zone.
			local wanted_now = px ~= nil and CFG.zone_player_engage and tonumber(nat(N.GET_WANTED, player_ped)) or 0
			local keep_chasing = H.pilot ~= nil and zone_entity_exists(H.pilot)
				and (wanted_now > 0 or (H.spotted == true and (tonumber(H.wanted_lost_timer) or 0.0) < 8.0))
			if keep_chasing then
				busy = true
				if H.retreat_task then H.retreat_task, H.flight_mode = nil, nil end -- was on the way home
				Squad.heli_tick(Z, player_ped, step)
			else
				Squad.heli_mark(Z, H, player_ped, step)
				Squad.heli_black(H, Z.i, math.max(0.0, tonumber(step) or 0.0))
				H.spotted = false -- chase over: the HUD cue follows the line of sight again
			end
			if not keep_chasing and not H.retreat_task and zone_entity_exists(H.pilot) then
				pcall(ncall, "PED::SET_BLOCKING_OF_NON_TEMPORARY_EVENTS", "h,b->", H.pilot, true)
				local tx, ty, tz = retreat_target(H.vehicle, 700.0)
				local null_handle = string.rep(string.char(0), 16)
				H.retreat_task = pcall(ncall, Squad.N_TASK_HELI_MISSION[1], Squad.N_TASK_HELI_MISSION[2],
					H.pilot, H.vehicle, null_handle, null_handle, tx, ty, tz + 80.0, 4,
					CFG.zone_helicopter_speed or 20.0, 40.0, -1.0,
					math.max(80, tonumber(CFG.zone_helicopter_max_height) or 85), -1.0, 16,
					0.0, 0.0, 0.0, 0.0, 0.0, 0.0)
				if LOGS then log_("police helicopter withdrawing from expired red-zone scene; bank=" .. tostring(Z.i)) end
			end
		end
	end
	if Z.i == 99 and px ~= nil and (Z.spawn_state or not Z.no_more and Z.hunt == true) then
		pending = true
		Squad.marksmen_late(Z, player_ped, math.max(0.0, tonumber(step) or 0.0), true)
	elseif Z.i ~= 99 and px ~= nil then -- a small bank: new ones at five stars (Squad.comeback)
		Squad.marksmen_late(Z, player_ped, math.max(0.0, tonumber(step) or 0.0), true)
		if Z.again and Z.again.on or Z.spawn_state then pending = true end
	end
	Z.home_t = busy and 0.0 or (Z.home_t or 0.0) + math.max(0.0, tonumber(step) or 0.0)
	return not pending
end

-- late = the red zone is over, she is still hunted (big_hunt): only those who fell or were left behind are replaced then
-- NOBODY OF OURS APPEARS BEFORE HER EYES (as wished by the user): a car or the helicopter only comes to a place the camera does not show. First the usual
-- ring around the bank, 16 directions, three distances; when all of it is in view (she looks at the bank from far away) a road behind the camera.
-- CAMERA::IS_SPHERE_VISIBLE = is this ball inside the picture. Walls do not count: behind a house in front of her is "in view" too.
Squad.N_SPHERE_VISIBLE = { "CAMERA::IS_SPHERE_VISIBLE", "v3,f32->b" }
local function camera(): (number?, number, number, number, number)
	local cx, cy, cz = nat(N.CAM_COORD)
	local ok, _, _, yaw = pcall(nat, N.CAM_ROT, 2)
	if type(cx) ~= "number" or not ok or type(yaw) ~= "number" then return nil, 0, 0, 0, 0 end
	if math.abs(yaw) > 6.3 then yaw = math.rad(yaw) end
	return cx, cy, cz, -math.sin(yaw), math.cos(yaw) -- the last two: where it looks
end
function Squad.in_view(x: number, y: number, z: number, size: number): boolean
	local seen = nat(Squad.N_SPHERE_VISIBLE, x, y, z, size)
	if seen == true then return true end
	local cx, cy, _, fx, fy = camera()
	if not cx then return false end
	-- a reserve around the picture: she may be turning, and the car takes a moment to load
	local dx, dy = x - cx, y - cy
	local d = math.sqrt(dx * dx + dy * dy)
	return d < 1.0 or (dx * fx + dy * fy) / d > 0.5 -- less than 60 degrees from the middle of the picture
end
-- where: x, y, z and how it was found. nil = nowhere now, ask again
function Squad.hidden_spot(Z: any, angle: number, radius: number, lift: number, size: number): (number?, number?, number?, string?)
	local px, py = nat(N.GET_ENTITY_COORDS, player(), true)
	for _, far in { 1.0, 1.3, 1.6 } do
		for n = 0, 15 do
			local a = angle + (n % 2 == 0 and 1 or -1) * math.ceil(n / 2) * math.pi / 8
			local x, y, z = Z.x + math.cos(a) * radius * far, Z.y + math.sin(a) * radius * far, Z.z + lift
			local near = type(px) == "number" and (x - px) ^ 2 + (y - py) ^ 2 < 35.0 * 35.0
			if not near and not Squad.in_view(x, y, z, size) then return x, y, z, n == 0 and far == 1.0 and "usual place" or "out of her view" end
		end
	end
	local cx, cy, cz, fx, fy = camera()
	if not cx then return nil end
	for _, back in { 70.0, 100.0, 140.0 } do
		local qx, qy = cx - fx * back, cy - fy * back
		if lift > 0 then
			if not Squad.in_view(qx, qy, cz + lift, size) then return qx, qy, cz + lift, "behind her" end
		else
			local pos, heading = buffer.create(16), buffer.create(4)
			local ok, found = pcall(ncall, Squad.N_GET_CLOSEST_VEHICLE_NODE[1], Squad.N_GET_CLOSEST_VEHICLE_NODE[2], qx, qy, cz, pos, heading, 1, 3.0, 0)
			if ok and found == true then
				local x, y, z = buffer.readf32(pos, 0), buffer.readf32(pos, 4), buffer.readf32(pos, 8)
				if (x - cx) ^ 2 + (y - cy) ^ 2 >= 35.0 * 35.0 and not Squad.in_view(x, y, z, size) then return x, y, z, "a road behind her" end
			end
		end
	end
	return nil
end
-- HOW WELL THEY DRIVE (reported by the user: they cannot keep up with a fast player). Who drives where is the game's own police AI; this only makes him a better driver:
--   every officer, once:  the game's driver ability and boldness. Up to build .203 nobody had set them.
--   every car, once a second:  braking, throttle and the speed he takes corners at (1 = the game's usual, it gives careful drivers 0.8; the game sets its own at
--     times, so it is said again. Found by Kerosene, https://github.com/ACDevkit/Kerosene, MIT, src/autodrive.cpp)
--   the further behind her, the more power; next to her he has the usual power again. Only said when it changes.
Squad.N_DRIVER_TUNE = { "0x1B9C1D158B720C17", "h,f32,f32,f32->" }
Squad.GEARS = { -- metres behind her from which it counts, power in percent (MODIFY_VEHICLE_TOP_SPEED), more torque on top, corner speed
	{ from = 0.0, name = "close", power = 0.0, torque = 0.3, corner = 1.10 },
	{ from = 45.0, name = "behind", power = 20.0, torque = 0.9, corner = 1.45 },
	{ from = 120.0, name = "far behind", power = 40.0, torque = 1.6, corner = 1.55 },
}
-- FAR BEHIND AND UNSEEN (wished by the user): to catch up they take corners as no player could. From 80 m and only while she does not have the car
-- on her screen (wished by the user: she must never see those corners); as soon as she sees it, or it is within 65 m, it drives like the others again. Their power, corner speed and grip (Squad.hold_road) all change together.
--   down, hold = as in Squad.GRIP     full = m/s from which it is pressed down with all of it
Squad.FAR = { from = 80.0, back = 65.0, name = "far behind and unseen, on rails", power = 60.0, torque = 2.5, down = 3.0, hold = 25.0, full = 9.0 }
function Squad.gear_of(G: any): any return G.far and Squad.FAR or Squad.GEARS[math.max(1, G.n)] or Squad.GEARS[1] end
function Squad.set_gear(car: any, G: any): () -- its power, and how the driver takes corners
	if G.stolen then return Squad.stolen_gear(car, G) end -- she has it
	local g = Squad.gear_of(G)
	pcall(ncall, "VEHICLE::MODIFY_VEHICLE_TOP_SPEED", "h,f32->", car, math.clamp((tonumber(CFG.zone_cruiser_power_pct) or 60.0) + g.power, 0.0, 100.0) * Squad.engine(G) - 70.0 * (1.0 - Squad.engine(G)))
	Squad.set_pull(car, G)
	Squad.set_corners(car, G)
end
function Squad.set_pull(car: any, G: any): ()
	pcall(ncall, "VEHICLE::SET_VEHICLE_CHEAT_POWER_INCREASE", "h,f32->", car, (G.no_pull and 0.0 or Squad.gear_of(G).torque) * Squad.engine(G) * math.clamp(tonumber(CFG.zone_cruiser_pull) or 1.0, 0.0, 3.0))
end
function Squad.set_corners(car: any, G: any): ()
	local corner = G.far and math.clamp(tonumber(CFG.zone_far_corners) or 2.2, 1.0, 4.0) or Squad.gear_of(G).corner
	pcall(ncall, Squad.N_DRIVER_TUNE[1], Squad.N_DRIVER_TUNE[2], car, G.far and 1.3 or 1.1, G.far and 1.3 or 1.0, corner * math.clamp(tonumber(CFG.zone_driver_corners) or 1.0, 0.5, 1.5))
end
function Squad.far_look(car: any, G: any, dt: number): () -- five times a second
	G.far_t = (G.far_t or 0.0) - dt
	if G.far_t > 0.0 then return end
	G.far_t = 0.2
	local away, F = G.away_now or 0.0, Squad.FAR
	G.shown = nat(Squad.N_ON_SCREEN, car) ~= false
	G.hidden = away >= F.back and not G.shown
	local far = (tonumber(CFG.zone_far_corners) or 2.2) > 0.0 and CFG.zone_cruiser_catch_up ~= false
		and G.hidden and (G.help == true or G.rail ~= nil and (G.rail_v or 0.0) > math.max(20.0, G.rail_her or 0.0) + 3.0) and away >= (G.far and F.back or F.from)
	if far ~= (G.far == true) then
		G.far = far
		Squad.set_gear(car, G)
	end
end
-- WHEN DOES A CAR GET HELP TO CATCH UP (rubber banding; rules of the user, build .222)? Not while she looks at it, unless she has looked at it all the time for
-- zone_band_watched seconds. Never closer than zone_band_stop: from there it is an ordinary car. AND SHE CAN GET AWAY: none further away than zone_escape_distance, and after
-- zone_band_seconds of help it has none for zone_band_rest seconds. Everything that makes them faster asks G.help: gears, rails, Squad.band. (Not the car with the spike strip.)
function Squad.helped(G: any, dt: number): ()
	local away = G.away_now or 0.0
	if G.shown then G.watched, G.blink = (G.watched or 0.0) + dt, 0.0
	else
		G.blink = (G.blink or 0.0) + dt
		if G.blink > 5.0 then G.watched = 0.0 end -- (1.5 up to build .250: with a short look away now and then she kept them from ever getting help)
	end
	G.rest = math.max(0.0, (G.rest or 0.0) - dt)
	local ok = CFG.zone_cruiser_catch_up ~= false and Squad.engine(G) > 0.7 and G.rest <= 0.0 and away > (tonumber(CFG.zone_band_stop) or 40.0) and away < (G.reach or tonumber(CFG.zone_escape_distance) or 300.0)
		and (not G.shown or (G.watched or 0.0) >= (tonumber(CFG.zone_band_watched) or 4.0))
	G.help_t = math.max(0.0, (G.help_t or 0.0) + (ok and dt or -dt * 0.5))
	if G.help_t >= math.max(1.0, tonumber(CFG.zone_band_seconds) or 15.0) then G.help_t, G.rest, ok = 0.0, math.max(0.0, G.pause or tonumber(CFG.zone_band_rest) or 10.0), false end
	G.help = ok
end
-- BACK INTO THE CAR. Once they had parked and got out they went after her on foot, also when she drove off: nobody ever sent them back (vise.log, build .204: no car
-- in the whole pursuit). She drives, is more than 45 m away and his car stands near him: he runs to it and gets in (the game's own order), then the game's police AI has him again.
function Squad.back_to_car(Z: any, O: any, her: any, hx: number, hy: number, hz: number, fast: number, dt: number): ()
	O.board_off = math.max(0.0, (O.board_off or 0.0) - dt)
	local B = O.board
	if B then
		B.t += dt
		if officer_in_cruiser(O) then
			-- the driver waits a moment for the other one who is still running
			local mate = O.partner_rec
			if mate and mate.board and not mate.down and B.t < 7.0 and zone_entity_exists(mate.ped) and not officer_in_cruiser(mate) then return end
			O.board = nil
			officer_pursue(Z, O, her, "back in his car after " .. math.floor(B.t) .. " s")
		elseif B.t > 12.0 or not zone_entity_exists(O.vehicle) then
			O.board, O.board_off = nil, 20.0
			officer_pursue(Z, O, her, "he did not get into his car, on foot again")
		end
		return
	end
	if O.board_off > 0.0 or CFG.zone_back_to_car == false or O.vault or O.lift or Squad.lies(O) or (O.phase ~= "combat" and O.pursuing ~= true) or fast < 8.0 then return end
	if nat(SLOW.N_IN_VEHICLE, her, false) ~= true or nat(SLOW.N_IN_VEHICLE, O.ped, false) == true or not zone_entity_exists(O.vehicle) or wrecked(O.vehicle) then return end
	local x, y, z = nat(N.GET_ENTITY_COORDS, O.ped, true)
	local cx, cy = nat(N.GET_ENTITY_COORDS, O.vehicle, true)
	if type(x) ~= "number" or type(cx) ~= "number" then return end
	if (x - hx) ^ 2 + (y - hy) ^ 2 + (z - hz) ^ 2 < 45.0 * 45.0 or (x - cx) ^ 2 + (y - cy) ^ 2 > 70.0 * 70.0 then return end
	-- the second man drives when the first is down
	local lead = O.leader
	local seat = O.partner and lead and not lead.down and zone_entity_exists(lead.ped) and not Squad.down(lead.ped) and 0 or -1
	if pcall(ncall, "TASK::TASK_ENTER_VEHICLE", "h,h,i32,i32,f32,i32->", O.ped, O.vehicle, 12000, seat, 3.0, 0) then
		O.board = { t = 0.0 }
		if Squad.chase_lines < 80 then
			Squad.chase_lines += 1
			if LOGS then log_(string.format("chase: she drives off, %s runs back to his car, %.0f m away; bank %d", seat == 0 and "the second man" or "an officer", math.sqrt((x - cx) ^ 2 + (y - cy) ^ 2), Z.i)) end
		end
	end
end
Squad.chase_lines = 0
Squad.regear = {} :: any
-- A FUSE for calls of the game that nobody has tried in a mod yet. Before the very first use its name is written into the storage, three seconds later it is taken out
-- again. Still there at the next start = the game ended with it: never called again. Squad.fused(name) = may it be called?
Squad.FUSE = { blown = {} :: any, sure = {} :: any, open = {} :: any }
do
	local ok, was = pcall(vise.storage.get, "zed_fuse")
	if ok and type(was) == "table" then
		for name, v in pairs(was) do
			if v == "trying" or v == "off" then Squad.FUSE.blown[name] = true was[name] = "off" if LOGS then log_("fuse: the game ended right after \"" .. tostring(name) .. "\" was used for the first time, it stays off") end else Squad.FUSE.sure[name] = true end
		end
		pcall(vise.storage.set, "zed_fuse", was)
	end
end
local function fuse_save(): ()
	local out = {}
	for name in pairs(Squad.FUSE.blown) do out[name] = "off" end
	for name in pairs(Squad.FUSE.sure) do out[name] = "fine" end
	for name in pairs(Squad.FUSE.open) do out[name] = "trying" end
	pcall(vise.storage.set, "zed_fuse", out)
end
function Squad.fused(name: string): boolean
	local F = Squad.FUSE
	if F.blown[name] then return false end
	if not F.sure[name] and not F.open[name] then
		F.open[name] = 0.0
		fuse_save()
	end
	return true
end
function Squad.fuse_tick(dt: number): ()
	local F, new = Squad.FUSE, false
	for name, t in pairs(F.open) do
		F.open[name] = t + dt
		if t + dt >= 3.0 then F.open[name], F.sure[name], new = nil, true, true end
	end
	if new then fuse_save() end
end

-- does one of ours, or the helicopter, see her?
function Squad.in_sight(Z: any, her: any, hx: number, hy: number, hz: number): boolean
	local H = Z.helicopter
	if H ~= nil and H.spotted == true and not H.down then return true end
	for _, O in ipairs(Z.officers or {}) do
		if not O.down and zone_entity_exists(O.ped) then
			local x, y, z = nat(N.GET_ENTITY_COORDS, O.ped, true)
			local d = type(x) == "number" and dist(x, y, z, hx, hy, hz) or 999.0
			if d < 25.0 or d < 160.0 and nat(N.HAS_CLEAR_LOS, O.ped, her, true, true) == true then return true end
		end
	end
	return false
end

-- POLICE RADIO (wished by the user): the game's own radio voice, no sound of ours. AUDIO::_QUEUE_LAW_REPORT_...: what she looks like, what she drives, where she is.
-- One call at a time, never into another one (also not into the game's own), only while one of our officers is after her and somebody sees her.
-- UNVERIFIED IN GAME when written (names and signatures: VISE, ViceHook), so each has a fuse and its answer stands in vise.log.
Squad.RADIO = { t = 0.0, n = 0, said = 0 }
function Squad.radio(Z: any, her: any, hx: number, hy: number, hz: number, dt: number): ()
	local R = Squad.RADIO
	R.t = R.t - dt
	if CFG.zone_radio_calls == false or R.t > 0.0 or Squad.radio_off then return end
	local after = false
	for _, O in ipairs(Z.officers or {}) do after = after or not O.down and (O.phase == "combat" or O.pursuing == true) and zone_entity_exists(O.ped) end
	R.t = 2.0 -- looked again soon
	if not after or not Squad.in_sight(Z, her, hx, hy, hz) then return end
	-- is the radio talking? In the log of build .206 it said yes the whole time and not one call was made: said yes for 15 s without a break, it is not asked again
	if not R.deaf then
		local ok_busy, busy = pcall(ncall, "0x3228AB1245B77A2D", "->b")
		if ok_busy and busy == true then
			R.busy = (R.busy or 0) + 1
			if R.busy < 7 then return end
			R.deaf = true
			if LOGS then log_("police radio: the game says all the time that the radio is talking, that is not asked any more") end
		else
			R.busy = 0
		end
	end
	local car = nil :: any
	if nat(SLOW.N_IN_VEHICLE, her, false) == true then
		local ok, v = pcall(ncall, "PED::GET_VEHICLE_PED_IS_USING", "h,b->h", her, false)
		if ok and zone_entity_exists(v) then car = v end
	end
	-- a car nobody has reported yet comes first; then where she is and what she looks like take turns
	-- "UNIDENTIFIED AIRCRAFT" on the radio (reported by the user, build .221): the only call of ours that describes a vehicle. VISE's notes give that native other values than
	-- the ped and the car it gets here (h,u64,u64), and the game never took it (vise.log: false every time). So it is off: zone_radio_vehicle.
	local says = CFG.zone_radio_vehicle == true and car or nil
	local what = says and R.car ~= says and "vehicle" or R.n % 2 == 0 and "location" or says and R.n % 4 == 1 and "vehicle" or "suspect"
	if not Squad.fused("radio " .. what) then R.n += 1 return end
	local ok, res
	if what == "vehicle" then
		R.car = car
		ok, res = pcall(ncall, "0x3020D780C1CFFDD7", "h,h->b", her, car) -- _QUEUE_LAW_REPORT_SUSPECT_VEHICLE
	elseif what == "location" then
		ok, res = pcall(ncall, "0x6BB578E4FC89D874", "v3->b", hx, hy, hz) -- _QUEUE_LAW_REPORT_LOCATION
	else
		ok, res = pcall(ncall, "0x30378601D0006082", "h,b->b", her, true) -- _QUEUE_LAW_REPORT_PED
	end
	R.n += 1
	if ok and res == true then
		R.t = math.max(8.0, tonumber(CFG.zone_radio_seconds) or 16.0) + (R.n % 3) * 2.0
	else -- not taken: the next one soon. Once: switch the reports on, somebody may have switched them off
		R.t = 3.0
		if not R.on and Squad.fused("radio on") then
			R.on = true
			pcall(ncall, "0x363CA2A4A1B8B6E3", "b->", true) -- _SET_IS_POLICE_REPORTING_ENABLED
		end
	end
	if R.said < 20 then
		R.said += 1
		if LOGS then log_(string.format("police radio: %s, the game says %s", what, ok and tostring(res) or "refused: " .. tostring(res))) end
	end
end

-- THE CHASE (wished by the user: very aggressive, ramming). In the log of build .205 they stood at 0 to 4 km/h, 40 to 120 m behind her, while she did 36 to 53: TASK_COMBAT_PED
-- lets a driver stop, get out and shoot. So as long as she drives and somebody has her in sight, the man at the wheel gets the game's own orders for it:
--   chase  TASK_VEHICLE_CHASE, further away than RAM_AT                         ram  TASK_VEHICLE_MISSION_PED_TARGET with mission 2 (ram), closer than that
-- and nobody gets out (combat attribute LeaveVehicles). She stops, gets out or is out of everybody's sight: back to the game's police AI (search, get out, shoot).
-- They do not cheat: one of ours or the helicopter has to see her, the others hear it over the radio, for LOST seconds.
-- UNVERIFIED IN GAME when written: the number of the ram mission is that of GTA V. So each order is watched: a car that does not move with it gets the other one, and an
-- order that never worked in four tries is not used any more. vise.log says all of it.
Squad.RAM_AT, Squad.LOST = 20.0, 12.0
-- Tactics of the game's chase order (numbers of GTA V, UNVERIFIED here): 1 and 2 ram, 8 box her in and PIT, 16 ram a little less; 32 = stay back
Squad.TACTICS = { { 1, true }, { 2, true }, { 8, true }, { 16, true }, { 32, false } }
Squad.ORDERS = { chase = { good = 0, bad = 0 }, ram = { good = 0, bad = 0 } }
Squad.N_CHASE = { "TASK::TASK_VEHICLE_CHASE", "h,h,i32->" }
Squad.N_RAM = { "TASK::TASK_VEHICLE_MISSION_PED_TARGET", "h,h,h,i32,f32,u32,f32,f32,b->" }
function Squad.order_works(name: string): boolean
	local W = Squad.ORDERS[name]
	return (W.good > 0 or W.bad < 4) and not Squad.FUSE.blown["order " .. name]
end
-- G = what is known about the car, away = metres to her, v = its speed
function Squad.wheel(Z: any, O: any, G: any, her: any, away: number, v: number, dt: number): ()
	G.order_t = (G.order_t or 0.0) + dt
	if G.order and G.order_t >= 2.0 then -- does it do what it was told?
		G.slow = v < 2.5 and away > 10.0 and (G.slow or 0.0) + dt or 0.0
		if v >= 6.0 and not G.counted then G.counted = true Squad.ORDERS[G.order].good += 1 end
	end
	if not G.id then Z.cars_n = (Z.cars_n or 0) + 1 G.id = Z.cars_n end
	-- every second car rams from behind, the others stay with the chase order and its PIT
	local want = away < Squad.RAM_AT and G.id % 2 == 0 and "ram" or "chase"
	if G.order == "ram" and away < Squad.RAM_AT + 12.0 and G.order_t < 8.0 then want = "ram" end -- not to and fro at the edge
	if G.order == "chase" and G.order_t < 2.0 then want = "chase" end
	if G.order and (G.slow or 0.0) >= 4.0 then -- it stands: the other order
		if not G.counted then Squad.ORDERS[G.order].bad += 1 end
		want = G.order == "ram" and "chase" or "ram"
		G.stuck = (G.stuck or 0) + 1
	end
	if not Squad.order_works(want) then want = want == "ram" and "chase" or "ram" end
	if not Squad.order_works(want) then -- neither does anything in this game version: as before
		if G.order then G.order = nil officer_pursue(Z, O, her, "the chase orders do nothing here") end
		return
	end
	if want == G.order and (G.slow or 0.0) < 4.0 then return end
	local ok
	Squad.fused("order " .. want)
	if want == "ram" then
		ok = pcall(ncall, Squad.N_RAM[1], Squad.N_RAM[2], O.ped, O.vehicle, her, 2, 70.0, 786740, 0.0, 0.0, true)
	else
		ok = pcall(ncall, Squad.N_CHASE[1], Squad.N_CHASE[2], O.ped, her, 0)
		pcall(ncall, "TASK::SET_TASK_VEHICLE_CHASE_IDEAL_PURSUIT_DISTANCE", "h,f32->", O.ped, 0.0) -- right behind her
		if Squad.fused("chase tactics") then
			for _, t in ipairs(Squad.TACTICS) do pcall(ncall, "TASK::SET_TASK_VEHICLE_CHASE_BEHAVIOR_FLAG", "h,i32,b->", O.ped, t[1], t[2]) end
		end
	end
	if not ok then Squad.ORDERS[want].bad += 4 end
	pcall(ncall, "PED::SET_PED_KEEP_TASK", "h,b->", O.ped, true)
	if Squad.chase_lines < 80 then
		Squad.chase_lines += 1
		if LOGS then log_(string.format("chase: car of bank %d, %.0f m from her: %s%s (accepted=%s; so far chase worked %d, not %d, ram worked %d, not %d)", Z.i, away, want == "ram" and "RAMS HER" or "goes after her",
			(G.slow or 0.0) >= 4.0 and ", it stood" or "", tostring(ok), Squad.ORDERS.chase.good, Squad.ORDERS.chase.bad, Squad.ORDERS.ram.good, Squad.ORDERS.ram.bad)) end
	end
	G.order, G.order_t, G.slow, G.counted = want, 0.0, 0.0, false
end
-- she drives and one of ours has her in sight
function Squad.on_the_road(Z: any, her: any, fast: number, wanted: boolean, hx: any, hy: any, hz: any, dt: number): boolean
	Z.moves_t = fast > 3.0 and 0.0 or (Z.moves_t or 99.0) + dt -- a moment at a crossing is not the end of it
	if not wanted or CFG.zone_ramming == false or type(hx) ~= "number" or Z.moves_t > 4.0 or Squad.ride(her) == nil then
		Z.seen_t = 99.0
		return false
	end
	Z.seen_t = (Z.seen_t or 99.0) + dt
	if Squad.in_sight(Z, her, hx, hy, hz) then Z.seen_t = 0.0 end
	return Z.seen_t < Squad.LOST
end
-- THE LAST METRES (wished by the user: PIT manoeuvres). The game's driver got within 12 to 30 m of her and then lost her again (vise.log, build .206). So a car that is close
-- behind her, on the road and pointing the same way, is helped, a little more every frame and never beyond what a strong car does:
--   close in  6 to 60 m behind: gains on her, and lines up with one of her rear corners
--   PIT       beside her rear corner: turns into it for half a second          push  right behind her: shoves her
-- Everything is a push on the car (ENTITY::SET_ENTITY_VELOCITY), the hit itself is the game's own physics. Which side: where the car already is.
Squad.PIT = { near = 60.0, gain = 4.0, pull = 5.0, side = 1.9, turn = 14.0, shove = 7.0, across = 3.2, len = 0.5, again = 1.6, said = 0 }
local FORWARD = { "ENTITY::GET_ENTITY_FORWARD_VECTOR", "h->v3" }
local ALL_WHEELS = { "VEHICLE::IS_VEHICLE_ON_ALL_WHEELS", "h->b" }
function Squad.pit_car(Z: any, car: any, G: any, H: any, dt: number): ()
	local P, k = Squad.PIT, math.clamp(tonumber(CFG.zone_pit_force) or 1.0, 0.0, 3.0)
	local boost = math.clamp(tonumber(CFG.pit_maneuver_boost) or 1.0, 0.0, 4.0) * Squad.engine(G) -- how hard he goes to get level with her
	G.pit_off = math.max(0.0, (G.pit_off or 0.0) - dt)
	local x, y, z = nat(N.GET_ENTITY_COORDS, car, true)
	if type(x) ~= "number" or math.abs(z - H.z) > 2.0 then G.pit = nil return end
	local rx, ry = x - H.x, y - H.y
	local along, side = rx * H.fx + ry * H.fy, rx * H.fy - ry * H.fx -- minus = behind her; plus = on her right
	if along > 1.0 or along < -P.near or math.abs(side) > 9.0 then G.pit = nil return end
	local fx, fy = nat(FORWARD, car)
	local vx, vy, vz = nat(SLOW.N_ENTITY_VELOCITY, car, false)
	if type(fx) ~= "number" or type(vx) ~= "number" or fx * H.fx + fy * H.fy < 0.65 then G.pit = nil return end
	local v = vx * H.fx + vy * H.fy -- his speed along her way
	if v < 5.0 or nat(ALL_WHEELS, car) ~= true then G.pit = nil return end
	local ahead, turn = 0.0, 0.0 -- metres per second more in this frame: along her way, to her right
	local M = G.pit
	G.lines = false
	if not M and G.pit_off <= 0.0 then
		if along > -5.7 and along < -0.6 and math.abs(side) > 0.9 and math.abs(side) < 3.4 then M = { kind = "PIT", t = 0.0, s = side > 0 and -1.0 or 1.0 }
		elseif along > -8.0 and along < -3.5 and math.abs(side) <= 0.9 and v > H.v - 2.0 then M = { kind = "push", t = 0.0, s = 0.0 } end
		if M then
			G.pit = M
			M.v, M.h, M.along, M.side = H.v, math.atan2(-H.fx, H.fy), along, side
		end
	end
	if M then
		M.t += dt
		if M.kind == "PIT" then
			local over = (vx * H.fy - vy * H.fx) * M.s -- how fast it already moves towards her: more than that threw her car about
			turn = M.s * math.clamp(P.across * k - over, 0.0, P.turn * k * dt)
			if v < H.v + 1.5 * boost then ahead = P.pull * boost * dt end -- not to fall back while he turns in
		elseif v < math.min(H.v, M.v) + Squad.hit_speed() then -- M.v: her speed when it began. It used to run after the speed it gave her: 78 -> 123 km/h (vise.log, build .221)
			ahead = P.shove * k * dt
		end
		if M.t >= P.len then
			G.pit, G.pit_off = nil, P.again
			Z.pits = Z.pits or {}
			if P.said < 40 then table.insert(Z.pits, { kind = M.kind, t = 0.0, v = M.v, h = M.h, along = M.along, side = M.side }) end
		end
	else
		if v < H.v + P.gain * boost and along < -5.0 and along > -30.0 then ahead = P.pull * boost * dt end
		G.lines = along > -22.0
		if along > -22.0 then -- lines up with the corner on his side
			local want = (side >= 0 and 1.0 or -1.0) * (along > -7.0 and 2.7 or P.side) -- beside her and not in a PIT: clear of her car. At 1.9 m he leaned on it all the time, and it slid over the road (build .262)
			turn = math.clamp((want - side) * 2.0, -4.0, 4.0) * k * dt
		end
	end
	if ahead ~= 0.0 or turn ~= 0.0 then
		pcall(ncall, "ENTITY::SET_ENTITY_VELOCITY", "h,v3->", car, vx + H.fx * ahead + H.fy * turn, vy + H.fy * ahead - H.fx * turn, vz or 0.0)
	end
end
-- NOBODY IS THROWN OFF THE MAP (reported by the user, build .221). A car whose speed is set by us hits like one of endless weight. So:
--   Squad.soft       the nearer a cruiser comes from behind, the less faster than she it may be; at her bumper zone_pit_hit_speed, sideways a little
--   Squad.no_throw   her own car: while one of ours touches it, no jump in its speed and none upwards. What slows her down (a wall) stays as the game makes it
function Squad.hit_speed(): number return math.clamp(tonumber(CFG.zone_pit_hit_speed) or 12.0, 2.0, 60.0) / 3.6 * math.max(0.4, math.clamp(tonumber(CFG.zone_pit_force) or 1.0, 0.0, 3.0)) end
function Squad.soft(Z: any, car: any, H: any, dt: number): ()
	local x, y, z = nat(N.GET_ENTITY_COORDS, car, true)
	if type(x) ~= "number" or math.abs(z - H.z) > 4.0 then return end
	local rx, ry = x - H.x, y - H.y
	local along, side = rx * H.fx + ry * H.fy, rx * H.fy - ry * H.fx
	if along > 6.0 or along < -80.0 or math.abs(side) > 5.0 then return end
	if along > -8.0 and math.abs(side) < 3.4 then Z.touch = 0.6 end
	local vx, vy, vz = nat(SLOW.N_ENTITY_VELOCITY, car, false)
	if type(vx) ~= "number" then return end
	local v, s = vx * H.fx + vy * H.fy, vx * H.fy - vy * H.fx
	local dv, ds, gap = 0.0, 0.0, -along - 5.0
	local over = v - math.max(H.v, 0.0) - Squad.hit_speed() - math.sqrt(14.0 * math.max(1.0, tonumber(CFG.pit_maneuver_boost) or 1.0) * math.max(0.0, gap))
	if along < -2.0 and over > 0.0 then dv = -math.min(over, gap < 3.0 and over or 30.0 * dt) end
	local most = Squad.PIT.across * math.max(0.4, math.clamp(tonumber(CFG.zone_pit_force) or 1.0, 0.0, 3.0)) + 0.5
	local to_her = side > 0.0 and -s or s
	if along > -6.5 and math.abs(side) > 0.9 and to_her > most then ds = (side > 0.0 and 1.0 or -1.0) * (to_her - most) end
	if dv ~= 0.0 or ds ~= 0.0 then
		pcall(ncall, "ENTITY::SET_ENTITY_VELOCITY", "h,v3->", car, vx + H.fx * dv + H.fy * ds, vy + H.fy * dv - H.fx * ds, vz or 0.0)
	end
end
function Squad.no_throw(Z: any, hers: any, vx: number, vy: number, vz: number, dt: number): ()
	local P = Z.her_was
	Z.touch = math.max(0.0, (Z.touch or 0.0) - dt)
	if P and P.car == hers and Z.touch > 0.0 and CFG.zone_pit_no_throw ~= false then
		local was, now = math.sqrt(P.x * P.x + P.y * P.y), math.sqrt(vx * vx + vy * vy)
		local most = was + 4.0 + 12.0 * dt -- an ordinary bump stays as the game makes it (at +1.0 it also braked her car after a harmless one, vise.log of build .262)
		local q = now > most and most / now or 1.0
		local up = math.min(vz, math.max(P.z, 0.0) + 2.0 + 10.0 * dt)
		if q < 1.0 or up < vz then
			Z.thrown = (Z.thrown or 0) + 1
			if Z.thrown <= 10 then if LOGS then log_(string.format("chase: her car was about to be thrown (%.0f -> %.0f km/h, %.1f m/s upwards in one frame): held back", was * 3.6, now * 3.6, vz)) end end
			vx, vy, vz = vx * q, vy * q, up
			pcall(ncall, "ENTITY::SET_ENTITY_VELOCITY", "h,v3->", hers, vx, vy, vz)
		end
	end
	Z.her_was = { car = hers, x = vx, y = vy, z = vz }
end
-- HANDLING (reported by the user: they slip in corners, in a PIT and when they get back onto the road). For every car of ours in a chase, every frame, on its wheels:
--   downforce   pressed onto the road, more with its speed: real grip for the tyres. Kerosene does it like this (MIT, src/vehicles.cpp, "Grip"), tried in the game there
--   stability   the sideways part of its speed fades, and most of it becomes speed ahead; far out of line its nose is turned back to where it goes. Not while it turns into her
--   traction    it slides: no extra pull until it has grip again (that pull made the wheels spin)
--   recovery    slow and pointing away from her: it is helped round
Squad.GRIP = { down = 0.9, hold = 5.5, back = 9.0, keep = 0.7 }
Squad.N_PRESS = { "0xACCB24C8CE258313", "h,i32,v3,u64,b,b,b->" } -- ENTITY::APPLY_FORCE_TO_ENTITY_CENTER_OF_MASS
Squad.N_SPIN = { "ENTITY::SET_ENTITY_ANGULAR_VELOCITY", "h,v3->" }
function Squad.hold_road(car: any, G: any, hx: number, hy: number, dt: number): ()
	local k = math.clamp(tonumber(CFG.zone_driver_grip) or 1.0, 0.0, 3.0)
	if k <= 0.0 or nat(ALL_WHEELS, car) ~= true then return end
	local fx, fy = nat(FORWARD, car)
	local vx, vy, vz = nat(SLOW.N_ENTITY_VELOCITY, car, false)
	if type(fx) ~= "number" or type(vx) ~= "number" then return end
	local l = math.sqrt(fx * fx + fy * fy)
	if l < 0.5 then return end -- on its side or its nose
	fx, fy = fx / l, fy / l
	local W, far = Squad.GRIP, G.far == true and Squad.FAR or nil
	if far then k = math.max(k, 1.0) end
	local ahead, side = vx * fx + vy * fy, vx * fy - vy * fx -- side: plus = it slides to its right
	local v = math.sqrt(vx * vx + vy * vy)
	if v > 3.0 then
		local full = math.min(1.0, v / (far and far.full or 20.0))
		pcall(ncall, Squad.N_PRESS[1], Squad.N_PRESS[2], car, 1, 0.0, 0.0, -(far and far.down or W.down * math.min(k, 2.0)) * 9.81 * full * full * dt, 0, true, true, false)
	end
	-- slides?
	local slip = math.abs(side)
	if slip > 2.5 and not far then G.slide = 0.6 else G.slide = math.max(0.0, (G.slide or 0.0) - dt) end
	local off = G.slide > 0.0
	if off ~= (G.no_pull == true) then
		G.no_pull = off
		G.slides = (G.slides or 0) + (off and 1 or 0)
		Squad.set_pull(car, G)
	end
	if G.pit and G.pit.kind == "PIT" then return end
	-- (lining up with her corner it moves a little sideways on purpose)
	if slip > (G.lines and 2.2 or far and 0.1 or 0.6) and v > 4.0 and ahead > 0.0 then
		local rate = ((G.pit_off or 0.0) > 0.0 and W.back or far and far.hold or W.hold) * k
		local left = side * math.exp(-rate * dt)
		local gain = (math.sqrt(ahead * ahead + side * side - left * left) - ahead) * (far and 1.0 or W.keep)
		local dx, dy = fx * gain + fy * (left - side), fy * gain - fx * (left - side)
		pcall(ncall, "ENTITY::SET_ENTITY_VELOCITY", "h,v3->", car, vx + dx, vy + dy, vz or 0.0)
	end
	-- the nose: back to the way it goes; when it is slow and she is behind it, round to her
	local want = nil :: number?
	if v > 8.0 then
		local a = math.atan2(side, ahead) -- plus = it goes to the right of its nose
		if math.abs(a) > 0.30 then want = -math.clamp(a * 3.0, -2.4, 2.4) end
	elseif v > 2.0 then
		local x, y = nat(N.GET_ENTITY_COORDS, car, true)
		if type(x) == "number" then
			local a = math.atan2((hx - x) * fy - (hy - y) * fx, (hx - x) * fx + (hy - y) * fy)
			if math.abs(a) > 1.2 then want = -math.clamp(a, -1.1, 1.1) end
		end
	end
	if want then pcall(ncall, Squad.N_SPIN[1], Squad.N_SPIN[2], car, 0.0, 0.0, want * math.min(k, 1.5)) end
end
-- ON RAILS, up to 300 km/h (wished by the user: every corner with 100 % accuracy while they cannot be seen). No grip in the world makes a corner at that speed, so the car
-- does not have to find its way: it follows the very line SHE has driven, a point every four metres, metre by metre through every corner. Only far behind and not on
-- her screen; the nearer it comes the more it takes her own speed, so it is an ordinary police car again when she can see it. Blocked for 2 s = the game's driver has it for 4 s.
Squad.RAIL = { gap = 4.0, keep = 400, join = 12.0, up = 25.0, down = 45.0, said = 0 }
function Squad.trail(Z: any, H: any): () -- her line; T[n] = a point, n goes on counting
	local T = Z.trail
	if T then
		local e = T[T.last]
		local d = dist(H.x, H.y, H.z, e.x, e.y, e.z)
		if d < Squad.RAIL.gap then return end
		if d > 40.0 then T = nil end -- taken somewhere else
	end
	if not T then
		T = { first = 1, last = 0 }
		Z.trail = T
	end
	T.last += 1
	T[T.last] = { x = H.x, y = H.y, z = H.z, v = H.v } -- v = how fast she was there
	if T.last - T.first >= Squad.RAIL.keep then
		T[T.first] = nil
		T.first += 1
	end
end
function Squad.rail(Z: any, car: any, G: any, H: any, dt: number): boolean -- true = it is on her line now, nothing else moves it
	local C, T = Squad.RAIL, Z.trail
	G.rail_off = math.max(0.0, (G.rail_off or 0.0) - dt)
	local top = math.clamp(tonumber(CFG.zone_far_speed) or 300.0, 0.0, 300.0) / 3.6
	if top > 5.0 and (G.fast or 0.0) > 0.0 then top = math.max(top, H.v + 25.0) end
	if not (G.far and G.hidden and T and top > 5.0 and G.rail_off <= 0.0) then G.rail = nil return false end
	if G.rail_T ~= T then G.rail, G.rail_T = nil, T end -- a new line
	local x, y, z = nat(N.GET_ENTITY_COORDS, car, true)
	local fx, fy, fz = nat(FORWARD, car)
	local vx, vy, vz = nat(SLOW.N_ENTITY_VELOCITY, car, false)
	if type(x) ~= "number" or type(fx) ~= "number" or type(vx) ~= "number" or (fx * fx + fy * fy) < 0.4 then G.rail = nil return false end
	if G.rail and G.rail < T.first then G.rail = nil end
	if not G.rail then
		G.rail_look = (G.rail_look or 0.0) - dt
		if G.rail_look > 0.0 then return false end
		G.rail_look = 0.25
		local best, at = C.join, nil
		for n = T.last - 1, T.first, -1 do -- the newest pass over this place wins
			local a = T[n]
			local d = math.sqrt((a.x - x) ^ 2 + (a.y - y) ^ 2)
			if d < best - 1.0 and math.abs(a.z - z) < 3.0 then best, at = d, n end
		end
		if not at then return false end
		G.rail, G.rail_v, G.rail_still = at, math.max(3.0, math.sqrt(vx * vx + vy * vy)), 0.0
		if C.said < 20 then
			C.said += 1
			if LOGS then log_(string.format("chase: car of bank %s, %.0f m from her and unseen: on her line now, %.0f km/h", tostring(Z.i), G.away_now or 0.0, G.rail_v * 3.6)) end
		end
	end
	-- which piece of the line is it on?
	local i, along, len = G.rail, 0.0, 1.0
	while true do
		local a, b = T[i], T[i + 1]
		if not a or not b then G.rail = nil return false end -- her end of it
		local dx, dy = b.x - a.x, b.y - a.y
		len = math.max(0.1, math.sqrt(dx * dx + dy * dy))
		along = ((x - a.x) * dx + (y - a.y) * dy) / len
		if along < len then break end
		i += 1
	end
	G.rail = i
	-- the place on the line a little ahead of it
	local left = math.max(0.0, along) + math.max(3.0, G.rail_v * math.max(0.04, 1.6 * dt)) -- never less than it moves in a frame
	local a, b = T[i], T[i + 1]
	while left > len and T[i + 2] do
		left -= len
		i += 1
		a, b = T[i], T[i + 1]
		len = math.max(0.1, math.sqrt((b.x - a.x) ^ 2 + (b.y - a.y) ^ 2))
	end
	local q = math.min(1.0, left / len)
	local tx, ty = a.x + (b.x - a.x) * q - x, a.y + (b.y - a.y) * q - y
	local m = math.sqrt(tx * tx + ty * ty)
	if m < 0.5 then G.rail = nil return false end
	tx, ty = tx / m, ty / m
	-- how fast: up to the top far away, her own speed where it is let go
	local real = math.sqrt(vx * vx + vy * vy)
	local go = math.clamp(math.max(0.0, H.v) + 8.0 + ((G.away_now or 0.0) - Squad.FAR.back) * 0.6, 12.0, top)
	G.rail_her = math.max(0.0, H.v)
	if G.help ~= true then go = math.min(go, math.max(20.0, G.rail_her)) end -- its help is over: it slows down on the line, then the game's driver has it
	G.rail_still = real < 3.0 and (G.rail_still or 0.0) + dt or 0.0
	if G.rail_still >= 2.0 then
		G.rail, G.rail_off = nil, 4.0
		return false
	end
	if real < G.rail_v - 12.0 then G.rail_v = real end -- it has hit something
	G.rail_v = if G.rail_v < go then math.min(go, G.rail_v + C.up * dt) else math.max(go, G.rail_v - C.down * dt)
	local v = G.rail_v
	local up = (b.z - a.z) / len * v + math.clamp((a.z + (b.z - a.z) * q - z) * 2.0, -4.0, 1.0)
	pcall(ncall, "ENTITY::SET_ENTITY_VELOCITY", "h,v3->", car, tx * v, ty * v, math.clamp(up, -20.0, 20.0))
	local turn = math.atan2(tx * fy - ty * fx, tx * fx + ty * fy) -- plus = to the right of its nose
	pcall(ncall, Squad.N_SPIN[1], Squad.N_SPIN[2], car, 0.0, 0.0, -math.clamp(turn * 12.0, -10.0, 10.0))
	G.rail_top = math.max(G.rail_top or 0.0, v)
	return true
end
-- WHERE SHE CAN SEE THEM they catch up as well (wished by the user; when: Squad.helped), but like a car: more speed only on a straight, further behind = more. Before a corner it is slowed
-- down to what a very good driver takes it with, or to the speed she had there. What comes is read from the line she has driven; away from it, only as long as it goes straight towards her.
Squad.BAND = { gain = 0.25, most = 28.0, pull = 11.0, brake = 14.0, grip = 18.0, look = 1.6 }
function Squad.band(Z: any, car: any, G: any, H: any, dt: number): ()
	local away = G.away_now or 0.0
	if CFG.zone_cruiser_catch_up == false or away < (tonumber(CFG.zone_band_stop) or 40.0) or G.no_pull or G.pit or H.v < 3.0 or nat(ALL_WHEELS, car) ~= true then return end
	local x, y, z = nat(N.GET_ENTITY_COORDS, car, true)
	local fx, fy = nat(FORWARD, car)
	local vx, vy, vz = nat(SLOW.N_ENTITY_VELOCITY, car, false)
	if type(x) ~= "number" or type(fx) ~= "number" or type(vx) ~= "number" then return end
	local l, v = math.sqrt(fx * fx + fy * fy), math.sqrt(vx * vx + vy * vy)
	if l < 0.5 or v < 4.0 or (vx * fx + vy * fy) / (v * l) < 0.97 then return end -- stands, slides or goes back
	fx, fy = fx / l, fy / l
	G.band_t = (G.band_t or 0.0) - dt
	if G.band_t <= 0.0 then -- five times a second: what is ahead of it?
		G.band_t = 0.2
		G.corner_v, G.straight = 999.0, false
		local T, best, at = Z.trail, 14.0, nil
		if T then
			for n = T.last - 1, T.first, -1 do
				local a = T[n]
				local d = math.sqrt((a.x - x) ^ 2 + (a.y - y) ^ 2)
				if d < best - 1.0 and math.abs(a.z - z) < 3.0 then best, at = d, n end
			end
		end
		if at then
			local a, b = T[at], T[at + 1]
			local h = math.atan2(b.y - a.y, b.x - a.x)
			G.straight = math.abs(math.atan2(math.sin(h - math.atan2(fy, fx)), math.cos(h - math.atan2(fy, fx)))) < 0.35
			local gone, reach = 0.0, 12.0 + v * Squad.BAND.look
			local hs = {}
			for n = math.max(T.first, at - 3), T.last - 1 do -- from a little behind it: it may be in the middle of the corner
				local p, q = T[n], T[n + 1]
				local step = math.max(0.1, math.sqrt((q.x - p.x) ^ 2 + (q.y - p.y) ^ 2))
				hs[#hs + 1] = math.atan2(q.y - p.y, q.x - p.x)
				if n > at then gone += step end
				if #hs > 3 then -- how much it turns over twelve metres = how tight the corner is
					local d = hs[#hs] - hs[#hs - 3]
					local turn = math.abs(math.atan2(math.sin(d), math.cos(d)))
					if turn > 0.12 then
						local take = math.max(math.sqrt(Squad.BAND.grip * 12.0 / turn), math.min((G.fast or 0.0) > 0.0 and 130.0 or 60.0, (p.v or 0.0) * 1.05)) -- as fast as she went through it: that is possible
						if gone <= 12.0 then G.straight = false end
						G.corner_v = math.min(G.corner_v, math.sqrt(take * take + 2.0 * 11.0 * math.max(0.0, gone - 12.0))) -- there is still room to brake
					end
				end
				if gone > reach * 1.6 then break end
			end
		else
			local dx, dy = H.x - x, H.y - y
			local d = math.max(1.0, math.sqrt(dx * dx + dy * dy))
			G.straight = (fx * dx + fy * dy) / d > 0.96 and H.fx * fx + H.fy * fy > 0.9
		end
	end
	local go = math.min((G.fast or 0.0) > 0.0 and math.max(83.0, H.v + 25.0) or 83.0, H.v + math.clamp((away - 15.0) * Squad.BAND.gain, 5.0, Squad.BAND.most), G.corner_v)
	local more = 0.0
	if v > G.corner_v + 1.0 then more = -math.min(Squad.BAND.brake * dt, v - G.corner_v)
	elseif G.help and G.straight and v < go then more = math.min(Squad.BAND.pull * math.clamp(tonumber(CFG.zone_cruiser_pull) or 1.0, 0.0, 3.0) * dt, go - v) end
	if more ~= 0.0 then pcall(ncall, "ENTITY::SET_ENTITY_VELOCITY", "h,v3->", car, vx + fx * more, vy + fy * more, vz or 0.0) end
end
function Squad.pit_tick(dt: number): () -- every frame, from Squad.watch
	if CFG.zone_ramming == false or SLOW.paused or dt <= 0.0 then return end
	dt = math.min(dt, 0.1)
	for _, list in { SLOW.heist.zones, SLOW.heist.responses } do
		for _, Z in pairs(list) do
			local hers = Z.road_car
			if not hers or not Z.gears or not zone_entity_exists(hers) then Z.her_was = nil continue end -- an old speed must not hold her back later
			local x, y, z = nat(N.GET_ENTITY_COORDS, hers, true)
			local fx, fy = nat(FORWARD, hers)
			local vx, vy, vz = nat(SLOW.N_ENTITY_VELOCITY, hers, false)
			if type(x) ~= "number" or type(fx) ~= "number" or type(vx) ~= "number" then continue end
			Squad.no_throw(Z, hers, vx, vy, vz or 0.0, dt)
			local l = math.sqrt(fx * fx + fy * fy)
			local H = { x = x, y = y, z = z, fx = l > 0.3 and fx / l or 0.0, fy = l > 0.3 and fy / l or 0.0, v = 0.0 }
			H.v = vx * H.fx + vy * H.fy
			Squad.trail(Z, H)
			local near = 999.0 -- the nearest cruiser
			if LOGS then for _, G in pairs(Z.gears) do near = math.min(near, G.away_now or 999.0) end end
			if LOGS then Core.Logs.her_car(hers, near, vx, vy, H.fx, H.fy, dt) end
			Squad.fast_car(Z, H.v, dt)
			for car, G in pairs(Z.gears) do
				-- only with a man at the wheel: without one nothing pushes or steers the car any more, and it has no extra pull
				local man = G.man
				if man and (man.down or not zone_entity_exists(man.ped)) then
					G.man, G.order, G.away_now, G.pit, G.lines, G.n, G.far = nil, nil, nil, nil, false, 0, false
					if zone_entity_exists(car) then
						pcall(ncall, "VEHICLE::SET_VEHICLE_CHEAT_POWER_INCREASE", "h,f32->", car, 0.0)
						if LOGS then log_(string.format("chase: a car of bank %s has no driver any more (%s), %.0f km/h: it is left alone", tostring(Z.i), man.down and "he is down" or "HE IS GONE",
							(tonumber(nat(SLOW.N_GET_ENTITY_SPEED, car)) or 0.0) * 3.6)) end
					end
				end
				if G.man and G.order and G.away_now and G.away_now < 600.0 and zone_entity_exists(car) then
					Squad.car_state(Z, car, G, dt)
					if G.over then continue end
					G.fast, G.reach, G.pause = Z.fast, Z.reach, Z.pause
					Squad.helped(G, dt)
					Squad.far_look(car, G, dt)
					-- it has just hit something, or its wheels are off the road: only the game's physics now, nothing of ours moves it
					if G.hit > 0.0 or G.air > 0.25 then
						G.pit, G.lines, G.rail = nil, false, nil
						Spikes.wait(Z, car, G, dt)
						Squad.soft(Z, car, H, dt)
						continue
					end
					if Squad.rail(Z, car, G, H, dt) then
						G.pit, G.lines = nil, false
						continue
					end
					-- before the others: they set its speed as well, and the one with the strip did not get past her (vise.log, build .220)
					if Spikes.lead(Z, car, G, H, dt) then
						G.pit, G.lines = nil, true
						continue
					end
					Squad.hold_road(car, G, H.x, H.y, dt)
					-- (she hardly moves: the game's own ramming is enough)
					Squad.band(Z, car, G, H, dt)
					if CFG.zone_pit ~= false and G.away_now < Squad.PIT.near + 25.0 and H.v >= 6.0 then Squad.pit_car(Z, car, G, H, dt) else G.pit, G.lines = nil, false end
					Squad.soft(Z, car, H, dt) -- last: no matter what made it that fast
				end
			end
			for i = #(Z.pits or {}), 1, -1 do -- what came of it, a second and a half later
				local R = Z.pits[i]
				R.t += dt
				if R.t >= 1.5 then
					table.remove(Z.pits, i)
					Squad.PIT.said += 1
					local fx, fy = nat(FORWARD, hers)
					local v = tonumber(nat(SLOW.N_GET_ENTITY_SPEED, hers)) or 0.0
					local d = type(fx) == "number" and math.atan2(-fx, fy) - R.h or 0.0
					if LOGS then log_(string.format("chase: %s at her %s (%.1f m behind, %.1f m to the side): 1.5 s later she has turned %.0f degrees, %.0f km/h before, %.0f after", R.kind,
						R.kind == "push" and "back" or R.side > 0 and "right rear corner" or "left rear corner", -R.along, math.abs(R.side), math.deg(math.abs(math.atan2(math.sin(d), math.cos(d)))), R.v * 3.6, v * 3.6)) end
				end
			end
		end
	end
end
function Squad.drive_tick(Z: any, her: any, step: number): ()
	Z.drive_t = (Z.drive_t or 0.0) + step
	if Z.drive_t < 1.0 then return end
	local dt = Z.drive_t
	Z.drive_t = 0.0
	Squad.fuse_tick(dt)
	if CFG.zone_driver_skill == false then return end
	local hx, hy, hz, fast, wanted = nil :: any, nil :: any, nil :: any, 0.0, false
	if her and zone_entity_exists(her) then
		hx, hy, hz = nat(N.GET_ENTITY_COORDS, her, true)
		fast = tonumber(nat(SLOW.N_GET_ENTITY_SPEED, her)) or 0.0
		wanted = stars_for(Z, her) > 0
	end
	local seen = {}
	if wanted and type(hx) == "number" then Squad.radio(Z, her, hx, hy, hz, dt) end
	local road = hx ~= nil and Squad.on_the_road(Z, her, fast, wanted, hx, hy, hz, dt)
	Z.road_car = nil
	if road then
		Z.road_car = Squad.ride(her)
	end
	for _, O in ipairs(Z.officers or {}) do
		if not O.down and zone_entity_exists(O.ped) then
			local over = Z.gears and Z.gears[O.vehicle] and Z.gears[O.vehicle].over -- his car is done for
			local stay = road and not over
			if O.stays ~= stay then
				O.stays = stay
				pcall(ncall, "PED::SET_PED_COMBAT_ATTRIBUTES", "h,i32,b->", O.ped, 75, not stay) -- LeaveVehicles
			end
			if not O.drives then
				O.drives = true
				pcall(ncall, "PED::SET_DRIVER_ABILITY", "h,f32->", O.ped, 1.0)
				pcall(ncall, "PED::SET_PED_COMBAT_ATTRIBUTES", "h,i32,b->", O.ped, 115, true) -- UseVehicle: the game's police AI may use cars in a fight
				pcall(ncall, "PED::SET_PED_COMBAT_ATTRIBUTES", "h,i32,b->", O.ped, 135, false) -- DisableVehiclePursuit
				pcall(ncall, "PED::SET_PED_COMBAT_ATTRIBUTES", "h,i32,b->", O.ped, 61, true) -- DoDrivebys
				if CFG.zone_ramming ~= false then
					pcall(ncall, "PED::SET_PED_COMBAT_ATTRIBUTES", "h,i32,b->", O.ped, 116, true) -- UseVehicleAttack: the car is a weapon
					pcall(ncall, "PED::SET_PED_COMBAT_ATTRIBUTES", "h,i32,b->", O.ped, 146, false) -- DisableRamDuringVehicleChase
					pcall(ncall, "PED::SET_COMBAT_FLOAT", "h,i32,f32->", O.ped, 56, 0.3) -- TimeBetweenAggressiveMovesDuringVehicleChase
				end
				local bold = math.clamp(tonumber(CFG.zone_driver_boldness) or 1.0, 0.0, 1.0)
				pcall(ncall, "PED::SET_DRIVER_AGGRESSIVENESS", "h,f32->", O.ped, bold)
				if Squad.fused("racing driver") then
					pcall(ncall, "PED::SET_DRIVER_RACING_MODIFIER", "h,f32->", O.ped, bold)
					pcall(ncall, "PED::_SET_MODIFIER_FOR_DRIVER_RECKLESSNESS", "h,f32->", O.ped, bold)
				end
			end
			local car = O.vehicle
			if over then Squad.get_out(Z, O, her) continue end
			if wanted and type(hx) == "number" then Squad.back_to_car(Z, O, her, hx, hy, hz, fast, dt) else O.board = nil end
			if car and not seen[car] and officer_in_cruiser(O) then
				seen[car] = true
				Z.gears = Z.gears or {}
				local G = Z.gears[car] or { n = 0, log = 0.0 }
				Z.gears[car] = G
				local x, y, z = nat(N.GET_ENTITY_COORDS, car, true)
				local after = wanted and (O.phase == "combat" or O.pursuing == true) and type(x) == "number" and type(hx) == "number"
				local away = after and math.sqrt((x - hx) ^ 2 + (y - hy) ^ 2 + (z - hz) ^ 2) or 0.0
				G.away_now = after and away or nil
				local n = 1
				if after and G.help then
					for i, g in ipairs(Squad.GEARS) do
						if away >= g.from - (i <= G.n and 10.0 or 0.0) then n = i end -- 10 m less to fall back again, or it would change to and fro
					end
				end
				if not after then G.far = false end
				if n ~= G.n or Squad.regear[car] then
					Squad.regear[car] = nil
					G.n = n
					Squad.set_gear(car, G)
				end
				-- who sits at the wheel: the first man, or the second when the first is down
				local lead = O.leader
				if not O.partner or not lead or lead.down or not zone_entity_exists(lead.ped) then G.man = O end
				if after and road and not O.board and (not O.partner or not lead or lead.down) then
					Squad.wheel(Z, O, G, her, away, tonumber(nat(SLOW.N_GET_ENTITY_SPEED, car)) or 0.0, dt)
				elseif G.order then
					G.order, G.slow = nil, 0.0
					if after and not O.board then officer_pursue(Z, O, her, road and "back to the game's AI" or "she stopped or is out of sight") end
				end
				Squad.set_corners(car, G)
				G.log += dt
				if after and fast > 8.0 and G.log >= 5.0 and Squad.chase_lines < 80 then
					G.log = 0.0
					Squad.chase_lines += 1
					local v = tonumber(nat(SLOW.N_GET_ENTITY_SPEED, car)) or 0.0
					if LOGS then log_(string.format("chase: car of bank %d, %.0f m from her (%s), %.0f km/h, she %.0f km/h, slid %d times, top speed on her line %.0f km/h, driver %s, %s", Z.i, away, Squad.gear_of(G).name, v * 3.6, fast * 3.6, G.slides or 0, (G.rail_top or 0.0) * 3.6,
						nat({ "0x805BFB3500369134", "h->b" }, O.ped) == false and "INVISIBLE" or "there", -- ENTITY::IS_ENTITY_VISIBLE
						G.away and (away < G.away and "catching up" or "falling behind") or "first look")) end
					G.away = away
				end
			end
		end
	end
	for car, G in pairs(Z.gears or {}) do
		if not seen[car] then G.away_now, G.far = nil, false end -- nobody at the wheel
		if not seen[car] and not zone_entity_exists(car) then Z.gears[car] = nil end
	end
end
local function zone_spawn_cruiser(Z: any, player_ped: unknown, step: number, late: any): ()
	if not CFG.zone_patrol_enabled then return end
	Z.cruisers = Z.cruisers or {}
	Z.cops = Z.cops or {}
	if Z.big_one then
		marksman_aim(Z, math.max(0.0, step or 0.0))
		marksman_range(Z, math.max(0.0, step or 0.0))
	end
	if late ~= true then
		zone_update_officers(Z, player_ped, step)
	else -- zone_retreat_tick gives the orders; it does not hand out weapons
		for _, O in ipairs(Z.officers or {}) do
			if not O.arm_done and not O.down and zone_entity_exists(O.ped) then cop_arm_tick(Z, O, math.max(0.0, step or 0.0)) end
		end
	end
	if late ~= true then Squad.drive_tick(Z, player_ped, math.max(0.0, step or 0.0)) end -- late: zone_retreat_tick does it
	Z.spawn_cooldown = math.max(0, (Z.spawn_cooldown or 0) - math.max(0, step or 0))
	for idx = #Z.cruisers, 1, -1 do
		if not zone_entity_exists(Z.cruisers[idx]) then table.remove(Z.cruisers, idx) end
	end
	for idx = #Z.cops, 1, -1 do
		if not zone_entity_exists(Z.cops[idx]) then table.remove(Z.cops, idx) end
	end
	local places = 0 -- the big bank: extra officers and replacements to send now
	if Z.i ~= 99 then
		if not Squad.comeback(Z, player_ped, math.max(0.0, step or 0.0)) and (late == true or Z.again.went or #Z.cruisers >= (CFG.zone_cruisers_max or 3)) then return end
	else
		Z.mark_cars = Z.mark_cars or {} -- cars on top of the usual ones
		places = big_units_tick(Z, math.max(0.0, step or 0.0))
		if Z.no_more then places = 0 end -- a newer alarm has its own units
		if (Z.usual_sent or 0) == 0 and late ~= true then places = 0 end -- the first car is a usual one
		if not Z.spawn_state then
			-- the cars of the fallen pile up: one that nobody uses goes when she does not look. Only with ten empty ones in her sight the next has to wait
			if places > 0 and #Z.cruisers >= cruisers_max(Z) then
				local empty, gone = 0, false
				for idx = #Z.cruisers, 1, -1 do
					local car, used = Z.cruisers[idx], false
					for _, O in ipairs(Z.officers or {}) do used = used or O.vehicle == car and not O.down and zone_entity_exists(O.ped) end
					if not used and not gone and unseen(car, 40.0) then
						gone, Z.mark_cars[car] = true, nil
						Squad.erase(car)
						table.remove(Z.cruisers, idx)
					elseif not used then
						empty += 1
					end
				end
				if empty >= 10 then return end
			end
			local live, manned = 0, {}
			for _, O in ipairs(Z.officers or {}) do
				if O.vehicle and not O.down and not manned[O.vehicle] and zone_entity_exists(O.ped) then manned[O.vehicle] = true live += 1 end
			end
			if Squad.chase_limit(Z, player_ped, live, math.max(0.0, step or 0.0)) then return end
			if places == 0 and (late == true or (Z.usual_sent or 0) >= (CFG.zone_cruisers_max or 3)) then return end
		end
	end

	local P = Z.spawn_state
	if P then
		P.age = (P.age or 0.0) + math.max(0.0, step or 0.0)
		if P.age > 60.0 then -- whatever holds it up: the next one must be able to come
			if LOGS then log_("units: a car was not ready after 60 s, given up; bank=" .. tostring(Z.i)) end
			Z.spawn_state = nil
			return
		end
		if not P.vehicle then
			local status, entity = "ready", P.raw
			if not P.raw then status, entity = tracked_poll(P.vehicle_req) end
			if status == "failed" then zone_spawn_fail(Z, "vehicle model rejected (buffalo MM3-64=0x4A107770FE63D53A; request result state=3)") return end
			if status == "ready" then
				-- its parts come a few frames after the car: the police version on a half built car left some out, the headlights among them (VISE waits as well, release 0.6.0)
				P.raw, P.built = entity, (P.built or 0) + 1
				if not zone_entity_exists(entity) then zone_spawn_fail(Z, "the car was gone before it was fitted out") return end
				if P.built < 6 then return end
				P.vehicle, P.vehicle_req = entity, nil
				-- Apply the requested VISE Menu preset to the correctly spawned Buffalo model.
				local preset_ok, preset_err = pcall(ncall,
					Squad.N_APPLY_VEHICLE_PRESET[1], Squad.N_APPLY_VEHICLE_PRESET[2],
					P.vehicle, CRUISER_PRESET)
				if not preset_ok then
					if LOGS then log_("Buffalo preset application failed: " .. tostring(preset_err)) end
				else
					if LOGS then log_("Buffalo model spawned; VISE preset 0x1FD2CC6C applied") end
				end
				-- GTA VI's emergency siren state drives the flashing emergency lights.
				pcall(ncall, Squad.N_MUTE_SIRENS[1], Squad.N_MUTE_SIRENS[2], P.vehicle, false)
				pcall(ncall, Squad.N_SET_SPECIAL_LIGHTS[1], Squad.N_SET_SPECIAL_LIGHTS[2], P.vehicle, true)
				-- its headlights: nothing from us. The game's own drivers switch them on when it gets dark (rule of the user, build .265); an order from here would stand in their way
				cruiser_upgrade(P.vehicle)
				local ok, req = pcall(ncall, Squad.N_CREATE_PED_TRACKED[1], Squad.N_CREATE_PED_TRACKED[2],
					P.cop_model, P.sx + 1.5, P.sy, P.sz, P.heading)
				if not ok or type(req) ~= "number" or req == 0 then zone_spawn_fail(Z, "officer request rejected") return end
				P.ped_req = req
			end
			return
		end
		if not P.driver then
			local status, entity = tracked_poll(P.ped_req)
			if status == "failed" then zone_spawn_fail(Z, "officer request failed") return end
			if status == "ready" then
				P.driver, P.ped_req = entity, nil
				-- VISE async-created peds start hidden; explicitly reveal the officer before and after seating.
				local ok_visible, visible_err = pcall(ncall,
					Squad.N_SET_ENTITY_VISIBLE[1], Squad.N_SET_ENTITY_VISIBLE[2], P.driver, true)
				if not ok_visible then if LOGS then log_("officer visibility call failed: " .. tostring(visible_err)) end end
				pcall(ncall, Squad.N_SET_PED_INTO_VEH[1], Squad.N_SET_PED_INTO_VEH[2], P.driver, P.vehicle, -1)
				pcall(ncall, Squad.N_SET_ENTITY_VISIBLE[1], Squad.N_SET_ENTITY_VISIBLE[2], P.driver, true)
				-- Reassert emergency state after seating the driver; GTA VI keeps it on the vehicle.
				pcall(ncall, Squad.N_MUTE_SIRENS[1], Squad.N_MUTE_SIRENS[2], P.vehicle, false)
				pcall(ncall, Squad.N_SET_SPECIAL_LIGHTS[1], Squad.N_SET_SPECIAL_LIGHTS[2], P.vehicle, true)
				-- The bank interior point may not be on the road graph. Search a
				-- bank-relative ring; if streaming has not exposed a road yet, retry on later ticks.
				P.route_retry = 0
				if P.hunt then -- not to the bank: after her, below
					P.route_started = true
					local D = Z.last_place -- where he goes if she loses her stars while the red zone is there
					if D then P.target_x, P.target_y, P.target_z = D.x, D.y, D.z elseif Z.i ~= 99 then P.target_x, P.target_y, P.target_z = Z.x, Z.y, Z.z end
				else
					zone_start_bank_route(Z, P)
				end
				table.insert(Z.cruisers, P.vehicle)
				table.insert(Z.cops, P.driver)
				Z.officers = Z.officers or {}
				if not P.officer_recorded then
					table.insert(Z.officers, { ped = P.driver, marksman = P.lead_ff50 or nil, vehicle = P.vehicle, vehicle_model = P.vehicle_model, target_x = P.target_x, target_y = P.target_y, target_z = P.target_z, park_x = P.park_x or P.target_x, park_y = P.park_y or P.target_y, park_z = P.park_z or P.target_z, park_h = P.park_h or P.target_h or 0.0, phase = "driving", timer = 0.0, patrol_timer = 0.0 })
					P.officer_recorded = true
					if Z.i == 99 then
						if P.extra then Z.mark_cars[P.vehicle] = true else Z.usual_sent = (Z.usual_sent or 0) + 1 end
						big_unit_new(Z, P.driver, P.lead_ff50, P.extra)
					end
					if P.hunt then officer_pursue(Z, Z.officers[#Z.officers], player_ped, "joins the hunt near her") end
				end
				if CFG.responding_unit_esp == true and Z.i ~= 99 then
					Squad.esp.mark(P.vehicle)
					Squad.esp.mark(P.driver)
				end
				if LOGS then log_("VISE tracked cruiser + officer spawned for bank " .. tostring(Z.i) .. "; road route " .. (P.route_started and "started" or "pending")) end
				if P.route_started and not P.partner_roll then
					Z.spawn_state = nil
					Z.spawn_cooldown = (CFG.zone_patrol_refresh or 6.0) * (Z.level and Z.level >= 2 and 0.5 or 1.0)
				end
			end
			return
		end
		-- Optional partner: a second officer in the passenger seat (chance per cruiser).
		if P.partner_roll and not P.partner_done and P.route_started then
			P.partner_t = (P.partner_t or 0.0) + math.max(0.0, step or 0.0)
			if not P.partner_req then
				P.partner_ff50 = marksman_roll(Z)
				local partner_model = P.partner_ff50 and marksman_model() or next_cop_model(Z)
				local okp, reqp = pcall(ncall, Squad.N_CREATE_PED_TRACKED[1], Squad.N_CREATE_PED_TRACKED[2],
					partner_model, P.sx - 1.5, P.sy, P.sz, P.heading)
				if okp and type(reqp) == "number" and reqp ~= 0 then P.partner_req = reqp else P.partner_done = true end
			else
				local pst, pent = tracked_poll(P.partner_req)
				if pst == "ready" then
					P.partner_req, P.partner_done = nil, true
					pcall(ncall, Squad.N_SET_ENTITY_VISIBLE[1], Squad.N_SET_ENTITY_VISIBLE[2], pent, true)
					if P.vehicle == Squad.her_car() then Squad.erase(pent) P.partner_done = true return end -- she has stolen it meanwhile: he would throw her partner out of his seat
					pcall(ncall, Squad.N_SET_PED_INTO_VEH[1], Squad.N_SET_PED_INTO_VEH[2], pent, P.vehicle, 0)
					pcall(ncall, Squad.N_SET_ENTITY_VISIBLE[1], Squad.N_SET_ENTITY_VISIBLE[2], pent, true)
					table.insert(Z.cops, pent)
					local leader
					for _, Lr in ipairs(Z.officers or {}) do
						if Lr.ped == P.driver then leader = Lr end
					end
					local rec = { ped = pent, vehicle = P.vehicle, vehicle_model = P.vehicle_model, partner = true, leader = leader,
						phase = "riding", timer = 0.0, patrol_timer = 0.0, marksman = P.partner_ff50 or nil }
					if Z.i == 99 then big_unit_new(Z, pent, P.partner_ff50, P.extra) end
					table.insert(Z.officers, rec)
					if leader then leader.partner_rec = rec end
					if CFG.responding_unit_esp == true and Z.i ~= 99 then Squad.esp.mark(pent) end
					if LOGS then log_("cruiser partner officer seated (backup); bank=" .. tostring(Z.i)) end
				elseif pst == "failed" then
					P.partner_req, P.partner_done = nil, true
				end
			end
			if P.partner_t > 8.0 then P.partner_done = true end
			return
		end
		-- (alone in his car as well: up to build .148 a car without a partner whose road was not found at once never counted as done, and one new car
		-- after the other was sent)
		if P.driver and P.route_started and (not P.partner_roll or P.partner_done) then
			Z.spawn_state = nil
			Z.spawn_cooldown = (CFG.zone_patrol_refresh or 6.0) * (Z.level and Z.level >= 2 and 0.5 or 1.0)
			return
		end
		if P.driver and not P.route_started then
			P.route_retry_cooldown = math.max(0.0, (P.route_retry_cooldown or 0.0) - math.max(0.0, step or 0.0))
			zone_start_bank_route(Z, P)
			return
		end
	end

	if Z.spawn_cooldown > 0 then return end
	-- VISE tracked spawning is available on the targeted GTA VI 1.0.2.1 build.
	local available = true
	for _, native in ipairs({ Squad.N_CREATE_VEHICLE_TRACKED[1], Squad.N_CREATE_PED_TRACKED[1],
		Squad.N_CREATE_RESULT[1], Squad.N_CREATE_RELEASE[1] }) do
		local ok, resolved = pcall(vise.native.resolve, native)
		if not ok or not resolved then available = false break end
	end
	if not available then
		zone_spawn_fail(Z, "VISE v1.2.0 tracked-create natives unavailable")
		return
	end

	local spawn_x, spawn_y, spawn_z, spawn_how, road_h
	if Z.far then
		spawn_x, spawn_y, spawn_z, road_h = Squad.road_near_her(Z)
		spawn_how = "a road near her"
	else
		spawn_x, spawn_y, spawn_z, spawn_how = Squad.hidden_spot(Z, (Z.spawn_angle or 0.0) + 2.1,
			(Z.r or 25.0) + (CFG.zone_cruiser_spawn_dist or 45.0), 0.0, 6.0)
	end
	if not spawn_x then
		Z.spawn_cooldown = 0.5 -- all of it is in her view: a moment later
		if not Z.view_said then
			Z.view_said = true
			if LOGS then log_("units: every place is in her view, waiting; bank=" .. tostring(Z.i)) end
		end
		return
	end
	if Z.helicopter and not Z.helicopter.pilot or not Squad.room_for_more("cruiser") then
		Z.spawn_cooldown = Z.helicopter and not Z.helicopter.pilot and 1.0 or 10.0
		return
	end
	local vehicle_model = CRUISER_MODELS[1]
	local lead_ff50 = marksman_roll(Z)
	local cop_model = lead_ff50 and marksman_model() or next_cop_model(Z)
	-- Spawn points are bank-relative and remain outside the red-zone radius.
	local angle = (Z.spawn_angle or 0.0) + 2.1
	Z.spawn_angle = angle
	local sx, sy, sz = spawn_x :: number, spawn_y :: number, spawn_z :: number
	local heading = road_h or math.atan2(Z.y - sy, Z.x - sx)
	local ok_req, req = pcall(ncall, Squad.N_CREATE_VEHICLE_TRACKED[1], Squad.N_CREATE_VEHICLE_TRACKED[2],
		vehicle_model, sx, sy, sz, heading)
	if not ok_req or type(req) ~= "number" or req == 0 then
		zone_spawn_fail(Z, "VISE::_CREATE_VEHICLE_TRACKED refused Buffalo model 0x4A107770FE63D53A; result="
			.. tostring(req))
		return
	end
	Z.chase_gap = 0.0 -- (the big bank: Squad.chase_limit)
	Z.spawn_state = { vehicle_req = req, vehicle_model = vehicle_model, cop_model = cop_model,
		sx = sx, sy = sy, sz = sz, heading = heading,
		lead_ff50 = lead_ff50, extra = places > 0, hunt = Z.far ~= nil,
		partner_roll = places >= 2 or places == 0 and math.random() < (tonumber(CFG.zone_partner_chance) or 0.5) }
	if LOGS then log_(string.format("VISE tracked cruiser request bank=%d id=%d model=%s spawn=(%.1f,%.1f,%.1f), %s, target=(%.1f,%.1f,%.1f)",
		Z.i, req, tostring(vehicle_model), sx, sy, sz, tostring(spawn_how), Z.x, Z.y, Z.z)) end
end
Squad.marksmen_late = zone_spawn_cruiser -- zone_retreat_tick stands above it


-- ============================================================================
-- PROTECTED FEATURE: GTA VI NATIVE POLICE HELICOPTER MAP BLIP
-- This block is the dedicated, verified implementation for the helicopter's
-- REAL GTA VI MAP blip. Preserve it during all ZED_BankHeist/AI edits and bug fixes.
-- Do NOT replace it with a custom HUD marker, generic entity-blip native,
-- coordinate-only blip, or a different blip style/attachment sequence.
-- Required working sequence:
--   1) MAP::BLIP_ADD_FOR_COORDS using blip_style_cop_persistent (0xE793A75A)
--   2) HUD::SET_BLIP_SPRITE using blip_heli (0xF41EFBB0)
--   3) 0x62918CED7CBC0752 attachment using mode 0x48C76438, flags 0, enabled=true
-- BLIP_ADD_FOR_ENTITY returns 0 in plugin calls; do not switch back to it.
-- Keep creation, attachment, handle storage (H.map_blip), and removal paired.
-- If changing this feature is explicitly requested, modify ONLY this isolated
-- section and its matching spawn call; preserve the native sequence above.
-- ============================================================================
local function zone_helicopter_blip_remove(H: any): ()
	if H.map_blip and H.map_blip > 0 then Squad.blip_away(H.map_blip) end -- asked again until it is gone
	H.map_blip = nil
end

-- PROTECTED FEATURE: keep this helper paired with zone_helicopter_blip_remove
-- and the spawn-time invocation below. See the protection contract above.
local function zone_helicopter_blip_create(Z: any, H: any): boolean
	if H.map_blip and H.map_blip > 0 then
		local ok, exists = pcall(ncall,
			Squad.N_DOES_BLIP_EXIST[1], Squad.N_DOES_BLIP_EXIST[2], H.map_blip)
		if ok and exists == true then return true end
		H.map_blip = nil
	end
	if not zone_entity_exists(H.vehicle) then return false end

	-- GTA VI's BLIP_ADD_FOR_ENTITY consistently returns 0 from plugin calls.
	-- Create a real native map blip at the helicopter's current position, then
	-- attach that blip to the helicopter with the game's native attachment call.
	local hx, hy, hz = nat(N.GET_ENTITY_COORDS, H.vehicle, true)
	if type(hx) ~= "number" or type(hy) ~= "number" or type(hz) ~= "number" then
		if LOGS then log_("helicopter blip creation failed: unable to read helicopter coordinates bank=" .. tostring(Z.i)) end
		return false
	end

	-- This persistent police style is verified to draw from plugins; blip_style_cop does not.
	local police_style = 0xE793A75A -- joaat("blip_style_cop_persistent")
	local ok, bid = pcall(ncall,
		Squad.N_BLIP_ADD_FOR_COORDS[1], Squad.N_BLIP_ADD_FOR_COORDS[2],
		police_style, hx, hy, hz)
	if not ok or type(bid) ~= "number" or bid <= 0 then
		if LOGS then log_("native helicopter point-blip creation failed for bank " .. tostring(Z.i) .. ": " .. tostring(bid)) end
		return false
	end

	local icon_ok, icon_err = pcall(ncall,
		Squad.N_SET_BLIP_SPRITE[1], Squad.N_SET_BLIP_SPRITE[2], bid, 0xF41EFBB0, true)
	if not icon_ok then
		local b = buffer.create(4)
		buffer.writei32(b, 0, bid)
		pcall(ncall, "MAP::REMOVE_BLIP", "buf->", b)
		if LOGS then log_("helicopter native blip sprite assignment failed: " .. tostring(icon_err)) end
		return false
	end

	-- Native entity attachment: (blip, entity, attachment mode, flags, enabled).
	local attach_ok, attached = pcall(ncall,
		Squad.N_BLIP_SET_ATTACHED_ENTITY[1], Squad.N_BLIP_SET_ATTACHED_ENTITY[2],
		bid, H.vehicle, 0x48C76438, 0, true)
	if not attach_ok or type(attached) ~= "number" or attached <= 0 or attached == -1 then
		local b = buffer.create(4)
		buffer.writei32(b, 0, bid)
		pcall(ncall, "MAP::REMOVE_BLIP", "buf->", b)
		if LOGS then log_("native helicopter blip entity attachment failed for bank " .. tostring(Z.i) .. ": " .. tostring(attached)) end
		return false
	end

	H.map_blip = attached
	if LOGS then log_("GTA VI native helicopter blip created and entity-attached; bank=" .. tostring(Z.i)) end
	return true
end

-- One non-combat Buzzard patrol per active red zone.
-- HUD cue and map icon only show while he sees her; the map icon is attached to the helicopter entity.

local function zone_helicopter_delete(H: any): ()
	if not H then return end
	Squad.unit_adopt(H.vehicle_req)
	Squad.unit_adopt(H.pilot_req)
	H.vehicle_req, H.pilot_req = nil, nil
	zone_helicopter_blip_remove(H)
	if H.pilot and zone_entity_exists(H.pilot) then
		Squad.erase(H.pilot)
	end
	Squad.gunners_gone(H)
	if H.vehicle and zone_entity_exists(H.vehicle) then
		Squad.erase(H.vehicle)
	end
end

local HELI_AGAIN = 12.0 -- seconds after one is shot down until the next one is sent
-- the wrecks of a zone; true = there are still some
function Squad.heli_wrecks(Z: any, dt: number): boolean
	local list = Z.wrecks
	if not list then return false end
	for i = #list, 1, -1 do
		if zone_entity_exists(list[i].vehicle) then Squad.heli_down(Z, list[i], dt) else list[i].gone = true end
		if list[i].gone then
			zone_helicopter_delete(list[i])
			table.remove(list, i)
		end
	end
	return #list > 0
end
-- THE HELICOPTER IS DOWN: shot down, crashed, pilot dead or out of it. Its map icon and marker go at once, nobody gives it orders any more; the
-- wreck stays while she can see it and goes when she is zone_cruiser_despawn_distance away, or after 45 s once she does not look (40 m or more).
-- true = it is down. From then on it stands in Z.wrecks and Z.helicopter is free for the next one.
function Squad.heli_down(Z: any, H: any, dt: number): boolean
	if not H.vehicle or not H.pilot then return false end
	if not H.down then
		H.down_look = (H.down_look or 0.0) - dt
		if H.down_look > 0.0 then return false end
		H.down_look = 0.5
		local alive = zone_entity_exists(H.pilot) and not Squad.down(H.pilot)
		local ok, inside = pcall(ncall, "PED::IS_PED_IN_VEHICLE", "h,h,b,b,b->b", H.pilot, H.vehicle, false, false, false)
		if ok and inside == true then H.was_seated, H.out_n = true, 0 end
		if H.was_seated and ok and inside == false then H.out_n += 1 end -- three looks in a row, one wrong reading is not enough
		local okv, speed = pcall(ncall, SLOW.N_GET_ENTITY_SPEED[1], SLOW.N_GET_ENTITY_SPEED[2], H.vehicle)
		local height = nat(Squad.N_ABOVE_GROUND, H.vehicle, false)
		local sits = okv and type(speed) == "number" and speed < 1.0 and type(height) == "number" and height < 3.0
		H.sits_t = sits and (H.sits_t or 0.0) + 0.5 or 0.0
		local why = nil
		if wrecked(H.vehicle) then why = "it is wrecked"
		elseif not alive then why = "the pilot is dead or knocked out"
		elseif H.was_seated and H.out_n >= 3 then why = "the pilot has left it"
		elseif H.sits_t >= 10.0 then why = "it has been sitting on the ground for 10 s" end
		if not why then return false end
		H.down, H.down_t = true, 0.0
		zone_helicopter_blip_remove(H)
		H.mark, H.mark_alpha, H.blip_alpha = nil, 0.0, 0.0
		if alive and H.was_seated and H.out_n >= 3 then
			Z.cops = Z.cops or {}
			table.insert(Z.cops, H.pilot) -- goes home with the others
			H.pilot_out = true
		end
		if LOGS then log_("clean-up: the helicopter is down (" .. why .. "), map icon and marker removed; bank=" .. tostring(Z.i)) end
		-- the wreck is looked after on its own, so the next helicopter does not have to wait until it is gone
		Z.wrecks = Z.wrecks or {}
		table.insert(Z.wrecks, H)
		Z.helicopter = nil
		-- each one that is lost makes the next wait longer (nine helicopters in one robbery, vise.log, build .194)
		Z.helis_lost = (Z.helis_lost or 0) + 1
		Z.helicopter_cooldown, Z.wreck_seen = HELI_AGAIN * math.min(4, Z.helis_lost), true
		if Z.i == 99 then -- the big bank: as often as it takes, sooner and sooner (wished by the user, build .308)
			Z.helicopter_cooldown = Squad.heli_again(Z)
			if LOGS then log_(string.format("helicopter: the next one comes in %.0f s; bank=99", Z.helicopter_cooldown)) end
		end
		return true
	end
	H.down_t += dt
	if metres_from_her(H.vehicle) >= math.max(50.0, tonumber(CFG.zone_cruiser_despawn_distance) or 175.0)
		or (H.down_t >= 45.0 and unseen(H.vehicle, 40.0)) then
		if H.pilot_out then H.pilot = nil end
		zone_helicopter_delete(H)
		H.gone = true
		if LOGS then log_("clean-up: helicopter wreck taken away; bank=" .. tostring(Z.i)) end
	end
	return true
end

-- Visual contact, not distance from the bank, controls helicopter pursuit.
-- GTA's clear-LOS test is evaluated from the police pilot to the player each tick.
local function zone_helicopter_has_visual(H: any, player_ped: any): boolean
	if not H or not H.pilot or not player_ped then return false end
	if not zone_entity_exists(H.pilot) or not zone_entity_exists(player_ped) then return false end
	if not cached_los(H, H.pilot, player_ped) then return false end
	-- LOS is the sole gate for native wanted-search reports. Do not maintain
	-- a parallel Lua last-seen position; GTA owns the search state.
	H.search_los_log_ticks = (H.search_los_log_ticks or 0) + 1
	if H.search_los_log_ticks >= 120 then
		H.search_los_log_ticks = 0
		if LOGS then log_("helicopter visual confirmed; native wanted-search reporting eligible") end
	end
	return true
end

-- ONCE HE HAS RECOGNIZED HER the pilot belongs to the game's own police AI: he may react to what happens again, gets TASK::TASK_POLICE once (the
-- game's behaviour for police peds: pursuit, sight, search), and then this mod keeps its hands off - no circles, no search flight, no reports in
-- his name. (As wished, 2026-12-30.) Eight seconds after the stars are gone he gets his patrol over the bank back.
-- Backup, once per pursuit: TASK::TASK_HELI_CHASE, the game's helicopter chase order, when TASK_POLICE is refused or leaves him hanging still far
-- from her (zone_helicopter_watch). It keeps him right above her, so it is not the first choice.
Squad.N_TASK_POLICE = { "0xA3F46D34A1C2DB17", "h,b->b" }
Squad.N_TASK_HELI_CHASE = { "0xC72F525F537C4E24", "h,h,v3->" }
local function zone_helicopter_chase_backup(Z: any, H: any, player_ped: any, why: string): boolean
	H.backup = true
	local ok, err = pcall(ncall, Squad.N_TASK_HELI_CHASE[1], Squad.N_TASK_HELI_CHASE[2], H.pilot, player_ped, 0.0, 0.0, 35.0)
	if LOGS then log_(string.format("helicopter: %s, he gets the game's helicopter chase order instead (accepted=%s); bank=%s", why, ok and "true" or tostring(err), tostring(Z.i))) end
	return ok
end
local function zone_helicopter_task(Z: any, H: any, player_ped: any, wanted: number): boolean
	local player_valid = player_ped ~= nil and zone_entity_exists(player_ped)
	local pursuing = H.spotted == true and player_valid
		and (wanted > 0 or (tonumber(H.wanted_lost_timer) or 0.0) < 8.0)
	if pursuing and Z.i == 99 then
		H.flight_mode, H.target_ped, H.patrol_timer, H.follow_t = "follow", player_ped, 0.0, 99.0
		if LOGS then log_("helicopter: he is after her, our own flight order; bank=99") end
		return true
	end
	if pursuing then
		if H.flight_mode == "police_ai" and H.target_ped == player_ped then return true end
		pcall(ncall, "PED::SET_BLOCKING_OF_NON_TEMPORARY_EVENTS", "h,b->", H.pilot, false)
		pcall(ncall, "PED::SET_PED_ALERTNESS", "h,i32->", H.pilot, 3)
		pcall(ncall, "PED::SET_PED_KEEP_TASK", "h,b->", H.pilot, true)
		H.flight_mode, H.target_ped, H.patrol_timer, H.backup = "police_ai", player_ped, 0.0, false
		local ok, taken = pcall(ncall, Squad.N_TASK_POLICE[1], Squad.N_TASK_POLICE[2], H.pilot, false)
		if LOGS then log_(string.format("helicopter: the pilot is handed to the game's police AI (TASK_POLICE: %s); bank=%s", tostring(taken), tostring(Z.i))) end
		if not ok or taken == false then return zone_helicopter_chase_backup(Z, H, player_ped, "TASK_POLICE was refused") end
		return true
	end
	if H.flight_mode == "orbit" then return true end
	pcall(ncall, "PED::SET_BLOCKING_OF_NON_TEMPORARY_EVENTS", "h,b->", H.pilot, true) -- on patrol nothing breaks his flight order
	local null_handle = string.rep(string.char(0), 16)
	local tx, ty, tz = Z.x, Z.y, Z.z + Squad.heli_altitude(Z)
	local range_multiplier = math.max(0.1, tonumber(CFG.zone_helicopter_range_multiplier) or 1.0)
	local radius = math.max(8.0, (CFG.zone_helicopter_orbit_radius or 48.0) * range_multiplier)
	local speed = CFG.zone_helicopter_speed or 20.0
	-- the task has a flight height of its own next to the target point: both go down together
	local max_height = math.max(20, math.floor(math.max(tonumber(CFG.zone_helicopter_max_height) or 30, Squad.heli_altitude(Z) + 10.0)))
	local ok, err = pcall(ncall, Squad.N_TASK_HELI_MISSION[1], Squad.N_TASK_HELI_MISSION[2], H.pilot, H.vehicle, null_handle, null_handle, tx, ty, tz, 4, speed, radius, -1.0, max_height, -1.0, 16, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0)
	if not ok then
		if LOGS then log_("Buzzard orbit mission failed for bank " .. tostring(Z.i) .. ": " .. tostring(err)) end
		return false
	end
	H.flight_mode, H.target_ped, H.patrol_timer = "orbit", nil, 0.0
	if LOGS then log_(string.format("Buzzard flight mode=orbit bank=%s, patrol height %.0f m, at most %d m", tostring(Z.i), Squad.heli_altitude(Z), max_height)) end
	return true
end

-- GTA VI 1.0.2.1 removed the classic GTA V colour setters. Paint is fitted
-- with catalog mod items. These are the 34 named "Paint N" item hashes in the
-- Buzzard's own model-part list (Kerosene data/vehicle_model_parts.txt +
-- vehicle_parts.txt, build 1.0.2.1), not hashes borrowed from another vehicle.
-- Resolve their actual RGB through the game's verified paint-RGB native and
-- select the darkest item at runtime; never assume a numbered paint is black.
local BUZZARD_PAINT_ITEMS = {
	0x049E7BCC, 0x07446F7B, 0x0C791A3B, 0x0CB69A73, 0x1BAB7252, 0x201D1CB3,
	0x2CAA6AFB, 0x349EBDE0, 0x3FEE5791, 0x43549B06, 0x4580220B, 0x4EC7ED18,
	0x542EBF8B, 0x5EFDCEED, 0x5FA909BF, 0x654EB661, 0x77E58CA7, 0x7D8D706C,
	0x8C773885, 0x98CC6299, 0x9ED12E4B, 0xA754ACA4, 0xAC499A0A, 0xADE2A827,
	0xB248091C, 0xBA1CCE2D, 0xBE2AB100, 0xBF536A49, 0xC3A8A3FB, 0xC47597F9,
	0xE2D87E86, 0xE8F50CF5, 0xFDCFC205, 0xFE99FBE0,
}
-- The darkest of them for every paint slot of the game (body, second and third colour, accent). A slot's paint is read back and fitted again when
-- something else is in it: the game may put its own police colours on after ours. A livery (stripes, lettering) is taken off, it covers the paint.
Squad.N_ITEM_SLOT = { "0xAC7E989CA0303B7A", "u32->u32" } -- VEHICLE::_GET_VEHICLE_MOD_ITEM_SLOT
Squad.N_SLOT_ITEM = { "0x5F92584040AFFA8B", "h,u32->u32" } -- VEHICLE::_GET_CURRENT_MOD_ITEM_IN_SLOT_ON_VEHICLE
Squad.N_ITEM_REMOVE = { "0xBAF45734DD937C4E", "h,u32->" } -- VEHICLE::_REMOVE_MOD_ITEM_FROM_VEHICLE
local LIVERY_SLOTS = { 0x805D8F10, 0x46268FEE } -- livery / wrap, livery layer 2
local FACTORY_SLOTS = { 0x45080836, 0x6111A819, 0x0EE0D415, 0xAF7C31EC } -- factory paint, first to third premix: only written to vise.log
local BLACK_MOST = 40 -- the brightest channel a "black" may have
local BLACK = { at = 1, slots = {} :: { [number]: any }, n = 0 }
-- a few items per tick, once per game start; true when it is through
local function black_scan(): boolean
	if BLACK.at > #BUZZARD_PAINT_ITEMS then return true end
	local rb, gb, bb = buffer.create(4), buffer.create(4), buffer.create(4)
	for _ = 1, 4 do
		local item = BUZZARD_PAINT_ITEMS[BLACK.at]
		if not item then break end
		BLACK.at += 1
		local ok, has_rgb = pcall(ncall, "VEHICLE::_GET_PURCHASABLE_PAINT_RGB", "u32,buf,buf,buf->b", item, rb, gb, bb)
		if ok and has_rgb == true then
			local c = { math.clamp(buffer.readi32(rb, 0), 0, 255), math.clamp(buffer.readi32(gb, 0), 0, 255), math.clamp(buffer.readi32(bb, 0), 0, 255) }
			local slot = nat(Squad.N_ITEM_SLOT, item)
			slot = type(slot) == "number" and slot > 0 and slot < 4294967295 and slot or 0 -- 0 = unknown: fitted, but cannot be read back
			local luma = c[1] * 0.2126 + c[2] * 0.7152 + c[3] * 0.0722
			local best = BLACK.slots[slot]
			if math.max(c[1], c[2], c[3]) <= BLACK_MOST and (not best or luma < best.luma) then
				if not best then BLACK.n += 1 end
				BLACK.slots[slot] = { item = item, luma = luma, c = c }
			end
		end
	end
	if BLACK.at <= #BUZZARD_PAINT_ITEMS then return false end
	for slot, P in pairs(BLACK.slots) do
		if LOGS then log_(string.format("helicopter paint: slot 0x%08X gets 0x%08X, rgb %d %d %d", slot, P.item, P.c[1], P.c[2], P.c[3])) end
	end
	if BLACK.n == 0 then if LOGS then log_("helicopter paint: the game offers no near-black paint for this model") end end
	return true
end
-- every tick; looks at the paint once a second for 10 s, then every 5 s
local function zone_helicopter_keep_black(H: any, bank_id: number, dt: number): ()
	if not zone_entity_exists(H.vehicle) or not black_scan() or BLACK.n == 0 then return end
	H.paint_t = (H.paint_t or 0.0) - dt
	if H.paint_t > 0.0 then return end
	H.paint_looks = (H.paint_looks or 0) + 1
	H.paint_t = H.paint_looks <= 10 and 1.0 or 5.0
	local wrong, fitted = 0, 0
	for slot, P in pairs(BLACK.slots) do
		local now = slot ~= 0 and nat(Squad.N_SLOT_ITEM, H.vehicle, slot) or nil
		if now == P.item then
			fitted += 1
		elseif slot ~= 0 or H.paint_looks <= 3 then
			wrong += 1
			pcall(ncall, "VEHICLE::_ADD_MOD_ITEM_TO_VEHICLE", "h,u32,b->", H.vehicle, P.item, false)
		end
	end
	for _, slot in ipairs(LIVERY_SLOTS) do
		local livery = nat(Squad.N_SLOT_ITEM, H.vehicle, slot)
		if type(livery) == "number" and livery > 0 and livery < 4294967295 and (H.livery_n or 0) < 10 then
			H.livery_n = (H.livery_n or 0) + 1
			nat(Squad.N_ITEM_REMOVE, H.vehicle, livery)
			if LOGS then log_(string.format("helicopter paint: livery 0x%08X taken off; bank=%s", livery, tostring(bank_id))) end
		end
	end
	if H.paint_looks == 3 then
		local t = {}
		for _, slot in ipairs(FACTORY_SLOTS) do
			local v = nat(Squad.N_SLOT_ITEM, H.vehicle, slot)
			t[#t + 1] = type(v) == "number" and string.format("0x%08X", v) or tostring(v)
		end
		if LOGS then log_("helicopter paint: factory paint / premix slots hold " .. table.concat(t, " ") .. "; bank=" .. tostring(bank_id)) end
	end
	local state = string.format("%d of %d slots black", fitted, BLACK.n)
	if state ~= H.paint_state then
		H.paint_state = state
		if LOGS then log_(string.format("helicopter paint: %s, %d fitted now (look %d); bank=%s", state, wrong, H.paint_looks, tostring(bank_id))) end
	end
end

-- HUD cue and map icon of the helicopter, for as long as it exists: while the red zone runs (zone_helicopter tick) AND while it withdraws or
-- keeps chasing after the zone expired (zone_retreat_tick). Before, the cue froze at its last value when the zone ended.
function Squad.heli_mark(Z: any, H: any, player_ped: any, step: number): ()
	-- Both marks (map icon and HUD cue) only while the pilot SEES her, whatever her wanted level. Fade the cue's scale with
	-- distance and fully remove it outside the HUD cue radius; recreate it if the
	-- player comes back into range. The attached blip follows the aircraft itself.
	local hx, hy, hz = nat(N.GET_ENTITY_COORDS, H.vehicle, true)
	local px, py, pz = nil, nil, nil
	if player_ped and zone_entity_exists(player_ped) then px, py, pz = nat(N.GET_ENTITY_COORDS, player_ped, true) end
	if type(hx) == "number" and type(hy) == "number" and type(hz) == "number"
		and type(px) == "number" and type(py) == "number" and type(pz) == "number" then
		local marker_distance = dist(hx, hy, hz, px, py, pz)
		local clear_los = zone_helicopter_has_visual(H, player_ped)
		local los_step = math.max(0.0, tonumber(step) or 0.0)
		if H.blip_los_candidate ~= clear_los then
			H.blip_los_candidate = clear_los
			H.blip_los_candidate_elapsed = 0.0
		end
		if H.blip_los_stable == nil then H.blip_los_stable = false end
		if H.blip_los_stable ~= H.blip_los_candidate then
			H.blip_los_candidate_elapsed = math.max(0.0, tonumber(H.blip_los_candidate_elapsed) or 0.0) + los_step
			if H.blip_los_candidate_elapsed >= (H.blip_los_stable and 1.0 or 0.4) then -- a glimpse is not enough, and it does not flicker behind a pillar
				H.blip_los_stable = H.blip_los_candidate
				H.blip_los_candidate_elapsed = 0.0
			end
		else
			H.blip_los_candidate_elapsed = 0.0
		end
		-- Up to build .145 both stayed for the whole chase once he had identified her, also deep under the bank.
		local blip_los = H.blip_los_stable == true
		if Z.i == 99 then
			Squad.heli_icon(H, player_ped, hx, hy, hz, los_step)
		elseif not blip_los then
			if H.map_blip then zone_helicopter_blip_remove(H) end
			H.blip_watch = 0.0
		elseif not H.map_blip then
			if (H.blip_wait or 0.0) <= 0.0 then
				H.blip_wait = 1.0
				zone_helicopter_blip_create(Z, H)
			end
		else
			-- Looked at once a second, made again when the game dropped it. MAP::DOES_BLIP_EXIST only answers for blips of the calling
			-- script and VISE ticks run under several, so the coordinates are asked: 0, 0, 0 = gone (VISE docs, game-ui-framework.md).
			H.blip_watch = (H.blip_watch or 0.0) + los_step
			if H.blip_watch >= 1.0 and (H.blip_remade or 0) < 20 then
				H.blip_watch = 0.0
				local ok, bx, by = pcall(ncall, "MAP::GET_BLIP_COORDS", "i32->v3", H.map_blip)
				if ok and (type(bx) ~= "number" or (bx == 0 and by == 0)) then
					H.blip_remade = (H.blip_remade or 0) + 1
					zone_helicopter_blip_remove(H)
					local made = zone_helicopter_blip_create(Z, H)
					if LOGS then log_(string.format("helicopter map icon was gone, made again: %s (%d); bank=%s", tostring(made), H.blip_remade, tostring(Z.i))) end
				end
			end
		end
		H.blip_wait = math.max(0.0, (H.blip_wait or 0.0) - los_step)
		local fade_start = math.max(0.0, tonumber(CFG.zone_helicopter_marker_fade_start) or 250.0)
		local fade_end = math.max(fade_start + 1.0, tonumber(CFG.zone_helicopter_marker_fade_end) or 450.0)
		local far = math.clamp((marker_distance - fade_start) / math.max(1.0, fade_end - fade_start), 0.0, 1.0)
		local in_range = blip_los and marker_distance < fade_end
		local range_alpha = if in_range then 1.0 - far else 0.0
		local wanted_for_blip = tonumber(nat(N.GET_WANTED, player_ped)) or 0
		local min_x, max_x, min_y, max_y = 0.12, 0.91, 0.12, 0.90
		local cx, cy = (min_x + max_x) * 0.5, (min_y + max_y) * 0.5
		local half_w, half_h = (max_x - min_x) * 0.5, (max_y - min_y) * 0.5
		local sx_buf, sy_buf = buffer.create(4), buffer.create(4)
		local project_ok, on_screen = pcall(ncall,
			Squad.N_ESP_WORLD_TO_SCREEN[1], Squad.N_ESP_WORLD_TO_SCREEN[2], hx, hy, hz, sx_buf, sy_buf)
		on_screen = project_ok and on_screen == true
		local bearing = 0.0
		if not on_screen then
			local dx_s, dy_s = 0.0, 0.0
			local cam_ok, cam_rx, _, cam_rz = pcall(nat, N.CAM_ROT, 2) -- "CAM::GET_GAMEPLAY_CAM_ROT" does not exist: a failed lookup every frame
			if cam_ok and type(cam_rx) == "number" and type(cam_rz) == "number" and marker_distance > 0.001 then
				local pitch, yaw = cam_rx, cam_rz -- radians in this build
				if math.abs(pitch) > 6.3 or math.abs(yaw) > 6.3 then pitch, yaw = math.rad(pitch), math.rad(yaw) end
				local cp, sp, cyr, syr = math.cos(pitch), math.sin(pitch), math.cos(yaw), math.sin(yaw)
				local inv_d = 1.0 / marker_distance
				local tx, ty, tz = (hx - px) * inv_d, (hy - py) * inv_d, (hz - pz) * inv_d
				dx_s = cyr * tx + syr * ty
				dy_s = -(syr * sp * tx - cyr * sp * ty + cp * tz)
			end
			if math.abs(dx_s) > 0.0001 or math.abs(dy_s) > 0.0001 then
				bearing = math.atan2(dx_s, -dy_s)
			end
		end
		H.mark = {
			anchor_x = cx, anchor_y = cy, visible = on_screen, offscreen = not on_screen,
			in_range = in_range, target_alpha = (not on_screen) and range_alpha or 0.0,
			scale = 1.0 - 0.4 * far, bearing = bearing, above = hz - pz > 8.0,
		}
		-- The native GTA VI map icon is created/attached only by the protected
		-- zone_helicopter_blip_create() helper above. This block controls the
		-- separate custom HUD cue; do not conflate the two marker systems.
		if H._marker_los ~= blip_los or H._marker_raw_los ~= clear_los then
			H._marker_los, H._marker_raw_los = blip_los, clear_los
			if LOGS then log_(string.format("helicopter marks: sees her now=%s, shown=%s, %.0f m",
				tostring(clear_los), tostring(blip_los), marker_distance)) end
		end
	end
end

-- While she is wanted but not recognized yet: a patrol that hangs still although she is far away has lost its flight order, it gets it again.
-- Writes the speed to vise.log for the first seconds of a pursuit and after the chase order.
local function zone_helicopter_watch(Z: any, H: any, player_ped: any, wanted: number, dt: number): ()
	if wanted <= 0 or not zone_entity_exists(player_ped) then
		H.watch, H.still = nil, 0.0
		return
	end
	if not H.watch or H.watch_mode ~= H.flight_mode then
		H.watch, H.watch_mode, H.watch_log, H.still = 0.0, H.flight_mode, 0.0, 0.0
	end
	H.watch += dt
	H.again = math.max(0.0, (H.again or 0.0) - dt)
	local ok, v = pcall(ncall, SLOW.N_GET_ENTITY_SPEED[1], SLOW.N_GET_ENTITY_SPEED[2], H.vehicle)
	local hx, hy = nat(N.GET_ENTITY_COORDS, H.vehicle, true)
	local px, py = nat(N.GET_ENTITY_COORDS, player_ped, true)
	if not ok or type(v) ~= "number" or type(hx) ~= "number" or type(px) ~= "number" then return end
	local away = math.sqrt((hx - px) ^ 2 + (hy - py) ^ 2)
	if H.watch <= 5.0 and H.watch >= H.watch_log then
		H.watch_log += 1.0
		if LOGS then log_(string.format("helicopter flight: %s for %.1f s, speed %.1f m/s, %.0f m from her; bank=%s", tostring(H.flight_mode), H.watch, v, away, tostring(Z.i))) end
	end
	if H.flight_mode == "follow" then return end
	if H.flight_mode ~= "orbit" then
		-- the game flies him now; the backup when he hangs still far away
		H.still = v < 2.0 and away > 80.0 and (H.still or 0.0) + dt or 0.0
		if H.still >= 4.0 and not H.backup then
			H.still = 0.0
			zone_helicopter_chase_backup(Z, H, player_ped, string.format("he hung still for 4 s, %.0f m from her", away))
		end
		return
	end
	H.still = v < 2.0 and away > 60.0 and (H.still or 0.0) + dt or 0.0
	if H.still >= 0.6 and H.again <= 0.0 and (H.again_n or 0) < 8 then
		H.again, H.again_n, H.still = 4.0, (H.again_n or 0) + 1, 0.0
		local mode = H.flight_mode
		H.flight_mode = nil
		zone_helicopter_task(Z, H, player_ped, wanted)
		if LOGS then log_(string.format("helicopter flight: it hung still, %s ordered again (%d); bank=%s", tostring(mode), H.again_n, tostring(Z.i))) end
	end
end

-- Looks for the game's own police helicopters while she is wanted (same pilot model, not one of ours) and measures their height above the ground:
-- every 5 s through the ped pool, 48 people per tick.
Squad.N_NO_ROOF_HEIGHT = { "VEHICLE::SET_VEHICLE_DISABLE_HEIGHT_MAP_AVOIDANCE", "h,b->" }
Squad.N_COLLIDED = { "0x38B06F0020E78AE1", "h->b" } -- ENTITY::HAS_ENTITY_COLLIDED_WITH_ANYTHING
local function native_heli_look(dt: number): ()
	if NATIVE.at < 0 then
		NATIVE.t -= dt
		if NATIVE.t > 0.0 then return end
		local ok, count = pcall(ncall, "VISE::_POOL_SNAPSHOT", "i32->i32", 0)
		NATIVE.t = 5.0
		if not ok or type(count) ~= "number" or count < 1 then return end
		NATIVE.at, NATIVE.count = 0, count
	end
	for _ = 1, 48 do
		if NATIVE.at >= NATIVE.count then
			NATIVE.at = -1
			return
		end
		local ok, p = pcall(ncall, "VISE::_POOL_SNAPSHOT_AT", "i32,i32->h", 0, NATIVE.at)
		NATIVE.at += 1
		if ok and type(p) == "string" and vise.native.handle_valid(p) then
			local model = nat(N.GET_ENTITY_MODEL, p)
			local ours = false
			for _, Z in pairs(SLOW.heist.zones) do
				if Z.helicopter and Z.helicopter.pilot == p then ours = true end
			end
			if not ours and model ~= nil and Core.model_key(model) == Core.model_key(PILOT_MODEL) then
				local h = nat(Squad.N_ABOVE_GROUND, p, false)
				if type(h) == "number" and h > 8.0 and h < 300.0 then -- not on the ground
					NATIVE.n = math.min(NATIVE.n + 1, 50)
					NATIVE.h += (h - NATIVE.h) / NATIVE.n
					pcall(vise.storage.set, "native_heli_height", { n = NATIVE.n, h = NATIVE.h })
					if LOGS then log_(string.format("helicopter height: one of the game's own flies %.0f m above the ground (average %.0f m, %d readings)", h, NATIVE.h, NATIVE.n)) end
				end
			end
		end
	end
end

-- HOW FULL THE GAME IS, looked at before each car or helicopter of ours: its tables hold 600 people and 700 vehicles (VISE, entity-lifecycle-1.0.2.1.md). Ten free
-- places for vehicles and twenty for people stay for the game, else we wait. Written to vise.log every time, so a crash right after one of our cars can be judged (build .189: the game stopped itself a few frames after
-- a helicopter was asked for, with nothing of ours in the call stack).
function Squad.room_for_more(what: string): boolean
	local function count(kind: number, usual: number): (number, number) -- _POOL_GET_COUNT and not _POOL_SNAPSHOT: that one would swap the list ZED_NPC.luau walks through
		local ok, n = pcall(ncall, "VISE::_POOL_GET_COUNT", "i32->i32", kind)
		local ok2, most = pcall(ncall, "VISE::_POOL_GET_CAPACITY", "i32->i32", kind)
		return ok and type(n) == "number" and n or -1, ok2 and type(most) == "number" and most > 0 and most or usual
	end
	local peds, peds_most = count(0, 600)
	local cars, cars_most = count(1, 700)
	-- places left, not per cent: a normal street already holds 640 to 657 of 700 vehicles (vise.log, build .192). With "90 % full" no unit ever came.
	local fine = peds < peds_most - 20 and cars < cars_most - 10
	Squad.spawn_n = (Squad.spawn_n or 0) + 1
	if LOGS then log_(string.format("spawn %d: %s, the game holds %d of %d people and %d of %d vehicles%s", Squad.spawn_n, what, peds, peds_most, cars, cars_most, fine and "" or ": too full, waiting")) end
	return fine
end
-- THE GAME'S OWN POLICE HELICOPTER TAKES OVER (wished by the user): once it is on the scene and after her, ours flies away and is taken away out of her sight, and no
-- new one of ours comes as long as the game's is there. On the scene = in the air, a police pilot at the stick (the same person model as ours, seen in the game),
-- not one of ours, within zone_helicopter_relief_range of her for a second while she has stars. Gone = dead, down or 200 m further away for ten seconds.
-- All people of the game are looked through for a police pilot, 48 in a tick, a new round every 2 s; the one that is found is simply asked where it is.
Squad.GAME_HELI = { car = nil :: any, near = 0.0, far = 0.0, on = false, at = -1, count = 0, wait = 0.0, stamp = -1 }
function Squad.game_heli(her: any, dt: number): boolean
	local G = Squad.GAME_HELI
	if CFG.zone_helicopter_relief == false or not her or SLOW.paused then G.on = false return false end
	if G.stamp == SLOW.frames then return G.on end -- once a frame, however many banks ask
	G.stamp = SLOW.frames
	local px, py, pz = nat(N.GET_ENTITY_COORDS, her, true)
	if type(px) ~= "number" then return G.on end
	local wanted = (tonumber(nat(N.GET_WANTED, her)) or 0) > 0
	local away = nil :: number?
	if G.car then
		local pilot = zone_entity_exists(G.car) and not wrecked(G.car) and nat({ "VEHICLE::GET_PED_IN_VEHICLE_SEAT", "h,i32->h" }, G.car, -1) or nil
		local x, y, z = nat(N.GET_ENTITY_COORDS, G.car, true)
		local up = nat(Squad.N_ABOVE_GROUND, G.car, false)
		if pilot and zone_entity_exists(pilot) and not Squad.down(pilot) and type(x) == "number" and type(up) == "number" and up > 8.0 then away = dist(x, y, z, px, py, pz) end
	end
	local reach = math.clamp(tonumber(CFG.zone_helicopter_relief_range) or 400.0, 50.0, 1000.0)
	G.near = wanted and away and away <= reach and G.near + dt or 0.0
	G.far = (not away or away > reach + 200.0) and G.far + dt or 0.0
	if not G.on and G.near >= 1.0 then
		G.on = true
		if LOGS then log_(string.format("helicopter: the game's own police helicopter is after her, %.0f m away: ours leaves (not the one of the big bank)", away or 0.0)) end
	elseif G.far >= 10.0 or not wanted and G.on and G.near == 0.0 and G.far > 3.0 then
		if G.on then if LOGS then log_("helicopter: the game's own police helicopter is gone") end end
		G.on, G.car, G.far = false, nil, 0.0
	end
	if G.car and away or not wanted then return G.on end
	-- looks for one
	if G.at < 0 then
		G.wait -= dt
		if G.wait > 0.0 then return G.on end
		G.wait = 2.0
		local ok, count = pcall(ncall, "VISE::_POOL_SNAPSHOT", "i32->i32", 0) -- 0 = people, as the evacuation does it. Never 2 (objects): that crashed the game
		if not ok or type(count) ~= "number" or count < 1 then return G.on end
		G.at, G.count = 0, count
	end
	for _ = 1, 48 do
		if G.at >= G.count then G.at = -1 break end
		local ok, pilot = pcall(ncall, "VISE::_POOL_SNAPSHOT_AT", "i32,i32->h", 0, G.at)
		G.at += 1
		if not ok or type(pilot) ~= "string" or not vise.native.handle_valid(pilot) or not Squad.is_pilot(pilot) or nat(SLOW.N_IN_VEHICLE, pilot, false) ~= true then continue end
		local okv, v = pcall(ncall, "PED::GET_VEHICLE_PED_IS_USING", "h,b->h", pilot, false)
		if not okv or not zone_entity_exists(v) then continue end
		local model = nat(N.GET_ENTITY_MODEL, v)
		if model == nil or nat({ "VEHICLE::IS_THIS_MODEL_A_HELI", "u64->b" }, model) ~= true then continue end
		local ours = false
		for _, list in { SLOW.heist.zones, SLOW.heist.responses } do
			for _, Z in pairs(list) do
				if Z.helicopter and Z.helicopter.vehicle == v then ours = true end
				for _, W in ipairs(Z.wrecks or {}) do if W.vehicle == v then ours = true end end
			end
		end
		if not ours and not Squad.our_helis[v] then
			G.car, G.far, G.at = v, 0.0, -1
			break
		end
	end
	return G.on
end
Squad.our_helis = {} :: { [any]: boolean } -- every one that was ever ours, also while it leaves
-- ours flies away from her; true = it is gone
function Squad.heli_leaves(Z: any, H: any, her: any, dt: number): boolean
	if not H.leaving then
		H.leaving, H.leave_t = true, 0.0
		H.spotted, H.suspicion, H.target_ped, H.flight_mode = false, 0.0, nil, "leaving"
		zone_helicopter_blip_remove(H)
		H.mark, H.mark_alpha, H.blip_alpha = nil, 0.0, 0.0
		if H.low then
			H.low = false
			nat(Squad.N_NO_ROOF_HEIGHT, H.vehicle, false)
		end
	end
	H.leave_t += dt
	H.leave_again = (H.leave_again or 0.0) - dt
	local x, y, z = nat(N.GET_ENTITY_COORDS, H.vehicle, true)
	local px, py = nat(N.GET_ENTITY_COORDS, her, true)
	if type(x) == "number" and type(px) == "number" and H.leave_again <= 0.0 then -- said again now and then: she may drive the same way
		H.leave_again = 8.0
		local dx, dy = x - px, y - py
		local l = math.sqrt(dx * dx + dy * dy)
		if l < 1.0 then dx, dy, l = 1.0, 0.0, 1.0 end
		pcall(ncall, "PED::SET_BLOCKING_OF_NON_TEMPORARY_EVENTS", "h,b->", H.pilot, true)
		local none = string.rep(string.char(0), 16)
		local ok = pcall(ncall, Squad.N_TASK_HELI_MISSION[1], Squad.N_TASK_HELI_MISSION[2], H.pilot, H.vehicle, none, none, x + dx / l * 900.0, y + dy / l * 900.0, z + 60.0, 4,
			math.max(45.0, tonumber(CFG.zone_helicopter_speed) or 20.0), 40.0, -1.0, 120, -1.0, 16, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0)
		if H.leave_t <= dt then if LOGS then log_(string.format("helicopter: ours makes room for the game's own and flies away (accepted=%s); bank=%s", tostring(ok), tostring(Z.i))) end end
	end
	local far = metres_from_her(H.vehicle)
	if far < 600.0 and not (H.leave_t > 5.0 and unseen(H.vehicle, 150.0)) then return false end
	if LOGS then log_(string.format("helicopter: ours is gone, %.0f m from her; bank=%s", far, tostring(Z.i))) end
	zone_helicopter_delete(H)
	Z.helicopter, Z.helicopter_cooldown = nil, HELI_AGAIN
	return true
end
local function zone_spawn_helicopter(Z: any, player_ped: any, step: number): ()
	if not CFG.zone_helicopter_enabled then return end
	-- the one of the big bank stays, also when the game's own is there (wished by the user)
	local game_has = Squad.game_heli(player_ped, math.max(0.0, step or 0.0)) and not (Z.i == 99 and CFG.zone_big_helicopter_stays ~= false)
	if not Z.retreating then Squad.heli_wrecks(Z, math.max(0.0, step or 0.0)) end
	Z.helicopter_cooldown = math.max(0.0, (Z.helicopter_cooldown or 0.0) - math.max(0.0, step or 0.0))
	local H = Z.helicopter
	if not H and (game_has or Z.helicopter_cooldown > 0.0) then return end
	if not H then
		local angle = (Z.heli_spawn_angle or 0.0) + 1.35
		Z.heli_spawn_angle = angle
		local range_multiplier = math.max(0.1, tonumber(CFG.zone_helicopter_range_multiplier) or 1.0)
		local radius = (Z.r or 25.0) + ((CFG.zone_helicopter_spawn_radius or 90.0) * range_multiplier)
			+ (Z.i == 99 and math.clamp(tonumber(CFG.zone_big_helicopter_farther) or 80.0, 0.0, 300.0) or 0.0)
		local at = Z -- where it appears: near the bank, or near her when the chase is on
		if Squad.big_chase(Z, player_ped) then
			local cx, cy, cz = nat(N.GET_ENTITY_COORDS, player_ped, true)
			if type(cx) == "number" then at = { x = cx, y = cy, z = cz } end
		end
		local sx, sy, sz, how = Squad.hidden_spot(at, angle, radius, math.max(math.clamp(CFG.zone_helicopter_spawn_altitude or 30.0, 15.0, 80.0), Z.i == 99 and Squad.heli_altitude(Z) or 0.0), 10.0) -- big bank: above the roofs at once, one was wrecked after 5 s at 33 m
		if not sx then
			Z.helicopter_cooldown = 0.5
			return
		end
		if Z.spawn_state or not Squad.room_for_more("helicopter") then -- never while a car of ours is still being made
			Z.helicopter_cooldown = Z.spawn_state and 1.0 or 10.0
			return
		end
		local toward = math.atan2(at.y - (sy :: number), at.x - (sx :: number))
		local req_ok, req = pcall(ncall, Squad.N_CREATE_VEHICLE_TRACKED[1], Squad.N_CREATE_VEHICLE_TRACKED[2],
			CFG.zone_helicopter_model or "0x964E35F77D2E6F77", sx, sy, sz, toward)
		if not req_ok or type(req) ~= "number" or req == 0 then
			Z.helicopter_cooldown = CFG.zone_patrol_refresh or 5.0
			if LOGS then log_("Buzzard async vehicle spawn request failed for bank " .. tostring(Z.i) .. ": " .. tostring(req)) end
			return
		end
		Z.helicopter = { vehicle_req = req, sx = sx, sy = sy, sz = sz, heading = toward,
				patrol_timer = 0.0, flight_mode = nil, target_ped = nil, suspicion = 0.0, spotted = false,
				report_cooldown = 0.0, wanted_lost_timer = 0.0 }
		if LOGS then log_("Buzzard async vehicle spawn requested for bank " .. tostring(Z.i) .. " at " .. string.format("(%.1f, %.1f, %.1f), %s", sx, sy, sz, tostring(how))) end
		return
	end
	if H.vehicle then zone_helicopter_keep_black(H, Z.i, math.max(0.0, step or 0.0)) end
	if not H.vehicle then
		local status, entity = tracked_poll(H.vehicle_req)
		if status == "failed" then
			zone_helicopter_delete(H); Z.helicopter = nil
			Z.helicopter_cooldown = CFG.zone_patrol_refresh or 5.0
			if LOGS then log_("Buzzard vehicle model rejected by VISE tracked async spawner for bank " .. tostring(Z.i)) end
			return
		elseif status ~= "ready" then return end
		H.vehicle, H.vehicle_req = entity, nil
		Squad.heli_badge(entity, true)
		-- Paint is fitted after the pilot is seated, when the spawned aircraft's
		-- complete vehicle component and police setup are in place.
		-- Do not create a public helicopter marker at spawn; it is LOS-gated below.
		-- The asynchronous Buzzard creation completes at H.sx/H.sy/H.sz (well above ground).
		-- Start the engine immediately and spin the rotors before the pilot is created/seated.
		local engine_ok, engine_err = pcall(ncall,
			Squad.N_SET_VEHICLE_ENGINE_ON[1], Squad.N_SET_VEHICLE_ENGINE_ON[2], H.vehicle, true, true, false)
		local rotor_ok, rotor_err = pcall(ncall,
			Squad.N_SET_HELI_BLADES_FULL_SPEED[1], Squad.N_SET_HELI_BLADES_FULL_SPEED[2], H.vehicle)
		if not engine_ok or not rotor_ok then
			if LOGS then log_("Buzzard startup native failed for bank " .. tostring(Z.i)
				.. ": engine=" .. tostring(engine_err) .. " rotors=" .. tostring(rotor_err)) end
		end
		local pilot_model = PILOT_MODEL
		local ok, req = pcall(ncall, Squad.N_CREATE_PED_TRACKED[1], Squad.N_CREATE_PED_TRACKED[2],
			pilot_model, H.sx, H.sy, H.sz, H.heading)
		if not ok or type(req) ~= "number" or req == 0 then
			zone_helicopter_delete(H); Z.helicopter = nil
			Z.helicopter_cooldown = CFG.zone_patrol_refresh or 5.0
			if LOGS then log_("Buzzard pilot async spawn request failed (s_m_x_vd_policehelicopter_00) for bank " .. tostring(Z.i)) end
			return
		end
		H.pilot_req = req
		return
	end
	if not H.pilot then
		local status, entity = tracked_poll(H.pilot_req)
		if status == "failed" then
			zone_helicopter_delete(H); Z.helicopter = nil
			Z.helicopter_cooldown = CFG.zone_patrol_refresh or 5.0
			if LOGS then log_("Buzzard pilot creation failed (s_m_x_vd_policehelicopter_00) for bank " .. tostring(Z.i)) end
			return
		elseif status ~= "ready" then return end
		H.pilot, H.pilot_req = entity, nil
		Squad.heli_badge(H.vehicle, false)
		-- Since build .146 (asked for by the user) it only shows while the pilot sees her: made and taken away in Squad.heli_mark.
		pcall(ncall, Squad.N_SET_ENTITY_VISIBLE[1], Squad.N_SET_ENTITY_VISIBLE[2], H.pilot, true)
		pcall(ncall, Squad.N_SET_PED_INTO_VEH[1], Squad.N_SET_PED_INTO_VEH[2], H.pilot, H.vehicle, -1)
		-- Shots, alarms and the like must not break his flight order: without one the helicopter hangs still in the air until the next order
		-- (vise.log 2026-12-30, build .41: still at 114.4 m from her shots until the chase order).
		pcall(ncall, "PED::SET_BLOCKING_OF_NON_TEMPORARY_EVENTS", "h,b->", H.pilot, true)
		pcall(ncall, "PED::SET_PED_KEEP_TASK", "h,b->", H.pilot, true)
		-- Reassert startup after the pilot takes the seat; the flight task then takes over.
		pcall(ncall, Squad.N_SET_VEHICLE_ENGINE_ON[1], Squad.N_SET_VEHICLE_ENGINE_ON[2], H.vehicle, true, true, false)
		pcall(ncall, Squad.N_SET_HELI_BLADES_FULL_SPEED[1], Squad.N_SET_HELI_BLADES_FULL_SPEED[2], H.vehicle)
		local wanted = 0
		if player_ped and zone_entity_exists(player_ped) then wanted = tonumber(nat(N.GET_WANTED, player_ped)) or 0 end
		if not zone_helicopter_task(Z, H, player_ped, wanted) then
			zone_helicopter_delete(H); Z.helicopter = nil
			Z.helicopter_cooldown = CFG.zone_patrol_refresh or 5.0
			return
		end
		if LOGS then log_("native Buzzard airborne police patrol started; pilot=s_m_x_vd_policehelicopter_00 bank=" .. tostring(Z.i)) end
		return
	end
	if not zone_entity_exists(H.vehicle) or not zone_entity_exists(H.pilot) then
		zone_helicopter_delete(H); Z.helicopter = nil
		Z.helicopter_cooldown = CFG.zone_patrol_refresh or 5.0
		return
	end
	Squad.our_helis[H.vehicle] = true
	if Squad.heli_down(Z, H, math.max(0.0, tonumber(step) or 0.0)) then return end
	if H.leaving or game_has then
		Squad.heli_leaves(Z, H, player_ped, math.max(0.0, step or 0.0))
		return
	end
	Squad.heli_mark(Z, H, player_ped, step)
	if Z.i == 99 then Squad.gunners(Z, H, player_ped, math.max(0.0, step or 0.0)) end
	local wanted = 0
	if player_ped and zone_entity_exists(player_ped) then wanted = tonumber(nat(N.GET_WANTED, player_ped)) or 0 end
	-- Recognition is a latched state, not a one-frame mirror of wanted stars.
	-- GTA VI can briefly drop/rebuild the wanted state during dispatch hand-off; immediately
	-- clearing spotted here caused orbit -> chase -> orbit -> chase task thrashing.
	local dt = math.max(0.0, tonumber(step) or 0.0)
	H.suspicion = tonumber(H.suspicion) or 0.0
	H.report_cooldown = math.max(0.0, (H.report_cooldown or 0.0) - dt)
	H.wanted_lost_timer = tonumber(H.wanted_lost_timer) or 0.0
	local player_valid = player_ped ~= nil and zone_entity_exists(player_ped)
	if wanted > 0 then
		H.wanted_lost_timer = 0.0
	elseif H.spotted then
		H.wanted_lost_timer = H.wanted_lost_timer + dt
		-- Keep the native chase task through short wanted-level transitions. Only
		-- return to patrol after a sustained clean state, not a transient zero-star tick.
		if H.wanted_lost_timer >= 8.0 then
			H.spotted, H.suspicion, H.wanted_lost_timer = false, 0.0, 0.0
			H.target_ped = nil
		end
	else
		H.suspicion = 0.0
	end
	if wanted > 0 and not H.spotted and player_valid then
		local hx, hy, hz = nat(N.GET_ENTITY_COORDS, H.vehicle, true)
		local px, py, pz = nat(N.GET_ENTITY_COORDS, player_ped, true)
		local sight_range = math.max(50.0, tonumber(CFG.zone_helicopter_sight_range) or 450.0)
		local in_range = type(hx) == "number" and type(hy) == "number" and type(hz) == "number"
			and type(px) == "number" and type(py) == "number" and type(pz) == "number"
			and dist(hx, hy, hz, px, py, pz) <= sight_range
			and zone_helicopter_has_visual(H, player_ped)
		if in_range then
			H.suspicion = math.min(tonumber(CFG.zone_helicopter_suspicion_seconds) or 1.5, H.suspicion + dt)
		else
			H.suspicion = math.max(0.0, H.suspicion - dt * 2.0)
		end
		local threshold = math.max(0.25, tonumber(CFG.zone_helicopter_suspicion_seconds) or 1.5)
		if H.suspicion >= threshold and H.report_cooldown <= 0.0 then
			-- REPORT_POLICE_SPOTTED_PLAYER expects an incident slot/type, not PLAYER_ID.
			-- PLAYER_ID is not a valid argument here (the previous call returned a
			-- garbage signed value and created no incident for N_INCIDENT to retrieve).
			local incident_slot = 0
			local ok_report, report_err = pcall(ncall, N.REPORT_POLICE_SPOTTED_PLAYER[1], N.REPORT_POLICE_SPOTTED_PLAYER[2], player_ped, incident_slot)
			if ok_report then
				H.spotted, H.suspicion, H.report_cooldown, H.wanted_lost_timer = true, threshold, 2.0, 0.0
				if LOGS then log_(string.format("helicopter recognition complete; reported to the game once; bank=%d", Z.i)) end
			else
				H.report_cooldown = 1.0
				if LOGS then log_("helicopter witness report failed: " .. tostring(report_err)) end
			end
		end
	end
	if not H.spotted and Squad.big_chase(Z, player_ped) then -- the others are after her: it joins them, no circles over the bank first (wished by the user)
		H.spotted, H.suspicion, H.wanted_lost_timer = true, 0.0, 0.0
		if LOGS then log_("helicopter: a chase is on, it goes straight there; bank=99") end
	end
	-- Return to bank orbit only after the wanted state has genuinely cleared
	-- for the existing 8-second grace period.
	local chase_active = H.spotted and player_valid
		and (wanted > 0 or H.wanted_lost_timer < 8.0)
	local desired_mode = chase_active and (Z.i == 99 and "follow" or "police_ai") or "orbit"
	-- The hand-over happens once; again only for another character.
	if H.flight_mode ~= desired_mode or (desired_mode ~= "orbit" and H.target_ped ~= player_ped) then
		if not zone_helicopter_task(Z, H, player_ped, wanted) then
			zone_helicopter_delete(H); Z.helicopter = nil
			Z.helicopter_cooldown = CFG.zone_patrol_refresh or 5.0
			return
		end
	end
	if H.flight_mode == "follow" then Squad.heli_follow(Z, H, player_ped, dt) end
	zone_helicopter_watch(Z, H, player_ped, wanted, dt)
	if wanted > 0 and CFG.zone_helicopter_match_native == true then native_heli_look(dt) end
	-- NOT INTO THE GROUND (vise.log, build .309: back over the big bank after a chase, with her far away, the pilot did not hold it up, -366 m). On patrol it is pushed up again below 60 % of its height.
	if H.flight_mode == "orbit" then
		local _, _, hz = nat(N.GET_ENTITY_COORDS, H.vehicle, true)
		local vx, vy, vz = nat(SLOW.N_ENTITY_VELOCITY, H.vehicle, false)
		local under = type(hz) == "number" and Z.z + Squad.heli_altitude(Z) * 0.6 - hz or 0.0
		if under > 0.0 and type(vz) == "number" then
			pcall(ncall, "ENTITY::SET_ENTITY_VELOCITY", "h,v3->", H.vehicle, vx, vy, math.max(vz, math.min(under * 0.6, 14.0)))
			if not H.sank then
				H.sank = true
				if LOGS then log_(string.format("helicopter height: it sank to %.0f m over the bank, held up from now on; bank=%s", hz - Z.z, tostring(Z.i))) end
			end
		end
	end
	-- LOW PATROL: the pilot AI keeps above the highest roof of every map square on his way (59 to 92 m over the bank with 18 m ordered, vise.log
	-- 2026-12-30). Near the bank that is switched off while he patrols; he still avoids what is in front of him. If he touches anything it is back on for good.
	if CFG.zone_helicopter_low_patrol ~= false and H.flight_mode ~= "follow" then -- in a chase Squad.heli_follow has it (the big bank: 75 m, above its roof. With the safe height it was 112 to 188 m up, out of reach of its gunners, vise.log of build .225)
		local bx, by = nat(N.GET_ENTITY_COORDS, H.vehicle, true)
		if type(bx) == "number" then
			local low = H.flight_mode == "orbit" and not H.bumped and (bx - Z.x) ^ 2 + (by - Z.y) ^ 2 <= 65.0 * 65.0
			if low and nat(Squad.N_COLLIDED, H.vehicle) == true then
				H.bumped, low = true, false
				if LOGS then log_("helicopter height: he touched something, back to the game's safe height; bank=" .. tostring(Z.i)) end
			end
			if low ~= (H.low == true) then
				H.low = low
				nat(Squad.N_NO_ROOF_HEIGHT, H.vehicle, low)
			end
		end
	end
	-- how high he really flies, every 10 s
	H.height_t = (H.height_t or 5.0) - dt
	if H.height_t <= 0.0 then
		H.height_t = 10.0
		local h = nat(Squad.N_ABOVE_GROUND, H.vehicle, false)
		if type(h) == "number" then 
			if LOGS then log_(string.format("helicopter height: ours flies %.0f m above the ground (%s%s); bank=%s", h, tostring(H.flight_mode), H.low and ", low patrol" or "", tostring(Z.i))) end
		end
	end
end


Squad.heli_black, Squad.heli_delete = zone_helicopter_keep_black, zone_helicopter_delete
Squad.heli_tick = zone_spawn_helicopter -- the pursuit after the red zone goes on with it

-- RED MAP ICONS for the assigned officers (not for the helicopter, it has its own icon): on every one of them until he is dead or gone,
-- also after enough of them are dead and after the getaway, when the time ran out with her in the bank's zone (SLOW.killed.inside[bank]), or on the one who has recognized her (Squad.seen[officer]).
-- 1. the picture Hud.LOOK.officer_image (bounty.png) as a map icon of our own: VISE's map.sprite_add + map.style_add, a blip at his place that is moved
--    along with him. Its parent style decides WHERE the game draws it: VISE's default one (safehouse) also put it into the picture of the world near her
--    (build .66), so it is the police style of the helicopter's icon, which is only on the map.
-- 2. when VISE or the game does not take that, the game's own red person. The way Kerosene
-- (ACDevkit, visuals.cpp) makes them, seen on the screen there: blip_style_heat_vehicle (dark red, stays) + the person icon, made at his place, then tied
-- to him. An own red map style of VISE on top of the police style was accepted by the game and never drew (build .64, vise.log 2026-12-30).
Squad.assigned = {} :: { [any]: any } -- officer = { id, tied, t, tries }
-- shot down once = no icon any more. The game's "incapacitated" goes on and off while he lies there, and every time he got a new icon (build .81).
Squad.fallen = {} :: { [any]: boolean }
-- MAP::REMOVE_BLIP only takes a blip away for the game script that made it, and VISE's ticks run under more than one: it does nothing then, without a
-- word (VISE, docs/game-ui-framework.md). Up to build .141 we asked once, so icons of fallen officers could stay. The game writes 0 into the cell when
-- the blip is really gone: until then it is asked again every frame (Squad.blips_leave).
Squad.going_blips = {} :: { [number]: number } -- blip = frames it is being asked for
local function blip_try(id: number): boolean
	local b = buffer.create(4)
	buffer.writei32(b, 0, id)
	local ok = pcall(ncall, "MAP::REMOVE_BLIP", "buf->", b)
	return ok and buffer.readi32(b, 0) == 0
end
local function blip_away(id: number): ()
	if not blip_try(id) then Squad.going_blips[id] = 0 end
end
Squad.blip_away = blip_away
function Squad.blips_leave(): () -- every frame, from Squad.watch
	for id, n in pairs(Squad.going_blips) do
		if blip_try(id) then
			Squad.going_blips[id] = nil
			if LOGS then log_(string.format("map icon %d: gone, asked %d times", id, n + 2)) end
		elseif n >= 1800 then
			Squad.going_blips[id] = nil
			if LOGS then log_(string.format("map icon %d: the game does not take it away", id)) end
		elseif n >= 2 and not Squad.blip_there(id) then
			Squad.going_blips[id] = nil -- it is not on the map any more. Not asked again: the game may give its number to another icon, which would vanish
		else
			Squad.going_blips[id] = n + 1
		end
	end
end
-- MAP::DOES_BLIP_EXIST does not answer for these (see the helicopter's icon): one that is gone has no place
local function blip_there(id: number): boolean
	local ok, x, y = pcall(ncall, "MAP::GET_BLIP_COORDS", "i32->v3", id)
	return ok and type(x) == "number" and (x ~= 0 or y ~= 0)
end
Squad.blip_there = blip_there
function Squad.icons_clear(): ()
	for _, B in pairs(Squad.assigned) do if B.id then blip_away(B.id) end end
	table.clear(Squad.assigned)
end
-- the style with our picture, nil = not to be had
local function picture_style(): number?
	local A = Squad.assigned_look
	if not A then A = { tries = 0 } Squad.assigned_look = A end
	if A.style or A.tries >= 3 or (Hud.LOOK.officer_image or "") == "" then return A.style end
	A.tries += 1
	local ok, sprite, why = pcall(function() return (vise :: any).gameui.map.sprite_add("zed_officer", { image = Hud.LOOK.officer_image, frame = "none" }) end)
	if not ok or type(sprite) ~= "number" or sprite <= 0 then
		if LOGS then log_("assigned officers: " .. Hud.LOOK.officer_image .. " cannot be a map icon (" .. tostring(if ok then why else sprite) .. ")") end
		return nil
	end
	local ok2, style, why2 = pcall(function() return (vise :: any).gameui.map.style_add("zed_officer", { parent = Hud.LOOK.officer_parent, sprite = sprite, sprite_color = 0xFFFFFF, size = Hud.LOOK.officer_size }) end)
	if not ok2 or type(style) ~= "number" or style <= 0 then
		if LOGS then log_("assigned officers: no map style with the picture (" .. tostring(if ok2 then why2 else style) .. ")") end
		return nil
	end
	A.style, A.sprite = style, sprite
	if LOGS then log_("assigned officers: " .. Hud.LOOK.officer_image .. " is their map icon") end
	return style
end
-- THE HELICOPTER OF THE BIG BANK: the same picture, a little bigger, on the helicopter itself and not on the people in it. Only while it is after her (wished by the user):
-- she has stars and it has recognized her or has joined the chase. On patrol it has none. Without the picture: the game's own helicopter icon.
function Squad.heli_icon(H: any, her: any, x: number, y: number, z: number, dt: number): ()
	-- the pilot dead or knocked out, or the helicopter wrecked: gone at once (wished by the user), looked at ten times a second
	H.icon_look = (H.icon_look or 1.0) + dt
	if H.icon_look >= 0.1 then
		H.icon_look = 0.0
		local okd, dead = pcall(ncall, "ENTITY::IS_ENTITY_DEAD", "h->b", H.pilot)
		-- (Squad.down waits until the car of a stunned man stands; up here that is too late)
		H.lost = wrecked(H.vehicle) or not zone_entity_exists(H.pilot) or okd and dead == true or nat(N.INCAPACITATED, H.pilot) == true or Squad.down(H.pilot)
		if H.lost and H.map_blip then if LOGS then log_("helicopter: down, its map icon is taken away; bank=99") end end
	end
	local on = not H.lost and not H.down and not H.leaving and H.spotted == true and (tonumber(nat(N.GET_WANTED, her)) or 0) > 0
	if not on then
		if H.map_blip then
			Squad.blip_away(H.map_blip)
			H.map_blip, H.icon_own = nil, nil
		end
		return
	end
	H.icon_t = (H.icon_t or 1.0) + dt
	if H.map_blip then
		if H.icon_own then pcall(ncall, Squad.N_SET_BLIP_COORDS[1], Squad.N_SET_BLIP_COORDS[2], H.map_blip, x, y, z) end
		if H.icon_t < 1.0 then return end
		H.icon_t = 0.0
		if Squad.blip_there(H.map_blip) or (H.icon_n or 0) >= 20 then return end
		H.map_blip = nil -- the game has taken it: a new one
	end
	if H.icon_t < 1.0 and (H.icon_n or 0) > 0 then return end
	H.icon_t, H.icon_n = 0.0, (H.icon_n or 0) + 1
	local style = picture_style() and Squad.assigned_look.heli
	if style == nil and picture_style() then
		local ok, made, why = pcall(function() return (vise :: any).gameui.map.style_add("zed_helicopter", { parent = Hud.LOOK.officer_parent, sprite = Squad.assigned_look.sprite, sprite_color = 0xFFFFFF,
			size = Hud.LOOK.officer_size * math.clamp(tonumber(CFG.zone_big_helicopter_icon_size) or 1.5, 0.5, 4.0) }) end)
		style = ok and type(made) == "number" and made > 0 and made or false
		Squad.assigned_look.heli = style
		if not style then if LOGS then log_("helicopter: no map style with the picture (" .. tostring(if ok then why else made) .. "), the game's own icon") end end
	end
	if style then
		local ok, id = pcall(ncall, Squad.N_BLIP_ADD_FOR_COORDS[1], Squad.N_BLIP_ADD_FOR_COORDS[2], style, x, y, z)
		if ok and type(id) == "number" and id > 0 then
			H.map_blip, H.icon_own = id, true
			Squad.going_blips[id] = nil
			if H.icon_n == 1 then if LOGS then log_("helicopter: it is after her, its map icon " .. id .. " is on; bank=99") end end
			return
		end
	end
	H.icon_own = nil
	zone_helicopter_blip_create({ i = 99 }, H)
end
-- the name on the pause map
local function blip_name(id: number): ()
	if not SLOW.officer_key then
		local ok, key = pcall(function() return (vise :: any).gameui.text_key(Hud.TEXT.officer_name) end)
		SLOW.officer_key = if ok and type(key) == "number" then key else 0
	end
	if SLOW.officer_key ~= 0 then pcall(ncall, "MAP::_BLIP_SET_TEXT_BY_HASH", "i32,u32->", id, SLOW.officer_key) end
end
local function assigned_make(ped: any, B: any, tie: boolean): ()
	-- first take away the debug label's police icon: two on one officer, and removing one took both
	Squad.esp.unmark(ped)
	B.id, B.tied, B.t = nil, false, 0.0
	B.tries += 1
	local x, y, z = nat(N.GET_ENTITY_COORDS, ped, true)
	if type(x) ~= "number" then return end
	local own = if B.tries <= 3 then picture_style() else nil -- taken away: the picture again, only the last try is the game's own red icon
	if own then
		local ok, id = pcall(ncall, Squad.N_BLIP_ADD_FOR_COORDS[1], Squad.N_BLIP_ADD_FOR_COORDS[2], own, x, y, z)
		if ok and type(id) == "number" and id > 0 then
			B.id = id
			Squad.going_blips[id] = nil -- the game gives numbers out again
			blip_name(id)
			if LOGS then log_("assigned officers: map icon " .. id .. " with the picture, moved along with him") end
			return
		end
		if LOGS then log_("assigned officers: no map icon with the picture: " .. tostring(id)) end
	end
	local function make(): number?
		local ok, id = pcall(ncall, Squad.N_BLIP_ADD_FOR_COORDS[1], Squad.N_BLIP_ADD_FOR_COORDS[2], Hud.LOOK.officer_style, x, y, z)
		if not ok or type(id) ~= "number" or id <= 0 then
			if LOGS then log_("assigned officers: no map icon: " .. tostring(id)) end
			return nil
		end
		pcall(ncall, Squad.N_SET_BLIP_SPRITE[1], Squad.N_SET_BLIP_SPRITE[2], id, Hud.LOOK.officer_icon, true)
		if Hud.LOOK.officer_size ~= 1.0 then pcall(ncall, Squad.N_SET_BLIP_SCALE[1], Squad.N_SET_BLIP_SCALE[2], id, Hud.LOOK.officer_size) end
		return id
	end
	B.id = make()
	if B.id and tie then
		local ok, id = pcall(ncall, Squad.N_BLIP_SET_ATTACHED_ENTITY[1], Squad.N_BLIP_SET_ATTACHED_ENTITY[2], B.id, ped, 0x48C76438, 0, true)
		if ok and type(id) == "number" and id > 0 then
			B.id, B.tied = id, true
		elseif not blip_there(B.id) then
			B.id = make() -- the failed tie took it along
		end
	end
	if B.id then blip_name(B.id) end
	if LOGS then log_(string.format("assigned officers: red map icon %s, %s (try %d)", tostring(B.id), if B.tied then "tied to him" else "moved along with him", B.tries)) end
end
-- HE IS DOWN, for the icons: dead, knocked out, or so badly hurt that he is dying (PED::IS_PED_FATALLY_INJURED). Whoever or whatever did it does not matter.
-- The last one only counts for somebody of whom the game did not say it from the start.
local function icon_down(ped: any, B: any): boolean
	if Squad.down(ped) then return true end
	local ok, dying = pcall(ncall, "PED::IS_PED_FATALLY_INJURED", "h->b", ped)
	dying = ok and dying == true
	if B.dying0 == nil then B.dying0 = dying end
	return dying and not B.dying0
end
-- every frame (ten times a second they moved in steps): icons that are not tied are moved. Ten times a second: is he down, then his icon goes at once. Once a second: ones that the game took away are made again
function Squad.icons_follow(dt: number): ()
	for ped, B in pairs(Squad.assigned) do
		if nat(N.ENTITY_EXISTS, ped) ~= true then -- taken away: his icon goes with him, it is not made again
			if B.id then blip_away(B.id) end
			Squad.assigned[ped] = nil
			continue
		end
		B.look = (B.look or 0.1) + dt
		if B.look >= 0.1 then
			B.look = 0.0
			if icon_down(ped, B) then
				Squad.fallen[ped], Squad.ff50[ped] = true, nil
				if B.id then blip_away(B.id) end
				Squad.assigned[ped] = nil
				if LOGS then log_("assigned officers: one is down, his map icon " .. tostring(B.id) .. " is taken away") end
				continue
			end
		end
		B.t += dt
		if B.id and not B.tied then
			local x, y, z = nat(N.GET_ENTITY_COORDS, ped, true)
			if type(x) == "number" then pcall(ncall, Squad.N_SET_BLIP_COORDS[1], Squad.N_SET_BLIP_COORDS[2], B.id, x, y, z) end
		end
		if B.t >= 1.0 then
			B.t = 0.0
			if (not B.id or not blip_there(B.id)) and (B.tries < 4 or Squad.ff50[ped]) then -- an FF-50: as often as it takes
				if Squad.ff50[ped] then B.tries = math.min(B.tries, 2) end
				if B.id then if LOGS then log_("assigned officers: the game took map icon " .. B.id .. " away") end end
				assigned_make(ped, B, false)
			end
		end
	end
end
-- THE SMALL BANKS: an officer has recognized her. She has stars and HE sees her (clear view, within zone_recognize_range, in front of him; right next to him
-- in any direction). From then on he has his icon, also when she never was in the red zone; the others only when they see her themselves.
-- The helicopter has its own icon all the time, what it sees shows nobody else. Squad.seen[officer] = true until he is gone.
Squad.seen = {} :: { [any]: boolean }
local function recognize(): ()
	local range = tonumber(CFG.zone_recognize_range) or 60.0
	local her = player()
	if range <= 0 or her == nil or (tonumber(nat(N.GET_WANTED, her)) or 0) <= 0 then return end
	local x, y, z = nat(N.GET_ENTITY_COORDS, her, true)
	if type(x) ~= "number" then return end
	local function sees(ped: any): boolean
		if not zone_entity_exists(ped) or Squad.down(ped) then return false end
		local ex, ey, ez = nat(N.GET_ENTITY_COORDS, ped, true)
		if type(ex) ~= "number" then return false end
		local d = dist(x, y, z, ex, ey, ez)
		if d > range then return false end
		local h = tonumber(nat(N.GET_ENTITY_HEADING, ped)) or 0.0
		if d > 5.0 and (x - ex) * -math.sin(h) + (y - ey) * math.cos(h) <= 0 then return false end -- she is behind him
		return nat(N.HAS_CLEAR_LOS, ped, her, true, true) == true
	end
	for _, list in { SLOW.heist.zones, SLOW.heist.responses } do
		for _, Z in pairs(list) do
			if not Z.big_one and not SLOW.killed.inside[Z.i] then -- inside the red zone: all of them have icons already
				for _, O in ipairs(Z.officers or {}) do
					if O.ped and not Squad.seen[O.ped] and sees(O.ped) then
						Squad.seen[O.ped] = true
						if LOGS then log_(string.format("assigned officers: %s has recognized her, his map icon is on; bank=%s", O.partner and "a backup officer" or "an officer", tostring(Z.i))) end
					end
				end
			end
		end
	end
end
function Squad.icons(): ()
	if not SLOW.paused then recognize() end
	local inside, seen = SLOW.killed.inside, Squad.seen
	-- the big bank: officers with the FF-50 always have an icon (zone_big_ff50_chance)
	local marked = {}
	for ped in pairs(Squad.ff50) do -- as long as he is there and not down, also long after the red zone (as wished by the user)
		if nat(N.ENTITY_EXISTS, ped) == true then marked[ped] = true else Squad.ff50[ped] = nil end
	end
	-- and every officer who is IN the building right now, whatever he carries (as wished by the user, 2026-12-31). Out on the street his icon goes at once;
	-- between two mapped rooms the answer is "no room" for a moment, so that has to be said twice (one second)
	for _, k in { 99, 1099 } do
		local Z = SLOW.heist.zones[k]
		-- SHE GETS INTO A CAR after the alarm, or the chase begins: from then on every one of them has his icon, also those who come later, until they are gone (wished by the user)
		if Z and not Z.all_icons and CFG.zone_big_icons_in_car ~= false then
			local her = player()
			if Z.road_car or her and nat(SLOW.N_IN_VEHICLE, her, false) == true then
				Z.all_icons = true
				if LOGS then log_("assigned officers: she is in a car, everybody of the big bank has his map icon now; bank=" .. tostring(k)) end
			end
		end
		if Z and Z.all_icons then
			for _, O in ipairs(Z.officers or {}) do if O.ped and not O.down and zone_entity_exists(O.ped) then marked[O.ped] = true end end
		end
		for _, O in ipairs(Z and SLOW.big_place and Z.officers or {}) do
			if not O.ped or O.down or marked[O.ped] or not zone_entity_exists(O.ped) then continue end
			local ox, oy, oz = nat(N.GET_ENTITY_COORDS, O.ped, true)
			local place = type(ox) == "number" and SLOW.big_place(ox, oy, oz) or "none"
			O.unsure = if place == "none" then (O.unsure or 1) + 1 else 0
			O.indoors = place == "in" or place == "none" and O.indoors == true and O.unsure < 2
			if O.indoors then marked[O.ped] = true end
		end
	end
	if next(inside) == nil and next(seen) == nil and next(marked) == nil or SLOW.paused then
		if next(Squad.assigned) ~= nil then Squad.icons_clear() end
		return
	end
	local units = {} :: { [number]: boolean }
	local here = {} :: { [any]: boolean }
	for _, list in { SLOW.heist.zones, SLOW.heist.responses } do
		for _, Z in pairs(list) do
			if not Z.big_one and not inside[Z.i] then
				for _, O in ipairs(Z.officers or {}) do if O.ped and seen[O.ped] then here[O.ped] = true end end
			elseif not Z.big_one then
				units[Z.i] = true
				local pilot = Z.helicopter and Z.helicopter.pilot
				for _, O in ipairs(Z.officers or {}) do if O.ped then here[O.ped] = true end end
				for _, ped in ipairs(Z.cops or {}) do here[ped] = true end
				if pilot then here[pilot] = nil end
			end
		end
	end
	for ped in pairs(marked) do here[ped] = true end
	for ped in pairs(here) do
		if nat(N.ENTITY_EXISTS, ped) ~= true then
			here[ped] = nil
		elseif SLOW.killed.who[ped] or Squad.fallen[ped] or Squad.down(ped) then
			Squad.fallen[ped], here[ped] = true, nil
		end
	end
	for ped in pairs(Squad.fallen) do if nat(N.ENTITY_EXISTS, ped) ~= true then Squad.fallen[ped] = nil end end
	for vi in pairs(inside) do if not units[vi] then inside[vi] = nil end end -- all of them have gone home
	for ped in pairs(seen) do if nat(N.ENTITY_EXISTS, ped) ~= true then seen[ped] = nil end end
	for ped, B in pairs(Squad.assigned) do
		if not here[ped] then
			if B.id then blip_away(B.id) end
			Squad.assigned[ped] = nil
		end
	end
	for ped in pairs(here) do
		if not Squad.assigned[ped] then
			Squad.assigned[ped] = { tries = 0 }
			assigned_make(ped, Squad.assigned[ped], true)
		end
	end
end

-- ===== what the other files call =====
local function guarded(what: string, f: any, Z: any, ped: any, step: number): any
	local ok, out = pcall(f, Z, ped, step)
	if not ok then if LOGS then log_(what .. " dispatch failed for bank " .. tostring(Z and Z.i) .. ": " .. tostring(out)) end end
	return ok and out
end
function Squad.update(Z: any, ped: any, step: number): ()
	guarded("hunt", big_hunt, Z, ped, math.max(0.0, step or 0.0))
	guarded("cruiser", zone_spawn_cruiser, Z, ped, step)
	guarded("helicopter", zone_spawn_helicopter, Z, ped, step)
end
Squad.leaving = zone_retreat_tick
function Squad.after_her(Z: any): boolean
	for _, O in ipairs(Z.officers or {}) do if O.pursuing == true and not O.down then return true end end
	return false
end
-- The red zone is over: a unit that is still being spawned is deleted when it is there, one that is there joins the others on their way home.
function Squad.withdraw(Z: any): ()
	if Z.spawn_state then
		local P = Z.spawn_state
		for _, req in { P.vehicle_req or 0, P.ped_req or 0, P.partner_req or 0 } do Squad.unit_adopt(req) end
		-- Keep any entity that completed its async spawn in the retirement tracker.
		if P.vehicle then
			Z.cruisers = Z.cruisers or {}
			table.insert(Z.cruisers, P.vehicle)
		end
		if P.driver then
			Z.cops = Z.cops or {}
			table.insert(Z.cops, P.driver)
			if P.vehicle and not P.officer_recorded then
				-- he sits in his cruiser already: he drives home like the others
				Z.officers = Z.officers or {}
				table.insert(Z.officers, { ped = P.driver, vehicle = P.vehicle, vehicle_model = P.vehicle_model, phase = "driving", timer = 0.0, patrol_timer = 0.0 })
			end
		end
		Z.spawn_state = nil
	end
end
-- Deletes everything a zone or response has out: finished units, a unit half spawned, the helicopter, the map marks.
function Squad.delete(Z: any): ()
	local P = Z.spawn_state
	Z.spawn_state = nil
	if P then
		for _, req in { P.vehicle_req or 0, P.ped_req or 0, P.partner_req or 0 } do Squad.unit_adopt(req) end
	end
	Squad.heli_delete(Z.helicopter)
	Z.helicopter = nil
	for _, H in ipairs(Z.wrecks or {}) do Squad.heli_delete(H) end
	Z.wrecks = nil
	local deleted = {}
	local function delete_entity(entity)
		if entity and not deleted[entity] then
			deleted[entity] = true
			Squad.erase(entity)
		end
	end
	if P then delete_entity(P.driver); delete_entity(P.vehicle) end
	for _, O in ipairs(Z.officers or {}) do delete_entity(O.ped); delete_entity(O.vehicle) end
	for _, entity in ipairs(Z.cops or {}) do delete_entity(entity) end
	for _, entity in ipairs(Z.cruisers or {}) do delete_entity(entity) end
	for _, id in ipairs(Z.blips or {}) do Squad.blip_away(id) end
	Z.blips = {}
end
function Squad.waiting(): boolean return #Squad.unit_orphans > 0 end
-- every frame, also while the main tick waits for a model
function Squad.watch(dt: number): ()
	SLOW.frames = (SLOW.frames or 0) + 1
	table.clear(alive)
	if not vise.native.available() then return end
	Squad.ff50_t = (Squad.ff50_t or 0.0) + dt
	if (Squad.ff50_t >= 0.1 or Squad.ff50_waits) and (SLOW.heist.zones[99] or SLOW.heist.zones[1099]) then -- ten times a second, every frame while one of them has to wait for his next round
		local step = Squad.ff50_t
		Squad.ff50_t = 0.0
		local ok, err = pcall(Squad.marksman_fire, step)
		if not ok then if LOGS then log_("FF-50: " .. tostring(err)) end end
	end
	Squad.bare_look = (Squad.bare_look or 0.0) + dt
	if Squad.bare_look >= 0.25 then
		local step = Squad.bare_look
		Squad.bare_look = 0.0
		if next(SLOW.heist.zones) ~= nil or next(SLOW.heist.responses) ~= nil then
			local ok, err = pcall(Squad.floor_look, step)
			if not ok then if LOGS then log_("wounded officers: " .. tostring(err)) end end
			ok, err = pcall(Squad.keep_armed, step)
			if not ok then if LOGS then log_("weapons: " .. tostring(err)) end end
			ok, err = pcall(Squad.harder, step)
			if not ok then if LOGS then log_("harder: " .. tostring(err)) end end
			ok, err = pcall(Squad.left_alone, step)
			if not ok then if LOGS then log_("officers: " .. tostring(err)) end end
			ok, err = pcall(Squad.vault_patrol, step)
			if not ok then if LOGS then log_("vault patrol: " .. tostring(err)) end end
			ok, err = pcall(Squad.lift_tick, step)
			if not ok then if LOGS then log_("elevator: " .. tostring(err)) end end
			ok, err = pcall(Squad.flash_look, step)
			if not ok then if LOGS then log_("flash grenade: " .. tostring(err)) end end
			ok, err = pcall(Squad.lift_after, step)
			if not ok then if LOGS then log_("elevator: " .. tostring(err)) end end
		end
	end
	local ok_ho, why_ho = pcall(Squad.handover, player(), dt)
	if not ok_ho then if LOGS then log_("another character: " .. tostring(why_ho)) end end
	local ok_pit, why_pit = pcall(Squad.pit_tick, dt)
	if not ok_pit then if LOGS then log_("PIT: " .. tostring(why_pit)) end end
	local hers = nil
	if #Spikes.down > 0 then
		hers = Squad.ride(player())
	end
	local ok_sp, why_sp = pcall(Spikes.tick, hers, dt)
	if not ok_sp then if LOGS then log_("spikes: " .. tostring(why_sp)) end end
	if #Squad.flashes > 0 then
		local ok_fl, why_fl = pcall(Squad.flash_fly, dt)
		if not ok_fl then if LOGS then log_("flash grenade: " .. tostring(why_fl)) end end
	end
	if next(Squad.going_blips) ~= nil then Squad.blips_leave() end
	if next(Squad.assigned) ~= nil then Squad.icons_follow(dt) end
end
-- THE BIG BANK: our units report to the scene at EVERY alarm there, whatever she did to its alarm box, cameras or PC and however many stars she has.
-- Returns: worked or not, the zone or the error, whether they were there already.
function Squad.to_big_bank(): (boolean, any, boolean)
	local x, y = nat(N.GET_ENTITY_COORDS, player(), true)
	if type(x) ~= "number" then return false, "no player", false end
	local before = SLOW.heist.zones[99]
	local ok, zone = pcall(SLOW.zone_make_at, 99, -960.6, -1241.0, -0.2, type(CFG.bank_radius) == "number" and CFG.bank_radius or 75.0, x, y)
	return ok, zone, ok and before ~= nil and zone == before
end
function Squad.big_alarm(why: string, quiet: boolean?): () -- quiet = the alarm box is cut: no stars
	local Z = SLOW.heist.zones[99]
	if Z and not Z.retreating then return end
	local ok, zone, there = Squad.to_big_bank()
	if ok and type(zone) == "table" then
		-- the alarm box is cut: no siren. Its red zone works all the same, on the roof as well (reported by the user: it did nothing up there, and the units went home when the time was up)
		zone.quiet = quiet == true and CFG.big_zone_stars == false
		if quiet == true and not zone.quiet and not there then zone.armed, zone.triggered = true, false end -- whoever is in it gets the stars at the next look, the others when they walk in
		if not there and not zone.helicopter then -- its helicopter comes later than the cars (wished by the user)
			zone.helicopter_cooldown = math.max(zone.helicopter_cooldown or 0.0, math.clamp(tonumber(CFG.zone_big_helicopter_delay) or 15.0, 0.0, 300.0))
			if LOGS then log_(string.format("helicopter: comes in %.0f s; bank=99", zone.helicopter_cooldown)) end
		end
	end
	if LOGS then log_("[Big One] alarm (" .. why .. "): " .. (not ok and "the units could not be sent: " .. tostring(zone) or there and "the units are still after her" or "our units are sent")) end
end

-- [END PROTECTED: our police]
return Squad
