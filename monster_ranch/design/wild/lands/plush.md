# Plush Hills (`plush`, middle of the land at -1300, 0)

**Draw it from memory:** somebody plays hide-and-seek. Two ears and a face with its eyes squeezed shut in the west, two feet sticking out in the east, and between them a quilt with a very large rabbit under it, who believes that nobody can see her. **What it asks of the hands: pull, and hold on.** Everything has a cord, a lace, a zip or a loose thread. (Jelly wants the beat, Clay a thought, Foil a steady hand, Fluff quiet.)

## 1. The feeling
Sunday morning in a nursery: warm milk light, a button for a sun, colours washed a hundred times and still loud, and everywhere something hangs down that wants to be pulled. Whoever comes over the seam from Toon stands before two feet as high as towers, one of them in a sock, and the big toe wiggles.
Then one sees the quilt behind them, hill after hill, and at the very end of the land two ears; and from there comes a giggle, badly held back, and runs through the ground under one's own feet.

## 2. The map
Words, units and prop rules as in `jelly.md`, section 2; ids are those of `systems/world_plush`. *new* = to be built. **The giggle:** tickle her feet, or wait at most four minutes, and one wave 6 studs high runs through the quilt from feet to pillow in 6 seconds: surf on it (the server sends only its start; props and bodies ride on it).
```ground
base 24; wave 108 9                                                    # the quilt: squares of 108, sewn valleys between them
ridge -60,0 370,-66 64 50 76; ridge -60,0 370,66 64 50 76              # her legs
ridge -320,0 -60,0 120 78 92                                           # her belly
table -530 0 98 44 40; table 430 0 104 16 40                           # pillow; the hollow in front of the feet
ramp -400,-215,28 -400,-24,54 44 18; ramp -400,215,28 -400,24,54 44 18; table -400 0 26 54 16       # over her collar, right under her chin
table 330 -380 78 24 30; table 190 -380 78 24 36; table -200 -468 64 26 26; table 98 -452 60 24 24; table 170 440 86 22 26; table 420 366 80 22 30
table -250 400 58 2 12; table -480 322 64 26 26; table -350 -440 58 26 26; table -552 -556 60 6 30; table 200 -205 50 26 24
table -470 -285 86 22 26; table 536 -480 84 20 26; table 536 210 78 22 26     # under the three Hills
table -500 176 40 26 16; table -500 176 18 20 8                        # the footprint
ridge -650,-690 -650,690 60 120 50                                     # the wall of the nursery, end of the world: carved hearts, 90 high; who climbs it sees seven lands
ridge -650,-650 650,-650 44 20 50; ridge -650,650 650,650 44 20 50; ridge 650,-650 650,650 44 20 50       # seams: all at y 20
square -478 520 88 26 20; square 538 540 88 24 20                      # beds, after the seams, so that they stay flat
```

