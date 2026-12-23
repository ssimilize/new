# Audit: activities (22-23 Dec 2026)

Written by a read-only audit agent before the Monster Mania rework. Numbers under "Rework" are starting proposals. The decisions are in `../PLAN.md`; where the two differ, the plan wins.

Paths are relative to `C:\Users\sim\Documents\monster ranch\.claude\worktrees\mania\monster-ranch-idle`. I read code only: nothing was run and nothing was changed. Rework numbers are proposals and need a balance sim. Not read: Kitchen/Spa/Exhibits Logic, and most of the Kitchen/Apiary/Spa/Exhibits screens.

## Findings that apply to the whole domain
- **Panels, not places.** The pond, pit, telescope, kitchen and meadow are scenery with a prompt that opens a 2D panel (`src/client/Controllers/Interaction.luau:183-222`). Other players never see you play, so "the server shares moments" fails here.
- **Silent wins.** The Fishing, DigSite, Observatory, Bugs, Strays, Racing and Surf screens have no `Sound(` or `Celebrate` call. The unused kit is in `src/client/UI/Celebrate.luau:7-32`. A catch without a bonus item makes no sound.
- **No ranch progress.** Only Racing publishes RanchXP (10 a race, `Systems/Racing/init.luau:115`).
- **Hard daily stops.** 10 casts, 6 digs, 12 swings, 3 sightings a night, 10 paid races. This breaks "always something ready". Replace with "golden tries" at full coin value, then unlimited tries at about 25% coins with full skill XP, log and stickers.
- **Skills/Hype/Stickers plug in through Bus topics** (`src/shared/Kernel/Api.luau` ~1065-1090). Add `score` (0-1) and `perfect` to FishCaught, DigFinished, StarSighted, BugCaught, StrayBefriended, DishCooked, HoneyCollected, SurfRun, RaceFinished and CrystalCollected.
- **Anti-cheat pattern to keep:** server seed, client inputs, server replay, wall-clock check, one-shot run id. New rolls need their own `Rng.seed` stream.
- **Good fit for Skills/Hype:** Fishing, DigSite, Bugs, Racing, Sky, Dive, Kitchen. **Bad fit for Hype:** Spa, Exhibits, Seasons and passive honey. Give those Skill XP or stickers only.

## Systems

### Fishing: rebuild
- Loop today: dock prompt, 20 s hold-and-release bar, sell or cook. 10 free casts/day (`Config/Fishing.luau:36`), then 1 bait each.
- Scores: fun 3, decisions 1, spectacle 1, long chase 2, social 1 (weekly board).
- Weak because:
  - One zone size, lift and gravity for the whole game (`Config/Fishing.luau:42-51`). There are no rods, spots, weather or time of day.
  - Weight does not affect sale value (`Logic/Fishing.luau:251`, `Systems/Fishing/init.luau:306`), so a record fish feels like nothing.
  - An escaped fish pays nothing and still uses the cast (`Systems/Fishing/init.luau:246-256`). The buddy is only a Luck number.
- Rework:
  - **Cast in the world.** Hold for power, bobber lands, 2-6 s wait with fake nibbles, strike window (Perfect within 0.15 s = +25% starting meter), then the bar. The buddy stands on the dock and helps by element: Tide widens the zone, Spark stuns the fish 1 s, Frost slows it.
  - **Fish behaviours as data:** `dart`, `dive`, `leap` (release in time or lose meter), `tug` (alternate), `sulk`. One per common, two or three per legendary. An escape pays 30% XP and shows the silhouette ("that was a big one").
  - **Skill 1-99.** Tiers: 1 Pond, 10 Hub river + Reed Rod, 20 Coral pier + lures, 30 night fishing, 45 Cloud fishing from sky islands or a flying mount, 60 Ember lava pools, 75 Reef, 90 Abyss, 99 Pond Crown (cosmetic + title). Grow 20 fish to about 64 (8 per place), each with a time, weather or season condition.
  - **Weight stars 1-3** (x1 / x1.3 / x2 sale) and a 1-in-200 Shiny, with odds shown in the log.
  - **Server Monster Fish** every 30 min in the hub: a giant shadow, up to 6 players reel one shared meter, everyone who helped is paid. Files: `Config/Fishing`, `Logic/Fishing`, `Systems/Fishing`, new `Controllers/Fishing`, `Visuals/FishingLine`; the screen becomes log and tackle box.
