-- Clay Canyon, what stands where: design/wild/lands/clay.md, section 2. The words: shared/Things.luau.
-- Not here: the three Hills, champions, mouse holes, beds, baths and the footprint puddle (their systems), and what has no
-- recipe yet (the press slab with its six holes, Baron's portcullis with its bell, the pot doors of the village, the giant's
-- bottom in the mire).
--
-- In the order of the rows:
--   the wheel in the middle: three pots on top of each other, eight pieces of the inner ring, six thumb prints
--   thumb prints as large as houses on the walls behind the east gate, and here and there further in
--   press: the great thumb comes out of the wall at the seam and presses (the slab with its holes is to come)
--   slalom: nine piles of stones that lean the way one rides, three lizards on them
--   range: the goat practises, the target on the south wall, a splat everywhere else
--   village: four houses of pots, a head out of each, the neighbours outside with their soup (pot doors to come)
--   copycat: one face on the south wall, then two more in other moods, the thumb over the middle one
--   film: three rings across the canyon, hoppers in them in twelve poses
--   arches: two gates of rock one rides through, five birds in ties above them, late as always
--   drying: twelve pots put out as a maze, four owls; the fat one at the fourth place breathes
--   foot: the puddle with its two cacti, and the prints of somebody who knelt: two hands, two knees, a nose
--   hands: somebody up there is still making the land, three tries of a mountain between them
--   hands road: up the ramp, lumps that fell out of the hands
--   bowling: ten pins, the armadillo who asks, his ball, the lane edged with clods
--   bowl road: the way down to the lane
--   garden: eleven cacti from small to large in a row, seven trees behind them, four worms with pots for hats
--   high road: she climbs uphill, always nearly there; what she has passed lies behind her
--   north road: two posts at the gate, pots and a tree on the walls
--   spindle road: he rushed up here and knocked things over
--   mire road and shore: mud pies set out, worms that look for the way
--   the cracks, the kitten floor: a beetle or an egg at each mouth
--   over the walls: three table hills with faces, three stacks of stones as high, two islands on pots
--   five snails as clouds, a rain of clods below each
--   shelves in the walls at eye height, with pots on them
--   at every bend a cactus and a tree stand on the wall, two and two
--   by the road at 22 degrees of the spiral: two at a bend
--   by the road at 57 degrees of the spiral: a kiln
--   by the road at 75 degrees of the spiral: a small volcano
--   by the road at 114 degrees of the spiral: beetles roll balls
--   by the road at 138 degrees of the spiral: prints that lead to a sleeper
--   by the road at 156 degrees of the spiral: a potter left his work
--   by the road at 217 degrees of the spiral: worms look out
--   by the road at 229 degrees of the spiral: somebody's music
--   by the road at 270 degrees of the spiral: stacked stones
--   by the road at 320 degrees of the spiral: an owl on its pot
--   by the road at 343 degrees of the spiral: uphill
--   by the road at 362 degrees of the spiral: little posts
--   by the road at 436 degrees of the spiral: two at a bend
--   by the road at 510 degrees of the spiral: a kiln
--   by the road at 560 degrees of the spiral: a small volcano
--   over the whole land
--   and each quarter its own: stones in the north-west, tall cacti north-east, pots south-east, lumps south-west
--   at the east gate, the first sight: a snail, a house of pots, a lump
--   before and behind the place of the great gate: what stands before a door that is the wrong size
--   by the road on the inner arm, before the arches
return [[
at pot_grump 0,0 far breathe0.008 turn320
on pot_grin 0,100,0 turn30
on pot_nap 0,200,0 turn-25
on nap_snore 0,200,0 turn-25
ring wheel_in 8 0,0 114 out up-4
ring print 6 0,0 117 out from20 to380 x0.6 up14.2 flat

at print 597,-95 x0.6 up40 pitch81 turn279
at print 479,-146 x0.7 up32 pitch81 turn107
at print 191,-430 x0.55 up38 pitch81 turn156
at print -280,252 x0.5 up42 pitch81 turn312
at print 377,152 x0.6 up38 pitch81 turn248

at thumb 565,84 x0.4 up27 turn270
at pots 547,40 house x1.5 turn90
at clod 580,60 kitten x0.8
at tree 622,46 house x1.1 sway2
at hoodoo 622,132 house x0.9 turn200
at decor_thumb 554,140 horse x1.1 turn30

at hoodoo 475,-303 house x1.0 pitch6 turn212
at hoodoo 425,-293 house x0.8 pitch6 turn215
on lizard 0,35.5,0 x0.4 breathe0.04
at hoodoo 450,-335 house x0.55 pitch6 turn217
at hoodoo 400,-322 house x1.2 pitch6 turn219
at hoodoo 422,-366 house x0.9 pitch6 turn221
on lizard 0,35.5,0 x0.4 breathe0.04
at hoodoo 374,-349 horse x0.45 pitch6 turn223
at hoodoo 392,-394 house x1.1 pitch6 turn225
on lizard 0,35.5,0 x0.4 breathe0.04
at hoodoo 346,-373 house x0.75 pitch6 turn227
at hoodoo 361,-420 house x1.3 pitch6 turn229
at lump 422,-306 kitten x0.5
at lump 396,-382 kitten x0.5

at goat -83,-522 house x1.4 breathe0.03 turn30
at target -44,-454 x0.9 up36 turn210
at splat -8,-458 x1.3 up20 turn181
at splat -24,-451 x0.9 up50 turn183
at splat -70,-444 x1.2 up46 turn189
at splat -108,-434 x1.5 up38 turn194
at splat -55,-445 x0.8 up60 turn187
at splat -19,-554 x0.7 up34 turn2
at clod -54,-473 horse x1.6 turn148
at clod -109,-511 horse x1.8 turn51
at clod -98,-528 kitten x0.9 turn49
at decor_lump -120,-520 horse x1.6 turn52

at pots -487,-44 house x2.6 turn85
on goat 7,5,2 x0.24 bob0.4
at pots -419,-38 house x2.6 turn265
on dillo 0,13.2,1 x0.22 bob0.4
at pots -413,38 house x2.6 turn275
on llama 0,11.5,0 x0.24 bob0.4
at pots -481,44 house x2.6 turn95
on snail 0,16,0 x0.14 bob0.4
at llama -481,0 house x0.9 breathe0.03 turn129
at owl -430,-68 horse x0.9 breathe0.03 turn222
at goat -429,0 horse x0.55 breathe0.04 turn231
at dillo -421,67 horse x0.8 breathe0.03 turn240
at snail -416,4 house x0.75 breathe0.02 turn232
at food_mudpie -470,-16 kitten x1.4 turn127
at food_dumpling -432,15 kitten x1.4 turn233
at food_mudpie -462,61 kitten x1.4 turn136
at decor_lump_clay -401,82 horse x1.4 turn243

at face_1 -237,410 x0.66 up40 breathe0.012 turn150
at face_2 -156,440 x0.66 up40 breathe0.012 turn160
at face_3 -72,455 x0.62 up40 breathe0.012 turn171
at thumb -149,420 x0.4 up66 bob2 turn160
at pots -168,345 house x1.3 turn295
at decor_lump_clay -112,367 horse x1.5 turn304
at decor_thumb_tip -250,370 horse x1 turn185
at tree -211,324 house x1.1 sway2 turn288

at zoetrope 153,352 x0.6 up46 wheel12 turn294
on hop_1 63.76,5.58,0 x2 roll95
on hop_2 49.03,41.14,0 x2 roll130
on hop_3 16.56,61.82,0 x2 roll165
on hop_4 -21.89,60.14,0 x2 roll200
at zoetrope 190,329 x0.6 up46 wheel-12 turn300
on hop_1 41.14,49.03,0 x2 roll140
on hop_2 5.58,63.76,0 x2 roll175
on hop_3 -32,55.43,0 x2 roll210
on hop_4 -58,27.05,0 x2 roll245
at zoetrope 224,302 x0.6 up46 turn306
on hop_1 -5.58,63.76,0 x2 roll185
on hop_2 -41.14,49.03,0 x2 roll220
on hop_3 -61.82,16.56,0 x2 roll255
on hop_4 -60.14,-21.89,0 x2 roll290
at decor_wheel 230,260 horse x1.8 turn3
at pots 121,334 house x1.2 turn341

at isle_arch 249,-202 x1.1 up5 turn39
at isle_arch 186,-251 x1.1 up5 turn54
at bird_up 244,-212 up74 bob2.5 turn200
at bird_down 218,-211 up80 bob2.5 turn200
at bird_up 238,-238 up84 bob2.5 turn200
at bird_down 189,-213 up70 bob2.5 turn200
at bird_up 229,-263 up90 bob2.5 turn200

at pots -89,-291 horse x0.7 turn56
at pots -82,-237 house x1.4 turn160
at pots -107,-234 horse x0.55 turn166
at pots -134,-280 house x1.6 breathe0.035 turn64
at pots -122,-203 horse x1.0 turn172
at pots -167,-234 horse x0.6 turn74
at pots -152,-195 house x1.2 turn179
at pots -190,-231 horse x0.8 turn78
at pots -163,-163 horse x0.65 turn186
at pots -203,-196 horse x1.1 turn85
at pots -52,-258 kitten x0.5 turn153
at pots -188,-147 horse x0.9 turn193
at owl -114,-289 horse x0.9 breathe0.03 turn60
at owl -111,-209 house x1.8 breathe0.03 turn169
at owl -176,-242 kitten x0.35 breathe0.03 turn75
at owl -220,-195 horse x0.8 breathe0.03 turn87

at cactus -263,0 house x1.2 sway3 turn129
at cactus -211,0 horse x0.6 sway3 turn231
at print -224,-7 x0.14 flat turn90
at print -224,8 x0.14 flat turn90
at print -249,-7 x0.11 flat turn90
at print -249,7 x0.11 flat turn90
at print -218,1 x0.07 flat turn90

at mound_2 -480,-480 x0.6 far turn45
at mound_1 -534,-434 x0.55 turn60
at mound_3 -430,-536 x0.5 turn30
at hand -445,-515 x0.6 up128 bob4 far turn45
at hand -515,-445 x0.6 up128 bob4 far turn225
at clod -442,-478 horse x1.8
at clod -478,-438 kitten x0.9
at decor_lump -446,-442 horse x2 turn45

at decor_lump -336,-370 house x4.2 turn45
at clod -406,-372 horse x1.7 turn45
at tortoise -392,-358 horse x0.9 turn45
at cactus -415,-381 house x1.2 turn45
at pots -384,-418 horse x0.7 turn45
at tree -430,-344 house x1.7 sway2

at pin -158,572 horse x0.6 turn90
at pin -167,566 horse x0.6 turn90
at pin -167,578 horse x0.6 turn90
at pin -176,561 horse x0.6 turn90
at pin -176,572 horse x0.6 turn90
at pin -176,583 horse x0.6 turn90
at pin -185,556 horse x0.6 turn90
at pin -185,566 horse x0.6 turn90
at pin -185,578 horse x0.6 turn90
at pin -185,588 horse x0.6 turn90
at dillo -84,592 house x2.2 breathe0.03 turn250
at dillo_ball -92,569 horse x1 turn270
at clod -166,547 kitten x0.8
at clod -112,547 kitten x0.8
at clod -150,599 kitten x0.8
at decor_totem3 -198,556 horse x1.8 turn90
at pots -196,614 house x1.3

at decor_totem3 -139,446 horse x1.7 turn0
at pots -95,462 house x1.4 turn270
at tree -148,516 house x1.2 turn0

at cactus 243,-563 kitten x0.25 sway4 turn70
at cactus 249,-577 horse x0.35 sway4 turn57
at cactus 259,-589 horse x0.45 sway4 turn43
at cactus 273,-599 horse x0.55 sway4 turn29
at cactus 289,-605 horse x0.65 sway4 turn15
at cactus 306,-607 horse x0.75 sway4 turn0
at cactus 323,-605 house x1.0 sway4 turn345
at cactus 339,-599 house x1.15 sway4 turn331
at cactus 353,-589 house x1.35 sway4 turn317
at cactus 363,-577 house x1.55 sway4 turn303
at cactus 369,-563 house x1.8 sway4 turn290
at tree 226,-622 house x1.3 sway2
at tree 252,-604 house x1.0 sway2
at tree 278,-624 house x1.5 sway2
at tree 322,-617 house x1.2 sway2
at tree 356,-616 house x1.6 sway2
at tree 389,-603 house x1.0 sway2
at tree 406,-566 house x1.4 sway2
at worm 284,-563 horse x0.6 sway5 turn34
on pots 0,15.5,0 x0.22
at worm 304,-578 house x0.9 sway5 turn2
on pots 0,15.5,0 x0.22
at worm 328,-572 horse x0.7 sway5 turn332
on pots 0,15.5,0 x0.22
at worm 346,-551 house x1.0 sway5 turn298
on pots 0,15.5,0 x0.22

at decor_totem3 36,-624 horse x1.6 turn90
at pots 60,-586 house x1.3 turn90
at clod 104,-623 kitten x0.7 turn90
at tortoise 158,-618 house x2.4 breathe0.03 turn90
at hoodoo 214,-620 house x1.0 turn90
at cactus 372,-487 house x1.4 turn90
at decor_snail 386,-531 horse x1 turn90

at decor_totem3 -20,-618 horse x1.9 turn90
at decor_totem3 20,-618 horse x1.9 turn270
at pots 19,-588 horse x0.7 turn270
at decor_worm -20,-572 horse x1.3 turn90
at decor_kiln 21,-541 house x2.0 turn270
at tree -44,-580 house x1.5 turn90
at clod 14,-556 kitten x0.7

at pots -333,295 house x1.4 turn135
at clod -312,338 kitten x0.8 turn135
at hoodoo -327,356 horse x0.45 turn135
at cactus -386,346 house x1.2 turn135
at tree -430,340 house x1.8 sway2
at decor_volcano -316,362 house x2.6

at decor_mud_top 288,270 horse x1.2 turn45
at worm 258,300 house x1.0 sway4 turn45
at decor_worms 330,340 horse x1.4 turn45
at worm 300,368 horse x0.6 sway4 turn45
at tree 306,410 house x1.3 turn45
at cactus 318,462 house x1.3 turn45
at tree 400,355 house x1.6 turn45
at pots 468,368 house x1.6 turn45

at beetle 9,-455 kitten x0.35 turn0
at beetle 8,-244 kitten x0.4 turn0
at egg_cup 290,-384 kitten x1 turn0
at beetle 214,-282 kitten x0.4 turn0

at mesa 154,-381 hill x1.0 far turn158
at mesa -307,124 hill x1.15 far turn292
at mesa 240,69 hill x1.05 far turn74
at hoodoo 590,-300 hill x2.3 turn297
at hoodoo -560,-130 hill x2.5 turn77
at hoodoo 150,590 hill x2.2 turn194
at isle_pot -200,-335 x1.5 up125 bob3 far turn31
at isle_pot 196,172 x1.6 up135 bob3 far turn229

at snail 300,-250 x1.4 up180 bob3 far turn90
at clod 290,-245 x1.2 up156 bob2
at clod 308,-256 x0.9 up136 bob2
at snail -390,-20 x1.6 up190 bob3 far turn90
at clod -400,-15 x1.2 up166 bob2
at clod -382,-26 x0.9 up146 bob2
at snail -120,330 x1.2 up160 bob3 turn270
at clod -130,335 x1.2 up136 bob2
at clod -112,324 x0.9 up116 bob2
at snail 390,130 x1.3 up170 bob3 turn270
at clod 380,135 x1.2 up146 bob2
at clod 398,124 x0.9 up126 bob2
at snail 70,-420 x1.1 up165 bob3 turn90
at clod 60,-415 x1.2 up141 bob2
at clod 78,-426 x0.9 up121 bob2

at isle_slab 455,-184 x0.7 up32 turn112
on pots 0,2.5,12 x0.7
at isle_slab 118,-557 x0.7 up32 turn348
on pots 0,2.5,12 x0.7
at isle_slab -383,-140 x0.7 up32 turn250
on pots 0,2.5,12 x0.7
at isle_slab -479,137 x0.7 up32 turn106
on pots 0,2.5,12 x0.7
at isle_slab 290,41 x0.7 up32 turn82
on pots 0,2.5,12 x0.7
at isle_slab 61,-347 x0.7 up32 turn350
on pots 0,2.5,12 x0.7

at cactus 598,-172 house x1.8 sway3 turn286
at tree 589,-204 house x1.3 sway2 turn286
at cactus 76,-431 house x2.2 sway3 turn170
at tree 50,-430 house x1.1 sway2 turn170
at cactus -247,-505 house x1.6 sway3 turn26
at tree -277,-490 house x1.6 sway2 turn26
at cactus -356,102 house x1.8 sway3 turn286
at tree -343,124 house x1.4 sway2 turn286
at cactus 72,310 house x2.2 sway3 turn13
at tree 93,298 house x1.3 sway2 turn13
at cactus 251,145 house x1.6 sway3 turn60
at tree 257,121 house x1.1 sway2 turn60
at cactus 402,-85 house x1.8 sway3 turn282
at tree 393,-121 house x1.6 sway2 turn282
at cactus 166,-341 house x2.2 sway3 turn334
at tree 132,-355 house x1.4 sway2 turn334
at cactus -38,-358 house x1.6 sway3 turn6
at tree -75,-352 house x1.3 sway2 turn6
at cactus -225,176 house x1.8 sway3 turn128
at tree -197,204 house x1.1 sway2 turn128

at cactus 537,-217 house x1.15 sway3 turn331
at tree 523,-233 horse x0.5 sway3 turn331

at decor_kiln 268,-413 house x2.1 turn108
at decor_lump_clay 256,-427 horse x1.3 turn108

at decor_volcano 142,-528 house x2.4 turn24
at food_mudpie 126,-519 kitten x1.5 turn24

at beetle -191,-428 horse x0.8 breathe0.04 turn165
at beetle -201,-467 kitten x0.35 breathe0.05 turn63

at tortoise -378,-341 house x2.3 breathe0.02 turn87
at print -342,-356 x0.09 flat turn87
at print -351,-350 x0.09 flat turn87

at pots -399,-177 house x1.4 turn207
at pots -396,-199 horse x0.55 turn207
at decor_wheel -412,-168 kitten x0.5 turn207

at worm -366,276 house x1.0 sway6 turn166
at worm -352,283 horse x0.55 sway6 turn166

at decor_harp -258,297 house x2 turn280
at decor_drum -248,310 horse x1.7 turn280

at hoodoo 0,431 house x0.8 turn219
at hoodoo 19,423 horse x0.35 turn219

at pots 258,217 house x1.25 turn11
on owl 7,6,2 x0.5 breathe0.03
at owl 275,207 horse x0.6 breathe0.03 turn11

at tortoise 358,109 horse x0.9 breathe0.03 turn163
at clod 356,127 kitten x0.7 turn292

at decor_totem3 315,-11 horse x1.7 turn53
at decor_totem2 313,-25 kitten x0.8 turn53

at cactus 80,-321 house x1.15 sway3 turn25
at tree 58,-318 horse x0.5 sway3 turn25

at decor_kiln -191,-110 house x2.1 turn201
at decor_lump_clay -202,-97 horse x1.3 turn201

at decor_volcano -241,88 house x2.4 turn149
at food_mudpie -223,95 kitten x1.5 turn149

strew clod 7 0,0 600 kitten x0.6-1
strew food_mudpie,food_dumpling,food_corn 6 0,0 600 kitten x1-1.6
strew tree 6 0,0 600 house x1-1.9 sway2
strew cactus 6 0,0 600 horse x0.45-0.75 sway3
strew beetle,tortoise 5 0,0 600 horse x0.7-1.1 breathe0.03

strew hoodoo 5 -320,-320 310 house x0.6-1.3
strew cactus 5 320,-320 310 house x1.3-2.1 sway3
strew pots 6 330,300 310 horse x0.5-0.9
strew decor_lump,lump 6 -330,330 310 horse x1.5-2
strew decor_totem1,egg,decor_mud 6 330,330 310 kitten x0.7-1

at decor_snail 580,-81 horse x1.1 turn317
at pots 518,-82 house x1.3 turn60
at lump 518,-110 kitten x0.6 turn63

at decor_totem3 -440,164 house x3.6 turn149
at pots -381,154 horse x0.7 turn253
at cactus -343,210 house x1.2 sway3 turn263
at decor_lump -399,231 horse x1.7 turn159

at decor_totem3 336,-129 horse x1.7 turn330
at pots 274,-122 house x1.3 turn75
]]
