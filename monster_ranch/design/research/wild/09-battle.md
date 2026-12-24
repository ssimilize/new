# Which monster battle for a phone, for ages 8-15, in a shared open world?

Researched 24 December 2026. Marks: **[D]** documented (official, filing, paper), **[C]** reported by press or community,
**[I]** my inference or design proposal, **[U]** unverified. Source numbers [n] are listed at the bottom.

## Summary

- **Recommend "Beat Battles"** (candidate A): pets fight in the world, no arena screen; both sides act on a fixed beat of
  about 2 s; the server decides once per beat; the thumb has one signature button, a tag, and an optional timed tap.
  It looks real-time and behaves like a turn game under lag.
- **Confidence: moderate (about 60 %).** No study I found compares how much children enjoy the different battle types.
  The case rests on phone, lag, age and complaint evidence. A grey-box test (A, "prototype") has to prove the fun.
- **One rule must be reopened first.** `design/COMPASS.md` pillar `weight` says weight is the only power number and cuts
  "attack and level numbers". A battle needs hit points and damage. Raw weight as power would be a 500x spread (20 to
  10,000 kg), so PvP and matched fights would be decided before they start. Proposal [I]: weight sets the body and a
  *compressed* strength step (by form, 4 steps) in wild fights, and is ignored in PvP.
- No battle system by itself gives hundreds of hours. Line-up building, rotating boss rules, seasons and new content do
  (cadence: `yard docs` report 01, not repeated here).

## 1. Comparison

Lengths and decisions a minute are **my estimates [U]** unless a source number is given. "Reading": how much text a
player must read to play well.

| System (examples) | Normal fight (s) | Decisions/min | Reading | 3+ players joining | Lag (50-250 ms) | Shows big animated pets |
|---|---|---|---|---|---|---|
| Classic turns (Pokemon, Temtem, Loomian, Doodle World) | 30-90 wild, 5-20 min PvP | 4-8 | high (move names, types) | poor: everyone waits | immune | weak: idle between turns |
| Command triangle (Monster Hunter Stories 1-3) | 60-300 | 5-8 | low-medium | medium | immune | strong in "kinship" moves, else pauses |
| Timeline + break (Octopath, Star Rail, Persona, FFX) | 60-240 | 6-10 | high (turn bar, weaknesses) | medium | immune | strong on ultimates |
| Turns + timed hits/parries (Expedition 33, Mario & Luigi, Paper Mario) | 45-180 | 5-8 plus taps | medium | medium | only if the window is judged remotely | strong: every hit is watched |
| Active time (classic FF, Child of Light) | 30-120 | 10-15 | medium | medium | mild | medium |
| Real-time commanded partner (Legends Z-A, Palworld, Ni no Kuni 2, Digimon World) | 15-60 | 15-30 | medium | free: just walk in | sensitive (dodging) | strongest, but cluttered |
| Tag action (Pokken, Marvel Rivals team-ups) | 60-180 | 30+ | low | medium | very sensitive | strong |
| Cards/cooldowns (Clash Royale; Summoners War and Dislyte with autoplay) | 180 + 120 overtime (Clash Royale [C][20]) | 15-30 (Royale) | medium-high | poor | mild to sensitive | weak (Royale), medium (gacha RPGs) |
| Autobattlers (TFT, Backpack Battles) | 20-60 a round, 10-40 min a match | 0 in fight | high while building | async: unlimited | immune | medium: watching |
| Rhythm/reaction (Undertale, Ooblets dance) | 30-120 | 20-60 | low | medium | immune if graded locally | medium |
| Positional (Beastieball); Cassette Beasts is turn-based fusion, not positional [U] | 120-600 | 4-8 | high | poor | immune | medium |
| Many-player raid (Pokemon GO, MapleStory, Roblox bosses) | GO lobby 120 [C][21], fight up to about 300 [U] | taps; 2-6 real | low | built for it (20 in GO [C][21]) | tolerant if boss is slow | very strong |

