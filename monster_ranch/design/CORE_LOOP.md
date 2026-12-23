# The core loop: contract between six systems

`pets`, `worlds`, `eggs`, `flight`, `seesaw`, `ranch`. The rules of the game are in `design/fathom/systems.json`,
every shared formula in `content/Laws.luau`; this page says who does what, who tells whom, and what happens when
something is late, lost or forged. Payload schemas are in each `src/shared/Contract.luau`, function signatures in
each `README.md`. Where the design left something open or contradicts itself, section 11 says what was decided.

## 1. One jump, from tap to fed pet

"At once" is the frame of the touch. Client steps never wait for the answer beside them.

| # | Player and client, at once | Message | Server does | Answer |
|---|---|---|---|---|
| 1 | Taps Jump. Pets run up the ramp; team, falls and seed are known already (replicated) | `Seesaw.Jump { id }` | Not busy? Copies team and kilograms, spends the seed, deals the next one | `Launch { id, seed, by, jumpers, crew, ruler, last }` |
| 2 | Taps each landing: word, dust, drum. Grades itself with `Laws.grade` | none | waits | |
| 3 | Last landing: plank snaps, body flies. Builds the course from its own `base`. Climb time 0 is the landing | `Seesaw.Taps { id, taps }`, up to 0.15 s later | Grades the taps, checks the clock, `base = ruler x beat`, `Flight:Fly` | `{ grades, beat, full, flight = Plan }` |
| 4 | Steers. Catches count on the client's own judge: sound, trail, chain, Fever | `Flight.Report { id, leg = 1, way, caught, hit?, used? }` every 0.4 s | Judges against the same course | `{ at }` |
| 5 | Climb ends. Caught rings fire one by one (2 s), height counts up | `Flight.Top { id, t, way, caught, ... }` | Fixes the height, `Worlds:Reach` opens places | `{ metres, place, rings, record, opened, nest }` |
| 6 | Nests on the ladder. Tap one, or 4 s pass and the default is taken. Tips over into the dive | `Flight.Pick { id, nest, coat? }` | Checks the nest was passed and the weather is there | `{ nest, coat, size, seconds }` |
| 7 | Steers through glow rings and cell. Odds on the shell change with each | `Flight.Report { leg = 2 }` every 0.4 s | Judges against the dive | `{ at }` |
| 8 | Pad ring closes, taps or not. Lands, egg lies there, stars pour into the jar | `Flight.Land { id, way, caught, tap? }` | **One step without a pause**: close the flight, pay, draw, count, ask for a save | `Result` with `egg` |
| 9 | Three taps on the egg (none after a Bullseye), the hatch show | `Eggs.Open {}` | Clears the shell | |
| 10 | Holds the thumb on a pet: stars pour, she swells, the flag climbs | `Pets.Feed { line, stars }` every 0.25 s and on release | Takes at most what is in the jar | `{ fed, jar, kg, form }` |

Steps 1 to 3 take 2.0 s of run-up + the falls (2.6 s with one pet, 5.5 s with six), 4 takes 12 to 25.5 s,
5 and 6 up to 6 s, 7 takes 8 to 16 s.

### Late, lost, forged

| Message | Late | Lost (request fails) | Forged |
|---|---|---|---|
| `Seesaw.Jump` | Nothing visible waits for it. The client uses the replicated seed and team | Repeat with the same `id`: the running launch is answered again, nothing starts twice | Only a number travels. A wrong one starts the server's own next flight |
| `Seesaw.Taps` | No tap counts as Good. No message 10 s after the last landing: the launch ends, no flight, no loss | Repeat | More taps than jumpers are dropped, missing ones are Good. Earlier than 0.4 s before the last landing: all Good |
| `Flight.Report` | Course time is in the message, so its arrival does not matter. A time more than 1.0 s ahead of the server's clock is left for later | The next report carries everything since the last `at` | Section 5 |
| `Flight.Top` | Same | Repeat; the first answer is given again | `t` before the planned end is taken as it is and gives a lower top (section 6). After it: `{ wait }`, or cut to the plan |
| `Flight.Pick` | Default nest when `Land` arrives first | Repeat | A nest that was not passed becomes the default; weather that is not there becomes the server's own |
| `Flight.Land` | Same | Repeat; the kept Result is given again, **never paid twice** | Too early: `{ wait = seconds }`, the client sends it again after that |
| `Eggs.Open` | The shell stays in the save, the show plays again next time | Same | Nothing to gain: she moved in at step 8 |
| `Pets.Feed` | Kilograms were shown already, the answer corrects them | Stars stay in the jar and are added to the next call | More than the jar holds: takes what is there |

