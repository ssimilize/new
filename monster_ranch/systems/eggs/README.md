# Eggs

Every flight brings one egg home from a nest the player chose, with its odds written on the shell and improved by the way down.
The whole loop, message by message: `design/CORE_LOOP.md`. Schemas: `src/shared/Contract.luau`.

## What the player sees

A ladder of nests at the top of the climb, shadows of the lines that are still missing in each, clouds over the ones with weather. On the
dive the odds on the shell change with every glow ring. On the pad three taps, light in the cracks, and a wet newborn or a twin.
At home: the book with nine pages of four lines, Big Mama's promise on the nest, a sky forecast.

## Rules

| Rule | Numbers |
|---|---|
| One egg a flight | from the nest of a world 1 to 9 that was passed: `nest <= min(place reached, 9)` |
| Default nest | the highest passed nest where a common, uncommon or rare line is missing; then the highest where only the legendary is; else the highest |
| Size by the place reached | 1 small: places 1 and 2; 2 middle: 3 and 4; 3 big: 5 and 6; 4 giant: 7 and above. A launch may set it |
| Odds in percent, common / uncommon / rare / legendary | small 72 / 24 / 3.9 / 0.1; middle 64 / 29 / 6.7 / 0.3; big 56 / 33 / 10.4 / 0.6; giant 48 / 36 / 15 / 1 |
| The second pet | is never a twin: while one single line lives on the ranch, an egg that would be her becomes the uncommon line of the same nest. So her world says 0 / 96 / 3.9 / 0.1 on a small egg; rare and legendary keep their odds, other nests keep all of theirs, and an egg with a fixed `line` (opening) is who it is |
| Paw prints | every twin leaves one on the nest of her world. With **eight** (`Config.PRINTS`) the next egg from that nest is the lowest rarity still missing there out of common, uncommon and rare, whatever its size and glow, and the prints are used up. Prints never bring a legendary; a legendary twin leaves one like everybody. The shown odds change only with the eighth |
| Paw prints where nobody is left to call | common, uncommon and rare are at home, the legendary or not: with eight the next egg **wears a coat its pet does not have yet** (`Rules.dressed`), and the prints are used up. The coat: one nobody of the nest has, else one she lacks, the prism last. The legendary keeps her odds and the promise. A twin with all ten coats gives way to the lowest of the three who lacks one: her share moves there, and the card shows it |
| ... a storm in the same egg | a storm coat that is new to her is the new coat, the prints wait for the next egg; one she has already gives way to theirs |
| ... a legendary with all ten coats in that egg | comes as she is, the prints wait |
| ... when the three have all ten coats | the prints rest: twins leave none, what lies there is kept, the card says "The prints rest" |
| Prints are never lost | those that lie there when the last friend comes, by luck or called, count on for the coat; a twin who comes to a full nest is counted on top for the next eight (the save goes to 16) |
| Prints and the promise | a nest that calls somebody goes first; a legendary that was due then comes with the next counting egg. Where eight bring a coat the promised legendary comes at once and wears it. An egg with a fixed `line` leaves a full nest as it is |
| Glow ring | rare and legendary x (1 + 0.1 for each ring), 1.8 at most; common pays for it |
| Line | each nest has one line of each rarity: the rarity is the line |
| Promise | after 99 counting eggs without a legendary the next counting egg is one. Any legendary sets it to 0. Counting: the flight passed the third ring's time (`Result.counts`) |
| Charge | 1.5 s in the cell: the line hatches in that coat |
| Coats | `Coats.EACH` = 1% each to the pot of all stars |
| Shows | new line 6 s, twin 2 s (up to 2.6 s when her sister is far away, until they meet), tapping skips; three taps or a Bullseye |

