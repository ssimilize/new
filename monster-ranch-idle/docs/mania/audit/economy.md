# Audit: economy (22-23 Dec 2026)

Written by a read-only audit agent before the Monster Mania rework. Numbers under "Rework" are starting proposals. The decisions are in `../PLAN.md`; where the two differ, the plan wins.

ROOT = `C:\Users\sim\Documents\monster ranch\.claude\worktrees\mania\monster-ranch-idle`. Short refs below (`Economy:21`) mean ROOT\src\shared\Config\Economy.luau; "Sys/X" = ROOT\src\server\Systems\X\init.luau; "Scr/X" = ROOT\src\client\UI\Screens\X.luau; "Logic/X" = ROOT\src\shared\Logic\X.luau.
Basis: code reading and hand arithmetic. No tests, simulation or playtest was run. Every number in a "Rework" bullet is a proposed starting value; put it through a sim before locking. Scores are my judgement, ordered fun / decisions / spectacle / long chase / social.

### Eggs and Hatchery: rebuild
- Loop today: buy egg, place in slot, wait 30 s to 1 h, tap Hatch, watch a fixed reveal, tap "Nice! Next".
- Scores: 2 / 1 / 3 / 3 / 1
- Weak because:
  - The best moment in the game is passive: 1.5 s wobble, 0.35 s crack, 0.8 s burst, and tapping only skips it (src\client\Controllers\Hatchery.luau:93-97, 323-361).
  - Hatch XP is paid by rarity only (Sys/Eggs:374), so XP per slot-second falls with better eggs: about 0.5 Meadow, 0.12 Grove, 0.046 Crystal, 0.02 Royal. The cheapest egg is the best XP forever.
  - Incubators is a five-card form with a grid (Scr/Incubators:197-308). Eggs show no build-up as they near ready.
- Rework:
  - Interactive hatch: 3 crack taps on a pulse ring. A Perfect adds Hype, raises crack pitch by a step, and drops a small known bonus (5 food or 1 sticker shard). Never touch the rarity: the server has already rolled it. Say so on the odds panel.
  - Rarity tell: the shell glow starts at the egg's lowest rarity and climbs one colour per crack to the real one. A new species shows a silhouette first. Epic+ gets a world-space camera preset, Legendary+ a server shout and sky beam through Spectacle.
  - Hatch XP = hatchSeconds x 0.25 x rarity factor (1/1.2/1.5/2/3/4), minimum 8. This makes every egg tier roughly equal per second. File: Unlocks.luau, Sys/Eggs.
  - Hatching Skill perks: 10 = batch hatch x5 for eggs already mastered, 20 = one queued egg per slot, 35 = hold-to-hatch, 50 = twin chance 2% (shown), 75 = queue of 3. New egg tiers open at skill levels instead of only Ranch Level.
  - Species Mastery from duplicates (3/10/30/100 hatched): alternate idle, colour trim, +2% coins for that line, title. New state `profile.Eggs.mastery[line]`; subscribe to EggHatched.
- Bugs or risks:
  - Starlit eggs cost 150 gems (Eggs:78) and gems are sold for Robux (Monetization:54-58), so this is paid randomness. The region block and pity 40 exist (Eggs:86-87), but it still breaks the pillar. Make it a "pick 1 of 3 shown species" egg, or sell it for an earned-only currency. The VIP crate has the same problem (Monetization:103-115): always use its `fixed` gift.
  - The Hatch Rush ad takes 15 min off a timer (Monetization:136) while the header says "nothing here skips a timer" (:6). It is an ad, not a purchase; decide which rule wins.

### Shop (egg shop and restock): rework
- Loop today: check stock on a 5-minute clock, buy.
- Scores: 2 / 1 / 1 / 2 / 2
- Weak because:
  - Meadow flipping dominates: 150 coins in (Eggs:25), worst result sells for 249 (Common Lv 1 baby 0.416 coins/s x 600 s, Economy:91-92). Average is about 411, so +260 per 30 s egg or ~8.7 coins/s per slot, against 0.4 coins/s for keeping the baby.
  - Grove (4K, average sale ~854) and Crystal (90K, ~2.6K) lose badly when sold, so players learn "good eggs are bad".
  - A shared server clock exists, but a Royal appearing (15%, Eggs:69) is not a shared moment.
