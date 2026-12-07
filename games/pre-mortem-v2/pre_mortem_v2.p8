pico-8 cartridge // http://www.pico-8.com
version 41
__lua__
-- pre-mortem v2 (beta)
-- a micro-game about imagining
-- failure before it happens.
-- my strategy squad, episode 7
-- the pre-mortem is gary klein's
-- technique
-- new in v2: title screen, a
-- step tracker, clearer help with
-- a worked example, cash shown
-- for every choice, the launch
-- week by week, a comparison
-- with launching blind, and back
-- (o) on every screen. pause menu:
-- how to play, title screen.
-- code written with claude, an ai
-- assistant, and edited and tested
-- by andrew david roberts
-- code: mit license
-- art, sound, text: cc by 4.0
-- the my strategy squad name and
-- logo are not covered

-- tuning: same numbers as the
-- browser version
weeks_n=8
start=100
fcast=20
inc=14
inc_sd=6
ramp=1
delay=14
prep_c=14
-- prepared dangers keep 30%
keep_pct=30
sp_below=40
sp_cost=15
pause_c=15
live_n=5
obv_n=2

names={"a key person leaves","cash runs short","customers don't come","a supplier lets you down","a rule changes","a rival copies you","a bad review spreads","you burn out"}
short={"key person","cash","customers","supplier","rule change","rival","review","burnout"}
szname={"small","medium","large"}
costs={25,40,60}
trips={0,70,50,30}
stepn={"look","prepare","tripwire","launch","results"}

function shuf(t)
 for i=#t,2,-1 do
  local j=1+flr(rnd(i))
  t[i],t[j]=t[j],t[i]
 end
end

function gauss()
 local u=0
 for i=1,6 do u+=rnd(1) end
 return (u-3)*1.4142
end

function money(v)
 if v<0 then return "-$"..(-v) end
 return "$"..v
end

function forecast()
 return start+fcast*weeks_n
end

function cut(r)
 return flr(r.cost*keep_pct/100+0.5)
end

function trip_ok(t)
 return t==0 or t<cash_after()
end

function _init()
 scr="title"
 tsel=1
 game=false
 menuitem(1,"how to play",open_how)
 menuitem(2,"title screen",function() scr="title" tsel=1 end)
end

function open_how()
 if scr!="how" then ret=scr end
 hpg=1
 scr="how"
end

function new_game()
 local ids={1,2,3,4,5,6,7,8}
 shuf(ids)
 rk={}
 for i=1,live_n do
  local r=rnd(1)
  local sz=1
  if r>=0.3 then sz=2 end
  if r>=0.7 then sz=3 end
  add(rk,{id=ids[i],sz=sz,cost=costs[sz],week=2+flr(rnd(7)),obv=false,prep=false,hit=false,dmg=0})
 end
 local ix={1,2,3,4,5}
 shuf(ix)
 for i=1,obv_n do rk[ix[i]].obv=true end
 incs={}
 for w=1,weeks_n do
  add(incs,max(0,flr(inc+gauss()*inc_sd+0.5)))
 end
 pm=false
 seen_all=false
 trip=0
 sel=1
 game=true
 scr="brief"
end

function make_vis()
 vis={}
 for i=1,#rk do
  if pm or rk[i].obv then add(vis,i) end
 end
end

function cash_after()
 local c=start
 if pm then c-=delay end
 for i in all(vis) do
  if rk[i].prep then c-=prep_c end
 end
 return c
end

-- launching blind: same dangers,
-- no pre-mortem, no preparing,
-- no tripwire
function blind_cash()
 local c=start
 for w=1,weeks_n do
  c+=incs[w]+flr(ramp*(w-1)+0.5)
  for r in all(rk) do
   if r.week==w then c-=r.cost end
  end
  if c<sp_below then c-=sp_cost end
 end
 return c
end

function run_it()
 cash=cash_after()
 for r in all(rk) do
  r.hit=false
  r.dmg=0
 end
 log={}
 stopped=false
 stop_w=0
 for w=1,weeks_n do
  local ic=incs[w]+flr(ramp*(w-1)+0.5)
  local dmg=0
  local nh=0
  local txt=""
  local blind_hit=false
  for r in all(rk) do
   if r.week==w then
    local d=r.cost
    if r.prep then d=cut(r) end
    r.hit=true
    r.dmg=d
    dmg+=d
    nh+=1
    if not (pm or r.obv) then blind_hit=true end
    if nh==1 then
     txt="-"..d.." "..short[r.id]
     if r.prep then txt=txt.."*" end
    else
     txt=nh.." hits -"..dmg
    end
   end
  end
  cash+=ic-dmg
  local sp=false
  if cash<sp_below then
   cash-=sp_cost
   sp=true
  end
  local tr=false
  if trip>0 and cash<=trip then
   tr=true
   cash-=pause_c
  end
  if txt=="" then
   if sp then txt="spiral -"..sp_cost end
  end
  add(log,{w=w,ic=ic,txt=txt,cash=cash,tr=tr,sp=sp,nev=blind_hit})
  if tr then
   stopped=true
   stop_w=w
   break
  end
 end
 shown=0
 blind=blind_cash()
