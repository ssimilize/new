# Fluff Peaks (`fluff`, middle of the land at 0, -1300)

**Draw it from memory:** a bed seen from above. Three white pillows at the north end, and the middle one breathes. A huge cat curled up in the middle, a tower of three llama necks growing out of her circle. A blanket with four folds, two slippers at the south end, a nightstand on the left, and on the right the bed ends in a lake of cloud.
**What it asks of the hands: to be gentle.** Hold, let go, stand still, go on when all breathe out. Speed wakes things up.
Stuff **fluff**; families cindlet, yetikit, frostfly, floelet. `recipe x2.5` = scale; sizes of recipes are measured, other numbers are starting values, **[new]** = to be built.

## 1. The feeling

Early morning that never quite gets going: peach light, lilac shade, a music box far away, and the whole land breathing together, eight beats in, eight beats out, so that the grass of wool leans to and fro.
Over the seam from Toon the ground becomes so soft that your steps stop making a sound; you go in between two slippers as high as houses, and then you see that the hill in the middle has ears.

## 2. The map

Ground words as in `jelly.md`, section 2 (w of a band = half its width, e = how far it blends outside); `ramp x,z,y x,z,y w e` = a band that climbs from the first height to the second.
```ground
base 18
mound 0 -330 420 6; mound -120 330 330 6
table 0 -90 215 24 30                                                                  # where the cat lies
table -300 -470 90 90 60; table 300 -470 90 90 60; table 0 -480 112 24 30              # two pillows, and Nana between them
ramp -440,-220,20 -335,-405,90 14 12; ramp 440,-220,20 335,-405,90 14 12               # ways up to the pillows
ridge -290,205 -100,195 130,205 12 44 32; ridge -290,285 -60,295 130,283 12 44 32      # the four folds of the blanket
ridge -290,362 -140,352 130,365 12 44 32; ridge -290,440 0,446 130,436 12 44 32
table -420 330 112 20 24                                                               # under the Bedwarmer
table -490 -120 75 80 14                                                               # nightstand, a cliff
table 420 190 130 -20 50                                                               # the lake of cloud
table -540 170 60 20 20; table 440 445 70 22 30; table 540 -200 34 22 14
square -535 -340 88 20 14; square 535 -340 88 20 14                                    # beds
ridge -650,-650 650,-650 22 20 50; ridge -650,650 650,650 22 20 50; ridge -650,-650 -650,650 22 20 50; ridge 650,-650 650,650 22 20 50
```
The cloud in the lake is thick as cream: kittens and horses paddle on it, a house sinks to the belly, a hill wades. North is no neighbour: the bed has a headboard **[new]**, brass bars 90 high with morning light between them, and behind them only sky; who squeezes through slides softly back down a pillow.