When client and server disagree the answer wins, quietly: the number counts to the server's value, no message.
A first answer with another `base` than the client's own (only after a broken clock) rebuilds the course at once.

## 2. Ownership: one writer for each thing

| Thing | Writer | Others use |
|---|---|---|
| Jar of stars | pets | `Pets:AddStars`, `Pets:TakeStars` |
| Eaten, rank, twins, coats, look, name, hearts, form shown, team | pets | `Pets:Welcome`, `AddHearts`, `StarBirth` |
| Bought places and seats, the running launch, taps, beat, ruler | seesaw | `Seesaw:Launch`, `Seesaw:Ruler` |
| Ids and seeds of flights, course, judge, tricks, height of this flight, sum it pays, flyers others see | flight | `Flight:Fly`, `Flight:Spend` |
| Egg size, odds, the draw, promise counter, weather, last shell, book (computed from the pets) | eggs | `Eggs:Draw`, `Eggs:Weather` |
| Highest open place, best height, pages, medals, worth of a star for this player, sky rule and art of a place | worlds | `Worlds:Reach`, `Worlds:StarValue` |
| Plot, pile, Big Mama's day, wind, wishes, what a ranch shows to others | ranch | `Ranch:PlotOf` |

On the client: `pets` owns the bodies of the player's own pets and lends them (seesaw and flight borrow, then give
back), `worlds` owns everything that is sky, `flight` owns the flyer, `ranch` owns plots and other players' pets.

## 3. Start order, dependencies, providers, topics

`pets -> worlds -> eggs -> flight -> seesaw -> ranch`; nothing points back.

| System | Dependencies | Calls | Offers for later systems |
|---|---|---|---|
| pets | none | | `RegisterPlaces`, `RegisterSeats` (used by seesaw) |
| worlds | Pets | `Pets:Has` | |
| eggs | Pets, Worlds | `Pets:Welcome`, `Worlds:Highest` | `RegisterOdds` |
| flight | Pets, Worlds, Eggs | `Pets:Shine / AddStars`, `Worlds:Reach / StarValue`, `Eggs:Draw / DefaultNest / Weather` | `RegisterStarFactor`, `RegisterStarShare` |
| seesaw | Pets, Worlds, Flight | `Pets:Team / Kg / TakeStars`, `Worlds:Highest`, `Flight:Spend / Clear / Fly` | `RegisterGuest`, `Seesaw:Launch` |
| ranch | all five | `Seesaw:Launch`, `Pets:AddStars / AddHearts`, `Eggs:Shell` | `RegisterVisitorView` |

| Topic | Heard by |
|---|---|
| `Pets.Changed { what }` | ranch (its public view, settles the grazing before the rate changes) |
| `Pets.Arrived { line }` | worlds (page complete?) |
| `Pets.Twin`, `Fed`, `Grown` | later systems, analytics |
| `Worlds.Opened { place }` | ranch (grazing rate) |
| `Worlds.Record`, `PageDone`, `Medal` | ranch (view, keepsakes), later together (marks) |
| `Seesaw.Launched`, `Bought` | later opening |
| `Flight.Landed Result` | worlds (medals), ranch (wind used, pile clock, wishes) |
| `Eggs.Drawn Shell` | later systems, analytics |

A topic is told after the fact and never asks: nobody may change the running step from a handler.

### Flights with another source of height

Everything that throws a player uses the same two doors; only the options differ (types in the READMEs).

| Who | Door | Options |
|---|---|---|
| Normal jump | `Seesaw.Jump` | none |
| Big Mama (ranch) | `Seesaw:Launch` | `by "mama"`, jumper body `bigmama`, `base` one z above the best, `opens = false`, egg one size above the own |
| Opening flight | `Seesaw:Launch` | `by "opening"`, `script` with fixed seconds, `pay = 240`, `opens = false`, `egg.line = "staticat"` |
| Guest jumper | `Seesaw:RegisterGuest` | one more jumper with the kilograms of the owner's heaviest |
| Star Birth | `Seesaw:Launch` | `flight = false`, `done(player, grades, beat)`: ramp and taps without a flight |
| Great Launch, weekly course | `Flight:Fly` | own `base` and `seed`, `factor = 2`, or fixed crew, `seconds = 24`, `pay = 0`, `egg = false` |

