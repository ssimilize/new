# Requests of lane start, and the first hour with numbers

## The first hour (23 Dec 2026, commit after "Eggs: the second pet is never a twin")

`lune run scripts/play -- --minutes 60 --thumb NEW|USUAL|GOOD --seed 1|2|3`: nine hours, real servers. The pilot needs about 6 s at home between two flights;
a child needs more. "+20 s" adds twenty seconds to each stay. Times of seed 1; the other seeds say the same unless noted.

| Beat | Designed | NEW | USUAL | GOOD | USUAL +20 s |
|---|---|---|---|---|---|
| second pet | 3m | 1:02 | 1:02 | 1:02 | 1:42 |
| Jelly Lagoon | 7m | 2:48 | 2:17 | 2:17 | 3:37 |
| second place | 9m | 3:27 | 2:26 | 2:26 | 3:46 |
| teen | 11m | 8:01 | 3:52 | 3:52 | 5:52 |
| Clay Canyon | 17m | 14:18 | 5:36 | 5:01 | 8:36 |
| duet | 22m | 20:59 | 10:24 | 7:42 | 15:44 |
| first coat | 36m | 15:39 | 8:19 | 5:01 | 12:39 |
| Plush Hills | 42m | 35:55 | 19:15 | 17:19 | 28:55 |
| adult | 60m | never | 43:18 | 45:28 | 63:58 |
| Foil Fair | 65m | never | 50:15 | 35:54 | 74:15 |

(In the real client, played through the interface: her own jump at 55 s, the second pet at 81 s.)

**What drags: nobody new for twenty minutes.** The longest time without a new pet in the first hour, in all nine runs: NEW 19, 29, 22 minutes, USUAL 20, 21, 20, GOOD 18, 19, 22.
It is always the same hole: a world gives its common and its uncommon pet within two or three flights, and then its nest only has twins until the next world opens.
USUAL from 20:00 to 39:26: 26 flights, no world, no pet, no seat; one or two coats. This is where a child leaves. The new rule for the second pet does not touch it.
Proposals, cheapest first; each needs a decision with `fathom decide` because the odds are locked:
1. Twins fill a visible paw print: the sixth twin in a world brings the line that is missing there (common before rare). Kind, no hidden odds, and it can stand on the nest.
2. Between Clay and Plush (300 to 1,000 m) and Plush and Foil (1,000 to 3,000 m) one named thing every 250 m or 500 m on the height sign: a toy for the ranch, a keepsake. Milestones has medals for that; they are quiet.
3. The first coat always on a flight between minute 20 and 30: the forecast already knows the clock.

**What runs away: the first ten minutes.** Seven or eight new things in 8:19 (USUAL), designed for 36 minutes. With twenty more seconds at home it is still twice as fast. That is not bad
in itself (a child decides in the first ten minutes), but the four worlds that come after it then have nothing to give. Not faster at the start: slower is no better either; the hole above is what to fill.

**A good thumb** flies 6,400 to 7,200 m at the end of the hour, the usual one 4,100 to 4,300, a new one 1,400 to 2,300. The good one is 1.6 times as high as the usual one: fine. NEW with seed 2 ends at 1,408 m
and sees no new record in 37 of 91 flights; in minutes 30 to 60 six records in fourteen or fifteen flights each ten minutes. A record is the main cheer: a "best of today" or "best with this team" would cost nothing.

**Pillar `sky` says a flight takes 45 to 65 s.** Landing to landing is 40 to 43 s, home included, so a flight in the first hour is about 35 s. Either the pillar or `Laws.climbSeconds` is wrong; I would keep the
flights and correct the sentence: short flights are right for the first hour.

**Big Mama jumps once in this hour and three wishes are granted** (USUAL). Both are the best moments of the ranch; a second jump at about minute 30 falls exactly into the hole.

## Requests

1. **flight**: "NEW RECORD!" is shouted on the client as soon as metres pass the best, also in a flight with `opens = false` (Big Mama's throw). And `more.nest = false` for a flight without a choice
   of nests; stand-in in `opening/src/client/init.luau` (the ladder is taken after 1.6 s).
2. **core/Kernel**: an answer that gets lost takes the state patches with it; the client stays behind until the next change. Stand-in: `cracked` in the opening. A patch that is sent again when the client asks would heal all systems.
3. **decor**: please keep a circle free at (51.5, -49.5), radius 10: the medal shelf (`milestones/Config.WALL`). **pets**: the same for `Spots.FREE`.
4. **ranch**: flowers, the gnome and the snail stand partly in front of the medal shelf. On 568 x 320 the number board over the seesaw covers the player on the pad (`opening_beats`, "jelly rain"): your request 3 says the same.
   And her glasses should be the first slice that is built: in the first picture of the game they appear only at two seconds.
5. **core/Kit spec** fails for recipes over 2,500 triangles: `toon/glasses` 2,858 (ranch), `jelly/decor_bear1` and `3` 2,508 (decor), as of 23 Dec noon.
6. **wardrobe**: a server `Give(player, id, count, why)`, so that codes and medals can give something to wear. Codes give decor until then.
7. **lead / owner**: Roblox badges are behind `milestones/Config.BADGES_ON`; it needs ids from the dashboard. Nothing else waits for them.
8. **lead**: there is no loading screen in `ReplicatedFirst`. The opening covers the ranch with her fur until it is built, but only once our client runs; before that Roblox shows its own.
