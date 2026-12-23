# Audit: combat (22-23 Dec 2026)

Written by a read-only audit agent before the Monster Mania rework. Numbers under "Rework" are starting proposals. The decisions are in `../PLAN.md`; where the two differ, the plan wins.

All findings come from reading code; no tests or sims were run, and timings and percentages are my arithmetic. Paths are relative to C:\Users\sim\Documents\monster ranch\.claude\worktrees\mania\monster-ranch-idle. Not read: Screens/TreasureMaps, FightSquad/FightBolts/FightLoot, most of the 2D BattleReplay.

### BattleSim and techniques: rebuild (keep the maths, change the shape)
- Loop today: pick a squad, the server runs the whole fight, you watch.
- Scores: fun 1, decisions 2, spectacle 2, chase 2, social 0.
- Weak because:
  - No input or state is exposed: one closed function (Logic/BattleSim.luau:154-461). Targeting is a 50% coin flip on the front unit (251); Specials fire every 3rd action, useful or not (399).
  - Techniques barely matter: strike is 1.1-1.22 power (Config/Techniques.luau:51) against a Special's 2.2, and a technique pushes the Special back (BattleSim:398). Hand trace for a strike-Special monster: +2-4% damage over 8 actions, then 3-5% LESS in long fights. Cost: 3,200 stardust and over 4 hours.
  - A boss is one unit with a stat multiplier (517-524, 540-543); every wave is 3 enemies (Config/Regions.luau:24).
- Rework:
  - Resumable sim: `Start(allies, enemies, seed, opts) -> state`, `Step(state, command?, untilTurn) -> events`, `Finish(state) -> replay`. `Simulate` = Start + Step to the end, so old results stay identical (tests/specs/DojoBattle.spec.luau hashes replays).
  - A `mods` list per unit and per side (stat, rule, trigger effects): one engine for relics, food buffs, boss phases, tower rules and arena rules. Draw rng only when a mod needs it.
  - Statuses: Burn (4% max HP a turn, 3 turns), Soak (next Spark hit x1.5), Root (skip), Mark (+25% taken), Haste. Combos: Soak + Spark = "ELECTRIFIED!", chains to all.
  - Techniques stop delaying the Special, gain one status rider each, and become picture buttons in live fights. Boss kits as data: `phases = {{at=0.66, add=..}, {at=0.33, enrage=..}}` plus a "windup" event (next action 2.5x). This generalises phase2 (220-230).
- Conflict to settle first: tests/specs/DojoBalance.spec.luau calls its limits "owner-approved": a fully trained team may gain at most 8 win-rate points, and no technique may exceed 2x the median. Stronger techniques (say strike 1.8/2.1/2.4) need the owner to change that gate. Without that, put the power in status riders and live timing used in PvE only.
- Bug: `truncated` (459) is read by no client. An 11-unit, 40-turn raid can pass 400 events (63, 190), and then the killing blow is never shown.

### Fight presentation (Parts/Battle*, BattleArena): rework
- Loop today: a 3D diorama replays events at 0.14-0.55 s each; 2x, Skip, result card.
- Scores: fun 2, decisions 0, spectacle 3, chase 0, social 0.
- Weak because:
  - Every monster attacks the same way: one clip, one lunge, one sprite bolt (UI/Screens/Parts/BattleStage.luau:424-451, Visuals/BattleArena.luau:674-746). Caps are 4 bolts and 6 numbers (Config/BattleStage.luau:67-76).
  - The skill name is replaced in the same frame by "Super effective" (BattleStage.luau:432, then 435). Blast replays lunge and callout once per target (BattleSim:306-309).
  - Stage 1 and a raid share the same intro and card. No hit-stop, combo count or loot moment.
- Rework:
  - Config `SkillFx[id]`: camera, wind-up, 8 element signatures (meteor, wave, vines, lightning net...), 0.08 s hit-stop, shake, rising hit pitch. One Blast is one cast that hits everyone together.
  - Escalation: combo counter ("12 HITS!"), overkill numbers, slow-motion final blow with the winner's cry, then loot pops out of the beaten enemy before the card. Spectacle presets by size: wave S, boss L, raid and titan XL.
  - Boss intro 1.5 s (name slam, roar), skipped from the second viewing. Fast mode plays easy stages in 6 s.
  - Element callouts sit on the target; skill names keep the banner. Result card adds MVP, best hit and one tip ("Bring Tide here: x1.5").
  - Reduced motion and Low quality keep today's limits.
- Bugs: the Abyss "lights out" event draws nothing in 3D (no phase2 branch in BattleStage.luau:419-470; only BattleReplay.luau:371 has one). reef, clockwork and abyss have no theme and fall back to grass (Logic/BattleStage.luau:60).