- Risk: closing the screen mid-reel loses the fish (`UI/Screens/Fishing.luau:586`).

### DigSite: rebuild
- Loop today: 5x5 grid, 5 taps, hot/cold hint. 6 free digs/day, then shovels. After 24 fossil pieces only amber is left.
- Scores: fun 2, decisions 2, spectacle 0, long chase 1, social 0.
- Weak because:
  - Every tap waits for the server and rebuilds the screen with a flat colour and a word (`UI/Screens/DigSite.luau:247`). No dirt, crack or reveal.
  - 6 fossils x 4 pieces at up to about 5.7 pieces a day; duplicates become 5 amber.
  - One find a dig, no tools, no depth.
- Rework:
  - **6x6 board, 3 layers, 20 energy.** Brush (1 tile, 1 layer, 1 energy, safe), Pick (1 tile, all layers, 2 energy, chips a fossil), Blast Berry (3x3, 1 layer, 4 energy). Fossils cover 2-6 tiles in a shape: uncover the outline unchipped for Perfect.
  - **Assembly table.** Rotate and snap the pieces in a 10 s jigsaw; the skeleton stands up and roars in the Curator wing.
  - **Skill tiers (strata):** 1 Sand, 12 Clay, 25 Amber (bugs in amber count for Exhibits), 40 Ice, 55 Lava, 70 Coral, 85 Starfall, 99 Void with a complete dragon. 6 fossils become 24, with quality 1-3 for duplicates.
  - **Dig spots in the world:** 3 sparkling mounds an hour in the hub, visible to everyone; one Big Dig a day on a 12x12 shared board.
  - Sound: layer-specific scrape, pitch rises near a find, dust, slam on the last tile. The client predicts the crack; the server confirms the content. `Private = { "secret" }` (`Systems/DigSite/init.luau:42`) must stay.

### Observatory: rework
- Loop today: at night (7 min in every 20), tap stars in order, 3 sightings a night.
- Scores: fun 1, decisions 0, spectacle 2, long chase 1, social 0.
- Weak because:
  - The answer is drawn: the order is a line and the first star is marked "1" (`UI/Screens/Observatory.luau:211-233`).
  - The 8 always-available charts need 24 sightings, about 8 nights or 2 h 40 min. After that only four seasonal charts remain ("You already charted those stars", `Systems/Observatory/init.luau:117`).
  - A sighting that does not finish a chart pays nothing visible.
- Rework:
  - **Real sky search.** Drag a telescope over a wide sky, focus with a slider, then draw the constellation from a silhouette card with no numbers. Perfect = no wrong line. Optional memory mode for x1.5 XP.
  - **Endless discoveries:** seeded comets, nebulae and planets. The first finder on a server names one from a safe word list (no free text).
  - **Skill tiers:** 1 naked eye, 10 bronze lens, 25 comets, 40 nebulae, 60 planets, 80 galaxies, 99 your own constellation shown above your ranch. Charts gain levels 1-5; keep perk caps at 2-6% in total.
  - **Meteor shower** as a server moment: about one night in 4, stars fall on the map and players run or fly to catch them.
  - Daytime work: solar flares and chart restoring, so the building is never closed.
- Bug: `Systems/Observatory/init.luau:120` says "Come back tomorrow night", but the next night starts 13 min after dawn.

### Bugs: rebuild in the world
- Loop today: tap when a bug crosses a fixed net; 12 swings/day with no other source (`Config/Bugs.luau:32`), except 3 honey for 5 swings.
- Scores: fun 1, decisions 0, spectacle 0, long chase 2, social 0.
- Weak because:
  - One timing press per 2-4 s, and the player is not told which bug it is.
  - The meadow has 6 fake flutterers that cannot be caught (`Controllers/BugMeadow.luau:32-39`).
  - All 20 bugs use the same action.
