# Audit: market-research (22-23 Dec 2026)

Written by a read-only audit agent before the Monster Mania rework. Numbers under "Rework" are starting proposals. The decisions are in `../PLAN.md`; where the two differ, the plan wins.

## 1. Answer
The late-2026 hits combine a simple collect-and-earn base with an active stat you train to unlock zones, weekly Saturday updates, and short developer-run live shows. Our game already covers most collection and economy systems; the main gaps are live shows, shared server goals, friend-joining, an active train/chase loop, and event-specific progression, plus a likely trading-compliance gap (section 5).
Confidence: medium on what the big games do, low on which mechanic causes retention (I found no per-mechanic retention numbers).
Tags: [D] official doc/staff post, [C] third party or community, [U] unverified, [I] my inference. Sources S1.. at the end; pages were read 22-23 Dec 2026. Older context: `yard docs` report 05 (18 Nov), C:\Users\sim\.shipyard\bin\research\05-roblox-market-2026-11.md, not repeated here.

## 2. Games that matter now
Concurrent players: A = Statroblox "December 2026 latest snapshot", no exact time (S1); B = Bloxism, 23 Dec 04:40 UTC (S2). All [C]; trackers vary.

| Game | Now (A / B) | Known for |
|---|---|---|
| Anime Pixel Legends (Nov 2026) | 1.1M / 1.0M; peak 1.5M (S3) | hero squad collect, auto or manual battle, offline rewards, guild and world boss (S3) |
| Steal An Egg | 566K / 555K | steal eggs from bases; treadmill speed to reach rare eggs first (S9) |
| Blox Fruits | 431K / 414K | action RPG, fruit collecting and trading (report 05) |
| Adopt Me! | 175K / 175K | pet raising and trading; four grown pets fuse into Neon (S4) |
| Snipe For Animals | 170K / 170K; 281M visits | train Range on a dummy to reach new biomes; pen pays cash (S5) |
| Chop a Tree and Grow an Egg | 165K / -; 89M visits | strength gates trees; carry fruit home to feed the egg; mounts (S6) |
| Fisch | 156K | fishing with mutations, server-luck events (S16) |
| Bee Swarm Simulator | 116K | collectible bee hive; Beesmas season (mechanic from general knowledge [U]) |
| Fish It! | 92K | forgiving fishing loop (report 05) |
| Throw An Egg Into Space | 80K; 131M visits | train strength, throw egg higher; 5-player servers (S7) |
| Steal a Brainrot | 75K; 74.9B visits | conveyor of buyable creatures, theft, base shield, rebirth (S8) |
| Pet Simulator 99 | 63K | weekly updates, clan battles, event upgrade trees (S14) |
| Grow a Garden | 45K / 43K; 36.1B visits | offline growth, rotating stock, weekly online-claim exclusives (S10) |

Half-life warning [I from S1 plus report 05]: Throw Food For Animals peaked about 2.4M on 14 Nov and is no longer in the top 40 (floor 43K). Animal Hospital is gone from it too. Anime Pixel Legends is weeks old, so treat it as unproven.
Benchmarks: Roblox median D1 10.3%, D7 1.6%, D30 0.5% for 1M+ MAU games (GameAnalytics, updated 1 Sep 2026) [C, S11].

## 3. Mechanics we lack, ranked by retention evidence
Checked against the repo by grep and docs/SYSTEMS.md, not by playing. Already present, so skip: 5-minute global restock, offline earnings, codes, invite rewards, friend boost, opt-in notifications, rare-hatch broadcasts, limited editions, size tiers, in-game calendar.

