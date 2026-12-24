# Lane start: the first evening of the open world

**The bot, 24 Dec 2026, 15:18Z: 0 of 17 steps reached.** That was before friends, mount, tasks and hills were committed; the next run has waited for memory since 16:05Z.

- Proven on a phone (specs green, 16:49Z): the first minute with idle hands, with steering hands and skipped; horse tap, bridge, written fight, the big one comes along;
  underpants and mill; hearts that bloom on the dog. The film never takes the hands for more than six seconds.
- Written, specs still in the queue: lake and opening eye (one line of the spec was old), the cloud flock of Fluff, footprints two to five
  (Jelly's pond dances, Plush hides under a quilt, Foil has itself measured, Clay looks at itself). `names.spec` checks every name the client uses.
- Seen in pictures: Baron Most and his vacuum (good; their squint is mended, not seen again). The ride: new pictures queued, camera and flight are mended.
- Triangles: all recipes within their limits, 48,587 of 60,000 for Toon, a few thousand in the others.
- Nobody else draws `toon/bridge`, the mill, the washing: the recipe is there, land puts it at (-10, 352), turned by 90 degrees.
- Waits for other lanes: Jelly's story (a dry bay needs local water in land and mount).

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
