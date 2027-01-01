--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]]
if type(math.clamp) ~= "function" then
	math.clamp = function(value, minimum, maximum)
		return math.max(minimum, math.min(value, maximum))
	end
end

local CFG = {

	fade_in_seconds = 0.25,
	fade_out_seconds = 0.5,

	fix = {
		enabled = true,
		outrun = true,
		save_load = true,
		drill_cost = true,
		cooldown = true,
		multi_zone = true,
		keep_heat = true,
	save_heat = false,
	multi_timer = true,
	timer_distance = true,
	no_interference = true,
	reset_paid = true,
	newer_save = true,
		timer_sound = true,
		wanted_cap = true,
		bank_message = true,
		refund = true,
		key_clash = true,
	},
	fix_toggle_key = "F11",
	robbery_cooldown_seconds = 300,
	load_rewind_seconds = 10,
	load_forward_minutes = 5,
	timer_show_radius = 120.0,
	back_key = "BACK",
	stop_keys = { "W", "A", "S", "D", "SPACE" },
	redzone_banks = {
		{ x = nil, y = nil, z = nil, r = nil },
		{ x = 1704.29, y = 61.10, z = 3.30, r = 20 },
		{ x = 1626.97, y = 39.61, z = 3.10, r = 25 },
		{ x = nil, y = nil, z = nil, r = nil },
		{ x = nil, y = nil, z = nil, r = nil },
		{ x = nil, y = nil, z = nil, r = nil },
		{ x = nil, y = nil, z = nil, r = nil },
		{ x = nil, y = nil, z = nil, r = nil },
	},
	bank_radius = 45.0,
	protect_width = 4.27,
	protect_depth = 5.6,
	protect_start = -0.1,
	protect_side = 0.0,
	leave_radius = 120.0,

	zone_helicopter_marker_fade_start = 900.0,
	jason_model = "0xFBF1DAE41545B75D",
	weld_scenario = 0xA3A131C9,
	door_ray_length = 4.0,
	open_step_back = 0.6,
	rot_radians = true,
	door_swing_deg = 95.0,
	door_swing_seconds = 1.5,
	door_try_push = false,
	door_push = 60.0,
	door_hold_open = true,
	door_hide_fallback = true,
	teleport_fallback = false,
	door_system = true,
	mg_jam_seconds = 3.0,
	status_badges = false,
	status_rows = false,
	badge_dx = 0,
	badge_dy = 0,
	native_gauges = true,
	key_stop = "X",
	key_interact = "E",
	pad_stop = "B",
	pad_drill = "Y",
	pad_interact = "Y",
	drill_sound = true,
	drill_sound_volume = 0.5,
	hack_sound_volume = 0.20,
	alarm_sound_volume = 0.70,
	timer_sound_volume = 0.25,
	timer_sound_at = 10.0,
	typing_sound_volume = 0.8,
	success_sound_volume = 0.25,
	hacking_sound_volume = 0.2,
	hacking_move_volume = 0.2,
	hacking_cancel_volume = 0.2,
	error_sound_volume = 0.5,
	sound_switch_delay = 0.6,
	hold_wanted = false,
	jason_can_drill = false,
	kit_required = true,
	sprint_in_banks = true,
	kit_after_story = false,
	kit_gift_charges = 2,
	charge_price = 2500,
	charges_per_pack = 2,
	charge_packs = { { 2, 2500 }, { 4, 4800 }, { 8, 9000 } },
	first_bank_getaway_metres = 300,
	first_banks = 3,
	first_bank_kills = 3,
	breach_price = 20000,
	yasmani_text_after = 20.0,
	phone_text = false,
	yasmani_words = "Got something for you to pick up at the store.",
	yasmani_loud = { "I heard you love going loud", "I've got something bigger you might like", "Come to my spot, I'll hand it over to you" },
	yasmani_banks = { "I know you are the one hitting those banks", "Come to my spot", "I have something better for you" },
	shop_radius = 3.0,
	shop_walk_away = 1.0,
	kit_pickup_simple = true,
	kit_pickup_reverse = false,
	kit_pickup_reverse_time = 1.5,
	kit_pickup_slow_from = 1.6,
	kit_pickup_slowest = 0.4,
	kit_pickup_reach_start = 0.7,
	kit_pickup_pause = 0.35,
	kit_pickup_ease = 0.7,
	kit_pickup_grab_at = 0.9,
	kit_pickup_lift_end = 0.35,
	kit_pickup_blend = 0.5,
	drill_prop = true,
	drill_fwd = 0.55,
	drill_up = -0.07,
	drill_side = 0.0,
	kneel_dist = 0.50,
	walk_in = 0.98,
	anim_back = 0.35,
	drill_gap = -0.01,
	lock_heading = true,
	drill_pitch = 0.0,
	drill_roll = 270.0,
	drill_yaw = 95.0,
}

