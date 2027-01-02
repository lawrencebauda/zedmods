--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]]
local Prompts = {} :: any

Prompts.LIST = {

	take_kit = { text = "TAKE THE VAULT KIT", faded = false },
	take_charge = { text = "YASMANI HAS SOMETHING FOR YOU", faded = false },
	take_charge_trunk = { text = "TAKE THE BREACHING CHARGE", faded = false },
	buy_charges = { text = "CHECK OUT THE SHOP", faded = false },

	pc_all = { text = "DISABLE SECURITY", faded = false },
	pc_alarm = { text = "DISABLE BANK SECURITY", faded = false },
	drill = { text = "START DRILL", faded = false },
	drill_one = { text = "PLACE BANK DRILL", faded = false },
	drill_many = { text = "PLACE BANK DRILL", faded = false },

	card_take = { text = "TAKE %s", faded = false },
	card_tap = { text = "TAP %s", faded = false },
	card_use = { text = "USE %s", faded = false },
	door_breach = { text = "BREAK OPEN", faded = false },
	card_needed = { text = "%s REQUIRED", faded = true },

	cut_alarm = { text = "CUT THE ALARM", faded = false },
	write_card = { text = "WRITE THE SERVER CARD", faded = false },
	blank_needed = { text = "BLANK CARD NEEDED", faded = true },
	wipe_recordings = { text = "WIPE THE RECORDINGS", faded = false },
	system_locked = { text = "SYSTEM LOCKED", faded = true },

	trunk_open = { text = "OPEN THE TRUNK", faded = false },
	trunk_shut = { text = "CLOSE THE TRUNK", faded = false },
	spikes_drop = { text = "DEPLOY SPIKE STRIP", faded = false },

	place_charge = { text = "PLACE THE CHARGE", faded = false },
	charge_needed = { text = "BREACHING CHARGE REQUIRED", faded = true },
} :: { [string]: any }

Prompts.CARDS = {
	card1 = "SECURITY CARD",
	card2 = "SERVER CARD",
	blank = "BLANK CARD",
	any = "BANK CARD",
	snap = "SNAP GUN",
} :: { [string]: string }

Prompts.KEYS = {

	shop_hold = "HOLD TO BUY",
	shop_leave = "LEAVE",

	drill_resume = "HOLD TO RESUME DRILLING",
	drill_stop_hint = "Stop drilling",

	leave = "LEAVE",
	code_move = "MOVE",
	code_lock = "LOCK IN",
	wire_pick = "WIRE",
	wire_cut = "CUT",
	mirror_pick = "MIRROR",
	mirror_turn = "TURN",

	btn_take_kit = "Take the Vault Kit",
	btn_buy = "Buy Drill Charges",

	hint_drill = "Press %s: drill the vault",
	hint_take = "Press %s: take Yasmani's vault kit (drill + %d charges)",
	hint_buy = "Press %s: buy %d drill charges for $%d  (you have %d)",
	hint_hack_all = "Hold %s: cut the alarm and cameras",
	hint_hack = "Hold %s: cut the alarm",
} :: { [string]: string }

local function entry(name: string): (string?, boolean)
	local e = Prompts.LIST[name]
	if type(e) == "string" then return e, false end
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
	return ok and line or text
end

return Prompts
