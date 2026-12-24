# Foil Fair (`foil`, middle of the land at -1300, -1300)

**Draw it from memory:** a figure eight of rails. In the upper loop stands a high striker, up to the clouds; in the lower one lies a round mirror with a silver ball in it. Around it the fair: a big wheel, a cannon, a merry-go-round, and in the far corner a cloud of lost balloons. **What it asks of the hands: steer.** Nobody stands still here; whoever is light is carried off, and with your size you choose where to. (Jelly wants the beat, Clay a thought, Plush a firm grip.)

## 1. The feeling
Blue hour, always a little: by day the sun lies on ten thousand creases of foil and the fair sleeps with its shutters down; from 18 on lamp after lamp goes on, an organ far too large plays a little wrong, and it smells of burnt sugar. Everything squeaks when it rubs against something.
Over the seam from Plush the thread turns to tinsel, the ground crackles, the wind from below lifts your ears. Then you look up: a ladder of lamps, 580 studs high, a puck with a face shoots up, and just before the bell it says "oh" and comes down again.

## 2. The map
Words, units and prop rules as in `jelly.md`, section 2; ids are those of `systems/world_foil`. *new* = to be built. The land falls from the north-west (100) to the south-east (20), so that everything can glide.
```ground
base 58; slope -20 -20
table -205 -205 205 96 80                                              # the upper terrace
table 205 205 124 22 44; table 0 0 44 62 60                            # the mirror; the crossing
table -545 -200 90 88 40; table -330 -545 88 90 40; table 420 -260 98 50 50        # under the three Hills
table -560 -560 66 104 40; table 60 -530 74 66 40; table 130 -330 58 64 40; table 250 -130 54 52 40
table -105 326 60 50 40; table -190 490 72 40 40; table -470 330 56 58 40; table -300 110 66 66 40; table -480 90 62 74 40
table 100 520 58 30 40; table 480 470 92 24 40; table -330 404 26 54 20
ridge -650,650 650,650 44 20 50; ridge 650,-650 650,650 22 20 50       # seams: Plush and Fluff
square -535 535 88 46 22; square 535 -535 88 42 22                     # beds, after the seams, so that they stay flat
ramp -16,-190,96 0,-20,62 40 24; ramp -190,-20,96 -20,0,62 40 24; ramp 0,632,20 0,500,44 40 20; ramp 632,2,20 500,22,46 40 20   # roads without steps
```
North and west the world ends at a railing with lamps *new*; whoever goes over it falls into a net of balloons and is handed back up.

| Place | x, z | r | What stands there | Seen from afar, and what one wants |
|---|---|---|---|---|
| **striker** | -205, -205 | 86 | `foot`, 5 `mast` on top of one another, `bell` at 580; `king_cat`, `king_bear`, `king_bunny` look over the edge as judges; `puck` | *How big must one be to make it ring?* Everybody on the plate counts: 1 lifts the puck to 100, 3 to 220, 8 to 430, **12 rings**; whoever falls onto it counts double. The bell is heard in all nine lands |
| **mirror** | 205, 205 | 122 | a lake of smooth foil, one slides on it; in the middle `ball`, two halves, 96 high | By day shut, and one sees oneself in it, with a big nose. At 20 it opens like an egg: a dance floor, a beam for everybody who dances, brighter the bigger |
| **heart** | 0, 0 | 42 | `heart` x1.6 hangs between the two tracks, one at y 74, one at y 106; 4 `garland` | Two trains miss each other by a whisker, every 40 seconds. Stand below, everybody screams |
| **wheel** | 480, 470 | 94 | `wheel`, axle at y 122, 9 cabins `head_bear`, `head_bunny`, `head_cat` x1.2 | It throws spots of light as far as Toon. It turns towards the side that is heavier: with sizes you bring your cabin to the top |
| **lion** | -105, 326 | 60 | the measuring lion of section 6, a queue in front of him | *You must be this tall.* Nobody is |
| **tents** | -190, 490 | 72 | 3 `isle_tent` on the ground, `garland` from roof to roof, `elephant`, `giraffe`, `dog`, 4 `bunny` | The village: sugar, hats, a bed for the night. All folk are balloon animals: a horse comes too near, they squeak, let go and whizz off, after nine seconds they are back |
| **claw** | -470, 330 | 56 | `claw` on a frame *new*, below it a field of foil eggs, hats, lost things | A claw fishes, and what it would really like is you. Let it take you as a kitten, and grow in the air: it fetches the thing under it that is your size |
| **carousel** | -300, 110 | 66 | `canopy`, 6 `swing` seats, the oldest Brassling of the fair turns the key | Small sits inside, big outside; whoever is a hill holds the pole, and the *fair* turns |
| **mirrors** | -480, 90 | 62 | a hall of mirrors *new*, 7 walls, each shows you in another size | Some mirrors are doors: go through as the body that you see. In the last room somebody sits with eleven hats |
| **swing** | 250, -130 | 54 | `swing` x1.5, a pirate with a nap | Push at the top of every swing, bigger each time: over the bar, and he wakes and salutes |
| **cannon** | 130, -330 | 58 | 3 `cannon`, loaders `lion` and `dog` | Boom, and somebody delighted flies over the way. Section 4 |
| **stage** | 60, -530 | 74 | `diva` with `diva_jaw`, `blimp` as a spotlight, benches | A hippopotamus sings; at the long note everything made of foil trembles for 100 studs, and what was small hops |
| **lost** | -560, -560 | 66 | 5 `lost` pressed together at y 230 as a roof, strings (`star` at the ends) hang down to 120 | Every balloon anybody ever let go ends here, half of them awake. Pull a string, one comes along and tells whom it belongs to |
| **foot** | -330, 404 | 18 | the footprint (section 7) | A tub in the ground, and beside it a door frame without a door |