**Weather comes from the server's clock alone**, so it is the same on every server and nobody hops for it. Every 5 minutes three of the nine
worlds have weather; within 15 minutes each world has it once: `order = shuffle(1..9, Rng.seed("weather", floor(now / 900)))`, slot `floor(now / 300) % 3` takes three of them.
The coat: one of the first nine by `Rng.seed("coat", slot number, place)`; in the last 10 minutes of each UTC day it is `prism` everywhere it storms.
There is no weather before place 3 is open. Where Storm Season holds there is always a cell. For 5 s after a change the old weather is still accepted.
**The first storm waits for you**: from the 40th egg on, as long as the player has no coat at all, every dive has a cell (`thunder`) once place 3 is open, whatever the clock says. Storm Season uses the same coat.
The forecast shows this slot and the next three; it stands on the ranch from z 2.5 on.

## API (server)

```lua
type Shell = { line: string, rarity: number, new: boolean, twins: number, family: number, up: boolean,
	coat: string | false, newCoat: boolean, size: number, nest: number,
	prints: number | false,   -- a twin: prints on the nest of her world, hers included; false when it collects none
	called: boolean,          -- eight prints brought her
	gift: boolean }           -- eight prints brought her coat
type Order = { nest: number, size: number, glow: number, coat: string | false, counts: boolean, line: string? }

Eggs:DefaultNest(player, place: number): number
Eggs:MayPick(player, nest: number, place: number): boolean
Eggs:Size(place: number): number
Eggs:Weather(player, place: number, seen: string?, storm: boolean?): string? -- coat id; `seen` = what the client saw, for the
                                                             -- 5 s of grace; `storm` = the climb ended under Storm Season
Eggs:Draw(player, order: Order): Shell                       -- draws, moves her in through Pets:Welcome, keeps the shell
Eggs:Shell(player): Shell | false                            -- drawn and not opened yet
Eggs:Prints(player, nest: number): number?                   -- paw prints on a nest, 0 to 8; nil when they rest
Eggs:Hatched(player): number                                 -- eggs ever
Eggs:CoatShare(player): number                               -- 0.07 = seven coats
Eggs:RegisterOdds(name, fn: (player, order) -> number)       -- factor for rare and legendary, multiplied, for later events

local shell = ctx:GetSystem("Eggs"):Draw(player, { nest = 2, size = 1, glow = 6, coat = false, counts = true })
```

The draw uses `ctx.Rng` on the server when the flight lands. No seed the client knows takes part. `order.line` (opening) skips the draw.
`Draw` never yields: it runs inside the landing. Prints, pet and shell are written in the same step, so no crash can part them.
Save: `profile.Eggs.prints = { [world id] = count }`; a save without it starts at 0.

## How long nobody new comes

The goal (D23, changed by D26): **for USUAL, nine of ten first hours never go longer than 7 minutes without a new pet or a new coat.** It is met.
A new **pet** can still take 15 to 20 minutes, and once in forty hours 27: when the first four worlds have given everybody but their legendaries, somebody new
waits behind Foil Fair. Forty players of an hour, each with dice and weather of its own; NEW and GOOD twenty-four
(`lune run scripts/play -- --minutes 60 --runs 40 --thumb USUAL`):

| longest time without ... | the middle one | nine of ten stay below | the most |
|---|---|---|---|
| a new pet or coat, USUAL, before the coat rule | 10:40 | 14:41 | 18:37 |
| **a new pet or coat, USUAL** | **6:11** | **6:43** | **7:03** |
| a new pet or coat, NEW | 5:39 | 6:50 | 6:54 |
| a new pet or coat, GOOD | 6:11 | 6:33 | 6:57 |
| a new pet, USUAL, before | 15:32 | 19:23 | 26:31 |
| a new pet, USUAL | 15:30 | 18:31 | 27:38 |

Stars of the hour 115k before, 116k now; legendaries 0 in the middle, 3 at most, before and now. The other rules that were tried stand in `status/eggs.md`.

## Files