end

-- input --------------------------
function _update()
 local x=btnp(5)
 local o=btnp(4)
 local up=btnp(2)
 local dn=btnp(3)
 if scr=="title" then
  local n=2
  if game then n=3 end
  if up then tsel=(tsel+n-2)%n+1 end
  if dn then tsel=tsel%n+1 end
  if x then
   if tsel==1 then
    new_game()
   elseif tsel==2 then
    open_how()
   else
    scr=resume_scr or "brief"
   end
  end
 elseif scr=="how" then
  if o or btnp(0) then
   if hpg>1 then hpg-=1 else scr=ret end
  elseif x or btnp(1) then
   if hpg<5 then hpg+=1 else scr=ret end
  end
 elseif scr=="brief" then
  if up or dn then sel=3-sel end
  if seen_all then sel=2 end
  if o then scr="title" tsel=1 end
  if x then
   if sel==2 then
    if not pm then
     for r in all(rk) do r.prep=false end
    end
    pm=true
    seen_all=true
   else
    pm=false
    for r in all(rk) do r.prep=false end
   end
   make_vis()
   sel=1
   scr="risks"
  end
 elseif scr=="risks" then
  local n=#vis+1
  if up then sel=(sel+n-2)%n+1 end
  if dn then sel=sel%n+1 end
  if o then
   if pm then sel=2 else sel=1 end
   scr="brief"
  end
  if x then
   if sel<=#vis then
    local r=rk[vis[sel]]
    r.prep=not r.prep
   else
    sel=1
    scr="trip"
   end
  end
 elseif scr=="trip" then
  if up then sel=(sel+2)%4+1 end
  if dn then sel=sel%4+1 end
  if o then
   sel=#vis+1
   scr="risks"
  end
  if x and trip_ok(trips[sel]) then
   trip=trips[sel]
   run_it()
   scr="run"
  end
 elseif scr=="run" then
  if shown<#log then
   if x then shown+=1 end
   if btnp(1) then shown=#log end
  else
   if x then scr="res" end
  end
 elseif scr=="res" then
  if x then
   scr="deb"
   pg=1
  end
  if o then scr="run" end
 elseif scr=="deb" then
  if x then
   if pg==1 then pg=2 else new_game() end
  end
  if o then
   if pg==2 then pg=1 else scr="res" end
  end
 end
 if scr!="title" and scr!="how" then resume_scr=scr end
end

-- drawing ------------------------
function _draw()
 cls(1)
 if scr=="title" then draw_title()
 elseif scr=="how" then draw_how()
 elseif scr=="brief" then draw_brief()
 elseif scr=="risks" then draw_risks()
 elseif scr=="trip" then draw_trip()
 elseif scr=="run" then draw_run()
 elseif scr=="res" then draw_res()
 else draw_deb() end
end

function steps(n)
 for i=1,5 do
  local c=5
  if i<n then c=11 end
  if i==n then c=10 end
  rect(2+(i-1)*9,2,8+(i-1)*9,8,c)
  print(i,4+(i-1)*9,3,c)
 end
 print(stepn[n],50,3,10)
end

function hint(t)
 rectfill(0,120,127,127,0)
 print(t,2,121,12)
end

function draw_title()
 rectfill(48,14,53,19,12)
 rectfill(56,14,61,19,14)
 rectfill(64,14,69,19,9)
 rectfill(72,14,77,19,8)
 print("a my strategy squad game",16,26,6)
 print("\^w\^tpre-mortem",24,38,12)
 print("imagine it failed.",28,54,7)
 print("then ask why.",38,62,7)
 print("version 2 (beta)",32,72,5)
 local opts={"start a new launch","how to play"}
 if game then add(opts,"back to your launch") end
 for i=1,#opts do
  local c=5
  local m=" "
  if i==tsel then
   c=7
   m=">"
  end
  print(m.." "..opts[i],24,82+(i-1)*8,c)
 end
 print("free from my strategy squad",10,108,13)
 print("play.mystrategysquad.com",16,115,13)
 hint("up/down, x: choose")
end

