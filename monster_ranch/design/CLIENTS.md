# The client halves: who shows what, who calls whom

Six systems make one picture. What the player sees and hears, second by second: `DIRECTION.md`. What the servers say: `CORE_LOOP.md`. The
tools: `LAYERS.md` and the READMEs of `core/client/{Stage,UI,Critters,World}`. This page is the contract between the clients: signatures
change only through the lead, here first. Where a README says something else about the client, this page is right.

## 1. Rules for every client half

- **Ask when you need it.** `ctx:Get("Pets")` returns the other client's module or nil (off, failed, not built yet). Ask in the moment of the
  call, never in `Init` or `Start`, and always have a plain answer for nil: a body of your own, a simple shape, nothing at all. No `Dependencies`.
- **The system that shows it also sounds it**, with `ctx.Stage`. Cues tell the others that it happened; they never ask for something.
- **First the picture, then the server.** Show from your own numbers in the frame of the touch; correct quietly.
- **The plot**: `local plot = Sky.plot(ctx.Store:Get("session.Ranch.plot") or 1)` inside `ctx.Store:WhenReady`. It never changes while the player is
  here. Every spot comes from `content/Ranch.luau`, in the frame of the plot. The tower stands at the origin of the map.
- Every part a client makes: `Anchored`, no collision, no query, no touch (`Kit:Put` does that). The ground to walk on is the server's.
- One `ctx:OnStep` a system where possible; multiply by `Stage.Time()`. Things first, then `Camera:Take`: steps run in the order they were added.
- Nothing you make outlives its reason: Bin, Pool with a maximum, `Kit:Drop`. Ten rounds later the instance count is where it was.
- Reduced motion, quality 1, left hand, three languages, 568 x 320, touch, mouse, keys and pad work from the first day.

| Script time on a weak phone | ms a frame |
|---|---|
| flight, in the air | 2 |
| worlds | 1.5, and 1.5 more while it builds |
| pets, seesaw, ranch, eggs | 0.5 each, when they are the one the player looks at 1.5 |

### Who builds what

| Place | System |
|---|---|
| Sky, tower, islands, floors, plaza around the tower's foot, the meadow between the ranches | worlds, through its world packs (section 7) |
| Items of a flight: star, ring, glow ring, hazard, nest, weather cell, for each world | the world's pack |
| Fence, paths, pond, hill, pile, pad flower, gate, wind socks, keepsakes, everything of the neighbours | ranch |
| Block, plank, ramp, empty places with their price, ruler | seesaw |
| Own pets, the jar | pets |
| Cradle, forecast board, eggs | eggs |
| The flyer, its trail, what it catches; other players' flights | flight |

Recipes (`src/shared/Kit`) are named `<world>/<thing>` over all systems together: `toon/jar` pets, `toon/plank block ramp ruler spot` seesaw, `toon/fence hill pile_1..9 pad gate
sock` ranch, `toon/cradle` and `<world>/egg` eggs, all else the packs. Someone else's recipe may be used after `Kit:Has(name)`.

### One thing breathes

Exactly one control on the ranch has `Wants`: what the player should do next. A place or seat that can be paid (its price tag, seesaw), else Feed, else Jump:

```lua
Seesaw:CanBuy()    -- Live: the next place or seat costs no more than the jar holds
Pets:FeedFirst()   -- Live: not CanBuy, and the jar holds at least a quarter of what the last flight paid (profile.Flight.last)
```

### Camera, screen, music

| Camera priority | Who | | HUD slot | Order, who |
|---|---|---|---|---|
| 10 | pouring, flying to a pet (pets, ranch) | | `bottomRight` | 1 Jump (seesaw), 2 Feed (pets) |
| 20 | launch (seesaw) | | `top` | stars (pets); in the air height and chain (flight) |
| 30, 40 | climb and dive, top (flight) | | `left` | 1 team (pets), 2 book (eggs), 3 wishes (ranch), 4 more (settings, later); in the air the stars caught (flight) |
| 50, 60 | hatch (eggs), evolution (pets) | | `right` | in the air: up to three tricks (flight) |
| 90 | the opening | | | |

