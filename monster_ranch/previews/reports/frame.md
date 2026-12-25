# What will make the open world stutter on a cheap phone

Independent review by reading, 24 Dec 2026. Client side of the systems under `wild` in content/Release.luau, Hero,
HeroStudio and core/client. Nothing was changed. Goal: 33 ms a frame, of which our Lua may have about 5 ms.

## How far to trust the numbers

- **Nothing here was measured on a phone.** Phone = PC x 6 is the convention of design/wild/reviews/frame.md, not a measurement.
- **S** = measured in Studio on a busy PC earlier (design/engine-facts.md:65). I did not repeat it.
- **L** = measured by me today, headless in Lune, real client on the Roblox mock, 16 systems, one player standing in Toon. Good for
  pure Lua (ground, store, choosing). Too high wherever Instances are written, because the mock is slower than the engine. The
  PC was busy: single bench values are the quietest of several runs, sums per frame are not.
- **E** = my estimate from reading. Every E can be wrong by a factor of two or three.
- Four throwaway specs, run one at a time with scripts/runtime/worker, all outside the game folder. They only print; they assert
  nothing, so their "passed" proves nothing but that they ran. No suite, no `yard check`, no Studio.
- A run with 19 more players joined gave nothing usable: the mock showed no yards for them. Everything about a crowd is E, except the
  yards, which I built by hand (finding 4).
- Line numbers are of today; other sessions are editing hills, home, hero and mount.

## How a step runs

One RenderStepped (core/client/Steps.luau). `ctx:OnStep(fn, { hz })`: jobs of 10 Hz and less share 2 ms a frame and are pushed to a
later one; **a job without hz runs in every frame and nobody limits it**. Loaders share `Cover.Work`: 4 ms a frame, 2 ms when frames
are long. Quality 1..3; it falls after 5 s under 45 fps and rises only near 57, so **a phone at 30 fps stays at quality 1**.

## Table: every frame, or more than ten times a second

"Stops" = when nobody sees it. "Spread" = over frames. Costs are for a PC.

