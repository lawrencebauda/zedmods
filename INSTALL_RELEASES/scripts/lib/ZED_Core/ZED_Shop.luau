--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]]
local Core = require("ZED_Core/ZED_Core")

local Notice = require("ZED_Core/ZED_Notice")
local Props = require("ZED_Core/ZED_Props")
local Input = require("ZED_Core/ZED_Input")
local Hud = require("ZED_Core/ZED_Hud")
local Animation = require("ZED_Core/ZED_Animation")
local Drill = require("ZED_Core/ZED_RuntimeDrills")()
local CFG, N, nat = Core.CFG, Core.N, Core.nat
local SLOW = Core.SLOW
local DRILL_PROP_KEY = Core.DRILL_PROP_KEY
local UI, TEXT, ACQ, toast, notice = Hud.UI, Hud.TEXT, Hud.ACQ, Hud.toast, Hud.notice
local j32, anim_params, ANIM_STATE = Drill.j32, Drill.anim_params, Drill.ANIM_STATE
local Shop = {} :: any

local KIT = { drill = false, charges = 0, texted = false, trunk_said = false }
local KIT_T = 0.0
Shop.SHOP = nil
local WALLET = 0x96F2DE61

function Shop.save_kit(): ()
	pcall(vise.storage.set, "kit", KIT)

	pcall(vise.storage.set, "paid_vaults", {})
	if Shop.SHOP then pcall(vise.storage.set, "shop", Shop.SHOP) end
end

local function load_kit(): ()
	local ok, k = pcall(vise.storage.get, "kit")
	if ok and type(k) == "table" then
		KIT.drill = k.drill == true
		KIT.charges = tonumber(k.charges) or 0
		KIT.texted = k.texted == true
		KIT.trunk_said = k.trunk_said == true
	end
	local ok2, sh = pcall(vise.storage.get, "shop")
	if ok2 and type(sh) == "table" and type(sh.x) == "number" then Shop.SHOP = sh end
	if Shop.SHOP == nil or Shop.SHOP.sign then Shop.SHOP = { x = -1220.53, y = 84.14, z = 1.06 } end
end

local YAS = { take = nil :: any, buy = nil :: any, talk = nil :: any, list = nil :: any, pick = false, at_counter = false,
	packs = nil :: any }

local function money(n: number): string
	local s = tostring(math.floor(n))
	local out = s:reverse():gsub("(%d%d%d)", "%1,"):reverse()
	if out:sub(1, 1) == "," then out = out:sub(2) end
	return "$" .. out
end

function YAS.take_back(): boolean
	if not KIT.drill then return false end
	KIT.drill = false
	KIT.charges = math.max(0, KIT.charges - CFG.kit_gift_charges)
	KIT.texted = true
	Shop.save_kit()
	return true
end

local function yas_give(): ()
	if KIT.drill then return end
	KIT.drill = true
	KIT.charges = KIT.charges + CFG.kit_gift_charges
	KIT.texted = true
	Shop.save_kit()
	if YAS.at_counter then
		YAS.pick = true
		return
	end

	Hud.item(TEXT.drill_added, true)
	Notice.show("drill_taken")
end

local function verified_bank_refund(amount: number, before_balance: number?): boolean
	if amount <= 0 then return true end
	local ok_b, bal_before = pcall(vise.native.call, "VISE::_GET_BANK_BALANCE", "u32->i64", 0)
	local start_bal = before_balance or ((ok_b and tonumber(bal_before)) or -1)
	for attempt = 1, 2 do
		pcall(vise.native.call, "VISE::_BANK_CREDIT", "i64->i64", amount)
		local ok_a, bal_after = pcall(vise.native.call, "VISE::_GET_BANK_BALANCE", "u32->i64", 0)
		local after_bal = ok_a and tonumber(bal_after) or -1
		if start_bal >= 0 and after_bal >= start_bal + amount then
			return true
		end
		
	end
	return false
end

function YAS.pay(price: number): string
	local cash = nat(N.ADD_CASH, WALLET, 0)
	if type(cash) ~= "number" or cash < 0 then return "unread" end
	local from_cash = math.min(cash, price)
	local from_bank = price - from_cash
	if from_bank > 0 then
		local okb, bank = pcall(vise.native.call, "VISE::_GET_BANK_BALANCE", "u32->i64", 0)
		bank = okb and tonumber(bank) or -1
		if bank < 0 then
			
			return if CFG.fix.enabled and CFG.fix.bank_message then "bank_unread" else "poor"
		end
		if bank < from_bank then return "poor" end
		local okd, paid = pcall(vise.native.call, "VISE::_BANK_DEBIT", "i64->i64", from_bank)
		if not okd or tonumber(paid) ~= from_bank then
			

			local got = okd and tonumber(paid) or 0
			local oka, after = pcall(vise.native.call, "VISE::_GET_BANK_BALANCE", "u32->i64", 0)
			if oka and tonumber(after) then got = bank - tonumber(after) end
			if got > 0 and CFG.fix.enabled and CFG.fix.refund then
				verified_bank_refund(got, oka and tonumber(after) or nil)
			end
			return "failed"
		end
	end
	if from_cash > 0 then
		local after = nat(N.ADD_CASH, WALLET, -from_cash)
		if type(after) ~= "number" or after < 0 then

			if from_bank > 0 then verified_bank_refund(from_bank, nil) end
			return "failed"
		end
	end
	return "ok"