HUD mode: seesaw sets `show` at the tap; flight sets `flight` at the bang and `ranch` when the player is home; nobody else sets one.
While somebody shows only a few controls (`Hud:Only`), the key E or X belongs to nothing else in the world either: `Hud.Wants(name)`. A line that tells something new (a present, a medal)
waits until the player is home and `profile.Opening.done`: the first minute has no words but its own.
Music: `Energy(0.1)` at home; the tap hushes it to a roll; the last landing is the bang; each gate is a bang into the next world's song (worlds); flight lets it
breathe at the top and bring it back in the dive; `Band:Resume()` and `Energy(0.1)` at home (flight).

## 2. One round, call by call

| When | Who | Does |
|---|---|---|
| Tap on Jump | seesaw | `Hud:Mode("show")`, `Band:Hush`, camera; predicts the launch from `session.Flight.next`, `Pets:Team()`, `Pets:Kg`; `Pets:Borrow` each jumper; `Flight:Flyer()` hops onto the low end of the plank, crew climbs on; sends `Seesaw.Jump` |
| Each landing | seesaw | grades the tap on the touch's own time, word, dust, drum; plank bends |
| Last landing | seesaw | `Stage.Moment("bang", ...)` and in the same frame `Flight:Begin(start)`. Jumpers stand up, look after the flyer, `Pets:GiveBack` |
| 0.15 s later | seesaw | sends `Seesaw.Taps`; hands what comes back to `Flight:Answer` |
| The climb | flight | every frame: course clock, body, catches; `Worlds:Climb(t)`; camera |
| Each floor | worlds | world, light, song, skin change on the beat; the first time ever the hold and the banner |
| The top | flight | beads fire, metres count, record; nests on the ladder with `Eggs:Card` |
| Tap on a nest | flight | `Worlds:Turn(way, nest)`; the nest swings in front of the flyer, `Eggs:New(nest, size)` floats into the arms |
| The dive | flight | glow rings: `egg:Odds(count)`; the cell from `Eggs:Cell`; `Worlds:Fall(t)` |
| Touchdown | flight | pad, Bullseye or not; `Pets:Expect()`; sends `Land`; `Eggs:Land(...)`; camera home; the character stands there; `Hud:Mode("ranch")`, cue `Ended` when the Result is in |
| Result is in | flight, eggs | `pay(flyer)`: stars pour into the jar; the egg knows who is inside |
| Home | pets | small ones come running, Feed breathes |

## 3. Pets

```lua
Pets:Team() -> { jump = { line }, fly = { line } }   -- as the player sees it, also before the server answered
Pets:Kg(line) -> number                              -- the same; climbs while pouring
Pets:Body(line) -> critter?                          -- to look at or point at, never to move
Pets:Borrow(line, who) -> critter?                   -- nobody else moves her until GiveBack. nil: not here, or lent already
Pets:GiveBack(line)                                  -- from where she is now she goes home by herself
Pets:Visit(line)                                     -- book, wish: she comes running to the player and shows off
Pets:Near(line, at?)                                 -- she lives at this place of the world for now, strolls and rests around it; nil: at her own spot again
Pets:Lives(line) -> "home" | "near"                  -- "near": decor and ranch cannot borrow her for fun
Pets:Expect() -> pay                                 -- stars are on their way
Pets:JarTop() -> Vector3                             -- where stars go in
Pets:FeedFirst() -> boolean                          -- Live, section 1
```

- **`Expect`**: from now on the jar and the number on the screen stay as they are, whatever the server says. `pay(from, amount?)`: that many stars (all that was held back
  when left out) stream from `from` (part, position or function) into the jar, the number runs with them, the last one rings. An amount given before the server knows it is shown at
  once. After 10 s without `pay` the number rolls to the truth by itself.
- The herd hides a line by itself while `profile.Eggs.shell` holds her as `new` and cue `Eggs.Hatched` has not come (15 s at most). On `Hatched` she steps out of the shell; eggs says where.
- Bodies under `Ranch.GIANT` studs live in the meadow, the others behind the fence. A line in the team stays near the seesaw.
- `PetCard` and `Team` are its screens; both show the height of the next jump with `Seesaw:Preview(team, kg)`.

## 4. Seesaw