| System | Beginners get wrong | Experts do | Complaints after ~50 h |
|---|---|---|---|
| Classic turns | mash the strongest move, ignore types | switch prediction, status, team order | grind [C][22]; Temtem: repetitive pacing, 2v2 running chores [C][23] |
| Command triangle | guess the clash | read each monster's pattern | patterns solved, little joy repeating [U][24]; MHS3 triangle matters less than shown [C][25] |
| Timeline + break | ignore the break bar | plan breaks and turn order | auto does the farming; new content narrows usable teams [C][26] |
| Timed hits/parries | miss every window | parry everything, take no damage | timing feels inconsistent between devices and enemies [C][27] |
| Active time | wait with a full bar | hold turns for combos | menu juggling [U] |
| Real-time partner | stand in the hit, spam | range, cancel, swap timing | clutter [C][4]; bulk wins, status and stall pets useless [C][5]; ranked has one format [C][6] |
| Tag action | never tag | tag cancels, baiting | balance, execution barrier [U] |
| Cards/cooldowns | dump energy | count the other side's energy | losing to higher levels [U] |
| Autobattlers | buy everything | economy, counters | luck decides; long matches [U] |
| Rhythm/reaction | overwhelmed | no-hit runs | same patterns, tiring hands [U] |
| Positional | ignore position | area control | long fights [U] |
| Raids | leave early, bring bad pets | type teams, timed dodge | lag, waiting for groups, one weak partner (SV Tera raids) [C][28] |

Correction to the brief: Dislyte is turn-order (speed) combat with auto mode, not tag action [C][29].

## 2. What children and phone players prefer, and what Z-A shows

### Evidence
- Roblox age-checked daily users, week to 30 Sep 2026: **34 % under 13, 37 % 13-17, 29 % adults** [D][1].
  **80 % of daily users were on mobile** in 2024 [C][2] (annual report quoted by the press).
- Kids (5-8) and Select (9-15) accounts have **chat off by default or restricted** [D][3]. Joining a fight must need
  no words.
- Median mobile session, all games: **about 3.1-3.5 minutes** [D][7]. No kids-only figure found. A wild fight must be
  well under a minute; a raid under three [I].
- Working memory: young school children hold about **2 to 2.5 items**, adults 3 to 4 (Cowan 2016) [D][8].
- Children learn creatures easily: primary pupils identified Pokemon far better than common wildlife (Balmford 2002,
  quoted in a 2022 paper) [D][9]. Many monsters are fine; many *abstract rules* are not [I].
- Pokemon itself prints "super effective" on the move button since Gen VII, seen as help for new players [C][10].
- Timed inputs: Star Rail's lead designer said its break QTEs "made sense on paper" but "slowed down the flow of combat";
  they became automatic follow-ups [C][11] (quoting an IGN interview I could not open). So a timed tap must never
  pause the fight or be required [I].
- Lag: Pokemon GO **rebuilt its battle system in June 2026** because input timing, network and device differences changed
  how actions resolved; damage now resolves at the end of each turn [D][12]. This is the strongest single piece of
  evidence for a beat.
- Autoplay: in a Korean survey of mobile players it was used mainly to save time; approval rose with age [C][13] (old,
  about 2020, not children).
- Roblox snapshot, 24 Dec 2026 14:07 UTC, one moment only [D][14]:

| Game | Battle | Playing now | Visits |
|---|---|---|---|
| Anime Pixel Legends | auto | 1.16 M (bot suspicion reported [C][15]) | 363 M |
| Animon | turn-based [C][16] | 6.4 k | 3.8 M |
| Catch a Monster | send pets to fight, auto unlock [C][17] | 2.0 k | 481 M |
| Evomon | turn-based, team of 5, 4 moves [C][18] | 1.8 k | 166 M |
| Loomian Legacy | turn-based | 1.3 k | 916 M |
| Doodle World | turn-based | 0.7 k | 139 M |
| Blox Monsters | auto [C][17] | 71 | 21 M |

  Reading [I]: turn-based creature games have drawn very large audiences on Roblox; today's live numbers are modest and
  age, updates and marketing explain much of that. It does **not** show that children reject turns, and auto games are
  not proof of lasting fun.

### Legends Z-A (real time with cooldowns, October 2025)
- What it is: moves on cooldown, not PP; each move has range and reach; pets can dodge; swap any time [C][19].
- **Worked:** reviews called the battles the game's stand-out [C][4][30]. Sales 12.3 M by 31 Dec 2025 [C][31],
  13.31 M by 30 Sep 2026 (one source) [C][32]. Smaller launch week than Legends Arceus [C][33].
