Read `design/lanes/README.md` first; it wins where this page says something else (you commit your own files, you may use helpers).

# Lane `worlds-e`: the Moon, the Deep Sky and Star Birth

Model Opus 5.6, effort high: the end of the way is the promise that pulls everybody up.

**Yours:** `systems/world_moon/**` (new), `systems/starbirth/**` (server and client; folder exists, empty), `Painters/moon.luau` (exists, improve it) and the Deep Sky looks (`Looks.deep`).

- **The Moon** (hazard: meteors). Slow jumps, long shadows, the ranch as a small light far below. A bakery where moon hares pull the Moon out of the oven, a station made of toys, craters with somebody in them, a flag with the player's own pet on it, star lamps, a telescope that looks back, the dark side.
- **The Deep Sky**: the zones above the Moon borrow the art of the nine worlds under eight sky rules (bible: `fathom ask "sky rules"`). Give each rule its own sign, light and feeling, so that zone 14 is not zone 5 with other colours.
- **Star Birth** (system `starbirth`, bible entry in `design/fathom/systems.json`): a giant of 100 t leaves over the seesaw's light end into the night and becomes a constellation; a kitten comes home who eats four times as well. Write contract, rules, server, client, specs. It is a goodbye that is a gift: no loss, no regret, the most beautiful two minutes of the game;
  the constellation stays over the ranch for good and everybody can see it. Lane `effects` builds the finale (`Moments`), you play it.

**How a world is made.** Follow `systems/world_toon/README.md`, section "How to build the next world"; limits in `design/CLIENTS.md` section 7. For each of your worlds, in this order:
1. **The sky**: `core/client/Stage/Sky/Painters/<id>.luau`, painted in code on a long canvas in degrees (`Canvas.luau`, `Brushes.luau`; examples `Painters/toon.luau`, `Painters/moon.luau`; the suns with faces exist in `Suns.luau`). Look at it with `python tools/sky.py <id>` (panorama and views).
   It carries half of the picture: a child must name the world from the sky alone.
2. **The props** as recipes in `systems/world_<id>/src/shared/Kit/*.luau` in the craft of the world (`packages/Craft/README.md`): items first (star, ring, glow, hazard, nest, weather cell), then ground, tower, islands, ceiling, folk. At least 40 recipes a world, at least ten of them living things with faces.
3. **The place**: tower, near islands, far ring, ceiling, folk that notice the flyer, three moments a world, each with a size you feel (100 studs). `src/client/{init,Place,Ceiling,Moments}.luau`.
4. **The rule of the world**: what its hazard does and what makes flying here different, seen and heard; if the flight needs a new hook for it, write the exact change into `design/lanes/requests/<lane>.md`.
5. Five pictures judge it: from its foot, the climb (camera 50 degrees up: undersides), the ceiling two seconds before the bang, the dive, one moment. Then `gallery` with every prop.
Lead's notes on the craft of each world are a start, not a border: find the thing nobody expects.

Then: the medals of the zones (`Tower` screen, with lane `worlds-a`), star pictures of all 36 lines, visitors under each other's sky.
