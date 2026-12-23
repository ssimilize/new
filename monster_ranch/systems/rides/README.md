# Rides

From one tonne on a pet carries you on her head. She walks carefully, looks up at you, ducks under the washing, wades through the pond and
sprays you with it, and sleeps with you on top. A friend climbs up to you. And the small ones race: five little stories side by side.

- **Ride**: stand beside a pet of 1 t or more and press Ride. The thumb stick walks her, the camera is as free as on foot. Hop (or the
  jump key), Nap, Get off. She goes anywhere on the lawn: to a neighbour, to the plaza, under every washing line. After 24 seconds of
  standing she falls asleep by herself; a push of the stick wakes her.
- **Two on one**: beside a friend who rides, the same button says Climb on. Two is all.
- **The washing line**, behind the fence on every ranch: its two posts stretch when a giant comes, never quite enough. She squeezes under it,
  you lie back, and something of it stays on her nose; she walks on blind, shakes, and it flies home to its pegs.
- **Race**: the sign with the snail. The five lightest pets under 1 t run; on the way one sniffs a daisy, one falls asleep, one goes
  back, one rolls, one waves. A tap on a face cheers her up and she dawdles less. **There is no last place**: the first is First, the most
  cheered Loved by all, the slowest Never gave up, the others get a prize for what happened to them. Neighbours who stand near see the
  same race and may cheer.

Nothing here pays stars or hearts and nothing is saved, so there is nothing to cheat for.

## Files

| File | |
|---|---|
| `src/shared/Config.luau` | numbers; `STOPS`: what may happen to a runner; `PRIZES` |
| `src/shared/Rules.luau` | who carries, who runs, a race from its seed, where a runner is at a second, prizes |
| `src/shared/Spots.luau` | washing line, pond, track; `free`: where a giant cannot walk |
| `src/shared/Kit.luau` | posts, rope, pants, sock, shirt, sleeping cap, sign, flag |
| `src/server/init.luau` | who sits on whom, races, cheers |
| `src/client/Mount.luau` | a ridden pet: seat, hop, nap, water, looking up |
| `src/client/Rider.luau` | the player's own body up there, steering, getting on and off |
| `src/client/Others.luau` | friends on their giants |
| `src/client/Washing.luau`, `Race.luau`, `Hud.luau` | one thing each |
| `src/shared/Cast.luau`, `tests/Phones.luau` | for scenes and specs only |

## State

- `global.Rides.riders["u" .. user]` = `{ user, name, line, kg, coat, with = false | { user, name }, nap, x, z, r }`; `x z r`: where she stood last.
- `global.Rides.races["p" .. plot]` = `{ user, id, seed, at, runners = { { line, kg } }, cheers = { n } }`.

## Decisions

- **The driver's phone walks her**, and tells where four times a second; every other phone lets its own copy walk there on her own legs and
  sets the riders on her head itself. So nobody floats beside a head, and a phone that lies about the way wins nothing.
- **The pet is lent by `pets`** (`Borrow`), so she is never seen twice by her owner. A launch, a show or the feeding of somebody else ends the ride.
- **A race is a seed and a start time.** Position is a pure function of the seconds and the cheers: every phone shows the same, nothing is sent
  while they run but the cheers (eight each).
- **One pet is in one place.** Whoever flies has got off and cannot climb up; a pet called to the band's stage puts her rider down, and one that
  is ridden leaves the stage. The newest wish counts, and the server says so, not the phone.
- **Whoever leaves takes only themselves**: the passenger leaves, the seat is free; the driver leaves, the passenger stands on the lawn.
- A pet in an egg nobody has opened neither runs nor carries: it is a surprise.

## See and test it

```sh
lune run scripts/test -- rides/
python tools/shot.py rides/rides_walk --strip 4 --size 852x480
python tools/shot.py rides/rides_race --strip 3 --size 568x320
```

Only Studio can show: how it feels to be carried (the head's bobbing is taken out at 7 per second: `Mount:Step`), that a seated body still hears
the thumb stick (`Humanoid.MoveDirection` while `Sit`), and that the bodies of others stay on the heads between two packets.

Weak: near a friend's ranch the neighbours' copy of the ridden pet still stands at home (wish 6 in `design/lanes/requests/together.md`).
