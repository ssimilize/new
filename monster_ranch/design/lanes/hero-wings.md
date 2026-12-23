# Lane `hero-wings`: wings, tails, capes and what one carries on the back

Read `design/lanes/README.md`, `design/HERO.md` and **`design/lanes/hero-pieces.md`** first. Model Opus 5.6, effort xhigh: the whole flight is seen from behind and below, so this is the largest part of every picture of the game.

**Yours:** system `systems/hero_wings/**` (new; `system.json` like `systems/hero`), scenes in `systems/hero_wings/preview/`, sheets in `art/hero/{wings,tail,cape,pack}/`.

1. **Read** `packages/Wear/{Lock,Patch,Field,Loft,Bind,Sway,Finishes}.luau`, `systems/hero/src/shared/Wear/wings/starfeather.luau`, `.../neck/comettail.luau`, and how the flight and the awakening move wings (`core/client/Hero/init.luau`, `Awaken.luau`).
2. **Wings do something.** Each pair has a way of its own to open, to beat, to glide, to fold and to rest, as a few numbers in its file: feathers spread like a hand, pinwheels turn with the speed, sails catch the wind and flap when one turns, doors creak open, toast pops up,
   gear wheels run, crystal feathers ring one after the other. Agree with `hero` on one small contract for it (`wings.move(state, dt)` or so) and write it into `design/HERO.md`.
3. **The backs of the first twelve sets**: wings, tail, fan, cape, key, pack as the sheet shows them. A pair of dragon wings has a first sheet already: `art/hero/wings/nightdragon.jpg`.
4. **Then wings that everybody wants**: large angel, bat, butterfly (six patterns), dragonfly of glass, dragon in fire and ice, crystal shards that float, pure light, aurora, water, paper cranes, autumn leaves, clockwork, neon lines, pixel, a pair of hands,
   umbrellas, slices of melon, kites, manta ray, clouds, books, piano keys. And tails: cat, fox (one to nine), wolf, dragon, lizard, bunny puff, monkey, squirrel, demon, mermaid ribbon, comet, plug, broom.
5. Capes and scarves have real folds and swing (chains of bones), long and short, torn, feathered, of stars, with a print on the inside that one sees when it flies up.
6. From behind and below is **the** view: build a scene that shows every pair in the flight camera, gliding, beating, diving, against the sky of three worlds. A pair that disappears against the sky or hides the way of the flight is mended.

Done: the backs of twelve sets, twenty pairs of wings, ten tails, six capes; all move their own way; all passed by the lead; README with the table. Then the rest.
