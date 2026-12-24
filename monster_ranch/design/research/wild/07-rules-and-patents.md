# Creature-catching on Roblox: patents, look-alikes, platform rules, money (as of 24 December 2026)

Orientation for design. **Not legal advice.** Searches ran 24 December 2026.

Marks: **[O]** official (patent text, government or Roblox page) · **[P]** press, commentary or community · **[I]** my inference · **[U]** unverified. "Read 24 Dec" = page had no usable date.

## 0. Summary

- Catching and fighting with creatures are free as ideas. The risk sits in a few **specific input-and-state sequences** that Nintendo and The Pokémon Company have patented: aiming and throwing a catch item (with a success indicator), aiming and launching your own creature to start a fight, switching those two aim modes, summoning a creature and sending it off to auto-fight, and calling a flying mount while already in the air. [I, from the claim texts in 1.2]
- **Recommended shape:** catch without aiming a thrown object; creatures appear beside the player and are never thrown; mounts are boarded from the ground; gliding uses an item. [I]
- Original creatures are the other half: Roblox removes content on valid copyright or trademark notices. [O]
- Money: passes and products pay 70% of Robux. Random paid items are legal to sell only with odds shown and switched off for some users, and two EU proposals of autumn 2026 would ban them for minors. [O]
- Confidence: high on patent claim wording and Roblox's published rules; medium on what a court would do; low on anything about the unreleased Tokyo view.

## 1. Patents

### 1.1 The Japanese case (Tokyo District Court, filed September 2024)