1. **Co-play hooks** (strongest). Roblox ranks on "intentional co-play days per user" [D, S12, updated 18 Dec] and advises parties, guilds, trading, tournaments for D30 [D, S13]. We lack a join-friend/party button, tasks that pay more with 2+ players present, and a server or global progress bar. Examples: Fisch Cursed Seas (500M fish, everyone contributes), Grow a Garden Safari Harvest (two weeks) [C, S16]. No paid randomness, no pressure.
2. **Announced cadence through Roblox Events.** Official advice: small updates every 2-4 weeks, big every 2-3 months [D, S13]; announcing ahead lets players plan a return [D, S15]. We have date-gated content but no Roblox Event listings with "Notify Me" or RSVP prompt. The weekly online-only drop (Grow a Garden, S10) adds FOMO pressure on kids: give a catch-up path.
3. **Developer live show ("admin abuse").** Developer joins all servers, changes rules, drops rare things (format in section 4). Huge concurrency evidence: Aug 2025 Grow a Garden 22.3M and Steal a Brainrot 20M+ [C, S10, S8]. Retention: I found none; one critic says gains are short-term and gives no retention metric [C, S17]. Free if rewards are free; missing it is FOMO.
4. **Active training stat that gates zones.** Run/shoot/lift to raise Speed, Range or Strength, which opens the next biome with rarer spawns. In Steal An Egg, Snipe, Chop a Tree, Throw An Egg [C, S5-S7, S9]. Evidence is "shared by new hits", not measured retention [I]. No randomness. Note Roblox bars reward-driven video feeds on treadmills (report 05 S11).
5. **Contested world spawns, carried home.** A rare egg appears in a named biome, everyone gets a notice, players race, then walk it back (Steal An Egg resets [C, S9]; Steal a Brainrot conveyor [C, S8]; Chop a Tree carry [C, S6]). We have owner-only Strays and a seasonal egg hunt. Recommend every finisher gets one (no theft).
6. **Event as its own mini-game.** Own currency, upgrade tree, zones, leaderboards, a few weeks. PS99 Christmas RNG 2026 (boards closed 19 Dec) [C, S14]. Its core is auto-rolling; free rolls are fine, Robux rolls or dice would be paid random items. Big leaderboard exclusives push grind. We have event tokens, no tree or event board.
7. **Stacking server-wide boosts everyone sees.** Fisch "Taco Tuesday" +100 server luck [C, S16, date unclear]. Earned version is clean; a Robux-bought luck boost is a probability modifier with disclosure duties (S19).
8. **Interactive fights.** Auto-battle with manual ultimates, boss rush, live duels (Anime Pixel Legends, S3). Our fights are server replays. Evidence: one new game, weak. Its summons and crest rolls are gacha; do not copy those.
9. **Holiday advent calendar.** Steal An Egg: free daily claim, missed days lost [C, S9]. Pressure on kids; if used, allow catch-up. We have a streak with shield, not a seasonal calendar.
10. **Shareable rare moments.** Capture a mythic reveal and open the native share sheet or Share Link [C, search of DevForum]. Discovery, not proven retention [U].

Do not copy: theft/raiding of bases (loss pressure, saturated, report 05), paid gacha summons, boosts gated behind likes or Discord (+1 Speed, report 05). Subscriptions are absent in our game; I found no retention evidence for them.

## 4. Live-event formats
- **Weekly show:** Steal An Egg, Saturdays 15:00 UTC with the update, 30-60 min; commands hit every server; fast treadmill, egg-luck/earnings/mutation/size boosts, forced rare-egg drops naming egg and biome; boosts end with the session; listed as a Roblox Event; join 15-20 min early (7-player servers) [C, S9].
- **Holiday series:** Steal An Egg 24/25/26 Dec, about 1 h each, gifts [C, S9]. Steal a Brainrot 24-25 Dec 20:00-23:00 UTC; Throw An Egg 25 Dec 14:00 UTC; Adopt Me 25 Dec, 30 min, free pet from Santa; Ink Game 27 Dec 1 h, free rolls and revives [C, S18; guide sites, not official posts].
- **Concert/show:** Bruno Mars in Steal a Brainrot, Jan 2026, 12.8M peak [C, S8].
- **Long community goals:** two weeks or until the bar fills; personal plus community rewards [C, S16].
- **Announce tools [D]:** Events page with Notify Me, max 10 live or upcoming, 60-char update note once per 3 days, "Trending Events" needs 1,000 RSVPs (S20). Notifications: opted-in 13+, 1 per user per game per day, 99 chars, no false time pressure (S21); `scheduleTime` and send funnel added week of 14 Dec (S22).

