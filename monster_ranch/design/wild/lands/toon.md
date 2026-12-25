# Toon Meadows: the dog who waits

Middle of the Patchwork, world middle (0, 0). Stuff **ink**. Families budling, staticat, inklet, cometkit. The first evening of every player happens here. **What it asks of the hands: change size.** One dog lies in the middle, and there are four ways past him, one for each body.
Local studs = world studs: x east, z south (north is -z), water at y 0; bodies 2, 8, 26, 96 high. Prop names are recipes `toon/<name>` of `systems/{world_toon,ranch,seesaw,decor}`; `x2` = scale; their sizes are measured, all other numbers are starting values. **[new]** = to be built.

## 1. The feeling

Ten in the morning: butter-yellow sun, short violet shadows with an ink edge, cloud shadows wandering over grass as bright as an apple, sheep that chew on the beat, and under everything, slow as the sea, somebody snoring.
You come over the north seam between two small hills with houses on them, and there it lies: **a sausage dog as long as a village, curled around a lake that has the shape of a paw.** He opens one eye, looks at your shoulder, and closes it again.

He is why one remembers this land. The biggest monster of all was his friend; this is its footprint, and he has been lying around it ever since so that nobody treads on it, waiting. (Nobody says so. It is understood on the last evening of the story, when the smallest thing in the world climbs from your shoulder onto his nose.)

| Look | On the horizon | Look | On the horizon |
|---|---|---|---|
| N, Fluff Peaks | white fur mountains, taller than all else | NE, Moon | a grey curve, above it the night begins |
| E, Painted Forest | the Brush in its glass, 430 high | SE, Film City | searchlights; nothing there has a colour |
| S, Jelly Lagoon | the medusa's bell, lit from inside | SW, Clay Canyon | red pillars, a thumbprint in each |
| W, Plush Hills | patchwork hills, a button for a sun | NW, Foil Fair | a ferris wheel that throws light spots into our grass |

In the land itself, from everywhere: the **beanstalk** (west, 330 high, into a cloud), the **dog**, **Bolster** (east, a mountain with ears), and the **mill** (north): huge and turning in the first seconds of the game, then as small as a flower until you put it right.

## 2. The map

A child draws: **a dog around a paw. Bean left, mountain with ears right, mill on top, bridge at the bottom, and a ring of little hills with houses around it all.**
Words of the ground as in `jelly.md`, section 2. `w` of a ridge is half its width, as `r` is of a table.

```ground
base 9
mound 230 -150 120 5; mound -400 160 90 8; mound -200 -430 90 6; mound -380 -85 75 14
table 115 -350 34 36 42                      # Mill Hill
table -330 -300 72 12 20                     # Washing Street
table 365 -75 85 8 16; table 330 -330 86 8 14; table -345 330 86 7 14       # under the three Hills
table 335 330 70 3 26                        # Tall Grass lies in a hollow
table -125 395 45 9 14                       # Goose Bank
table 370 145 50 8 14; ridge 325,118 415,118 5 14 9; ridge 325,148 415,148 5 14 9; ridge 325,178 415,178 5 14 9    # Crackle Field: three waves
table 180 398 17 3 7; table 158 380 7 5 4    # the first two of the Four Dents; the two small ones are props
table 0 20 200 2.2 40                        # the shore, and where the dog lies
ridge -34,-8 34,-8 38 -20 20; table 0 -10 48 -22 14                         # Paw Lake: the heel
table -88 72 17 -7 11; table -32 104 17 -7 11; table 32 104 17 -7 11; table 88 72 17 -7 11      # four toes, they point south
table -407 -552 52 20 20; table -262 -552 52 20 20; table -117 -552 52 20 20; table 117 -552 52 20 20; table 262 -552 52 20 20; table 407 -552 52 20 20    # homes s1 to s6
table 552 -407 52 20 20; table 552 -262 52 20 20; table 552 -117 52 20 20; table 552 117 52 20 20; table 552 262 52 20 20; table 552 407 52 20 20    # s7 to s12
table -407 552 52 20 20; table -262 552 52 20 20; table -117 552 52 20 20; table 117 552 52 20 20; table 262 552 52 20 20; table 407 552 52 20 20    # s13 to s18
table -552 -407 52 20 20; table -552 -262 52 20 20; table -552 -117 52 20 20; table -552 117 52 20 20; table -552 262 52 20 20; table -552 407 52 20 20    # s19 to s24
ridge -650,-650 650,-650 20 20 16; ridge -650,-650 -650,650 20 20 16; ridge 650,-650 650,650 20 20 16; ridge -650,650 650,650 20 20 16       # the four seams, y 20 like every seam of the world
ridge -32,-612 -36,-450 -60,-350 -190,-245 -285,-110 -318,30 -288,170 -238,300 -180,342 -130,340 -60,325 15,305 5 -5 8     # the brook, around the dog
ridge 32,112 26,165 5,205 10,250 15,305 -10,352 -36,430 -32,612 5 -5 8      # out of the lake, under the bridge, south
```