- Rework:
  - Baby sell factor 0.25: average Meadow sale becomes about 100. Rename the baby action "Release" and pay 1 treat plus species mastery on top.
  - Since that removes the accidental early income, cut pen 2 from 15K to 8K and add coins to early quests. Both changes must ship together.
  - Restock as a server event: a cart rolls into the plaza, horn sound, stock flips up card by card. A Royal turns the cart gold for everyone.
  - Wish-list one egg: guaranteed in your own stock within 12 restocks, counter shown. New `profile.Shop.wish`, action `Shop.SetWish`.

### Monsters (growth, feeding, levels, stars): rebuild
- Loop today: feed 3 or 5 meals, buy levels to the cap, wait, grow; later fuse copies for stars.
- Scores: 2 / 3 / 2 / 3 / 1
- Weak because:
  - Level cost ignores rarity (Economy:21-24). At Lv 39 an Epic adult pays 4.2K coins for about +24 coins/s (3 min payback); a Common takes over an hour. Rarity decides everything and coins stop mattering.
  - Levels are silent numbers: x1.07 each, no milestone, no visual change, no choice. Feed is a list of rows and buttons in a popup (Scr/MonsterDetail:429-527).
  - Mood is only +/-10% income (Economy:43-45) and is the only reason to feed an Adult.
- Rework:
  - Level cost x rarity factor 1/2/4/10/25/60 on coins. Treats: 0 for Lv 1-9, then ceil((lv-9)/4). Cheap start, real late sink.
  - Milestones at 10/20/30/40: visible change (bigger, aura, trail, crown) plus pick 1 of 2 shown perks (e.g. +8% coins or +8% ATK). New field `m.perks`, action `Monsters.PickPerk`, applied in Logic/Formulas. Existing monsters get their picks retroactively.
  - Hold-to-level: ramps from 2 to 10 levels/s with rising pitch, sends batched `times`. Ends in a slam at milestones.
  - Feeding in the pen: throw food, monster runs and catches it. A favourite flavour per species gives x2 mood; three catches in a row is a Perfect. Mood 90+ becomes "Happy": hearts, dance, +25% mutation chance.
  - Star-up ceremony: both monsters orbit, merge and flash the new star; show gain before confirming. Rearing Skill: 15 = feed whole pen, 30 = grow whole pen, 60 = second milestone re-pick free.
- Bugs or risks:
  - Growth is locked behind treats a new player does not have; see Quests.
  - StarUp accepts a fodder of any level, stars or variant with no server check (Sys/Monsters:625-647). The client only says "X will be gone for good" (Scr/MonsterDetail:714-716), never that X is Golden, 3-star or Lv 40. Warn on those, and return the treats spent.
  - StarUp publishes no server bus topic and gives no XP, so no quest, Skill, Hype or sticker drop can see it. Add `MonsterStarred` to Api.Topics.

### Ranch pens and jars: rebuild
- Loop today: wait, tap the jar label over each pen, buy the next capacity or jar tier.
- Scores: 2 / 2 / 2 / 2 / 2
- Weak because:
  - The base jar holds 1 h (Economy:57), so an 8 h sleep keeps 12.5%. The 8 h jar costs 8.42M coins per pen (Economy:58-60) and VIP sells +4 h (Monetization:27). That is a penalty for being away with a paid fix.
  - A pen is only a sum: no reason to pair monsters, so "arrange your ranch" has no decision in it.
  - The jar is a 116x52 UI card (Controllers\World.luau:1076-1134), not an object you want to hit.
- Rework:
  - All jars hold 8 h from the start. Jar tiers become Glass/Copper/Gold/Crystal: +5/10/20% pen coins, bigger model, better burst. Refund owned tiers above 1 as the new equivalents. VIP cap perk becomes cosmetic plus the fixed gift.
  - Real 3D jar that fills, rattles at 80% and glows when full. Tapping several jars within 3 s chains pitch and coin size; the full-ranch chain is a Perfect.
  - Pen synergies, always listed on the pen sign: 3 of an element +15%, 5 +35%; a full evolution family +25%; 4+ different elements "Rainbow Pen" +20% and +25% mutation chance. Pure function in Logic, applied through `Ranch:RegisterRateModifier`.
  - Endless coin sinks: Ranch Wonders (windmill, carousel, floating castle), each with 25 visible tiers at 1M x 4^tier, +2% ranch coins per tier. Other players can see and climb them.
  - Ranching Skill: 10 = Collect All bell, 25 = jar golden coin chance, 40 = second synergy slot.
