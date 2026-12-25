-- Written by systems/land/tools/pages.py from design/wild/lands/jelly.md: change it there.
return {
	ground = [[
base 16
mound -480 470 170 10; mound 480 -430 200 14; mound -470 60 130 8
table 0 0 280 -14 44
ring 0 0 330 34 10 14
table 0 0 116 2 24
table -340 -340 66 16 26; table 340 -340 66 16 26; table 345 335 66 16 26; table -345 335 66 16 26
ridge -650,690 650,690 150 -30 50
table 0 505 118 -26 40
ridge 0,270 0,400 60 -14 16
table -205 -530 90 14 30; table 440 520 80 14 30; table 215 62 62 -4 12
table -500 175 60 12 24; table -500 175 24 3 14
table 195 -545 46 16 20; table 195 -545 14 11 8
square -520 -210 88 18 24; square 520 -210 88 18 24
ridge -650,-650 650,-650 44 20 50; ridge -650,-650 -650,650 44 20 40; ridge 650,-650 650,650 44 20 40
]],
	roads = [[
north 0,-650 0,-560 0,-440 0,-345
west -650,0 -520,0 -345,0
east 650,0 520,0 345,0
ring ring 0 0 330
southwest -233,233 -262,275 -300,420 -420,500 -520,480
southeast 233,233 275,262 275,400 330,440
]],
	spots = [[
gate toon 0 -640; gate clay -640 0; gate film 640 0
seesaw toon -75 -600; seesaw clay -600 70; seesaw film 600 -65
bath jelly 195 -545 14; print pond -500 175 46
hill burble -205 -530 90; hill pancake 215 62 66; hill lamplight 440 520 84
bed bed1 -520 -210; bed bed2 520 -210
champion moo 285 -285; champion custard 215 415; champion octavio -395 55
hole piano -290 -300; hole sock 290 -305; hole glass 60 345; hole under_candy 470 120
]],
	herds = [[
bubblin 0 10 6-19 -130 -322 70; bubblin 1 8 6-20 -470 60 80; jellow 0 6 0-24 520 170 70
jellow 1 12 19-6 -235 117 90; jellow 2 4 19-6 60 -210 90; tempestray 1 14 9-21 90 235 110; tempestray 2 2 17-21 -480 470 90
gulperling 1 6 20-5 150 600 60; gulperling 2 2 21-4 -80 620 60; gulperling 3 1 22-4 -400 625 40; tempestray 3 1 10-20 0 230 60
]],
}
