# Jelly Lagoon (`jelly`, middle of the land at 0, 1300)

**Draw it from memory:** a ring with a face in it. A round lagoon, a jellyfish looking up out of it, a road around it, and four heads like the numbers of a clock. **What it asks of the hands: the beat.** Whoever taps in time flies; whoever does not still bounces, only lower. (Clay asks you to think, Plush to be gentle, Foil to steer.)

## 1. The feeling
Late light through a glass of lemonade: violet sky, pink horizon, everything see-through shines from inside, and under every step there is a soft *boing* one note above the last. Whoever comes over the seam from Toon
sees the road drop towards a pink face as large as a village; she sees you too, blows a bubble of gum, and it bursts exactly when you reach the shore.

## 2. The map
Local studs: x east, z south (north is -z), water at y 0. Prop ids are those of `systems/world_jelly` without `jelly/`; "x 2" is a scale; everything stands with its lowest point on the ground unless a y is given; *new* = to be built.
The ground is a list of words, applied from top to bottom, all edges smooth: `base h` | `mound x z r h` adds a hill | `table x z r h e` makes h inside r, blended over e | `square x z half h e` | `ring x z r w h e` a band along a circle |
`ridge x,z x,z .. w h e` a band along a line | `ramp x,z,y x,z,y w e` a band that climbs from the first y to the second | `spiral r0 step a1 w h e` a band along r = r0 - step x degrees, 0 to a1, counted from east over north |
`slope hx hz` tilts by so much at each edge | `wave s h` quilt squares of s studs, h high.

```ground
base 16
mound -480 470 170 10; mound 480 -430 200 14; mound -470 60 130 8
table 0 0 280 -14 44                         # the lagoon: a hill wades, a house stands to its belly, a horse swims
ring 0 0 330 34 10 14                        # the ring road, a beach of sugar
table 0 0 116 2 24                           # her island: the rim of the bell lies on it
table -340 -340 66 16 26; table 340 -340 66 16 26; table 345 335 66 16 26; table -345 335 66 16 26      # the four heads
ridge -650,690 650,690 150 -30 50            # the open sea, the end of the world: a wall of clear jelly at z 640 throws you softly back
table 0 505 118 -26 40                       # Whale Bay
ridge 0,270 0,400 60 -14 16                  # the strait between lagoon and bay, under the bridge
table -205 -530 90 14 30; table 440 520 80 14 30; table 215 62 62 -4 12       # under the three Hills
table -500 175 60 12 24; table -500 175 24 3 14                               # the footprint
table 195 -545 46 16 20; table 195 -545 14 11 8                               # the bath
square -520 -210 88 18 24; square 520 -210 88 18 24                           # beds
ridge -650,-650 650,-650 44 20 50; ridge -650,-650 -650,650 44 20 40; ridge 650,-650 650,650 44 20 40       # seams lie at y 20 all along
```

| Place | x, z | r | What stands there | Seen from afar, and what one wants |
|---|---|---|---|---|
| **medusa** | 0, 0 | 132 | `bell` lying on her back (face up, mouth to the north), `bell_lids`, 11 `tentacle` and 4 `ribbon` spread on the water, `gum` she blows every 16 beats, `gummy` x 0.15 on her brow | The face. Walk on her: she squints at your feet. Her pulse lifts everybody every 8 beats |
| **steps** | 60, -470 | 66 | five `gum` half sunk in the grass, x 0.5 to 1.3, z -420 to -530; `star` over the last; `ring` x 3 as a gate | A keyboard for feet: see section 4 |
| **frog** | -340, -340 | 64 | `plate`, `mould`, in it `piano` with `keys`; on top `frog` | He plays by himself when you are near. Inside, kittens hop on the keys: whatever they play, he hums it all day |
| **hippo** | 340, -340 | 64 | `plate`, `mould`, in it `sock`; `hippo` | The sock has a toe in it. Every day another toe (mouse hole) |
| **axolotl** | 345, 335 | 64 | `plate`, `mould`, in it `fish`; `axolotl` | The fish thinks jelly is weather. Bubbles in his mould carry kittens up to her feathers: look-out |
| **puffer** | -345, 335 | 64 | `plate`, `mould`, EMPTY; `puffer` with `cherry` as a hat | He holds his breath and cries. Something is missing in his belly (section 6) |
| **bridge** | 0, 330 | 44 | two `spoon` side by side carry the road over the strait, five `rib` across the road, 26 apart; `rib_lit` while touched | A harp one rides through: gallop on the beat and it plays the song of the land |
| **bay** | 0, 505 | 130 | the problem of section 6; afterwards `whale` with `whale_lid`, 2 `whale_fin`, `whale_heart`, 3 `calf` | A whale who sighs so deeply that the grass bends |
| **cake** | 190, -165 | 60 | four `isle_cake` in the air, tops at y 30, 60, 95, 140, in a spiral of 45; `cow` on the highest | A cow on a diving board. She jumps every two minutes: the wave lifts everybody in the lagoon |
| **candy** | 520, 170 | 86 | 14 `cane`, 18 `lolly`, 6 `cherry` | Forest of lamps. At night kittens of light hang asleep in the hooks |
| **tubs** | 195, -545 | 52 | `nest` x 6 (the bath of this stuff), 3 `tub`, in each a `gummy_glad` x 0.2, `duck` x 0.2 | Steam and singing. Walk in, wobble out: you are jelly for two minutes |
| **pudding** | 215, 490 | 54 | `pudding`; far from him, handle up in the ground at 262, 440, one last `spoon` x 0.5 | He trembles, and the ground with him. Push the spoon over (a house does it) and he is `pudding_glad` |
| **shallows** | -235, 117 | 110 | 9 `medusa` with `arms`, by day asleep at y -2, at night at y 12 to 60; `octo` in the middle, x 0.4 | Lamps that rise. He juggles them |
| **foot** | -500, 175 | 46 | the footprint (section 7), 5 `cherry` x 0.8 stand around it like reeds | A pond with toes |

