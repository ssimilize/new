# Grand Voyage: shape sketch in studs (instead of a sheet: Codex paints again from 26 December, 16:58)

Written by lane hero-wings from the brief in `design/hero/anime-sets.json` (id `grandvoyage`), our own design. No picture of any show
was used, and none may be: type of clothes yes, an actual character never. When the sheet exists the set is held against it.
What a fan sees: a young captain of the high seas. What is ours: a captain without a ship; the coat is the sail, its lining is the map.
Never: a straw hat, a red open vest with blue shorts, a skull with bones, a sign or letters on the back, a scar, an eye patch, a sword.
Same axes as always: front is -Z, her right is +X, hips turn at y 1.8, shoulders at y 2.85, neck at y 3.07, ground at 0.

Colours (`HeroWings.Palettes`, id `grandvoyage`): main = deep plum (coat), second = cream (shirt, cuffs, map), accent = coral (sash, the
red cross a shade deeper), metal = brass, glow = warm light, hair = sea green (vest stripes too), tip = lighter sea green. Trousers: navy
0x2C3A66 as `mix(main, 0x1F4F86, 0.6)`. Sandals 0x7A4B2C with a lighter sole. Shell buttons: `mix(second, 0xFFFFFF, 0.5)` with a pink shade.

## top `openshirt`, Fair Weather Shirt (3), at most 5500
- A vest close to the body, sea green with cream stripes that run down (0.09 wide each), y 1.95 to 2.95, closed in the middle with four
  shell buttons (`Build/Stud`), a small point left and right of the middle at its lower edge (y 1.86).
- Over it a loose cream shirt, open all the way: its two fronts lie at x 0.2 at the neck and 0.36 at y 1.9, a wide soft collar laid flat
  outwards (points at (0.46, 2.72)); the shirt puffs out over the sash (half wide 0.56 at y 2.1, back 0.45). Its back is one piece,
  three soft folds from the middle of the neck.
- Sleeves: full, gathered, 0.2 at the shoulder, 0.3 at the elbow, turned up there into a thick roll of 0.14 (half forearm bare). A cuff
  roll never goes through the hip. A thin leather cord with one shell hangs in the opening, y 2.55.

## bottom `rolledup`, Rolled to the Knee (2)
Short full trousers in navy: two pillows, y 1.98 .5 | 1.6 .62 | 1.25 .7 | 1.0 .7 | 0.86 .62 (half wide of both; depth 0.85 of it), split from
y 1.2. Below, the cloth is turned up twice: a roll 0.13 high and 0.045 thicker than the leg, one shade lighter, a cream thread line on it.
One patch pocket at her right with a cream paper scroll (rolled map, 0.09 thick) looking out. Below the roll her bare calf.

## shoes `decksandals`, Deck Sandals (2)
Soles 0.17 thick, two layers (light below, dark above), round toe; two broad brown straps crossed over the foot, one round the heel, a
brass rivet where they cross. Toes seen (as `shoes/pedestals` of Laurel does it: use that file as a pattern). Under each sole a compass
rose of four points is pressed in.

## neck `coralsash`, Coral Sash (2)
A wide sash round the hips, y 1.78 to 2.02, three soft folds that run around, thicker at her left side; a big knot at her left hip
(0.0 to 0.17 off the cloth), two ends hang from it to y 1.05 and 1.3, 0.26 wide, slanted, coral with one cream dot row along the edge.
Chain of three bones, they swing late (`Build/Ribbon`). A small brass compass on a short chain at her right hip, its needle always turns a
little: it points to where she looks, then thinks again.

## cape `mapcoat`, Map in the Lining (4), showpiece, at most 2400 without the parts below, far 720
- A huge long coat worn over the shoulders. It begins as a broad flat collar that stands up behind the neck (y 2.95 to 3.3, half wide 0.62,
  its corners bend outwards, brass edge), the shoulders are square and wide (half wide 0.82 at y 2.9), two shell buttons and a short brass
  chain hold it in front at y 2.78. Then it swells to both sides like a sail: at the hem half wide 1.55, 0.95 behind her.
- The lower edge is cut into two broad points like the sail of a boat (u -0.72 and 0.72, v 1.0, y 0.42) with a high bow between them
  (y 0.95 in the middle) and up to the front edges (y 1.0). Use `edge` of `Build/Cape`.
- The front edges stand open far out to the sides: from the front one sees the LINING on both sides of her legs and hips, at least 0.45 wide.
- Outside: deep plum, a brass line 0.05 along the whole edge, on the back one large compass rose in cream: middle y 2.0, radius 0.5, four long
  and four short points, each half light and half shaded, a ring round it; where south is, a small paw instead of a letter.
- Lining (`inner`): cream paper, a soft darker shade in the folds, a printed border line 0.03; on it a dotted path in brown that begins at her
  right front edge and wanders over the whole lining to a big red cross on her left front side (0.3 large: it must be seen from the front);
  five small islands in sea green with a pale rim, one with a palm, one shaped like a sleeping cat; three small waves; one brass rose.
- Two empty sleeves hang from the shoulders at the sides of the coat, outside, 0.17 half wide, from (0.9, 2.75, 0.1) to (1.12, 1.55, 0.25), with wide turned
  back cream cuffs (0.27 high, half wide 0.25) and three shell buttons on each. Each on one chain of 2 bones: they flap late, in the
  flight they stream back like pennants. Keep them out of her arms (`w.Bind` on the cape's rows).
- `fly`: the sail fills: spread wide, the map must be seen by whoever flies behind in a turn; every beat is one gust (a wave through the cloth from
  the neck to the points). Running: it blows back, never through the legs.

Names in three languages:
Fair Weather Shirt / Camisa de buen tiempo / Camisa de tempo bom; Rolled to the Knee / Hasta la rodilla / Até o joelho; Deck Sandals /
Sandalias de cubierta / Sandálias de convés; Coral Sash / Fajín coral / Faixa coral; Map in the Lining / Mapa en el forro / Mapa no forro.

## Mended after the outside judge (24 December 2026)
- `mapcoat`: in the flight its sides swing back and up (`FILL`, a turn for each strand), so that whoever flies behind sees two points and the map.
  The strands half-way out rise all of it, the edges two thirds: with the edges highest one sees the outside of the coat. Empty
  sleeves are flat. `rolledup` covers the shorts below it.
