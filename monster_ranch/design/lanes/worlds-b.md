Read `design/lanes/README.md` first; it wins where this page says something else (you commit your own files, you may use helpers).

# Lane `worlds-b`: Clay Canyon and Plush Hills

Model Opus 5.6, effort high: two worlds of touch: whoever sees them wants to press a finger into them.

**Yours:** `systems/world_clay/**`, `systems/world_plush/**` (new), `Painters/{clay,plush}.luau`.

- **Clay Canyon** (hazard: lumps). Thumb prints everywhere, folk move in stop motion (twelve pictures a second, "on twos"). Two giant hands shape a mountain while the flyer passes between the fingers; a face in the wall is squashed and made new; snail clouds of coiled clay; a potter's wheel as big as a town turns the whole ground; lumps are thrown by a goat
  that aims badly. Sky: coils, layered hills, thumb marks.
- **Plush Hills** (hazard: yarn). Quilt hills with dashed stitches, a zipper canyon that opens on the bang and shows stars in the stuffing, a teddy who catches the flyer in both arms, the needle that sews the way ahead, a washing machine that spins clouds, buttons as suns, a night light, a mobile of felt stars on strings, a cat asleep on the knitting.

**How a world is made.** Follow `systems/world_toon/README.md`, section "How to build the next world"; limits in `design/CLIENTS.md` section 7. For each of your worlds, in this order:
1. **The sky**: `core/client/Stage/Sky/Painters/<id>.luau`, painted in code on a long canvas in degrees (`Canvas.luau`, `Brushes.luau`; examples `Painters/toon.luau`, `Painters/moon.luau`; the suns with faces exist in `Suns.luau`). Look at it with `python tools/sky.py <id>` (panorama and views).
   It carries half of the picture: a child must name the world from the sky alone.
2. **The props** as recipes in `systems/world_<id>/src/shared/Kit/*.luau` in the craft of the world (`packages/Craft/README.md`): items first (star, ring, glow, hazard, nest, weather cell), then ground, tower, islands, ceiling, folk. At least 40 recipes a world, at least ten of them living things with faces.
3. **The place**: tower, near islands, far ring, ceiling, folk that notice the flyer, three moments a world, each with a size you feel (100 studs). `src/client/{init,Place,Ceiling,Moments}.luau`.
4. **The rule of the world**: what its hazard does and what makes flying here different, seen and heard; if the flight needs a new hook for it, write the exact change into `design/lanes/requests/<lane>.md`.
5. Five pictures judge it: from its foot, the climb (camera 50 degrees up: undersides), the ceiling two seconds before the bang, the dive, one moment. Then `gallery` with every prop.
Lead's notes on the craft of each world are a start, not a border: find the thing nobody expects.

Then: three more moments for each of your worlds, chosen by the flight's seed.
