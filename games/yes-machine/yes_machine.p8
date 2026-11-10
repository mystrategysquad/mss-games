pico-8 cartridge // http://www.pico-8.com
version 16
__lua__
-- yes machine v2
-- a micro-game about the power of no
-- my strategy squad, episode 4
-- code written with claude, an ai
-- assistant, and edited and tested
-- by andrew david roberts
-- code: mit license
-- art, sound, text: cc by 4.0
-- the my strategy squad name and
-- logo are not covered

-- tuning: same numbers as the
-- browser version (v2, nov 2026)
weeks=8
cap0=10       -- half-days a week
start_cash=1500
overhead=1200 -- van, insurance, tools
overdraft=-2000
pay_pen=0.5   -- rushed work refunds
off_cost=0.2  -- extra tools and parts

types={"older-home repairs","new installs","emergency call-outs"}
names={
 {"leaky tap in a 1920s house","rotten pipe under a kitchen","old boiler valve seized"},
 {"bathroom for a new build","six flats, bulk fit-out","kitchen remodel"},
 {"burst pipe, sunday morning","night-time flood call","blocked main drain"}
}

how_pages={
 {"the goal",{"you run a small plumbing","business for 8 weeks.","","a week is 5 working days.","jobs take half a day or more,","and pay by the day.","","each week you pay $1200 for","your van, insurance and tools.","if your overdraft passes","$2000, the bank closes you."}},
 {"your focus",{"first, pick your focus: the","kind of work you want to be","known for.","","older-home repairs, new","installs, or emergency","call-outs.","","each offer shows its type.","it's up to you to decide","what fits."}},
 {"offers",{"each week, offers arrive.","each shows the days it needs","and the day rate.","","x: yes. take the job.","o: no. turn it down.","up: redirect. a polite no,","with someone else's name to","give them. (o is z or c)"}},
 {"too much work",{"book more days than you have,","and the extra work is rushed:","it isn't paid, and you refund","half its value.","","it also costs energy and","reputation. low energy means","fewer days next week. a","lighter week lets you rest."}},
 {"known for it",{"known for it: how strongly","people link you to your","focus. it brings better","offers and better rates.","","every job teaches people what","you do. so does every no.","","your rank at the end: from","apprentice to master."}},
}

function r10(x)
 return flr(x/10+0.5)*10
end

function f1(x)
 return flr(x*10+0.5)/10
end

function days(h)
 -- half-days to a days string
 local d=flr(h/2)
 if h%2==1 then
  if d==0 then return "half a day" end
  return d..".5 days"
 end
 if d==1 then return "1 day" end
 return d.." days"
end

function capeff()
 return max(4,cap0-flr((10-hh)/2.5))
end

function _init()
 scr="title"
 sel=0
end

function start_game()
 foc=sel
 wk=0
 cash=start_cash
 kk=3
 hh=8
 cr=0
 failed=false
 new_week()
end

function new_week()
 wk+=1
 used=0
 on_s=0
 off_s=0
 red_off=0
 new_cr=0
 earned=0
 refunds=0
 extras=0
 nyes=0
 nno=0
 make_offers()
 oi=1
 scr="offer"
end

function make_offers()
 offers={}
 local n=4+min(2,cr)
 for i=1,n do
  local on=(i>4) or rnd(1)<0.25+0.05*kk
  local ty=foc
  if not on then
   ty=(foc+1+flr(rnd(2)))%3
  end
  local s=1+flr(rnd(5))
  local r=0
  if on then
   r=r10(440+30*kk+rnd(60))
  elseif rnd(1)<0.35 then
   r=r10(620+rnd(140))
  else
   r=r10(360+rnd(120))
  end
  add(offers,{ty=ty,on=on,s=s,r=r,n=names[ty+1][1+flr(rnd(3))]})
 end
end

function decide(ch)
 local o=offers[oi]
 if ch=="yes" then
  nyes+=1
  local room=max(0,capeff()-used)
  local fit=min(o.s,room)
  local over=o.s-fit
  used+=o.s
  local fee=o.r*fit/2
  local pen=flr(o.r*over/2*pay_pen+0.5)
  local ex=0
  if not o.on then
   ex=flr(o.r*o.s/2*off_cost+0.5)
  end
  earned+=fee
  refunds+=pen
  extras+=ex
  cash+=fee-pen-ex
  if o.on then
   on_s+=o.s
  else
   off_s+=o.s
  end
 elseif ch=="red" then
  new_cr+=1
  if not o.on then red_off+=1 end
 else
  nno+=1
 end
 oi+=1
 if oi>#offers then
  close_week()
 end
