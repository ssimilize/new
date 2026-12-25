# Suction Night (system `night`)

Muchlings come up the hill with vacuum cleaners, and everything one ever built makes them laugh until they roll down again. All one does is
move light. Design: `design/wild/home/NIGHT.md`; where `design/wild/HOME.md` says otherwise, that page wins. Numbers: `design/wild/home/night.py`.

**What is here:** the rules, the server, the client. Rules are stepped by the server ten times a second (`shared/Play`), the client draws what
`Look`, `News` and `Crowd` say. The ranch is never written to: a night happens in a copy (`shared/Field`, `shared/Light`).

| Module | What it is |
|---|---|
| `Rules` | all numbers: 14 kinds, 10 machines, 7 tricks, the 9 traits that were played through, speed, breath, reach, laughs |
| `Waves` | `Waves.of(night, guests?)`: who comes, when, on which way, in which size. Out of the number alone |
| `Light` | the ledger: thing, hand, air, sack, cart. `book:Sum() == book.total`, always |
| `Yard` | the ways from the gates to the bell, round what stands there: one for small feet, one for large |
| `Play` | one night step by step: who comes, laughs, sucks, what the machine asks, how it ends. The server and the specs step the same thing |
| `Field` | a ranch as the field of a night: bell, gates, what plays, what the giant lends, the table one has set |
| `Crowd` | who is where in twelve bytes, for `Net:Stream`, five times a second |
| server | the bell, who is in it (six riders at most, a guest brings six lights), news, pay, morning. The field is laid in a coroutine, a piece a step |
| client `Pull` | a finger on something that glows, and pull; a third of a second longer on the goal is one size more |
| client `World/Show`, `World/Head` | the quilt of dark, stitched ways, bell, rings of light, the machine; one Muchling: his hat says what makes him laugh |
| `Pay` | 75 stars a wave for 15 waves of a real day, half for 15 more, then none; only who moved a light in it (NUMBERS 17.4) |
| `Acts` | what a joke does besides the laugh; the 22 verbs of `chain` in twelve families |

Specs: `lune run labs/dreams/quick night/waves night/light night/yard night/acts night/play night/pay` (6 s), or `scripts/test -- night`.

## Decided here
- **Where the page and the simulation differ, the simulation counts**, because it was played: the wave with the machine has the heads of a wave
  of half its number and comes 1.4 times as slowly.
- `Waves` draws with our own `Rng`: the *rules* of night.py, not the same heads. Heads a wave, no trait counted: 7 at night 5, 10 at 50, 14 at
  200; night.py makes 6, 10, 13.
- **Played through** by the page's own simulation (`python labs/night/played.py 10`, 10 s; its yard, ways as lines, ledger and acts, our waves),
  nights won of 100:

  | Night | 1-2 | 3-5 | 6-12 | 15-24 | 30-42 | 50-65 | 90-105 | 150-200 |
  |---|---|---|---|---|---|---|---|---|
  | never moves a light | 100 | 47 | 65 | 10 | 5 | 20 | 0 | 0 |
  | moves it anywhere | 100 | 47 | 12 | 52 | 20 | 30 | 5 | 0 |
  | late | 100 | 97 | 88 | 88 | 60 | 70 | 38 | 35 |
  | well | 100 | 93 | 98 | 90 | 78 | 90 | 52 | 45 |

  The same shape as the page: watching wins, tapping does not. 20 to 40 plays a cell, so ten points up or down mean nothing; which single
  night is hard is still uneven (page, 14.3).
- The first night is written by hand, as the page tells it. Two ways, so that the light has somewhere to go.
- The other fourteen traits of the page are not in `Rules.TRAITS`: they come when their rule is built, else a night would promise what it does
  not do.
- **A row in `chain` may name its act.** The first verb gives 73 of the 121 finished things the act the page gives them. The other 48 need
  `act` in their row, which the contract already has (`Verbs.of(recipe) -> { verb, act, hears, says }`):
  bounce: foil_dog painted_palette fluff_pit spring_pond · wet: jelly_whale painted_wall · roll: jelly_gumball painted_can fluff_snowman
  spring_snail · ring: toon_gong clay_totem foil_striker moon_echo · throw: toon_swing jelly_soda jelly_clam clay_volcano clay_rocker foil_lift
  painted_swing moon_ufo · light: foil_rockets · room: jelly_aqua plush_bed plush_hammock plush_zip film_clapper fluff_globe moon_cheese
  moon_catcher lantern_hammock · music: foil_dance lantern_parade · spin: toon_sign film_door toon_hole · leaf: toon_tree clay_worms
  painted_sunflowers spring_bee spring_cherry · hug: clay_copy plush_roo foil_robot fluff_sheep lantern_stove spring_mole
- What is a kitten by nature costs one light to be awake; what one shrinks on purpose is free (`HOME.md` 4). A sleeping house may be slid down
  into a free kitten.
- The owner and whoever may build there (`Home:May`) may shrink anybody's thing: the light flies to whose it is. A stranger moves only her own
  light (`Light:Strange`), and what she lets go of is as she found it. A guest who leaves takes what is hers, never more than she brought.