| # | Place | x, z, r | What stands there |
|---|---|---|---|
| 1 | **The Slippers** | -110, 580, 44 and 110, 580, 44 | two slippers **[new]**, 70 long, left one with a hole in the toe (mouse hole), 6 `fence`, 8 `tree` |
| 2 | **Tiptoe Meadow** | 250, 530, 72 | 20 `cria` lie there chewing; first toy of the law; beside it the bath, a powder box **[new]** with a puff |
| 3 | **The Four Folds** | -60, 325, 40 | on top one canters over four waves; below is a tunnel world, seams with buttons as doors (4 buttons **[new]**, 14 wide) |
| 4 | **The Cat and the Braid** | 0, -90, 215 | `cat` x1.5 with `cat_head` x1.5, `cat_lid`, 2 `cat_paw` that knead, 3 `tail`, `tail_tip`; in her circle 3 `braid` (400 high) with `llama_nap`, `llama_curlers`, `llama_mop` (`mop_down`, `mop_up` when wind comes) |
| 5 | **The Counting Fence** | -310, 90, 45 | `fence` x3; a `cria` with raised hoof has stopped at 3: section 6 |
| 6 | **The Nightstand** | -490, -120, 75 | cliff 60 high, on it `decor_globe` x9 (snows inside when you stamp), `decor_cocoa` x5, a night lamp **[new]**; a drawer: third place of the law. Look-out |
| 7 | **Bolster's Pillow** | -300, -470, 90 | a `yeti` with `yeti_arm`; every 12 s he throws a `cushion` x2 over Nana to the other one; ride on it |
| 8 | **Bolstrid's Pillow** | 300, -470, 90 | the other `yeti`; under her a slide down to the road |
| 9 | **The Comb** | 420, -105, 66 | `comb` (138 high) stuck in the ground across the way to the Moon; between its teeth a kitten walks, a horse squeezes, a house must push one tooth |
| 10 | **The Itchy Mammoth** | -540, 170, 60 | `beast`, `beast_trunk`, 2 `beast_ear`, `beast_lids`: ah, ah, every three minutes CHOO: who stands before the trunk flies as far as the camp |
| 11 | **Mobile Meadow** | 240, 360, 50 | `mobile` with 5 `nap_star` turns 60 above the grass: a merry-go-round for kittens; its box plays slower when you walk slower |
| 12 | **Dandelions** | 440, 445, 70 | 9 `decor_dandelion` x4; blow (updraft, or a house that sighs) and `decor_seed` carry kittens over the lake |
| 13 | **Cocoa Camp** | -260, 555, 54 | 3 `decor_igloo` x3, `decor_cocoa` x3, `decor_dryer` x2: shop for treats and hats; travellers sit here in the evening |
| 14 | **The Ferry** | 285, 65, 32 | `bear` asleep on a `bank`, he drifts across the lake and back in 40 s; if you hum, he takes you to where you look; `calf` on another |
| 15 | **The Pile** | 540, -200, 30 | eight `cushion` x2 on top of each other (144 high): section 7 |

`tree` 70 (pompoms, 26 high), `knoll` 20 half sunk as bushes, `bank` 16 low over the ground as hedges, `wave` 12 lying as combed fur, 6 `bat` asleep under the comb. With a golden rim: cushions, trees, dandelions, slippers (house), buttons, igloos, the cocoa.
```roads
south 0,640 0,540 0,446 0,290 0,150
cat ring 0 -90 240
west -640,0 -420,15 -240,-60
east 240,-90 420,-105 640,-120
pillow_west -300,-10 -375,-90 -395,-185 -440,-220 -335,-405
pillow_east 235,-130 330,-190 440,-220 335,-405
quiet 0,540 120,500 168,420 168,250 200,60
camp 0,540 -190,500 -330,480
```
**Ride check** (horse, from Toon): 0 s slippers; 2 s twenty heads turn; 4 to 8 s four waves; 9 s the hill opens one eye; 13 s the fence; 16 s sneeze on the horizon; 21 s nightstand; 26 s a cushion flies over you; 31 s Nana snores; 40 s comb; 45 s the lake. Longest empty stretch 6 s.
Beds for walking ranches: *Left Side* (-535, -340), *Right Side* (535, -340): there is still room for two in this bed. Grazing: Dandelions, Fold valleys (-80, 240), wool meadow (150, -290), pillow tops.

## 3. Four floors

| Floor | What is there, what one does | At home |
|---|---|---|
| Kitten | **under the blanket**: warm tunnels lit by who lives there, crumbs of toast like boulders, the cat's fur as a jungle with fleas that juggle | **cindlet**, 17 to 22 (little hearths in the tunnels; the blanket glows from inside) |
| Horse | the Four Folds, the ring around the cat, in the morning mist after wings; slow cloud lets a whole herd float | **frostfly**, 4 to 8 (settle on the dandelions, leave ice flowers) |
| House | shake a pillow and it snows down there, push a comb's tooth, be a hot-water bottle: who is cold comes and leans on you | **yetikit**, 6 to 11 (build walls of cushions, invite you to a fight you may lose) |
| Hill | wade through cloud, sit down in the pillows as the fourth one, breathe in time with the land: do it for one minute and *everything* sleeps, also the sneeze | **floelet**, 22 to 3 (rises in the lake as one long arch; hums; answers only somebody as long as itself) |

