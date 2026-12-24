# Lane `engine`: the ground under all lanes

**What it must be:** twenty players, 600 animals, nine lands, one place, and a three-year-old phone that does not get warm.

**Yours:** `core/**`, `packages/**`, `scripts/**`, `boot/**`, `content/Release.luau`, `budgets.json`, `default.project.json`, labs that measure. In the lead's name you answer other lanes when they need something from the core; ask the lead before you change what a lane already uses.

**First, today:**
1. `Release.Set = "wild"` boots clean: server, client, tests, no system of the old set, no errors, in the harness and in Studio; the old set still passes its tests with `choose("sky")`.
2. The place: streaming on (radii per device), 20 players, the flat `Ground` and the sky stack out, light from the land.
3. `ctx.Net:Stream(player, event, buffer)` over an unreliable remote with order numbers, for herds and riders.
4. A hero at any height from 0.25 to 1, a critter at any height from 2 to 150, both without a second mesh in memory.
5. Bodies: when does a phone load which (light, full), how many families can be near, what is dropped when; numbers in `design/engine-facts.md`.
**Then:** `lune run scripts/play` for a server with 20 simulated players; one command that starts Studio with N clients and films a scene for other lanes (`labs/film`), so that nobody else needs the window for long · frame, memory, network by system, printed by one command · join in under 10 seconds to moving · `yard check` green for the new set, the obstacle labs where the engine says no.

**It is good when** the numbers in `CONTRACTS.md` (budget of each system) are measured, not hoped; when lanes stop thinking about you.
**Traps:** the Studio window is one for all: lease it, `yard ram --wait`, stop only what you started, never save over somebody's place. No uploads.
