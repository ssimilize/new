# Ribbon Vow: shape sketch in studs (instead of a sheet: Codex paints again from 26 December, 16:58)

Written by lane hero-wings from the brief in `design/hero/anime-sets.json` (id `ribbonvow`), our own design. No picture of any show
was used, and none may be: type of clothes yes, an actual character never. When the sheet exists the set is held against it.
What a fan sees: a magical heroine in her transformed dress. What is ours: she wins by tying bows, and two star kittens tie hers.
Never: a sailor collar, a tiara, a moon sign, two buns, a wand, a jewel in the middle of the chest bow (ours is a plain golden star with a face).
Same axes as always: front is -Z, her right is +X, hips turn at y 1.8, shoulders at y 2.85, neck at y 3.07, ground at 0.

Colours (`HeroWings.Palettes`, id `ribbonvow`): main = raspberry (bows, third layer), second = cream (gloves, boots, first layer), accent =
peach (bodice, second layer), metal = gold, glow = warm star light, hair = peach blond, tip = cream. Satin: raspberry with ONE broad light band
(`mix(main, 0xFFFFFF, 0.35)`) and one deep shade, sharp edges between them, so that it shines like satin without a texture.

## top `vowdress`, First Vow (4), at most 5500
- Bodice, close: y 1.98 to 2.8, peach, a heart-shaped upper edge in front (highest at x 0.26, y 2.82; lowest in the middle, y 2.7), straight behind
  (y 2.72), cream above it up to the neck (y 3.02: a thin cream yoke, never skin). Two slanting raspberry seams from the shoulders to the waist.
- Puffed short sleeves: balls of cream, 0.3 half thick round the shoulder, gathered below into a raspberry band (0.07) with one point; six soft folds.
- The satin bow on the chest: 1.0 wide, 0.52 high, middle at (0, 2.52, -0.46), two loops like fat drops with one fold line each, light band across,
  two short ends down to y 2.05, cut to points; in its middle a golden star, five round points, radius 0.15, with two dots and a small smile. The
  bow nods a little when she lands (one bone).
- The waist: a raspberry band 0.1 high, y 1.96 to 2.06, over the first layer of the skirt.

## bottom `petallayers`, Petal Layers (2), at most 4500
Three layers of round petals, each lies over the next, so that three edges are seen from above to below: cream (hem y 1.42, half wide 0.72), peach
(hem y 1.2, 0.86), raspberry (hem y 0.98, 0.98). Each layer: eight petals round, one straight in front, round below, a small notch between two, a
thin line in the colour of the next layer along the edge, one soft shade fold in the middle of each petal. `Build/Ruffle` is close (lobes 8);
all layers one `Skirt.hang(w)`. Below: cream bloomers to y 1.1 with a raspberry edge (never bare). Closed below, nobody looks into black.

## shoes `heelwings`, Heel Wings (3), at most 3500
Cream boots to y 0.72, close, upper edge folded into two round points in front with a raspberry line, a small heel, sole 0.1 raspberry. A golden star at the
front of the shaft (y 0.56, radius 0.09). At each heel outside one golden wing of three feathers, 0.34 long, it flutters: twice when she jumps, always a
little in the flight (one bone each). Under each sole a bow is printed.

## gloves `longvow`, Long Vow Gloves (2), at most 1800
Cream, over the elbow to -0.42 on the upper arm, upper edge raspberry with one small point outside; on the back of the hand a tiny raspberry bow.
(`gloves/encoregloves` is the pattern: smooth, no skin at the bent elbow.)

## neck `starchoker`, Star Choker (2), at most 900
A cream band round the neck, 0.1 high, thin raspberry line below and above, a small golden star in front that hangs on a ring and swings.

## wings `greatbow`, Tied by Two Kittens (4), showpiece, at most 7000, far 2100
- One enormous satin bow on her back, middle at (0, 2.35, 0.62). Two loops stand up and out like wings: each loop a fat drop that begins at the knot
  0.16 wide, swells to 1.0 high at three quarters and ends round at (±1.95, 3.35, 0.95); 0.3 thick in the middle, open in front so that one sees the darker
  inside of the loop as a slim lens; three folds run out from the knot; the light band of the satin goes once across. Real cloth, not a flat board:
  use `Build/Puff`, `Sweep` or a `Loft` along the loop, two walls.
- Two smaller loops behind, a shade deeper, turned down: end at (±1.35, 1.75, 0.8).
- Two long ends hang from the knot to the knees, (±0.5, 0.75, 1.0), 0.36 wide, end in points, chains of four bones; they are the tail of the picture in flight.
- The knot: a fat square pillow 0.42 wide, 0.36 high. Two tiny cream kittens cling to it, one at each side: round head 0.17, star-shaped ears (each ear one
  point of a star), round body, a short tail with a golden star, closed happy eyes, both paws on the ribbon. When she stands they pull in turn (each
  leans back by 12 degrees, the knot turns a little towards it); in the flight they hold tight with ears laid back; when she lands they bounce.
- Flight: the big loops beat like wings from the knot (two bones each side: the loop and its outer half), in a dive they fold back along her, closed they
  stand up behind the shoulders. The star kittens and the light band must be seen by whoever flies behind her.

Names in three languages:
First Vow / Primera promesa / Primeira promessa; Petal Layers / Capas de pétalos / Camadas de pétalas; Heel Wings / Alas de talón / Asas de calcanhar;
Long Vow Gloves / Guantes de la promesa / Luvas da promessa; Star Choker / Gargantilla estrella / Gargantilha estrela; Tied by Two Kittens /
Atado por dos gatitos / Amarrado por dois gatinhos.

## Mended after the outside judge (24 December 2026)
- `vowdress`: bodice of dark raspberry with cream seams, a cream edge along the heart line, a peach waistband. `petallayers`: a cream petticoat, cream
  stockings with three rings from the boots to the bloomers. `greatbow`: kittens 1.45 times as large, they pull harder.
