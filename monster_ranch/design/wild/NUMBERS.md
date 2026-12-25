# The numbers and the machine (lead, 24 Dec 2026)

Goes with `DESIGN.md`. Starting values for the simulator. Where the simulator says a wall or a hole, the design is asked first, then the number.

## 1. What a player gathers

| Thing | Source | Use | Ceiling |
|---|---|---|---|
| **Own Big** (pool) | 1 at the start, 3 with the first new friend (minute 1:25), then +1 for each great moment of section 14.1 (the first: Toon's Hill, 60 to 75 min); up to 8 more borrowed from things for 90 s | sizes everywhere | 12, for ever |
| **Friends** | thirty ways | team, work, home Big (+1 each), eggs, dreams | 36 families x 9 stuffs = 324 pages |
| **Memories** of each friend | the first time you two do a kind of thing (36 kinds); all three of the team get it if they are there | what it can hold: 3 horse, 8 house, 20 hill; turn up in its dreams | 36 |
| **Trust** of each family | the win +1, a loved pop or the Big given back +1, its favourite treat +1 (22 F.35) | full (2, 3 or 5 hearts): it comes along; later ones need one holding | full |
| **Stars** | everything active: about 90 a minute, the same in hour 1 and hour 100 | workplaces, home steps, dyes, clothes, hats, folk's shops | none, prices are flat |
| **Stuffs** (nine kinds) | picked up while walking (about 5 a minute in its land), mouse holes, workplaces, visitors' gifts | home steps, nests, ranch toys, dyes, server projects | the store |
| **Treats** | garden and oven | trust, lures, a favourite snack is a memory | 30 in the basket |
| **Things** | shrink it, pocket it; dream things; Hollows | building in four sizes | bag 12, later 60; home 40 to 300 pieces |
| **Hearts of a land** | fourteen hearts of *different* things, ten fill the patch (section 13.1, `content/Hearts.luau`): what the Baron did here 1 1/2, three small things of the wrong size 1/2 each, three champions 1 each, its four families 1/4 each, its six mouse holes 1/6 each, one helped Hill 1, its own game 1, the picture of its whole shape 1. Doing one of them again gives none | 2, 4, 6: its three champions come out; 2 also: a bed for your giant there; 6: weather and wanderers; 8: the footprint. **The chord of its Hill, hence +1 Big: 6 in the first land you sew, then 7, 8, 9, from the fifth on 10** (counted by lands sewn, whichever they are) | 10 each, 90 in all |
| **Depth** | dreams | rarer dream things and families, a mark on the bed | none |

Nothing here multiplies anything else. No bonus percent anywhere.

## 2. Activities in time and pay (starting values)

| Activity | Time | Stars | Also |
|---|---|---|---|
| ring with a wild one (kitten 1, horse 2, house 3, hill 4 bodies of 2 stars) | 12 / 20 / 28 / 40 s | 15 / 30 / 50 / 90 | holding 8 s, trust 1 to 3, stuff 2 |
| ring with a rival (3 against 3) | 75 to 100 s | 150 | frees a bagged monster |
| champion (three a land) | 2 min | 250 | 1 heart, a title, a thing |
| mouse hole | 45 to 90 s | 90 | a rare thing or a stowaway, stuff 6; once a game day a lost egg lies in one of the six |
| wrong-size problem (gap, wall, plate, plug, balance, flock, noise, light: 8 kinds x size x stuff x power) | 40 to 150 s | 100 | memories; the first three in a land half a heart each |
| race, herd, trail, seek (sumo, raft and the like: `content`) | 45 to 110 s | 135, 150, 150, 120 (22 F.34) | memories, looks |
| dream | 90 s a floor, 3 to 5 floors | 110 a floor | one dream thing, memories for all sleepers, depth |
| Hill (server, every 20 min) | 5 min and 10 min Hollow | 500 the first of a real day, then 150 | 1 heart once a land, its cub, Hollow things |
| called Hill (own chord, 1 to 6 players) | 6 to 8 min | 600 the first of a real day for each Hill, then 150 (22 F.27) | the land's Big the first time, and only from a called one |
| leap (seesaw) | about 45 s with the way | about 40, ten a game day in full (22 F.33) | another land |
| home: showing work, building, bath, visitors | as long as you like | 45 for each new kind of thing that finds its place | works on while away |

## 3. Ring

Beat 2.4 s for a hill, 2.2 house, 2.0 horse, 1.8 kitten: the smaller it gets, the quicker. The wild one changes 0.5 s after the clash in hour one, later up to 1.4 s after it (0.6 s left to answer), old ones change twice. Must change every beat. Wild: 2 stars a body, old ones 3. Yours: 3 stars and it rests until the fight is over. Power: ready after three beats in the ring, once a fight for each monster (never twice: that would be strength by hours played). **`RING.md` is the rule now, measured; this section is the short form.** What pops out of the wild one's body (house to horse 2, horse to kitten 1, hill to house 5) is yours for 90 s.
Biggest size in the ring = what your Big allows *and* what this monster can hold. A side with less Big has fewer bodies to choose from: 1 light: two bodies, 3: three, 8: four. Kitten beats house and hill, so nobody is ever without an answer.
Checked with a solver (`scratch stars2.py`, 24 Dec): with four bodies each, equal players use 33 / 18 / 13 / 36 %; somebody who reads half of the changes beats a random thumb 89 to 91 %, nine of ten 98 to 100 %; random against random 50 %; three stars last 4 to 5 beats when ties are decided by the beat. Whoever answers the *old* body instead of the new one loses 3 of 4: so the new body must be loud, large and early.

## 4. Friends

First sight of a family fills a corner of its page; a friend in a stuff fills one page (324); all four bodies seen, 36 memories, a duet and a dream together are the corners. Wild density: 600 on the server, 60 to 70 a land; natural size 25 % kitten, 60 % horse, 12 % house, 3 % old ones as tall as a hill.
Hearts needed: the 18 families of rarity 1 and 2 need 2, the 9 of rarity 3 (shy) 3, the 9 of rarity 4 (legends) 5. A normal first meeting gives 1 (won) or 2 (a loved pop or the Big given back), with its favourite treat 3 (22 F.35). So a common one comes along at the first or second meeting, a legend after two to four, and each of the thirty ways gives full trust at once.
How fast: 4 friends in the first hour, then 2 to 3 new ones an hour, all 36 families after about 15 to 20 hours. Then stuffs and coats (section 13).

## 5. Nests: how pages are filled for a year

Two friends who share three memories lay an egg, and another one each time they have lived something new together (no clock; section 13.2). Family of the first, coat of the weather it was caught in, else of the second, **stuff of the land where it hatches**: carry it there for 40, 60 or 80 minutes of play (common, shy, legend). It has **three wishes in its life**; each one granted takes a sixth off and is a memory for the two, so with all three it is half the time. Or lay it at home into 40 units of that stuff: **one egg a real day hatches there over night, the one beside the biggest sleeper** (who sleeps big is the evening question once more). It hatches as a kitten that can hold nothing yet: it grows up by memories, about 80 minutes of doing different things together until it can be a hill.
Other sources of a foreign stuff: the guests of the week (section 13.4), the first dream of a day, a way (at most one a day), gifts and swaps between friends (both confirm, 5 seconds, history kept).
A regular player gains 3 to 4 pages a day after hour 20. 288 pages: three months. A daily three-hour player: five weeks. The coats go on for years.

## 6. Home

(Changed 16:50Z after the four home designs; `HOME.md` says why.)
Steps 1 to 10: workplaces that *work* 2, 3, 4, 5, 6, 7, 8, 9, 10, 12 (as many as one likes may stand); crates hold 2, 3, 4, 5, 6, 7, 8, 9, 10, 12 hours; pieces 40, 60, 80, 110, 140, 170, 200, 230, 260, 300.
Steps 2 to 4 take raw units, 5 to 10 stones, one stone is three units pressed at home. (2) 20 of one stuff, 300 stars; (3) 30 of two, 900; (4) 40 of three, 2,000; (5) 67 stones of four stuffs, 4,000; (6) 109 of five, 7,000; (7) 160 of six, 11,000; (8) 234 of seven, 16,000; (9) 334 of eight, 24,000; (10) 510 of nine, 36,000.
Meant to be reached at: 25 min, 1.2 h, 2.5 h, 5 h, 9 h, 15 h, 24 h, 40 h, 65 h.
**Lights of the home** = families that live here (+1 each, 36 at most) + 2 a step: 56 at the end. Things, workers and the giant all cost 0, 1, 3 or 8 of it; the giant looks at 1, stands at 3, walks at 8. At most three things as large as hills. A thing may drink from the owner's or an invited friend's hand for 90 seconds.
**Work:** one place makes one work, each time: 20 minutes as a kitten, 40 as a horse, 3 hours as a house, 8 as a hill, and takes 1, 3, 8, 20 armfuls from the crates. Crates fill 1, 2, 5, 12 an hour. Up to four notes (played together, favourite snack, friend beside it, the right weather), each a quarter quicker. Then the work waits; nothing spoils.
**Building:** a copy costs 40 stars and 2 stuff, a toy its own price, a brick 5 stars; bricks are free at horse size. A tower at most 12 things or 300 studs, 24 rooms, undo 20 steps. 45 stars for each new kind of thing that finds its place, 15 for each new kind in a chain, once.
**Suction Night:** 12 lights awake and 6 more a guest, lent up to 8 by the giant to a home that has fewer; 75 stars a wave for 15 waves of a real day, half for the next 15, then nothing (17.4).
Visitors: every 6 hours of real time 1 to 3 come, chosen by what stands there (stuffs, sizes, ponds, sounds). They try one thing and leave a gift, a thing and never stars (22 F.32); what they liked three times makes them stay.

## 7. Dreams

Floors: 90 seconds, 3 at the start, 5 from depth 6. **The Big of a floor is the same for every dreamer, whatever they own awake** (somebody on the first evening and somebody in the second year dream together as equals, and a first dream shows what twelve feel like). Big allowed: floors 1 to 2 twelve, 3 to 4 eight, 5 to 6 four, 7 to 8 three, 9 and deeper one; every ninth floor starts again with twelve and one more trouble. A sleeper gives its power to the whole dream for three seconds, 8 times as a kitten, 6 horse, 4 house, 2 hill; then it wakes and is out. Nobody left asleep: the dream ends softly, everything found is kept. Next time you may start on any floor down to your record.

## 8. Loops

- *Seconds:* see, change size, something answers (pop, note, thing moves).
- *Minutes:* a wish on the horizon, a way that needs a size, a stuff or a power, a find, a new friend or thing, another wish seen from up there.
- *Session:* one land's hearts, one Hill or dream, home: build, set the evening's sizes, an egg for the next land.
- *Weeks:* 324 pages, depth, all lands at ten hearts, home steps, cups, the walk, a new land.
- *What pushes back:* few lights (big here means small there); a hill is slow, cannot enter, is tickled; what you borrowed goes home; the more pages, the fewer missing ones wander by themselves, so you must choose where to hatch; a full store waits; every dream floor allows less.

## 9. The laziest cheats

Forged size: the server owns lights and sizes. Forged answer in the ring: only bodies you may have, one a beat, closing time by server clock with 150 ms grace; the tap time counts for ties only and is clamped. Farming one weak wild one: a monster remembers you for the day, pays once, trust once a day for each. Standing at a Hill without helping: pay by help (right sizes, pulled seconds), at least one. Script that walks: stars only for things done, never for time. Swapping scams: both see the body, five seconds, back within a day if both agree. Second accounts: gifts only of what is in the book already twice.

## 10. What a player does at...

*Minute 10:* rides a horse-sized budling, has just put a mushroom house into the pocket. Next minute: put it down at home and make it big. Tonight: the hill with the door in its toe. This week: that mountain with the face.
*Hour 2:* team of three, Toon's Hill is a friend, 4 Big: a house and a horse at once. Fire in the Plush Hills on the horizon. Wants: a cat of jelly. Must decide: Jelly Lagoon with the egg, or home first, because the store is full of treats.
*Hour 10:* own hill for the first time; six lands; seven workplaces; dream floor 9; the first cup with four Big; two friends come over to wake the Hill of the Moon.
*Hour 50:* 130 pages; the ranch stands in Foil Fair this week because balloon eggs are wanted; builds a bath for giants; depth 31 with a friend; teaches a newcomer and gets a photo for it.
*Hour 200, Tuesday, 15 minutes:* visitors at the gate (one wears a stuff the book has never seen on that family), a gong from Clay Canyon, tonight's dream with the memory of last week's Hill, and one light left burning by somebody.

## 11. Changes after the first paper play (14:50Z)

- Pool steps are **1, 3, then 4 to 12** (one for each great moment, section 14.1). With 1 or 2 lights a horse cannot be beaten by anything (only a tie), and most wild ones are horses; with 3 the triangle kitten, horse, house is complete from minute 8.
- The first friend is Big Mama herself, shrunk to a kitten. She can hold a hill from the start; what is missing is Big. Having her at full height again at 8 lights (about hour 10) is the first great wish of every player, shown in minute one.
- The first fight is written: a house with one star already, then kitten, horse, kitten; answers kitten, horse, house, horse (`RING.md` 1.9). Four beats show the whole triangle, and from the second one on a wrong body is lit too.
- A wild one with one light has two bodies and must change: it can only alternate. That is the training partner. Three lights: a guess or a look. Eight: all four.

## 12. Decided after the catalogue of activities and ways (15:00Z)

1. **Hearts by rarity** (now 3 / 3 / 5 / 8: 18.1)**:** 18 / 9 / 9 families need 2 / 3 / 5 hearts (`content/Lines`: rarity 1 and 2, 3, 4).
2. **Who lives only in dreams:** the completely original families (Onceling, Usling and those that follow). Each is dream-born and has a place of its own among the dreams. Until they are in the game, deep dreams show the 36 families in foreign stuffs.
3. **The two others of your team** run behind you as kittens (0 lights). *Set*: put one down where you stand, in a size you pay for; it stays there and holds its place (a plank, a fence, a weight). *Whistle*: it comes back, its lights too. Farther than 260 studs away it comes by itself. Their lights are your lights: big there means small here.
4. **What you leave out there** (a print that fills, a bowl, a nest) is kept with you: up to three marks in your save, each on any server you join.
5. **When all 36 families are friends**, the thirty ways bring them in stuffs that are missing in your book: of this land any time, foreign ones at most one a real day.
6. **Equal lights:** games between players hand out their own lights and lift the limit of what a monster can hold; your own lights wait outside (`Big:Play`). A newcomer and a veteran are the same there.
7. **Nests stand before the second land opens**, because they are the main source of foreign stuffs.
8. **Never:** changing the monster you ride while in the air (its size: any time), throwing anything at a wild one, free drawing.
9. **The first evening is that of `lands/toon.md` section 8** (15:10Z): first friend and 3 Big at 1:35, first pocketed house at 9:00, home at 10:00, the gong at 19:30, a borrowed hill at 32:00, the eye at 43:00. Where another page says otherwise, that table wins.

## 13. The long run (15:55Z, after the simulated players of `SIM.md`)

What they showed: everything was there, and it was used up. All families after 7 to 9 hours, the book after 55, and then nothing; rings only 2 to 5 % of the evening. Reason: a page, a heart, a land was *one event*. Now each of them is a meeting of choices. No new system is needed for 13.1 to 13.8.

1. **Ten hearts are ten different things.** Twenty pieces, each once (`content/Hearts.luau`, table in section 1): fourteen hearts, ten fill the patch, so four may be left out; her Hill answers earlier, from six in the first land. Without at least two champions it cannot be done. So every land shows all it has. The square of a land hangs as a patch at its seams and in the book: twenty little pictures, sewn or not. No list, no arrow.
2. **An egg is a small tourist.** It looks out of its hole and *wants to see something*: a picture above it. See a ring won here. Ride through a mouse hole. Stand on the head of a hill. Hear three sizes sing. Get wet. Meet another egg. The places it leans to today are one kind of wish. It has three in its life, one after the other. A wish granted: it cheers, a sixth less to wait, a memory for the two; stroke it, and it thinks of the next. The clock runs as well, so nobody gets stuck.
   No nest rests any more: an egg comes when the two have lived something new together since the last one. New things done with a team are what eggs are made of.
3. **An egg has three choices: family, land, weather.** Whoever carries it for a whole minute through one of the ten great weathers (they are finished: thunder, frost, rainbow, golden, shadow, candy, comet, aurora, ember, prism) hatches somebody who wears it. 36 families x 9 stuffs x 11 looks = **3,564 patches**, eleven on every page. Weather is the same on all servers at the same moment, a hill sees it from three lands away: *it is snowing over Clay, who has an egg?*
4. **Guests of the week** (`content/Calendar.luau`, new every Saturday). In every land its own four families live, and each week two foreign families in the stuff of that land, the same everywhere: 18 pages a week that can be won in the ring and held. After sixteen weeks everybody has been everywhere. This is what the ring is for, for months.
5. **Your three walk on while you are away, and fight as you fight.** The server counts what you choose after what (17 situations: the first beat, or one of 4 x 4 pairs of last sizes; 4 small numbers each). Rivals on the roads are the real teams of other players with their habits. What your three did is told by things at home (DAY2); **the owner of a team is never told that somebody fought it** (folk, 22:00Z). [*simulated*: a thoughtless thumb wins 58 % against such habits, half attention 78 %, a reader 90, in the third fight against the same one 94.] Nobody loses anything, ever. One camp in each land, seen by its smoke; a new one at sunrise.
   Whoever wins gets a **jar of the weather** that the rival's scarf shows, and opens it above an egg. So rings lead to coats, coats to eggs, eggs to lands.
   Ribbons: three wins sew the next one on; none is ever taken off; each season begins a new cloth, the old one hangs at home.
6. **Champions travel.** After a land's three are beaten they return: each week three of the 27 walk the roads under the turned rule of the week, with a jar and a stitch.
7. **The first of the day.** The first dream of a real day brings somebody for certain (a family you miss, else a page). The first gong pays 500, later ones 150 (wonders and called Hills alike: 22 F.26 to 28). No streak, nothing is counted up, nothing is lost by staying away.
8. **A way brings each of its families once;** for a family you know it brings its egg, wearing the weather of the moment. Where it hatches is up to you.
9. **The dream of the week** is the same for everybody: one seed, how deep did you get. The deepest of your friends stand at your bed as little night lamps.
10. **The second sewing.** After a land has given its light its square goes on in silver, ten more for each land: 12, 24 and all 36 families in its stuff; its three champions under a turned rule; its wonder of the week seen; somebody born there in its own weather; its Hill called and ridden; all six holes in one go. Pays with the thread of the land (dyes, looks) and old things for the last home steps. 90 goals between hour 15 and hour 150, all from things that stand.
11. **Chapters** (twelve pages) let you invite one page of your choice as your own guest for a week.
12. *Later, first addition after the base game stands (parked, but rows are made so that it fits):* **rooms by players.** Build one dream room out of your own pieces, ride it through yourself, seal it. From floor 3 on every third floor of a dream is a room by another player; each one who gets through leaves its builder a light in the window. Only pieces, no text, no pictures.
13. *Later:* **the Mountain.** Three players pour 24 lights into one monster: a fifth body, 300 studs, for 90 seconds, together only. The one new body after the twelfth light.

**Where the pages come from in a week** (starting values): regular player: about 10 of 18 guests, 10 eggs, 5 first dreams, 2 ways: 27, so 288 in eleven weeks. Heavy: 18 + 35 + 7 + 3: 63, so five weeks. Casual: 3 + 3 + 3: nine.
14. **Something new every Saturday, for ever** (16:30Z; the simulated players had none after day 60 to 90). Each of the 18 guests (a guest stays **three days**, not a week: 21.4), held for the first time that week, brings **a piece for the home in the stuff of the land it visits**: a plush trampoline, a teapot of foil, a slide of moon rock. 121 pieces x 9 stuffs = 1,089, never the same twice. The three champions on the road come back with a habit and a hat nobody has seen. The dream of the week gives nothing on top (its own memory and the lamps of the deepest friends are enough). And ring ribbons count at most three a week, so they are a walk and not a night shift.

**Played again at 16:30Z** with hearts 6 to 10 and the slower eggs (120 days; heavy 60): regular: first land 1.4 h, own hill 10.1 h, nine lights 17 h, all families 16 h, the book full on day 96. Heavy: own hill 4.6 h, nine lights 14.8 h, families 10.8 h, book day 36. Not in it: pieces of the week, work, building, Suction Night. Next round with those.
**What must be true in the simulation:** all lights not before hour 12 (heavy); rings at least 15 % of the time in every week; no single activity above 35 % after day 14; nobody ever three days without something new in 120 days.

## 14. Decided after three critics and the third simulation (17:20Z)

1. **Lights 4 to 12 come from four kinds of play.** +1 own light each: the called Hill of every land (nine), **home** steps 3, 7 and 9 (the giant under you gives one of his), 25, 50 and 75 **pages** of the book, 9, 18 and 27 wins over **champions** (each once a week). Eighteen chances, the pool stops at 12; what comes after that is +1 light of the *home*. A hill of one's own needs any five: **two of the four kinds of play are enough, whichever two; one alone ends at six lights** (a house and a horse at once). So nobody has to do any one of them. (Numbers changed after the fourth simulation and the exploiter, see 17.1.)
2. **No land is ever locked.** One can walk into any of them from minute 10. Where something is asked "of three lands", it is their stuff that is asked, never their light.
3. **Weekly things feed the story.** A guest who becomes a friend sews "first friend of this family" on the patch of its own land (a quarter heart, once), a returning champion his own piece, after that the silver one.
4. **Guests come every morning, two or three, and each stays seven days** (18 a week). Saturday keeps the new pieces, the ribbons and the turned rules.
5. One server plan a week, not three. Half pay from the 16th *wave* of a real day on, none from the 31st, whatever the bell.
6. **Around a woken Hill** everybody who helped has a round of eight lights (`Big:Play`, own lights wait outside) from the last pull for **90 seconds**: the great photo. Then his light goes back to him. The Hollow stays open for the rest of ten minutes, and its door is a mouse hole: whoever wants to be first in there makes herself small while the others still stand about as giants.
7. **Lights of the home count families, not friends:** the first of each family that lives there is a light (36 at most), 2 more a step.
8. A thing whose light somebody has borrowed grows again only when that light is home. What must stay equal, for every source by itself: lights in it + lights lent from it = what it cost.
9. Whoever dreams always gets a place: twenty of them, one for each player.
10. The same thing never gets dearer because one has more of it. The ten steps of the home are ten different things with ten prices, not one that rises.
11. **What a phone draws in a crowd:** your three, the woken Hill, whoever you fight or carry, and the monsters that the three nearest players *ride*. All others are one flat body in their colours; the two who run behind other players are not drawn at all; hills farther than 200 studs are one body without fur. The proof is a gong with twenty bots, sixty monsters, twenty hills and three ranches in view: 30 pictures a second and at most 600 MB on the weakest phone.

### What the first release is

| | in the first release | the updates after it, in this order | only if there is time |
|---|---|---|---|
| World | **three lands, finished:** Toon Meadows, Plush Hills, Jelly Lagoon | a land every three weeks: Painted Forest, Fluff Peaks, Clay Canyon, Foil Fair, Film City, the Moon | nine wonders, giants at dusk |
| Hills | the gong, and the Hills of these three lands | the Hills of each new land | server plans |
| Friends | 12 of the thirty ways, eggs, moving in, **guests from under the cloud** (16.2) and silver goals (16.6) | the other ways, one with every update | invitations of a full chapter, looks of the weather as a goal |
| Battles | wild ones, nine champions, old hills, friends hop in, camps of rivals | Small and Great Cup, returning champions | rivals that fight like a real player |
| Home | building, work, wishes of visitors, chains, steps 1 to 10, the walk to the three lands | Suction Night, shops of the village | corners (cut: wishes and pieces do the same) |
| Dreams | none | the whole of them, as one large update | dream worlds beyond the first five |
| Things | 121 pieces and 12 kinds in each land have a golden rim and *do* something in four sizes. Everything else is scenery and has no rim | 12 kinds with each land | |

The map shows all nine from the first day: six lie folded under cloud at their seam, with a needle as tall as a house stuck in the edge. **On a land's Saturday at 15:00 UTC the whole server pulls the thread and it unfolds.** Whatever passes the gate of a land before release day is simply in.

## 15. Decided after the ring was measured (17:35Z)

1. **`RING.md` holds** (1.3 million games): after a tie nobody has to change; two hops a fight, always as a kitten; a newcomer may use a power that is ready; one star a body more for each friend; one power a fight. Copy stays (it is funny to see oneself twice), it only comes late.
2. **Times of section 2:** the beats alone take 6 / 7 / 11 / 30 s (kitten, horse, house, hill); with the entrance (2.5 s), the laugh and the roll (3 s) and the hands (8 s) that is the table. Pay stays.
3. **Until somebody has three lights only kittens ask for a fight.** Horses and houses look, and go on eating; who taps them gets the fight all the same.
4. **The heart on the ladder** (new; closes the hole that in the wild thinking ahead gained nothing, because the wild one shows its body first). At the start of a wild fight it looks at you, and one of *your* silhouettes gets a small heart: that is how it would *love* to be beaten (kitten: tickled; horse: leapt over; house: bumped with the belly; hill: sat on). It is its family's taste, so one can learn it. **Every time it pops smaller its Big flies to you; if the hit that popped it came in the body with the heart, a heart flies along** (measured 17:55Z; "every hit" gave everybody everything). So a horse has one heart, a house two, an old hill three; a wild kitten none, and the last hit on what is only a kitten gives none. **Trust: 1 for winning and 1 if any heart flew along or the Big was given back (22 F.35; before: 1 for each heart, 3 at most). All its hearts: it jumps into your hands by itself and the hands begin half full.** The heart stays where it is for the whole fight; whoever cannot be that big yet sees it on his biggest body. Without hearts everything is as before. Who only reads gets 0 to 1 of 2 at a house, who knows the habit and stands right a beat earlier 1.4 to 1.9, for one beat more and 1 % of the wins; at old hills planning wins 98 % against 51 %. Each land has one family for each of the four hearts (`content/Loves`), so one of them is easy.

## 16. Decided after the fourth simulation (17:55Z)

What it found: 27 families move in within 2.3 hours; who only builds or only collects never becomes a hill; in the first release the first three empty days come on day 24.

1. **Lights:** home steps 3, 7, 9; champions 9, 18, 27 and the nine Hills stay; *the fourth kind is the book, see 17.1.*
2. **The guests come from under the cloud.** All eighteen are always in the lands that are open (six in each of the first three), and as long as there are folded lands they are of *their* families, made of the stuff of the land they visit: they have crept out under the hem. *(Without the legends, and their lights come later: 17.2.)* So 30 families can be met from the first day, 12 of them wild and 18 only as guests, and the book has 90 pages in reach, not 36. When their land opens they are at home there, and whoever has one already is greeted by name. Costs no new art: every family is modelled.
3. **Dew.** In the morning of a real day every kind of thing glitters with dew: the gate of a race, a mouse hole, the first wild one that asks, the bath, the row of bricks, the bell. Whoever does it for the first time that day shakes it off, and **that warms the egg on her back** (17.5; not stars). No list, no streak, nothing is lost. One module for all: `Dew:Take(player, kind)` (games).
4. **The giant's story has three steps.** He opens an eye (minute 43). He gets up and walks **the first time he sees a Hill get up** and the home has eight lights: he wants to as well (17.6). After his first walk he trusts you, and only then can step 3 be taken: a light of his own. Hours 0.7, 1.7, 2.3.
5. **A step of the home asks only for stuffs of open lands:** as many kinds as the table says, at most as many as are open; the sum stays.
6. **Silver goals are in the release.** They are rows: old holes in one go, births of one's own, families in the stuff of the land, the Hill once more.
7. **The bell of Suction Night** hangs from step 3 on.
8. **Every third Saturday a land, and in the middle between two lands one new thing to do** (the days until 63 are now those of 22 F.24)**:** day 14 Suction Night, 21 Painted Forest, 35 dreams, 42 Fluff Peaks, 56 the Small Cup and champions that return, 63 Clay Canyon, 77 shops of the village and plans of the whole server, 84 Foil Fair, 98 a new kind of wonder (wonders are open from day one, **giants at dusk from day 28**), 105 Film City, 119 the Great Cup, 126 the Moon and the end of the Baron. The official simulation (`design/fathom/economy.json`) plays *this* calendar from release day; all nine lands at once is the variant for who comes later.

## 17. Decided after the exploiter (18:10Z)

A critic looked for the laziest way through and found ten holes (`design/fathom/trials/exploiter.json`). What stands here replaces 14.1, 14.3 and 16.1 to 16.4 where it says something else.

1. **Own lights: four kinds of play with three chances each, already in the first release.** The called Hill of each land (three now, nine in the end). Home steps 3, 7, 9. **25, 50, 75 pages of the book** (not families: a guest's page counts at once). **9, 18, 27 wins over champions, each champion once a real week** (beaten, he says: come again on Saturday). Any five make a hill of one's own, so any two kinds are enough; one kind alone ends at six lights, a house and a horse at once. Rows in `content/Big`: `step_3/7/9`, `pages_25/50/75`, `champions_9/18/27`.
2. **A guest is won like everybody else:** the first one of a family needs its hearts (common 2, shy 3), later ones of a family one knows a win and a right holding. Eighteen are there at any time, three families of each folded land. **The legend never creeps out from under the cloud,** it stays a secret until its land opens. So 30 families can be met from the first day and 90 pages are in reach. A guest fills its page at once, walks along, fights, works. **But its light is still at home under the wool:** it becomes a light of your home on the Saturday when its land unfolds, and then they all come flying at once.
3. **No extra hearts from guests.** A guest sews the piece that is there anyway, "first friend of this family", a quarter heart, once, on the patch of its own land. A returning champion sews his own piece, after that the silver one.
4. **What pays again, and when. One rule: every place, every person and every monster pays stars once a game day (24 minutes).** After that it is for fun, and it does not glitter.

   | Not by that rule | Pays |
   |---|---|
   | gong, wonder | 500 the first of a real day, then 150 |
   | called Hill | 600 the first of a real day for each Hill, then 150 |
   | leap | ten a game day in full, then a tenth, none after thirty a real day |
   | champion | once a real week |
   | floor of a dream | each number once a real day; deeper pays again |
   | Suction Night | the first 15 waves of a real day full, the next 15 half, then toys and fun; a wave only if the player moved a light during it |
   | cup, duel between people | once a real day for each pair, and only if the loser tapped in at least half of the beats |

5. **Dew warms the egg and pays no stars** (stars pile up unspent; eggs are what is wanted). The first go of each kind of thing on a real day counts for the egg on your back like four minutes of carrying: half an hour of different things hatches a common egg. Without an egg up to five showers wait for the next one. A day begins at 05:00 UTC and the drops wait all day.
6. **The giant gets up the first time he sees a Hill get up,** whoever woke it (the eye is open, the home has eight lights; a gong sounds every 20 minutes). If nobody comes to the gong he dreams of it: after one more hour of play, or when the player comes home on another day. So nobody has to wake a Hill to get past step 2.
7. **Losing is never a way to a friend.** Three real defeats (a tap in at least half of the beats) by one family on one day give one heart of that family, once a week: it trots beside you and holds out a treat.
8. **Friends in the ring:** who gave at least one right answer has helped and gets trust and page like the owner. A helper's monster with three stars sits down and watches; only the owner's own ends the fight.

## 18. Decided after the fifth simulation (18:55Z)

What it found (`SIM.md`): in the first release the own hill comes after 4 hours, twelve families after 1.5, and in the second week there are three stretches of 33 to 42 minutes in which nothing is new. What stands here replaces 1 to 17 where it says something else.

1. **Hearts for the first of a family: 3, 3, 5, 8** (common, common, shy, legend; guests 3 and 5). So twelve families take about four hours instead of one and a half. The next one of a family one knows stays a win and a right holding. The first friend of minute one comes from the story, not from hearts.
2. **The own hill comes about hour 4** (day 4 or 5 with an hour a day, day 19 with a quarter of an hour). The promise everywhere is "in your first week". Nothing is turned to make it later: no single number does that without harm.
3. **What is new in the second week: the weather is hers.** A monster as big as a hill reaches the clouds, and they are her balls of wool. She bats them, takes one between her paws, soaks it in the lake, the low sun, the smoke of a camp, and wrings it out: four minutes of that weather for the whole land. Rules, recipes, contract: `CLOUDS.md` (system `clouds`).
4. **A great weather dresses the wild ones.** A front runs over the land in 8 s, and whoever it passes wears that look until the weather is over. Who is won meanwhile keeps it. It holds for the weathers of the sky as well.
5. **After every gong it rains too:** 90 s after a Hill has got up it wrings out a cloud, its own weather, four minutes. So the first evening has its first golden friend at minute 34.
6. **Clothes are found, not bought.** `content/Wardrobe.luau` is the list: 203 pieces and the sets of tailors and dreams, each with exactly one source (a Hill helped, a piece of a patch sewn, a first friend, a wonder seen, stuffs for the tailor); only the 18 of the shop cost stars. New kind "sky": 13 pieces for weathers made and for thanks.
7. **Order of the journey on the calendar of the release:** out (3 to 12 h) = eggs, own hill, clouds, the twelfth light. All around (12 to 30 h) = Suction Night (day 14), the fourth land (day 21), the hundredth page. For ever (from 30 h) = dreams (day 35), all families, the Baron, the book.

## 19. Decided after the sixth simulation (19:10Z)

What it found (`SIM.md`): the second week holds for the regular player. Whoever has a quarter of an hour a day meets the clouds only on day 23 and calls one single Hill in 130 days; whoever buys clothes first builds the home three to five times slower and does not know why.

1. **A golden friend sews at the patch.** Whoever is won under a great weather and brings a *look* that is new to her book sews a quarter of a heart at the patch of the land where it happened, at most eight in a land (`content/Hearts`: `rain1` to `rain8`, 3 twelfths each, sewn by `friends`). Made weathers and those of the sky count alike. *New* means: this family has never worn this look in her book (a golden Zappit and a golden Budling are two), so eight in a land can be reached with any weather one likes. So all pieces of a land are thirteen hearts, ten are enough: three may be left out.
2. **A tailor has two hands: one piece a day.** Each tailor sews one piece a day for a player; what she did not take waits for her, up to three. No door in front of him: she may look at everything and try it on from the first minute.
3. **The shop sells one piece a week** (1,000 stars, her choice out of the six in the window, the window changes every day). What she did not take waits, up to three weeks. The shop is open from the first day of the release. So at most 1,000 stars a week go into clothes, and the home is never waiting for a hat.
4. **The first golden friend comes by herself.** The first time a great weather runs over a player whose book has no look yet, the nearest wild one of a family she lacks, one she could win with what she has, runs *towards* her when the front has passed it (`wild`). In the first evening that is after the first gong, about minute 34; the story does not say a word, the monster does it.
5. **The Great Cup lasts a week:** preliminaries from the Saturday before (day 112), final on day 119. Every evening of that week one round, for the rings of all three sizes of players.
6. **Whoever comes later** (day 60, day 150) begins like everybody: three lands are open, each further one opens for her when she has the light of the one before it or three weeks after her own first day, whichever is first. The calendar of the world (gong, wonders, dreams, Suction Night) is the same for all.
7. **In the wild a hit made with a power counts one star more** (asked by `ring`; never against people). Tried in the solver with four kinds of players: nobody wins more often (wild tapping 38 to 39 % against a house, as before), but a fight against a house is over one beat sooner (6.2 to 5.0 beats for a new player). The power is felt, and it is no short cut.
8. **In the wild the power is ready after two beats, not three.** With three, a good player never got to use it in 61 % of the fights against a horse, a new one in 26 %; with two, everybody does in every fight, and again nobody wins more often. In duels and cups it stays three.

## 20. Decided after the seventh simulation and the sixteen pairs (19:30Z)

What it found (`SIM.md`): the regular player has no three empty days in a row up to day 126, and something new on every day of the cup week; the casual one gets the own hill on day 20 and three Hills in 130 days. But whoever has a quarter of an hour a day and dresses first waits 6.5 hours longer for step 4 of the home, and whoever starts on day 60 or 150 gets dreams, cups and lands all in the first two weeks.

1. **One tailor's piece a day in all** (instead of 19.2, one from each tailor). Whichever tailor she goes to; what she did not take waits, up to three. The casual one who dresses first then has step 4 after 3.0 hours instead of 10.0.
2. **Later starters: never two new lands within seven days** (adds to 19.6). Otherwise on her day 21 the whole world opens at once.
3. **Dreams from her own day 15.** Whoever is taken along by a friend may come from the first day: a guest in somebody else's dream, and what she finds is hers.
4. **Cups open by what she has done.** The Small Cup from her own day 8 on, with three friends who have each won a fight; the Great Cup after three evenings of the Small Cup. The seats around the ring are open to everybody from the first day, with a lantern to wave.
5. **The village asks for stars for its shops only from step 5 of her home on.** Before that the boxes are not there.
6. **Suction Night stays as it is:** the bell hangs from step 3 on, whoever comes along helps from the first evening. (In which order a later starter is invited to all of this: 22 F.25.)
7. **The Baron's problem comes in three evenings in the six later lands:** what he has taken, what came of it, how it is put right. In Film City nearly everything new fell on two days.
8. **Two new beats:** the Small Cup (hour 49) and the Great Cup (hour 104), `design/fathom/spine.json`.
9. **A trick one knows** (new; the browser fight showed that a fight one only reads is "press what the picture shows", and that the hearts need somebody who knows what comes next). Each of the nine stuffs has its habit (`RING.md` 5). The first time she **wins or loses** against a stuff, its trick is told: a strip of two to four small silhouettes, no word (foil: big, kitten, big; film: big, kitten, middle, and round again; plush: my shape and an equals sign; ink: star, then big; fluff: star, then kitten; jelly: stairs; clay: only the neighbours; paint: my shape, then what beats it; moon: a yawning mouth, then kitten). From then on, whenever one of this stuff steps into the ring, the strip stands in a thought bubble over its head for two seconds and stays small beside its stars. Losing teaches as much as winning, so nobody loses for nothing. The book has a page of nine tricks: a thing to complete that is knowledge and not a possession. Old hills show no strip, their habit changes with every body. Champions and people never show one.
10. **Crumbs** (a hole between two teams, found by `home`: line 14 says stuffs are picked up while walking, and nobody gave any; the evening bot had 4 ink after 21 minutes, step 2 wants 20). In every cell of about 40 studs of open land lies one crumb of the stuff of that land. Where it lies comes from the cell and the game day, so the server keeps no instance and everybody has her own; it is back on the next game day. **Her size decides how she finds it and how much it is:** a *kitten* sees them glitter between the blades (1), a *horse* kicks them loose at a run, they hop ahead of her and she catches up (2), a *house* shakes them out of whatever she brushes against (3), a *hill* makes the ground around her paw jump (3 from the cells under the paw). No button, no word: one walks into it, it flies into the bag with the sound of its stuff. On an ordinary way about 5 a minute, never more than 12 (counted by the server); none inside a ring, a task or a hollow, none for a guest who sits still on somebody's back. Owner: `land`, together with the grass that parts.
11. **She comes back where she lives** (review `comeback`: every return put her down in the middle of Toon, 552 studs from her ranch, and nothing said what had happened meanwhile). Whoever has a home and was away for more than ten minutes wakes up *on it*: her lead has slept curled round her, both look up; the eye rises for two seconds over the yard, and what has happened overnight says so itself (D168, 25 Dec 2026: ONE thing is told, or the film of the work and nothing else; up to four others only glow; nothing begins before she has taken a step of her own or 25 seconds are over; from three days away on somebody has missed her, from two weeks on somebody has kept something for her): the work that is done rolls to the gate, the ripe egg rocks, a guest waves over the fence, a family that is new this week peeps over the hedge. Each keeps a small light above it until she has been there. No list, no window, no number. The sign of the day's wonder stands in the sky over the gate. Under ten minutes (crash, another server): where she was, on safe ground. If the giant is away, she wakes on his back where he is. Any system may have a word: `Home:Morning(name, fn(player) -> { x, y, z, act }?)`. Owners: `home` (place, film, lights), `body` (puts her there), `start` (never before the first evening is done).
12. **The clock of the release** is `content/Opening.luau`: one table with everything that comes later, by the day of the release and by her own day (20.2 to 20.5, 16.8). Nobody keeps a date of his own; who builds something that comes later asks `Opening.open(id, now, own)`.
13. **Dreams sew too** (ninth simulation). The first dream of a real day sews a quarter of a heart at the patch of the land in which she lies down to dream; at most four quarters a land, *on top of* the eight that golden friends may sew (19.1). A land then has fourteen hearts one can sew; what its Hill asks for stays. Without it a player with a quarter of an hour a day never sees a third Hill; with it he does on his day 27.
14. **The press takes what is left over.** `work/press` also presses stones that are not asked for anywhere, against stars: thirty a day at **300 each** (21.28; before: 150, 300, 600). It does so only while the purse holds the whole price of the home's next step *and* its own; otherwise it lays its hand on the purse and points at the giant's sign. (Whoever pressed without looking would get his seventh step after 17.5 hours instead of 12.)
15. **The hem.** The next land lies folded as a cloud at the border, and its hem is open. A finger drawn along it sews stitches in one's own colour of thread: 500 stars each, at most forty a day, from home step 6 on, and like the press only with stars the next step does not need. It opens nothing earlier and gives nothing but this: everybody sees the hem grow, and on the Saturday the land unfolds every stitch pops as a light in its own colour. After the last land it is the hem of the season's new piece. This is where the stars of those go who have finished their home, and the one thing the whole server sews at together.
16. **A finished home after about 78 hours is enough,** whatever day that is; no price is there to stretch it.

## 21. Decided after eight fresh readers played it on paper (20:20Z)

Who: somebody new in minutes 10 to 20, somebody at hour 2, at hour 3, at hour 10, on day 30; one who looked for what is copied, one for other people, one who followed every star. 84 findings (`design/fathom/trials/*.json`). Most of them end at the same place: **until hour 4.5 something new comes all the time; between hour 5 and the next land (day 21) hardly anything does.** What is missing there is mostly built. It opened all at once in minute 13, and nobody ever introduced it. Where this section says something else than an earlier one, this one counts.

**A. Never run out**

1. **Every sunrise wakes somebody** (new system `caps`; rows in `content/Firsts.luau`). Since the Baron took the Big, half the world has been asleep: the geese that wanted to cross, the dog one races around, the snail with its scales. Each sleeper wears a nightcap. **At every sunrise (a day of the land is 24 minutes) one cap flies up and hangs over its place like a kite,** seen from anywhere, and who lies under it wakes when she comes. One at a time; it waits as long as it likes. On a new real day the first one flies as soon as she leaves her ranch: it is the one of the next sunrise, brought forward, not one more (decided 21:25Z after the simulation: otherwise forty are gone after twelve hours instead of sixteen). So a quarter of an hour a day still meets one every day.
   - *Nothing is locked, it sleeps.* Whoever cannot wait stands beside a sleeper as a house and stamps, and it wakes **instead of** the one of the next sunrise. Where somebody else is playing already she joins in, and it is awake for her as well. What she has done before its sunrise counts at once and costs none.
   - Everybody she has woken leaves the cap on the washing line at home, each with its own pattern; any monster can wear it.
   - Forty in the first release: about sixteen hours, or forty days with a quarter of an hour. Every update hangs up new ones. The order changes land, length and mood each time.
2. **A weather is a law** (clouds, sky; the picture stands on its page in the book). For the four minutes one thing in this land is different for everybody, so from now on one asks *which weather do I need?* A weather whose law is not built yet only paints.

   | Weather | In the land | In a ring under it |
   |---|---|---|
   | golden | crumbs are as big as apples, every size sees them, each counts three times | who is behind gets a light |
   | shadow | it is night at noon: who only comes at night comes out | bodies stay hidden until the clash |
   | aurora | everything weighs half: twice as high, twice as far | |
   | thunder | every trick out in the world is one body larger | powers are ready after one beat |
   | comet | the sky gives: everybody in this land has two lights more | the same two lights |
   | candy | every treat is a favourite treat: a heart | a tie counts for both |
   | frost | water carries whoever is not a hill, and one slides | who was hit keeps its body for the next beat |
   | ember | warm air stands over every chimney, lamp and steam hole and lifts a kitten up to the roofs, a horse half as high | |
   | rainbow | every water is a bath in another stuff | |
   | prism | the body she has just left stays beside her for ten seconds, made of glass, and counts: on plates, as a bridge, in a gate | her last body stands beside her for a beat |

   Order of building: the first six, then frost, ember, rainbow, prism. The rings' laws are at the same time seven of the twelve turned rules of the cups (`CALENDAR.md` 3).
3. **From fire to fire** (camps). After a win the team packs up and waves, the fire crackles, and **the next team sits down at it at once,** a little stronger every third time: real teams of real players from the shelf, made-up ones when it is empty. On and on until she loses or gets up. Stars and jar only for the first of a real day, as before. What grows is the row: **her longest row is the length of her scarf,** one hand for each fire up to fifty, and everybody sees it fly behind her.
4. **Somebody under a blanket** (guests; replaces "all eighteen at any time" in 16.2 and 17.2). Painted Forest, Fluff Peaks and Clay Canyon keep their families to themselves, so each of these lands brings four faces nobody has seen. From Foil Fair, Film City and the Moon nine families creep out early, **one every second day of her own days:** day 1, 3, 5 ... 17. Who is not due yet lies beside the way under a blanket of cloud wool, two feet look out, and it has as many knots as days are left. Poke it, and it giggles. **A guest stays three days in a land, not seven,** then moves on to the next and is made of that one's stuff (decided 21:25Z: with a week each the hundredth page slipped from hour 25 to hour 34; six of the eighteen move every morning).
5. **Three marks, always the same three.** *Now:* the light on her shoulder flies to it. *Today:* the cap over the land. *This week:* the folded land with her stitches, and the blanket with the fewest knots. Nothing else is ever marked.
6. **Three flags.** Every place with a clock or a score (race, dash, sumo, herd, seek, copy, scales, trail) has a line with three flags: done; well done; without one bump. They stay where they were won and fly for her. No more stars for them. A friend who is quicker hangs a flag in her colour beside it.
7. **What the big one is wanted for.** While she holds borrowed Big, the light on her shoulder points at the nearest thing that needs exactly that body. So "keep it or give it back" is a question again.
8. **After day 42** the second hour belongs to other people's homes: at a neighbour's bell she stands with her own six lights (`home/NIGHT.md`), each home she has never defended is new, and a picture of that night hangs on both walls. The Great Cup comes back every sixth week in another ring; a belt carries the picture of the rule it was won under. The twelve rules are those of `CALENDAR.md` 3 and no others.

**B. Size decides, nothing else**

9. **Lights alone decide** (replaces the gate in 2 and `content/Big.holds`). Every friend can be every body from the first minute. What it has *lived* decides how long it can hold it: with fewer than 3, 8, 20 memories as a horse, house, hill it gets dizzy after twelve seconds, wobbles, hiccups, and the light is back in her hand. In the ring there is no limit at all. So everybody sees her new friend as a house for a moment, and wants to keep it.
10. **One name for all four sizes,** the first one. Petalhop and Bloomhare are the budling, large. The other names leave the screen. Drizzlet is called **Pitterpat** and Boolet **Hushling** (ids stay; both were too close to somebody else's).
11. **The sentence of the game by minute six:** with the first new friend at her side she pours all three lights into it, and Big Mama, who was a house a second ago, lands as a kitten on *its* head. The camera waits two seconds. (`start`)
12. **Who is big? A place asks it.** In each land one thing in the wrong size needs two bodies at the same time: that is the third one in Plush (somebody small in the zip, somebody strong on its tongue) and in Jelly (a house and a horse keep the mould level).
13. **Two are bigger than one.** When the monsters of two players touch noses, both have one light more for 90 seconds; each pair once a day of the land, two such lights at most. Riders of the village do it too, so an empty server has it as well.
14. **Baron Most wears what he took.** In each land another part of him is far too large: the hat in Toon, the slippers in Plush, the nose in Jelly. It shrinks when his problem there is put right.

**C. Other people**

15. **Into my fight** come my Roblox friends by walking up. Everybody else stands at the rope and cheers, until I hold up the paw (*help!*, one of the eight signs); then all may come. What helpers do never pops a body: they bring it down to its last star, the pop is the owner's, and so is the heart. Not in a first fight, not in one of the story.
16. **A Hill counts who is there:** one body for each four players *who held an itch or pulled in the last twenty seconds*, and less at once when somebody leaves. Never the others on the server.
17. **Asking** (duel, swap): one question on the screen at a time; waved off or not answered, that person cannot ask again for ten minutes; none during the first evening, a film, a night, a dream or while the hammer is out. A switch in the settings: everybody, friends, nobody.
18. **The eight signs** are the hero's wheel of eight feelings. *Hide* on that wheel works in both directions: no signs, asks, joining, boarding, gate. Reporting is the menu of Roblox, we build none. Whoever is blocked there is hidden here.
19. **The gate** has three pictures: everybody, friends, nobody. While the hammer is out or a night runs, toys do nothing for guests. A tap on a guest walks her to the gate.
20. **Two friends who come together** get ranches side by side and a lantern over each other's head, on the map too, from the first minute.
21. **What a whole server builds is built by all servers:** plans, hem and great patch count on the shelf (`ctx.Services.Shelf`), her own part is in her save.

**D. Home, stuffs, stars**

22. **A step costs the whole sum of its row,** spread over the kinds of the lands that are open: 20, 60, 120, 200, 325, 480, 700, 1,000, 1,530 units (4,435). The game took only the open kinds' share. No stones to carry: he takes the units, and what lies there afterwards *is* a pile of stones.
23. **He gets up at the next Hill after the home has eight lights.** The eight are lamps on his collar, dark ones and burning ones, so one can count. No other waiting time. First the walk, then step 3; step 4 is a day's play later.
24. **Every step brings something to look at,** drawn on the giant's sign before she pays: 3 the bell and a light of his own, 4 rooms, 5 the first shop moves in, 6 the hem, 7 a light and the letterbox, 8 the flag for the parade, 9 a light, 10 a little one on his back.
25. **A finished work is taken whenever she comes by,** and the place begins again. Only the dark shape against the sunrise belongs to the first homecoming of a real day.
26. **An egg:** one rides on her back, one sees which. When it is warm it knocks; a tap opens it where she wants it to hatch. A full nest lays none.
27. **Too much is a stitch.** What does not fit any more (treats, eggs, dew, jars) flies as a light to the folded land and becomes one stitch in her colour. Nothing is ever thrown away.
28. **One price for a stone at the press:** 300 stars, thirty a day (replaces 150, 300, 600). Workplaces have their own price each, not one that grows. Visitors give things, not stars.
29. **One table of pay:** what the evening bot measures goes into `economy.json`, and the texts follow. A place pays once a day of the land; what was not used is not saved up.

30. **Never three of a kind in the hands** (from seven evenings of the bot, 20:31Z). In every one of them four to seven small jobs in a row were solved the same way: choose a size, walk there. So each kind of play says in one word what the hands do (`verb` in `Tasks` KINDS: *fit, steer, drive, look, still, time, pull, carry*), and what pulls her on (`Pull`, the marks, the caps) never offers a third one with the verb of the last two while something else is within 350 studs. Fight, building, a Hill, a leap and a cloud count as verbs of their own. The bot's diary counts by these words.

**E. Not now:** the giant who goes to the stars and comes back (parked). The thirtieth way to a friend is *the cloud with two ears* instead (`WAYS.md` 30).

**F. What the simulation asks from now on:** a second measure, *the first time of a kind* (no levels, no counters, no daily rows): one every 45 minutes until hour 12, for all three players; the table of the regular one goes on to hour 12; guests cost their own meetings; one run of 130 days with what is left over at the end.

## 22. Decided after the gates of three lands, the friends, and evenings seven and thirty (23:20Z)

Sources: `previews/reports/gate_{toon,plush,jelly}.md`, `together.md`, `DAY7.md`, `DAY30.md`. Where this section says something else than an earlier one, this one counts.

**A. Together from the first minute**

1. **Friends find each other.** Every Roblox friend on the server stands on the map with her face, where she is now; one tap and I stand beside her. "Come!" reaches her wherever she is, a cheer back means yes. When she arrives, her face shows once.
2. **The first day is closed for strangers only.** Roblox friends may ask each other for a play fight or a swap from the first minute (changes 21.17), and a friend who stands at the bridge walks into the first fight as a kitten beside mine. The fight stays mine, the friend gets the same stars as elsewhere; a helper never makes a fight harder.
3. **Two pairs of hands fill one thing.** What a friend pours counts on top of what I pour, the size follows the sum. Each light stays its owner's and flies home at the usual time.
4. **Whoever is out of a fight still helps:** a slide on a friend's monster lends light into it.
5. **A guest leaves a light burning** on the gatepost, with her face on it: the owner may use it that evening. Taking back an invitation sets back what the guest moved in the last ten minutes.
6. **A night asks at the gate** (Home:Open) before it lets anybody in and lets go the moment the gate closes. Only the owner and whom she has invited may shrink something or move somebody else's light.

**B. Size, once more**

7. **The dark hole says what fits it.** The last empty place on the bow around her thumb shows, small, what is nearest: an egg, the book, a lamp of the giant, a sash.
8. **A nose is the way to the light one lacks.** With one light too few for the hill, the first at the fire stretches its neck when she rides by. Nobody says anything.
9. **Who stands there counts,** in every game with a weight: friends set down on the cushion of the flower weigh as much as at the zip.
10. **A house opens the lining of Plush** as far as a kitten needs, a hill opens it wide. The kitten floor of a land is never behind a hill.

**C. Never run out, part two**

11. **Every row of `Firsts` has a place.** 34 of 62 sleepers had none and would never have woken: camps, wonders, clouds, night, dusk say where they are (`Caps:Register`). With all of them the caps last until about day 27, and each new land hangs up its own.
12. **When nobody sleeps any more, the sunrise dyes** (for the update of day 21, parked until the gates are green). At each sunrise one known place in every open land has a small weather of its own over it until the next one, the same for everybody on the server, chosen from the time alone. Inside its circle that weather's law holds. Whoever wins there has her flag dyed: one stripe for each of the ten weathers. No more stars than ever. 69 places and ten weathers are 690 stripes.
13. **A light given to somebody for their first hill leaves a picture with two faces** on both walls (as a night does).
14. **Champions walk only the roads of open lands** (built: `Calendar.champions`).
15. **The heart "the game only this land has" is never sewn by a race.**
16. **Two minutes stay two minutes.** The evening bot's longest quiet stretches (4:13 on the first evening, 6:31 on the second) are faults, not a rest; day seven may have five minutes, day thirty nine.

**D. The ring, after 600 model fights a row (`previews/reports/hill_fights.md`)**

17. **Alone is the hard way, and it shows.** With all three friends a wild Hill is won at the first try, with one alone it is the hardest fight there is. Whoever wins with one monster that stood there alone gets its paw print in gold on that Hill's page, once for each family and Hill. Nothing else hangs on it and nobody asks for it: the bench simply lets places stay empty.
18. **The second of patience melts.** In her first ten fights a beat waits a whole second for her; from the tenth to the twenty-fifth this second grows shorter evenly. Today it ends at once, and a win against a Hill falls from 89 to 60 of 100.
19. **A Hill she has beaten knows her.** When she comes by it turns its nose to her and bows, and at home it tells her family's young about her (one line of murmurs, no words needed).

**E. What the tenth heart is for, and every silver piece (25 December, `SIM.md`: the reason to fill a patch was missing there, and nobody sewed silver by hand)**

20. **Ten hearts: the cord of the land.** The moment the tenth bed blooms, a thread grows out of each of the ten and they twist together in the middle into one cord with a tassel in the stuff of the land. Whoever pulls it wakes the land (which hands together light it: 23): its wonder begins two minutes later **for everybody** (the dog gets up, the cushions hide, the lagoon breathes). Once a real day for each land whose patch is full. A kitten jumps onto the tassel and swings, a horse hangs from it, a house pulls, a hill takes it between two fingers.
    Rules: never two wonders at once, **eleven** minutes of rest after each, the same land again after thirty. **Many hands, one wonder:** if the land cannot yet, her hand stays on the cord and the tassel winds itself up; its next wonder is the wonder of all who have a hand there, the land with the most hands comes first, and whoever has gone by then has used up nothing. Everybody's light turns that way for three seconds, friends get their "Come!". Whoever stays for 45 seconds leaves a flower at the cord: one treat for each who pulled, five a day at most; where fewer than five people are, the folk bring the rest. The weekly wonder with its clothes and its silver piece stays as it is; a pulled one counts as seen.
    *Changed after the simulation:* eleven instead of ten, because a gong (7 minutes and twice 2 of quiet) has to fit in between, else each wonder pushes it away. All hands instead of one, because a server has room for about three wonders an hour: with ten cord owners on it only 12 of 100 evenings would bring one's own pull, with all hands 98.
21. **Every silver piece teaches the land something that stays.** What it will be stands in the bed beforehand as a grey shadow of itself. It works for whoever sewed it and for all who are with her.
    - *run* (all six holes in one go): **the holes are joined.** In at one, out at whichever she thinks of (six pictures, one tap). The fastest way through the land, for a kitten only.
    - *ride* (its own Hill called and ridden): **the Hill goes its round at dusk** and lets down its ladder for everybody at three stops, the last one at the border to the next land.
    - *native* (somebody hatched here in its weather): **she may call that weather over the land**, four minutes, once a real day (ten was too long: every weather lasts four, an egg needs one, and the clouds of the land rest meanwhile). So an egg can be carried through it when it suits her.
    - *wonder* (seen in its week): a ball with the wonder inside for her lawn; shake it and it happens there, as large as a cake.
    - *turned1 to 3* (its champions under the turned rule): **the champion's flag stands at the ring.** Raise it and that champion fights beside her, once a real day.
    - *kin12, 24, 36* (families in the stuff of the land): twelve graze round the beds, twenty-four walk the road at noon behind a drum, thirty-six stand for a picture with everybody who is there.
22. **Order of building:** the cord first (hills with story; it is the reason to fill a patch, so it is in the first release), then *run* (tasks) and *ride* (hills), then *native*. The rest with the first updates. Until a thing is built its bed shows only the ring of silver stars, no shadow: nothing is promised that is not there.

**F. What the game pays, and when the large things come (D163, D164, D165; 25 December, after the rules were held against the code in `previews/reports/rules.md`). Where an older line says something else, this one counts.**

*Many hands*

23. **Ten threads, many hands** (changes 20). Everybody's hand lights the cord together: **the patches of all hands are laid on top of each other, each piece counts once, and ten whole hearts of the fourteen light all ten threads,** whichever they are. A full patch does it alone, by the same rule. The ten toys on the hoop show which kind is still dark and who here has it. A hand needs one whole heart of that land. When it falls, everybody whose hand was there has pulled for today in this land; notice, rest, queue and flowers stay as in 20.
    *Why laid together first:* if each hand lights only the kinds of heart she has whole, one of the ten kinds is the dream, which nobody can have before release day 35 (and then only after four dreams in that one land). Simulated, that brings no more than one full patch did.

*The first weeks*

24. **Every Saturday of the first nine weeks brings something** (replaces the days in 16.8): 7 giants at dusk · 14 Suction Night (home step 3) · 21 Painted Forest · 28 Small Cup (own day 8, three friends who have won) · 35 dreams (own day 15) · 42 Fluff Peaks · **49 the shops of the folk** (step 5; rules built, rooms not; was 77) · **56 plans of the whole server** (step 6; was 77) · 63 Clay Canyon · 84 Foil Fair · 98 a new kind of wonder · 105 Film City · 112 and 119 the Great Cup · 126 the Moon. **Champions come back from the first day** and need no Saturday. The first empty ones are 70 and 77.
25. **Whoever starts later is invited, one thing at a time.** One row for all of it: giant, night, cup, land, dreams, shops, land, plans, then the other lands. The next one she is ready for calls her, never sooner than **three own days after the last**; what is not ready is passed over and comes later; two new lands stay seven days apart (20.2). What she has joined by herself is ticked off. **Nothing is closed:** if others play it in front of her, she plays along; only the entry of a cup and the bell of her own yard ask what they always asked. It replaces `Opening.due`, which nobody asks today.

    | Own day (starts on release day 75) | 5 | 8 | 11 | 14 | 17 | 20 | 23 | 26 | 28 | 30 |
    |---|---|---|---|---|---|---|---|---|---|---|
    | regular and heavy | giant | night | cup | Painted | dreams | shops | Fluff | plans | - | Clay |
    | casual (15 min) | giant | night | - | cup | dreams | shops | Painted | - | plans | Fluff (31) |
    | without this rule, regular | shops on 4, cup and Painted on 7, plans 12, dreams 14, Fluff 15: six in twelve days | | | | | | | | | |

    | Thing | Who invites her |
    |---|---|
    | giant | at dusk he stops on the rim, turns his head to her and waits for one hop |
    | night | the bell in her yard trembles until it has been rung once |
    | cup | a letter hangs on a lantern that floats to her gate: three small bodies on it |
    | land | the hem at the border flutters, and the first of her three stretches its neck that way |
    | dreams | a bubble stands over her largest sleeper, a door in it |
    | shops | somebody stands at the gate with a basket and looks at her houses |
    | plans | somebody with a plank under his arm and too many at the other end |

*One table of pay*

26. **Gong:** 500 for the first of a real day, to everybody who has helped; every other one 150. No share.
27. **Called Hill:** 600 the first time on a real day, for each Hill; then 150.
28. **Wonder:** 500 for the first of a real day, 150 for others, to everybody with a hand on the cord or half of its time in the land. The cord itself pays no stars; its five treats stay.
29. **A light of her own comes only from a called Hill,** once the hearts are there; a gong gives none.
30. **Lost eggs:** one a real day under a Hill, whichever it is; and one a real day in one of the six mouse holes of each land.
31. **45 stars for each new kind of thing that finds its place,** once for ever for each kind.
32. **Visitors give things, never stars:** ten pieces of their own stuff.
33. **Leap:** 24 for the throw, 16 and 8 for the next, and up to 60 for stars caught: measured about 40 in 45 seconds, 65 for a good thumb. Ten flights a game day in full, a tenth after that, none after thirty a real day.
34. **Race 135, herd 150, trail 150, seek 120,** in 45 to 110 seconds as measured. "90 a minute" was the wish before anybody had played them.
35. **Hearts of one meeting:** one for the win; one more for *either* a loved pop *or* the Big given back; one more only for the favourite treat. So two without and three with a treat at most. A second reason gives a favourite treat instead.
36. **A way for a family she knows gives its egg in the weather of the moment.**
37. **From home step 6 on a second workplace of a kind.**

    *What the simulation says to all of it together* (`SIM.md`): no hole; the ten steps of the home come at the same hours or up to four hours sooner. One flood, small: treats, 12 a day instead of 8 for the regular player on days 8 to 23, nearly all from the second reason in 35. **Decided and built** (D170): that treat once a real day instead of at every meeting; then it is 9.

**G. No clock goes a whole number of times into a real day (D169, 25 December; `DAY60.md` hole 2, `core/tests/Clock.spec`, `previews/reports/clock.md`)**

38. **A day of the land lasts 1425 seconds** (was 1440). Sixty are a quarter of an hour short of a real day: whoever plays a quarter of an hour at the same time every day goes on where she stopped yesterday.
39. **Everything great is counted in gongs of 1140 seconds** (was 1200): wonder after every third (3420, was 3600), train after every fifth, the cold kitten every sixth. Whoever comes for 15 minutes has a gong on 40 of 60 days at least and never three days without one, a wonder at least every fourth day, the giant at dusk at least every fifth.
40. **The giant keeps his sunset;** he books it 20 minutes ahead, and the wonder waits behind him. Before, a wonder made him stay away.
41. **On the real clock stay:** 05:00 UTC, Saturday, 15:00 UTC, the cups. Where 1 to 22 say "20 minutes", "24 minutes" or "on the hour", this is meant.

**H. What the new ones pay, and the hundredth day (D176, D177; 25 December)**

42. **The six new activities (`MORE.md`) pay 130 stars a minute of play,** the middle of what all kinds of play pay today (133, `previews/reports/pay.md`), each place in full once a day of the land, then a tenth. With the 90 of the first draft no simulated player ever chose one of them.
43. **Day 98: the laws go visiting.** The tenth wonder. For one wonder's time the law of one open land lies over its neighbour: in Toon one bounces, in Plush everybody runs out over an edge and hangs there until she looks down, in Jelly one sinks in softly and is buttoned to a wall. The seam between the two glows in both colours and is seen from every land; the herds are as surprised as she is. No new ground, no new bodies: the laws are rows already. It comes in turn with the nine from then on, each time with another pair.
44. **Dyed places come all the same** (the first of `DAY60.md`): the sunrise dyes one known place in every open land with a small weather and its law until the next sunrise. The caps for ever lead somebody to something, the dyed place makes something out of a place she knows. **games** builds them after its three new kinds.
