# Review `frame`: one frame on a weak phone, one second on the server

Read on 24 Dec 2026, all systems that `content/Release.luau` runs in the open world. **No number here was measured on a phone.** [M] = `design/engine-facts.md`, "The open world"
(Studio, busy PC); phone = that times six. [P] = my `lune` probe of pure modules on this busy PC. "unproven" = my estimate. A time slice (`os.clock`) lasts as long on a phone as here, it only gets less done.

## Findings, the worst first

### 1. Half a minute into the game the phone stands still for seconds (slow)
`systems/land/src/client/Stream.luau:101` -> `systems/land/src/shared/Things.luau:551` (`:580`, `hem` `:502-512`)
Why: lands are read in slices (`Things.of(land, rest)`), but `Things.seams()` gets no `rest` and does all its work in one frame: 780 to 1,290 ms here in four runs [P], so perhaps 5 to 8 s on a phone.
Nearly all of it is `Ground.Floor` in the folded lands, which works out a cold square of 1,024 heights (2 ms, [P]) for one single height. On a PC it falls behind the cover; a phone has
read four lands only after about 30 s (FIRST = 6 ms ends after 6 s, then 1 ms a frame), so there it comes in the middle of minute one (the moment is unproven).
Mend: in `seams` and `hem` take `Ground.Fine(x, z)` (0.002 ms a height, [P]) instead of `Ground.Floor`; and pass `rest` through and call it once a row. Lane: land.

### 2. My frames are gone before anything happens (slow)
`systems/land/src/shared/Config.luau:13-14`, `systems/land/src/client/Drawn.luau:46`, `Grass.luau:55`, `core/client/World/Kit.luau:56-57`, `World/Skins.luau:31`, `core/client/Critters/Meshes.luau:38`, `Critters/Skins.luau:28`, `systems/hud/src/client/Kit/Loom.luau:16`
Why: our scripts take 5 ms a frame [M], so 30 ms on a phone, before any loading. On top each loader has its own slice and none knows of the others: Stream 1 + 1, Drawn 1, Grass 0.8, Kit 3 + 2,
Skins 2, bodies 3 + 1, Loom 2.5 = up to 17 ms when all have work, and in the first 6 s Stream and Drawn take 6 each. The cover opens after 5.3 to 6.8 s [M], in the middle of that.
Mend: one purse a frame in `core/client/Cover.luau` beside `Share` (4 ms, 2 while frames are longer than 25 ms); whoever loads asks it how much is left. Lane: engine (then land, hud).

### 3. Ten fights somewhere else cost everybody (slow)
`systems/ring/src/server/init.luau:152`, `:522`; `core/server/State.luau:188-205`, `:112`
Why: each `changed` of a bout (`Bout.luau:171, 177, 193, 382, 402, 420, 588, 642`: three or four a beat) marks the whole row, and every flush copies it once per player and sends it to all twenty, wherever they are.
A row with two teams of three is 1.2 KB as JSON and 0.03 to 0.044 ms to copy [P]: ten fights are about 14 KB/s to each phone (measured without fights: 0.5, [M]) and 7 to 11 ms a second of copying on the
server, whose whole second is 20 ms [M] (rate of changes unproven).
Mend: engine: copy a global value once per flush and send that copy to all. ring: mark the fields that changed (`fights.<id>.foe`, `.sides.<uid>`), not the row. Lanes: engine, ring.

### 4. Many monsters near: the picture jerks (slow)
`core/client/Critters/init.luau:100`, `:683-702`
Why: posing is the dearest job, 1.1 to 1.9 ms [M] = 7 to 11 ms on a phone. PUPPETS = {4, 8, 14} counts bodies, not time, and whoever is larger than 260 pixels or `fresh` comes on top without a limit: so
at the gong and in a fight, where several stand close, it is dearest exactly when the frame is fullest.
Mend: stop beginning new poses when 2 ms are spent (always the two largest, the rest first in the next frame; `self.turn` is there already). Lane: engine.

### 5. I pop to another size and the lawn is bald (slow)
`systems/land/src/client/Grass.luau:287-291`, `:78`, `:316-320`
Why: when the eye rises over the border of a step, `clear` gives back up to 400 to 784 tufts in one frame, the same in which the body, the rider, the critter's new form and the reach of edges change.
Then 0.8 ms a frame plant again, and `table.remove(todo)` takes the last one first, a corner and not what lies at her feet; on a phone that is seconds (unproven).
Mend: keep the old set until the new one stands (or drop 40 a frame), and sort `todo` once so that the nearest is last. Lane: land.

