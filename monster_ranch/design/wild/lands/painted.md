# Painted Forest: the palette

East of the middle, world middle (1300, 0). Stuff **paint**. Families mossbun, silklet, prismite, aurowl. **What it asks of the hands: draw.** Wherever you ride as paint you leave a line, and lines are roads, pictures and answers.
Units as in `CONTRACTS.md`: x east, north is -z, water at y 0. `recipe x2.5` = scale; sizes of recipes are measured, all other numbers are starting values. **[new]** = to be built.

## 1. The feeling

Warm late-morning light on linen, brush strokes as thick as an arm, a wet *shlupp* under every step and one piano note for each thing that gets its colour.
Over the seam from Toon the ink stops and everything is a pencil drawing on cream cloth; you take one step, the tree beside you splashes into pink with a note, and behind it stands a brush as tall as a mountain in a glass of water.

## 2. The map

A child draws: **a painter's palette. One hole in the middle with a brush in it, four fat tubes in the corners, four rivers of colour running to the hole, and four seasons between the rivers:** spring in the west (towards Toon), summer south, autumn east, winter north.

Ground words as in `jelly.md`, section 2 (w of a band = half its width, e = how far it blends outside). One more: `ramp x,z,y x,z,y w e` = a band that climbs from the first height to the second.
```ground
base 14
mound -330 300 260 14; mound 430 -40 300 26; mound 300 480 160 8; mound 540 280 150 16
table 10 -440 170 78 18; ramp -140,-470,78 -430,-470,34 26 14                         # Winter Shelf, Long Stroke
table -320 90 110 24 16; table -320 90 78 36 10; table -320 90 48 48 10               # Blossom Steps
table -430 -150 80 30 22; table -430 -150 58 6 40                                     # Smear Bowl
table -450 270 112 20 40; table 470 -150 112 30 40                                    # under two of the Hills
table 350 -500 80 40 20; table 420 80 84 30 30; table 60 345 95 12 30; table -230 480 60 16 20; table 300 450 78 18 20
ridge -520,-520 -330,-300 -190,-210 -70,-90 13 -5 12; ridge -520,520 -330,380 -210,230 -70,130 13 -5 12
ridge 540,520 400,380 280,230 150,130 13 -5 12; ridge 580,-490 420,-360 290,-200 150,-90 13 -5 12
table 40 20 118 -24 34; table 40 20 54 6 10; square -530 -315 88 20 14; square 110 540 88 20 24      # Thumb Lake, the glass, two beds
ridge -650,-650 650,-650 22 20 50; ridge -650,650 650,650 22 20 50; ridge -650,-650 -650,650 22 20 50; ridge 650,-650 650,650 22 20 50
```
The hole is **Thumb Lake** (24 deep, four colours that swirl and never mix; a hill wades through it, eyes above water). North, the **Winter Shelf** is a cliff of 60 studs, white on top, icicles of paint below. East there is no neighbour: the last 20 studs are bare linen that hangs down like a tablecloth into white; who jumps is pencilled back onto the edge.
Rivers are 26 wide: a house lies across as a bridge, a horse with a run-up on its own trail jumps it. The ring crosses them on four fixed bridges; where the Year Road meets them there is only a ramp and a friendly shore.

| # | Place | x, z, r | What stands there |
|---|---|---|---|
| 1 | **Linen Gate** | -560, 0, 50 | `picture` x0.45 upright and empty as a gate, `film` stretched in it: you tear through (`picture_torn`), that is the first colour. 6 `tree` in pencil, 2 `decor_easel` x1.5 with a drawing of the land: the map |
| 2 | **Smear Bowl** | -430, -150, 80 | half-pipe, first toy of the law; bath beside it: `decor_puddles` x5; 4 `stroke` on the rim |
| 3 | **Blossom Steps** | -320, 90, 110 | three round terraces (24, 36, 48), on top the `rabbit` (130 high), 14 `tree` spring, 5 `cloud` lying low as hedges |
| 4 | **Sunflower Hall** | 60, 345, 95 | 26 `decor_sunflower` x3 to x5 in rings that turn to the largest monster near; the `bear` of leaves in the middle asks for honey: a race |
| 5 | **The Plates** | -230, 480, 60 | the hedgehog's picnic: table **[new]** 40 x 12, 24 white plates **[new]**, `food_melon` x2, `hedgehog` x0.35; a mouse hole under the cloth |
| 6 | **Tube Town** | 300, 450, 78 | 9 `decor_tube` x3 as houses (doors in the cap), 2 `decor_wall` x2.5, `decor_can` x3 as the well, 4 `decor_palette` x2 as market tables, `decor_swing` x2: shop for dyes |
| 7 | **The Lion** | 420, 80, 84 | `lion_sketch`, later `lion` (155 high): wrong-size problem, section 6 |
| 8 | **The Wet Edge** | 575, 70, 45 | the fox, `fox_body` + `fox_head` (190 high), beret, paints the rest of the world; 5 `heap`, one with `heap_face` |
| 9 | **The Two Portraits** | 350, -500, 80 | `lady` and `hat` (102 high) in a gallery without walls: 3 `decor_frame` x4, floor `film`; they lean out and gossip |
| 10 | **Winter Shelf** | -90, -400, 60 | the snow `owl` (110 high) looks over the cliff, `decor_falls` x5 = frozen fall over the edge, 9 `tree` winter, crystals **[new]** |
| 11 | **Long Stroke** | -285, -470, 30 | slide of 290 studs from the shelf over the rose river, second place of the law |
| 12 | **The Brush** | 40, 20, 52 | `glass` + 3 `trunk` + `tip`: 430 high, seen from half the Patchwork; `decor_swirl` x4 in the water; third place of the law |
| 13 | **Four Tubes** | corners at 540 | `decor_tube` x8 lying (64 long), squeezed: rose (NW), yellow (SW), red (SE), blue (NE) |

