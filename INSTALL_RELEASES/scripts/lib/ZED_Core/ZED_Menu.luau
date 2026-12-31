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
local ESP = require("ZED_Core/ZED_ESP")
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
	pcall(vise.storage.set, "settings", { story_done = STORY.done, drill_volume = CFG.drill_sound_volume, hack_volume = CFG.hack_sound_volume, keys = keys, volumes = SLOW.vols_changed(),
		debug_overlay = ESP.borders == true })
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
SLOW.PAGES = {
	{ id = "door", name = "Vault door (location)", loc = true },
	{ id = "pc", name = "Security PC (location)", loc = true },
	{ id = "server", name = "Server rack (location)", loc = true },
	{ id = "box", name = "Green vault box", sizes = { { "protect_width", "Width", 0.25, 1, 20 }, { "protect_depth", "Depth", 0.25, 1, 20 } } },
	{ id = "door", name = "Yellow drill start ring", sizes = { { "door_radius", "Radius", 0.25, 0.5, 5 } } },
	{ id = "cancel", name = "Orange drill cancel ring", sizes = { { "cancel_radius", "Radius", 0.25, 0.5, 8 } } },
	{ id = "pc", name = "Cyan security PC ring", sizes = { { "pc_radius", "Radius", 0.2, 0.4, 5 } } },
	{ id = "leave", name = "Purple witness ring", sizes = { { "leave_radius", "Radius", 10, 50, 300 } } },
}
SLOW.bank, SLOW.refresh, SLOW.size_def = 1, {}, {}
for _, pg in SLOW.PAGES do
	for _, sz in pg.sizes or {} do SLOW.size_def[sz[1]] = CFG[sz[1]] end
end
function SLOW.redraw(): ()
	for _, f in SLOW.refresh do f() end
end
-- locations move the vault's own point; boundaries only move their offset
function SLOW.move(pg: any, axis: string, d: number): ()
	local v = VAULTS[SLOW.bank]
	if not v then return end
	if pg.loc then
		local t = v[pg.id]
		if not t then return end
		t[axis] += d
		if t.hit then t.hit[axis] += d end
		v.moved = v.moved or {}
		v.moved[pg.id] = v.moved[pg.id] or { x = 0, y = 0, z = 0 }
		v.moved[pg.id][axis] += d
	else
		v.off = v.off or {}
		v.off[pg.id] = v.off[pg.id] or { x = 0, y = 0, z = 0 }
		v.off[pg.id][axis] += d
	end
	SLOW.redraw()
end
function SLOW.value(pg: any, axis: string): string
	local v = VAULTS[SLOW.bank]
	if not v or (pg.id == "pc" and not v.pc) or (pg.loc and not v[pg.id]) then return "-" end
	local t = pg.loc and v[pg.id] or SLOW.spot(v, pg.id)
	return string.format("%.2f", t[axis])
end
function SLOW.xyz_save(): ()
	local out = { sizes = {}, banks = {} }
	for k, def in SLOW.size_def do out.sizes[k] = { v = CFG[k], file = def } end
	for i, v in ipairs(VAULTS) do
		if v.off or v.moved then
			out.banks[tostring(i)] = { off = v.off, moved = v.moved }
			for kind, set in { offset = v.off, moved = v.moved } do
				for name, o in set or {} do
					if CFG.logging ~= false then vise.log(string.format("[ZED_BankHeist] xyz: bank %d %s %s = %.2f, %.2f, %.2f", i, name, kind, o.x, o.y, o.z)) end
				end
			end
		end
	end
	for k in SLOW.size_def do if CFG.logging ~= false then vise.log(string.format("[ZED_BankHeist] size: %s = %.2f", k, CFG[k])) end end
	local ok = pcall(vise.storage.set, "xyz", out)
	Notice.show(ok and "positions_saved" or "positions_failed")
end
-- back to the file's values for the selected bank and this page
function SLOW.xyz_reset(pg: any): ()
	local v = VAULTS[SLOW.bank]
	if not v then return end
	if pg.loc then
		local m = v.moved and v.moved[pg.id]
		if m then
			for _, axis in { "x", "y", "z" } do SLOW.move(pg, axis, -m[axis]) end
			v.moved[pg.id] = nil
		end
	elseif v.off then
		v.off[pg.id] = nil
	end
	for _, sz in pg.sizes or {} do CFG[sz[1]] = SLOW.size_def[sz[1]] end
	SLOW.redraw()
end
function SLOW.xyz_load(): ()
	local ok, saved = pcall(vise.storage.get, "xyz")
	if ok and type(saved) == "table" then
		for k, e in saved.sizes or {} do
			if SLOW.size_def[k] and math.abs(e.file - SLOW.size_def[k]) < 0.001 then CFG[k] = e.v end
		end
		for i, b in saved.banks or {} do
			local v = VAULTS[tonumber(i) :: number]
			if v then
				v.off = b.off
				v.moved = b.moved
				for name, m in b.moved or {} do
					local t = v[name]
					if t then
						for _, axis in { "x", "y", "z" } do
							t[axis] += m[axis]
							if t.hit then t.hit[axis] += m[axis] end
						end
					end
				end
			end
		end
	end
	SLOW.redraw()
