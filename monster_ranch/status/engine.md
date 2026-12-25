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
- **Checked 24 Dec evening:** Critters 16, CrittersOwn 12, CrittersMine 2, CrittersInside 1, KitNear 1, Cover 9, Guard 8, StageCamera 17, things 3, Purse 3, QABridge 7, Blind and film_frames 3: green. Kit 15 of 16 (chords/twin: lathe colour). To run again: WildBoot, Boot, KitLife, Skins (were red only for recipes made twice, mended by hills), `yard check`.
- **A phone's 64 MB of models**: Toon counts as home and loaded without a limit; now four fifths at most ahead of time (`core/client/World/Kit`, AHEAD). **The server's 150 MB** (`core/server/Kit`): 64 baked unasked, above 120 it lets go what no client has any more, above 150 it names the lands.
- **What is near comes first** (server and phone; plain things nearer than 40 studs stay hidden), the cover waits for them; films stay on quality 3 (`args.quality`).
- **`Critters.Mine(line, stuff, form)`** = her own four bodies before all others, **`Critters.Foe(...)`** = those of the wild one she may meet next, right after. **`Critters/Inside`**: whoever has the camera inside her body fades to 0.85 (from within, an outline is a black sky).
- **`labs/play` scenes that act in a player's name** (`stage.call("call", ...)`) now reach her phone; before, `busy` stayed "film" and home, hammer and thumb did nothing.
- **Specs of the old game** (tower of worlds) lie in `core/tests/sky`: by name or `--all`. KitWorlds and three cases of KitSoon are red there.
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
| 5 | fight, home, ride, feet, laws, minute one | running |
