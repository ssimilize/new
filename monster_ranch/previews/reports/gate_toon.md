# Gate of a land: TOON MEADOWS, 2026-12-24. Verdict: FAIL (0 yes, 7 partly, 3 no)

Gate: `design/wild/BUILD.md` 6, "all seen in play", ten points. Claim checked: does Toon Meadows pass it?
Tree: HEAD moved during the check (c870383b -> a55f1557) and has uncommitted edits (hills, hold, mount, ring, walk, Release, Ways). No test or picture run was started.
In Studio only minute one, a ride and a fight have run (`status/engine.md`, drives 1 to 3), so no point can be "yes". "Partly" = built in code, not seen in play.

| # | Point | State | What exists (proof) | What is missing (lane) |
|---|---|---|---|---|
| 1 | Ground, landmarks, things like the page at four sizes, day and night, seam and middle: ten pictures | no | Stills `build/shots/land_toon_a`, `_b` (11 views): rich colour, dog around the paw lake, houses, beanstalk | No set of ten by size x day/night x seam/middle, no judging. Both "kitten" stills are a green wall of blades (land) |
| 2 | The hands' verb in 3+ places, every size, fun 5 min without a goal | partly | Cannon, balloons, gong, dents, stones, beanstalk (`systems/toon/README.md`); `toon/tests/rules` 10/10 | Toon client spec has no green run (`build/line/land/140723_*`: client.spec:82 nil `Subscribe`; status/land says a Tasks warning). Hill: no cannon shot (`toon/shared/Config.luau:33`), balloon goes bang (`Balloon.luau:32`). Kitten under dog and house leaning on him absent. Five minutes never played (land) |
| 3 | Law of stuff ridden; bath gives it for two minutes | partly | `runOn` 2 s (`content/Stuffs.luau`, `mount/shared/Motion.luau`), spec `motion.spec:343`; `bath ink -225 395 20` (`content/lands/toon.luau:37`), `toon/bath`, server dips (`mount/server/init.luau:565`), `Stuffs.BATH = 120` | Neither seen in play or pictured; nothing shows a player where to run off an edge (body, land) |
| 4 | Four families on four floors with own scenes; met, fought, held, befriended | partly | 69 beasts in herd rows (`wild/shared/Herds.luau:10-20`), scenes `hide/line/copy/star` (`wild/server/Scenes.luau:51,137,154,527`), stills of budling and staticat (`build/shots/wild-meadow`) | Page's floor acts not built: inklets on roofs dripping pictures, cometkits asleep in the stalk lamps (scenes are other ones). No picture of inklet or cometkit in the land among those opened. Last wild server run 18 green, 4 red (`build/line/wild/154719_*`). Fight/hold/befriend of the four not seen in play (wild, ring) |
| 5 | Three champions, three Hills (one enough to begin), camp | partly | Honk, Baa, Bean with teams and habits (`folk/shared/Cast.luau:73-99`), crafted bodies (`shots/folk-folk_cast`); Bolster, Posy, Blot rows (`hills/shared/Config.luau`); camp (`folk/shared/Camp.luau`, `shots/folk-folk_camp`) | Pictures are on a bare test floor, never in the land. No hill fight in Studio. Blot has no hollow of his own (`hills/shared/Hollow.luau:23` has toon_1, toon_2 only). Honk asks 2 hearts, page says 4 (folk, hills) |
| 6 | Baron: first sign to the change that stays; eleven hearts | partly | Four ropes, pour, mill, freed guest (`story/server/Toon.luau`), `story/tests/toon` 7/7; sail throws (`client/Washing.luau:157`); sources add to 14 hearts in `content/Hearts.luau`, each `Story:Sew` call found | No code (grep) for evening under the pants, drooping or rising sunflowers, or the pants hat (`content/Wardrobe.luau`). Without rain or dream pieces, 11 needs all eight other sources exactly. Never played (story) |
| 7 | Six activities in its dress + one only there; kitten floor behind mouse holes; footprint | partly | 29 places, 23 kinds (`tasks/shared/Config.luau`), only-here: bridge, boats, bedtime, plug, pudding; six holes; lake print (`shots/story-lake`, `story-hearts`) | None seen in Studio ("no activity is done", `status/games.md`). Holes are the same three-room burrow as other lands; page asks twelve and a floor of its own. In the lake "somebody" reads as flat ovals. Day-2 bot gave up `pudding_pond` (`evening_2.md`) (games, start) |
| 8 | Weather, night, weekly thing, music day and night | partly | `rainbow/golden/thunder` (`land/shared/Air.luau:29`), night stills, dog gets up (`land/shared/Dog.luau`, specs `ground.spec:675`, `land.spec:139`), `core/client/Stage/Songs/toon.luau` + music box (`Stage/Land.luau`) | Rain, front, night never judged in Studio (`status/land.md`). Music: "NOBODY HAS HEARD IT YET" (`Stage/Land.luau`), `StageMusic.spec` red/timeout. Last `land.spec` 5/1: "turns the light with the hour and the weather" (land, sound) |
| 9 | Bot, 45 min there: never 2 min without something new; three pulls after every end | no | `previews/reports/evening.md` 17:48: 23/23 steps, 45:07, pulls 3 to 6 in the rows filled | "Longest stretch without anything new: 4:13, from 24:03"; second evening 6:31 (`evening_2.md`). Last row's pulls "?". Not measured for Toon alone (start) |
| 10 | Things, wild ones, heap, triangles inside budget | no | `status/land.md:15`: about 1,055 things, 770,000 triangles from the saddle, counted without Studio | Client Lua heap 98 to 155 MB, budget 40 (`status/engine.md:17`, `budgets.json`). Frames over 100 ms while riding. `yard status`: check failed (lint, test, census). No triangle or wild-one budget to compare with. Engine's note of its last run (not checked by me): Kit on the server 150.3 of 150 MB (engine, land) |

