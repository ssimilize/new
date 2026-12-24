# The Moon (`moon`, middle of the land at 1300, -1300)

**Draw it from memory:** a crescent, open towards the middle of the world. In its arm lies a round biscuit, as large as a market place. On the upper horn four giant hares stand on each other's shoulders, on the lower horn old moons are asleep in a row. In between hang islands like crumbs in the air.
**What it asks of the hands: to jump, and to weigh.** Everything here is light and slow; one aims, waits, lands; and where you stand is as important as how big you are.
Stuff **moon**; families gravitoad, twinklet, orbiton, dawnling. `recipe x2.5` = scale; sizes of recipes are measured, other numbers are starting values, **[new]** = to be built.

## 1. The feeling

Black velvet sky, one white lamp from the side, shadows sharp as scissors, and it smells of biscuits. Sounds come softly, as through a pillow; only landings go *pomm*.
A piece of moon fell into the quilt and nobody has sewn it in properly: you jump over torn threads as thick as trees, the blue goes out above you within ninety studs, your next step lasts two seconds, and there stand four hares, 430 high, who all look at you.
**A sky of its own:** always black, with stars; where one would look for the moon hangs a small quilt of nine squares, the Patchwork from above, bright by day, with lit windows by night. That is the clock.

## 2. The map

Ground words as in `jelly.md`, section 2 (w of a band = half its width, e = how far it blends outside); `ramp x,z,y x,z,y w e` = a band that climbs from the first height to the second.
```ground
base 18
table -40 60 300 12 80                                                                 # the sea of dust in the arm
ridge -220,-430 0,-480 240,-440 410,-300 480,-110 470,60 30 90 70                      # the crescent, 90 high
ramp -420,-345,20 -220,-430,90 20 30; ramp 370,270,20 470,60,90 20 30                  # up over the horns
table 545 170 70 24 24; table 540 -510 84 14 30; ramp 510,-430,16 410,-300,90 15 24    # old moons, dark side and the slide down to it
table -40 60 150 10 10; table -40 60 14 24 8                                           # bed of the biscuit, the point it lies on
table -430 130 112 22 30; table -430 130 54 6 20                                       # Mister Plum in his crater
table 440 400 108 22 24; table -90 -235 102 16 20                                      # under the other two
table 330 60 40 4 14; table 285 5 10 10 8; table 362 112 12 9 8; table 300 118 8 11 6  # craters of the robot
table 190 -150 58 22 20; table -330 -300 54 20 14                                      # oven, hares
square -520 500 88 20 14; square -535 -490 88 20 14                                    # beds
ridge -650,-650 650,-650 22 20 50; ridge -650,650 650,650 22 20 50; ridge -650,-650 -650,650 22 20 50; ridge 650,-650 650,650 22 20 50
```
Grey powder, every step leaves a print that stays until the next night. North and east there is no neighbour: the crust is broken off like a biscuit, crumbs float before it, below are stars; who falls off, falls slowly, laughs, and comes down again from above.

| # | Place | x, z, r | What stands there |
|---|---|---|---|
| 1 | **The Torn Seam** | 240, 565, 45 | 9 `crumb`, threads **[new]** from the quilt; a `hare` with a needle who has been trying to sew for ages |
| 2 | **Crumb Steps** | 120, 555, 48 | first toy of the law: `crumb` tops at y 30, 55, 90, 130; bath beside it (`nest` x5) |
| 3 | **The Biscuit** | -40, 60, 150 | `biscuit` (284 wide) with `face_nap` x0.8 on it, lies on one point and rocks; later `face_wake`: section 6 |
| 4 | **The Night Bakery** | 190, -150, 56 | `oven` (136 high), `peel` that reaches to the biscuit, 2 `baker`, 5 `hare`, `flour` from the chimney: treats |
| 5 | **The Four Hares** | -330, -300, 50 | `giant_strong`, `giant_sleepy`, `giant_baker`, `giant_small` on each other's shoulders, `giant_lids`; 430 high; they lean over to the largest monster |
| 6 | **Crescent Road** | 0, -480, 30 | on the ridge, 90 up; `pole` with `cloth` shows the monster of whoever stood on the small hare last; 9 `lamp` with a real star |
| 7 | **The Telescope** | 405, -305, 55 | `scope` (106 long), its owner `gazer_oh`; turn it with a horse at the wheel, look into any land, see what happens there now, mark it |
| 8 | **The Old Moons** | 545, 170, 70 | 3 `old_nap`, one wakes (`old_wake`) when you hum, and tells in pictures what this land was like last month |
| 9 | **Craters of the Robot** | 330, 60, 60 | `robot` counts them and loses count; `goldfish` for a walk; `lid` in a shaft, frightened (`lid_oh`) |
| 10 | **Dark Side** | 540, -510, 80 | behind the crescent: 24 `crystals` x1 to x4 that only shine while somebody moves, `moth` around a `lamp`, the `cow` grazes here |
| 11 | **Night Shift** | -255, 455, 58 | village in craters: 8 `hare`, `mole` in his jam jar, 4 `stuck` (they fell in and like it), `decor_cheese` x4 as houses: shop for helmets |
| 12 | **Rocket Yard** | 20, 400, 50 | 6 `rocket` in a row, `decor_ufo` on `decor_ufo_pad` x2: race around the crescent |
| 13 | **The Toy Station** | 110, -330, 45 | `station` (80 wide) hangs at y 280 above the ground, `duck` circles it: Great Cup in its drum |
| 14 | **Sky Stairs** | -215, 305, 40 | foot of 12 islands, `isle_crater` and `isle_biscuit` in turn, y 45 to 270, once around the biscuit to the station; second place of the law |

