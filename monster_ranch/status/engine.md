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
- **Not run yet:** StageCamera, WildBoot, Boot, KitSoon (ran out of time on battery), Critters, Skins 3 of 4 (tag:Kit exactly at its budget warns), Blind (minute one 1.25 s blind of 57, told start), `scripts/heap` with both indexes, `yard check`.
- **A phone's 64 MB of models**: Toon counts as home and loaded without a limit; now four fifths at most ahead of time (`core/client/World/Kit`, AHEAD). KitSoon red in one case of the old game (rides plain for a moment).
- **In the tree, linted, NOT run, not committed (22:00Z, battery):** near things first (`core/server/Kit`, `core/client/World/Kit`, `packages/Craft/Bake`, `systems/things`: `Get { near }`, plain ones nearer than 40 studs are hidden); cover waits for `Camera:Stands()` and `Kit:Plain(60) == 0` (`boot/client/Main.client`, also holds arrival 4 and the open lands); the last picture stays while the player is under the land (`Stage/Camera`); a PC never falls to quality 1 by itself (`Prefs.Least`, `Stage/Quality`); films of `labs/play` stay on quality 3 (`args.quality`). To run: Kit, KitLife, Skins, things, StageCamera, WildBoot, Boot.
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
| 3 | minute one, fight, home, ride, feet, toys, road, giant, hill, walk, folk, bricks, hero, stuffs, gong; the last quarter hour to land with `still 1 900` | waits for the charger |
- 2026-12-24T21:45:11Z doing: engine: loaders' purse by the second, recipe index, phone limit for Toon's models, old bodies out of the place: committed. Bus 3 has one fight and the wait before the ride | next: when the charger is in: the rest of bus 3 (minute one, fight, home first), heap and long specs, yard check | BLOCKED: PC on battery: Studio runs at 12 pictures a second