- Bugs or risks:
  - Jar XP farm: any collect of 1 coin or more pays 3 XP (Sys/Ranch:302-311, Unlocks:236) and the rate limit is 10 calls/s (src\shared\Kernel\Api.luau:276). About 3 XP/s from the starter alone, up to 30 XP/s for a scripted client, which is Lv 60 in ~4 h. The same taps finish the "collect jars" daily and weekly in seconds. Fix: XP and quest credit only when the jar was 10%+ full, scaled by fill.
  - Auto-Collect passes `xp = false` but still publishes JarCollected, so pass owners lose jar XP while their jar quests complete themselves. The fill-based rule fixes both.

### Feed Garden: rebuild
- Loop today: plant a flavour, wait 10 min, harvest 5 food.
- Scores: 1 / 1 / 1 / 1 / 0
- Weak because:
  - Food costs a flat 20 coins, unlimited (Economy:88). The full 21M-coin garden yields 40 food per 10 min, worth 800 coins (Economy:79-85).
  - It lives in a menu tab of cards (Scr/Ranch:599-743), with coloured circles for crops.
- Rework:
  - Remove the four basic flavours' role as product. Garden grows things the shop never sells: favourite foods, kitchen ingredients, and treat berries (1 treat per plot-harvest, the renewable treat source the game lacks).
  - Walk-up plots, crops with 4 visible stages, watering as a timing Perfect (+1 yield), rain waters all.
  - Crop rolls on harvest: giant 1 in 40 (x5), golden 1 in 100, weather crops during matching weather. Odds shown. Giants can be shown at the ranch gate.
  - Farming Skill 1-99 opens 12 crops, one about every 8 levels. Upgrade prices drop to 10K/150K/2M.

### Welcome Back: keep and polish
- Loop today: list of what happened, collect, optional x2 ad.
- Scores: 2 / 0 / 2 / 1 / 0
- Weak because: only the first 6 items show and the rest are silently dropped (Scr/WelcomeBack:163-166); cards cannot be tapped.
- Rework:
  - Ranch diary: 3 to 5 short scenes with your own monsters ("Biscuit dug up 12 treats"), then one big coin pour. Every card jumps to its place; "and 4 more" expands.
  - End with one "do this next" button that picks the most valuable ready thing (egg, grow, jar, order).

### Currency and Rewards: keep and polish
- Loop today: plumbing plus the reward card.
- Scores: 2 / 0 / 3 / 1 / 0
- Weak because: treats are the true bottleneck but have no HUD counter of their own; they fly into the food counter (src\client\Controllers\Celebrate.luau:83).
- Rework:
  - Give treats their own counter with a "where to get" tap. Celebrate already sizes rewards by income (Logic/Celebration); make it the backend of Spectacle instead of replacing it, and queue cards so two never overlap.

### Progression (Ranch Level and unlocks): rework
- Loop today: do anything, fill XP, see a banner.
- Scores: 2 / 0 / 2 / 2 / 1
- Weak because:
  - A level-up itself grants nothing; it only fires the event and lists unlocks (Sys/Progression:89-94).
  - Unlocks arrive in clumps (Unlocks:36-134): four at Lv 5, five at Lv 6 (pen 2, expedition slot 2, jobs, bounties; contests and merchant follow at 7), five at Lv 10, about 30 systems by Lv 30.
  - Then a desert: Lv 30 to 60 is ~361K of ~437K total XP, with unlocks only at 35, 40, 42, 45, 50, 55 and 60.
- Rework:
  - Every level pays: income-scaled coins (10 min), 3 + lv/5 treats, and a sticker pack every 5th. Every 10th is a Landmark: the ranch visibly grows, server sees fireworks.
  - One or two unlocks per level. Move jobs to 9, contests to 11, orders to 13, dig site and riding apart (both 16 today). Never move a feature later for existing saves: grandfather what is already open.
  - Fill 31-59 with things that suit it: second synergy slot, Wonders, extra garden plots, skill prestige marks. Skills then carry 60+, with Ranch XP also paid by Skill level-ups (Skill level x 10).

