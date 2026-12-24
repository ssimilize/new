# Endless engines for an open-world creature game (Roblox, ages 8-15, phone first, 10-30 a server)

Research date: 2026-12-24.

## Summary

Nobody gets 200 to 2,000 hours out of hand-built content. It comes from a few finite ingredients that keep recombining (conditions, rules, individuals, maps, other players), plus goals that take real days. A tiny studio should build **six engines**: living index, seeded expeditions, breeding and variation, ranch works (skills and recipes), shared-clock server events, and home/visiting/co-op. A request board sits on top and points at them.

Confidence: **medium** on the choice of engines (many long-lived games use them), **low** on the proportions and yield figures (no one publishes these; they are my estimates), **high** on the rules section where a primary text was read.

Three things that change the design now:

1. Count **days returned, not hours**. Roblox counts at most 60 minutes a day per player toward discovery [D, S1], and the median Roblox session is 6.6 minutes [C, S2]. 200 hours at one hour a day is 200 days; 2,000 hours is a tiny tail after years.
2. The EU proposed (17 Sep 2026) that online games may not reward minors for playing **at regular times or more often** [D, S3, S4]. That reaches daily login rewards, not only streaks. Not law yet. Build nothing that depends on them.
3. The EU proposed (11 Nov 2026) **no paid random rewards and no pay-to-progress or pay-to-win for minors** [D, S5]. Do not sell eggs.

## Marks

