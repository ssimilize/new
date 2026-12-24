-- Written by systems/land/tools/pages.py from design/wild/lands/film.md: change it there.
return {
	ground = [[
base 18
table 0 0 470 20 40
ramp -320,-335,30 320,-335,30 20 14; ridge -200,-440 200,-440 88 44 14
ramp 0,-600,20 0,-528,44 14 8; ramp 40,-350,44 40,-268,20 14 8
table -180 -160 85 8 12; table 180 -160 85 8 12; table 0 -245 45 20 12
table 0 10 60 46 30
ridge -250,215 -170,290 -60,325 60,325 170,290 250,215 16 -6 12
ring 0 0 500 12 20 14; table -575 0 45 20 20; table 575 0 45 20 20; table 0 565 62 20 20
table -130 -575 12 6 4
square -530 -530 88 20 14; square 530 530 88 20 14
ridge -650,-650 650,-650 22 20 50; ridge -650,650 650,650 22 20 50; ridge -650,-650 -650,650 22 20 50; ridge 650,-650 650,650 22 20 50
]],
	roads = [[
north 0,-640 0,-535 100,-505 105,-385 40,-350 40,-268 0,-245 0,-110 85,-60 95,20 60,95 0,112
mouth 0,112 0,325 0,420 0,500
west -640,0 -520,40 -480,118 -360,135 -250,135 -130,122 0,112
east 0,112 130,122 250,135 360,135 480,118 520,40 575,0
rail ring 0 0 500
]],
	spots = [[
gate painted 0 -640; gate jelly -640 0; seesaw painted 28 -600; seesaw jelly -600 28
place countdown_gate 0 -575 45; place picture_palace 0 -440 75; place applause_eye -180 -160 85; place clapper_eye 180 -160 85; place quarter_to_three 0 10 60; place moustache_street 0 112 30
place brow_left -180 -285 30; place brow_right 180 -285 30; place teeth_bridge 0 325 40; place the_baker 345 235 62; place night_watch 190 410 55; place piano_corner 150 30 32
place ear_left -575 0 45; place ear_right 575 0 45; place the_backlot 0 565 60; place pie_hole -130 -575 28
hill interval -360 -20 110; hill matinee 360 -20 110; hill understudy -330 330 105; bed top_margin -530 -530; bed end_credits 530 530
bath film -95 -590 12; bath film -560 70 14; bath film 85 545 12; print coin -60 104 2; champion jowl -180 -100; champion twelve_string -70 380; champion top_hat 60 -365
hole mouse_palace 30 -385; hole clockwork 0 75; hole piano_works 178 45; hole prompters_box -150 -262; door fallen_lamp -150 120 2; door keyhole 190 352 0; door missing_house 230 124 2
task tin_man light 0 530; task thin_tooth gap 45 55; task short_train gap -520 60; task loud_horn noise -230 135; task smoke_race race 575 30; task roof_dance hide 180 -285; task duck_herd herd 0 420
]],
	herds = [[
boolet 0 7 0-4 0 112 90; boolet 1 7 0-4 190 350 45; boolet 2 2 0-4 -60 -240 50; wyrmlet 1 10 6-10 -530 530 70; wyrmlet 0 3 6-10 -480 120 40; wyrmlet 1 6 6-10 90 410 50; wyrmlet 2 2 6-10 60 420 60
batterfly 1 8 18-21 530 -530 70; batterfly 2 3 18-21 -180 -290 30; batterfly 0 4 18-21 180 -285 30; batterfly 3 1 19-20 530 -530 60
eclipsette 1 8 12-14 160 -440 50; eclipsette 0 2 12-14 0 -245 30; eclipsette 2 1 12-14 -160 -440 50; eclipsette 3 1 12-13 -170 -440 60
]],
}