```roads
north 0,-650 0,-560 0,-440 0,-345
west -650,0 -520,0 -345,0
east 650,0 520,0 345,0
ring ring 0 0 330
southwest -233,233 -262,275 -300,420 -420,500 -520,480
southeast 233,233 275,262 275,400 330,440
```

Side ways, wide as a horse: north road to `tubs` (0,-545 to 145,-545) and to Burble (0,-530 to -110,-530); west road to the bed and to `foot`; east road to the bed and to `candy`.
On a horse the ring takes 35 seconds and passes four heads, the bridge, the shallows, the cake and Pancake's back; from any seam to the ring it is 5. Longest stretch without a new wish: 9 seconds.
**Grazing grounds:** Sherbet Flats (-480, 470, r 110; `lolly` x 0.3 as grass; eight `bear_glad` hold hands around it and do the wave: whoever stands in the middle is thrown up), the shore, the skin of the lagoon (who is jelly runs on it).
**Seams:** north to Toon, west to Clay (road of thumb-printed jelly), east to Film (jelly turns grey over 40 studs). Beside each gate a seesaw on a round flat of 50, its plank on a `nest` x 3; a horn of three notes when somebody is thrown.

## 3. Four floors
| Floor | What is there | What one does | Who is at home, hours |
|---|---|---|---|
| **Kitten** | *Under the glass:* the beach is clear, tunnels run beneath it. Four doors (section 10, `hole`). The piano, the sock, the fish. Crumbs of sugar like boulders | roll sugar to the ants of jelly, ride a bubble up through a mould, play the piano from inside | **Bubblin**, 6 to 19, in the tide pools |
| **Horse** | ring road, harp bridge, Flats, the skin of the lagoon | race once around the clock (four heads ring as you pass), leap from bubble to bubble | **Tempestray**, 9 to 21, they skim over the water |
| **House** | necks of the heads at eye level, spoon bridge, floating cakes to push | push a cake under a friend who wants to go up, hold the bridge while a herd crosses, tip the spoon | **Jellow**, 19 to 6, drifting lamps |
| **Hill** | lagoon to the knees, the open sea, Medusa's pulse as a drum | stamp a wave that lifts the whole lagoon, carry friends to the deep, lay a hand on her brow: she shuts her eyes and it is quiet for a minute | **Gulperling**, 21 to 4, out in the deep |

## 4. The law: jelly bounces and never falls hard
*Wanted from `Stuffs`:* a landing throws you back to 0.9 of the fall; tapped on the beat to 1.25, at most 130 studs; the skin of any jelly thing counts as ground. A miss costs a little height, never the whole way.

1. **Gumdrop steps** (`steps`, a toy, 20 s): five gumdrops, five notes. On the beat each throws you higher; the fifth throws you over the `ring` gate and for two seconds you see the whole ring with the face in it. Children do it nine times.
2. **The cake that is reached by falling** (`cake`, three minutes): too high to jump. Drop off a slice into the lagoon, come up a quarter higher, again, and the next slice is yours: three or four taps for each. At the top the cow moves over. Jump together: the biggest body makes the biggest wave.
3. **In at her mouth** (masters): from the top slice, aim for a mouth 34 wide that opens for two beats between two bubbles. You fall through her into **Under the Bell**, a hall of light (`bell_light`, 11 `tentacle`, 4 `ribbon`; a room at y -400): pearl by pearl up her arms, each pearl gives only one bounce. In the middle floats the first bubble she ever blew, with a thing of the day in it. The way out is her next bubble: she sneezes you onto the beach.

