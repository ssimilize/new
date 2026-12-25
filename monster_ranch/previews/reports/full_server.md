# What a full server costs (headless, 25 Dec 2026)

Tool: `lune run labs/full/server -- --players 20 --seconds 300` (`--look 1` shows which calls inside a timer take the time).
A guard, `core/tests/FullServer.spec.luau`, is written; at the time of this commit it had not run yet and is not committed. The crowd is seeded: 45 % ride (5 positions a second each), 15 % activities, 10 % hold paws,
10 % fight, 10 % build, 5 % at a Hill (one gong rung), 5 % leave and come back. Saves are copies of a real first evening. All systems of the release "wild" ran.

**Read the times with care.** Each size ran five minutes of land time, not an hour, once, on a PC that 16 other sessions were using.
A fixed piece of arithmetic that takes 0.21 ms was timed in every frame; on average it took 0.8 to 1.2 ms.
So averages are 4 to 5 times too high and the longest steps say nothing about the game. "Typical" below adds up the *median* call of every timer:
it is the better figure, but it leaves out real peaks, so it is a lower bound. The truth lies between the two columns.
Lune is not a Roblox server: use the numbers to compare n with n and system with system, not as promised milliseconds.

## The four sizes

| | 4 | 12 | 20 | 30 |
|---|---|---|---|---|
| typical work, ms per second | 18 | 43 | 80 | not finished |
| average work without rare long calls, ms per second | 63 | 130 | 319 | not finished |
| the same per 60th-second frame, ms (typical / average) | 0.3 / 1.1 | 0.7 / 2.2 | 1.3 / 5.3 | not finished |
| server step at 30 a second, ms: median / mean | 0.27 / 3.3 | 0.50 / 5.5 | 0.74 / 13.3 | not finished |
| p99 / worst step, ms (mostly the busy PC) | 83 / 719 | 158 / 673 | 321 / 2422 | not finished |
| **village: one call, all in one step, median ms** | 2.0 | 8.1 | **24** | not finished |
| requests in, per second | 12 | 39 | 74 | not finished |
| out, KB/s: all / each player | 4.6 / 1.15 | 18.0 / 1.50 | 34.6 / 1.73 | not finished |
| worst second of one player, KB | 6.2 | 8.4 | 12.1 | not finished |
| first picture on joining, KB | 36 | 45 | 51 | not finished |
| Lua heap after a full collect, start -> end, MB | 28.9 -> 24.0 | 32.6 -> 34.9 | 32.3 -> 40.1 | not finished |

## The ten dearest things

ms per second at 4 / 12 / 20 players, "typical" (median call x calls). Expected gains are estimates from the look run at 12 players, not measured cures.

| nr | what, where | 4 / 12 / 20 | cure | expected gain |
|---|---|---|---|---|
| 1 | **village looks at every ranch in the same step** `systems/village/src/server/init.luau:642` (`look` :458, `lives` :83) | 2.0 / 8.1 / **24** | Give each player her own turn: `Every(0.1)` and a tenth of the ranches each time. Then keep `lives` until Home.Changed, Big.Sized or somebody comes or goes. | The step falls from 24 ms to about 2 to 3 ms at 20; keeping `lives` could halve the total (Big:Look, Fits and Home:Owner are most of it) |
| 2 | **tasks asks for all players at every place, five times a second** `systems/tasks/src/server/init.luau:531`, `Sleep.luau:40, 52`, `systems/mount/src/server/init.luau:128` | 4.2 / 8.7 / 16.6 | Read the places of all players once at the head of `step`; one list "who is near" per place, used by Tick, `Sleep.two`, `Sleep.quiet` and `Flags.Near` (now up to four `Mount:Within` each). | `Mount:Within` was 45 % of this timer (601 calls, 6,900 positions a second at 12): nearly all of that |
| 3 | **wild herds** `systems/wild/src/server/init.luau:509`, `Life.luau:1173` (all herds x players), `:1109` (each awake monster) | 6.1 / 13.5 / 17.7 | Members further than about 150 studs from everybody every second or third turn, with the longer dt. A coarse grid for "which herd is near whom". | About a third of `_member`, which was half of `Life.Step`. It grows with awake herds, so more slowly than n |
| 4 | **positions of riders** `Mount.Walk`, `systems/mount/src/server/init.luau:541` | 1.0 / 2.8 / 4.2 | Nothing now: 0.06 to 0.10 ms a call. It is simply n x 5 a second. | none needed |
| 5 | **big, once a second** `systems/big/src/server/init.luau:991` | 0.5 / 1.1 / 1.9 | Look only at bodies in a fight or dizzy, on the event instead of a sweep of `owned`. | most of it |
| 6 | **wild tidy** `systems/wild/src/server/init.luau:612`, `golden` :578 | 0.4 / 0.9 / 1.6 | Herds nobody is near need no tidy each second: every fifth. | about half |
| 7 | **chords, once a second** `systems/chords/src/server/init.luau:247` | 0.2 / 0.8 / 1.4 | `Chords.Open` runs for every player every second (75 % of it): only after a new friend or a new land. | about two thirds |
| 8 | **guests at a gate** `systems/home/src/server/init.luau:2050`, `Home:Owner` :161 | 0.1 / 0.5 / 1.2 | Every player x every ranch, and each ranch does `PlayerByUserId`, a linear search: n x n x n. Compare with `site` positions first, take the owner last. | nearly all; also helps nr 1, which calls it too |
| 9 | **autosave writes everybody in one step** `core/server/Kernel.luau:453`, every 90 s | one save of all: 12 / 14 / 49 ms (few calls) | Save one player every 90/n seconds. | The hitch falls to that of one player, about 2 to 3 ms |
| 10 | **state flush** `core/server/Kernel.luau:216`, `core/server/State.luau:196, 122` | 0.1 / 0.1 / 0.1; average 0.6 / 4.8 / 10.3 | The changed global paths are sorted and collapsed again for each player (values are shared, that work is not). Build the global patch list once, add only her own. | At 20: nearly nineteen twentieths of the global part; it matters in busy steps (p90 0.1 -> 1.3 ms from 4 to 20) |

