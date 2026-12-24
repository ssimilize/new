# The anime wave: eight sets after the first 22

The owner, 23 December 2026: "can we make some real anime outfits from real shows", then: "the basic principle of the
outfits are not copyrighted we can do anything with outfits as long as we are not coping and actuall character".

**The line.** The clothes anime really uses are free: uniforms, haori, long coats, combat suits, sports kits, stage
dresses. Not free is one character: their own combination of cut, pattern, emblem, colours, hair and weapon, their name, their
logo. Test for every sheet: a fan names the genre at once and cannot name the character. The list in `design/HERO.md`,
section 11, stays in force. Each set has one twist of our own, so that it is ours.

Order: after the 22 sets of `sets.json`. Each needs a drawn sheet of four views first, like the others; then clothes by
`systems/hero_wear`, back piece by `systems/hero_wings`, head by the lane `hero-hair`.

| # | Set | What a fan sees | Clothes | Behind her | Our twist |
|---|---|---|---|---|---|
| 1 | Night School | exorcist school, dark and cool | high-collared school jacket to the knee, wide trousers tucked into boots, one loose glove | three paper seals that circle her and burn | the seals are detention slips |
| 2 | Moonlit Patrol | swordsman of old Japan | haori over a buttoned uniform, wide hakama, bound calves, sandals | wooden sheath and a trailing sash | the haori shows the moon as it stands tonight |
| 3 | Grand Voyage | pirate crew | long captain's coat over the shoulders, open shirt, wide sash, rolled trousers | the coat itself, blowing like a sail | the lining is a treasure map |
| 4 | Ribbon Vow | magical girl | short layered dress, big chest bow, long gloves, boots with small wings | a bow as large as she is, its ends are the wings | the bow is tied by two star kittens |
| 5 | Limit Breaker | power-up fighter | torn sleeveless training suit, weighted wristbands, knotted belt | an aura of bright flames with a tail of sparks | the weights are real: they read her weight on the seesaw |
| 6 | Last Set Point | sports anime | volleyball shirt and shorts, knee pads, warm-up jacket round her hips | the sleeves of the jacket as streamers, a ball with a comet's tail | the number on her back is her best height |
| 7 | Paw Corps | soldiers against giants | short canvas jacket with a fleece collar, breeches, tall rubber boots, half cape | a folding ladder whose halves swing out as wings, canvas between the rungs | the giants are our pets: the corps washes and brushes them, a brush where others carry a sword |
| 8 | Pilot Zero | giant-robot pilot | tight padded suit with hard shoulder and collar plates, light strips, big boots | folded robot hands, one on each side, that open into wings | the hands wave at people she passes |

Checked while writing: number 7 must have an emblem of its own, no green cape with crossed wings, no straps over the whole body and no canisters with cables and hooks (that gear belongs to one show); number 5 no
orange suit, no blue shirt, no golden spikes of one known fighter; number 4 no sailor collar and no two buns; number 8
no plug suit in one known colour with a number; number 2 no checked green and black, no flame hem.

## Pieces of each set

What to build, in studs and in words, with the names in three languages: `design/hero/anime/<id>.md`, one page a set (they stand in for the painted sheets).

Briefs of the sheets: `design/hero/anime-sets.json` (painted with `tools/concept.py`, kept as `art/hero/sets/<id>.jpg`). Names are own words with a small
joke, like the first 22. Tier in brackets. The head (hair, hat, face) goes to lane `hero-hair` with the path of the sheet.

| Set (id) | Top | Bottom | Shoes | Gloves | Neck | Behind |
|---|---|---|---|---|---|---|
| `nightschool` | `detention` Detention Coat (4) | `hallpass` Hall Pass Trousers (2) | `latebells` Late Bells (2) | `halfasleep` Half Asleep (2), one glove | | wings `slips` Overdue Slips (4) |
| `moonpatrol` | `nighthaori` Tonight's Moon (4) | `quietpleats` Quiet Pleats (3) | `strawsteps` Straw Steps (2) | | `whitebelt` White Belt (2) | cape `sashend` Long Farewell (3), pack `sheath` Nothing to Draw (2) |
| `grandvoyage` | `openshirt` Fair Weather Shirt (3) | `rolledup` Rolled to the Knee (2) | `decksandals` Deck Sandals (2) | | `coralsash` Coral Sash (2) | cape `mapcoat` Map in the Lining (4) |
| `ribbonvow` | `vowdress` First Vow (4) | `petallayers` Petal Layers (2) | `heelwings` Heel Wings (3) | `longvow` Long Vow Gloves (2) | `starchoker` Star Choker (2) | wings `greatbow` Tied by Two Kittens (4) |
| `limitbreaker` | `tornjacket` Tenth Year (3) | `mendedknee` Mended Knee (2) | `stonerings` Stone Rings (2) | `wristweights` Honest Weights (3) | `ropebelt` Rope Belt (2) | wings `aura` Almost There (4) |
| `setpoint` | `matchshirt` Match Shirt (3) | `lastminute` Last Minute Shorts (2) | `courtsqueaks` Court Squeaks (2) | `tapedfingers` Taped Fingers (1) | `hipjacket` Jacket for Later (2) | wings `sleeves` Sleeves in the Wind (4) |
| `pawcorps` | `scoutjacket` Scout Jacket (3) | `bathday` Bath Day Breeches (2) | `tallboots` Tall Order (2) | | `halfcape` Paw Print (3) | wings `longwayup` Long Way Up (4) |
| `pilotzero` | `paddedsuit` Pilot's Leave (4) | `lightstrips` Runway Lights (2) | `cockpitboots` Cockpit Boots (2) | `switchgloves` Switch Gloves (2) | `collarring` Collar Ring (2) | wings `robothands` Hands Off (4) |

Belts, sashes and a jacket round the hips are `neck` pieces, as the swim ring of the Yellow Rooms is: the slot is for everything that hangs on her body.

What is ready for them: coats that stand open below (`Skirt.make` with `front`), pleats (`Pleat`), wide sleeves (`Sleeve`), mittens (`Mitt`), rivets and round
buttons (`Stud`), straps crossed over the chest (`Strap`), robot armour (`Mech`), ruffles (`Ruffle`), a cape with torn or burning edge (`Cape` with `edge`),
flames (`Flame`), things that hang in the air (`Flock`), pillows and bows (`Puff`).
