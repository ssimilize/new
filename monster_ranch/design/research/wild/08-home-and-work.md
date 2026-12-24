# A home full of working creatures: why it holds people, and how to build it for one thumb

Research note, 24 December 2026. It feeds one decision: the ranch of the open-world creature game (players 8 to 15).

## Summary

The pull comes from watching creatures you chose do visible work, in short chains whose weak link you can see and fix, in a place
you shaped, which has something waiting when you come back. For our audience it has to be kind (nothing is ever lost for being
away), shallow in numbers (10 resources, chains of at most 3 steps) and built with stamps, drags and undo, not precise placement.
"Hundreds of hours" will not come from the production line itself (it wears thin); it comes from new creatures, decorating,
orders and other people. Confidence: fairly high on the structure, low on every number, which is a starting value to playtest.

## How to read the marks

- **[D]** documented: official documentation, patch notes, store listing, official or long-standing game wiki, or a developer's own words.
- **[C]** community or press report (guides, reviews, fan wikis, news).
- **[I]** my own inference or design proposal. **[U]** unverified.
- **(s)** seen only in a search-result summary; the page itself was not opened. Treat as a lead.

Already covered elsewhere and not repeated: Shipyard report 04 (memory, engine limits, DataStore limits), report 05 (market,
discovery signals, saturation of steal-and-collect). `yard docs` prints their paths.

## 1. What makes it satisfying

| Part | Evidence | What it asks of us |
|---|---|---|
| **Seeing work happen** | Factorio's developer: watching the mining animation and particles makes waiting hurt less [D, FFF 106]. A Palworld review singles out the noises Pals make while mining, logging and farming as the most satisfying part of the base [C, Game8, s] | Every job has its own animation, sound and object that moves. Never a progress bar alone |
| **Creatures you are attached to** | Cult of the Lamb's team: "we just found we like looking after the followers", though the game invites cruelty [D, Game Rant, 9 Sep 2021]. Palworld 1.0 added distinct animations and behaviours to "more distinct personalities" at the base [D, patch 9 Jul 2026] | Each worker has a name, a favourite job, a favourite treat and idle habits |
| **Short chains** | Hay Day turns crops and animal goods into goods in buildings, some using other buildings' goods, then fills orders [D, Wikipedia]. Its product lead: "extremely logical and thus easy to understand" [D, same] | 2 to 3 steps, each readable from the picture alone |
| **A bottleneck you can see and fix** | Factorio puts a warning icon on the machine itself until the problem changes [D, wiki Alerts]. Satisfactory lights: yellow = no input or output full, red = not working [C, wiki mirror, s]. Palworld 1.0 added an alert when no Pal can do a facility's work [D] | Piles that grow and shrink; a bubble with the missing item over a starved station |
| **Ownership** | People value what they assembled more than the same thing ready-made, but only when they finish it successfully; the effect vanished when the work failed or was destroyed (Norton, Mochon, Ariely 2012, adults) [D, paper, s] | Building must be easy to finish and nothing built is ever destroyed |
| **A reason to come back** | Grow a Garden's crops keep growing while the player is offline [C, Wikipedia]; record 21.3M concurrent, June 2025 [C] | A visible delivery on return |
| **Showing off** | Animal Crossing lets people tour a copy of your island while you are away [D, Nintendo support, s]; Hay Day has 30-player neighbourhoods [D, App Store] | The home is visitable even when the owner is offline |
| **Progressive relief** | Cult of the Lamb players complain of food and chore micromanagement; unlockable janitors and cooks reduce it [C, Steam, s]. Dragon Quest Builders 2 villagers build from your blueprint once materials are stocked [C, Nintendo Life 2019, s] | Each home level takes a chore away as it adds a new choice |

