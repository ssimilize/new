# Lane engine: running note

Page: `design/wild/lanes/engine.md`. Numbers: `design/engine-facts.md` ("The open world: sizes, streams, bodies").

- **The open world is the game** (`Release.Set = "wild"`, 2097ebdb). It booted in Studio on 24 Dec 16:52Z: 22 systems ready, 5 to 7 seconds from join to moving. The old game still boots with `choose("sky")` (`core/tests/WildBoot.spec`).
- Done: `ctx.Net:Stream`, the meters (`kernel.Traffic`, `Steps:Costs`), streaming place without flat ground, characters that come when the land carries them, heroes and pets of any size, limits of bodies and memory by quality.
- Tools: `lune run scripts/crowd` = 20 players without Studio, network and server time by system. `lune run scripts/heap` = who holds the Lua memory. `labs/play` = 1 to 8 clients in Studio with one line.
- 20 players: 0.5 KB/s each and 20 ms of server work a second. Fine.
- **Open:** Lua memory (over 800 MB in Studio, budget 340); the rule of the crowd (`labs/play/scenes/gong.luau` measures it first); specs of the core with the new set.

## The Studio bus (BUILD.md 7)

Wishes to session `b2c8e4d6`. The place is built from HEAD: commit what you want to see.

| Drive | Rider | What | Result |
|---|---|---|---|
| 0, 16:52Z | engine | first boot, a minute of roaming | clean but for one half-written file; numbers in engine-facts |
| 1, about 17:50Z | body | the body that vanished between hill and kitten; 60 s of riding through all four sizes | |
| 1 | start | minute one | |
| 1 | land | the drawn ground by day | |
| 1 | hills | the waking | |
| 1 | tools | the bricks (chain) | |
| 1 | home | the first room | |
| 1 | engine | the gong at the weakest quality | |