| Place | x, z | r | What stands there | Seen from afar, and what one wants |
|---|---|---|---|---|
| **face** | -530, 0 | 104 | `sleeper` looking east, eyes shut (`sleeper_nap`; `sleeper_wake` when she peeps), her ears up the wall | A rabbit 150 high who holds her breath. *If I see nobody, nobody sees me.* Stand before her nose: she peeps with one eye, shuts it at once, giggle |
| **feet** | 430, 0 | 104 | two `foot` at z -62 and 62, one with its `sock` half off | Tickle: section 4. Pull the sock: ten bodies are needed, and inside is somebody else's sock |
| **zipper** | -190, 0 | 92 | on her belly `zip_in`, `zip_out`, `slider` with the mouse who thinks he is pulling | A zip as long as a street. Pull with him: a house opens it one yard, a hill all the way, and out comes light and a smell of dry lint |
| **tower** | 330, -380 | 78 | `pal_pig`, on it `pal_sheep` (`sheep_nap`, `sheep_wake`), on it `pal_chick`, on top `knitting` with two `needle`: 370 high; under the lowest cushion a `yarn` as small as a pea | Seen from Toon: three friends on each other's backs, trying to see where she hides, and on top somebody knits, click, click |
| **mobile** | 200, -205 | 50 | three `mobile` on threads (`string`) at y 90, 150, 210 under four `cloud`, from the lowest hangs a cord | A crane for climbers. Pull the cord: all three turn and carry whoever hangs on |
| **tug** | 98, -452 | 60 | 12 `sheep` with numbers on one end of a rope *new*, as thick as a tree; the other end is free; between them a pond of buttons *new* | Tug-of-war, always on. The sheep weigh 12. Whoever wants to win needs friends, things and good timing; whoever loses goes into the buttons, and that is nice too |
| **cat** | -200, -468 | 62 | `cat` looks out of a tear in the quilt, `paw` out of the next, between them a `yarn` x 12 | A head as large as a barn that follows everything that wiggles. Section 6 |
| **hats** | -350, -440 | 58 | 2 `isle_cap` and 3 `isle_hat` as houses, `flowers` in front, 4 `bunny`, `elephant`, `owl` | The village: smoke through a pompom. Shrink two hats and a mushroom and you are a hill |
| **spools** | -480, 322 | 64 | 6 `spool` as houses, between them red washing lines; `pincushion` the tailor, `mouse` x 3 with swords | Shop for dyes and scarves. He has pins of every size on his back |
| **moth** | -250, 400 | 60 | the hole of section 6; later a star of six seams with a button of 26 | Something is missing in the middle of a meadow. Sheep look into it |
| **washer** | 170, 440 | 88 | `washer` with its `drum`, 170 high, eyes for knobs, foam in front of it; `sock` x 3 on a line | *The bath:* pull the handle, in at the door, seven rounds, out at the back: you are plush for two minutes, and slightly pink |
| **bear** | 420, 366 | 80 | `bear` with two `bear_arm` (`bear_shut` when he holds you), 219 high | He cannot believe that somebody comes. Sit in his arms for five seconds: his heart beats in the rhythm of yours |
| **underbed** | -552, -556 | 60 | under a fold of the quilt it is dark at noon: `shadow` 110 high; somewhere a cord with a `star` on it | Courage. Go in small, find the cord, pull: light, and it is one `bunny` with a big idea, who is more frightened than you |
| **foot** | -500, 176 | 38 | the footprint (section 7) | A round pool of warm air in which lint floats |

Between them 60 `tree` in rows along the seams of the quilt, 30 `flowers`, 8 `lamp` over the roads (light from 19 on), 9 `cloud` low enough to lie on, `whale` sails round the tower, `caterpillar` x 1.5 is the bus around the hem, `duck` waits everywhere with its string on the ground: pull it, and it follows you all day.
```roads
hem 540,0 540,-120 470,-215 330,-262 60,-262 -200,-268 -330,-262 -400,-215 -400,0 -400,215 -330,262 -200,276 60,262 330,268 410,215 488,115 556,50 540,0
east 650,0 540,0
north 0,-650 0,-262
south 0,650 0,262
knees 150,-262 150,0 150,262
hats -200,-268 -255,-370 -290,-420
spools -330,262 -420,300
bear 330,268 352,320
```
**The hem** runs once around her, 2,675 studs, 53 seconds on a horse: feet, mobile, tower, tug, cat, over her collarbone right under her nose, hole, washing machine, bear, feet. Something new every 5 seconds, 12 at the longest. All roads iron the seams of the quilt flat. **The knees** are the short way over her legs: ride fast there and she kicks.
**Grazing grounds:** the hollow above her knees (200, 0), the south slope of her belly (-100, 170), the button wood (-60, 400). **Seams:** south to Clay (felt, then fur on pots), north to Foil (thread turns to tinsel, dusk comes early), east to Toon (stitches become ink dashes). The planks of the seesaws are rulers; whoever lands here lands softly.

