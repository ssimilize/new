# Eggs

Every flight brings one egg home from a nest the player chose, with its odds written on the shell and improved by the way down.
The whole loop, message by message: `design/CORE_LOOP.md`. Schemas: `src/shared/Contract.luau`.

## What the player sees

A ladder of nests at the top of the climb, shadows of the lines that are still missing in each, clouds over the ones with weather. On the
dive the odds on the shell change with every glow ring. On the pad three taps, light in the cracks, and a wet newborn or a twin.
At home: the book with nine pages of four lines, Big Mama's promise on the nest, a sky forecast.

## Rules

| Rule | Numbers |
|---|---|
| One egg a flight | from the nest of a world 1 to 9 that was passed: `nest <= min(place reached, 9)` |
| Default nest | the highest passed nest with a missing line; none missing: the highest |
| Size by the place reached | 1 small: places 1 and 2; 2 middle: 3 and 4; 3 big: 5 and 6; 4 giant: 7 and above. A launch may set it |
| Odds in percent, common / uncommon / rare / legendary | small 72 / 24 / 3.9 / 0.1; middle 64 / 29 / 6.7 / 0.3; big 56 / 33 / 10.4 / 0.6; giant 48 / 36 / 15 / 1 |
| Glow ring | rare and legendary x (1 + 0.1 for each ring), 1.8 at most; common pays for it |
| Line | each nest has one line of each rarity: the rarity is the line |
| Promise | after 99 counting eggs without a legendary the next counting egg is one. Any legendary sets it to 0. Counting: the flight passed the third ring's time (`Result.counts`) |
| Charge | 1.5 s in the cell: the line hatches in that coat |
| Coats | `Coats.EACH` = 1% each to the pot of all stars |
| Shows | new line 6 s, twin 2 s, tapping skips; three taps or a Bullseye |

**Weather comes from the server's clock alone**, so it is the same on every server and nobody hops for it. Every 5 minutes three of the nine
worlds have weather; within 15 minutes each world has it once: `order = shuffle(1..9, Rng.seed("weather", floor(now / 900)))`, slot `floor(now / 300) % 3` takes three of them.
The coat: one of the first nine by `Rng.seed("coat", slot number, place)`; in the last 10 minutes of each UTC day it is `prism` everywhere it storms.
There is no weather before place 3 is open. Where Storm Season holds there is always a cell. For 5 s after a change the old weather is still accepted.
**The first storm waits for you**: from the 40th egg on, as long as the player has no coat at all, every dive has a cell (`thunder`) once place 3 is open, whatever the clock says. Storm Season uses the same coat.
The forecast shows this slot and the next three; it stands on the ranch from z 2.5 on.

## API (server)

```lua
type Shell = { line: string, rarity: number, new: boolean, twins: number, family: number, up: boolean,
	coat: string | false, newCoat: boolean, size: number, nest: number }
type Order = { nest: number, size: number, glow: number, coat: string | false, counts: boolean, line: string? }

Eggs:DefaultNest(player, place: number): number
Eggs:MayPick(player, nest: number, place: number): boolean
Eggs:Size(place: number): number
Eggs:Weather(player, place: number, seen: string?, storm: boolean?): string? -- coat id; `seen` = what the client saw, for the
                                                             -- 5 s of grace; `storm` = the climb ended under Storm Season
Eggs:Draw(player, order: Order): Shell                       -- draws, moves her in through Pets:Welcome, keeps the shell
Eggs:Shell(player): Shell | false                            -- drawn and not opened yet
Eggs:Hatched(player): number                                 -- eggs ever
Eggs:CoatShare(player): number                               -- 0.07 = seven coats
Eggs:RegisterOdds(name, fn: (player, order) -> number)       -- factor for rare and legendary, multiplied, for later events

local shell = ctx:GetSystem("Eggs"):Draw(player, { nest = 2, size = 1, glow = 6, coat = false, counts = true })
```

The draw uses `ctx.Rng` on the server when the flight lands. No seed the client knows takes part. `order.line` (opening) skips the draw.
`Draw` never yields: it runs inside the landing.

## Files

| File | Pure | Holds |
|---|---|---|
| `src/shared/Config.luau` | yes | odds, sizes, glow, promise, slot lengths. **Extension point: a coat is a row in `content/Coats`** |
| `src/shared/Rules.luau` | yes | `size(place)`, `odds(size, glow, factor?)`, `rarity(odds, roll)`, `line(nest, rarity)`, `defaultNest(place, has)`, `promise(misses)`, `book(pets)` |
| `src/shared/Weather.luau` | yes | `at(place, now) -> coat?`, `sky(now) -> { [place] = coat }`, `over(place, now, { open, hatched, coats, storm? })` for one player, `forecast(now, slots)`, `changesAt(now)` |
| `src/shared/Text.luau` | yes | Spanish, Portuguese |
| `src/server/init.luau` | no | draw, promise, shell |
| `src/client/init.luau` | no | hatch show, nests on the ladder, weather in the sky |
| `src/client/World/Egg.luau`, `World/Forecast.luau` | no | the egg in every state; the board on the ranch |
| `src/client/Screens/Book.luau` | no | nine pages |

## For the client builder

- **Touch.** The egg lies on the pad: tap anywhere three times (once more to skip the show). After a Bullseye it opens by itself. If the player jumps or feeds
  first, the egg opens by itself on the way. The ladder of nests belongs to the flight's screen; this system gives it the pictures: `Eggs:Card(place)`.
- **The hatch is only a show.** The pet lives in the save since the landing. Tell `Pets:HidePet(line)` until `Hatched`, or the newborn stands there before the egg is open.
  `profile.Eggs.shell` after a join means: an egg wobbles in the nest at home, same show. Send `Open` when the show has begun.
- **Odds** are computed on the client with `Rules.odds` at each glow ring; `Weather.over(place, ctx:Now(), who)` with the own save gives the clouds and the cell before the server answers.
- **Client API**: `Card(place)`, `OddsLabel(size, glow)`, `ShowEgg(shell, cframe)`.
- **Cues** `Wobbling`, `Cracked`, `Hatched`, `HatchOver`, `WeatherChanged`: darken the ranch and light the cracks, colour by rarity, a sneeze at the end.
- **Needed from the kit**: a page with four round pictures and shadows, four odds that count up and down, a card with a line's name and rarity. From the stage: spotlight on a
  thing, burst, slow camera. From the bodies: newborn, wet, sneeze, fall over, meet her sister; a line as a shadow. From the world: a cloud cell for each of the ten coats.
- Screens: `Book`.

## Tests to write

Rules: odds add up to 100 for every size and 0 to 8 rings; 8 rings on giant: legendary 1.8, rare 27; default nest; size at every floor; weather: each world once in 15 minutes, three at a time, prism in the last ten minutes, same answer for the same second.
Server:
- 100,000 draws of each size lie within 5% of the odds (legendaries 15%)
- 99 misses, then a legendary; a legendary before sets it back; eggs that do not count move nothing and are never the promised one
- a line that is here is a twin, family steps reported; a coat on a twin goes to her sister; a coat she has already changes nothing
- an egg is drawn once for each flight: `Open` ten times, rejoin before `Open` and after it, crash between: same shell or none, never a second pet
- a client that says "legendary", another nest, other weather, more glow rings than it caught: the server's own values
- weather before place 3: none; 4 s after the change: old one accepted, 6 s after: not
Client: hatch by three taps, by Bullseye, skipped, after a rejoin; the pet is hidden until she is out; book with 0, 1 and 36 lines; 568 x 320; three languages.
