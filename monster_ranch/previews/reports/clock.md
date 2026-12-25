# The clocks: who always plays at the same time (D169, 25 Dec 2026)

Somebody plays 15 minutes a day for 60 days, always from the same time on; tried for all 96 quarters of an hour of a day. Proof: `core/tests/Clock.spec.luau`
(`CLOCK_REPORT=1` prints the tables). It places giant, wonder and gong as an otherwise quiet server does: nobody calls a Hill or pulls a cord. No Studio, no real player.
"Worst" is the worst of the 96 starting times.

## Before: day of the land 1440 s, gong 1200 s, wonder 3600 s

| | Days with it, worst start | Mean | Longest row of days without | Starts that never meet it |
|---|---|---|---|---|
| gong (two minutes of it) | 0 of 60 | 40 | 60 | 32 |
| wonder of the clock (45 s: counts as seen) | 0 | 15 | 60 | 72 |
| giant at dusk (three minutes) | 0 | 10 | 60 | 80 |
| night of the land (three minutes) | 0 | 45 | 60 | 24 |
| sunrise | 0 | 38 | 60 | 36 |
| sunset, the Hills walk | 0 | 38 | 60 | 36 |

Not in it: the second chance of a wonder in the middle between two, which comes only for somebody who has not seen it that week.

## Now: day of the land 1425 s, gong 1140 s, wonder 3420 s

| | Wanted | Days with it, worst start | Mean | Longest row without | Never |
|---|---|---|---|---|---|
| gong | 36 of 60, never three days without | **40** | 41 | **2** | 0 |
| wonder | once a week | 21 | 22 | 3 | 0 |
| giant at dusk | once in ten days | 15 | 16 | 4 | 0 |
| night of the land | twice a week | 44 | 44 | 1 | 0 |
| sunrise | - | 37 | 38 | 1 | 0 |
| sunset | - | 37 | 38 | 1 | 0 |
| rounds of `plays`, one land | - | 60 | 60 | 0 | 0 |
| `warm`, one land of three | - | 12 | 13 | 4 | 0 |
| `train`, one land of three | - | 3 | 3 to 6 | 18 | 0 |

Every built wonder, and every weather the sky has in an open land, is met from every starting time. The same limits hold with the true lengths of the three built
wonders and from a second starting date.

## Why these numbers

- Sixty land days of 1425 s are 85,500 s: a quarter of an hour short of a real day. Who plays a quarter of an hour goes on where she stopped yesterday.
- Gong, wonder and train leave the same quarter of an hour over, the warm kitten 72 minutes. The whole pattern of day, gong, wonder and giant repeats after 19 days.
- A wonder begins 540 s after a gong was due: the gong sleeps again, two quiet minutes, and the next gong is pushed as little as possible.
- 1430, as proposed, mends the giant and the night too, but with every gong tried (1130 to 1199 s) some start waits three days or longer for a gong.
- The giant books his sunset 20 minutes ahead. With 2 minutes a wonder often pushed him so far that he stayed away; with 1430 some starts then waited 14 days.

## What stays on the real clock

05:00 UTC, Saturday, 15:00 UTC, the cups. Also: a visitor at the ranch and a wish in the village count periods of hours since she was last there; nobody has to be there
at a certain time. Clocks shorter than five minutes (sheep, Express, whale) come several times in each visit.

## Saves

No migration. Days on which something was paid are compared with "is it another day"; numbers of the new clock are thousands higher at any time, so no old one is ever today.
Caps remembers the last sunrise with "later than": the first look brings one sunrise, as if she had been away.

## The nine Hills

`Event.pick` with 75 gongs a "day": never the same land twice in a row; from every starting time all 9 Hills are met within 54 days; all 27 of nine lands within 153.
