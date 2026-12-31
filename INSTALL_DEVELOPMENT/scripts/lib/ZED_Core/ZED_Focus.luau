--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]]
-- ============================================================================
-- ZED_Bank FOCUS - things of ours in the game's Focus view: they glow through walls like the game's own, and rings pulse around them.
--
--   local Focus = require("ZED_Core/ZED_Focus")
--   Focus.watch("cards", function() return { a = entity, ... } end, settings)   what glows: a function that gives a table of entities (any keys), asked every
--                                    frame. settings = the table that holds card_focus_look and card_focus_ring, read live
--   Focus.drop(entity)               ALWAYS before one of them is deleted: its look is taken off
--   Focus.on(ped)                    true while the player has the game's Focus view on
--   Focus.next_look()                the testing version's menu: goes through the looks
--   Focus.tick(ped)                  every frame, ZED_BankState.luau           Focus.draw(Draw, dt)   every HUD frame, ZED_BigAdapter.luau
-- Used by: the bank cards of the Big One (ZED_BigCards.luau).
--
-- THE GLOW is the game's: its "entity masks", the looks it gives people and things in Focus. Natives: VISE docs, re-shards/hud-ui-camera and
-- combat-weapons-law. card_focus_look = number of the look in the game's list (CPlayerFocusSpecialAbility, EntityMaskProfiles): 1 default,
-- 2 interactable, 3 discoverable, 4 studied, 5 enemy ... 35; 0 = off. Seen in game; the user chose 4.
-- WHICH FOCUS: special ability slot 0 = slow motion while aiming, slot 1 = the dark blue view without aiming. Both seen in game (vise.log, build .161).
-- THE RINGS are OURS (as wished by the user): the game's own belong to EntityVFXConfig in the same file, or to the sound a thing makes, and neither the
-- effect's name nor the names of the game's sounds are known. Tried in build .161, taken by the game, no ring: PLAYER::_REGISTER_ENTITY_INTERACTIVE_FOCUS,
-- ENTITY::_REGISTER_LOOTABLE_ENTITY, OBJECT::_SET_OBJECT_TARGETTABLE_FOCUS, ENTITY::_SET_CARRIABLE_PICKUP_LIGHT,
-- ENTITY::_SET_ENTITY_OBJECT_INTERACTION_FLAG, GRAPHICS::_SET_HIGHLIGHT_FOR_ENTITY, ENTITY::_SET_ENTITY_IS_FOCUS_TARGET.
-- GTA VI + VISE only (no GTA V / FiveM); see AI_MODDING_CONTEXT.md.
-- ============================================================================
local Core = require("ZED_Core/ZED_Core")
local LOGS = Core.LOGS -- ZED_Logs.luau is there
local N, nat, log_, dist = Core.N, Core.nat, Core.log, Core.dist
local Focus = {} :: any

local FOCUS_ON = { "PLAYER::IS_SPECIAL_ABILITY_ACTIVE", "h,i32->b" }
local MASK_ADD, MASK_OFF = { "GRAPHICS::_ADD_ENTITY_TO_ENTITY_MASK", "h,i32->" }, { "GRAPHICS::_REMOVE_ENTITY_FROM_ENTITY_MASK", "h->" }
local FOCUS_TARGET = { "ENTITY::_SET_ENTITY_IS_FOCUS_TARGET", "h,b->" }
local LOOK, REACH = 4, 0.35 -- when the settings say nothing

local kinds = {} :: any -- kinds[name] = { list = f, cfg = table, active, said }
local lit = {} :: any -- lit[entity] = { look, kind }
local picked = nil :: number? -- a look chosen in the menu

local function there(e: any): boolean return vise.native.handle_valid(e) and nat(N.ENTITY_EXISTS, e) == true end
function Focus.watch(name: string, list: any, cfg: any): () kinds[name] = { list = list, cfg = cfg, active = false, said = 0 } end
function Focus.on(ped: any): boolean
	return ped ~= nil and (nat(FOCUS_ON, ped, 1) == true or nat(FOCUS_ON, ped, 0) == true)
end
function Focus.drop(e: any): ()
	if e == nil or not lit[e] then return end
	lit[e] = nil
	if not there(e) then return end
	nat(MASK_OFF, e)
	nat(FOCUS_TARGET, e, false)
