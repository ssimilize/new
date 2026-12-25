# hero_wear: what the player's own hero wears

A piece is one file, `src/shared/Wear/<slot>/<id>.luau`, built by the game's own kit (`packages/Wear`): smooth simple forms,
and layers drawn on them as a cartoonist does it. No Blender, no picture from the drawing: only measures leave the sheet.
Names in Spanish and Portuguese: `src/shared/Text.luau`. The sets of the nine lands have no drawing: their page is `design/hero/lands/<land>.md`.

## From a drawing to an outfit

`<set>` is the name in `design/hero/sets.json`; its sheet shows her from the front, three quarters, the side and the back.

1. **Number the drawing.** `python systems/hero_wear/tools/cells.py <set>` writes `build/tailor/<set>/cells.png`: every area
   between ink lines has a number. (A scarf hides the chin? Write `[sheet] eyes = <pixel row of the eyes>` in
   `patterns/<set>.toml`.)
2. **Measure.** `python systems/hero_wear/tools/cells.py <set> back:3,17 side:24` prints how far these areas reach, height
   by height, already in studs of her size. Those rows are the rows of `Field.column`, `Skirt.make` and `Loft.make`.
3. **Only for wavy lines** (icing, wax, scallops, flames): name the areas in `patterns/<set>.toml` as in `surge.toml`, then
   `fit.py <set>` and `pattern.py <set>`. That writes `src/shared/Patterns/<set>.luau`; `Build/Pattern` turns each line into a
   rule. Straight cloth needs none of this: a border is a line between two points.
4. **Sew** the pieces from the parts below.
5. **Look.** Views are drawn one after the other and wait for free memory by themselves (`tools/slot.py view`).
   `python systems/hero_wear/tools/strip.py <set> drawing model flight` puts what was drawn into one JPG, for a judge or a message.
   `WIDE=2000 sh systems/hero_wings/tools/see.sh <set> wear` lays the sheet over the model, close. Then `sheet`,
   `poses`, `flight`, `far`, and `INK=gold` / `INK=neon` in front of `sheet`. Edges large:
   `python systems/hero_wear/tools/zoom.py build/shots/hw_<set>_wear.png 60,560 1210,560`.
   Before that, in seconds and without a browser: `LOOK="<set>:hat/a,hand/b;<set2>" LOOK_VIEWS=front,quarter,side,back,run python
   tools/slot.py look lune run systems/hero_fx/tools/film zz_look 5 460 <out>` -> `build/shots/<out>.png`. Rough light and blocky paint, but
   the form, the colours and a crash are seen at once. `systems/hero_wear/tools/row neck/a,neck/b front,back,run <out>` sets many pieces side by side.
6. **Count.** `lune run systems/hero_wear/tools/count <set>`: near at most 5500 for a top, 4500 trousers, 3500 shoes, 1800
   gloves, a third of that from afar. Then `lune run systems/hero_wear/tools/check <set> ...`: the spec of the pieces for these
   sets alone, in seconds (names, limits, nothing over the eyes, trousers that never look like skin). The whole spec has the last
   word: `lune run scripts/test -- hero/pieces_1 .. hero/pieces_8`, two files at once, or the PC runs out of memory.
   And `lune run systems/hero_wear/tools/cards <set>`: near, far and as the small card of the studio, where hair is sewn another way.
   And `lune run systems/hero_wear/tools/stretch <set>`: what is drawn out like gum when she runs, falls or flies, and which bones pull.

Set 1 took long, the tools and parts were made on it. Set 3, the second one, took **15 minutes** from the empty file to four
pieces and mended pinwheels, and three new parts were made on the way. Then somebody who did not make it looked at it beside
the sheet; what that found took less than 15 minutes more, for both sets. My guess for the others: half an hour a set, more
where there is armour or fur, which nobody has tried this way yet.

