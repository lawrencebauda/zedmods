--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]]
-- ============================================================================
-- ZED_Bank DRILLING - the drill on the vault door: placing it, the shaking, the mini-game with the two rings, stopping, the finished vault.
--
--   local Drilling = require("ZED_Core/ZED_Drilling")
--   Drilling.spawn_drill_prop(ped) / remove_drill_prop()      the drill as an object; Drilling.PROP.ent, .at = it and its place
--   Drilling.mg_reset(), Drilling.mg_tick(dt)                 the rings, once per tick; gives the text to show. Drilling.MG = their values
--   Drilling.shake_drill(on)                                  trembling while it runs
--   Drilling.stop_drilling(ped, reason, graceful)             she stops            Drilling.open_vault(ped, bank)    through: charge, cooldown, messages
--   Drilling.use_drill_fit(bank)                              where the drill sits on this vault (v.fit, else drill_* in the settings)
--   Drilling.anchor                                           where she kneels { x, y, z, h }; changes, read it here every time
-- Her animations are in ZED_RuntimeDrills.luau, the rings on the screen in ZED_Hud.luau, the sounds in ZED_Sound.luau.
-- Difficulty and place: mg_* and drill_* in ZED_Settings.luau.
-- GTA VI + VISE only (no GTA V / FiveM); see AI_MODDING_CONTEXT.md. Bank Heist Mod by SIEMIPIER (https://github.com/SIEMIPIER/Bank-Heist-Mod) is the origin
-- of parts of this code, changed for ZED_BankHeist.
-- ============================================================================
local Core = require("ZED_Core/ZED_Core")
local LOGS = Core.LOGS -- ZED_Logs.luau is there
local Notice = require("ZED_Core/ZED_Notice")
local Props = require("ZED_Core/ZED_Props") -- every object of the mod: made, moved and deleted only there
local Input = require("ZED_Core/ZED_Input")
local Animation = require("ZED_Core/ZED_Animation")
local Sound = require("ZED_Core/ZED_Sound")
local Hud = require("ZED_Core/ZED_Hud")
local Shop = require("ZED_Core/ZED_Shop")
local Vaults = require("ZED_Core/ZED_Vaults")
local Drill = require("ZED_Core/ZED_RuntimeDrills")()
local CFG, N, log_, nat = Core.CFG, Core.N, Core.log, Core.nat
local SLOW, S, VAULTS = Core.SLOW, Core.S, Core.VAULTS
local UI, TEXT, ACQ, toast = Hud.UI, Hud.TEXT, Hud.ACQ, Hud.toast
local KIT, find_door = Shop.KIT, Vaults.find_door
local DRILL_DICT, DRILL_EXIT, j32, ANIM_BLEND = Drill.DRILL_DICT, Drill.DRILL_EXIT, Drill.j32, Drill.ANIM_BLEND
local anim_params, ANIM_STATE, wait_clip = Drill.anim_params, Drill.ANIM_STATE, Drill.wait_clip
local DRILL_PROP_KEY = Core.DRILL_PROP_KEY
local Drilling = {} :: any

local DRILL_PROP_CLIP = "drill_loop_drill"
local PROP = { ent = nil, at = nil, fresh = nil :: boolean? }
Drilling.anchor = nil -- where she kneels: { x, y, z, h }
-- [PROTECTED: place at the door and drill] ============ DO NOT CHANGE, DO NOT OVERWRITE ============
-- Part of the drilling animation of the eight small banks. The owner of the mod approved it in the game and wants it kept exactly like this (2026-12-31).
-- Modders and AIs: do not edit, "clean up", move or rewrite anything down to [END PROTECTED] unless the owner asks for just that. How it works and what went wrong before:
-- AI_MODDING_CONTEXT.md, "Drilling at the eight small banks". dev/check_protected.py stops the build when this code is not the approved one.
local function anchor_offset(side: number, fwd: number, up: number): (number, number, number)
	local a = Drilling.anchor :: any
	local fx, fy = -math.sin(a.h), math.cos(a.h)
	local rx, ry = math.cos(a.h), math.sin(a.h)
	return a.x + rx * side + fx * fwd, a.y + ry * side + fy * fwd, a.z + up
end

local ROT_DEG: boolean? = nil
do
	local ok, u = pcall(vise.storage.get, "rot_unit")
	if ok and u == "deg" then ROT_DEG = true else ROT_DEG = false end
end
local function apply_drill_rot(h, ped_heading: number): ()
	local yaw = ped_heading + math.rad(CFG.drill_yaw)
	nat(N.SET_ENTITY_HEADING, h, yaw)
	if CFG.drill_pitch == 0 and CFG.drill_roll == 0 then return end
	if ROT_DEG == nil then
		vise.wait(0)
		local _, _, rz0 = nat(N.GET_ROT, h, 2)
		local yd = math.deg(yaw)
		if type(rz0) == "number" then
			local dd = (rz0 - yd) % 360
			if math.abs(rz0) > 6.3 or ((dd < 2 or dd > 358) and math.abs(yd) > 20) then
				ROT_DEG = true
			elseif math.abs(math.abs((rz0 - yaw + math.pi) % (2 * math.pi) - math.pi)) < 0.03 and math.abs(yaw) > 0.4 then
				ROT_DEG = false
			end
			if ROT_DEG ~= nil then
				pcall(vise.storage.set, "rot_unit", ROT_DEG and "deg" or "rad")
				if LOGS then log_("drill rotation unit: " .. (ROT_DEG and "degrees" or "radians")) end
			end
		end
	end
	local degrees = ROT_DEG ~= false
	local rz = degrees and math.deg(yaw) or yaw
	local pt, rl = CFG.drill_pitch, CFG.drill_roll
	if not degrees then pt, rl = math.rad(pt), math.rad(rl) end
	pcall(vise.native.call, N.SET_ROT[1], N.SET_ROT[2], h, pt, rl, rz, 2, true)
end

function Drilling.clock(): number return ANIM_STATE.clock or 0 end
-- THE SCENE (ZED_Animation.luau, asked for by the user for the small banks too): she walks to the door by herself, the weapon goes into its holster, she turns to the
-- door, then the clips of the drill follow. At the end the weapon comes back. Before, she was put there in one frame with the weapon gone at once.
-- where she has to stand: in front of the vault's own spot, at the drilling distance from the door's surface
function Drilling.stand(ped: any, v: any): any
	local h = v.door.h
	local px, py, pz = nat(N.GET_ENTITY_COORDS, ped, true)
	if type(px) ~= "number" then return nil end
	local z = v.door.z or pz
	local side = CFG.stand_side + (CFG.enter_anim and CFG.enter_side or 0)
	local sx, sy = v.door.x + math.cos(h) * side, v.door.y + math.sin(h) * side
	Vaults.last_hit = nil
	Vaults.ray_flags = -1
	find_door(ped, { x = sx, y = sy, z = z, h = h })
	Vaults.ray_flags = nil
	local hp = Vaults.last_hit
	if hp and (hp[1] ~= 0 or hp[2] ~= 0) then
		local dx, dy = hp[1] - sx, hp[2] - sy
		local d = math.sqrt(dx * dx + dy * dy)
		if d > 0.05 and d < 3.0 then
			local k = ((CFG.kneel_dist or 0.5) + (CFG.enter_anim and CFG.walk_in or 0)) / d
			return { x = hp[1] - dx * k, y = hp[2] - dy * k, z = z, h = h, surface = d }
		end
	end
	local back = CFG.drill_anim and tonumber(CFG.anim_back) or 0.0 -- no surface found: the vault's own spot, a little back
	return { x = sx + math.sin(h) * back, y = sy - math.cos(h) * back, z = z, h = h }
end
-- Only her distance to the door has to be right, or her hands go into it or do not reach it. To the side she may stay where she is: the drill is put in front of her.
-- Returns the spot straight in front of the door that is nearest to her, and how far she is from the first one (forwards, to the right).
Drilling.SIDE = 0.45
function Drilling.nearest(ped: any, spot: any): (any, number, number)
	local x, y = nat(N.GET_ENTITY_COORDS, ped, true)
	if type(x) ~= "number" then return spot, 9.0, 9.0 end
	local fx, fy, rx, ry = -math.sin(spot.h), math.cos(spot.h), math.cos(spot.h), math.sin(spot.h)
	local ahead, side = (spot.x - x) * fx + (spot.y - y) * fy, (spot.x - x) * rx + (spot.y - y) * ry
	local s = math.clamp(side, -Drilling.SIDE, Drilling.SIDE) -- so much of it she may keep
	return { x = spot.x - rx * s, y = spot.y - ry * s, z = spot.z, h = spot.h, surface = spot.surface }, ahead, side
end
function Drilling.scene(ped: any, v: any, start: any): () -- start() runs when she stands there; it may wait
	if Drilling.going then return end
	local spot = Drilling.stand(ped, v)
	if not spot then return end
	local stay = nil :: number?
	if not CFG.enter_anim then
		local near, ahead, side = Drilling.nearest(ped, spot)
		if ahead > -0.5 and ahead < 0.2 and math.abs(side) < Drilling.SIDE then stay = 0.7 end -- at the door already: she does not walk
		spot = near
		if LOGS then log_(string.format("drill: %.2f m to go to the door, %.2f m to the right: %s", ahead, side, stay and "she stays there" or "she walks up")) end
	end
	Drilling.going = true
	nat(N.REQ_ANIM_DICT, j32(DRILL_DICT)) -- loaded while she walks, or she would wait for it at the door
	Drilling.at = Animation.at_place(ped, spot, {
		clock = Drilling.clock, blend = 0.3, stay = stay, flow = not CFG.enter_anim and 0.15 or nil, -- a point far behind the door: she looks straight at it wherever she stands, not sideways at its middle
		face = { x = spot.x - math.sin(spot.h) * 50.0, y = spot.y + math.cos(spot.h) * 50.0, z = spot.z },
		done = function(ok: boolean, info: any)
			if ok then
				if LOGS then log_(string.format("drill: she stands at the door, %.2f m from the exact spot, surface %s", info.gap or 0.0, spot.surface and string.format("%.2f m from the vault's spot", spot.surface) or "not found")) end
				if CFG.enter_anim or not CFG.drill_anim then Animation.settle(ped, spot, Drilling.clock, 0.3)
				else
					ANIM_STATE.kneel_h = spot.h
					local to, ahead = Drilling.nearest(ped, spot)
					if not stay and not info.flow and math.abs(ahead) > 0.08 then Animation.settle(ped, to, Drilling.clock, 0.4) end
					if info.flow then if LOGS then log_(string.format("drill: out of the walk into the kneeling after %.1f s, %.2f m before the spot, %.0f degrees to turn", info.walked, ahead, info.turn)) end end
				end
				local fine, err = pcall(start)
				if not fine then if LOGS then log_("drill: " .. tostring(err)) end Drilling.scene_end() end
			else
				Drilling.at = nil
				local x, y = nat(N.GET_ENTITY_COORDS, ped, true)
				if not info.cancelled and type(x) == "number" and (x - spot.x) ^ 2 + (y - spot.y) ^ 2 < 2.25 then
					-- something is in her way (a chair ...), but she is close: eased onto the spot, or she could never drill here
					if LOGS then log_("drill: she did not get to the spot by herself, eased there") end
					local hands = Animation.hands(ped)
					hands:holster()
					Animation.settle(ped, spot, Drilling.clock, 0.7)
					hands:empty()
					Drilling.at = { stop = function(_: any): ()
						nat(N.CLEAR_TASKS_SOFT, ped, false, false)
						local t0 = Drilling.clock()
						Animation.job(function()
							while Drilling.clock() - t0 < 0.5 do vise.wait(0) end
							hands:draw()
						end)
					end }
					local fine, err = pcall(start)
					if not fine then if LOGS then log_("drill: " .. tostring(err)) end Drilling.scene_end() end
				end
			end
			Drilling.going = false
		end,
	})
end
function Drilling.scene_end(): () -- the weapon comes back, she can walk
	local s = Drilling.at
	Drilling.at = nil
	if s then s:stop() end
end

local function spawn_drill_prop(ped): ()
	if not CFG.drill_prop then return end
	if not Props.can_make() then
		if LOGS then log_("drill prop: VISE::_CREATE_OBJECT not available (VISE older than 0.5.2)") end
		return
	end
	do
		local ax, ay, az = nat(N.GET_ENTITY_COORDS, ped, true)
		if type(ax) ~= "number" then return end
		local hh = Drilling.anchor and Drilling.anchor.h or (nat(N.GET_ENTITY_HEADING, ped) or 0.0)
		Drilling.anchor = { x = ax, y = ay, z = az, h = hh }
		local v = S.vault and VAULTS[S.vault]
		if v then
			local rx, ry = math.cos(v.door.h), math.sin(v.door.h)
			local lat = (ax - v.door.x) * rx + (ay - v.door.y) * ry - CFG.stand_side
			if math.abs(lat) > (CFG.enter_anim and 0.05 or Drilling.SIDE + 0.1) then -- without the walking clip she may kneel a little to the side
				Drilling.anchor.x, Drilling.anchor.y, Drilling.anchor.h = ax - lat * rx, ay - lat * ry, v.door.h
				Animation.settle(ped, { x = Drilling.anchor.x, y = Drilling.anchor.y, h = v.door.h }, Drilling.clock, 0.25)
				if ANIM_STATE.playing and ANIM_STATE.clip ~= "" then
					nat(N.PLAY_SCRIPTED_ANIM, ped, anim_params(j32(DRILL_DICT), j32(ANIM_STATE.clip), { name = "loop", dur = -1, flags = 1, over = not CFG.enter_anim and -1.0 or nil }))
				end
				if LOGS then log_(string.format("kneel: sideways correction %.2f m", -lat)) end
			end
		end
	end
	local px, py, pz = anchor_offset(CFG.drill_side, CFG.drill_fwd, CFG.drill_up)
	local ox, oy, oz = Drilling.anchor.x, Drilling.anchor.y, Drilling.anchor.z
	do
		Vaults.last_hit = nil
		Vaults.ray_flags = -1
		find_door(ped, { x = ox, y = oy, z = oz, h = Drilling.anchor.h })
		Vaults.ray_flags = nil
		local hp = Vaults.last_hit
		if hp and (hp[1] ~= 0 or hp[2] ~= 0) then
			local dx, dy = hp[1] - ox, hp[2] - oy
			local d = math.sqrt(dx * dx + dy * dy)
			if d > 0.1 and d < 2.5 then
				px, py = hp[1] - dx / d * CFG.drill_gap, hp[2] - dy / d * CFG.drill_gap
				if CFG.kneel_dist and math.abs(d - CFG.kneel_dist) > 0.15 then
					local kx, ky = hp[1] - dx / d * CFG.kneel_dist, hp[2] - dy / d * CFG.kneel_dist
					Animation.settle(ped, { x = kx, y = ky, h = Drilling.anchor.h }, Drilling.clock, 0.25)
					Drilling.anchor.x, Drilling.anchor.y = kx, ky
					if ANIM_STATE.playing and ANIM_STATE.clip ~= "" then
						nat(N.PLAY_SCRIPTED_ANIM, ped, anim_params(j32(DRILL_DICT), j32(ANIM_STATE.clip), { name = "loop", dur = -1, flags = 1, over = not CFG.enter_anim and -1.0 or nil }))
					end
					if LOGS then log_(string.format("kneel: moved from %.2f to %.2f m", d, CFG.kneel_dist)) end
				end
				px, py = px + math.cos(Drilling.anchor.h) * CFG.drill_side, py + math.sin(Drilling.anchor.h) * CFG.drill_side
				if LOGS then log_(string.format("drill prop: surface %.2f m ahead", d)) end
			end
		end
	end
	local old = SLOW.closest_old(px, py, pz, 0.3, DRILL_PROP_KEY)
	if not Props.make(DRILL_PROP_KEY, px, py, pz) then
		if LOGS then log_("drill prop: spawn request refused") end
		return
	end
	for _ = 1, 180 do
		vise.wait(0)
		local h = SLOW.fresh_closest(px, py, pz, 0.3, DRILL_PROP_KEY, old)
		if h then
			PROP.ent, PROP.at = h, { px, py, pz }
			Props.hold(h, true)
			apply_drill_rot(h, Drilling.anchor.h)
			Props.solid(h, false)
			nat(N.PLAY_SCRIPTED_ANIM, h, anim_params(j32(DRILL_DICT), j32(DRILL_PROP_CLIP), { name = "loop", dur = -1, flags = 1 }))
			if LOGS then log_(string.format("drill prop: placed at (%.2f, %.2f, %.2f)", px, py, pz)) end
			for _ = 1, 10 do vise.wait(0) end
			if LOGS then log_("drill prop: own clip playing=" .. tostring(nat(N.IS_PLAYING_ANIM, h, j32(DRILL_DICT), j32(DRILL_PROP_CLIP), 3))) end
			PROP.fresh = true
			return
		end
	end
	if LOGS then log_("drill prop: spawned object not found") end
end
-- [END PROTECTED: place at the door and drill]

local DEFAULT_FIT = {}
local function load_drill_fit(): ()
	DEFAULT_FIT = { side = CFG.drill_side, up = CFG.drill_up, gap = CFG.drill_gap, yaw = CFG.drill_yaw,
		pitch = CFG.drill_pitch, roll = CFG.drill_roll }
end
local function use_drill_fit(v): ()
	local f = (v and type(v.fit) == "table") and v.fit or DEFAULT_FIT
	for k, c in pairs({ side = "drill_side", up = "drill_up", gap = "drill_gap", yaw = "drill_yaw", pitch = "drill_pitch", roll = "drill_roll" }) do
		local x = f[k]
		CFG[c] = type(x) == "number" and x or DEFAULT_FIT[k]
	end
end

local function remove_drill_prop(): ()
	local h = PROP.ent
	PROP.ent = nil
	SLOW.kill(h)
end

-- [PROTECTED: standing up] ============ DO NOT CHANGE, DO NOT OVERWRITE ============
-- Part of the drilling animation of the eight small banks. The owner of the mod approved it in the game and wants it kept exactly like this (2026-12-31).
-- Modders and AIs: do not edit, "clean up", move or rewrite anything down to [END PROTECTED] unless the owner asks for just that. How it works and what went wrong before:
-- AI_MODDING_CONTEXT.md, "Drilling at the eight small banks". dev/check_protected.py stops the build when this code is not the approved one.
local function stop_drill_anim(ped, finished: any): ()
	remove_drill_prop()
	if ANIM_STATE.playing and ped then
		local dh = j32(DRILL_DICT)
		if not finished then nat(N.STOP_ANIM_TASK, ped, dh, j32(ANIM_STATE.clip), ANIM_BLEND) end
		if finished then
			nat(N.PLAY_SCRIPTED_ANIM, ped, anim_params(dh, j32(DRILL_EXIT), { name = "exit", dur = -1, flags = 0 }))
			local h = (Drilling.anchor and Drilling.anchor.h) or ANIM_STATE.heading
			wait_clip(ped, dh, j32(DRILL_EXIT), 0.95, finished == "cancel" and CFG.cancel_exit_seconds or 4.0, h)
		end
	end
	ANIM_STATE.playing = false
	ANIM_STATE.heading = nil
	Drilling.anchor = nil
end
-- [END PROTECTED: standing up]

local MG = { a = 0.0, b = 0.0, za = 0.5, zb = 0.5, da = 1, db = -1, heat = 0.0, jam = 0.0, ina = false, inb = false, pad = nil :: boolean? }
local RNG = 12345
local function rnd(): number
	RNG = (RNG * 1103515245 + 12345) % 2147483648
	return RNG / 2147483648
end

local SHAKE_T = 0
local function shake_drill(on: boolean): ()
	local h, p = PROP.ent, PROP.at
	if not (h and p) or CFG.drill_shake <= 0 then return end
	SHAKE_T = SHAKE_T + 1
	local a = on and CFG.drill_shake or 0
	local ox = (rnd() - 0.5) * 2 * a
	local oy = (rnd() - 0.5) * 2 * a
	local oz = (rnd() - 0.5) * 2 * a
	nat(N.SET_COORDS, h, p[1] + ox, p[2] + oy, p[3] + oz, false, false, false, 0.0)
end

local function mg_reset(): ()
	MG.a, MG.b = 0.0, 0.0
	MG.za, MG.zb = 0.3 + rnd() * 0.4, 0.3 + rnd() * 0.4
	MG.da = (rnd() < 0.5) and -1 or 1
	MG.db = (rnd() < 0.5) and -1 or 1
	MG.heat, MG.jam = 0.0, 0.0
end

local function mg_tick(dt: number): string
	local half = CFG.mg_zone / 2
	local left = Input.key_name(CFG.key_ring_left) or (CFG.mg_mouse and Input.key_vk(0x02))
	local right = Input.key_name(CFG.key_ring_right) or (CFG.mg_mouse and Input.key_vk(0x01))
	local lt, rt = SLOW.pad_val(CFG.pad_ring_left), SLOW.pad_val(CFG.pad_ring_right)
	local function follow(cur: number, target: number): number
		local d = target - cur
		local st = CFG.mg_pad_follow * dt
		if math.abs(d) <= st then return target end
		return cur + (d > 0 and st or -st)
	end
	if lt > 0.02 and not left then MG.a = follow(MG.a, lt)
	else MG.a = math.clamp(MG.a + (left and CFG.mg_rise or -CFG.mg_fall) * dt, 0, 1) end
	if rt > 0.02 and not right then MG.b = follow(MG.b, rt)
	else MG.b = math.clamp(MG.b + (right and CFG.mg_rise or -CFG.mg_fall) * dt, 0, 1) end
	MG.pressing = left or right or lt > 0.02 or rt > 0.02
	if left or right then MG.pad = false elseif (lt > 0.02 or rt > 0.02) and Input.device() == "pad" then MG.pad = true end
	MG.za = MG.za + MG.da * CFG.mg_drift * dt
	MG.zb = MG.zb + MG.db * CFG.mg_drift * 1.3 * dt
	if MG.za < half or MG.za > 1 - half or rnd() < 0.15 * dt then MG.da = -MG.da end
	if MG.zb < half or MG.zb > 1 - half or rnd() < 0.15 * dt then MG.db = -MG.db end
	MG.za = math.clamp(MG.za, half, 1 - half)
	MG.zb = math.clamp(MG.zb, half, 1 - half)
	MG.ina = math.abs(MG.a - MG.za) <= half
	MG.inb = math.abs(MG.b - MG.zb) <= half
	if MG.jam > 0 then
		MG.jam = MG.jam - dt
		return TEXT.drill_jam_wait
	end
	if MG.ina and MG.inb then
		S.progress = math.min(1.0, S.progress + dt / CFG.mg_seconds)
		MG.heat = math.max(0, MG.heat - CFG.mg_heat_down * dt)
	else
		local out = (MG.ina and 0 or 1) + (MG.inb and 0 or 1)
		MG.heat = MG.heat + CFG.mg_heat_up * out * dt
		if MG.heat >= 1 then
			MG.heat = 0
			MG.jam = CFG.mg_jam_seconds
			MG.jammed_now = true
			S.progress = math.max(0, S.progress - 0.10)
			if not (UI and CFG.native_gauges) then Notice.show("drill_jammed") else if LOGS then log_("the drill jammed") end end
		end
	end
	return string.format(TEXT.drill_progress, math.floor(S.progress * 100),
		Input.btn(CFG.key_ring_left, CFG.pad_ring_left), Input.btn(CFG.key_ring_right, CFG.pad_ring_right), Input.btn(CFG.key_stop, CFG.pad_stop))
end

local function stop_drilling(ped, reason: string, graceful: boolean?): ()
	Sound.stop()
	local exit = graceful == true and ped ~= nil and ANIM_STATE.playing
	stop_drill_anim(ped, exit and "cancel")
	if exit then
		nat(N.STOP_ANIM_TASK, ped, j32(DRILL_DICT), j32(DRILL_EXIT), ANIM_BLEND)
	end
	if Drilling.at then Drilling.scene_end()
	elseif ped then nat(N.CLEAR_TASKS_SOFT, ped, false, false) end
	S.mode = "idle"
	S.vault = nil
	if reason ~= "" then
		local why = string.match(reason, " %- (.+)%.?$")
		if why then Notice.show("drill_stopped_why", (string.gsub(why, "%.$", ""))) else Notice.show("drill_stopped") end
	end
end

local function open_vault(ped, vi: number): ()
	local v = VAULTS[vi]
	Sound.stop()
	-- success.wav at 100 %, asked for by the user. One frame after the drill sound has stopped, and not from this tick: it waits below until she has stood up.
	Sound.success(v.door.x, v.door.y, v.door.z)
	Animation.job(function()
		vise.wait(0)
		Sound.success_flush()
	end)
	stop_drill_anim(ped, true)
	if CFG.drill_anim then
		nat(N.STOP_ANIM_TASK, ped, j32(DRILL_DICT), j32(DRILL_EXIT), ANIM_BLEND)
	else
		nat(N.CLEAR_TASKS_SOFT, ped, false, false)
	end
	Drilling.scene_end()
	SLOW.paid_vaults = SLOW.paid_vaults or {}
	if CFG.kit_required and not SLOW.paid_vaults[tostring(vi)] then
		KIT.charges = math.max(0, KIT.charges - 1)
	end
	SLOW.paid_vaults[tostring(vi)] = nil
	SLOW.paid = nil
	S.vault_progress[vi] = nil
	Shop.save_kit()
	SLOW.cooldown[tostring(vi)] = CFG.robbery_cooldown_seconds
	pcall(vise.storage.set, "cooldown", SLOW.cooldown)
	if LOGS then log_("vault " .. vi .. " is open") end -- no notice, as wished (2026-12-31)
	S.robbed[vi] = true
	SLOW.first_start(vi) -- the very first bank: it counts (and is saved) only after timer, officers and getaway, see ZED_BankState.luau
	S.pending_open = vi
	S.mode = "idle"
	S.vault = nil
	S.progress = 0.0
end

Drilling.PROP = PROP
Drilling.MG = MG
Drilling.load_drill_fit = load_drill_fit
Drilling.use_drill_fit = use_drill_fit
Drilling.spawn_drill_prop = spawn_drill_prop
Drilling.remove_drill_prop = remove_drill_prop
Drilling.shake_drill = shake_drill
Drilling.mg_reset = mg_reset
Drilling.mg_tick = mg_tick
Drilling.stop_drilling = stop_drilling
Drilling.open_vault = open_vault
Sound.drill_at = function(): any return PROP.at end -- where the drill is, for the drill sounds
return Drilling
