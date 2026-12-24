-- Written by systems/land/tools/pages.py from design/wild/lands/foil.md: change it there.
return {
	ground = [[
base 58; slope -20 -20
table -205 -205 205 96 80
table 205 205 124 22 44; table 0 0 44 62 60
table -545 -200 90 88 40; table -330 -545 88 90 40; table 420 -260 98 50 50
table -560 -560 66 104 40; table 60 -530 74 66 40; table 130 -330 58 64 40; table 250 -130 54 52 40
table -105 326 60 50 40; table -190 490 72 40 40; table -470 330 56 58 40; table -300 110 66 66 40; table -480 90 62 74 40
table 100 520 58 30 40; table 480 470 92 24 40; table -330 404 26 54 20
ridge -650,650 650,650 44 20 50; ridge 650,-650 650,650 22 20 50
square -535 535 88 46 22; square 535 -535 88 42 22
ramp -16,-190,96 0,-20,62 40 24; ramp -190,-20,96 -20,0,62 40 24; ramp 0,632,20 0,500,44 40 20; ramp 632,2,20 500,22,46 40 20
]],
	roads = [[
eight 0,0 130,10 270,30 370,110 405,220 370,340 270,395 150,385 60,310 15,180 0,0 -15,-180 -60,-310 -150,-385 -270,-395 -370,-340 -405,-220 -370,-110 -270,-30 -130,-10 0,0
midway 0,650 0,540 -30,430 -14,320 15,180
east 650,0 520,20 370,110
tents -30,430 -118,475
corner -370,-340 -450,-430 -510,-515
west -270,-30 -375,15 -392,90 -400,190 -445,275
]],
	spots = [[
gate plush 0 640; gate fluff 640 0
seesaw plush 72 600; seesaw fluff 604 -60
bath foil 100 520 14; print tub -330 404 4.5
hill festoon -545 -200 92; hill clatter 420 -260 100; hill nobody -330 -545 88
bed bed1 -535 535; bed bed2 535 -535
champion puck -110 -120; champion aria 130 -450; champion blinkers -250 300
hole boards -20 470; hole striker -205 -120; hole ball 205 110; hole mirrors -480 150
]],
	herds = [[
lanternling 0 10 18-6 -40 440 60; lanternling 1 8 18-6 -420 -60 50; lanternling 3 1 20-4 -180 30 60; nullkit 0 6 22-4 -450 -470 50
nullkit 1 6 22-4 240 -470 80; nullkit 2 2 23-4 560 200 50; brassling 1 14 9-21 -180 30 70; brassling 2 3 9-21 -380 200 50
lodebug 1 12 8-18 300 -390 50; lodebug 2 3 8-18 340 260 60; lodebug 3 1 10-16 560 120 60
]],
}