local function merge_cfg(source)
	for key, value in pairs(source) do CFG[key] = value end
end
merge_cfg(require("ZED_Core/ZED_CopDeployments"))
merge_cfg(require("ZED_Core/ZED_Alarms"))
merge_cfg(require("ZED_Core/ZED_Drills"))

do

	local ok_hot, hot_state = pcall(function() return (vise :: any).hot.take() end)
	CFG.hot_state = ok_hot and type(hot_state) == "table" and hot_state or nil
	local ok_settings, settings = pcall(require, "ZED_Core/ZED_Settings")
	if CFG.hot_state and not (ok_settings and type(settings) == "table") then

		pcall(vise.log, "[ZED_BankHeist] settings NOT applied, there is a mistake in ZED_Settings.luau (the old settings stay active): " .. tostring(settings))
		error("ZED_Settings.luau has a mistake: " .. tostring(settings), 0)
	end
	if ok_settings and type(settings) == "table" then
		for category, block in pairs(settings) do
			if category ~= "big_one" and type(block) == "table" then merge_cfg(block) end
		end
	else
		pcall(vise.log, "[ZED_BankHeist] settings file ZED_Settings.luau FAILED, built-in defaults in use: " .. tostring(settings))
	end
end

local function optional(name: string): any
	local ok, file = pcall(require, "ZED_Core/" .. name)
	if ok and type(file) == "table" then return file.on ~= false and file or nil end
	local why = string.lower(tostring(file))
	if not (string.find(why, "missing module", 1, true) or string.find(why, "could not open", 1, true) or string.find(why, "not found", 1, true)) then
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
	INCAPACITATED = { "0x2BFDD4D201674F42", "h->b" },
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

function Core.model_key(hash: any): string
	return (string.gsub(string.upper(tostring(hash)), "^0X0*", "0X"))
end
local function log_(msg: string): () if Logs then Logs.write(msg) end end
local ncall = Logs and Logs.stopwatch(vise.native.call) or vise.native.call :: any
Core.ncall, Core.LOGS, Core.Logs, Core.Debug, Core.ESP = ncall, LOGS, Logs, Debug, nil

local SHARED, WRITES = {} :: { [any]: any }, {} :: { [string]: boolean }
local frame, HER = 1, nil :: any
local ticks = 0
local share = CFG.share_answers ~= false
SHARED[N.PLAYER_PED_ID], SHARED[N.GET_ENTITY_COORDS], SHARED[N.GET_WANTED] = {}, { yes = {} }, {}
function Core.share(entry: any): () SHARED[entry] = { yes = {} } end

local each = {} :: { any }
function Core.frame(): number return ticks end
function Core.each_frame(f: any): () each[#each + 1] = f end
vise.on_tick(function(dt: number)
	frame += 1
	ticks += 1
	if LOGS then Logs.frame(dt or 0.0) end
	for _, f in ipairs(each) do
		local ok, err = pcall(f, dt or 0.0)
		if not ok then if LOGS then log_("every frame: " .. tostring(err)) end end
	end
end)

local function nat(entry, ...)
	if entry == nil then
		if Logs then Logs.missing(...) end
		return nil
	end
	local kept = share and SHARED[entry]
	if kept then
		local who, flag = ...
		if entry == N.PLAYER_PED_ID or who ~= nil and who == HER then
			kept = flag == true and (kept.yes or kept) or kept
			if kept.frame == frame then
				if LOGS then Logs.saved() end
				return kept.a, kept.b, kept.c
			end
		else
			kept = nil
		end
	elseif share then

		local kind = entry[2] or ""
		local w = WRITES[kind]
		if w == nil then
			w = string.sub(kind, -2) == "->"
			WRITES[kind] = w
		end
		if w then
			local who = ...
			if who == HER or type(who) ~= "string" then frame += 1 end
		end
	end
	if LOGS then Logs.count(entry[1]) end
	local ok, a, b, c = pcall(ncall, entry[1], entry[2], ...)
	if kept and ok and a ~= nil then
		kept.frame, kept.a, kept.b, kept.c = frame, a, b, c
		if entry == N.PLAYER_PED_ID and a ~= HER then
			HER = a
			frame += 1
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

Core.DRILL_PROP_KEY = "0x608107FCED69F20E"

Core.CFG, Core.N = CFG, N
Core.log, Core.nat, Core.dist, Core.player, Core.resolve_names = log_, nat, dist, player, resolve_names
return Core