## 5. Three Hills
*Everywhere:* four itches. When the server wakes a Hill all four itch at once; "hill" may also be 8 Big in any bodies. Called alone (4 to 8 Big) they come one by one and stay good for 40 seconds; the hill one is left out, and doing it anyway saves a whole round.

| | **Burble** (`bubblin`), *the friend of this land* | **Aunt Pancake** (`tempestray`) | **Lamplight** (`jellow`) |
|---|---|---|---|
| Character | laughs in her sleep and is sure she never sleeps | thinks nobody has noticed that she is not an island | is afraid of the dark, so he leaves his fireflies on |
| Where | -205, -530, beside the north road | 215, 62, in the lagoon | 440, 520, the cape: everybody calls it the lighthouse |
| Asleep | a grassy hill with a grove of pink coral (gills), on top a little sea with a goldfish on a surfboard and a treasure chest | flat island under grass and lollies; in its middle a glass dome with ships and its own weather | a closed umbrella of green glass, 150 high, furled, moss in its folds; fireflies circle inside it, and the crooked handle lies in the surf as a quay |
| **Itches** | gills: **kitten** climbs in the coral. Little sea: **horse** gallops round until it slops. Chest: **house** sits on the lid. Belly: **hill** | ear: **kitten** pulls out a lolly. Dome: **horse** skates it clean. Tail: **house** stands on it while it sparks. Wing: **hill** lifts it and looks under | fireflies: **kitten** climbs in and shows one the way back. Handle: **horse** gallops round and round the crook. Rib: **house** leans on the one the wind bent, until it clicks. Tip: **hill** shakes the rain off him |
| As a house | bounces across the lagoon; each landing sends a ring wave: jump over it on the beat | flies low circles; the shadow comes first. Jump as a house when it touches you | drifts on the wind with the bell open; at each gust it turns inside out and he sinks: be a house where he comes down |
| As a horse | round the ring road, always clockwise, skipping every fourth beat | skims the skin of the lagoon, turns at each head | runs from lamp to lamp in the candy forest |
| As a kitten | hides among the `gummy_glad` of the tubs and holds very still, but giggles in bubbles | rolls up as a pancake among the sugar crumbs of the beach | under the only lamp that is on |
| **The Hollow** | the inside of a chest: bath toys as big as ships, Bubblins that sleep in cups | a hangar of weather: a small sun, a small storm, one may carry each to the door | his collection against the dark: 100 night lights from all nine lands, one is yours |

**Burble** gives the Big of this land. Her chord: *Bubblin kitten (drops), Jellow horse (humming), Tempestray house (violins)*: 0 + 1 + 3 = the four Big a player has when she comes.

## 6. What Baron Most did: the sea in a bathtub
He wanted to take the sea home and it did not fit into his bag. So he poured Whale Bay into a bathtub (`tub`, small as a kitten), and all the Big he took out of the sea went into the bath duck: `duck` is now as tall as a hill, stuck in the strait under the bridge and very pleased.
In the dry bay lies `whale` and sighs. On the high bank at -150, 420 stands the tub with a sea in it and `calf` x 0.05 looking over the rim. In the middle of the bay is the plug hole, open, and gurgles.

1. **Look.** As a house on the bridge one sees all three at once: duck, tub, hole. Calf looks at mother, mother at the calf.
2. **Up to the duck.** Its golden rim is on the hat, 90 up. Three `wall` cushions lie before it: bounce on the beat, higher each time, and touch the hat.
3. **Slide down.** Hill, house, horse, kitten: 8 Big fly to you, the strait is free, and **90 seconds** begin. All that follows is a dance against this clock.
4. **The plug.** `cherry` from puffer's hat, pushed into the hole. Kitten falls through and is spat out; horse rattles and leaks; **house fits (3)**.
5. **Carry the sea.** Take the tub on your back to the middle, 150 studs. On the beat the water stays in; off the beat a wave slops out with a small fish that hops back by itself. No jump, no gallop.
6. **Slide the tub up**: horse, a puddle; house, a pool; **hill (8)**: the sea unfolds, the whale rises under your feet. 8 + 3 + the horse you are = 12 lights, all you can ever hold: with four of your own it fits exactly. Too slow: everything flies home, the calf shakes its head, and one begins again at step 2.
Small ones (half a heart each): a cake that wants a house to push it under a stranded gummy; a snoring frog (noise: bubble over his nose); nine young medusas who lost their lamp (light: bolt).