`tree` 150 in all, colour by season; `cloud` 14; `leaf` only as particles; 40 `heap` x0.3 to x0.6 as bushes. With a golden rim (slide on them): 24 plates, 9 tube houses, 26 sunflowers, 30 heaps, all `tree` (natural house, 3 lights).
Ways are strokes 18 wide in ochre (below): one ring around the lake, four spokes to the seams, the loop **Year Road** through all seasons.
**Ride check** (horse, 60/s, from Toon): 0 s gate tears; 3 s bowl, somebody shoots out of it; 6 s rabbit above; 8 s lake and Brush; 12 s river bridge, bear sings; 17 s Tube Town smoke; 24 s lion; 27 s fox; 34 s portraits call down; 40 s icicles, owl; 47 s down the Long Stroke. Longest empty stretch 7 s.
```roads
west -640,0 -500,-30 -400,-48 -250,-48 -175,0
north 240,-640 230,-480 230,-320 120,-180
south 0,640 -8,460 -78,345 -10,230
east 255,20 330,-25 450,-22 575,-10
lake ring 40 20 215
year -175,0 -190,200 -250,330 -130,390 -78,345 170,260 200,380 380,330 390,200 320,130 330,-25 340,-120 330,-290 230,-320 200,-240 -20,-245 -230,-160 -250,-48
```
Beds for walking ranches: *Spring* (-530, -315), *Summer* (110, 540). Grazing: Blossom meadows (-250, 210), Summer grass (190, 330), Leaf floor (330, -60), Snow field (150, -330).

## 3. Four floors

