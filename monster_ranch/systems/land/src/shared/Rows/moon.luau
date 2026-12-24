-- The Moon, what stands where: design/wild/lands/moon.md, section 2. The words: shared/Things.luau.
-- Not here: the three Hills (hills), champions (the goldfish, the robot and Master Crust), mouse holes, baths, beds (their
-- systems), the safe and the fresh moon (story), the threads and the needle (no recipe), giant_lids (they only blink).
--
-- In the order of the rows:
--   the biscuit on its point, its sleeping face and the lid in its hole
--   the four hares on each other's shoulders
--   the night bakery: oven, flour from the chimney, the peel that reaches over the road to the biscuit, bakers and hares
--   the toy station with its duck, and the twelve sky stairs from the south west up to it
--   the crumb steps; the torn seam, where a hare has been trying to sew for ages
--   the crescent road: flag and nine lamps on the ridge
--   the telescope and its owner; the old moons in a row, the middle one awake
--   the craters of the robot with the frightened lid in its shaft
--   the Dark Side: a lamp with moths, crystals round about, the cow
--   the night shift: cheese houses, hares, the mole, four who fell in and like it, helmets for sale
--   the rocket yard: six rockets and two saucers on their pads
--   along the roads: lamps, and groups of house size behind
--   small stories: rocks at the radio, mice at a cheese, little lamps to a sleeper, a rover and its driver, aliens at their
--   telescope, a star catcher, a fallen meteor, hares at ball, eggs by a lamp, an orbit mobile at the foot of the stairs,
--   a mouse family by the lamp cupboard, a hare who found a saucer's beam
--   what hangs: floating rocks to climb, clouds of dust, small stars; crumbs before the broken north and east edge
--   then what lies about, a different sort in each quarter
return [[
at biscuit -40,60 far roll2 bob0.6
on face_nap 0,3,-32 x0.8
on lid 0,-6,82 pitch-90

at giant_strong -330,-300 x1.1 turn48 far breathe0.01
on giant_sleepy 0,84,0
on giant_baker 0,168,0
on giant_small 0,252,0

at oven 196,-162 turn-45 far
on flour 0,98,0 x1.4 bob2
at peel 112,-78 up41 turn-48
at baker 126,-160 horse turn60 breathe0.03
at baker 254,-118 horse x1.15 turn-20 breathe0.03
at hare 232,-72 horse turn-40
at hare 262,-150 horse x0.9 turn-70
at hare 132,-214 horse x1.1 turn40
at hare 262,-204 horse turn-30
at hare_glad 108,-132 horse turn110
at food_star 122,-120 kitten x1.4
at food_star 130,-128 kitten turn40
at food_star 116,-138 kitten x1.2 turn80

at station 110,-330 up300 far spin0.01 bob2
at duck 112,-262 up306 turn90 bob3

at isle_crater -215,305 up56 bob0.5
at isle_biscuit -277,259 up78 turn40
at isle_crater -327,194 up98 turn70 bob1.5
at isle_biscuit -360,117 up119 turn110
at isle_crater -372,37 up140 turn140 bob1.5
at isle_biscuit -362,-51 up161 turn20 bob1.5
at isle_crater -329,-135 up182 turn200
at isle_biscuit -279,-205 up203 turn230 bob1.5
at isle_crater -206,-265 up224 turn260
at isle_biscuit -126,-305 up245 turn290 bob1.5
at isle_crater -42,-322 up265 turn320 far
at isle_biscuit 44,-312 up285 turn350 far

at crumb 104,548 up42 pitch-90 x1.2 bob0.4
at crumb 126,572 up67 pitch-90 x1.2 turn70 bob0.6
at crumb 142,548 up102 pitch-90 x1.2 turn150 bob0.8
at crumb 118,532 up142 pitch-90 x1.2 turn220 bob1

at hare 212,562 horse x1.2 turn80 breathe0.04
at crumb 200,548 kitten x0.18 turn20
at crumb 196,580 horse x0.55 turn60
at crumb 216,604 horse x0.4 turn130
at crumb 276,552 house x1.5 turn-30
at crumb 290,516 horse x0.6 turn10
at crumb 210,520 kitten x0.2 turn200
at crumb 182,612 house x1.3 turn50
at crumb 310,576 house x1.9 turn-60
at crumb 262,520 kitten x0.16 turn90

at pole 14,-503 house
on cloth 6.4,19,0
at lamp -368,-350 house turn40 sway2
at lamp -286,-428 house x1.1 turn20 sway2
at lamp -205,-413 house turn10 sway2
at lamp -116,-481 house x1.1 sway2
at lamp -40,-457 house turn5 sway2
at lamp 68,-498 house x1.1 turn-5 sway2
at lamp 128,-443 house turn-15 sway2
at lamp 236,-461 house x1.1 turn-25 sway2
at lamp 300,-374 house turn40 sway2

at scope 346,-236 hill turn-60 far
at gazer_oh 392,-228 horse turn70 breathe0.03
at decor_scope_tube 388,-204 horse x1.8 turn-70

at old_nap 556,92 hill turn-80 far breathe0.02
at old_wake 556,190 hill x1.1 turn-90 far breathe0.02
at old_nap 522,286 hill x0.9 turn-105 far breathe0.02
at hare 500,140 horse turn90
at rock 494,232 horse x1.3 turn20
at rock 488,246 kitten x0.6 turn80
at rock 468,268 horse x1.6 turn140

at lid_oh 285,5 up12 pitch-90 x0.4
at decor_craters 300,-14 horse x1.6
at decor_craters 318,100 horse x2 turn40
at decor_craters 356,108 kitten x0.8 turn80
at decor_craters 396,36 horse x2.4 turn120
at decor_craters 296,66 kitten x0.7 turn160
at decor_craters 384,-8 horse x1.7 turn200
at decor_craters 262,44 horse x2.2 turn240
at decor_craters 340,142 horse x3 turn280
at decor_crystal 270,-22 kitten x0.8
at lamp 420,88 horse x0.6 turn-90 sway2

at lamp 524,-500 house x1.1 turn-30 sway2
at moth 512,-498 up34 turn20 bob2
at moth 536,-490 up40 turn140 bob2.5
at moth 524,-514 up29 turn260 bob1.5
ring crystals 7 524,-500 34 horse x0.9-1.3 from70 to330
at crystals 478,-520 house x3.2 turn30
at crystals 496,-560 house x2.2 turn80
at crystals 534,-568 house x4 turn140
at crystals 512,-592 house x2 turn200
at crystals 578,-488 house x3.6 turn250
at crystals 612,-514 house x2.4 turn300
at crystals 590,-456 house x2 turn20
at crystals 560,-428 horse x1.2 turn60
at crystals 468,-482 horse x1 turn100
at crystals 610,-590 house x3 turn160
at cow 584,-556 house x0.8 turn-45 far breathe0.03

at decor_cheese -304,442 house x4 turn100
at decor_cheese -284,510 house x4 turn140
at decor_cheese -204,516 house x4 turn210
at decor_cheese -186,438 house x4 turn-80
at mole -218,476 horse turn-60 breathe0.04
at hare -262,436 horse turn20 breathe0.03
at hare -252,500 horse x0.8 turn180
at hare -230,434 horse x1.1 turn-10
at hare -274,468 kitten x0.3 turn90 hop1
at hare -266,480 kitten x0.28 turn60 hop1
at hare_glad -206,466 horse turn-90
at hare_glad -328,480 horse x0.9 turn60
at hare -176,484 horse turn-50
at stuck -246,532 horse x0.6 y-5 roll8
at stuck -340,416 horse x0.55 y-5 roll-12
at stuck -160,462 horse x0.6 y-4 roll15
at stuck -298,552 house x0.9 y-6 roll-6
at decor_helmets -236,416 horse x1.3
at decor_helmet -222,412 kitten
at hat_helmet -250,412 kitten x1.8

line rocket 22 -56,430 76,430 house x1.15 turn90
at decor_ufo_pad -72,390 x2 flat
at decor_ufo -72,390 horse y1.5 spin0.1
at decor_ufo_pad 96,388 x2 flat
at decor_ufo 96,388 horse x1.2 y1.5 spin0.1
at pole 100,436 house

line lamp 84 -560,-126 -425,-104 -372,-76 -310,-12 -256,2 house x0.9-1.1 sway2
line lamp 82 82,206 152,332 260,496 260,566 house x0.9-1.1 sway2
ring lamp 4 -40,60 198 horse x0.6 in from10 to130 sway2
ring lamp 3 -40,60 198 horse x0.6 in from208 to265 sway2

at rock -548,-58 house x4.5 turn30
at rock -522,-36 house x3.6 turn100
at crystals -404,-14 house x2.6
at crystals -398,20 horse
at rock -330,-70 house x5 turn200
at crystals -318,-56 house x1.8 turn40
at rock -216,-72 kitten x0.7
at crystals -310,-116 house x2.2
at rock -228,-134 house x3.6 turn70
at rock -246,-142 horse x1.5 turn10

at crystals 118,240 house x2.4 turn50
at rock 168,286 house x4 turn90
at crumb 186,322 horse x0.5
at rock 290,484 house x5 turn160
at crystals 310,536 house x2
at crumb 204,462 kitten x0.18

at crystals -40,292 house x2 turn10
at rock -16,306 horse x2
at rock -268,96 house x4 turn250
at crystals -276,40 horse x1.2
at crystals 148,-30 horse x0.8
at rock 232,-12 house x3.5 turn300
at rock 166,30 kitten x0.6
at crystals 10,-130 horse x0.8 turn20
at rock 62,-112 horse x1.2 turn110
at crystals -212,158 horse x0.9 turn200

at rock 416,-206 house x5 turn20
at crystals 498,-180 house x2.8
at crystals 422,-52 horse x1.1
at rock 520,-60 house x6 turn130
at crystals 436,190 house x2.4
at rock 442,222 horse x2.2
at rock 312,268 house x4.5 turn220
at crystals 244,300 horse x0.9
at crystals 448,-410 horse x1.2 turn70
at rock 488,-372 house x3.5
at crystals 430,-398 house x2.2 turn110

at rock -432,-200 house x5 turn60
at crystals -366,-246 horse x1.2
at rock -466,-318 house x6 turn170
at crystals -170,-478 house x2.2
at rock 182,-494 house x4 turn260
at crystals 376,-370 horse x1.1

at decor_dish -512,-132 horse x1.6 turn30 sway2
at rock -524,-148 horse x1.3 turn50
at rock -504,-152 horse x1.1 turn-10
at rock -494,-140 kitten x0.7 turn-60

at decor_cheese -372,-12 horse x1.2 turn150
at decor_mouse -360,-4 kitten turn260
at decor_mouse -378,2 kitten x0.8 turn60
at decor_mouse -357,-20 kitten x1.1 turn290

line lamp 17 -286,362 -316,352 -356,350 -388,342 kitten x0.15-0.19 sway3
at hare_glad -408,336 horse x1.2 turn110 breathe0.05
at flour -408,336 up38 x0.35 bob1.5

at decor_rover 138,396 horse x1.2 turn-40
at hare 126,412 horse x0.8 turn150
at hat_helmet 116,404 kitten x2
at decor_craters 108,428 kitten x0.6
at decor_craters 92,444 kitten x0.5 turn50

at decor_scope 506,8 horse x1.8 turn100
at decor_alien1 494,22 kitten turn100
at decor_alien2 508,30 kitten x0.9 turn130
at decor_alien3 492,-4 kitten x0.8 turn70

at decor_catcher -464,-284 horse x1.2 turn80 sway2
at star -450,-266 kitten spin0.15
at star -454,-302 kitten x1.2 spin0.1
at decor_star -446,-284 kitten pitch-80

at meteor 102,-504 horse y-2 turn30
at glow 102,-504 up102 x0.6 bob1
at hare 88,-500 horse x0.75 turn100
at hare 118,-502 horse x0.8 turn-90

at toy_ball 24,260 kitten x1.8 hop2
at hare 8,256 horse x0.7 turn70 hop1
at hare_glad 40,252 horse x0.7 turn-70 hop1
at hare 26,242 kitten x0.3 turn-5

at lamp -112,296 horse x0.55 turn60 sway2
at egg_ring -124,304 kitten flat
at egg -124,304 kitten x0.8 breathe0.08
at egg_cup -114,310 kitten
at egg_top -130,292 kitten

at decor_orbit_arms -186,260 horse x1.3 spin0.15
at decor_orbit -238,286 horse turn50 spin0.05
at decor_float -196,338 horse x1.2 bob1.5

at decor_mouse -34,-358 kitten turn-20
at decor_mouse -6,-360 kitten x0.8 turn30
at keepsake -24,-352 kitten x0.4

at decor_beam 196,378 horse x1.4
at decor_ufo 196,378 up40 x1.4 spin0.2 bob2
at hare 208,386 horse x0.7 turn-110

at rock -150,400 house x4 up48 bob2 spin0.02
at rock -92,520 house x3.6 up62 turn60 bob2.5
at rock 330,-60 house x5 up58 turn120 bob1.5 spin0.015
at rock 250,190 house x3.5 up52 turn200 bob2
at rock -480,-20 house x4 up66 turn300 bob2.5 spin0.02
at rock -130,-420 house x3.5 up118 turn40 bob2
at rock 60,520 house x4.5 up76 turn90 bob3
at rock -520,270 house x5 up70 turn150 bob2
at rock -500,286 horse x1.6 up92 turn10 bob3 spin0.1
at rock 580,-260 house x4 up60 turn260 bob2
at rock 180,160 horse x1.8 up66 turn70 bob3 spin0.1
at rock -240,-20 horse x1.6 up60 turn110 bob2.5

at dust -150,440 x1.6 up44 bob2
at dust 370,-90 x1.8 up62 turn40 bob1.5
at dust -450,-60 x1.5 up46 turn80 bob2
at dust 40,560 x2 up48 turn130 bob2.5
at dust 260,120 x1.4 up46 turn20 bob2
at dust -560,330 x2 up52 turn-30 bob1.5
at dust 80,-390 x1.6 up70 turn60 bob2
at dust -250,120 x1.3 up38 turn100 bob2.5

at star -180,200 kitten x1.2 up46 spin0.1 bob1
at star 190,240 kitten up52 spin0.15 bob1.5
at star -290,-90 kitten up56 spin0.12 bob1.5
at star 420,-160 kitten x1.2 up120 spin0.1 bob1
at star -420,440 kitten up48 spin0.12 bob1.5

line crumb 170 -560,-686 500,-694 x0.6-1.8 up10 bob2 spin0.03
line crumb 180 690,-520 694,520 x0.6-1.8 up6 bob2.5 spin0.04

strew rock 10 -340,-60 250 horse x1.2-2.4
strew rock 8 360,460 230 horse x1.2-2.2
strew rock 16 0,0 600 kitten x0.35-0.7
strew crystals 10 -380,340 250 horse x0.7-1.2
strew crystals 7 370,-90 220 house x1.8-3
strew decor_star 14 0,0 600 kitten x0.6-1.2 pitch-80
strew crumb 9 130,480 260 kitten x0.12-0.2
strew decor_craters 10 -330,-430 280 horse x1.4-2.6
strew hare 8 -300,330 280 horse x0.6-1 breathe0.03
strew decor_crystal 8 200,-440 330 kitten x0.6-1 sway2
strew decor_star,rock 5 -200,-440 60 kitten x0.4-0.9
strew decor_crystal,rock 5 240,-440 60 kitten x0.4-0.8
]]