**For good:** the bay is full and one can bounce on it. The duck is back in the puffer's belly and he breathes out for the first time (a wind that smells of mango). `whale` swims round the bay all day, mouth open: ride in, twelve ribs play, out at the back door: the ferry between pudding and Flats.

## 7. The footprint: a pond
90 long, five toes to the south. When rain falls every drop makes a ring, but nothing answers. **Bounce into the heel**: one ring wave runs out and touches the toes one after another; three of them sound: *drops, humming, violins*, small, middle, large.
Stand on the three toes in that order, each time as large as the note is deep (kitten, horse, house), on the beat of the wave. The pond stands up as a figure of water: somebody as tall as the sky, who **dances**, and at every step gives a light away; the last one to a jellyfish as small as a cup, there where the lagoon is now.
Then the water falls down laughing. One has seen it, and one can now play Burble's chord.

## 8. Three champions
| Who, where | Three monsters | Habit one can learn |
|---|---|---|
| **Moo**, the cow in the swimming ring, 285, -285 (first, 3 lights) | Bubblin jelly, Mochibun plush, Bubblin moon | *kittens cannot swim, says the ring*: she never makes herself small, only house, horse, house. Answer kitten, house. When she has two stars the ring bursts, and now she is a kitten every second beat |
| **Custard**, the pudding, 215, 415 (8 lights) | Jellow jelly, Castlet clay, Gulperling jelly | *his nerves*: whenever he was hit he makes himself a kitten; whenever he hit you he goes one bigger |
| **Octavio**, the octopus, -395, 55 (8 lights, quick) | Tempestray jelly, Orbiton moon, Lodebug foil | *he juggles*: all three fly round in turn, one a beat, and each ball has its own size: ray horse, planet house, magnet kitten. Watch the ball, not the body. When one has sat down, the round gets quicker |

## 9. Weather, day and night, a rare thing, ways to a monster
- **Day** (6 to 19): pink and loud, herds at the shore. **Dusk:** the heads yawn one after another, clockwise. **Night:** the lagoon shines from below, the medusas rise, Lamplight's lamp turns, humming.
- **Sugar drizzle** (`candy`): bounces go half as high again, everybody's fur gets sticky sprinkles. **Thunderstorm**: Tempestrays come in from the sea; lightning strikes the highest thing, so be small or be proud. **Sun after rain** (`rainbow`): the footprint sings by itself.
- **Once a week, three times that day: the Long Breath.** Medusa breathes in, and for eight minutes the lagoon is empty. On its floor stand things nobody has seen since last week: cups like towers, the first road, old Gulperlings asleep in shells. Then she breathes out, slowly, and carries everybody up.
Ways as in `WAYS.md`; these three have their first place here.
- **Way 7, hiccups** (Bubblin): on the shore at `tubs`. Every hic is a bubble with a smaller hic in it. Creep up as a kitten, then be a house; on jelly ground the fright throws you both up, and you land in the same bubble.
- **Way 22, the lost baby** (Tempestray): at dusk a tiny ray flies along the strait and hugs `spoon`, `rib`, `cherry`, whatever is large. Be a hill; lead it over the lagoon (the bridge is the arch that stops you) to the herd in front of the bay. The mother is the large shadow that nods.
- **Way 27, the footprint pond** (hill print: Gulperling): stamp on the beach of the ring road as a hill. By the next drizzle it is full, and at night a lamp on a rod looks out of it, with a duck behind the glass.

## 10. Rows for the program
```spots
gate toon 0 -640; gate clay -640 0; gate film 640 0
seesaw toon -75 -600; seesaw clay -600 70; seesaw film 600 -65
bath jelly 195 -545 14; print pond -500 175 46
hill burble -205 -530 90; hill pancake 215 62 66; hill lamplight 440 520 84
bed bed1 -520 -210; bed bed2 520 -210
champion moo 285 -285; champion custard 215 415; champion octavio -395 55
hole piano -290 -300; hole sock 290 -305; hole glass 60 345; hole under_candy 470 120
```
Herds: family, size (0 to 3), number, hours, x, z, radius. 66 in all: 16 kittens, 40 horses, 8 houses, 2 old ones.
```herds
bubblin 0 10 6-19 -130 -322 70; bubblin 1 8 6-20 -470 60 80; jellow 0 6 0-24 520 170 70
jellow 1 12 19-6 -235 117 90; jellow 2 4 19-6 60 -210 90; tempestray 1 14 9-21 90 235 110; tempestray 2 2 17-21 -480 470 90
gulperling 1 6 20-5 150 600 60; gulperling 2 2 21-4 -80 620 60; gulperling 3 1 22-4 -400 625 40; tempestray 3 1 10-20 0 230 60
```
