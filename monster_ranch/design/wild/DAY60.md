# Day 60 and day 120: when does it turn into a chore?

Written 25 December 2026 after `DAY2`, `DAY7`, `DAY14`, `DAY30`. Counted in the code as it lies in the tree today, not in the plans.
Words: *own day 1* = release day 0, a Saturday. Own day 60 is release day 59, a Tuesday. Own day 120 is release day 119, the Saturday of the Great Cup final.

**How it was counted.** (a) The real modules (`Calendar`, `Wonders`, `Turns`, `Home/Rules`, `Dreams/Weekly`) were run over 28 to 1,200 days. (b) The solver
(`design/fathom/economy.json`) played the casual and the regular one with the calendar as planned, and all three *as the code stands*: three lands for ever, 3 turned rules, 74 pieces of the week,
no dyed places, no shops, no lessons of the silver that nobody reads. Its keen person plays 180 minutes, ours 120; days for ours are marked *(guess)*. Hours of one person are the solver's choice, not a measurement of children.

## 0. The answer

| | Casual, 15 min | Regular, 52 min (2 x 26) | Keen, 2 h |
|---|---|---|---|
| First thin week | day 45 to 48 (only the caps go on) | day 54 to 59 | day 24 to 28 |
| **The chore begins** | **about day 80** | **day 47** | **day 44** |
| Why then | the last mouse hole on day 74, the last silver on day 79; no sleeper since day 62 | the third turned rule on day 43, floor 27 on day 43, the last night machine on day 38, no sleeper since day 29 | in one week (36 to 43) she eats all dreams: floor 36, all 24 places, all 118 pieces; no sleeper since about day 15 |
| Longest stretch without a new *kind* of thing after it | 7 days | 14 days (75 to 88) | 17 days, and no end in sight |

**With the nine lands on their planned days** the regular one's longest stretch is 7 days (78 to 84) and the casual one's 4. So the calendar carries this game, and only it. But a land is eaten fast:
the solver's regular player steps into Clay on day 64, pulls its cord on day 66, and has the rest by day 72. Between two lands lie 21 days. **After release day 126 the list is empty** (`content/Opening.luau:59`).

## 1. What repeats, and when

| What | In how many days it is the same again | Counted from |
|---|---|---|
| **Hour of the day on the ranch** | **0 days.** 1,440 seconds go 60 times into a real day, so whoever comes at the same hour always finds the same minute of the ranch's day | `content/Lands.luau:153`, `systems/land/src/shared/Ground.luau` `Hour` |
| **Giant at dusk** | 72 minutes, 20 times a day, always at the same clock times. Fifteen minutes from the same hour: **83 of 100 starting times never meet him in 60 days**; one sitting of 26: 68 of 100 | `systems/dusk/src/shared/Config.luau`, `Visit.due` |
| Wonder of the day | 3 scenes of 9 are built; each comes 9 or 10 times in 28 days | `content/Wonders.luau:76` |
| Guests (families of other lands) | the plan repeats after 18 days; all 45 pairs of family and land seen by day 6 (five lands: 90 pairs, day 24; nine: 288, day 45) | `content/Calendar.luau:155` |
| Turned rule of the week | 3 weeks | `systems/folk/src/shared/Turns.luau:46`, `systems/ring/src/shared/Laws.luau:33` |
| Champion under a turned rule | 3 weeks, **and locked: 9 of 27 pairs ever occur**, because both turn in threes | `Calendar.luau:184` |
| Gong | nine Hills in 3 hours; the turn moves on from day to day (well made, the pattern for everything else) | `systems/hills/src/shared/Event.luau:540` |
| Weather from the sky | 3 a land beside clear; she can wring out all ten herself | `systems/land/src/shared/Air.luau:68` |
| Dream of the week | 197 different ones in 201 weeks | `systems/dreams/src/shared/Weekly.luau` |
| A floor of a dream | never the same twice (seed); but the last new *idea* is floor 37, where lights go | `systems/dreams/src/shared/Make.luau` |
| Suction Night | never; nights are numbered without end. Last new trick: night 50 | `systems/night/src/shared/Rules.luau:105` |
| Tasks | the same 74 places, each on the same spot every day | `systems/tasks/src/shared/Rules.luau:92` |