- **[D]** documented: I read it in a primary source (official page, law text, paper, developer's own post).
- **[C]** reported by a community or third party, or known to me only from a search excerpt of the page.
- **[I]** my own inference or design judgement.
- **[U]** unverified.

Not repeated here: Roblox discovery and launch rules (Shipyard report 05 market, 2026-11-18), update cadence and "no weekly treadmill" (report 01 studio production, rules 36-37 and section 3.2), memory and engine limits (report 04).

---

## 1. Twelve engines

**Yield** = hours of play one engaged player gets per developer hour (AI-assisted). Nobody publishes this. The bands below are **[I]**, for ranking only: A over 3, B 1 to 3, C 0.3 to 1, D under 0.3.
**Burn** = how long before an engaged player (about 1 h a day) has seen what it offers **[I]**.

| # | Engine | Yield | Burn | Built for | Main failure |
|---|---|---|---|---|---|
| 1 | Rules that multiply (traits x world) | B | slow | all ages | rules that never matter |
| 2 | Conditional collection index | C | weeks to months | collectors | wiki checklist, or unfindable last 5% |
| 3 | Shared-clock world | A | months | everyone | you must be online at 04:10 |
| 4 | Targeted material hunts | B | weeks | planners | drop-rate grind |
| 5 | Skills that feed skills, idle workers | B | months | optimisers | spreadsheet, or one best chain |
| 6 | Individual variation and breeding | A | very slow | dedicated | inflation, meaningless rolls |
| 7 | Seeded expedition generator | B | months | action players | all runs feel the same |
| 8 | Opt-in difficulty and records | A | months | top 10-20% | strong players only; others feel judged |
| 9 | Seasons and rotations that remix | B | resets each season | lapsed players | treadmill, lost progress |
| 10 | Request givers and long arcs | C | weeks | new players | fetch quests |
| 11 | Home base and visiting | A | very slow | expressers | nobody sees it |
| 12 | Players as content (co-op, trade, made challenges) | A | none while players stay | social players | empty servers, scams, unsafe content |

### 1. Rules that multiply
- **Principle:** objects and creatures carry tags (fire, water, heavy, floating); the world answers the tags. A new tag or material combines with everything already there.
- **Best example:** Breath of the Wild's "chemistry engine", a rule-based state calculator beside physics [C, S6]; Tears of the Kingdom's team described building a system that makes fun happen rather than building each fun thing [C, S7].
- **Note on the triangle rule:** it is a different thing. It is terrain layout: triangle-shaped landforms of several sizes give a choice (over or around) and reveal things gradually (CEDEC 2017) [C, S8]. Use it for the open world; it is not a content engine.
- **Per developer hour:** one rule touches every creature and place. Costly first, cheap after. B.
- **Needs:** a small tag set on creatures, resources and terrain; level layouts that offer two solutions.
- **Fails:** when tags only change a damage number; or when the combinations are too many to test (Nintendo showed its own bug montage [C, S7]).

### 2. Conditional collection index
- **Principle:** each species has a where, when, weather and lure. The same map holds many searches.
- **Best example:** Animal Crossing museum (80 bugs, 80 fish, 40 sea creatures, fossils, art), about 12-18 months of real time to complete [C, S9]. Fisch: a 47-entry event bestiary in December 2026 [C, S10].
- **Per developer hour:** a new species is art-heavy (C); a new condition on an old species is nearly free (A, but shallow).
- **Needs:** engine 3 (time and weather), a visible silhouette page with hints, uses for duplicates (engines 4, 5, 6).
- **Fails:** finished index means nothing left; a last few entries gated by luck or a 3 a.m. window; hints missing, so children read a wiki instead.

### 3. Shared-clock world
- **Principle:** a clock plus a seed decides weather, migrations, shop stock and boss visits, the same in every server. No server state, no weekly build.
- **Best example:** Grow a Garden (crops grow while away; shop restock about every 5 minutes; weather changes value) [C, S11]; Animal Crossing's real clock and visitors [C, S9].
- **Per developer hour:** a table of conditions yields endless "now is different" moments. A.
- **Needs:** server time, data-driven tables, a forecast board so it can be planned.
- **Fails:** appointment pressure (see section 3); Grow a Garden's scheduled developer events were later called rushed and repetitive (report 01, rule 37).

### 4. Targeted material hunts
- **Principle:** "I want that saddle, so I need horns from that creature, which appear there." The player writes their own quest.
- **Best example:** Monster Hunter. Cautionary case: in Monster Hunter Wilds (2025) players reported running out of goals within weeks and Capcom agreed the endgame was thin, adding difficulty and a second craft layer [C, S12].
- **Per developer hour:** a recipe row costs minutes and creates a session of play. B.
- **Needs:** creatures tied to parts (befriend or trade, not kill, suits the audience [I]), a pinned-recipe tracker, a pity guarantee so it always ends.
- **Fails:** low drop rates as padding; strong gear makes the rest pointless.

### 5. Skills that feed skills, with idle workers
- **Principle:** the output of one activity is the input of the next, so every skill's level makes others matter. Creatures work while the player explores or is away.
- **Best example:** Old School RuneScape (peak about 240,000 concurrent, August 2025) [C, S13]; Melvor Idle: most skills progress offline, with a mastery track per item and pool checkpoints at 10/25/50/95% [C, S14].
- **Per developer hour:** data rows on one system; each new tier extends every chain. B.
- **Needs:** one shared inventory, sinks, offline catch-up.
- **Fails:** one optimal chain; menus instead of a world; currency inflation.

### 6. Individual variation and breeding
- **Principle:** every individual differs (colour, pattern, trait, size, mutation), and the player can steer the next one. The space is combinatorial.
- **Best example:** Path of Exile, which its director planned to explain through several overlapping axes of randomness for replay value (talk preview) [C, S15]; stacking crop mutations in Grow a Garden [C, S11].
- **Per developer hour:** one gene adds a multiplier to all species. A.
- **Needs:** visible differences (a number nobody can see is not content), a showcase (engine 11), a sink for unwanted offspring.
- **Fails:** thousands of near-identical animals, storage and save bloat; if the roll is paid, it is a loot box (section 3).

### 7. Seeded expedition generator
- **Principle:** hand-made room and terrain modules + an objective + one or two modifiers + a seed. One daily or weekly seed shared by all gives a common topic.
- **Best example:** Deep Rock Galactic mixes hand-made pieces with code to avoid sameness [C, S17]; Path of Exile maps and Diablo's repeatable dungeons use the same shape [I].
- **Per developer hour:** system is expensive (hundreds of hours [I]), then each module or objective multiplies. B.
- **Needs:** engine 1 (modifiers that change how you play), engine 4 (a reason to pick this run), difficulty scaling for 1 to 4 players.
- **Fails:** No Man's Sky at launch (2016): huge generated space, criticised as repetitive [C, S18]. Variety of numbers is not variety of decisions.

### 8. Opt-in difficulty and records
- **Principle:** the same content, harder by the player's choice, or faster against a ghost.
- **Best example:** Hades' Pact of Punishment; its team said they wanted it engrossing, not addictive [C, S19]. Trackmania's daily track and Cup of the Day [C, S20].
- **Per developer hour:** a modifier list is days of work and re-opens all of engine 7. A.
- **Needs:** fair scoring; small leaderboards (friends, server, a small league). Duolingo's weekly leagues raised learning time 17% and tripled its most engaged learners (adults, not a game, includes demotion) [D, S21].
- **Fails:** global leaderboards mean almost everyone is nowhere; demotion is loss pressure, leave it out for children [I].

### 9. Seasons and rotations that remix
- **Principle:** on a fixed date, old content gets a new rule, a fresh goal track and, optionally, a clean ladder.
- **Best example:** Path of Exile: fixed 13-week leagues from December 2015, 19 shipped by October 2020, chosen after trying many cadences [D, S16]; it leaned on procedural generation and reuse [C, S15]. Grinding Gear later lengthened to about four months (report 01).
- **Per developer hour:** high if it recombines, low if it is new art. B.
- **Needs:** engines 1 and 7 to remix; a permanent home for season rewards.
- **Fails:** crunch; players leave between seasons; children lose things they earned. Never reset creatures [I].

### 10. Request givers and long arcs
- **Principle:** characters ask for things from templates filled from the player's own state ("you have never found a night moth"). A few hand-written arcs run for weeks.
- **Best example:** Bee Swarm Simulator's bear quest givers and fields [U, from my own knowledge; no good source found]; Genshin in 2023 let exploration and events count toward daily tasks instead of fixed chores [C, S22].
- **Per developer hour:** generator gives volume (B), written arcs give meaning (D). C overall.
- **Needs:** read access to index, skills and recipes.
- **Fails:** feels like homework. This is a **pointer** to other engines, not an engine of hours.

### 11. Home base and visiting
- **Principle:** the collection becomes a place; progress is visible; others react.
- **Best example:** Animal Crossing islands; Minecraft worlds (Mojang now ships several small themed drops a year [D, S23]).
- **Per developer hour:** each decor piece is used in endless arrangements. A.
- **Needs:** saving layouts cheaply, a reason to visit (help, gift, photo), creatures that behave in the space.
- **Fails:** decoration without an audience; part count on phones (report 04).

### 12. Players as content
- **Principle:** co-op, trade and player-made challenges. Other people are the unrepeatable part.
- **Best example:** Super Mario Maker 2 passed 26 million courses [C, S24]; Trackmania's daily track is a player map [C, S20].
- **Per developer hour:** unbounded in theory. A.
- **Needs:** moderation, simple building from fixed pieces, curation that surfaces good work.
- **Fails:** most creations are barely played (the first Mario Maker still had 41,113 never-cleared courses in February 2023 [C, S25]). Roblox leaves free-form drawing games and social hangouts out of Kids and Select accounts unless a parent approves [D, S26], so keep creation to placing approved pieces [I].

### What this means about hours
Hand-made content runs far below one player-hour per developer hour [I]: a species that takes several hours to make is found in minutes. The 200+ hours come from **repeating a loop that stays interesting** (engines 3, 6, 8, 11, 12) and from **goals that take real days** (engines 2, 5, 9).

---

## 2. Activity variety and "never nothing to do"

### Evidence on switching
- **Not about games, adults:** across eight studies, variety raised happiness over long spans (a day) and **lowered it over short ones** (an hour), because time felt less productive [D, abstract, S27]. So do not force players to switch kinds within a session; vary across days.
- **Action pacing (design practice, not an experiment):** Left 4 Dead's director builds intensity, holds the peak 3-5 s, lets it fade, then gives 30-45 s of calm [D, S28].
- **Open-world density:** the Witcher 3 team aimed for something to notice about every 40 s [C, S29]. A team target, not a measured optimum.
- **Session length:** Roblox median 6.62 minutes, 95th percentile 37 [C, S2]. In the same report, games averaging 19+ minutes show about 11% median D1 and 1.6-1.8% D7, against 4% and 0.4% for 0-3 minute games (correlation) [C, S2].
- **I found no measured rule for how often the kind of activity should change in a game session.** Any "change every N minutes" number is a guess.

My default [I]: a child may stay on one activity 10-20 minutes; offer a different one only at a natural end (catch done, expedition over); alternate energy (chase, then tend).

### The five-slot model [I]
At every moment the game holds five offers of different length. The phone screen shows **at most three**: the nearest, the tracked goal, one event banner. The rest live in a journal one tap away.

| Slot | Length | Energy | Example | Source engine |
|---|---|---|---|---|
| Right here | 30-90 s | low-medium | a rustling bush, a trait puzzle you can see | 1, 2 |
| Errand | 3-6 min | medium | a request for two berries and a sketch of a frog | 4, 10 |
| Venture | 10-20 min | high | today's expedition, solo or with a friend | 7, 8 |
| Waiting for you | 1 tap, then later | calm | egg, crop, worker haul; it never spoils | 5, 6 |
| Long road | days to weeks | any | next index page, next evolution, a ranch wing | 2, 9, 11 |

Plus, when the clock says so, a **server moment** (3-8 min, shared, forecast ahead) from engine 3.

Rules:
1. At least one offer needs no timer, no other player and no resource. Never a dead stop.
2. At least one is calm and one is active.
3. When one ends, the next of that kind appears close to where the player now stands.
4. Show long goals already started. A car-wash card with two free stamps was completed by 34% against 19% for a blank card with the same work left [C, S30].
5. The first 6 minutes must contain one catch, one visible growth and one reason to come back (median session above) [I].
6. Waiting never blocks playing. Timers are extra, not a gate.

---

## 3. Return triggers

### Use
| Window | Trigger | Why / evidence | Mark |
|---|---|---|---|
| Next day | Something grew or finished while away, and it keeps | Core of Grow a Garden and Melvor | [C, S11, S14] |
| Next day | Rest bonus: absence adds extra for a while | WoW turned a long-play penalty, disliked in beta, into a rest bonus | [C, S31] |
| Next day | A friend visited, gifted or helped | Receiving a gift: 96% returned against 88% (matched, not randomised) | [D, S32] |
| Next week | A forecast of rotating world events; missed ones come round again | Plannable, nothing lost | [I] |
| Next week | New shared expedition seed and world boss | Common topic among friends | [I] |
| Next week | Unfinished, clearly visible goal | Endowed progress | [C, S30] |
| Next month | A real update or season with a catch-up path | Stardew 1.6 lifted the Steam peak from about 94,000 to 146,000 | [C, S33] |
| Next month | "Welcome back": what changed, a rest bonus, one easy goal | People take up goals after time landmarks (adults) | [D, abstract, S34] |

### Avoid
- Login streaks that reset; any loss for not coming: wilting crops, hungry or sad creatures, decaying rank.
- Rewards for coming daily or at set times, **including** a "gentle" daily bonus if it is the reason to open the game. The EU drafts name regular or more frequent engagement itself, "including through" penalties [D, S4, S5]. A rest bonus that only tops up is safer but still a legal grey area [I]; keep it switchable.
- Once-only, never-returning limited creatures and countdown offers.
- Messages not caused by the player's own activity, and anything at night or school time.
- Paid random anything; pay-to-progress or pay-to-win; a second paid currency; rewards for watching a feed.

Notifications: Roblox sends them only to opted-in users **13 and over**, at most one per game per day [D, S35]. Most 8-12 year olds cannot be reminded, so the reason to return has to be in the child's head, not in a ping.

### Rules (status on 2026-12-24; not legal advice)

| Rule | Status | What it says for this game |
|---|---|---|
| EU DSA guidelines on minors, 14 Jul 2025 | Published guidance, not binding | Streaks, autoplay, push notifications off by default [C, S36] |
| **EU KIDS Act proposal, COM(2026) 681, 17 Sep 2026** | Proposal | Art. 15 applies to online games the ban on designs encouraging compulsive use, on non-activity notifications, and on incentives to engage at regular times or more often. Its loot-box wording sits in the social and video service part; for games, paid random rewards are handled by the DFA draft [D via unofficial full-text mirror, S3, S4] |
| **EU Digital Fairness Act proposal, COM(2026) 1100, 11 Nov 2026** | Proposal | Where a product is for or knowingly used by minors: paid virtual currency off unless a parent enables it (Art. 14), no paid variable rewards (Art. 15), no pay-to-progress or pay-to-win (Art. 16) [D, S5] |
| UK Children's Code, standard 13 (nudge techniques) | In force | Page not opened (blocked); treat as [U, S37] |
| UK under-16 measures, December 2026 | Regulations laid | Gaming reportedly outside the social-media age limit; stranger chat and livestream limits for under-16s by May 2027 [C, S38]. No confirmed streak rule found |
| US | No federal game-design law found | State suits and settlements; Nevada's limits night-time notifications to minors [C, S39] |
| Roblox paid random items | In force | Anything random bought directly or indirectly with Robux (egg hatching, luck boosts, pity, shop rerolls): show odds, block restricted users, restrict trading of outcomes [D, S40] |
| Roblox Kids (5-8) and Select (9-15), April 2026 | In force from June 2026 | Content labels and publisher requirements decide who can play [D, S26] |
| Roblox reward-feed rule, 25 Aug 2026 | In force | Bars autoplaying media feeds with watch rewards from Kids and Select. Says nothing about daily rewards or streaks [D, S41] |

---

## 4. Social glue, measured

| Mechanic | Measured effect | Strength | Source |
|---|---|---|---|
| Receiving a gift from another player (Sky) | return 96% vs 88%; sessions 6.7 vs 4.4; more giving afterwards | 405,000 players, propensity matched; return effect small (d = 0.11) | [D, S32] |
| Joining the team of a highly social "influencer" (The Division) | daily play +24% (1.78 to 2.21 h), group play share +18 points, over 2 weeks | 16,742 players, before/after; playtime effect small to medium; random or power-user teammates: no playtime change | [D, S42] |
| Guild membership (WoW, 2008 data) | non-members churned 1.33x as much | preprint, correlation only | [D, S43] |
| Friend count (online RPG) | the retention predictor that lasted past the main story | 51,104 players, correlation | [C, S44] |
| Shared friend streak (Duolingo) | +22% daily lesson completion | company figure, correlation, adults, streak-based | [C, S45] |
| Roblox | "intentional co-play days" is an important discovery signal | official; no effect size | [D, S1] |

What to take from it [I]:
- **Helping and gifting strangers** is the best-evidenced cheap mechanic. Make help free to give (an extra, not a loss): revive a creature, share a lure, water a neighbour's plot.
- **Seeding groups matters more than guild menus.** Reward the player who starts a group (party host bonus for both sides).
- **Co-op goals:** server-wide and additive ("together we found 50 glowbugs"); nobody is punished for not contributing.
- **Trading:** I found **no published effect on retention**. It adds scams, duplication and policy checks. Ship it late, narrow (swap creatures or decor, confirm twice, no paid items), or as gifting first.
- **Visiting and housing:** no effect size found.

---

## 5. Recommended: six engines

| Engine | Contains | Why it is in | Build first |
|---|---|---|---|
| E1 Living index | 2, with clock conditions from 3, tags from 1 | the reason a creature game exists | yes |
| E2 Expeditions | 7 + 8 (heat dial, ghosts), tags from 1 | the active loop; best defence against boredom | yes |
| E3 Ranch works | 5 + 4 (creatures as workers, recipes needing parts) | offline return; gives duplicates a use | yes |
| E4 Breeding and variation | 6 | the long tail past 40 hours | by hour 10 content |
| E5 Server moments | 3 (weather, migrations, shared bosses) | 10-30 players become an event; no weekly build | early, small |
| E6 Ranch, visiting, co-op | 11 + the safe part of 12 | social return; shows off E1 and E4 | visiting early, trade late |

Layers, not engines: the **request board** (10) is the guide that fills the five slots; **rules that multiply** (1) sit under E1 and E2 as 6-10 creature tags; **seasons** (9) start only after the base loop holds, as a remix every 3-4 months (report 01).

Left out for now: free-form player-made levels, ranked PvP ladders, open trading economy.

### Share of play time over the first 100 hours [I]

| Hours | E1 Index | E2 Expeditions | E3 Ranch works | E4 Breeding | E5 Moments | E6 Home/social |
|---|---|---|---|---|---|---|
| 0-2 | 55 | 15 | 15 | 0 | 5 | 10 |
| 2-10 | 40 | 20 | 20 | 5 | 10 | 5 |
| 10-40 | 25 | 25 | 15 | 15 | 10 | 10 |
| 40-100 | 15 | 25 | 10 | 20 | 15 | 15 |
| **Whole 100 h** | **21** | **24** | **12** | **17** | **13** | **13** |

These are targets for where time goes, not for development budget. Budget [I]: E2 and E1 are the expensive ones; E5 is cheapest per hour of play.

Arithmetic check for E1 [I]: 21 hours at about 8 minutes of searching per new species is about 160 species or visible variants. If art cannot reach that, E4 and variants must carry the difference.

Check against the data: log minutes per engine per session from the first test. If any one engine is over 50% after hour 10, or an engine is under 5%, rebalance.

### What would change my mind
- Testers aged 8-15 do not choose expeditions unprompted: move weight to E3 and E6.
- Breeding screens confuse under-11s: E4 becomes simple "mix two, see the colour".
- Roblox data shows D1 weak: nothing here matters yet; fix the first 6 minutes.
- The EU drafts are dropped or narrowed: opt-in daily extras become possible. I would still not build the game around them.
- Empty servers are common: E5 and E6 must work with one player and creature helpers.

---

## 6. Not found or not confirmed
- Any measured yield (play hours per developer hour) or burn rate per engine. All bands here are estimates.
- A study of how often activity **kind** should change within a game session.
- Any child-specific causal study of daily rewards. Only a small student thesis on streaks and leaderboards for ages 10-12 [C, S46].
- Effect sizes for trading, visiting, housing, guild goals.
- Path of Exile's retention graphs (the GDC talk video was not watched; no transcript could be opened).
- Good sources for Bee Swarm Simulator's quest design, Blox Fruits sea events, Deep Rock's Deep Dive seeding, Warframe mastery, Diablo season design. Claims about them are light or left out.
- The adoption or application dates of either EU proposal; the exact official KIDS Act text on EUR-Lex (I read a mirror that says it is faithful).
- A reported December 2026 Texas-Roblox settlement: seen in one search result, not found in another. Not used.

## Sources
Dates are the source's own; "n.d." = no date seen. Accessed 2026-12-24.

- S1 Roblox Creator Docs, Discovery, updated 2026-12-18: https://create.roblox.com/docs/discovery.md
- S2 GameAnalytics, 2025 Roblox benchmark report (data Jan 2023-Jul 2025): https://www.gameanalytics.com/reports/2025-roblox-report
- S3 European Commission, "The KIDS Act explained", updated 2026-12-03: https://digital-strategy.ec.europa.eu/en/faqs/kids-act-explained
- S4 EU KIDS Act proposal COM(2026) 681, unofficial full-text mirror, 2026-09-17: https://kidsact.eu/proposal/
- S5 Proposal for a Digital Fairness Act, COM(2026) 1100 final, 2026-11 (copy of the Commission PDF): https://static1.squarespace.com/static/671c5cac4acff55ddcd96448/t/6af455fd96ee5b6b008aeef6/1794397693696/Proposal+for+a+Digital+Fairness+Act.pdf . Commentary: https://www.gamedeveloper.com/business/european-union-proposes-digital-fairness-act-which-could-have-major-effects-on-game-development (2026-11-13), https://www.pinsentmasons.com/en-gb/out-law/analysis/digital-fairness-act-proposal-puts-video-game-monetisation-models-in-focus
- S6 GamesBeat on the BotW chemistry engine, 2017: https://gamesbeat.com/the-legend-of-zelda-breath-of-the-wild-makes-chemistry-just-as-important-as-physics/
- S7 Shacknews, Tears of the Kingdom GDC 2024 recap, 2024-03: https://shacknews.com/article/139210/zelda-totk-gdc-2024-panel-recap
- S8 Translation of Nintendo's CEDEC 2017 talks: https://gist.github.com/idbrii/e39fe96279aa1670319bfa521d907399 ; https://kotaku.com/breath-of-the-wilds-biggest-design-secret-lots-of-tria-1819113140 (2017-10)
- S9 Animal Crossing museum guides, n.d.: https://www.switchbladegaming.com/cozy-games/acnh-museum-guide/ ; https://nookipedia.com/wiki/Museum
- S10 Fisch Fischmas 3 guide, 2026-12: https://www.ofzenandcomputing.com/all-fish-fischmas-3-fisch-beastiary-guide-how-to-catch/
- S11 Grow a Garden fan guides, 2026: https://gag.gg/guides/beginners-guide ; https://rblxguide.com/games/grow-a-garden/mechanics
- S12 GamesRadar and PC Gamer on Monster Hunter Wilds endgame, 2025: https://gamesradar.com/games/monster-hunter/capcom-agrees-monster-hunter-wilds-has-an-endgame-problem-so-its-adding-a-new-level-of-quest-difficulty-and-a-talisman-crafting-to-broaden-the-range-of-builds ; https://www.pcgamer.com/games/action/capcoms-monster-hunter-wilds-updates-have-backed-it-into-a-corner/
- S13 PCGamesN, OSRS player record, 2025-08: https://www.pcgamesn.com/old-school-runescape/player-record-august-2025
- S14 Melvor Idle wiki (v0.17, 2020) and Steam page: https://wiki.melvoridle.com/w/V0.17 ; https://store.steampowered.com/app/1267910/Melvor_Idle
- S15 Chris Wilson's GDC 2019 talk, video page and preview: https://www.gamedeveloper.com/design/video-designing-i-path-of-exile-i-to-be-played-forever ; https://80.lv/articles/gdc-designing-path-of-exile
- S16 Grinding Gear Games (Chris Wilson), 2020-10-20: https://www.pathofexile.com/forum/view-thread/2977334
- S17 GamingBolt interview with Ghost Ship, n.d.: https://gamingbolt.com/deep-rock-galactic-interview-heigh-ho-off-to-plunder-we-go
- S18 No Man's Sky reception: https://www.wikipedia.org/wiki/No_Man%27s_Sky ; https://www.vice.com/en/article/no-mans-sky-review/ (2016)
- S19 Tom's Guide interview with Supergiant, 2020: https://www.tomsguide.com/features/hades-exclusive-interview-supergiant
- S20 Trackmania (2020): https://en.wikipedia.org/wiki/Trackmania_(2020_video_game)
- S21 Jorge Mazal (ex-Duolingo CPO), Lenny's Newsletter, 2023: https://www.lennysnewsletter.com/p/how-duolingo-reignited-user-growth
- S22 RPG Site on Genshin 4.1 commissions, 2023: https://rpgsite.net/news/14808-genshin-impact-version-41-will-make-it-simpler-for-players-to-do-their-dailies
- S23 Minecraft.net, update history (game drops): https://www.minecraft.net/en-us/updates
- S24 Screen Rant, Mario Maker 2 26 million courses: https://screenrant.com/super-mario-maker-2-upload-26-million-levels/
- S25 Team 0%: https://en.wikipedia.org/wiki/Team_0%25
- S26 Roblox newsroom, Kids and Select accounts, 2026-04-13: https://about.roblox.com/newsroom/2026/04/introducing-roblox-kids-and-select-accounts
- S27 Etkin and Mogilner, J. Consumer Research 43(2), 2016: https://econpapers.repec.org/RePEc:oup:jconrs:v:43:y:2016:i:2:p:210-229.
- S28 Michael Booth (Valve), The AI Systems of Left 4 Dead, 2009: https://cdn.fastly.steamstatic.com/apps/valve/2009/ai_systems_of_l4d_mike_booth.pdf
- S29 Witcher 3 "40 second rule", 2017-2019: https://www.tweaktown.com/news/59420/witcher-3s-40-second-rule-kept-players-engaged/index.html
- S30 Nunes and Dreze, J. Consumer Research 32, 2006: https://econpapers.repec.org/RePEc:oup:jconrs:v:32:y:2006:i:4:p:504-512
- S31 Warcraft wiki, rest: https://warcraft.wiki.gg/wiki/Rested_bonus
- S32 "The Gift That Keeps on Giving" (Sky: Children of the Light), arXiv 2207.10615v2: https://arxiv.org/html/2207.10615v2
- S33 GameSpot, Stardew 1.6 concurrent record, 2024-03: https://www.gamespot.com/articles/stardew-valley-hits-new-peak-concurrents-record-on-steam-thanks-to-update-1-6/1100-6521971/
- S34 Dai, Milkman, Riis, Management Science 60(10), 2014: https://econpapers.repec.org/RePEc:inm:ormnsc:v:60:y:2014:i:10:p:2563-2582
- S35 Roblox Creator Docs, Experience notifications: https://create.roblox.com/docs/production/promotion/experience-notifications
- S36 Commission DSA guidelines on minors, 2025-07-14: https://digital-strategy.ec.europa.eu/en/library/commission-publishes-guidelines-protection-minors
- S37 ICO Age Appropriate Design Code, standard 13: https://ico.org.uk/for-organisations/uk-gdpr-guidance-and-resources/childrens-information/childrens-code-guidance-and-resources/age-appropriate-design-a-code-of-practice-for-online-services/13-nudge-techniques/
- S38 ITV, 2026-12-07 (excerpt only): https://www.itv.com/news/2026-12-07/about-200-online-platforms-expected-to-be-banned-for-under-16s ; https://theintelligent.co.uk/videogames/2026/uk-social-media-age-limit-spares-gaming-platforms
- S39 CBS News, Nevada-Roblox settlement, 2026: https://www.cbsnews.com/sanfrancisco/news/roblox-nevada-settlement-enhancing-youth-protections/
- S40 Roblox Creator Docs, paid random items (n.d., 2026): https://create.roblox.com/docs/production/monetization/virtual-items
- S41 Roblox DevForum, reward-driven media feeds, 2026-08-25: https://devforum.roblox.com/t/roblox-kids-and-select-new-restrictions-on-reward-driven-media-feeds/4829188
- S42 Canossa, Azadvar, Harteveld, Drachen, Deterding, CHI 2019: https://eprints.whiterose.ac.uk/140484/1/influencers_multiplayer_online.pdf
- S43 WoW churn preprint, arXiv 2006.15735: https://arxiv.org/pdf/2006.15735
- S44 Park et al., "Achievement and Friends", arXiv 1702.08005: https://arxiv.org/pdf/1702.08005
- S45 Duolingo blog, Friend Streak: https://blog.duolingo.com/friend-streak/
- S46 Linkoping University student thesis on streaks and leaderboards, ages 10-12: https://liu.diva-portal.org/smash/get/diva2:1166356/FULLTEXT01.pdf