## 4. The law: fluff is not noticed

Whoever is fluff makes no sound and no head turns, as long as it goes at a walk. A gallop, a jump, and above all a *pop* are heard by everybody within 40 studs. So you choose your size before.
1. **Tiptoe Meadow** (toy, at the seam). Twenty crias. Anybody who comes: twenty heads turn, twenty jaws stop, and with every step they lean a bit further towards you. Bathe in the powder box: none looks. Walk into the middle, become a house: BOO. Twenty llamas in the air, then they laugh and want it again.
2. **Under the Chin** (nice after an hour). Each day the cat lies with her chin on something that belongs to somebody else. Walk while she breathes out, stand while she breathes in, as a kitten. She opens one eye at anybody who is not fluff, sighs, and puts a paw on you, softly; you have to wait until she sleeps.
3. **The Drawer** (masters). In the nightstand, on tiptoe through three compartments: hearing owls of wood **[new]**, a music box that must not stop, marbles. Door one wants a kitten, door two a house, door three a horse, and a pop is loud. Change exactly when somebody else is loud: the Mammoth's CHOO, every three minutes, is heard in here too. In the third compartment lies tomorrow's dream thing.

## 5. Three Hills

Rules of the table: `painted.md`, section 5. All Hills here are scratched *with* the breath: hold while they breathe in, let go while they breathe out.

**A. Nana Eiderdown** (yetikit, *Avalanche Yeti*). Everybody's grandmother: knits, feeds, tucks in whoever sits down. **The friend: +1 Big.** (0, -480): asleep she *is* the middle pillow, with a lace border **[new]** and two needles sticking out.

| Spot | at | twenty | alone |
|---|---|---|---|
| ear | -55, -40 | 6 kittens whisper good morning | 1 kitten |
| tummy | 0, 30 | 3 houses lie down and are rocked | 1 house |
| sole | 0, 88 | 8 horses, walk only: a gallop tickles too much and she kicks | 1 horse |
| under the arm | 80, 0 | 1 hill cuddles up | - |

House: makes the beds: shakes out the land, a wave of fluff runs over it; sit down and be tucked in, then she is near enough. Horse: rolls as a snowball over all four folds; canter beside her. Kitten: she is asleep again already, in the left slipper. **Hollow:** her knitting basket, balls of wool like planets; scarves (hats), a cradle for an egg (it hatches here as fluff in half the time), her cub.

**B. Old Bedwarmer** (cindlet, *Blazefang*). Always has cold feet and blames others. (-420, 330): asleep a bulge under the blanket, red light through the wool, smoke from one buttonhole. He does not itch, he is **cold**: lie down on the spot and stay. Toes (0, 85), back (-30, -20), nose (75, 20), tail (-70, 50); twenty: 6 kittens, 4 houses, 5 horses, 1 hill; alone: kitten, house, horse, -. House: stamps about to get warm, holes with steam: stand in one and you are lifted onto his back. Horse: runs in circles around the camp fire. Kitten: sits in the cocoa up to the chin. **Hollow:** a stove as big as a hall; bread that wants a house to knead it; his cub.

**C. Long Lull** (frostfly, *Aurorawing*). Hums the lullaby of the land and always falls asleep herself before the end. (420, 190), in the lake of cloud: asleep four wings of ice lie on it like floes, snowed over, with a skating bear on one and a lighthouse where her feelers cross. One wing at a time trembles: (-55, -45) kitten, (-55, 45) horse, (55, 45) house, (55, -45) hill; twenty: 6, 6, 3, 1; alone: the first three one after the other. **When she hums, stand still**; whoever moves nods off for four seconds, softly. House: flies low rounds over the shore, hums, stops, looks: be a statue. Horse: from dandelion to dandelion; she lands on the one that nobody shakes. Kitten: folded up among the ice flowers, the only one that melts. **Hollow:** under the ice, where lost songs lie in bottles; one opens your band's missing note; her cub.

