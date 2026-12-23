# Lane `hero-wear`: tops, bottoms, shoes, gloves, scarves and what one holds

Read `design/lanes/README.md`, `design/HERO.md` (section 5b is the frozen figure) and **`design/lanes/hero-pieces.md`** first. Model Opus 5.6, effort xhigh.

**Yours:** system `systems/hero_wear/**` (new; `system.json` like `systems/hero`), scenes in `systems/hero_wear/preview/`, sheets in `art/hero/{top,bottom,shoes,gloves,neck,hand}/`.

1. **Read** the header of `packages/Wear/init.luau`, then `Cut`, `Sheet`, `Loft`, `Skin`, `Patch`, `Hand`, and the five finished pieces: `systems/hero/src/shared/Wear/{top/nova,bottom/drift,shoes/strider,gloves/spark,neck/comettail}.luau`. They are your templates: copy the one of your slot and
   change it, do not begin with an empty file.
2. **Two kinds of work, and the first is the cheap one.**
   - *A painting*: the same jacket with other rules (`Cut.split`, `Cut.line`, `Cut.ribs`). Clothes are painted pictures, so a stripe, a badge, a print, a seam costs no triangle and is crisp from near. One good cut carries ten paintings.
   - *A cut*: a new outline (coat, tunic, skirt, wide sleeves, armour, onesie). That is what one sees from afar. Every set needs its own outline in at least two of its slots, or it looks like the same doll in another colour.
3. **What makes cloth look like cloth**: thick rounded hems that stand off the body; folds only where cloth is pressed together (inside of the elbow, over the boots, under the belt), drawn as short tapered strokes; one hard shade under every overlap; ribs on cuffs. Thin edges, folds everywhere and soft gradients look cheap.
4. **The clothes of the first twelve sets** as the sheets show them, in the order of `design/hero/sets.json`; hair, wings and effects of the same set come from the sister lanes at the same time.
5. **Then what everybody wants**: hoodie, varsity jacket, kimono, school blazer, sailor dress, space suit, raincoat, dungarees, tracksuit, tutu, armour, pyjamas, onesies (cat, dragon, toaster); boots, sneakers with thick soles, sandals, paws, skates, slippers; paw gloves, bandages, long gloves; and
   things to hold: lantern, fan, big brush, microphone, umbrella, wooden sword, broom, star wand, giant spoon. What she holds stands along the Y of `Hand.GRIP`, and the pose closes the hand around it.

What goes wrong first (all of it happened with the first outfit):
- One net over both legs makes a skirt: each leg is made alone and mirrored (`on = "leg"`).
- Something under something else pokes through when a joint bends. What is hidden is left out (`w:Cover`), what overlaps has at least 0.03 studs between.
- A small thing without `far = true` is gone on other people's heroes. The star on the chest was.
- Dark clothes swallow their own folds: line and shade of a dark colour go lighter and towards violet, not to black.

Checks: `lune run systems/hero/tools/view "storm+top/x+bottom/y" turn|close|hands|poses|moves <name>` (4 s; a name with `far` in it shows the version for others), `python tools/slot.py test lune run scripts/test -- hero/pieces`. Never pipe the view tool into `head`.

Done: the clothes of twelve sets, fifteen more cuts with three paintings each, ten things to hold; every piece in three colourings, near and from afar, in all poses; passed by the lead; README with the table.
