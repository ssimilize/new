# What the first release promises and what is really there

State: 24 Dec 2026, 14:40, commit 15b626c5 plus what lay uncommitted in the folder. Read from the files only: nothing was run, no spec, no Studio.
**THERE** means a server rule, a client that shows it and a way for a player to come upon it exist in code. It does not mean that anybody has seen it
work. **unproven** means searched, not settled. Faults are in `reviews/`; here is only what is not there.

Short paths: `tasks/server` = `systems/tasks/src/server/init.luau`, `NUMBERS`, `CALENDAR`, `HOME`, `toon` = files of this folder.

## 1. What a player would miss, the most missed first

Evening: **1** = first evening, **2-7**, **8-35** = days.

| # | When | Promised | There | Missing | Team | Size |
|---|---|---|---|---|---|---|
| 1 | 2-7, 8-35 | A friend grows with what it has lived: 3, 8, 20 memories = horse, house, hill (`content/Big.luau:64`), 36 kinds, each with the system that notices it (`content/Memories.luau:9-45`) | 19 kinds are noticed by a call of `Friends:Remember` (list in part 2) | **17 kinds are noticed by nobody:** bridge, jump, swim, view, grass, bath, land (body); rain, night (land); pour, borrow (body); duet (ring); house, nap, visitor (home); cup (folk); seesaw (tools). 19 is less than 20: **a friend that did not begin as a hill can never become one**, and before the dreams there are only 17. Two parents for an egg share memories more slowly too (`nests/server:225`) | body 9, home 3, land 2, ring 1, folk 1, tools 1 | small each |
| 2 | 8-35 | Day 14: Suction Night (`NUMBERS:184`) | Server committed "not run yet" (eb5d0a2a). Client being written now, uncommitted: bell with three offers (`night/client:115-153`), pull, show | Never played. No date (day 14) and no "bell from step 3" (`NUMBERS:183`): the bell offers itself on every ranch from the first minute. The bell that trembles by itself for the first night (`HOME:98`): searched "trembl" in night, nothing | dreams | large |
| 3 | 8-35 | Day 21: Painted Forest. "On a land's Saturday the whole server pulls the thread and it unfolds" (`NUMBERS:164,184`) | Ground, herds, one story (`story/server/Painted.luau`), an egg | **No release clock at all:** `content/Lands.luau:169` opens three lands for good. No unfolding scene, no rule for later starters (`NUMBERS:229,238`). In the land: no Hills, no champions, no places of tasks (no row in `hills/shared/Config`, `folk/shared/Cast`, `tasks/shared/Config`), no lane that owns it | lead names one; land, hills, folk, games | large |
| 4 | 8-35 | "Something new every Saturday, for ever": a guest held for the first time that week brings a piece for the home in the stuff of the land it visits (`NUMBERS:133`, `CALENDAR:51`) | Guests stand there every week (`wild/server:663-708`); pieces in the home | The gift. No weekly rule in home, friends, hold or wild, and no piece in a foreign stuff (`<piece>@<stuff>` is in no shared file of home) | wild (rule), home (piece in stuff) | medium |
| 5 | 2-7 | A wonder of the day that waits for whoever has not seen it (`CALENDAR:29`), with its silver piece, clothes, memory and picture | Hills builds it right now, uncommitted: `content/Wonders.luau`, `hills/server/Marvel.luau`, `hills/client/Omen.luau` | **The three shows do not listen to it.** The dog, the Long Breath and "the game is over" still follow their own clocks, three times on one day (`land/shared/Dog.luau:15`, `jelly/shared/Clock.luau:13`, `plush/shared/Seek.luau:49`). As it stands, the sky announces the dog and he sleeps on, and she is paid for having seen it. Also missing: memory and picture (`CALENDAR:45`) | land (dog), tools (breath), dreams (plush); hills is on the rest | small each |
| 6 | 1, 2-7 | Building, twelve workplaces with four works each (`DESIGN:96`, `NUMBERS:160`) | Garden, mill, oven (`work/shared/Config.luau:39`) | Nine of twelve cannot be built: fetch, collector, post, press, dye, rain, dynamo, copier, tower. The step prices give 12 places at step 10 (`home/shared/Config.luau:41`), so from step 3 on there is nothing new to put there. The call tower that brings visitors is one of them | games | large; two a week is enough |
| 7 | 1 | At minute 10 a present beside the door: four bricks with sleepy faces, *tink, tonk*; at minute 11 one learns there that light can be moved (`HOME:91-92`) | Bricks, their faces, the row and its pay (`systems/chain`); a brick costs 5 stars (`home/shared/Config.luau:23`) | The present. Nobody gives bricks (searched "brick" in story, home, bag, chain server). So chains have no door on the first evening | home, with start | small |
| 8 | 1, 2-7 | Way 13, the breathing house: one of nine cottages, another every day (`toon:196`, `BUILD:64`, `WAYS:164`) | A row in `content/Ways.luau:85`, with `system = "land"` | Everything. It is one of the twelve ways the release is made of. The pinwheel of minute 12 is to turn towards it (`HOME:93`) | land (or games, who own the other hidden ones) | medium |
| 9 | 2-7 | Dew: every kind of thing glitters in the morning, whoever does it first shakes it off and the egg gets warmer (`NUMBERS:179`) | Taken by tasks, work, building and the row (`tasks/server:327`, `work/server:285`, `home/server:420`) | Nobody else takes it: ring (first wild one), hills (bell), mount (bath). Things of those kinds do not glitter either: only `tasks/client/Wet.luau` asks for drops | ring, hills, body; games for the look | small each |
| 10 | 2-7, 8-35 | Problems of the wrong size; "three put right" is a piece of every land | Toon six. Plush two (`tasks/shared/Config.luau:473-474`), Jelly two (`:532-533`) | **The third in Plush and in Jelly.** Only the first time at a place sews (`tasks/server:333`), so two places sew two pieces and the third can never be had. The small problems of the land pages are not there: bell rope, knotted Penglings (`plush:98`); stranded gummy, snoring frog, nine lost lamps (`jelly:104`) | games | medium |
| 11 | 2-7 | Toon full of problems | Five places are written and shut with `later`: third_stone, sun_shade, flower_door, hedge_cart, picnic (`tasks/shared/Config.luau:372,382-385`) | Their kinds: gap in a stone, light, plate, wall, flock | games | medium |
| 12 | 8-35 | Day 35: dreams, or her own day 15 (`NUMBERS:184,239`) | Built, server and client | The date and the own day. Today they are open from the first minute, so day 35 brings nothing new. Needs the same release clock as 2 and 3 | dreams, lead | small |
| 13 | 1 | The beanstalk: from everywhere the first thing one wants to climb, 330 high, into a cloud (`toon:20,66`) | It stands there; its leaves can be stood on (`mount/shared/Config.luau:59`) | What is on top and what happens on the way: `systems/toon/README.md:22` says "still to write" | land | medium |
| 14 | 1, 2-7 | Four ways past the dog: under, over, lean on him, step over him (`toon:50`) | Under, over, and he gets up once a week | The house that leans on him (`systems/toon/README.md:22`) | land | small |
| 15 | 2-7 | The Crow Screen: a film at dusk on a bed sheet (`toon:69,194`) | Nothing but the corner (`systems/toon/README.md:22`) | All of it. A reason to be there at one hour of the day | land | medium |
| 16 | 2-7 | A kitten floor in Jelly as in Toon | Six holes as places (`tasks/shared/Config.luau:599-604`) | What is behind the doors "glass" and "under_candy", sugar for the ants (`systems/jelly/README.md:29`) | tools | medium |
| 17 | 2-7 | Activities of Jelly's own page | Shared kinds with other places | Seven of its own (`systems/jelly/README.md:29` names them as open, for games) | games | large |
| 18 | 8-35 | Three wins sew the next ribbon on, each season a new cloth (`NUMBERS:122`) | The jar at the fire, once a day (`folk/server:269-287`) | Ribbons: searched "ribbon" in ring and folk server, nothing | folk | small |
| 19 | 2-7 | The first link gets a bow, flags over the gate, the paw that catches the greatest row (`HOME:96`) | The row falls and pays | These three and own sounds (`systems/chain/README.md:28-29`) | home, with tools (chain) and sound | medium |
| 20 | 8-35 | The dream of the week, one seed for everybody, with your friends' depth beside the bed (`NUMBERS:126`) | Dreams by seed | No week anywhere in `dreams/server` | dreams | medium |
| 21 | 8-35 | Way 11, carried off (`toon:196`) | The row in Ways | Not built (`systems/plush/README.md:36`). Not one of the twelve | dreams, land | medium |
| 22 | 8-35 | Eggs outside the door while the home is away; a visitor's friend as a parent | Eggs and nests | Both (`systems/nests/README.md:55-56`) | folk | medium |
| 23 | 8-35 | The turned rule of the week in the cups (`CALENDAR:53`) | Both cups | The rule. Cups are an update by `NUMBERS:159`, so last | folk, ring | medium |
| 24 | 2-7 | Wishes of the folk: a far view, the sea, a hide and seek | All other wishes | These three (`systems/village/README.md:32`) | folk | small |

