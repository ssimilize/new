Read `design/lanes/README.md` first; it wins where this page says something else (you commit your own files, you may use helpers).

# Lane `worlds-a`: the sky stack, Toon Meadows finished, Jelly Lagoon

Model Opus 5.6, effort high: the first two worlds are what every new player sees, and seven other packs copy them.

**Yours:** `systems/worlds/**`, `core/client/World/Stack/**`, `systems/world_toon/**`, `systems/world_jelly/**` (new), `Painters/jelly.luau`.

1. **First, quickly: finish the pattern.** The builder of the Stack and of Toon Meadows was stopped by a usage limit during its last check. Run `-- worlds world_toon Stack`, draw `world_toon/{home,climb,dive,items,gallery}` and `worlds/{tower,plain}`, mend what is broken, make sure the README section "How to build the
   next world" is true (four other lanes start from it right now), commit. Weak in the pictures: the ground between the ranches is an empty green plane and the hills are plain domes: Toon Meadows needs flowers, paths, streams, fields, a village, folk, things in the distance that move.
2. **Jelly Lagoon.** Everything wobbles on the beat. Jelly walls that throw the flyer into a line of stars; a tower of jelly moulds with things trapped inside (a sleeping fish, a sock, a grand piano that still plays); a whale of jelly that swallows the flyer for three seconds: gold light, bones like a harp; gummy
   bears that hold hands; syrup falls; bubbles with little rooms in them. Sky: a curtain of goo with shining drips from above, bubbles with highlights, a glossy sea.
3. The `Tower` screen: the whole tower as one tall picture, nine floors in their crafts, records, friends' marks.

**How a world is made.** Follow `systems/world_toon/README.md`, section "How to build the next world"; limits in `design/CLIENTS.md` section 7. For each of your worlds, in this order:
1. **The sky**: `core/client/Stage/Sky/Painters/<id>.luau`, painted in code on a long canvas in degrees (`Canvas.luau`, `Brushes.luau`; examples `Painters/toon.luau`, `Painters/moon.luau`; the suns with faces exist in `Suns.luau`). Look at it with `python tools/sky.py <id>` (panorama and views).
   It carries half of the picture: a child must name the world from the sky alone.
2. **The props** as recipes in `systems/world_<id>/src/shared/Kit/*.luau` in the craft of the world (`packages/Craft/README.md`): items first (star, ring, glow, hazard, nest, weather cell), then ground, tower, islands, ceiling, folk. At least 40 recipes a world, at least ten of them living things with faces.
3. **The place**: tower, near islands, far ring, ceiling, folk that notice the flyer, three moments a world, each with a size you feel (100 studs). `src/client/{init,Place,Ceiling,Moments}.luau`.
4. **The rule of the world**: what its hazard does and what makes flying here different, seen and heard; if the flight needs a new hook for it, write the exact change into `design/lanes/requests/<lane>.md`.
5. Five pictures judge it: from its foot, the climb (camera 50 degrees up: undersides), the ceiling two seconds before the bang, the dive, one moment. Then `gallery` with every prop.
Lead's notes on the craft of each world are a start, not a border: find the thing nobody expects.

Then: a second set of three moments for Toon and Jelly, chosen by the flight's seed, so the tenth flight still shows something new.
