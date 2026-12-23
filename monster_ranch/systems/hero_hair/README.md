# Hero: hair, head and face

Everything on the head of the player's own hero. Looks only: no piece changes weight, height, stars or luck.

## What there is

| Part | File |
|---|---|
| Hairstyles, ears, horns, halos, hats, masks, glasses: one file each | `src/shared/Wear/<slot>/<id>.luau` |
| Ways to build: `Fan` (smooth hair with cut points), `Mane` (locks), `Curl`, `Rope`, `Braid`, `Tail`, `Snail`, `Puff`, `Blaze`, `Slick`, `Shell`, `Band`, `Hood`, `Small`, `Tube`, `Domino` (masks around the eyes), `Specs` (glasses of any outline: frame, glass, glints, bridge, arms), `Cap` (caps with a rolled rim) | `src/shared/Build/`, each with its use in its first lines |
| Hats on any hair: `Press` (hair under a hat goes down and lies still), `Ride` (a wreath or crown lies on whatever hair is worn) | `src/shared/Build/` |
| Shades that hold in every hair colour: `Tone` | `src/shared/Build/Tone.luau` |
| Names in Spanish and Portuguese, pieces and faces | `src/shared/Text.luau` |
| The painted face: 28 eyes, 21 pupils, 14 brows, 20 mouths, 31 marks, 12 make-ups, one row each | `packages/Wear/Features/`, put together by `packages/Wear/Face.luau` |

A style of hair is a cap, a back and a front. None of the three looks at the others, so every front goes with every back
(`hair/a:front` + `hair/b:back`). `line` says where the hair line of a front lies, `cap` how the neck of a back is cut.

## A new piece

1. Put the file into `Wear/<slot>/`; look at it beside its sheet: `python systems/hero_hair/tools/beside.py <out> <set>`.
2. `lune run systems/hero_hair/tools/weigh hair/<id>`: triangles, bones, eyes free, no bald spot.
3. `lune run scripts/test -- hero_hair hero/pieces_1 ... pieces_8` for all of it. Name in `Text.luau`, number with
   `lune run systems/hero_studio/tools/numbers`.

What it learned the hard way:
- A lock always has at least nine rings where it is painted (`Hair:Lock`); fewer `rings` save nothing, fewer corners
  `across` do. Strokes are in the picture and cost no triangles.
- A front of more than about 2900 triangles does not go before the heavy backs.
- No fixed colour in a hairstyle: a red shade is brown on white hair. `Tone.mix`, `line`, `glint`, `under`, `dark` keep the
  drawn colour on the hair a style was drawn in and make one from the hair itself for all others. Never the clothes' colours.
- A hat is made before the hair. What it presses down is held by the head bone, or it comes out through the hat in a dive.
- Every piece is looked at from afar too, large (`HH_PIECE=... view try turn far_x`; a name with `far` in it draws the far
  one). The builders make small parts coarse already; `Painted` keeps the kit from thinning them once more, which tore
  hoods, rims, rings and glasses open until 23 December. No spec sees that: the weights were fine.
- Under a hat a lock that would be torn in two (a big wave, the end of a bun) goes whole, and so does what hung from it; a
  tail, curls put with `lies = true` and hair that goes around the head stay. Every new hat is looked at on wavehair,
  twinbuns, blazehair, moontails, ringlets, cloudhair and cloudcrown: these seven break what can break.
- A thing worn over the hair (eggshell, helmet) needs `wall` in `Shell`; what is seen of its thickness gets a colour, not ink.
- Locks before the ears lie at most 0.18 off the scalp, or they stand off the head like a hoop.

## Tools

| Tool | What for |
|---|---|
| `tools/weigh.luau` | limits and bald spots of single pieces |
| `tools/style.py <id>` | one style beside its target, four views and eight of the head; `--poses`, `--mix 1` |
| `tools/board.py <out> <id> ...` | many styles in one picture |
| `tools/beside.py <out> <set> ...` | heads of sets under their sheets |
| `tools/tints.py <out> <id> ... --tints 2,5,8,9` | styles in the hair colours of the studio; says so when a picture is missing |
| `tools/faces.luau`, `tools/heads.py` | painted faces flat, and on real heads |

## Proofs

