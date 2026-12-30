-- ============================================================================
-- ZED_Bank NOTICES - every message of the mod stands here, with its look. Change a text here, save the file and reload the script.
--
--   One notice:   name = { bold = "HEADING", text = "The line under it.", seconds = 8 },
--     bold     the heading (big line). Leave it out for a notice without a heading. native: the first word(s) of its only line, bold = "Tip:"
--     text     the line under it. Leave it out for a notice that is only a heading
--     seconds  how long it stays, fading included (3 when left out)
--     fade_in / fade_out   seconds until it is there / until it is gone, 0 = at once (left out: fade_in_seconds, fade_out_seconds in ZED_Settings.luau).
--              Only the mod's own notices: the game fades its own ones itself. (They cannot be called "in" and "out": "in" is a word of the language)
--     native   true = the GAME'S OWN notice (upper left), false or left out = the mod's own (lower middle, over the pink line)
--     warn     true = a red line between the two instead of a pink one (the mod's own notices only)
--     look     only for this notice, on top of Notice.LOOK: look = { bold = { size = 30 }, text = { font = "plain" } } (the mod's own notices only)
--   %s and %d in a text are filled in by the mod (a name, a number): keep them, in the same order. %% shows a % sign.
--
--   The game's own notices always have the game's own font. The fonts below are for the mod's own notices. Notice.NATIVE_BOLD makes "Tip:" bold.
--
--   In another file:   local Notice = require("ZED_Core/ZED_Notice")      Notice.show("recordings_gone")      Notice.show("doors_scanned", 12, 40, 3)
--   Not here: Yasmani's speech and phone messages (yasmani_words in ZED_Settings.luau), prompts (ZED_CustomPrompt.luau), other languages of the big
--   bank (ZED_BigWords.luau: the English line is the key there, so change it in both files).
-- GTA VI + VISE only (no GTA V / FiveM); see AI_MODDING_CONTEXT.md.
-- ============================================================================
local Core = require("ZED_Core/ZED_Core")
local log_ = Core.log
local Notice = {} :: any

-- ===== EDIT HERE: fonts of the mod's own notices =====
-- font: "condensed" (narrow, for headings), "heavy" (thick), "bold", "plain" (thin)     size: height of a capital letter on a 1080 high screen
-- color: red, green, blue 0 to 255, then how solid 0 to 1     caps: true = ALL CAPITALS     spacing: room between the letters
Notice.LOOK = {
	bold = { font = "condensed", size = 22, color = { 249, 249, 249, 1 }, caps = true, spacing = 1.4 },
	text = { font = "heavy", size = 13, color = { 235, 235, 240, 0.92 }, caps = true, spacing = 1.0 },
}

-- ===== EDIT HERE: bold words in the game's own notices =====
-- What the game wants to read before and after bold words. Its codes are not documented: { "", "" } = not bold. To find them: VISE menu, ZED_BankHeist:
-- Debug & Visuals, "Try bold notices"; then put the pair of the number that was bold in here. (Only with debug_esp = true.)
Notice.NATIVE_BOLD = { "", "" }
Notice.NATIVE_BOLD_TRY = { { "~h~", "~s~" }, { "~b~", "~s~" }, { "~bold~", "~s~" }, { "<b>", "</b>" }, { "<strong>", "</strong>" }, { "**", "**" } }

-- ===== EDIT HERE: the notices =====
Notice.LIST = {
	-- Alarm and police
	trouble = { text = "Someone's into trouble.", seconds = 8, native = true }, -- the alarm of the big bank, and the first small bank
	police_called = { bold = "Security:", text = "The police are on their way.", seconds = 5, native = true }, -- cctv_notice in ZED_Settings.luau turns it off
	vault_alarm = { bold = "Alarm has been activated", warn = true, seconds = 3, fade_in = 0.25, fade_out = 0.5 },

	-- Big bank: where she may not be
	restricted = { text = "You are now in a restricted area.", seconds = 5, native = true },
	restricted_witness = { bold = "Tip:", text = "Anyone who sees you in here can report you and set off the alarm.", seconds = 7, native = true },
	seen = { bold = "Tip:", text = "You were seen. Leave before they call it in.", seconds = 8, native = true },
	stop_them = { bold = "Stop them", text = "Stop them before they call it in.", seconds = 8, warn = true, fade_in = 0.25, fade_out = 0.5 },
	stop_them_too = { bold = "Stop them", text = "Someone else noticed too.", seconds = 8, warn = true, fade_in = 0.25, fade_out = 0.5 },

	-- Big bank: cards, doors, puzzles
	blank_needed = { bold = "Tip:", text = "You need a blank keycard for this computer. It is %s.", seconds = 8, native = true },
	security_needed = { bold = "Tip:", text = "You need the security card for the roof and the vault.", seconds = 8, native = true }, -- in the lift
	card_taken = { bold = "%s", text = "%s taken.", seconds = 8, warn = true, fade_in = 0.25, fade_out = 0.5 },
	server_card = { bold = "Server card", text = "The blank card now has server access.", seconds = 8, warn = true, fade_in = 0.25, fade_out = 0.5 },
	door_unlocked = { bold = "Door unlocked", text = "Door unlocked.", seconds = 8, fade_in = 0.25, fade_out = 0.5 },
	alarm_cut = { bold = "Alarm cut", text = "The alarm is cut. The vaults are silent now.", seconds = 8, fade_in = 0.25, fade_out = 0.5 },
	big_recordings_gone = { bold = "Recordings destroyed", text = "Recordings destroyed.", seconds = 8, fade_in = 0.25, fade_out = 0.5 },

	-- Big bank: vault door and getaway
	charge_armed = { bold = "Charge armed", text = "Charge armed. Get away from the door!", seconds = 8, warn = true, fade_in = 0.25, fade_out = 0.5 },
	big_vault_silent = { bold = "Vault open", text = "The vault is open. The alarm stayed silent.", seconds = 8, fade_in = 0.25, fade_out = 0.5 },
	getaway = { bold = "Getaway", text = "The cameras recorded the robbery", seconds = 8, fade_in = 0.25, fade_out = 0.5 },
	clean_getaway = { bold = "Clean getaway", text = "The cameras have nothing on you", seconds = 8, fade_in = 0.25, fade_out = 0.5 },
	profile = { bold = "%s", text = "Criminal profile +%d", seconds = 8, fade_in = 0.25, fade_out = 0.5 },

	-- Small banks: vault, security PC, recordings
	vault_open_alarm = { bold = "Vault", text = "Alarm has been activated", warn = true, seconds = 3, fade_in = 0.25, fade_out = 0.5 },
	vault_open_silent = { bold = "Vault", text = "Make it rain.", seconds = 3, fade_in = 0.25, fade_out = 0.5 },
	security_off = { bold = "Vault", text = "ACCESS STATUS: UNRESTRICTED", seconds = 3, fade_in = 0.25, fade_out = 0.5 },
	hack_stopped = { bold = "Hack interrupted", text = "Stay at the desk", warn = true, seconds = 3, fade_in = 0.25, fade_out = 0.5 },
	recordings_gone = { bold = "Recordings destroyed", text = "Cloud CCTV wiped", seconds = 3, fade_in = 0.25, fade_out = 0.5 },
	no_vault_door = { bold = "No vault door found", text = "In front of the door spot", warn = true, seconds = 3, fade_in = 0.25, fade_out = 0.5 },

	-- Drilling
	drill_jammed = { bold = "Bank Heist", text = "The drill jammed!", seconds = 5, fade_in = 0.25, fade_out = 0.5 },
	drill_stopped = { bold = "Drilling stopped", text = "%s", seconds = 3, fade_in = 0.25, fade_out = 0.5 },

	-- Yasmani's shop
	desk_closer = { bold = "Bank Heist", text = "Get closer to the desk", seconds = 5, fade_in = 0.25, fade_out = 0.5 },
	kit_given = { bold = "Yasmani", text = "Here. The drill stays yours. Charges run out - come back for more.", seconds = 8, fade_in = 0.25, fade_out = 0.5 },
	no_balance = { bold = "Purchase failed", text = "BuckMe balance could not be read.", warn = true, seconds = 3, fade_in = 0.25, fade_out = 0.5 },
	no_cash_read = { bold = "Purchase failed", text = "Could not read your cash", warn = true, seconds = 3, fade_in = 0.25, fade_out = 0.5 },
	purchase_failed = { bold = "Purchase failed", text = "The purchase did not go through.", warn = true, seconds = 3, fade_in = 0.25, fade_out = 0.5 },
	list_failed = { bold = "Yasmani's list did not open", warn = true, seconds = 3, fade_in = 0.25, fade_out = 0.5 },

	-- The mod's menu and keys
	fixes_on = { bold = "ZED_BankHeist", text = "Fixes on", seconds = 8, fade_in = 0.25, fade_out = 0.5 },
	fixes_off = { bold = "ZED_BankHeist", text = "Fixes off", seconds = 8, fade_in = 0.25, fade_out = 0.5 },
	kit_there = { bold = "Bank Heist Mod", text = "You already have the vault kit (%d charges).", seconds = 8, fade_in = 0.25, fade_out = 0.5 },
	kit_missing = { bold = "Bank Heist Mod", text = "You do not have the vault kit.", seconds = 8, fade_in = 0.25, fade_out = 0.5 },
	key_hold = { bold = "Bank Heist Mod", text = "Close the menu, then hold the new key or button for %s for 1 second.", seconds = 8, fade_in = 0.25, fade_out = 0.5 },
	key_kept = { bold = "ZED_BankHeist", text = "No new key for %s: it stays %s / %s.", seconds = 8, fade_in = 0.25, fade_out = 0.5 },
	key_changed = { bold = "ZED_BankHeist", text = "%s is now %s.", seconds = 8, fade_in = 0.25, fade_out = 0.5 },
	positions_saved = { bold = "ZED_BankHeist", text = "Positions and sizes saved.", seconds = 8, fade_in = 0.25, fade_out = 0.5 },
	positions_failed = { bold = "ZED_BankHeist", text = "Could not save.", seconds = 8, fade_in = 0.25, fade_out = 0.5 },
	language = { bold = "Big One language", text = "%s", seconds = 8, fade_in = 0.25, fade_out = 0.5 },
	music_on = { bold = "Big One vault music", text = "Enabled", seconds = 8, fade_in = 0.25, fade_out = 0.5 },
	music_off = { bold = "Big One vault music", text = "Disabled", seconds = 8, fade_in = 0.25, fade_out = 0.5 },
	music_picked = { bold = "Big One vault music", text = "Selected: %s", seconds = 8, fade_in = 0.25, fade_out = 0.5 },

	-- Only for making the mod: door scan and faults
	doors_updated = { bold = "Doors updated", text = "Doors updated: %s", seconds = 8, fade_in = 0.25, fade_out = 0.5 },
	doors_scanned = { bold = "Door scan", text = "Door scan: %d doors within %d m, %d new. The list is in vise.log.", seconds = 8, fade_in = 0.25, fade_out = 0.5 },
	doors_no_scan = { bold = "Door scan", text = "The door scan is not available in this build.", seconds = 8, warn = true, fade_in = 0.25, fade_out = 0.5 },
	dev_charge_game = { bold = "Bank Heist", text = "The game's charge did not load. Pick our own one in F9.", seconds = 5, fade_in = 0.25, fade_out = 0.5 },
	dev_charge_own = { bold = "Bank Heist", text = "The charge model is not loaded. Close the game completely and start it again.", seconds = 5, fade_in = 0.25, fade_out = 0.5 },
	dev_no_stars = { bold = "Bank Heist", text = "The wanted level is locked at 0. Is Never Wanted on in the VISE menu?", seconds = 5, fade_in = 0.25, fade_out = 0.5 },
	dev_not_sitting = { bold = "Bank Heist", text = "%s does not sit yet. Written to vise.log.", seconds = 5, fade_in = 0.25, fade_out = 0.5 },
	dev_no_way = { bold = "Bank Heist", text = "%s can't get to point %d.", seconds = 5, fade_in = 0.25, fade_out = 0.5 },
} :: { [string]: any }

-- ===== EDIT HERE: the short lines at the right ("+1 Drill Charge") =====
Notice.LINES = {
	item_charge = "Drill Charge", -- the game's own message: "+1 Drill Charge", "+8 Drill Charges"
	item_charges = "Drill Charges",
	item_breach = "Breaching Charge",
	drill_added = "Bank drill added.", -- when she has taken the drill
	breach_bought = "Breaching Charge on the counter",
	no_funds = "Not enough funds", -- in red, its font and place: funds_* in Hud.LOOK (ZED_Hud.luau)
}

-- ===== nothing to edit from here on =====
Notice.draw = nil :: any -- function(bold, text, warn, seconds, look, fade_in, fade_out), from ZED_Hud.luau
Notice.translate = nil :: any -- function(text), from ZED_BigAdapter.luau
Notice.now = 0.0 -- seconds, counted up in ZED_BankState.luau
local shown_at = {} :: { [string]: number }
local last = { name = "", id = nil, ends = 0.0 } :: any -- the game's own notice that is on the screen now

local function fill(line: string?, ...: any): string
	if not line or line == "" then return "" end
	if Notice.translate then line = Notice.translate(line) end
	local ok, out = pcall(string.format, line :: string, ...)
	return ok and out or line :: string -- a % too many in an edited text: show it as it is
end
-- the lines of a notice, filled in: heading, text
function Notice.words(name: string, ...: any): (string, string)
	local e = Notice.LIST[name]
	if not e then return "", "" end
	return fill(e.bold, ...), fill(e.text, ...)
end
-- the game's notice has one line only, VISE drops a heading beside a text
local function one_line(bold: string, text: string, code: any): string
	if bold == "" then return text end
	return code[1] .. bold .. code[2] .. (text ~= "" and " " .. text or "")
end
-- the bold test: every code of NATIVE_BOLD_TRY with its number, 6 seconds each, then the game's hint box, which has a heading of its own
local try = nil :: any
function Notice.try_bold(): () try = { n = 0, t = 3.0 } log_("bold test: started") end
function Notice.tick(dt: number): () -- every frame, from ZED_BankState.luau
	Notice.now += dt
	if not try then return end
	try.t -= dt
	if try.t > 0 then return end
	try.n += 1
	try.t = 6.0
	local code = Notice.NATIVE_BOLD_TRY[try.n]
	local ok, id
	if code then
		ok, id = pcall(function() return (vise :: any).gameui.notice("tip", "", one_line("Tip:", "this is number " .. try.n .. ".", code), nil, 5) end)
	else
		local function z(s: string): buffer
			local b = buffer.create(#s + 1)
			buffer.writestring(b, 0, s .. "\0")
			return b
		end
		ok, id = pcall(vise.native.call, "VISE::_SHOW_HINT", "buf,buf,f32,u32,u32,u32,u32->i32", z("Tip"), z("This is number " .. try.n .. ", the hint box."), 5.0, 0, 0, 0, 0)
	end
	log_(string.format("bold test: number %d, %s, shown: %s (%s)", try.n, code and code[1] or "hint box", tostring(ok), tostring(id)))
	if not code then try = nil end
end
function Notice.show(name: string, ...: any): ()
	local e = Notice.LIST[name]
	if not e then log_("notice: there is no notice called " .. tostring(name)) return end
	local bold, text = Notice.words(name, ...)
	log_("notice: " .. bold .. (bold ~= "" and text ~= "" and (string.sub(bold, -1) == ":" and " " or ": ") or "") .. text)
	local seconds = math.clamp(tonumber(e.seconds) or 3.0, 0.5, 60.0)
	if e.native then
		if Notice.now - (shown_at[name] or -99.0) < seconds then return end -- it still stands there: an alarm can have two causes at once
		if last.id and Notice.now < last.ends then -- the new one is the one that counts: it does not wait until the one before is over
			pcall(function() (vise :: any).gameui.cancel(last.id) end)
			shown_at[last.name] = nil
		end
		last.id = nil
		local ok, id, why = pcall(function() return (vise :: any).gameui.notice("tip", "", one_line(bold, text, Notice.NATIVE_BOLD), nil, seconds) end)
		if ok and type(id) == "number" then
			shown_at[name] = Notice.now
			last.name, last.id, last.ends = name, id, Notice.now + seconds
			return
		end
		log_("notice: the game did not take it (" .. tostring(ok and why or id) .. "), the mod's own instead")
	end
	if Notice.draw then Notice.draw(bold, text, e.warn == true, seconds, e.look, tonumber(e.fade_in), tonumber(e.fade_out)) end
end

return Notice