- Rework:
  - **Visible bugs around the map.** Server-owned spawn slots, 6 per zone. Approach speed fills an alert meter; swing with a tap or button. The server checks distance, slot and cooldown (as EggHunt does).
  - **Behaviours:** butterflies drift, dragonflies dash and stop, beetles hide under logs, fireflies blink in a pattern, moths come to a lantern, crickets are found by sound.
  - **Chain:** each catch within 12 s adds +10% rare chance to a cap of +100%, shown as a number. This feeds Hype directly.
  - **Skill tiers:** 1 Meadow, 10 wide net, 20 night bugs, 35 Coral, 50 rain and storm bugs, 65 Sky moths (flight), 80 Glacier, 99 Golden Scarab. 20 bugs grow to about 60.
  - **Terrarium** on the ranch: up to 12 bugs fly in it for visitors. The panel stays as the log.

### Strays: rework
- Loop today: one stray per 45 min for 20 min; one attempt of 3 rounds; 3 adoptions/day.
- Scores: fun 2, decisions 1, spectacle 1, long chase 3, social 0.
- Weak because:
  - The hint names the answer ("something spicy?", "maybe just wait quietly", `Config/Strays.luau:48-54`).
  - A walking monster outside turns into three buttons on a static card.
  - Built on the client, so only its owner sees it (`Controllers/Strays.luau:1-12`).
- Rework:
  - **Taming on the spot.** Crouch or walk in; the monster shows body language: ears, tail, sniffing, a look towards food. Offer, wait, sing or step back. Trust bar 0-100; a mistake costs 15 trust, never the monster. It leaves only at its shown time.
  - **Visits remember you.** Trust with a line carries over to the next stray of that line.
  - **Skill tiers:** 1 common, 15 two strays a day at special spots, 30 shy (night), 45 proud (wants a Perfect dish), 60 winged strays you follow on a mount, 80 Legend strays seen by the whole server (each helper gets their own reward), 99 Stray Whisperer aura.
  - Personality from the taming style (gentle, playful, brave), so choices change the monster.
- Bug: `strayOf` (`Systems/Strays/init.luau:100-111`) recomputes the pool from current unlocks. Unlocking an egg during the stay can change the pool size and turn the stray into another species. Save the line at arrival.

### Kitchen: rework
- Loop today: pick a recipe, wait 5-60 min, collect, serve; 2-3 slots.
- Scores: fun 1, decisions 2, spectacle 1, long chase 2, social 0.
- Weak because:
  - No cooking: the actions are Cook, Collect, Serve and PlantGolden (`Systems/Kitchen/init.luau:175-313`).
  - 17 recipes give only 6 kinds of effect.
  - One generic sound on serving (`UI/Screens/Kitchen.luau:195, 210`).
- Rework:
  - **15 s cooking step** at the start: chop to a beat, stir in a circle, stop the heat. Result 1-3 stars (x1 / x1.15 / x1.3 effect). "Quick cook" is always there and gives 1 star, so idle players lose nothing.
  - **Discovery:** drop any 3 ingredients in the pot. About 40 hidden recipes, each with a riddle; a failed mix returns a funny edible Mystery Mush and most of the ingredients.
  - **Skill tiers:** 1 pies, 10 stews, 20 sushi, 35 honey desserts, 50 region cuisine, 65 dishes that boost a skill (+10% XP for 30 min), 80 Royal, 99 Golden Pan. Slot 3 stays at Ranch Level 30.
  - **Ranch Feast:** a table in the hub; each player adds a dish and everyone present gets a small shared buff.
- Risk: `SpendDishes` uses the most plentiful dish first. With stars it must spend the lowest stars first.

### Apiary: keep and polish
- Loop today: up to 3 hives, one Adult keeper each, 8 h cap, honey by season.
- Scores: fun 1, decisions 2, spectacle 2, long chase 2, social 0.
- Weak because:
  - No play when collecting; one generic sound (`UI/Screens/Apiary.luau:135, 345`).
  - The honey kind is fixed by the week (`Logic/Apiary.luau:110-113`).
  - The rate has no soft cap (`Logic/Apiary.luau:80-89`). My estimate: a maxed Mythic makes about 35 honey/h, or about 44% of ranch income per hive when sold at 45 s each.