`mix_1` to `mix_4`: all 35 fronts with all 35 backs, 1225 pairs: nothing bald, no eye covered, at most 10000 triangles near
and 3000 far. `hero/pieces_1` to `_8` make every piece alone. Pictures: `preview/hair.jpg`, `heads_1.jpg` to
`heads_4.jpg` (sheet beside model), `colours.jpg`, `eyes.jpg`, `faces.jpg`.

## Pieces

Triangles with outline; limits near / far: hair 10000 / 3000, hat 4000 / 1200, ears 1800 / 540, horns 2400 / 720,
halo 1600 / 480, mask 1600 / 480, glasses 1200 / 360.

| Piece | Name | Set | Tier | Near | Far | State |
|---|---|---|---|---|---|---|
| `hair/candle` | Candle Flame | surge | 2 | 5034 | 576 | passed |
| `hair/catnap` | Catnap | shadowking | 2 | 7870 | 2032 | passed; small mends since |
| `hair/origami` | Paper Star | paperwind | 2 | 8932 | 2236 | passed; small mends since |
| `mask/windscarf` | Quiet Scarf | paperwind | 2 | 1226 | 412 | passed |
| `hair/encore` | Encore Tail | encore | 3 | 8934 | 1424 | passed; small mends since |
| `hat/onair` | On Air Headset | encore | 2 | 2416 | 220 | passed |
| `ears/lanternfox` | Lantern Fox Ears | foxlantern | 2 | 992 | 192 | passed |
| `hair/festival` | Festival Silk | foxlantern | 2 | 6780 | 1758 | passed; small mends since |
| `hair/wildfire` | Wildfire Mane | dragonlord | 3 | 9244 | 2472 | passed; small mends since |
| `horns/crownhorn` | Ringed Dragon Horns | dragonlord | 3 | 1600 | 468 | passed |
| `hair/sunwave` | Sunlit Waves | sixwings | 2 | 7834 | 1990 | passed |
| `halo/twinhalo` | Halo and Star Ring | sixwings | 4 | 1495 | 456 | passed |
| `hair/pilotmop` | Helmet Hair | cometunit | 1 | 7606 | 1862 | passed |
| `hat/cometcap` | Comet Helmet | cometunit | 3 | 2974 | 912 | passed |
| `hair/peachfluff` | Just Woke Up | streamcat | 2 | 9374 | 2252 | passed |
| `hat/purrphones` | Purr Phones | streamcat | 3 | 2620 | 854 | passed |
| `hair/bedhead` | Never Combed | tinyterror | 1 | 7296 | 1818 | passed |
| `hat/terrorhood` | Sleepy Monster Hood | tinyterror | 3 | 3564 | 1112 | sent back, mended, waits for the lead |
| `hair/moonlow` | Midnight Knot | lanternmoth | 2 | 9414 | 2192 | passed |
| `hair/moonveil` | Moonlit Veil | moonwitch | 2 | 8074 | 2014 | sent back, mended, waits for the lead |
| `hat/moonhat` | Crescent Hat | moonwitch | 3 | 3154 | 661 | sent back, mended, waits for the lead |
| `hat/tricorne` | Captain's Three Corners | crosswind | 3 | 3420 | 496 | built, waits for the lead |
| `hat/icetiara` | Tiara of Cut Ice | gemqueen | 4 | 1200 | 335 | built, waits for the lead |
| `hat/eggcap` | Still in the Shell | hatched | 2 | 2032 | 728 | built, waits for the lead |
| `hat/drumcap` | Tin Drummer's Cap | windup | 2 | 1696 | 456 | built, waits for the lead |
| `hat/toasterhood` | Pop-Up Toaster Hood | toasted | 3 | 3144 | 536 | built, waits for the lead |
| `hat/bubblehelm` | Moon Cat Helmet | firstcheese | 4 | 2548 | 697 | built, waits for the lead |
| `hat/ceilinglight` | Ceiling Light Cap | yellowrooms | 3 | 367 | 236 | built, waits for the lead |
| `mask/cometmask` | Hero Mask | comet | 2 | 772 | 192 | built, waits for the lead |
| `hat/laurelcrown` | Golden Laurel | laurel | 3 | 2598 | 974 | built, waits for the lead |
| `hat/patchbunny` | Patched Bunny Hood | stitches | 3 | 3030 | 876 | built, waits for the lead |
| `hat/sharkhood` | Shark Hood | - | 3 | 3750 | 622 | built, waits for the lead |
| `hat/frogcap` | Sleepy Frog | - | 2 | 3776 | 812 | built, waits for the lead |
| `hat/toadcap` | Toadstool | - | 3 | 2094 | 480 | built, waits for the lead |
| `hat/berryberet` | Strawberry Beret | - | 2 | 3830 | 783 | built, waits for the lead |
| `hat/propcap` | Propeller Cap | - | 1 | 3082 | 922 | built, waits for the lead |
| `hat/sunbrim` | Sunflower Straw Hat | - | 3 | 3456 | 744 | built, waits for the lead |
| `glasses/heartshades` | Heart Shades | - | 2 | 1084 | 272 | built, waits for the lead |
| `glasses/starshades` | Sunset Stars | - | 3 | 988 | 290 | built, waits for the lead |
| `glasses/pixelshades` | Eight-Bit Shades | - | 2 | 742 | 326 | built, waits for the lead |
| `glasses/skygoggles` | Tailwind Goggles | - | 3 | 1178 | 338 | built, waits for the lead |
| `glasses/moonwire` | Moon Wire | - | 2 | 1178 | 302 | built, waits for the lead |
| `glasses/neonvisor` | Night Drive Visor | - | 4 | 906 | 284 | built, waits for the lead |
| `hair/beadbraids` | Beaded Braids | - | 2 | 8818 | 2158 | passed as a design |
| `hair/blazehair` | Campfire Crown | - | 4 | 8260 | 1866 | passed as a design |
| `hair/bobbraid` | Braided Bob | - | 1 | 6668 | 950 | passed as a design |
| `hair/cloudcrown` | Cloud Crown | - | 2 | 7264 | 2154 | passed as a design |
| `hair/cloudhair` | Cumulus | - | 3 | 7436 | 1082 | passed as a design |
| `hair/duskfall` | Falling Dusk | - | 3 | 8312 | 2252 | passed as a design |
| `hair/fluffcat` | Whipped Cream Cat | - | 3 | 9794 | 2586 | passed as a design |
| `hair/goldlocs` | Golden Locs | - | 2 | 8224 | 2790 | passed as a design |
| `hair/highpony` | Sky Ponytail | - | 1 | 5642 | 640 | passed as a design |
| `hair/moontails` | Moon Tails | - | 4 | 9326 | 1414 | passed as a design |
| `hair/ringlets` | Ginger Snails | - | 2 | 8192 | 898 | passed as a design |
| `hair/sideshave` | Lightning Shave | - | 2 | 8098 | 2026 | passed as a design |
| `hair/springtop` | Springy Coils | - | 2 | 9492 | 1034 | passed as a design |
| `hair/starfallhair` | Night Sky | - | 4 | 9162 | 2218 | passed as a design |
| `hair/stormhair` | Living Lightning | - | 4 | 8364 | 1968 | passed as a design |
| `hair/straightcut` | Ink Straight Cut | - | 1 | 4450 | 1080 | passed as a design |
| `hair/twinbuns` | Candy Buns | - | 1 | 6302 | 934 | passed as a design |
| `hair/twobraids` | Shoulder Braids | - | 1 | 8238 | 1324 | passed as a design |
| `hair/twopuffs` | Two Puffs | - | 2 | 7562 | 1424 | passed as a design |
| `hair/wavehair` | Breaking Wave | - | 4 | 9758 | 1498 | passed as a design |
| `hair/wolfcut` | Silver Wolf Cut | - | 2 | 9710 | 2822 | passed as a design |

## Not done

- Hair of the last ten sets (crosswind, gemqueen, hatched, windup, toasted, firstcheese, yellowrooms, comet, laurel, stitches):
  waits for the owner's word on hair from Blender. In `heads_3` and `heads_4` they wear borrowed hair.
- The faces are painted and tested, the lead has not judged them yet.
- Comet helmet: the stripes behind are straight, on the sheet curved. The star ring of `twinhalo` touches the halo from afar.