| Item | What it says | Mark |
|---|---|---|
| Asserted patents | JP 7545191, JP 7493117, JP 7528390 | [P] [GamesRadar](https://www.gamesradar.com/games/survival/palworld-developer-reveals-the-exact-patents-its-alleged-to-have-infringed-upon-in-the-nintendo-lawsuit-and-they-all-have-application-dates-after-the-survival-games-release/), 2024 |
| Priority | All three are divisionals of December 2021 filings, so they were granted after Palworld's release but date back before it | [P] same |
| Scope now | In November 2025 the plaintiffs limited the case to older Palworld versions | [P] [games fray, 11 Jun 2026](https://gamesfray.com/ahead-of-october-1-court-hearing-nintendo-has-zero-chance-of-prevailing-over-current-palworld-versions-it-may-get-30k-chump-change/); [Automaton](https://automaton-media.com/articles/newsjp/20260612-449496/) |
| Schedule | Technical hearing 1 October 2026; court's view expected 9 November 2026, given in a preparatory proceeding, not open court | [P] [mediamixi](https://mediamixi.jp/news/15392/), read 24 Dec |
| Outcome | **No report found** of what the court said on 9 November, nor of a judgment or settlement. Some blogs claim a settlement; I found no support | [U] |
| Money at stake | Commentator's estimate: at most about ¥5M (about $30K) | [P] games fray, 11 Jun 2026 |
| Pocketpair's defences | Invalid and not infringed; prior art includes ARK, Craftopia, Pocket Souls (a fan mod), Pikmin 3, Zelda, Final Fantasy XIV | [P] [games fray](https://gamesfray.com/pocketpairs-defenses-against-nintendos-patent-lawsuit-unpacked-ark-craftopia-zelda-ff14-etc-may-render-asserted-patents-invalid/) |

What Palworld changed:
- **v0.3.11, 30 November 2024:** Pals no longer come out of a thrown Pal Sphere; they appear next to the player. [P] [The Sixth Axis, 9 May 2025](https://www.thesixthaxis.com/2025/05/09/pocketpair-confirms-palword-changes-are-in-response-to-pokemon-company-lawsuit/)
- **v0.5.5, May 2025:** gliding needs a glider item; Pals only add passive buffs. Pocketpair calls both compromises to avoid an injunction and denies infringement. [P] [GamesRadar](https://www.gamesradar.com/games/survival/palworld-studio-makes-yet-another-compromise-amid-nintendo-lawsuit-by-changing-the-survival-games-gliding-mechanic/), 2025
- The **thrown capture sphere stayed** in the game. That is not permission: Pocketpair is defending it in court. [I]

### 1.2 What the claims require, in plain words

A claim is infringed when all of its listed steps are present (equivalents aside). Missing one step is the basis of a design-around, and is exactly what a lawyer should confirm. [I]

**Japan** (claim 1 text from Google Patents, [O] as patent text, read 24 Dec):

| Patent | Claim 1 in plain words |
|---|---|
| [JP 7493117](https://patents.google.com/patent/JP7493117B2/ja) | Aim by direction input; a second input turns the aim onto a wild creature and shows an indicator of how likely the catch is; a third input throws a catch item; on a hit, roll success; on success the creature is yours. **Needs no companion creature at all.** |
| [JP 7545191](https://patents.google.com/patent/JP7545191B1/ja) | Holding a button readies either a catch item or a fighting creature, depending on the selected group; direction sets aim; releasing the button throws it; a hit item rolls a catch; a creature thrown near a wild one starts a field battle. |
| [JP 7528390](https://patents.google.com/patent/JP7528390B2/ja) | Board one of several owned mount creatures; while airborne, an input puts you on a flying one; steer it in the air. |

**United States** (claim 1, [O]):

| Patent, grant date | Claim 1 in plain words | Status |
|---|---|---|
| [12,179,111](https://patents.google.com/patent/US12179111B2/en), 31 Dec 2024 | Mode 1: aim, pick a catch item, launch it at a field creature, hit, roll, own it. Mode 2: aim, pick a fighter, **launch it**, the two fight on the field. Both modes are required. | Active |
| [12,220,638](https://patents.google.com/patent/US12220638B2/en), 11 Feb 2025 | Aim point, **success-likelihood indicator**, pick an item, launch it, success when it arrives near the creature; and a second action: aim and launch an object standing for the owned creature, which then fights. | Active |
| [12,415,133](https://patents.google.com/patent/US12415133B2/en), Sep 2025 | Switch between two aim modes. Mode 1: aim and launch **any item that affects** the field creature (not only a catch item). Mode 2: aim and launch a fighter, which then fights. | Active |
| [12,403,397](https://patents.google.com/patent/US12403397B2/en), 2 Sep 2025 (summoning) | Summon a companion: if an enemy is there, a battle you command; if not, the companion moves by itself. A second input sends it in a direction, and an enemy there starts an **automatic** battle. | Under re-examination, see below |
| [12,409,387](https://patents.google.com/patent/US12409387B2/en), 9 Sep 2025 (riding) | Pick an owned boarding creature and ride it; **while in the air**, another input puts you on a flying one; steer it. You can also capture creatures. | Active |
| [12,246,255](https://patents.google.com/patent/US12246255B2/en), Feb 2025 (riding) | Ground and air mounts; the air mount comes by selection or by an input while airborne; heading to the ground **switches automatically** to the ground mount. | Active |

Re-examination of 12,403,397:
- Ordered by the USPTO Director, November 2025; control no. 90/020,162. About 1 April 2026 all 26 claims were rejected as obvious (Konami, Bandai Namco and two Nintendo patents), **non-final**. [P] [games fray](https://gamesfray.com/u-s-patent-examiner-rejects-nintendos-summon-subcharacter-and-let-it-fight-in-1-of-2-modes-patent-as-obvious-non-final-ruling/), [ANN, 2 Apr 2026](https://www.animenewsnetwork.com/news/2026-04-02/us-patent-office-rejects-nintendo-patent-involving-summoning-characters-to-fight/.236043)
- Nintendo answered with narrowing amendments about the two battle modes; still open on 14 August 2026. [P] [Bookoff McAndrews](https://www.bomcip.com/blog/nintendo-and-pokemon-continue-prosecution-of-video-game-patent-in-director-initiated-ex-parte-reexamination/)
- No final result found. Treat it as alive in some narrower form. [U]

Still pending in the US (applications, not rights yet; claims can change) [O]:
- [US 2025/0367558](https://patents.google.com/patent/US20250367558A1/en): the riding claim widened from owned *creatures* to owned boarding **objects**. If granted it could reach a glider or broom deployed mid-air. [I]
- [US 2025/0360411](https://patents.google.com/patent/US20250360411A1/en): a continuation of the summoning patent.
- [US 2026/0021398](https://patents.google.com/patent/US20260021398A1/en), [..399](https://patents.google.com/patent/US20260021399A1/en), [..401](https://patents.google.com/patent/US20260021401A1/en) (published 22 Jan 2026): lock-on fighting with a companion creature, and a multiplayer creature competition.

Japan Patent Office refusals (neither is one of the three asserted patents):
- October 2025: capture application 2024-031879 refused for lack of inventive step over ARK, Craftopia, Monster Hunter 4 and others. [P] [games fray, 29 Oct 2025](https://gamesfray.com/category/games-intellectual-property-rights/nintendo-v-pocketpair-palworld/), [Nintendo Life](https://www.nintendolife.com/news/2025/10/nintendos-pokemon-catching-related-patent-has-been-rejected-in-japan)
- 15 July 2026: touch-screen capture application (2026-019762) refused; a fan game video counted as prior art. Appeal was possible. [P] [games fray, 16 Jul 2026](https://gamesfray.com/japan-patent-office-rejects-nintendos-touchscreen-monster-capture-patent-and-its-attack-on-use-of-indie-gameplay-video-as-prior-art/)

Reach: a Roblox game plays in Japan and the US, so both sets matter. I found no report of these patents being asserted against a Roblox game or anyone but Pocketpair. [I]/[U]

## 2. Ways of catching: what is old, what to do

| Way | Oldest source found | Verdict |
|---|---|---|
| Talk, negotiate, befriend | Cosmic Soldier 1985, Megami Tensei 1987 [P] [Wikipedia](https://en.wikipedia.org/wiki/Monster-taming_game) | Free [I] |
| Creature joins after you beat it | Dragon Quest V, 1992 [P] [DQ wiki](https://dragon-quest.org/wiki/Monster_recruitment) | Free [I] |
| Feeding / gifts to raise the odds | Dragon Warrior Monsters, 1998 [P] [review](http://www.honestgamers.com/14962/game-boy-color/dragon-warrior-monsters/review.html) | Free if the food is handed over or set down, not aim-thrown [I] |
| Taming by weakening or feeding, then riding | ARK, 2015 (cited against Nintendo) [P] games fray | Free; mind the riding claims [I] |
| Recording the creature | Cassette Beasts, 2023 [P] [Game Developer](https://www.gamedeveloper.com/design/cassette-beasts-is-a-fun-rpg-that-turns-monster-into-mixtapes) | No patent found; do not copy the tape presentation [I] |
| Traps and lures set on the ground, nets swung by hand, fishing, music, eggs, puzzles, contests, photography | Long-used genre devices; **not individually sourced here** | Free as ideas; no asserted patent covers them [I] |

The patent question is narrow: does the player aim a thrown or launched object at a free-roaming creature, and does the player ever aim-launch their own creature? [I]

## 3. Look-alikes and takedowns

- **Pokémon Brick Bronze** was removed on 18 April 2018; it used Pokémon names and models. A Nintendo complaint is reported, not confirmed by either company. [P] [wiki](https://ultimatepopculture.fandom.com/wiki/Pok%C3%A9mon_Brick_Bronze)
- **Loomian Legacy** (credited to the same studio, Llama Train) lives on with original creatures, about 900M plays by May 2026. [P] [listing](https://www.robloxgo.com/game/306964494/Loomian-Legacy)
- **Doodle World** lives on with hand-drawn original creatures; updated 21 December 2026. [O] [game page](https://www.roblox.com/games/5116869569/Doodle-World)
- Roblox acts on valid copyright and trademark notices, may remove suspected infringement on its own, and ends repeat infringers' accounts. Credit, non-monetisation and good intent are no defence; a counter-notice exists. [O] [IP guidelines](https://create.roblox.com/docs/production/publishing/ip-guidelines), [Community Standards](https://about.roblox.com/community-standards)
- Community Standards also act on content made confusingly similar to another creator's to win discovery or money. [O] (seen through search excerpt)
- Copyright covers expression, not rules or ideas; a copied look and feel can still infringe (Tetris v. Xio). [P] [Wikipedia](https://en.wikipedia.org/wiki/Tetris_Holding,_LLC_v._Xio_Interactive,_Inc.)
- Design rule [I]: own silhouettes and names; no "Poké-", "-mon" echoes of known names, "Pal"; no red-and-white ball; no borrowed slogans, sounds, UI layouts or type chart presentation; check every creature against existing ones before it ships, AI-made ones especially.

## 4. Roblox rules that touch the game

### 4.1 Paid random items [O] [policy](https://create.roblox.com/docs/production/monetization/paid-random-items), read 24 Dec
- Covers anything random bought with Robux **or currency bought with Robux**: eggs, chests, wheels, keys, rerolls, luck boosts, pity, paid shop refreshes.
- Show every outcome with numeric odds totalling 100%, before purchase; update them while a boost or pity is active. Every outcome must give something.
- Check `PolicyService:GetPolicyInfoForPlayerAsync()`: `ArePaidRandomItemsRestricted`, `IsPaidItemTradingAllowed`. Restricted users need another route (earn free, fixed known order, direct purchase at expected value) or a block.
- **No official country list found.** Ask at runtime, never hard-code. Known announcements: UK under 18 (2024, [forum](https://devforum.roblox.com/t/update-on-paid-random-items-restriction-for-uk-users-under-18/3072183)); Australia (September 2024, [forum](https://devforum.roblox.com/t/update-on-paid-random-items-restriction-for-australian-users/3153602)); Brazil under 18 from 17 March 2026 and adults without age check from 31 March 2026 ([help](https://en.help.roblox.com/hc/en-us/articles/48706630819476-Brazil-Digital-ECA-Updates)); Belgium is Roblox's own example.

### 4.2 Trading
- Gate trading of paid items and paid-random outcomes on `IsPaidItemTradingAllowed`. [O]
- Trading game passes or developer products is not a supported trade and can be moderated. [P] [forum](https://devforum.roblox.com/t/regarding-virtual-content-trading-on-gamepasses-for-in-game-content/4313006)
- No age-band rule for trading inside a game found. Platform (Limited item) trading needs an age check for both sides. [O] [help](https://en.help.roblox.com/hc/en-us/articles/203313310-Trading-on-Roblox)
- No cash-out, no off-platform sales. [O] content maturity and Community Standards pages

### 4.3 Gambling-like content [O]
- Playable betting, casino mechanics and interactive slots are banned, with Robux **or in-game items of value** (so no creature wagers). Casino decor is allowed, rated Moderate, 13+. [O] [content maturity](https://create.roblox.com/docs/production/promotion/content-maturity)
- [I] Do not dress a paid hatch as a slot machine, and no "bet your pet" battles.

### 4.4 Maturity label [O] same page, read 24 Dec

| Label | Allows | Who sees it |
|---|---|---|
| Minimal | occasional mild violence, light unrealistic blood | Kids 5-8, Select 9-15, 16+ |
| Mild | repeated mild violence, heavy unrealistic blood, mild fear, mild crude humour | Kids, Select, 16+ |
| Moderate | moderate violence and fear, light realistic blood, unplayable gambling | Select, 16+ (not Kids) |

- A help page also allows occasional mild fear at Minimal; the docs table does not. [O], sources disagree.
- [I] Regular creature battles with no blood = **Mild**. "Scary elements" include non-realistic monsters and ominous music; jumpscares and psychological horror are "horrifying" and push higher.
- **Free-form creation** (players draw or paint new images others see) is 16+ only. Building from 3D pieces does not count. Social hangout with private spaces is 18+. [O]
- Kids/Select publishing: age-checked and verified creator, 2-step verification, questionnaire, a refundable fee or two months of Roblox Plus/Premium, and 100 unique plays from highly engaged age-checked 16+ players within 60 days. [O] [page](https://create.roblox.com/docs/production/publishing/kids-and-select) (the November market report recorded 250; re-check)
- Games in Kids/Select need IARC ratings by 2 February 2027 or may be removed from that catalogue in Australia. [O]

### 4.5 Chat, age bands, names
- Chat needs an age check; bands under 9, 9-12, 13-15, 16-17, 18-20, 21+, chat with own and neighbouring bands; off by default for Kids. `TextChatService:GetChatGroupsAsync` helps match players who can talk. [O] [newsroom, Nov 2025](https://about.roblox.com/newsroom/2025/11/roblox-requires-age-checks-limits-minor-and-adult-chat), [forum, 26 Mar 2026](https://devforum.roblox.com/t/march-26-2026-an-update-on-our-age-check-to-chat-fast-follow-roadmap/4539685)
- [I] Battles, trades and co-op must work with no typing or talking (buttons, emotes, fixed phrases).
- Every player-typed string others see (pet names, farm signs) goes through `TextService:FilterStringAsync`, filtered again when loaded; a game found unfiltered is taken down until fixed. [O] [filtering](https://create.roblox.com/docs/ui/text-filtering)

### 4.6 Ads and offers to minors
- Rewarded video: viewers 13+ only; reward is a fixed developer product, never random, never Robux, never a progress gate. Publisher needs 13+, ID and 2-step, 2,000 unique visitors a month, no free-form creation. [O] [page](https://create.roblox.com/docs/production/promotion/rewarded-video-ads); [ad integrations](https://create.roblox.com/docs/production/promotion/ad-integrations)
- Ads are not personalised under 18; no third-party ad or tracking calls; integrations must be registered (policy dated 4 May 2026). [O] [Community Standards](https://about.roblox.com/community-standards)
- To minors: no pushy wording ("GET IT NOW", "LAST CHANCE"), no false or self-restarting countdowns, no fake scarcity, no very short pressure discounts. [O] [Promoting to younger audiences](https://en.help.roblox.com/hc/en-us/articles/47965190783892-Promoting-Items-to-Younger-Audiences), [Presenting items](https://en.help.roblox.com/hc/en-us/articles/47965051378324-Presenting-Experience-Items-and-Subscriptions) (read through search excerpts; the help site refused direct fetch)

### 4.7 Regional law

| Where | State on 24 Dec 2026 | Mark |
|---|---|---|
| EU, Digital Fairness Act, COM(2026) 1100, 11 Nov 2026 | **Proposal.** No paid loot boxes for minors where a product is aimed at them or known to be used by them; bought virtual currency off by default for minors; pay-to-win/progress for minors also banned per press | [O] [text](https://commission.europa.eu/document/download/0575d59f-554f-4a9e-b54b-e6b717175809_en?filename=Proposal+for+a+Digital+Fairness+Act_0.pdf); [P] [heise, 11 Nov](https://www.heise.de/en/news/Digital-Fairness-Act-What-the-EU-draft-means-for-loot-boxes-in-games-11521109.html) |
| EU KIDS Act, COM(2026) 681, 17 Sep 2026 | **Proposal.** No exposing minors to loot boxes; safety-by-design against addictive features; small firms not exempt | [O] [text](https://eur-lex.europa.eu/legal-content/EN/TXT/HTML/?uri=CELEX%3A52026PC0681) (not read in full); [P] [DWT](https://www.dwt.com/blogs/privacy--security-law-blog/2026/09/eu-kids-act-online-child-safety-proposal) |
| Europe ratings (PEGI) | From June 2026, newly rated games with paid random items get 16 | [P] [Commons Library, 3 Dec 2026](https://researchbriefings.files.parliament.uk/documents/CBP-8498/CBP-8498.pdf) |
| UK | 4 Dec 2026: voluntary four-point loot-box plan. Under-16 rules laid 8 Dec: games mostly outside the account ban, stranger contact and livestreaming limited from 2027 | [O] [GOV.UK](https://www.gov.uk/government/news/government-steps-up-industry-pressure-on-loot-box-protections), [fact sheet](https://www.gov.uk/government/publications/fact-sheet-new-rules-to-protect-children-online/fact-sheet-new-rules-to-protect-children-online) |
| Australia | Roblox is not under the under-16 social media ban; games with paid chance items rated at least M since September 2024 | [O] [eSafety](https://www.esafety.gov.au/about-us/industry-regulation/social-media-age-restrictions); [P] |
| Brazil | Digital ECA since 17 March 2026: no loot boxes for under-18s; Roblox rated 16+ there | [O] [Roblox](https://en.help.roblox.com/hc/en-us/articles/48706630819476-Brazil-Digital-ECA-Updates) |
| US | No federal loot-box law; the FTC's Genshin settlement (2025) required odds disclosure and parental consent under 16 | [P] |

## 5. Money

| Source | What the creator gets | Mark and link |
|---|---|---|
| Passes, developer products | 70% of Robux | [O] [overview](https://create.roblox.com/docs/get-started/monetization) |
| Cash-out (DevEx) | $0.0038 per earned Robux; $0.0054 on spend by age-checked US 18+ (R15 or qualifying custom characters, from 8 Jun 2026) | [O] [18+ rate](https://create.roblox.com/docs/production/monetization/18-plus-devex-rate) |
| Wallet | US individual creators 18+, rolling out since 3 Dec 2026; US DevEx to be phased out from mid-2027 | [O] [forum, Sep 2026](https://devforum.roblox.com/t/introducing-roblox-wallet-and-card-get-paid-faster/4865505) |
| Subscriptions | Robux-priced: 70% every month. Money-priced ($2.99-$14.99): 70% first month, then 100%, paid in Robux after platform fees. Benefits must be honoured for the full term | [O] [docs](https://create.roblox.com/docs/production/monetization/subscriptions) |
| Creator Rewards (replaced engagement payouts 24 Jul 2025) | 5 Robux a day per Active Spender ($9.99 in 60 days) who plays 10+ min and you are among their first 3 games; 35% of a new or returning user's first $100 if they came by link or search and you average 100+ DAU; 60-day hold | [O] [docs, updated 18 Dec 2026](https://create.roblox.com/docs/creator-rewards); [forum, 24 Jun 2025](https://devforum.roblox.com/t/introducing-creator-rewards-earn-more-by-growing-the-community/3777628) |
| Roblox Plus | Roblox pays the subscriber discount; 250 Robux a month (max 750) per subscriber signed up in your game; up to 100 Robux per subscriber using a paid private server 60+ min; 10% of in-game Robux transfers | [O] [docs](https://create.roblox.com/docs/production/monetization/roblox-plus) |
| Regional pricing | Automatic; a price can fall up to 70% below default, never above; show prices from the API | [O] [docs](https://create.roblox.com/docs/production/monetization/regional-pricing) |
| Avatar items | 30% as maker; 70% if also sold in your own game | [O] overview |
| Commerce (physical goods, Shopify) | Creator 18+; US buyers 13+ (18+ Texas); free in-game bonus item only for games at 100K DAU or 1M Robux a month | [O] [docs](https://create.roblox.com/docs/production/monetization/commerce-products) |
| Ads | Rewarded video paid per impression; immersive ads a share, rate not stated | [O] |

Worked example [I]: a 100 Robux pass gives 70 Robux = $0.27 ($0.38 if the buyer is a US adult), before any regional discount.

## 6. Mechanic verdicts [I throughout]

| Mechanic | Verdict | Why |
|---|---|---|
| Befriend, talk, feed by hand, earn trust | Free | Old; no throw or launch |
| Creature asks to join after a battle or contest | Free | 1992 and earlier |
| Lure or trap set on the ground, net swung, fishing, song, rhythm, puzzle, race | Free | No aimed projectile capture |
| Eggs, hatching, breeding | Free (patents); careful (money) | Paid hatches are paid random items |
| Aimed throw of a catch item | **Avoid** | JP 493117/545191, US 111/638/133 are built around it |
| Catch-chance readout before an aimed capture | **Avoid** | Named step in JP 493117 and US 638 |
| Showing catch odds in a non-aimed catch | Careful | Outside those claims' throw step; lawyer to confirm |
| Aim-throwing your creature (or its capsule) to start a fight or a job | **Avoid** | Core of US 111/638/133, JP 545191 |
| Throwing food or bait while pets are only summoned in place | Careful | Fine against 133 only while no fighter is aim-launched; JP 493117 still near if it catches |
| Pet appears beside you and follows | Free | Palworld's own workaround; missing the launch step |
| Pets that only ever auto-fight, or only ever turn-based | Careful, lower risk | US 397 claim 1 needs both |
| Summon into a commanded battle **and** "send it off" to auto-fight | **Avoid** for now | US 397 (rejected, not dead) |
| Lock-on real-time fighting with a companion | Careful | Pending 2026 applications |
| Boarding an owned mount from the ground, land or water | Free to careful | Claims need the mid-air or auto-switch step |
| Flying mount that takes off from the ground | Careful | Do not let it be called while falling or jumping |
| Calling a flying mount in mid-air | **Avoid** | US 387, US 255, JP 528390 |
| Flying mount that turns into a ground mount by itself on landing | **Avoid** | US 255 |
| Glider item | Free today, watch | Pending US 2025/0367558 says "objects" |
| Creature trading | Careful | Policy flags; scams; EU pressure |
| Wagering creatures, slot-style play | **Avoid** | Banned playable gambling |
| Players naming creatures | Free with filtering | Required |
| Players drawing their own creatures | Careful | 16+ only, loses the young audience |

## 7. Money: do and do not [I, built on 4 and 5]

Do:
1. Sell certain things: passes, cosmetics, space, convenience, direct creature skins with a shown price.
2. Make every paid random item earnable free too, show odds everywhere, and read the policy flags from day one.
3. Offer a subscription with benefits you can honour for a full month.
4. Use regional pricing and show API prices; prompt Roblox Plus in-game.
5. Design for Creator Rewards and retention; treat rewarded video as a small optional extra for 13+.
6. Keep the income plan working with **no paid random items for under-18s**; the EU drafts point there.

Do not:
1. Gate progress or winning behind purchases (EU draft bans it for minors).
2. Hide odds, sell an outcome that gives nothing, or give random rewards for ads.
3. Use fake countdowns, pushy wording or scarcity claims.
4. Allow cash-out, betting, or sales outside Roblox.
5. Trade paid items with users the flags exclude.

## 8. Where a lawyer is needed

1. **Freedom-to-operate check** (US and Japan claim charts) before building any catching, summoning or flying system that sits near a line in section 6, and again before launch because applications are pending.
2. Trademark clearance of the game name and creature names; a similarity review of creature art.
3. Paid random items plus trading across the EU, UK, Brazil, Australia; the EU texts when they pass.
4. Any takedown, counter-notice or letter from a rights holder.

## 9. Not found or not confirmed

- What the Tokyo court said on 9 November 2026.
- The current state of the US 397 re-examination after August 2026; whether any pending application has been allowed.
- An official list of countries where paid random items are off.
- The full Advertising Standards page (the help site refused the fetch).
- Opened directly: the patent pages, the main Roblox docs and the key litigation commentary. The GOV.UK, eSafety, EU KIDS Act, Brazil help, older forum announcements and most Palworld-change press links were read through search excerpts; open them before quoting.
- An age rule for in-game trading.
- Dated sources for nets, traps, music, eggs, puzzles and fishing as catching methods.
- Roblox's share on commerce and on paid private servers.
- This was not a patent search: only Nintendo/Pokémon families tied to this dispute were checked. Other holders (Konami, Bandai Namco, Square Enix) were not searched.

## Sources

Linked in place above. Prior studio report on the market and discovery, not repeated here: `.shipyard/bin/research/05-roblox-market-2026-11.md` (`yard docs`).