## 5. Platform facts that matter
- **Paid random items** (announcement 26 May 2026, S19; doc S23) [D]: includes currency bought with Robux; numeric odds for every outcome totalling 100% before purchase; luck and pity effects disclosed and odds updated; no empty outcomes; a random item inside a bundle taints the bundle; use `ArePaidRandomItemsRestricted` with an alternative for restricted users (named: AU, BE, NL, UK, BR).
- **Likely gap:** games with trading must check `IsPaidItemTradingAllowed` [D, S19, S23]. Our code checks only `ArePaidRandomItemsRestricted` (src/server/Kernel/Adapters.luau:591-598), and Trade moves eggs and monsters while some eggs cost gems. No match for `IsPaidItemTradingAllowed` anywhere in src. Check Trade, Market, Gifts and TradingHub before the rework.
- A claim that paid random items are blocked for everyone 18 and under came from a search summary of a community proposal; the staff post says nothing of the kind [U, treat as false until Roblox says].
- **Ages** (doc updated 18 Dec) [D, S24]: Kids 5-8 (Minimal/Mild, chat off), Select 9-15 (up to Moderate), 16+. Evaluation now needs **100** unique plays from highly engaged players in 60 days (report 05 says 250; update it).
- **Australia:** Kids and Select games need an IARC questionnaire by 2 Feb 2027 to stay playable there [D, S25].
- **Pre-roll ads** from 15 Dec, no opt-out, 70% share; if new players drop straight into action, hold them using `Player.Presence` by 15 Feb 2027 [D, S26]. No `Presence` use in our src.
- **Rewarded video:** reward must be a developer product normally sold, not randomized, not currency-inflating; needs 2,000 monthly uniques [D, S27]. Check our Welcome Back x2 ad against this [I].
- **Subscriptions:** 49+ Robux or $2.99-14.99; no tiers [D, S28]. Free trials for passes are roadmap late 2026 [D, S29].
- **Engine/UI:** `ParticleEmitter2D` full release 9 Dec [D, S30] (the 2D overview post contradicts itself, calling it Studio beta too, S31); UIShadow (June, upgraded Nov), StyleQuery (May) released [D, S31]; SLIM batches repeated models on republish [D, S22]; UI blur, radial gradients, 500-stud low-end draw distance are roadmap, not shipped [D, S29].

