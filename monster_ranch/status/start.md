# Lane start: running note

Newest last. A session that takes this lane over reads the tail first.

- 2026-12-23T09:32:07Z doing: opening, settings, milestones, postcards: reading
- 2026-12-23T10:30:13Z doing: settings and the More screen
- 2026-12-23T10:44:36Z doing: milestones: medals, cups, codes
- 2026-12-23T11:12:48Z doing: postcards: photo mode, poses, frames, stamps, stickers
- 2026-12-23T12:00:01Z doing: lane start done: opening, settings, milestones, postcards built and committed; first hour in design/lanes/requests/start.md
- 2026-12-23T12:13:11Z doing: loading screen in ReplicatedFirst (boot/first), then the start on a weak phone
- 2026-12-23T13:38:05Z doing: finishing the start on a weak phone: untested edits first, then numbers

## The start on a weak phone: before and after (Lune, this PC, 23 Dec 2026)

Before = `36700c2`; after = this lane's edits on a newer commit, so other lanes' work of the morning is in it too. Eight runs each, old and new in turns, about 25
other sessions working. A frame counts with the least it took in any run: what is left is ours, not the other programs'.

| | Before | After |
|---|---|---|
| To the open cover: least / median / most of 8 | 1129 / 1570 / 3639 ms | 998 / 1442 / 2914 ms |
| The cover opens in frame | 30 | 19 to 24 |
| Frames over 12 ms after it, first 11 s (3 runs) | 0 of 671 | 0 of 677 |
| Longest of them | 5.4 ms | 9.3 ms (World.Stack 6.3) |
| Longest frame in the quietest single run | 8.0 ms | 14.0 ms |
| Longest standstill behind the cover, quietest run | 398 ms | 124 ms |

What this says: the cover opens ten frames sooner; in milliseconds the spread is larger than the difference, so "not longer than before" and no more. The frames after it are not
shorter than before, they stay under the goal. Lune does not show what the engine itself does (baking, uploading, layout): the peaks once seen in Studio (Critters.Pose 149 ms,
Opening 139 ms, UI.Paint 100 ms) were never there in Lune, neither before nor after. Only one clean measurement in Studio settles them.
The cover leaves by itself 20 s after everything has arrived and at the latest after 60 s (before: after 20 s).
