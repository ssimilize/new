# More to do: the activities that were only on paper (lead, 25 Dec 2026)

`previews/reports/activities.md` counted: of the sixty things in `ACTIVITIES.md` 21 play, 13 are half there, 26 are paper. The owner asked for "a game
where players never run out of activitys". This page says which ones are built now, how they play, and how several builders work side by side.
Where it differs from `ACTIVITIES.md`, this page is right.

**What was missing most:** things played *with and against other players*, things that are *large and seen from afar*, and *news after the second week*.

| System | Rows | In one line | Opens (`content/Opening.luau`, days after release) |
|---|---|---|---|
| `plays` | 24 25 30 31 | short rounds on a lawn for two to twelve, all with equal lights | 0 |
| `care` | 27 28 45 | one sleeping giant a land needs a bath, a thorn out of its paw, or breakfast | 3 |
| `raft` | 43 | a hill swims on its back through the lagoon and you live on its belly | 10 |
| `train` | 46 | Baron Most's suction train carries off the Big of a village | 17 |
| `warm` | 50 | the whole server warms one small kitten until she is taller than the clouds | 24 |
| `kites` | 33 | your own monster is the kite, and its size is how it flies | 31 |
| `dusk` | 40 | four more giants beside the king, each with wishes of its own | every second week |
| `tasks` (its own lane) | 5 10 36, 19 23 | snore organ, wrong-size picture, machine doctor; sumo and hide and seek between players | 0 |

**The clocks (D169, final numbers; proof `core/tests/Clock.spec`, table `previews/reports/clock.md`).** No clock of ours goes a whole number of times into a real
day, or whoever always plays at the same time sees the same for ever. Everything counts from unix 0, and everything is counted in gongs:

| | Seconds | Begins at | In words |
|---|---|---|---|
| day of the land, `Lands.DAY` | 1425 | n * 1425 | sixty of them are a quarter of an hour short of a real day |
| gong | 1140 | n * 1140 | 19 minutes |
| wonder, `Wonders.HOUR`, `FIRST` | 3420 | n * 3420 + 540 | after every third gong |
| giant at dusk, care, breeze of the kites | 4275, 1425, 1425 | their hour of the land: `Lands.DAY`, never a number | sunset, sunrise |
| `plays`, one land | 684 | n * 684, the next land 228 later | 11 minutes and a half; somewhere every four |
| `train` | 5700 | n * 5700 + 540 | after every fifth gong; `EVERY = 5700, FIRST = 540` |
| `warm` | 6840 | n * 6840 | every sixth gong; `EVERY = 6840`, `STAR = Lands.DAY` |

"Until the next sunrise" and "a game day" ask `Firsts.sun` and `Lands.DAY`; no plain 1440 anywhere, in specs neither.

## 1. Rules for every builder of this page

**Fun first**
1. The question is always *who should be big now?* If a step could be done in any size, it is the wrong step.
2. Nobody reads. From 300 studs one sees that something is going on, from 60 studs what it wants (a print on the ground in the size that is asked,
   a picture in a bubble, somebody who shows it). No list, no window, no button "join": **who steps in is in, who walks away is out.**
3. Somebody alone can always play it: folk fill the empty places (`systems/folk`, how `Cups` does it), a friend set down counts as a pair of hands.
4. A mistake is funny and costs seconds, never stars. Nobody waits longer than 20 seconds without something for the hands.
5. **No second name for a thing we have.** Pulling on a beat (cork, turnip, zip, rope, cords), creeping up and growing (boo, hat thief), standing on a
   mark (bridge, scales, trail) are there already. Each of your steps is a new gesture with size, or it is short.
6. It ends with a picture one wants to show to a friend, and something of it stays in the world for the rest of the game day.

**Made like this**
7. One folder `systems/<id>` (`yard system new --help`; example of a system in this style: `systems/chords`). Wiring: `lune run scripts/project`, your name in
   `ONLY.wild` of `content/Release.luau`, one row in `content/Opening.luau`, one in `content/Firsts.luau` (its nightcap), actions, events and topics in
   `src/shared/Contract.luau`. Shared files (`content/*.luau`): edit and commit in the same minute, several of you do it. Run `core/tests/WildBoot` and
   `core/tests/Firsts` before you commit wiring: the place in Studio is built from HEAD, and HEAD always starts.
8. Rules are pure and in `src/shared`, with a seed. The server decides: a position from `Mount:Where`, a size from `Big:Size`; the client never says "done".
   Equal lights with `Big:Play(player, n, "<id>")`, and *every* way out ends it (walks off, falls, goes home, sleeps, leaves the game, server closes).
   Whoever is taken out of her own hands: `Mount:Take`, whose answer can be no.