| part (`src/shared/Build`) | for |
|---|---|
| `Arm` | trunk, sleeves and the one even line around the armhole |
| `Skirt` | everything open below: skirts, tunics, coat tails; `hem` cuts it to shape; `hang` and `close` make way for a lifted knee |
| `Hem` | a lower edge given as a few places; borders of even width around its corners |
| `Ribbon` | ends of sashes, bows, scarves: flat, cut off askew, with their line |
| `Lay` | layers: a colour over another with its ink and shade; `Lay.tone` is the shade the sheets use |
| `Pattern` | wavy cut lines measured from the sheet |
| `Sleeve` | wide sleeves that hang from the arm and show their lining: kimono, robe, witch |
| `Torso` | how a bodice follows waist, chest and arms |
| `Pleat` | pleated skirts |
| `Plate` | scales, golden rims, caps on the shoulders |
| `Claw` | claws on gloves and shoes |
| `Egg` | soft round lumps that lie on a piece: padded claws, buttons of felt, pompoms |
| `Foot` | how a big shoe goes with the leg: a high toe stays with the foot when she kicks or crouches |
| `Drape` | a cape or collar given as on the sheet, turned into the bind pose; its sides follow the arms |
| `Stitch` | big stitches and seams, painted |
| `Stud` | round metal buttons and rivets: only the half one sees |
| `Mitt` | mittens: one round hand with a thumb that lies against it and a cuff |
| `Mech` | armour of a robot: its colours, a box with round corners |
| `Strap` | flat leather straps that lie on a form: harness, braces |
| `Ruffle` | big ruffled rows of a gown, closed below |
| `Marble` | cloth of stone: shade, creases, cracks mended with gold |
| `Paw` | the paw print of the corps, the outline of fleece and its curls |
| `Pilot` | the parts of the padded suit: seams, plates, strips of light |
| `Fold` | things folded out of paper: flat panels, creases, a printed back |
| `Wet` | wet ink that runs over any form, its halo and light |
| `Jelly` | clear jelly: fluted bells, dark edge, solid lip, lights, bubbles, slices of fruit, bones that come a beat late |
| `Plush` | stuffed cloth: seams and patches with big stitches, a brushed nap, puckers beside every seam |
| `Clay` | kneaded forms: thumb prints with lines, rolls, stacked rings, the clock on twos |
| `Court` | the numbers of the warm-up jacket, how it hangs, its cuff, a star with round points |
| `Stone` | a ring of stone with chips, cracks and a tally |
| `Dojo` | the rows of a training suit and the one bind of jacket and trousers |
| `Square` | big square buttons and buckles of metal, and their ink on the cloth |
| `Grump` | a round red stamp with a grumpy face |
| `Wallpaper` | old wallpaper as cloth: stripes, faded flowers, brass studs |
| `Foil` | air with a skin: mirror bands that break at every weld, and rubber balloons |
| `Tights` | what is under a gown: short trousers and two stockings of one cloth, never her own skin |
| `Paint` | paint laid on thick with a brush, one colour running over the next, linen where nobody has painted |
| `Film` | black strips with holes, satin with one hard light, a cat that runs; everything moves in steps |
| `Fluff` | loose wool: heaps of round puffs with a plum line |
| `Lunar` | day on her right, night on her left, craters; where it is broken it is a biscuit |
| `Scarf` | one long scarf round her neck with two ends behind her left shoulder; what it is made of is the business of each piece |
| `Weather` | the signs of the ten great weathers as small solid things |
| `Long`, `OneMore` | the scarf that grows a hand for every win: a rope of points in pure numbers, and its cloth (`hero:Effect(OneMore.of(hands))`) |

## What went wrong before, so that it does not again

- **A lifted knee.** Most of what two outside judges found was one thing: when she runs, hops or sits the thigh comes up through
  the cloth in front, or a wide hem stands open like a hoop. `Skirt.hang` (skirts, belts, bowls of trousers) and `Skirt.close`
  (hoodies, coats, bags) let each place in front follow just so far that it lies on the thigh. Thick trousers say how thick
  (0.27 is the rule of `close`, 0.36 a plush leg). Look at run, sit and hop in the film, not only at the walk.
- **A long wide gown** keeps `Skirt.bind`: `hang` lifted its front to her hips. Make the bloomers under it the colour of the gown:
  a knee that comes through is then hardly seen. Folds stay right on bent cloth when height and angle of each corner are kept in
  its `p, q, h` and the painting asks those.
- **Hard buttons on moving cloth.** Ink painted round them smears when the cloth bends: bind the button at one point and give it an ink
  disc of its own (`disc` in `Wallpaper.stud`).
- **Far version.** Automatic thinning made teeth in hems, a boxy duck and slanted soles. Build few rows and set
  `thin = if w.far then false else nil`; mind that `thin` also acts near.
- **Far, a skirt with two walls** needs 28 sides and walls 0.06 apart, or the ink of the inner one shows through at the hem: every far
  shape is thinned to 30 % of its triangles. Near, double the lowest row of a flared skirt, or the ink of its hem vanishes at the sides.
- **Layers that lie on each other** (coat, wide trousers, sash) take one shared bind (`HeroWings Build/Haori.hang`), or they come through each
  other in the walk. Two mirrored halves overlap a little above their split, both with the same ink line, or skin shows between them in a dive.
- **An open front edge** needs a real strip with a hull of its own: a painted line there vanishes at a flat angle. If the far version has fewer
  points along an edge, measure its borders from those same points, or they slip off the cloth.
- **Cream on bare legs.** Cream or pale bloomers look like skin to whoever flies behind her: give them the colour of the skirt and a pale edge.
- **Dark blue spots** at hips, armpit or sleeve are the shirt and shorts of the bare figure. In `count`, "nil shirt" and "nil shorts" must both be
  0 + 0: cover down to -0.36 on the arm and about 0.74 wide at the hips.