| File | Pure | Holds |
|---|---|---|
| `src/shared/Config.luau` | yes | odds, sizes, glow, promise, slot lengths. **Extension point: a coat is a row in `content/Coats`** |
| `src/shared/Rules.luau` | yes | `size(place)`, `odds(size, glow, factor?, twin?)`, `twin(nest, pets)` = the rarity a nest leaves out for a single pet, **`chances(nest, size, glow, pets, prints, factor?)` = the odds of this player's next egg: the draw and everything shown use it**, `lacks`, `goal` ("friend", "coat" or nil), `prints`, `counted`, `due`, `dressed`, `wardrobe(line, pets)` for the paw prints, `rarity(odds, roll)`, `line(nest, rarity)`, `nest(line)`, `defaultNest(place, pets)`, `promise(misses)`, `book(pets)` |
| `src/shared/Weather.luau` | yes | `at(place, now) -> coat?`, `sky(now) -> { [place] = coat }`, `over(place, now, { open, hatched, coats, storm? })` for one player, `forecast(now, slots)`, `changesAt(now)` |
| `src/shared/Text.luau` | yes | Spanish, Portuguese |
| `src/server/init.luau` | no | draw, promise, shell |
| `src/shared/Shell.luau`, `Marks.luau`, `Clouds.luau`, `Home.luau`, `Kit/<world>.luau` | yes | how it is all modelled: nine shells with cup, lid and three stages of cracks; ten patterns for the weather on a shell; ten clouds; cradle and forecast. Baked by the kit |
| `src/shared/Paws.luau` | yes | the paw of each world, the cloth around the cradle with its eight hollows, where each print lies |
| `src/client/init.luau` | no | the API below, the book's button, one step for everything that lives |
| `src/client/World/Egg.luau` | no | the egg in every state: wobble, hop, squash, odds as bands of light, charge, cracks. `Puppet.luau` holds its layers |
| `src/client/World/Hatch.luau` | no | the show: rolls into the cradle, waits, three taps, one second of light, seven endings, the newborn |
| `src/client/World/Rim.luau` | no | the prints on the nest: stamped by a twin, lit up when all are there, given to the egg they call |
| `src/client/World/Whims.luau` | no | what a waiting shell comes up with: sneezes, rolls away, hums the song of its world, dreams aloud |
| `src/client/World/Runs.luau` | no | ten ways a coat runs over a newborn. **A new coat needs a row here, in `Glitter` and in `Sight.ICONS`** |
| `src/client/World/Crew.luau`, `Toys.luau` | no | the pets who come to look; the halves of the shell as toys |
| `src/client/World/Cell.luau` | no | the weather cell beside the way down |
| `src/client/World/Board.luau` | no | the forecast on the ranch: three clouds on springs that sing, a sun that turns the sky ahead; three large pictures from further than 17 studs, everything from closer |
| `src/client/World/Lights.luau` | no | a light over the ranch of somebody else who hatched a rare or legendary one, read from `global.Ranch.plots` |
| `src/client/Nests.luau`, `Sight.luau` | no | the rungs of the ladder; what the player has and what the sky does |
| `src/client/Prints.luau`, `Basket.luau` | no | the row of eight little paws; the real egg of a world in its straw, on a card |
| `src/client/Born.luau`, `Album.luau`, `Glitter.luau` | no | the sticker of a newborn that flies to the book; which stickers wait; the weather on a sticker |
| `src/client/Screens/Book.luau` | no | nine pages, each in the craft of its world, and one with the odds and the promise |
| `src/client/Preview.luau` | no | only for pictures (`preview/*.scene.luau`) |

## API (client)

`design/CLIENTS.md` section 6 fixes the first four; the others are for pictures, specs and this system.

```lua
Eggs:Card({ Nest, Size, Best, Do }) -> GuiObject                 Size = the place reached, 1 to 9
Eggs:New(nest, place) -> egg                                     egg:Place(cframe) :Odds(glow) :Charge(coat) :Crack(1..3) :Destroy(), .Studs
Eggs:Make(nest, size) -> egg                                     size of the egg itself, 1 to 4
Eggs:Cell(coat, radius) -> cell                                  cell:Place(cframe) :Fill(0..1) :Destroy()
Eggs:Land({ egg, at, bullseye }) -> tell                         tell(shell) when the server has answered; tell(nil): it never will
Eggs:Knock() -> boolean                                          one tap from outside on the egg in the cradle; false when none waits for one
Eggs:Waiting() -> Vector3?                                       the middle of that egg now; nil exactly when a knock would do nothing
Eggs.Album.waiting(place?) -> number                             stickers that are not on their page yet
Router:Open("Book")    Router:Open("Eggs.Book", { place = 3 })   10 = the odds
```

