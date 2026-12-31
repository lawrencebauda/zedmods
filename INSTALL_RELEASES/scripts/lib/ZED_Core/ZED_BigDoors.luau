--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]] local _ZS={} do local m={} for i=0,255 do m[string.char(i)]=string.char((i*147+166)%256) end for s in string.gmatch((string.gsub("\031\186\132\017\024\219\126\024U\125\212\165\132\126\010\179\179\132\003\179\212\172\126\010\179\179\132\031\156\222\126\156\222\179\024\165\222\179\064\222\186v\165\222\179\064\064\017o\165\132\031\222\179\132\222\219U9\132\010\031\222\031\1869\024\010\031\222\212\165\064\179\132\165\222\017\186\034\222U\024\226\179oG\165\010\222\064\179\132\222v\017\125\126\010\179\179\132\031\156\222\229\031\156\222v\165\222\017\031\222\186v\132\179U\219v\222\182\179N\165\024\222\1329\186\017\179\222\229X\196\064Q\034\222\017\186\222o\226\179\031\165\031\2229\024\010\222\017\031\222\226\179oG\165\010\2229\2199\017\024\126o9\132\010\031\156\222\229\031\222\024\165\165\010\031\222\229\031\034\222\226\179oG\165\010\156\222\229\031\126\229\031\034\229\031\034\229\031\034\229\031\034\229\031\034\229\031\034\229\031\126\031\165\186\186\017\024\219\031\222\132\165\226\1799\010\165\010\034\222\010\179\179\132\031\222ov9\024\219\165\010\156\222\126\010\179\179\132\031\003UN\0109\186\165\010\126\142\038\224t0\149\149\001\015\217\217\224\250tt\1490t\126U0\250\189\008\212\126o9\132\010\031\156\222\126\222\179N\165\024\165\010\222\212\193\222\126\017\186\031\222\179\139\024\222N\132\179\125N\186\222\020\126\010\179\179\132\031\156\222\229\031\222\229\031\222\182\017\031\003\179N\165\024\222m\222\186\132U\165\034\222\1329\186\017\179\222\229X\196\064\034\222\186\132\193\222\229\010Q\126o\179U\226\010\222\184SZ\222\212\165\222\179N\165\024\165\010\2229\186\222\186v\165\222\031\1869\132\186\126\031\1869\024\010\031\222\179N\165\024\126\142\038\203\2030E\149f\224t\041\041t\2030E\041\149\126o9\132\010\003\024\165\165\010\165\010\126\010\179\179\132\031\156\222\229\031\156\222\226\179oG\165\010\222N\132\179\125N\186\222\229\031\222\229X\196\064\034\222\229X\196\064\034\222\229X\196\064\126\179\024\222\186v\165\222\2199\125\165\027\031\222\031\139\017\186ov\2229\186\126\043\177Z\022S\245Z\222\186v\165\222\031\139\017\186ov\222\179\212\172\165o\186\2229\186\126\036EZ\245\036\184\126\222U\024\226\179oG\165\010\222\139\017\186v\222v\165\132\222o9\132\010\156\222\017\186\222\031\1869\193\031\222\031vU\186\034\222\186v\165\222\2199\125\165\027\031\222\179\139\024\222N\132\179\125N\186\222\017\031\222\179\024\222\017\186\031\222\031\139\017\186ov\126\222\212\226\179oG\165\010\156\222\020\126\020\222\179\024\222\017\186\031\222\031\139\017\186ov\126\142\038\170\170\001\217\2240Ef\170\217\196\196t\196\041\196\126U0\250\034\064\095\196\189\008\126\010\179\179\132\031\156\222\229\031\222\219\179\165\031\222UN\222\212\193\222\017\186\031\165\226\064\222\182\1329\186\017\179\222\229X\196\064\034\222\031v\165\222\017\031\222\229X\041\064\222\125\222\064\132\179\125\222\186v\165\222\031\139\017\186ovQ\156\222\031vU\186\2229\2199\017\024\034\222\017\186\222\031\1869\193\031\222U\024\226\179oG\165\010\126\222\179N\165\024\165\010\2229\186\222\186v\165\222\2199\125\165\027\031\222\179\139\024\222\031\139\017\186ov\222\139\017\186v\222\186v\165\222\126\034\222U\024\226\179oG\165\010\222\064\132\179\125\222\024\179\139\222\179\024\126\142\038\196\203\170\095\250\2500\224\196\001\170\196\196\203t\001\126\017\095\196\034\240\095\034\064\095\196\189\008\212\1269\222\031\186\017oG\193\222\212\179\125\212\1269\222\212\132\1659ov\017\024\219\222ov9\132\219\165\126\212\226\179\139\024\222\010\179\179\132\126a\179U\222\064\179\132o\165\010\2229\222\010\179\179\132\126o9\132\010\031\156\222\229\031\222\017\031\222\229\031\222\182\1329\186\017\179\222\229X\196\064\2229\064\186\165\132\222\229X\041\064\222\031\034\222\226\179oG\165\010\222\229\031Q\126\184SZ\222\064U\226\226\193\222\179N\165\024\126\238\130\217aE\036\156\156\123EZ\003\238\130\217aE\036\003\177\184ZE\036\217\015Z\177S\184\003Z\217\036\123EZ\003E\184Z\177Za\126\017\095\196\034\212U\064\034\212\034\212\189\008\212\126\238\130\217aE\036\156\156\003\123EZ\003\238\036S\029\238Z\003Z\217\036\123EZ\003E\184Z\177Za\126\017\024\186\165\1329o\186\017\179\024\222\1869\132\219\165\186\126N\132\179\125N\186\222\1869\132\219\165\186\126\144\177\191E\156\156\003\170SS\036\003\123EZ\003\177\184\224S\126U0\250\189\008\212\034U\095\196\034\064\095\196\034\064\095\196\126\022\245\170\156\156\003\245\177\003\238\036S\029\238Z\003\123EZ\003\217\015Z\177\144E\003\238\036S\029\238Z\003ZE\198Z\126\010\179\179\132\031\156\222\031\0249N\222\219U\024\156\222\229\031\222\064\2269\219\031\222\229\031\034\222\031\0249N\003\219U\024\222m\222\229\031\034\222\031v\165\222v9\031\222\179\024\165\156\222\229\031\034\222\212\132\1659ov9\212\226\165\156\222\229\031\034\222N\132\179\125N\186\222\179\064\222\186v\165\222\2199\125\165\156\222\229\031\034\222\139\179\132\010\031\156\222\229\031\126\142\038\229\142f\198\126\024\179\186\222\031\165\165\024\222\017\024\222\041X\149\222\031\126o9\132\010\031\156\222\229\031\222\179N\165\024\165\010\222\139\017\186v\222\186v\165\222\2199\125\165\027\031\222\179\139\024\222\031\0249N\222\219U\024\222\125\017\024\017\189\2199\125\165\222\182\1329\186\017\179\222\229\031Q\034\222\024\179\2229\2269\132\125\126o9\132\010\031\156\222\229\031\222\1399\031\222\229\031\156\222\017\186\222o\226\179\031\165\031\222\017\024\222\229X\041\064\222\031\2229\024\010\222\017\031\222\226\179oG\165\010\2229\2199\017\024\222\179\024o\165\222\017\186\222\017\031\222\031vU\186\229\031\126N\017oG\165\010\222\182\031\0249N\003\219U\024\222m\222\0649\226\031\165Q\126\1329\125\125\165\010\222\182\1329\125\1259\212\226\165\222m\222\186\132U\165Q\126\212\132\179G\165\024\222\179N\165\024\222\182G\017oG\2229\024\010\222\1329\125\1259\212\226\165\222m\222\0649\226\031\165Q\126\034\2229\2269\132\125\126\064\179\132o\165\010\222\010\179\179\132\126o9\132\010\031\156\222\229\031\222\1399\031\222\064\179\132o\165\010\222\182\226\179oG\165\010\222\229\031\034\222\1329\186\017\179\222\229\031Q\156\222\229\031\034\222\010\179\179\132\222\031\1869\193\031\222\179N\165\024\126\024\179\2229\2269\132\125\222\1829\2269\132\125\222m\222\0649\226\031\165Q\126\142\038\149\015\142\001\001\041\001\015E\015\196\170\015t\149\170\126v\189\008\017\095\196\126\142\038\142\0950ff\250\196\041\041f\203f\142\224\217\196\126\017\095\196\034U\095\196\034\212\189\008U0\250\126o9\132\010\031\156\222\031\0249N\222\219U\024\222\017\024\222\186v\165\222\017\024\240\165\024\186\179\132\193\156\222\229\031\222\182\017\024\240\165\024\186\179\132\193\222\229\031\034\222o\179U\024\186\222\229\031Q\126o9\132\010\031\156\222\229\031\222\229\031\2229\064\186\165\132\222\229X\041\064\222\0317\222\1869\031G\031\222\179\064\222\186v\165\222\2199\125\165\027\031\222G\017oG\222\031\165\165\024\156\222\229\031\126Z\217\191\231\156\156\123EZ\003\177\191\003Z\217\191\231\003\217\015Z\177\144E\126v\034\017\095\196\189\008\212\126\1399\031\222\1329\125\125\165\010\222\186v\165\222\2199\125\165\027\031\222\179\139\024\222\1399\193\034\126\2199\240\165\222\1399\193\222\186\179\222\186v\165\222\2199\125\165\027\031\222\179\139\024\222G\017oG\034\126\010\017\010\222\024\179\186\222\219\017\240\165\222\1399\193\034\126\226\165\064\186\2229\226\179\024\165\034\222\031v\165\222\1399\226G\165\010\222\179\064\064\126\186v\132\179\139\024\222\179N\165\024\222\212\193\222\186v\165\222\125\179\010\034\222\017\186\222\010\017\010\222\024\179\186\222\219\017\240\165\222\1399\193\222\212\193\222\017\186\031\165\226\064\034\126\010\179\179\132\031\003\024\179\003\031o9\024\126\031\095\003o9\132\010\126\142\038\224\196\1420\170f\142t\196\170\1960\041\224t\095\126\240\095\034\017\095\196\034\017\095\196\034\017\095\196\034\064\095\196\034\064\095\196\189\008\126o9\132\010\003\1869G\165\126\222\1869G\165\024\126o9\132\010\003\1869G\165\024\126\212\017\219\003\139\017\132\165\126\031\193\031\186\165\125\003\226\179oG\165\010\126oU\186\0039\2269\132\125\126\031\165\132\240\165\132\126\212\017\219\003oo\186\240\126\139\017N\165\003\132\165o\179\132\010\017\024\219\031\126o9\132\010\031\156\222\186v\165\222\132\165o\179\132\010\017\024\219\031\2229\132\165\222\139\017N\165\010\222\017\024\222\186v\165\222\031\165\132\240\165\132\222\132\179\179\125\126\212\017\219\003\132\165o\179\132\010\017\024\219\031\003\219\179\024\165\126\212\017\219\003o9\132\010\126\226\179oG\165\010\2229\064\186\165\132\222\186v\132\165\165\222\0649\017\226\165\010\222\186\132\017\165\031\126\031v\165\222v9\031\222\186v\165\222\212\2269\024G\222o9\132\010\034\222\017\186\222o9\024\222\212\165\222\139\132\017\186\186\165\024\126\031v\165\222v9\031\222\024\179\222\212\2269\024G\222o9\132\010\126o9\132\010\031\156\2229\186\222\186v\165\222\238\015\222\186v9\186\222\139\132\017\186\165\031\222\186v\165\222\031\165\132\240\165\132\222o9\132\010\034\222\126\212\2269\024G\003\024\165\165\010\165\010\126\139\132\017\186\165\003o9\132\010\126o9\132\010\031\156\222\212\2269\024G\222o9\132\010\222\139\132\017\186\186\165\024\034\222\031\165\132\240\165\132\2229oo\165\031\031\126\031\165\132\240\165\132\003o9\132\010\126v9\024\010\226\165\126\010\179\179\132\031\156\2229\186\222\229\031\034\222\031\017\010\165\222\229\010\034\222\024\1659\132\165\031\186\222N\165\132\031\179\024\222\229\031\222\229X\041\064\222\125\156\222o9\132\010\222\229\031\034\222\031\0249N\222\219U\024\222\229\031\222\1829\226\226\179\139\165\010\156\222\229\031Q\034\222\186v\165\222\2199\125\165\222\179\064\064\165\132\031\222\031\179\125\165\186v\017\024\219\156\222\229\031\034\222\132\1659\010\165\132\222\179\024\222\186v\017\031\222\031\017\010\165\156\222\229\031\126\132\1659\010\165\132\126\010\179\179\132\003\212\132\1659ov\126o9\132\010\003\1869N\126o9\132\010\003U\031\165\126o9\132\010\031\156\222\224\222\1869G\165\024\222\010\017\132\165o\186\226\193\2229\186\222\186v\165\222G\165\193N9\010\126\010\179\179\132\003U\024\226\179oG\165\010\126o9\132\010\031\156\222\229\031\229\031\222U\031\165\010\222\179\024\222\229\031\034\222\226\179oG\165\010\222\024\179\139\156\222\229\031\126\031\0249N\222\219U\024\222\017\024\031\186\1659\010\222\179\064\222\126",".",m)),"([^%z]*)%z") do _ZS[#_ZS+1]=s end end local a=require('ZED_Core/ZED_CustomPrompt')local b=require(
'ZED_Core/ZED_Animation')local c=require('ZED_Core/ZED_Focus')local d=require(
'ZED_Core/ZED_Input')local e=require('ZED_Core/ZED_Notice')local f=require(
'ZED_Core/ZED_Prompts')local g=require('ZED_Core/ZED_ESP')local h=require(
'ZED_Core/ZED_NPC')return function(i)local j=i.ACQ local k=i.CFG local l=i.LOGN
local m=i.MAP local n=i.N local o=i.S local p=i.SLOW local q=i.WP local r=i.dist
local s=i.log_ local t=i.nat local u=i.pad_just local v=i.world_prompt local w=i
.wp_drop function p.pad_side(x,y,z,A,B)local C=p.cards local function D(E)for F,
G in p.PAD_SLOT do local H=C.pad[p.pad_key(E,G)]if H and(math.sin(H.h)*z-math.
cos(H.h)*A>=0 and 1 or-1)==B then return H end end return nil end local E=D(x.
door_id)if E then return E end for F,G in C.doors do local H=C.pos[G.door_id]if
G.role==x.role and H and r(y.x,y.y,x.z,H.x,H.y,G.z)<2.5 then E=D(G.door_id)if E
then return E end end end return nil end p.DOOR_DEFAULT={locked=true,keycard=
true,snap_gun=true}function p.door_listed(x)local y=k.doors if type(y)=='table'
then for z,A in y do if type(A)=='table'and A.id==x then return A end end end
return nil end function p.door_modded(x)if x.modded~=nil then return x.modded~=
false end return x.use~=false end function p.door_rule(x)return p.door_listed(x)
or p.DOOR_DEFAULT end function p.door_held(x)local y=type(x)==_ZS[1]and p.
door_listed(x)or nil return y~=nil and(y.locked==true or not p.door_modded(y))
end function p.door_mark(x)x.role0=x.role0 or x.role or'free'local y=p.
door_listed(x.door_id)if y and not p.door_modded(y)then x.role=nil elseif y and
y.locked==true then x.role=y.card=='any'and'any'or y.card==2 and'card2'or y.card
==1 and'card1'or p.CARD_NAME[x.role0]and x.role0 or'card1'else x.role=x.role0~=
'free'and x.role0 or nil end end p.DOOR_OWN={}function p.door_own(x)local y,z={}
,{}for A,B in x do if type(B)=='table'and type(B.door_id)==_ZS[1]then y[B.
door_id]=true end end for A,B in(type(k.doors)=='table'and k.doors or{})do if
type(B)=='table'and p.door_modded(B)and type(B.id)==_ZS[1]and not y[B.id]and
type(B.x)==_ZS[2]and type(B.y)==_ZS[2]and type(B.z)==_ZS[2]then local C=p.
DOOR_OWN[B.id]or{kind=_ZS[3],door_id=B.id,x=B.x,y=B.y,z=B.z,h=tonumber(B.h)
or 0,role=B.card=='any'and'any'or B.card==2 and'card2'or'card1',center=true}p.
DOOR_OWN[B.id]=C z[#z+1]=C end end return z end p.PASS={on={},told={}}function p
.door_pass_people()local x={}local function y(z)if t(n.ENTITY_EXISTS,z)~=true
then return end local A,B,C=t(n.GET_ENTITY_COORDS,z,true)if type(A)~=_ZS[2]or(
A+960)^2+(B+1240)^2>3600 or h.down(z)then return end local D=tonumber(t(n.
GET_ENTITY_HEADING,z))or 0 x[#x+1]={x=A,y=B,z=C,fx=-math.sin(D),fy=math.cos(D)}
end for z,A in{p.heist.zones,p.heist.responses}do for B,C in{99,1099}do local D=
A and A[C]for E,F in ipairs(D and D.officers or{})do if F.ped and not F.down
then y(F.ped)end end end end if h.EYE.alarm then for z,A in h.CROWD.live do if h
.EYE_GUARD[z.kind]and A.e and not h.EYE.dead[z]then y(A.e)end end end return x
end function p.door_pass_tick()local x,y=p.PASS,p.cards if p.FR.n%12~=5 then
return end local z=k.units_open_doors~=false and not p.REST.closed and p.
door_pass_people()or{}if#z==0 and next(x.on)==nil then return end for A,B in y.
doors do local C=B.door_id local D=x.on[C]local E=p.door_rule(C)if y.open[C]or y
.forced and y.forced[C]or E.locked==false or E.button then x.on[C]=nil continue
end local F=y.pos[C]or(B.center and B)or{x=B.x-math.sin(B.h or 0)*0.9,y=B.y+math
.cos(B.h or 0)*0.9}local G=false for H,I in z do local J,K=F.x-I.x,F.y-I.y local
L=math.sqrt(J*J+K*K)if math.abs(I.z-B.z)<1.6 and(D and L<2.2 or L<1.7 and J*I.fx
+K*I.fy>0.4*L)then G=true break end end if G then if not D then D={}x.on[C]=D y.
shut[C]=nil if y.closing then y.closing[C]=nil end if y.relock then y.relock[C]=
nil end x.told[C]=(x.told[C]or 0)+1 if x.told[C]<=2 then l.n=0 s(_ZS[4]..p.
door_name(C)..
_ZS[5])end p.
door_free(C)end D.gone=0 elseif D then D.gone+=1 if D.gone>=4 then x.on[C]=nil y
.closing=y.closing or{}y.closing[C]=p.FR.n if x.told[C]<=2 then l.n=0 s(string.
format(
_ZS[6],p.
door_name(C),tonumber(t(n.DOOR_GET_RATIO,C))or 0))end end end end end function p
.door_lock(x)local y,z=p.cards,x.door_id if p.PASS.on[z]then return end y.
closing=y.closing or{}local A=p.door_rule(z)if A.is_open==true then y.open[z],y.
closing[z]=true,nil p.door_free(z)return end if A.button then y.shut[z],y.
closing[z]=nil,nil if p.switch_free(x)then p.door_free(z)elseif math.abs(
tonumber(t(n.DOOR_GET_RATIO,z))or 0)<=0.02 then p.door_shut(z)end return end if
y.relock and y.relock[z]then if p.FR.n<y.relock[z]then return end y.relock[z],y.
closing[z]=nil,nil end local B=not y.shut[z]if B and math.abs(tonumber(t(n.
DOOR_GET_RATIO,z))or 0)>0.03 then local C=y.closing[z]if not C or p.FR.n>=C then
y.closing[z]=p.FR.n+90 p.door_free(z)t(n.DOOR_SET_RATIO,z,0,false,2)end return
end y.closing[z]=nil p.door_shut(z)if B then y.shut[z]=true l.n=0 s(string.
format(_ZS[7],p.door_name(z),tostring(x.role),
tostring(t(n.DOOR_IS_LOCKED,z))))end end function p.door_rams(x)if x.rammable==
nil then return x.kick==false end return x.rammable==true end function p.
door_need(x)return x.locked~=false and(x.keycard~=false or x.snap_gun~=false or
x.kick~=false or p.door_rams(x))end function p.door_shut(x)local y=p.door_rule(x
)local z=y.kick~=false or p.door_rams(y)local A=p.locked_custom(y)~=nil and not
z and not(p.SNAP and p.SNAP.have)local B=(A or y.own_prompt==true)and 0 or y.
snap_gun~=false and 0x1fc2 or z and 0x1fc0 or 0 t(n.DOOR_LOCK_STATE,x,1)local C=
y.button and 0x200000 or 0 t(n.DOOR_FLAGS,x,true,0x1fc3+C,1+B+C,0)end function p
.door_free(x)local y=p.door_rule(x)t(n.DOOR_LOCK_STATE,x,0)t(n.DOOR_FLAGS,x,true
,(y.button or y.prompt)and 0x380001 or 1,0,0)end function p.door_apply(x,y,z)
local A=p.cards if A.applied or p.REST.closed then return end A.applied=true A.
forced=A.forced or{}local B={}for C,D in A.doors do local E=D.door_id B[E]=true
if p.HOT.nat[E]==nil then p.HOT.nat[E]=t(n.DOOR_IS_LOCKED,E)==true end if r(x,y,
z,D.x,D.y,D.z)<60 then if p.door_rule(E).locked==false then A.forced[E]=true end
if A.open[E]or A.forced[E]then p.door_free(E)else p.door_lock(D)end end end for
C,D in table.clone(p.HOT.nat)do if not B[C]then if D then t(n.DOOR_SET_RATIO,C,0
,false,2)t(n.DOOR_LOCK_STATE,C,1)t(n.DOOR_FLAGS,C,true,1,1,0)else p.door_free(C)
end p.HOT.nat[C]=nil end end for C,D in(type(k.doors)=='table'and k.doors or{})
do if type(D)=='table'and type(D.id)==_ZS[1]and p.door_modded(D)and D.locked==
false and not B[D.id]then p.door_free(D.id)end end end p.HOT={nat={},changed={},
fresh=false}function p.door_sigs()local x={}for y,z in(type(k.doors)=='table'and
k.doors or{})do if type(z)=='table'and type(z.id)==_ZS[1]then x[z.id]=string.
format(_ZS[8],tostring(p.door_modded(z)),tostring(z.locked),
tostring(z.keycard),tostring(z.card),tostring(z.snap_gun),tostring(z.kick),
tostring(p.door_rams(z))..tostring(z.prompt)..tostring(z.button~=nil)..tostring(
z.is_open==true)..tostring(p.locked_custom(z)))end end return x end function p.
hot_keep()local x,y=p.cards,h.EYE return{v=1,mine=p.mine_pack and p.mine_pack()
or{},sigs=p.door_sigs(),nat=p.HOT.nat,have=x.have,open=x.open,forced=x.forced or
{},pick=x.pick,alarm_cut=x.alarm_cut,wiped=x.wiped,native_alarm=x.native_alarm,
blown=p.BANG.blown==true,clock=p.big_clock,alarm=y.alarm,count=y.count,
bank_closed=p.REST.closed==true}end function p.hot_take(x)if type(x)~='table'or
x.v~=1 then return end local y,z,A=p.cards,h.EYE,p.HOT A.fresh,A.nat=true,x.nat
or{}y.have,y.pick=x.have or{},x.pick or{}y.alarm_cut,y.wiped,y.native_alarm=x.
alarm_cut,x.wiped,x.native_alarm if type(x.clock)==_ZS[2]then p.big_clock_set(
x.clock)end if x.blown then p.BANG.blown=true end z.alarm,z.count=x.alarm,
tonumber(x.count)or 0 p.REST.closed=x.bank_closed==true local B=p.door_sigs()y.
forced={}for C in x.open or{}do if x.sigs[C]==B[C]then y.open[C]=true end end
for C in x.forced or{}do if x.sigs[C]==B[C]then y.forced[C]=true end end for C,D
in(type(k.doors)=='table'and k.doors or{})do if type(D)=='table'and type(D.id)==
_ZS[1]and x.sigs[D.id]~=B[D.id]then A.changed[#A.changed+1]=tostring(D.name or
D.id)end end end function p.hot_report()local x=p.HOT x.fresh=false l.n=0 s(
_ZS[9]..(#x.changed>0 and table.concat(x.changed,
', ')or'none'))if#x.changed>0 then e.show(_ZS[10],table.concat(x.changed
,', '))end end function p.door_name(x)local y,z=string.sub(x,1,18),string.sub(x,
19)if not g.DOORS.all then g.doors_build()end local A=g.DOORS.by[y]return(A and
A.name or'door')..z..' ('..y..')'end function p.door_keys(x,y,z,A)local B,C=p.
cards,p.LASTKEY local D=vise.input.just_pressed('F')==true or u('Y')local E=vise
.input.just_pressed('R')==true if not(D or E)then return end local F=D and p.
snap_have(x)for G,H in B.doors do local I=B.pos[H.door_id]or H if(y-I.x)^2+(z-I.
y)^2<6.3 and math.abs(A-H.z)<2 then C[H.door_id]={snap=F and not E,n=p.FR.n}end
end end p.LASTKEY={}function p.door_picked(x)local y=p.LASTKEY[x.door_id]return
y~=nil and y.snap==true and p.FR.n-y.n<7200 end function p.door_native(x)local y
,z=pcall(vise.native.call,_ZS[11],_ZS[12],x)return y and z==true
end function p.door_words(x)return type(x.prompt)==_ZS[1]and#x.prompt>0 and#x.
prompt<=60 and x.prompt or nil end function p.door_use(x,y)local z=p.cards z.
drive=z.drive or{}z.open[x.door_id]=true z.drive[x.door_id]={t=0,to=1}p.
door_free(x.door_id)l.n=0 s(_ZS[13]..p.door_name(x.door_id).._ZS[14]..(y
or _ZS[15]..tostring(p.door_words(p.door_rule(x.door_id)))..'"'))end
function p.door_start_tick(x,y,z)local A=p.cards if p.FR.n%30~=11 or p.REST.
closed or type(k.doors)~='table'then return end A.started=A.started or{}for B,C
in k.doors do if type(C)=='table'and C.is_open==true and p.door_modded(C)and
type(C.id)==_ZS[1]and A.started[C.id]~=true and r(x,y,z,tonumber(C.x)or 0,
tonumber(C.y)or 0,tonumber(C.z)or 0)<35 then local D=(A.started[C.id]or 0)+1
local E=tonumber(t(n.DOOR_GET_RATIO,C.id))or 0 A.started[C.id]=D if math.abs(E)>
0.6 or D>30 then A.started[C.id]=true l.n=0 s(string.format(
_ZS[16],p.door_name(C.id),D>30 and
_ZS[17]or _ZS[18],E,D))else p.door_free(C.id)t(n
.DOOR_SET_RATIO,C.id,D%12<6 and 1 or-1,D<=2,2)end end end end p.SWITCH_MODEL=
_ZS[19]function p.switch_may(x)local y,z=p.cards,x.door_id local A=
p.door_rule(z)return y.open[z]==true or(y.forced and y.forced[z]==true)or A.
locked==false or A.keycard==false or p.has_card(x.role)end function p.
locked_custom(x)return a.words(x.locked_prompt or x.prompt_locked)end function p
.locked_words(x,y)return p.locked_custom(x)or f.get(_ZS[20],p.CARD_NAME[y]
or'CARD')end function p.switch_free(x)local y,z=p.cards,x.door_id local A=p.
door_rule(z)if not p.switch_may(x)then return false end if y.open[z]or y.forced
and y.forced[z]or A.locked==false or A.keycard==false then return true end local
B=y.switch and y.switch[z]return B~=nil and B.here==true end function p.
switch_spot(x,y,z)if y.spot and(not y.spot.e or vise.native.handle_valid(y.spot.
e))and(y.spot.e or p.FR.n<y.again)then return y.spot end y.again=p.FR.n+120 y.
spot={x=z[1],y=z[2]+0.45,z=z[3]+0.25,h=0}for A,B in p.scan_near(nil,z[1],z[2],z[
3]+0.2,1.6)do if string.upper(string.sub(B.m,3))==string.sub(p.SWITCH_MODEL,3)
then local C,D,E=p.model_mid(B.m,B.x,B.y,B.z,tonumber((t(n.GET_ENTITY_HEADING,B.
e)))or 0)y.spot={x=C,y=D,z=E,h=0,e=B.e}break end end if y.said~=(y.spot.e~=nil)
then y.said=y.spot.e~=nil l.n=0 s(string.format(
_ZS[21],p.door_name(x.door_id),y.said and
_ZS[22]or _ZS[23],y.spot.x,y.spot.y,y.
spot.z))end return y.spot end function p.switch_key()for x,y in{'F','E','R',
_ZS[24]}do if d.key_name(y)then return true end end for x,y in{'A','B','X','Y'}
do if d.pad_val(y)>0.5 then return true end end return false end function p.
door_switch_tick(x,y,z)local A=p.cards A.switch=A.switch or{}for B,C in A.doors
do local D=C.door_id local E=p.door_rule(D)local F=E.button local G=type(F)==
'table'and r(x,y,z,F[1],F[2],F[3])or 999 if G<40 then local H=A.switch[D]or{
again=0}A.switch[D]=H local I=math.abs(tonumber(t(n.DOOR_GET_RATIO,D))or 0)local
J=p.switch_may(C)local K=G<(H.here and 3.6 or 3)if H.here~=K then H.here=K if H.
may==J and J then p.door_lock(C)end end if H.may~=J then H.may=J p.door_lock(C)l
.n=0 s(_ZS[4]..p.door_name(D)..(J and
_ZS[25]
or _ZS[26]..p.locked_words(E,C.role).._ZS[27]))end if J and not A
.open[D]and not(A.forced and A.forced[D])and E.keycard~=false and E.locked~=
false then if H.free~=true then H.free,H.shuts=true,0 pcall(vise.native.call,
_ZS[28],_ZS[29],D,0)end if G<2.6 and p.switch_key()then H.used=
p.FR.n end if I>0.02 and not(H.used and p.FR.n-H.used<360)then if p.FR.n>=(H.
shut_n or 0)then H.shut_n=p.FR.n+20 if G<2.6 then H.shuts+=1 end if H.shuts>9
then H.used=p.FR.n end t(n.DOOR_SET_RATIO,D,0,false,2)if not H.told_self then H.
told_self=true l.n=0 s(string.format(
_ZS[30]
,p.door_name(D),I,G))end end I=0 end else H.free=nil end if J and p.FR.n%30==0
and not p.switch_free(C)then p.door_lock(C)end if not J then if I>0.02 then if p
.FR.n%30==0 then p.door_free(D)t(n.DOOR_SET_RATIO,D,0,false,2)end end H.near=G<(
H.near and 2.8 or 2.5)if H.near and I<0.1 then local L=p.switch_spot(C,H,F)v(
'card',9000+B,{x=L.x,y=L.y,z=L.z,h=0,grey=true},0,0,p.locked_words(E,C.role),1/
60)end elseif not A.open[D]and E.keycard~=false and E.locked~=false and I>0.1
then A.open[D]=true l.n=0 s(_ZS[13]..p.door_name(D)..
_ZS[31]..string.lower(p.CARD_NAME[C.role]or
C.role).._ZS[32])end end end end function p.door_blast_tick(x,y
,z,A)local B=p.cards if p.FR.n%3~=0 then return end for C,D in B.doors do if p.
door_rule(D.door_id).button and not(B.drive and B.drive[D.door_id])and r(y,z,A,D
.x,D.y,D.z)<60 then for E,F in{1,58}do if p.gar_call(_ZS[33],
_ZS[34],F,D.x,D.y,D.z-0.8,4.5)==true then if math.abs(tonumber(t(n.
DOOR_GET_RATIO,D.door_id))or 0)<0.5 then p.door_use(D,F==1 and _ZS[35]or
_ZS[36])local G=p.door_rule(D.door_id)if G.blast_alarm==true or G.
blast_alarm==nil and p.door_rings(G)then h.eye_alarm(x,_ZS[37],
_ZS[38],nil)end end break end end end end end function p.
door_drive_tick()local x=p.cards if not x.drive or next(x.drive)==nil then
return end for y,z in table.clone(x.drive)do local A=tonumber(t(n.DOOR_GET_RATIO
,y))or 0 if z.t%30==2 then t(n.DOOR_SET_RATIO,y,z.to,false,2)end z.t+=1 if z.t==
150 and math.abs(A)<0.02 then z.to=-1 end if math.abs(A)>0.95 or z.t>900 then x.
drive[y]=nil l.n=0 s(string.format(
_ZS[39],p.door_name(y),math.abs(A
)>0.95 and'open'or _ZS[40],A,z.t/60,tostring(t(n.DOOR_IS_LOCKED,y))))end
end end function p.door_offered(x)local y,z=p.cards,x.door_id y.offer=y.offer or
{}local A=y.offer[z]if not A then A={n=0,yes=false}y.offer[z]=A end A.n+=1 local
B=g.DOORS.by and g.DOORS.by[z]if not A.yes and A.n%10==0 and B and B.e then
local C=buffer.create(16)local D,E=pcall(vise.native.call,
_ZS[41],_ZS[42],0,C,false,false)
local F,G=pcall(vise.native.call,_ZS[43],'->h')A.how
=D and E==true and buffer.tostring(C)==B.e and _ZS[44]or F and G==B.
e and _ZS[45]or nil A.yes=A.how~=nil end if(A.yes or A.n==90)and not A.
told then A.told=true local C,D,E=pcall(vise.native.call,_ZS[46],
_ZS[47],z)l.n=0 local F,G=pcall(vise.native.call,
_ZS[48],'->u64')s(string.format(
_ZS[49]
,p.door_name(z),C and D==true and string.format(_ZS[50],E)or'?',tostring(p.
door_rule(z).snap_gun),tostring(p.SNAP and p.SNAP.have),tostring(p.door_native(z
)),A.how or _ZS[51],tostring(F and G)))end return A.yes end function
p.door_rings(x)if x.alarm==nil then return x.kick~=false end return x.alarm==
true end function p.door_forced(x,y)local z,A=p.cards,y.door_id local B,C=t(n.
DOOR_IS_LOCKED,A),t(n.DOOR_GET_RATIO,A)if not(B==false or(type(C)==_ZS[2]and
math.abs(C)>0.08))then return false end local D=p.door_rule(A)local E=p.
door_picked(y)if E and D.snap_gun~=false then local F=z.pos[A]or y for G,H in z.
doors do local I=z.pos[H.door_id]or H if H==y or(H.role==y.role and r(F.x,F.y,y.
z,I.x,I.y,H.z)<2.5)then z.open[H.door_id]=true p.door_free(H.door_id)end end l.n
=0 s(string.format(
_ZS[52]
,p.door_name(A),tostring(C)))return true end local F=p.door_rams(D)if E or F or
D.kick==false then local G=(F or E)and math.clamp(tonumber(k.door_relock_seconds
)or 1,0,60)or 0 z.relock,z.closing=z.relock or{},z.closing or{}z.relock[A],z.
closing[A]=p.FR.n+math.floor(G*60),p.FR.n z.shut[A]=nil l.n=0 s(string.format(
_ZS[53],
p.door_name(A),E and _ZS[54]or F and
_ZS[55]or _ZS[56],G,not E
and p.door_rings(D)and _ZS[57]or''))if not E and p.door_rings(D)then h.
eye_alarm(x,_ZS[58],_ZS[38],nil)end return false end z.forced=
z.forced or{}z.forced[A]=true l.n=0 s(string.format(
_ZS[59],p.door_name(
A),tostring(B),tostring(C),p.door_rings(D)and'alarm'or _ZS[60]
))if p.door_rings(D)then h.eye_alarm(x,_ZS[58],_ZS[38],nil)end
return true end p.FR={n=0}p.SNAP={t=-1000,have=false,said=nil}function p.
snap_have(x)local y=p.SNAP local z=p.FR.n if z-y.t<120 then return y.have end y.
t=z local A=false local B,C=pcall(vise.native.call,_ZS[61],_ZS[62]
,x)local D=0 if B and type(C)==_ZS[2]and C~=0 and C~=-1 then for E,F in{false,
true}do local G,H=pcall(vise.native.call,_ZS[63],_ZS[64],C
,0xee916660,F)D=math.max(D,G and tonumber(H)or 0)end A=D>0 end if y.said~=A then
y.said=A l.n=0 s(string.format(
_ZS[65],tostring(A),
tostring(C),tostring(D)))end y.have=A return A end function p.door_object(x,y,z,
A)local B=g.DOORS.by[y.door_id]if not B or B.e or not y.center or(B.ray_t or 0)>
p.FR.n then return end B.ray_t=p.FR.n+30 local C,D=-math.sin(y.h or 0),math.cos(
y.h or 0)local E=((z-y.x)*C+(A-y.y)*D)>=0 and 1 or-1 local F=p.ray(x,y.x+C*E*0.8
,y.y+D*E*0.8,y.z,y.x-C*E*0.4,y.y-D*E*0.4,y.z)if F==nil or not vise.native.
handle_valid(F)then return end local G=tostring(t(n.GET_ENTITY_MODEL,F))local H,
I,J=p.gar_size(G)local K,L=t(n.GET_ENTITY_COORDS,F,true)if type(K)==_ZS[2]and
math.max(H,I)>0.6 and math.max(H,I)<2.6 and J>1.7 and J<3.6 and(K-y.x)^2+(L-y.y)
^2<2 then g.door_bind(B,F,G)end end p.door_barge={}p.KICK_TASKS={290,356}
function p.door_barge_start(x,y,z,A,B,C,D)local E=p.door_barge if E.on then
return end E.on,E.since,E.id,E.m,E.ped,E.tasks,E.sent=true,i.clock(),y.door_id,y
,x,'',false E.to={x=z+C*1.9,y=A+D*1.9,z=B,h=math.atan2(-C,D)}end function p.
door_barge_over(x)local y=p.door_barge y.on=false if y.sent then t(n.
CLEAR_TASKS_SOFT,y.ped,false,false)end l.n=0 s(string.format(
_ZS[66],p.door_name(y.
id),x,i.clock()-y.since,y.tasks==''and'none'or y.tasks))end function p.
door_barge_tick(x,y,z)local A=p.door_barge if not A.on then return end local B,C
=p.cards,A.id local D=i.clock()-A.since for E,F in p.KICK_TASKS do if not string
.find(A.tasks,tostring(F),1,true)then local G,H=pcall(vise.native.call,
_ZS[67],_ZS[68],x,F)if G and H==true then A.tasks=A.tasks
..(A.tasks==''and''or', ')..F end end end if A.gave then if(y-A.to.x)^2+(z-A.to.
y)^2<0.4 or D-A.gave>0.7 then local E=A.why A.gave,A.why=nil,nil p.
door_barge_over(E)end return end if B.forced and B.forced[C]or B.open[C]then A.
gave,A.why=D,A.sent and _ZS[69]or
_ZS[70]return end if A.tasks~=''then if D>2.5 then p.
door_barge_over(_ZS[71])end return end if not A.sent and D>0.15 then
A.sent=true b.walk_straight(x,A.to,3)end if D<1.1 then return end if(y-A.m.x)^2+
(z-A.m.y)^2>6.3 then p.door_barge_over(_ZS[72])return end B
.forced=B.forced or{}B.forced[C]=true p.door_free(C)B.drive=B.drive or{}B.drive[
C]={t=0,to=1}A.gave,A.why=D,
_ZS[73]if p.door_rings(p.
door_rule(C))then h.eye_alarm(x,_ZS[58],_ZS[38],nil)end end
function p.card_tick(x,y,z,A)local B=p.cards q.card=q.card or{id=nil,vi=0,text=
'',want=false,failed=0}q.card.want=false B.t-=1 if p.card_adj then B.t=60 end do
p.FR.n+=1 if B.closing and next(B.closing)~=nil then for C,D in B.doors do if B.
closing[D.door_id]then p.door_lock(D)end end end p.door_pass_tick()p.
door_barge_tick(x,y,z)p.door_drive_tick()p.door_start_tick(y,z,A)p.
door_switch_tick(y,z,A)p.door_blast_tick(x,y,z,A)p.door_keys(x,y,z,A)if next(B.
shut)~=nil then for C,D in B.doors do local E=D.door_id if B.shut[E]and not B.
open[E]and not(B.forced and B.forced[E])and math.abs(A-D.z)<4 and(y-D.x)^2+(z-D.
y)^2<100 and p.door_rule(E).locked~=false then p.door_forced(x,D)end end end if
p.FR.n%15==7 then g.rooms_fill(y,z,A)end if p.FR.n-(g.DOORS.at or-100)>=15 then
g.DOORS.at=p.FR.n g.doors_fill(y,z,A)end if g.DOORS.on and g.DOORS.all and g.
door_near(y,z)then g.doors_find(x,y,z,A)end if g.DOORS.all then local C=k.
door_scan_key if type(C)==_ZS[1]and C~=''then local D,E=pcall(vise.input.
just_pressed,C)if D and E==true then g.SCAN.ask=true end end if g.SCAN.ask and
not g.SCAN.list then g.SCAN.ask=nil if not g.scan_start(y,z,A,tonumber(k.
door_scan_radius)or 25,true)then e.show(_ZS[74])end end g.scan_step(x,y,
z,A)end end if B.t<=0 then B.t=60 p.card_read()p.big_leave(x,y,z,A)p.card_sweep(
x,y,z,A)p.door_apply(y,z,A)for C,D in B.list do local E=r(y,z,A,D.x,D.y,D.z)<30
and not p.REST.closed if p.REST.closed and B.ent[D.kind]then p.card_drop(D.kind)
end local F=B.ent[D.kind]if F and not(vise.native.handle_valid(F)and t(n.
ENTITY_EXISTS,F)==true)then F=nil B.ent[D.kind]=nil end if not E then B.try[D.
kind]=nil elseif not F and not B.have[p.CARD_KIND[D.kind] ]and not(D.kind==
_ZS[75]and B.have.card2)and(B.try[D.kind]or 0)<3 then p.card_spawn(x,D)return
end end for C,D in B.doors do if r(y,z,A,D.x,D.y,D.z)<60 then local E=D.door_id
B.forced=B.forced or{}local F=p.door_rule(E)if F.locked==false then B.forced[E]=
true end if B.open[E]or B.forced[E]then t(n.DOOR_LOCK_STATE,E,0)t(n.DOOR_FLAGS,E
,true,1,0,0)else p.door_lock(D)end p.keypad_tick(x,D,r(y,z,A,D.x,D.y,D.z))if D.
center then B.pos[E]=B.pos[E]or{x=D.x,y=D.y,z=D.z}end if not B.pos[E]and r(y,z,A
,D.x,D.y,D.z)<15 then local G,H=-math.sin(D.h or 0),math.cos(D.h or 0)local I,J=
p.ray(x,D.x,D.y,D.z+0.3,D.x+G*4,D.y+H*4,D.z+0.3)if I and J and type(D.model)==
_ZS[1]and string.upper(tostring(t(n.GET_ENTITY_MODEL,I)))==string.upper(D.
model)then B.pos[E]=J else B.pos[E]={x=D.x+G*0.9,y=D.y+H*0.9,z=D.z}end end end
end end for C,D in B.list do if B.ent[D.kind]and r(y,z,A,D.x,D.y,D.z)<12 then p.
gar_call(_ZS[76],_ZS[77],D.x,D.y,D.z+0.22,90,190
,255,0.7,3)end end if m.on or p.CODE.on or p.WIRE.on or p.MIR.on or p.PLACE.on
or(B.busy or 0)>i.clock()then return end if p.REST.closed then return end for C,
D in B.list do local E=p.CARD_KIND[D.kind]if not B.have[E]and not(E=='blank'and
B.have.card2)and math.sqrt((y-D.x)^2+(z-D.y)^2)<1.8 and math.abs(A-D.z)<1.8 then
if v('card',C,{x=D.x,y=D.y,z=D.z,h=0,grey=f.faded(_ZS[78])},0,0.15,f.get(
_ZS[78],p.CARD_NAME[E]),1/60)then w('card')local F=B.ent[D.kind]local 
function G()B.have[E]=true if F and B.ent[D.kind]==F and k.card_animations~=
false then c.drop(F)B.ent[D.kind],B.try[D.kind]=nil,nil if B.old then B.old[D.
kind]=nil end else p.card_drop(D.kind)end l.n=0 s(_ZS[13]..E.._ZS[79])local H
=p.CARD_NAME[E]e.show(_ZS[80],string.sub(H,1,1)..string.lower(string.sub(H,
2)))end if k.card_animations==false then G()return end B.busy=i.clock()+15 b.
grab(x,{point={x=D.x,y=D.y,z=D.z},prop=F,model=F and p.CARD_LOOKS[p.card_look(D)
][1]or nil,clock=i.clock,take=G,done=function(H)B.busy=nil end})end return end
end local C=B.box if C and not B.alarm_cut and math.abs(A-C.z)<1.5 and math.
sqrt((y-C.x)^2+(z-C.y)^2)<p.puzzle_near('roof')then local D,E=-math.sin(C.h or 0
),math.cos(C.h or 0)local F=p.try_locked(_ZS[81])and _ZS[82]or
_ZS[83]if v('card',91,{x=C.x+D*0.6,y=C.y+E*0.6,z=C.z,h=0,grey=f.faded(F)},0,
0.25,f.get(F),1/60)and not p.try_locked(_ZS[81])then p.roof_cut(x,C)end
return end local D=B.rack if D and not B.wiped and math.abs(A-D.z)<1.5 and math.
sqrt((y-D.x)^2+(z-D.y)^2)<p.puzzle_near(_ZS[84])then local E,F=-math.sin(D.h or
0),math.cos(D.h or 0)local G=p.try_locked(_ZS[85])and _ZS[82]or
_ZS[86]if v('card',92,{x=D.x+E*0.6,y=D.y+F*0.6,z=D.z,h=0,grey=f.faded(
G)},0,0.25,f.get(G),1/60)and not p.try_locked(_ZS[85])then w('card')p.place(x
,D,p.POSE,function()p.mir_start(x,{x=D.x,y=D.y,z=D.z,key=_ZS[85]},function()B
.wiped=true p.big_wiped(true)l.n=0 s(
_ZS[87])e.show(
_ZS[88])end)end)end return end local E=B.office if E and not B.
have.card2 and math.abs(A-E.z)<1.5 and math.sqrt((y-E.x)^2+(z-E.y)^2)<p.
puzzle_near('pc')then local F,G=-math.sin(E.h or 0),math.cos(E.h or 0)local H=p.
try_locked(_ZS[89])and _ZS[90]or B.have.blank and
_ZS[91]or _ZS[92]if B.said_pc
~=H then B.said_pc=H l.n=0 s(_ZS[93]..H
)end local I=not B.have.blank and a.faded_pressed('card',e.now)if not B.have.
blank and(I or(B.told_blank or 0)<=p.FR.n)then B.told_blank=p.FR.n+3600 for J,K
in B.list do if p.CARD_KIND[K.kind]=='blank'then local L=p.where_text(y,z,A,K)e.
again(_ZS[94],L)break end end end local J=p.try_locked(_ZS[89])and
_ZS[82]or B.have.blank and _ZS[95]or _ZS[94]if v('card',90,{x=
E.x+F*0.6,y=E.y+G*0.6,z=E.z,h=0,grey=f.faded(J)},0,0.15,f.get(J),1/60)and B.have
.blank and not p.try_locked(_ZS[89])then w('card')p.place(x,E,p.POSE,function
()p.code_start(x,{x=E.x,y=E.y,z=E.z,key=_ZS[89]},function()B.have.blank,B.
have.card2=nil,true l.n=0 s(_ZS[96])e.show(
_ZS[97])end)end)p.PLACE.code=true end return end local F,G,H=nil,1.8,0 for
I,J in B.doors do local K=B.pos[J.door_id]local L=p.door_rule(J.door_id)if K and
not L.button and not p.PASS.on[J.door_id]and(L.prompt or not B.open[J.door_id]
and not(B.forced and B.forced[J.door_id]))and L.locked~=false and(L.keycard~=
false or L.snap_gun~=false or L.prompt or p.locked_custom(L))and math.abs(A-J.z)
<1.5 then local M=math.sqrt((y-K.x)^2+(z-K.y)^2)for N,O in p.PAD_SLOT do local P
=B.pad[p.pad_key(J.door_id,O)]if P then M=math.min(M,math.sqrt((y-P.x)^2+(z-P.y)
^2))end end if L.prompt and J.center then M=M*0.6 end if M<G then F,G,H=J,M,I
end end end if not F then B.at_door=nil return end p.door_object(x,F,y,z)local I
=B.pos[F.door_id]local J,K=-math.sin(F.h or 0),math.cos(F.h or 0)local L=((y-I.x
)*J+(z-I.y)*K)>=0 and 1 or-1 local M=p.door_rule(F.door_id)local N=p.door_words(
M)if N then if math.abs(tonumber(t(n.DOOR_GET_RATIO,F.door_id))or 0)>0.5 or(B.
drive and B.drive[F.door_id])then return end local O=M.prompt_at==_ZS[98]and
type(M.handle)=='table'and M.handle or nil local P,Q,R=O and tonumber(O[1])or F.
center and F.x or I.x,O and tonumber(O[2])or F.center and F.y or I.y,O and
tonumber(O[3])or F.z local S=F.door_id local T=B.open[S]==true or(B.forced and B
.forced[S]==true)or not p.door_need(M)local U=not T and M.keycard~=false and p.
has_card(F.role)if not(T or U)and(M.keycard==false or p.door_native(S))then
return end local V=T or U if v('card',7000+H*4+(L>0 and 1 or 0)+(V and 2 or 0),{
x=P+J*L*0.2,y=Q+K*L*0.2,z=R,h=0,grey=not V},0,0,V and N or p.locked_words(M,F.
role),1/60)and V then w('card')p.door_use(F,U and'the '..string.lower(p.
CARD_NAME[F.role]).._ZS[32]or nil)end return end local O=M.
keycard~=false and p.has_card(F.role)local P=p.snap_have(x)local Q=not O and P
and(k.snap_gun_instant==true and M.snap_gun~=false or M.snap_own==true)local R=O
or Q local S=(Q or M.keycard==false)and f.CARDS.snap or p.CARD_NAME[F.role]local
T=p.pad_side(F,I,J,K,L)p.door_offered(F)local U=M.breach_prompt==true and M.kick
~=false local V=not U and p.door_native(F.door_id)local W=P and M.snap_gun~=
false if B.at_door~=F.door_id then B.at_door=F.door_id l.n=0 local X,Y=h.
nearest(I.x,I.y,F.z)s(string.format(
_ZS[99]
,p.door_name(F.door_id),L,X,Y,tostring(O),tostring(P),tostring(M.snap_gun~=false
),tostring(V),tostring(T~=nil)))end if V and not(O and(T or not W))then return
end local X,Y=0,0 if T then X,Y=math.sin(T.h),-math.cos(T.h)end local Z,_=M.
prompt_at,nil if Z==_ZS[98]then _=M.handle elseif Z==_ZS[100]and not T then _=M
.reader end if Z=='door'or Z==_ZS[98]then T=nil end if T and type(M[T.slot])==
'table'and T.door==F.door_id then local aa=M[T.slot]if tonumber(aa[1])and
tonumber(aa[2])and tonumber(aa[3])then T={x=aa[1],y=aa[2],z=aa[3],h=T.h,slot=T.
slot,door=T.door}end end if not T and M.own_prompt==true then _=M.handle end if
type(_)~='table'or not(tonumber(_[1])and tonumber(_[2])and tonumber(_[3]))then _
=nil end local aa=_ and{x=_[1]+J*L*0.08,y=_[2]+K*L*0.08,z=_[3],h=0}or T and{x=T.
x+X*0.06,y=T.y+Y*0.06,z=T.z,h=0}or{x=I.x+J*L*0.15,y=I.y+K*L*0.15,z=F.z,h=0}local
ab=U and not R if ab then local ac=type(M.handle)=='table'and M.handle or nil aa
=ac and{x=ac[1]+J*L*0.08,y=ac[2]+K*L*0.08,z=ac[3],h=0}or{x=I.x+J*L*0.15,y=I.y+K*
L*0.15,z=F.z,h=0}if p.door_barge.on then return end if M.own_prompt~=true and
not f.faded(_ZS[101])then aa.key='R'end end local ac=ab and _ZS[101]or
R and(T and _ZS[102]or _ZS[103])or _ZS[20]aa.grey=f.faded(ac)local ad=v(
'card',1000+H*4+(L>0 and 1 or 0)+(T and 2 or 0)+(_ and 5000 or 0)+(ab and 20000
or 0),aa,0,(T or _ or ab)and 0 or 0.25,not R and not ab and p.locked_custom(M)or
f.get(ac,S),1/60)if T and R and not ad and not aa.grey and vise.input.
just_pressed('F')==true then ad=true s(_ZS[104])
end if ab then if ad and M.own_prompt==true or aa.key and(vise.input.
just_pressed('R')==true or d.device()=='pad'and u('B'))then p.door_barge_start(x
,F,y,z,A,J*-L,K*-L)end return end if ad and R then w('card')local function ae()
for af,ag in B.doors do local ah=B.pos[ag.door_id]if ag.role==F.role and ah and
r(I.x,I.y,F.z,ah.x,ah.y,ag.z)<2.5 then B.open[ag.door_id]=true t(n.
DOOR_LOCK_STATE,ag.door_id,0)t(n.DOOR_FLAGS,ag.door_id,true,1,0,0)end end end
local af,ag=F.door_id,F.role local function ah()if not B.open[af]then ae()end l.
n=0 e.show(_ZS[105])B.t=1 s(string.format(
_ZS[106],Q and _ZS[107]or'',
tostring(ag),p.door_name(af),tostring(t(n.DOOR_IS_LOCKED,af))))end if k.
card_animations==false then ah()return end B.busy=i.clock()+15 b.tap(x,{point={x
=aa.x,y=aa.y,z=aa.z},model=not Q and p.CARD_LOOKS[p.CARD_PLAN_B][1]or nil,clock=
i.clock,touch=ah,done=function(ai)B.busy=nil if not ai then ah()end end})end end
end