- **Did not:** effects and notices clutter the screen [C][4]; a parent-review site says run-and-dodge can frustrate
  younger fans [C][34]; fragile, status and stall pets lost their point [C][5]; early ranked was too hard, later "too
  easy" and same-y [C][6].
- The series did not give up turns: Champions (mobile June 2026) keeps them for competition [C][35]; small forum polls
  lean against real time for mainline games (58 % of about 224 votes against) [C][36], not representative and not kids.
- Why it worked where it did [I]: the trainer walks freely, so the fight is in the world; four buttons; type rules
  unchanged. Why it grated: aiming, dodging and watching two bodies at once, which is worse on a phone with one thumb.

## 3. Smallest rule set that still has depth [I]

| Part | Choice | Why |
|---|---|---|
| Team | 3 pets, **1 out at a time** | 30 players = at most 30 fighting giants; the compass already budgets about 20 pets in view |
| Moves | basic attack is automatic; **1 signature per pet** (its own animation); shared: tag, brace | one button to learn; 36 families give 36 verbs. Age makes the signature bigger and adds one rider |
| Resource | one pip meter, no per-move cooldowns | one bar to watch, within 2 items of memory |
| Elements | **3 in a circle**, plus none. Colour and body shape; arrow on the portrait shows who wins | one rock-paper-scissors rule is one chunk; add a 4th only if tests show mastery |
| Status | **2 visible on the body:** Dizzy (broken, stars over head), Guarded (bubble). Team buff "Cheer" at most | no icon rows |
| Depth outside | pick 3 of 36 (7,140 line-ups before order); tag-in duos built on about 6 move tags (launch, soak, pull...) instead of 630 hand-made pairs; one charm slot that **changes** a signature, not +numbers | Z-A and Star Rail players complain when bulk or a few teams win [5][26]; rules that change behaviour should age better |
| Never | levels as the win condition, hidden odds, losing anything | pillar `kind` |

Evidence for "how many elements a child remembers": **none found for games** [U]. Pokemon has 18, Temtem 12, Palworld 9 [U, from memory];
children get by with on-screen hints. 3 is a design choice from the memory figure [8], not a measured optimum.

## 4. Three candidate designs

### A. Beat Battles (recommended)
1. **Beat:** 2.0 s. Each beat both pets act; the server resolves at the end of the beat. The enemy's big move shows as a
   ground shape 1 beat ahead (2 s warning).
2. **Auto:** basic hit every beat (6 of 100 HP).
3. **Signature:** 1 button, costs 4 pips, hits for 25. +1 pip a beat, +1 more on a Great tap, maximum 6.
4. **Timed tap (optional):** tap anywhere as a hit lands. Own hit +25 %, incoming hit -40 %. Hold = same as no tap.
5. **Tag:** swipe or portrait, takes effect next beat, 3-beat cooldown. Tagging in the winning element exactly on the
   enemy's big move: no damage, +2 pips ("Catch!"). This is the expert skill.
6. **Elements:** 3; winner +50 %, loser -25 %. **Dizzy:** 5 stars (winning element or Great fills 1); full = enemy loses
   2 beats, takes +50 %.
7. **Team:** 3, one out. **Times:** wild 8-12 beats (16-24 s), 3-on-3 30-45 beats (60-90 s). About 10 real choices a minute.
8. **Join:** walk up, you enter on the next beat. Boss HP +60 % per extra player, shared Dizzy ring, everyone who used
   one signature gets full reward.
9. **Catch:** after the win, while it sits dizzy: throw a treat, odds shown (100 / 75 / 40 %). A miss leaves a paw print
   toward a sure catch.
10. **Boss:** 3 phases, 90-150 s; every 8th beat "Chorus": all players tap together for a shared burst.
11. **PvP:** 3-on-3, equal strength, timed-tap bonus capped as above, ranked and friendly; no chat needed.
12. **Idle/auto:** auto picks signature and safe tags, never taps: aim for about 70 % of a skilled player's strength.
13. **Strong:** lag-safe; one thumb; reuses the game's existing tap grading (`Laws.grade`, taps sent and checked by the
    server, CORE_LOOP section 1); every hit is a moment to watch.
