# Hills: the whole server against a mountain

Every 19 minutes (a third of `Wonders.HOUR`, D169) one of the old ones wakes. It itches where it cannot reach, in places that want different bodies at once. Scratched, it
laughs; everybody pulls ribbons of light; pop: a house that hides, a horse on the road, a kitten in the grass. Then twenty giants stand
round one embarrassed kitten, give its Big back, and it lies down again.

| File | What |
|---|---|
| `shared/Config` | all numbers; one row for each Hill: place, spots, where it runs, rides, hides |
| `shared/Event` | the whole event as pure rules: people in, facts out. Server, bots and specs drive the same thing |
| `shared/Clock` | the one clock of the server: the gong now; dusk giant, wonder of the day and patch are more rows |
| `shared/Hollow` | the cave under the bed as numbers: door, floor, walls, what throws one up |
| `shared/Form`, `Forms` | the shape of a sleeper as one formula: the mesh is made from it and feet stand on it |
| `shared/Lie` | is it lying there just now, how high is it here, where is beside it |
| `shared/Kit/<land>` | its pieces: body, three heads (asleep, one eye, awake), ear, paw, tuft, bird, hole |
| `server` | who is there with what body, telling, thanks, the gong, the chord |
| `client/Bed` | the sleeper: one skin without bones, breathing, with everything that grows on it |
| `client/Actor` | the one that is awake, drawn from the state and the server's time: late comers see what all see |
| `client/Ways` | what one Hill does on its way and no other: hops, ink, rain, rolling, sliding, flying, drifting; what a kitten hides under |
| `client/Cave` | the Hollow: door, room, picture, shy ones; what stands in which one is a row of `shared/Rooms` |
| `shared/Den`, `Kit/bolster`, `client/Bolster` | the first Hollow that is finished: a floor of 33 cushions, ribs that breathe, a shaft down to his heart, Fluff the lamplighter. A finished one stands in `Hollow.DENS` and in `Cave`'s `DENS`; the others are still a row of `Rooms` |
| `client/Chord` | three stones before the nose of a friend: kitten, horse, house play them, and it wakes |
| `client/Tufts` | the itch: fur that stands up as tall as the body that can scratch it |
| `client/Ribbons`, `Birds`, `Pillar` | who pulls; who notices first; what one sees from far away |

**A new Hill** is a row in `Config.Rows`, a form in `Forms` and a kit; `Bed` and `Actor` need no line for it.

