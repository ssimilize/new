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
| Climb | `Laws.climbSeconds(top)`, 12 to 26 s in whole bars; every floor breaks on a beat; 8 stars and 1.2 rings a second |
| Body | 60 studs a second at most, in a window x -14..14, y -8..8 |
| Reach | star 3 studs (6 in Fever), ring 4, glow ring 4 |
| Chain | 10 rings: Fever 5 s, chain anew; a miss or a hit halves it; a Full Beat starts it at 5 |
| Tricks | `content/Tricks`; strength = form at launch; cooldown 10, 9, 8, 7 s; duet within 2 s: half as much again for both |
| Top | `base x Laws.ringPush(rings)`; fires for 2 s |
| Nest | 4 s, then the default |
| Dive | `Laws.diveSeconds`, 8 to 16 s in whole bars, 8 glow rings, a weather cell of 1.5 s when the nest has weather (the judge is content with 1.2 s of samples) |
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
type Plan = { id: number, seed: number, by: string, base: number, top: number, climb: number, turn: number, dive: number?,
	chain: number, crew: { { line: string, trick: string, strength: number } }, multiplier: number, opens: boolean,
	rule: string?, script: string? }                -- turn = seconds at the top; dive only when it is fixed
type Result = { id: number, by: string, left: boolean, metres: number, place: number, record: boolean,
	stars: number, plain: number, caught: number, of: number, rings: number, ringsOf: number, run: number,
	fevers: number, duets: { string }, full: boolean, jumpers: { string }, crew: { string }, nest: number, size: number,
	glow: number, coat: string | false, bullseye: boolean, counts: boolean,
	rules: { [string]: { caught: number, of: number } },
	egg: any }                        -- duets = lines that took part; rules = star places under each sky rule; egg = Shell

Flight:Next(player): { id: number, seed: number }          -- what session.Flight.next shows
Flight:Spend(player): { id: number, seed: number }         -- takes it and deals the next one
Flight:Fly(player, options: Options): (Plan?, string?)   -- the climb begins now
Flight:Running(player): string?                            -- its `by`, or nil
Flight:Settle(player)                                      -- ends it as if the player had left
Flight:Clear(player): boolean                              -- free for a new one? Settles a flight whose Land never came
Flight:Last(player): number                                -- stars of the last flight before factors: the price of a wish
Flight:RegisterStarFactor(name, fn: (player, by: string) -> number) -- multiplied: morning wind
Flight:RegisterStarShare(name, fn: (player, by: string) -> number)  -- added to shine and coats in one pot

