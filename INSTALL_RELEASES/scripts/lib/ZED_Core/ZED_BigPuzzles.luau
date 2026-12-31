--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]] local _ZS={} do local m={} for i=0,255 do m[string.char(i)]=string.char((i*3+207)%256) end for s in string.gmatch((string.gsub("\135\226\134\223\14025\1402\187\135\226\134\223\1403\224\2204\187\039\043\038\0390\130\043\187\039\043\038\0390\039\128\216\213\187\039\043\038\0390\127\210\125\215\187\039\043\038\0390\129\126\040\211\215\187\2202572\225\187\220\222\225\220\2232\187\220\2245\13525\1402\135\187\140\220252y\027\187\209\038\124\212\044\043\038\124\210\187\126\213\043\130\2150\042\128\045\2100\127\129\187\126\213\043\130\2150\042\128\045\2100\130\039\187\126\213\043\130\2150\042\128\045\2100\130\0430\128\213\127\046\187\126\213\043\130\2150\042\128\045\2100\039\128\216\2130\128\213\127\046\187\126\213\043\130\2150\042\128\045\2100\127\210\125\2150\128\213\127\046\187\126\213\043\130\2150\042\128\045\2100\129\126\040\211\2150\128\213\127\046\187\126\213\043\130\2150\044\043\129\126\213\215\187\126\213\043\130\2150\039\130\124\212\187\126\213\043\130\2150\041\130\042\043\187\126\213\043\130\2150\124\128\213\215\210\131\2150\038\187\126\213\043\130\2150\124\128\213\215\210\131\2150\209\187\126\213\043\130\2150\124\128\213\215\210\131\2150\131\187\126\213\043\130\2150\124\128\213\215\210\131\2150\046\187\203\227\125\035\205\204\203\206w\204\203v\205\205w\206\206\033\187\222\204\033\031\226\204\033\0311\202\037\187\126\213\043\130\2150\043\211\128\213\210\187\126\213\043\130\2150\038\215\215\038\124\212\187\126\213\043\130\2150\038\126\042\187\126\213\043\130\2150\210\213\215\210\129\187\126\213\043\130\2150\129\210\127\128\038\039\187\126\213\043\130\2150\124\128\045\210\129\187\126\213\043\130\2150\044\210\127\210\124\2150\216\210\038\043\128\213\187\210\213\215\126\215\046yy\040\210\2150\210\213\215\126\215\0460\211\210\038\127\215\211\1873\202\037\222\204\033\187\043\210\039yy0\040\210\2150\043\210\0390\215\128\215\038\1270\038\129\042\128\130\129\1873\202\037\221\204\033\1875\226\13812\225\18732\134\22373\027r\135\027\202\037\027r\135\187\134\225\138\224\226\225\027ruv\221\027\202\037\027ruv\221\187\138\13607\225\2222\140\187\1407\225\2225\136\187\138\2225\222\136\134\1382\027\187y\027\2265\223\224\22042\135\027\134\136\134\2225\031\027\142\224\226\027\2232\2217\027732\0271\13454\187\139\22699\22320\1870\225\134\135\222\226\140\187\220\224\1352\027\136\134\1382y\027\1407\134\22572\135\031\027\225\224\2265\135\140\027\223\224\1407\027\140\224\027\221\134\225y\027\187\220\224\1352\027\136\134\1382y\027\140\224\223\1412\135\0278\22273\027ru\203\221\027\140\027\2232\2217\031\027\225\224\2265\135\140\027\223\224\1407\02712\221\224\2252y\027r\135\187\220\224\1352\027\136\134\1382y\027\225\224\2265\135\027\223\224\1407\031\027\1877\225\224\2261\2232\187\220\224\1352\027\136\134\1382y\027\14032\0278\134\140\0273\226\2257\027s\187\030\031\027\220\223\224\1402\135\031\027\14032\027\222\140\027\221\22522\027\134\136\134\2225\187\220\224\1352\027\136\134\1382y\027\14032\0271\225\22442\027\224\221\221\027732\027\1345\222\138\1347\222\2245\031\027\220\223\224\1402\135\187\125\126\213\039\027\215\211\210\027\124\128\039\210\187\038\124\124\210\044\044\027\040\129\038\213\215\210\039\187\044\046\044\215\210\042\027\127\128\124\212\210\039\187\215\128\128\027\044\127\128\216\187\213\210\216\027\124\128\039\210\027\124\128\042\126\213\040\187\038\129\129\128\216\044\1878\222\2252\027\136\134\1382y\027\1407\134\22572\135\031\027\1403\224\2204\140\027\140\224\027\221\134\225y\027\1878\222\2252\027\136\134\1382y\027\140\224\223\1412\135\031\027\1403\224\2204\140y\027\1878\222\2252\027\136\134\1382y\02773\222\225\135\027\1403\224\2204\031\027732\027\134\223\134\225\138\027\136\2242\140\027\224\221\221\187\124\130\215\027\128\213\027\040\129\210\210\213\187\038\127\038\129\042\027\124\130\215\187\038\127\038\129\042\027\215\129\126\040\040\210\129\210\039\187\223\224\134\135\2225\136\187\138\222\225\225\224\225\027\136\134\1382y\027\1407\134\22572\135\187\1402\225\1412\225\187\138\222\225\225\224\225\027\136\134\1382y\0271\224\2265\1352\135\027\136252\225\1347\224\225\027\226\1402\135\027\140\134\2212\027\221\134\223\2231\134\2204\187\138\222\225\225\224\225\027\136\134\1382y\027\139\22699\2232\027\2252\134\135\142\027\134\22172\225\027\187\0271\224\2265\1352\135\027\134772\138\1397s\140\030\187\138\222\225\225\224\225\027\136\134\1382y\027\140\224\223\1412\135\0278\22273\027ru\203\221\027\140\027\2232\2217\187\138\222\225\225\224\225\027\136\134\1382y\027\224\2267\027\224\221\0277\222\1382\031\027\187\217\210\0390\126\138\134\1362\140\032\225\2225\1360\221\222\223\223u\1395\136\187\217\210\0390\209\134540\225\2225\1360\221\222\223\223\187\217\210\0390\126\138\134\1362\140\032\225\2225\13609\22452u\1395\136\187\217\210\0390\209\134540\225\2225\13609\22452\187\132\217\210\0390\209\13454\2112\222\1407\218\027\224\225\222\136\2225\134\223\027\223\224\134\135\2225\136\027\225\2225\136\02772\2277\226\2252\027\2265\134\141\134\222\223\1341\2232y\027\187\124\038\042\210\129\038\027\038\124\124\210\044\044\187\126\213\126\215\126\038\127\126\217\126\213\040\027\042\126\129\129\128\129\027\129\128\130\215\126\213\040\187\212\210\210\043\027\043\128\044\126\215\126\128\213\027\027\032\027\027\131\027\215\128\027\124\038\213\124\210\127\187\129\210\038\124\211\027\215\211\210\027\124\038\042\210\129\038\027\124\211\126\043\187\129\210\124\128\129\039\126\213\040\044\027\216\126\043\210\039\187\124\038\042\210\129\038\044\027\044\215\126\127\127\027\128\213\187",".",m)),"([^%z]*)%z") do _ZS[#_ZS+1]=s end end local a=require('ZED_Core/ZED_Input')local b=require('ZED_Core/ZED_Prompts').
KEYS local c=require('ZED_Core/ZED_Notice')local d=require(
'ZED_Core/ZED_Animation')local e=require('ZED_Core/ZED_Sound')local f=require(
'ZED_Core/ZED_Core')local g=require('ZED_Core/ZED_Hud')return function(h)local i
=h.ACQ local j=h.CFG local k=h.LOGN local l=h.MAP local m=h.N local n=h.SLOW
local o=h.TR local p=h.UI_KEEP local q=h.dist local r=h.j32 local s=h.log_ local
t=h.nat local u=h.pad_axis local v=h.pad_down local w=h.pad_just local x=h.
pad_on function n.gar_call(y,z,...)local A,B=pcall(vise.native.call,y,z,...)
return A and B or nil end n.DEV={pad=nil,force=nil}function n.dev_tick()n.DEV.
pad=a.device()=='pad'end function n.dev_kind()local y=n.DEV if y.force then
return y.force end if not y.pad then return'key'end local z,A=pcall((vise.input)
.pad_type)return z and(A==_ZS[1]or A==_ZS[2])and'ps'or'pad'end
function n.nav(y,z,A,B)y.hold=y.hold or{}local C,D=u('LX'),u('LY')local E=B==
true and a.device()~='pad'if E then C,D=0,0 end local function F(G,H,I,J,K)if
not(vise.input.is_key_down(H)==true or vise.input.is_key_down(I)==true or not E
and v(J)or K)then y.hold[G]=nil return false end if not y.hold[G]then y.hold[G]=
0.28 return true end y.hold[G]-=z if y.hold[G]<=0 then y.hold[G]=A return true
end return false end local G=math.abs(C)>math.abs(D)local H=B and 0x26 or nil
return F('u',H or 0x57,0x26,_ZS[3],D>0.55 and not G),F('d',H and 0x28 or 0x53
,0x28,_ZS[4],D<-0.55 and not G),F('l',H and 0x25 or 0x41,0x25,_ZS[5],C
<-0.55 and G),F('r',H and 0x27 or 0x44,0x27,_ZS[6],C>0.55 and G)end
function n.button(y,z,A,B,C,D)local E,F={28,28,33,1},{244,246,248,1}if z=='key'
then local G=D*0.42/0.7 local H=math.max(D,(y.measure and y.measure(A.key,G,
'heavy')or#A.key*G*0.55)+D*0.7)if B then y.rect(B,C,H,D,F)y.rect(B,C+D-3,H,3,{
160,168,178,1})y.text(A.key,B+H/2,C+D*0.27,{size=G,face='heavy',capline=true,
align=_ZS[7],color=E})end return H end if not B then return D end local G,H=
math.floor(B+D/2),math.floor(C+D/2)if A.pad=='DPAD'then local I=math.floor(D*
0.17)y.rect(G-I,C,I*2,D,F)y.rect(B,H-I,D,I*2,F)return D end if z=='pad'then y.
icon('btn_'..string.lower(A.pad),B,C,D,D,{255,255,255,1})return D end y.shape(
_ZS[8],B,C,D,D,{58,62,72,1})local I,J=math.floor(D*0.24),3 if A.pad=='A'then
for K=-4,4 do local L=math.floor(K*I/4+0.5)y.rect(G+L-1,H+L-1,J,J,{124,178,232,1
})if K~=0 then y.rect(G+L-1,H-L-1,J,J,{124,178,232,1})end end elseif A.pad=='B'
then y.shape('ring',G-I-1,H-I-1,I*2+3,I*2+3,{240,110,100,1})end return D end
function n.hints(y,z,A,B)local C=n.dev_kind()local D,E=30,13 local F=E/0.7 local
G,H={},0 for I,J in B do G[I]={n.button(y,C,J,nil,A,D),y.measure and y.measure(o
.t(J.text),F,_ZS[9])or#J.text*F*0.5}H+=G[I][1]+10+G[I][2]+(I<#B and 34 or 0
)end local I=math.floor(z-H/2)for J,K in B do n.button(y,C,K,I,A,D)I+=G[J][1]+10
y.text(o.t(K.text),I,A+(D-E)/2,{size=F,face=_ZS[9],capline=true,align=
'left',color={240,244,248,1}})I+=G[J][2]+34 end end n.PLACE={on=false,scene=nil}
function n.place(y,z,A,B,C)local D=n.PLACE if D.on then return end n.place_end()
D.on=true local E=z.h or 0 D.scene=d.flow_place(y,{x=z.x,y=z.y,z=z.z,h=E},{face=
{x=z.x-math.sin(E)*0.6,y=z.y+math.cos(E)*0.6,z=z.z},clock=h.clock,dict=A,clip=A
and'base'or nil,back=math.clamp(tonumber(j.puzzle_stand_back)or 0.11,0,0.4),
blend=0.5,done=function(F,G)D.on=false if F then local H,I=pcall(B)if H then
return end s(_ZS[10]..tostring(I))n.place_end()end if C then C()end end})end
function n.place_end()local y=n.PLACE.scene n.PLACE.scene,n.PLACE.on,n.PLACE.
code=nil,false,nil if y then y:stop()end end function n.pad_press(y)return w(y)
and a.device()=='pad'end function n.leave_now()return a.key_just(_ZS[11])or
n.pad_press('B')end n.MOVES={_ZS[12],_ZS[13],
_ZS[14],_ZS[15],_ZS[16],
_ZS[17],_ZS[18],_ZS[19],_ZS[20]}n.ON_ARROWS={
_ZS[21],_ZS[22],_ZS[23],_ZS[24]}function
n.arrow_down()for y=0x25,0x28 do if vise.input.is_key_down(y)==true then return
true end end return false end function n.hold_still(y)local function z(A)n.
gar_call(_ZS[25],_ZS[26],0,r(A),true)end local A=y==true and
n.arrow_down()if y~=true or A or a.device()=='pad'then for B,C in n.MOVES do z(C
)end end if A then for B,C in n.ON_ARROWS do z(C)end end for B,C in{
_ZS[27],_ZS[28],_ZS[29],_ZS[30],_ZS[31],
_ZS[32],_ZS[33]}do z(C)end end n.HURT={ped=nil,health=nil,
armour=nil}function n.was_hurt(y)local z=n.HURT local A,B=pcall(vise.native.call
,_ZS[34],_ZS[35],y)local C,D=pcall(vise.native.call,
_ZS[36],_ZS[37],y)B=A and type(B)==_ZS[38]and B or nil D=
C and type(D)==_ZS[38]and D or nil local E=nil if z.ped==y then if B and z.
health and B<z.health then E=string.format(_ZS[39],z.health,B)elseif D
and z.armour and D<z.armour-0.01 then E=string.format(_ZS[40],z.
armour,D)end end z.ped,z.health,z.armour=y,B,D return E~=nil,E end function n.
gun_away(y)local z=t(m.GET_SELECTED_WEAPON,y)n.game_gun=type(z)==_ZS[38]and z~=
0 and z~=0xa2719263 and z or nil end function n.gun_back(y)if n.game_gun then t(
m.SET_CURRENT_WEAPON,y,n.game_gun,true,0,false,false,0)end n.game_gun=nil end n.
TRY={}do local y,z=pcall(vise.storage.get,_ZS[41])if y and type(z)=='table'
then for A,B in z do if type(A)==_ZS[42]and type(B)=='table'and type(B.n)==
_ZS[38]and type(B.x)==_ZS[38]then n.TRY[A]=B end end end end function n.
try_save()pcall(vise.storage.set,_ZS[41],n.TRY)end function n.try_at(y)if not
y.key then y.key='test'n.TRY.test=nil end local z=n.TRY[y.key]if not z then z={n
=0,x=y.x,y=y.y,z=y.z}n.TRY[y.key]=z end return z end function n.try_lost(y)local
z=n.try_at(y)z.n+=1 z.left=nil if y.key=='test'and z.n>=3 then n.TRY.test=nil
return 3 end n.try_save()return z.n end function n.try_won(y)n.TRY[y.key]=nil n.
try_save()end function n.try_left(y,z)n.try_at(y).left=math.max(z,3)n.try_save()
end function n.try_locked(y)local z=n.TRY[y]return z~=nil and z.n>=3 end
function n.try_far(y,z,A)for B,C in table.clone(n.TRY)do if q(y,z,A,C.x,C.y,C.z)
>j.leave_radius*2 then if C.n>=3 then s(_ZS[43]..B..
_ZS[44])end n.TRY[B]=nil n.try_save()end end end
local y={pc=1.3,server=1.4,roof=1.4}function n.puzzle_near(z)return math.clamp(
tonumber(j[_ZS[45]..z.._ZS[46]])or y[z],0.5,5)end function n.puzzle_far(z)
return math.clamp(tonumber(j.puzzle_leave_radius)or 2.5,n.puzzle_near(z)+0.5,10)
end n.CODE={on=false,lost=0,cols=5,rows=6,time=60}function f.SLOW.code_music(z)
local A,B=n.CODE,n.WIRE e.puzzle((A.on and not A.outro or B.on and not B.outro)
and not f.SLOW.paused,z)end function n.code_pair(z)for A=1,50 do local B=math.
random(0,99)local C=true for D,E in z do if E==B then C=false end end if C then
return B end end return 0 end function n.code_free()local z=n.CODE for A=1,200
do local B=math.random(#z.cell)if not z.part[B]and B~=z.at_i then return B end
end return 1 end function n.code_new()local z=n.CODE z.cols=math.clamp(math.
floor(tonumber(j.puzzle_lanes)or 5),4,8)z.code,z.got,z.cell,z.part,z.new,z.life=
{},{},{},{},{},{}for A=1,4 do z.code[A]=n.code_pair(z.code)end for A=1,z.cols*z.
rows do z.cell[A],z.new[A]=n.code_pair(z.code),0 end z.at_i=(math.floor(z.rows/2
)-1)*z.cols+math.ceil(z.cols/2)for A=1,4 do local B=n.code_free()z.cell[B],z.
part[B],z.life[A]=z.code[A],A,3+A*0.9 end z.left,z.mix,z.state,z.t,z.bad=z.time,
0.5,'play',0,0 end function n.code_start(z,A,B,C)local D=n.CODE n.code_new()D.
fail,D.alarm=C,nil local E=n.try_at(A)D.lost,D.left=E.n,E.left or D.time n.
gun_away(z)D.on,D.at,D.done,D.wait,D.hold=true,A,B,0.25,{}D.intro_len=math.
clamp(tonumber(j.puzzle_glitch_seconds)or 0.9,0,5)D.intro,D.outro=D.intro_len,
nil D.walks=a.move_watch(h.clock)D.posed=n.PLACE.scene~=nil t(m.
SET_CURRENT_WEAPON,z,0xa2719263,true,0,false,false,0)s(
_ZS[47]..D.lost)end function n.code_stop(z)
local A=n.CODE if not A.on then return end A.on,A.outro=false,nil if A.state==
'play'then n.try_left(A.at,A.left)end n.place_end()n.gun_back(z)end function n.
code_cancel(z)local A=n.CODE if A.outro then return end e.puzzle_cancel()A.
outro_len=math.clamp(tonumber(j.puzzle_glitch_out_seconds)or 0.5,0,3)if A.
outro_len<=0 then n.code_stop(z)return end A.outro=A.outro_len if A.intro>0 then
A.outro=A.outro_len*math.clamp(1-A.intro/A.intro_len,0.1,1)end A.intro=0 end
function n.code_press()local z=n.CODE local A=z.part[z.at_i]if A and not z.got[A
]then z.got[A]=z.at_i for B=1,4 do if not z.got[B]then return end end z.state,z.
t='win',2 k.n=0 s(string.format(
_ZS[48],z.left,z.lost))
elseif not A then z.left=math.max(0,z.left-4)z.bad=0.4 e.error()end end function
n.code_lost(z)local A=n.CODE A.lost=n.try_lost(A.at)A.state,A.t='lost',2.4 k.n=0
s(_ZS[49]..A.lost..' of 3')if A.lost<3 then return end A.alarm
=true if A.fail then A.fail()return end do t(m.SET_WANTED,z,j.wanted_on_alarm)c.
show(_ZS[50])end end function n.code_field(z)local A=n.CODE for B=1,#A.new do
A.new[B]=math.max(0,A.new[B]-z)end A.mix-=z if A.mix<=0 then A.mix=0.45 for B=1,
math.max(4,math.floor(#A.cell*0.19+0.5))do local C=n.code_free()A.cell[C],A.new[
C]=n.code_pair(A.code),0.25 end end for B=1,4 do if not A.got[B]then A.life[B]-=
z if A.life[B]<=0 then A.life[B]=4.5+math.random()*1.5 for C,D in A.part do if D
==B then A.part[C]=nil A.cell[C],A.new[C]=n.code_pair(A.code),0.25 break end end
local C=n.code_free()A.cell[C],A.part[C],A.new[C]=A.code[B],B,0.25 end end end
end function n.code_tick(z,A,B,C,D)local E=n.CODE local F=n.PLACE.on and n.PLACE
.code==true if not E.on and not F then n.HURT.ped=nil return end local G,H=n.
was_hurt(z)if G then k.n=0 s(_ZS[51]..tostring(H)..
_ZS[52])if n.PLACE.scene then n.PLACE.scene.blend=0.12
end n.HURT.ped=nil if not E.on then n.place_end()return end local I,J=E.state==
'win',E.done E.alarm=nil n.code_stop(z)if I then n.try_won(E.at)if J then J()end
end return end if not E.on then return end p.t=math.max(p.t,1)local I=math.sqrt(
(A-E.at.x)^2+(B-E.at.y)^2)if l.on or I>12 or math.abs(C-E.at.z)>2 then n.
code_stop(z)return end if I>n.puzzle_far('pc')and not E.outro then n.
code_cancel(z)end if not E.on then return end n.hold_still(true)local J=n.PLACE.
scene if not E.outro and(a.device()~='pad'and not n.arrow_down()and E.walks()or
J and J.state=='over'or E.posed and not J)then s(
_ZS[53])n.code_cancel(z)if not E.on
then return end n.place_end()end if E.outro then E.outro-=D if E.outro<=0 then n
.code_stop(z)end return end if E.intro>0 then E.intro-=D if n.leave_now()then n.
code_cancel(z)end return end if E.wait>0 then E.wait-=D return end if E.state~=
'play'then E.t-=D if E.t>0 then return end if E.state=='win'then local K=E.done
n.code_stop(z)n.try_won(E.at)if K then K()end elseif E.alarm then E.alarm=nil n.
code_stop(z)else n.code_new()end return end local function K(L,M)return vise.
input.just_pressed(L)==true or(M~=nil and n.pad_press(M))end if n.leave_now()
then n.code_cancel(z)return end E.bad=math.max(0,E.bad-D)n.code_field(D)local L,
M=(E.at_i-1)%E.cols,math.floor((E.at_i-1)/E.cols)local N,O,P,Q=n.nav(E,D,0.08,
true)if P then L=(L-1)%E.cols end if Q then L=(L+1)%E.cols end if N then M=(M-1)
%E.rows end if O then M=(M+1)%E.rows end local R=M*E.cols+L+1 if R~=E.at_i then
e.puzzle_move()end E.at_i=R if K('ENTER','A')then n.code_press()end if E.state~=
'play'then return end E.left-=D if E.left<=0 then E.left=0 n.code_lost(z)end end
function n.glitch(z,A,B,C,D,E)return g.glitch(z,A,n.CODE.outro and n.CODE.
outro_len or n.CODE.intro_len,B,C,D,E)end function n.code_draw(z)local A=n.CODE
if not A.on or not A.code then return end local B,C=85,58 local D,E=math.max(560
,A.cols*B+80),640 local F,G=z.width()/2-D/2,1080/2-E/2 local H=nil if A.outro or
(A.intro or 0)>0 then H=n.glitch(z,math.clamp(A.outro and A.outro/A.outro_len or
1-A.intro/A.intro_len,0,1),F,G,D,E)z=H end local I,J,K,L={46,160,84,1},{240,244,
248,1},{120,134,150,1},{206,58,54,1}local M={90,200,210,1}local function N(O,P,Q
,R,S,T,U)z.text(o.t(O),P,Q,{size=R/0.7,face=U or _ZS[9],capline=true,color=S
,align=T or'left'})end z.rect(F,G,D,E,{9,14,22,0.94})z.rect(F,G,D,4,M)N(
_ZS[54],F+40,G+30,20,J)for O=1,3 do z.rect(F+D-40-(4-O)*34+8,G+36,26,8,(
A.alarm or O<=A.lost)and L or{62,68,80,1})end for O=1,4 do local P=F+D/2-230+(O-
1)*120 z.rect(P,G+76,100,62,A.got[O]and I or{30,42,58,1})local Q,R=string.
format('%02d',A.code[O]),0 if H then Q,R=H.number(O+100,Q)end N(Q,P+50+R,G+93,28
,J,_ZS[7],'heavy')end local O=math.clamp(A.left/A.time,0,1)z.rect(F+40,G+156,D
-80,8,{36,44,56,1})if O>0 then z.rect(F+40,G+156,(D-80)*O,8,(A.bad>0 or O<0.25)
and L or M)end if A.state~='play'then local P=A.state=='win'N(P and
_ZS[55]or A.alarm and _ZS[56]or _ZS[57],F+D/2,G+340,34,P and{
90,220,130,1}or L,_ZS[7])if not P and not A.alarm then N(_ZS[58],F+D
/2,G+396,14,K,_ZS[7])end return end local P=F+D/2-A.cols*B/2 for Q,R in A.cell
do local S,T=(Q-1)%A.cols,math.floor((Q-1)/A.cols)local U,V=P+S*B,G+190+T*C
local W=A.part[Q]local X=W and A.got[W]==Q if X then z.rect(U+4,V+4,B-8,C-8,I)
end if Q==A.at_i then local Y=A.bad>0 and L or J z.rect(U+2,V+2,B-4,3,Y)z.rect(U
+2,V+C-5,B-4,3,Y)z.rect(U+2,V+2,3,C-4,Y)z.rect(U+B-5,V+2,3,C-4,Y)end local Y,Z=
string.format('%02d',R),0 if H then Y,Z=H.number(Q,Y)end N(Y,U+B/2+Z,V+C/2-10,20
,(X or Q==A.at_i)and J or A.new[Q]>0 and M or K,_ZS[7],'heavy')end if H then H
.over()return end n.hints(z,F+D/2,G+E-60,{{key=_ZS[59],pad='DPAD',text=b.
code_move},{key='ENTER',pad='A',text=b.code_lock},{key=_ZS[11],pad='B',text=
b.leave}})end n.WIRE={on=false,hits=0}n.WIRE_CLIP=d.CLIPS.work[1]function n.
wire_new()local z=n.WIRE z.w,z.sel,z.flash,z.state,z.t={},1,0,'play',0 local A={
1,2,3,4,5}for B=1,5 do z.w[B]={cut=false,live=true,t=0.6+math.random()*1.6,old=0
,to=table.remove(A,math.random(#A)),run=math.random()}end end function n.
wire_start(z,A,B)local C=n.WIRE if not C.w or C.state~='play'then n.wire_new()
end C.on,C.at,C.done,C.wait=true,A,B,0.25 C.intro_len=math.clamp(tonumber(j.
puzzle_glitch_seconds)or 0.9,0,5)C.intro,C.outro=C.intro_len,nil t(m.
SET_CURRENT_WEAPON,z,0xa2719263,true,0,false,false,0)local D=n.try_at(A)C.hits=D
.n s(_ZS[60]..C.hits)end function n.wire_stop(z)
local A=n.WIRE if not A.on then return end A.on=false n.place_end()end function
n.wire_cancel(z)local A=n.WIRE if A.outro then return end e.puzzle_cancel()A.
outro_len=math.clamp(tonumber(j.puzzle_glitch_out_seconds)or 0.5,0,3)if A.
outro_len<=0 then n.wire_stop(z)return end A.outro=A.outro_len if A.intro>0 then
A.outro=A.outro_len*math.clamp(1-A.intro/A.intro_len,0.1,1)end A.intro=0 end
function n.wire_cut(z)local A=n.WIRE local B=A.w[A.sel]if B.cut then return end
local C=0 if not B.live or B.old>0 then B.cut=true for D,E in A.w do if not E.
cut then C+=1 end end if C==0 then A.state,A.t='win',1.6 k.n=0 s(
_ZS[61]..A.hits)return end for D=1,5 do if not A.w[A.sel].
cut then break end A.sel=A.sel%5+1 end return end A.hits=n.try_lost(A.at)A.flash
=0.5 e.error()if A.hits<3 then return end A.state,A.t='lost',2.4 k.n=0 s(
_ZS[62])t(m.SET_WANTED,z,j.wanted_on_alarm)
c.show(_ZS[50])end function n.wire_tick(z,A,B,C,D)local E=n.WIRE if not E.on
then return end p.t=math.max(p.t,1)if l.on or math.sqrt((A-E.at.x)^2+(B-E.at.y)^
2)>n.puzzle_far('roof')+2 or math.abs(C-E.at.z)>2 then n.wire_stop(z)return end
if E.state=='play'and math.sqrt((A-E.at.x)^2+(B-E.at.y)^2)>n.puzzle_far('roof')
then n.wire_cancel(z)end if not E.on then return end n.hold_still()if E.outro
then E.outro-=D if E.outro>0 then return end local F,G=E.state=='win',E.done if
E.state~='play'then E.w=nil end n.wire_stop(z)if F then n.try_won(E.at)if G then
G()end end return end if E.intro>0 then E.intro-=D if n.leave_now()then n.
wire_cancel(z)end return end if E.wait>0 then E.wait-=D return end if E.state~=
'play'then E.t-=D if E.t>0 then return end E.outro_len=math.clamp(tonumber(j.
puzzle_glitch_out_seconds)or 0.5,0,3)E.outro=E.outro_len return end local F=0
for G,H in E.w do if H.cut then F+=1 end end for G,H in E.w do if not H.cut then
H.t-=D H.old=math.max(0,H.old-D)H.run=(H.run+D*0.9)%1 if H.t<=0 then H.live=not
H.live H.old=H.live and 0.07 or 0 H.t=H.live and(0.9+math.random()*1.2)or(1.15-F
*0.1)end end end E.flash=math.max(0,E.flash-D)local function G(H,I)return vise.
input.just_pressed(H)==true or(I~=nil and n.pad_press(I))end if n.leave_now()
then n.wire_cancel(z)return end local H,I=n.nav(E,D,0.16)if H or I then e.
puzzle_move()end if H then E.sel=(E.sel-2)%5+1 end if I then E.sel=E.sel%5+1 end
if E.flash<=0 and(G('ENTER','A')or G('SPACE'))then n.wire_cut(z)end end n.
WIRE_COL={{214,72,64},{70,130,220},{226,186,60},{220,224,230},{178,96,200}}
function n.wire_draw(z)local A=n.WIRE if not A.on or not A.w then return end
local B,C=760,560 local D,E=z.width()/2-B/2,1080/2-C/2 local F=nil if A.outro or
(A.intro or 0)>0 then F=g.glitch(z,math.clamp(A.outro and A.outro/math.max(A.
outro_len,0.01)or 1-A.intro/A.intro_len,0,1),A.outro and A.outro_len or A.
intro_len,D,E,B,C)z=F end local G,H,I,J={240,244,248,1},{70,220,120,1},{226,58,
52,1},{58,64,74,1}local function K(L,M,N,O,P,Q)z.text(o.t(L),M,N,{size=O/0.7,
face=_ZS[9],capline=true,color=P,align=Q or'left'})end z.rect(D,E,B,C,{30,
33,38,0.96})z.rect(D+14,E+14,B-28,C-28,{14,16,20,1})if A.flash>0 then z.rect(D+
14,E+14,B-28,C-28,{255,120,90,A.flash*0.7})end K(_ZS[63],D+40,E+38,20,G)
for L=1,3 do z.rect(D+B-40-(4-L)*34+8,E+44,26,8,L<=A.hits and I or J)end if A.
state~='play'then local L=A.state=='win'K(L and _ZS[64]or _ZS[65],D+
B/2,E+260,34,L and H or I,_ZS[7])if F then F.over()end return end local L,M=
math.floor(D+116),math.floor(D+B-60)local function N(O)return math.floor(E+112+(
O-1)*74)end local O={3,1,4,2,5}for P=1,2 do for Q,R in A.w do local S=Q==A.sel
if(P==2)~=S then continue end local T=n.WIRE_COL[Q]local U,V=N(Q),N(R.to)+30
local W=L+180+O[Q]*50 local X=R.cut and 0.4 or S and 1 or 0.75 local Y={math.
floor(T[1]*X),math.floor(T[2]*X),math.floor(T[3]*X),1}local Z=S and not R.cut
and 12 or 8 local _,aa=math.min(U,V),math.max(U,V)if R.cut then z.rect(L,U-Z/2,
70,Z,Y)z.rect(L+110,U-Z/2,W-L-110,Z,Y)else z.rect(L,U-Z/2,W-L,Z,Y)end z.rect(W-Z
/2,_-Z/2,Z,aa-_+Z,Y)z.rect(W,V-Z/2,M-W,Z,Y)if R.live and not R.cut then local ab
,ac,ad=W-L,aa-_,M-W local ae=R.run*(ab+ac+ad)local af,ag=L+ae,U if ae>ab+ac then
af,ag=W+(ae-ab-ac),V elseif ae>ab then af,ag=W,U+(V>U and 1 or-1)*(ae-ab)end z.
rect(math.floor(af)-7,math.floor(ag)-7,14,14,{255,255,235,1})end z.rect(M,V-10,
14,20,J)z.shape(_ZS[8],D+62,U-17,34,34,R.cut and J or R.live and I or H)if S
then z.rect(D+34,U-26,5,52,G)if not R.cut then z.rect(L+88,U-20,4,40,G)end end
end end if F then F.over()return end n.hints(z,D+B/2,E+C-64,{{key='W / S',pad=
'DPAD',text=b.wire_pick},{key='ENTER',pad='A',text=b.wire_cut},{key=_ZS[11],
pad='B',text=b.leave}})end n.MIR={on=false,cols=9,rows=6,time=60,tries=0}n.
MIR_DIR={{1,0},{0,1},{-1,0},{0,-1}}function n.mir_turn(aa,ab)if ab==1 then
return({4,3,2,1})[aa]end return({2,1,4,3})[aa]end function n.mir_trace()local aa
=n.MIR local ab,ac,ad=1,aa.inrow,1 local ae,af={{0,ac}},{}for ag=1,200 do if ab<
1 or ab>aa.cols or ac<1 or ac>aa.rows then ae[#ae+1]={ab,ac}return ae,ab==aa.out
[1]and ac==aa.out[2]end local z=aa.grid[(ac-1)*aa.cols+ab]if z then local A=((ac
-1)*aa.cols+ab)*8+ad if af[A]then return ae,false end af[A]=true ae[#ae+1]={ab,
ac}ad=n.mir_turn(ad,z)end ab,ac=ab+n.MIR_DIR[ad][1],ac+n.MIR_DIR[ad][2]end
return ae,false end function n.mir_step(aa,ab,ac)local ad=n.MIR local ae,af=nil,
1e9 for ag,z in ad.list do local A=(z[1]-aa[1])*ab+(z[2]-aa[2])*ac local B=math.
abs((z[1]-aa[1])*ac)+math.abs((z[2]-aa[2])*ab)if A>0 and A+B*2.2<af then ae,af=z
,A+B*2.2 end end return ae end function n.mir_easy()local aa=n.MIR local ab={}
for ac in aa.grid do ab[#ab+1]=ac end local ac=false for ad=1,#ab do aa.grid[ab[
ad] ]=3-aa.grid[ab[ad] ]for ae=ad,#ab do if ae>ad then aa.grid[ab[ae] ]=3-aa.
grid[ab[ae] ]end local af,ag=n.mir_trace()if ae>ad then aa.grid[ab[ae] ]=3-aa.
grid[ab[ae] ]end if ag then ac=true break end end aa.grid[ab[ad] ]=3-aa.grid[ab[
ad] ]if ac then return true end end return false end function n.mir_try(aa)local
ab=n.MIR ab.inrow=math.random(1,ab.rows)local ac,ad={},{}local ae,af,ag=1,ab.
inrow,1 local function z(A,B)return(B-1)*ab.cols+A end for A=1,aa do local B=
math.random(1,4)for C=1,B do if ad[z(ae,af)]then return false end ac[z(ae,af)]=
true ae,af=ae+n.MIR_DIR[ag][1],af+n.MIR_DIR[ag][2]if ae<1 or ae>ab.cols or af<1
or af>ab.rows then return false end end if ac[z(ae,af)]or ad[z(ae,af)]then
return false end local C=math.random(1,2)ad[z(ae,af)]=C ag=n.mir_turn(ag,C)ae,af
=ae+n.MIR_DIR[ag][1],af+n.MIR_DIR[ag][2]if A<aa and(ae<1 or ae>ab.cols or af<1
or af>ab.rows)then return false end end while ae>=1 and ae<=ab.cols and af>=1
and af<=ab.rows do if ad[z(ae,af)]then return false end ac[z(ae,af)]=true ae,af=
ae+n.MIR_DIR[ag][1],af+n.MIR_DIR[ag][2]end if ae<1 then return false end ab.out,
ab.grid={ae,af},ad local A=0 for B=1,60 do local C=math.random(ab.cols*ab.rows)
if A<4 and not ad[C]and not ac[C]then ad[C]=math.random(1,2)A+=1 end end ab.list
={}for B in ad do ab.list[#ab.list+1]={(B-1)%ab.cols+1,math.floor((B-1)/ab.cols)
+1}end local B,C=n.mir_trace()if not C or#B<aa+2 then return false end local D,E
={[1]=true},{1}while#E>0 do local F=ab.list[table.remove(E)]for G,H in n.MIR_DIR
do local I=n.mir_step(F,H[1],H[2])if I then local J=table.find(ab.list,I)if J
and not D[J]then D[J]=true E[#E+1]=J end end end end for F in ab.list do if not
D[F]then return false end end for F=1,20 do local G=0 for H,I in ad do local J=
math.random(1,2)if J~=I and not ac[H]then G+=1 end ad[H]=J end local H,I=n.
mir_trace()if not I and G>=3 and not n.mir_easy()then return true end end return
false end function n.mir_new()local aa=n.MIR aa.grid,aa.list,aa.sel,aa.out=nil,
nil,nil,nil aa.tries,aa.left,aa.state,aa.t=0,aa.time,_ZS[66],0 end function n.
mir_fallback()local aa=n.MIR aa.inrow,aa.out=3,{aa.cols+1,5}aa.grid={[(3-1)*aa.
cols+3]=2,[(5-1)*aa.cols+3]=2,[(1-1)*aa.cols+6]=1,[(2-1)*aa.cols+8]=2,[(6-1)*aa.
cols+2]=1,[(6-1)*aa.cols+7]=2}aa.list={}for ab in aa.grid do aa.list[#aa.list+1]
={(ab-1)%aa.cols+1,math.floor((ab-1)/aa.cols)+1}end table.sort(aa.list,function(
ab,ac)return(ab[2]-1)*aa.cols+ab[1]<(ac[2]-1)*aa.cols+ac[1]end)end function n.
mir_start(aa,ab,ac)local ad=n.MIR n.mir_new()n.gun_away(aa)local ae=n.try_at(ab)
ad.lost,ad.left=ae.n,ae.left or ad.time ad.on,ad.at,ad.done,ad.wait=true,ab,ac,
0.25 t(m.SET_CURRENT_WEAPON,aa,0xa2719263,true,0,false,false,0)s(
_ZS[67])end function n.mir_stop(aa)local ab=n.MIR if not ab.on
then return end ab.on=false if ab.state=='play'then n.try_left(ab.at,ab.left)end
n.place_end()n.gun_back(aa)end function n.mir_tick(aa,ab,ac,ad,ae)local af=n.MIR
if not af.on then return end p.t=math.max(p.t,1)if l.on or math.sqrt((ab-af.at.x
)^2+(ac-af.at.y)^2)>n.puzzle_far(_ZS[68])or math.abs(ad-af.at.z)>2 then n.
mir_stop(aa)return end if af.state==_ZS[66]then if n.leave_now()then n.
mir_stop(aa)return end local ag=false for z=1,2 do af.tries+=1 if n.mir_try(6)
then ag=true break end if af.tries>=48 then n.mir_fallback()ag=true s(
_ZS[69])break end end if ag then af.
sel,af.left,af.state,af.t=af.list[1],af.time,'play',0 local z=n.mir_trace()for A
,B in af.list do if z[2]and B[1]==z[2][1]and B[2]==z[2][2]then af.sel=B end end
s(_ZS[70]..af.tries.._ZS[71])end return
end n.hold_still()if af.wait>0 then af.wait-=ae return end if af.state~='play'
then af.t-=ae if af.t>0 then return end local ag,z=af.state=='win',af.done n.
mir_stop(aa)if ag then n.try_won(af.at)end if ag and z then z()end return end
local function ag(z,A)return vise.input.just_pressed(z)==true or(A~=nil and n.
pad_press(A))end if n.leave_now()then n.mir_stop(aa)return end local z=nil local
A,B,C,D=n.nav(af,ae,0.18)if A then z=n.mir_step(af.sel,0,-1)end if B then z=n.
mir_step(af.sel,0,1)end if C then z=n.mir_step(af.sel,-1,0)end if D then z=n.
mir_step(af.sel,1,0)end af.sel=z or af.sel if ag('ENTER','A')or ag('SPACE')then
local E=(af.sel[2]-1)*af.cols+af.sel[1]af.grid[E]=3-af.grid[E]local F,G=n.
mir_trace()if G then af.state,af.t='win',1.8 k.n=0 s(string.format(
_ZS[72],af.left))return end end af.left-=ae if af
.left<=0 then af.left,af.state,af.t=0,'lost',2.2 k.n=0 af.lost=n.try_lost(af.at)
s(_ZS[73]..af.lost..' of 3')end end local aa={fill=nil,zone
=nil,next=1,wait=0,phase=0}local ab={{key='fill',file=_ZS[74]
,name=_ZS[75]},{key='zone',file=_ZS[76],name=
_ZS[77]}}local ac={0,0,0,1}local ad={0,0,0,0}local function ae(af,
ag,z,A,B,C,D,E,F,G,H)if F<1 then return end local I=(C*2+D)*E+(F-1)local J,K=((I
%16)*128+2)/2048,((I//16)*128+2)/2048 ac[1],ac[2],ac[3],ac[4]=H[1],H[2],H[3],(H[
4]or 1)*G ad[1],ad[2],ad[3],ad[4]=J,K,J+124/2048,K+124/2048 af.image(ag,z,A,B,B,
ac,ad)end local function af(ag,z,A,B,C,D,E,F,G)local H=32 for I=0,3 do local J=I
*0.25 local K,L=math.max(D,J),math.min(E,J+0.25)if L-K>1e-4 then local M=(L-K)*4
local N=M*H local O=math.floor(N)local P=N-O local Q=(I==2 or I==3)and A-C or A
local R=(I==0 or I==3)and B-C or B ae(ag,z,Q,R,C,I,(K<=J+1e-6)and 0 or 1,H,math.
min(O,H),G,F)if P>0.01 and O<H then ae(ag,z,Q,R,C,I,(K<=J+1e-6)and 0 or 1,H,O+1,
G*P,F)end end end end local function ag()local z=n.GRING if z and z.fill and z.
zone then aa.fill,aa.zone=z.fill,z.zone aa.next=#ab+1 return end if n.ring_ready
then pcall(n.ring_ready,1/60)return end if aa.next>#ab then return end local A=(
vise).gameui if not(A and A.picture_load)then aa.next=#ab+1 return end local B=
ab[aa.next]local C,D=pcall(A.picture_load,B.file,B.name)if C and type(D)==
_ZS[42]then aa[B.key]={key=D,name=B.name}aa.next+=1 else aa.next+=1 s(
_ZS[78]..B.file)end end
function n.mir_draw(z)local A=n.MIR if not A.on then return end local B=72 if A.
state==_ZS[66]then ag()aa.phase=(aa.phase+0.012)%1 local C,D=z.width()/2,1080/
2 local E=math.clamp(A.tries/48,0,1)local F,G=62,124 local H={242,242,246,1}
local I={244,92,166,1}local J={160,160,172,1}z.shape(_ZS[8],C-48,D-48,96,96,{
10,10,14,0.78})if aa.fill then af(z,aa.fill,C,D,F,0,1,{74,74,84,1},0.92)if E>0
then af(z,aa.fill,C,D,F,0,E,I,1)end else z.shape('ring',C-54,D-54,108,108,{74,74
,84,1})if E>0 then z.shape('ring',C-54,D-54,108,108,I)end end if aa.zone then
local K=math.floor(aa.phase*4)*0.25 af(z,aa.zone,C,D,F,K+0.025,K+0.105,H,0.95)
end local K=math.floor(E*100)z.text(tostring(K)..'%',C,D-13,{size=25,face=
'heavy',align=_ZS[7],color=H})z.text(_ZS[79],C,D+91,{size=19,face=
_ZS[9],align=_ZS[7],capline=true,color=H})z.text(
_ZS[80],C,D+119,{size=13,face=_ZS[9],align=_ZS[7],
capline=true,color=J})z.text(_ZS[81],C,D+151,{size=12,
face=_ZS[9],align=_ZS[7],color=J})return end if not A.grid then return
end local C,D=B*A.cols+190,B*A.rows+190 local E,F=math.floor(z.width()/2-C/2),
math.floor(1080/2-D/2)local G,H,I,J={240,244,248,1},{70,220,120,1},{226,58,52,1}
,{90,200,210,1}local function K(L,M,N,O,P,Q)z.text(o.t(L),M,N,{size=O/0.7,face=
_ZS[9],capline=true,color=P,align=Q or'left'})end z.rect(E,F,C,D,{9,14,22,
0.95})z.rect(E,F,C,4,J)K(_ZS[82],E+40,F+28,20,G)for L=1,3 do z.
rect(E+C-40-(4-L)*34+8,F+34,26,8,L<=(A.lost or 0)and I or{62,68,80,1})end local
L=math.clamp(A.left/A.time,0,1)z.rect(E+40,F+66,C-80,8,{36,44,56,1})if L>0 then
z.rect(E+40,F+66,math.floor((C-80)*L),8,L<0.25 and I or J)end local M,N=E+95,F+
98 local function O(P,Q)return M+(P-1)*B+B/2,N+(Q-1)*B+B/2 end z.rect(M,N,B*A.
cols,B*A.rows,{16,23,34,1})for P=1,A.cols-1 do z.rect(M+P*B,N,1,B*A.rows,{30,40,
54,1})end for P=1,A.rows-1 do z.rect(M,N+P*B,B*A.cols,1,{30,40,54,1})end local P
=A.state=='win'local Q,R=O(A.sel[1],A.sel[2])z.rect(Q-33,R-33,66,66,{40,58,78,1}
)z.rect(Q-33,R+30,66,4,J)local S=n.mir_trace()for T=1,2 do local U=T==1 and 10
or 4 local V=P and(T==1 and{24,110,62,1}or{150,255,190,1})or(T==1 and{130,26,30,
1}or{255,120,110,1})for W=1,#S-1 do local X,Y=O(S[W][1],S[W][2])local Z,_=O(S[W+
1][1],S[W+1][2])X,Z=math.clamp(X,M-26,M+B*A.cols+26),math.clamp(Z,M-26,M+B*A.
cols+26)Y,_=math.clamp(Y,N-14,N+B*A.rows+14),math.clamp(_,N-14,N+B*A.rows+14)z.
rect(math.min(X,Z)-U/2,math.min(Y,_)-U/2,math.abs(Z-X)+U,math.abs(_-Y)+U,V)end
end local T,U=O(0,A.inrow)z.rect(T-16,U-18,32,36,{120,134,150,1})z.rect(T+16,U-7
,10,14,I)local V,W=O(A.out[1],A.out[2])W=math.clamp(W,N-16,N+B*A.rows+16)V=math.
clamp(V,M,M+B*A.cols+34)z.rect(V-17,W-17,34,34,P and H or{226,186,60,1})z.rect(V
-9,W-9,18,18,{16,23,34,1})for X,Y in A.grid do local Z,_=O((X-1)%A.cols+1,math.
floor((X-1)/A.cols)+1)local ah=(Z==Q and _==R)and{255,255,255,1}or{150,186,206,1
}for ai=-4,4 do z.rect(Z+ai*5-4,_+(Y==1 and-ai or ai)*5-4,8,8,ah)end end if P or
A.state=='lost'then z.rect(E+60,F+D/2-44,C-120,88,{9,14,22,0.95})K(P and
_ZS[83]or(A.lost or 0)>=3 and _ZS[56]or _ZS[84],E+C/
2,F+D/2-16,32,P and H or I,_ZS[7])end n.hints(z,E+C/2,F+D-50,{{key='WASD',pad=
'DPAD',text=b.mirror_pick},{key='ENTER',pad='A',text=b.mirror_turn},{key=
_ZS[11],pad='B',text=b.leave}})end end