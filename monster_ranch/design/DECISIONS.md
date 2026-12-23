# Decisions

Append only. One entry per decision: date, what was decided, why, what it replaces.
A decision that is written here is not reopened without new evidence.

## 2026-12-23: Riskiest assumption 4, "the server can trust a flight it did not simulate": KEEP

**Decided.** The phone flies, the server judges its reports (`systems/flight/src/shared/Judge.luau`). No simulation of the flight on the server.

**Why.** Measured headless with `lune run labs/trust/measure`, report in `previews/reports/trust.md`:
- 1,000 honest flights with 250 ms of lag and every tenth report lost: 999 paid in full (asked: 995).
- 20 kinds of forged reports on ten courses: thirteen pay less than a perfect flight, most of them nothing. Seven pay more, at most 115 % of its stars and 103 % of its rings (the height). They hop between both branches of the way and live on the 1.5 studs the judge forgives a place.

**The pitch asked for "none pays more than a perfect flight"; that is not fully met.** Accepted all the same: a forger gets what a perfect player gets, plus a sixth at most, never a multiple, and a flight pays nothing that another player can lose. If stars or heights are ever ranked against others, count no more stars in a place than one careful body can catch there (`Tally.of`), on both sides, and measure again.

**Replaces** nothing; first answer to this question. Seen only headless, not on real phones.

Still open, because only play can answer them: assumption 1 (steering stays fun), assumption 2 (nobody needs text), assumption 3 (30 frames a second on a weak phone).
