# Audit: depth (22-23 Dec 2026)

Written by a read-only audit agent before the Monster Mania rework. Numbers under "Rework" are starting proposals. The decisions are in `../PLAN.md`; where the two differ, the plan wins.

Root: `C:\Users\sim\Documents\monster ranch\.claude\worktrees\mania\monster-ranch-idle`. Evidence paths are short: `Systems/X:n` = `src\server\Systems\X\init.luau`, `Config/X:n` = `src\shared\Config\X.luau`, `Screens/X:n` = `src\client\UI\Screens\X.luau`. Read-only audit: no tests run, no live play. Day and income figures are hand estimates from config. The Wardrobe and Codex screens were only grepped; MonsterDetail, FamePlaza, CodexMuseum and Mounts controllers were not read. All numbers under "Rework" are starting proposals, not simulated.

**Pattern across the domain:** the rules are solid, but almost every system is "pick a monster, press a button, wait, read a line of text". The best moments (baby born, monster retired, technique learned, gene hit) get the smallest shows, and most choices change a number no visitor can see.

### Breeding and hybrids: rebuild
- Loop today: pick two Adults, read odds, pay 10%, wait 20 min to 6 h, claim in a 2D dialog.
- Scores: fun 1, decisions 3, spectacle 1, long chase 3, social 1.
- Weak because:
  - No interaction between Start and Claim. The baby arrives in a 480x420 dialog with a 120 px icon (Screens/Breeding:406-449), while a shop egg gets the world cinematic.
  - Hard stop at 2 breeds per monster per UTC day (Config/Breeding:5) and 1 pod. The second pod is only sold for Robux (Config/Breeding:6; Screens/Breeding:487), which clashes with "generous to free players".
  - Hybrid is a flat 10% with no pity (Config/Breeding:9). A recipe pair can fail for weeks.
- Rework:
  - **Live nest.** Parents stand in a 3D nest on the plot, visible to visitors. New action `Breeding.Court {pod, taps}`: an 8-beat heartbeat rhythm, once per breed, scored by Perfects. Up to +10 points on hybrid chance and surge 8% to 14%. The planner shows "10% now, up to 20% with a perfect courtship". Skipping costs nothing.
  - **Hybrid pity.** State `Breeding.pity[recipeId]`: +5 points per miss, guaranteed by the 10th try, shown as a filling heart. A recipe book shows silhouettes and element hints; first discovery triggers a server banner and a sticker pack.
  - **Breeding skill 1-99** (XP from breeds, Perfects, first S genes): pod 2 at Lv 10, pod 3 at 35, pod 4 at 70; tier-2 hybrids (hybrid x hybrid) at 50; triple-element at 80. The pass becomes a nest skin pack; existing owners keep an extra pod.
  - **Soft limit.** After 2 breeds a parent is "sleepy": it can still breed, with no surge and no courtship bonus. No daily wall.
  - **Birth cinematic.** Reuse the `Config/Cinematics` hatch tables by rarity. Parents lean in, the egg cracks to the courtship rhythm, and inherited features light up one at a time with rising pitch. Files: Systems/Breeding, Logic/Breeding, Screens/Breeding, Controllers/Cinematics, Kernel/Api. Append new rolls after the existing seeded draws; never reorder them.
- Verified:
  - The comment at Config/Breeding:31 says every pair of the six launch elements breeds a hybrid. Ember+spark and sprout+tide have no recipe (13 of 15). Six Light/Void pairs are also missing.
  - `estimateOutcomes` duplicates Logic/Breeding in the client (Screens/Breeding:55-120). Delete it.

### Genetics, Pedigree and GeneLab: rework
- Loop today: inherit pairs of 0-10 genes; tune the weaker gene for Stardust at 90/60/35%, 5 a day.
- Scores: fun 1, decisions 2, spectacle 0, long chase 3, social 0.
- Weak because:
  - "Genes only change stats... never how a monster looks" (Config/Genetics:2-3). They max at +20% of a stat and never touch income, so an idle player has no reason to care.
  - A failed tune burns the Stardust for "No luck this time" and a row shake (Screens/GeneLab:293-295).
  - The pedigree stores two generations and has no gameplay use.
