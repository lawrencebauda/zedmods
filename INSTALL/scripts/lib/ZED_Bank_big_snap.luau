-- ============================================================================
-- ZED_BankHeist, GTA VI (single-player) + VISE. NOT a GTA V / FiveM script. See AI_MODDING_CONTEXT.md.
-- SNAP GUN RECORDER. The game's own snap gun mini-game has no known name or start call in the VISE / Kerosene data. This only WATCHES:
-- while the player uses an item on something (the game's "item interaction") or a mini-game screen is up, every answer that changes is
-- written to vise.log as "snap call: ...". With those values the same interaction can be started on the bank's doors. Nothing is started here.
--   big_one.snap_recorder = true        watch, anywhere in the world
--   big_one.snap_recorder_key = "F6"    records the next 30 s by hand, should the game not report the mini-game as an item interaction
-- Signatures: Kerosene natives.h and VISE docs (h,b->i32 and ->u64 are corroborated there, the others are the header's). UNVERIFIED IN GAME.
-- ============================================================================
return function(E: any): ()
local CFG, N, LOGN, log_, nat = E.CFG, E.N, E.LOGN, E.log_, E.nat
local SNAP, PICK = 0xEE916660, 0x54E65FBA
local W = { n = 0, on = false, said = {}, seen = {}, lines = 0, out = {}, bad = {} } :: any
local ASK = {
	{ "TASK::GET_ITEM_INTERACTION_ITEM_ID", "h,b->u32", true, "0x%08X" },
	{ "TASK::GET_ITEM_INTERACTION_STATE", "h->u32", nil, "0x%08X" },
	{ "TASK::_GET_CURRENT_ITEM_INTERACTION_VARIANT", "h->i32", nil, "%d" },
	{ "TASK::_IS_WORLD_ITEM_INTERACTION_ACTIVE", "h->b" },
	{ "ENTITY::_IS_ENTITY_IN_ITEM_INTERACTION", "h->b" },
	{ "ANIMSCENE::_FIND_SCENE_FOR_ENTITY", "h->u64" },
}
local function say(text: string): ()
	if W.lines < 400 then W.lines = W.lines + 1 W.out[#W.out + 1] = text end
end
local function call(name: string, sig: string, ...): any
	if W.bad[name] then return nil end
	local ok, v = pcall(vise.native.call, name, sig, ...)
	if ok then return v end
	W.bad[name] = true
	say("snap call: " .. name .. " is not available: " .. tostring(v))
	return nil
end
local function none(v: any): boolean
	return v == nil or v == false or v == 0 or (type(v) == "string" and string.match(v, "^0x0*$") ~= nil)
end
local function note(name: string, v: any): ()
	local s = tostring(v)
	if W.said[name] == s then return end
	W.said[name] = s
	say(string.format("snap call: +%d ticks %s = %s", W.n - W.from, name, s))
end
local function sweep(ped: any, first: number, count: number): ()
	for id = first, first + count - 1 do
		local on = call("TASK::GET_IS_TASK_ACTIVE", "h,i32->b", ped, id) == true
		if on ~= (W.tasks[id] == true) then
			W.tasks[id] = on or nil
			say(string.format("snap call: +%d ticks GET_IS_TASK_ACTIVE(%d) = %s", W.n - W.from, id, tostring(on)))
		end
	end
end
vise.on_tick(function()
	W.n = W.n + 1
	if #W.out > 0 then LOGN.n = 0 log_(table.remove(W.out, 1)) end
	if CFG.snap_recorder ~= true then return end
	local key = CFG.snap_recorder_key
	if type(key) == "string" and key ~= "" then
		local ok, hit = pcall(vise.input.just_pressed, key)
		if ok and hit == true then W.till = W.n + 1800 end
	end
	local by_key = W.till ~= nil and W.n < W.till
	if not W.on and not by_key and W.n % 6 ~= 0 then return end
	local ped = E.player()
	if not ped then return end
	local item = call("TASK::IS_PED_RUNNING_TASK_ITEM_INTERACTION", "h,b->b", ped, true) == true
	local screen = call("HUD::_UICONTROLLER_GET_MINIGAME_INSTANCE", "->u64")
	-- a value that is there from the start (idle) says nothing; only a change counts
	if W.idle == nil then W.idle = tostring(screen) end
	local game = not none(screen) and tostring(screen) ~= W.idle
	if not (item or game or by_key) then
		if W.on then
			say(string.format("snap recorder: over after %d ticks", W.n - W.from))
			W.on = false
		end
		return
	end
	if not W.on then
		-- one recording per other item (food, phone ...); the snap gun, the lockpick, a mini-game screen and the key always record
		local id = call("TASK::GET_ITEM_INTERACTION_ITEM_ID", "h,b->u32", ped, true) or 0
		if not game and not by_key and id ~= SNAP and id ~= PICK then
			if W.seen[id] then return end
			W.seen[id] = true
		end
		W.on, W.from, W.said, W.tasks, W.at = true, W.n, {}, {}, 0
		local x, y, z = nat(N.GET_ENTITY_COORDS, ped, true)
		say(string.format("snap recorder: START (%s), item 0x%08X%s, at %.2f, %.2f, %.2f heading %.3f", game and "mini-game screen" or item and "item interaction" or "key", id,
			id == SNAP and " SNAP GUN" or id == PICK and " LOCKPICK" or "", tonumber(x) or 0, tonumber(y) or 0, tonumber(z) or 0, tonumber(nat(N.GET_ENTITY_HEADING, ped)) or 0))
	end
	note("item interaction", item)
	note("_UICONTROLLER_GET_MINIGAME_INSTANCE", screen)
	for _, a in ASK do
		local v
		if a[3] ~= nil then v = call(a[1], a[2], ped, a[3]) else v = call(a[1], a[2], ped) end
		if v ~= nil then note(a[1], a[4] and type(v) == "number" and string.format(a[4], v) or v) end
	end
	local p = call("PLAYER::_GET_MINIGAME_INTERACTION_PROGRESS", "i32->f32", 0)
	if type(p) == "number" then note("_GET_MINIGAME_INTERACTION_PROGRESS", string.format("%.1f", p)) end
	sweep(ped, W.at, 64)
	W.at = (W.at + 64) % 512
end)
end