## 3. Four floors
| Floor | What is there | What one does | Who is at home, hours |
|---|---|---|---|
| **Kitten** | *The lining:* red light through cloth, stuffing like snowdrifts, seams as streets, and pockets, pockets, pockets: in each something that somebody lost. In through the zip and three holes, out at her chin | pull yourself along the seams, unpick a knot, turn out a pocket, visit the family in the lost sock | **Mochibun**, 20 to 8, warm rows of them in the pockets |
| **Horse** | the quilt, hill and valley; the hem | slide down cloth on your belly, surf on the giggle | **Pengling**, 7 to 17, on their bellies, one behind another, each holding the next one's scarf |
| **House** | hats, spools, arms of the bear, crowns of the pompom trees | pull: washing lines, bell ropes, the zip; be the anchor at the end of a rope | **Drizzlet**, 12 to 22, hang low over the slopes and water flowers, each on a string like a balloon |
| **Hill** | the ridge of her hip; the tower is as tall as you | hide as she does: lie down, and the quilt lies over you; only your feet look out, and small players search for you and walk past them on purpose | **Tinselkit**, 19 to 5, with a railway around its hips and lights in its trees |

## 4. The law: plush climbs
*Wanted from `Stuffs`:* a plush body holds on to every wall and ceiling, 14 studs a second, as long as the finger holds; let go and it drops like a cushion. Whatever shakes, it stays on, and others may hang on to it: a chain of plush kittens is a rope.
1. **Under the big toe** (`feet`, a toy, 25 s): up the sole, 94 studs straight, to the soft spot under the toes, and rub. The toes curl, she squeals, and the foot kicks: 200 studs through the air into a heap of `cloud`. Every size gets another kick; a hill gets a hug by both feet.
2. **Three friends** (`tower`, four minutes): up the belly of the pig (she is glad, it wobbles), round the cushion and out over its edge, up the fleece. The sheep opens her eyes and **shakes herself like a wet dog**: hold on, three seconds, whoever is not plush flies off into the pillows. Up the chick, who tells everybody. On top one sits on a needle that goes up and down and sees Toon, Foil and the Moon.
3. **The mobile** (masters; `mobile`): from star to star, upside down, by threads that turn; each star hangs lower the heavier you are, so you make yourself a house to be let down to the next thread and a kitten to be pulled up by it. On the third ring hangs a little moon with a cord. Pull it: the button sun goes out over the whole land, for one minute there are stars, and everything that lives only at night comes out.

## 5. Three Hills
Rules for all Hills as in `jelly.md`, section 5; and in this land one more: they **shake themselves**, five seconds, three times in every phase. Whoever is plush stays on and holds two others.