| Floor | What is there, what one does | At home |
|---|---|---|
| Kitten | under the tablecloth, between bristles, in paint tubes; crystals grow where light falls through a hole in the linen: bring light (bolt, comet, a friend's lamp) and the wall sings a tune back; 4 mouse holes | **prismite**, 10 to 15 (noon light in the crystal cracks, foot of the shelf and Tube Town) |
| Horse | the Year Road: every season has its gait (petals, bees, leaves to burst through, ice); river jumps; bloom makes a pencil tree carry fruit | **mossbun**, 5 to 11 (grazes behind the season: spring at 5, summer 7, autumn 9) |
| House | tree crowns are a second meadow at y 40; push frames upright, lie across a river; hang in the wind between two trees | **silklet**, 18 to 23 (moths on the crowns, come down to the lamp of a tube house) |
| Hill | from up there the land *is* a painting: what players drew today is seen only from here. Wade the lake, turn the Brush by a quarter: paint rain in one season | **aurowl**, 22 to 4 (sits on the Brush tip or on the owl's head; only looks at who is as tall as she is) |

## 4. The law: paint slides on its own trail

You leave a wet line (as wide as your body, 20 s). On your own line there is no friction, and speed adds up to 2.2 times your run.
1. **Smear Bowl** (toy, at the seam). Up one wall, back over your own line, higher; the fourth swing throws you out over the rim onto a `cloud` with a star. Everybody understands it by falling in.
2. **Long Stroke** (nice after an hour). First run lays the line, the second one is a slide: 290 studs, the lip at (-430, -470), over the rose river onto the far bank. With a friend's line beside yours you may change lines. Record flag by size; a hill slides here once and the whole server feels it.
3. **The Screw** (masters). A groove **[new]** winds three times around the Brush, y 6 to 210. One lap is not enough speed; draw lap one, use it for lap two, change to kitten in the air for the narrow third. On top one stands on the tip and paints the sky: a line that everybody sees until midnight.

## 5. Three Hills

Itchy places: studs from the middle of the Hill. "Twenty" = who is wanted there at the same time when many are there; "alone" = one player with a team of three (never more than 4 Big together, so it works with 5 to 11 and leaves a light to change your mind). A dash: that place does not itch today.

**A. Grandfather Umber** (mossbun, *Thornbuck*). So polite that he has not moved for a hundred years, because birds nest in his antlers. **The friend: +1 Big.** Lies at (470, -150) under orange `tree`s; asleep a hill of leaves, two bare crowns above it are `antlers`; when he is woken they blossom (`antlers_bloom`).

| Spot | at | twenty | alone |
|---|---|---|---|
| ear | -40, -60 | 6 kittens crawl in and hum | 1 kitten |
| back | 20, 10 | 2 houses roll | 1 house |
| belly | -70, 30 | 8 horses run circles, their lines become the scratch | 1 horse, three circles |
| chin | -90, -20 | 1 hill lifts it | - |

House: carries the nests on his head and storms *carefully*, stops before every tree: stand in his way as a tree-high house. Horse: jumps the red river there and back; follow on his own wet line. Kitten: hides among 12 fallen antler buds; the one that says sorry is him. **Hollow:** an orchard under the roots where all four seasons hang on one tree; 3 prismites, his cub, one bird's egg that wants a sitter.

**B. Madame Gouache** (silklet, *Jadelumen*). Vain, wants to be looked at, wakes at once if nobody does. At (-450, 270): asleep two flower fields that are her wings, a mirror line through the middle; the fields breathe. Spots: left wing (-60, 0) and right wing (60, 0) must be scratched **by the same size at the same time** (twenty: 5 horses each; alone: 1 horse each), feeler (0, -70) 4 kittens / 1 kitten, tail (0, 80) 1 hill fans her / -. House: flies low circles and comes down to whoever stands still and looks up. Horse: shows the same loop twice, the third time she leaves it out: wait there. Kitten: a dab on a petal; she cannot help posing when you turn away. **Hollow:** a wardrobe of cocoons, dyes, her cub.

**C. Old Facet** (prismite, *Radiolith*). Repeats everything two seconds late and thinks it was his idea. At (80, -460) on the shelf: asleep a heap of ice blocks, each shows another colour of you. Spots: top (0, -20), cheek (-60, 20), elbow (70, 10), sole (0, 80): **they chime a tune of four notes, and itch in that order**; twenty: 5 kittens, 5 horses, 3 houses, 1 hill all at once; alone: kitten, horse, house, one after the other. House: repeats the way *you* ran two seconds ago: lead him around the owl into the frozen fall. Horse: breaks into three images, only one has a trail. Kitten: rings like a glass when you hum. **Hollow:** a kaleidoscope room, you in all four bodies at once; his cub; a dream thing (a shy lamp).

## 6. What Baron Most did: the brush as thin as a match

He has sucked the Big out of the fox's brush. Autumn is still a pencil drawing, and she has been dabbing at the lion for weeks: one hair is orange. **Kind: the right width of a line.** Nothing here has to be made small. (Lion, brush and orange pan are story things: each player has them for himself; friends see and help.)
1. *Look:* the lion is `lion_sketch`; the fox (190 high) holds a brush as big as a kitten, dips, dabs, sighs, holds it out to you.
2. *Orange pan* at (330, 150), 40 wide: walk in, you are paint. A small lion on her easel shows three widths: thick mane, middle body, two dots.
3. **Mane:** ride the ring around the head as a **house** (line 26 wide). A horse's line leaves gaps, a hill's runs over and she wipes it off with her paw, laughing. Counted on cells of 8 studs, 80 % is enough.
4. **Paws and tail:** six curves as a **horse**, in one go each: your own wet line carries you round the bend.
5. **Eyes:** a **kitten** climbs the nose (moon, plush or a friend's back) and sits down once in each eye. Left. Right. He blinks.
6. He sneezes a Muchling out of his mane, its bag bursts, 8 lights: slide them **into the brush**. It pops, hill-sized, you hang on the tip and she pulls one stroke over the whole east.

*Afterwards for good:* autumn has its colour (`lion`, all `tree` there), the lion lets you sit in his mane and carries you once a day around the Year Road, and the fox lends her brush: what you draw as a hill at the Wet Edge stays until next week, for everybody.
Helpers: three friends can take one width each. Small ones (half a heart): a river whose bridge is a doll's bridge; a sunflower that shades the washing of Tube Town; a frame too narrow for its bear cub.

## 7. The footprint: a plate

After lake, pond, pool, puddle and tub it is only as large as a **plate**, at (-230, 480), and 24 plates lie on the hedgehog's table. All white, all round, all the same.
Riddle: *everything here takes colour, except this one.* Ride as a horse in wet paint along the table (or wait for paint rain): 23 plates become coloured, one stays white. Go near as a kitten: it is not a plate, it is a hollow in the linen with five toes, warm. Sit in it: one breath of silence, the pencil line of an enormous animal runs once around the horizon and is rubbed out from the head down, until only a paw is left. It points south, to the coin.

## 8. Champions

| Who, where | Three monsters | Big | The habit |
|---|---|---|---|
| **Bristle**, the hedgehog, at the picnic table (-230, 455) | mossbun paint, mochibun plush, scarabit clay | 3 | climbs stairs: kitten, horse, house, horse, kitten. Answer horse, house, kitten, house |
| **Umber Cub**, the bear cub `cub`, at the lion's paw (360, 40) | aurowl paint, inklet ink, dawnling moon | 3 | sulks: the body that cost him a star he does not touch again until he loses the next one. Two bodies are left, and he must change: now you know what comes |
| **The Lady in the Frame**, `lady`, at (335, -500) | silklet paint, floelet fluff, eclipsette film | 8 | smiles when she goes small next; and after every star she loses she hides as a kitten: have a horse ready |

## 9. Weather, hours, the rare thing, ways

- `clear` 60 %; `rainbow` 20 %: paint rain, all dry lines shine again, pencil things take a colour nobody chose; `golden` 12 %: 17 to 19, shadows are drawn in one long stroke; `prism` 8 %: last light, every crystal draws a line to the next, prismites come out.
- Day: noises of brushes. Dusk at 19: fireflies (`firefly`) join to `cat_line`, a cat's face over the lake that winks at one player. Night: everything you painted glows faintly, everything else is white chalk on blue.
- **Once a week, Varnishing Day** (hour from the week's seed, the fox hangs her beret on the Brush ten minutes before): she rubs the whole land out. Fifteen minutes everything is pencil; twenty players ride it full again; whose line touched the most things gets the beret (`hat_beret`). The picture hangs in Toon for a week.
- Ways as in `WAYS.md`. **Way 23, the herd you led** (mossbun): a herd stands at the yellow river (-265, 300), and paint sticks to toes. Lead it over from spring to summer, one size bigger than the largest of them; on the other side one turns round.
- **Way 8, the missing note** (prismite): the crystals at the foot of the shelf (40, -235) hum a chord of three with a hole in it. Set your three in front of them, slide them through the octaves; when it is right, the wall sounds, and one piece of the wall comes out to sing along.
- **Way 29, the yawn that arrives** (aurowl, the legend): from 0 to 3 a yawn drifts from the snow owl along lion, bear, rabbit; on the tip of the Brush somebody has wide-open eyes. The last gap, over the lake, wants a hill.

## 10. Rows for the program

`door name x z size` = a passage that wants this size; `task name kind x z`. Herds: 64 monsters (15 kittens, 39 horses, 8 houses, 2 old ones); outside its hours a herd sleeps in the same ring, half as many are drawn.
```spots
gate toon -640 0; gate moon 240 -640; gate film 0 640; seesaw toon -600 28; seesaw moon 268 -600; seesaw film -28 600
place linen_gate -560 0 50; place smear_bowl -430 -150 80; place blossom_steps -320 90 110; place sunflower_hall 60 345 95; place the_plates -230 480 60; place tube_town 300 450 78
place the_lion 420 80 84; place wet_edge 575 70 45; place two_portraits 350 -500 80; place winter_shelf -90 -400 60; place long_stroke -285 -470 30; place the_brush 40 20 52
hill umber 470 -150 110; hill gouache -450 270 110; hill facet 80 -460 105; bed spring -530 -315; bed summer 110 540; bath paint -500 -75 16; bath paint 330 150 20; bath paint 245 -60 14; print plate -230 480 2
champion bristle -230 455; champion umber_cub 360 40; champion lady 335 -500
hole under_the_cloth -245 490; hole bristle_hall 60 32; hole tube_cellar 318 470; hole icicle_crack 40 -245
door rose_bridge -190 -245 2; door frame_stuck 260 -430 2; door cap_door 270 420 0
task brush_match line 420 80; task doll_bridge gap 345 280; task sun_shade light 330 400; task frame_cub gap 395 -470; task year_race race 60 300; task moth_drive herd 150 -330
```
```herds
mossbun 1 9 5-11 -250 210 90; mossbun 0 4 5-11 -200 300 40; mossbun 1 8 9-17 330 -60 70; mossbun 2 2 5-11 -190 110 40
silklet 1 8 18-23 190 330 90; silklet 0 3 18-23 300 450 50; silklet 2 3 18-23 -280 180 70; silklet 3 1 20-22 -450 270 60
prismite 0 6 10-15 150 -300 60; prismite 1 7 10-15 150 -330 90; prismite 2 2 10-15 290 -440 40; prismite 1 3 10-15 250 480 40
aurowl 1 4 22-4 -90 -380 80; aurowl 0 2 22-4 60 -20 30; aurowl 2 1 22-4 350 -430 50; aurowl 3 1 0-3 40 20 30
```
