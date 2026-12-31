--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]] local _ZS={} do local m={} for i=0,255 do m[string.char(i)]=string.char((i*15+223)%256) end for s in string.gmatch((string.gsub("\024\093\126\127\007\246\092L\245\245\024\058\059\128L\092\093\058\058\161\128\092\144\144\093K\128\041\093\144\178\128\008\144\093\195K\128\092\144\144\093K\207\249l\227M\010\009\227M\010\009\210\177M\207\129\010\146M\026\061\207\196\213\058K\128m\094\129\180\007\026\214\044\027\162\175\058L\127\175M\163\214\095\175\060\061\026\094\027\214p\129\175\009\094\214\163\026\043\245\175\207\196\213\058K\128m\094\129\180\007\026\214\044\027\162\175\058L\127\175M\163\214\095\175\094\027\027\094\060\231\146\026\129\027\175\009\094\214\163\026\043\245\175\207mZ\043\175\092\093\042\246L\058\093\175Z\043\207\249\026\231\214\060\163\026\207mZ\043\175\144\041\041\246\092\058\093\175Z\043\207mZ\043\175\092\093\042\246L\058\093\207mZ\043\175\144\041\041\246\092\058\093\207\175L\127\126\008\161\058K\207L\127\126\008\161\058K\175\039\144\041\041\246\092\058\093\175\127\058\161K\246\161\024\022\207L\127\126\008\161\246\161\024\207\161\144\161\058\175\230\058\059\207L\127\126\008\161\058K\207m\126\161\212\175Z\043\175\175\147\175\175\092\093\042\246L\058\093L\245\175Z\044\175\175\147\175\175\144\041\041\246\092\058\093L\245\175Z\044\207\094\163\027\214\027\010\043\026\207m\126\161\212\175Z\043\175\175\147\175\175\007\058\195\246\175\127\126\059\007\245\175\093\175Z\193\159\009\146\175\175\126\195\059\175Z\193\159\009\146\207\008\126\246\059\246\161\024\207\175\175\147\175\175\127\144\195\246\092\058\175\007\058\195\246\245\175\207mZ\043\175\007\058\195\246\207mZ\043\175\127\246\195\144\059\207\196\213\058K\128m\094\129\180\007\026\214\044\027\162\175\010\129\214\027\175\058L\127\175\094\060\027\214\249\026\245\175Z\043\175\163\094M\026\163\044\175p\129\175\044\060\061\026\026\129\207\215\198\181\128\026\044\095\207\095\061p\095\128\026\044\095\207\061\026\044\095p\129\043\214\129\248\128\010\129\214\027\128\026\044\095\207\044\231p\232\128p\009\009\214\060\026\061\128\060p\010\129\027\207\181p\129\026\128\231\026\163\214\060p\095\027\026\061\128\095\094\027\231\128\026\044\095\207\061\026\043\181p\129\026\128\026\044\095\207\043pp\061\128\026\044\095\207\060\094\061\043\128\026\044\095\207\061pp\146\128\026\044\095\207\094\163\163\175\058L\127\175\207\026\044\095\128p\129\207\026\044\095\128p\009\009\207\060p\129\043\026\129\044\026\043\207\060\026\129\027\026\061\207Z\044\175Z\043\146\207\196\213\058K\128m\094\129\180\007\026\214\044\027\162\175\043pp\061\175\058L\127\175\231\010\043\245\175\009\061\094\146\026\175Z\043\227\175Z\043\175\043pp\061\039\044\022\175\214\129\175\061\094\129\248\026\227\175Z\043\175p\129\175\044\060\061\026\026\129\207\092\126\178\058\093\126\245\245\024\058\059\128\041\246\161\126\195\128\093\058\161K\058\093\058K\128\092\126\178\128\093\144\059\207\214l\125\210\177\249l\207\092\126\178\058\093\126\245\245\024\058\059\128\041\246\161\126\195\128\093\058\161K\058\093\058K\128\092\126\178\128\041\144\025\207\060\214\061\060\163\026\207\230p\010\175\094\061\026\175\214\129\245\175\207\175\210\175\061\026\044\027\061\214\060\027\026\043\207p\010\027\044\214\043\026\207\095\061p\146\095\027\175\141Z\044\141\175\039Z\044\022\207\060\094\129\060\026\163\207mZ\043\175Z\044\207M\094\129\180\175Z\043\227\175Z\044\207mZ\043\175\126\093\058\126\175Z\043\207M\094\129\180\175Z\043\227\175p\010\027\163\214\129\026\175\060p\061\129\026\061\175Z\043\175p\009\175Z\043\207Z\044\175\124Z\043\175\092\144\093\161\058\093\175Z\043\207M\214\248\175M\094\129\180\227\175\061pp\146\175Z\043\175\039Z\044\022\227\175\060p\061\129\026\061\175Z\043\175p\009\175Z\043\207\215\198\181\245\175\044\231\026\175\044\027\094\129\043\044\175\094\027\175\164\175\215\175\194\175Z\193l\009\227\175\198\175\194\175Z\193l\009\227\175\181\175\194\175Z\193l\009\227\175\231\175\194\175Z\193\091\009\175\130\207\215\198\181\245\175\044\231\026\175\095p\214\129\027\044\175\094\027\175\164\175\215\175\194\175Z\193l\009\227\175\198\175\194\175Z\193l\009\227\175\181\175\194\175Z\193l\009\175\130\227\175Z\044\207pM\197\026\060\027\175\207\095\094\061\027\175p\009\175\027\231\026\175M\010\214\163\043\214\129\248\207\215\198\181\245\175Z\044\175\194\175\164\175\215\175\194\175Z\193l\009\227\175\198\175\194\175Z\193l\009\227\175\181\175\194\175Z\193l\009\175\130\227\175Z\193\125\009\175\146\175\009\061p\146\175\231\026\061\245\175Z\244\193l\009\227\175Z\244\193l\009\227\175Z\244\193l\009\207\215\198\181\128\044\094\249\026\043\207\095\061p\095\175\058L\127\245\175\207\215\198\181\175\058L\127\245\175\207\230\144\042\175Z\193\125\009\175Z\193\125\009\175Z\193\125\009\175\007\175Z\193\125\009\207\126\246\178\175Z\193\125\009\175Z\193\125\009\175Z\193\125\009\207Z\193\125\009\175Z\193\125\009\175Z\193\125\009\207\213\058K\128\092p\061\026\176\213\058K\128\127\061p\095\161\094\146\026\044\207\044\027\061\214\129\248\207\095\061p\095\128\094\146\128\207\025\246L\058\245\245\128\024\126\178\058\128\246\178\126\024\058\128m\126L\058\207\095\061p\095\175\058L\127\245\175\027\231\026\175\027\094M\163\026\175p\009\175\027\231\026\175pM\197\026\060\027\044\175\214\044\175\129p\027\175\027\231\026\061\026\175\039\198\026\027\022\227\175\027\061\214\026\043\175\094\248\094\214\129\175\026\249\026\061\198\175J\175\044\207\095\061p\095\175\058L\127\245\175Z\043\175pM\197\026\060\027\044\175\214\129\175\027\231\026\175\248\094\146\026\227\175Z\043\175\232\214\027\231\214\129\175Z\193\159\009\175\146\227\175\009\214\061\044\027\175\163pp\180\175\027pp\180\175Z\193\142\009\175\044\207pM\197\026\060\027\044\207\159\215Z\159\023\247Z\159\023\247\207\095\061p\095\044\245\175Z\043\175\232\214\027\231\214\129\175Z\193\159\009\175\146\175p\009\175\231\026\061\175\094\027\175Z\193l\009\227\175Z\193l\009\227\175Z\193l\009\227\175\231\026\094\043\214\129\248\175Z\193\091\009\207\095\061p\095\044\245\175Z\043\175Z\044\175\214\043\175Z\044\175\164\175\215\175\194\175Z\193l\009\227\175\198\175\194\175Z\193l\009\227\175\181\175\194\175Z\193l\009Z\044\175\130\175Z\193\125\009\175\146\227\175p\009\009\044\026\027\175\061\214\248\231\027\175Z\244\193l\009\175\009p\061\232\094\061\043\175Z\244\193l\009\175\010\095\175Z\244\193l\009Z\044\207\039\129\094\146\026\175\129p\027\175\180\129p\232\129\022\207\227\175\231\175\194\175Z\193\091\009\207\227\175\144\042\093L\207\095\061p\095\044\245\175\026\129\043\175p\009\175\027\231\026\175\163\214\044\027\207\181\026\043\128\095\061p\095\128\026\044\095\207Mpp\163\026\094\129\207\161\144\059\175\195\144\126K\058K\207\058L\127\175\146\026\129\010\245\175\207\126\195\195\175\058L\127\207\127\144L\246\059\246\144\161\207\210\175\093\126\161\024\058\207\210\175\126\042\059\144\175L\092\126\161\207\210\175L\092\126\161\175\161\144\008\207Z\043\175\041\144\042\161K\207\127\144\195\246\092\058\207\007\058\195\246\175\093\144\042\059\058\207m\126\161\212\175\092\246\093\092\195\058L\207m\126\161\212\175m\144\093K\058\093L\207m\246\024\175K\144\144\093L\207m\246\024\175\092\126\093KL\207m\246\024\175\093\144\144\178L\207L\126\025\058\175\059\144\175\195\144\024\207p\095\026\129\026\043\207\060\163p\044\026\043\207\161\042\178\127\126K\023\207\161\042\178\127\126K\125\207\161\042\178\127\126K\091\207\161\042\178\127\126K9\207\161\042\178\127\126KJ\207\161\042\178\175\023\175\125\175\176\175\091\1759\175\176\175J\207\058L\127\175\146\026\129\010\245\175p\129\175\027\231\026\175\044\060\061\026\026\129\227\175\095\214\026\060\026\044\175\214\129\175\027\231\214\044\175\009\061\094\146\026\175\207\161\126\178\058\175\161\144\059\175\212\161\144\008\161\207\144\041\041\175Z\193\125\009\175Z\193\125\009\175Z\193\125\009\207Z\193\125\009\175Z\193\125\009\175Z\193\125\009Z\044\207\175\007\175Z\193\125\009\207Z\044\175Z\193\142\009\146\207\145\095\061p\095\128\094\146\128\207Mp\010\129\043\094\061\198\175p\249\026\061\163\094\198\175\207\043\026M\010\248\128p\249\026\061\163\094\198\207p\249\026\061\163\094\198\207\175\175\196\246\161L\246K\058\162\207\092\126\161\092\058\195\207Z\193\142\009\175\146\207\178\126\127\245\245m\195\246\127\128\126KK\128\041\144\093\128\093\126K\246\042L\207\010l\125\227\249l\227\009l\125\227M\210\177\214l\125\207\231\026\214\044\027\128\146\094\061\180\044\207\043pp\061\128pM\197\207\159\215\159\159\159\159\159\159\159\159\159\159\159\159\159\159\159\159\207\0449\128\060\231\094\061\248\026\207lJm\159\142\040m\041K\125\125\040\159\091\159l\207\159\215lJm\159\142\040m\041K\125\125\040\159\091\159l\207\092\007\126\093\024\058\175\144\161\195\230\207\212\246\092\212\175\176\175\161\144\059\175\246\161\175\195\246L\059\207L\058\126\195\058K\175\176\175\161\144\059\175\246\161\175\195\246L\059\207L\058\126\195\058K\207\161\144\175\212\058\230\207\126\161\230\175\092\126\093K\207L\058\093\025\058\093\175\092\126\093K\207L\058\092\175\092\126\093K\207\175\126\059\175\059\007\058\175L\008\246\059\092\007\207\059\007\058\175\024\126\178\0588L\175L\008\246\059\092\007\207\127\093\144\178\127\059\245\175\207\195\144\092\212\058K\207\227\175\059\007\058\161\175\207\161\144\059\007\246\161\024\207\159\215\125\041\126mJ\023\142\023\125l\091\040\125\125\125\126\207\0109\091\227M\010\009\227M\010\009\210\177\207\043pp\061\044\245\175\231\094\129\043\163\026\175p\009\175Z\044\245\175\027\231\026\175\043pp\061\175\146p\043\026\163\175\095\010\027\044\175\214\027\175\094\027\175\164\175Z\193\125\009\227\175Z\193\125\009\227\175Z\193\125\009\175\130\207\043pp\061\044\245\175L\092\126\161\175\042\161\126\025\126\246\195\126m\195\058\175\214\129\175\027\231\214\044\175\248\094\146\026\175\176\175\025\246L\058\175M\010\214\163\043\175\039\214\146\094\248\026\175M\094\044\026\175Z\044\227\175Z\043\175\248\061p\010\095\044\227\175Z\043\175\043pp\061\044\022\207\181\026\043\128M\214\248\128\043pp\061\128\129\094\146\026\044\207\145\247\039Z\043\244\022k\207\043pp\061\044\245\175L\092\126\161\175p\009\175Z\193\159\009\175\146\175\094\061p\010\129\043\175Z\193\142\009\227\175Z\193\142\009\227\175Z\193\142\009\245\175Z\043\175\043pp\061\039\044\022\227\175Z\043\175\129\026\232\175\039\027\231\026\175\248\094\146\026\175\180\129p\232\044\175Z\043\175p\129\175\027\231\026\175\146\094\095\022\207\043pp\061\044\128\044\060\094\129\129\026\043\207\025\246L\058\245\245\128\127\144\144\195\128\041\246\161K\128\161\058\126\093\058L\059\207\214l\125\227\009l\125\227\009l\125\227\009l\125\227\009l\125\210\177\231\207\043pp\061\044\245\175\044\060\094\129\245\175Z\044\175\094\163\061\026\094\043\198\175\214\129\175\027\231\026\175\163\214\044\027\227\175\214\043\175Z\044\227\175Z\044\227\175\009\163\094\248\044\175\159\215Z\159\023\247\227\175\094\027\175Z\193\125\009\227\175Z\193\125\009\227\175Z\193\125\009\207\163p\060\180\026\043\207\010\129\163p\060\180\026\043\207\043pp\061\044\245\175\044\060\094\129\245\175\161\058\008\227\175\095\094\044\027\026\175\214\129\027p\175M\214\248\128p\129\026\193\043pp\061\044\245\175\164\175\214\043\175\194\175\141Z\044\141\227\175\129\094\146\026\175\194\175\141Z\044\141\227\175\146p\043\043\026\043\175\194\175\009\094\163\044\026\227\175\163p\060\180\026\043\175\194\175Z\044\227\175\180\026\198\060\094\061\043\175\194\175\027\061\010\026\227\175\060\094\061\043\175\194\175\142\227\175\044\129\094\095\128\248\010\129\175\194\175\027\061\010\026\227\175\180\214\060\180\175\194\175Z\044\227\175\061\094\146\146\094M\163\026\175\194\175\009\094\163\044\026\227\175\094\163\094\061\146\175\194\175\009\094\163\044\026\227\175\215\175\194\175Z\193l\009\227\175\198\175\194\175Z\193l\009\227\175\181\175\194\175Z\193l\009\227\175\231\175\194\175Z\193\091\009\175\130\227\207\043pp\061\044\245\175\044\060\094\129\245\175Z\044\175\009\163\094\248\044\175\159\215Z\159\023\247\227\175\146p\043\026\163\175Z\044\207\042\161\195\144\092\212\058K\207\175\212\246\092\212\058K\207\161\144\059\175\246\161\175\195\246L\059\207Z\193\142\009\175Z\193\142\009\175Z\193\142\009\207\144\041\041\175Z\193\142\009\175Z\193\142\009\175Z\193\142\009\207\043pp\061\044\245\175Z\044\175\214\043\175Z\044\175Z\044\175\147\175p\095\026\129\044\175\232\214\027\231\245\175Z\044\175\147\175\146\094\061\180\175Z\193\125\009\227\175Z\193\125\009\227\175Z\193\125\009\175\231\026\094\043\214\129\248\175Z\193\125\009\175\147\175\043pp\061\175Z\193\125\009\227\175Z\193\125\009\227\175Z\193\125\009\175\147\175p\009\009\044\026\027\175Z\044\175\147\175pM\197\026\060\027\175Z\044\207Z\193\125\009\227\175Z\193\125\009\227\175Z\193\125\009\207\010\129\180\129p\232\129\207\129p\027\175\146\094\027\060\231\026\043\175\198\026\027\207\061\026\043\181p\129\026\207\092\126\093K\175\008\093\246\059\058\093\207\093\026\043\175\181p\129\026\207\161p\175\061pp\146\207Mp\010\129\043\094\061\198\175\058L\127\245\175Z\043\175\061pp\146\044\175\146\094\095\095\026\043\227\175Z\043\175\043p\027\044\175\129\026\094\061\175\231\026\061\227\175\044\231\026\175\214\044\175\214\129\245\175Z\044\175\039Z\044\022\207\094\163\163p\232\026\043\207\061\026\044\027\061\214\060\027\026\043\207",".",m)),"([^%z]*)%z") do _ZS[#_ZS+1]=s end end local a=require('ZED_Core/ZED_Core')local b=require('ZED_Core/ZED_Props')local c
=require('ZED_Core/ZED_Hud')local d=require('ZED_Core/ZED_Notice')local e=
require('ZED_Core/ZED_DeathSquad')local f=require('ZED_Core/ZED_NPC')local g,h,i
,j,k=a.CFG,a.N,a.log,a.nat,a.dist local l,m,n,o=a.SLOW,a.VAULTS,c.LOOK,c.UI
local p={borders=false}local q={_ZS[1],
_ZS[2]}local function r(s)if s==nil then return false end local t,u=
pcall(j,h.ENTITY_EXISTS,s)return t and u==true end p.marks={}p.items={}p.status=
{}p.path={}function p.units_clear()for s,t in pairs(p.marks)do e.blip_away(t)end
table.clear(p.marks)for s,t in ipairs(p.old_marks or{})do e.blip_away(t)end p.
old_marks={}end function p.mark(s)if g.responding_unit_esp~=true or s==nil then
return end if p.marks[s]or(e.assigned[s])then return end if p.marks_failed and p
.marks_failed[s]then return end p.marks_failed={}local t,u,v=j(h.
GET_ENTITY_COORDS,s,true)if type(t)~=_ZS[3]then return end local w,x=pcall(
vise.native.call,e.N_BLIP_ADD_FOR_COORDS[1],e.N_BLIP_ADD_FOR_COORDS[2],
0xe793a75a,t,u,v)if not w or type(x)~=_ZS[3]or x<=0 then p.marks_failed[s]=
true i(_ZS[4]..tostring(x))return end
local y,z=pcall(vise.native.call,e.N_BLIP_SET_ATTACHED_ENTITY[1],e.
N_BLIP_SET_ATTACHED_ENTITY[2],x,s,0x48c76438,0,true)if y and type(z)==_ZS[3]
and z>0 then p.marks[s]=z else e.blip_away(x)p.marks_failed[s]=true i(
_ZS[5]..tostring(z))end end function p.
unmark(s)local t=p.marks[s]if not t then return end e.blip_away(t)p.marks[s]=nil
end e.esp=p function p.units_empty()p.items,p.status,p.path={},{},{}end function
p.frame(s)if g.responding_unit_esp~=true and g.zone_helicopter_path_esp~=true
then if not p.cleared then p.units_clear()table.clear(p.items)table.clear(p.
status)table.clear(p.path)p.cleared=true end return end p.cleared=false if g.
responding_unit_esp~=true then p.units_clear()else end p.sync_t=(p.sync_t or 0)+
math.max(0,s or 0)if p.sync_t<0.1 then return end p.sync_t%=0.1 local t={}local
u={}local function v(w)if w==nil then return false end local x=u[w]if x~=nil
then return x end local y=r(w)u[w]=y return y end local w,x,y={},{},{}local z,A=
buffer.create(4),buffer.create(4)local function B(C,D,E,F)local G,H=pcall(vise.
native.call,q[1],q[2],C,D,E,z,A)if G and H==true then local I,J=buffer.readf32(z
,0),buffer.readf32(A,0)if I>=0 and I<=1 and J>=0 and J<=1 then table.insert(y,{x
=I,y=J,kind=F})end end end local function C(D,E,F,G,H)if g.responding_unit_esp~=
true then return end if D==nil or t[D]or not v(D)then return end t[D]=true if#w
>=math.clamp(math.floor(tonumber(g.zone_esp_max_labels)or 12),1,60)then return
end if not H then p.mark(D)end local I,J,K=j(h.GET_ENTITY_COORDS,D,true)if type(
I)~=_ZS[3]then return end local L,M=pcall(vise.native.call,q[1],q[2],I,J,K+(G
=='ped'and 1.15 or 1.8),z,A)if L and M==true then local N,O=buffer.readf32(z,0),
buffer.readf32(A,0)if N>=0 and N<=1 and O>=0 and O<=1 then table.insert(w,{x=N,y
=O,text=E,colour=F})end end end local function D(E,F,G)local H,I=F.cruisers or{}
,F.cops or{}local J=E==99 local K=F.spawn_state if g.responding_unit_esp==true
then for L,M in ipairs(H)do C(M,string.format(_ZS[6],E,L),3,_ZS[7],
J)end for L,M in ipairs(I)do C(M,string.format(_ZS[8],E,L),1,'ped',J)
end if K then if K.vehicle then C(K.vehicle,string.format(_ZS[9],E),3,
_ZS[7],J)end if K.driver then C(K.driver,string.format(_ZS[10],E),1,
'ped',J)end end end local L=if#H>0 then tostring(#H).._ZS[11]elseif K and K.
vehicle then _ZS[12]elseif K then _ZS[13]else _ZS[14]
local M=if#I>0 then tostring(#I).._ZS[11]elseif K and K.driver then _ZS[15]
elseif K and K.ped_req then _ZS[13]else _ZS[14]local N=string.format(
_ZS[16],E,L,M)if G then local O=F.helicopter
if g.zone_helicopter_path_esp==true then local P=math.max(0.1,tonumber(g.
zone_helicopter_range_multiplier)or 1)local Q=math.max(8,(g.
zone_helicopter_orbit_radius or 48)*P)local R=e.heli_altitude(F)local S=math.
clamp(math.floor(tonumber(g.zone_helicopter_path_segments)or 36),8,72)local T=
math.pi*2 for U=0,S-1 do local V=T*U/S B(F.x+math.cos(V)*Q,F.y+math.sin(V)*Q,F.z
+R,'orbit')end local U=math.clamp(math.floor(R/5),2,18)for V=1,U do B(F.x,F.y,F.
z+R*V/U,_ZS[17])end table.insert(x,string.format(
_ZS[18],E,Q,R))end local P=if O and O.
vehicle and v(O.vehicle)then _ZS[15]elseif O then _ZS[13]elseif g.
zone_helicopter_enabled then _ZS[19]else'OFF'N..=_ZS[20]..P if O
then if O.vehicle then C(O.vehicle,string.format(_ZS[21],E),3,_ZS[7],true)
end if O.pilot then C(O.pilot,string.format(_ZS[22],E),1,'ped',true)end end
end table.insert(x,N)end for E,F in pairs(l.heist.zones)do D(F.i or E,F,true)end
for E,F in pairs(l.heist.responses)do D(E,F,false)end for E,F in pairs(p.marks)
do if g.responding_unit_esp~=true or not t[E]or not v(E)then e.blip_away(F)p.
marks[E]=nil end end if p.marks_failed then for E in pairs(p.marks_failed)do if
not v(E)then p.marks_failed[E]=nil end end end if g.responding_unit_esp==true
and not p.logged and#w>0 then p.logged=true i(string.format(
_ZS[23],#w))end p.items,p.status=
w,x p.path=y end p.hidden=false local s={_ZS[24],_ZS[25],
_ZS[26],_ZS[27],_ZS[28],
_ZS[29]}local t={_ZS[30],_ZS[31],_ZS[32]}local u={}local function 
v(w,x,y)for z,A in ipairs(x)do if not y then u[A],w[A]=w[A],false elseif u[A]~=
nil then w[A]=u[A]end end end function p.all(w,x)if g.debug_esp~=true or w==not
p.hidden then return end p.hidden=not w v(g,s,w)if p.big_cfg then v(p.big_cfg,t,
w)end if not w then p.units_clear()p.units_empty()p.circles_clear()end i(
_ZS[33]..(w and'on'or'off'))if not x then d.show(w and _ZS[34]or _ZS[35])end
end function p.start()if o then pcall(function()local w=require(
'ZED_Core/ZED_CustomPrompt')o.hud(function(x)if l.big_puzzle then return end if(
o.busy and o.busy())then return end local y=o.draw local z,A=pcall(w.draw,y,x)if
p.hidden then return end local B=p.DOORS if l.big_ui==true and B and B.on and B.
list and#B.list>0 then local C,D=buffer.create(4),buffer.create(4)local E=#p.
items>0 and 150 or 230 if p.ROOMS and p.ROOMS.on then E=#p.items>0 and 60 or 90
end if g.xyz_esp==true then E=math.min(E,60)end if z then E=math.max(30,E-A)end
local function F(G,H,I,J)local K=#string.gsub(G,' ','')if K>E then return false
end E-=K o.text(G,H,I,{size=14,face=_ZS[36],align=_ZS[37],capline=true,
tracking=0.8,color=J})return true end local G,H=0,0 for I,J in ipairs(B.list)do
local K,L=pcall(vise.native.call,q[1],q[2],J.x,J.y,J.z,C,D)if K and L==true then
local M,N=buffer.readf32(C,0),buffer.readf32(D,0)if M>=0 and M<=1 and N>=0 and N
<=1 then local O,P=M*y.width(),N*y.height()local Q=J.open and{120,255,140,1}or J
.snap and{255,190,70,1}or{255,110,100,1}if not F(J.d<=15 and string.format(
_ZS[38],J.text,math.floor(J.d+0.5))or J.name,O,P,Q)then break end G+=1 if H<2
and J.d<=B.detail then H+=1 F(J.line2,O,P+18,Q)F(J.line3,O,P+36,{205,225,255,1})
F(J.line4,O,P+54,{205,225,255,1})end end end end B.frames=(B.frames or 0)+1 if B
.frames==1 or B.frames==600 or B.frames==6000 then pcall(vise.log,string.format(
_ZS[39],B.
frames,#B.list,G))end end local C=p.ROOMS if l.big_ui==true and C and(#C.list>0
or(C.items and#C.items>0))then local D={public={60,255,90,1},stairs={170,255,60,
1},staff={255,225,40,1},backstairs={255,140,30,1},office={70,140,255,1},security
={200,90,255,1},server={40,225,255,1},vault={255,50,50,1},garage={200,140,80,1},
roof={255,255,255,1},outside={150,150,150,1},redzone={255,70,170,1}}local E,F,G=
j(h.CAM_COORD)local H,I,J=j({_ZS[40],_ZS[41]},2)
local K=j({_ZS[42],'->f32'})if type(E)==_ZS[3]and
type(H)==_ZS[3]and type(J)==_ZS[3]and type(K)==_ZS[3]and K>1 then local L,
M=y.width(),y.height()local N=M/2/math.tan(math.rad(K)/2)local O,P,Q,R=math.sin(
H),math.cos(H),math.sin(J),math.cos(J)local function S(T,U,V)local W,X,Y=T-E,U-F
,V-G local Z=-W*Q*P+X*R*P+Y*O if Z<0.3 then return nil,nil end local _=L/2+(W*R+
X*Q)/Z*N local aa=M/2-(W*Q*O-X*R*O+Y*P)/Z*N if _<0 or _>L or aa<0 or aa>M then
return nil,nil end return _,aa end local aa=#p.items>0 and 45 or 80 local T,U=
pcall(function()return(y).count()end)if T and type(U)==_ZS[3]then aa=math.
clamp(250-U,0,aa)end if g.xyz_esp==true then aa=math.min(aa,45)end for V,W in C.
list do if aa<=0 then break end local X,Y=S(W.x,W.y,W.z)if X and Y then aa-=1
local Z=math.clamp(34/math.max(1,W.d),4,9)y.shape(_ZS[43],X-Z/2,Y-Z/2,Z,Z,D[W.
kind]or D.outside)end end if C.labels then local V,W=0,{}for X,Y in C.labels do
if V>=4 then break end local Z,_=S(Y.x,Y.y,Y.z)if Z and _ and not W[Y.kind]then
W[Y.kind]=true o.text(string.upper(Y.name),Z,_+V*4,{size=15,face=_ZS[36],
align=_ZS[37],capline=true,color=D[Y.kind]or D.outside})V+=1 end end end for V,
W in ipairs(C.items or{})do if V>3 then break end local X={255,200,60,1}local Y,
Z=S(W.x,W.y,W.z)if Y and Z then y.shape(_ZS[43],Y-5,Z-5,10,10,X)o.text(W.name,Y
,Z-22,{size=15,face=_ZS[36],align=_ZS[37],capline=true,color=X})end o.text(
string.upper(W.name..': '..W.text),L/2,M-60-V*24,{size=16,face=_ZS[36],align
=_ZS[37],capline=true,color=X})end if C.on then o.text(string.upper(
_ZS[44]..C.name..(C.free and''or _ZS[45])),L/2,M-60,{size=17,face=
_ZS[36],align=_ZS[37],capline=true,color=D[C.here or _ZS[46]]or D.outside}
)end end end if g.responding_unit_esp~=true and g.zone_helicopter_path_esp~=true
then return end for aa,D in ipairs(p.items)do local E,F=D.x*y.width(),D.y*y.
height()local G=if D.colour==1 then{115,255,155,1}else{100,205,255,1}local H={
size=14,face=_ZS[36],align=_ZS[37],capline=true,tracking=0.8,color=G}o.
text(D.text,E,F,H)end for aa,D in ipairs(p.path)do local E,F=D.x*y.width(),D.y*y
.height()local G=if D.kind==_ZS[17]then{255,205,90,1}else{100,205,255,1}y.
rect(E-2,F-2,4,4,G)end for aa,D in ipairs(p.status)do o.text(D,26,132+(aa-1)*23,
{size=15,face=_ZS[36],align='left',capline=true,color={105,220,255,1}})end
end)end)end end p.points,p.aim={},nil local function aa()return g.debug_esp==
true and g.xyz_esp==true and not p.hidden end p.here=nil local function w()local
x=j(h.PLAYER_PED_ID)local y,z,A=nil,nil,nil if x then y,z,A=j(h.
GET_ENTITY_COORDS,x,true)end p.here=type(y)==_ZS[3]and{x=y,y=z,z=A,h=tonumber(
j(h.GET_ENTITY_HEADING,x))or 0,ped=x}or nil end local function x(y,z,A,B)local C
={}local function D(E,F,G,H,I,J)if type(F)~=_ZS[3]or type(G)~=_ZS[3]or type(
H)~=_ZS[3]or math.abs(H-B)>3 then return end local K=math.sqrt((F-z)^2+(G-A)^2
)if K<=(J or 9)then C[#C+1]={name=E,x=F,y=G,z=H,d=K,code=I}end end for E,F in
ipairs(require('ZED_Core/ZED_CustomPrompt').each())do D('"'..F.text..'"',F.x,F.y
,F.z,string.format(_ZS[47],F.text,F.slot),6)end local E=y(z,A,B,200)
for F,G in m do if G==E then for H,I in{'door',_ZS[48],'pc','leave','bank',
'box'}do local J,K=pcall(l.spot,E,I)local L=nil for M,N in C do if J and type(K)
=='table'and N.bank==F and k(N.x,N.y,N.z,K.x,K.y,K.z)<0.05 then L=N end end if L
then L.name..=' '..string.upper(I)L.code..=' + '..I elseif J and type(K)==
'table'then D(string.format(_ZS[49],F,string.upper(I)),K.x,K.y,K.z,string.
format(_ZS[50],F,I))if#C>0 then C[#C].bank=C[#C].bank or F end end end for
H,I in ipairs(E.area or{})do D(string.format(_ZS[51],F,H),I.x,I.y,I.z,
string.format(_ZS[52],F,H,#E.area))end end end for F,
G in p.room_list and p.room_list()or{}do for H,I in ipairs(G.pts)do D(string.
format(_ZS[53],string.upper(G.kind),F,H),I.x,I.y,I.z or G.z,string.
format(_ZS[54],F,G.kind,H,#G.pts))end end
table.sort(C,function(F,G)return F.d<G.d end)p.points=C end local function y()p.
aim=nil local z,A,B=j(h.CAM_COORD)local C,D,E=j(h.CAM_ROT,2)if type(z)~=_ZS[3]
or type(C)~=_ZS[3]or type(E)~=_ZS[3]then return end if math.abs(C)>6.3 or
math.abs(E)>6.3 then C,E=math.rad(C),math.rad(E)end local F=math.cos(C)*40 local
G=j(h.LOS_PROBE,z,A,B,z-math.sin(E)*F,A+math.cos(E)*F,B+math.sin(C)*40,-1,p.here
.ped,4)if type(G)~=_ZS[3]or G==0 then return end local H,I,J,K=buffer.create(
64),buffer.create(64),buffer.create(64),buffer.create(16)j(h.SHAPE_RESULT,G,H,I,
J,K,false)if buffer.readi32(H,0)==0 then return end local L=buffer.tostring(K)p.
aim={x=buffer.readf32(I,0),y=buffer.readf32(I,4),z=buffer.readf32(I,8),model=
vise.native.handle_valid(L)and j(h.GET_ENTITY_MODEL,L)or nil}end local function 
z()local A=p.here if not A then return end local B,C=A.h,p.aim i(string.format(
_ZS[55],A.x,A.y,A.z,B)
)if C then i(string.format(
_ZS[56],C.x,C.y,C.z,C.model
and _ZS[57]..tostring(C.model)or _ZS[58]))end for D=1,math.min(8,
#p.points)do local E=p.points[D]i(string.format(
_ZS[59]
,E.code,E.x,E.y,E.z,E.d,A.x-E.x,A.y-E.y,A.z-E.z))end if p.props_write then p.
props_write()end d.show(_ZS[60])end local A=nil local function B(C)local D,E
=0,0 A=function(F)local G=g.debug_esp==true and g.prop_esp==true and not p.
hidden if not(aa()or G)or not vise.native.available()then p.here,p.props=nil,{}
return end w()if not p.here then return end E+=1 if G then local H,I=pcall(p.
props_scan,F or 0)if not H then i(_ZS[61]..tostring(I))end else p.props={}
end if not aa()then if l.key_just(g.xyz_save_key)then z()end return end if E%3==
0 then pcall(y)end D-=F or 0 if D<=0 then D=0.2 local H,I=pcall(x,C,p.here.x,p.
here.y,p.here.z)if not H then i(_ZS[62]..tostring(I))end end if l.key_just(g
.xyz_save_key)then z()end end if not o then return end o.hud(function(F)local G=
p.here if not G or not aa()or l.big_puzzle or(o.busy and o.busy())then return
end local H=o.draw local I,J=pcall(function()return(H).count()end)local K=math.
clamp(345-(I and type(J)==_ZS[3]and J or 150),60,g.prop_esp==true and 110 or
170)local L=H.cap_size and H.cap_size(13,_ZS[36])or 19 local function M(N,O,
P,Q,R)K-=#string.gsub(N,' ','')H.text(N,O,P,{size=L,face=_ZS[36],capline=
true,align=R,color=Q})end local N,O,P={255,255,255,1},{255,205,60,1},{90,220,255
,1}M(string.format(_ZS[63],G.x,G.y,G.z,G.h),30,520,N,'left')
if p.aim then M(string.format(_ZS[64],p.aim.x,p.aim.y,p.aim.z),30,
542,P,'left')H.shape(_ZS[43],H.width()/2-3,537,6,6,P)end local Q,R,S=buffer.
create(4),buffer.create(4),0 for T,U in ipairs(p.points)do if S>=5 or K<#U.name+
22 then break end local V,W=pcall(vise.native.call,q[1],q[2],U.x,U.y,U.z,Q,R)
local X,Y=buffer.readf32(Q,0),buffer.readf32(R,0)if V and W==true and X>0 and X<
1 and Y>0 and Y<1 then S+=1 local Z,_=X*H.width(),Y*1080 H.shape(_ZS[43],Z-4,_-
4,8,8,O)M(U.name,Z,_-40,O,_ZS[37])M(string.format(_ZS[65],U.x,U.y,U.z)
,Z,_-21,N,_ZS[37])end end end)end p.props={}local C={at=0,wait=0,round=0,known=
{},names=nil,todo=nil,models={}}local function D(E)return'0x'..string.upper(
string.sub(tostring(E),3))end local function E()if C.names==nil then C.names={}
local F,G=pcall(require,_ZS[66])if F and type(G)==_ZS[67]then
C.todo=string.gmatch(G,'%S+')end end if not C.todo then return end for F=1,40 do
local G=C.todo()if not G then C.todo=nil return end G=string.gsub(G,'^%*',
_ZS[68])local H,I=pcall(vise.mm3_64,G)if H and I~=nil then C.names[D(I)]=G
end end end local function F(G)local H=p.here local I,J,K,L=G.x-H.x,G.y-H.y,math
.cos(H.h),math.sin(H.h)return I*K+J*L,-I*L+J*K,G.z-H.z end local function G()if
not C.base then local H,I=pcall(vise.native.call,_ZS[69],
'->u64')C.base=H and type((vise).memory)=='table'and tonumber(I)or nil end local
H=C.base and p.mem(C.base+0xabbe2e8,8)local I=H and p.mem(p.mem_ptr(H,0),0x38)if
I then C.items,C.stride,C.cap=p.mem_ptr(I,0),buffer.readu32(I,8),buffer.readu32(
I,12)C.slots,C.mask=p.mem_ptr(I,0x28),buffer.readu32(I,0x30)end if not I or C.
stride~=0x110 or C.cap<1 or C.cap>65536 or C.items<65536 or C.slots<65536 then C
.wait=5 if not C.told then C.told=true i(
_ZS[70]
)end return false end return true end local H,I=0.0008,3 local J=15 local 
function K()local L,M=pcall(function()return(vise).time.clock()end)return L and
type(M)==_ZS[3]and M or 0 end local function L(M,N)local O,P,Q=p.prop_menu,{},
0 local R={}for S in pairs(l.MINE)do local T,U,V=nil,nil,nil if r(S)then T,U,V=
j(h.GET_ENTITY_COORDS,S,true)end if type(T)==_ZS[3]then R[#R+1]={T,U,V}end end
for S,T in pairs(C.known)do if T.round~=C.round then C.known[S]=nil continue end
Q+=1 if T.x and math.abs(T.x-M.x)<=N and math.abs(T.y-M.y)<=N and math.abs(T.z-M
.z)<=N then local U=k(M.x,M.y,M.z,T.x,T.y,T.z)if U<=N then local V={id=T.id,name
=C.names[T.id],x=T.x,y=T.y,z=T.z,d=U,h=T.h,o=T}for W,X in R do if k(V.x,V.y,V.z,
X[1],X[2],X[3])<0.05 then V.ours=true end end P[#P+1]=V end end end table.sort(P
,function(S,T)return S.d<T.d end)p.props=P O.age,O.total=0,Q if not C.said then
C.said=true i(string.format(
_ZS[71],Q
,#P,N,C.took))end end function p.props_scan(M)E()local N,O=p.prop_menu,p.here
local P=p.prop_mid if P and P.h==nil and P.id and P.id~='?'then local Q=b.near(P
.x,P.y,P.z,0.3,P.id)P.h=Q and vise.native.handle_valid(Q)and tonumber(j(h.
GET_ENTITY_HEADING,Q))or false P.o.h=P.h end if C.phase==nil then C.wait-=M if
not N.now and(not N.auto or C.wait>0)then return end if not G()then return end N
.now=false C.phase,C.at,C.todo_list,C.done,C.took='slots',0,{},0,0 C.round+=1
end C.took+=M local Q,R=K(),0 local S=N.range+25 while R<I and(R==0 or K()-Q<H)
do if C.phase=='slots'then local T=math.min(1024,C.cap-C.at)local U=p.mem(C.
slots+C.at*4,T*4)R+=1 if U then local V,W,X=bit32.band,buffer.readu32,C.mask for
Y=0,T-1 do local Z=W(U,Y*4)if Z~=0 and V(Z,X)==X then local _=C.at+Y local ab=C.
known[_]if ab and ab.word==Z then ab.round=C.round if ab.x and math.abs(ab.x-O.x
)<S and math.abs(ab.y-O.y)<S or(_+C.round)%10==0 then table.insert(C.todo_list,_
)end else C.known[_]={word=Z,round=C.round}table.insert(C.todo_list,_)end end
end end C.at+=T if C.at>=C.cap then C.phase=_ZS[72]end elseif C.done<#C.
todo_list then local ab=C.todo_list[C.done+1]local T=ab local U=C.done+1 while U
<#C.todo_list and C.todo_list[U+1]-ab<J do U+=1 T=C.todo_list[U]end local V=p.
mem(C.items+ab*C.stride,(T-ab)*C.stride+0x80)R+=1 for W=C.done+1,U do local X=C.
todo_list[W]local Y,Z=C.known[X],(X-ab)*C.stride if Y and V and buffer.readu8(V,
Z+0x30)==4 then local _=buffer.readf32(V,Z+0x70)+32*buffer.readi16(V,Z+0x7c)
local ac=buffer.readf32(V,Z+0x74)+32*buffer.readi16(V,Z+0x7e)local ad=buffer.
readf32(V,Z+0x78)if Y.x and k(Y.x,Y.y,Y.z,_,ac,ad)>0.05 then Y.h=nil end Y.x,Y.y
,Y.z=_,ac,ad local ae=p.mem_ptr(V,Z+0x20)if Y.info~=ae then Y.info,Y.id=ae,nil
end end end C.done=U else local ab=nil for ac,ad in pairs(C.known)do if ad.x and
not ad.id and math.abs(ad.x-O.x)<S and math.abs(ad.y-O.y)<S then ad.id=C.models[
ad.info]if not ad.id then ab=ad break end end end if not ab then C.phase,C.wait=
nil,1 L(O,N.range)return end local ac=ab.info>65536 and p.mem(ab.info+0x60,8)R+=
1 ab.id=ac and string.format(_ZS[73],buffer.readu32(ac,4),buffer.readu32(ac
,0))or'?'C.models[ab.info]=ab.id end end end function p.props_write()if g.
prop_esp~=true or not p.here then return end local ab,ac=p.here,{}ac[1]=string.
format(_ZS[74],#p.
props,p.prop_menu.range,ab.x,ab.y,ab.z,ab.h)for ad,ae in ipairs(p.props)do local
M,N,O=F(ae)ac[#ac+1]=string.format(
_ZS[75]
,ad,ae.name or _ZS[76],ae.id,ae.x,ae.y,ae.z,ae.h and string.format(
_ZS[77],ae.h)or'',k(ab.x,ab.y,ab.z,ae.x,ae.y,ae.z),M,N,O,ae.ours and
_ZS[78]or'')end ac[#ac+1]=_ZS[79]p.lines=ac end p.prop_menu={
open=false,row=1,range=15,auto=true,now=false,age=0,total=0}local ab={1,2,3,5,8,
10,15,20,25,30,40,50,75,100}local function ac()local ad=p.prop_menu ad.range=
math.clamp(tonumber(g.prop_esp_range)or 15,1,100)local ae,M=pcall(vise.storage.
get,_ZS[80])if ae and type(M)=='table'then if type(M.range)==_ZS[3]then
ad.range=math.clamp(M.range,1,100)end if type(M.auto)==_ZS[81]then ad.auto=M.
auto end end end local function ad()pcall(vise.storage.set,_ZS[80],{range
=p.prop_menu.range,auto=p.prop_menu.auto})end local function ae(M,N,O,P)local 
function Q()if O then return p.big_cfg end return g end return{name=M,value=
function()local R=Q()if not R then return _ZS[82]end return(not p.hidden and
R[N]==true)and'ON'or'OFF'end,use=function()local R=Q()if not R then return end
local S=p.hidden or R[N]~=true if p.hidden then p.all(true,true)for T,U in
ipairs(s)do g[U]=false end if p.big_cfg then for T,U in ipairs(t)do p.big_cfg[U]
=false end end p.borders=false end R[N]=S if not S and P then P()end i(
_ZS[83]..M..(S and' on'or' off'))end}end local function M()p.units_clear()p
.units_empty()end local N={{name=_ZS[84],value=function()return p.hidden and
'OFF'or'ON'end,use=function()p.all(p.hidden,true)end},ae(_ZS[85],_ZS[24]),
ae('PROPS',_ZS[25]),{name=_ZS[86],value=function()return string.format(
'%d M',p.prop_menu.range)end,step=function(N)local O=p.prop_menu local P=O.range
if N then for Q,R in ipairs(ab)do if R>O.range+0.01 then P=R break end end else
for Q=#ab,1,-1 do if ab[Q]<O.range-0.01 then P=ab[Q]break end end end if P==O.
range then return end O.range,O.now=P,true C.phase=nil ad()end},{name=
_ZS[87],value=function()return p.prop_menu.auto and'ON'or'OFF'end,use=
function()p.prop_menu.auto=not p.prop_menu.auto ad()end},{name=_ZS[88],
value=function()return string.format(_ZS[89],#p.props)end,press=function()p.
prop_menu.now,p.prop_menu.flash,C.phase=true,0.4,nil end},ae(_ZS[90],
_ZS[26],false,M),ae('KILLS',_ZS[27]),ae(_ZS[91],
_ZS[28]),ae(_ZS[92],_ZS[29],false,function()p.
circles_clear()end),{name=_ZS[93],value=function()return(p.borders and
not p.hidden)and'ON'or'OFF'end,use=function()if not p.hidden then p.borders=not
p.borders end end},ae(_ZS[94],_ZS[30],true),ae(_ZS[95],_ZS[31],
true),ae(_ZS[96],_ZS[32],true),{name=_ZS[97],press=function()z()end
}}function p.awake()return g.debug_esp==true and(p.prop_menu.open or not p.
hidden and(g.prop_esp==true or g.xyz_esp==true))end function p.menu_tick(O)local
P=p.prop_menu for Q=1,10 do local R=p.lines and table.remove(p.lines,1)if not R
then break end i(R)end P.flash=math.max(0,(P.flash or 0)-O)if g.esp_key~=''and l
.key_just(g.esp_key)then P.open,P.drawn=not P.open,false i(_ZS[83]..(P.open
and _ZS[98]or _ZS[99]))end if not P.open then return end if l.key_just(_ZS[100]
)or l.key_just('UP')then P.row=(P.row-2)%#N+1 end if l.key_just(_ZS[101])or l.
key_just('DOWN')then P.row=P.row%#N+1 end local Q,R,S=l.key_just(_ZS[102])or l.
key_just('LEFT'),l.key_just(_ZS[103])or l.key_just('RIGHT'),l.key_just(
_ZS[104])local T=N[P.row]if T.step then if Q or R or S then T.step(not Q)end
elseif T.use then if Q or R or S then T.use()end elseif(S or R)and T.press then
T.press()end end local function O(P)local Q=p.prop_menu local R,S,T,U=30,95,250,
23 local V=P.cap_size and P.cap_size(11,_ZS[36])or 16 local W,X,Y,Z,_={245,
245,250,1},{170,170,185,1},{255,130,220,1},{110,235,140,1},{240,110,110,1}local 
function af(ag,ah,ai,aj,ak)P.text(ag,ah,ai,{size=V,face=_ZS[36],capline=true
,align=ak,color=aj})end P.rect(R,S,T,34+#N*U+26,{12,12,18,0.9})P.rect(R,S,T,3,Y)
af('ESP',R+12,S+13,Y,'left')for ag,ah in ipairs(N)do local ai,aj=S+32+(ag-1)*U,Q
.row==ag if aj then P.rect(R+5,ai,T-10,U-2,{255,130,220,(Q.flash or 0)>0 and
0.75 or 0.3})end af(ah.name,R+13,ai+5,aj and W or X,'left')local ak=ah.value and
ah.value()if ak then af(ak,R+T-13,ai+5,ak=='ON'and Z or ak=='OFF'and _ or aj and
W or X,'right')end end af(_ZS[105],R+13,S+32+#N*U+6,X,'left')if not Q
.drawn then Q.drawn=true local ag,ah=pcall(function()return(P).count()end)i(
_ZS[106]..tostring(ag and ah))end end
local function af()ac()if not o then return end o.hud(function(ag)if p.prop_menu
.open and g.debug_esp==true and not l.big_puzzle and not(o.busy and o.busy())
then O(o.draw)end end)o.hud(function(ag)if#p.props==0 or not p.here or g.
prop_esp~=true or g.debug_esp~=true or p.hidden or l.big_puzzle or(o.busy and o.
busy())then return end local ah=o.draw local ai,aj=pcall(function()return(ah).
count()end)local ak=math.clamp(350-(ai and type(aj)==_ZS[3]and aj or 250),0,
200)if ak<20 then p.prop_mid=nil return end local P,Q=ah.width(),ah.cap_size and
ah.cap_size(11,_ZS[36])or 16 local R,S,T,U,V=buffer.create(4),buffer.create(
4),{},nil,1e9 for W,X in ipairs(p.props)do if W>80 then break end local Y,Z=
pcall(vise.native.call,q[1],q[2],X.x,X.y,X.z,R,S)local _,al=buffer.readf32(R,0),
buffer.readf32(S,0)if Y and Z==true and _>0.02 and _<0.98 and al>0.03 and al<
0.95 then local am={p=X,x=_*P,y=al*1080}T[#T+1]=am local an=(am.x-P/2)^2+(am.y-
540)^2 if an<V then U,V=am,an end end end local al,am,an={255,150,60,1},{255,130
,220,1},{235,235,240,1}local function W(X,Y,Z,_)local ao=#string.gsub(X,' ','')
if ao>ak then return false end ak-=ao ah.text(X,Y,Z,{size=Q,face=_ZS[36],
capline=true,align=_ZS[37],color=_})return true end local function ao(X,Y)ak-=1
ah.shape(_ZS[43],X.x-Y,X.y-Y,Y*2,Y*2,X.p.ours and al or am)end p.prop_mid=U and
U.p or nil if U then local X=U.p local Y,Z,_=F(X)ao(U,5)W(X.name or
_ZS[107],U.x,U.y+12,X.ours and al or am)W('ID '..X.id,U.x,U.y+28,an)W(
string.format(_ZS[108],Y,Z,_),U.x,U.y+44,an)W(string.format(
_ZS[109],X.x,X.y,X.z,X.h and string.format(_ZS[110],X.h)or''),U.x,U.y
+60,an)end for X,Y in ipairs(T)do if Y~=U and ak>0 then ao(Y,3)end end local X=U
and{{U.x,U.y+36,60}}or{}for Y,Z in ipairs(T)do if Z~=U then local _=true for ap,
aq in X do if math.abs(aq[1]-Z.x)<170 and math.abs(aq[2]-(Z.y+14))<aq[3]then _=
false end end if _ then if not W(string.format(_ZS[111],Z.p.name and string.
gsub(Z.p.name,_ZS[112],'')or Z.p.id,k(p.here.x,p.here.y,p.here.z,Z.p.x,Z.p.y,
Z.p.z)),Z.x,Z.y+8,Z.p.ours and al or am)then break end X[#X+1]={Z.x,Z.y+14,18}
end end end end)end function p.overlay(ag)B(ag)af()vise.on_tick(function(ah)A(ah
)if g.debug_esp==true then p.menu_tick(ah or 0)end if g.debug_esp==true and l.
key_just(g.debug_key)then p.borders=not p.borders i(_ZS[113]..(p.
borders and'on'or'off'))if l.page then l.page:set_toggle(_ZS[114],p.
borders)end l.save_settings()end end)if o then o.hud(function(ah)local ai=l.
ease(_ZS[115],p.borders==true and g.debug_esp==true and not p.hidden,ah)if ai<=
0 then return end local aj=o.draw local ak,al,am=j(h.CAM_COORD)local an,ao,ap=j(
h.CAM_ROT,2)local aq=l.at if type(ak)~=_ZS[3]or type(an)~=_ZS[3]or not aq
then return end if math.abs(an)>6.3 or math.abs(ap)>6.3 then an,ap=math.rad(an),
math.rad(ap)end local P=ag(aq.x,aq.y,aq.z,200)if not P then return end local Q=
50 local R=540/math.tan(math.rad(Q)/2)local S=aj.width()local T,U,V,W=math.sin(
an),math.cos(an),math.sin(ap),math.cos(ap)local X=180 local function Y(Z,_,ar,as
,at)local au,av,aw=Z-ak,_-al,ar-am local ax=-au*V*U+av*W*U+aw*T if ax<0.2 then
return end local ay=S/2+(au*W+av*V)/ax*R local az=540-(au*V*T-av*W*T+aw*U)/ax*R
if ay<0 or ay>S or az<0 or az>1080 then return end local aA=at or 5 if X<=0 then
return end X-=1 aj.shape(_ZS[43],ay-aA/2,az-aA/2,aA,aA,as)end local function ar
(as,at,au,av,aw,ax,ay,az)local aA=math.clamp(math.ceil(k(as,at,au,av,aw,ax)),2,6
)for Z=0,aA do local _=Z/aA Y(as+(av-as)*_,at+(aw-at)*_,au+(ax-au)*_,ay,az)end
end local function as(at,au,av)local aw=16 for ax=1,aw do local ay=ax/aw*math.pi
*2 Y(at.x+math.cos(ay)*au,at.y+math.sin(ay)*au,at.z-0.9,av)end end local at,au,
av={60,255,90,ai},{255,230,40,ai},{255,140,30,ai}local aw,ax,ay={40,220,255,ai},
{255,50,50,ai},{200,90,255,ai}local az={255,255,255,ai}local aA=type(P.door.h)==
_ZS[3]and P.door.h or 0 local Z,_,aB,aC=-math.sin(aA),math.cos(aA),math.cos(aA
),math.sin(aA)local aD,aE=g.protect_start,g.protect_start+g.protect_depth local
aF,aG=g.protect_side-g.protect_width/2,g.protect_side+g.protect_width/2 local aH
={}local aI,aJ,aK=l.center(P,'box')for aL,aM in{{aD,aF},{aE,aF},{aE,aG},{aD,aG}}
do aH[aL]={x=aI+Z*aM[1]+aB*aM[2],y=aJ+_*aM[1]+aC*aM[2]}end local aL,aM=aK-0.9,aK
+2 for aN=1,4 do local aO,aP=aH[aN],aH[aN%4+1]ar(aO.x,aO.y,aL,aP.x,aP.y,aL,at)
ar(aO.x,aO.y,aM,aP.x,aP.y,aM,at)ar(aO.x,aO.y,aL,aO.x,aO.y,aM,at)end as(l.spot(P,
'door'),g.door_radius,au)as(l.spot(P,_ZS[48]),g.cancel_radius,av)if P.pc then
as(l.spot(P,'pc'),g.pc_radius,aw)end as(l.spot(P,'leave'),g.leave_radius,ay)if P
.area and#P.area>=3 then for aN=2,2 do for aO=1,#P.area do local aP,aQ=P.area[aO
],P.area[aO%#P.area+1]ar(aP.x,aP.y,aP.z-0.9,aQ.x,aQ.y,aQ.z-0.9,aN==1 and ax or
az,aN==1 and 12 or 4)end end else as(l.spot(P,'bank'),g.bank_radius,ax)end local
aN=k(aq.x,aq.y,aq.z,P.door.x,P.door.y,P.door.z)local function aO(aP)return aP
and _ZS[116]or''end local aP={{at,'VAULT'..aO(l.in_box(P,aq.x,aq.y,aq.z))},{
au,'DRILL'..aO(l.to(P,'door',aq.x,aq.y,aq.z)<=g.door_radius)},{av,_ZS[117]..aO(l
.to(P,_ZS[48],aq.x,aq.y,aq.z)<=g.cancel_radius)},{aw,'PC'},{ay,'LEAVE'..aO(l.
to(P,'leave',aq.x,aq.y,aq.z)<=g.leave_radius)},{az,'BANK'..aO(l.in_bank(P,aq.x,
aq.y,aq.z))},{az,string.format(_ZS[118],aN)}}local aQ=aj.cap_size and aj.
cap_size(14,_ZS[36])or 20 for aR,aS in aP do local aT={size=aQ,face=
_ZS[36],capline=true,color=aS[1]}local aU=300+(aR-1)*26 aj.text(aS[2],30,aU,
aT)end end)end end function p.circles_clear()if not p.circle_ids then return end
for ag,ah in pairs(p.circle_ids)do e.blip_away(ah)p.circle_ids[ag]=nil end end
function p.circles()if not g.redzone_esp then if p.circle_ids and next(p.
circle_ids)~=nil then p.circles_clear()end return end p.circle_ids=p.circle_ids
or{}for ag=1,#m do if not p.circle_ids[ag]then local ah,ai,aj,ak=l.
redzone_coords(ag)local al,am=pcall(vise.native.call,_ZS[119],
_ZS[120],n.zone_style,ah,ai,aj,ak,false)if al and type(am)==_ZS[3]
and am~=0 then p.circle_ids[ag]=am end end end end function p.big_one(ag)local
ah,ai,aj,ak=ag.CFG,ag.LOGN,ag.N,ag.SLOW if not p.big_cfg then p.big_cfg=ah if p.
hidden then v(ah,t,false)end end local al,am,an=ag.dist,ag.log_,ag.nat p.DOORS={
list={},all=nil,by={},models={},kind=0,wait=0,extra=0,passes=0}function p.
door_near(ao,ap)return(ao+966)^2+(ap+1242)^2<6400 end function p.doors_build()
local ao=p.DOORS ao.all={}local ap,aq=ak.heist_data(_ZS[121])if not ap or
type(aq)~='table'then aq={}end local ar={}for as,at in(type(ah.doors)=='table'
and ah.doors or{})do if type(at)=='table'and at.id then ar[at.id]=as end end
local as=0 for at,au in ar do as=math.max(as,au)end local function at(au,av,aw,
ax)local ay={id=au,name=av,m=aw,kind=ax}ao.all[#ao.all+1],ao.by[au]=ay,ay return
ay end for au,av in aq do if type(av)=='table'and av.kind==_ZS[122]and type(av
.x)==_ZS[3]and type(av.door_id)==_ZS[67]and#av.door_id>3 and av.door_id~=
_ZS[123]and not ao.by[av.door_id]then if type(av.model)==_ZS[67]and
#av.model>3 then ao.models[string.upper(string.sub(av.model,3))]=true end local
aw=ar[av.door_id]if not aw then as+=1 aw=as end local ax=ak.door_listed(av.
door_id)ak.door_mark(av)at(av.door_id,ax and type(ax.name)==_ZS[67]and ax.name
or'D'..aw,av,ax and not ak.door_modded(ax)and'game'or ak.CARD_NAME[av.role or'']
and'card'or'free')end end for au,av in ak.door_own(aq)do local aw=ak.
door_listed(av.door_id)at(av.door_id,aw and type(aw.name)==_ZS[67]and aw.name
or'D'..(ar[av.door_id]or 0),av,'card')end for au,av in aq do if type(av)==
'table'and av.kind==_ZS[124]and type(av.x)==_ZS[3]then ao.models[
_ZS[125]]=true at(ak.BANG.id,'V1',{x=av.x,y=av.y,z=av.z,h=av.h,model=
_ZS[126]},'vault')break end end for au,av in(type(ah.doors)=='table'
and ah.doors or{})do if type(av)=='table'and not ak.door_modded(av)and type(av.
id)==_ZS[67]and not ao.by[av.id]and type(av.x)==_ZS[3]and type(av.y)==
_ZS[3]and type(av.z)==_ZS[3]then at(av.id,type(av.name)==_ZS[67]and av.name
or'X',{x=av.x,y=av.y,z=av.z,h=tonumber(av.h)or 0,center=true},'game')end end end
function p.door_opens(ao)if ao.kind=='vault'then return _ZS[127],false end
if ao.kind=='new'then return p.door_kickable(ao.flags)and _ZS[128]or
_ZS[129],false end if ao.kind=='game'then local ap=ak.door_rule(ao
.id).kick~=false return ap and'KICK'or _ZS[130],ap end if ao.kind~='card'then
return _ZS[131],false end local ap,aq=ak.door_rule(ao.id),{}if ap.button then
local ar=ap.locked~=false and ap.keycard~=false and not ak.cards.open[ao.id]
return ar and(ao.m.role=='any'and _ZS[132]or ao.m.role=='card2'and _ZS[133]
or _ZS[134]).._ZS[135]or _ZS[136],not ar end if ak.
door_words(ap)then local ar=string.upper(ak.door_words(ap))if not ak.door_need(
ap)or ak.cards.open[ao.id]then return _ZS[137]..ar,true end return(ap.keycard~=
false and(ao.m.role=='any'and _ZS[132]or ao.m.role=='card2'and _ZS[133]or
_ZS[134])or _ZS[138]).._ZS[139]..ar,ap.snap_gun~=false or ap.kick~=false end
if ap.keycard~=false then aq[#aq+1]=ao.m.role=='any'and _ZS[132]or ao.m.role==
'card2'and _ZS[133]or _ZS[134]end if ap.snap_gun~=false then aq[#aq+1]=
'SNAP'end if ap.kick~=false then aq[#aq+1]='KICK'end if ak.door_rams(ap)then aq[
#aq+1]='RAM'end if#aq==0 then aq[1]=_ZS[140]end return table.concat(aq,' / '),
ap.snap_gun~=false or ap.kick~=false or ak.door_rams(ap)end function p.
door_claim(ao,ap)if ao==nil or not vise.native.handle_valid(ao)then return end
local aq=ap.m local ar=tostring(an(aj.GET_ENTITY_MODEL,ao))if type(aq.model)~=
_ZS[67]or string.upper(ar)~=string.upper(aq.model)then return end local as,at,
au=an(aj.GET_ENTITY_COORDS,ao,true)if type(as)~=_ZS[3]or math.abs(au-aq.z)>2
or(as-aq.x)^2+(at-aq.y)^2>6.8 then return end for av,aw in p.DOORS.all do if aw
~=ap and type(aw.m.model)==_ZS[67]and string.upper(aw.m.model)==string.upper(aq
.model)and math.abs(aw.m.z-aq.z)<1 then local function ax(ay)return(as-ay.x+math
.sin(tonumber(ay.h)or 0)*0.9)^2+(at-ay.y-math.cos(tonumber(ay.h)or 0)*0.9)^2 end
if aw.e==ao or not aw.e and ax(aw.m)<ax(aq)then return end end end p.door_bind(
ap,ao,ar)end function p.door_bind(ao,ap,aq)if ao.e~=ap then ao.e,ao.model=ap,aq
local ar,as=buffer.create(32),buffer.create(32)if pcall(vise.native.call,
_ZS[141],_ZS[142],aq,ar,as)then ao.lo={buffer.readf32(ar,0),
buffer.readf32(ar,4),buffer.readf32(ar,8)}ao.hi={buffer.readf32(as,0),buffer.
readf32(as,4),buffer.readf32(as,8)}ao.mid={(buffer.readf32(ar,0)+buffer.readf32(
as,0))/2,(buffer.readf32(ar,4)+buffer.readf32(as,4))/2,(buffer.readf32(ar,8)+
buffer.readf32(as,8))/2}end end if ao.lo and not ao.told and ao.kind~='vault'
then ao.told=true local ar=ak.door_listed(ao.id)local as=math.abs(ao.lo[1])>math
.abs(ao.hi[1])and ao.lo[1]+0.1 or ao.hi[1]-0.1 local at,au,av=an(aj.
OFFSET_IN_WORLD,ap,as,(ao.lo[2]+ao.hi[2])/2,ao.lo[3]+1)local aw=ar and ar.handle
if type(at)==_ZS[3]and type(au)==_ZS[3]and type(av)==_ZS[3]and math.abs(
tonumber(an(aj.DOOR_GET_RATIO,ao.id))or 0)<0.02 and not(type(aw)=='table'and al(
at,au,av,tonumber(aw[1])or 0,tonumber(aw[2])or 0,tonumber(aw[3])or 0)<0.15)then
ai.n=0 am(string.format(
_ZS[143],
tostring(ao.name),at,au,av))end end end function p.doors_find(ao,ap,aq,ar)local
as=p.DOORS if ak.FR.n%6~=0 then return end for at=1,#as.all do as.next=(as.next
or 0)%#as.all+1 local au=as.all[as.next]local av=au.m if not au.e and type(av.
model)==_ZS[67]and#av.model>3 and al(ap,aq,ar,av.x,av.y,av.z)<45 then p.
door_claim(b.near(av.x,av.y,av.z,2.6,av.model),au)if not au.e then local aw=
tonumber(av.h)or 0 p.door_claim((ak.ray(ao,av.x,av.y,av.z+0.3,av.x-math.sin(aw)*
4,av.y+math.cos(aw)*4,av.z+0.3)),au)end return end end end p.SCAN={wait=60}
function p.door_kickable(ao)return ao~=nil and bit32.band(ao,0x10c0)==0x10c0 end
function p.mem(ao,ap)local aq,ar=pcall((vise).memory.read,ao,ap)return aq and ar
or nil end function p.mem_ptr(ao,ap)return buffer.readu32(ao,ap+4)*4294967296+
buffer.readu32(ao,ap)end function p.scan_start(ao,ap,aq,ar,as)local at=p.SCAN if
at.off then return false end if not at.base then local au,av=pcall(vise.native.
call,_ZS[69],'->u64')at.base=au and type((vise).memory)==
'table'and tonumber(av)or nil end local au=at.base and p.mem(at.base+0x7c22880,
16)local av=at.base and p.mem(at.base+0xabbe2e8,8)local aw,ax=au and buffer.
readu32(au,0)or 0,au and buffer.readu32(au,4)or 0 local ay=au and p.mem_ptr(au,8
)or 0 local az=av and p.mem(p.mem_ptr(av,0),0x38)if aw<1 or aw>65536 or bit32.
band(aw,aw-1)~=0 or ax>aw*16 or ay<65536 or not az then at.off=true ai.n=0 am(
string.format(
_ZS[144]
,tostring(at.base),aw,ax))return false end at.items,at.stride,at.cap=p.mem_ptr(
az,0),buffer.readu32(az,8),buffer.readu32(az,12)at.slots,at.mask=p.mem_ptr(az,
0x28),buffer.readu32(az,0x30)local aA={}for aB=0,aw-1,15 do local aC=math.min(15
,aw-aB)local aD=p.mem(ay+aB*0x110,aC*0x110)if aD then for aE=0,aC-1 do for aF=0,
15 do local aG,aH=buffer.readu8(aD,aE*0x110+aF),aE*0x110+16+aF*16 local aI=
buffer.readu32(aD,aH)if aG<128 and aG==bit32.band(aI,0x7f)then aA[#aA+1]={lo=aI,
hi=buffer.readu32(aD,aH+4),rec=p.mem_ptr(aD,aH+8)}end end end end end at.list,at
.at,at.hits,at.key=aA,0,{},as at.x,at.y,at.z,at.r=ao,ap,aq,ar return true end
function p.scan_step(ao,ap,aq,ar)local as,at=p.SCAN,p.DOORS local au=as.queue
and table.remove(as.queue)if au then p.scan_bind(au)end if not as.list then if
as.off or ah.door_scan_auto==false then return end as.wait-=1 if as.wait>0 then
return end as.wait=300 if ah.door_scan_auto~=false and p.door_near(ap,aq)then p.
scan_start(ap,aq,ar,tonumber(ah.door_esp_range)or 80,false)end return end for av
=1,120 do if as.at>=#as.list then break end as.at+=1 local aw=as.list[as.at]
local ax=aw.rec>65536 and p.mem(aw.rec,0x38)if ax and buffer.readu32(ax,0x10)==
aw.lo and buffer.readu32(ax,0x14)==aw.hi then local ay=buffer.readu32(ax,0x2c)
local az=bit32.band(ay,0x1ffff)local aA=az<as.cap and p.mem(as.slots+az*4,4)
local aB=aA and buffer.readu32(aA,0)or 0 if aA and bit32.band(aB,as.mask)==as.
mask and bit32.band(aB,0x7fe0000)==bit32.band(ay,0xfffe0000)then local aC=p.mem(
as.items+az*as.stride,0x80)if aC and buffer.readu8(aC,0x30)==4 then local aD=
buffer.readf32(aC,0x70)+32*buffer.readi16(aC,0x7c)local aE=buffer.readf32(aC,
0x74)+32*buffer.readi16(aC,0x7e)local aF=buffer.readf32(aC,0x78)if al(as.x,as.y,
as.z,aD,aE,aF)<=as.r then as.hits[#as.hits+1]={id=string.format(_ZS[73],aw.
hi,aw.lo),x=aD,y=aE,z=aF,flags=buffer.readu32(ax,0x34)}end end end end end if as
.at<#as.list then return end local av,aw,ax=#as.list,0,0 as.list=nil as.queue=as
.queue or{}if not as.names then local ay,az=pcall(vise.storage.get,
_ZS[145])as.names=ay and type(az)=='table'and az or{}end local ay=0
for az,aA in as.names do ay=math.max(ay,tonumber(aA)or 0)end for az,aA in(type(
ah.doors)=='table'and ah.doors or{})do if type(aA)=='table'and type(aA.name)==
_ZS[67]then ay=math.max(ay,tonumber(string.match(aA.name,_ZS[146]))or 0)end
end local az=false for aA,aB in as.hits do local aC=at.by[aB.id]if not aC and(as
.key or(aB.x+966)^2+(aB.y+1242)^2<2500)then if not as.names[aB.id]then ay+=1 as.
names[aB.id]=ay az=true end aC={id=aB.id,name='X'..tostring(as.names[aB.id]),
kind='new',fresh=true,m={x=aB.x,y=aB.y,z=aB.z+1,h=0,center=true}}at.all[#at.all+
1],at.by[aB.id]=aC,aC at.extra+=1 aw+=1 end if aC then ax+=1 aC.flags,aC.ox,aC.
oy,aC.oz=aB.flags,aB.x,aB.y,aB.z if as.key then aC.report=true end if(not aC.e
or aC.report)and not table.find(as.queue,aC)then table.insert(as.queue,aC)end
end end if az then pcall(vise.storage.set,_ZS[145],as.names)end at.
passes+=1 if as.key or aw>0 then ai.n=0 am(string.format(
_ZS[147]
,as.r,as.x,as.y,as.z,#as.hits,aw,av))end if as.key then d.show(_ZS[148],#
as.hits,as.r,aw)end end function p.scan_bind(ao)local ap,aq=pcall(vise.native.
call,_ZS[149],_ZS[150],2,ao.ox,ao.oy,ao.oz,0.1
)if ap and aq~=nil and vise.native.handle_valid(aq)then p.door_bind(ao,aq,
tostring(an(aj.GET_ENTITY_MODEL,aq)))if ao.m.center and ao.kind=='new'then local
ar=ao.mid or{0,0,1}local as,at,au=an(aj.OFFSET_IN_WORLD,aq,ar[1],ar[2],ar[3])if
type(as)==_ZS[3]and type(at)==_ZS[3]and type(au)==_ZS[3]then ao.m.x,ao.m.y
,ao.m.z=as,at,au end ao.m.h=tonumber(an(aj.GET_ENTITY_HEADING,aq))or 0 end end
if not ao.fresh and not ao.report then return end local ar=ak.door_listed(ao.id)
~=nil or ao.kind=='vault'local as=bit32.band(ao.flags or 0,1)==1 ai.n=0 if ar
then am(string.format(
_ZS[151]
,ao.name,ao.id,as and _ZS[152]or _ZS[153],ao.flags or 0,ao.ox,ao.oy,ao.oz))else
am(string.format(
_ZS[154]
,ao.id,ao.name,tostring(as),tostring(not as or p.door_kickable(ao.flags)),ao.m.x
,ao.m.y,ao.m.z,ao.m.h))am(string.format(_ZS[155]
,ao.name,ao.flags or 0,tostring(ao.model)))end ao.fresh,ao.report=nil,nil end
function p.doors_fill(ao,ap,aq)local ar,as=ak.cards,p.DOORS as.on=ah.door_esp==
true if not as.on then as.list={}return end if not as.all then p.doors_build()
end local at,au={},tonumber(ah.door_esp_range)or 80 as.detail=tonumber(ah.
door_esp_label_range)or 12 as.fills=(as.fills or 0)+1 for av,aw in as.all do
local ax=aw.m local ay=al(ao,ap,aq,ax.x,ax.y,ax.z)if ay>=au or(ah.
door_esp_same_floor==true and math.abs(aq-ax.z)>2.5)then aw.row=nil elseif aw.
row and ay>20 and(as.fills+av)%4~=0 then aw.row.d=al(ao,ap,aq,aw.row.x,aw.row.y,
aw.row.z-0.65)at[#at+1]=aw.row else local az=tonumber(ax.h)or 0 local aA,aB,aC=
ax.x-math.sin(az)*0.9,ax.y+math.cos(az)*0.9,ax.z+0.2 if ax.center then aA,aB,aC=
ax.x,ax.y,ax.z end if aw.e and not(vise.native.handle_valid(aw.e)and an(aj.
ENTITY_EXISTS,aw.e)==true)then aw.e=nil end if aw.e then local aD=aw.mid or{0,0,
1}local aE,aF,aG=an(aj.OFFSET_IN_WORLD,aw.e,aD[1],aD[2],aD[3])if type(aE)==
_ZS[3]and type(aF)==_ZS[3]and type(aG)==_ZS[3]then aA,aB,aC=aE,aF,aG aw.
off=aw.off or{aE-ax.x,aF-ax.y,aG-ax.z}end end local aD=an(aj.DOOR_IS_LOCKED,aw.
id)==true local aE=math.abs(tonumber(an(aj.DOOR_GET_RATIO,aw.id))or 0)if aw.kind
=='vault'then aD=aE<=0.08 end local aF=aE>0.08 and'OPEN'or aD and _ZS[138]or
_ZS[156]local aG,aH=p.door_opens(aw)local aI=aw.kind=='card'and ar.forced and
ar.forced[aw.id]==true and ak.door_rule(aw.id).locked~=false if aI then aF=aF..
_ZS[157]end local aJ=al(ao,ap,aq,aA,aB,aC)local aK=aw.off at[#at+1]={x=aA,y=aB,
z=aC+0.65,d=aJ,open=not(aD and aE<=0.08),snap=aH,name=aw.name,text=aw.name..' '
..aF,line2=(aD or aw.kind=='card')and aG or aw.kind=='new'and _ZS[158]or
'FREE',line3=string.format(_ZS[159],aA,aB,aC),line4=aK and string.
format(_ZS[160],aK[1],aK[2],aK[3])or'OFF ?'}aw.row=at[#at]local aL=
tostring(aD)..tostring(aI==true)..tostring(aw.off~=nil)if aw.kind~='game'and aw.
logged~=aL and(aw.e or as.passes>1)then aw.logged=aL ai.n=0 am(string.format(
_ZS[161]
,aw.name,aw.id,aF,at[#at].line2,ax.x,ax.y,ax.z,az,aA,aB,aC,aK and string.format(
_ZS[162],aK[1],aK[2],aK[3])or _ZS[163],aw.e and tostring(aw.model)or
_ZS[164]))end end end table.sort(at,function(av,aw)return av.d<aw.d end
)as.list=at end p.ROOMS={list={},labels={},on=false}function p.room_list()return
ak.room_load()end function p.rooms_build()local ao=p.ROOMS ao.all={}local 
function ap(aq,ar,as,at,au)local av=0 for aw,ax in as do local ay=as[aw%#as+1]av
+=ax.x*ay.y-ay.x*ax.y end local aw=av>=0 and 1 or-1 local ax={}for ay,az in as
do local aA=as[ay%#as+1]local aB,aC=aA.x-az.x,aA.y-az.y local aD=math.sqrt(aB*aB
+aC*aC)local aE=math.max(1,math.floor(aD/at+0.5))for aF=0,aD>0.05 and aE-1 or-1
do local aG=(aF+0.5)/aE ax[#ax+1]={x=az.x+aB*aG-aC/aD*aw*au,y=az.y+aC*aG+aB/aD*
aw*au,z=(az.z or ar)+((aA.z or ar)-(az.z or ar))*aG-0.9,kind=aq}end end ao.all[#
ao.all+1]={kind=aq,z=ar,dots=ax}end for aq,ar in ak.room_load()do if#ar.pts>=3
then ap(ar.kind,ar.z,ar.pts,0.8,0.12)end end local aq={}for ar=1,48 do aq[ar]={x
=-960.6+45*math.cos(ar/24*math.pi),y=-1241+45*math.sin(ar/24*math.pi)}end ap(
_ZS[165],5.6,aq,3,0)end function p.card_goals(ao,ap,aq)local ar,as=ak.cards,{}
if ah.card_esp~=true or ak.REST.closed then return as end for at,au in ar.list
or{}do local av=ak.CARD_KIND[au.kind]if av and not ar.have[av]and not(av==
'blank'and ar.have.card2)then as[#as+1]={x=au.x,y=au.y,z=au.z+0.25,name=ak.
CARD_NAME[av],text=ak.where_text(ao,ap,aq,au)}end end if ar.office and ar.have.
blank and not ar.have.card2 then as[#as+1]={x=ar.office.x,y=ar.office.y,z=ar.
office.z+0.3,name=_ZS[166],text=ak.where_text(ao,ap,aq,ar.office)}end
return as end function p.rooms_fill(ao,ap,aq)local ar=p.ROOMS ar.items=(ao+960.6
)^2+(ap+1241)^2<3600 and p.card_goals(ao,ap,aq)or{}ar.on=ah.room_esp==true if
not ar.on then ar.list,ar.labels={},{}return end if not ar.all then p.
rooms_build()end local as=tonumber(ah.room_esp_range)or 25 local at,au={},{}for
av,aw in ar.all do if math.abs(aq-aw.z)<2.6 or aw.kind==_ZS[165]then local ax=
aw.kind==_ZS[165]and 60 or as local ay=nil for az,aA in aw.dots do local aB=
math.sqrt((aA.x-ao)^2+(aA.y-ap)^2)if aB<ax then aA.d=aB at[#at+1]=aA if not ay
or aB<ay.d then ay=aA end end end if ay and ay.d<14 then au[#au+1]={x=ay.x,y=ay.
y,z=ay.z+1,d=ay.d,kind=aw.kind,name=aw.kind==_ZS[165]and _ZS[167]or ak.
ROOM_NAME[aw.kind]}end end end table.sort(at,function(av,aw)return av.d<aw.d end
)table.sort(au,function(av,aw)return av.d<aw.d end)ar.list,ar.labels=at,au local
av=ak.room_near(ao,ap,aq)local aw=f.eye_zone(ao,ap,aq)ar.here,ar.free=av and av.
kind or nil,aw ar.name=av and ak.ROOM_NAME[av.kind]or _ZS[168]if not ar.told
then ar.told=true ai.n=0 am(string.format(
_ZS[169],#ar.all-
1,#at,ar.name,aw and _ZS[170]or _ZS[171]))end end end return p