# Ranch

The player comes home to a field of giants who have gathered stars, made wishes and grown into the skyline.
The whole loop, message by message: `design/CORE_LOOP.md`. Schemas: `src/shared/Contract.luau`.

## What the player sees

An own plot with pad, pond, seesaw and nest. A pile of stars that grew while the player was away: run into it and it bursts into the jar. Big Mama asleep on her hill, awake once a
day. Pets with thought bubbles. Keepsakes of finished worlds. The neighbours' giants along the horizon.

## Rules

| Rule | Numbers |
|---|---|
| Plots | 8 (`Sky.PLOTS`; the server holds 8 players), the lowest free one at the join, given back at the leave |
| Grazing | each second `0.0014 x sqrt(points) x Worlds:StarValue(highest open place) x (1 + team shine + coats)`. Points: form (1 to 4) of each jumper + 1 for each line that lives here |
| Eight hours | online and away count the same into `grazed`; at 28,800 s the pile stops. Only a landed flight sets `grazed` to 0, never the collecting |
| Settling | the pile is counted up to now before anything in the formula changes, before a collect, a save, a leave |
| Big Mama | one jump for each UTC day. Ruler height: `Laws.metres(Laws.z(best) + 1)`, so a world above the best. Egg: size of the best place + 1, 4 at most. Opens nothing, is no record. The day is spent when her flight starts, not at the button |
| Morning wind | the first six landed flights of a UTC day pay double (factor 2), hers too |
| Wishes | from 8 eggs on; three open at a time, six paid for each UTC day; a new one comes with the next landing while open + paid < 6. Open ones stay over night |
| A wish pays | `Flight:Last` stars and one heart |
| Hearts | the gifts at 3, 8, 15, 30 belong to pets |

### The twelve wishes (rows in `Config.Wishes`; extension point)

| Kind | Granted by |
|---|---|
| `fly` | she flew along |
| `home` | she was on board and the egg came from her world's nest |
| `beat` | Full Beat, she jumped |
| `chain` | `run` of 15, she was on board |
| `fevers` | two Fevers in one climb, she was on board |
| `glow` | seven glow rings, she was on board |
| `bullseye` | Bullseye, she was on board |
| `duet` | her trick was part of a duet |
| `pat` | 8 strokes within a minute |
| `first` | she was the first jumper |
| `storm` | a charged egg, she was on board |
| `alone` | nobody flew along, she jumped, at least 90% of the best height |

A wish is only made when it can come true: her world is open, two seats for a duet, place 3 for a storm, a second pet for `fly`. No pet has two wishes.
A flight that the server settled itself grants wishes too; `Result` holds all that is needed.

## API (server)

```lua
Ranch:PlotOf(player): number?                       -- 1 to 8
Ranch:PlayerOn(plot: number): any?
Ranch:Pile(player): number                          -- stars on it now
Ranch:MamaAwake(player): boolean
Ranch:SpendMama(player)                             -- the opening flight was today's jump
Ranch:WindLeft(player): number
Ranch:RegisterVisitorView(name, fn: (player) -> { [string]: any }?) -- more for others to see: constellations, stickers

local plot = ctx:GetSystem("Ranch"):PlotOf(player)
```

`Ranch.Mama` calls `Seesaw:Launch` with `by "mama"`, body `bigmama` (fall 1.4 s), the player's crew, `flight = { opens = false, shine = whole team, egg = { size } }`, and returns the launch.

## What others see

`global.Ranch.plots.p<n> = { user, name, best, pages, pile, pets = { [line] = { kg, coat, rank, twins, gift, name, job } } }`. `kg` in two digits, `pile` 0 to 8 (hours, never the sum), `job` 0 home, 1 to 6 the place
in the jump, 7 to 9 the seat. A pet that is still in an unopened shell (`Eggs:Shell`) is left out. Only what changed is marked dirty, a plot at most once in 3 s. The jar, wishes and promise of others are not shown.

## Files

| File | Pure | Holds |
|---|---|---|
| `src/shared/Config.luau` | yes | numbers, wishes, keepsakes. **Extension points: a wish, a keepsake is a row** |
| `src/shared/Rules.luau` | yes | `rate(points, value, share)`, `points(team, lines)`, `graze(pile, grazed, seconds, rate)`, `mamaHeight(best)`, `granted(wish, result)`, `possible(kind, line, state)`, `view(...)` |
| `src/shared/Text.luau` | yes | Spanish, Portuguese |
| `src/server/init.luau` | no | plots, pile, day, wishes, public view |
| `src/client/init.luau` | no | which plots are built, the own pile, bubbles |
| `src/client/World/Plot.luau`, `World/Mama.luau`, `World/Pile.luau`, `World/Neighbours.luau`, `World/Keepsakes.luau` | no | one thing each |

## For the client builder

- **Touch.** Walk with the thumb stick; running into the pile collects it, no button. Tap Big Mama for her jump when her eye is open. Stroke a pet with the thumb for a pat. Tap a bubble: the wish in one
  sentence. Tap a keepsake: it does its thing, for this player only.
- **At once**: the pile bursts in the frame of the touch with the amount `Rules.graze` gives; the answer corrects it. Mama stirs at the tap and `Seesaw:Launch(launch)` shows her jump with the same code as a normal one.
- Own pets: tell `Pets:SetHome(cframe, size)`; their bodies are pets' business. Others: at most 12 light copies in view, the nearest first; own and others together at most 20 in full detail.
- No text mentions how long the player was away. The pile shows it.
- **Cues** `PileBurst`, `WishShown`, `WishGranted`, `MamaStirred`, `CameHome`: stars fly into the jar in an arc, one drum for a wish.
- **Needed from the world building**: a plot that is built in steps, an own and a far version; a pile with 9 sizes that bursts; a hill. From the bodies: Big Mama (sleep, eye open, yawn, jump), light copies, graze, trot behind, lie along the horizon, a thought bubble over a head.
  From the kit: a small bubble that points at a pet. From the stage: home camera behind the player.
- Screens: none.

## Tests to write

Rules: a night of 8 h is worth 7 to 12 of the simulation's flights up to the Moon and 20 to 40 in Deep Sky (that is what the design's own formulas give; its text says 13 to 18); every wish with a Result that grants it and one that misses by a hair.
Server:
- 4 h online and 4 h away give the same pile as 8 h away; hour 9 gives nothing; a landing starts the clock again; collecting does not
- feeding, a new team and a new world count from their own moment on, not backwards
- collect twice: the second gives 0; collect with an empty pile is no error
- Mama: once a day, awake again at 00:00 UTC, also when online then; button pressed but no launch: still awake; opens no place, no record; egg one size up, never above giant
- wind: six landed flights, the seventh pays single; a flight left in the air uses one up; midnight in the middle of a flight
- wishes: none before 8 eggs, never two for one pet, never an impossible one; six paid, then none until tomorrow; paid once; hearts reach the gift step
- pats: 20 calls in a second are cut by the rate, 8 honest ones grant it; a pat for a pet that is not here does nothing
- 8 players get 8 plots, a 9th none and still plays; a plot is free again after a leave
- another client's state holds no jar, no wishes, no exact kilograms, no pet in a shell
- a device clock set forward changes nothing
Client: run into the pile with a slow server; Mama's launch; bubbles for all twelve kinds; plots of others come and go ten times without a leak; 568 x 320; three languages.