end

function close_week()
 pk=kk
 ph=hh
 wcap=capeff()
 wov=max(0,used-wcap)
 wused=used
 cash-=overhead
 if wov>0 then
  hh-=wov
 elseif used<=0.8*wcap then
  hh+=1
 end
 hh=mid(0,hh,10)
 kk=mid(0,kk+0.25*on_s-0.25*off_s+0.25*red_off-0.25*wov,10)
 cr=new_cr
 if cash<overdraft then failed=true end
 scr="wrap"
end

function score()
 return flr(cash+350*kk+120*hh)
end

function rank()
 if failed then return "out of business" end
 local s=score()
 if s<8000 then return "apprentice" end
 if s<13000 then return "tradesman" end
 if s<19000 then return "craftsman" end
 return "master"
end

function _update()
 if scr=="title" then
  if btnp(5) then
   scr="how"
   hpg=1
  end
 elseif scr=="how" then
  if btnp(4) and hpg>1 then hpg-=1 end
  if btnp(5) then
   if hpg<#how_pages then hpg+=1 else scr="focus" end
  end
 elseif scr=="focus" then
  if btnp(2) then sel=(sel+2)%3 end
  if btnp(3) then sel=(sel+1)%3 end
  if btnp(5) then start_game() end
 elseif scr=="offer" then
  if btnp(5) then decide("yes")
  elseif btnp(4) then decide("no")
  elseif btnp(2) then decide("red")
  end
 elseif scr=="wrap" then
  if btnp(5) then
   if failed or wk>=weeks then
    scr="end"
   else
    new_week()
   end
  end
 elseif scr=="end" then
  if btnp(5) then
   scr="deb"
   pg=1
  end
 elseif scr=="deb" then
  if btnp(5) then
   if pg<3 then
    pg+=1
   else
    scr="title"
   end
  end
 end
end

function bar(x,y,w,v,c)
 rect(x,y,x+w,y+4,7)
 local fw=flr((w-2)*v/10)
 if fw>0 then rectfill(x+1,y+1,x+fw,y+3,c) end
end

function _draw()
 cls(1)
 if scr=="title" then
  draw_title()
 elseif scr=="how" then
  draw_how()
 elseif scr=="focus" then
  draw_focus()
 elseif scr=="offer" then
  draw_offer()
 elseif scr=="wrap" then
  draw_wrap()
 elseif scr=="end" then
  draw_end()
 else
  draw_deb()
 end
end

function draw_title()
 print("yes machine",42,30,7)
 print("a game about",38,44,6)
 print("the power of no",32,52,6)
 print("press x",48,100,10)
end