Along the eight 46 `mast` x0.3 as lamp posts with `garland` between them; 40 `balloon` on strings; 9 fans *new*, one every 280 studs under the rails, each a column of wind 30 wide, 120 high; `blimp` x2 is the bus, seam to seam in 50 seconds; two trains of 8 `car` x2 on 76 `rail`.
```roads
eight 0,0 130,10 270,30 370,110 405,220 370,340 270,395 150,385 60,310 15,180 0,0 -15,-180 -60,-310 -150,-385 -270,-395 -370,-340 -405,-220 -370,-110 -270,-30 -130,-10 0,0
midway 0,650 0,540 -30,430 -14,320 15,180
east 650,0 520,20 370,110
tents -30,430 -118,475
corner -370,-340 -450,-430 -510,-515
west -270,-30 -375,15 -392,90 -400,190 -445,275
```
**The eight** is street and railway at once: the road on the ground, the rails above it on posts, from y 110 over the crossing up to 190 around the striker, down to 40 at the mirror. **The bath:** at 100, 520 a balloon seller with a pump *new*: a hiss, a squeak, a knot, and you are foil for two minutes. **Drive the train with your body:** a hill on the way down makes it fast, a kitten on the way up lets it get over the top. Who does that well flies at the crossing, for a second and a half.
Something new every 7 seconds on the eight, 11 at the longest. **Grazing grounds:** the slope between the terrace and the carousel (-180, 30), the shore of the mirror (340, 260), the meadow behind the stage (220, -480). **Seams:** south to Plush (tinsel, then wool), east to Fluff (creases become down, it stops crackling). Seesaws are the old plates of the striker: whoever is launched here glides 300 studs further.

## 3. Four floors
| Floor | What is there | What one does | Who is at home, hours |
|---|---|---|---|
| **Kitten** | *Under the boards:* light falls through cracks in stripes, coins, tickets, cables as warm as cats, the back doors of all booths | walk along garlands from lamp to lamp, ride in a cup, crawl through the striker: wound rubber, and the place where the puck sleeps | **Lanternling**, 18 to 6, sit in the garlands and pass for bulbs |
| **Horse** | the eight | race the train; jump the fans; slide over the mirror | **Brassling**, 9 to 21, walk in a circle even where there is no carousel |
| **House** | rides, tent roofs, the upper track | be the counterweight: wheel, swing, plate; stop a train with your belly | **Lodebug**, 8 to 18, stand near anything of metal and pretend that it is chance that it sticks |
| **Hill** | the judges' faces; wheel and puck at eye level | turn the wheel by hand, be the hill that the train drives over, hold up the lost balloons for a kitten | **Nullkit**, 22 to 4: where the lamps end two eyes open |

## 4. The law: foil glides
*Wanted from `Stuffs`:* a foil body with air under it glides 40 studs a second and sinks by 14 (hill), 20 (house), 30 (horse), 45 (kitten). **So size is the elevator:** small and you dive and get faster (up to 70), big and you float and lose speed. In a fan's wind everybody rises, a kitten fastest. (From the bell a hill gets 1,400 studs far, half of the eight.)
1. **The first fan** (beside the pump, a toy, 15 s): the balloon seller ties the knot and lets go. The fan lifts you, three rings hang in a line down to the seam: through the first big, the second lies lower: small, the third: big again. In the third hangs a `star`.
2. **The cannon** (`cannon`, two minutes): choose your body in the barrel, a kitten flies furthest, a hill highest. Boom, over the swing, seven rings over the mirror, the last one is the open `ball`: land on the dance floor, in the beat.
3. **The whole eight** (masters): be rung up. Twelve on the plate, you ride the `puck` to 580, step off the `bell` and **fly the eight without touching the ground**, over nine fans, each of which blows only for four of every eight beats; under the upper track, over the lower, and back onto the plate. Whoever lands on it heavy rings the bell for the next one.

