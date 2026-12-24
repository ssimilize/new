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

## 2026-12-24: The open world, riskiest assumption R2, "the ring stays a choice when the table is known": KEEP, with one change

**Decided.** Four bodies, each beats what `design/wild/RING.md` 1 says; one must change after every beat; **a tie frees both** (new, without it the small cup is only tapping from the first tie on). Twelve powers and
nine stuffs stay as they are written there.

**Why.** Solved exactly and played by models (`design/wild/solver/`, results in `RING.md` 7):
- Two perfect players: in 100 % of the beats there is a real choice (52 % before the change). Nobody can press "the best one": the best mix uses kitten, horse and house a third each in the small cup.
- The player decides, not the team: between two random teams the better one wins 53 % on average, the most uneven of 40,000 pairings 64 %. No power is worth more than 64 % in single combat, none less than 56 %.
- Whoever taps wildly without looking (`wild.py masher`) beats a wild horse in 50 % and a house in 27 % of the fights (39 % with a power that is ready), an old hill in 13 to 19 %. A new player who reads gets 88, 78 and 49 % in the
  first land, a good one 100 %. The pitch's limit was "a masher wins 40 %": a house and a hill stay below it, a horse does not. Accepted: the horse is the first fight of one's life, and wild tapping brings no hearts there.

**Not answered by this:** whether children see it. That is R1 (the fight in the browser, then in the game) and `RING.md` 8.

**Replaces** nothing; first answer to this question.
