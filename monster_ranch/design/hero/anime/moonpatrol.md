# Moonlit Patrol: shape sketch in studs (instead of a sheet: Codex paints again from 26 December, 16:58)

Written by lane hero-wings from the brief in `design/hero/anime-sets.json` (id `moonpatrol`), our own design. No picture of any show
was used, and none may be: type of clothes yes, an actual character never. When the sheet exists the set is held against it.
What a fan sees: a sword bearer of old Japan. What is ours: she only guards the moon, and her coat shows it as it stands tonight.
Never: a checked pattern, flames or triangles along the hem, one large written sign on the back, a black uniform, a mask, a drawn sword.
Same axes as always: front is -Z, her right is +X, hips turn at y 1.8, shoulders at y 2.85, neck at y 3.07, ground at 0.

Colours (`HeroWings.Palettes`, id `moonpatrol`): main = night blue (coat), second = slate grey (jacket, trousers), accent = pale moon
yellow (moon, sash), metal = silver (caps, buttons, grasses), glow = light of the moon, hair = dark teal, tip = lighter teal.
Cream (belt, calf cloth, socks): `Colour.mix(accent, 0xFFFFFF, 0.7)`. Straps of the sandals: `tip`. Straw: `mix(accent, 0x8A5A2B, 0.35)`.
Wood of the sheath: 0x4A3026, light side 0x6E4A38.

## top `nighthaori`, Tonight's Moon (4), showpiece, at most 5500
- Below: a slate uniform jacket, only seen in the opening of the coat: stand collar y 2.98 to 3.18, one row of four round silver
  buttons on x 0 from y 2.85 down to 2.15 (`Build/Stud`, 0.05). It ends under the belt.
- Over it the open haori. Rows of its body (y, half wide, front, back): 2.95 .46 .37 .39 | 2.75 .55 .43 .43 | 2.4 .6 .47 .47 |
  2.0 .66 .52 .53 | 1.6 .74 .58 .6 | 1.32 .79 .62 .66. It hangs straight, no waist, hem level, a slit of 0.3 at each side.
- Open in front all the way: the two edges run straight down from the neck (x 0.17 at y 2.95) to x 0.3 at the hem. Along them and round
  the neck one flat folded band, 0.11 wide, one shade lighter than the coat, inner side pale yellow. A cord with a small tassel
  joins both edges at y 2.4 (two short bows of silver thread, a knot in the middle).
- Sleeves: large rectangles. Along the arm they are 0.2 wide at the shoulder and 0.27 at the wrist, but below the arm they hang down as
  a flat bag to 0.5 under the wrist, 0.12 thick, lower corner rounded. They end above the hand, so that the hand is seen. The bag
  swings a little later than the arm (`Drape` or a chain of one bone) and never goes through the hip.
- **The back is the picture**: one very large moon, middle at y 2.2, radius 0.46, pale yellow, thin silver ring round it. Its phase is
  the one of tonight: `Build/Moon.luau` (new) with `Moon.phase(seconds) -> 0..1` (a new moon was on 6 January 2000, 18:14 UTC; one
  round takes 29.530589 days; pure function, unit test in the file's head as an example) and the shape of the lit part as a cut
  (half circle plus half ellipse). The unlit part is still seen: two shades above the night blue. A soft sleeping face on it: two
  small bows as eyes, a small smile, cheeks; it stays readable in every phase. Four small stars round it. The piece asks `os.time()`
  once when it is painted.
- Along the hem and the ends of the sleeves: silver grasses (thin bowed strokes, 0.1 to 0.22 high, in groups of three to five) and five
  tiny white rabbits between them, one of them looks up at the moon.

## bottom `quietpleats`, Quiet Pleats (3)
Very wide slate trousers of old Japan that read as a skirt when she stands: rows y 1.98 .5 | 1.6 .68 | 1.2 .8 | 0.8 .87 | 0.62 .88 (half
wide of both legs together; depth 0.8 of it), split between the legs from y 1.15 down. Deep pleats: five in front, one broad one
behind (`Build/Pleat`), the hem level at y 0.62 with a thin lighter line. In front `Skirt.hang(w)`, the parts of each leg bind to
that leg below the split. Tied at the waist by the white belt of `whitebelt`.

## shoes `strawsteps`, Straw Steps (2)
Calves bound with cream cloth, y 0.2 to 0.62: a slanted wrap of five turns, seen as painted lines with one soft step of shade each, a
small knot outside. White socks with a split between the big toe and the rest (one short ink line, a notch in the outline).
Straw sandals: sole 0.1 thick with two rows of plaited marks at its side, two teal straps from between the toes to the sides of the
heel. Under each sole a small moon pressed into the straw.

## neck `whitebelt`, Moon Sash (2)
A wide cream belt over the jacket and under the coat: y 1.92 to 2.12, a square silver buckle in front (0.12), its loose end hangs down
0.25 on her left. It is seen in the opening of the coat only: build front and sides, leave out what the coat hides behind.

## pack `sheath`, Nothing to Draw (2), at most 2600 (aim at 900)
A plain dark wooden sheath, slightly bowed, 2.05 long, 0.15 by 0.09 thick, slanting across the lower back from her right, high (0.92,
2.3, 0.8), to her left, low (-1.02, 1.45, 0.86), OVER the coat; the moon on the back stays free above it. Silver cap at both ends, a
silver ring at a third with a short teal cord. It is empty: at the upper mouth, instead of a sword, a small sleeping white rabbit
looks out with its ears hanging. It rides with her hips and bobs a little.

## cape `sashend`, Long Farewell (3), at most 2400
The wide pale yellow sash that holds the sheath: a band round her hips over the coat (y 1.72 to 1.92, seen from behind and the sides, in
front it passes under the edges of the coat), a loose flat knot at her left behind (-0.42, 1.8, 0.72). From it two long ends, 0.26
wide, 1.9 and 2.3 long, chains of 5 bones: at rest they hang to the side and blow softly to her left, in flight they trail straight
behind her as the tail of the picture, in turns they swing out. Ends cut slanted, with three fringes and one small rabbit printed
near the end. They never lie over the moon: at rest they keep below y 1.75.

Names in three languages:
Tonight's Moon / La luna de esta noche / A lua desta noite; Quiet Pleats / Pliegues silenciosos / Pregas silenciosas; Straw Steps /
Pasos de paja / Passos de palha; Moon Sash / Fajín de luna / Faixa da lua; Nothing to Draw / Nada que desenvainar / Nada para
desembainhar; Long Farewell / Largo adiós / Longo adeus.

## Mended after the outside judge (24 December 2026)
- `nighthaori`: below the coat a wrap-over jacket (cream at the throat, two crossing teal bands), no buttons, no stand collar, no buckle.
- `whitebelt` is now the Moon Sash (Fajín de luna / Faixa da lua): pale yellow cloth, a flat knot, two short ends. The id has stayed.
- `sashend` goes through the side slits of the coat, below it. `quietpleats` has a dark floor in each leg, for when she sits.
