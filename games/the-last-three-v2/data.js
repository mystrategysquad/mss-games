// =====================================================================
// THE LAST THREE v2: GAME DATA. Make it your own.
// Everything a player meets lives here: the money, the jobs, the town,
// the rivals. Change the numbers and words, save, and reload the page.
// No code knowledge needed. Keep the commas and quote marks as they are.
// Ideas: use your own trade's jobs, your real day rate and overheads,
// and the rivals you actually face. Then play a season and see.
// Data: CC BY 4.0, My Strategy Squad. Remix it, and credit the source.
// Tuning check (Dec 7, 300 simulated seasons each, always taking the first offer, five rivals):
// pricing by the town's record did best and made money; pricing by the plan alone broke even;
// padding 35% over the record and bidding 10% under the plan both lost. A thinking player should beat all four.
// =====================================================================
window.TLT_DATA = {
  trade: "plumbing",            // shown on the title screen: "You run a one-van ___ firm"
  settings: {
    days: 60,          // working days in the season (about 12 weeks)
    rate: 200,         // what you charge per day of your estimate ($)
    work: 50,          // what each day on a job costs you (fuel, materials, a hand)
    overhead: 50,      // what every day costs, working or not: the couch cost
    lostDays: 2,       // days lost chasing work after a lost bid
    skipDays: 1,       // days lost if you pass on both offers
    startRep: 70,      // starting reputation, 0 to 100 (70 is neutral)
    latePen: 40,       // penalty per day late, on jobs with a penalty clause
    rescueRate: 195,   // day rate a client pays to finish a walked-off job
    rivalBidChance: 0.6,  // how often a free rival in the area bids
    outsiderChance: 0.35, // how often the out-of-town firm bids too
    disasterChance: 0.08, disasterDays: 2 // the rare day when everything goes wrong
  },
  // b = days if all goes well; s = days each problem adds;
  // p = the chance of each problem; e = what the problem was; pen = late penalty clause?
  jobs: [
    // small jobs: a day or less if all goes well
    {n:"tap repair", b:1, s:0.5, p:[0.5,0.4,0.3], e:["seized fitting","part on back-order","second leak found"], pen:false},
    {n:"blocked drain", b:1, s:0.5, p:[0.5,0.35,0.25], e:["blockage further down the line","roots in the pipe","camera survey needed"], pen:false},
    {n:"toilet replacement", b:1, s:0.5, p:[0.4,0.3,0.3], e:["rotten floor flange","cracked soil pipe","client picked a different model"], pen:false},
    {n:"garbage disposal fit", b:1, s:0.5, p:[0.35,0.3,0.2], e:["no outlet under the sink","drain at the wrong height","old unit rusted in"], pen:false},
    {n:"outdoor tap and hose bib", b:1, s:0.5, p:[0.4,0.3,0.25], e:["wall thicker than expected","frost damage to the line","client wanted a second one"], pen:false},
    {n:"burst pipe call-out", b:1, s:1, p:[0.55,0.4,0.3], e:["water damage hid a second break","ceiling had to come down","pipe was lead"], pen:true},
    // medium jobs: two to four days
    {n:"water heater", b:2, s:1, p:[0.35,0.3,0.25], e:["old valve seized","permit delay","wrong size sent"], pen:false},
    {n:"leak detection and repair", b:2, s:1, p:[0.55,0.4,0.3], e:["leak was in the slab","two leaks, not one","floor had to come up"], pen:false},
    {n:"sump pump install", b:2, s:1, p:[0.4,0.35,0.25], e:["pit had to be dug deeper","no power point nearby","water table higher than thought"], pen:false},
    {n:"water softener", b:2, s:0.5, p:[0.3,0.3,0.25], e:["no room by the main","bypass valve missing","drain line too far"], pen:false},
    {n:"kitchen sink and pipes", b:3, s:1, p:[0.45,0.35,0.3], e:["pipes older than they looked","cabinet had to come out","client added a dishwasher"], pen:false},
    {n:"shower install", b:3, s:1, p:[0.45,0.35,0.3], e:["tray didn't fit the space","valve buried in the wall","tiler ran late"], pen:true},
    {n:"radiators and valves", b:3, s:1, p:[0.4,0.35,0.25], e:["system full of sludge","pipe sizes didn't match","a radiator cracked on removal"], pen:false},
    {n:"sewer line repair", b:3, s:1.5, p:[0.5,0.4,0.3], e:["break under the driveway","permit and inspection wait","second collapse found"], pen:true},
    {n:"boiler swap", b:4, s:1, p:[0.4,0.35,0.3], e:["flue doesn't meet code","radiators need flushing","boiler delivered damaged"], pen:true},
    // big jobs: a week or more
    {n:"bathroom", b:5, s:1.5, p:[0.5,0.4,0.3], e:["rot behind the wall","late tiles","client changed their mind"], pen:true},
    {n:"water main replacement", b:5, s:1.5, p:[0.45,0.4,0.3], e:["rock where the trench goes","city shut-off delayed","old main was asbestos cement"], pen:true},
    {n:"café restroom refit", b:6, s:1.5, p:[0.45,0.4,0.35], e:["inspector wanted changes","owner stayed open during the work","fixtures back-ordered"], pen:true},
    {n:"whole-house repipe", b:8, s:2, p:[0.5,0.45,0.35], e:["walls full of surprises","plasterer booked elsewhere","client lived in during the work"], pen:true}
  ],
  areas: ["Northside", "Riverside", "Old Town"],
  // Rival styles: "fairytale" quotes plan x (lo to hi), usually under the real time;
  // "steady" quotes plan x (lo to hi), the real time plus a margin;
  // "planonly" quotes plan x (lo to hi), close to the plan: the inside view, honestly meant;
  // "copycat" quotes your last quote x (lo to hi), undercutting you.
  // areas = which areas they cover (0 = first area in the list above).
  // walkOff (optional): if they run more than lateOver days late, the chance they walk off the job.
  // Several rivals usually bid on each job: everyone who covers the area and isn't busy.
  rivals: [
    {id:"lenny", name:"Lenny Lowe", style:"fairytale", lo:0.7, hi:0.95, areas:[0,1], rep:72,
     hint:"Always the cheapest. His jobs seem to run long.", walkOff:{lateOver:1.5, chance:0.35}},
    {id:"sam", name:"Sam Steady", style:"steady", lo:1.25, hi:1.45, areas:[1,2], rep:76,
     hint:"Never the cheapest. Clients rarely complain."},
    {id:"cody", name:"Cody Copy", style:"copycat", lo:0.9, hi:0.98, areas:[0,2], rep:66,
     hint:"His prices seem to follow yours."},
    {id:"heather", name:"Heather Preen", style:"planonly", lo:1.05, hi:1.2, areas:[0,1,2], rep:60,
     hint:"New in town. Prices from the plan, and believes it."},
    {id:"henderson", name:"Henderson & Sons", style:"steady", lo:1.3, hi:1.5, areas:[0,1,2], rep:80, busyX:2,
     hint:"The biggest firm in town. Dear, reliable, often booked up."}
  ],
  // There's always someone else: a firm from out of town, quoting plan x (lo to hi).
  outsider: {name:"a firm from out of town", rep:68, lo:1.3, hi:1.55}
};
