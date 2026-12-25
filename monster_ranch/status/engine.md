# Lane engine: running note

Page: `design/wild/lanes/engine.md`. Numbers: `design/engine-facts.md` ("The open world: sizes, streams, bodies").

- **The open world is the game** (`Release.Set = "wild"`), boots clean but for two pictures that do not load; the old game still boots with `choose("sky")`.
- **The camera has a guard** (`core/client/Stage/Guard.luau`, page `design/wild/CAMERA.md`): say `subject` (and `through`) in `Stage.Camera:Take`. `labs/play` reports blind seconds, `python tools/blind.py film.mp4` counts them in any film.
- **One purse for all loaders**: `Cover.Work(seconds, closed)` instead of a clock of your own.
- `Touch.Keep("E", busy)`: a key that somebody else answers does not also touch the nearest thing.
- Scenes of `labs/play` begin behind the film of minute one (`film = true` keeps it) at ten in the morning.
- Tools: `scripts/crowd` = 20 players without Studio; `scripts/heap` = who holds the Lua memory; `labs/play` = 1 to 8 clients in Studio.
- 20 players: 0.5 KB/s each and 20 ms of server work a second. Fine.
- **A built place reads a recipe file only when its first thing is made**: `scripts/kits` writes `packages/Craft/Index.luau` into the built tree (`labs/play` calls it; a publish build must, too). Never in the working tree.
- **Before you trust a frame number: an empty edit view first.** On battery or at 100 % CPU it alone takes 70 to 90 ms a frame (24 Dec, 21:00 to 21:30Z); `(Get-CimInstance Win32_Battery).BatteryStatus` 1 = on battery.
- **What nobody can reach yet is not in a built place** (`scripts/closed`, rules in `scripts/lib/closed`; `tools/playable.py` calls it, `--all` leaves it in): clothes, furniture, rows and painters of closed lands and the rest of the old game. A land in `Lands.FIRST` or a system out of `Release.Off` brings its things back by itself. What opens later (`Release.Later`: Dreams, day 35) is left out too: `--out` writes `Late = false` into the copy, `--everything` keeps it in (`labs/play/play.py --build` does, for scenes and films). Census: 22.68 MB before, **18.65 in the place for players** (budget 20, 574 scripts fewer); `yard check` builds straight from the tree, so `scripts/census` leaves the same files out by itself and says 18.52 (`script_bytes_closed` is the rest; the recipe list makes the difference). That copy starts: WildBoot 5/5; the wardrobe has nothing missing at any open place. Whoever needs something of the dreams looks with `FindFirstChild("Dreams")` or `GetSystem` first. `lune run scripts/closed -- --why <word>` says who asks for a file. Whoever asks for a missing one gets a warning with its name (`packages/Shelf`). A name put together out of world and word must be put together in Dreams, Home or Caps.Signs, or the lib has to hear of it (NEAR); `core/tests/Closed.spec` watches.
- **Bodies are made in an order** (d272e58b): who is told to change size, her own, the one she meets, her other sizes, the herd, which pauses in the middle of its sewing. `Critter:Pop(form)` keeps the old body until the new one is made. `Critters.Stats().made` says how long each waited and took. Not measured in Studio yet: next bus, scene `meet`.
- **Checked 24 Dec 23:00 on it:** Critters 87 of 87 (nine files), core and packages 92 of 92, KitNear 5, KitLife 9, Live 21. Kit 15 of 16: plays/lamp cannot be built and 32 recipes are over their triangle limit (plays 12, chords 7, jelly 6, home 2, land 2, odd 2, plush 1); their lanes know, chords, odd, jelly and plush through the lead.
- **Checked 24 Dec evening:** Critters 16, CrittersOwn 12, CrittersMine 2, CrittersInside 1, KitNear 1, Cover 9, Guard 8, StageCamera 17, things 3, Purse 3, QABridge 7, Blind and film_frames 3: green. Kit 15 of 16 (chords/twin: lathe colour). To run again: WildBoot, Boot, KitLife, Skins (were red only for recipes made twice, mended by hills), `yard check`.
- **A phone's 64 MB of models**: Toon counts as home and loaded without a limit; now four fifths at most ahead of time (`core/client/World/Kit`, AHEAD). **The server's 150 MB** (`core/server/Kit`): 64 baked unasked, above 120 it lets go what no client has any more, above 150 it names the lands.
- **What is near comes first** (server and phone; plain things nearer than 40 studs stay hidden), the cover waits for them; films stay on quality 3 (`args.quality`).
- **`Critters.Mine(line, stuff, form)`** = her own four bodies before all others, **`Critters.Foe(...)`** = those of the wild one she may meet next, right after. **`Critters/Inside`**: whoever has the camera inside her body steps back (from within, an outline is a black sky). **Skin and ink hull are one mesh: never leave a body or a tree between 0 and 1 of transparency, the hull lies over it in black rags.** `World/Kit`: what is larger than 20 studs is no box; it grows out of the ground in 0.35 s.
- **The place is packed** (`lune run scripts/pack -- <place>`, zstd, every block compared): 79.8 to 57.3 MB in 3 s, opened and played in Studio. A publish build must call it, too.
- **The first five seconds fetch nothing for the horizon** (`Critters/Here`): activities put monsters of any line in place in the first frames (Flower, Bedtime, Seek; the line is drawn by lot), and each was sent for at once. Now only who is 45 pixels high, her own, in a picture, or asked for by `Critters.Preload/Mine/Foe` is; the rest after five seconds as before. Nothing more in the box at joining. `ShelfGame` 2 of 2.
- **What the client's Lua holds** (`lune run scripts/heap -- --walk yes`, in a built copy; 4 minutes, no Studio): 45.5 MB twenty seconds after joining, now **41.9**. (1) Compiled code 19.1 (1,192 modules: tasks 1.2, Wear 1.6, Critters with Kit 2.5, story, home, hud 0.7 each, ring 0.6): halved only when each lane reads its shows with the first use (`require` inside the function that begins them), some 8 lanes, a morning each. (2) Monsters: 8.5 of data, **now 4.9**: the copy of each picture for the coats lies packed (`Critters/Kept`, 40 pictures 6.7 to 1.8 MB, nothing lost). Next there: one table for each key of a clip, 144 bytes where 48 do (`Kit/Player.compile`, comes from the workshop). (3) What stands in the land, 5.9: one row for every thing of all open lands (`land/client/Stream._of` 2.8, land's) and the kit's list of what to load ahead (`World/Kit._groups` 1.9, mine). Then packages/Wear 1.5 of poses and all songs 1.2, compiled at the start (`Stage/Music`). What only a local of a function knows is not seen; garbage comes on top, about as much again.
- **On a phone** none of Studio's 5.4 GB. From play minus Edit, quality 3: Lua 100 to 150 MB (with garbage), textures 85 to 171, ground 83, mesh parts 37, instances about 30, scripts 24 (16 with the shelves), the rest about 110: some 500 to 600 MB of our own, and the Roblox app itself on top, which nobody has measured. Budget 600 on a small phone, 1,000 on a middle one: it will not fit a small one at quality 3. Only a private published place on a real phone says it.
- **Taken at the start, client Lua, about 48 MB** (`labs/play` prints it): Land 9.4, Stage 6.0, Hero 4.1, Hero_studio 3.7, Mount 3.4, Critters 2.4, Story 1.7, Big 1.7 .. The whole heap in play is 114 to 142 MB.
- **Frame report** (previews/reports/frame.md), before and after: `Store:Get` 2.18 to 0.063 us; critters nobody sees at quality 1: every sixth frame, posing 1 ms at most (was 2). `Rig.cache`: 48.4 KB a rig, 108 rigs 5.2 MB: stays. Open: a cold square of ground (land), a herd that wakes (wild), stream drops (land).
- **Recipes:** 10,000 triangles at most; the field `most = n` sets a lower limit, never a higher one; Land 160,000 in all, Toon carved 80,000.
- **Light:** night = the sun where the moon would stand, share 0.3 (ground 0.148). Noon 0.56, too much: `Stage/Measure` SUN 0.34, DEEP 0.24, the air half as thick when the sun is low; to be tuned in Studio (bus 6, films: lit lawn still 0.48 to 0.50 at ten, 0.69 on the light meadow by the pond; aim 0.42).
- **Words outside the interface:** `core/server/Farewell` (why a ranch could not be opened), `Critters/Cards` (cards of Film City), en, es, pt.
- **`labs/play` scenes that act in a player's name** (`stage.call("call", ...)`) now reach her phone; before, `busy` stayed "film" and home, hammer and thumb did nothing.
- **Specs of the old game** (tower of worlds) lie in `core/tests/sky`: by name or `--all`. KitWorlds and three cases of KitSoon are red there.
- **Editable meshes alive when the land stands: 0; pictures 20, 1.6 MB** (`core/tests/Alive.spec`: at most 6 and 3 MB). `core/client/Editable` says in the console when a published game may draw none: the owner switches it on in the Creator Dashboard.
- **Custom events** go out with their fields as CustomField01 to 03 (`core/server/Fields`). **A pad pulled out** lets go of what it held (`UI/Touch`); whoever reads a stick listens to `GamepadDisconnected` herself.
- **`Kit:Expect(name)`** is served before the whole meadow. **Reduced motion:** the eye cuts instead of flying.
- **What had only been asked for ahead is asked for once more when somebody needs it** (`Kit:_want`): the server then takes it out of its long line. Before, the room behind a door came after about ten seconds. **`packages/Trace`** is what `xpcall` gets, never `debug.traceback` alone.
- **`yard check --fast` 25 Dec 01:50Z: not green, for want of time.** lint ran out of its 180 s, alone it takes 50 s: 0 errors. test ran out of 600 s with 15 lanes beside it. format: three files, all with their owners. To run on a quiet PC.
- **`ContentId 203785492` and `122244407661982`** in the console of every play: in none of our files (`git grep`), so they come from Roblox itself; leave them.
- **Open:** Lua memory of the client (98 to 155 MB, budget 40); the crowd on the weakest quality measured in Studio; frames over 100 ms while riding.

