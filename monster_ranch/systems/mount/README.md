# Mount

You and your lead monster are one body in four sizes. The body moves on your screen in the same frame as your thumb; the server is told where it is
and believes it, or puts it back softly.

| File | What it does |
|---|---|
| `src/shared/Motion.luau` | how a body runs, jumps, falls, changes, and the nine laws of the stuffs, as pure numbers |
| `src/shared/Solids.luau`, `Shapes.luau` | what it bumps into and stands on: slices of the real meshes, written by `lune run labs/body/solids` |
| `src/shared/Sight.luau` | where the eye is behind her, and that nothing stands between it and the rider |
| `src/shared/Beside.luau` | the monster at the side of a hero on foot, as pure numbers; it moves by `Motion` |
| `src/shared/Frames.luau` | ground that moves (the giant under a home, the dog that gets up), as pure numbers; `Mount:Frames` |
| `src/shared/Seats.luau` | from where one sees the hero on every house and hill; written by `python labs/body/seat.py` |
| `src/shared/Config.luau` | how each size feels, what the server lets through, the camera of each size |
| `src/server/init.luau` | where everybody is, who has her (`Take` / `Give`), climbing up behind a friend, baths |
| `src/server/Noses.luau` | two noses touch, and a light comes of it |
| `src/client/init.luau` | thumb, steps, the others, what stands around |
| `src/client/Body.luau`, `Eye.luau`, `Feel.luau` | monster and hero; the camera; dust, wind, things that hop, bend and are flat |
| `src/client/Rooms.luau`, `Trail.luau` | walls of real parts (dreams, homes); the paint behind a painted one |

`lune run labs/body/quick systems/mount/tests/motion.spec.luau` runs a pure spec in a second (`motion`, `sight`, `frames`, `beside`).
`labs/body/route <way>` runs a way of a film headless (`ride`, `road`, `giant`, `toys`, `brook`, `ink`). `labs/body/solids -- --missing`
cuts the shape of every new thing in a land, `labs/body/noshape` says which has none, `labs/body/folded` walks every size into a folded land and out.

`lune run labs/body/feel` prints what a number in `Config.FEEL` does: how high, how far, how fast it answers. Try it in Studio: `labs/body`.

## Decided here

- **Straight against a tree** (or whatever reaches less than 1.35 of her height from its middle) she stands for 0.2 seconds and then goes round it by
  the shorter side, if that is shut by the other (`Config.ROUND`, `Motion`). In the first long play in Studio a house stood for thirty seconds at a
  tree lower than its chin and saw nothing. What is larger stays a wall. Climbing plush is not turned away. `build/body/ways`: of 349 ways across the
  meadow as a house 12 still end at something large, a giant leaf, the lost bone, a cloud.
- **On a deck every speed counts from the deck**, only its axes are the world's: `Seen(user).velocity` is 0 for who stands there, `Fling` pushes on it.
  `Mount:Deck()` gives the speed of the deck as a second value for who aims at a place that stands still in the world.

- **The character of Roblox only carries messages.** Its state machine is off. A capsule cannot be 96 studs high, step over a house and shoot through
  a mouse hole, so the body moves by its own numbers and the root goes along for the others to see.
- **Small things do not collide.** What is lower than 46 % of a body is stepped over and gets flat for a moment. So a hill walks through a village
  without a single wall, and "who is big enough" is answered by looking.
- **In the air the rider stays where he is.** Growing lets the feet down (a slam), shrinking pulls the small body up to him. A hill that jumps and
  becomes a kitten is higher than any hill can jump. That was not planned; it is the best move we have.
- **What shrinks or grows under you throws you.** By the number of sizes. Nobody else may change what you stand on.
- **Too fast is a gift.** Speed above one's own only fades (0.9 s on the ground, 6 s in the air); nothing brakes it at once.
- **No room, no change.** Growing looks for a free place near by; without one the body says no with a wobble before anything has changed.
- **Plush gets over everything.** Under eaves she hangs on and goes round their rim; whoever falls back from the same edge hops higher and further each
  time. `lune run labs/body/climbs` tries every thing of the open lands from four sides: 268 of 280 let her over, the rest are ceilings and lost pins.
- **Nobody is lifted who has not asked.** `Mount.Lift` is the answer to her own question of the last 20 seconds and to nothing else; `Off` takes her
  down at once and her question with it, so he cannot take her again until she asks again. Friends on Roblox are not asked: they jump up.
- **A height is believed as fast as somebody gets up there** (`Config.RISE`): the highest throw at once, then 60 studs a second. Nobody is put back for
  it, only what the server thinks stays below. So a cheat can be "on top" without climbing, but not sooner than somebody who does climb.
