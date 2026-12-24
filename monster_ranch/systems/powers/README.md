# Powers

The trick of your monster, out in the world. Not an attack: a way to change a place. **The body is the reach.**
Messages: `src/shared/Contract.luau`. Rules: `src/shared/Rules.luau` (pure, both sides). Rows: `src/shared/{Natures,Meetings}.luau`.

## Three rules, and everything else follows

1. **Size is reach.** Kitten: the one thing before her (20 studs). Horse: a line (90 x 16). House: a ring (120). Hill: the whole land (650).
2. **A thing answers as far as the *thing* is big.** A bolt starts a mill, and the mill blows: a mill as small as a flower moves one leaf, a mill of a
   hill moves every cloud of the land. So one may be a kitten and still move a land: pour the Big into the mill.
3. **Two powers in one place are one body bigger.** A cast hangs in the air for a while (6, 10, 20, 45 s by size). Another power into it, mine or a
   friend's, and both become a third thing that reaches one size further than the larger of the two.

Nobody is told any of this. A thing that can answer *leans towards you* when you come near with a power it knows; that is the only hint.

## Twelve powers x four bodies

What it looks like (known without sound), what it sounds like (known without picture), and what is different afterwards.

| Power | Its shape, its move | Its sound | Kitten: one thing | Horse: a line | House: a ring | Hill: the land |
|---|---|---|---|---|---|---|
| **bolt** | yellow zigzag, comes in jerks, never the same twice | dry snap, then a hum | a spark jumps from the nose: one lamp is on, for a minute | it leaps from lamp to lamp along the way, one an eighth note | a crown of bolts around her, every machine begins to turn | the sky goes dark for a breath, one bolt into her back, and from her feet light runs to every lamp of the land |
| **updraft** | mint ribbons that wind upwards, leaves in them | a breath in, a rising whoosh | one leaf (or hat) rises, turns, comes down in your hand | a lane is blown free: grass lies flat for ten seconds, light things roll away | a pillar; who stands in it rises as high as a roof | wind over the whole land, all grass leans, clouds drive off: clear sky |
| **copy** | a pane of glass slides out of the thing, and there it is again, tinted | camera click; the same note twice | its double hops beside it, for a minute | five in a row, each a little paler | everything around has a twin that does the same, mirrored | the last wonder of this land happens again |
| **comet** | orange ball with a tail, comes in an arc out of the sky | falling whistle, warm *whump* | as small as a match: it sits down on a wick | it rolls along the ground and leaves a warm, bare lane | comes down in the middle; a dome of warmth, frost drips, bread smells | the ball stays up: a second sun, night is day for 45 s |
| **bubble** | clear balls, wobble, burst | *bloop*, higher and higher | one thing floats in it as high as you | seven bubbles as steps, each a bit higher; they carry a horse | a bubble round everything: it hovers with its door and its light | all water stands up in balls the size of houses, fish in them |
| **float** | flat rings of lilac light *below* things, no jerk anywhere | a held chord without a beginning | one thing hovers knee-high and can be pushed with a nose | a bridge of rings over whatever is there | everybody around is light: jumps three times as high | the land is light: sheep, stones, water drops go up a little and stay |
| **black hole** | a dark disc with a violet rim, everything spirals *inwards* | a sound played backwards, then a small burp | a crumb the size of an eye: one lost thing hops out | it travels, finds follow it like ducks | hangs over her; everything loose comes and lies in a neat ring | as large as a moon over the land: lost things of the whole day come down |
| **slam** | flat ring on the ground, everything *hops* once | one deep blow, then things that rattle | a paw on a bell: *ding* | a wave under the grass, straight on; a gate jumps open | all plates around go down at once | the land hops; what sleeps under the grass opens an eye |
| **lasso** | a rope that draws a loop in the air, then *pulls to her* | whirling, a crack, a creak | a hat comes flying | a cart rolls up to you | the rope goes round all of them and they walk along | the rope reaches the horizon: something large comes nearer |
| **slow cloud** | a cloud with a flat belly, straight rain, everything in it at half speed | a pad an octave lower, drops | a cloud as large as a cap over one beetle | a bank of mist across the way: who crosses it swims | rain on all around; what is thirsty drinks | the weather of the land is hers for 45 s, and her stuff rains |
| **bloom** | comes *out of the ground*, unrolls, opens | a harp upwards, a soft *plop* for each bud | one flower opens; somebody sits in it | a vine runs along and up whatever stands there: a ladder | a carpet of flowers in a ring, wave after wave | spring runs over the land from her feet, tree after tree |
| **echo** | thin teal arcs go out, *and come back* from what they hit | *ping* ... and the answer of what was hit | a cricket answers; it knows a secret | arcs ahead; what is hidden glows for ten seconds | everybody around looks up and comes to you | the Hills of the land hum, one after the other, and their hearts glow through the ground |

Told apart by direction alone: down (bolt, comet), up (updraft, bubble), stays level (float, cloud), in (black hole, lasso), out flat (slam), out of
the ground (bloom), out and back (echo), sideways and double (copy).

## Meetings

Nobody has to know them. Each is a row in `Meetings.luau`; `tests/{meetings,chains}.spec.luau` let them happen.

**A. Power with power** (rule 3). Twelve pairs have a wonder of their own, the finished duets; every other pair is a heart: both hang half as long again.

