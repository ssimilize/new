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

## 2026-12-24: The open world, riskiest assumption R5, "the server can own every size while bodies move on the phone": KEEP

**Decided.** The phone moves the body and shows a wish at once; every size, every light and every fight is the server's (`big`, `ring`, `mount`, `hold`). No second opinion of the phone is ever asked.

**Why.** Specs run on 24 Dec, 19:12Z, on the real servers:
- `big` 16 of 16: a thousand random wishes and a thousand forged calls leave not one light more or fewer, looked at after each of them; what is not hers, too big, or in somebody else's hands is refused.
- `ring` 25 of 25: a tap after the beat has closed or from outside, a fight from far away, two at once, one that belongs to somebody else: all refused.
- `mount` 15 of 16: nobody is believed seven-league boots, nobody changes what somebody else stands on. (The one that fails is about the drawn cap of a mushroom, not about trust.)
- A reader who tried to cheat with all 172 actions (`design/wild/reviews/cheaters.md`) found no way to a free light or size either: the ledger, the bag, the hold and the travel budget hold.

**What he did find** lies one floor higher, where two systems meet: a friend stolen by starting a fight during a swap, a mill blocked for everybody, a stranger in the first fight on the bridge, and eleven smaller ones. Each lane has its part;
none of them needs another design. Rule from it: **who changes the owner of something asks first whether both ends can be done, then does both.**

**Replaces** nothing; first answer to this question.

## 2026-12-24: The open world, riskiest assumption R3, "a kitten and a hill fit into one picture on a phone": KEEP, with one change

**Decided.** The group photo: small ones in front, big ones behind, every size in its own row, so its size on the screen says its size. The hill stays 96 studs. New: **every body is scaled in the ring by its real head** (`Places.fit(crown, top, floats)` of `labs/ring`), and the shares of the picture's height become 28 / 38 / 52 / 76 %, measured to the top of the head, not of the crown. What must hold for all 36 families in all sixteen pairs, at rest: both eyes of both in the picture and not behind a button; neighbours in size differ by at least a third; a hill fills at least two thirds of the height, a crown or a wing of it may leave the picture. Under each fighter lies a patch of light, golden mine, blue the other one.

**Why.** On 568 x 320 all sixteen pairs show who is who with whole heads (`labs/ring/shots/sixteen_pairs.jpg`, shares 28 / 36 / 46 / 64). The ring as built (34 / 50 / 68 / 92, bodies up to 1.7 tall with crown) cut off the head of most families as house and hill: eyes in the picture for 5 of 36 families when a hill meets a kitten (`lune run labs/ring/real`). The lab's own shares were changed a little by the lead: at 64 % a hill looks only twice as tall as a kitten, and the size is what the game is about.

**Not answered.** Judged on still pictures, not by a child with a clock; not seen in Studio or on a phone. The hardest call is horse or house of the same family.

**Replaces** the shares in `systems/ring/src/shared/Places.luau`; first answer to this question.

## 2026-12-24: The open world, riskiest assumption R6, "wide is not samey": KEEP for the first evening, with one change; hour two is still to be measured

**Decided.** The mixture of play stays. New rule (`design/wild/NUMBERS.md` 21.30): no third activity in a row that is solved with the same hands, while another one is within 350 studs.

**Why.** Seven first evenings played by the bot on the real servers, 24 Dec, 20:24 to 20:31Z (`lune run scripts/evening -- --seed 1 2 3 4 5 7` and `--clumsy`), 20 to 30 minutes each, all 20 of 20 steps reached:
- **Size:** kitten 32 to 45 %, horse 32 to 45 %, house 15 to 19 %, hill 4 to 7 %. The limit was "one size more than half the time": held in all seven.
- **Different activities in ten minutes:** 24 to 28 in the first ten, 18 to 28 in the second ten (12 in the first ten minutes of the clumsy one).
- **Longest time without anything new:** 2:14 to 3:45 minutes.
- **The same trick in a row:** 2, 4, 4, 5, 5, 6 and 7 times "choose a size and walk there". The limit was three: **not held**, that is why the rule above.

**Not answered.** An hour was asked for, the bot plays the first half hour. As soon as it can play the second evening (`--day 2`, lane `start`) the same four numbers are taken again, and the row of the hands must stay below three. Whether it
*feels* wide only somebody can say who sees and hears it (`labs/eyes`, then the owner).

**Replaces** nothing; first answer to this question.

## 2026-12-25: The riskiest assumptions, one table

