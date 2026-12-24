# Third round: the home in it (24 Dec 2026)

`design/fathom/economy.json` now holds the decided hearts and eggs (NUMBERS 1, 5, 13.14) and the home of `HOME.md` / NUMBERS 6. Regular and casual 120 days (104 h, 30 h), heavy 60 days (180 h). "Before" is the lead's version without home and Saturday, run again here; it gives the same times as in NUMBERS 13.14 to within an hour, the book two days earlier. Hours are *played*. Nobody has played any of this.

| | regular before | **regular** | heavy before | **heavy** | casual before | **casual** |
|---|---|---|---|---|---|---|
| first land / own hill | 1.4 / 10.1 h | 1.5 / 13.1 h | 0.7 / 4.6 h | 0.8 / 7.3 h | 1.6 / 11.7 h | 1.7 h / **not in 120 days** |
| all families (13 to 22 h) | 15.7 h | **31.6 h, late** | 10.8 h | **17.1 h, met** | 18.2 h | not in 120 days |
| nine lights (not before 12 h) | 17.3 h, d21 | 35.3 h, d41 | 14.8 h, d5 | 26.7 h, d9 | 20.3 h, d82 | not in 120 days |
| book full | d94 | d106 | d36 | d38 | - | - |
| empty days in a row, to day 60 / after | 0 / **20** | **0 / 5** | **6** | **6** | 2 / 6 | 2 / 3 |
| empty days in all | 38 | 16 | 23 | 21 | 20 | 18 |

**Steps of the home** (hours played)

| Step | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
|---|---|---|---|---|---|---|---|---|---|
| meant (NUMBERS 6) | 0.4 | 1.2 | 2.5 | 5 | 9 | 15 | 24 | 40 | 65 |
| regular | 0.2 | 1.8 | 8.1 | 9.6 | 11.3 | 16.0 | **53.7** | **88.8** | not in 104 |
| regular, one server plan a week instead of three (with guests spread, see below) | 0.2 | 1.8 | 8.5 | 10.0 | 11.7 | 16.4 | 29.5 | 44.0 | 64.1 |
| heavy | 0.2 | 1.0 | 3.8 | 9.0 | 12.0 | 18.0 | 27.4 | 36.6 | 54.2 |

Stones never hold a step up, stars do. Steps 4 and 5 wait for a third and fourth *land*, which in this model opens only with a light. Without that condition they come at 4.1 and 6.8 h.

**The purse** (regular; "modest" = every working place a house, one thing as a hill, the giant walking; "all" = every place a hill, three hill things, the giant)

| Hour | lights | places | covers of a modest evening | covers of all wishes |
|---|---|---|---|---|
| 2 | 15 | 4 | 54 % | 23 % |
| 10 | 25 | 6 | 74 % | 31 % |
| 30 | 48 | 8 | 120 % | 50 % |
| 60 | 52 | 9 | 121 % | 50 % |

Never hopeless (eight lights, one hill, after 45 minutes), never enough for all. From about hour 25 a modest evening is free: from there the question lives only from things one *wants* as hills.

**Share of the time at home** (building, chain, works, Suction Night, walk, eggs in beds; the rest is out there or a dream)

| Hour | 2 | 10 | 30 | 60 |
|---|---|---|---|---|
| regular | 12 % | 29 % | 26 % | 21 % |
| heavy | 5 % | 25 % | 13 % | 11 % |
| casual | 15 % | **54 %** | - | - |

These are low estimates: just playing with one's things pays nothing, so the simulator never does it. Shops, the 46 wishes and hats of the Muchlings are not in.

## What it shows

1. **News after day 60: closed for the regular player, not for the heavy one.** With everything the calendar offers he has at most 5 empty days (20 before). All 18 guests come on Saturday, and whoever can wins them all at once, then waits. If the same 18 arrive spread over the week (at most three a day): **1 empty day at most, for regular and heavy.** With five pieces a week, one a day, it is 2.
2. **The home pays with the story.** The regular player's nine lights come at 35 h instead of 17. Without Suction Night 22.7 h (families 17.6 h).
3. **Casual (15 minutes a day): the week eats the week.** Guests, returning champions and three ribbons cost about 56 minutes of active play a week; he has 68. He never gets his own hill. Without the Saturday things it comes at 17.4 h, day 70. Neither the spread week nor fewer nights helps him.
4. **48 works are all made by day 18** (regular). After that the home's own news are steps, nights with a new trait (to 48 h) and Saturday's pieces.

