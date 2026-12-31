--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]]
local RELEASE = true
local MOD_VERSION = "1.0.26"

local Core = require("ZED_Core/ZED_Core")
local LOGS = Core.LOGS
local Animation = require("ZED_Core/ZED_Animation")
local Props = require("ZED_Core/ZED_Props")
local CFG, N, log_, nat, dist, player = Core.CFG, Core.N, Core.log, Core.nat, Core.dist, Core.player
for _, k in ipairs({ "key_ring_left", "key_ring_right", "key_stop", "key_drill", "key_interact" }) do
	CFG[k] = string.upper(tostring(CFG[k] or ""))
end

vise.log("[ZED_BankHeist] BUILD 2026-12-30.232: starts again (one tick handler too many in .231); asks the game once a frame, sets the big bank up in small steps")

local VAULTS = Core.VAULTS

local S = Core.S

local Hud = require("ZED_Core/ZED_Hud")
local Notice = require("ZED_Core/ZED_Notice")
local TEXT = Hud.TEXT
local Prompts = require("ZED_Core/ZED_Prompts")
local UI, STATUS, HACK, ACQ = Hud.UI, Hud.STATUS, Hud.HACK, Hud.ACQ
local toast, notice = Hud.toast, Hud.notice

local CustomPrompt = require("ZED_Core/ZED_CustomPrompt")
if not UI or not CustomPrompt.ready() then
	vise.log("[ZED_BankHeist] ZED_BankHeist needs VISE 0.9 or newer (its ui_kit / prompt_helpers scripts are missing) - not started.")
	return
end
local WP: { [string]: any } = CustomPrompt.slots
for _, name in { "drill", "pc", "kit", "box", "buy" } do CustomPrompt.slot(name) end
local DRILL_P = WP.drill
local wp_drop, world_prompt = CustomPrompt.drop, CustomPrompt.show
local function drill_prompt(vi: number, door: any, text: string, dt: number): boolean
	return world_prompt("drill", vi, door, 0.7, 0.35, text, dt)
end

local Shop = require("ZED_Core/ZED_Shop")
local KIT, YAS, COUNTER, HAND, PICK_SPOT = Shop.KIT, Shop.YAS, Shop.COUNTER, Shop.HAND, Shop.PICK_SPOT
local yas_give, yas_tick, yas_open_list = Shop.yas_give, Shop.yas_tick, Shop.yas_open_list

local Vaults = require("ZED_Core/ZED_Vaults")
local OPENED, find_door, open_door, nearest_vault = Vaults.OPENED, Vaults.find_door, Vaults.open_door, Vaults.nearest_vault
local in_bank_interior = Vaults.in_bank_interior
local DOOR_KEEP_T = 0

local State = require("ZED_Core/ZED_BankState")
local GUARD, save_state = State.GUARD, State.save_state

local UI_KEEP = 0.0
local SLOW = Core.SLOW
local function is_jason(ped): boolean
	SLOW.jn -= 1
	if SLOW.jn > 0 then return SLOW.jv end
	SLOW.jn = 30
	local m = nat(N.GET_ENTITY_MODEL, ped)
	SLOW.jv = type(m) == "string" and string.upper(string.sub(m, 3)) == string.upper(string.sub(CFG.jason_model, 3))
	return SLOW.jv
end

local DrillModule = require("ZED_Core/ZED_RuntimeDrills")
local Drill = DrillModule()
local DRILL_DICT, DRILL_CLIPS = Drill.DRILL_DICT, Drill.DRILL_CLIPS
local DRILL_ENTER, DRILL_EXIT = Drill.DRILL_ENTER, Drill.DRILL_EXIT
local j32 = Drill.j32
local anim_params, ANIM_STATE = Drill.anim_params, Drill.ANIM_STATE
local play_drill_anim = Drill.play_drill_anim

local Input = require("ZED_Core/ZED_Input")
SLOW.key_just, SLOW.pad_val, SLOW.pad_label, SLOW.GLYPH = Input.key_just, Input.pad_val, Input.pad_label, Input.GLYPH

local Sound = require("ZED_Core/ZED_Sound")

local Drilling = require("ZED_Core/ZED_Drilling")
local PROP, MG = Drilling.PROP, Drilling.MG
Hud.gauges(MG)

local RACK_KEYS = { "0x1D76C3A09945F3A7" }

local MAP = { grab = false, page = "main", on = false, sel = 1, fire = nil :: string?, status = {} :: { string }, bank = "" }

local SCAN_ACC = 0.0
local NPC = require("ZED_Core/ZED_NPC")

SLOW.heist = { zones = {} :: { [number]: any }, responses = {} :: { [number]: any }, timers = {} :: { [number]: number }, fires = {} :: { [number]: number }, vi = nil :: number?, left = 0.0, seen = {} :: { [number]: boolean }, rung = {} :: { [number]: boolean },
	focus = nil :: number?, fire = nil :: number?, t = 0.0, w = 0, pin = 0.0, veil = 0.0 }
SLOW.N_TRIGGER_ALARM = { "0x458EBEB961382E0A", "u32->" }
SLOW.N_IN_VEHICLE = { "PED::IS_PED_IN_ANY_VEHICLE", "h,b->b" }
Core.share(SLOW.N_IN_VEHICLE)
SLOW.N_GET_ENTITY_SPEED = { "ENTITY::GET_ENTITY_SPEED", "h->f32" }
SLOW.N_FORGET = { "0x765EEACC6CBCDD50", "h,u32,h->" }

SLOW.fades = {}

function SLOW.ease(key: string, on: boolean, dt: number?): number
	local secs = (on and CFG.fade_in_seconds or CFG.fade_out_seconds) or 0
	local d = secs > 0 and (dt or 0) / secs or 1
	local a = SLOW.fades[key] or 0
	a = if on then math.min(1, a + d) else math.max(0, a - d)
	SLOW.fades[key] = a
	return a
end
function SLOW.dim(c: any, a: number): any
	return { c[1], c[2], c[3], (c[4] or 1) * a }
end
function SLOW.fixed(name: string): boolean
	return CFG.fix.enabled == true and CFG.fix[name] == true
end
local DeathSquad = require("ZED_Core/ZED_DeathSquad")
DeathSquad.start()

Hud.timer(YAS, Shop.money)
CustomPrompt.start(UI, SLOW)
local ESP = Core.Debug and Core.Debug.start() or nil :: any
local MapPlacements = require("ZED_Core/ZED_RuntimeMapPlacements")
MapPlacements()
local AlarmModule = require("ZED_Core/ZED_RuntimeAlarms")
AlarmModule({ save_state=function() save_state() end })

Hud.helicopter()
if ESP then ESP.overlay(nearest_vault) end

local FREED_ON_LOAD = false
local shop_line: string? = nil

