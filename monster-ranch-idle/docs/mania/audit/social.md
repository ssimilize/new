# Audit: social (22-23 Dec 2026)

Written by a read-only audit agent before the Monster Mania rework. Numbers under "Rework" are starting proposals. The decisions are in `../PLAN.md`; where the two differ, the plan wins.

Root: C:\Users\sim\Documents\monster ranch\.claude\worktrees\mania\monster-ranch-idle. Prefixes below: S\ = <root>\src\server\Systems\, C\ = <root>\src\client\Controllers\, U\ = <root>\src\client\UI\Screens\, G\ = <root>\src\shared\Config\, L\ = <root>\src\shared\Logic\, K\ = <root>\src\server\Kernel\. `S\X:n` means S\X\init.luau line n.
Basis: code reading only. No tests, Studio session or player data. Read only in part: U\Workshop, U\Decorate, U\Album, G\Decor. Not read: U\PhotoMode. Scores are my judgement, in the order fun / decisions / spectacle / chase / social.
Pattern: the server side is solid (escrow, mail, atomic writes). The weak part is presentation and shared play. Nearly every social act ends as a panel and a toast.

### Contests + Showtime: rebuild
- Loop today: every 10 min pick a monster, dress it to 1 of 10 themes, 8 s each on stage, others give 1-5 stars, ribbons.
- Scores: 2 / 2 / 1 / 1 / 3.
- Weak: the "runway" is an anchored model that stands still for 8 s: no walk, light, crowd or sound (C\Showtime:74-82). Voting sits in a 1000x500 panel over the stage (U\Contests:47-54, 298-319).
- Weak: with no votes the judge score is the whole score (S\Contests:144), so a lone entrant always takes the 1st prize, 30 ribbons + 15 gems. The judge reads only `appearance.acc` against theme tags, so species, bond, genes and tricks never count.
- Weak: votes stay hidden until the end, and there is no season, title or history beyond four counters.
- Rework: three acts, about 4 min. Strut (monster walks a 40-stud catwalk, camera cut, name card), Trick (owner hits a 3-beat timing prompt from Community.Tricks, 0-100), Finale (top 3 return together, live meter, confetti cannon). New action `Contests.Perform{beats}`; server checks timing and clamps.
- Rework: score = 45% crowd, 20% outfit, 20% trick, 15% monster (bond tier, theme element or colour). Each accessory repeated from your last 3 shows costs 5 points, which ends the solved outfit.
- Rework: always 6 on stage; seeded NPC ranchers fill gaps with scores of 2.5-4.2. Full 1st prize needs 3 humans; below that pay 60%.
- Rework: crowd vote from the world: five floating stars at the stage and on the HUD, no panel. Live applause drives crowd sound pitch. Every vote throws flowers visible to all.
- Rework: 4-week circuit with Bronze to Diamond rosettes, a `showTitle` nameplate, a poster of last week's winner at the stage. Skill: Showmanship (38 / 55 / 80 open trick slots, entrance effects, theme choice). Files: S\Contests, C\Showtime, U\Contests, G\Contests, Api.
- Bugs: prizes loop over players still present (S\Contests:186-216), so an entrant who leaves or disconnects before results gets nothing. Mail it instead. Entry window (:00-:01:30) sits exactly on the Stampede at :00 and :30.