function draw_how()
 local p=how_pages[hpg]
 print("how to play "..hpg.."/"..#how_pages,2,2,10)
 print(p[1],2,12,12)
 for i=1,#p[2] do
  print(p[2][i],2,14+i*8,7)
 end
 if hpg>1 then print("o: back",2,120,5) end
 if hpg<#how_pages then
  print("x: next",96,120,10)
 else
  print("x: start",92,120,10)
 end
end

function draw_focus()
 print("pick your focus",2,2,10)
 print("what do you want to be",2,14,6)
 print("known for?",2,22,6)
 for i=0,2 do
  local c=5
  local m="  "
  if i==sel then c=7 m="> " end
  print(m..types[i+1],8,44+i*12,c)
 end
 print("up/down to choose, x to start",2,116,6)
end

function draw_offer()
 local o=offers[oi]
 print("week "..wk.."/"..weeks,2,2,6)
 local cc=11
 if cash<0 then cc=8 end
 print("cash $"..flr(cash),68,2,cc)
 print("focus: "..types[foc+1],2,10,7)
 print("known",2,20,6)
 bar(34,19,58,kk,10)
 print(f1(kk),96,20,10)
 print("energy",2,28,6)
 bar(34,27,58,hh,12)
 print(f1(hh),96,28,12)
 print("booked",2,36,6)
 bar(34,35,58,min(10,used*10/capeff()),9)
 local bc=7
 if used>capeff() then bc=8 end
 print((used/2).."/"..(capeff()/2).." d",96,36,bc)
 print("offer "..oi.."/"..#offers,2,50,5)
 print(o.n,2,60,7)
 print(types[o.ty+1],2,68,6)
 print(days(o.s).." at $"..o.r.."/day",2,80,10)
 print("= $"..flr(o.r*o.s/2),2,88,10)
 print("x yes   o no   up redirect",2,116,12)
end

function draw_wrap()
 print("end of week "..wk,2,2,7)
 local c=7
 if wov>0 then c=8 end
 local t="booked "..(wused/2).." of "..(wcap/2).." days"
 print(t,2,12,c)
 if wov>0 then print(" "..(wov/2).." over",#t*4+2,12,8) end
 print("jobs paid      +$"..flr(earned),2,22,11)
 local y=30
 if refunds>0 then
  print("rushed refunds -$"..refunds,2,y,8)
  y+=8
 end
 if extras>0 then
  print("tools & parts  -$"..extras,2,y,8)
  y+=8
 end
 print("van, ins, tools-$"..overhead,2,y,8)
 y+=8
 local cc=11
 if cash<0 then cc=8 end
 print("cash now $"..flr(cash),2,y+2,cc)
 y+=14
 local dk=kk-pk
 local s="+"
 if dk<0 then s="" end
 print("known "..f1(pk).." > "..f1(kk).." ("..s..f1(dk)..")",2,y,10)
 y+=8
 local dh=hh-ph
 s="+"
 if dh<0 then s="" end
 print("energy "..f1(ph).." > "..f1(hh).." ("..s..f1(dh)..")",2,y,12)
 y+=12
 -- one line on why
 local m1,m2="",""
 if failed then
  m1="the bank called in your"
  m2="overdraft. out of business."
 elseif wov>0 then
  m1="you booked more than you had."
  m2="rushed work, and people saw."
 elseif off_s>on_s then
  m1="most of your work this week"
  m2="wasn't what you chose to be."
 elseif cr>0 then
  m1="your redirects may bring"
  m2="good work back next week."
 elseif dh>0 then
  m1="a lighter week. you rested."
 else
  m1="a full, focused week."
 end
 print(m1,2,y,6)
 print(m2,2,y+8,6)
 print("press x",2,120,10)
end

function draw_end()
 print("results",2,2,7)
 print("rank: "..rank(),2,12,10)
 print("cash $"..flr(cash),2,26,11)
 print("known for it "..f1(kk).."/10",2,34,10)
 print("energy "..f1(hh).."/10",2,42,12)
 if not failed then
  print("score "..score(),2,52,7)
  print("cash + 350 x known",2,60,5)
  print("+ 120 x energy",2,66,5)
 else
  print("closed in week "..wk,2,52,8)
 end
 if kk>=8 then
  print("people know what you are for.",2,80,6)
 elseif kk<=4 then
  print("your name drifted away from",2,80,6)
  print("your focus.",2,88,6)
 else
  print("you are partly known for it.",2,80,6)
 end
 print("press x",2,120,10)
end

function draw_deb()
 if pg==1 then
  print("how others did",2,2,10)
  print("in about 1,000 test games:",2,12,6)
  print("yes to everything: half go",2,24,7)
  print("out of business.",2,32,7)
  print("yes to whatever fits: about",2,44,7)
  print("10,000, tradesman.",2,52,7)
  print("chase the best pay: about",2,64,7)
  print("9,000, and 1 in 8 go bust.",2,72,7)
  print("focus, and redirect the rest:",2,84,7)
  print("about 19,000, master.",2,92,7)
  print("press x",2,120,10)
 elseif pg==2 then
  print("debrief",2,2,10)
  print("1. what did we expect?",2,12,7)
  print("2. what actually happened?",2,20,7)
  print("3. why the gap?",2,28,7)
  print("4. what do we change?",2,36,7)
  print("5. what does this game get",2,44,7)
  print("   wrong about real life?",2,52,7)
  print("here the offers come from a",2,64,5)
  print("short list. real life is",2,72,5)
  print("messier, and a no can cost",2,80,5)
  print("relationships.",2,88,5)
  print("press x",2,120,10)
 else
  print("take it home",2,2,10)
  print("write down three things you",2,14,7)
  print("will say no to this month,",2,22,7)
  print("and the words you would use",2,30,7)
  print("for each one.",2,38,7)
  print("then say each one out",2,50,7)
  print("loud, once.",2,58,7)
  print("press x to play again",2,120,10)
 end
end