## What a player sees today (`build/eyes/second`, 17:38 to 17:52; `previews/film/bus2_*`, 19:53Z, many commits old)
- Frames 008-012: Mama's ears and spikes fill the lower half. 025-026: the camera is inside a roof or boulder. 005, 007: huge blades across the view. Ear sweep may be mended (40d276f5, 41e9475b), not re-pictured.
- Film `bus2_fight_strip.jpg`: camera inside the hero's hair for many frames. `bus2_ride`: 21 of 55 s blind (engine.md).
- From horse height much of the dog is a brown bank with green patches; it reads as a dog only near head and tail. Slopes show fine stripes in `land_toon_a` (perhaps the headless renderer only).

## The ten most valuable missing things (by how much a player would notice)
1. Camera and grass: no ears over the picture, never inside a thing, kitten sees past the blades. `core/client/Stage/Camera`, `systems/land/src/client/Grass.luau`. A day.
2. Close the 4 to 6 minute stretches with nothing new. `systems/tasks/src/shared/Config.luau`, `systems/story/src/shared/Pull.luau`. A day.
3. Client memory 98-155 MB to budget, then measure the ride's long frames in Studio. `core/client/World/Kit`, `packages/Craft/Bake.luau`. A day, maybe more.
4. The dog reads as a dog from the ground: fur rolls, legs, collar, breathing along the flank. `systems/land/src/shared/Dog.luau` and its recipe. A day.
5. Kitten under the dog: a far-side exit (no Toon place has `out`, so `Kinds/Hole.luau:43-48` puts her back), fur walls, heartbeat. `systems/tasks/src/shared/Config.luau:511`. Half a day.
6. Toys proven: green client spec, a Studio drive, a real answer to a hill at cannon and basket. `systems/toon`. Half a day.
7. The Baron's change one can see: dusk under the pants, sunflowers bow then rise, the hat prize. `systems/story/src/client/Washing.luau`, `content/Wardrobe.luau`. Half a day.
8. Inklets hang on the roofs and drip pictures; cometkits sleep in the lamps. `systems/wild/src/server/Scenes.luau`, `Life.luau`. A day.
9. "Somebody" in the lake as a readable reflection with ears and a face. `systems/story/src/shared/Kit/print.luau`. Half a day.
10. The house that leans on the dog, and the Crow Screen's film (the sheet stands, nothing plays). `systems/toon`. A day for both.

Best here: the view over a sleeping sausage dog curled round a paw-shaped lake, in rich colour, and crafted champions and toys around it.
Weakest: the view from where one plays (ears, blades, the inside of things, plain banks), and that almost nothing has been played in Studio.
A child might tell a friend: "There is a dog as big as a village, and a man with a vacuum cleaner sucked my giant cat tiny." (my guess; no child has played it)

## Not checked
- No Studio and no runs: fun, sound, frame rate, phone, two players. Spec results are old logs in `build/line`, not always of HEAD. `design/wild` has no `LOOK.md` of the land; only memory notes and `systems/decor/LOOK.md` as yardstick.
- Pictures: 15 files opened, two of them contact sheets I made (scratchpad) of the 27 `eyes/second` frames.
- Not a gate point, seen on the way: committed `content/Release.luau` lacks Caps, Chords, Odd in `wild` (uncommitted edit adds them); by the file's own rule unlisted folders still run.