## 6. What Baron Most did: the sheep like snowflakes

He needed a soft bag to sleep on, so he took the Big out of the whole cloud flock. Twelve sheep are now as small as snowflakes, the wind blew them into the fur of the cat, and nobody can count sheep any more: rings under all llama eyes, the bear yawns and cannot. **Kind: a flock, and quiet.** Nobody may be woken. (Story things, for each player alone: sheep, bag, Muchling.)
1. *Look:* at the Counting Fence a cria stands with raised hoof; three picture sheep on the board, nine empty places, and nobody comes. She points at the cat.
2. **Listen as a kitten in the fur** (fluff is best: bath at the fence): tiny bleats from four spots: ruff (120, -60), back (-110, -170), hip (-150, -40), tail (30, 60). Go while she breathes out, crouch while she breathes in; otherwise the skin twitches and you slide down, that is all.
3. Three lambs fit on your back at a time. Carry them to the pen, at a walk. After six the cat smiles in her sleep.
4. Their Big lies in the bag, on the cat's shoulder (-60, -215), and on the bag snores a Muchling. Do not wake him, do not pull. Lay down your **house** beside him, soft side up: with the next breath he rolls over onto the better pillow.
5. Now your **kitten** takes the lights out of the open bag, one in each snore: twelve.
6. Slide one into each lamb: pop, **horse**, and it jumps the fence: 4, 5, 6 ... 12. At twelve the whole land yawns, the light goes down as in the evening, everybody sleeps for ten seconds, also you.

*Afterwards for good:* the flock (`decor_sheep` x2) lives in the fold valleys, jumps the fence every evening at 19 and is counted aloud by everybody who stands there; its wool lies about as stuff; wild ones near it do not run away. The Muchling still sleeps, in the camp, with a blanket.
Small ones (half a heart): a button that no longer fits its hole; a lullaby as loud as thunder (a music box as big as a house); a blanket corner too short for seven crias: which of your monsters is warm enough to lie at the end?

## 7. The footprint: a pea

Only as large as a **pea**, and it lies under eight cushions (`cushion` x2, The Pile, 540, -200). From outside nothing is to be seen at all.
Riddle: *the bigger you are, the more it hurts.* A kitten sleeps like a stone up there, a horse turns over, a house sits up, a **hill** cannot lie at all and rubs its back, on that side where the pea is. But under which cushion? Take away the topmost and lie down again. Each cushion you slide small gives you 1 Big and makes the pile lower: so the pile itself pays for the hill, and the last one that hurts is the right one.
Under it a hollow with five toes, warm like an egg. As a **kitten** you curl up in it and it fits exactly. The breath of the land stops for one breath; the whole bed was *its* bed once: the dent in the blanket, the cat, the pillows, everything is seen for a moment around something enormous that gets up on tiptoe so as not to wake anybody, and tiptoes east. To the Moon.

## 8. Champions

| Who, where | Three monsters | Big | The habit |
|---|---|---|---|
| **Dolly Curl**, a `cria` with curlers, on Tiptoe Meadow (250, 500) | cindlet fluff, silklet paint, bubblin jelly | 3 | yawns before she gets bigger. No yawn: smaller. So look at her mouth, not at her body |
| **Sir Dangle**, the `bat`, under the comb (420, -70) | frostfly fluff, batterfly film, lanternling foil | 8 | hangs upside down and shows everything the wrong way round: makes himself long before he shrinks, ducks before he grows |
| **Bolster and Bolstrid**, the two `yeti`, on Bolster's Pillow (-300, -440) | yetikit fluff, castlet clay, floelet fluff | 8 | he throws the big ones (house, hill), she the small ones (kitten, horse). Watch whose arm goes up |

