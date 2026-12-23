# Flight

The player steers one thumb through rings and stars on the way up and brings an egg home on the way down.
The whole loop, course, judge, tricks and payment in detail: `design/CORE_LOOP.md` sections 1, 4, 5, 6. Schemas: `src/shared/Contract.luau`.

## What the player sees

Wind, a window of sky 28 x 16 studs, a body that follows the thumb. Rings play a scale and hang themselves on the trail; ten in a row turn the
sky gold. Crew pets leap off the back when their button is tapped. At the top the rings fire one by one; nests stand on a ladder;
the dive carries the egg through glow rings to the pad. Then a small card: caught out of what was there.

## Rules

| Rule | Numbers |
|---|---|
| Climb | `Laws.climbSeconds(top)`, 12 to 25.5 s; 4 star places and 1.1 rings a second |
| Body | 60 studs a second at most, in a window x -14..14, y -8..8 |
| Reach | star 3 studs (6 in Fever), ring 4, glow ring 4 |
| Chain | 10 rings: Fever 5 s, chain anew; a miss or a hit halves it; a Full Beat starts it at 5 |
| Tricks | `content/Tricks`; strength = form at launch; cooldown 10, 9, 8, 7 s; duet within 2 s: half as much again for both |
| Top | `base x Laws.ringPush(rings)`; fires for 2 s |
| Nest | 4 s, then the default |
| Dive | `Laws.diveSeconds`, 8 to 16 s, 8 glow rings, a weather cell of 1.5 s when the nest has weather (the judge is content with 1.2 s of samples) |
| Landing | tap within 0.12 s of the closing ring: Bullseye, +10% stars, egg cracks at once |
| Clock | course time may run 1.0 s ahead of the server's; 30 s of silence or 180 s in all: settled |

## API (server)

```lua
type Options = {
	by: string,                       -- "jump", "mama", "opening", "great", "weekly"
	base: number,                     -- metres before rings
	id: number?, seed: number?,       -- from Spend; left out = dealt here
	jumpers: { string }?,             -- lines, for wishes; nobody by default
	crew: { { line: string, trick: string?, strength: number? } }?, -- trick and strength from the pet when left out
	shine: { string }?,               -- whose shine counts; default jumpers and crew
	chain: number?, full: boolean?,   -- 0; true after a Full Beat
	factor: number?,                  -- 1; multiplies stars, beside the providers
	opens: boolean?,                  -- true: this height opens worlds and counts as record
	egg: { size: number?, line: string?, counts: boolean? } | false | nil, -- counts = for the promise
	pay: number?,                     -- a fixed sum instead of the caught stars
	seconds: { climb: number?, top: number?, dive: number? }?,
	rule: string?,                    -- a sky rule for the whole climb
	script: string?,                  -- a course made by hand, a row of Scripts.luau
}
type Plan = { id: number, seed: number, by: string, base: number, top: number, climb: number, chain: number,
	crew: { { line: string, trick: string, strength: number } }, multiplier: number, opens: boolean,
	rule: string?, script: string? }
type Result = { id: number, by: string, left: boolean, metres: number, place: number, record: boolean,
	stars: number, plain: number, caught: number, of: number, rings: number, ringsOf: number, run: number,
	fevers: number, duets: { string }, full: boolean, jumpers: { string }, crew: { string }, nest: number, size: number,
	glow: number, coat: string | false, bullseye: boolean, counts: boolean, rules: { [string]: number },
	egg: any }                        -- duets = lines that took part; rules = share of stars caught under each sky rule; egg = Shell

Flight:Next(player): { id: number, seed: number }          -- what session.Flight.next shows
Flight:Spend(player): { id: number, seed: number }         -- takes it and deals the next one
Flight:Start(player, options: Options): (Plan?, string?)   -- the climb begins now
Flight:Running(player): string?                            -- its `by`, or nil
Flight:Settle(player)                                      -- ends it as if the player had left
Flight:Last(player): number                                -- stars of the last flight before factors: the price of a wish
Flight:RegisterStarFactor(name, fn: (player, by: string) -> number) -- multiplied: morning wind
Flight:RegisterStarShare(name, fn: (player, by: string) -> number)  -- added to shine and coats in one pot

local plan = ctx:GetSystem("Flight"):Start(player, { by = "great", base = 900, factor = 2, opens = false })
```

## Files

