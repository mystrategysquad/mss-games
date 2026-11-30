// =====================================================================
// FOURTH AND FATE: SITUATION DATA. Make it your own.
// Change the numbers and words, save, and reload the page.
// Keep the commas and quote marks as they are. Use CAPITALS for on-screen text.
// This beta's model fits one kind of moment: late in the game, protecting a
// lead of 1 or 2 points (so their field goal beats you), fourth and short in
// their territory, and they have no timeouts. Other kinds come later.
// Conversion rates: rounded from published league-wide studies.
// Everything marked ASSUMPTION is our own guess: argue with it.
// Data: CC BY 4.0, My Strategy Squad. Remix it, and credit the source.
// =====================================================================
window.FOF_DATA = {
  situation: {
    title: "THANKSGIVING 2026",
    us: "DAL", usName: "DALLAS", them: "PHI", themName: "PHILADELPHIA",
    usScore: 38, themScore: 36,
    quarter: 4, clock: "0:55", down: 4, toGo: 1,
    ballAtTheirOwn: 39,          // the ball is on their own 39-yard line
    note: "UP 2, 55 SECONDS LEFT",
    theirTimeouts: 0
  },
  model: {
    convert: { sneak: 0.84, run: 0.65, pass: 0.57 }, // chance of a first down
    sackChance: 0.5,             // ASSUMPTION: when the pass fails, how often it's a sack
    sackYards: [6, 10],          // ASSUMPTION: yards lost on a sack
    fieldGoal: { yards: 57, make: 0.65 },   // ASSUMPTION: an elite kicker from 57
    missedKickTheirOwn: 47,      // where they get the ball after a miss
    puntTheirOwn: [8, 22],       // ASSUMPTION: where the punt leaves them
    // ASSUMPTION: their chance to reach long field-goal range and score:
    // start at 'best', lose 'perYard' for every yard they need, never below 'worst'.
    drive: { reachTheirOwn: 61, best: 0.85, perYard: 0.014, worst: 0.08 },
    hailMaryTD: 0.07             // ASSUMPTION: if you go up 5, their chance of a late touchdown
  }
};
