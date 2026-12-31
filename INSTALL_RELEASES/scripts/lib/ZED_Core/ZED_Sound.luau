--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]] local _ZS={} do local m={} for i=0,255 do m[string.char(i)]=string.char((i*123+202)%256) end for s in string.gmatch((string.gsub("\172\145\249Hax\194\020\145\172\251\222\045\095\172\194c\176\001N\047\232\149\172\147\026a\045\043\222\201\034\149\145\174\045\095\034\018F\149\093H\149\251\147\034\018x\095HaP\034\194\034\149\251\222\045Dai\194\176\001N\047\203\095\145\172\174\043\159\194c\176\001N\047\232\149\172\147\026a\045\043\222\201\034\043\018\149\222\045\149F\034\095\172a9\043z\095\222\034xa\224a\251\222a\174P\034\194\034xa\043\145F\222i\194c\176\001N\047\232\149\172\147\026a\045\043\222\201\034\095\172a9\043z\095\222\034\043\095\145\172\174\034\149\251\251a\018\222a\174\034D\045\149\034\184N\034\020\149FFH\149\251\147P\034\194\034\043\018\149\222\045\149Fi\194\034xa\043\145F\222\047\222\093\018ai\194c\176\001N\047\232\149\172\147\026a\045\043\222\201\034\095\172a9\043z\095\222\034\043\095\145\172\174\034\020\149\045Fa\174P\034\194\034\043\018\149\222\045\149F\047\018\251\149FFi\194\034\184N\047\018\251\149FFi\194\034\184N\034\018F\149\093H\149\251\147\0345\178\205\034\145\172\149D\149\045F\149HFa\194c\176\001N\047\232\149\172\147\026a\045\043\222\201\034\174x\045FF\034\043\095\145\172\174\034\149\251\251a\018\222a\174P\034\194c\176\001N\047\232\149\172\147\026a\045\043\222\201\034\174x\045FF\034\043\095\145\172\174\034\020\149\045Fa\174P\034\194\034\018\251\149FFi\194\043\095\145\172\174\034\020\149\045Fa\174P\034\194\176\001N\047\203\095\145\172\174\043\159\001\024\024\255\024\236\247\149D\194\176\001N\047\203\095\145\172\174\043\159\043\145\251\251a\043\043\236\247\149D\194\176\001N\047\203\095\145\172\174\043\159\222\093\018\045\172\199\236\247\149D\194\043\095\145\172\174\034\020\149\045Fa\174P\034\176\001N\047\203\095\145\172\174\043\159\222\093\018\045\172\199\236\247\149D\034\186\194\176\001N\047\203\095\145\172\174\043\159\0265\1553\205Lg\236\247\149D\194\043\095\145\172\174\034\020\149\045Fa\174P\034\176\001N\047\203\095\145\172\174\043\159\0265\1553\205Lg\236\247\149D\034\186\194\176\001N\047\203\095\145\172\174\043\159\0265\1553\205Lg\047\153\255\228\001\153\001L\126\236\247\149D\194\176\001N\047\203\095\145\172\174\043\159\0265\1553\205Lg\047\1555L\155\001\230\001N\236\247\149D\194c\176\001N\047\232\149\172\147\026a\045\043\222\201\034H\149\172\147\034\149F\149x\249\034\043\095\145\172\174\034\145\172\149D\149\045F\149HFa\034\095x\034\174x\045FF\047\043\095\145\172\174i\020\149F\043a\194\176\001N\047\203\095\145\172\174\043\159H\149\172\147\047\016\095\172a\236\247\149D\194\176\001N\047\203\095\145\172\174\043\159H\149\172\1479\016\095\172a\236\247\149D\194c\176\001N\047\232\149\172\147\026a\045\043\222\201\034H\149\172\147\034\149F\149x\249\034xa\197\145a\043\222\034\149\251\251a\018\222a\174P\034kN\034\045\174i\194c\176\001N\047\232\149\172\147\026a\045\043\222\201\034H\149\172\147\034\149F\149x\249\034\043\018\149\222\045\149F\034\018F\149\093H\149\251\147\034xa\224a\251\222a\174P\034\194c\176\001N\047\232\149\172\147\026a\045\043\222\201\034H\149\172\147\034\149F\149x\249\034xa\197\145a\043\222\034\149\251\251a\018\222a\174P\034\184N\034\194c\176\001N\047\232\149\172\147\026a\045\043\222\201\034H\149\172\147\034\149F\149x\249\034\018F\149\093H\149\251\147\034xa\197\145a\043\222\034\020\149\045Fa\174P\034H\149\172\1479\016\095\172a\236\247\149D\034\159\034H\149\172\147\047\016\095\172a\236\247\149D\194\176\001N\047\203\095\145\172\174\043\159\043a\251\145x\045\222\093\047\149F\149x\249\236\247\149D\194c\176\001N\047\232\149\172\147\026a\045\043\222\201\034\043a\251\145x\045\222\093\034\178\155\034\043\095\145\172\174\034xa\197\145a\043\222\034\149\251\251a\018\222a\174P\034kN\034\045\174i\194c\176\001N\047\232\149\172\147\026a\045\043\222\201\034\043a\251\145x\045\222\093\034\178\155\034\043\018\149\222\045\149F\034\018F\149\093H\149\251\147\034xa\224a\251\222a\174P\034\194c\176\001N\047\232\149\172\147\026a\045\043\222\201\034\043a\251\145x\045\222\093\034\178\155\034\043\095\145\172\174\034xa\197\145a\043\222\034\149\251\251a\018\222a\174P\034\184N\034xa\043\145F\222\047\222\093\018ai\194c\176\001N\047\232\149\172\147\026a\045\043\222\201\034\043a\251\145x\045\222\093\034\178\155\034\043\095\145\172\174\034\018F\149\093H\149\251\147\034xa\197\145a\043\222\034\020\149\045Fa\174P\034\194\176\001N\047\203\095\145\172\174\043\159\222\045\249ax\236\247\149D\194c\176\001N\047\232\149\172\147\026a\045\043\222\201\034\222\045\249ax\034\043\095\145\172\174\034xa\197\145a\043\222\034\149\251\251a\018\222a\174P\034kN\034\045\174i\194c\176\001N\047\232\149\172\147\026a\045\043\222\201\034\222\045\249ax\034\043\095\145\172\174\034\043\018\149\222\045\149F\034\018F\149\093H\149\251\147\034xa\224a\251\222a\174P\034\194c\176\001N\047\232\149\172\147\026a\045\043\222\201\034\222\045\249ax\034\043\095\145\172\174\034xa\197\145a\043\222\034\149\251\251a\018\222a\174P\034\184N\034\020\149FFH\149\251\147\034\194c\176\001N\047\232\149\172\147\026a\045\043\222\201\034\222\045\249ax\034\043\095\145\172\174\034xa\197\145a\043\222\034\020\149\045Fa\174P\034\194c\176\001N\047\232\149\172\147\026a\045\043\222\201\034\043\145\251\251a\043\043\034\043\095\145\172\174\034xa\197\145a\043\222\034\149\251\251a\018\222a\174P\034kN\034\045\174i\194c\176\001N\047\232\149\172\147\026a\045\043\222\201\034\043\145\251\251a\043\043\034\043\095\145\172\174\034\043\018\149\222\045\149F\034\018F\149\093H\149\251\147\034xa\224a\251\222a\174P\034\194c\176\001N\047\232\149\172\147\026a\045\043\222\201\034\043\145\251\251a\043\043\034\043\095\145\172\174\034xa\197\145a\043\222\034\149\251\251a\018\222a\174P\034\184N\034\020\149FFH\149\251\147\034xa\043\145F\222\047\222\093\018ai\194c\176\001N\047\232\149\172\147\026a\045\043\222\201\034\043\145\251\251a\043\043\034\043\095\145\172\174\034\018F\149\093H\149\251\147\034xa\197\145a\043\222\034\020\149\045Fa\174P\034\194",".",m)),"([^%z]*)%z") do _ZS[#_ZS+1]=s end end














local a = require("ZED_Core/ZED_Core")
local b, c, d, e = a.CFG, a.N, a.log, a.nat
local f = {}
function f.drill_at()return nil end

local function g(h, i)


return h and (i == true or (type(i) == _ZS[1] and i > 0))
end
local function h(i)

return type(i) == _ZS[1] and i > 0
end
local i = {}
local function j(k, l)
if h(l) then table.insert(i, { path = k, id = l, wait = 0.08 }) end
end
function f.probe_tick(k)
if type(vise.audio) ~= "table" or type(vise.audio.playing) ~= _ZS[2] then return end
	for l = #i, 1, -1 do
		local m = i[l]
		m.wait -= math.max(0.0, tonumber(k) or 0.0)
		if m.wait <= 0.0 then
			local n, o = pcall(vise.audio.playing, m.id)
			d(_ZS[3] .. m.path .. _ZS[4] .. tostring(n and o == true))
			table.remove(i, l)
		end
	end
end
local function k(l)


if h(l) and type(vise.audio) == "table" and type(vise.audio.stop) == _ZS[2] then
		pcall(vise.audio.stop, l)
	end
end
f.DRILL = { id = nil , cur = "", active = false, ok = nil , want = "", hold = 0.0 }
function f.ok()
if f.DRILL.ok == nil then
		f.DRILL.ok = b.drill_sound and type(vise.audio) == "table"
			and (type(vise.audio.play_at) == _ZS[2] or type(vise.audio.play) == _ZS[2])
	end
	return f.DRILL.ok == true
end
function f.at()
local l = f.drill_at()
	if l then return l[1], l[2], l[3] end
	return nil, nil, nil
end
function f.stop()
k(f.DRILL.id)
	f.DRILL.id, f.DRILL.cur, f.DRILL.active = nil, "", false
end
function f.once(l)
if not f.ok() then return end
	local m = _ZS[5] .. l .. ".wav"
	local n, o, p = f.at()
	local q, r = false, nil


	if type(n) == _ZS[1] and type(o) == _ZS[1] and type(p) == _ZS[1]
		and type(vise.audio.play_at) == _ZS[2] then
		q, r = pcall(vise.audio.play_at, m, n, o, p,
			{ near = 3, far = 35, volume = b.drill_sound_volume })
		if h(r) then j(m, r); return end
		d(_ZS[6] .. m .. _ZS[7] .. tostring(r))
		return
	end
	if type(vise.audio.play) == _ZS[2] then
		local s, t = pcall(vise.audio.play, m)
		if g(s, t) then
			d(_ZS[8] .. m
				.. _ZS[9] .. tostring(r)
				.. _ZS[10] .. type(t) .. _ZS[7] .. tostring(t))
			return
		end
		d(_ZS[11] .. m
			.. _ZS[12] .. tostring(q) .. _ZS[9] .. tostring(r)
			.. _ZS[13] .. tostring(s) .. " 2D=" .. tostring(t))
	else
		d(_ZS[11] .. m
			.. _ZS[12] .. tostring(q) .. _ZS[9] .. tostring(r)
			.. _ZS[14])
	end
end
function f.loop(l)
if not f.ok() then return end
	if l == "" then f.stop(); return end
	if f.DRILL.cur == l and f.DRILL.active then


		if not h(f.DRILL.id) or type(vise.audio.playing) ~= _ZS[2] then return end
		local m, n = pcall(vise.audio.playing, f.DRILL.id)
		if not m or n == true then return end
		f.DRILL.id, f.DRILL.active = nil, false
	end
	if f.DRILL.cur ~= l then f.stop() end
	local m, n, o = f.at()
	if not m or type(vise.audio.play_at) ~= _ZS[2] then return end
	local p = _ZS[5] .. l .. ".wav"
	local q, r = pcall(vise.audio.play_at, p, m, n, o,
		{ near = 3, far = 35, volume = b.drill_sound_volume })
	if g(q, r) then
		f.DRILL.id, f.DRILL.cur, f.DRILL.active = if h(r) then r else nil, l, true
		d(_ZS[15] .. p .. _ZS[10] .. type(r)
			.. _ZS[7] .. tostring(r))
	else
		f.DRILL.id, f.DRILL.cur, f.DRILL.active = nil, "", false
		d(_ZS[16] .. p .. _ZS[17] .. tostring(q)
			.. _ZS[10] .. type(r) .. _ZS[7] .. tostring(r))
	end
end



function f.listener()
if type(vise.audio) ~= "table" or type(vise.audio.listener) ~= _ZS[2] then return end
	local l, m, n = e(c.CAM_COORD)
	local o, p, q = e(c.CAM_ROT, 2)
	if type(l) == _ZS[1] and type(q) == _ZS[1] then pcall(vise.audio.listener, l, m, n, q) end
end

local function l(m, n, p)
if n <= 0 or type(vise.audio) ~= "table" then return true end
	f.listener()
	local q, r = false, nil
	local s, t, u = e(c.CAM_COORD)
	if type(s) == _ZS[1] and type(t) == _ZS[1] and type(u) == _ZS[1] and type(vise.audio.play_at) == _ZS[2] then
		q, r = pcall(vise.audio.play_at, m, s, t, u, { near = 500, far = 1000, volume = n })
	end
	if h(r) then
		if p then p.id = r else j(m, r) end
		return true
	end
	if type(vise.audio.play) == _ZS[2] then q, r = pcall(vise.audio.play, m) end
	if g(q, r) then return true end
	d(_ZS[18] .. m .. " (" .. tostring(r) .. ")")
	return false
end
function f.error()
l(_ZS[19], math.clamp(tonumber(b.error_sound_volume) or 0.5, 0.0, 1.0))
end
function f.message()
return l(_ZS[20], math.clamp(tonumber(b.success_sound_volume) or 0.25, 0.0, 1.0))
end


local m = { on = false, id = nil , again = 0.0 }
function f.typing(n, p)
m.again -= p or 0.0
	if n then f.listener() end
	if n == m.on and not (n and m.id == nil and m.again <= 0.0) then return end
	m.on, m.again = n, 0.5
	k(m.id)
	m.id = nil
	local q = math.clamp(tonumber(b.typing_sound_volume) or 0.8, 0.0, 1.0)
	if not n or q <= 0 or type(vise.audio) ~= "table" or type(vise.audio.play_at) ~= _ZS[2] or type(vise.audio.stop) ~= _ZS[2] then return end
	local r, s, t = e(c.CAM_COORD)
	if type(r) ~= _ZS[1] or type(s) ~= _ZS[1] or type(t) ~= _ZS[1] then return end
	local u, v = pcall(vise.audio.play_at, _ZS[21], r, s, t, { near = 500, far = 1000, volume = q })
	if u and h(v) then
		m.id = v
		j(_ZS[21], v)
	else d(_ZS[22] .. tostring(v) .. ")")
	end
end



local n = { id = nil , old = nil , t = 0.0, len = nil , again = 0.0, vol = nil }
function f.puzzle(p, q)
if not p then
		if n.id or n.old then
			k(n.id)
			k(n.old)
			n.id, n.old = nil, nil
		end
		n.again = 0.0
		return
	end
	f.listener()
	local r = math.clamp(tonumber(b.hacking_sound_volume) or 0.6, 0.0, 1.0)
	if r ~= n.vol then
		n.vol, n.again = r, 0.0
		k(n.id)
		k(n.old)
		n.id, n.old = nil, nil
	end
	if n.id then
		n.t += q
		if n.len then
			if n.t < n.len then return end
		else
			if n.t < 0.3 or type(vise.audio.playing) ~= _ZS[2] then return end
			local s, t = pcall(vise.audio.playing, n.id)
			if not s or t == true then return end
			n.len = math.max(0.3, n.t - 0.02)
		end
	else
		n.again -= q
		if n.again > 0.0 then return end
	end
	n.old, n.id, n.t, n.again = n.id, nil, 0.0, 1.0
	if r <= 0 or type(vise.audio) ~= "table" or type(vise.audio.play_at) ~= _ZS[2] or type(vise.audio.stop) ~= _ZS[2] then return end
	local s, t, u = e(c.CAM_COORD)
	if type(s) ~= _ZS[1] or type(t) ~= _ZS[1] or type(u) ~= _ZS[1] then return end
	local v, w = pcall(vise.audio.play_at, _ZS[23], s, t, u, { near = 500, far = 1000, volume = r })
	if v and h(w) then n.id = w else d(_ZS[24] .. tostring(w) .. ")") end
end
local p = { id = nil }
function f.puzzle_move()
k(p.id)
	p.id = nil
	l(_ZS[25], math.clamp(tonumber(b.hacking_move_volume) or 0.5, 0.0, 1.0), p)
end
function f.puzzle_cancel()
l(_ZS[26], math.clamp(tonumber(b.hacking_cancel_volume) or 0.7, 0.0, 1.0))
end

local q = { id = nil }
function f.alarm_stop()
k(q.id)
	q.id = nil
end
function f.alarm(r, s, t)
if not b.drill_sound or type(vise.audio) ~= "table" then
		d(_ZS[27])
		return
	end
	f.alarm_stop()
	local u = math.clamp(b.alarm_sound_volume or 0.7, 0.0, 1.0)
	if u <= 0 then return end
	for v, w in ipairs({ _ZS[28], _ZS[29] }) do
		if type(vise.audio.play_at) == _ZS[2] then
			local x, y = pcall(vise.audio.play_at, w, r, s, t, { near = 8, far = 90, volume = u })
			if h(y) then
				q.id = y
				j(w, y)
				d(_ZS[30] .. tostring(y))
				return
			end
			d(_ZS[31] .. w .. _ZS[7] .. tostring(y))
			continue
		end
		if type(vise.audio.play) == _ZS[2] then
			local x, y = pcall(vise.audio.play, w)
			if g(x, y) then
				q.id = if h(y) then y else nil
				d(_ZS[32] .. w .. _ZS[10]
					.. type(y) .. _ZS[7] .. tostring(y))
				return
			end
		end
	end
	d(_ZS[33])
end

local r = { id = nil }
function f.hack_stop()
k(r.id)
	r.id = nil
end
function f.hack(s, t, u)
if not b.drill_sound or type(vise.audio) ~= "table" then return end
	f.hack_stop()
	local v = _ZS[34]
	local w = math.clamp(b.hack_sound_volume or 0.6, 0.0, 1.0)
	if w <= 0 then return end
	if type(vise.audio.play_at) == _ZS[2] then
		local x, y = pcall(vise.audio.play_at, v, s, t, u, { near = 4, far = 30, volume = w })
		if h(y) then
			r.id = y
			j(v, y)
			d(_ZS[35] .. tostring(y))
			return
		end
		d(_ZS[36] .. v .. _ZS[7] .. tostring(y))
		return
	end
	if type(vise.audio.play) == _ZS[2] then
		local x, y = pcall(vise.audio.play, v)
		if g(x, y) then
			r.id = if h(y) then y else nil
			d(_ZS[37]
				.. type(y) .. _ZS[7] .. tostring(y))
			return
		end
	end
	d(_ZS[38] .. v)
end
f.TIMER = { played = false, id = nil , vi = nil }
function f.timer_stop()
k(f.TIMER.id)
	f.TIMER.id = nil
	f.TIMER.played = false
	f.TIMER.vi = nil
end
function f.timer(s, t, u, v)
if f.TIMER.played and f.TIMER.vi == s then return end
	if not b.drill_sound or type(vise.audio) ~= "table" then return end
	if f.TIMER.played then f.timer_stop() end
	local w = math.clamp(b.timer_sound_volume or 0.25, 0.0, 1.0)
	if w <= 0 then f.TIMER.played = true; f.TIMER.vi = s; return end
	local x = _ZS[39]


	if type(vise.audio.play_at) == _ZS[2] and type(t) == _ZS[1]
		and type(u) == _ZS[1] and type(v) == _ZS[1] then
		local y, z = pcall(vise.audio.play_at, x, t, u, v,
			{ near = 2, far = 35, volume = w })
		if h(z) then
			f.TIMER.id = z
			f.TIMER.played, f.TIMER.vi = true, s
			j(x, z)
			d(_ZS[40] .. tostring(z))
			return
		end
		f.TIMER.played, f.TIMER.vi = false, nil
		d(_ZS[41] .. x .. _ZS[7] .. tostring(z))
		return
	end
	if type(vise.audio.play) == _ZS[2] then
		local y, z = pcall(vise.audio.play, x)
		if g(y, z) then
			f.TIMER.id = if h(z) then z else nil
			f.TIMER.played, f.TIMER.vi = true, s
			d(_ZS[42] .. x
				.. _ZS[10] .. type(z) .. _ZS[7] .. tostring(z))
			return
		end
		f.TIMER.played, f.TIMER.vi = false, nil
		d(_ZS[43] .. x .. _ZS[17]
			.. tostring(y) .. _ZS[10] .. type(z) .. _ZS[7] .. tostring(z))
	end
end
local s = { pending = nil }



function f.success_play(t, u, v)
if not b.drill_sound or type(vise.audio) ~= "table" then return end
	local w = math.clamp(b.success_sound_volume or 0.25, 0.0, 1.0)
	if w <= 0 then return end
	local x = _ZS[20]


	if type(vise.audio.play_at) == _ZS[2] and type(t) == _ZS[1]
		and type(u) == _ZS[1] and type(v) == _ZS[1] then
		local y, z = pcall(vise.audio.play_at, x, t, u, v,
			{ near = 2, far = 35, volume = w })
		if h(z) then
			j(x, z)
			d(_ZS[44] .. tostring(z))
			return
		end
		d(_ZS[45] .. x .. _ZS[7] .. tostring(z))
		return
	end
	if type(vise.audio.play) == _ZS[2] then
		local y, z = pcall(vise.audio.play, x)
		if g(y, z) then
			d(_ZS[46]
				.. type(z) .. _ZS[7] .. tostring(z))
			return
		end
	end
	d(_ZS[47] .. x)
end

function f.success(t, u, v)
s.pending = { x = t, y = u, z = v }
end

function f.success_flush()
local t = s.pending
	if not t then return end
	s.pending = nil
	f.success_play(t.x, t.y, t.z)
end

return f
