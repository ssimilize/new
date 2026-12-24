# Gate of a land: Jelly Lagoon (checked 2026-12-24 18:01, HEAD 8e88e486). Verdict: FAIL (0 yes, 8 partly, 2 no)

Gate: design/wild/BUILD.md 6, "all seen in play". Nothing of Jelly has been played (status/games.md, status/tools.md 1 and 9).
No claim of "passed" was found. No test, picture or Studio run was started (queue full); results below are old logs in build/line.

| # | Point | Result | Proof | Missing | Lane |
|---|---|---|---|---|---|
| 1 | Ground, landmarks, things like the page: 4 sizes, day, night, seam, middle: ten pictures | **NO** | land/src/shared/Rows/jelly.luau (all places laid); build/shots/land_fold/land_fold-05.png, story-bay strip | None of the ten judged pictures. No night, no seam, no four sizes. Face unreadable from the ring; bears opaque lilac | land, tools, lead |
| 2 | The beat works in 3 places, every size, fun 5 min | partly | jelly/src/shared/Bounce.luau (all jelly/ things but hard ones), client/init.luau LIFTS per size; steps, harp, sock; rules 20/20 (tools/135350) | Never played. Last client log 0 of 5 (tools/133811); commit 15b626c5 says green later, no log. No picture of a bounce | tools |
| 3 | Law can be ridden; bath gives it 2 min | partly | Bouncer.luau (Mount:Fling); content/Stuffs.luau jelly move "bounce", BATH=120; mount/src/server/init.luau ~563; mount.spec:690 not among the fails | Not seen. Bathed bounce (Motion) together with the lagoon's Bouncer has no spec | stuff, tools |
| 4 | Four families, four floors, own scenes; met, fought, held, befriended | partly | wild/src/shared/Habits.luau:101-160 (wave, waltz, eight, audience); Herds.luau:24-36 (66, kitten to hill); ring server 25/0; jelly bodies build/stuffsheet/ink-plush-jelly_2_3.png | No picture of a herd in the lagoon. wild server 18/4 (wild/154719), mended per status, not rerun | wild |
| 5 | Three champions, three Hills, camp | partly | folk/src/shared/Cast.luau:171-216 (Moo, Custard, Pulpino); habits 8/0, camps 8/0; hills Config.luau:393,439,480; client_g_jelly_1..3 green; hills-pairs strip | Never seen in the land (champions only on a bare test floor). Burble's own Hollow is uncommitted. No hill fight seen (status/ring.md 9) | folk, hills, ring |
| 6 | The Baron, first sign to lasting change; 11 hearts | partly | story/src/server/Jelly.luau, client/Bay.luau, story-bay strip; content/Hearts.luau = 14, sewn by story, tasks/server:314-340, folk:392, hills:237, friends, dreams | No run log for story/tests/jelly.spec or phone_bay. No whale ferry; bay not bouncy; page's 90 s dance absent | story |
| 7 | Six activities in Jelly dress + one only there; kitten floor; footprint | partly | tasks/src/shared/Config.luau:609- (19 kinds, 24 places, 6 holes); only here: piano, sock, sugar, fish, Under the Bell; story/client/Pond.luau | Dress = stuff recolour plus a few own shapes. No Jelly activity filmed (tasks/preview/jelly never shot); footprint, piano, sock never pictured | games, story, tools |
| 8 | Weather, night, weekly, music day and night | partly | land/src/shared/Air.luau:30; jelly Clock.breath + content/Wonders.luau:49; core/client/Stage/Songs/jelly.luau (Sky.luau:233), Rooms.luau:479 | Night is the common sky plus cane lamps: no shine from below, medusas do not rise. No ear has heard it. Only sugar drizzle changes play | land, sound, tools |
| 9 | Evening bot, 45 min there | **NO** | scripts/evening.luau plays the first evening; no Jelly run in previews/reports | A bot run that stays in Jelly 45 minutes and measures "new every 2 min" and "three things that pull" | start, lead |
| 10 | Budget: things, wild ones, heap, triangles | **NO** (unmeasured) | jelly/system.json asks 2 MB, 120 instances. My count of Rows: about 408 things, 280k triangles (5 recipes not in build/labs/tris.txt) | No census in Jelly of things in view, wild ones, heap, triangles; yard check not run | engine, land |

## The ten most valuable missing things (by how much a player notices)

1. The face. From the ring road Medusa is a smooth pink cushion; "a ring with a face in it" is not there. No lids, no squint (bell_lids unused). land Rows/jelly.luau (bell), jelly/src/client/Show.luau. half a day
2. Light through jelly on the land: bears look like lilac plaster, whale and bay like plastic, though jelly monsters are lovely. Recipes in world_jelly Kit (materials). a day
3. Whale Bay as a picture: flat beige floor with flat stars, jagged white foam shards, no tub to be made out in "a sea in a tub", ring bubbles fill the screen. story/src/client/Bay.luau and its Kit. half a day
4. A night of its own: lagoon lit from below, medusas rising to y 12-60, lamps over water. jelly/src/client/Show.luau, Rows/jelly.luau. half a day
5. The bay after the win: ride into the whale, twelve ribs, out at the back; bounce on the full bay (Place.water ends 300 out, the bay is at 505, so it counts as ground). story Bay.luau, jelly/src/shared/Place.luau. a day
6. Landmarks that only stand: pudding never glad (no spoon push), eight bears throw nobody, octopus juggles nothing, no kittens of light in the canes. new files in systems/jelly/src/client. a day
7. Burble's Hollow (the friend's inside): commit hills/src/client/Burble.luau and `g_jelly_1 = Deep` in Hollow.luau, run tests/deep.spec; its deep/* names clash with world_deep and redden client specs. small
8. Proof that the beat is fun: green client_jelly, client_lift, client_sugar, hiccups (last log 3 of 7, tools/140202, fixed since, no log), then five minutes in Studio and a film. half a day
9. Weather you can see in play: rainbow makes the footprint sing (story/client/Pond.luau), thunder brings Tempestrays from the sea (wild/server/Scenes.luau). half a day
10. Long Breath surprise: cups and road lie there, but no old Gulperlings asleep in shells, nothing new "since last week". jelly/src/shared/Kit.luau, Rows/jelly.luau. small

## Findings for the gate keeper, most serious first
- Not one point is "seen in play". Reproduce: previews/film holds no Jelly film; status/games.md "Nothing has been played in Studio yet".
- jelly/lagoon, the only scene that shows the face, was still waiting at 18:01 (build/line/tools/174418): build/shots/jelly-lagoon is empty; land's jelly_a view gave up after 420 s (land/153952).
- systems/jelly/README.md "Nothing has been seen" still holds for everything that system draws.

## Not checked, and why
- Play, feel, sound, frame rate, heap: no Studio, no runs. Specs newer than the logs may be green; I saw no log.
- story-bay shows the land through a test floor, land_fold is from 13:08: later changes are not in them. world_jelly pictures are the old sky world and prove nothing about this land.

## Three sentences
Best: the three Hills, above all Burble, a clear jelly axolotl with a whole sea inside, and the jelly coats of the monsters; the page's idea of crafted things one wants to touch is real there.
Weakest: the land itself, where the face cannot be read, the light does not pass through anything, and there is no night, no run of an evening and no measurement.
A child today would say "there is a giant see-through pet that wakes up, and a whale with no water", and would not yet say "the ground is a face that throws you into the sky".
