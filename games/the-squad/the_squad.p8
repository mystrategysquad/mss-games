pico-8 cartridge // http://www.pico-8.com
version 41
__lua__
-- the squad (v1.1)
-- a micro-game about asking the
-- right people before a big call.
-- my strategy squad, episode 9:
-- before the big call
-- code written with claude, an ai
-- assistant, and edited and tested
-- by andrew david roberts
-- code: mit license
-- art, sound, text: cc by 4.0
-- the my strategy squad name and
-- logo are not covered

-- tuning: same numbers as the
-- browser version
rounds_n=8
coffee0=10
per_dec=2
p_go_good=0.8
p_go_bad=0.6
pay_gg=100
pay_gn=-30
pay_bg=-100
pay_bn=20

-- c = face colour
advs={
 {n="pat",r="always upbeat",c=9},
 {n="dee",r="always careful",c=12},
 {n="clive",r="blunt and fair",c=13},
 {n="lee",r="the accountant",c=11}
}

-- what each adviser says when
-- you buy them a coffee
thanks={
 "pat: ooh, two sugars please!",
 "dee: decaf, thank you.",
 "clive: black. let's talk.",
 "lee: i'll get a receipt."
}

-- {title, area, detail lines}
decs={
 {"take a bank loan","money",{
  "the bank offers $50k to buy",
  "stock before the busy season.",
  "repayments start next month,",
  "busy or not."}},
 {"buy the bigger press","money",{
  "your old press can't keep up.",
  "the new one doubles output,",
  "but costs a year's profit",
  "up front."}},
 {"raise your prices","money",{
  "no price rise in three years,",
  "and your costs are up. 10%",
  "more would fix your margins,",
  "if customers stay."}},
 {"pay for a big ad push","money",{
  "an agency pitches a $20k",
  "campaign: radio, buses and",
  "online. they promise 'big",
  "reach'. no numbers yet."}},
 {"hire a manager","people",{
  "you work 70-hour weeks. a",
  "manager would free you up,",
  "but costs $60k a year, and",
  "you've never managed one."}},
 {"promote your best worker","people",{
  "sam is your best on the floor.",
  "promoting sam leaves a gap",
  "there, and sam has never led",
  "anyone."}},
 {"bring on a partner","people",{
  "a friend offers $40k for a",
  "third of the business, plus",
  "contacts. you'd share every",
  "big call from now on."}},
 {"let a difficult client go","people",{
  "your biggest client pays late",
  "and changes every order. the",
  "team is worn out. they're 30%",
  "of your sales."}},
 {"open a second site","market",{
  "a shop across town is free.",
  "twice the customers, if they",
  "come. you'd split your time",
  "and your best staff."}},
 {"launch a new service","market",{
  "customers keep asking for",
  "repairs, not just sales. it",
  "needs tools, training and a",
  "few months to pay off."}},
 {"open in the next town","market",{
  "no one there does what you",
  "do. twice the customers, but",
  "nobody there knows your name",
  "yet."}},
 {"sign the long lease","rules",{
  "the landlord offers 20% off",
  "the rent if you sign for ten",
  "years instead of two. you",
  "can't leave early."}},
 {"take the grant with strings","rules",{
  "a funder offers $40k, but",
  "only for a new program you'd",
  "have to staff, with reports",
  "every month."}},
 {"change your legal setup","rules",{
  "your accountant says a new",
  "company setup would cut tax.",
  "it means fees, paperwork and",
  "six months of changeover."}}
}

-- plain-english how-to-play pages
-- (keep in step with the tuning)
how_pages={
 {"why ask?",{"your gut leans towards the","optimistic. it likes the good","version of every plan.","","a first instinct is a quick","read, not a size-up.","","before a big call, you need a","squad: people who'll check","you, so you have something","to stand behind."}},
 {"the goal",{"8 big decisions arrive. each","is secretly a good idea or a","bad one.","","you decide: go or no-go.","you get a first instinct, but","it's only a quick read."}},
 {"your advisers",{"4 advisers can give a second","opinion: go or no.","","pat: always upbeat","dee: always careful","clive: blunt and fair","lee: the accountant","","watch their records, not","their labels."}},
 {"coffee",{"asking an adviser costs one","coffee. you have 10 for the","whole game. ask up to 2","advisers on each decision.","","each adviser's record shows","how often they were right, as","right/asked. it builds as you","play."}},
 {"scoring and controls",{"good idea, go:     +$100","good idea, no-go:  -$30","bad idea, go:      -$100","bad idea, no-go:   +$20","","your rank at the end: from","more training needed to elite.","","up/down: pick  x: buy coffee","left: no-go   right: go"}},
}