function draw_how()
 print("how to play "..hpg.."/5",2,2,10)
 if hpg==1 then
  print("the story",2,14,12)
  print("you're launching a new",2,24,7)
  print("service. you have $"..start..".",2,32,7)
  print("it brings in about $"..inc.." a",2,40,7)
  print("week, a little more each week.",2,48,7)
  print("the game lasts "..weeks_n.." weeks.",2,56,7)
  print("aim: end with the most cash.",2,64,7)
  print("the forecast says $"..forecast()..".",2,78,6)
  print("that's the hopeful guess, if",2,86,6)
  print("nothing goes wrong. something",2,94,6)
  print("will.",2,102,6)
 elseif hpg==2 then
  print("the dangers",2,14,12)
  print(live_n.." things will go wrong:",2,24,7)
  print("a key person leaves, a",2,32,7)
  print("supplier lets you down...",2,40,7)
  print("each hits in a set week and",2,48,7)
  print("takes money:",2,56,7)
  print("small $25, medium $40,",2,64,7)
  print("large $60.",2,72,7)
  print("at the start you can't see",2,86,6)
  print("them all.",2,94,6)
 elseif hpg==3 then
  print("your four steps",2,14,12)
  print("1 look: launch now (free, see",2,24,7)
  print("  "..obv_n.." dangers) or run a pre-",2,32,7)
  print("  mortem ($"..delay..", see all "..live_n..").",2,40,7)
  print("2 prepare: pay $"..prep_c.." so a",2,50,7)
  print("  danger hurts 70% less.",2,58,7)
  print("3 tripwire: a cash level that",2,68,7)
  print("  means stop and rethink.",2,76,7)
  print("4 launch: play the "..weeks_n.." weeks.",2,86,7)
  print("pre-mortem: imagine it's a",2,98,6)
  print("year on and it failed. why?",2,106,6)
 elseif hpg==4 then
  print("a worked example",2,14,12)
  print("you see: a supplier lets you",2,24,7)
  print("down. large, $60, week 5.",2,32,7)
  print("prepare: pay $"..prep_c.." now.",2,44,11)
  print("in week 5 it costs $18, not",2,52,11)
  print("$60. you save $28 overall.",2,60,11)
  print("don't prepare: week 5 takes",2,72,8)
  print("$60. if that drops you below",2,80,8)
  print("$"..sp_below..", the debt spiral takes",2,88,8)
  print("$"..sp_cost.." more.",2,96,8)
 else
  print("tripwire and debt spiral",2,14,12)
  print("tripwire: if cash falls to",2,24,7)
  print("your line, the launch stops.",2,32,7)
  print("stopping costs $"..pause_c..", but",2,40,7)
  print("nothing else can hit you.",2,48,7)
  print("debt spiral: any week cash",2,60,7)
  print("ends below $"..sp_below..", you borrow",2,68,7)
  print("and lose $"..sp_cost.." more.",2,76,7)
  print("no single right answer. the",2,90,6)
  print("results compare your plan",2,98,6)
  print("with launching blind.",2,106,6)
 end
 if hpg<5 then hint("x: next  o: back") else hint("x: done  o: back") end
end

function draw_brief()
 steps(1)
 print("your launch",2,14,10)
 print("cash $"..start..", "..weeks_n.." weeks.",2,24,7)
 print("forecast: $"..forecast()..".",2,32,7)
 print(live_n.." things will go wrong. you",2,42,6)
 print("can only see some of them.",2,50,6)
 print("now: choose how much to look.",2,62,9)
 local c1=5
 local c2=5
 local m1=" "
 local m2=" "
 if sel==1 then
  c1=7
  m1=">"
 else
  c2=7
  m2=">"
 end
 if seen_all then c1=2 end
 print(m1.." launch now (free)",4,74,c1)
 if seen_all then
  print("you can't unsee it now.",14,82,2)
 else
  print("see the "..obv_n.." obvious dangers",14,82,5)
 end
 print(m2.." pre-mortem (-$"..delay..")",4,92,c2)
 print("see all "..live_n.." dangers first",14,100,5)
 hint("up/down  x: choose  o: back")
end

function draw_risks()
 steps(2)
 if pm then
  print("a year on. it failed. why?",2,12,10)
 else
  print("the dangers you can see",2,12,10)
 end
 local ca=cash_after()
 local cc=11
 if ca<sp_below then cc=8 end
 print("cash at launch: "..money(ca),2,20,cc)
 for k=1,#vis do
  local r=rk[vis[k]]
  local y=30+(k-1)*15
  local c=5
  if k==sel then c=7 end
  local mk="[ ]"
  if r.prep then mk="[x]" end
  print(mk.." "..names[r.id],2,y,c)
  local t=szname[r.sz].." $"..r.cost.." wk"..r.week
  if r.prep then
   print(t.." now $"..cut(r),18,y+7,11)
  else
   print(t.." (prep: $"..cut(r)..")",18,y+7,6)
  end
 end
 local ny=32+#vis*15
 local c=5
 local m=" "
 if sel==#vis+1 then
  c=10
  m=">"
 end
 print(m.." next: set your tripwire",2,ny,c)
 if not pm then
  print((live_n-obv_n).." more dangers are hidden.",2,ny+10,13)
 end
 hint("x: prepare $"..prep_c.."/undo  o: back")
