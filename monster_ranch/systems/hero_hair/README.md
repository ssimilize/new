# Hero: hair, head and face

Everything on the head of the player's own hero. Looks only: no piece changes weight, height, stars or luck.

## What there is

| Part | File |
|---|---|
| Hairstyles, ears, horns, halos, hats, masks, glasses: one file each | `src/shared/Wear/<slot>/<id>.luau` |
| Ways to build: `Fan` (smooth hair with cut points), `Mane` (locks), `Curl`, `Rope`, `Braid`, `Tail`, `Snail`, `Puff`, `Blaze`, `Slick`, `Shell`, `Band`, `Hood`, `Small`, `Tube`, `Domino` (masks around the eyes), `Specs` (glasses of any outline: frame, glass, glints, bridge, arms), `Cap` (caps with a rolled rim) | `src/shared/Build/`, each with its use in its first lines |
| Hats on any hair: `Press` (hair under a hat goes down and lies still), `Ride` (a wreath or crown lies on whatever hair is worn) | `src/shared/Build/` |
| Shades that hold in every hair colour: `Tone` | `src/shared/Build/Tone.luau` |
| How hair is painted, the same for caps, locks, curls and tails: strands that swell and run out, slips of a second tone, one ring of light around the head: `Flow` | `src/shared/Build/Flow.luau`, used by `Fan`, `Mane`, `Slick`, `Tail`, `Curl` |
| Hats, ears and horns that move: jaws, propellers, lids, ears that listen: `Act` | `src/shared/Build/Act.luau` |
| Curls of a statue: round bumps, each with a spiral drawn on it (`Puff.head` with `swirl = 0x`), far cheaper than curls of tubes | `src/shared/Build/Puff.luau` |
| Hair that has no loose locks moves too: the edge of a bob, a cape of hair or a fringe swings all around (`Hem`, in a fan: `swing = { ... }`), a heap of curls or an afro wobbles after the head like jelly, and its crown, sides and back quiver after that, each in its own time (`Act.heap`) | `src/shared/Build/{Hem,Act}.luau` |
| Effects of head pieces: flames, bolts, drips, falling stars, rain, a bee, a moth, crumbs ... | `src/shared/Live/`, one file each, its use in its first lines |
| The living face: eyes that look at the next star, lids that fall by halves, pupils that beat, turn and flicker, 25 expressions, a mouth that talks | `packages/Wear/{Gaze,Mood}.luau`, `core/client/Hero/Alive.luau` |
| Names in Spanish and Portuguese, pieces and faces | `src/shared/Text.luau` |
| The painted face: 28 eyes, 21 pupils, 14 brows, 20 mouths, 31 marks, 12 make-ups, one row each | `packages/Wear/Features/`, put together by `packages/Wear/Face.luau` |

A style of hair is a cap, a back and a front. None of the three looks at the others, so every front goes with every back
(`hair/a:front` + `hair/b:back`). `line` says where the hair line of a front lies, `cap` how the neck of a back is cut.

## What the pieces do