## 9. Weather, hours, the rare thing, ways

- `clear` 60 %; `frost` 22 %: feather snow, tracks of all monsters stay for an hour: read them; `aurora` 10 %: 22 to 3, ribbons that hum, floelets come ashore; `candy` 8 %: candy floss drifts by, eat your way through it.
- Hours: 5 mist and frostflies, 9 the pillow fight begins, 13 nap: for one hour even the yetis sleep and every step is loud; 18 the blanket starts to glow; 21 the llamas put out the lamp on the nightstand.
- **Once a week, the Great Sneeze** (hour from the week's seed; an hour before, the Mammoth's nose starts to run): his longest *ah* lasts two minutes, everybody holds on to something heavy. Then all the fluff of the land is in the air, and under it lies the bare mattress with everything ever lost here: hats, eggs, dream things. In fifteen minutes it has all come down again.
- Ways as in `WAYS.md`. **Way 26, the one with the short cuts** (cindlet): scratches a line in the wool before the four folds. It runs *under* the blanket as a kitten where you ride over it; five buttonholes, four sizes, to the Mammoth and back. You win by changing where it changes.
- **Way 22, the lost baby** (floelet, the legend): a tiny one hugs the Ferry, then the Comb, then you, if you are a hill. Its mother hums in the lake at 22 to 1; between them lies the road, where it must always see somebody huge.
- **Way 17, on your back** (frostfly): your shadow has four wings. Everybody sees it, only you do not. Look into the frozen cocoa on the nightstand, then pop from the biggest you can to kitten.

## 10. Rows for the program (herds: 65 monsters, 18 kittens, 37 horses, 8 houses, 2 old ones)

```spots
gate toon 0 640; gate foil -640 0; gate moon 640 -120; seesaw toon 28 600; seesaw foil -600 28; seesaw moon 600 -92
place slipper_left -110 580 44; place slipper_right 110 580 44; place tiptoe_meadow 250 530 72; place four_folds -60 325 40; place cat_and_braid 0 -90 215; place counting_fence -310 90 45; place nightstand -490 -120 75
place bolsters_pillow -300 -470 90; place bolstrids_pillow 300 -470 90; place the_comb 420 -105 66; place itchy_mammoth -540 170 60; place mobile_meadow 240 360 50; place dandelions 440 445 70; place cocoa_camp -260 555 54; place the_ferry 285 65 32; place the_pile 540 -200 30
hill nana 0 -480 110; hill bedwarmer -420 330 110; hill lull 420 190 105; bed left_side -535 -340; bed right_side 535 -340; bath fluff 178 575 14; bath fluff -255 45 14; print pea 540 -200 1; champion dolly 250 500; champion sir_dangle 420 -70; champion bolster -300 -440
hole left_toe -110 612; hole buttonhole -200 240; hole cats_ruff 125 -20; hole drawer -396 -120; door comb_tooth 420 -130 2; door button -20 325 0; door shake_pillow 240 -400 2
task flock flock -310 90; task button_fit gap 60 245; task loud_box noise 240 330; task short_blanket gap -150 480; task seed_race race 440 420; task pillow_fight sumo -300 -470; task mist_herd herd 150 -290
```
```herds
cindlet 0 8 17-22 -80 240 90; cindlet 0 3 17-22 -200 400 50; cindlet 1 8 17-22 -200 325 80; cindlet 2 1 17-22 -260 555 40
yetikit 1 7 6-11 -300 -470 80; yetikit 2 5 6-11 300 -470 80; yetikit 0 2 6-11 180 -320 40; yetikit 3 1 8-10 150 -290 50
frostfly 1 12 4-8 440 445 90; frostfly 0 3 4-8 240 360 50; frostfly 2 1 4-8 150 -290 60
floelet 1 10 22-3 330 210 100; floelet 0 2 22-3 285 65 30; floelet 2 1 22-3 520 230 60; floelet 3 1 22-1 420 330 60
```