- Rework:
  - **Calm frame harvest:** a slow uncapping swipe following the wax line; Perfect = +20% honey. "Collect all" stays.
  - **Flowers choose the honey:** the crop or decor planted within reach mixes 12 blends, not only the season.
  - **Queens:** a small two-trait breeding line (Busy, Sweet, Calm), no loss and odds shown.
  - **Skill tiers:** 1 clover, 15 blends, 30 queens, 50 crystal honey, 70 moon honey at night, 99 Queen's Court hive skin.
  - Balance: first 100 honey sold a day at 45 s, then 15 s. Using honey for dishes, lures and soaks stays at full value.

### Spa: merge into Care
- Loop today: 3 pools, soaks of 30/60/120 min, needs honey, opens at Ranch Level 29.
- Scores: fun 0, decisions 1, spectacle 2, long chase 0, social 0.
- Weak because: it is a pure timer screen; its output, mood and bond effects repeat Kitchen effects; cancelling loses the salt (`Systems/Spa/init.luau:234-241`).
- Rework:
  - Put soaking, brushing, petting and mood under one **Care** hub on Monster Detail and in the pools. Keep timers and pools as they are.
  - 10 s scrub play: find the itchy spot from the monster's face; bubbles, giggles, a happy shake at the end. It gives Taming XP and bond.
  - Give the Spa one unique output: a **shine coat** (cosmetic sparkle for 24 h, + Appeal and Contest style), and drop the job boost overlap.
  - Return the salt on cancel within 60 s. Open at level 15.

### Exhibits: keep and polish
- Loop today: donate one of each item in 6 sets; rewards at 1/3, 2/3 and full.
- Scores: fun 2, decisions 0, spectacle 2, long chase 4, social 1.
- Weak because: visitors cannot see your museum; nothing to do after a set is full; no quality.
- Rework:
  - Make it the home of all collecting. Sets read content from the configs, so new fish, bugs and fossils appear by themselves.
  - Each slot gets three stars (caught, 3-star quality, shiny). That turns about 90 items into 270 goals with no new art.
  - **Visitable museum**, a daily tour by tourists, one featured shelf the owner picks.
  - Stickers: the book has a page per set; donating a first gives a pack.

### Racing (2D) and Surf: merge into an Arcade
- Loop today: Racing: 600 m side-scroller, one track a day, 10 paid races. Surf: 3 lanes, 45 s, only during Summer Splash (`Systems/Surf/init.luau:42-44`).
- Scores (Racing / Surf): fun 2/2, decisions 1/1, spectacle 0/0, long chase 1/0, social 1/0.
- Weak because:
  - Rounded frames on a strip (`UI/Screens/Surf.luau:109-134`); text results.
  - In Racing, monster speed (10-20 m/s) decides more than skill. The ghosts are invented names.
  - Surf is closed for more than 10 months a year. Summer Splash runs 3 Jul-14 Aug 2027 with no rerun.
- Rework:
  - Retire the 2D race as a main feature: it becomes a **training treadmill** in the Arcade with the daily seed, giving 25% Racing XP.
  - Open Surf all year as an endless wave: speed rises every 15 s, jumps and tricks between lanes, near-miss combo. Seashell tokens only in the event.
  - Real ghosts: store the input list of the best run and replay friends and the server best. The replay code already exists in both Logic files.

### LiveRace and RaceGear: rework (best social base in the domain)
- Loop today: up to 6 riders, one 491-stud oval, 2 laps, about 33 s; draft and drift refill boost. Shares Racing's 10 paid races.
- Scores: fun 3, decisions 3, spectacle 2, long chase 1, social 4.
- Weak because: one track with 2 hurdles and 2 pads a lap; all 6 gear items are earned within 10 races and 5 wins; the solo race is an empty track.
- Rework:
  - **Fix first** (bugs below), then an open schedule: a heat every 3 min with a hub countdown and a stand for watchers.
  - **6 tracks as data:** Meadow Oval, Coral Splash (water), Ember Ridge (jumps), Clockwork (moving gears), Glacier (ice drift), Sky Rings (flying mounts only).
  - **Drift tiers** (blue 0.6 s, orange 1.2 s, rainbow 2 s) and 5 kind pickups (dash berry, bubble, spring, magnet, cloud). No pickup stops another player for more than 0.5 s.
  - **Racing skill tiers:** 1 Oval, 10 drift tiers, 20 Coral, 35 Ember, 50 Clockwork, 65 Glacier, 75 Sky Rings, 99 Golden Saddle. RaceGear grows from 6 to about 36 cosmetics (trails, saddles, horns, flags).
  - Normalise mount speed to 85-100% of the band, so skill decides and any monster can race.