## The Studio bus (BUILD.md 7)

Wishes to session `b2c8e4d6`. The place is built from HEAD: commit what you want to see. Films in `previews/film`.

| Drive | What | Result |
|---|---|---|
| 0, 16:52Z | first boot, a minute of roaming | clean but for one half-written file |
| 1, 18:01Z | join, minute one | the old state: most lanes had not committed. 52 pictures a second, moving after 4.1 s |
| 2, 19:53Z | minute one | `bus2_minute_*`: plays; the eye once under the hill |
| 2 | ride through four sizes | `bus2_ride_*`: 21 of 55 s blind (camera in the ground), longest frame 760 ms |
| 2 | fight on the bridge | `bus2_fight_*`: camera inside the hero's hair for 15 s |
| 2 | home | under the film of minute one; numbers only |
| 2 | for the owner | `bus2_owner.mp4`, 50 s |
| 3, 21:00Z | ride (on battery, 11 pictures a second: no frame numbers) | `bus3_ride_*`: only the wait before it; the scene broke at ride.luau:62 (no third leaf at the stalk), told body |
| 3 | fight | `bus3_fight_1`: house won in 6 beats in 20 s, 1.25 s blind; both fighters plain stand-ins for four beats, because the loaders starved on long frames (mended: `Cover`) |
| 4, 23:25Z | fight (quality 3, mains power) | `bus4_fight_1/2`: house won in 6 to 8 beats; 38 pictures a second, median 19 ms, 95 % 48; moving after 7 s; blind 5.5 s, nearly all while the scene skips minute one; black sky from inside a body (mended); the other one an egg for 8 s (`Critters.Foe`) |
| 4 | home | `bus4_home_1..3`: teacup to house, tower, room, night; 46 a second, median 17 ms, 95 % 38; to size 3 = 103 ms median; client Lua 100 MB; night sky black (lead mends) |
| 5, 25 Dec 00:55Z | night (quality 3, all of bus 5) | `previews/wild/engine_hour_*.jpg`: painted sky, no black |
| 5 | fight | `bus5_fight_1/2`: 8 beats in 30.6 s, both whole from the first moment; blind 1.0 s; 33 a second, 95 % 53 ms; the black in the holding is her trail (hero) |
| 5 | home | `bus5_home_1/2`: day, dusk, night; to size 3 = 21.8 ms median (was 103); 42 a second; blind 0.25 s; through the door one sees only the lawn (home) |
| 5 | ride, feet, laws | `bus5_ride_1`, `bus5_feet_1`, `bus5_laws_1`: blind 0.25 to 0.5 s; 36 to 39 a second; the hill veiled (Inside, body mends) |
| 5 | change of size, a wild one | `bus5_grow_1`, `bus5_meet_1`: staged badly, new scenes `grow` and `meet` are ready |
| 6, 02:35Z 25 Dec (quality 3) | sizes beside the dog | `bus6_grow_1`: kitten, horse, house, hill and back, 30 s in one piece; 36.8 a second, 95 % 68 ms, worst 516; blind 0.25 s |
| 6 | a real meeting | `bus6_meet_1/2`: ride up, she wakes, 4 clashes in 19 s, on the lap, 3 hearts, she comes along, a ride on both; 43.7 a second; blind 1.0 s |
| 6 | fight | `bus6_fight_1/2`: a house won in 6 beats in 20 s, then the little one on her palm |
| 6 | home at dusk (hour 18.9) | `bus6_home_2`: up to the door, into the lit room, out again; 44.4 a second, `bus6_home_1` = 18.2: pale, and she slides past the door |
| next | a lower quality, `Wild:Costs`, noon light live, shelves, wishes of the lanes | |
- 2026-12-25T00:50:24Z doing: engine: Studio bus 5 from 19:56 (night, beside, fight, wild one, home, ride, feet, laws) | next: weights of the client's Lua, yard check