14. **Weak:** can look metronomic; taps may tire by hour 50; needs choreography; less free movement than "real" action.
15. **Prototype:** headless resolver (10,000 fights: skilled vs auto) plus two grey cubes on a phone, 8 players aged
    8-12, 10 fights each. Keep if 6 of 8 start another wild fight unprompted, 6 of 8 use a tag on purpose by fight 5,
    and skilled beats auto in 65 % or more. Kill if auto wins as often as a person, or tapping stops by fight 10.

### B. Paw, Guard, Trick (simultaneous turns)
1. **Pick:** 3 buttons, Pounce beats Trick beats Guard beats Pounce. Both sides choose at once.
2. **Timer:** 5 s; no pick = the pet's favourite. Turn animation 2.5 s.
3. **Tell:** the enemy's posture shows its favourite; bosses change favourite by phase.
4. **Damage:** clash won 30, tied 15, lost 10; HP 90.
5. **Signature:** 3 pips (+1 a turn, +1 a clash won), beats all three once.
6. **Elements:** none extra; family = temperament with its own signature rule.
7. **Team:** 3, tag instead of acting. **Times:** wild 3-4 turns (about 25-30 s), PvP 10-14 turns (75-105 s).
8. **Join:** next turn; up to 6 per boss; two players with the same winning pick do a joint attack.
9. **Catch:** after the win, odds shown, paw-print pity as in A.
10. **Boss:** 3-4 min, telegraphs "Next: Pounce" for one turn so the group can plan.
11. **PvP:** same rules, no timing, fully lag-proof; works as async "ghost" battles.
12. **Idle/auto:** picks by the tell, wrong on purpose 1 time in 4.
13. **Strong:** no reading; a 6-year-old knows the rule; cheapest to build and to test headless; cannot lag.
14. **Weak:** becomes guessing or solved (the Stories complaints [24][25]); the world stands still while choosing;
    an idle partner slows a raid; least spectacular.
15. **Prototype:** paper or 2D phone mock, same 8 testers. Keep if the median tester plays 10+ fights and can say why
    they won. Kill if picks look random at fight 20 (no better than chance against a tell).

### C. Wild Brawl (real-time partner, Z-A / Palworld style)
1. **Move:** tap an enemy to lock; the pet moves and keeps range by itself.
2. **Auto:** basic hit every 1.5 s.
3. **Signature:** 1 button, 8 s cooldown, aimed at the lock.
4. **Dodge:** swipe, 3 s cooldown. **Telegraph:** 1.2 s at least (lag 0.25 + reaction + margin).
5. **Tag:** 10 s cooldown, entry attack.
6. **Elements:** 3. **Status:** Dizzy by stagger meter.
7. **Team:** 3, one out. **Times:** wild 15-20 s. About 20 choices a minute.
8. **Join:** instant, no instance; boss HP scales by players near.
9. **Catch:** treat thrown during Dizzy, mid-fight.
10. **Boss:** 2-3 min, ground shapes, shared stagger.
11. **PvP:** duel rings, 60-120 s; server judges position when the shape lands.
12. **Idle/auto:** auto-attack and signature, no dodging.
13. **Strong:** most "open world"; most spectacle; joining costs nothing.
14. **Weak:** a 250 ms player loses about a quarter second of each warning; prediction and rollback (Server Authority) is
    real work and heavy on phones ([D][37], cost figure [C][38]); clutter and dodging trouble for young players [4][34];
    depth tends to become a damage race [5].
15. **Prototype:** one field, 2 grey pets, 3 players, with 0 and 200 ms added delay. Keep if 8-12s avoid at least half
    of telegraphs and results differ by under 15 points between the two delays. Kill otherwise.

## 5. Recommendation [I]

Build **A**, and test it against **B** with the same eight players: B is nearly free once A's headless resolver exists
(B is A without the beat clock and the taps). Do not build C as the base; take from it only what A lacks: fights happen
where you stand, the pet can be walked around between beats, bosses paint the ground.

Why A: (1) resolves like a turn game, which is what Pokemon GO moved toward for lag [12]; (2) one button plus two
gestures fits the memory and one-thumb limits [8]; (3) its depth is in choosing when (tag, break, signature) and which
three, not in reflexes a young or lagging player lacks; (4) the game already grades and verifies timed taps; (5) giants
act on every beat.