### Building all six at once

- Each contract is complete, so every topic, event and action name exists from the first day. Names, payloads and signatures
  change only through the lead, in this file and the README together.
- Server specs put neighbours in as `stubs = { Pets = {...} }` with the signatures of their README, as few methods as needed.
- A client module declares no `Dependencies`: it asks `ctx:Get("Pets")` when it needs it and does without when it is nil. A plain
  body of its own stands in for a borrowed one, so every system can be played and pictured alone.
- When all six are in, one spec boots them together and flies ten rounds: the first thing the lead writes after the merge.

## 4. The course

A course is a pure function of the plan: `Course.climb(plan)` and `Course.dive(plan, metres, coat)`. Both sides
build it and never send it. All of it is placed by **time**, so it plays the same at 50 m and at 400 km.

`Course = { seconds, items = { Item }, line }`, items sorted by `t`, then by number of birth; the index is the item number.
`line` holds the ring line as a point for every sixteenth (0.125 s): `Course.lineAt(course, t)`.

| Field | Meaning |
|---|---|
| `t` | course time in seconds, two decimals: the one moment when the item passes the flyer. None before 1.0 s |
| `kind` | `star`, `ring`, `hazard` on the climb; `glow`, `cell` on the dive |
| `x`, `y` | place in the window, one decimal: x -14 to 14, y -8 to 8; the middle is 0, 0 |
| `place` | world or zone it hangs in: `Laws.place` of `Laws.climbAt(t / seconds, top)` |
| `value` | star: `Laws.starValue(place)`. Everything else 0 |
| `line` | true when it hangs on the ring line (Bolt takes it) |
| `spare` | star beside others at the same moment: a gift, not counted in "caught out of" |
| `hazard`, `size` | hazard: its kind; hazard and cell: radius in studs |
| `gate` | ring in the hole of a floor: the number of the world behind it |
| `stay` | cell: 3 s from `t` on |

- Climb: `Laws.climbSeconds(top)`, whole bars of 2 s. A world is a verse: its gate ring in the middle with a jewel of eight stars, its own signature
  phrase, phrases as question and answer (the same shape mirrored), and a run back to the middle into the next gate, which breaks on a beat.
- Rings and hazards hang on eighths, stars on sixteenths: 7 to 10 stars and 1.1 to 1.45 rings a second, 2 to 12 hazards of the kind of that place.
- Dive: `Laws.diveSeconds`; 8 glow rings; with weather one cell opposite glow rings 3 to 5, radius 5 studs.
- Reach: star 3 studs, ring and glow ring 4 studs, measured at the item's own `t`.
- **Same result on every machine**: `base` is rounded to 5 significant digits before anything is built, `t` to 0.01,
  `x` and `y` to 0.1; sorting and branching use rounded numbers only. Random numbers come from `Packages.Rng` with
  `Rng.seed(seed, "climb")` and `Rng.seed(seed, "dive")`, in one fixed order.

## 5. The judge

The client reports its way: a sample `t, x, y` every 0.2 s, two new samples in each call. It decides a catch at the
item's own `t`, with the body's place **interpolated between the two frames around it**.

The server walks items and samples in order of time and accepts a claimed catch when the body could have been there:

1. From the last accepted sample to the item, from the last item caught to it, and from it to the next sample: distance <= 60 studs/s x time + reach + slack.
2. The slack is 1.5 studs for a sample and 0 for an item. A Bolt between two points lets the body start from the line.
3. The last sample is at most 0.5 s older than the item. No way, no stars.
4. A reported point the body could not reach is not an offence: the judged body follows it at 60 studs/s.
5. Each item counts once, and only when its `t` is covered by the call it comes in.
6. The cell counts when the samples inside its radius + slack span 1.2 s without a break (the client asks for 1.5 s).