### Quests (tutorial, dailies, achievements, Ranch Pass): rebuild
- Loop today: follow arrows; then 3 dailies, 36 one-time achievements, a 15-tier pass.
- Scores: 2 / 1 / 1 / 2 / 0
- Weak because:
  - The board is rows with bars and Claim buttons (Scr/Quests:102-165). No choice, no story.
  - Pass: 15 tiers x 300 XP = 4,500 XP and dailies give 300 a day, so it is done around day 10-15 of 42. Seasons also leave gaps with no pass (67, 56 and 28 days by the configured dates).
  - No achievements for levels, stars, jobs, kitchen, fishing or bugs.
- Rework:
  - Tutorial order: hatch, collect, buy, hatch, feed, LEVEL (new step, hold-to-level), GROW, battle. With treats free for Lv 1-9 the wall is gone; cost is ~827 coins, so raise the first-jar reward from 300 to 1,200.
  - Script 3 guaranteed surprises in 10 minutes: first Perfect hatch, first growth (already 15 s, Economy:31), first mutation in the scripted rain.
  - Dailies: a board of 5, pick any 3, one reroll. At least one card matches your highest Skill and one is under 2 minutes.
  - Achievements become endless tiers (10/100/1K/10K) with a trophy room object per family. Pass: 40 tiers, then endless bonus tiers of 300 XP each; a free "Evergreen" track runs whenever there is no season.
- Bugs or risks:
  - VERIFIED TUTORIAL WALL. Step 6 says "Your starter is ready. Tap Grow Up!" (Quests:34), but growth needs Lv 10 (Logic/Formulas:158, Economy:10). That costs 13 treats; a new save has 0 (Sys/Currency:36-49), and no earlier step grants treats or mentions levels. The way out is stage first clears at 2 treats each (Regions:394), about 7 stages, which the tutorial teaches afterwards.
  - Tests hide it: tests\specs\Integration.spec.luau:66-72 grants 1e6 coins and 50 treats, and tests\specs\Quests.spec.luau:102 publishes MonsterEvolved by hand. Add a spec that plays chapter one with only what the game gives.

### Weekly goals and Login Streak: rework (merge into Today)
- Loop today: weekly chest in 3 steps; 7-day calendar plus 28-day track.
- Scores: 1 / 0 / 1 / 2 / 0
- Weak because:
  - A broken streak restarts at day 1, softened by one shield a week, and Reminders sends a streak-ending message a set time before it breaks (src\shared\Config\Reminders.luau:15, 34). That is a loss threat aimed at children.
  - Quests, Weekly, Daily calendar and Orders are four places for one question: what should I do today?
- Rework:
  - Calendar counts days played and never resets. Delete the shield, the streak counter and the reminder kind. Convert the current streak into days already counted.
  - Weekly goals become one server or club-wide picture that fills with everyone's help, plus your own chest steps.

### Orders: rework
- Loop today: up to 3 cards a day ask for a monster or food; hand it over.
- Scores: 2 / 3 / 1 / 2 / 1
- Weak because:
  - A monster order pays 3x sell price, i.e. 30 minutes of that monster's own output, plus 5-25 gems, for losing it forever. A food order costs ~3-8K coins of shop food for 10-20 gems plus treats and is nearly always better.
  - Buyers have reputation levels but appear only as text on a card (Scr/Jobs:480-560).
- Rework:
  - Buyers walk to your gate, react, and leave with the monster on a cart. Six buyers, each a 10-order story chain ending in a unique decor or species skin.
  - Pay 2 h of the monster's output plus treats equal to half of what was spent on it. Former monsters send a postcard with a small gift, so handing over is a happy event.
  - "Goods" orders must ask for garden or kitchen products, not shop food. Trading Skill raises order slots 3 to 6.

### Jobs: rework
- Loop today: put a monster in a slot, collect up to a storage cap.
- Scores: 1 / 2 / 1 / 1 / 0
- Weak because:
  - Output is a rate label and a bar (Scr/Jobs:304-400); workers are not described as visible at work there. Forager pays food that costs 20 coins.