- Rework:
  - **Visible genes.** Add looks genes (body colour, pattern, horns, tail, eyes, glow), each a dominant/recessive pair. `prototypes/pet-genetics/{Lab,MonsterLab}.luau` already builds babies from two parents. New record field `m.look`; old monsters get a seeded look from their id that matches the current model, so nothing visibly changes.
  - **Grades show.** S in Power = heavier stance and sparks, Speed = trail, Luck = floating clovers. All five S = "Paragon": unique idle, gold nameplate, +25% own income, server banner.
  - **Splice game.** Stop a helix marker in a zone; the zone width equals the stated odds, so skill replaces the hidden roll. A miss fills `GeneLab.charge[stat]` and the third try always works. Drop the 5/day cap; price rises 25% per tune that day.
  - **Bloodlines.** The pedigree screen becomes a named family crest. Each unbroken generation adds +2% income (max 10 generations). Founder portraits hang in the barn.
  - Plugs in: Breeding skill XP; Perfect splice gives Hype; pen synergy "Family" (parent and child share a pen) +10%.

### Dojo and techniques: rebuild
- Loop today: spend 300/900/2000 Stardust, wait 20 min/1 h/3 h, collect a line of text.
- Scores: fun 0, decisions 2, spectacle 0, long chase 1, social 0.
- Weak because:
  - One mat in total (Systems/Dojo:94), no training action. The result is a text line and a pulse (Screens/Dojo:388-390).
  - 16 techniques share six number sets by kind, fire every 4th action, and a fully trained team gains about +4.5 win points. The Arena ignores them.
  - Forget refunds nothing (Screens/Dojo:363), which punishes trying things.
- Rework:
  - **Sparring.** Tap-block-strike against a dummy in the player's element. Each Perfect removes 3% of remaining time (max 60%); a flawless round gives +1 technique XP. Dust, camera punch and rising drum pitch.
  - **Dojo skill 1-99.** Mats 1/2/3/4 at Lv 1/15/40/75; tier-3 techniques at 30; element-mix combos at 60. Belts (white to black, 7) show on the monster and are its battle title.
  - **Distinct techniques.** Give each a rule, not a percentage: Ember "Backdraft" detonates burns, Tide "Undertow" swaps enemy order, Void "Echo" repeats the last ally move. Fire on a visible charge meter the player can trigger in manual fights.
  - **Combos.** Two learned techniques in one squad unlock a named finisher with its own Spectacle preset. Discovery fills a scroll of 28 combos.
  - Forget refunds 100% for the first 24 h, then 70%. Files: Config/Techniques, Logic/Dojo, Systems/Dojo, Screens/Dojo, battle logic. Fights must stay deterministic.

### Bond and Care: rework
- Loop today: pet, brush, play for +1 point each, once per kind per monster per 4 h.
- Scores: fun 3, decisions 1, spectacle 2, long chase 1, social 1.
- Weak because:
  - Gestures cannot be done well or badly; +1 is flat (Config/Bond:29).
  - Hearts stop at 10 and pay at most +5% own income (Config/Bond:39).
  - With many pen monsters the best play is hundreds of identical gestures.
- Rework:
  - **Scored care.** Perfects on play beats and brush rhythm give 1/2/3 points. Each monster has a seeded favourite gesture and spot, found by watching its reaction; a found favourite gives x2 for ever.
  - **Whole-pen care.** At Care Lv 15, one rhythm round plays for all monsters in a pen at once, with a chorus built from their voices.
  - **Endless bond.** Hearts 11+ become Soulmate ranks costing 55 + 15r points, each a cosmetic or behaviour: follows you, sleeps by the gate, learns your emote, matching friendship charm.
  - **Care skill 1-99:** free companion slots at Lv 10 and 30, new gestures at 20/40/60 (bath, hide-and-seek, dance). Care never decays; keep that rule.
  - Plugs in: any gesture +1 Hype, Perfect +3. Pen synergy "Best friends" when three share heart 5.