end

local function sells_breach(): boolean
	local C = SLOW.charge_shop
	return C ~= nil and C.sells() == true
end

local function yas_buy(i: number): ()
	local pack = CFG.charge_packs[i]
	local breach = i == 0 and sells_breach()
	if breach then pack = { 1, math.max(0, math.floor(tonumber(CFG.breach_price) or 20000)) } end
	if not pack then return end
	local n, price = pack[1], pack[2]
	local result = YAS.pay(price)
	if result == "bank_unread" then
		Notice.show("no_balance")
	elseif result == "unread" then
		Notice.show("no_cash_read")
	elseif result == "poor" then
		Hud.no_funds(money(price))
	elseif result == "ok" and breach then
		SLOW.charge_shop.order()
		
		if price > 0 then Hud.paid() end
	elseif result == "ok" then
		KIT.charges = KIT.charges + n
		Shop.save_kit()
		
		Hud.item(string.format("+%d %s", n, if n == 1 then TEXT.item_charge else TEXT.item_charges), price > 0)
	else
		Notice.show("purchase_failed")
	end
end

local function yas_shop_close(): ()
	if YAS.packs then
		for _, h in ipairs(YAS.packs) do pcall(function() h:hide() end) end
	end
	YAS.list = nil
end

local function yas_open_list(): ()
	if not UI or YAS.list then return end
	local ok, err = pcall(function()
		local breach = sells_breach()
		if YAS.packs and YAS.breach_row ~= breach then YAS.packs = nil end

		local with_pad = Input.device() == "pad"
		if YAS.packs and YAS.packs_pad ~= with_pad then YAS.packs = nil end
		if not YAS.packs then
			YAS.breach_row, YAS.packs_pad = breach, with_pad
			local keys, pads = { "1", "2", "3" }, { "A", "X", "Y" }
			local n = math.min(3, #CFG.charge_packs)
			YAS.packs = {}
			for i = 1, n do
				local act = "ZED_Bank_pack" .. i
				UI.input.bind(act, { keys[i] }, with_pad and { pads[i] } or {}, keys[i], pads[i])
				if i == 1 then UI.input.bind("ZED_Bank_leave", { "BACKSPACE" }, with_pad and { "B" } or {}, "BKSP", "B") end
				local pk = CFG.charge_packs[i]
				YAS.packs[i] = UI.hold(act, string.format("%d Drill Charges   %s", pk[1], money(pk[2])), {
					time = 0.5, block = true, cap_top = -2000,
					on_done = function()

						yas_buy(i)
						YAS.have = KIT.charges
					end,
				})
			end
			if breach then
				UI.input.bind("ZED_Bank_pack_breach", { tostring(n + 1) }, with_pad and { "RB" } or {}, tostring(n + 1), "RB")
				YAS.packs[n + 1] = UI.hold("ZED_Bank_pack_breach", "Breaching Charge   " .. money(tonumber(CFG.breach_price) or 20000), {
					time = 0.5, block = true, cap_top = -2000,
					on_done = function()
						yas_shop_close()
						yas_buy(0)
					end,
				})
			end
			YAS.packs[#YAS.packs + 1] = UI.hold("ZED_Bank_leave", "Leave", { time = 0.3, block = true, cap_top = -2000, on_done = yas_shop_close })
		end
		for _, h in ipairs(YAS.packs) do
			h:show()
			h.progress, h.armed = 0, false
		end
	end)
	if not ok then
		
		Notice.show("list_failed")
		return
	end
	YAS.list, YAS.have, YAS.away, YAS.closest = "packs", KIT.charges, false, nil
end

local function yas_tick(near: boolean, at_spot: boolean, buy_hold: boolean): ()
	if not UI then return end
	pcall(function()
		local up = (UI.look.hints.cap_top or 991) - 220
		YAS.take = YAS.take or UI.hold("extra", TEXT.btn_take_kit, { time = 1.0, on_done = yas_give, cap_top = up })
		YAS.buy = YAS.buy or UI.hold("extra", TEXT.btn_buy, { time = 0.6, on_done = yas_open_list, cap_top = up })
		local want_take = near and at_spot and KIT.texted and not KIT.drill
		local want_buy = near and buy_hold and KIT.drill and YAS.list == nil and not YAS.pick and ACQ.t <= 0
		if want_take then YAS.take:show() else YAS.take:hide() end
		if want_buy then YAS.buy:show() else YAS.buy:hide() end
		if YAS.list == "packs" then

			YAS.closest = math.min(YAS.closest or 99.0, YAS.metres or 0.0)
			if not near or (YAS.metres or 0.0) - YAS.closest > math.max(0.3, tonumber(CFG.shop_walk_away) or 1.0) then yas_shop_close() end
		end

		if YAS.list == "packs" and YAS.packs and YAS.away ~= (YAS.looks == true) then
			YAS.away = not YAS.away
			for _, h in ipairs(YAS.packs) do
				if YAS.away then h:hide() else h:show() end
				h.progress, h.armed = 0, false
			end
		end
	end)
end

do
	local HELD_BACK = {}
	for name in string.gmatch([[
		PHONE OPEN_PHONE PHONE_CAMERA PHONE_UP PHONE_DOWN PHONE_LEFT PHONE_RIGHT PHONE_SELECT PHONE_CANCEL PHONE_OPTION PHONE_EXTRA_OPTION
		CELLPHONE_UP CELLPHONE_DOWN CELLPHONE_LEFT CELLPHONE_RIGHT CELLPHONE_SELECT CELLPHONE_CANCEL CELLPHONE_OPTION CELLPHONE_EXTRA_OPTION
		DPAD_UP DPAD_DOWN DPAD_LEFT DPAD_RIGHT SCRIPT_PAD_UP SCRIPT_PAD_DOWN SCRIPT_PAD_LEFT SCRIPT_PAD_RIGHT
		HUD_SPECIAL SPECIAL_ABILITY REVEAL_HUD SELECT_RADAR_MODE SHOW_SWITCH_CHARACTER CHARACTER_WHEEL TOGGLE_HOLSTER INTERACT_LOCKON
		JUMP SPRINT DUCK DIVE COVER ENTER ATTACK ATTACK2 RELOAD MELEE_ATTACK MELEE_ATTACK_LIGHT MELEE_ATTACK_HEAVY MELEE_ATTACK_ALTERNATE MELEE_BLOCK
		CONTEXT CONTEXT_SECONDARY CONTEXT_A CONTEXT_B CONTEXT_X CONTEXT_Y LOOK_BEHIND NEXT_CAMERA
		OPEN_WHEEL_MENU SELECT_WEAPON WEAPON_WHEEL_UD WEAPON_WHEEL_LR WEAPON_WHEEL_NEXT WEAPON_WHEEL_PREV SELECT_NEXT_WEAPON SELECT_PREV_WEAPON DRAW_WEAPON
	]], "%S+") do HELD_BACK[#HELD_BACK + 1] = j32("INPUT_" .. name) end
	local KEYS, PADS = { "1", "2", "3", "4", "BACKSPACE" }, { "A", "B", "X", "Y", "RB" }
	local after = 0.0
	local on = false
	local function still_down(): boolean
		for _, key in ipairs(KEYS) do if Input.key_name(key) then return true end end
		if Input.device() == "pad" then
			for _, button in ipairs(PADS) do if Input.pad_down(button) then return true end end
		end
		return false
	end
	Core.each_frame(function(dt: number)
		local open = YAS.list ~= nil and not YAS.away
		if open then
			
			on, after = CFG.shop_keys_only ~= false, 0.0
		elseif on then
			after = still_down() and after or after + dt
			if after > 0.25 then
				on = false
				
			end
		end
		if not on then return end
		for _, control in ipairs(HELD_BACK) do
			for group = 0, 2, 2 do pcall(vise.native.call, "0xF863094301664992", "i32,u32,b->", group, control, true) end
		end
	end)
end

local PHONE_CANDIDATES = { 0x7F8BA80D, 0x86F5101F, 0x03731E31, 0x810F3C3C }

local function phone_words(hash: number): boolean
	local ok, shown = pcall(vise.native.call, "VISE::_SET_TEXT_LABEL", "u32,str->b", hash, CFG.yasmani_words)
	return ok and shown == true
end

local function phone_text(): boolean
	if not CFG.phone_text then return false end
	local okp, had = pcall(vise.storage.get, "phone_msg")
	if okp and type(had) == "number" then
		
		return true
	end
	for _, hash in ipairs(PHONE_CANDIDATES) do
		local labelled = phone_words(hash)
		if not labelled then
			
			return false
		end
		local ok, added = pcall(vise.native.call, "VISE::_ADD_TEXT_MESSAGE", "u32->b", hash)
		
		if not ok then
			
			if labelled then pcall(vise.native.call, "VISE::_CLEAR_TEXT_LABEL", "u32->b", hash) end
			return false
		end
		if added == true then
			pcall(vise.storage.set, "phone_msg", hash)
			return true
		end
		if labelled then pcall(vise.native.call, "VISE::_CLEAR_TEXT_LABEL", "u32->b", hash) end
	end
	return false
end

local PHONE_LABEL_DONE = false
local function phone_relabel(): ()
	if PHONE_LABEL_DONE then return end
	PHONE_LABEL_DONE = true
	if not CFG.phone_text then return end
	local ok, h = pcall(vise.storage.get, "phone_msg")
	if ok and type(h) == "number" then
		local again = phone_words(h)
		
	end
end

local D_HD2 = "ambient@iteminteraction@inspection@misc@harddrive@righthand@female@2h"
N.ANIM_TIME = { "0x61D7758C9D8ADFC7", "h,u32,u32->f32" }
local function anim_once(ped, dict: string, clip: string, at: number?, fn: (() -> ())?, cut: boolean?, blend: number?): (boolean, number)
	local dh, ch = j32(dict), j32(clip)
	nat(N.REQ_ANIM_DICT, dh)
	for _ = 1, 120 do
		if nat(N.ANIM_DICT_LOADED, dh) == true then break end
		vise.wait(0)
	end
	local params = anim_params(dh, ch, { name = "once", dur = -1, flags = 0 })
	if blend then
		buffer.writef32(params, 0x20, blend)
		buffer.writef32(params, 0x50, blend)
	end
	nat(N.PLAY_SCRIPTED_ANIM, ped, params)
	local n, seen, done = 0, false, fn == nil
	for f = 1, 480 do
		vise.wait(0)
		if ANIM_STATE.each then ANIM_STATE.each() end
		local on = nat(N.IS_PLAYING_ANIM, ped, dh, ch, 3) == true
		if on then
			seen = true
			n = f
			if not done then
				local ph = nat(N.ANIM_TIME, ped, dh, ch)
				if type(ph) == "number" and ph >= (at or 0.5) then
					done = true
					
					pcall(fn :: any)
					if cut then return true, f end
				end
			end
		elseif seen or f > 20 then break end
	end
	if not done and fn then pcall(fn) end
	return seen, n
end
N.PED_BONE = { "0x41A551CEC0BD72F7", "h,i32->i32" }
N.BONE_BY_NAME = { "0x3893EDB145357016", "h,u32->i32" }
local HAND = { ent = nil :: any, bone = -1, grab = false :: any, mode = "carry",
	fits = {
		carry = { x = -0.10, y = 0.0, z = 0.35, rx = -75, ry = -15, rz = 30 },
		look = { x = 0.12, y = 0.02, z = -0.05, rx = -90, ry = -60, rz = 30 },
	} :: any, fit = nil :: any }
HAND.fit = HAND.fits.carry
local function hand_bone(ped): number
	local tries = {
		{ "GET_PED_BONE_INDEX 28422 (PH_R_Hand)", function() return nat(N.PED_BONE, ped, 28422) end },
		{ "GET_PED_BONE_INDEX 57005 (SKEL_R_Hand)", function() return nat(N.PED_BONE, ped, 57005) end },
		{ "BY_NAME PH_R_Hand", function() return nat(N.BONE_BY_NAME, ped, vise.joaat("PH_R_Hand")) end },
		{ "BY_NAME SKEL_R_Hand", function() return nat(N.BONE_BY_NAME, ped, vise.joaat("SKEL_R_Hand")) end },
	}
	local pick = -1
	for _, t in ipairs(tries) do
		local ok, b = pcall(t[2])
		
		if pick < 1 and ok and type(b) == "number" and b > 0 then pick = b end
	end
	return pick
end
local function attach_hold(ent: any, ped, m: any): ()
	Props.attach(ent, ped, HAND.bone, m.x, m.y, m.z, math.rad(m.rx), math.rad(m.ry), math.rad(m.rz), true)
end
local function hand_attach(ped): ()
	if not HAND.ent or HAND.bone < 1 then return end
	local f = HAND.fit
	if HAND.custom then
		attach_hold(HAND.ent, ped, HAND.custom)
		return
	end
	Props.attach(HAND.ent, ped, HAND.bone, f.x, f.y, f.z, f.rx, f.ry, f.rz, true)
end
local function hand_use(mode: string, ped): ()
	HAND.mode = mode
	HAND.fit = HAND.fits[mode]
	hand_attach(ped)
end
local function hand_remove(): ()
	local h = HAND.ent
	HAND.ent = nil
	SLOW.kill(h)
end

local COUNTER = { ent = nil :: any, twin = nil :: any, kit = false, retry = 0.0, base = nil :: any,
	fit = { fwd = 0.57, side = -0.04, up = -0.13, yaw = 75, pitch = -270, roll = 0 } }
local PICK_SPOT: any = { x = -1220.5557, y = 84.1378, z = 1.0563, h = 3.3055 }
local DESK = table.clone(PICK_SPOT)
local function pickup_snap(ped): ()
	if not PICK_SPOT then return end
	nat(N.SET_COORDS, ped, PICK_SPOT.x, PICK_SPOT.y, PICK_SPOT.z, false, false, false, 0.0)
	nat(N.SET_ENTITY_HEADING, ped, PICK_SPOT.h)
end
local function twin_remove(): ()
	local h = COUNTER.twin
	COUNTER.twin = nil
	SLOW.kill(h)
end
local function twin_make(frames: number): ()
	local h = COUNTER.twin
	if h and vise.native.handle_valid(h) and nat(N.ENTITY_EXISTS, h) == true then return end
	COUNTER.twin = nil
	if PICK_SPOT then COUNTER.twin = Animation.hidden_prop(DRILL_PROP_KEY, { PICK_SPOT.x, PICK_SPOT.y, PICK_SPOT.z - 3.2 }, frames) end
	
end
local function counter_remove(): ()
	twin_remove()
	local h = COUNTER.ent
	COUNTER.ent = nil
	COUNTER.kit = false
	SLOW.kill(h)
end

function Shop.lies(at: any): ()
	local to, p = at or DESK, PICK_SPOT
	if p.x == to.x and p.y == to.y and p.z == to.z and COUNTER.low == (at ~= nil) then return end
	if COUNTER.ent or COUNTER.twin then counter_remove() end
	p.x, p.y, p.z, p.h = to.x, to.y, to.z, to.h
	COUNTER.low, COUNTER.base, COUNTER.fails, COUNTER.seen = at ~= nil, nil, 0, nil
	COUNTER.up = at and at.floor - at.z or nil
end
function Shop.lid(open: boolean): ()
	if not COUNTER.ent then COUNTER.seen = nil return end
	if COUNTER.seen == open then return end
	COUNTER.seen = open
	Props.show(COUNTER.ent, open)
end
local function counter_pose(ped): ()
	local h = COUNTER.ent
	if not h then return end
	local x, y, z = nat(N.GET_ENTITY_COORDS, ped, true)
	local hd = nat(N.GET_ENTITY_HEADING, ped) or 0.0
	if type(x) ~= "number" then return end
	if COUNTER.base == nil then COUNTER.base = PICK_SPOT or { x = x, y = y, z = z, h = hd } end
	local b = COUNTER.base
	local f = COUNTER.fit
	local fx, fy = -math.sin(b.h), math.cos(b.h)
	local rx, ry = math.cos(b.h), math.sin(b.h)
	nat(N.SET_COORDS, h, b.x + fx * f.fwd + rx * f.side, b.y + fy * f.fwd + ry * f.side, b.z + (COUNTER.up or f.up), false, false, false, 0.0)
	nat(N.SET_ROT, h, math.rad(f.pitch), math.rad(f.roll), b.h + math.rad(f.yaw), 2, false)
end
local function drills_sweep(x: number, y: number, z: number, r: number): number
	local n = 0
	for _ = 1, 10 do
		local h = Props.near(x, y, z, r, DRILL_PROP_KEY)
			or Props.near(x, y, z, r, DRILL_PROP_KEY, true)
		if not SLOW.kill(h) then break end
		n += 1
		vise.wait(0)
	end
	
	return n
end
local T_ENTER = "ambient@scenarios@carry@pickup@hammer@counter@male_a@average@stand_enter"
local T_BASE = "ambient@scenarios@carry@pickup@hammer@counter@male_a@average@base"
local T_EXIT = "ambient@scenarios@carry@pickup@hammer@counter@male_a@average@stand_exit_withprop"
local TOOL = { side = "enter_back_rf", grab_at = 0.40, lift_fit = "look", cut = false }
COUNTER.spawn = function(ped): boolean
	local p = PICK_SPOT
	if not p then return false end
	twin_remove()
	drills_sweep(p.x, p.y, p.z + 0.5, 4.0)
	Props.want(DRILL_PROP_KEY)
	for _ = 1, 120 do
		if Props.loaded(DRILL_PROP_KEY) then break end
		vise.wait(0)
	end
	local old = SLOW.closest_old(p.x, p.y, p.z + 1.0, 1.5, DRILL_PROP_KEY)
	local r = Props.make(DRILL_PROP_KEY, p.x, p.y, p.z + 1.0)
	if not r then
		COUNTER.fails = (COUNTER.fails or 0) + 1
		
		return false
	end
	for _ = 1, 180 do
		vise.wait(0)
		local h = SLOW.fresh_closest(p.x, p.y, p.z + 1.0, 1.5, DRILL_PROP_KEY, old)
		if h then
			COUNTER.ent = h
			COUNTER.kit = true
			COUNTER.base = p
			Props.solid(h, false)
			Props.hold(h, true)
			counter_pose(ped)
			twin_make(45)
			
			return true
		end
	end
	
	return false
end

local LIES = { key = Props.KEY.charge, fwd = 0.57, side = -0.04, pitch = -90, up = nil :: number?, ent = nil :: any, t = 0.0, fails = 0,
	old = nil :: any, step = "load" }

function Shop.charge_on_desk(want: boolean, dt: number, at: any, open: boolean?): ()
	local L = LIES
	local p = at or DESK
	if L.step == "find" then p = L.p
	elseif L.p ~= p then
		if L.ent then SLOW.kill(L.ent) end
		L.ent, L.step, L.t, L.fails, L.p = nil, "load", 0.0, 0, p
	end
	if L.ent and at and L.seen ~= open then
		L.seen = open
		Props.show(L.ent, open == true)
	end
	if L.ent and not (vise.native.handle_valid(L.ent) and nat(N.ENTITY_EXISTS, L.ent) == true) then L.ent, L.step = nil, "load" end
	if not want or not p then
		if L.ent then
			SLOW.kill(L.ent)
			L.ent = nil
		end
		if L.step ~= "find" then
			L.step, L.t, L.fails = "load", 0.0, 0
			return
		end
	end
	if L.ent or L.fails >= 5 or not p then return end
	L.t += dt
	if L.step == "load" then
		Props.want(L.key)
		if not Props.loaded(L.key) then return end
		L.old = SLOW.closest_old(p.x, p.y, p.z + 1.0, 1.5, L.key)
		L.t = 0.0
		if Props.make(L.key, p.x, p.y, p.z + 1.0) then
			L.step = "find"
		else
			L.step, L.fails = "rest", L.fails + 1
			
		end
	elseif L.step == "find" then
		local h = SLOW.fresh_closest(p.x, p.y, p.z + 1.0, 1.5, L.key, L.old)
		if not h then
			if L.t > 3.0 then
				L.step, L.t, L.fails = "rest", 0.0, L.fails + 1
				
			end
			return
		end
		L.step = "load"
		if not want then SLOW.kill(h) return end
		Props.solid(h, false)
		Props.hold(h, true)
		if not L.up then
			local function dims(key: string): (number?, number?)
				local a, b = buffer.create(32), buffer.create(32)
				local ok = pcall(vise.native.call, "0x2FAB58182347222A", "u64,buf,buf->", key, a, b)
				if not ok then return nil, nil end
				return buffer.readf32(a, 4), buffer.readf32(b, 4)
			end
			local low = dims(DRILL_PROP_KEY)
			local _, foot = dims(L.key)
			L.foot = foot
			local up = low and foot and COUNTER.fit.up + low + foot or COUNTER.fit.up
			if up ~= up or math.abs(up - COUNTER.fit.up) > 0.3 then up = COUNTER.fit.up end
			L.up = up
			
		end
		local fx, fy, rx, ry = -math.sin(p.h), math.cos(p.h), math.cos(p.h), math.sin(p.h)
		nat(N.SET_COORDS, h, p.x + fx * L.fwd + rx * L.side, p.y + fy * L.fwd + ry * L.side, p.floor and p.floor + math.clamp(L.foot or 0.115, 0.0, 0.3) or p.z + (L.up or 0.0), false, false, false, 0.0)
		nat(N.SET_ROT, h, math.rad(L.pitch), 0.0, p.h, 2, false)
		L.ent, L.seen = h, nil
		
	elseif L.t > 2.0 then
		L.step, L.t = "load", 0.0
	end
end

require("ZED_Core/ZED_Pickup")(COUNTER, { HAND = HAND, PICK_SPOT = PICK_SPOT, D_HD2 = D_HD2, hand_attach = hand_attach, key = DRILL_PROP_KEY })

COUNTER.hands_full = function(ped, dt: number): boolean
	if CFG.kit_pickup_full_hands == false then return false end
	COUNTER.look_t = (COUNTER.look_t or 0) - dt
	if COUNTER.look_t <= 0 then
		COUNTER.look_t = 0.25
		local n, says = Animation.carried(ped)
		COUNTER.full = n >= 2
		if says ~= COUNTER.says then
			COUNTER.says = says
			
		end
	end
	return COUNTER.full == true
end

local function pickup_scene(ped, hands: any): any
	if not COUNTER.ent then return false end
	if CFG.kit_pickup_simple ~= false then

		local natural = CFG.kit_pickup_reverse == false
		HAND.custom = COUNTER.hold_take
		HAND.bone = hand_bone(ped)
		local function take()
			local h, twin = COUNTER.ent, COUNTER.twin
			COUNTER.ent, COUNTER.twin = nil, nil
			COUNTER.kit = false
			if twin and vise.native.handle_valid(twin) and nat(N.ENTITY_EXISTS, twin) == true then
				HAND.ent = twin
				hand_use("look", ped)
				Props.show(twin, true)
				if h then Props.show(h, false) end
				SLOW.kill(h)
			elseif h then
				Props.hold(h, false)
				HAND.ent = h
				hand_use("look", ped)
			end
		end
		if natural then twin_make(12) else twin_remove() end

		local cancel = natural and Input.move_watch(function(): number return ANIM_STATE.clock or 0 end) or nil
		local there, why = COUNTER.walk_up(ped, cancel)
		if not there then return why or "retry" end
		if hands then hands:empty() end
		local carry = hands ~= nil and hands:carrying() > 0
		if COUNTER.twin and HAND.bone >= 1 then
			Props.hold(COUNTER.twin, false)
			attach_hold(COUNTER.twin, ped, COUNTER.hold_take)
		end
		if natural then
			local played, stopped = COUNTER.native_take(ped, take, hand_remove, cancel, carry)
			if played then
				hand_remove()
				
				return true
			end
			if stopped then
				twin_remove()
				return stopped
			end
		end
		if not (CFG.kit_pickup_reverse ~= false and COUNTER.reverse_take(ped, take)) then
			for _, d in ipairs({ T_ENTER, T_BASE, T_EXIT }) do nat(N.REQ_ANIM_DICT, j32(d)) end
			for _ = 1, 240 do
				if nat(N.ANIM_DICT_LOADED, j32(T_ENTER)) == true and nat(N.ANIM_DICT_LOADED, j32(T_BASE)) == true
					and nat(N.ANIM_DICT_LOADED, j32(T_EXIT)) == true then break end
				vise.wait(0)
			end
			for _, st in ipairs({ { T_ENTER, TOOL.side }, { T_BASE, "base" }, { T_EXIT, "exit_front", TOOL.grab_at, take } }) do
				local ok, frames = anim_once(ped, st[1], st[2], st[3], st[4])
				
			end
		end
		if not HAND.ent then take() end

		nat(N.REQ_ANIM_DICT, j32(D_HD2))
		for _ = 1, 240 do
			if nat(N.ANIM_DICT_LOADED, j32(D_HD2)) == true then break end
			vise.wait(0)
		end
		COUNTER.switch_to_put(ped)
		local ok, frames = anim_once(ped, D_HD2, "putaway", 0.5, function() hand_remove() end, false, CFG.kit_pickup_blend or 0.5)
		ANIM_STATE.each = nil
		
		hand_remove()
		
		return true
	end
	pickup_snap(ped)
	HAND.bone = hand_bone(ped)
	local function grab()
		local h = COUNTER.ent
		COUNTER.ent = nil
		COUNTER.kit = false
		if h then
			Props.hold(h, false)
			HAND.ent = h
			hand_use(TOOL.lift_fit, ped)
		end
	end
	do
		local dicts = { T_ENTER, T_BASE, T_EXIT, D_HD2 }
		for _, d in ipairs(dicts) do nat(N.REQ_ANIM_DICT, j32(d)) end
		for _ = 1, 240 do
			local all = true
			for _, d in ipairs(dicts) do
				if nat(N.ANIM_DICT_LOADED, j32(d)) ~= true then all = false end
			end
			if all then break end
			vise.wait(0)
		end
	end
	local steps = TOOL.grab_at < 0
		and { { T_ENTER, TOOL.side }, { T_BASE, "base", 0.95, grab }, { T_EXIT, "exit_front" } }
		or { { T_ENTER, TOOL.side }, { T_BASE, "base" }, { T_EXIT, "exit_front", TOOL.grab_at, grab, TOOL.cut } }
	for _, st in ipairs(steps) do
		local ok, frames = anim_once(ped, st[1], st[2], st[3], st[4], st[5])
		
	end
	if not HAND.ent then grab() end
	hand_use("look", ped)
	for _, st in ipairs({ { D_HD2, "base" }, { D_HD2, "flip_to_back" }, { D_HD2, "flipped_base" }, { D_HD2, "flip_to_front" } }) do
		local ok, frames = anim_once(ped, st[1], st[2], st[3], st[4])
		
		if not ok then break end
	end
	hand_use("look", ped)
	anim_once(ped, D_HD2, "putaway", 0.5, function() hand_remove() end)
	hand_remove()
	return true
end
COUNTER.pickup = function(ped): any
	local hands = CFG.kit_pickup_full_hands ~= false and CFG.kit_pickup_reverse == false and Animation.hands(ped) or nil
	if hands then hands:holster() end
	local ok, done = pcall(pickup_scene, ped, hands)
	if hands then hands:draw() end
	if not ok then error(done, 0) end
	return done
end

local STORY = { done = false, t = 10.0, after = nil :: any, before = nil :: any, clear = 0, said = false }
function STORY.past(dt: number): boolean
	if STORY.done then return true end
	STORY.t += dt
	if STORY.t < 10.0 then return false end
	STORY.t = 0.0
	local st = (vise :: any).story
	local function give_up(why: string): boolean
		if not STORY.said then
			STORY.said = true
			
		end
		STORY.done = true
		return true
	end
	if type(st) ~= "table" or type(st.list_missions) ~= "function" or type(st.flow_active_count) ~= "function" then
		return give_up("this VISE has no story reading")
	end
	if not STORY.after then
		local ok, list = pcall(st.list_missions)
		if not ok or type(list) ~= "table" then return give_up("no mission list") end
		local after, before, n = {}, {}, 0
		for _, e in ipairs(list) do
			if type(e) == "table" and type(e.node) == "number" and type(e.chapter) == "number" then
				if e.chapter >= 5 or e.title == "Sunset" or e.title == "Starting From Zero" then
					after[e.node] = true
					n += 1
				elseif e.category == "Story" then
					before[e.node] = e.title or true
				end
			end
		end
		if n == 0 then return give_up("VCIA Takedown's later missions not found") end
		STORY.after, STORY.before = after, before
	end
	local okc, count = pcall(st.flow_active_count)
	if not okc or type(count) ~= "number" then return false end
	local open_before = false
	for i = 0, count - 1 do
		local okn, h = pcall(st.flow_active_node, i)
		if okn and STORY.after[h] then
			STORY.done = true
			
			SLOW.save_settings()
			return true
		end
		if okn and STORY.before[h] then
			open_before = true
			STORY.blocker = h
		end
	end
	local okm, in_mission = pcall(st.is_mission_active)
	if open_before or (okm and in_mission == true) then
		STORY.clear = 0
		STORY.waits = (STORY.waits or 0) + 1
		if STORY.waits == 30 and open_before then
			local t = STORY.before[STORY.blocker]
			
		end
		return false
	end
	STORY.clear = (STORY.clear or 0) + 1
	if STORY.clear >= 3 then
		STORY.done = true
		
		SLOW.save_settings()
		return true
	end
	return false
end

local PLAYS = { moved = 0.0, look = 0.0, ok = false, on = false } :: any
local function she_plays(dt: number): boolean
	local P = PLAYS
	P.look -= dt
	if P.look > 0.0 then return P.on end
	local step = 0.1 - P.look
	P.look = 0.1
	local function asks(name: string): any
		local ok, yes = pcall(vise.native.call, name, "->b")
		return if ok then yes else nil
	end
	P.on = false
	if not Hud.visible() or asks("CAMERA::IS_GAMEPLAY_CAM_RENDERING") == false or asks("ANIMSCENE::_IS_CUTSCENE_PLAYING") == true then return false end
	if not P.ok then
		local x, y = nat(N.GET_ENTITY_COORDS, Core.player(), true)
		if type(x) ~= "number" then return false end
		local went = P.x and math.sqrt((x - P.x) ^ 2 + (y - P.y) ^ 2) or 0.0
		P.x, P.y = x, y

		if Input.moving() and went > 0.03 and went < 8.0 then P.moved += step end
		if P.moved < 0.5 then return false end
		P.ok = true
		
	end
	P.on = true
	return true
end

function Shop.start_over(seconds: number): boolean
	if SLOW.entered then
		pcall(vise.storage.set, "bank_enter", "")
		SLOW.entered.done, SLOW.entered.words, SLOW.entered.t = nil, nil, 0.0
	end
	if not CFG.kit_required then return false end
	SLOW.history = {}
	YAS.take_back()
	KIT.texted, KIT.trunk_said = false, false
	KIT_T = math.max(0.0, CFG.yasmani_text_after - seconds)
	Shop.save_kit()
	return true
end

function Shop.trunk_text(metres: number): ()
	local words = tostring(CFG.renzu_trunk_words or "")
	if KIT.trunk_said or not KIT.texted or KIT.drill or words == "" or metres > (tonumber(CFG.renzu_trunk_near) or 12.0) then return end
	if Hud.CARD.t > 0 or Hud.CARD.after then return end
	KIT.trunk_said = true
	Shop.save_kit()
	Hud.yasmani(words)
end
local function kit_text_tick(dt: number): ()
	if not CFG.kit_required then return end
	if not KIT.texted and not KIT.drill and (not CFG.kit_after_story or STORY.past(dt)) then
		if she_plays(dt) then KIT_T = KIT_T + dt end
		if KIT_T >= CFG.yasmani_text_after then
			KIT.texted = true
			Shop.save_kit()
			if CFG.phone_text then phone_text() end
			Hud.yasmani(CFG.yasmani_words, CFG.renzu_first_unknown ~= false, CFG.renzu_second_words)
		end
	end
end

Shop.KIT = KIT
Shop.YAS = YAS
Shop.COUNTER = COUNTER
Shop.HAND = HAND
Shop.STORY = STORY
Shop.PICK_SPOT = PICK_SPOT
Shop.DESK = DESK
Shop.anim_once = anim_once
Shop.counter_remove = counter_remove
Shop.hand_remove = hand_remove
Shop.kit_text_tick = kit_text_tick
Shop.load_kit = load_kit
Shop.money = money
Shop.phone_relabel = phone_relabel
Shop.yas_give = yas_give
Shop.yas_open_list = yas_open_list
Shop.yas_shop_close = yas_shop_close
Shop.yas_tick = yas_tick
return Shop
