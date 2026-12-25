# Does the game do what the design says?

25 December, until 01:00Z, by reading only: no spec was run, nothing was played. A yes here means `the code says it`, not `somebody saw it`. Others were editing meanwhile, so go by the function names; line numbers are of 00:58Z (hills/server was saved at 00:57Z and its lines moved).

Weight: A = the first week feels it or the balance breaks, B = later, C = only on paper. Paths in the column Built begin at systems/ unless they start with content/.

## Counts

| Verdict | All | A | B | C |
|---|---|---|---|---|
| RIGHT | 94 | 55 | 31 | 8 |
| DIFFERENT | 19 | 4 | 11 | 4 |
| MISSING | 7 | 2 | 3 | 2 |
| DEAD | 3 | 0 | 2 | 1 |
| CONTRADICTION | 4 | 1 | 3 | 0 |

(For RIGHT the weight says how much would hang on it. One finding, the stars of visitors, stands in two tables because two systems pay them.)

## A findings

1. **hills**: A gong pays up to 500 EVERY time. Written: 500 for the first of a real day, then 150 (NUMBERS 13.7 l.124, 17.4 l.197). Built: systems/hills/src/shared/Config.luau:58, server/init.luau:281 (`thank`). Three gongs in an hour are up to 1,500 instead of 800. Newest decision: 17.4.
2. **hills**: The wonder pays no stars. Written: 500 (cord 10, woken land 65), only in design/fathom/economy.json l.1040-1086, which 21.29 makes the one table of pay; NUMBERS has no number for it. Built: nothing, systems/hills/src/server/Marvel.luau gives only the treat of the cord. The simulation reckons with it once a day from minute 52 on.
3. **home**: 45 stars for each new kind of thing that finds its place are paid by nobody. Written: NUMBERS 2 and 6 (l.64), HOME.md:47, economy.json l.1168. Built: systems/home/src/server/init.luau put/place/copy (595, 779, 998) without stars. Newest decision: unchanged, 45.
4. **home, village**: Visitors give stars. Written: NUMBERS 21.28 (l.314) `Visitors give things, not stars`. Built: systems/home/src/shared/Config.luau:85 (120 stars, weight 3) and systems/village/src/shared/Config.luau:27-29 (120, twice for the first of a kind, 60 for the helper). Newest decision: 21.28; the 120 stand in the older home/TOGETHER.md:128.
5. **leap**: A leap pays up to 84. Written: 0 to 30 (NUMBERS 2 l.35), 15 in economy.json l.1312. Built: systems/leap/src/shared/Rules.luau:55-56, ten flights a game day in full (server/init.luau:30). The measured 24 of previews/reports/pay.md are the bot's; a good thumb gets far more. Newest decision: 21.29 asks for the measured value, so one of the two has to move.
6. **hold**: A heart too many in a meeting. Written twice: 15.4 (l.171) 1 for winning + 1 a loved pop; sections 1 and 4 held right, Big given back, treat; the simulation reckons 1.7, with a treat 2.7 (economy.json l.561). Built: all of them added up to 3, and any touch counts as held (systems/hold/src/server/init.luau:56-103 and Done). Without a treat 2 to 3, so a common family can come along at the first meeting. Newest decision: 15.4, but it does not say whether giving back still counts.

Together these pull in both directions: gong, leap and visitors pay more than was reckoned; building and the wonder pay less. The bot measured 87 stars a minute (previews/reports/pay.md, 24 December 16:07), which is near the 90 of NUMBERS 1, so the sum hides this.

## hills (gong, called Hill, cord, wonder)

