# Ranch

The player comes home to a field of giants who have gathered stars, made wishes and grown into the skyline.
The whole loop, message by message: `design/CORE_LOOP.md`. Schemas: `src/shared/Contract.luau`.

## What the player sees

An own plot with pad, pond, seesaw and nest. A pile of stars that grew while the player was away: run into it and it bursts into the jar. Big Mama asleep on her hill, awake once a
day. Pets with thought bubbles. Keepsakes of finished worlds. The neighbours' giants along the horizon.

## Rules

| Rule | Numbers |
|---|---|
| Plots | 8 (`Sky.PLOTS`; the server holds 8 players), the lowest free one at the join, given back at the leave |
| Grazing | each second `0.009 x sqrt(points) x Worlds:StarValue(highest open place) x (1 + team shine + coats)`. Points: form (1 to 4) of each jumper + 1 for each line that lives here |
| Eight hours | online and away count the same into `grazed`; at 28,800 s the pile stops. Only a landed flight sets `grazed` to 0, never the collecting |
| Settling | the pile is counted up to now before anything in the formula changes, before a collect, a save, a leave |
| Big Mama | one jump for each UTC day, and once in the life of a ranch a second one on the same day: when `MAMA_AGAIN` own jumps have landed (minute 29 to 30 for a usual thumb, `scripts/play`). Ruler height: `Laws.metres(Laws.z(best) + 1)`, so a world above the best. Egg: size of the best place + 1, 4 at most. Opens nothing, is no record. The day is spent when her flight starts, not at the button |
| Morning wind | the first six landed flights of a UTC day pay double (factor 2), hers too |
| Wishes | from 8 eggs on; three open at a time, six paid for each UTC day; a new one comes with the next landing while open + paid < 6. Open ones stay over night |
| A wish pays | `Flight:Last` stars and one heart |
| Hearts | the gifts at 3, 8, 15, 30 belong to pets |

### The twelve wishes (rows in `Config.Wishes`; extension point)

| Kind | Granted by |
|---|---|
| `fly` | she flew along |
| `home` | she was on board and the egg came from her world's nest |
| `beat` | Full Beat, she jumped |
| `chain` | `run` of 15, she was on board |
| `fevers` | two Fevers in one climb, she was on board |
| `glow` | seven glow rings, she was on board |
| `bullseye` | Bullseye, she was on board |
| `duet` | her trick was part of a duet |
| `pat` | 8 strokes within a minute |
| `first` | she was the first jumper |
| `storm` | a charged egg, she was on board |
| `alone` | nobody flew along, she jumped, at least 90% of the best height |

A wish is only made when it can come true: her world is open, two seats for a duet, place 3 for a storm, a second pet for `fly`. No pet has two wishes.
A flight that the server settled itself grants wishes too; `Result` holds all that is needed.

## API (server)

```lua
Ranch:PlotOf(player): number?                       -- 1 to 8
Ranch:PlayerOn(plot: number): any?
Ranch:Pile(player): number                          -- stars on it now
Ranch:MamaAwake(player): boolean
Ranch:SpendMama(player)                             -- the opening flight was today's jump
Ranch:WindLeft(player): number
Ranch:RegisterVisitorView(name, fn: (player) -> { [string]: any }?) -- more for others to see: constellations, stickers

local plot = ctx:GetSystem("Ranch"):PlotOf(player)
```

On the client, for somebody else (the opening, the loading cover):

```lua
Ranch:BorrowMama(who): body?    -- off her hill, quilt away; nil while she is up, walking home or not built yet: ask again next frame
Ranch:MamaBack()                -- she walks home and lies down. Her own jump of the day is not touched by it
Ranch:Standing(): boolean        -- everything of the first picture is placed, and what fills it (`FIRST` in client/init) is a model and no plain block any more;
                                 -- the loading cover opens then (or after `Opening.Config.WAIT`), and only over such a ranch the first arrival flies in
```

`Ranch.Mama` calls `Seesaw:Launch` with `by "mama"`, body `bigmama` (fall 1.4 s), the player's crew, `flight = { opens = false, shine = whole team, egg = { size } }`, and returns the launch.

## What others see

`global.Ranch.plots.p<n> = { user, name, best, pages, pile, pets = { [line] = { kg, coat, rank, twins, gift, name, job } } }`. `kg` in two digits, `pile` 0 to 8 (hours, never the sum), `job` 0 home, 1 to 6 the place
in the jump, 7 to 9 the seat. A pet that is still in an unopened shell (`Eggs:Shell`) is left out. Only what changed is marked dirty, a plot at most once in 3 s. The jar, wishes and promise of others are not shown.

## Files