## Cheats and dull best ways

- **The endless bell.** Half pay starts with the fourth *night* of a day, but the hill bell is one night without end: a good player lasts about 47 waves (`NIGHT.md` 11), 3,525 stars in one go, all at full pay. *Better: half from the 16th wave of a day.* Calculated, not simulated.
- **Only nights.** A new number on every bell is an endless goal: with no brake the simulator spends 93 % of hours 8 to 12 on them. In the file they are held at the pace of `NIGHT.md` 12 (night 20 at hour 10, 90 at hour 100). That brake is mine; no rule says it.
- **Kittens at work: works too well.** With all workers as kittens, no light used, step 7 comes at 19.5 h instead of 16.0. The great works are lost (only the 12 kitten ones get made), the steps hardly notice. So for the steps "who is big tonight" does not matter much yet.
- **The same night again** is no cheat: 78 stars a minute for the first three (a race 75, a rival 69), 39 from the fourth.

## Changed in the file, and what is a guess

- The two patches of the lead, mended in one place: the called Hill stayed open after the ninth light (26 calls instead of 9). `third.py` must not be run on the new file with "both" or "eggs": they are already in it.
- Decided rules only. **Not in it, only tried:** guests spread over the week, one server plan a week, slower nights.
- **Guesses of mine:** half of the lights stand in the yard; a visit home takes 40 s and 20 s for each great work; 40 s a thing placed, 25 s a chain; nights won as the mean of "late" and "well"; two alike at fetching and press while stones are missing; a walk 130 s, only to lands already opened. No more than 60 pieces get built, because nothing asks for more.
- Times move by several hours when a small rule changes (heavy, nine lights: 20 to 27 h in the variants). Read them as "about".
- Not touched and now out of date: `spine`, `systems`, `content` and decision D10 (the walk at step 7). In a copy `fathom` stops S5 at 11 points, among them the own hill (13.1 h, meant 6.5) and the walk (43 min, meant 19 h).

---

# Second round: what the simulated players lived (24 Dec 2026)

The rules of NUMBERS 1, 4 to 6 and 13 (hearts of twenty pieces as in commit 8d443fe4) in `design/fathom/economy.json`, 120 days, three players: casual 15 min a day (30 h), regular 2 x 26 min (104 h), heavy 3 h (360 h). Casual also 240 days for what lies beyond. Times are hours *played*. No target and no number of the design was moved to fit; what would fit stands under "proposal" and is **not** in the economy.

| Target | casual | regular | heavy |
|---|---|---|---|
| nine lights, heavy not before 12 h | 32.2 h, day 129 | 23.7 h, day 28 | **17.1 h, day 6: met** |
| 36 families, 13 to 22 h | 29.4 h, day 118: **missed, late** | **21.7 h, day 25: met** | **14.9 h, day 5: met** |
| 324 pages: heavy 5 weeks, regular 3 months | 48.6 h, day 195 (no target) | 53.7 h, day 63: **missed, 4 weeks early** | 53.4 h, day 18: **missed, half the time** |
| ring at least 15 % in every week | **missed** in weeks 6 and 10 (13 %) | **missed** in weeks 7 to 9 (8, 6, 14 %) | **missed** in weeks 2 and 3 (7, 5 %) |
| nothing above 35 % after day 14 | **missed**: rival 76 and 57 % (weeks 4, 14) | **missed**: dusk giant 49, race 47, cup 48, meetings 40 % (weeks 8, 10 to 12) | **met**, 30 % at most |
| never more than 3 days without news | **met**, 3 | **missed**: 6 days from day 72, 34 from day 87 | **missed**: 6 days from day 58, 42 from day 79 |

If each new patch counts as news, the heavy player never has an empty day and the regular one at most 6 in a row. Patches on day 120: 125 / 336 / 1,537 of 3,564.

