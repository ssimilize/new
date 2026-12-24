# The numbers and the machine (lead, 24 Dec 2026)

Goes with `DESIGN.md`. Starting values for the simulator. Where the simulator says a wall or a hole, the design is asked first, then the number.

## 1. What a player gathers

| Thing | Source | Use | Ceiling |
|---|---|---|---|
| **Own Big** (pool) | story: 1 at the start, 3 with the first new friend (minute 1:35, after the fight on the bridge), then +1 for the Hill of each land (Toon's at 60 to 75 min); up to 8 more borrowed from things for 90 s | sizes everywhere | 12, for ever |
| **Friends** | thirty ways | team, work, home Big (+1 each), eggs, dreams | 36 families x 9 stuffs = 324 pages |
| **Memories** of each friend | the first time you two do a kind of thing (36 kinds); all three of the team get it if they are there | what it can hold: 3 horse, 8 house, 20 hill; turn up in its dreams | 36 |
| **Trust** of each family | holding it right +1, giving the Big back +1, its favourite treat +1 | full (2, 3 or 5 hearts): it comes along; later ones need one holding | full |
| **Stars** | everything active: about 90 a minute, the same in hour 1 and hour 100 | workplaces, home steps, dyes, clothes, hats, folk's shops | none, prices are flat |
| **Stuffs** (nine kinds) | picked up while walking (about 5 a minute in its land), mouse holes, workplaces, visitors' gifts | home steps, nests, ranch toys, dyes, server projects | the store |
| **Treats** | garden and oven | trust, lures, a favourite snack is a memory | 30 in the basket |
| **Things** | shrink it, pocket it; dream things; Hollows | building in four sizes | bag 12, later 60; home 40 to 300 pieces |
| **Hearts of a land** | anything done there: a problem put right 1/2, champion 1, fight 1/12, mouse hole 1/6, helped Hill 1, photo or first friend of a family 1/3 | 2: a bed for your giant there; 4: first champion; 6: weather and wanderers; 8: the footprint; 10: the chord of its Hill, hence +1 Big | 10 each, 90 in all |
| **Depth** | dreams | rarer dream things and families, a mark on the bed | none |

Nothing here multiplies anything else. No bonus percent anywhere.

## 2. Activities in time and pay (starting values)

| Activity | Time | Stars | Also |
|---|---|---|---|
| ring with a wild one (kitten 1, horse 2, house 3, hill 4 bodies of 2 stars) | 12 / 20 / 28 / 40 s | 15 / 30 / 50 / 90 | holding 8 s, trust 1 to 3, stuff 2 |
| ring with a rival (3 against 3) | 75 to 100 s | 150 | frees a bagged monster |
| champion (three a land) | 2 min | 250 | 1 heart, a title, a thing |
| mouse hole | 45 to 90 s | 60 | a rare thing or a stowaway, stuff 6 |
| wrong-size problem (gap, wall, plate, plug, balance, flock, noise, light: 8 kinds x size x stuff x power) | 40 to 150 s | 100 | half a heart |
| race, herd, hide, sumo, raft and the like | 60 to 240 s | 90 a minute | memories, looks |
| dream | 90 s a floor, 3 to 5 floors | 110 a floor | one dream thing, memories for all sleepers, depth |
| Hill (server, every 20 min) | 5 min and 10 min Hollow | 500 | 1 heart, its cub, Hollow things |
| called Hill (own chord, 1 to 6 players) | 6 to 8 min | 600 | the land's Big the first time |
| leap (seesaw) | 8 to 12 s | 0 to 60 for stars caught | another land |
| home: showing work, building, bath, visitors | as long as you like | 40 a minute | works on while away |

## 3. Ring

Beat 2.4 s for a hill, 2.2 house, 2.0 horse, 1.8 kitten: the smaller it gets, the quicker. The wild one changes 0.5 s after the clash in hour one, later up to 1.4 s after it (0.6 s left to answer), old ones change twice. Must change every beat. Wild: 2 stars a body, old ones 3. Yours: 3 stars and it rests until the fight is over. Power: ready after three beats in the ring, once a fight for each monster (twice when all 36 memories are full). What pops out of the wild one's body (house to horse 2, horse to kitten 1, hill to house 5) is yours for 90 s.
Biggest size in the ring = what your Big allows *and* what this monster can hold. A side with less Big has fewer bodies to choose from: 1 light: two bodies, 3: three, 8: four. Kitten beats house and hill, so nobody is ever without an answer.
Checked with a solver (`scratch stars2.py`, 24 Dec): with four bodies each, equal players use 33 / 18 / 13 / 36 %; somebody who reads half of the changes beats a random thumb 89 to 91 %, nine of ten 98 to 100 %; random against random 50 %; three stars last 4 to 5 beats when ties are decided by the beat. Whoever answers the *old* body instead of the new one loses 3 of 4: so the new body must be loud, large and early.

## 4. Friends

First sight of a family fills a corner of its page; a friend in a stuff fills one page (324); all four bodies seen, 36 memories, a duet and a dream together are the corners. Wild density: 600 on the server, 60 to 70 a land; natural size 25 % kitten, 60 % horse, 12 % house, 3 % old ones as tall as a hill.
Hearts needed: the 18 families of rarity 1 and 2 need 2, the 9 of rarity 3 (shy) 3, the 9 of rarity 4 (legends) 5. A normal first meeting gives 1 (held right) or 2 (and gave the Big back), with its favourite treat 3. So a common one comes along at the first or second meeting, a legend after two to four, and each of the thirty ways gives full trust at once.
How fast: 4 friends in the first hour, then about 3 new ones an hour, all 36 families after 18 to 25 hours. Then stuffs.

## 5. Nests: how pages are filled for a year

Two friends at home who share three memories make an egg (one every 4 hours a nest, nests 1 to 4). Family of one of them, coat from both, **stuff from the land where it hatches**: carry it there for 10 minutes of play, or lay it at home into 40 units of that stuff for 2 hours. It hatches as a kitten that can hold nothing yet: it grows up by memories, about 80 minutes of doing different things together until it can be a hill.
Other sources of a foreign stuff: wanderers in the wild (one in 40, at 6 hearts of a land one in 15, one outbreak a day somewhere), dreams (depth 5 and more), gifts and swaps between friends (both confirm, 5 seconds, history kept).
A regular player gains 2 to 4 pages a day after hour 25. 288 pages: three months. A daily three-hour player: five weeks.

## 6. Home

Steps 1 to 10: workplaces 2, 3, 4, 5, 6, 7, 8, 9, 10, 12; workers seen at once the same number; store 2, 3, 4, 5, 6, 7, 8, 9, 10, 12 hours; pieces 40, 60, 80, 110, 140, 170, 200, 230, 260, 300.
Cost of a step: (2) 20 of one stuff, 300 stars; (3) 30 of two, 900; (4) 40 of three, 2,000; (5) 50 of four, 4,000; (6) 65 of five, 7,000; (7) 80 of six, 11,000; (8) 100 of seven, 16,000; (9) 125 of eight, 24,000; (10) 170 of nine, 36,000.
Meant to be reached at: 25 min, 1.2 h, 2.5 h, 5 h, 9 h, 15 h, 24 h, 40 h, 65 h.
Home Big = friends who live here (+1 each) + 2 a step. A thing or a sleeping monster at home costs 0, 1, 3 or 8 of it.
Work: a monster at a workplace makes 1 (kitten), 2 (horse), 5 (house), 12 (hill) units an hour... its size costs home Big, so *who should be big at home while I am away?* is the evening question. Online and offline the same speed, until the store is full. Copier doubles its neighbour, dynamo makes two neighbours half again as quick, rain halves the garden's time. Chains: garden to oven to treats; fetching to press to nests and blocks; fetching to dye tub to dyes.
Visitors: every 6 hours of real time 1 to 3 come, chosen by what stands there (stuffs, sizes, ponds, sounds). They try one thing and leave a gift; what they liked three times makes them stay.

## 7. Dreams

Floors: 90 seconds, 3 at the start, 5 from depth 6. Big allowed: floors 1 to 2 twelve, 3 to 4 eight, 5 to 6 four, 7 to 8 three, 9 and deeper one; every ninth floor starts again with twelve and one more trouble. A sleeper gives its power to the whole dream for three seconds, 8 times as a kitten, 6 horse, 4 house, 2 hill; then it wakes and is out. Nobody left asleep: the dream ends softly, everything found is kept. Next time you may start three floors above your record.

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

- Pool steps are **1, 3, then 4 to 12** (one for each land's Hill). With 1 or 2 lights a horse cannot be beaten by anything (only a tie), and most wild ones are horses; with 3 the triangle kitten, horse, house is complete from minute 8.
- The first friend is Big Mama herself, shrunk to a kitten. She can hold a hill from the start; what is missing is Big. Having her at full height again at 8 lights (about hour 7) is the first great wish of every player, shown in minute one.
- The first fight is written: the big one changes house, kitten, house, kitten; answers kitten, horse, kitten, horse. It teaches the two surprising rules (kitten beats house, horse beats kitten) and never shows a body the player cannot answer.
- A wild one with one light has two bodies and must change: it can only alternate. That is the training partner. Three lights: a guess or a look. Eight: all four.

## 12. Decided after the catalogue of activities and ways (15:00Z)

1. **Hearts by rarity:** 18 / 9 / 9 families need 2 / 3 / 5 hearts (`content/Lines`: rarity 1 and 2, 3, 4).
2. **Who lives only in dreams:** the completely original families (Onceling, Usling and those that follow). Each is dream-born and has a place of its own among the dreams. Until they are in the game, deep dreams show the 36 families in foreign stuffs.
3. **The two others of your team** run behind you as kittens (0 lights). *Set*: put one down where you stand, in a size you pay for; it stays there and holds its place (a plank, a fence, a weight). *Whistle*: it comes back, its lights too. Farther than 260 studs away it comes by itself. Their lights are your lights: big there means small here.
4. **What you leave out there** (a print that fills, a bowl, a nest) is kept with you: up to three marks in your save, each on any server you join.
5. **When all 36 families are friends**, the thirty ways bring them in stuffs that are missing in your book: of this land any time, foreign ones at most one a real day.
6. **Equal lights:** games between players hand out their own lights and lift the limit of what a monster can hold; your own lights wait outside (`Big:Play`). A newcomer and a veteran are the same there.
7. **Nests stand before the second land opens**, because they are the main source of foreign stuffs.
8. **Never:** changing the monster you ride while in the air (its size: any time), throwing anything at a wild one, free drawing.
9. **The first evening is that of `lands/toon.md` section 8** (15:10Z): first friend and 3 Big at 1:35, first pocketed house at 9:00, home at 10:00, the gong at 19:30, a borrowed hill at 32:00, the eye at 43:00. Where another page says otherwise, that table wins.