**What would change my mind:** testers ignore the tap and say it "plays itself" (then B's explicit choice per turn);
testers try to run around and are annoyed the beat holds them (then test C); 2 s feels slow (try 1.4 s before changing
system); timed taps frustrate the youngest (remove them; keep tag timing).

Open points for the owner or design: reopen pillar `weight` for combat strength; decide whether catching from battle
replaces or joins the flight's eggs (pillar `sky`: "everything ends in the next launch"); decide whether PvP exists for
Kids accounts. `yard status` shows M1 Prototype, 2 of 5 gates: a battle system is new scope, so it needs the
owner's reopening of the concept; I changed no ladder or scope file.

## Not found or not confirmed

- No study comparing children's enjoyment of battle types, or how many element types children remember.
- No player-retention data for any battle system; "complaints after 50 hours" are reviews and forum posts, and cells
  marked [U] are my knowledge without a source checked today.
- Fight lengths and decisions per minute are estimates.
- Game Freak's own reason for Z-A's change: no primary interview found.
- IGN interview, GameSpot Z-A review, Bulbapedia Z-A page: blocked to the fetch tool.
- Palworld 1.0 pal-command and AI details: thin [39].
- Not researched in any depth: Persona, Final Fantasy X, Child of Light, Octopath, Ni no Kuni 2, Digimon World,
  Pokken, Marvel team-ups, TFT, Teamfight, Undertale, Ooblets, Beastieball, MapleStory.

## Sources (read 24 Dec 2026; date of source in brackets)

1. Roblox Q3 2026 shareholder letter [Oct 2026]: https://www.sec.gov/Archives/edgar/data/0001315098/000162828026068235/ex991-q32026earningsshar.htm
2. PocketGamer.biz on Roblox 2024 annual report [23 Apr 2025]: https://www.pocketgamer.biz/80-of-roblox-users-are-on-mobile-contributing-46-of-robux-revenue/
3. Creator Docs, Kids and Select [current]: https://create.roblox.com/docs/production/publishing/kids-and-select
4. Checkpoint review of Z-A [Oct 2025, search excerpt]: https://checkpointgaming.net/reviews/2025/10/pokemon-legends-z-a-review-attrapez-les-tous/
5. TheGamer, pets invalidated by Z-A battles [21 Oct 2025]: https://www.thegamer.com/pokemon-legends-z-a-battle-system-has-invalidated-certain-favourites/
6. Vice on Z-A ranked patch [Nov 2025]: https://www.vice.com/en/article/pokemon-legends-z-a-patch-fixed-ranked-battles-with-rare-rewards-but-fans-arent-happy/ and forum https://gamefaqs.gamespot.com/boards/452075-pokemon-legends-z-a/81069818
7. GameAnalytics 2026 benchmarks [Jan 2026]: https://www.gameanalytics.com/reports/2026-mobile-pc-gaming-benchmarks
8. Cowan, Working memory maturation, Perspectives on Psychological Science [2016]: https://memory.psych.missouri.edu/assets/doc/articles/2016/cowan-pps-2016-working-memory-maturation.pdf
9. People and Nature, DOI 10.1002/pan3.10265 [2022], citing Balmford et al., Science 2002: https://ora.ox.ac.uk/objects/uuid:cbe01549-dd85-464b-a310-9862c46afe48/files/rq524jp328
10. Business Insider on the effectiveness label [Nov 2016]: https://www.businessinsider.in/the-new-pokemon-game-makes-a-really-smart-change-for-new-and-old-players-alike/articleshow/55549180.cms
11. Pocket Tactics quoting IGN's Star Rail interview [updated 27 May 2025]: https://www.pockettactics.com/honkai-star-rail/quick-time-events
12. Pokemon GO, trainer battle rebuild [2026; rollout 23 Jun 2026]: https://pokemongo.com/en/news/pvp-updates2026
13. Korean autoplay age study [about 2020]: https://www.researchgate.net/publication/344027662_Age_group_differences_on_perception_of_autoplay_in_mobile_game_playing_among_korean_gamers
14. Roblox public API, games.roblox.com/v1/games, universe ids 10774764208, 9936837729, 9141743926, 9826885587, 117307972, 1775919872, 10086454767 [24 Dec 2026]
15. kakao.gg on Anime Pixel Legends [Dec 2026]: https://www.kakao.gg/en/games/roblox/anime-pixel-legends-hit-696686-concurrent-players-what-sparked-the-roblox-bot
16. Animon guides [Nov 2026, fan sites, names vary]: https://allthings.how/how-to-play-roblox-animemon-ninja-academy-to-leaf-arena/
17. Catch a Monster / Blox Monsters guides [2026, fan sites]: https://allthings.how/catch-a-monster-in-roblox-how-to-play/ , https://blox-monsters.pages.dev/
18. Evomon guide [2026, fan site]: https://www.sportskeeda.com/roblox-news/roblox-evomon-a-beginner-s-guide
19. Serebii, Z-A battles: https://serebii.net/legendsz-a/battles.shtml ; Game Design Skills analysis: https://gamedesignskills.com/game-design/pokemon-legends-z-a-combat-system/
20. Clash Royale support, Elixir [search excerpt]: https://support.clashroyale.com/hc/en-us/articles/49484936933403-Elixir
21. Bulbapedia, Raid Battle (GO): https://bulbapedia.bulbagarden.net/wiki/Raid_Battle_(GO)
22. Loomian/Doodle player threads and database page [2023-2026]: https://loomian-legacy.fandom.com/f/p/4400000000000393010 , https://robloxdatabase.com/games/doodle-world/
23. CGMagazine / Android Central on Temtem [2020-2023]: https://www.cgmagonline.com/review/temtem-ps5-review/ , https://www.androidcentral.com/temtem-early-access-review
24. Stories 2 launch reviews [2021, search excerpt, outlet not pinned]: https://primagames.com/featured/monster-hunter-stories-2-review
25. Monster Hunter Stories 3 reviews [Mar 2026]: https://www.videogameschronicle.com/review/monster-hunter-stories-3-review/ , http://www.nintendoworldreport.com/review/74664/monster-hunter-stories-3-twisted-reflection-switch-2-review
26. Star Rail complaints: https://allthings.how/the-four-complaints-driving-the-honkai-star-rail-quitting-wave/ and https://www.pockettactics.com/honkai-star-rail/auto-battle
27. Expedition 33 Steam threads [2025]: https://steamcommunity.com/app/1903340/discussions/0/592895445665127074
28. Tera raid complaints [2022-2023]: https://kotaku.com/pokemon-scarlet-violet-bugs-online-raids-nintendo-1849853523 , https://sportskeeda.com/pokemon/still-fun-time-pokemon-scarlet-violet-community-discuss-tera-raids-pitfalls
29. Dislyte, how battles work: https://www.appgamer.com/dislyte/how-battles-work
30. Nintendo Life review round-up [Oct 2025]: https://www.nintendolife.com/news/2025/10/round-up-the-reviews-are-in-for-pokemon-legends-z-a
31. Shacknews, 12.3 M: https://www.shacknews.com/article/147697/pokemon-legends-z-a-sells-12-3-million
32. RPG Site, 13.31 M: https://www.rpgsite.net/news/21699-pokemon-legends-z-a-new-sales-numbers-13-31-million-switch-2
33. GamesRadar, launch week [Oct 2025]: https://www.gamesradar.com/au/games/pokemon/pokemon-legends-z-a-sells-over-5-8-million-copies-in-its-first-week-cementing-the-real-time-rpg-as-a-success-even-if-its-still-lagging-behind-legends-arceus/
34. Plugged In, Z-A: https://www.pluggedin.com/game-reviews/pokemon-legends-z-a/
35. Gematsu, Champions dates [Feb 2026]: https://www.gematsu.com/2026/02/pokemon-champions-launches-in-april-for-switch-later-in-2026-for-ios-and-android
36. GameFAQs poll: https://gamefaqs.gamespot.com/boards/452075-pokemon-legends-z-a/81088465
37. Creator Docs, Server authority [current]: https://create.roblox.com/docs/projects/server-authority
38. DevForum, Server Authority deep dive (prediction about 6.25x simulation load) [2026, search excerpt]: https://devforum.roblox.com/t/server-authority-tech-deep-dive-engineering-insights/4624565
39. Palworld 1.0 reviews [Jul-Aug 2026]: https://fullcleared.com/reviews/palworld-review/ , https://zero1.gg/reviews/palworld-1-0-shows-the-two-and-a-half-year-wait-was-worth-it
