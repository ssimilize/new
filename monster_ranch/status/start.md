# Lane start: the first evening of the open world

**The bot, 24 Dec 2026, 21:18: first evening 23 of 23 steps (seeds 1 and 3), second evening 22 of 22 (seed 1) and 21 of 22 (seed 3).** Tables: `previews/reports/evening.md`, `evening_day2.md`.
Commands: `lune run scripts/evening [-- --day 2 | --players 2 | --pair 10 | --minutes 52 --days 7 | --evening 6 | --try <task> | --phone | --release 14]`.

- Red with seed 3: the wish `roof` at the fence wants two things side by side, and the bot has no hand that moves a thing of the home beside another. The game is not at fault there.
- Longest stretch without anything new, 52 minutes an evening, alone, seed 1 (new kind of thing / new page, sleeper, champion, Hill or wonder counts too): one 3:05 / 2:57, two 12:16 / 12:07,
  three 8:16 / 8:16, four 13:01 / 11:52, five 23:25 / 23:25, six 42:00 / 22:46, seven 17:52 / 12:54. **DAY7 wants under 6:00: only evening one holds it.** Measured before the mend of the pond
  below, and an upper bound: the bot has no hands for about ten things under a cap (duet, hiccups, row, stowaway, shadow, onYourBack, yawn and others): after five evenings 36 of 63 first
  times are done, and nearly all that is left are those. Since then the next cap flies early and the endless row hangs (caps, e2f317c8): **the week has to be measured again.**
- Small player, 15 minutes a day: first Hill called on day 7, 6 and 3 (seeds 1, 2, 3). The limit was day 15.
- The light on her shoulder: shows cords that everybody here can pull together (5d0994e2); a thing never done is shown three times and then rests until something was new (6d7f500c); a
  footprint that is still filling no longer calls (e3fe3532, it did so up to 15 times an evening). Specs green; none of the three seen on a screen.
- Frame of `story`, headless with ten beds: at the washing (-150, 60) 2.11 to 0.87 ms, at the bridge (0, -60) 1.30 to 1.01 ms (19efbcec). Not measured in Studio.
- Camera: Eye and Pour go through `Mount:Take` (9dd8ae4a), Minute does not need it.
- The pour (all her light into the first friend) opens only when the one from the bridge has just come along (561b1f8c, f889c639); before, it began in scenes and specs of others. Specs of
  the server and of the thumb green, the bot has it at 1:18.
- The row at home could not be touched any more once the giant had carried the ranch away: mended in `chain` (448bff40), with a server spec. Not seen in a picture.
- Minute one, the lap: his hand no longer lies over her eye, lights keep off the grass (c3ffefbf); washing scene: the eye stands on the road. New pictures of both wait in the line.
- Pictures: `story/first` seen, very good, except 'a kitten': the circling light stands before the small face. In the line: lap, lake, washing, stays_bay, pour, kitten.
- The bot on the glass: 7 of 8 steps from touch to problems, before the mend of its lights; it has not run again since. Three slides (big thing t_toon_268, sheep_bridge, snail) had no reason then.
- Not begun: 45 minutes in Plush and in Jelly from a save of day three, evening thirty, both faces for two seconds at the first friend. Clay's story is designed and waits.
- `--pay` has to be collected again: the runs after 18:42 were wrong (games). The runs of this lane: `python tools/line.py start --show`, go on with `python tools/line.py start`.

# The seesaw game, 23 Dec 2026 (old lane start, kept as it was)

- 2026-12-23T09:32:07Z doing: opening, settings, milestones, postcards: reading
- 2026-12-23T10:30:13Z doing: settings and the More screen
- 2026-12-23T10:44:36Z doing: milestones: medals, cups, codes
- 2026-12-23T11:12:48Z doing: postcards: photo mode, poses, frames, stamps, stickers
- 2026-12-23T12:00:01Z doing: lane start done: opening, settings, milestones, postcards built and committed; first hour in design/lanes/requests/start.md
- 2026-12-23T12:13:11Z doing: loading screen in ReplicatedFirst (boot/first), then the start on a weak phone
- 2026-12-23T13:38:05Z doing: finishing the start on a weak phone: untested edits first, then numbers

