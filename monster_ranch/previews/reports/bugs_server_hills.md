# Faults in the servers of hills, walk, dusk, land, clouds, caps, crumbs, toon, plush, jelly (independent reading, 25 December 2026)

Nothing was mended. Line numbers are from 01:36 UTC of 25 December; others edit these files, so go by the function name.

- **certain** = a case in `core/tests/bug3_hills.spec.luau` is red because of it (same number; it says what should be true). 8 red, 3 controls green.
- **suspicion** = followed in the code, not run.
- How the cases run: 1, 4 and 6 with the real systems and mock players. 2 and 3 with the real rules of the event and simple bots. 5, 7 and 8 with the real module on a small shelf of mocks. Nothing was seen in Studio.

| Nr | What | File:line | Scenario | Wrong result | Smallest cure |
|---|---|---|---|---|---|
| 1 | certain | `systems/dusk/src/server/init.luau:120` (step), with `systems/hills/src/server/Marvel.luau:203` (Claim) | A long wonder (the dog, 720 s) is told already when the giant is due: for example due 24 s after a half hour on which the dog gets up. The first free time is more than 600 s late, so dusk says no, but the time stays booked, and it asks again at every step for two minutes. | Each question books 560 s more. In the spec (one step a second) the next gong is 18.8 hours away. Live it steps four times a second: by arithmetic up to three days. It does not heal: every later dusk finds the bookings, says no and books again. A run of 2.4 hours saw 0 gongs and 0 giants, and the next gong 36 hours away. Wonders and called Hills are kept out in the same way. Only a new server helps. | Ask once for each `due` (remember its n), and book only when it is accepted: `Claim(from, long, latest)` gives nil and books nothing when `at - from >= latest`. |
| 2 | certain | `systems/hills/src/shared/Event.luau:313` (storm) | One player is the house that stops the storm; a second one stands near it as a kitten and only looks on. | After the first bump the Hill never runs to the house again, because "others are near" counts the kitten. The storm cannot be stopped (2 bumps needed) and runs to its time-out. The header of the file says: who only stands there makes nothing harder. | Count only others of size 2 or more who have not been met. |
| 3 | certain | `systems/hills/src/server/init.luau:798` (busy), also `:628` | One helper scratches for a minute and then stands still or leaves. | The event lasts 576 s, but everything behind it is planned with 420 + 120 = 540 s. A wonder or the giant at dusk can begin up to 36 s before the Hill sleeps; the marker "free at" is wrong too. | `busy()` gives the real latest end (all moods at their longest, about 580 s), or the event is cut at 420. |
| 4 | certain | `systems/hills/src/server/init.luau:813` (may), `systems/hills/src/server/Marvel.luau:300` (_soonest) | The friend Hill of a land gets up for its round at sunset. Seconds later the wonder of the same land is told. | The wonder begins while the Hill walks through it. The rule in `may` ("not into what is great in this land") is asked only at the start of the round; Marvel knows nothing of rounds. | `_soonest(land)` waits for the end of a round in that land. |
| 5 | certain, rare | `systems/hills/src/server/Marvel.luau:203` (Claim); `:426` (Step) has the same order | A gong is awake, a wonder is told for 700 s after it, the giant is due 130 s after the gong. | Claim looks for free time first and then adds the time of the one awake, without looking again: the giant's visit covers the beginning of the wonder. | First `max(from, busy + QUIET)`, then `Free`, as `_soonest` does. |
| 6 | certain | `systems/walk/src/server/init.luau:292` (returns), `:177` (bed) | Four giants lie in the plush land. Their players come back into the game; a few seconds later a fifth player sends hers there. | A giant whose player has just come back is sent home at once. The row of a returning player begins at unix 0, so it counts as the one that has slept longest; the promised ten minutes are gone. | Keep the time of the return in `known[player]` and use the later of both. |
| 7 | certain | `systems/plush/src/server/Mother.luau:44` (_look) | One player is carried into the nest and stays sitting there without granting a wish. | No mother comes for anybody on the server, the next morning neither, until that player leaves the nest. | End the trip when the morning is over (whoever sits there may stay), or give it a longest time. |
| 8 | certain | `systems/plush/src/server/Hunt.luau:159` and `:176` (_seek, _pay) | The first great hide and seek of a Saturday starts at 05:00 UTC, exactly at the change of day. All are found early. | The early end moves `began` back before 05:00, so it is paid as Friday's. The next round of the same Saturday pays again: 180 stars instead of 90 in the spec, 540 instead of 270 at most. | Keep the stamp of the day when the round starts; do not work it out from `began` at the end. |
| 9 | suspicion | `systems/hills/src/server/init.luau:544` (step, event over) | A Hill was still up when the gong was due, and a wonder has been told meanwhile. | The next gong is set to now + 120 without `marvel:Free`, so it can wake into the wonder. The same place, asked differently, as 5. | `global.next = marvel:Free(now + QUIET, LONG)`. |
| 10 | suspicion | `systems/land/src/server/Hem.luau:42` (_open) | The next land opens while stitches of the last minute wait for the shelf. | They are thrown away: they count in her save but are missing from the cloth of that land. Once for each new land, a minute at most. | Bring what waits to the shelf of the old land before `_open`. |
| 11 | suspicion, harmless today | `systems/hills/src/server/init.luau:209` (hands) | Somebody leaves while she pulls. | `awake.hands` keeps her as pulling until the Hill sleeps, for joiners too. The client draws nothing for her, because she has no body any more. | Clear it in `PlayerRemoving`. |

## Read and found sound

- Bus: every topic these ten systems listen to exists and is published. No `GetSystem` of an undeclared system was found.
- Leaving in the middle: caps, crumbs, clouds, the floats and dents of toon, the sledges, pals and lining of plush, and the hands on a cord.
- Rewards by user id: hills, dusk, and the thanks for a cloud when its maker has left.
- The gong never picks a Hill that is out on its round.

## Not covered

- Not read: land Writer; plush Slope, Giggle and Kick; walk's shared Line; toon Film and Stalk; hills Hollow.
- Not done: no Studio, no whole suite, no run with twenty players.
- Suction Night does not ask the Hills for time, and I found no rule that says it should: a night and a wonder can fall together.
