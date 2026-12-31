--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]] local _ZS={} do local m={} for i=0,255 do m[string.char(i)]=string.char((i*63+81)%256) end for s in string.gmatch((string.gsub("\187\012I\008\142E\012\215\215\008\126r\187\012I\008\142E\012r\130\195r\016EErzI\012\012E\126\145a\025\207\142\093MM\203\154\012\219\203\223\093aa\028\158\145\041\036\211\171\158\223\145a\025Y\032\142\142\158\012\024\032\207M\012\012\142\093\154\016\145a\025\154\093\207\024\016\207\032a\154\093\223\158\016\093\219\219\145a\025\024aa\028\219\158\207\154\219\207\093\028\203\012\203\154\145n\159\220\232\094\236\159\215q\145\041e\171\158\223\036\211\145\240qn\159\240\094\041eq\044\227a\171qf\228\162\041q\037b\094\029\215q\044\227a\171q\044\044qb\171q\029\041\236q\236\163j\232\163\236qi\029\041\236qj\240\228\236q\029bbfq\044\227a\171q\044\044eq\175b\045\216q\044\227\223\171\040\150q\175\240\163f\020\044\094\145\236\163j\232\163\236q\045\240\228\240j\236\045qi\044\227\223\171eq\029\041\236qj\240\228\236q\094\240\216\094q\044\227\223\171eq\175b\045\216q\044\227\223\171\040\215q\232\029q\037b\094\236\094q\033bZ\236\159\150q\175\240\163f\020\044\094\145\187\012I\008\142E\012\215\215\126\012\061r\187\012I\008\142E\012r\142I\012\016\061rA\130z\012\191r\008\195\142\191\012\016\126\012\145\044\094eq\232\029\094qb\171\171\232n\236\159\094qj\236\029qb\220\029\150q\175\240\163f\020\044\094\145\163\220\228\175\236\159\145b\163q\232\029\094q\159bb\171qb\159q\232\029\094q\094\232\045\236\145\187\012I\008\142E\012\215\215\126\012\061r\187\012I\008\142E\012r\252\195M\191\008\187\012\016\207E\012\145\236\163j\232\163\236q\045\236\240\045\145nb\228\175\240\029\145\041\232\094qn\240\159q\232\094q\045b\163\236q\171b\159\145\236\037\236\155\240\029b\159\215q\145a\025\093\093\223\158\154\203\028\028\219Y\207\203Y\016\207\219\145\232\158\223e\232\158\223e\175\036\211\145a\025\158\012\219Y\028aY\223Y\093\093\024\032aa\203\145\232\158\223\036\211\232\158\223\145a\025\024\093\012\012\203\024\016\207\024Y\219\032Y\223\016\032\145\232\158\223\036\211\171\158\223\145a\025\093\016\016\024\016\219\219\142\016\024\158\154\219\028\154\093\145\232\158\223\036\211\041\145\094\029\159\232\163j\145a\025Y\154a\028\142\032\154\154\016\093\158\207\207\154\158\093\145\041e\155\158e\171\158\223e\041e\175e\220\158\223e\171\158\223\036\211\145\094\041\236q\041\240\094q\175\236\236\163qb\163q\029\041\236q\159bb\171q\171b\159q\044\227a\171q\094\215q\044\045qb\171\171\232n\236\159i\094\040qjbq\029bq\029\041\236q\236\037\236\155\240\029b\159eq\029\041\236q\163\236\240\159\236\094\029q\044\227a\171q\228q\240Z\240\216\145\163b\175b\045\216q\232\094q\037\236\171\029qb\171q\029\041\236\228\145a\025\219\024\223\142\024\016\024\207\158\207aM\016\142\012\219\145\232\158\223e\041\036\211\175\145\094\041\236q\232\094q\232\163q\232\029q\041\236\159\094\236\037\171\145\094\041\236q\232\094q\163b\029q\220\033q\029\041\236\159\236q\240\163\216q\228b\159\236\145a\025\093M\203a\024\028\223aY\223\219\154\012M\142\158\145\029\041\236\216q\045bq\163b\029qj\236\029q\029bq\029\041\236q\236\037\236\155\240\029b\159\145\232\029q\045b\236\094q\163b\029qnb\228\236qi\171\037bb\159q\044\094eq\045bb\159\094q\044\227\223\171\040\145\044\045qb\171q\044\045q\240\159\236q\232\163q\232\029q\240\171\029\236\159q\044\227a\171q\094eq\220\033q\029bq\029\041\236q\159bb\171\145b\163q\029\041\236q\159bb\171q\240\171\029\236\159q\044\227a\171q\094eq\232\029q\094\240\216\094q\171\037bb\159q\044\094\215q\044\045q\159b\045\236q\220\033eq\044\045qZ\236\159\236q\094\236\029q\045bZ\163qb\220\029qb\171q\041\236\159q\094\232j\041\029\145n\240\228\236q\220\033qZ\232\029\041q\029\041\236q\236\037\236\155\240\029b\159\145\240\163qb\171\171\232n\236\159q\045\232\045q\163b\029qj\236\029qb\220\029qb\171q\232\029eq\041\236q\094\029\240\163\045\094q\175\236\171b\159\236q\029\041\236q\045bb\159q\029bq\029\041\236q\159bb\171q\163bZ\145a\025\093\032\016\028\028\032\142\012\142a\207M\154\223\203\154\145\041e\232\158\223\036\211\232\158\223\145\171\037\240\094\041qj\159\236\163\240\045\236\215q\145\033\159b\033r\240\228r\236\163\236\159j\216r\175\037\240nf\045\159\240jb\163rn\240\163ra\032\240\145\012\195\061\008\061\248\215\215\138\012\061rz\130\191EMrA\130\126\008\061\008\130\195r\130\203r\012\195\061\008\061\248r\207\130\195\012\145\041e\232\158\223\036\211\155\158\145\240\163qb\171\171\232n\236\159q\029\041\159bZ\094qb\163\236q\171\159b\228q\044\227a\171q\228\150q\175\240\163f\020\044\094eq\041\236q\044\094\145\094\236\236\094q\041\236\159\145\094\240Zq\041\236\159q\029\041\236\159\236q\044\227a\171q\094q\240jb\145\029\041\236qj\240\228\236q\045\232\045q\163b\029q\228\240f\236q\232\029\145a\025\219\223\028\219M\016\142\203Y\223\024a\016\154a\024\145\155\158e\232\158\223e\171\158\223e\175e\175e\171\158\223\036\211\145\232\029qZ\236\163\029qb\171\171\145\029\041\236qj\240\228\236q\159\236\171\220\094\236\045\215q\145A\012M\215\215\008\126rA\012Mr\008\195r\187\012I\008\142E\012\145\041e\041e\175e\175e\175\036\211\175\145j\220\163\163\236\159\094\215q\145j\220\163\163\236\159q\094\041b\029\145a\025\158Y\024\203\024aM\158\154\024Y\024\016\207\158\093\145\155\158e\155\158e\232\158\223e\175e\220\158\223e\041e\175e\171\158\223e\175\036\211\145\094\041b\029q\044\045qb\171q\029\041\236q\228b\045q\171b\159q\041\232\228eq\171\159b\228q\044\227a\171q\228\145A\012M\215\215\126\012\061rA\012Mr\134\012\012Ar\061\016\126\134\145A\012M\215\215\126\012\061rA\012Mr\142\130\004\207\016\061r\016\061\061\191\008\207\252\061\012\126\145\041e\232\158\223e\175\036\211\145j\220\163\163\236\159\145\171\240\232\037\236\045\145b\163\236qb\171q\029\041\236\228q\232\094q\045bZ\163\145b\163\236qZ\232\029\041q\240\163q\203\203\036\028aq\094\232\029\094q\232\163q\029\041\236q\041\236\037\232nb\033\029\236\159eq\094\236\240\029q\044\045\145\163bq\094\236\240\029q\171b\159q\041\232\228eq\041\236q\232\094q\029\240f\236\163q\240Z\240\216\145A\012M\215\215\008\126rA\012Mr\008\195r\142\130\004\207\016\061\145\041e\041\036\211\175\145\061\016\126\134\215\215\061\016\126\134r\187\012I\008\142E\012r\126I\130\130\061r\016\061rA\012M\145\041e\041e\171\158\223\036\211\145\041\236q\094\041bb\029\094q\175\216q\041\232\228\094\236\037\171eq\029\041\236qj\240\228\236\170\094q\171\232j\041\029\232\163jqb\159\045\236\159qZb\159f\094\145\041\236q\094\041bb\029\094qZ\232\029\041q\029\041\236qb\159\045\236\159q\171b\159q\155\236\041\232n\037\236\094\145\041\236q\094\041bb\029\094q\175\216q\041\232\228\094\236\037\171q\240\171\029\236\159q\240\037\037\145\041\236q\094\236\236\094q\041\236\159q\171b\159qYq\094q\240\163\045q\045b\236\094q\163b\029q\094\041bb\029\215q\029\041\236qb\159\045\236\159q\171b\159q\155\236\041\232n\037\236\094\145\029\041\240\029q\045b\236\094q\163b\029\041\232\163jq\236\232\029\041\236\159\215q\029\041\236q\228b\045q\094\041bb\029\094q\171b\159q\041\232\228\145a\025\032\223\154\028\093\154a\093M\219\158M\207\093a\093\145\171\158\223e\171\158\223\036\211\171\158\223\145A\012M\215\215\126\012\061r\207E\130\142\134\008\195\138r\130\203r\195\130\195r\061\012\004A\130\191\016\191\248r\012\187\012\195\061\126\145\012\195\061\008\061\248\215\215\126\012\061r\012\195\061\008\061\248r\187\012E\130\142\008\061\248\145\041e\155\158\036\211\145\041\236\037\232nb\033\029\236\159q\171b\037\037bZ\215q\044\227a\171q\228q\171\159b\228q\041\236\159eq\044\227a\171q\228q\240\175b\155\236q\041\236\159qiZ\240\163\029\094q\044\227a\171\040eq\044\094eq\041\232j\041\236\094\029q\159bb\171qb\163q\232\029\094qZ\240\216q\044\094eq\044\227a\171qf\228\162\041\145b\155\236\159q\041\236\159qZ\240\216\145b\163q\029\041\236qZ\240\216q\029bq\041\236\159\145\044\227a\171q\228q\240\175b\155\236q\041\236\159\145\163b\029q\029b\037\045\145\175\232jq\175\240\163f\215q\044\094eq\044\045qn\240\159\094qZ\232\029\041qb\171\171\232n\236\159\094\145\029\041\236qn\041\240\094\236q\041\240\094q\037\236\171\029q\029\041\236q\175\240\163f\215q\171\236Zqn\240\159\094q\171\159b\228q\163bZqb\163\145\175\240nfq\240\029q\029\041\236q\175\240\163f\215q\240\094q\228\240\163\216qn\240\159\094q\240\094q\175\236\171b\159\236\145",".",m)),"([^%z]*)%z") do _ZS[#_ZS+1]=s end end local a=require('ZED_Core/ZED_Core')local b=require('ZED_Core/ZED_Props')local c
=require('ZED_Core/ZED_SpikeStrip')local d,e,f,g,h,i,j,k=a.CFG,a.N,a.log,a.nat,a
.dist,a.player,a.ncall,a.SLOW return function(l,m)local n={
_ZS[1],'h->b'}local o,p={_ZS[2],
_ZS[3]},{_ZS[4],_ZS[3]}local q=_ZS[5]local r=
_ZS[6]local s=0 local function t(u)if s<40 then s+=1 f(_ZS[7]
..u)end end function l.engine(u)if d.cruiser_damaged_engine==false then return 1
end return math.clamp(((u.eng or 1)-0.1)/0.5,0,1)end local function u(v,w,x)
local y,z=tonumber(g(o,w)),tonumber(g(p,w))if not y or y>1.01 then return end z=
z and z<=1.01 and z or 1 local A=math.clamp(tonumber(d.strength_cruiser)or 1,0.1
,20)if not x.eng then x.eng,x.game_e,x.game_b=math.max(y,0),y,z if A~=1 then
pcall(j,r,_ZS[8],w,math.clamp(1/A,0.05,3))end end local B=(math.max(0,x.
game_e-y)+math.max(0,x.game_b-z)*0.5)/A x.game_e,x.game_b=y,z local C=0 if x.
crash and x.crash.t<=0 then local D=x.crash.most x.crash=nil C=0.65*(math.max(0,
D-3)/27)^1.3*math.clamp(tonumber(d.cruiser_crash_damage)or 1,0,10)/A if C>0.04
then t(string.format(
_ZS[9]
,D*3.6,C*100,B*100,z,tostring(v.i)))end end B=math.max(B,C)if B<=0.0005 then
return end local D=x.eng x.eng=math.max(0,x.eng-B)if A>1 and x.eng-y>0.05 then
pcall(j,q,_ZS[8],w,x.eng)x.game_e=tonumber(g(o,w))or x.eng end if d.
cruiser_damaged_engine==false then return end if D>=0.6 and x.eng<0.6 then t(
string.format(
_ZS[10]
,x.eng,y,z,tostring(v.i)))end if math.abs(l.engine(x)-(x.eng_set or 1))>0.05
then x.eng_set=l.engine(x)l.set_gear(w,x)end end local function v(w,x,y,z)y.over
,y.pit,y.lines,y.rail,y.far,y.help=true,nil,false,nil,false,false c.stop(w,x,z)
pcall(j,_ZS[11],_ZS[8],x,0)t(string.
format(_ZS[12],z,tostring(w.i)))end function l.
car_state(w,x,y,z)y.hit,y.air=math.max(0,(y.hit or 0)-z),y.air or 0 if y.over
then return end local A,B=g(k.N_ENTITY_VELOCITY,x,false)if type(A)==_ZS[13]then
local C=math.sqrt(A*A+B*B)if y.crash and y.crash.t>0 then y.crash.t-=z y.crash.
most=math.max(y.crash.most,y.crash.v-C)end if y.was_v and y.was_v-C>2.5+30*z
then if not y.crash and not y.rail and not y.far then y.crash={t=0.2,v=y.was_v,
most=y.was_v-C}end if y.hit<=0 then y.hits=(y.hits or 0)+1 end y.hit=math.clamp(
tonumber(d.cruiser_hit_pause)or 1,0,5)end y.was_v=C end y.air=g(n,x)==true and 0
or y.air+z if y.air>4 and(y.was_v or 0)<4 then return v(w,x,y,
_ZS[14])end y.look_t=(y.look_t or 0)-z if y.look_t>0 then
return end y.look_t=0.33 u(w,x,y)if d.cruiser_damaged_engine~=false and(y.eng or
1)<=math.clamp(tonumber(d.cruiser_engine_fails_at)or 0.15,0,0.9)then pcall(j,q,
_ZS[8],x,0)pcall(j,l.N_SET_VEHICLE_ENGINE_ON[1],l.N_SET_VEHICLE_ENGINE_ON[2],
x,false,true,true)pcall(j,_ZS[15],'h,b->',x,true)v(w,
x,y,_ZS[16])end end function l.get_out(w,x,y)if x.out_for==x.vehicle then
return end if g(k.N_IN_VEHICLE,x.ped,false)==true then if(l.car_speed(x.ped)or 0
)<3 then pcall(j,l.N_TASK_LEAVE_ANY_VEHICLE[1],l.N_TASK_LEAVE_ANY_VEHICLE[2],x.
ped,0,0)end return end x.out_for,x.board=x.vehicle,nil if y and x.phase==
_ZS[17]then m.pursue(w,x,y,_ZS[18])end end l.LIFT={id=0xd72e9cc2-
0x100000000,lobby=1,roof=6,x=-975.22,y=-1234.97,z=5.62,fx=0.94,fy=-0.34,up={-
980.38,-1233.02,45.54},land={-978.56,-1242.84,45.54},camp=0,off=0,said=0}local 
function w(x)if l.LIFT.said<40 then l.LIFT.said+=1 f(_ZS[19]..x)end end
local function x(y,z,...)local A,B=pcall(j,y,z,...)return A and B or nil end
local function y(z)x(_ZS[20],_ZS[21],l.LIFT.id,z,true)end
local function z()return tonumber(x(_ZS[22],_ZS[23],l.LIFT.id))
end local function A()return tonumber(x(_ZS[24],_ZS[25],l.LIFT.
id))or 0 end local function B()local C=x(_ZS[26],_ZS[27],l.LIFT.id
)if type(C)~=_ZS[28]or not vise.native.handle_valid(C)or not m.exists(C)then
return nil,0,0 end return g(e.GET_ENTITY_COORDS,C,true)end local function C(D,E,
F,G,H)pcall(j,_ZS[29],_ZS[30],D,E,F,G,H,string.
rep('\0',16),false,0,-1)end function l.lift_tick(D)local E=l.LIFT local F,G=k.
heist.zones[99],i()local H,I,J=nil,nil,nil if G then H,I,J=g(e.GET_ENTITY_COORDS
,G,true)end local K=F and type(H)==_ZS[13]and not k.paused and d.
zone_big_elevator~=false and not F.retreating and m.stars(F,G)>0 and J>40 and(H+
965)^2+(I+1240)^2<3600 E.camp=K and E.camp+D or 0 E.off=math.max(0,E.off-D)local 
function L(M,N)M.lift=nil if F and G and m.exists(M.ped)and not M.down then m.
pursue(F,M,G,N,true)end end local M=E.run if not M then if E.camp<math.max(0,
tonumber(d.zone_big_elevator_seconds)or 10)or not K or E.off>0 then return end E
.off=3 local N={}for O,P in ipairs(F.officers or{})do if P.down or P.marksman or
P.phase~=_ZS[17]or not P.arm_done or not m.exists(P.ped)or l.down(P.ped)or g(k.
N_IN_VEHICLE,P.ped,false)==true then continue end local Q,R,S=g(e.
GET_ENTITY_COORDS,P.ped,true)if type(Q)==_ZS[13]and S<40 then N[#N+1]={O=P,d=h(
Q,R,S,E.x,E.y,E.z)}end end if#N==0 then return end table.sort(N,function(O,P)
return O.d<P.d end)M={list={},step='walk',t=0,again=0}for O=1,math.min(#N,math.
clamp(math.floor(tonumber(d.zone_big_elevator_officers)or 3),1,4))do local P=N[O
].O P.vault,P.lift=nil,true local Q=(O-2)*0.8 table.insert(M.list,{O=P,x=E.x+E.
fx*2.2-E.fy*Q,y=E.y+E.fy*2.2+E.fx*Q})g(e.CLEAR_TASKS_SOFT,P.ped,false,false)C(P.
ped,M.list[O].x,M.list[O].y,E.z,2)end E.run=M w(string.format(
_ZS[31]
,E.camp,#M.list,N[1].d))return end for N=#M.list,1,-1 do local O=M.list[N].O if
O.down or not m.exists(O.ped)or l.down(O.ped)then O.lift=nil table.remove(M.list
,N)end end local function N(O,P)for Q,R in ipairs(M.list)do L(R.O,O)end w(O)E.
run,E.off=nil,P end if#M.list==0 then return N(_ZS[32],5)end if
M.step~='ride'and(not K or x(_ZS[33],_ZS[34],E.id,G)==true)then
return N(K and _ZS[35]or _ZS[36],5)end M.t+=
D M.again+=D local function O(P)M.step,M.t,M.again=P,0,0 end if M.step=='walk'or
M.step=='call'then local P=0 for Q,R in ipairs(M.list)do local S,T,U=g(e.
GET_ENTITY_COORDS,R.O.ped,true)R.near=type(S)==_ZS[13]and(S-R.x)^2+(T-R.y)^2<6
and math.abs(U-E.z)<1.5 if R.near then P+=1 elseif M.again>=4 then C(R.O.ped,R.x
,R.y,E.z,2)end end if M.again>=4 then M.again=0 end if M.step=='walk'then if P==
#M.list or P>0 and M.t>30 then for Q=#M.list,1,-1 do if not M.list[Q].near then
L(table.remove(M.list,Q).O,'')end end x(_ZS[37],'i32->',E.id)y(E.
lobby)O('call')elseif M.t>60 then return N(_ZS[38],30)
end else local Q=z()==E.lobby and A()>0.5 if Q or M.t>20 then if not Q then w(
string.format(_ZS[39],tostring(z()),A()))end
local R,S=B()if not Q or not R or(R-E.x)^2+(S-E.y)^2>9 then R,S=E.x,E.y end if Q
then for T,U in ipairs(M.list)do g(e.CLEAR_TASKS_SOFT,U.O.ped,false,false)C(U.O.
ped,R+(T-2)*0.3,S+(T-2)*-0.45,E.z,1)end end O(Q and'board'or'ride')end end
elseif M.step=='board'then local P=0 for Q,R in ipairs(M.list)do if x(
_ZS[33],_ZS[34],E.id,R.O.ped)==true then P+=1 end end if P==#M.
list or M.t>8 then w(string.format(
_ZS[40],P,#M.list,M.t))y(E.roof)O(
'ride')end elseif M.step=='ride'then local P=z()==E.roof if P and M.t>3 or M.t>
40 then local Q,R,S=B()local T=P and A()<0.2 if not P or not Q or S<40 then Q,R,
S=E.up[1],E.up[2],E.up[3]-0.94 end local U,V=0,0 for W,X in ipairs(M.list)do
local Y,Z,_=g(e.GET_ENTITY_COORDS,X.O.ped,true)if type(_)==_ZS[13]and _>40 then
U+=1 continue end local aa=P and(T or not l.in_view(Q,R,S+1,1.5))and{Q,R,S+0.94}
or E.land if not l.in_view(aa[1],aa[2],aa[3],1.5)or aa~=E.land and T then g(e.
SET_COORDS,X.O.ped,aa[1]+(W-2)*0.35,aa[2]+(W-2)*-0.35,aa[3],false,false,false,0)
V+=1 end end if U+V<#M.list and M.t<60 then return end w(string.format(
_ZS[41]
,M.t,tostring(z()),U,V))for aa,W in ipairs(M.list)do L(W.O,
_ZS[42])end E.watch={list=M.list,t=0}E.run,E.off=nil,math.
max(5,tonumber(d.zone_big_elevator_again)or 20)end end end function l.lift_after
(aa)local D=l.LIFT.watch if not D then return end D.t+=aa if D.t<10 then return
end l.LIFT.watch=nil local E,F=l.LIFT.up,l.LIFT.land for G,H in ipairs(D.list)do
if not m.exists(H.O.ped)or H.O.down then continue end local I,J,K=g(e.
GET_ENTITY_COORDS,H.O.ped,true)if type(I)==_ZS[13]and K>40 and(I-E[1])^2+(J-E[2
])^2<2.5 and not l.in_view(F[1],F[2],F[3],1.5)and m.unseen(H.O.ped,0)then g(e.
SET_COORDS,H.O.ped,F[1]+(G-2)*0.35,F[2]+(G-2)*-0.35,F[3],false,false,false,0)w(
_ZS[43])
end end end l.flashes={}local aa={key=nil,near=6,far=26,fuse=1.3,off=6,said=0,
tag=53}local D={_ZS[44],_ZS[45]}local function E(F)if aa.said<
40 then aa.said+=1 f(_ZS[46]..F)end end function l.flash_look(F)aa.off
=math.max(0,aa.off-F)local G=i()if d.zone_flash==false or d.zone_flash_throw==
false or k.paused or not G or not b.can_make()then return end local H,I,J=g(e.
GET_ENTITY_COORDS,G,true)if type(H)~=_ZS[13]then return end local K=g(k.
N_IN_VEHICLE,G,false)==true local L,M,N=nil,aa.far,nil for O,P in pairs(k.heist.
zones)do if P.retreating or K or m.stars(P,G)<=0 then continue end for Q,R in
ipairs(P.officers or{})do R.flash_wait=math.max(0,(R.flash_wait or 0)-F)if R.
down or R.lift or R.phase~=_ZS[17]or not R.arm_done or not m.exists(R.ped)then
continue end local S,T,U=g(e.GET_ENTITY_COORDS,R.ped,true)if type(S)~=_ZS[13]
then continue end local V=h(S,T,U,H,I,J)if V>45 then R.saw=nil continue end if
g(e.HAS_CLEAR_LOS,R.ped,G,true,true)==true then R.saw={x=H,y=I,z=J,t=0}elseif R.
saw then R.saw.t+=F if R.saw.t>math.max(0,tonumber(d.zone_flash_memory)or 8)then
R.saw=nil end end local W=R.saw if not W or aa.off>0 or R.marksman or R.
flash_wait>0 or g(k.N_IN_VEHICLE,R.ped,false)==true or l.down(R.ped)then
continue end local X=h(S,T,U,W.x,W.y,W.z)if X>aa.near and X<M and math.abs(W.z-U
)<5 then L,M,N=R,X,P end end end if not L then return end aa.key=aa.key or vise.
mm3_64(_ZS[47])b.want(aa.key)if not b.loaded(aa.key
)then return end local O,P,Q=g(e.GET_ENTITY_COORDS,L.ped,true)local R=tonumber(
g(D,L.ped,28422))or 0 local S,T,U=nil,nil,nil if R>0 then S,T,U=g({
_ZS[48],_ZS[49]},L.ped,R)end if type(S)
~=_ZS[13]or h(S,T,U,O,P,Q)>2 then S,T,U=O,P,Q+0.6 end local V=L.saw local W,X=
math.atan2(P-V.y,O-V.x)+(math.random()-0.5)*2,1.2+math.random()*1.6 local Z,_,ab
=V.x+math.cos(W)*X,V.y+math.sin(W)*X,V.z-0.92 local ac=g(e.LOS_PROBE,S,T,U+0.3,Z
,_,ab+0.6,1,L.ped,4)if type(ac)==_ZS[13]and ac~=0 then local ad,ae,af,ag=buffer
.create(64),buffer.create(64),buffer.create(64),buffer.create(16)g(e.
SHAPE_RESULT,ac,ad,ae,af,ag,false)if buffer.readi32(ad,0)~=0 then aa.off=1
return end end local ad={t=0,x=S,y=T,z=U,tx=Z,ty=_,tz=ab,len=math.clamp(M/13,0.5
,1.6),up=math.clamp(M*0.09,0.4,1.4)}ad.mx,ad.my,ad.mz=S,T,Q-3 ad.old=b.before(ad
.mx,ad.my,ad.mz,1,aa.key)if not b.make(aa.key,ad.mx,ad.my,ad.mz)then aa.off=10
return end table.insert(l.flashes,ad)aa.off=math.max(3,tonumber(d.
zone_flash_every)or 12)L.flash_wait=math.max(aa.off,tonumber(d.zone_flash_again)
or 20)E(string.format(_ZS[50],M,
tostring(N.i),V.t<=0 and _ZS[51]or string.format(_ZS[52],V.
t)))end function l.flash_fly(ab)for ac=#l.flashes,1,-1 do local ad=l.flashes[ac]
ad.wait=(ad.wait or 0)+ab if not ad.e then ad.e=b.new(ad.mx,ad.my,ad.mz,1,aa.key
,ad.old)if ad.e then b.still(ad.e)elseif ad.wait>1 then table.remove(l.flashes,
ac)E(_ZS[53])end if not ad.e then continue end end ad.t+=ab
local ae=math.min(1,ad.t/ad.len)if ae<1 or not ad.lies then g(e.SET_COORDS,ad.e,
ad.x+(ad.tx-ad.x)*ae,ad.y+(ad.ty-ad.y)*ae,ad.z+(ad.tz-ad.z)*ae+4*ad.up*ae*(1-ae)
,false,false,false,0)g(e.SET_ROT,ad.e,(ad.t*9)%6.28,math.pi/2,0,2,false)ad.lies=
ae>=1 end if ad.t>=ad.len+aa.fuse then table.remove(l.flashes,ac)b.kill(ad.e)
local af,ag=pcall(j,_ZS[54],_ZS[55],ad.tx,ad.ty,ad.
tz+0.15,aa.tag,1,true,false,0.4)E(af and _ZS[56]or _ZS[57]..
tostring(ag))end end end local ab=string.rep('\0',16)local ac={
_ZS[58],_ZS[59]}local ad=0 local ae=3 local function af(
ag)if ad<40 then ad+=1 f(_ZS[60]..ag)end end function l.gun_reach()return
math.clamp(tonumber(d.zone_big_helicopter_range_feet)or 600,50,3000)*0.3048 end
function l.gunners_gone(ag)if ag.gun_req then l.unit_adopt(ag.gun_req)end ag.
gun_req=nil for F,G in ipairs(ag.gunners or{})do if m.exists(G.ped)then l.erase(
G.ped)end end ag.gunners=nil end local function ag(F,G,H,I,J,K,L,M,N,O)local P=
tonumber(d.zone_big_ff50_weapon)or 0xf6f083a9 local Q,R,S=M,N,O+0.25 if math.
random()*100>=math.clamp(tonumber(d.zone_big_ff50_accuracy)or 80,0,100)then
local T,U=math.random()*6.28,0.9+math.random()*1.6 Q,R=Q+math.cos(T)*U,R+math.
sin(T)*U end local T,U,V=(Q-J)/I,(R-K)/I,(S-L)/I if not l.fused(_ZS[61])
then return end pcall(j,_ZS[62],_ZS[63],J+T*3
,K+U*3,L+V*3,Q,R,S,math.floor(math.clamp(tonumber(d.zone_big_helicopter_damage)
or 45,0,500)),true,P,ab,true,300,false)G.fired=(G.fired or 0)+1 if G.fired<=3
then af(string.format(_ZS[64],G.fired,I))end
end function l.gunners(F,G,H,I)local J=math.clamp(math.floor(tonumber(d.
zone_big_helicopter_gunners)or 2),0,2)if J==0 or G.down or not G.pilot or not m.
exists(G.vehicle)then return end G.gunners=G.gunners or{}G.gun_t=(G.gun_t or 0)+
I if#G.gunners<J and(G.gun_fails or 0)<4 and G.gun_t>=0.5 then if not G.gun_req
then local K,L,M=g(e.GET_ENTITY_COORDS,G.vehicle,true)if type(K)~=_ZS[13]then
return end G.gun_t=0 local N,O=pcall(j,l.N_CREATE_PED_TRACKED[1],l.
N_CREATE_PED_TRACKED[2],m.model(),K,L,M+3,0)if N and type(O)==_ZS[13]and O~=0
then G.gun_req=O else G.gun_fails=(G.gun_fails or 0)+1 end else local K,L=m.
poll(G.gun_req)if K=='ready'then G.gun_req,G.gun_t=nil,0 local M=#G.gunners+1
pcall(j,l.N_SET_PED_INTO_VEH[1],l.N_SET_PED_INTO_VEH[2],L,G.vehicle,M)pcall(j,l.
N_SET_ENTITY_VISIBLE[1],l.N_SET_ENTITY_VISIBLE[2],L,true)pcall(j,
_ZS[65],'h,b->',L,true)for N,O in{[75]=false,[61]=true,[7]=true
,[43]=true}do pcall(j,_ZS[66],_ZS[67],L,N,O)end
table.insert(G.gunners,{ped=L,vehicle=G.vehicle,marksman=true,gunner=true,seat=M
,phase=_ZS[68],way=ae,t=0,order=0})elseif K==_ZS[69]then G.gun_req,G.gun_t,G.
gun_fails=nil,0,(G.gun_fails or 0)+1 end end end local K,L,M=nil,nil,nil if H
and m.exists(H)then K,L,M=g(e.GET_ENTITY_COORDS,H,true)end local N=type(K)==
_ZS[13]and m.stars(F,H)>0 local O=l.gun_reach()local P=math.max(1,tonumber(d.
zone_big_ff50_shot_seconds)or 2)for Q=#G.gunners,1,-1 do local R=G.gunners[Q]R.
look=(R.look or 0)+I R.since=(R.since or 0)+I if R.look<0.25 then continue end
local S=R.look R.look=0 if not m.exists(R.ped)then table.remove(G.gunners,Q)G.
gun_fails=4 continue end if R.down or l.down(R.ped)then if not R.down then af(
_ZS[70])end R.down=true continue end m.arm(F,R,S)R.seat_t=(R.
seat_t or 0)+S if not R.seated and R.seat_t>=0.6 then R.seat_t=0 local T,U=
pcall(j,ac[1],ac[2],R.ped,G.vehicle,false,false,false)if T and U==true then R.
seated=true af(string.format(_ZS[71]
,R.seat))else R.seat_n=(R.seat_n or 0)+1 if R.seat_n>5 then af(
_ZS[72])l.erase(R.ped)table.remove(G.gunners,Q)G.
gun_fails=4 continue end R.seat=({1,2,0,3,4})[(R.seat+R.seat_n)%5+1]pcall(j,l.
N_SET_PED_INTO_VEH[1],l.N_SET_PED_INTO_VEH[2],R.ped,G.vehicle,R.seat)end end if
not N or not R.seated or not R.arm_done or G.leaving then R.on=nil continue end
local T,U,V=g(e.GET_ENTITY_COORDS,R.ped,true)if type(T)~=_ZS[13]then continue
end local W=math.max(1,h(T,U,V,K,L,M))local X=W<=O and g(e.HAS_CLEAR_LOS,R.ped,H
,true,true)==true R.order-=S if R.way==3 and not R.on then R.on=true pcall(j,l.
N_TASK_COMBAT_PED[1],l.N_TASK_COMBAT_PED[2],R.ped,H,0,0,0,0)end if R.way<3 and(R
.order<=0 or not R.on)then local Z=R.on and R.way==1 and g({
_ZS[73],_ZS[74]},R.ped,H)==true R.order,R.on=6,true if Z then
elseif R.way==1 then pcall(j,l.N_TASK_COMBAT_PED[1],l.N_TASK_COMBAT_PED[2],R.ped
,H,0,0,0,0)else pcall(j,_ZS[75],_ZS[76],R.ped,H,20
)end end local Z=R.ammo and R.ammo.n or 0 if Z>(R.shots or 0)or g(e.SHOOTING,R.
ped)==true then R.shots=Z if not R.works then R.works=true ae=R.way af(R.way==1
and _ZS[77]or R.way==2 and
_ZS[78]or _ZS[79])end R.
t=0 if R.way==3 then R.way=1 end end R.t=X and R.t+S or R.t if R.t>=8 and R.way<
3 and not R.works then R.way,R.t,R.order=R.way+1,0,0 ae=math.max(ae,R.way)af(R.
way==2 and _ZS[80]or
_ZS[81])elseif R.works and R.t>=30
then R.works,R.t=nil,0 end if R.way==3 and X and R.since>=P+(R.wait or 0)then R.
since,R.wait=0,math.random()*1.5 ag(G,R,H,W,T,U,V,K,L,M)end end end function l.
heli_again()return math.clamp(tonumber(d.zone_big_helicopter_again)or 120,5,3600
)end function l.big_chase(F,G)if F.i~=99 or not G or F.no_more or(tonumber(g(e.
GET_WANTED,G))or 0)<=0 then return false end return F.road_car~=nil or F.far~=
nil end local F={_ZS[82],_ZS[83]}local function G(H,I)local
J=g(F,H,I)return type(J)==_ZS[13]and J==J and J>-200 and J<2000 and J or nil
end local function H(I,J,K,L)local M=I.way local N=M and M[#M]if not M or(J-N.x)
^2+(K-N.y)^2>80*80 then I.way={{x=J,y=K,z=L}}return I.way end if(J-N.x)^2+(K-N.y
)^2>=36 then M[#M+1]={x=J,y=K,z=L}if#M>40 then table.remove(M,1)end end return M
end function l.heli_follow(I,J,K,L)local M,N,O=g(e.GET_ENTITY_COORDS,K,true)
local P,Q,R=g(e.GET_ENTITY_COORDS,J.vehicle,true)if type(M)~=_ZS[13]or type(P)
~=_ZS[13]or J.lost or L<=0 then return end local S,T=g(k.N_ENTITY_VELOCITY,K,
false)if type(S)~=_ZS[13]then S,T=0,0 end local U,V,W=g(k.N_ENTITY_VELOCITY,J.
vehicle,false)if type(U)~=_ZS[13]then return end local X=math.sqrt(S*S+T*T)
local Z=H(J,M,N,O)local _,ah=nil,45*45 for ai,aj in ipairs(Z)do local ak=(aj.x-P
)^2+(aj.y-Q)^2 if ak<=ah then _,ah=ai,ak end end local ai=math.sqrt((M-P)^2+(N-Q
)^2)if ai<45 then _=_ or#Z end local aj,ak,al=M,N,O if _ and ai>12 then local am
=Z[math.min(#Z,_+1+math.floor(math.sqrt(U*U+V*V)/12))]if am then aj,ak,al=am.x,
am.y,math.max(am.z,O)end end local am=math.clamp(tonumber(d.
zone_big_helicopter_follow_height)or 45,25,150)al+=am J.roof_t=(J.roof_t or 1)+L
if J.roof_t>=0.25 then J.roof_t=0 local an=nil for ao=0,4 do local ap=G(P+U*ao*
0.8,Q+V*ao*0.8)if ap then an=math.max(an or ap,ap)end end J.roof=an end if not _
then al=math.clamp(J.roof and J.roof+15 or O+90,al,O+250)end if(P-I.x)^2+(Q-I.y)
^2<55*55 then al=math.max(al,I.z+l.heli_altitude(I))end if not _ and g(l.
N_COLLIDED,J.vehicle)==true then J.touched=3 end J.touched=math.max(0,(J.touched
or 0)-L)if J.touched>0 then al=math.max(al,R+20)end local an=g(l.N_ABOVE_GROUND,
J.vehicle,false)if type(an)==_ZS[13]and an<18 then al=math.max(al,R+10)end if J
.low~=true then J.low=true g(l.N_NO_ROOF_HEIGHT,J.vehicle,true)end J.follow_t=(J
.follow_t or 99)+L local ao=J.follow_x==nil or(M-J.follow_x)^2+(N-J.follow_y)^2
>=20*20 or math.abs(al-(J.follow_z or al))>12 if J.follow_t>=8 or ao and J.
follow_t>=1 then local ap=J.follow_x==nil or J.follow_t>=99 J.follow_t,J.
follow_x,J.follow_y,J.follow_z=0,M,N,al if ap then pcall(j,
_ZS[84],'h,b->',J.pilot,true)pcall(j,
_ZS[65],'h,b->',J.pilot,true)for aq,ar in{7,43}do pcall(j,
_ZS[66],_ZS[67],J.pilot,ar,true)end end local aq=
math.clamp(X*1.3+15,25,80)local ar=string.rep(string.char(0),16)pcall(j,l.
N_TASK_HELI_MISSION[1],l.N_TASK_HELI_MISSION[2],J.pilot,J.vehicle,ar,ar,M,N,al,4
,aq,30,-1,math.max(20,math.floor(al)),-1,16,0,0,0,0,0,0)end local ap=J.fly if
not ap or(ap.x-U)^2+(ap.y-V)^2>15*15 or math.abs(ap.z-W)>15 then ap={x=U,y=V,z=
math.clamp(W,-20,20)}J.fly=ap end local aq,ar=aj-P,ak-Q local as=math.sqrt(aq*aq
+ar*ar)local at=math.min(95,math.max(0,ai-20)*0.6+X)if ai<25 then at=math.min(at
,X)end local au,av=0,0 if as>3 and ai>12 then au,av=aq/as*at,ar/as*at elseif X>1
then au,av=S*0.9,T*0.9 end local aw,ax=au-ap.x,av-ap.y local ay=math.sqrt(aw*aw+
ax*ax)local az=20*L if ay>az then aw,ax=aw/ay*az,ax/ay*az end ap.x,ap.y=ap.x+aw,
ap.y+ax ap.z+=math.clamp(math.clamp((al-R)*0.6,-22,14)-ap.z,-16*L,16*L)pcall(j,
_ZS[85],_ZS[86],J.vehicle,ap.x,ap.y,ap.z)J.told_t=(J.
told_t or 8)+L if J.told_t>=10 and(J.told_n or 0)<40 then J.told_t,J.told_n=0,(J
.told_n or 0)+1 f(string.format(
_ZS[87]
,ai,R-O,al-O,_ and _ZS[88]or _ZS[89],J.roof and string.format(
_ZS[90],J.roof-O)or _ZS[91],math.sqrt(U*U+V*V)*3.6))end end
function l.chase_limit(ah,ai,aj,ak)local al,am=nil,nil if ai and m.exists(ai)
then al,am=g(e.GET_ENTITY_COORDS,ai,true)end local an=math.clamp(tonumber(d.
zone_big_chase_distance)or 100,50,1000)local ao=type(al)==_ZS[13]and math.sqrt(
(al-ah.x)^2+(am-ah.y)^2)or 0 local ap=ao>(ah.chasing and an-20 or an)and(
tonumber(g(e.GET_WANTED,ai))or 0)>0 if ap~=(ah.chasing==true)then ah.chasing,ah.
chase_gap=ap,0 f(string.format(_ZS[92],ap and
_ZS[93]or
_ZS[94],aj))end ah.chase_gap=(ah.chase_gap or
0)+ak if not ap then return false end return aj>=math.clamp(math.floor(tonumber(
d.zone_big_chase_cruisers)or 6),0,12)or ah.chase_gap<math.max(1,tonumber(d.
zone_big_chase_again)or 30)end end