-- ============================================================================
-- ZED_Bank NOTICES - every message of the mod stands here, with its look. Change a text here, save the file and reload the script.
--
--   One notice:   name = { bold = "HEADING", text = "The line under it.", seconds = 8 },
--     bold     the heading (big line). Leave it out for a notice without a heading
--     text     the line under it. Leave it out for a notice that is only a heading
--     seconds  how long it stays (3 when left out)
--     native   true = the GAME'S OWN notice (upper left), false or left out = the mod's own (lower middle, over the pink line)
--     warn     true = a red line between the two instead of a pink one (the mod's own notices only)
--     look     only for this notice, on top of Notice.LOOK: look = { bold = { size = 30 }, text = { font = "plain" } } (the mod's own notices only)
--   %s and %d in a text are filled in by the mod (a name, a number): keep them, in the same order. %% shows a % sign.
--
--   The game's own notices always have the game's own font: there is no known way to change it. The fonts below are for the mod's own notices.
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

-- ===== EDIT HERE: the notices =====
Notice.LIST = {
	-- Alarm and police
	trouble = { text = "Someone's into trouble.", seconds = 8, native = true }, -- the alarm of the big bank, and the first small bank
	police_called = { bold = "Security", text = "The police are on their way.", seconds = 5, native = true }, -- cctv_notice in ZED_Settings.luau turns it off
	vault_alarm = { bold = "Alarm has been activated", warn = true },

	-- Big bank: where she may not be
	restricted = { text = "You are now in a restricted area.", seconds = 5, native = true },
	restricted_witness = { text = "Anyone who sees you in here can report you and set off the alarm.", seconds = 7, native = true },
	seen = { text = "You were seen. Leave before they call it in.", seconds = 8, native = true },
	stop_them = { bold = "Stop them", text = "Stop them before they call it in.", seconds = 8, warn = true },
	stop_them_too = { bold = "Stop them", text = "Someone else noticed too.", seconds = 8, warn = true },

	-- Big bank: cards, doors, puzzles
	blank_needed = { text = "You need a blank keycard for this computer. It is %s.", seconds = 8, native = true },
	security_needed = { text = "You need the security card for the roof and the vault.", seconds = 8, native = true }, -- in the lift
	card_taken = { bold = "%s", text = "%s taken.", seconds = 8, warn = true },
	server_card = { bold = "Server card", text = "The blank card now has server access.", seconds = 8, warn = true },
	door_unlocked = { bold = "Door unlocked", text = "Door unlocked.", seconds = 8 },
	alarm_cut = { bold = "Alarm cut", text = "The alarm is cut. The vaults are silent now.", seconds = 8 },
	big_recordings_gone = { bold = "Recordings destroyed", text = "Recordings destroyed.", seconds = 8 },

	-- Big bank: vault door and getaway
	charge_armed = { bold = "Charge armed", text = "Charge armed. Get away from the door!", seconds = 8, warn = true },
	big_vault_silent = { bold = "Vault open", text = "The vault is open. The alarm stayed silent.", seconds = 8 },
	getaway = { bold = "Getaway", text = "The cameras recorded the robbery", seconds = 8 },
	clean_getaway = { bold = "Clean getaway", text = "The cameras have nothing on you", seconds = 8 },
	profile = { bold = "%s", text = "Criminal profile +%d", seconds = 8 },

	-- Small banks: vault, security PC, recordings
	vault_open_alarm = { bold = "Vault", text = "Alarm has been activated", warn = true },
	vault_open_silent = { bold = "Vault", text = "Make it rain." },
	security_off = { bold = "Vault", text = "ACCESS STATUS: UNRESTRICTED" },
	hack_stopped = { bold = "Hack interrupted", text = "Stay at the desk", warn = true },
	recordings_gone = { bold = "Recordings destroyed", text = "Cloud CCTV wiped" },
	no_vault_door = { bold = "No vault door found", text = "In front of the door spot", warn = true },

	-- Drilling
	drill_jammed = { bold = "Bank Heist", text = "The drill jammed!", seconds = 5 },
	drill_stopped = { bold = "Drilling stopped", text = "%s" },

	-- Yasmani's shop
	desk_closer = { bold = "Bank Heist", text = "Get closer to the desk", seconds = 5 },
	kit_given = { bold = "Yasmani", text = "Here. The drill stays yours. Charges run out - come back for more.", seconds = 8 },
	no_balance = { bold = "Purchase failed", text = "BuckMe balance could not be read.", warn = true },
	no_cash_read = { bold = "Purchase failed", text = "Could not read your cash", warn = true },
	purchase_failed = { bold = "Purchase failed", text = "The purchase did not go through.", warn = true },
	list_failed = { bold = "Yasmani's list did not open", warn = true },

	-- The mod's menu and keys
	fixes_on = { bold = "ZED_BankHeist", text = "Fixes on", seconds = 8 },
	fixes_off = { bold = "ZED_BankHeist", text = "Fixes off", seconds = 8 },
	kit_there = { bold = "Bank Heist Mod", text = "You already have the vault kit (%d charges).", seconds = 8 },
	kit_missing = { bold = "Bank Heist Mod", text = "You do not have the vault kit.", seconds = 8 },
	key_hold = { bold = "Bank Heist Mod", text = "Close the menu, then hold the new key or button for %s for 1 second.", seconds = 8 },
	key_kept = { bold = "ZED_BankHeist", text = "No new key for %s: it stays %s / %s.", seconds = 8 },
	key_changed = { bold = "ZED_BankHeist", text = "%s is now %s.", seconds = 8 },
	positions_saved = { bold = "ZED_BankHeist", text = "Positions and sizes saved.", seconds = 8 },
	positions_failed = { bold = "ZED_BankHeist", text = "Could not save.", seconds = 8 },
	language = { bold = "Big One language", text = "%s", seconds = 8 },
	music_on = { bold = "Big One vault music", text = "Enabled", seconds = 8 },
	music_off = { bold = "Big One vault music", text = "Disabled", seconds = 8 },
	music_picked = { bold = "Big One vault music", text = "Selected: %s", seconds = 8 },

	-- Only for making the mod: door scan and faults
	doors_updated = { bold = "Doors updated", text = "Doors updated: %s", seconds = 8 },
	doors_scanned = { bold = "Door scan", text = "Door scan: %d doors within %d m, %d new. The list is in vise.log.", seconds = 8 },
	doors_no_scan = { bold = "Door scan", text = "The door scan is not available in this build.", seconds = 8, warn = true },
	dev_charge_game = { bold = "Bank Heist", text = "The game's charge did not load. Pick our own one in F9.", seconds = 5 },
	dev_charge_own = { bold = "Bank Heist", text = "The charge model is not loaded. Close the game completely and start it again.", seconds = 5 },
	dev_no_stars = { bold = "Bank Heist", text = "The wanted level is locked at 0. Is Never Wanted on in the VISE menu?", seconds = 5 },
	dev_not_sitting = { bold = "Bank Heist", text = "%s does not sit yet. Written to vise.log.", seconds = 5 },
	dev_no_way = { bold = "Bank Heist", text = "%s can't get to point %d.", seconds = 5 },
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
Notice.draw = nil :: any -- function(bold, text, warn, seconds, look), from ZED_Hud.luau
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
function Notice.show(name: string, ...: any): ()
	local e = Notice.LIST[name]
	if not e then log_("notice: there is no notice called " .. tostring(name)) return end
	local bold, text = Notice.words(name, ...)
	log_("notice: " .. bold .. (bold ~= "" and text ~= "" and ": " or "") .. text)
	local seconds = math.clamp(tonumber(e.seconds) or 3.0, 0.5, 60.0)
	if e.native then
		if Notice.now - (shown_at[name] or -99.0) < seconds then return end -- it still stands there: an alarm can have two causes at once
		if last.id and Notice.now < last.ends then -- the new one is the one that counts: it does not wait until the one before is over
			pcall(function() (vise :: any).gameui.cancel(last.id) end)
			shown_at[last.name] = nil
		end
		last.id = nil
		local ok, id, why = pcall(function() return (vise :: any).gameui.notice("tip", bold, text, nil, seconds) end)
		if ok and type(id) == "number" then
			shown_at[name] = Notice.now
			last.name, last.id, last.ends = name, id, Notice.now + seconds
			return
		end
		log_("notice: the game did not take it (" .. tostring(ok and why or id) .. "), the mod's own instead")
	end
	if Notice.draw then Notice.draw(bold, text, e.warn == true, seconds, e.look) end
end

return Notice
