--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]] local _ZS={} do local m={} for i=0,255 do m[string.char(i)]=string.char((i*117+236)%256) end for s in string.gmatch((string.gsub("\244\174\023\244G\001\093G\128\152G\139h\233\058\047u\174G\180\145\001D\213\154\200I\200\025VV\143\213\200G\213\154\200I\200\025G\178w\014\095a\014\248G\130\213\027\200w\014D\130\213lI\027\224\213VVI\235G\130\213lI\027\224\213Gw\154Ga\224\224G\095l\213\213\224\235D\180\220\180\040a\145\145\156\180\005n\156Ky\178n\027\027D\180\220\180\005nnyyK\248\005\191\145ynn\145\040D\012\064\233Kn\064\222\029\202\222D\180\220\191\213\062\213\178\180\248\145\213\191\213\156\156\027\156\248D\012\064\233Kn\064\222\064RKn\029\202D\180\220\005\178\191\180y\027\145\226\178n\027\040a\040\005\145D\012\064\222\029\202RKnD\180\220y\027\213\226\145y\005\040\248\005\248\226K\005\226\005D\034K\064\222ER\064\222ER\029\202\222D\180\220\145\145\248\178\180\005\005\027a\191\005\191a\178\145\005D\012\064\222\064\222\029\202\222D\180\220n\191n\040\156\191\213\180y\213\027K\213anaD\130\213lI\027\224\213VV\143\213\200GT\213\248GI\154G\130\213lI\027\224\213G\235\213a\200D\012\064\233Kn\029\202\012D\130I\235\213VVGTww\224G\178I\154\248G\154\213a\014\213\235\200D\233Kn\064RKn\064RKn\064RKn\064RKn\064\012\029\202\012D\139\244\233\163u\139V\228D\139h\174\233\058\047D\058\023h\228\244\023\139\139\233\222\128u\228\255\233h\012\228h\012\233\139\228\130I\235\213Dh\012u\228\047\001\093u\228\152\023u\139\228\058\023h\228\128\023\001\152\228D\064\228\058\023\228\139\244\233\163u\228\139h\174\233\244\139D\180\220n\178a\062\005\156\145\156nK\040\191nnnaDE\226\040\064\222ER\064\222ER\029\202D5\139\228\012\001\139\228\058\023\228E\139\001\222\128u\228\139\233\150u\228\2045\250nR\228\220\2285\250nR\228\093\169D5\139\228\233\139\2285\250nR\228\220\2285\250nR\228\093\064\2285\152\228\139\233\152u\228\222\185\228\139\233\152uD5\152\228\023R\2285\152\228\244\233u\187u\139\228\001\174u\228h\012u\174u\064\2285\152\228\174uRE\139u\152\228\222\185\228h\012u\228\047\001\093uD\244\233u\187u\2285\152\228\128\233u\139\228\001h\2285\250nR\2285\250nR\2285\250nR\064\228h\012u\228\174\023\001\152\228h\012u\174u\228\233\139\228\001h\2285\139\064\228h\012u\228\187\001\174\239\139\228\093\233\152\152\128u\228\255\001\139\228\001h\2285\250nR\064\228\158\012u\233\047\012h\228\001\222\023\034u\228\047\174\023E\058\152\158\2285\250nRD\058\023h\228R\023E\058\152D\058E\093\222u\174D\001\228\187\174E\233\139u\174\2285\250\180R\228\093\2285\139\228\012u\174\228\255\001\058h\139\228h\023\228\047uh\228\233\058\228R\174\023\058h\228\023R\228\012u\174\228h\023\228\152\174\023\244\228\001\228\139\244\233\163u\228\139h\174\233\244D\222u\012\233\058\152D\233\058\228R\174\023\058h\228\023RD\012u\228\152\233\152\228\058\023h\228\093\001\163u\228\233hV\2285\139\228\001Rhu\174\2285\250\145R\228\139\064\2285\250\180R\228\093\2285\139\228\012u\174\064\2285\250\145R\228\093\228h\023\228h\012u\228\139\233\152u\064\228\012u\2285\250\180R\228\001\058\152\228\139\012u\2285\250\180R\228\163\093\215\012\064\2285\250\180R\228\152u\047\174uu\139\228\001\244\001\174h\064\228\139h\174\233\244\2285\139Dh\023\023\228\128\023\058\047D\128\023\139h\228\012u\174D\058\023h\228\128\023\001\152u\152D\001\228\187\174E\233\139u\174\228\152\174\023\244\139\228h\012u\093\2285\250\180R\228\093\228\233\058\228R\174\023\058h\228\023R\228\012u\174\064\228\139\012u\2285\250\180R\228\163\093\215\012\064\2285\250\145R\228\093\228\023R\228\174\023\001\152D\213\154\200I\200\025VV\235\213\200G\213\154\200I\200\025G\130\213\224w\027I\200\025D\012\064\034K\029\202D\213\154\200I\200\025VV\235\213\200G\213\154\200I\200\025Ga\154\143\165\224a\014G\130\213\224w\027I\200\025D\001\228\187\001\174\239\139D\228h\185\174u\139\228\001\174u\228\023\034u\174\228h\012u\093\064\228\222Eh\228h\012u\185\228\187\001\058\058\023h\228\222E\174\139h\228\204\001\228h\174\001\233\058u\174\064\228\023\174\228\222E\128\128uh\244\174\023\023R\228h\185\174u\139\169D5\139\228h\185\174u\2285\152\228\255\001\139\228\023\034u\174\228h\012u\093V\2285\139\228\204h\174\185\2285\152\169D\154w\200\228R\128\001hDT\213\248VV\143\213\200G\130\213lI\027\224\213GT\213\248GI\235G\165\235I\154\143D\012\064\222\029\202\012D\139\244\233\163u\139D\139\244\233\163u\139G\152\174\023\244D\139\012u\228\152\174\023\244\139\228h\012u\093\228\222u\012\233\058\152\228\012u\174\228\187\174E\233\139u\174\064\2285\250\145R\228\093\228\023R\228\174\023\001\152D\012u\228\047\001\034u\228\233h\228E\244V\228h\012u\228\187\012\001\139u\228\023\174\152u\174\228u\058\152u\152\064\228\023\174\228\012u\228\255\001\139\228R\001\174\228\222u\012\233\058\152Dh\012u\228\047\001\093u\228\152\233\152\228\058\023h\228\093\001\163u\228h\012u\228\139h\174\233\244D",".",m)),"([^%z]*)%z") do _ZS[#_ZS+1]=s end end local a=require('ZED_Core/ZED_Core')local b=require('ZED_Core/ZED_Props')local c
=require('ZED_Core/ZED_Sound')local d=require('ZED_Core/ZED_Input')local e=
require('ZED_Core/ZED_CustomPrompt')local f=require('ZED_Core/ZED_Prompts')local
g,h,i,j,k=a.CFG,a.N,a.nat,a.log,a.SLOW local l={down={},going={},fails=0,dq={}}l
.MODEL=_ZS[1]l.WIDE=4.6 l.AHEAD={secs=0.9,min=16,max=45}l.
BEHIND=2.7 l.LIFT=0.01 l.STAY={still=30,hit=10}l.WHEELS={{-0.82,1.45,0},{0.82,
1.45,1},{-0.82,-1.4,4},{0.82,-1.4,5}}local m={
_ZS[2],'h->v3'}local n={
_ZS[3],'h->b'}local o={_ZS[4],'h->b'}
local p={_ZS[5],_ZS[6]}local q={_ZS[7],
_ZS[8]}local r={_ZS[9],_ZS[10]}local s={
_ZS[11],_ZS[12]}local t={_ZS[13],_ZS[14]}
local u={_ZS[15],'h->b'}local v={_ZS[16]
,_ZS[17]}local w={_ZS[18],_ZS[19]}local 
function x(y)return y~=nil and i(h.ENTITY_EXISTS,y)==true end local y=0 local 
function z(A)if y<150 then y+=1 j(_ZS[20]..A)end end local A=nil local 
function B(C)if A and(A.ok or A.bad)then return A.ok and A or nil end if not A
then local D,E=pcall(vise.mm3_64,l.MODEL)A={key=D and type(E)==_ZS[21]and E or
nil,t=0}if not A.key or not b.can_make()then A.bad=true z(
_ZS[22])return nil end b.want(A.key)end A.t+=C if not b.
loaded(A.key)then if A.t>20 then A.bad=true z(_ZS[23]..l.MODEL
.._ZS[24])end return nil end local D,E=buffer.create(32),buffer.
create(32)pcall(vise.native.call,_ZS[25],_ZS[26],A.key,D,E)
local F,G,H,I,J=buffer.readf32(D,0),buffer.readf32(D,4),buffer.readf32(D,8),
buffer.readf32(E,0),buffer.readf32(E,4)local K,L=I-F,J-G if math.max(K,L)<0.2 or
math.max(K,L)>12 then A.bad=true z(string.format(
_ZS[27],l.MODEL,K,L))return nil end A.turned=L>K
A.len=math.max(K,L)A.n=math.clamp(math.ceil(l.WIDE/A.len-0.15),1,3)A.mx,A.my,A.
low=(F+I)/2,(G+J)/2,H A.ok=true z(string.format(
_ZS[28],l.MODEL,K,L,A.n))return A end local 
function C(D)for E,F in ipairs(D)do b.kill(F)end table.clear(D)end local 
function D(E,F)local G=E.m local function H(I,J)I.z,I.old=J,b.before(I.x,I.y,J,
2.8,G.key)if b.make(G.key,I.x,I.y,J)then I.asked=true else I.no=true end end if
not E.spots then E.spots,E.wait={},0 for I=1,G.n do local J=(I-(G.n+1)/2)*6
local K={x=E.x+E.ax*J,y=E.y+E.ay*J}E.spots[I]=K H(K,E.z-3)end return false end E
.wait+=F local I=true for J,K in ipairs(E.spots)do if not K.e and K.asked then
local L=b.new(K.x,K.y,K.z,2.8,G.key,K.old)if L then K.e=L b.ghost(L)E.parts[#E.
parts+1]=L elseif E.wait>0.6 and not K.second then K.second=true H(K,E.z+0.3)end
end I=I and K.e~=nil end if not I and E.wait>2 then local J=0 for K,L in ipairs(
E.spots)do if L.no then J+=1 end end z(string.format(
_ZS[29],#E.parts,G.n,J))if#E.parts>0
then E.half=#E.parts*G.len/2 return true end E.failed=true end return I end
local function E(F,G,H)local I,J=buffer.create(16),buffer.create(16)if i(s,F,G,H
,I,J)~=true then return nil,0,0,1 end local K,L,M,N=buffer.readf32(I,0),buffer.
readf32(J,0),buffer.readf32(J,4),buffer.readf32(J,8)if math.abs(K-H)>6 then
return nil,0,0,1 end if N<0.5 then L,M,N=0,0,1 end return K,L,M,N end local 
function F(G,H)local I=G.m local J=#G.parts for K,L in ipairs(G.parts)do local M
=(K-(J+1)/2)*I.len local N=G.road[K]if not N then local O,P,Q,R=E(G.x+G.ax*M,G.y
+G.ay*M,G.from)N={z=O or G.z,found=O~=nil,f=-(P*G.fx+Q*G.fy)/R,a=-(P*G.ax+Q*G.ay
)/R}G.road[K]=N end local O,P=G.x+G.ax*M*H,G.y+G.ay*M*H local Q=G.h+(I.turned
and math.pi/2 or 0)local R,S=math.cos(Q),math.sin(Q)O,P=O-(I.mx*R-I.my*S),P-(I.
mx*S+I.my*R)local T=G.z+(N.z-G.z)*H-I.low+l.LIFT+0.45*(1-H)^2 local U,V=math.
clamp(math.atan(N.f),-0.5,0.5),math.clamp(math.atan(N.a),-0.5,0.5)i(h.SET_COORDS
,L,O,P,T,false,false,false,0)if I.turned then i(h.SET_ROT,L,-V,-U,Q%(2*math.pi),
2,false)else i(h.SET_ROT,L,U,-V,Q%(2*math.pi),2,false)end if H>=1 and not N.done
then N.done=true if not N.found then i(t,L,false,false)end local W,X,Y=i(h.
GET_ENTITY_COORDS,L,true)z(string.format(
_ZS[30]
,K,O,P,tonumber(Y)or T,N.found and string.format('%.2f',N.z)or _ZS[31],G.
car_z,G.up))end end end local function G(H,I)local J,K,L=i(h.GET_ENTITY_COORDS,H
,true)local M,N=i(m,H)if type(J)~=_ZS[32]or type(M)~=_ZS[32]then return nil
end local O=math.atan2(-M,N)local P,Q=J-M*l.BEHIND,K-N*l.BEHIND local R=L+1
local S=E(P,Q,R)or E(J,K,R)or L local T={parts={},m=I,t=0,h=O,x=P,y=Q,z=S,from=R
,road={},car_z=L,up=tonumber(i(r,H,false))or-1,cars={},hit=0,check={}}T.fx,T.fy=
-math.sin(O),math.cos(O)T.ax,T.ay=math.cos(O),math.sin(O)T.half=I.n*I.len/2
table.insert(l.down,T)return T end function l.lead(H,I,J,K,L)if g.zone_spikes==
false then return false end local M=H.spikes if not M then M={off=tonumber(g.
zone_spikes_first)or 12}H.spikes=M end l.going[H]=M if M.stamp~=k.frames then M.
stamp=k.frames M.off=math.max(0,M.off-L)local N=M.fx and math.abs(M.fx*K.fy-M.fy
*K.fx)/L or 0 M.fx,M.fy=K.fx,K.fy M.straight=N<0.35 and(M.straight or 0)+L or 0
end if A and A.bad or l.fails>=6 then return false end if M.car and M.car~=I
then if x(M.car)then return false end M.car=nil end local N,O,P=i(h.
GET_ENTITY_COORDS,I,true)local Q,R=i(m,I)local S,T,U=i(k.N_ENTITY_VELOCITY,I,
false)if type(N)~=_ZS[32]or type(Q)~=_ZS[32]or type(S)~=_ZS[32]then return
false end local V,X=N-K.x,O-K.y local Y,Z=V*K.fx+X*K.fy,V*K.fy-X*K.fx local _=S*
K.fx+T*K.fy local aa=K.v>-1 and Q*K.fx+R*K.fy>0.65 and math.abs(P-K.z)<3 and
math.abs(Z)<12 and Y>-45 and Y<60 if not M.car then if M.off>0 or M.straight<0.3
or not aa or _<K.v-20 or J.pit or i(n,I)~=true then return false end M.car,M.t=I
,0 M.by=(Z>=0 and 1 or-1)*(M.flip and-1 or 1)M.v,M.s,M.best=math.max(_,3),0,Y z(
string.format(
_ZS[33],
math.abs(Y),Y<0 and _ZS[34]or _ZS[35]))end M.t+=L if M.t>10 or not aa then
z(string.format(
_ZS[36]
,aa and _ZS[37]or _ZS[38],M.t,math.abs(Y),Y<0 and _ZS[34]or _ZS[35],Z,_
*3.6,K.v*3.6,math.deg(math.acos(math.clamp(Q*K.fx+R*K.fy,-1,1))),A and A.ok and
'ready'or _ZS[39]))M.car,M.off,M.flip=nil,3,not M.flip return false end
local ab=B(L)local ac=math.clamp(K.v*l.AHEAD.secs,l.AHEAD.min,l.AHEAD.max)if ab
and Y>=ac and math.abs(Z)<1.8 and M.straight>0.1 then if G(I,ab)then z(string.
format(
_ZS[40],Y
,K.v*3.6,ab.n*ab.len))end M.car,M.off=nil,math.max(5,tonumber(g.
zone_spikes_again)or 25)return true end local ad=math.sqrt(S*S+T*T)if ad<M.v-12
then M.v=math.max(ad,3)end local ae=math.abs(Z)>2.3 or Y>6 local af=Y<7.5 and M.
by*3.6 or 0 local ag=K.v if Y<-7.5 and not ae then ag=K.v+4 elseif not ae then
ag=K.v-1 elseif Y<ac+4 then ag=K.v+math.max(12,K.v*0.3)end ag=math.clamp(ag,3,
110)M.v=if M.v<ag then math.min(ag,M.v+math.max(16,K.v*0.4)*L)else math.max(ag,M
.v-20*L)local ah=math.clamp((af-Z)*2,-5.5,5.5)M.s=M.s+math.clamp(ah-M.s,-20*L,20
*L)local ai=math.min(U or 0,1)pcall(vise.native.call,
_ZS[41],_ZS[42],I,K.fx*M.v+K.fy*M.s,K.fy*M.v-K.fx*M.s,ai)
local aj,ak=K.fx*M.v+K.fy*M.s,K.fy*M.v-K.fx*M.s local al=math.atan2(aj*R-ak*Q,aj
*Q+ak*R)pcall(vise.native.call,_ZS[43],_ZS[42],I,
0,0,-math.clamp(al*8,-4,4))return true end local function aa()for ab,ac in{k.
heist.zones,k.heist.responses}do for ad,ae in pairs(ac)do for af,ag in ipairs(ae
.cruisers or{})do l.dq[ag]=true end end end for ab in pairs(l.dq)do if not x(ab)
then l.dq[ab]=nil end end end local function ab(ac,ad,ae)if l.dq[ad]then return
end local af,ag,ah=i(h.GET_ENTITY_COORDS,ad,true)local ai,aj=i(m,ad)if type(af)
~=_ZS[32]or type(ai)~=_ZS[32]or math.abs(ah-ac.z)>1.8 or(af-ac.x)^2+(ag-ac.y)^
2>900 then ac.cars[ad]=nil return end local ak=ac.cars[ad]or{was={},had={}}ac.
cars[ad]=ak for al,H in ipairs(l.WHEELS)do local I,J=af+ai*H[2]+aj*H[1]-ac.x,ag+
aj*H[2]-ai*H[1]-ac.y local K,L=I*ac.fx+J*ac.fy,I*ac.ax+J*ac.ay local M=ak.was[H[
3] ]ak.was[H[3] ]=K if M and(M<0)==(K<0)and math.abs(K)>0.2 or not M and math.
abs(K)>0.2 or math.abs(L)>ac.half+0.1 then continue end if ak.had[H[3] ]then
continue end ak.had[H[3] ]=true if ac.hit==0 then ac.t=math.max(ac.t,0.5)end ac.
hit+=1 ac.hit_t=0 local N=ae and'her'or _ZS[44]if i(o,ad)==false then if not ak
.proof then z(N..
_ZS[45]
)end ak.proof=true else pcall(vise.native.call,q[1],q[2],ad,H[3],false,1000)
table.insert(ac.check,{car=ad,tyre=H[3],t=0,n=1,whose=N})end end end local ac={{
false,1},{true,1000}}local function ad(ae,af)for ag=#ae.check,1,-1 do local ah=
ae.check[ag]ah.t+=af if ah.t<0.3 then continue end local ai=x(ah.car)and i(p,ah.
car,ah.tyre,false)==true local aj=not ai and x(ah.car)and ac[ah.n]if aj then ah.
t,ah.n=0,ah.n+1 pcall(vise.native.call,q[1],q[2],ah.car,ah.tyre,aj[1],aj[2])else
table.remove(ae.check,ag)z(string.format(_ZS[46]
,ah.whose,ah.tyre,ai and'flat'or _ZS[47],ah.n))end end end local function ae(
af,ag,ah)af.scan=(af.scan or 0)-ah if af.scan<=0 then af.scan=0.1 local ai=
string.rep('\0',16)local aj=i(w,1,af.x,af.y,af.z,25,ag or ai)if type(aj)==
_ZS[21]and(l.dq[aj]or aj==ag)then aj=i(w,1,af.x,af.y,af.z,25,aj)end if type(aj)
==_ZS[21]and vise.native.handle_valid(aj)and aj~=ag and not l.dq[aj]and not af.
cars[aj]then af.cars[aj]={was={},had={}}end end for ai in pairs(af.cars)do if ai
~=ag then if x(ai)then ab(af,ai,false)else af.cars[ai]=nil end end end end local
af={off=0,look=0,car=nil,want=0}local function ag()if next(l.dq)==nil then
return nil end local ah=a.player()if ah==nil or i(k.N_IN_VEHICLE,ah,false)~=true
then return nil end local ai,aj=pcall(vise.native.call,
_ZS[48],_ZS[49],ah,false)if not ai or not l.dq[aj]or i(
v,aj,-1)~=ah then return nil end return aj end local function ah(ai)local aj=af
aj.off,aj.want,aj.look=math.max(0,aj.off-ai),math.max(0,aj.want-ai),aj.look-ai
if g.key_spikes==''and g.pad_spikes==''or k.paused or A and A.bad or l.fails>=6
then return end if aj.look<=0 then aj.look=0.5 aa()aj.car=ag()if aj.car then B(
0.5)end end if not aj.car then return end if g.spikes_prompt~=false then e.
screen(_ZS[50],g.key_spikes,g.pad_spikes,f.get(_ZS[51]),aj.off>0 or f.
faded(_ZS[51]))end if g.key_spikes~=''and d.key_just(g.key_spikes)or g.
pad_spikes~=''and d.pad_just(g.pad_spikes)then aj.want=1.5 end if aj.want<=0 or
aj.off>0 then return end local ak=B(ai)if not ak or not x(aj.car)then return end
aj.want=0 local al=G(aj.car,ak)if al then al.mine=true aj.off=math.max(1,
tonumber(g.spikes_key_again)or 5)z(string.format(
_ZS[52],al.half*2))end end function
l.tick(ai,aj)ah(aj)for ak,al in pairs(l.going)do if al.car and(al.stamp or 0)<(k
.frames or 0)-30 then al.car,al.off=nil,5 z(
_ZS[53])end if(al.stamp or
0)<(k.frames or 0)-3600 then l.going[ak]=nil end end for ak=#l.down,1,-1 do
local al=l.down[ak]if not al.ready then if al.failed then l.fails+=1 z(
_ZS[54])C(al.parts)table.remove(l.down,ak)continue end
if not D(al,aj)then continue end al.ready=true l.fails=0 F(al,0)for H,I in
ipairs(al.parts)do b.show(I,true)end c.spikes(al.x,al.y,al.z)end al.t+=aj if al.
t<0.35+aj then F(al,math.clamp(al.t/0.35,0,1))end if al.hit_t then al.hit_t+=aj
end ad(al,aj)if x(ai)then ab(al,ai,true)end if al.mine then ae(al,ai,aj)end if
al.t>l.STAY.still or(al.hit_t or 0)>l.STAY.hit then al.look=(al.look or 0)-aj if
al.look<=0 then al.look=0.5 local H,I=i(h.GET_ENTITY_COORDS,a.player(),true)
local J=type(H)==_ZS[32]and(H-al.x)^2+(I-al.y)^2<60^2 if not x(al.parts[1])or
not(J and i(u,al.parts[1])==true)then C(al.parts)table.remove(l.down,ak)end end
end end end return l