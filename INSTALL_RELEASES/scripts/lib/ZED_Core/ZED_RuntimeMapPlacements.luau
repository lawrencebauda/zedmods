--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]] local _ZS={} do local m={} for i=0,255 do m[string.char(i)]=string.char((i*95+175)%256) end for s in string.gmatch((string.gsub("\034\174\255UU\061\042\034\096\185\042PM\131\166\255O\029\010k\047\021\064\161\010\047\010\215\223\134\029\010kU\047\045\142\161\1962Jk\244\047\188\231\010\047\231\142\188\047Jk\047\188\091\142\029\188\163\047\091\231\010\047\250\161\134\091\188\047\188\091\142v\047\134\161\047\223\250\029\188\250\134\091O\029\010k\047\021\064\161\010\047\010\215\223\134\029\010kU\047\045\142\161\1962Jk\244\047\188\204\010\161\010\047\204c\064\188\010k\163\047\204\029\250\134\188\010\029\188\128k\029\134\153\010\029\188\0478\134\091\231k\029\1428\134\161H\047\039k\010\188\223\1428\161\047J\225\031\169\002\198\163\047\231\010c\134\204\064\223\091\010\029\047\039k\010\188\223\1428\161\047J\225\031\169\002\198O\161\250\002\045\010\029O\034\174\255UUM\131\166\255P\174\139\139P\034\096\139\166\201\166\042\061O\034\174\255UUM\131\166\255P\061\042\034\096\185\042P\034\096\139\166\201\166\042\061O\134\252\093\163\250\252\093B\209\045O\029\010kB\021\064\161\010\047\142\029\029\134\153\142c\047\045c\134\161\196U\047\045\142\161\1962Jk\047\231\134kk\010\161\047\204\142k\010\161\204\0102J\225\093\169\188\047\039\188\142\002\010\047\045c\134\223\198O\029\010kB\021\064\161\010\047\142\029\029\134\153\142c\047\045c\134\161\196U\047\045\142\161\1962Jk\047\153\134\188\134\045c\010\047\204v\204c\0102Jk\128Jk\047\204\142k\010\161\204\0102J\225\093\169\188\047\039\188\142\002\010\047\045c\134\223\198O\029\010kB\021\064\161\010\047\142\029\029\134\153\142c\047\045c\134\161\196\047\204\064\002\223c\010\091\010U\047\045\142\161\1962Jk\047\204v\204c\010\1882Jk\244\047\045c\134\223\047\231\142\161kc\010\047\029\010\091\142\134\161\010kO\029\010kB\021\064\161\010\047\045c\134\161\196\047\188\091\142\029\091\010kU\047\045\142\161\1962Jk\047\029\010\002\142\134\161\134\161H2J\225\093\169\188O\029\010kB\021\064\161\010\047\045c\134\161\196U\047\045\142\161\1962Jk\047\231\134kk\010\161\047\029\010\002\142\134\161\134\161H2J\225\093\169\188\047\204\142k\010\161\204\0102J\225\093\169\188\047\039\188\142\002\010\047\045c\134\223\198O\029\010kB\021\064\161\010\047\045c\134\161\196U\047\045\142\161\1962Jk\047\153\134\188\134\045c\010\047\029\010\002\142\134\161\134\161H2J\225\093\169\188\047\204\142k\010\161\204\0102J\225\093\169\188\047\039\188\142\002\010\047\045c\134\223\198O\204c\010\142\161B\250\223U\047\045\142\161\196\047O\047\134\188\047\029\064\045\045\010k\047\142H\142\134\161\163\047\091\231\010\047\250\161\134\091\188\047\064\169\047\091\231\010\047\091\134\002\010\047\045\010\169\064\029\010\047c\010\142\153\010\047\064\161\047\091\231\010\134\029\047\0648\161O\002\250c\091\134P\021\064\161\010O\045\142\161\196\047\029\010\188\223\064\161\188\010\047\091\029\142\161\188\169\010\029\029\010k\047\134\161\091\064\047\029\010kB\021\064\161\010\047\188\091\142\091\010\244\047\045\142\161\1962Jk\047\204\029\250\134\188\010\029P\188\223\1428\161P\134\161P\169c\134H\231\0912J\188\047\231\010c\134\204\064\223\091\010\029P\142\204\091\134\153\0102J\188O\029\010k\047\021\064\161\010U\047O\0478\142\188\047\161\064\091\047\002\142k\010U\047O\029\010k\047\021\064\161\010U\047J\188\047Jk\163\047\029\142k\134\250\188\047J\225\031\169\047\002\163\047c\134\169\010\091\134\002\010\047J\225\190\169\047\188O\029\010k\047\021\064\161\010U\047\161\064\047\161\142\002\010\047\091\010\215\091U\047O\034\174\255UUPM\131\166\255P\220\042\123P\123\042\247\123PM\150P\007\174\220\007O\134\252\093\163\250\252\093B\209O\204\134\029\204c\010O\034\174\255UUM\131\166\255P\174\139\139P\201\096\061P\061\174\139\166\026\220O\250\252\093\163\153\252\163\169\252\093\163\045B\209\134\252\093O\029\010k\047\021\064\161\010U\047\045\134H\047\045\142\161\196\163\047\204\134\029\204c\010\047Jk\163\047\029\142k\134\250\188\047J\225\031\169\047\002OM\134H\047\096\161\010\047\029\010k\047\021\064\161\010U\047\161\142\091\134\153\010\047\029\142k\134\250\188\047\045c\134\223\0478\142\188\047\161\064\091\047\204\029\010\142\091\010kU\047O\029\010k\047\021\064\161\010U\047\045\134H\047\045\142\161\196\163\047\134\091\047\188\091\142v\188\0478\231\134c\010\047\188\231\010\047\134\188\0478\142\161\091\010k\047\161\010\142\029\047\091\231\010\047\045\142\161\196O\034\174\255UUh\042\123PM\131\166\255P\236\096\096\061\139\220O\134\252\093B\209\153\252O\029\010k\047\021\064\161\010U\047\045\134H\047\045\142\161\196\163\047\204\134\029\204c\010\047O\047\134\188\047\064\161\047\091\231\010\047\002\142\223O\047\134\188\047\193\096\123\047\064\161\047\091\231\010\047\002\142\223OM\134H\047\096\161\010U\047\142\047\161\0108\047\142c\142\029\002\0478\231\134c\010\047\091\231\010\047\250\161\134\091\188\047\064\169\047\091\231\010\047c\142\188\091\047\064\161\010\047c\010\142\153\010\163\047\161\0108\047\064\161\010\188\047\142\029\010\047\188\010\161\091OM\134H\047\096\161\010\047k\134\188\223\142\091\204\231\010k\047\091\231\029\064\250H\231\0475\042\139\047\029\010kB\021\064\161\010\047c\134\169\010\204v\204c\010U\047\134k2Jk\047\204\010\161\091\029\0102\039J\225\190\169\163\047J\225\190\169\198\047\029\142k\134\250\1882J\225\190\169\047c\134\169\010\091\134\002\0102J\225\190\169O",".",m)),"([^%z]*)%z") do _ZS[#_ZS+1]=s end end

































































local a = require("ZED_Core/ZED_Core")
local b = require("ZED_Core/ZED_Hud")
local c = require("ZED_Core/ZED_DeathSquad")
local d = require("ZED_Core/ZED_ESP")

return function()
 local e, f = a.CFG, a.log
 local g, h, i, j = b.LOOK, b.TEXT, a.VAULTS, a.SLOW
function j.response_clear(k)
	local l = j.heist.responses[k]
	if not l then return end
	j.heist.responses[k] = nil
	c.delete(l)
end

function j.response_retire(k)
	local l = j.heist.responses[k]
	if not l then return end
	if j.heist.zones[k] then j.response_clear(k) return end
	j.heist.responses[k] = nil
	l.blips = l.blips or {}
	j.heist.zones[k] = l
	j.zone_retire(k)
end
function j.response_make(k)
	if not i[k] then return end


	local l = j.heist.responses[k]
	if l then return l end
	local m, n, o, p = j.redzone_coords(k)
	local q = { i = k, x = m, y = n, z = o, r = p, left = e.red_zone_seconds,
		spawn_cooldown = 0.0, dispatch_destinations = {}, officers = {}, cruisers = {}, cops = {} }
	j.heist.responses[k] = q
	return q
end
function j.zone_retire(k)
	local l = j.heist.zones[k]
	if not l or l.retreating then return end
	l.retreating = true
	l.retreat_elapsed = 0.0
	c.withdraw(l)
	for m, n in ipairs(l.blips or {}) do
		local o = buffer.create(4)
		buffer.writei32(o, 0, n)
		pcall(vise.native.call, _ZS[1], "buf->", o)
	end
	table.clear(l.blips)
	local m = tonumber(a.nat(a.N.GET_WANTED, j.ped)) or 0
	if m > 0 then f(string.format(_ZS[2], k, m)) return end
	f(string.format(_ZS[3],
		k, tonumber(e.zone_cruiser_despawn_distance) or 175.0, tonumber(e.zone_despawn_distance) or 450.0))
end
function j.zone_clear(k)
	for l, m in pairs(j.heist.zones) do
		if not k or l == k then
			c.delete(m)
			j.heist.zones[l] = nil
		end
	end
	if not k then
		for l in pairs(j.heist.responses) do j.response_clear(l) end
		d.units_clear()
	end
end
function j.redzone_coords(k)
	local l = i[k]
	local m, n, o, p = l and l.door.x or 0, l and l.door.y or 0, l and l.door.z or 0, e.bank_radius
	if l and l.area and #l.area >= 3 then
		m, n, p = 0, 0, 0
		for q, r in ipairs(l.area) do m += r.x / #l.area; n += r.y / #l.area end
		for q, r in ipairs(l.area) do p = math.max(p, math.sqrt((r.x - m) ^ 2 + (r.y - n) ^ 2)) end
	end
	local q = e.redzone_banks and e.redzone_banks[k]
	if type(q) == "table" then
		m = q.x or m; n = q.y or n; o = q.z or o; p = q.r or p
	end
	return m, n, o, p
end




local k = 0xB946AEF0
local function l(m, n)
if not m or type(m.blips) ~= "table" then return false end
	local o = false
	for p, q in ipairs(m.blips) do
		if type(q) == _ZS[4] and q > 0 then
			local r = n and _ZS[5] or _ZS[6]
			local s, t = pcall(vise.native.call, r, _ZS[7], q, k)
			o = o or (s and t ~= false)
		end
	end
	m.blip_hidden = n
	return o
end

function j.zone_appear_blink(m, n)
	if not m or m.appear_blink_done or not m.appear_blink_active then return end
	m.appear_blink_elapsed = (m.appear_blink_elapsed or 0.0) + math.max(0.0, tonumber(n) or 0.0)
	local o = math.max(0.08, tonumber(e.zone_appear_blink_speed) or 0.20)
	local p = math.max(0, math.floor(tonumber(e.zone_appear_blink_count) or 2))
	if p == 0 then m.appear_blink_active = false; m.appear_blink_done = true; return end
	while m.appear_blink_active and m.appear_blink_elapsed >= o do
		m.appear_blink_elapsed -= o
		if not m.appear_blink_hidden then
			l(m, true)
			m.appear_blink_hidden = true
			f(string.format(_ZS[8], m.i, o))
		else
			l(m, false)
			m.appear_blink_hidden = false
			m.appear_blink_cycles = (m.appear_blink_cycles or 0) + 1
			f(string.format(_ZS[9], m.i, m.appear_blink_cycles, p, o))
			if m.appear_blink_cycles >= p then
				m.appear_blink_active = false
				m.appear_blink_done = true
				f(string.format(_ZS[10], m.i, p))
			end
		end
	end
end


function j.zone_blink(m, n)
	if not m or type(m.left) ~= _ZS[4] then return end
	local o = math.max(0.0, tonumber(e.zone_blink_start) or 4.0)
	if m.left > o then
		m.blink_started = false
		m.blink_elapsed = 0.0
		return
	end
	if not m.blink_started then
		m.blink_started = true
		m.blink_elapsed = 0.0
		m.blink_hidden = false
		f(string.format(_ZS[11], m.i, m.left))
	end
	m.blink_elapsed = (m.blink_elapsed or 0.0) + math.max(0.0, tonumber(n) or 0.0)
	local p = m.left <= 2.0
	local q = p
		and math.max(0.08, tonumber(e.zone_blink_urgent_speed) or 0.12)
		or math.max(0.08, tonumber(e.zone_blink_speed) or 0.35)
	if m.blink_elapsed < q then return end
	m.blink_elapsed -= q
	if not m.blink_hidden then
		l(m, true)
		m.blink_hidden = true
		f(string.format(_ZS[12], m.i, m.left, q))
	else
		l(m, false)
		m.blink_hidden = false
		f(string.format(_ZS[13], m.i, m.left, q))
	end
end

function j.zone_make(m)
	local n = i[m]
	if not n or e.red_zone_seconds <= 0 then return end


	local o = j.heist.zones[m]
	if o and o.retreating then

		if j.heist.zones[m + 1000] then j.zone_clear(m + 1000) end
		j.heist.zones[m + 1000], j.heist.zones[m] = o, nil
		f(_ZS[14] .. m .. _ZS[15])
	elseif o then
		return o
	end



	local p = j.heist.responses[m]
	if p then j.heist.responses[m] = nil end
	j.zone_clear(if j.fixed(_ZS[16]) then m else nil)
	local q, r, s, t = j.redzone_coords(m)
	local u = { i = m, x = q, y = r, z = s, r = t, left = e.red_zone_seconds, armed = false, triggered = false,
		blips = {} , dispatch_destinations = p and p.dispatch_destinations or {},
		officers = p and p.officers or {},
		cruisers = p and p.cruisers or {},
		cops = p and p.cops or {},
		spawn_state = p and p.spawn_state or nil,
		spawn_cooldown = p and p.spawn_cooldown or 0.0,
		spawn_angle = p and p.spawn_angle or 0.0,
		helicopter = p and p.helicopter or nil,
		wrecks = p and p.wrecks or nil,
		wreck_seen = p and p.wreck_seen or nil,
		helicopter_cooldown = p and p.helicopter_cooldown or 0.0 }
	if p then
		f(string.format(_ZS[17],
			m, tostring(u.spawn_state ~= nil), tostring(u.helicopter ~= nil)))
	end
	local function v(w, x, y)
		if not x or type(y) ~= _ZS[4] or y == 0 then
			f(_ZS[18] .. w .. _ZS[19] .. tostring(y))
			return
		end
		table.insert(u.blips, y)
		f(string.format(_ZS[20], w, y, t, u.left))

		if not j.zone_key then
			local z, A, B = pcall(function() return vise.gameui.text_key(h.zone_name) end)
			if z and type(A) == _ZS[4] then
				j.zone_key = A
			else
				f(_ZS[21] .. tostring(if z then B else A))
			end
		end
		if j.zone_key then
			pcall(vise.native.call, _ZS[22], _ZS[23], y, j.zone_key)
		end
	end


	u.show = function()
		v(_ZS[24], pcall(vise.native.call, _ZS[25], _ZS[26], g.zone_style, q, r, s, t, false))
	end
	u.show()

	u.appear_blink_active = (tonumber(e.zone_appear_blink_count) or 2) > 0
	u.appear_blink_done = not u.appear_blink_active
	u.appear_blink_elapsed, u.appear_blink_hidden, u.appear_blink_cycles = 0.0, false, 0

	u.flip_t, u.blink_hidden = 0, false
	u.patrol_t = e.zone_patrol_refresh or 6.0
	u.spawn_cooldown = 0.0
	j.heist.zones[m] = u
	if j.save_heat then j.save_heat() end
end


local function m(n)
local o, p = pcall(vise.native.call, _ZS[25], _ZS[26], g.zone_style, n.x, n.y, n.z, n.r, false)
	if o and type(p) == _ZS[4] and p ~= 0 then
		table.insert(n.blips, p)
		f(string.format(_ZS[27], p, n.r))
		if not j.zone_key then
			local q, r = pcall(function() return vise.gameui.text_key(h.zone_name) end)
			if q and type(r) == _ZS[4] then j.zone_key = r end
		end
		if j.zone_key then pcall(vise.native.call, _ZS[22], _ZS[23], p, j.zone_key) end
	else
		f(_ZS[28] .. tostring(p))
	end
end


function j.zone_big_tick(n, o, p, q, r)
local s = math.max(1.0, tonumber(e.zone_blink_start) or 4.0) + 0.5
	if e.zone_big_hold ~= false and n.left < s and not n.blink_started and q > 0 and (o - n.x) ^ 2 + (p - n.y) ^ 2 <= 300.0 * 300.0 then
		if not n.held then
			n.held = true
			f(_ZS[29])
		end
		n.left = s
	end
	n.circle_t = (n.circle_t or 0.0) + r
	if n.circle_t < 1.0 or not n.appear_blink_done or n.blink_started then return end
	n.circle_t = 0.0
	local t = n.blips[1]
	local u, v, w = false, nil , nil
if t then u, v, w = pcall(vise.native.call, _ZS[30], _ZS[31], t) end
	local x = u and type(v) == _ZS[4] and (v ~= 0 or w ~= 0)
	if x ~= n.circle_there then
		n.circle_there = x
		f(_ZS[32] .. tostring(t) .. (x and _ZS[33] or _ZS[34]))
	end
	if not x and (n.circle_new or 0) < 3 then
		n.circle_new = (n.circle_new or 0) + 1
		if t then
			local y = buffer.create(4)
			buffer.writei32(y, 0, t)
			pcall(vise.native.call, _ZS[1], "buf->", y)
		end
		table.clear(n.blips)
		m(n)
	end
end




function j.zone_make_at(n, o, p, q, r, s, t)
	if e.red_zone_seconds <= 0 then return nil end
	local u = j.heist.zones[n]
	if u and u.retreating then
		if c.after_her(u) or u.hunt == true then
			u.hunt, u.hunt_clear = true, 0.0
			return u
		end

		if j.heist.zones[n + 1000] then j.zone_clear(n + 1000) end
		j.heist.zones[n + 1000], j.heist.zones[n] = u, nil
		u.no_more = true
		f(_ZS[35])
	elseif u then
		return u
	end
	local v = {
		i = n, x = o, y = p, z = q, r = r,
		left = e.red_zone_seconds, armed = false, triggered = false,
		big_one = true, blips = {}, dispatch_destinations = {},
		officers = {}, cruisers = {}, cops = {}, spawn_state = nil,
		spawn_cooldown = 0.0, spawn_angle = 0.0, helicopter = nil,
		helicopter_cooldown = 0.0,
	}
	local w = math.sqrt((s - o) ^ 2 + (t - p) ^ 2) <= r
	v.triggered, v.armed = w, not w
	m(v)
	v.appear_blink_active = (tonumber(e.zone_appear_blink_count) or 2) > 0
	v.appear_blink_done = not v.appear_blink_active
	v.appear_blink_elapsed, v.appear_blink_hidden, v.appear_blink_cycles = 0.0, false, 0
	v.flip_t, v.blink_hidden = 0, false
	v.patrol_t = e.zone_patrol_refresh or 6.0
	j.heist.zones[n] = v
	f(string.format(_ZS[36],
		n, o, p, r, v.left))
	return v
end

end
