-- The Jelly Lagoon, what stands where: design/wild/lands/jelly.md, section 2. The words: shared/Things.luau.
-- Not here: the Hills (hills), the bath at the tubs, seesaws, champions and mouse holes (their systems). Recipes are those of
-- world_jelly, drawn lying: her face and her arms are turned by pitch-90.
--
-- The rows, group by group (empty lines between them):
--   medusa        the face, mouth to the north (her bubble of gum: system jelly), the bear on her brow; 11 arms and 4 ribbons on the water,
--                 none before her mouth, over Aunt Pancake or in the shallows
--   steps         five gumdrops half sunk, the star over the last, the gate behind
--   heads         frog, hippo, axolotl, puffer: plate, mould, what is inside, the head; each looks at the middle
--   bridge        two spoons carry the ring road over the strait, five ribs across it
--   bay           the whale and her calves, the duck, the cushions, the tub with the sea: another picture for each player's
--                 story, so system story draws them
--   cake          four slices with tops at 30, 60, 95 and 140; the cow on the highest is drawn by system jelly
--   candy         the forest of lamps, one great lolly as its lighthouse
--   tubs          six nests around the bath, three tubs with a glad bear and a duck each
--   pudding       he trembles; the last spoon, handle up
--   shallows      eight small jellyfish asleep around the octopus
--   foot, flats   reeds of cherries around the footprint; eight bears doing the wave on Sherbet Flats
--   floor         the first road, old tea things, shells with old Gulperlings in them (recipes: systems/jelly), dry for eight minutes in the Long Breath
--   lagoon skin   what floats by the shore
--   ring road     a small story every 80 studs: inner shore and outer sugar by turns, starting in the east
--   straight ways north, west, east, southwest, southeast
--   quarters      house-sized things: music in the north-west, sea finds in the north-east, desserts in the south-east,
--                 toys in the south-west
--   strew         everywhere first, then what only one quarter has
return [[
at bell 0,0 up12 turn180 pitch-90 far
at gummy 0,-14 up50 horse x0.15 turn180 breathe0.05
ring tentacle 5 0,0 122 out pitch-90 up1 from40 to130 bob0.4
ring tentacle 3 0,0 122 out pitch-90 up1 from182 to240 bob0.4
ring tentacle 3 0,0 122 out pitch-90 up1 from298 to354 bob0.4
at ribbon 40,111 up0.6 turn20 pitch-90 bob0.3
at ribbon -44,109 up0.6 turn-22 pitch-90 bob0.3
at ribbon -102,-59 up0.6 turn-120 pitch-90 bob0.3
at ribbon 99,-64 up0.6 turn123 pitch-90 bob0.3

at gum 60,-419 house x0.5 y-10 breathe0.04
at gum 60,-441 house x0.7 y-13 breathe0.04
at gum 60,-464 house x0.9 y-17 breathe0.04
at gum 60,-489 house x1.1 y-21 breathe0.04
at gum 60,-519 house x1.3 y-25 breathe0.04
at star 92,-519 horse x3 up56 bob2 spin0.1
at ring 60,-575 house x3 y12

at plate -340,-340 turn45 far
on mould 0,0,0
on piano 0,22,0
on keys 0,22,17
on frog 0,111,0
at plate 340,-340 turn-45 far
on mould 0,0,0
on sock 0,26,0
on hippo 0,110,0
at plate 345,335 turn-135 far
on mould 0,0,0
on fish 0,30,0
on axolotl 0,105,0
at plate -345,335 turn135 far
on mould 0,0,0
on puffer 0,116,0
on cherry 0,180,0 x2.2

at spoon -30,323 up8 turn-90 pitch-90 x0.5
at spoon 30,337 up8 turn90 pitch-90 x0.5
at rib -52,326 up32 turn99 x0.6
at rib -26,329 up32 turn95 x0.6
at rib 0,330 up32 turn90 x0.6
at rib 26,329 up32 turn85 x0.6
at rib 52,326 up32 turn81 x0.6

at isle_cake 235,-165 up25 house bob1.5 far
at isle_cake 190,-120 up55 house turn90 bob1.5 far
at isle_cake 145,-165 up90 house turn180 bob1.5 far
at isle_cake 190,-210 up135 house turn270 bob1.5 far

ring cane 14 530,170 78 house x0.8-1.15 sway3 from245 to565
at lolly 288,214 house x1.7 turn200 sway1
at gummy -214,284 house x0.55 turn140 breathe0.04
at gummy_glad -304,-196 house x0.6 turn90 breathe0.05
at pudding 72,-366 house x0.32 turn0 breathe0.05
at cane 346,-150 house x2 turn-60 sway1
at cherry 480,34 house x1.9 turn20 sway2

at lolly 548,204 hill x3.2 turn250 sway1 far
strew lolly,cherry 17 520,170 72 horse x0.35-0.55 sway3

ring nest 6 195,-545 28 kitten x1.3
at tub 196,-591 house x1.6 turn0
on gummy_glad -3,8,0 x0.125
on duck 5,6,1 x0.125 turn40
at tub 240,-534 house x1.5 turn-80
on gummy_glad -3,8,0 x0.13
on duck 5,6,1 x0.13 turn-30
at tub 202,-495 house x1.45 turn170
on gummy_glad -3,8,0 x0.14
on duck 5,6,1 x0.14 turn60

at pudding 215,490 hill x1 turn200 breathe0.03 far
at spoon 262,440 hill x0.5 y-14 turn-60

at medusa -167,199 up-2 horse x1.5 bob0.8
on arms 0,0,0
at medusa -196,196 up-2 horse x1.1 turn50 bob0.8
on arms 0,0,0
at medusa -196,165 up-2 horse x1.3 turn100 bob0.8
on arms 0,0,0
at medusa -227,159 up-2 horse x1 turn140 bob0.8
on arms 0,0,0
at medusa -263,86 up-2 horse x1.4 turn190 bob0.8
on arms 0,0,0
at medusa -249,58 up-2 horse x1.1 turn230 bob0.8
on arms 0,0,0
at medusa -274,39 up-2 horse x1.2 turn270 bob0.8
on arms 0,0,0
at medusa -260,14 up-2 horse x0.9 turn320 bob0.8
on arms 0,0,0
at octo -235,117 up1 house x0.4 turn110 bob1 breathe0.03

ring cherry 5 -500,175 52 horse x0.75-0.85 from150 to390 sway2
ring bear_glad 8 -392,540 36 house x0.5 in breathe0.04
strew lolly 14 -440,510 110 horse x0.3-0.4 sway3

line old_stone 13 236,-150 176,-196 96,-214 0,-204 -96,-214 -176,-172 -232,-110
at old_cup -62,-238 x1.1 turn20
at old_cup -262,-52 x0.95 turn80
at old_cup_lies 66,-242 x1.15 turn-40
at old_cup_lies 72,214 x1 turn150
at old_cup 116,196 x0.8 turn200
at decor_clam -120,-246 x4.5 turn40
on decor_pearl 0,1.6,0 x1
at decor_clam 232,-70 x4.2 turn-110
at decor_clam -205,-130 x4.6 turn60
at decor_clam -60,250 x4 turn170

at gum 214,180 float horse x0.28 bob1
at cherry 232,160 float horse x0.6 bob1
at bubble -48,278 float horse x0.25 bob1
at duck -180,214 float horse x0.3 turn230 bob0.4
at gum -268,-78 float horse x0.22 bob1
at gummy -178,-214 float horse x0.2 turn45 bob1
at bubble -50,-276 float house x0.6 bob1.2
at cherry 98,-264 float house x1.4 bob1
at bubble 264,-94 float horse x0.3 bob1

at gummy 356,24 horse x0.2 turn-95 breathe0.04
at gummy 366,38 horse x0.14 turn-120 breathe0.04
at cherry 358,-24 horse x0.6 turn-80
at cherry 349,-34 kitten x0.22

at gum 298,82 horse x0.3 breathe0.04
at gum 309,66 kitten x0.09 breathe0.05

at lolly 312,182 horse x0.5 turn-120 sway3
at lolly 320,168 horse x0.35 turn-110 sway3

at nest 214,220 kitten x1.2
on egg 0,1.5,0 x0.5
at cane 204,233 horse x0.55 turn45 sway3

at gummy 182,312 horse x0.2 turn-150 breathe0.04
at decor_cherry 170,318 kitten x1.1

at wall 80,300 horse x1.3 turn0 breathe0.05
free 140,362 27
at toy_ball 93,304 kitten x1.5

at cherry -80,299 horse x0.8
at cherry -92,306 horse x0.55 turn80
at decor_pearl -68,306 kitten x1.8

at gum -180,313 horse x0.24 breathe0.04
at gum -168,320 kitten x0.07
at medusa -193,304 horse x0.9 turn150 bob0.8

at lolly -219,219 horse x0.5 turn135 sway3
at star -208,229 horse x2.2 y1 bob0.8

at duck -314,183 horse x0.3 turn120
at duck -306,197 kitten x0.12 turn120

at gummy -300,82 horse x0.22 turn-75 breathe0.04
at cane -307,66 horse x0.45 turn-80 sway3

at ring -306,-80 horse x0.9 turn75
at star -299,-92 kitten x1.2 y1 bob0.8

at star -312,-182 horse x3 turn60 y2 bob1
at decor_xylo -320,-168 kitten x0.9 turn60

at gummy -182,-314 horse x0.18 turn30 breathe0.04
at gummy -194,-308 horse x0.15 turn50 breathe0.04

at cane -80,-302 horse x0.6 turn190 sway3
at cane -66,-307 horse x0.4 turn165 sway3

at wall 80,-300 horse x1.5 turn180 breathe0.05
at cherry 66,-305 kitten x0.2

at bubble 182,-312 horse x0.25 turn-30 y3 bob1.5
at bubble 172,-322 kitten x0.09 y7 bob1.5

at decor_clam 300,-80 kitten x1.5 turn90
on decor_pearl 0,1.6,0 x1
at gum 306,-64 horse x0.2

at egg 312,-180 horse x1.6 turn-60
at egg 318,-168 kitten x0.7 turn-30

at gummy -219,-219 horse x0.16 turn45 breathe0.04
at cherry -232,-207 horse x0.5
at gum 219,-219 horse x0.25 breathe0.04
at cherry 231,-206 kitten x0.22
at gummy -356,24 horse x0.18 turn95 breathe0.04
at cherry -357,-25 horse x0.6

at gummy 20,-378 horse x0.2 turn-90 breathe0.04
at cherry 22,-392 kitten x0.22
at lolly -20,-385 horse x0.45 turn90 sway3
at gum -21,-448 horse x0.28 breathe0.04
at star 20,-458 horse x2 y1 bob0.8
at cane -20,-505 horse x0.6 turn90 sway3
at cane 19,-600 horse x0.55 turn-90 sway3
at nest 24,-500 kitten x1.2
at toy_ball -22,-566 kitten x1.6

at lolly -385,-20 horse x0.5 sway3
at cherry -430,21 horse x0.7
at gummy -488,-22 horse x0.2 breathe0.04
at gum -532,20 horse x0.22 breathe0.04
at medusa -585,-22 horse x1.2 y1 bob1
at ring -630,30 horse x0.8 turn90

at cane 388,-20 horse x0.55 turn0 sway3
at cane 400,21 horse x0.45 turn180 sway3
at gum 456,-21 horse x0.26 breathe0.04
at gummy 505,21 horse x0.18 turn180 breathe0.04
at star 552,-21 horse x2.5 y1 bob0.8
at cherry 590,22 horse x0.65

at cherry -255,352 horse x0.7
at cherry -250,366 kitten x0.22
at gum -312,455 horse x0.24 breathe0.04
at duck -346,480 horse x0.3 turn30
at duck -358,492 kitten x0.12 turn30
at star -434,480 horse x2.2 y1 bob0.8
at wall -452,477 horse x1.1 breathe0.05
at toy_ball -517,456 horse x4

at decor_fish 256,300 kitten x3 turn90
at gummy 294,330 horse x0.2 turn-90 breathe0.04
at nest 288,366 kitten x1.3
on egg 0,1.8,0 x0.9
at cherry 292,392 horse x0.6
at decor_cherry 300,440 kitten x1.2
at gum 328,458 horse x0.24 breathe0.04

at ring -450,-345 house x2.8 turn60
at ring -285,-455 house x2.2 turn30
at decor_xylo -420,-420 house x6 turn45
at star -470,-395 house x7 turn50 y4 bob1.5
at medusa -385,-455 house x3 y14 bob2
on arms 0,0,0
at cane -505,-345 house x1.6 turn70 sway3
at gum -560,-470 hill x1.7 breathe0.02
at gum -530,-495 house x0.7 breathe0.03
at medusa -340,-550 house x2.4 y20 bob2
on arms 0,0,0
at lolly -95,-430 house x1.4 turn100 sway3
at cherry -85,-475 house x1.6
at bubble -105,-375 house x0.7 y10 bob2

at bubble 430,-455 hill x1.8 y12 bob2
at bubble 392,-478 house x0.8 y30 bob2
at bubble 466,-420 house x0.6 y45 bob2
at decor_clam 455,-330 house x8 turn-60
on decor_pearl 0,2,0 x0.5
at decor_whale 290,-475 house x3 turn-20 bob0.5
at gum 540,-380 house x1 breathe0.03
at cane 405,-95 house x1.4 turn-30 sway3
at cherry 525,-88 house x2
at bubble 590,-120 house x0.6 y8 bob2
at plain_isle 320,-560 house x1.2 turn-20

at decor_pudding 430,300 house x4 turn-110 breathe0.04
at decor_pudding 455,330 horse x1.5 turn-90 breathe0.04
at gummy 425,375 house x0.55 turn-100 breathe0.04
at nest 320,510 house x6
on cherry 0,3.2,0 x0.27
at lolly 176,540 house x1.5 turn200 sway3
at decor_soda 345,560 house x2.2 turn210
at cane 206,380 house x1.2 turn-90 sway3
at gum 560,330 house x0.9 breathe0.03
at bear 592,420 house x0.55 turn-110 breathe0.03

at gum -550,320 hill x1.8 far breathe0.02
at gummy -250,480 house x0.55 turn60 breathe0.04
at decor_gumball -385,397 house x2 turn135
at toy_ball -390,438 house x9
at bear -585,400 house x0.5 turn100 breathe0.03
at decor_slime -225,560 house x2 turn150 breathe0.05
at decor_carousel -430,245 house x2 turn90
at cherry -420,95 house x2.2
at lolly -455,-80 house x1.2 turn20 sway3
at cane -590,-95 house x1.4 sway3
at bubble -560,120 house x0.65 y6 bob2

strew lolly,cane 12 0,0 600 horse x0.35-0.55 sway3
strew cherry 10 0,0 600 kitten x0.14-0.26
strew cane,gum 11 0,0 600 house x0.8-1.1 sway2
strew star 8 -380,-380 230 horse x2.2-4 bob1
strew bubble 8 380,-380 230 horse x0.2-0.32 bob1.2
strew gummy 9 390,400 220 horse x0.13-0.22 breathe0.04
strew nest,egg 9 390,400 220 kitten x0.7-1
strew toy_ball 9 -390,400 220 horse x3-6

at blossom -280,-320 house turn140 sway3
ring blossom 3 -280,-320 38 house x0.6-0.78 out sway3
strew blossom_young 16 -280,-320 56 horse x0.7-1.2 sway3
free 34,-575 14
free 460,500 36
free -54,-364 34
free 248,354 34
free 385,205 72
free 288,30 14
]]
