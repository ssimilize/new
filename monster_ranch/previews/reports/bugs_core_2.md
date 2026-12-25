# Core read 2: systems/big and systems/mount since f3c4e76d (2026-12-25)

A read by a session that did not write the code. No gate. Verdict: FAIL, 3 faults, all proven headless. Nothing was mended.
No Studio and no pictures: what is said about the screen comes from the client state and part transparency on mocks.

## 1. Her monster cannot get round a house, and then she is pulled over to it. PROVEN

Where: `systems/mount/src/shared/Beside.luau:step` (lines 156-161, 227-234) against `systems/mount/src/shared/Motion.luau:step`
(lines 364-366, 623-634). New since f3c4e76d (2c7cca32, "goes round it").

In her words: "I get off and walk round some cottages. My monster stays behind them. I call it, nothing comes, and after some
seconds I am suddenly over there instead. Along a long wall it runs away from me."

Cause: both files keep their own things in `side` and `stuck` of the same table. For Beside, `pal.side` is the side of her it walks
on and `pal.stuck` is the seconds without getting nearer (4 = give up and put it beside her). For Motion they are "which way round"
and "seconds pushing". `Beside.step` runs `Motion.step(pal, ...)` every frame, which sets both back to 0.

Proof:
- `pal.side` is 0 after every step, also in the open meadow. Behind a wall `pal.stuck` never passes 0.02 s of the 4 s.
- Called along a wall with her at x = +30 it walked to x = -113 in 2 s; with her at x = -30, to +113.
- Three `toon/cottage` between them, 20 s: house size ends 94 to 97 studs away, horse size 74; no puff jump, ever. The same run with
  the two fields kept apart: arrives in 2.8 to 7.1 s, or jumps after 4 s.
- In the real client (harness): she calls, 6 s nothing (monster 78 studs off), in second 7 SHE is moved the 78 studs to it
  (`follows`: `os.clock() - pal.since > 6`). The server takes it.
- `pure: lune run labs/body/quick build/body/reader/pal.spec.luau` (also pal2, pal3).

The other players' monsters on foot go through the same `Beside.step`, so they lag behind their owners in the same way.

Smallest mend: give Beside its own two names (for example `pal.by`, `pal.waited`), in `new` as well.
How sure: certain.

## 2. Getting off a friend's back drops her into the middle of the friend's monster. PROVEN

Where: `systems/mount/src/client/init.luau` `placed` (line 892) and the `if front then` seat block (line 1379);
`systems/mount/src/server/init.luau` `off` (line 159). Older than f3c4e76d.

In her words: "I jump off my friend's back, and I am inside her monster, falling through it. I should be standing beside it."

Cause: `off` sends the "Put" event at once, but `riders[...].behind = false` is global state and leaves with the next flush
(`Kernel.FlushSeconds = 0.1`; an answer carries only session patches). Every frame between the two still sees `row.behind`, puts
her back on the seat, and undoes the "Put". When the flush arrives she is let go there, in the air, in the carrier's middle.

Proof (ClientHarness, frames of 1/60, flush every 0.1 s): put says (-426, 260); 0.1, 0.3 and 4 s later she is at (-440, 260),
0.0 studs from the carrier's middle, and the server has her there too. Missed place: 14 studs beside a house, 42 beside a hill.
Seen for: jump (house, hill), carrier shrinks (both), carrier goes on foot (both). When the flush fell before the next frame she
stood where the server put her, so the gap is the whole cause. In the game the gap is 0 to 100 ms, so most gets-off, not all.

Smallest mend: in `placed`, for `at.why == "off"`, remember whom she left (`shed = mine() and mine().behind`) and take no `front`
equal to `shed` until the row says otherwise.
How sure: high.

## 3. Right after getting on again her own hill monster is invisible for most of a second. PROVEN

Where: `systems/mount/src/client/init.luau` `look` (line 1763, the 0.2 s cache at 1770) -> `client/Eye.luau` (`_around`/`_reach`,
`Critters.Through` at line 456) -> `core/client/Critters/Inside.luau:Step`.

In her words: "I hop back on my giant and it blinks out of existence, and the camera jumps in close and drifts out again."

Cause: on foot the cached list holds her own monster too (`if me.foot or ...`). The cache is keyed only on `under` and time, so for
up to 0.2 s after she is back on, the eye takes her own monster for a stranger standing in the way.

Proof (harness, hill size): after sitting again, all 4 of 4 parts have LocalTransparencyModifier 1 from frame 2 to frame 27 of the
following frames at 30 a second (0.87 s); eye share falls to 0.65. With her own monster struck from that list: 0 frames, share 1.
House size did not show it in this scene.

Smallest mend: make `me.foot` part of the cache key (or `line.till = 0` where foot changes).
How sure: high.

## Read without finding a fault

Big server (`turn`, `share`, `whole`, `PlayerRemoving`, `Play` with "stay"), Big client `heaven`, mount server climbing up, lets and
`Take`/`Give` across leaving, Motion on decks, Body on a change of lead. Heights believed by `Lift` are already in cheats.md.

## Not checked

Studio, real network timing, a phone joining late with real streaming, frame cost.