**The dog lies on top of it:** the finished `Dog.luau` drawn along another line and lower: middle (0, 20), `RADIUS` 225, from 145 to 395 degrees (0 = east, turning over south: neck in the south-west, then west, north, east, rump in the south-east), width x0.5, height x0.55 (back at y 54 to 60, shoulder and hip 72), the rolls a quarter as strong, so that one can ride on him. `dog_head` x0.6 at (-165, 235) looks **east**, nose at (-36, 225), tongue in the brook at (8, 225); `dog_ear`, `dog_lid` x0.6; `dog_tag` x0.6 at (-205, 165); `dog_paw` x0.6 at (-120, 285) and (-75, 280). `dog_tail` x0.45 lies from the rump (184, 149) to (205, 290): it is the ramp. About 1,350 studs from nose to tail. `Land:Height` = `max(ground, Dog.top(x, z))` from the same formula, so nobody sinks into him. His flanks are too steep for a horse, except the tail and a trodden path at the neck (-190, 150).
**Four ways past the dog:** a kitten goes *under* him (burrow; one hears his heart), a horse *over* him (up the tail, down the tongue), a house *leans* on him (he rolls a little, grunts, and for ten seconds a gap of 30 opens behind his back), a hill *steps* across.
**The brook** comes out of a black hole that somebody has painted on the ground before the north seam (`decor_hole` x4) and ends in another one before the south seam, so no neighbour needs a river. It runs around the dog like a moat, 16 to 20 wide.

