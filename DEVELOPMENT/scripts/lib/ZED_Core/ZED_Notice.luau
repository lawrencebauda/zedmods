--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]]
-- ============================================================================
-- ZED_Bank NOTICES - every message of the mod stands here, with its look. Change a text here, save the file and reload the script.
--
--   All of them are the GAME'S OWN notices (upper left, one line). native = false gives one back the mod's own look (lower middle, over the pink line).
--   One notice:   name = { text = "The words.", seconds = 8, native = true },
--     text     what it says
--     seconds  how long it stays, fading included (3 when left out)
--     native   true = the GAME'S OWN notice (upper left), false or left out = the mod's own (lower middle, under the pink line)
--     Only for the mod's own look:   warn = true   a red line instead of a pink one       look = { size = 30, font = "plain" }   on top of Notice.LOOK.text
--              fade_in / fade_out   seconds until it is there / gone, 0 = at once (left out: fade_in_seconds, fade_out_seconds in ZED_Settings.luau)
--   %s and %d in a text are filled in by the mod (a name, a number): keep them, in the same order. %% shows a % sign.
--
--   The game's own notices always have the game's own font. The fonts below are for the mod's own look (bold = a heading, e.g. a name; text = the words).
--
--   In another file:   local Notice = require("ZED_Core/ZED_Notice")      Notice.show("recordings_gone")      Notice.show_next("name") = after the one on the screen
--                           Notice.show("doors_scanned", 12, 40, 3)
--   Not here: Yasmani's speech and phone messages (yasmani_words in ZED_Settings.luau), prompts (ZED_Prompts.luau), other languages of the big
--   bank (ZED_BigWords.luau: the English line is the key there, so change it in both files).
-- GTA VI + VISE only (no GTA V / FiveM); see AI_MODDING_CONTEXT.md.
-- ============================================================================
local Core = require("ZED_Core/ZED_Core")
local LOGS = Core.LOGS -- ZED_Logs.luau is there
local log_ = Core.log
local Notice = {} :: any

-- ===== EDIT HERE: fonts of the mod's own notices =====
-- font: "condensed" (narrow, for headings), "heavy" (thick), "bold", "plain" (thin)     size: height of a capital letter on a 1080 high screen
-- color: red, green, blue 0 to 255, then how solid 0 to 1     caps: true = ALL CAPITALS     spacing: room between the letters
Notice.LOOK = {
	bold = { font = "condensed", size = 22, color = { 249, 249, 249, 1 }, caps = true, spacing = 1.4 },
	text = { font = "heavy", size = 13, color = { 235, 235, 240, 0.92 }, caps = true, spacing = 1.0 },
}

