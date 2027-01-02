--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]]
-- ============================================================================
-- ZED_Bank MENU - the mod's pages in the VISE menu, changing keys and buttons, moving bank borders, and saving all of that.
--
--   require("ZED_Core/ZED_Menu")                  once; it adds to the shared table Core.SLOW:
--   SLOW.menu_tick(dt)                        every tick: the menu, a key being changed
--   SLOW.save_settings()                      keys, volumes, overlay, story check
--   SLOW.xyz_load()                           moved borders and sizes, after the banks are loaded
--   SLOW.DEF                                  the keys of the settings file, before anything was changed in the menu
-- The pages: ZED_MenuMission / Inventory / Audio / Debug / Controls.luau, each gives function(page).
-- GTA VI + VISE only (no GTA V / FiveM); see AI_MODDING_CONTEXT.md. Bank Heist Mod by SIEMIPIER (https://github.com/SIEMIPIER/Bank-Heist-Mod) is the origin
-- of parts of this code, changed for ZED_BankHeist.
-- ============================================================================
local Core = require("ZED_Core/ZED_Core")
local LOGS = Core.LOGS -- ZED_Logs.luau is there
local Notice = require("ZED_Core/ZED_Notice")
local Input = require("ZED_Core/ZED_Input")
local Hud = require("ZED_Core/ZED_Hud")
local Shop = require("ZED_Core/ZED_Shop")
local CFG, log_ = Core.CFG, Core.log
local SLOW, VAULTS = Core.SLOW, Core.VAULTS
local UI, TEXT, notice = Hud.UI, Hud.TEXT, Hud.notice
local STORY = Shop.STORY

SLOW.vols = { 1.0, 0.75, 0.5, 0.25, 0.1, 0.0 }
SLOW.menu_t = 0.0
SLOW.SLOTS = {
	{ id = "drill", name = "Start drilling" },
	{ id = "ring_left", name = "Left ring" },
	{ id = "ring_right", name = "Right ring" },
	{ id = "stop", name = TEXT.drill_stop_hint },
	{ id = "interact", name = "Interact (Yasmani, alarm, hold-drill)" },
}
SLOW.DEF = {} :: { [string]: string }
for _, sl in SLOW.SLOTS do
	SLOW.DEF["key_" .. sl.id], SLOW.DEF["pad_" .. sl.id] = CFG["key_" .. sl.id], CFG["pad_" .. sl.id]
end
SLOW.KEYS = { "SPACE", "SHIFT", "CTRL", "LALT", "TAB", "CAPSLOCK", "MOUSE3", "MOUSE4", "MOUSE5",
	"NUMPAD0", "NUMPAD1", "NUMPAD2", "NUMPAD3", "NUMPAD4", "NUMPAD5", "NUMPAD6", "NUMPAD7", "NUMPAD8", "NUMPAD9",
	"F1", "F2", "F3", "F4", "F5", "F6", "F7", "F8", "F9", "F10", "F11", "F12" } :: { string }
for c = string.byte("A"), string.byte("Z") do
	local ch = string.char(c)
	if not string.find("WASD", ch, 1, true) then table.insert(SLOW.KEYS, 1, ch) end
end
for d = 0, 9 do table.insert(SLOW.KEYS, tostring(d)) end
SLOW.PADS = { "A", "B", "X", "Y", "LB", "RB", "LT", "RT", "LS", "RS", "DPAD_UP", "DPAD_DOWN", "DPAD_LEFT", "DPAD_RIGHT" }
function SLOW.bind_extra(): ()
	if SLOW.ex_k == CFG.key_interact and SLOW.ex_p == CFG.pad_interact then return end
	SLOW.ex_k, SLOW.ex_p = CFG.key_interact, CFG.pad_interact
	pcall(UI.input.bind, "extra", { CFG.key_interact }, { CFG.pad_interact }, CFG.key_interact, CFG.pad_interact)
end
function SLOW.load_keys(keys: any): ()
	local OLD = { key_ring_left = "Q", key_ring_right = "E", key_stop = "X", key_drill = "F",
		pad_ring_left = "LT", pad_ring_right = "RT", pad_stop = "B", pad_drill = "Y" }
	for k, e in keys do
		if type(k) == "string" and SLOW.DEF[k] ~= nil then
			if type(e) == "table" and type(e.v) == "string" and e.v ~= "" and e.file == SLOW.DEF[k] then
				CFG[k] = e.v
			elseif type(e) == "string" and e ~= "" and e ~= OLD[k] and SLOW.DEF[k] == OLD[k] then
				CFG[k] = e
			end
		end
	end
end
-- the sounds of the code puzzle in the big bank, each with a row of its own in the menu (ZED_MenuAudio.luau). A change in the menu is kept; a new number in
-- ZED_Settings.luau wins over it.
SLOW.VOLUMES = {
	{ id = "hacking_sound_volume", name = "Code minigame music" },
	{ id = "hacking_move_volume", name = "Code minigame movement" },
	{ id = "error_sound_volume", name = "Wrong entry / not enough funds" },
	{ id = "hacking_cancel_volume", name = "Code minigame canceled" },
}
SLOW.VOLUME_FILE = {}
SLOW.LOW_FILE = CFG.low_spec == true -- a change in the menu is kept, a new one in ZED_Settings.luau wins over it
CFG.low_spec = SLOW.LOW_FILE
for _, V in SLOW.VOLUMES do SLOW.VOLUME_FILE[V.id] = math.clamp(tonumber(CFG[V.id]) or 0.5, 0, 1) end
function SLOW.vols_changed(): any
	local out = {}
	for id, file in SLOW.VOLUME_FILE do if CFG[id] ~= file then out[id] = { v = CFG[id], file = file } end end
	return out
end
function SLOW.volume_label(V: any): string
	local v = tonumber(CFG[V.id]) or 0
	return v <= 0 and V.name .. ": off" or string.format("%s: %d%%", V.name, math.floor(v * 100 + 0.5))
end
function SLOW.save_settings(): ()
	local keys = {}
	for k, def in SLOW.DEF do
		if CFG[k] ~= def then keys[k] = { v = CFG[k], file = def } end
	end
	pcall(vise.storage.set, "settings", { story_done = STORY.done, drill_volume = CFG.drill_sound_volume, hack_volume = CFG.hack_sound_volume, keys = keys, volumes = SLOW.vols_changed(), low_spec = CFG.low_spec ~= SLOW.LOW_FILE and { v = CFG.low_spec, file = SLOW.LOW_FILE } or nil,
		debug_overlay = Core.ESP ~= nil and Core.ESP.borders == true })
end
function SLOW.vol_label(): string
	local v = CFG.drill_sound_volume
	return v <= 0 and "Drill sound: off" or string.format("Drill sound: %d%%", math.floor(v * 100 + 0.5))
end
function SLOW.hack_vol_label(): string
	local v = CFG.hack_sound_volume
	return v <= 0 and "Hack sound: off" or string.format("Hack sound: %d%%", math.floor(v * 100 + 0.5))
end
function SLOW.key_label(sl: any): string
	if SLOW.cap and SLOW.cap.slot == sl then return sl.name .. ": hold the new key or button..." end
	return string.format("%s: %s  /  %s", sl.name, tostring(CFG["key_" .. sl.id]), SLOW.pad_label(tostring(CFG["pad_" .. sl.id])))
end
function SLOW.relabel(): ()
	local page = SLOW.page
	if not page then return end
	for _, sl in SLOW.SLOTS do page:set_label("key_" .. sl.id, SLOW.key_label(sl)) end
end
do
	local okd, saved = pcall(vise.storage.get, "settings")
	if okd and type(saved) == "table" then
		if saved.story_done == true then STORY.done = true end
		if type(saved.drill_volume) == "number" then CFG.drill_sound_volume = math.clamp(saved.drill_volume, 0, 1) end
		if type(saved.hack_volume) == "number" then CFG.hack_sound_volume = math.clamp(saved.hack_volume, 0, 1) end
		for id, e in type(saved.volumes) == "table" and saved.volumes or {} do
			if type(e) == "table" and SLOW.VOLUME_FILE[id] ~= nil and e.file == SLOW.VOLUME_FILE[id] and type(e.v) == "number" then CFG[id] = math.clamp(e.v, 0, 1) end
		end
		if type(saved.low_spec) == "table" and saved.low_spec.file == SLOW.LOW_FILE and type(saved.low_spec.v) == "boolean" then CFG.low_spec = saved.low_spec.v end
		if type(saved.keys) == "table" then SLOW.load_keys(saved.keys) end
		SLOW.bind_extra()
		SLOW.rebind = true
	end
	local okm, MB = pcall(require, "menu_bridge")
	if okm and type(MB) == "table" and type((vise :: any).menu) == "table" then
		local okb, err = pcall(function()
			local bridge = MB.new()
			local page = bridge:add_menu("bank_heist_mod", "ZED MOD - BANK HEIST Enhanced", "ZED MOD - BANK HEIST Enhanced settings are separated by category.")
			SLOW.bridge, SLOW.page = bridge, page

			-- Category implementations are separate files to keep this entrypoint below VISE's source limit.
			local mission = bridge:add_menu("ZED_Bank_cat_mission", "ZED MOD - BANK HEIST: Mission", "Story progression and mission access.")
			local inventory = bridge:add_menu("ZED_Bank_cat_inventory", "ZED MOD - BANK HEIST: Inventory", "Vault equipment and supplies.")
			local audio = bridge:add_menu("ZED_Bank_cat_audio", "ZED MOD - BANK HEIST: Audio", "Sound volume controls.")
			local controls = bridge:add_menu("ZED_Bank_cat_controls", "ZED MOD - BANK HEIST: Controls", "Keyboard and controller bindings.")

			local MissionMenu = require("ZED_Core/ZED_MenuMission")
			local InventoryMenu = require("ZED_Core/ZED_MenuInventory")
			local AudioMenu = require("ZED_Core/ZED_MenuAudio")
			local ControlsMenu = require("ZED_Core/ZED_MenuControls")
			MissionMenu(mission)
			InventoryMenu(inventory)
			AudioMenu(audio)
			ControlsMenu(controls)

			if Core.ESP then Core.ESP.menu(bridge) end -- the debug page and the position editor
			bridge:sync(true)
		end)
		if not okb then
			SLOW.bridge, SLOW.page = nil, nil
			if LOGS then log_("settings menu not available: " .. tostring(err)) end
		end
	end
end
function SLOW.capture_tick(dt: number): ()
	local c = SLOW.cap
	if not c then return end
	c.t -= dt
	if c.t <= 0 then
		SLOW.cap = nil
		SLOW.relabel()
		Notice.show("key_kept", c.slot.name, tostring(CFG["key_" .. c.slot.id]), tostring(CFG["pad_" .. c.slot.id]))
		return
	end
	local found, pad = nil :: string?, false
	for _, k in SLOW.KEYS do
		if Input.key_name(k) then
			found = k
			break
		end
	end
	if not found and Input.pad_on() then
		for _, b in SLOW.PADS do
			if SLOW.pad_val(b) > 0.5 then
				found, pad = b, true
				break
			end
		end
	end
	if found and found == c.cand and pad == c.pad then
		c.hold += dt
	else
		c.cand, c.pad, c.hold = found, pad, 0.0
	end
	if found and c.hold >= 1.0 then
		CFG[(pad and "pad_" or "key_") .. c.slot.id] = found
		SLOW.cap, SLOW.rebind = nil, true
		SLOW.relabel()
		SLOW.save_settings()
		if LOGS then log_("settings: " .. c.slot.name .. " = " .. found) end
		Notice.show("key_changed", c.slot.name, found)
	end
end
function SLOW.menu_tick(dt: number): ()
	local b = SLOW.bridge
	if not b then return end
	SLOW.capture_tick(dt)
	SLOW.bind_extra()
	SLOW.menu_t += dt
	if SLOW.menu_t < 1.0 then return end
	SLOW.menu_t = 0.0
	pcall(function()
		b:poll()
		if SLOW.page then SLOW.page:set_toggle("story_done", STORY.done) end
		b:sync()
	end)
end
function SLOW.pad_log(): ()
	local inp = vise.input :: any
	local okc, c = pcall(inp.pad_connected)
	local function q(f: any): string
		if type(f) ~= "function" then return "?" end
		local ok, v = pcall(f)
		return ok and tostring(v) or "?"
	end
	SLOW.pad_seen = okc and c == true
	if LOGS then log_(string.format("controller: connected=%s backend=%s type=%s name=%s", tostring(okc and c), q(inp.pad_backend),
		q(inp.pad_type), q(inp.pad_name))) end
end
pcall(SLOW.pad_log)

return SLOW
