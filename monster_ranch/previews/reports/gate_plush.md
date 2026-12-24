# Gate of a land: PLUSH HILLS (BUILD.md 6), checked 24 Dec 2026, about 18:00 local

**Verdict: FAIL.** 0 of 10 points yes, 7 partly, 3 no. "All seen in play" is met by no point: no Plush film in previews/film (by file name), and the lane notes say Plush was never seen in Studio.
No tests or pictures were run (brief). Spec results are old logs in build/line; the Plush ones were NOT re-run after the mends of 15:52-16:18.

| # | Verdict | Proof (committed code, logs, pictures looked at) | Missing | Lane |
|---|---|---|---|---|
| 1 ground, landmarks, things: ten judged pictures | **no** | Things stand: land/shared/Rows/plush.luau:23-67, 125-163, 303-307. build/shots/land_plush_a-strip (5 views, 15:39): rich pink, blue, violet; faint shadows | No ten pictures, none from the seam, none at four sizes, no judging notes. Views predate the tuft fix d377adf0 (15:58) and headboard 4e0291cb | land |
| 2 hands: three places, every size, 5 minutes | **partly** | 20 cords plus pockets and knot, plush/shared/Config.luau:34-81, 119-147; a size rule per cord (Pull.luau:30-39) | 152108 log: client spec 1 green, 5 red (flight off the line, kick, washer, pocket, seek). Bot tour 154636: bear, washer, zip STUCK. "Fun for 5 minutes" never tried | dreams |
| 3 law ridden; bath for everybody 2 minutes | **partly** | Climb 14: content/Stuffs.luau:43, mount/shared/Motion.luau:524. Bath 120 s: Stuffs.luau:95; washer takes 8 (plush Config.luau:199) | Washer unproven: server spec 18/19 (Hold BadRequest), client crash at Rides.luau:203, tour stuck. Page's sole climb and thread climb are replaced by automatic rides | dreams |
| 4 four families, floors, scenes, met/fought/held/befriended | **partly** | 66 wild ones: wild/shared/Herds.luau:50-63. Scenes pile, huddle, wave, concert: Habits.luau:205-246. Hold games: hold/shared/Config.luau:12-18 | No Plush picture of a herd seen. Floors are only size and coordinates: no balloons on strings, scarf chain, pocket rows, railway. Last wild server log (154719) 4 red | wild |
| 5 three champions, Hills, camp | **partly** | Champions: folk/shared/Cast.luau:117-170, spots content/lands/plush.luau:33; folk server 16, habits 8, camps 8 green (154944). Camp: folk/server/init.luau:156-189. Hills: hills/shared/Config.luau:242-360 (four itches), Rooms.luau:92-150; pictures hills-pairs-19/21/29, plush.jpg, hills-hollow | Champions never seen (status/folk.md:13). hills client_g_plush_1 ran out of time (153520). Plush Hills after the felt mend and their feast not seen. Hill pictures stand on a flat green test floor, not in the land | folk, hills |
| 6 the Baron, first sign to lasting change; eleven hearts | **partly** | story/server/Plush.luau:74-159; story-seam-strip (cat, paw, star, shut with a button: good). content/Hearts.luau:22-31 has 14 hearts of pieces (13 without dreams); the patch counts to 10 (line 74), as NUMBERS.md:115 means | Last phone_seam log red at "sews a star and pulls it shut" (134123); no logged result of story/tests/plush.spec found. Scar slide and rope swing of page 6 not there | start |
| 7 six activities, one only here, kitten floor, footprint | **partly** | 16 kinds placed: tasks/shared/Config.luau:543-607, incl. 6 holes; only here: zip (:606). Own dress: tasks/client/Dress.luau. Footprint: plush Config.luau:69-71, story/client/Pool.luau; prints spec 12/12 (132535) | Kitten floor: the holes do not lead to it; its only door needs force 8 (below). phone_lands last 0/4 (130153, undeclared cue Land.Cloud) | games, dreams |
| 8 weather, night, weekly thing, music day and night | **partly** | Weather after a Hill: content/Skies.luau:126. Weekly: content/Wonders.luau:55, plush/shared/Seek.luau:49. Song Stage/Songs/plush.luau; night music box Stage/Land.luau:32,230-249 | Weekly is hide and seek only: she does not sit up, no slope, no sledging. No Plush form of the weather. No ear has heard the music (status/sound.md:9) | dreams, land, sound |
| 9 bot plays 45 minutes here | **no** | previews/reports/evening_day2.md: a 32:04 run reaches Plush at 31:49 | No Plush evening in scripts/evening*. Nothing about "new every 2 minutes" or "three pulls" is measured here | start |
| 10 inside the budget | **no** | 66 wild ones match the page. Budgets: budgets.json; plush/system.json (2 MB, 600 instances) | Things, heap, triangles never counted for Plush (status/land.md:15 counts from Toon only). yard status: M1.1 fails census | land, dreams |