- All light of a machine that laughs goes into one hand (`book:Tip(user)`): the server says whose.
- `Yard.new` takes about 20 ms on this PC for six gates and forty things: not in one frame on a phone or a full server. Split it when it is wired.

- `Play` in a true yard (`tests/play.spec`, 24 to 30 nights a cell), nights won: hands that look three of four from night 7 to 120; hands that
  never move a light half at 7-12, one in eight at 16-24, none after; hands that tap anywhere like those. No power as a post yet.
- **From the browser night** (`labs/webnight`), in `Rules` and `Play`:
  - *Beside itself*: a thing whose light lands while somebody it makes laugh is within 28 studs jokes further, one laugh stronger, for one
    more, and is hardly out of breath. Whom it sends down the hill bowls over all of his size and smaller behind him. Blind drawing gives nothing.
  - They come close before the joke (0.6 of its reach, never less than 4.8 studs); a hill and what is beside itself do not wait.
  - He polishes a thing as large as himself for two seconds first. The next wave comes 5 s after the yard is empty.
  - Two traits a night at most. One light more from night 25, two from 50.
- **A joke nobody laughed at stops the same one only once.** Else two old jokes hold the last one for ever and the night never ends.
- **Something new to see every five nights from 20 to 50** (`Rules.TRICKS`, one in each wave), all on bodies we have: 20 the umbrella (the first
  joke runs off it), 25 two on a rope (one rolls, so does the other), 30 the pillow (the thing dozes 8 s), 35 the sheet (halfway up stands a
  chair that was not there: bump it), 40 the parcel (runs, sucks nothing; who makes him laugh gets what is in it), 45 the big cousin (a hill:
  only a kitten tickles him), 50 the baron on foot (all hurry; he walks past every joke that is not beside itself).
- What stands beside a way reaches along it; over the grass it reaches as far as the straight line.
- Lights set before the first wave do not count as moved: the wave pays who plays, not who has set the table.

- **The picture rises while she stands still** and is hers again when she walks or looks around: back and up the more the larger the largest
  thing is, so that gong and piano stay in it on a phone.
- One thing of each way stays asleep when the table is set, so each way has four things and not three. A stranger may wake only what sleeps, and until night 5 nothing did: she could do nothing and was paid nothing (`labs/night/guest`).
- A parcel is part of what its wave pays (24 December, the lead's cheat list): whoever takes one has had that wave, also when the night is stopped before it is over. So parcels end with the thirty paid waves of a day. A wave one only watches, or that the table wins alone, still costs nothing.
- A guest is whoever rides in through a gate that is open for her: `Home:Open` is asked at every step and at every touch. When it says no she is out
  in the same moment; walked out through an open gate (80 studs, `Config.PUT` 72) she can touch nothing and is out after 3 s. Her light goes with her.
- A thing that is a kitten by nature sleeps without a light, so the first size a pull gives it is 0; everything else gets 1.
- The small bell plays three waves of the last won night and pays half.

- **From the toy in the browser** (`labs/webnight`, 5,000 nights; where the two differed the toy won): the moods' numbers; the first night takes no light
  (who carries one falls over the last step, the machine only asks again); the coat was three; a kitten tickles the machine herself (`Bump` with who = 0);
  a bump is not funny twice running. Not taken: who finds nothing at the bell crosses the grass to what still shines (there he turns round, his yard is two
  lanes), and "back door" opens two more ways instead of a cellar. Bots now: who looks wins 7 to 8 of 10 nights, who sits there none after night 15.

- **Somebody else's bell** (NUMBERS.md 21.8): whoever has won three nights at home may ring at a friend's, and from her own day 42 on at anybody's who is at home.
  The owner is asked once (20 s; ten minutes of quiet after a no or nothing; not while she builds) and rings with it. The night is the owner's next one, or up to
  five further on if the guest has come further. Everything else is the guest rule: her own six lights, stuffs once a day; a home she has never saved gives them once more.
  `homes` keeps whose, `wall` the last twelve nights with somebody, on both sides; the frame that shows one is home's. Friends who may help hear the bell.
- **The bell** hangs in the yard from step 3 of the home on and from the day `content/Opening` says (day 14). Until it has been rung once it trembles by itself
  every five seconds (HOME.md, minute 50). By day only the owner sees it: nobody else can ring it.

## Not done
Powers as posts, presents of the machine (toys, hats, beads), the endless bell, the doll's house, music that grows with the crowd.

## The evening before

From the day before the bell rings, and for whoever starts later until her first night is won, somebody's hat hangs on the bell of a yard with step 3 (`shared/Eve`).
At dusk, when she is at home with free hands, he comes for it, alone and a day too early (`client/World/Early`): he hops for the hat, sucks at the
workplace nearest to the bell, steps on the mushroom she was given (or what else plays, or it is the bell itself) and laughs until he rolls down the hill.
Then many small feet run far below, and stop. It is on her screen alone, once a night: nothing is taken, nothing is paid, the server knows nothing of it.

## Who may ask at a bell

Whoever hides somebody, wants no questions (`Folk:MayAsk`) or has said no three times to her today is not knocked at; the call to friends leaves the
hidden out. An owner who says yes from far away is told "Come home first.", and that is no no.
