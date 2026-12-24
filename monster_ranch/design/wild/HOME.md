# Home: one page for everybody who builds it (lead, 24 Dec 2026)

The owner picked *home and building* as what comes right after the first evening (`OWNER.md`). Four designs stand behind this page, each complete enough to build from:
`home/BUILDING.md` (the toy), `home/WORK.md` (who bakes what), `home/NIGHT.md` (Suction Night), `home/TOGETHER.md` (the walk, the village, other people). **Where they disagree, this page wins.** Numbers that changed are in section 6; blocks for the program in `CONTRACTS.md`.

## 1. What it is, in one breath

You have a handful of golden light and a hill full of things. **Everything asks for the same light:** a teapot that wants to be a house, a baker who wants to bake something as large as a house, the giant under the grass who wants to stand up, a visitor who would so much like to sit in a tub that fits. You pour it from one into the other, and each time something else happens. Nothing is ever used up, spoiled, stolen or lost.

So home has one question and it is never the same twice: ***who is big here tonight, and what for?***

## 2. A day at home, and why one goes out again

| When | What one does | What it leads to |
|---|---|---|
| **Coming home** | something grew over night and stands dark against the sunrise; whoever baked it sleeps on top as a kitten; everybody runs to the gate with what they have made | small things for today hang on the line: a pinwheel that finds secret ways, a leaf to glide with, a biscuit a legend cannot resist |
| **Playing with it** | make things big, stack them, go into them, sew houses together, lay a row of dominoes from kitten to hill, tickle the first | the giant laughs; a stranger sees the silhouette and rides over |
| **Going out** | with what they made, for what home has not: stuffs, eggs, friends, champions' things, the piece of the week | one comes back with something nobody else here has |
| **With others** | a wish at the gate that is one light short, and a stranger gives it; raise a roof together; Suction Night; the giant gets up and all ride along to another land | new neighbours, another law of nature under one's own ranch |
| **Evening** | the lantern at the gate: all works float as thoughts over their places; slide the light until tomorrow's thought is the right one; good night | a reason to come back that is not a timer but a picture |

What pushes back, so that it never plays itself: light is short for ever (about 12 at hour 2, 56 at the end, against 300 things and 12 workers), a great work holds its light until one uses it, and what one needs at home lies out there.

**Suction Night in four sentences** (`home/NIGHT.md`). You ring the dinner bell, the Baron's Muchlings come up the hill with vacuum cleaners, and every thing you ever built does its act to them until they roll down again laughing. A thing that has just been funny is out of breath, *its light is not*: pull it out with one finger and pour it where the next ones come. What a Muchling sucks up he grows by, so every mistake asks a new question instead of costing a heart. After five waves one big machine asks for sizes, tips over, and everything rolls home; beaten, it stands in your yard as a toy.

## 3. One purse, and who may drink from it

One rule for all four designs, and it lives in `big` alone. **Lights of the home** = families that live there (the first of each family is a light, 36 at most) + 2 a step. They go into things (0, 1, 3, 8), workers (the same), the giant (1 looks, 3 stands up, 8 walks) and the defence on Suction Night. Never two purses, never a second price.

- **From a hand into a thing of the home:** the owner's hand and an invited friend's, for 90 seconds; then the home must hold it itself, or it sinks back. That is how a roof is raised.
- **A wish opens the hand of everybody:** when somebody at the gate wishes for *that* thing in *that* size, any passer-by may give the missing light, up to the wished size, for 90 seconds. The only exception to "nobody touches what is yours without being asked"; it can do nothing but make a wish come true.
- **When something great goes to sleep or gets up, each thing gets back exactly the size it had.** Nobody ever tidies up after the giant or after a Suction Night.
- **At most three things as large as hills** on a ranch, works of the night included. The giant below does not count.
- **A Suction Night plays with a copy.** Twelve lights are awake, six more for each guest in a lantern of their own colour, everything else sleeps in the size it has; a home with fewer than twelve is lent up to eight by the giant. Nothing that happens at night is written into the home. (Without that cap an old home wins by itself: in the simulation 56 lights win every night with nobody moving, twelve win none.)

## 4. Where the designs disagreed

| Question | Decided |
|---|---|
| The copier | `WORK`: lay one piece on it, three more come out by the morning. No free thing a day |
| When may the giant walk | with eight lights of the home, from the eye on (about hour 1 to 1.5). The twelve lights and the story of activity 60 are gone |
| How long does a walk take | 40 seconds to 5 and a half minutes along the seams; whoever has no time leaves the game and wakes up there |
| Beds in the lands | four a land instead of two, as soon as `land` has found level ground for them; until then two. Film's second bed moves to (530, -530) |
| An egg at home | the land where the ranch lies gives its stuff for nothing; the 40 units are for a stuff that is not outside the door. The clock of an egg stands while the giant walks |
| Things as hills | three, see above |
| A land's law on one's own ranch (moon jumps, no colour in Film) | on, and off while the hammer is out |
| Stars for playing with one's own things | once for each new thing that finds its place (45) and once for each new thing in a chain (15). Nothing by the minute |
| More goods than one can use | no heaps: one place makes one work, and waits. The tables with nothing to do have the evening off and play |
| A thing's act: the 22 verbs of `BUILDING`, the 12 acts of `NIGHT` | one table. The twelve acts are families of the verbs (`bounce` = launcher, trampoline, spring ...); a thing has one row in `chain`, the night reads the family out of it. No third list |
| Kittens at night cost no light and made 57 % of all laughs | a thing that is small by nature costs one light to be awake, as big things do; what one shrinks on purpose stays free. Kittens of one's own size reach one Muchling, not a row |
| A lost night takes two minutes, a won one four and a half | good: a loss is short and funny, and the pea-sized bell in your hand rings the same night again at once |