| Piece | At rest | In the wind | When something happens to her | Awakening |
|---|---|---|---|---|
| `hat/sharkhood` | the jaw breathes | | snaps at the star, chews, burps | |
| `hat/propcap` | turns slowly | whirls, lifts the cap off her hair | | whirls, a ring of streaks |
| `hat/toadcap` | a snail goes round the cap and looks about | it pulls in its head | the same after a bump | the same |
| `hat/frogcap` | nods off, starts, looks around; catches a fly with its tongue | eyes wide open | wakes, hops, croaks | wide awake |
| `hat/sunbrim` | the flower looks for the sun, a bee works on it | the bee comes after her | whirls at a star | |
| `hat/terrorhood` | a yawn every quarter of a minute | awake, its plates clatter | startled: eyes and plates up | plates in a wave |
| `hat/ceilinglight` | flickers, a moth circles it | swings, the moth tries to keep up | a gift throws it into the air | |
| `hat/toasterhood` | the slices sink and pop, crumbs and steam | the slices are ears | pop | they flap |
| `hat/eggcap` | something knocks, bits of shell, the lid lifts | | | |
| `hat/drumcap` | wound up: a tooth every half second, then it runs down | the drum spins | a roll on the drum | spins |
| `hat/patchbunny` | ears listen, the button hangs by a thread | the long ear streams | hears it | ears up |
| `hat/bubblehelm` | she breathes on the glass | | | |
| `hat/purrphones`, `hat/onair` | waves of sound on the beat | bigger | | bigger still |
| `hat/cometcap` | | goggles down, two lines of light behind the antennas | | |
| `hat/icetiara` | a glint runs over the stones | | | the tall stones leave the band and hang over her brow |
| `hat/laurelcrown` | the twigs breathe, a gold leaf falls | they rattle | | they spread like wings |
| `hat/moonhat` | the tip nods and drops moon dust | more dust | | more dust |
| `hat/berryberet` | wobbles after her | | | bounces |
| `ears/lanternfox` | ears listen, the tips glow | ears back, sparks | prick up | fox fire on both tips |
| `horns/crownhorn` | | embers off the points | | two torches, the gold rings turn |
| `halo/twinhalo` | floats after her head, the stars wander around | lies back | | climbs and spins |
| `mask/cometmask`, `glasses/neonvisor` | (visor: a light to and fro) | thin lines of light behind her | | |
| `glasses/heartshades`, `starshades` | now and then a heart, a star | more | a handful | many |
| `glasses/skygoggles`, `moonwire`, `pixelshades` | a glint runs over the glass | | | |
| `hair/candle` | a real flame on the wick | the dive blows it out; it smokes, clicks and lights itself with a pop | | stands tall |
| `hair/blazehair` | flames lick out of the tips, embers | burns low in the dive, roars after it | | roars all the time |
| `hair/catnap` | a shadow rises from a tip now and then | shadows stay behind her | | violet flames on every tip |
| `hair/wildfire` | an ember now and then | embers behind her | | every tip burns |
| `hair/moontails` | moon dust falls out of the tails | more | a handful at a star, a gift, love | many |
| `hair/stormhair` | small bolts from tip to tip | many more | | strikes into the air |
| `hair/wavehair` | drips | spray behind her | splashes when she stops | a fountain |
| `hair/starfallhair` | stars twinkle, one falls now and then | star dust | | a constellation is drawn from star to star |
| `hair/bluestreak` | a light runs along the white streak | | at a star, a gift | hardly rests |
| `hair/saltcurls` | a drop now and then | sprays, still wet from the last wave | a splash at a star or a bump | sprays all around |
| `hair/heavythoughts` | two stone rings hang plumb, late and slow after every turn | the braids lie along her | | |
| `hair/landingpad` | a flash runs round the brim, light after light | the brim gives in the wind | | |
| `hair/chickfluff` | down comes loose | more down | a handful when she is petted, loved or bumps into something | a cloud of down |
| `hair/honeyloaf` | honey drips, slowly | | drips when she gets a gift | more |
| `hair/moonveil`, `hair/sunwave` | moon dust, gold dust | much more behind her | a handful at a star, a gift, love | many |
| `hair/origami` | a slip of paper now and then | more slips | a handful at a star, a gift | many |
| `hair/tinmop` | sparks off the feeler | more | crackles at a star, a gift, a bump | a shower of sparks |
| `hair/bedhead` | small z rise from it | awake now: none | | |
| `hair/goldlocs`, `hair/rosecoil` | one gold cuff after the other catches the light; a glint runs over the rolls | | at a star, a gift, love | hardly rests |
| `hair/anyquestions` | thinks: the hook sways, the whole mark tips over and back | bends in the wind | a star, a gift, love: it shoots up straight, an exclamation mark, and curls up again | |
| `hair/donotlick` | sways, each round later than the one below | | sinks into itself when she lands | |
| `hair/periscope` | looks left, looks right, looks again | looks ahead | on its toes at a star, a gift; in a fright it goes under and only the glass is seen | |
| `hair/hairlift` | two tails hang like a dog's ears | a rotor, and it runs on for a while after she has landed | turns at a star | |
| `hair/earlybird` | the comb nods in the wind | | goes up and spreads feather by feather at a star, a gift, love | |
| `hair/evergreen` | leans in the wind, the lowest branches last | | springs when she lands | |
| `hair/giftwrapped` | | the loops flap, the ends stream | flops after a landing, her left loop later | |
| `hair/cloudhair` | breathes, wisps | more wisps | rains when she is sad or has bumped, then a rainbow | a rainbow |