local FAR = { on = false, t = 1.0, r = 75.0 }
local EMPTY_LINES = {}
local function quiet_here(x: number, y: number, z: number): boolean
	if ESP and ESP.borders then return false end
	if SLOW.heist.vi or SLOW.heist.focus or next(SLOW.heist.zones) ~= nil or next(SLOW.heist.responses) ~= nil or next(SLOW.heist.timers) ~= nil then return false end
	if next(NPC.evac) ~= nil or DeathSquad.waiting() then return false end
	if S.mode ~= "idle" or S.pending_open or HACK.on or HACK.done > 0 or MAP.on then return false end
	if GUARD.on or GUARD.hold or #OPENED > 0 or ACQ.t > 0 or ACQ.m.t > 0 or Hud.CARD.t > 0 or S.toast_t > 0 or (S.obj_t or 0) > 0 then return false end
	if next(S.robbed) ~= nil or next(S.alarm_off) ~= nil or next(S.footage_off) ~= nil then return false end
	if YAS.list ~= nil or YAS.pick or COUNTER.ent ~= nil or HAND.ent ~= nil then return false end
	if SLOW.absolve_wait or (SLOW.clean_left or 0) > 0 then return false end
	if nearest_vault(x, y, z, FAR.r) then return false end
	if Shop.SHOP and dist(x, y, z, Shop.SHOP.x, Shop.SHOP.y, Shop.SHOP.z) <= FAR.r then return false end
	if PICK_SPOT and dist(x, y, z, PICK_SPOT.x, PICK_SPOT.y, PICK_SPOT.z) <= FAR.r then return false end
	return true
end

SLOW.PC_POSE = "ambient@scenarios@stand@counter@computer@female_a@average@base"
function SLOW.pc_going(): boolean return SLOW.pc_scene ~= nil and SLOW.pc_scene.state == "walks" end
function SLOW.pc_start(ped: any, v: any): ()
	if SLOW.pc_scene then return end
	wp_drop("pc")
	local function hack(): ()
		HACK.on, HACK.t, HACK.done = true, 0.0, 0.0
		Sound.hack(v.pc.x, v.pc.y, v.pc.z)
	end
	if type(v.pc.h) ~= "number" or v.pc.auto then hack() return end
	SLOW.pc_scene = Animation.at_place(ped, v.pc, {
		clock = Drilling.clock, dict = SLOW.PC_POSE, clip = "base", back = 0.11, blend = 0.5,
		face = { x = v.pc.x - math.sin(v.pc.h) * 0.6, y = v.pc.y + math.cos(v.pc.h) * 0.6, z = v.pc.z },
		done = function(ok: boolean, _info: any)
			if not ok then SLOW.pc_scene = nil return end
			SLOW.pc_moved = Input.move_watch(Drilling.clock)
			hack()
		end,
	})
end
function SLOW.pc_scene_tick(): ()
	local s = SLOW.pc_scene
	if not s or s.state == "walks" then return end
	if s.state == "over" then SLOW.pc_scene = nil return end
	if not HACK.on or SLOW.pc_moved and SLOW.pc_moved() then
		SLOW.pc_scene = nil
		s:stop()
	end
end

if UI then
	vise.on_tick(function(dt: number)
		UI_KEEP = math.max(0, UI_KEEP - (dt or 0))

		if FAR.on and UI_KEEP <= 0 and SLOW.big_ui ~= true and not (ESP and ESP.awake()) and not CustomPrompt.awake() then return end
		local ui_started = (type(os) == "table" and type(os.clock) == "function") and os.clock() or nil
		pcall(UI.tick, dt)
		if type(ui_started) == "number" and type(os) == "table" and type(os.clock) == "function" then
			local ui_ms = (os.clock() - ui_started) * 1000.0
			if ui_ms >= 5.0 then if LOGS then log_(string.format("[ZED_BankHeist] Luau phase hitch: UI.tick %.2fms", ui_ms)) end end
		end
	end)
end

require("ZED_Core/ZED_Menu")

local BIG = require("ZED_Core/ZED_BigAdapter")()

local perf_frame = 0
local function ZED_Bank_perf_clock(): number?
	if not LOGS then return nil end
	local t = Core.Logs.ms()
	return t and t / 1000.0
end
local function ZED_Bank_perf_report(label: string, started: number?): ()
	if started == nil then return end
	local ended = ZED_Bank_perf_clock()
	if ended == nil then return end
	local ms = (ended - started) * 1000.0
	if (SLOW.frames or 0) - perf_frame > 1 then return end
	if LOGS then Core.Logs.part(label, ms) end
	if ms >= 5.0 and (SLOW.hitches or 0) < 120 then
		SLOW.hitches = (SLOW.hitches or 0) + 1
		if LOGS then log_(string.format("[ZED_BankHeist] Luau phase hitch: %s %.2fms%s", label, ms, SLOW.doing and " (" .. SLOW.doing .. ")" or "")) end
	end
end