## 5. Who builds what

The base stands already: `systems/home` (site, pieces, sizes, visitors, village under the doorstep), `systems/work` (twelve places, shown once), `systems/bag`, 121 finished pieces that do something, 1,400 things of the lands. Each new part is a system of its own that reads `Home:Pieces` and never writes into another one.

| Part | System | Lane | First thing one can play |
|---|---|---|---|
| Hands: stack, into, row, copy, undo, moods, putting away furnished; rooms | `home` | home | the cottage as an elevator; three things on top of each other |
| Falling, six signals, 22 verbs in four sizes, the giant's laugh | `chain` (new) | tools, after the powers | four bricks from kitten to hill, tickle the first |
| 48 works, thoughts, the washing line, notes, the morning | `work` | games, after its ten kinds of play | Mama as a hill at the oven, a cake with a door in the morning |
| Suction Night | `night` (new) | dreams, after its first two dreams | the dinner bell, one wave, one thing that throws them down the hill |
| The one underneath: eye, look-out, walk, passengers | `walk` (new) | hills, after Bolster | he stands up on the spot with everything on his back |
| Shops, streets, 46 wishes, paper birds | `village` (new) | folk, after nests | the washer-goose moves in; one tub that fits |
| Home as a picture with five faces, drawings, the parade | later | | |

Before any of them starts, its first evening part is seen in Studio and saved. Nobody waits for another part: `home` gives the three doors they need (`Home:Pieces`, `Home.Changed`, `Home:Act`) first.

## 6. Numbers that changed (they replace `NUMBERS.md` 6)

- **Work:** one place, one work, each time. Kitten 20 min, horse 40 min, house 3 h, hill 8 h; from each crate 1, 3, 8, 20 armfuls. Crates (raw goods and stones) fill 1, 2, 5, 12 an hour, for the 2 to 12 hours of the step. Up to four notes, a quarter quicker each. As many places as one likes may stand; the step says how many *work* (2 to 12).
- **Steps 5 to 10** want stones instead of blocks: 67, 109, 160, 234, 334, 510. A stone is three units of stuff.
- **Building:** copies 40 stars and 2 stuff (a toy its own price, a brick 5 stars); bricks are free at horse size. A tower: 12 things or 300 studs. 24 rooms, one *heart* and eight shelf places a room. Undo 20 steps.
- **The giant:** 1 light looks, 3 stands up, 8 walks at 12 studs a second (18 when half of those on board hum).
- **On one server:** four giants on their feet at a time, eight people on a deck, nine shops a home, six riders in one night.
- **Suction Night:** 75 stars a wave, half from the fourth night of a real day on; six stuffs of the land it lies in for each night won the first time; the machine as a toy; reach 130 studs instead of 60 while the quilt is on.

## 7. What must be measured first (each kills or saves a part)

1. **Rooms:** a cottage whose lining faces inward, camera 35 degrees above, on a small phone. If the walls do not simply vanish, a room is a cut to a second place. *(home, day 3)*
2. **The moving ranch:** 300 pieces on one frame, the player running on it, on the weakest phone: under 4 ms. If not, he falls asleep here and wakes up there. *(walk, day 1, nothing else before it)*
3. **Ten touches:** give four bricks to somebody. Whoever does not tickle them ten times will not build a chain of ninety. *(chain, day 1)*
4. **The evening:** does a new player slide Mama up at the oven unasked, and is the cake the first thing they run to in the morning? *(work, day 1)*
5. **The panting thing:** one flat yard, eight finished toys on two ways, Nibs as grey balls in three sizes. Seen on 568 x 320, does one know within a second which thing is out of breath, and does one say "again"? If the yard plays itself or one looks at the light and not at the Muchlings: stop there. *(night, day 1)*
6. **One thumb:** drawing light, changing size and the power, while the left one rides. If people stop riding to draw, riding goes: one stands at the bell. *(night, day 1)*

## 8. The first evening at home (added to the table of `lands/toon.md` 8)

| Min | New |
|---|---|
| 10:00 | after the cottage: a present beside the door. Four bricks with sleepy faces hop out and stand in a row, kitten, horse, and two small ones that look up longingly. The nose of the first twitches. *Tink, tonk*, and they jump up again, backwards |
| 11:00 | the third brick wants three lights, one is free: the cottage lifts a glowing hand. Tap: it shrinks, the lamb looks out, the brick grows. *Tink, tonk, TOCK.* This is where one learns that light is moved |
| 12:00 | the mill makes its first work at once: a pinwheel for the scarf, which turns towards the breathing house |
| 32:00 | on the ride home as a borrowed hill the fourth brick may drink from your hand: ninety seconds for the greatest row of the evening. The paw comes out of the slope and catches it; something laughs, below |
| 36:00 | Mama volunteers at the oven and burns the first bun |
| 40:00 | the lantern: four friends and two steps are eight lights, exactly a hill. Slide Mama up, and the thought above her gets a door. Good night |
| 43:00 | the eye |
| 50:00 (or the next visit) | the bell by the table trembles by itself: the first night, ninety seconds, three tiny waves and the Long Nose, which nobody can lose. In the morning it stands in the yard as a slide with a knot |
| next morning | a cake stands there. It has windows |