`rock` 90, `crystals` 60, `lamp` 26, `dust` 8 hanging low, `decor_star` 30 lying about. With a golden rim: rocks (four sizes), crumbs, crystals, `decor_cheese`, rockets (house), lamps, old crusts.
```roads
west -640,-120 -420,-80 -300,20 -212,40
south 240,640 240,500 130,340 60,205
disc ring -40 60 176
crescent -212,40 -290,-170 -420,-240 -420,-345 -220,-430 0,-480 240,-440 410,-300 480,-110 470,60 370,270 240,340 130,340
bakery 132,40 185,-20 188,-90
dark 410,-300 510,-430
night -90,230 -215,305 -255,390 -430,370
```
**Ride check** (horse, moon steps, from Painted): 0 s threads, needle hare; 4 s crumbs; 9 s rockets hum; 13 s the biscuit rocks; 18 s flour from the chimney; 24 s a hill with ears nods; 29 s hares lean over; 36 s flag; 45 s telescope; 52 s slide to the Dark Side; 60 s old moons. Longest empty stretch 7 s.
Beds for walking ranches: *Earthlight* (-520, 500), *Lullaby* (-535, -490). Grazing: dust sea south (60, 290), Dark Side, crescent ridge, crater field.

## 3. Four floors

| Floor | What is there, what one does | At home |
|---|---|---|
| Kitten | in the crust: tunnels with chocolate walls, lamplighters' cupboards, the works of the robot; switch single stars off and on | **twinklet**, 19 to 1 (sit in the lamps instead of the stars; bloom makes them glow) |
| Horse | the dust sea in leaps of forty studs, the crescent as a race track, craters as trampolines | **gravitoad**, 10 to 16 (sit in craters; everything small rolls towards them) |
| House | floating rocks as moving steps: catch one, push it (it goes on for ever), build a chain; lasso one down | **orbiton**, 2 to 8 (circle each other in pairs; join in as a third) |
| Hill | heads among the islands; hand a friend up to the station, turn the telescope alone, lay an ear on the ground and hear all nine lands | **dawnling**, 4 to 7 (stands on the crescent and waits for the first light of the Patchwork; comes to a hill that waits with it) |

## 4. The law: moon jumps three times as high

About kitten 18, horse 42, house 48, hill 60 studs, and slowly: in the air you can still change your mind, and your size (small: further; big: down at once).
1. **Crumb Steps** (toy, at the seam). Four floating crumbs, each a little too high for anybody who is not of moon. In the bath, out, *pomm, pomm, pomm*, and from the last one you see the whole crescent.
2. **Sky Stairs** (nice after an hour). Twelve islands around the biscuit; five of them drift, so one waits. Jump as a horse, become a kitten at the top of the arc, float across, land. Below everything is soft: a fall costs only the way.
3. **On the back of the Moon** (masters, from section 6 on). At 19 the fresh moon leaves the biscuit and climbs past island 7, the station and the head of the small hare. Three chances to jump on. Who sits up there rides for six minutes over all nine lands, 700 up, sees who is big tonight, and gets off where they like.

## 5. Three Hills

Rules of the table: `painted.md`, section 5. Hills of the Moon do not feel scratching; they feel **landings**: jump on the spot from as high as you can.

**A. Mister Plum** (gravitoad, *Event Horizon*). So heavy that things roll towards him, and terribly embarrassed about it; he gives everything back, sorted. **The friend: +1 Big.** (-430, 130): asleep a violet hill in a crater, on his head a little lake of light in which the `goldfish` swims.

| Spot | at | twenty | alone |
|---|---|---|---|
| eyelid | 40, -60 | 6 kittens land one after the other: a tune | 1 kitten |
| back | -40, -10 | 3 houses at the same time | 1 house |
| toe | 60, 70 | 6 horses | 1 horse |
| chin | 85, 0 | 1 hill lets itself fall | - |