Chain, Fever and payment run in one pure module (`Tally`) on both sides, fed item by item. Only steps 1 to 6 differ:
the client knows, the server checks.

Measured on the real courses with all tricks, hazards and sky rules: of 4,200 honest flights at 60, 45, 30 and 20 frames with 250 ms of lag, 10%
lost calls and hitches 4,197 were paid in full, the other three were 2 stars short. No forgery in `judge.spec` pays more than the best pilot.
Judging a catch at the frame *after* its moment instead refused catches in 14 of 400 flights at 30 frames a second, even
with 2 studs of slack: the interpolation is part of the contract.

### Chain and Fever

- Ring caught: chain + 1. Ring missed or hazard hit: chain halved, rounded down. A Full Beat starts it at 5.
- Chain 10: Fever for 5 s from that ring's `t`, chain back to 0. Fever while Fever runs adds its seconds at the end.
- In Fever a star counts twice and has twice the reach (6 studs).
- `run` counts like the chain but never goes back to 0 at Fever: the best `run` is what "a chain of 15" means.

### The twelve tricks

A use is `{ slot, t }`. It counts when the slot is on board and at least the cooldown (course time, 0.2 s of grace) has
passed. An effect holds for items whose `t` lies in its time window. Duet: a second trick within 2 s; both effects get
half as much again, the first one from the moment of the second. Counts are rounded up (2 -> 3, 3 -> 5, 5 -> 8).

| Trick | Judge |
|---|---|
| Bolt | Rings and stars with `line` in the window are caught without a check, hazards are gone. Way is not checked; afterwards the body stands on the ring line |
| Updraft | At once n caught rings: chain, run and height. Not items |
| Copycat | The last trick another crew pet used on this flight, at her own strength. None yet: Echo for her `values` |
| Comet | Fever from `t` on, chain stays as it is |
| Bubble | The next n hazards that touch the body within 8 s are swallowed: a claimed `hit` pays 3 stars and breaks nothing |
| Big rings | Ring reach x `FLOAT_SCALE` |
| Black hole | Stars are caught from anywhere in the window |
| Slam | Every hazard in the window is smashed without a claim and pays 2 stars |
| Lasso | The next n rings are caught from anywhere |
| Slow cloud | Real time runs on, course time at half speed: the window is half as long in course time, and the body may move 120 studs a second of course time. 2, 3, 4 or 5 s: the course comes back on an eighth, so it stays on the music |
| Bloom | Stars are worth double, on top of Fever |
| Echo | A catch also counts at -x |

Stars out of hazards are worth `Laws.starValue` of the hazard's place, doubled by Fever and Bloom like any other.

### Hazards

A hit is claimed by the client (`hit`): chain halved, 0.6 s of wobble, never a loss. What it does to the steering (shove,
bounce, tangle, blot) is the client's business. The judge allows for it: within 0.6 s after a claimed hit the
body may move further by `SHOVE[kind]` studs (cloud 6, wall 28, balloon 4, meteor 6, others 0). An unclaimed hit is the same
as a clean flight, which is what the course holds at most.

### Sky rules

| Rule | Course and judge |
|---|---|
| Night, Upside Down | Nothing: only picture and steering change |
| Heavy Air | Twice as many star places while in that zone; the body's speed limit stays |
| Storm Season | Hazards are pillars; every dive has a cell |
| No Ceiling | When the top lies there: course of 60 s, `Top.t` is the third missed ring, rings push without the limit of 25 |
| Twin Planks | As Echo, all the time |
| Tiny Planet | Distances across are measured round a ring of 28 studs |
| Tide | The swing of 8 studs every 6 s is added to `x` of the items when the course is built |

## 6. Height and payment

- `base` = `Laws.ruler(kg, crew)` x beat, or the launch's own. `metres` = `base` x `Laws.ringPush(rings)`, rings = caught +
  Updrafts. It opens places (`opens`), sets the egg's size and the record.
- Ended early (player gone in the climb, or `Top.t` before the plan where no No Ceiling holds): `metres` = `Laws.metres(Laws.climbAt(t / seconds, top))`,
  no push from rings. No nest above it.
