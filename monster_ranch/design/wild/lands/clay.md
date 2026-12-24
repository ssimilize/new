# Clay Canyon (`clay`, middle of the land at -1300, 1300)

**Draw it from memory:** a snail shell. One canyon that winds in, one and a half times around, to a potter's wheel with three pots on it. **What it asks of the hands: think, then press.** Everything keeps the dent you make, and most doors here have an owner. (Jelly wants the beat, Plush gentle hands, Foil a steady one.)

## 1. The feeling
Noon light on terracotta under a sky of turquoise glaze; everything moves in twelve pictures a second and ticks softly like a film, your feet go *thup*, and behind you stands every step you took.
Whoever comes over the seam from Jelly rides down into a crack between two red walls as high as towers, somebody's thumb prints on them as large as houses, and round the first bend a goat throws a lump at you and misses.

## 2. The map
Words, units and prop rules as in `jelly.md`, section 2; ids are those of `systems/world_clay`. *new* = to be built. Terrain gives cracks of 12 studs; two slabs of rock (`isle_slab` on edge) close each to a slit of 1.
```ground
base 70; ridge -640,-560 -640,640 660,640 40 116 50                    # the table land, and in the west and south the rim of the bowl it was thrown in
spiral 560 0.6 590 90 10 14                                            # the canyon: 90 wide, 60 deep, from the east gate round by north, west, south, east, north, west to the wheel
table 0 0 176 6 18                                                     # the potter's wheel
ridge 0,-650 0,-520 56 14 16; ridge 650,0 560,0 56 14 16               # the two ways in
ridge -650,-650 650,-650 44 20 50; ridge 650,-650 650,650 44 20 50     # the two seams, y 20
table 604 -66 28 20 14; table -66 -604 28 20 14                        # flats for the seesaws
ridge 590,0 590,92 30 14 12; table 572 92 38 14 14; ramp 590,120,14 560,178,40 34 10                # press, and the ramp behind it
square 520 270 88 40 20; square 508 -506 88 70 12                      # beds
ramp 10,-612,18 238,-592,70 34 12; table 300 -566 60 70 14             # the High Road along the northern edge
table -480 -480 118 30 26; ramp -345,-345,10 -408,-408,30 44 12        # the Hands
table -480 470 104 40 24; ramp -312,300,10 -400,392,40 44 12           # Sir Spindle's corner
table 425 480 96 -3 22; ramp 268,268,10 352,398,2 44 12                # the mire
table -130 572 62 40 18; ramp -112,425,10 -124,520,40 34 10            # the bowling lane
ridge 0,-466 0,-330 4 10 4; ridge 0,-250 0,-174 4 8 4; ridge -412,-110 -270,-72 4 10 4; ridge 300,-398 206,-273 4 10 4      # four cracks
table -236 0 22 7 8                                                    # the puddle's shore
```

| Place | x, z | r | What stands there | Seen from afar, and what one wants |
|---|---|---|---|---|
| **wheel** | 0, 0 | 176 | 8 `wheel_in` in a ring, on the hub `pot_grump`, on him `pot_grin`, on her `pot_nap` with `nap_snore`: 300 high; 6 `print` | The three are seen from every wall. The wheel turns one round in four minutes: get on, get carried. It stops dead when a hill stands on it, and everybody slides on |
| **press** | 572, 92 | 38 | *new* `press`: a slab with six holes (star, heart, duck, key, moon, you), `thumb` x 0.4 behind it | The toy at the seam: section 4 |
| **slalom** | 411, -345 | 44 | 9 `hoodoo`, 3 `lizard` on them | Piles of stones that lean the way you ride. Ride too close: three fall, stack them again as a house and one gets a lizard for the rest of the day |
| **range** | -87, -492 | 44 | `goat` (`goat_throw` when she throws), `target` on the south wall, `splat` where she hits: everywhere else | She has practised since the kiln. Be the size of the hole in her aim: catch a `clod` as a horse, throw it back |
| **village** | -452, 0 | 50 | four houses, each a `pots` x 2.6 with a `pot_door` *new*; `llama`, `owl`, `goat` x 0.55, `dillo`, `snail` x 0.75 | Smoke, and four heads out of four windows |
| **portcullis** | -384, 204 | 34 | Baron's gate *new*, 90 wide, 96 high, with a bell for mice | A door as tall as the canyon. Section 6 |
| **copycat** | -140, 385 | 46 | `face_1` on the south wall, then `face_2`, `face_3`: three moods; `thumb` | The wall that pulls your face: whatever body you show it, it presses itself into that body and holds it until somebody shows it another |
| **film** | 190, 329 | 48 | three `zoetrope` x 0.6 across the canyon, 40 apart, in them `hop_1` `hop_2` `hop_3` `hop_4`, x 3 pictures | One rides through the rings. When a horse gallops exactly as fast as they turn, the hopper inside begins to hop |
| **arches** | 245, -206 | 44 | 2 `isle_arch`, `bird_up` and `bird_down` x 5 in ties, always late | One's head as a hill fits exactly over them: from above a pair of glasses |
| **drying** | -136, -236 | 44 | 12 `pots`, 4 `owl`; one of the pots breathes (way 13) | A maze of jars for kittens; for a house a xylophone |
| **foot** | -236, 0 | 26 | the footprint (section 7), 2 `cactus` | The canyon is dusty everywhere, only here it is wet |
| **hands** | -480, -480 | 118 | two `hand` x 0.6 out of the clouds, between them `mound_1`, `mound_2`, `mound_3` x 0.6, a new try every hour | Somebody up there is still making this land. Stand on the heap: they shape a hat out of you |
| **bowling** | -130, 572 | 62 | 10 `pin` in a triangle at the west end, lane 130 long, `dillo` who asks, `dillo_ball` | He rolls himself. Or you are the ball: kitten knocks one pin, horse a lane, house all of them and the wall |
| **garden** | 300, -566 | 60 | 11 `cactus`, 7 `tree`, `worm` x 4 with pots as hats | They wave. Touch them in order of size: a chorus, and a worm gives you his hat |