| Reached | casual | regular | heavy |
|---|---|---|---|
| first land light / five lights (own hill) | 2.3 / 17.6 h | 2.2 / 15.0 h | 1.4 / 9.7 h |
| first dream | 4.3 h | 4.0 h | 8.6 h |
| home step 3 / 5 / 7 / 10 | 2.3 / 11.9 / 44 h / not in 60 h | 2.2 / 10.1 / 28.7 h / not in 104 h | 1.5 / 9.0 / 19.3 / 84 h |
| dream floor 9 / 27 | 13.3 / 50 h | 13.1 / 42 h | 13.6 / 45 h |
| 45 / 90 silver goals | 26.8 h / not in 60 h | 24.5 h / 89 on day 120 | 36.7 / 168 h (day 57) |

## Which rule causes the misses

1. **The book: wishes and beds.** NUMBERS counts on 10 eggs a week (regular) and 35 (heavy). The rules give more: an unlimited chain of wishes at 2.5 minutes each eats the clock, and beds (2 hours, up to four, twice a day) come on top. The heavy player fills 131 pages in week 1.

| Tried, one run each | regular | heavy |
|---|---|---|
| as decided | day 63 | day 18 |
| clock twice as long (20 / 30 / 40 min) | day 68 | day 22 |
| wishes shorten nothing | day 60 | day 18 |
| one bed egg a real day | day 75 | day 19 |
| clock twice as long, wishes shorten nothing | day 64 | day 23 |
| **all three** | **day 92** | **day 36** |

2. **Ring too thin:** all of it falls into the weeks in which eggs and memories pay best. A ring gives a guest's page (18 a week, gone in a day or two) or a jar, and a jar is worth something only with an egg.
3. **One activity too big (casual, regular):** with little time left over, one rule pays for a single goal (ribbons: rival; twelve cup rules: cup; giants at dusk) and the player does only that. Partly the simulator: it has no taste.
4. **No news after about day 60:** the only new thing left is the weekly rule of the cups, and there are twelve. After week 12 nothing in the model is new, except patches.
5. **Casual and the families:** three champions, twelve minutes of the Baron and the hill floors come one land after the other; at 15 minutes a day a land takes two weeks.

## Proposal, in this order

- **All three brakes on the egg:** 20 / 30 / 40 minutes; a granted wish gives a memory and a cheer, no minutes; one bed egg a real day. Simulated for 120 days it also keeps lights (heavy 17.1 h) and families (19.7 and 15.5 h), and the ring is above 15 % in every week for all three. It was picked out of the six rows above, after a few rougher trials, so take it as a direction, not as proof. **It has a price:** meetings then take 61 % (regular, week 12) and up to 64 % (heavy, from week 4), and news still ends as before.
- **News after week 8:** three champions a week, 18 guests and the dream of the week exist but bring nothing *new* once the book is full. Something that is new each week has to hang on them (a stitch of the week, a look only the dream of the week has). Not simulated.
- **Ribbons** a few a week instead of ten in one go, against the 76 %. Not simulated.

## Still weak, and what this cannot show

- **The own hill comes at 15 h (regular), DESIGN promises about hour 7.** Different hearts make each land 2 to 3 h long. Either the promise moves or the first five lands get shorter. `fathom` stops S5 at this; I left it open.
- S5 also stops at two gaps of 40 and 50 minutes without news between 4.3 and 5.8 h (regular), and at the walk and floor 27, which lie just beyond its 30 days (walk 19 h designed).
- Heavy: 350,000 stars lie idle. Nobody ever repeats a mouse hole or waits for a weather.
- **Assumed by me:** a Baron land story 12 minutes (ACTIVITIES 46), a small wrong thing 125 s, a wish 70 s, one great weather a game day, ten ribbons a season, champions at 2, 4 and 6 hearts (NUMBERS 1 still says the first at 4).
- Greedy players without taste, friends or seasons; shares of time are the softest numbers here, days to a goal the firmest.
- **As built the egg is quicker than simulated:** `systems/nests` (`HEAT`) warms it 1.5 times as fast beside a house and twice beside a hill. That is not in these runs; it makes the first miss worse.