- `plain` = sum over caught stars of `Worlds:StarValue(player, place)` x 2 in Fever x 2 in Bloom.
- `stars` = floor(`plain` x (1 + shine + coats + shares) x 1.1 with a Bullseye x factors). Shine and coats are **added** in
  one pot; morning wind and the Great Launch are factors. `pay` in the options replaces all of it.
- The multiplier is fixed at the start and part of the plan, so the counter on the screen shows what will be paid.

Order inside `Land`: mark the flight closed and keep the Result, `Pets:AddStars`, `Eggs:Draw` (which calls `Pets:Welcome`),
publish `Flight.Landed`, `ctx:RequestSave`. Nothing in it may yield. Closing first means an error can cost a
player an egg once, but can never pay twice.

## 7. Save

One profile per player holds all sections, so step 8 is one write. All versions start at 1.

| Section | Default | Why |
|---|---|---|
| `Pets` | `jar = 0` | the only currency |
| | `pets = {}` by line: `{ eaten = 0, rank = 0, twins = 0, coats = {}, worn = false, name = false, hearts = 0, gift = 0, shown = 1 }` | the bowl (eaten, rank) is what a swap trades; the rest is hers. `shown` = highest form whose long show was seen. Weight, form, family and shine are computed |
| | `team = { jump = {}, fly = {} }` | "Jump repeats the last team" |
| `Seesaw` | `places = 1`, `seats = 1` | seat 1 is free but counts only with a second pet |
| `Flight` | `flights = 0`, `last = 0` | first flights are special to other systems; `last` = `plain x (1 + shares)` of the last flight, the price of a wish |
| `Eggs` | `hatched = 0`, `misses = 0`, `shell = false` | wishes start at 8 eggs; the promise; an egg that was drawn but not seen opening |
| `Worlds` | `open = 1`, `best = 0`, `pages = {}`, `medals = {}` | `open` is kept beside `best` because it must never fall when a floor is tuned; pages as list of places; medals by rule id |
| `Ranch` | `pile = 0`, `grazed = 0`, `at = 0` | pile up to `at`; `grazed` = seconds since the last landing, 28,800 at most |
| | `mama = 0`, `wind = { day = 0, used = 0 }` | UTC day numbers |
| | `wishes = {}`, `granted = { day = 0, paid = 0 }` | three open wishes `{ line, kind, place? }`, six a day |

Not saved: running launch, running flight, seeds, plot. A book page is not saved either: it is read off the pets, so
it can never disagree with them.

## 8. What is replicated

| Path | Holds | Size, how often |
|---|---|---|
| `profile.<System>` to the owner | the sections above | about 5 kB with 36 pets once; then single pets, 100 B |
| `session.Flight` to the owner | `next = { id, seed }`, `running = false` or `{ id, by, leg }` | 60 B, 3 times a flight |
| `session.Seesaw` to the owner | `guest = false` or `{ name, line, fall, kg }`, `places`, `seats` (usable now) | when it changes |
| `session.Ranch` to the owner | `plot`, `windLeft`, `mama = true/false` | when it changes |
| `global.Flight.flyers.u<id>` to all | `{ at, top, seconds, leg, crew }`; nil after landing | 90 B, 3 times a flight |
| `global.Ranch.plots.p<n>` to all | `{ user, name, best, pages, pile, pets }`; a pet = `{ kg, coat, rank, twins, gift, name, job }` | kg in 2 digits, pile in 9 steps; at most one update in 3 s for a plot, only what changed |

Another player's climb is drawn from `flyers` with `Laws.climbAt`; the way they steer is not sent. The next seed is known to
its owner before the jump: that removes the only wait in the loop and gives nothing away that the client would not know
2 seconds later. The seed of the **egg** never leaves the server.

## 9. Traffic for one player

| Phase | Calls a second | Up | Down |
|---|---|---|---|
| Launch | 2 calls in 3 to 6 s | 100 B | 400 B |
| Steering | 2.5 | 0.4 kB/s | 0.2 kB/s |
| Top, nest, landing | 3 calls in 6 s | 400 B | 700 B |
| Feeding | 4 for 1 to 5 s | 0.3 kB/s | 0.6 kB/s |
| Others, 8 players on the server | 1.5 patches | 0 | 0.2 kB/s |
| **Average over a cycle of 55 s** | **2** | **0.3 kB/s** | **0.4 kB/s** |