## The start on a weak phone: before and after (Lune, this PC, 23 Dec 2026)

Before = `36700c2`; after = `19405c8` or this lane's edits shortly before it, with other lanes' work of the morning in it. Old and new in turns, about 25 other sessions working,
except the last three runs of the new one, which had no old run beside them (so a quieter or fuller PC may show in them). "Jobs" = what the game registers in `core/client/Steps`; "whole" = the frame with every side thread and the mock's own work.
Each frame counts with the least it took in any run, because other programs only add. That is fair for jobs, which do the same thing in the same frame every time. It flatters work
that is cut by the clock (baking, painting): it falls into another frame in each run.
Three more runs of each, made between 14:14Z and 14:20Z, are left out: until 14:36Z the queue ran everything at low priority, and Windows throttles that.

| | Before | After |
|---|---|---|
| To the open cover: least / median / most | 1214 / 1570 / 7542 ms (8 runs) | 842 / 1560 / 13322 ms (11 runs) |
| First minute, 1880 frames, least of 3: jobs over 12 ms, longest | 2, 35.3 ms | 1, 12.5 ms |
| The same, all 6 runs of the new one | not run | 0, 3.8 ms |
| First minute, least of 3: whole frames over 12 ms, longest | 236, 58.9 ms | 81, 26.9 ms |
| The same, all 6 runs of the new one | not run | 4, 13.9 ms |
| First 11 s of it, least of 3: jobs over 12 ms, longest | 1 of 333, 35.3 ms | 0 of 337, 8.7 ms |
| First 11 s of it, least of 3: whole frames over 12 ms, longest | 34, 38.7 ms | 27, 26.9 ms |
| Longest standstill behind the cover, quietest run | 469 ms | 119 ms |

- The goal (no frame of ours over 12 ms after the cover) holds for our jobs in Lune. In a single run frames still go over it, in both versions, each time in another job: the full PC.
- What is left in the whole frames is mostly `packages/Craft/Bake` handing 900 triangles at a time to the EditableMesh. Our own lists for that cost 0.1 to 0.4 ms; the rest is the
  mock standing in for the engine. What the engine takes for it, only Studio shows. If it is long there: `CHUNK` in `packages/Craft/Bake.luau`.
- The time to the open cover is the same: 1570 and 1560 ms in the middle, with a wide spread.
- The peaks once seen in Studio (Critters.Pose 149 ms, Opening 139 ms, UI.Paint 100 ms) were never there in Lune. One clean measurement in Studio is still needed.
- The cover leaves by itself 20 s after everything has arrived and at the latest after 60 s (before: after 20 s).

Seen on the way, not mended (core): `core/tests/UI.spec.luau` "leaves nothing behind after fifty times" allows 3000 KB, and 2814 (old) to 2941 KB (new) is normal; the next fifty add
nothing lasting. It passed alone at normal speed (24 of 24, 23 Dec, after 15:35Z), but the room is small, so it fails now and then for everybody. Count from after a longer warm-up.

## "Who are you?" in the first minute (23 Dec 2026)

- New step `who` between the egg and the meal: `systems/opening/src/client/Visit.luau` calls `HeroStudio:First` behind a white veil. Asked once, skipped without a hero studio.
- Specs: `opening/client_visit` (answers, Skip), `opening/client_visit_left` (leaves in the middle, nobody answers). Pictures: `opening/opening_minute`.
- Flight, two lines (glue had finished): in the 1.4 s before the egg the hero looks into the lens; a report that is quicker than the launch no longer ends the flight
  (`Sender:Known`). On a bad line that sent the player home at once; found by `opening/client_slow_home`, which failed on it before this change too.
- 2026-12-23T15:27:56Z doing: start: done. 19405c8 plus status; one Studio measurement and the frozen hero are what is left
- 2026-12-24T15:08:33Z doing: story server and the evening bot are written; tasks handed to lane games; now toon.md, then minute one
- 2026-12-24T16:29:00Z doing: start: film of minute one mended after its first pictures (camera, flight, new first look at her); kit within limits; cloud flock of Fluff written; specs, bot and pictures wait for memory
