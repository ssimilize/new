-- Written by systems/land/tools/pages.py from design/wild/lands/toon.md: change it there.
return {
	ground = [[
base 9
mound 230 -150 120 5; mound -400 160 90 8; mound -200 -430 90 6; mound -380 -85 75 14
table 115 -350 34 36 42
table -330 -300 72 12 20
table 365 -75 85 8 16; table 330 -330 86 8 14; table -345 330 86 7 14
table 335 330 70 3 26
table -125 395 45 9 14
table 370 145 50 8 14; ridge 325,118 415,118 10 14 9; ridge 325,148 415,148 10 14 9; ridge 325,178 415,178 10 14 9
table 180 398 17 3 7; table 158 380 7 5 4
table 0 20 200 2.2 40
ridge -34,-8 34,-8 76 -20 20; table 0 -10 48 -22 14
table -88 72 17 -7 11; table -32 104 17 -7 11; table 32 104 17 -7 11; table 88 72 17 -7 11
table -407 -552 52 20 20; table -262 -552 52 20 20; table -117 -552 52 20 20; table 117 -552 52 20 20; table 262 -552 52 20 20; table 407 -552 52 20 20
table 552 -407 52 20 20; table 552 -262 52 20 20; table 552 -117 52 20 20; table 552 117 52 20 20; table 552 262 52 20 20; table 552 407 52 20 20
table -407 552 52 20 20; table -262 552 52 20 20; table -117 552 52 20 20; table 117 552 52 20 20; table 262 552 52 20 20; table 407 552 52 20 20
table -552 -407 52 20 20; table -552 -262 52 20 20; table -552 -117 52 20 20; table -552 117 52 20 20; table -552 262 52 20 20; table -552 407 52 20 20
ridge -650,-650 650,-650 40 20 16; ridge -650,-650 -650,650 40 20 16; ridge 650,-650 650,650 40 20 16; ridge -650,650 650,650 40 20 16
ridge -32,-612 -36,-450 -60,-350 -190,-245 -285,-110 -318,30 -288,170 -238,300 -180,342 -130,340 -60,325 15,305 10 -5 8
ridge 32,112 26,165 5,205 10,250 15,305 -10,352 -36,430 -32,612 10 -5 8
]],
	roads = [[
north 0,-650 0,-480 15,-400 15,-300
east 300,30 400,34 480,0 650,0
south 15,351 8,400 2,440 0,480 0,650
west -650,0 -480,0 -440,36 -438,-75 -425,-170 -380,-235 -330,-300 -250,-350 -120,-375 15,-400
round 15,-300 170,-255 285,-165 275,-40 300,30 302,110 265,235 225,325 170,345 90,345 8,352 -40,365 -125,390
back -125,390 -180,440 -265,445 -440,440 -445,330 -445,130 -440,36
inner 90,345 70,250 80,150
shore 80,150 135,95 130,-20 70,-105 -70,-105 -135,-20 -140,60 -120,120 -50,165
]],
	spots = [[
gate fluff 0 -640; gate painted 640 0; gate jelly 0 640; gate plush -640 0
seesaw fluff 28 -600; seesaw painted 600 -28; seesaw jelly 28 600; seesaw plush -600 -28
bath ink -225 395 20; bath jelly 66 604 8; bath plush -560 30 8; print lake 0 20 130
hill bolster 365 -75 85; hill posy 330 -330 85; hill blot -345 330 85
champion honk -300 -330; champion baa 190 125; champion bean -350 -60
hole under_the_dog -172 60; hole drain -300 -262; hole grass_a 300 300; hole grass_b 372 345; hole hat_den -412 -52; hole toe_door 287 -42
hole mill_mole 70 -372; hole fourth_dent 139 377; hole goose_nest -112 420; hole ink_cork -262 424; hole posy_root 262 -262; hole tail 214 296
task underpants wind -330 -300; task sheep_bridge gap -130 340; task snore noise 276 -18; task bale_cork plug 300 372; task third_stone gap 60 128
task snail_scale balance -372 -262; task sun_shade light -272 -268; task express race 184 149; task round_dog race 90 345; task goose_crossing herd -88 392; task budling_seek hide 335 330
home s1 -407 -552; home s2 -262 -552; home s3 -117 -552; home s4 117 -552; home s5 262 -552; home s6 407 -552; home s7 552 -407; home s8 552 -262
home s9 552 -117; home s10 552 117; home s11 552 262; home s12 552 407; home s13 -407 552; home s14 -262 552; home s15 -117 552; home s16 117 552
home s17 262 552; home s18 407 552; home s19 -552 -407; home s20 -552 -262; home s21 -552 -117; home s22 -552 117; home s23 -552 262; home s24 -552 407
]],
	herds = [[
budling 0 7 5-20 335 330 70; budling 1 3 5-20 335 330 70; budling 0 3 5-20 -125 395 40; budling 1 3 5-20 -125 395 40; budling 1 4 5-20 220 -405 25; budling 2 2 5-20 220 -405 25
staticat 1 10 7-19 370 145 55; staticat 2 1 7-19 370 145 55; staticat 3 1 0-24 370 145 55; staticat 1 4 7-19 -385 110 35; staticat 0 4 7-19 235 -210 30; staticat 1 3 7-19 235 -210 30
inklet 2 3 18-6 -330 -300 70; inklet 1 4 18-6 -330 -300 70; inklet 0 2 18-6 -225 395 45; inklet 1 4 18-6 -225 395 45; inklet 2 1 18-6 -225 395 45
cometkit 1 4 21-4 0 -205 30; cometkit 3 1 21-4 -170 -430 35; yetikit 1 4 0-24 0 -440 25; mossbun 2 1 0-24 440 0 25
budling 3 1 0-0 430 430 8
]],
}