| File | Holds |
|---|---|
| `src/shared/Config.luau` | numbers, wishes, keepsakes. **Extension points: a wish, a keepsake is a row** |
| `src/shared/Rules.luau` | pure: `points(jump, kg)`, `rate(points, value, share)`, `graze(pile, grazed, seconds, rate) -> pile, grazed`, `pileHours`, `mamaHeight(best)`, `possible(kind, line, state)`, `wish(rng, wishes, state)`, `granted(wish, result, best)`, `petView`, `roughKg` |
| `src/shared/Text.luau` | Spanish, Portuguese |
| `src/shared/Stones.luau` | the stepping stones: the recipe of the paths and the tune on them |
| `src/shared/Lawn.luau`, `src/shared/Gate.luau` | the tones of the meadow (what throws shade, where it is worn: `OVER`), where head, ears and eyes of the gate sit |
| `src/shared/Homes.luau` | a ranch as somebody has it, for the scenes |
| `src/shared/Kit/` | the shapes: `plot`, `pile`, `pond`, `mama`, `keepsakes`, `odd` ... |
| `src/server/init.luau` | plots, pile, day, wishes, public view |
| `src/client/init.luau` | the player's place, the one step for everything, what is heard and asked |
| `src/client/World/Ask.luau` | an action that is asked again until the server answers |
| `World/Slices.luau` | building in pieces of a millisecond |
| `World/Ground.luau`, `World/Plot.luau` | what stands on every ranch; flower, socks, bell |
| `World/Cat.luau` | the gate is a cat: eyes follow who comes within 48 studs, ears twitch, she blinks and purrs over whoever walks through |
| `World/Pile.luau`, `World/Mama.luau`, `World/Wishes.luau` | the pile, Big Mama, the bubbles |
| `World/Neighbours.luau` | the others: far 7 things, near a ranch, 6, 9 or 12 bodies by quality; who is out for a walk (`global.Rides.riders`) is not at home |
| `World/Keepsakes.luau`, `World/Marks.luau` | nine shows of ten seconds, and where they stand |
| `World/Morning.luau`, `World/Small.luau` | the first minute of a day; fish, frog king, bell, footprints, belly |
| `World/Odd.luau` | thirteen things nobody asked for. **Extension point: a function in `THINGS`** |
| `World/Growth.luau` | what comes with 6, 12, 24, 36 lines and 3, 9 pages. **Extension point: a row in `STEPS`** |
| `World/Sky.luau` | weather of the first world, evening, night, lanterns. **Extension point: a row in `WEATHER`** |
| `World/Friends.luau`, `World/Toss.luau` | borrowing pets of the herd; small things that fly |

## The client

- **At once.** Everything a finger does shows in its frame. The pile bursts with `Rules.graze(save.pile, save.grazed, now - save.at, session.Ranch.rate)`, the answer corrects it quietly. Mama's jump
  runs through `Seesaw:Launch`, the server is asked behind it.
- **Pets that play along** are borrowed through `Friends` and given back when their time is over, when the seesaw calls or when a finger wants them. Who is in the team is never asked, so a jump never waits.
- **She comes to meet you.** Whoever comes home is met by the first of the team (`greet` in `init.luau`): she waits near by while the loading cover is closed (`ReplicatedFirst` attribute `Covered`), then runs
  past the player and waves into the first picture. Without a team the nearest small pet within 35 studs does it (`greeter`). Giants are seen anyway. The seesaw may have her at any time. While the cover is closed the slices take 12 ms of a frame, so the ranch stands sooner.
- **The first arrival of a session flies in** (`Home.Glide`, 2.6 s): from Big Mama's face, above the biggest pet that lies there, over the meadow to the place behind the player. The first step ends it, and there is none when the cover opens before everything stands. Only behind a
  loading cover, with motion on, and for whoever has flown before; every later arrival is there at once. Who greets sets off in its second half.
- **The first picture** (`Ground.LOOK`, `Home.View`): Big Mama's face left beside the round buttons, the gate in the middle, the tower right. The spec holds it there.
- **The first picture is kept clear.** A butterfly takes a head for a flower only after 14 s without a step (`PERCH`), the scarecrow stands behind the run-up and not before the medal shelf.
- **The opening has the picture.** Until `profile.Opening.done` the mole stays down, no butterfly sits on the player, and they keep 15 studs from the camera (`shy` in `World/Odd.luau`).
- **Weight is felt.** Fence, daisies and gnome hop when a giant lands: `own:Put(name, at, { hop = true })` gives a thing that stands still to `Stage.Ground`.
- **Nothing presses.** No text says how long the player was away, nothing counts down, nothing is lost. A pile that is full just stays.
- **Day.** 780 seconds of server time: day, from 560 evening, 625 night, 735 dawn, the same for everybody; who has never flown stays in the day. A small pet walks to each lantern and switches it on; without pets they light themselves, and who comes home late finds them burning.
  A lit lamp (`Sky:_shine`) is a glowing bulb (`toon/lantern_light`, Neon), a ball of light around it, a warm spot on the grass and, on the nearest, a real light; a dark one is pale glass (`toon/lantern_glass`). The ball and the light are orange (`WARM`), not yellow: over the blue night the engine turns yellow into white.
  In the evening its glow is thin (`dusk`), at night full (`clear`): on a meadow that is still bright a full glow is a white patch.
  Whoever flies takes neither night nor weather along.
