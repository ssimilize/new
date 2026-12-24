# Open land, measured (24 December 2026)

**Recommendation.** Build the planned world of about 3,900 x 3,900 studs as one square of smooth terrain; 4,096 was measured and has room to spare. Make it from one height function when the server starts, in slices, from the arrival point outward: a player stands after 3.4 s, the same as with ground saved in the place, and the whole square is there after 18 s. Give every land its own custom material slots with Roblox's own relief maps and no colour map: that gives flat, clean colour that suits all three worlds tried, with no upload. No mesh skin is needed. On good machines the engine itself draws the ground to the horizon. On the weakest graphics level it stops about 400 studs away; there, four big shell tiles fill the view for one more draw call. Things and pets run easily on this PC. **No phone and no real server was measured.**

How: Roblox Studio 0.751, Play on this PC (server and client in one process, no network between them), window 1914 x 884, streaming on (min 64, target 1024). Code and pictures: `labs/openland/`. "Level" is the engine's graphics level, 1 to 21; "quality" is the game's own setting, 1 to 3. Frame time is held at 60 a second here, so drawing time says more.

## A. Ground
4-stud voxels, 64 studs of ground under the lowest point of each 128-stud chunk.

| | 2,048 | 4,096 | 6,144 |
|---|---|---|---|
| Voxels written | 7.7 million | 28.2 million | 61.8 million |
| Full speed, whole world | 0.64 s (Edit) | 2.07 s (Edit), 2.6 s (Play) | 7.4 s (Play) |
| of that, the engine call | 0.26 s | 0.84 s | 2.3 s |
| In slices, whole world | 6.0 s | 18.1 s | not run |
| Longest slice | 8.0 ms | **8.7 ms** (goal 8) | not run |
| Play pressed to standing, in slices | 3.5 s | 3.4 s | not run |
| Same, at full speed | not run | not read | 12.3 s |
| Same, ground saved in the place | not run | 3.5 s | not run |
| Place file with the ground (16 KB without) | 0.59 MB | 1.9 MB | 4.0 MB |
| Studio total memory before / after writing | 5,914 / 6,793 MB | 5,951 / 6,875 MB | 6,275 / 6,877 MB |
| Voxel memory in Play (Stats tag) | 16 MB | 24 to 31 MB | 32, later 53 MB |

- The totals include Play itself starting up, so they are no measure of the ground. The voxel tag is the better number, but server and client share it here. The client's drawn terrain took 81 to 96 MB, 172 MB once after a fast flight.
- **Server start or saved?** Both work. Server start wins: no file, and pets, things and ground share one function. Saved ground (1.9 MB) is the fallback, or the way if lands are finished by hand.
- The slices use only 2.4 ms a frame on average, because a slice stops when the longest chunk so far would no longer fit. Smaller chunks would shorten the 18 s and end the 0.7 ms overrun (guess: 6 to 8 s).
- **The engine draws the surface 1.96 studs higher than the filling says** (2,970 points, 1.33 to 2.40). `Writer.luau` now takes 1.96 off. Without that pets and things sink. The corrected ground looks right in the pictures; it was not measured again.
- FillBlock laid a 4,096 x 64 x 4,096 slab in 0.20 s. Filling the deep part with it could save time (not tried).

## B. Look
- **Terrain fits our style.** `10_toon_meets_plush_eye.jpg` (eye height), `12_plush_meets_clay_hill.jpg` (hill), `13_three_lands_from_330.jpg` (all three lands).
- What works (`01_ground_looks.jpg`): a MaterialVariant with no ColorMap. Toon: RoughnessMap only, looks like SmoothPlastic. Plush: felt relief on Snow. Clay: plaster relief on Sandstone. The colour comes from the slot, `Terrain:SetMaterialSlot`.
- What does not: a variant with no maps at all (green and pink come out wrong); plain Grass, Snow, Salt and Glacier (they ignore or spoil the colour); Fabric (not a terrain material).
- Slots 23 to 63 are free: 41 looks, 4 for each of nine lands with 5 left.
- Grass blades: off. They are dark, realistic and grow through the flat look too (`15_grass_off.jpg`, `16_grass_on.jpg`), and 128 x 128 studs of them add 59,000 triangles.
- Weak spots: borders between two looks are ragged on the 4-stud grid; the felt relief is a little strong underfoot; at level 5 and below the relief is gone and borders turn soft.
- The game's present haze (Atmosphere density 0.40) hides everything beyond roughly 600 studs (`11_hill_3000_things_game_haze.jpg`). Pictures 12 and 13 use 0.24. The open world needs its own value.
- A mesh skin, if ever wanted: about 131,000 triangles for 8-stud cells within 1,024 studs (calculated), plus a second surface to keep in step with the ground.

## C. Far
| Level | 1 | 2 | 3, 4 | 5 to 10 | 14 | 21 |
|---|---|---|---|---|---|---|
| Ground is drawn up to about (studs, steps of 200) | 400 | 800 | 1,200 | 1,600 | 3,000 | 5,000 or more |