**Where it runs out.** VGC's Palworld 1.0 review (29 Jul 2026, 3/5) calls the endgame "a detailed, multi-layered version of
Cookie Clicker" whose satisfaction "doesn't last" [C]. Pocketpair is still patching worker management: 1.1 (14 Dec 2026) added
saved worker groups swapped all at once, and shows each Pal's suitabilities when assigning [D].

**Palworld as the reference.** Worker count grows with base level (level objectives deploy 1, 4, 8, 12 at levels 1, 4, 8, 12)
[D, wiki]. Jobs are "work suitabilities", now up to level 10 [D, 1.0]. Sanity falls with work, hunger and no bed, leading to
injury and depression [D, wiki, 17 Oct 2026]. Raids come in waves scaled to worker level and can be bought off [D, 1.0]; the wiki
says they can be switched off in world settings and still run with no player present [C, wiki]. Belts: not checked.

## 2. Creatures as workers without cruelty

- **What good games do.** Pokopia gives each Pokémon up to two specialties, some automatic (Gather, Litter), and a comfort level
  raised by a matching habitat, a house, gifts, talk and the specific wish it voices; it falls if disliked things are placed
  nearby [D, Serebii, 2026]. Stardew: petting and feeding raise friendship, which raises product quality [D, wiki, s]; three Junimos
  walk out of a hut each morning and carry in ripe crops [D, wiki, s]. Oxygen Not Included gives each worker traits and its own
  stress reaction [D, wiki, s].
- **The counter-example.** Press called Palworld's base a sweatshop or labour camp [C, GameSpot, Laptop Mag, s].
- **Our rule [I].** Care adds, neglect never subtracts. Work speed is 100% at worst and up to 150% when happy. No sickness, no
  starving, no running away, no death. Sleep is a cosy scene, not a meter to manage. Creatures volunteer: they trot to the job they
  like, take play breaks, and a disliked job is simply not offered a bonus.
- **What makes one creature matter [I].** (1) a favourite job (faster), (2) a second skill, (3) a favourite treat (a few hours of
  bonus), (4) a best friend (two working side by side get a bonus and play together), (5) a visible trait ("sings while sawing").
  Friendship levels 1 to 5 unlock a trick, an outfit slot and a gift it makes for you.

## 3. Building on a phone

### Evidence
- NN/g (8 Jul 2018): at least 2 x 2 cm targets for young children against 1 x 1 cm for adults; dragging to an exact spot is hard
  under 9, so offer tap as well; 9 to 12 have good fine motor skill but partial coordination, so avoid heavy two-hand tasks [D].
- NN/g (13 Jan 2019): children try a few quick fixes, then leave; they skip long instructions, seen on Roblox too [D].
- Roblox: the default controls take the bottom-left and bottom-right corners; keep your buttons out of them and near the thumbs
  [D, create.roblox.com, position and size]. Roblox also cites a 9 x 9 mm minimum touch zone [D, UI tutorial, s].
- Roblox developers report the classic placement bugs: tapping the Place button also moves the ghost; the ghost sits under the
  finger; similar Confirm and Cancel buttons get mis-tapped [C, DevForum threads, s].
- Good patterns elsewhere: Clash of Clans "Select Row" moves a whole wall line [C, wiki, s]; Satisfactory "zoop" places up to 10
  tiles in one direction [D, wiki, s] and dismantling refunds 100% [D, wiki, s]; Township and Hay Day harvest many fields in one
  drag [C, s]; Bloxburg has undo with full refund and a draggable wall tool, though its shortcuts are PC-only [C, fan wiki, s];
  Dragon Quest Builders 2 has helpers build your blueprint [C, s].

### Rules [I]
1. A square grid with snap, 90-degree turns. No free placement for anything that works.
2. A separate build mode: camera tips to a high three-quarter view; one finger pans, pinch zooms, two buttons turn the view.
3. Tap a card: the ghost appears at screen centre, not under the finger. Drag it, then a big tick, cross or turn button. A touch on
   UI never reaches the world.