### Clubs + Club Wars: rebuild
- Loop today: play normally, 3 weekly goals fill, press Attack 3 times a day, claim.
- Scores: 1 / 1 / 0 / 2 / 2.
- Weak: the boss fight is a button that shows "Hit for X damage!" and plays "ButtonClick" (U\Clubs:594-599; S\Clubs:828-861). Clubmates never see each other fight.
- Weak: damage is 100 x sqrt(power) against 30,000 HP per member. At squad power 10,000 one daily player deals 210,000 a week, the HP share of 7 members, so the boss is trivial or irrelevant.
- Weak: no level, hall, perks, messages or co-op task. Wars open 5 Feb 2028 (G\Clubs:89), so a whole tab only shows a date (U\Clubs:662-675).
- Rework: Club Level 1-50 from member play. Perks are convenience and show, not power walls: 5 = clubhouse on a floating islet, 10 = club parade slot, 15 = +5% ribbons, 25 = shared trophy shelf, 40 = club statue.
- Rework: boss becomes a rally. An officer (or the first 3 members present) starts a 90 s live fight reusing StampedeArena, FightSquad, FightBolts and FightLoot. Solo members fight for 45 s with echoes of clubmates' squads. Weak-point taps give up to x1.5. Raise HP to 90,000 per member active in the last 7 days.
- Rework: co-op chains, e.g. "Harvest Relay": 200 crops, then 60 dishes, then 20 deliveries, with a visible shared cart. Points normalised by minutes of effort, not raw units.
- Rework: 12 preset quick messages and emoji only. No free-text channel.
- Rework: start War now as 1-week seasons matched by active members; sources add contests, fishing, expeditions and parades, still 150 a day. Files: S\Clubs, S\Clubs\Record.luau, U\Clubs, G\Clubs, new C\Clubhouse.
- Risks: `ClaimGoal` (796-826) checks only done and claimed, so someone joining on the last day takes all three goals. Require 1 contribution or 24 h membership. Contribution adds raw units (488-491): 1 pet = 1 breed = 1 expedition hour.

### Trade: rework
- Loop today: pick a player from a list, 8 items a side, Ready, Confirm, 5 s, popup.
- Scores: 3 / 3 / 1 / 2 / 4.
- Weak: no value hint; the only advice is "Check every tag" (U\Trade:130-135). That is the main risk for children.
- Weak: a request is a dialog with `Closable=false` in the middle of play (C\TradeRequests:54-60), there is no mute, and Settings has no trade option (S\Settings:28-45).
- Weak: only monsters and eggs. The log exists but is private and never shown (S\Trade:52).
- Rework: fairness meter computed on the server from sell value and `PriceHistory:Suggest`: Even, Uneven, Very uneven. Very uneven needs a 3 s hold and names the biggest item leaving. It informs, never blocks.
- Rework: requests become a small HUD chip. Decline mutes that player for 10 min, plus "Mute this session" and a setting Everyone / Friends / Nobody. A changed slot flashes, locks Confirm for 3 s and stays marked "changed".
- Rework: add kinds `sticker`, `decor` and `accessory` through the same escrow, so Stickers needs no second trade system. Show the last 20 trades.
- Rework: world moment: two pedestals rise between the traders, items fly across, monsters do a hello animation. Both players see "First trade together" once per partner.
- Shared layers: a poor fit for Hype and Skill XP. Alts would trade in circles. Give at most 1 sticker-pack credit a day per distinct partner.

### Market + PriceHistory: keep and polish
- Loop today: list for coins, 48 h, 8% tax, browse, buy, mail.
- Scores: 1 / 3 / 0 / 3 / 1.
- Weak: "Newest" is wrong at scale. Browse reads at most 200 per kind and only "-price" reads descending, so Newest means newest among the 200 cheapest, and a filtered search can miss real listings beyond the window (K\Adapters:407-425).
- Weak: a sale is one toast. No buy orders, watch list or reason to return.
- Rework: per-key index maps (one sorted map per item key, one by time) so search is exact. Keep the crash-safe claim flow untouched.
- Rework: Wanted board: 3 buy orders, coins escrowed, filled through `Market:Send`. A watch list of 10 keys sends in-game notices only.
- Rework: a real stall on the plot: a crate per listing, and when it sells the crate bursts, coins fly (Celebrate:Reward) and the buyer's name shows. Daily "Rare finds" shelf of 12 listings on a rotating stand in the square.
- Rework: Sell shows the band "usually 12k-18k" and warns above 5x or below 0.2x. Files: S\Market, K\Adapters, U\Market, G\Market. PriceHistory is fine; no change beyond exposing low and high.

