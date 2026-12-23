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
	flight: { [string]: any } | false | nil, -- more options for Flight:Fly; false = no flight follows
	done: ((player, { grades: { number }, beat: number, full: boolean }) -> ())?,
}

Seesaw:Launch(player, spec: Spec): (Launch?, string?)     -- nil and a sentence when the player is busy
Seesaw:Busy(player): boolean                              -- launch or flight running
Seesaw:Ruler(player): number                              -- metres of the next normal jump
Seesaw:Places(player): number
Seesaw:Seats(player): number                              -- usable now, the free one only with a second pet
Seesaw:RegisterGuest(name, fn: (player) -> { line: string, name: string, userId: number }?)
Seesaw:Refresh(player)                                    -- call it when a guest came or went: the phone shows him before the tap

local launch, why = ctx:GetSystem("Seesaw"):Launch(player, { by = "mama", ruler = 410,
	jumpers = { { body = "bigmama", fall = 1.4, kg = 0 } }, flight = { opens = false } })
```

`Seesaw.Jump` is `Seesaw:Launch` with the player's own team. Whoever called `Launch` returns it to the client from
its own action; the taps always come in with `Seesaw.Taps`. A guest that changed since `session.Seesaw.guest` was sent is left out.
`Seesaw.Taps` for a launch that is over answers `{ gone = true }`: the pets trot home.

## Files

| File | Pure | Holds |
|---|---|---|
| `src/shared/Config.luau` | yes | run-up, overlap, prices and floors |
| `src/shared/Rules.luau` | yes | `timetable(falls) -> { leaps, landings }`, `judge(taps, count) -> grades, beat, full`, `base(ruler, beat)`, `match(tapTime, landings, used)`, `price(what, n)`, `goal({ open, places, jump, home, crew, jar })` -> the next world and one or two ways to it: `fly { rings }`, `alone`, `join { line }`, `place { n, stars }`, `feed { line, stars }` |
| `src/shared/Text.luau` | yes | Spanish, Portuguese |
| `src/server/init.luau` | no | launch, taps, buying, ruler |
| `src/shared/Kit.luau` | yes | recipes `toon/`: `plank` `plank_end` `block` `ramp` `ruler` `ruler_1` to `ruler_9` `flag` `spot` |
| `src/client/init.luau` | no | live values (height, goal, offers), the API, asking the server, buying, the one step a frame |
| `src/client/Show.luau` | no | one launch from the tap to the bang: bodies, run-up, leaps, landings, the drum, the camera |
| `src/client/Plank.luau` | no | block, nine boards on one bending line, ramp, the light in the cracks |
| `src/client/Aim.luau` | no | the shadow that runs ahead, the closing ring, the hand for who has not tapped yet |
| `src/client/Beads.luau`, `Word.luau`, `Horizon.luau` | no | one bead a jumper; the last word; the golden ring of a Full Beat |
| `src/client/Ruler.luau`, `Spots.luau` | no | pole, flags, goal card; the empty place and seat with their price |
| `src/client/Doll.luau` | no | stands in when there is no `Flight:Flyer()` |

## How the client works

- **Never wait.** The show starts in the frame of the tap from `session.Flight.next`, the own team and `Rules.timetable`. `Jump` and `Taps`
  carry the id and are sent every 0.55 s until one real answer is there, without waiting for a call that hangs. `Taps` leave 0.15 s after the
  last landing, and never earlier after the first answer than the server allows. Only the three sentences a player can do something about are
  shown; everything else is silent.
- **Two clocks.** Landings and the drum run on real time from the tap. Bodies move on stage time, which stands still in a held picture; a leap that
  meets one is started that much shorter, so feet and ring stay together (`Show:_held`).
- **The drum.** The glass takes a touch, Space or A on the moment it arrives. `Rules.match` finds the landing. Sound, word, ring, bead, squash
  and buzz come in the same call. After the bang the glass stays on top for the 0.15 s of a late last tap.
- **Read before heard.** The ring closes at even speed on a still one and meets it at the landing; it turns gold for the last quarter. The next
  ring becomes clear only when the one before has landed. The hand shows until four Greats or better in a session.
- **The pile.** The biggest lies below. When somebody bigger lands, the small ones shoot up and come down on top of her.
- **Giants** (`Ranch.GIANT`) leap from where they stand. Alone, or first, she is looked in the eye over the player's shoulder; then the camera
  stands 62 + her size behind the plank with a long lens, so that she comes over our head into the picture.
- **Launches of others**: `Seesaw:Launch(launch, { bodies, done })`; nil while one runs. Without `handle:Answer` nothing is sent.
- **Ruler.** Nine places from `low + 1` on; above the Moon it moves on so that the next place is on it. The pale flag: the whole jar in the
  pet that Feed means. Tap: `Worlds.Tower` if the router has it. A carved flyer stands at the height of the best flight.
- **Signs** (`client/Signs.luau`). Only the sign nearest to the player speaks, the others are one round picture. The goal card stands on the
  far side of the post, over the height; where the glass ends there it changes sides (568x320).
- **Buying.** Tap the nest or walk onto it; who stands there already has to leave it first. The bang is shown at once; if the server says no, the
  nest is back without a word.
- HUD ids are shared by all systems: ours begin with `seesaw_` (and `jump`).

## Tests

`rules.spec` (time table, landings of any six lines, grades on their edges, prices, the ruler's advice), `server.spec` (weights and crew, Full
Beat, doubled, early and missing taps, feeding on the way, places and seats, a guest, launches of other systems), `client.spec` (start in the
frame of the tap with 1 s lag, a drummer's Full Beat, landings on the time table, no tap, touch, Space, mouse and pad, a lossy network,
a refusal, a forgotten launch, Big Mama, ten launches without a rest, buying by foot and by finger, cost of the step), `client_together.spec`
(with the real pets and flight).

Pictures: `python tools/shot.py seesaw_launch` (also `seesaw_six`, `seesaw_giant`, `seesaw_ruler`, `seesaw_spots`, `seesaw_together`).