| File | Pure | Holds |
|---|---|---|
| `src/shared/Config.luau` | yes | every number above, hazard sizes and shoves, `REPORT = 0.4`, `SAMPLE = 0.2`, `SLACK = 1.5`, `EARLY = 1.0` |
| `src/shared/Phrases.luau` | yes | the 48 phrases by rule: ring shape, star shape, hazards, difficulty. **Extension point: a row is a new phrase** |
| `src/shared/Scripts.luau` | yes | courses made by hand (the opening) |
| `src/shared/Rules.luau` | yes | `plan(options, ...)`, `climbAt`, rounding, payment |
| `src/shared/Course.luau` | yes | `climb(plan) -> Course`, `dive(plan, metres, coat) -> Course` |
| `src/shared/Tally.luau` | yes | `new(plan, course)`, `pass(tally, item, caught)`, `hit`, `trick(tally, slot, t)`, `finish`: chain, Fever, tricks, sums. **Used by both sides** |
| `src/shared/Judge.luau` | yes | `new(plan, course)`, `feed(judge, packet, latest) -> at`: could the body have been there; then `Tally` |
| `src/shared/Text.luau` | yes | Spanish, Portuguese |
| `src/server/init.luau` | no | start, reports, top, pick, land, settle, flyers |
| `src/client/init.luau` | no | begin, steer, send, end |
| `src/client/Steer.luau`, `Sender.luau` | no | thumb, mouse, stick to body; packets and repeats |
| `src/client/World/Flyer.luau`, `World/Items.luau`, `World/Others.luau` | no | body and trail; pooled stars, rings, hazards; other players' flights |

## For the client builder

- **Touch.** A thumb anywhere drags the body relative to where it touched down; the crew's up to three buttons stand
  at the right edge, reachable by the same hand's fingers; nests on a ladder at the right; a tap anywhere for the landing.
  Mouse, WASD, 1 2 3; left stick, X Y B, A.
- **`Flight:Begin(launch, base, grades)`** is called by the seesaw's client at the landing, before any answer. Course time is 0 there; no item hangs before
  1.0 s. When the server's plan has another `base`, build again and jump to the same course time.
- **Catch at the item's own moment**: take the body's place between the two frames around `t`. Doing it at the next frame makes the
  server refuse catches on slow phones.
- **Sender**: sample every 0.2 s on course time, call every 0.4 s with everything since the last `at`; at most 100 samples a call; calls never block a frame.
  `Top`, `Pick`, `Land` repeat until answered. `{ wait }`: again after that many seconds. `{ gone }` or `Settled`: go home, show the Result.
- **Never wait**: fire the rings, show the nests and dive from the own numbers; correct the height while it counts.
- Tell `Worlds` where the camera is with every frame (`Worlds:Show(z)`); its cue `Entered` changes music and light.
- The player's character stays at the pad, hidden for others while `flyers` holds the player; the flyer is a body of this system.
- **Cues** as in the contract: `Ring { chain }` is the note's step in the scale, `Fever`, `RingFired`, `Touchdown` for stage and sound.
- **Needed from the kit**: a round button that empties and fills like a glass, a ladder of pictures with a 4 second edge, a result card, a counter. From the stage:
  a camera on a rail that spirals round landmarks, speed lines, gold sky, freeze. From the bodies: ride on the back, leap off, come back, the player with scarf and egg. Pools
  with a maximum: 40 stars, 12 rings, 8 hazards, 8 glow rings.
- Screens: `Result`. Everything else is drawn over the sky and goes with the flight.

## Tests to write

Course: the same plan gives the same items twice; items sorted, inside the window, none before 1.0 s; counts by the numbers above for 200 seeds and every place; two
rings in a row always reachable; value and hazard fit the place; 8 glow rings; **a file of hashes for 50 plans**, checked in lune and once in Studio on a phone.
Tally: Fever at 10 and at 5 with a Full Beat, chain and `run` halved, Fever in Fever; each of the 12 tricks at strength 1 and 4, all duets, Copycat after each trick and alone, Bloom in Fever is four times; each sky rule.
Judge: **1,000 honest flights with 250 ms of lag, 10% lost calls, 60, 30 and 20 frames: at least 995 paid in full**; 20 forgeries, none above a perfect flight:
all items without a way, with one sample, with a way in jumps, way frozen, same item twice, items of the future, items already judged, hits left out, tricks without crew, without cooldown, glow rings in the climb, a cell without staying in it, `Top` at once, `Land` at once, `Land` twice, old id, foreign id, tap of 0 always, nest above the height, wrong weather.
Server: payment and egg in one step, an error in the draw never pays twice; page bonus, pot and factors; leaving in climb, at the top, in the dive: paid, egg there, shell in the save; shutdown the same; silence for 30 s sends `Settled`; second flight refused;
own height opens a place with the last ring; `opens = false` opens nothing; `pay`, `egg = false`, `script`.
Client: a scripted thumb flies a whole climb with a slow server and ends with the server's sum; no thumb at all lands; trick buttons, nest by default and by tap; pools return to 0 after ten flights; reduced motion; 568 x 320.
