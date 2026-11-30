// =====================================================================
// THE LAST THREE v2: GAME DATA. Make it your own.
// Everything a player meets lives here: the money, the jobs, the town,
// the rivals. Change the numbers and words, save, and reload the page.
// No code knowledge needed. Keep the commas and quote marks as they are.
// Ideas: use your own trade's jobs, your real day rate and overheads,
// and the rivals you actually face. Then play a season and see.
// Data: CC BY 4.0, My Strategy Squad. Remix it, and credit the source.
// =====================================================================
window.TLT_DATA = {
  trade: "plumbing",            // shown on the title screen: "You run a one-van ___ firm"
  settings: {
    days: 60,          // working days in the season (about 12 weeks)
    rate: 170,         // what you charge per day of your estimate ($)
    work: 50,          // what each day on a job costs you (fuel, materials, a hand)
    overhead: 50,      // what every day costs, working or not: the couch cost
    lostDays: 2,       // days lost chasing work after a lost bid
    skipDays: 1,       // days lost if you pass on both offers
    startRep: 70,      // starting reputation, 0 to 100 (70 is neutral)
    latePen: 40,       // penalty per day late, on jobs with a penalty clause
    rescueRate: 165,   // day rate a client pays to finish a walked-off job
    rivalBidChance: 0.9, // how often a free rival in the area bids
    disasterChance: 0.08, disasterDays: 2 // the rare day when everything goes wrong
  },
  // b = days if all goes well; s = days each problem adds;
  // p = the chance of each problem; e = what the problem was; pen = late penalty clause?
  jobs: [
    {n:"tap repair", b:1, s:0.5, p:[0.5,0.4,0.3], e:["seized fitting","part on back-order","second leak found"], pen:false},
    {n:"water heater", b:2, s:1, p:[0.35,0.3,0.25], e:["old valve seized","permit delay","wrong size sent"], pen:false},
    {n:"kitchen sink and pipes", b:3, s:1, p:[0.45,0.35,0.3], e:["pipes older than they looked","cabinet had to come out","client added a dishwasher"], pen:false},
    {n:"bathroom", b:5, s:1.5, p:[0.5,0.4,0.3], e:["rot behind the wall","late tiles","client changed their mind"], pen:true},
    {n:"boiler swap", b:4, s:1, p:[0.4,0.35,0.3], e:["flue doesn't meet code","radiators need flushing","boiler delivered damaged"], pen:true}
  ],
  areas: ["Northside", "Riverside", "Old Town"],
  // Rival styles: "fairytale" quotes plan x (lo to hi), usually under the real time;
  // "steady" quotes plan x (lo to hi), the real time plus a margin;
  // "copycat" quotes your last quote x (lo to hi), undercutting you.
  // areas = which areas they cover (0 = first area in the list above).
  // walkOff (optional): if they run more than lateOver days late, the chance they walk off the job.
  rivals: [
    {id:"lenny", name:"Lenny Lowe", style:"fairytale", lo:0.7, hi:0.95, areas:[0,1], rep:72,
     hint:"Always the cheapest. His jobs seem to run long.", walkOff:{lateOver:1.5, chance:0.35}},
    {id:"sam", name:"Sam Steady", style:"steady", lo:1.25, hi:1.45, areas:[1,2], rep:76,
     hint:"Never the cheapest. Clients rarely complain."},
    {id:"cody", name:"Cody Copy", style:"copycat", lo:0.9, hi:0.98, areas:[0,2], rep:66,
     hint:"His prices seem to follow yours."}
  ],
  // There's always someone else: a firm from out of town, quoting plan x (lo to hi).
  outsider: {name:"a firm from out of town", rep:68, lo:1.35, hi:1.7}
};