Rules of an effect: `live = { start(kit) -> state, step(state, dt), stop?, budget }` in the piece; it runs for her own hero and for
others within 45 studs, never from afar; places on the piece are named with `w:Spot(name, bone, at)`; no random numbers (two screens
show the same); a drawn thing goes in as a small mesh or card with a rim (`Tongues`, `Flier`, `Toon`), a particle only for what is really
dust. A trail of the world becomes a beam in the dive: tails are drawn in the space of the head.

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
- Whatever is seen must move: count the bones of a new style before you call it done (a front has 3 to 8, a back 5 to 40, a
  whole hero at most 120). A smooth back without `swing` or `bind = Act.heap(w)` is a helmet in the flight.
- A surface that shows only its dark line is wound the wrong way round: `Shape:Quad(low, high, high next, low next)` faces out
  when "next" goes on around the head (0 in front, 90 her right, 180 behind).
- Locks before the ears lie at most 0.18 off the scalp, or they stand off the head like a hoop.
- Hair longer than her shoulders gets `rise = false` on every lock: in the awakening it then spreads like water. Without it each lock
  stands straight up and forks, and she has antlers. Short hair may rise.
- Waves on neighbouring locks run side by side: the same phase, the same `much`, and `waves` in step with the length
  (`0.68 * (1.9 - low)`). Mirrored to the left and right of the middle they cut into each other, and ink draws every cut as a crack.
- `cap.back = -0.8` for hair that lifts in the flight: at -0.5 her bare nape shows under it.
- Locks that lie one over the other swing on the same bones (`chain = held[side]` in `sunwave`, `moonveil`): on bones of their own long hair was a heap
  of cards in the wind. A hem that opens wide shows a bare neck in flight: 32 degrees are enough, and no two pendulums alike.
- Curls are drawn, not stamped: large and small ones side by side, a hook on most, a whole spiral on every third (`Puff`, `swirl`), and the shade is a
  sickle on the lower edge of each (`round`). Balls of one size with one spiral were a golf ball.
- From afar the kit thins every shape to 30 % of its triangles. What is round and coarse already (`Small.ball`, a tube, a snail) breaks into shards with
  holes: it says `thin = false` when `w.far`. Look at `tools/far.luau` after every change of a round thing; no spec sees this.
- Rows of tufts of one width above each other are a pineapple (`chickfluff`): two rows, points of different length, a smooth crown over them.
- A flame out of a tip: `Tongues` with `{ lick = true, sink = 0.4 }`. It needs a dark edge and a bright middle and must point up; pale
  outside with a dark middle, or lying on its side, it is a leaf.
- A thing that lies ON the hair (streak, great wave) grows out of it: broad at its root and in the colour of the hair there, its own
  colour only further on. Narrow at the root and coloured from the start it is a ribbon, or a nightcap.
- Black splinters under the rim of a hat were the outline of a lock, half pressed and half free. `Press` now leaves the outline out where the hat pulls it.
- One small round thing alone on the hair (a flake of foam, a pearl) reads as a hole. Give it a tail and a shade, or two neighbours.
- Whatever hangs from the hair is looked at with the wings of its set: the loose yarn of `knitwit` lay across the face of the cat that sleeps on her shoulder.