- **Standing on it, not beside it.** What a player stands on nobody else may change; the server asks that she is above it and a fifth of it high.
- **Whoever is taken is down first.** A fight, a dream or a film begins with her own feet on the ground, never on a friend's back.
- **On ink** you run on air only while you run. **On jelly** every fall comes back, more with the jump held. **On film** a second jump in the air goes
  back five seconds. **On foil** holding the jump glides. No new button for any of the nine.
- **Speed limit on the server:** 1.5 times the fastest she could be in the last 4 seconds, saved up for 1.5 seconds. Slow lines are believed. Who is put
  back begins with nothing saved. Somebody who throws her further says so first (`Mount:Lend`).
- **Leaves and clouds are decks.** She jumps up through them and lands on top; their rim is no wall. Every other roof stops her head, and never pushes
  her aside. That makes the beanstalk climbable: a hill jumps beside it, is a kitten at the top, 150 studs high, and comes down on the third leaf.
- **A kitten sinks at exactly its own speed,** a sail at exactly that of its foil; nothing pulls harder.
- **The eye.** What is thin or small and stands between eye and rider becomes glass in 0.15 s. Before a large thing the eye comes forward, over a hill it
  rises. When somebody beside me grows, the eye is out of the way first.
- **On a house and on a hill he is on her head.** Behind a tail, wings or drums nobody sees him. While she runs the eye is right behind him: he is in the
  middle, a sixth of the picture high, only tips of her in the lower edge. Every monster has a seat of its own, searched with rays against her measured
  parts; the eye is never in one of them. Where a lantern, a sun or a tower would hide him or the way, he stands on top of it (a fifth in the row of
  `Seats.luau`: the bone and the place on it, only what does not swing, `labs/body/steady`). The eye stays there when she stands. All of her one sees for
  2.6 seconds after she has become so large, and as long as a finger looks around; the picture never goes round to her side by itself. On a house he is
  a head's width left of the middle. `python labs/body/cover.py` measures how much of the picture she covers herself: at most a quarter of its middle.
- **Nobody's body is before the eye, or around it.** `Hulls.luau` (from `python labs/body/hulls.py`) knows every monster as at most twelve upright drums:
  a kitten's eye is free between the legs of a hill and never in one. When she shrinks beside somebody, the eye first looks for the way nearest to
  its own in which there is air, and goes round there in one move while it comes in. The same when somebody has grown over her.
- **The eye glides.** It makes room before somebody is there (it knows who walks and who grows, 0.2 s ahead) and never moves by more than half of its
  way in one frame. Whoever stands around her, or comes too fast, is not drawn at all for half a second: skin and black line are one mesh, so half a
  body would be torn ink. The one she rides is always drawn; the eye goes over her wings on its way to the hero on her head.
  Proof: `lune run labs/body/eyes` (fifty places, large ones walk by, grow, she shrinks beside them).
- **Another size keeps her in the middle.** Only the way she goes is followed softly; how high her head is counts at once. A hill becomes a kitten in a
  quarter of a second, the picture swoops down behind her and the world shoots up around it. From the whole hill to the seat behind the hero the eye
  flies an arc over wings, lanterns and castle, looked for before it sets off (`Eye:_arc`). Proof: `lune run labs/body/changes [line] [from] [to]`.