| Place | x, z | r | What stands there | Seen from afar, and what one wants |
|---|---|---|---|---|
| **paw lake** | 0, 20 | 130 | heel 170 across, 22 deep; four toes 43 across, 9 deep; 9 `lily` x3, 5 `duck` (one x2.6), 3 `fish` x4, 16 `daisies`, 5 wet stones **[new]** between the toes: notes | A hill wades, only its belly gets wet; a house swims, nose up, and ducks climb on it. Heart 8: the footprint (section 6) |
| **dog** | 0, 20 | 290 | 7 `grove` x0.5 on the meadows of his back; on his spine 6 `rails` x0.55 with `engine`, 4 `wagon` x0.7, `sheep`: the **Sheep Express**, neck to rump and back, 980 studs, 24 s; stops with `bunting`, `lantern` | Race the Express. Run off his back as ink: two seconds over the lake before you look down. **Every heart of the land lets one of ten meadows on him bloom** |
| **bridge** | -10, 352 | 24 | `bridge` **[new]** 44 long, 20 wide, 5 free below | A kitten rides under it; whoever stands on it as a house makes it bounce |
| **goose bank** | -125, 395 | 45 | 5 `goose`, 4 `decor_bouncer` x0.25, x1, x3, x8 in a row, 3 `flowers`, 1 boulder **[new]** | The first things to slide on. A goose stacks whatever you leave lying there |
| **four dents** | 170, 390 | 38 | four prints in a row, 34, 14, 5 and 1 across, daisies in them; Mama's four pops made them | Put the body into the print that fits: it hums; all four with friends: a chord |
| **tall grass** | 335, 330 | 80 | blades **[new]** 10 to 14 high, only drawn near a kitten; for everybody 14 `sunflower`, 6 `bale`, 3 `molehill` + `mole`, `scarecrow` x1.5 | The jungle: three holes; budlings play hide and seek. Bales roll for a horse and are walls for a kitten |
| **crackle field** | 370, 145 | 58 | 8 `bale`, south of it a vegetable garden: eight rows (`row_carrots`, `row_cabbage`), one in each row sleeps, lanes for a kitten; 4 `sock_pole` whose socks stand up | Staticats run the waves. Ride along for 20 s and your bolt reaches twice as far. In thunder the old one comes |
| **bolster** | 365, -75 | 85 | Hill 1 (section 4), a door in his toe at (287, -42) | The gong; the friend |
| **posy** | 330, -330 | 85 | Hill 2; 9 `lolly`, 12 `flowers`, 4 `fence_peep` around a garden that is her tail | Flowers of the season to pocket |
| **mill hill** | 115, -350 | 65 | `mill` + `mill_sails`, x0.02 (a kitten) or x0.8 (a hill), hub 76 over the hill top; 6 `bale`, `decor_sign` x3 | Later: hang on to a sail and be thrown onto the dog or your own roof |
| **washing street** | -330, -300 | 80 | `street` x0.5, 9 `cottage` (26 high, a house: slide them, pocket them), `plaza` x0.45, `pond`, 6 `lantern`, 5 `sheep`, 2 `snail`, `decor_fountain` x2; across it on two posts **[new]** of 80 studs `laundry` with `pants` x1.35 | Shops of the folk. Whoever shrinks two cottages is a hill. Inklets on the roofs at night |
| **beanstalk** | -380, -85 | 45 | `roots`, `grandpa`, 3 `stalk`, `knot_nap`/`knot` at y 100 and 200, 14 `leaf` as stairs, on top 3 `puffy` x2 and `isle_lamp` x2 at y 330 | Ink runs from leaf to leaf over the edge: a climb of 60 to 90 s. Eight lands from up there; cometkits sleep in the lamps by day |
| **blot** | -345, 330 | 85 | Hill 3 | He draws somebody else where he is |
| **inkwell** | -225, 395 | 26 | the bath: black, shining, 5 deep, in a ring of `steps` x0.4 | Who climbs out leaves prints for two minutes that walk on alone |
| **four corners** | ±552, ±552 | 45 | NW **Balloon Post**: 5 `balloon` x0.8 on a `monument`. NE **Gong Stone**: `decor_gong` x5, `decor_gong_sun`. SE **Crow Screen**: `scarecrow` x4, bed sheet **[new]**, 3 `bird`, five low bales as benches, a bowl of berries and who came early. SW **Hat Cannon**: `decor_cannon`, `decor_cannon_barrel` x4, sunflowers behind it, daisies where a house and a horse come down, three sheep who watch. Geese and sheep queue at the balloons, seven small bouncers stand round the gong | NW: a ride where the wind blows, once the mill turns. NE: trembles 60 s before a Hill wakes and *leans towards it*. SE: a silent film at dusk of what players did here today. SW: shoots kittens 320 studs, onto Blot or into the canyon |

Golden rim (can be slid): `cottage`, `decor_bouncer`, `sunflower`, `bale`, `lolly`, `lantern`, boulder, bridge. Spread over the grass: 26 `flowers`, 40 `daisies`, `daisies_pink`, `daisies_blue`, 10 `lolly` x1 to x3, 12 `molehill`, one `mown` face at (-200, -430) for whoever flies in.

```roads
north 0,-650 0,-480 15,-400 15,-300
east 300,30 400,34 480,0 650,0
south 15,351 8,400 2,440 0,480 0,650
west -650,0 -480,0 -440,36 -438,-75 -425,-170 -380,-235 -330,-300 -250,-350 -120,-375 15,-400
round 15,-300 170,-255 285,-165 275,-40 300,30 302,110 265,235 225,325 170,345 90,345 8,352 -40,365 -125,390
back -125,390 -180,440 -265,445 -440,440 -445,330 -445,130 -440,36
inner 90,345 70,250 80,150
shore 80,150 135,95 130,-20 70,-105 -70,-105 -135,-20 -140,60 -120,120 -50,165
```