3 `mesa` and 2 `isle_pot` look over the walls; `cactus` and `tree` in twos at every bend, `tortoise` and `beetle` on the way (she uphill, always nearly there); 5 `snail` as clouds with `clod` rain below them.

```roads
spiral spiral 560 0.6 590
north 0,-650 0,-506
high 0,-612 238,-592 300,-540 405,-500
hands -339,-339 -408,-408
spindle -304,304 -400,392
mire 262,262 352,398
bowl -112,418 -124,530
press 600,0 590,60 590,120 560,178
```
**The one road is the canyon**: 3,960 studs, 66 seconds to the wheel on a horse, a new sight behind every bend, at the longest 10 seconds apart. Whoever is a kitten, or flat, takes the cracks: from the north gate straight to the wheel in 24 seconds, flat in 7. A hill walks over the walls in a straight line (they reach its chest) and sees the shell from above.
**Grazing grounds:** the wide bend in the west (-430, -140), the inner arm north of the wheel (0, -290), the mire's shore (330, 380). **Seams:** east to Jelly (the walls get see-through), north to Plush (the clay gets stitches, then fur). Seesaws on a flat of 50 beside both, their planks are rolling pins.

## 3. Four floors
| Floor | What is there | What one does | Who is at home, hours |
|---|---|---|---|
| **Kitten** | *Inside the walls:* a second canyon of cracks and pipes, glazed blue, with lamps of ember. Doors in section 10 | roll balls with the beetles, squeeze from room to room, read the thumb lines: they are roads and lead to a chamber | **Scarabit**, 8 to 16, wherever sun falls into a crack |
| **Horse** | the canyon itself | race the snail in a hurry, slalom, hold the speed of the film | **Mudpuff**, 18 to 7 and all day in the rain, in every puddle |
| **House** | shelves in the wall at eye level (y 34) with pots on them; gates, falling stones | push boulders into gaps, stack hoodoos, carry pots home for the llama | **Castlet**, 6 to 20, slow caravans of three |
| **Hill** | the tops of the walls, the wheel | stop the wheel, lay a hand across the canyon as a bridge, press a print that is a pond tomorrow | **Pebblet**, dawn to 11: some of the walls are them |

## 4. The law: clay squeezes flat through any gap
*Wanted from `Stuffs`:* hold the button and you are flat and roll on your edge like a coin, 1.3 times as fast; a gap of 1 stud is enough up to house, 4 for a hill. In the ground every print stays ten minutes, a hill's print until it rains.
1. **The press** (`press`, a toy, 15 s): run into the slab and come out behind it as a star, a heart, a duck. The form stays for half a minute and does what it looks like: the star rolls, the duck floats, the key opens the garden's box. The sixth hole has your own outline: only who picks the right body fits.
2. **The Thin Way** (three minutes): the crack at 0, -400. 136 studs, five bends, light from above; roll on your edge, lean into the bends. In its middle a chamber with a window: the goat, seen from behind her target. It saves 40 seconds of canyon, and the snail in a hurry does not know about it.
3. **Through the film** (masters; `film`): between two pictures of a `zoetrope` is a slit. Flat, on the tick, you are inside the ring, and it turns on by one picture twelve times a round. Picture by picture up to the top, over to the second ring, which turns the other way, and the third, which stands still whenever you do.
   At the top one steps out on the rim of the canyon and is the hopper: for a minute you leave twelve pictures of yourself behind you, and all lizards clap.