- **Distant terrain is drawn** although its voxels are not on the client: at 1,100 studs and beyond the client holds none, and level 21 still shows the far rim (`02`, `03`, `05_far_corner_level21.jpg`). Roblox documents this as level of detail for terrain.
- So at 600, 1,500 and 3,000 studs: level 21 shows all three; level 5 shows 600 and 1,500 (`08`); level 1 shows none of them (`06`).
- Far ground is coarse, and at level 5 brown cliff patches appear in green meadows. Fewer looks per land, or a cliff colour near the meadow's, would hide it.
- **Shell.** 64 tiles of 512 studs did not help level 1: the engine leaves out far tiles too. **4 tiles of 2,048 studs did** (`07_far_corner_level1_shell.jpg`), because the tile one stands on always counts as near. All 4: 8,192 triangles, 0.13 s to build, longest slice 6.4 ms, 0.5 MB of mesh memory. At level 1 the view went from 45 to 46 draw calls and from 26,600 to 28,600 triangles.
- At level 1 only the tile one stands on was drawn, so near its edge the view is short again. A tile that follows the player would mend that (not built).

## D. Life
30 pets (8 full, 22 light, ten lines, walking) and clones of finished recipes, where toon meets plush. The game's own limit is 12 light pets; the lab copy lifts it to 22.

| | Average / p95 frame | Drawing, processor / graphics | Draw calls | Shadow calls | Triangles |
|---|---|---|---|---|---|
| 1,500 things, quality 3, level 21, eye | 16.7 / 17.8 ms | 4.0 / 1.3 ms | 238 | 207 | 411,000 |
| same, from a hill | 16.7 / 17.7 | 3.7 / 1.3 | 600 | 105 | 992,000 |
| 3,000 things, quality 3, level 21, eye | 16.7 / 17.7 | 3.6 / 1.2 | 302 | 174 | 455,000 |
| same, from a hill | 16.7 / 17.8 | 4.3 / 1.4 | 605 | 116 | 1,350,000 |
| 1,500 things, quality 1, level 1, eye | 16.7 / 17.8 | 2.8 / 1.1 | 117 | 0 | 386,000 |
| same, from a hill | 16.7 / 17.7 | 3.4 / 1.1 | 203 | 0 | 662,000 |
| 3,000 things, quality 1, level 1, eye | 16.7 / 17.7 | 3.1 / 1.1 | 136 | 0 | 382,000 |
| same, from a hill | 16.7 / 17.8 | 3.0 / 1.0 | 199 | 0 | 650,000 |

- Worst frame in these runs 19.6 ms. Moving 30 pets: 1.1 to 1.2 ms a frame, peak 5.8 ms.
- Things are cheap: 1,500 clones added 38 MB in total and stood in 0.63 s; 3,000 stood in 0.42 s once the recipes were there. Longest slice 4.1 ms.
- Pets are dear: 30 added about 107 MB in total (95 MB of it textures) and, in one view, 238,000 triangles.
- **650,000 triangles from a hill at the weakest setting is probably too much for a weak phone (guess).** The game's quality setting does not thin out far things; the open world needs a rule for that.
- Pets walk straight to a goal and do not follow the ground. The lab gives them a new goal every 6 studs. The game needs ground height inside the walk.

## E. Change: a hill becomes a crater and back
256 x 256 studs, one player standing 150 studs from the middle. Worse of the two directions:

| Way | Server time in all | Longest server block | Seen by the client | Worst client frame |
|---|---|---|---|---|
| all at once | 0.016 s | **15.7 ms** | done after 0.17 s | 18.6 ms |
| one chunk a frame | 0.066 s | 3.7 ms | done after 0.20 s | 18.5 ms |
| rising in 12 steps | 0.80 s | 5.5 ms | 11 to 12 steps, done after 0.90 s | 18.9 ms |

No client frame was over 20 ms. Use the rising way: the land really moves. Not tried: somebody standing on the changing ground.

## F. Speed
Flights of 23 s over the 4,096 world, 40 studs above the ground:

| Speed (studs a second) | 60 | 100 | 160 | 320 |
|---|---|---|---|---|
| Frames with ground missing, at 0, 128, 256, 512, 768 and 1,000 studs ahead | 0 | 0 | 0 | 0 |
| Frames paused by streaming | 0 | 0 | 0 | 0 |
| Worst frame | 23.2 ms | 22.8 ms | 22.8 ms | 22.9 ms |

The ground always came in time, but without a network. From the file size, 160 studs a second needs about 40 KB a second of ground (estimate). Studio's own receive counter showed under 8 Kbps and clearly leaves terrain out.

## What failed or stayed open
- **Expanded Terrain** (smaller files, better streaming, says Roblox) was not tried: scripts cannot set it, only the Properties window.
- **Slow network** was not tried: Studio's simulator has delay and loss but no speed limit, and its settings stay on for every Studio on this PC.
- Once the 3D view of the full place went white, in Edit and in Play, after grass was switched on. Grass alone did not do it in a fresh Studio. Cause unknown.
- My level tests changed Studio's saved graphics level on this PC from 10 to 2, for about 20 minutes. It is back at 10, checked in a fresh Studio. The life numbers taken meanwhile were thrown away and measured again.

## Only a real phone or server can tell
Which level a weak phone picks and so how far it sees; frame time and heat with 400,000 to 650,000 triangles; memory of the client alone; ground arriving over a mobile network at 100 and 160 studs a second; start time on a Roblox server, whose processor is probably slower than this one (guess); 20 players in 20 places.