### Trading Hub: rebuild small, or hide
- Loop today: teleport to another place, read a list of ads, meet, trade.
- Scores: 1 / 1 / 1 / 1 / 3.
- Weak: the 8 "Trade Booths" are boxes that open the same Trade screen (S\World\Build.luau:827-839). No claim or display exists, though a preset note says "Come find me at a booth!" (G\TradingHub:53).
- Weak: the ad form posts monsters only (U\TradingHub:376-379) although the action also accepts eggs (Api:196).
- Weak: nothing to do while waiting, so an empty hub stays empty.
- Rework: booths claimable for 15 min and renewable while standing near. 4 display pedestals with your real animated monsters, a want sign, a tip bell. Approaching opens that owner's offers. Actions `Hub.Claim`, `Hub.Dress`, `Hub.Release`.
- Rework: hourly showcase, dance floor, spinning photo wall. Until live players justify a second place, put 4 booths in the main square and drop the teleport.
- Risks: an ad is removed only on repost, remove, trade, or leave, so a sold or retired monster stays advertised. Validate on Meet and drop on MarketSold and MonsterRetired. `readBoard` calls a yielding MemoryStore read directly inside `ctx:Every` (S\TradingHub:330-332) while other systems use Services.Spawn: move it.

### Visits (likes, crown, Ranch of the Week): rework
- Loop today: visit a Roblox friend, pet, like, leave.
- Scores: 1 / 1 / 2 / 1 / 3.
- Weak: off-server visits are friends-only (S\Visits:358). A child with no friends online has no tour.
- Weak: on a visited ranch the bar offers Like, Go there, Leave (C\Visits:224-235). Nothing to find or do.
- Weak: the crown and Ranch of the Week give no perk or task.
- Rework: Ranch Tour: a bus stop button that steps through 5 published snapshots (opt-in; no friend link needed), chosen by theme and freshness rather than by likes alone, so new ranches get seen.
- Rework: visitor activities on snapshots and live plots: find 3 hidden acorns placed by the owner, water one plant (+10 min growth for the owner, 5 a day), play fetch, leave 1 of 12 preset sticker notes. Both sides get 1 pack credit a day.
- Rework: 5 like categories (Cosy, Wild, Colourful, Clever, Spooky). The crown holder chooses the plaza banner colour and leads the next parade. Files: S\Visits, C\Visits, Visuals\RanchShowcase, G\Visits.

### Social + Community (petting, broadcasts, emotes, invites, balcony): rework
- Loop today: tap to pet 20 a day, 7 Roblox emotes, 3 monster tricks, server text banners.
- Scores: 2 / 0 / 1 / 1 / 2.
- Weak: petting is a single tap with no response play. An emote gets no reaction, sync or crowd effect.
- Weak: the income boost counts Roblox friends only (S\Social:112-116), so five strangers in a server add nothing for each other.
- Weak: the VIP balcony is a paid perk with an empty deck.
- Rework: Party meter per server: hatches, votes, pets given, Stampede hits and dances add points. Full (about 12 min with 6 active) starts a 90 s dance party: beat lights, monsters dance, +25% coins for everyone, loot balloons to pop. Target scales with players, minimum 2.
- Rework: synced emotes: same emote within 12 studs in 4 s joins the beat; 3 or more players make a growing ring and Hype. Stroke-petting borrows the Care hold interaction: hearts, purr pitch, and a "favourite spot" per species.
- Rework: server boost +3% per other player, maximum 15%, stacked under the friend boost. Balcony gets a free day pass each week, a telescope, a firework launcher (60 s cooldown). Files: S\Social, S\Community, new S\Party, U\EmoteWheel, C\Community.

### Gifts: keep and polish
- Loop today: choose friend, item, confirm. A toast on one side and mail on the other.
- Scores: 1 / 1 / 0 / 1 / 4.
- Weak: no wrapping and no unwrapping (U\Friends:143-169).
- Rework: 6 wraps, a tag from 20 preset lines, the present waits by the gate; shake it 3 times to open with rising pitch; the sender gets a "They loved it" note by mail. Add stickers. Keep every gate, the 5 a day and 2 per friend caps, and the 60 s token.

### Postcards + Album: merge into Stickers
- Loop today: an expedition returns a card, look, favourite. 36 kept.
- Scores: 1 / 0 / 3 / 1 / 2.
- Weak: no sets or completion. Reef, clockwork and abyss fall back to DefaultScene (G\Postcards:48-175).
- Rework: the first card per region and stage band becomes a page in the sticker book. Keep the live card view and sending. Add three scenes. Drop the 36-card album as its own destination and migrate favourites.