## 5. Three Hills
Rules for all Hills as in `jelly.md`, section 5. **None of the four families of this land has a body yet** (section 10): until then `snail` x 4.6 plays Sir Spindle and `tortoise` x 12 Grandpa Gravel; the mire waits.

| | **Sir Spindle** (`castlet`), *the friend of this land* | **Grandpa Gravel** (`pebblet`) | **Miss Mudge** (`mudpuff`) |
|---|---|---|---|
| Character | in a great hurry for three hundred years, says sorry to every ant | counts his stones and always gets one too few | so ticklish that she holds her breath all day |
| Where | -480, 470, the south-west corner | -262, -262, a piece of the wall between the two arms | 425, 480, the mire |
| Asleep | a hill with a little castle on it, a way winds up to it in a spiral: the same shape as the whole land | a wall of boulders with moss; everybody has ridden past him twenty times | a round hill in the mud with reeds and two closed eyes that everybody takes for boulders |
| **Itches** | highest window: **kitten** sweeps the cobweb out. Spiral way: **horse** gallops up without stopping. Castle gate: **house** leans on it until it shuts. Sole: **hill** lifts the front edge and blows | nose: **kitten** in the left hole, out at the right. Back: **horse** jumps from stone to stone. Gap: **house** sits down where the stone is missing. Chin: **hill** props it | ear: **kitten** hums into it. Belly: **horse** trots in the mud, round. Throat: **house** jumps until she hiccups. Back foot: **hill** holds it still |
| As a house | draws in his head and rolls down the canyon, bend after bend: be a wall for him, and he stops with a sorry | rolls himself into a ball and bowls; stand where the canyon is narrow | one jump each four beats; the ground shakes one beat before |
| As a horse | is fast on his own wet trail and slow beside it: wipe it out in front of him | runs in a bow from stone to stone and picks one up at each: be there first | sticks out her tongue at things and pulls herself along |
| As a kitten | a pot with a door among the twelve pots of `drying`. Knock: only his says *nobody at home* | a pebble among pebbles. Count them aloud (tap each): he cannot bear a wrong number | only two eyes in the mud. Whoever turns round and looks away gets her on his back |
| **The Hollow** | the castle from inside: a spiral of rooms, each half as high as the last, and in the last one the whole castle stands on a table | a hall of stones that hatch: warm, freckled, some are eggs that want a sitter | a warm cave with a bath for giants and towels as large as fields; three Mudpuffs who say they only wanted to look |

**Sir Spindle** gives the Big of this land. His chord: *Scarabit kitten (accordion), Mudpuff horse (big bass), Pebblet house (drums)*: four Big.

## 6. What Baron Most did: every door is the wrong size
He wanted a gate like a king. So he took the Big out of all the doors of the village and put it into one: across the canyon stands the **portcullis**, as tall as the walls. The four houses have doors for mice now; four heads look out of four windows and cannot get out, and four neighbours stand outside with soup.
Nobody is awake or angry here, and there is no hurry: a light that is late only flies back to the gate. It is a riddle: **eight lights and four doors, who needs how much?**

1. **Knock.** Behind each door a voice and a shadow in the window; as a kitten you look through the keyhole and see who lives there: only a foot, a tail, a hoof. (`goat` x 0.55, `dillo`, `llama`, `snail` x 0.75.)
2. **Slide the great gate down one body**: 5 lights. A Muchling in his box shakes his head and blows a horn that is much too small.
3. **The rim is on the inside.** Doors open from within, so go in: a kitten is too tall for these doors by one ear. Become **clay** (the pit of slip at the end of the canyon, `nest` x 5, or the press at the seam), roll under the door, and pour the light into it there.
4. **Right**, and the door says *clack* and keeps its size for good, and somebody comes out and dances. **Too small**: he sticks, legs kicking. **Too large**: a draught, his hat flies off, he looks at you and shivers; the light comes back.
   Goat **horse (1)**, armadillo **horse (1)**, llama **house (3)**: the first five. Then the gate again, 2 lights, and again, 1: together the snail's **house (3)**, whom everybody took for a kitten because his voice is so small.
5. **8 = 1 + 1 + 3 + 3.** Nothing is left for the gate: it is as high as a kitten. All four jump over it, one after another, the snail last.

**For good:** the gate stays, tiny, and every herd hops over it. The village has open doors, light at night and a market on a blanket: llama (dyes), armadillo (bowling), snail (rides in a hurry: a carriage once round the canyon), goat (you may throw, too). The Muchling sweeps.
Small ones (half a heart each): a boulder in the way that a house pushes into a gap where it becomes a bridge; two pans of a scale with a llama who will not get down (balance); birds in ties who lost their leader (flock: be the largest and walk slowly).

