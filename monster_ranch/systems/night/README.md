# Suction Night (system `night`)

Muchlings come up the hill with vacuum cleaners, and everything one ever built makes them laugh until they roll down again. All one does is
move light. Design: `design/wild/home/NIGHT.md`; where `design/wild/HOME.md` says otherwise, that page wins. Numbers: `design/wild/home/night.py`.

**What is here: the pure half.** No server, no client, nothing to see. The first playable yard is made for the browser (`labs/webnight`, a
helper of the lead); when that says what is fun, these rules take it over.

| Module | What it is |
|---|---|
| `Rules` | all numbers: 14 kinds, 10 machines, the 9 traits that were played through, speed, breath, reach, laughs |
| `Waves` | `Waves.of(night, guests?)`: who comes, when, on which way, in which size. Out of the number alone |
| `Light` | the ledger: thing, hand, air, sack, cart. `book:Sum() == book.total`, always |
| `Yard` | the ways from the gates to the bell, round what stands there: one for small feet, one for large |
| `Play` | one night step by step: who comes, laughs, sucks, what the machine asks, how it ends. The server and the specs step the same thing |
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
- Anybody may shrink anybody's thing: the light flies to whose it is. A guest who leaves takes what is hers, never more than she brought.
- All light of a machine that laughs goes into one hand (`book:Tip(user)`): the server says whose.
- `Yard.new` takes about 20 ms on this PC for six gates and forty things: not in one frame on a phone or a full server. Split it when it is wired.

- `Play` in a true yard (`tests/play.spec`), nights won by hands that look: 6-10 all, 15-30 four of five, 90 and later two of three; hands that tap
  anywhere: one of sixteen; hands that never move a light: none from night 15 on. The shape of the page, without any power as a post yet.
- What stands beside a way reaches along it; over the grass it reaches as far as the straight line.
- Lights set before the first wave do not count as moved: the wave pays who plays, not who has set the table.

## Not done
Server, client, powers as posts, saves, presents.
