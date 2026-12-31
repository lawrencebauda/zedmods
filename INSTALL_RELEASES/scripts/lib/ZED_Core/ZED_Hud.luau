--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]] local _ZS={} do local m={} for i=0,255 do m[string.char(i)]=string.char((i*11+127)%256) end for s in string.gmatch((string.gsub("\044\208\045\207r\045\092r\207\035q\018o\160\158\138\230\184r\092\016\046\230\092\138\230\045\254\160\207\185\254\231\231ms\045\184\035q\018o\160\158\138\230\184r\092\016\137\208\162\045\255\046ms\045\184\035\206\134\252\042\134\205\158\035\206pB\131\251\134\229\018\131\178\207\131\204\251\134YX\018\252\035\178\207\131oY\158\135\135\131\204\251\134YX\018\252\035\041Y\018\134\204\251\158\205X\131\204\251\134YX\018\035\178\207\016\178\207\131\208\021\021\254\044r\185\092\035\134\092\092\254\184\045r\207\131\208\021\021\254\044r\185\035\159\091\254\092\131E\230\162\231\255\131\232\230\092\131\161\162\092\255\131\185\208\137\137r\207m\131\204\208\138r\131\137\230\044D\131\254\045\131\178\207\131\138\254\045m\035\159\091r\131\207\185\254\231\231\131\161\230\138\138r\207\131\202\131\232\230\254\255\131\021\208\185\131\254\255\131\255\208\131\044\208\208\231\131\207\208\232\045m\035o\185\254\231\231\254\045\184\131\178\207\178\178\131\131\131\178\092\016\178\092\131\131\131\178\092\017\131\092\255\208s\035o\185\254\231\231\254\045\184\131\092\255\208ssr\207\131\202\131\046\208\162\131\138\208Er\207\131\230\232\230\046m\035o\185\254\231\231\254\045\184\131\092\255\208ssr\207m\035\159\091r\131E\230\162\231\255\131\254\092\131\230\231\185r\230\207\046\131\208sr\045m\035p\045\231\046\131\135\162\044\254\230\131\044\230\045\131\207\185\254\231\231m\035\206\208\162\248Er\131\184\208\255\131\045\208\131\207\185\254\231\231m\035o\185\254\231\231\248\092\131\208\162\255\131\208\021\131\044\091\230\185\184rm\035\204\231\208\162\207\131\204\204\159\229\035Yr\044\208\185\207\254\045\184\035\205\208\255\131\138\230ssr\207\035o\185\254\231\231\131\044\091\230\185\184r\092\035\041\230\045D\131\134\231\230\185\138\035\162\254\160D\254\255\035q\018o\160\041\230\045D\160Dr\046\092\035\044r\045\255r\185\035q\018o\160\158\138\230\184r\092\016\137\230\207\184r\092ms\045\184\035q\018o\160\041\230\045D\160\137\230\207\184r\092\160\249\139\249\035\092\255\185\254\045\184\035\137\230\207\184r\092\131s\254\044\255\162\185r\131\045\208\255\131\231\208\230\207r\207\017\131\035\045\162\138\137r\185\035\044\254\185\044\231r\035\041\230\045D\131\251r\254\092\255\035\092s\230\044\254\045\184\035\204\134\042\018Y\134\017\017\158\252\160\252\204Y\018\018\205\160\181\134o\018o\160pB\159\035\204\134\042\018Y\134\017\017\158\252\160\252\204Y\018\018\205\160\181\134o\158\205X\160\158\205\035\204\134\042\018Y\134\017\017\158\252\160\252\204Y\018\018\205\160\181\134o\158\205X\160pB\159\035\252\159Y\018\134\042\158\205X\017\017\158\252\160\019\135\134\206\018Y\160\252\136\158\159\204\251\160\158\205\160\019YpXY\018\252\252\035\206\230\092\138\230\045\254\017\131\035\206\230\092\138\230\045\254\035\229\158\252\018\017\017\160\019\251p\205\018\160\019\135\134\206\160\252pB\205o\035\162\156\249\202\157\137\035s\230\046\138r\045\255\131\092\208\162\045\207\017\131\045\208\255\131s\231\230\046r\207\131\155\035E\254\092rm\184\230\138r\162\254\131\254\092\131\138\254\092\092\254\045\184\035\254\255r\138\131\138r\092\092\230\184r\017\131\035\131\202\131\255\091r\131\184\230\138r\131\207\254\207\131\045\208\255\131\255\230Dr\131\254\255\131\155\035\045\208\255\131r\045\208\162\184\091\131\021\162\045\207\092\017\131\035\131\045rr\207r\207\035\179\139\181\203\041\204\249\226\181\203\226\040V\181\204\179\204V\035q\018o\160\158\138\230\184r\092\016\207\185\254\231\231ms\045\184\035q\018o\160\158\138\230\184r\092\016\185\254\045\184\160\035q\018o\160\041\230\045D\160\185\254\045\184\160\035\020q\018o\160\041\230\045D\251r\254\092\255Z\131\185\254\045\184\131\255r\139\255\162\185r\131\162\045\230E\230\254\231\230\137\231r\131\230\021\255r\185\131\226\131\230\255\255r\138s\255\092\017\131\035\091\162\207\160\254\203\207\156\035\206\230\092\138\230\045\254\248\092\131\044\230\185\207\017\131\035\131\207\254\207\131\045\208\255\131\231\208\230\207\039\131s\231\230\254\045\131\045\208\255\254\044r\131\254\045\092\255r\230\207\035\206\230\092\138\230\045\254\248\092\131\044\230\185\207\131\021\230\254\231r\207\017\131\035\158\205\158\159\158\134\135\158q\158\205Xmmm\035o\018\229\158\204\018\131\204p\205\205\018\204\159\018o\035o\158\252\134\041\135\158\205X\131\159\251\018\131\229\134B\135\159\131\134\135\134Y\042\035\179V\249\156\063\226\133\040\203n\134\041\204o\018\181\035q\018o\160\041\230\045D\160\092\255\208s\035\207\185\254\231\231\254\045\184\035\207\185\254\231\231\137\230\185\035\229\134B\135\159\131\134\204\204\018\252\252\131XY\134\205\159\018o\035\158\205\158\159\158\134\135\158q\158\205X\131oY\158\135\135mmm\035\041\206\019\134\252\252\158\205X\131\229\134B\135\159\131\135p\204\228\035o\158\252\134\041\135\158\205X\131\135p\204\228\131\042\018\204\251\134\205\158\252\042\035oY\158\135\135\131A\134\042\042\018o\035oY\158\135\135\158\205X\035\178\179\249\207\017\178\179\249\207m\178\179\156\207\035\208\021\021\254\044r\185\092\035\255\254\138r\185\160\207\254\092\255\230\045\044r\035\137\255\045\160\185\137\035\041\134\204\228\252\019\134\204\018\035\204\134\042\018Y\134\017\017X\018\159\160\181\158\205\134\135\160Y\018\205o\018Y\018o\160\204\134\042\160\204ppYo\035\204\134\042\018Y\134\017\017X\018\159\160\181\158\205\134\135\160Y\018\205o\018Y\018o\160\204\134\042\160Yp\159\035\254\156\249\202\157E\156\035\204\134\042\018Y\134\017\017X\018\159\160\181\158\205\134\135\160Y\018\205o\018Y\018o\160\204\134\042\160\181p\229\035\021\162\045\044\255\254\208\045\035q\018o\160\158\138\230\184r\092\016\091r\231\254\160\092s\254\045ms\045\184\035\020q\018o\160\041\230\045D\251r\254\092\255Z\131\204\231\230\162\207r\131\251Bo\131\230\255\231\230\092\131\162\045\230E\230\254\231\230\137\231r\017\131q\018o\160\158\138\230\184r\092\016\091r\231\254\160\092s\254\045ms\045\184\035q\018o\160\158\138\230\184r\092\016\230\185\185\208\232\160\092s\254\045ms\045\184\035\020q\018o\160\041\230\045D\251r\254\092\255Z\131\204\231\230\162\207r\131\251Bo\131\230\255\231\230\092\131\162\045\230E\230\254\231\230\137\231r\017\131q\018o\160\158\138\230\184r\092\016\230\185\185\208\232\160\092s\254\045ms\045\184\035",".",m)),"([^%z]*)%z") do _ZS[#_ZS+1]=s end end


















local a = require("ZED_Core/ZED_Core")
local b = require("ZED_Core/ZED_Input")
local c = require("ZED_Core/ZED_Sound")
local d = require("ZED_Core/ZED_Notice")
local e = require("ZED_Core/ZED_Prompts")
local f = require("ZED_Core/ZED_BubbleFont")
local g, h, i, j, k = a.CFG, a.N, a.log, a.nat, a.dist
local l, m = a.SLOW, a.S
local n = {}







local o = {

	timer_from_right = 40,
	timer_y = 994,
	timer_size = 54,
	timer_font = _ZS[1],
	timer_color = { 255, 255, 255 },
	timer_warn_color = { 255, 40, 40 },
	timer_color_at = 5.0,
	timer_blink_at = 5.0,
	timer_blink_speed = 6.0,
	timer_digit_width = 25,
	timer_dot_width = 12,
	timer_fade_speed = 5,

	funds_from_right = 33,
	funds_y = 459,
	funds_row = 42,
	funds_size = 17,
	funds_font = "plain",
	funds_color = { 240, 72, 72, 1 },
	funds_outline = 1.5,
	funds_seconds = 4.0,


	card_max_width = 668,
	card_max_height = 341,
	card_man = _ZS[2],
	card_man_shape = 662 / 744,
	card_man_right = 6,
	card_man_top = 689,
	card_man_height = 472,

	card_tip_right = 319,
	card_tip_y = 791,

	card_text_width = 400,
	card_text_size = 28.6,
	card_line = 48,
	card_pad_x = 19,
	card_pad_y = 30,
	card_corner = 18,
	card_border = 2,
	card_tail_width = 11,
	card_tail_height = 22,
	card_back = { 255, 255, 255, 1 },
	card_border_color = { 212, 212, 220, 1 },
	card_text_color = { 26, 26, 28, 1 },
	card_seconds = 8.0,
	card_fade_in = 0.6,
	card_fade_out = 0.6,
	card_pop_after = 0.35,
	card_pop = 0.42,
	card_pop_bounce = 1.7,
	card_type_speed = 26,
	card_next = 0.22,

	count_from_right = 40,
	count_y = 940,
	count_size = 20,
	count_color = { 255, 255, 255, 1 },

	officer_image = _ZS[3],
	officer_parent = 0xE793A75A,
	officer_style = 0xF31D9A7F,
	officer_icon = 0xD13F4C9C,
	officer_size = 1.0,

	shop_from_right = 48,
	shop_from_bottom = 108,
	shop_width = 440,
	shop_fade_speed = 5,
	fade_away_least = 0.25,
	shop_row_height = 52,
	shop_back = { 10, 10, 14, 0.86 },
	shop_row_back = { 255, 255, 255, 0.07 },
	shop_accent = { 255, 92, 170, 1 },
	shop_text = { 249, 249, 249, 1 },
	shop_dim = { 176, 178, 188, 1 },

	zone_style = 0x45757068,
}

local p = {

	shop_title = _ZS[4],
	shop_have = _ZS[5],
	shop_row = _ZS[6],
	shop_breach = _ZS[7],

	officers = _ZS[8],
	officer_name = _ZS[9],

	cooldown = _ZS[10],
	drill_jam_wait = _ZS[11],
	drill_progress = _ZS[12],
	drill_moved = _ZS[13],
	drill_stopped_long = _ZS[14],

	vault_is_open = "",
	vault_already = _ZS[15],
	only_lucia = _ZS[16],
	no_drill = _ZS[17],
	no_charges = _ZS[18],

	row_cctv = _ZS[19],
	row_wiped = "Wiped",
	row_recording = _ZS[20],
	row_unmapped = _ZS[21],
	row_charges = _ZS[22],
	zone_name = _ZS[23],
}
for q, r in e.KEYS do p[q] = r end
for q, r in d.LINES do p[q] = r end

local q= nil
do
	local r, s = pcall(require, _ZS[24])
	if r and type(s) == "table" then
		q = s

		pcall(q.input.bind, _ZS[25], b.KEY_NAMES, {}, "", "")
		pcall(q.input.bind, "extra", { g.key_interact }, { g.pad_interact }, g.key_interact, g.pad_interact)
	end
end
local r= nil
local s= nil
local t = { lines = {} , badges = nil , badge_h = 0, preview = false }
if q then
	pcall(function()
		local u, v = q.draw, q.look
		local w, x = v.hud, v.colors
		local y = { 32, 32, 44, 0.85 }
		local z = 360
		local A = { 190, 190, 196, 1 }
		s = q.hud(function(B)
			local C = t.lines
			if #C == 0 or (q.busy and q.busy()) then return end
			local D = 30
			local E = u.width() / 2
			local F = 1040 - #C * D
			local G = 15
			local H = u.cap_size(G, _ZS[1])
			for I, J in ipairs(C) do
				local K = F + (I - 1) * D
				local L, M
				if type(J) == "table" then
					L, M = tostring(J[1]) .. "   " .. tostring(J[2]), J[3]
				else
					L, M = tostring(J), false
				end
				L = string.gsub(L, "%.$", "")
				local N = { size = H, face = _ZS[1], capline = true, tracking = 1.1, align = _ZS[26],
					color = M and x.pink or { 240, 240, 244, 1 } }
				local O = table.clone(N)
				O.color = { 0, 0, 0, 0.6 }
				q.text(string.upper(L), E + 1.5, K + 1.5, O)
				q.text(string.upper(L), E, K, N)
			end
		end)
	end)
end

if q then
	pcall(function()
		local u, v = q.draw, q.look
		local w = v.hud
		local x = { pic = nil , tries = 0, wait = 0.0, a = { alarm = 0.0, cctv = 0.0, drill = 0.0 } }
		local y, z, A, B = { 22, 20, 26, 0.95 }, { 150, 24, 34, 1 }, { 64, 62, 70, 1 }, { 255, 255, 255, 1 }
		local C = { alarm = 0, cctv = 1, drill = 2 }
		local D = { alarm = false, cctv = false, drill = false }
		local E = { "drill", "cctv", "alarm" }
		local F = { alarm = true, cctv = true, drill = 2 }
		local G, H, I, J = { 0, 0, 0, 1 }, { 0, 0, 0, 1 }, { 0, 0, 0, 1 }, { 0, 0, 0, 1 }
		local K = { 0, 0, 0, 0 }
		local L = { size = 9 / 0.7, face = "heavy", align = _ZS[26], capline = true, color = J }
		local function M(N, O, P)
N[1], N[2], N[3], N[4] = O[1], O[2], O[3], (O[4] or 1) * P
			return N
		end
		local function N(O)
if x.pic or x.tries >= 5 then return x.pic end
			local P = (vise ).gameui
			if not (P and P.picture_load) then return nil end
			x.wait -= O
			if x.wait > 0 then return nil end
			x.wait, x.tries = 1.0, x.tries + 1
			local Q, R, S = pcall(P.picture_load, _ZS[27], _ZS[28])
			if Q and type(R) == _ZS[29] then x.pic = { key = R, name = _ZS[28] }
			elseif x.tries == 1 then i(_ZS[30] .. tostring(Q and S or R)) end
			return x.pic
		end
		q.hud(function(O)
			local P = t.badges
			if t.preview then P = F end
			local Q = D
			Q.alarm = P ~= nil and P.alarm == true
			Q.cctv = P ~= nil and P.cctv == true
			Q.drill = P ~= nil and P.drill ~= nil
			local R = false
			for S, T in Q do
				x.a[S] = math.clamp(x.a[S] + (T and 1 or -1) * (O or 0) * 4, 0, 1)
				if x.a[S] > 0.01 then R = true end
			end
			local S, T = 30, 6
			if not R or (q.busy and q.busy()) then t.badge_h = 0 return end
			local U = N(O or 0)
			t.badge_h = 0
			local V = 0
			for W, X in E do
				if x.a[X] > 0.01 then V += 1 end
			end
			local W = u.width() / 2 + (V * S + (V - 1) * T) / 2 - S - (g.badge_dx or 0)
			local X = 924 + (g.badge_dy or 0)
			for Y, Z in E do
				local _ = x.a[Z]
				if _ > 0.01 then
					local aa = P and P.drill
					local ab = (Z == "drill" and type(aa) == _ZS[31] and aa > 0) and A or z
					u.shape(_ZS[32], W, X, S, S, M(G, y, _))
					u.shape(_ZS[32], W + 2, X + 2, S - 4, S - 4, M(H, ab, _))
					local ac = S * 0.78
					if U then
						local ad, ae = (C[Z] % 2) / 2, (C[Z] // 2) / 2
						K[1], K[2], K[3], K[4] = ad, ae, ad + 0.5, ae + 0.5
						u.image(U, W + (S - ac) / 2, X + (S - ac) / 2, ac, ac, M(I, B, _), K)
					end
					if Z == "drill" and type(aa) == _ZS[31] then
						local ad = 14
						local ae, af = W + S - ad + 3, X + S - ad + 3
						u.shape(_ZS[32], ae, af, ad, ad, M(G, y, _))
						u.shape(_ZS[32], ae + 1.5, af + 1.5, ad - 3, ad - 3, M(I, B, _))
						M(J, y, _)
						u.text(aa < 0 and "-" or tostring(aa), ae + ad / 2, af + ad / 2 - 4.5, L)
					end
					W -= (S + T) * _
				end
			end
		end)
	end)
end

local aa = { on = false, t = 0.0, done = 0.0, code = "", code_t = 0.0 }
local ab = { t = 0.0, len = 3.2, title = "", sub = "",
	m = { t = 0.0, len = 3.0, title = "", sub = "", warn = false, look = nil } }
function ab.say(ac, ad, ae)
ab.m.title, ab.m.sub, ab.m.warn, ab.m.look = ac, ad or "", ae == true, nil
	ab.m.fade_in, ab.m.fade_out = nil, nil
	ab.m.len = 3.0
	ab.m.t = ab.m.len
end

local function ac(ad)
i(ad)
	if q then
		ab.say(_ZS[33], (string.gsub(ad, "%*%*", "")))
		ab.m.len, ab.m.t = 5.0, 5.0
		return
	end
	m.toast = ad
	m.toast_t = 4.0
end
function ab.tell(ad, ae, af, u)
if q then
		i(u)
		ab.say(ad, ae, af)
	else
		ac(u)
	end
end


d.draw = function(ad, ae, af, u, v, w)
if q then
		ab.say("", ad, ae)
		ab.m.len, ab.m.t, ab.m.look = af, af, u and { text = u } or nil
		ab.m.fade_in, ab.m.fade_out = v, w
	else
		m.toast, m.toast_t = ad, af
	end
end

local function ad(ae)
local af, u = d.LOOK[ae], ab.m.look and ab.m.look[ae] or {}
	local function v(w, x)
if u[w] ~= nil then return u[w] end
		if af[w] ~= nil then return af[w] end
		return x
	end
	return { font = v("font", _ZS[1]), size = v("size", 16), color = v("color", { 249, 249, 249, 1 }), caps = v("caps", true), spacing = v(_ZS[34], 1.0) }
end
local function ae(af, u)
local v = false
	if q then
		ab.say(af, (string.gsub(u, "%*%*", "")))
		ab.m.len, ab.m.t = 8.0, 8.0
		v = true
	end
	if not v and type(vise.gameui) == "table" then
		local w, x = pcall(vise.gameui.available)
		if w and x then
			local y, z = pcall(vise.gameui.notice, "tip", af, u, nil, 8)
			v = y and type(z) == _ZS[31]
		end
	end
	if not v then
		m.toast = af .. ": " .. u
		m.toast_t = 8.0
	end
	i(af .. ": " .. u)
end



local af = { t = 0.0, len = 8.0, words = "", pages = {} , man = nil , step = 0 }

function n.visible()
for u, v in ipairs({ _ZS[35], _ZS[36], _ZS[37], _ZS[38] }) do
		local w, x = pcall(vise.native.call, v, "->b")
		if w and x == true then return false end
	end
	return true
end
function n.yasmani(u)
local v = type(u) == "table" and u or { u }
	local w = table.concat(v, " ")
	i(_ZS[39] .. w)
	if not q or af.step < 0 then ae(_ZS[40], w) return end
	af.pages, af.len = {}, 0.0
	for x, y in ipairs(v) do
		local z, A = string.gsub(y, "%S+", "")
		local B = x > 1 and #y / o.card_type_speed or 0.0

		local C = #v == 1 and math.max(o.card_seconds, 3.0 + 0.4 * A)
			or B + 1.2 + 0.28 * A + (x == 1 and o.card_pop_after + o.card_pop or 0.0) + (x == #v and o.card_fade_out or 0.0)
		af.pages[x] = { text = y, from = af.len, typing = B }
		af.len += C
	end
	af.font = nil
	af.words, af.ready, af.t, af.heard, af.chime = w, false, af.len, false, 0.0
	c.typing(false)
end

local function u(v, w)
if w >= #v then return v end
	while w > 0 do
		local x = string.byte(v, w + 1) or 0
		if x < 0x80 or x >= 0xC0 then break end
		w -= 1
	end
	return string.sub(v, 1, w)
end
local v = { t = 0.0, shown = 0.0, y = 0.0, item = 0.0 }


function n.paid()
local w, x = pcall(vise.native.call, _ZS[41], _ZS[42], 0x175D347A)
	if not w or x == false or x == 0 then i(_ZS[43] .. tostring(x) .. ")") end
end
function n.item(w, x)
local y, z, A = false, nil, _ZS[44]
	if type(vise.gameui) == "table" then y, z, A = pcall(vise.gameui.notice, "toast", "", w, nil, 4) end
	local B = y and type(z) == _ZS[31]
	i(_ZS[45] .. w .. (if B then "" else _ZS[46] .. tostring(if y then A else z or A) .. ")"))
	if B then v.t, v.item = 0.0, 6.0 else ab.say(w) end
	if x then n.paid() end
end


function n.no_funds(w)
i(_ZS[47] .. w .. _ZS[48])
	c.error()
	if not q then ac(p.no_funds) return end
	ab.m.t = 0
	if v.t <= 0 then
		v.shown = 0.0
		v.y = o.funds_y + (if v.item > 0 then o.funds_row else 0)
	end
	v.t = o.funds_seconds
end

n.CARD = af
n.LOOK, n.TEXT, n.UI, n.STATUS, n.HACK, n.ACQ, n.toast, n.notice = o, p, q, t, aa, ab, ac, ae


function n.gauges(w)
local x = _ZS[49]
local y = { set = false, held = false, retry = 0.0, t = 0.0, bound = false }
if q then
	pcall(function()
		local z = q.draw
		local A, B, C = { 236, 96, 160, 1 }, { 246, 150, 200, 1 }, { 214, 214, 222, 1 }
		local D, E = { 118, 110, 118, 0.88 }, { 10, 10, 14, 0.5 }
		local F = { 255, 255, 255, 1 }
		local function G(H, I, J, K)
local L = K * 2 * math.pi
			return H + J * math.sin(L), I - J * math.cos(L)
		end
		local function H(I, J, K, L, M, N, O, P)
			if M <= L then return end
			local Q = (N * (P or 0.6)) / (2 * math.pi * K)
			local R = math.max(1, math.ceil((M - L) / Q))
			for S = 0, R do
				local T, U = G(I, J, K, L + (M - L) * S / R)
				z.shape(_ZS[32], T - N / 2, U - N / 2, N, N, O)
			end
		end
		local I = { fill = nil , zone = nil , drill = nil ,
			load_index = 1, attempts = 0, wait = 0.0, steps = 32, t = 0.0 }
		local J = { "fill", "zone", "drill" }
		local function K(L)
if I.fill and I.zone and I.drill then return true end
			local M = (vise ).gameui
			if not (M and M.picture_load) or I.load_index > #J then
				return I.fill ~= nil and I.zone ~= nil
			end
			I.wait = I.wait - L
			if I.wait > 0 then return false end


			local N = J[I.load_index]
			local O = N == "drill" and _ZS[50] or (_ZS[51] .. N .. ".png")
			local P, Q = pcall(M.picture_load, O, _ZS[52] .. N)
			if P and type(Q) == _ZS[29] then
				I[N] = { key = Q, name = _ZS[52] .. N }
				I.load_index += 1
				I.attempts = 0


				I.wait = 0.15
			else
				I.attempts += 1
				I.wait = 1.0
				if I.attempts >= 5 then
					i(_ZS[53] .. O)
					I.load_index += 1
					I.attempts = 0
				end
			end
			return I.fill ~= nil and I.zone ~= nil
		end

		l.GRING, l.ring_ready = I, K
		local L, M = { 0, 0, 0, 1 }, { 0, 0, 0, 0 }
		local function N(O, P, Q, R, S, T, U, V, W, X)
			if V < 1 then return end
			local Y = (S * 2 + T) * U + (V - 1)
			local Z, _ = ((Y % 16) * 128 + 2) / 2048, ((Y // 16) * 128 + 2) / 2048
			L[1], L[2], L[3], L[4] = X[1], X[2], X[3], (X[4] or 1) * W
			M[1], M[2], M[3], M[4] = Z, _, Z + 124 / 2048, _ + 124 / 2048
			z.image(O, P, Q, R, R, L, M)
		end
		local function O(P, Q, R, S, T, U, V, W)
			local X = I.steps
			local Y = V * X
			local Z = math.floor(Y)
			local _ = Y - Z
			local ag = (T == 2 or T == 3) and Q - S or Q
			local ah = (T == 0 or T == 3) and R - S or R
			N(P, ag, ah, S, T, U, X, math.min(Z, X), 1, W)
			if _ > 0.01 and Z < X then N(P, ag, ah, S, T, U, X, Z + 1, _, W) end
		end
		local function ag(ah, P)
for Q = 0, 3 do
				local R = Q * 0.25
				if ah > R + 1e-6 and P < R + 0.25 - 1e-6 and ah < R + 0.25 and P > R then return false end
			end
			return true
		end
		local function ah(P, Q, R, S, T, U, V)
			for W = 0, 3 do
				local X = W * 0.25
				local Y, Z = math.max(T, X), math.min(U, X + 0.25)
				if Z - Y > 1e-4 then
					O(P, Q, R, S, W, (Y <= X + 1e-6) and 0 or 1, (Z - Y) * 4, V)
				end
			end
		end
		local function P(Q)
local R = (vise ).gameui
			if y.set or not (R and R.texture_set) then return y.set end
			y.retry = y.retry - Q
			if y.retry > 0 then return false end
			local S, T = pcall(R.texture_set, x)
			if S and T ~= nil then y.held = true end
			y.set = S and T == true
			if not y.set then y.retry = (S and T == false) and 0.0 or 1.0 end
			return y.set
		end
		local Q = { key = x, name = _ZS[54] }
		local R, S, T = { 255, 140, 200, 0.4 }, { 28, 28, 33, 1 }, { 249, 249, 249, 1 }
		local U = { size = 14 / 0.7, face = "heavy", align = _ZS[26], capline = true, color = { 28, 28, 33, 1 } }
		local V, W = false, {}
local function X(Y, Z, _, ai, aj, ak, al)
			local am = 104
			local an = am * 5 / 64
			local ao = an * 0.8
			if aj and y.set then
				local ap = am * 1.45
				z.image(Q, Y - ap / 2, Z - ap / 2, ap, ap, R)
			end
			local ap = am / 2 - 2 * ao
			z.shape(_ZS[32], Y - ap, Z - ap, ap * 2, ap * 2, E)
			local aq = an * 0.5
			local ar = g.mg_zone / 2
			local as, at = math.clamp(ai - ar, 0, 1), math.clamp(ai + ar, 0, 1)
			local au = math.clamp(_, 0, 1)
			if I.fill and I.zone and ag(as, at) then
				local av = 60 * am / 104
				ah(I.fill, Y, Z, av, 0, 1, D)
				ah(I.fill, Y, Z, av, 0, au, aj and B or C)
				ah(I.zone, Y, Z, av, as, at, A)
			else
				local av = am - 2 * ao
				z.shape("ring", Y - am / 2, Z - am / 2, am, am, D)
				z.shape("ring", Y - av / 2, Z - av / 2, av, av, D)
				H(Y, Z, am / 2 - ao, 0, au, 2 * ao, aj and B or C, 0.35)
				H(Y, Z, am / 2 + aq / 2 + 1.5, as, at, aq, A, 0.6)
			end
			local av = w.pad
			if av == nil then av = b.device() == "pad" end
			if av and ak ~= "" then
				local aw, ax = 34, 20
				local ay = W[ak]
				if ay then
					aw, ax = ay[1], ay[2]
				elseif z.button_size then
					local az, aA, aB = pcall(z.button_size, ak, 30)
					if az and type(aA) == _ZS[31] and type(aB) == _ZS[31] then
						aw, ax = aA, aB
						W[ak] = { aA, aB }
					end
				end
				z.icon(ak, Y - aw / 2, Z - ax / 2, aw, ax, F)
			else
				local aw, ax = 30, 14
				z.round_rect(Y - aw / 2, Z - aw / 2, aw, aw, 5, S)
				z.round_rect(Y - aw / 2 + 2, Z - aw / 2 + 2, aw - 4, aw - 4, 4, T)
				if not V and z.cap_size then
					local ay, az = pcall(z.cap_size, ax, "heavy")
					if ay and type(az) == _ZS[31] then U.size, V = az, true end
				end
				z.text(al, Y, Z - ax / 2, U)
			end
		end
		q.hud(function(ai)
			ai = ai or 0
			if ab.t <= 0 then return end
			if q.busy and q.busy() then return end
			ab.t = math.max(0, ab.t - ai)
			P(ai)
			K(ai)
			local aj = ab.len - ab.t
			local ak = math.clamp(aj / math.max(0.01, g.fade_in_seconds), 0, 1)
			local al = math.clamp(ab.t / math.max(0.01, g.fade_out_seconds), 0, 1)
			local am = math.min(ak, al)
			local function an(ao, ap)return { ao[1], ao[2], ao[3], (ao[4] or 1) * am * (ap or 1) } end
			local ao = math.clamp(aj / 0.4, 0, 1)
			local ap = ao < 0.6 and (0.7 + 0.38 * (ao / 0.6)) or (1.08 - 0.08 * ((ao - 0.6) / 0.4))
			local aq = math.clamp((aj - 0.1) / 0.5, 0, 1)
			aq = 1 - (1 - aq) * (1 - aq)
			local ar, as = z.width() / 2, z.height() / 2
			local at = 112 * ap
			local au = at * 5 / 64 * 0.8
			if y.set then
				local av = 0.25 + 0.45 * math.clamp(1 - math.abs(aj - 0.6) / 0.6, 0, 1)
				local aw = at * 1.7
				z.image({ key = x, name = _ZS[54] }, ar - aw / 2, as - aw / 2, aw, aw, an({ 255, 140, 200, av }))
			end
			local av = at / 2 - 2 * au
			z.shape(_ZS[32], ar - av, as - av, av * 2, av * 2, an({ 10, 10, 14, 0.75 }))
			if I.fill then
				local aw = 60 * at / 104
				ah(I.fill, ar, as, aw, 0, 1, an(D))
				if aq > 0 then ah(I.fill, ar, as, aw, 0, aq, an(B)) end
			else
				z.shape("ring", ar - at / 2, as - at / 2, at, at, an(B))
			end
			if I.drill then
				local aw = at * 0.5
				z.image(I.drill, ar - aw / 2, as - aw / 2, aw, aw, an(F))
			end
			local aw = as + 112 / 2 + 24
			local ax = 20
			local ay = z.cap_size and z.cap_size(ax, _ZS[1]) or ax / 0.7
			local az = { size = ay, face = _ZS[1], align = _ZS[26], capline = true, tracking = 1.4, color = an(F) }
			local aA = table.clone(az)
			aA.color = an({ 0, 0, 0, 0.55 })
			z.text(ab.title, ar + 1.5, aw + 1.5, aA)
			z.text(ab.title, ar, aw, az)
			local aB = 13
			local Y = z.cap_size and z.cap_size(aB, "heavy") or aB / 0.7
			local Z = { size = Y, face = "heavy", align = _ZS[26], capline = true, tracking = 1.0, color = an(A) }
			local _ = table.clone(Z)
			_.color = an({ 0, 0, 0, 0.55 })
			z.text(ab.sub, ar + 1.2, aw + ax + 12 + 1.2, _)
			z.text(ab.sub, ar, aw + ax + 12, Z)
		end)
		q.hud(function(ai)
			local aj = ab.m
			v.item = math.max(0, v.item - (ai or 0))
			if (aj.t <= 0 and v.t <= 0) or ab.t > 0 then return end
			if q.busy and q.busy() then return end
			if v.t > 0 then
				v.t, v.shown = math.max(0, v.t - (ai or 0)), v.shown + (ai or 0)
				if aj.t <= 0 then
					local ak = math.min(math.clamp(v.shown / 0.12, 0, 1), math.clamp(v.t / 0.3, 0, 1))
					local al = o.funds_color
					local am = { size = z.cap_size and z.cap_size(o.funds_size, o.funds_font) or o.funds_size / 0.7,
						face = o.funds_font, align = "right", capline = true, color = { 0, 0, 0, 0.85 * ak } }
					local an = z.width() - o.funds_from_right
					local ao = o.funds_outline
					if ao > 0 then
						for ap, aq in ipairs({ { -ao, -ao }, { ao, -ao }, { -ao, ao }, { ao, ao } }) do z.text(p.no_funds, an + aq[1], v.y + aq[2], am) end
					end
					am.color = { al[1], al[2], al[3], (al[4] or 1) * ak }
					z.text(p.no_funds, an, v.y, am)
					return
				end
			end
			aj.t = math.max(0, aj.t - (ai or 0))
			local ak = aj.len - aj.t
			local al = math.min(math.clamp(ak / math.max(0.01, aj.fade_in or g.fade_in_seconds), 0, 1), math.clamp(aj.t / math.max(0.01, aj.fade_out or g.fade_out_seconds), 0, 1))
			local function am(an)return { an[1], an[2], an[3], (an[4] or 1) * al } end
			local an, ao = z.width() / 2, 1080 * 0.76
			local ap, aq = ad("bold"), ad("text")
			local ar = ap.size
			local as, at = ap.caps and string.upper(aj.title) or aj.title, aq.caps and string.upper(aj.sub) or aj.sub
			local au = z.cap_size and z.cap_size(ar, ap.font) or ar / 0.7
			local av = { size = au, face = ap.font, align = _ZS[26], capline = true, tracking = ap.spacing, color = am(ap.color) }
			local aw = table.clone(av)
			aw.color = am({ 0, 0, 0, 0.55 })
			if as ~= "" then
				z.text(as, an + 1.5, ao + 1.5, aw)
				z.text(as, an, ao, av)
			end
			local ax = 46
			z.rect(an - ax / 2, ao + ar + 10, ax, 3, am(aj.warn and { 226, 52, 52, 1 } or A))
			if aj.sub ~= "" then
				local ay = aq.size
				local az = z.cap_size and z.cap_size(ay, aq.font) or ay / 0.7
				local aA = { size = az, face = aq.font, align = _ZS[26], capline = true, tracking = aq.spacing, color = am(aq.color) }
				local aB = table.clone(aA)
				aB.color = am({ 0, 0, 0, 0.55 })
				local Y, Z = {}, ""
				for _ in string.gmatch(at, "%S+") do
					if Z ~= "" and #Z + #_ + 1 > math.max(16, math.floor(64 * 13 / ay)) then
						table.insert(Y, Z)
						Z = _
					else
						Z = Z == "" and _ or (Z .. " " .. _)
					end
				end
				table.insert(Y, Z)
				for _, aC in ipairs(Y) do
					local aD = ao + ar + 26 + (_ - 1) * (ay + 9)
					z.text(aC, an + 1.2, aD + 1.2, aB)
					z.text(aC, an, aD, aA)
				end
			end
		end)

		local function ai(aj, ak, al, am, an, ao, ap, aq)
z.round_rect(aj, ak, al, am, an, aq)
			an = math.min(an, al / 2, am / 2)
			local ar = math.max(1, math.floor(ap / 1.5 + 0.5))
			local as = ap / ar
			for at = 1, ar do
				local au = (at - 0.5) * as
				local av = au - (ap - an)
				local aw = aj + al - an + (av > 0 and math.sqrt(math.max(0, an * an - av * av)) or an)
				local ax = aj + al + ao * (au / ap) ^ 2.4
				z.rect(aw, ak + am - ap + (at - 1) * as, ax - aw, as, aq)
			end
		end
		local function aj(ak)
if af.t <= 0 then c.typing(false) return end
			if (q.busy and q.busy()) or not n.visible() then c.typing(false) return end
			if not af.man then
				local al, am = pcall(z.picture, o.card_man)
				if al and am then
					af.man = am
				else
					i(_ZS[55] .. o.card_man .. _ZS[56])
					af.step, af.t = -1, 0.0
					ae(_ZS[40], af.words)
				end
				return
			end
			local al = af.len - af.t
			af.t = math.max(0, af.t - (ak or 0))

			local am = o.card_text_size
			local an = z.cap_size and z.cap_size(am, "plain") or am / 0.7
			if af.font == nil then
				af.font = false
				local ao, ap = false, nil
				if f.can(af.words) then ao, ap = pcall(z.picture, f.picture) end
				if ao and ap then af.font = ap end
				return
			end
			local ao = af.font
			local function ap(aq)
if ao then return f.measure(aq, am) end
				return z.measure and z.measure(aq, an, "plain") or #aq * an * 0.5
			end
			if not af.ready then
				local function aq(ar, as)
local at, au = {}, ""
					for av in string.gmatch(ar, "%S+") do
						local aw = au == "" and av or (au .. " " .. av)
						if au ~= "" and ap(aw) > as then
							table.insert(at, au)
							au = av
						else
							au = aw
						end
					end
					table.insert(at, au)
					return at
				end
				for ar, as in ipairs(af.pages) do

					local at = aq(as.text, o.card_text_width)
					local au = o.card_text_width
					while au > 80 do
						local av = aq(as.text, au - 10)
						if #av > #at then break end
						at, au = av, au - 10
					end
					as.lines, as.wide = at, 0.0
					for av, aw in ipairs(at) do as.wide = math.max(as.wide, ap(aw)) end
				end
				af.ready = true
			end

			local aq = o.card_line
			local ar, as = af.pages[1], nil
			for at, au in ipairs(af.pages) do
				if al >= au.from then ar, as = au, af.pages[at - 1] end
			end
			local at, au = al - ar.from, #ar.lines
			c.typing(ar.typing > 0 and at >= o.card_next and at < o.card_next + ar.typing, ak)


			local av = 1
			for aw, ax in ipairs(af.pages) do
				av = math.min(av,
					o.card_max_width / (o.card_tip_right + o.card_tail_width + ax.wide + 2 * o.card_pad_x + o.card_border),
					o.card_max_height / (1080 - o.card_tip_y + am + aq * (math.max(#ax.lines, 2) - 1) + 2 * o.card_pad_y + o.card_border))
			end

			local aw = math.clamp(af.t / o.card_fade_out, 0, 1)
			aw = aw * aw * (3 - 2 * aw)
			local ax = math.clamp(al / o.card_fade_in, 0, 1)
			ax = math.min(ax * ax * (3 - 2 * ax), aw)
			local ay = o.card_man_height * av
			local az = ay * o.card_man_shape
			z.image(af.man, z.width() - o.card_man_right * av - az, 1080 - (1080 - o.card_man_top) * av, az, ay, { 255, 255, 255, ax })

			local aA = math.clamp((al - o.card_pop_after) / o.card_pop, 0, 1)
			if aA <= 0 then return end
			if not af.heard and al >= (af.chime or 0.0) then
				af.heard = c.message() or al > 3.0
				af.chime = al + 0.5
			end
			local aB, aC = aA - 1, o.card_pop_bounce
			local aD = 1 + (aC + 1) * aB * aB * aB + aC * aB * aB
			if aD <= 0.02 then return end
			aD *= av
			local Y, Z = ar.wide, au - 1
			if as then
				local _ = math.clamp(at / math.max(0.01, o.card_next), 0, 1)
				_ = _ * _ * (3 - 2 * _)
				Y, Z = as.wide + (ar.wide - as.wide) * _, #as.lines - 1 + (au - #as.lines) * _
			end
			local _, aE = (Y + 2 * o.card_pad_x) * aD, (am + aq * Z + 2 * o.card_pad_y) * aD
			am, an, aq = am * av, an * av, aq * av
			local aF, aG, aH, aI = o.card_tail_width * aD, o.card_tail_height * aD, o.card_corner * aD, o.card_border * av
			local aJ, aK = z.width() - o.card_tip_right * av - aF - _, 1080 - (1080 - o.card_tip_y) * av - aE
			local aL = math.min(1, aA / 0.25)
			if aw < 1 then aL = 1 - math.sqrt(1 - aw) end
			local function aM(aN, aO)return { aN[1], aN[2], aN[3], (aN[4] or 1) * aO } end
			ai(aJ - aI, aK - aI, _ + 2 * aI, aE + 2 * aI, aH + aI, aF + aI, aG + aI, aM(o.card_border_color, aL))
			ai(aJ, aK, _, aE, aH, aF, aG, aM(o.card_back, aL))

			local aN = math.clamp((aA - 0.55) / 0.45, 0, 1) * aw
			if aN > 0 then
				local aO = ar.typing > 0 and math.floor(math.max(0, at - o.card_next) * o.card_type_speed) or math.huge
				for aP, aQ in ipairs(ar.lines) do
					if aO <= 0 then break end
					local aR = #aQ
					aQ = u(aQ, aO)
					aO -= aR
					local aS = aJ + _ / 2 - ar.wide * av / 2
					local aT = aK + aE / 2 + (aP - 1) * aq - (am + aq * (au - 1)) / 2
					if ao then
						f.draw(z, ao, aQ, aS, aT, am, aM(o.card_text_color, aN))
					else
						z.text(aQ, aS, aT, { size = an, face = "plain", capline = true, color = aM(o.card_text_color, aN) })
					end
				end
			end
		end
		q.hud(function(ak)
			local al, am = pcall(aj, ak)
			if al then return end

			i(_ZS[57] .. tostring(am))
			af.step, af.t = -1, 0.0
			ae(_ZS[40], af.words)
		end)
		local ak = { _ZS[58], _ZS[59], _ZS[60] }
		local al = _ZS[61]
		local am = { 0, 0, 0, 0.55 }
		local an, ao = {} , { 0, 0, 0, 1 }
		local function ap(aq, ar, as, at)
			table.clear(an)
			for au, av in at do an[au] = av end
			ao[4] = am[4] * ((at.color and at.color[4]) or 1)
			an.color = ao
			z.text(aq, ar + 1.5, as + 1.5, an)
			z.text(aq, ar, as, at)
		end
		q.hud(function(aq)
			aq = aq or 0
			local ar = l.ease("hack", aa.on or aa.done > 0, aq)
			if not (aa.on or aa.done > 0) then return end
			if q.busy and q.busy() then return end
			if aa.done > 0 then aa.done = math.max(0, aa.done - aq) end
			P(aq)
			K(aq)
			local as = not aa.on
			local at = as and 1 or math.clamp(aa.t, 0, 1)
			local au = as and math.min(ar, math.clamp(aa.done / math.max(0.01, g.fade_out_seconds), 0, 1)) or ar
			local function av(aw, ax)return { aw[1], aw[2], aw[3], (aw[4] or 1) * au * (ax or 1) } end
			aa.code_t -= aq
			if aa.code_t <= 0 then
				local aw = {}
				for ax = 1, 20 do
					local ay = math.random(1, 16)
					aw[ax] = string.sub(al, ay, ay) .. ((ax % 4 == 0) and " " or "")
				end
				aa.code_t, aa.code = 0.06, table.concat(aw)
			end
			local aw, ax = z.width() / 2, z.height() / 2
			local ay = 104
			local az = ay * 5 / 64
			local aA = az * 0.8
			if y.set then
				local aB = as and (0.25 + 0.5 * au) or (0.12 + 0.1 * math.sin(at * 40))
				local aC = ay * 1.5
				z.image({ key = x, name = _ZS[54] }, aw - aC / 2, ax - aC / 2, aC, aC, av({ 255, 140, 200, aB }))
			end
			local aB = ay / 2 - 2 * aA
			z.shape(_ZS[32], aw - aB, ax - aB, aB * 2, aB * 2, av(E))
			if I.fill then
				local aC = 60 * ay / 104
				ah(I.fill, aw, ax, aC, 0, 1, av(D))
				ah(I.fill, aw, ax, aC, 0, at, av(B))
			else
				z.shape("ring", aw - ay / 2, ax - ay / 2, ay, ay, av(D))
				H(aw, ax, ay / 2 - aA, 0, at, 2 * aA, av(B), 0.35)
			end
			if as then
				z.shape("check", aw - 13, ax - 13, 26, 26, av(F))
			else
				local aC = 16
				local aD = z.cap_size and z.cap_size(aC, "heavy") or aC / 0.7
				z.text(string.format("%d%%", math.floor(at * 100)), aw, ax - aC / 2,
					{ size = aD, face = "heavy", align = _ZS[26], capline = true, color = av(F) })
			end
			local aC = as and "" or ak[math.min(3, math.floor(at * 3) + 1)]
			local aD = ax + ay / 2 + 22
			local aE = 17
			local aF = z.cap_size and z.cap_size(aE, _ZS[1]) or aE / 0.7
			ap(aC, aw, aD, { size = aF, face = _ZS[1], align = _ZS[26], capline = true, tracking = 1.2,
				color = as and av(A) or av(F) })
			if not as then
				local aG = z.cap_size and z.cap_size(9, "plain") or 13
				ap(aa.code, aw, aD + aE + 12, { size = aG, align = _ZS[26], capline = true, tracking = 1.5,
					color = av({ 220, 220, 230, 0.55 }) })
			end
		end)
		local aq = {
			l = { size = 15, face = _ZS[1], capline = true, tracking = 1.2, color = F },
			r = { size = 15, face = _ZS[1], capline = true, tracking = 1.2, align = "right", color = F },
			pct = -1, pct_s = "0%",
			bar = { 60, 58, 66, 0.85 }, jam = { 150, 60, 100, 1 },
			hints = { { _ZS[62], p.drill_stop_hint } },
			cool = { 236, 236, 240, 1 }, warm = { 255, 150, 60, 1 }, hot = { 240, 40, 30, 1 },
			mixed = { 0, 0, 0, 1 }, glow = { 0, 0, 0, 1 },
			heat_bg = { 44, 44, 52, 0.75 }, heat_fg = { 240, 110, 60, 1 },
			mix = nil ,
		}
		aq.mix = function(ar, as, at)
local au = aq.mixed
			au[1], au[2], au[3], au[4] = ar[1] + (as[1] - ar[1]) * at, ar[2] + (as[2] - ar[2]) * at, ar[3] + (as[3] - ar[3]) * at, 1
			return au
		end
		local ar = { t = 0.0, value = "" }
		q.hud(function(as)
			as = as or 0
			if (l.hold_t or 0) > 0 then l.hold_t = math.max(0, l.hold_t - as) end
			local at = (l.hold_t or 0) > 0 and m.mode == _ZS[63] and not g.drill_minigame
			local au = l.ease(_ZS[64], at, as)
			if au <= 0 or (q.busy and q.busy()) then return end
			P(as)
			K(as)
			local av = math.clamp(m.progress, 0, 1)
			local aw, ax = z.width() / 2, z.height() / 2
			local ay, az = 104, 104 * 5 / 64
			local aA = az * 0.8
			local aB = av >= 1
			local aC = au
			local function aD(aE, aF)
return { aE[1], aE[2], aE[3], (aE[4] or 1) * aC * (aF or 1) }
			end
			if y.set then
				local aE = 0.12 + 0.1 * math.sin(av * 40)
				local aF = ay * 1.5
				z.image({ key = x, name = _ZS[54] }, aw - aF / 2, ax - aF / 2, aF, aF, aD({ 255, 140, 200, aE }))
			end
			local aE = ay / 2 - 2 * aA
			z.shape(_ZS[32], aw - aE, ax - aE, aE * 2, aE * 2, aD(E))
			if I.fill then
				local aF = 60 * ay / 104
				ah(I.fill, aw, ax, aF, 0, 1, aD(D))
				ah(I.fill, aw, ax, aF, 0, av, aD(B))
			else
				z.shape("ring", aw - ay / 2, ax - ay / 2, ay, ay, aD(D))
				H(aw, ax, ay / 2 - aA, 0, av, 2 * aA, aD(B), 0.35)
			end
			if aB then
				z.shape("check", aw - 13, ax - 13, 26, 26, aD(F))
			else
				local aF = 16
				local aG = z.cap_size and z.cap_size(aF, "heavy") or aF / 0.7
				ap(string.format("%d%%", math.floor(av * 100)), aw, ax - aF / 2,
					{ size = aG, face = "heavy", align = _ZS[26], capline = true, color = aD(F) })
			end
			local aF = aB and _ZS[65] or (l.hold_paused and p.drill_resume or
				(av < 0.02 and _ZS[66] or (av < 0.35 and _ZS[59] or
				(av < 0.75 and _ZS[67] or _ZS[68]))))
			local aG, aH = ax + ay / 2 + 22, 17
			local aI = z.cap_size and z.cap_size(aH, _ZS[1]) or aH / 0.7
			ap(aF, aw, aG, { size = aI, face = _ZS[1], align = _ZS[26], capline = true,
				tracking = 1.2, color = aB and aD(A) or aD(F) })
			if not aB then
				ar.t -= as
				if ar.t <= 0 then
					local aJ = {}
					for aK = 1, 20 do
						local aL = math.random(1, 16)
						aJ[aK] = string.sub(al, aL, aL) .. ((aK % 4 == 0) and " " or "")
					end
					ar.value, ar.t = table.concat(aJ), 0.06
				end
				local aJ = z.cap_size and z.cap_size(9, "plain") or 13
				ap(ar.value, aw, aG + aH + 12, { size = aJ, align = _ZS[26],
					capline = true, tracking = 1.5, color = aD({ 220, 220, 230, 0.55 }) })
			end
		end)
		q.hud(function(as)
			local at = m.mode == _ZS[63] and g.drill_minigame and g.native_gauges
			if not at then
				if y.held and not (aa.on or aa.done > 0 or ab.t > 0) then
					local au = (vise ).gameui
					if au and au.texture_set_release then pcall(au.texture_set_release, x) end
					y.held, y.set = false, false
				end
				return
			end
			if q.busy and q.busy() then return end
			P(as or 0)
			K(as or 0)
			local au, av = z.width() / 2, 1080 * 0.64
			do
				local aw, ax = 300, av - 104
				local ay = math.clamp(m.progress, 0, 1)
				local az = 15
				local aA = z.cap_size and z.cap_size(az, _ZS[1]) or az / 0.7
				local aB = w.jam > 0
				aq.l.size, aq.l.color, aq.r.size = aA, aB and A or F, aA
				local aC = math.floor(ay * 100)
				if aC ~= aq.pct then aq.pct, aq.pct_s = aC, string.format("%d%%", aC) end
				ap(aB and _ZS[69] or _ZS[70], au - aw / 2, ax - az - 10, aq.l)
				ap(aq.pct_s, au + aw / 2, ax - az - 10, aq.r)
				z.rect(au - aw / 2, ax, aw, 5, aq.bar)
				if ay > 0 then z.rect(au - aw / 2, ax, aw * ay, 5, aB and aq.jam or A) end
				if not y.bound or l.rebind then
					y.bound, l.rebind = true, false
					pcall(q.input.bind, _ZS[62], { g.key_stop }, { g.pad_stop }, g.key_stop, g.pad_stop)
				end
				pcall(q.hints, aq.hints)
			end
			local aw = w.pad
			if aw == nil then aw = b.device() == "pad" end
			local ax, ay = l.GLYPH[g.pad_ring_left], l.GLYPH[g.pad_ring_right]
			X(au - 78, av, w.a, w.za, w.ina, ax or "", (aw and not ax) and g.pad_ring_left or g.key_ring_left)
			X(au + 78, av, w.b, w.zb, w.inb, ay or "", (aw and not ay) and g.pad_ring_right or g.key_ring_right)
			local az = math.clamp(w.heat, 0, 1)
			if I.drill then
				I.t = I.t + (as or 0)
				local aA, aB, aC = aq.cool, aq.warm, aq.hot
				local aD = az < 0.5 and aq.mix(aA, aB, az / 0.5) or aq.mix(aB, aC, (az - 0.5) / 0.5)
				local aE = 0.0
				if w.jam > 0 then
					aD = aC
					aE = (math.floor(I.t * 4) % 2 == 0) and 0.8 or 0.25
				elseif az > 0.4 then
					local aF = 2 + az * 8
					aE = (az - 0.4) / 0.6 * (0.55 + 0.35 * math.sin(I.t * aF))
				end
				local aF, aG = 50, av + 72
				if aE > 0.02 and y.set then
					local aH = aF * 1.9
					local aI = aq.glow
					aI[1], aI[2], aI[3], aI[4] = aD[1], aD[2] * 0.8, aD[3] * 0.6, aE
					z.image(Q, au - aH / 2, aG - aH / 2, aH, aH, aI)
				end
				z.image(I.drill, au - aF / 2, aG - aF / 2, aF, aF, aD)
			else
				local aA, aB = 240, av + 80
				z.rect(au - aA / 2, aB, aA, 8, aq.heat_bg)
				z.rect(au - aA / 2, aB, aA * az, 8, w.jam > 0 and A or aq.heat_fg)
			end
		end)
	end)
end
end



function n.clock_width(ag)return 7 * ag.digit + 2 * ag.mark end
function n.clock(ag, ah, ai, aj, ak)
local al, am = math.floor(math.max(0, ah) * 1000), ak.color
	local an = string.format(_ZS[71], al // 60000, al // 1000 % 60, al % 1000)

	for ao = 1, #an do
		local ap = string.sub(an, ao, ao)
		local aq = if ap == ":" or ap == "." then ak.mark else ak.digit
		ag.text(ap, ai + aq / 2 + 2, aj + 2, { size = ak.size, face = ak.face, capline = ak.capline, color = { 0, 0, 0, 0.8 * ak.a }, align = _ZS[26] })
		ag.text(ap, ai + aq / 2, aj, { size = ak.size, face = ak.face, capline = ak.capline, color = { am[1], am[2], am[3], ak.a }, align = _ZS[26] })
		ai += aq
	end
end
function n.timer(ag, ah)
if q then



	local function ai(aj, ak, al)
local am = b.focus()
		if am and not aj.focus then aj.since = 0.0 end
		aj.focus = am
		aj.since = (aj.since or 99.0) + al
		local an = am or aj.since < 1 / ak + o.fade_away_least
		aj.v = math.clamp((aj.v or 1.0) + (an and -al or al) * ak, 0, 1)
		return aj.v * aj.v * (3 - 2 * aj.v), an
	end
	local aj, ak = {}, {}
	local al = ""
	q.hud(function(am)
		if g.show_officer_count ~= true or not l.first_count or (q.busy and q.busy()) then return end
		local an, ao = l.first_count()
		if an then al = string.format(p.officers, an, ao) end
		local ap = l.ease(_ZS[72], an ~= nil, am)
		if ap <= 0 then return end
		local aq, ar = q.draw, o.count_color
		local as, at = aq.width() - o.count_from_right, o.count_y
		local au = { size = aq.cap_size and aq.cap_size(o.count_size, "plain") or o.count_size / 0.7, face = "plain", align = "right",
			capline = true, color = { 0, 0, 0, 0.85 * ap } }
		for av, aw in ipairs({ { -1.5, -1.5 }, { 1.5, -1.5 }, { -1.5, 1.5 }, { 1.5, 1.5 } }) do aq.text(al, as + aw[1], at + aw[2], au) end
		au.color = { ar[1], ar[2], ar[3], (ar[4] or 1) * ap }
		aq.text(al, as, at, au)
	end)
	q.hud(function(am)
		if l.bang_screen then pcall(l.bang_screen, q.draw) end
		local an = l.heist
		if q.busy and q.busy() then aj, l.fades.timer = {}, 0 return end
		local ao = l.ease("timer", l.big_clock ~= nil or an.vi ~= nil and (l.timer_near == true or not l.fixed(_ZS[73])), am)
		if ao <= 0 then aj = {} return end
		local ap = q.draw

		local aq = ai(aj, o.timer_fade_speed, am or 0)
		if aq <= 0 then return end
		local ar = math.max(0, l.big_clock or an.left or 0)
		local as = (o.timer_color_at and ar <= o.timer_color_at) and o.timer_warn_color or o.timer_color
		local at = 1.0
		if o.timer_blink_at and ar <= o.timer_blink_at then
			local au = o.timer_blink_speed or 6.0
			at = (math.sin(ar * au * math.pi * 2) >= 0) and 1.0 or 0.15
		end
		local au = { size = o.timer_size, digit = o.timer_digit_width, mark = o.timer_dot_width, face = o.timer_font, color = as, a = aq * at * ao }
		n.clock(ap, ar, ap.width() - o.timer_from_right - n.clock_width(au), o.timer_y, au)
	end)

	q.hud(function(am)
		local an = ag.list == "packs" and ag.packs ~= nil
		if ag.packs then l.shop_last = ag.packs end
		local ao, ap = 1.0, false
		if an then ao, ap = ai(ak, o.shop_fade_speed, am or 0) else ao = l.shop_shade or 1.0 end
		l.shop_shade = ao
		if not an and (l.fades.shop or 0) <= 0 then ak, l.shop_shade = {}, 1.0 end
		ag.looks = ap
		local aq = l.ease("shop", an, am)
		local ar = aq * ao
		local as = l.shop_last
		if ar <= 0 or not as or (q.busy and q.busy()) then return end
		local at = q.draw
		local au = b.device() == "pad"
		local function av(aw)return { aw[1], aw[2], aw[3], (aw[4] or 1) * ar } end
		local aw, ax, ay = av(o.shop_text), av(o.shop_dim), av(o.shop_accent)
		local az = math.min(3, #g.charge_packs)
		local aA = #as > az + 1
		local aB = if aA then az + 1 else az
		local aC, aD, aE, aF = o.shop_width, o.shop_row_height, 6, 16
		local aG, aH = 66, 58
		local aI = aG + aB * aD + (aB - 1) * aE + aH
		local aJ = at.width() - o.shop_from_right - aC + (1 - aq) * 24
		local aK = 1080 - o.shop_from_bottom - aI

		local function aL(aM, aN, aO, aP, aQ, aR, aS, aT)
			local w = at.cap_size and at.cap_size(aP, aQ) or aP / 0.7
			at.text(aM, aN, aO - aP / 2, { size = w, face = aQ, color = aR, align = aS or "left", capline = true, tracking = aT or 0 })
		end

		local function aM(aN, aO, aP, aQ)
if au then
				local aR, aS = 30, 30
				if at.button_size then
					local aT, w, x = pcall(at.button_size, aO, 30)
					if aT and type(w) == _ZS[31] and type(x) == _ZS[31] then aR, aS = w, x end
				end
				at.icon(aO, aP, aQ - aS / 2, aR, aS, { 255, 255, 255, ar })
				return aR
			end
			local aR = 13
			local aS = at.cap_size and at.cap_size(aR, "heavy") or aR / 0.7
			local aT = math.max(30, (at.measure and at.measure(aN, aS, "heavy") or #aN * 11) + 18)
			at.round_rect(aP, aQ - 15, aT, 30, 6, av({ 249, 249, 249, 1 }))
			aL(aN, aP + aT / 2, aQ, aR, "heavy", av({ 22, 22, 28, 1 }), _ZS[26])
			return aT
		end
		at.round_rect(aJ, aK, aC, aI, 12, av(o.shop_back))
		aL(p.shop_title, aJ + aF + 2, aK + 33, 20, _ZS[1], aw, "left", 1.4)
		aL(string.format(p.shop_have, ag.have or 0), aJ + aC - aF - 2, aK + 33, 12, "heavy", ax, "right", 0.8)
		at.rect(aJ + aF, aK + 54, aC - aF * 2, 2, av({ 255, 255, 255, 0.12 }))
		at.rect(aJ + aF, aK + 54, 46, 2, ay)
		local aN = { "btn_a", "btn_x", "btn_y" }
		for aO = 1, aB do
			local aP = aK + aG + (aO - 1) * (aD + aE)
			local aQ = aP + aD / 2
			local aR, aS = aJ + aF, aC - aF * 2
			at.round_rect(aR, aP, aS, aD, 8, av(o.shop_row_back))
			local aT = as[aO]
			local w = math.clamp(tonumber(aT and aT.progress) or 0, 0, 1)
			if w > 0 then at.round_rect(aR, aP, math.max(16, aS * w), aD, 8, av({ ay[1], ay[2], ay[3], 0.55 })) end
			aM(tostring(aO), if aO > az then _ZS[74] else aN[aO], aR + 11, aQ)
			local x = g.charge_packs[aO]
			local y = if aO > az then p.shop_breach else string.format(p.shop_row, x[1])
			local z = if aO > az then ah(tonumber(g.breach_price) or 20000) else ah(x[2])
			aL(y, aR + 58, aQ, 17, _ZS[1], aw, "left", 0.6)
			aL(z, aR + aS - 14, aQ, 17, _ZS[1], if w > 0 then aw else ay, "right", 0.6)
		end
		local aO = aK + aI - aH / 2
		local aP = aM(_ZS[75], "btn_b", aJ + aF, aO)
		aL(p.shop_leave, aJ + aF + aP + 12, aO, 13, _ZS[1], aw, "left", 0.8)
		aL(p.shop_hold, aJ + aC - aF - 2, aO, 11, "heavy", ax, "right", 0.8)
		local aQ = as[#as]
		local aR = math.clamp(tonumber(aQ and aQ.progress) or 0, 0, 1)
		if aR > 0 then at.rect(aJ + aF, aK + aI - 5, (aC - aF * 2) * aR, 2, aw) end
	end)
end
end




function n.helicopter()
if q then
	pcall(function()
		local ag = 0.6
		local ah = 0.8
		local ai, aj = 0.42, 0.375
		local ak = 1.5
		local al = { _ZS[76], "->v3" }
		local am = { _ZS[77], _ZS[78] }
		local an = { _ZS[79], "->f32" }
		local ao = q.draw
		local ap = 0.0
		local aq = { 0, 0, 0, 0 }
		local ar = { 0, 0, 0, 0 }
		local as = nil
		local at = nil
		local au, av = false, false


		local function aw(ax)
if ax == nil or type(vise.native.handle_valid) ~= _ZS[80] then return false end
			local ay, az = pcall(vise.native.handle_valid, ax)
			if not ay or not az then return false end
			local aA, aB = pcall(j, h.ENTITY_EXISTS, ax)
			return aA and aB == true
		end
		q.hud(function(ax)
			if q.busy and q.busy() then return end


			if not au then
				au = true
				local ay, az = pcall(ao.picture, _ZS[81])
				if ay then as = az end
				if not as then i(_ZS[82]) end
				return
			end
			if not av then
				av = true
				local ay, az = pcall(ao.picture, _ZS[83])
				if ay then at = az end
				if not at then i(_ZS[84]) end
				return
			end
			local ay = if type(ax) == _ZS[31] then math.max(0.0, ax) else 0.0
			ap = (ap + ay * ak) % 1.0
			local az = l.heist
			for aA, aB in ipairs({ az and az.zones or {}, az and az.responses or {} }) do
				for aC, aD in pairs(aB) do
					local aE = aD.helicopter
					local aF = aE and aE.mark
					if not aF or not aw(aE.vehicle) then continue end
					local aG, aH, aI = j(h.GET_ENTITY_COORDS, aE.vehicle, true)
					local aJ = j(h.PLAYER_PED_ID)
					local aK, aL, aM = j(h.GET_ENTITY_COORDS, aJ, true)
					if not (type(aG) == _ZS[31] and type(aH) == _ZS[31] and type(aI) == _ZS[31]
						and type(aK) == _ZS[31] and type(aL) == _ZS[31] and type(aM) == _ZS[31]) then
						aE.mark_alpha = 0.0
						continue
					end


					local aN = math.sqrt((aG - aK) ^ 2 + (aH - aL) ^ 2 + (aI - aM) ^ 2)
					local aO, aP = 157.5, 175.0
					local aQ = 1.0 - math.clamp((aN - aO) / (aP - aO), 0.0, 1.0)
					local aR = math.min(math.clamp(tonumber(aF.target_alpha) or 0.0, 0.0, 1.0), aQ)
					aE.mark_alpha = aR
					if aE.mark_alpha <= 0.001 then continue end
					local aS, aT, w = j(al)
					local x, y, z = j(am, 2)
					local A = j(an)
					if not (type(aG) == _ZS[31] and type(aS) == _ZS[31] and type(x) == _ZS[31]
						and type(z) == _ZS[31] and type(A) == _ZS[31] and A > 0) then continue end

					local B, C, D = aG - aS, aH - aT, aI - w
					local E, F, G, H = math.sin(x), math.cos(x), math.sin(z), math.cos(z)
					local I = B * H + C * G
					local J = B * G * E - C * H * E + D * F
					local K = -B * G * F + C * H * F + D * E

					local L = 1.0
					if K > 0.1 then
						local M = math.tan(math.rad(A) / 2)
						local N = I / K / (M * ao.width() / ao.height())
						local O = J / K / M
						L = math.clamp((math.max(math.abs(N), math.abs(O)) - 1.0) / ah, 0.0, 1.0)
					end
					local M = aE.mark_alpha * L
					if M <= 0.01 then continue end

					local N = math.atan2(-(J + math.min(K, 0.0)), I)
					local O = ao.width() * (0.5 + ai * math.cos(N))
					local P = ao.height() * (0.5 + aj * math.sin(N))
					local Q = ao.height() / 1080
					local R = math.floor(ap * 64) % 64
					if as then
						local S, T = ((R % 8) * 128 + 2) / 1024, ((R // 8) * 128 + 2) / 1024
						aq[1], aq[2], aq[3], aq[4] = S, T, S + 124 / 1024, T + 124 / 1024
						local U = 23 * Q
						ao.image(as, O - U / 2, P - U / 2, U, U, { 255, 255, 255, M }, aq)
					end
					if at then

						local S = (N + math.pi / 2) % (2 * math.pi)
						local T = math.floor(S / (2 * math.pi) * 64 + 0.5) % 64
						local U, V = ((T % 8) * 128 + 2) / 1024, ((T // 8) * 128 + 2) / 1024
						ar[1], ar[2], ar[3], ar[4] = U, V, U + 124 / 1024, V + 124 / 1024
						local W = 19 * Q
						local X = 19 * Q
						local Y = O + math.cos(N) * X - W / 2
						local Z = P + math.sin(N) * X - W / 2
						ao.image(at, Y, Z, W, W, { 255, 255, 255, M }, ar)
					end
					if not as and not at then
						ao.text("X", O, P, { size = 18 * Q, face = "heavy", align = _ZS[26], color = { 255, 255, 255, M } })
					end
				end
			end
		end)
	end)
end
end


return n
