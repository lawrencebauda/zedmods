--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]]
local Core = require("ZED_Core/ZED_Core")

local CustomPrompt = require("ZED_Core/ZED_CustomPrompt")
local DeathSquad = require("ZED_Core/ZED_DeathSquad")
local Drill = require("ZED_Core/ZED_RuntimeDrills")()
local Focus = require("ZED_Core/ZED_Focus")
local Hud = require("ZED_Core/ZED_Hud")
local Input = require("ZED_Core/ZED_Input")
local Notice = require("ZED_Core/ZED_Notice")
local NPC = require("ZED_Core/ZED_NPC")
local Profile = require("ZED_Core/ZED_CriminalProfile")
local Prompts = require("ZED_Core/ZED_Prompts")
local Props = require("ZED_Core/ZED_Props")
local Shop = require("ZED_Core/ZED_Shop")
local Sound = require("ZED_Core/ZED_Sound")

local N, nat, dist = Core.N, Core.nat, Core.dist

local function load(key: string): any
	local ok, data = pcall(vise.storage.get, key)
	return ok and data or nil
end

return function(): any

local CFG = { kit_required = true, leave_radius = 120.0, status_badges = false, wanted_on_alarm = 4, vault_music = false, vault_music_volume = 0.6, vault_music_path = "ZED_Sounds/vault_song.wav",
	yasmani_words = "I got something that might help you out.", locker_fill = 0.5, locker_max = 10, locker_gems = 0.8, pro_points_big = 10, big_closed_days = 3,
	language_key = "F10", music_key = "F11", music_select_key = "F12", guard_accuracy = 65, units_open_doors = true, vault_money_loose = 15, big_heist_seconds = 300,
	music_choices = { "ZED_Sounds/vault_song.wav", "ZED_Sounds/vault_song_2.wav", "ZED_Sounds/vault_song_3.wav", "ZED_Sounds/vault_song_4.wav" } } :: any
do
	local ok, settings = pcall(require, "ZED_Core/ZED_Settings")
	if ok and type(settings) == "table" and type(settings.big_one) == "table" then for key, value in pairs(settings.big_one) do CFG[key] = value end end
	for _, text in require("ZED_Core/ZED_DoorList").read(CFG.doors) do  end

	local music = load("zed_big_music")
	if type(music) == "table" then
		if type(music.enabled) == "boolean" then CFG.vault_music = music.enabled end
		if type(music.path) == "string" and music.path ~= "" then CFG.vault_music_path = (string.gsub(music.path, "^ZED_Bank_sounds/", "ZED_Sounds/")) end
	end
end
local SLOW = setmetatable({ REST = { closed = false, rewarded = false } }, { __index = Core.SLOW }) :: any
local HEIST = { err = {} :: { [string]: any }, calm = 0.0 } :: any
SLOW.HEIST = HEIST

local KIT = setmetatable({}, { __index = function(_, key)
	return if key == "drill" or key == "charges" or key == "texted" then Shop.KIT[key] else nil
end }) :: any
for key, value in pairs(load("zed_big_kit") or {}) do KIT[key] = value end
local function save_kit(): ()
	local out = {}
	for key, value in pairs(KIT) do out[key] = value end
	pcall(vise.storage.set, "zed_big_kit", out)
end

