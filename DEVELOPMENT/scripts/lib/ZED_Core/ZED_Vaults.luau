--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]]
-- ============================================================================
-- ZED_Bank VAULTS - the eight banks: where their vaults, PCs and borders are, finding and opening a vault door, closing it again.
--
--   local Vaults = require("ZED_Core/ZED_Vaults")
--   Core.VAULTS[i]                            bank i: .door, .server, .pc, .area (list: BUILTIN below)
--   Vaults.nearest_vault(x, y, z, max)        bank, its number, distance
--   Vaults.open_door(ped, door, bank)         swings the vault door open            Vaults.OPENED   doors opened in this session
--   Vaults.find_door(ped, spot)               object in front of a spot; Vaults.ray_flags and Vaults.last_hit belong to it
--   SLOW.in_bank(v, x, y, z), SLOW.in_box(v, x, y, z), SLOW.center / spot / to(v, "door" | "pc" | "bank" | ...)   borders of a bank
--   SLOW.door_open(ped, i, v, dt)             is the vault door open               SLOW.shut_far / shut_near   close it when she has left
-- The big bank (Sinfrontera) has its own doors in ZED_BigDoors.luau.
-- GTA VI + VISE only (no GTA V / FiveM); see AI_MODDING_CONTEXT.md. Bank Heist Mod by SIEMIPIER (https://github.com/SIEMIPIER/Bank-Heist-Mod) is the origin
-- of parts of this code, changed for ZED_BankHeist.
-- ============================================================================
local Core = require("ZED_Core/ZED_Core")
local LOGS = Core.LOGS -- ZED_Logs.luau is there
local Props = require("ZED_Core/ZED_Props") -- every object of the mod: made, moved and deleted only there
local Notice = require("ZED_Core/ZED_Notice")
local Hud = require("ZED_Core/ZED_Hud")
local CFG, N, log_, nat, dist = Core.CFG, Core.N, Core.log, Core.nat, Core.dist
local SLOW, S, VAULTS, ACQ = Core.SLOW, Core.S, Core.VAULTS, Hud.ACQ
local Vaults = {} :: any

local BUILTIN = {
	{
	  door = { x = -947.54, y = -1089.72, z = 2.58, h = 1.3422 },
	  server = { x = -940.83, y = -1080.94, z = 2.58, h = 6.0457, hit = { x = -940.64, y = -1080.16, z = 3.08 } },
	  pc = { x = -941.61, y = -1082.14, z = 2.58, h = 1.1855 },
	  area = { { x = -938.91, y = -1102.26, z = 2.79 }, { x = -946.25, y = -1099.54, z = 2.65 },
		{ x = -947.12, y = -1088.45, z = 2.16 }, { x = -942.06, y = -1079.73, z = 2.31 },
		{ x = -935.39, y = -1072.39, z = 2.38 }, { x = -928.80, y = -1075.13, z = 2.11 },
		{ x = -929.72, y = -1076.96, z = 2.22 }, { x = -936.43, y = -1091.50, z = 2.65 },
		{ x = -935.41, y = -1092.65, z = 2.10 }, { x = -939.08, y = -1102.37, z = 2.68 } },
	},
	{
	  door = { x = 1704.29, y = 61.10, z = 3.30, h = 0.0486 },
	  server = { x = 1722.99, y = 61.21, z = 3.30, h = 4.7143, hit = { x = 1723.77, y = 61.21, z = 3.80 } },
	  pc = { x = 1722.01, y = 61.50, z = 3.30, h = 0.1092 },
	  area = { { x = 1681.35, y = 60.97, z = 3.27 }, { x = 1680.49, y = 66.35, z = 3.58 },
		{ x = 1684.16, y = 66.18, z = 3.40 }, { x = 1685.14, y = 63.32, z = 3.56 },
		{ x = 1685.43, y = 62.13, z = 3.56 }, { x = 1690.97, y = 62.32, z = 3.38 },
		{ x = 1690.42, y = 65.87, z = 3.24 }, { x = 1712.51, y = 66.37, z = 2.87 },
		{ x = 1713.05, y = 62.53, z = 2.95 }, { x = 1716.85, y = 62.67, z = 3.24 },
		{ x = 1718.65, y = 62.32, z = 3.32 }, { x = 1723.15, y = 62.32, z = 3.44 },
		{ x = 1723.41, y = 59.52, z = 3.44 }, { x = 1728.75, y = 59.49, z = 3.27 },
		{ x = 1729.08, y = 57.04, z = 3.23 }, { x = 1718.39, y = 56.76, z = 2.56 },
		{ x = 1717.08, y = 57.56, z = 2.66 }, { x = 1714.61, y = 57.63, z = 3.15 },
		{ x = 1713.39, y = 57.60, z = 3.11 }, { x = 1712.90, y = 55.12, z = 2.93 },
		{ x = 1707.28, y = 54.76, z = 3.02 }, { x = 1701.86, y = 54.45, z = 2.84 },
		{ x = 1695.32, y = 53.14, z = 2.74 }, { x = 1695.44, y = 49.01, z = 3.38 },
		{ x = 1682.15, y = 49.61, z = 3.09 }, { x = 1682.81, y = 55.43, z = 3.03 },
		{ x = 1682.11, y = 60.26, z = 2.78 }, { x = 1681.59, y = 60.96, z = 2.73 },
		{ x = 1680.88, y = 60.37, z = 2.80 } },
	},
	{
	  door = { x = 1626.97, y = 39.61, z = 3.10, h = 0.1175 },
	  server = { x = 1618.12, y = 48.17, z = 3.13, h = 0.0328, hit = { x = 1618.09, y = 49.02, z = 3.63 } },
	  pc = { x = 1619.15, y = 27.12, z = 3.10, h = 3.3733 },
	  area = { { x = 1650.11, y = 30.65, z = 3.01 }, { x = 1650.21, y = 29.88, z = 3.01 },
		{ x = 1653.68, y = 30.40, z = 3.06 }, { x = 1653.79, y = 25.60, z = 3.20 },
		{ x = 1622.15, y = 23.04, z = 2.60 }, { x = 1621.85, y = 25.98, z = 2.61 },
		{ x = 1610.29, y = 21.87, z = 3.30 }, { x = 1607.65, y = 51.33, z = 2.50 },
		{ x = 1643.68, y = 51.99, z = 1.91 }, { x = 1643.44, y = 40.31, z = 1.18 },
		{ x = 1641.43, y = 42.60, z = 3.11 }, { x = 1643.83, y = 39.85, z = 2.77 },
		{ x = 1645.78, y = 39.49, z = 2.55 }, { x = 1648.72, y = 35.36, z = 2.81 },
		{ x = 1648.93, y = 34.64, z = 2.81 }, { x = 1652.88, y = 35.38, z = 3.31 },
		{ x = 1653.10, y = 33.81, z = 3.40 }, { x = 1649.94, y = 33.53, z = 2.88 },
		{ x = 1650.60, y = 30.70, z = 2.63 } },
	},
	{
	  door = { x = 1398.60, y = 371.78, z = 3.66, h = 1.5694 },
	  server = { x = 1400.57, y = 367.75, z = 3.66, h = 4.5129, hit = { x = 1401.37, y = 367.59, z = 4.16 } },
	  pc = { x = 1396.23, y = 367.72, z = 3.66, h = 0.0600 },
	  fit = { side = 0, up = -0.07, gap = -0.01, yaw = 95, pitch = 0, roll = 270 },
	  area = { { x = 1392.69, y = 352.99, z = 3.88 }, { x = 1403.63, y = 354.20, z = 3.09 },
		{ x = 1407.17, y = 356.92, z = 3.21 }, { x = 1408.93, y = 360.04, z = 3.48 },
		{ x = 1408.60, y = 372.31, z = 3.20 }, { x = 1402.92, y = 371.81, z = 3.36 },
		{ x = 1401.95, y = 373.59, z = 3.21 }, { x = 1392.56, y = 373.39, z = 3.17 },
		{ x = 1393.05, y = 369.70, z = 2.79 }, { x = 1397.49, y = 369.78, z = 3.00 },
		{ x = 1399.29, y = 369.41, z = 3.47 }, { x = 1395.67, y = 368.74, z = 3.56 },
		{ x = 1395.83, y = 363.26, z = 3.61 }, { x = 1395.97, y = 358.17, z = 3.20 },
		{ x = 1395.49, y = 357.16, z = 3.18 }, { x = 1394.85, y = 357.52, z = 3.19 },
		{ x = 1394.79, y = 358.73, z = 3.24 }, { x = 1391.31, y = 358.75, z = 3.63 },
		{ x = 1391.92, y = 352.85, z = 3.65 } },
	},
	{
	  door = { x = 1786.91, y = 1166.22, z = 4.03, h = 0.0847 },
	  server = { x = 1785.20, y = 1160.98, z = 4.05, h = 1.0845, hit = { x = 1784.57, y = 1161.32, z = 4.55 } },
	  pc = { x = 1785.40, y = 1159.04, z = 4.03, h = 1.4474 },
	  area = { { x = 1770.55, y = 1144.03, z = 4.15 }, { x = 1766.49, y = 1148.93, z = 3.77 },
		{ x = 1765.74, y = 1149.58, z = 3.64 }, { x = 1769.13, y = 1152.17, z = 3.65 },
		{ x = 1769.15, y = 1155.44, z = 3.41 }, { x = 1765.26, y = 1156.40, z = 3.47 },
		{ x = 1764.93, y = 1158.98, z = 3.54 }, { x = 1769.39, y = 1158.97, z = 3.66 },
		{ x = 1769.34, y = 1161.59, z = 3.35 }, { x = 1769.29, y = 1165.47, z = 3.54 },
		{ x = 1767.41, y = 1166.94, z = 3.34 }, { x = 1767.33, y = 1168.89, z = 3.52 },
		{ x = 1769.99, y = 1169.10, z = 3.78 }, { x = 1770.22, y = 1174.14, z = 4.08 },
		{ x = 1775.43, y = 1174.65, z = 3.84 }, { x = 1775.43, y = 1170.12, z = 3.92 },
		{ x = 1785.51, y = 1171.19, z = 3.83 }, { x = 1788.02, y = 1171.27, z = 3.94 },
		{ x = 1788.81, y = 1166.48, z = 4.10 }, { x = 1788.81, y = 1147.35, z = 3.79 },
		{ x = 1782.36, y = 1147.10, z = 3.50 }, { x = 1782.30, y = 1142.49, z = 3.82 },
		{ x = 1778.44, y = 1142.70, z = 3.59 }, { x = 1779.00, y = 1146.66, z = 3.47 },
		{ x = 1773.17, y = 1147.15, z = 3.67 }, { x = 1770.68, y = 1144.19, z = 3.72 } },
	},
	{
	  door = { x = -606.76, y = -292.14, z = 3.39, h = 3.1026 },
	  server = { x = -614.00, y = -297.05, z = 3.39, h = 1.7390, hit = { x = -614.79, y = -297.18, z = 3.89 } },
	  pc = { x = -610.19, y = -297.43, z = 3.39, h = 3.1694 },
	  area = { { x = -600.86, y = -308.93, z = 3.28 }, { x = -595.75, y = -311.55, z = 3.15 },
		{ x = -594.30, y = -308.45, z = 3.30 }, { x = -589.22, y = -311.28, z = 3.41 },
		{ x = -588.76, y = -309.17, z = 3.28 }, { x = -586.69, y = -307.07, z = 3.11 },
		{ x = -583.70, y = -306.30, z = 2.97 }, { x = -583.73, y = -304.27, z = 2.89 },
		{ x = -586.72, y = -302.00, z = 3.14 }, { x = -584.19, y = -300.26, z = 2.90 },
		{ x = -583.72, y = -298.10, z = 2.85 }, { x = -586.41, y = -295.64, z = 3.19 },
		{ x = -586.44, y = -293.77, z = 3.00 }, { x = -583.16, y = -293.82, z = 3.17 },
		{ x = -583.99, y = -291.42, z = 3.22 }, { x = -586.37, y = -288.48, z = 3.14 },
		{ x = -586.89, y = -286.97, z = 3.16 }, { x = -591.43, y = -287.29, z = 3.34 },
		{ x = -602.85, y = -287.21, z = 3.55 }, { x = -608.56, y = -287.81, z = 3.19 },
		{ x = -610.70, y = -285.89, z = 3.34 }, { x = -619.43, y = -286.25, z = 3.37 },
		{ x = -619.65, y = -293.51, z = 3.65 }, { x = -614.92, y = -293.04, z = 3.54 },
		{ x = -614.39, y = -298.51, z = 3.50 }, { x = -620.32, y = -299.35, z = 3.34 },
		{ x = -620.26, y = -300.70, z = 3.10 }, { x = -602.24, y = -302.45, z = 3.17 },
		{ x = -599.40, y = -301.97, z = 3.04 }, { x = -597.30, y = -303.54, z = 2.78 },
		{ x = -601.27, y = -304.15, z = 3.17 }, { x = -601.33, y = -309.15, z = 3.30 } },
	},
	{
	  door = { x = -725.24, y = -157.03, z = 2.94, h = 1.6495 },
	  server = { x = -723.98, y = -143.84, z = 2.94, h = 1.3767, hit = { x = -724.76, y = -143.69, z = 3.44 } },
	  pc = { x = -723.04, y = -144.13, z = 2.94, h = 3.4245 },
	  area = { { x = -720.89, y = -173.81, z = 3.25 }, { x = -724.89, y = -173.20, z = 2.77 },
		{ x = -725.96, y = -173.34, z = 2.74 }, { x = -725.30, y = -177.82, z = 2.80 },
		{ x = -730.40, y = -178.27, z = 3.14 }, { x = -729.02, y = -164.82, z = 2.62 },
		{ x = -730.24, y = -163.16, z = 2.80 }, { x = -730.33, y = -141.95, z = 1.57 },
		{ x = -726.71, y = -140.40, z = 2.80 }, { x = -726.67, y = -136.13, z = 3.11 },
		{ x = -722.08, y = -136.12, z = 2.90 }, { x = -722.44, y = -144.58, z = 2.58 },
		{ x = -721.33, y = -145.71, z = 2.34 }, { x = -720.37, y = -148.08, z = 2.56 },
		{ x = -719.29, y = -154.07, z = 2.56 }, { x = -721.00, y = -154.42, z = 2.57 },
		{ x = -720.93, y = -158.33, z = 2.87 }, { x = -720.75, y = -173.71, z = 2.93 } },
	},
	{
	  door = { x = -1740.97, y = -497.27, z = 4.65, h = 1.4768 },
	  server = { x = -1737.90, y = -492.57, z = 4.65, h = 1.6285, hit = { x = -1739.05, y = -492.64, z = 5.15 } },
	  pc = { x = -1737.83, y = -492.58, z = 4.65, h = 1.2775 },
	  area = { { x = -1718.36, y = -490.52, z = 4.83 }, { x = -1719.96, y = -497.82, z = 4.41 },
		{ x = -1716.38, y = -499.78, z = 4.50 }, { x = -1717.10, y = -505.56, z = 4.69 },
		{ x = -1720.46, y = -506.83, z = 4.39 }, { x = -1723.26, y = -513.78, z = 4.77 },
		{ x = -1736.83, y = -510.05, z = 4.15 }, { x = -1742.64, y = -508.98, z = 4.45 },
		{ x = -1738.24, y = -504.77, z = 4.57 }, { x = -1737.15, y = -502.38, z = 4.39 },
		{ x = -1741.68, y = -499.92, z = 4.34 }, { x = -1739.95, y = -493.71, z = 4.73 },
		{ x = -1738.38, y = -493.30, z = 4.24 }, { x = -1738.11, y = -490.29, z = 4.56 },
		{ x = -1729.65, y = -488.34, z = 4.74 }, { x = -1718.11, y = -490.40, z = 4.54 } },
	},
}

local function load_vaults(): ()
	local ok, saved = pcall(vise.storage.get, "vaults")
	saved = (ok and type(saved) == "table") and saved or {}
	-- Keep the original table identity: runtime modules close over VAULTS.
	-- Reassigning VAULTS here leaves those modules holding an empty stale table.
	table.clear(VAULTS)
	for _, b in ipairs(BUILTIN) do VAULTS[#VAULTS + 1] = b end
end

local function save_vaults(): ()
	pcall(vise.storage.set, "vaults", VAULTS)
end

local function nearest_vault(x: number, y: number, z: number, maxd: number)
	local best, bi, bd = nil, nil, maxd
	for i = 1, #VAULTS do
		local d = VAULTS[i].door
		local dd = dist(x, y, z, d.x, d.y, d.z)
		if dd < bd then best, bi, bd = VAULTS[i], i, dd end
	end
	return best, bi, bd
end

local function hex16(b): string
	local t = {}
	for i = 0, buffer.len(b) - 1 do t[#t + 1] = string.format("%02x", buffer.readu8(b, i)) end
	return table.concat(t)
end

local DOOR_KEYS = { "0x6019027016986FC1", "0xEE9320A659DC5F42", "0x88F8E77793317CE0", "0xAC811E2FB2108556" }

Vaults.last_hit = nil -- where the last ray hit: { x, y, z }
Vaults.ray_flags = nil :: number? -- what find_door may hit; -1 = everything, nil = the usual

local function find_door(ped, door)
	local rad = type(door.h) == "number" and door.h or 0
	local fx, fy = -math.sin(rad), math.cos(rad)
	local sx, sy, sz = door.x, door.y, door.z + 0.5
	local ex, ey, ez = sx + fx * CFG.door_ray_length, sy + fy * CFG.door_ray_length, sz
	local flags = Vaults.ray_flags or 16
	local probe = nat(N.LOS_PROBE, sx, sy, sz, ex, ey, ez, flags, ped, 4)
	if type(probe) ~= "number" or probe == 0 then
		if LOGS then log_("door ray: no probe handle") end
		return nil
	end
	local hit = buffer.create(64)
	local hpos = buffer.create(64)
	local hnorm = buffer.create(64)
	local hent = buffer.create(16)
	local status = nat(N.SHAPE_RESULT, probe, hit, hpos, hnorm, hent, false)
	local did = buffer.readi32(hit, 0)
	local ent = buffer.tostring(hent)
	if LOGS then log_(string.format("door ray flags=" .. tostring(flags) .. ": status=%s hit=%d at (%.2f, %.2f, %.2f) entity_valid=%s",
		tostring(status), did, buffer.readf32(hpos, 0), buffer.readf32(hpos, 4), buffer.readf32(hpos, 8),
		tostring(vise.native.handle_valid(ent)))) end
	if LOGS then log_("door ray: raw entity bytes " .. hex16(hent) .. "  raw hit " .. hex16(hit):sub(1, 16)) end
	Vaults.last_hit = { buffer.readf32(hpos, 0), buffer.readf32(hpos, 4), buffer.readf32(hpos, 8) }
	if did ~= 0 and vise.native.handle_valid(ent) then
		local model = nat(N.GET_ENTITY_MODEL, ent)
		if LOGS then log_("door ray: hit entity model " .. tostring(model)) end
		return ent, model
	end
	return nil
end

local function aim_ray(ped)
	local cx, cy, cz = nat(N.CAM_COORD)
	local rx, _, rz = nat(N.CAM_ROT, 2)
	if type(cx) ~= "number" or type(rx) ~= "number" then return nil end
	if math.abs(rx) > 6.3 or math.abs(rz) > 6.3 then rx, rz = math.rad(rx), math.rad(rz) end
	local dx, dy, dz = -math.sin(rz) * math.cos(rx), math.cos(rz) * math.cos(rx), math.sin(rx)
	local probe = nat(N.LOS_PROBE, cx, cy, cz, cx + dx * 40, cy + dy * 40, cz + dz * 40, -1, ped, 4)
	if type(probe) ~= "number" or probe == 0 then return nil end
	local hit, hpos, hnorm, hent = buffer.create(64), buffer.create(64), buffer.create(64), buffer.create(16)
	nat(N.SHAPE_RESULT, probe, hit, hpos, hnorm, hent, false)
	if buffer.readi32(hit, 0) == 0 then return nil end
	local pos = { x = buffer.readf32(hpos, 0), y = buffer.readf32(hpos, 4), z = buffer.readf32(hpos, 8) }
	local ent = buffer.tostring(hent)
	local model = vise.native.handle_valid(ent) and nat(N.GET_ENTITY_MODEL, ent) or nil
	return model, pos
end

local OPENED = {}

local function load_vault_interior(v): ()
	local ix, iy, iz
	if v.inside then
		ix, iy, iz = v.inside.x, v.inside.y, v.inside.z
	else
		local rad = type(v.door.h) == "number" and v.door.h or 0
		ix, iy, iz = v.door.x - math.sin(rad) * 3.0, v.door.y + math.cos(rad) * 3.0, v.door.z
	end
	local int = nat(N.INTERIOR_AT, ix, iy, iz)
	if LOGS then log_(string.format("vault interior at (%.1f, %.1f, %.1f) = %s", ix, iy, iz, tostring(int))) end
	if type(int) ~= "number" or int == 0 then return end
	nat(N.PIN_INTERIOR, int)
	for t = 1, 90 do
		if nat(N.INTERIOR_READY, int) == true then
			if LOGS then log_("vault interior ready after " .. t .. " tick(s)") end
			return
		end
		vise.wait(0)
	end
	if LOGS then log_("vault interior not ready after 90 ticks") end
end

-- The game's id of a small bank's vault door. ONLY for an object with one of the vault doors' own models, and once per bank: asked about anything else
-- (somebody in front of the door) OBJECT::_GET_DOOR_FROM_ENTITY reads bad memory and can end the game.
local function vault_door_id(v: any, ent: any): any
	if v and v.door_id then return v.door_id end
	if not ent or not vise.native.handle_valid(ent) then return nil end
	local model, known = string.upper(tostring(nat(N.GET_ENTITY_MODEL, ent))), false
	for _, k in DOOR_KEYS do if string.upper(k) == model then known = true end end
	if not known then return nil end
	local id = nat(N.DOOR_FROM_ENTITY, ent)
	if type(id) ~= "string" or id == "0x0000000000000000" or id == "0" then return nil end
	if v then v.door_id = id end
	return id
end
local function find_door_by_model(door)
	for i = 1, #DOOR_KEYS do
		local k = DOOR_KEYS[i]
		if nat(N.OBJ_EXISTS, door.x, door.y, door.z, 5.0, k, false) == true then
			local ent = Props.near(door.x, door.y, door.z, 5.0, k)
			if LOGS then log_("door by model " .. k .. ": present, handle_valid=" .. tostring(ent ~= nil and vise.native.handle_valid(ent))) end
			if ent ~= nil and vise.native.handle_valid(ent) then return ent, k end
		end
	end
	return nil
end

local function find_server(ped, v)
	if not v.server then return nil end
	Vaults.ray_flags = -1
	local ent = find_door(ped, v.server)
	Vaults.ray_flags = nil
	return ent
end

local SWING_DEFAULT = -1
local LAST_DOOR_REC = nil

local function open_door(ped, door, v): boolean
	local sign = (v and v.swing) or SWING_DEFAULT
	Vaults.ray_flags = -1
	local ent, model = find_door(ped, door)
	Vaults.ray_flags = nil
	if not ent then
		if v then load_vault_interior(v) end
		ent, model = find_door_by_model(door)
	end
	if not ent then
		Notice.show("no_vault_door")
		return false
	end
	local rx, ry, rz = nat(N.GET_ROT, ent, 2)
	if type(rx) ~= "number" then rx, ry, rz = 0.0, 0.0, 0.0 end
	local rec = { ent = ent, rot = { rx, ry, rz }, hidden = false }
	OPENED[#OPENED + 1] = rec

	if CFG.door_system then
		local id = vault_door_id(v, ent)
		if type(id) == "string" and id ~= "0x0000000000000000" and id ~= "0" then
			SLOW.shut_note(v, id, nat(SLOW.N_DOOR_IS_LOCKED, id) == true)
			nat(N.DOOR_FLAGS, id, true, 1, 0, 0)
			vise.wait(0)
			vise.wait(0)
			local r0 = nat(N.DOOR_GET_RATIO, id)
			if type(r0) ~= "number" then r0 = 0.0 end
			nat(N.DOOR_SET_RATIO, id, sign * 1.0, false, 2)
			local moved_ds, r = false, r0
			for _ = 1, 240 do
				vise.wait(0)
				local rr = nat(N.DOOR_GET_RATIO, id)
				if type(rr) == "number" then r = rr end
				if math.abs(r - r0) > 0.02 then moved_ds = true break end
			end
			if LOGS then log_(string.format("door system: id %s ratio %.2f -> %.2f (target %.0f) moved=%s", id, r0, r, sign, tostring(moved_ds))) end
			if moved_ds then
				rec.door_id = id
				rec.sign = sign
				rec.vault = v
				LAST_DOOR_REC = rec
				return true
			end
			nat(N.DOOR_SET_RATIO, id, r0, false, 2)
		else
			if LOGS then log_("door system: no door id for this entity (" .. tostring(id) .. ")") end
		end
	end

	local function yaw_moved(): (boolean, number?)
		local _, _, nz = nat(N.GET_ROT, ent, 2)
		if type(nz) ~= "number" then return false, nil end
		if CFG.rot_radians then
			return math.abs(((nz - rz + 3 * math.pi) % (2 * math.pi)) - math.pi) > math.rad(20), nz
		end
		return math.abs(((nz - rz + 540) % 360) - 180) > 20, nz
	end

	local moved, nz = false, nil
	if CFG.door_try_push then
	Props.hold(ent, false)
	nat(N.SET_DYNAMIC, ent, true)
	nat(N.ACT_PHYSICS, ent)
	local rad = door.h
	local fx, fy = -math.sin(rad), math.cos(rad)
	for _, dir in ipairs({ -1.0, 1.0 }) do
		for _, side in ipairs({ 0.6, -0.6 }) do
			for t = 1, 12 do
				nat(N.APPLY_FORCE, ent, 1, fx * dir * CFG.door_push, fy * dir * CFG.door_push, 0.0,
					side, 0.0, 0.0, 0, false, true, true, false, true)
				vise.wait(0)
			end
			moved, nz = yaw_moved()
			if LOGS then log_(string.format("door push dir=%.0f side=%.1f -> yaw %s (moved=%s)", dir, side, tostring(nz), tostring(moved))) end
			if moved then break end
		end
		if moved then break end
	end

	end
	if moved then Props.hold(ent, true) end
	if LOGS then log_(string.format("door swing: yaw %.1f -> %s (moved=%s, model %s)", rz, tostring(nz), tostring(moved), tostring(model))) end
	if not moved and CFG.door_hold_open then
		rec.hold = { rx, ry, rz }
		rec.target = rz + sign * (CFG.rot_radians and math.rad(CFG.door_swing_deg) or CFG.door_swing_deg)
		rec.base = rz
		rec.vault = v
		LAST_DOOR_REC = rec
		Props.solid(ent, false)
		if LOGS then log_("door: holding it open by re-applying the rotation every tick (test)") end
		return true
	end
	if not moved and CFG.door_hide_fallback then
		Props.solid(ent, false)
		Props.show(ent, false)
		rec.hidden = true
		if LOGS then log_("door: swing did not stick - hidden and collision off") end
	end
	return true
end

local function in_area(area: any, x: number, y: number, z: number): boolean
	local n = #area
	local lo, hi = math.huge, -math.huge
	for i = 1, n do lo, hi = math.min(lo, area[i].z), math.max(hi, area[i].z) end
	if z < lo - 1.5 or z > hi + 6.0 then return false end
	local inside = false
	local j = n
	for i = 1, n do
		local a, b = area[i], area[j]
		if (a.y > y) ~= (b.y > y) and x < (b.x - a.x) * (y - a.y) / (b.y - a.y) + a.x then inside = not inside end
		j = i
	end
	return inside
end

local INB = { vi = 0, n = 0, inside = false, door_int = {} :: { [number]: number } }

-- the VAULT box starts at the vault's door spot and runs into the vault (the way the door spot faces)
function SLOW.in_box(v, x: number, y: number, z: number): boolean
	local h = type(v.door.h) == "number" and v.door.h or 0
	local bx, by, bz = SLOW.center(v, "box")
	local dx, dy = x - bx, y - by
	local fwd = -dx * math.sin(h) + dy * math.cos(h)
	local side = dx * math.cos(h) + dy * math.sin(h)
	return fwd >= CFG.protect_start and fwd <= CFG.protect_start + CFG.protect_depth
		and math.abs(side - CFG.protect_side) <= CFG.protect_width / 2 and math.abs(z - bz) <= 2.0
end

local function in_bank_interior(vi: number, v, x: number, y: number, z: number): boolean
	if v.area and #v.area >= 3 then
		return in_area(v.area, x, y, z) or dist(x, y, z, v.door.x, v.door.y, v.door.z) <= 4.0
	end
	INB.n = INB.n + 1
	if INB.vi == vi and INB.n % 30 ~= 0 then return INB.inside end
	INB.vi = vi
	local di = INB.door_int[vi]
	if di == nil then
		di = nat(N.INTERIOR_AT, v.door.x, v.door.y, v.door.z)
		di = type(di) == "number" and di or 0
		INB.door_int[vi] = di
	end
	if di ~= 0 then
		local pi = nat(N.INTERIOR_AT, x, y, z)
		INB.inside = pi == di
	else
		INB.inside = dist(x, y, z, v.door.x, v.door.y, v.door.z) <= 20.0
	end
	return INB.inside
end

-- XYZ of a boundary's centre: its location plus the offset set in the menu (v.off)
function SLOW.center(v, key: string): (number, number, number)
	local base = (key == "pc" and v.pc) or v.door
	local o = v.off and v.off[key]
	return base.x + (o and o.x or 0), base.y + (o and o.y or 0), base.z + (o and o.z or 0)
end
function SLOW.spot(v, key: string): any
	local x, y, z = SLOW.center(v, key)
	return { x = x, y = y, z = z }
end
function SLOW.to(v, key: string, x: number, y: number, z: number): number
	local cx, cy, cz = SLOW.center(v, key)
	return dist(x, y, z, cx, cy, cz)
end

-- the red bank boundary: the vault's area points (the white outline). The yellow drill ring also
-- counts, because some door spots sit just outside their area. No area points: bank_radius circle.
function SLOW.in_bank(v, x: number, y: number, z: number): boolean
	if v.area and #v.area >= 3 then
		return in_area(v.area, x, y, z) or SLOW.to(v, "door", x, y, z) <= CFG.door_radius
	end
	return SLOW.to(v, "bank", x, y, z) <= CFG.bank_radius
end

-- Vault doors close again (adapted from Bank Heist Mod by SIEMIPIER, changed): after a robbery the
-- opened door used to stay open for the rest of the session, so the bank could not be drilled twice.
-- Once the player is further than CFG.leave_radius the door swings shut (and is re-locked if it was
-- locked before). The opened door ids are kept in storage so a reload still closes them.
SLOW.shut = {} :: any
SLOW.N_DOOR_IS_LOCKED = { "0x3ADEA79DDF95AD81", "u64->b" }
function SLOW.shut_save(): ()
	local out = {}
	for vi, d in SLOW.shut do out[#out + 1] = { vi = vi, id = d.id, locked = d.locked } end
	pcall(vise.storage.set, "zed_doors_open", out)
end
function SLOW.shut_note(v: any, id: string, locked: boolean): ()
	local vi = v and table.find(VAULTS, v)
	if not vi then return end
	local old = SLOW.shut[vi]
	SLOW.shut[vi] = { id = id, locked = locked or (old ~= nil and old.locked), n = 0 }
	SLOW.shut_save()
end
do
	local ok, d = pcall(vise.storage.get, "zed_doors_open")
	if ok and type(d) == "table" then
		for _, o in d do
			if type(o) == "table" and type(o.vi) == "number" and type(o.id) == "string" then SLOW.shut[o.vi] = { id = o.id, locked = o.locked == true, n = 0 } end
		end
	end
end
function SLOW.shut_far(x: number, y: number, z: number): ()
	for i = #OPENED, 1, -1 do
		local r: any = OPENED[i]
		local d = r.vault and r.vault.door
		if d and dist(x, y, z, d.x, d.y, d.z) > CFG.leave_radius then
			if r.door_id then
				nat(N.DOOR_SET_RATIO, r.door_id, 0.0, false, 2)
			elseif vise.native.handle_valid(r.ent) and nat(N.ENTITY_EXISTS, r.ent) == true then
				Props.hold(r.ent, false)
				Props.solid(r.ent, true, true)
				Props.show(r.ent, true)
			end
			table.remove(OPENED, i)
			if LOGS then log_("vault door: you left the bank, it closes again") end
		end
	end
end
function SLOW.shut_near(vi: number, near: number): ()
	local d = SLOW.shut[vi]
	if not d or S.robbed[vi] or S.pending_open == vi or S.mode ~= "idle" then return end
	for _, r in OPENED do if (r :: any).door_id == d.id then return end end
	local r = nat(N.DOOR_GET_RATIO, d.id)
	if type(r) == "number" and math.abs(r) > 0.02 and d.n < 80 then
		if d.n % 4 == 0 then nat(N.DOOR_SET_RATIO, d.id, 0.0, false, 2) end
		d.n += 1
		return
	end
	if near > 12.0 then return end
	if d.locked then nat(N.DOOR_FLAGS, d.id, true, 1, 1, 0) end
	if LOGS then log_(string.format("vault %d door: closed again, ratio %s", vi, tostring(r))) end
	SLOW.shut[vi] = nil
	SLOW.shut_save()
end

SLOW.dopen = {}
function SLOW.door_open(ped, vi: number, v, dt: number): boolean
	local c = SLOW.dopen[vi]
	if not c then c = { t = 0.0, open = false }; SLOW.dopen[vi] = c end
	c.t -= dt
	if c.t > 0 then return c.open end
	c.t = 1.0
	local id = v.door_id
	if not id then
		Vaults.ray_flags = -1
		local ent = find_door(ped, v.door)
		Vaults.ray_flags = nil
		id = vault_door_id(v, ent)
	end
	if type(id) ~= "string" or id == "0x0000000000000000" or id == "0" then c.open = false return false end
	local r = nat(N.DOOR_GET_RATIO, id)
	local open = type(r) == "number" and math.abs(r) > 0.2
	if open ~= c.open then if LOGS then log_(string.format("vault %d door: open ratio %.2f (%s)", vi, r, open and "already open" or "closed")) end end
	c.open = open
	return open
end

Vaults.OPENED = OPENED
Vaults.aim_ray = aim_ray
Vaults.find_door = find_door
Vaults.find_server = find_server
Vaults.in_bank_interior = in_bank_interior
Vaults.load_vaults = load_vaults
Vaults.nearest_vault = nearest_vault
Vaults.open_door = open_door
Vaults.save_vaults = save_vaults
return Vaults
