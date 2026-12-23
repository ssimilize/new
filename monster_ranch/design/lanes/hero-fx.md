# Lane `hero-fx`: auras, trails, footsteps, entrances and awakenings

Read `design/lanes/README.md`, `design/HERO.md` (sections 6 and 7) and **`design/lanes/hero-pieces.md`** first. Model Opus 5.6, effort xhigh. The research says it plainly: a rare aura with a scene of its own that others see is what players chase most.

**Yours:** system `systems/hero_fx/**` (new; `system.json` like `systems/hero`), scenes in `systems/hero_fx/preview/`.

1. **Read** `core/client/Hero/{Kit,Awaken,Shade}.luau`, `systems/hero/src/shared/Wear/{aura,awakening}/starstorm.luau`, `packages/Wear/Brush.luau`, `core/client/Stage/README.md`, `design/engine-facts.md` (Neon, particles, what pictures do in the engine), `content/Trails.luau`.
2. **Every aura tells a small story**, it is not a coloured fog: two koi that circle and leap over the head; paper cranes that fold themselves and fly off; a clock on the ground whose hands race when one runs; ink drops that grow into a cat; a tiny thunderstorm that follows and
   pats its owner; petals that become a dragon for one second; stars that write a word; the shadow that waves late; slices of bread that fall from the sky. Drawn shapes with a dark rim (`kit:Picture`, meshes), few and large, instead of hundreds of dots.
3. **The aura, entrance and awakening of the first twelve sets**, each from the idea of the set (`design/hero/sets.json`): the shadow cat wakes up, stretches until it fills the sky, yawns and puts its crown on the hero; the tin toy is wound up until it bursts into confetti; the toaster goes "ping".
   An awakening is a scene of 6 to 8 s with a beginning, a breath and one picture at its height that could be the picture of the ad (`design/HERO.md`, section 7), a version of 1.6 s in flight that never hides the way, and a cheap one for the others.
   At its height the hero is the brightest and largest thing in the picture, never pale before a pale sky.
4. **Trails** for the flight (thirty): what one leaves behind is a drawing in the sky: rainbow ribbon, notes that play, paint strokes, stitches that sew the clouds together, a zip that opens the sky, footprints of a cat, bubbles, train tracks, spilled tea.
   **Footsteps** (twenty): flowers, puddles, piano keys that light up, tiny houses that duck. **Entrances** (sixteen): how one appears at the ranch or the seesaw: out of an egg, a letter, a falling anvil that turns out to be of foam.
5. Budgets are hard: own hero 150 living particles, others 40, one light without shadow, two trails, one beam at rest; three quality levels; ten seconds after an effect ends nothing of it is left. A spec proves it for every piece.
6. Neon burns out in the engine: what must be read has a solid body and only a thin rim that shines (`Craft.Glow.colour`). No fast flicker (three flashes a second at most), and everything is calm when the player has switched off strong effects.

Judge them as strips of eight pictures and as short films (`python tools/shot.py <scene> --strip 8 --gif`), on day and night, before a light and a dark world.

Done: twelve auras, twelve entrances, eight awakenings, fifteen trails, ten footsteps; all passed by the lead; README with the table. Then the rest.
