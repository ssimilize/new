# Suction Night (point 7 of the direction)
**In one breath:** you ring the dinner bell, the Baron's Muchlings come up the hill with vacuum cleaners, and everything you ever built makes them laugh until they roll down again. *You have twelve lights. A thing that has just been funny is out of breath; its light is not. So pull it out and pour it where the next ones come.*
Goes with `../DESIGN.md`, `../NUMBERS.md` 6, `../CONTRACTS.md` (big, home, ring, powers, mount). **[S]** = comes out of `night.py`, **[G]** = guess, to be tried first, no mark = decided here. Three words: a **joke** is a thing or monster doing its act to a Muchling; a **laugh** is a joke that worked; a **way** is one of the paths up the hill.
## 1. Why nobody has seen this one
Other tower defence: money buys towers, towers stand, you watch. Here nothing is bought and nothing is ever lost, and **the only thing you do is move**. Five rules carry it:
1. **Light is kept.** All light of the night is in a thing, in a hand, in the air, in a sack or in the Baron's cart. The size of your home *is* the score; there is no health bar and no counter.
2. **The ring's rule.** Bigger wins, a kitten tickles giants. A Muchling as big as a kitten is caught by a **horse** only; a horse falls to a **house or a hill**; a house to a **kitten or a hill**; a hill to a **kitten** only. Same size: he stops for two seconds, polishes it, goes on. Who has fought once in the open world knows it.
3. **The thing is out of breath, the light is not.** After its joke a thing pants: 4, 6, 9, 12 seconds (kitten to hill). While it pants it can be sucked. **This is why light has to move** [S].
4. **No joke is funny twice.** The same act twice running does nothing to the same Muchling; told four times in a short while, it makes the whole crowd say "aaaw" and yawn (one telling is forgotten every twelve seconds). So a home of twenty trampolines is weak and a home of everything is strong [S].
5. **What he sucks, he becomes.** A Muchling with your lights in his sack grows: a horse with two of your lights is a house, and now needs a *kitten*. Every mistake asks a new question instead of taking a heart away. Make him laugh and the sack bursts: the lights fly to you.
Researched, and what we take from it: early calls as a risk one chooses (Kingdom Rush: calling early pays for the seconds saved) → our bell has sizes. One or two new enemies a level, a breather after a hard one (same source) → one new kind a night until night 13. Teach by doing, once, looks explain function (George Fan's talk) → each vacuum looks like what it does. Give a breath between waves, vary the mix (GameAnalytics) → section 7. Endless waves without an end in sight tire people (one forum voice only) → a night has five lanterns that go out one by one. Found no data on what makes people play the fiftieth night of a tower defence; section 7 is our bet [G]. Sources: gamedeveloper.com (Kingdom Rush level design; ten tutorial tips by George Fan), gameanalytics.com/blog (metrics of tower defence), create.roblox.com (UnreliableRemoteEvent), `../../research/wild/08` and `09`.
## 2. The night, step by step
| Phase | Time | What happens |
|---|---|---|
| **The bell** | 0 | Stands by the table. Slide it to a size, touch it: *dong*. **Kitten bell:** a small evening, three waves of any night you have won. **Horse:** your next night. **House:** five nights further on. **Hill:** endless, until the home is a doll's house. |
| **The table is set** | 20 s, or ring again | A dark quilt with sewn stars is pulled over your hill (only yours, by day too). All light of the home rises and hangs over the bell. Twelve lights come down to where they stood last night; the giant under the home tucks the rest under his belly. Move them as you like. |
| **Five waves** | 50 s apart, about 20 s of arrivals each | Five lanterns on the bell's rope; one goes out with each wave. Between waves 5 to 15 s of breath. |
| **The machine** | with wave 5 | A big one that asks for sizes (section 6). It laughs: the Baron's cart tips over and **all light in it rolls home**. |
| **Dawn** | 15 s | Quilt off, cock, everything pops back to where it stood. Whoever helped stands on the photo. Presents (section 9). |

Measured [S]: a won night takes 3.8 to 4.0 minutes between bell and dawn (longest 4.5) plus the table and dawn: **about 4.5 minutes**. A lost one about 2 to 3.
**Awake and asleep.** Awake light: **12 with one rider, 6 more for each guest** (he carries them up the hill in his own lantern): 12, 18, 24, 30, 36, 42. A home with fewer than 12 lights plays with its own; **the giant lends up to 8**. Things as small as kittens are always awake (they cost nothing). A thing bigger than that without awake light sleeps with its eyes shut, *in the size it has*: it stands in the way, looks as you built it, does nothing, cannot be sucked. Toys that are horses for nothing by day need their light at night like everything else. Pour into it and it wakes; slide it down and it is a kitten that tickles.
**Why the cap is the most important number here** [S]: a player who never moves a light wins no night after 30 with 12 lights, but half of all nights up to 200 with 24, and every night with 56. Without the cap an old home plays by itself.
**Your monster** has one light of its own that nobody can suck: kitten or horse at will. Pour home light into it and it is a house or a hill. Bump into a Muchling and the ring's rule decides: one laugh, once in 2.6 seconds. Its power works every 8 seconds as everywhere.
**Losing.** All awake light is in the cart: *shloop*. Everything pops, piece by piece from fence to bell, until the home is a doll's house, and you are a kitten in it with everyone who was there. Baron Most, now as tall as your lamp post, bows; his trousers fall down; he runs. For 60 seconds you live in a doll's house (your own rooms, a table like a coin, the giant's sleeping nose as a mountain). Then the giant sneezes and it all pops back. Nothing is gone, waves that were won are paid. A bell as big as a pea lies in your hand: touch it and the same night starts again.
## 3. The first night, second by second
About minute 50 of the first evening, after the hill has opened its eye. Not at the first try of anything new: pulling, pouring and tickling are known. Three small waves; the machine leaves by itself; [S] even a player who does nothing wins it (100 of 100).
| Second | You see and hear | Your hands |
|---|---|---|
| 0 | The bell by the table trembles by itself. A cough of a vacuum far away. *Dong:* the quilt is pulled over the sky, stars, crickets, all your lights rise and come down again: the boing mushroom is a horse, the teapot a house. The rest closes its eyes. | Touch the bell |
| 10 | **One** Muchling, a Nib as small as a kitten, comes humming up the way, nozzle first, sucking up a daisy. | |
| 14 | He walks onto the mushroom. **Boing.** He flies, laughs with his legs in the air, loses his hat, rolls down the hill like a cheese. | nothing: the yard did it |
| 18 | The mushroom sits down and pants, tongue out, its light bobs above it. 21: two Nibs, as small, **on the other way**, where a slide stands asleep. The light looks at the slide. | Finger on the mushroom, draw to the slide, let go |
| 23 | The light flies across the yard, the slide wakes: pop. Both slide down past their own cart, *wheee*. | You laugh |
| 32 | A Nib as big as a horse. The slide pants. He sucks: *shloop*, one light out of the slide, one out of the teapot, and **he pops into a house**. He is delighted and heavy. | |
| 38 | He carries your light down the hill, step by step, very slowly. A kitten-sized feather beside the way wriggles. | Kitten, bump his foot |
| 42 | He falls over laughing, the sack bursts, lights fly round you. (If not: he falls over the last step, 60 s.) | lights in your hand |
| 50 | The ground hums. **The Long Nose** pushes its hose over the hill's edge, as long as the yard, one freckle glowing, sniffs at your doorstep and sucks the carpet. | Ride along the hose as a kitten, touch the freckle |
| 64 | It giggles, a knot runs down the hose. Second freckle, third. | twice more |
| 80 | **It sneezes everything out:** lights, daisies, three hats, a sock. The cart rolls off without a driver. | |
| 90 | Quilt off, morning. The Long Nose stands in your yard as a toy: a slide with a knot. | |
## 4. A night at home step 4 with two friends (night 22: snow, tail wind; 24 awake lights, five ways)
- **0:00** Three riders at the table. You ring the horse bell. Snow: they come slowly, things grow slowly. Tail wind: gusts carry them forward. 12 of your lights come down, Mira and Tom hang their lanterns on the fence: 6 each, in their colours.
- **0:20** *Wave 106.* Way 1: a Drip under his umbrella and a Tub. Nobody has said anything, everybody took the side where they stood. Tom's lamp post makes the Drip stare until he forgets to fly.
- **1:10** *Wave 107.* Two Nephews with top hats on way 4 and 3, a Doze lies down in front of the gate and snores: whoever comes behind climbs over him. You pull three lights out of the panting whale into the igloo: a door opens, the Doze rolls into bed and laughs in his sleep.
- **2:00** *Wave 108.* Six Dusties on way 3, all horses: only a house helps. Mira has 6 lights: two houses, sneezing tree and dandelion, one after the other. The third time nobody sneezes any more: *aaaw*. You pour your three into the fountain. Dusties like water. Laugh from the fence: wrong thing. Tom comes as a house and just sits down on them.
- **2:50** *Wave 109.* Nephews in a row and Pips between their feet. The big ones need a kitten, the small ones a horse: same way, same moment. A Nib has sucked two lights out of the bed: he is a house now, splits his trousers and does not know where to put his feet. Three kittens run at him.
- **3:40** *Wave 110* and **the Organ**: four pipes, four sizes in turn, one after the other, wherever you like. It plays the note, you play it back: kitten, horse, house, horse. For the house all three pull at once: nobody has three left. Mira empties the dandelion, *plop*, there it is.
- **4:20** The cart tips. Everything rolls home. Photo: three riders, an organ with a knot in a pipe, a Doze still in the igloo. He stays till breakfast.
## 5. The hands
**One gesture: draw a light.** Finger on a thing that glows, and pull: the light sticks to the finger like honey, in a golden bow. Let go...
- **on another thing:** it flies there. It makes the thing one size bigger; stay on it 0.3 s and it is one more (pop, pop). It takes only as much as is needed, the rest stays or goes to your hand.
- **on empty ground or on yourself:** it circles you (up to 8). Slide up on any thing and it pours out of your hand, as by day.
- **from yourself to a thing**, or from a thing onto your own monster: the same.
| Step | Horse (1) | House (3) | Hill (8) |
|---|---|---|---|
| touch and draw | 0.6 s | 0.9 s | 1.2 s |
| flight 0.5 s + 0.12 s a light (your hands are free now) | 0.6 | 0.9 | 1.5 |
| stretch and yawn until it can be funny | 0.5 | 1.0 | 2.2 |
| **until its first joke** | **1.7 s** | **2.8 s** | **4.9 s** |

So the hand is done in under 1.2 s in every case; a hill needs foresight. A good player makes 10 to 13 such moves a minute [S], about one every five seconds: hard but no hammering.
- **Left thumb** steers, right thumb draws; above it the ladder of four sizes and the power. Nothing else is on the glass.
- **Reach:** at night your whole yard (130 studs instead of 60): what you see you can touch. Each awake thing stands in a ring of light at least 44 points wide on the screen, however far away. A line within 30 points of a ring snaps to it; if two are there, to the one that would be funny next.
- **Not to be mixed up with looking around:** from a glowing thing it is always a light, from anywhere else it is the camera. By day sideways-first stays the camera, as `systems/big/Touch` does it now.
- **Camera:** at the bell it rises (45 degrees down, 70 studs behind and above, field of view 60) and looks from you towards the bell, so that at least two ways are in the picture. It turns by itself only when you ride, never while a finger draws. As a kitten it goes down to 25 studs for as long as somebody is within 20 studs, then up again.
- **From behind:** each kind hums in its own key; at the edge of the screen a dust bunny in felt sits where most of them are (one, at most two). Touch it: the camera swings there in 0.4 s.
- **What one reads without words:** panting thing = tongue out, its light bobs above it. Sucked = it gets long towards the nozzle. Yawning crowd = joke is old. A Muchling's body is his size, his sack glows with as many lights as are in it.
- **PC:** the same with the mouse, or F pulls from what the pointer is on, R pours. **Gamepad:** right stick picks a ring, left trigger pulls, right trigger pours.
- **From afar:** a dark quilt over one hill, golden bows shooting about under it, now and then a thing as tall as a tower for ten seconds, laughter up to 260 studs, and small round people rolling down a hill. No other home looks like that.
## 6. The tables
### 6.1 Muchlings (14 kinds; round, in dungarees, each with another vacuum cleaner on the back)
Any kind can come in any size from night 10 on, seldom at first. *Loves* = two laughs at once. *Never* = that act does nothing. "Stops him" is his natural size's answer.
| | Night | Natural size, speed | Wants | How he moves | Stopped by | Loves | Never |
|---|---|---|---|---|---|---|---|
| **Nib** | 1 | horse, 1.0 | the nearest light | walks, looks at everything | house, hill | bounce | hug (pats back) |
| **Pip** | 1 | kitten, 1.0 | light in small things | in rows of five, under hedges | horse | slide | roll (runs between) |
| **Tub** | 2 | house, 1.0 | the largest thing | a bath on his head, sees only his feet | kitten, hill | wet: the bath fills up | spin (too heavy) |
| **Vroom** | 3 | horse, 1.7 | the farthest light | rides his vacuum, straight on, wide bends | house, hill | spin | music (too loud himself) |
| **Snatch** | 4 | kitten, 1.3 | **only hats**, of things, monsters, players; a thing without its hat is out of breath | zigzag, puts them all on | horse | throw | light (hat over his eyes) |
| **Dusty** | 5 | horse, 0.9 | things that are panting; dusts them, they pant longer | dusts all he passes | house, hill | leaf: he sneezes | wet (wrings it out) |
| **Drip** | 6 | kitten, 0.8 | whatever is highest | floats over hedges and roofs under an umbrella | horse | light: a moth | slide (no feet down) |
| **Coat** | 7 | house, 0.9 | the nearest light | three Pips in one coat; one laugh: they fall apart into three kittens | kitten, hill | music: all three dance differently | leaf |
| **Shh** | 8 | horse, 0.8 | light nobody looks at | tiptoes, no hum; seen only in the light of something awake | house, hill | ring: jumps out of his slippers | throw (ducks) |
| **Plug** | 9 | house, 0.7 | sucks from 20 studs away | a cable trails behind him to the fence; a kitten at the plug counts as a laugh | kitten, hill | roll: is wound up | bounce (cable holds him) |
| **Doze** | 10 | house, 0.6 | a bed | lies down in the way for 6 s, others climb over | kitten, hill | room: at last a bed | ring (sleeps through it) |
| **Stamp** | 11 | horse, 1.4 | light in sacks: sends it to the cart by parcel, twice as fast | trots from one Muchling to the next | house, hill | slide: parcels everywhere | room (never stays) |
| **Nephew** | 12 | house, 1.0 | to be important; with his whistle all within 20 studs walk a quarter faster | struts, top hat, little steps | kitten, hill | hug: nobody ever did | slide (beneath him) |
| **Same** | 13 | takes the size of whatever last touched him | what you filled last | mimics you | anything but the last size | the second *different* act | none |

Laughs needed until he rolls away: kitten 1, horse 1, house 2, hill 3 (two different acts at least). Speed in studs a second by size: 6.5, 5.0, 3.6, 2.2. He sucks a light in 1.8 s, kittens carry one thing's light, the others two or more; full, he turns round and walks 1.2 times as fast.
### 6.2 Machines (ten; one ends each night)
It takes one light every 10 s while its wish is open; **after four it is full, burps and rolls home**: nobody is stuck. "Asks" = what must be awake and in breath at the same moment; each wish 14 s.
| | From night | What it is | The puzzle of sizes | The toy it leaves |
|---|---|---|---|---|
| **The Long Nose** | 1 | a hose as long as the yard, body as tall as a hill behind the edge | three freckles, one after the other: **a kitten must tickle each**; the freckles are at three ways | slide with a knot |
| **Box in the Box** | 3 | a vacuum as big as a hill; laughing it opens, in it a house, in that a horse, a kitten | kitten, kitten, then house on the horse, then horse on the kitten: grow as it shrinks | nesting boxes to hide in, four sizes |
| **The Wash** | 6 | a car wash on legs rolls over the yard; what is under its brushes gets a size smaller | **two houses at once**, left and right: it gets stuck; then a kitten at the button | brushes that tickle whoever walks through |
| **The Stork** | 9 | a sack as big as a house on four thin legs as tall as a hill | **four horses at once**, one at each foot: it does not know which leg to lift; then a kitten under the wing | swing on four legs |
| **The Fan** | 12 | a propeller like a mill; blows away everything smaller than a house | **a hill to stand in the wind** (8 of 12 lights) and behind it a kitten that pulls the plug | wind that lifts you, four strengths |
| **The Scales** | 15 | two pans as big as ponds | **the same on both sides:** two horses, then two houses, on two different ways | seesaw that weighs monsters |
| **The Organ** | 18 | vacuum pipes in four lengths | plays a tune of sizes, you answer in turn: kitten, horse, house, horse; later longer | organ, each pipe a size |
| **The Mirror** | 21 | a cupboard with a mirror; is as big as your biggest awake thing | **make yourself small:** when nothing is bigger than a horse it is one too; a kitten first, then a horse on it | mirror that shows you in another size |
| **The Plughole** | 24 | a whirl in the middle of the yard; everything slowly slides towards it | **the plug must fit exactly: a house**, twice (the first one is spat out) | round pond with a whirl |
| **The Baron's Bath** | 27, then every tenth | he himself, tiny, in a bath with nozzles on all sides, as big as a hill | kitten, horse, house, and at last **kitten, horse and house at the same moment**. Then he wants a towel | his bath: a boat on the grass |

From night 31 on each machine adds one wish, drawn by the night. After the story the Baron lives next door and *asks* whether he may come: same machine, he wears slippers, brings cake.
### 6.3 What a thing does (its act), in four sizes
By size, as with powers: **kitten** one Muchling within 6 studs, **horse** three in a line of 10, **house** six within 17, the next way too, **hill** everybody on all ways. A second number: what it does besides the laugh.
| Act | Besides | Kitten | Horse | House | Hill |
|---|---|---|---|---|---|
| **bounce** | 7 back | flips one off his feet | trampoline, three hop on the spot | everyone hops in time | the whole lawn throws them to the fence |
| **slide** | 10 back, one fewer | a banana skin | three on their bottoms | a slide from the gate to the cart | the hill itself is a slide |
| **wet** | slow 6 s | squirts into an ear | shower, boots full | a pool in the way; they learn to swim | a lake with a boat; they row home |
| **roll** | 4 back, one more | under his foot | ninepins | a ball as big as a house picks them up as it rolls | rolls once round the yard |
| **ring** | stand 1.5 s | "boo" | three jump out of their boots | all cover their ears, sacks fall | the clock of the land strikes; all salute |
| **throw** | 14 back, two fewer | flicks a hat off | shoots one over the hedge | six fly in an arc | they land in the cart |
| **light** | stare 1 s, far | a firefly on his nose | he follows the ray in a circle | shadow theatre: they are afraid of their own rabbit | day breaks, they say goodnight |
| **room** | keeps 6 s, one fewer | head stuck in a doll's house | sits down in it | a door, six in, one bed | they move in, look for the bathroom |
| **music** | dance 2.5 s, one more | one hums along | three in step | polonaise | the whole hill dances, the giant's foot too |
| **spin** | 3 back, 2 s dizzy | a top | three on a carousel | walk off the wrong way | the yard turns, they get off at the fence |
| **leaf** | 5 back, slow 2 s, one more | tickles a foot | sneezing in a row | a hedge of tendrils that tickles | autumn: all under a heap of leaves |
| **hug** | holds 4 s, one fewer | a pat | food for three | nobody wants to leave | the giant's hand strokes them all |
| *plain* (no act) | stops 1 s, **no laugh** | trips one | stumble | a wall to polish | a wall |

**Which thing has which act** (all 121; the 1,400 things of the lands follow `systems/home` Kinds: house→room, bounce, ring, leaf, beast→hug, wet, spin, plain):
**bounce:** toon_bouncer jelly_pudding jelly_arch plush_tomato foil_dog painted_palette fluff_pit moon_float spring_pond · **slide:** toon_slide jelly_slime clay_snail painted_puddles film_bananas · **wet:** toon_fountain jelly_whale clay_mud foil_river painted_falls painted_wall film_cloud fluff_cocoa fluff_mammoth lantern_boats spring_cloud · **roll:** toon_snail jelly_gumball plush_yarn painted_can film_train fluff_bowling fluff_snowman moon_rover spring_snail · **ring:** toon_box toon_gong clay_totem plush_clock foil_striker film_plunger moon_craters moon_echo moon_dish moon_helmets · **throw:** toon_swing toon_cannon jelly_soda jelly_clam clay_thumb clay_volcano clay_rocker foil_popper foil_lift painted_swing painted_tube fluff_yeti moon_rocket moon_ufo · **light:** plush_theatre foil_mirror foil_rockets painted_easel painted_frame painted_chameleon film_camera film_spot film_lamp moon_scope lantern_tree lantern_lighthouse · **room:** jelly_aqua plush_bed plush_tunnel plush_fort plush_hammock plush_zip film_clapper fluff_globe fluff_igloo moon_cheese moon_catcher lantern_hammock · **music:** toon_piano jelly_choir jelly_xylo clay_drums clay_harp plush_music foil_dance foil_drummer film_pianola film_gramophone fluff_aurora lantern_parade · **spin:** toon_sign jelly_carousel clay_wheel foil_ferris painted_swirl film_door moon_orbit toon_hole · **leaf:** toon_tree clay_worms painted_sunflowers fluff_dryer fluff_dandelion spring_bee spring_cherry · **hug:** toon_bowl jelly_octo clay_kiln clay_copy plush_roo plush_chair foil_robot foil_popcorn film_director fluff_sheep lantern_stove spring_mole
### 6.4 The twelve powers as a post
A monster that lives here and does not ride stands where it likes to laze (or where you set it) and is a thing like any other: size from awake light, joke by its power, breath a quarter longer. One laugh each, comet two. Powers help what stands *near* them, so where they stand is the second question of building.
| Power | Kitten | Horse | House | Hill |
|---|---|---|---|---|
| **Bolt** | wakes its neighbour: breath back in 2 s | the same for a row; hair on end | all things around | the whole yard is in breath once |
| **Updraft** | lifts a hat | three hang in the air for 3 s | a way is blown back 6 studs | all float down on umbrellas they did not have |
| **Copycat** | tells the last joke of its neighbour again, it counts as new | a row | all around tell it again | the last hill's joke again |
| **Comet** | a hot seat: hop | three run with smoking trousers | warm floor, all dance (2 laughs) | the sky falls, very slowly, everybody watches (2 laughs) |
| **Bubble** | a light in a bubble: cannot be sucked for 6 s | three things safe | six things safe; Muchlings in bubbles bump about | the home under one bubble |
| **Float** | one paddles in the air 4 s | three | six; and light flies twice as fast past it | nobody touches the ground |
| **Black hole** | pulls one light out of a sack | three sacks | all sacks around | the cart rolls back up the hill a little: 4 lights |
| **Slam** | squashes one flat: one size smaller | caps three at horse | caps six at horse | everybody is a horse at most |
| **Lasso** | pulls one back 22 studs by the braces | three on a string | ties six together: one laughs, all laugh | the whole wave starts again at the fence |
| **Slow cloud** | rains on one, 7 s at half speed | three | six, puddles stay | rain on the whole hill, all open umbrellas |
| **Bloom** | a flower gives a thing its breath back | a row of things | everything around | spring: the whole yard, once |
| **Echo** | the last joke once more, from the bushes | on three | on six | the valley laughs; all laugh along |

Two monsters whose powers make one of the twelve finished duets, awake within 16 studs of each other: every third joke is the duet (its show exists) and counts two laughs.
## 7. How nights are made: wave 1 to 1,000
One number: **wave w**. Night n is waves 5n-4 to 5n; 1,000 waves are 200 nights; the same number is the same night for everybody (seed = night), so two friends can say "how did you do 37?".
1. **How many:** points = (2.6 + 1.5 x log2(1 + w/5)) x (0.7, 0.8, 0.9, 1.0, 1.1 for the five waves) x (1 + 0.5 for each guest) x what the traits say. A kitten costs 0.55, horse 1, house 1.4. Wave 1: 2 to 4 heads; wave 250: about 12; 1,000: about 16; six players: 40, never more at once.
2. **How many ways:** night 1 one or two, night 2 two, to night 12 three, to 50 four, then five; one more for every second guest; at most 6. 
3. **Who:** two kinds a wave, three from night 8, four from night 25. A new kind is always in the wave of the night in which it is new.
4. **Which size:** natural; with a chance of w/300 (60 % at most) any other.
5. **Form:** *row* (one way), *pair* (two at once), *feint* (small ones left, 8 s later the big ones on the opposite side), *crowd* (everywhere), *ladder* (way after way), *late* (every fourth somewhere else).
6. **Speed** grows by w/900, by half at most. That is all that grows: no more life, no armour. Later nights ask *more different things at once*.
7. **Traits:** none to night 4, one to 14, two to 49, then three.
**23 traits, and the plain night.** *Simulated:* the first nine; the other fourteen are rules on paper [G]. In brackets: share of Muchlings, so that a hard trait is fair.
| Trait: rule. *What it changes for you* | |
|---|---|
| **fog** seen only 7 s ahead (1.0). *ears; lamps and ringing things* | **wedding** they come in pairs; both must laugh within 3 s. *two answers at once* |
| **snow** they 25 % slower, things breathe 30 % and grow 50 % longer (0.7). *few big moves, early* | **hat thief** a Snatch who cannot be caught as long as he has fewer than seven hats. *let him, then all seven at once* |
| **no moon** reach of all jokes -20 %, seen 10 s ahead (1.0). *where things stand* | **backwards** they come out of your cellar and walk outward. *the last things are the first* |
| **all kittens** (1.2). *twelve horses instead of anything big* | **silent night** nobody hums, music and ringing wake the giant: his snore pushes all back once. *eyes* |
| **riding boots** all are horses (0.6). *only houses help: four times three lights* | **ball night** jokes on the beat (2.4 s) count double. *when, not only where* |
| **tail wind** a third faster (0.9). *what pushes back* | **leapfrog** every 20 s all Muchlings change size, a drum before. *the ring with forty* |
| **sleepy yard** breath half as long again (1.0). *light must move all the time* | **heavy light** light flies at half speed. *whoever stands near helps* |
| **back door** two more ways (1.0). *you ride* | **loose light** a filled thing leaks one size every 12 s, back to your hand. *always pouring* |
| **tough crowd** everybody one laugh more (0.6). *two different acts side by side* | **small fry** nothing can be bigger than a house. *no way out by a hill* |
| **rain** *wet* and *leaf* reach twice as far, *light* and *throw* half. *another half of your things* | **swapped** at each wave the things swap acts in a ring; their colour shows it. *look at your own home anew* |
| **full moon** shadows three sizes too big run ahead of them. *look at feet, not at shadows* | **birthday** all want only the cake on the table: it holds four of your lights and cannot move. *one point, all sides* |
| **giants only** nobody but houses, a third as many. *a night of kittens, 0 lights: where is all your Big? In your own monster* |  |

Not together: all kittens / riding boots / giants only / leapfrog; heavy / loose light; back door / backwards; fog / full moon. That leaves more than 1,500 sets of three, times six forms, times casts of 14, before your own home.
**Night 5** (one trait: riding boots; four or five Dusties and Snatches a wave, Box in the Box) asks: *do I have a house where they come?* **Night 50** (fog, all kittens, tail wind; ten to sixteen a wave, four ways, the Organ) asks: *twelve horses: which way first, and with which ears?*
**The ground your home lies on** (home that walks: choose the land, choose the night):
| Land | What the ground does to them | Good there | You bring home |
|---|---|---|---|
| Toon | run on in the air for 2 s when pushed over an edge, look down, wave | throw, bounce | ink |
| Jelly | bounce back half of every push, but hop twice after each landing: one more act counts | anything after bounce | jelly |
| Clay | leave tracks: a way walked by ten is a quarter faster, one danced on is slower | music, room; change ways | clay |
| Plush | climb over hedges, walls and houses | nothing blocks: hug, roll | plush |
| Foil | some glide in over the fence and land in the middle | light, ring, posts by the bell | foil |
| Painted | everyone leaves a trail; whoever steps in it slips on along it, you too | slide, spin | paint |
| Film | every 30 s the last 5 s of the crowd run again as grey ghosts, worth nothing, looking real | light shows who is real | film |
| Fluff | noticed only within a quarter of the distance, everything muffled | ring, leaf, lamps | fluff |
| Moon | jump three times as high and fall slowly; a push goes three times as far | throw; little touches | moon |
## 8. The home as a field
- **Ways follow what you built.** At the bell each way is laid from the fence to the bell round everything that is a horse or bigger; paths and flower beds draw it (they like walking on paths, 40 % cheaper). So a pretty path past your best jokes is the best plan and also what one would build anyway.
- **By size:** a hedge is a wall to kitten and horse, a step for a house. A gap for mice lets Pips through and nobody else. A hill thing is a pillar: everybody goes round, six at a time stop to stare up.
- **"Ooh!"** Each *kind* of thing a Muchling sees for the first time stops him for one second, three times each at most. Twenty different things beat twenty equal ones; beauty and variety are the same here.
- **Neighbours of different acts** within 16 studs are a pair: who needs two laughs gets them. Two of the same act side by side share their breath.
- **Height:** on a mound thrown and rolling things go half as far again. **Rooms** joined by passages (point 2) let them in at one door and out at the other: choose where.
- **Never closed:** if everything is walled in, they knock politely, the hedge bows and opens. Nobody can win by a wall.
- **Nobody has to build for it:** in the simulation things stand at random, and with eight things a way a good player wins 81 of 100 nights from 15 to 24; with fourteen also 81; with only four about 65 [S]. No building at night; nothing one builds is ever broken.
## 9. What one gets (always certain)
| When | What |
|---|---|
| each wave past | about 90 stars a minute as everywhere: **75 a wave**, 375 for a whole night; a kitten bell half; 15 waves of a real day full, the next 15 half, then toys and fun only, and a wave pays only who moved a light during it (`NUMBERS.md` 17.4) |
| each night won for the first time | 6 stuffs of the land it lies in, 1 thread of the bell |
| each machine beaten for the first time | **the machine itself as a toy**, works in four sizes, also at night (acts: slide, room, leaf, throw, leaf, bounce, music, light, wet, wet) |
| each kind, after 10 / 25 / 60 laughs | his hat for you and your monsters / his plan: a thing for the yard (his vacuum as flower pot, umbrella, bath, coat stand ...) / **one of him hangs his vacuum on a nail and moves into the village under the doorstep**; he sweeps, waves, comes to the fence at night and tells the others where it is funny |
| nights 10, 20 ... 200 | a bead on the bell's rope, in the colours of its traits. Touch a bead: that night again |
| lost | everything for the waves that were past, the photo of the doll's house |

**Records that do not hurt:** the rope hangs at your gate, only you and your guests see it, no list, no place. Friends who both hold a night have the same bead: put side by side they glow. For the hill bell a chalk mark at the door post: *this far*, with the faces of those who were there. Everybody gets the machine, even the one who came at the last minute.
## 10. Others, little homes, great homes
- **Joining:** ride through the fence and you are in, at the next breath. No invitation: the dark quilt is the invitation. You bring 6 lights in a lantern in your colour; only you pull them out of what you filled (else six people pull at each other's sleeves [S]; shrinking somebody's thing is allowed: her light flies to her). Leave, and your light goes with you. The owner can shut the gate (small lock at the bell). Six at most; more stand at the fence and may tickle as kittens.
- **One to six:** heads +50 % for each guest, one way more for every second, machines ask the same. Won of 100 from night 50 to 105: alone about 78, two 85, six 95 by the same habits [S]: together is a little easier, on purpose.
- **A small new home** (8 lights, 4 things a way), played well, wins 72 of 100 at nights 3 to 5 and about 40 from 6 to 24 [S]; with 8 things a way 67. By then it has its 12 lights (step 3).
- **An old home** has the same 12. What it has more of is choice of acts, and that is worth little beyond eight things a way [S]. A newcomer who visits brings as much light as a veteran.
- **Absent:** no bell, no night. The Baron never comes by himself.
## 11. Played through: `python night.py` (41 s, no packages; `night.py 37` shows a night)
Four players with the *same* yard, the same riding and bumping. **Never** moves no light. **Mash** moves one every second, anywhere. **Late** reacts 2.6 s late, sees 5 s ahead, errs in a third. **Well** moves every 1.5 s if it is worth it, sees as far as the trait lets, errs in 8 %. Won of 100 / share of the light still at home (20 nights a cell: +-10):
| Night | 1-2 | 3-5 | 6-12 | 15-24 | 30-42 | 50-65 | 90-105 | 150-200 |
|---|---|---|---|---|---|---|---|---|
| never | 100/87 | 67/23 | 40/15 | 25/13 | **0/0** | 0/0 | 5/2 | 0/0 |
| mash | 100/72 | 73/32 | 45/16 | 25/10 | 15/2 | 0/0 | 0/0 | 5/3 |
| late | 100/82 | 100/68 | 85/65 | 50/29 | 65/42 | 55/30 | 35/15 | 40/25 |
| **well** | 100/100 | 100/80 | 90/67 | 85/54 | 65/30 | **85/44** | 70/41 | 40/18 |
| *well, moves a minute* | 3 | 8 | 10 | 10 | 13 | 12 | 11 | 12 |

- **Moving light is what wins.** Without it the road ends between night 12 and 24. Moving it *anywhere* is no better than not at all: watching wins, not tapping.
- **Endless from wave 1**, waves until the doll's house (median): never 11, mash 12, late 38, well 47.
- **More light, nobody moving** (won 30-42 / 50-65 / 150-200): 12 lights 0/0/0, 24: 70/100/50, 56: 100/100/100. Hence the cap.
- **No act is enough:** a yard of one act only, played well, nights 15-24: 6 to 50 of 100 won (wet 6, throw 12, roll 12, bounce 19 ... spin 38, room 50); mixed: **81**.
- **No power is best:** six monsters of the same power win 35 to 45 of 100 at nights 30 to 42, whichever it is (five of them again over 60 nights: 47 to 60); six different ones **65 to 68**. But a yard with six more things instead of monsters is as good (70): see 14.4.
- **No size is best:** at a plain night 57 % of laughs come from kittens, 11 horse, 14 house, 19 hill; with all kittens 98 % from horses; with riding boots 58 % house, 28 % hill. Which three acts were funniest is another list in every trait.
- **Group:** two players 18 lights: well 100, 100, 100, 100, 70, 70, 100, 20; six players 42 lights: 100, 100, 100, 100, 60, 90, 100, 20. In groups *late* does as well, and at the far end better (50 and 100 at nights 150 to 200): my quick player pulls too much there. A real doubt about large groups, see 14.4.
- Found on the way and changed: without old jokes a yard of one act was as good as any; without the "after four it is full" a machine never went home; with a common pot of light six players were worse than two.
**What it leaves out:** the two seconds of "same size", ways are lines, machines are lists of sizes, "Ooh", duets and the ground of the lands are missing, the effects of powers on neighbours are rough. It proves the *shape*, not the numbers.
## 12. Ten minutes, ten hours, a hundred
- **First ten minutes:** the night of section 3, then "again!": night 2 brings the Tub. Somebody who stops has a slide with a knot in the yard.
- **Hour 10:** night 20 or so, home step 5, all 14 kinds met, four machines as toys. One moves the igloo to the bend because Dozes come there. Rings the bell in Jelly Lagoon because jelly is wanted.
- **Hour 100:** night 90 with two friends, fog and wedding and swapped; seven retired Muchlings live under the doorstep; on Saturday six of them try the hill bell. A stranger comes in at wave 3 with a lantern.
- **The laziest trick:** ring the kitten bell and do nothing. Wins (nights 1 to 5) and pays half, three times a day; nothing else comes of it: 190 stars for four minutes, less than walking. **The second:** all light in one hill by the bell. Every 12 seconds one joke, the second time nobody laughs, horses arrive between. **The third:** eight kittens on every way, no light needed: stops houses and giants, and not one horse.
## 13. Machine room
**Owner of truth: the server.** A new system `night` (folder of its own; needs big, home, friends, powers, mount, bag; `home`'s save is only read). A night is a *copy*: sizes at night live in a purse `night`, nothing is written to `home`. Whoever crashes finds the home as it was.
- **A Muchling is 8 numbers on the server** (kind, size, way, place on the way, till when held or slow, laughs left, last act, sack), stepped 4 times a second along a line. No physics, no path search at run time. 40 heads at all 20 homes at once: 3,200 steps a second.
- **Ways:** at the bell one field on a 2-stud grid (62 x 62 = 3,844 cells) for small, one for large; at most 6 lines of 24 points. Again only when a thing passes the size of a horse, once a second at most, spread over frames.
- **Phones draw it:** `born { id, kind+size, way, at, seed }` 7 bytes, `turn { id, what, place, at }` 6 bytes; between two messages the phone walks him along the same line. Bundled 5 times a second. 40 heads, one event each in 2 s: **about 0.3 KB/s**; births, laughs and lights reliable, corrections every 3 s unreliable (one packet, far under the documented 900 bytes).
- **Who gets what:** within 260 studs everything. All others: quilt on or off, wave, sizes of the five largest things, every 2 s: 10 bytes. Two nights in full detail on a phone at most (the nearest).
- **Bodies:** one rig for all (`systems/folk` World/Body), 9 parts and a hat, vacuum as one mesh; beyond 90 studs 3 parts; beyond 260 none. 40 bodies: 400 parts, pooled. Things: only their size changes, their pictures exist. Budget: **2.5 MB, 700 instances**, 1.5 ms a frame on the weakest phone [G]. At most 12 laughing at once with sound.
- **Cheats:** `Draw { from, to, size }` 6/s: the server knows whose light is where, reach 130, one hand at a time (0.25 s), flight and growing by its clock. Jokes, laughs, sucks: only the server. `Bump { id }`: only from where `mount` has you, 14 studs, once in 2.6 s. A forged message gains nothing but a "no". Waves come from the number, but the phone hears of each head only when it is born: who computes them ahead knows what every friend who has played the night knows.
- **Save** (under 0.3 KB): `{ best, set = { [slot] = size } (12 at most), laughs = { [kind] = n }, toys, beads, mark, day, count }`.
- **What others must add:** big: a purse `night` for `h_` things, `Big:Pour(player, from, to, size)` as one step, reach 130 during a night; Touch: let go on another thing. home: `Home:Hush(owner, on)`: no building, no visitors for the length of a night. powers: a rule for casting inside a night. work goes on as if nothing happened. hud: two marks for the dust bunnies.
**Order of building.** *Day 1:* one flat yard, eight finished toys on two ways, grey Nibs as balls in three sizes, draw a light, breath, laughs, sack, cart. **Playable; the only question: does one say "again"?** Try it on a phone with children before anything else. *Days 2 to 3:* bell, quilt, table, five waves, Pip, Tub, Vroom, Long Nose, doll's house. *Week 1:* server, friends with lanterns, first night of section 3, presents. *Week 2:* fourteen kinds, twelve powers as posts, five machines, ten traits. *Week 3:* the other machines and traits, nine grounds, beads, retired Muchlings. Stop after day 1 if players let the yard do it, or if they look at the thing they pull from instead of at the Muchlings.
## 14. The five weakest points
1. **Too much for one right thumb.** Draw, ladder, power, while the left one steers. If children stop riding in order to draw, riding goes (you stand by the bell and the camera moves), not drawing.
2. **Breath has to be seen.** The whole game hangs on "this one pants, its light is free". On 568 x 320 with twenty things in the dark that is a dot. If day 1 does not show it, the light itself must jump up and call.
3. **Nights are uneven.** Two or three traits together swing by 40 points (well: 65 at 30 to 42, 85 at 50 to 65). The generator needs a table of measured nights, or a second try must be so quick that nobody minds.
4. **Some of it does not earn its place yet:** 57 % of all laughs come from kittens and cost no light (they should reach less, or sleep too); monsters as posts are worth no more than things [S], so their powers must do more for neighbours; and in a group calm is as good as clever or better: with six pairs of hands there is not enough to decide.
5. **It steps beside the home one built.** For four minutes one's own home is a field, most of it asleep. Whoever builds for beauty may never ring. That must stay all right: nothing in the home may need a night.