| Promised list | There today | Missing |
|---|---|---|
| 9 lands | 3; six have a page and a kit each, no folk, Hills or tasks | 6 |
| 1,089 pieces of the week | the code works (`home/Rules.luau:281`), but takes pieces only from *other open lands*: **74**. Four lands 147, five 244, nine 872 | 1,015 |
| 1,296 pictures (36 friends x 36 first times) | 36 kinds and their callers; the photo lies there *only during the visit* (`Screens/Album.luau:4`) | the pictures |
| 27 friend Hills, 27 champions | 9 and 9 | 18 and 18 |
| 18 guests | 18 at a time, right | |
| 12 cup rules | 12 pictures (`Turns.luau:21`), **3** rules (7, 9, 10) | 9 |
| 15 giants, 12 wishes | 1 giant, 4 wishes; a second one is being built this night; `MORE.md` plans five | 10 |
| 24 places x 12 troubles x 12 wishes of dreams | all rows, all work | |
| 62 sleepers under caps | all | nothing after the 62nd |
| 690 dyed stripes | a sentence (`NUMBERS.md` 22.12); flags know done, well, clean (`tasks/server/Flags.luau:17`) | all |
| 5 lessons of the silver | 2 (holes joined, the Hill's round) | 3 |
| Shops of the folk | `built = true` in `Opening.luau:53`, but no server code asks for it: **on day 49 nothing happens** | all |
| Plans of the server, families born from dreams, seasons in the wild game | sentence; sentence; 2 rows, system off (`content/Release.luau`) | all |
| Care, raft, train, warm, kites, rounds on the lawn | a page (`MORE.md`), no folder yet | all six |

## 2. Four sessions

### Casual, day 60, 15 minutes (a Tuesday after school)

Home step 7 is reached this evening; nine to twelve lights; six floors deep in dreams.

| min | What the hands do | Why today | New? | Whom with | True by |
|---|---|---|---|---|---|
| 0 | walks through the yard, takes what four places have made | it grew since yesterday | no, the 60th time | | `home/Config.luau:62` |
| 1 | slides up the cap at her gate, one of the last two | one sleeper a day for her | **yes** | | `caps/server/init.luau:170`, `Firsts.luau:651` |
| 4 | puts the 7th step on the house: the letterbox, and a light | stars were full since Sunday | **yes** | | `home/Config.luau:32,73` |
| 6 | the flag on her new box goes up: something from the girl next door | the box is new | **yes** | a neighbour *in the same server* | `home/server/init.luau:1105` |
| 7 | the guest at the Dog's paw: she has had her four times | nothing else is near | no | | `Calendar.luau:155` |
| 9 | wrings a cloud over Toon and wins a friend in a look she lacks | the book has the gap | a colour | | `clouds/server/init.luau:339` |
| 12 | the ring at the camp fire | real team, new every day | the team | somebody who has gone home | `folk/server/Camps.luau:2` |
| 15 | goes to bed | | | | |
| | *The giant at dusk she has never seen: he comes at 15:54 and 17:06 (UTC), she plays from 16:05 to 16:20* | | | | **HOLE** (clock) |
| | *Tomorrow:* the last cap. The day after: nothing under it | | | | **HOLE** |

### Regular, day 60, 26 + 26 minutes

House finished on day 50, twelve lights, three full patches, all nine champions also under a turned rule, no caps for a month, about night 40 *(guess)*.

| min | What the hands do | Why today | New? | Whom with | True by |
|---|---|---|---|---|---|
| 0 | yard: four places, one egg | grew over night | no, the 100th time | | `home/Config.luau:62` |
| 2 | sunrise, no cap anywhere | | nothing | | **HOLE** `Firsts.next` gives nil |
| 3 | pulls the cord of Jelly, the lagoon breathes | once a day a land | no, the lagoon has breathed for her many times | whoever has a heart | `hills/shared/Cords.luau:46` |
| 11 | gong: Uncle Floe, second or third time | his turn | hardly | the server | `hills/shared/Event.luau:540` |
| 18 | a guest: his piece of this week she has already | one a week each | seldom: the pool is 74, at least 50 were there by day 30 | | **HOLE** `home/Rules.luau:281` |
| 21 | two scarf rings at the camp fire | the team of today | the habits | a stranger's three | `folk/server/Rows.luau` |
| 26 | *supper* | | | | |
| 26 | the bell: night 40, a trick every five nights | the number | two or three traits mixed anew | her friend rings along | `night/shared/Waves.luau:29` |
| 34 | a stranger's bell, her six lights; one more picture on the wall of twelve | she may since day 42 | **the ranch** she has never seen | a stranger | `night/Config.luau:21` |
| 40 | dream of three sleepers down to floor 36: four troubles at once | first time that deep | **yes, the last one** | two friends | `dreams/shared/Troubles.luau` |
| 50 | Small Cup, rule three weeks old | dusk | no | eight at the lanterns | `folk/server/Cups.luau` |
| 52 | *Tomorrow:* night 41 | | a number | | |

### Keen, day 60, two hours

Every list above is empty since two weeks. The solver gives her time to four things: camp fires (a quarter), dreams (a sixth), taking things out of workplaces, nights.

| min | What the hands do | Why today | New? | Whom with | True by |
|---|---|---|---|---|---|
| 0 | yard, and again every 12 minutes: she takes things out **about 27 times a day** | full shelves | no | | `systems/work` |
| 5 | fire after fire in three lands, scarf 40 to 50 hands long, there it ends | the row | habits of other people | strangers' teams | `folk/server/Rows.luau` |
| 35 | three cords, three wonders | once a day each | no | she lights them for beginners | `Cords.luau` |
| 55 | three nights, past number 80 *(guess)* | the number | nothing since night 50 | friend | `night/shared/Rules.luau:112` |
| 75 | dream of the week, floor 40 and on | same for everybody | the rooms | two friends; 100 names on a list | `dreams/Config.luau:22` |
| 100 | shows a beginner the lake and lends eight lights for his first hill | he stands there small | **his face** | a beginner | `big/server/init.luau:834` |
| 110 | nothing of it stays with her | | | | **HOLE** (found in `DAY30.md`, half a day) |
| 120 | *Tomorrow:* the same, one deeper | | | | **HOLE** |

### Regular, day 120, 52 minutes: the best evening since day 35

| min | What the hands do | Why today | New? | Whom with | True by |
|---|---|---|---|---|---|
| 0 | yard, camp fire, a cloud | | no, about the 190th time | | |
| 10 | on every square eight lanterns as large as houses | **the final**, announced for a week | **yes** | the whole server | `Opening.luau:58`, `folk/README.md:22` |
| 14 | three rounds with *eight* lights: one hill, or two houses and two horses | nobody has played a cup with a hill | **yes** | seven others | `folk/server/Cups.luau` |
| 34 | wins or loses; the belt has 3 patches of 12 | nine rules are pictures | no | | **HOLE** `Laws.luau` |
| 38 | sees that all nine of the page are there except the six lands | | | | **HOLE** `Opening.luau:47` to `59` |
| 45 | her oldest picture: the leap of day 1. The patch is there, the photo is not | she looks back | | alone | **HOLE** `Album.luau:4` |
| 52 | *Tomorrow:* Sunday. The next large date in the code is none | | | | **HOLE** |

## 3. When each has seen all, and what she still wants

| | Last new thing (code as it stands) | What she still wants |
|---|---|---|
| Casual | a deeper dream every second week; else day 79 | step 10: the ranch gets up and walks. She has step 8 on day 109. **This wish holds her; do not shorten it** |
| Regular | floor 36 on day 60; the Great Cup on day 120 | the belt with twelve patches, of which nine cannot be won; and to be *needed* by somebody |
| Keen | about day 43 | nothing that has a shape. Numbers: scarf, night, floor. And other people |

## 4. What is a chore

Same hands more than thirty times, result no longer felt. Times up to day 120 (keen: day 60) from the solver.

| What | Casual | Regular | Keen | Since when it is empty |
|---|---|---|---|---|
| Taking things out of workplaces | 169 | **630** | **1,662** | since step 10; nothing wants the things any more |
| Morning round through the yard | 139 | 187 | 95 | when the same four things lie there: about day 20 |
| A wild one in a great weather (looks) | 143 | 340 | 410 | after the tenth look of a family; the 90th is a colour in a book |
| A guest | 74 | 74 | 73 | whoever takes every guest has 50 of the 74 pieces after 30 days, 64 after 60; the last ten take 90 days more |
| Fire of the day | 117 | 179 | 141 | **not empty**: other people's habits. The proof that remedies made of people last |
| Nights at strangers' | 0 | 308 | 76 | the ranches stay new, the pay does not matter |

*Rule of thumb out of this table:* what comes from a list is empty after one round; what comes from **another person** or from **a law laid over a known place** is not.

## 5. Seven remedies

No new number to fill, no list of duties, nothing lost by staying away, nothing for sale. In this order.

**1. The sunrise dyes a known place** (first; `NUMBERS.md` 22.12, parked there, with three things added)
- *When* the sun rises, *then* in every open land one of its task places lies under a small weather of its own until the next sunrise: 74 places x 10 weathers = 740. Same for everybody. The law of that weather holds inside the circle. *When* she wins there, her flag there gets a stripe of that colour. For everybody from release day 21 on; not only once her caps are gone.
- *Added:* **which one** comes from the count of sunrises: place = `n % P`, weather = `(n % P + n // P) % 10`. A plain `n % 10` would give each of Toon's 30 places one and the same weather for ever. And it needs remedy 2: whoever plays 15 minutes at the same hour is offered 35 different pairs in 60 days without it, 291 with it. **The size turns:** the law must change *who should be big* there, else that pair is left out (frost: a herd walks over the river, so nobody lies across). **A stripe remembers whom she won it with:** two colours in one stripe.
- *System:* `tasks` (`Flags.luau`, `Rules.places`), `clouds` (its laws hold for a land today, they must learn a circle), `caps` for the sunrise. *Size:* middle; three laws first, then the rest as rows.
- *Seen without reading:* a column of coloured weather over a place she knows, 300 studs away; snow on one mushroom in summer.
- *Casual:* one place on her way, 3 minutes; no pair twice before day 74. *Keen:* three at each sunrise, and the flags with ten stripes as a wall of colours.
- *Abuse:* waiting on the spot for the next one: allowed, it pays what the task always paid (once a game day in full). *Pressure to collect:* no counter, no "7 of 10"; a pair comes again.

**2. The ranch's day is ten seconds shorter**
- *Done as D169, with other numbers:* a day of 1425 seconds, a gong every 1140, a wonder every 3420 (`previews/reports/clock.md`). With 1430 some starts still waited three days or more for a gong.
- *When* `Lands.DAY` is 1,430 instead of 1,440, *then* the hour on the ranch slips by ten minutes a real day. Whoever plays 15 minutes at the same hour then meets the giant 9 to 12 times in 60 days instead of never, and nobody goes without a sunrise (today 38 of 100 starting hours do, at 15 minutes).
- *System:* `content/Lands.luau:153`, and the plain 1440 in `systems/work/src/shared/Config.luau` and `Rounds.luau:34`. *Size:* small, but **before release**: stored counts of sunrises move afterwards.
- *Seen:* yesterday it was noon when she came home from school, today the sky is red. *Casual:* the whole reason. *Keen:* nothing. *Abuse:* none; whoever waits for him still knows when he comes.

**3. The turned rule walks past the champions**
- *When* a round of rules is through, *then* the list moves on by one: `(week + week // #list) % #list`. With three rules all 27 pairs in 9 weeks instead of 9 for ever. *Then* rules as rows in `Laws.luau`, one every third Saturday from day 70 on, first the simple ones of the twelve: small beats big (1), nobody becomes a horse (2), the body you bow with is the body you keep (4), one monster does it all alone (6).
- *System:* `folk` (`Turns.of`), `ring` (`Laws`). *Size:* small for the turn, a day for each rule. *Seen:* the champion stands on his head and wears the picture of the rule on his hat.
- *Casual:* one ring a week that wants a new thought. *Keen:* the belt can be finished. *Abuse:* losing on purpose with a friend: a patch asks for a won cup with four people or folk in it.

**4. What crept out under the hem**
- *When* a guest brings his piece, *then* it may come from a land that is still folded: `Rules.brings` looks at all 109 rows with a price, not only at those of open lands. **74 become 290 with three lands** (109 rows x 3 stuffs, less the 37 in their own stuff).
- *System:* `home/Rules.luau:281`, one condition; the kits of all nine lands exist. *Size:* small, plus memory: load a kit when its piece stands. *Seen:* he drags in something with snow on it, and nobody here knows snow; from that land a thread leads to the hem.
- *Casual:* hardly a guest twice with the same piece. *Keen:* more than half a year of guests. *Abuse:* none; one a week a guest as today. *Danger:* it gives the new lands away: at most every third piece, and never their largest.

**5. Somebody else's dream**
- *When* she has won at the camp fire of the day, *then* the three there fall asleep and a bubble stands over them. In it is **the dream of these three**: place, trouble and wish out of their bodies, three floors, with sizes *she* brings. A real person's team, another one each day, in each land. From own day 15 on (dreams).
- *System:* `folk` (`Camp.row` has the three bodies), `dreams` (a kit out of three sleepers is what it does). *Size:* middle. *Seen:* the bubble, in it a small picture of the place.
- *Casual:* three floors are 5 minutes, without three beds of her own. *Keen:* three dreams a day that she cannot choose. *Abuse and safety:* the shelf holds no name and no user id, on purpose (`folk/README.md:30`), and that stays; nothing is taken from the sleeper; pays like any dream, the first of the day in full.

**6. Then and now**
- *When* a friend walks by the place of one of its first times and that is 30 days ago or more, *then* it pulls at her sleeve and does there what it did then, small as it was, as a shadow beside itself. *When* she does it again **in another size**, a second stitch goes round the patch, with both sizes in it. At most one an evening, never called for from afar.
- *System:* `friends` (saves land, size and day of each first time, `server/init.luau:5`; the exact spot is **NEW**: two small numbers), `dreams/Past.luau` has the gestures. *Size:* middle. *Seen:* a small see-through self that jumps.
- *Casual:* her own story after a long pause, the best welcome there is. *Keen:* 36 kinds for each friend, but only by walking about. *Abuse:* none worth it: no stars, no light. This also replaces the photo that cannot be kept.

**7. After night 50 the weather comes along**
- *When* the night is 51 or higher, *then* one of the two traits gives way to the law of a weather: 9 traits x 10 laws = 90 pairs, out of the number alone. In frost they come over the pond, in shadow whoever is a kitten is not seen.
- *System:* `night` (`Waves.traits`), laws from remedy 1. *Size:* middle, after 1. *Seen:* it snows on the ranch when the bell rings. *Casual:* only as a guest of others (a guest needs no night of her own). *Keen:* day 33 to about 70, then the pairs repeat, and that is fine. *Abuse:* a night is paid by waves as today.

**Build number 1 first.** It is the only one that gives all three people something new *on every visit*, it needs no new place, creature or land, it repairs three holes at once (sunrise without a cap, the same spots, weather that is only a colour), and 7 lives from it. Its first hour of work is number 2, one constant, which has to be changed before release anyway. Number 4 is one line.

## 6. The updates from day 42 to day 180

**First a warning.** Painted Forest (21) is not built, nor is any later land. If lands come late the order below stays, and what needs no land moves forward. A row may not say `built = true` before somebody has walked in (shops, day 49).
Rhythm: **a land, a week later a law, a week later something between people.** So she always sees the hem of the next land while she plays.

| Release day | In `Opening` | What I would put beside it | What is in sight then |
|---|---|---|---|
| 42 | Fluff Peaks | its guests double the pairs; pieces from under the hem (4) already show it | a chimney and a basket at the gate |
| 49 | shops: **no code** | build it, or set the row to false; third or fourth giant (`MORE.md` 8) | somebody measures the square with a plank |
| 56 | plans of the server: not built | somebody else's dream (5) can stand here alone if plans are late | red dust at the hem |
| 63 | Clay Canyon | fifth giant | a new picture on the cup's board |
| 70 | empty | turned rule 4 (3) | a shadow beside her oldest friend |
| 77 | empty since the shops moved | then and now (6): she has 30 days behind her | something glitters at the hem |
| 84 | Foil Fair | | |
| 91 | empty | turned rule 5; night weather (7) | the Dog's collar has a second bell |
| 98 | a new kind of wonder (`NUMBERS.md` 16.8), no row | two wonders in one evening, at the seam of their lands: the cushions hide *in* the lagoon | a spotlight walks over the hem |
| 105 | Film City | the photo wall: her own patches as a film | eight lanterns are being built |
| 112, 119 | Great Cup, final | turned rule 6 | the moon stands lower every night |
| 126 | Moon, **the last row** | | the hem closes in a ring: where does it go? |
| 133 | nothing | the ring of nine: her ranch walks once through all lands, eight sleeping places, guests along the way | |
| 140 | nothing | first family born only in somebody else's dream (the five comic babies are modelled, no row yet) | the shadow of a second one in the bubble |
| 147 | nothing | turned rule 7; sixth giant | |
| 154 | nothing | the first three lands in another season: `content/Seasons.luau` has two rows, its system is off | |
| 168 | nothing | second dream family; a night in a land instead of a ranch, the whole server at one bell | |
| 182 | nothing | second Great Cup, now under seven rules instead of three; its patches fit the same belt | |

A land costs weeks and holds a regular player for eight days; a law costs days and lies over everything that exists. **From day 126 on build laws, not lands.**

## Proofs not named above
- Solver: `lands = 3` for ever; levels on day 121: casual home step 8 (day 109), 81 looks, 24 dream pieces, regular 113 looks, 307 strangers' nights, scarf 19; keen on day 61: all 118 dream pieces, scarf 50.
- `content/Opening.luau:43` to `59` dates; `systems/village/README.md` "not built: shops"; `content/Hearts.luau` its 32 bits are full: a 33rd kind of heart needs a second number.
- The clock: `Visit.due` runs on 18.4 minutes plus steps of 4,320 seconds; every 5th minute of a day tried as the start, 60 days each, at least 3 minutes with him left. Real children come a little earlier or later, so "never" is "seldom" for some of them.
- Not checked: how the laws of the weathers behave in a circle, the memory of the kits in remedy 4, anything in Studio.
