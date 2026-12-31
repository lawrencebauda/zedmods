-- ============================================================================
-- ZED_Bank ESP - every debug help on the screen, all in this file: labels on our units, the doors of the big bank with their state, room borders,
-- card finder, borders of the eight small banks, the helicopter's flight path, test circles on the map. The other files call it directly.
--
--   local ESP = require("ZED_Core/ZED_ESP")
--   ESP.start()                  once, in ZED_DLC.luau: draws labels, doors, rooms, cards       ESP.overlay(nearest_vault)   once: borders (F10)
--   ESP.frame(dt)                every frame: the labels of our units                            ESP.units_empty() / units_clear()   none / marks on the map too
--   ESP.mark(ped or car) / unmark(...)   its police icon on the map        ESP.all(true / false)   everything on / off; the menu with a switch for each: esp_key, Numpad +
--   (xyz_esp)                    numbers of her place, her aim, the nearest corners and prompts, always on for development; xyz_save_key writes them to vise.log
--   (prop_esp)                   every object around her: name, id, place and offset from her; xyz_save_key writes the whole list to vise.log
--   ESP.circles() / circles_clear()      a circle on the map around every small bank (redzone_esp)
--   ESP.borders                  true = the borders of the small banks are shown
--   ESP.big_one(E)               the big bank's part, loaded once by ZED_BigHeist.luau. Then:
--     ESP.DOORS                  every door: .all, .by[door id] = { id, name, kind, m = mark, e = object }, also used by ZED_BigDoors.luau
--     ESP.doors_build() / doors_find(...) / doors_fill(x, y, z)      the list, the objects, the labels        ESP.door_opens(rec)   "SEC CARD / KICK"
--     ESP.scan_start(...) / scan_step(...)   looks for doors in the game's own list (only reads)              ESP.rooms_fill(x, y, z)   dots and cards
--
-- Switches in ZED_Settings.luau: debug_esp turns ALL of it off. One by one: responding_unit_esp, zone_helicopter_path_esp, debug_overlay, redzone_esp and
-- for the big bank door_esp, room_esp, card_esp. INSTALL_RELEASES has everything off.
-- The game shows 400 sprites a frame for all scripts (one per letter): that is why the labels count what they use.
-- GTA VI + VISE only (no GTA V / FiveM); see AI_MODDING_CONTEXT.md. Parts adapted (changed) from Bank Heist Mod v1.1.0 by SIEMIPIER
-- (https://github.com/SIEMIPIER/Bank-Heist-Mod).
-- ============================================================================
local Core = require("ZED_Core/ZED_Core")
local Props = require("ZED_Core/ZED_Props") -- every object of the mod: made, moved and deleted only there
local Hud = require("ZED_Core/ZED_Hud")
local Notice = require("ZED_Core/ZED_Notice")
local DeathSquad = require("ZED_Core/ZED_DeathSquad")
local NPC = require("ZED_Core/ZED_NPC") -- customers, staff, guards, witnesses
local CFG, N, log_, nat, dist = Core.CFG, Core.N, Core.log, Core.nat, Core.dist
local SLOW, VAULTS, LOOK, UI = Core.SLOW, Core.VAULTS, Hud.LOOK, Hud.UI :: any
local ESP = { borders = false } :: any
local TO_SCREEN = { "GRAPHICS::GET_SCREEN_COORD_FROM_WORLD_COORD", "v3,buf,buf->b" }
local function exists(ent: any): boolean
	if ent == nil then return false end
	local ok, yes = pcall(nat, N.ENTITY_EXISTS, ent)
	return ok and yes == true
end

-- ===== 1. OUR UNITS: labels, police icons, flight path =====
-- Responding-unit ESP is independent from the boundary debug overlay.
ESP.marks = {} :: any
ESP.items = {} :: any
ESP.status = {} :: any
ESP.path = {} :: any

function ESP.units_clear(): ()
	for _, id in pairs(ESP.marks) do
		DeathSquad.blip_away(id) -- asked again until it is gone
	end
	table.clear(ESP.marks)
	for _, id in ipairs(ESP.old_marks or {}) do
		DeathSquad.blip_away(id) -- asked again until it is gone
	end
	ESP.old_marks = {}
end

function ESP.mark(ent: any): ()
	-- Fault-isolated: an ESP blip failure must never abort the tick handler.
	-- BLIP_ADD_FOR_ENTITY returns 0 from plugin calls, so use the same verified
	-- sequence as the helicopter blip: coord blip (persistent cop style) + attach.
	if CFG.responding_unit_esp ~= true or ent == nil then return end
	if ESP.marks[ent] or (DeathSquad.assigned[ent]) then return end -- a red one is there already
	if ESP.marks_failed and ESP.marks_failed[ent] then return end
	ESP.marks_failed = {} :: any
	local ex, ey, ez = nat(N.GET_ENTITY_COORDS, ent, true)
	if type(ex) ~= "number" then return end
	local ok, bid = pcall(vise.native.call, DeathSquad.N_BLIP_ADD_FOR_COORDS[1], DeathSquad.N_BLIP_ADD_FOR_COORDS[2],
		0xE793A75A, ex, ey, ez) -- blip_style_cop_persistent
	if not ok or type(bid) ~= "number" or bid <= 0 then
		ESP.marks_failed[ent] = true
		log_("[ZED_BankHeist] ESP blip creation failed: " .. tostring(bid))
		return
	end
	local a_ok, attached = pcall(vise.native.call, DeathSquad.N_BLIP_SET_ATTACHED_ENTITY[1], DeathSquad.N_BLIP_SET_ATTACHED_ENTITY[2],
		bid, ent, 0x48C76438, 0, true)
	if a_ok and type(attached) == "number" and attached > 0 then
		ESP.marks[ent] = attached
	else
		DeathSquad.blip_away(bid) -- asked again until it is gone
		ESP.marks_failed[ent] = true
		log_("[ZED_BankHeist] ESP blip attachment failed: " .. tostring(attached))
	end
end

function ESP.unmark(ent: any): ()
	local id = ESP.marks[ent]
	if not id then return end
	DeathSquad.blip_away(id) -- asked again until it is gone
	ESP.marks[ent] = nil
end
DeathSquad.esp = ESP -- a new unit gets its mark at once, an officer with an icon of his own loses it
function ESP.units_empty(): () ESP.items, ESP.status, ESP.path = {}, {}, {} end
function ESP.frame(dt: number?): ()
	-- ESP toggle: ONLY in lib/ZED_Core/ZED_Settings.luau -> responding_unit_esp
	-- (true/false). Never write to CFG here: VISE's config table is read-only and
	-- a write aborts this function every tick.
	if CFG.responding_unit_esp ~= true and CFG.zone_helicopter_path_esp ~= true then
		-- One-time cleanup only. With every diagnostic ESP disabled, do no
		-- per-tick entity scans, allocations, native calls, or projection work.
		if not ESP.cleared then
			ESP.units_clear()
			table.clear(ESP.items)
			table.clear(ESP.status)
			table.clear(ESP.path)
			ESP.cleared = true
		end
		return
	end
	ESP.cleared = false
	if CFG.responding_unit_esp ~= true then
		ESP.units_clear()
	else
		-- Entity labels/blips are populated only when the unit ESP toggle is enabled.
	end
	-- ESP is diagnostic UI, not gameplay logic. Rebuild at 10 Hz instead of
	-- allocating lists and projecting every tracked entity on every game frame.
	ESP.sync_t = (ESP.sync_t or 0.0) + math.max(0.0, dt or 0.0)
	if ESP.sync_t < 0.10 then return end
	ESP.sync_t %= 0.10
	local seen: { [any]: boolean } = {}
	local exists_cache: { [any]: boolean } = {}
	local function exists_once(ent: any): boolean
		if ent == nil then return false end
		local cached = exists_cache[ent]
		if cached ~= nil then return cached end
		local valid = exists(ent)
		exists_cache[ent] = valid
		return valid
	end
	local items, status, heli_path_items = {}, {}, {}
	local sx_buf, sy_buf = buffer.create(4), buffer.create(4)
	local function add_world_dot(wx: number, wy: number, wz: number, kind: string)
		local ok, visible = pcall(vise.native.call, TO_SCREEN[1], TO_SCREEN[2],
			wx, wy, wz, sx_buf, sy_buf)
		if ok and visible == true then
			local px, py = buffer.readf32(sx_buf, 0), buffer.readf32(sy_buf, 0)
			if px >= 0 and px <= 1 and py >= 0 and py <= 1 then
				table.insert(heli_path_items, { x = px, y = py, kind = kind })
			end
		end
	end
	local function add_entity(ent: any, label: string, colour: number, kind: string, no_blip: boolean?)
		if CFG.responding_unit_esp ~= true then return end
		if ent == nil or seen[ent] or not exists_once(ent) then return end
		seen[ent] = true
		if #items >= math.clamp(math.floor(tonumber(CFG.zone_esp_max_labels) or 12), 1, 60) then return end
		if not no_blip then ESP.mark(ent) end
		local ex, ey, ez = nat(N.GET_ENTITY_COORDS, ent, true)
		if type(ex) ~= "number" then return end
		local ok, visible = pcall(vise.native.call, TO_SCREEN[1], TO_SCREEN[2],
			ex, ey, ez + (kind == "ped" and 1.15 or 1.8), sx_buf, sy_buf)
		if ok and visible == true then
			local px, py = buffer.readf32(sx_buf, 0), buffer.readf32(sy_buf, 0)
			if px >= 0 and px <= 1 and py >= 0 and py <= 1 then
				table.insert(items, { x = px, y = py, text = label, colour = colour })
			end
		end
	end
	local function add_group(bank: number, R: any, is_zone: boolean)
			local cruisers, officers = R.cruisers or {}, R.cops or {}
			local off_map = bank == 99 -- the big bank: only the marksmen have a map icon (ZED_BankState.luau), the labels stay
		local P = R.spawn_state
		if CFG.responding_unit_esp == true then
			for n, vehicle in ipairs(cruisers) do
				add_entity(vehicle, string.format("B%d CRUISER %d", bank, n), 3, "vehicle", off_map)
			end
			for n, officer in ipairs(officers) do
				add_entity(officer, string.format("B%d OFFICER %d", bank, n), 1, "ped", off_map)
			end
			if P then
				if P.vehicle then add_entity(P.vehicle, string.format("B%d CRUISER", bank), 3, "vehicle", off_map) end
				if P.driver then add_entity(P.driver, string.format("B%d OFFICER", bank), 1, "ped", off_map) end
			end
		end
		local cruiser_state = if #cruisers > 0 then tostring(#cruisers) .. " SPAWNED"
			elseif P and P.vehicle then "SPAWNED (OFFICER PENDING)"
			elseif P then "SPAWNING" else "NONE YET"
		local officer_state = if #officers > 0 then tostring(#officers) .. " SPAWNED"
			elseif P and P.driver then "SPAWNED"
			elseif P and P.ped_req then "SPAWNING" else "NONE YET"
		local line = string.format("BANK %d  |  CRUISERS: %s  |  OFFICERS: %s", bank, cruiser_state, officer_state)
		if is_zone then
			local H = R.helicopter
			if CFG.zone_helicopter_path_esp == true then
				local multiplier = math.max(0.1, tonumber(CFG.zone_helicopter_range_multiplier) or 1.0)
				local orbit_radius = math.max(8.0, (CFG.zone_helicopter_orbit_radius or 48.0) * multiplier)
				local altitude = DeathSquad.heli_altitude(R)
				local segments = math.clamp(math.floor(tonumber(CFG.zone_helicopter_path_segments) or 36), 8, 72)
				local two_pi = math.pi * 2.0
				for dot = 0, segments - 1 do
					local angle = two_pi * dot / segments
					add_world_dot(R.x + math.cos(angle) * orbit_radius, R.y + math.sin(angle) * orbit_radius, R.z + altitude, "orbit")
				end
				-- Vertical dotted guide marks the configured altitude above the bank centre.
				local vertical_dots = math.clamp(math.floor(altitude / 5.0), 2, 18)
				for dot = 1, vertical_dots do
					add_world_dot(R.x, R.y, R.z + altitude * dot / vertical_dots, "altitude")
				end
				table.insert(status, string.format("BANK %d  |  HELI PATH: R %.0fm  ALT %.0fm", bank, orbit_radius, altitude))
			end
			local heli_state = if H and H.vehicle and exists_once(H.vehicle) then "SPAWNED"
				elseif H then "SPAWNING" elseif CFG.zone_helicopter_enabled then "WAITING" else "OFF"
			line ..= "  |  POLICE HELI: " .. heli_state
			if H then
				if H.vehicle then add_entity(H.vehicle, string.format("B%d HELI", bank), 3, "vehicle", true) end
				if H.pilot then add_entity(H.pilot, string.format("B%d PILOT", bank), 1, "ped", true) end
			end
		end
		table.insert(status, line)
	end
	for bank, Z in pairs(SLOW.heist.zones) do add_group(Z.i or bank, Z, true) end
	for bank, R in pairs(SLOW.heist.responses) do add_group(bank, R, false) end
	for ent, id in pairs(ESP.marks) do
		if CFG.responding_unit_esp ~= true or not seen[ent] or not exists_once(ent) then
			DeathSquad.blip_away(id) -- asked again until it is gone
			ESP.marks[ent] = nil
		end
	end
	if ESP.marks_failed then
		for ent in pairs(ESP.marks_failed) do
			if not exists_once(ent) then ESP.marks_failed[ent] = nil end
		end
	end
	if CFG.responding_unit_esp == true and not ESP.logged and #items > 0 then
		ESP.logged = true
		log_(string.format("[ZED_BankHeist] unit ESP active: %d labels on screen", #items))
	end
	ESP.items, ESP.status = items, status
	ESP.path = heli_path_items
end

-- ALL OF IT off, again: on ("ALL ESP" in the menu, esp_key, Numpad +), without touching the settings. Only where debug_esp = true, so only in
-- INSTALL_DEVELOPMENT; in INSTALL_RELEASES the key does nothing. Off means the switches themselves are false: nothing is searched or drawn meanwhile.
-- What comes back is what was on before. After a restart everything is as the settings say.
ESP.hidden = false
local SWITCHES = { "xyz_esp", "prop_esp", "responding_unit_esp", "show_officer_count", "zone_helicopter_path_esp", "redzone_esp" }
local BIG_SWITCHES = { "door_esp", "card_esp", "room_esp" }
local before = {} :: { [string]: any }
local function turn(cfg: any, names: { string }, on: boolean): ()
	for _, name in ipairs(names) do
		if not on then
			before[name], cfg[name] = cfg[name], false
		elseif before[name] ~= nil then
			cfg[name] = before[name]
		end
	end
end
function ESP.all(on: boolean, quiet: boolean?): ()
	if CFG.debug_esp ~= true or on == not ESP.hidden then return end
	ESP.hidden = not on
	turn(CFG, SWITCHES, on)
	if ESP.big_cfg then turn(ESP.big_cfg, BIG_SWITCHES, on) end -- not loaded yet: ESP.big_one does it
	if not on then
		ESP.units_clear()
		ESP.units_empty()
		ESP.circles_clear()
	end
	log_("all ESP " .. (on and "on" or "off"))
	if not quiet then Notice.show(on and "esp_on" or "esp_off") end -- the menu shows it itself
end

-- ===== 2. ON THE SCREEN: units, doors, rooms, cards =====
-- Its place in the order of the HUD callbacks is kept on purpose: what is registered last is dropped first.
function ESP.start(): ()
	if UI then
		pcall(function()
			local CustomPrompt = require("ZED_Core/ZED_CustomPrompt") -- its faded prompts are drawn first, so they always get their sprites
			UI.hud(function(dt: number)
				if SLOW.big_puzzle then return end -- a puzzle of the big bank is open: it needs the room (400 pictures on the screen at most)
				-- Unit labels follow CFG.responding_unit_esp (read-only config; no writes).
				if (UI.busy and UI.busy()) then return end
				local Draw = UI.draw
				local okf, spent = pcall(CustomPrompt.draw, Draw, dt)
				if ESP.hidden then return end -- switched off with the key; the prompts above are part of the game
				-- Big One door ESP: same projection + UI.text path as the unit labels below. The list comes from ESP.doors_fill;
				-- switches live in settings big_one (door_esp, ...).
				local DD = ESP.DOORS
				if SLOW.big_ui == true and DD and DD.on and DD.list and #DD.list > 0 then
					local bx, by = buffer.create(4), buffer.create(4)
					-- The game drops UI sprites past 400 a frame (one per letter, shared by every script): spend at most this many here.
					local left = #ESP.items > 0 and 150 or 230
					if ESP.ROOMS and ESP.ROOMS.on then left = #ESP.items > 0 and 60 or 90 end -- leaves room for the boundary dots
					if CFG.xyz_esp == true then left = math.min(left, 60) end -- the xyz numbers need room as well
					if okf then left = math.max(30, left - spent) end
					local function put(text: string, sx: number, sy: number, colour: any): boolean
						local cost = #string.gsub(text, " ", "")
						if cost > left then return false end
						left -= cost
						UI.text(text, sx, sy, { size = 14, face = "condensed", align = "center", capline = true, tracking = 0.8, color = colour })
						return true
					end
					local shown, full = 0, 0
					for _, d in ipairs(DD.list) do -- nearest first
						local okp, vis = pcall(vise.native.call, TO_SCREEN[1], TO_SCREEN[2], d.x, d.y, d.z, bx, by)
						if okp and vis == true then
							local px, py = buffer.readf32(bx, 0), buffer.readf32(by, 0)
							if px >= 0 and px <= 1 and py >= 0 and py <= 1 then
								local sx, sy = px * Draw.width(), py * Draw.height()
								local colour = d.open and { 120, 255, 140, 1 } or d.snap and { 255, 190, 70, 1 } or { 255, 110, 100, 1 }
								-- far doors show only their name (the colour tells the state), so every door fits into the sprite budget
								if not put(d.d <= 15.0 and string.format("%s %dm", d.text, math.floor(d.d + 0.5)) or d.name, sx, sy, colour) then break end
								shown += 1
								-- the two nearest doors on screen also show how they open, where they are and their offset
								if full < 2 and d.d <= DD.detail then
									full += 1
									put(d.line2, sx, sy + 18, colour)
									put(d.line3, sx, sy + 36, { 205, 225, 255, 1 })
									put(d.line4, sx, sy + 54, { 205, 225, 255, 1 })
								end
							end
						end
					end
					DD.frames = (DD.frames or 0) + 1
					if DD.frames == 1 or DD.frames == 600 or DD.frames == 6000 then
						pcall(vise.log, string.format("[ZED_BankHeist] door ESP hud: frame %d, %d door(s) in range, %d on screen", DD.frames, #DD.list, shown))
					end
				end
				-- Big One boundary ESP: dots in the colour of the room kind (list: ESP.rooms_fill).
				local RE = ESP.ROOMS
				if SLOW.big_ui == true and RE and (#RE.list > 0 or (RE.items and #RE.items > 0)) then
					local COL = {
						public = { 60, 255, 90, 1 }, stairs = { 170, 255, 60, 1 }, staff = { 255, 225, 40, 1 }, backstairs = { 255, 140, 30, 1 },
						office = { 70, 140, 255, 1 }, security = { 200, 90, 255, 1 }, server = { 40, 225, 255, 1 }, vault = { 255, 50, 50, 1 },
						garage = { 200, 140, 80, 1 }, roof = { 255, 255, 255, 1 }, outside = { 150, 150, 150, 1 }, redzone = { 255, 70, 170, 1 },
					}
					local cx, cy, cz = nat(N.CAM_COORD)
					local rx, _, rz = nat({ "CAMERA::GET_FINAL_RENDERED_CAM_ROT", "i32->v3" }, 2)
					local fov = nat({ "CAMERA::GET_FINAL_RENDERED_CAM_FOV", "->f32" })
					if type(cx) == "number" and type(rx) == "number" and type(rz) == "number" and type(fov) == "number" and fov > 1 then
						local W, HH = Draw.width(), Draw.height()
						local focal = HH / 2 / math.tan(math.rad(fov) / 2)
						local sp, cp, sy, cyw = math.sin(rx), math.cos(rx), math.sin(rz), math.cos(rz)
						local function spot(px: number, py: number, pz: number): (number?, number?)
							local dx, dy, dz = px - cx, py - cy, pz - cz
							local depth = -dx * sy * cp + dy * cyw * cp + dz * sp
							if depth < 0.3 then return nil, nil end
							local u = W / 2 + (dx * cyw + dy * sy) / depth * focal
							local v = HH / 2 - (dx * sy * sp - dy * cyw * sp + dz * cp) / depth * focal
							if u < 0 or u > W or v < 0 or v > HH then return nil, nil end
							return u, v
						end
						-- The game allows 400 sprites a frame for all scripts together and VISE warns at 360 (reached with 130 dots, log 2026-12-30).
						-- So the dots take what this frame has left: pieces drawn so far, plus 90 kept free for our own texts and what comes after.
						local budget = #ESP.items > 0 and 45 or 80
						local okd, drawn = pcall(function() return (Draw :: any).count() end)
						if okd and type(drawn) == "number" then budget = math.clamp(250 - drawn, 0, budget) end
						if CFG.xyz_esp == true then budget = math.min(budget, 45) end
						for _, d in RE.list do -- nearest first
							if budget <= 0 then break end
							local u, v = spot(d.x, d.y, d.z)
							if u and v then
								budget -= 1
								local size = math.clamp(34 / math.max(1.0, d.d), 4, 9)
								Draw.shape("circle", u - size / 2, v - size / 2, size, size, COL[d.kind] or COL.outside)
							end
						end
						if RE.labels then
							local shown, used = 0, {}
							for _, l in RE.labels do
								if shown >= 4 then break end
								local u, v = spot(l.x, l.y, l.z)
								if u and v and not used[l.kind] then
									used[l.kind] = true
									UI.text(string.upper(l.name), u, v + shown * 4, { size = 15, face = "condensed", align = "center", capline = true, color = COL[l.kind] or COL.outside })
									shown += 1
								end
							end
						end
						-- card finder: the name on the spot itself, and a line at the bottom that also helps when it is behind her or on another floor
						for i, it in ipairs(RE.items or {}) do
							if i > 3 then break end
							local gold = { 255, 200, 60, 1 }
							local u, v = spot(it.x, it.y, it.z)
							if u and v then
								Draw.shape("circle", u - 5, v - 5, 10, 10, gold)
								UI.text(it.name, u, v - 22, { size = 15, face = "condensed", align = "center", capline = true, color = gold })
							end
							UI.text(string.upper(it.name .. ": " .. it.text), W / 2, HH - 60 - i * 24, { size = 16, face = "condensed", align = "center", capline = true, color = gold })
						end
						if RE.on then UI.text(string.upper("You are in: " .. RE.name .. (RE.free and "" or " - restricted")), W / 2, HH - 60,
							{ size = 17, face = "condensed", align = "center", capline = true, color = COL[RE.here or "outside"] or COL.outside }) end
					end
				end
				if CFG.responding_unit_esp ~= true and CFG.zone_helicopter_path_esp ~= true then return end
				for _, item in ipairs(ESP.items) do
					local x, y = item.x * Draw.width(), item.y * Draw.height()
					local colour = if item.colour == 1 then { 115, 255, 155, 1 } else { 100, 205, 255, 1 }
					local opts = { size = 14, face = "condensed", align = "center", capline = true, tracking = 0.8, color = colour }
					-- No shadow copy: ui_kit draws one sprite per glyph, so it doubled the HUD cost per label.
					UI.text(item.text, x, y, opts)
				end
				for _, dot in ipairs(ESP.path) do
					local x, y = dot.x * Draw.width(), dot.y * Draw.height()
					local colour = if dot.kind == "altitude" then { 255, 205, 90, 1 } else { 100, 205, 255, 1 }
					Draw.rect(x - 2.0, y - 2.0, 4.0, 4.0, colour)
				end
				for n, line in ipairs(ESP.status) do
					UI.text(line, 26, 132 + (n - 1) * 23,
						{ size = 15, face = "condensed", align = "left", capline = true, color = { 105, 220, 255, 1 } })
				end
			end)
		end)
	end
end

-- ===== 2b. XYZ: numbers for moving borders and prompts (as wished by the user, 2026-12-31) =====
-- Always on in INSTALL_DEVELOPMENT (xyz_esp), off and on together with all the others by esp_key (Numpad +); never in INSTALL_RELEASES. xyz_save_key
-- (Numpad *) writes the same numbers to vise.log, ready to paste. On the screen: where she stands, what the middle of the
-- screen points at, and the nearest corners, places and prompts with their names. It takes what the other labels leave of the 400 letters a frame, the nearest first.
--   "B3 PC"            bank 3 of ZED_Vaults.luau, its place "pc" (door, cancel, pc, leave, bank, box)      "B3 AREA 5" = corner 5 of its outline
--   "STAFF #2 CORNER 3"  room 2 of SLOW.BUILT.heist_rooms in ZED_BigData.luau, corner 3
--   "\"USE SECURITY CARD\""  a prompt that is there now; a door's: handle / reader in the door list of ZED_Settings.luau
ESP.points, ESP.aim = {}, nil :: any
local function xyz_on(): boolean return CFG.debug_esp == true and CFG.xyz_esp == true and not ESP.hidden end
-- Where she is, asked every frame. NOT SLOW.at: away from the small banks the main tick rests and does not renew it, so at the big bank the numbers
-- did not show, or stood still (reported by the user, build .183).
ESP.here = nil :: any
local function here_now(): ()
	local her = nat(N.PLAYER_PED_ID)
	local x, y, z = nil, nil, nil
	if her then x, y, z = nat(N.GET_ENTITY_COORDS, her, true) end
	ESP.here = type(x) == "number" and { x = x, y = y, z = z, h = tonumber(nat(N.GET_ENTITY_HEADING, her)) or 0.0, ped = her } or nil
end
local function fresh_points(near: any, x: number, y: number, z: number): ()
	local list = {}
	local function add(name: string, px: any, py: any, pz: any, code: string, reach: number?): ()
		if type(px) ~= "number" or type(py) ~= "number" or type(pz) ~= "number" or math.abs(pz - z) > 3.0 then return end
		local d = math.sqrt((px - x) ^ 2 + (py - y) ^ 2)
		if d <= (reach or 9.0) then list[#list + 1] = { name = name, x = px, y = py, z = pz, d = d, code = code } end
	end
	for _, p in ipairs(require("ZED_Core/ZED_CustomPrompt").each()) do
		add('"' .. p.text .. '"', p.x, p.y, p.z, string.format('prompt "%s" (%s)', p.text, p.slot), 6.0)
	end
	local v = near(x, y, z, 200.0)
	for i, one in VAULTS do
		if one == v then
			for _, what in { "door", "cancel", "pc", "leave", "bank", "box" } do
				local ok, s = pcall(SLOW.spot, v, what)
				local same = nil
				for _, q in list do if ok and type(s) == "table" and q.bank == i and dist(q.x, q.y, q.z, s.x, s.y, s.z) < 0.05 then same = q end end
				if same then -- several places on one spot: one label
					same.name ..= " " .. string.upper(what)
					same.code ..= " + " .. what
				elseif ok and type(s) == "table" then add(string.format("B%d %s", i, string.upper(what)), s.x, s.y, s.z, string.format("bank %d, %s", i, what)) if #list > 0 then list[#list].bank = list[#list].bank or i end end
			end
			for k, a in ipairs(v.area or {}) do add(string.format("B%d AREA %d", i, k), a.x, a.y, a.z, string.format("bank %d, outline corner %d of %d", i, k, #v.area)) end
		end
	end
	for i, r in ESP.room_list and ESP.room_list() or {} do
		for k, a in ipairs(r.pts) do
			add(string.format("%s #%d CORNER %d", string.upper(r.kind), i, k), a.x, a.y, a.z or r.z, string.format("big bank, room %d (%s), corner %d of %d", i, r.kind, k, #r.pts))
		end
	end
	table.sort(list, function(a, b) return a.d < b.d end)
	ESP.points = list
end
-- what the middle of the screen points at
local function fresh_aim(): ()
	ESP.aim = nil
	local cx, cy, cz = nat(N.CAM_COORD)
	local rx, _, rz = nat(N.CAM_ROT, 2)
	if type(cx) ~= "number" or type(rx) ~= "number" or type(rz) ~= "number" then return end
	if math.abs(rx) > 6.3 or math.abs(rz) > 6.3 then rx, rz = math.rad(rx), math.rad(rz) end
	local c = math.cos(rx) * 40.0
	local probe = nat(N.LOS_PROBE, cx, cy, cz, cx - math.sin(rz) * c, cy + math.cos(rz) * c, cz + math.sin(rx) * 40.0, -1, ESP.here.ped, 4)
	if type(probe) ~= "number" or probe == 0 then return end
	local hit, hp, hn, he = buffer.create(64), buffer.create(64), buffer.create(64), buffer.create(16)
	nat(N.SHAPE_RESULT, probe, hit, hp, hn, he, false)
	if buffer.readi32(hit, 0) == 0 then return end
	local e = buffer.tostring(he)
	ESP.aim = { x = buffer.readf32(hp, 0), y = buffer.readf32(hp, 4), z = buffer.readf32(hp, 8), model = vise.native.handle_valid(e) and nat(N.GET_ENTITY_MODEL, e) or nil }
end
local function xyz_write(): ()
	local at = ESP.here
	if not at then return end
	local h, a = at.h, ESP.aim
	log_(string.format("xyz: she stands at { x = %.3f, y = %.3f, z = %.3f, h = %.4f }", at.x, at.y, at.z, h))
	if a then log_(string.format("xyz: she points at { x = %.3f, y = %.3f, z = %.3f }, %s", a.x, a.y, a.z, a.model and "object " .. tostring(a.model) or "part of the building")) end
	for i = 1, math.min(8, #ESP.points) do
		local p = ESP.points[i]
		log_(string.format("xyz: %s = { x = %.3f, y = %.3f, z = %.3f }, %.2f m from her: %+.3f, %+.3f, %+.3f", p.code, p.x, p.y, p.z, p.d, at.x - p.x, at.y - p.y, at.z - p.z))
	end
	if ESP.props_write then ESP.props_write() end
	Notice.show("xyz_saved")
end
local xyz_tick: any = nil -- run in the tick of ESP.overlay
local function xyz_start(near: any): ()
	local wait, frame = 0.0, 0
	xyz_tick = function(dt: number)
		local props = CFG.debug_esp == true and CFG.prop_esp == true and not ESP.hidden
		if not (xyz_on() or props) or not vise.native.available() then ESP.here, ESP.props = nil, {} return end
		here_now()
		if not ESP.here then return end
		frame += 1
		if props then
			local ok, err = pcall(ESP.props_scan, dt or 0.0)
			if not ok then log_("prop ESP: " .. tostring(err)) end
		else ESP.props = {} end
		if not xyz_on() then
			if SLOW.key_just(CFG.xyz_save_key) then xyz_write() end
			return
		end
		if frame % 3 == 0 then pcall(fresh_aim) end -- twenty times a second
		wait -= dt or 0.0
		if wait <= 0 then
			wait = 0.2
			local ok, err = pcall(fresh_points, near, ESP.here.x, ESP.here.y, ESP.here.z)
			if not ok then log_("xyz ESP: " .. tostring(err)) end
		end
		if SLOW.key_just(CFG.xyz_save_key) then xyz_write() end
	end
	if not UI then return end
	UI.hud(function(_dt: number)
		local at = ESP.here
		if not at or not xyz_on() or SLOW.big_puzzle or (UI.busy and UI.busy()) then return end
		local Draw = UI.draw
		local okc, used = pcall(function() return (Draw :: any).count() end)
		local left = math.clamp(345 - (okc and type(used) == "number" and used or 150), 60, CFG.prop_esp == true and 110 or 170) -- letters
		local size = Draw.cap_size and Draw.cap_size(13, "condensed") or 19
		local function text(s: string, x: number, y: number, c: any, align: string): () left -= #string.gsub(s, " ", "") Draw.text(s, x, y, { size = size, face = "condensed", capline = true, align = align, color = c }) end
		local WHITE, GOLD, CYAN = { 255, 255, 255, 1 }, { 255, 205, 60, 1 }, { 90, 220, 255, 1 }
		text(string.format("YOU %.2f %.2f %.2f H %.2f", at.x, at.y, at.z, at.h), 30, 520, WHITE, "left")
		if ESP.aim then
			text(string.format("AIM %.2f %.2f %.2f", ESP.aim.x, ESP.aim.y, ESP.aim.z), 30, 542, CYAN, "left")
			Draw.shape("circle", Draw.width() / 2 - 3, 537, 6, 6, CYAN)
		end
		local bx, by, shown = buffer.create(4), buffer.create(4), 0
		for _, p in ipairs(ESP.points) do
			if shown >= 5 or left < #p.name + 22 then break end
			local ok, vis = pcall(vise.native.call, TO_SCREEN[1], TO_SCREEN[2], p.x, p.y, p.z, bx, by)
			local u, w = buffer.readf32(bx, 0), buffer.readf32(by, 0)
			if ok and vis == true and u > 0 and u < 1 and w > 0 and w < 1 then
				shown += 1
				local sx, sy = u * Draw.width(), w * 1080
				Draw.shape("circle", sx - 4, sy - 4, 8, 8, GOLD)
				text(p.name, sx, sy - 40, GOLD, "center")
				text(string.format("%.2f %.2f %.2f", p.x, p.y, p.z), sx, sy - 21, WHITE, "center")
			end
		end
	end)
end

-- ===== 2c. PROPS: every object around her (as wished by the user, 2026-12-31) =====
-- prop_esp, switched in the menu (esp_key, Numpad +); never in INSTALL_RELEASES. A dot on every object within prop_esp_range. The game shows 400 letters a
-- frame for all scripts, so not every object can have all its numbers at once: the one nearest to the middle of the screen has name, id, place and offset, the next ones
-- their name and distance. xyz_save_key (Numpad *) writes ALL of them with everything to vise.log.
--   OFF = where it is from her, turned with her: right, forwards, up in metres (minus = left, behind, below)     ORANGE = made by this mod
-- The table of all objects of the game (27,500 places) is only READ, with vise.memory, as for the door scan further down: a read cannot crash the game.
-- NEVER VISE::_POOL_SNAPSHOT with 2 (objects): it has the game make a handle for every object of the map, and the game stopped itself (build .216, a few seconds after the
-- start, launcher.log: 0x80000003 in the game's function that makes handles, called by VISE). Only the prop in the middle of the screen gets one, for its heading.
ESP.props = {} :: { any }
local PROP = { at = 0, wait = 0.0, round = 0, known = {} :: any, names = nil :: any, todo = nil :: any, models = {} :: any } :: any
local function prop_id(m: any): string return "0x" .. string.upper(string.sub(tostring(m), 3)) end
local function prop_names(): () -- the ids of the known names, 40 in a frame
	if PROP.names == nil then
		PROP.names = {}
		local ok, text = pcall(require, "ZED_Core/ZED_PropNames")
		if ok and type(text) == "string" then PROP.todo = string.gmatch(text, "%S+") end
	end
	if not PROP.todo then return end
	for _ = 1, 40 do
		local n = PROP.todo()
		if not n then PROP.todo = nil return end
		n = string.gsub(n, "^%*", "prop_am_")
		local ok, id = pcall(vise.mm3_64, n)
		if ok and id ~= nil then PROP.names[prop_id(id)] = n end
	end
end
local function prop_offset(p: any): (number, number, number)
	local at = ESP.here
	local dx, dy, c, s = p.x - at.x, p.y - at.y, math.cos(at.h), math.sin(at.h)
	return dx * c + dy * s, -dx * s + dy * c, p.z - at.z
end
local function prop_table(): boolean -- where the table is; false = not in this game version
	if not PROP.base then
		local ok, v = pcall(vise.native.call, "VISE::_GAME_IMAGE_BASE", "->u64")
		PROP.base = ok and type((vise :: any).memory) == "table" and tonumber(v) or nil
	end
	local pool = PROP.base and ESP.mem(PROP.base + 0xABBE2E8, 8)
	local head = pool and ESP.mem(ESP.mem_ptr(pool, 0), 0x38)
	if head then
		PROP.items, PROP.stride, PROP.cap = ESP.mem_ptr(head, 0), buffer.readu32(head, 8), buffer.readu32(head, 12)
		PROP.slots, PROP.mask = ESP.mem_ptr(head, 0x28), buffer.readu32(head, 0x30)
	end
	if not head or PROP.stride ~= 0x110 or PROP.cap < 1 or PROP.cap > 65536 or PROP.items < 65536 or PROP.slots < 65536 then
		PROP.wait = 5.0 -- perhaps the game is not ready yet
		if not PROP.told then PROP.told = true log_("prop ESP: the table of the objects is not there (yet), tried again every 5 s") end
		return false
	end
	return true
end
-- One read costs up to half a millisecond in the game: 60 to 120 of them in every frame took 36 to 125 ms and halved the frames (vise.log, build .217). So now a frame has
-- BUDGET seconds for all of this, measured, and at most READS reads. What was read is remembered: from the second round on only new objects and those near her are read again.
local BUDGET, READS = 0.0008, 3
local WINDOW = 15 -- objects of 0x110 bytes in one read of at most 4096
local function clock(): number
	local ok, t = pcall(function() return (vise :: any).time.clock() end)
	return ok and type(t) == "number" and t or 0.0
end
local function prop_round_end(at: any, range: number): ()
	local M, list, total = ESP.prop_menu, {}, 0
	local ours = {}
	for e in pairs(SLOW.MINE) do
		local x, y, z = nil, nil, nil
		if exists(e) then x, y, z = nat(N.GET_ENTITY_COORDS, e, true) end
		if type(x) == "number" then -- by its place in squares of 0.2 m: the vault has 300 of them, comparing every prop with each was too much for one frame
			local k = math.floor(x * 5) * 100000 + math.floor(y * 5)
			ours[k] = ours[k] or {}
			table.insert(ours[k], { x, y, z })
		end
	end
	local function is_ours(px: number, py: number, pz: number): boolean?
		for _, dx in { -0.05, 0.05 } do
			for _, dy in { -0.05, 0.05 } do
				for _, q in ours[math.floor((px + dx) * 5) * 100000 + math.floor((py + dy) * 5)] or {} do if dist(px, py, pz, q[1], q[2], q[3]) < 0.05 then return true end end
			end
		end
		return nil
	end
	for slot, o in pairs(PROP.known) do
		if o.round ~= PROP.round then PROP.known[slot] = nil continue end -- not there any more
		total += 1
		if o.x and math.abs(o.x - at.x) <= range and math.abs(o.y - at.y) <= range and math.abs(o.z - at.z) <= range then
			local d = dist(at.x, at.y, at.z, o.x, o.y, o.z)
			if d <= range then
				local p = { id = o.id, name = PROP.names[o.id], x = o.x, y = o.y, z = o.z, d = d, h = o.h, o = o }
				p.ours = is_ours(p.x, p.y, p.z)
				list[#list + 1] = p
			end
		end
	end
	table.sort(list, function(a, b) return a.d < b.d end)
	ESP.props = list
	M.age, M.total = 0.0, total
	if not PROP.said then
		PROP.said = true
		log_(string.format("prop ESP: %d objects in the game, %d within %.0f m, first look took %.1f s", total, #list, range, PROP.took))
	end
end
function ESP.props_scan(dt: number): ()
	prop_names()
	local M, at = ESP.prop_menu, ESP.here
	-- the heading of the one in the middle of the screen, asked once: the game's own search by model and place gives its handle
	local m = ESP.prop_mid
	if m and m.h == nil and m.id and m.id ~= "?" then
		local e = Props.near(m.x, m.y, m.z, 0.3, m.id)
		m.h = e and vise.native.handle_valid(e) and tonumber(nat(N.GET_ENTITY_HEADING, e)) or false
		m.o.h = m.h
	end
	if PROP.phase == nil then -- resting
		PROP.wait -= dt
		if not M.now and (not M.auto or PROP.wait > 0.0) then return end
		if not prop_table() then return end
		M.now = false
		PROP.phase, PROP.at, PROP.todo_list, PROP.done, PROP.took = "slots", 0, {}, 0, 0.0
		PROP.round += 1
	end
	PROP.took += dt
	local start, reads = clock(), 0
	local keep = M.range + 25.0
	while reads < READS and (reads == 0 or clock() - start < BUDGET) do
		if PROP.phase == "slots" then -- which places are taken, 1024 in one read
			local n = math.min(1024, PROP.cap - PROP.at)
			local b = ESP.mem(PROP.slots + PROP.at * 4, n * 4)
			reads += 1
			if b then
				local band, get, mask = bit32.band, buffer.readu32, PROP.mask
				for k = 0, n - 1 do
					local word = get(b, k * 4)
					if word ~= 0 and band(word, mask) == mask then
						local slot = PROP.at + k
						local o = PROP.known[slot]
						if o and o.word == word then
							o.round = PROP.round
							-- one that is near her may have moved, the others now and then
							if o.x and math.abs(o.x - at.x) < keep and math.abs(o.y - at.y) < keep or (slot + PROP.round) % 10 == 0 then table.insert(PROP.todo_list, slot) end
						else
							PROP.known[slot] = { word = word, round = PROP.round }
							table.insert(PROP.todo_list, slot)
						end
					end
				end
			end
			PROP.at += n
			if PROP.at >= PROP.cap then PROP.phase = "objects" end
		elseif PROP.done < #PROP.todo_list then -- where they are and what they are
			local first = PROP.todo_list[PROP.done + 1]
			local last = first
			local stop = PROP.done + 1
			while stop < #PROP.todo_list and PROP.todo_list[stop + 1] - first < WINDOW do
				stop += 1
				last = PROP.todo_list[stop]
			end
			local b = ESP.mem(PROP.items + first * PROP.stride, (last - first) * PROP.stride + 0x80)
			reads += 1
			for k = PROP.done + 1, stop do
				local slot = PROP.todo_list[k]
				local o, q = PROP.known[slot], (slot - first) * PROP.stride
				if o and b and buffer.readu8(b, q + 0x30) == 4 then
					local x = buffer.readf32(b, q + 0x70) + 32.0 * buffer.readi16(b, q + 0x7C)
					local y = buffer.readf32(b, q + 0x74) + 32.0 * buffer.readi16(b, q + 0x7E)
					local z = buffer.readf32(b, q + 0x78)
					if o.x and dist(o.x, o.y, o.z, x, y, z) > 0.05 then o.h = nil end -- it moved
					o.x, o.y, o.z = x, y, z
					local info = ESP.mem_ptr(b, q + 0x20)
					if o.info ~= info then o.info, o.id = info, nil end
				end
			end
			PROP.done = stop
		else -- the ids: only of those near her, each kind of object once
			-- The whole list is walked through once a round, in a frame of its own. Up to build .228 that was once for every new kind of object: near 3000 objects over the
			-- 120000 steps VISE allows, and the ESP stopped (vise.log)
			if not PROP.no_id then
				PROP.no_id = {}
				for _, o in pairs(PROP.known) do
					if o.x and not o.id and math.abs(o.x - at.x) < keep and math.abs(o.y - at.y) < keep then table.insert(PROP.no_id, o) end
				end
				return
			end
			local want = nil
			while not want and #PROP.no_id > 0 do
				local o = table.remove(PROP.no_id)
				o.id = PROP.models[o.info]
				if not o.id then want = o end
			end
			if not want then
				if reads > 0 then return end -- the end of the round, too, in a frame of its own
				PROP.phase, PROP.wait, PROP.no_id = nil, 1.0, nil
				prop_round_end(at, M.range)
				return
			end
			local v = want.info > 65536 and ESP.mem(want.info + 0x60, 8)
			reads += 1
			want.id = v and string.format("0x%08X%08X", buffer.readu32(v, 4), buffer.readu32(v, 0)) or "?"
			PROP.models[want.info] = want.id
		end
	end
end
function ESP.props_write(): ()
	if CFG.prop_esp ~= true or not ESP.here then return end
	local at, list = ESP.here, {}
	list[1] = string.format("props: %d within %.0f m of her at %.3f, %.3f, %.3f, heading %.4f", #ESP.props, ESP.prop_menu.range, at.x, at.y, at.z, at.h)
	for i, p in ipairs(ESP.props) do
		local r, f, u = prop_offset(p)
		list[#list + 1] = string.format("props: %d %s id %s { x = %.3f, y = %.3f, z = %.3f%s } %.2f m, offset right %+.3f forward %+.3f up %+.3f%s", i, p.name or "(name not known)", p.id, p.x, p.y, p.z,
			p.h and string.format(", h = %.4f", p.h) or "", dist(at.x, at.y, at.z, p.x, p.y, p.z), r, f, u, p.ours and ", OURS" or "")
	end
	list[#list + 1] = "props: end of the list"
	ESP.lines = list
end
-- THE MENU OF ALL ESP (esp_key, Numpad +, opens and closes it; wished by the user): every one with its own switch, all at once, and for the props how far, look again by
-- hand or by itself. Numpad 8 / 2 = up / down, 4 / 6 = change, 5 = press. The arrows and letters belong to the game. What is switched here stays until the game or the
-- script starts again, then ZED_Settings.luau counts; only how far and by itself or by hand are remembered.
ESP.prop_menu = { open = false, row = 1, range = 15.0, auto = true, now = false, age = 0.0, total = 0 } :: any
local STEPS = { 1, 2, 3, 5, 8, 10, 15, 20, 25, 30, 40, 50, 75, 100 }
local function menu_load(): ()
	local M = ESP.prop_menu
	M.range = math.clamp(tonumber(CFG.prop_esp_range) or 15.0, 1.0, 100.0)
	local ok, v = pcall(vise.storage.get, "zed_prop_esp")
	if ok and type(v) == "table" then
		if type(v.range) == "number" then M.range = math.clamp(v.range, 1.0, 100.0) end
		if type(v.auto) == "boolean" then M.auto = v.auto end
	end
end
local function menu_keep(): () pcall(vise.storage.set, "zed_prop_esp", { range = ESP.prop_menu.range, auto = ESP.prop_menu.auto }) end
-- one switch: its table (the big bank has its own settings, nil = it is not loaded yet), and what has to be tidied up when it goes off
local function switch(name: string, key: string, big: boolean?, off: any?): any
	local function cfg(): any
		if big then return ESP.big_cfg end
		return CFG
	end
	return {
		name = name,
		value = function(): string
			local c = cfg()
			if not c then return "NOT LOADED" end
			return (not ESP.hidden and c[key] == true) and "ON" or "OFF"
		end,
		use = function(): ()
			local c = cfg()
			if not c then return end
			local on = ESP.hidden or c[key] ~= true
			if ESP.hidden then -- all of it was off: only this one comes on
				ESP.all(true, true)
				for _, k in ipairs(SWITCHES) do CFG[k] = false end
				if ESP.big_cfg then for _, k in ipairs(BIG_SWITCHES) do ESP.big_cfg[k] = false end end
				ESP.borders = false
			end
			c[key] = on
			if not on and off then off() end
			log_("ESP menu: " .. name .. (on and " on" or " off"))
		end,
	}
end
local function units_off(): ()
	ESP.units_clear()
	ESP.units_empty()
end
local ROWS = {
	{ name = "ALL ESP", value = function() return ESP.hidden and "OFF" or "ON" end, use = function() ESP.all(ESP.hidden, true) end },
	switch("POSITION", "xyz_esp"),
	switch("PROPS", "prop_esp"),
	{ name = "- RANGE", value = function() return string.format("%d M", ESP.prop_menu.range) end, step = function(more: boolean)
		local M = ESP.prop_menu
		local new = M.range
		if more then
			for _, s in ipairs(STEPS) do if s > M.range + 0.01 then new = s break end end
		else
			for k = #STEPS, 1, -1 do if STEPS[k] < M.range - 0.01 then new = STEPS[k] break end end
		end
		if new == M.range then return end
		M.range, M.now = new, true
		PROP.phase = nil -- a round that is under way still has the old one
		menu_keep()
	end },
	{ name = "- AUTO SCAN", value = function() return ESP.prop_menu.auto and "ON" or "OFF" end, use = function()
		ESP.prop_menu.auto = not ESP.prop_menu.auto
		menu_keep()
	end },
	{ name = "- SCAN NOW", value = function() return string.format("%d FOUND", #ESP.props) end, press = function() ESP.prop_menu.now, ESP.prop_menu.flash, PROP.phase = true, 0.4, nil end },
	switch("POLICE", "responding_unit_esp", false, units_off),
	switch("KILLS", "show_officer_count"),
	switch("HELI ROUTE", "zone_helicopter_path_esp"),
	switch("BANK CIRCLES", "redzone_esp", false, function() ESP.circles_clear() end),
	{ name = "BANK BORDERS", value = function() return (ESP.borders and not ESP.hidden) and "ON" or "OFF" end, use = function() if not ESP.hidden then ESP.borders = not ESP.borders end end },
	switch("BIG DOORS", "door_esp", true),
	switch("BIG CARDS", "card_esp", true),
	switch("BIG ROOMS", "room_esp", true),
	{ name = "SAVE TO LOG", press = function() xyz_write() end },
} :: { any }
-- does anything of the ESP have to be drawn? Away from the banks the whole drawing sleeps otherwise (ZED_DLC.luau)
function ESP.awake(): boolean
	return CFG.debug_esp == true and (ESP.prop_menu.open or not ESP.hidden and (CFG.prop_esp == true or CFG.xyz_esp == true))
end
function ESP.menu_tick(dt: number): () -- every frame, also while all of it is off
	local M = ESP.prop_menu
	for _ = 1, 10 do -- VISE takes 16 lines in a tick and drops the rest, so a long list goes out bit by bit
		local line = ESP.lines and table.remove(ESP.lines, 1)
		if not line then break end
		log_(line)
	end
	M.flash = math.max(0.0, (M.flash or 0.0) - dt)
	if CFG.esp_key ~= "" and SLOW.key_just(CFG.esp_key) then
		M.open, M.drawn = not M.open, false
		log_("ESP menu: " .. (M.open and "opened" or "closed"))
	end
	if not M.open then return end
	-- with Num Lock off Windows calls the numpad keys arrows
	if SLOW.key_just("NUMPAD8") or SLOW.key_just("UP") then M.row = (M.row - 2) % #ROWS + 1 end
	if SLOW.key_just("NUMPAD2") or SLOW.key_just("DOWN") then M.row = M.row % #ROWS + 1 end
	local less, more, press = SLOW.key_just("NUMPAD4") or SLOW.key_just("LEFT"), SLOW.key_just("NUMPAD6") or SLOW.key_just("RIGHT"), SLOW.key_just("NUMPAD5")
	local R = ROWS[M.row]
	if R.step then
		if less or more or press then R.step(not less) end
	elseif R.use then
		if less or more or press then R.use() end
	elseif (press or more) and R.press then R.press() end
end
local function menu_draw(Draw: any): ()
	local M = ESP.prop_menu
	local x, y, w, row = 30, 95, 250, 23 -- top left: the map is below, the position numbers under it
	local size = Draw.cap_size and Draw.cap_size(11, "condensed") or 16
	local WHITE, GREY, PINK, GREEN, RED = { 245, 245, 250, 1 }, { 170, 170, 185, 1 }, { 255, 130, 220, 1 }, { 110, 235, 140, 1 }, { 240, 110, 110, 1 }
	local function text(s: string, tx: number, ty: number, c: any, align: string): () Draw.text(s, tx, ty, { size = size, face = "condensed", capline = true, align = align, color = c }) end
	Draw.rect(x, y, w, 34 + #ROWS * row + 26, { 12, 12, 18, 0.9 })
	Draw.rect(x, y, w, 3, PINK)
	text("ESP", x + 12, y + 13, PINK, "left")
	for k, R in ipairs(ROWS) do
		local ry, on = y + 32 + (k - 1) * row, M.row == k
		if on then Draw.rect(x + 5, ry, w - 10, row - 2, { 255, 130, 220, (M.flash or 0.0) > 0.0 and 0.75 or 0.3 }) end
		text(R.name, x + 13, ry + 5, on and WHITE or GREY, "left")
		local v = R.value and R.value()
		if v then text(v, x + w - 13, ry + 5, v == "ON" and GREEN or v == "OFF" and RED or on and WHITE or GREY, "right") end
	end
	text("NUM 8 2 / 4 6 / 5", x + 13, y + 32 + #ROWS * row + 6, GREY, "left")
	if not M.drawn then
		M.drawn = true
		local okc, used = pcall(function() return (Draw :: any).count() end)
		log_("ESP menu: on the screen, pieces in this frame " .. tostring(okc and used))
	end
end
local function props_start(): ()
	menu_load()
	if not UI then return end
	UI.hud(function(_dt: number)
		if ESP.prop_menu.open and CFG.debug_esp == true and not SLOW.big_puzzle and not (UI.busy and UI.busy()) then menu_draw(UI.draw) end
	end)
	UI.hud(function(_dt: number)
		if #ESP.props == 0 or not ESP.here or CFG.prop_esp ~= true or CFG.debug_esp ~= true or ESP.hidden or SLOW.big_puzzle or (UI.busy and UI.busy()) then return end
		local Draw = UI.draw
		local okc, used = pcall(function() return (Draw :: any).count() end)
		local left = math.clamp(350 - (okc and type(used) == "number" and used or 250), 0, 200) -- what the others have left
		if left < 20 then ESP.prop_mid = nil return end
		local W, size = Draw.width(), Draw.cap_size and Draw.cap_size(11, "condensed") or 16
		local bx, by, seen, mid, best = buffer.create(4), buffer.create(4), {}, nil, 1e9
		for i, p in ipairs(ESP.props) do
			if i > 80 then break end
			local ok, vis = pcall(vise.native.call, TO_SCREEN[1], TO_SCREEN[2], p.x, p.y, p.z, bx, by)
			local u, w = buffer.readf32(bx, 0), buffer.readf32(by, 0)
			if ok and vis == true and u > 0.02 and u < 0.98 and w > 0.03 and w < 0.95 then
				local s = { p = p, x = u * W, y = w * 1080 }
				seen[#seen + 1] = s
				local off = (s.x - W / 2) ^ 2 + (s.y - 540) ^ 2
				if off < best then mid, best = s, off end
			end
		end
		local ORANGE, PINK, WHITE = { 255, 150, 60, 1 }, { 255, 130, 220, 1 }, { 235, 235, 240, 1 }
		local function text(str: string, x: number, y: number, c: any): boolean
			local cost = #string.gsub(str, " ", "")
			if cost > left then return false end
			left -= cost
			Draw.text(str, x, y, { size = size, face = "condensed", capline = true, align = "center", color = c })
			return true
		end
		local function dot(s: any, r: number): ()
			left -= 1
			Draw.shape("circle", s.x - r, s.y - r, r * 2, r * 2, s.p.ours and ORANGE or PINK)
		end
		ESP.prop_mid = mid and mid.p or nil
		if mid then -- all about the one in the middle
			local p = mid.p
			local r, f, u = prop_offset(p)
			dot(mid, 5)
			text(p.name or "NAME NOT KNOWN", mid.x, mid.y + 12, p.ours and ORANGE or PINK)
			text("ID " .. p.id, mid.x, mid.y + 28, WHITE)
			text(string.format("OFF %.2f %.2f %.2f", r, f, u), mid.x, mid.y + 44, WHITE)
			text(string.format("%.2f %.2f %.2f%s", p.x, p.y, p.z, p.h and string.format(" H %.2f", p.h) or ""), mid.x, mid.y + 60, WHITE)
		end
		for _, s in ipairs(seen) do if s ~= mid and left > 0 then dot(s, 3) end end
		local boxes = mid and { { mid.x, mid.y + 36, 60 } } or {}
		for _, s in ipairs(seen) do -- the others, nearest first, where there is room
			if s ~= mid then
				local free = true
				for _, b in boxes do if math.abs(b[1] - s.x) < 170 and math.abs(b[2] - (s.y + 14)) < b[3] then free = false end end
				if free then
					if not text(string.format("%s %.1fm", s.p.name and string.gsub(s.p.name, "^prop_am_", "") or s.p.id, dist(ESP.here.x, ESP.here.y, ESP.here.z, s.p.x, s.p.y, s.p.z)), s.x, s.y + 8, s.p.ours and ORANGE or PINK) then break end
					boxes[#boxes + 1] = { s.x, s.y + 14, 18 }
				end
			end
		end
	end)
end

-- ===== 3. THE SMALL BANKS: borders, circles on the map =====
-- debug overlay: every boundary around the nearest vault, drawn as dotted outlines (CFG.debug_key)
function ESP.overlay(nearest_vault: any): ()
	xyz_start(nearest_vault)
	props_start()
	vise.on_tick(function(dt: number)
		xyz_tick(dt)
		if CFG.debug_esp == true then ESP.menu_tick(dt or 0.0) end
		if CFG.debug_esp == true and SLOW.key_just(CFG.debug_key) then
			ESP.borders = not ESP.borders
			log_("boundary overlay " .. (ESP.borders and "on" or "off"))
			if SLOW.page then SLOW.page:set_toggle("debug_overlay", ESP.borders) end
			SLOW.save_settings()
		end
	end)
	if UI then
		UI.hud(function(dt: number)
			local f = SLOW.ease("overlay", ESP.borders == true and CFG.debug_esp == true and not ESP.hidden, dt)
			if f <= 0 then return end
			local Draw = UI.draw
			local cx, cy, cz = nat(N.CAM_COORD)
			local rx, _, rz = nat(N.CAM_ROT, 2)
			local at = SLOW.at
			if type(cx) ~= "number" or type(rx) ~= "number" or not at then return end
			if math.abs(rx) > 6.3 or math.abs(rz) > 6.3 then rx, rz = math.rad(rx), math.rad(rz) end
			local v = nearest_vault(at.x, at.y, at.z, 200.0)
			if not v then return end
			local fov = 50
			local focal = 540 / math.tan(math.rad(fov) / 2)
			local W = Draw.width()
			local sx, cxr, sr, cr = math.sin(rx), math.cos(rx), math.sin(rz), math.cos(rz)
			local budget = 180
			local function dot(x: number, y: number, z: number, c: any, s: number?)
				local dx, dy, dz = x - cx, y - cy, z - cz
				local depth = -dx * sr * cxr + dy * cr * cxr + dz * sx
				if depth < 0.2 then return end
				local px = W / 2 + (dx * cr + dy * sr) / depth * focal
				local py = 540 - (dx * sr * sx - dy * cr * sx + dz * cxr) / depth * focal
				if px < 0 or px > W or py < 0 or py > 1080 then return end
				local d = s or 5
				if budget <= 0 then return end
				budget -= 1
				Draw.shape("circle", px - d / 2, py - d / 2, d, d, c)
			end
			local function line(x1, y1, z1, x2, y2, z2, c, s: number?)
				local n = math.clamp(math.ceil(dist(x1, y1, z1, x2, y2, z2)), 2, 6)
				for i = 0, n do
					local t = i / n
					dot(x1 + (x2 - x1) * t, y1 + (y2 - y1) * t, z1 + (z2 - z1) * t, c, s)
				end
			end
			local function ring(o, r: number, c)
				local n = 16
				for i = 1, n do
					local a = i / n * math.pi * 2
					dot(o.x + math.cos(a) * r, o.y + math.sin(a) * r, o.z - 0.9, c)
				end
			end
			local GREEN, YELLOW, ORANGE = { 60, 255, 90, f }, { 255, 230, 40, f }, { 255, 140, 30, f }
			local CYAN, RED, PURPLE = { 40, 220, 255, f }, { 255, 50, 50, f }, { 200, 90, 255, f }
			local WHITE = { 255, 255, 255, f }

			-- VAULT box: same math as SLOW.in_box
			local h = type(v.door.h) == "number" and v.door.h or 0
			local fx, fy, ux, uy = -math.sin(h), math.cos(h), math.cos(h), math.sin(h)
			local back, front = CFG.protect_start, CFG.protect_start + CFG.protect_depth
			local lo, hi = CFG.protect_side - CFG.protect_width / 2, CFG.protect_side + CFG.protect_width / 2
			local q = {}
			local bx, by, bz = SLOW.center(v, "box")
			for i, k in { { back, lo }, { front, lo }, { front, hi }, { back, hi } } do
				q[i] = { x = bx + fx * k[1] + ux * k[2], y = by + fy * k[1] + uy * k[2] }
			end
			local low, high = bz - 0.9, bz + 2.0
			for i = 1, 4 do
				local a, b = q[i], q[i % 4 + 1]
				line(a.x, a.y, low, b.x, b.y, low, GREEN)
				line(a.x, a.y, high, b.x, b.y, high, GREEN)
				line(a.x, a.y, low, a.x, a.y, high, GREEN)
			end

			ring(SLOW.spot(v, "door"), CFG.door_radius, YELLOW)
			ring(SLOW.spot(v, "cancel"), CFG.cancel_radius, ORANGE)
			if v.pc then ring(SLOW.spot(v, "pc"), CFG.pc_radius, CYAN) end
			ring(SLOW.spot(v, "leave"), CFG.leave_radius, PURPLE)
			-- red and white use the same points: a wide red band first, a thin white line on top of it
			if v.area and #v.area >= 3 then
				for pass = 2, 2 do
					for i = 1, #v.area do
						local a, b = v.area[i], v.area[i % #v.area + 1]
						line(a.x, a.y, a.z - 0.9, b.x, b.y, b.z - 0.9, pass == 1 and RED or WHITE, pass == 1 and 12 or 4)
					end
				end
			else
				ring(SLOW.spot(v, "bank"), CFG.bank_radius, RED)
			end

			local d = dist(at.x, at.y, at.z, v.door.x, v.door.y, v.door.z)
			local function yes(b: boolean): string return b and "  [INSIDE]" or "" end
			local rows = {
				{ GREEN, "VAULT" .. yes(SLOW.in_box(v, at.x, at.y, at.z)) },
				{ YELLOW, "DRILL" .. yes(SLOW.to(v, "door", at.x, at.y, at.z) <= CFG.door_radius) },
				{ ORANGE, "CANCEL" .. yes(SLOW.to(v, "cancel", at.x, at.y, at.z) <= CFG.cancel_radius) },
				{ CYAN, "PC" },
				{ PURPLE, "LEAVE" .. yes(SLOW.to(v, "leave", at.x, at.y, at.z) <= CFG.leave_radius) },
				{ WHITE, "BANK" .. yes(SLOW.in_bank(v, at.x, at.y, at.z)) },
				{ WHITE, string.format("%.1f m", d) },
			}
			local size = Draw.cap_size and Draw.cap_size(14, "condensed") or 20
			for i, r in rows do
				local o = { size = size, face = "condensed", capline = true, color = r[1] }
				local y = 300 + (i - 1) * 26
				Draw.text(r[2], 30, y, o)
			end
		end)
	end
end
function ESP.circles_clear()
	if not ESP.circle_ids then return end
	for idx, id in pairs(ESP.circle_ids) do
		DeathSquad.blip_away(id) -- asked again until it is gone
		ESP.circle_ids[idx] = nil
	end
end
function ESP.circles()
	if not CFG.redzone_esp then
		-- Once cleared, avoid even the cleanup call on every gameplay tick.
		if ESP.circle_ids and next(ESP.circle_ids) ~= nil then ESP.circles_clear() end
		return
	end
	ESP.circle_ids = ESP.circle_ids or {}
	for i = 1, #VAULTS do
		if not ESP.circle_ids[i] then
			local cx, cy, cz, r = SLOW.redzone_coords(i)
			local ok, id = pcall(vise.native.call, "MAP::BLIP_ADD_FOR_RADIUS", "u32,v3,f32,b->i32", LOOK.zone_style, cx, cy, cz, r, false)
			if ok and type(id) == "number" and id ~= 0 then
				ESP.circle_ids[i] = id
			end
		end
	end
end

-- ===== 4. THE BIG BANK: doors, rooms, cards =====
-- E = what ZED_BigAdapter.luau hands to every part of the Big One. SLOW, CFG and N are the big bank's OWN tables in here, not the ones above.
function ESP.big_one(E: any): ()
local CFG, LOGN, N, SLOW = E.CFG, E.LOGN, E.N, E.SLOW
if not ESP.big_cfg then
	ESP.big_cfg = CFG
	if ESP.hidden then turn(CFG, BIG_SWITCHES, false) end
end
local dist, log_, nat = E.dist, E.log_, E.nat

-- Door ESP (big_one.door_esp): EVERY known door of the Big One, not only the card doors.
--   D1..D25 = the heist doors, X1..X77 = the other doors of the building: the names in big_one.doors (settings file);
--   V1 = the basement vault; X78.. = any further door the scan finds in the game's own door registry (see ESP.scan_*).
-- LOCKED / UNLOCKED / OPEN is read live from the game. "offset" = middle of the real door object minus its mark in heist_marks.
ESP.DOORS = { list = {}, all = nil, by = {}, models = {}, kind = 0, wait = 0, extra = 0, passes = 0 } :: any
function ESP.door_near(x: number, y: number): boolean
	return (x + 966) ^ 2 + (y + 1242) ^ 2 < 6400
end
function ESP.doors_build(): ()
	local D = ESP.DOORS
	D.all = {}
	local ok, marks = SLOW.heist_data("heist_marks")
	if not ok or type(marks) ~= "table" then marks = {} end
	local number = {}
	for n, d in (type(CFG.doors) == "table" and CFG.doors or {}) do if type(d) == "table" and d.id then number[d.id] = n end end
	local free = 0
	for _, n in number do free = math.max(free, n) end
	local function add(id: string, name: string, m: any, kind: string): any
		local rec = { id = id, name = name, m = m, kind = kind }
		D.all[#D.all + 1], D.by[id] = rec, rec
		return rec
	end
	for _, m in marks do
		if type(m) == "table" and m.kind == "door_obj" and type(m.x) == "number" and type(m.door_id) == "string"
			and #m.door_id > 3 and m.door_id ~= "0x0000000000000000" and not D.by[m.door_id] then
			if type(m.model) == "string" and #m.model > 3 then D.models[string.upper(string.sub(m.model, 3))] = true end
			local n = number[m.door_id]
			if not n then free += 1 n = free end
			local r = SLOW.door_listed(m.door_id)
			SLOW.door_mark(m)
			add(m.door_id, r and type(r.name) == "string" and r.name or "D" .. n, m, r and not SLOW.door_modded(r) and "game" or SLOW.CARD_NAME[m.role or ""] and "card" or "free")
		end
	end
	for _, m in SLOW.door_own(marks) do
		local r = SLOW.door_listed(m.door_id)
		add(m.door_id, r and type(r.name) == "string" and r.name or "D" .. (number[m.door_id] or 0), m, "card")
	end
	for _, m in marks do
		if type(m) == "table" and m.kind == "s6_charge" and type(m.x) == "number" then
			D.models["35B017BFD2270403"] = true
			add(SLOW.BANG.id, "V1", { x = m.x, y = m.y, z = m.z, h = m.h, model = "0x35B017BFD2270403" }, "vault")
			break
		end
	end
	-- modded = false: the door stays the way the game has it, the ESP only shows it
	for _, d in (type(CFG.doors) == "table" and CFG.doors or {}) do
		if type(d) == "table" and not SLOW.door_modded(d) and type(d.id) == "string" and not D.by[d.id] and type(d.x) == "number" and type(d.y) == "number" and type(d.z) == "number" then
			add(d.id, type(d.name) == "string" and d.name or "X", { x = d.x, y = d.y, z = d.z, h = tonumber(d.h) or 0.0, center = true }, "game")
		end
	end
end
-- What opens the door while it is locked. Kicking is the game's own action on any locked card door; the vault only takes the charge.
function ESP.door_opens(rec: any): (string, boolean)
	if rec.kind == "vault" then return "CHARGE ONLY", false end
	if rec.kind == "new" then return ESP.door_kickable(rec.flags) and "KICK / NOT IN LIST" or "SEALED / NOT IN LIST", false end
	if rec.kind == "game" then -- second value: can it be opened without a card (orange instead of red in the ESP)
		local kick = SLOW.door_rule(rec.id).kick ~= false
		return kick and "KICK" or "SEALED", kick
	end
	if rec.kind ~= "card" then return "NO KEY", false end
	local r, how = SLOW.door_rule(rec.id), {}
	if r.button then
		local asks = r.locked ~= false and r.keycard ~= false and not SLOW.cards.open[rec.id]
		return asks and (rec.m.role == "any" and "ANY CARD" or rec.m.role == "card2" and "SERVER CARD" or "SEC CARD") .. " AT THE SWITCH" or "THE GAME'S SWITCH", not asks
	end
	if SLOW.door_words(r) then
		local open = string.upper(SLOW.door_words(r))
		if not SLOW.door_need(r) or SLOW.cards.open[rec.id] then return "PROMPT: " .. open, true end
		return (r.keycard ~= false and (rec.m.role == "any" and "ANY CARD" or rec.m.role == "card2" and "SERVER CARD" or "SEC CARD") or "LOCKED") .. ", THEN " .. open, r.snap_gun ~= false or r.kick ~= false
	end
	if r.keycard ~= false then how[#how + 1] = rec.m.role == "any" and "ANY CARD" or rec.m.role == "card2" and "SERVER CARD" or "SEC CARD" end
	if r.snap_gun ~= false then how[#how + 1] = "SNAP" end
	if r.kick ~= false then how[#how + 1] = "KICK" end
	if SLOW.door_rams(r) then how[#how + 1] = "RAM" end
	if #how == 0 then how[1] = "NOTHING" end
	return table.concat(how, " / "), r.snap_gun ~= false or r.kick ~= false or SLOW.door_rams(r)
end
-- Ties a door object to its line: same model as the line says, and it stands at the line's place. The game is not asked which door it is: that call
-- (OBJECT::_GET_DOOR_FROM_ENTITY) can end the game when the object is no door, or one that is just being taken away.
function ESP.door_claim(e: any, rec: any): ()
	if e == nil or not vise.native.handle_valid(e) then return end
	local m = rec.m
	local model = tostring(nat(N.GET_ENTITY_MODEL, e))
	if type(m.model) ~= "string" or string.upper(model) ~= string.upper(m.model) then return end
	local x, y, z = nat(N.GET_ENTITY_COORDS, e, true)
	if type(x) ~= "number" or math.abs(z - m.z) > 2.0 or (x - m.x) ^ 2 + (y - m.y) ^ 2 > 6.8 then return end
	for _, o in ESP.DOORS.all do -- two doors of one model side by side: whose place is nearer gets it
		if o ~= rec and type(o.m.model) == "string" and string.upper(o.m.model) == string.upper(m.model) and math.abs(o.m.z - m.z) < 1.0 then
			local function off(q: any): number return (x - q.x + math.sin(tonumber(q.h) or 0.0) * 0.9) ^ 2 + (y - q.y - math.cos(tonumber(q.h) or 0.0) * 0.9) ^ 2 end
			if o.e == e or not o.e and off(o.m) < off(m) then return end
		end
	end
	ESP.door_bind(rec, e, model)
end
-- Remembers the object of a door and where the middle of its model is.
function ESP.door_bind(rec: any, e: any, model: string): ()
	if rec.e ~= e then
		rec.e, rec.model = e, model
		local lo, hi = buffer.create(32), buffer.create(32)
		if pcall(vise.native.call, "0x2FAB58182347222A", "u64,buf,buf->", model, lo, hi) then
			rec.lo = { buffer.readf32(lo, 0), buffer.readf32(lo, 4), buffer.readf32(lo, 8) }
			rec.hi = { buffer.readf32(hi, 0), buffer.readf32(hi, 4), buffer.readf32(hi, 8) }
			rec.mid = { (buffer.readf32(lo, 0) + buffer.readf32(hi, 0)) / 2, (buffer.readf32(lo, 4) + buffer.readf32(hi, 4)) / 2,
				(buffer.readf32(lo, 8) + buffer.readf32(hi, 8)) / 2 }
		end
	end
	-- compare the handle point of the settings list with the real door model
	if rec.lo and not rec.told and rec.kind ~= "vault" then
		rec.told = true
		local r = SLOW.door_listed(rec.id)
		local hx = math.abs(rec.lo[1]) > math.abs(rec.hi[1]) and rec.lo[1] + 0.1 or rec.hi[1] - 0.1
		local wx, wy, wz = nat(N.OFFSET_IN_WORLD, e, hx, (rec.lo[2] + rec.hi[2]) / 2, rec.lo[3] + 1.0)
		local g = r and r.handle
		if type(wx) == "number" and type(wy) == "number" and type(wz) == "number" and math.abs(tonumber(nat(N.DOOR_GET_RATIO, rec.id)) or 0.0) < 0.02
			and not (type(g) == "table" and dist(wx, wy, wz, tonumber(g[1]) or 0, tonumber(g[2]) or 0, tonumber(g[3]) or 0) < 0.15) then
			LOGN.n = 0
			log_(string.format("doors: handle of %s: the door model puts it at { %.2f, %.2f, %.2f }", tostring(rec.name), wx, wy, wz))
		end
	end
end
-- One listed door every 6 frames: its model next to its mark, else what the ray from the mark hits (the 45 m bulk scan matched none).
function ESP.doors_find(ped, x: number, y: number, z: number): ()
	local D = ESP.DOORS
	if SLOW.FR.n % 6 ~= 0 then return end
	for _ = 1, #D.all do
		D.next = (D.next or 0) % #D.all + 1
		local rec = D.all[D.next]
		local m = rec.m
		if not rec.e and type(m.model) == "string" and #m.model > 3 and dist(x, y, z, m.x, m.y, m.z) < 45.0 then
			ESP.door_claim(Props.near(m.x, m.y, m.z, 2.6, m.model), rec)
			if not rec.e then
				local h = tonumber(m.h) or 0.0
				ESP.door_claim((SLOW.ray(ped, m.x, m.y, m.z + 0.3, m.x - math.sin(h) * 4, m.y + math.cos(h) * 4, m.z + 0.3)), rec)
			end
			return
		end
	end
end
-- DOOR SCAN. Every door of the map stands in one registry of the game (VISE docs, re-deep/world-doors-1.0.2.1.md): door id ->
-- record with the lock flags and the object. It is only READ here, with vise.memory; no door native is called on unknown objects.
-- Layout of build 1.0.2.1: count block at image+0x7C22880, object pool pointer at image+0xABBE2E8.
ESP.SCAN = { wait = 60 } :: any
function ESP.door_kickable(flags: number?): boolean
	-- all of 0x10C0 must be set: kickable doors read 0x..1FC3 far away and 0x..10C3 close by. A single stray bit (0x01000201) is not enough.
	return flags ~= nil and bit32.band(flags, 0x10C0) == 0x10C0
end
function ESP.mem(at: number, size: number): any
	local ok, b = pcall((vise :: any).memory.read, at, size)
	return ok and b or nil
end
function ESP.mem_ptr(b: any, off: number): number
	return buffer.readu32(b, off + 4) * 4294967296 + buffer.readu32(b, off)
end
-- Starts one pass around a point. by_key = the player asked for it: every door in the sphere is written to the log.
function ESP.scan_start(x: number, y: number, z: number, radius: number, by_key: boolean): boolean
	local R = ESP.SCAN
	if R.off then return false end
	if not R.base then
		local ok, v = pcall(vise.native.call, "VISE::_GAME_IMAGE_BASE", "->u64")
		R.base = ok and type((vise :: any).memory) == "table" and tonumber(v) or nil
	end
	local head = R.base and ESP.mem(R.base + 0x7C22880, 16)
	local pool = R.base and ESP.mem(R.base + 0xABBE2E8, 8)
	local groups, count = head and buffer.readu32(head, 0) or 0, head and buffer.readu32(head, 4) or 0
	local first = head and ESP.mem_ptr(head, 8) or 0
	local ph = pool and ESP.mem(ESP.mem_ptr(pool, 0), 0x38)
	if groups < 1 or groups > 65536 or bit32.band(groups, groups - 1) ~= 0 or count > groups * 16 or first < 65536 or not ph then
		R.off = true
		LOGN.n = 0
		log_(string.format("doors: SCAN UNAVAILABLE in this game / VISE build (image base %s, %d groups, %d doors)", tostring(R.base), groups, count))
		return false
	end
	R.items, R.stride, R.cap = ESP.mem_ptr(ph, 0), buffer.readu32(ph, 8), buffer.readu32(ph, 12)
	R.slots, R.mask = ESP.mem_ptr(ph, 0x28), buffer.readu32(ph, 0x30)
	local list = {}
	for g = 0, groups - 1, 15 do
		local n = math.min(15, groups - g)
		local b = ESP.mem(first + g * 0x110, n * 0x110)
		if b then
			for k = 0, n - 1 do
				for i = 0, 15 do
					local ctrl, at = buffer.readu8(b, k * 0x110 + i), k * 0x110 + 16 + i * 16
					local lo = buffer.readu32(b, at)
					if ctrl < 128 and ctrl == bit32.band(lo, 0x7F) then
						list[#list + 1] = { lo = lo, hi = buffer.readu32(b, at + 4), rec = ESP.mem_ptr(b, at + 8) }
					end
				end
			end
		end
	end
	R.list, R.at, R.hits, R.key = list, 0, {}, by_key
	R.x, R.y, R.z, R.r = x, y, z, radius
	return true
end
function ESP.scan_step(ped, x: number, y: number, z: number): ()
	local R, D = ESP.SCAN, ESP.DOORS
	-- one waiting door per frame: find its object, then its middle, heading and (new doors) the line for the settings file
	local rec = R.queue and table.remove(R.queue)
	if rec then ESP.scan_bind(rec) end
	if not R.list then
		if R.off or CFG.door_scan_auto == false then return end
		R.wait -= 1
		if R.wait > 0 then return end
		R.wait = 300
		if CFG.door_scan_auto ~= false and ESP.door_near(x, y) then ESP.scan_start(x, y, z, tonumber(CFG.door_esp_range) or 80.0, false) end
		return
	end
	for _ = 1, 120 do
		if R.at >= #R.list then break end
		R.at += 1
		local d = R.list[R.at]
		local b = d.rec > 65536 and ESP.mem(d.rec, 0x38)
		if b and buffer.readu32(b, 0x10) == d.lo and buffer.readu32(b, 0x14) == d.hi then
			local h = buffer.readu32(b, 0x2C)
			local idx = bit32.band(h, 0x1FFFF)
			local slot = idx < R.cap and ESP.mem(R.slots + idx * 4, 4)
			local word = slot and buffer.readu32(slot, 0) or 0
			if slot and bit32.band(word, R.mask) == R.mask and bit32.band(word, 0x07FE0000) == bit32.band(h, 0xFFFE0000) then
				local o = ESP.mem(R.items + idx * R.stride, 0x80)
				if o and buffer.readu8(o, 0x30) == 4 then
					local ox = buffer.readf32(o, 0x70) + 32.0 * buffer.readi16(o, 0x7C)
					local oy = buffer.readf32(o, 0x74) + 32.0 * buffer.readi16(o, 0x7E)
					local oz = buffer.readf32(o, 0x78)
					if dist(R.x, R.y, R.z, ox, oy, oz) <= R.r then
						R.hits[#R.hits + 1] = { id = string.format("0x%08X%08X", d.hi, d.lo), x = ox, y = oy, z = oz, flags = buffer.readu32(b, 0x34) }
					end
				end
			end
		end
	end
	if R.at < #R.list then return end
	-- pass finished
	local total, new, known = #R.list, 0, 0
	R.list = nil
	R.queue = R.queue or {}
	if not R.names then
		local ok, had = pcall(vise.storage.get, "zed_big_door_names")
		R.names = ok and type(had) == "table" and had or {}
	end
	local top = 0
	for _, n in R.names do top = math.max(top, tonumber(n) or 0) end
	for _, d in (type(CFG.doors) == "table" and CFG.doors or {}) do
		if type(d) == "table" and type(d.name) == "string" then top = math.max(top, tonumber(string.match(d.name, "^X(%d+)$")) or 0) end
	end
	local saved = false
	for _, hit in R.hits do
		local r = D.by[hit.id]
		if not r and (R.key or (hit.x + 966) ^ 2 + (hit.y + 1242) ^ 2 < 2500) then
			if not R.names[hit.id] then top += 1 R.names[hit.id] = top saved = true end
			r = { id = hit.id, name = "X" .. tostring(R.names[hit.id]), kind = "new", fresh = true, m = { x = hit.x, y = hit.y, z = hit.z + 1.0, h = 0.0, center = true } }
			D.all[#D.all + 1], D.by[hit.id] = r, r
			D.extra += 1
			new += 1
		end
		if r then
			known += 1
			r.flags, r.ox, r.oy, r.oz = hit.flags, hit.x, hit.y, hit.z
			if R.key then r.report = true end
			if (not r.e or r.report) and not table.find(R.queue, r) then table.insert(R.queue, r) end
		end
	end
	if saved then pcall(vise.storage.set, "zed_big_door_names", R.names) end
	D.passes += 1
	if R.key or new > 0 then
		LOGN.n = 0
		log_(string.format("doors: SCAN of %.0f m around %.1f, %.1f, %.1f: %d door(s), %d new (the game knows %d on the map)", R.r, R.x, R.y, R.z, #R.hits, new, total))
	end
	if R.key then Notice.show("doors_scanned", #R.hits, R.r, new) end
end
function ESP.scan_bind(rec: any): ()
	local ok, e = pcall(vise.native.call, "VISE::_POOL_FIND_NEAREST", "i32,f32,f32,f32,f32->h", 2, rec.ox, rec.oy, rec.oz, 0.1)
	if ok and e ~= nil and vise.native.handle_valid(e) then
		ESP.door_bind(rec, e, tostring(nat(N.GET_ENTITY_MODEL, e)))
		if rec.m.center and rec.kind == "new" then
			local mid = rec.mid or { 0.0, 0.0, 1.0 }
			local cx, cy, cz = nat(N.OFFSET_IN_WORLD, e, mid[1], mid[2], mid[3])
			if type(cx) == "number" and type(cy) == "number" and type(cz) == "number" then rec.m.x, rec.m.y, rec.m.z = cx, cy, cz end
			rec.m.h = tonumber(nat(N.GET_ENTITY_HEADING, e)) or 0.0
		end
	end
	if not rec.fresh and not rec.report then return end
	local listed = SLOW.door_listed(rec.id) ~= nil or rec.kind == "vault"
	local locked = bit32.band(rec.flags or 0, 1) == 1
	LOGN.n = 0
	if listed then
		log_(string.format("doors: scan: %s already in the list, id %s, %s, flags 0x%08X, at %.2f, %.2f, %.2f", rec.name, rec.id, locked and "locked" or "unlocked", rec.flags or 0, rec.ox, rec.oy, rec.oz))
	else
		log_(string.format('doors: scan: NEW, paste into big_one.doors: { id = "%s", name = "%s", modded = false, locked = %s, keycard = true, card = 1, snap_gun = true, kick = %s, rammable = false, alarm = false, x = %.3f, y = %.3f, z = %.3f, h = %.4f },',
			rec.id, rec.name, tostring(locked), tostring(not locked or ESP.door_kickable(rec.flags)), rec.m.x, rec.m.y, rec.m.z, rec.m.h))
		log_(string.format("doors: scan: %s flags 0x%08X, model %s", rec.name, rec.flags or 0, tostring(rec.model)))
	end
	rec.fresh, rec.report = nil, nil
end
function ESP.doors_fill(x: number, y: number, z: number): ()
	local C, D = SLOW.cards, ESP.DOORS
	D.on = CFG.door_esp == true
	if not D.on then D.list = {} return end
	if not D.all then ESP.doors_build() end
	local list, range = {}, tonumber(CFG.door_esp_range) or 80.0
	D.detail = tonumber(CFG.door_esp_label_range) or 12.0
	D.fills = (D.fills or 0) + 1
	for n, rec in D.all do
		local m = rec.m
		local gap = dist(x, y, z, m.x, m.y, m.z)
		if gap >= range or (CFG.door_esp_same_floor == true and math.abs(z - m.z) > 2.5) then
			rec.row = nil
		elseif rec.row and gap > 20.0 and (D.fills + n) % 4 ~= 0 then
			rec.row.d = dist(x, y, z, rec.row.x, rec.row.y, rec.row.z - 0.65)
			list[#list + 1] = rec.row
		else
			local h = tonumber(m.h) or 0.0
			local wx, wy, wz = m.x - math.sin(h) * 0.9, m.y + math.cos(h) * 0.9, m.z + 0.2
			if m.center then wx, wy, wz = m.x, m.y, m.z end
			if rec.e and not (vise.native.handle_valid(rec.e) and nat(N.ENTITY_EXISTS, rec.e) == true) then rec.e = nil end
			if rec.e then
				local mid = rec.mid or { 0.0, 0.0, 1.0 }
				local ox, oy, oz = nat(N.OFFSET_IN_WORLD, rec.e, mid[1], mid[2], mid[3])
				if type(ox) == "number" and type(oy) == "number" and type(oz) == "number" then
					wx, wy, wz = ox, oy, oz
					-- the offset is measured once, while the door still hangs shut
					rec.off = rec.off or { ox - m.x, oy - m.y, oz - m.z }
				end
			end
			local locked = nat(N.DOOR_IS_LOCKED, rec.id) == true
			local ratio = math.abs(tonumber(nat(N.DOOR_GET_RATIO, rec.id)) or 0.0)
			if rec.kind == "vault" then locked = ratio <= 0.08 end -- its lock flag reads "unlocked" while it is shut; only the charge moves it
			local state = ratio > 0.08 and "OPEN" or locked and "LOCKED" or "UNLOCKED"
			local opens, snap = ESP.door_opens(rec)
			local kicked = rec.kind == "card" and C.forced and C.forced[rec.id] == true and SLOW.door_rule(rec.id).locked ~= false
			if kicked then state = state .. " KICKED" end
			local d = dist(x, y, z, wx, wy, wz)
			local off = rec.off
			list[#list + 1] = { x = wx, y = wy, z = wz + 0.65, d = d, -- above the handle, clear of the prompts
				 open = not (locked and ratio <= 0.08), snap = snap,
				name = rec.name, text = rec.name .. " " .. state, line2 = (locked or rec.kind == "card") and opens or rec.kind == "new" and "NOT IN LIST" or "FREE",
				line3 = string.format("%.1f %.1f %.1f", wx, wy, wz),
				line4 = off and string.format("OFF %.1f %.1f %.1f", off[1], off[2], off[3]) or "OFF ?" }
			rec.row = list[#list]
			-- one full line per door in the log, again only when its state changes (not for the doors the mod leaves alone)
			local mark_state = tostring(locked) .. tostring(kicked == true) .. tostring(rec.off ~= nil)
			if rec.kind ~= "game" and rec.logged ~= mark_state and (rec.e or D.passes > 1) then
				rec.logged = mark_state
				LOGN.n = 0
				log_(string.format("doors: %s id %s %s | opens with: %s | mark %.2f, %.2f, %.2f heading %.2f | door %.2f, %.2f, %.2f | offset %s | object %s", rec.name, rec.id, state,
					list[#list].line2, m.x, m.y, m.z, h, wx, wy, wz, off and string.format("%.2f, %.2f, %.2f", off[1], off[2], off[3]) or "unknown",
					rec.e and tostring(rec.model) or "not matched yet"))
			end
		end
	end
	table.sort(list, function(a, b) return a.d < b.d end)
	D.list = list
end
-- BOUNDARY ESP (big_one.room_esp): the outline of every room the guards go by, as dots on the floor in the colour of its kind, plus the police
-- red zone around the bank. The dots stand 12 cm inside their room, so two rooms sharing a wall show two lines. Drawn by
-- ESP.start; here only the nearest dots are picked, four times a second.
ESP.ROOMS = { list = {}, labels = {}, on = false } :: any
function ESP.room_list(): any return SLOW.room_load() end -- for the xyz ESP
function ESP.rooms_build(): ()
	local R = ESP.ROOMS
	R.all = {}
	local function row(kind: string, z: number, pts: any, gap: number, inset: number): ()
		local area = 0.0
		for i, a in pts do
			local b = pts[i % #pts + 1]
			area += a.x * b.y - b.x * a.y
		end
		local s = area >= 0 and 1 or -1 -- which side of an edge is inside
		local dots = {}
		for i, a in pts do
			local b = pts[i % #pts + 1]
			local dx, dy = b.x - a.x, b.y - a.y
			local len = math.sqrt(dx * dx + dy * dy)
			local n = math.max(1, math.floor(len / gap + 0.5))
			for k = 0, len > 0.05 and n - 1 or -1 do
				local t = (k + 0.5) / n
				dots[#dots + 1] = { x = a.x + dx * t - dy / len * s * inset, y = a.y + dy * t + dx / len * s * inset, z = (a.z or z) + ((b.z or z) - (a.z or z)) * t - 0.9, kind = kind }
			end
		end
		R.all[#R.all + 1] = { kind = kind, z = z, dots = dots }
	end
	for _, r in SLOW.room_load() do
		if #r.pts >= 3 then row(r.kind, r.z, r.pts, 0.8, 0.12) end
	end
	local ring = {}
	for i = 1, 48 do ring[i] = { x = -960.6 + 45.0 * math.cos(i / 24 * math.pi), y = -1241.0 + 45.0 * math.sin(i / 24 * math.pi) } end
	row("redzone", 5.6, ring, 3.0, 0.0)
end
-- CARD FINDER (big_one.card_esp): the cards she still needs and the computer that writes the blank one, with distance and floor.
function ESP.card_goals(x: number, y: number, z: number): any
	local C, out = SLOW.cards, {}
	if CFG.card_esp ~= true or SLOW.REST.closed then return out end
	for _, m in C.list or {} do
		local role = SLOW.CARD_KIND[m.kind]
		if role and not C.have[role] and not (role == "blank" and C.have.card2) then
			out[#out + 1] = { x = m.x, y = m.y, z = m.z + 0.25, name = SLOW.CARD_NAME[role], text = SLOW.where_text(x, y, z, m) }
		end
	end
	if C.office and C.have.blank and not C.have.card2 then
		out[#out + 1] = { x = C.office.x, y = C.office.y, z = C.office.z + 0.3, name = "CARD WRITER", text = SLOW.where_text(x, y, z, C.office) }
	end
	return out
end
function ESP.rooms_fill(x: number, y: number, z: number): ()
	local R = ESP.ROOMS
	R.items = (x + 960.6) ^ 2 + (y + 1241.0) ^ 2 < 3600.0 and ESP.card_goals(x, y, z) or {}
	R.on = CFG.room_esp == true
	if not R.on then R.list, R.labels = {}, {} return end
	if not R.all then ESP.rooms_build() end
	local range = tonumber(CFG.room_esp_range) or 25.0
	local list, labels = {}, {}
	for _, r in R.all do
		if math.abs(z - r.z) < 2.6 or r.kind == "redzone" then
			local reach = r.kind == "redzone" and 60.0 or range
			local near = nil
			for _, d in r.dots do
				local gap = math.sqrt((d.x - x) ^ 2 + (d.y - y) ^ 2)
				if gap < reach then
					d.d = gap
					list[#list + 1] = d
					if not near or gap < near.d then near = d end
				end
			end
			if near and near.d < 14.0 then labels[#labels + 1] = { x = near.x, y = near.y, z = near.z + 1.0, d = near.d, kind = r.kind, name = r.kind == "redzone" and "Red zone" or SLOW.ROOM_NAME[r.kind] } end
		end
	end
	table.sort(list, function(a, b) return a.d < b.d end)
	table.sort(labels, function(a, b) return a.d < b.d end)
	R.list, R.labels = list, labels
	local here = SLOW.room_near(x, y, z)
	local free = NPC.eye_zone(x, y, z)
	R.here, R.free = here and here.kind or nil, free
	R.name = here and SLOW.ROOM_NAME[here.kind] or "No room"
	if not R.told then
		R.told = true
		LOGN.n = 0
		log_(string.format("boundary ESP: %d rooms mapped, %d dots near her, she is in: %s (%s)", #R.all - 1, #list, R.name, free and "allowed" or "restricted"))
	end
end
end

return ESP