| Rule | Written | Built | Verdict | Weight |
|---|---|---|---|---|
| Stars of a gong: 500 the first of a real day, then 150 | NUMBERS 2 l.33, 13.7 l.124, 17.4 l.197; economy.json l.983 | hills/src/shared/Config.luau:58; server/init.luau:281 `thank`: 150 + 350 x share of help at EVERY gong, no day in the save | **DIFFERENT** | A |
| The wonder of the day pays 500, the cord 10, a woken land 65 | economy.json l.1040-1086 (21.29: the one table of pay); not in NUMBERS | server/Marvel.luau has no star at all, only the treat of the cord | **MISSING** | A |
| Called Hill 600 stars | NUMBERS 2 l.34; economy.json l.1117 | Config.CALLED 1.2 x (150 to 500), so 180 to 600 by share; 600 only with a full share | **DIFFERENT** | B |
| What pays, pays once a game day or real day; how often may a Hill be called? | NUMBERS 17.4 l.193 against 2 l.34 (600, no limit) | `call` in server/init.luau has no limit a day; who calls again and again is paid each time | **CONTRADICTION** | B |
| Own light for the CALLED Hill of a land | NUMBERS 1, 17.1 | `thank` (l.295) grants at any helped Hill of the land that is its friend, once the hearts are there; `called` is not asked | **DIFFERENT** | B |
| One lost egg a real day under each Hill | nowhere in the six documents | server/init.luau, `Nests:Give` way lostEgg | **DIFFERENT** | B |
| Silver piece ride: called AND ridden | NUMBERS 13.10, 22.21; content/Hearts.luau:45 | server/init.luau:291 sews it for whoever helped a called one | **DIFFERENT** | C |
| Silver native: she may call that weather for 4 min, once a real day | NUMBERS 22.21; by 22.22 third in the order of building | nests/src/server/init.luau:435 sews the piece, nobody asks for it | **MISSING** | C |
| Gong every 20 min, 7 min long, 2 min quiet before and after | NUMBERS 2, 22.20 | Config EVERY 1200, Clock | RIGHT | A |
| One body for each four who helped in the last 20 s | NUMBERS 21.16 | Event.luau `active`, Config.ACTIVE | RIGHT | A |
| Eight lights for 90 s after the last pull | NUMBERS 14.6 | server `giants`, Big:Play | RIGHT | A |
| Hollow 10 min, kitten and horse door | NUMBERS 2 | server/Hollow | RIGHT | A |
| Rain 90 s after it got up, 4 min | NUMBERS 18.5 | server/init.luau | RIGHT | A |
| Chord at 6, 7, 8, 9, 10 hearts | NUMBERS 1, 13.1 | `needed` | RIGHT | A |
| Cord: ten hearts, 2 min, 11 min rest, 30 min same land, all hands, 45 s flower, 5 treats, once a real day | NUMBERS 22.20 | shared/Cords, server/Marvel | RIGHT | B |
| Gold paw for a win alone | NUMBERS 22.17 | server, client/Paws | RIGHT | B |
| A beaten Hill bows | NUMBERS 22.19 | Hills:Knows, client | RIGHT | C |
| Silver ride: the Hill goes its round at dusk | NUMBERS 22.21 | server/Rounds.luau (l.82 asks the piece; written at 00:56Z while this was read, the three stops not checked) | RIGHT | C |

## home

| Rule | Written | Built | Verdict | Weight |
|---|---|---|---|---|
| 45 stars for each new kind of thing that finds its place | NUMBERS 2 l.36, 6 l.64; HOME.md:47; CONTRACTS.md:719; economy.json l.1168 | `put` 595, `Home:Add` 611, `place` 779, `copy` 998 publish Placed and pay nothing; no Bag:Add star in home/server | **MISSING** | A |
| Visitors give things, not stars | NUMBERS 21.28 l.314 (newest); older: home/TOGETHER.md:128 says 120 stars | home/src/shared/Config.luau:85 GIFTS has { star, 120, weight 3 } | **DIFFERENT** | A |
| The giant dreams of the Hill if nobody comes to the gong (after one hour, or on another day) | NUMBERS 17.6 l.204; 21.23 says no other waiting time | `giant` server/init.luau:1764 goes from 1 to 2 only on Hills.Up; Event.luau:502 ends an unhelped Hill without Up. Header l.13 still says dreamt | **MISSING** | B |
| Step 5 brings the first shop, drawn on the sign before she pays | NUMBERS 21.24 against 16.8 and content/Opening.luau:48 (day 77) | Config.BRINGS[5] = bag (l.41) promises it; no shop ever comes (village README: they sleep until an update) | **CONTRADICTION** | B |
| Step 2 only after the first look under a Hill | not in NUMBERS; the bible, first evening | server/init.luau:2049 RegisterStep hollow | **DIFFERENT** | B |
| Price of the steps in stars | NUMBERS 6 | Config l.67-76 | RIGHT | A |
| A step costs the whole sum, 20 to 1,530 | NUMBERS 21.22 | Rules.cost | RIGHT | A |
| Pieces 40 to 300, workplaces 2 to 12, crates 2 to 12 h | NUMBERS 6 | Config l.67-76 | RIGHT | A |
| Copy 40 stars + 2 stuff, brick 5, tower 12 / 300, 24 rooms | NUMBERS 6 | Config | RIGHT | A |
| Giant: eight lights, gets up at the next Hill | NUMBERS 21.23 | Config.GIANT, `giant` | RIGHT | A |
| Wakes at home after 10 min, four tells at most | NUMBERS 20.11 | Config.AWAY, TELLS | RIGHT | A |
| Three things as large as a hill | HOME.md | Config.HILLS | RIGHT | B |
| Guest leaves a light on the gatepost | NUMBERS 22.5 | server/init.luau | RIGHT | B |
| Taking back sets back 10 min | NUMBERS 22.5 | shared/Undo.luau 600 s | RIGHT | B |
| Picture with two faces for the light of a first hill | NUMBERS 22.13 | `firstHill` 1480, client/World/Nights | RIGHT | B |
| Friends side by side, lantern | NUMBERS 21.20 | server, client/World/Beacons | RIGHT | B |
| Bag 12, later 60 | NUMBERS 1 | bag | RIGHT | B |
| Undo 20 steps | NUMBERS 6 | client/World/Build.luau:9, 309 (header says 20; the bound itself not measured) | RIGHT | C |
| Letterbox from step 7 | NUMBERS 21.24 | Config.BOX | RIGHT | C |