- **`Mount:Pace(name, fn)`** makes her slower (0.2 to 1.2 of her size) for a round. The server need not know: slower is always believed.
- **No eye behind a black line.** Around the dog and all else that lies on the ground of Toon is a line up to two studs off the skin; an eye in between
  sees black. `shared/Ink` says how low an eye may go there, as if a ball as thick as the line rolled over the skin; the guard of every camera asks it
  (`Camera:Ink`). Proof: `lune run labs/body/rides` (over the dog, his tongue, the pond's rim, between the trees, four sizes) and `... rides stands`.
- **One press takes a rider down** (`design/wild/PEOPLE.md`): `Mount.Down { user }` from whoever carries her, hiding each other, or becoming small. She
  slides down at the side, and from then on she has to ask, friend on Roblox or not. "Nobody may ask" holds for climbing up as well.
- **A dream lies over a room.** `Mount:World(world, "dream")` is above, `Mount:World(world)` beneath: whoever wakes up stands on the floor of the house.
- **`Mount:Take` can say no.** A fight, a hold and a nest keep her (`FIRM`); whoever loses her to one of them hears of it once, by the second argument.
- **The eye of the ride is always there,** in the lowest place. Whoever has her films over it; when he has let go and she is not given back yet, one sees
  the land where she stands.
- **On her own feet** (`design/wild/HERO.md` 7) one is off and on with one tap, never asked for it, and never lost. She keeps no more than 26 studs a
  second of a gallop when she hops off. From a hill she sails by herself, without a key: 15 studs a second down, 34 ahead. The monster goes by the same
  laws as you do (`Beside` steers `Motion`), on the side where it is, never through her; every client works it out alone, so it costs no line. More than
  260 studs away, or stuck for four seconds, it is simply there with a puff. A house or a hill waits outside when she goes into a room. The ladder
  works on foot: a tap on a size and she is on again. Key C, left stick pressed. In a dream one rides.
- **The one that waits is as wide as it really is** (`Beside.shape`, from `Hulls`): a hill waits 49 studs off, not 32, and she bumps into a paw, not into
  a circle; under its belly there is room for her. Before, the eye behind her stood in its paws and her own hill was not drawn, for seconds or for good.
- **Every change of monster under her is a jump** from the old seat to the new one (`Body:_put`): the story, the team, a trade, her twin.
- **The eye rises 26 degrees at the most** to look over somebody. At 42 one saw only the ground; what is still in the way becomes glass.
- **With a slope at her back the eye comes nearer** (`Sight.nearer`, down to four tenths of its way) and does not climb up there: a horse at the dog's
  flank looked 50 to 63 degrees down, now 32 to 36. Proof: `LAND=toon|plush|jelly lune run labs/body/lands` (150 places in every size).
- **Who is on a deck stays on it** as long as her place of the last frame lies on it, however fast it goes meanwhile (a basket: 73 studs a second).
- **It picks her up at a gallop** when she has run straight ahead for two seconds. Not among houses, not at a ranch, not in the first four seconds.
  There is no switch for it: whoever hops off again right away has said no, and then it only runs along until she gets on by herself.
- **A ramp throws.** Whoever leaves its edge keeps half as much again of how fast it lifted her, and a jump at the edge adds to it: a horse flies 98
  studs off the ink ramp (40 high).
- **A tiny thing that grows under you lifts you, then throws you.** Stand on a cottage as large as a shoe and slide it up.
- **Walls of ten thousand things come in slices:** what is within 130 studs at once, the rest nearest first, 500 a second, at most 40 a frame.
- **A part belongs to its thing** (the cap of a mushroom, the sign of a shop): it grows, throws and goes away with it.
- **In a film nobody else is in the picture** within 14 studs around her (`Mount:Veil`, `Mount:Hidden`).
- **Ground that moves carries you.** On a deck she runs in its numbers; only the last step puts her into the world. Who jumps off keeps its speed.
- **What lies on its side bumps into nobody** (more than 20 degrees): whoever put it there brings its top (`Land:RegisterTop`).
- **A weather is a law** (`design/wild/NUMBERS.md` 21.2). In an aurora everything weighs half: every size jumps twice as high and twice as far, on foot too.
  In frost water carries everybody but a hill; on it one starts slowly, turns wide and slides for five seconds. The server tells the clouds when it was
  good for something: she stands on frozen water, or is a third higher than anybody of her size jumps by himself.
- **Two noses** (21.13): two who stand still for a moment, nose to nose and looking at each other, touch. Both lean over, hearts, and each has a light more
  for 90 seconds. Any two sizes can: a kitten at the foot of a hill gets her nose. Each other one counts once a day of the land, and it lends at most
  two. `Mount:RegisterNoses` lets those of the village do it as well.
- **She sways when she is larger than she has lived for** (Big, dizzy): slowly, more in the last second and a half, then hic, and she is smaller.
- **Climbing up behind a friend** asks him first, once as long as the server lives (folk, kind `ride`; his yes is `Mount:Lift`). It is one of the four
  pictures over another player (folk, `Mount:Carries`, `Mount:Climb`), or a tap on his monster. Not when
  one of the two has hidden the other.
- **Nobody runs through a large wild one.** Its feet are round (`Wild:Bulks`); whoever is smaller is let out softly and a little to one side, so
  that she slides past also when she runs straight at the middle. It is no wall: she can grow there, and who is as large as it walks on.
- **Every thing answers a tap**, not only those with a golden rim: `Land:Touch(key)` plays it, false = it only nods.
- **What stands on a thing turns to glass with it**, or the shut eyes of a sleeper would hang alone in the air.
- **The eye stays dry** as long as she herself looks out of the water, and it is inside of nothing, however small (a duck, a water lily).
- **Water stands as high as `Land:Water` says.** `Mount:Floor` lays ground over it for one player.