- **Evening light.** The sun stays at 15.2 o'clock: lower, and the meadow mirrors it as a white sheet. Violet shade, half-orange light: green under full orange looks like army green.
- **Morning light.** The first minute of a day has the sun at 8.4 o'clock and a cream tint with violet shade; the dawn of the day before it is the same, a little paler (`Morning.GOLD`, `Sky`).
- **Socks** are five pieces of wool, each colour a tube of its own: a border painted into one tube frays when the shade cuts through it.
- **Free ground.** Nothing of the ranch stands before the medal shelf: the gnome does not haunt its diagonal, the snail walks behind the pond. The line from the spawn to the gate is free too: the board with the name is in the first picture.
- **Hats of others.** Guests wear what `home.row.hats` says, put on by `Toys:_parts().hats` and fitted again when they grow (`Neighbours:_hat`).
- **Weather** is `Eggs.Weather.over(1, ...)`: the storm over the eggs of the first world. Rain keeps footprints full (`Small.wet`), wind turns the socks (`Plot.gust`).
- **The meadow** is one painted sheet (`toon/lawn`) with flat drawings on it (`toon/turf`). Colours sit on corners, so tones run softly; a new big thing gets a row in `Lawn.OVER`: shade under it, no
  clover in it. Ticks in the grass lie beside each other: a fan from one foot reads as an arrow. Small things (stones, daisies) are painted the same way, without an ink shell: that is what they cost a third for.
- **She woke again**: `Mama:_greet` yawns so that hats fly, and one picture stands over her until she jumps.
- **Light.** Stars of the pile are solid, only a few have a small core of Neon: as Neon they would burn into one yellow blob. Neon made by hand takes its colour from `Craft.Glow.colour`.
- **Before the lens** stands the pet and nothing bigger: the daisies near the spawn are small. A burst pile throws only gold, no dust.
- **Growth.** What is there at the join just stands there. What is new falls from the sky with confetti.
- **Cues** `PileBurst`, `WishShown`, `WishGranted`, `MamaStirred`, `CameHome`. Screen: `Wishes`. Its button exists from the eighth egg on.
- **For scenes and specs**: `Ranch:_parts()` gives every piece above; `parts.air:Hour("night")`, `parts.air:Weather("frost" or false)`.

## Budget

| | Allowed | Now |
|---|---|---|
| Parts of the own plot | 160 | under it with all nine keepsakes' lawn, growth and odd things (spec) |
| A near neighbour, a far one | 68, 12 | in the spec |
| Script a frame | 0.5 ms | about 0.45 ms in Lune, not compiled, on a busy PC, with everything there is |
| One keepsake | 2,500 triangles | 786 to 2,320 |

Slow things (`EVERY` in Odd) move every second to eighth frame, and every frame for four seconds after a touch.

## Tests

`rules.spec`, `contract.spec`, `server.spec`: the server half. Client, each on its own (`lune run scripts/test -- ranch/client_odd`):

| Spec | Proves |
|---|---|
| `client_arrive` | the first picture, who greets in it, the flight in |
| `client` | the spawn, `Standing`, the burst in the frame, nine sizes, the socks |
| `client_pile` | slow and lossy server: no star twice, none lost |
| `client_mama` | leap in the frame of the tap, one jump with a lossy server, ten times without a leak, no seesaw, lent three times |
| `client_wishes` | twelve kinds in three languages, granting, the screen, ten times |
| `client_neighbours` | far and near, twelve bodies, their flights, their hats, ten visitors |
| `client_keepsakes`, `_middle`, `_last`, `_leak` | nine shows, three a file; guests go home; ten rounds that the seesaw ends, without a leak (`Keepsakes.luau`: what they share) |
| `client_small` | fish, frog, bell, prints, belly, morning |
| `client_odd` | thirteen odd things, what hops under a giant |
| `client_near` | feet that play, mole and butterfly, both hidden during the opening, what flies keeps off the camera, the round grass |
| `client_grows` | growth, ten kinds of weather |
| `client_lamps` | pets light the lanterns, dawn puts them out, whoever comes home late finds them burning |
| `client_proof` | pad, left hand, calm motion, nothing left in English, ten collects, script time |

Scenes (`preview/`): `ranch_first` (what a new player sees, day and evening), `ranch_gate`, `ranch_rich`, `ranch_home`, `ranch_pile`, `ranch_mama`, `ranch_wishes`, `ranch_neighbours`, `ranch_rest_new` and `ranch_rest_new2` (grown new pets sit, lie, sleep, eat; put a new line there), `ranch_keepsakes` (three files), `ranch_morning`, `ranch_odd`, `ranch_grows` and `ranch_grows2`, `ranch_sky`, `ranch_lamps`, `ranch_welcome` (the flight in), `ranch_kit`.
