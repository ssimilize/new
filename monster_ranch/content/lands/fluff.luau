-- Written by systems/land/tools/pages.py from design/wild/lands/fluff.md: change it there.
return {
	ground = [[
base 18
mound 0 -330 420 6; mound -120 330 330 6
table 0 -90 215 24 30
table -300 -470 90 90 60; table 300 -470 90 90 60; table 0 -480 112 24 30
ramp -440,-220,20 -335,-405,90 14 12; ramp 440,-220,20 335,-405,90 14 12
ridge -290,205 -100,195 130,205 12 44 32; ridge -290,285 -60,295 130,283 12 44 32
ridge -290,362 -140,352 130,365 12 44 32; ridge -290,440 0,446 130,436 12 44 32
table -420 330 112 20 24
table -490 -120 75 80 14
table 420 190 130 -20 50
table -540 170 60 20 20; table 440 445 70 22 30; table 540 -200 34 22 14
square -535 -340 88 20 14; square 535 -340 88 20 14
ridge -650,-650 650,-650 22 20 50; ridge -650,650 650,650 22 20 50; ridge -650,-650 -650,650 22 20 50; ridge 650,-650 650,650 22 20 50
]],
	roads = [[
south 0,640 0,540 0,446 0,290 0,150
cat ring 0 -90 240
west -640,0 -420,15 -240,-60
east 240,-90 420,-105 640,-120
pillow_west -300,-10 -375,-90 -395,-185 -440,-220 -335,-405
pillow_east 235,-130 330,-190 440,-220 335,-405
quiet 0,540 120,500 168,420 168,250 200,60
camp 0,540 -190,500 -330,480
]],
	spots = [[
gate toon 0 640; gate foil -640 0; gate moon 640 -120; seesaw toon 28 600; seesaw foil -600 28; seesaw moon 600 -92
place slipper_left -110 580 44; place slipper_right 110 580 44; place tiptoe_meadow 250 530 72; place four_folds -60 325 40; place cat_and_braid 0 -90 215; place counting_fence -310 90 45; place nightstand -490 -120 75
place bolsters_pillow -300 -470 90; place bolstrids_pillow 300 -470 90; place the_comb 420 -105 66; place itchy_mammoth -540 170 60; place mobile_meadow 240 360 50; place dandelions 440 445 70; place cocoa_camp -260 555 54; place the_ferry 285 65 32; place the_pile 540 -200 30
hill nana 0 -480 110; hill bedwarmer -420 330 110; hill lull 420 190 105; bed left_side -535 -340; bed right_side 535 -340; bath fluff 178 575 14; bath fluff -255 45 14; print pea 540 -200 1; champion dolly 250 500; champion sir_dangle 420 -70; champion bolster -300 -440
hole left_toe -110 612; hole buttonhole -200 240; hole cats_ruff 125 -20; hole drawer -396 -120; door comb_tooth 420 -130 2; door button -20 325 0; door shake_pillow 240 -400 2
task flock flock -310 90; task button_fit gap 60 245; task loud_box noise 240 330; task short_blanket gap -150 480; task seed_race race 440 420; task pillow_fight sumo -300 -470; task mist_herd herd 150 -290
]],
	herds = [[
cindlet 0 8 17-22 -80 240 90; cindlet 0 3 17-22 -200 400 50; cindlet 1 8 17-22 -200 325 80; cindlet 2 1 17-22 -260 555 40
yetikit 1 7 6-11 -300 -470 80; yetikit 2 5 6-11 300 -470 80; yetikit 0 2 6-11 180 -320 40; yetikit 3 1 8-10 150 -290 50
frostfly 1 12 4-8 440 445 90; frostfly 0 3 4-8 240 360 50; frostfly 2 1 4-8 150 -290 60
floelet 1 10 22-3 330 210 100; floelet 0 2 22-3 285 65 30; floelet 2 1 22-3 520 230 60; floelet 3 1 22-1 420 330 60
]],
}
