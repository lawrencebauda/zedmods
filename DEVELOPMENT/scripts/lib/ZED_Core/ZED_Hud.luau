--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]]
-- ============================================================================
-- ZED_Bank HUD - everything the mod draws on the screen: status lines, badges, messages, drill rings, hacking, countdown, Yasmani's list, helicopter
-- marker. (Prompts: ZED_CustomPrompt.luau. Labels, borders: ZED_Debug.luau.)
--
--   local Hud = require("ZED_Core/ZED_Hud")
--   Notice.show("name")           every notice, its words and fonts: ZED_Notice.luau
--   Hud.notice("Title", "text")   message for 8 s, also in vise.log        Hud.toast("text")   5 s        Hud.ACQ.tell(title, sub, warn, log text)
--   Hud.item("+8 Drill Charges", paid)   the game's own message line, paid = with the payment sound
--   Hud.yasmani("words")          a message from Renzu (up to .293 from Yasmani) like the game's own from Jason, as big as the words, bottom right, with success.wav (look: card_* in LOOK); { "a", "b" } = one
--                                 after the other in the same bubble, typed from the second on
--   Hud.no_funds("$9,000")        "Not enough funds" in red with ERROR.wav (look: funds_* in LOOK)
--   Hud.LOOK, Hud.TEXT            layout and words, to edit below
--   Hud.STATUS.lines / .badges    what stands at the bottom                Hud.HACK            the hacking screen (on, t, done)
--   Hud.UI                        VISE's ui_kit, nil when it is missing
-- ZED_DLC.luau calls Hud.gauges / timer / helicopter once at the start. Their ORDER is kept on purpose: the game shows 400 sprites a
-- frame, what is registered last is dropped first.
-- GTA VI + VISE only (no GTA V / FiveM); see AI_MODDING_CONTEXT.md. Bank Heist Mod by SIEMIPIER (https://github.com/SIEMIPIER/Bank-Heist-Mod) is the origin
-- of parts of this code, changed for ZED_BankHeist.
-- ============================================================================
local Core = require("ZED_Core/ZED_Core")
local LOGS = Core.LOGS -- ZED_Logs.luau is there
local Input = require("ZED_Core/ZED_Input")
local Sound = require("ZED_Core/ZED_Sound")
local Notice = require("ZED_Core/ZED_Notice") -- the words and fonts of every notice
local Prompts = require("ZED_Core/ZED_Prompts")
local BubbleFont = require("ZED_Core/ZED_BubbleFont") -- the letters of Renzu's message
local CFG, N, log_, nat, dist = Core.CFG, Core.N, Core.log, Core.nat, Core.dist
local SLOW, S = Core.SLOW, Core.S
local Hud = {} :: any

-- ============================================================================
-- EDIT HERE: screen text and layout. Save the file and reload the script.
-- Keep every %d / %s in a line, in the same order (%% shows a % sign).
-- Positions are on a 1080-high screen; "from_right" is measured from the right edge.
-- Timer length, red zone length, prices and keys are in ZED_Settings.luau.
-- ============================================================================
local LOOK = {
	-- countdown timer
	timer_from_right = 40,
	timer_y = 994,
	timer_size = 54,
	timer_font = "condensed",
	timer_color = { 255, 255, 255 },      -- normal timer color (R, G, B)
	timer_warn_color = { 255, 40, 40 },   -- warning/red color once time <= timer_color_at (R, G, B)
	timer_color_at = 5.0,                 -- seconds left to switch timer color to timer_warn_color
	timer_blink_at = 5.0,                 -- seconds left to start blinking the timer
	timer_blink_speed = 6.0,              -- blink frequency (cycles per second; higher = faster)
	timer_digit_width = 25,       -- raise these two if you raise timer_size
	timer_dot_width = 12,
	timer_fade_speed = 5,         -- while right mouse / LT is held
	-- "Not enough funds": stands where the game writes "+4 Drill Charges", in the same font and size (measured on a screenshot, 2026-12-30)
	funds_from_right = 33,
	funds_y = 459,
	funds_row = 42,               -- one line further down while a "+N" message is still there
	funds_size = 17,              -- height of its capital letters
	funds_font = "plain",
	funds_color = { 240, 72, 72, 1 }, -- the red of the game's own "- $4,800"
	funds_outline = 1.5,          -- thickness of the black outline, like the game's own lines have; 0 = none
	funds_seconds = 4.0,
	-- Renzu's message, bottom right, like the game's own from Jason and Lucia (sizes for a screen 1080 high, measured on the user's screenshot, 2027-01-02).
	-- The bubble, his picture, his name and the key are the user's pictures, put together by dev/make_renzu_message.py (PARTS below). The bubble grows with its words, upwards and to the left.
	card_picture = "ZED_Images/renzu_message.png",
	card_name = "Renzu",          -- only for the plain notice when the picture does not load: the name in the bubble is part of the picture
	card_nobody = "Unknown",
	card_between = 1.0,           -- seconds between a message that has faded and the next one
	card_right = 37.5,            -- from the right edge of the screen to the bubble
	card_bottom = 29,             -- from the lower edge of the screen to the bubble
	card_least = 193,             -- the bubble is never narrower
	card_pad = 18,                -- left and right of the words
	card_face_x = 17,             -- his picture, from the left edge of the bubble
	card_face_y = 15.5,           -- ... and from its upper edge
	card_name_x = 67,             -- his name
	card_name_base = 39.7,        -- the line it stands on, from the upper edge
	card_words_base = 78.5,       -- the line the first line of words stands on, from the upper edge
	card_under = 20,              -- from the last line of words to the lower edge
	card_text_width = 320,        -- longer lines are broken
	card_text_size = 15,          -- height of its capital letters
	card_text_space = 0.045,      -- between the letters, in parts of their size
	card_line = 25,               -- from one line to the next
	card_name_color = { 30, 31, 38, 1 },
	card_text_color = { 42, 44, 54, 1 },
	card_key = true,              -- the arrow key next to the bubble, crossed out: there is nothing to open on the phone. false = no key
	card_key_alpha = 0.45,        -- faded: 0 = not to be seen, 1 = as strong as the game's
	card_key_gap = 24.5,          -- between the key and the bubble
	card_key_up = 8.5,            -- the key above the lower edge of the bubble
	card_seconds = 8.0,           -- at least; longer words stay longer
	card_fade_out = 0.6,
	card_pop = 0.42,              -- how long the bubble takes to pop up
	card_pop_bounce = 1.7,        -- how far it swings over: 0 = not at all
	card_type_speed = 26,         -- a message of several texts: letters a second from the second text on
	card_next = 0.22,             -- seconds in which the bubble takes the size of the next text
	-- "1/3 officers" (first bank; only with show_officer_count = true in ZED_Settings.luau), above the countdown and the game's prompts. It does not fade with the right mouse button: that is how she aims.
	count_from_right = 40,
	count_y = 940,
	count_size = 20,              -- height of its capital letters
	count_color = { 255, 255, 255, 1 },
	-- map icon of the officers she has to kill
	officer_image = "ZED_Images/bounty.png", -- "" = the game's own red person instead (the two lines below)
	officer_parent = 0xE793A75A,  -- where the picture shows: blip_style_cop_persistent, like the helicopter's icon (0xFA79D23F = safehouse: also in the world)
	officer_style = 0xF31D9A7F,   -- blip_style_heat_vehicle: dark red
	officer_icon = 0xD13F4C9C,    -- blip_npc: a person
	officer_size = 1.0,           -- 1 = the game's size
	-- Yasmani's list
	shop_from_right = 48,
	shop_from_bottom = 108,       -- clear of the game's own prompt (YASMANI and the mouse) below it
	shop_width = 440,
	shop_fade_speed = 5,          -- right mouse / LT: 5 = gone in 0.2 s, 10 = in 0.1 s; coming back as well
	fade_away_least = 0.25,       -- after a short tap it stays gone this long (seconds) before it comes back
	shop_row_height = 52,
	shop_back = { 10, 10, 14, 0.86 },
	shop_row_back = { 255, 255, 255, 0.07 },
	shop_accent = { 255, 92, 170, 1 },    -- hold progress, line under the title, prices
	shop_text = { 249, 249, 249, 1 },
	shop_dim = { 176, 178, 188, 1 },
	-- red zone on the map
	zone_style = 0x45757068,      -- blip_style_wanted_radius
}

local TEXT = {
	-- Yasmani
	shop_title = "YASMANI",
	shop_title_trunk = "RENZU", -- the same list out of his trunk
	shop_have = "YOU HAVE %d CHARGES",
	shop_row = "%d DRILL CHARGES",
	shop_breach = "BREACHING CHARGE",
	-- (notices: ZED_Notice.luau)
	officers = "%d/%d officers",
	officer_name = "Assigned officer",
	-- Drilling
	cooldown = "This vault was just robbed. Come back in %d min.",
	drill_jam_wait = "The drill jammed - wait for it to cool down.",
	drill_progress = "Drilling %d%%   %s/%s   %s: stop",
	drill_moved = "Drilling stopped - you moved away.",
	drill_stopped_long = "Drilling stopped.",
	-- (prompts and key hints: ZED_Prompts.luau)
	vault_is_open = "",
	vault_already = "The vault is already open.",
	only_lucia = "Only Lucia can drill.",
	no_drill = "You've got no drill.",
	no_charges = "Drill's out of charge.",
	-- Status rows and map
	row_cctv = "Cloud CCTV",
	row_wiped = "Wiped",
	row_recording = "Recording",
	row_unmapped = "Not mapped",
	row_charges = "Drill charges",
	zone_name = "Bank Alarm",
} :: any
for name, line in Prompts.KEYS do TEXT[name] = line end
for name, line in Notice.LINES do TEXT[name] = line end -- the short lines at the right

local UI: any = nil
do
	local ok, kit = pcall(require, "ui_kit")
	if ok and type(kit) == "table" then
		UI = kit
		-- The kit only knows the menu keys: walking with W made it show Xbox buttons (see Input.device). With every key under one action it knows better.
		pcall(UI.input.bind, "ZED_Bank_keys", Input.KEY_NAMES, {}, "", "")
		pcall(UI.input.bind, "extra", { CFG.key_interact }, { CFG.pad_interact }, CFG.key_interact, CFG.pad_interact)
	end
end
local OBJ: any = nil
local PANEL: any = nil
local STATUS = { lines = {} :: { any }, badges = nil :: any, badge_h = 0, preview = false }
if UI then
	pcall(function()
		local Draw, Look = UI.draw, UI.look
		local H, C = Look.hud, Look.colors
		local BOX = { 32, 32, 44, 0.85 }
		local W = 360
		local LABEL = { 190, 190, 196, 1 }
		PANEL = UI.hud(function(_dt: number)
			local rows = STATUS.lines
			if #rows == 0 or (UI.busy and UI.busy()) then return end
			local step = 30
			local mid = Draw.width() / 2
			local y = 1040 - #rows * step
			local cap = 15
			local size = Draw.cap_size(cap, "condensed")
			for i, r in ipairs(rows) do
				local ry = y + (i - 1) * step
				local text, warn
				if type(r) == "table" then
					text, warn = tostring(r[1]) .. "   " .. tostring(r[2]), r[3]
				else
					text, warn = tostring(r), false
				end
				text = string.gsub(text, "%.$", "")
				local o = { size = size, face = "condensed", capline = true, tracking = 1.1, align = "center",
					color = warn and C.pink or { 240, 240, 244, 1 } }
				local sh = table.clone(o)
				sh.color = { 0, 0, 0, 0.6 }
				UI.text(string.upper(text), mid + 1.5, ry + 1.5, sh)
				UI.text(string.upper(text), mid, ry, o)
			end
		end)
	end)
end

if UI then
	pcall(function()
		local Draw, Look = UI.draw, UI.look
		local H = Look.hud
		local B = { pic = nil :: any, tries = 0, wait = 0.0, a = { alarm = 0.0, cctv = 0.0, drill = 0.0 } }
		local RIM, RED, GREY, WHITE = { 22, 20, 26, 0.95 }, { 150, 24, 34, 1 }, { 64, 62, 70, 1 }, { 255, 255, 255, 1 }
		local CELL = { alarm = 0, cctv = 1, drill = 2 }
		local WANT = { alarm = false, cctv = false, drill = false }
		local ORDER = { "drill", "cctv", "alarm" }
		local PREVIEW = { alarm = true, cctv = true, drill = 2 }
		local F1, F2, F3, F4 = { 0, 0, 0, 1 }, { 0, 0, 0, 1 }, { 0, 0, 0, 1 }, { 0, 0, 0, 1 }
		local BUV = { 0, 0, 0, 0 }
		local CHIP = { size = 9 / 0.7, face = "heavy", align = "center", capline = true, color = F4 }
		local function fade(o: { number }, c: { number }, a: number): { number }
			o[1], o[2], o[3], o[4] = c[1], c[2], c[3], (c[4] or 1) * a
			return o
		end
		local function pic(dt: number): any
			if B.pic or B.tries >= 5 then return B.pic end
			local g = (vise :: any).gameui
			if not (g and g.picture_load) then return nil end
			B.wait -= dt
			if B.wait > 0 then return nil end
			B.wait, B.tries = 1.0, B.tries + 1
			local ok, key, why = pcall(g.picture_load, "ZED_Images/badges.png", "ZED_Bank_badges_2x2")
			if ok and type(key) == "string" then B.pic = { key = key, name = "ZED_Bank_badges_2x2" }
			elseif B.tries == 1 then if LOGS then log_("badges picture not loaded: " .. tostring(ok and why or key)) end end
			return B.pic
		end
		UI.hud(function(dt: number)
			local st = STATUS.badges
			if STATUS.preview then st = PREVIEW end
			local want = WANT
			want.alarm = st ~= nil and st.alarm == true
			want.cctv = st ~= nil and st.cctv == true
			want.drill = st ~= nil and st.drill ~= nil
			local any = false
			for k, on in want do
				B.a[k] = math.clamp(B.a[k] + (on and 1 or -1) * (dt or 0) * 4, 0, 1)
				if B.a[k] > 0.01 then any = true end
			end
			local size, gap = 30, 6
			if not any or (UI.busy and UI.busy()) then STATUS.badge_h = 0 return end
			local p = pic(dt or 0)
			STATUS.badge_h = 0
			local n = 0
			for _, k in ORDER do
				if B.a[k] > 0.01 then n += 1 end
			end
			local x = Draw.width() / 2 + (n * size + (n - 1) * gap) / 2 - size - (CFG.badge_dx or 0)
			local y = 924 + (CFG.badge_dy or 0)
			for _, k in ORDER do
				local a = B.a[k]
				if a > 0.01 then
					local charges = st and st.drill
					local disc = (k == "drill" and type(charges) == "number" and charges > 0) and GREY or RED
					Draw.shape("circle", x, y, size, size, fade(F1, RIM, a))
					Draw.shape("circle", x + 2, y + 2, size - 4, size - 4, fade(F2, disc, a))
					local gs = size * 0.78
					if p then
						local u, v = (CELL[k] % 2) / 2, (CELL[k] // 2) / 2
						BUV[1], BUV[2], BUV[3], BUV[4] = u, v, u + 0.5, v + 0.5
						Draw.image(p, x + (size - gs) / 2, y + (size - gs) / 2, gs, gs, fade(F3, WHITE, a), BUV)
					end
					if k == "drill" and type(charges) == "number" then
						local cs = 14
						local chx, chy = x + size - cs + 3, y + size - cs + 3
						Draw.shape("circle", chx, chy, cs, cs, fade(F1, RIM, a))
						Draw.shape("circle", chx + 1.5, chy + 1.5, cs - 3, cs - 3, fade(F3, WHITE, a))
						fade(F4, RIM, a)
						Draw.text(charges < 0 and "-" or tostring(charges), chx + cs / 2, chy + cs / 2 - 4.5, CHIP)
					end
					x -= (size + gap) * a
				end
			end
		end)
	end)
end

local HACK = { on = false, t = 0.0, done = 0.0, code = "", code_t = 0.0 }
local ACQ = { t = 0.0, len = 3.2, title = "", sub = "",
	m = { t = 0.0, len = 3.0, title = "", sub = "", warn = false, look = nil :: any } }
function ACQ.say(title: string, sub: string?, warn: boolean?): ()
	ACQ.m.title, ACQ.m.sub, ACQ.m.warn, ACQ.m.look = title, sub or "", warn == true, nil
	ACQ.m.fade_in, ACQ.m.fade_out = nil, nil
	ACQ.m.len = 3.0
	ACQ.m.t = ACQ.m.len
end

local function toast(msg: string): ()
	if LOGS then log_(msg) end
	if UI then
		ACQ.say("Bank Heist", (string.gsub(msg, "%*%*", "")))
		ACQ.m.len, ACQ.m.t = 5.0, 5.0
		return
	end
	S.toast = msg
	S.toast_t = 4.0
end
function ACQ.tell(title: string, sub: string?, warn: boolean?, plain: string): ()
	if UI then
		if LOGS then log_(plain) end
		ACQ.say(title, sub, warn)
	else
		toast(plain)
	end
end

-- a notice of ZED_Notice.luau in the mod's own look
Notice.draw = function(text: string, warn: boolean, seconds: number, look: any, fade_in: number?, fade_out: number?): ()
	if UI then
		ACQ.say("", text, warn)
		ACQ.m.len, ACQ.m.t, ACQ.m.look = seconds, seconds, look and { text = look } or nil
		ACQ.m.fade_in, ACQ.m.fade_out = fade_in, fade_out
	else
		S.toast, S.toast_t = text, seconds
	end
end
-- the font of one line: Notice.LOOK, and what the notice itself says
local function face(which: string): any
	local base, own = Notice.LOOK[which], ACQ.m.look and ACQ.m.look[which] or {}
	local function v(k: string, else_: any): any
		if own[k] ~= nil then return own[k] end
		if base[k] ~= nil then return base[k] end
		return else_
	end
	return { font = v("font", "condensed"), size = v("size", 16), color = v("color", { 249, 249, 249, 1 }), caps = v("caps", true), spacing = v("spacing", 1.0) }
end
local function notice(title: string, text: string): ()
	local shown = false
	if UI then
		ACQ.say(title, (string.gsub(text, "%*%*", "")))
		ACQ.m.len, ACQ.m.t = 8.0, 8.0
		shown = true
	end
	if not shown and type(vise.gameui) == "table" then
		local ok, avail = pcall(vise.gameui.available)
		if ok and avail then
			local ok2, id = pcall(vise.gameui.notice, "tip", title, text, nil, 8)
			shown = ok2 and type(id) == "number"
		end
	end
	if not shown then
		S.toast = title .. ": " .. text
		S.toast_t = 8.0
	end
	if LOGS then log_(title .. ": " .. text) end
end

function Hud.card_plain(words: string): () notice(if Hud.CARD.unknown then LOOK.card_nobody else LOOK.card_name, words) end
-- Renzu's message: a bubble like the game's own pops up with his picture, his name and the words, with ZED_Sounds/success.wav. Hud.CARD.t > 0 = it is (or will be) there.
-- Several texts, one after the other in the same bubble: Hud.yasmani({ "first", "second", "third" }). The first one pops up, the others are typed.
local CARD = { t = 0.0, len = 8.0, words = "", unknown = false, after = nil :: string?, wait = 0.0, pages = {} :: any, man = nil :: any, step = 0 }
-- false while the screen is black, fading or changing to the other character (CAMERA::IS_SCREEN_FADED_OUT and so on)
function Hud.visible(): boolean
	for _, name in ipairs({ "CAMERA::IS_SCREEN_FADED_OUT", "CAMERA::IS_SCREEN_FADING_IN", "CAMERA::IS_SCREEN_FADING_OUT", "STREAMING::IS_PLAYER_SWITCH_IN_PROGRESS" }) do
		local ok, yes = pcall(vise.native.call, name, "->b")
		if ok and yes == true then return false end
	end
	return true
end
-- unknown = from "Unknown", with the question mark in place of his picture; after = the words of a message of its own that comes once this one has faded
function Hud.yasmani(words: any, unknown: boolean?, after: string?): ()
	local texts = type(words) == "table" and words or { words }
	local all = table.concat(texts, " ")
	if LOGS then log_("Renzu writes: " .. all) end
	local more = if type(after) == "string" and after ~= "" then after else nil
	CARD.unknown, CARD.after, CARD.wait = unknown == true, nil, 0.0
	if not UI or CARD.step < 0 then Hud.card_plain(if more then all .. " " .. more else all) return end -- the pictures did not load: the plain notice
	CARD.pages, CARD.len, CARD.after, CARD.wait = {}, 0.0, more, LOOK.card_between
	for i, text in ipairs(texts) do
		local _, count = string.gsub(text, "%S+", "")
		local typing = i > 1 and #text / LOOK.card_type_speed or 0.0
		-- alone: at least card_seconds. One of several: time to read it, the first one also pops up in it, the last one also fades in it
		local long = #texts == 1 and math.max(LOOK.card_seconds, 3.0 + 0.4 * count)
			or typing + 1.2 + 0.28 * count + (i == 1 and LOOK.card_pop or 0.0) + (i == #texts and LOOK.card_fade_out or 0.0)
		CARD.pages[i] = { text = text, from = CARD.len, typing = typing }
		CARD.len += long
	end
	CARD.font = nil
	CARD.words, CARD.ready, CARD.t, CARD.heard, CARD.chime = all, false, CARD.len, false, 0.0
	Sound.typing(false)
end
-- the first n bytes of a text, never half a letter
local function typed(text: string, n: number): string
	if n >= #text then return text end
	while n > 0 do
		local next_ = string.byte(text, n + 1) or 0
		if next_ < 0x80 or next_ >= 0xC0 then break end
		n -= 1
	end
	return string.sub(text, 1, n)
end
local FUNDS = { t = 0.0, shown = 0.0, y = 0.0, item = 0.0 } -- item = seconds the game's last "+N" line may still be there
-- The game's own short message line (VISE's "toast", HUD message type 11), for things she gets. paid = with the phone's notification sound: the only
-- phone sounds VISE can play are that one, the ring and the hang-up; BuckMe's own has no known name.
function Hud.paid(): () -- the payment sound alone
	local ok, played = pcall(vise.native.call, "VISE::_PHONE_PLAY_SOUND", "u32->b", 0x175D347A)
	if not ok or played == false or played == 0 then if LOGS then log_("payment sound: not played (" .. tostring(played) .. ")") end end
end
function Hud.item(text: string, paid: boolean?): ()
	local ok, id, why = false, nil, "vise.gameui is missing"
	if type(vise.gameui) == "table" then ok, id, why = pcall(vise.gameui.notice, "toast", "", text, nil, 4) end
	local shown = ok and type(id) == "number"
	if LOGS then log_("item message: " .. text .. (if shown then "" else " - the game did not take it (" .. tostring(if ok then why else id or why) .. ")")) end
	if shown then FUNDS.t, FUNDS.item = 0.0, 6.0 else ACQ.say(text) end
	if paid then Hud.paid() end
end

-- The red line when she cannot pay, with ZED_Sounds/ERROR.wav. Drawn here with the game's font in the place of its "+N" line: its own message line has no proven way to turn red.
function Hud.no_funds(price: string): ()
	if LOGS then log_("not enough funds: " .. price .. " needed") end
	Sound.error()
	if not UI then toast(TEXT.no_funds) return end
	ACQ.m.t = 0
	if FUNDS.t <= 0 then -- pressed again while it stands there: it stays, without blinking
		FUNDS.shown = 0.0
		FUNDS.y = LOOK.funds_y + (if FUNDS.item > 0 then LOOK.funds_row else 0)
	end
	FUNDS.t = LOOK.funds_seconds
end

Hud.CARD = CARD
Hud.LOOK, Hud.TEXT, Hud.UI, Hud.STATUS, Hud.HACK, Hud.ACQ, Hud.toast, Hud.notice = LOOK, TEXT, UI, STATUS, HACK, ACQ, toast, notice

-- MG = the drill mini-game's values (ZED_DLC.luau)
-- THE GLITCH of the code puzzle in the big bank and of the loading rings (security PC, vault drill): what is drawn through this falls into place by itself. The picture opens from a line in the
-- middle, bands of it jump sideways, letters are scrambled, red and blue shadows, bits of noise. All of it gets less until the real picture stands still.
-- q = 0 at the start, 1 at the end, len = how many seconds it takes; backwards for leaving. x0, y0, W, H = the picture. Gives back what is needed of Draw:
-- width, rect, text; number(i, "42") = a number that still runs, over() = the noise, drawn last; shift, amp, open, rnd for pictures (a ring).
-- o (all left out = the big puzzle): band = height of the bands, jump = how far they jump, noise = size of the noise, ghosts = red and blue on every text
function Hud.glitch(Draw: any, q: number, len: number, x0: number, y0: number, W: number, H: number, o: any?): any
	local small = o or {}
	local tick = math.floor(q * len * 20) -- a new pattern 20 times a second
	local function rnd(n: number): number
		local v = math.sin(n * 12.9898 + tick * 78.233) * 43758.5453
		return v - math.floor(v)
	end
	local open = math.clamp(q / 0.22, 0.012, 1)
	open = open * open * (3 - 2 * open)
	local top, low = y0 + H / 2 - H / 2 * open, y0 + H / 2 + H / 2 * open
	local amp = (1 - math.clamp((q - 0.15) / 0.85, 0, 1)) ^ 1.3
	local BAND, JUMP, NOISE = small.band or 40, small.jump or 200, small.noise or 1
	local function shift(y: number): number
		local b = math.floor((y - y0) / BAND)
		return rnd(b) < 0.15 + 0.5 * amp and (rnd(b + 50) - 0.5) * JUMP * amp or 0
	end
	local HEX = "0123456789ABCDEF"
	local D = { width = Draw.width, shift = shift, amp = amp, open = open, rnd = rnd }
	function D.rect(x: number, y: number, w: number, h: number, c: any): ()
		local at = y
		while at < y + h do -- cut where the bands meet
			local to = math.min(y + h, y0 + (math.floor((at - y0) / BAND) + 1) * BAND)
			local a, b = math.max(at, top), math.min(to, low)
			if b > a then Draw.rect(x + shift(at + 0.5), a, w, b - a, c) end
			at = to
		end
	end
	function D.shape(name: string, x: number, y: number, w: number, h: number, c: any): () -- the lamps of the wires
		if y > top and y + h < low then Draw.shape(name, x + shift(y + h / 2), y, w, h, c) end
	end
	-- the numbers of the lanes: EVERY one of them runs, each stops at a moment of its own (some of them stood still, reported by the user)
	function D.number(i: number, real: string): (string, number)
		local stop = 0.55 + 0.4 * ((math.sin(i * 91.7) * 43758.5) % 1)
		if q >= stop then return real, 0.0 end
		return string.format("%02d", math.floor(rnd(i * 3 + 700) * 100) % 100), (rnd(i * 5 + 900) - 0.5) * 14 * math.max(amp, 0.25)
	end
	function D.text(str: string, x: number, y: number, o: any): ()
		if y < top or y + o.size * 0.7 > low then return end
		local out = {}
		for i = 1, #str do
			local ch = string.sub(str, i, i)
			if string.byte(ch) < 128 and ch ~= " " and rnd(i * 7 + x + y * 3) < amp * 0.8 then
				local n = math.floor(rnd(i * 13 + x * 5 + y) * 16) % 16 + 1
				ch = string.sub(HEX, n, n)
			end
			out[i] = ch
		end
		local s, sx = table.concat(out), x + shift(y)
		local off = (small.ghosts and 5 or 9) * amp
		if off > 0.8 and small.ghosts or off > 0.8 and o.size > 27 and (y < y0 + 160 or rnd(x + y) < 0.2) then -- the headline, the code, some of the numbers
			local g = table.clone(o)
			g.color = { 255, 40, 70, 0.65 }
			Draw.text(s, sx - off, y, g)
			g.color = { 40, 220, 255, 0.65 }
			Draw.text(s, sx + off, y, g)
		end
		Draw.text(s, sx, y, o)
	end
	-- noise and the bright line, over the picture
	function D.over(): ()
		for i = 1, math.floor(16 * amp) do
			local y = y0 + rnd(i + 200) * H
			local h = (2 + rnd(i + 300) * 9) * math.max(NOISE, 0.5)
			local w = (20 + rnd(i + 400) * 180) * NOISE
			local x = x0 + rnd(i + 500) * (W - w)
			local c = i % 3 == 0 and { 255, 40, 70, 0.55 } or i % 3 == 1 and { 40, 220, 255, 0.55 } or { 240, 244, 248, 0.35 }
			if y > top and y + h < low then Draw.rect(x, y, w, h, c) end
		end
		if q < 0.3 then
			local a = 1 - q / 0.3
			Draw.rect(x0 - 20 * a, top - 2, W + 40 * a, 3, { 170, 240, 248, a })
			Draw.rect(x0 - 20 * a, low - 1, W + 40 * a, 3, { 170, 240, 248, a })
		end
	end
	return D
end
function Hud.gauges(MG: any): ()
local GAME_HUD_SET = "0xF8BC25F8571FC0C1"
local GAUGE = { set = false, held = false, retry = 0.0, t = 0.0, bound = false }
if UI then
	pcall(function()
		local Draw = UI.draw
		local PINK, PINK_FILL, FILL = { 236, 96, 160, 1 }, { 246, 150, 200, 1 }, { 214, 214, 222, 1 }
		local TRACK, CENTRE = { 118, 110, 118, 0.88 }, { 10, 10, 14, 0.5 }
		local WHITE = { 255, 255, 255, 1 }
		local function at(cx: number, cy: number, r: number, f: number): (number, number)
			local a = f * 2 * math.pi
			return cx + r * math.sin(a), cy - r * math.cos(a)
		end
		local function arc(cx: number, cy: number, r: number, f0: number, f1: number, th: number, c: any, gap: number?)
			if f1 <= f0 then return end
			local step = (th * (gap or 0.6)) / (2 * math.pi * r)
			local n = math.max(1, math.ceil((f1 - f0) / step))
			for k = 0, n do
				local x, y = at(cx, cy, r, f0 + (f1 - f0) * k / n)
				Draw.shape("circle", x - th / 2, y - th / 2, th, th, c)
			end
		end
		local GRING = { fill = nil :: any, zone = nil :: any, drill = nil :: any,
			load_index = 1, attempts = 0, wait = 0.0, steps = 32, t = 0.0 }
		local GRING_ASSETS = { "fill", "zone", "drill" }
		local function ring_ready(dt: number): boolean
			if GRING.fill and GRING.zone and GRING.drill then return true end
			local g = (vise :: any).gameui
			if not (g and g.picture_load) or GRING.load_index > #GRING_ASSETS then
				return GRING.fill ~= nil and GRING.zone ~= nil
			end
			GRING.wait = GRING.wait - dt
			if GRING.wait > 0 then return false end
			-- Decode only one texture per HUD frame. The two ring
			-- atlases previously decoded together and produced a 53 ms hitch.
			local n = GRING_ASSETS[GRING.load_index]
			local file = n == "drill" and "ZED_Images/drill.png" or ("ZED_Images/ring_" .. n .. ".png")
			local ok, key = pcall(g.picture_load, file, "ZED_Bank_ring_" .. n)
			if ok and type(key) == "string" then
				GRING[n] = { key = key, name = "ZED_Bank_ring_" .. n }
				GRING.load_index += 1
				GRING.attempts = 0
				-- One atlas per step (1024x1024 since build .148: a quarter of the memory); short gap keeps the stable look appearing fast
				-- without decoding two atlases in the same frame.
				GRING.wait = 0.15
			else
				GRING.attempts += 1
				GRING.wait = 1.0
				if GRING.attempts >= 5 then
					if LOGS then log_("[ZED_BankHeist] ring texture unavailable after 5 attempts: " .. file) end
					GRING.load_index += 1
					GRING.attempts = 0
				end
			end
			return GRING.fill ~= nil and GRING.zone ~= nil
		end
		-- Shared with the Big One camera-chip loader so the atlases are decoded once.
		SLOW.GRING, SLOW.ring_ready = GRING, ring_ready
		local RQ_C, RQ_UV = { 0, 0, 0, 1 }, { 0, 0, 0, 0 }
		local function rq_cell(pic: any, x: number, y: number, R: number, q: number, anchor: number, n: number, kk: number, a: number, c: any)
			if kk < 1 then return end
			local idx = (q * 2 + anchor) * n + (kk - 1)
			local u1, v1 = ((idx % 16) * 128 + 2) / 2048, ((idx // 16) * 128 + 2) / 2048
			RQ_C[1], RQ_C[2], RQ_C[3], RQ_C[4] = c[1], c[2], c[3], (c[4] or 1) * a
			RQ_UV[1], RQ_UV[2], RQ_UV[3], RQ_UV[4] = u1, v1, u1 + 124 / 2048, v1 + 124 / 2048
			Draw.image(pic, x, y, R, R, RQ_C, RQ_UV)
		end
		local function ring_quarter(pic: any, cx: number, cy: number, R: number, q: number, anchor: number, len: number, c: any)
			local n = GRING.steps
			local f = len * n
			local k = math.floor(f)
			local frac = f - k
			local x = (q == 2 or q == 3) and cx - R or cx
			local y = (q == 0 or q == 3) and cy - R or cy
			rq_cell(pic, x, y, R, q, anchor, n, math.min(k, n), 1, c)
			if frac > 0.01 and k < n then rq_cell(pic, x, y, R, q, anchor, n, k + 1, frac, c) end
		end
		local function ring_fits(f0: number, f1: number): boolean
			for q = 0, 3 do
				local qa = q * 0.25
				if f0 > qa + 1e-6 and f1 < qa + 0.25 - 1e-6 and f0 < qa + 0.25 and f1 > qa then return false end
			end
			return true
		end
		local function ring_arc(pic: any, cx: number, cy: number, R: number, f0: number, f1: number, c: any)
			for q = 0, 3 do
				local qa = q * 0.25
				local s, e = math.max(f0, qa), math.min(f1, qa + 0.25)
				if e - s > 1e-4 then
					ring_quarter(pic, cx, cy, R, q, (s <= qa + 1e-6) and 0 or 1, (e - s) * 4, c)
				end
			end
		end
		local function set_ready(dt: number): boolean
			local g = (vise :: any).gameui
			if GAUGE.set or not (g and g.texture_set) then return GAUGE.set end
			GAUGE.retry = GAUGE.retry - dt
			if GAUGE.retry > 0 then return false end
			local ok, ready = pcall(g.texture_set, GAME_HUD_SET)
			if ok and ready ~= nil then GAUGE.held = true end
			GAUGE.set = ok and ready == true
			if not GAUGE.set then GAUGE.retry = (ok and ready == false) and 0.0 or 1.0 end
			return GAUGE.set
		end
		local GLOW_PIC = { key = GAME_HUD_SET, name = "hud_i8d3" }
		local GLOW_PINK, KEY_RIM, KEY_FACE = { 255, 140, 200, 0.4 }, { 28, 28, 33, 1 }, { 249, 249, 249, 1 }
		local KEY_TEXT = { size = 14 / 0.7, face = "heavy", align = "center", capline = true, color = { 28, 28, 33, 1 } }
		local KEY_SIZE_OK, BTN_WH = false, {} :: { [string]: { number } }
		local function gauge(cx: number, cy: number, val: number, zc: number, inside: boolean, btn_name: string, key: string)
			local D = 104
			local T = D * 5 / 64
			local B = T * 0.8
			if inside and GAUGE.set then
				local gw = D * 1.45
				Draw.image(GLOW_PIC, cx - gw / 2, cy - gw / 2, gw, gw, GLOW_PINK)
			end
			local ri = D / 2 - 2 * B
			Draw.shape("circle", cx - ri, cy - ri, ri * 2, ri * 2, CENTRE)
			local th = T * 0.5
			local half = CFG.mg_zone / 2
			local z0, z1 = math.clamp(zc - half, 0, 1), math.clamp(zc + half, 0, 1)
			local v = math.clamp(val, 0, 1)
			if GRING.fill and GRING.zone and ring_fits(z0, z1) then
				local R = 60 * D / 104
				ring_arc(GRING.fill, cx, cy, R, 0, 1, TRACK)
				ring_arc(GRING.fill, cx, cy, R, 0, v, inside and PINK_FILL or FILL)
				ring_arc(GRING.zone, cx, cy, R, z0, z1, PINK)
			else
				local di = D - 2 * B
				Draw.shape("ring", cx - D / 2, cy - D / 2, D, D, TRACK)
				Draw.shape("ring", cx - di / 2, cy - di / 2, di, di, TRACK)
				arc(cx, cy, D / 2 - B, 0, v, 2 * B, inside and PINK_FILL or FILL, 0.35)
				arc(cx, cy, D / 2 + th / 2 + 1.5, z0, z1, th, PINK, 0.6)
			end
			local use_pad = MG.pad
			if use_pad == nil then use_pad = Input.device() == "pad" end
			if use_pad and btn_name ~= "" then
				local bw, bh = 34, 20
				local wh = BTN_WH[btn_name]
				if wh then
					bw, bh = wh[1], wh[2]
				elseif Draw.button_size then
					local ok, w, h = pcall(Draw.button_size, btn_name, 30)
					if ok and type(w) == "number" and type(h) == "number" then
						bw, bh = w, h
						BTN_WH[btn_name] = { w, h }
					end
				end
				Draw.icon(btn_name, cx - bw / 2, cy - bh / 2, bw, bh, WHITE)
			else
				local k, cap = 30, 14
				Draw.round_rect(cx - k / 2, cy - k / 2, k, k, 5, KEY_RIM)
				Draw.round_rect(cx - k / 2 + 2, cy - k / 2 + 2, k - 4, k - 4, 4, KEY_FACE)
				if not KEY_SIZE_OK and Draw.cap_size then
					local ok, sz = pcall(Draw.cap_size, cap, "heavy")
					if ok and type(sz) == "number" then KEY_TEXT.size, KEY_SIZE_OK = sz, true end
				end
				Draw.text(key, cx, cy - cap / 2, KEY_TEXT)
			end
		end
		UI.hud(function(dt: number)
			dt = dt or 0
			if ACQ.t <= 0 then return end
			if UI.busy and UI.busy() then return end
			ACQ.t = math.max(0, ACQ.t - dt)
			set_ready(dt)
			ring_ready(dt)
			local age = ACQ.len - ACQ.t
			local a_in = math.clamp(age / math.max(0.01, CFG.fade_in_seconds), 0, 1)
			local a_out = math.clamp(ACQ.t / math.max(0.01, CFG.fade_out_seconds), 0, 1)
			local fade = math.min(a_in, a_out)
			local function fa(c: any, m: number?): any return { c[1], c[2], c[3], (c[4] or 1) * fade * (m or 1) } end
			local k = math.clamp(age / 0.4, 0, 1)
			local scale = k < 0.6 and (0.7 + 0.38 * (k / 0.6)) or (1.08 - 0.08 * ((k - 0.6) / 0.4))
			local sweep = math.clamp((age - 0.1) / 0.5, 0, 1)
			sweep = 1 - (1 - sweep) * (1 - sweep)
			local cx, cy = Draw.width() / 2, Draw.height() / 2
			local D = 112 * scale
			local B = D * 5 / 64 * 0.8
			if GAUGE.set then
				local ga = 0.25 + 0.45 * math.clamp(1 - math.abs(age - 0.6) / 0.6, 0, 1)
				local gw = D * 1.7
				Draw.image({ key = GAME_HUD_SET, name = "hud_i8d3" }, cx - gw / 2, cy - gw / 2, gw, gw, fa({ 255, 140, 200, ga }))
			end
			local ri = D / 2 - 2 * B
			Draw.shape("circle", cx - ri, cy - ri, ri * 2, ri * 2, fa({ 10, 10, 14, 0.75 }))
			if GRING.fill then
				local R = 60 * D / 104
				ring_arc(GRING.fill, cx, cy, R, 0, 1, fa(TRACK))
				if sweep > 0 then ring_arc(GRING.fill, cx, cy, R, 0, sweep, fa(PINK_FILL)) end
			else
				Draw.shape("ring", cx - D / 2, cy - D / 2, D, D, fa(PINK_FILL))
			end
			if GRING.drill then
				local ds = D * 0.5
				Draw.image(GRING.drill, cx - ds / 2, cy - ds / 2, ds, ds, fa(WHITE))
			end
			local ty = cy + 112 / 2 + 24
			local cap = 20
			local size = Draw.cap_size and Draw.cap_size(cap, "condensed") or cap / 0.7
			local o = { size = size, face = "condensed", align = "center", capline = true, tracking = 1.4, color = fa(WHITE) }
			local sh = table.clone(o)
			sh.color = fa({ 0, 0, 0, 0.55 })
			Draw.text(ACQ.title, cx + 1.5, ty + 1.5, sh)
			Draw.text(ACQ.title, cx, ty, o)
			local cap2 = 13
			local size2 = Draw.cap_size and Draw.cap_size(cap2, "heavy") or cap2 / 0.7
			local o2 = { size = size2, face = "heavy", align = "center", capline = true, tracking = 1.0, color = fa(PINK) }
			local sh2 = table.clone(o2)
			sh2.color = fa({ 0, 0, 0, 0.55 })
			Draw.text(ACQ.sub, cx + 1.2, ty + cap + 12 + 1.2, sh2)
			Draw.text(ACQ.sub, cx, ty + cap + 12, o2)
		end)
		UI.hud(function(dt: number)
			local M = ACQ.m
			FUNDS.item = math.max(0, FUNDS.item - (dt or 0))
			if (M.t <= 0 and FUNDS.t <= 0) or ACQ.t > 0 then return end
			if UI.busy and UI.busy() then return end
			if FUNDS.t > 0 then
				FUNDS.t, FUNDS.shown = math.max(0, FUNDS.t - (dt or 0)), FUNDS.shown + (dt or 0)
				if M.t <= 0 then
					local a = math.min(math.clamp(FUNDS.shown / 0.12, 0, 1), math.clamp(FUNDS.t / 0.3, 0, 1))
					local c = LOOK.funds_color
					local o = { size = Draw.cap_size and Draw.cap_size(LOOK.funds_size, LOOK.funds_font) or LOOK.funds_size / 0.7,
						face = LOOK.funds_font, align = "right", capline = true, color = { 0, 0, 0, 0.85 * a } }
					local x = Draw.width() - LOOK.funds_from_right
					local w = LOOK.funds_outline
					if w > 0 then -- four black copies around it; more would only use up the 400 sprites a frame
						for _, d in ipairs({ { -w, -w }, { w, -w }, { -w, w }, { w, w } }) do Draw.text(TEXT.no_funds, x + d[1], FUNDS.y + d[2], o) end
					end
					o.color = { c[1], c[2], c[3], (c[4] or 1) * a }
					Draw.text(TEXT.no_funds, x, FUNDS.y, o)
					return
				end
			end
			M.t = math.max(0, M.t - (dt or 0))
			local age = M.len - M.t
			local fade = math.min(math.clamp(age / math.max(0.01, M.fade_in or CFG.fade_in_seconds), 0, 1), math.clamp(M.t / math.max(0.01, M.fade_out or CFG.fade_out_seconds), 0, 1))
			local function fa(c: any): any return { c[1], c[2], c[3], (c[4] or 1) * fade } end
			local cx, ty = Draw.width() / 2, 1080 * 0.76
			local F, G = face("bold"), face("text")
			local cap = F.size
			local title, words = F.caps and string.upper(M.title) or M.title, G.caps and string.upper(M.sub) or M.sub
			local size = Draw.cap_size and Draw.cap_size(cap, F.font) or cap / 0.7
			local o = { size = size, face = F.font, align = "center", capline = true, tracking = F.spacing, color = fa(F.color) }
			local sh = table.clone(o)
			sh.color = fa({ 0, 0, 0, 0.55 })
			if title ~= "" then
				Draw.text(title, cx + 1.5, ty + 1.5, sh)
				Draw.text(title, cx, ty, o)
			end
			local lw = 46
			Draw.rect(cx - lw / 2, ty + cap + 10, lw, 3, fa(M.warn and { 226, 52, 52, 1 } or PINK))
			if M.sub ~= "" then
				local cap2 = G.size
				local size2 = Draw.cap_size and Draw.cap_size(cap2, G.font) or cap2 / 0.7
				local o2 = { size = size2, face = G.font, align = "center", capline = true, tracking = G.spacing, color = fa(G.color) }
				local sh2 = table.clone(o2)
				sh2.color = fa({ 0, 0, 0, 0.55 })
				local lines, line = {}, ""
				for word in string.gmatch(words, "%S+") do
					if line ~= "" and #line + #word + 1 > math.max(16, math.floor(64 * 13 / cap2)) then
						table.insert(lines, line)
						line = word
					else
						line = line == "" and word or (line .. " " .. word)
					end
				end
				table.insert(lines, line)
				for i, l in ipairs(lines) do
					local ly = ty + cap + 26 + (i - 1) * (cap2 + 9)
					Draw.text(l, cx + 1.2, ly + 1.2, sh2)
					Draw.text(l, cx, ly, o2)
				end
			end
		end)
		-- where the parts are in the picture: x, y, width, height; px = for this many pixels of the screen per unit
		local PARTS = {
			{ px = 1, bubble = { 2, 2, 203, 98 }, face = { 209, 2, 33, 33 }, name = { 246, 2, 64, 20 }, key = { 314, 2, 27, 27 }, unknown = { 345, 2, 33, 33 }, nobody = { 382, 2, 95, 20 } },
			{ px = 1.333, bubble = { 2, 104, 271, 131 }, face = { 277, 104, 44, 44 }, name = { 325, 104, 83, 25 }, key = { 412, 104, 36, 36 }, unknown = { 452, 104, 44, 44 }, nobody = { 500, 104, 125, 25 } },
			{ px = 2, bubble = { 2, 239, 406, 197 }, face = { 412, 239, 66, 66 }, name = { 482, 239, 123, 35 }, key = { 609, 239, 54, 54 }, unknown = { 667, 239, 66, 66 }, nobody = { 737, 239, 185, 35 } },
		}
		local function lost(): () -- the plain notice, with the message that was still to come
			local words = CARD.words
			if CARD.after then words ..= " " .. CARD.after end
			CARD.step, CARD.t, CARD.after = -1, 0.0, nil
			Hud.card_plain(words)
		end
		local function card(dt: number): ()
			if CARD.t <= 0 and not CARD.after then Sound.typing(false) return end
			if (UI.busy and UI.busy()) or SLOW.shop_open or not Hud.visible() then Sound.typing(false) return end -- a menu, his list (both together are more than the game draws in a frame), the pause page, a black or loading screen: he waits
			if CARD.t <= 0 then -- the one before has faded
				Sound.typing(false)
				CARD.wait -= dt or 0.0
				if CARD.wait <= 0.0 then Hud.yasmani(CARD.after, CARD.unknown) end
				return
			end
			if not CARD.man then -- read at the first message, in a frame of its own
				local ok, pic = pcall(Draw.picture, LOOK.card_picture)
				if ok and pic then
					CARD.man = pic
				else
					if LOGS then log_("Renzu's message: " .. LOOK.card_picture .. " did not load, plain notice instead") end
					lost()
				end
				return
			end
			local age = CARD.len - CARD.t
			CARD.t = math.max(0, CARD.t - (dt or 0))
			-- the words, broken into lines; the longest one makes the width of the bubble
			local cap = LOOK.card_text_size
			local size = Draw.cap_size and Draw.cap_size(cap, "plain") or cap / 0.7
			if CARD.font == nil then -- a frame of its own as well; false = a letter is missing there or no picture: the game's font
				CARD.font = false
				local ok, pic = false, nil
				if BubbleFont.can(CARD.words) then ok, pic = pcall(Draw.picture, BubbleFont.picture) end
				if ok and pic then CARD.font = pic end
				return
			end
			local own = CARD.font
			local function wide(s: string): number
				if own then return BubbleFont.measure(s, cap, LOOK.card_text_space) end
				return Draw.measure and Draw.measure(s, size, "plain") or #s * size * 0.5
			end
			if not CARD.ready then
				local function broken(text: string, limit: number): any
					local lines, line = {}, ""
					for word in string.gmatch(text, "%S+") do
						local longer = line == "" and word or (line .. " " .. word)
						if line ~= "" and wide(longer) > limit then
							table.insert(lines, line)
							line = word
						else
							line = longer
						end
					end
					table.insert(lines, line)
					return lines
				end
				for _, page in ipairs(CARD.pages) do
					-- as few lines as possible, then as narrow as that allows: no single word left alone in the last line
					local lines = broken(page.text, LOOK.card_text_width)
					local limit = LOOK.card_text_width
					while limit > 80 do
						local tighter = broken(page.text, limit - 10)
						if #tighter > #lines then break end
						lines, limit = tighter, limit - 10
					end
					page.lines, page.wide = lines, 0.0
					for _, line in ipairs(lines) do page.wide = math.max(page.wide, wide(line)) end
				end
				CARD.ready = true
			end
			-- which text it is now, and the one before it
			local gap = LOOK.card_line
			local page, before = CARD.pages[1], nil
			for i, one in ipairs(CARD.pages) do
				if age >= one.from then page, before = one, CARD.pages[i - 1] end
			end
			local since, n = age - page.from, #page.lines
			Sound.typing(page.typing > 0 and since >= LOOK.card_next and since < LOOK.card_next + page.typing, dt)
			local px = (Draw.state and tonumber(Draw.state.screen_h) or 1080) / 1080 -- pixels of the screen per unit
			local P = PARTS[#PARTS]
			for _, one in ipairs(PARTS) do
				if one.px >= px - 0.05 then P = one break end
			end
			local function snap(v: number): number return math.floor(v * px + 0.5) / px end -- on whole pixels: sharp, and no gaps between the pieces of the bubble
			local function part(from: any, at_x: number, at_y: number, to_x: number, to_y: number, c: any, l: number, t: number, r: number, b: number): ()
				if to_x > at_x and to_y > at_y then
					Draw.image(CARD.man, at_x, at_y, to_x - at_x, to_y - at_y, c, { (from[1] + l) / 1024, (from[2] + t) / 512, (from[1] + r) / 1024, (from[2] + b) / 512 })
				end
			end
			local out = math.clamp(CARD.t / LOOK.card_fade_out, 0, 1)
			out = out * out * (3 - 2 * out)
			if not CARD.heard and age >= (CARD.chime or 0.0) then -- refused: asked again for 3 seconds
				CARD.heard = Sound.message() or age > 3.0
				CARD.chime = age + 0.5
			end
			-- it pops out of the tip of its tail with a small swing; at the end it stays as big as it is and fades
			local p = math.clamp(age / LOOK.card_pop, 0, 1)
			local s, swing = p - 1, LOOK.card_pop_bounce
			local grow = 1 + (swing + 1) * s * s * s + swing * s * s
			if grow <= 0.05 then return end
			local wide_now, rows = page.wide, n - 1
			if before then -- from the size of the text before to its own
				local m = math.clamp(since / math.max(0.01, LOOK.card_next), 0, 1)
				m = m * m * (3 - 2 * m)
				wide_now, rows = before.wide + (page.wide - before.wide) * m, #before.lines - 1 + (n - #before.lines) * m
			end
			local w = math.max(LOOK.card_least, wide_now + 2 * LOOK.card_pad)
			local h = LOOK.card_words_base + gap * rows + LOOK.card_under
			local TAIL = 8.2 -- how far the tail sticks out to the left
			local low = 1080 - LOOK.card_bottom
			local left = Draw.width() - LOOK.card_right - w
			local tip = left - TAIL
			local function sx(v: number): number return tip + (v + TAIL) * grow end -- from the left and the upper edge of the bubble to the screen
			local function sy(v: number): number return low - (h - v) * grow end
			local seen = math.min(1, p / 0.25) * out
			local WHITE_ = { 255, 255, 255, seen }
			-- the bubble in nine pieces: the corners and the tail keep their shape, what is between them is as big as the words need
			local B, q = P.bubble, P.px
			local bx = { 0, math.floor(21 * q + 0.5), B[3] - math.floor(14 * q + 0.5), B[3] }
			local by = { 0, math.floor(14 * q + 0.5), B[4] - math.floor(18 * q + 0.5), B[4] }
			local X = { snap(tip), snap(sx(bx[2] / q - TAIL)), snap(sx(w - (B[3] - bx[3]) / q)), snap(sx(w)) }
			local Y = { snap(sy(0)), snap(sy(by[2] / q)), snap(sy(h - (B[4] - by[3]) / q)), snap(low) }
			for row = 1, 3 do
				for col = 1, 3 do part(B, X[col], Y[row], X[col + 1], Y[row + 1], WHITE_, bx[col], by[row], bx[col + 1], by[row + 1]) end
			end
			local function whole(from: any, x: number, y: number, size_: number, c: any): () -- one part as it is in the picture
				x, y = snap(x), snap(y)
				part(from, x, y, x + from[3] / q * size_, y + from[4] / q * size_, c, 0, 0, from[3], from[4])
			end
			whole(if CARD.unknown then P.unknown else P.face, sx(LOOK.card_face_x), sy(LOOK.card_face_y), grow, WHITE_)
			local function shade(c: any, much: number): any return { c[1], c[2], c[3], (c[4] or 1) * much } end
			-- his name: two pixels of air around it in the picture (PARTS), the lower ones belong under the line it stands on
			local name_ = if CARD.unknown then P.nobody else P.name
			whole(name_, sx(LOOK.card_name_x - 2 / q), sy(LOOK.card_name_base - (name_[4] - 2) / q), grow, shade(LOOK.card_name_color, seen))
			if LOOK.card_key then
				whole(P.key, left - LOOK.card_key_gap - P.key[3] / q, low - LOOK.card_key_up - P.key[4] / q, 1, { 255, 255, 255, seen * LOOK.card_key_alpha })
			end
			-- the words come when there is room for them
			local ink = math.clamp((p - 0.55) / 0.45, 0, 1) * out
			if ink > 0 then
				local more = page.typing > 0 and math.floor(math.max(0, since - LOOK.card_next) * LOOK.card_type_speed) or math.huge -- letters typed so far
				for i, line in ipairs(page.lines) do
					if more <= 0 then break end
					local full = #line
					line = typed(line, more)
					more -= full
					local lx, ly = left + LOOK.card_pad, low - h + LOOK.card_words_base - cap + (i - 1) * gap
					if own then
						BubbleFont.draw(Draw, own, line, lx, ly, cap, shade(LOOK.card_text_color, ink), LOOK.card_text_space)
					else
						Draw.text(line, lx, ly, { size = size, face = "plain", capline = true, color = shade(LOOK.card_text_color, ink) })
					end
				end
			end
		end
		UI.hud(function(dt: number)
			local ok, why = pcall(card, dt)
			if ok then return end
			-- never lose his words, whatever goes wrong
			if LOGS then log_("Renzu's message failed: " .. tostring(why)) end
			lost()
		end)
		local STEPS = { "INITIALIZING...", "DEVICE CONNECTED", "DISABLING THE VAULT ALARM" }
		local HEX = "0123456789ABCDEF"
		local SHADOW = { 0, 0, 0, 0.55 }
		local SH_O, SH_C = {} :: any, { 0, 0, 0, 1 }
		local function shadowed(text: string, x: number, y: number, o: any)
			table.clear(SH_O)
			for k2, v2 in o do SH_O[k2] = v2 end
			SH_C[4] = SHADOW[4] * ((o.color and o.color[4]) or 1)
			SH_O.color = SH_C
			Draw.text(text, x + 1.5, y + 1.5, SH_O)
			Draw.text(text, x, y, o)
		end
		-- THE LOADING RINGS of the security PC and the vault drill. They come and go with the glitch of the big bank's code puzzle (wished by the user):
		-- glitch_seconds / glitch_out_seconds in ZED_Settings.luau, 0 = without it.
		local RINGS = { hack = { t = 0.0, q = 0.0 }, drill = { t = 0.0, q = 0.0 } } :: any
		local SMALL = { band = 14, jump = 90, noise = 0.45, ghosts = true }
		-- on = it is wanted. Gives back: drawn or not, how far the glitch is (1 = the still picture), its length
		local function ring_stage(R: any, on: boolean, dt: number): (boolean, number, number)
			local come = math.clamp(tonumber(CFG.glitch_seconds) or 0.9, 0.0, 5.0)
			local go = math.clamp(tonumber(CFG.glitch_out_seconds) or 0.5, 0.0, 3.0)
			if on then
				if not R.on then R.on, R.t, R.out = true, come * (R.out and R.q or 0.0), nil end -- wanted again while it went: from there back
				R.t += dt
				R.q = come > 0 and math.min(1, R.t / come) or 1
				return true, R.q, come
			end
			if R.on then R.on, R.out = false, go * R.q end
			if not R.out then return false, 0, go end
			R.out -= dt
			if R.out <= 0 then R.out, R.q = nil, 0.0 return false, 0, go end
			R.q = go > 0 and R.out / go or 1
			return true, R.q, go
		end
		-- R.p = 0 to 1, R.fin = the tick, R.step = the words under it, R.code = the running signs
		local function ring_draw(R: any, q: number, len: number, dt: number): ()
			R.code_t = (R.code_t or 0.0) - dt
			if R.code_t <= 0 then
				local b = {}
				for k = 1, 20 do
					local r = math.random(1, 16)
					b[k] = string.sub(HEX, r, r) .. ((k % 4 == 0) and " " or "")
				end
				R.code_t, R.code = 0.06, table.concat(b)
			end
			local cx, cy = Draw.width() / 2, Draw.height() / 2
			local D = 104
			local B = D * 5 / 64 * 0.8
			local W, H = 340, 210
			local G = q < 1 and Hud.glitch(Draw, q, len, cx - W / 2, cy - 72, W, H, SMALL) or nil
			local P = G or Draw
			local rx, see = cx, 1.0
			if G then
				rx += G.shift(cy)
				see = G.rnd(31) < G.amp * 0.3 and 0.15 or G.open -- the ring flickers
			end
			local function fa(col: any, m: number?): any return { col[1], col[2], col[3], (col[4] or 1) * see * (m or 1) } end
			if GAUGE.set then
				local gw = D * 1.5
				Draw.image({ key = GAME_HUD_SET, name = "hud_i8d3" }, rx - gw / 2, cy - gw / 2, gw, gw, fa({ 255, 140, 200, R.fin and 0.6 or 0.12 + 0.1 * math.sin(R.p * 40) }))
			end
			local ri = D / 2 - 2 * B
			Draw.shape("circle", rx - ri, cy - ri, ri * 2, ri * 2, fa(CENTRE))
			if GRING.fill then
				local r = 60 * D / 104
				local off = G and 7 * G.amp or 0
				if off > 0.8 then -- red and blue beside it, as at the big bank
					ring_arc(GRING.fill, rx - off, cy, r, 0, 1, fa({ 255, 40, 70, 0.5 }))
					ring_arc(GRING.fill, rx + off, cy, r, 0, 1, fa({ 40, 220, 255, 0.5 }))
				end
				ring_arc(GRING.fill, rx, cy, r, 0, 1, fa(TRACK))
				ring_arc(GRING.fill, rx, cy, r, 0, R.p, fa(PINK_FILL))
			else
				Draw.shape("ring", rx - D / 2, cy - D / 2, D, D, fa(TRACK))
				arc(rx, cy, D / 2 - B, 0, R.p, 2 * B, fa(PINK_FILL), 0.35)
			end
			local function say(str: string, x: number, y: number, o: any): ()
				if G then G.text(str, x, y, o) else shadowed(str, x, y, o) end
			end
			if R.fin then
				Draw.shape("check", rx - 13, cy - 13, 26, 26, fa(WHITE))
			else
				local cap = 16
				local num, jump = string.format("%d", math.floor(R.p * 100)), 0.0
				if G then num, jump = G.number(7, num) end
				say(num .. "%", rx + jump, cy - cap / 2, { size = Draw.cap_size and Draw.cap_size(cap, "heavy") or cap / 0.7, face = "heavy", align = "center", capline = true, color = WHITE })
				local ty = cy + D / 2 + 22
				cap = 17
				say(R.step or "", cx, ty, { size = Draw.cap_size and Draw.cap_size(cap, "condensed") or cap / 0.7, face = "condensed", align = "center", capline = true, tracking = 1.2,
					color = WHITE })
				say(R.code, cx, ty + cap + 12, { size = Draw.cap_size and Draw.cap_size(9, "plain") or 13, align = "center", capline = true, tracking = 1.5, color = { 220, 220, 230, 0.55 } })
			end
			if G then G.over() end
		end
		UI.hud(function(dt: number) -- the security PC
			dt = dt or 0
			local R = RINGS.hack
			if not (HACK.on or HACK.done > 0 or R.on or R.out) or UI.busy and UI.busy() then return end
			if HACK.done > 0 then HACK.done = math.max(0, HACK.done - dt) end
			set_ready(dt)
			ring_ready(dt)
			if HACK.on then
				R.p, R.fin = math.clamp(HACK.t, 0, 1), false
				R.step = STEPS[math.min(3, math.floor(R.p * 3) + 1)]
			elseif HACK.done > 0 then
				R.p, R.fin = 1, true
			end -- broken off: it goes as it was
			local seen, q, len = ring_stage(R, HACK.on or HACK.done > (tonumber(CFG.glitch_out_seconds) or 0.5), dt)
			if seen then ring_draw(R, q, len, dt) end
		end)
		local DG = {
			l = { size = 15, face = "condensed", capline = true, tracking = 1.2, color = WHITE },
			r = { size = 15, face = "condensed", capline = true, tracking = 1.2, align = "right", color = WHITE },
			pct = -1, pct_s = "0%",
			bar = { 60, 58, 66, 0.85 }, jam = { 150, 60, 100, 1 },
			hints = { { "ZED_Bank_stop", TEXT.drill_stop_hint } },
			cool = { 236, 236, 240, 1 }, warm = { 255, 150, 60, 1 }, hot = { 240, 40, 30, 1 },
			mixed = { 0, 0, 0, 1 }, glow = { 0, 0, 0, 1 },
			heat_bg = { 44, 44, 52, 0.75 }, heat_fg = { 240, 110, 60, 1 },
			mix = nil :: any,
		}
		DG.mix = function(a: any, b: any, f: number): any
			local m = DG.mixed
			m[1], m[2], m[3], m[4] = a[1] + (b[1] - a[1]) * f, a[2] + (b[2] - a[2]) * f, a[3] + (b[3] - a[3]) * f, 1
			return m
		end
		UI.hud(function(dt: number) -- the vault drill
			dt = dt or 0
			if (SLOW.hold_t or 0) > 0 then SLOW.hold_t = math.max(0, SLOW.hold_t - dt) end
			local R = RINGS.drill
			local active = (SLOW.hold_t or 0) > 0 and S.mode == "drilling" and not CFG.drill_minigame
			local p = math.clamp(S.progress, 0, 1)
			-- the drill minigame: solved, its gauges are gone at once. The ring comes in their place with the tick and goes with the glitch, as at the others (wished by the user)
			local game = S.mode == "drilling" and CFG.drill_minigame == true
			if game then R.game = p elseif R.game then
				if R.game >= 0.97 then R.on, R.out, R.t, R.q, R.p, R.fin, R.hold = true, nil, 9.0, 1.0, 1.0, true, 0.9 end
				R.game = nil
			end
			if not (active or R.on or R.out) or UI.busy and UI.busy() then return end
			set_ready(dt)
			ring_ready(dt)
			if active or R.on and p >= 1 then
				R.p = p
				if p >= 1 and not R.fin then R.hold = 0.9 end -- the tick stays for a moment
				R.fin = p >= 1
				R.step = SLOW.hold_paused and TEXT.drill_resume or (p < 0.02 and "INITIALIZING DRILL..." or (p < 0.35 and "DEVICE CONNECTED" or
					(p < 0.75 and "BYPASSING VAULT LOCK" or "DISABLING LOCK MECHANISM")))
			end
			R.hold = math.max(0, (R.hold or 0) - dt)
			local seen, q, len = ring_stage(R, active and not R.fin or R.hold > 0, dt)
			if seen then ring_draw(R, q, len, dt) end
		end)
		UI.hud(function(dt: number)
			local on = S.mode == "drilling" and CFG.drill_minigame and CFG.native_gauges
			if not on then
				if GAUGE.held and not (HACK.on or HACK.done > 0 or ACQ.t > 0 or RINGS.hack.q > 0 or RINGS.drill.q > 0) then
					local g = (vise :: any).gameui
					if g and g.texture_set_release then pcall(g.texture_set_release, GAME_HUD_SET) end
					GAUGE.held, GAUGE.set = false, false
				end
				return
			end
			if UI.busy and UI.busy() then return end
			set_ready(dt or 0)
			ring_ready(dt or 0)
			local cx, cy = Draw.width() / 2, 1080 * 0.64
			do
				local bw, by = 300, cy - 104
				local p = math.clamp(S.progress, 0, 1)
				local cap = 15
				local size = Draw.cap_size and Draw.cap_size(cap, "condensed") or cap / 0.7
				local jam = MG.jam > 0
				DG.l.size, DG.l.color, DG.r.size = size, jam and PINK or WHITE, size
				local pct = math.floor(p * 100)
				if pct ~= DG.pct then DG.pct, DG.pct_s = pct, string.format("%d%%", pct) end
				shadowed(jam and "DRILL JAMMED" or "DRILLING", cx - bw / 2, by - cap - 10, DG.l)
				shadowed(DG.pct_s, cx + bw / 2, by - cap - 10, DG.r)
				Draw.rect(cx - bw / 2, by, bw, 5, DG.bar)
				if p > 0 then Draw.rect(cx - bw / 2, by, bw * p, 5, jam and DG.jam or PINK) end
				if not GAUGE.bound or SLOW.rebind then
					GAUGE.bound, SLOW.rebind = true, false
					pcall(UI.input.bind, "ZED_Bank_stop", { CFG.key_stop }, { CFG.pad_stop }, CFG.key_stop, CFG.pad_stop)
				end
				pcall(UI.hints, DG.hints)
			end
			local usep = MG.pad
			if usep == nil then usep = Input.device() == "pad" end
			local gl, gr = SLOW.GLYPH[CFG.pad_ring_left], SLOW.GLYPH[CFG.pad_ring_right]
			gauge(cx - 78, cy, MG.a, MG.za, MG.ina, gl or "", (usep and not gl) and CFG.pad_ring_left or CFG.key_ring_left)
			gauge(cx + 78, cy, MG.b, MG.zb, MG.inb, gr or "", (usep and not gr) and CFG.pad_ring_right or CFG.key_ring_right)
			local heat = math.clamp(MG.heat, 0, 1)
			if GRING.drill then
				GRING.t = GRING.t + (dt or 0)
				local COOL, WARM, HOT = DG.cool, DG.warm, DG.hot
				local col = heat < 0.5 and DG.mix(COOL, WARM, heat / 0.5) or DG.mix(WARM, HOT, (heat - 0.5) / 0.5)
				local glow = 0.0
				if MG.jam > 0 then
					col = HOT
					glow = (math.floor(GRING.t * 4) % 2 == 0) and 0.8 or 0.25
				elseif heat > 0.4 then
					local speed = 2 + heat * 8
					glow = (heat - 0.4) / 0.6 * (0.55 + 0.35 * math.sin(GRING.t * speed))
				end
				local ds, dy = 50, cy + 72
				if glow > 0.02 and GAUGE.set then
					local gw = ds * 1.9
					local gc = DG.glow
					gc[1], gc[2], gc[3], gc[4] = col[1], col[2] * 0.8, col[3] * 0.6, glow
					Draw.image(GLOW_PIC, cx - gw / 2, dy - gw / 2, gw, gw, gc)
				end
				Draw.image(GRING.drill, cx - ds / 2, dy - ds / 2, ds, ds, col)
			else
				local hw, hy = 240, cy + 80
				Draw.rect(cx - hw / 2, hy, hw, 8, DG.heat_bg)
				Draw.rect(cx - hw / 2, hy, hw * heat, 8, MG.jam > 0 and PINK or DG.heat_fg)
			end
		end)
	end)
end
end

-- YAS = Yasmani's state, money(n) = "$1,000" (both ZED_DLC.luau)
-- A countdown with thousandths, 00:00.000, from x to the right: the banks' timer and the breaching charge. o = size, digit, mark (widths), face, color, a, capline
function Hud.clock_width(o: any): number return 7 * o.digit + 2 * o.mark end
function Hud.clock(Draw: any, seconds: number, x: number, y: number, o: any): ()
	local ms, c = math.floor(math.max(0, seconds) * 1000), o.color
	local clock = string.format("%02d:%02d.%03d", ms // 60000, ms // 1000 % 60, ms % 1000)
	-- every character has a fixed cell, so nothing shifts as the digits change
	for i = 1, #clock do
		local ch = string.sub(clock, i, i)
		local w = if ch == ":" or ch == "." then o.mark else o.digit
		Draw.text(ch, x + w / 2 + 2, y + 2, { size = o.size, face = o.face, capline = o.capline, color = { 0, 0, 0, 0.8 * o.a }, align = "center" })
		Draw.text(ch, x + w / 2, y, { size = o.size, face = o.face, capline = o.capline, color = { c[1], c[2], c[3], o.a }, align = "center" })
		x += w
	end
end
function Hud.timer(YAS: any, money: any): ()
if UI then
	-- FADING OUT WHILE SHE LOOKS AT SOMEBODY (right mouse button / LT). Every press plays the whole fade, a short tap as well: out, a moment gone, back in.
	-- It used to run only as long as the button was down, so a tap broke it off half way and it looked like a blink.
	-- Returns how visible the thing is (0-1, soft at both ends) and whether it is away.
	local function look_away(st: any, speed: number, dt: number): (number, boolean)
		local focus = Input.focus()
		if focus and not st.focus then st.since = 0.0 end
		st.focus = focus
		st.since = (st.since or 99.0) + dt
		local away = focus or st.since < 1 / speed + LOOK.fade_away_least
		st.v = math.clamp((st.v or 1.0) + (away and -dt or dt) * speed, 0, 1)
		return st.v * st.v * (3 - 2 * st.v), away
	end
	local clock_away, list_away = {}, {}
	UI.hud(function(dt: number)
		if SLOW.bang_screen then pcall(SLOW.bang_screen, UI.draw) end -- the breaching charge on the vault door: its countdown
		local T = SLOW.heist
		if UI.busy and UI.busy() then clock_away, SLOW.fades.timer = {}, 0 return end
		local shown = SLOW.ease("timer", SLOW.big_clock ~= nil or T.vi ~= nil and (SLOW.timer_near == true or not SLOW.fixed("timer_distance")), dt)
		if shown <= 0 then clock_away = {} return end
		local Draw = UI.draw
		-- fade out while right mouse (or LT) is held, clear of the game's prompts
		local shade = look_away(clock_away, LOOK.timer_fade_speed, dt or 0)
		if shade <= 0 then return end
		local rem = math.max(0, SLOW.big_clock or T.left or 0)
		local col = (LOOK.timer_color_at and rem <= LOOK.timer_color_at) and LOOK.timer_warn_color or LOOK.timer_color
		local blink_a = 1.0
		if LOOK.timer_blink_at and rem <= LOOK.timer_blink_at then
			local spd = LOOK.timer_blink_speed or 6.0
			blink_a = (math.sin(rem * spd * math.pi * 2) >= 0) and 1.0 or 0.15
		end
		local o = { size = LOOK.timer_size, digit = LOOK.timer_digit_width, mark = LOOK.timer_dot_width, face = LOOK.timer_font, color = col, a = shade * blink_a * shown }
		Hud.clock(Draw, rem, Draw.width() - LOOK.timer_from_right - Hud.clock_width(o), LOOK.timer_y, o)
	end)
	-- Yasmani's list: a dark card at the lower right, one bar per offer (key, what, price); holding the key fills the bar
	UI.hud(function(dt: number)
		local open = YAS.list == "packs" and YAS.packs ~= nil
		SLOW.shop_open = open
		if YAS.packs then SLOW.shop_last = YAS.packs end
		local shop_shade, away = 1.0, false
		if open then shop_shade, away = look_away(list_away, LOOK.shop_fade_speed, dt or 0) else shop_shade = SLOW.shop_shade or 1.0 end
		SLOW.shop_shade = shop_shade
		if not open and (SLOW.fades.shop or 0) <= 0 then list_away, SLOW.shop_shade = {}, 1.0 end
		YAS.looks = away -- ZED_Shop.luau: nothing in the list can be bought meanwhile
		local card = SLOW.ease("shop", open, dt)
		local f = card * shop_shade
		local packs = SLOW.shop_last
		if f <= 0 or not packs or (UI.busy and UI.busy()) then return end
		local Draw = UI.draw
		local pad = Input.device() == "pad"
		local function fa(c: any): any return { c[1], c[2], c[3], (c[4] or 1) * f } end
		local white, dim, accent = fa(LOOK.shop_text), fa(LOOK.shop_dim), fa(LOOK.shop_accent)
		local n = math.min(3, #CFG.charge_packs)
		local breach = #packs > n + 1 -- the breaching charge has the place after the drill charges
		local rows = if breach then n + 1 else n
		local w, rh, gap, edge = LOOK.shop_width, LOOK.shop_row_height, 6, 16
		local head, foot = 66, 58
		local h = head + rows * rh + (rows - 1) * gap + foot
		local x = Draw.width() - LOOK.shop_from_right - w + (1 - card) * 24 -- slides in from the right
		local y = 1080 - LOOK.shop_from_bottom - h
		-- cap = height of the capitals; cy = the middle of the line
		local function word(text: string, tx: number, cy: number, cap: number, face: string, color: any, align: string?, tracking: number?)
			local size = Draw.cap_size and Draw.cap_size(cap, face) or cap / 0.7
			Draw.text(text, tx, cy - cap / 2, { size = size, face = face, color = color, align = align or "left", capline = true, tracking = tracking or 0 })
		end
		-- a key cap or the controller's button, left edge at bx; returns its width
		local function button(key: string, icon: string, bx: number, cy: number): number
			if pad then
				local bw, bh = 30, 30
				if Draw.button_size then
					local ok, iw, ih = pcall(Draw.button_size, icon, 30)
					if ok and type(iw) == "number" and type(ih) == "number" then bw, bh = iw, ih end
				end
				Draw.icon(icon, bx, cy - bh / 2, bw, bh, { 255, 255, 255, f })
				return bw
			end
			local cap = 13
			local size = Draw.cap_size and Draw.cap_size(cap, "heavy") or cap / 0.7
			local kw = math.max(30, (Draw.measure and Draw.measure(key, size, "heavy") or #key * 11) + 18)
			Draw.round_rect(bx, cy - 15, kw, 30, 6, fa({ 249, 249, 249, 1 }))
			word(key, bx + kw / 2, cy, cap, "heavy", fa({ 22, 22, 28, 1 }), "center")
			return kw
		end
		Draw.round_rect(x, y, w, h, 12, fa(LOOK.shop_back))
		word(YAS.trunk and TEXT.shop_title_trunk or TEXT.shop_title, x + edge + 2, y + 33, 20, "condensed", white, "left", 1.4)
		word(string.format(TEXT.shop_have, YAS.have or 0), x + w - edge - 2, y + 33, 12, "heavy", dim, "right", 0.8)
		Draw.rect(x + edge, y + 54, w - edge * 2, 2, fa({ 255, 255, 255, 0.12 }))
		Draw.rect(x + edge, y + 54, 46, 2, accent)
		local icons = { "btn_a", "btn_x", "btn_y" }
		for row = 1, rows do
			local ry = y + head + (row - 1) * (rh + gap)
			local cy = ry + rh / 2
			local rx, rw = x + edge, w - edge * 2
			Draw.round_rect(rx, ry, rw, rh, 8, fa(LOOK.shop_row_back))
			local held = packs[row]
			local done = math.clamp(tonumber(held and held.progress) or 0, 0, 1)
			if done > 0 then Draw.round_rect(rx, ry, math.max(16, rw * done), rh, 8, fa({ accent[1], accent[2], accent[3], 0.55 })) end
			button(tostring(row), if row > n then "btn_rb" else icons[row], rx + 11, cy)
			local pk = CFG.charge_packs[row]
			local label = if row > n then TEXT.shop_breach else string.format(TEXT.shop_row, pk[1])
			local price = if row > n then money(tonumber(CFG.breach_price) or 250000) else money(pk[2])
			word(label, rx + 58, cy, 17, "condensed", white, "left", 0.6)
			word(price, rx + rw - 14, cy, 17, "condensed", if done > 0 then white else accent, "right", 0.6)
		end
		local fy = y + h - foot / 2
		local kw = button("BACKSPACE", "btn_b", x + edge, fy)
		word(TEXT.shop_leave, x + edge + kw + 12, fy, 13, "condensed", white, "left", 0.8)
		word(TEXT.shop_hold, x + w - edge - 2, fy, 11, "heavy", dim, "right", 0.8)
		local out = packs[#packs]
		local going = math.clamp(tonumber(out and out.progress) or 0, 0, 1)
		if going > 0 then Draw.rect(x + edge, y + h - 5, (w - edge * 2) * going, 2, white) end
	end)
end
end

-- Police helicopter off-screen blip: restored from the known-good Claude build.
-- Uses the 64-frame sprite atlases; do not rotate the raw arrow PNG or the whole atlas.
-- The native coordinate blip remains separate and map-only.
function Hud.helicopter(): ()
if UI then
	pcall(function()
		local RANGE_FADE_SECONDS = 0.6
		local TURN_FADE_BAND = 0.8
		local EDGE_X, EDGE_Y = 0.42, 0.375
		local SPIN_RPS = 1.5
		local CAM_POS = { "CAMERA::GET_FINAL_RENDERED_CAM_COORD", "->v3" }
		local CAM_ROT = { "CAMERA::GET_FINAL_RENDERED_CAM_ROT", "i32->v3" }
		local CAM_FOV = { "CAMERA::GET_FINAL_RENDERED_CAM_FOV", "->f32" }
		local Draw = UI.draw
		local spin = 0.0
		local uv = { 0, 0, 0, 0 }
		local arrow_uv = { 0, 0, 0, 0 }
		local rotor = nil
		local arrow = nil
		local rotor_attempted, arrow_attempted = false, false
		-- zone_entity_exists is private to the deployment module; the HUD must
			-- validate the vehicle through ZED_BankHeist's own native wrapper instead.
		local function hud_entity_exists(ent: any): boolean
			if ent == nil or type(vise.native.handle_valid) ~= "function" then return false end
			local ok_handle, valid_handle = pcall(vise.native.handle_valid, ent)
			if not ok_handle or not valid_handle then return false end
			local ok_exists, exists = pcall(nat, N.ENTITY_EXISTS, ent)
			return ok_exists and exists == true
		end
		UI.hud(function(dt: number)
			if UI.busy and UI.busy() then return end
			-- Decode large HUD atlases on separate frames. Loading both in the
			-- registration path caused avoidable 50-100 ms Luau startup hitches.
			if not rotor_attempted then
				rotor_attempted = true
				local ok_rotor, rotor_result = pcall(Draw.picture, "ZED_Images/heli_spin.png")
				if ok_rotor then rotor = rotor_result end
				if not rotor then if LOGS then log_("[ZED_BankHeist] Claude HUD atlas unavailable: ZED_Images/heli_spin.png") end end
				return
			end
			if not arrow_attempted then
				arrow_attempted = true
				local ok_arrow, arrow_result = pcall(Draw.picture, "ZED_Images/arrow_spin.png")
				if ok_arrow then arrow = arrow_result end
				if not arrow then if LOGS then log_("[ZED_BankHeist] Claude HUD atlas unavailable: ZED_Images/arrow_spin.png") end end
				return
			end
			local frame_dt = if type(dt) == "number" then math.max(0.0, dt) else 0.0
			spin = (spin + frame_dt * SPIN_RPS) % 1.0
			local heist = SLOW.heist
			for _, records in ipairs({ heist and heist.zones or {}, heist and heist.responses or {} }) do
				for _, Z in pairs(records) do
					local H = Z.helicopter
					local m = H and H.mark
					if not m or not hud_entity_exists(H.vehicle) then continue end
					local hx, hy, hz = nat(N.GET_ENTITY_COORDS, H.vehicle, true)
					local player_ped = nat(N.PLAYER_PED_ID)
					local px, py, pz = nat(N.GET_ENTITY_COORDS, player_ped, true)
					if not (type(hx) == "number" and type(hy) == "number" and type(hz) == "number"
						and type(px) == "number" and type(py) == "number" and type(pz) == "number") then
						H.mark_alpha = 0.0
						continue
					end
					-- Begin fading only at 90% of the 175m range (157.5m);
					-- reach fully transparent at 175m.
					local marker_distance = math.sqrt((hx - px) ^ 2 + (hy - py) ^ 2 + (hz - pz) ^ 2)
					local fade_start, fade_end = 157.5, 175.0
					local range_alpha = 1.0 - math.clamp((marker_distance - fade_start) / (fade_end - fade_start), 0.0, 1.0)
					local target_alpha = math.min(math.clamp(tonumber(m.target_alpha) or 0.0, 0.0, 1.0), range_alpha)
					H.mark_alpha = target_alpha
					if H.mark_alpha <= 0.001 then continue end
					local cx, cy, cz = nat(CAM_POS)
					local pitch, _, yaw = nat(CAM_ROT, 2)
					local fov = nat(CAM_FOV)
					if not (type(hx) == "number" and type(cx) == "number" and type(pitch) == "number"
						and type(yaw) == "number" and type(fov) == "number" and fov > 0) then continue end
					-- Camera-space helicopter position: right, up, forward.
					local dx, dy, dz = hx - cx, hy - cy, hz - cz
					local sp, cp, sy, cyw = math.sin(pitch), math.cos(pitch), math.sin(yaw), math.cos(yaw)
					local right = dx * cyw + dy * sy
					local up = dx * sy * sp - dy * cyw * sp + dz * cp
					local forward = -dx * sy * cp + dy * cyw * cp + dz * sp
					-- Fade the indicator as the helicopter enters the visible screen area.
					local view = 1.0
					if forward > 0.1 then
						local half = math.tan(math.rad(fov) / 2)
						local nx = right / forward / (half * Draw.width() / Draw.height())
						local ny = up / forward / half
						view = math.clamp((math.max(math.abs(nx), math.abs(ny)) - 1.0) / TURN_FADE_BAND, 0.0, 1.0)
					end
					local alpha = H.mark_alpha * view
					if alpha <= 0.01 then continue end
					-- Anything behind the camera is pushed towards the bottom of the screen.
					local angle = math.atan2(-(up + math.min(forward, 0.0)), right)
					local x = Draw.width() * (0.5 + EDGE_X * math.cos(angle))
					local y = Draw.height() * (0.5 + EDGE_Y * math.sin(angle))
					local k = Draw.height() / 1080
					local frame = math.floor(spin * 64) % 64
					if rotor then
						local u, v = ((frame % 8) * 128 + 2) / 1024, ((frame // 8) * 128 + 2) / 1024
						uv[1], uv[2], uv[3], uv[4] = u, v, u + 124 / 1024, v + 124 / 1024
						local size = 23 * k
						Draw.image(rotor, x - size / 2, y - size / 2, size, size, { 255, 255, 255, alpha }, uv)
					end
					if arrow then
						-- The arrow atlas stores 64 pre-rotated frames, clockwise from up.
						local bearing = (angle + math.pi / 2) % (2 * math.pi)
						local frame_arrow = math.floor(bearing / (2 * math.pi) * 64 + 0.5) % 64
						local au, av = ((frame_arrow % 8) * 128 + 2) / 1024, ((frame_arrow // 8) * 128 + 2) / 1024
						arrow_uv[1], arrow_uv[2], arrow_uv[3], arrow_uv[4] = au, av, au + 124 / 1024, av + 124 / 1024
						local size = 19 * k
						local offset = 19 * k
						local ax = x + math.cos(angle) * offset - size / 2
						local ay = y + math.sin(angle) * offset - size / 2
						Draw.image(arrow, ax, ay, size, size, { 255, 255, 255, alpha }, arrow_uv)
					end
					if not rotor and not arrow then
						Draw.text("X", x, y, { size = 18 * k, face = "heavy", align = "center", color = { 255, 255, 255, alpha } })
					end
				end
			end
		end)
	end)
end
end


return Hud