## 2. The whole table

### Monsters: the twelve ways (`BUILD:64`)

| Promised | State | Where, or what is missing |
|---|---|---|
| Give back | THERE | `hold/server:289` |
| Cub of a Hill | THERE | `hills/server:350` |
| Visitor who stays | THERE | `home/server:984` |
| Egg of two friends | THERE | `nests/server:239`; slowed by row 1 of part 1 |
| Lost egg | THERE | `nests/server:424-470,810` |
| Stowaway | THERE | `stowaway/server:86` |
| Level plank (scales) | THERE | tasks: snail_scale, pillow_scale, wobble_scale |
| Breathing house | MISSING | only `content/Ways.luau:85` |
| Hat thief | THERE | tasks: hat_den, bonnet_den, jelly_hats |
| Cork | THERE | tasks: stuck_giant, stuffed_burrow, stuck_sweet |
| Race | THERE | tasks: round_dog, hem_race, ring_race; way `tasks/shared/Config.luau:628` |
| Footprint pond | THERE | tasks: soft_ground, soft_belly, soft_jam |
| Guests from under the cloud, new every week | THERE | `wild/server:663-708`, `friends/server:358,468` |
| Guest's weekly piece for the home | MISSING | part 1, row 4 |

### Growing

| Promised | State | Where, or what is missing |
|---|---|---|
| Sizes held by memories | HALF | noticed: fight, giant, rescue, friend, snack, power, work, hill, hollow, dream, deep, egg, race, hole, gap, herd, rival, print, photo |
| Lights from friends, called Hills, home steps 3, 7, 9, pages 25, 50, 75, champions | THERE | `story:365`, `hills:224`, `home:253`, `friends:419`, `folk:255` (servers) |
| Album with 36 pictures | HALF | `friends/client/Screens/Album.luau`; 17 pictures can never be filled |
| Baths of another stuff | HALF | bath, two minutes in the stuff, `Mount.Dipped`; no memory, no dew |