### Leaderboards + Nameplates: rework
- Loop today: 11 boards, top 10, the #1 wears a title for a week.
- Scores: 0 / 0 / 1 / 2 / 2.
- Weak: "weekly" heaviest, codex, halloffame and stage submit lifetime values (S\Leaderboards:130-144). The same person can win every week and nobody else can move.
- Weak: 11 tabs share 812 px, about 66 px each (U\Leaderboards:58-66). Your own place is shown for this server only (255-266).
- Rework: snapshot baselines at week start; rank codex, retirements and stages by gain, heaviest by monsters hatched this week. Lifetime values move to a "Legends" wall.
- Rework: leagues of 30 players with similar levels, reset weekly. Rewards by bracket (top 3, 10, 20, all who took part), no demotion loss. Show "2 more dishes to pass Maple". Tabs: My league, Friends, Club, World.
- Rework: 3 featured boards a week, not 11. Plaza podium with the live top 3 monsters. Nameplate: one chosen title and one badge (today it joins every title, C\Nameplates:186-187). Files: S\Leaderboards, G\Leaderboards, both client files.
- Risk: up to 12 submits per player plus 12 sorted reads per 300 s per server. The league and board cuts lower this.

### Workshop + Design Weeks: rework
- Loop today: shape, 2 of 16 colours, a filtered name, 40 ribbons to publish, 5 royalty per copy.
- Scores: 2 / 2 / 1 / 2 / 3.
- Weak: a design is a recoloured catalogue shape, so most look alike. Winners get only Featured placement. Voting is a list.
- Rework: 4 layers: base, pattern (12), emblem (30, earned as stickers), material finish (6). All ids, no uploads, so moderation stays name-only. Live 3D try-on on your own monster while editing.
- Rework: Design Week finale: Saturday runway with the top 8 worn by NPC monsters, using the Contests stage. Prizes 150 / 100 / 60 ribbons, creator title, permanent museum plinth. The week's theme equals the Contests circuit theme.
- Rework: "Remix" credits the original creator 2 ribbons. Files: S\Workshop, DesignWeek.luau, U\Workshop, G\Workshop, MonsterModel accessory code.
- Bug: `buy` charges first (S\Workshop:425), then fails at 426-428 when `record.removed`, with no refund. Non-creators normally stop at 417, so it hits a creator buying their own removed design. Move the check above the charge.
- Risk: `like` (344), `report` (378) and Design Week `vote` (DesignWeek.luau:125-165) check no level or account age. Three alts hide any design (ReportsToHide = 3) and the moderator list is empty by default, so nobody can restore it. Use Visits.Gate, and set a moderator before launch.

### Tourists + Guestbook: rebuild
- Loop today: every 10 min one figure slides in, pauses 6 s, slides out, pays 40 s of income per star. No actions exist.
- Scores: 0 / 1 / 1 / 2 / 0.
- Weak: the figure is moved by PivotTo with stiff limbs (C\Tourists:230-252). The player cannot greet or help it.
- Weak: 5 stars is 200 s of income per 600 s, about +33% passive, for zero play. Reviews come from 20 canned lines.
- Rework: groups of 2-5 every 5 min, wandering between real decor, pens and stalls with bubbles of what they like. Tap to greet (+tip). 1 in 3 asks something: "Show me a spark monster", "Take my photo", "I'm hungry" (dish), "Where is the exit?" 20 s, never a penalty.
- Rework: 24 named regulars with favourites and 5 friendship hearts. Heart 5 gives a unique decor piece and a letter. Rare guests: Inspector, Film Crew, tiny King.
- Rework: tour bus every 30 min visits all plots in the server in turn, 45 s each; everyone helps host. Skill: Hospitality (20 = second group, 40 = gift shop, 60 = hotel, 80 = festival day). Move half the passive pay into hosting; keep the away reviews. Files: S\Tourists, C\Tourists, U\Guestbook, G\Tourists.