Strokes 14 wide in cream; where one crosses the brook it is a bridge of three planks (`plank` x3): (-52, -388) and the Belly Bridge.
**Ride check** (horse, 60/s; north gate, round the dog, bridge, home through the west): 0 s dog's eye; 5 s mill; 9 s Posy sneezes petals; 12 s Bolster's breath bends the grass; 17 s staticats race you; 21 s Tall Grass; 24 s Dents; 26 s bridge; 30 s Inkwell; then **quiet for 9 s** behind Blot; 41 s beanstalk; 45 s street. The whole land is 22 s across, so distance alone gives no rest: rest is where nothing calls. Three places stay without prompt, herd or folk: `back` from (-445, 330) to (-440, 60), the grass around (-200, -430), the inner east shore (130, 0).

**The rim: 24 homes.** Each is a small sleeping hill, flat for 100 studs at y 20, gate to the dog, terrace to the seam: everybody lives with a view into another land. *The list in `content/Lands.luau` must move a little.* Today the corner pairs s1/s19, s6/s7, s12/s18, s13/s24 lie on each other, and s3 and s15 touch the brook. **`OFF` 552 instead of 540, along = -407, -262, -117, 117, 262, 407** (the tables above). Then every home has 145 x 145 (100 ranch, 45 green lane to the neighbour), nothing overlaps, each seam gap is 89 wide (road at 0, brook at -32, seesaw at 28), and the corners stay free for the four toys.
**Newcomers get** s20, s1, s19, s2, s21, s3, then s22, s4 and on: nearest to Washing Street first.
**An empty site is a present, not a gap.** The hill breathes, and yawns once a day. On top, in turn from s1 to s24, so that every side has each once:

| s1 7 13 19 | s2 8 14 20 | s3 9 15 21 | s4 10 16 22 | s5 11 17 23 | s6 12 18 24 |
|---|---|---|---|---|---|
| `pond` x1.6, `frog_king`, 5 `lily`: hop them, he burps the tune | `carpet_heart` (`_paw`, `_rainbow`, `_daisy`) x0.85: roll, it stands up behind you | 2 `decor_swing` x2.5, `bunting`: on top one sees over the seam | `treehouse` x2.5: a hole for kittens, somebody left tea | `decor_bowl` x3, `quilt`, `gnome`: a picnic; he moves when nobody looks | `decor_piano` x4: seven keys, seven monsters |

Whoever moves in keeps the present: it slides to the edge of the ranch.

## 3. Four floors

| Floor | What is there | What one does | At home, hours |
|---|---|---|---|
| **Kitten** | Tall Grass, under the dog, drains of the street, twelve mouse holes. Crumbs are carts, a mole's lamp is a sun | sneak, listen, squeeze, tickle | **budling**, 5 to 20: sits in flower cups and pops out behind you |
| **Horse** | the road round the dog, his back, the waves | race, lead herds, run over an edge and do not look down | **staticat**, 7 to 19, always in thunder: a line, the last one always late |
| **House** | nine roofs at eye level, posts, the brook, the dog's flank | push, lean, lie across, pour | **inklet**, 18 to 6: hang on the roofs like wet socks and drip pictures on the street |
| **Hill** | the lake, eight lands over the dog's back, the mill's sails | wade, turn the mill by hand, stand beside Bolster and find him bigger | **cometkit**, 21 to 4: an old one north of the street watches falling stars, small ones run along the dog's spine |

## 4. Three Hills

Asleep 150 high. Itchy places: studs from the middle. An itch **stays until it is scratched**; whoever is late only makes him wriggle. With few players one place itches at a time, with twenty all four. "Alone" never needs more than 3 Big together: a newcomer with Big Mama and one friend can do it. Body **[new]**: the family's own hill body, curled, under a blanket of grass (as in `sleeper`) with `grove` x0.8.

**1. Bolster** (staticat, *Voltpanther*). As tall as thunder and afraid of it. **Big Mama's little brother, the friend: +1 Big.** Head on his paws towards the lake: a dark hill with two ears, a path up his back, sparks between the trees; each breath bends the grass as far as the road.

| Spot | at | twenty | alone |
|---|---|---|---|
| ear | -55, 45 | 5 kittens crawl in and whisper | 1 kitten |
| back | 10, -5 | 8 horses gallop along his spine | 1 horse, three times |
| flank | 60, 50 | 3 houses lean and rub | 1 house |
| nose | -85, 20 | 1 hill blows on it | - |

