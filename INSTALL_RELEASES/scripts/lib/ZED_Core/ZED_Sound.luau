--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]]
local Core = require("ZED_Core/ZED_Core")

local CFG, N, nat = Core.CFG, Core.N, Core.nat
local Sound = {} :: any
function Sound.drill_at(): any return nil end

local function audio_accepted(ok: boolean, result: any): boolean

	return ok and (result == true or (type(result) == "number" and result > 0))
end
local function audio_has_handle(result: any): boolean

	return type(result) == "number" and result > 0
end
local AUDIO_PROBES = {}

local EARS = { t = 0.0 }

local HERE = {} :: { any }
local function hears(seconds: number): ()
	EARS.t = math.max(EARS.t, seconds)
	pcall(Sound.listener)
end
local function audio_probe_add(path: string, result: any): ()
	if audio_has_handle(result) then table.insert(AUDIO_PROBES, { path = path, id = result, wait = 0.08 }) end
end
function Sound.probe_tick(dt: number): ()
	if EARS.t > 0.0 or #HERE > 0 then
		EARS.t -= math.max(0.0, tonumber(dt) or 0.0)
		pcall(Sound.listener)
	end
	if type(vise.audio) ~= "table" or type(vise.audio.playing) ~= "function" then return end
	for i = #AUDIO_PROBES, 1, -1 do
		local probe = AUDIO_PROBES[i]
		probe.wait -= math.max(0.0, tonumber(dt) or 0.0)
		if probe.wait <= 0.0 then
			local ok, active = pcall(vise.audio.playing, probe.id)

			table.remove(AUDIO_PROBES, i)
		end
	end
end
local function audio_stop_handle(id: any): ()

	if audio_has_handle(id) and type(vise.audio) == "table" and type(vise.audio.stop) == "function" then
		pcall(vise.audio.stop, id)
	end
end
Sound.DRILL = { id = nil :: any, cur = "", active = false, ok = nil :: boolean?, want = "", hold = 0.0 }
function Sound.ok(): boolean
	if Sound.DRILL.ok == nil then
		Sound.DRILL.ok = CFG.drill_sound and type(vise.audio) == "table"
			and (type(vise.audio.play_at) == "function" or type(vise.audio.play) == "function")
	end
	return Sound.DRILL.ok == true
end
function Sound.at(): (number?, number?, number?)
	local p = Sound.drill_at()
	if p then return p[1], p[2], p[3] end
	return nil, nil, nil
end
function Sound.stop(): ()
	audio_stop_handle(Sound.DRILL.id)
	Sound.DRILL.id, Sound.DRILL.cur, Sound.DRILL.active = nil, "", false
end
function Sound.once(name: string): ()
	if not Sound.ok() then return end
	local path = "ZED_Sounds/" .. name .. ".wav"
	local x, y, z = Sound.at()
	local spatial_ok, spatial_result = false, nil

	if type(x) == "number" and type(y) == "number" and type(z) == "number"
		and type(vise.audio.play_at) == "function" then
		hears(3.0)
		spatial_ok, spatial_result = pcall(vise.audio.play_at, path, x, y, z,
			{ near = 3, far = 35, volume = CFG.drill_sound_volume })
		if audio_has_handle(spatial_result) then audio_probe_add(path, spatial_result); return end

		return
	end
	if type(vise.audio.play) == "function" then
		local flat_ok, flat_result = pcall(vise.audio.play, path)
		if audio_accepted(flat_ok, flat_result) then

			return
		end

	else

	end
end
function Sound.loop(name: string): ()
	if not Sound.ok() then return end
	if name == "" then Sound.stop(); return end
	if Sound.DRILL.cur == name and Sound.DRILL.active then

		if not audio_has_handle(Sound.DRILL.id) or type(vise.audio.playing) ~= "function" then return end
		local okp, pl = pcall(vise.audio.playing, Sound.DRILL.id)
		if not okp or pl == true then return end
		Sound.DRILL.id, Sound.DRILL.active = nil, false
	end
	if Sound.DRILL.cur ~= name then Sound.stop() end
	local x, y, z = Sound.at()
	if not x or type(vise.audio.play_at) ~= "function" then return end
	local path = "ZED_Sounds/" .. name .. ".wav"
	hears(4.0)
	local okp, result = pcall(vise.audio.play_at, path, x, y, z,
		{ near = 3, far = 35, volume = CFG.drill_sound_volume })
	if audio_accepted(okp, result) then
		Sound.DRILL.id, Sound.DRILL.cur, Sound.DRILL.active = if audio_has_handle(result) then result else nil, name, true

	else
		Sound.DRILL.id, Sound.DRILL.cur, Sound.DRILL.active = nil, "", false

	end