## 5. Three Hills
Rules for all Hills as in `jelly.md`, section 5; and in this land one more: they are taken **from the air**: each itchy place has a fan or a ride beside it that carries you up.

| | **Festoon** (`lanternling`), *the friend of this land* | **Uncle Clatter** (`lodebug`) | **Nobody** (`nullkit`) |
|---|---|---|---|
| Character | knows every birthday and celebrates all of them, today | everything sticks to him and he takes that for affection | thinks he is a hole, and is terribly afraid that somebody might fall in |
| Where | -545, -200, west of the striker | 420, -260, inside the bend to Fluff | -330, -545, between the striker and the lost balloons |
| Asleep | the prettiest street of the fair: arches, lamps, little towers with flags. One lamp blinks. It is an eye | a scrap heap: alarm clock, rocking horse, teacup, a tent, a small big wheel; two horns like cranes | the only place without a lamp. Stars are missing there. Five pale moons in a ring |
| **Itches** | horn: **kitten** changes the bulb. Back: **horse** runs in the order in which the lamps light. Neck: **house** pulls the garland straight. Tail: **hill** stands on the plug | cup: **kitten** stirs. Clock: **horse** runs the hand round to twelve. Wheel: **house** turns it back. Horns: **hill** pushes them apart, and for five seconds nothing sticks | moons: **kitten** jumps through one and out of another. Edge: **horse** runs along it, to show him where he ends. Middle: **house** sits down in him: see, a floor. All of him: **hill** takes him in the arms |
| As a house | flies the eight and chases the train: fly in his light, there the wind carries | rolls everything up into a ball; whoever sticks to it turns kitten and slips off | is seen only where he hides lamps: look for what is missing |
| As a horse | stands among lamp posts and is one: which one blinks? | can only run on rails: set the points | jumps into one moon and comes out of the opposite one: wait there |
| As a kitten | sits in a paper lantern, very bright, and holds her breath | sticks to the side of the train | two eyes; make light with something you grow, and he has a shadow and is delighted |
| **The Hollow** | a hall of cakes, one for every day of the year; on yours burns a candle | ten thousand drawers, everything sorted; one is empty and has exactly the shape of what you have in your pocket | a room full of burnt-out lamps that shine here, very softly; the only place where he sleeps with the light on |

**Festoon** gives the Big of this land. Her chord: *Lanternling kitten (accordion), Nullkit horse (singing saw), Brassling house (trumpet)*: four Big.

## 6. What Baron Most did: he blew up the lion
At the entrance stood a little tin lion with his paw stretched out: *you must be this tall*. Baron Most was too small. So he put all the Big of the rides into the lion, to be let in out of respect (he was not). Now the lion is higher than a hill (`lion` x8), **his paw is at 130 studs**, nobody in the world is tall enough, and all rides stand still. In the queue somebody has a cobweb on his ear. **He is awake and says no: making him small does not work. One has to be tall enough.**

1. **Try.** Stand under the paw. Even a hill only reaches up to his chin; he shakes his head, sorry, rules are rules, and shows with his paw: *a bit more*.
2. **Build a tower.** What counts is the top. A hill, on it a house, on it a horse: 96 + 26 + 8 = **130, twelve lights**, your own and borrowed ones. Or without a single light: the queue helps, `giraffe` 28 each, `elephant` 14, `dog` 15; but they are balloons: fetch them one by one, as a kitten, or they whizz off. Friends stand on friends.
3. **Too tall is wrong too:** then he feels a tickle and pulls the paw up. It must touch, not push.
4. **Hold.** A gust from the fans: the tower leans. Whoever is at the bottom steers against it, ten seconds, three gusts from three sides. If it falls, everybody glides down, laughs, and stands in the queue again.
5. **High five.** The topmost one lifts its paw and claps it into his. He has waited so long for that! He laughs, the knot goes, *frrrrt*, he whizzes once along the whole eight, and at every ride he passes some Big falls out of him and it lights up: carousel, swing, wheel, train. The last breath, and he lies in your arms, as small as a kitten.
6. **Put him back**, at the entrance, on a box, the paw out: at two studs. Now everybody is tall enough. In comes the queue.