## Decided here
- A pair of itches (Posy's soles) wants two at once also from somebody alone, if she has a second friend: she sets it down at the other foot. Any friend who was set down scratches where it stands, in its size; when the mountain gets up it is whistled home.
- Which Hill the gong wakes is settled 65 seconds before: the one whose turn it is, unless another of the land they are in is new to a third of all who are here. So the second evening is never the Hill of the first.
- The first help of a day shakes off the dew ("hill"); it lies at the first itch of the one that wakes next.
- Dog, Long Breath and "the game is over" follow `content/Wonders`; gongs, called Hills and dusk (`Hills:Claim`) keep out of their time.
- **The nine come in a fixed round**, land after land. A day is no whole number of gongs, so whoever plays an hour every evening at the same time meets all nine within five days (`clock.spec`).
- **An event is over after 420 seconds at the latest** (`Config.MOST`): when nearly every part runs to its end, the later ones are shorter, none below `LEAST`.
- **Up to eleven lights, a called Hill has one itch that wants a hill and a house at once** (`DOUBLE`): nobody does it alone, two do.
- **For other systems, on the server:** `Hills:Claim(from, long, who?, how?)` books a time free of gongs and wonders, one booking a name, long 0 gives it back; `how = { first = true }` comes before all who have not called yet, `how = { moves = fn(at), told = seconds }` lets such a one move this booking and hears its new time; `Hills:Keep(key, till)` lets a Hill sleep on; `Hills:Come(player, x, z)` calls the friend Hill of a land. **On the client:** `Hills:Bed(key)`; `Hills:Moods(name, fn)` gives a sleeping Hill a pose (nod to 20 up and down, look 25, a paw 30 hold without a tear: `labs/hollow/bed`).
- **Bolster's song sounds in the lake too** (`song` in his row, cue `Toon.Chord`): with ten hearts it calls him from there, with fewer he stirs and yawns, so she learns whose song it was.
- A sleeping head that lies on the earth turns about the shoulders and lifts when it nods deep; one that sits turns about the neck.

- **Two bodies.** Asleep it is a sculpted hill about 100 studs high (ears 115); on its feet the monster of its family at 150. They change places
  in a cloud of dust. The sleeping pose of the puppet sits upright and makes no hill. So the picture is there (it stands up), and phase one is
  still a place where twenty can climb about: after a good look round it lies down again, and *then* it itches.
- **Nobody rides on a mountain that gets up.** At second 4.6 whoever is on it is put softly beside it, on the nearest side (`Mount:Put`, "hill").
- **Scratching is being there** with the right body (on the back: galloping). Taps make it faster. Nothing to aim at, nothing to miss.
- **Eight Big at the nose** may come from any bodies together; that place itches only when five or more are there.
- **How much there is to do follows who is there**, every fifth of a second; whoever leaves takes his share along.
- **It goes on by itself** when a phase takes too long (200, 75, 80, 75 s): nobody can spoil it by standing still, and one alone always gets
  through.
- **Movement is a line with a beginning and an end** (`leg`), a new one every few seconds: no stream of positions.
- **Whoever only comes to the feast** holds, gives, and has helped: 150 stars and the cub, not nothing.
- **The cub waits** when somebody's hands are full (`owed`, three at most).
- **The Hollow lies right under the Hill**, 120 studs down, not far away like a dream: x and z stay true, so the server's walk check, the land and the
  story notice nothing. It opens when the kitten is asleep again, takes kittens and horses only, and shuts five seconds before the next gong.
- **Two soles that itch together** (`pair`): with two players or more, scratching only one of them counts a third.
- **Posy itches behind her back**, not at the ears as her page says: a house cannot stand on her head.
- `people` = who held an itch or pulled in the last 20 s (NUMBERS.md 21.16); done work stays done when that number changes.
- Extra fields in `awake` beside the contract: `mood at till spots pulled caught leg hands people called`; beside it `coming`; events `Fact`,
  `Thanks`; action `Shy`; global `hollow`; session `hollow shy`; profile `helped friends owed egg`.

- **In Bolster's Hollow one falls into his heart on purpose**: 112 studs down, it throws her back over the rim in two beats. Nobody can be stuck there.
- **In Posy's Hollow it is always spring** (`shared/Bloom`, `client/Posy`): a flower comes up at every step, Dib the bee wakes the eight that sleep, and the leaves of the vine throw one a note higher each time, up into the tip of her ear. Whoever rings the bell there wakes them all.
- **A finished Hollow** is a row in `Hollow.DENS` (its numbers) and in `Cave`'s `DENS` (its life), `den = true` in `Rooms`, and a kit with a prefix of its own.
- **In Burble's Hollow one sees the sea from below** (`shared/Deep`, `client/Burble`): bubbles lift her to four sleepers; when all four sing, the shoal makes a heart. A tea pot throws her and blows a whale.
- **In Blot's Hollow she draws** (`shared/Sketch`, `client/Blot`, `Doodle`): through the ink, and what she runs round gets up (small chick, larger bunny, very large whale, long worm) and follows her. The one before it jumps into a picture on the wall, which has its colours from then on, for good (`profile.Hills.art`, `hung`). The last one goes home with her for 15 minutes, until it gets wet (`global.Hills.drawn`, action `Draw`; the server only believes the kind, there is nothing to win).
- **In Mizzle's Hollow clouds are washed** (`shared/Wash`, `client/Mizzle`): five grey lambs follow her into a machine with a face and come out clean; each lifts the rainbow a fifth; the machine burps up the sock it ate; whoever waits under a clean one takes it home. She can be washed as well.
- **Mizzle's walls are the lining of the world:** seams of light, a button where two cross. The twelve low ones throw back whoever runs into the quilt, each with its note. Out of the puddles it rains upwards; whoever stands in one falls to the ceiling in a drop.
- **Granny Bun** (`shared/Covers`, `client/Granny`, `Kit/covers`): nine blankets lie on her floor, one from each land. Grab a corner, walk away, and it
  flies to its hook on the wall. Under the last three somebody is found who was lost there years ago. A warm bun comes along. Then she sneezes, and all nine lie there again.
- **Uncle Floe** (`Eggs`, `Floe`, `Kit/eggs`): six eggs that others forgot. Sit still on one (a horse: close beside it) for 4.5 s and it opens; nobody expects who is in it. They
  waddle after her one behind the other, five of them into the rocking chair nobody ever sat in, the last one home with her.
- **Aunt Pancake** (`Airs`, `Pancake`, `Kit/airs`): the hangar of her weather. One weather at a time over one's head, and the room is as it is. Five wait for one: a sunflower, an umbrella,
  a puddle that was a snowman, a robot, a kite. Then the gate opens. On the map and in the evening behind the gate one island blushes and whistles.
- **Lamplight** (`Lamps`, `Lamplight`, `Kit/lamps`): nine night lights, one of each land, each the next note; ten of ninety small ones go on with each. Then a cord comes down. It puts
  out everything: stars, and two eyes under the bed. The dark was afraid too; he has a lamp of his own and comes along.
- **Who comes home from a Hollow** (`client/Fellow`, `client/Doodle`, action `Draw{kind}`, `global.drawn` 900 s): the last one she took. Only a picture that follows her, for everybody to see; no monster, no save.
- **The cord of a land** (`shared/Cords`, `client/Cord`, `server/Marvel`; NUMBERS 22.20, D163): ten threads, one for each kind of heart (`Cords.KINDS`; lit = a whole heart of that
  kind, a patch of ten hearts lights all). Each hand on the tassel lights the threads of its hearts; ten lit = the wonder of the land falls after 2 minutes and is that of all who
  have a hand there. A mobile of ten toys (`Kit/mark`) under the knot shows which are missing: grey; its sparks fly to somebody here who has that heart (`global.could`). The hands
  stay (mittens) until it goes; whoever leaves takes hers along and has used up nothing. The tassel hangs high as long as all who are here could not do it together (`global.reach`).
  11 minutes after any wonder, 30 after the same. A guest who stays 45 s leaves a flower and a treat for each puller; few guests: the folk come. Each hand calls her friends (`Hud:Come`).
- **What it pays** (`shared/Pay`, D165): first gong of a real day 500, first time a certain Hill is called 600, first wonder 500, each other one 150, whatever her share. Wonder: a hand on
  the cord, or half of it in the land. **An own light comes only from a called Hill**; at a gong its stones play the chord to whoever could call it, and playing it then makes it come once
  more, called. One lost egg a real day in all.
- **Whom a Hill knows** (`Hills:Knows`, `client/Paws`): helped, or beaten in the ring (a wild one of its family and stuff, as tall as a hill): it opens an eye, turns its nose to her and bows. A
  monster that stood there alone leaves a golden paw at its door, one for each family.
- **The round at sunset** (`shared/Round`, `server/Rounds`, `client/Rounder`; NUMBERS 22.21): once somebody here has the silver piece *ride*, the friend Hill of the land gets up at 18:00 and
  walks for five minutes with a cushion on its head, for everybody. At three stops a basket comes down past its nose, twice at each; the last stop is the border (Plush: the gate to
  Toon, Clay is closed). Basket and cushion are frames of Mount, all of it follows from one time. It stays in bed when a gong, a call, a wonder or the giant of the dusk needs it.
- **What a gong gives** (lead, 25 Dec): no page of the family yet: it joins. A page: once more, in the weather of its Hill. Both: none, it only plays with her in the Hollow. The shy ones in a
  Hollow join only while there is no page. Checked when it is offered, so one that waits in `owed` is right as well.
- **A solid thing in a Hollow:** `push(x, z, r) -> x, z, deep` and `TALL` in its numbers module (the machine, the oven, the rocking chair).
- **Through the door one is swallowed, and sneezed out** (`client/Gulp`): a mouth over the screen, 0.4 s in, a tickle and a flight of 42 studs out. All nine doors lead onto dry, flat ground (checked with `Land/Ground`).
- **The pillar has the colour of the weather its Hill wrings out** (`coat` in its row); until she has helped once it is gold.
- **Lamps go out by themselves and Fluff lights the darkest**; a kitten that touches one helps. All seven burning: his heart beats faster, the picture shines.
  Only on the own screen: nothing to win, nothing for the server.

## See it

`lune run labs/hollow/dump Hills bolster/,hollow/door,hollow/picture build/hollow.json` then `python labs/hollow/view.py build/hollow.json room` (or `sheet`):
the Hollow in two minutes, without a slot. Light only roughly.

`python tools/shot.py hills/pairs --strip 6 --size 480x360` all nine: asleep, one eye, awake, up · `hills/waking` the gong · `hills/twenty` · `hills/hollow` · `hills/tour_toon|plush|jelly` a kitten does in each Hollow what there is to do ·
`lune run labs/hollow/evening` cords and walks on the server, `lune run labs/hollow/seen` the same on the client, both on stubs, in seconds ·
`lune run scripts/kit -- --of Hills` triangles
- **The Hill and the pet are one animal.** Asleep it is a model of its own, on its feet a real pet; so the sleeper has the pet's colours and marks,
  and the pet wears the meadow: `toon/sod_cap`, `sod_collar`, `sod_rug` (Forms.luau, `load`; every Hill of the land can use them). They change
  places inside a cloud as large as they are. While it is up, `toon/hill_hole` lies where it slept.
- When it sleeps again the music of the land is still for `Clock.QUIET`.
- **The feast makes giants.** From the feast on, for `PHOTO` = 90 s, everybody who helped has eight equal lights in his hand (`Big:Play`, no loan). Whoever is in a
  ring or holds something when the time is over gives them back afterwards. The door of the Hollow stays a mouse hole: first in is who makes himself small.
- **It rains after every gong** (`design/wild/CLOUDS.md`): 90 s after a Hill got up its own weather (`coat` in its row) lies over the land for 240 s. It asks
  `Clouds:Rain`; a weather a player has just made there stays. A Hill that was called rains as well.
- **The chord is played with bodies, not with a button:** three stones, small, large, very large; each sounds under the body that fits it and shines for 40 s. Alone one changes twice. It never says no. When nobody is awake it gets up at once, however near the gong is: a gong due within 12 minutes (`CALL_LAST`) was its own then, the next comes a whole turn later and wakes whoever should have come now. While another Hill is awake or turns over, somebody is in a Hollow or a wonder is due, it waits (`global.waits`, `global.free`): stones shine, its ears are up, a pin counts down. Several wait one behind the other. With too few hearts the stones play only the notes she has.
- **Nine Hills in the first release,** three a land; the plush ones shake themselves (`Event.shakes`): hold on, a neighbour holds you.
- **How many hearts call it** is the story's word (`Story:Needed`); until that exists, `CHORD` = 10.
