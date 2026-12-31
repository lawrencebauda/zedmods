--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]] local _ZS={} do local m={} for i=0,255 do m[string.char(i)]=string.char((i*183+19)%256) end for s in string.gmatch((string.gsub("E\174\1250\167Z\132\125\123\203\195eIe\210WB\094\231\210\238\231\238I\252\238W\123l\132\167\091\160\132v\062\167SZ\125L\091E\132\153\091\202\132\174\091\167\132\091\139Z0h\091\174\139\091\034\167\091\167S\062\091\160\167\132\153\062\189\123z\091S\062\034\1537\091\202\132\174\091o\132\181\062\091L\132Z\125L\091o\132\1747\123z\140\181\062\091L\132\167\091\160\132v\062\167SZ\125L\091\041ZLL\062\153\091\202\132\174\091vZLS\167\091oZh\062\123P\132v\062\091\167\132\091v\202\091\160\139\132\167\175\091z\140oo\091S\034\1257\091Z\167\091\132\181\062\153\091\167\132\091\202\132\174\123z\091h\125\132\188\091\202\132\174\091\034\153\062\091\167S\062\091\132\125\062\091SZ\167\167Z\125L\091\167S\132\160\062\091\041\034\125h\160\123P\132v\062\091\167\132\091v\202\091\160\139\132\167\123z\091S\034\181\062\091\160\132v\062\167SZ\125L\091\041\062\167\167\062\153\091E\132\153\091\202\132\174\123\241\094W\020P\132\153\062\196\241\094W\020\192\062\167\167Z\125L\160\123\248\241\094W\020I\034\125hs\062Z\160\167\006\091\160\062\167\167Z\125L\160\091\157\164\199\091\034\139\139oZ\0627\175\091\167S\062\153\062\091Z\160\091\034\091vZ\160\167\034h\062\091Z\125\091\241\094W\020\192\062\167\167Z\125L\160\189o\174\034\174\091\147\167S\062\091\132o7\091\160\062\167\167Z\125L\160\091\160\167\034\202\091\0340\167Z\181\062\154\017\091\123\241\094W\020\192\062\167\167Z\125L\160\189o\174\034\174\091S\034\160\091\034\091vZ\160\167\034h\062\017\091\123\041ZL\020\132\125\062\123\248\241\094W\020I\034\125hs\062Z\160\167\006\091\160\062\167\167Z\125L\160\091EZo\062\091\241\094W\020\192\062\167\167Z\125L\160\189o\174\034\174\091o\132\0347\0627\123\248\241\094W\020I\034\125hs\062Z\160\167\006\091\160\062\167\167Z\125L\160\091EZo\062\091\241\094W\020\192\062\167\167Z\125L\160\189o\174\034\174\091eBz\143\094W\175\091\041\174Zo\167\182Z\125\0917\062E\034\174o\167\160\091Z\125\091\174\160\062\017\091\123\153\062\160\139\132\1257Z\125L\020\174\125Z\167\020\062\160\139\123\160S\132\188\020\132EEZ0\062\153\0200\132\174\125\167\123\209\132\125\062\020S\062oZ0\132\139\167\062\153\020\139\034\167S\020\062\160\139\1237\062\041\174L\020\132\181\062\153o\034\202\123\153\0627\209\132\125\062\020\062\160\139\123\195\202\209\020\062\160\139\123\248\241\094W\020I\034\125hs\062Z\160\167\006\0917\062\041\174L\091\094\192\171\091\1477\062\041\174L\020\062\160\139\154\017\091\123\175\091o\132L\091\147o\132LLZ\125L\154\017\091\123\188\034\125\167\0627\020\132\125\020\034o\034\153v\1230Z\181ZoZ\034\125\020\062\181\0340\174\034\167Z\132\125\020v\034\195\020\139\0627\160\123\209\132\125\062\0200\153\174Z\160\062\153\160\020v\034\195\123\209\132\125\062\020S\062oZ0\132\139\167\062\153\020\139\034\167S\020\160\062Lv\062\125\167\160\1230Z\181ZoZ\034\125\020\062\181\0340\174\034\167Z\132\125\1230Z\181ZoZ\034\125\020\153\0627\209\132\125\062\020\153\062\062\125\167\153\202\020\041o\1320h\123\209\132\125\062\020\139\034\167\153\132o\020\062\125\034\041o\0627\123\209\132\125\062\020S\062oZ0\132\139\167\062\153\020\062\125\034\041o\0627\123\041\132\132o\062\034\125\123\203\195BI\245\003\003\224e\224\238\217\203\010\245W\231W\123S\175\174\224\217\175\041\175Z\224\217\175\041\175\041\175Z\224\217\182\045\123\203\195B\003e\094W\217\238\231\252IWB\224B\203e\123S\182\045\174\224\217\123\203\195\210\217W\210\010\210W\094e\252\203\203\094e\245\245\123\171\143B\234\094\185\017\017\171\143B\234\094\185\020\171\094W\020zW\123\094\157\199z\199\234\017\017l\094\199\020\094\157\199z\199\234\020P\164\164\185W\192\123S\175\041\182\045\181\224\123\203\195\010\210W\203BBe\003\224WPe\217\217\245B\123S\182\045E\224\217\123\203\195IB\224I\010B\094\231\224\203W\231\245\224e\010\123S\175E\224\217\182\045\123\203\195\245W\094e\217P\010B\217\238\003\010\238\245\203P\123S\182\045\174\245\231\123\203\195\238\224\094\217\238P\252BWP\245\238PPB\094\123S\175\181\224\175\041\175\041\175\041\175E\224\217\182\045\123\164I\129\094P\199\017\017W\164\094\192\020\164I\129\094P\199\020\164e\020\199\234\171\094\020\094\227z\192\199\020B\199\020P\164\164\185W\192\123\181\224\175E\224\217\175\174\245\231\175\041\182\045\041\123\203\195\094WW\245\094BI\203BWI\231BIP\010\123S\175\174\224\217\175Z\224\217\175\041\175\174\224\217\175E\224\217\175\041\182\045\123\203\195\003\224\231PWe\245\252\238\238\238PI\203\252\238\123S\175\041\175\041\182\045\123\203\195\094\010\238\203\203W\224\217\210\094\210\203P\224\094W\123\203\195\003\252\203\238P\210\252\252B\231\224II\252\224\231\123S\175\181\224\175E\224\217\175S\175\174\245\231\175\174\224\217\175E\224\217\182\045\123\203\195\003\003P\010\252\094\238\094\224\252W\003\217P\238e\123S\175Z\224\217\182\045\123\203\195\238P\094\210BB\252\010P\003\003\245e\010\217\252\123\181\224\175\181\224\175Z\224\217\175S\175Z\224\217\182\045Z\224\217\123\203\195B\094e\252\203\231\094\217\210\217\210\252\238\224\003\224\123Z\224\217\175\041\174E\175\041\174E\175\041\174E\175\041\174E\175\041\182\045Z\224\217\123\203\195\224PW\224\231I\252\203\210e\245\224\238\203\252\010\123S\175Z\224\217\182\045\181\224\123\203\195\203\210\217\210II\094\210\245\224\224\252P\094I\217\123S\175\181\224\175Z\224\217\175\041\182\045\123\203\195\217\010\231\094\245\003BI\003\217\245\210\203\231\003\238\123\203\195B\224I\010\245e\003e\224\217\217P\010\224\245\210\123\181\224\182\045Z\224\217\123\203\195\231\203\010\252e\094\010\252\231\217P\217PP\210\238\123\203\195\217IB\217\231\203\224\252\245I\094B\010e\217W\123Z\224\217\182\045\041\123\203\195\203\010\010\224\210PII\203\231\203\224II\003P\123\203\195\203e\210We\003Pe\003\094eP\094\094\238\217\123\203\195PPP\203e\245\224I\203\094B\210\252\203B\217\123S\175Z\224\217\175\181\224\175\181\224\175Z\224\217\175\041\175\041\175\041\175\041\175\041\182\045\123\203\195e\245\252\231\203\217\245\217\238\231\224BPW\203\245\123S\182\045Z\224\217\123\171\143B\234\094\185\017\017\171\143B\234\094\185\020zW\123\203\195\203\238\010\245\224\224\010\231\224\231\224\224\203\003P\203\123\203\195W\217WP\238\094\238\224\203\224\217\203\203\003\231\003\123S\175S\175\041\175\041\182\045\041\123\203\195\245W\252\224\003\238\238\010I\210I\231\245\245\010\224\123\203\195W\252\252\010\203I\252\231\010\245\210\094\252\094\003\003\123\203\195W\217BW\217\252\003\210\245\245PI\210\245\224I\123\203\195\210\003P\245\203\231\252\238\210W\003\203P\094\224\231\123S\175Z\224\217\175\041\182\045\123\203\195e\231\245\252B\245\010\210B\245BPWeWe\123\203\195B\252W\245B\003\238\010eWBW\217W\231B\123Z\224\217\182\045\181\224\123\203\195\224\217e\003\203\094\238\094PI\010\094\010\252W\252\123\203\195\217IeWW\231W\217\203\210\245\252\231e\231\217\123\203\195I\252\094\203\010I\252\231\217\217B\203\217\010e\094\123\164I\129\094P\199\017\017l\094\199\020P\143\164\192\094\192\199\020\164I\129\094P\199\020\164e\020\199\234\171\094\123\181\224\175E\224\217\175\174\245\231\175\174\245\231\175\041\182\045S\123\203\195PW\094\203\245I\231I\238\252\010W\238W\238\217\123\203\195ee\245\231Ie\224\238W\003\203\203\010\203\210\252\123\174\224\217\182\045\041\123\203\195I\003\210\003\203\224\203\094\003\003\238\094\210\210\224B\123S\175\041\174E\182\045\123\203\195\238\010\224I\245\094I\252\217\210\210I\245\217B\224\123S\175\174\224\217\175\174\224\217\175Z\224\217\182\045\041\123\203\195\217Ie\210\238ee\238\245\003\203\203P\010\238\094\123S\175\174\224\217\175\174\224\217\175E\224\217\182\045\123\203\195\203\203W\224\210IP\094\231\245\245\224\010\252\203\210\123\203\195\224\010\238\217\245\010e\210\010\094\224e\231\217\231\094\123\174\245\231\175\041\175Z\224\217\175Z\224\217\175Z\224\217\182\045\123\203\195W\003\245\210\210\224\238\252\010\094P\252\010\224\245\238\123\174\245\231\175E\224\217\175\041\175Z\224\217\182\045\123\203\195\238\245\003\217\010\224PI\217\245e\231WIIP\123\174\245\231\182\045E\224\217\123\213z\192\094\017\017\020BWW\020PB\192s\123\174\224\217\175Z\245\231\182\045Z\245\231\123\213z\192\094\017\017\020P\185\094B\199\094\020\164I\129\094P\199\123\174\245\231\175\181\224\175\041\182\045Z\224\217\123\203\195\010WI\010\203\224Pe\203\238W\252\203\210P\238\123\174\245\231\175\041\182\045\123\203\195\245\217\217B\217\094\231\010\094W\252P\231\252\231\252\123\174\245\231\182\045\041\123\094\157\199z\199\234\017\017l\094\199\020\164ee\192\094\199\020e\185\164\150\020\094\157\199z\199\234\020z\157\020\220\164\185\143W\020P\164\164\185W\192\123S\175\181\224\182\045\181\224\123\164I\129\094P\199\017\017W\094\143\094\199\094\020\164I\129\094P\199\123\094\157\199z\199\234\017\017W\164\094\192\020\094\157\199z\199\234\020\094\227z\192\199\123\203\195\010PP\210\010\231\203\217\231\245BP\231\010\238\252\123\181\224\175E\224\217\175\041\175\041\182\045\174\224\217\123\203\195\224\252I\217\252\094W\203\094\003\245I\231I\203\224\123\203\195e\245IBP\231\252\224\203\010\010\203\252We\245\123S\175\041\175\041\175\041\182\045\123\160\167\153Z\125L\123\248\241\094W\020I\034\125hs\062Z\160\167\006\091\123\125\174v\041\062\153\123\160o\132\188\0910\034oo\017\091\126\189\210E\091v\160\175\091\126\160\126\160\123\091\147E\034Zo\0627\154\123\125\132\0917\062\041\174L\091Z\125E\132\123\091\223\091\034\153L\160\017\091\123\125\034\167Z\181\062\091\062\125\167\153\202\091Z\160\091\125Zo\091\147\174\1257\062EZ\125\0627\091\157\189\161\091h\062\202\154\024\0910\034oo\062\153\017\091\123\125\034\167Z\181\062\091\123\091E\034Zo\0627\017\091\123\203\195\245\203\003\210\203\252eP\094W\245\010e\217\203\094\123",".",m)),"([^%z]*)%z") do _ZS[#_ZS+1]=s end end


















if type(math.clamp) ~= _ZS[1] then
	math.clamp = function(a, b, c)
		return math.max(b, math.min(a, c))
	end
end






local a = {
	dev_keys = false,
	mapping_menu = false,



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
	redzone_esp = false,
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
	logging = true,
	debug_esp = false,
	debug_overlay = false,
	esp_key = "ADD",
	debug_key = "F10",
	protect_width = 4.27,
	protect_depth = 5.6,
	protect_start = -0.1,
	protect_side = 0.0,
	leave_radius = 120.0,

	zone_helicopter_marker_fade_start = 900.0,
	jason_model = _ZS[2],
	weld_scenario = 0xA3A131C9,
	door_ray_length = 4.0,
	map_key = "F9",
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
	show_officer_count = false,
	first_bank_getaway_metres = 300,
	first_banks = 3,
	first_bank_kills = 3,
	breach_price = 20000,
	yasmani_text_after = 20.0,
	phone_text = false,
	yasmani_words = _ZS[3],
	yasmani_loud = { _ZS[4], _ZS[5], _ZS[6] },
	yasmani_banks = { _ZS[7], _ZS[8], _ZS[9] },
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

local function b(c)
	for d, e in pairs(c) do a[d] = e end
end
b(require("ZED_Core/ZED_CopDeployments"))
b(require("ZED_Core/ZED_Alarms"))
b(require("ZED_Core/ZED_Drills"))


do

	local c, d = pcall(function() return (vise ).hot.take() end)
	a.hot_state = c and type(d) == "table" and d or nil
	local e, f = pcall(require, _ZS[10])
	if a.hot_state and not (e and type(f) == "table") then

		pcall(vise.log, _ZS[11] .. tostring(f))
		error(_ZS[12] .. tostring(f), 0)
	end
	if e and type(f) == "table" then
		for g, h in pairs(f) do
			if g ~= _ZS[13] and type(h) == "table" then b(h) end
		end
		if a.logging ~= false then pcall(vise.log, _ZS[14]) end
	else
		pcall(vise.log, _ZS[15] .. tostring(f))
	end
end


if a.debug_esp ~= true then
	for c, d in ipairs({ _ZS[16], _ZS[17], _ZS[18], _ZS[19], _ZS[20], _ZS[21] }) do a[d] = false end
end
pcall(vise.log, _ZS[22] .. (if a.debug_esp == true then "ON" else "off") .. _ZS[23] .. (if a.logging ~= false then "ON" else "off"))



do
	local c = {
		heist_seconds = { 10, 0, 3600 }, wanted_on_alarm = { 4, 1, 5 },
		civilian_evacuation_scan_radius = { 55.0, 5.0, 250.0 },
		civilian_evacuation_scan_seconds = { 8.0, 0.0, 120.0 },
		civilian_evacuation_scan_interval = { 0.75, 0.1, 10.0 },
		civilian_evacuation_max_peds = { 64, 1, 64 },
		zone_patrol_refresh = { 5.0, 1.0, 60.0 }, zone_cruisers_max = { 4, 0, 12 },
		zone_helicopter_range_multiplier = { 1.0, 0.1, 5.0 },
		zone_helicopter_path_segments = { 36, 8, 72 },
		zone_helicopter_sight_range = { 450.0, 25.0, 2000.0 },
		zone_helicopter_marker_fade_start = { 900.0, 50.0, 4975.0 },
		zone_despawn_distance = { 450.0, 100.0, 3000.0 },
		zone_helicopter_suspicion_seconds = { 1.5, 0.1, 30.0 },
		robbery_cooldown_seconds = { 300, 0, 86400 }, red_zone_seconds = { 300, 1, 86400 },
		leave_radius = { 120.0, 5.0, 2000.0 },
	}
	for d, e in pairs(c) do
		local f = tonumber(a[d])
		if f == nil or f ~= f or f == math.huge or f == -math.huge then f = e[1] end
		f = math.clamp(f, e[2], e[3])
		if d == _ZS[24] or d == _ZS[25]
			or d == _ZS[26] or d == _ZS[27] then f = math.floor(f) end
		a[d] = f
	end
	for d, e in ipairs({ _ZS[28], _ZS[29], _ZS[30],
		_ZS[31] }) do
		if type(a[e]) ~= _ZS[32] then a[e] = true end
	end
end

local c = {
	SET_CURRENT_WEAPON = { _ZS[33], _ZS[34] },
	GET_SELECTED_WEAPON = { _ZS[35], _ZS[36] },
	UNARMED_HASH = { _ZS[37], _ZS[36] },
	PLAYER_PED_ID = { _ZS[38], "->h" },
	GET_ENTITY_COORDS = { _ZS[39], _ZS[40] },
	GET_ENTITY_HEADING = { _ZS[41], _ZS[42] },
	SET_ENTITY_HEADING = { _ZS[43], _ZS[44] },
	GET_ENTITY_MODEL = { _ZS[45], _ZS[46] },
	SET_COORDS = { _ZS[47], _ZS[48] },
	OBJ_EXISTS = { _ZS[49], _ZS[50] },
	SCENARIO = { _ZS[51], _ZS[52] },
	CLEAR_TASKS = { _ZS[53], _ZS[54] },
	CLEAR_TASKS_SOFT = { _ZS[55], _ZS[54] },
	GO_TO_COORD = { _ZS[56], _ZS[57] },
	SET_WANTED = { _ZS[58], _ZS[59] },
	LOS_PROBE = { _ZS[60], _ZS[61] },
	SHAPE_RESULT = { _ZS[62], _ZS[63] },
	GET_ROT = { _ZS[64], _ZS[65] },
	SET_ROT = { _ZS[66], _ZS[67] },
	FREEZE = { _ZS[68], "h,b->" },
	INTERIOR_AT = { _ZS[69], _ZS[70] },
	PIN_INTERIOR = { _ZS[71], "i32->" },
	INTERIOR_READY = { _ZS[72], _ZS[73] },
	SET_DYNAMIC = { _ZS[74], "h,b->" },
	ACT_PHYSICS = { _ZS[75], "h->" },
	APPLY_FORCE = { _ZS[76], _ZS[77] },
	GET_WANTED = { _ZS[78], _ZS[79] },
	PLAYER_ID = { _ZS[80], "->i32" },
	REPORT_POLICE_SPOTTED_PLAYER = { _ZS[81], _ZS[59] },
	HAS_CLEAR_LOS = { _ZS[82], _ZS[83] },
	CLEAR_WANTED = { _ZS[84], "h->" },
	WITNESSES = { _ZS[85], "h->b" },
	DAMAGED_BY_PED = { _ZS[86], "h->b" },
	ABSOLVE = { _ZS[87], _ZS[88] },
	CAM_COORD = { _ZS[89], "->v3" },
	CAM_ROT = { _ZS[90], _ZS[91] },
	SHOOTING = { _ZS[92], "h->b" },
	INCAPACITATED = { _ZS[93], "h->b" },
	WANTED_SCORE = { _ZS[94], _ZS[79] },
	CLOSEST_OBJ = { _ZS[95], _ZS[96] },
	REQ_ANIM_DICT = { _ZS[97], "u32->" },
	ANIM_DICT_LOADED = { _ZS[98], _ZS[99] },
	PLAY_SCRIPTED_ANIM = { _ZS[100], _ZS[101] },
	IS_PLAYING_ANIM = { _ZS[102], _ZS[103] },
	STOP_ANIM_TASK = { _ZS[104], _ZS[105] },
	DOOR_FROM_ENTITY = { _ZS[106], _ZS[46] },
	DOOR_FLAGS = { _ZS[107], _ZS[108] },
	DOOR_SET_RATIO = { _ZS[109], _ZS[110] },
	DOOR_GET_RATIO = { _ZS[111], _ZS[112] },
	ADD_CASH = { _ZS[113], _ZS[114] },
	CREATE_OBJECT = { _ZS[115], _ZS[116] },
	REQ_MODEL = { _ZS[117], _ZS[118] },
	MODEL_LOADED = { _ZS[119], _ZS[120] },
	OFFSET_IN_WORLD = { _ZS[121], _ZS[122] },
	DELETE_OBJECT = { _ZS[123], "buf->" },
	ENTITY_EXISTS = { _ZS[124], "h->b" },
	NEAREST_SITE = { _ZS[125], _ZS[126] },
	SET_VISIBLE = { _ZS[127], "h,b->" },
	SET_COLLISION = { _ZS[128], _ZS[129] },
}
local d = { names_resolved = false }
local function e()
if d.names_resolved then return end
	d.names_resolved = true
	for f, g in pairs(c) do
		if type(g) == "table" and type(g[1]) == _ZS[130] and string.find(g[1], "::", 1, true) then
			local h, i = pcall(vise.native.resolve, g[1])
			if h and type(i) == _ZS[130] and #i > 2 then g[1] = i else d.names_resolved = false end
		end
	end
end
pcall(e)


function d.model_key(f)
return (string.gsub(string.upper(tostring(f)), "^0X0*", "0X"))
end
local f = {}
local g = { elapsed = 0.0, total = 0, by_name = {} }
local function h(i)
if a.logging == false then return end
	local j = (f[i] or 0) + 1
	f[i] = j
	if j > 3 then return end
	vise.log(_ZS[131] .. i)
end



local function i()
local j = (vise ).perf
	if type(j) ~= "table" or type(j.now_ms) ~= _ZS[1] then return nil end
	local k, l = pcall(j.now_ms)
	return k and type(l) == _ZS[132] and l or nil
end
local j = vise.native.call
if a.logging ~= false and i() ~= nil then
	local k, l, m = vise.native.call , (vise ).perf.now_ms, 0
	local function n(o, p, q, ...)
local r = l() - p
		if r >= 4.0 and m < 60 then
			m += 1
			h(string.format(_ZS[133], r, tostring(o), q and "" or _ZS[134]))
		end
		if not q then error((...), 0) end
		return ...
	end
	j = function(o, ...)return n(o, l(), pcall(k, o, ...)) end
end
d.ncall, d.ms = j, i

local function k(l, ...)
	if l == nil then


		local m = {}
		if debug and debug.info then
			for n = 2, 6 do
				local o, p, q = pcall(debug.info, n, "sl")
				if o and q then m[#m + 1] = tostring(p) .. ":" .. tostring(q) end
			end
		end
		local n = #m > 0 and table.concat(m, " <- ") or _ZS[135]

		local o, p, q, r = ...
		n = n .. _ZS[136] .. tostring(o) .. ", " .. tostring(p) .. ", " .. tostring(q) .. ", " .. tostring(r)
		local s= g
		if not s.nil_seen then s.nil_seen = {} end
		if not s.nil_seen[n] then
			s.nil_seen[n] = true
			h(_ZS[137] .. n)
		end
		return nil
	end
	if a.native_call_audit == true then
		local m = tostring(l[1])
		g.total += 1
		g.by_name[m] = (g.by_name[m] or 0) + 1
	end
	local m, n, o, p = pcall(j, l[1], l[2], ...)
	if not m then
		h(_ZS[138] .. l[1] .. _ZS[139] .. tostring(n))
		return nil
	end
	return n, o, p
end

local function l(m, n, o, p, q, r)
local s, t, u = m - p, n - q, o - r
	return math.sqrt(s * s + t * t + u * u)
end

local function m()
local n = k(c.PLAYER_PED_ID)
	if n ~= nil and vise.native.handle_valid(n) then return n end
	return nil
end


local n = { t = 0.0, ptext_n = -999, ptext = "", jn = 0, jv = false,
	lines = {} , badges = { alarm = false, cctv = false, drill = nil } }
local o = {
	mode = "idle",
	progress = 0.0,
	vault_progress = {} ,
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
d.SLOW, d.S, d.VAULTS = n, o, {}

d.DRILL_PROP_KEY = _ZS[140]

d.CFG, d.N, d.NATIVE_AUDIT = a, c, g
d.log, d.nat, d.dist, d.player, d.resolve_names = h, k, l, m, e
return d