### 6. The mill turns for nobody (slow)
`systems/story/src/client/init.luau:391-416`, `Washing.luau:351-363`, `Minute/Mill.luau:130-152`, `Minute/Thing.luau:87-99`
Why: Story takes 1.1 ms [M] = 6.6 on a phone, for ever, also when the first evening is long over. The only test is "within 1,400 studs of the middle of Toon", and then every piece of house, rope, cloth and the
hidden gold gets a new CFrame in every frame though house and rope stand still, two hit boxes get Size, CFrame and CanQuery, and `_prompts` builds seven closures. Lambs, tales and treads run from anywhere.
Mend: `Thing:At` returns when cframe, scale and form are the same; hit boxes and prompts five times a second; beyond 500 studs or behind the camera the whole step at 10 Hz. Lane: start.

### 7. Four times a second a small jerk, also on the lowest level (slow, size unproven)
`core/client/World/Kit.luau:157` -> `:801-847`; `:154` -> `:515`
Why: `_coats` goes through everything that is placed (Stream alone has 2,062 rows to choose from, [P]) and calls `GetPivot()` for each thing with a picture, all in one frame. At Quality 1 nothing may have a coat, yet the loop
runs on the same. With 1,000 to 2,000 things I expect 6 to 12 ms on a phone.
Mend: at level 1 return as soon as one pass has stripped all; else an eighth of the list in each of eight looks. Lane: engine.

### 8. All clocks strike together (slow, size unproven)
`core/client/Steps.luau:44`, `core/server/Scheduler.luau:29`
Why: a job of 4 Hz begins with `due = 0`, so all that were added in the same frame and have the same rate run in the same frame for ever: coats, friends, mount's offers, the team of the hud (4 Hz), toon and rank (5), the map and Near (2).
On the server some fifteen jobs of one second (big, folk, friends, hills, home, land, powers, stowaway, toon, village, wild twice, work) run in one Heartbeat.
Mend: `due = (n * 0.618 % 1) * period` for the n-th job, on both sides (the first run then comes a little earlier, `Every` promises "after one interval": subtract nothing, add the share). Lane: engine.

### 9. The weak phone starts on the middle level (slow)
`core/client/Prefs.luau:35`, `core/client/Stage/Quality.luau:36-39`, `:56-58`
Why: everybody starts at 2, behind the cover nothing counts, and it takes 5 bad seconds more (2 under 24 frames) to go down: these are the first seconds of the film.
Going down is itself work: reach 44 -> 26 gives back hundreds of things, all grass is cleared (5), edges go, every body is levelled again (`Critters/init.luau:655-663`).
Mend: begin at 1 where there is touch and no keyboard; it goes up by itself after 10 smooth seconds (`SOON`). Lane: engine.

### 10. Sixty times a second I work at a task behind my back (slow)
`systems/tasks/src/client/init.luau:190-192`, `:27`
Why: every view within 420 studs steps in every frame, 0.5 to 0.7 ms [M] = 3 to 4 on a phone; nothing asks whether the camera sees it or how large it is.
Mend: farther than 150 studs or behind the camera only every sixth frame, with the time added up; never for the one she plays. Lane: games.

### 11. Everybody's light at the gong (slow, size unproven)
`systems/big/src/client/Glow.luau:358-367`, `:25`, `:31`
Why: each light that is larger than 0.012 of its distance (a light of one stud within 83 studs, so nearly all of them) gets three property writes a frame in a BillboardGui, and each write lays that gui out again.
With 30 to 48 lights out that is 90 to 144 writes a frame, perhaps 3 to 4 ms on a phone.
Mend: write in every fourth frame, by `(index + beat) % 4`; only lights larger than 0.05 in every one. Lane: body.

### 12. Somebody's shed grows and my phone looks at everything (slow, size unproven)
`systems/big/src/client/init.luau:389-401`, `core/client/Store.luau:67-71`
Why: a patch `global.Big.sizes.<key>` wakes the watcher of the whole table, which clones it and calls `tell` for every size of the server and for everything shown; `tell` splits a path again each time (0.002 ms, [P]).
With twenty players who all throw lights this happens many times a second for a few hundred keys.
Mend: in the watcher compare with the old `known` and `tell` only the keys that differ. Lane: body.

### 13. A quarter of a thousand things looked at in each frame (slow)
`systems/land/src/client/Stream.luau:306`, `LOOKS` `:27`
Why: an eighth of 2,062 rows [P] is looked at 60 times a second, so every thing seven times a second, though nobody walks that fast: most of Stream's 0.8 to 1.1 ms [M] (5 to 6.6 on a phone).
Mend: LOOKS = 24, and 8 only while the eye moves faster than 60 studs a second (leap, giant). Lane: land.

### 14. An hour on a full server leaves everybody who was there in memory (slow, tiny)
`systems/hero/src/client/init.luau:199-203`, `leave` `:164`
Why: `meet` puts a new Bin with a `CharacterAdded` connection into the Bin of the system for each player, and `leave` does not take it out: one Bin, one closure and one dead Player for each guest. It is the only list on
the client I found that only grows.
Mend: keep the Bin by player and `ctx.Bin:Remove(bin)` on `PlayerRemoving` (not in `leave`: `come` calls that too). Lane: hero.

