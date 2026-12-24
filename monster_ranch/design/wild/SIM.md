# What the simulated players lived, second round (24 Dec 2026)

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