| | **Mizzle** (`drizzlet`), *the friend of this land* | **The Dowager** (`mochibun`) | **Uncle Floe** (`pengling`) |
|---|---|---|---|
| Character | cries when she is happy, and she is happy about everything | always cold; has borrowed the blankets of the whole land and forgotten whose they are | has been holding an egg on his feet for ninety years and will not sit down |
| Where | 536, 210, behind the feet: the rainbow one sees from Toon | -470, -285, beside the pillow | 536, -480, the north-east corner |
| Asleep | a heap of grey-blue wool with sheep on it, and over it a rainbow that never goes away (it is her handle) | a hill of large leaves that overlap like a coat; a golden moon lies on her chest as a pond | a white mountain in a robe, asleep on his feet; between his toes a round rock that is warm |
| **Itches** | curl on her forehead: **kitten** combs it. Handle: **horse** runs over the rainbow. Back: **house** wrings her, one step to the left, one to the right. Chin: **hill** holds the drops up | ear: **kitten** blows. Leaves: **horse** tucks in the one that flaps. Moon: **house** polishes it by sliding. Shoulder: **hill** is a hot-water bottle | beard: **kitten** picks out the ice. Belt: **horse** pulls it round. Egg: **house** sits on it for once. Shoulder: **hill** leans on him so that he may sleep |
| As a house | cries, floods the valley: float to her on something you made large | wraps herself in and rolls downhill like a dumpling: open the leaf that sticks out | slides on his belly around the hem, the egg on his back: do not let it fall |
| As a horse | blows along on the wind, a string behind her: catch it, hold on | hops from warm place to warm place: sleeping herds; lie there first | waddles very upright and thinks he is running |
| As a kitten | one more tear in a puddle. Laugh, and she has to laugh too | under the smallest blanket of the land (somebody's sock) | behind the egg, which is larger than he is |
| **The Hollow** | a laundry room of rain: tubs of every kind of rain, one may take a cup home | a chest of blankets from nine lands; under the last one lie three who were thought lost | a warm hall of eggs that other people forgot; one is yours to sit on |

**Mizzle** gives the Big of this land. Her chord: *Mochibun kitten (singing), Drizzlet horse (whistle), Pengling house (bleating)*: four Big.

## 6. What Baron Most did: he pulled a thread
He wanted a ball of wool as large as a hill. So he pulled one red thread out of the quilt and wound and wound; then the cat came, and he ran. The ball lies between her paws, 8 Big in it, and where the thread was missing the quilt has a hole as wide as a village green. Sheep look into it, one falls in now and then. **A hole cannot be made small. It has to be sewn.**

1. **Follow the thread.** From the hole a red line runs over hill and hem and across her chest, 1,100 studs, to `cat`. She holds the ball: what somebody holds cannot be changed. But the end of the thread twitches, and her eyes go with it.
2. **Let her bring it.** Take the end and gallop. She dives under the quilt and comes after it, a bump as large as a hill (`hill`), pushing the ball before her. At three tears on the way she shoots out: be a kitten at that moment, and the `paw` claps shut over nothing. If she gets the end she rolls on her back with it, happy; pull it out and go on from there.
3. **Ask for a needle.** The tailor in `spools` has `big_needle` among his pins, as small as a kitten. Slide it to a **house (3)**: now one can ride it.
4. **Sew.** Around the hole stand six posts with buttons. You ride the needle from rim to rim and the thread draws itself behind you: a star with six points, in `stitch` as long as a horse. Cross the earlier lines above, then below; a wrong crossing undoes itself with a *plip*. No clock.
5. **Pull it tight.** Everybody on the thread, four pulls, each wants more than the last: 1, 3, 8, and the fourth 12 (yourself, your friends as anchors, the sheep of the `tug` if you have made friends with them, or borrowed Big). With each pull the hole closes by a quarter and the ball gets one body smaller, until the cat looks at a ball as large as a kitten. Best day of her life.
6. **A button on it:** any round thing, slid to a house. Whatever you took stays there.

**For good:** the scar is a red star with a button; stand on it and pull the loop, and the hole opens for a second as a slide into the lining. The thread stays stretched from cat to star, a rope to swing along for plush and for kittens. And the cat chases her little ball through the whole land, day and night, bump and paw and head; whoever is in the way is batted, softly, a long way.
Small ones (half a heart each): a bell rope that hangs too high for the folk of the hats (make the bell heavier, it comes down); a scarf in which seven Penglings are knotted together (pull at the right one); a sheep that lost its number (it is as large as a street sign now, somebody lives behind it).

## 7. The footprint: a pool
44 long, at -500, 176, full of warm air and drifting lint. Out of its rim hang three cords: a thin thread, a lace, a rope. Pull one, it sounds and slips back. The thread takes only a kitten; the lace tears nothing but a horse out of balance; the rope does not even notice anybody below a house.
**Set your friends and yourself to all three** (kitten, horse, house: four Big) **and pull together.** *Singing, whistle, bleating*; the pool draws itself shut like a bag, opens again, and the lint lies there as a picture.
Somebody very large hides under a quilt; the feet look out. Somebody small walks past them, again and again, and finds nobody, on purpose. Then it is the other's turn, and the large one makes itself smaller, to hide better. And smaller. The last thing is the quilt, quite flat, and somebody small who still looks. **The game is not over yet.** And now one can play Mizzle's chord.

## 8. Three champions
| Who, where | Three monsters | Habit one can learn |
|---|---|---|
| **Mister Hold**, the bear, 340, 300 (first, 3 lights) | Mochibun plush, Mossbun paint, Drizzlet plush | *holds on to what was nice*: the body with which he hit you comes back as soon as he may, two beats later. Let him have one, then wait for it |
| **Professor Darn**, `owl` out of two socks, -430, -400 (8 lights) | Aurowl plush, Tinselkit plush, Pengling fluff | *socks come in pairs*: of every three bodies the first and the third are the same. The one between is anybody's guess |
| **Sir Thimble**, `mouse` with a pin, -400, 385 (8 lights, late) | Mochibun plush, Scarabit clay, Yetikit fluff | *courage grows*: without a star kitten and horse, with one star horse and house, with two house and hill. He is easiest when you have hardly hurt him, so keep your hill for the end |

## 9. Weather, day and night, a rare thing, ways to a monster
- **Morning:** folk beat the quilt, dust with rainbows in it. **Afternoon:** wash day, everything hangs on lines right across the land, and one runs along them. **Night:** `lamp` by `lamp`, light through the seams from below, Tinselkits ring.
- **Snowfall** (`frost`) is stuffing from a burst seam: knee-deep for a horse, and one leaves tunnels as a kitten. **Sun after rain** (`rainbow`): Mizzle's bow gets a twin. **Northern lights** (`aurora`): somebody has shaken out a silk scarf; hold on to its hem and it lifts you.
- **Once a week, three times that day: the game is over.** The giggle no longer stops, `sleeper_wake`, two eyes as large as gates: she sits up, and for three minutes the quilt is one long slope to Toon's meadow; everybody sledges, on hats, spools, bears. Then she puts her paws over her eyes and counts to twenty, and it is *your* turn: the whole server hides, small under a mushroom or large as a hill among hills. She searches for three minutes, looks behind the wrong tree with great care, and whoever she finds gets a kiss as large as a house. Then she lies down again and nobody can see her.
- Ways as in `WAYS.md`. **Way 12, the level plank** (Mochibun, Drizzlet): a ruler over a `spool` in the hem's south bend; the shy one sits on the far end and has brought a cushion that weighs 1.
- **Way 11, carried off** (Pengling): from 7 to 9 a mother as tall as a house looks under the hats beside Uncle Floe. Be a kitten, sit still. Her nest is on the bear's shoulder.
- **Way 6, the stowaway** (Drizzlet): your giant goes through the `washer` as a hill, seven rounds, only her head looks out; then comb her as a kitten. The curl that runs away from the comb is not hers. A friend as shower on the other side.

## 10. Rows for the program
```spots
gate toon 640 0; gate foil 0 -640; gate clay 0 640
seesaw toon 600 -70; seesaw foil 72 -600; seesaw clay 72 600
bath plush 170 440 47; print pool -500 176 22
hill mizzle 536 210 80; hill dowager -470 -285 88; hill floe 536 -480 86
bed bed1 -478 520; bed bed2 538 540
champion hold 340 300; champion darn -430 -400; champion thimble -400 385
hole toe 372 0; hole zip -190 0; hole lost_sock 60 300; hole chin -425 40
```
Herds: family, size (0 to 3), number, hours, x, z, radius. 66 in all: 16 kittens, 40 horses, 8 houses, 2 old ones.
```herds
mochibun 0 10 20-8 -120 150 60; mochibun 1 10 18-9 -100 -170 70; pengling 1 14 7-17 220 190 90; pengling 0 4 7-17 420 -270 40; pengling 2 2 7-17 440 -180 40; pengling 3 1 9-15 200 0 60
drizzlet 1 10 12-22 -60 400 90; drizzlet 2 4 12-22 -100 -380 70; tinselkit 1 6 19-5 200 0 80; tinselkit 0 2 19-5 330 -290 30; tinselkit 2 2 19-5 -300 -300 50; tinselkit 3 1 21-3 0 0 60
```