end
function Focus.next_look(): number
	local K = kinds.cards
	picked = math.floor(tonumber(picked or K and K.cfg.card_focus_look) or LOOK) % 35 + 1
	if LOGS then log_("focus: look of the cards is now " .. picked) end
	return picked :: number
end
local pause = 0
function Focus.tick(ped: any): ()
	-- Focus is looked for every third frame, and only while there is something to show (the cards are only there within 30 m)
	pause += 1
	if pause < 3 then return end
	pause = 0
	local any_ = next(lit) ~= nil
	for _, K in pairs(kinds) do any_ = any_ or next(K.list() or {}) ~= nil end
	if not any_ then return end
	local view = nil :: boolean?
	for name, K in pairs(kinds) do
		local list = K.list() or {}
		local look = math.clamp(math.floor(tonumber(picked or K.cfg.card_focus_look) or LOOK), 0, 35)
		if next(list) ~= nil and view == nil then view = Focus.on(ped) end
		local active = look > 0 and next(list) ~= nil and view == true
		if active ~= K.active then
			K.active = active
			K.said += 1
			if K.said <= 4 then if LOGS then log_(string.format("focus: %s %s", name, active and "glow, look " .. look or "off")) end end
		end
		local wanted = {}
		if active then
			for _, e in pairs(list) do
				wanted[e] = true
				local L = lit[e]
				if (not L or L.look ~= look) and there(e) then
					if L then nat(MASK_OFF, e) end
					lit[e] = { look = look, kind = name }
					nat(MASK_ADD, e, look)
					nat(FOCUS_TARGET, e, true)
				end
			end
		end
		local over = {}
		for e, L in pairs(lit) do if L.kind == name and not wanted[e] then over[#over + 1] = e end end
		for _, e in ipairs(over) do Focus.drop(e) end
	end
end

-- ===== the rings =====
-- Copied from the game's own by measuring them in the user's recording, frame by frame (dev/make_card_ring.py draws the pictures: ZED_Images/card_ring.png,
-- 4 x 4 cells, columns = four different ones). Two things at the same place:
--   calm   one every second, grows evenly for 2.1 s, turns from a thin line (row 0) into a soft halo with a scalloped edge (row 1) and is gone
--   burst  one every 0.7 s, shoots out within 0.62 s: threads close together (row 2), then a jagged line with long threads on one side (row 3)
-- CHEAP ON PURPOSE (as wished by the user, for slow PCs): nothing at all outside Focus; a card further away than FAR costs one distance; where it is and how
-- big a metre is there is measured ten times a second; one screen position a frame; about 3 to 6 small pictures; no new tables while it runs.
-- card_focus_ring = how far they reach in METRES, 0 = none; card_focus_ring_alpha = how strong. Full up to NEAR metres away, gone at FAR.
local LINE, NEAR, FAR = 0.62, 7.0, 13.0
local INK = { 218, 226, 228 }
local KINDS = {
	{ life = 2.10, every = 1.00, spread = 0.05, from = 0.18, to = 1.00, rows = { 0, 1 }, turn = { 0.62, 0.84 }, fade = { 0.78, 1.00 }, rise = 0.25, strong = 1.00 },
	{ life = 0.62, every = 0.68, spread = 0.12, from = 0.26, to = 1.08, rows = { 2, 3 }, turn = { 0.36, 0.56 }, fade = { 0.72, 1.06 }, rise = 0.05, strong = 1.05 },
}
local function part(v: number, a: number, b: number): number return math.clamp((v - a) / (b - a), 0.0, 1.0) end
local TO_SCREEN = { "GRAPHICS::GET_SCREEN_COORD_FROM_WORLD_COORD", "v3,buf,buf->b" }
local rx, ry = buffer.create(4), buffer.create(4)
local rings = { of = {}, pic = nil } :: any -- of[entity] = { next = { seconds, seconds }, list = { { t = age, kind, col } ... } }
local function on_screen(x: number, y: number, z: number): (number?, number)
	local ok, seen = pcall(vise.native.call, TO_SCREEN[1], TO_SCREEN[2], x, y, z, rx, ry)
	if not (ok and seen == true) then return nil, 0.0 end
	return buffer.readf32(rx, 0), buffer.readf32(ry, 0)
end
local UV = {} -- the 16 cells of the picture
for row = 0, 3 do
	for col = 0, 3 do UV[row * 4 + col + 1] = { col * 0.25, row * 0.25, (col + 1) * 0.25, (row + 1) * 0.25 } end
end
local colour = { INK[1], INK[2], INK[3], 0.0 }
local spare = {} :: { any } -- rings that are over, used again
local STICKS = { { 0.25, 0.0, 0.0 }, { 0.0, 0.25, 0.0 }, { 0.0, 0.0, 0.25 } }
-- pixels for a metre at this place, whatever way the camera looks: the squares of three metre sticks at right angles add up to two squares. nil = off the screen
local function measure(x: number, y: number, z: number, W: number, H: number): number?
	local sx, sy = on_screen(x, y, z)
	if not sx then return nil end
	local sum = 0.0
	for _, s in ipairs(STICKS) do
		local px, py = on_screen(x + s[1], y + s[2], z + s[3])
		if not px then return nil end
		sum += ((px - sx) * W) ^ 2 + ((py - sy) * H) ^ 2
	end
	return math.sqrt(sum / 2) / 0.25
end
function Focus.draw(Draw: any, dt: number): ()
	local of = rings.of
	if next(lit) == nil then
		if next(of) ~= nil then table.clear(of) end
		return
	end
	if rings.pic == false then return end
	local W, H = 0, 0
	for e, L in pairs(lit) do
		local cfg = kinds[L.kind].cfg
		local reach = math.clamp(tonumber(cfg.card_focus_ring) or REACH, 0.0, 3.0)
		if reach <= 0 then continue end
		local R = of[e]
		if not R then
			R = { next = { 0.0, 0.4 }, list = {}, look = 0.0, near = 0.0 }
			of[e] = R
		end
		R.look -= dt
		local measured = R.look <= 0
		if measured then
			R.look = 0.1
			R.x, R.y, R.z = nat(N.GET_ENTITY_COORDS, e, true)
			local cx, cy, cz = nat(N.CAM_COORD)
			R.near = type(R.x) == "number" and type(cx) == "number" and 1.0 - part(dist(R.x, R.y, R.z, cx, cy, cz), NEAR, FAR) or 0.0
		end
		if R.near <= 0 then continue end -- too far away: that was all
		if rings.pic == nil then -- read when the first ring is needed, in a frame of its own
			local ok, pic = pcall(Draw.picture, "ZED_Images/card_ring.png")
			rings.pic = ok and pic or false
			if not rings.pic then if LOGS then log_("focus: ZED_Images/card_ring.png did not load, no rings") end end
			return
		end
		if W == 0 then W, H = Draw.width(), Draw.height() end
		if measured then R.metre = measure(R.x, R.y, R.z, W, H) end
		local list = R.list
		for k, K in ipairs(KINDS) do
			R.next[k] -= dt
			if R.next[k] <= 0 then
				R.next[k] = K.every * (1.0 + K.spread * (2.0 * math.random() - 1.0))
				local g = table.remove(spare) or {}
				g.t, g.kind, g.col = 0.0, K, math.random(1, 4)
				list[#list + 1] = g
			end
		end
		for i = #list, 1, -1 do
			local g = list[i]
			g.t += dt
			if g.t >= g.kind.life then spare[#spare + 1] = table.remove(list, i) end
		end
		if not R.metre then continue end
		local sx, sy = on_screen(R.x, R.y, R.z)
		if not sx then continue end
		local px, py = sx * W, sy * H
		local strong = R.near * math.clamp(tonumber(cfg.card_focus_ring_alpha) or 0.17, 0.0, 1.0)
		for _, g in ipairs(list) do
			local K = g.kind
			local size = K.from + (K.to - K.from) * g.t / K.life -- 1 = reach
			local half = math.min(reach * size * R.metre / LINE, H)
			local a = strong * K.strong * math.min(1.0, g.t / K.rise) * (1.0 - part(size, K.fade[1], K.fade[2]))
			local over = part(size, K.turn[1], K.turn[2])
			for n = 1, 2 do
				local share = a * (n == 1 and 1.0 - over or over)
				if share > 0.006 then
					colour[4] = share
					Draw.image(rings.pic, px - half, py - half, half * 2, half * 2, colour, UV[K.rows[n] * 4 + g.col])
				end
			end
		end
	end
	for e in pairs(of) do if not lit[e] then of[e] = nil end end
end

return Focus