`Kernel:PlayerByUserId` (`core/server/Kernel.luau:266`) is a loop over all players and sits under `Mount:Behind` -> `Mount:Where` -> nearly everything.
A table userId -> player costs one line on join and one on leave, and makes nr 2, 8 and all `Mount:Where` of passengers cheaper.

## Messages

Nobody comes near 50 KB/s: at 20 players 1.7 KB/s each, 12 KB in the worst second. Counted as JSON length; Roblox packs differently and adds its own movement of bodies.

- `Wild.Herd` (stream) is the largest: about 0.7 KB/s each at 12 and at 20, so it does not grow with n.
- What grows with n is `global.*`, since everyone gets it. `global.Work.crews`, `.lines`, `.heaps` are **24 % of all traffic at 20** (417 B/s each).
  `Day:_tell` (`systems/work/src/server/Day.luau:270`) marks all three on every call: 5,285 values sent, 98 of them new. Compare before `DirtyGlobal`: about 95 % of it gone.
- Also sent whole although little changed: `global.Chords.twins` (126 of 1,119 values new), `global.Home.sites` (153 of 606), `global.Tasks.open.<place>`, `session.Story.first` (at 12: fine).
- `global.Ring.fights` (12 %) goes to everybody, though only those near can see it. It is mostly new, so no fault, only the next thing to look at.

## When one behaves badly

- **Rubbish and rate limits:** one of 12 sent 21,600 requests in a minute (360 a second, wrong arguments and floods of Walk). 18 us each, no warning, no failed system, the others went on. Roblox's own limits are not in the mock.
- **Leaving in the middle:** in these runs players left while riding, in an activity, in a fight and in a holding. No warnings, no failed system. Nobody happened to leave *during the gong*: not tested.
- **What stays behind:** after 12 visitors came and left, 0 of 12 player objects were still held. Heap per visitor read 149 KB, 4 KB and -482 KB in three runs: noise, no verdict on small leaks.
  By reading, these tables keep an entry (a number or string) for someone who left: mount `lets`, Noses `paid`, home `friendly` and `visited`, village `lent`. Small; clear them on leave.
- **Heap:** it rose by 7.8 MB in five minutes at 20 and fell at 4. Five minutes cannot tell a leak from caches filling. An hour at 20 is still owed.

## Parts

By reading, not counting: the server puts no parts into the workspace. It writes the terrain once and keeps folders and kit templates outside the world; lands, monsters and homes are built by each phone.

## How many people

- **12 now.** Nothing in the measurements speaks against it, and the largest single step (village, about 8 ms) still fits a frame.
- **20, the design's figure, after nr 1, 2 and 9.** Today one step a second takes a typical 24 ms in village alone: longer than a 60th of a second, a small hitch each second.
- **30:** no figure. The run was stopped after eight minutes without finishing its five minutes of play, on the busy PC (20 needed three). That is no measurement, but from 12 to 20 village tripled and the rest nearly doubled, so I would not plan for 30.
- `MaxPlayers` is not written anywhere I looked in the project file: set it on purpose before publishing.

## What the mock cannot tell

Physics and bodies, Roblox's replication, real CPU and memory of a Roblox server, engine calls (raycasts, terrain), real DataStore times and limits, network loss, and everything on the phones.
The yes for 20 needs one look at the server's MicroProfiler in a real place with real or simulated players.
