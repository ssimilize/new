-- Foil Fair, what stands where: design/wild/lands/foil.md, section 2. The words: shared/Things.luau.
-- Not here: the three Hills, champions, mouse holes, beds, the tub of the footprint and the trains with their rails (their
-- systems), and what has no recipe yet (the railing with lamps, the hall of mirrors, the claw's frame, the benches, the
-- nine fans, the pump, the door frame, the strings of the lost balloons).
--
-- In the order of the rows:
--   the high striker: stage, five masts, bell, puck; the three judges peek over the north and west edge
--   46 lamp posts outside the eight with a garland on every second gap (the eight stays free for the rails)
--   the crossing: the heart between four posts and four garlands
--   the mirror: the ball in two halves, small ones on the shore of the lake
--   the big wheel on two legs with nine cabins, a queue and spare cabins under it
--   the lion, far too large, and the queue in front of him
--   the tent village: three tents, garlands from roof to roof, folk, sugar, hats, a nest for the night
--   the claw on two masts over its field of eggs, hats and lost things
--   the carousel on its pole with six seats, an organ and those who wait
--   seven mirrors in a ring (the hall), somebody inside with eleven hats
--   the swing with its napping pirate; three cannons, their loaders, seven rings that lead into the open ball
--   the bath corner: the seller of balloons, three rings down to the seam
--   the stage: the singing hippo, her spotlight, two rows of an audience
--   the lost balloons as a roof, stars hanging down, what was let go lying below; the footprint; the bus
--   small stories inside and outside the upper loop, then the lower one, then the midway, the east way, the corner
--   the line of lost balloons down the west way to the claw
--   what lies about, a different sort in each quarter
return [[
at foot -205,-205 turn45 far
on mast 0,0,0 x1.02
on mast 0,102,0 x1.02 turn-120
on mast 0,204,0 x1.02 turn-240
on mast 0,306,0 x1.02
on mast 0,408,0 x1.02 turn-120
on bell 0,580,0
on puck 0,44,32
at king_bunny -662,-320 up108 turn95 far breathe0.01
at king_cat -390,-662 up110 turn10 far breathe0.01
at king_bear -140,-662 up108 turn-12 far breathe0.01

line mast 54 -40,22 -123,8 -277,-14 -387,-100 -424,-221 -400,-322 x0.3
line mast 54 -360,-374 -276,-413 -144,-403 -45,-321 5,-178 19,-80 19,-40 x0.3
line mast 54 -20,40 -20,95 -7,172 x0.3
line mast 54 34,288 45,321 144,403 276,413 385,352 424,221 398,128 x0.3
line mast 54 360,72 277,12 123,-10 40,-20 x0.3
line garland 108 -40,22 -123,8 -277,-14 -387,-100 -424,-221 -400,-322 x0.54 y18 sway2
line garland 108 -360,-374 -276,-413 -144,-403 -45,-321 5,-178 19,-80 19,-40 x0.54 y18 sway2
line garland 108 -20,40 -20,95 -7,172 x0.54 y18 sway2
line garland 108 34,288 45,321 144,403 276,413 385,352 424,221 398,128 x0.54 y18 sway2
line garland 108 360,72 277,12 123,-10 40,-20 x0.54 y18 sway2

at heart 0,0 up96 x1.6 far bob1.5
at mast -34,-34 x0.4
at mast 34,-34 x0.4
at mast -34,34 x0.4
at mast 34,34 x0.4
at garland 0,-34 up101 x0.68 sway2
at garland 0,34 up101 x0.68 sway2
at garland -34,0 up101 turn90 x0.68 sway2
at garland 34,0 up101 turn90 x0.68 sway2

at ball 205,205 up70 turn45 far
on ball 0,0,0 turn180
at decor_mirrorball 150,128 horse x2
at decor_mirrorball 282,188 horse x1.8
at bunny 170,150 horse x0.6 turn40 breathe0.04
at balloon 56,240 horse x1.1 sway6

at wheel 480,470 up122 turn225 far
on head_cat 0,-84,0 x1.2
on head_bear 54,-64,0 x1.2
on head_bunny 83,-15,0 x1.2
on head_cat 73,42,0 x1.2
on head_bear 29,79,0 x1.2
on head_bunny -29,79,0 x1.2
on head_cat -73,42,0 x1.2
on head_bear -83,-15,0 x1.2
on head_bunny -54,-64,0 x1.2
at mast 474,512 turn225 roll19
at mast 522,464 turn225 roll-19
at decor_popcorn 396,448 house x1.8 turn100
at bunny 420,442 horse x0.5 turn60 breathe0.03
at dog 432,412 horse x0.8 turn50 breathe0.03
at decor_gondola 516,392 horse x3

at lion -105,326 x8 turn90 far breathe0.01
at bunny -40,346 horse x0.6 turn-90 breathe0.04
at dog -42,362 horse x0.8 turn-90 breathe0.03
at bunny -40,377 kitten x0.22 turn-90 breathe0.05
at elephant -55,395 horse x0.9 turn-100 breathe0.02
at giraffe -56,420 house x0.9 turn-120 breathe0.02
at hat_wizard -44,338 kitten x1.5 turn60

at isle_tent -176,440 y-22 turn-17
at isle_tent -240,512 y-22 turn111
at isle_tent -158,546 y-22 turn-145
at garland -208,476 up74 turn49 x0.9 sway2
at garland -199,529 up74 turn-22 x0.85 sway2
at garland -167,493 up74 turn100 x1.05 sway2
at elephant -198,480 horse x0.8 turn30 breathe0.03
at giraffe -226,452 house x1.1 turn60 breathe0.02
at dog -178,506 horse x0.7 turn-60 breathe0.03
at bunny -204,508 horse x0.5 turn140 breathe0.03
at bunny -136,500 horse x0.55 turn60 breathe0.03
at bunny -222,552 house x1.1 turn160 breathe0.02
at food_cotton -188,494 kitten x1.6
at food_candy -184,498 kitten x1.4
at hat_popcorn -204,488 kitten x2.5
at nest -212,468 horse x1.8

at mast -522,330 x0.9
at mast -418,330 x0.9
at garland -470,330 up149 x1.04 sway2
at claw -470,330 up150 turn30 sway3
ring egg 4 -470,330 16 horse x1.4-1.8
ring egg_cup 3 -470,330 30 horse x1.8-2.2 from40 to280
at egg_key -469,323 kitten x1.6
at hat_wizard -500,300 kitten x1.6 roll20
at hat_popcorn -450,340 kitten x2
at hat_ferris -458,354 kitten x1.4 roll-15
at keepsake -504,372 house x2 roll8

at mast -300,110 x0.5
at canopy -300,110 up118 far spin0.05
ring swing 6 -300,110 40 x0.28 up82 spin0.1 bob1
at decor_drummer -262,162 horse x2 turn40
at decor_dance -352,156 horse turn-40
at decor_ferris -250,68 horse x1.3 turn120
line bunny 20 -246,104 -246,146 horse x0.45 breathe0.03

at decor_mirror -446,62 house x2.4 turn95
at decor_mirror -464,38 house x2.4 turn20
at decor_mirror -496,44 house x2.4 turn-35
at decor_mirror -522,76 house x2.4 turn-80
at decor_mirror -512,114 house x2.4 turn-135
at decor_mirror -478,128 house x2.4 turn175
at decor_mirror -446,108 house x2.4 turn130
at bunny -482,84 horse x0.55 turn90 breathe0.04
ring hat_popcorn 4 -482,84 8 kitten x2
ring hat_ferris 3 -482,84 13 kitten x1.3 from30 to300
ring hat_wizard 4 -482,84 18 kitten x1.5 from60 to330

at swing 250,-130 x1.5 spin0.04
at bunny 262,-104 horse x0.6 roll70 breathe0.06
at hat_wizard 268,-98 kitten x1.8 roll40

at cannon 90,-322 house turn38 pitch-16
at cannon 132,-352 house turn31 pitch-22
at cannon 176,-328 house turn18 pitch-18
at lion 106,-292 horse x0.8 turn200 breathe0.03
at dog 154,-294 horse x0.8 turn170 breathe0.03
at ring 158,-170 up196 turn8 x2 bob1
at ring 165,-120 up204 turn8 x2.2 bob1.5
at ring 172,-70 up206 turn8 x2 bob1
at ring 178,-18 up200 turn8 x1.8 bob1.5
at ring 185,34 up186 turn8 x1.6 bob1
at ring 192,90 up164 turn8 x1.6 bob1.5
at ring 200,148 up138 turn8 x1.8 bob1

at dog 124,538 horse x0.8 turn-100 breathe0.03
at balloon 120,498 house x2.5 sway3
at balloon 128,510 horse x1.3 sway5
at ring 84,548 up96 turn-32 x2 bob1
at ring 62,578 up80 turn-32 x1.1 bob1
at ring 42,606 up92 turn-32 x2 bob1
at star 42,606 up92 x1.8 spin0.2 bob1

at diva 60,-530 far breathe0.015
on diva_jaw 0,12,4
at blimp 138,-548 up172 turn-70 pitch14 bob2
line bunny 22 16,-462 106,-462 horse x0.5 turn180 breathe0.03
line bunny 26 30,-442 92,-442 kitten x0.22 turn180 breathe0.05
at decor_popper 6,-498 house x2.4 turn40
at decor_popper 114,-498 house x2.4 turn-40
at decor_rockets 4,-552 horse x2
at decor_rocket 118,-572 horse x1.8 sway2

at lost -562,-562 up230 far bob2
at lost -502,-580 up238 turn100 bob1.5
at lost -580,-502 up224 turn200 far bob1.5
at lost -498,-508 up232 turn300 bob2
at lost -612,-600 up244 turn45 bob1.5
at star -548,-540 up124 x2.4 spin0.1 bob1.5
at star -530,-566 up140 x2 spin0.15 bob1
at star -576,-532 up132 x2.2 spin0.12 bob2
at star -516,-530 up152 x2.6 spin0.1 bob1.5
at star -584,-572 up146 x2 spin0.15 bob1
ring balloon 4 -560,-560 34 horse x0.7-1.2 sway6
at keepsake -556,-554 house x2.2 turn40 roll6
at keepsake_ball -578,-546 horse x1.6

at keepsake -354,422 horse x1.1 turn100
at balloon -308,424 horse x1.2 sway5
at food_candy -322,426 kitten x1.5
at hat_popcorn -340,384 kitten x2.2 roll25

at blimp -90,230 up250 turn75 x2 far bob4

at decor_popcorn -232,-48 house x1.6
line bunny 16 -216,-42 -168,-42 horse x0.45 turn-90 breathe0.03
line decor_duck 13 -130,-60 -92,-64 horse x1.8 turn90
at balloon -96,-84 house x2.4 sway3
at decor_striker -50,-214 house x2 turn95
at decor_puck -40,-196 horse x3 bob1
at dog -52,-184 horse x0.7 turn40 breathe0.03
at bunny -58,-238 horse x0.55 turn70 breathe0.03
at giraffe -100,-312 house x1.2 turn135 breathe0.02
ring balloon 4 -100,-312 15 horse x0.8-1.2 sway6
at decor_dance -216,-358 house x1.5 turn180
at elephant -184,-354 horse x0.8 turn200 breathe0.03
at decor_lift -312,-314 house x1.8 turn225
at decor_river -354,-212 horse x1.8 turn90
at decor_duck -354,-192 kitten x1.2 turn40
at balloon -366,-176 house x2.2 sway3
at decor_drummer -316,-100 house x3 turn-100
ring balloon 4 -205,-205 94 house x1.8-2.6 sway3 from130 to400

at decor_ferris 46,-206 house x2.2 turn-90
at balloon 38,-240 house x2.4 sway3
at keepsake 36,-128 horse x1
at decor_popper 44,-102 horse x1.4 turn-90
at elephant -20,-384 house x1.5 turn-45 breathe0.02
at decor_robot -200,-448 house x2
at decor_ferris -316,-430 house x2 turn20
at decor_rocket -446,-138 house x3.4 sway2
at decor_rockets -458,-162 horse x2 turn80
at lion -72,56 horse x0.7 turn20 breathe0.03
at decor_corn -60,48 kitten x2
at giraffe -198,44 house x1.3 turn180 breathe0.02
at bunny -178,34 horse x0.6 turn160 breathe0.03

at bunny 190,60 horse x0.6 turn180 breathe0.03
at food_cotton 206,48 kitten x1.8
at elephant 308,104 horse x0.9 turn135 breathe0.02
at decor_mirror 356,200 house x2 turn-90
at bunny 344,206 horse x0.5 turn90 breathe0.04
at giraffe 306,308 house x1 turn45 breathe0.02
at decor_drummer 202,356 horse x2
at dog 102,308 house x1.2 turn-45 breathe0.02
at balloon 98,96 house x3 sway3
at decor_duck 112,86 kitten x1.2
at decor_ferris_wheel 196,-52 house x2.6
at decor_popcorn 146,-44 house x1.6 turn10
line bunny 16 158,-36 190,-34 horse x0.45 turn-90 breathe0.03
at decor_striker 392,42 house x2.2 turn-40
at decor_puck 380,56 horse x3 bob1
at decor_popcorn 452,196 house x2.4 turn-90
line bunny 18 448,218 452,276 horse x0.5 turn-94 breathe0.03
at giraffe 430,330 house x1.4 turn-120 breathe0.02
at elephant 328,442 house x1.6 turn200 breathe0.02
at decor_rockets 206,450 horse x3 turn180
at decor_rocket 182,446 house x3 sway2
at lion 74,430 house x1.5 turn20 breathe0.02

at balloon -34,610 house x2.2 sway3
at balloon -44,586 horse x1.1 sway6
at bunny -62,540 horse x0.7 turn80 breathe0.03
at balloon -68,482 house x2.4 sway3
at decor_ferris 28,384 horse x1.3 turn-90
at decor_popper -52,232 house x2.4 turn90

at balloon 594,34 house x2.5 sway3
at dog 554,-16 horse x0.7 turn20 breathe0.03
at decor_gondola 552,48 horse x3 turn40
at elephant 482,82 house x1.3 turn200 breathe0.02
at decor_lift 430,30 house x1.8 turn20
at decor_ferris 262,-404 house x2.5 turn20
at giraffe 540,-126 house x1.3 turn-60 breathe0.02

line balloon 36 -398,-328 -465,-417 -524,-500 horse x0.9-1.3 sway6
at keepsake -418,-426 horse x1.2 turn40
at balloon -446,-464 house x2.5 sway3

line balloon 40 -352,-18 -397,12 -413,92 -419,186 -463,262 -468,292 kitten x0.3-0.44 sway8
at giraffe -370,150 house x1 turn-90 breathe0.02

strew food_candy,food_popcorn,food_cotton 6 0,0 600 kitten x1-1.8
strew balloon 5 0,0 600 horse x0.8-1.5 sway5
strew balloon 5 0,0 610 house x2-3.2 sway3
strew bunny 4 320,-330 280 house x1.1-2 breathe0.03
strew elephant 4 -330,330 290 house x1.2-2 breathe0.02
strew giraffe 4 320,300 290 house x0.7-1.3 breathe0.02
strew keepsake,keepsake_ball,egg 5 -320,-330 290 horse x1.2-2
strew decor_duck,toy_ball,egg_top 5 330,300 290 kitten x0.7-1.2
strew hat_wizard,hat_popcorn,star 5 -300,320 300 kitten x1-1.8
strew dog,lion 4 330,-300 300 horse x0.4-0.8 breathe0.03
strew food_candy,star 6 40,30 80 kitten x1-1.6
strew decor_duck,food_popcorn 5 240,400 70 kitten x0.9-1.4
]]