## village

| Rule | Written | Built | Verdict | Weight |
|---|---|---|---|---|
| Visitors give things, not stars | NUMBERS 21.28 l.314 (newest); older: home/TOGETHER.md:128 (* = 120 stars) | village/src/shared/Config.luau:28 GIVES star 120, the first of a kind twice (l.27); l.29 HELPER star 60 | **DIFFERENT** | A |
| Shops only from step 5 / day 77 | NUMBERS 20.5, 16.8 | content/Opening.luau:48 row shops is asked by nobody; Rules.most (l.34) starts at step 2 and Rules.comes (l.137) has no caller | **DEAD** | B |

## leap

| Rule | Written | Built | Verdict | Weight |
|---|---|---|---|---|
| 0 to 30 stars a leap | NUMBERS 2 l.35; economy.json l.1312: 15 | leap/src/shared/Rules.luau:55-56: 24/16/8 for the throw + up to 60/48/36 caught = up to 84; full pay for 10 flights a game day, a tenth after that, none after 30 a real day (server/init.luau:30-31) | **DIFFERENT** | A |

## hold and trust

| Rule | Written | Built | Verdict | Weight |
|---|---|---|---|---|
| Trust of one meeting | 15.4 l.171 (newer): 1 for winning + 1 a loved pop; 1 and 4: 1 held right + 1 Big given back + 1 treat; economy.json l.561: 1.7, with treat 2.7 | hold/src/server/init.luau: l.103 loved pops (2 at most), Done +1 for any touch (share > 0), Give +1, Treat +1, cap 3. Without a treat a horse gives 2 or 3, so a common family (3 hearts) can be full at the first meeting | **CONTRADICTION** | A |
| Three hearts at most a meeting | NUMBERS 15.4 | Config.HEARTS 3 | RIGHT | A |
| Comfort heart: three real defeats, once a week | NUMBERS 17.7 | `comfort` | RIGHT | B |

## ring

| Rule | Written | Built | Verdict | Weight |
|---|---|---|---|---|
| A power once a fight for each monster, never twice | RING.md:18 (says the older line should go); NUMBERS 3 | ring/src/server/init.luau:225: with all 36 memories 2 uses | **DIFFERENT** | B |
| A shrunken old Hill: two stars as a kitten | RING.md section 5 | shared/Rules.luau:681 sets need = 1 for every shrunken kitten | **DIFFERENT** | B |
| Clay wins a tie closer than 0.05 s | RING.md:67 | `tap`: clay's own distance is made smaller by a share (trait.close) instead | **DIFFERENT** | C |
| A tie: whose tap was closer to the beat | RING.md:7 | `tap` in shared/Rules.luau | RIGHT | A |
| Stars 15 / 30 / 50 / 90, stuff 2, first win of the day only | NUMBERS 2, 17.4 | Config l.63-64; `pay` 568 | RIGHT | A |
| Beats 1.8 / 2.0 / 2.2 / 2.4 s | NUMBERS 3 | Config | RIGHT | A |
| Wild 2 stars a body, old 3, hers 3 | NUMBERS 3 | Rules, server l.911 | RIGHT | A |
| Heart on the ladder, 1 / 2 / 3, none for a kitten | NUMBERS 15.4 | server l.921, content/Loves | RIGHT | A |
| Second of patience melts from the 10th to the 25th fight | NUMBERS 22.18 | Config.patience l.68-75 | RIGHT | A |
| Wild: power after two beats, its hit one star more | NUMBERS 19.7, 19.8 | Rules.WILD | RIGHT | B |
| The trick is told after the first win or loss | NUMBERS 20.9 | `learn` | RIGHT | B |
| Whoever is out lends light by a slide | NUMBERS 22.4 | server | RIGHT | B |

