-- The Plush Land, what stands where: design/wild/lands/plush.md, section 2. The words: shared/Things.luau.
-- Not here: the three Hills, champions, mouse holes, beds and the footprint pool (their systems), and what has no recipe yet
-- (the thick rope of the tug, the pond made of buttons as one piece, the six-seam star).
--
-- In the order of the rows:
--   the face: she lies on her pillow with her eyes squeezed shut, an alarm clock at her ear that nobody dares to set off
--   the feet, one sock slipping off a toe, and the heap of cloud one is kicked into
--   the zip along her belly, a little open, the mouse on the slider; the hole of the zip lies between its two lengths
--   the tower of three friends with the knitting, the whale that sails round it
--   the mobile on its threads with four clouds and the cord
--   the tug of war: twelve sheep, a rope of thread, buttons in the middle
--   the cat in her tear, her ball, her paw in the next tear, and the red thread all the way to the hole in the meadow
--   the village of hats, smoke out of the pompoms
--   the spools with washing between them, the tailor with his pins and three brave mice
--   the hole that wants sewing: six posts with buttons, sheep looking in
--   the washing machine with foam at its door and socks on a line; the bear; the footprint with its three cords
--   under the bed: the shadow below a fold of the quilt, a cord with a star
--   eight night lights over the roads, nine clouds to lie on, ducks that wait with their string, the bus around the hem
--   along the roads, one small story every few steps: hem, west, south hem, east, north, south, knees
--   behind her the headboard of the bed, five fields of it, in front of the ridge
--   trees in rows along the seams of the quilt; then what lies about, a different sort in each quarter
return [[
at sleeper -530,0 turn90 far breathe0.015
on sleeper_nap 0,0,0
at decor_clock -450,-150 house x3 turn60
at decor_pillow -446,-72 horse x4 turn80

at foot 430,-62 turn90 far breathe0.02
on plaster 0,0,0 breathe0.02
at foot 430,62 turn90 far breathe0.02
on sock 0,70,10 roll65 x2.8
at cloud 590,-148 house x1.1 bob1
at cloud 566,-132 horse x0.4 bob1.5

at belly_in -130,-9 x0.75
on belly_out 0,0,24
on slider 40,10.7,12 x0.67
at belly_in -250,-9 x0.75
on belly_out 0,0,24

at pal_pig 330,-380 turn70 far
on pal_sheep 0,112,0
on sheep_nap 0,112,0
on pal_chick 0,217,0
on knitting 0,334,0
on needle -20,352,-22 roll24 sway4
on needle 20,352,-22 roll-24 sway4
at yarn 372,-330 kitten x0.4
at whale 450,-300 up250 x2 turn20 far bob4

at mobile 200,-205 up96 spin0.04 bob1 far
at mobile 200,-205 up156 turn30 spin0.05 bob1.5 far
at mobile 200,-205 up216 turn60 spin0.06 bob2
at string 200,-205 up96 pitch-90 x1.72
at string 200,-205 up156 pitch-90 x1.72
at string 200,-205 up80 pitch90 x1.5 sway3
at cloud 224,-188 up250 x2 bob3 far
at cloud 172,-228 up236 x1.6 turn80 bob3
at cloud 178,-180 up262 x1.3 turn200 bob2
at cloud 232,-232 up240 x1.1 turn140 bob2.5

line sheep 11 30,-462 96,-462 horse x0.45 turn90 breathe0.03
line sheep 11 30,-442 96,-442 horse x0.45 turn90 breathe0.03
at rope 30,-452 up30 turn90 x1.4
on rope 0,0,34
on rope 0,0,68
on rope_end 0,0,102 pitch-80 x1.1
at button_pond 122,-452

line tangle 44 -122,-430 -176,-330 -206,-292 x0.35
line tangle 44 -238,-236 -300,-175 -332,-55 -326,95 -292,225 -285,244 x0.35
line tangle 44 -270,296 -250,336 x0.35

at isle_hat -352,-488 house x0.8 roll180 y-28
on cloud 0,-48,0 roll180 x0.25 bob1.5
at isle_hat -388,-448 house x0.75 roll180 y-26 turn50
on cloud 0,-48,0 roll180 x0.2 bob1
at isle_hat -320,-390 house x0.85 roll180 y-29 turn110
on cloud 0,-48,0 roll180 x0.22 bob2
at isle_cap -308,-464 house x0.7 turn60 y-8
at isle_cap -374,-396 house x0.75 turn30 y-8
line flowers 14 -322,-448 -312,-422 kitten x0.25-0.33 sway3
at bunny -334,-430 horse x0.6 turn80 breathe0.03
at bunny -346,-440 horse x0.45 turn-60 breathe0.03
at bunny -300,-378 horse x0.55 turn60 breathe0.03
at elephant -340,-348 horse x0.8 turn50 breathe0.03
at owl -282,-458 horse x0.9 turn20

ring spool 6 -480,322 44 house x1 out from45 to315
at string -447,355 up46 turn-75 x1.18
at string -487,366 up46 turn-125 x1.17
at string -521,342 up46 turn180 x1.14
at string -521,302 up46 turn125 x1.17
at string -487,279 up46 turn75 x1.17
at sock -467,360 up40 horse x0.45 turn15 sway6
at hat_nightcap -504,354 up38 horse x8 turn55 sway6
at sock -521,322 up40 horse x0.45 turn90 sway6
at hat_bunny -504,290 up37 horse x4 turn-55 sway6
at sock -467,284 up40 horse x0.45 turn-15 sway6
at pincushion -480,322 horse x1.1 turn90 breathe0.02
on needle -3,8,0 x0.12 roll25
on needle 3,8,2 x0.15 roll-20
on needle 0,8,-3 x0.1 pitch-25
at mouse -461,314 horse x0.8 turn80
at needle -456,318 horse x0.07 roll-20
at mouse -494,306 horse x0.8 turn60
at needle -489,305 horse x0.08 roll-25
at mouse -484,346 horse x0.7 turn100
at needle -478,345 horse x0.06 roll-15
at big_needle -462,336 kitten x0.14 turn40

at needle -160,400 house x0.16
on food_button 0,132,0 x30
at needle -205,478 house x0.16
on food_button 0,132,0 x30
at needle -295,478 house x0.16
on food_button 0,132,0 x30
at needle -340,400 house x0.16
on food_button 0,132,0 x30
at needle -295,322 house x0.16
on food_button 0,132,0 x30
at needle -205,322 house x0.16
on food_button 0,132,0 x30
ring sheep 3 -250,400 74 horse x0.5 in from30 to270 breathe0.03

at washer 170,440 turn160 far
on drum 0,0,-66 wheel25
at cloud 214,354 horse x0.45 bob1.5
at cloud 236,372 horse x0.35 turn90 bob2
at cloud 62,366 house x0.6 turn40 bob1
at needle 274,374 house x0.25
at needle 302,442 house x0.25
at string 274,374 up50 turn22 x2.1
at sock 281,391 up43 horse x0.55 turn110 sway5
at sock 288,408 up43 horse x0.55 turn290 sway5
at sock 295,425 up43 horse x0.55 turn100 sway5

at bear 420,366 turn-125 far breathe0.01
on bear_arm 52,-6,-20 turn34 x1.1
on bear_arm -52,-6,-20 turn-34 roll180 x1.1
at decor_pillow 366,340 horse x5 turn55
at decor_music_bear 322,344 horse x1.6 turn-100

at cord_thread -468,176 up27 turn90 x0.5
on cord_ring 0,0,34 x0.8
at cord_lace -500,210 up27 x1.1
on cord_ring 0,0,34 x1.6
at rope -500,142 up28 turn180 x1.6
on rope_end 0,0,34 pitch-80
at cloud -494,170 up30 x0.1 bob1

at shadow -562,-566 turn45 breathe0.02
at quilt -566,-570 up142 turn45 pitch24
at string -522,-526 up122 pitch90 x3.2 sway4
at star -522,-526 up8 horse x2.4 spin0.1 bob1
at bunny -512,-544 kitten x0.2 turn45 breathe0.05

at lamp 540,-60 up72 hill x0.65 bob1.5
at lamp 200,-264 up72 hill x0.65 turn20 bob1.5
at lamp -96,-266 up72 hill x0.65 bob1.5
at lamp -400,-120 up72 hill x0.65 turn90 bob1.5
at lamp -400,120 up72 hill x0.65 turn90 bob1.5
at lamp -104,272 up72 hill x0.65 bob1.5
at lamp 204,266 up72 hill x0.65 turn-20 bob1.5
at lamp 0,-430 up72 hill x0.65 turn90 bob1.5

at cloud 262,-216 house x0.7 y10 bob1.5
at cloud -272,-194 house x0.8 y9 bob1.5
at cloud -52,-606 house x0.9 y8 bob1.5
at cloud 58,-528 house x0.7 y12 bob2
at cloud -46,600 house x0.8 y8 bob1.5
at cloud 300,150 house x0.9 y10 bob2
at cloud -240,140 house x1 y8 bob2
at cloud 505,-240 house x1 y10 bob1.5
at cloud -560,140 house x1 y8 bob1.5

at duck 505,42 horse x0.8 turn-60 bob0.3
on string 0,0.6,-5 turn180 x0.6
at duck 180,-232 horse x0.9 turn-40
on string 0,0.6,-5 turn180 x0.6
at duck -362,24 horse x1 turn-70
on string 0,0.6,-5 turn180 x0.6
at duck -60,230 horse x0.8 turn30
on string 0,0.6,-5 turn180 x0.6
at duck 118,230 horse x0.9 turn-20
on string 0,0.6,-5 turn180 x0.6
at duck 116,42 horse x1.1 turn100
on string 0,0.6,-5 turn180 x0.6

at caterpillar 138,-296 house x1.5 turn90 breathe0.04

at bunny 436,-192 horse x0.7 turn-140 breathe0.03
at tree 394,-290 house x1 sway2
at yarn 386,-222 horse x1.2
at decor_fort 268,-306 house x2.2 turn-10
at mouse 252,-290 horse x0.7 turn-10
at decor_chair 96,-226 horse x1.2 turn40
at decor_tomato 107,-215 horse x1.5
at yarn -62,-222 horse x1.5
ring bunny 3 -62,-222 12 horse x0.5 in breathe0.03
at sheep -138,-312 house x1.3 turn20 breathe0.03
at decor_roo -176,-228 horse x1 turn10
at elephant -262,-312 house x1.4 turn30 breathe0.02
at decor_music -328,-222 horse x2.6 turn20
at owl -312,-220 horse x0.8 turn-30
at bunny -350,-290 house x1.1 turn20 breathe0.03

at sheep -446,-182 house x0.9 turn60 breathe0.03
at tree -362,-152 house x0.9 sway2
at yarn -362,-60 horse x1.1
at bunny -374,-48 horse x0.45 turn-110 breathe0.03
at elephant -442,-44 house x1.3 turn70 breathe0.02
at decor_music -360,96 horse x2.6 turn-70
at decor_bed -446,100 house x2.2 turn100
at decor_sock -362,160 horse x1.6
at tree -446,156 house x1.1 sway2

at owl -362,240 house x1.6 turn90
at sheep -268,232 horse x0.55 turn20 breathe0.03
at decor_tunnel -184,310 horse x1.8 turn80
at pincushion -104,232 house x1.6 turn10
at yarn 40,230 horse x1
at spool 250,232 house x0.8 turn15
at sheep 300,310 house x0.9 turn-130 breathe0.03

at bunny 390,180 house x1 turn60 breathe0.03
at yarn 446,126 horse x1.6
at tree 508,78 house x0.9 sway2
at flowers 592,32 horse x0.9 sway3
at bunny 612,-32 horse x0.6 turn90 breathe0.03
at sheep 578,-44 house x0.8 turn-90 breathe0.03
at tree 506,-166 house x1.2 sway2
at elephant 580,-228 house x1.2 turn-60

at decor_theatre -54,-336 house x2.2 turn90
at sheep -28,-346 horse x0.35 turn-80
at decor_tomato 52,-324 horse x2.2
ring decor_chair 3 52,-324 16 horse x0.9 in from40 to280
at elephant 52,-392 house x1.5 turn-80 breathe0.02
at spool -44,-528 house x1.1 turn90
at spool -46,-582 house x0.9 turn90
at string -45,-528 up46 turn182 x1.55
at sock -45,-546 up40 horse x0.45 turn90 sway6
at sock -46,-564 up40 horse x0.45 turn90 sway6
at bunny 40,-575 horse x0.7 turn-90 breathe0.03
at yarn -36,-420 horse x1

at sheep 48,318 house x1 turn-100 breathe0.03
at mouse 38,336 horse x0.6 turn-90
at decor_hammock 52,404 house x3 turn90
at bunny 52,404 up34 horse x0.5 turn-90 breathe0.04
at sheep 48,478 house x1.4 turn-120 breathe0.04
at yarn 40,540 horse x1.5
ring bunny 3 40,540 13 horse x0.45 in breathe0.03
at decor_fort -52,562 house x2 turn90
at elephant -52,322 horse x0.9 turn80

at decor_tunnel 112,-190 horse x2 turn90
at sheep 196,-146 house x1.1 turn-90 breathe0.03
at bunny 110,-146 horse x0.6 turn70 breathe0.03
at tree 110,-84 house x0.8 sway2
at flowers 188,-82 horse x0.9 sway3
at yarn 112,84 horse x1.4
at elephant 196,96 house x1.2 turn-100 breathe0.02
at decor_pillow 206,4 horse x3
at tree 110,164 house x1 sway2
at spool 192,172 house x0.8 turn-90
at bunny 188,214 horse x0.6 turn-120 breathe0.03

line tree 54 -432,-540 -270,-540 house x0.8-1.4 sway2
line tree 58 110,-540 420,-540 house x0.8-1.4 sway2
line tree 58 432,-360 432,-300 house x0.8-1.2 sway2
line tree 54 -108,-620 -108,-500 house x0.9-1.5 sway2
line tree 52 216,-620 216,-490 house x0.9-1.3 sway2
line tree 56 -216,-190 -216,-80 house x0.8-1.1 sway2
line tree 52 216,310 216,360 house x0.8-1.1 sway2
line tree 54 -108,450 -108,610 house x0.9-1.4 sway2
line tree 54 108,480 108,600 house x0.9-1.4 sway2
line tree 54 324,400 324,520 house x0.9-1.3 sway2
line tree 54 -540,-190 -540,-112 house x1-1.3 sway2
line tree 56 270,-108 430,-108 house x0.8-1.2 sway2
line tree 56 270,108 380,108 house x0.8-1.2 sway2
at bunny -36,-392 house x2.2 turn70 breathe0.04
at pincushion -38,-560 house x1.7 turn-60 breathe0.03
at elephant -38,420 house x1.8 turn70 breathe0.03


strew flowers 10 0,0 610 kitten x0.22-0.33 sway3
strew food_button 6 0,0 600 kitten x1.1-1.9
strew tree 8 0,0 610 house x0.8-1.6 sway2
strew flowers 9 -80,440 140 house x1.6-2.6 sway2
strew yarn 7 330,-320 290 kitten x0.3-0.5
strew toy_ball,toy_feather 8 -320,-320 300 kitten x1-1.8
strew decor_tomato,egg,decor_pin 8 -340,340 280 kitten x0.5-0.8
strew sock,cloud 7 330,320 290 horse x0.3-0.45
strew sheep 6 0,0 600 horse x0.35-0.6 breathe0.03
strew bunny 7 0,0 600 horse x0.4-0.7 breathe0.03
strew yarn,decor_pin,toy_ball 6 -400,-180 70 kitten x0.4-0.8

at blossom 20,180 house turn90 sway3
ring blossom 3 20,180 38 house x0.6-0.78 out sway3
strew blossom_young 16 20,180 56 horse x0.7-1.2 sway3

at headboard -596,-472 turn90 up-8 far
at headboard -596,-236 turn90 up-8 far
at headboard -596,0 turn90 up-8 far
at headboard -596,236 turn90 up-8 far
at headboard -596,472 turn90 up-8 far
free -434,324 14
free 500,180 36
free 325,193 34
free -276,-245 34
free 407,-458 34
free -200,-500 72
free -30,-205 14
free -70,0 24
at scarf 330,-380 turn180 far
]]