local plan = ctx:GetSystem("Flight"):Fly(player, { by = "great", base = 900, factor = 2, opens = false })
```

## Files

| File | Pure | Holds |
|---|---|---|
| `src/shared/Config.luau` | yes | every number above, hazard sizes and shoves, `REPORT = 0.4`, `SAMPLE = 0.2`, `SLACK = 1.5`, `EARLY = 1.0` |
| `src/shared/Phrases.luau` | yes | the 48 phrases, eight a level: a path, and one letter for each eighth of rings, stars, hazards. **Extension point: a row is a new phrase** |
| `src/shared/Scripts.luau` | yes | courses made by hand: `List[name](plan) -> course`, `climb(plan)`. **Extension point; the opening's row is still to write** |
| `src/shared/Rules.luau` | yes | `plan(source) -> Plan`, `round`, `ruleAt(plan, place)`, `endless(plan)`, `metres(plan, rings)`, `brokenOff(plan, t)`, `stars(plan, plain, bullseye)` |
| `src/shared/Course.luau` | yes | `climb(plan)`, `dive(plan, metres, coat?) -> { seconds, items, line }`, `lineAt(course, t) -> x, y` (where Bolt pulls the body), `across(dx)` (Tiny Planet) |
| `src/shared/Tally.luau` | yes | `new(plan, worth?)`, `advance(tally, now, dt)` (the course clock), `active(tally, trick, t)`, `reach`, `touches(tally, item, x, y)`, `pass(tally, item, caught) -> stars, what`, `trick(tally, slot, t)`, `wait(tally, slot, t)`: chain, Fever, tricks, sums. **Used by both sides** |
| `src/shared/Judge.luau` | yes | `new(plan, course, worth?)`, `feed(judge, packet, latest) -> at`, `close(judge, t)` (the climb is over), `dive(judge, course)`: could the body have been there; then `Tally` |
| `src/shared/Text.luau` | yes | Spanish, Portuguese |
| `src/server/init.luau` | no | start, reports, top, pick, land, settle, flyers |
| `src/shared/Kit.luau` | yes | recipes `flight/...`: parachute, pad ring, gust, black hole, tiny planet, catch ring, and plain items for a sky without worlds |
| `src/client/init.luau` | no | the API, the phases `climb rocket ladder dive down`, one step a frame, HUD, sounds, the hidden character |
| `src/client/Leg.luau` | nearly | one way up or down as the phone lives it: clock, body on its spring, catches, packets, `Rebase` when the server's plan was another one |
| `src/client/Sender.luau` | no | reports, and questions that are asked again until they are answered |
| `src/client/Steer.luau` | no | thumb, mouse, keys, stick: one point of the window |
| `src/client/Film.luau` | no | the three cameras |
| `src/client/Tricks.luau` | no | twelve rows: what a crew pet shows. **A new trick is a row** |
| `src/client/Ladder.luau` | no | the nests, with the ring that runs out |
| `src/client/World/` | no | `Doll` (avatar of any rig as an anchored body), `Flyer` (poses, wind, scarf, friends, egg), `Items`, `Things` (shelves with a maximum, one BulkMoveTo a frame), `Others`, `Hidden` |
| `src/client/Preview.luau` | no | pictures only: the hand and the plain sky of the scenes. Nothing in the game asks for it |

## The client

- **API**: `design/CLIENTS.md` section 5. The flight begins with the player's own numbers; the Answer only corrects it. Without neighbours it flies as well.
- **Order inside a step** is the judge's: clock, body, items at their own moment, places, tricks. `Leg`, `tests/Pilot.luau` and `Judge` change together or not at all.
- **The clock never waits for the picture.** `Stage.Freeze` holds the picture; it runs after the course within a tenth of a second. Only a number from `Worlds:Climb` (a gate opens) holds the course.
- **Never wait for the server.** Rings fire, nests stand and the dive starts from the own numbers; `_correct` builds the dive again when height or weather was another one.
- **Camera**: always 26 degrees flatter than the way, so what comes stands above the flyer, also where the way levels off. In a floor it goes onto the way itself, through the same hole.
- **Words** stand on the screen (HUD part `word`), not in the world: at 200 studs a second nobody can read a sign.
- **Sky rules** here: `mirror` turns picture and thumb, `planet` rolls the window around a planet and lets x go round, `twins` and Echo show a second flyer, `tide` leans the picture, `night` puts a lamp on the scarf, `thick` makes the body slow. Light and surroundings are `worlds`'.
- **One connection of its own**: `InputChanged` for the left stick, only during a flight. The kit does not pass the stick on.
- **HUD** in mode `flight`: `height caught chain word`, `trick1..3` during the climb, `nests` at the top. `result` afterwards in mode `ranch`, gone after 3.6 s.

## Tests

Written: `course.spec` (200 seeds over all places, digests of 50 plans in `tests/digests.txt`: check them once in Studio on a phone), `tally.spec` (Fever, twelve tricks, duets, sky rules),
`judge.spec` (300 honest flights with lag, loss, 20 frames and hitches; ten forgeries). 4,200 honest flights with 250 ms of lag and 10% lost calls: 4,197 paid in full, the other three 2 stars short.

`server.spec` (18 cases through the server's own door with `Pilot.play`: whole flights, everything at once, twice, late or forged, leaving on every leg, shutdown, silence, pot and factors, storm, rules, flyers, an error in the draw).

The phone, with `tests/Phone.luau` (real client, real server, a finger): `client.spec` (the sum on the screen is the server's, also with 250 ms and 15% lost calls; nobody touches anything),
`client_hands.spec` (tricks by button and key, another plan, refused, settled, nest and Bullseye by key, mouse, keys, stick, calm pictures), `client_long.spec` (six sky rules, ten flights without
a leak, languages, cost of a frame), `client_others.spec` (R6, R15, AnimationConstraint; another player's flight).

Pictures: `python tools/shot.py flight/<scene> --strip 4 --size 1136x640` for `flight_climb flight_fever flight_tricks flight_top flight_dive flight_land flight_rules flight_whole` (with all neighbours).