-- ranks by share of the best
-- possible score
ranks={
 {0,"more training","needed","the gut won. this time.",8},
 {0.35,"rookie","","a start. now ask better.",9},
 {0.65,"squad member","","you're asking the right",10},
 {0.9,"squad leader","","good calls, good company.",11},
 {9,"elite","","the right people, at the",12}
}
rank_line2={"","","people.","","right time."}

function shuf(t)
 for i=#t,2,-1 do
  local j=1+flr(rnd(i))
  t[i],t[j]=t[j],t[i]
 end
end

function say(a,good,area)
 if a==1 then return rnd(1)<0.9 end
 if a==2 then return rnd(1)<0.2 end
 if a==3 then
  if rnd(1)<0.8 then return good end
  return not good
 end
 local acc=0.55
 if area=="money" then acc=0.9 end
 if rnd(1)<acc then return good end
 return not good
end

function money(v)
 if v<0 then return "-$"..(-v) end
 return "$"..v
end

function sgn(v)
 if v<0 then return "-$"..(-v) end
 return "+$"..v
end

function word(v)
 if v then return "go" end
 return "no"
end

-- a face: m=0 neutral, 1 smile,
-- 2 frown, 3 eyebrow raised
function face(x,y,c,m)
 circfill(x,y,4,c)
 pset(x-2,y-1,0)
 pset(x+1,y-1,0)
 if m==1 then
  pset(x-2,y+1,0)
  line(x-1,y+2,x+1,y+2,0)
  pset(x+2,y+1,0)
 elseif m==2 then
  line(x-1,y+1,x+1,y+1,0)
  pset(x-2,y+2,0)
  pset(x+2,y+2,0)
 else
  line(x-1,y+2,x+1,y+2,0)
 end
 if m==3 then line(x,y-3,x+2,y-4,0) end
end

-- a coffee cup, full or empty
function cup(x,y,full)
 local c=4
 if not full then c=5 end
 rectfill(x,y,x+3,y+4,c)
 pset(x+4,y+1,c)
 pset(x+4,y+3,c)
 line(x+5,y+2,x+5,y+2,c)
 if full then pset(x+1,y-2,6) pset(x+2,y-3,6) end
end

function _init()
 scr="title"
 sel=1
 pg=1
 tick=0
end

function new_game()
 local idx={}
 for i=1,#decs do
  add(idx,i)
 end
 shuf(idx)
 rounds={}
 for k=1,rounds_n do
  local d=decs[idx[k]]
  local good=rnd(1)<0.5
  local p=p_go_bad
  if good then p=p_go_good end
  add(rounds,{t=d[1],area=d[2],det=d[3],good=good,gut=(rnd(1)<p),asked={}})
 end
 ri=1
 coffee=coffee0
 nask=0
 total=0
 best_total=0
 rec_asked={0,0,0,0}
 rec_right={0,0,0,0}
 sel=1
 msg=""
 scr="brief"
end

function ask_adv(a)
 local r=rounds[ri]
 if r.asked[a]~=nil then
  msg="you've asked "..advs[a].n.."."
 elseif nask>=per_dec then
  msg="two opinions is the limit."
 elseif coffee<=0 then
  msg="no coffee left."
 else
  r.asked[a]=say(a,r.good,r.area)
  coffee-=1
  nask+=1
  msg=thanks[a]
 end
end

function decide(go)
 local r=rounds[ri]
 local pay=0
 local best=0
 if r.good then
  best=pay_gg
  if go then pay=pay_gg else pay=pay_gn end
 else
  best=pay_bn
  if go then pay=pay_bg else pay=pay_bn end
 end
 for a=1,4 do
  if r.asked[a]~=nil then
   rec_asked[a]+=1
   if r.asked[a]==r.good then rec_right[a]+=1 end
  end
 end
 total+=pay
 best_total+=best
 lastgo=go
 lastpay=pay
 lastbest=best
 scr="result"
