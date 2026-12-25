# Lane hero: running note

Newest last. A session that takes this lane over reads the tail first.

- 2026-12-23T10:55:50Z doing: one hero, proven
- 2026-12-23T12:08:32Z doing: hero: first hero, aura and awakening stand and are committed; a fresh judge looks now, then mending
- 2026-12-23T13:38:07Z doing: hero: hands, painted clothes, round outlines, awakening peak, freeze (fresh session after the crash)
- 2026-12-23T15:38:58Z doing: hero: FROZEN. Hands with fingers and a thumb, painted clothes, round outlines, awakening's peak, two wings and a free back in the flight. Four strangers judged; body faults mended (web between the legs, paint flecks, dark crown, shoulder spots, ear). Fists stay simple on purpose. Open: colours on pictures measured in Studio, cost on a phone. Everything else belongs to hero-hair, hero-wear, hero-wings, hero-fx, hero-studio.
- 2026-12-23T16:31:57Z doing: hero: clothes of the first three sets committed (d0d8980), picture build/shots/wear/first_three.jpg; systems/hero_wear handed to hero-wings (outfit system, owner's order). No fourth set by hand. Open: Flyer and Walker start and stop the effects of a look, her clothes in the sky.
- 2026-12-23T17:38:04Z doing: hero: hands at rest are mittens as on the sheets, trousers read as clothes in every colour (Wear.Seat), Wear.dress pauses; all committed. Next: what the lead says
- 2026-12-23T18:34:16Z doing: hero: the glow map is in the game (24e2644f and the commit after it): a surface with a white glow map at strength 3, all flat colours in the sheets, her face one live picture, pictures counted and freed, smaller or lit without memory, 1.5 at night (core/client/Hero/Live). All hero specs green. Open: seen in Studio by the lead, night to judge in the Deep Sky, memory on a real phone.
- 2026-12-24T04:11:13Z doing: takes over hero and hero-studio: first NIGHT=2, far T-shirt, studio pictures; then movement, reactions, photo mode
- 2026-12-24T05:57:13Z One session has hero and hero-studio since 24 Dec 04:10Z. She moves like a film (9de77de5): weight in the knees (`Poses:Press`),
  a wind-up before large things, hands and head that come later, steps as long as she is fast, 37 scenes, 14 dances, 18 held poses, 28 ways to
  stand, go and fly; a mind of her own (`packages/Wear/Mood`: glances at the pet, sits down, answers what happens). All of it is in design/HERO.md 5d.
  Kit: pieces with colours of their own (`look.paints`), live pieces, and fabrics (`packages/Wear/Stuff`, seventeen: stripes to gold and galaxy; paint only,
  0.1 to 0.5 s more for a whole outfit at 0.9 s). A lane that builds pieces has nothing to do for them, as long as its colours come from `w.colours`.
  The player's own Roblox avatar is hidden from the first frame until the hero stands there, 12 s at most (`Hero.WAIT`).
  Not built: `Hero.Portrait`, builds and sliders, "My avatar". To measure in Studio: a step of twelve heroes, memory of twelve far ones.
  Things in her hand are built (HERO.md 5e): 30, each with a life of its own, `Held` as the helper, `tests/held.spec`, `tools/weigh`. She holds them out while
  she stands, walks and runs and uses them when asked (`Feel("use")`). Kit: `Hand.HOLD`, `mover.Hold`, `Move.level`, `ACTS.tryhand`, `ACTS.use`.
  Companions are built too (HERO.md 5f): 16 over her left shoulder, `Held.friend`, `tests/friend.spec`, `ACTS.tryfriend`, `hero.Friend`, `hero:Beside()`.
- 2026-12-24T10:20:00Z With nothing to do she plays with what she holds or with her companion (`core/client/Hero/Mind`, `ACTS.use`, `ACTS.tryfriend`).
  New for pieces: `kit:Idle()` = she just stands there; hero-hair uses it for the Z of Never Combed. `Fill.exact` = paint as it is, for photos.
  `Live.DAY/NIGHT` belong to the lead's light now; `tests/client_memory` reads them instead of numbers.
- 2026-12-24T11:35:00Z A hair back may leave out the ears it covers (`cap = { ears = false }`, asked for by hero-hair). Who lies down has only embers of her aura
  (`Hero:_lies`, `EMBERS` 0.06; at 0.04 an aura takes itself for turned off); `tests/client_hero` counts the flames. Both are in design/HERO.md.
  Card photos were up to a seventh too dark in our pictures only: three.js takes the share of the shine from the light above and wants a sky to give it back,
  and a ViewportFrame has none. Mended in tools/snapshot/viewer/materials.js for small pictures; with a white lamp `Fill.exact` is now exact
  (255,224,200 painted, 255,224,200 seen). To see in Studio: whether the engine shows card photos the same way, skin and white cloth in the new light.
- 2026-12-24T11:46:00Z STOPPED on the lead's word (weekly usage). Everything of this lane is committed, and so is the lead's light change
  (eb667c94: Live, Awaken, Fill, client_memory). Next: only the pictures and the preview page of the studio (status/hero-studio.md), then the report.
- 2026-12-24T16:08:19Z doing: hero: reads done; first arms that reach a point (grip fur, rope of light, kitten), then the ride in four sizes and the pops; wild has no hero without HeroStudio, mending that in systems/hero
- 2026-12-24T18:55:00Z OPEN WORLD, first stretch. All of it is committed (last: c89b3afe). True now:
  1. She rides kitten, horse, house and hill, each with its own way to sit, stand, brake, jump, climb, swim, glide, slide, duck and sleep; six pops up, six down;
     a trampoline throws her out of the saddle. Film in the real land looked at (`build/shots/hero-bond/hero-bond-strip.png`, 28 pictures): nothing looks glued on.
  2. Light goes through her hands: pull, pour, feed (`Big.Sized`). One door for all lanes, `Hero:Do(name, how)`, table in `systems/hero/README.md`.
  3. In a fight she needs nobody: `Ringside` hears the thumb and the show. Fighting stance, four calls, shove, stars, won or lost in the same frame. Twelve powers by `Powers.Cast`.
  4. After a fight one sees for a minute who won, from behind and with the monster hidden (`hero:Spirit`).
  5. A kitten in her arms with the eight holding games, sneeze and cheek. Whoever draws a hero of their own (story) calls `Hero:Lend(true)`: never two of them again.
     (The second hero of film 1: `Story.Minute` threw at 18:02Z because Mount was a stub, its rider stayed in the pond. `client_one` counts heroes in every frame.)
  6. Eight feelings in a ring around her (`Wheel`: tap on you two, G, right stick), a ninth disc for the studio's dances. Waits for one row `feel` in hud's Places (#1718).
  7. Twelve jobs with a tool; games has to call them (#1709). Rain, frost, night, a swim, a dream reach her (`Around`).
  8. Others in three steps of detail, 5 painted, the rest a crowd. `client_memory` 6 of 6 and `client_everybody` 2 of 2 green at 18:48Z.
  9. NOT done: nothing seen in Studio, thirty not measured there. Both wait for the bus (#1694): `--lua hero 1 95`, `--lua heroes 1 60`.
     NOT run yet: `client_one client_ride client_ringside client_wheel client_around client_crowd Wear`; they stand in `python tools/line.py hero --show`.
  10. Next: read those and mend; the rival of a duel (asked ring for `show:Rival()`, #1742); then Studio.
- 2026-12-24T18:52:52Z doing: hero: stance, calls, stars and end of a fight by herself; wheel of eight feelings (needs place 'feel' in hud); weather and water reach her; specs and Studio films wait
- 2026-12-24T19:39:00Z OPEN WORLD, second stretch, ten true lines (last commit before this: the frame of hers costs less):
  1. Since 18:55Z: she reaches for what the finger holds (`Big.Held`), only the one whose hand it was pulls (`Big:Giver`), light goes from hand to hand between friends (`give`),
     a deed can bring its own face, rain is four beats, `Hero:Hands()` gives the colours of her hands, `hero:Rides` seats the hero of a film.
  2. Two who meet wave to each other from the saddle, too. She answers the dog of Toon, a cloud that throws her back, stones and strings that have sung, a pile that laughs.
  3. The wheel of feelings stands on hud's place `feel`; hud's way back closes it. Picture `hero/wheel` waits in the line.
  4. Reviews: frame 14 (a Bin for each guest) and cheaters 12 (clothes changed seven times a second: sewn every other second here) are mended.
  5. Riders far away slid about on their backs between two steps; now they go along with the monster (`Hero:Along`, spec in `core/tests/HeroRide`).
  6. Her frame (`Hero.Walk` 0.8 ms on this PC, 4.8 on a phone) costs less: hair and cloth 30 times a second from 14 studs on, taking turns; bones reckoned once for skin, ink, gold;
     my own hero every other frame from 40 studs on; thirty never think in the same frame. In Lune the hair takes 1.8 instead of 3.1 ms. NOT measured in Studio.
  7. Lua memory: a hero keeps 3 to 7 MB while she is being sewn; `hero_studio/Rows` reads all 521 pieces for their names and keeps 21 MB: told studio (#1886). `tools/heap`.
  8. Green: `client_crowd client_everybody client_memory` 10 of 10 (14:00, before 5 and 6), the pure specs of hair, hands, bones and poses 13 of 13 (after 6). All 36 lines carry her as a
     horse (`build/shots/bond_seats1.png`); four of them are looked at again from the front.
  9. NOT green yet: `client_ride` (14:34: a system was half written in that minute, runs again). NOT run: `client_guests client_give client_ringside client_wheel client_around HeroRide`.
  10. Wait for others: Studio (bus: scenes `hero`, `heroes`), games (one line in `Work:Show`, #1908), ring (`show:Rival()`).
- 2026-12-24T21:49:00Z OPEN WORLD, third stretch, ten true lines (everything but line 9 is committed; stopped for the battery, no run of mine is going):
  1. On her own feet: off and on her monster in four sizes, the jump from a hill's brow, footsteps under its paws, entrances (`core/client/Hero/Feet`, `Paws`, `client/Enters`).
     Specs `HeroFeet` 7 of 7, `client_feet` 3 of 3. Films of it are NOT all looked at.
  2. Her two hands from near (`Hero.Near`, twelve poses, `ctx:Get("Hero"):Hands()`): cuff is one ring, no black sliver between the fingers (`build/shots/hands.png`). Hands.spec 5 of 5
     before the cuff was made anew, not since. NOT yet in `hold`, treat and sewing: ring (#2263), home (#2264) are told how; ring may say "do it".
  3. Mended: the rider of a galloping horse believed it stood still (a frame with no time in it wiped the speed). Her lean, hands and wind of the ride are back.
  4. The wheel is the eight signs of NUMBERS 21.18: wave laugh dance sit cheer help thank hide. help = key 6, a tap on yourself in a fight, by itself when `fights[].help` is set.
     hide = the faces of those within 90 studs, one tap, nobody is told. Whom one hides (`Hud:Hidden`) sends no sign, greeting or entrance. `client_wheel` 3 of 3.
  5. Two noses touch (`Mount.Nosed`): both riders bend over and greet. The scarf of wins (`Hero/Hang`, `client/Rows`) hangs from two hands on. `HeroHang` 3 of 3.
     wear is asked to read `hero.Ground` (#2335), else a long one hangs through the meadow while she rides. Never seen in a picture yet.
  6. Green today: HeroRide 5, client_everybody, client_ringside 3, client_one 1, client_give 2, Wear 31, client_memory 6, client_hero 7, client_around 4, client_hands 1.
  7. Green since 22:45Z: `client_ride` 2 of 2 (trampolines lift her out of a horse's saddle again, `Ride.THROWN`), `client_guests` 7, `client_fond` 5, `client_finds` 2.
  8. Pictures to make and look at: `shot hero/wheel --strip 2`, `shot hero/hands --strip 6`, `shot hero/tools --strip 2`, all `--size 1136x640`.
  9. NOT committed, files of engine, changed by me: `scripts/lib/scene_dump.luau`, `tools/snapshot/viewer/materials.js`, `world.js` (painted Neon keeps its own colours in a picture).
     Proof is the picture hero/hands; then engine takes them or I commit them.
  10. Open: which system loads all pieces of the wardrobe on every client (5 MB; probe `build/tmp/who.luau all`, printed nothing yet); Studio: scenes `hero`, `heroes`, thirty measured.
  A finger that STAYS on her monster while she is on foot is a hand (HERO.md 7.4): `client/Fond`, word `fond` of the door, `Hero:Side`, `Fur.side`, `packages/Wear/Fond`; body's
     `Mount:Cuddle` brings it near. Call with one hand, two noses, stroke, four sizes; when it grows under her hand she lets go, marvels and goes on. `Fur.side` needs the fur measured
     (`systems/hero/tools/flank`, three cuts from her hands to her forehead, every paw a shape of its own): so far cindlet, staticat, mossbun, budling; the others do nothing yet.
     The run for all 36 takes two minutes of one free core: `python tools/line.py hero + heavy '!' lune run systems/hero/tools/flank`, then commit `Fur/flank.luau`.
  `client/Finds`: her eyes find a wild one that peeps, waves or wears a rare look before the player does.
  The lead wants one film of ten seconds: she calls it with her hand, two noses, she strokes it, it grows to a house under her hand (`preview/love`, Studio scene `love`).
     Fast tool for it without a browser: `lune run systems/hero/tools/bond fond <line> <size> "nosehorse 1.35 fondhorse 3" 6 100 <out> 1.8`.
- 2026-12-25T00:35:00Z OPEN WORLD, fourth stretch, ten true lines (all committed except line 9; it stands above everything older in this file):
  1. A hand that stays on her monster strokes it, now on the fur of all 36 families (`Fur/flank.luau`); only inklet as a house or a hill floats above her forehead: there it does not begin.
     Two noses find each other for real (`Fond.meet`: her back gives way when the snout pushes, the snout has a move `nose`). `client_fond` 6 of 6. When a kitten shoves her she
     answers with her knee, then her hand (`client/Nudged`), 2 of 2; house and hill wait for body (#2612).
  2. Jobs are shown by hand by themselves: `client/Shows` hears `Work:Crew().hail` and `global.Work.crews`, 2 of 2. Games is told to keep the field `hail` (#2597).
  3. Two who stand before each other clap hands (`client/Fives`, 75 s for the same two), 2 of 2, picture `build/shots/two_five.png`. A hug between strangers was HERO.md 7.3: decided
     here against it, the lead is told (#2656).
  4. The wheel (`client/Wheel`, `client/Little`): on each disc she herself does it, small, in her own hair; the ring frames the two at 30 % of the height, open at the top, no disc on
     a face, her dances are the ninth place. 4 of 4. Round the thumb is built and waits for `Mount:Aside` (body, #2651). Its new picture is in the line, NOT looked at yet.
  5. No frown at rest for any of 27 eyes x 14 brows (`Face.brow`, `lean`), proof `build/shots/hero_rest_faces.png`; anger keeps its bite. At home and beside a friend she rests with a
     smile and looks at whoever comes or moves (`client/Glad`, 2 of 2). NOT seen in Studio.
  6. Green, each run by itself after the changes: Wear 33, acts 4, HeroRide 5, Hands 5, client_deeds 4, client_ride 2, client_guests 7, client_everybody 2, client_crowd 2, client_one,
     client_hero 7, client_fond 6, client_fives, client_glad, client_nudged, client_shows, client_wheel, client_sings 4. By herself since then (`client/Sings`, `client/Stays`): she
     sings on a cushion of the missing note as high as her monster is small, warms her hands at a camp's fire, balances on a monster that cannot hold its size. NOT seen in the game.
  7. In the line (`python tools/line.py hero --show`): the lead's film `hero/love` (strip and GIF), `hero/scarf`, `hero/fond`, `hero/tools`, `hero/wheel`, off and on her monster in three
     sizes, the jump from a hill's brow. Fast ones without a browser: `bond fond`, `bond film`, `bond two`.
  8. The wardrobe no longer loads every piece on every client (studio's `Index.luau`): line 10 of the stretch before this is done.
  9. NOT committed, files of engine, changed by me: `tools/snapshot/viewer/materials.js`, `world.js` (painted Neon keeps its own colours); asked #2583.
  10. Open: my hands into `hold` (offered to ring, #2603), treat (home, #2264), sewing (#2265); Studio on engine's bus (#2602): scenes `love`, `hero 1 95`, `heroes 1 60` = memory and frame
      time of thirty, never measured in the engine.
- 2026-12-25T01:28:00Z OPEN WORLD, fifth stretch, ten true lines (all committed; it stands above everything older in this file):
  1. The player is there after about a second: first the light version, then the fine one (0e8d53c6, `core/client/Hero/Slices`, spec client_soon). The films of bus 5 were built one minute
     before it, their first ten seconds without a player are the old state. NOT yet seen in Studio.
  2. Frame time in a crowd (frame.md 3, `client/Turns`): I and the two nearest every frame, the others in turn within 1 to 2.5 ms, nobody later than every 6th frame, in between their
     monster or their feet carry them. Twenty dressed heroes in the simulation, median a frame: 117 ms before, 37 to 62 after (loaded PC, about 20 times slower than Roblox). Studio number open.
  3. The black pictures at the end of `bus5_fight_2` were her own trail (a clothes-line, found by body): nothing of an aura, steps or trail comes nearer to the lens than 2 to 4 studs
     (`Kit:_lens`), and on a monster the trail flies only in a leap or from 55 % of its speed on. Specs client_lens, HeroRide 6 of 6.
  4. What she wears on her body never has the colour of her skin (`packages/Wear/Apart`): 253 of 3,000 first looks had such a shirt. Looked at: `build/shots/cream_219.png`.
  5. Off and on: up onto a house or a hill she leaps, from a hill she flies down on her back's wings, lands on her feet (`off_house2`, `off_hill`, looked at). In Studio she stands on the
     brow with her hands on her hips over the whole land (`bus5_feet_1`), and in a fight she points, goes along with the hit and looks up at the house (`bus5_fight_1` from 11 s): good.
  6. By herself: sings on a cushion of the missing note, warms her hands at a fire, balances on a dizzy monster (`client/Sings`). NOT seen in the game.
  7. A card of the wardrobe shows all her hair (`far = "card"`), the leaf of the glide weighs 2,416 triangles instead of 4,986, her gust asks for the hoop.
  8. Green, each run by itself: Wear 35, HeroRide 6, HeroSize 3, client_turns 3, client_lens, client_guests 7, client_everybody 2, client_one, client_soon 2, client_sings 4, client_memory 6.
  9. In the line, NOT looked at: the lead's ten seconds `hero/love`, `hero/wheel`, `hero/scarf`, `hero/fond`, `hero/tools`. Asked for on the bus: fight, ride, love, `heroes 1 60` (thirty
     heroes measured: memory and frame time in the engine are still open from the first order).
  10. Waiting: my two hands into the lap: written as a finished file, `build/hold_hands/Lap.luau` and `lap.patch` (58 lines, nothing of ring's touched; hold's specs NOT run with it, no
      picture of the whole lap yet), offered to ring (#2896); `Mount:Aside` (body), viewer files of engine (#2583), engine's shelf in `Make.luau` and `Worn.luau` (theirs, uncommitted, #2884).
  Since then (01:42Z): `Hero:Hands(true)` says true when they are there (319b34c3, client_hands 2 of 2); on the lowest quality hair and cloth swing in every second of thirty pictures
  (5ed9fb2a); the scene `heroes` measures with the new dealing (2d40db68); all 36 lines have their fur map and none has changed its shape since; balancing looked at (`totter2.png`): good.
  Hair (02:16Z, the lead's batch): medusacut weighed up to 10,430 triangles before heavy fronts, now under 10,000; squeakytwist had bare skin where the ears were before 44 fronts, now a
  short balloon hangs there; the caps of blazehair, stormhair and goldlocs lie off the skin (9238df57). The nine worst fronts before all five: no fault; all five and one mixed head
  looked at: good. mix_1 to mix_4 themselves stand in the line. client_ride 2, client_hero 7, client_awaken 2, client_crowd 2, client_deeds 4, client_everybody 2 green after all
  changes of today. client_memory was red by the engine's weaker sun, mended (afeb12fd), client_soon only by a half-written contract of `train`: both stand in the line again.
  The film `hero/love` died after an hour in the line: a hundred pictures of a whole meadow were 849 MB in one string. It keeps now what its lens sees (32544789) and is the next picture.
  02:40Z: mix_1 to mix_4 (73 cases), client_memory 6 and client_soon 2 are green. Squeaky Twist's fringe belongs to its front half now (53299440). The wheel of feelings, after the
  player by eye: only a finger on herself opens it, never a tap on an animal; it goes with her first step and does not come while she walks (531cf731; client_wheel waits in the queue).
- 2026-12-25T03:20:00Z WHERE LANE HERO STOPS (the new week, eight lanes at once; everything of mine is committed). Open, in this order:
  1. `hero/tests/client_wheel` has not run since 531cf731 (it compiles, selene clean): `python tools/slot.py test lune run scripts/test -- hero/tests/client_wheel --jobs 1 --limit 600`.
  2. The lead's ten seconds: `python tools/shot.py hero/love --strip 6 --gif --size 640x360 --scale 1 --limit 1800` -> `build/shots/hero-love/`. It died once of memory (849 MB in one
     string), mended in 32544789, NOT proven. Look, mend until the ten seconds are one movement, one line to the lead. Then `hero/wheel`, `hero/scarf`, `hero/fond`, `hero/tools`.
     All five stand in my line (`python tools/line.py hero --show`).
  3. Studio, first bus built after 0e8d53c6: is she there after a second; no black picture; trail only at a gallop; the wheel only by a finger on herself; `love`; does she stand out from
     the darker lawn (`Live.DAY = 2.6` was seen before engine's weaker sun; if not, try 2.2); `heroes 1 60` = memory and frame time of thirty (open since the first order).
  4. Waiting for others: ring (my hands in the lap, `build/hold_hands/`, #2896), body (`Mount:Aside`, #2651), engine (`materials.js`, `world.js` of the viewer, changed by me, theirs to
     commit, #2583; its shelf in `Make.luau` and `Worn.luau` is in since 80f11016, my specs have not run with it since), home (treat, #2264), shop (sewing, #2265).
  5. Wear: garlicpress as a back weighed 11,260 triangles before the front of squeakytwist at 02:23Z (10,000 allowed; #3113); it was changed again since and not weighed.
  6. `design/wild/HANDS.md` lines 49, 159, 160 (the lead's) still say that a tap on the monster one rides opens the wheel; it does nothing now.
