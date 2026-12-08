// Pre-Mortem v3: data and game model. My Strategy Squad.
// The pre-mortem is Gary Klein's technique (Harvard Business Review, September 2007).
// Code: MIT license. Data and text: CC BY 4.0. Remix it, and credit the source.
// Plain data first, so anyone can mod the dangers, the team and the numbers.
(function(root){
const PM = {};

// ---------- the business and the plan ----------
PM.C = {
  savings: 10000,        // the cafe's savings; also has to carry the cafe through slow months
  safeFloor: 7000,       // below this, the cafe can't cover its own slow months, so you borrow
  borrowCost: 150,       // cost of borrowing, each week cash ends below the safe floor
  weeks: 12,
  upfront: 1000,         // van deposit and packaging stock, paid at launch
  fixed: 520,            // van lease (220) and driver (300), every week the service runs
  margin: 8,             // what each order leaves after food, packaging and app fee ($14 average order)
  ramp: [40,80,120,150], // planned orders a week: weeks 1, 2, 3, then 4 onwards
  pmDelay: 520,          // a pre-mortem delays launch a week: lease and driver still paid
  monthDelay: 2080,      // delaying a month costs four weeks of lease and driver
  prepDays: 6,           // working days to get ready before launch
  monthPrepDays: 14,     // with a month's delay
  smaller: {target:0.6, fixed:0.65, cost:0.7}, // "launch smaller": three days a week, fewer offices
  // the outside view: what really happened to plans like this (in the game's world)
  demandMean: 0.97, demandSd: 0.08, demandMin: 0.7, demandMax: 1.15,
  dudChance: 0.15, dudDemand: 0.45, // sometimes the market just isn't there
  stopFee: 800,          // ending the van lease early
  hitScale: 0.55,        // tuning: scales every danger's damage
  fixScale: 0.45         // tuning: scales the cost of every backup and every act-now
};

PM.TEAM = {
  rosa:{name:"Rosa", role:"Head cook", line:"Twelve years in kitchens. Says little in meetings."},
  dev: {name:"Dev",  role:"Part-time driver", line:"Keen, new, and still looking for full-time work."},
  mei: {name:"Mei",  role:"Front of house", line:"Knows every regular by name, and what they really think."},
  tom: {name:"Tom",  role:"Bookkeeper, two days a week", line:"Careful with numbers. Doesn't like to rock the boat."},
  you: {name:"You",  role:"Owner", line:"It's your plan, and your savings."}
};

// Dangers. who: the people who know about it (none = nobody does).
// tact: 0 safe to say, 1 awkward (it questions the plan), 2 it's about you.
// p: how likely it is to be real in any one launch (the game deals it fresh each time).
// hit: [first week, last week] it can land. Effects (any of):
//   cost: one-off dollars; weekly: dollars a week from then on;
//   demand: orders multiplied from then on; temp: [multiplier, weeks] for a short spell; marginCut: dollars off every order from then on.
// backup: lining something up beforehand (cost, days, keep = share of the hit that still lands).
// redesign: a change to the plan (days, effects on the plan, keep = share of the hit that still lands).
// sign: the early warning a watcher sees a week ahead. act: acting on it then (cost, keep).
PM.DANGERS = [
 {id:"kitchen", who:["rosa"], tact:1, p:0.55, hit:[2,4], cost:300, demand:0.9,
  name:"The kitchen can't keep up",
  soft:"The lunch rush might get a bit tight with deliveries on top.",
  pm:"We couldn't do the lunch rush and the deliveries at once. Orders went out late, then they stopped coming.",
  backup:{text:"Add a second prep station", cost:400, days:1, keep:0.3},
  redesign:{text:"Close delivery orders at 11:00 and prep the night before", days:2, target:0.98, keep:0.15},
  sign:"Rosa: \"Tickets backed up again at noon. Two orders went out twenty minutes late.\"",
  act:{text:"Bring in a lunchtime kitchen hand", cost:600, keep:0.4}},
 {id:"cash", who:["tom"], tact:0, p:0.6, hit:[3,5], cost:900,
  name:"The money comes in too late",
  soft:"Might be worth watching how the payments line up.",
  pm:"The app paid us monthly. The suppliers wanted paying every week. We ran dry in week four.",
  backup:{text:"Agree fortnightly terms with your suppliers", cost:0, days:2, keep:0.2},
  redesign:{text:"Take orders on your own page instead of the app", days:2, target:0.92, marginAdd:0.5, keep:0, also:["fees"]},
  sign:"Tom: \"The app payout is a month behind the bills. We'll be short next week.\"",
  act:{text:"Ask the bank for a short-term facility", cost:250, keep:0.3}},
 {id:"polite", who:["mei"], tact:1, p:0.6, hit:[2,2], demand:0.6,
  name:"\"Yes, I'd order\" was politeness",
  soft:"I'm sure most of the regulars will give it a go.",
  pm:"The regulars said yes to be kind. Hardly any of them ordered. We built the whole plan on a polite answer.",
  backup:{text:"Two-week launch offer: free delivery", cost:400, days:1, keep:0.5},
  redesign:{text:"Sign up three office buildings first, with standing orders", days:2, target:0.95, keep:0.25, also:["rival"]},
  sign:"Mei: \"Hardly any regulars have ordered. They keep saying 'next week'.\"",
  act:{text:"Visit the offices with a tasting tray", cost:500, keep:0.6}},
 {id:"parking", who:["dev"], tact:0, p:0.5, hit:[2,4], weekly:90,
  name:"Parking fines every week",
  soft:"Parking can be a pain round the offices.",
  pm:"There was nowhere to stop. Two or three tickets a week, every week. It ate the profit.",
  backup:{text:"Buy loading permits for the three busiest streets", cost:450, days:1, keep:0.15},
  sign:"Dev: \"Second ticket this week. There's nowhere to stop outside the bank.\"",
  act:{text:"Buy the permits now, at the late rate", cost:600, keep:0.2}},
 {id:"driver", who:["dev"], tact:1, p:0.45, hit:[5,8], cost:900, temp:[0.5,1],
  name:"The driver leaves",
  soft:"Driving's going fine for me for now.",
  pm:"I left. I'd been looking for full-time work the whole time. Nobody else could drive the van.",
  backup:{text:"Train Mei to cover the driving", cost:350, days:1, keep:0.3},
  redesign:{text:"Offer Dev a three-month contract with a bonus", days:1, fixedAdd:15, keep:0.1},
  sign:"Dev: \"I've got an interview on Thursday. Just so you know.\"",
  act:{text:"Find and train a stand-in driver now", cost:500, keep:0.4}},
 {id:"burnout", who:["rosa","mei"], tact:2, p:0.55, hit:[6,9], cost:900, demand:0.92,
  name:"You burn out",
  soft:null,
  pm:"You covered every gap yourself: the counter, the van, the books at night. By week seven you were making mistakes, and we all saw it.",
  backup:{text:"Book two days off a month, with cover arranged", cost:300, days:1, keep:0.4},
  redesign:{text:"Hire a relief driver one day a week; you stop covering", days:1, fixedAdd:20, keep:0.15},
  sign:"Mei: \"You look done in. You were here till eleven again.\"",
  act:{text:"Take a week back from the van", cost:600, keep:0.4}},
 {id:"cold", who:["mei"], tact:0, p:0.5, hit:[3,6], demand:0.9,
  name:"Food arrives cold",
  soft:"We'll want to keep an eye on the hot food.",
  pm:"The soup arrived lukewarm. One review said so, and the office group chat did the rest.",
  backup:{text:"Insulated bags and a hot box for the van", cost:250, days:1, keep:0.2},
  sign:"Mei: \"Someone said the soup arrived lukewarm today.\"",
  act:{text:"Buy the hot box now and call the customer back", cost:450, keep:0.4}},
 {id:"rival", who:["dev"], tact:0, p:0.45, hit:[6,10], demand:0.88,
  name:"The café across the road copies you",
  soft:"I heard the place across the road might do something similar.",
  pm:"The place across the road started delivering in week eight, cheaper. Half our offices tried them.",
  backup:{text:"A loyalty card for delivery regulars", cost:200, days:1, keep:0.5},
  sign:"Dev: \"They've put a 'Delivery coming soon' sign up across the road.\"",
  act:{text:"Call every office and lock in a standing order", cost:400, keep:0.5}},
 {id:"packaging", who:["tom"], tact:0, p:0.4, hit:[5,8], cost:900,
  name:"The packaging rules change",
  soft:"There was a council letter about packaging. Probably nothing.",
  pm:"The council's packaging rules changed. We had a storeroom full of boxes we couldn't use.",
  backup:{text:"Buy the compliant packaging now", cost:350, days:1, keep:0.1},
  sign:"Tom: \"The council letter's arrived. The new packaging rules start next month.\"",
  act:{text:"Switch suppliers at short notice", cost:600, keep:0.3}},
 {id:"supplier", who:["rosa"], tact:0, p:0.45, hit:[2,10], cost:500,
  name:"The supplier misses deliveries",
  soft:"The veg supplier's been a bit hit and miss lately.",
  pm:"Our supplier missed two drops in the same week. No soup, no salads, no lunches.",
  backup:{text:"Open a second supplier account", cost:200, days:1, keep:0.2},
  sign:"Rosa: \"The veg came late twice this week.\"",
  act:{text:"Buy from the cash-and-carry for a week", cost:300, keep:0.4}},
 {id:"fees", who:["tom"], tact:0, p:0.5, hit:[2,2], marginCut:1.5,
  name:"The app takes more than planned",
  soft:"The app's fees look a bit higher than we budgeted.",
  pm:"The app's fees and promotions took far more than we budgeted. Every order was worth less than we thought.",
  backup:{text:"Negotiate a lower commission", cost:0, days:1, keep:0.5},
  sign:"Tom: \"First statement's in. The fees are well over what we planned.\"",
  act:{text:"Push customers to order by phone", cost:150, keep:0.6}},
 // Dangers nobody on the team knows about. A pre-mortem sometimes imagines them anyway.
 {id:"roadworks", who:[], tact:0, p:0.3, hit:[4,10], temp:[0.5,2],
  name:"Roadworks close the street",
  pm:"They dug up the high street for a fortnight. The van couldn't get near the offices.",
  backup:{text:"Agree a pickup point with each office", cost:150, days:1, keep:0.3},
  sign:"Dev: \"There are council notices on the lamp posts about roadworks.\"",
  act:{text:"Set up a pickup point at short notice", cost:200, keep:0.4}},
 {id:"van", who:[], tact:0, p:0.35, hit:[3,11], cost:700,
  name:"The van breaks down",
  pm:"The van broke down on a Monday and it took four days to fix.",
  backup:{text:"Add roadside cover to the lease", cost:180, days:0, keep:0.3},
  sign:"Dev: \"The van's making a noise when it brakes.\"",
  act:{text:"Get the van seen to now", cost:250, keep:0.3}},
 {id:"inspection", who:[], tact:0, p:0.25, hit:[4,10], cost:600, temp:[0.7,1],
  name:"A food-safety inspection on deliveries",
  pm:"An inspector checked our delivery temperatures. We had no records, so we stopped for a week.",
  backup:{text:"Probe thermometers and a temperature log", cost:120, days:0, keep:0.1},
  sign:"Rosa: \"The inspector's been round the place next door.\"",
  act:{text:"Start a temperature log straight away", cost:150, keep:0.2}}
];
PM.byId = Object.fromEntries(PM.DANGERS.map(d=>[d.id,d]));
PM.fixCost = c=>Math.round(c*PM.C.fixScale/10)*10;
PM.hitSize = d=>{const H=PM.C.hitScale;return {cost:Math.round((d.cost||0)*H/10)*10, weekly:Math.round((d.weekly||0)*H/10)*10, demand:d.demand?Math.round((1-d.demand)*H*100):0, temp:d.temp?[Math.round((1-d.temp[0])*H*100),d.temp[1]]:null, marginCut:d.marginCut?Math.round(d.marginCut*H*100)/100:0}};

PM.TRIPWIRES = [
 {id:"none", text:"No tripwire. We see it through."},
 {id:"cut4", text:"Week 4: if orders are under 70 a week (below break-even), cut to three days a week.", week:4, orders:70, act:"cut"},
 {id:"stop4", text:"Week 4: if orders are under 70 a week (below break-even), stop delivery.", week:4, orders:70, act:"stop"},
 {id:"cash8", text:"Any week: if savings fall below $8,000, stop delivery.", cash:8000, act:"stop"}
];

// ---------- random numbers ----------
PM.rng = function(seed){let a=seed>>>0;return function(){a|=0;a=a+0x6D2B79F5|0;let t=Math.imul(a^a>>>15,1|a);t=t+Math.imul(t^t>>>7,61|t)^t;return((t^t>>>14)>>>0)/4294967296}};
function gauss(r){let u=0;for(let i=0;i<6;i++)u+=r();return (u-3)*Math.sqrt(2)}
function pick(r,a,b){return a+Math.floor(r()*(b-a+1))}

// ---------- a world: which dangers are real this time, when they land, how demand really turns out ----------
PM.deal = function(r){
  const C=PM.C, w={real:{},week:{},demand:0};
  PM.DANGERS.forEach(d=>{w.real[d.id]=r()<d.p;w.week[d.id]=pick(r,d.hit[0],d.hit[1])});
  w.demand=Math.min(C.demandMax,Math.max(C.demandMin,C.demandMean+gauss(r)*C.demandSd));
  w.dud=r()<C.dudChance; if(w.dud)w.demand*=C.dudDemand/C.demandMean;
  return w;
};

// ---------- the meeting: what gets said ----------
// how: "none" | "kickoff" | "premortem"; silent: wrote alone first; youFirst: you opened with a candid reason about yourself
PM.meeting = function(r,how,silent,youFirst){
  const said=[], held=[];
  if(how==="none") return {said,held};
  const order=["you","rosa","dev","mei","tom"];
  let anchor=1;
  PM.DANGERS.forEach(d=>{
    if(!d.who.length){
      // prospective hindsight: imagining failure sometimes surfaces what nobody knew
      if(how==="premortem"&&r()<(silent?0.4:0.25)) said.push({id:d.id,by:"imagined"});
      return;
    }
    let pr;
    if(how==="kickoff") pr=[0.55,0.25,0.02][d.tact];
    else{
      pr=[0.95,0.85,youFirst?0.9:0.35][d.tact];
      if(d.tact===1&&!youFirst) pr=0.7;
      if(!silent) pr*=0.7; // talking straight away: the first voice anchors the room
    }
    const by=d.who[Math.floor(r()*d.who.length)];
    if(r()<pr) said.push({id:d.id,by}); else held.push({id:d.id,by});
  });
  return {said,held};
};

// the team's rating of a reason: their judgment, which can be off
PM.rate = function(r,d){
  const lv=x=>x<0.42?0:x<0.55?1:2;
  let like=lv(d.p);
  if(r()<0.3) like=Math.max(0,Math.min(2,like+(r()<0.5?-1:1)));
  const size=(d.cost||0)+(d.weekly||0)*8+(d.demand?(1-d.demand)*7000:0)+(d.temp?(1-d.temp[0])*d.temp[1]*700:0)+(d.marginCut||0)*900;
  let bad=size<700?0:size<1300?1:2;
  if(r()<0.25) bad=Math.max(0,Math.min(2,bad+(r()<0.5?-1:1)));
  return {like,bad};
};

// ---------- the plan as strengthened ----------
// plan: {how, call:"go"|"small"|"delay"|"no", acts:{id:"backup"|"redesign"|"watch"|"accept"}, watch:{id:person}, trip:id}
PM.planShape = function(plan){
  const C=PM.C;
  let target=1, fixed=C.fixed, marginAdd=0;
  Object.entries(plan.acts||{}).forEach(([id,a])=>{
    const d=PM.byId[id];
    if(a==="redesign"&&d.redesign){target*=d.redesign.target||1;fixed+=d.redesign.fixedAdd||0;marginAdd+=d.redesign.marginAdd||0}
  });
  let costX=1;
  if(plan.call==="small"){target*=C.smaller.target;fixed*=C.smaller.fixed;costX=C.smaller.cost}
  return {target,fixed:Math.round(fixed),marginAdd,costX};
};
PM.forecast = function(plan){
  const C=PM.C, s=PM.planShape(plan);
  if(plan.call==="no") return {end:C.savings,weeks:[]};
  let cash=C.savings-PM.preCost(plan)-C.upfront*s.costX; const weeks=[];
  for(let w=1;w<=C.weeks;w++){
    const orders=Math.round(C.ramp[Math.min(w,4)-1]*s.target);
    cash+=orders*(C.margin+s.marginAdd)-s.fixed; weeks.push(cash);
  }
  return {end:Math.round(cash),weeks};
};
PM.daysUsed = function(plan){
  let n=0;Object.entries(plan.acts||{}).forEach(([id,a])=>{const d=PM.byId[id];if(a==="backup")n+=d.backup.days;if(a==="redesign")n+=d.redesign.days});return n;
};
PM.daysAvail = function(plan){return plan.call==="delay"?PM.C.monthPrepDays:PM.C.prepDays};
PM.preCost = function(plan){
  const C=PM.C;let c=0;
  if(plan.how==="premortem")c+=C.pmDelay;
  if(plan.call==="delay")c+=C.monthDelay;
  Object.entries(plan.acts||{}).forEach(([id,a])=>{if(a==="backup")c+=PM.fixCost(PM.byId[id].backup.cost)});
  return c;
};

// share of a danger's hit that still lands, given what was done
function keepOf(plan,d,acted){
  const a=(plan.acts||{})[d.id];
  let k=1;
  if(a==="backup")k=d.backup.keep;
  else if(a==="redesign")k=d.redesign.keep;
  // a redesign made for another danger can cover this one too
  Object.entries(plan.acts||{}).forEach(([id,x])=>{const o=PM.byId[id];if(x==="redesign"&&o.redesign.also&&o.redesign.also.includes(d.id))k=Math.min(k,o.redesign.keep)});
  if(acted)k=Math.min(k,d.act.keep);
  return k;
}

// ---------- run one launch ----------
// decide(signal) is called when a watched danger shows its early sign: return true to act.
PM.run = function(world,plan,decide){
  const C=PM.C, s=PM.planShape(plan), log=[];
  if(plan.call==="no") return {cash:C.savings,log,stopped:false,wiped:false,stopWeek:0,minCash:C.savings,weeksRun:0};
  let cash=C.savings-PM.preCost(plan)-Math.round(C.upfront*s.costX);
  let demandX=1, marginAdd=s.marginAdd, fixed=s.fixed, target=s.target, weeklyExtra=0, temps=[], stopped=false, stopWeek=0, wiped=false, minCash=cash, cut=false;
  const acted={}, signalled={};
  for(let w=1;w<=C.weeks;w++){
    const ev=[];
    // early signs, a week ahead, for watched dangers that are real
    PM.DANGERS.forEach(d=>{
      if(plan.acts&&plan.acts[d.id]==="watch"&&world.real[d.id]&&world.week[d.id]===w+1&&!signalled[d.id]){
        signalled[d.id]=true;
        const yes=decide?decide(d,w):true;
        if(yes){acted[d.id]=true;const ac=PM.fixCost(d.act.cost);cash-=ac;ev.push({kind:"act",id:d.id,cost:ac})}
        else ev.push({kind:"sign",id:d.id});
      }
    });
    // dangers landing this week
    PM.DANGERS.forEach(d=>{
      if(!world.real[d.id]||world.week[d.id]!==w)return;
      const k=keepOf(plan,d,acted[d.id]);
      const prepared=k<1, H=C.hitScale;
      let hitCost=0;
      if(d.cost){hitCost+=Math.round(d.cost*H*k*s.costX)}
      if(d.weekly){weeklyExtra+=Math.round(d.weekly*H*k*s.costX)}
      if(d.demand){demandX*=1-(1-d.demand)*H*k}
      if(d.temp){temps.push({x:1-(1-d.temp[0])*H*k,left:d.temp[1]})}
      if(d.marginCut){marginAdd-=d.marginCut*H*k}
      cash-=hitCost;
      ev.push({kind:"hit",id:d.id,cost:hitCost,prepared,k});
    });
    let tx=1;temps.forEach(t=>{if(t.left>0){tx*=t.x;t.left--}});
    const planned=C.ramp[Math.min(w,4)-1]*target;
    const orders=Math.max(0,Math.round(planned*world.demand*demandX*tx));
    const earned=Math.round(orders*(C.margin+marginAdd));
    cash+=earned-fixed-weeklyExtra;
    let borrowed=0;
    if(cash<C.safeFloor){cash-=C.borrowCost;borrowed=C.borrowCost}
    minCash=Math.min(minCash,cash);
    const row={w,orders,planned:Math.round(planned),earned,fixed:fixed+weeklyExtra,borrowed,cash,ev,trip:null};
    // the tripwire
    const T=PM.TRIPWIRES.find(t=>t.id===plan.trip);
    if(T&&T.id!=="none"){
      let fire=false;
      if(T.week&&w===T.week&&orders<T.orders*(plan.call==="small"?C.smaller.target:1))fire=true;
      if(T.cash&&cash<T.cash)fire=true;
      if(fire&&!(T.act==="cut"&&cut)){
        row.trip=T.act;
        if(T.act==="cut"){cut=true;fixed=Math.round(fixed*0.6);target*=0.6}
        else{stopped=true;stopWeek=w;cash-=C.stopFee;row.cash=cash}
      }
    }
    log.push(row);
    if(cash<=0){wiped=true;break}
    if(stopped)break;
  }
  return {cash:Math.round(cash),log,stopped,wiped,stopWeek,minCash,weeksRun:log.length};
};

// ---------- replay a plan across many launches ----------
PM.replay = function(plan,n,seed){
  const r=PM.rng(seed||12345), ends=[]; let wiped=0, risky=0;
  for(let i=0;i<n;i++){
    const w=PM.deal(r), o=PM.run(w,plan,()=>true);
    ends.push(o.cash); if(o.wiped)wiped++; if(o.cash<PM.C.safeFloor)risky++;
  }
  ends.sort((a,b)=>a-b);
  return {median:ends[Math.floor(n/2)],bad:ends[Math.floor(n/10)],wiped:wiped/n,risky:risky/n};
};
// what a sensible owner does after a normal kickoff: back up what was raised and looks likely, while days last
PM.kickoffPlan = function(r){
  const m=PM.meeting(r,"kickoff",false,false), plan={how:"kickoff",call:"go",acts:{},trip:"none"};
  let days=PM.C.prepDays;
  m.said.forEach(s=>{const d=PM.byId[s.id];if(d.backup&&d.backup.days<=days&&d.p>=0.45){plan.acts[d.id]="backup";days-=d.backup.days}});
  return plan;
};
PM.replayKickoff = function(n,seed){
  const r=PM.rng(seed||777), ends=[]; let wiped=0,risky=0;
  for(let i=0;i<n;i++){
    const plan=PM.kickoffPlan(r), w=PM.deal(r), o=PM.run(w,plan,()=>true);
    ends.push(o.cash); if(o.wiped)wiped++; if(o.cash<PM.C.safeFloor)risky++;
  }
  ends.sort((a,b)=>a-b);
  return {median:ends[Math.floor(n/2)],bad:ends[Math.floor(n/10)],wiped:wiped/n,risky:risky/n};
};

root.PM=PM;
if(typeof module!=="undefined")module.exports=PM;
})(typeof window!=="undefined"?window:globalThis);