## wild

| Rule | Written | Built | Verdict | Weight |
|---|---|---|---|---|
| A way for a family she knows brings its egg in the weather of the moment | NUMBERS 13.8; economy.json l.1195 (egg: known). Older 12.5: a stuff she lacks | Wild:Give server/init.luau:371: known gives one heart, which a full family does not need; else Friends:Wish brings the monster in a missing stuff. Only stowaway and odd give an egg | **DIFFERENT** | B |
| Only kittens ask until three lights | NUMBERS 15.3 | ASKS | RIGHT | A |
| Density 60 to 70 a land, sizes 25 / 60 / 12 / 3 % | NUMBERS 4 | Herds, Config | RIGHT | A |
| Guests: every second own day 1 to 17, stay three days, no legend | NUMBERS 21.4, 17.2 | Blankets, content/Calendar | RIGHT | A |
| First golden friend comes by herself | NUMBERS 19.4 | wild/server | RIGHT | A |
| Real day begins 05:00 UTC, week on Saturday | NUMBERS 17.5 | content/Calendar | RIGHT | A |
| A way rests two hours of play | WAYS.md | Config.REST 7200 | RIGHT | B |
| Great weather dresses the wild ones | NUMBERS 18.4 | wild/server | RIGHT | B |

## friends

| Rule | Written | Built | Verdict | Weight |
|---|---|---|---|---|
| Hearts for a family 3 / 3 / 5 / 8 | NUMBERS 18.1 | friends/src/shared/Config.luau:10 | RIGHT | A |
| A golden friend sews a quarter, eight a land, new look per family | NUMBERS 19.1 | friends/server rain1-8 | RIGHT | A |
| First friend of the story, no hearts needed | NUMBERS 18.1 | friends, story | RIGHT | A |
| Book lights at 25 / 50 / 75 pages | NUMBERS 17.1 | content/Big GRANTS | RIGHT | A |
| Page of a guest at once; its light only when its land opens | NUMBERS 17.1, 17.2 | friends/server | RIGHT | B |
| Memories for all three of the team | NUMBERS 1 | Friends:Remember | RIGHT | B |

## big

| Rule | Written | Built | Verdict | Weight |
|---|---|---|---|---|
| One hill at a time out of the hand | no written source found in the six documents | big/src/server/init.luau:607 | **DIFFERENT** | C |
| Cost 0 / 1 / 3 / 8, start 1, first friend 3, ceiling 12 | NUMBERS 1 | content/Big.luau | RIGHT | A |
| Lights at steps 3 / 7 / 9, wins 9 / 18 / 27 | NUMBERS 17.1 | content/Big.luau:43 | RIGHT | A |
| Borrowed: 8 at most, 90 s | NUMBERS 1 | server | RIGHT | A |
| Dizzy after 12 s with fewer than 3 / 8 / 20 memories, never in the ring | NUMBERS 21.9 | `swoons` | RIGHT | A |
| Two pairs of hands fill one thing, each light flies home | NUMBERS 22.3 | server, Together | RIGHT | A |
| Only owner and invited may shrink or move a light | NUMBERS 22.6 | look.may | RIGHT | B |

## nests