9. **Light on the player's machine.** Our code is a third over its budget. `src/client/init.luau` holds the sign seen from afar and nothing else (at most 6 KB); the
   rest is required only when she is within 500 studs, and taken down 60 seconds after she is 700 away. At most 150 instances and 40,000 triangles
   near by. Shapes from the kits that are there (`systems/land/src/shared/Kit`, `packages/Shape`, `packages/Fx`), in the stuff of the land it stands in; things
   that repeat come out of a Pool.
10. The look: `systems/decor/LOOK.md`. Rich colours, a face on whatever is alive, a line around it in Toon, stitches in Plush, gloss in Jelly; own designs only.
    Faces never clip. Where one walks the ink line has no thickness (`below = 1`), and a camera beside something as large as a hill stands clear of it.
11. Pays: 130 stars a minute of play (`NUMBERS.md` 22 H; it said 90, and then nobody in the simulation ever chose one of the six), full once a game day (`Lands.DAY`) for each place, afterwards for fun; no light, no egg and no friend beyond what your
    row in this page says (`NUMBERS.md` 17 and 22). Through `Bag`, never twice (cheats: `previews/reports/cheats.md`).
12. Between people: `design/wild/PEOPLE.md`. Whoever has hidden somebody is not shown her name or face, and nobody is ever chosen out by another player.
13. Ground: read `design/wild/lands/TAKEN.md`, find a free flat place (`tools/flat`, `Land:Spots`, the `clear` rows of `systems/land/src/shared/Pages.luau`), write your line
    there and commit it before you build. Giants, wonders and gongs keep a time of their own: ask `Hills:Claim(from, long, "<id>")` for anything the whole server comes to: one booking for each name, asked as often as you like, `long` 0 gives it back.

**Proved like this**
14. Pure spec; server spec with one, two and twenty players, with somebody who leaves in the middle and the laziest cheat; client spec on a phone (568 x 320)
    that plays it to its end with the real client (example: `systems/tasks/tests/phone_run.spec.luau`). One spec alone: `timeout 110 lune run scripts/runtime/worker -- <file>`.
15. Then pictures: `python tools/line.py <id> + shot <id>` and once `python tools/line.py <id>` in the background. Look at them at phone size: sign from afar,
    the middle of it, the feast. **You are done when you would show them to a friend, not when the specs are green.** Mend what looks plain, stiff or
    unclear; ask yourself what a child of eight sees in the first two seconds.
16. The PC is short of memory: one program at a time besides your line; exit code 75 means "again later". Commit each piece as soon as it runs.

## 2. `plays`: rounds on the lawn

A round lawn with a soft rim in the middle of each open land, 140 studs wide. In its middle stands what is played next, as large as a house: a lantern that sniffles,
two shoes, a spoon as tall as a tree, a flag at four heights. Every 684 seconds a land, shifted by 228, so that somewhere it begins every four minutes. For the last
minute the thing hops and calls. A light runs once around the rim: **whoever stands on the lawn then is in.** Three rounds of 40 to 60 seconds, 8 seconds between them;
folk fill up to four (football: to six). When it is over and two or more stay standing, it begins again after 20 seconds, for fun.
Everybody who stayed to the end is paid the same; the best wear a ribbon of the game in their monster's fur until the next sunrise.

- **Hot Big (first).** All are kittens without a light. A ball of light sits on somebody's head. Whoever has it grows a size every four seconds and scores
  1, 2, 4, 8 a second, and is slower with each size. Touch the holder and it is yours: they pop back to a kitten and are safe for 1.5 seconds. The ball's breath is hidden,
  9 to 21 seconds; in the last 1.5 its ears fold back and everybody sees it. Then it sneezes: the holder flies in a high arc to a cushion on the rim, and what this
  one hold had scored is gone. So early everybody chases it, late everybody runs from it. Folk: a greedy one, a timid one, one who always follows you.
- **Sock football.** Two shoes, a rolled sock, eight lights for each team in one common hand: whoever grows takes from it. Running into the ball kicks it, harder the
  larger one is. The ball has a size, too: slide it. As large as a hill it does not go into a shoe and sits on it like a hat; as small as a kitten it slips past everybody.
  To three goals.
- **The floor is soup.** All together. The soup rises in four steps. Things float in it that carry you while they are large enough. Whoever gives her lights lifts
  somebody else: a tower of a hill, a house on its head, a horse on that, and the smallest reaches the ladle. Everybody whom the ladle carries counts. Eight soups.
- **Relay of lights.** Four laps, each for another size (through the grass, over the hurdles, a gap to lie across, a parcel to throw), and the baton is the Big itself:
  it goes over while both are running. Two teams, or one against its own best time.

## 3. `care`: looking after giants

One of the sleeping Hills of each open land has a need for this game day (seed: land and day; never the one the next gong wakes, never one that is awake). One sees it from 400 studs.