- Bugs verified by reading:
  1. **No touch controls.** Steer, jump and boost are keyboard and gamepad only (`Controllers/LiveRace.luau:501-536`); the only HUD button is Leave (249). Phone players cannot play.
  2. **Ghosts are invisible.** No client file reads them; the HUD place counts only human racers (`Controllers/LiveRace.luau:320-328`). A solo rider reads "1st" and can end 4th.
  3. **Wrong instruction.** The toast says "Ride to the start pad to join" (`Systems/LiveRace/init.luau:374`), but the pad has no prompt (`Visuals/RaceTrack.luau:142`). Joining works only from the Racing screen (`UI/Screens/Racing.luau:330-346`).
  4. **Missing effects.** `SpeedLines` and `DriftTrails` (`Config/LiveRace.luau:98-99`) are never used.
  5. **Possible nil error.** `rider` is written after a yielding request (`Controllers/LiveRace.luau:180-184, 209-211`); it may be nil if the heat ended meanwhile.
- Test in Studio (not verified): the local rider anchors its own root, so other clients may not see it move.

### SkyIslands: rebuild around flight
- Loop today: teleport up at Ranch Level 45, press E on 13 fixed crystals, 1 h respawn, 60/day.
- Scores: fun 1, decisions 0, spectacle 3, long chase 1, social 1.
- Weak because: one lap an hour is the whole game; no movement challenge; travel is a prompt (`Controllers/SkyIslands.luau:145-159`).
- Rework:
  - **Flight is the game:** glide, flap, dive for speed, updrafts. Non-winged owners get a loan glider, so nobody is locked out.
  - **Ring courses:** 8 courses, bronze/silver/gold times, daily seeded course, friend ghosts. Perfect = through the centre.
  - **Moving things:** crystal comets, cloud whales with a trail of coins, a storm wall with better crystals. Crystals chain like the bug chain.
  - **Flying skill tiers:** 1 glide, 10 Sunrise Isle, 20 updrafts, 30 Dusk, 45 cloud fishing, 60 Halo, 75 storm wall, 90 Rift, 99 Aurora trail. Lower entry from Ranch Level 45 to 20.

### EggHunt: rework into Treasure Rush
- Loop today: 4 of 18 fixed spots per 20 min round, press E, only during Spring Bloom.
- Scores: fun 2, decisions 0, spectacle 1, long chase 0, social 2.
- Weak because: closed almost all year; each player sees only their own eggs (`Controllers/EggHunt.luau:9`); 18 spots are soon known.
- Rework:
  - Run all year: every 20 min the hub hides a themed set, skinned by season or event. Tokens only during events.
  - About 60 spots, including roofs and sky. Picture clue plus warmer/colder pulse.
  - Server goal: 30 finds together open a chest for everyone who found at least one.

### Seasons: keep and polish
- Loop today: one season a week; tint, particles, +25% on one flavour, one fish, recipe, bug and chart each.
- Scores: fun 1, decisions 1, spectacle 2, long chase 2, social 2.
- Weak because: the turnover is one toast (`Systems/Seasons/init.luau:61-66`); a week adds one item per activity.
- Rework:
  - **Turnover show:** a 20 s server-wide sweep that repaints the hub from one side to the other.
  - **Festival Saturday:** Blossom Derby (racing), Sunburst Regatta (fishing), Harvest Bake (cooking), Frost Lights (stars and flight).
  - Four seasonal entries per skill instead of one; the calendar shows when each returns ("Back in 21 days"), never "last chance".