## Tools

| Tool | What for |
|---|---|
| `tools/weigh.luau` | limits and bald spots of single pieces |
| `tools/style.py <id>` | one style beside its target, four views and eight of the head; `--poses`, `--mix 1` |
| `tools/board.py <out> <id> ...` | many styles in one picture |
| `tools/beside.py <out> <set> ...` | heads of sets under their sheets |
| `tools/tints.py <out> <id> ... --tints 2,5,8,9` | styles in the hair colours of the studio; says so when a picture is missing |
| `tools/faces.luau` | painted faces flat |
| `tools/heads.py <out> <style> ... =<set> hat/x@hair` | heads large from four sides; `HH_SHEET=1` puts the sheet below |
| `tools/live.py <out> <piece>,<hair> ...` | films of what a piece does: near, run, flight, dive, awakening, or `--feel love`, `--times` |
| `tools/mirror.py` | a private copy of the game to film from while other sessions edit the tree |
| `tools/table.py` | writes the triangles of every piece into the table below |
| `tools/outline.luau [ids]`, then `tools/outline.py` | the outline of every hairstyle from behind and from the side at 60 pixels, in seconds and without a picture, and which two are most alike (above 0.88 a child cannot tell them apart). `outline sets` does it for whole outfits: on 24 Dec no two of 40 came nearer than 0.78, so the small round bobs, alike by themselves, are not under their hats |
| `tools/far.luau <name> [rosecoil,...]` | all hairstyles as others see them from afar, front and back, on one page |
| `tools/before.luau <folder> [duskfall,sharkhood]`, `tools/strip.py` | every head piece as it is now, and before-and-after strips of two folders |

## Proofs

`mix_1` to `mix_4`: all 45 fronts with all 45 backs, 2025 pairs: nothing bald, no eye covered, at most 10000 triangles near
and 3000 far. `hero/pieces_1` to `_8` make every piece alone. Pictures: `preview/hair.jpg`, `heads_1.jpg` to
`heads_4.jpg` (sheet beside model), `colours.jpg`, `eyes.jpg`, `faces.jpg`.
`acts`: every head piece that moves, through a minute of life: it stays on the head, moves the same way twice, has no bones of its own
from afar; and every hairstyle has 8 to 66 bones of its own, so that none is a helmet in the flight. `client_live`: every effect starts, runs through flight, dive and awakening and leaves nothing behind when she changes.
`client_face`: she looks, blinks, talks, holds still for a picture, and only what changed is painted again.

## Pieces

Triangles with outline; limits near / far: hair 10000 / 3000, hat 4000 / 1200, ears 1800 / 540, horns 2400 / 720,
halo 1600 / 480, mask 1600 / 480, glasses 1200 / 360.