## 6. Presentation
- Tier the reveal by rarity: longer and unique cutscenes for top tiers, a player-set "skip below rarity X", server or global announcement for the rarest (Sol's RNG) [C, S32].
- Common recipe in scripts: accelerating egg wobble, size pop, FOV punch with Back ease, rarity-coloured name [C, DevForum examples of mixed age]. We already have camera shots, shake and in-world hatch, so the gain is per-rarity escalation.
- UI: `ParticleEmitter2D` bursts, UIShadow glows, style transitions [D, S30, S31]. We use none of these yet.
- Sound: Roblox discourages legacy `Sound` in favour of AudioPlayer, Wire and effects (EQ, compressor, reverb) [D, S33]. We use none. Layering build-up, hit and sting per rarity is my advice [I].
- Lighting: `LightingStyle` Soft is the flat stylised option; set `PrioritizeLightingQuality` if lighting carries the look [D, S34].
- Celebrate the first full loop, preview what repeating it unlocks [D, S13].
- Combo meters: I found no source showing they hold players [U]. We only have a 3 s coin streak.

## 7. What I would do
Order: (1) fix/verify the trading check and pre-roll holding; (2) a scripted, server-authoritative "Showrunner" system run Saturdays 15:00 UTC (our date convention already), listed as a Roblox Event, free rewards; (3) global/server goals plus join-friend; (4) one training-stat plus contested-spawn loop; (5) event mini-game tree; (6) reveal and audio pass. No theft, no new gacha.
What would change it: our own D1/D7 and co-play numbers (Experiments now split by age and new/returning, S22); if Anime Pixel Legends still holds in February, raise interactive combat; if a live show lifts concurrency but not D7, stop weekly shows.

## 8. Not found or not confirmed
No per-mechanic retention data or developer retention talk for these games; the GamesBeat Grow a Garden interview returned 403; no verified videos for presentation; hit-stop and combo evidence not found; game mechanics rest mostly on fan guide sites; Statroblox gives no snapshot time.

## 9. Files
None written, nothing edited.

## Sources
S1 https://statroblox.com/leaderboards/playing | S2 https://bloxism.com/charts | S3 https://rowatcher.com/games/10774764208/anime-pixel-legends | S4 https://en.wikipedia.org/wiki/Adopt_Me!
S5 https://progameguides.com/roblox/complete-snipe-for-animals-beginners-guide/ (search summary, page 403), https://allthings.how/snipe-for-animals-guide-how-luck-rolls-and-range-training-work/
S6 https://allthings.how/chop-a-tree-and-grow-an-egg-how-to-play-in-roblox/ | S7 https://allthings.how/throw-an-egg-into-space-starter-guide-roblox/
S8 https://en.wikipedia.org/wiki/Steal_a_Brainrot | S9 https://outputlag.com/guides/steal-an-egg-admin-abuse-schedule/ (Dec 2026) | S10 https://en.wikipedia.org/wiki/Grow_a_Garden
S11 https://www.gameanalytics.com/reports/2026-roblox-report | S12 https://create.roblox.com/docs/en-us/discovery.md (18 Dec) | S13 https://create.roblox.com/docs/en-us/production/analytics/retention.md
S14 https://roonby.com/2026/12/13/pet-simulator-99-christmas-rng-event-2026-guide-coins-upgrades-zones-and-rewards/ | S15 https://create.roblox.com/docs/en-us/production/game-design/liveops-planning.md
S16 https://www.sportskeeda.com/roblox-news/fisch-events-guide-explained , https://rblxguide.com/games/grow-a-garden/updates/grow-a-garden-all-events-2026 (search summaries, partly 2025)
S17 https://beebom.com/admin-abuse-might-save-dying-roblox-games-but-hurts-them-in-the-long-run/ (undated) | S18 https://outputlag.com/guides/steal-a-brainrot-admin-abuse-schedule/ , https://outputlag.com/guides/ink-game-christmas-2026/ (Dec 2026)
S19 https://devforum.roblox.com/t/clarifying-requirements-for-paid-random-items/4654622 (26 May) | S20 https://create.roblox.com/docs/en-us/production/promotion/experience-events.md
S21 https://create.roblox.com/docs/production/promotion/experience-notifications.md | S22 https://devforum.roblox.com/t/weekly-recap-december-14-%E2%80%93-18-2026/5038569
S23 https://create.roblox.com/docs/production/monetization/randomized-virtual-items-policy.md | S24 https://create.roblox.com/docs/en-us/production/publishing/kids-and-select.md (18 Dec)
S25 https://devforum.roblox.com/t/introducing-iarc-age-ratings-in-australia/4985897 (10 Nov) | S26 https://devforum.roblox.com/t/pre-roll-ads-a-new-way-to-earn-on-roblox/5032249 (14 Dec)
S27 https://create.roblox.com/docs/en-us/production/promotion/rewarded-video-ads.md (18 Dec) | S28 https://create.roblox.com/docs/production/monetization/subscriptions.md
S29 https://devforum.roblox.com/t/creator-roadmap-2026-fall-update/4880208 (Sep) | S30 https://devforum.roblox.com/t/full-release-ui-particles/4996850 (9 Dec)
S31 https://devforum.roblox.com/t/be-part-of-what%E2%80%99s-next-for-2d-on-roblox/5022211 (Dec) | S32 https://allthings.how/sol-s-rng-on-roblox-how-to-play-full-guide/ (search summary, undated)
S33 https://create.roblox.com/docs/en-us/audio/objects.md | S34 https://create.roblox.com/docs/en-us/environment/lighting.md
