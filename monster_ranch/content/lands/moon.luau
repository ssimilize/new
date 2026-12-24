-- Written by systems/land/tools/pages.py from design/wild/lands/moon.md: change it there.
return {
	ground = [[
base 18
table -40 60 300 12 80
ridge -220,-430 0,-480 240,-440 410,-300 480,-110 470,60 30 90 70
ramp -420,-345,20 -220,-430,90 20 30; ramp 370,270,20 470,60,90 20 30
table 545 170 70 24 24; table 540 -510 84 14 30; ramp 510,-430,16 410,-300,90 15 24
table -40 60 150 10 10; table -40 60 14 24 8
table -430 130 112 22 30; table -430 130 54 6 20
table 440 400 108 22 24; table -90 -235 102 16 20
table 330 60 40 4 14; table 285 5 10 10 8; table 362 112 12 9 8; table 300 118 8 11 6
table 190 -150 58 22 20; table -330 -300 54 20 14
square -520 500 88 20 14; square -535 -490 88 20 14
ridge -650,-650 650,-650 22 20 50; ridge -650,650 650,650 22 20 50; ridge -650,-650 -650,650 22 20 50; ridge 650,-650 650,650 22 20 50
]],
	roads = [[
west -640,-120 -420,-80 -300,20 -212,40
south 240,640 240,500 130,340 60,205
disc ring -40 60 176
crescent -212,40 -290,-170 -420,-240 -420,-345 -220,-430 0,-480 240,-440 410,-300 480,-110 470,60 370,270 240,340 130,340
bakery 132,40 185,-20 188,-90
dark 410,-300 510,-430
night -90,230 -215,305 -255,390 -430,370
]],
	spots = [[
gate fluff -640 -120; gate painted 240 640; seesaw fluff -600 -148; seesaw painted 268 600; bath moon 175 505 14; bath moon -585 -60 14; bed earthlight -520 500; bed lullaby -535 -490; print pinhead 338 48 0.5
place torn_seam 240 565 45; place crumb_steps 120 555 48; place the_biscuit -40 60 150; place night_bakery 190 -150 56; place four_hares -330 -300 50; place crescent_road 0 -480 30; place telescope 405 -305 55
place old_moons 545 170 70; place robot_craters 330 60 60; place dark_side 540 -510 80; place night_shift -255 455 58; place rocket_yard 20 400 50; place toy_station 110 -330 45; place sky_stairs -215 305 40
hill plum -430 130 110; hill orbit 440 400 105; hill nod -90 -235 100; champion glass 300 30; champion ninety_nine 372 80; champion crust 150 -85
hole chocolate_tunnel 95 170; hole jam_jar -240 470; hole lamp_cupboard -20 -372; hole robot_works 352 30; door shaft_lid 285 5 2; door oven_flap 215 -92 0; door drifting_rock -215 250 2
task safe balance -40 60; task big_star light 60 -470; task heavy_rocket balance 20 400; task stiff_key gap 372 60; task crescent_race race 20 370; task rock_push sumo 60 290; task toad_drive herd 60 290
]],
	herds = [[
gravitoad 1 12 10-16 60 300 80; gravitoad 0 3 10-16 330 60 50; gravitoad 2 2 10-16 -300 270 40; twinklet 0 9 19-1 0 -480 90; twinklet 1 7 19-1 -200 -380 60
orbiton 2 4 2-8 480 -500 90; orbiton 1 9 2-8 540 -510 90; orbiton 0 2 2-8 545 170 50; orbiton 3 1 3-5 560 -340 50
dawnling 1 9 4-7 240 -440 70; dawnling 0 2 4-7 420 -300 40; dawnling 2 2 4-7 470 0 50; dawnling 3 1 5-7 480 -110 40
]],
}