### Merchant: rework
- Loop today: 2 h every 6 h, 6 fixed offers, barter.
- Scores: 1 / 3 / 1 / 2 / 0.
- Weak: the caravan appears and disappears between polls (C\Merchant:161-170) and the merchant never moves. Everyone sees the same six cards.
- Rework: arrival by road with bells and a 20 s unpacking; packs up on leaving. 6 shared offers plus 2 personal ones by reputation (levels 0-10 from barter; 10 = legendary shelf).
- Rework: haggle once per offer: 3 rounds of reading the merchant's face, result -15% to +0%, never worse than the list price. A clue each visit to the next stock.
- Rework: between visits the pitch hosts a rotating stall (lost-and-found, seed swap, sticker swap). No mystery boxes for gems or Robux. Files: S\Merchant, C\Merchant, L\Merchant, U\Merchant.

### Decor + Plots: keep and polish
- Loop today: buy pieces, place on a grid, save, visitors look.
- Scores: 3 / 3 / 2 / 3 / 2. Placement mode is the best build work in this domain (C\Decor).
- Weak: new pieces carry mood 0 and `set` only marks the starter and beach groups, so a finished theme does nothing. No saved layouts.
- Rework: 12 themed sets with 3 / 5 / 8 piece steps: ambience (fireflies, music, fog), monster behaviour (ghost set = night parade), then a gate skin. Small Appeal bonus, no income multiplier.
- Rework: 3 layout slots free from the start, copy code, 10 blueprints from Ranch of the Week. Interactive pieces: swings, piano keys, fountain, trampoline used by monsters and visitors.
- Rework: weekly Build Challenge (theme + 25-piece limit), voted by tour. Skill: Building raises the cap instead of Ranch Level alone. Files: S\Decor, C\Decor, G\Decor, L\DecorLayout.

### PhotoMode + Broadcasts: keep and polish
- Scores: PhotoMode 3 / 3 / 3 / 1 / 2; Broadcasts 0 / 0 / 1 / 0 / 2.
- Weak: a photo changes nothing in the game. A Mythic hatch elsewhere is a 44 px text bar (C\Broadcasts:122-133). Colour is guessed by matching English words in the text (56-78).
- Rework: photo quests scored by data the client sends and the server checks where it can (monster id, weather, place), 3 a day, filling sticker pages. No image upload.
- Rework: broadcast payload gains `tier` 1-4: 1 feed line, 2 banner, 3 banner + world beam at the plot with "Go look", 4 full Spectacle preset. Same-kind tier 1 lines group ("Maple and 3 others hatched Epics").

## 1. Six highest-impact changes, ranked
1. Server clock + Party meter + pop-up events: one `Config/ServerClock.luau` that spreads every shared activity (section 3). M. Fixes empty minutes for every player.
2. Contests rebuilt as a real show with NPC entrants, tricks and world voting. L.
3. Live-show console and scheduler. M for the core, S per event after.
4. Clubs: live rally boss, club level, clubhouse, wars switched on. L.
5. Tourists as active hosting with named regulars and the tour bus. M.
6. Trade safety and moments: fairness meter, mute, wider item kinds, stickers. M. Ship before Stickers trading.
Do first, all S: Blood Moon roll, Workshop refund, vote and report gates, contest prize mail, stale hub ads, true weekly values.