### Accessories and Wardrobe: keep and polish
- Loop today: buy with gems or ribbons, wear one per slot.
- Scores: fun 2, decisions 2, spectacle 1, long chase 1, social 2.
- Weak because:
  - 39-40 items, only sold, with no sets, dyes or rarity.
  - Tags matter only to Contests.
  - No celebration calls appear anywhere in Screens/Wardrobe.
- Rework:
  - 12 four-piece sets; the full set changes the idle animation and leaves a themed trail.
  - Dyes as sticker rewards; 24 colours stored as `acc[slot] = {id, dye}` with a Migrate and support for Workshop encoded ids.
  - Every activity drops 2-3 unique items (fishing hat, miner lamp) at skill milestones, so outfits say what you play.
  - "Dress the whole pen" and saved outfits; a spin-and-pose reveal on equip.
  - Pen synergy "Theme night": a pen all in one set gets lights and music, +10% income.

### Companions and Riding: rework, treat as one "Travel" group
- Loop today: one monster follows; one Adult can be ridden at 20-40 speed.
- Scores: fun 2, decisions 0, spectacle 2, long chase 0, social 3.
- Weak because:
  - A companion "earns nothing, fights nothing" (Config/Companions:4).
  - Slots 2-3 need VIP, and the error message sells it (Systems/Companions:153-155).
  - Every mount is only a speed value (Systems/Riding:38); no ability or progress.
- Rework:
  - **Companion helpers.** One small job by element: Tide +5% fishing bite speed, Stone digs a nearby treasure every 5 min, Spark +10% Hype gain. Scales 1x-2x with hearts.
  - **Free slots** from Care Lv 10 and 30. VIP keeps a fancy trail and a 4th, cosmetic-only walker.
  - **Mount moves by element:** Gale double-jump glide, Stone charge, Tide water-run, Void blink, Ember rocket hop. Riding skill comes from sky rings and routes (Perfect ring = chain, pitch up).
  - **Titanic mounts seat 3 friends.** The best social moment available here for its cost.
  - Clamp mount speed in races by class so a Legendary is not required.

### Traits, variants, Titanic and Editions: rework traits; keep and polish the rest
- Loop today: hatch, read traits, reroll with Star Shards or Scrolls.
- Scores: fun 2, decisions 2, spectacle 3, long chase 3, social 3.
- Weak because:
  - 20 flat traits with no ranks or pairs; only busy_bee and show_off affect coins.
  - Reroll exists twice (Mastery.Reroll and Merchant.Reroll) and its result is one toast (Screens/Mastery:404-407).
  - Titanic (1/2000) and Huge (1%) change looks only; no path other than luck.
- Rework:
  - **Ranks I-V.** A trait gains XP from its own theme (busy_bee from jars). Rank V adds a visible aura. New state `m.traitXp`.
  - **Resonance.** 15 named trait pairs, half of them across two monsters in one pen, listed in the synergy UI.
  - **One Reroll bench** taking either currency. Keep the shown odds. Add "keep old or new" after the roll and guaranteed choice after 10 rolls.
  - **Titanic by effort.** Feed Growth Fruit from every activity: 1,000 fruit makes one chosen monster "Grown Titanic" with its own badge, separate from "Born Titanic".
  - Titanic, Golden and Rainbow hatches use the Spectacle "server moment" preset. Editions: keep as is; the numbering is careful and safe.
- Risk: bred babies can reach 2.5x weight with no Titanic flag (Logic/Breeding `rollWeight`), so a heavier monster can look smaller than a Titanic.

### Codex and Museum: rework
- Loop today: discover forms, claim gems at milestones.
- Scores: fun 2, decisions 0, spectacle 1, long chase 3, social 0.
- Weak because:
  - Milestones count forms only (Logic/Codex:203-218), although variants are already recorded per line. No Golden, Rainbow, Huge or Titanic collection exists.
  - Rewards are gems plus a few titles; nothing in play changes.
  - The museum is built on the client for its owner only, so it impresses nobody.