vise.on_tick(function(dt: number)
	local main_perf_started = ZED_Bank_perf_clock()
	perf_frame = SLOW.frames or 0
	SLOW.doing = nil
	Input.poll(dt or 0)
	Sound.probe_tick(dt or 0)
	Sound.success_flush()
	WP.kit.want, WP.buy.want = false, false
	if S.toast_t > 0 then S.toast_t = S.toast_t - (dt or 0) end
	if (S.obj_t or 0) > 0 then S.obj_t -= (dt or 0) end
	local menu_perf_phase = ZED_Bank_perf_clock()
	SLOW.menu_tick(dt or 0)
	ZED_Bank_perf_report("menu and capture", menu_perf_phase)
	if not SLOW.pad_seen and SLOW.menu_t == 0.0 and Input.pad_on() then pcall(SLOW.pad_log) end
	if not vise.native.available() then return end
	local ped = player()
	if not ped then return end
	local x, y, z = nat(N.GET_ENTITY_COORDS, ped, true)
	if type(x) ~= "number" then return end

	if SLOW.ped ~= nil and SLOW.ped ~= ped then
		if LOGS then log_("new player ped (save loaded or character switched): resetting the mod's session state") end
		if BIG and BIG.ready then pcall(BIG.player_changed, SLOW.ped) end
		Sound.stop()
		Sound.alarm_stop()
		Sound.hack_stop()
		Drilling.remove_drill_prop()
		ANIM_STATE.playing, ANIM_STATE.heading, Drilling.anchor = false, nil, nil
		S.mode, S.vault, S.pending_open, S.progress = "idle", nil, nil, 0.0
		if SLOW.fixed("reset_paid") then SLOW.paid = nil end
		for _, t in { S.server_ent, S.server_looked, OPENED } do table.clear(t) end
		if not SLOW.fixed("keep_heat") then SLOW.clear_heat() end
		HACK.on, HACK.t, HACK.done = false, 0.0, 0.0
		if GUARD.hold then nat(N.SET_MAX_WANTED, GUARD.max) end
		SLOW.getaway_end("new player ped")
		NPC.witness = nil
		GUARD.on, GUARD.hold = false, false
		pcall(vise.storage.set, "alarm_guard", 0)
		SLOW.absolve_wait, SLOW.clean_left = false, 0
		S.calm = 0.0
		S.job = nil
		save_state()
	end
	SLOW.ped = ped

	local big_perf_phase = ZED_Bank_perf_clock()
	if BIG and BIG.ready then
		local ok_big, err_big = pcall(BIG.tick, ped, x, y, z, dt or 0)
		if not ok_big then if LOGS then log_("[Big One] tick failed: " .. tostring(err_big)) end end
	end
	ZED_Bank_perf_report("Sinfrontera Big One", big_perf_phase)

	if not FREED_ON_LOAD then
		FREED_ON_LOAD = true
		local dh = j32(DRILL_DICT)
		for _, c in ipairs({ DRILL_ENTER, DRILL_EXIT, DRILL_CLIPS[1], DRILL_CLIPS[2], DRILL_CLIPS[3] }) do
			if nat(N.IS_PLAYING_ANIM, ped, dh, j32(c), 3) == true then
				nat(N.CLEAR_TASKS, ped, false, false)
				if LOGS then log_("freed Lucia from a drill clip left over from before the reload") end
				break
			end
		end
	end
	if not Core.names_resolved then pcall(Core.resolve_names) end
	if SLOW.mission_pause(dt or 0) then return end
	FAR.t = FAR.t + (dt or 0)
	if FAR.t >= 0.5 then
		FAR.t = 0.0
		local was = FAR.on
		FAR.on = quiet_here(x, y, z)
		if FAR.on and not was then
			CustomPrompt.drop_all()
			pcall(yas_tick, false, false, false)
			S.hud_lines, STATUS.lines, STATUS.badges = EMPTY_LINES, EMPTY_LINES, nil
			if ESP then ESP.units_empty() end
			UI_KEEP = math.max(UI_KEEP, 1.0)
		end
	end
	if FAR.on then
		Shop.kit_text_tick(dt or 0)
		if not MAP.on then return end
		FAR.on, FAR.t = false, 0.0
	end
	MAP.fire = nil

	Shop.phone_relabel()
	if CFG.kit_required then
		Shop.kit_text_tick(dt or 0)

		local near_shop = Shop.SHOP ~= nil and S.mode == "idle"
			and dist(x, y, z, Shop.SHOP.x, Shop.SHOP.y, Shop.SHOP.z) <= (Shop.SHOP.sign and 12.0 or CFG.shop_radius) + (YAS.near and 0.3 or 0.0)
		YAS.near = near_shop
		if UI then
			local want_drill = KIT.texted and not KIT.drill and PICK_SPOT ~= nil
				and dist(x, y, z, PICK_SPOT.x, PICK_SPOT.y, PICK_SPOT.z) <= 40.0
			COUNTER.retry = math.max(0, COUNTER.retry - (dt or 0))
			if COUNTER.ent and not (vise.native.handle_valid(COUNTER.ent) and nat(N.ENTITY_EXISTS, COUNTER.ent) == true) then
				COUNTER.ent, COUNTER.kit = nil, false
			end
			if want_drill and not COUNTER.ent and not HAND.ent and COUNTER.retry <= 0 and (COUNTER.fails or 0) < 30 then
				if not COUNTER.spawn(ped) then COUNTER.retry = 1.0 end
			elseif not want_drill and COUNTER.kit and not YAS.pick then
				Shop.counter_remove()
			end
			YAS.at_counter = COUNTER.kit and COUNTER.ent ~= nil
			if YAS.at_counter and near_shop and KIT.texted and not KIT.drill and not YAS.pick then
				YAS.full = COUNTER.hands_full(ped, dt or 0) or Prompts.faded("take_kit")
				world_prompt("kit", 1, { x = PICK_SPOT.x, y = PICK_SPOT.y, z = PICK_SPOT.z, h = PICK_SPOT.h, grey = YAS.full }, COUNTER.fit.fwd, COUNTER.fit.up + 0.15,
					Prompts.get("take_kit"), dt or 0)
				if YAS.full then

				elseif Input.key_name(CFG.key_interact) or SLOW.pad_val(CFG.pad_interact) > 0.5 then yas_give() end
			end

			local charge_here = SLOW.charge_shop ~= nil and SLOW.charge_shop.waiting()
			if near_shop and KIT.drill and YAS.list == nil and not YAS.pick and ACQ.t <= 0 and PICK_SPOT and not charge_here then
				local off = Prompts.faded("buy_charges")
				world_prompt("buy", 1, { x = PICK_SPOT.x, y = PICK_SPOT.y, z = PICK_SPOT.z, h = PICK_SPOT.h, grey = off }, COUNTER.fit.fwd, COUNTER.fit.up + 0.15, Prompts.get("buy_charges"), dt or 0)
				if not off and (Input.key_name(CFG.key_interact) or SLOW.pad_val(CFG.pad_interact) > 0.5) then yas_open_list() end
			end
			local placing = want_drill and not YAS.at_counter and (COUNTER.fails or 0) < 30
			local at_spot = (not YAS.at_counter and not placing)
				or (YAS.at_counter and not YAS.full and not WP.kit.id and dist(x, y, z, PICK_SPOT.x, PICK_SPOT.y, PICK_SPOT.z) <= 1.5)
			YAS.metres = Shop.SHOP and dist(x, y, z, Shop.SHOP.x, Shop.SHOP.y, Shop.SHOP.z) or 0.0
			yas_tick(near_shop, at_spot, not WP.buy.id and not charge_here and not Prompts.faded("buy_charges"))
			if YAS.pick then
				YAS.pick = false
				wp_drop("kit")
				if YAS.take then YAS.take:hide() end
				if YAS.buy then YAS.buy:hide() end
				local ok, done = pcall(COUNTER.pickup, ped)
				COUNTER.pace(ped, nil)
				ANIM_STATE.each, HAND.custom = nil, nil
				pcall(COUNTER.hold_end)
				if not (ok and done) then
					if LOGS then log_("pickup: did not play through (" .. tostring(done) .. ")") end
					pcall(Shop.hand_remove)
					pcall(Shop.counter_remove)
				end
				if done ~= "retry" and done ~= "cancelled" and Shop.KIT.drill then Hud.item(Hud.TEXT.drill_added, true) end
				if ok and (done == "retry" or done == "cancelled") then
					YAS.take_back()
					if done == "retry" then Notice.show("desk_closer") end
				end
			end
		elseif near_shop then
				if not KIT.drill then
					shop_line = string.format(TEXT.hint_take, Input.btn(CFG.key_interact, CFG.pad_interact), CFG.kit_gift_charges)
					if (SLOW.key_just(CFG.key_interact) or Input.pad_just(CFG.pad_interact)) then
						KIT.drill = true
						KIT.charges = KIT.charges + CFG.kit_gift_charges
						KIT.texted = true
						Shop.save_kit()
						Notice.show("kit_given")
					end
				else
					shop_line = string.format((string.gsub(TEXT.hint_buy, "%%s", Input.btn(CFG.key_interact, CFG.pad_interact), 1)),
						CFG.charges_per_pack, CFG.charge_price, KIT.charges)
					if (SLOW.key_just(CFG.key_interact) or Input.pad_just(CFG.pad_interact)) then
						local result = YAS.pay(CFG.charge_price)
						if result == "bank_unread" then
							Notice.show("no_balance")
						elseif result == "unread" then
							Notice.show("no_cash_read")
						elseif result == "poor" then
							Hud.no_funds("$" .. tostring(CFG.charge_price))
						elseif result == "ok" then
							KIT.charges = KIT.charges + CFG.charges_per_pack
							Shop.save_kit()
							Hud.item(string.format("+%d %s", CFG.charges_per_pack, if CFG.charges_per_pack == 1 then TEXT.item_charge else TEXT.item_charges), true)
						else
							Notice.show("purchase_failed")
						end
					end
				end
			end
		end

	DOOR_KEEP_T = DOOR_KEEP_T + 1
	for i = 1, #OPENED do
		local r = OPENED[i]
		if r.door_id and r.sign and DOOR_KEEP_T % 20 == 0 then
			nat(N.DOOR_SET_RATIO, r.door_id, r.sign * 1.0, false, 2)
		end
		if r.hold and r.target then
			local step = (CFG.rot_radians and math.rad(CFG.door_swing_deg) or CFG.door_swing_deg) / CFG.door_swing_seconds * (dt or 0)
			local d = r.target - r.hold[3]
			if math.abs(d) <= step then r.hold[3] = r.target else r.hold[3] = r.hold[3] + (d > 0 and step or -step) end
		end
		if r.hold then
			pcall(vise.native.call, N.SET_ROT[1], N.SET_ROT[2], r.ent, r.hold[1], r.hold[2], r.hold[3], 2, true)
		end
	end
	for i = #OPENED, 1, -1 do
		local r = OPENED[i]
		if r.closing and r.hold and r.hold[3] == r.target then
			Props.solid(r.ent, true, true)
			table.remove(OPENED, i)
		end
	end

	if S.pending_open and S.mode == "idle" then
		local pv = VAULTS[S.pending_open]
		if not pv then
			S.pending_open = nil
		else
			local hd = pv.door.h
			local fx, fy = -math.sin(hd), math.cos(hd)
			local rx, ry = math.cos(hd), math.sin(hd)
			local dx, dy = x - pv.door.x, y - pv.door.y
			local ahead, side = dx * fx + dy * fy, dx * rx + dy * ry
			if ahead <= -CFG.open_step_back or math.abs(side) >= 1.3 or dist(x, y, z, pv.door.x, pv.door.y, pv.door.z) > 4 then
				S.pending_open = nil
				local opened = open_door(ped, pv.door, pv)
				if (not opened) and CFG.teleport_fallback and pv.inside then
					nat(N.SET_COORDS, ped, pv.inside.x, pv.inside.y, pv.inside.z, false, false, false, 0.0)
					nat(N.SET_ENTITY_HEADING, ped, pv.inside.h)
				end
			end
		end
	end

	local lines = SLOW.lines
	table.clear(lines)
	STATUS.badges = nil
	WP.drill.want, WP.pc.want, WP.box.want = false, false, false
	if shop_line then lines[#lines + 1] = shop_line end
	shop_line = nil
	local v, vi, vd = nearest_vault(x, y, z, CFG.alarm_link_radius)

	local at_pc = v and v.pc and (not S.alarm_off[vi] or (CFG.pc_wipes_cameras and not S.footage_off[vi]))
		and SLOW.cooling(vi) <= 0
		and not SLOW.heist.rung[vi]
		and S.mode == "idle"
		and SLOW.to(v, "pc", x, y, z) <= (v.pc.r or CFG.pc_radius) + (HACK.on and 0.8 or 0)
	SLOW.pc_scene_tick()
	if at_pc and HACK.on then
		HACK.t = HACK.t + (dt or 0) / CFG.pc_seconds
		if HACK.t >= 1 then
			HACK.on, HACK.t, HACK.done = false, 0.0, 1.6
			Sound.hack_stop()
			Sound.success(v.pc.x, v.pc.y, v.pc.z)
			S.alarm_off[vi] = true
			if CFG.pc_wipes_cameras then
				S.footage_off[vi] = true
				Notice.show("security_off")
				if LOGS then log_("recordings: wiped at the security PC, vault " .. vi) end
			end
			save_state()
			if LOGS then log_("alarm disabled at the security PC, vault " .. vi) end
		end
	elseif at_pc and not SLOW.pc_going() then
		local key = CFG.pc_wipes_cameras and "pc_all" or "pc_alarm"
		local off = Prompts.faded(key)
		local pressed = world_prompt("pc", vi, off and { x = v.pc.x, y = v.pc.y, z = v.pc.z, h = v.pc.h, grey = true } or v.pc, 0, v.pc.auto and 1.0 or 0.3, Prompts.get(key), dt or 0)
		if pressed then
			SLOW.pc_start(ped, v)
		elseif not WP.pc.id and not off then
			if (Input.key_name(CFG.key_interact) or Input.pad_down(CFG.pad_interact)) then
				SLOW.pc_start(ped, v)
			else
				lines[#lines + 1] = string.format(CFG.pc_wipes_cameras and TEXT.hint_hack_all or TEXT.hint_hack, Input.btn(CFG.key_interact, CFG.pad_interact))
			end
		end
	elseif HACK.on then
		HACK.on, HACK.t = false, 0.0
		Sound.hack_stop()
		Notice.show("hack_stopped")
	end

	if S.mode == "idle" and not Drilling.going then
		if v and SLOW.to(v, "door", x, y, z) <= (v.auto_door and 2.2 or CFG.door_radius) then
			if S.robbed[vi] then
				lines[#lines + 1] = TEXT.vault_is_open
			elseif SLOW.door_open(ped, vi, v, dt or 0) then
				lines[#lines + 1] = TEXT.vault_already
			elseif is_jason(ped) and not CFG.jason_can_drill then
				lines[#lines + 1] = TEXT.only_lucia
			elseif CFG.kit_required and not KIT.drill then
				lines[#lines + 1] = TEXT.no_drill
			elseif SLOW.cooling(vi) > 0 then
				lines[#lines + 1] = string.format(TEXT.cooldown, math.ceil(SLOW.cooling(vi) / 60))
			elseif CFG.kit_required and KIT.charges < 1 and not (SLOW.paid_vaults and SLOW.paid_vaults[tostring(vi)]) then
				lines[#lines + 1] = TEXT.no_charges
			else
				local pn = CFG.kit_required and KIT.charges or -1
				if pn ~= SLOW.ptext_n then
					SLOW.ptext_n = pn
					SLOW.ptext = if CFG.kit_required then Prompts.get(KIT.charges == 1 and "drill_one" or "drill_many", KIT.charges) else Prompts.get("drill")
				end
				local ptext = SLOW.ptext
				local off = Prompts.faded(not CFG.kit_required and "drill" or KIT.charges == 1 and "drill_one" or "drill_many")
				local ppressed = drill_prompt(vi, off and { x = v.door.x, y = v.door.y, z = v.door.z, h = v.door.h, grey = true } or v.door, ptext, dt or 0)
				if not DRILL_P.id and not off then
					lines[#lines + 1] = string.format(TEXT.hint_drill, Input.btn(CFG.key_drill, CFG.pad_drill))
						.. (CFG.kit_required and string.format("  [%d charge%s]", KIT.charges, KIT.charges == 1 and "" or "s") or "")
				end
				if not off and (ppressed or Input.key_name(CFG.key_drill) or SLOW.pad_val(CFG.pad_drill) > 0.5) then
					if v.auto_door then
						v.door = { x = x, y = y, z = z, h = nat(N.GET_ENTITY_HEADING, ped) or 0.0 }
						v.auto_door = nil
						Vaults.save_vaults()
					end
					wp_drop("drill")
					Drilling.scene(ped, v, function()
						SLOW.paid_vaults = SLOW.paid_vaults or {}
						if S.progress_vault ~= vi then
							if S.progress_vault then
								S.vault_progress[S.progress_vault] = S.progress
							end
							S.progress = S.vault_progress[vi] or 0.0
							S.progress_vault = vi
						end
						if CFG.kit_required and SLOW.fixed("drill_cost") and not SLOW.paid_vaults[tostring(vi)] then
							KIT.charges = math.max(0, KIT.charges - 1)
							SLOW.paid_vaults[tostring(vi)] = true
							SLOW.paid = vi
							Shop.save_kit()
						end
						SLOW.clean_start(vi)
						S.vault = vi
						Drilling.use_drill_fit(v)
						Drilling.mg_reset()
						do
							local ax, ay, az = nat(N.GET_ENTITY_COORDS, ped, true)
							Drilling.anchor = type(ax) == "number" and { x = ax, y = ay, z = az, h = v.door.h } or nil
						end
						if play_drill_anim(ped) then
							Drilling.spawn_drill_prop(ped)
						else
							nat(N.SCENARIO, ped, CFG.weld_scenario, -1, true, 0, v.door.h, false)
						end
						S.mode = "drilling"
						if LOGS then log_(string.format("drilling started at vault %d (anim=%s)", vi, tostring(ANIM_STATE.playing))) end
					end)
				end
			end
		end
	elseif S.mode == "drilling" then
		local cur = VAULTS[S.vault]
		local lh = Drilling.anchor and Drilling.anchor.h or ANIM_STATE.heading
		if CFG.lock_heading and lh and ANIM_STATE.playing then
			local now = nat(N.GET_ENTITY_HEADING, ped)
			if type(now) == "number" then
				local d = math.abs((now - lh + math.pi) % (2 * math.pi) - math.pi)
				if d > 0.05 then
					nat(N.SET_ENTITY_HEADING, ped, lh)
					ANIM_STATE.drift_n = (ANIM_STATE.drift_n or 0) + 1
					if ANIM_STATE.drift_n % 60 == 1 then
						local back = nat(N.GET_ENTITY_HEADING, ped)
						if LOGS then log_(string.format("lucia heading: drifted %d deg, after reset %s", math.floor(math.deg(d) + 0.5),
							type(back) == "number" and string.format("%d deg off", math.floor(math.deg(math.abs((back - lh + math.pi) % (2 * math.pi) - math.pi)) + 0.5)) or "?")) end
					end
				end
			end
		end
		if not cur or SLOW.to(cur, "cancel", x, y, z) > CFG.cancel_radius then
			Drilling.stop_drilling(ped, TEXT.drill_moved)
		elseif (function()
			local clash = SLOW.fixed("key_clash")
			local function hit(k: string): boolean
				return not (clash and string.upper(k) == string.upper(CFG.key_drill)) and Input.key_name(k)
			end
			if hit(CFG.back_key) or hit(CFG.key_stop) then return true end
			for _, k in CFG.stop_keys do
				if hit(k) then return true end
			end
			return Input.pad_just(CFG.pad_stop) and not (clash and CFG.pad_stop == CFG.pad_drill)
		end)() then
			Drilling.stop_drilling(ped, TEXT.drill_stopped_long, true)
		elseif CFG.drill_minigame then
			local mg_line = Drilling.mg_tick(dt or 0)
			if not (UI and CFG.native_gauges) then lines[#lines + 1] = mg_line end
			Sound.listener()
			PROP.fresh = nil
			if MG.jammed_now then
				MG.jammed_now = false
				Sound.stop()
				Sound.once("drill_jam")
			end
			local inside = MG.ina and MG.inb
			local want = inside and "drill_run" or "drill_strain"
			if want == Sound.DRILL.want then
				Sound.DRILL.hold = (Sound.DRILL.hold or 0) + (dt or 0)
			else
				Sound.DRILL.want, Sound.DRILL.hold = want, 0
			end
			if MG.jam > 0 then
				Sound.loop("")
			elseif Sound.DRILL.cur == "" then
				Sound.loop("drill_run")
			elseif Sound.DRILL.hold >= CFG.sound_switch_delay then
				Sound.loop(want)
			else
				Sound.loop(Sound.DRILL.cur)
			end
			Drilling.shake_drill(MG.jam <= 0)
			if S.progress >= 0.05 and not S.alarm_off[S.vault] and not SLOW.heist.rung[S.vault] and not SLOW.heist.timers[S.vault] then
				SLOW.heist.timers[S.vault] = 0.0
				Notice.show("vault_alarm")
			end
			if S.progress >= 1.0 then Drilling.open_vault(ped, S.vault) end
		elseif (Input.key_name(CFG.key_drill) or Input.pad_down(CFG.pad_drill)) then
			S.progress = math.min(1.0, S.progress + (dt or 0) / CFG.drill_seconds)
			SLOW.hold_paused, SLOW.hold_t = false, 0.3
			Sound.listener()
			Sound.loop("drill_run")
			PROP.fresh = nil
			Drilling.shake_drill(true)
			if ANIM_STATE.playing then
				ANIM_STATE.check = (ANIM_STATE.check or 0) + (dt or 0)
				if ANIM_STATE.check >= 1.0 then
					ANIM_STATE.check = 0
					local dh, ch = j32(DRILL_DICT), j32(ANIM_STATE.clip)
					if nat(N.IS_PLAYING_ANIM, ped, dh, ch, 3) ~= true then
						nat(N.PLAY_SCRIPTED_ANIM, ped, anim_params(dh, ch, { name = "loop", dur = -1, flags = 1 }))
						if LOGS then log_("drill anim: restarted " .. ANIM_STATE.clip) end
					end
				end
			end
			if S.progress >= 0.05 and not S.alarm_off[S.vault] and not SLOW.heist.rung[S.vault] and not SLOW.heist.timers[S.vault] then
				SLOW.heist.timers[S.vault] = 0.0
				Notice.show("vault_alarm")
			end
			if S.progress >= 1.0 then Drilling.open_vault(ped, S.vault) end
		else
			SLOW.hold_paused, SLOW.hold_t = true, 0.3
			Sound.stop()
			Drilling.shake_drill(false)
		end
	end

	local bv, bvi, bd = nearest_vault(x, y, z, CFG.leave_radius + 100)
	local hold_now = false
	do

		local want
		if NPC.witness_tick(ped, dt or 0) or next(SLOW.heist.fires) ~= nil then
			want = false
		elseif bv and SLOW.in_bank(bv, x, y, z) then
			want = S.alarm_off[bvi] == true
		else
			want = next(SLOW.heist.timers) ~= nil
		end
		GUARD.t = GUARD.t + (dt or 0)
		if want and (not GUARD.on or GUARD.t >= 2.0) then
			if not GUARD.on then if LOGS then log_("bank alarm: the game's own alarm is held back (alarm cut, countdown running)") end end
			GUARD.on, GUARD.t, GUARD.n = true, 0.0, GUARD.n + 1
			pcall(vise.storage.set, "alarm_guard", GUARD.n)
		elseif not want and GUARD.on then
			GUARD.on = false
			pcall(vise.storage.set, "alarm_guard", 0)
			if LOGS then log_("bank alarm: the game's own alarm can ring again") end
		end
	end
	if S.reported then
		S.reported_t += (dt or 0)

		if S.reported_t > 5.0 and nat(N.GET_WANTED, ped) == 0 and nat(N.WITNESSES, ped) ~= true then
			S.reported = false
		end
	elseif bv and SLOW.to(bv, "leave", x, y, z) <= CFG.leave_radius and (S.alarm_off[bvi] or S.robbed[bvi]) and nat(N.WITNESSES, ped) == true then
		S.reported, S.reported_t = true, 0.0
		SLOW.absolve_wait, SLOW.clean_left = false, 0
		if GUARD.hold then
			GUARD.hold = false
			nat(N.SET_MAX_WANTED, GUARD.max)
		end
		if LOGS then log_("witness report: protection off, the game decides the wanted level") end
	end

	S.calm = nat(N.GET_WANTED, ped) == 0 and (S.calm or 0) + (dt or 0) or 0.0
	if bv and SLOW.in_bank(bv, x, y, z) then
		if bv.server and not S.footage_off[bvi] and SCAN_ACC + (dt or 0) >= 0.5 then
			local ent = S.server_ent[bvi]
			if not bv.server.auto and not S.server_looked[bvi] and not (ent and vise.native.handle_valid(ent)) then
				S.server_looked[bvi] = true
				ent = Vaults.find_server(ped, bv)
				S.server_ent[bvi] = ent
			end
			if ent and nat(N.DAMAGED_BY_PED, ent) == true then
				S.footage_off[bvi] = true
				save_state()
				Notice.show("recordings_gone")
				if LOGS then log_("recordings: server entity damaged") end
			end
		end
		if not S.footage_off[bvi] and nat(N.SHOOTING, ped) == true then
			local m, hp = Vaults.aim_ray(ped)
			local ms = type(m) == "string" and ("0x" .. string.upper(string.sub(m, 3))) or nil
			local is_rack = false
			for _, k in ipairs(RACK_KEYS) do if ms == k then is_rack = true end end
			local sv = bv.server
			if not is_rack and hp and sv and sv.hit and not sv.auto
				and dist(hp.x, hp.y, hp.z, sv.hit.x, sv.hit.y, sv.hit.z) <= 1.0 then is_rack = true end
			if (S.shot_log_t or 0) <= 0 then
				S.shot_log_t = 1.0
				if LOGS then log_(string.format("shot in bank: hit model %s at (%s)", tostring(ms),
					hp and string.format("%.1f, %.1f, %.1f", hp.x, hp.y, hp.z) or "-")) end
			end
			if is_rack then
				S.footage_off[bvi] = true
				save_state()
				Notice.show("recordings_gone")
				if LOGS then log_("recordings: shot the server rack (" .. tostring(ms) .. ")") end
			end
		end
		S.shot_log_t = (S.shot_log_t or 0) - (dt or 0)
		local w = nat(N.GET_WANTED, ped)
		local wit = nat(N.WITNESSES, ped) == true
		if type(w) == "number" and (w ~= S.last_wanted or wit ~= S.last_wit) then
			if LOGS then log_(string.format("bank: wanted %s -> %d, witnesses active=%s, score=%s, alarm %s",
				tostring(S.last_wanted), w, tostring(wit), tostring(nat(N.WANTED_SCORE, ped)),
				S.alarm_off[bvi] and "cut" or "armed")) end
			S.last_wanted, S.last_wit = w, wit
		end
		if S.alarm_off[bvi] and not wit and not S.reported and SLOW.in_box(bv, x, y, z) and CFG.hold_wanted
			and w == 0 and (GUARD.hold or S.calm >= 3.0) then
			if not GUARD.hold then
				local m = nat(N.GET_MAX_WANTED)
				GUARD.max = (type(m) == "number" and m > 0) and m or 5
				GUARD.hold = true
				if LOGS then log_(string.format("bank: wanted cap held at 0 (was %d)", GUARD.max)) end
			end
			nat(N.SET_MAX_WANTED, 0)
			if not SLOW.cap_flag then
				SLOW.cap_flag = true
				pcall(vise.storage.set, "cap_held", true)
			end
			hold_now = true
		end
		if in_bank_interior(bvi, bv, x, y, z) then
			if S.alarm_off[bvi] and not S.reported then S.job = bvi end
			if CFG.status_badges and UI then
				SLOW.badges.alarm = not S.alarm_off[bvi]
				SLOW.badges.cctv = (not S.alarm_off[bvi]) and (not S.footage_off[bvi]) and bv.server ~= nil
				SLOW.badges.drill = CFG.kit_required and (KIT.drill and KIT.charges or -1) or nil
				STATUS.badges = SLOW.badges
			elseif CFG.status_rows then
				lines[#lines + 1] = { "Alarm", S.alarm_off[bvi] and "Cut" or "Armed", not S.alarm_off[bvi] }
				lines[#lines + 1] = { TEXT.row_cctv, S.footage_off[bvi] and TEXT.row_wiped or (bv.server and TEXT.row_recording or TEXT.row_unmapped),
					not S.footage_off[bvi] }
				if CFG.kit_required then
					lines[#lines + 1] = KIT.drill and { TEXT.row_charges, tostring(KIT.charges), KIT.charges < 1 }
						or { "Drill", "None", true }
				end
			end
		end
	end
	SLOW.t += (dt or 0)
	local slow = SLOW.t >= 0.25
	if slow then
		SLOW.t = 0.0
		if #OPENED > 0 then SLOW.shut_far(x, y, z) end
		if bvi and SLOW.shut[bvi] and bd and bd < 40 then SLOW.shut_near(bvi, bd) end
	end
	for pass = 1, slow and 2 or 0 do
		local tbl = pass == 1 and S.alarm_off or S.footage_off
		for i, on in pairs(tbl) do
			local fv = VAULTS[i]
			if on and fv and dist(x, y, z, fv.door.x, fv.door.y, fv.door.z) > CFG.leave_radius * 2 then
				tbl[i] = nil
				save_state()
			end
		end
	end
	for i, done in pairs(slow and S.robbed or EMPTY_LINES) do
		local rv = VAULTS[i]
		if done and rv and SLOW.to(rv, "leave", x, y, z) > CFG.leave_radius then
			S.robbed[i] = nil
			SLOW.clean_out(i)
			if not S.reported and not S.job_wanted then
				SLOW.absolve_wait = true
				if S.footage_off[i] then SLOW.close_bank(i) end
			end
		end
	end

	if next(SLOW.close) then SLOW.close_tick(dt or 0) end
	SLOW.clean_tick(ped, dt or 0)
	if SLOW.absolve_wait and slow then SLOW.absolve_tick(ped) end
	if (SLOW.clean_left or 0) > 0 then SLOW.clean_again(ped, dt or 0) end

	SCAN_ACC = SCAN_ACC + (dt or 0)
	if SCAN_ACC >= 0.5 then
		SCAN_ACC = 0.0
	end

	if GUARD.hold and not hold_now then
		GUARD.hold = false
		nat(N.SET_MAX_WANTED, GUARD.max)
		if LOGS then log_(string.format("bank: wanted cap back to %d", GUARD.max)) end
	end

	local jv = S.job and VAULTS[S.job]
	if slow and jv then
		if S.reported or nat(N.GET_WANTED, ped) ~= 0 then
			S.job = nil
		elseif S.calm >= 3.0 and nat(N.WITNESSES, ped) ~= true and not in_bank_interior(S.job, jv, x, y, z) then
			S.job = nil
			SLOW.clean_crimes(ped, "left the bank unseen")
			SLOW.clean_left = 15
		end
	end
	do
		local T = SLOW.heist
		local got = nat(N.GET_WANTED, ped)
		local w = type(got) == "number" and got or 0
		local step = dt or 0

		if w > 0 then S.job_wanted = true; SLOW.absolve_wait, SLOW.clean_left, S.job = false, 0, nil end

		if ESP and CFG.redzone_esp == true then ESP.circles() end

		for i in pairs(T.seen) do
			if not S.alarm_off[i] and not T.rung[i] and not T.timers[i] then T.seen[i] = nil end
		end
		for i in pairs(T.rung) do
			local v = VAULTS[i]
			if w == 0 and (not v or SLOW.to(v, "leave", x, y, z) > CFG.leave_radius * 2) then
				T.rung[i], T.seen[i] = nil, nil
				if T.focus == i then T.focus = nil end
			elseif S.alarm_off[i] then
				S.alarm_off[i] = nil
			end
		end

		if CFG.heist_seconds > 0 and (SLOW.fixed("multi_timer") or next(T.timers) == nil) and bv
			and S.alarm_off[bvi] and not T.seen[bvi] and not T.rung[bvi] and not T.timers[bvi] and SLOW.in_bank(bv, x, y, z) then
			T.timers[bvi], T.focus, T.seen[bvi] = CFG.heist_seconds, bvi, true
		end

		local function ring(i: number, quiet: boolean?, from_zone: boolean?)
			SLOW.trip_vault_alarm(i, ped, x, y, z, quiet, from_zone)
		end

		local inside = bv ~= nil and SLOW.in_bank(bv, x, y, z)

		if inside and w > 0 and not T.rung[bvi] and S.alarm_off[bvi] and not T.timers[bvi] then
			ring(bvi)
		end
		for i, left in pairs(T.timers) do
			local v = VAULTS[i]
			if not v or (not SLOW.fixed("outrun") and SLOW.to(v, "leave", x, y, z) > CFG.leave_radius) then
				T.timers[i], T.seen[i], S.alarm_off[i] = nil, nil, nil
				if T.focus == i then T.focus = nil end
			elseif left - step > 0 then
				T.timers[i] = left - step
			else
				T.timers[i] = nil
				local outside = not SLOW.in_bank(v, x, y, z)

				SLOW.zone_make(i)
				SLOW.first_told(i, x, y)
				local Z = T.zones[i]
				if Z then
					if LOGS then log_(string.format("timer expiry: red-zone state active for bank %d at (%.1f, %.1f), radius %.1f m",
						i, Z.x, Z.y, Z.r)) end

					local within_zone = not outside or math.sqrt((x - Z.x) ^ 2 + (y - Z.y) ^ 2) <= Z.r
					Z.caught = within_zone
					Z.triggered = within_zone
					Z.armed = not within_zone
					if not within_zone then
						SLOW.getaway_start(i)
					end
					if within_zone then

						local alarm_wanted = math.max(w, CFG.wanted_on_alarm or 4)
						if alarm_wanted > w then
							if GUARD.hold then
								GUARD.hold = false
								nat(N.SET_MAX_WANTED, (type(GUARD.max) == "number" and GUARD.max > 0) and GUARD.max or 5)
								if LOGS then log_("bank alarm: released zero-star wanted cap for vault response") end
							end
							nat(N.SET_MAX_WANTED, math.max(5, alarm_wanted))
							nat(N.SET_WANTED, ped, alarm_wanted)
							local applied = tonumber(nat(N.GET_WANTED, ped)) or 0
							if LOGS then log_(string.format("bank alarm: timer expired inside red zone; requested %d wanted stars, game applied %d", alarm_wanted, applied)) end
						end
					end
				else
					if LOGS then log_(string.format("timer expiry: red-zone creation failed for bank %d (red_zone_seconds=%s)",
						i, tostring(CFG.red_zone_seconds))) end
				end
				ring(i)
				if LOGS then log_(string.format("[ZED_BankHeist] heist timer expired: bank=%d location=%s red_zone=%s alarm=triggered",
					i, outside and "outside" or "inside", tostring(T.zones[i] ~= nil))) end
				if w == 0 and outside and nat(SLOW.N_IN_VEHICLE, ped, false) == true then
					T.veil = 30.0
				end
			end
		end

		local near, near_d = nil, math.huge
		for i in pairs(T.timers) do
			local d = SLOW.to(VAULTS[i], "leave", x, y, z)
			if d < near_d then near, near_d = i, d end
		end
		T.vi = near
		if near then T.left = T.timers[near] end
		SLOW.timer_near = near_d <= CFG.timer_show_radius

		local timer_inside = near ~= nil and VAULTS[near] ~= nil and SLOW.in_bank(VAULTS[near], x, y, z)
		if near and SLOW.timer_near and timer_inside and T.left <= (CFG.timer_sound_at or 10.0) then
			Sound.timer(near, x, y, z)
		elseif Sound.TIMER.vi ~= 99 and (not near or not SLOW.timer_near or not timer_inside) and Sound.TIMER.played and SLOW.fixed("timer_sound") then
			Sound.timer_stop()
		end

		local perf_phase = ZED_Bank_perf_clock()
		NPC.evac_tick(step)
		ZED_Bank_perf_report("civilian evacuation", perf_phase)
		perf_phase = ZED_Bank_perf_clock()
		NPC.guards_tick(ped, x, y, z, w, step)
		ZED_Bank_perf_report("hostile bank guards", perf_phase)

		perf_phase = ZED_Bank_perf_clock()
		for i, R in pairs(T.responses) do
			R.left -= step
			if R.left <= 0 or T.zones[i] then
				SLOW.response_retire(i)
			elseif CFG.zone_patrol_enabled then

				DeathSquad.update(R, ped, step)
			end
		end
		ZED_Bank_perf_report("response dispatch", perf_phase)
		if SLOW.getaway_tick(ped, x, y, step) then hold_now = true end
		perf_phase = ZED_Bank_perf_clock()
		for zi, Z in pairs(T.zones) do
			if zi == 99 then SLOW.big_stars(Z, x, y, w, step) end
			if Z.retreating then
				if DeathSquad.leaving(Z, ped, step) then
					if LOGS then log_("[ZED_BankHeist] all responding units cleared beyond despawn distance; final cleanup bank=" .. tostring(zi)) end
					SLOW.zone_clear(zi)
				end
			else
				Z.left -= step
				if Z.big_one then SLOW.zone_big_tick(Z, x, y, w, step) end
				SLOW.zone_appear_blink(Z, step)
				SLOW.zone_blink(Z, step)
				if Z.left <= 0 then
					SLOW.zone_retire(zi)
				else

				if CFG.zone_patrol_enabled then
					DeathSquad.update(Z, ped, step)

					Z.patrol_t = (Z.patrol_t or 0) + step
					if Z.patrol_t >= (CFG.zone_patrol_refresh or 6.0) then
						Z.patrol_t = 0.0
						local zv = VAULTS[Z.i]
						if zv and zv.door and not Z.site_alarm_triggered then
							local site = nat(N.NEAREST_SITE, zv.door.x, zv.door.y, zv.door.z, 60.0, false, false)
							if type(site) == "number" and site ~= 0 then
								nat(SLOW.N_TRIGGER_ALARM, site)

								if LOGS then log_("[ZED_BankHeist] native bank alarm activated; wanted response deferred until red-zone entry") end
								Z.site_alarm_triggered = true
							end
						end
					end
				end

				local within = math.sqrt((x - Z.x) ^ 2 + (y - Z.y) ^ 2) <= Z.r
				if not within then
					Z.armed = true
				elseif Z.armed then
					Z.armed = false

					if not Z.quiet and (not Z.triggered or w < CFG.wanted_on_alarm) then
						Z.triggered = true
						if w < CFG.wanted_on_alarm then nat(N.SET_WANTED, ped, CFG.wanted_on_alarm) end
						if LOGS then log_(string.format("red zone: she walked in at bank %s, %d stars", tostring(Z.i), math.max(w, CFG.wanted_on_alarm))) end
						if VAULTS[Z.i] then ring(Z.i, not SLOW.in_bank(VAULTS[Z.i], x, y, z), true) end
					end
					SLOW.zone_entered(Z.i)
				end
			end
			end
		end
		ZED_Bank_perf_report("red-zone dispatch and blink", perf_phase)

		local fv = T.focus and VAULTS[T.focus]
		for i, wait in pairs(T.fires) do
			local v = VAULTS[i]
			if wait - step > 0 then
				T.fires[i] = wait - step
			else
				local site = v and nat(N.NEAREST_SITE, v.door.x, v.door.y, v.door.z, 60.0, false, false)
				if type(site) == "number" and site ~= 0 then
					T.fires[i] = nil
					nat(SLOW.N_TRIGGER_ALARM, site)

						if LOGS then log_(string.format("bank alarm: triggered site 0x%08X; wanted response deferred until red-zone entry", site)) end
				else
					if LOGS then log_(string.format("bank alarm: native site lookup failed for bank %d (result=%s); retrying",
						i, tostring(site))) end
					T.fires[i] = 0.5
				end
			end
		end
		T.w = w
		T.veil = math.max(0, T.veil - step)
		if fv and T.t >= 0.5 then
			T.t = 0.0
			if T.veil > 0 and w == 0 then nat(SLOW.N_FORGET, ped, 0, string.rep("\0", 16)) end
		end
	end

	local perf_phase = ZED_Bank_perf_clock()
	DeathSquad.frame(dt)
	if ESP then ESP.frame(dt) end
	ZED_Bank_perf_report("responding-unit cleanup and ESP sync", perf_phase)
	if LOGS then Core.Logs.audit_tick(dt) end
	SLOW.at = { x = x, y = y, z = z }

	if SLOW.cap_flag == nil then
		local okc, c = pcall(vise.storage.get, "cap_held")
		SLOW.cap_flag = okc and c == true
	end
	if SLOW.cap_flag and not hold_now and slow and (tonumber(nat(N.GET_MAX_WANTED)) or 0) > 0 then
		SLOW.cap_flag = false
		pcall(vise.storage.set, "cap_held", false)
	end
	if slow and bv and not hold_now and (SLOW.cap_flag or not SLOW.fixed("wanted_cap")) and nat(N.GET_MAX_WANTED) == 0 then
		nat(N.SET_MAX_WANTED, 5)
		if LOGS then log_("bank: wanted cap was stuck at 0 - set back to 5") end
	end
	S.hud_lines = lines
	STATUS.lines = lines
	CustomPrompt.sweep()
	ZED_Bank_perf_report("main tick total", main_perf_started)
end)

Vaults.load_vaults()
if ESP then SLOW.xyz_load() end
State.load_state()
pcall(vise.storage.set, "alarm_guard", 0)
Shop.load_kit()
Drilling.load_drill_fit()
vise.on_unload(function(reason)
	pcall(DeathSquad.icons_clear)
	if BIG and BIG.ready then pcall(BIG.unload) end
	pcall(vise.storage.set, "alarm_guard", 0)
	pcall(Sound.stop)
	pcall(Sound.timer_stop)
	Sound.alarm_stop()
	Sound.hack_stop()
	pcall(Sound.puzzle, false, 0)
	if vise.native.available() then pcall(SLOW.getaway_end, "script unloaded") end
	pcall(Drilling.scene_end)
	if SLOW.pc_scene then pcall(function() SLOW.pc_scene:stop() end) end
	if vise.native.available() then pcall(SLOW.gait_free) pcall(SLOW.pace_end, SLOW.watch_ped) end
	SLOW.zone_clear()
	if GUARD.hold and vise.native.available() then
		pcall(vise.native.call, N.SET_MAX_WANTED[1], N.SET_MAX_WANTED[2], GUARD.max)
	end
	if vise.native.available() then
		for i = 1, #OPENED do
			local r = OPENED[i]
			if r.hidden or r.hold then
				Props.solid(r.ent, true, true)
				Props.show(r.ent, true)
			end
		end
	end
	if PROP.ent and vise.native.available() then
		pcall(SLOW.kill, PROP.ent)
	end
	if vise.native.available() then
		local busy = HAND.ent ~= nil
		for _, h in ipairs({ COUNTER.ent, HAND.ent }) do
			pcall(SLOW.kill, h)
		end
		pcall(SLOW.kill_all)
		local ped = busy and player() or nil
		if ped then pcall(vise.native.call, N.CLEAR_TASKS[1], N.CLEAR_TASKS[2], ped, false, false) end
	end
	if S.mode == "drilling" and vise.native.available() then
		local ped = player()
		if ped then pcall(vise.native.call, N.CLEAR_TASKS[1], N.CLEAR_TASKS[2], ped, false, false) end
	end
end)

State.watch()

vise.log(string.format("[ZED_BankHeist] ZED_BankHeist v%s loaded (%s build). %d vault(s). ZED_Debug.luau: %s, ZED_Logs.luau: %s", MOD_VERSION, RELEASE and "public" or "dev", #VAULTS,
	ESP and "there, testing times" or "not there", LOGS and "there" or "not there"))
