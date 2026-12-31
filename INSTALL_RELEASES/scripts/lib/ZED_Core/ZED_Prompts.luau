-- ============================================================================
-- ZED_Bank PROMPTS - the words of every prompt of the mod stand here. Change a text here, save the file and reload the script.
--
--   %s and %d in a text are filled in by the mod (a card, a key, a number): keep them, in the same order. %% shows a % sign.
--   Up to 60 letters. How a prompt looks (faded, sizes, key box): ZED_CustomPrompt.luau. Notices: ZED_Notice.luau.
--
--   Two prompts stand with their door in the door list of ZED_Settings.luau, so every door can have its own words:
--     prompt = "OPEN"   and   locked_prompt = "BANK CARD NEEDED"
--   USE SNAP GUN, BREAK OPEN and the prompts of ordinary doors are the game's own and cannot be changed here.
--
--   In another file:   local Prompts = require("ZED_Core/ZED_Prompts")      Prompts.get("place_charge")      Prompts.get("card_use", Prompts.CARDS.card1)
-- GTA VI + VISE only (no GTA V / FiveM); see AI_MODDING_CONTEXT.md.
-- ============================================================================
local Prompts = {} :: any

-- ===== EDIT HERE: the prompts in the world =====
Prompts.LIST = {
	-- Yasmani's desk
	take_kit = "TAKE THE VAULT KIT",
	take_charge = "TAKE BREACHING CHARGE",
	buy_charges = "BUY DRILL CHARGES",

	-- Small banks: security PC and vault
	pc_all = "DISABLE ALARM AND CAMERAS", -- pc_wipes_cameras = true in ZED_Settings.luau
	pc_alarm = "DISABLE THE VAULT ALARM", -- pc_wipes_cameras = false
	drill = "START DRILL",
	drill_one = "START DRILL (%d CHARGE)", -- with one charge left
	drill_many = "START DRILL (%d CHARGES)",

	-- Big bank: cards and doors (%s = the name of the card, below)
	card_take = "TAKE %s",
	card_tap = "TAP %s", -- at a card reader
	card_use = "USE %s", -- at a door without one
	card_needed = "%s NEEDED", -- faded

	-- Big bank: alarm box on the roof, security PC, camera rack
	cut_alarm = "CUT THE ALARM",
	write_card = "WRITE THE SERVER CARD",
	blank_needed = "BLANK CARD NEEDED", -- faded; pressing it shows the notice blank_needed
	wipe_recordings = "WIPE THE RECORDINGS",
	system_locked = "SYSTEM LOCKED", -- faded, after three failed tries

	-- Big bank: vault door
	place_charge = "PLACE THE CHARGE",
	charge_needed = "BREACHING CHARGE NEEDED",
} :: { [string]: string }

-- ===== EDIT HERE: the names of the cards =====
Prompts.CARDS = {
	card1 = "SECURITY CARD",
	card2 = "SERVER CARD",
	blank = "BLANK CARD",
	any = "BANK CARD", -- a door that opens with either of the first two
	snap = "SNAP GUN",
} :: { [string]: string }

-- ===== EDIT HERE: what a key does, next to its picture =====
Prompts.KEYS = {
	-- Yasmani's list
	shop_hold = "HOLD TO BUY",
	shop_leave = "LEAVE",
	-- Drilling
	drill_resume = "HOLD TO RESUME DRILLING",
	drill_stop_hint = "Stop drilling",
	-- The three puzzles
	leave = "LEAVE",
	code_move = "MOVE",
	code_lock = "LOCK IN",
	wire_pick = "WIRE",
	wire_cut = "CUT",
	mirror_pick = "MIRROR",
	mirror_turn = "TURN",
	-- The game's hold buttons, only when there is no prompt at the desk
	btn_take_kit = "Take the Vault Kit",
	btn_buy = "Buy Drill Charges",
	-- Lines at the bottom, only when VISE cannot show the prompt itself (%s = the key or button)
	hint_drill = "Press %s: drill the vault",
	hint_take = "Press %s: take Yasmani's vault kit (drill + %d charges)",
	hint_buy = "Press %s: buy %d drill charges for $%d  (you have %d)",
	hint_hack_all = "Hold %s: cut the alarm and cameras",
	hint_hack = "Hold %s: cut the alarm",
} :: { [string]: string }

-- ===== nothing to edit from here on =====
function Prompts.get(name: string, ...: any): string
	local text = Prompts.LIST[name]
	if type(text) ~= "string" then return string.upper(name) end
	if select("#", ...) == 0 then return text end
	local ok, line = pcall(string.format, text, ...)
	return ok and line or text -- a %s too many after an edit: the words as they stand
end

return Prompts