local S = { mode = "idle", alarm_off = {}, footage_off = {}, robbed = {}, vault_progress = {} } :: any
local function save_state(): ()
	local out = { alarm_off = {}, footage_off = {} } :: any
	for name, list in pairs(out) do for index, on in pairs(S[name]) do if on then list[#list + 1] = index end end end
	pcall(vise.storage.set, "zed_big_state", out)
end
do
	local old = load("zed_big_state")
	if type(old) == "table" then for _, name in { "alarm_off", "footage_off" } do for _, index in old[name] or {} do S[name][index] = true end end end
end

local TR: any = {
	lang = "en",
	col = { de = 1, fr = 2, es = 3 },
	order = { "en", "de", "fr", "es" },
	names = { en = "English", de = "Deutsch", fr = "Français", es = "Español" },
	plain = { ["Ä"] = "AE", ["Ö"] = "OE", ["Ü"] = "UE", ["ä"] = "ae", ["ö"] = "oe", ["ü"] = "ue", ["ß"] = "ss",
		["É"] = "E", ["È"] = "E", ["Ê"] = "E", ["À"] = "A", ["Â"] = "A", ["Ç"] = "C", ["Î"] = "I", ["Ô"] = "O",
		["Û"] = "U", ["é"] = "e", ["è"] = "e", ["ê"] = "e", ["ë"] = "e", ["à"] = "a", ["â"] = "a", ["ç"] = "c",
		["î"] = "i", ["ï"] = "i", ["ô"] = "o", ["ù"] = "u", ["û"] = "u", ["Á"] = "A", ["Í"] = "I", ["Ó"] = "O",
		["Ú"] = "U", ["Ñ"] = "N", ["á"] = "a", ["í"] = "i", ["ó"] = "o", ["ú"] = "u", ["ñ"] = "n", ["¿"] = "", ["¡"] = "" },
}
require("ZED_Core/ZED_BigWords")({ TR = TR })
function TR.t(source: string): string
	local column = TR.col[TR.lang]
	local row = column and TR.words[source]
	if not row then return source end
	return row[column]
end
function TR.f(source: string, ...): string return string.format(TR.t(source), ...) end
function TR.n(one: string, many: string, amount: number): string return amount == 1 and TR.t(one) or TR.f(many, amount) end
function TR.up(source: string): string return string.upper(source) end
local ok_lang, saved_lang = pcall(vise.storage.get, "zed_big_language")
if ok_lang and type(saved_lang) == "string" and table.find(TR.order, saved_lang) then
	TR.lang = saved_lang
end
Notice.translate = function(text: string): string return TR.t(text) end
local ACQ = {
	say = function(title: string, message: string?, warning: boolean?): () Hud.notice(title, message or "", warning == true) end,
	tell = function(title: string, subtitle: string?, warning: boolean?, plain: string): () Hud.notice(title, plain or subtitle or "", warning == true) end,
}

local WP = setmetatable({}, {
	__index = function(_, key) return CustomPrompt.slot("big_" .. tostring(key)) end,
	__newindex = function(_, key, value) CustomPrompt.slots["big_" .. tostring(key)] = value end,
}) :: any
local function world_prompt(slot: string, vi: number, spot: any, ahead: number, up: number, label: string, dt: number): boolean
	return CustomPrompt.show("big_" .. slot, vi, spot, ahead, up, label, dt)
end
local function wp_drop(slot: string): () CustomPrompt.drop("big_" .. slot) end

local function near(x: number, y: number, r: number): boolean return (x + 960) ^ 2 + (y + 1240) ^ 2 < r * r end
function Core.SLOW.big_room_at(x: number, y: number, z: number): any return SLOW.room_at(x, y, z) end

function Core.SLOW.big_place(x: number, y: number, z: number): string
	if (x + 960) ^ 2 + (y + 1240) ^ 2 > 6400 then return "out" end
	local r = SLOW.room_near(x, y, z)
	return r == nil and "none" or r.kind == "outside" and "out" or "in"
end

function SLOW.call_police(ped: any, stars: number): ()
	nat(N.SET_WANTED, ped, stars)
	local x, y = nat(N.GET_ENTITY_COORDS, ped, true)
	if type(x) ~= "number" or not near(x, y, 400.0) then return end
	local ok, zone = DeathSquad.to_big_bank()

end

function SLOW.big_clock_set(seconds: number?): ()
	Core.SLOW.big_clock = seconds
end

function Core.SLOW.big_clock_tick(ped: any, dt: number): ()
	local left = Core.SLOW.big_clock
	if not left then
		if Sound.TIMER.vi == 99 then Sound.timer_stop() end
		return
	end
	if Core.SLOW.paused or not ped then return end
	left -= dt
	Core.SLOW.big_clock = left
	if left <= 0 then

		Core.SLOW.big_clock = nil
		NPC.eye_alarm(ped, "the time is up", "", nil)
	elseif left <= (Core.CFG.timer_sound_at or 10.0) then
		local x, y, z = nat(N.GET_ENTITY_COORDS, ped, true)
		if type(x) == "number" and SLOW.room_at(x, y, z) ~= nil then Sound.timer(99, x, y, z)
		elseif Sound.TIMER.vi == 99 then Sound.timer_stop() end
	end
end

function SLOW.alarm_stars(ped: any, x: number, y: number, z: number): ()
	local H = HEIST
	local w = tonumber(nat(N.GET_WANTED, ped)) or 0
	local came = w > 0 and H.stars == 0

	local inside = came and (SLOW.room_near(x, y, z) ~= nil or (x + 960) ^ 2 + (y + 1240) ^ 2 < 1600 and Core.SLOW.indoors(ped))

	if inside then
		SLOW.REST.rang = true
		if NPC.CROWD.react and not SLOW.REST.closed then NPC.eye_alarm(ped, "the game gave her stars in the bank", "", nil)
		else DeathSquad.big_alarm("the game gave her stars in the bank") end
	end
	H.stars = w
end

function SLOW.game_minute(): number?
	local function clock(hash: string): number? return tonumber(SLOW.gar_call(hash, "->i32") or 0) end
	local year = clock("0x73B5B7451EC9235D") or 0
	local month = (clock("0x86154E53D2BB1703") or 0) + 1
	local day = clock("0x3ABB7F5A20D02869") or 0
	if year < 1900 then return nil end
	if month <= 2 then year -= 1 month += 12 end
	local days = 365 * year + year // 4 - year // 100 + year // 400 + (153 * (month - 3) + 2) // 5 + day
	return days * 1440 + (clock("0x3D4E6E6637D30DF7") or 0) * 60 + (clock("0x47DC2440B1E9DDCE") or 0)
end
function SLOW.rest_save(): ()
	local took = {}
	for spot, piles in SLOW.vm_took or {} do
		for pile in piles do took[#took + 1] = { s = spot, p = pile } end
	end
	pcall(vise.storage.set, "zed_big_robbed", {
		v = 2, at = SLOW.REST.at, took = took, clean = SLOW.REST.clean == true,
		rewarded = SLOW.REST.rewarded == true,
	})
end
function SLOW.big_away(): ()
	local V, ped = SLOW.REST, Core.player()
	if not ped then return end
	local ok_dead, is_dead = pcall(vise.native.call, "ENTITY::IS_ENTITY_DEAD", "h->b", ped)
	if ok_dead and is_dead == true then
		V.away, V.rewarded = nil, true
		SLOW.rest_save()

		return
	end
	if (tonumber(nat(N.GET_WANTED, ped)) or 0) > 0 or nat(N.WITNESSES, ped) == true then return end
	V.away = nil
	if not V.clean then
		Notice.show("getaway")
		V.rewarded = true
		SLOW.rest_save()
		return
	end
	if type(Core.SLOW.clean_crimes) == "function" then pcall(Core.SLOW.clean_crimes, ped, "Big One clean getaway") end
	Core.SLOW.clean_left = 15
	if not Profile.reward(CFG.pro_points_big, "Big One clean getaway") then
		Notice.show("clean_getaway")
	end
	V.rewarded = true
	SLOW.rest_save()
end
function SLOW.rest_end(reason: string): ()
	local V = SLOW.REST
	V.at, V.closed, V.away, V.rewarded, V.robbed, V.rang = nil, false, nil, false, nil, nil
	SLOW.NAT.got, SLOW.NAT.base = 0, nil
	SLOW.up_open = nil
	SLOW.vm_left = {}
	SLOW.vm_done, SLOW.vm_took, SLOW.vm_chk, SLOW.vm_lost_n = {}, {}, {}, {}
	SLOW.rest_save()

	local ped = Core.player()
	if ped and SLOW.vm_spots then
		for _, spot in SLOW.vm_spots() do
			if SLOW.vm_base and SLOW.vm_base[spot.id] then pcall(SLOW.vm_wipe, ped, spot) end
		end
	end
	if SLOW.fill_clear then pcall(SLOW.fill_clear) end
end

function SLOW.big_hit(): ()
	local V = SLOW.REST
	if V.at then return end
	V.robbed = V.robbed or next(SLOW.vm_took) ~= nil or (SLOW.NAT.got or 0) > 0 or SLOW.BANG ~= nil and SLOW.BANG.blown == true and not SLOW.cards.reshut
	V.rang = V.rang or NPC.EYE.alarm ~= nil and NPC.EYE.alarm ~= false
	if V.rang and not V.robbed then
		local ok, dead = pcall(vise.native.call, "ENTITY::IS_ENTITY_DEAD", "h->b", Core.player())
		if ok and dead == true then V.rang = nil end
	end
end
function SLOW.big_drop(ped: any): ()
	SLOW.CODE.on, SLOW.WIRE.on, SLOW.MIR.on = false, false, false
	Core.SLOW.big_puzzle = false
	for name in table.clone(NPC.CROWD and NPC.CROWD.live or {}) do pcall(NPC.drop, name) end
	for kind in SLOW.CARD_KIND or {} do pcall(SLOW.card_drop, kind) end
	if SLOW.vm_spots and SLOW.vm_base then
		for _, spot in SLOW.vm_spots() do
			if SLOW.vm_base[spot.id] then pcall(SLOW.vm_wipe, ped, spot) end
		end
	end
	pcall(SLOW.place_end)
	pcall(SLOW.bang_remove, ped)
	pcall(SLOW.bang_unseal)
	for _, pad in SLOW.cards and SLOW.cards.pad or {} do
		pcall(SLOW.kill, pad.copy)
		pad.copy, pad.copy_key = nil, nil
		pcall(SLOW.keypad_show, ped, pad, true)
	end
	if SLOW.LIFT and SLOW.LIFT.set == false then pcall(SLOW.lift_floors, true) end

	for e in pairs(SLOW.HID) do
		if vise.native.handle_valid(e) and nat(N.ENTITY_EXISTS, e) == true then
			Props.show(e, true)
			Props.solid(e, true)
		end
	end
	table.clear(SLOW.HID)
	pcall(SLOW.song_stop)
	pcall(SLOW.fill_clear)
	for _, slot in { "card", "bang", "charge" } do pcall(wp_drop, slot) end
end
local function shut_down(): ()
	local ped = Core.player()
	if not ped then return end
	SLOW.big_drop(ped)
	pcall(SLOW.big_fresh, "robbed, the bank is closed")

	local n = 0
	for id, was_locked in pairs(table.clone(SLOW.HOT.nat)) do
		pcall(SLOW.door_back, id, was_locked)
		SLOW.HOT.nat[id] = nil
		n += 1
	end
	SLOW.cards.applied = nil

end
function SLOW.rest_tick(x: number, y: number, z: number, near: boolean): ()
	local V = SLOW.REST
	V.played = (V.played or 0) + 1
	local now = SLOW.game_minute() or V.played // 2 + 1
	if V.at == nil and not V.read then
		V.read = true
		local ok, data = pcall(vise.storage.get, "zed_big_robbed")

		if ok and type(data) == "table" and type(data.at) == "number" and data.v == 2 then
			V.at, V.clean, V.rewarded = data.at, data.clean == true, data.rewarded == true
			for _, entry in type(data.took) == "table" and data.took or {} do
				SLOW.vm_took[entry.s] = SLOW.vm_took[entry.s] or {}
				SLOW.vm_took[entry.s][entry.p] = true
			end
		end
	end
	if near then SLOW.big_hit() end
	if not V.at and (V.robbed or next(SLOW.vm_took) ~= nil or V.rang and CFG.big_close_alarm ~= false) and not near then
		local robbed = V.robbed == true or next(SLOW.vm_took) ~= nil
		V.at = now
		V.clean = V.wiped == true or SLOW.cards.wiped == true
		V.away, V.rewarded = robbed or nil, not robbed
		V.robbed, V.rang = nil, nil
		SLOW.rest_save()
		if SLOW.fill_clear then pcall(SLOW.fill_clear) end

	end
	if V.at and now < V.at then SLOW.rest_end("an older save was loaded") end
	if V.at and now - V.at >= CFG.big_closed_days * 1440 and not near then SLOW.rest_end("the closure period expired") end
	if near then V.wiped = nil elseif V.at and not V.rewarded then V.away = true end
	if V.away then SLOW.big_away() end
	local was = V.closed
	V.closed = V.at ~= nil
	if V.closed and not was then shut_down() end
end

Profile.cap(function(x: number, y: number, z: number): (boolean, boolean)
	local Z = Core.SLOW.heist.zones[99]
	local red = Z ~= nil and type(Z.x) == "number" and type(Z.r) == "number" and (x - Z.x) ^ 2 + (y - Z.y) ^ 2 <= (Z.red or Z.r) ^ 2
	local close = (x + 960) ^ 2 + (y + 1240) ^ 2 < 150 * 150
	local alarm = not Z and NPC.EYE.alarm ~= nil and NPC.EYE.alarm ~= false
	return red or close and (alarm or SLOW.room_at(x, y, z) ~= nil), close
end, "profile_cap_big")
function Core.SLOW.big_alarm_cut(): boolean return SLOW.cards ~= nil and SLOW.cards.alarm_cut == true end
function Core.SLOW.big_vault_open(): boolean return SLOW.BANG ~= nil and SLOW.BANG.blown == true and not SLOW.REST.closed end
function SLOW.nat_got(amount: number): ()
	SLOW.NAT.got = (SLOW.NAT.got or 0) + amount
	SLOW.NAT.t = 0.0

end

SLOW.mine_pack = Core.SLOW.mine_pack
SLOW.scan_near, SLOW.seen_near, SLOW.gar_size = Props.scan, Props.seen, Props.size
SLOW.POSE = require("ZED_Core/ZED_Animation").CLIPS.work[1]
local E = {
	ACQ = ACQ, ANIM_BLEND = 0.25, CFG = CFG, KIT = KIT, LOGN = { n = 0 }, MAP = { on = false, page = "main", sel = 1, status = {} }, N = N, RELEASE = true, S = S, SLOW = SLOW,
	STATUS = { lines = {}, badges = nil }, TR = TR, UI = nil, UI_KEEP = { t = 0.0 }, VAULTS = {}, WP = WP, YAS = { at_counter = false, pick = false },
	clock = function(): number return Drill.ANIM_STATE.clock or 0 end, anim_once = Shop.anim_once, anim_params = Drill.anim_params, j32 = Drill.j32,
	dist = dist,  nat = nat, player = Core.player, save_kit = save_kit, save_state = save_state, nearest_vault = function(...) return nil, nil, math.huge end,
	notice = function(title, message) Hud.notice(title, message) end, toast = Hud.toast, world_prompt = world_prompt, wp_drop = wp_drop,
	pad_axis = Input.pad_axis, pad_down = Input.pad_down, pad_just = Input.pad_just, pad_on = Input.pad_on,
}
for _, name in { "ZED_BigData", "ZED_BigLoot", "ZED_BigCards", "ZED_BigPuzzles", "ZED_BigDoors", "ZED_DoorList", "ZED_BigRooms", "ZED_NPC", "ZED_BigBreach", "ZED_BigHeist" } do
	local ok, why = pcall(function()
		local part = require("ZED_Core/" .. name) :: any
		if type(part) == "table" then part = part.big_one end
		part(E)
	end)
	if not ok then

		local function nothing(): () end
		return { ready = false, start = nothing, go = nothing, unload = nothing, player_changed = nothing, busy = function(): boolean return false end }
	end
end

pcall(SLOW.hot_take, type(Core.CFG) == "table" and Core.CFG.hot_state or nil)
pcall(function() (vise :: any).hot.keep(SLOW.hot_keep) end)

function Core.SLOW.bang_screen(Draw: any): ()
	if SLOW.BANG.t ~= nil then SLOW.bang_draw(Draw) end
end

if Hud.UI then
	local said = {} :: { [string]: boolean }
	local function try(name: string, fn: any, ...): ()
		local ok, why = pcall(fn, ...)
		if ok or said[name] then return end
		said[name] = true

	end
	pcall(Hud.UI.hud, function(dt: number)
		try("focus", Focus.draw, Hud.UI.draw, dt or 0.0)
		if SLOW.CODE.on then try("code_draw", SLOW.code_draw, Hud.UI.draw) end
		if SLOW.WIRE.on then try("wire_draw", SLOW.wire_draw, Hud.UI.draw) end
		if SLOW.MIR.on then try("mir_draw", SLOW.mir_draw, Hud.UI.draw) end
	end)
end

local function save_music(): () pcall(vise.storage.set, "zed_big_music", { enabled = CFG.vault_music, path = CFG.vault_music_path }) end
local function restart_music(): ()
	pcall(SLOW.song_stop)
	if SLOW.SONG then SLOW.SONG.out, SLOW.SONG.t = true, 0 end
end
local KEYS = {
	language_key = function(): ()
		TR.lang = TR.order[(table.find(TR.order, TR.lang) or 1) % #TR.order + 1]
		pcall(vise.storage.set, "zed_big_language", TR.lang)
		Notice.show("language", TR.names[TR.lang])
	end,
	music_key = function(): ()
		CFG.vault_music = not CFG.vault_music
		if CFG.vault_music then restart_music() else pcall(SLOW.song_stop) end
		save_music()
		Notice.show(CFG.vault_music and "music_on" or "music_off")
	end,
	music_select_key = function(): ()
		CFG.vault_music_path = CFG.music_choices[(table.find(CFG.music_choices, CFG.vault_music_path) or 1) % #CFG.music_choices + 1]
		restart_music()
		save_music()
		Notice.show("music_picked", CFG.vault_music_path)
	end,
}

local function run(label: string, fn: any, ...): boolean

	local ok, why = pcall(fn, ...)

	if not ok then
		local E = HEIST.err[label]
		if type(E) ~= "table" or E.why ~= tostring(why) then E = { why = tostring(why), n = 0 } HEIST.err[label] = E end
		E.n += 1

	end
	return ok
end

local LATER = {
	{ "closed or open", 1.0, 0.0, function(_ped: any, x: number, y: number, z: number): () SLOW.rest_tick(x, y, z, near(x, y, math.clamp(tonumber(CFG.big_close_distance) or 150.0, 80.0, 600.0))) end, true },
	{ "locked puzzles", 1.0, 0.5, function(_ped: any, x: number, y: number, z: number): () if next(SLOW.TRY) ~= nil then SLOW.try_far(x, y, z) end end, true },
	{ "free doors", 0.18, 0.1, function(_ped: any, x: number, y: number, z: number): () SLOW.marks_step(x, y, z) end, false, true },
	{ "hidden things", 2.0, 0.7, function(ped: any, x: number, y: number, z: number): () SLOW.hide_tick(ped, x, y, z) end },
	{ "vault money", 2.0, 1.4, function(ped: any, x: number, y: number, z: number): () do SLOW.vm_tick(ped, x, y, z) end end },
} :: { any }
for _, J in LATER do J.t = J[2] - J[3] end
local function later(here: boolean, closed: boolean, ped: any, x: number, y: number, z: number, dt: number): ()
	for _, J in LATER do
		if here and (not closed or J[6]) or J[5] then
			J.t += dt
			if J.t >= J[2] then
				J.t = 0.0
				run(J[1], J[4], ped, x, y, z)
			end
		end
	end
end

local function in_trunk(x: number, y: number, z: number, dt: number): ()
	local Y, kit, trunk = Shop.YAS, NPC.renzu_kit(), NPC.RENZU.counter
	local here = trunk ~= nil and trunk.open
	if KIT.soon and KIT.big ~= true and KIT.drill and here then SLOW.breach_ready(true) end
	local waits = (tonumber(KIT.order) or 0) > 0 and KIT.drill == true
	local shown = waits and kit ~= nil and dist(x, y, z, kit.x, kit.y, kit.z) <= 40.0
	Shop.charge_on_desk(shown, dt, kit or Shop.DESK, shown and NPC.renzu_ajar())
	local F = CustomPrompt.slot("big_charge").fade
	if not waits or not here or Y.list ~= nil or Y.pick or Y.busy then
		if F then F.left = math.min(F.left or 0, 8) end
		return
	end
	local grey = Prompts.faded("take_charge_trunk")
	world_prompt("charge", 2, { x = trunk.x, y = trunk.y, z = trunk.z, h = 0.0, grey = grey, key = Core.CFG.key_trunk_shop, pad = Core.CFG.pad_trunk_shop, row = 1 }, 0.0, 0.5, Prompts.get("take_charge_trunk"), dt)
	if not grey and (Input.key_just(Core.CFG.key_trunk_shop) or Input.device() == "pad" and Input.pad_just(Core.CFG.pad_trunk_shop)) then
		F = CustomPrompt.slot("big_charge").fade
		if F then F.left = 0 end
		Y.took = true
		SLOW.breach_take()
	end
end

local function counter(x: number, y: number, z: number, dt: number): ()
	if NPC.renzu_sells() then in_trunk(x, y, z, dt) return end
	local shop, desk = Shop.SHOP, Shop.DESK
	local at_him = type(shop) == "table" and dist(x, y, z, shop.x, shop.y, shop.z) <= 3.0
	if KIT.soon and KIT.big ~= true and KIT.drill and at_him then SLOW.breach_ready(true) end
	local waits = (tonumber(KIT.order) or 0) > 0 and KIT.drill == true
	Shop.charge_on_desk(waits and dist(x, y, z, desk.x, desk.y, desk.z) <= 40.0, dt)
	if not waits or not at_him or Shop.YAS.list ~= nil or Shop.YAS.pick then return end

	local at = { x = desk.x, y = desk.y, z = desk.z, h = desk.h, grey = Prompts.faded("take_charge") }
	if world_prompt("charge", 1, at, Shop.COUNTER.fit.fwd, Shop.COUNTER.fit.up + 0.15, Prompts.get("take_charge"), dt) then
		wp_drop("charge")
		SLOW.breach_take()
	end
end
local function puzzle_on(): boolean return SLOW.CODE.on or SLOW.WIRE.on or SLOW.MIR.on end

local function puzzle(P: any, label: string, fn: any, ped: any, x: number, y: number, z: number, dt: number): ()
	if not run(label, fn, ped, x, y, z, dt) then
		P.on = false
		SLOW.place_end()
	end
end
local function tick(ped: any, x: number, y: number, z: number, dt: number): ()
	for key, fn in KEYS do
		local ok, down = pcall(vise.input.just_pressed, CFG[key])
		if ok and down == true then fn() end
	end
	HEIST.px, HEIST.py = x, y

	run("his message", SLOW.breach_wait, dt)
	if SLOW.HOT.fresh then run("settings", SLOW.hot_report) end
	run("mark on the map", SLOW.mark_tick, dt)
	run("his counter", counter, x, y, z, dt)
	if NPC.CROWD.react then run("people down", NPC.eye_fell, ped, x, y) end
	HEIST.calm = if near(x, y, 400.0) then 8.0 else math.max(0.0, HEIST.calm - dt)
	Core.SLOW.big_ui = near(x, y, 150.0)
	local here = HEIST.calm > 0
	later(here, SLOW.REST.closed == true, ped, x, y, z, dt)
	if not here then
		Core.SLOW.big_puzzle = false
		SLOW.CODE.on = false
		return
	end
	if SLOW.REST.closed then
		Core.SLOW.big_puzzle, SLOW.CODE.on = false, false
		if SLOW.cards.reshut and near(x, y, 60.0) then
			SLOW.cards.reshut = nil
			run("vault door", SLOW.bang_shut, ped)
			nat(N.DOOR_LOCK_STATE, SLOW.BANG.id, 1)
		end
		run("closed notice", SLOW.closed_tip, x, y)
		return
	end
	if Core.SLOW.fell == 0.0 and puzzle_on() then
		SLOW.CODE.on, SLOW.WIRE.on, SLOW.MIR.on = false, false, false
		pcall(SLOW.place_end)
	end

	run("cards and doors", SLOW.card_tick, ped, x, y, z)
	run("alarm", SLOW.alarm_stars, ped, x, y, z)

	if WP.card.id and not WP.card.want then wp_drop("card") end
	puzzle(SLOW.WIRE, "wire puzzle", SLOW.wire_tick, ped, x, y, z, dt)
	if puzzle_on() then run("puzzle device", SLOW.dev_tick) end
	puzzle(SLOW.CODE, "code puzzle", SLOW.code_tick, ped, x, y, z, dt)
	puzzle(SLOW.MIR, "mirror puzzle", SLOW.mir_tick, ped, x, y, z, dt)
	Core.SLOW.big_puzzle = puzzle_on()
	run("reader lights", SLOW.reader_lights, x, y, z)
	run("elevator", SLOW.lift_tick, ped, x, y, z, dt)
	if not run("breach", SLOW.bang_tick, ped, x, y, z, dt) then SLOW.BANG.busy = nil end
	run("vault music", SLOW.song_tick, x, y, z)
	run("guards and staff", NPC.eye_tick, ped, x, y, z, dt)
	run("closed notice", SLOW.closed_tip, x, y)
	if SLOW.sg and #SLOW.sg > 0 then
		run("loot stacks", SLOW.stack_tick)
		run("vault money, physics", SLOW.vm_physics, ped, x, y, z, dt)
	end
	run("people", NPC.tick, ped, x, y, z, dt)
	run("locker loot", SLOW.fill_scan, ped, x, y, z, dt)
end

local GO = { on = false, busy = false, dt = 0.0 } :: any
local function start(): ()
	vise.on_tick(function(_dt: number)
		if not GO.on then return end
		local ped, dt = GO.ped, math.clamp(GO.dt, 0.0, 0.25)
		GO.on, GO.dt = false, 0.0
		GO.busy, CustomPrompt.hold = true, "big_"
		local ok, why = pcall(tick, ped, GO.x, GO.y, GO.z, dt)
		GO.busy, CustomPrompt.hold = false, nil
		if not ok and HEIST.err.tick ~= tostring(why) then
			HEIST.err.tick = tostring(why)

		end
	end)
end
local function go(ped: any, x: number, y: number, z: number, dt: number): ()
	if GO.busy then return end
	GO.on, GO.ped, GO.x, GO.y, GO.z, GO.dt = true, ped, x, y, z, tonumber(dt) or 0.0
end

local function unload(cleanup_ped: any?): ()
	local current_ped = cleanup_ped or Core.player()
	if current_ped then
		SLOW.big_drop(current_ped)
	end
	pcall(SLOW.mark_drop)
	save_state()
	save_kit()

end

local function player_changed(previous_ped: any?): ()
	local me = Core.player()
	local x, y = nil :: any, nil :: any
	if me then x, y = nat(N.GET_ENTITY_COORDS, me, true) end
	if type(x) == "number" and HEIST.px and (x - HEIST.px) ^ 2 + (y - HEIST.py) ^ 2 < 100.0 * 100.0 then
		SLOW.CODE.on, SLOW.WIRE.on, SLOW.MIR.on = false, false, false
		pcall(SLOW.place_end)
		if SLOW.BANG.busy then SLOW.BANG.busy = nil end
		for _, slot in { "card", "bang", "charge" } do pcall(wp_drop, slot) end
		GO.on = false

		return
	end
	unload(previous_ped)
	pcall(SLOW.big_fresh, "player character changed")
	HEIST.calm = 0.0
	GO.on = false
end

Core.SLOW.big_loaded = function(): ()
	local C = SLOW.cards
	if NPC.eye_dirty() or next(C.have) ~= nil or next(C.open) ~= nil or C.alarm_cut or C.wiped or (SLOW.NAT.got or 0) > 0 or SLOW.BANG.blown then
		SLOW.big_fresh("a save was loaded")
	end
	SLOW.REST.robbed, SLOW.REST.rang = nil, nil
end

Core.SLOW.charge_shop = {
	sells = function(): boolean return KIT.big == true end,
	wanted = function(): boolean return KIT.big ~= true and KIT.soon ~= true end,
	earned = function(way: string?): () if KIT.big ~= true and KIT.soon ~= true then SLOW.breach_soon(way) end end,

	robbed = function(vi: number): (number, boolean)
		local banks = type(KIT.banks) == "table" and KIT.banks or {}
		local new = banks["b" .. vi] ~= true
		banks["b" .. vi] = true
		KIT.banks = banks
		if new then save_kit() end
		local n = 0
		for _ in pairs(banks) do n += 1 end
		return n, new
	end,

	finish = function(): boolean
		if KIT.big == true then return false end
		Core.SLOW.first, Core.SLOW.killed.n, Core.SLOW.killed.off = nil, 0, true
		KIT.way = KIT.way or "loud"
		SLOW.breach_ready()
		return true
	end,

	reset = function(): boolean
		local G, H = Core.SLOW, Core.SLOW.heist
		if Core.S.mode ~= "idle" or Core.S.pending_open or next(Core.S.robbed) ~= nil or G.first ~= nil then return false end
		for _, t in { H.timers, H.fires, H.rung, H.zones, H.responses } do if next(t) ~= nil then return false end end
		local me = Core.player()
		local x, y = nil :: any, nil :: any
		if me then x, y = nat(N.GET_ENTITY_COORDS, me, true) end
		if type(x) ~= "number" or near(x, y, 250.0) or SLOW.REST.away then return false end
		for _, key in { "big", "soon", "way", "banks", "gift", "order" } do KIT[key] = nil end
		save_kit()
		G.killed.n, G.killed.off = 0, false
		table.clear(G.killed.inside)
		if SLOW.REST.at ~= nil or SLOW.REST.robbed or SLOW.REST.rang then SLOW.rest_end("the missions start over") end
		table.clear(G.cooldown)
		pcall(vise.storage.set, "cooldown", G.cooldown)
		return true
	end,

	wipe = function(): number
		local n = tonumber(KIT.breach) or 0
		KIT.breach = 0
		save_kit()
		for role in SLOW.cards.have do n += 1 end
		SLOW.cards.have = {}
		return n
	end,
	waiting = function(): boolean return (tonumber(KIT.order) or 0) > 0 end,
	order = function(): ()
		KIT.order = (tonumber(KIT.order) or 0) + 1
		save_kit()

	end,
}

return { ready = true, start = start, go = go, busy = function(): boolean return GO.busy end, unload = unload, player_changed = player_changed }
end
