# Worlds

The player climbs through a stack of worlds in nine art styles, and above the Moon through zones that each bend one rule.
The whole loop, message by message: `design/CORE_LOOP.md`. Schemas: `src/shared/Contract.luau`.

## What the player sees

Nine worlds stacked over the ranch, each with its own art, light, drum, landmark and hazard, changing within one second when the flyer
crosses a floor. Above them the Deep Sky: known worlds in new colours under a sky rule. A new world unrolls a banner, for good.

## Rules

| Rule | Numbers |
|---|---|
| Place | 1 to 9 worlds, 10 and above zones: `Laws.place`, `Laws.floor`, `Laws.zone` |
| Open for good | when the height reached (`Flight.Top`, rings included) is at or above the floor; every place below opens with it. Big Mama, guests' plaza flights and the opening open nothing |
| Record | the best height of flights that open |
| Page | the four lines of a world live here: `Flight` stars hanging in it and grazing on it are worth 10% more. Worlds only, zones have no page. Counts from the next flight |
| Star of a player | `Laws.starValue(place)`, x 1.1 with the page |
| Sky rule | `SkyRules.ofZone(Laws.zone(place))`; none in a world |
| Art | `Laws.art(place)`; a zone draws it in colours turned by zone number |
| Medals | share of the star places under a rule that were caught on one flight, 40 star places at least: 50% bronze, 70% silver, 85% gold. The best one stays |
| Warp | `Laws.climbAt`: above eight worlds the first 3 s pass everything below the top four |
| Studs | `Laws.studs(z)`: 800 for the first world, 600 for each other |
| On screen | two worlds built, the others as silhouettes |

## API (server)

```lua
type Reached = { opened: { number }, record: boolean, before: number }

Worlds:Highest(player): number                          -- highest open place, 1 for everybody
Worlds:Best(player): number                             -- metres
Worlds:Reach(player, metres: number): Reached           -- only flight calls it, once a flight
Worlds:StarValue(player, place: number): number
Worlds:HasPage(player, place: number): boolean
Worlds:Pages(player): { number }
Worlds:Rule(place: number): string?                     -- sky rule id

local reached = ctx:GetSystem("Worlds"):Reach(player, 104.2)
```

`Reach` publishes `Record` first, then `Opened` once for each place from low to high. The page is checked on `Pets.Arrived`; medals on `Flight.Landed`
(`Result.rules`). Worlds may hear flight's topic without depending on it: a topic nobody publishes never fires.

## Files

| File | Pure | Holds |
|---|---|---|
| `src/shared/Config.luau` | yes | page bonus, medal steps |
| `src/shared/Rules.luau` | yes | `opened(before, metres)`, `pageDone(place, owned)`, `medal(caught, of)`, `missing({ metres, rings, ringsOf, beat, kg }) -> { place, metres, by, count }`: the cheapest thing that would have crossed the next floor (`rings`, `beat` in percent, `weight` in kg) |
| `src/shared/Text.luau` | yes | Spanish, Portuguese |
| `src/server/init.luau` | no | save, `Reach`, pages, medals |
| `src/client/init.luau` | no | what of the sky is built now, banner |
| `src/client/World/<WorldId>.luau` | no | one file for each world: landmark, floor, clutter, colours for zones. **Extension point: a row in `content/Worlds` and its file** |
| `src/client/World/Hazards.luau` | no | the look of the nine hazards and the pillars; what they do is flight's |
| `src/client/Screens/Medals.luau` | no | eight rules, their medals |

## For the client builder

- **Touch.** Nothing to touch in the sky. On the result card: how many metres were missing to the next floor and one thing that would have done it (`Rules.missing`).
- **Client API**: `Show(z, options)` every frame of a flight (cheap: it moves what is there), `Hide()` at the landing, `Preload(place)`, `SetZoneLook(place)`,
  `Hazard(kind) -> template`. Flight never builds sky, this system never moves the flyer.
- Build the next world while the current one is crossed, a few pieces a frame, never in one step; keep two; take down behind. The first flight shows silhouettes except its start and the Moon.
- **Cues** `Entered { place, art, rule }`: music, light and interface skin change on it within a second (`content/Worlds` has drum, sky, skin). `Opened`: banner and fanfare, at the top of the climb, over the running flight.
- **Needed from the world building**: a chunk that can be built over several frames, taken down and counted; silhouettes; recolouring a chunk; the landmark on a spiral way. From the stage: sky, haze, sun and
  night blended between two worlds; a music change on the beat. From the kit: a banner, a skin that recolours panels.
- Screens: `Medals`.

## Tests to write

Rules: every floor from below, on it, above it; a jump over three floors opens three; medal steps and too few stars.
Server:
- the height that falls short by a centimetre opens nothing; the last ring opens
- `Reach` with a lower height changes nothing; `Opened` comes once in a life, also after a rejoin
- a page is done with the fourth line, not with twins; it pays 1.1 from the next flight on; `PageDone` once
- medals only rise; a flight with 39 star places gives none; two rules in one flight give two
- a height above `LAST_PLACE`, NaN or a negative one leaves the save whole
- a client has no action here at all; `Flight.Top` with a forged height opens what the server computed
- a save whose `open` is above what `best` says after a floor was tuned keeps it
Client: `Show` from 0 to the Moon and back ten times: instances return to the start, never more than two worlds; every world and all eight rules drawn once; reduced motion; banner in three languages.