*House:* storms, but only to hide: runs to the largest thing near. Stand there as a house, he bumps into you and sits down. *Horse:* gallops the road round the dog; cut across the dog. He slows whenever it thunders. *Kitten:* in Crackle Field among real kittens; he is the one whose fur does *not* stand up, because he holds his breath. When he sees Mama with you, he stops, and they put their noses together. **Hollow:** a cave of lost socks that crackle (`sock` x3, `isle_lamp`), and a wall that a bolt lights up: Mama and him as kittens beside a paw as large as the sky. His cub, 2 shy staticats, a lost egg.
**The gong of the first evening is his. With six hearts (your first land; one more for each land after it) you call him yourself** with his chord, three notes on the wet stones of the lake; he has less Big then, and stays your friend.

**2. Posy** (budling, *Bloomhare*). Gardens in her sleep: a round hill in rows of flowers, ears like poplars, the rows shift a little every night. Spots: left sole (-40, 70) and right sole (30, 75) itch **at the same time**: twenty: 4 kittens each; alone: you and your second monster, a kitten each. Tail (70, -30): 6 horses roll in it / 1 horse. Ears (0, 0): 2 houses hold them / 1 house, one after the other. *House:* hops; where she lands a bed of flowers shoots up and throws you; her shadow tells where. *Horse:* zigzags to every flower she planted: wait at the last one. *Kitten:* sits in one of twenty tulips, the one that says *atchoo*. **Hollow:** a greenhouse under `roots`, seeds grow while you watch; her cub; a flower that opens in the colour of whoever holds it.

**3. Blot** (inklet, *Inkraken*). So shy that he draws somebody else where he is: a smooth black hill, eight arms as ridges, before him a drawing in ink on the grass. Spots: four arm tips, (-70, -40), (70, -40), (-60, 60), (55, 65). **Each arm draws the silhouette it wants**, kitten, horse or house, and the drawing blinks: twenty: four at a time; alone: one by one. *House:* squirts a cloud, everybody is a shadow in it; he is the one with eyes. *Horse:* eight horses run away, seven are drawings and flat from the side. *Kitten:* hides in his own Inkwell: bubbles. **Hollow:** a cave of living drawings; what you draw with your tail follows you for a day; his cub.

## 5. What Baron Most did: the biggest underpants of the world

He sucked the mill small, the bag was full, and his vacuum coughed: all of the mill's Big went into the washing. **Now underpants with hearts hang over the whole street like a roof;** below them it is evening at noon and sunflowers hang their heads. On Mill Hill squeaks a mill as small as a flower. About 15 minutes, can be left and taken up again; opens at 2 hearts.
1. **Horse, look.** Pour what you have into the tiny mill: with 3 it is a house. It turns, a breath of wind lifts one leg of the pants, gold shines out. Then your lights fly home and the leg falls. Now you know where, and how much is missing.
2. **Kitten, two pegs.** The pants hold on four. On the rope of the first sleeps the mole: down the drain at (-300, -262), tickle him. The second is the hat of a snail: hum, she looks up.
3. **Horse, the rope.** The third wants a pull: take the end at (-262, -340) and gallop 90 studs east.
4. **House, the wind.** The fourth is stuck. Stand in the middle of the street and let your budling blow (updraft of a house: 120 around); a comet warms the air just as well, a bubble carries. The pants fill, *creak*, and stand in the sky like a balloon; day comes back to the street.
5. **Hill, the run.** Touch them, slide down: 8 lights fly into you, you are a hill. 450 studs to the mill, 11 seconds, 90 are allowed. Pour. Pop, pop, pop: 96 studs of mill, the sails turn, **and wind goes through the grass of the whole land.**
6. Out of the pants, now a hat on a sheep, climbs a Muchling with a sack: one fight, and a stolen monster is free (way `freed`).

*Afterwards for good:* the mill strikes the hours, all balloons fly, sunflowers look up, a sail throws you 300 studs, one pair of pants as a hat is yours.
Friends take a peg each. Mill and pants have a size **for each player** (as far as they are in the story), or the second child of the evening finds everything done.
Small ones, half a heart each: a goose cannot sleep because Bolster snores (noise: a house before his nose); a `bale` corks a molehill (plug: pull it small); the third stone of the shore is a crumb (gap: pour); a snail wants to be weighed against a sheep (balance); a sunflower in the shade of the pants (light: any lamp, any bolt).