### Expedition stages: rework
- Loop today: fight stage n, take a one-time reward, press "Fight stage n+1".
- Scores: fun 2, decisions 2, spectacle 2, chase 2, social 0.
- Weak because:
  - 20 near-identical nodes per region, and re-wins pay nothing (Systems/Expeditions/init.luau:616-628).
  - "Best squad" sorts by raw power, ignoring elements and who stands in front (UI/Screens/Expeditions.luau:528-543).
- Rework:
  - 3 stars per stage: win / nobody faints / one seeded challenge ("win in 6 turns", "no Tide"). Star chests at 15/30/45/60. Save `stars[region][stage]` as a bitmask.
  - Node types as data: wave, elite (1 strong + 2), ambush (5 small), treasure (no fight), puzzle squad (fixed foe, hint), boss with a kit.
  - Replays pay: 3 "first win of the day" stages, each 5 min of income plus a sticker roll. Auto-advance until a loss; Sweep for 3-star stages.
  - Smart squad: score by element multiplier, tankiest in front, one line saying why.
  - Adventuring skill: Lv 10 elites, 25 hard, 50 nightmare, 75 mirrored regions. This fills the gap while regions 6-10 are closed (first opens Dec 2027). Hype: +4 a win, +2 a Perfect.
- Risk: closing the retry ad early forfeits the retry (init.luau:594-597 clears lastLoss first).

### Timed expeditions and Loot: rework
- Loop today: pick a duration, wait, claim a toast.
- Scores: fun 1, decisions 1, spectacle 1, chase 2, social 0.
- Weak because:
  - Squad strength is ignored (init.luau:449-453) and one monster is enough (182), so one Baby earns as much as a full squad.
  - Loot is coins, food, treats and flat egg rolls (Logic/Loot.luau:85-132); the claim is a toast (Screens/Expeditions.luau:657-668).
- Rework:
  - Squad fit pays 80-150% of base: 80% floor, + power ratio (cap 40%), + 10% per element match (cap 30%).
  - Focus: Coins / Food / Eggs / Curios, x1.5 on that kind, x0.75 on the rest, shown before you go.
  - Trail events: one per run-hour, seeded at start, offline-safe. Two-choice cards at claim ("Follow the glow?": sure food, or a 40% egg with odds shown). Unanswered ones take the safe pick.
  - Claim ceremony: the squad walks in through the ranch gate with a backpack; items burst out one by one, rarest last, pitch rising. 4-8 Curios per region; a set gives +2% regional loot and a sticker page.
  - Loot tables become data with visible pity ("egg sure within 12 runs").
- Bug: the screen overstates egg odds by up to 20% on 8 h runs (Screens/Expeditions.luau:991 and 998 apply the duration bonus; Loot.luau:118-121 does not). `Loot.Expected` is already right; use it.

### Caravans: rework (fold into expeditions)
- Loop today: a 2-minute lobby, a 4 or 8 h run, +30% loot and a Grove Egg.
- Scores: fun 1, decisions 1, spectacle 0, chase 1, social 3.
- Weak because: nothing happens together after launch; same Grove Egg at every depth (Config/Regions.luau:410); the lobby dies in 120 s (409).
- Rework: add 15 min and 1 h runs; a visible wagon with every squad walking beside it; a 40 s launch mini-event (all tap to load crates, Perfects raise a 3-tier shared chest); the region's own egg; a one-tap join bubble in the world; friends +10%.
- Economy hole: only the host's cleared stage is checked (Systems/Expeditions/Caravans.luau:213-220). Joiners have no region or stage check (256-289), and loot is absolute (Regions.luau:384). A Lv 8 player in a Gloom 20, 8 h caravan earns about 84M coins. The spec is titled "the host's cleared stage" (Expeditions.spec:467), so carrying looks intended. Proposal: pay each member at min(host stage, own best + 5).

### Bounties: keep and polish
- Loop today: 3 wanted monsters a week on cleared stages, one paid win each.
- Scores: fun 2, decisions 1, spectacle 2, chase 2, social 1.
- Weak because: it is a cleared stage with one 1.5x enemy (Config/Bounties.luau:22), and all three pay the same (28-34).
- Rework: poster tiers (1.5x, 2x + trait, 3x + boss kit) paying x1/x2/x4. Two new posters a day, up to 5 waiting. Traits: Thief (steals a buff), Bomber, Splitter. A KO within the turn target hangs its photo on a Bounty Board at the ranch. One server-wide Most Wanted a day; the KO toast names the finisher.

