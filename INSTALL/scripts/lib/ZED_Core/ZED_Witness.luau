-- ============================================================================
-- ZED_Bank WITNESS - who may ring the bank's alarm while the countdown runs.
--
-- The rule: alarm cut at the security PC and the countdown running = the game's own alarm stays silent, unless somebody saw her and is about to report
-- it. Then the alarm is free. Kill or knock out that person before the report is through, and it stays silent again.
--
--   require("ZED_Core/ZED_Witness")        once; it adds to the shared table Core.SLOW:
--   SLOW.witness_tick(ped, dt)             every tick, before the alarm guard; true = the game's alarm may ring
--   SLOW.witness                           the running case (nil = nobody)
--
-- How it knows: LAW::ARE_WITNESSES_ACTIVE(ped) is true while somebody is about to report her. The people near the bank are noted at that moment;
-- when it turns false, one of them dead or incapacitated = stopped in time. New stars = the report got through.
-- GTA VI + VISE only (no GTA V / FiveM); see AI_MODDING_CONTEXT.md.
-- ============================================================================
local Core = require("ZED_Core/ZED_Core")
local N, log_, nat = Core.N, Core.log, Core.nat
local SLOW, S, VAULTS = Core.SLOW, Core.S, Core.VAULTS

SLOW.N_INCAPACITATED = { "0x2BFDD4D201674F42", "h->b" } -- PED::IS_PED_INCAPACITATED
SLOW.witness = nil :: any

local NEAR = 60.0 -- m around the bank's centre
local MOST = 96 -- people noted at most

local function is_down(p: string): boolean
	if not vise.native.handle_valid(p) then return false end
	local ok, exists = pcall(vise.native.call, "ENTITY::DOES_ENTITY_EXIST", "h->b", p)
	if not ok or exists ~= true then return false end
	local okd, dead = pcall(vise.native.call, "ENTITY::IS_ENTITY_DEAD", "h->b", p)
	return (okd and dead == true) or nat(SLOW.N_INCAPACITATED, p) == true
end

-- notes everybody near the bank who is still on their feet, 48 people of the pool per tick; starts over 2 s after it is through
local function look_around(W: any, me: string, dt: number): ()
	if W.n >= MOST then return end
	if W.left <= 0 then
		W.wait += dt
		if W.wait < 2.0 then return end
		W.at, W.left, W.wait = 0, 1, 0.0
	end
	local ok, count = pcall(vise.native.call, "VISE::_POOL_SNAPSHOT", "i32->i32", 0)
	if not ok or type(count) ~= "number" or count < 1 then
		W.left = 0
		return
	end
	if W.at == 0 then W.left = count end
	local cx, cy = SLOW.center(VAULTS[W.vi], "bank")
	for _ = 1, 48 do
		if W.left <= 0 or W.at >= count or W.n >= MOST then
			W.left = 0
			return
		end
		local oka, p = pcall(vise.native.call, "VISE::_POOL_SNAPSHOT_AT", "i32,i32->h", 0, W.at)
		W.at += 1
		W.left -= 1
		if oka and type(p) == "string" and p ~= me and W.people[p] == nil and vise.native.handle_valid(p) then
			local px, py = nat(N.GET_ENTITY_COORDS, p, true)
			if type(px) == "number" and (px - cx) ^ 2 + (py - cy) ^ 2 <= NEAR * NEAR and not is_down(p) then
				W.people[p] = true
				W.n += 1
			end
		end
	end
end

local function stopped(W: any): number
	local n = 0
	for p in pairs(W.people) do
		if is_down(p) then n += 1 end
	end
	return n
end

function SLOW.witness_tick(ped: any, dt: number): boolean
	local T = SLOW.heist
	local vi = T.vi and T.timers[T.vi] and T.vi or next(T.timers)
	if not vi or not VAULTS[vi] then
		SLOW.witness = nil
		return false
	end
	local W = SLOW.witness
	if W and W.vi ~= vi then W, SLOW.witness = nil, nil end
	if W and W.reported then return true end
	local seen = nat(N.WITNESSES, ped) == true
	local stars = tonumber(nat(N.GET_WANTED, ped)) or 0
	if not W then
		if not seen then return false end
		local at = SLOW.at
		if not at or SLOW.to(VAULTS[vi], "leave", at.x, at.y, at.z) > Core.CFG.leave_radius then return false end -- somebody far from this bank
		W = { vi = vi, stars = stars, people = {}, n = 0, at = 0, left = 1, wait = 0.0, gone = 0.0 }
		SLOW.witness = W
		log_("witness: somebody saw her at bank " .. vi .. " and is about to report it; the bank alarm can ring now")
	end
	if stars > W.stars then
		-- the report is through: ring the bank's alarm, the game's own try may have been held back a moment ago
		W.reported = true
		T.fires[vi] = T.fires[vi] or 1.2
		log_(string.format("witness: the report got through (%d stars), the bank alarm rings", stars))
		return true
	end
	if seen then
		W.gone = 0.0
		look_around(W, ped, dt)
		return true
	end
	W.gone += dt
	local n = stopped(W)
	if n > 0 then
		SLOW.witness = nil
		S.reported = false
		if stars == 0 then SLOW.clean_crimes(ped, "the witness is out of action") end
		log_(string.format("witness: stopped before the report (%d down); the bank alarm stays silent", n))
		return false
	end
	if W.gone >= 5.0 then
		SLOW.witness = nil
		log_("witness: nobody reported her; the bank alarm stays silent")
		return false
	end
	return true
end

return true