-- ===== EDIT HERE: the notices =====
Notice.LIST = {
	-- Alarm and police
	trouble = { text = "Someone's into trouble.", seconds = 8, native = true }, -- the alarm of the big bank, and the first small bank
	vault_alarm = { text = "The alarm has been activated.", seconds = 5, native = true },

	-- The very first time she walks into a bank, one after the other, only once. "" = nothing is shown.
	-- Change one of them and they come once more at the next bank, so a new text can be looked at
	bank_enter = { text = "", seconds = 6, native = true },
	bank_enter_2 = { text = "", seconds = 6, native = true },

	-- Mission 1: after the first of the three banks, one after the other
	bank_first = { text = "Robbing banks may trigger unwanted attention.", seconds = 6, native = true },
	bank_first_2 = { text = "Some may try to catch you, some may even help you.", seconds = 6, native = true },

	-- Big bank: where she may not be
	restricted = { text = "You are in a restricted area", seconds = 5, native = true },
	restricted_witness = { text = "Anyone who sees you in here can report you and set off an alarm", seconds = 7, native = true },

	-- Big bank: cards, doors, puzzles
	blank_needed = { text = "You need a blank keycard for this computer", seconds = 8, native = true },
	security_needed = { text = "You need the security card for the roof and the vault", seconds = 8, native = true }, -- in the lift
	card_taken = { text = "%s acquired", seconds = 8, native = true },
	server_card = { text = "The blank card now has server access.", seconds = 8, native = true },
	door_unlocked = { text = "Door unlocked", seconds = 8, native = true },
	big_recordings_gone = { text = "Recordings destroyed", seconds = 8, native = true },

	-- Big bank: vault door and getaway
	charge_armed = { text = "Armed", seconds = 8, native = true },
	big_vault_silent = { text = "The vault is open", seconds = 8, native = true },
	getaway = { text = "The cameras recorded the robbery", seconds = 8, native = true },
	clean_getaway = { text = "The cameras have nothing on you", seconds = 8, native = true },
	profile = { text = "Criminal profile +%d", seconds = 8, native = true },

	-- A newer release is on GitHub (update_notice in ZED_Settings.luau). %s = its number
	update = { text = "ZED MOD %s is out. Get it at github.com/lawrencebauda/zedmods", seconds = 12, native = true },

	settings_broken = { text = "ZED_Settings.luau has a mistake: the mod runs with its own values", seconds = 12, native = true },

	-- Small banks: vault, security PC, recordings
	security_off = { text = "Access status: Unrestricted.", seconds = 5, native = true },
	hack_stopped = { text = "Hack interrupted", seconds = 5, native = true },
	recordings_gone = { text = "Recordings destroyed", seconds = 5, native = true },
	no_vault_door = { text = "No vault door found in front of the door spot.", seconds = 5, native = true },

	-- Drilling
	drill_jammed = { text = "The drill jammed!", seconds = 5, native = true },
	drill_stopped = { text = "Drilling stopped", seconds = 5, native = true },
	drill_stopped_why = { text = "Drilling stopped: %s.", seconds = 5, native = true },

	-- Yasmani's shop
	desk_closer = { text = "Get closer to the desk", seconds = 5, native = true },
	kit_given = { text = "Here. The drill stays yours. Charges run out - come back for more.", seconds = 8, native = true },
	drill_taken = { text = "You can now drill bank vaults", seconds = 8, native = true }, -- as soon as she has the drill
	kit_in_trunk = { text = "The drill is outside: open the trunk of Renzu's black Thrax", seconds = 7, native = true },
	trunk_closer = { text = "Get closer to the trunk", seconds = 5, native = true },
	shop_moved = { text = "Renzu sells the charges now: open the trunk of his black Thrax, outside", seconds = 7, native = true },
	charge_in_trunk = { text = "A breaching charge for you lies outside: open the trunk of Renzu's black Thrax", seconds = 7, native = true },
	no_balance = { text = "Purchase failed. Your BuckMe balance could not be read.", seconds = 5, native = true },
	no_cash_read = { text = "Purchase failed. Your cash could not be read.", seconds = 5, native = true },
	purchase_failed = { text = "The purchase did not go through.", seconds = 5, native = true },
	list_failed = { text = "Yasmani's list did not open.", seconds = 5, native = true },

	-- The mod's menu and keys
	fixes_on = { text = "Bank Heist fixes are ON", seconds = 8, native = true },
	fixes_off = { text = "Bank Heist fixes are OFF.", seconds = 8, native = true },
	kit_there = { text = "You already have the vault kit (%d charges).", seconds = 8, native = true },
	first_done = { text = "First mission completed. The big bank is unlocked.", seconds = 8, native = true },
	first_was_done = { text = "You have completed the first mission already.", seconds = 8, native = true },
	first_no_big = { text = "The big bank is switched off or not ready.", seconds = 8, native = true },
	missions_reset = { text = "Mission progress reset. Renzu will write to you again.", seconds = 8, native = true },
	reset_later = { text = "Not during a robbery, in a red zone or near the big bank.", seconds = 8, native = true },
	inventory_deleted = { text = "Your inventory of this mod is empty now.", seconds = 8, native = true },
	delete_later = { text = "Not while you are drilling or shopping.", seconds = 8, native = true },
	kit_missing = { text = "You do not have the vault kit.", seconds = 8, native = true },
	key_hold = { text = "Close the menu, then hold the new key or button for %s for 1 second.", seconds = 8, native = true },
	key_kept = { text = "No new key for %s: it stays %s / %s.", seconds = 8, native = true },
	key_changed = { text = "%s is now %s.", seconds = 8, native = true },
	positions_saved = { text = "Positions and sizes saved.", seconds = 8, native = true },
	positions_failed = { text = "Positions and sizes could not be saved.", seconds = 8, native = true },
	language = { text = "Big One language: %s", seconds = 8, native = true },
	music_on = { text = "Big One vault music: on", seconds = 8, native = true },
	music_off = { text = "Big One vault music: off", seconds = 8, native = true },
	music_picked = { text = "Big One vault music: %s", seconds = 8, native = true },

	-- Only for making the mod: door scan and faults
	doors_updated = { text = "Doors updated: %s", seconds = 8, native = true },
	dev_charge_game = { text = "The game's charge did not load. Pick our own one in F9.", seconds = 5, native = true },
	dev_charge_own = { text = "The charge model is not loaded. Close the game completely and start it again.", seconds = 5, native = true },
	dev_no_stars = { text = "The wanted level is locked at 0. Is Never Wanted on in the VISE menu?", seconds = 5, native = true },
	dev_not_sitting = { text = "%s does not sit yet. Written to vise.log.", seconds = 5, native = true },
	dev_no_way = { text = "%s can't get to point %d.", seconds = 5, native = true },
} :: { [string]: any }