- **The whole hero from afar** may have too many triangles though every piece is under its 30 %: read the total in the view `far` (limit 8000).
- **Two signs.** A field is below 0 inside, a rule for paint above 0. Mixed up, a search for the surface puts things 1.2 studs in front of her.
- **Bare arms:** cover the kit's shirt and draw the arm anew; from afar go down to -0.72, or blue corners stay. Cloth in front of the knee stays with
  the thigh down to y 0.9, or a patch on it is pulled long.
- **Teeth of skin at the back of the knee:** under tight cloth `w:Cover` has to be about 0.05 larger than the cloth. No gap between two dark pieces
  at a joint; it opens with every step.
- **A band round the hips** takes the pull of the legs softly, over 0.26 in height, or it stretches like rubber when she runs.
- **A crease painted round the body** needs whole multiples of the angle, or it breaks at the back. From afar small shapes made by hand need `thin = false`.
- **A wide trouser leg** with `bind = "half"` ties itself to the hand beside it, a long spike when she waves: `w.Bind.body({ torso, leg, arm = far away }, side)`.
- **`Sweep` along z** needs its own `out`, or the ink gets corners that are no number and the picture tool dies in `readu8`.
- **A cape over one arm:** `Build/Drape` for the arm, a chain of its own behind; let it swing to the side, not back into the wings.
- **A `Loft` that ends in a point** pokes a dark triangle of ink through its middle: end it in a small flat cap.
- **A strip built by hand that is dark from its own side** is wound the wrong way: `Flip()`. What stands behind the heel goes with the ankle bone alone.
- **Balls in joints** take the colour of the rods, or they show as shards. `line` as a function also gets z: thin the ink where cloth folds (the seat).
- **Level edges** (sleeve, bracer, band) get almost no ink from the hull: give the loft a lip of 0.025 in ink there. In the far version
  `line` must be a number, a function gives none.
- **A thin painted line beside a shade** comes out dotted when their edges nearly meet: let the shade cover it by 0.01 or more.
- **Ink.** 0.034 to 0.036, one hull for a piece. Where cloth ends on skin or on other cloth no hull shows: paint the line there.
  The line under a hem is the hull of the inner wall: a thin wall (0.03), and what is below stays 0.04 inside of it.
- **One thing under another.** What lies below must be smaller than what lies over it by its own ink (0.034) and a little.
- **Legs.** Shoes are made where they are worn: `on = "leg", at = w.Figure.bind("righthip"):Inverse(), bind = "limb"`. Trousers:
  `pair = true, bind = "half"`. Long skirts: `Skirt.bind`. Short tails close to trousers: `bind = "body"`, or the trousers
  come through when she crouches.
- **What everybody wears below** (blue shirt, shorts) looks out where a piece is slim: `w:Cover` a little wider than the cloth.
  It takes skin away too: never above y 3.1 (her chin).
- **Trousers in the colour of skin** get back pockets drawn by the kit, for the flight. Under a tunic their tips peep out:
  `seat = "own"` and pockets of one's own, higher up.
- **A skirt's inner wall** has fewer rows than the outer one, so it follows her legs differently: rows of it near the waist came
  through the front as a black band when she flew. It begins low (`inner = { 7, 9, 11 }`), and `poses` shows it at once.
- **A strap that lies on cloth** (cords, belts of a back piece) keeps its own ink clear of it: its middle one radius and 0.04
  farther out than the cloth, or its line breaks up.
- **Too many triangles.** Thin what is flat (`thin = 1.7` in `w:Put`) and the inner wall of a skirt (`inner`), never the number of
  sides at a wavy hem: that shows at once.
- From afar nothing small is drawn: no ink for what is left out (`w.far`), no outline for cuffs (`far = false` in `w:Put`).
- Rules of `Cut` are asked in the piece's own space, `tones.drawn` in the hero's: `Lay.own` turns one into the other.
- Paint lies on the rounded skin, a little outside a coarse net: a small button on a cuff needs 0.04 more radius.
- **Read the places off a grid**, not by eye: `cells.py <set> grid 6 0` lays studs over all four views, brightened, so dark cloth
  shows its lines (`build/tailor/<set>/grid_{front,quarter,side,back}.png`). Moves the middle (a tail, a cape)? `middle` in the pattern.
- **`Loft` first**, `Skin.over` only for forms that branch. A band, hem or cuff is a notch of two rows in the loft of its cloth, with
  a colour per row; painted by the direction of the normal it breaks where the cloth turns.
- **Wide sleeves are pieces of their own** (`Sleeve`, `on = "arm"`), with a round `head` that covers the shoulder. One net over body and
  sleeves gave dark rags at raised arms, and twice the triangles.
