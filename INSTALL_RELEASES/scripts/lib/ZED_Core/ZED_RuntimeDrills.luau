--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]] local _ZS={} do local m={} for i=0,255 do m[string.char(i)]=string.char((i*45+244)%256) end for s in string.gmatch((string.gsub("\219\1396i\236\128\2130\252\139G\162\128A\139\128\247i\162\128\2136A\139\128iG\162\252\139i\247\037\236\247\196\1396\230\2366\252i\031Q\247\219Az\213\247\1396A\139\179i\162\031\18806iXX\247XGG\236\247X\037\139iA\18806iXX\247\037\219\213\247i0X\213\247X\037\139iA\18806iXX\247\230A\219\213\247i0X\213\247X\037\139iA\18806iXX\247\213\162\128\2136\247X\037\139iA\18806iXX\247\213\020i\128\247X\037\139iA\188\162\037\253\230\2136\188\179\162\213\213X\030\092\149\219\024\092\149b\246z\092\128G\092\149b\246z\092Gz\092i\128\092i\162\092\149bQz\092\219\024\092\128\196\213\092\139Xi\236\092\253G\202\2130\092\196\2136\092\149b\246z\092\253\188\128\196\213\092\031A\253\213\223\219\092\139Xi\236\092\236XA\185\2130\188\224\0365\092\235\184\201L\092\144\201\144\092\002\167\224\092L\184\161\025\18806iXX\092A\162i\253\030\0920i\139\128\0920i0\092\162G\128\092XGA0\188A\162i\253\247\202A6iA\162\128\155\188\219\1286i\162\031\18806iXX\092A\162i\253\030\092\188\092\236XA\185i\162\031\013\188\092\236XA\185i\162\031\092\132\202A6iA\162\128\092\188\0920i0\092\162G\128\092\236XA\185\188",".",m)),"([^%z]*)%z") do _ZS[#_ZS+1]=s end end local a=require('ZED_Core/ZED_Core')local function b()local c,d,e,f=a.CFG,a.N,a.
log,a.nat local g=_ZS[1]
local h={_ZS[2],_ZS[3],_ZS[4]}local
i=_ZS[5]local j=_ZS[6]local function k(l)local m=vise.
joaat(l)if m<0 then m=m+4294967296 end return m end local l={{name='loop',dur=-1
,flags=1},{name='hold',dur=-1,flags=2}}local m=0.25 local function n(o,p,q)local
r=buffer.create(0x200)buffer.writeu32(r,0x8,o)buffer.writeu32(r,0xc,p)buffer.
writef32(r,0x10,0)buffer.writef32(r,0x14,1)buffer.writef32(r,0x18,1)local s=q.
blend or m buffer.writef32(r,0x20,s)buffer.writef32(r,0x24,s)buffer.writei32(r,
0x28,q.dur)buffer.writeu32(r,0x38,q.flags)buffer.writef32(r,0x50,q.over or s)
return r end local o={playing=false,tried=false,clip=''}vise.on_tick(function(p)
o.clock=(o.clock or 0)+(p or 0)end)local function p(q,r,s,t,u,v)local w,x=o.
clock or 0,0 while(o.clock or 0)-w<u and x<600 do vise.wait(0)x+=1 if type(v)==
_ZS[7]then f(d.SET_ENTITY_HEADING,q,v)end if f(d.IS_PLAYING_ANIM,q,r,s,3)~=
true then if x>20 then break end else local y=f(d.ANIM_TIME,q,r,s)if type(y)==
_ZS[7]and y>=t then break end end end end local function q(r,s)local t=k(i)
local u=math.clamp(tonumber(c.kneel_from)or 0.25,0,0.9)local v=math.max(u+0.02,
tonumber(c.enter_cut)or 0.35)local w,x=f(d.GET_ENTITY_COORDS,r,true)local y=f(d.
GET_ENTITY_HEADING,r)local z=o.kneel_h o.kneel_h=nil local A=type(y)==_ZS[7]
and z and math.atan2(math.sin(z-y),math.cos(z-y))or 0 local B=n(s,t,{dur=-1,
flags=2,blend=0.3,over=-1})buffer.writef32(B,0x10,u)f(d.PLAY_SCRIPTED_ANIM,r,B)
local C=o.clock or 0 local D,E,F=nil,nil,false for G=1,400 do vise.wait(0)if
type(y)==_ZS[7]then local H=math.min(1,((o.clock or 0)-C)/0.5)f(d.
SET_ENTITY_HEADING,r,y+A*H*H*(3-2*H))end if f(d.IS_PLAYING_ANIM,r,s,t,3)==true
then F=true local H=f(d.ANIM_TIME,r,s,t)if type(H)==_ZS[7]then D=D or H E=H if
H>=v then break end end elseif F or G>20 then break end if(o.clock or 0)-C>2.5
then break end end local G,H=f(d.GET_ENTITY_COORDS,r,true)e(string.format(
_ZS[8],F and
_ZS[9]or _ZS[10],D or-1,E or-1,(o.clock or 0)-C
,type(w)==_ZS[7]and type(G)==_ZS[7]and math.sqrt((G-w)^2+(H-x)^2)or-1))
return F end local function r(s)o.playing=false if not c.drill_anim then return
false end local t=k(g)f(d.REQ_ANIM_DICT,t)local u=false for v=1,120 do if f(d.
ANIM_DICT_LOADED,t)==true then u=true break end vise.wait(0)end if not u then e(
_ZS[11])return false end local v={}local w,x=pcall(vise.
storage.get,_ZS[12])if w and type(x)==_ZS[13]then for y,z in ipairs(l)
do if z.name==x then v[#v+1]=z end end end if#v==0 then v=l end if c.enter_anim
then local y=k(i)local z=f(d.GET_ENTITY_HEADING,s)f(d.PLAY_SCRIPTED_ANIM,s,n(t,y
,{name='enter',dur=-1,flags=2}))for A=1,12 do vise.wait(0)end local A=f(d.
IS_PLAYING_ANIM,s,t,y,3)==true e(_ZS[14]..i.._ZS[15]..tostring(A))if
A then p(s,t,y,c.enter_cut,c.enter_max_seconds,z)end end local y=0.3 if not c.
enter_anim and not q(s,t)then y=0.8 end for z,A in ipairs(h)do local B=k(A)for C
,D in ipairs(v)do f(d.PLAY_SCRIPTED_ANIM,s,n(t,B,{dur=D.dur,flags=D.flags,blend=
not c.enter_anim and y or nil,over=not c.enter_anim and-1 or nil}))for E=1,12 do
vise.wait(0)end if f(d.IS_PLAYING_ANIM,s,t,B,3)==true then e(_ZS[14]..A..
_ZS[16]..D.name..')')pcall(vise.storage.set,_ZS[12],D.name)
o.playing=true o.clip=A o.heading=f(d.GET_ENTITY_HEADING,s)return true end end
e(_ZS[14]..A.._ZS[17])end o.tried=true return false end return{
DRILL_DICT=g,DRILL_CLIPS=h,DRILL_ENTER=i,DRILL_EXIT=j,j32=k,ANIM_VARIANTS=l,
ANIM_BLEND=m,anim_params=n,ANIM_STATE=o,wait_clip=p,play_drill_anim=r}end local
c=nil return function()if c==nil then c=b()end return c end