- Rework:
  - **Four stamps per line:** Normal, Golden, Rainbow, Titanic. Each stamp gives +0.25% ranch income, capped at +60%; 96 lines x 4 = 384 stamps, so the bonus cap arrives at 240.
  - **Line diorama.** Fill a line's page to unlock its lore scene and a pen decoration of its habitat.
  - **Visitable museum** through the existing visit flow: server publishes 12 chosen exhibits per player, visitors leave a like, curator names the rooms.
  - "Nearly there" shelf: the 3 closest milestones and where to find each missing form.
  - Fish, bug, fossil and stray logs become chapters of one Sticker Book instead of separate tabs.
- Verified: all `BadgeIds` are 0, so no Roblox badge is ever awarded.

### Hall of Fame: rebuild the moment, rework the reward
- Loop today: max a monster, confirm, it vanishes; Stardust, a small element bonus and a statue.
- Scores: fun 1, decisions 2, spectacle 0, long chase 2, social 2.
- Weak because:
  - The most emotional act in the game shows a toast (Screens/HallOfFame:191-197). The server fires `HallOfFame.Retired` (Systems/HallOfFame:218) and no file in `src/client` names it.
  - Pay ignores stars (Systems/HallOfFame:207), and stars raise the level cap, so retiring at 1 star is always best.
  - Six flat upgrades run out; legacy caps at 60% per element (10 Mythics or 60 Commons).
- Rework:
  - **Ascension walk.** The monster walks a petal path past its pen friends, a montage plays (hatch date, best fight, hearts), it leaps to the plinth and turns to gold. About 9 s, skippable. Tone: graduation, not goodbye.
  - **Pay = base x StarMult x variant (Golden 1.5, Rainbow 3) x (1 + 0.05 x hearts).**
  - **Statue auras.** 12 active plinths, each with a line-based aura (such as +8% to its element). Choosing the 12 is the build.
  - **Spirit egg.** Retiring gives one egg of that line with +2 on its best gene, so its line lives on. This also feeds Bloodlines.
  - Legacy past 60%: `60 + 10 x log2(1 + extra/60)`, never fully stops.
- Verified:
  - Confirm shows legacy for the first element only (Screens/HallOfFame:134-136); the server grants all elements (Systems/HallOfFame:167-179). Hybrids are undersold.
  - `RetiredCount` is the entry count, capped at 100 (Systems/HallOfFame:99-102, 200-203), and the Hall of Fame leaderboard uses it (Systems/Leaderboards:140-142). Every veteran ties at 100. Needs a separate lifetime counter.

### Rebirth and skill tree: rebuild
- Loop today: Lv 40 plus 50M x 3^stars coins; keep a few Heirlooms; +0.5x coins; 3 linear branches.
- Scores: fun 2, decisions 2, spectacle 3, long chase 1, social 1.
- Weak because:
  - Nothing new after star 3, and a hard stop at 10: "Your ranch already has every Rebirth Star" (Systems/Rebirth:141-143).
  - The tree has no exclusive choice and no respec; everyone ends identical.
  - The confirm opens with red "You lose..." (Screens/Rebirth:193-198), a loss frame aimed at children.
- Rework:
  - **A new toy every star:** 1 second farm layout, 2 auto-collect jars, 3 third trait, 4 tier-2 hybrid nest, 5 sky island, 6 weather control, 7 twin Frenzy, 8 fifth squad slot, 9 colossus armour, 10 Ascension gate. Each star also gets its own biome.
  - **Vows.** Choose 1 of 3 each rebirth, shown up front, lasting until the next: "One element only: x3 for it", "Tiny ranch: 3 pens, x4 each", "Wild: free rerolls, no fusion". Completed vows are badges on the gate.
  - **Fast return.** Cleared regions re-clear at one tap per region; pens refill with the best earners.
  - **Gains-first confirm.** Left: what you get. Right: what stays. Below, calmly: what starts fresh. No red.
  - Spectacle: ranch lifts, folds into a star, new biome unfolds; the whole server sees the beam.
