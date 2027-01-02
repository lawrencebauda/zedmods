--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]]
-- ============================================================================
-- ZED_Bank PROMPTS - the words of every prompt of the mod stand here. Change a text here, save the file and reload the script.
--
--   %s and %d in a text are filled in by the mod (a card, a key, a number): keep them, in the same order. %% shows a % sign.
--   One prompt:   name = { text = "THE WORDS", faded = false },
--     faded = true    a grey prompt that only tells her something: pressing it does nothing (the same look as the game's own prompts that cannot be used)
--     faded = false   a normal prompt that can be pressed. Setting one of these to true switches off what it does
--     Some normal ones turn grey by themselves for a while: TAKE THE VAULT KIT while she carries two bags.
--   Up to 60 letters. How a prompt looks (faded, sizes, key box): ZED_CustomPrompt.luau. Notices: ZED_Notice.luau.
--
--   Two prompts stand with their door in the door list of ZED_Settings.luau, so every door can have its own words:
--     prompt = "OPEN"   and   locked_prompt = "BANK CARD NEEDED"
--   USE SNAP GUN, BREAK OPEN and the prompts of ordinary doors are the game's own and cannot be changed here.
--
--   In another file:   local Prompts = require("ZED_Core/ZED_Prompts")      Prompts.get("place_charge")      Prompts.get("card_use", Prompts.CARDS.card1)
--                           grey = Prompts.faded("place_charge")   for CustomPrompt.show, and no key does anything then
-- GTA VI + VISE only (no GTA V / FiveM); see AI_MODDING_CONTEXT.md.
-- ============================================================================
local Prompts = {} :: any

-- ===== EDIT HERE: the prompts in the world =====
Prompts.LIST = {
	-- Yasmani's desk
	take_kit = { text = "TAKE THE VAULT KIT", faded = false },
	take_charge = { text = "YASMANI HAS SOMETHING FOR YOU", faded = false },
	take_charge_trunk = { text = "TAKE THE BREACHING CHARGE", faded = false }, -- in Renzu's trunk
	buy_charges = { text = "CHECK OUT THE SHOP", faded = false },

	-- Small banks: security PC and vault
	pc_all = { text = "DISABLE SECURITY", faded = false }, -- pc_wipes_cameras = true in ZED_Settings.luau
	pc_alarm = { text = "DISABLE BANK SECURITY", faded = false }, -- pc_wipes_cameras = false
	drill = { text = "START DRILL", faded = false },
	drill_one = { text = "PLACE BANK DRILL", faded = false }, -- with one charge left
	drill_many = { text = "PLACE BANK DRILL", faded = false },

	-- Big bank: cards and doors (%s = the name of the card, below)
	card_take = { text = "TAKE %s", faded = false },
	card_tap = { text = "TAP %s", faded = false }, -- at a card reader
	card_use = { text = "USE %s", faded = false }, -- at a door without one
	door_breach = { text = "BREAK OPEN", faded = false }, -- D22: the game's own kick (R), which shows no words there; breach_prompt = true in ZED_Settings.luau
	card_needed = { text = "%s REQUIRED", faded = true },

	-- Big bank: alarm box on the roof, security PC, camera rack
	cut_alarm = { text = "CUT THE ALARM", faded = false },
	write_card = { text = "WRITE THE SERVER CARD", faded = false },
	blank_needed = { text = "BLANK CARD NEEDED", faded = true }, -- pressing it does nothing but show the notice blank_needed
	wipe_recordings = { text = "WIPE THE RECORDINGS", faded = false },
	system_locked = { text = "SYSTEM LOCKED", faded = true }, -- after three failed tries

	-- Big bank: vault door
	trunk_open = { text = "OPEN THE TRUNK", faded = false }, -- behind a DQ cruiser, and at Renzu's car
	trunk_shut = { text = "CLOSE THE TRUNK", faded = false }, -- at Renzu's car
	spikes_drop = { text = "DEPLOY SPIKE STRIP", faded = false }, -- at the wheel of a DQ cruiser, at the bottom of the screen; faded by itself until the next one is ready

	place_charge = { text = "PLACE THE CHARGE", faded = false },
	charge_needed = { text = "BREACHING CHARGE REQUIRED", faded = true },
} :: { [string]: any }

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
local function entry(name: string): (string?, boolean)
	local e = Prompts.LIST[name]
	if type(e) == "string" then return e, false end -- the way they were written up to build .179
	if type(e) == "table" and type(e.text) == "string" then return e.text, e.faded == true end
	return nil, false
end
function Prompts.faded(name: string): boolean
	local _, faded = entry(name)
	return faded
end
function Prompts.get(name: string, ...: any): string
	local text = entry(name)
	if not text then return string.upper(name) end
	if select("#", ...) == 0 then return text end
	local ok, line = pcall(string.format, text, ...)
	return ok and line or text -- a %s too many after an edit: the words as they stand
end

return Prompts
