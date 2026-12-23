# Lane `hero-hair`: hair, face and everything on the head

Read `design/lanes/README.md`, `design/HERO.md` and **`design/lanes/hero-pieces.md`** first. Model Opus 5.6, effort xhigh: the head is what everybody looks at.

**Yours:** system `systems/hero_hair/**` (new; `system.json` like `systems/hero`), scenes in `systems/hero_hair/preview/`, sheets in `art/hero/{hair,head,face}/`.

1. **Read** `packages/Wear/{Hair,Lock,Head,Face,Brush,Patch,Loft}.luau`, `systems/hero/src/shared/Wear/hair/{spark,starfall}.luau`, `.../halo/starcrown.luau`.
2. **Front and back can be mixed.** One file is one hairstyle, but it is made of two halves with the same parting line: `front` (fringe and the locks before the ears) and `back` (cap, crown, nape, tails). A look may take the front of one and the back of another,
   so twenty styles are four hundred. Agree with `hero` how the look says it (its `Wear.dress`), rebuild `spark` and `starfall` that way, and let a spec put every front with every back: no gap, no bald spot, nothing over the eyes.
3. **The heads of the first twelve sets**: hair, ears, horns, crown, halo, hat, helmet, glasses or mask as the sheet shows them. Hair first, it carries the set.
4. **Then hair that everybody wants**: very long twin tails with rings (a first sheet: `build/concepts/hair/moontails_1.png`; the white band in it is the light ring, painted too literally), high ponytail, bob with braid, wolf cut, long with colour gradient,
   double buns, straight cut with full fringe, big fluffy with cat ears, two long braids, side shave, afro puff, big curls, locs, floating energy hair, hair of water, of clouds, of flame, of stars. Hair for every child: curls, coils and braids get as much love as spikes.
5. **Faces as rows**: 28 eyes (round, sleepy, cat, proud, droopy, sparkling ...), 20 pupils (star, heart, cross, ring, flame, clock, spiral, slit, flower ...), brows, mouths, marks, make-up: painted by `Face`, all looks of each (blink, joy, sad, power ...).
   Show them in one picture of 28 heads and throw out every face that is not lovely.
6. Hair lives: long tails swing in the flight and stream in the dive, springs come to rest, the awakening lifts every style (`w.awake`) and lets it burn upwards.

Done: the heads of twelve sets, twenty hairstyles that mix, the faces; all passed by the lead; README with the table. Then the rest of the sets, then hats and glasses for the joy of it.
