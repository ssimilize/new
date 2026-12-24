# Film City (`film`, middle of the land at 1300, 1300)

**Draw it from memory:** a round face with a bowler hat. The black hat has the Picture Palace on it, two sunken squares are the eyes and real eyeballs roll in them, the nose is a hill with a clock, the main street is the moustache, a canal of ink is the laughing mouth and piano keys are its teeth. Both cheeks are asleep. A railway runs round the head, the ears are its stations, a projector is the bow tie.
**What it asks of the hands: the right moment.** Everything comes round again here, and you can take back five seconds.
Stuff **film**; families batterfly, boolet, wyrmlet, eclipsette. `recipe x2.5` = scale; sizes of recipes are measured, other numbers are starting values, **[new]** = to be built.

## 1. The feeling

Black, white and every grey between, flickering twelve times a second; a honky-tonk piano plays faster when you do, and everything in the street bobs to it, lamps and hydrants too.
Over the seam from Painted the last colour runs off the grass like water, a frame with a big 3 hangs in the way, you burst through 3, 2, 1, and only you, your monster and the stars still have a colour.

## 2. The map

Ground words as in `jelly.md`, section 2 (w of a band = half its width, e = how far it blends outside); `ramp x,z,y x,z,y w e` = a band that climbs from the first height to the second.
```ground
base 18
table 0 0 470 20 40                                                                    # the head
ramp -320,-335,30 320,-335,30 20 14; ridge -200,-440 200,-440 88 44 14                # brim and crown of the hat
ramp 0,-600,20 0,-528,44 14 8; ramp 40,-350,44 40,-268,20 14 8                         # stairs up from the seam, stairs down to the forehead
table -180 -160 85 8 12; table 180 -160 85 8 12; table 0 -245 45 20 12                 # eyes, forehead
table 0 10 60 46 30                                                                    # nose
ridge -250,215 -170,290 -60,325 60,325 170,290 250,215 16 -6 12                        # the ink canal
ring 0 0 500 12 20 14; table -575 0 45 20 20; table 575 0 45 20 20; table 0 565 62 20 20       # railway, ears, bow tie
table -130 -575 12 6 4                                                                 # the Pie Hole
square -530 -530 88 20 14; square 530 530 88 20 14                                     # beds
ridge -650,-650 650,-650 22 20 50; ridge -650,650 650,650 22 20 50; ridge -650,-650 -650,650 22 20 50; ridge 650,-650 650,650 22 20 50
```
Cobbles and paper; ways are `strip` laid end to end, black with holes along both sides. The four corners outside the railway are white paper meadows with pencil grass. East and south is no neighbour: a black frame with rounded corners stands there, and who walks into it comes in again at the nearest station, slightly surprised.

| # | Place | x, z, r | What stands there |
|---|---|---|---|
| 1 | **Countdown Gate** | 0, -575, 45 | `lead_3`, `lead_2`, `lead_1` one behind the other, 25 apart; whoever goes through leaves `lead_torn`, new after 2.2 s |
| 2 | **Picture Palace** | 0, -440, 75 | `house_cinema` (113 high) on the hat: its door laughs, the carpet is its tongue; 4 `searchlight`, a `hut` as cash desk; Small Cup on the carpet |
| 3 | **Applause Eye** | -180, -160, 85 | sunk 12 deep; floor `reel` x0.6, in the middle an `eyeball` that follows the largest monster; 10 `glove` x2 clap for whoever does something for the first time |
| 4 | **Clapper Eye** | 180, -160, 85 | the same, but shut (`eyeball_shut`); 6 `clapper` + `clapper_arm` x2 bite in turn, second place of the law |
| 5 | **Quarter to Three** | 0, 10, 60 | the nose: `house_clock` (110 high), its hands are its moustache; wrong all day and right once: then it gives a thing away |
| 6 | **Moustache Street** | 0, 112, 30 | from ear to ear: 12 `block_chimney`, 10 `block_bowler`, 14 `hut`, 24 `lamp`, 5 `hydrant`, 3 `postbox`, 3 `phone`, 4 `gramophone`; shops for hats and clothes; all of them dance |
| 7 | **The Brows** | -180, -285, 30 and 180, -285, 30 | two bent rows of 5 `block_bowler`: the roofs (y 50) are one road, with washing lines and jumps of 12 studs |
| 8 | **Teeth Bridge** | 0, 325, 40 | 14 `key` x2 and 10 `key_black` x2 side by side over the canal; each sinks under your weight and plays: kitten high, hill so low that the lamps shake |
| 9 | **The Baker** | 345, 235, 62 | `house_baker`, pies on the sill (`food_pie` x3): treats; throws one at whoever walks by in time |
| 10 | **The Night Watch** | 190, 410, 55 | `house_night`: half its windows are awake. One lamp too many burns: look which |
| 11 | **Piano Corner** | 150, 30, 32 | `piano` x0.6 hangs from a crane **[new]** and falls every 20 s, mouth first: whoever stands still is in its mouth and gets a star |
| 12 | **The Ears** | -575, 0, 45 and 575, 0, 45 | two stations: `decor_station` x4, `decor_horn` x6 as ear and loudspeaker, `alarm` as station master |
| 13 | **The Backlot** | 0, 565, 60 | `projector` x1.6 (94 high); behind it all is only painted: 5 house fronts **[new]** with props behind them; section 6 |
| 14 | **The Pie Hole** | -130, -575, 28 | first toy of the law |