### Stampede (Boss): rebuild
- Loop today: join, tap Cheer for 90 s, get the same chest.
- Scores: fun 2, decisions 0, spectacle 3, chase 2, social 3.
- Weak because:
  - It cannot be lost and taps do not matter. HP is 86.4 x power (Systems/Boss/init.luau:153-155, Config/Boss.luau:14); uncheered damage over 90 s is 90 x power. Zero taps wins at about 87 s, full cheer at about 72 s. Rewards ignore the result (233-274).
  - The boss's element never enters damage (302-314). The sure eggs for the top 3 follow raw squad power (251).
  - The modal shows a 150 px icon (Screens/Boss.luau:124-131) while the giant stands in the world.
- Rework:
  - 3 acts of 30 s: Charge (tap to the beat, rings on the ground), Weak Point (hit 1 of 3 coloured spots with a matching element), Rage (everyone holds Guard through slams, then a group finisher at full Team Hype).
  - HP is 1.2 x what the squads do on auto; skill adds up to 60%. Chest tiers Bronze/Silver/Gold/Rainbow by speed; a timeout still pays Bronze.
  - Personal score = Perfects over your own possible, so a new player can be MVP. Egg by grade: S 60%, A 40%, B 25%, sure after 4 misses, odds on screen. Titles: Loudest Cheer, Sharpest Eye, Best Guard.
  - Standing in the ring joins you; your real lead monster attacks. 8 bosses with a kit each; a Golden boss 1 in 12, announced one spawn ahead.
  - Action `Boss.Beat {act, taps}`, graded on the server from a seeded beat chart. Showdown skill XP; the finisher fills a third of Hype.

### Titan: rework
- Loop today: a dated 20-minute Stampede on a shared HP pool.
- Scores: fun 2, decisions 0, spectacle 3, chase 1, social 3.
- Weak because:
  - Only 3 invasions exist, all Apr-May 2028 (Config/Titan.luau:38-42).
  - HP is a fixed 4.5-5M (33-34) and damage is power per second (Systems/Titan/init.luau:401). One mid squad (about 4,800 power) can kill it alone in 16 minutes; 1,000 such players in a second or two, before the first 5 s report.
- Rework: weekly on Saturday plus Wednesday, 3 start times across time zones, one reward a week. HP counts effort, not power: each player adds 0-100 a minute; pool = players seen in the first 60 s x 100 x 9, set once, never raised. World phases at 75/50/25% change the sky and send adds to every ranch, where pen monsters defend. Every titan felled raises a permanent monument tier; a retreat carries progress to next week.
- Bug, serious but dormant until the first invasion: a fallen titan reopens. After finish() (init.luau:363) tick still finds the same window (374), calls openLobby (385-386), and that clears joiners and resolvedFor (265-270). This repeats until the 20 minutes end, and each quick re-join can pay another Titan Egg. Titan.spec misses it because its pool call is instant. Fix: remember the resolved startsAt and skip it.

### Arena and seasons: rework
- Loop today: refresh, pick 1 of 3 visible teams, counter-pick, watch; 5 a day.
- Scores: fun 2, decisions 3, spectacle 2, chase 3, social 1.
- Weak because: visible teams plus free refresh make counters easy; the defender never hears of it (Systems/Arena/init.luau:388-401 only moves rating); the meta is +10% on 3 lines for 8 weeks (Config/Arena.luau:48-54).
- Rework: Draft: bring 6, see the rival's 6, ban 1, field 3 in order. Weekly rule cards from the mods engine ("Tiny Titans"). Defence log with replays (store seed + teams), one Revenge a day, told kindly ("Your team held 3 of 5!"). Unlimited friendlies, 5 rated. No rating drop below a reached tier within the week. Tactics skill: Lv 30 fourth fighter in friendlies, Lv 60 second defence team. Later: live duels in the plaza ring.
- Risk: attempts and `done` are checked (358-363) before a yielding store write (373) and saved after it (403-408), and Net has no per-player lock. If that call takes over about 1 s, two attacks can both pass. Count first, refund on failure.

### Raids: rebuild
- Loop today: a lobby, the host presses Start, all watch one replay.
- Scores: fun 1, decisions 2, spectacle 2, chase 3, social 2.
- Weak because: nobody does anything (Systems/Raids/init.luau:277-289); needs 4 people on one server within 180 s; raids since 2.1 are walls tuned to near-max squads (Config/Raids.luau:9-14).
- Rework:
  - 4 roles: Striker (Focus), Guardian (Guard), Healer (Mend), Hype (charges Ultimates). Command rounds of 12 s; the server steps one shared sim on everyone's command or auto.
  - 3 rooms: adds, puzzle (light the lamps, turn gears in order), 3-phase boss. 4-6 minutes.
  - Easy/Normal/Mythic (enemy power x0.4/1/1.6, shards 3/6/10). Empty seats get helpers from friends' defence teams.
  - 10 shards make a chosen raid egg, so luck never blocks. 3 full-reward wins a day; more runs pay stickers and XP. Weekly affix, server first-clear banner.