- Verified:
  - Locked monsters are melted. `rebirth` checks only `m.busy` (Systems/Rebirth:149-168) and the file never mentions `locked`, while Sell, StarUp and Retire refuse locked ones. A child can lose a locked Titanic or numbered Edition. Auto-keep locked monsters for free, and warn by name for Titanic, Edition and Rainbow. **Fix before anything else.**
  - Only 5 biomes for 10 stars; `BiomeFor` clamps (Config/Rebirth:54-57), so stars 6-10 list an already-owned biome as a gain.
  - After rebirth the single pen fills by string-sorted id, not income (Systems/Ranch:419-431).

### Mastery: rework
- Loop today: XP past Lv 60 pays Star Shards; line points give a badge; season ladder.
- Scores: fun 1, decisions 2, spectacle 0, long chase 3, social 2.
- Weak because:
  - Starts at Lv 60, about day 130-140 for a normal player.
  - Line Mastery needs 21,500 points for its top tier (about 127 full monster lives) and gives no gameplay.
  - Three tabs of bars and text; tier-ups are server toasts (Systems/Mastery:192, 214).
- Rework:
  - Line Mastery opens at Lv 12 and changes play: Bronze +10% line income, Silver a new idle and colour, Gold a guaranteed trait choice on hatch, Mythic an exclusive form. Top tier falls to about 6,000 points.
  - Ranch Mastery becomes the sum of the new activity skill levels. Do not keep a second overflow XP bar beside Skills.
  - The Constellation becomes a real star map the camera flies through; buying a node lights a star above the ranch.
  - Mythic Ladder: a weekly best-10 per source, so variety wins over grinding.
- Verified exploit: `StageCleared` fires on every win (Systems/Expeditions:646), and Mastery gives 3 points per line each time (Systems/Mastery:227-236, 467-469). Fights have no stamina cost. Re-fighting stage 1 with 5 lines gives 15 points a win: the 800-point top ladder tier is about 533 trivial wins, and it feeds the weekly leaderboard. The payload already has `first`; pay only on first clears, or cap at 10 wins per line per day.

## 1. Highest-impact changes, ranked
1. **Rebirth rebuild with Vows, a toy per star and the Ascension layer** (L). Ship the locked-monster fix alone first (S).
2. **Breeding rebuild:** live nest, courtship, pity, birth cinematic, free pods (L).
3. **Genes you can see,** plus Paragons and Bloodlines (L; the prototype cuts risk).
4. **Ascension walk, statue auras and spirit egg** (M).
5. **Care, Companions and Mounts with abilities** and whole-pen care (M).
6. **Codex stamps and visitable museum** (M).

Do the small verified fixes in the first week: locked melt, `StageCleared` farming, Hall leaderboard cap, dual-element legacy text, pen refill order, two missing hybrids.

## 2. Prestige math
Normal player: 45-60 active minutes a day, about 2-3.5k Ranch XP a day. Keen: about 3 h, 10k XP.

| Milestone | Gate | Normal | Keen | Gives |
|---|---|---|---|---|
| Hall of Fame | Lv 20, 26.8k XP | day 10-14 | day 3-4 | 5-400 Stardust, +1-6% element, 1-4 shards |
| Rebirth 1 | Lv 40, 157k XP, 50M | day 50-55 | day 16 | x1.5 coins, 4 Heirlooms, biome, tree |
| Rebirth 5 | 4.05B | 1-2 weeks later | days later | x3.5 coins, last new biome |
| Rebirth 10 | 984B (1.48T total) | 4-6 weeks after the first | sooner | x6 coins, then a hard stop |
| Ranch Mastery starts | Lv 60, 437k XP | day 130-140 | day 44 | 1 shard a level, +3 every 10th |
| "Max" Mastery | no cap; Lv 100 = 1.49M XP | over a year | about 5 months | 130 shards of the 313 the shop costs |

- **Too late:** Rebirth 1 costs only about 1.6 h of income; the level is the real gate. Days 14-50 have no prestige goal.
- **Where the chase dies:** (a) after star 3, only a multiplier; (b) at star 10; (c) when about 28k Stardust buys every Hall and tree upgrade; (d) in Mastery, whose costs outrun its shards.
- **Relative value falls:** cost is x3 a star, while the gain drops from x1.5 to x1.09.
- **Wasted at full build:** hatch speed caps at 75% (Config/Economy:105). Incubator 40 + Hall 15 + Rebirth 20 already equals 75, so Mastery's 61-shard "Warm Nests" does nothing.

