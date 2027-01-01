--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]]
-- ============================================================================
-- ZED_Bank CORE - the mother file. Every other file of the mod can require it and gets the SAME tables (VISE loads a module once per script):
--
--   local Core = require("ZED_Core/ZED_Core")
--   Core.CFG            all settings: defaults below, then the fallback files (ZED_Alarms, ZED_Drills, ZED_CopDeployments), then ZED_Settings.luau on top
--   Core.N              the game functions (natives) by name: Core.nat(Core.N.GET_ENTITY_COORDS, ped, true)
--   Core.nat(entry,...) calls one; a failure is logged and gives nil, it never stops the mod
--   Core.log("text")    writes to vise.log (ZED_Logs.luau), the same line at most three times. Always: if LOGS then log_("text") end   with   local LOGS = Core.LOGS
--   Core.ESP            the running ZED_Debug.luau, nil without that file
--   Core.each_frame(f)  f(dt) every frame, for what never waits: VISE allows only eight vise.on_tick
--   Core.share(entry)   its answer about her is asked once a frame, see SHARED below
--   Core.dist(...)      distance of two points          Core.player()  her ped, or nil
--   Core.SLOW           functions and values the files share (SLOW.heist, SLOW.in_bank, ...)
--   Core.S              the running robbery (S.mode, S.progress, ...)          Core.VAULTS   the banks, filled by ZED_DLC.luau
--   Core.resolve_names(), Core.names_resolved   for ZED_DLC.luau
--
-- It needs nothing from the other files, so it can always be loaded first. Do not require ZED_DLC.luau or a runtime file here.
-- GTA VI + VISE only (no GTA V / FiveM); see AI_MODDING_CONTEXT.md. Bank Heist Mod by SIEMIPIER (https://github.com/SIEMIPIER/Bank-Heist-Mod) is the origin
-- of parts of this code, changed for ZED_BankHeist.
-- ============================================================================

-- VISE Luau does not guarantee math.clamp; provide the standard helper for all ZED_BankHeist modules.
if type(math.clamp) ~= "function" then
	math.clamp = function(value, minimum, maximum)
		return math.max(minimum, math.min(value, maximum))
	end
end

-- BANK SECURITY GUARD PED MODELS (REFERENCE)
-- Female: s_f_x_aa_securityguardbank_00
-- Male:   s_m_x_aa_securityguardbank_00
-- These bank security personnel are NOT civilians and must be excluded from
-- civilian evacuation; keep them at the bank in an alerted/armed response state.
local CFG = {
	-- POLICE CRUISER PARKING (EDIT THESE)
	-- notice shown when time runs out while you are outside the bank
	-- fade for the mod's own screens (seconds; 0 = instant)
	fade_in_seconds = 0.25,
	fade_out_seconds = 0.5,
	-- FIXES: true = on, false = old behaviour
	fix = {
		enabled = true,          -- master switch for every fix below
		outrun = true,           -- leaving the area no longer cancels the countdown
		save_load = true,        -- loading an older save rolls the kit and charges back
		drill_cost = true,       -- the charge is taken when drilling starts
		cooldown = true,         -- a robbed vault cannot be drilled again for a while
		multi_zone = true,       -- every bank keeps its own red zone
		keep_heat = true,        -- switching character keeps countdowns and red zones
	save_heat = false,       -- countdowns and red zones are dropped on a script reload
	multi_timer = true,      -- every robbed bank counts down; only the nearest is shown
	timer_distance = true,   -- timer fades out away from the bank but keeps counting
	no_interference = true,  -- an old red zone leaves police focus on the active robbery
	reset_paid = true,       -- a character change clears the "already paid" drill
	newer_save = true,       -- loading a newer save brings its charges back
		timer_sound = true,      -- timer.wav stops when the alarm goes off
		wanted_cap = true,       -- only restores a wanted limit this mod changed
		bank_message = true,     -- correct message when BuckMe cannot be read
		refund = true,           -- gives BuckMe money back if the wrong amount was taken
		key_clash = true,        -- the drill key never counts as a stop key
	},
	fix_toggle_key = "F11",          -- turns all fixes on / off while playing ("" = no key)
	robbery_cooldown_seconds = 300,  -- real seconds before the same vault can be drilled again
	load_rewind_seconds = 10,        -- game clock going back more than this (game seconds) = older save loaded
	load_forward_minutes = 5,        -- clock jumping ahead more than this with a new character = newer save
	timer_show_radius = 120.0,       -- metres from the bank door where the timer is visible
	back_key = "BACK",               -- always stops drilling
	stop_keys = { "W", "A", "S", "D", "SPACE" }, -- moving also stops drilling
	redzone_banks = {              -- per-bank red zone override: { x = nil, y = nil, z = nil, r = nil } (nil = use bank/orange area default)
		{ x = nil, y = nil, z = nil, r = nil }, -- Bank 1 / fleeca tequesta
		{ x = 1704.29, y = 61.10, z = 3.30, r = 20 }, -- Bank 2 / fleeca ocean beach
		{ x = 1626.97, y = 39.61, z = 3.10, r = 25 }, -- Bank 3 / lombank ocean beach
		{ x = nil, y = nil, z = nil, r = nil }, -- Bank 4 / lombank ocean beach
		{ x = nil, y = nil, z = nil, r = nil }, -- Bank 5 / shorefront ocean beach
		{ x = nil, y = nil, z = nil, r = nil }, -- Bank 6 / lombank downtown
		{ x = nil, y = nil, z = nil, r = nil }, -- Bank 7 / fleeca downtown
		{ x = nil, y = nil, z = nil, r = nil }, -- Bank 8 / fleeca vcia
	},
	bank_radius = 45.0,            -- only for vaults with no area points: "in the bank" within this distance of the door
	protect_width = 4.27,          -- VAULT box (green) side to side, metres (14 ft)
	protect_depth = 5.6,           -- VAULT box front to back, metres (about 18 ft, reaches the back wall)
	protect_start = -0.1,          -- where the box begins: + is further into the vault, - is behind the door spot
	protect_side = 0.0,            -- moves the box sideways, metres
	leave_radius = 120.0,          -- "left the bank" after a robbery: further than this
	-- HELICOPTER HUD BLIP (EDIT THESE): maximum player-to-helicopter display distance, metres.
	zone_helicopter_marker_fade_start = 900.0,
	jason_model = "0xFBF1DAE41545B75D", -- Jason's model key
	weld_scenario = 0xA3A131C9,    -- kneel_weld_wall scenario (fallback when the drill animation does not play)
	door_ray_length = 4.0,         -- how far ahead of the door spot to look for the vault door
	open_step_back = 0.6,          -- before the door swings, Lucia must be this far behind the door spot
	rot_radians = true,            -- entity rotations are in radians on this game version
	door_swing_deg = 95.0,         -- how far the door is swung open when set directly (degrees)
	door_swing_seconds = 1.5,      -- how long the swing-open takes
	door_try_push = false,         -- open the door with a physics push (makes it spin) - leave off
	door_push = 60.0,              -- force per tick for the physics push
	door_hold_open = true,         -- keep re-applying the open rotation if the door does not stay open
	door_hide_fallback = true,     -- if all else fails: hide the door and turn its collision off
	teleport_fallback = false,     -- old behaviour: move Lucia into the vault instead of opening the door
	door_system = true,            -- open the vault door through the game's door system (smooth, real swing)
	mg_jam_seconds = 3.0,          -- full heat jams the drill this long and costs 10 % progress
	status_badges = false,         -- the mod's round status badges (off)
	status_rows = false,           -- with the badges off: true shows the old text rows instead
	badge_dx = 0,                  -- move the badge row left (+) / right (-) in screen units
	badge_dy = 0,                  -- move the badge row down (+) / up (-) in screen units
	native_gauges = true,          -- drill gauges in the game's own HUD style (game glow + buttons); false = the old dials
	key_stop = "X",                -- stops drilling (Backspace always works too)
	key_interact = "E",            -- Yasmani's counter, cutting the alarm
	pad_stop = "B",
	pad_drill = "Y",
	pad_interact = "Y",
	drill_sound = true,            -- drill sounds (scripts\ZED_Sounds\)
	drill_sound_volume = 0.5,      -- drill sound volume, 0 to 1 (also in VISE's menu: Bank Heist Mod)
	hack_sound_volume = 0.20,       -- security PC hack sound volume, 0 to 1 (also in VISE's menu: Bank Heist Mod)
	alarm_sound_volume = 0.70,      -- bank-zone.wav volume, 0 to 1 (also in VISE's menu: Bank Heist Mod)
	timer_sound_volume = 0.25,      -- timer.wav volume, 0 to 1 (plays once countdown hits timer_sound_at seconds)
	timer_sound_at = 10.0,         -- seconds left when timer.wav plays
	typing_sound_volume = 0.8,      -- typing.wav volume, 0 to 1 (while Yasmani's message is typed)
	success_sound_volume = 0.25,    -- success.wav volume, 0 to 1 (plays when disable-security bar hits 100%)
	hacking_sound_volume = 0.2,
	hacking_move_volume = 0.2,
	hacking_cancel_volume = 0.2,
	error_sound_volume = 0.5,       -- ERROR.wav volume, 0 to 1 (plays with "Not enough funds"; 0 = off)
	sound_switch_delay = 0.6,      -- seconds in / out of the pink zone before the drill sound changes
	hold_wanted = false,           -- true blocks all wanted stars in the green box after the alarm is cut (abusable)
	jason_can_drill = false,       -- true lets Jason drill the vault too (UNTESTED: the drill clips are made for Lucia)
	kit_required = true,           -- drilling needs Yasmani's vault kit and one charge per vault
	sprint_in_banks = true,        -- normal movement rules inside the banks
	kit_after_story = false,        -- Yasmani only gets in touch once the story mission VCIA Takedown is done
	kit_gift_charges = 2,          -- charges that come with the kit
	charge_price = 2500,           -- price of one pack of charges
	charges_per_pack = 2,          -- charges in one pack
	charge_packs = { { 2, 2500 }, { 4, 4800 }, { 8, 9000 } }, -- Yasmani's list: { charges, price }
	first_bank_getaway_metres = 300, -- first bank: the getaway counts once you are this far from the bank (metres), with or without stars
	first_banks = 3, -- the other way: this many DIFFERENT small banks robbed (vault open, then away), without having to kill anybody
	first_bank_kills = 3, -- the first bank counts only after this many of the police sent there are dead (the helicopter does not count)
	breach_price = 20000, -- one more breaching charge for the Big One's vault (the first is free, after your first robbed bank)
	yasmani_text_after = 20.0,     -- seconds before Yasmani's text (once; with kit_after_story: after the mission)
	phone_text = false,            -- put Yasmani's text into the phone's Messages app (stays in your save); v1.20d: off for now
	yasmani_words = "Got something for you to pick up at the store.", -- what Yasmani's message says
	yasmani_loud = { "I heard you love going loud", "I've got something bigger you might like", "Come to my spot, I'll hand it over to you" },
	yasmani_banks = { "I know you are the one hitting those banks", "Come to my spot", "I have something better for you" },
	shop_radius = 3.0,             -- how close to Yasmani's counter for his prompts
	shop_walk_away = 1.0, -- his list fades out once you are this many metres further away than where you stood (smaller = sooner)
	kit_pickup_simple = true,      -- true: take the drill and it goes straight into the bag; false: the old pickup + inspect animations
	kit_pickup_reverse = false, -- false: the game's own pick-up clips, blended into each other; true: the put-down clip run backwards, pose by pose
	kit_pickup_reverse_time = 1.5, -- seconds for each of its two halves (reach, lift)
	kit_pickup_slow_from = 1.6, -- metres before the drill spot where she starts to slow down
	kit_pickup_slowest = 0.4, -- her walking speed when she arrives (1 = normal walk)
	kit_pickup_reach_start = 0.7, -- where in the reach she starts: 0.99 = the whole motion, lower = her hand is already on its way
	kit_pickup_pause = 0.35, -- seconds she stands still on the exact spot before the animation starts
	kit_pickup_ease = 0.7, -- seconds from standing still into the reach (higher = softer)
	kit_pickup_grab_at = 0.9, -- the drill moves when her hand reaches it; this is the latest moment of the lift for it (1 = at once, 0.3 = late)
	kit_pickup_lift_end = 0.35, -- where the lift stops and the put-away starts (higher = sooner)
	kit_pickup_blend = 0.5, -- seconds each clip melts into the next one
	drill_prop = true,             -- put the drill on the vault door
	drill_fwd = 0.55,              -- metres in front of Lucia where the drill sits
	drill_up = -0.07,              -- metres up from Lucia's hips
	drill_side = 0.0,              -- metres to her right
	kneel_dist = 0.50,             -- Lucia kneels this far from the door
	walk_in = 0.98,                -- how far the kneel-down animation moves her forward
	anim_back = 0.35,              -- step Lucia back this far before the drill animation
	drill_gap = -0.01,             -- the drill sits this far in front of the door surface
	lock_heading = true,           -- keep Lucia facing the door while drilling
	drill_pitch = 0.0,             -- drill tipped forward/back (degrees)
	drill_roll = 270.0,            -- drill leaned left/right (degrees)
	drill_yaw = 95.0,              -- drill turned from Lucia's heading (degrees)
}

local function merge_cfg(source)
	for key, value in pairs(source) do CFG[key] = value end
end
merge_cfg(require("ZED_Core/ZED_CopDeployments"))
merge_cfg(require("ZED_Core/ZED_Alarms"))
merge_cfg(require("ZED_Core/ZED_Drills"))
local settings_broken = false
-- ZED_Settings.luau is the single, categorised settings file. It is merged LAST so its values
-- override every default above; if it fails to load the built-in defaults stay in force.
do
	-- Saving a file of the mod restarts it (VISE hot reload). CFG.hot_state = what the running version handed over, nil on a first start.
	local ok_hot, hot_state = pcall(function() return (vise :: any).hot.take() end)
	CFG.hot_state = ok_hot and type(hot_state) == "table" and hot_state or nil
	local ok_settings, settings = pcall(require, "ZED_Core/ZED_Settings")
	if CFG.hot_state and not (ok_settings and type(settings) == "table") then
		-- A typo while editing: refuse this version, VISE then keeps the running one with the old settings.
		pcall(vise.log, "[ZED_BankHeist] settings NOT applied, there is a mistake in ZED_Settings.luau (the old settings stay active): " .. tostring(settings))
		error("ZED_Settings.luau has a mistake: " .. tostring(settings), 0)
	end
	if ok_settings and type(settings) == "table" then
		for category, block in pairs(settings) do
			if category ~= "big_one" and type(block) == "table" then merge_cfg(block) end
		end
	else
		settings_broken = true -- ZED_Notice.luau tells her on the screen
		pcall(vise.log, "[ZED_BankHeist] settings file ZED_Settings.luau FAILED, built-in defaults in use: " .. tostring(settings))
	end
end

-- TWO FILES THAT MAY BE MISSING (wished by the user, 2027-01-01): without them the mod plays the same and does not lose a moment on testing. INSTALL_RELEASES has neither.
--   ZED_Logs.luau    everything that writes to vise.log. LOGS = it is there. Every log line stands in "if LOGS then ... end", so without it the line is not even put together
--   ZED_Debug.luau   every ESP, the debug menu, the switches and the short times for testing. Core.Debug = it is there; ZED_DLC.luau starts it, from then on Core.ESP
local function optional(name: string): any
	local ok, file = pcall(require, "ZED_Core/" .. name)
	if ok and type(file) == "table" then return file.on ~= false and file or nil end
	local why = string.lower(tostring(file))
	if not (string.find(why, "missing module", 1, true) or string.find(why, "could not open", 1, true) or string.find(why, "not found", 1, true)) then -- it is there, but has a mistake in it
		pcall(vise.log, "[ZED_BankHeist] " .. name .. ".luau is left out: " .. tostring(file))
	end
	return nil
end
local Logs, Debug = optional("ZED_Logs"), optional("ZED_Debug")
local LOGS = Logs ~= nil
if Debug then
	merge_cfg(Debug.SETTINGS)
	for key, value in pairs(Debug.TIMES) do
		pcall(vise.log, string.format("[ZED_BankHeist] testing: %s = %s from ZED_Debug.luau counts, not the %s in ZED_Settings.luau", key, tostring(value), tostring(CFG[key])))
	end
	merge_cfg(Debug.TIMES)
end

-- Normalize externally edited CFG values once at load. Invalid values fall back
-- to the shipped defaults; bounded values cannot create unbounded scans/spawns.
do
	local numeric = {
		heist_seconds = { 10, 0, 3600 }, wanted_on_alarm = { 4, 1, 5 },
		civilian_evacuation_scan_radius = { 55.0, 5.0, 250.0 },
		civilian_evacuation_scan_seconds = { 8.0, 0.0, 120.0 },
		civilian_evacuation_scan_interval = { 0.75, 0.1, 10.0 },
		civilian_evacuation_max_peds = { 64, 1, 64 },
		zone_patrol_refresh = { 5.0, 1.0, 60.0 }, zone_cruisers_max = { 4, 0, 12 },
		zone_helicopter_range_multiplier = { 1.0, 0.1, 5.0 },
		zone_helicopter_sight_range = { 450.0, 25.0, 2000.0 },
		zone_helicopter_marker_fade_start = { 900.0, 50.0, 4975.0 },
		zone_despawn_distance = { 450.0, 100.0, 3000.0 },
		zone_helicopter_suspicion_seconds = { 1.5, 0.1, 30.0 },
		robbery_cooldown_seconds = { 300, 0, 86400 }, red_zone_seconds = { 300, 1, 86400 },
		leave_radius = { 120.0, 5.0, 2000.0 },
	}
	for key, rule in pairs(numeric) do
		local value = tonumber(CFG[key])
		if value == nil or value ~= value or value == math.huge or value == -math.huge then value = rule[1] end
		value = math.clamp(value, rule[2], rule[3])
		if key == "wanted_on_alarm" or key == "civilian_evacuation_max_peds"
			or key == "zone_cruisers_max" then value = math.floor(value) end
		CFG[key] = value
	end
	for _, key in ipairs({ "civilian_evacuation", "civilian_redzone_reentry_block", "zone_patrol_enabled",
		"zone_helicopter_enabled" }) do
		if type(CFG[key]) ~= "boolean" then CFG[key] = true end
	end
end

local N = {
	SET_CURRENT_WEAPON = { "0xAB6883F352096D4D", "h,u32,b,i32,b,b,i32->" },
	GET_SELECTED_WEAPON = { "0xA8FED2547BDA3A0F", "h->u32" },
	UNARMED_HASH = { "0x12D191DEF700EF66", "h->u32" },
	PLAYER_PED_ID = { "PLAYER::PLAYER_PED_ID", "->h" },
	GET_ENTITY_COORDS = { "ENTITY::GET_ENTITY_COORDS", "h,b->v3" },
	GET_ENTITY_HEADING = { "0x91D0AAF83DCF226A", "h->f32" },
	SET_ENTITY_HEADING = { "0xBA3B9AE430D463F9", "h,f32->" },
	GET_ENTITY_MODEL = { "0x6DEF2C9A2589560C", "h->u64" },
	SET_COORDS = { "0x53E25C7ADC65CCAE", "h,v3,b,b,b,f32->" },
	OBJ_EXISTS = { "OBJECT::DOES_OBJECT_OF_TYPE_EXIST_AT_COORDS", "v3,f32,u64,b->b" },
	SCENARIO = { "0xEDD6EAB0ADB4ABC9", "h,u32,i32,b,u32,f32,b->" },
	CLEAR_TASKS = { "0x834CDF67555CB075", "h,b,b->" },
	CLEAR_TASKS_SOFT = { "0xE9500D321E10C3ED", "h,b,b->" },
	GO_TO_COORD = { "0x8705C177A43BB734", "h,v3,f32,h,u64,u32,f32->" },
	SET_WANTED = { "0x88C97E5E37D82C5F", "h,i32->" },
	LOS_PROBE = { "0x5CE1AA79C886F927", "v3,v3,i32,h,i32->i32" },
	SHAPE_RESULT = { "0xAEF704E212175383", "i32,buf,buf,buf,buf,b->i32" },
	GET_ROT = { "0x3CD34B701F635079", "h,i32->v3" },
	SET_ROT = { "0x0121BBE16337CEB2", "h,v3,i32,b->" },
	FREEZE = { "0x294E68AB82610485", "h,b->" },
	INTERIOR_AT = { "0xA3B96F8F322C9361", "v3->i32" },
	PIN_INTERIOR = { "0x4097FE9742C2CC15", "i32->" },
	INTERIOR_READY = { "0x2BA240376BEA9F2D", "i32->b" },
	SET_DYNAMIC = { "0x09931CBB0403BB8C", "h,b->" },
	ACT_PHYSICS = { "0x0F1DF8CF8EFCEE52", "h->" },
	APPLY_FORCE = { "0xCCC0F63B0EA170A2", "h,i32,v3,v3,i32,b,b,b,b,b->" },
	GET_WANTED = { "0xF6740262543ACD06", "h->i32" },
	PLAYER_ID = { "PLAYER::PLAYER_ID", "->i32" },
	REPORT_POLICE_SPOTTED_PLAYER = { "0x05963394343308C0", "h,i32->" },
	HAS_CLEAR_LOS = { "0xD2DC5E5303200848", "h,h,b,b->b" },
	CLEAR_WANTED = { "0x6D738559B1B46693", "h->" },
	WITNESSES = { "0xD7790B74961E7E88", "h->b" },
	DAMAGED_BY_PED = { "0xD2AD278166CB163B", "h->b" },
	ABSOLVE = { "0x18C604751D80CE34", "h,i32,b->" },
	CAM_COORD = { "0xF467A691A6ACDFDF", "->v3" },
	CAM_ROT = { "0xA7D6A859FDAD2D4A", "i32->v3" },
	SHOOTING = { "0x32F80E5ECB9E97D7", "h->b" },
	INCAPACITATED = { "0x2BFDD4D201674F42", "h->b" }, -- PED::IS_PED_INCAPACITATED: shot down and not dead yet
	WANTED_SCORE = { "0xB7E09B7422A029FE", "h->i32" },
	CLOSEST_OBJ = { "OBJECT::GET_CLOSEST_OBJECT_OF_TYPE", "v3,f32,u64,u64,b->h" },
	REQ_ANIM_DICT = { "0xCDE06B4B579D5D52", "u32->" },
	ANIM_DICT_LOADED = { "0xFF64BF35D8009017", "u32->b" },
	PLAY_SCRIPTED_ANIM = { "0xB818030E885E113A", "h,buf->" },
	IS_PLAYING_ANIM = { "0x593B6EB7211B62A3", "h,u32,u32,i32->b" },
	STOP_ANIM_TASK = { "0x2BF15FF56800C95E", "h,u32,u32,f32->" },
	DOOR_FROM_ENTITY = { "0x00D31BCE46639701", "h->u64" },
	DOOR_FLAGS = { "0x395269F19E3F424E", "u64,b,i32,i32,i32->" },
	DOOR_SET_RATIO = { "0xD86113579EC79365", "u64,f32,b,i32->" },
	DOOR_GET_RATIO = { "0x568293CB26F4DBBC", "u64->f32" },
	ADD_CASH = { "VISE::_ADD_CASH", "u32,i64->i64" },
	CREATE_OBJECT = { "VISE::_CREATE_OBJECT", "u64,v3,b->i32" },
	REQ_MODEL = { "0x9DB903CF05D701C5", "u64,b->" },
	MODEL_LOADED = { "0x622A2E49ED7C4747", "u64->b" },
	OFFSET_IN_WORLD = { "ENTITY::GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS", "h,v3->v3" },
	DELETE_OBJECT = { "OBJECT::DELETE_OBJECT", "buf->" },
	ENTITY_EXISTS = { "ENTITY::DOES_ENTITY_EXIST", "h->b" },
	NEAREST_SITE = { "0x9CC1940246AC4957", "v3,f32,b,b->u32" },
	SET_VISIBLE = { "0x37B27ED0E86B4B03", "h,b->" },
	SET_COLLISION = { "0xF6BAC47309907DF6", "h,b,b,b->" },
	DOOR_IS_LOCKED = { "0x3ADEA79DDF95AD81", "u64->b" },
	DOOR_LOCK_STATE = { "0x1DE879FD25AF2169", "u64,i32->" },
	-- everything near a place (Props.scan): ITEMSETS::*, MISC::_GET_ENTITY_FROM_ITEM, ENTITY::_GET_ENTITIES_NEAR_POINT
	ITEMSET_NEW = { "0xCCDFF9A55E50E9F7", "b->u64" },
	ITEMSET_FREE = { "0xEFAB646D8ED43960", "u64->" },
	ITEMSET_SIZE = { "0x539FE756AA0D1C8A", "u64->i32" },
	ITEMSET_AT = { "0xF05489EDD8A5D1D3", "i32,u64->u64" },
	ITEM_ENTITY = { "0x2B1050F111FB3F50", "u64->h" },
	NEAR_POINT = { "0xF9ACE1E1A64A83B4", "v3,f32,u64,i32->i32" },
}
local Core = { names_resolved = false } :: any
local function resolve_names(): ()
	if Core.names_resolved then return end
	Core.names_resolved = true
	for _, e in pairs(N) do
		if type(e) == "table" and type(e[1]) == "string" and string.find(e[1], "::", 1, true) then
			local ok, h = pcall(vise.native.resolve, e[1])
			if ok and type(h) == "string" and #h > 2 then e[1] = h else Core.names_resolved = false end
		end
	end
end
pcall(resolve_names)

-- A model key in one spelling: any case, any "0x" padding, text or number.
function Core.model_key(hash: any): string
	return (string.gsub(string.upper(tostring(hash)), "^0X0*", "0X"))
end
local function log_(msg: string): () if Logs then Logs.write(msg) end end
local ncall = Logs and Logs.stopwatch(vise.native.call) or vise.native.call :: any -- the stopwatch: calls into the game that take 4 ms or more are logged by name
Core.ncall, Core.settings_broken = ncall, settings_broken
Core.LOGS, Core.Logs, Core.Debug, Core.ESP = LOGS, Logs, Debug, nil

-- ONE ANSWER A FRAME (performance.share_answers): in a chase nearly half of all calls into the game asked again what had been asked a moment before in the same frame, above all where
-- she is and how many stars she has. The game changes neither within a frame, so the first answer is kept until the next one. Only about HER, and only these four questions:
-- her ped, her place, her stars, is she in a vehicle (ZED_DLC.luau adds that one). Whatever the mod itself does to her forgets the answers at once.
local SHARED, WRITES = {} :: { [any]: any }, {} :: { [string]: boolean }
local frame, HER = 1, nil :: any -- frame: also goes up when an answer about her has to be forgotten. The real number of the frame is ticks
local ticks = 0
local share = CFG.share_answers ~= false
SHARED[N.PLAYER_PED_ID], SHARED[N.GET_ENTITY_COORDS], SHARED[N.GET_WANTED] = {}, { yes = {} }, {}
function Core.share(entry: any): () SHARED[entry] = { yes = {} } end
-- VISE ALLOWS EIGHT vise.on_tick IN ONE SCRIPT; with a ninth it refuses the whole mod (build .231, vise.log: "Luau tick handler limit exceeded"). So whatever is to run every frame and never
-- waits (no vise.wait in it!) does not get one of its own but joins this one: Core.each_frame(f).
local each = {} :: { any }
function Core.frame(): number return ticks end -- the number of this frame
function Core.each_frame(f: any): () each[#each + 1] = f end
vise.on_tick(function(dt: number) -- the first of all the mod's ticks: a new frame, all questions are new
	frame += 1
	ticks += 1
	if LOGS then Logs.frame(dt or 0.0) end
	for _, f in ipairs(each) do
		local ok, err = pcall(f, dt or 0.0)
		if not ok then if LOGS then log_("every frame: " .. tostring(err)) end end
	end
end)

local function nat(entry, ...)
	if entry == nil then -- N.SOMETHING is missing
		if Logs then Logs.missing(...) end
		return nil
	end
	local kept = share and SHARED[entry]
	if kept then
		local who, flag = ...
		if entry == N.PLAYER_PED_ID or who ~= nil and who == HER then
			kept = flag == true and (kept.yes or kept) or kept -- asked in two ways: two answers
			if kept.frame == frame then
				if LOGS then Logs.saved() end
				return kept.a, kept.b, kept.c
			end
		else
			kept = nil
		end
	elseif share then
		-- Remembered by the kind of the call ("h,b->b"), a few dozen texts. NEVER by the entry itself: nat({ "0x..", "h->b" }, x) makes a new one at every call, and each of them was kept for
		-- ever (builds .231 to .234): half a megabyte a minute, until VISE's 16 MB were full and the mod stopped.
		local kind = entry[2] or ""
		local w = WRITES[kind]
		if w == nil then -- gives nothing back = it does something
			w = string.sub(kind, -2) == "->"
			WRITES[kind] = w
		end
		if w then
			local who = ...
			if who == HER or type(who) ~= "string" then frame += 1 end -- it may be about her: forget
		end
	end
	if LOGS then Logs.count(entry[1]) end
	local ok, a, b, c = pcall(ncall, entry[1], entry[2], ...)
	if kept and ok and a ~= nil then
		kept.frame, kept.a, kept.b, kept.c = frame, a, b, c
		if entry == N.PLAYER_PED_ID and a ~= HER then
			HER = a
			frame += 1 -- another character
			kept.frame = frame
		end
	end
	if not ok then
		if LOGS then log_("native " .. entry[1] .. " failed: " .. tostring(a)) end
		return nil
	end
	return a, b, c
end

local function dist(ax: number, ay: number, az: number, bx: number, by: number, bz: number): number
	local dx, dy, dz = ax - bx, ay - by, az - bz
	return math.sqrt(dx * dx + dy * dy + dz * dz)
end

local function player(): unknown
	local h = nat(N.PLAYER_PED_ID)
	if h ~= nil and vise.native.handle_valid(h) then return h end
	return nil
end

-- SHARED STATE: the same three tables in every file. SLOW = functions and values the files share, S = the running robbery, VAULTS = the banks.
local SLOW = { t = 0.0, ptext_n = -999, ptext = "", jn = 0, jv = false,
	lines = {} :: { any }, badges = { alarm = false, cctv = false, drill = nil :: number? } }
local S = {
	mode = "idle",
	progress = 0.0,
	vault_progress = {} :: { [number]: number },
	vault = nil,
	alarm_off = {},
	footage_off = {},
	robbed = {},
	server_ent = {},
	server_looked = {},
	hud_lines = {},
	toast = nil,
	toast_t = 0.0,
	near_cash = false,
	progress_vault = nil,
	job_wanted = false,
}
Core.SLOW, Core.S, Core.VAULTS = SLOW, S, {}

Core.DRILL_PROP_KEY = "0x608107FCED69F20E" -- the drill as an object

Core.CFG, Core.N = CFG, N
Core.log = log_
Core.nat, Core.dist, Core.player, Core.resolve_names = nat, dist, player, resolve_names
return Core
