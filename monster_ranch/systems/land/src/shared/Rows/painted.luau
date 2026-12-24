-- The Painted Land, what stands where: design/wild/lands/painted.md, section 2. The words: shared/Things.luau.
-- Not here: the Hills, homes, champions, mouse holes, baths (their spots stay free), and what has no recipe yet (the picnic table
-- and its plates, the crystals, the groove around the Brush). Seasons: spring west, summer south, autumn east, winter north.
-- The groups, in the order of the rows:
--   the Brush in its glass with four swirls; the four paint tubes in the corners, squeezed into their rivers
--   the Linen Gate: the upright picture, six trees, two easels with the map of the land
--   the Smear Bowl: strokes on the rim, balls left in the dip, the cloud with the star one is thrown onto, dabs at the bath
--   the Blossom Steps: the rabbit, fourteen trees, five low clouds, nests and eggs
--   the Sunflower Hall: the bear, two rings of sunflowers, two cubs who also want honey
--   the Plates: the cloth, palettes for plates, the food, the hedgehog who asks to the picnic
--   Tube Town: tube houses, the well, two walls, market palettes, two swings, spilled cans
--   the Lion's head, the easel with the small lion beside the orange pan, paint pots
--   the Wet Edge: the fox, her heaps (one looks at you), the canvases she is at
--   the Two Portraits: lady and hat, three frames around a floor of colour, two small frames set down
--   the Winter Shelf: the owl, the frozen fall, icicles of paint, winter trees, snow heaps
--   the Long Stroke: a trail of blots down the slide, markers at both ends
--   around the three sleeping Hills: orange wood, flower fields, snow
--   three hedgehogs around a splash
--   along the ways, by season: spring (west), summer (south), autumn (east: still pencil drawings), winter (north)
--   what grows by itself: everywhere first, then each season in its own quarter
return [[
at glass 40,20 x1.05 up-6 far
on trunk 0,2,0
on trunk 0,106,0
on trunk 0,210,0
on tip 0,314,0
ring decor_swirl 4 40,20 82 horse x2.2 float spin0.15 from45 to405

at decor_tube -505,-505 up26 x8 pitch90 turn225 far
at decor_tube -505,505 up26 x8 pitch90 turn-45 far
at decor_tube 505,505 up26 x8 pitch90 turn45 far
at decor_tube 505,-505 up26 x8 pitch90 turn135 far
at decor_puddles -478,-476 x3 float flat
at decor_puddles -478,490 x3 float flat
at decor_puddles 480,460 x3 float flat
at decor_puddles 500,-425 x3 float flat
at decor_tube -530,-460 horse x1.2 roll90 turn30
at decor_tube 562,-438 kitten x0.45 roll90 turn70

at picture -560,0 up39 x0.45 pitch90 turn-90
at tree -585,-72 house x0.65 sway2
at tree -545,-98 house x0.8 sway2
at tree -498,-78 house x0.55 sway2
at tree -590,75 house x0.75 sway2
at tree -542,98 house x0.6 sway2
at tree -498,48 house x0.7 sway2
at decor_easel -540,-48 house x1.5 turn-60
on palette 0,7,1.4 x0.035 pitch90
at decor_easel -538,46 house x1.5 turn-120
on palette 0,7,1.4 x0.035 pitch90
at decor_dab -528,-38 kitten x1.2

at stroke -389,-109 up34 x0.6 turn-45 house
at stroke -471,-109 up34 x0.6 turn-135 house
at stroke -471,-191 up34 x0.6 turn135 house
at stroke -389,-191 up34 x0.6 turn45 house
at decor_puddles -430,-150 x3 flat
at toy_ball -418,-138 kitten x1.5
at toy_ball -444,-160 kitten x1.8
at toy_ball -424,-168 kitten x1.3
at cloud -340,-150 up68 house x0.85 turn90 bob1.5
on star 0,12,0 x3 spin0.2
at decor_dab -522,-58 kitten x1.4
at decor_can -524,-94 kitten x0.6 roll90

at rabbit -320,90 hill x1 turn-110 far breathe0.02
ring tree 9 -320,90 66 house x0.55-0.75 sway2 from10 to370
ring tree 5 -320,90 98 house x0.6-0.85 sway2 from0 to360
ring cloud 5 -320,90 102 horse x0.55 out from36 to396 bob0.4
at hat_nest -288,166 kitten x2.4
at egg -284,170 kitten x0.8 turn20
at egg -391,139 kitten x0.7 turn200
at egg_cup -408,52 kitten x1.2
at crane -370,190 y18 horse x1 turn120 bob1.5
on crane_wing 0,0.8,0 roll17
on crane_wing 0,0.8,0 turn180 roll17
at crane -396,168 y26 horse x0.8 turn150 bob1.8
on crane_wing 0,0.8,0 roll17
on crane_wing 0,0.8,0 turn180 roll17

at bear 60,368 hill x0.9 turn180 far breathe0.02
ring decor_sunflower 14 60,368 70 house x3.5-4.2 in sway3 from305 to555
ring decor_sunflower 12 60,368 93 house x3.6-5 in sway3 from312 to548
at cub 10,430 horse x0.4 turn90 breathe0.03
at cub 162,372 horse x0.35 turn-90 breathe0.03

at film -232,514 x1.3 flat
ring decor_palette 7 -232,514 24 kitten x0.45 in from330 to570
at food_melon -226,508 kitten x2
at food_melon -240,504 kitten x2 turn60
at food_pop -220,518 kitten x1.6
at food_rainbow -236,522 kitten x1.6
at egg_cup -224,498 kitten x1.1
at egg_cup -242,514 kitten x1.1
at hedgehog -203,462 horse x0.35 turn-52 breathe0.03
at hat_sun -196,470 kitten x3
at tree -288,478 house x0.8 sway2

ring decor_tube 9 300,450 56 house x3 in from330 to630
at decor_can 300,450 house x3
at decor_wall 242,515 house x2.5 turn138
at decor_wall 358,515 house x2.5 turn-138
at decor_palette 270,444 horse x2 turn20
at decor_palette 332,448 horse x2 turn-50
at decor_palette 281,478 horse x2 turn70
at decor_palette 300,418 horse x2 turn-10
at decor_swing 395,448 house x2 turn-90
at decor_swing 206,466 house x2 turn90
at decor_can 322,434 kitten x0.55
at decor_can 312,520 horse x1.3
at decor_dab 288,524 kitten x1.3

at lion_sketch 420,80 up86 turn-90 far
at decor_easel 352,118 house x1.6 turn-115
on lion_sketch 0,6.5,1.5 x0.05
at decor_can 300,152 horse x1.4
at decor_can 344,190 kitten x0.6 roll90 turn-40
at decor_sunpot 312,178 horse x1

at fox_body 575,70 x1.45 turn-90 far
on fox_head 0,100,0 x0.46
at heap 515,78 house x0.45 turn-90 breathe0.03
on heap_face 0,0,0
at heap 530,28 horse x0.3
at heap 522,132 house x0.45
at heap 598,145 house x0.55
at decor_canvas 524,50 horse x2 turn-80
at decor_canvas 530,106 horse x1.6 turn-110
at decor_can 536,44 kitten x0.6
at decor_dab 505,110 horse x3

at lady 350,-555 hill x1 turn-30 far
at hat 425,-522 hill x1 turn-60 far
at film 356,-492 x2.2 flat
at decor_frame 284,-525 house x4 turn60
at decor_frame 312,-438 house x3.8 turn148
at decor_frame 424,-438 house x4 turn-130
at decor_frame 372,-436 kitten x0.3 turn190

at owl -90,-400 up115 turn-10 far breathe0.02
at decor_falls -50,-272 up14 x5
at stroke -90,-308 up58 x0.5 turn-90 house
at stroke -124,-334 up58 x0.45 turn-100 house
at stroke 2,-280 up56 x0.5 turn-80 house
at tree -155,-420 house x0.7 sway1
at tree -134,-372 house x0.55 sway1
at tree -35,-342 house x0.65 sway1
at tree -30,-385 house x0.8 sway1
at tree -130,-512 house x0.75 sway1
at tree -76,-524 house x0.6 sway1
at tree -30,-518 house x0.55 sway1
at heap -146,-396 horse x0.25
at heap -102,-520 house x0.45
at star -60,-340 up92 kitten x1 bob1
at star -128,-428 up100 kitten x0.8 bob1.2

line decor_splat 46 -422,-470 -146,-470 x6 pitch-90 turn90 y-9 flat
at decor_dab -152,-498 horse x3.6
at decor_can -128,-444 horse x1.2
at decor_dab -424,-440 horse x3.6
at decor_canvas -446,-502 horse x2 turn60

ring tree 7 470,-150 126 house x0.6-0.85 sway2 from202 to405
ring decor_sunflower 6 -450,270 124 horse x1.6-2.4 in sway3 from215 to505
ring cloud 4 80,-460 124 horse x0.3-0.45 out from20 to200

at decor_splat 282,62 x5 pitch-90 y-7.5 flat
at hedgehog 273,62 kitten x0.12 turn90 breathe0.05
at hedgehog 287,54 kitten x0.1 turn-30 breathe0.05
at hedgehog 286,72 kitten x0.11 turn220 breathe0.05

at tree -455,-14 house x0.6 sway2
at decor_sunpot -336,-78 horse x1
at decor_chameleon -324,-82 kitten x0.55 turn20
at tree -334,-18 horse x0.3 sway2
at tree -264,-84 house x0.7 sway2
at crane -268,-20 y10 horse x0.9 turn200 bob1.5
on crane_wing 0,0.8,0 roll17
on crane_wing 0,0.8,0 turn180 roll17
at decor_easel -212,-98 horse x1.2 turn-90
at decor_chameleon -215,-86 horse x1.5 turn-160 breathe0.03
at tree -146,52 house x0.6 sway2
at hat_nest -154,62 kitten x2
at decor_chameleon -142,88 horse x1.4 turn-90 breathe0.03
at crane -214,150 y12 horse x1 turn30 bob1.4
on crane_wing 0,0.8,0 roll17
on crane_wing 0,0.8,0 turn180 roll17
at decor_sunpot -218,160 horse x1
at tree -262,238 house x0.65 sway2

at decor_sunflower -186,268 house x4 turn90 sway3
at decor_sunflower -178,280 horse x2 turn70 sway3
at decor_swing -212,322 house x1.5 turn140
at tree -188,412 house x0.8 sway2
at decor_sunflower -84,398 horse x2.4 turn90 sway3
at decor_palette -30,190 horse x2 turn30
at decor_sunflower 22,257 horse x2.2 sway3
at decor_sunflower 108,204 house x3.8 turn180 sway3
at decor_sunflower 108,256 horse x2.5 sway3
at tree 214,350 house x0.6 sway2
at food_rainbow 158,328 kitten x1.8
at decor_swing 226,296 house x1.6 turn-100
at tree 28,590 house x0.75 sway2
at decor_sunflower -36,566 horse x2 turn-90 sway3
at decor_sunflower -34,540 house x3.8 turn90 sway3
at food_melon -28,532 kitten x3
at decor_swing 30,472 house x1.5 turn-90
at decor_palette -62,452 horse x2 turn60

at decor_easel 302,34 horse x1.2 turn-150
at heap 310,48 horse x0.25
at tree 262,108 house x0.6 sway2
at decor_canvas 290,-84 horse x1.8 turn90
at decor_easel 366,-102 house x1.5 turn-90
on bear_sketch 0,6.5,1.5 x0.075
at heap 304,-168 house x0.5
at hedgehog 298,-148 kitten x0.12 turn90 breathe0.05
at decor_easel 364,-228 horse x1.2 turn-90
on owl_sketch 0,6.5,1.5 x0.075
at tree 368,-258 house x0.65 sway2
at decor_easel 392,-46 horse x1.2 turn-20
on rabbit_sketch 0,6,1.5 x0.055
at decor_canvas 500,-44 horse x2 turn10
at tree 424,292 house x0.7 sway2
at decor_canvas 414,276 horse x1.6 turn-100
at heap 338,240 house x0.48
at hedgehog 320,232 kitten x0.12 turn-20 breathe0.05
at decor_easel 322,322 horse x1.2 turn170
at heap 324,208 horse x0.25

at tree 258,-545 house x0.7 sway1
at heap 206,-592 horse x0.28
at cloud 204,-528 horse x0.4 turn90
at stroke 260,-464 y0 horse x0.25 turn180
at heap 258,-384 house x0.5
at star 251,-372 up40 kitten x0.9 bob1
at cloud 204,-372 horse x0.45 turn80
at tree 204,-296 house x0.6 sway1
at heap 244,-262 horse x0.22
at cloud 122,-214 horse x0.35 turn10
at heap 78,-272 house x0.46 breathe0.03
on heap_face 0,0,0
at tree 62,-214 house x0.55 sway1
at cloud -24,-158 horse x0.4 turn60
at tree -76,-196 house x0.6 sway1
at tree -104,-168 house x0.7 sway1
at heap -158,-234 horse x0.26

strew tree 18 0,0 600 house x0.55-0.9 sway2
strew tree 8 0,0 600 horse x0.25-0.31 sway2
strew decor_dab 12 0,0 600 kitten x0.8-1.4
strew heap 6 0,0 600 horse x0.22-0.3
strew egg,egg_cup,hat_nest 8 -430,20 200 kitten x0.8-1.2
strew decor_sunflower 7 0,450 190 horse x1.3-2.4 sway3
strew food_melon,food_pop,food_rainbow 5 0,450 200 kitten x1.4-2
strew decor_canvas 5 440,20 190 horse x1.2-2
strew cloud,heap 9 0,-440 210 horse x0.22-0.34
strew star 5 0,-430 220 kitten x0.7-1 spin0.1
strew decor_dab,egg 6 -100,-140 70 kitten x0.8-1.4
]]