## 2. Live-show console
**Build on**
- New system S\LiveShow, G\LiveShow.luau, C\LiveShow, U\LiveConsole. The catalogue is data; an operator picks an id, a start time and an allowed duration. No free text, no arbitrary grants.
- Source of truth: a MemoryStore schedule through a new `Services.LiveShow` in K\Adapters. Copy the Titan hash map (1003-1013) for shared pools and HubBoard for the list. Record: `{id, show, startsAt, endsAt, scale, by}`.
- Services.Messaging (topic "LiveShow") only says "read again now". Publish hides failures (Adapters 642-647), so every server also reads at boot and every 60 s with jitter. Start at least 90 s ahead so all servers begin together. Ending is by clock, not by message.
- Standing weekly schedule in config, computed from the clock, so shows run without an operator or if MemoryStore is down. The console adds or cancels.
- Kernel\MemoryStores.luau is only a Studio DataStore fake; do not build on it. Events is a poor base: `Flags.ActiveEvent` is a code constant and `Events.Active(now)` is pure code on both sides. Replicate `global.LiveShow` and let systems read it.
- Weather: do not call `Weather:Trigger`. It replaces running weather, including a paid totem (S\Weather:197-211). Add `Weather:Enqueue(id, source, seconds)`; "admin" is already a system source (44). The queue is in memory (52) and a queued paid totem returns success (286-290), so a shutdown loses it: persist it or refund.
- Aurora has scope "global". Fired everywhere, every server publishes to every server (N x N). Mark show-started weather `quiet = true` and draw one local banner.
**Authorize**
- Server-side check on every action, never a session flag or client value. Hard-coded user id list in a server-only module, not in shared config. Optional group rank through `RankInGroup`, which returns 0 on failure and so fails closed (183-191). Empty by default.
- Two roles: Host (start catalogue shows inside limits) and Owner (cancel, kill switch, scale). `session.LiveShow.operator` only shows the button.
- Start is two steps: prepare returns a 30 s token and a summary, confirm spends it. Reuse the Gifts token pattern. "This server only" rehearsal pays nothing.
- Later, a web or phone console can publish through Open Cloud. Its key must never be in the place.
**Risks and limits**
- Stolen account: 1 start per 5 min per operator, 6 shows a day, 1 reward show at a time, scale clamped to 0.5-2.0, max 60 min, global kill switch, DataStore audit entry plus Analytics for each action.
- Inflation: rewards go through Rewards:Grant with a per-show receipt in the profile (once per show id) and a daily cap across shows.
- Load: no save-all or global publish at start; jitter 0-10 s; pools flush every 5 s like Titan. Check current Messaging and MemoryStore quotas in the Roblox docs before fixing poll rates; I did not check them.
- Late joiners get the remaining time and full base reward after 60 s of taking part. Private servers run shows but do not count toward global pools.
- Children: show the schedule in Calendar, rerun each show at 3 times of day, no "last chance" copy, never sell anything inside a show. Luck shows must print the boosted odds on the egg card.
**Shows with what exists**
1. Loot Storm: FightLoot fountains across the square, EggHunt-style spots; 3 min.
2. Monster Parade: Companions follow a path past every plot, the crown ranch leads; 4 min.
3. Luck Hour: egg luck x1.5, shown in odds; 30 min.
4. Global Titan: Titan pool and arena, any date. All three current dates are April-May 2028 (G\Titan:39-41), so no cross-server fight exists for over a year.
5. Aurora Night: quiet aurora + sky show + starry chance; 6 min.
6. Starfall Picnic: starfall with catchable stars; 4 min.
7. Grand Contest: double-length show, special theme, rosette; 6 min.
8. Egg Hunt out of season: EggHunt rounds; 10 min.
9. Merchant Flash Visit: caravan with a themed stock; 20 min.
10. Festival Buses: Tourists arrive on every plot at once; 5 min.
11. Race Grand Prix: LiveRace heats back to back, shared cup; 10 min.
12. Golden Stampede: Boss with a gold skin and more loot drops; 90 s fight.
13. Club Rally Hour: war points x2; 60 min.
14. World Goal: pooled hatches, meals and catches, everyone rewarded at 3 steps; 24 h.
15. Dance Party: fills the Party meter everywhere at once; 2 min.
16. Sticker Rain: one free pack per player, same contents odds as normal; 3 min.
Build 1, 2, 4, 14 and 15 first: they show the range and reuse the most.