- A thin leaf (collar, lapel) is 0.018 thick, not more: its edge is drawn as a white band of its own otherwise.
- Shorts of the kit end at y 1.21 and are wide, the shirt is wide at the shoulder: `w:Cover` for slim legs and arms, or blue shows.
- **Black webs between two big shoes.** The leg is told by the sign of x: a shoe (its ink included) that touches x = 0 pulls the other foot along. Keep 0.045 away
  from it. A left and a right piece that differ are cut where they stand, without `on` and `side`: with `at` a painted left one is not mirrored.
- **No line where two forms touch.** The ink of a form lies inside of the other. Paint it on the lower one, from the rows of the upper: `Sleeve.line(w, body, ROWS)`
  for the hanging sleeve, `Field.column(ROWS)` for a collar.
- **Black hairs in the notches of a scalloped hem.** A hull pushed out along the normals crosses itself there: give the shape its own `_hull` that moves only the outer edge.
- **Black under an open skirt.** A small lining without ink up to the bloomers.
- **Holes nobody saw.** Hair hides them: look once with `see.sh <set>-hair-hat wear`.
- **Trousers without pockets.** `Wear.Seat` looks for the name `"trousers"` in `w:Put`.
- **A sail that tears from its boom.** Cloth next to a spar is weighted fully to the wood.
- **Paint does not travel.** What `Cut` and `Lay.on` paint belongs to the place where the shape stood, and `Shape:Add` leaves it behind: craters,
  glints and eyes vanish, and no spec fails. Cut after the `Add`, or move with `Small.move(w, shape, place)` (HeroHair), `Small.join(into, shape, place)`
  for a part of something larger, `Puff.at`. `lune run systems/hero_wear/tools/lost [ids]` names every place that loses paint; after moving run it.
- **A button that sits flush on cloth** shows no hull from the front: paint its ink ring on the cloth below. A small dome needs a flat lid
  (`Build/Stud`), or the ink of its many corners sticks out at the tip.
- **A stiff strap on a hem** needs `Bind.mix(Torso.bind, Skirt.close)` where it lies, or it folds when she walks.

## The pieces

