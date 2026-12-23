# Together

What players do for each other. Everything is an invitation: nothing opens by itself, nothing of the own ranch waits for it, nobody
can harm, block or shame anybody.

- **A guest jump.** I send my heaviest pet to a neighbour's ramp; she jumps last in their next launch. They fly higher, I get a
  quarter of the stars they catch, in the value of my own best world.
- **The Great Launch**, every quarter of an hour. The clock on the plaza wakes 20 seconds before. Who joins brings the heaviest
  pet; the lightest jumps first; everybody flies side by side. Rings passed at the same moment are worth more. Who comes home last
  gets the loudest cheer.
- **The course of the week**, from Saturday 15:00 UTC. The same stars and the same three pets for everybody. Friends fly beside as
  ghosts. Medals by the share that was caught; a new medal is a heart in the jar.
- **Visits.** A bubble carries me to a neighbour: help, fly along on the next jump, leave one sticker a day.
- **Hello.** Wave, dance, a heart, a high five.

## Files

| File | |
|---|---|
| `src/shared/Config.luau` | every number |
| `src/shared/Rules.luau` | the quarter hour, the week, its course, medals, the way of a ghost as text |
| `src/shared/Spots.luau` | where the plaza's things stand; giants, boards, guests |
| `src/shared/Kit.luau` | clock (asleep, awake), its hand, flower, sticker board, eight stickers, glove |
| `src/shared/Cast.luau` | players and pets for the preview scenes; the game never loads it |
| `src/server/init.luau` | all rules that count: who may help, join, fly, stick; pay; cards of friends; the wall |
| `src/client/init.luau` | wiring, one step for everything, news from the server |
| `src/client/Plaza.luau` | the seesaw's plank, the clock, the flower |
| `src/client/Gather.luau` | the Great Launch: giants leap in, the seesaw's show for riders, a puppet show for those who look on |
| `src/client/Mates.luau` | companions and ghosts beside the own flight |
| `src/client/Weekly.luau` | the course: flower, throw, ghosts, the card afterwards |
| `src/client/Names.luau` | best heights of friends, written in the sky |
| `src/client/Visit.luau` | bubble rides, boards, pets that wait beside a ramp |
| `src/client/Hello.luau` | waves and high fives |
| `src/client/Hud.luau`, `Screens/Plaza.luau` | buttons, and the screen with four ears |
| `src/client/Near.luau` | everything borrowed from inside the seesaw and the flight, until they offer it (`design/lanes/requests/together.md`) |

## State

- `profile.Together`: `week { n, points, share, medal, tries, way }`, `chain { n, best }`, `hearts`, `stickers { { s, u, n } }`, `given`,
  `got`, `helps`, `fives`, `great`.
- `session.Together`: `helping` (user or false), `along`, `friends["u<id>"] = { user, name, best, week, points, way }`.
- `global.Together`: `offers["u<owner>"] = { { user, name, line } }`, `great = { at, riders["u<id>"] = { user, name, line, kg, state, order } }`
  with state `in`, `up`, `home`, `off`; `photo = { at, riders }`; `wall = { { user, name, value } }`.
- `global.Ranch.plots.p<n>.together.stickers`: what hangs on a board.

What each action and event carries stands in `src/shared/Contract.luau`.

## What the server does not believe

- The launch is made from its own weights and its own order; a phone only says when a thumb came down (the seesaw judges that).
- A place in the window (`Side`) is only shown to others. Rings in it count at most as often as the flight's judge saw rings.
- A way for ghosts is taken once, after a new best, and only as 120 letters of a small alphabet.
- One sticker a day for each ranch, eight hearts a day at most for its owner.
- A card of a friend from another server is only shown, clamped and cut.

## Decisions

- Guests come from the owner's second world on: a first seesaw is learned alone.
- The Great Launch goes exactly at :00, :15, :30, :45 of the server's clock. Who is in the air or away then is not waited for.
- Its flight never opens a world and never sets the price of an egg; it pays double stars, 2 % more for each ring together, 25 at most.
- The course pays no stars and no egg: it is there for the flying.
- Whoever is not in the launch sees the same jump from the state alone; nobody has to send it.

## See and test it

```sh
lune run scripts/test -- together
python tools/shot.py together/together_plaza --strip 4 --size 1136x640
python tools/shot.py together/together_screens --strip 2 --size 568x320 --scale 2
python tools/shot.py together/together_visit --strip 4 --size 1136x640
python tools/shot.py together/together_course --strip 4 --size 1136x640
```

Only Studio can tell: how the other players' characters look beside mine on the plank with real avatars, whether `PlayEmote` plays for
waves, how eight phones feel with 0.2 s of delay between them.