House: opens his mouth, all loose Big leans towards him: hold on to something larger. Horse: leaps enormously high; his shadow shows where he lands: stand there, as a house. Kitten: rolls into the sea of dust and pulls it over himself; three dents, one breathes. **Hollow:** his collection, sorted by colour: everything that ever got lost on the Moon, also your hat; his cub.

**B. Grandmother Orbit** (orbiton, *Planetitan*). Tells everybody they have grown, whatever size they are. (440, 400): asleep the last and largest in the row of old moons, seven `rock` with toys on them circle her. Spots: north (0, -70), south (0, 70), belt (-60, 20), crown (20, 0); there is **no way up except by jumping onto a circling rock** and getting off in time. Twenty: 5 kittens, 5 horses, 3 houses, 1 hill; alone: kitten, horse, house, one after the other, -. House: walks through the row of moons, who all wake and get in the way. Horse: rolls once along the crescent; roll in front, brake as a house. Kitten: hides in her own ring of rocks and plays being one. **Hollow:** a planetarium: all monsters that players of this server have sent to the stars; her cub.

**C. Tall Nod** (twinklet, *Constellhare*). Night watchman since for ever, falls asleep in the middle of every sentence. (-90, -235): asleep a round hill with two towers (ears) and lamps that make a constellation. Three of twelve stars on him light up: **all three must be landed on at the same moment**, then the next picture. Twenty: hill, houses, kittens on (0, -60), (-60, 30), (55, 30), horses on (0, 80); alone: your kitten, horse and house at once, you tap, they jump. When he nods it is dark for four seconds: remember where you stood. House: goes his round with a lantern; hop from light to light. Horse: jumps from lamp to lamp. Kitten: is one star too many in the sky; the one that yawns. **Hollow:** the cupboard with spare stars; take one home: a lamp for ever; his cub.

## 6. What Baron Most did: the safe on the biscuit

Each evening the hares bake the moon and push it onto the biscuit, which lies on one point like a scale; it cools, rolls to the rim and goes up. Baron Most has put his iron safe **[new]** on it, halfway out on the side of the oven, to have the moon rolling straight into his bag. It weighs like a hill. So the biscuit slants, the moon rolls back into the oven every night, hares slip about, and **no land of the Patchwork has a moon.** **Kind: balance.** The safe has no golden rim, it is screwed shut and his own: it cannot be made small. (Safe, biscuit and moon are story things: each player has them for himself; the horse and the house may be friends.)
1. *Look:* stars are baked into the biscuit along a line through the middle: star 1 halfway, star 2 on the rim, both sides. The safe stands on star 1.
2. Everybody's first idea: a hill on star 1 opposite. That is level, but then you have nothing left. The better one: **a house on star 2 and a horse on star 2** (3 x 2 + 1 x 2 = 8 x 1). It needs only four Big.
3. Level! Trumpets of flour, the oven opens, the peel lays the moon in the middle (`fresh` x0.5, it weighs like a horse).
4. It rolls slowly outwards, towards your house. So your **horse walks inwards** at the same pace, from star 2 to star 1 to the middle: they pass each other. Too fast or too slow and it rolls home; the baker shrugs and gives it to you again, still warm.
5. Now the moon lies on the rim beside your house. Everybody looks at you. **Jump off.**
6. The safe crashes down on its side, the rim shoots up, and the fresh moon flies, higher than the hares, into the sky. The safe slides backwards into the oven and comes out as a tin of biscuits. That is the seesaw you live by, once for the whole world.

*Afterwards for good:* every evening at 19 a moon rises over **all nine lands**, with moonlight, moon shadows and people on it; `face_wake` lies awake on the biscuit and rocks with whoever plays on it, a scale for ever, free for everybody, with 24 rocks of four sizes beside it.
Small ones (half a heart): a lamp whose star is as big as a house and blinds the whole street; a rocket with a passenger too heavy (which of three hares becomes a kitten?); the robot's key too stiff for a horse, too small for a house: two horses.

## 7. The footprint: a pinhead

The smallest. It is so small that even a kitten cannot see it, and it lies in a field with 1,999 craters. The robot counts them, says 1,999, scratches his head, and starts again: he knows that there is one more.
Riddle in three looks. **Far:** at midnight the four hares stop looking at you. All four look at one spot, and whoever stands on the head of the small one can follow: the craters of the robot. **Middle:** as large as you can, jump there from as high as you can. The dust rises and sinks slowly, slowly, covers everything smooth; only at (338, 48) it does not settle: there a light comes out, thin as a thread. **Near:** a kitten lays its ear on it. A heart is beating. It beats exactly like the small thing that has been sitting on your shoulder since the first minute, and that now hides behind your neck.
Look along the thread through the telescope: it ends at your own doorstep.

