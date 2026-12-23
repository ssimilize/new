# Seesaw

The player sends pets up the ramp and taps on every landing; the lighter end flies as many times 50 metres as the jumpers outweigh it.
The whole loop, message by message: `design/CORE_LOOP.md`. Schemas: `src/shared/Contract.luau`.

## What the player sees

The big Jump button. One tap: the team runs up the ramp, leaps one by one, a shadow ring closes on the plank under each,
the player taps in their rhythm. Perfect, Great or Good stands in the sky. Bang, away. Beside the seesaw stands the
ruler: one flag at the height of the next jump, one goal, at most two ways to reach it. The next place or seat stands there as an empty,
glowing spot with its price.

## Rules

| Rule | Numbers |
|---|---|
| Ruler height | `Laws.ruler(kg of all jumpers, crew)` |
| Grades | `Laws.grade(offset in seconds)`: 0.07 s Perfect +15%, 0.15 s Great +8%, else Good. `beat = Laws.beat(grades)`, one grade for each jumper, guests too |
| Full Beat | every landing Perfect: the ring chain starts at 5 |
| Height before rings | `base = ruler x beat`, rounded to 5 significant digits |
| Time table | run-up 2.0 s to the first leap, fall `Lines.fall`, next leap 0.15 s before a landing. One pet of 0.55 s: 2.55 s; six of 0.7 s: 5.45 s |
| Places | 2nd 300 stars when place 2 (Jelly) is open, 3rd 6,000 at 4 (Plush), 4th 225,000 at 6 (Painted), 5th 75 million at 10 (Deep Sky 1), 6th 7.5 billion at 12 (Deep Sky 3) |
| Seats | 1st free with the second pet, 2nd 1,500 at 3 (Clay), 3rd 75,000 at 5 (Foil) |
| Guest | one for a launch, last in the order, weighs what the owner's heaviest jumper weighs |
| Too early | taps that arrive earlier than `last` - 0.4 s after Jump: all Good, the flight goes |
| Too late | no taps 10 s after the last landing: the launch ends, nothing is lost |

The time table is the design's "about 3.5 s for six" (see CORE_LOOP section 11); the 0.15 stands in `Config.OVERLAP`.
A tap belongs to the nearest landing that has no tap yet and is at most 0.25 s away; other taps do nothing.

## API (server)

```lua
type Jumper = { line: string?, body: string?, fall: number, kg: number, guest: string? } -- body for who is no pet
type Launch = { id: number, seed: number, by: string, jumpers: { Jumper }, crew: { string }, ruler: number,
	last: number }                                                -- last = seconds from Jump to the last landing
type Spec = {
	by: string,                    -- "jump", "mama", "opening", "birth"
	jumpers: { Jumper },
	crew: { string }?,             -- lines that fly along; default nobody
	ruler: number?,                -- metres before the beat; default from the kilograms
	flight: { [string]: any } | false | nil, -- more options for Flight:Start; false = no flight follows
	done: ((player, { grades: { number }, beat: number, full: boolean }) -> ())?,
}

Seesaw:Launch(player, spec: Spec): (Launch?, string?)     -- nil and a sentence when the player is busy
Seesaw:Busy(player): boolean                              -- launch or flight running
Seesaw:Ruler(player): number                              -- metres of the next normal jump
Seesaw:Places(player): number
Seesaw:Seats(player): number                              -- usable now, the free one only with a second pet
Seesaw:RegisterGuest(name, fn: (player) -> { line: string, name: string, userId: number }?)

local launch, why = ctx:GetSystem("Seesaw"):Launch(player, { by = "mama", ruler = 410,
	jumpers = { { body = "bigmama", fall = 1.4, kg = 0 } }, flight = { opens = false } })
```

`Seesaw.Jump` is `Seesaw:Launch` with the player's own team. Whoever called `Launch` returns it to the client from
its own action; the taps always come in with `Seesaw.Taps`. A guest that changed since `session.Seesaw.guest` was sent is left out.

## Files

| File | Pure | Holds |
|---|---|---|
| `src/shared/Config.luau` | yes | run-up, overlap, prices and floors |
| `src/shared/Rules.luau` | yes | `timetable(falls) -> { leaps, landings }`, `judge(taps, count) -> grades, beat, full`, `base(ruler, beat)`, `match(tapTime, landings, used)`, `price(what, n)`, `goal(ruler, open, team)` -> the flag's goal and up to two ways |
| `src/shared/Text.luau` | yes | Spanish, Portuguese |
| `src/server/init.luau` | no | launch, taps, buying, ruler |
| `src/client/init.luau` | no | the launch from button to snap |
| `src/client/World/Seesaw.luau`, `World/Ruler.luau` | no | plank, ramp, shadow rings, empty spots; mast, flag, goal |

## For the client builder

- **Touch.** Jump sits bottom right. During the launch the whole screen is the drum; the button is gone. Order of jumps is set on the pets
  (`Pets` card, order of taps); the numbers stand on their backs here. Buying: walk to the empty spot or tap it, one button with the price.
- **Never wait.** Jump starts the run from `session.Flight.next`, the own team and `Rules.timetable`. At the last landing plus the late
  half of the Great window (0.15 s) send `Taps`, but let the body fly at the landing; hand `{ id, seed, base, ... }` to `Flight:Begin` at once and
  give it the server's plan when it comes. If Jump was refused, the pets trot back and the reason is shown.
- **Feel.** Tap: sound and word in the same frame, judged on the touch's own time, not the frame's. Snap: three frames of stillness, dust, camera kick.
  Reduced motion: no kick, no stillness.
- **Client API**: `Rules.goal` for the ruler, `Launch(launch)` so that ranch and later systems show their own launch with the same code.
- **Cues** `Called`, `Leapt`, `Tapped`, `Landing`, `Launched`, `Bought`: camera and sound live on these (drum pitch by kilograms, one step up a landing).
- **Needed from the kit**: the big button with a held-back state, a word that pops in the world, a price tag. From the stage: camera that
  follows a leap, freeze, kick, dust. From the bodies: borrowed from `Pets`; run, wriggle, leap, land, pile up on a plank, wave. A body `bigmama`.
- Screens: none.

## Tests to write

Rules: time table for one and six; landings never less than 0.3 s apart with any order of the 36 lines; grades at 70, 71, 150, 151 ms; `goal` below a floor, just above it, in Deep Sky.
Server:
- 39 kg jump to 48 m; crew 3 takes 27% off; Full Beat gives 15% and chain 5
- `Jump` twice with one id: one launch, same answer; with another id while running: refused; in the air: refused
- taps too early: all Good and still a flight; too many, too few; the same id twice: the first answer; an unknown id: nothing
- feed, swap or a new team between Jump and Taps does not change the height
- buying: too poor, place not open yet, n too high, double tap buys one; stars and place change together
- the free seat needs two pets; seats counted into the team limit
- no taps for 10 s: free again, no flight, no egg; leaving in the launch: no pay
- `Launch` with `flight = false` calls `done` once; a guest weighs like the heaviest jumper
Client: the show starts in the frame of the tap with a server that answers after 1 s; six jumpers played by a script for a Full Beat; no tap flies too;
gamepad A, space, click.