Proposed layers:
- **Rebirth (layer 1):** gate Lv 30, 25M x 3^stars, about day 25-35. Multiplier `1 + 0.5s`. Ten stars, a new toy each.
- **Ascension (layer 2), at 10 stars:** resets stars and tree; keeps monsters in the Vault, Codex, bonds, cosmetics, skills. `Nova = floor(3 x (coins this ascension / 1e12)^(1/3))`: 1.48T gives 3, 10T gives 6, 100T gives 13. Each Nova +25% coins for ever and one node on the star map. Star costs x2 per ascension. By this formula alone ascensions 2-5 take about 1.1x, 1.5x, 2x and 2.9x the first; the star map must win some of that back, so simulate before locking.
- **Colossus (layer 3, never resets):** every retire and rebirth feeds mass equal to the Stardust earned. `height = 8 + 6 x log2(1 + mass/100)` studs: 14 at 100, about 48 at 10k, about 88 at 1M. +1% all income per 2 studs. Each 10 studs adds a player-chosen part (wings, crown, volcano back) taken from retired lines, so no two match.
- Decide in advance what happens to coins above 1e15 in saves and labels.

## 3. Cross-system links worth making
- Retire -> spirit egg -> Breeding -> Bloodline -> Pedigree crest: one long family story.
- Hearts -> companion job strength, mount move, second technique slot (exists), retire pay.
- Pen synergies: Family, Best friends, Theme night, trait Resonance, Colour chord (visible genes match), Full evolution line. All six come from this domain; compute them once in a shared `Logic/Synergy`.
- Skills fit Breeding (with GeneLab), Dojo, Care and Riding. **Bad fit:** Hall, Rebirth, Codex and Mastery. They measure other play and should not have a level of their own.
- Hype fits courtship, splice, sparring, care and rings. **Bad fit:** retire, rebirth, fuse, reroll. Never let a combo timer hurry an irreversible choice.
- Stickers: first hybrid, first S, each belt, each Soulmate rank, each vow. Packs earned only, never sold.
- Frenzy: nests glow and courtship accepts looser timing; do not raise rare odds, so nobody feels forced to be online.

## 4. Merge, cut or hide
- **Merge** Hall upgrades, Rebirth tree and Mastery perks into one star map. Hatch speed, jar size, loot, boss damage and breeds per day are each sold in 2-4 lists today, and Mastery reuses the Hall names "Warm Nests" and "Deep Jars" (Config/Mastery:154,163; Config/HallOfFame:18,42). Refund spent currency in Migrate.
- **Merge** both trait rerolls; GeneLab into the Breeding screen as a tab; Pedigree likewise; Companions and Riding into "Travel".
- **Merge** the Fish, Bug, Fossil and Stray logs into the Sticker Book.
- **Cut** Ranch Mastery's own XP bar, technique forget with no refund, the 5-a-day tune cap, the client odds duplicate.
- **Hide until used:** Dojo until the first lost fight after Lv 24, gene numbers behind an "i" (show grades), Mythic Ladder until a line is Bronze, Editions unless one is owned or live.

### Critical Files for Implementation
- C:\Users\sim\Documents\monster ranch\.claude\worktrees\mania\monster-ranch-idle\src\server\Systems\Rebirth\init.luau
- C:\Users\sim\Documents\monster ranch\.claude\worktrees\mania\monster-ranch-idle\src\server\Systems\Breeding\init.luau
- C:\Users\sim\Documents\monster ranch\.claude\worktrees\mania\monster-ranch-idle\src\shared\Logic\Genetics.luau
- C:\Users\sim\Documents\monster ranch\.claude\worktrees\mania\monster-ranch-idle\src\server\Systems\HallOfFame\init.luau
- C:\Users\sim\Documents\monster ranch\.claude\worktrees\mania\monster-ranch-idle\src\server\Systems\Mastery\init.luau
