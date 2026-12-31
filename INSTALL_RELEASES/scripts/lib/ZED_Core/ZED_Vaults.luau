--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]] local _ZS={} do local m={} for i=0,255 do m[string.char(i)]=string.char((i*119+45)%256) end for s in string.gmatch((string.gsub("\063l\248y\177j\133\213\205\127\213\028T\213c\198\213\028\127T\013\127\239\026\028\133\213\205\168\168T\170c\213\140\1278Ta\0268\239\241c\133\213\205\013\013\239\013\168\198\198\198T\170\170\028\198\026\168\213\133\213\205\140\026\013\028\028\168c\239\211c\028\213\01388\127\133\007\248\192\179\136\035\133ANN\035e\035l\020\155e\007Ne\149\035N\179\136e\093l\007Ay\136\133ANN\035e\035l\020e\207yl\022jp\133\155ej\177l\177\248jp\200je\093\164\177p\200Ael\177e\157\200Gc\207\185e\200Gc\207\185e\200Gc\207\228e\136\007\177\164\177\020\222\063ly\164Ap\200j\133ANN\035e\035l\020\155e\035l\134e\136\007\177\164\177\020e\179\020\177\136je\133ee\035l\134e\093\164\177e\133ANN\035e\035l\020\155e\093\164\177e\136\007\177\164\177\020e\192NA\136ye\133\063l\248y\177e\164\007\177\136\035\164N\035el\177e\157\200G\028\207\185e\200G\028\207\185e\200G\028\207\228epe\200j\133\063l\248y\177e\164\007\177\136\035\164N\035e\035\136lA\020el\207\177\136\035e\133e\177\164\2502\157j\228\133\063l\248y\177e\164\007\177\136\035\164N\035e\007N\177e\035\136lA\020el\207\177\136\035eT\213e\177\164\2502j\133j\177\035\164\007\022\133\213\205\213\213\213\213\213\213\213\213\213\213\213\213\213\213\213\213\133ANN\035e\179\020e\192NA\136ye\133\155e\149\035\136j\136\007\177\185e\093l\007Ay\136\222\063ly\164Ap\133\007N\222\063l\248y\177\222ANN\035\133ANN\035ej\020j\177\136\192\155e\164Ae\200je\035l\177\164Ne\200Gc\207e\000\183e\200Gc\207e\157\177l\035\022\136\177e\200G\213\207\228e\192N\063\136Ap\200j\133ANN\035ej\020j\177\136\192\155e\007NeANN\035e\164Ae\207N\035e\177\093\164je\136\007\177\164\177\020e\157\133ANN\035e\149\248j\093eA\164\035p\200G\213\207ej\164A\136p\200G\028\207e\000\183e\020l\134e\200je\157\192N\063\136Ap\200j\228\133ANN\035ej\134\164\007\022\155e\020l\134e\200G\028\207e\000\183e\200je\157\192N\063\136Ap\200j\185e\192NA\136ye\200j\228\133ANN\035\155e\093NyA\164\007\022e\164\177eN\149\136\007e\179\020e\035\136\000l\149\149y\020\164\007\022e\177\093\136e\035N\177l\177\164N\007e\136\063\136\035\020e\177\164\2502e\157\177\136j\177\228\133ANN\035\155ej\134\164\007\022eA\164Ae\007N\177ej\177\164\2502e\000e\093\164AA\136\007el\007Ae\250Nyy\164j\164N\007eN\207\207\133\213\205\170\140a\168\140\198Taa\239T8\140a\013\028\133\248\127\241\000\183\179\133\091\136A\222ANN\035j\222N\149\136\007\133\063l\248y\177eANN\035\155e\020N\248ey\136\207\177e\177\093\136e\179l\0072\185e\164\177e\250yNj\136jel\022l\164\007\133\063l\248y\177e\200AeANN\035\155e\250yNj\136Ael\022l\164\007\185e\035l\177\164Ne\200j\133\063l\248y\177e\200AeANN\035\155eN\149\136\007e\035l\177\164Ne\200Gc\207e\157\200j\228\133ly\035\136lA\020eN\149\136\007\133\250yNj\136A\133",".",m)),"([^%z]*)%z") do _ZS[#_ZS+1]=s end end













local a = require("ZED_Core/ZED_Core")
local b = require("ZED_Core/ZED_Props")
local c = require("ZED_Core/ZED_Notice")
local d = require("ZED_Core/ZED_Hud")
local e, f, g, h, i = a.CFG, a.N, a.log, a.nat, a.dist
local j, k, l, m = a.SLOW, a.S, a.VAULTS, d.ACQ
local n = {}

local o = {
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

local function p()
local q, r = pcall(vise.storage.get, _ZS[1])
	r = (q and type(r) == "table") and r or {}


	table.clear(l)
	for s, t in ipairs(o) do l[#l + 1] = t end
end

local function q()
pcall(vise.storage.set, _ZS[1], l)
end

local function r(s, t, u, v)
	local w, x, y = nil, nil, v
	for z = 1, #l do
		local A = l[z].door
		local B = i(s, t, u, A.x, A.y, A.z)
		if B < y then w, x, y = l[z], z, B end
	end
	return w, x, y
end

local function s(t)
local u = {}
	for v = 0, buffer.len(t) - 1 do u[#u + 1] = string.format("%02x", buffer.readu8(t, v)) end
	return table.concat(u)
end

local t = { _ZS[2], _ZS[3], _ZS[4], _ZS[5] }

n.last_hit = nil
n.ray_flags = nil

local function u(v, w)
	local x = type(w.h) == _ZS[6] and w.h or 0
	local y, z = -math.sin(x), math.cos(x)
	local A, B, C = w.x, w.y, w.z + 0.5
	local D, E, F = A + y * e.door_ray_length, B + z * e.door_ray_length, C
	local G = n.ray_flags or 16
	local H = h(f.LOS_PROBE, A, B, C, D, E, F, G, v, 4)
	if type(H) ~= _ZS[6] or H == 0 then
		g(_ZS[7])
		return nil
	end
	local I = buffer.create(64)
	local J = buffer.create(64)
	local K = buffer.create(64)
	local L = buffer.create(16)
	local M = h(f.SHAPE_RESULT, H, I, J, K, L, false)
	local N = buffer.readi32(I, 0)
	local O = buffer.tostring(L)
	g(string.format(_ZS[8] .. tostring(G) .. _ZS[9],
		tostring(M), N, buffer.readf32(J, 0), buffer.readf32(J, 4), buffer.readf32(J, 8),
		tostring(vise.native.handle_valid(O))))
	g(_ZS[10] .. s(L) .. _ZS[11] .. s(I):sub(1, 16))
	n.last_hit = { buffer.readf32(J, 0), buffer.readf32(J, 4), buffer.readf32(J, 8) }
	if N ~= 0 and vise.native.handle_valid(O) then
		local P = h(f.GET_ENTITY_MODEL, O)
		g(_ZS[12] .. tostring(P))
		return O, P
	end
	return nil
end

local function v(w)
	local x, y, z = h(f.CAM_COORD)
	local A, B, C = h(f.CAM_ROT, 2)
	if type(x) ~= _ZS[6] or type(A) ~= _ZS[6] then return nil end
	if math.abs(A) > 6.3 or math.abs(C) > 6.3 then A, C = math.rad(A), math.rad(C) end
	local D, E, F = -math.sin(C) * math.cos(A), math.cos(C) * math.cos(A), math.sin(A)
	local G = h(f.LOS_PROBE, x, y, z, x + D * 40, y + E * 40, z + F * 40, -1, w, 4)
	if type(G) ~= _ZS[6] or G == 0 then return nil end
	local H, I, J, K = buffer.create(64), buffer.create(64), buffer.create(64), buffer.create(16)
	h(f.SHAPE_RESULT, G, H, I, J, K, false)
	if buffer.readi32(H, 0) == 0 then return nil end
	local L = { x = buffer.readf32(I, 0), y = buffer.readf32(I, 4), z = buffer.readf32(I, 8) }
	local M = buffer.tostring(K)
	local N = vise.native.handle_valid(M) and h(f.GET_ENTITY_MODEL, M) or nil
	return N, L
end

local w = {}

local function x(y)
local z, A, B
	if y.inside then
		z, A, B = y.inside.x, y.inside.y, y.inside.z
	else
		local C = type(y.door.h) == _ZS[6] and y.door.h or 0
		z, A, B = y.door.x - math.sin(C) * 3.0, y.door.y + math.cos(C) * 3.0, y.door.z
	end
	local C = h(f.INTERIOR_AT, z, A, B)
	g(string.format(_ZS[13], z, A, B, tostring(C)))
	if type(C) ~= _ZS[6] or C == 0 then return end
	h(f.PIN_INTERIOR, C)
	for D = 1, 90 do
		if h(f.INTERIOR_READY, C) == true then
			g(_ZS[14] .. D .. _ZS[15])
			return
		end
		vise.wait(0)
	end
	g(_ZS[16])
end



local function y(z, A)
if z and z.door_id then return z.door_id end
	if not A or not vise.native.handle_valid(A) then return nil end
	local B, C = string.upper(tostring(h(f.GET_ENTITY_MODEL, A))), false
	for D, E in t do if string.upper(E) == B then C = true end end
	if not C then return nil end
	local D = h(f.DOOR_FROM_ENTITY, A)
	if type(D) ~= _ZS[17] or D == _ZS[18] or D == "0" then return nil end
	if z then z.door_id = D end
	return D
end
local function z(A)
	for B = 1, #t do
		local C = t[B]
		if h(f.OBJ_EXISTS, A.x, A.y, A.z, 5.0, C, false) == true then
			local D = b.near(A.x, A.y, A.z, 5.0, C)
			g(_ZS[19] .. C .. _ZS[20] .. tostring(D ~= nil and vise.native.handle_valid(D)))
			if D ~= nil and vise.native.handle_valid(D) then return D, C end
		end
	end
	return nil
end

local function A(B, C)
	if not C.server then return nil end
	n.ray_flags = -1
	local D = u(B, C.server)
	n.ray_flags = nil
	return D
end

local B = -1
local C = nil

local function D(E, F, G)
local H = (G and G.swing) or B
	n.ray_flags = -1
	local I, J = u(E, F)
	n.ray_flags = nil
	if not I then
		if G then x(G) end
		I, J = z(F)
	end
	if not I then
		c.show(_ZS[21])
		return false
	end
	local K, L, M = h(f.GET_ROT, I, 2)
	if type(K) ~= _ZS[6] then K, L, M = 0.0, 0.0, 0.0 end
	local N = { ent = I, rot = { K, L, M }, hidden = false }
	w[#w + 1] = N

	if e.door_system then
		local O = y(G, I)
		if type(O) == _ZS[17] and O ~= _ZS[18] and O ~= "0" then
			j.shut_note(G, O, h(j.N_DOOR_IS_LOCKED, O) == true)
			h(f.DOOR_FLAGS, O, true, 1, 0, 0)
			vise.wait(0)
			vise.wait(0)
			local P = h(f.DOOR_GET_RATIO, O)
			if type(P) ~= _ZS[6] then P = 0.0 end
			h(f.DOOR_SET_RATIO, O, H * 1.0, false, 2)
			local Q, R = false, P
			for S = 1, 240 do
				vise.wait(0)
				local T = h(f.DOOR_GET_RATIO, O)
				if type(T) == _ZS[6] then R = T end
				if math.abs(R - P) > 0.02 then Q = true break end
			end
			g(string.format(_ZS[22], O, P, R, H, tostring(Q)))
			if Q then
				N.door_id = O
				N.sign = H
				N.vault = G
				C = N
				return true
			end
			h(f.DOOR_SET_RATIO, O, P, false, 2)
		else
			g(_ZS[23] .. tostring(O) .. ")")
		end
	end

	local function O()
local P, Q, R = h(f.GET_ROT, I, 2)
		if type(R) ~= _ZS[6] then return false, nil end
		if e.rot_radians then
			return math.abs(((R - M + 3 * math.pi) % (2 * math.pi)) - math.pi) > math.rad(20), R
		end
		return math.abs(((R - M + 540) % 360) - 180) > 20, R
	end

	local Q, R = false, nil
	if e.door_try_push then
	b.hold(I, false)
	h(f.SET_DYNAMIC, I, true)
	h(f.ACT_PHYSICS, I)
	local S = F.h
	local T, U = -math.sin(S), math.cos(S)
	for V, W in ipairs({ -1.0, 1.0 }) do
		for X, Y in ipairs({ 0.6, -0.6 }) do
			for Z = 1, 12 do
				h(f.APPLY_FORCE, I, 1, T * W * e.door_push, U * W * e.door_push, 0.0,
					Y, 0.0, 0.0, 0, false, true, true, false, true)
				vise.wait(0)
			end
			Q, R = O()
			g(string.format(_ZS[24], W, Y, tostring(R), tostring(Q)))
			if Q then break end
		end
		if Q then break end
	end

	end
	if Q then b.hold(I, true) end
	g(string.format(_ZS[25], M, tostring(R), tostring(Q), tostring(J)))
	if not Q and e.door_hold_open then
		N.hold = { K, L, M }
		N.target = M + H * (e.rot_radians and math.rad(e.door_swing_deg) or e.door_swing_deg)
		N.base = M
		N.vault = G
		C = N
		b.solid(I, false)
		g(_ZS[26])
		return true
	end
	if not Q and e.door_hide_fallback then
		b.solid(I, false)
		b.show(I, false)
		N.hidden = true
		g(_ZS[27])
	end
	return true
end

local function E(F, G, H, I)
local J = #F
	local K, L = math.huge, -math.huge
	for M = 1, J do K, L = math.min(K, F[M].z), math.max(L, F[M].z) end
	if I < K - 1.5 or I > L + 6.0 then return false end
	local M = false
	local N = J
	for O = 1, J do
		local Q, R = F[O], F[N]
		if (Q.y > H) ~= (R.y > H) and G < (R.x - Q.x) * (H - Q.y) / (R.y - Q.y) + Q.x then M = not M end
		N = O
	end
	return M
end

local F = { vi = 0, n = 0, inside = false, door_int = {} }


function j.in_box(G, H, I, J)
local K = type(G.door.h) == _ZS[6] and G.door.h or 0
	local L, M, N = j.center(G, "box")
	local O, Q = H - L, I - M
	local R = -O * math.sin(K) + Q * math.cos(K)
	local S = O * math.cos(K) + Q * math.sin(K)
	return R >= e.protect_start and R <= e.protect_start + e.protect_depth
		and math.abs(S - e.protect_side) <= e.protect_width / 2 and math.abs(J - N) <= 2.0
end

local function G(H, I, J, K, L)
if I.area and #I.area >= 3 then
		return E(I.area, J, K, L) or i(J, K, L, I.door.x, I.door.y, I.door.z) <= 4.0
	end
	F.n = F.n + 1
	if F.vi == H and F.n % 30 ~= 0 then return F.inside end
	F.vi = H
	local M = F.door_int[H]
	if M == nil then
		M = h(f.INTERIOR_AT, I.door.x, I.door.y, I.door.z)
		M = type(M) == _ZS[6] and M or 0
		F.door_int[H] = M
	end
	if M ~= 0 then
		local N = h(f.INTERIOR_AT, J, K, L)
		F.inside = N == M
	else
		F.inside = i(J, K, L, I.door.x, I.door.y, I.door.z) <= 20.0
	end
	return F.inside
end


function j.center(H, I)
local J = (I == "pc" and H.pc) or H.door
	local K = H.off and H.off[I]
	return J.x + (K and K.x or 0), J.y + (K and K.y or 0), J.z + (K and K.z or 0)
end
function j.spot(H, I)
local J, K, L = j.center(H, I)
	return { x = J, y = K, z = L }
end
function j.to(H, I, J, K, L)
local M, N, O = j.center(H, I)
	return i(J, K, L, M, N, O)
end



function j.in_bank(H, I, J, K)
if H.area and #H.area >= 3 then
		return E(H.area, I, J, K) or j.to(H, "door", I, J, K) <= e.door_radius
	end
	return j.to(H, "bank", I, J, K) <= e.bank_radius
end





j.shut = {}
j.N_DOOR_IS_LOCKED = { _ZS[28], _ZS[29] }
function j.shut_save()
local H = {}
	for I, J in j.shut do H[#H + 1] = { vi = I, id = J.id, locked = J.locked } end
	pcall(vise.storage.set, _ZS[30], H)
end
function j.shut_note(H, I, J)
local K = H and table.find(l, H)
	if not K then return end
	local L = j.shut[K]
	j.shut[K] = { id = I, locked = J or (L ~= nil and L.locked), n = 0 }
	j.shut_save()
end
do
	local H, I = pcall(vise.storage.get, _ZS[30])
	if H and type(I) == "table" then
		for J, K in I do
			if type(K) == "table" and type(K.vi) == _ZS[6] and type(K.id) == _ZS[17] then j.shut[K.vi] = { id = K.id, locked = K.locked == true, n = 0 } end
		end
	end
end
function j.shut_far(H, I, J)
for K = #w, 1, -1 do
		local L= w[K]
		local M = L.vault and L.vault.door
		if M and i(H, I, J, M.x, M.y, M.z) > e.leave_radius then
			if L.door_id then
				h(f.DOOR_SET_RATIO, L.door_id, 0.0, false, 2)
			elseif vise.native.handle_valid(L.ent) and h(f.ENTITY_EXISTS, L.ent) == true then
				b.hold(L.ent, false)
				b.solid(L.ent, true, true)
				b.show(L.ent, true)
			end
			table.remove(w, K)
			g(_ZS[31])
		end
	end
end
function j.shut_near(H, I)
local J = j.shut[H]
	if not J or k.robbed[H] or k.pending_open == H or k.mode ~= "idle" then return end
	for K, L in w do if (L ).door_id == J.id then return end end
	local K = h(f.DOOR_GET_RATIO, J.id)
	if type(K) == _ZS[6] and math.abs(K) > 0.02 and J.n < 80 then
		if J.n % 4 == 0 then h(f.DOOR_SET_RATIO, J.id, 0.0, false, 2) end
		J.n += 1
		return
	end
	if I > 12.0 then return end
	if J.locked then h(f.DOOR_FLAGS, J.id, true, 1, 1, 0) end
	g(string.format(_ZS[32], H, tostring(K)))
	j.shut[H] = nil
	j.shut_save()
end

j.dopen = {}
function j.door_open(H, I, J, K)
local L = j.dopen[I]
	if not L then L = { t = 0.0, open = false }; j.dopen[I] = L end
	L.t -= K
	if L.t > 0 then return L.open end
	L.t = 1.0
	local M = J.door_id
	if not M then
		n.ray_flags = -1
		local N = u(H, J.door)
		n.ray_flags = nil
		M = y(J, N)
	end
	if type(M) ~= _ZS[17] or M == _ZS[18] or M == "0" then L.open = false return false end
	local N = h(f.DOOR_GET_RATIO, M)
	local O = type(N) == _ZS[6] and math.abs(N) > 0.2
	if O ~= L.open then g(string.format(_ZS[33], I, N, O and _ZS[34] or _ZS[35])) end
	L.open = O
	return O
end

n.OPENED = w
n.aim_ray = v
n.find_door = u
n.find_server = A
n.in_bank_interior = G
n.load_vaults = p
n.nearest_vault = r
n.open_door = D
n.save_vaults = q
return n
