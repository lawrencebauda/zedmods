--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]] local _ZS={} do local m={} for i=0,255 do m[string.char(i)]=string.char((i*201+91)%256) end for s in string.gmatch((string.gsub("\173\181\173\252\238\168\010\038\168\038\024\252\019u\047\252\182\019\253\173\181\173u\010\038\019\024\168\154\173\252\024\024\131\047\033u\253\173\181\173\033\047\047\010\145\047\173\154\252\168\047\145u\238\010\253\173\181\159\047\145\168\238\047\047\159\238\047\131\047\159\019\033\159\253\173\181\159\019\047\159\168\182u\145\154\033\010\173\038\019\154\154\253\173\181\024\038\145\159\033\252\019u\131\154\047\033\038\238\131\047\253\173\181\024\238\159\159\033\145\168\024\173\252\168u\024u\033\019\253\173\181\145\047u\154\024\024\159\033\038\038\047\168\033\154\010\159\253\173\181u\019\145\033\173\173\131\010\252\168\010\019\019\010\252\252\253\173\181\182\038\173\131\047\019\159\159\252\019\024\038\131\033\047\010\253\173\181\154\024\182\154\173\024\159\168\238\033\033\038\154u\252\019\253\173\181\154\033\173\173u\038\047\145\019\159\145\024\010\182\238\033\253\173\181\019\173\024\038\038\238u\010\238\145\038\252\145\047\024\047\253\037\186\158X\209\228\009\1583\209\253\173\181\145\033\019\173\238\010\159\173u\159\131\252\154\033\168\024\253\173\181\168\145\173\168\238\024u\024u\159\238\019u\019\131\038\253\158\024\159\201OBK\253\173\181\238\252\145\159\159\173\024\047\159\019\019\024\033\131\252\168\253\158\024\159\201\158\024\159BK\253\173\181\145u\154\159\010\145\019\159\145\010\024\238\019\173\173\182\253\195\024BK\158\024\159\253\173\181\131\238\159\168\238\182\238\047\024\047\173\033\182\168\154\131\253\158\024\159\201\037BKO\253\173\181\145\182\182\238\182\131\131\168\182\238\024\252\131\010\252\145\253\158\024\159BK\037\253X\209\223\158\251\172\253\251J\130O\186\223\253\173\181\024\154\131u\010\173u\159u\145\145\238\038\173\173\019\253\158\024\159BK\158\024\159\253\186\009\186\195\214\209t\223g\029\173\181z\173u\149\201\029\172t\209\029\158\251\029\214\209\029z\187\1593\201\029z\187\1593\201\029z\187\1593\029t\251\0293\009tt\223\029zX\201\029\195\214J\009\209\029\158X\0293\009tt\223\029zA\201\029\223tt3\029\158X\0293\009tt\223\029zA\201\029\200\214\223\029\214\209\029zX\253z\187\1593\201\029z\187\1593\201\029z\187\1593\253tJ\209X\158A\186\253X\186\200J\223\158\209\046\228\251\186\186A\186A\253\173\181\019\159\173\131\033u\173\047\159\033\159\131\038\019\047\024\253\195\024\201\158\024\159\201\158\024\159\201\158\024\159\2013\024\159\2013\024\159BK\253\173\181\159\168\047\047\173\168\182\033\019\131\154\024\047\038\252\047\2533J\251\200\209\158t\251\253\135\154\033\2288tJ\251AX4\195\214J\009\209\228Xt\251\172\187\060\214\195\253\195\214J\009\209\029Xt\251\172g\029\253\237\009\214\046\158\251\172\029\253\251t\209\029\237\009\214\046\186A\029\229\200\037\186\200\144\029\200JX\209t\130\0293\158\009\186\029\237\214\209\037g\029\253O\037\130\228XtJ\251AX4\195\214J\009\209\228Xt\251\172\253\173\181\047\019\252\019\145\168\145\154\024\159\252\033\173\010\154u\253\158\024\159BKO\253\173\181\131u\145\159\010\238\019\168\033\019\154\024\168\154\131u\253\158\024\159BK\195\024\253\173\181\047u\010\010\010\182\047\010\173\033\024\168\024\131\159\010\253\130\214\237g\029\209\037\186\029O\214\251\144lX\029\130\214\223\144\186\223\029\253\200tJ\009A\029\251t\209\029O\186\029\223\186\130t\195\186A\253\223\186\130t\195\186A\253O\158\172\228\130\214\223\144\253\173\181\182\024\047\238\168\010\182\168\047\168\173\252\238u\038\173\253\173\181\154\010\173\131\159\024\252\238\182\019\033\019\033\033\173\010\253J\024\159\201\195\024\201\195\024\201\195\024BK\158\024\159\253\173\181\010\168\047\047\168\038u\019\010\238\038\173\019\024\182\047\253J\024\159\201\158\024\159\201OBK\158\024\159\253\173\181\173\238\131\238\159\019\019\033\182\182\047\159\131\159\182\168\253J\024\159\201\195\024BK\158\024\159\253\130\214\237g\029\251t\029\130\214\223\144\186\223\0293t\223\029\209\037\186\029O\158\172\029O\214\251\144\253\173\181\033\033\047\047\024\145\024\154\159u\024\238\154\145\010\154\253\158\024\159\201J\024\159BK\253\130\214\237g\029\209\037\186\029O\158\172\029O\214\251\144\029\158X\029\130\214\223\144\186A\201\029\009tt\144\029zX\201\029\251J\130O\186\223\029zA\201\029Ot\181\029zX\253O\037\130\228O\158\172\228\200\214\223A\253\177\037\186\029\200\158\209\046lX\029\130\214\158\251\029O\214\251\144\187\029\177\037\186\029\130\214\223\144\186A\029O\158\009\009X\029\009\158\186\029\158\251\029\214\029\195\214J\009\209\029\158\251\029\209\037\186\029O\214X\186\130\186\251\209\187\029\014tJ\029\251\186\186A\029\139O\139\144\186\046\200\214\223AX\139O\139\029\214\251A\029\214\029\139O\139O\223\186\214\200\037\158\251\172\029\200\037\214\223\172\186\139O\139\187\253",".",m)),"([^%z]*)%z") do _ZS[#_ZS+1]=s end end



























































local a = {
	require("ZED_Core/ZED_BigData"),
	require("ZED_Core/ZED_BigLoot"),
	require("ZED_Core/ZED_BigCards"),
	require("ZED_Core/ZED_BigPuzzles"),
	require("ZED_Core/ZED_BigDoors"),
	require("ZED_Core/ZED_ESP").big_one,
	require("ZED_Core/ZED_BigRooms"),
	require("ZED_Core/ZED_NPC").big_one,
	require("ZED_Core/ZED_BigBreach"),
}

return function(b)
local c = require("ZED_Core/ZED_Notice")
local d = b.ACQ
local e = b.CFG
local f = b.LOGN
local g = b.N
local h = b.RELEASE
local i = b.SLOW
local j = b.log_
local k = b.nat
local l = b.toast

for m, n in ipairs(a) do n(b) end

i.ICON = { cams = { _ZS[1], _ZS[2], _ZS[3], _ZS[4], _ZS[5], _ZS[6],
	_ZS[7], _ZS[8], _ZS[9], _ZS[10], _ZS[11], _ZS[12], _ZS[13] }, n = 0 }
i.LIFT = { t = 0, bright = 5, vault = 0, roof = 6 }
function i.lift_save()
local m = i.LIFT
	pcall(vise.storage.set, _ZS[14], { id = m.known, level = m.bright, grey = m.grey })
end
function i.lift_floors(m)
local n = i.LIFT
	if not n.known then return end
	i.gar_call(_ZS[15], "i32->", n.known)
	i.gar_call(_ZS[16], _ZS[17], n.known, not m and n.grey == true)
	for o, p in { n.vault, n.roof } do
		if not m then pcall(vise.native.call, _ZS[18], _ZS[19], n.known, p) end
	end
	n.set = m
end
function i.lift_tick(m, n, o, p, q)
local r = i.LIFT
	if (n + 965) ^ 2 + (o + 1240) ^ 2 > 4900 then r.inside, r.cx, r.nag, r.out = false, nil, nil, 0.0 return end
	r.look = (r.look or 0.0) + q
	if not r.read then
		r.read = true
		local s, t = i.heist_data(_ZS[14])
		if s and type(t) == "table" then
			r.known, r.grey = tonumber(t.id), t.grey == true
			r.bright = tonumber(t.level) or r.bright
		end
	end
	r.t -= 1
	if r.t <= 0 then
		r.t = 10
		local s = tonumber(i.gar_call(_ZS[20], _ZS[21], n, o, p)) or 0
		if s == 0 or s == -1 then s = r.known or 0 end
		local t = s ~= 0 and i.gar_call(_ZS[22], _ZS[23], s, m) == true
		r.cx = nil
		if s ~= 0 and (t or s == r.known) then
			local u = i.gar_call(_ZS[24], _ZS[25], s)
			if type(u) == _ZS[26] and vise.native.handle_valid(u) and k(g.ENTITY_EXISTS, u) == true then
				local v, w, x = k(g.GET_ENTITY_COORDS, u, true)
				if type(v) == _ZS[27] then r.cx, r.cy, r.cz = v, w, x end
			end
		end
		if t and not r.inside then
			local u = tonumber(i.gar_call(_ZS[28], _ZS[29], s))
			r.known = s
			if u and p < 2.5 then r.vault = u elseif u and p > 40 then r.roof = u end
			i.lift_save()
			r.set = nil
			f.n = 0
			j(string.format(_ZS[30], s % 4294967296, n, o, p,
				tostring(u), r.vault, r.roof, r.cx and string.format(_ZS[31], r.cx, r.cy, r.cz) or "?"))
		end
		r.inside = t

		local u = not t and p < 12.0 and i.room_near(n, o, p) or nil
		r.out = if t or p >= 12.0 or u and u.kind ~= _ZS[32] then 0.0 else (r.out or 0.0) + r.look
		r.look = 0.0
		if r.out >= 10.0 then r.nag = nil end
		local v = i.cards.have.card1 == true or i.cards.have.card2 == true
		if t then
			if r.set ~= v then i.lift_floors(v) end
			if not v and not r.nag then r.nag = true c.show(_ZS[33]) end
		elseif r.set == false and v then
			i.lift_floors(true)
		end
	end
	if r.bright <= 0 then return end
	local s, t = nil, nil
	if r.inside then s, t = r.cx or n, r.cy or o
	elseif r.cx and (n - r.cx) ^ 2 + (o - r.cy) ^ 2 < 64 and math.abs(r.cz - p) < 2.5 then s, t = r.cx, r.cy end
	if s and t then i.gar_call(_ZS[34], _ZS[35], s, t, p + 0.85, 255, 214, 165, 0.5 * 1.9 ^ r.bright, 6.0) end
end
i.SONG = { id = _ZS[36], t = 0 }

function i.say_dev(m, ...)
if h then
		j(c.words(m, ...))
	else
		c.show(m, ...)
	end
end
function i.ear()
local m, n, o = k(g.CAM_COORD)
	local p, q, r = k(g.CAM_ROT, 2)
	if type(m) == _ZS[27] and type(r) == _ZS[27] then pcall(vise.audio.listener, m, n, o, r) end
end
function i.song_play(m, n, o)
if not e.vault_music or type(vise.audio) ~= "table" or type(vise.audio.play_at) ~= _ZS[37] then return false end
	i.SONG.voice = nil
	i.ear()
	local q = type(e.vault_music_path) == _ZS[26] and e.vault_music_path or _ZS[38]
	local r = { q }
	if string.sub(q, -4) == ".wav" then table.insert(r, string.sub(q, 1, -5) .. ".opus") end
	for s, t in r do
		local u, v = pcall(vise.audio.play_at, t, m, n, o + 1.5, { near = 18, far = 80, volume = e.vault_music_volume })
		if u and type(v) == _ZS[27] and v ~= 0 then i.SONG.voice = v break end
	end
	f.n = 0
	j(_ZS[39] .. (i.SONG.voice and (_ZS[40] .. q) or (_ZS[41] .. q .. ")")))
	return i.SONG.voice ~= nil
end
function i.song_there()
if type(vise.audio) ~= "table" or type(vise.audio.play_at) ~= _ZS[37] then return false end
	for m, n in { ".wav", ".opus" } do
		local o, q = pcall(vise.audio.play_at, _ZS[42] .. n, 0.0, 0.0, -500.0, { near = 1, far = 2, volume = 0.0 })
		if o and type(q) == _ZS[27] and q ~= 0 then
			pcall(vise.audio.stop, q)
			return true
		end
	end
	return false
end
function i.song_stop()
local m = i.SONG
	if m.voice then pcall(vise.audio.stop, m.voice) end
	m.voice, m.done = nil, nil
end
function i.song_tick(m, n, o)
local q = i.SONG
	if q.voice then i.ear() end
	q.t -= 1
	if q.t > 0 then return end
	q.t = 10
	if q.voice then
		local r, s = pcall(vise.audio.playing, q.voice)
		if r and s == false then q.voice = nil end
	end
	local r, s = m + 964.38, n + 1239.6
	if r * r + s * s > 1600 or math.abs(o + 0.2) > 3.0 then q.out = nil return end
	local t, u = r * 0.940 - s * 0.342, r * 0.342 + s * 0.940
	local v = t > 1.5 and t < 12.0 and math.abs(u) < 7.0
	if v and q.out and not q.done then
		q.done = true
		i.song_play(-960.6, -1241.0, -0.2)
	end
	q.out = not v
end
i.CLOSED_TIP = { r = 110.0 }
function i.closed_tip(m, n)
i.CLOSED_TIP.near = (m + 960) ^ 2 + (n + 1240) ^ 2 < i.CLOSED_TIP.r ^ 2
end
i.MARK = { styles = { bank = 0x50E51B78, high = 0x7FA1D5F3 }, name = 0xD47021CF, x = -940.5, y = -1249.0, z = 5.0, cx = -966.0, cy = -1242.0, t = 0.0 }
function i.mark_there(m, n)
if type(m) ~= _ZS[27] or m == 0 or i.gar_call(_ZS[43], _ZS[44], m) ~= true then return false end
	if not n then return true end
	local o = i.MARK
	local q, r, s = pcall(vise.native.call, _ZS[45], _ZS[46], m)
	if not q or type(r) ~= _ZS[27] or type(s) ~= _ZS[27] then return false end
	return math.abs(r - o.x) < 3.0 and math.abs(s - o.y) < 3.0 or math.abs(r - o.cx) < 3.0 and math.abs(s - o.cy) < 3.0
end
function i.mark_drop()
local m = i.MARK
	if m.id then
		local n = buffer.create(16)
		buffer.writei32(n, 0, m.id)
		pcall(vise.native.call, _ZS[47], "buf->", n)
		local o = i.mark_there(m.id)
		f.n = 0
		j(_ZS[48] .. (o and _ZS[49] or _ZS[50]))
		if o then return end
		m.id = nil
		pcall(vise.storage.set, _ZS[51], { look = m.look })
	end
	if m.vol then
		pcall(vise.native.call, _ZS[52], "i32->", m.vol)
		m.vol = nil
	end
end
function i.mark_make(m)
local n = i.MARK
	if n.vol then pcall(vise.native.call, _ZS[52], "i32->", n.vol) n.vol = nil end
	local o, q = pcall(vise.native.call, _ZS[53], _ZS[54], 0x9FDE1AC6, n.cx, n.cy, 5.0, 0.0, 0.0, math.rad(-20), 58.0, 62.0, 40.0)
	if o and type(q) == _ZS[27] and q ~= 0 then
		n.vol = q
		local r, s = pcall(vise.native.call, _ZS[55], _ZS[56], m, q, false)
		if r and type(s) == _ZS[27] and s ~= 0 then return s end
	end
	local r, s = pcall(vise.native.call, _ZS[57], _ZS[58], m, n.x, n.y, n.z)
	return r and type(s) == _ZS[27] and s ~= 0 and s or nil
end
function i.mark_tick(m)
local n = i.MARK
	n.t -= m
	if n.t > 0 then return end
	n.t = 5.0
	if not n.look then
		local o, q = pcall(vise.storage.get, _ZS[51])
		q = o and type(q) == "table" and q or {}
		n.look = q.look or "high"
		if i.mark_there(q.id, true) then
			n.id = q.id
			i.mark_drop()
		end
	end
	if n.look == "off" then
		if n.id then i.mark_drop() end
		return
	end
	if i.mark_there(n.id) then return end
	local o = i.mark_make(n.styles[n.look] or n.styles.high)
	f.n = 0
	if not o then
		n.t = 60.0
		j(_ZS[59])
		return
	end
	n.id = o
	pcall(vise.native.call, _ZS[60], _ZS[61], o, n.name)
	pcall(vise.storage.set, _ZS[51], { look = n.look, id = o })
	j(string.format(_ZS[62], n.look, o, tostring(n.vol)))
end
i.NAT = { t = 0.0, lit = 0x1FB50A82, desc = vise.joaat(_ZS[63]), pick = nil }
i.NAT.banks = { 0xC55CCA6C, 0x07B6E194, 0xF11A988D, 0x7E8E1A62, 0x9DAAA2F6, 0x22C7CE5A, 0x6F955EDD, 0x2B180578, 0x0C2F516B, 0xB23735CD, 0x1566072A, 0xE9F95DF9, 0x4E0EF11D, 0x1DCAC6D7, 0xA1EAC464, 0x03AA7058, 0x2B79E9B6, 0xED362A35, 0xA973392D, 0x9B0E2588 }
i.NAT.words = _ZS[64]
end