end

function get_rank()
 local s=total/best_total
 for i=1,#ranks do
  if s<ranks[i][1] then return i end
 end
 return #ranks
end

function _update()
 tick+=1
 if scr=="title" then
  if btnp(5) then
   scr="how"
   hpg=1
  end
 elseif scr=="how" then
  if btnp(4) and hpg>1 then hpg-=1 end
  if btnp(5) then
   if hpg<#how_pages then hpg+=1 else new_game() end
  end
 elseif scr=="brief" then
  if btnp(5) then scr="round" end
 elseif scr=="round" then
  if btnp(2) then sel=(sel+2)%4+1 msg="" end
  if btnp(3) then sel=sel%4+1 msg="" end
  if btnp(5) then ask_adv(sel) end
  if btnp(0) then decide(false) end
  if btnp(1) then decide(true) end
 elseif scr=="result" then
  if btnp(5) then
   ri+=1
   nask=0
   sel=1
   msg=""
   if ri>rounds_n then
    scr="end"
   else
    scr="brief"
   end
  end
 elseif scr=="end" then
  if btnp(5) then scr="rank" end
 elseif scr=="rank" then
  if btnp(5) then scr="keep" end
 elseif scr=="keep" then
  if btnp(5) then
   scr="deb"
   pg=1
  end
 elseif scr=="deb" then
  if btnp(5) then
   if pg==1 then
    pg=2
   else
    scr="title"
   end
  end
 end
end

function _draw()
 cls(1)
 if scr=="title" then
  draw_title()
 elseif scr=="how" then
  draw_how()
 elseif scr=="brief" then
  draw_brief()
 elseif scr=="round" then
  draw_round()
 elseif scr=="result" then
  draw_result()
 elseif scr=="end" then
  draw_end()
 elseif scr=="rank" then
  draw_rank()
 elseif scr=="keep" then
  draw_keep()
 else
  draw_deb()
 end
end

function draw_title()
 print("\^w\^tthe squad",28,24,7)
 print("a game about asking the",18,44,6)
 print("right people first",30,52,6)
 for a=1,4 do
  face(34+(a-1)*20,72,advs[a].c,1)
 end
 if tick%30<20 then print("press x",50,100,10) end
end