The **ring railway**: `engine` and 15 `wagon`, 16 in all, 196 studs apart, 39 studs/s: a lap takes 80 s, and five seconds after a wagon the next one is exactly where it was. A `smoke` runs behind and never catches up. Everybody may jump on.
With a golden rim: lamps, hydrants, phones, gramophones, huts (natural house), pies, keys, clappers, wagons at the stations. On foot in town: `cat`, `bulldog`, 6 `flower`, 3 `teapot`, 2 `duck` in the air, `frog`.
```roads
north 0,-640 0,-535 100,-505 105,-385 40,-350 40,-268 0,-245 0,-110 85,-60 95,20 60,95 0,112
mouth 0,112 0,325 0,420 0,500
west -640,0 -520,40 -480,118 -360,135 -250,135 -130,122 0,112
east 0,112 130,122 250,135 360,135 480,118 520,40 575,0
rail ring 0 0 500
```
**Ride check** (horse, from Painted): 0 to 2 s three frames; 4 s palace door laughs; 7 s an eye finds you; 10 s nose chimes; 12 s piano falls; 14 s moustache dances; 18 s you play the bridge; 22 s train; 24 s projector. Longest empty stretch 4 s; only the four corners are meant to be quiet.
Beds for walking ranches: *Top Margin* (-530, -530), *End Credits* (530, 530). Grazing: paper meadows (530, -530) and (-530, 530), chin (0, 420), canal banks.

## 3. Four floors

| Floor | What is there, what one does | At home |
|---|---|---|
| Kitten | inside walls: keyholes, clockwork, the works of the piano, under the palace seats a second palace for mice; turn the small wheel and the big hand moves | **boolet**, 0 to 4 (come out of keyholes, hide when you face them) |
| Horse | streets, ink canal, hop on the train, outrun the smoke; slam makes all lamps jump | **wyrmlet**, 6 to 10 (warm themselves on the rails, smoke rings) |
| House | roofs and brows as a road; dance with the houses: do what they do for eight beats and they lift their hats; stand in for a missing house in a row | **batterfly**, 18 to 21 (hang under eaves, start all at once at 18) |
| Hill | the grey city like a toy; turn the projector and choose which quarter has light; sit down beside the palace and be taken for a cinema | **eclipsette**, 12 to 14 (stands on the hat before the lamp of the day: noon goes dark; only comes down to a hill) |

## 4. The law: film jumps back to where it was five seconds ago

Jump twice quickly: snip, you are where you were five seconds ago. Only your place jumps; what you hold, stays with you. A thin row of grey pictures shows the way back.
1. **The Pie Hole** (toy, beside the northern seam, bath of developer next to it). A hole 14 deep with a pie in it, walls too steep for anybody. Hop in, eat, snip: you stand on the edge again with cream on your nose. New pie after 3 s.
2. **Clapper Eye** (nice after an hour). A plate outside opens a clapper for four seconds, behind it lies something. Run in, take it, it bites shut: snip, out. Six clappers, each a little further; the last one wants a kitten inside and three lights on the plate: leave your house-sized second monster on it.
3. **Sixteen Wagons** (masters). Ride a wagon, jump off onto a signal post **[new]**, ring its bell, snip: you land where you were, *and there is the next wagon.* Sixteen posts, a lap without once touching the street. On the engine you may pull the whistle: the whole city jumps once.

## 5. Three Hills

Rules of the table: `painted.md`, section 5.

**A. Miss Interval** (boolet, *Moonhaunt*). Has stage fright and lay down under a dust sheet for a moment, sixty years ago. **The friend: +1 Big.** The left cheek, (-360, -20): asleep a white hill of cloth **[new cover]** with chair legs sticking out of it. She only itches **on the side where nobody is looking**: many must spread out all around her; alone you walk away and come back from behind.

