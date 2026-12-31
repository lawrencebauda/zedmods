--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]] local _ZS={} do local m={} for i=0,255 do m[string.char(i)]=string.char((i*55+170)%256) end for s in string.gmatch((string.gsub("\031\134\129x\134\058\022x\185NN\185\092\171Zx\185\092\171sN\157\036\134Zn\157\036\134\058x\185\092\171Zx\185\092\171sx\185\1712\134Z\152\185\1712\134\058x\185\092\171Z\185\092\134\157x\129\143\134Z\217\092\134\157x\129\143\134\058rI\129\255\213\129\092\185\142\058\129N\129x\213\142\0582\227N\022\021\022x\185NN\249Z\175\161\138\031n\003\175\231Z\245\003\045\031\189\063Z\245\003\045\031\189\198Z\245\003\045\031\189MZ\124\045\245\138\1616\170Z\124\045\245\138\16161Z\124\045\245\138\1616\184Z\124\045\245\138\1616\063Z\124\045\245\138\1616\198Z\124\045\245\138\1616MZ\124\045\245\138\1616\212Z\124\045\245\138\1616\091Z\124\045\245\138\1616\226Z\124\045\245\138\1616iZ6\138\1616s\045\138Z6\138\1616s6\003\059\124Z6\138\1616sn\189D\166Z6\138\1616s\152\217\203R\166Z\255\134x\185\092\171Z2\129\143\199\185\092\171s\255\227\013\092\022s\148\227N\013\213\157Z\175\227\022\157\058\213\185\092\185\171\129\213\157\058\213\013\255\185\143Z2\129\143\199\185\092\171s\213\227\148\157s\148\227N\013\213\157Z\175\227\022\157\058\213\185\092\185\171\129\213\157\058\213\227\148\157\213\157\092\134Z\157xx\227xs\255\227\013\092\022s\148\227N\013\213\157Z\059x\227\092\171\058\157\092\134x\041\058\035\058\092\227\134\058\157\092\227\013\1712\058\036\013\092\022\255Z2\129\143\199\185\092\171s\143\129\092\143\157Ns\148\227N\013\213\157Z\175\227\022\157\058\213\185\092\185\171\129\213\157\058\143\129\092\143\157N\157\022Z\221\255\240\058\221\022\221\221Z\255\157\134\134\185\092\171\255Z6x\185NN\058\255\227\013\092\022\240\058\227\036\036Z6x\185NN\058\255\227\013\092\022\240\058\221\022\221\221ZR\129\143\199\058\255\227\013\092\022\240\058\227\036\036ZR\129\143\199\058\255\227\013\092\022\240\058\221\022\221\221Z\240\0582\227N\022\058\1342\157\058\092\157\027\058\199\157\041\058\227x\058\008\013\134\134\227\092\156\156\156Z\221\255\240\058\221\255\058\058\035\058\058\221\255Z\180\129\013N\134\058\022\227\227x\058rN\227\143\129\134\185\227\092\249Z\031\157\143\013x\185\134\041\058\138\175\058rN\227\143\129\134\185\227\092\249Z\255\157x\148\157xZ\031\157x\148\157x\058x\129\143\199\058rN\227\143\129\134\185\227\092\249Z\203x\157\157\092\058\148\129\013N\134\058\008\227\162Zjx\227\134\157\143\134s\027\185\022\1342Zjx\227\134\157\143\134s\022\157j\1342ZI\157NN\227\027\058\022x\185NN\058\255\134\129x\134\058x\185\092\171Z\022\227\227xsx\129\022\185\013\255Z\152\129\022\185\013\255Z\143\129\092\143\157NZ\003x\129\092\171\157\058\022x\185NN\058\143\129\092\143\157N\058x\185\092\171Z\143\129\092\143\157Nsx\129\022\185\013\255Z\175\041\129\092\058\255\157\143\013x\185\134\041\058\138\175\058x\185\092\171Zj\143sx\129\022\185\013\255Z\138\013xjN\157\058\027\185\134\092\157\255\255\058x\185\092\171ZN\157\129\148\157sx\129\022\185\013\255ZW\208\1896s\040\129\092\199R\157\185\255\134e\058\162\041\176\240\058\008\129\092\199\058\221\022\058\221\255\058\221\255\058\133\058\221\156\184\036\142\058\221\156\184\036\142\058\221\156\184\036ZW\208\1896s\040\129\092\199R\157\185\255\134e\058\255\185\176\157\240\058\221\255\058\133\058\221\156\184\036Zj\227\255\185\134\185\227\092\255s\255\129\148\157\022Zj\227\255\185\134\185\227\092\255s\036\129\185N\157\022Z\208\1896s\040\129\092\199s\162\041\176sZ\208\1896s\040\129\092\199R\157\185\255\134\240\058Z\194\058\133\058\157\129\255\134\142\058I\058\133\058\092\227x\1342\142\058\208\058\133\058\013j\058r\213\157\134x\157\255\249Z\058r\255\157N\157\143\134\058\134\227\058\1432\129\092\171\157\249Z\0592\185\1432\058\008\129\092\199\235\255\058\148\129N\013\157\255\058\041\227\013\058\129x\157\058\157\022\185\134\185\092\171\156Z\161jjN\185\157\255\058\129\134\058\227\092\143\157\156\058\138x\157\255\255\058\031\129\148\157\058\134\227\058\199\157\157j\058\185\134\156Z\221\255\058\221\255\058\170\1561\058\058\058r\092\227\027\058\221\255\249Z\221\255\058\221\255\058\221\255\058\058\058r\092\227\027\058\221\156\184\036\142\058\129NN\058\008\129\092\199\255\249Z\231\157\157j\255\058\129NN\058j\227\255\185\134\185\227\092\255\058\129\092\022\058\255\185\176\157\255\058\129\036\134\157x\058\129\058x\157\255\134\129x\134\156Z\152\157\255\157\134\058\1342\185\255\058j\129\171\157Z\040\129\143\199\058\134\227\058\1342\157\058\148\129N\013\157\255\058\185\092\058\208\1896s6n\175\156N\013\129\013\156\058\138x\157\255\255\058\031\129\148\157\058\134\227\058\199\157\157j\058\1342\129\134\156Z\092\013\213\008\157xZ\213\157\092\013s\008x\185\022\171\157Z\008\129\092\199s2\157\185\255\134s\213\227\022Z\208\1896s\040\129\092\199R\157\185\255\134Z\208\1896s\040\129\092\199R\157\185\255\134\058\255\157\134\134\185\092\171\255\058\129x\157\058\255\157j\129x\129\134\157\022\058\008\041\058\143\129\134\157\171\227x\041\156Z\208\1896s\040\129\092\199s\143\129\134s\213\185\255\255\185\227\092Z\208\1896s\040\129\092\199R\157\185\255\134\240\058\245\185\255\255\185\227\092Z\031\134\227x\041\058jx\227\171x\157\255\255\185\227\092\058\129\092\022\058\213\185\255\255\185\227\092\058\129\143\143\157\255\255\156Z\208\1896s\040\129\092\199s\143\129\134s\185\092\148\157\092\134\227x\041Z\208\1896s\040\129\092\199R\157\185\255\134\240\058\217\092\148\157\092\134\227x\041Z\180\129\013N\134\058\157\241\013\185j\213\157\092\134\058\129\092\022\058\255\013jjN\185\157\255\156Z\208\1896s\040\129\092\199s\143\129\134s\129\013\022\185\227Z\208\1896s\040\129\092\199R\157\185\255\134\240\058\161\013\022\185\227Z\031\227\013\092\022\058\148\227N\013\213\157\058\143\227\092\134x\227N\255\156Z\208\1896s\040\129\092\199s\143\129\134s\022\157\008\013\171Z\208\1896s\040\129\092\199R\157\185\255\134\240\0586\157\008\013\171\058d\058\180\185\255\013\129N\255Z6\185\129\171\092\227\255\134\185\143\058\227\148\157xN\129\041\255\058\129\092\022\058\148\185\255\013\129N\058\022\157\008\013\171\171\185\092\171\156Z\208\1896s\040\129\092\199s\143\129\134s\143\227\092\134x\227N\255Z\208\1896s\040\129\092\199R\157\185\255\134\240\058\175\227\092\134x\227N\255Z\231\157\041\008\227\129x\022\058\129\092\022\058\143\227\092\134x\227NN\157x\058\008\185\092\022\185\092\171\255\156Z\255\157\134\134\185\092\171\255\058\213\157\092\013\058\092\227\134\058\129\148\129\185N\129\008N\157\240\058Z\199\157\041s\199\157j\134Z\255\157\134\134\185\092\171\255\240\058Z\199\157\041s\1432\129\092\171\157\022Z\255\134\227x\041s\022\227\092\157Z\036\013\092\143\134\185\227\092Z\143\227\092\134x\227NN\157x\240\058\143\227\092\092\157\143\134\157\022\133\221\255\058\008\129\143\199\157\092\022\133\221\255\058\134\041j\157\133\221\255\058\092\129\213\157\133\221\255Z",".",m)),"([^%z]*)%z") do _ZS[#_ZS+1]=s end end











local a = require("ZED_Core/ZED_Core")
local b = require("ZED_Core/ZED_ESP")
local c = require("ZED_Core/ZED_Notice")
local d = require("ZED_Core/ZED_Input")
local e = require("ZED_Core/ZED_Hud")
local f = require("ZED_Core/ZED_Shop")
local g, h = a.CFG, a.log
local i, j = a.SLOW, a.VAULTS
local k, l, m = e.UI, e.TEXT, e.notice
local n = f.STORY

i.vols = { 1.0, 0.75, 0.5, 0.25, 0.1, 0.0 }
i.menu_t = 0.0
i.SLOTS = {
	{ id = "drill", name = _ZS[1] },
	{ id = _ZS[2], name = _ZS[3] },
	{ id = _ZS[4], name = _ZS[5] },
	{ id = "stop", name = l.drill_stop_hint },
	{ id = _ZS[6], name = _ZS[7] },
}
i.DEF = {}
for o, p in i.SLOTS do
	i.DEF["key_" .. p.id], i.DEF["pad_" .. p.id] = g["key_" .. p.id], g["pad_" .. p.id]
end
i.KEYS = { "SPACE", "SHIFT", "CTRL", "LALT", "TAB", _ZS[8], _ZS[9], _ZS[10], _ZS[11],
	_ZS[12], _ZS[13], _ZS[14], _ZS[15], _ZS[16], _ZS[17], _ZS[18], _ZS[19], _ZS[20], _ZS[21],
	"F1", "F2", "F3", "F4", "F5", "F6", "F7", "F8", "F9", "F10", "F11", "F12" }
for o = string.byte("A"), string.byte("Z") do
	local p = string.char(o)
	if not string.find("WASD", p, 1, true) then table.insert(i.KEYS, 1, p) end
end
for o = 0, 9 do table.insert(i.KEYS, tostring(o)) end
i.PADS = { "A", "B", "X", "Y", "LB", "RB", "LT", "RT", "LS", "RS", _ZS[22], _ZS[23], _ZS[24], _ZS[25] }
function i.bind_extra()
if i.ex_k == g.key_interact and i.ex_p == g.pad_interact then return end
	i.ex_k, i.ex_p = g.key_interact, g.pad_interact
	pcall(k.input.bind, "extra", { g.key_interact }, { g.pad_interact }, g.key_interact, g.pad_interact)
end
function i.load_keys(o)
local p = { key_ring_left = "Q", key_ring_right = "E", key_stop = "X", key_drill = "F",
		pad_ring_left = "LT", pad_ring_right = "RT", pad_stop = "B", pad_drill = "Y" }
	for q, r in o do
		if type(q) == _ZS[26] and i.DEF[q] ~= nil then
			if type(r) == "table" and type(r.v) == _ZS[26] and r.v ~= "" and r.file == i.DEF[q] then
				g[q] = r.v
			elseif type(r) == _ZS[26] and r ~= "" and r ~= p[q] and i.DEF[q] == p[q] then
				g[q] = r
			end
		end
	end
end


i.VOLUMES = {
	{ id = _ZS[27], name = _ZS[28] },
	{ id = _ZS[29], name = _ZS[30] },
	{ id = _ZS[31], name = _ZS[32] },
	{ id = _ZS[33], name = _ZS[34] },
}
i.VOLUME_FILE = {}
for o, p in i.VOLUMES do i.VOLUME_FILE[p.id] = math.clamp(tonumber(g[p.id]) or 0.5, 0, 1) end
function i.vols_changed()
local o = {}
	for p, q in i.VOLUME_FILE do if g[p] ~= q then o[p] = { v = g[p], file = q } end end
	return o
end
function i.volume_label(o)
local p = tonumber(g[o.id]) or 0
	return p <= 0 and o.name .. ": off" or string.format(_ZS[35], o.name, math.floor(p * 100 + 0.5))
end
function i.save_settings()
local o = {}
	for p, q in i.DEF do
		if g[p] ~= q then o[p] = { v = g[p], file = q } end
	end
	pcall(vise.storage.set, _ZS[36], { story_done = n.done, drill_volume = g.drill_sound_volume, hack_volume = g.hack_sound_volume, keys = o, volumes = i.vols_changed(),
		debug_overlay = b.borders == true })
end
function i.vol_label()
local o = g.drill_sound_volume
	return o <= 0 and _ZS[37] or string.format(_ZS[38], math.floor(o * 100 + 0.5))
end
function i.hack_vol_label()
local o = g.hack_sound_volume
	return o <= 0 and _ZS[39] or string.format(_ZS[40], math.floor(o * 100 + 0.5))
end
function i.key_label(o)
if i.cap and i.cap.slot == o then return o.name .. _ZS[41] end
	return string.format(_ZS[42], o.name, tostring(g["key_" .. o.id]), i.pad_label(tostring(g["pad_" .. o.id])))
end
function i.relabel()
local o = i.page
	if not o then return end
	for p, q in i.SLOTS do o:set_label("key_" .. q.id, i.key_label(q)) end
end
i.PAGES = {
	{ id = "door", name = _ZS[43], loc = true },
	{ id = "pc", name = _ZS[44], loc = true },
	{ id = _ZS[45], name = _ZS[46], loc = true },
	{ id = "box", name = _ZS[47], sizes = { { _ZS[48], "Width", 0.25, 1, 20 }, { _ZS[49], "Depth", 0.25, 1, 20 } } },
	{ id = "door", name = _ZS[50], sizes = { { _ZS[51], _ZS[52], 0.25, 0.5, 5 } } },
	{ id = _ZS[53], name = _ZS[54], sizes = { { _ZS[55], _ZS[52], 0.25, 0.5, 8 } } },
	{ id = "pc", name = _ZS[56], sizes = { { _ZS[57], _ZS[52], 0.2, 0.4, 5 } } },
	{ id = "leave", name = _ZS[58], sizes = { { _ZS[59], _ZS[52], 10, 50, 300 } } },
}
i.bank, i.refresh, i.size_def = 1, {}, {}
for o, p in i.PAGES do
	for q, r in p.sizes or {} do i.size_def[r[1] ] = g[r[1] ] end
end
function i.redraw()
for o, p in i.refresh do p() end
end

function i.move(o, p, q)
local r = j[i.bank]
	if not r then return end
	if o.loc then
		local s = r[o.id]
		if not s then return end
		s[p] += q
		if s.hit then s.hit[p] += q end
		r.moved = r.moved or {}
		r.moved[o.id] = r.moved[o.id] or { x = 0, y = 0, z = 0 }
		r.moved[o.id][p] += q
	else
		r.off = r.off or {}
		r.off[o.id] = r.off[o.id] or { x = 0, y = 0, z = 0 }
		r.off[o.id][p] += q
	end
	i.redraw()
end
function i.value(o, p)
local q = j[i.bank]
	if not q or (o.id == "pc" and not q.pc) or (o.loc and not q[o.id]) then return "-" end
	local r = o.loc and q[o.id] or i.spot(q, o.id)
	return string.format("%.2f", r[p])
end
function i.xyz_save()
local o = { sizes = {}, banks = {} }
	for p, q in i.size_def do o.sizes[p] = { v = g[p], file = q } end
	for p, q in ipairs(j) do
		if q.off or q.moved then
			o.banks[tostring(p)] = { off = q.off, moved = q.moved }
			for r, s in { offset = q.off, moved = q.moved } do
				for t, u in s or {} do
					if g.logging ~= false then vise.log(string.format(_ZS[60], p, t, r, u.x, u.y, u.z)) end
				end
			end
		end
	end
	for p in i.size_def do if g.logging ~= false then vise.log(string.format(_ZS[61], p, g[p])) end end
	local p = pcall(vise.storage.set, "xyz", o)
	c.show(p and _ZS[62] or _ZS[63])
end

function i.xyz_reset(o)
local p = j[i.bank]
	if not p then return end
	if o.loc then
		local q = p.moved and p.moved[o.id]
		if q then
			for r, s in { "x", "y", "z" } do i.move(o, s, -q[s]) end
			p.moved[o.id] = nil
		end
	elseif p.off then
		p.off[o.id] = nil
	end
	for q, r in o.sizes or {} do g[r[1] ] = i.size_def[r[1] ] end
	i.redraw()
end
function i.xyz_load()
local o, p = pcall(vise.storage.get, "xyz")
	if o and type(p) == "table" then
		for q, r in p.sizes or {} do
			if i.size_def[q] and math.abs(r.file - i.size_def[q]) < 0.001 then g[q] = r.v end
		end
		for q, r in p.banks or {} do
			local s = j[(tonumber(q) )]
			if s then
				s.off = r.off
				s.moved = r.moved
				for t, u in r.moved or {} do
					local v = s[t]
					if v then
						for w, x in { "x", "y", "z" } do
							v[x] += u[x]
							if v.hit then v.hit[x] += u[x] end
						end
					end
				end
			end
		end
	end
	i.redraw()
end
function i.xyz_menu(o)
for p, q in i.PAGES do
		local r = o:add_menu(_ZS[64] .. p, _ZS[65] .. q.name, _ZS[66])
		local function s()return "Bank " .. i.bank .. " of " .. #j .. _ZS[67] end
		r:add_action("bank", s(), _ZS[68], function()
			i.bank = i.bank % math.max(1, #j) + 1
			i.redraw()
		end)
		table.insert(i.refresh, function() r:set_label("bank", s()) end)
		local function t(u, v, w)
			r:add_action(u, v(), _ZS[69], w)
			table.insert(i.refresh, function() r:set_label(u, v()) end)
		end
		for u, v in { "x", "y", "z" } do
			for w, x in { 0.1, -0.1 } do
				t(v .. (x > 0 and "_up" or "_down"),
					function() return string.format(_ZS[70], string.upper(v), x > 0 and "+" or "-", i.value(q, v)) end,
					function() i.move(q, v, x) end)
			end
		end
		for u, v in q.sizes or {} do
			local w, x, y, z, A = v[1], v[2], v[3], v[4], v[5]
			for B, C in { 1, -1 } do
				t(w .. (C > 0 and "_up" or "_down"),
					function() return string.format(_ZS[71], x, C > 0 and "+" or "-", tostring(y), g[w]) end,
					function()
						g[w] = math.clamp(g[w] + C * y, z, A)
						i.redraw()
					end)
			end
		end
		r:add_action("save", "Save", _ZS[72], i.xyz_save)
		r:add_action("reset", _ZS[73], _ZS[74], function() i.xyz_reset(q) end)
	end
end
do
	b.borders = g.debug_overlay == true
	local o, p = pcall(vise.storage.get, _ZS[36])
	if o and type(p) == "table" then
		if p.story_done == true then n.done = true end
		if type(p.drill_volume) == _ZS[75] then g.drill_sound_volume = math.clamp(p.drill_volume, 0, 1) end
		if type(p.hack_volume) == _ZS[75] then g.hack_sound_volume = math.clamp(p.hack_volume, 0, 1) end
		for q, r in type(p.volumes) == "table" and p.volumes or {} do
			if type(r) == "table" and i.VOLUME_FILE[q] ~= nil and r.file == i.VOLUME_FILE[q] and type(r.v) == _ZS[75] then g[q] = math.clamp(r.v, 0, 1) end
		end
		if type(p.keys) == "table" then i.load_keys(p.keys) end
		i.bind_extra()
		i.rebind = true
	end
	local q, r = pcall(require, _ZS[76])
	if q and type(r) == "table" and type((vise ).menu) == "table" then
		local s, t = pcall(function()
			local s = r.new()
			local t = s:add_menu(_ZS[77], _ZS[78], _ZS[79])
			i.bridge, i.page = s, t


			local u = s:add_menu(_ZS[80], _ZS[81], _ZS[82])
			local v = s:add_menu(_ZS[83], _ZS[84], _ZS[85])
			local w = s:add_menu(_ZS[86], _ZS[87], _ZS[88])
			local x = s:add_menu(_ZS[89], _ZS[90], _ZS[91])
			local y = s:add_menu(_ZS[92], _ZS[93], _ZS[94])

			local z = require("ZED_Core/ZED_MenuMission")
			local A = require("ZED_Core/ZED_MenuInventory")
			local B = require("ZED_Core/ZED_MenuAudio")
			local C = require("ZED_Core/ZED_MenuDebug")
			local D = require("ZED_Core/ZED_MenuControls")
			z(u)
			A(v)
			B(w)
			C(x)
			D(y)

			i.xyz_menu(s)
			s:sync(true)
		end)
		if not s then
			i.bridge, i.page = nil, nil
			h(_ZS[95] .. tostring(t))
		end
	end
end
function i.capture_tick(o)
local p = i.cap
	if not p then return end
	p.t -= o
	if p.t <= 0 then
		i.cap = nil
		i.relabel()
		c.show(_ZS[96], p.slot.name, tostring(g["key_" .. p.slot.id]), tostring(g["pad_" .. p.slot.id]))
		return
	end
	local q, r = nil , false
	for s, t in i.KEYS do
		if d.key_name(t) then
			q = t
			break
		end
	end
	if not q and d.pad_on() then
		for s, t in i.PADS do
			if i.pad_val(t) > 0.5 then
				q, r = t, true
				break
			end
		end
	end
	if q and q == p.cand and r == p.pad then
		p.hold += o
	else
		p.cand, p.pad, p.hold = q, r, 0.0
	end
	if q and p.hold >= 1.0 then
		g[(r and "pad_" or "key_") .. p.slot.id] = q
		i.cap, i.rebind = nil, true
		i.relabel()
		i.save_settings()
		h(_ZS[97] .. p.slot.name .. " = " .. q)
		c.show(_ZS[98], p.slot.name, q)
	end
end
function i.menu_tick(o)
local p = i.bridge
	if not p then return end
	i.capture_tick(o)
	i.bind_extra()
	i.menu_t += o
	if i.menu_t < 1.0 then return end
	i.menu_t = 0.0
	pcall(function()
		p:poll()
		if i.page then i.page:set_toggle(_ZS[99], n.done) end
		p:sync()
	end)
end
function i.pad_log()
local o = vise.input
local p, q = pcall(o.pad_connected)
	local function r(s)
if type(s) ~= _ZS[100] then return "?" end
		local t, u = pcall(s)
		return t and tostring(u) or "?"
	end
	i.pad_seen = p and q == true
	h(string.format(_ZS[101], tostring(p and q), r(o.pad_backend),
		r(o.pad_type), r(o.pad_name)))
end
pcall(i.pad_log)

return i