## The ten most valuable missing things (by how much a player notices)
1. Washer, bell-line flight, kick, bear and pockets working: green client spec and tour 9/9. plush/src/client/Rides.luau, server/init.luau:364-400. **half a day**
2. Kitten floor open to a normal player: zip steps {3, 0.08}, {8, 1} (Config.luau:40) against LINING.open 0.4 (:90, Lining.luau:28-35), so only a hill or friends adding to 8 open it. Give the house 0.45, or let holes lead in. **small**
3. The twelve golden-rim things of Plush doing something: listed in land/shared/Twelve.luau:23, exported as Land.Rim (Api.luau:47), no caller found in systems/*/src. **a day**
4. "The game is over" as written: she sits up, the quilt is one slope to Toon, everybody sledges, then she counts. plush/src/client/Seek.luau, server/Hunt.luau. **a day**
5. Depth up close: the belly in the zip view is one noisy grey slab with no zip to see, night lamps are flat yellow cut-outs, walls are flat pink, shadows faint. land/src/shared/Kit/plush.luau, client/Lamps.luau, Sky. **half a day**
6. The climbing toys of page 4: up the sole to rub the toes, up the three friends to the needle, star to star upside down. plush/src/shared/Kick.luau, Pals.luau. **a day**
7. Plush weather and day: stuffing knee-deep with kitten tunnels, twin bow, scarf that lifts, quilt beating, washing lines across the land, light through the seams at night. land/src/client/Sky.luau and systems/plush. **a day**
8. Four families as drawn: Drizzlet on strings, Penglings holding scarves, Mochibun rows in pockets, Tinselkit hill with its railway. wild/src/shared/Habits.luau, server/Scenes.luau. **a day**
9. What stays after the sewing: loop that opens a slide into the lining, rope to swing on, scarf of seven Penglings, sheep that lost its number. story/src/client/Seam.luau, systems/tasks. **half a day**
10. The zip's slider that moves, with the mouse who thinks he is pulling (plush/README.md "Not there yet"). land/src/shared/Rows/plush.luau:34-38, plush/src/client. **half a day**

Also, unseen by a player but false: the heart "the game only this land has" is sewn by any game marked sew="game" (tasks/server/init.luau:333), so a race earns it. games, **small**.
For the gate itself: ten judged pictures (land, half a day), a 45-minute Plush bot evening (start, a day), a census of the land (land, small), one Studio play with film.

## Could not check
Studio play, phone frame rate, sound by ear, the films' contents, anything that needs a run. Pictures are renders without Studio; 11 opened. No picture of the lining, pals, camp, champions, tug or footprint pool was found.

## In three sentences
Best: the things that were made as characters, above all the three Hills (Uncle Floe's knitted coat and patched egg, Mizzle's stitched drops) and the cat with her ball and the star sewn over the hole.
Weakest: the hands, the very thing this land is about, are not proven to work, and nothing of it has been played.
A child would probably say: "There is a giant cat with a ball of wool, I sewed up the hole, and there is a huge penguin in a jumper", if the sewing works on their phone.