### Trial Tower: rework (the Rift's proving ground)
- Loop today: click through identical floors until 3 losses.
- Scores: fun 1, decisions 1, spectacle 2, chase 3, social 1.
- Weak because: trivial floors are clicked again every week; only power grows (Logic/TrialTower.luau:37-39); it pays every 5 floors (Config/TrialTower.luau:38).
- Rework: Express lift to 80% of last week's best, milestones paid. A rule on every floor ending in 5. 3 named bosses. A friend's flag on their best floor. Every 10th floor adds a balcony with your monster on the hub tower.
- Risk (low): fight seeds here and in Treasure Maps use only values the client can read (Logic/TrialTower.luau:109-111, Logic/TreasureMaps.luau:99-101), so an exploiter can preview results. Mix in a private secret as DigSite does.

### Treasure Maps: keep and polish
- Loop today: 4 pieces, 1 guardian fight, 1 chest.
- Scores: fun 2, decisions 1, spectacle 2, chase 3, social 0.
- Weak because: pieces are rare (3% a run, Config/TreasureMaps.luau:35-39); the X is not a place in the world; only 3 decor pieces (52).
- Rework: the X appears in the world: hot/cold walk, dig (Perfect timing), the guardian bursts out, the chest erupts. Paper/Silver/Gold maps at 4/8/16 pieces. Riddle maps; party maps (each friend gets a chest). 6% drops, sure by the 15th roll. 20 map-only pieces.

## (1) Six highest-impact changes
Do the bug pass first (S): titan reopen, caravan payout, egg odds, callouts, phase2 in 3D, missing themes, truncation.
1. Resumable BattleSim + mods + live commands (L). Raids, Rift, arena rules and boss kits all stand on it.
2. The Rift (L).
3. Stampede as beats, weak points and guard (M-L). Everyone meets it from Lv 4.
4. Fight spectacle: grouped casts, SkillFx, hit-stop, final blow, loot pop (M).
5. Expeditions: stars, node types, squad fit, trail events, claim ceremony (M).
6. Raids with roles and rooms (L).

## (2) The Rift
**Does BattleSim support stacked relics as data today? No.** Usable now: per-monster `statMult`/`hpMult` (94, 101), squad-wide `statBonus` (94), the `boss` and `night` flags. It cannot carry damage between fights, change rules per unit or react to events.
Changes in src/shared/Logic/BattleSim.luau:
- 91-134 buildUnit: read `m.startHp`, apply `opts.mods`, copy the global rules to unit fields (SpecialCharge 64, CritMult 66, FrontShare 72, MaxShieldPct 73, technique Charge 370).
- 137-150: side-wide mods. 186-187: per-side state instead of one phase2 flag.
- 264-301 strike: hooks beforeHit, afterHit, onCrit, onKill (289), onHurt (292). Triggered hits cannot trigger again.
- 306-325: heal and shield multipliers, overheal. 380-408: turn-start ticks. 410-419: re-sort when speed changes.
- 189-204 log: kinds "relic", "burn", "revive" with `src = relicId`; cap 900; always log faints and the last blow.
- 439-460 return: start `hp` per unit and `final[key] = hp`. Client Logic/BattleStage.luau:247 must start bars at `hp`, not maxHp.
**Relics** `{ id, tier, hook, effect, value, stack }`; Rare x1.5, Epic x2 values; stack to 3.
- Work on today's stats and events: Lucky Clover (+12% crit), Sharp Tooth (crit damage +0.4), Encore Bell (crit = +1 Special charge), Popcorn (crit splashes 30%), Cactus Hat (+15% reflect), Big Shell (front +25% DEF, draws 80%), Grudge Rock (hurt = +4% ATK, 10 stacks), Mirror Pebble (reflect can crit), Bubble Wand (start with 15% shield), Overflow Cup (overheal becomes shield), Pillow Fort (shield cap 50% to 100%), Slam Pillow (shielded units +20% damage), Roller Skates (+15% SPD), First Bell (first turn charge +2), Metronome (Special every 2nd action, -20% power), Tailwind Kite (fastest acts twice on turn 1), Joy Buzzer (+15% stun on Specials), Tickle Feather (+50% to stunned foes), Phoenix Feather (first KO revives at 40%), Snack Sack (heal 15% between fights), Wild Paint (squad gains the lead's element), Rainbow Badge (+6% all stats per different element), Tiny Crown (under 3 monsters: +35% each).
- Need the new Burn status: Ember Jar (20% to burn), Bellows (+2 turns), Campfire Song (heal 2% per burning foe), Fireworks (burning foes explode on KO).
- Real builds: crit-charge, thorns-tank, shield-slam, stun-lock, burn, solo hero, rainbow. Curses: two relics for one drawback ("foes +15% HP").
**Run and anti-cheat:** `profile.Rift = { run = { depth, squad, hp, relics, offer, state }, best, essence }`. The seed and secret stay server-side, since profile data replicates and the replay returns `seed` today (BattleSim:456). Actions: `Rift.Start{ids}`, `Rift.Choose{room}`, `Rift.Pick{index}`, `Rift.Command`, `Rift.Leave`. The server rolls foes and 3 relics, saves the offer BEFORE sending it, accepts only index 1-3 in the right state, simulates, and sends events. The client never sends stats, results or relic ids. State saves after every step, so leaving resumes the run and rejoining cannot reroll. Snapshot the squad at start; do not mark it busy.
**Shape:** 12 fights in 3 acts, a choice of 2 doors (fight, elite, shop, campfire, mystery), 10-12 minutes, endless after. Losing keeps everything earned. Essence unlocks relics, never more than +20% power. A shared daily seed with a board. Free entries; no paid keys or rerolls.