### The land and its day

| Promised | State | Where, or what is missing |
|---|---|---|
| Toon, Plush, Jelly as ground, herds, weather, hours | THERE | systems land, wild, clouds |
| The dog gets up | HALF | `land/client/Hound.luau`, `land/server/Lost.luau`; own clock, not the wonder's |
| The Long Breath | HALF | `jelly/shared/Clock.luau`, `land/client/Ebb.luau`; own clock |
| The game is over | HALF | `plush/server/Hunt.luau`, `plush/client/Seek.luau`; own clock |
| The wonder waits, is announced, pays | HALF | being written, uncommitted |
| Sheep Express | THERE | `land/client/Express.luau` |
| Crow Screen, beanstalk, house leans on the dog | MISSING | `systems/toon/README.md:22` |
| Plush: cords, rides, lining, swap, weekly hide and seek | THERE | never green, never seen by its README; way 11 MISSING |
| Jelly: bell, sock, hiccups, frog, hall | THERE | rest of the kitten floor MISSING |
| Twelve kinds with a golden rim in each land | THERE | `land/shared/Twelve.luau`; that each does something in all four sizes: unproven |
| Music of each land by day and by night | unproven | no file of that name in `core/client`; ask sound |

### Hills and the gong

| Promised | State | Where, or what is missing |
|---|---|---|
| Gong, nine Hills of three lands, helping them, rain after it | THERE | hills |
| Hollow inside a Hill | THERE | `hills/client/Cave.luau` |
| Calling a Hill with the chord, riding it | THERE | `hills/client/Chord.luau:135`, `hills/server:214` |
| One clock for all great things | HALF | gong and wonder; the three scenes stand outside |