-- ===== EDIT HERE: the short lines at the right ("+1 Drill Charge") =====
Notice.LINES = {
	item_charge = "Drill Charge", -- the game's own message: "+1 Drill Charge", "+8 Drill Charges"
	item_charges = "Drill Charges",
	breach_added = "+%d Breaching Charge added.", -- when she takes it from his counter; %d = how many
	drill_added = "Bank drill added.", -- when she has taken the drill
	no_funds = "Not enough funds", -- in red, its font and place: funds_* in Hud.LOOK (ZED_Hud.luau)
}

-- ===== nothing to edit from here on =====
Notice.draw = nil :: any -- function(text, warn, seconds, look, fade_in, fade_out), from ZED_Hud.luau
Notice.translate = nil :: any -- function(text), from ZED_BigBank.luau
Notice.now = 0.0 -- seconds, counted up in ZED_BankState.luau
local shown_at = {} :: { [string]: number }
local shown_words = {} :: { [string]: string }
local last = { name = "", id = nil, ends = 0.0 } :: any -- the game's own notice that is on the screen now

local function fill(line: string?, ...: any): string
	if not line or line == "" then return "" end
	if Notice.translate then line = Notice.translate(line) end
	local ok, out = pcall(string.format, line :: string, ...)
	return ok and out or line :: string -- a % too many in an edited text: show it as it is
end
-- the words of a notice, filled in
function Notice.words(name: string, ...: any): string
	local e = Notice.LIST[name]
	return e and fill(e.text, ...) or ""