## How it plays

- **The hatch is only a show.** The pet lives in the save since the landing; Pets hides a new line until `Hatched`. `profile.Eggs.shell`
  after a join: the egg wobbles in the cradle and has whims; nobody comes, and it opens by itself after 11 s.
- **Never longer than the player wants.** Every tap counts, also while the egg still rolls; a tap ends a whim; walking away hands the camera back at once.
  Only a third of the shells that are brought home have a whim, and only if nobody taps for 1.5 s. No whim says anything about who is in there.
- **The picture goes to who matters.** An egg fills the same part of a phone whatever its size; the newborn is taken close, above the card with her
  name; with a twin the camera runs along until she meets her sister.
- **Nothing pretends.** No reels, no near misses. The second of light has the colour of what is already decided. All odds stand on the cards, on the
  shell and on page 10 of the book, with the promise.
- **A twin is never for nothing.** She pushes herself off the nest and her paw stays there: 0.6 s, one soft thump, before the camera runs along to
  her sister. Her card has the same row, so it is read on a small phone too. The eighth lights all of them up in a row, eight notes up. A full nest glows at home and on its card until its egg is there; in the
  second of light the prints jump into that egg, and if they bring a coat its weather runs over the shell only then. At rest the nest at home shows the world whose twin came last, or the fullest one.
- **A coat** is already on the shell; she comes out in her own colours, and 2.6 s later her weather finds her.
- **Others** see blue or gold light over the ranch 4.5 s after the row there has changed: nothing is sent for it.
- **The forecast** stands at `Ranch.FORECAST`, or `(33, 0, 19)` of the plot while content has no such row, and comes when place 3 opens.
- Slow line: the show goes to the second crack and waits there for the server; after 20 s without an answer the egg goes up in smoke.
- Reduced motion: no camera shake or swing, stickers and pages without flight, one still picture instead of weather on a sticker.

## Budget

An egg has at most 1,500 triangles with its cracks and coat; cradle 5,522 in three things (straw, cushion, cloth) and at most 8 x 1,002 of prints, forecast 2,708 with sun and springs, plus three clouds of 100 to 768.
Client time, measured without Studio on this PC: 0.01 ms a frame at rest with the forecast, 0.15 ms in the middle while an egg waits and opens
(`tests/client_budget.spec.luau`; limits 0.3 and 1.5). The dearest single thing is the portrait on the newborn's sticker (8 to 95 ms, most of it
measuring her in `Critters/Picture`): it is painted while the egg still wobbles, never in the frame in which she comes out.

## Tests

| File | Holds |
|---|---|
| `rules`, `contract`, `server` | odds, promise, weather, book, 25,000 draws a size, 24,000 second pets without one twin, eight prints for every set of pets and coats, 25,000 draws with prints and coats that are what the cards said, shells after crashes and rejoins, a client that lies |
| `client` | three taps, Bullseye, after a rejoin, hidden until she is out, tapping through |
| `client_long` | every ending for every rarity, new and twin |
| `client_hands` | keys, pad, mouse, somebody else's knock; what is heard; the camera at the newborn; reduced motion; a slow and lossy line |
| `client_whims` | whims begin, end and stop at a tap; coats that run; lights next door |
| `client_sky`, `client_board` | cards, cells; the forecast equals the clock, now and three ahead |
| `client_prints` | cards, shell, book and nest at 0 to 8 prints; the stamp, a tapped-away show, the eighth, the one they call, the coat they bring, prints at rest, after a join |
| `client_book`, `client_words` | 0, 7 and 36 lines, slapped on, 568 x 320; Spanish and Portuguese |
| `client_budget` | ten eggs leave nothing behind; what a frame costs |
