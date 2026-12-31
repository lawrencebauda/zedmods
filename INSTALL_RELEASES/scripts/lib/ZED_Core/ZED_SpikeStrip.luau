--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]] local _ZS={} do local m={} for i=0,255 do m[string.char(i)]=string.char((i*117+236)%256) end for s in string.gmatch((string.gsub("\244\174\023\244G\001\093G\128\152G\139h\233\058\047u\174G\180\145\001D\213\154\200I\200\025VV\143\213\200G\213\154\200I\200\025G\178w\014\095a\014\248G\130\213\027\200w\014D\130\213lI\027\224\213VVI\235G\130\213lI\027\224\213Gw\154Ga\224\224G\095l\213\213\224\235D\180\220\180\040a\145\145\156\180\005n\156Ky\178n\027\027D\180\220\180\005nnyyK\248\005\191\145ynn\145\040D\012\064\233Kn\064\222\029\202\222D\180\220\191\213\062\213\178\180\248\145\213\191\213\156\156\027\156\248D\012\064\233Kn\064\222\064RKn\029\202D\180\220\005\178\191\180y\027\145\226\178n\027\040a\040\005\145D\012\064\222\029\202RKnD\180\220y\027\213\226\145y\005\040\248\005\248\226K\005\226\005D\034K\064\222ER\064\222ER\029\202\222D\180\220\145\145\248\178\180\005\005\027a\191\005\191a\178\145\005D\012\064\222\064\222\029\202\222D\180\220n\191n\040\156\191\213\180y\213\027K\213anaD\130\213lI\027\224\213VV\143\213\200GT\213\248GI\154G\130\213lI\027\224\213G\235\213a\200D\012\064\233Kn\029\202\012D\130I\235\213VVGTww\224G\178I\154\248G\154\213a\014\213\235\200D\233Kn\064RKn\064RKn\064RKn\064RKn\064\012\029\202\012D\139\244\233\163u\139V\228D\139h\174\233\058\047D\058\023h\228\244\023\139\139\233\222\128u\228\255\233h\012\228h\012\233\139\228\130I\235\213Dh\012u\228\047\001\093u\228\152\023u\139\228\058\023h\228\128\023\001\152\228D\064\228\058\023\228\139\244\233\163u\228\139h\174\233\244\139D\180\220n\178a\062\005\156\145\156nK\040\191nnnaDE\226\040\064\222ER\064\222ER\029\202D5\139\228\012\001\139\228\058\023\228E\139\001\222\128u\228\139\233\150u\228\2045\250nR\228\220\2285\250nR\228\093\169D5\139\228\233\139\2285\250nR\228\220\2285\250nR\228\093\064\2285\152\228\139\233\152u\228\222\185\228\139\233\152uD5\152\228\023R\2285\152\228\244\233u\187u\139\228\001\174u\228h\012u\174u\064\2285\152\228\174uRE\139u\152\228\222\185\228h\012u\228\047\001\093uD\244\233u\187u\2285\152\228\128\233u\139\228\001h\2285\250nR\2285\250nR\2285\250nR\064\228h\012u\228\174\023\001\152\228h\012u\174u\228\233\139\228\001h\2285\139\064\228h\012u\228\187\001\174\239\139\228\093\233\152\152\128u\228\255\001\139\228\001h\2285\250nR\064\228\158\012u\233\047\012h\228\001\222\023\034u\228\047\174\023E\058\152\158\2285\250nRD\058\023h\228R\023E\058\152D\058E\093\222u\174D\213\154\200I\200\025VV\235\213\200G\213\154\200I\200\025G\130\213\224w\027I\200\025D\012\064\034K\029\202D\213\154\200I\200\025VV\235\213\200G\213\154\200I\200\025Ga\154\143\165\224a\014G\130\213\224w\027I\200\025D\012u\228\047\233\034u\139\228\233h\228E\244V\228D\012\233\139\228\187\001\174\228\012\001\139\228hE\174\058u\152\228\023\034u\174D\012u\228\012\001\139\228\012\233h\228h\023\023\228\093E\187\012D\001\228\187\174E\233\139u\174\2285\250\180R\228\093\2285\139\228\012u\174\228\255\001\058h\139\228h\023\228\047uh\228\233\058\228R\174\023\058h\228\023R\228\012u\174\228h\023\228\152\174\023\244\228\001\228\139\244\233\163u\228\139h\174\233\244\064\228\233h\228\012\001\139\2285\152\228\128uRh\064\228\012u\228\001\233\093\139\2285\139D\222u\012\233\058\152D\233\058\228R\174\023\058h\228\023RD\012u\228\152\233\152\228\058\023h\228\093\001\163u\228\233hV\2285\139\228\001Rhu\174\2285\250\145R\228\139\064\2285\250\180R\228\093\2285\139\228\012u\174\064\2285\250\145R\228\093\228h\023\228h\012u\228\139\233\152u\064\2285\250\145R\228\093\228\012\233\047\012u\174\064\228\012u\2285\250\180R\228\001\058\152\228\139\012u\2285\250\180R\228\163\093\215\012\064\2285\250\180R\228\152u\047\174uu\139\228\001\244\001\174h\064\228\139h\174\233\244\2285\139Dh\023\023\228\128\023\058\047D\128\023\139h\228\012u\174D\058\023h\228\128\023\001\152u\152D\001\228\187\174E\233\139u\174\228\152\174\023\244\139\228h\012u\093\2285\250\180R\228\093\228\233\058\228R\174\023\058h\228\023R\228\012u\174\064\2285\250\145R\228\093\228h\023\228h\012u\228\139\233\152u\228\2045\139\169\064\228\139\012u\2285\250\180R\228\163\093\215\012\064\2285\250\145R\228\093\228\023R\228\174\023\001\152\064\228\233h\228\012\001\139\2285\152\228\128uRhD\233\058\228\012u\174\228\255\001\185D\222\001\152\128\185\228\001\233\093u\152Dh\174\001RR\233\187\228\233\139\228\233\058\228\012\233\139\228\255\001\185D\001\228\187\001\174\239\139D\228h\185\174u\139\228\001\174u\228\023\034u\174\228h\012u\093\064\228\222Eh\228h\012u\185\228\187\001\058\058\023h\228\222E\174\139h\228\204\001\228h\174\001\233\058u\174\064\228\023\174\228\222E\128\128uh\244\174\023\023R\228h\185\174u\139\169D5\139\228h\185\174u\2285\152\228\255\001\139\228\023\034u\174\228h\012u\093V\2285\139\228\204h\174\185\2285\152\169D\154w\200\228R\128\001hDT\213\248VV\143\213\200G\130\213lI\027\224\213GT\213\248GI\235G\165\235I\154\143D\012\064\222\029\202\012D\139\244\233\163u\139D\139\244\233\163u\139G\152\174\023\244D\139\012u\228\152\174\023\244\139\228h\012u\093\228\222u\012\233\058\152\228\012u\174\228\187\174E\233\139u\174\064\2285\250\145R\228\093\228\023R\228\174\023\001\152D\012u\228\047\001\034u\228\233h\228E\244V\228h\012u\228\187\012\001\139u\228\023\174\152u\174\228u\058\152u\152\064\228\023\174\228\012u\228\255\001\139\228R\001\174\228\222u\012\233\058\152Dh\012u\228\047\001\093u\228\152\233\152\228\058\023h\228\093\001\163u\228h\012u\228\139h\174\233\244D\012u\174\139\228\233\139\228h\012u\174u\228\001Rhu\174\2285\250nR\228\139\064\2285\152\228\187\001\174\139\228\058u\001\174\228\233h\228\139\023\228R\001\174D",".",m)),"([^%z]*)%z") do _ZS[#_ZS+1]=s end end local a=require('ZED_Core/ZED_Core')local b=require('ZED_Core/ZED_Props')local c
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
table.insert(l.down,T)return T end l.used={}function l.left(H,I)local J=math.
floor(tonumber(I)or 3)return J<=0 and 99 or math.max(0,J-(l.used[H]or 0))end
local function H(I)l.used[I]=(l.used[I]or 0)+1 end local function I(J,K,L,M,N,O,
P,Q)local R,S=math.max(14,L.v*0.3)*P.boost,30 local T,U=P.vx*L.fx+P.vy*L.fy,P.vx
*L.fy-P.vy*L.fx local V=math.clamp((O-N)*2,-5.5,5.5)K.v=T+math.clamp(M-T,-12*Q,R
*Q)K.s=U+math.clamp(V-U,-S*Q,S*Q)local X,Y=L.fx*K.v+L.fy*K.s,L.fy*K.v-L.fx*K.s
pcall(vise.native.call,_ZS[33],_ZS[34],J,X,Y,P.vz)local Z
,_=L.fx*K.v+L.fy*V,L.fy*K.v-L.fx*V local aa=math.atan2(Z*P.fy-_*P.fx,Z*P.fx+_*P.
fy)pcall(vise.native.call,_ZS[35],_ZS[34],J,0,0,-
math.clamp(aa*8,-3,3))end local function aa(J,K,L,M,N,O,P,Q)K.look=(K.look or 0)
-Q K.slow=K.slow or{}if K.look<=0 then K.look,K.turn=0.05,(K.turn or 0)%3+1
local R=K.turn K.slow[R]=nil local S=math.sqrt(P.vx*P.vx+P.vy*P.vy)if S<3 then
return 999 end local T,U=P.vx/S,P.vy/S local V,X=({9,26,50})[R],({7,11,14})[R]if
R>1 and S*1.7<V-X then return math.min(K.slow[1]or 999,K.slow[2]or 999,K.slow[3]
or 999)end local Y=i(w,1,M+T*V,N+U*V,O,X,L)if type(Y)==_ZS[21]and vise.native.
handle_valid(Y)and Y~=J and Y~=L then local Z,_,ab=i(h.GET_ENTITY_COORDS,Y,true)
local ac,ad=i(k.N_ENTITY_VELOCITY,Y,false)if type(Z)==_ZS[32]and math.abs(ab-O)
<4 then if type(ac)~=_ZS[32]then ac,ad=0,0 end local ae,af=(Z-M)*T+(_-N)*U,math
.abs((Z-M)*U-(_-N)*T)if ae>2 and af<2.4 then K.slow[R]=math.max(0,ac*T+ad*U)+
math.sqrt(2*9*math.max(0,ae-7))end end end end return math.min(K.slow[1]or 999,K
.slow[2]or 999,K.slow[3]or 999)end local function ab(ac)ac.car,ac.guard,ac.lost=
nil,nil,0 end function l.stop(ac,ad,ae)local af=ac.spikes if not af then return
end if af.peel and af.peel.car==ad then af.peel=nil end if af.guard and af.guard
.car==ad then af.guard=nil end if af.car==ad then z(_ZS[36]..ae)af.
off=3 ab(af)end end function l.wait(ac,ad,ae,af)local J=ac.spikes if not J then
return end if J.peel and J.peel.car==ad then J.peel=nil end if J.guard and J.
guard.car==ad then J.guard=nil end if J.car~=ad then return end J.stamp=k.frames
J.t+=af J.crash=(J.crash or 0)+af if ae.air>1 or J.crash>2.5 then l.stop(ac,ad,
ae.air>1 and _ZS[37]or _ZS[38])end end function l.
lead(ac,ad,ae,af,J)if g.zone_spikes==false then return false end local K=ac.
spikes if not K then K={off=tonumber(g.zone_spikes_first)or 12,lost=0}ac.spikes=
K end l.going[ac]=K if K.stamp~=k.frames then K.stamp=k.frames K.off=math.max(0,
K.off-J)local L=K.fx and(K.fy*af.fx-K.fx*af.fy)/J or 0 K.fx,K.fy=af.fx,af.fy K.
bend=(K.bend or 0)+(math.clamp(L,-1,1)-(K.bend or 0))*math.min(1,8*J)K.straight=
math.abs(L)<0.45 and(K.straight or 0)+J or 0 end if A and A.bad or l.fails>=6
then return false end if K.car and K.car~=ad and not x(K.car)then ab(K)end local
L=g.zone_spikes_tactics~=false local M=K.peel and K.peel.car==ad and K.peel or
nil local N=L and K.car and K.car~=ad and(K.guard==nil or K.guard.car==ad)if K.
car and K.car~=ad and not N and not M then return false end local O,P,Q=i(h.
GET_ENTITY_COORDS,ad,true)local R,S=i(m,ad)local T,U,V=i(k.N_ENTITY_VELOCITY,ad,
false)if type(O)~=_ZS[32]or type(R)~=_ZS[32]or type(T)~=_ZS[32]then return
false end local X,Y=O-af.x,P-af.y local Z,_=X*af.fx+Y*af.fy,X*af.fy-Y*af.fx
local ag,ah=T*af.fx+U*af.fy,math.sqrt(T*T+U*U)local ai=R*af.fx+S*af.fy local aj=
{fx=R,fy=S,vx=T,vy=U,vz=tonumber(V)or 0,boost=math.clamp(tonumber(g.
zone_spikes_boost)or 1,0.3,3)}if M then M.t-=J if M.t<=0 or ai<0.6 or ah<4 or i(
n,ad)~=true then K.peel=nil return false end I(ad,M,af,math.max(af.v,3)+9,_,M.
side,aj,J)return true end local ak=math.abs(Q-af.z)<3+0.2*math.abs(Z)if N then
local al=K.along and K.along>-4 and ak and ai>0.8 and Z>-30 and Z<4 and math.
abs(_)<8 and af.v>6 and not ae.pit and i(n,ad)==true if not al then if K.guard
then K.guard=nil end return false end local am=K.guard if not am then am={car=ad
,v=math.max(ag,3),s=0}K.guard=am end local an=_*-K.by>2.3 local ao=if an or Z<-
8.5 then af.v+math.clamp((-1.5-Z)*0.8,-6,9)else af.v-1.5 I(ad,am,af,math.max(
math.min(ao,aa(ad,am,ac.road_car,O,P,Q,aj,J)),0),_,-K.by*3.5,aj,J)return true
end local al=af.v>0.5 and ai>0.65 and ak and math.abs(_)<12 and Z>-60 and Z<70
if not K.car then if K.off>0 or K.straight<0.3 or not al or ag<af.v-20 or ae.pit
or i(n,ad)~=true or(ae.eng or 1)<0.45 and g.cruiser_damaged_engine~=false or l.
left(ad,g.zone_spikes_ammo)<=0 then return false end K.car,K.t,K.lost,K.guard,K.
crash,K.stands,K.slow=ad,0,0,nil,0,0,nil K.by=(_>=0 and 1 or-1)*(K.flip and-1 or
1)K.v,K.s=math.max(ag,3),0 K.good=math.random()*100<math.clamp(tonumber(g.
zone_spikes_accuracy)or 80,0,100)z(string.format(
_ZS[39]
,math.abs(Z),Z<0 and _ZS[40]or _ZS[41],l.left(ad,g.zone_spikes_ammo),K.good
and'well'or'badly'))end K.t+=J K.along=Z K.lost=al and 0 or(K.lost or 0)+J if K.
t>14 or K.lost>1.5 then z(string.format(
_ZS[42]
,al and _ZS[43]or _ZS[44],K.t,math.abs(Z),Z<0 and _ZS[40]or _ZS[41],_,Q
-af.z,ag*3.6,af.v*3.6,math.deg(math.acos(math.clamp(ai,-1,1))),A and A.ok and
'ready'or _ZS[45]))K.off,K.flip=3,not K.flip ab(K)return false end local am=
B(J)if not al then K.v,K.s=math.max(ag,3),0 return false end local an=math.
clamp(af.v*l.AHEAD.secs,l.AHEAD.min,l.AHEAD.max)local ao=math.clamp(Z/math.max(
af.v,3),0,1.2)local ap=math.clamp(0.5*K.bend*af.v*ao*ao,-2.5,2.5)local aq=am and
am.n*am.len/2+1.1 or 4 if not K.good then ap+=K.by*(aq+0.4)end if am and Z>=an
and math.abs(_-ap)<1.2 and(K.good or math.abs(_)>=aq)and K.straight>0.1 then if
G(ad,am)then H(ad)z(string.format(
_ZS[46]
,Z,_,K.good and _ZS[47]or _ZS[48],af.v*3.6,am.n*am.len,l.left(ad,g.
zone_spikes_ammo)))if L then K.peel={car=ad,t=1.6,v=K.v,s=K.s,side=_+K.by*4}end
end K.off=math.max(5,tonumber(g.zone_spikes_again)or 25)ab(K)return true end
local ar=math.abs(_)>2.3 or Z>6 local as=af.v if Z<-7.5 and not ar then as=af.v+
6 elseif not ar then as=af.v-1 elseif Z<an+4 then as=af.v+math.max(14,af.v*0.35)
*aj.boost end local at=aa(ad,K,ac.road_car,O,P,Q,aj,J)if at<as then as=at K.
stands=(K.stands or 0)+J if K.stands>3 then l.stop(ac,ad,_ZS[49]
)return false end end I(ad,K,af,math.clamp(as,0,115),_,Z<7.5 and K.by*3.6 or ap,
aj,J)return true end local function ac()for ad,ae in{k.heist.zones,k.heist.
responses}do for af,ag in pairs(ae)do for ah,ai in ipairs(ag.cruisers or{})do l.
dq[ai]=true end end end for ad in pairs(l.dq)do if not x(ad)then l.dq[ad],l.used
[ad]=nil,nil end end end local function ad(ae,af,ag)if l.dq[af]then return end
local ah,ai,aj=i(h.GET_ENTITY_COORDS,af,true)local ak,al=i(m,af)if type(ah)~=
_ZS[32]or type(ak)~=_ZS[32]or math.abs(aj-ae.z)>3 or(ah-ae.x)^2+(ai-ae.y)^2>
900 then ae.cars[af]=nil return end local am=ae.cars[af]or{was={},had={}}ae.cars
[af]=am for an,ao in ipairs(l.WHEELS)do local ap,aq=ah+ak*ao[2]+al*ao[1]-ae.x,ai
+al*ao[2]-ak*ao[1]-ae.y local ar,as=ap*ae.fx+aq*ae.fy,ap*ae.ax+aq*ae.ay local at
=am.was[ao[3] ]am.was[ao[3] ]=ar if at and(at<0)==(ar<0)and math.abs(ar)>0.2 or
not at and math.abs(ar)>0.2 or math.abs(as)>ae.half+0.1 then continue end if am.
had[ao[3] ]then continue end am.had[ao[3] ]=true if ae.hit==0 then ae.t=math.
max(ae.t,0.5)end ae.hit+=1 ae.hit_t=0 local J=ag and'her'or _ZS[50]if i(o,af)==
false then if not am.proof then z(J..
_ZS[51]
)end am.proof=true else pcall(vise.native.call,q[1],q[2],af,ao[3],false,1000)
table.insert(ae.check,{car=af,tyre=ao[3],t=0,n=1,whose=J})end end end local ae={
{false,1},{true,1000}}local function af(ag,ah)for ai=#ag.check,1,-1 do local aj=
ag.check[ai]aj.t+=ah if aj.t<0.3 then continue end local ak=x(aj.car)and i(p,aj.
car,aj.tyre,false)==true local al=not ak and x(aj.car)and ae[aj.n]if al then aj.
t,aj.n=0,aj.n+1 pcall(vise.native.call,q[1],q[2],aj.car,aj.tyre,al[1],al[2])else
table.remove(ag.check,ai)z(string.format(_ZS[52]
,aj.whose,aj.tyre,ak and'flat'or _ZS[53],aj.n))end end end local ag={}for ah,
ai in{-2,2}do for aj,ak in{3,8,14,21}do ag[#ag+1]={ak,ai}ag[#ag+1]={-ak,ai}end
end local function ah(ai,aj,ak)local al=aj or string.rep('\0',16)for am=1,4 do
ai.net=(ai.net or 0)%#ag+1 local an=ag[ai.net]local ao=i(w,1,ai.x+ai.fx*an[1]+ai
.ax*an[2],ai.y+ai.fy*an[1]+ai.ay*an[2],ai.z+0.6,5.5,al)if type(ao)==_ZS[21]and
vise.native.handle_valid(ao)and ao~=aj and not l.dq[ao]and not ai.cars[ao]then
ai.cars[ao]={was={},had={}}ai.seen=(ai.seen or 0)+1 end end for am in pairs(ai.
cars)do if am~=aj then if x(am)then ad(ai,am,false)else ai.cars[am]=nil end end
end end local ai={off=0,look=0,car=nil,want=0}local function aj()if next(l.dq)==
nil then return nil end local ak=a.player()if ak==nil or i(k.N_IN_VEHICLE,ak,
false)~=true then return nil end local al,am=pcall(vise.native.call,
_ZS[54],_ZS[55],ak,false)if not al or not l.dq[am]or i(
v,am,-1)~=ak then return nil end return am end local function ak(al)local am=ai
am.off,am.want,am.look=math.max(0,am.off-al),math.max(0,am.want-al),am.look-al
if g.key_spikes==''and g.pad_spikes==''or k.paused or A and A.bad or l.fails>=6
then return end if am.look<=0 then am.look=0.5 ac()am.car=aj()if am.car then B(
0.5)end end if not am.car then return end local an=l.left(am.car,g.
spikes_key_ammo)if g.spikes_prompt~=false then if an>0 then e.screen(_ZS[56],g.
key_spikes,g.pad_spikes,f.get(_ZS[57])..(an<99 and' ('..an..')'or''),am.
off>0 or f.faded(_ZS[57]))end end if an<=0 then return end if g.key_spikes
~=''and d.key_just(g.key_spikes)or g.pad_spikes~=''and d.pad_just(g.pad_spikes)
then am.want=1.5 end if am.want<=0 or am.off>0 then return end local ao=B(al)if
not ao or not x(am.car)then return end am.want=0 local ap=G(am.car,ao)if ap then
ap.mine=true H(am.car)am.off=math.max(1,tonumber(g.spikes_key_again)or 5)z(
string.format(_ZS[58],ap.half*2))end
end function l.tick(al,am)ak(am)for an,ao in pairs(l.going)do if ao.car and(ao.
stamp or 0)<(k.frames or 0)-30 then ao.off=5 ab(ao)z(
_ZS[59])end if(ao.stamp or
0)<(k.frames or 0)-3600 then l.going[an]=nil end end for an=#l.down,1,-1 do
local ao=l.down[an]if not ao.ready then if ao.failed then l.fails+=1 z(
_ZS[60])C(ao.parts)table.remove(l.down,an)continue end
ao.made_t=(ao.made_t or 0)+am if not D(ao,am)then if ao.mine then ah(ao,al or ai
.car,am)end continue end ao.ready=true if ao.mine then z(string.format(
_ZS[61],ao.made_t,ao.seen or 0))end
l.fails=0 F(ao,0)for ap,aq in ipairs(ao.parts)do b.show(aq,true)end c.spikes(ao.
x,ao.y,ao.z)end ao.t+=am if ao.t<0.35+am then F(ao,math.clamp(ao.t/0.35,0,1))end
if ao.hit_t then ao.hit_t+=am end af(ao,am)if x(al)then ad(ao,al,true)end if ao.
mine then ah(ao,al,am)end if ao.t>l.STAY.still or(ao.hit_t or 0)>l.STAY.hit then
ao.look=(ao.look or 0)-am if ao.look<=0 then ao.look=0.5 local ap,aq=i(h.
GET_ENTITY_COORDS,a.player(),true)local ar=type(ap)==_ZS[32]and(ap-ao.x)^2+(aq-
ao.y)^2<60^2 if not x(ao.parts[1])or not(ar and i(u,ao.parts[1])==true)then C(ao
.parts)table.remove(l.down,an)end end end end end return l