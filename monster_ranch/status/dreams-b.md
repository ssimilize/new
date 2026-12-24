# Lane dreams-b: running note

Newest last. A session that takes this lane over reads the tail first.

- 2026-12-23T13:32:50Z doing: dreams-b: Neon Stage microphone, then the singer (five points)
- 2026-12-23T14:32:16Z doing: dreams-b: Neon Stage singer and roof built, kit 59,458/60,000, waiting for its three specs, then commit, pictures, stranger. Comic City built (city, moments, lid), kit 59,688/60,000, way spec green before the lid came, all three specs queued. Both rows still ready=false. Nothing of world_comic or the new neon files is committed yet.
- 2026-12-23T15:03:21Z doing: dreams-b: both worlds committed (Neon Stage 7891af2, Comic City abb7ad3), both rows still ready=false. Neon pictures and two strangers done, its list mended. Specs way/client/sight wait in the test queue for the last changes. | next: Comic City: climb picture with the lower bubble, stranger's look, mend; read the specs of both worlds; then ready=true in their two rows of content/Dreams.luau
- 2026-12-23T15:24:01Z doing: dreams-b: DONE. Neon Stage (7891af2) and Comic City (abb7ad3, 537de46) stand, switched on in b777648. way, client, sight green for both; Laws, Dreams, CoreLoop, client_dream 36/36 with three dreams in the rotation. | next: Nothing open in this lane. Known: es/pt lines of both worlds were written without a native reader; crowd heads of Neon Stage repeat (triangle budget); never seen in Studio or on a phone.
- 2026-12-23T16:56:14Z doing: dreams-b: DONE. Temple of the Winds stands and is switched on (f92b3b07, e4f2c229, and the commit after them), passed by the lead; 59,888 of 60,000 triangles; way, client, sight, flash, Laws, Dreams, CoreLoop, client_dream green; flashes 3 a second up and home. Wishes on the lane page all done. | next: Nothing open. Known: core/Kit 'works in bites' measures real time and fails or times out on a busy PC; temple has 112 triangles left; es/pt without a native reader; never seen in Studio or on a phone; strangers judged stills only.
- 2026-12-23T17:45:30Z doing: dreams-b: Lost Halls (world_halls), design page first | next: sky, models, land, moments, specs, poster
- 2026-12-23T18:19:00Z doing: dreams-b: Lost Halls (world_halls) stands: climb, way home, sky, specs green, 53,128 triangles; ready = false until the lead has judged poster, climb and way home | next: lead's verdict, then ready = true; after it Sugar Kingdom (sugar), Toy Room (toys), Dragon Castles (castle) are free
- 2026-12-24T04:10:19Z doing: dreams-b fresh session: switching Lost Halls on, then the next dream world
- 2026-12-24T04:17:46Z doing: dreams-b: Lost Halls on; building Dragon Castles (systems/world_castle, painter castle.luau)

## 2026-12-24, 11:50Z: where the nine new worlds stand (read this first)

All nine are built and committed, all `ready = false`: castle, toys, sugar, mecha, pirate, pixel, meadow, academy, deep. Every dream world, old and
new, now has thin copies for far away (`packages/Far.luau`, `packages/Shape/Thin.luau`; explained in `design/DREAMS.md`, "Weight."): at most 80,000
triangles in one picture (spec `crowd`), before that up to 250,902.
Green after the last change: way, client, crowd of castle, pixel, pirate, meadow; way and client of mecha; client of toys and sugar; crowd of all 15;
`core/tests/Kit` 12 of 12. Changed after its last test: only the posters named below.

Seen by strangers (none found anything copied): sugar 7/10 (once), castle 7/10 (twice), toys 7/10 (twice), pixel 6/10 (twice; the boss was
enlarged afterwards, a third look is worth it). Not seen by any stranger: mecha, pirate, meadow, academy, deep.
The lead has not judged any of the nine yet.

Next steps, in this order:
1. Draw anew: poster of sugar, pirate, meadow, mecha, academy, deep (the hero now looks at the giant with open eyes, `Face("open")`, `LookAt`);
   climb of pirate (kraken comes from outside and above, water spout ends below him), meadow (sheep larger, his face in the picture while he
   rolls), pixel (pads below the boss's face), toys (one shout moved), academy, deep; way home of mecha, pirate, meadow, academy, deep.
   Castle poster and climb are drawn but nobody has looked at them: does "TOASTY!" read large now, are the three marshmallows clear?
   `python tools/shot.py world_<id>/climb --strip 4 --size 800x450`, then `python tools/look.py <strip>`; never two at once.
2. Judge them yourself, mend, then a fresh stranger for pixel and sugar, two for each of mecha, pirate, meadow, academy, deep
   (`yard-verifier`, sonnet, high, at most two at once; it sees only poster, way up, way home and answers what it reminds them of).
3. Copy the pictures as `<id>_{poster,climb,way_home}.jpg` into the notes folder of the lead (castle_* and toys_* there are old) and tell the lead,
   world by world. `ready = true` only after the lead's yes.
4. Specs `sight` and `flash` of all nine, and the measured flashes (`tools/flashes.py`, at most 3 a second) into each README.

Known: es/pt without a native reader; never seen in Studio or on a phone.
- 2026-12-24T11:46:05Z doing: dreams-b: all nine new dream worlds built and committed, ready=false; paused for the weekly limit; next step stands at the end of status/dreams-b.md