function draw_how()
 local pg_=how_pages[hpg]
 print("how to play "..hpg.."/"..#how_pages,2,2,10)
 print(pg_[1],2,14,12)
 for i=1,#pg_[2] do
  print(pg_[2][i],2,16+i*8,7)
 end
 if hpg>1 then print("o: back",2,116,5) end
 if hpg<#how_pages then
  print("x: next",96,116,10)
 else
  print("x: start",92,116,10)
 end
end

function draw_brief()
 local r=rounds[ri]
 print("decision "..ri.."/"..rounds_n,2,2,6)
 print("score "..money(total),76,2,11)
 print(r.t,2,16,7)
 print("area: "..r.area,2,26,5)
 for i=1,#r.det do
  print(r.det[i],2,32+i*9,6)
 end
 print("go or no-go?",2,90,10)
 print("x: ask your squad",56,116,10)
end

function draw_round()
 local r=rounds[ri]
 print("decision "..ri.."/"..rounds_n,2,2,6)
 print("score "..money(total),76,2,11)
 print(r.t,2,12,7)
 print("area: "..r.area,2,20,5)
 print("first instinct: "..word(r.gut),2,30,10)
 print("(quick read)",78,30,5)
 for i=1,coffee0 do
  cup(2+(i-1)*9,42,i<=coffee)
 end
 for a=1,4 do
  local y=54+(a-1)*11
  local c=5
  if a==sel then
   c=7
   print(">",2,y,7)
  end
  face(12,y+2,advs[a].c,0)
  print(advs[a].n,20,y,c)
  print(rec_right[a].."/"..rec_asked[a],48,y,6)
  if r.asked[a]~=nil then
   local col=11
   if not r.asked[a] then col=8 end
   print("says "..word(r.asked[a]),72,y,col)
  end
 end
 if msg~="" then
  print(msg,2,100,9)
 else
  print(advs[sel].n..": "..advs[sel].r,2,100,6)
 end
 print("x coffee  left no  right go",2,110,12)
 print("numbers = right/asked so far",2,118,5)
end

-- mood and line for each adviser
-- after you decide
function react(a,r)
 local right=(lastpay==lastbest)
 if a==1 then
  if lastgo then return 1,"love it!" end
  return 2,"aw, come on!"
 elseif a==2 then
  if lastgo then return 2,"oh dear..." end
  return 1,"phew."
 elseif a==3 then
  if right then return 1,"good call." end
  return 3,"hm. really?"
 end
 if r.area~="money" then return 0,"not my area." end
 if right then return 1,"the sums agree." end
 return 2,"the sums don't."
end

function draw_result()
 local r=rounds[ri]
 print(r.t,2,2,7)
 local c=11
 local w="good"
 if not r.good then
  c=8
  w="bad"
 end
 print("it was a "..w.." idea.",2,12,c)
 local d="no-go"
 if lastgo then d="go" end
 print("you said "..d..".",2,20,7)
 local pc=11
 if lastpay<0 then pc=8 end
 print("payoff "..sgn(lastpay),2,30,pc)
 print("(best possible "..sgn(lastbest)..")",2,38,5)
 for a=1,4 do
  local y=48+(a-1)*17
  local m,l=react(a,r)
  face(6,y+4,advs[a].c,m)
  print(advs[a].n..": "..l,14,y,7)
  if r.asked[a]~=nil then
   local rt="wrong"
   local col=8
   if r.asked[a]==r.good then
    rt="right"
    col=11
   end
   print("said "..word(r.asked[a])..": "..rt,14,y+7,col)
  end
 end
 print("press x",96,118,10)
end

function draw_end()
 print("results",2,2,7)
 print("total "..money(total),2,12,10)
 print("best possible "..money(best_total),2,20,6)
 print("left on the table "..money(best_total-total),2,28,8)
 for a=1,4 do
  print(advs[a].n..": right "..rec_right[a].." of "..rec_asked[a].." asked",2,42+(a-1)*8,7)
 end
 print("who they really were:",2,76,6)
 print("pat: go 9 in 10, any truth",2,84,5)
 print("dee: no 8 in 10, any truth",2,92,5)
 print("clive: right 8 in 10",2,100,5)
 print("lee: 9 in 10 on money only",2,108,5)
 print("press x",96,118,10)
end

function cprint(s,y,c)
 print(s,64-#s*2,y,c)
end

function cbig(s,y,c)
 print("\^w\^t"..s,64-#s*4,y,c)
end

function draw_rank()
 local i=get_rank()
 local k=ranks[i]
 cprint("your rank",14,6)
 cbig(k[2],34,k[5])
 if k[3]~="" then cbig(k[3],50,k[5]) end
 for a=1,4 do
  local m=1
  if i<=2 then m=2 end
  face(34+(a-1)*20,78,advs[a].c,m)
 end
 cprint(k[4],94,7)
 cprint(rank_line2[i],102,7)
 local pct=flr(100*total/best_total)
 cprint(pct.."% of the best possible",112,5)
 print("press x",96,121,10)
end

function draw_keep()
 print("three things to keep",2,2,10)
 print("1. watch records, not labels.",2,20,7)
 print("   a label is a guess. a",2,28,6)
 print("   record is evidence.",2,36,6)
 print("2. a yes-man costs you.",2,52,7)
 print("   cheap agreement is the",2,60,6)
 print("   most expensive advice.",2,68,6)
 print("3. ask someone with nothing",2,84,7)
 print("   to gain, who'll disagree.",2,92,7)
 print("press x",96,118,10)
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
  print("here the advisers have fixed",2,66,5)
  print("personalities and a clear",2,74,5)
  print("record. in real life, people",2,82,5)
  print("change, and their record",2,90,5)
  print("takes time to see.",2,98,5)
  print("press x",96,118,10)
 else
  print("take it home",2,2,10)
  print("pick one big call this month.",2,14,7)
  print("ask someone with nothing to",2,22,7)
  print("gain, who will disagree.",2,30,7)
  print("write down what they said.",2,38,7)
  print("one more: who would you ask",2,56,6)
  print("in real life, someone with",2,64,6)
  print("nothing to gain who will",2,72,6)
  print("disagree?",2,80,6)
  print("press x to play again",2,116,10)
 end
end