end

function Sound.listener(): any
	if type(vise.audio) ~= "table" or type(vise.audio.listener) ~= "function" then return nil end
	local cx, cy, cz = nat(N.CAM_COORD)
	local _, _, hz = nat(N.CAM_ROT, 2)
	if type(cx) == "number" and type(hz) == "number" and pcall(vise.audio.listener, cx, cy, cz, hz) then
		for i = #HERE, 1, -1 do
			local ok, on = pcall(vise.audio.move, HERE[i], cx, cy, cz)
			if not ok or on ~= true then table.remove(HERE, i) end
		end
		return { cx, cy, cz }
	end
	return nil
end

local function play_here(path: string, vol: number, keep: any?): boolean
	if vol <= 0 or type(vise.audio) ~= "table" then return true end
	Sound.listener()
	local ok, id = false, nil
	local x, y, z = nat(N.CAM_COORD)
	if type(x) == "number" and type(y) == "number" and type(z) == "number" and type(vise.audio.play_at) == "function" then
		ok, id = pcall(vise.audio.play_at, path, x, y, z, { near = 500, far = 1000, volume = vol })
	end
	if audio_has_handle(id) then
		HERE[#HERE + 1] = id
		if keep then keep.id = id else audio_probe_add(path, id) end
		return true
	end
	if type(vise.audio.play) == "function" then ok, id = pcall(vise.audio.play, path) end
	if audio_accepted(ok, id) then return true end

	return false
end
function Sound.error(): ()
	play_here("ZED_Sounds/ERROR.wav", math.clamp(tonumber(CFG.error_sound_volume) or 0.5, 0.0, 1.0))
end
function Sound.message(): boolean
	return play_here("ZED_Sounds/success.wav", math.clamp(tonumber(CFG.success_sound_volume) or 0.25, 0.0, 1.0))
end

local TYPING = { on = false, id = nil :: any, again = 0.0 }
function Sound.typing(on: boolean, dt: number?): ()
	TYPING.again -= dt or 0.0
	if on then Sound.listener() end
	if on == TYPING.on and not (on and TYPING.id == nil and TYPING.again <= 0.0) then return end
	TYPING.on, TYPING.again = on, 0.5
	audio_stop_handle(TYPING.id)
	TYPING.id = nil
	local vol = math.clamp(tonumber(CFG.typing_sound_volume) or 0.8, 0.0, 1.0)
	if not on or vol <= 0 or type(vise.audio) ~= "table" or type(vise.audio.play_at) ~= "function" or type(vise.audio.stop) ~= "function" then return end
	local x, y, z = nat(N.CAM_COORD)
	if type(x) ~= "number" or type(y) ~= "number" or type(z) ~= "number" then return end
	local ok, id = pcall(vise.audio.play_at, "ZED_Sounds/typing.wav", x, y, z, { near = 500, far = 1000, volume = vol })
	if ok and audio_has_handle(id) then
		TYPING.id = id
		HERE[#HERE + 1] = id
		audio_probe_add("ZED_Sounds/typing.wav", id)
	else
	end
end

local MUSIC = { id = nil :: any, old = nil :: any, t = 0.0, len = nil :: number?, again = 0.0, vol = nil :: number? }
function Sound.puzzle(on: boolean, dt: number): ()
	if not on then
		if MUSIC.id or MUSIC.old then
			audio_stop_handle(MUSIC.id)
			audio_stop_handle(MUSIC.old)
			MUSIC.id, MUSIC.old = nil, nil
		end
		MUSIC.again = 0.0
		return
	end
	Sound.listener()
	local vol = math.clamp(tonumber(CFG.hacking_sound_volume) or 0.6, 0.0, 1.0)
	if vol ~= MUSIC.vol then
		MUSIC.vol, MUSIC.again = vol, 0.0
		audio_stop_handle(MUSIC.id)
		audio_stop_handle(MUSIC.old)
		MUSIC.id, MUSIC.old = nil, nil
	end
	if MUSIC.id then
		MUSIC.t += dt
		if MUSIC.len then
			if MUSIC.t < MUSIC.len then return end
		else
			if MUSIC.t < 0.3 or type(vise.audio.playing) ~= "function" then return end
			local ok, runs = pcall(vise.audio.playing, MUSIC.id)
			if not ok or runs == true then return end
			MUSIC.len = math.max(0.3, MUSIC.t - 0.02)
		end
	else
		MUSIC.again -= dt
		if MUSIC.again > 0.0 then return end
	end
	MUSIC.old, MUSIC.id, MUSIC.t, MUSIC.again = MUSIC.id, nil, 0.0, 1.0
	if vol <= 0 or type(vise.audio) ~= "table" or type(vise.audio.play_at) ~= "function" or type(vise.audio.stop) ~= "function" then return end
	local x, y, z = nat(N.CAM_COORD)
	if type(x) ~= "number" or type(y) ~= "number" or type(z) ~= "number" then return end
	local ok, id = pcall(vise.audio.play_at, "ZED_Sounds/HACKING.wav", x, y, z, { near = 500, far = 1000, volume = vol })
	if ok and audio_has_handle(id) then MUSIC.id = id HERE[#HERE + 1] = id else  end
end
local STEP = { id = nil :: any }
function Sound.puzzle_move(): ()
	audio_stop_handle(STEP.id)
	STEP.id = nil
	play_here("ZED_Sounds/HACKING_MOVEMENT.wav", math.clamp(tonumber(CFG.hacking_move_volume) or 0.5, 0.0, 1.0), STEP)
end
function Sound.puzzle_cancel(): ()
	play_here("ZED_Sounds/HACKING_CANCELED.wav", math.clamp(tonumber(CFG.hacking_cancel_volume) or 0.7, 0.0, 1.0))
end

local ALARM_SND = { id = nil :: any }

function Sound.spikes(x: number, y: number, z: number): ()
	local vol = math.clamp(tonumber(CFG.spikes_sound_volume) or 0.8, 0.0, 1.0)
	if vol <= 0 or type(vise.audio) ~= "table" or type(vise.audio.play_at) ~= "function" then return end
	hears(2.0)
	local ok, id = pcall(vise.audio.play_at, "ZED_Sounds/SPIKESTRIP.wav", x, y, z, { near = 30, far = 120, volume = vol })
	if ok and audio_has_handle(id) then audio_probe_add("ZED_Sounds/SPIKESTRIP.wav", id) else  end
end
function Sound.alarm_stop(): ()
	audio_stop_handle(ALARM_SND.id)
	ALARM_SND.id = nil
end
function Sound.alarm(x: number, y: number, z: number): ()
	if not CFG.drill_sound or type(vise.audio) ~= "table" then

		return
	end
	Sound.alarm_stop()
	local vol = math.clamp(CFG.alarm_sound_volume or 0.7, 0.0, 1.0)
	if vol <= 0 then return end
	for _, path in ipairs({ "ZED_Sounds/bank_zone.wav", "ZED_Sounds/bank-zone.wav" }) do
		if type(vise.audio.play_at) == "function" then
			hears(6.0)
			local ok, result = pcall(vise.audio.play_at, path, x, y, z, { near = 8, far = 90, volume = vol })
			if audio_has_handle(result) then
				ALARM_SND.id = result
				audio_probe_add(path, result)

				return
			end

			continue
		end
		if type(vise.audio.play) == "function" then
			local ok2, result2 = pcall(vise.audio.play, path)
			if audio_accepted(ok2, result2) then
				ALARM_SND.id = if audio_has_handle(result2) then result2 else nil

				return
			end
		end
	end

end

local HACK_SND = { id = nil :: any }
function Sound.hack_stop(): ()
	audio_stop_handle(HACK_SND.id)
	HACK_SND.id = nil
end
function Sound.hack(x: number, y: number, z: number): ()
	if not CFG.drill_sound or type(vise.audio) ~= "table" then return end
	Sound.hack_stop()
	local path = "ZED_Sounds/security_alarm.wav"
	local vol = math.clamp(CFG.hack_sound_volume or 0.6, 0.0, 1.0)
	if vol <= 0 then return end
	if type(vise.audio.play_at) == "function" then
		hears(7.0)
		local ok, result = pcall(vise.audio.play_at, path, x, y, z, { near = 4, far = 30, volume = vol })
		if audio_has_handle(result) then
			HACK_SND.id = result
			audio_probe_add(path, result)

			return
		end

		return
	end
	if type(vise.audio.play) == "function" then
		local ok2, result2 = pcall(vise.audio.play, path)
		if audio_accepted(ok2, result2) then
			HACK_SND.id = if audio_has_handle(result2) then result2 else nil

			return
		end
	end

end
Sound.TIMER = { played = false, id = nil :: any, vi = nil :: number? }
function Sound.timer_stop(): ()
	audio_stop_handle(Sound.TIMER.id)
	Sound.TIMER.id = nil
	Sound.TIMER.played = false
	Sound.TIMER.vi = nil
end
function Sound.timer(vi: number?, x: number?, y: number?, z: number?): ()
	if Sound.TIMER.played and Sound.TIMER.vi == vi then return end
	if not CFG.drill_sound or type(vise.audio) ~= "table" then return end
	if Sound.TIMER.played then Sound.timer_stop() end
	local vol = math.clamp(CFG.timer_sound_volume or 0.25, 0.0, 1.0)
	if vol <= 0 then Sound.TIMER.played = true; Sound.TIMER.vi = vi; return end
	local path = "ZED_Sounds/timer.wav"

	if type(vise.audio.play_at) == "function" and type(x) == "number"
		and type(y) == "number" and type(z) == "number" then
		hears(12.0)
		local ok3, result3 = pcall(vise.audio.play_at, path, x, y, z,
			{ near = 2, far = 35, volume = vol })
		if audio_has_handle(result3) then
			Sound.TIMER.id = result3
			Sound.TIMER.played, Sound.TIMER.vi = true, vi
			audio_probe_add(path, result3)

			return
		end
		Sound.TIMER.played, Sound.TIMER.vi = false, nil

		return
	end
	if type(vise.audio.play) == "function" then
		local ok, result = pcall(vise.audio.play, path)
		if audio_accepted(ok, result) then
			Sound.TIMER.id = if audio_has_handle(result) then result else nil
			Sound.TIMER.played, Sound.TIMER.vi = true, vi

			return
		end
		Sound.TIMER.played, Sound.TIMER.vi = false, nil

	end
end
local SUCCESS_SND = { pending = nil :: any }

function Sound.success_play(x: number?, y: number?, z: number?): ()
	if not CFG.drill_sound or type(vise.audio) ~= "table" then return end
	local vol = math.clamp(CFG.success_sound_volume or 0.25, 0.0, 1.0)
	if vol <= 0 then return end
	local path = "ZED_Sounds/success.wav"

	if type(vise.audio.play_at) == "function" and type(x) == "number"
		and type(y) == "number" and type(z) == "number" then
		hears(3.0)
		local ok3, result3 = pcall(vise.audio.play_at, path, x, y, z,
			{ near = 2, far = 35, volume = vol })
		if audio_has_handle(result3) then
			audio_probe_add(path, result3)

			return
		end

		return
	end
	if type(vise.audio.play) == "function" then
		local ok2, result2 = pcall(vise.audio.play, path)
		if audio_accepted(ok2, result2) then

			return
		end
	end

end

function Sound.success(x: number, y: number, z: number): ()
	SUCCESS_SND.pending = { x = x, y = y, z = z }
end

function Sound.success_flush(): ()
	local p = SUCCESS_SND.pending
	if not p then return end
	SUCCESS_SND.pending = nil
	Sound.success_play(p.x, p.y, p.z)
end

local VOICE = { on = {} :: { any }, wait = {} :: { any }, mouth = nil :: any, near = 3.0, far = 45.0 }
local function voice_place(cam: any, wall: number?): any
	local x, y, z = VOICE.mouth()
	if type(x) ~= "number" then return nil end
	local me = Core.player()
	local hx, hy, hz = nil :: any, nil :: any, nil :: any
	if me then hx, hy, hz = nat(N.GET_ENTITY_COORDS, me, true) end
	if type(hx) ~= "number" and cam then hx, hy, hz = cam[1], cam[2], cam[3] end
	local sx = wall and 2.0 * wall - x or x
	if type(hx) ~= "number" or not cam then return { sx, y, z } end
	local from_him = math.sqrt((x - hx) ^ 2 + (y - hy) ^ 2 + (z - hz) ^ 2)
	local d = wall and math.sqrt((sx - hx) ^ 2 + (y - hy) ^ 2 + (z - hz) ^ 2) or VOICE.near * (math.max(from_him, VOICE.near) / VOICE.near) ^ 1.2
	if wall then d += math.max(VOICE.far * 2.5 - d, 0.0) * math.clamp((from_him - 0.7 * VOICE.far) / (0.3 * VOICE.far), 0.0, 1.0) end
	local dx, dy, dz = sx - cam[1], y - cam[2], z - cam[3]
	local long = math.sqrt(dx * dx + dy * dy + dz * dz)
	if long < 0.05 then return { sx, y, z } end
	VOICE.d = from_him
	return { cam[1] + dx / long * d, cam[2] + dy / long * d, cam[3] + dz / long * d }
end
local function voice_start(q: any, cam: any): boolean
	local at = voice_place(cam, q.wall)
	if not at then return false end
	local path = "ZED_Sounds/" .. q.file
	local ok, id = pcall(vise.audio.play_at, path, at[1], at[2], at[3], { near = q.near, far = q.far, volume = math.clamp(q.volume, 0.0, 4.0) })
	if not ok or not audio_has_handle(id) then

		return false
	end
	VOICE.on[#VOICE.on + 1] = { id = id, wall = q.wall }
	return true
end
local function voice_stop(): ()
	for _, v in VOICE.on do pcall(vise.audio.stop, v.id) end
	VOICE.on, VOICE.wait = {}, {}
end
function Sound.voice(file: string, mouth: any, volume: number, walls: any, near: any, far: any): boolean
	if volume <= 0 or type(vise.audio) ~= "table" or type(vise.audio.play_at) ~= "function" then return false end
	voice_stop()
	VOICE.mouth = mouth
	VOICE.near = math.clamp(tonumber(near) or 3.0, 0.5, 100.0)
	VOICE.far = math.clamp(tonumber(far) or 45.0, VOICE.near + 5.0, 300.0)
	local cam = Sound.listener()
	if not voice_start({ file = file, near = VOICE.near, far = VOICE.near * (VOICE.far / VOICE.near) ^ 1.2, volume = volume }, cam) then return false end

	for _, w in walls or {} do
		VOICE.wait[#VOICE.wait + 1] = { file = string.gsub(file, "%.wav$", "") .. w.file .. ".wav", near = 4, far = VOICE.far * 2.5, volume = volume * w.loud, wall = w.x }
	end
	return true
end
Core.each_frame(function(_dt: number)
	if #VOICE.on == 0 then return end
	if type((VOICE.mouth())) ~= "number" then voice_stop() return end
	local cam = Sound.listener()
	for i = #VOICE.on, 1, -1 do
		local v = VOICE.on[i]
		local ok, on = pcall(vise.audio.playing, v.id)
		if not ok or on ~= true then table.remove(VOICE.on, i)
		else
			local at = voice_place(cam, v.wall)
			if at then pcall(vise.audio.move, v.id, at[1], at[2], at[3]) end
		end
	end
	local q = table.remove(VOICE.wait, 1)
	if q then voice_start(q, cam) end
end)

local RADIO = { on = nil :: any, last = 0, lengths = { 14.46792, 14.94279, 15.02050, 16.01292, 16.96683, 15.04667, 10.85029, 14.99721, 15.10121, 16.00475, 15.57992, 12.00900 } }
local function radio_now(): number?
	local watch = (vise :: any).perf
	if type(watch) ~= "table" or type(watch.now_ms) ~= "function" then return nil end
	local ok, t = pcall(watch.now_ms)
	return ok and type(t) == "number" and t / 1000.0 or nil
end
local function radio_first(rest: number): number
	local left, can = 0.0, {}
	for i = #RADIO.lengths, 1, -1 do
		left += RADIO.lengths[i]
		if left >= rest then can[#can + 1] = i end
	end
	if #can == 0 then return 1 end
	local i = can[math.random(#can)]
	if i == RADIO.last and #can > 1 then i = can[(table.find(can, i) or 1) % #can + 1] end
	return i
end
local function radio_place(R: any, cam: any): any
	local x, y, z = R.from()
	if type(x) ~= "number" then return nil end
	local me = Core.player()
	local hx, hy, hz = nil :: any, nil :: any, nil :: any
	if me then hx, hy, hz = nat(N.GET_ENTITY_COORDS, me, true) end
	if type(hx) ~= "number" or not cam then return { x, y, z } end
	local d = R.near * (math.max(math.sqrt((x - hx) ^ 2 + (y - hy) ^ 2 + (z - hz) ^ 2), R.near) / R.near) ^ 1.2
	local dx, dy, dz = x - cam[1], y - cam[2], z - cam[3]
	local long = math.sqrt(dx * dx + dy * dy + dz * dz)
	if long < 0.05 then return { x, y, z } end
	return { cam[1] + dx / long * d, cam[2] + dy / long * d, cam[3] + dz / long * d }
end
local function radio_piece(R: any, cam: any): boolean
	local at = radio_place(R, cam)
	if not at then return false end
	local path = string.format("ZED_Sounds/RADIO_RENZU_%02d.wav", R.i)
	local ok, id = pcall(vise.audio.play_at, path, at[1], at[2], at[3], { near = R.near, far = R.near * (R.far / R.near) ^ 1.2, volume = R.volume })
	if not ok or not audio_has_handle(id) then

		return false
	end
	R.ids[#R.ids + 1] = id
	return true
end
function Sound.radio_stop(): ()
	local R = RADIO.on
	RADIO.on = nil
	if R then for _, id in R.ids do pcall(vise.audio.stop, id) end end
end
function Sound.radio(from: any, volume: number, near: number, far: number, rest: number): boolean
	Sound.radio_stop()
	if volume <= 0 or type(vise.audio) ~= "table" or type(vise.audio.play_at) ~= "function" or type(vise.audio.stop) ~= "function" then return false end
	local R = { from = from, volume = math.clamp(volume, 0.0, 4.0), near = near, far = math.max(far, near + 5.0), ids = {}, t = 0.0, i = radio_first(rest) } :: any
	if not radio_piece(R, Sound.listener()) then return false end
	R.clock, RADIO.on, RADIO.last = radio_now(), R, R.i

	return true
end
function Sound.radio_plays(): boolean return RADIO.on ~= nil end
Core.each_frame(function(dt: number)
	local R = RADIO.on
	if not R then return end
	local now = R.clock and radio_now()
	if now then
		R.t += now - R.clock
		R.clock = now
	else R.t += dt end
	local cam = Sound.listener()
	local over = R.t - RADIO.lengths[R.i]
	if over >= 0 or #R.ids == 0 then
		R.i = R.i % #RADIO.lengths + 1
		R.t = over >= 0 and over < 0.1 and over or 0.0
		if not radio_piece(R, cam) then Sound.radio_stop() return end
	end
	local at = radio_place(R, cam)
	if not at then Sound.radio_stop() return end
	for i = #R.ids, 1, -1 do
		local ok, on = pcall(vise.audio.move, R.ids[i], at[1], at[2], at[3])
		if not ok or on ~= true then table.remove(R.ids, i) end
	end
end)

return Sound
