# Lane engine: running note

Page: `design/wild/lanes/engine.md`. Numbers: `design/engine-facts.md` ("The open world: sizes, streams, bodies").

- **The open world is the game** (`Release.Set = "wild"`), boots clean but for two pictures that do not load; the old game still boots with `choose("sky")`.
- **The camera has a guard** (`core/client/Stage/Guard.luau`, page `design/wild/CAMERA.md`): say `subject` (and `through`) in `Stage.Camera:Take`. `labs/play` reports blind seconds, `python tools/blind.py film.mp4` counts them in any film.
- **One purse for all loaders**: `Cover.Work(seconds, closed)` instead of a clock of your own.
- `Touch.Keep("E", busy)`: a key that somebody else answers does not also touch the nearest thing.
- Scenes of `labs/play` begin behind the film of minute one (`film = true` keeps it) at ten in the morning.
- Tools: `scripts/crowd` = 20 players without Studio; `scripts/heap` = who holds the Lua memory; `labs/play` = 1 to 8 clients in Studio.
- 20 players: 0.5 KB/s each and 20 ms of server work a second. Fine.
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
| 3 | feet, toys, ride, fight, home, then hill, walk, folk, bricks, hero, gong | waits |
