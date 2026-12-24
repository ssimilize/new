-- Film City, what stands where: design/wild/lands/film.md, section 2. The words: shared/Things.luau.
-- Not here: the three Hills, champions, mouse holes, beds, baths and the coin (their systems), the running train, and what has no
-- recipe yet (the piano's crane, the washing lines of the brows, the signal posts, the five house fronts of the backlot).
--
-- In the order of the rows:
--   the countdown 3 2 1 that hangs over the stairs, flags to the gate
--   the pie hole with six flowers that look into it
--   the picture palace on the hat, its arms, four search lights, the cash desk; dancing lamps lead up to it
--   the brows: two bent rows of five houses whose roofs are one road
--   the applause eye (ten gloves clap) and the clapper eye (six clappers, each a little further)
--   the forehead: a film set where three gloves point at one star; banana trouble opposite, its peels lead to the big red bang
--   the nose: the clock; the toothy piano with its tea on one side, the falling piano on the other
--   the moustache: houses on both sides from ear to ear, the baker's front kept free; lamps, hydrants, boxes, phones, gramophones;
--   the cat by the gutter where the coin falls; gloves and hats on the shops
--   the teeth bridge: two octaves lying over the ink
--   the baker with pies, the night watch with one lamp too many, the revolving door to nowhere
--   the chin: lamps to the projector, a rain cloud over ducks, the frog's side of the canal
--   the backlot behind the projector
--   the two ears: station, horn, station master, engine and wagons, smoke that is late
--   houses that walk along the horizon in the paper meadows; then what lies about, a different sort in each quarter
return [[
at lead_3 0,-580 up53 x0.85 far sway1
at lead_2 0,-558 up60 x0.85 sway1.5
at lead_1 0,-536 up68 x0.85 sway2
line decor_flag 34 -30,-636 -30,-540 house x3 sway6
line decor_flag 34 30,-540 30,-570 30,-636 house x3 turn180 sway6
line lamp 36 14,-512 84,-490 horse x1.2 sway5

at food_pie -130,-575 kitten x1.8 bob0.4
ring flower 6 -130,-575 24 horse x1 in sway6

at house_cinema 0,-440 hill far breathe0.008
on arm 46,34,14 roll29 sway5
on arm -46,34,14 turn180 roll29 sway5
at searchlight -80,-392 house x2.2 turn-30 sway4
at searchlight 78,-392 house x2.2 turn30 sway4
at searchlight -80,-496 house x2 turn-140 sway4
at searchlight 78,-496 house x2 turn140 sway4
at hut -44,-366 house x1.8 turn20 sway2
on hat_top 0,9.6,0 x4
line lamp 24 22,-352 22,-270 horse x1.2 sway5
line lamp 24 58,-270 58,-344 horse x1.2 sway5
line lamp 40 124,-492 128,-392 horse x1.3 sway5

at block_bowler -254,-276 house x1 turn14 sway2
at block_bowler -218,-292 house x1 turn7 sway2.5
at block_bowler -181,-300 house x1 sway2
at block_bowler -144,-293 house x1 turn-7 sway2.5
at block_bowler -108,-277 house x1 turn-14 sway2
at block_bowler 108,-277 house x1 turn14 sway2
at block_bowler 144,-293 house x1 turn7 sway2.5
at block_bowler 181,-300 house x1 sway2
at block_bowler 218,-292 house x1 turn-7 sway2.5
at block_bowler 254,-276 house x1 turn-14 sway2

at reel -180,-160 x0.6 up8 turn45 flat
at eyeball -180,-160 house x0.6 turn50 pitch-28 breathe0.02
ring glove 10 -180,-160 101 house x2 in sway7 bob1.2

at reel 180,-160 x0.6 up8 turn-45 flat
at eyeball_shut 180,-160 house x0.6 turn-50 breathe0.04
at clapper 145,-152 house x2 up26 turn-90 sway2
on clapper_arm 0,0,0 roll26 sway5
at clapper 137,-192 house x2 up26 turn-90 sway2
on clapper_arm 0,0,0 roll20 sway5
at clapper 171,-225 house x2 up26 turn-90 sway2
on clapper_arm 0,0,0 roll32 sway5
at clapper 223,-215 house x2 up26 turn-90 sway2
on clapper_arm 0,0,0 roll16 sway5
at clapper 247,-160 house x2 up26 turn-90 sway2
on clapper_arm 0,0,0 roll28 sway5
at clapper 211,-105 house x2 up26 turn-90 sway2
on clapper_arm 0,0,0 roll22 sway5

at star 46,-196 horse x3 up34 spin0.1 bob1
ring glove 3 46,-196 17 horse x1 in sway5
at decor_camera 30,-148 horse x1.8 turn160
on decor_camera_head 0,4.8,0 sway8
at decor_director 72,-150 horse x1.4 turn-150 sway3
on decor_megaphone 2.6,5,1 turn-14 pitch-14
at decor_spot 72,-226 horse x1.5 turn-45
on decor_spot_lamp 0,7.6,0 pitch24 sway6
at decor_clapper 34,-228 horse x1.1 turn30 sway3
on decor_clapper_arm -3.5,6.75,0 roll24 sway6

line decor_peel 17 -24,-236 -40,-200 -52,-158 kitten x0.9 bob0.2
at decor_bananas -60,-142 horse x1.6 turn60 sway6
at decor_plunger -62,-210 horse x1.4 turn80
on decor_plunger_top 0,3,0 bob0.5
on decor_flag 3.8,0.2,0 sway6
at decor_record -36,-176 kitten x1.3
at decor_record -74,-184 kitten x1
at decor_record -40,-128 kitten x1.6

at house_clock 0,10 hill far turn25 sway0.8
on arm 32,44,14 roll40 sway9
on arm -32,44,14 turn180 roll40 sway9
line lamp 40 -22,-114 -66,-78 horse x1.1 sway5
at hydrant 70,-92 horse x1.4 bob0.5
at postbox 116,-30 horse x1.6 turn-90 sway4
at phone 118,66 horse x1.6 turn-110 sway6

at decor_pianola -88,26 horse x1.7 turn90 sway3
on decor_pianola_teeth 0,2.5,1.2 bob0.3
at gramophone -90,60 horse x1.3 turn110 sway5
at teapot -68,32 kitten x0.6 turn80 bob0.4
at teapot -66,46 horse x1.2 turn100 bob0.6
at decor_gramophone -96,-10 horse x1.6 turn70 sway4

at piano 154,28 up72 x0.6 turn-30 pitch90 far bob1.5
at decor_record 132,6 kitten x1.2
at gramophone 188,6 horse x1.3 turn-60 sway5
at alarm 138,68 kitten x0.55 turn-40 sway8

at block_chimney -450,86 house x1 turn8 sway3
at hut -398,97 house x1.8 sway3
on hat_top 0,9.6,0 x4
at block_bowler -344,103 house x1 sway3
at block_chimney -292,102 house x1 turn-4 sway3
at hut -242,101 house x1.9 turn6 sway3
on glove 0,9.6,0 x0.5 sway8
at block_bowler -192,94 house x1 sway3
at block_chimney -122,86 house x1.05 turn4 sway3
at hut -84,85 house x1.7 sway3
on hat_director 0,9.6,0 x4
at block_bowler -40,80 house x1 turn-6 sway3

at block_bowler 124,88 house x1 turn6 sway3
at hut 176,93 house x1.8 sway3
on hat_light 0,9.6,0 x4
at block_chimney 282,102 house x1 sway3
at hut 332,103 house x1.9 turn-4 sway3
at block_bowler 384,101 house x1.05 sway3
at block_chimney 434,90 house x1 turn-10 sway3

at hut -442,155 house x1.8 turn170 sway3
at block_chimney -390,165 house x1 turn180 sway3
at block_bowler -336,168 house x1 turn184 sway3
at hut -284,168 house x1.9 turn180 sway3
on hat_top 0,9.6,0 x4
at block_chimney -232,167 house x1 turn176 sway3
at block_bowler -180,160 house x1 turn174 sway3
at hut -128,155 house x1.7 turn180 sway3
on glove 0,9.6,0 x0.5 sway8
at block_chimney -78,151 house x1 turn176 sway3
at hut -34,148 house x1.8 turn150 sway3

at hut 34,148 house x1.8 turn210 sway3
on hat_director 0,9.6,0 x4
at block_chimney 82,151 house x1 turn184 sway3
at block_bowler 134,156 house x1 turn186 sway3
at block_chimney 190,162 house x1.05 turn186 sway3
at block_bowler 244,167 house x1 turn180 sway3
at block_chimney 450,155 house x1 turn170 sway3

at hut -468,66 house x1.8 turn60 sway3
at hut 462,62 house x1.8 turn-60 sway3
at hut -36,194 house x1.7 turn90 sway3
at hut 38,206 house x1.7 turn-90 sway3
on hat_light 0,9.6,0 x4
at block_chimney -44,250 house x1 turn90 sway3
at hut 40,262 house x1.8 turn-90 sway3

at lamp -462,103 horse x1.3 sway6
at lamp -424,142 horse x1.3 turn180 sway6
at lamp -384,114 horse x1.3 sway6
at lamp -344,152 horse x1.3 turn180 sway6
at lamp -304,119 horse x1.3 sway6
at lamp -264,151 horse x1.3 turn180 sway6
at lamp -204,113 horse x1.3 sway6
at lamp -184,144 horse x1.3 turn180 sway6
at lamp -106,103 horse x1.3 sway6
at lamp -104,137 horse x1.3 turn180 sway6
at lamp -26,97 horse x1.3 sway6
at lamp -20,131 horse x1.3 turn180 sway6
at lamp 22,96 horse x1.3 sway6
at lamp 56,133 horse x1.3 turn180 sway6
at lamp 100,104 horse x1.3 sway6
at lamp 136,139 horse x1.3 turn180 sway6
at lamp 198,113 horse x1.3 sway6
at lamp 216,149 horse x1.3 turn180 sway6
at lamp 268,119 horse x1.3 sway6
at lamp 296,152 horse x1.3 turn180 sway6
at lamp 348,119 horse x1.3 sway6
at lamp 390,148 horse x1.3 turn180 sway6
at lamp 420,110 horse x1.3 sway6
at lamp 468,137 horse x1.3 turn180 sway6

at hydrant -412,117 horse x1.4 bob0.5
at hydrant -156,108 horse x1.2 bob0.5
at hydrant 80,135 horse x1.4 bob0.5
at hydrant 312,117 horse x1.3 bob0.5
at hydrant 438,143 horse x1.2 bob0.5
at postbox -318,153 horse x1.5 turn180 sway4
at postbox 104,100 horse x1.5 sway4
at postbox 370,152 horse x1.5 turn180 sway4
at phone -256,116 horse x1.6 sway6
at phone -52,135 horse x1.6 turn180 sway6
at phone 322,153 horse x1.6 turn180 sway6
at gramophone -364,151 horse x1.2 turn180 sway5
at gramophone -88,101 horse x1.2 sway5
at gramophone 164,145 horse x1.2 turn180 sway5
at gramophone 406,111 horse x1.2 sway5
at cat -70,95 horse x1 turn20 sway6 bob0.4
at bulldog -360,117 horse x1.4 turn10 sway3
at frog 152,104 horse x1.4 turn-20 bob0.6

at key -91,352 house x2 up17 pitch-90
at key -77,352 house x2 up17 pitch-90
at key -63,352 house x2 up17 pitch-90
at key -49,352 house x2 up17 pitch-90
at key -35,352 house x2 up17 pitch-90
at key -21,352 house x2 up17 pitch-90
at key -7,352 house x2 up17 pitch-90
at key 7,352 house x2 up17 pitch-90
at key 21,352 house x2 up17 pitch-90
at key 35,352 house x2 up17 pitch-90
at key 49,352 house x2 up17 pitch-90
at key 63,352 house x2 up17 pitch-90
at key 77,352 house x2 up17 pitch-90
at key 91,352 house x2 up17 pitch-90
at key_black -84,333 house x2 up20 pitch-90
at key_black -70,333 house x2 up20 pitch-90
at key_black -42,333 house x2 up20 pitch-90
at key_black -28,333 house x2 up20 pitch-90
at key_black -14,333 house x2 up20 pitch-90
at key_black 14,333 house x2 up20 pitch-90
at key_black 28,333 house x2 up20 pitch-90
at key_black 56,333 house x2 up20 pitch-90
at key_black 70,333 house x2 up20 pitch-90
at key_black 84,333 house x2 up20 pitch-90

at house_baker 345,238 hill far turn180 breathe0.01
on arm 44,44,4 roll-29 sway8
on arm -44,44,4 turn180 roll-29 sway8
at food_pie 328,170 kitten x1.8 bob0.6
at food_pie 345,167 kitten x1.8 bob0.8
at food_pie 362,170 kitten x1.8 bob0.6
at food_hotdog 305,166 kitten x1.6 bob0.6
at food_soda 386,166 kitten x1.6 bob0.6

at house_night 192,414 hill far turn-140 breathe0.006
on arm 40,52,4 roll6 sway5
on arm -40,52,4 turn180 roll6 sway5
at lamp 130,372 house x2.2 turn-120 sway4

at decor_door 76,288 horse x1.2 turn-90
on decor_door_wings 0,0,0 spin0.3

line lamp 38 19,366 19,482 horse x1.2 turn180 sway6
line lamp 38 -19,482 -19,412 -19,366 horse x1.2 sway6
at decor_cloud_peg -92,452 horse x1.3
on decor_cloud 0,6.4,0 bob0.8
at duck -88,438 horse x1.1 turn60 bob0.5
at duck -74,448 kitten x0.7 turn80 bob0.5
at duck -64,460 kitten x0.55 turn90 bob0.5
at frog 58,372 kitten x0.7 turn-60 bob0.5
at teapot 72,384 horse x1.3 turn-80 bob0.6
line flower 34 -232,196 -168,262 -92,294 kitten x0.45 sway6
line flower 34 92,294 168,262 232,196 kitten x0.45 sway6

at projector 0,531 hill x1.6 turn180 far breathe0.01
at beam 0,530 up66 turn180 pitch-12 flat
at decor_director -62,556 horse x1.4 turn40 sway3
on decor_megaphone 2.6,5,1 turn-14 pitch-14
at decor_camera -52,584 horse x1.8 turn150
on decor_camera_head 0,4.8,0 sway8
at decor_spot 46,586 horse x1.6 turn-150
on decor_spot_lamp 0,7.6,0 pitch24 sway6
at decor_clapper 58,570 horse x1.3 turn-60 sway3
on decor_clapper_arm -3.5,6.75,0 roll24 sway6
at decor_lamp -34,600 horse x1.1
on decor_lamp_body 0,0.6,0 sway7
at decor_lamp 16,604 horse x1.1 turn20
on decor_lamp_body 0,0.6,0 sway7
at decor_record -22,568 kitten x1.4

at decor_station -576,-28 house x4 turn60
on decor_horn 0,12.6,0 x1.5 turn-60 sway6
at alarm -544,-6 horse x2 turn70 sway7
at engine -501,-60 house x1 turn90 bob0.4
at wagon -500,-32 horse x1 turn90 bob0.6
at wagon -500,-10 horse x1 turn90 bob0.6
at wagon -500,12 horse x1 turn90 bob0.6
at smoke -505,38 house x2 turn90 bob1.5

at decor_station 576,-30 house x4 turn-60
on decor_horn 0,12.6,0 x1.5 turn60 sway6
at alarm 544,-10 horse x2 turn-70 sway7
at wagon 500,-52 horse x1 turn-90 bob0.6
at wagon 500,-30 horse x1 turn-90 bob0.6
at wagon 500,-8 horse x1 turn-90 bob0.6
at decor_wagon 532,-58 kitten x1.2 turn-50 bob0.3
at decor_engine 538,-48 kitten x0.8 turn-50 bob0.3

at block_chimney 452,-566 hill x2.5 turn-35 far sway3
at block_bowler 578,-430 hill x2.2 turn-70 far sway3
at block_bowler -452,566 hill x2.5 turn140 far sway3
at block_chimney -578,436 hill x2.2 turn110 far sway3

at teapot 478,-478 horse x1.5 turn-30 bob0.7
at teapot 496,-466 horse x1.2 turn-80 bob0.7
at teapot 476,-454 horse x1 turn40 bob0.7
at duck 410,-420 horse x1.6 up50 turn-120 bob2
at duck -410,420 horse x1.6 up50 turn60 bob2

strew flower 14 0,0 600 kitten x0.35-0.5 sway6
strew flower 8 0,0 600 horse x0.8-1.6 sway5
strew hydrant 4 0,0 590 horse x1.1-1.7 bob0.5
strew lamp 6 0,0 590 horse x0.9-1.4 sway5
strew hut 5 0,0 590 house x1.7-2.4 sway3
strew glove,megaphone 7 -340,-350 240 horse x1-1.2 sway6
strew clapper,alarm 7 340,-350 240 horse x0.9-1.5 sway5
strew teapot,decor_peel 10 -340,340 260 kitten x0.45-0.65 bob0.4
strew phone,alarm,postbox 8 340,350 260 kitten x0.4-0.55 sway6
strew hat_top,hat_director,hat_light 6 -200,-120 360 kitten x1.6-2 bob0.3
strew flower,decor_peel 6 0,-590 45 kitten x0.4-0.6 sway6
]]