4. Fences, paths and fields are drawn with one drag (cap about 10 tiles, cost shown live). Hold a piece to pick up its whole row.
5. Rooms and sheds are whole stamps (kits), never wall by wall.
6. "Place another" keeps the tool armed. "Copy this" from a long press.
7. Undo button (last 10 steps). Moving is free. Removing returns everything, into an inventory, never deleted.
8. Creatures carry the materials and build the blueprint. The child places; the friends do the labour.
9. A red ghost always says why with an icon (blocked, too far, need 3 planks: tap to see where planks come from).
10. No two-finger gesture is required for anything except zoom, and zoom also has buttons.
11. Targets at least 1 cm, tick and primary cards near 2 cm, none in the bottom corners.

Tap budget [I]: a machine = 4 taps (Build, card, spot, tick). A fence line = 3 taps and 1 drag. Moving = hold, drag, tick.

## 4. Production design

- **Size [I]** (no study found for this age): 10 resources, 4 raw, chains of 2 to 3 steps, one new resource per home level or so,
  first delivery within 60 seconds, first chain within the first session.
- **Sinks [I]:** home levels and land; decor; treats and growth food for creatures; befriending baskets (the way back into the
  open world); an order board (Hay Day's truck orders and boat crates are the model [D, Wikipedia]); a shared neighbourhood
  project (Hay Day ran a communal tree event [C, fan wiki, s]). Prefer sinks players want over upkeep taxes. Roblox's economy
  dashboard expects sources minus sinks to stay near zero [D, creator-docs economy events, s].
- **Price flooding:** Slime Rancher's plort price drops as you sell more of one type [C, wiki, s]. Useful for an order board:
  varied orders pay more, without punishing [I].
- **Offline, how others limit it:** Clash mines stop when full until collected [C, fan wiki, s]. Hay Day crops never die [D, App
  Store]. Guides say Steal a Brainrot earns about 50% offline [C, s, unconfirmed]. Grow a Garden keeps growing [C].
- **Against the 20-hour chore wall [I]:** collect-all; the Carrier removes hauling; saved work teams (as Palworld 1.1 added [D]);
  orders can be binned; new regions bring creatures with new skills that change the best layout; decor and collection become the
  endgame; nothing expires. Storage complaints are common in Hay Day [C, s], so never let a full store block play.
- **Session shape:** Roblox's discovery signals count play days and playtime capped at 60 minutes per user per day [D, report 05].
  Hundreds of hours means months of short visits, not marathons: design for two or three 5-minute ranch check-ins around
  adventuring [I].

## 5. Why others visit

- **Published numbers.** Roblox: co-play sessions are typically 1.9 times longer than solo (Q2 2024 data, posted 23 Apr 2025) [D];
  over 3 billion hours a month are spent playing with friends (Dec 2026 replay) [D, s]; "intentional co-play days" is a listed
  discovery signal [D, report 05]. Grow a Garden gives +10% sale value per friend in the server [C, fan wiki, s]. **None of these
  measures what visiting a home does to retention.**
- **Cooperate, do not rank.** Hay Day's design lead (GDC 2025) said the competitive Derby split players, the non-competitive group
  being much larger, and that moving it toward collaboration worked better [C, mobilegamer.biz, 20 Mar 2025].
- **Raids.** Stealing what is on display (Steal a Brainrot: lock your base or be robbed [C, s]) is saturated and short-lived
  [D/C, report 05], and punishes the absent. Grow a Garden 2 added night raids and fell about 66% from its peak [C, report 05;
  no causal link shown]. Cooperative camp survival does well: 99 Nights in the Forest, whose developers cite banding together to
  protect each other [D, DevForum spotlight].
- **Platform limits.** Any text a player types that others see, including stored text such as creature names, must be filtered
  [D, creator-docs text filtering]. Chat needs an age check [D, Roblox newsroom, Jan 2026], so visits must work with no chat:
  emotes and stickers. Trading items bought with currency or Robux must respect `PolicyService.IsPaidItemTradingAllowed`
  [D, creator-docs PolicyService].
- **Offline homes [I].** Visit a read-only copy built from the saved layout; a visitor's help is stored as a gift that the owner
  opens on return. Pokopia's Cloud Islands likewise stay open without their maker [C, s].

## 6. Recommended design (all [I])

**Loop.** Adventure finds creatures and Stardust. Home turns friends into goods. Goods make the home bigger and make baskets and
treats that bring home more friends.

**Ten jobs**

| Job | Makes | Visible action | Type that likes it |
|---|---|---|---|
| Chopper | Logs | Bonks a tree, logs roll | leaf, claw |
| Digger | Stone | Digs, rocks pop out | earth |
| Grower | Crops | Plants, waters, the field rises | water, leaf |
| Groomer | Fluff | Brushes a friend who purrs (shed fluff, never shearing) | gentle |
| Sawyer | Planks | Saws to a beat, planks stack | claw, metal |
| Firekeeper | Bricks | Breathes on the kiln, warms the beds | fire |
| Cook | Meals, baskets | Tosses the pan, tastes, packs | any with "tasty" trait |
| Weaver | Cloth | Loom threads fill in colour | silk, air |
| Carrier | moves it all | Runs with a teetering load | fast, flying |
| Cheerer | +speed nearby | Plays music, greets visitors | sound, fairy |

**Ten resources:** Logs, Stone, Crops, Fluff, Planks, Bricks, Meals, Cloth, Picnic Basket, Stardust (adventure only).

```
tree        -> Chopper    -> LOGS   -> Sawyer     -> PLANKS ----\
rock        -> Digger     -> STONE  -> Firekeeper -> BRICKS -----+--> home levels, rooms, shared project
woolly pals -> Groomer    -> FLUFF  -> Weaver     -> CLOTH -----/    beds, decor, orders
field       -> Grower     -> CROPS  -> Cook       -> MEALS --------> creature growth and treats, orders
                                       MEALS + CLOTH -> Cook -> PICNIC BASKET -> befriend wild creatures
open world  -> you        -> STARDUST -> rare buildings and each home level from 4 up
           Carrier links every arrow.  Cheerer speeds whatever stands near.
```

**Home levels** (workers shown at home; extra creatures nap or play in the meadow)

| Level | Opens | Workers | Storehouse holds |
|---|---|---|---|
| 1 Camp | Chopper, Grower, beds | 2 | 2 h |
| 2 | Digger, Carrier | 3 | 2 h |
| 3 | Sawyer, Cook: first chains | 4 | 4 h |
| 4 | order board, friend visits | 5 | 4 h |
| 5 | Groomer, Weaver | 6 | 6 h |
| 6 | Firekeeper, Cheerer | 7 | 6 h |
| 7 | picnic baskets, trade stall | 8 | 8 h |
| 8 | second themed plot, work teams | 9 | 8 h |
| 9 | stampede events, showcase | 10 | 10 h |
| 10 | landmark build; endless decor ranks | 12 | 12 h |

**Offline rule.** Creatures keep working at full speed until the storehouse is full (capacity is written in hours, so a child
understands it). Nothing spoils, gets hungry, gets sad, gets stolen or is raided. Processors only use what exists. On return the
creatures run up carrying bundles and one tap collects all. Computed from timestamps by a pure function, testable headless.

**Five reasons to visit**
1. **Lend a paw:** water, cheer or fill one crate; both players get a gift. A few a day, never required.
2. **Trade stall:** buy and sell goods for game coins (no creatures at first), with fixed price bands.
3. **Play date:** your creature meets theirs, gains friendship and can learn a recipe or trick you do not have.
4. **Stampede:** wild creatures charge a ranch at a time the owner picks; friends and workers shoo them off in waves. Nothing is
   ever lost; everyone who helps earns a reward and sometimes a new friend.
5. **Tour and stickers:** a guest book of stickers, a "copy this decoration" button and a weekly theme where every entry is
   rewarded and no one is ranked last. Add a neighbourhood build (a giant tree) once neighbourhoods exist.

**Engine guard.** At most about 12 animated workers per ranch; animate only the ranches near the camera; no Humanoids (report 04,
rule 29); creatures walk on the build grid rather than free pathfinding, and pop to their station if blocked. Detailed pet meshes
must be measured against report 04's low-end budgets before the worker cap is fixed.

## 7. The five mistakes that make children give up

1. **Precision building** (tiny targets, exact drags, wall by wall). [D, NN/g] + [I]
2. **The wrong thing happens on a tap** (UI touch moves the piece, no confirm step). [C, DevForum]
3. **Mistakes that cost something** (no undo, partial refund, cannot move). [I]; supported by the failed-labour result [D, 2012]
4. **Workers that silently stop** (stuck, lost, no reason shown). Palworld fought stuck Pals across many patches, including 1.0 and
   1.1 [D]
5. **Coming back to punishment or chores** (sick, starving, full bags, ten things to tap). [C, Cult of the Lamb, Hay Day] + [I]

Close sixth: walls of instruction text, which children skip [D, NN/g].

## What would change the recommendation

- Playtests where 8 to 9 year olds cannot finish a fence line: drop drag tools for tap-to-fill.
- Level-3 players not returning next day: the delivery is too small or too slow; shorten the first storehouse to 1 hour.
- Players never touching the chain after level 6: add order variety before adding resources.
- Low-end memory over budget with 12 detailed creatures: cap visible workers lower, keep the rest as portraits.

## Not found or not confirmed

- Any measured effect of home visiting, guest books or votes on retention.
- A study of how many resources or chain steps suit ages 8 to 15.
- A developer's own account of why Palworld's or Stardew's base satisfies (reviews only).
- Current mobile build controls of Bloxburg, Theme Park Tycoon 2 and Lumber Tycoon 2; Palworld's mobile builds (announced, not
  tested in any detail).