## 6. The first footprint: the lake

At 8 hearts the ducks leave the water and it becomes as smooth as glass. Ride into the heel, as large as you can. Yours is the only reflection with two in it: you, small, and behind you, upside down, up to the clouds, **somebody**. Look up: nobody. In the water it bends down and looks at your shoulder, where a small gold light is sitting that you have never noticed.
Then the heel empties into the toes, west to east, each with a note; the last three are Bolster's chord. On the ground lies one hair, gold, as long as a tree: yours (at home a lamp that never goes out). The water runs **south**, the fish in it lit, past the nose of the dog and through the gate, and he lifts his head and looks after them. The toes point there too: behind the south seam a pond answers with the same notes. After a minute the lake is a lake again; for you its toes glow at night.

## 7. Three champions

All fight with 3 Big: three bodies. Kitten beats house, house beats horse, horse beats kitten.

| Who, where | Three monsters (ink) | The habit one can learn |
|---|---|---|
| **Madame Honk**, goose with a peg on her hat, Washing Street (-300, -330); 2 hearts (NUMBERS 1: the three come out at 2, 4 and 6) | budling, staticat, budling | she *ducks*: every second beat she is a kitten, whatever comes between. Her neck goes down half a beat before: have the horse ready |
| **Conductor Baa**, sheep, platform on the dog's rump (190, 125) | staticat, inklet, staticat | drives by timetable: horse, house, kitten, and again; a whistle before every kitten. So house, kitten, horse |
| **Grandpa Bean**, foot of the beanstalk (-350, -60) | cometkit, inklet, budling | musical chairs: he takes the body that *neither of you* wore on the last beat. Answer rightly and he follows you in circles |

Prizes: her peg (hangs anything anywhere at home), a ticket (the Express stops on your ranch when you wave), a bean (a leaf stair for home).

## 8. The first evening

**P** = what is on the screen and pulls, without word or arrow. Only this player sees her Mama, the Baron, the bridge budling, the lamb. The light of the first three minutes is morning, whatever hour the server has.