| Spot | at | twenty | alone |
|---|---|---|---|
| under the hem | 0, 85 | 6 kittens slip in | 1 kitten |
| shoulder | -65, 0 | 3 houses lean | 1 house |
| lap | 65, 0 | 6 horses trot by, one after the other | 1 horse |
| crown | 0, -40 | 1 hill puts a hat on her | - |

House: runs about with the sheet over her head and sees nothing: call from the eye square until she sits in it. Horse: jumps on the train; so do you. Kitten: one of seven small sheets in Moustache Street; under the others are hydrants. Clap, and she takes a bow. **Hollow:** a theatre under the stage: old costumes (hats, one hero piece), a boolet in the prompter's box, her cub.

**B. Count Matinee** (batterfly, *Nightreaper*). Tragic, grand, faints beautifully. The right cheek, (360, -20): asleep a black circus tent, his folded wings, with a flag on top. Spots: left wing (-70, 0), right wing (70, 0), collar (0, -60), toe (0, 80). They itch **on the beat, 1, 2, 3, 4**, and scratching counts only on it; twenty: 4 houses, 4 houses, 6 kittens, 1 hill; alone: horse, house, kitten, then a rest. House: throws his cape over a whole street; stand still under it, he bumps into you. Horse: gallops along the brows and exits left; be there. Kitten: hangs upside down among the washing. **Hollow:** a wardrobe of capes and echoes: whatever you call comes back as a tune; his cub.

**C. The Understudy** (wyrmlet, *Umbral Wyrm*). Knows everybody's part and never got one. At (-330, 330): asleep the railway tunnel; the train runs through the coil of his body every 5 s. Spots: inside of the coil (0, 40), tail (-80, 10), nostril (70, -40), back (0, -50); inside one can only scratch **between two wagons**. Twenty: 5 kittens, 5 horses, 1 hill, 3 houses; alone: kitten, horse, -, house. House: plays the baker's house in the wrong street. Horse: plays the engine, but he has eyelashes. Kitten: plays a teapot among teapots; he is the one that does not boil. **Hollow:** the dressing room of all parts: wear another family's trick for one minute; his cub.

## 6. What Baron Most did: the shadow as large as the sky

The projector throws the city's film onto the clouds, and its light falls back on the streets. Now there is only a black hat and a black hose up there, half the city is dark, and folk stand about flat as cardboard. The shadow is gigantic. The thing that throws it is tiny. **Kind: light; not too big, but too near the lamp.** (Story things, for each player alone: tin figure, sky picture, cardboard folk.)
1. *Look:* the shadow waves. On the lens, y 80, sticks a tin figure of Baron Most **[new]**, as big as a kitten. No golden rim: it is already the smallest there is.
2. The iris (`blade` x0.3, twelve) is shut and opens only while the reel turns: put a **horse** into its running wheel **[new]** and leave it there.
3. A **kitten** goes in through the film gate. It is hot: after five seconds a hiss blows everybody out who is still there, before they can peel him off.
4. So be **film** (bath beside it): in, both paws around the tin man, snip: you stand outside and he is in your arms, tiny and furious.
5. The sky is white, everybody squints. An outline appears there, a dancing cat. Three scaffolds **[new]** stand in the beam, 10, 40 and 130 studs from the lens (z 520, 491, 404). A **kitten** on the first, a **horse** on the second, a **house** on the third throw *the same shadow*. Three outlines, three scaffolds; a hill makes night and everybody laughs.
6. Fill each outline and move: the cat dances, the cardboard people pop round again, the film runs.

*Afterwards for good:* every lamp in the city is golden, the only colour that belongs to it. From 19 to 23 the clouds show as shadows what players did here today, and anybody may step into the beam. The tin man stands on the clock and salutes once an hour.
Small ones (half a heart): a clock wheel with a tooth as thin as a hair; a train one wagon too short for its duck family; a gramophone so big that the street cannot sleep.

## 7. The footprint: a coin

Only as large as a **coin**, and it is in circulation. It lies nowhere; it goes from hand to hand: frog's hat (-70, 372), cat, baker, night watch, cash desk, telephone, frog: 80 s a round.
Riddle: *in a grey city one coin is warm gold.* Follow it with your eyes (from the roofs one sees the whole round). Once a round, at (-60, 104), it slips through the cat's glove and lies in the gutter for four seconds. Whoever sees it fall from afar is too late; whoever stood on that spot shortly before, and is film, snips back. Step onto it as a **kitten**: it is no coin but a hollow with five toes, and it keeps still for you. The city stops, all gloves go to the hats, a strip of film shows an enormous friendly back walking away, smaller in each picture. It walks north, to where it is soft.