## 8. Champions

| Who, where | Three monsters | Big | The habit |
|---|---|---|---|
| **Admiral Glass**, the `goldfish`, craters (300, 30) | gravitoad moon, bubblin jelly, inklet ink | 3 | remembers for three beats, then begins again from the beginning, and his beginning is always a horse: two beats of anything, horse. Count to three and have the house ready |
| **Nineteen-Ninety-Nine**, the `robot`, craters (372, 80) | orbiton moon, lodebug foil, brassling clay | 8 | counts upwards: kitten, horse, house, hill, and leaves out one number, all fight long the same. Find it. House you answer with a hill, or the kitten is used up when the hill comes |
| **Master Crust**, the `baker`, before the oven (150, -85) | dawnling moon, cindlet fluff, castlet clay | 8 | changes his mind at the last moment, as only moon can; but only when his ears stand up. Ears down: believe him |

## 9. Weather, hours, the rare thing, ways

- `clear` 60 %; `comet` 20 %: a rain of `meteor`, each leaves a warm crater with something in it; stand under one as a house and catch it; `shadow` 10 %: the Patchwork passes before the lamp, five minutes of true darkness, crystals sing; `aurora` 10 %: the ridge is ringed with ribbons one can run up.
- Hours: 4 dawnlings on the ridge; 10 toads; 15 the hares get up and knead; 19 the moon rises, lamps; 0 the four hares look, and the `cow` takes her run-up on the Dark Side and jumps over the fresh moon: be on her back.
- **Once a week, Old Moon's Night** (hour from the week's seed; the old moons hum an hour before): for fifteen minutes nothing weighs anything, all over this land. Houses, rocks, hares, sleeping Hills, all rise slowly, turn, bump softly, and every place that is out of reach is in reach. A gong, and everything sinks back, a little to the left of where it stood.
- Ways as in `WAYS.md`. **Way 12, the level plank** (orbiton): somebody sits on the far end of the biscuit and wants to see-saw. Be exactly as heavy as it is, up, down, until it slides over to you.
- **Way 16, one player too many** (dawnling, the legend): at 5 somebody stands on the crescent in your helmet and your clothes, with a tail, and does what you do one beat late. Three sizes in three beats, and it is tangled.
- **Way 30, the star child** (dawnling): the moon seesaw throws the giant who looks up at the stars; for one day she is a constellation over your home, and next to her winks a smaller star. In the morning both land on the biscuit, she as she was, with somebody on her back.

## 10. Rows for the program (herds: 63 monsters, 16 kittens, 37 horses, 8 houses, 2 old ones)

```spots
gate fluff -640 -120; gate painted 240 640; seesaw fluff -600 -148; seesaw painted 268 600; bath moon 175 505 14; bath moon -585 -60 14; bed earthlight -520 500; bed lullaby -535 -490; print pinhead 338 48 0.5
place torn_seam 240 565 45; place crumb_steps 120 555 48; place the_biscuit -40 60 150; place night_bakery 190 -150 56; place four_hares -330 -300 50; place crescent_road 0 -480 30; place telescope 405 -305 55
place old_moons 545 170 70; place robot_craters 330 60 60; place dark_side 540 -510 80; place night_shift -255 455 58; place rocket_yard 20 400 50; place toy_station 110 -330 45; place sky_stairs -215 305 40
hill plum -430 130 110; hill orbit 440 400 105; hill nod -90 -235 100; champion glass 300 30; champion ninety_nine 372 80; champion crust 150 -85
hole chocolate_tunnel 95 170; hole jam_jar -240 470; hole lamp_cupboard -20 -372; hole robot_works 352 30; door shaft_lid 285 5 2; door oven_flap 215 -92 0; door drifting_rock -215 250 2
task safe balance -40 60; task big_star light 60 -470; task heavy_rocket balance 20 400; task stiff_key gap 372 60; task crescent_race race 20 370; task rock_push sumo 60 290; task toad_drive herd 60 290
```
```herds
gravitoad 1 12 10-16 60 300 80; gravitoad 0 3 10-16 330 60 50; gravitoad 2 2 10-16 -300 270 40; twinklet 0 9 19-1 0 -480 90; twinklet 1 7 19-1 -200 -380 60
orbiton 2 4 2-8 480 -500 90; orbiton 1 9 2-8 540 -510 90; orbiton 0 2 2-8 545 170 50; orbiton 3 1 3-5 560 -340 50
dawnling 1 9 4-7 240 -440 70; dawnling 0 2 4-7 420 -300 40; dawnling 2 2 4-7 470 0 50; dawnling 3 1 5-7 480 -110 40
```
