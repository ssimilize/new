# Lane land: running note

Newest state on top, true at 2026-12-24 18:25Z (session 26aa4aa2).

- **The weekly thing of Toon is written** (`shared/Dog`, `client/Hound`, `server/Lost`): three times on one day a week the dog gets up for twelve minutes, 63 studs, a roof over the middle of the land; under him lies what was lost (rows with `lost`), then he turns round three times. 27 pure specs green, the one with the kernel waits in the queue, no picture yet. Riders are carried up; carrying them round needs a word of body (`Mount:Frames` with a ground of its own). Whoever has something on his back: `Land:Hound()`.
- **First release:** Toon, Plush and Jelly are open, the other six lie folded: `Lands.open(id)` (`content/Lands`), also `Land:Open(id)`. A folded land has no things and no spots; at its border lies a striped hem 53 high with a needle, a thread and a button at each gate, behind it cloud (`shared/Fold`). One may climb the hem; the cloud throws everybody back (`Mount:Fling`). All nine for specs, tools and pictures: `Lands.choose()`, then `Ground.Forget()`; `view.py --all`.
- **Cost, counted without Studio:** from Toon's saddle 1,055 things and 770,000 triangles at middle quality, about half of what nine open lands cost. Terrain is made only 330 studs deep into the cloud.
- **Twelve kinds with a golden rim** in each open land: `shared/Twelve`, `Land:Rim(recipe)`. All of them stand there and can be sized. Nobody draws a rim on all of them yet (big has one line for the thing under the finger).
- **New for Plush:** `plush/rope`, `rope_end`, `cord_lace`, `cord_thread`, `cord_ring`, `button_pond`. **For Toon:** water in the lake's four toes, a mown strip of 6 studs along roads and at mouse holes, the crow's bed sheet, more lamps at night.
- **For others:** `Land:Roof(id, room)` (no rain and no tufts indoors), `Land:RegisterTide("lagoon", clock)` and `Land:Water(x, z)` (the lagoon can run dry for the Long Breath; written, 23 pure specs green, not seen).
- **Horizons:** from the roads of the three open lands 99 to 100 % of all directions have something large in them (`tools/skyline`); where the map ends giants look in out of the clouds and the sea (`GIANTS` in `shared/Things`).
- **On a horse** something new comes every 5 seconds on nearly every road (`tools/ride`); Toon's path inside the lake has one stretch of 7.
- **Beds for walking ranches:** `Lands.BEDS`, four in Plush and in Jelly. Closed lands: Painted three, Clay two, the others four.
- **Seen in pictures and judged good:** hem with needle and thread, village by night with lit windows, Plush between the giant's feet, Jelly's bay, the tug over the button pond. **Not seen in Studio yet:** drawn ground, softer greens, hem, cloud, toes, mown strip, train, bridge, presents, storm.
- **Missing, for later lands:** Moon threads, needle, safe; Film piano crane, washing lines, signal posts, rails; Foil railing, claw, mirrors, benches, fans, pump; Clay press slab, portcullis, pot doors.
- **Waiting for:** stuff's baths (Plush and Jelly stand, Toon's is being mended), a seat on engine's bus.
- **Next:** judge the rest of the pictures (Toon, Plush, Jelly, borders, the standing dog), then the bus.
