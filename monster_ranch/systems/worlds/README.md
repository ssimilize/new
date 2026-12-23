# Worlds

The player climbs through a stack of worlds in nine art styles, and above the Moon through zones that each bend one rule.
The whole loop, message by message: `design/CORE_LOOP.md`. Schemas: `src/shared/Contract.luau`.

## What the player sees

Nine worlds stacked over the ranch, each with its own art, light, song, landmark and hazard, changing within one second when the flyer
crosses a floor. Above them the Deep Sky: known worlds in new colours under a sky rule. A new world unrolls a banner, for good:
the picture stands still for two beats, a beat before the floor, which is open by then (`EARLY` in `src/client/init.luau`; a pack with `Lid = true` breaks its own floor
and is held in it). Look at all of them with `python tools/shot.py worlds/gates --strip 4 --size 852x480`, at the names with `worlds/names --size 568x320`.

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
| `src/server/init.luau` | no | save, `Reach`, pages, medals; `today = { day, metres }`, the highest flight of this day (the flight shouts "Best of today!") |
| `src/client/init.luau` | no | what of the sky is built now, banner |
| dreams | | on some days a floor wears another world (`content/Dreams`, `design/DREAMS.md`): the banner says "Today: ...", the Tower screen what is worn today and tomorrow. `Laws.look(place, day, highest)` decides, server and client alike |
| `systems/world_<id>/` | | one pack for each world: recipes, landmark, floor, islands, moments. **Extension point: a row in `content/Worlds` and its pack** |
| `src/client/Screens/Tower.luau` | no | the whole tower as one picture, with the medals of the zones |

## The client

| File | Holds |
|---|---|
| `src/client/init.luau` | `Begin Climb Turn Fall Home Items Rule Here`; which floor breaks when; cues `Entered`, `Opened` |
| `src/client/Banner.luau` | the name of a world: big and letter by letter the first time, small afterwards |
| `src/client/Vista.luau` | eight small worlds in the sky behind the tower: the real ones hide behind the first ceiling. They rush up at the launch |
| `src/client/Screens/Tower.luau` | the whole tower as one tall picture: each floor a cut of its painted sky (`Stage.Card`) and in front its own tower (`World.Stack:Picture`), drawn when it comes near the window. Star value, nest (2/4), medals; unknown floors are dark, with their height. The flag is the own record, faces are the records of everybody who is here (`global.Worlds.best["u" .. id]`, gone when they leave), the highest wears the crown. The narrow tower at the left leads anywhere. Tap a floor: it shakes, sounds, and shows who lives there |
| `src/shared/Kit/plain.luau` | four recipes for each world without a pack; tower and floor go by themselves once its pack has `Kit/tower.luau`, island and thing stay for `Vista` |

- One gate = one frame: `Stack:Burst`, `Stage.World`, `UI.Skin`, `Entered`, `Band:Bang`, `Stage.Moment("floor")`, on the beat.
- A floor above `profile.Worlds.open` holds first: `Climb` returns 1 (two beats), the caller stops its course clock so long.
  It holds a beat before the floor, which is open by then: nobody looks at a wall for a second.
  `Begin(way, { opens = false })` never holds. `open` is read at the launch: the server raises it during the flight.
- Two gates closer than 0.9 s (the warp): only burst, light and skin.
- See it: `python tools/shot.py worlds/tower --strip 1 --size 568x320`, `worlds/tower_high`, `worlds/plain`, `world_toon/climb`.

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
Nothing stands before the lens: `tests/Sight.luau` flies through a world with the flight's own camera; each pack says it in its own `tests/sight.spec.luau`.
Its moments are heard: `tests/client_moments.spec.luau` (at least three sounds a world, none more than three times a second).
Client (`tests/client*.spec.luau` with `Flights.luau`, `core/tests/Stack.spec.luau`): gates on the beat, the hold once, home through the same floors, warp and rule, ten flights without a leak, the Tower screen in three languages. Missing: reduced motion.