```lua
Seesaw:Launch(launch, { bodies = { [1] = critter } }?) -> handle?   -- plays any launch: predicted or answered. nil: one is running
    handle:Answer(ok, launchOrWhy)                    -- the server's word. Refused: pets trot back, the reason is shown, all as before
Seesaw:Height() -> number                             -- Live: metres of the next jump, with what is poured right now
Seesaw:Preview(team, kg: { [line]: number }?) -> number   -- metres another team or other weights would give
Seesaw:CanBuy() -> boolean                            -- Live, section 1
```

- `launch` is the server's type: `{ id, seed, by, jumpers = { { line?, body?, fall, kg, guest? } }, crew, ruler, last }`. Ranch plays Big Mama with it, the opening its show. `bodies` replaces
  the borrowed pet of a jumper (Mama's living body, a guest); it is handed back by the callback `done(index, critter)` in the same options.
- Small pets run to the ramp and up; giants leap from where they stand, over the fence and over the player's head. Both land on the plank at the times of `Rules.timetable`.
- The ruler shows nine worlds, above the Moon the scale moves on. Flag = `Height()`, ghost flag = after feeding the jar to whom Feed means, the world above blinks when it is near. A tap opens `Worlds.Tower`.

## 5. Flight

```lua
Flight:Flyer() -> flyer               -- the player's own look, ready to be posed. The character waits on the pad, unseen
Flight:Begin(start)                   -- course time 0 is this call
Flight:Answer(id, ok, answer)         -- what Seesaw.Taps said: { grades, beat, full, flight = Plan }, { gone = true } or a reason
Flight:Busy() -> boolean              -- Live: from Flyer until home
Flight:Release()                      -- the launch was refused: flyer away, character back where it stood

type start = { id, seed, by, base, jumpers: { line }, crew: { line }, grades: { number }, full: boolean, from: CFrame,
	more: { [string]: any }? }        -- from = the flyer's feet at the bang; more = options of Flight:Fly the client knows (script, seconds, rule, opens)

flyer:Place(cframe)                   -- feet; looks along -Z. Every frame by whoever holds it
flyer:Pose(name, share?)              -- stand run hop ready brace fly tuck fall carry open land cheer; blends by itself
flyer:Crew({ line })                  -- as small as kittens, scarves on, on the back
flyer:Hold(egg?)                      -- in the arms: anything with :Place(cframe)
flyer.Middle() flyer.Back() flyer.Arms() -> CFrame
```

- **The course clock** is `Tally.advance`. It does not stop for `Stage.Freeze`: the picture is held and catches up within 0.1 s, so stars stay on the beat. It waits only when `Worlds:Climb` says so.
- The way: `Sky.way{ from = start.from.Position, to = pad, top = plan.top }`. Body: `way:Up(t) * CFrame.new(x, y, 0)`. An item: `way:Ahead(t, (item.t - t) * Sky.APPROACH) * CFrame.new(item.x, item.y, 0)`.
- Looks of items: `Worlds:Items(place)`; each is a name for `Kit:Put`. Without worlds: `toon/...` if the Kit has it, else a plain shape of your own.
- The character: root anchored on this client, every part and label unseen (`LocalTransparencyModifier`), Roblox's touch controls off (`GuiService.TouchControlsEnabled`) from `Flyer()` until home.
- Others: `global.Flight.flyers.u<id>`: a small flyer with a trail winds around the tower at `Laws.climbAt`; that player's character is unseen meanwhile.

## 6. Eggs

```lua
Eggs:Card({ Nest, Size, Best, Do }) -> GuiObject     -- one rung of the ladder: nest, shadows of who is missing, odds, weather
Eggs:New(nest, size) -> egg                          -- shell in the craft of its world, the odds as coloured bands around it
    egg:Place(cframe)  egg:Odds(glow)  egg:Charge(coat)  egg:Crack(1..3)  egg:Destroy()   egg.Studs
Eggs:Cell(coat, radius) -> cell                      -- the weather beside the way
    cell:Place(cframe)  cell:Fill(share)  cell:Destroy()
Eggs:Land({ egg?, at: CFrame, bullseye: boolean }) -> tell   -- takes the egg over; it rolls into the cradle and wobbles
    tell(shell)                                      -- the Result came: now it can open. tell(nil): it never will, the egg waits for the save
```

- Three taps anywhere open it, a Bullseye needs none. **It never blocks**: when the player walks away, feeds or jumps, it opens by itself on the way, as the short show.
- After a join with a shell in the save the egg lies in the cradle and wobbles.
- `Book` and the forecast board are its things.

## 7. Worlds, the Stack and the world packs

```lua
Worlds:Begin(way, { opens, rule, by })    -- at the bang: what comes when; build plan
Worlds:Climb(t) -> hold?                  -- every frame. A number: a floor breaks that was closed to this player until now.
                                          -- Hold the course clock for so many seconds (whole beats), then go on
Worlds:Turn(way, nest)                    -- the way down
Worlds:Fall(t)
Worlds:Home()                             -- the ranch again
Worlds:Items(place) -> { star, ring, glow, hazard, nest, cell, colour? }   -- Kit names; colour = tint in the Deep Sky
```

Worlds alone calls `Stage.World`, `UI.Skin` and `Band:Bang` at a gate, and publishes `Entered` and `Opened`. A first crossing: the picture almost stands for two beats, silence, the
name in huge letters, then the bang and the new world. Screens: `Tower` (with the medals of the zones).

**The Stack** (`core/client/World/Stack.luau`, `ctx.World.Stack`) builds and takes down, knows no player and no flight:

```lua
Stack:Add(place)                      -- a world pack gives itself in, in its Init
Stack:Show(z)                         -- every frame: the place here in full, the next one built in slices, all others as silhouettes
Stack:Ready(place) -> boolean         Stack:Preload(place)
Stack:On(way, down)                   -- puts the moments of every world on this way
Stack:Burst(place, cframe, up)        -- the flyer breaks through the floor under `place` here
```

**A world pack is a system of its own**, `systems/world_<id>`: `src/shared/Kit/*.luau` (its recipes), `src/client/init.luau` (gives `Place.luau` to the Stack), `Place.luau` in the form of
`LAYERS.md` 7.5, `preview/`, `tests/`. No server half, no contract. A new world is a new folder. Without its pack a place is a plain one in its colours: floor, tower, a few islands.
Limits for one pack: 320 parts in full, 12 as silhouette, recipes 60,000 triangles, 1.5 ms a slice, nothing left after it is taken down. The way (190 to 290 studs from the middle)
stays free, except for moments, which leave 22 studs around it open.

A pack is judged by five pictures: standing on a ranch or floating at its foot; the climb through it (camera 50 degrees up: undersides count most); its floor from below, two
seconds before the bang; from above on the dive; and one moment.

## 8. Ranch

No functions for others. It listens and calls:

- Puts the player's character on the own plot after every spawn (`Ranch.PAD` side, looking at the seesaw), walking speed 22; on touch without Roblox's own jump button, because that corner is ours.
- The pile: walked into, at once `Pets:Expect()(pile, amount)` with the predicted sum, then `Ranch.Collect`.
- Big Mama: a tap when her eye is open: `Seesaw:Launch(predicted, { bodies = { mama } })`, then `Ranch.Mama`, then `handle:Answer`.
- Wishes: `UI.Bubble` at `Pets:Body(line)`; `UI.Touch` on it says it in one sentence. Screen `Wishes`: a tap flies the camera to her.
- Neighbours from `global.Ranch.plots`: 12 light bodies at most, the nearest first. When `global.Flight.flyers.u<id>` appears, their team leaps on their seesaw.
- Morning (first time a day): `Light:Push("morning")`, socks up, Mama yawns. No list, no window.

## 9. Files and proof

You own `systems/<id>/src/client/**`, `src/shared/Kit*`, `src/shared/Text.luau`, `preview/*.scene.luau`, `tests/client*.spec.luau`, and your README. Servers, `Contract`, `Rules`, `Config`, other
systems and the layers change only through the lead: write down what you need. One exception: a class or property the mock does not know goes into the OVERLAY of
`scripts/runtime/RobloxMock.luau`; read the file again right before each edit and change only your lines.

```sh
lune run scripts/project                     # once, when src/client is new
lune run scripts/test -- <id>                # your specs; ClientHarness.new(h, p, { clients = { "<id>" } }) mounts only your client half
python tools/shot.py <scene> --strip 6 --size 1136x640
lune run scripts/kit -- toon/                # your recipes
```

Done is: your specs green; your scenes drawn, looked at and made better in several rounds, also at 568 x 320; ten rounds without a leak; no warning; your README true. A still of any
moment could be the store picture.
