-- Fluff Peaks, what stands where: design/wild/lands/fluff.md, section 2. The words: shared/Things.luau.
-- Not here: the three Hills with Nana as the middle pillow (hills); and what the page marks new and has no recipe yet
-- (slippers, powder box, fold buttons, night lamp, owls of wood, headboard).
-- Groups, in the order of the rows:
--   the cat (ring of radius 155) with head, two shut eyes, two paws under her chin and her tail across the gap to the south;
--   the braid out of her circle, three llamas looking three ways
--   the two yetis with a pillow each in the hand, one pillow in the air, feathers of the fight
--   the comb, sunk to its back so that one can cross, six bats under it, the fur it combed lying behind it
--   the Itchy Mammoth and what his last CHOO blew towards the camp
--   Mobile Meadow; the Ferry and the calf on the lake with low clouds; dandelions and their seeds over the water
--   Tiptoe Meadow (twenty crias), the gate of the slippers (two big cushions stand in), Cocoa Camp
--   the Counting Fence with the cria at three, the three sheep that came, the pen; the flock in the fold valley
--   the nightstand; the pile over the pea
--   along the cat ring, then the roads west, east, up to the pillows, south, quiet and camp; combed fur on the folds
--   strewn: everywhere first, then one row for each quarter
return [[
at cat 0,-90 far breathe0.012
on cat_head 74.6,17,69.5 turn-71
on cat_lid 60.4,20,94.1 turn-71
on cat_lid 48.3,20,58.9 turn-71
on cat_paw 52,-11,95 turn-71 x0.86
on cat_paw 40,-11,61 turn-71 x0.86
on tail -66,-12,79 roll-90 turn-40 x1.5
on tail -35,-12,97 roll-90 turn-20 x1.5
on tail 0,-12,103 roll-90 turn0 x1.5
on tail_tip 35,-12,97 roll-90 turn20 x1.5

at braid 0,-90 up53 far
on braid 0,141,0
on braid 0,282,0
on llama_nap 0,440,0 breathe0.02
on llama_curlers 0,300,0 turn100 sway1.5
on llama_mop 0,175,0 turn-95 sway1.5
on mop_down 0,175,0 turn-95 sway1.5

at yeti -300,-482 far turn37 breathe0.03
on yeti_arm 30,2,0
on cushion 33,40,0 x2 roll12
at yeti 300,-482 far turn-37 breathe0.03
on yeti_arm 30,2,0
on cushion 33,40,0 x2 roll-10
at cushion -128,-478 up196 x2.2 bob3 roll22 turn30
at feather -90,-470 up178 x1.4 bob4 roll50 sway12
at feather -168,-484 up168 x1.2 bob3 roll-35 sway12
at feather -240,-430 y1 kitten x0.6 sway5
at feather 245,-428 y1 kitten x0.6 sway5

at comb 420,-105 up73 turn-90 far
on bat -79,-18,0 sway6
on bat -65,-30,0 sway5
on bat -31,-12,0 sway7
on bat 31,-26,0 sway6
on bat 65,-14,0 sway5
on bat 79,-32,0 sway7
at wave 368,-58 pitch90 turn90 y-25 x0.6
at wave 366,-140 pitch90 turn96 y-25 x0.6
at wave 372,-160 pitch90 turn90 y-25 x0.5
at wave 468,-58 pitch90 turn95 y-25 x0.55
at wave 476,-154 pitch90 turn86 y-25 x0.6

at beast -540,170 far turn55 breathe0.02
on beast_trunk 0,-12,31 pitch-46
on beast_ear -39,20,-7
on beast_ear 39,20,-7
on beast_lids 0,0,0
at hat_bobble -474,226 kitten x3 roll70
at hat_cloud -462,238 kitten x3 roll-30
at feather -452,230 kitten x0.6 roll60
at keepsake -446,254 horse x1.3 turn40 roll20
at toy_ball -426,262 kitten x1.5
at hat_earmuffs -414,282 kitten x3 roll45
at decor_snowman2 -404,296 horse x1.6 turn120 roll24
at feather -392,300 kitten x0.55 roll-50
at decor_mammoth -376,318 horse x1.2 turn200 roll80
at cushion -352,398 horse x1 turn50 roll18
at puff -344,416 kitten x0.7

at mobile 240,360 up77 pitch90 far spin0.1
on nap_star 48,0,12 pitch-90 turn90 bob1.5
on nap_star 15,46,12 pitch-90 turn18 bob2
on nap_star -39,28,12 pitch-90 turn-54 bob1.5
on nap_star -39,-28,12 pitch-90 turn-126 bob2
on nap_star 15,-46,12 pitch-90 turn162 bob1.5
at decor_pit_cloud 228,344 horse x2.2 turn30
at decor_pit_cloud 262,384 horse x1.8 turn200
at cria 234,358 horse x0.5 turn-80 breathe0.04
at toy_ball 214,372 kitten x1.4
at decor_yeti 270,348 horse x1.3 turn-90

at bear 330,100 float turn-125 bob1 breathe0.02
at calf 505,292 float turn-100 bob1 breathe0.02
at bank 352,262 float x1.3 bob0.6
at bank 392,330 float x0.9 turn40 bob0.5
at bank 505,95 float x1.6 turn20 bob0.6
at bank 362,48 float x0.7 turn80 bob0.4
at bank 268,54 y2 horse x0.5 turn20 bob0.4
at bank 262,96 y2 horse x0.4 turn70 bob0.4

ring decor_dandelion 9 440,445 48 house x3.5-4 sway3
at decor_seed 432,416 up36 kitten x1.2 bob2 spin0.1
at decor_seed 418,392 up30 kitten x1 bob3 spin0.1
at decor_seed 404,376 up40 kitten x1.4 bob2 spin0.1
at decor_seed 408,348 up28 kitten x1 bob3 spin0.1
at decor_seed 388,334 up34 kitten x1.2 bob2 spin0.1
at decor_seed 396,306 up24 kitten x1 bob3 spin0.1

ring cria 14 250,530 52 horse x0.55-0.7 from-52 to232 turn-100 breathe0.03
ring cria 6 250,536 26 horse x0.5-0.65 from-30 to210 turn-92 breathe0.03
at puff 160,558 kitten x0.7
at puff 156,582 kitten x0.55
at puff 198,590 kitten x0.8
at feather 194,548 kitten x0.45 sway5

at cushion -110,572 house x3 turn10
at cushion 110,572 house x3 turn-12
ring fence 3 -110,575 50 horse x1 from215 to325 out
ring fence 3 110,575 50 horse x1 from215 to325 out
at tree -46,562 house x1.1 sway2
at tree 46,556 house x0.9 sway2
at tree -178,540 house x1.5 sway2
at tree 178,626 house x1.2 sway2
at tree -52,626 house x0.8 sway2
at tree 54,622 house x1 sway2
at tree -182,610 house x1 sway2
at tree 165,478 house x0.8 sway2

ring decor_igloo 3 -260,555 36 house x3 in from60 to300
at decor_cocoa -260,556 house x3 turn80
at decor_cocoa -202,590 house x3 turn130
at decor_cocoa -336,536 house x3 turn60
at decor_dryer -226,606 house x2 turn150
at decor_dryer -318,598 house x2 turn110
at decor_mallow -290,578 horse x3 turn20
at decor_mallow -278,590 horse x2.8 turn70
at decor_mallow -298,590 horse x3.2 turn40
at food_mallow -284,570 kitten x1.4
at food_milk -270,582 kitten x1.6
at food_cone -276,534 kitten x1.5

at fence -310,68 house x3 turn155
at cria -292,92 horse x0.7 turn-135 breathe0.03
at decor_sheep -340,90 horse x1.8 turn150 breathe0.04
at decor_sheep -334,103 horse x1.6 turn135 breathe0.04
at decor_sheep -326,115 horse x1.7 turn160 breathe0.04
ring fence 5 -372,104 22 horse x0.9 from40 to320 out

at fence -132,244 horse x1.4 turn90
at decor_sheep -80,238 horse x2 turn-90 breathe0.04
at decor_sheep -98,250 horse x1.8 turn-80 breathe0.04
at decor_sheep -114,234 horse x2 turn-100 breathe0.04
at decor_sheep -132,244 up34 horse x2 turn-90 hop3
at decor_sheep -152,238 horse x1.9 turn-90 breathe0.04
at decor_sheep -168,252 horse x1.7 turn-60 breathe0.04
at decor_sheep -60,252 horse x2 turn-110 breathe0.04
at decor_sheep -44,236 horse x1.6 turn-70 breathe0.04

at decor_globe -516,-144 hill x9 turn90 far
at decor_cocoa -458,-92 house x5 turn55
at decor_mallow -470,-160 kitten x1.5
at decor_mallow -462,-152 kitten x1.2 turn40
at keepsake -502,-74 horse x1.2 turn70
at toy_ball -444,-140 kitten x1.6

at cushion 540,-200 up31 house x2 turn0
at cushion 541,-199 up48 house x2 turn24
at cushion 539,-201 up65 house x2 turn-14
at cushion 540,-199 up82 house x2 turn38
at cushion 541,-201 up99 house x2 turn8
at cushion 539,-200 up116 house x2 turn-28
at cushion 540,-201 up133 house x2 turn18
at cushion 541,-199 up150 house x2 turn-6 far
at feather 518,-176 kitten x0.6 sway5
at feather 566,-184 kitten x0.45 sway5
at puff 514,-224 kitten x0.7

at knoll 260,-18 y-10 house x0.85 turn-90
at puff 252,6 kitten x0.7
at cushion 224,104 house x2.4 turn35
at cria 248,86 horse x0.55 turn-40 roll-14 breathe0.04
at cria 254,106 horse x0.5 turn-95 roll-10 breathe0.04
at cria 246,126 horse x0.6 turn-140 roll12 breathe0.04
at tree 74,174 house x1.1 sway2
at feather 46,164 kitten x0.55 sway5
at puff 58,154 kitten x0.6
at bank -74,174 y-7 house x1 turn15
at feather -40,160 kitten x0.5 sway5
at tree -194,104 house x1.3 sway2
at tree -214,82 horse x0.45 sway3
at knoll -264,6 y-10 house x0.8 turn90
at puff -240,14 kitten x0.55
at tree -272,-158 house x1 sway2
at cushion -256,-182 horse x1.2 turn60
at feather -262,-140 kitten x0.5 sway5
at cushion -194,-284 house x2.2 turn-40
at cria -180,-270 horse x0.55 turn50 roll12 breathe0.04
at cria -174,-290 horse x0.5 turn80 roll-10 breathe0.04
at tree -72,-348 house x1.4 sway2
at feather -100,-318 kitten x0.6 sway5
at puff -48,-338 kitten x0.6
at bank 74,-350 y-7 house x1.1 turn-12
at puff 40,-338 kitten x0.7
at tree 200,-290 house x1.6 sway2
at cria 180,-272 horse x0.55 turn-30 breathe0.04
at knoll 268,-182 y-9 house x0.7 turn-60
at feather 212,-106 kitten x0.6 sway5

at tree -596,-36 house x1.2 sway2
at feather -600,24 kitten x0.55 sway5
at bank -572,42 y-5 horse x0.55 turn10
at cria -522,38 horse x0.6 turn140 breathe0.03
at puff -496,-20 kitten x0.7
at tree -452,48 house x1 sway2
at cushion -398,50 house x2.4 turn25
at knoll -318,-80 y-10 house x0.75 turn20
at puff -318,6 kitten x0.6
at feather -282,-24 kitten x0.45 sway5

at tree 296,-62 house x1 sway2
at puff 310,-116 kitten x0.7
at bank 330,-48 y-6 horse x0.55 turn-15
at tree 470,-72 house x1.3 sway2
at feather 446,-126 kitten x0.55 sway5
at knoll 524,-84 y-10 house x0.7 turn-20
at puff 556,-132 kitten x0.6
at tree 596,-84 house x0.9 sway2
at cushion 612,-152 house x2.2 turn70

at tree -348,-122 house x1 sway2
at feather -366,-118 kitten x0.5 sway5
at bank -366,-226 y-6 house x0.8 turn60
at puff -412,-212 kitten x0.6
at tree -468,-236 house x1.2 sway2
at cushion -452,-262 horse x1.3 turn30
at knoll -372,-304 y-10 house x0.6 turn30
at tree 302,-216 house x1.1 sway2
at puff 338,-172 kitten x0.55
at cushion 392,-184 horse x1.4 turn-35
at knoll 470,-246 y-9 house x0.75 turn-40
at tree 436,-302 house x1.2 sway2
at feather 446,-262 kitten x0.6 sway5

at feather -20,608 kitten x0.55 sway5
at puff 22,584 kitten x0.6
at bank -44,478 y-7 house x0.9 turn80
at cushion 34,466 horse x1.2 turn-20
at tree -42,396 house x1.2 sway2
at puff 24,410 kitten x0.7
at knoll 48,322 y-10 house x0.8 turn-70
at tree 40,240 house x0.9 sway2
at puff -22,218 kitten x0.55
at cria -34,182 horse x0.6 turn70 breathe0.03
at feather 20,190 kitten x0.55 sway5

line feather 22 -20,262 -70,268 -130,262 -186,244 kitten x0.45-0.6 sway5
at puff -188,224 kitten x0.8

at tree 74,488 house x0.9 sway2
at puff 112,516 kitten x0.6
at knoll 134,400 y-10 house x0.7 turn80
at bank 204,438 y-6 horse x0.5 turn40
at tree 138,330 house x1.3 sway2
at cushion 204,276 house x2 turn-15
at tree 142,214 house x0.8 sway2
at feather 196,196 kitten x0.55 sway5
at puff 218,52 kitten x0.7
at feather -118,136 kitten x0.55 sway5
at feather -368,-386 y1 kitten x0.55 sway5
at feather 368,-386 y1 kitten x0.55 sway5
at decor_dandelion 204,160 horse x1.6 sway3
at decor_dandelion 214,178 horse x1.2 sway3
at tree 156,122 house x1.1 sway2
at puff 172,134 kitten x0.5

at tree -74,492 house x0.8 sway2
at feather -100,538 kitten x0.55 sway5
at knoll -134,548 y-10 house x0.7 turn10
at puff -176,520 kitten x0.7
at bank -250,458 y-6 house x0.8 turn-10
at feather -296,500 kitten x0.45 sway5
at tree -352,450 house x1.4 sway2
at puff -346,474 kitten x0.6

at wave -212,205 pitch90 turn90 y-25 x0.6
at wave -122,196 pitch90 turn96 y-25 x0.55
at wave -188,292 pitch90 turn94 y-25 x0.6
at wave -96,294 pitch90 turn84 y-25 x0.5
at wave -206,357 pitch90 turn86 y-25 x0.6
at wave -94,354 pitch90 turn100 y-25 x0.55
at wave -150,444 pitch90 turn90 y-25 x0.6
at wave 72,438 pitch90 turn88 y-25 x0.5

strew tree 23 0,0 610 house x0.7-1.2 sway2
strew knoll 9 0,0 600 house x0.6-0.9 y-10
strew bank 5 0,0 600 horse x0.3-0.5 y-4
strew cushion 7 0,0 600 horse x0.6-1.2
strew feather 5 0,0 600 kitten x0.4-0.6 sway5
strew puff 5 0,0 600 kitten x0.5-0.8
strew decor_snowman1,decor_snowman2,decor_snowman3 7 -380,-260 230 horse x1.6-2
strew decor_mallow,decor_snowball,decor_penguin 8 370,-290 230 kitten x1.1-1.5
strew tree 7 -360,320 270 horse x0.3-0.5 sway3
strew decor_dandelion 7 380,420 230 horse x1.2-1.55 sway3
]]