- **Bath.** Brown prints lead out of the mud, flies as large as sparrows, brown spots in the fur. Kittens are the sponges: where they run over a spot, foam grows. A horse that has been in the
  water is dripping wet and brings it up the back: foam slides away. A house beside the tub drinks and blows an arc of water. One spot is ticklish: whoever rubs it before
  the others gets everybody shaken off like drops from a dog, laughing, on soap, down the back. Under every third spot lies something lost: a hat, a seed, once a real day a stowaway.
  Clean: it turns over with a sigh, shines until sunrise, and butterflies are where the flies were.
- **Thorn.** Its breath stumbles, one paw twitches, and something sticks in it: an umbrella, a flagpole, a key of Baron Most; the owner stands there with a long face. Up from the toe through the
  fur: the ears fold back a second before it twitches; a kitten is safe between the hairs, a horse slides down, a house wakes it. **Nothing is pulled:** you creep into the gap
  between thorn and paw and grow while it breathes out: horse, house, and with a friend's lights a hill; each time it slides out a piece. It flies up and comes down open, with you hanging on it.
  Thanks: it lifts you on its paw to its eye, and throws you gently where you look (`Mount:Lend`).
- **Breakfast.** Thunder from its belly, a tongue over its lips, beside its nose a pan as wide as a pond on glowing mushrooms. Its steam shows three things. Berries come in on
  the backs of kittens, the egg is rolled in by a horse, on the sack of flour one jumps as a house. Then everybody pours lights into the dough until it is as wide as the pan. Then the turn: all on one edge as
  houses, three jumps on the beat, and the pancake flies, turns slowly over everybody's heads and lands in the pan; off the beat it lands on its nose, or on you, and you look out of the hole.
  It eats it in one bite and licks whoever stands near. Six treats for the whole meal.

## 4. `raft`: the hill that swims

Jelly Lagoon. A hill on its back, a hat over its eyes, paws folded, a flag in its navel. It goes round the lagoon all by itself, so one sees it every day; whoever is on its belly has the helm: **it turns to where the
heavy ones sit.** A leaf at its toes: slide it large and it is a sail. A tail over the edge is a line, and its size is the bait: a kitten's catches a button, a letter, a small fish; a horse's a boot with somebody in it;
a house's a sleeping whale that pulls everybody along for a minute. Twelve islets, five of them out today by the seed, each with one thing to do in twenty seconds (a piano for crabs, Most's bathtub, a candle
that is a lighthouse, a door that stands alone, a tree of hats, a bed, a swing ...). Tickle the belly and it laughs: everybody hops. One gets on and off anywhere, any time. When the lagoon runs dry it lies on the sand and
snores. At night the belly glows and the stars lie in the water: a place to sit together. Calm; a whole round is 12 to 15 minutes. It is ground that moves: `Mount:Frames`.

## 5. `train`: Baron Most's suction train

Every 95 minutes (5700 seconds, after every fifth gong), one open land after the other. It lays its rails in front of itself and eats them up behind. Black smoke, houses as small as crumbs fly into its funnel. If nobody stops it the folk of the village live in
matchboxes until the next sunrise and hold up their houses to whoever has a light. One to six, folk help.
1. **Stop it:** every light on the rails brakes it; eight stop it dead (one hill, or a queue of friends). With three it crawls.
2. **Get in:** a kitten through the air hole; a horse gallops beside it and hops onto the last platform.
3. **Three wagons of six kinds,** order by the seed, 45 to 90 seconds each: guards asleep (tiptoe, and never the size whose floor creaks), jars full of Big (pour from one to the other until the door says yes: `Big:Pour`), the
   wagon that hangs upside down, the kitchen, the wagon of stolen things (put each into the box of its size), the stoker who wants to fight (`Ring:Start`).
4. **The engine:** your monster's own power into the machine. It hiccups, and everything pops: houses fly home over the meadow and grow, plop, plop, plop. Everybody on board is a hill for 90 seconds (`Big:Shine`). Most flees on a
   handcar the size of a shoe, and his hat stays behind.

## 6. `warm`: all for one

Every 114 minutes (6840 seconds, every sixth gong), one open land after the other, on the square where everybody passes: a small grey kitten under a thin blanket, shivering. Slide a light up on her: it comes back to you after 90 seconds, but the glow stays with her, and her
hum goes up a tone. Everybody can do it again after three minutes, so the whole hour has something one comes back for. One sees how far she is by herself: grey, rose, gold, then her fur shines through the
meadow at night. Wanted: twelve glows for each player who is there, 40 at least, 240 at most, folk give some. Then she stands up and calls: 60 seconds for everybody to come, all lay their hands on her and pour, and she grows, horse, house, hill, **through the clouds**. Whoever had a hand
on her stands on her head. Ten minutes up there: stars by day, all nine lands below, a slide down each ear, stars to fish with a tail, clouds to hop on. Then she yawns and sets everybody down softly where they look. For the
rest of the day a star with as many points as there were helpers stands over that land. If the hour ends before she is warm she falls asleep, warm to where she got, and the next hour begins there: nothing is lost.