| # | Pair | Wonder | It counts as |
|---|---|---|---|
| 1 | bolt + cloud | Big storm: the cloud puts on dark glasses, cannot hold it, and sneezes lightning | bolt |
| 2 | bubble + comet | Sun bubble: a small sun in a soap ball, warm and bright | comet |
| 3 | bloom + updraft | Flower tornado: petals up, seeds down, flowers where they land | bloom |
| 4 | copy + echo | Say cheese: a flash, and everything stands there twice | copy |
| 5 | black hole + comet | Cosmic burp: it swallows the sun, looks unwell, stars rain | black hole |
| 6 | float + slam | Boing: the ground is a trampoline | float |
| 7 | black hole + lasso | Big catch: the rope goes in and comes out with a boot, a duck and all lost things | black hole |
| 8 | bubble + float | Bath time: foam, a duck, everybody clean | bubble |
| 9 | bloom + bolt | Popcorn: every bud goes *pop* | bloom |
| 10 | cloud + updraft | Cotton candy: the cloud is spun to a stick of pink floss and lies down as an island | cloud |
| 11 | lasso + slam | Strike: ball at the rope, ten pins | slam |
| 12 | comet + echo | Disco: the sun gets mirrors, every lamp blinks on the beat | echo |

**B. Power with thing** (rule 2): the thing casts a power itself, as large as *it* is. That is how chains come about.

| # | Thing | is hit by | and gives |
|---|---|---|---|
| 13 | mill, wheel, fan | bolt | updraft: it blows |
| 14 | mill, wheel, fan | updraft | bolt: it is a dynamo, lamps go on |
| 15 | lamp that somebody has made larger than it is by nature | bolt | bolt to the next dark lamp |
| 16 | bell, gong | slam, lasso | echo: hidden things answer |
| 17 | fountain, pond | comet | slow cloud: steam, and it rains |
| 18 | fountain, pond | bolt | bubble: it foams over |
| 19 | flower, field | slow cloud | bloom: it was thirsty |
| 20 | tree | slam | black hole: down falls what somebody lost in it |
| 21 | oven, chimney | comet | updraft: warm air; whoever stands above it rises |
| 22 | balloon | comet | float: it takes the things around along |

*The chain of the first evening:* a kitten's bolt, a mill, the mill blows, a cloud hangs there (a friend's), it is spun over the garden, it rains, the garden
opens. Four answers for one spark (`tests/chains.spec.luau`). A chain ends after six steps, and no thing answers twice in it.

**C. Power with stuff**: what the monster is made of bends each of the twelve in the same way.

| # | Stuff | its power |
|---|---|---|
| 23 | ink | comes a second time by itself, two seconds later: it had not looked down yet |
| 24 | jelly | bounces on to one more thing beyond the reach |
| 25 | clay | hangs twice as long in the air |
| 26 | plush | clings: what it woke stays awake twice as long |
| 27 | foil | is thrown back: the line also goes behind her |
| 28 | paint | everything it touched wears her colour for a minute |
| 29 | film | runs backwards: the farthest thing first, and once from there to here |
| 30 | fluff | is not noticed: no wild one is startled |
| 31 | moon | falls slowly and carries a third farther |

**D. Power with size, of the other one**

| # | | |
|---|---|---|
| 32 | updraft, bubble, float, lasso move | what is no larger than she is; one body larger: it only stretches its neck; two larger: *she* is pulled to it (lasso), or lifted instead of it |
| 33 | slam next to a kitten | she flies up; next to a hill: he yawns |

**E. Power with weather**

| # | Weather | |
|---|---|---|
| 34 | thunder | the law of this weather: every trick is one body larger, also what the things cast (`Rules.body`) |
| 35 | frost | slow cloud snows; comet melts it: the land is clear again |
| 36 | rainbow | paint-coloured bubbles, twice as many |
| 38 | ember | the law of this weather: warm air over every lamp, oven and house lifts a kitten that jumps there to the roof, a horse half as high (`shared/Warm`) |
| 37 | any | updraft of a hill blows it away; slow cloud of a hill brings it |

## API (server)

```lua
Powers:Cast(player, x, z, key?) -> { ready }        what the button does; for tasks and bots
Powers:Airs(x, z, reach) -> { air }                 what hangs there: { id, power, size, stuff, x, z, tx, tz, user, till }
Powers:RegisterTargets(name, fn(x, z, reach) -> { { key, x, z, size, nature? } })      more that can be hit; things of the land are there
Powers:RegisterRule(name, fn(player, x, z) -> boolean)     false = not here (home: only who is invited)
```
**Topics:** `Cast` (every one, those of machines and wonders too: `from`, `step`, `meet`), `Met` { meet, users, x, z, size }: a wonder has happened.

Client: `Powers:Ready()`, `Powers:Air(x, z) -> { lift, light, slow }` for whoever moves a body, `Powers:Aim()` what would be hit now.

## Decided here

- A cast is refused only by its rest (8 s), by `RegisterRule`, or when somebody has the player (`Mount:Busy`). Never because nothing was hit: then it is just pretty.
- Powers never hurt, never take, never move a player who does not steer into them: an air is a place, one walks in or not.
- What was woken sleeps again after a minute (land), so the next one finds something to do.
- Cheat: a forged place. The server casts from where `Mount` has her and cuts the aim to her reach; a forged size or power is not even asked for. Gain 0.