## 3. What 6 players do together in 20 minutes today
Example :25 to :45, all above level 7. Derived from config, not observed.
- :25-:29 nothing shared. Private timers only: eggs, expeditions, one tourist each per 10 min.
- :29 Stampede lobby. :30-:31:30 Stampede and contest entry at the same time, so players choose a monster and outfit during the fight.
- :31:30-:32:18 runway, 6 x 8 s. :32:18-:32:43 results.
- :32:43-:40 nothing shared, 7+ min.
- :40-:41:30 contest entry; weather roll (about 43% for something, about 50% in Frostfall), up to 4 min.
- :41:30-:42:43 runway and results. :42:43-:45 weather at most.
- Total: 1.5 min of fighting, about 5.5 min of contest windows (partly overlapping it), 0-4 min of weather. About 13 min have no shared activity. A session from :02 to :22 has no Stampede at all. The merchant is absent 4 h of every 6.
- Verified bug: weather rolls every 1200 s on the clock and the day cycle is also 1200 s with night last (G\Weather:9-13; L\WeatherRoll:53-66; S\Weather:168-172). Every natural roll lands in the first second of the day. Night-only weather has weight 0 then, so Blood Moon and Lantern Night never roll. Blood Moon is the only source I found for the Shadow mutation, so it looks unobtainable; Harvest Moon's 3x Blood Moon boost does nothing. The unit test passes because it only checks that a Blood Moon, if any, happens at night (tests\specs\Weather.spec.luau:166-170).
**New half-hour clock**
- :00 Stampede. :05 Contest (5 min). :11 pop-up. :15 parade or tour bus. :20 Contest. :26 pop-up. :29 lobby again. Longest gap about 3 min.
- Weather rolls every 10 min at :08, :18, :28 and so on: alternately day and night, and storms can cover both Stampedes. Raise the clear weight to about 130 so total mutations stay near today's. Update the spec that asserts `nextRollAt % RollInterval == 0`.
- Pop-ups, 60-90 s, seeded per server: balloon pop, runaway piglet chase, giant vegetable pull, meteor shards, colour-match dance, lost tourist. All work with 1 player and scale to 6.
- The Party meter fires by play, not clock, so an active server gets about one extra peak per 12 min.
- HUD: one "Next up" chip with the next two items and a Go button, replacing separate event toasts.

## 4. Cross-system links worth making
- Contests theme = Design Week theme = Build Challenge theme each week. One theme, three crafts, one sticker page.
- Tourist requests ask for dishes (Kitchen), fish, exhibits, trained monsters. Happy regulars bring merchant clues and bounty tips.
- Crown and contest winners lead the parade; parades pass every plot, giving likes and tourist mood.
- Bond tiers unlock runway tricks; accessories and decor drop as contest circuit and Hospitality rewards.
- Club level feeds from skill level-ups of members. Clubhouse shelf shows members' completed sticker pages.
- Sticker duplicates go through Trade escrow, Gifts and the Wanted board. No separate trade code.
- Hype: feed from contests, hosting, pop-ups, stroke-petting and synced dance. Exclude trade, market, gifts and likes: alts can farm them. Frenzy near others adds to the Party meter.
- Spectacle: presets needed here are contest win, trade done, stall sold, club boss fall, parade start, tier 4 broadcast.
- Skills: add Showmanship, Hospitality and Building. No Trading skill.

## 5. Merge, cut or hide
- Merge Album into the sticker book; Guestbook into a Hospitality screen with Appeal.
- Merge Trade, Market and Trading Hub under one "Trade" door with three tabs. Keep the systems apart.
- Merge Friends, Visits and Gifts into one "Friends" screen: visit first, then gift, then invite.
- Hide the Club Wars tab until wars are open; hide the Trading Hub portal until booths exist.
- Cut 8 of 11 boards from the screen (3 featured, rest in Legends).
- Cut the numbered contest prize paragraph (U\Contests:382-402); show icons.
- Hide the VIP Balcony selling line until the deck has something to do.
- Replace the separate Showtime, weather, merchant and Stampede notices with the "Next up" chip.

### Critical Files for Implementation
- C:\Users\sim\Documents\monster ranch\.claude\worktrees\mania\monster-ranch-idle\src\server\Systems\Contests\init.luau
- C:\Users\sim\Documents\monster ranch\.claude\worktrees\mania\monster-ranch-idle\src\server\Systems\Clubs\init.luau
- C:\Users\sim\Documents\monster ranch\.claude\worktrees\mania\monster-ranch-idle\src\server\Kernel\Adapters.luau
- C:\Users\sim\Documents\monster ranch\.claude\worktrees\mania\monster-ranch-idle\src\server\Systems\Weather\init.luau
- C:\Users\sim\Documents\monster ranch\.claude\worktrees\mania\monster-ranch-idle\src\shared\Kernel\Api.luau
