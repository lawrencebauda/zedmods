-- ZED_BankHeist Big One runtime adapter.
-- Isolates mission state from the eight-bank robbery/deployment state.
-- Ported from SIEMIPIER/Bank-Heist-Mod 1.1.0; original credit is retained
-- in ZED_Bank_big_heist.luau and ZED_Bank_big_words.luau.
--
-- The upstream companion bhm-heist.asi is NOT bundled. Whole-stack bag hooks
-- and its plugin-side bag accounting therefore remain unavailable unless the
-- user separately installs a compatible companion. Core mission interactions
-- (cards, roof alarm, server room, elevator, basement breach, NPCs and loot)
-- are driven by the Luau module.

return function(E: any): any
	local ROOT_SLOW = E.SLOW
	local ROOT_N = E.N
	local BIG_CFG = {
		kit_required = true,
		leave_radius = 120.0,
		status_badges = false,
		wanted_on_alarm = 4,
		vault_music = false,
		vault_music_volume = 0.6,
		vault_music_path = "ZED_Bank_sounds/vault_song.wav", -- replace with your own supported audio file
		yasmani_words = "Got something for you to pick up at the store.",
		language_key = "F10",
		music_key = "F11",
	}
	local BIG_S = {
		mode = "idle",
		alarm_off = {},
		footage_off = {},
		robbed = {},
		vault_progress = {},
	}
	local BIG_LOGN = { n = 0 }
	local BIG_STATUS = { lines = {}, badges = nil }
	local BIG_MAP = { on = false, page = "main", sel = 1, status = {} }
	local BIG_YAS = { at_counter = false, pick = false }
	local BIG_UI_KEEP = { t = 0.0 }
	local BIG_VAULTS = {} -- deliberately no alias to ZED's eight vaults
	local BIG_WP = {}
	local BIG_KIT = setmetatable({}, {
		__index = function(_, key)
			-- Reuse the player's existing drill/charge entitlement as read-only
			-- input. Big One's breach progression is stored in its own key.
			if key == "drill" or key == "charges" or key == "texted" then
				return E.KIT[key]
			end
			return nil
		end,
	}) :: any

	local function big_log(message: string): ()
		E.log_("[Big One] " .. tostring(message))
	end
	local function persist_kit(): ()
		local out = {}
		for key, value in pairs(BIG_KIT) do out[key] = value end
		pcall(vise.storage.set, "zed_big_kit", out)
	end
	local ok_kit, saved_kit = pcall(vise.storage.get, "zed_big_kit")
	if ok_kit and type(saved_kit) == "table" then
		for key, value in pairs(saved_kit) do BIG_KIT[key] = value end
	end
	local ok_music, saved_music = pcall(vise.storage.get, "zed_big_music")
	if ok_music and type(saved_music) == "table" then
		if type(saved_music.enabled) == "boolean" then BIG_CFG.vault_music = saved_music.enabled end
		if type(saved_music.path) == "string" and saved_music.path ~= "" then BIG_CFG.vault_music_path = saved_music.path end
	end

	local BIG_N = setmetatable({}, { __index = ROOT_N }) :: any
	-- Exact upstream signatures for the six native entries absent from ZED's table.
	BIG_N.ATTACHED_TO = { "0x75A99B7EA928EC77", "h->h" }
	BIG_N.DETACH = { "0x4071352C9B321629", "h,b,b->" }
	BIG_N.DOOR_IS_LOCKED = { "0x3ADEA79DDF95AD81", "u64->b" }
	BIG_N.DOOR_LOCK_STATE = { "0x1DE879FD25AF2169", "u64,i32->" }
	BIG_N.IS_ATTACHED = { "0x40A63F48119529C5", "h->b" }
	BIG_N.IS_MISSION_ENT = { "0xB24B442EEC7E6F09", "h->b" }

	local BIG_SLOW = setmetatable({}, { __index = ROOT_SLOW }) :: any
	BIG_SLOW.HEIST = { err = {}, calm = 0.0 }
	function BIG_SLOW.heist_near(x: number, y: number): boolean
		return (x + 960) ^ 2 + (y + 1240) ^ 2 < 160000
	end
	function BIG_SLOW.heist_try(what: string, callback: any, ...): boolean
		local ok, err = pcall(callback, ...)
		if not ok and BIG_SLOW.HEIST.err[what] ~= tostring(err) then
			BIG_SLOW.HEIST.err[what] = tostring(err)
			BIG_LOGN.n = 0
			big_log(what .. ": " .. tostring(err))
		end
		return ok
	end
	-- The original plugin-side bag bridge is an optional ASI integration.
	-- Do not call the ZED police/deployment loop from this mission namespace.
	function BIG_SLOW.nat_tick(_dt: number, _x: number, _y: number, _z: number): () end
	-- The garage button and generic door-mark scanner are not required for the
	-- Big One's card-controlled doors; card_tick owns those mission doors.
	function BIG_SLOW.gar_tick(_ped: any, _x: number, _y: number, _z: number): () end
	function BIG_SLOW.heist_doors(_x: number, _y: number, _z: number): () end

	function BIG_SLOW.scan_near(ped: any, x: number, y: number, z: number, radius: number): { any }
		local player_model = tostring(E.nat(BIG_N.GET_ENTITY_MODEL, ped))
		local found, seen = {}, {}
		for kind = 0, 4 do
			local set = E.nat(BIG_N.ITEMSET_NEW, true)
			if set ~= nil then
				E.nat(BIG_N.NEAR_POINT, x, y, z, radius, set, kind)
				local count = tonumber(E.nat(BIG_N.ITEMSET_SIZE, set)) or 0
				for index = 0, math.min(count, 400) - 1 do
					local item = E.nat(BIG_N.ITEMSET_AT, index, set)
					local entity = item ~= nil and E.nat(BIG_N.ITEM_ENTITY, item) or nil
					if entity ~= nil and vise.native.handle_valid(entity) then
						local model = tostring(E.nat(BIG_N.GET_ENTITY_MODEL, entity))
						local ex, ey, ez = E.nat(BIG_N.GET_ENTITY_COORDS, entity, true)
						ex, ey, ez = tonumber(ex) or 0, tonumber(ey) or 0, tonumber(ez) or 0
						local key = string.format("%s %.3f %.3f %.3f", model, ex, ey, ez)
						if model ~= player_model and not seen[key] then
							seen[key] = true
							found[#found + 1] = { e = entity, m = model, x = ex, y = ey, z = ez,
								d = E.dist(x, y, z, ex, ey, ez) }
						end
					end
				end
				E.nat(BIG_N.ITEMSET_FREE, set)
			end
		end
		table.sort(found, function(a, b) return a.d < b.d end)
		return found
	end
	function BIG_SLOW.nat_got(amount: number): ()
		BIG_SLOW.NAT.got = (BIG_SLOW.NAT.got or 0) + amount
		BIG_SLOW.NAT.t = 0.0
		big_log(string.format("vault loot accounted: $%d", amount))
	end
	function BIG_SLOW.stack_save(): ()
		local groups = {}
		for _, group in BIG_SLOW.sg or {} do
			local pieces = {}
			for _, object in group do pieces[#pieces + 1] = object.hex end
			if group[1] then groups[#groups + 1] = { item = group[1].item, pieces = pieces } end
		end
		pcall(vise.storage.set, "zed_big_stacks", groups)
	end

	local function wp_slot(key: string): any
		local slot = "big_" .. key
		if not E.WP[slot] then E.WP[slot] = { id = nil, vi = 0, text = "", want = false, failed = 0.0 } end
		return E.WP[slot]
	end
	setmetatable(BIG_WP, {
		__index = function(_, key) return wp_slot(tostring(key)) end,
		__newindex = function(_, key, value) E.WP["big_" .. tostring(key)] = value end,
	})
	local function big_world_prompt(slot: string, vi: number, spot: any, ahead: number, up: number, label: string, dt: number): boolean
		wp_slot(slot)
		return E.world_prompt("big_" .. slot, vi, spot, ahead, up, label, dt)
	end
	local function big_wp_drop(slot: string): ()
		wp_slot(slot)
		E.wp_drop("big_" .. slot)
	end

	local TR: any = {
		lang = "en",
		col = { de = 1, fr = 2, es = 3 },
		order = { "en", "de", "fr", "es" },
		names = { en = "English", de = "Deutsch", fr = "Français", es = "Español" },
		plain = { ["Ä"] = "AE", ["Ö"] = "OE", ["Ü"] = "UE", ["ä"] = "ae", ["ö"] = "oe", ["ü"] = "ue", ["ß"] = "ss",
			["É"] = "E", ["È"] = "E", ["Ê"] = "E", ["À"] = "A", ["Â"] = "A", ["Ç"] = "C", ["Î"] = "I", ["Ô"] = "O",
			["Û"] = "U", ["é"] = "e", ["è"] = "e", ["ê"] = "e", ["ë"] = "e", ["à"] = "a", ["â"] = "a", ["ç"] = "c",
			["î"] = "i", ["ï"] = "i", ["ô"] = "o", ["ù"] = "u", ["û"] = "u", ["Á"] = "A", ["Í"] = "I", ["Ó"] = "O",
			["Ú"] = "U", ["Ñ"] = "N", ["á"] = "a", ["í"] = "i", ["ó"] = "o", ["ú"] = "u", ["ñ"] = "n", ["¿"] = "", ["¡"] = "" },
	}
	require("ZED_Bank_big_words")({ TR = TR })
	function TR.t(source: string): string
		local column = TR.col[TR.lang]
		local row = column and TR.words[source]
		if not row then return source end
		return row[column]
	end
	function TR.f(source: string, ...): string return string.format(TR.t(source), ...) end
	function TR.n(one: string, many: string, amount: number): string return amount == 1 and TR.t(one) or TR.f(many, amount) end
	function TR.up(source: string): string return string.upper(source) end
	local ok_lang, saved_lang = pcall(vise.storage.get, "zed_big_language")
	if ok_lang and type(saved_lang) == "string" and table.find(TR.order, saved_lang) then
		TR.lang = saved_lang
	else
		local ok_game, game_lang = pcall(vise.native.call, "0x397CA033246E825A", "->i32")
		if ok_game and type(game_lang) == "number" then
			if game_lang == 1 then TR.lang = "fr" elseif game_lang == 2 then TR.lang = "de" elseif game_lang == 4 or game_lang == 11 then TR.lang = "es" end
		end
	end

	local ACQ = {}
	function ACQ.say(title: string, message: string?, warning: boolean?): ()
		E.notice(title, (message or ""), warning == true)
	end
	function ACQ.tell(title: string, subtitle: string?, warning: boolean?, plain: string): ()
		E.notice(title, plain or subtitle or "", warning == true)
	end
	local function big_save_state(): ()
		local alarm, footage = {}, {}
		for index, enabled in pairs(BIG_S.alarm_off) do if enabled then alarm[#alarm + 1] = index end end
		for index, enabled in pairs(BIG_S.footage_off) do if enabled then footage[#footage + 1] = index end end
		pcall(vise.storage.set, "zed_big_state", { alarm_off = alarm, footage_off = footage })
	end
	local ok_state, saved_state = pcall(vise.storage.get, "zed_big_state")
	if ok_state and type(saved_state) == "table" then
		for _, index in saved_state.alarm_off or {} do BIG_S.alarm_off[index] = true end
		for _, index in saved_state.footage_off or {} do BIG_S.footage_off[index] = true end
	end

	local function dist(ax: number, ay: number, az: number, bx: number, by: number, bz: number): number
		return E.dist(ax, ay, az, bx, by, bz)
	end
	local E_BIG = {
		ACQ = ACQ, ANIM_BLEND = 0.25, CFG = BIG_CFG, KIT = BIG_KIT, LOGN = BIG_LOGN, MAP = BIG_MAP,
		N = BIG_N, RELEASE = true, S = BIG_S, SLOW = BIG_SLOW, STATUS = BIG_STATUS, TR = TR,
		UI = nil, UI_KEEP = BIG_UI_KEEP, VAULTS = BIG_VAULTS, WP = BIG_WP, YAS = BIG_YAS,
		anim_once = E.anim_once, anim_params = E.anim_params, dist = dist, j32 = E.j32,
		log_ = big_log, nat = E.nat, nearest_vault = function(...) return nil, nil, math.huge end,
		notice = function(title, message) E.notice(title, message) end,
		pad_axis = E.pad_axis, pad_down = E.pad_down, pad_just = E.pad_just, pad_on = E.pad_on,
		player = E.player, save_kit = persist_kit, save_state = big_save_state,
		toast = E.toast, world_prompt = big_world_prompt, wp_drop = big_wp_drop, yas_say = E.yas_say,
	}
	local ok_module, module_or_error = pcall(require, "ZED_Bank_big_heist")
	if not ok_module or type(module_or_error) ~= "function" then
		big_log("module load failed: " .. tostring(module_or_error))
		return { tick = function() end, breach_soon = function() end, unload = function() end, ready = false }
	end
	local ok_init, init_error = pcall(module_or_error, E_BIG)
	if not ok_init then
		big_log("module initialization failed: " .. tostring(init_error))
		return { tick = function() end, breach_soon = function() end, unload = function() end, ready = false }
	end
	big_log("Sinfrontera mission module initialized in isolated state")

	local function set_language(): ()
		local current = table.find(TR.order, TR.lang) or 1
		TR.lang = TR.order[current % #TR.order + 1]
		pcall(vise.storage.set, "zed_big_language", TR.lang)
		E.notice("Big One language", TR.names[TR.lang])
	end
	local function toggle_music(): ()
		BIG_CFG.vault_music = not BIG_CFG.vault_music
		pcall(vise.storage.set, "zed_big_music", { enabled = BIG_CFG.vault_music, path = BIG_CFG.vault_music_path })
		E.notice("Big One vault music", BIG_CFG.vault_music and "Enabled" or "Disabled")
	end
	local function tick(ped: any, x: number, y: number, z: number, dt: number): ()
		dt = math.max(0, math.min(tonumber(dt) or 0, 0.25))
		if vise.input.just_pressed(BIG_CFG.language_key) == true then set_language() end
		if vise.input.just_pressed(BIG_CFG.music_key) == true then toggle_music() end
		pcall(BIG_SLOW.breach_wait, dt)
		local H = BIG_SLOW.HEIST
		if BIG_SLOW.heist_near(x, y) then H.calm = 8.0 else H.calm = math.max(0.0, H.calm - dt) end
		pcall(BIG_SLOW.mark_tick, dt)
		if H.calm <= 0 then return end
		local function run(label: string, fn: any, ...): boolean
			local ok, err = pcall(fn, ...)
			if not ok and H.err[label] ~= tostring(err) then H.err[label] = tostring(err) big_log(label .. ": " .. tostring(err)) end
			return ok
		end
		-- The optional ASI bag bridge and upstream garage helper are intentionally
		-- not called. They are not needed for the core Big One access progression.
		run("cards", BIG_SLOW.card_tick, ped, x, y, z)
		if not run("wire puzzle", BIG_SLOW.wire_tick, ped, x, y, z, dt) then BIG_SLOW.WIRE.on = false end
		pcall(BIG_SLOW.reader_lights, x, y, z)
		run("elevator", BIG_SLOW.lift_tick, ped, x, y, z)
		if not run("basement breach", BIG_SLOW.bang_tick, ped, x, y, z, dt) then BIG_SLOW.BANG.busy = nil end
		pcall(BIG_SLOW.song_tick, x, y, z)
		run("guards and staff", BIG_SLOW.eye_tick, ped, x, y, z, dt)
		pcall(BIG_SLOW.closed_tip, x, y)
		if BIG_SLOW.sg and #BIG_SLOW.sg > 0 then run("loot stacks", BIG_SLOW.stack_tick) end
		run("mission NPCs", BIG_SLOW.npc_tick, ped, x, y, z, dt)
		BIG_SLOW.door_t = (BIG_SLOW.door_t or 0) + dt
		if BIG_SLOW.door_t >= 2.0 then
			BIG_SLOW.door_t = 0.0
			pcall(BIG_SLOW.hide_tick, ped, x, y, z)
			if not BIG_SLOW.vm_adj then run("basement loot", BIG_SLOW.vm_tick, ped, x, y, z) end
		end
		-- The upstream charge progression is retained, but its pickup uses a
		-- dedicated ZED prompt slot and its own persisted inventory fields.
		local shop = type(E.get_shop) == "function" and E.get_shop() or E.SHOP
		if (BIG_KIT.order or 0) > 0 and type(shop) == "table" and dist(x, y, z, shop.x, shop.y, shop.z) <= 8.0 then
			if big_world_prompt("charge", 1, shop, 0.7, 0.5, "TAKE BREACHING CHARGE", dt) then
				pcall(BIG_SLOW.breach_take)
			end
		end
	end
	local function breach_soon(): ()
		if BIG_KIT.drill == true then pcall(BIG_SLOW.breach_soon) end
	end
	local function unload(): ()
		local current_ped = E.player()
		if current_ped then
			for name in BIG_SLOW.NPC and BIG_SLOW.NPC.live or {} do pcall(BIG_SLOW.npc_drop, name) end
			for kind in BIG_SLOW.CARD_KIND or {} do pcall(BIG_SLOW.card_drop, kind) end
			pcall(BIG_SLOW.bang_remove, current_ped)
			for _, pad in BIG_SLOW.cards and BIG_SLOW.cards.pad or {} do
				pcall(BIG_SLOW.keypad_drop, pad)
				pcall(BIG_SLOW.keypad_show, current_ped, pad, true)
			end
			if BIG_SLOW.LIFT and BIG_SLOW.LIFT.set == false then pcall(BIG_SLOW.lift_floors, true) end
		end
		pcall(BIG_SLOW.song_stop)
		pcall(BIG_SLOW.mark_drop)
		pcall(big_wp_drop, "card")
		pcall(big_wp_drop, "bang")
		pcall(big_wp_drop, "charge")
		big_save_state()
		persist_kit()
		big_log("mission-owned NPCs, prompts, audio and map marker cleaned up")
	end
	return {
		ready = true,
		tick = tick,
		breach_soon = breach_soon,
		unload = unload,
		set_language = set_language,
		set_music_path = function(path: string)
			if type(path) ~= "string" or path == "" then return false end
			BIG_CFG.vault_music_path = path
			pcall(vise.storage.set, "zed_big_music", { enabled = BIG_CFG.vault_music, path = path })
			return true
		end,
	}
end