State of the six risks of `PITCH.md` (milestone M1.4). It decides nothing new; the answers stand in the entries above.

| | Risk, and what would kill it | What we know | What is missing |
|---|---|---|---|
| R1 | Making your own giant small is a pleasure, not a loss. *Killed if by the third fight nobody goes small on their own* | **A first sign, no answer.** 25 Dec: somebody who had not built it (an agent, not a child) played 53 minutes inside Roblox (`previews/reports/studio_night_1.md`): "the best thing in the game and I did it without need", above all from the house into the grass; the rule of the fight was clear to them after the second fight. The reasons not to: the first press filled half the picture with her body, a size slept by itself (both mended 25 Dec) | Ten minutes in the meadow with children, and the log of their first three fights. The owner's own evening comes before that: `design/wild/page_play` asks it as its first question. Everything else rests on this one |
| R2 | The ring stays a choice when the table is known. *Killed if two players press the same at fight 30, or a masher wins 40 %* | **Keep** (24 Dec), a tie frees both. Solver: a real choice in every beat; a masher wins 50 % against a wild horse, above the limit and accepted (the first fight of one's life), 27 % against a house | Whether children see the choice: two of them at fight 30 against the same recorded wild one |
| R3 | A kitten and a hill fit into one picture on a phone. *Killed if one cannot read who is what within half a second* | **Keep** (24 Dec), bodies scaled by their real head. Sixteen pairs at 568 x 320, the eyes can be seen in all | The half second itself: a child, a phone in the hand, a clock |
| R4 | A phone carries the whole world with four-bodied monsters. *Killed under 30 frames or over 1.1 GB on a real one* | **Half.** `labs/openland` on the PC: 60 frames, whole world in 18 s. By reading and counting, our Lua is about a third over its 5 ms a frame (`previews/reports/frame.md`), and a client's heap is 98 to 155 MB against 40 (`design/wild/BOARD.md`) | A real phone with 2 GB, standing in Toon and at a gong with twenty players. Never measured; a step for the owner |
| R5 | The server can own every size while bodies move on the phone. *Killed if a forged size or light gains anything* | **Keep** (24 Dec). Specs of `big`, `ring`, `mount`, and `previews/reports/cheats.md` | The six activities of `MORE.md` are not among them yet: each owes its own spec with the laziest cheat |
| R6 | Wide is not samey. *Killed if one size is used more than half the time, or one trick solves three activities in a row* | **First evening: keep with a change** (24 Dec). Second evening by the bot, 70 minutes (`previews/reports/evening_day2.md`): size holds (kitten 39 %, horse 43 %, house 16 %, hill 2 %), 22 to 33 activities in ten minutes. **Not held:** a run of three fights, and 7:25 minutes without anything new; its diary says "not wide yet". Since then: a week of the same bot (seed 1), longest stretch without anything new 3 to 12 minutes; the player of 25 Dec would go on tomorrow "for the sizes, the fights and to see the other lands", but missed something of their own to put into the garden (mended that night) | A second run after that is mended, then somebody who plays it and says how it feels |

In short: R1 is open, R2, R3 and R5 are answered as far as machines can, R4 and the second hour of R6 are not.

## 2026-12-27: The start is simple: win it and it is yours, light makes it grow, the hideout is a gift

**Asked for by the owner**, in these words: "the game is still incredibly hard to understand even for me we need to simplify everything at the start begining with how the player obtains and grows new mosnters and how they obtain theyre hideout". How it is done was decided by the session, not voted.

**Decided.**
- **Getting a monster:** a won fight is a new friend. Rare families want two meetings, the rarest three (`HEARTS` 1, 1, 2, 3; it was 2 and more). The screen says what is missing.
- **Growing it:** light, nothing else. The hidden limit by memories and the shrinking after 12 seconds are gone. The first friend brings 2 lights, the second and third one each.
- **The hideout:** the plot nearest to the bridge (227 studs, it was more than 800). Arriving makes it hers; one button sets the first thing down, for nothing.
- **One goal at a time, in words** (`systems/story/src/shared/First.luau`) until three walk together. Until then no Hill, cloud, cap or pin calls.

**Measured** (`lune run scripts/evening`): first friend at 1:19, light into it 1:34, hideout with the first thing 1:38, team of three about 2:10 for somebody who follows the light. All 24 steps reached.

**Not answered.** Whether it is understood: only somebody who has never played can say that.

**Replaces** NUMBERS.md 21.9 (who has lived too little sinks back) and the two hearts of the first families.