| Step | file:line | Loops over, in a full land with 20 players | Allocates | Stops | Spread | Cost |
|---|---|---|---|---|---|---|
| Critters.Pose | core/client/Critters/init.luau:850 | all critters: `_move` always, `_pose` by its purse | CFrames per bone | pose yes, `_move` no | yes, 2 ms + the largest two | S 1.1-1.9 ms |
| Hero.Walk | systems/hero/src/client/init.luau:585, core/client/Hero/Walker.luau:534 | 20 walkers, about 16 joints each | tables, many CFrames | hidden beyond 260 studs | by distance only: all under 40 studs every frame | S 0.8 ms alone, E 4-6 ms with 20 close by |
| Story | systems/story/src/client/init.luau:766 | Bloom 36 beds, Bay, Trail, Hop, Spark, Print, Treads, Washing, Mill | CFrames | thinned by distance and direction | yes, `due` | S 1.1 ms; L Bloom 1.2, Bay 0.5, Washing 0.2 |
| Land.Stream | systems/land/src/client/init.luau:365 | 1/24 of all rows (1/8 in haste), hound, float, grass (140 cells), litter, sky | CFrames, 11 strings a frame | mostly | puts yes, drops no | S 0.8-1.1 ms |
| Stage.Camera + Guard | core/client/Stage/Camera.luau:152, Guard.luau:81 | 13 looks at the ground, all solids on the line, all bodies twice | small | no | no | L 1.0 ms |
| Mount.Ride | systems/mount/src/client/init.luau:1766 | own body, 19 others, eye 16 + 6 looks at the ground | tables per other player and per body near | pal only | no | E 1.2-1.8 ms with 20 |
| Home.World | systems/home/src/client/init.luau:692 | own + 19 yards: all pieces three times, 11-17 extras each | CFrames for stacked pieces | pieces yes, loops no | no | L 2.7 ms for 19 far yards of 110 pieces |
| Wild.step | systems/wild/src/client/init.luau:619 | 100-150 rows | 1-3 CFrames a row, also when it stands | no | no | E 0.3-0.5 ms at 100 rows |
| Wild.dress (10 Hz) | wild/src/client/init.luau:259 | all rows without a coat | 2 strings + 2 split paths a row | no | no, all in one frame | L 4.2 us a row: 0.4-0.6 ms at once |
| Wild.embody (10 Hz) | wild/src/client/init.luau:303 | one new body | a critter | - | one a turn | 10 ms (comment in the code; engine 22 ms) |
| Wild bowlLights | systems/wild/src/client/Bowl.luau:109 | all rows + 3 beads | table | no | no | E 0.03 ms |
| Wild Blanket.Hides | wild/src/client/Blanket.luau:253 | per guest row | split path | no | no | L 3 store reads a frame |
| Hills | systems/hills/src/client/init.luau:631 | 3 chords, 3 cords, beds, omen, gulp | strings, split paths | drawing yes, asking no | no | L 0.34-0.55 ms |
| Tasks.Shelf | systems/tasks/src/client/init.luau:281 | shown tasks | CFrames | yes | 1/3/6 frames | S 0.5-0.7 ms |
| Tasks Boo, Hitch, House, Tug | tasks/src/client/Kinds/ :89 :171 :116 :131 | one task each | - | - | - | not read closely |
| Hud.Loom | systems/hud/src/client/Kit/init.luau:1752, Loom.luau:104 | pieces waiting | - | yes, returns at once | yes, 2.5 ms purse | S 0.4-0.6 ms while painting |
| Hud Pals | systems/hud/src/client/Pals.luau | 19 pals | Vector3 only, split paths | no | no | E 0.05 ms |
| Clouds | systems/clouds/src/client/init.luau:536 | all clouds; `meet` pairs every 1.5 s | a table per cloud | yes, beyond 1,700 studs | asleep beyond 400 now and then | E 0.1-0.2 ms |
| Folk | systems/folk/src/client/init.luau:614 | those within 300 studs, 15-20 parts each | CFrames | beyond 300 studs, not behind | no | E 0.06-0.1 ms each |
| Friends step | systems/friends/src/client/init.luau:297 | pals that are out | a leader table once | no pals: nothing | no | small |
| Big.Lights | systems/big/src/client/init.luau:536 | 30 lights at quality 1 | - | thinned | yes | L 0.1-0.3 ms |
| Work | systems/work/src/client/init.luau:488 | crew; a block every 0.25 s | tables | partly | no | small, block E 0.2 ms |
| Night, Plush, Jelly | night:608, plush:722, jelly:285 | own land's things | - | yes | partly | L 0.04-0.1 ms |
| Toon Toys, Prints (20 Hz) | systems/toon/src/client/init.luau:110, 120 | toys near | - | yes | - | L 0.1 ms |
| Ring | systems/ring/src/client/init.luau:481 | one fight | CFrames | no fight: nothing | no | not measured |
| Village, Walk, Nests, Dew, Dusk, Leap, Stowaway, Hold, Bag, Chain, Powers, Crumbs, Odd | their client/init.luau | few things each | little | yes | looks at 2-4 Hz | small |
| Land.Express | systems/land/src/client/init.luau:379 | about 10 cars | CFrames | beyond 1,100 studs | no | L 0.16 ms |
| Land Cloud, Drawn (15 Hz) | land/src/client/init.luau:321, 359 | drawn cells, 9 floors a new one | - | - | purse | small |
| Land Hem Stitch | systems/land/src/client/Hem.luau:200 | one seam | - | yes | - | small |
| Stage Clock, Fx, Light, Screen, Sky, Sound, Show, Ground; Grain 16 Hz | core/client/Stage/* | effects that sound | - | Fx, Sound, Show stop | - | L Clock 0.2 ms, others under 0.1 |
| UI Motion, Paint, Touch | core/client/UI/init.luau:180-182 | what moves | - | yes | Paint has a purse | L Motion 0.2-0.6 ms |
| World Kit Change, Life, Stack | core/client/World/Kit.luau:181, Life.luau:56, Stack/init.luau:72 | small moving things | one BulkMoveTo | yes | yes | L 0.08-0.4 ms |
| HeroStudio Shop, Show, Sky, Visit, Studio | systems/hero_studio/src/client | only while open | - | - | Portrait has a purse | not read closely |
| Caps, Chords, Dreams Lids and Step | their client folders | - | - | - | - | not read closely |

No step uses TweenService, GetPartsInPart or GetDescendants in every frame; GetDescendants stands only where a thing is made.

## The ten most expensive steps

**1. Every question for the ground asks every "top" of the whole map, and three of them split a store path.**
`Ground.Top`, systems/land/src/shared/Ground.luau:660; the three: hills/src/client/init.luau:622, plush/src/client/init.luau:670 and 679.
Owners: engine (core/client/Store.luau:36), then land.
L: Floor 0.24 us, all tops 16 us, without them 0.5 us. Called 26-50 times a frame by one player who only stands (eye 23, guard 13,
critters and tasks the rest); riding asks more. That is 0.4-0.8 ms PC, about 2.5-5 ms on the phone: **the whole budget**. It is not a
step of its own; it sits inside Camera, Mount, Critters, Wild, Grass.
Followed twice: 266-270 `Store:Get` a frame, of which 150 come from these three lines.
*Smallest change, engine:* keep the split of every path in `Store:Get` (one table). L: 1.17 us becomes 0.12 us, everywhere in the game.
Nobody changes the list that comes back (getPath only reads it).
*Then, land:* `RegisterTop(name, fn, x, z, r)` with the circle it lies in, and Top skips those farther away. dog and bridge cost 8 us of the 16
although they read no store, so the cache alone is not enough.

**2. Critters.Pose.** core/client/Critters/init.luau:850. Owner engine. S 1.1-1.9 ms, phone 7-11 ms by the convention.
The purse is 2 ms but the two largest always pose and one may go over. On the phone the purse itself is too large.
*Smallest change:* at quality 1 a purse of 1 ms, and `_move` (Critter.luau:1084) of critters at level "off" every 6th frame with the time
added up. Each walking one asks for the ground three times (Critter.luau:486), so 1. helps here too.

**3. Hero.Walk in a crowd.** core/client/Hero/Walker.luau:534, systems/hero/src/client/init.luau:512. Owner hero.
Everybody within 40 studs is stepped in full every frame; no purse, no quality level. E 0.2-0.3 ms each, so 20 around one Hill are 4-6 ms PC.
S 0.8 ms alone.
*Smallest change:* the purse the critters have: own hero always, the others by nearness until 1 ms is used, the rest next frame;
Walker already carries a hero along on its monster in the frames between (Walker.luau:522).

**4. Home: twenty yards, however far.** systems/home/src/client/World/Yard.luau:769, 745; init.luau:316. Owner home.
L: 19 yards of 110 pieces, camera 9,000 studs away, 2.7 ms a frame; one `_choose` is 0.21 ms and runs 10 times a second per yard.
`Yard:Step` goes through all pieces three times and calls 11-17 extras before anybody asks how far the yard is. `Frame(spot)` is
reckoned for each stacked piece in every frame.
*Smallest change:* first line of `Yard:Step`: farther than its rim + 150 studs, nothing playing or coming: only `_choose`, once a second.
Pieces of size 3 stay visible, they do not move.

**5. The guard of the camera.** core/client/Stage/Guard.luau:81. Owner body (camera).
L 1.0 ms a frame: 12 looks at the ground in `lift`, one at the end, solids and bodies. Mount's own eye has just asked the same line
(Sight.clear, up to 22 looks). About a third is finding 1.
*Smallest change:* in play (not film) `lift` and `cast` every third frame, kept values between: the result already runs through a filter of 0.08 s.
A cut or a new subject asks at once.

**6. Story.** systems/story/src/client/init.luau:679; Bloom.luau:289. Owner story. S 1.1 ms.
L: Bloom is the largest part. Within 420 studs each open bed is placed anew in every frame for a sway of 1.6 degrees. `pull` (init.luau:597) runs once a
second in one piece with about 35 store reads (E 0.3 ms).
*Smallest change:* beds sway in turns, every third frame (at 200 studs nobody sees 20 Hz of 1.6 degrees), and `pull` as a step of 1 Hz of its own.

**7. Mount: the others.** systems/mount/src/client/init.luau:1435 and 1631. Owner body.
For each of 19 others in every frame at any distance: two FindFirstChild, ToOrientation, frames:Find, Height, a table, `body:Step`, the rider's seat: E
30-40 us, 0.7 ms. `look` builds in every frame a list of all critters within 320 studs with a table each and compares every one with every body: E 0.1-0.3 ms.
*Smallest change:* beyond 250 studs every third frame with the time added up; `Critters.Near` five times a second, only the places every frame.

**8. Wild.step and Wild.dress.** systems/wild/src/client/init.luau:499, 259. Owner wild.
step: every row gets a new CFrame, bows and perch even if it stands and is a far shape. E 0.3-0.5 ms at 100 rows. `stand` is already guarded
(row.stands). `bows` -> `viewer` (172) goes through all players, for bowing ones only.
dress: L 4.2 us a row, all in one frame: 100-150 rows 0.4-0.6 ms, ten times a second.
*Smallest change:* rows that did not move and have no body: skip after `track:At`; the front and weather of a land looked up once per land per run.

**9. The own ranch with 300 pieces.** home/src/client/World/Yard.luau:769. Owner home.
Within 50 studs of its rim every piece steps in every frame; no quality level changes that. E 1-1.5 ms; **the step of a piece itself
(Systems.Decor.World.Piece) I have not read**, so this is the weakest number here.
*Smallest change:* at quality 1 the rule for every third frame from the first stud on, except what plays, is held or moves.

**10. Hills asks for what nobody does.** systems/hills/src/client/init.luau:498. Owner hills.
L 0.34-0.55 ms a frame, about 15-30 store reads and new strings, while all Hills sleep and nobody is near; Chord:Step is 65 us each.
*Smallest change:* hearts, needed and asleep read four times a second into locals; the cache of 1. alone takes a good part.

Just below: Sky `_fronts` (land/src/client/Sky.luau:199, 9 reads with strings a frame: read them 4 times a second), Grass `_part`
(Grass.luau:401), Hound and Express (15-20 Hz beyond 400 studs), Folk behind the camera.

## Things that grow

**No leak without a limit was proven.** Connections sit in Bins or hang on an instance that is destroyed; hud connects outside a Bin, but once per
game. Loops of sound and effects have a Stop or an owner (Stage/Fx also removes any whose host is gone). In order:

1. `natures`, systems/big/src/client/init.luau:51 and 77 (big): one key for every piece of every ranch ever looked at, never removed. E up to 300 keys
   a visitor, about 25 KB; a server with a hundred visitors an evening 2-3 MB. *Change:* when a yard is destroyed its keys go.
2. `cache`, core/client/Critters/Rig.luau:343 (engine): the rig of every body ever seen stays, though Meshes lets the mesh go. Bounded by lines x forms;
   I did not measure what one weighs. *Change:* measure one; if above 50 KB let it go with the mesh.
3. `kept`, systems/land/src/shared/Ground.luau:606 (land): 2 KB for each square of 128 studs, never forgotten. Bounded by the map, E 1-2 MB. Leave it; it is worth it.
4. Ranches of the others (home): all 20 yards hold their pieces of size 3 up to 4,000 studs away, each with Instances and its extras. Not a leak, but it
   fills with the server. *Change:* extras are made when one comes within 300 studs.
5. `asked`, systems/wild/src/client/init.luau:55 and 242 (wild): stays when the request fails. A few bytes. *Change:* set nil in both cases.

Looked at and cleared: `perches` (mount/Body.luau:201: keyed by the shared rig, not by the pet), `headed` (weak keys), Kit shelves (24 each, 64 MB
together), Loom (6 MB), Portrait (40 pictures), Trail (90 blots), Dew, Clouds, Walk, Chain, Steps `_long` (200).

## Spikes

1. **A new square of ground.** Ground.luau:593. Owner land. The first question in a square of 128 studs reckons 1,024 heights in one piece: about 2 ms PC by
   engine-facts, L 6-10 ms today; 12 ms or more on the phone. Only the *server* writes squares ahead (Ground.Keep is called only in Writer.luau:105), so on the client
   **every square is cold once**: crossing into a land, a leap, a critter that walks ahead, Glitter (land/src/client/Glitter.luau:71: looks up to 1,000 studs away
   while the sun is low). *Change:* while a square is missing answer with `Ground.Fine` (1.6 us) and fill it row by row under Cover.Work.
2. **A herd wakes.** wild/src/client/init.luau:303. Owner wild. One body is 10 ms (the code's own comment; the engine measured 22 ms for a herd) and up to
   ten a second come after a crossing: about 60 ms each on the phone. *Change:* at quality 1 `embody` at 3 Hz and the critter made in two frames
   (model first, bones and coat next).
3. **After a leap, a teleport or a fall in quality** systems/land/src/client/Stream.luau:315. Owner land. Putting has a purse, dropping has none: an eighth of all rows in one
   frame. E 20-30 us a drop, so 100 drops are 2-3 ms PC, 12-18 ms phone. *Change:* `more()` before `_drop` too.

Next: joining makes all yards of the others with their extras in one frame (home/src/client/init.luau:211); `Kit:_laid` (core/client/World/Kit.luau:914) goes
through all placed things when a picture is ready (E 5-10 ms with 1-2 thousand things); the beginning of a fight builds Show, Fighter, Glass, Lens, Magic, Clear and Dress
in one frame (ring/src/client/init.luau:232): read, not measured.

## Counts that no quality level lowers

- Critters/Limits.luau:22: `crowd = 100` light bodies at quality **1** only; 2 and 3 have no crowd and stay at 22 and 26. Wild's own limit (18) does not
  hold riders, pals and folk. At 3,700-8,400 triangles a body, 40 of them are 150-340 thousand. The rule for a crowd wants its own number at quality 1.
- Heroes: all within 260 studs. Home pieces of size 3: to 4,000 studs from each of 20 yards.
- Lamps: each burning one in reach has a ParticleEmitter. Far shapes: a pool of 90 x 4 parts. The dog (1,500 studs) and the train (1,100).

## The earlier review (design/wild/reviews/frame.md)

By reading: 4 to 14 are mended, and 2 where I looked (Kit, Skins, Stream, Drawn, Grass, Hem, Frozen, Loom, Paint, Meshes). 1 (seams) not checked again; 3 is server side.

## What I did not get to

- Anything on a real phone or in Studio.
- Closely: `Systems.Decor.World.Piece`, Tasks Boo/Hitch/House/Tug and most Kinds, Work Crew/Rounds/Press/Thoughts, Powers Shows and Wonders, Caps, Chords,
  Dreams, HeroStudio's steps, Stage Light/Screen/Sky/Show/Ground, World/Stack, Critters Wear and Looks.
- Opening the book, the album and the wardrobe; the change of size. No cost is given for them.
- A crowd of 20 as a measurement. Findings 3, 7 and 9 should be measured before anybody builds much on them.
