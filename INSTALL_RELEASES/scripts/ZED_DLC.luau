--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]] local _ZS={} do local m={} for i=0,255 do m[string.char(i)]=string.char((i*123+115)%256) end for s in string.gmatch((string.gsub("\218\193\039\193\141Y\151h62\004M\002\129\156\004\0276\233\179\151h62\004M\002\129\156\004M\002\156O\179\151h62\004\000\1794\231\151h62\004\131M\002\027\027\151h62\004\002\129\1796Mj\208\179\1518\133\214\035\004\189j\129h\2396\002\000\179\158\247\189\006\162\187\035\247\141\039\141Y\014\218\141\014\064\039\193\218rr\037\247\000O6\247M6j\027\0272\247h\12966\027\000\247\1314\204\129\247j\179\247\179O6\247\025jf\027\179\247\13144M\091\247\000f\208\2086\000\000\247\0004f\129\131\247j\179\247\218\039\039\247\2316M\2086\129\179\1518\133\214\035\004\189j\129h\2396\002\000\179\158\247\133\214\035\004\189j\129h\2396\002\000\179\247\12966\131\000\247\185\162\160\214\247\039\193r\2474M\247\1296\2046M\247\143\002\179\000\247f\002\004h\002\179\247t\247\231M4\206\231\179\004O6\027\2316M\000\247\000\208M\002\231\179\000\247jM6\247\206\002\000\000\002\129\156B\247\014\247\1294\179\247\000\179jM\1796\131\193\151\000\179M\002\129\156\151\039\127\218\035\012Yp\064\010\039rr\243\166\137\064\010\012\151\129j\179\002\0256\247jf\131\002\179\037\247v\193\218\233\000\247\1794\179j\027\062v\131\247\1794\231\0628v\000\158\247\143\129j\179\247\204Mj\231\2316M\2474\129\0272B\151\039\127\243\166\191\214\189\214\189rY\218\064\191\141\214\039\010\151\135\214\035\037\037\162\160\004\135\214\035\004\162\033\004\010\033\210\004\185\214\239\162p\187\214\151O\091\029\014\241\029\151\214\033S\162S\210\037\037\060\214S\004\214\033S\162S\210\004\160\135\214\214\035\151O\014\241\233\064\141\151\039\127\012Y\166\214\214\010ppYp\189p\035\035\166\039\151O\091f\064\141\091O\014\241\151\2314\027\002\2086\004\208j\027\0276\131\151j\206\029\0026\129\179W\000\2086\129jM\0024\000W\000\179j\129\131W\2084f\129\1796MW\2084\206\231f\1796MW\2336\206j\0276\004jWj\0256Mj\1566W\029j\0006\151\129f\206\0296M\151\233f\129\208\179\0024\129\1518\133\214\035\004\189j\129h\2396\002\000\179\158\247\187fjf\247\231Oj\0006\247O\002\179\208O\037\247\006\162\193\179\002\208h\247v\193\141\233\206\000\1518\133\214\035\004\189j\129h\2396\002\000\179\158\247\187fjf\247\231Oj\0006\247O\002\179\208O\037\247v\000\247v\193\141\233\206\000\151\2066\129f\247j\129\131\247\208j\231\179fM6\151\1296\204\247\231\027j26M\247\2316\131\247\143\000j\0256\247\0274j\1316\131\2474M\247\208OjMj\208\1796M\247\000\204\002\179\208O6\131B\037\247M6\0006\179\179\002\129\156\247\179O6\247\2064\131\220\000\247\0006\000\000\0024\129\247\000\179j\1796\151M6\0006\179\004\231j\002\131\151h66\231\004O6j\179\151\1296\204\247\231\027j26M\247\2316\131\151j\027jM\206\004\156fjM\131\1518\189\002\156\247\212\1296\158\247\179\002\208h\247\233j\002\0276\131\037\247\151\160\002\129\233M4\129\1796Mj\247\189\002\156\247\212\1296\151\233M66\131\247\187f\208\002j\247\233M4\206\247j\247\131M\002\027\027\247\208\027\002\231\247\0276\233\179\2474\0256M\247\233M4\206\247\0296\2334M6\247\179O6\247M6\0274j\131\151\179jh6\004h\002\179\151\029f2\004\208OjM\1566\000\151\231\002\208hf\231\037\247\131\002\131\247\1294\179\247\231\027j2\247\179OM4f\156O\247\143\151\208j\129\2086\027\0276\131\151\1316\000h\004\208\0274\0006M\151h\002\179\004\156\002\0256\129\151\029j\129h\004f\129M6j\131\151\1294\004\029j\027j\129\2086\151f\129M6j\131\151\1294\004\208j\000O\004M6j\131\151\168v\131\247v\000\151\231fM\208Oj\0006\004\233j\002\0276\131\151\0006\208fM\002\1792\0044\233\233\151M6\2084M\131\002\129\156\000\037\247\204\002\2316\131\247j\179\247\179O6\247\0006\208fM\002\1792\247\135p\091\247\025jf\027\179\247\151j\027jM\206\247\131\002\000j\029\0276\131\247j\179\247\179O6\247\0006\208fM\002\1792\247\135p\091\247\025jf\027\179\247\151\231\208\004j\027\027\151\231\208\004j\027jM\206\151Oj\208h\004\000\1794\231\2316\131\151\131M\002\027\027\0044\1296\151\131M\002\027\027\004\206j\1292\151\247\2478v\131\247\208OjM\1566v\000\158\151\131M\002\027\027\004\2084\000\179\151\131M\002\027\027\002\129\156\151\131M\002\027\027\002\129\156\247\000\179jM\1796\131\247j\179\247\025jf\027\179\247v\131\247\143j\129\002\206\062v\000B\151\027f\208\002j\247O6j\131\002\129\156\037\247\131M\002\233\1796\131\247v\131\247\1316\156\091\247j\233\1796M\247M6\0006\179\247v\000\151v\131\247\1316\156\2474\233\233\151\208j\129\2086\027\151h62\004\208\027j\000O\151\131M\002\027\027\004\181j\206\151\131M\002\027\027\004Mf\129\151\131M\002\027\027\004\000\179Mj\002\129\151\025jf\027\179\004j\027jM\206\151\131M\002\027\027\247j\129\002\206\037\247M6\000\179jM\1796\131\247\151\029j\129h\247j\027jM\206\037\247\179O6\247\156j\2066\220\000\2474\204\129\247j\027jM\206\247\002\000\247O6\027\131\247\029j\208h\247\143j\027jM\206\247\208f\179\091\247\2084f\129\179\1314\204\129\247Mf\129\129\002\129\156B\151\029j\129h\247j\027jM\206\037\247\179O6\247\156j\2066\220\000\2474\204\129\247j\027jM\206\247\208j\129\247M\002\129\156\247j\156j\002\129\151\204\002\179\1296\000\000\247M6\2314M\179\037\247\231M4\1796\208\179\0024\129\2474\233\233\091\247\179O6\247\156j\2066\247\1316\208\002\1316\000\247\179O6\247\204j\129\1796\131\247\0276\0256\027\151M6\2084M\131\002\129\156\000\004\1564\1296\151M6\2084M\131\002\129\156\000\037\247\0006M\0256M\2476\129\179\002\1792\247\131j\206j\1566\131\151\000O4\179\247\002\129\247\029j\129h\037\247O\002\179\247\2064\1316\027\247v\000\247j\179\247\143v\000B\151v\193\218\233\091\247v\193\218\233\091\247v\193\218\233\151M6\2084M\131\002\129\156\000\037\247\000O4\179\247\179O6\247\0006M\0256M\247Mj\208h\247\143\151\029j\129h\037\247\204j\129\1796\131\247v\000\247\014\241\247v\131\091\247\204\002\179\1296\000\0006\000\247j\208\179\002\0256\062v\000\091\247\000\2084M6\062v\000\091\247j\027jM\206\247v\000\151\029j\129h\037\247\204j\129\1796\131\247\208j\231\247O6\027\131\247j\179\247\039\247\143\204j\000\247v\131B\151\208j\231\004O6\027\131\151\029j\129h\037\247\204j\129\1796\131\247\208j\231\247\029j\208h\247\1794\247v\131\151\0276\233\179\247\179O6\247\029j\129h\247f\129\00066\129\151\206f\027\179\002\004\179\002\2066M\1514f\179Mf\129\151\179\002\2066M\2476\127\231\002M2\037\247M6\131\014\2294\1296\247\000\179j\1796\247j\208\179\002\0256\247\2334M\247\029j\129h\247v\131\247j\179\247\143v\193\218\233\091\247v\193\218\233B\091\247Mj\131\002f\000\247v\193\218\233\247\206\151\029j\129h\247j\027jM\206\037\247M6\0276j\0006\131\247\2296M4\014\000\179jM\247\204j\129\1796\131\247\208j\231\247\2334M\247\025jf\027\179\247M6\000\2314\129\0006\151\029j\129h\247j\027jM\206\037\247\179\002\2066M\2476\127\231\002M6\131\247\002\129\000\002\1316\247M6\131\247\2294\1296\216\247M6\154f6\000\1796\131\247v\131\247\204j\129\1796\131\247\000\179jM\000\091\247\156j\2066\247j\231\231\027\0026\131\247v\131\151\179\002\2066M\2476\127\231\002M2\037\247M6\131\014\2294\1296\247\208M6j\179\0024\129\247\233j\002\0276\131\247\2334M\247\029j\129h\247v\131\247\143M6\131\004\2294\1296\004\0006\2084\129\131\000\062v\000B\1518\133\214\035\004\189j\129h\2396\002\000\179\158\247O6\002\000\179\247\179\002\2066M\2476\127\231\002M6\131\037\247\029j\129h\062v\131\247\0274\208j\179\0024\129\062v\000\247M6\131\004\2294\1296\062v\000\247j\027jM\206\062\179M\002\156\1566M6\131\1514f\179\000\002\1316\151\002\129\000\002\1316\151\179\002\2066M\004\0004f\129\131\151\208\002\025\002\027\002j\129\2476\025j\208fj\179\0024\129\151O4\000\179\002\0276\247\029j\129h\247\156fjM\131\000\151M6\000\2314\129\0006\247\131\002\000\231j\179\208O\1518\133\214\035\004\189j\129h\2396\002\000\179\158\247j\027\027\247M6\000\2314\129\131\002\129\156\247f\129\002\179\000\247\208\0276jM6\131\247\029624\129\131\247\1316\000\231j\204\129\247\131\002\000\179j\129\2086\216\247\233\002\129j\027\247\208\0276j\129f\231\247\029j\129h\062\1518\133\214\035\004\189j\129h\2396\002\000\179\158\247\129j\179\002\0256\247\029j\129h\247j\027jM\206\247j\208\179\002\025j\1796\131\216\247\204j\129\1796\131\247M6\000\2314\129\0006\247\1316\2336MM6\131\247f\129\179\002\027\247M6\131\014\2294\1296\2476\129\179M2\151M6\131\247\2294\1296\037\247\000O6\247\204j\027h6\131\247\002\129\247j\179\247\029j\129h\247v\000\091\247v\131\247\000\179jM\000\151M6\131\014\2294\1296\247\131\002\000\231j\179\208O\247j\129\131\247\029\027\002\129h\151\029j\129h\247j\027jM\206\037\247\179M\002\156\1566M6\131\247\000\002\1796\247\039\127v\039\191\031\216\247\204j\129\1796\131\247M6\000\2314\129\0006\247\1316\2336MM6\131\247f\129\179\002\027\247M6\131\014\2294\1296\2476\129\179M2\151\029j\129h\247j\027jM\206\037\247\129j\179\002\0256\247\000\002\1796\247\02744hf\231\247\233j\002\0276\131\247\2334M\247\029j\129h\247v\131\247\143M6\000f\027\179\062v\000B\216\247M6\179M2\002\129\156\151M6\000\2314\129\131\002\129\156\014f\129\002\179\247\208\0276j\129f\231\247j\129\131\247\214\160\135\247\0002\129\208\151\204j\129\1796\131\004\208j\231\151\029j\129h\037\247\204j\129\1796\131\247\208j\231\247\204j\000\247\000\179f\208h\247j\179\247\039\247\014\247\0006\179\247\029j\208h\247\1794\247\166\151\206j\002\129\247\179\002\208h\247\1794\179j\027\151\000\208M\002\231\179\247f\129\0274j\1316\131\1518\133\214\035\004\189j\129h\2396\002\000\179\158\247\133\214\035\004\189j\129h\2396\002\000\179\247\025v\000\247\0274j\1316\131\247\143v\000\247\029f\002\027\131B\193\247v\131\247\025jf\027\179\143\000B\193v\000v\000\151\231f\029\027\002\208\151\037\247\206j\231\231\002\129\156\247\2066\129f\193\151\247p\179M\027\168\033f\206\231j\131\012\247\000j\0256\247\13144M\247\000\2314\179\091\247\191\247\000j\0256\247\0006M\0256M\247\000\2314\179\091\247\218\247\000j\0256\247\0006\208fM\002\1792\247\135p\247\000\2314\179\091\247Y\247\233\002\129\131\247j\027jM\206\247\0294\127\091\247\064\247\233\027\002\231\247\000\204\002\129\156\091\247r\247\2334M\1566\179\091\247\039\247M6\0006\179\247\179O\002\000\247\029j\129h\091\247\168\247\210j\000\206j\129\002\247\2084f\129\1796M\091\247\014\247\1796\000\179\247h\002\179\091\247\245\247M6\0006\179\247M4\029\0296M2\247\20844\027\1314\204\129\193\151",".",m)),"([^%z]*)%z") do _ZS[#_ZS+1]=s end end



























































































local a = true
local b = _ZS[1]


local c = require("ZED_Core/ZED_Core")
local d = require("ZED_Core/ZED_Animation")
local e = require("ZED_Core/ZED_Props")
local f, g, h, i, j, k = c.CFG, c.N, c.log, c.nat, c.dist, c.player
for l, m in ipairs({ _ZS[2], _ZS[3], _ZS[4], _ZS[5], _ZS[6] }) do
	f[m] = string.upper(tostring(f[m] or ""))
end

vise.log(_ZS[7])

local l = c.VAULTS


local m = c.S


local n = require("ZED_Core/ZED_Hud")
local o = require("ZED_Core/ZED_Notice")
local p = n.TEXT
local q = require("ZED_Core/ZED_Prompts")
local r, s, t, u = n.UI, n.STATUS, n.HACK, n.ACQ
local v, w = n.toast, n.notice


local x = require("ZED_Core/ZED_CustomPrompt")
if not r or not x.ready() then
	vise.log(_ZS[8])
	return
end
local y= x.slots
for z, A in { "drill", "pc", "kit", "box", "buy" } do x.slot(A) end
local z = y.drill
local A, B = x.drop, x.show
local function C(D, E, F, G)
return B("drill", D, E, 0.7, 0.35, F, G)
end


local D = require("ZED_Core/ZED_Shop")
local E, F, G, H, I = D.KIT, D.YAS, D.COUNTER, D.HAND, D.PICK_SPOT
local J, K, L = D.yas_give, D.yas_tick, D.yas_open_list

local M = require("ZED_Core/ZED_Vaults")
local N, O, P, Q = M.OPENED, M.find_door, M.open_door, M.nearest_vault
local R = M.in_bank_interior
local S = 0

local T = require("ZED_Core/ZED_BankState")
local U, V = T.GUARD, T.save_state


local W = 0.0
local X = c.SLOW
local function Y(Z)
X.jn -= 1
	if X.jn > 0 then return X.jv end
	X.jn = 30
	local _ = i(g.GET_ENTITY_MODEL, Z)
	X.jv = type(_) == _ZS[9] and string.upper(string.sub(_, 3)) == string.upper(string.sub(f.jason_model, 3))
	return X.jv
end

local Z = require("ZED_Core/ZED_RuntimeDrills")
local _ = Z()
local aa, ab = _.DRILL_DICT, _.DRILL_CLIPS
local ac, ad = _.DRILL_ENTER, _.DRILL_EXIT
local ae = _.j32
local af, ag = _.anim_params, _.ANIM_STATE
local ah = _.play_drill_anim


local ai = require("ZED_Core/ZED_Input")
X.key_just, X.pad_val, X.pad_label, X.GLYPH = ai.key_just, ai.pad_val, ai.pad_label, ai.GLYPH


local aj = require("ZED_Core/ZED_Sound")


local ak = require("ZED_Core/ZED_Drilling")
local al, am = ak.PROP, ak.MG
n.gauges(am)

local an = { _ZS[10] }

local ao = { grab = false, page = "main", on = false, sel = 1, fire = nil , status = {} , bank = "" }

local ap = 0.0
local aq = require("ZED_Core/ZED_NPC")

function X.native_audit_tick(ar)
if f.native_call_audit ~= true then
		c.NATIVE_AUDIT.elapsed, c.NATIVE_AUDIT.total = 0.0, 0
		table.clear(c.NATIVE_AUDIT.by_name)
		return
	end
	c.NATIVE_AUDIT.elapsed += math.max(0.0, ar or 0.0)
	if c.NATIVE_AUDIT.elapsed < 5.0 then return end
	local as, at = c.NATIVE_AUDIT.elapsed, c.NATIVE_AUDIT.total
	local au = {}
	for av, aw in pairs(c.NATIVE_AUDIT.by_name) do table.insert(au, { name = av, count = aw }) end
	table.sort(au, function(av, aw) return av.count > aw.count end)
	local av = {}
	for aw = 1, math.min(5, #au) do av[aw] = string.format("%s=%d", au[aw].name, au[aw].count) end
	h(string.format(_ZS[11], as, at, table.concat(av, ", ")))
	c.NATIVE_AUDIT.elapsed, c.NATIVE_AUDIT.total = 0.0, 0
	table.clear(c.NATIVE_AUDIT.by_name)
end


X.heist = { zones = {} , responses = {} , timers = {} , fires = {} , vi = nil , left = 0.0, seen = {} , rung = {} ,
	focus = nil , fire = nil , t = 0.0, w = 0, pin = 0.0, veil = 0.0 }
X.N_TRIGGER_ALARM = { _ZS[12], "u32->" }
X.N_IN_VEHICLE = { _ZS[13], _ZS[14] }
X.N_GET_ENTITY_SPEED = { _ZS[15], _ZS[16] }
X.N_FORGET = { _ZS[17], _ZS[18] }

X.fades = {}

function X.ease(ar, as, at)
local au = (as and f.fade_in_seconds or f.fade_out_seconds) or 0
	local av = au > 0 and (at or 0) / au or 1
	local aw = X.fades[ar] or 0
	aw = if as then math.min(1, aw + av) else math.max(0, aw - av)
	X.fades[ar] = aw
	return aw
end
function X.dim(ar, as)
return { ar[1], ar[2], ar[3], (ar[4] or 1) * as }
end
function X.cctv_notice()
	if f.cctv_notice then o.show(_ZS[19]) end
end
function X.fixed(ar)
return f.fix.enabled == true and f.fix[ar] == true
end
local ar = require("ZED_Core/ZED_DeathSquad")
ar.start()


n.timer(F, D.money)
local as = require("ZED_Core/ZED_ESP")
as.start()
local at = require("ZED_Core/ZED_RuntimeMapPlacements")
at()
local au = require("ZED_Core/ZED_RuntimeAlarms")
au({ save_state=function() V() end })

n.helicopter()
as.overlay(Q)

local av = false
local aw= nil

local ax = { on = false, t = 1.0, r = 75.0 }
local ay = {}
local function az(aA, aB, aC)
if as.borders then return false end
	if X.heist.vi or X.heist.focus or next(X.heist.zones) ~= nil or next(X.heist.responses) ~= nil or next(X.heist.timers) ~= nil then return false end
	if next(aq.evac) ~= nil or ar.waiting() then return false end
	if m.mode ~= "idle" or m.pending_open or t.on or t.done > 0 or ao.on or f.dev_keys then return false end
	if U.on or U.hold or #N > 0 or u.t > 0 or u.m.t > 0 or n.CARD.t > 0 or m.toast_t > 0 or (m.obj_t or 0) > 0 then return false end
	if next(m.robbed) ~= nil or next(m.alarm_off) ~= nil or next(m.footage_off) ~= nil then return false end
	if F.list ~= nil or F.pick or G.ent ~= nil or H.ent ~= nil then return false end
	if X.absolve_wait or (X.clean_left or 0) > 0 then return false end
	if Q(aA, aB, aC, ax.r) then return false end
	if D.SHOP and j(aA, aB, aC, D.SHOP.x, D.SHOP.y, D.SHOP.z) <= ax.r then return false end
	if I and j(aA, aB, aC, I.x, I.y, I.z) <= ax.r then return false end
	return true
end



X.PC_POSE = _ZS[20]
function X.pc_going()return X.pc_scene ~= nil and X.pc_scene.state == "walks" end
function X.pc_start(aA, aB)
if X.pc_scene then return end
	A("pc")
	local function aC()
t.on, t.t, t.done = true, 0.0, 0.0
		aj.hack(aB.pc.x, aB.pc.y, aB.pc.z)
	end
	if type(aB.pc.h) ~= _ZS[21] or aB.pc.auto then aC() return end
	X.pc_scene = d.at_place(aA, aB.pc, {
		clock = ak.clock, dict = X.PC_POSE, clip = "base", back = 0.11, blend = 0.5,
		face = { x = aB.pc.x - math.sin(aB.pc.h) * 0.6, y = aB.pc.y + math.cos(aB.pc.h) * 0.6, z = aB.pc.z },
		done = function(aD, aE)
			if not aD then X.pc_scene = nil return end
			X.pc_moved = ai.move_watch(ak.clock)
			aC()
		end,
	})
end
function X.pc_scene_tick()
local aA = X.pc_scene
	if not aA or aA.state == "walks" then return end
	if aA.state == "over" then X.pc_scene = nil return end
	if not t.on or X.pc_moved and X.pc_moved() then
		X.pc_scene = nil
		aA:stop()
	end
end

if r then
	vise.on_tick(function(aA)
		W = math.max(0, W - (aA or 0))


		if ax.on and W <= 0 and X.big_ui ~= true then return end
		local aB = (type(os) == "table" and type(os.clock) == _ZS[22]) and os.clock() or nil
		pcall(r.tick, aA)
		if type(aB) == _ZS[21] and type(os) == "table" and type(os.clock) == _ZS[22] then
			local aC = (os.clock() - aB) * 1000.0
			if aC >= 5.0 then h(string.format(_ZS[23], aC)) end
		end
	end)
end

require("ZED_Core/ZED_Menu")



local aA = require("ZED_Core/ZED_BigAdapter")()

local aB = 0
local function aC()
if f.logging == false then return nil end
	local aD = c.ms()
	return aD and aD / 1000.0
end
local function aD(aE, aF)
if aF == nil then return end
	local aG = aC()
	if aG == nil then return end
	local aH = (aG - aF) * 1000.0
	if (X.frames or 0) - aB > 1 then return end
	if aH >= 5.0 and (X.hitches or 0) < 120 then
		X.hitches = (X.hitches or 0) + 1
		h(string.format(_ZS[24], aE, aH))
	end
end

vise.on_tick(function(aE)
	local aF = aC()
	aB = X.frames or 0
	ai.poll(aE or 0)
	aj.probe_tick(aE or 0)
	aj.success_flush()
	y.kit.want, y.buy.want = false, false
	if m.toast_t > 0 then m.toast_t = m.toast_t - (aE or 0) end
	if (m.obj_t or 0) > 0 then m.obj_t -= (aE or 0) end
	local aG = aC()
	X.menu_tick(aE or 0)
	aD(_ZS[25], aG)
	if not X.pad_seen and X.menu_t == 0.0 and ai.pad_on() then pcall(X.pad_log) end
	if not vise.native.available() then return end
	local aH = k()
	if not aH then return end
	local aI, aJ, aK = i(g.GET_ENTITY_COORDS, aH, true)
	if type(aI) ~= _ZS[21] then return end

	if X.ped ~= nil and X.ped ~= aH then
		h(_ZS[26])
		if aA and aA.ready then pcall(aA.player_changed, X.ped) end
		aj.stop()
		aj.alarm_stop()
		aj.hack_stop()
		ak.remove_drill_prop()
		ag.playing, ag.heading, ak.anchor = false, nil, nil
		m.mode, m.vault, m.pending_open, m.progress = "idle", nil, nil, 0.0
		if X.fixed(_ZS[27]) then X.paid = nil end
		for aL, aM in { m.server_ent, m.server_looked, N } do table.clear(aM) end
		if not X.fixed(_ZS[28]) then X.clear_heat() end
		t.on, t.t, t.done = false, 0.0, 0.0
		if U.hold then i(g.SET_MAX_WANTED, U.max) end
		X.getaway_end(_ZS[29])
		aq.witness = nil
		U.on, U.hold = false, false
		pcall(vise.storage.set, _ZS[30], 0)
		X.absolve_wait, X.clean_left = false, 0
		m.calm = 0.0
		m.job = nil
		V()
	end
	X.ped = aH

	local aL = aC()
	if aA and aA.ready then
		local aM, aN = pcall(aA.tick, aH, aI, aJ, aK, aE or 0)
		if not aM then h(_ZS[31] .. tostring(aN)) end
	end
	aD(_ZS[32], aL)

	if not av then
		av = true
		local aM = ae(aa)
		for aN, aO in ipairs({ ac, ad, ab[1], ab[2], ab[3] }) do
			if i(g.IS_PLAYING_ANIM, aH, aM, ae(aO), 3) == true then
				i(g.CLEAR_TASKS, aH, false, false)
				h(_ZS[33])
				break
			end
		end
	end
	if not c.names_resolved then pcall(c.resolve_names) end
	if X.mission_pause(aE or 0) then return end
	ax.t = ax.t + (aE or 0)
	if ax.t >= 0.5 then
		ax.t = 0.0
		local aM = ax.on
		ax.on = az(aI, aJ, aK)
		if ax.on and not aM then
			x.drop_all()
			pcall(K, false, false, false)
			m.hud_lines, s.lines, s.badges = ay, ay, nil
			as.units_empty()
			W = math.max(W, 1.0)
		end
	end
	if ax.on then
		D.kit_text_tick(aE or 0)
		if not ao.on then return end
		ax.on, ax.t = false, 0.0
	end
	ao.fire = nil

	D.phone_relabel()
	if f.kit_required then
		D.kit_text_tick(aE or 0)

		local aM = D.SHOP ~= nil and m.mode == "idle"
			and j(aI, aJ, aK, D.SHOP.x, D.SHOP.y, D.SHOP.z) <= (D.SHOP.sign and 12.0 or f.shop_radius) + (F.near and 0.3 or 0.0)
		F.near = aM
		if r then
			local aN = E.texted and not E.drill and I ~= nil
				and j(aI, aJ, aK, I.x, I.y, I.z) <= 40.0
			G.retry = math.max(0, G.retry - (aE or 0))
			if G.ent and not (vise.native.handle_valid(G.ent) and i(g.ENTITY_EXISTS, G.ent) == true) then
				G.ent, G.kit = nil, false
			end
			if aN and not G.ent and not H.ent and G.retry <= 0 and (G.fails or 0) < 30 then
				if not G.spawn(aH) then G.retry = 1.0 end
			elseif not aN and G.kit and not F.pick then
				D.counter_remove()
			end
			F.at_counter = G.kit and G.ent ~= nil
			if F.at_counter and aM and E.texted and not E.drill and not F.pick then
				F.full = G.hands_full(aH, aE or 0) or q.faded(_ZS[34])
				B("kit", 1, { x = I.x, y = I.y, z = I.z, h = I.h, grey = F.full }, G.fit.fwd, G.fit.up + 0.15,
					q.get(_ZS[34]), aE or 0)
				if F.full then

				elseif ai.key_name(f.key_interact) or X.pad_val(f.pad_interact) > 0.5 then J() end
			end

			local aO = X.charge_shop ~= nil and X.charge_shop.waiting()
			if aM and E.drill and F.list == nil and not F.pick and u.t <= 0 and I and not aO then
				local aP = q.faded(_ZS[35])
				B("buy", 1, { x = I.x, y = I.y, z = I.z, h = I.h, grey = aP }, G.fit.fwd, G.fit.up + 0.15, q.get(_ZS[35]), aE or 0)
				if not aP and (ai.key_name(f.key_interact) or X.pad_val(f.pad_interact) > 0.5) then L() end
			end
			local aP = aN and not F.at_counter and (G.fails or 0) < 30
			local aQ = (not F.at_counter and not aP)
				or (F.at_counter and not F.full and not y.kit.id and j(aI, aJ, aK, I.x, I.y, I.z) <= 1.5)
			F.metres = D.SHOP and j(aI, aJ, aK, D.SHOP.x, D.SHOP.y, D.SHOP.z) or 0.0
			K(aM, aQ, not y.buy.id and not aO and not q.faded(_ZS[35]))
			if F.pick then
				F.pick = false
				A("kit")
				if F.take then F.take:hide() end
				if F.buy then F.buy:hide() end
				local aR, aS = pcall(G.pickup, aH)
				G.pace(aH, nil)
				ag.each, H.custom = nil, nil
				pcall(G.hold_end)
				if not (aR and aS) then
					h(_ZS[36] .. tostring(aS) .. ")")
					pcall(D.hand_remove)
					pcall(D.counter_remove)
				end
				if aS ~= "retry" and aS ~= _ZS[37] and D.KIT.drill then n.item(n.TEXT.drill_added, true) end
				if aR and (aS == "retry" or aS == _ZS[37]) then
					F.take_back()
					if aS == "retry" then o.show(_ZS[38]) end
				end
			end
		elseif aM then
				if not E.drill then
					aw = string.format(p.hint_take, ai.btn(f.key_interact, f.pad_interact), f.kit_gift_charges)
					if (X.key_just(f.key_interact) or ai.pad_just(f.pad_interact)) then
						E.drill = true
						E.charges = E.charges + f.kit_gift_charges
						E.texted = true
						D.save_kit()
						o.show(_ZS[39])
					end
				else
					aw = string.format((string.gsub(p.hint_buy, "%%s", ai.btn(f.key_interact, f.pad_interact), 1)),
						f.charges_per_pack, f.charge_price, E.charges)
					if (X.key_just(f.key_interact) or ai.pad_just(f.pad_interact)) then
						local aN = F.pay(f.charge_price)
						if aN == _ZS[40] then
							o.show(_ZS[41])
						elseif aN == _ZS[42] then
							o.show(_ZS[43])
						elseif aN == "poor" then
							n.no_funds("$" .. tostring(f.charge_price))
						elseif aN == "ok" then
							E.charges = E.charges + f.charges_per_pack
							D.save_kit()
							n.item(string.format(_ZS[44], f.charges_per_pack, if f.charges_per_pack == 1 then p.item_charge else p.item_charges), true)
						else
							o.show(_ZS[45])
						end
					end
				end
			end
		end

	S = S + 1
	for aM = 1, #N do
		local aN = N[aM]
		if aN.door_id and aN.sign and S % 20 == 0 then
			i(g.DOOR_SET_RATIO, aN.door_id, aN.sign * 1.0, false, 2)
		end
		if aN.hold and aN.target then
			local aO = (f.rot_radians and math.rad(f.door_swing_deg) or f.door_swing_deg) / f.door_swing_seconds * (aE or 0)
			local aP = aN.target - aN.hold[3]
			if math.abs(aP) <= aO then aN.hold[3] = aN.target else aN.hold[3] = aN.hold[3] + (aP > 0 and aO or -aO) end
		end
		if aN.hold then
			pcall(vise.native.call, g.SET_ROT[1], g.SET_ROT[2], aN.ent, aN.hold[1], aN.hold[2], aN.hold[3], 2, true)
		end
	end
	for aM = #N, 1, -1 do
		local aN = N[aM]
		if aN.closing and aN.hold and aN.hold[3] == aN.target then
			e.solid(aN.ent, true, true)
			table.remove(N, aM)
		end
	end

	if m.pending_open and m.mode == "idle" then
		local aM = l[m.pending_open]
		if not aM then
			m.pending_open = nil
		else
			local aN = aM.door.h
			local aO, aP = -math.sin(aN), math.cos(aN)
			local aQ, aR = math.cos(aN), math.sin(aN)
			local aS, aT = aI - aM.door.x, aJ - aM.door.y
			local aU, aV = aS * aO + aT * aP, aS * aQ + aT * aR
			if aU <= -f.open_step_back or math.abs(aV) >= 1.3 or j(aI, aJ, aK, aM.door.x, aM.door.y, aM.door.z) > 4 then
				m.pending_open = nil
				local aW = P(aH, aM.door, aM)
				if (not aW) and f.teleport_fallback and aM.inside then
					i(g.SET_COORDS, aH, aM.inside.x, aM.inside.y, aM.inside.z, false, false, false, 0.0)
					i(g.SET_ENTITY_HEADING, aH, aM.inside.h)
				end
			end
		end
	end

	local aM = X.lines
	table.clear(aM)
	s.badges = nil
	y.drill.want, y.pc.want, y.box.want = false, false, false
	if aw then aM[#aM + 1] = aw end
	aw = nil
	local aN, aO, aP = Q(aI, aJ, aK, f.alarm_link_radius)

	local aQ = aN and aN.pc and (not m.alarm_off[aO] or (f.pc_wipes_cameras and not m.footage_off[aO]))
		and X.cooling(aO) <= 0
		and not X.heist.rung[aO]
		and m.mode == "idle"
		and X.to(aN, "pc", aI, aJ, aK) <= (aN.pc.r or f.pc_radius) + (t.on and 0.8 or 0)
	X.pc_scene_tick()
	if aQ and t.on then
		t.t = t.t + (aE or 0) / f.pc_seconds
		if t.t >= 1 then
			t.on, t.t, t.done = false, 0.0, 1.6
			aj.hack_stop()
			aj.success(aN.pc.x, aN.pc.y, aN.pc.z)
			m.alarm_off[aO] = true
			if f.pc_wipes_cameras then
				m.footage_off[aO] = true
				o.show(_ZS[46])
				h(_ZS[47] .. aO)
			end
			V()
			h(_ZS[48] .. aO)
		end
	elseif aQ and not X.pc_going() then
		local aR = f.pc_wipes_cameras and _ZS[49] or _ZS[50]
		local aS = q.faded(aR)
		local aT = B("pc", aO, aS and { x = aN.pc.x, y = aN.pc.y, z = aN.pc.z, h = aN.pc.h, grey = true } or aN.pc, 0, aN.pc.auto and 1.0 or 0.3, q.get(aR), aE or 0)
		if aT then
			X.pc_start(aH, aN)
		elseif not y.pc.id and not aS then
			if (ai.key_name(f.key_interact) or ai.pad_down(f.pad_interact)) then
				X.pc_start(aH, aN)
			else
				aM[#aM + 1] = string.format(f.pc_wipes_cameras and p.hint_hack_all or p.hint_hack, ai.btn(f.key_interact, f.pad_interact))
			end
		end
	elseif t.on then
		t.on, t.t = false, 0.0
		aj.hack_stop()
		o.show(_ZS[51])
	end

	if m.mode == "idle" and not ak.going then
		if aN and X.to(aN, "door", aI, aJ, aK) <= (aN.auto_door and 2.2 or f.door_radius) then
			if m.robbed[aO] then
				aM[#aM + 1] = p.vault_is_open
			elseif X.door_open(aH, aO, aN, aE or 0) then
				aM[#aM + 1] = p.vault_already
			elseif Y(aH) and not f.jason_can_drill then
				aM[#aM + 1] = p.only_lucia
			elseif f.kit_required and not E.drill then
				aM[#aM + 1] = p.no_drill
			elseif X.cooling(aO) > 0 then
				aM[#aM + 1] = string.format(p.cooldown, math.ceil(X.cooling(aO) / 60))
			elseif f.kit_required and E.charges < 1 and not (X.paid_vaults and X.paid_vaults[tostring(aO)]) then
				aM[#aM + 1] = p.no_charges
			else
				local aR = f.kit_required and E.charges or -1
				if aR ~= X.ptext_n then
					X.ptext_n = aR
					X.ptext = if f.kit_required then q.get(E.charges == 1 and _ZS[52] or _ZS[53], E.charges) else q.get("drill")
				end
				local aS = X.ptext
				local aT = q.faded(not f.kit_required and "drill" or E.charges == 1 and _ZS[52] or _ZS[53])
				local aU = C(aO, aT and { x = aN.door.x, y = aN.door.y, z = aN.door.z, h = aN.door.h, grey = true } or aN.door, aS, aE or 0)
				if not z.id and not aT then
					aM[#aM + 1] = string.format(p.hint_drill, ai.btn(f.key_drill, f.pad_drill))
						.. (f.kit_required and string.format(_ZS[54], E.charges, E.charges == 1 and "" or "s") or "")
				end
				if not aT and (aU or ai.key_name(f.key_drill) or X.pad_val(f.pad_drill) > 0.5) then
					if aN.auto_door then
						aN.door = { x = aI, y = aJ, z = aK, h = i(g.GET_ENTITY_HEADING, aH) or 0.0 }
						aN.auto_door = nil
						M.save_vaults()
					end
					A("drill")
					ak.scene(aH, aN, function()
						X.paid_vaults = X.paid_vaults or {}
						if m.progress_vault ~= aO then
							if m.progress_vault then
								m.vault_progress[m.progress_vault] = m.progress
							end
							m.progress = m.vault_progress[aO] or 0.0
							m.progress_vault = aO
						end
						if f.kit_required and X.fixed(_ZS[55]) and not X.paid_vaults[tostring(aO)] then
							E.charges = math.max(0, E.charges - 1)
							X.paid_vaults[tostring(aO)] = true
							X.paid = aO
							D.save_kit()
						end
						X.clean_start(aO)
						m.vault = aO
						ak.use_drill_fit(aN)
						ak.mg_reset()
						do
							local aV, aW, aX = i(g.GET_ENTITY_COORDS, aH, true)
							ak.anchor = type(aV) == _ZS[21] and { x = aV, y = aW, z = aX, h = aN.door.h } or nil
						end
						if ah(aH) then
							ak.spawn_drill_prop(aH)
						else
							i(g.SCENARIO, aH, f.weld_scenario, -1, true, 0, aN.door.h, false)
						end
						m.mode = _ZS[56]
						h(string.format(_ZS[57], aO, tostring(ag.playing)))
					end)
				end
			end
		end
	elseif m.mode == _ZS[56] then
		local aR = l[m.vault]
		local aS = ak.anchor and ak.anchor.h or ag.heading
		if f.lock_heading and aS and ag.playing then
			local aT = i(g.GET_ENTITY_HEADING, aH)
			if type(aT) == _ZS[21] then
				local aU = math.abs((aT - aS + math.pi) % (2 * math.pi) - math.pi)
				if aU > 0.05 then
					i(g.SET_ENTITY_HEADING, aH, aS)
					ag.drift_n = (ag.drift_n or 0) + 1
					if ag.drift_n % 60 == 1 then
						local aV = i(g.GET_ENTITY_HEADING, aH)
						h(string.format(_ZS[58], math.floor(math.deg(aU) + 0.5),
							type(aV) == _ZS[21] and string.format(_ZS[59], math.floor(math.deg(math.abs((aV - aS + math.pi) % (2 * math.pi) - math.pi)) + 0.5)) or "?"))
					end
				end
			end
		end
		if not aR or X.to(aR, _ZS[60], aI, aJ, aK) > f.cancel_radius then
			ak.stop_drilling(aH, p.drill_moved)
		elseif (function()
			local aT = X.fixed(_ZS[61])
			local function aU(aV)
return not (aT and string.upper(aV) == string.upper(f.key_drill)) and ai.key_name(aV)
			end
			if aU(f.back_key) or aU(f.key_stop) then return true end
			for aV, aW in f.stop_keys do
				if aU(aW) then return true end
			end
			return ai.pad_just(f.pad_stop) and not (aT and f.pad_stop == f.pad_drill)
		end)() then
			ak.stop_drilling(aH, p.drill_stopped_long, true)
		elseif f.drill_minigame then
			local aT = ak.mg_tick(aE or 0)
			if not (r and f.native_gauges) then aM[#aM + 1] = aT end
			aj.listener()
			al.fresh = nil
			if am.jammed_now then
				am.jammed_now = false
				aj.stop()
				aj.once(_ZS[62])
			end
			local aU = am.ina and am.inb
			local aV = aU and _ZS[63] or _ZS[64]
			if aV == aj.DRILL.want then
				aj.DRILL.hold = (aj.DRILL.hold or 0) + (aE or 0)
			else
				aj.DRILL.want, aj.DRILL.hold = aV, 0
			end
			if am.jam > 0 then
				aj.loop("")
			elseif aj.DRILL.cur == "" then
				aj.loop(_ZS[63])
			elseif aj.DRILL.hold >= f.sound_switch_delay then
				aj.loop(aV)
			else
				aj.loop(aj.DRILL.cur)
			end
			ak.shake_drill(am.jam <= 0)
			if m.progress >= 0.05 and not m.alarm_off[m.vault] and not X.heist.rung[m.vault] and not X.heist.timers[m.vault] then
				X.heist.timers[m.vault] = 0.0
				o.show(_ZS[65])
			end
			if m.progress >= 1.0 then ak.open_vault(aH, m.vault) end
		elseif (ai.key_name(f.key_drill) or ai.pad_down(f.pad_drill)) then
			m.progress = math.min(1.0, m.progress + (aE or 0) / f.drill_seconds)
			X.hold_paused, X.hold_t = false, 0.3
			aj.listener()
			aj.loop(_ZS[63])
			al.fresh = nil
			ak.shake_drill(true)
			if ag.playing then
				ag.check = (ag.check or 0) + (aE or 0)
				if ag.check >= 1.0 then
					ag.check = 0
					local aT, aU = ae(aa), ae(ag.clip)
					if i(g.IS_PLAYING_ANIM, aH, aT, aU, 3) ~= true then
						i(g.PLAY_SCRIPTED_ANIM, aH, af(aT, aU, { name = "loop", dur = -1, flags = 1 }))
						h(_ZS[66] .. ag.clip)
					end
				end
			end
			if m.progress >= 0.05 and not m.alarm_off[m.vault] and not X.heist.rung[m.vault] and not X.heist.timers[m.vault] then
				X.heist.timers[m.vault] = 0.0
				o.show(_ZS[65])
			end
			if m.progress >= 1.0 then ak.open_vault(aH, m.vault) end
		else
			X.hold_paused, X.hold_t = true, 0.3
			aj.stop()
			ak.shake_drill(false)
		end
	end

	local aR, aS, aT = Q(aI, aJ, aK, f.leave_radius + 100)
	local aU = false
	do




		local aV
		if aq.witness_tick(aH, aE or 0) or next(X.heist.fires) ~= nil then
			aV = false
		elseif aR and X.in_bank(aR, aI, aJ, aK) then
			aV = m.alarm_off[aS] == true
		else
			aV = next(X.heist.timers) ~= nil
		end
		U.t = U.t + (aE or 0)
		if aV and (not U.on or U.t >= 2.0) then
			if not U.on then h(_ZS[67]) end
			U.on, U.t, U.n = true, 0.0, U.n + 1
			pcall(vise.storage.set, _ZS[30], U.n)
		elseif not aV and U.on then
			U.on = false
			pcall(vise.storage.set, _ZS[30], 0)
			h(_ZS[68])
		end
	end
	if m.reported then
		m.reported_t += (aE or 0)

		if m.reported_t > 5.0 and i(g.GET_WANTED, aH) == 0 and i(g.WITNESSES, aH) ~= true then
			m.reported = false
		end
	elseif aR and X.to(aR, "leave", aI, aJ, aK) <= f.leave_radius and (m.alarm_off[aS] or m.robbed[aS]) and i(g.WITNESSES, aH) == true then
		m.reported, m.reported_t = true, 0.0
		X.absolve_wait, X.clean_left = false, 0
		if U.hold then
			U.hold = false
			i(g.SET_MAX_WANTED, U.max)
		end
		h(_ZS[69])
	end

	m.calm = i(g.GET_WANTED, aH) == 0 and (m.calm or 0) + (aE or 0) or 0.0
	if aR and X.in_bank(aR, aI, aJ, aK) then
		if aR.server and not m.footage_off[aS] and ap + (aE or 0) >= 0.5 then
			local aV = m.server_ent[aS]
			if not aR.server.auto and not m.server_looked[aS] and not (aV and vise.native.handle_valid(aV)) then
				m.server_looked[aS] = true
				aV = M.find_server(aH, aR)
				m.server_ent[aS] = aV
			end
			if aV and i(g.DAMAGED_BY_PED, aV) == true then
				m.footage_off[aS] = true
				V()
				o.show(_ZS[70])
				h(_ZS[71])
			end
		end
		if not m.footage_off[aS] and i(g.SHOOTING, aH) == true then
			local aV, aW = M.aim_ray(aH)
			local aX = type(aV) == _ZS[9] and ("0x" .. string.upper(string.sub(aV, 3))) or nil
			local aY = false
			for aZ, a_ in ipairs(an) do if aX == a_ then aY = true end end
			local aZ = aR.server
			if not aY and aW and aZ and aZ.hit and not aZ.auto
				and j(aW.x, aW.y, aW.z, aZ.hit.x, aZ.hit.y, aZ.hit.z) <= 1.0 then aY = true end
			if (m.shot_log_t or 0) <= 0 then
				m.shot_log_t = 1.0
				h(string.format(_ZS[72], tostring(aX),
					aW and string.format(_ZS[73], aW.x, aW.y, aW.z) or "-"))
			end
			if aY then
				m.footage_off[aS] = true
				V()
				o.show(_ZS[70])
				h(_ZS[74] .. tostring(aX) .. ")")
			end
		end
		m.shot_log_t = (m.shot_log_t or 0) - (aE or 0)
		local aV = i(g.GET_WANTED, aH)
		local aW = i(g.WITNESSES, aH) == true
		if type(aV) == _ZS[21] and (aV ~= m.last_wanted or aW ~= m.last_wit) then
			h(string.format(_ZS[75],
				tostring(m.last_wanted), aV, tostring(aW), tostring(i(g.WANTED_SCORE, aH)),
				m.alarm_off[aS] and "cut" or "armed"))
			m.last_wanted, m.last_wit = aV, aW
		end
		if m.alarm_off[aS] and not aW and not m.reported and X.in_box(aR, aI, aJ, aK) and f.hold_wanted
			and aV == 0 and (U.hold or m.calm >= 3.0) then
			if not U.hold then
				local aX = i(g.GET_MAX_WANTED)
				U.max = (type(aX) == _ZS[21] and aX > 0) and aX or 5
				U.hold = true
				h(string.format(_ZS[76], U.max))
			end
			i(g.SET_MAX_WANTED, 0)
			if not X.cap_flag then
				X.cap_flag = true
				pcall(vise.storage.set, _ZS[77], true)
			end
			aU = true
		end
		if R(aS, aR, aI, aJ, aK) then
			if m.alarm_off[aS] and not m.reported then m.job = aS end
			if f.status_badges and r then
				X.badges.alarm = not m.alarm_off[aS]
				X.badges.cctv = (not m.alarm_off[aS]) and (not m.footage_off[aS]) and aR.server ~= nil
				X.badges.drill = f.kit_required and (E.drill and E.charges or -1) or nil
				s.badges = X.badges
			elseif f.status_rows then
				aM[#aM + 1] = { "Alarm", m.alarm_off[aS] and "Cut" or "Armed", not m.alarm_off[aS] }
				aM[#aM + 1] = { p.row_cctv, m.footage_off[aS] and p.row_wiped or (aR.server and p.row_recording or p.row_unmapped),
					not m.footage_off[aS] }
				if f.kit_required then
					aM[#aM + 1] = E.drill and { p.row_charges, tostring(E.charges), E.charges < 1 }
						or { "Drill", "None", true }
				end
			end
		end
	end
	X.t += (aE or 0)
	local aV = X.t >= 0.25
	if aV then
		X.t = 0.0
		if #N > 0 then X.shut_far(aI, aJ, aK) end
		if aS and X.shut[aS] and aT and aT < 40 then X.shut_near(aS, aT) end
	end
	for aW = 1, aV and 2 or 0 do
		local aX = aW == 1 and m.alarm_off or m.footage_off
		for aY, aZ in pairs(aX) do
			local a_ = l[aY]
			if aZ and a_ and j(aI, aJ, aK, a_.door.x, a_.door.y, a_.door.z) > f.leave_radius * 2 then
				aX[aY] = nil
				V()
			end
		end
	end
	for aW, aX in pairs(aV and m.robbed or ay) do
		local aY = l[aW]
		if aX and aY and X.to(aY, "leave", aI, aJ, aK) > f.leave_radius then
			m.robbed[aW] = nil
			X.clean_out(aW)
			if not m.reported and not m.job_wanted then
				X.absolve_wait = true
				if m.footage_off[aW] then X.close_bank(aW) end
			end
		end
	end

	if next(X.close) then X.close_tick(aE or 0) end
	X.clean_tick(aH, aE or 0)
	if X.absolve_wait and aV then X.absolve_tick(aH) end
	if (X.clean_left or 0) > 0 then X.clean_again(aH, aE or 0) end

	ap = ap + (aE or 0)
	if ap >= 0.5 then
		ap = 0.0
	end

	if U.hold and not aU then
		U.hold = false
		i(g.SET_MAX_WANTED, U.max)
		h(string.format(_ZS[78], U.max))
	end

	local aW = m.job and l[m.job]
	if aV and aW then
		if m.reported or i(g.GET_WANTED, aH) ~= 0 then
			m.job = nil
		elseif m.calm >= 3.0 and i(g.WITNESSES, aH) ~= true and not R(m.job, aW, aI, aJ, aK) then
			m.job = nil
			X.clean_crimes(aH, _ZS[79])
			X.clean_left = 15
		end
	end
	do
		local aX = X.heist
		local aY = i(g.GET_WANTED, aH)
		local aZ = type(aY) == _ZS[21] and aY or 0
		local a_ = aE or 0


		if aZ > 0 then m.job_wanted = true; X.absolve_wait, X.clean_left, m.job = false, 0, nil end

		if f.redzone_esp == true then as.circles() end

		for a0 in pairs(aX.seen) do
			if not m.alarm_off[a0] and not aX.rung[a0] and not aX.timers[a0] then aX.seen[a0] = nil end
		end
		for a0 in pairs(aX.rung) do
			local a1 = l[a0]
			if aZ == 0 and (not a1 or X.to(a1, "leave", aI, aJ, aK) > f.leave_radius * 2) then
				aX.rung[a0], aX.seen[a0] = nil, nil
				if aX.focus == a0 then aX.focus = nil end
			elseif m.alarm_off[a0] then
				m.alarm_off[a0] = nil
			end
		end

		if f.heist_seconds > 0 and (X.fixed(_ZS[80]) or next(aX.timers) == nil) and aR
			and m.alarm_off[aS] and not aX.seen[aS] and not aX.rung[aS] and not aX.timers[aS] and X.in_bank(aR, aI, aJ, aK) then
			aX.timers[aS], aX.focus, aX.seen[aS] = f.heist_seconds, aS, true
		end

		local function a0(a1, a2, a3)
			X.trip_vault_alarm(a1, aH, aI, aJ, aK, a2, a3)
		end

		local a1 = aR ~= nil and X.in_bank(aR, aI, aJ, aK)


		if a1 and aZ > 0 and not aX.rung[aS] and m.alarm_off[aS] and not aX.timers[aS] then
			a0(aS)
		end
		for a2, a3 in pairs(aX.timers) do
			local a4 = l[a2]
			if not a4 or (not X.fixed(_ZS[81]) and X.to(a4, "leave", aI, aJ, aK) > f.leave_radius) then
				aX.timers[a2], aX.seen[a2], m.alarm_off[a2] = nil, nil, nil
				if aX.focus == a2 then aX.focus = nil end
			elseif a3 - a_ > 0 then
				aX.timers[a2] = a3 - a_
			else
				aX.timers[a2] = nil
				local a5 = not X.in_bank(a4, aI, aJ, aK)




				X.zone_make(a2)
				if not X.first_told(a2, aI, aJ) then X.cctv_notice() end
				local a6 = aX.zones[a2]
				if a6 then
					h(string.format(_ZS[82],
						a2, a6.x, a6.y, a6.r))

					local a7 = not a5 or math.sqrt((aI - a6.x) ^ 2 + (aJ - a6.y) ^ 2) <= a6.r
					a6.caught = a7
					a6.triggered = a7
					a6.armed = not a7
					if not a7 then
						X.getaway_start(a2)
					end
					if a7 then

						local a8 = math.max(aZ, f.wanted_on_alarm or 4)
						if a8 > aZ then
							if U.hold then
								U.hold = false
								i(g.SET_MAX_WANTED, (type(U.max) == _ZS[21] and U.max > 0) and U.max or 5)
								h(_ZS[83])
							end
							i(g.SET_MAX_WANTED, math.max(5, a8))
							i(g.SET_WANTED, aH, a8)
							local a9 = tonumber(i(g.GET_WANTED, aH)) or 0
							h(string.format(_ZS[84], a8, a9))
						end
					end
				else
					h(string.format(_ZS[85],
						a2, tostring(f.red_zone_seconds)))
				end
				a0(a2)
				h(string.format(_ZS[86],
					a2, a5 and _ZS[87] or _ZS[88], tostring(aX.zones[a2] ~= nil)))
				if aZ == 0 and a5 and i(X.N_IN_VEHICLE, aH, false) == true then
					aX.veil = 30.0
				end
			end
		end

		local a2, a3 = nil, math.huge
		for a4 in pairs(aX.timers) do
			local a5 = X.to(l[a4], "leave", aI, aJ, aK)
			if a5 < a3 then a2, a3 = a4, a5 end
		end
		aX.vi = a2
		if a2 then aX.left = aX.timers[a2] end
		X.timer_near = a3 <= f.timer_show_radius


		local a4 = a2 ~= nil and l[a2] ~= nil and X.in_bank(l[a2], aI, aJ, aK)
		if a2 and X.timer_near and a4 and aX.left <= (f.timer_sound_at or 10.0) then
			aj.timer(a2, aI, aJ, aK)
		elseif aj.TIMER.vi ~= 99 and (not a2 or not X.timer_near or not a4) and aj.TIMER.played and X.fixed(_ZS[89]) then
			aj.timer_stop()
		end

		local a5 = aC()
		aq.evac_tick(a_)
		aD(_ZS[90], a5)
		a5 = aC()
		aq.guards_tick(aH, aI, aJ, aK, aZ, a_)
		aD(_ZS[91], a5)

		a5 = aC()
		for a6, a7 in pairs(aX.responses) do
			a7.left -= a_
			if a7.left <= 0 or aX.zones[a6] then
				X.response_retire(a6)
			elseif f.zone_patrol_enabled then



				ar.update(a7, aH, a_)
			end
		end
		aD(_ZS[92], a5)
		if X.getaway_tick(aH, aI, aJ, a_) then aU = true end
		a5 = aC()
		for a6, a7 in pairs(aX.zones) do
			if a7.retreating then
				if ar.leaving(a7, aH, a_) then
					h(_ZS[93] .. tostring(a6))
					X.zone_clear(a6)
				end
			else
				a7.left -= a_
				if a7.big_one then X.zone_big_tick(a7, aI, aJ, aZ, a_) end
				X.zone_appear_blink(a7, a_)
				X.zone_blink(a7, a_)
				if a7.left <= 0 then
					X.zone_retire(a6)
				else



				if f.zone_patrol_enabled then
					ar.update(a7, aH, a_)


					a7.patrol_t = (a7.patrol_t or 0) + a_
					if a7.patrol_t >= (f.zone_patrol_refresh or 6.0) then
						a7.patrol_t = 0.0
						local a8 = l[a7.i]
						if a8 and a8.door and not a7.site_alarm_triggered then
							local a9 = i(g.NEAREST_SITE, a8.door.x, a8.door.y, a8.door.z, 60.0, false, false)
							if type(a9) == _ZS[21] and a9 ~= 0 then
								i(X.N_TRIGGER_ALARM, a9)


								h(_ZS[94])
								a7.site_alarm_triggered = true
							end
						end
					end
				end

				local a8 = math.sqrt((aI - a7.x) ^ 2 + (aJ - a7.y) ^ 2) <= a7.r
				if not a8 then
					a7.armed = true
				elseif a7.armed then
					a7.armed = false

					if not a7.quiet and (not a7.triggered or aZ < f.wanted_on_alarm) then
						a7.triggered = true
						if aZ < f.wanted_on_alarm then i(g.SET_WANTED, aH, f.wanted_on_alarm) end
						h(string.format(_ZS[95], tostring(a7.i), math.max(aZ, f.wanted_on_alarm)))
						if l[a7.i] then a0(a7.i, not X.in_bank(l[a7.i], aI, aJ, aK), true) end
					end
					X.zone_entered(a7.i)
				end
			end
			end
		end
		aD(_ZS[96], a5)

		local a6 = aX.focus and l[aX.focus]
		for a7, a8 in pairs(aX.fires) do
			local a9 = l[a7]
			if a8 - a_ > 0 then
				aX.fires[a7] = a8 - a_
			else
				local ba = a9 and i(g.NEAREST_SITE, a9.door.x, a9.door.y, a9.door.z, 60.0, false, false)
				if type(ba) == _ZS[21] and ba ~= 0 then
					aX.fires[a7] = nil
					i(X.N_TRIGGER_ALARM, ba)


						h(string.format(_ZS[97], ba))
				else
					h(string.format(_ZS[98],
						a7, tostring(ba)))
					aX.fires[a7] = 0.5
				end
			end
		end
		aX.w = aZ
		aX.veil = math.max(0, aX.veil - a_)
		if a6 and aX.t >= 0.5 then
			aX.t = 0.0
			if aX.veil > 0 and aZ == 0 then i(X.N_FORGET, aH, 0, string.rep("\0", 16)) end
		end
	end


	local aX = aC()
	ar.frame(aE)
	as.frame(aE)
	aD(_ZS[99], aX)
	X.native_audit_tick(aE)
	X.at = { x = aI, y = aJ, z = aK }

	if X.cap_flag == nil then
		local aY, aZ = pcall(vise.storage.get, _ZS[77])
		X.cap_flag = aY and aZ == true
	end
	if X.cap_flag and not aU and aV and (tonumber(i(g.GET_MAX_WANTED)) or 0) > 0 then
		X.cap_flag = false
		pcall(vise.storage.set, _ZS[77], false)
	end
	if aV and aR and not aU and (X.cap_flag or not X.fixed(_ZS[100])) and i(g.GET_MAX_WANTED) == 0 then
		i(g.SET_MAX_WANTED, 5)
		h(_ZS[101])
	end
	m.hud_lines = aM
	s.lines = aM
	x.sweep()
	aD(_ZS[102], aF)
end)

M.load_vaults()
X.xyz_load()
T.load_state()
pcall(vise.storage.set, _ZS[30], 0)
D.load_kit()
ak.load_drill_fit()
vise.on_unload(function(aE)
	pcall(ar.icons_clear)
	if aA and aA.ready then pcall(aA.unload) end
	pcall(vise.storage.set, _ZS[30], 0)
	pcall(aj.stop)
	pcall(aj.timer_stop)
	aj.alarm_stop()
	aj.hack_stop()
	pcall(aj.puzzle, false, 0)
	if vise.native.available() then pcall(X.getaway_end, _ZS[103]) end
	pcall(ak.scene_end)
	if X.pc_scene then pcall(function() X.pc_scene:stop() end) end
	if vise.native.available() then pcall(X.gait_free) pcall(X.pace_end, X.watch_ped) end
	X.zone_clear()
	if U.hold and vise.native.available() then
		pcall(vise.native.call, g.SET_MAX_WANTED[1], g.SET_MAX_WANTED[2], U.max)
	end
	if vise.native.available() then
		for aF = 1, #N do
			local aG = N[aF]
			if aG.hidden or aG.hold then
				e.solid(aG.ent, true, true)
				e.show(aG.ent, true)
			end
		end
	end
	if al.ent and vise.native.available() then
		pcall(X.kill, al.ent)
	end
	if vise.native.available() then
		local aF = H.ent ~= nil
		for aG, aH in ipairs({ G.ent, H.ent }) do
			pcall(X.kill, aH)
		end
		pcall(X.kill_all)
		local aG = aF and k() or nil
		if aG then pcall(vise.native.call, g.CLEAR_TASKS[1], g.CLEAR_TASKS[2], aG, false, false) end
	end
	if m.mode == _ZS[56] and vise.native.available() then
		local aF = k()
		if aF then pcall(vise.native.call, g.CLEAR_TASKS[1], g.CLEAR_TASKS[2], aF, false, false) end
	end
end)




T.watch()

vise.log(string.format(_ZS[104], b,
	a and _ZS[105] or "dev", #l, f.mapping_menu and (" " .. f.map_key .. _ZS[106]) or "",
	f.dev_keys and _ZS[107] or ""))