- Rework:
  - Show workers on the ranch: miner at a rock face, scout with a spyglass, guard on patrol. Collect by tapping them, chained like jars.
  - Shift event every ~30 min of online play: pick 1 of 2 outcomes ("dig deeper: 2x ore, 10 min" or "take the gem now"). Nothing is lost by ignoring it.
  - Worker job levels 1-10 with a hat per level. Forager brings ingredients and treat berries. No separate Skill: jobs feed Ranching.

### Weather and mutations: rebuild
- Loop today: every 20 min the server may roll 4 min of weather; penned monsters get a small mutation chance.
- Scores: 2 / 1 / 3 / 3 / 4
- Weak because:
  - 4% (12% on matching element) per monster per event (Config/Weather:23-24) and ~1.3 events an hour: a mixed pen of 6 sees roughly one mutation every 3 h. Aurora is ~1 per 65 server-hours at 1%.
  - Nothing a player does raises the odds, so the best server moment is spent watching.
  - A monster holding 2 mutations that do not combine refuses a later Prismatic x8 (Logic/Mutation:39-41).
- Rework:
  - Roll every 7 minutes, plus one dedicated roll at nightfall. A 60 s forecast ("clouds from the west") gives time to swap monsters into pens.
  - Active play in weather: catch falling sparks, puddles or stars. Each catch charges one chosen monster by +2% chance, max +30%, bar shown. A Perfect run guarantees one roll.
  - Server charge meter: 100 catches together double the last minute's chance. This is the strongest use of Hype and Frenzy in the domain.
  - When full, let the player choose: keep or replace, or store it in a jar for the Gene Lab. New pending state `m.mutOffer`, action `Weather.ChooseMutation`; never expires.
  - Stormcalling Skill: 10 = 5 min forecast, 25 = daily free rain call, 50 = one mutation slot more, 80 = Aurora watch. Mutated monsters get visible effects from Spectacle presets.
- Bugs or risks:
  - VERIFIED: NIGHT WEATHER NEVER ROLLS. RollInterval and DayLength are both 1200 s (Config/Weather:9, 12) and both align to unix multiples (Logic/WeatherRoll:53-66). Every roll lands at the first second of day, so `nightOnly` weight is 0 (:30-32). Blood Moon, Lantern Night and the harvestmoon x3 boost never happen, and no other trigger for them exists in src. All natural weather falls in the first 4 minutes of a day.
  - Paid totems can be lost: if weather is active the handler queues in memory and returns true (Sys/Weather:52, 286-290), so a server shutdown eats a 49-249 Robux purchase. Save the queue per player and refund or replay on join.
  - The same tuning is copied in src\shared\Foundry\Almanac\rules\monster-ranch.luau and Foundry\SkyWeather\rules; change them together.

### Screens: MonsterDetail, Monsters, Ranch, Notifications: rework
- Scores: 2 / 2 / 2 / 1 / 0
- Weak because:
  - MonsterDetail puts portrait, 5 stats, genes, traits, feed, level, grow, diet, evolution, star, sell, rename, lock, style, ride, Gene Lab and Dojo on one 980x490 panel, with 26 px high buttons (Scr/MonsterDetail:105-417), too small for phones.
  - Selling uses the same red button weight as levelling; Ranch pushes every action through a side-nav form.
- Rework:
  - MonsterDetail: big 3D monster and three tabs, Raise / Battle / Family. One main button that always shows the next step. Minimum touch height 44 px. Move Sell under a menu.
  - Monsters: add auto-fill best pen, filter by element and mutation, bulk lock. Ranch upgrades happen at the object in the world; the panel stays as a shortcut.

### Fit with the shared layers
- Skills here: Hatching, Rearing, Ranching, Farming, Trading, Stormcalling. Do not add one per system; Jobs, Weekly, Welcome Back and Login should have none.
- Hype: good from hatch cracks, jar chains, feeding catches, harvests, weather catches. Feed it from server-validated topics with falling value for repeats of the same action, or jar tapping becomes the new farm.
- Bad fits: Hype on Login, Welcome Back, buying, selling and claims (rewards clicking, not play). Perfects on anything with a rarity roll must change bonus only. Frenzy should boost speed, coins and mutation chance, never egg odds.
- Stickers: drop from the first 3 Perfects per activity per day, then rarely. Packs are earned only, never sold.