### Tasks

| Promised | State | Where, or what is missing |
|---|---|---|
| Six mouse holes in each land | THERE | tasks; two of Jelly are empty behind the door |
| Problems of the wrong size | HALF | Toon 6 and 5 shut, Plush 2, Jelly 2 |
| Look-out, copy, seek, hat, pond, cork, race, trail | THERE | all three lands |
| Sumo | THERE | Toon and Jelly |
| Dew | HALF | tasks, work, building, row |
| Crumbs: stuffs picked up while walking (`NUMBERS:246`) | THERE | systems/crumbs, committed today (d60a5bac) |

### Ring and people

| Promised | State | Where, or what is missing |
|---|---|---|
| Wild fights, friends hop in, pay | THERE | ring |
| Duet as a memory | MISSING | the word is only in the icons and texts of friends |
| Nine champions, travelling champions with a jar and a silver piece | THERE | `folk/server:219-259` |
| Camps of rivals with the jar | THERE | `folk/server:269-317` |
| Ribbons and the cloth of the season | MISSING | part 1, row 18 |
| Small and Great Cup | THERE, too early | part 3 |
| Village under the doorstep: wishes, streets | THERE | three wishes MISSING |
| Shops of the village | HALF | pure rules only; an update by design, not a gap |

### Home

| Promised | State | Where, or what is missing |
|---|---|---|
| Building, rooms, towers, bag, steps 1 to 10 | THERE | `home/shared/Config.luau:31-41` |
| Work | HALF | three of twelve places |
| Visitors with presents | THERE | `home/server:1021` |
| Chains | HALF | row there; its present, bow, flags, paw MISSING |
| The walk to the three lands | THERE | systems/walk, committed 14:32, "specs and pictures" still open |
| First evening at home (`HOME:87-99`) | HALF | present of bricks, the paw, the trembling bell MISSING; pinwheel there but its goal is not |

### Clothes, hearts, book

| Promised | State | Where, or what is missing |
|---|---|---|
| Ten golden and ten silver pieces in each land | HALF | "three put right" impossible in Plush and Jelly; "wonder" waits for row 5 |
| Clothes are found: tailor, hill, sewn, friend, sky, shop | THERE | `hero_studio/server/Wild.luau` |
| Two wonder pieces for each land | HALF | `content/Wardrobe.luau:404`, given by the uncommitted Marvel |
| Trick page and strip | THERE | 50cb2ecd |

### Calendar

| Promised | State | Where, or what is missing |
|---|---|---|
| Release clock: a land or a thing opens on its Saturday | MISSING | `content/Lands.luau:169` is the only switch, by hand |
| Day 14, Suction Night | HALF | server and half a client, not run |
| Day 21, Painted Forest | HALF | ground and one story |
| Day 35, dreams | HALF | built, no date |
| Dream of the week | MISSING | part 1, row 20 |
| Guests of the week | THERE | wild |
| Later starters | MISSING | nothing about her own day found in dreams, folk, night, story, home |

## 3. The other way round

| In the code | What it contradicts or lacks |
|---|---|
| Dreams open from the first minute | `NUMBERS:161,184,239`: none in the release, day 35, own day 15 |
| Small and Great Cup open to everybody at once (`folk/server/Cups.luau`) | `NUMBERS:240`: own day 8 with three friends who have each won a fight; Great after three Small evenings |
| The bell of Suction Night has no look at the step of the home | `NUMBERS:183`: from step 3 on |
| Cups, and Suction Night, run in the wild release | `NUMBERS:159-160` lists both as updates |
| Night, Walk, Dew are in no list of `content/Release.luau`, so they run in both games | the wild list names its systems one by one |
| The text of Dew's `system.json` still says that it counts twice in stars | `NUMBERS:179`: it warms the egg, no stars |
| Three weekly clocks "three times on one day" | `CALENDAR:43`: the wonder's page wins over the land's |
| Ways "freed", lost baby, bowl, herd, hiccups | more than the promised twelve; good, but no document counts them in |