| Rule | Written | Built | Verdict | Weight |
|---|---|---|---|---|
| Laying needs a pool of four lights | not in NUMBERS 5 or 12.7; economy.json asks big >= 4; README nests l.9 | nests/src/shared/Config.luau:9, server l.246 | **CONTRADICTION** | B |
| The cap Two who like each other hangs only where it can be done | NUMBERS 21.1 | content/Firsts.luau:156-160 needs friends = 3 only, so it can hang while lay() still refuses (under four lights) | **DIFFERENT** | B |
| Too much is a stitch: eggs, dew, jars | NUMBERS 21.27 | server l.831 cuts dew at five and l.213 lets jars grow without end; no Land:Stitch. bag does it for treats and dye only (HEM, bag l.21) | **MISSING** | C |
| 40 / 40 / 60 / 80 min | NUMBERS 5 | Config | RIGHT | A |
| Three wishes, a sixth each | NUMBERS 5, 12.2 | Rules | RIGHT | A |
| Bed: 40 units, one a real day | NUMBERS 5 | Config.BED | RIGHT | A |
| Dew 4 min, five wait | NUMBERS 17.5 | Config.DEW l.72 | RIGHT | A |
| Three shared memories, something new for each further egg | NUMBERS 5 | `lay` | RIGHT | A |
| One minute in a great weather dyes the egg | NUMBERS 12.3 | Config | RIGHT | B |
| A full nest lays none | NUMBERS 21.26 | `lay` | RIGHT | C |

## tasks

| Rule | Written | Built | Verdict | Weight |
|---|---|---|---|---|
| Once a game day a lost egg lies in one of the six holes | NUMBERS 2 l.29; CONTRACTS.md:713 | no Nests:Give in systems/tasks; eggs come from hills (under a Hill), stowaway, odd, chords and the way itself | **MISSING** | B |
| Pay of the games | economy.json: race 225, herd 375, hide 300, trail 900 (180 to 720 s each) | tasks/src/shared/Config.luau: race 135, herd 150, trail 150, seek 120 (takes 45 to 110 s). About the same a minute, but one place gives a sixth to a half as much a day; 21.29 wants the measured value in economy.json | **DIFFERENT** | B |
| Second hand for the small kinds: 100 a wrong-size problem | NUMBERS 2 | bridge, bell, bubble 100, but keyhole and plug 40, scales 60 | **DIFFERENT** | C |
| Mouse hole 90 stars, 6 stuff | NUMBERS 2 | Config l.105 | RIGHT | A |
| A place pays once a game day | NUMBERS 17.4 | Tasks:Finish | RIGHT | A |
| Three problems sew half a heart each, six holes a sixth | NUMBERS 1 | `sew` | RIGHT | A |
| A race never sews the heart of the land's own game | NUMBERS 22.15 | Config.OWN l.775 | RIGHT | A |
| Holes joined after all six in one go | NUMBERS 22.21 | server/Slide | RIGHT | B |
| Friends set down count on the flower | NUMBERS 22.9 | Kinds/Flower | RIGHT | B |
| Three flags | NUMBERS 21.6 | server/Flags | RIGHT | C |

## folk

| Rule | Written | Built | Verdict | Weight |
|---|---|---|---|---|
| Champions that return only from day 56 | NUMBERS 16.8, content/Opening.luau:46 (champions_return, built = false) | folk/src/server/init.luau:255 `travel` gives jar and silver piece from day one; the row is asked by nobody | **DEAD** | B |
| With one light too few the first at the fire stretches its neck | NUMBERS 22.8 | the light by a nose is there (Camps:Noses l.128), but no sign of any kind in folk or mount clients | **MISSING** | B |
| Rival 150 once a game day, champion 250, once a real week | NUMBERS 2, 17.4 | Config.PAY, `crown` | RIGHT | A |
| Champions out at 2 / 4 / 6 hearts | NUMBERS 1 | Cast | RIGHT | A |
| Ten minutes of quiet; first day closed for strangers only | NUMBERS 21.17, 22.2 | Asks:May (the exception for Roblox friends is in; it was built while this was read) | RIGHT | A |
| From fire to fire, stronger every third, stars only the first of a real day | NUMBERS 21.3 | Camps | RIGHT | B |
| Baron's far too large part shrinks | NUMBERS 21.14 | client/World/Baron | RIGHT | C |

## story and hearts

| Rule | Written | Built | Verdict | Weight |
|---|---|---|---|---|
| Fourteen hearts, ten fill the patch | NUMBERS 1, 13.1 | content/Hearts.luau | RIGHT | A |
| Silver only after ten hearts | NUMBERS 13.10 | story/server | RIGHT | B |
| Dreams sew a quarter, four a land | NUMBERS 20.13 | content/Hearts dream1-4 | RIGHT | B |
| Never three of a kind in the hands | NUMBERS 21.30 | tasks verb, story/Pull | RIGHT | B |