### DeepReef, Abyss: rework into Dive runs
- Loop today: dive, swim, reach a portal that opens the Expeditions screen (`Controllers/DeepReef.luau:393`, `Controllers/Abyss.luau:151`).
- Scores: fun 2, decisions 0, spectacle 4, long chase 0, social 1.
- Weak because:
  - "No state, actions or bus topics" (`Config/DeepReef.luau:17`, `Config/Abyss.luau:23`): nothing to find.
  - **Nobody can enter for over a year.** The dives need Ranch Level 64 and 70, but the cap is 60 until 11 Mar 2028 (`Config/Unlocks.luau:14-18`). The expeditions open later still: reef 1 Jul 2028, Abyss 6 Jan 2029 (`Config/Regions.luau:215, 272`).
- Rework:
  - Open **Reef Shallows** at Ranch Level 20. Depth is gated by the Diving skill, not the ranch level. Keep the expedition dates.
  - **Dive run of 3-5 min:** collect pearls, open clams (close-timing play), follow turtles to wrecks, photograph rare creatures. Air only sets the bonus time: at zero you float up with everything you found.
  - **Diving tiers:** 1 Shallows, 15 kelp caves, 30 wreck, 45 lantern depth, 60 reef wall, 75 Abyss rim, 90 Abyss floor, 99 Leviathan ride. Swimmer monsters help: light, sonar, digging.
  - Leviathan passes every 30 min; the players in the water follow it for shared loot.
- Bug: on touch there is no up or down button (`Controllers/DeepReef.luau:71, 308`); depth only changes through the camera pitch.

### ClockworkCanyon: rework into a parkour course
- Loop today: walk in, look at gears, portal to Expeditions (`Controllers/ClockworkCanyon.luau:66`). The expedition opens 7 Oct 2028 (`Config/Regions.luau:243`).
- Scores: fun 1, decisions 0, spectacle 3, long chase 0, social 1.
- Weak because: moving scenery with nothing to do.
- Rework: timed gear parkour with 5 checkpoints and a daily layout; two-player levers; cog pieces for the Workshop; a race track here (above). Uses the Exploring skill. No fall damage: back to the last checkpoint.

## 1. The six highest-impact changes
1. **S: Feedback and flow pass.** Sound, Spectacle preset and RanchXP on every catch; golden tries instead of daily stops; `score`/`perfect` in the topics. Lifts nine systems at once and is what Skills, Hype and Stickers need.
2. **M: LiveRace repair and 3 tracks.** Touch, visible ghosts, start pad prompt, effects. The only real multiplayer play here, and phones cannot use it.
3. **L: Fishing rebuild.** The best base mechanic; it becomes the model for all world-first skills.
4. **L: Flight with ring courses and sky collecting.** Needs flying mounts first. The strongest "look at that" moment for others.
5. **L: Dive runs from Ranch Level 20.** The bowls and the swim controller are already built, and nobody can enter them today.
6. **L: Bugs in the world and layered digging.** Replaces the two weakest minigames. Do Bugs first (M), since it reuses the EggHunt server checks.
Next: cooking step (M), Observatory sky search (M), Stray taming (M), all-year Surf and Treasure Rush (S each).

## 2. Skill list for the whole game (14)
| Skill | XP from | Perk theme |
|---|---|---|
| Fishing | FishCaught, Monster Fish | rods, waters, bigger fish |
| Digging | FossilFound, DigFinished, Big Dig | tools, strata, quality |
| Bug Catching | BugCaught, terrarium | nets, chains, night bugs |
| Stargazing | StarSighted, StarCharted, meteors | lenses, discoveries, night bonuses |
| Taming | StrayBefriended, SpaSoaked, petting, Bond | trust, moods, rare strays |
| Cooking | DishCooked, feasts, recipes found | stars, slots, skill dishes |
| Beekeeping | HoneyCollected, queens | blends, hives, queens |
| Farming | Feed Garden harvests, golden crops | crops, yield, giant plants |
| Racing | RaceFinished, SurfRun | tracks, drift, saddles |
| Flying | CrystalCollected, rings | speed, updrafts, isles |
| Diving | pearls, clams, photos, reef and abyss | depth, light, swimmers |
| Breeding | EggHatched, Bred, GeneTuned | odds shown better, traits, pods |
| Battling | arena, raids, tower, dojo, boss | techniques, team tricks |
| Exploring | expeditions, treasure maps, bounties, EggFound, canyon | routes, clues, relics |
- No overlap: each topic feeds one skill. Showmanship (tourists, contests, exhibits) stays on Appeal, not a 15th skill.
- Proposed curve: level 50 in about 12 h of active play, 99 in about 120 h; something named every 5 levels. At 99 a cape-style cosmetic, then harmless prestige stars.
- Name clash: Rebirth already has "Skills" (`Config/Rebirth.luau:68`) and Dojo publishes `SkillTrained`. Call the new layer `Talents` or `Crafts` in code.