## 1. Six highest-impact changes, ranked
1. Fix the tutorial wall and script the first 10 minutes, with an honest end-to-end spec (S).
2. Egg and hatch rebuild, shipped with the sell factor and new hatch XP (L).
3. Weather and mutation rebuild. The night fix alone is S; do it now (M).
4. Level rewards, unlock spread, jar XP fix (M).
5. Jars at 8 h, pen synergies, 3D jars, Wonders and rarity-scaled level costs (L).
6. One Today board: no-reset calendar, pick-3 dailies, endless pass (M).

## 2. Pacing worked from config (estimates)
- First 10 min: starter, 300 coins, 2 eggs, 3 meals, then stuck at step 6 needing 13 treats and ~827 coins. This is the worst point in the game.
- Hour 1: 2 Meadow slots give ~3.6K XP/h, so Lv 8-10 with ~15 systems open. Flipping gives ~60K coins/h, so pen 2 (15K) is no goal.
- Day 1: one Adult costs ~6.6K coins and 70 treats. Expeditions give ~6 treats/h per slot early, so treats allow about one Adult; breeding (Lv 12) needs two. Coins pile up with nothing to want.
- Day 7: about Lv 15-19 at an assumed ~2K honest XP a day. Pen 3 (500K) and Crystal eggs are good goals, the healthiest stretch. Raising one monster 1 to 42 takes 189 treats.
- Day 30: about Lv 27-30. Upper case, 4 full pens of Lv 40 3-star Epics, is ~22K coins/s or ~80M/h. All capacity, jar, barn, incubator and garden upgrades for six pens total ~146M, about 2 h of that income. A roster that size needs ~6.9K treats, so many will be below it, but the end is the same: pen 5 waits for Lv 40, pen 6 for Lv 66 and 10B, Rebirth for Lv 40. The pass ended two weeks ago. Nothing to buy.
- Wrong numbers to change first: treat cost at Lv 1-9, flat level cost across rarities, baby sell price, 1 h jar, hatch XP, garden yield, pass length, weather interval.

## 3. Cross-system links worth making
- Weather grows weather crops; those crops are the favourite foods that raise mutation chance.
- Orders ask for garden, kitchen and mutation goods; buyers' story rewards are Wonders parts.
- Pen synergy uses the evolution branch chosen by diet, so feeding decides the ranch layout.
- Species Mastery, Codex and Stickers share one species page instead of three collections.
- Expedition squads bring back pen mood and decor; Happy pens give the squad a small boost.
- Friends on your ranch add to the jar chain and weather charge, replacing passive friend boost as the main reason to visit.

## 4. Merge, cut or hide
- Merge: Quests + Weekly + LoginStreak + Orders list into Today. Jobs into the Ranch world and panel. Incubators and Egg Shop into one Hatchery place.
- Cut: streak shield and streak reminder, jar duration tiers, basic food as a garden or forager product, VIP crate lottery, one-shot achievements as a separate list.
- Hide until first use: Gene Lab, Dojo, Style and Ride buttons on MonsterDetail; locked HUD buttons (show only the next one coming).
- Not covered in depth: I read only parts of Scr/Jobs and Scr/LoginStreak, and not the full Hud or Interaction controllers. The HUD needs its own pass before new buttons are added.

### Critical Files for Implementation
- C:\Users\sim\Documents\monster ranch\.claude\worktrees\mania\monster-ranch-idle\src\shared\Config\Economy.luau
- C:\Users\sim\Documents\monster ranch\.claude\worktrees\mania\monster-ranch-idle\src\shared\Config\Quests.luau
- C:\Users\sim\Documents\monster ranch\.claude\worktrees\mania\monster-ranch-idle\src\client\Controllers\Hatchery.luau
- C:\Users\sim\Documents\monster ranch\.claude\worktrees\mania\monster-ranch-idle\src\server\Systems\Ranch\init.luau
- C:\Users\sim\Documents\monster ranch\.claude\worktrees\mania\monster-ranch-idle\src\server\Systems\Weather\init.luau