## opening (clock of the release)

| Rule | Written | Built | Verdict | Weight |
|---|---|---|---|---|
| Day 0 of the release | NUMBERS 20.12 | content/Opening.luau:34 ZERO = nil: until the owner's day is written there everything built is open (night, dusk, dreams, cups). Meant so, but a must before launch | **DIFFERENT** | B |
| Later starters: two lands never within seven days | NUMBERS 19.6, 20.2 | Opening.due l.122 is called by a spec only | **DEAD** | C |

## work

| Rule | Written | Built | Verdict | Weight |
|---|---|---|---|---|
| As many workplaces as one likes, 2 to 12 | NUMBERS 6 | work/src/shared/Config.luau:39: six kinds can be built, one of each (server l.146), so steps 6 to 10 sell places that stay empty | **DIFFERENT** | B |
| Press 300 a stone, thirty a day, only what the next step does not need | NUMBERS 21.28, 20.14 | server/Press.luau:179 | RIGHT | B |
| Each place its own price | NUMBERS 21.28 | Config.PRICE | RIGHT | B |

## the small ones: night, clouds, crumbs, caps, dew, chain, bag, hem, noses, tailor, map

| Rule | Written | Built | Verdict | Weight |
|---|---|---|---|---|
| Cloud: 60 stars once a game day and land, 4 min, front 8 s | CLOUDS.md, NUMBERS 18.3 | clouds/shared/Config.luau:30 | RIGHT | A |
| Crumbs 1 / 2 / 3 / 3 in a cell of 40 studs | NUMBERS 20.10 | crumbs/shared/Config.luau:3-4 | RIGHT | A |
| One cap a sunrise, the first of a real day brought forward | NUMBERS 21.1 | caps/server | RIGHT | A |
| Dew pays no stars, once a kind and real day | NUMBERS 17.5 | dew/server | RIGHT | A |
| 15 stars for a new kind in a chain, once | NUMBERS 6 | chain/server l.88 | RIGHT | A |
| Two noses: one light, 90 s, once a game day a pair, two at most | NUMBERS 21.13 | mount/server | RIGHT | A |
| One tailor's piece a day in all, shop one a week for 1,000, window of six, three wait | NUMBERS 19.3, 20.1 | content/Wardrobe.luau:46-48, hero_studio/shared/Rules | RIGHT | A |
| Friends on the map, one tap, Come! | NUMBERS 22.1 | hud/client/Screens/Map, Pals | RIGHT | A |
| The dark hole says what fits | NUMBERS 22.7 | hud/shared/Fits, client l.614 | RIGHT | A |
| Suction Night 15 waves full, 15 half, only who moved a light | NUMBERS 17.4 | night/shared/Pay.luau:10, server l.566 | RIGHT | B |
| Every row of Firsts has a place (62 of 62 built) | NUMBERS 22.11 | content/Firsts; caps/server/Places read by search only | RIGHT | B |
| Treats 30 | NUMBERS 1 | bag | RIGHT | B |
| Hem 500 a stitch, forty a day, from step 6, only surplus | NUMBERS 20.15 | land/server/Hem.luau | RIGHT | B |
| A house opens the lining as far as a kitten needs | NUMBERS 22.10 | plush/shared/Config l.41 | RIGHT | B |
| Giants at dusk from day 28 | NUMBERS 16.8 | dusk/server l.118 | RIGHT | C |

## What was not checked

- Nothing was run or played. RIGHT rows of the ring, big, wild and nests rest on reading the server and the shared rules; what a player sees was read only where the client is named.
- Not read or only searched: caps/Places, folk Rows, Cups and Swaps, the Hill's round at dusk beyond its question, speeds of the bodies, powers in the open world (warm air), the turned rules of the cups, content/Ways against each row of WAYS.md, the rooms of the Hollows, the times of the first evening minute by minute.
- Dreams, Suction Night and dusk belong to later days of the release and were read only for pay and date.
- Config rows nobody reads were searched by name in the systems named above, not in every system. The systems of the old game (seesaw, together, ranch, flight ...) were left out.
- The pay of the small games of the lands (chord 40, dog 25, beanstalk 40, toe, castle and look 10 each, bubble 30, lining 90, pockets 10) has no number in the design; they are paid once a day.
