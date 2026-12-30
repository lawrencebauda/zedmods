-- ============================================================================
-- ZED_Bank OWN - the list of every object and person the mod itself made. Only what stands on it is ever deleted.
--
--   require("ZED_Core/ZED_Own")            once; it adds to the shared table Core.SLOW:
--   SLOW.MINE[entity] = true               it is ours (set the moment it is found after its creation)
--   SLOW.HID[entity] = true                the game's own, only made invisible by us; shown again when the script stops
--   SLOW.kill(entity, person)              deletes it if it is ours, else does nothing; true = deleted
--   SLOW.kill_all()                        everything of ours that is left, when the script stops
--   SLOW.closest_old(x, y, z, r, key)      what of this model lies there BEFORE we make one
--   SLOW.fresh_closest(x, y, z, r, key, old)   the new one, ours from then on; nil = not there yet
--   SLOW.mine_pack()                       for the hot reload: the next version knows them again (Core.CFG.hot_state.mine)
-- Why: things were looked for by model and place, so one of the game's could be taken for ours and deleted, and the game crashed later (issue 14 of
-- Bank Heist Mod). Adapted (changed) from Bank Heist Mod v1.1.5 by SIEMIPIER (https://github.com/SIEMIPIER/Bank-Heist-Mod).
-- GTA VI + VISE only (no GTA V / FiveM); see AI_MODDING_CONTEXT.md.
-- ============================================================================
local Core = require("ZED_Core/ZED_Core")
local N, nat, SLOW = Core.N, Core.nat, Core.SLOW

local IS_ATTACHED = { "0x40A63F48119529C5", "h->b" }
local DETACH = { "0x4071352C9B321629", "h,b,b->" }

SLOW.MINE = {} :: { [any]: boolean }
SLOW.HID = {} :: { [any]: boolean }

-- an entity handle is 16 raw bytes; for the hand-over it is written as text
function SLOW.mine_pack(): { string }
	local list = {}
	for e in pairs(SLOW.MINE) do
		if type(e) == "string" and vise.native.handle_valid(e) then
			local t = {}
			for i = 1, #e do t[i] = string.format("%02X", string.byte(e, i)) end
			list[#list + 1] = table.concat(t)
		end
	end
	return list
end
pcall(function()
	local old = Core.CFG.hot_state
	for _, h in ipairs(type(old) == "table" and type(old.mine) == "table" and old.mine or {}) do
		local e = string.gsub(h, "%x%x", function(b) return string.char(tonumber(b, 16) :: number) end)
		SLOW.MINE[e] = true
	end
end)

function SLOW.kill(e: any, person: boolean?): boolean
	if e == nil or not SLOW.MINE[e] then return false end
	SLOW.MINE[e] = nil
	if not (vise.native.handle_valid(e) and nat(N.ENTITY_EXISTS, e) == true) then return false end
	if nat(IS_ATTACHED, e) == true then nat(DETACH, e, false, false) end
	if person then
		pcall(vise.native.call, "PED::DELETE_PED", "buf->", buffer.fromstring(e))
	else
		nat(N.DELETE_OBJECT, buffer.fromstring(e))
	end
	return true
end

-- every object of ours that is left (the people are gone by then), without a pause
function SLOW.kill_all(): number
	local list, n = {}, 0
	for e in pairs(SLOW.MINE) do list[#list + 1] = e end
	for _, e in ipairs(list) do if SLOW.kill(e) then n += 1 end end
	if n > 0 then Core.log("clean-up: " .. n .. " object(s) of ours taken away at the end") end
	return n
end

function SLOW.closest_old(x: number, y: number, z: number, r: number, key: string): any
	local t = {}
	for _, script in ipairs({ true, false }) do
		local h = nat(N.CLOSEST_OBJ, x, y, z, r, key, "0x0000000000000000", script)
		if h then t[h] = true end
	end
	return t
end
function SLOW.fresh_closest(x: number, y: number, z: number, r: number, key: string, old: any): any
	for _, script in ipairs({ true, false }) do
		local h = nat(N.CLOSEST_OBJ, x, y, z, r, key, "0x0000000000000000", script)
		if h and vise.native.handle_valid(h) and not old[h] then
			SLOW.MINE[h] = true
			return h
		end
	end
	return nil
end

return SLOW
