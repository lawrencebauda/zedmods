--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]] local _ZS={} do local m={} for i=0,255 do m[string.char(i)]=string.char((i*59+2)%256) end for s in string.gmatch((string.gsub("\127\240\205\010re\179\227\040\040\127\153\214G\227\179\240\153\153\036G\179\023\023\240\166G\140\240\0231G\175\023\240\062\166G\179\023\023\240\166\026\028\131\222\032\041\236\222\032\041\236\209\244\032\026jPw\145j6G\210\249\158j\249PC\026C6P\197\132\223\026\132\041\145\032\249P\026\062\227re\140\214\026\019\249\1326\249P\026\123\136\153\166G\192\045\132\171r\249\197C6az\236\045\006\249\006zjPw\145j6z\0969C\096z\006P\045\015\132z\0456z9\196\144\236\222z9\196\144\236\222z9\196\144\236z\018C\019P\249\249\132z9\196\144\236\222z9\196\144\236\005\222z9C\026\019w\1326Pw\158\158\249P\040z\015wP\006Czw\132\158\245\026\171\249\245\032w\045P\006\040z\015\1976\210z6\210\249z\171\249\245z\032w\002\026",".",m)),"([^%z]*)%z") do _ZS[#_ZS+1]=s end end local a={}a.LOOK={key='F',key_box=29,text_height=19,gap=9,outline=1.6,key_color=
{92,96,100,0.95},text_color={112,110,108,1},ink_color={12,12,14,0.9},lit_key={
236,238,240,1},lit_text={250,250,250,1},held=0.45,fade_in=0.15,fade_out=0.4,
range=1.5,screen_x=0.5,screen_y=0.86,range_extra=0.2}local b={}a.slots=b local c
={_ZS[1],_ZS[2]}local d=require(
'ZED_Core/ZED_Core')local e=require('ZED_Core/ZED_Input')local f,g,h,i=d.CFG,d.N
,d.nat,d.player local j=nil do local k,l=pcall(require,_ZS[3])if k and
type(l)=='table'then j=l end end function a.ready()return j~=nil end function a.
slot(k)local l=b[k]if not l then l={id=nil,vi=0,text='',want=false,failed=0}b[k]
=l end return l end function a.drop(k)local l=a.slot(k)if l.id and j then pcall(
j.remove,l.id)end l.id,l.vi,l.text=nil,0,''end function a.each()local k={}for l,
m in pairs(b)do if m.at and(m.id or m.fade and(m.fade.left or 0)>0)then k[#k+1]=
{slot=l,x=m.at.x,y=m.at.y,z=m.at.z,text=m.at.text}end end return k end function
a.drop_all()for k,l in pairs(b)do if l.id then a.drop(k)end end end function a.
sweep()for k,l in pairs(b)do if not l.want then if l.id then a.drop(k)end if l.
fade then l.fade.left=math.min(l.fade.left,8)end end end end function a.words(k)
if type(k)~=_ZS[4]or#k==0 or#k>60 or string.lower(k)=='auto'or string.lower(k)
=='nil'then return nil end return k end function a.show(k,l,m,n,o,p,q)local r=a.
slot(k)r.want=true if not j or not m or not m.z then return false end local s=m.
h or 0 local t,u=m.x-math.sin(s)*n,m.y+math.cos(s)*n r.at={x=t,y=u,z=m.z+o,text=
p}if m.key~=nil or m.grey==true and f.prompt_grey~='off'then if r.id then a.
drop(k)end local v=r.fade if v and v.x and(v.a or 0)>0 and(v.x-t)^2+(v.y-u)^2+(v
.z-m.z-o)^2>0.25 then v.left=0 r.old,r.fade=v,nil end r.fade=r.fade or{}r.fade.
key=m.grey~=true and m.key or nil r.fade.x,r.fade.y,r.fade.z,r.fade.text,r.fade.
left=t,u,m.z+o,p,90 return false end if r.fade then r.fade.left,r.fade.a=0,0 end
if r.id and(r.vi~=l or not j.exists(r.id))then a.drop(k)end if not r.id then r.
failed-=q if r.failed>0 then return false end local v,w=pcall(j.at,t,u,m.z+o,p)
if v and type(w)==_ZS[5]then r.id,r.vi,r.text=w,l,p else r.failed=2 return
false end elseif r.text~=p then pcall(j.set_text,r.id,p)r.text=p end local v,w=
pcall(j.pressed,r.id)return v and w==true and m.grey~=true end local k={}
function a.screen(l,m,n,o,p)local q=k[l]or{a=0,dim=p and 1 or 0,press=0}k[l]=q q
.key,q.pad,q.text,q.faded,q.left=m,n,o,p==true,0.25 end function a.awake()return
next(k)~=nil end a.PRESS_GAP=1.5 function a.faded_pressed(l,m)local n=a.slot(l)
local o=e.key_name(a.LOOK.key)or e.pad_down('Y')local p=o and n.was_down==false
n.was_down=o if not p or m<(n.press_next or 0)or not(n.fade and(n.fade.a or 0)>
0.3)then return false end n.press_next=m+a.PRESS_GAP return true end local l={
pad=false,quiet=0}local function m()for n,o in{'A','B','X','Y'}do if e.pad_down(
o)then return true end end return false end local function n()for o,p in{'W','A'
,'S','D','E','R','SPACE',_ZS[6],a.LOOK.key}do if e.key_name(p)then l.pad,l.
quiet=false,0 return false end end l.quiet+=1 if l.quiet>60 and not l.pad and e.
pad_on()then l.pad=math.abs(e.pad_axis('LX'))>0.4 or math.abs(e.pad_axis('LY'))>
0.4 or m()end return l.pad end local o,p=buffer.create(4),buffer.create(4)local
q=nil local function r(s,t,u,v,w,x,y,z,A)local B=a.LOOK local C=1-(1-B.held)*y
local function D(E)return{E[1]*C,E[2]*C,E[3]*C,E[4]*x}end local function E(F,G)
return D({F[1]+(G[1]-F[1])*z,F[2]+(G[2]-F[2])*z,F[3]+(G[3]-F[3])*z,F[4]+(G[4]-F[
4])*z})end local F=D(B.ink_color)local G=s.height()/1080 local H,I,J=B.key_box*G
,B.text_height*G,B.outline*G local K=A or H q=q or s.cap_size(I,'heavy')if u
then s.round_rect(v-K/2-2*G,w-H/2-2*G,K+4*G,H+4*G,7*G,F)s.round_rect(v-K/2,w-H/2
,K,H,5*G,E(B.key_color,B.lit_key))s.text(u,v,w-I*0.45,{size=q*0.9,face='heavy',
align=_ZS[7],capline=true,color=F})end local L,M=v+K/2+B.gap*G,w-I/2 for N,O
in{{-J,-J},{J,-J},{-J,J},{J,J}}do s.text(t,L+O[1],M+O[2],{size=q,face='heavy',
capline=true,color=F})end s.text(t,L,M,{size=q,face='heavy',capline=true,color=
E(B.text_color,B.lit_text)})end local function s(t,u,v)local w=a.LOOK local x=0
for y,z in pairs(k)do z.left-=u z.a=math.clamp(z.a+(z.left>0 and u/math.max(w.
fade_in,0.01)or-u/math.max(w.fade_out,0.01)),0,1)if z.left<=0 and z.a<=0 then k[
y]=nil continue end z.dim=math.clamp(z.dim+(z.faded and u or-u)/0.2,0,1)local A=
z.pad~=''and(v or z.key=='')local B=z.key~=''and e.key_name(z.key)or z.pad~=''
and e.pad_down(z.pad)z.press=math.clamp(z.press+(B and 0.34 or-0.2),0,1)local C=
t.height()/1080 local D=t.cap_size(w.text_height*C,'heavy')local E=A and e.
pad_label(z.pad)or z.key local F=w.key_box*C local G=#E>1 and math.max(F,t.
measure(E,D*0.9,'heavy')+14*C)or F local H=G+w.gap*C+t.measure(z.text,D,'heavy')
r(t,z.text,E,t.width()*w.screen_x-H/2+G/2,t.height()*w.screen_y-x*44*C,z.a,z.
press,1-z.dim,G)x+=1 end end function a.draw(t,u)local v=math.clamp(tonumber(u)
or 1/60,0,0.1)local w=a.LOOK local x=t.count()local y=n()local z=e.key_name(w.
key)or y and m()local A,B,C=nil,nil,nil local D={}for E,F in pairs(b)do if F.
fade then D[#D+1]=F.fade end if F.old then D[#D+1]=F.old if(F.old.a or 0)<=0
then F.old=nil end end end for E,F in D do if F and(F.left>0 or(F.a or 0)>0)then
if A==nil then local G=i()if G~=nil then A,B,C=h(g.GET_ENTITY_COORDS,G,true)end
end F.left=math.max(0,F.left-1)local G=(tonumber(f.faded_prompt_range)or w.range
)+(F.near and w.range_extra or 0)F.near=type(A)==_ZS[5]and math.abs(C-F.z)<2
and(A-F.x)^2+(B-F.y)^2<G*G F.a=math.clamp((F.a or 0)+(F.left>0 and F.near and v/
math.max(w.fade_in,0.01)or-v/math.max(w.fade_out,0.01)),0,1)F.press=math.clamp((
F.press or 0)+(z and 0.34 or-0.2),0,1)end if F and(F.a or 0)>0 then local G,H=
pcall(vise.native.call,c[1],c[2],F.x,F.y,F.z,o,p)local I,J=buffer.readf32(o,0),
buffer.readf32(p,0)if G and H==true and I>0 and I<1 and J>0 and J<1 then local K
=F.key~=nil and 1 or 0 r(t,F.text,not y and(F.key or w.key)or nil,I*t.width(),J*
t.height(),F.a,F.press,K)if F.said~=F.text and f.logging~=false then F.said=F.
text pcall(vise.log,string.format(
_ZS[8]
,F.text,F.x,F.y,F.z,I,J,y and _ZS[9]or
_ZS[10]))end end end end s(t,v,y)return t.count()-x end
return a