end

function draw_trip()
 steps(3)
 print("set your tripwire",2,12,10)
 print("if cash falls to your line,",2,22,7)
 print("the launch stops (-$"..pause_c..").",2,30,7)
 print("nothing else can hit you.",2,38,6)
 for k=1,4 do
  local c=5
  local m=" "
  if k==sel then
   c=7
   m=">"
  end
  local t="no tripwire"
  if trips[k]>0 then t="stop at $"..trips[k] end
  if not trip_ok(trips[k]) then
   t=t.." (too high)"
   c=2
   if k==sel then c=13 end
  end
  print(m.." "..t,6,50+(k-1)*10,c)
 end
 print("you launch with "..money(cash_after())..".",2,94,6)
 print("now: pick one. x launches.",2,104,9)
 hint("up/down  x: launch  o: back")
end

function draw_run()
 steps(4)
 local c=cash_after()
 if shown>0 then c=log[shown].cash end
 local cc=11
 if c<sp_below then cc=8 end
 print("week "..shown.."/"..weeks_n.."  cash "..money(c),2,12,cc)
 local w=mid(0,flr(c/forecast()*123),123)
 rect(2,20,125,24,5)
 if w>0 then rectfill(2,20,2+w,24,cc) end
 for i=1,shown do
  local l=log[i]
  local y=28+(i-1)*9
  print("w"..l.w,2,y,6)
  print("+"..l.ic,16,y,11)
  local tc=8
  if l.txt=="" then tc=5 end
  if l.tr then tc=12 end
  local t=l.txt
  if t=="" then t="quiet week" end
  if l.tr then t="tripwire!" end
  if l.nev and not l.tr then tc=14 end
  print(t,34,y,tc)
  local c2=7
  if l.cash<sp_below then c2=8 end
  print(money(l.cash),100,y,c2)
 end
 if shown<#log then
  hint("x: play week "..(shown+1).."  right: all")
 else
  if stopped then
   print("tripwire stopped it, week "..stop_w,2,104,12)
  end
  print("* prepared  pink: never seen",2,112,5)
  hint("x: see results")
 end
end

function status(r)
 local seen=pm or r.obv
 if not seen then
  if r.hit then return "not seen, hit",8 end
  return "not seen",5
 end
 if r.hit then
  if r.prep then return "prepared, hit less",11 end
  return "unprepared, hit",8
 end
 if stopped and r.week>stop_w then return "stopped first",6 end
 return "seen",6
end

function draw_res()
 steps(5)
 print("forecast $"..forecast()..".",2,12,10)
 local c=11
 if cash<0 then c=8 end
 print("you ended with "..money(cash),2,20,c)
 print("launching blind: "..money(blind),2,30,6)
 local d=cash-blind
 if d>0 then
  print("your plan was worth "..money(d)..".",2,38,11)
 elseif d<0 then
  print("blind did "..money(-d).." better:",2,38,8)
  print("luck, this time.",2,46,8)
 else
  print("it came out the same.",2,38,6)
 end
 print("what was hiding:",2,56,12)
 for i=1,#rk do
  local r=rk[i]
  local s,sc=status(r)
  print(short[r.id]..": "..s,2,64+(i-1)*8,sc)
 end
 hint("x: debrief  o: back")
end

function draw_deb()
 if pg==1 then
  print("debrief",2,2,10)
  print("1. what did we expect?",2,12,7)
  print("2. what actually happened?",2,20,7)
  print("3. why the gap?",2,28,7)
  print("4. what do we change?",2,36,7)
  print("5. what does this game get",2,44,7)
  print("   wrong about real life?",2,52,7)
  print("and: did your tripwire help,",2,62,6)
  print("or stop you too early?",2,70,6)
  print("here the dangers come from a",2,82,5)
  print("list of eight. in real life,",2,90,5)
  print("a pre-mortem surfaces more,",2,98,5)
  print("not everything.",2,106,5)
  hint("x: next  o: back")
 else
  print("take it home",2,2,10)
  print("pick your next big commitment.",2,14,7)
  print("imagine it failed a year on.",2,22,7)
  print("write five reasons. prepare",2,30,7)
  print("for the biggest. then write",2,38,7)
  print("one tripwire: a number, a",2,46,7)
  print("date, and what you'll do.",2,54,7)
  print("size it up.",2,70,12)
  hint("x: play again  o: back")
 end
end
