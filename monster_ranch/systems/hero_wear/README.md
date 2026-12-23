# hero_wear: what the player's own hero wears

A piece is one file, `src/shared/Wear/<slot>/<id>.luau`. Names in Spanish and Portuguese: `src/shared/Text.luau`.
Hand-made so far: the clothes of the first three sets, sewn with `Build/Lay` (one colour drawn over another) and
`Build/Skirt` (a hem that follows both legs). From 23 Dec 2026 on the owner wants outfits from a system instead, with
set 1 as its pilot (lane hero-wings): these pieces are the measure to beat, nobody sews a fourth set by hand.

| id | slot | set | tier | triangles, cloth + ink | against the drawn sheet |
|---|---|---|---|---|---|
| meltaway | top | surge | 3 | 2604 + 2388 | near; sleeves less puffed, tunic narrower at the hem |
| warmpuffs | bottom | surge | 2 | 1852 + 1788 | the pillows are clearly slimmer than drawn; seat in the tunic's colour on purpose |
| puddleboots | shoes | surge | 2 | 1220 + 1304 | near |
| dripcuffs | gloves | surge | 1 | 480 + 464 | near; the drawing is one smooth roll |
| catnapcoat | top | shadowking | 4 | 2762 + 2730 | near; at the limit of 5500, smaller buttons and collar |
| longshadow | bottom | shadowking | 2 | 1451 + 1487 | near; a little lighter than drawn, crown buckle added |
| crowntoes | shoes | shadowking | 3 | 1124 + 1148 | cap cut like a crown, plain in the drawing |
| breezewrap | top | paperwind | 3 | 2540 + 2580 | near; bare rim of the shoulder left out |
| billows | bottom | paperwind | 2 | 1632 + 1752 | near |
| softsteps | shoes | paperwind | 2 | 1044 + 1072 | shaft higher than drawn |
| windbands | gloves | paperwind | 1 | 528 + 528 | near |

Learned on them:

- Look from the flight camera (`lune run systems/hero_wings/tools/back <set> flight <name>`) at every bottom. Pale trousers
  with a middle seam look like skin from behind: the seat then takes a stronger colour of the set.
- Rules of `Cut` are asked in the piece's own space, `tones.drawn` in the hero's: `Lay.own` turns one into the other.
- Paint lies on the rounded skin, a little outside a coarse net: a small button on a cuff needs 0.04 more radius.
- A net that hangs between both legs is bound with `Skirt.bind`, never with "body": it tears otherwise.
- No outline in the fold of an armpit (`line` as a function, 0 there), and a plain number from afar.
