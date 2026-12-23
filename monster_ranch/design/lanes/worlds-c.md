Read `design/lanes/README.md` first; it wins where this page says something else (you commit your own files, you may use helpers).

# Lane `worlds-c`: Foil Fair and Painted Forest

Model Opus 5.6, effort high: one world of light and noise, one of silence and colour.

**Yours:** `systems/world_foil/**`, `systems/world_painted/**` (new), `Painters/{foil,painted}.luau`.

- **Foil Fair** (hazard: balloons). A fair at night made of foil and light: a big wheel whose cabins are pets, a roller coaster the flyer rides for four beats, a parade float that sings, a mirror ball that throws spots over everything, balloon animals that squeak and fly off when they are touched, a cannon with confetti, prize hooks from above. Sky: searchlights,
  garlands of light, fireworks on the beat, the outline of a far fair.
- **Painted Forest** (hazard: blots). The world paints itself in front of the flyer, stroke by stroke, and dries behind. A brush as long as a church draws the next hill; a gold frame: whoever flies through comes out in another season; paper birds, a deer whose antlers are branches in blossom, fireflies that write a word, a lake that shows the picture upside down in another style. Sky:
  thousands of strokes along a swirl, hills of strokes.

**How a world is made.** Follow `systems/world_toon/README.md`, section "How to build the next world"; limits in `design/CLIENTS.md` section 7. For each of your worlds, in this order:
1. **The sky**: `core/client/Stage/Sky/Painters/<id>.luau`, painted in code on a long canvas in degrees (`Canvas.luau`, `Brushes.luau`; examples `Painters/toon.luau`, `Painters/moon.luau`; the suns with faces exist in `Suns.luau`). Look at it with `python tools/sky.py <id>` (panorama and views).
   It carries half of the picture: a child must name the world from the sky alone.
2. **The props** as recipes in `systems/world_<id>/src/shared/Kit/*.luau` in the craft of the world (`packages/Craft/README.md`): items first (star, ring, glow, hazard, nest, weather cell), then ground, tower, islands, ceiling, folk. At least 40 recipes a world, at least ten of them living things with faces.
3. **The place**: tower, near islands, far ring, ceiling, folk that notice the flyer, three moments a world, each with a size you feel (100 studs). `src/client/{init,Place,Ceiling,Moments}.luau`.
4. **The rule of the world**: what its hazard does and what makes flying here different, seen and heard; if the flight needs a new hook for it, write the exact change into `design/lanes/requests/<lane>.md`.
5. Five pictures judge it: from its foot, the climb (camera 50 degrees up: undersides), the ceiling two seconds before the bang, the dive, one moment. Then `gallery` with every prop.
Lead's notes on the craft of each world are a start, not a border: find the thing nobody expects.

Then: three more moments for each of your worlds, chosen by the flight's seed.