| Piece | Name | Set | Tier | Near | Far | State |
|---|---|---|---|---|---|---|
| `hair/candle` | Candle Flame | surge | 2 | 5034 | 860 | passed |
| `hair/catnap` | Catnap | shadowking | 2 | 8264 | 2046 | passed; small mends since |
| `hair/origami` | Paper Star | paperwind | 2 | 8932 | 2236 | passed; small mends since |
| `mask/windscarf` | Quiet Scarf | paperwind | 2 | 1226 | 412 | passed |
| `hair/encore` | Encore Tail | encore | 3 | 8936 | 1820 | passed; small mends since |
| `hat/onair` | On Air Headset | encore | 2 | 2416 | 220 | passed |
| `ears/lanternfox` | Lantern Fox Ears | foxlantern | 2 | 992 | 192 | passed |
| `hair/festival` | Festival Silk | foxlantern | 2 | 6986 | 1236 | passed; small mends since |
| `hair/wildfire` | Wildfire Mane | dragonlord | 3 | 9272 | 2460 | passed; small mends since |
| `horns/crownhorn` | Ringed Dragon Horns | dragonlord | 3 | 2296 | 468 | passed |
| `hair/sunwave` | Sunlit Waves | sixwings | 2 | 8506 | 2372 | passed |
| `halo/twinhalo` | Halo and Star Ring | sixwings | 4 | 1546 | 456 | passed |
| `hair/pilotmop` | Helmet Hair | cometunit | 1 | 7606 | 1862 | passed |
| `hat/cometcap` | Comet Helmet | cometunit | 3 | 2974 | 912 | passed |
| `hair/peachfluff` | Just Woke Up | streamcat | 2 | 9374 | 2252 | passed |
| `hat/purrphones` | Purr Phones | streamcat | 3 | 2620 | 854 | passed |
| `hair/bedhead` | Never Combed | tinyterror | 1 | 7684 | 1974 | passed |
| `hat/terrorhood` | Sleepy Monster Hood | tinyterror | 3 | 3562 | 1112 | sent back, mended, waits for the lead |
| `hair/moonlow` | Midnight Knot | lanternmoth | 2 | 9414 | 2192 | passed |
| `hair/moonveil` | Moonlit Veil | moonwitch | 2 | 9104 | 2404 | sent back, mended, waits for the lead |
| `hat/moonhat` | Crescent Hat | moonwitch | 3 | 3234 | 661 | sent back, mended, waits for the lead |
| `hat/tricorne` | Captain's Three Corners | crosswind | 3 | 3564 | 496 | built, waits for the lead |
| `hat/icetiara` | Tiara of Cut Ice | gemqueen | 4 | 1200 | 335 | built, waits for the lead |
| `hat/eggcap` | Still in the Shell | hatched | 2 | 2042 | 728 | built, waits for the lead |
| `hat/drumcap` | Tin Drummer's Cap | windup | 2 | 1696 | 456 | built, waits for the lead |
| `hat/toasterhood` | Pop-Up Toaster Hood | toasted | 3 | 3144 | 536 | built, waits for the lead |
| `hat/bubblehelm` | Moon Cat Helmet | firstcheese | 4 | 2724 | 697 | built, waits for the lead |
| `hat/ceilinglight` | Ceiling Light Cap | yellowrooms | 3 | 367 | 236 | built, waits for the lead |
| `mask/cometmask` | Hero Mask | comet | 2 | 772 | 192 | built, waits for the lead |
| `hat/laurelcrown` | Golden Laurel | laurel | 3 | 3154 | 926 | built, waits for the lead |
| `hat/patchbunny` | Patched Bunny Hood | stitches | 3 | 3040 | 876 | built, waits for the lead |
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
| `hair/beadbraids` | Beaded Braids | - | 2 | 8606 | 1938 | passed as a design |
| `hair/blazehair` | Campfire Crown | - | 4 | 8260 | 1866 | passed as a design |
| `hair/bobbraid` | Braided Bob | - | 1 | 7274 | 1136 | passed as a design |
| `hair/cloudcrown` | Cloud Crown | - | 2 | 7954 | 2154 | passed as a design |
| `hair/cloudhair` | Cumulus | - | 3 | 7436 | 1198 | passed as a design |
| `hair/duskfall` | Falling Dusk | - | 3 | 9514 | 2562 | passed as a design |
| `hair/fluffcat` | Whipped Cream Cat | - | 3 | 9802 | 2626 | passed as a design |
| `hair/goldlocs` | Golden Locs | - | 2 | 8224 | 2790 | passed as a design |
| `hair/highpony` | Sky Ponytail | - | 1 | 6662 | 880 | passed as a design |
| `hair/moontails` | Moon Tails | - | 4 | 9174 | 1626 | passed as a design |
| `hair/ringlets` | Ginger Snails | - | 2 | 8192 | 2218 | passed as a design |
| `hair/sideshave` | Lightning Shave | - | 2 | 8098 | 2026 | passed as a design |
| `hair/springtop` | Springy Coils | - | 2 | 9806 | 2286 | passed as a design |
| `hair/starfallhair` | Night Sky | - | 4 | 9574 | 2272 | passed as a design |
| `hair/stormhair` | Living Lightning | - | 4 | 8364 | 1968 | passed as a design |
| `hair/straightcut` | Ink Straight Cut | - | 1 | 4986 | 1208 | passed as a design |
| `hair/twinbuns` | Candy Buns | - | 1 | 7838 | 1258 | passed as a design |
| `hair/twobraids` | Shoulder Braids | - | 1 | 8510 | 1398 | passed as a design |
| `hair/twopuffs` | Two Puffs | - | 2 | 7630 | 1432 | passed as a design |
| `hair/wavehair` | Breaking Wave | - | 4 | 9400 | 1802 | passed as a design |
| `hair/wolfcut` | Silver Wolf Cut | - | 2 | 9724 | 2650 | passed as a design |
| `hair/bluestreak` | Streak of Light | comet | 3 | 8916 | 2564 | built |
| `hair/chickfluff` | Chick Fluff | hatched | 2 | 7830 | 2030 | built |
| `hair/cratermop` | Crater Mop | firstcheese | 1 | 8558 | 2108 | built |
| `hair/hallpigtails` | Hallway Pigtails | yellowrooms | 1 | 6322 | 1110 | built |
| `hair/honeyloaf` | Honey Slice | toasted | 1 | 6208 | 1418 | built |
| `hair/marblecurls` | Marble Curls | laurel | 3 | 8046 | 1761 | built |
| `hair/patchlocks` | Patchwork Locks | stitches | 2 | 7978 | 2150 | built |
| `hair/rosecoil` | Rose Coiffure | gemqueen | 3 | 9324 | 1788 | built |
| `hair/saltcurls` | Salt and Curls | crosswind | 2 | 9142 | 2202 | built |
| `hair/tinmop` | Overwound | windup | 2 | 6834 | 1832 | built |
| `hair/runnyink` | Runny Ink | stillwet | 4 | 8140 | 484 | built, waits for its judge |
| `hat/newshat` | Yesterday's News | stillwet | 3 | 756 | 224 | built, waits for its judge |
| `hair/medusacut` | Jellyfish Cut | wobble | 4 | 6892 | 945 | built, waits for its judge |
| `hat/emergencypudding` | Emergency Pudding | wobble | 3 | 1974 | 344 | built, waits for its judge |
| `hair/garlicpress` | Garlic Press | byhand | 3 | 4776 | 822 | built, waits for its judge |
| `hat/potluck` | Pot Luck | byhand | 3 | 3807 | 418 | built, waits for its judge |
| `hair/knitwit` | Knit Wit | readyornot | 4 | 4994 | 638 | built, waits for its judge |
| `hat/missingbutton` | The Missing One | readyornot | 2 | 906 | 284 | built, waits for its judge |
| `hair/heavythoughts` | Heavy Thoughts | limitbreaker | 3 | 5502 | 958 | built, waits for its judge |
| `hair/landingpad` | Landing Pad | pilotzero | 3 | 5908 | 1174 | built, waits for its judge |
| `hair/doubleknot` | Double Knot | ribbonvow | 3 | 6548 | 1414 | built, waits for its judge |
| `hair/lopsided` | Lopsided | nightschool | 3 | 4518 | 1120 | built, waits for its judge |
| `hair/halfmast` | Half Mast | moonpatrol | 3 | 6216 | 1140 | built, waits for its judge |
| `hair/saltandwind` | Salt and Wind | grandvoyage | 3 | 4624 | 1362 | built, waits for its judge |
| `hair/timeout` | Time-Out | setpoint | 3 | 5270 | 1500 | built, waits for its judge |
| `hair/undercut` | Behind the Ear | pawcorps | 2 | 3450 | 812 | built, waits for its judge |
| `hat/knottedcloth` | Lucky Dots | grandvoyage | 3 | 2428 | 544 | built, waits for its judge |
| `hat/rubberduck` | Missed a Spot | pawcorps | 3 | 3620 | 520 | built, waits for its judge |
| `hair/squeakytwist` | Squeaky Twist | dontletgo | 4 | 6822 | 1788 | built, waits for its judge |
| `hat/letdown` | The Let-Down | dontletgo | 4 | 2808 | 524 | built, waits for its judge |
| `hair/dipfirst` | Dip First | nearlydone | 4 | 7348 | 952 | built, waits for its judge |
| `hat/thumbhole` | Thumb Hole | nearlydone | 4 | 2460 | 572 | built, waits for its judge |
| `hair/permanentwave` | Permanent Wave | taketwo | 4 | 4666 | 468 | built, waits for its judge |
| `hat/runsincircles` | Runs in Circles | taketwo | 5 | 1804 | 781 | built, waits for its judge |
| `hair/standsonend` | Stands on End | tumbledry | 4 | 5580 | 1526 | built, waits for its judge |
| `hat/hungout` | Hung Out to Dry | tumbledry | 4 | 2348 | 798 | built, waits for its judge |
| `hair/waxing` | Waxing | fallsup | 5 | 6786 | 1284 | built, waits for its judge |
| `hat/followsmehome` | Follows Me Home | fallsup | 5 | 1700 | 144 | built, waits for its judge |
| `hat/weathercrown` | Mostly Everything | - | 5 | 3984 | 1076 | built, waits for its judge |
| `hat/deephere` | Is It Deep Here? | - | 3 | 3840 | 884 | built, waits for its judge |
| `hat/neverfell` | Any Moment Now | - | 3 | 2888 | 640 | built, waits for its judge |
| `hat/onepeg` | Held by a Peg | - | 3 | 3120 | 904 | built, waits for its judge |
| `hat/ontheminute` | On the Minute | - | 3 | 2708 | 892 | built, waits for its judge |
| `hat/othersock` | The Other One | - | 3 | 3740 | 1000 | built, waits for its judge |
| `hat/undies` | Long Story | - | 3 | 3760 | 1136 | built, waits for its judge |
| `hat/earsup` | Ears Up | - | 3 | 3372 | 848 | built, waits for its judge |
| `hat/fivemore` | Five More Minutes | - | 3 | 3764 | 984 | built, waits for its judge |
| `hat/justmissed` | Just Missed | - | 3 | 3358 | 924 | built, waits for its judge |
| `hat/movealong` | Nothing to See Here | - | 3 | 3186 | 1060 | built, waits for its judge |
| `hat/notspeaking` | Not Speaking to Blue | - | 3 | 2632 | 712 | built, waits for its judge |
| `hat/onebeatahead` | One Beat Ahead | - | 3 | 1664 | 896 | built, waits for its judge |
| `hat/oneisout` | One Is Out | - | 3 | 3648 | 992 | built, waits for its judge |
| `hat/upanddown` | Up and Down | - | 3 | 3280 | 632 | built, waits for its judge |
| `hat/whatwasit` | What Was I Saying | - | 3 | 3034 | 436 | built, waits for its judge |
| `hair/earlybird` | Early Bird | - | 3 | 6322 | 1092 | built, waits for its judge |
| `hair/evergreen` | Evergreen | - | 3 | 6198 | 1074 | built, waits for its judge |
| `hair/giftwrapped` | Gift Wrapped | - | 3 | 7106 | 1400 | built, waits for its judge |
| `hair/hairlift` | Hairlift | - | 3 | 5512 | 862 | built, waits for its judge |
| `hair/periscope` | Up Periscope | - | 3 | 5332 | 670 | built, waits for its judge |
| `hair/anyquestions` | Any Questions? | - | 3 | 5450 | 708 | built, waits for its judge |
| `hair/donotlick` | Do Not Lick | - | 3 | 6674 | 884 | built, waits for its judge |

## Not done

- The faces are painted and tested, the lead has not judged them yet.
- What only the Studio can show: how long a phone paints a head, the particles in the world, the sounds.