## 7. `kites`: your monster is the kite

On a hilltop of Toon and of Plush when the wind is up (storm, or once a game day a breeze of four minutes); from afar one sees ropes that go up into the clouds. The hero stands on the ground and holds the rope, the
monster flies: **a kitten shoots up and jerks, a horse stands in the wind, a house comes down.** Letters, hats, socks, somebody's washing and now and then a sheep fly past at three heights; what it touches hangs on as its tail, and the longer the tail the calmer it flies. Trees and grass bend one second
before a gust: be large in it, or the rope snaps and she sails into a haystack, laughing, and comes back. A sheep must be set down gently. At the end the tail is hung up on the line at the top: that is what you caught, and it stays there until sunrise. Up to eight kites on one
hill; two that touch noses give each other a light.

## 8. `dusk`: four more giants

The king alone comes every 71 minutes (every third sunset): after a week everybody has seen him. Four more from the page of fifteen, those whose bodies differ most from him and from each other; each has its own order of wishes, **two wishes that only it has**, its own way of being happy
(his is jumping), its own presents. The seed of the evening chooses; never the same twice in a row. They come out one every second week after release (`content/Opening.luau`). No new system: rows in `Config.Giants`, a figure each, wishes in `shared/Wishes`.

## 9. For the lane `tasks`

1. **Jelly's middle is empty:** no task within 350 studs of Aunt Pancake. Three rows there: lamps, rope, bridge, in the look of jelly.
2. **Not the same spot every day:** two or three spots for a place, chosen by the seed of the game day (`Rules.places`). Herd and bedtime for Plush and Jelly, too.
3. **Against people:** in the pan two players push each other by the table that is there (`Sumo.meets`); in hide and seek a player can be one of the five who hide.
4. New kinds: **snore organ** (four sleepers snore one note each, their size is the pitch; a stump shows the heights; it plays one of the land songs when it is right), **wrong-size picture** (an empty frame at a fine view: set one
   friend near and one far until the kitten in the picture is larger than the hill; the outline in the frame says what is wanted), **machine doctor** (a wheel that wants a kitten inside, a horse at the belt and a house at the lever at the same time, and then a power to start it; the fountain runs for a day).

## 10. Later, `halls`: the Lost Halls (row 48; day 45, the fourth of the paper ones that still wants a builder)

Not begun. It is content for the seventh week, so it waits until the first release is in people's hands. The look is there already (`systems/world_halls`: butter yellow rooms, humming lamps, tiled pools, socks);
floors from a seed, a solver and a weekly are there in `systems/dreams`. What makes it something else than a dream:

**One rule, and nobody has to say it: a door of a size keeps that size.** You press against the hill door as a hill, pop, your eight lights fly into its eight sockets, it swings open, and a kitten stands in it.
Horse doors keep one, house doors three, kitten doors nothing. The lights come back when you leave the halls (a bell rope hangs in every room: pull it and you stand in the grass). Everybody has twelve in there.
So every junction asks: *which size do I give away here?*
1. **The same halls for everybody, a new plan every real day,** and one copy for the whole server: a door that somebody holds open is open for all, until she goes home. Alone twelve lights bring you to about
   depth five on several ways; together you see what nobody sees alone (doors for three hills at once from depth seven on). Over the yellow door in the grass burn as many lamps as the server is deep today.
2. **From behind, every door opens by a push.** Whoever finds the long way round as a kitten opens the hill door from inside, for nothing and for everybody: the short cut is the master's trick and a present.
3. **What one hears before one chooses:** light under the door, a shadow in the milk glass, a splash, a snore. No door is a blind draw.
4. **The monster round the corner is a sock** a hundred studs tall that looks for its pair. Every day the pair sits somewhere at depth three or four. Bring them together (it wants to be carried, and it is as large as a house):
   both dance, all lamps go rose for everybody, and the two hold the great door for the rest of the day: eight lights as a present for the whole server.
5. **Everything anybody ever lost lies here:** umbrellas, left shoes, keys, letters, single gloves that wave, and what *she* lost: the balloon she let go in Toon hangs under the ceiling of the balloon room.
6. **64 rooms** (sixteen scenes, each in four moods), a picture on the inside of the yellow door for every one seen: the collection of the seventh to the thirtieth week. A small lost sock whose wish is granted holds one horse door.
7. Pays like the others (`NUMBERS.md` 22 H); the reunion pays one plan a day out of twelve pieces of the halls for the home (a lamp that hums, a chair for the ceiling, a door that stands in the air).

Proof it needs before any wallpaper: a solver over 400 days: alone with twelve lights depth five in two ways at least, the pair within nine lights, no day in which one door decides everything.