| Min | At | What happens | **P** |
|---|---|---|---|
| 0:00 | 0, -620 | You sit on Big Mama's head, 96 high. She trots to the lake by herself (22 studs a second); a finger of light slides over the left half of the screen, and with a thumb down she gallops, 44, wherever it points. **The four silhouettes are there from the first second, all lit, and they work:** tap, and she pops into that body under you | the whole land below: turning mill, dog around a paw, beanstalk, a mountain with ears |
| 0:08 | 0, -290 | past the mill, its wind in her fur; one step **across the dog**, his eye opens under you; geese and bales fly aside | the lake glitters |
| 0:14 | 0, -10 | through the lake: a splash as high as houses, a duck on her nose, out between nose and tail. Nobody has to be on time: the Baron begins when she is near, and comes to her after 40 s if she plays elsewhere | open grass, on it a small man on a large vacuum |
| 0:24 | 170, 390 | **Baron Most** (at most 9 seconds). *Shloop*: far behind you the mill, small. Then the nozzle turns to you: her fur is pulled forward. **Pull the thumb away and she digs in her paws: each body holds a second longer.** House, horse, kitten: with each pop a silhouette goes out and lights whirl past | the lights whirl close by, one can tap them |
| 0:33 | same | **The light you tap jumps into your hand and is yours** (nobody taps: one lands on her shoulder after 3 s). She sneezes in your arms. He flies off over the bridge, his bag drips gold | the drops lead to the bridge |
| 0:40 | same | one silhouette glows. Tap: a horse, you sit on her | two rows of drops: short over a bale (she jumps by herself; tap while she rises and she goes through the ring above it), long through a puddle |
| 1:00 | -10, 352 | **On the bridge a budling that has swallowed three drops: a house, unhappy, stuck between the rails; it has bumped its head, one star circles already.** *Hic.* Four beats, all by the rules: **house** (only the kitten is lit: run under, tickle; it pops to a horse, two lights fly to you, a house glows on your ladder for the first time); **kitten** (horse catches it; the new house is the joke, it tickles you); **horse** (now the house is right; pop); **kitten** (horse). It falls over laughing, the bridge bounces. Each beat waits for the tap | two silhouettes are lit from the second beat on, and one of them is wrong and funny |
| 1:25 | same | it lies in your hands, belly up: rub. It hiccups and **one light hops back into it by itself**, the other two stay: **first friend, 3 Big**. (Keep or give is asked for the first time at the second friend, when you have learned to slide) | the lamb calls from across the brook |
| 1:50 | -125, 395 | Goose Bank: four mushrooms in four sizes with golden rims. Slide: they grow, shrink, throw you. A playground with a want: from the third jump you see the lamb on the other side | each one sounds; the *baa* comes closer with every jump |
| 4:00 | -130, 340 | **House as a bridge.** Five sheep and a lamb at the brook. One tries: runs on over the edge as ink does, hangs, *looks down*, splash. They look at you, then at your third silhouette. Lie down across as a house: they walk over you, every step a note | the lamb runs on, stops, looks back |
| 5:20 | -36, 225 | the dog's nose, as large as a house. He breathes in, your hat goes with it; he sniffs at your **shoulder**, for long; the eye opens; one lick puts you on the inner shore | the lamb's tail vanishes in a lit hole at his belly |
| 6:00 | -172, 60 | **First mouse hole.** Tap: kitten. Under the dog: the wall is fur, warm, and beats. Stand on a paw, he twitches, a root swings aside; bring the mole under the beanstalk his lamp; steps, a doormat above | light through a letter slot, voices |
| 8:20 | -310, -225 | out from under a doormat, between houses like mountains; grow. Over everything the underpants. The lamb jumps into an empty `cottage` and looks out of its window | the cottage has a golden rim and hops |
| 9:00 | -330, -300 | **Pocket the first house:** slide it down, 26 to 2, the lamb still waves from it; tap. A new one grows behind you | 225 studs west a red-and-white quilt on a pole; Mama pricks her ears at it |
| 10:00 | s20 | **Home:** a bare small hill, warm underfoot, `gate`, her `quilt`. Set the house down, slide it big with the lights of the home; the door opens, the lamb moves in. Over the terrace: Plush Hills | beside it a little mill without wind |
| 12:00 | s20 | **Show work:** ride the budling there; it blows once, together with you, nods, goes on without you. First bag of flour | from up here: dust (staticats), a head in the beanstalk that calls, a hat that runs away |
| 13:00 | free | staticats at (-385, 110), first free fight; the beanstalk; the hat thief (hole 5); Honk scolds the pants. A second house | always something within 250 studs; at 18:00 birds rise over Bolster |
| 19:30 | all | **The gong.** The ground hops, the horizon in the east has ears and yawns; the dog opens *both* eyes and looks there | a pillar of light; everybody runs the same way, 16 to 22 s on a horse |
| 20:30 | 365, -75 | **Bolster.** Itches, laughing, everybody holds, ribbons; house, horse, a kitten in the grass. Nose to nose with Mama | what itches wriggles, and is dented in the shape of the body it wants |
| 26:00 | under him | **Hollow:** socks, the picture of two kittens, his **cub** for everybody who helped: team of three. An egg hops after you and wants somebody as large as a house on it | the ceiling yawns; everybody gives the Big back; he grows |
| 32:00 | -330, -300 | home through the street. You have just stood among giants, and **two cottages blink: 3 + 3 + your 3: a hill, for ninety seconds.** Over the dog, through the lake: your print beside the large one, a crumb | from up there: the mill, small, squeaking, the only thing that is wrong; smoke over your house |
| 36:00 | s20 | flour in the store; a **visitor** at the gate, one of the five sheep, with a gift (`bunting`). The egg into the quilt, a house on it. Second workplace | the lamb yawns, then all in turn |
| 40:00 | s20 | evening: who is big tonight? The lights of the home, put them where you like; lanterns; the three hum | the ground breathes in the same measure |
| 43:00 | s20 | all sleep. The hum goes on, lower, from *below*. **Beside the gate, at the foot of the hill, an eye opens** as large as the door, looks at you, at the house, at your shoulder. Content. It closes. The hill moves one step to the west, tea slops over | a dream over Mama's head; the mill; Plush Hills, now one step nearer |

