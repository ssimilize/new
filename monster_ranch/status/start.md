# Lane start: the first evening of the open world

**The bot, 24 Dec 2026, 15:18Z: 0 of 17 steps reached** (`lune run scripts/evening -- --brief`; the lanes are only just building). Whose turn: friends (7 steps: a new
player owns no Big Mama), tasks (4: server and contract did not match), mount (3: `Where` knows nothing), hills (2), hold (1).

- `systems/story`: server done, 10 specs green (`story.spec`): steps, hearts, footprints, land stories (`Turn`), the one on the bridge, the eye. Nobody can be stuck on it.
- `scripts/evening.luau`: the bot, also `--nonsense 60`, `--players 3`. The nonsense has not been run yet: it needs friends and mount.
- `systems/tasks` belongs to lane games since 15:10Z.
- Agreed with land: story draws mill, washing, Baron Most and makes the recipe `toon/bridge`; land makes the dog, wet stones, boulder.
- Now: minute one on the client (ride as a hill, Baron Most, three pops, the sneeze). Then the bridge, hearts in the land, underpants, footprints, the eye.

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