## 7. The footprint: a puddle
20 across, at -236, 0. Around it the clay has dried, and there are more prints: two hands, two knees, the tip of a nose. **Somebody has knelt here to look at himself.**
Kneel in them. Kitten: far too large. Horse: the hands fit, the knees do not. **House**: all five click, and you bend over the water and see, behind your own face, Sir Spindle's hill upside down. On his three towers sit three who are not there when you look up: a beetle, a toad, a stone; small, middle, large; each gives its note.
Play them back, and the puddle shows whose face was in it first: enormous and shy. For the first time it is small enough to see all of itself, and it smiles. Then it drops one light into the water, *plip*, for the pot that could not sleep.

## 8. Three champions
| Who, where | Three monsters | Habit one can learn |
|---|---|---|
| **Bullseye**, the goat, -30, -492 (first, 3 lights) | Pebblet clay, Scarabit clay, Budling ink | *aims at where you were*: takes the body that would have beaten your last one. So she is always one beat late: horse, kitten, house, horse, and she never hits |
| **Strike**, the armadillo, -92, 540 (8 lights) | Scarabit clay, Pebblet foil, Gravitoad moon | *rolls where the most pins stand*: every body you use puts up a pin beside the lane, in four rows, and he takes the body that beats your fullest row. Fill the kitten row on purpose, and he comes as a horse whenever he can: be a house |
| **Madam Been-There**, the llama, -480, 90 (8 lights, late) | Castlet clay, Mudpuff clay, Drizzlet plush | *never hurries*: only one step on the ladder at a time. After a kitten comes a horse, after a hill comes a house: at both ends one knows it, in the middle one looks at her ears |

## 9. Weather, day and night, a rare thing, ways to a monster
- **Day:** hard shadows that wander through the canyon like the hand of a clock; Scarabits follow the sun. **Dusk:** the kilns glow, the walls hum. **Night:** the glaze in the cracks shines blue, owls lift their lids, `pot_nap` snores in three notes.
- **Rain** (`rainbow` after it): the ground gets soft, everybody sinks in a little, prints fill, toads everywhere. **Ash wind** (`ember`): the kilns are open; what is wet dries at once, and prints made now stay a day. **Golden hour:** the walls look like gold, and Pebblets come out to be looked at.
- **Once a week, three times that day: the Big Hands.** They come down between the walls and wait, palms up. Everybody brings lumps for five minutes, as large as one can carry; then they knead, look, shake their head, try again, and at the third try it is a thing nobody planned, made of the bodies and stuffs that brought the most. It stands on the wheel for a week.
- Ways as in `WAYS.md`. **Way 13, the house that breathes** (Castlet, Pebblet): five equal `pots` in the drying yard, one lid goes up and down. Pull its Big: "hey!", it sits there without a house; pour the lights into a real one, and it asks you in.
- **Way 25, the cork** (Scarabit): in the bank of the mire, at 330, 420, a giant's bottom sticks out of a burrow and paddles. One friend goes in as a kitten by the pipe behind and tickles, you pull as a house while he breathes out. In clay he comes out with a plopp and as long as a sausage.
- **Way 10, the braggart** (Pebblet): a pebble with a sash stands on `mesa` and stamps; twelve pictures a second make him look even angrier. Lose to him cleverly, three beats, and fall over nicely: he shows you his whole canyon.

## 10. Rows for the program
```spots
gate jelly 640 0; gate plush 0 -640
seesaw jelly 604 -66; seesaw plush -66 -604
bath clay -132 158 15; bath press 572 112 10; print puddle -236 0 10
hill spindle -480 470 100; hill gravel -262 -262 56; hill mudge 425 480 95
bed bed1 520 270; bed bed2 508 -506
champion bullseye -30 -492; champion strike -92 540; champion been_there -480 90
hole thin_way 0 -470; hole keyhole -440 -45; hole blue_pipes 298 -392; hole pot_maze -150 -250
```
Herds: family, size (0 to 3), number, hours, x, z, radius. 66 in all. **Bodies missing for all four: `content/pets` has no scarabit, mudpuff, castlet, pebblet.**
```herds
scarabit 0 10 8-16 395 -330 70; scarabit 1 6 8-16 -345 -345 40; mudpuff 1 12 18-7 330 380 60; mudpuff 0 4 18-7 -236 0 40
castlet 1 10 6-20 -430 -140 60; castlet 2 5 6-20 0 -290 60; castlet 3 1 6-20 60 390 30
pebblet 1 12 5-11 -210 370 60; pebblet 2 3 5-11 300 -200 40; pebblet 0 2 5-11 140 -240 30; pebblet 3 1 5-11 -510 -260 40
```