| id | slot | set | tier | triangles, cloth + ink | made |
|---|---|---|---|---|---|
| meltaway | top | surge | 3 | 2852 + 2592 | from measures; waves from the pattern |
| warmpuffs | bottom | surge | 2 | 2212 + 2276 | from measures; seat in the colour of the tunic, own pockets |
| puddleboots | shoes | surge | 2 | 996 + 1116 | from measures; waves from the pattern |
| dripcuffs | gloves | surge | 1 | 832 + 808 | from measures |
| breezewrap | top | paperwind | 3 | 2736 + 2666 | from measures |
| billows | bottom | paperwind | 2 | 2032 + 2064 | from measures |
| softsteps | shoes | paperwind | 2 | 852 + 944 | from measures; a pinwheel on each sole |
| windbands | gloves | paperwind | 1 | 936 + 796 | from measures |
| catnapcoat | top | shadowking | 4 | 2406 + 2302 | measured on the grid; the closed eyes on the hood are painted |
| longshadow | bottom | shadowking | 2 | 1488 + 1508 | measured on the grid; coat tails that stand open in front |
| crowntoes | shoes | shadowking | 3 | 904 + 992 | measured on the grid |
| soundcheck | top | encore | 4 | 2522 + 2460 | measured on the grid; the collar is a leaf that falls open |
| twirlbeat | bottom | encore | 3 | 1522 + 1510 | from measures; pleats, a hem of glitter |
| basslifts | shoes | encore | 3 | 1392 + 1364 | from measures |
| lanternsleeves | top | foxlantern | 4 | 2684 + 2470 | measured on the grid; hanging sleeves with their lining |
| jinglepants | bottom | foxlantern | 3 | 2170 + 2320 | measured on the grid |
| clipclops | shoes | foxlantern | 2 | 1748 + 1640 | measured on the grid |
| hoardmail | top | dragonlord | 4 | 1670 + 1930 | measured on the grid; scales and golden rims |
| oddsock | bottom | dragonlord | 3 | 2118 + 2180 | measured on the grid; the sock hangs from the belt |
| stompclaws | shoes | dragonlord | 3 | 1336 + 1456 | measured on the grid |
| clumsyclaws | gloves | dragonlord | 3 | 894 + 882 | measured on the grid |
| purrhoodie | top | streamcat | 3 | 2676 + 2508 | measured on the grid; the sleeping face is painted |
| replayshorts | bottom | streamcat | 1 | 908 + 988 | from measures |
| cloudclickers | shoes | streamcat | 2 | 1596 + 1716 | from measures |
| mothcoat | top | lanternmoth | 4 | 2518 + 2092 | measured on the grid; one open coat from neck to hem |
| lanternbelt | bottom | lanternmoth | 3 | 2232 + 2038 | measured on the grid; the lantern swings on its own bone |
| softwander | shoes | lanternmoth | 2 | 1348 + 1268 | measured on the grid |
| rampagefleece | top | tinyterror | 3 | 1478 + 1458 | measured on the grid; the belly is painted, three cushions |
| cardboardtown | bottom | tinyterror | 3 | 1930 + 1968 | measured on the grid; thirteen houses in one shape, each knows its own corners |
| cuddlestomps | shoes | tinyterror | 2 | 1500 + 1384 | measured on the grid; pads under the sole |
| paddedpaws | gloves | tinyterror | 2 | 776 + 776 | measured on the grid; replaces her hand |
| hatchlingtee | top | hatched | 2 | 1624 + 1572 | measured on the grid; the braces are painted |
| eggshorts | bottom | hatched | 3 | 1416 + 1416 | measured on the grid; a stiff shell, the legs swing under it |
| chickfeet | shoes | hatched | 2 | 1656 + 1616 | measured on the grid; prints under the sole |
| firstlight | top | sixwings | 3 | 5208 | whole number with ink; own `_hull` for the scallops; a lining below |
| cloudbloomers | bottom | sixwings | 1 | 1992 | with ink |
| goldenhoops | gloves | sixwings | 1 | 1008 | with ink |
| halohoppers | shoes | sixwings | 2 | 2660 | with ink |
| duskcape | top | moonwitch | 4 | 4412 | with ink; the cape comes from `Build/Drape` |
| humbugs | bottom | moonwitch | 3 | 3372 | with ink; dark shorts under the skirt |
| moontoes | shoes | moonwitch | 3 | 2960 | with ink |
| tailwindcoat | top | crosswind | 4 | 5494 | with ink; coat, shirt and belt in one |
| deckbreeches | bottom | crosswind | 2 | 1510 | with ink |
| plankstompers | shoes | crosswind | 3 | 2824 | with ink |
| zipgrin | top | stitches | 4 | 4858 | with ink; lines round sleeves and collar are painted on the bag |
| swappedlegs | bottom | stitches | 2 | 1752 | with ink; each leg cut where it stands, they differ |
| crossstitch | shoes | stitches | 2 | 1316 | with ink; laces laid out round the instep |
| cuddlemitts | gloves | stitches | 2 | 1368 | with ink; the paw is the whole hand |
| twoslice | top | toasted | 4 | 3166 | with ink; the lever sinks and jumps with the slices of the hood |
| crumbtray | bottom | toasted | 2 | 1344 | with ink; a stiff bowl, two short legs |
| rubberfeet | shoes | toasted | 1 | 1460 | with ink |
| hotmitts | gloves | toasted | 1 | 1476 | with ink; the mitten is the whole hand |
| marchjacket | top | windup | 3 | 5374 | with ink; cords, half-dome buttons (`Build/Stud`), epaulettes |
| paradetin | bottom | windup | 2 | 2760 | with ink; a buttoned flap outside each leg |
| tinsoldiers | shoes | windup | 2 | 2444 | with ink; a golden gear under each sole |
| drumrollcuffs | gloves | windup | 2 | 1352 | with ink; her own hands |
| smallstep | top | firstcheese | 4 | 4656 | with ink; a panel with three lamps on the chest, rings at neck and elbows |
| bouncepants | bottom | firstcheese | 2 | 2208 | with ink; orange rings over the knees |
| craterhoppers | shoes | firstcheese | 2 | 1572 | with ink; lines like in dust under the soles |
| rockcollectors | gloves | firstcheese | 2 | 1560 | with ink; mittens from `Build/Mitt` |
| catchme | top | comet | 3 | 2014 | with ink; a star with its tail across the chest |
| speedstripes | bottom | comet | 2 | 1804 | with ink; one stripe outside each leg, belt with buckle |
| skidstoppers | shoes | comet | 2 | 1672 | with ink; an arrow under each sole |
| daysavers | gloves | comet | 2 | 1560 | with ink; mittens from `Build/Mitt` |
| ruffleroyal | top | gemqueen | 4 | 5456 | with ink; three rows from `Build/Ruffle`; they give way to her hands and open again in the flight |
| petticoat | bottom | gemqueen | 2 | 1832 | with ink; bloomers in the colour of the gown over tights |
| sparklesteps | shoes | gemqueen | 3 | 1552 | with ink; buckles are cut stones (`hero_wings` `Build/Gem`) |
| encoregloves | gloves | gemqueen | 2 | 512 | with ink; over the elbow |
| chandelier | neck | gemqueen | 3 | 451 | with ink; a ring of cut stones |
| offduty | top | laurel | 3 | 4654 | with ink; marble cloth from `Build/Marble`, a sash with a brooch over one shoulder |
| shortnotice | bottom | laurel | 2 | 1584 | with ink; the skirt of the tunic, pale shorts below it |
| pedestals | shoes | laurel | 3 | 3044 | with ink; sandals on a cracked marble block, leaf wings at the heel |
| heavypromise | gloves | laurel | 2 | 888 | with ink; golden cuffs, the hand stays bare |
| wallflower | top | yellowrooms | 3 | 4718 | with ink; the pattern of the wallpaper from `Build/Wallpaper`, straps from `Build/Strap` |
| skirtingboard | bottom | yellowrooms | 2 | 2436 | with ink |
| exitseekers | shoes | yellowrooms | 2 | 2312 | with ink |
| knobturners | gloves | yellowrooms | 1 | 440 | with ink |
| duckonduty | neck | yellowrooms | 3 | 2366 | with ink; a swim ring with a duck |
| detention | top | nightschool | 4 | 5262 | with ink; anime set 1, sewn from words: a long school coat, slit behind, a sleeping moon for a badge |
| hallpass | bottom | nightschool | 2 | 1452 | with ink; the paper pass shows below shorter tops |
| latebells | shoes | nightschool | 2 | 2668 | with ink; buckles from `Build/Square`, a stamp from `Build/Grump` under each sole |
| halfasleep | gloves | nightschool | 2 | 1480 | with ink; one white glove, on her right hand only |
| nighthaori | top | moonpatrol | 4 | 4928 | with ink; anime set 2, sewn from words: a wide coat, on its back the moon of that very night (`HeroWings Build/Moon`) |
| quietpleats | bottom | moonpatrol | 3 | 1576 | with ink; pleated wide trousers |
| strawsteps | shoes | moonpatrol | 2 | 3436 | with ink; straw sandals over white socks and wrapped shins |
| whitebelt | neck | moonpatrol | 2 | 408 | with ink |
| openshirt | top | grandvoyage | 3 | 4972 | with ink; anime set 3, sewn from words: an open shirt over a striped vest, shell buttons |
| rolledup | bottom | grandvoyage | 2 | 3786 | with ink; trousers rolled to the knee, a small map in the pocket |
| decksandals | shoes | grandvoyage | 2 | 2632 | with ink; a compass rose under each sole |
| coralsash | neck | grandvoyage | 2 | 2026 | with ink; a sash with a hanging compass |
| vowdress | top | ribbonvow | 4 | 4474 | with ink; anime set 4, sewn from words: puffed sleeves, a satin bow with a smiling star (`HeroWings Build/Bow`, `Build/Star`) |
| petallayers | bottom | ribbonvow | 2 | 4094 | with ink; three layers of petals, raspberry bloomers |
| heelwings | shoes | ribbonvow | 3 | 2964 | with ink; a golden wing at each heel |
| longvow | gloves | ribbonvow | 2 | 1188 | with ink |
| starchoker | neck | ribbonvow | 2 | 648 | with ink |
| tornjacket | top | limitbreaker | 3 | 3458 | with ink; anime set 5, sewn from words: a training jacket with torn sleeves over a cream shirt |
| mendedknee | bottom | limitbreaker | 2 | 4136 | with ink; one bind with the jacket (`Build/Dojo`) |
| stonerings | shoes | limitbreaker | 2 | 2744 | with ink; a stone ring round each ankle (`Build/Stone`) |
| wristweights | gloves | limitbreaker | 3 | 1732 | with ink; wrapped hands, stone rings that float up the arm in the flight |
| ropebelt | neck | limitbreaker | 2 | 2220 | with ink; a rope with a knot |
| matchshirt | top | setpoint | 3 | 2868 | with ink; anime set 6, sewn from words: a volleyball shirt, on the back a star where a number could stand (`Build/Court`) |
| lastminute | bottom | setpoint | 2 | 3220 | with ink; shorts over dark tights with knee pads |
| courtsqueaks | shoes | setpoint | 2 | 2504 | with ink |
| tapedfingers | gloves | setpoint | 1 | 1344 | with ink |
| hipjacket | neck | setpoint | 2 | 2318 | with ink; the warm-up jacket round her hips, its sleeves are the wings |
| scoutjacket | top | pawcorps | 3 | 5330 | with ink; anime set 7, sewn from words: a fleece jacket over a mustard jumper (`Build/Paw`) |
| bathday | bottom | pawcorps | 2 | 3922 | with ink; wide breeches, a sponge and a tin bucket at the belt |
| tallboots | shoes | pawcorps | 2 | 2752 | with ink; rubber boots, a paw under each sole |
| halfcape | neck | pawcorps | 3 | 1000 | with ink; half a cape over her left shoulder. In the somersault and the landing her thigh comes through it for a moment |
| paddedsuit | top | pilotzero | 4 | 4142 | with ink; anime set 8, sewn from words: cream plates in front, lilac and slate behind (`Build/Pilot`) |
| lightstrips | bottom | pilotzero | 3 | 3460 | with ink; a strip of light down each leg |
| cockpitboots | shoes | pilotzero | 3 | 3134 | with ink; an arrow under each sole |
| switchgloves | gloves | pilotzero | 2 | 1256 | with ink |
| collarring | neck | pilotzero | 2 | 1228 | with ink |
| firstdraft | top | stillwet | 4 | 5144 | with ink; a land's set, sewn from words: a coat of folded sheets (`Build/Fold`), wet ink over one shoulder (`Build/Wet`) |
| kneedeep | bottom | stillwet | 2 | 1148 | with ink; folded shorts, legs of ink |
| paperboats | shoes | stillwet | 3 | 256 | with ink; a folded boat for each foot, a paw under the keel |
| neverdry | hand | stillwet | 4 | 1672 | with ink; a dip pen, the drop at its nib has eyes |
| fruitinside | top | wobble | 4 | 5324 | with ink; a land's set, sewn from words: a clear fluted jacket over a grape bodice (`Build/Jelly`) |
| outofthemould | bottom | wobble | 3 | 4426 | with ink; two clear fluted rings that sag and spring |
| squelch | shoes | wobble | 3 | 2680 | with ink; clear boots, soles are slices of lemon |
| justataste | hand | wobble | 4 | 1738 | with ink; a spoon in which a jellyfish sleeps |
| medals | top | byhand | 4 | 5270 | with ink; a land's set, sewn from words: a breastplate with three thumb prints (`Build/Clay`) |
| cookiecut | bottom | byhand | 3 | 4444 | with ink; flaps with shapes cut out, legs of rolls |
| firsttry | shoes | byhand | 3 | 2823 | with ink; five toes, one whole thumb is the sole |
| flatout | hand | byhand | 3 | 782 | with ink; a rolling pin that prints paws |
| somebodyinside | top | readyornot | 4 | 5448 | with ink; a land's set, sewn from words: a cuddly suit with an open zip and a rabbit in it (`Build/Plush`) |
| creaking | bottom | readyornot | 3 | 1886 | with ink; stuffed legs, a patch on the knee, one behind |
| bedhogs | shoes | readyornot | 3 | 2888 | with ink; two pigs that sleep, their ears nod |
| justincase | hand | readyornot | 3 | 800 | with ink; a safety pin as tall as she is, it snaps |
| cometplate | top | cometunit | 4 | 2266 + 2152 | measured on the grid |
| orbitplates | bottom | cometunit | 3 | 1656 + 1664 | measured on the grid |
| thudboots | shoes | cometunit | 3 | 1688 + 1752 | measured on the grid; a star under each sole |
| bumperfists | gloves | cometunit | 3 | 848 + 884 | measured on the grid; replaces her hand |
| overblown | top | dontletgo | 4 | 3544 | with ink; Overblown: a bodice of two rings of mirror foil, blown up until they touch, two balls for sleeves, a golden ring for a collar |
| fullofair | bottom | dontletgo | 4 | 3776 | with ink; Full of Air: a gown of eight chambers of mirror foil, red and golden in turn like the balloon at the fair that takes people up |
| keepmedown | shoes | dontletgo | 3 | 2672 | with ink; Keep Me Down: the weights one ties balloons to, one for each foot: something heavy, wrapped in silver foil, gathered at the ankle with a frill above it, a heart on the toe |
| pointless | hand | dontletgo | 3 | 1504 | with ink; Pointless: a sword of modelling balloon, twisted by somebody at the fair out of one long piece: a grip, two ears for a guard, a blade that is round at the end |
| thirdcoat | top | nearlydone | 4 | 3460 | with ink; Third Coat: the coat of a painter, and the paint is the coat: sunflower was poured on the shoulders and runs down over coral, coral over blue |
| runsabit | bottom | nearlydone | 4 | 4040 | with ink; It Runs a Bit: the skirt of the painted coat, blue, with coral that comes from above; along its hem it drips |
| bothfeetin | shoes | nearlydone | 3 | 2520 | with ink; Both Feet In: two tins of paint |
| lastbit | hand | nearlydone | 4 | 1436 | with ink; The Last Bit: a tube of paint, rolled up from below down to the very last |
| blacktie | top | taketwo | 4 | 3768 | with ink; Black Tie, White Lie: a tail coat of black satin, cut away in front; two tails behind her that move in pictures, twelve a second |
| cutscenes | bottom | taketwo | 4 | 3888 | with ink; Cut Scenes: a skirt of everything that was cut out of the film: fourteen strips, on each the cat runs |
| onetaketwo | shoes | taketwo | 3 | 2992 | with ink; Take One, Take Two: patent leather with a white spat, and on each toe lies a clapper with a bow at its hinge |
| waitforit | hand | taketwo | 4 | 2772 | with ink; Wait for It: a cream pie on a spring on a stick |
| extrasoft | top | tumbledry | 4 | 3960 | with ink; Extra Soft: the coat that came out of the dryer four times as big as it went in: a collar as wide as her shoulders, sleeves like three balls each, two pompoms |
| shrunk | bottom | tumbledry | 3 | 2272 | with ink; Shrunk in the Wash: knitted trousers that were two sizes larger this morning: a cable down each side, a rolled hem of wool over the knee |
| dustbunnies | shoes | tumbledry | 3 | 1940 | with ink; Dust Bunnies: what lives under every bed, two balls of lint with ears |
| rollwithit | hand | tumbledry | 3 | 2190 | with ink; Roll with It: a lint roller nearly as tall as she is, and everything it has met so far sticks to it: a button, a coin, a feather, a thread, and a very small duck that does not mind |
| otherhalf | top | fallsup | 5 | 5376 | with ink; The Other Half: a coat that is moon at her right and night at her left |
| hightide | bottom | fallsup | 4 | 3438 | with ink; High Tide: wide trousers, night on her right leg and day on her left one, the other way round than the coat |
| onesmallstep | shoes | fallsup | 4 | 3368 | with ink; One Small Step: thick boots with three rings around the shaft, on soles that have been broken out of the moon: golden below, with pores |
| timeflies | hand | fallsup | 4 | 2404 | with ink; Time Flies: an hourglass on a staff, held between two biscuits |
| aurorascarf | neck | - | 5 | 1952 | with ink; Night Curtain: the scarf of her first northern lights |
| candyscarf | neck | - | 4 | 2240 | with ink; Sticky Weather: the scarf of her first sugar rain |
| cometscarf | neck | - | 4 | 2236 | with ink; Catch Me: the scarf of her first shower of stars |
| emberscarf | neck | - | 4 | 2064 | with ink; Still Warm: the scarf of her first ash wind |
| frostscarf | neck | - | 4 | 2392 | with ink; Snow Day: the scarf of her first snow |
| goldenscarf | neck | - | 4 | 2008 | with ink; Five More Minutes: the scarf of her first golden hour |
| onemore | neck | - | 3 | 840 | with ink; One More: knitted by the people at the fires |
| prismscarf | neck | - | 5 | 1696 | with ink; Broken Light: the scarf of her first last light |
| rainbowscarf | neck | - | 4 | 2344 | with ink; Gold Not Included: the scarf of her first rainbow |
| shadowscarf | neck | - | 4 | 2104 | with ink; Not My Shadow: the scarf of her first eclipse |
| thunderscarf | neck | - | 4 | 1248 | with ink; Loose Wire: the scarf of the first thunder she has wrung out of a cloud |
| thunderdrum | hand | - | 4 | 996 | with ink; Count to Three: a drum on a stick, as small children have them: she turns it between her hands, and two balls on cords beat it by themselves |
| comehereyou | neck | - | 3 | 2368 | with ink; Come Here, You: the scarf of Mister Hold, knitted by himself on needles that were far too large, so every stitch is as thick as a finger |
| notafraid | hand | - | 3 | 2000 | with ink; Not Afraid at All: the sword of Sir Thimble |
| oneintheair | hand | - | 3 | 1584 | with ink; One in the Air: three balls, and one hand |
| hisandhers | gloves | - | 3 | 1788 | with ink; His and Hers: two woollen mittens on one string |
| deepbreath | neck | - | 4 | 2352 | with ink; Deep Breath: a ruff of nine cushions of foil |
| nohurry | neck | - | 3 | 2368 | with ink; No Hurry: a thick cord with four beads of fired clay, small, middling, big and biggest, and on them a snail with a suitcase, on its way from the first to the last |
| onetwofour | neck | - | 3 | 1850 | with ink; One, Two, Four: the collar of a very cheap robot, tin and cream, with a key in the back that turns |
| onlyjoking | hand | - | 3 | 2188 | with ink; Only Joking: the mallet with which one rings the bell at the fair, only that it is a balloon, foil, taut, welded all round |
| samefive | hand | - | 3 | 1884 | with ink; From the Top: a banjo with twelve strings, two of them broken and curled up, the drum as white as the moon in an old film |

Beside their drawings: `preview/surge.jpg`, `preview/paperwind.jpg`; flying: `preview/surge_flight.jpg`,
`preview/paperwind_flight.jpg`. Known and left: when she crouches or kneels, the hem of a tunic and the leg below it cut into
each other a little.

A whole set is one picture of 1024 pixels, made in the game when the hero is dressed: no upload, no file but the code. The
numbers of the waves are 22 KB for set 1, none for set 3.
