--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]] local _ZS={} do local m={} for i=0,255 do m[string.char(i)]=string.char((i*53+201)%256) end for s in string.gmatch((string.gsub("\171\211\181\229\181Y\229\152\200\200\239\210\239\041\060\176\210\002\059\171\211\181\200\171\031\171\060Y\210\210\181\181\041\060\060\060\041\059\171\211\181\239\210\176Y\200\171\210\152\176Yv\181\229\181\181\059\171\211\171\147\031Y\002\147\041\181\012\181\210\060\181\171\181\171\059\171\211\171\171\171\171\171\171\171\171\171\171\171\171\171\171\171\171\059\171\211\060\031\041\147Y\176\229\171\176\031Y\031\031\229\210v\059\0037\0037\032\002\2297\153\0027\153\0027U7U7U7U7\032\002\229TA\059\171\211\031\171v\200\002\060\229\210\176\181\002\229\200Y\229\176\059\0037U7UTA\059\171\211\031\171\152Y\002\041\031\147\200\200\176\060\229\176\210\060\059\171\211v\060\152\176\176\181v\012\152\176\229\147\012\210vv\059\171\211\181\229\031\181\031\031\229\012\012\210v\012Y\041\171\176\059\249\128\162\012\205\205\254\210\133\012\152\191\012\254\046\181\157\012\210\191\059\171\211\031Y\041\200v\176\012\171\041\229\041\176\229\152\239\239\059\171\211\171\176\176\002\200\210\181\181\171\031\171\002\181\181\147\210\059\171\211\171\041\200\239\041\147\210\041\147\012\041\210\012\012\060\229\059\046\181\157\012\210\191\205\205\181\215\046\210\186\254K\128\210\186\220K\254\041\133\046\244\254K\215\152P\012\133\254\210\046\215\215\012\210\191\128\046\017\059\171\211\147\041\031\031\176\229\031\229\031v\171\152\041\176\239\041\059\012\017\191\128\191P\205\205\254\181\215\046\210\186\254\012\017\191\128\191P\254\128\017\191\012\133\152\210\191\128\046\017\059\171\211Y\181\060\171\152\181\210\152\012\060\152\229\002\060\171\060\059B\095\037\032\177\230\059K\012\239\205\205\239\012\215\012\191\012\254K\012\239\059rw\1728\177T\124\235\205\219\059\219\206U\061\172r\095\195B\224\219\206\201\219\206\124\037B\219\0958Z\172\177\2198\1828\240\2198\095\219\095\003\172\219\172\177\143\059",".",m)),"([^%z]*)%z") do _ZS[#_ZS+1]=s end end

































local a = require("ZED_Core/ZED_Core")
local b, c, d = a.N, a.nat, a.SLOW
local e = {}


e.KEY = {
	drill = a.DRILL_PROP_KEY,
	charge = _ZS[1],
	charge_own = _ZS[2],
	cash = _ZS[3],
	holder = _ZS[4],
}
local f = _ZS[5]
b.ATTACH = { _ZS[6], _ZS[7] }
b.DETACH = { _ZS[8], _ZS[9] }
b.IS_ATTACHED = { _ZS[10], "h->b" }
b.ATTACHED_TO = { _ZS[11], "h->h" }
b.IS_MISSION_ENT = { _ZS[12], "h->b" }

function e.is(g, h)return "0x" .. string.upper(string.sub(tostring(g), 3)) == h end
function e.want(g)c(b.REQ_MODEL, g, false) end
function e.loaded(g)return c(b.MODEL_LOADED, g) == true end
function e.load(g, h)
e.want(g)
	for i = 1, h or 90 do
		if e.loaded(g) then return true end
		vise.wait(0)
	end
	return e.loaded(g)
end
function e.can_make()


local g, h = pcall(vise.native.resolve, _ZS[13])
	return g and h ~= nil and h ~= false
end
function e.make(g, h, i, j)return c(b.CREATE_OBJECT, g, h, i, j, false) == 1 end
function e.made(g)return c(b.IS_MISSION_ENT, g) == true end
function e.near(g, h, i, j, k, l)return c(b.CLOSEST_OBJ, g, h, i, j, k, f, l == true) end
function e.hold(g, h)c(b.FREEZE, g, h) end
function e.show(g, h)c(b.SET_VISIBLE, g, h) end
function e.solid(g, h, i)c(b.SET_COLLISION, g, h, h, i == true) end
function e.still(g)
e.hold(g, true)
	e.solid(g, false)
end
function e.ghost(g)
e.still(g)
	e.show(g, false)
end
function e.attach(g, h, i, j, k, l, m, n, o, p)
c(b.ATTACH, g, h, i, j, k, l, m, n, o, false, false, false, p == true, 2)
end
function e.detach(g, h, i)c(b.DETACH, g, h, i) end
function e.attached(g)return c(b.IS_ATTACHED, g) == true end
function e.holder(g)return c(b.ATTACHED_TO, g) end
function e.tough(g)pcall(vise.native.call, _ZS[14], "h,b->", g, false) end
function e.loose(g)
e.detach(g, true, true)
	e.solid(g, true)
	e.hold(g, false)
	pcall(vise.native.call, _ZS[15], "h,b->", g, true)
	pcall(vise.native.call, _ZS[16], "h->", g)
end

e.TAKE = { { _ZS[17], _ZS[18] }, { _ZS[19], _ZS[20] } }
function e.takeable(g, h, i)
local j = e.TAKE[i]
	if j then pcall(vise.native.call, j[2], "h,b->", g, not h) end
end


d.MINE = {}
d.HID = {}


function d.mine_pack()
local g = {}
	for h in pairs(d.MINE) do
		if type(h) == _ZS[21] and vise.native.handle_valid(h) then
			local i = {}
			for j = 1, #h do i[j] = string.format("%02X", string.byte(h, j)) end
			g[#g + 1] = table.concat(i)
		end
	end
	return g
end
pcall(function()
	local g = a.CFG.hot_state
	for h, i in ipairs(type(g) == "table" and type(g.mine) == "table" and g.mine or {}) do
		local j = string.gsub(i, "%x%x", function(j) return string.char((tonumber(j, 16) )) end)
		d.MINE[j] = true
	end
end)

function d.kill(g, h)
if g == nil or not d.MINE[g] then return false end
	d.MINE[g] = nil
	if not (vise.native.handle_valid(g) and c(b.ENTITY_EXISTS, g) == true) then return false end
	if e.attached(g) then e.detach(g, false, false) end
	if h then
		pcall(vise.native.call, _ZS[22], "buf->", buffer.fromstring(g))
	else
		c(b.DELETE_OBJECT, buffer.fromstring(g))
	end
	return true
end


function d.kill_all()
local g, h = {}, 0
	for i in pairs(d.MINE) do g[#g + 1] = i end
	for i, j in ipairs(g) do if d.kill(j) then h += 1 end end
	if h > 0 then a.log(_ZS[23] .. h .. _ZS[24]) end
	return h
end

function d.closest_old(g, h, i, j, k)
local l = {}
	for m, n in ipairs({ true, false }) do
		local o = e.near(g, h, i, j, k, n)
		if o then l[o] = true end
	end
	return l
end
function d.fresh_closest(g, h, i, j, k, l)
for m, n in ipairs({ true, false }) do
		local o = e.near(g, h, i, j, k, n)
		if o and vise.native.handle_valid(o) and not l[o] then
			d.MINE[o] = true
			return o
		end
	end
	return nil
end

e.kill, e.kill_all, e.before, e.new = d.kill, d.kill_all, d.closest_old, d.fresh_closest
return e
