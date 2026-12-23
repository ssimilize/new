Read `design/lanes/README.md` first; it wins where this page says something else. Then `design/HERO.md`: the design and the contract. Your page is this one.

# Lane `hero`: the player's own character, the foundation and the creator

Model Opus 5.6, effort xhigh: hundreds of pieces will be cut to this one figure, and it is the picture of the ad.

**Yours:** `packages/Wear/**` (new), `core/client/Hero/**` (new), `systems/hero/**` (new), `design/HERO.md` (keep it true), your scenes in `systems/hero/preview/` and `core/tests/scenes/hero_*`.
Not yours: `systems/decor`, toys, food, shop, season (lane `props`; its wardrobe point moved to you), pets (`Critters`), the flight (lane `effects`), the ranch (lane `ranch`), `together`.

## First: one hero that is really good (no second set before that)

1. Read: `packages/Shape/{init,Build,Surface,Form,Finish,Normals,Colour}.luau`, `packages/Craft/{Bake,Recipes,Glow}.luau`, `core/client/Critters/{Shapes,Puppet,Meshes}.luau` (how pets become skinned meshes), `systems/flight/src/client/World/{Doll,Flyer}.luau`, `scripts/lib/scene_dump.luau` and
   `tools/snapshot/README.md` (the picture tool draws skinned meshes, vertex colours and pictures), `design/engine-facts.md`. Look at `build/shots/critters_puppet_wear/critters_puppet_wear.png`: that is the bar.
2. `packages/Wear`: skeleton with the measures of the figure, bindings (`bone`, `limb`, `chain`), weights (four bones at most), fuse by finish, channels, ink hull with the same weights, hard two-tone shading, fill in chunks. Pure Luau, runs headless, with a spec.
3. Body and head. The head is the hardest and the most important piece: round, soft, a chin, cheeks, the face painted as one picture with ten looks. Then two hairs (one short and spiky, one long with a tail that swings), one outfit from section 11's first twelve, one pair of wings, one aura, one awakening.
4. Scenes: turntable (front, three-quarter, side, back, from below), all looks of the face close up, ten poses, one flight, the awakening as a strip, and a **256 px test**. Open every picture yourself and write down what is ugly: gaps at joints, poking parts, facets, muddy tones, thin or uneven ink, bald spots,
   dead eyes. At least six rounds on the head, four on everything else. Then let a `yard-verifier` (sonnet, high) that has not seen it before judge it beside the thunder cat, and mend what it finds.
5. Tell the lead when it stands (`SendMessage` to `local_826babd0-cb84-4b34-ae75-0c2f7a5f909d`), with the three pictures. What only Studio can answer goes to the lead as exact lines of code to run: bones after a server bake that replicates, time of `SetVertexBones` for 9,000 vertices, the hero in the real light.

## Then

6. Freeze the measures; the spec that walks all pieces; one template file per slot with comments; one page for each further lane in `design/lanes/` (`hero-hair`, `hero-wear`, `hero-wings`, `hero-skins`): the lead starts them. Do not wait for them.
7. The hero in the game: ranch, seesaw, flight, landing, opening, together. The places that read the player's character keep working (the invisible Roblox character stays the body for walking and the camera). Changes in other lanes' files: write the exact lines into `design/lanes/requests/hero.md` and `yard msg` the owner of the file.
8. System `hero`: look code, save, ownership, checks, what others see; the studio screen (section 8), the book, wishes, parcels (section 9). Rules spec, server spec with the laziest cheat, client spec through the interface, three languages, 568x320.
9. Awakenings, entrances, effects of whole sets, photo page.

**Helpers:** up to three at a time, each with a folder of its own and a finished piece as example; model and effort stated: `yard-builder-hard` (opus, high) for pieces and effects, `yard-builder` (sonnet, high) for screens and rows, `yard-verifier` (sonnet, high) for judging.
You look at every picture of theirs yourself before it counts.

Notes for whoever goes on: keep `status/hero.md` true (`yard checkin`), commit after every step.
