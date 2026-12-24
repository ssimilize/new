# Night School: shape sketch in studs (instead of a sheet: Codex paints again from 26 December, 16:58)

Written by lane hero-wings from the brief in `design/hero/anime-sets.json` (id `nightschool`), our own design. No picture of any
show was used, and none may be: type of clothes yes, an actual character never. When the sheet exists the set is held against it.
Same axes as always: front is -Z, her right is +X, hips turn at y 1.8, shoulders at y 2.85, neck at y 3.07, ground at 0.

Colours (already in `design/hero/palettes.json` and `HeroWings.Palettes`): main = ink blue (coat), second = dark plum (lining, trousers,
inside of the collar), metal = brass, accent = grumpy red (stamps), glow = mint green (flames), hair = ash grey, tip = plum strand.
Paper and soles: cream, `Colour.mix(metal, 0xFFFFFF, 0.8)`. Boots: ink blue towards ink.

## top `detention`, Detention Coat (4), showpiece, at most 5500
- One coat to the knee. Rows (y, half wide, front, back): 3.0 .37 .34 .35 | 2.86 .5 .42 .4 | 2.6 .56 .46 .43 | 2.25 .59 .47 .45 |
  1.98 .62 .5 .5 | 1.6 .74 .6 .62 | 1.2 .85 .71 .76 | 0.84 .93 .79 .87. Stiff cloth: the skirt stands out like a bell, two soft
  folds behind, one slit in the middle behind up to y 1.35.
- Open below the waist: the front edges run from x 0.03 at y 1.95 in one bow to x 0.36 at the hem (`Skirt.make` with `front`, or
  `from`/`to`); the plum lining shows there and in the slit. `Skirt.hang(w)` for everything below the waist.
- Closing line slants from her left collar bone (x -0.2, y 2.88) to the middle of the waist. On it three LARGE square brass
  buttons (half 0.085, rounded corners, 0.05 high, ink ring painted below): (-0.2, 2.68), (-0.1, 2.4), (0.0, 2.12).
- Collar: a high stiff band, y 2.98 to 3.32 at the sides and behind, 3.22 in front, half wide 0.42 below and 0.5 above, open in
  front 0.12 to each side in a narrow V; its inner side plum, a plum edge of 0.05 on the outside.
- Sleeves: pieces of their own, straight and a little wide (0.2 at the shoulder, 0.29 at the wrist), turned-back plum cuff of
  0.16 with one small square button.
- Badge on her right chest at (0.3, 2.62): round, 0.13, brass rim; on it a sleeping half moon with a nightcap (moon cream, cap
  plum with a dot), two closed eyes as two small bows. Painted on a flat stud.
- A thin plum piping (0.03) along hem, front edges and cuffs.

## bottom `hallpass`, Hall Pass Trousers (2)
Wide plum trousers, widest at the knee (0.36 at y 1.05), gathered at y 0.6 into the boots with four painted folds; one deeper
pleat down the front of each leg. A slip of paper looks out of the back pocket on her right (cream, a red stroke). Pockets by the kit.

## shoes `latebells`, Late Bells (2)
Short sturdy black boots (ink blue nearly black, lighter shine on the toe), shaft to y 0.62, two square brass buckles outside, soles
0.13 thick in cream with four notches. Under each sole the round grumpy stamp in red.

## gloves `halfasleep`, Half Asleep (2)
ONE white glove, on her RIGHT hand (`side = 1`), too large and half pulled off: it covers the hand from the knuckles on, the empty
finger ends hang down 0.12 as five soft tips, its cuff stands open round the middle of the hand like a small bell. Left hand
bare. On the back of it one small plum star, sewn.

## wings `slips`, Overdue Slips (4), at most 7000 (aim at 3500)
- Three narrow slips of thick cream paper, each 0.46 wide, 1.2 high, 0.035 thick, a little bent (as if from a roll), corners not
  round. On each, on both sides: a round red stamp of 0.17 with a grumpy little face in the upper third, below it four short red
  strokes that are NO letters, a red double line along both edges.
- Lower corners burn: small mint flames (`Build/Flame` of hero_wings), the paper there cut in bites with a brown edge.
- Standing: they hang in the air behind her shoulders in an arc: (-1.38, 2.95, 0.75) leaning 16 degrees out, (1.38, 2.95, 0.75) the
  same, and the third in the middle behind her at (0, 2.55, 1.35), upright. They bob softly one after the other, like people who
  wait in a line; every 9 seconds one of them turns round once to show its back.
- Flight: they swing out flat as wings, the outer two beat (chain of 2 bones each, the paper bends), the third trails as a tail.
  Turning: they fan out. Dive: they lay close to her back, flames long.
- Nothing cuts through hair or arms. `Build/Flock` (things that hang in the air) is the pattern.

Names in three languages:
Detention Coat / Abrigo de castigo / Casaco da detenção; Hall Pass Trousers / Pantalón con permiso / Calças com licença;
Late Bells / Campanas tardías / Sinos atrasados; Half Asleep / Medio dormido / Meio dormindo; Overdue Slips / Avisos pendientes /
Avisos atrasados.

## Mended after the outside judge (24 December 2026)
- `detention`: the front half of its skirt goes with the leg below it and stands less open; no line round the chest and no seam across the waist in front; a plum
  half belt with two buttons behind; the badge is a sickle moon with a red nightcap and one shut eye.
- `slips`: the flames are larger and rounder, with a small side tongue; the tall one bends over.