**If the clock of the server does not fit:** whoever is between minute 12 and 32 counts for Toon: the next gong within eight minutes is Bolster's; if none is due he turns over for her alone (called version, less Big, 4 minutes). If somebody has just woken him it is Posy: same length, same reward, only the nose-to-nose waits.
**Whoever strays:** nothing is locked. Who crosses the brook another way finds the lamb there; who never enters the hole finds it behind the cottage; from minute 9 on Mama's ears point home when one stands still for ten seconds.

## 9. Weather, day and night, the rare thing

- `clear` 62 %. `rainbow` 14 %: ink rain, big drops with a rim, all prints fill; the bow stands with one foot in the Inkwell. `golden` 14 %, 17 to 19: the dog's shadow reaches the street. `thunder` 10 %: over Crackle Field; Bolster pulls the grass over his ears; lightning strikes the tallest: be a kitten.
- Hours: 5 budlings open (and the mill strikes, once it stands); 12 all sheep lie down for eight beats; 18 lanterns, inklets, the Crow Screen; 21 cometkits run over the dog; 0 he dreams, his paws run, the Express gets faster.
- **Once a week the dog gets up** (hour from the week's seed; his tail beats three times an hour before). For twelve minutes the middle of the land has a roof of dog, 40 above the grass. Where he lay it is warm and flat and full of what was lost in a week: hats, an egg, a bone as long as a street (four houses carry it: he is so glad), once in a while somebody who has slept there since spring. Then he turns around three times, everybody is swept along, and lies down as before.
- **Ways here** (`content/Ways`): `giveBack`, `cub`, `visitor`, `lostEgg`; `carriedOff` (a cometkit, 22 to 24, up the beanstalk); `breathingHouse` (one of nine cottages, every day another); `hatThief` (hole 5); `cork` (the bale at (300, 372)); `race` (the last staticat of the line); `footprint` (a hill's print after ink rain).

## 10. Rows for the program

`gate` = where a road leaves the land, as in `jelly.md`. `home` = the 24 sites as they should be. `task name kind x z`.
```spots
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
```
Hills: 1 bolster = staticat, 2 posy = budling, 3 blot = inklet. Burrow of `under_the_dog` (360 studs, 18 s without stops), at y -14: -172,60 -225,20 -290,-60 -345,-130 -310,-225.

Herds: family, size (0 to 3), number, hours, x, z, radius; outside its hours a herd sleeps there, half as many drawn. 69 in all: 16 kittens, 43 horses, 8 houses, 2 old ones. The old staticat (row with 1 at crackle field, size 3) only in `thunder`.
```herds
budling 0 7 5-20 335 330 70; budling 1 3 5-20 335 330 70; budling 0 3 5-20 -125 395 40; budling 1 3 5-20 -125 395 40; budling 1 4 5-20 220 -405 25; budling 2 2 5-20 220 -405 25
staticat 1 10 7-19 370 145 55; staticat 2 1 7-19 370 145 55; staticat 3 1 0-24 370 145 55; staticat 1 4 7-19 -385 110 35; staticat 0 4 7-19 235 -210 30; staticat 1 3 7-19 235 -210 30
inklet 2 3 18-6 -330 -300 70; inklet 1 4 18-6 -330 -300 70; inklet 0 2 18-6 -225 395 45; inklet 1 4 18-6 -225 395 45; inklet 2 1 18-6 -225 395 45
cometkit 1 4 21-4 0 -205 30; cometkit 3 1 21-4 -170 -430 35; yetikit 1 4 0-24 0 -440 25; mossbun 2 1 0-24 440 0 25
budling 3 1 0-0 430 430 8
```
The last row is the hill that is none (`Perches.mound`): it always sleeps, grass on its back. The two before it are guests from the neighbours, in their own stuff; every day another family at another gate.

**To be built, in the order of the first evening:** 1 the dog along his new line, with `Dog.top` · 2 Baron Most, vacuum, drops · 3 bridge, wet stones, boulder · 4 burrow kit (fur wall, root, mole's room, letter slot, doormat) · 5 grass blades for kittens · 6 posts, pegs, rope · 7 Bolster at 150 studs under a grass blanket, and his Hollow · 8 the eye at the foot of a home hill · 9 bed sheet. Later: Posy, Blot, the dog standing up.