end
-- the one that comes as soon as the game's notice on the screen now has gone
local later = {} :: { string }
function Notice.show_next(name: string): () later[#later + 1] = name end
-- IS THERE A NEWER ONE? (wished by the owner) plugins/ZED_Update.asi asks GitHub once per start of the game for the name of the newest release ("RELEASE_1.2") and tells it here. Only the numbers in it
-- count. THIS_RELEASE = the release these files belong to: raised as soon as it is published (dev/make_release.py compares it with CHANGELOG.md). Without the plugin, without internet: nothing happens.
local THIS_RELEASE = "1.2"
local CALM = 20.0 -- seconds after the start, and then not in a chase, a story mission or on a black screen
local U = { t = 0.0, ask = CALM - 2.0, tag = nil :: string? }
Notice.asked = false -- true = done until the next start
function Notice.newer(tag: any, mine: string): string? -- "RELEASE_1.3", "1.2" gives "1.3"; not newer: nil
	local other = string.match(tostring(tag), "%d[%d%.]*")
	if not other then return nil end
	other = string.gsub(other, "%.+$", "")
	local a, b = string.split(other, "."), string.split(mine, ".")
	for i = 1, math.max(#a, #b) do
		local x, y = tonumber(a[i]) or 0, tonumber(b[i]) or 0
		if x ~= y then return x > y and other or nil end
	end
	return nil
end
pcall(function() vise.events.on("ZED_Update_said", function(d: any) U.tag = type(d) == "table" and tostring(d.tag or "") or "" end) end)
function Notice.update(dt: number): ()
	local CFG = Core.CFG
	U.t += dt
	if CFG.update_notice == false or U.t > 90.0 and not U.tag then
		Notice.asked = true
		if LOGS then log_("update: " .. (CFG.update_notice == false and "switched off" or "plugins/ZED_Update.asi does not answer")) end
		return
	end
	if U.t < CALM then return end
	U.ask += dt
	if U.ask < 2.0 then return end
	U.ask = 0.0
	if not U.tag then pcall(vise.events.emit, "ZED_Update_ask", {}) return end
	local new = Notice.newer(U.tag, THIS_RELEASE)
	if not new then
		if LOGS then log_(string.format("update: the newest release on GitHub is %s, these files are %s: no notice", U.tag == "" and "not known (no answer)" or U.tag :: string, THIS_RELEASE)) end
		Notice.asked = true
		return
	end
	local ok, calm = pcall(function(): boolean
		local stars = Core.nat(Core.N.GET_WANTED, Core.player())
		return not Core.SLOW.paused and (tonumber(stars) or 0) == 0 and require("ZED_Core/ZED_Hud").visible()
	end)
	if ok and not calm or Notice.now < last.ends + 1.0 then return end
	Notice.asked = true
	pcall(vise.events.emit, "ZED_Update_ask", { shown = 1 })
	if LOGS then log_(string.format("update: release %s is on GitHub, these files are %s", new, THIS_RELEASE)) end
	Notice.show("update", new)
end
function Notice.tick(dt: number): () -- every frame, from ZED_BankState.luau
	Notice.now += dt
	if not Notice.asked then Notice.update(dt) end
	if #later > 0 and Notice.now >= last.ends + 0.3 then Notice.show(table.remove(later, 1) :: string) end
end
-- the same notice once more, also when it still stands there (she asked for it with a button)
function Notice.again(name: string, ...: any): ()
	shown_at[name] = nil
	Notice.show(name, ...)
end
function Notice.show(name: string, ...: any): ()
	local e = Notice.LIST[name]
	if not e then if LOGS then log_("notice: there is no notice called " .. tostring(name)) end return end
	local text = Notice.words(name, ...)
	if LOGS then log_("notice: " .. text) end
	local seconds = math.clamp(tonumber(e.seconds) or 3.0, 0.5, 60.0)
	if e.native then
		if Notice.now - (shown_at[name] or -99.0) < seconds and shown_words[name] == text then return end -- it still stands there: an alarm can have two causes at once
		if last.id and Notice.now < last.ends then -- the new one is the one that counts: it does not wait until the one before is over
			pcall(function() (vise :: any).gameui.cancel(last.id) end)
			shown_at[last.name] = nil
		end
		last.id = nil
		local ok, id, why = pcall(function() return (vise :: any).gameui.notice("tip", "", text, nil, seconds) end)
		if ok and type(id) == "number" then
			shown_at[name], shown_words[name] = Notice.now, text
			last.name, last.id, last.ends = name, id, Notice.now + seconds
			return
		end
		if LOGS then log_("notice: the game did not take it (" .. tostring(ok and why or id) .. "), the mod's own instead") end
	end
	if Notice.draw then Notice.draw(text, e.warn == true, seconds, e.look, tonumber(e.fade_in), tonumber(e.fade_out)) end
end

-- a typo in the settings when the game starts: the release writes no log, so she reads it on the screen, 10 seconds after the start
if Core.settings_broken then
	local left = 10.0
	Core.each_frame(function(dt: number)
		if left <= 0.0 then return end
		left -= dt
		if left <= 0.0 then Notice.show("settings_broken") end
	end)
end
return Notice
