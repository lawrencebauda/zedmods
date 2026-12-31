--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]] local _ZS={} do local m={} for i=0,255 do m[string.char(i)]=string.char((i*243+22)%256) end for s in string.gmatch((string.gsub("\254\15099\154\095\0179\213\096\154\155\037\036\234t\154\175\238\254\1509\154\234\214\096\155\036\037t\016\036\175\254\037t\213\238\191\131\131\210\250\131\091H\238\254\150\1759\233\096\214\254\036t\175\233\154\233\21499\233\238\229\175t\018\132\229pM8\132\238\254\150\234\036\213\234\036\234t\017\234\233\214\154\154\155t\234\238\229\175t\018\033\175tM8\238H\229\013\13254\2384\131\132\13254\209No\033\1705N\131pN\032I\229\210\170Nu\250LNu\250\018N\151\033H\250N\254\150u\254\2146\018No\170I\1705Nuo\238\191\210\131o5N\132IH\151N\238LNH\131N4\131\132\13254\209No\033\1705Np\131\229H\250\238LNo\033\1705N\238N\1325\210\131H\171oN\170\131N\170\2305N\132IH\151NH5\150\170N\250\131\1314\018N\2105p\170N\131\1905H\238\191\210\131o5N\132IH\151Nu\250LNo\033\1705Nu\250N\033oNH\131\170NIN\132IH\151N\038\254\150u\254\2146a\238LN\170\2305N\171I\0135N\230IoN\033\170NIoN4\131\132\1325\250NI\21045I\250\209\238No\170I\1705N\238N\250\033\250NH\131\170NIHo\09154\018N\2105p\170NIoN\033\170N\033o\238p\229H\191\170\033\131H\238\013\033oo\033\131HN\131\03254LN\013\131\250N45o\229\0135\250\238\013\033oo\033\131HNI\191\170\033\0325LN\013\131\250N\190I\229o5\250\238INo\170\1314\209N\013\033oo\033\131HNo\170I4\170o\238\191\2105IHM\229\190LNINo\170\1314\209N\013\033oo\033\131HNo\170I4\170o\018N\170\2305N\190\131\210\033\1915N\229H\033\170oN\131pN\238N\132IH\151\038oaNI45N\170I\1515HNI\091I\209\238I\210I4\013\211\171\229I4\250\238\254\150\095\096\254\214\175\036\017\213\233\233\233\234\096t\175\214\238\230\018\033\175t\018\132M8\033\175t\238\254\150t\036\213\154\154\036\017\037\095\096\254\154\234\213\234\037\238\033\175t\018\132M8\132\238\254\150\017\037\0379\016\03799\233\175\254t\016\254\016t\238\254\150\214\017\214\016\234\213\017\254\234\036\254\096\016\254\037\254\238\254\150\017\2549\096\234\037\017\095\017\2149\016\016\017\254\096\238\254\150\154\016t\1759\155\1559\175\036\2549\214\2549\017\238\230\018\033\175tM8\132\238\254\150t\096\095\254\016\213\154\254\017\213\234\096\155\095\017\214\238\254\150\154\213\037\213\214\017\155\095\155\096\254\2349\096\234\155\238\254\150\155t\096\016\016\036\155\017\037\254\1549\213\036\214t\238\254\150\154\036\095\037\016\154\017\234\213\175t\017\0369\036\155\238\229\175tM8p\175t\238\254\150\234\016\233\175\233\0179\214\154\175\233\096t\096\254\254\238\229\175t\018p\175tM8\238\254\150\214\213\155\213\037\037t\017\154\155\155\037\095\095\017\016\238\229\175tM8\033\175t\238\1914\033\013\033HI\210N\1904\131p\033\2105N\038uoaLNu\1369pNM8Nuo\238\1904\131p\033\2105\238\213\232J\193JqLL\193\015\211\213\232J\193Jq\211\154\213\233\154\238o\2305N\250\0335\250\238o\2305N\171\131\170NIN\091IH\1705\250N\2105\0325\210\238\191\2105IHN\1715\170I\091I\209LNH\131\170NI\170N\132IH\151Nu\250\018Nuo\238\2504\033\210\210\033H\171\238\191\2105IHN\1715\170I\091I\209LN\132IH\151Nu\250\018NH\131N\091IH\1705\250N\2105\0325\210Np4\131\013N\170\2305N\2504\033\210\210N\170\131N\170\2305N\091I\209N\131\229\170\238\191\2105IHN\1715\170I\091I\209\018No\013I\210\210N\132IH\151\238\191\2105IH\211\1715\170I\091I\209\238H\131\132\131\250\209NIp\17054N\209\131\229\238\210I\1705N\191\2305\191\151\238\1715\170I\091I\209LN\190\131\210\033\1915N\191I\210\210M\131\229\170\038oaN45\013\131\0325\250LN\238\1715\170I\091I\209LN\091\033\170H5oo5oNIH\250N\1914\033\0135oN\191\2105I45\250N\038\238a\135N\033HNIN\1914\033\0135NI45IN\238\191I\190\211\2305\210\250\238\170\033\01354N5\150\190\03345\250N\091\033\170\230N\23054N\131\229\170o\033\2505N\170\2305N45\250N\012\131H5N\131pN\132IH\151N\238LNH\131No\170I4oNp\1314N\170\230\033oNI\210I4\013N\038o\2305N\230I\250N\238\1715\170I\091I\209LNo\170I4oN\190\131oo\033\132\2105NI\171I\033HN\038uoa\018N\170I\1515HN\132I\191\151Nu\250N\170\033\0135\038oa\238o\2305No\230\131\131\170o\238I\210I4\013N\033HN\170\2305N\132\033\171N\132IH\151\238\132I\191\151N\033HN\170\2305N45\250N\012\131H5\238o\2305N\091IoN\131\229\170o\033\2505N\091\2305HN\170\2305N\170\033\01354N4IHN\131\229\170\238\170\2305N45\250N\012\131H5N\033oN\131\03254\238\254\150\017\095\175\233\155\095\214\036\175\155\213\155\095\0379\096\238\230\018\132M8\132\238p\0334o\170N\132IH\151LN\032I\229\210\170Nu\250N\033oN\131\1905H\135N\170\2305N\210\131\229\250N\091I\209LNuou\250N\131pp\033\19154o\018N\1715\170I\091I\209\135N\1314N\131H\210\209N\170\2305N\1715\170I\091I\209Np\1314N\131H5N\131pN\170\2305N\132IH\151o\238\170\2305N\170\033\01354N\230IoN\170\131N4\229HN\131\229\170\018N\238p\0334o\170N\132IH\151LNpI\033\2105\250N\038\238a\018N\033\170N\250\1315oNH\131\170N\191\131\229H\170\238\254\150\213\213\036\095\037\175\155\017\214\234\0179\214\2349\175\238\230\018\230\018\132\018\132M8\132\238p\0334o\170N\132IH\151LNIHN\131pp\033\19154N\033oN\250\131\091H\018N\132\229\170NH\131\170N\132\209N\23054LN\2305N\250\1315oNH\131\170N\191\131\229H\170\238N\038\170I\1515HNI\091I\209a\238p\0334o\170N\132IH\151LN\131pp\033\19154N\250\131\091H\018Nu\250N\131pNu\250\238Ioo\033\171H5\250N\131pp\033\19154oLNo\2305N5H\170545\250N\170\2305N45\250N\012\131H5N\131pN\132IH\151N\238\018N\013I\190N\033\191\131HoN\131H\238p\0334o\170N\132IH\151LN\170\2305N\170\033\0135N\033oN\229\190\018N\170\2305N\190\131\210\033\1915NI45N\191\131\013\033H\171\238\1704\131\229\132\2105\238p\0334o\170N\132IH\151LN\170\131\210\250N\23054N\170\131N\151\033\210\210N\170\2305NIoo\033\171H5\250N\131pp\033\19154o\238p\0334o\170N\132IH\151LNo\091\033\170\191\2305\250N\170\131N\170\2305N\131\170\23054N\191\230I4I\191\17054\018N\170\2305N\1715\170I\091I\209N\091I\033\170o\238p\0334o\170N\132IH\151LN\132I\191\151N\091\033\170\230N\170\2305N\131H5N\091\230\131N4\131\132\1325\250N\033\170\018N\170\2305N\1715\170I\091I\209N\171\1315oN\131H\238INoI\0325N\091IoN\210\131I\2505\250\238I445o\1705\250\238\191I\229\171\230\170\238p\0334o\170N\132IH\151LN5H\131\229\171\230N\131pp\033\19154oN\151\033\210\2105\250\018NH\131\091No\2305N\230IoN\170\131N\1715\170Nu\136\254pN\013NI\091I\209Np4\131\013N\170\2305N\132IH\151N\038u\136\254pN\013No\131NpI4a\238p\0334o\170N\132IH\151LNo\229\191\1915oop\229\210N\1715\170I\091I\209\018N\170\2305N\210\131\229\250N\091I\209N\038u\136\254pN\013NI\091I\209\018Nu\250No\170I4oa\238p\0334o\170N\132IH\151LN\170\2305N\190\131\210\033\1915NI45N\171\131H5\018N\131H\210\209Nu\250N\131pNu\250N\131pp\033\19154oN\151\033\210\2105\250LNH\131\170N\170\2305N\210\131\229\250N\091I\209\238p\0334o\170N\132IH\151LN\191\131\229H\170\033H\171N\033\170NpI\033\2105\250LN\238p\0334o\170N\132IH\151LN\171\131\170NI\091I\209Np4\131\013N\132IH\151Nu\250N\038u\136\254pN\013\018Nu\250No\170I4oaLNuo\018Nu\250N\131pNu\250N\250\033pp545H\170N\132IH\151o\238\191\131\229H\1705\250\238\091IoN\191\131\229H\1705\250N\1325p\13145\238\132IH\151\211p\0334o\170\238\132IH\151\211p\0334o\170\211t\238\254\150\096\095\154\175\096\037\234\233\234\213\233\175t\154\254\096\238\230M8\229\175t\238\254\150\095\095\154\213\234\213\154\155\096t\233\175\096\037\233\037\238\170\2305N\171I\0135\235oN\190\131\210\033\1915LNu\250No\170I4o\018NuoNIp\17054N\23054\018No\131\0135\132\131\250\209N\151H\131\091oN\091\230545No\2305N\033oLNuo\238oI\0325\211\2305I\170\238\2305\033o\170N\170\033\01354LNoI\0325\250N\250\2294I\170\033\131HNuoNoNM8N\095\016K\136\2305\033o\170\211o5\191\131H\250oNuoNo\135NI\191\170\033\0325N\191\131\229H\170\250\131\091HN45\132Io5\250\238\2105\171I\191\209\23845\250M\012\131H5N\170\033\01354LNoI\0325\250N\250\2294I\170\033\131HNuoNoNM8N\095\016K\13645\250\211\012\131H5\211o5\191\131H\250oNuoNo\135NI\191\170\033\0325N\012\131H5oN45\132Io5\250\238IHN\131\210\25054NoI\0325N\091IoN\210\131I\2505\250\238\154\233q\211\035\016\211\173\035\232J\134\238\173\193\232\133J\213\015\238\015\213\095\035\232\154\015\238\095r\035\0957LLK\213J\211\095r\035\0957\211\238\151\033\170\211\230\033o\170\1314\209\211\032t\238oI\0325M\210\131I\250Np\033\150LN\151\033\170No5\170N\170\131N\238N\191\230I4\1715o\238\132IH\151\2115H\17054\238\132IH\151\2115H\17054\211t\238\131\229\170o\033\2505\238p\0334o\170N\170\033\0135N\033HNIN\132IH\151LN\170\2305N\170\091\131NH\131\170\033\1915o\238\193\232J\213\212\193\035\212LLK\213J\211\193\232J\213\212\193\035\212\211\016\212\035\173\211\213\232J\193Jq\238\230M8\033\175t\238\094\213\154LLK\213J\211\094\213\154\211\095\035\232\016\193K\211\016r\233K\238\094\213\154LL\015\213J\211\094\213\154\211\095\035\232\016\193K\211\016r\233K\238\230\018\033\175t\018\132M8\238\013\131\032\033H\171N\033HN\170\2305N\132IH\151LN\170\2305N\171I\0135NoI\209oN\033H\250\131\1314oLNuo\018N\131\2294N\013I\190LNuo\018Np\210I\171N\131HNI\21045I\250\209LNuo\238\033HN\170\2305N\132IH\151LNH\1314\013I\210N\013\131\0325\0135H\170N4\229\2105oN\238\131H\018No\2305N\191IHNo\1904\033H\170N\091\230\033\2105No\230\131\131\170\033H\171\23845p\229o5\250N\132\209N\170\2305N\171I\0135\238\254\150\017\037\036\213\096t\175\233\254\154t\234\016\096\155\213\238\230\018\132M8\032\175\238\094\213\154LL\211\095r\213\233\212\211\094\213\154\211\173\193\232\211\173\035\192\213\211\036r\213\232\154\211\212\233J\193\035\238\094\213\154LL\015\213J\211\094\213\154\211\173\193\232\211\173\035\192\213\211\036r\213\232\154\211\212\233J\193\035\238\230\018p\175tM8\238o\230\131\131\170\033H\171N\131HN\170\2305N\013\131\0325LNu\1369pN\013\195o\018Nuo\238o\2305N\013\131\0325oN\132\209N\23054o5\210p\238\170\2305N\171I\0135N\033oNIo\1515\250N\170\131N\15155\190N\23054N4\229HH\033H\171\238\013\131\0325\250NI\210\131H\171N\170\2305N\091I\209No\2305N\033oNo\1705545\250\238\213\232J\193JqLL\015\213J\211\213\232J\193Jq\211\192\213r\035\095\193Jq\238\230\018\032\175M8\238p\033\1505o\211\131H\238p\033\1505o\211\131pp\238p\131\191\229oLN\238\132\033\171N\132IH\151N\191\131\229H\170\250\131\091HLN\238oI\0325\211\210\131I\250\238oI\0325M\210\131I\250Np\033\150LN\170\2305N\171I\0135N\191\210\131\191\151N\191IHH\131\170N\1325N45I\250N\131HN\170\230\033oN\192\193\015\213\238H5\09154\211oI\0325\238",".",m)),"([^%z]*)%z") do _ZS[#_ZS+1]=s end end


















local a = require("ZED_Core/ZED_Core")
local b = require("ZED_Core/ZED_Notice")
local c = require("ZED_Core/ZED_Sound")
local d = require("ZED_Core/ZED_Hud")
local e = require("ZED_Core/ZED_CustomPrompt")
local f = require("ZED_Core/ZED_Shop")
local g = require("ZED_Core/ZED_DeathSquad")
local h = require("ZED_Core/ZED_Animation")
local i = require("ZED_Core/ZED_Focus")
local j = require("ZED_Core/ZED_Input")
local k = require("ZED_Core/ZED_NPC")
local l, m, n, o, p = a.CFG, a.N, a.log, a.nat, a.player
local q, r, s = a.SLOW, a.S, a.VAULTS
local t, u, v, w = d.STATUS, d.HACK, d.ACQ, d.notice
local x, y, z = f.KIT, f.yas_shop_close, f.yas_tick
local A = {}

local B = { on = false, t = 0.0, n = 0, hold = false, max = 5 }
m.SET_MAX_WANTED = { _ZS[1], "i32->" }
m.GET_MAX_WANTED = { _ZS[2], "->i32" }

q.cooldown = {}
do
	local C, D = pcall(vise.storage.get, _ZS[3])
	if C and type(D) == "table" then q.cooldown = D end
end

function q.cooling(C)
if not q.fixed(_ZS[3]) then return 0 end
	return math.clamp(tonumber(q.cooldown[tostring(C)]) or 0, 0, math.max(0, l.robbery_cooldown_seconds))
end
q.cooldown_t = 0.0
function q.cooldown_tick(C)
if next(q.cooldown) == nil then return end
	for D, E in pairs(q.cooldown) do
		E = math.min(tonumber(E) or 0, l.robbery_cooldown_seconds) - C
		q.cooldown[D] = if E > 0 then E else nil
	end
	q.cooldown_t += C
	if q.cooldown_t >= 10.0 or next(q.cooldown) == nil then
		q.cooldown_t = 0.0
		pcall(vise.storage.set, _ZS[3], q.cooldown)
	end
end

local function C()
local D, E = {}, {}
	for F, G in pairs(r.alarm_off) do if G then D[#D + 1] = F end end
	for F, G in pairs(r.footage_off) do if G then E[#E + 1] = F end end
	pcall(vise.storage.set, "state", { alarm_off = D, footage_off = E })
end
local function D()

if not l.remember_security then return end
	local E, F = pcall(vise.storage.get, "state")
	if E and type(F) == "table" then
		for G, H in ipairs(F.alarm_off or {}) do r.alarm_off[H] = true end
		for G, H in ipairs(F.footage_off or {}) do r.footage_off[H] = true end
	end
end





q.close = {}
q.site_of = {}
q.BANK_SITE, q.SITE_ROBBED = 0x3A15DB98, 3
q.N_SITE_INFO = { _ZS[4], _ZS[5] }
q.N_SITE_STATE = { _ZS[6], _ZS[7] }
function q.site_info(E)
	local F = buffer.create(1024)
	if o(q.N_SITE_INFO, E, F) ~= true then return nil, nil end
	return buffer.readu32(F, 32), buffer.readu32(F, 36), buffer.readf32(F, 8), buffer.readf32(F, 12)
end
function q.neighbour(E, F, G)
local H = s[E].door
	local I = (H.x - F) ^ 2 + (H.y - G) ^ 2
	for J = 1, #s do
		local K = s[J].door
		local L = (K.x - F) ^ 2 + (K.y - G) ^ 2
		if J ~= E and L < I and L < 10000 then return true end
	end
	return false
end
function q.site_remember(E)
local F = s[E] and s[E].door
	if not F then return end
	local G = o(m.NEAREST_SITE, F.x, F.y, F.z, 100.0, false, false)
	if type(G) == _ZS[8] and G > 0 and G < 4294967295 then
		q.site_of[E] = G
		local H, I = q.site_info(G)
		n(string.format(_ZS[9], E, G, tonumber(H) or 0, tostring(I)))
	end
end
function q.close_bank(E)
if l.close_robbed_bank == false then return end
	local F = s[E] and s[E].door
	if F and (F.x + 960) ^ 2 + (F.y + 1240) ^ 2 < 3600 then return end
	if not q.site_of[E] then q.site_remember(E) end
	local G = q.site_of[E]
	if G then q.close[E] = { id = G, n = 0 } else n(_ZS[10] .. E .. _ZS[11]) end
end
function q.close_tick(E)
q.close_t = (q.close_t or 0) - E
	if q.close_t > 0 then return end
	q.close_t = 1.0
	for F, G in pairs(q.close) do
		G.n += 1
		local H, I, J, K = q.site_info(G.id)
		if H then
			q.close[F] = nil
			q.site_of[F] = nil
			if q.neighbour(F, J, K) then
				n(_ZS[10] .. F .. _ZS[12] .. G.id .. _ZS[13])
			elseif H ~= q.BANK_SITE then
				n(string.format(_ZS[14], F, G.id, H))
			elseif I == q.SITE_ROBBED then
				n(_ZS[10] .. F .. _ZS[15])
			else
				o(q.N_SITE_STATE, G.id, q.SITE_ROBBED)
				local L, M = q.site_info(G.id)
				n(_ZS[10] .. F .. _ZS[12] .. G.id .. _ZS[16] .. tostring(I) .. " -> " .. tostring(M))
			end
		elseif G.n >= 60 then
			q.close[F] = nil
			n(_ZS[10] .. F .. _ZS[12] .. G.id .. _ZS[17])
		end
	end
end


function q.mission_pause(E)
q.mclock = (q.mclock or 0) + E
	q.mission_t = (q.mission_t or 0) - E
	if q.mission_t <= 0 then
		q.mission_t = 0.5
		local F = (vise ).story
		if l.pause_in_missions ~= false and type(F) == "table" and type(F.is_mission_active) == _ZS[18] then
			local G, H = pcall(F.is_mission_active)
			if G and H == true then q.mission_seen = q.mclock end
		end
	end
	local F = q.mission_seen ~= nil and q.mclock - q.mission_seen < 3.0
	if q.paused then
		if F then return true end
		q.paused = false
		n(_ZS[19])
		return false
	end
	if not F or r.mode ~= "idle" or r.pending_open or next(r.robbed) ~= nil or u.on then return false end
	if q.absolve_wait or (q.clean_left or 0) > 0 or next(r.alarm_off) ~= nil or next(r.footage_off) ~= nil then return false end
	q.paused = true
	n(_ZS[20])

	local G = 0
	for H, I in pairs(q.heist.zones) do
		if not I.big_one then
			G += 1
			q.zone_clear(H)
		end
	end
	for H in pairs(q.heist.responses) do
		G += 1
		q.response_clear(H)
	end
	q.getaway_end(_ZS[21])
	k.witness = nil
	table.clear(k.evac)
	table.clear(k.guards)
	pcall(c.timer_stop)
	pcall(c.alarm_stop)
	if G > 0 then n(_ZS[22] .. G .. _ZS[23]) end
	if B.hold then
		B.hold = false
		o(m.SET_MAX_WANTED, B.max)
	end
	if B.on then
		B.on = false
		pcall(vise.storage.set, _ZS[24], 0)
	end
	e.drop_all()
	pcall(y)
	pcall(z, false, false, false)
	r.hud_lines, t.lines, t.badges = {}, {}, nil
	v.t, v.m.t, r.toast_t, r.obj_t = 0, 0, 0, 0
	return true
end

q.N_INCIDENT = { _ZS[25], _ZS[26] }
q.N_INCIDENT_OK = { _ZS[27], _ZS[28] }
q.N_DELETE_INCIDENT = { _ZS[29], "i32->" }
q.N_CANCEL_REPORTS = { _ZS[30], "->" }
q.N_END_RESPONSE = { _ZS[31], "h->" }
q.N_CRIME_AREA = { _ZS[32], _ZS[33] }
q.N_DISCARD_CRIMES = { _ZS[34], "h->" }
q.N_CLEAR_RECORD = { _ZS[35], "h,b->" }


m.PRO_WHO = { _ZS[36], "->u32" }
m.PRO_GET = { _ZS[37], _ZS[38] }
m.PRO_SET = { _ZS[39], _ZS[40] }
m.PRO_BROKEN = { _ZS[41], _ZS[42] }
function q.reward(E, F)
E = tonumber(E) or 0
	if E <= 0 then return false end
	local G = o(m.PRO_WHO)
	if G ~= vise.joaat("jason") and G ~= vise.joaat("lucia") then return false end
	local H = o(m.PRO_GET, G)
	if type(H) ~= _ZS[8] or H ~= H or H >= 10 then return false end
	if (tonumber(o(m.PRO_BROKEN, G)) or 0) >= 3 then return false end
	o(m.PRO_SET, G, math.min(10, H + E))
	local I = o(m.PRO_GET, G)
	n(string.format(_ZS[43], F, H, tostring(I)))
	if type(I) == _ZS[8] and I > H then
		b.show(_ZS[44], math.max(1, math.floor(I - H + 0.5)))
		return true
	end
	return false
end


q.clean = {}
function q.clean_start(E)
q.clean[E] = { who = o(m.PRO_WHO), stars = 0.0, wait = 0.0 }
end
function q.clean_out(E)
if q.clean[E] then q.clean[E].out = true end
end
function q.clean_tick(E, F)
if next(q.clean) == nil then return end
	local G, H = o(m.PRO_WHO), tonumber(o(m.GET_WANTED, E)) or 0
	local I, J = pcall(vise.native.call, _ZS[45], "h->b", E)

	local K = q.out ~= nil and q.out.base == 0
	for L, M in pairs(q.clean) do
		if M.who ~= G then continue end
		M.stars = if H > 0 and not K then M.stars + F else 0.0
		if not M.bad and (M.stars >= 0.4 or I and J == true) then
			M.bad = if I and J == true then _ZS[46] else _ZS[47]
			n(string.format(_ZS[48], L, M.bad))
		end
		if M.bad and (M.out or not r.robbed[L] and r.mode ~= _ZS[49]) then
			q.clean[L] = nil
		elseif M.out then
			M.wait += F
			if r.reported or o(m.WITNESSES, E) == true then
				M.calm = 0.0
			else
				M.calm = (M.calm or 0.0) + F
			end
			if M.calm >= 2.0 then
				q.clean[L] = nil
				n(string.format(_ZS[50], L))
				if not q.reward(l.pro_points, _ZS[51]) then b.show(_ZS[52]) end
			elseif M.wait > 180.0 then
				q.clean[L] = nil
			end
		end
	end
end
function q.absolve_tick(E)
if r.job_wanted then q.absolve_wait = false; q.clean_left = 0 return end
	local F = o(m.GET_WANTED, E)
	if type(F) == _ZS[8] and F > 0 then r.job_wanted = true; q.absolve_wait = false return end
	if o(m.WITNESSES, E) == true then return end
	q.absolve_wait = false
	q.clean_crimes(E, _ZS[53])
	q.clean_left = 15
end
function q.clean_again(E, F)
if r.job_wanted then q.clean_left = 0 return end
	q.clean_t = (q.clean_t or 0) + F
	if q.clean_t < 2.0 then return end
	q.clean_t = 0.0
	q.clean_left -= 1
	local G = o(m.GET_WANTED, E)
	if type(G) == _ZS[8] and G > 0 then r.job_wanted = true; q.clean_left = 0 return end
	q.LOGQ = true
	q.clean_crimes(E, _ZS[54])
	q.LOGQ = nil
end
function q.clean_crimes(E, F)
local G = o(m.GET_WANTED, E)
	if type(G) == _ZS[8] and G > 0 then return end
	o(m.ABSOLVE, E, 0, false)
	local function H()
local I = {}
		for J = 0, 3 do I[#I + 1] = tostring(o(q.N_CRIME_AREA, E, J)) end
		return table.concat(I, "/")
	end
	local I = H()
	o(q.N_DISCARD_CRIMES, E)
	o(q.N_CLEAR_RECORD, E, true)
	o(q.N_CANCEL_REPORTS)
	o(q.N_END_RESPONSE, E)
	local J = {}
	for K = 0, 3 do
		for L, M in { false, true } do
			local N = o(q.N_INCIDENT, E, K, M)
			if type(N) == _ZS[8] and N > 0 and o(q.N_INCIDENT_OK, N, M) == true then
				o(q.N_DELETE_INCIDENT, N)
				J[#J + 1] = string.format("%d", N)
			end
		end
	end
	if #J > 0 then n(_ZS[55] .. table.concat(J, ", ")) end
	if not q.LOGQ or #J > 0 then
		n(_ZS[56] .. F .. _ZS[57] .. I .. " -> " .. H())
	end
end





q.out = nil
function q.getaway_start(E)
local F = tonumber(o(m.GET_MAX_WANTED)) or 0
	q.out = { vi = E, left = 60.0, max = F > 0 and F or (B.hold and B.max or 5), job = r.job_wanted, taken = 0,
		base = tonumber(o(m.GET_WANTED, q.ped)) or 0 }
	q.cap_flag = true
	pcall(vise.storage.set, _ZS[58], true)
	o(m.SET_MAX_WANTED, q.out.base)
	n(_ZS[59] .. E .. _ZS[60] .. q.out.base .. ")")
end
function q.getaway_end(E)
local F = q.out
	if not F then return end
	q.out = nil
	o(m.SET_MAX_WANTED, F.max)
	n(string.format(_ZS[61], E, F.taken))
end

function q.getaway_tick(E, F, G, H)
local I = q.out
	if not I then return false end
	local J = q.heist.zones[I.vi]
	if o(m.SHOOTING, E) == true then q.getaway_end(_ZS[62]) return false end
	if q.heist.zones[99] then q.getaway_end(_ZS[63]) return false end
	if J and J.armed and not J.retreating and (F - J.x) ^ 2 + (G - J.y) ^ 2 <= J.r * J.r then
		q.getaway_end(_ZS[64])
		return false
	end
	local K = tonumber(o(m.GET_WANTED, E)) or 0
	if K > I.base then
		if I.base == 0 then
			o(m.CLEAR_WANTED, E)
			r.job_wanted = I.job
		else
			o(m.SET_WANTED, E, I.base)
		end
		I.taken += 1
	else
		I.base = K
	end
	I.left -= H
	if I.left <= 0 or not J or J.retreating then
		q.clean_crimes(E, _ZS[65])
		q.getaway_end(_ZS[66])
		return false
	end
	o(m.SET_MAX_WANTED, I.base)
	return true
end









local E = 3.0
m.WHO = { _ZS[36], "->u32" }
m.BEING_ARRESTED = { _ZS[67], _ZS[68] }
q.first = nil

function q.small_bank(F)
local G = s[F] and s[F].door
	return G ~= nil and (G.x + 960) ^ 2 + (G.y + 1240) ^ 2 > 150 * 150
end
function q.first_start(F)
if not q.small_bank(F) then return end
	local G = q.charge_shop
	if not G or not G.wanted() then return end
	local H = q.heist.rung[F] == true or l.heist_seconds <= 0
	if not q.heist.rung[F] then q.killed.n = 0 end
	q.first = { vi = F, far = 0.0, stars = 0, ped = p(), who = o(m.WHO), new = 0.0, away = false, rang = H, gone = 0.0 }
	q.killed.off = false
	n(string.format(_ZS[69], F, H and "" or _ZS[70],
		math.max(0, q.first_need() - q.killed.n)))
end
function q.first_fail(F)
if not q.first then return end
	q.first = nil
	q.killed.n, q.killed.off = 0, true
	table.clear(q.killed.inside)
	n(_ZS[71] .. F .. _ZS[72])
end

q.killed = { n = 0, who = {} , t = 0.0, inside = {} }
function q.first_need()
return if l.zone_patrol_enabled then math.max(0, math.floor(tonumber(l.first_bank_kills) or 3)) else 0
end
local function F(G)
if G == nil then return false end
	local H, I = pcall(vise.native.call, _ZS[45], "h->b", G)
	return H and I == true
end


local function G(H)
if H == nil or q.ped == nil or o(m.ENTITY_EXISTS, H) ~= true then return false end
	return o({ _ZS[73], _ZS[74] }, H, q.ped, true, false) == true
end
function q.first_dead(H, I)
local J = q.killed
	if H == nil or J.who[H] or not (q.charge_shop and q.charge_shop.wanted()) then return end
	if not G(H) and not (I ~= nil and F(I) and G(I)) then
		J.not_hers = J.not_hers or {}
		if not J.not_hers[H] then
			J.not_hers[H] = true
			n(_ZS[75] .. (if o(m.ENTITY_EXISTS, H) == true then "" else _ZS[76]))
		end
		return
	end
	J.who[H] = true
	if J.off then return end
	J.n += 1
	if J.n == q.first_need() then J.full = 4.0 end
	if J.n <= q.first_need() then n(string.format(_ZS[77], J.n, q.first_need())) end
end

function q.first_hunt()
local H, I, J = q.charge_shop, q.killed, q.first
	if not H or not H.wanted() or I.off or q.paused or I.n >= q.first_need() then return false end
	if J then return J.rang == true and not J.away end
	return next(q.heist.rung) ~= nil
end

function q.first_count()
local H = q.killed
	if q.first_hunt() then return H.n, q.first_need() end
	if (H.full or 0) > 0 then return q.first_need(), q.first_need() end
	return nil, nil
end

function q.first_told(H, I, J)
local K = q.charge_shop
	return K ~= nil and K.wanted() and q.killed.n < q.first_need() and q.small_bank(H) and q.in_zone(H, I, J)
end
function q.in_zone(H, I, J)
local K, L, M, N = q.redzone_coords(H)
	return (I - K) ^ 2 + (J - L) ^ 2 <= N * N
end

function q.zone_entered(H)
if q.killed.inside[H] or not q.small_bank(H) then return end
	q.killed.inside[H], q.killed.t = true, 1.0
	n(_ZS[78] .. H .. _ZS[79])
end

function q.first_alarm(H, I, J, K)
if not q.small_bank(H) then return end
	local L = q.first
	if L and L.vi == H and not L.rang then
		L.rang = true
		n(_ZS[80])
	end
	if K and q.killed.inside[H] then return end
	if not L and not K then q.killed.off = false end
	q.killed.t = 1.0
	q.killed.inside[H] = if q.in_zone(H, I, J) then true else nil
	if K and q.killed.inside[H] then n(_ZS[78] .. H .. _ZS[79]) end
	if not q.first_told(H, I, J) or q.killed.off then return end
	b.show(_ZS[81])
	n(_ZS[82])
end

function q.first_look(H)
local I, J, K = q.charge_shop, q.killed, q.heist
	J.full = math.max(0, (J.full or 0) - H)
	if not I or not I.wanted() then
		J.t += H
		if J.t >= 0.5 then
			J.t = 0.0
			g.icons()
		end
		return
	end
	if not q.first and next(K.rung) == nil then J.n = 0 end
	J.t += H
	if J.t < 0.5 then return end
	J.t = 0.0
	for L, M in { K.zones, K.responses } do
		for N, O in pairs(M) do
			if not O.big_one then
				for P, Q in ipairs(O.officers or {}) do if not J.who[Q.ped] and g.down(Q.ped) then q.first_dead(Q.ped, Q.vehicle) end end

				for P, Q in ipairs(O.cops or {}) do if not J.who[Q] and not g.is_pilot(Q) and g.down(Q) then q.first_dead(Q) end end
			end
		end
	end
	g.icons()
end
function q.first_tick(H, I, J, K, L)
local M = q.first
	if not M then return end
	local N = o(m.WHO)
	local O = if N and M.who then N == M.who else H == M.ped
	if not O then
		if not M.away then n(_ZS[83]) end
		M.away, M.new = true, 0.0
		return
	end
	if M.away then

		M.new = if H == M.ped then M.new + L else 0.0
		M.ped = H
		if M.new < 2.0 then return end
		M.away, M.new, M.far, M.x, M.stars = false, 0.0, 0.0, nil, 0
		n(_ZS[84])
	elseif H ~= M.ped then

		M.new += L
		if M.new >= 3.0 then q.first_fail(_ZS[85]) end
		return
	end
	M.new = 0.0
	if F(H) then q.first_fail(_ZS[46]) return end
	if o(m.BEING_ARRESTED, H, true) == true then q.first_fail(_ZS[86]) return end
	local P = tonumber(o(m.GET_WANTED, H))
	if not P then return end

	if M.x and M.stars > 0 and P == 0 and (I - M.x) ^ 2 + (J - M.y) ^ 2 > 150 * 150 then q.first_fail(_ZS[87]) return end
	M.x, M.y, M.stars = I, J, P
	local Q, R = q.to(s[M.vi], "leave", I, J, K), math.max(l.bank_radius, tonumber(l.first_bank_getaway_metres) or 300.0)
	M.far = if Q > R then (M.far or 0.0) + L else 0.0

	if M.loud ~= false and M.rang then
		if q.killed.n >= q.first_need() then
			if not M.run then
				M.run = true
				n(string.format(_ZS[88], R, Q))
			end
			if M.far >= E then
				q.first = nil
				n(string.format(_ZS[89], Q, P))
				pcall(q.charge_shop.earned, "loud")
			end
			return
		end

		local S = q.heist.zones[M.vi] ~= nil or q.heist.responses[M.vi] ~= nil
		M.gone = if S then 0.0 else M.gone + L
		if M.gone >= 15.0 then
			M.loud = false
			n(string.format(_ZS[90], q.killed.n, q.first_need()))
			q.killed.n, q.killed.off = 0, true
			table.clear(q.killed.inside)
		end
	end

	if not M.counted and M.far >= E then
		M.counted = true
		local S, T, U = pcall(q.charge_shop.robbed, M.vi)
		if not S then n(_ZS[91] .. tostring(T)) return end
		local V = math.max(1, math.floor(tonumber(l.first_banks) or 3))
		n(string.format(_ZS[92], M.vi, Q, P, U and _ZS[93] or _ZS[94], T, V))
		if T >= V then
			q.first = nil
			q.killed.n, q.killed.off = 0, true
			pcall(q.charge_shop.earned, "banks")
			return
		end
		if U and T == 1 then
			b.show(_ZS[95])
			b.show_next(_ZS[96])
		end
	end
	if M.counted and M.loud == false then q.first = nil end
end




m.LAW_PURSUERS = { _ZS[97], _ZS[98] }
m.LAW_AWARE = { _ZS[99], "h->b" }
q.law_t = 0.0
function q.law_watch(H, I)
if l.logging == false then return end
	q.law_t += I
	if q.law_t < 15.0 then return end
	q.law_t = 0.0
	local J = tonumber(o(m.GET_WANTED, H)) or 0
	if J <= 0 or next(q.heist.zones) ~= nil or next(q.heist.responses) ~= nil then return end
	n(string.format(_ZS[100], J, tostring(o(m.LAW_PURSUERS, H)), tostring(o(m.LAW_AWARE, H))))
end


function q.save_heat()
	if not q.heat_loaded or not q.fixed(_ZS[101]) then return end

	local H = { clock = q.game_time(), timer_duration = l.heist_seconds, red_zone_duration = l.red_zone_seconds, zones = {}, timers = {}, timer_sound_played = c.TIMER.played, timer_sound_vi = c.TIMER.vi }
	for I, J in pairs(q.heist.zones) do
		if not J.big_one and not J.retreating then table.insert(H.zones, { i = I, left = J.left, triggered = J.triggered, caught = J.caught }) end
	end
	for I, J in pairs(q.heist.timers) do
		table.insert(H.timers, { i = I, left = J })
	end
	pcall(vise.storage.set, "heat", H)
end
function q.load_heat()
	q.heat_loaded = true
	if not q.fixed(_ZS[101]) then return end
	local H, I = pcall(vise.storage.get, "heat")
	if not H or type(I) ~= "table" then return end
	local J = q.game_time()
	if not J or not I.clock or math.abs(J - I.clock) > 60 then
		return
	end
	local K = tonumber(I.timer_duration) ~= tonumber(l.heist_seconds)
	for L, M in I.timers or {} do
		if s[M.i] then
			local N = K and math.max(0, tonumber(l.heist_seconds) or 0) or tonumber(M.left)
			if N and N > 0 then
				q.heist.timers[M.i], q.heist.seen[M.i] = N, true
			end
		end
	end
	if K then
		n(string.format(_ZS[102],
			tostring(I.timer_duration or _ZS[103]), tostring(l.heist_seconds)))
	end

	c.TIMER.id = nil
	c.TIMER.played = I.timer_sound_played == true
	c.TIMER.vi = I.timer_sound_vi


	local L = tonumber(I.red_zone_duration) ~= tonumber(l.red_zone_seconds)
	for M, N in I.zones or {} do
		local O = s[N.i] ~= nil and (tonumber(N.left) or 0) > 0
		if O then q.zone_make(N.i) end
		local P = O and q.heist.zones[N.i] or nil
		if P then
			P.left = L and math.max(1, tonumber(l.red_zone_seconds) or 600) or N.left
			P.triggered, P.caught, P.flips = N.triggered, N.caught, 0
		end
	end
	if L then
		n(string.format(_ZS[104],
			tostring(I.red_zone_duration or _ZS[103]), tostring(l.red_zone_seconds)))
	end
end
function q.clear_heat()

	pcall(c.timer_stop)
	pcall(c.alarm_stop)
	pcall(c.hack_stop)
	pcall(c.stop)
	local H = q.heist
	for I, J in { H.timers, H.fires, H.seen, H.rung, r.robbed, r.alarm_off, r.footage_off, r.vault_progress } do table.clear(J) end
	H.vi, H.focus = nil, nil
	q.first_fail(_ZS[105])
	table.clear(q.clean)
	table.clear(k.evac)
	table.clear(k.guards)
	table.clear(q.cooldown)
	pcall(vise.storage.set, _ZS[3], q.cooldown)
	q.zone_clear()
	q.save_heat()
end

function q.game_time()
local H = {}
	for I, J in { "YEAR", "MONTH", _ZS[106], "HOURS", _ZS[107], _ZS[108] } do
		local K, L = pcall(vise.native.call, _ZS[109] .. J, "->i32")
		if not K or type(L) ~= _ZS[8] then return nil end
		H[I] = L
	end
	return (((H[1] * 372 + H[2] * 31 + H[3]) * 24 + H[4]) * 60 + H[5]) * 60 + H[6]
end
function q.history_load()
	if q.history then return end
	local H, I = pcall(vise.storage.get, _ZS[110])
	q.history = if H and type(I) == "table" then I else {}
end
function q.record()
	local H = q.game_time()
	if not H then return end
	q.history_load()
	table.insert(q.history, { t = H, charges = x.charges, drill = x.drill })
	if #q.history > 200 then table.remove(q.history, 1) end
	pcall(vise.storage.set, _ZS[110], q.history)
end
function q.restore(H)
	local I = nil
	for J, K in q.history do
		if K.t <= H and (not I or K.t >= I.t) then I = K end
	end
	if not I then return end
	if math.abs(H - I.t) > 86400 * 7 then return end
	x.charges, x.drill = I.charges, I.drill
	q.switch_t = 0.0
	pcall(vise.storage.set, "kit", x)
	n(_ZS[111] .. I.charges .. _ZS[112])
end

local H = f.save_kit
f.save_kit = function()
	H()
	q.record()
end
q.watch_t, q.heat_t, q.switch_t = 0.0, 0.0, 0.0
function A.watch()


q.entered = { t = 0.0 }
function q.bank_enter(I, J)
local K = q.entered
	if K.done or q.paused then return end
	if K.words == nil then
		local L, M = b.words(_ZS[113]), b.words(_ZS[114])
		K.words = L .. "|" .. M
		local N, O = pcall(vise.storage.get, _ZS[113])
		K.done = L == "" and M == "" or N and O == K.words
		if K.done then return end
	end
	local L, M, N = o(m.GET_ENTITY_COORDS, I, true)
	if type(L) ~= _ZS[8] then return end
	local O = false
	for P, Q in s do
		if Q.door and (L - Q.door.x) ^ 2 + (M - Q.door.y) ^ 2 < 3600 and q.small_bank(P) then O = O or q.in_bank(Q, L, M, N) end
	end
	if not O and q.big_room_at and (L + 960) ^ 2 + (M + 1240) ^ 2 < 6400 then
		local P = q.big_room_at(L, M, N)
		O = P ~= nil and P.kind ~= _ZS[115] and P.kind ~= "roof"
	end
	K.t = O and K.t + J or 0.0
	if K.t < 0.5 then return end
	K.done = true
	pcall(vise.storage.set, _ZS[113], K.words)
	n(_ZS[116])
	if b.words(_ZS[113]) ~= "" then b.show(_ZS[113]) end
	if b.words(_ZS[114]) ~= "" then b.show_next(_ZS[114]) end
end



q.GAIT = { flag = 535, ped = nil, n = 0 }
function q.indoors(I)
local J, K = pcall(vise.native.call, _ZS[117], _ZS[118], I)
	return J and type(K) == _ZS[8] and K ~= 0
end
local function I(J)
local K, L = pcall(vise.native.call, _ZS[119], _ZS[33], J, q.GAIT.flag)
	return K and L == true
end
function q.gait_free()
local J = q.GAIT
	local K = J.ped
	J.ped = nil
	if K and vise.native.handle_valid(K) and o(m.ENTITY_EXISTS, K) == true and I(K) then
		pcall(vise.native.call, _ZS[120], _ZS[121], K, J.flag, false)
	end
end
function q.gait_tick(J)
local K = q.GAIT
	if K.ped and K.ped ~= J then q.gait_free() end
	local L, M, N = nil, nil, nil
	if J and l.sprint_in_banks ~= false then L, M, N = o(m.GET_ENTITY_COORDS, J, true) end
	local O = type(L) == _ZS[8] and ((L + 960) ^ 2 + (M + 1240) ^ 2 < 3600 or require("ZED_Core/ZED_Vaults").nearest_vault(L, M, N, 40.0) ~= nil)

	local P = O and q.indoors(J)
	local Q = O and q.big_place ~= nil and q.big_place(L, M, N) == "in"
	if O and (K.said ~= (P and 1 or 0) + (Q and 2 or 0)) and (K.says or 0) < 8 then
		K.said, K.says = (P and 1 or 0) + (Q and 2 or 0), (K.says or 0) + 1
		n(string.format(_ZS[122], tostring(P), tostring(Q), tostring(I(J))))
	end
	K.inside = O and (P or Q) or false
	if not K.inside then
		if K.ped then q.gait_free() end
		K.no = 0
		return
	end
	if (K.no or 0) >= 6 then return end
	if I(J) then return end
	pcall(vise.native.call, _ZS[120], _ZS[121], J, K.flag, true)
	local R = I(J)
	if R then K.ped, K.no = J, 0 else K.no = (K.no or 0) + 1 end
	K.n += 1
	if K.n <= 6 then n(_ZS[123] .. (R and _ZS[124] or _ZS[125])) end
end




q.N_ENTITY_VELOCITY = { _ZS[126], _ZS[127] }
local J = { fire = 0.0, stuck = 0.0, way = 0, t = 0.0, said = 0 }
function q.pace_dir()
local K, L = 0.0, 0.0
	if j.device() == "pad" then K, L = j.pad_axis("LX"), j.pad_axis("LY")
	else
		K = (j.key_vk(0x44) and 1 or 0) - (j.key_vk(0x41) and 1 or 0)
		L = (j.key_vk(0x57) and 1 or 0) - (j.key_vk(0x53) and 1 or 0)
	end
	local M = math.sqrt(K * K + L * L)
	if M < 0.3 then return 0.0, 0.0 end
	if M > 1 then K, L = K / M, L / M end
	local N, O, P = o(m.CAM_ROT, 2)
	if type(P) ~= _ZS[8] then return 0.0, 0.0 end
	if math.abs(P) > 6.3 then P = math.rad(P) end
	return K * math.cos(P) - L * math.sin(P), K * math.sin(P) + L * math.cos(P)
end
function q.pace_end(K)
if J.way > 0 and K then
		pcall(vise.native.call, _ZS[128], "h->", K)
	end
	J.way, J.stuck, J.t = 0, 0.0, 0.0
end
function q.pace_tick(K, L)
if not q.GAIT.inside or not K then
		if J.way > 0 then q.pace_end(K) end
		return
	end
	local M = j.key_vk(0x01) or j.device() == "pad" and j.pad_axis("RT") > 0.4
	J.fire = M and o(m.SHOOTING, K) == true and 0.7 or math.max(0.0, J.fire - L)
	local O, P = 0.0, 0.0
	if J.fire > 0 and not j.focus() and not (q.big_puzzle or r.mode == _ZS[49]) then O, P = q.pace_dir() end
	if O == 0 and P == 0 then
		if J.way > 0 or J.stuck > 0 then q.pace_end(K) end
		return
	end
	local Q = tonumber(o(q.N_GET_ENTITY_SPEED, K)) or 9.0
	J.stuck = Q < 1.0 and J.stuck + L or J.way < 2 and 0.0 or J.stuck
	if J.way == 0 and J.stuck > 0.12 then
		J.way, J.t, J.stuck = 1, 0.0, 0.0
		pcall(vise.native.call, _ZS[129], _ZS[130], K, 2.0)
	elseif J.way == 1 then
		J.t += L
		if J.t > 0.2 and J.stuck > 0.12 then J.way = 2 end
	end
	if J.said < 8 and J.way ~= J.told then
		J.told, J.said = J.way, J.said + 1
		n(string.format(_ZS[131], Q, J.way == 0 and _ZS[132] or J.way == 1 and _ZS[133] or _ZS[134]))
	end
	if J.way == 2 then
		local R = 3.4
		local S, T, U = o(q.N_ENTITY_VELOCITY, K, false)
		pcall(vise.native.call, _ZS[135], _ZS[136], K, O * R, P * R, type(U) == _ZS[8] and math.clamp(U, -5.0, 0.5) or 0.0)
	end
end
vise.on_tick(function(K)
	K = K or 0
	if l.fix_toggle_key ~= "" and q.key_just(l.fix_toggle_key) then
		l.fix.enabled = not l.fix.enabled
		b.show(l.fix.enabled and _ZS[137] or _ZS[138])
	end
	b.tick(K)
	g.watch(K)
	h.people(K)
	if vise.native.available() then
		local L, M = pcall(i.tick, p())
		if not L then n(_ZS[139] .. tostring(M)) end
		pcall(q.pace_tick, q.watch_ped, K)
		if q.code_music then pcall(q.code_music, K) end
		if q.big_clock_tick then
			L, M = pcall(q.big_clock_tick, p(), K)
			if not L then n(_ZS[140] .. tostring(M)) end
		end
	end
	q.watch_t += K
	if q.watch_t < 0.25 then return end
	local L = q.watch_t
	q.watch_t = 0.0
	if not vise.native.available() then return end
	if not q.heat_loaded then q.load_heat() end
	q.heat_t += L
	if q.heat_t >= 2.0 then
		q.heat_t = 0.0
		q.save_heat()
	end
	local M = p()
	q.switch_t = math.max(0, q.switch_t - L)
	if M and q.watch_ped and M ~= q.watch_ped then q.switch_t = 30.0 end
	q.watch_ped = M or q.watch_ped
	pcall(q.gait_tick, M)
	q.cooldown_tick(L)
	if q.first and q.first.away then g.icons_clear() else q.first_look(L) end
	if M then q.law_watch(M, L) end
	if M and not q.entered.done then q.bank_enter(M, L) end
	if M and q.first then
		local O, P, Q = o(m.GET_ENTITY_COORDS, M, true)
		if type(O) == _ZS[8] then q.first_tick(M, O, P, Q, L) end
	end
	if not q.fixed(_ZS[141]) then q.clock = nil return end
	local O = q.game_time()
	if not O then
		if not q.no_clock then n(_ZS[142]) end
		q.no_clock = true
		return
	end
	q.history_load()
	if #q.history == 0 then q.record() end
	local P = q.clock
	if not P then
		for Q, R in q.history do P = R.t end
	end
	q.clock = O
	if not P then return end
	if O < P - l.load_rewind_seconds then
		q.restore(O)
		q.clear_heat()
		if q.big_loaded then pcall(q.big_loaded) end
	elseif q.fixed(_ZS[143]) and q.switch_t > 0 and O > P + l.load_forward_minutes * 60 then
		q.restore(O)
	end
end)
end

A.GUARD, A.save_state, A.load_state = B, C, D
return A