## 8. Champions

| Who, where | Three monsters | Big | The habit |
|---|---|---|---|
| **Constable Jowl**, the `bulldog`, in the Applause Eye (-180, -100) | wyrmlet film, pebblet clay, gravitoad moon | 3 | marches in three: horse, kitten, house, horse, kitten, house. Answer house, horse, kitten |
| **Twelve-String**, the `frog` with the banjo, at Teeth Bridge (-70, 380) | boolet film, bubblin jelly, budling ink | 3 | improvises five bodies, then plays those five again and again in the same order: he is a tune |
| **The Top Hat**, the `cat`, on the hat's edge (60, -365) | eclipsette film, tinselkit plush, nullkit foil | 8 | his shadow on the palace wall is one beat ahead: it already wears the body after this one |

## 9. Weather, hours, the rare thing, ways

- `clear` 55 %, with scratches and hairs in the sky; `thunder` 20 %: rain in straight white lines, umbrellas open to the beat, bolt lights whole streets; `shadow` 15 %: eclipse at 12, stars at noon, eclipsettes awake for longer; `golden` 10 %: one hour in sepia.
- Night at 20: windows, search lights, jazz; the houses of the moustache dance the Charleston. At 4 the `cat` puts the lamps out one by one.
- **Once a week, the Colour Reel** (hour from the week's seed; a hand pastes a rainbow strip over the palace ten minutes before): for twelve minutes everything has colour, far too much of it. What you photograph then stays coloured, and wild ones wear rare coats.
- Ways as in `WAYS.md`. **Way 28, the stranger in your photo** (boolet): on a picture from Moustache Street somebody leans on a lamp who was not there. Set the same bodies in the same places, shutter; developed in the bath one sees how near it was.
- **Way 9, the shadow without an owner** (eclipsette, the legend): at 18 one shadow on the wall of the canal (-120, 300) has nobody. Step to its feet and pop until yours covers it, three times.
- **Way 6, the stowaway** (batterfly): whoever lets a hill lie down in the Baker's flour and combs it as a kitten finds a small grey umbrella in the fur; the umbrella has ears.

## 10. Rows for the program

```spots
gate painted 0 -640; gate jelly -640 0; seesaw painted 28 -600; seesaw jelly -600 28
place countdown_gate 0 -575 45; place picture_palace 0 -440 75; place applause_eye -180 -160 85; place clapper_eye 180 -160 85; place quarter_to_three 0 10 60; place moustache_street 0 112 30
place brow_left -180 -285 30; place brow_right 180 -285 30; place teeth_bridge 0 325 40; place the_baker 345 235 62; place night_watch 190 410 55; place piano_corner 150 30 32
place ear_left -575 0 45; place ear_right 575 0 45; place the_backlot 0 565 60; place pie_hole -130 -575 28
hill interval -360 -20 110; hill matinee 360 -20 110; hill understudy -330 330 105; bed top_margin -530 -530; bed end_credits 530 530
bath film -95 -590 12; bath film -560 70 14; bath film 85 545 12; print coin -60 104 2; champion jowl -180 -100; champion twelve_string -70 380; champion top_hat 60 -365
hole mouse_palace 30 -385; hole clockwork 0 75; hole piano_works 178 45; hole prompters_box -150 -262; door fallen_lamp -150 120 2; door keyhole 190 352 0; door missing_house 230 124 2
task tin_man light 0 530; task thin_tooth gap 45 55; task short_train gap -520 60; task loud_horn noise -230 135; task smoke_race race 575 30; task roof_dance hide 180 -285; task duck_herd herd 0 420
```
Herds: 65 monsters: 16 kittens, 39 horses, 8 houses, 2 old ones.
```herds
boolet 0 7 0-4 0 112 90; boolet 1 7 0-4 190 350 45; boolet 2 2 0-4 -60 -240 50; wyrmlet 1 10 6-10 -530 530 70; wyrmlet 0 3 6-10 -480 120 40; wyrmlet 1 6 6-10 90 410 50; wyrmlet 2 2 6-10 60 420 60
batterfly 1 8 18-21 530 -530 70; batterfly 2 3 18-21 -180 -290 30; batterfly 0 4 18-21 180 -285 30; batterfly 3 1 19-20 530 -530 60
eclipsette 1 8 12-14 160 -440 50; eclipsette 0 2 12-14 0 -245 30; eclipsette 2 1 12-14 -160 -440 50; eclipsette 3 1 12-13 -170 -440 60
```
