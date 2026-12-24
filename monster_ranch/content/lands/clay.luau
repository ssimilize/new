-- Written by systems/land/tools/pages.py from design/wild/lands/clay.md: change it there.
return {
	ground = [[
base 70; ridge -640,-560 -640,640 660,640 40 116 50
spiral 560 0.6 590 90 10 14
table 0 0 176 6 18
ridge 0,-650 0,-520 56 14 16; ridge 650,0 560,0 56 14 16
ridge -650,-650 650,-650 44 20 50; ridge 650,-650 650,650 44 20 50
table 604 -66 28 20 14; table -66 -604 28 20 14
ridge 590,0 590,92 30 14 12; table 572 92 38 14 14; ramp 590,120,14 560,178,40 34 10
square 520 270 88 40 20; square 508 -506 88 70 12
ramp 10,-612,18 238,-592,70 34 12; table 300 -566 60 70 14
table -480 -480 118 30 26; ramp -345,-345,10 -408,-408,30 44 12
table -480 470 104 40 24; ramp -312,300,10 -400,392,40 44 12
table 425 480 96 -3 22; ramp 268,268,10 352,398,2 44 12
table -130 572 62 40 18; ramp -112,425,10 -124,520,40 34 10
ridge 0,-466 0,-330 4 10 4; ridge 0,-250 0,-174 4 8 4; ridge -412,-110 -270,-72 4 10 4; ridge 300,-398 206,-273 4 10 4
table -236 0 22 7 8
]],
	roads = [[
spiral spiral 560 0.6 590
north 0,-650 0,-506
high 0,-612 238,-592 300,-540 405,-500
hands -339,-339 -408,-408
spindle -304,304 -400,392
mire 262,262 352,398
bowl -112,418 -124,530
press 600,0 590,60 590,120 560,178
]],
	spots = [[
gate jelly 640 0; gate plush 0 -640
seesaw jelly 604 -66; seesaw plush -66 -604
bath clay -132 158 15; bath press 572 112 10; print puddle -236 0 10
hill spindle -480 470 100; hill gravel -262 -262 56; hill mudge 425 480 95
bed bed1 520 270; bed bed2 508 -506
champion bullseye -30 -492; champion strike -92 540; champion been_there -480 90
hole thin_way 0 -470; hole keyhole -440 -45; hole blue_pipes 298 -392; hole pot_maze -150 -250
]],
	herds = [[
scarabit 0 10 8-16 395 -330 70; scarabit 1 6 8-16 -345 -345 40; mudpuff 1 12 18-7 330 380 60; mudpuff 0 4 18-7 -236 0 40
castlet 1 10 6-20 -430 -140 60; castlet 2 5 6-20 0 -290 60; castlet 3 1 6-20 60 390 30
pebblet 1 12 5-11 -210 370 60; pebblet 2 3 5-11 300 -200 40; pebblet 0 2 5-11 140 -240 30; pebblet 3 1 5-11 -510 -260 40
]],
}