## (3) Player influence and live input
- Before a fight: squad, order (slot 1 is the target half the time), elements, techniques, night, one ad boost. During: nothing but 2x and Skip (BattleStage.luau:303, 569). Stampede and Titan: tap count.
- Best way: **command gates**. A replay becomes a pure function of (squads, seed, opts, commands). The server steps to the next gate (every 2 turns, about 4-6 s of show) and sends that chunk; the client plays it and sends one command or "auto". Saved fights replay from seed + command log.
- Three big buttons: **Focus** (choose the target until the next gate), **Guard** (telegraphed hit -40%, Perfect -70% and a counter), **Ultimate** (full team bar: a chosen monster's Special at x1.5).
- Timing uses the shared Perfects rule. Tap times can be faked, so they only add a small bonus: Perfect +25%, Good +15%, nothing below auto.
- Auto stays free everywhere. Easy stages, Skip, Low quality and Arena defence run straight through. If the player leaves, the server finishes on auto. The round trip hides behind the last events of each chunk.

## (4) Cross-system links
- Curios and fossils unlock Rift relics; relics show in Exhibits. A Kitchen dish adds one mod to a run. Bond 5+ gives one cheer-back per fight.
- Reward chain: Bounty > raid shards; Raids > tower tokens; Tower > map pieces; Maps > Rift essence.
- Weather and night change arenas and mods (thunder: Spark +10%). The damage recap suggests a breeding goal.
- A Stampede S grade starts a 5-minute Frenzy for everyone there. Titan monuments and tower balconies stand on the hub.
- Monster Detail shows fights, best hit and nemesis. Postcards take the final-blow picture.

## (5) Merge, cut, hide
- One **Adventure** map screen: Stages, Runs, Bounties, Maps, Tower, Rift. Today the Expeditions header holds 3 tabs and 3 buttons (Screens/Expeditions.luau:229-284).
- Caravans become a "go together" switch on a run. Boss and Titan share one server module and one screen; most of that code is copied.
- Hide closed regions (5 of 10) and raids (3 of 5) behind one "Next: ... on <date>" card.
- Cut the Boss modal's fight view, the Arena Rewards tab (into Season), and raw power as the main advice.
- Bad fits: separate Skills for Bounties, Maps and Caravans (feed Adventuring instead); Hype for offline claims.

### Critical Files for Implementation
- C:\Users\sim\Documents\monster ranch\.claude\worktrees\mania\monster-ranch-idle\src\shared\Logic\BattleSim.luau
- C:\Users\sim\Documents\monster ranch\.claude\worktrees\mania\monster-ranch-idle\src\client\UI\Screens\Parts\BattleStage.luau
- C:\Users\sim\Documents\monster ranch\.claude\worktrees\mania\monster-ranch-idle\src\server\Systems\Expeditions\init.luau
- C:\Users\sim\Documents\monster ranch\.claude\worktrees\mania\monster-ranch-idle\src\server\Systems\Boss\init.luau
- C:\Users\sim\Documents\monster ranch\.claude\worktrees\mania\monster-ranch-idle\src\server\Systems\Raids\init.luau