**For good:** all rides run and the organ plays the right notes. On the lion's post hangs a photo of your tower, at the height it had; whoever builds a higher one with friends hangs above it. And if you come by he measures you, every time, and is every time impressed.
Small ones (half a heart each): a cabin of the wheel hangs at the top and somebody in it wants to get down (weigh the other side); a balloon that is too heavy to fly (take Big from it); a dance for two in which one partner is a giant (find the sizes in which their eyes meet).

## 7. The footprint: a tub
Nine long, at -330, 404, full of rain. The giant was hardly larger than a house when it was here. Beside it stands the door frame, and on the post are scratched lines, as at home where children are measured, only that **the oldest is at the top**: 96, worn away; 26, fresh. It had itself measured again and again and was proud each time that it had become smaller. Two more lines are drawn below in chalk, at 8 and at 2: it had plans.
**Set three bodies to the post, each exactly under its line** (house, horse, kitten: four Big): *trumpet, saw, accordion*. The topmost line stays empty. In the water of the tub one sees who stood there: for one breath the whole frame is full, up to 96 and above; then somebody the size of a house, who hands a lamp to somebody else, looks up at him for the first time, and likes it. Now one can play Festoon's chord.

## 8. Three champions
| Who, where | Three monsters | Habit one can learn |
|---|---|---|
| **Puck**, from the striker, -110, -120 (first, 3 lights) | Lodebug foil, Staticat toon, Brassling foil | *the first one is a fib*: he pops into one body, winks, and pops into another. The first is never the one that counts, so of three there are two left |
| **Madame Aria**, `diva`, 130, -450 (8 lights) | Tinselkit plush, Nullkit foil, Bubblin jelly | *the long note*: every fourth beat the biggest she has; and on the beat before it she fetches breath, and that is always a kitten |
| **Blinkers**, `giraffe` with a cap, -250, 300 (8 lights, late) | Lanternling foil, Brassling clay, Orbiton moon | *four lamps over his booth, one for each body*: the one that has just gone out is what comes next. From his second star on two go out |

## 9. Weather, day and night, a rare thing, ways to a monster
- **Day:** shutters down, folk pump each other up, everything glitters; the rides practise without music. **18:** the lamps, one after another along the eight, a wave you can ride beside. **20:** the ball opens. **2:** the last train, with sleeping passengers.
- **Meteor shower** (`comet`): the fair takes it for its own fireworks and bows; stars fall on the mirror and slide to the shore. **Eclipse** (`shadow`): all lamps go on at noon, Nullkits come out and look for their shadows. **Golden hour** (`golden`): everything is a mirror, one steers with eyes half shut.
- **Once a week: closing time.** At midnight somebody pulls the big switch: every lamp off, the organ breathes out, silence. For ten minutes there are stars, more than one thought. The largest thing in the sky is Nobody, and nobody is afraid. And the lost balloons come down, softly, thousands, each with something on its string that somebody once let go: walk among them and look for yours. Then a click.
- Ways as in `WAYS.md`. **Way 15, the hat thief** (Brassling, Nullkit): at 19 a hat runs along the midway, a bald elephant behind it. Horse on the eight, house over the tents, kitten into the hall of mirrors; the den is the last room.
- **Way 26, the one with the short cuts** (Brassling): scratches a line under the `heart`. One lap of the eight, 75 seconds: through the striker as a kitten, over the mirror as a horse, off the upper terrace as a house, gliding.
- **Way 14, one lamp too many** (Lanternling): whoever goes home from here at night has twenty lamps in the yard, and in the morning twenty-one. Here one sees how it is done: a garland on the midway has a bulb that sneezes.

## 10. Rows for the program
```spots
gate plush 0 640; gate fluff 640 0
seesaw plush 72 600; seesaw fluff 604 -60
bath foil 100 520 14; print tub -330 404 4.5
hill festoon -545 -200 92; hill clatter 420 -260 100; hill nobody -330 -545 88
bed bed1 -535 535; bed bed2 535 -535
champion puck -110 -120; champion aria 130 -450; champion blinkers -250 300
hole boards -20 470; hole striker -205 -120; hole ball 205 110; hole mirrors -480 150
```
Herds: family, size (0 to 3), number, hours, x, z, radius. 66 in all: 16 kittens, 40 horses, 8 houses, 2 old ones.
```herds
lanternling 0 10 18-6 -40 440 60; lanternling 1 8 18-6 -420 -60 50; lanternling 3 1 20-4 -180 30 60; nullkit 0 6 22-4 -450 -470 50
nullkit 1 6 22-4 240 -470 80; nullkit 2 2 23-4 560 200 50; brassling 1 14 9-21 -180 30 70; brassling 2 3 9-21 -380 200 50
lodebug 1 12 8-18 300 -390 50; lodebug 2 3 8-18 340 260 60; lodebug 3 1 10-16 560 120 60
```