## The ten dearest jobs, ms a frame on a phone

| Job | Meadow | What it goes through and calls | Gong, twenty players | Fight | Better |
|---|---|---|---|---|---|
| Critters.Pose (`Critters/init:647`) | 7-11 [M] | all bodies, poses 4/8/14 + large ones; one BulkMoveTo; tables in each pose | more, no upper limit | two to eight large ones on top | time instead of number (4) |
| Story (`story/init:361`) | 6.6 [M] | mill, washing, print, treads, lambs; about all pieces CFrame, 2 parts Size | same if near Toon | same, goes on | sleep, 10 Hz (6) |
| Land.Stream (`land/init:293`) | 5-6.6 [M] | 258 rows, Put and PivotTo; also grass, sky, dog | same | same | a third of the looks (13) |
| Hero.Walk (`hero/init:359`) | 4.8 [M] | every hero within 260 studs, far ones each 2nd to 6th frame; joints | up to twenty, thinned | same | sound already |
| Tasks.Shelf | 3-4 [M] | all views within 420 studs | same | same, goes on | 10 Hz behind the camera (10) |
| Hud.Loom | 2.4-3.6 [M] | nothing when the queue is empty; painting new cloth | new names, stars | hand of cards | shared purse (2) |
| Big "Lights" | under 1, unproven | 3 gui writes a light | 3-4, unproven | same | every 4th frame (11) |
| World.Kit coats, 4 Hz | peak 6-12, unproven | everything placed, GetPivot | same | same | slices (7) |
| Mount "Ride" | about 1-2, unproven | `Critters.Near(320)` x bodies of riders, one ground query set | grows with riders | rests partly | near list at 10 Hz |
| Land "Drawn", 15 Hz | slice 1 | tiles of edges around the eye, new meshes | same | same | shared purse (2) |

**All other jobs I found.** Every frame, client: bag, chain (Laugh, Follow), dew, dreams (Step, Lids), folk, friends, hero_studio (Shop, Show, Sky, Visit, init), hills, hold, home (World; Pocket in the show), jelly, land Express, leap, nests, plush,
powers Show, ring, stowaway, tasks Boo and Tug, toon Toys, village, wild, work; core: Clock, Sound, Camera, Light, Fx, Screen, Ground, World.Life, Stack, Kit.Change, UI Motion, Paint, Touch. Slower, a second: land Cloud and Drawn 15, Lamps 3, Near 2; powers
Button and dreams Bed 10; toon Prints 20, Look 5; wild Bowl 20, rank 5, ask 4; hud World 8, Team 4, Map 2; friends 6 and 4; hero_studio Moves 6; mount Offers 4; Skins 4; Big Loans, chain Yards, leap Boards 2; Kit 0.5. Outside Steps: the cover (`boot/first`), Bake's Heartbeat.
Server: wild 30 a second and stream 10; land dog and ebb 10; flush 10; hills and jelly 5; ways 3; mount, story, wild 2; about fifteen at 1; land weather, hills, home, village, work, wild, saves every 3 to 90 s.

Runs in every frame though its place is far away, each well under 0.5 ms (unproven): jelly (four `Clear`), plush (five to six `Store:Get` before "am I here"), hills (a sleeping bed within 700 studs posed at 60 and not 30 Hz).
**The moment of changing size**, all in one or two frames: body and rider resized, a critter's other form, toys popped, grass cleared, reach of edges, lights thrown. Only the grass is large enough to cut (5).
**The first five seconds after the cover**: 6 ms slices of Stream and Drawn until 6 s, the shell of the map from 5 s, first bodies and cloth, quality still 2 (2, 9), then the seams (1).
**The server's second with twenty** [M, headless]: 20 ms, of it Wild 12, Tasks 5, Mount 1.2; longest step 55 ms. Fights come on top (3). At joining, home calls `Big:SetSize` for each piece of a grown ranch,
each through `Free` over all loans and all she owns: a possible hitch with 300 pieces (unproven, too thin for a finding).

## Sound
1. Wild on the server: herds times players is one distance a herd, in thirds, members only of awake herds; the only loop of that kind, and it is cheap.
2. Growth: Bins drop what is disconnected (`ClientKernel:104`), trails, toys, blots, plans, noses and loans have limits; players who leave are cleaned in wild, big, mount, folk, nests, home, friends.
3. Asleep when not in use: ring without a fight, hud pages, photo, cave, studio's visit and the home show; village, folk, nests, toon, leap, powers, work look seldom or only near.
4. Loom, heroes far away, reading of the lands and painting of skins are cut well, each for itself. The memory of the Kit gives back in the right order.
5. Not read to the end: the kinds of tasks one by one, `hero_studio` while it is open, Stage's Light and Fx, the later half of ring's Fighter and Lens, clouds' server clock. Nothing was run in the engine.