Judging one report touches about 4 items and 2 samples; a server with 8 flyers judges 20 reports a second.

## 10. Cheats, and what happens at the edges

| Laziest cheat | Most it gains | What stops it |
|---|---|---|
| Send taps of 0 ms | 15% height and a chain of 5 | Accepted: a drum machine can do it too |
| Taps before the pets landed | Nothing: all Good | Server clock |
| Claim every star | Nothing without a way; with a forged way at most the perfect pilot's sum | Judge 1 to 3 |
| Hide misses and hits | Nothing: a ring that is not claimed is missed; without hits a clean flight | Items are walked in order |
| Use tricks all the time, or tricks not on board | Nothing | Cooldown, crew of the plan |
| Report the climb in one second | Nothing: `{ wait }` | Clock, 1 s of grace |
| Send `Land` twice | Nothing | Closed flight, kept Result |
| Ask for a far nest or a storm | Nothing: default nest, real weather | `Eggs:Weather` from the server clock |
| Leave after seeing a bad course | One flight's time | The seed is spent, the egg is paid at that height |
| Leave on seeing the egg | Nothing | Drawn and saved in the same step |
| Hop for the promise | One count for each flight that crossed the third ring's time | `counts` in the Result |
| Launch twice at once | Nothing | One launch or flight for each player |
| Change weight in the air | Nothing | Kilograms are copied at Jump |
| Feed more than the jar, or -1 | Nothing | Schema and clamp |
| Collect the pile from afar | 5 seconds of walking | Not worth a check |
| Clock of the device | Nothing | Server days and hours |

**A second flight at the same moment.** The same `id` gets the same answer. Another one is refused with "You are still
in the air." unless the first is only waiting for its `Land` and its dive is over: then it is settled first.

**The player leaves.** On `Kernel.PlayerLeaving`, when every system still runs, flight settles: stars judged so far,
rings and height as in section 6, default nest when none was picked, no Bullseye. The egg is drawn, the shell stays
in the save, and she hatches in the nest at home when the player comes back. Before `Taps` there is no flight and nothing to settle.

**Server shutdown.** The kernel sends every player through the same door and saves. A crash loses the running flight and
what was not saved in the last 90 seconds; a landing asks for a save at once.

**Rejoin.** New session, new ids and seeds. The client never resumes a flight. A shell that was not opened wobbles in
the nest; the pile has grown.

**The phone sleeps.** 30 s without a call, or 180 s in all, and the server settles the flight as if the player had
left and sends `Flight.Settled`. A later call gets `{ gone = true }`; the client goes home to the egg.

**A system fails to start.** The kernel switches off what depends on it. Without ranch the loop still runs.

## 11. Decided here

| Question | Decision | Rejected, and why |
|---|---|---|
| Six jumpers "take about 3.5 s", but "the next leaves 0.45 s before the last one lands" gives 1.95 s and taps 0.1 s apart | Next leaves 0.15 s before: 3.45 s, taps 0.4 to 0.75 s apart | 0.45: two Perfect windows would nearly touch |
| "A chain of 15", but a chain starts anew at 10 | `run` counts on through Fever | Two Fevers: is another wish already |
| Coats "+1% to all stars", shine "multiplies all stars" | One pot, added | Two factors: 79 times the stars at the very end instead of 21; the simulation reckoned with one factor of about 20 |
| Who picks the nest | `Flight.Pick`; eggs decides what is allowed | `Eggs.Pick`: two systems would hold the state of one flight |
| Coats and the book | Stored once, on the pet; the book is computed | A copy in eggs: two truths |
| Seed | Dealt one flight ahead and replicated | In the answer to Jump: slow phones would wait |
| Ruler | Seesaw computes and draws it | Ranch, as in systems.json: it would need seesaw's rules |
| Way | Samples 5 times a second, sent in pairs | A call for each sample: twice the calls, same accuracy |
| What a night's pile is worth | 0.009 a second: about 9 flights in every world, 14 in Deep Sky | 0.0028: measured on real courses it was worth 3 flights |
| Lost reports | Every call holds all since the last answered one | Unreliable events: the kernel has none, and gaps would cost stars |

Parked: resuming a flight after a rejoin, watching another player's steering, replays, an own sum for each star on the server's
screen, buying outside the seesaw.