## 4. The largest hole for somebody who plays every day of the first five weeks

After the first week nothing arrives: there is no release clock, so day 14, 21 and 35 pass like any other day, Suction Night has never been played, and Painted
Forest is a ground without Hills, champions or places. What should carry the days between them is cut off just before its end: a friend can collect 19 of the 20
memories it needs to become a hill, the weekly guest brings nothing home, and only three of twelve workplaces can ever be built. The memories are by far the
cheapest to mend, one or two lines for each kind in six teams; the release clock comes next, because Suction Night, Painted Forest and dreams all wait for it.

## 5. Who does it (lead, 19:50Z)

Order in each line = order of work, after the findings of your reviews. **A** = before the first release is called finished, **B** = in the first five weeks. A thing that comes later asks `content/Opening.luau` (`Opening.open(id, now, own)`), never a date of its own.

| Team | A | B |
|---|---|---|
| wild | **Memories nobody notices, eleven of the seventeen in one small module of `friends`** (server, once a second from `Mount`, `Big`, `Land`): bridge, jump, swim, view, grass, bath, land, pour, borrow, rain, night. A spec that goes through `content/Memories` and fails for any kind without a caller. Then: first friend of a guest family that week brings its piece for the home (`NUMBERS` 13.14) | |
| home | Memories house, nap, visitor. **She wakes up at home** (`NUMBERS` 20.11, `Home:Morning`). The present of four bricks at minute 10. The guest's piece in the stuff of its land (`<piece>@<stuff>`, with `stuff`) | bow on the first link, flags over the gate, the paw (with tools) |
| body | Dew for the bath. **On her own feet** (`HERO` 7). Puts her on her ranch when she comes back | |
| hero | On her own feet, avatars and names of others hidden, entrances, footsteps | |
| ring | Memory duet. Dew for the first wild one. Camera by the real head (R3). A trick one knows (20.9) | |
| folk | Memory cup. `Opening` for the cups (winners 3, small_cups 3) and the shops (step 5) | ribbons of the jar, three wishes, eggs outside the door |
| tools | Memory seesaw. The Long Breath follows `content/Wonders`. The two doors of Jelly's kitten floor | own pieces of the chain |
| hills | Dew for the bell. Silver square of the wonder | |
| land | The dog follows `content/Wonders`. The top of the beanstalk and the way up. `Lands.choose(Opening.lands(now))` on both sides before anybody asks for a height (with engine) | a house leans on the dog; the Crow Screen; a land unfolds before the whole server |
| dreams | `night`: `Opening`, step 3, the bell that trembles by itself the first time. Dreams: `Opening` (own day 15, guests from day 0). Plush's game follows `content/Wonders`. The first dream of a real day sews a quarter heart (20.13) | the dream of the week; carried off |
| games | **The third wrong-size problem in Plush and in Jelly** (without it their patch can never be whole). The breathing house (way 13). The five Toon places shut with `later`. Five more workplaces: fetch, post, press, dye, tower | seven kinds of Jelly's own, the last four workplaces |
| start | `Opening.pretend(0)` in the evening bot and one evening each at day 14 and 35. Minute 10 the bricks, minute 11 she hops off by herself. A second bot evening: day 2, from waking up on | |
| studio, wear | review `wardrobe`; thirteen pieces for the weather | |
| hud | What comes next: the folded land on the blanket map says in how many mornings it opens (`Opening.next`); the strip of a trick | |
| engine | `Opening.pretend(Workspace:GetAttribute("ReleaseDay"))` in Studio only; name tags off in the layout | |
| sound | crumbs (nine), hop off, on, the jump with wings, the morning, a trick learnt | |

Painted Forest (day 21) starts when the first three lands stand; until then nobody builds in it.