## 3. Same minigame in different clothes
| Today | Pair | Make each its own |
|---|---|---|
| Dodge or jump on a scrolling strip | 2D Racing, Surf | Racing = 3D drift lines; Surf = combo and tricks |
| One timing window | Bugs, the planned strike in Fishing | Bugs = stealth and movement; Fishing = tension |
| Do what is shown | Observatory, Strays | Stars = search and memory; Strays = read body language |
| Assign, wait, collect | Kitchen, Apiary, Spa | Kitchen = rhythm and recipes; Apiary = blends and queens; Spa = touch care |
| Walk to a spot, press E | SkyIslands, EggHunt | Sky = flight lines; Hunt = clues with the server |
| Hidden grid | DigSite only | Tools and layers, no more hot/cold |

## 4. Cross-system links worth making
- **Bait web:** bugs are bait for certain fish; honey draws night bugs; fish draw strays; a Perfect dish wins proud strays.
- **Stars point the way:** a finished chart marks a dig mound, a fishing hotspot or a treasure spot for 24 h.
- **Amber** holds ancient bugs (Exhibits) and is the lens material for telescopes.
- **Monster helps by element and body:** a helper slot in every activity, with visible animation. Finally a reason to raise many species.
- **Flying mounts gain:** Sky (all), Racing (Sky Rings), Fishing (cloud), Bugs (moths), Strays (winged), Observatory (meteor catching), Treasure Rush (roof spots). No gain: Dig, Kitchen, Apiary, Spa.
- **Skill dishes and Seasons:** a dish gives +10% XP in one skill; each week features two skills with +10%.
- **Frenzy:** double spawn slots for bugs, crystals and hotspots, so Hype has a visible effect in the world.

## 5. Merge, cut or hide
- **Merge:** Spa + petting + mood into Care; 2D Racing + Surf into the Arcade; EggHunt into Treasure Rush; fish, bug and star logs into one Collection book with Exhibits and Stickers.
- **Cut:** the 2D race as a paid daily; Spa job boost; hot/cold digging; numbered star lines; fake meadow bugs.
- **Hide until used:** the reef, abyss and canyon portals before their region date; seasonal entries out of season, collapsed to one "returns in" line; activities more than 5 levels away.
- **Do not cut:** log ids and saved counts. Config lists are append-only; map old items to new tiers with a migration.
- **Pace the unlocks.** Fishing 13, Apiary 14, Dig 16, Racing 16, Riding 16, Bugs 17, Exhibits 18 and Observatory 19 arrive in 7 levels (`Config/Unlocks.luau`). Proposed: Fishing 4, Bugs 6, Kitchen 9, Strays 10, Dig 12, Racing 14, Spa 15, Apiary 17, Observatory 19, Sky and Dive 20.
- **Guardrails:** every odds table visible, no paid tries, no streak that resets for being away, Reduced motion respected by every new effect.

### Critical Files for Implementation
- C:\Users\sim\Documents\monster ranch\.claude\worktrees\mania\monster-ranch-idle\src\shared\Kernel\Api.luau
- C:\Users\sim\Documents\monster ranch\.claude\worktrees\mania\monster-ranch-idle\src\client\Controllers\LiveRace.luau
- C:\Users\sim\Documents\monster ranch\.claude\worktrees\mania\monster-ranch-idle\src\server\Systems\Fishing\init.luau
- C:\Users\sim\Documents\monster ranch\.claude\worktrees\mania\monster-ranch-idle\src\shared\Config\Unlocks.luau
- C:\Users\sim\Documents\monster ranch\.claude\worktrees\mania\monster-ranch-idle\src\client\Controllers\DeepReef.luau