- Offline rules for My Restaurant, Township, Islands, Bee Swarm and Fallout Shelter (sources absent or conflicting).
- My Time at Portia, RimWorld and Viva Piñata in any depth; Viva Piñata's residents arrive when the garden meets their
  conditions and breed after a romance dance [C, Wikipedia, s], a good model for "build it and they come".

## Sources

Dates are publication dates where the page showed one; all were read on 24 December 2026.

- Palworld 1.0 changelog, 9 Jul 2026 https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/1837955055355658
- Palworld 1.1 "Side by Side", 14 Dec 2026 https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/1851729137131696
- Palworld wiki: https://palworld.wiki.gg/wiki/Sanity (17 Oct 2026), https://palworld.wiki.gg/wiki/Base, https://palworld.wiki.gg/wiki/Base_Raids
- VGC Palworld 1.0 review, 29 Jul 2026 https://videogameschronicle.com/review/palworld-10-review
- Game8 Palworld review (s) https://game8.co/articles/reviews/palworld-review
- Palworld labour criticism (s) https://www.laptopmag.com/gaming/palworld-the-moral-quandary-of-slave-labor-and-sweatshops-with-cute-animal-sidekicks , https://gamespot.com/articles/palworld-is-refreshingly-comfortable-with-being-immoral/1100-6520478/
- Factorio: https://factorio.com/blog/post/fff-106 , https://wiki.factorio.com/Alerts
- Satisfactory (s): https://wiki.biligame.com/satisfactory/Indicator_Light , https://satisfactory.wiki.gg/wiki/Construction_Tool , https://satisfactory.wiki.gg/wiki/Dismantle
- Cult of the Lamb, 9 Sep 2021 https://gamerant.com/cult-of-the-lamb-interview-massive-monster-inspirations-pandemic-design/ ; chores (s) https://steamcommunity.com/app/1313140/negativereviews/
- Dragon Quest Builders 2 (s) https://www.nintendolife.com/reviews/nintendo-switch/dragon_quest_builders_2
- Pokopia, 2026: https://www.serebii.net/pokemonpokopia/specialty.shtml , https://www.serebii.net/pokemonpokopia/environmentlevel.shtml , Cloud Islands (s) https://nintendolife.com/guides/pokemon-pokopia-multiplayer-guide-how-to-play-with-friends
- Stardew (s): https://stardewvalleywiki.com/Animals , https://stardewvalleywiki.com/Junimo_Hut
- Oxygen Not Included (s) https://oxygennotincluded.wiki.gg/wiki/Stress
- Slime Rancher plort market (s) https://gamerjournalist.com/how-the-plort-market-and-exchange-works-in-slime-rancher
- Viva Piñata (s) https://en.wikipedia.org/wiki/Viva_Pi%C3%B1ata_(video_game)
- IKEA effect, 2012 (s) https://dash.harvard.edu/handle/1/12136084
- Hay Day: https://en.wikipedia.org/wiki/Hay_Day , https://apps.apple.com/us/app/hay-day/id506627515 , communal tree (s) https://hayday.fandom.com/wiki/Neighborhood_Nurture_Event , Derby talk, 20 Mar 2025 https://mobilegamer.biz/gdc-2025-diablo-immortals-shock-success-hay-days-bumpy-derby-launch-andis-candy-crush-saga-is-the-worlds-biggest-esport/
- Hay Day storage and field gestures (s) https://www.pocketgamer.com/hay-day/hay-day-getting-started-tips-hints , https://playrix.helpshift.com/hc/en/3-township/faq/6589-planting-and-harvesting-1624983059
- Clash of Clans (s): https://clashofclans.fandom.com/wiki/Gold_Mine/Builder_Base , https://clashofclans.fandom.com/wiki/Wall
- Grow a Garden (s): https://en.wikipedia.org/wiki/Grow_a_Garden , https://growagarden.fandom.com/wiki/Tips
- Steal a Brainrot (s) https://allthings.how/steal-a-brainrot-roblox-efficient-stealing-events-and-rebirths
- Animal Crossing Dream visits (s) https://en-americas-support.nintendo.com/app/answers/detail/a_id/50094/
- Bloxburg build mode (s) https://welcome-to-bloxburg.fandom.com/wiki/Build_Mode
- NN/g: https://www.nngroup.com/articles/children-ux-physical-development/ (2018), https://nngroup.com/articles/childrens-websites-usability-issues (2019)
- Roblox docs: https://create.roblox.com/docs/ui/position-and-size , https://create.roblox.com/docs/tutorials/curriculums/user-interface-design/choose-an-art-style (s), https://github.com/Roblox/creator-docs/blob/main/content/en-us/ui/text-filtering.md , https://github.com/Roblox/creator-docs/blob/main/content/en-us/reference/engine/classes/PolicyService.yaml , https://github.com/Roblox/creator-docs/blob/main/content/en-us/production/analytics/economy-events.md
- Roblox DevForum placement threads (s): https://devforum.roblox.com/t/how-should-i-make-build-controls-for-mobile-and-console-devices/3301082 , https://devforum.roblox.com/t/how-do-i-make-placement-rotation-work-for-mobile/3770295 , https://devforum.roblox.com/t/an-interior-building-system-guide/759289
- Roblox co-play: https://devforum.roblox.com/t/announcing-the-new-friend-referral-system-for-your-experiences/3623795 (23 Apr 2025), https://about.roblox.com/newsroom/2026/12/the-2026-roblox-replay-what-players-searched-wore-and-watched-and-what-comes-next
- Roblox age checks, Jan 2026 https://about.roblox.com/newsroom/2026/01/roblox-age-checks-required-to-chat
- 99 Nights developer spotlight https://devforum.roblox.com/t/creator-spotlight-the-story-behind-99-nights-in-the-forest/4036940
