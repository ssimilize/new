Read `design/lanes/README.md` first; it wins where this page says something else (you commit your own files, you may use helpers).

# Lane `worlds-d`: Film City and Fluff Peaks

Model Opus 5.6, effort high: the two strongest contrasts of the tower: ink black and feather white.

**Yours:** `systems/world_film/**`, `systems/world_fluff/**` (new), `Painters/{film,fluff}.luau`.

- **Film City** (hazard: the film skips). An old cartoon in black and white, only the player, the pets and the stars have colour. Houses that dance with rubber arms, a piano that falls and is played by whoever it lands on, a train that chases its own smoke, a title card for every moment ("MEANWHILE..."), the round iris that closes on the flyer and opens on the bang, scratches, a projector whose
  beam is the way. Outlines on black shapes are light, never lost. Sky: rings of a title card, art deco rays, skyline, stars on strings.
- **Fluff Peaks** (hazard: puffs). Fur hills that breathe; sleeping cloud beasts as large as towns: fly past the ear and it twitches, past the nose and she sneezes the flyer 100 m higher; sheep that count each other; feather rain, a pillow fight between two mountains, a comb as big as a bridge draws a pattern. Sky: soft banks with gold rims, sleeping animals, feather cirrus.

**How a world is made.** Follow `systems/world_toon/README.md`, section "How to build the next world"; limits in `design/CLIENTS.md` section 7. For each of your worlds, in this order:
1. **The sky**: `core/client/Stage/Sky/Painters/<id>.luau`, painted in code on a long canvas in degrees (`Canvas.luau`, `Brushes.luau`; examples `Painters/toon.luau`, `Painters/moon.luau`; the suns with faces exist in `Suns.luau`). Look at it with `python tools/sky.py <id>` (panorama and views).
   It carries half of the picture: a child must name the world from the sky alone.
2. **The props** as recipes in `systems/world_<id>/src/shared/Kit/*.luau` in the craft of the world (`packages/Craft/README.md`): items first (star, ring, glow, hazard, nest, weather cell), then ground, tower, islands, ceiling, folk. At least 40 recipes a world, at least ten of them living things with faces.
3. **The place**: tower, near islands, far ring, ceiling, folk that notice the flyer, three moments a world, each with a size you feel (100 studs). `src/client/{init,Place,Ceiling,Moments}.luau`.
4. **The rule of the world**: what its hazard does and what makes flying here different, seen and heard; if the flight needs a new hook for it, write the exact change into `design/lanes/requests/<lane>.md`.
5. Five pictures judge it: from its foot, the climb (camera 50 degrees up: undersides), the ceiling two seconds before the bang, the dive, one moment. Then `gallery` with every prop.
Lead's notes on the craft of each world are a start, not a border: find the thing nobody expects.

Then: three more moments for each of your worlds, chosen by the flight's seed.