end
function SLOW.xyz_menu(bridge: any): ()
	for n, pg in SLOW.PAGES do
		local page = bridge:add_menu("ZED_Bank_xyz_" .. n, "ZED_BankHeist: " .. pg.name, "X = east, Y = north, Z = up (metres)")
		local function bank_label(): string return "Bank " .. SLOW.bank .. " of " .. #VAULTS .. " (select to change)" end
		page:add_action("bank", bank_label(), "Which bank's values you are editing.", function()
			SLOW.bank = SLOW.bank % math.max(1, #VAULTS) + 1
			SLOW.redraw()
		end)
		table.insert(SLOW.refresh, function() page:set_label("bank", bank_label()) end)
		local function row(id: string, label: () -> string, run: () -> ())
			page:add_action(id, label(), "Applies at once. Press Save to keep it.", run)
			table.insert(SLOW.refresh, function() page:set_label(id, label()) end)
		end
		for _, axis in { "x", "y", "z" } do
			for _, d in { 0.1, -0.1 } do
				row(axis .. (d > 0 and "_up" or "_down"),
					function() return string.format("%s %s 0.1   (now %s)", string.upper(axis), d > 0 and "+" or "-", SLOW.value(pg, axis)) end,
					function() SLOW.move(pg, axis, d) end)
			end
		end
		for _, sz in pg.sizes or {} do
			local key, name, step, lo, hi = sz[1], sz[2], sz[3], sz[4], sz[5]
			for _, dir in { 1, -1 } do
				row(key .. (dir > 0 and "_up" or "_down"),
					function() return string.format("%s %s %s   (now %.2f, all banks)", name, dir > 0 and "+" or "-", tostring(step), CFG[key]) end,
					function()
						CFG[key] = math.clamp(CFG[key] + dir * step, lo, hi)
						SLOW.redraw()
					end)
			end
		end
		page:add_action("save", "Save", "Keeps all positions and sizes after a restart.", SLOW.xyz_save)
		page:add_action("reset", "Reset this page", "Back to the values in ZED_DLC.luau. Press Save to keep that.", function() SLOW.xyz_reset(pg) end)
	end
end
do
	ESP.borders = CFG.debug_overlay == true
	local okd, saved = pcall(vise.storage.get, "settings")
	if okd and type(saved) == "table" then
		if saved.story_done == true then STORY.done = true end
		if type(saved.drill_volume) == "number" then CFG.drill_sound_volume = math.clamp(saved.drill_volume, 0, 1) end
		if type(saved.hack_volume) == "number" then CFG.hack_sound_volume = math.clamp(saved.hack_volume, 0, 1) end
		for id, e in type(saved.volumes) == "table" and saved.volumes or {} do
			if type(e) == "table" and SLOW.VOLUME_FILE[id] ~= nil and e.file == SLOW.VOLUME_FILE[id] and type(e.v) == "number" then CFG[id] = math.clamp(e.v, 0, 1) end
		end
		if type(saved.keys) == "table" then SLOW.load_keys(saved.keys) end
		SLOW.bind_extra()
		SLOW.rebind = true
	end
	local okm, MB = pcall(require, "menu_bridge")
	if okm and type(MB) == "table" and type((vise :: any).menu) == "table" then
		local okb, err = pcall(function()
			local bridge = MB.new()
			local page = bridge:add_menu("bank_heist_mod", "ZED_BankHeist", "ZED_BankHeist settings are separated by category.")
			SLOW.bridge, SLOW.page = bridge, page

			-- Category implementations are separate files to keep this entrypoint below VISE's source limit.
			local mission = bridge:add_menu("ZED_Bank_cat_mission", "ZED_BankHeist: Mission", "Story progression and mission access.")
			local inventory = bridge:add_menu("ZED_Bank_cat_inventory", "ZED_BankHeist: Inventory", "Vault equipment and supplies.")
			local audio = bridge:add_menu("ZED_Bank_cat_audio", "ZED_BankHeist: Audio", "Sound volume controls.")
			local debug = bridge:add_menu("ZED_Bank_cat_debug", "ZED_BankHeist: Debug & Visuals", "Diagnostic overlays and visual debugging.")
			local controls = bridge:add_menu("ZED_Bank_cat_controls", "ZED_BankHeist: Controls", "Keyboard and controller bindings.")

			local MissionMenu = require("ZED_Core/ZED_MenuMission")
			local InventoryMenu = require("ZED_Core/ZED_MenuInventory")
			local AudioMenu = require("ZED_Core/ZED_MenuAudio")
			local DebugMenu = require("ZED_Core/ZED_MenuDebug")
			local ControlsMenu = require("ZED_Core/ZED_MenuControls")
			MissionMenu(mission)
			InventoryMenu(inventory)
			AudioMenu(audio)
			DebugMenu(debug)
			ControlsMenu(controls)

			SLOW.xyz_menu(bridge)
			bridge:sync(true)
		end)
		if not okb then
			SLOW.bridge, SLOW.page = nil, nil
			log_("settings menu not available: " .. tostring(err))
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
		log_("settings: " .. c.slot.name .. " = " .. found)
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
	log_(string.format("controller: connected=%s backend=%s type=%s name=%s", tostring(okc and c), q(inp.pad_backend),
		q(inp.pad_type), q(inp.pad_name)))
end
pcall(SLOW.pad_log)

return SLOW
