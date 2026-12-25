# Saves: does what she owns survive a hundred days and every update?

24 Dec 2026, by reading; the worst findings proved by specs. Nothing in the game was changed.

**Answer.** A hundred days: yes. An ordinary update that only adds: yes, with two traps (4 and 5). An update that takes something out, or a server that dies in the wrong second: not always.
The save grows to about 0.35 MB of 4 MB, and no list in it grows without end. All sections of one player are one value and are written together, so two sections of one player never drift apart.

## How large it is

Characters of JSON, measured in `core/tests/SaveLong.spec.luau` (`SAVE_SIZES=1`): a filled save, through JSON and back, the whole open world started with it, 95 seconds, left, compared.
Two hours a day are 2, 14, 60 and 200 hours. Pages and steps of the home follow SIM.md (regular: 100 pages at 21 h, 200 at 74 h, all 324 at 132 h; step 10 at 52 h). How many friends, memories and clothes: my estimates, on the high side (15, 75, 210, 400 friends).
`full` = I filled it as if everything were done from the first day, so early days are smaller than shown.

| Section | v | Shape | Grows by | Day 1 | 7 | 30 | 100 | Old entries go? |
|---|---|---|---|---|---|---|---|---|
| **Friends** | 2 | monsters {m n = line, stuff, coat, hat, name, way, at, start, memories}, team list, trust, book (bits), wardrobe, under, lost, wise | friends (400 at most), 36 memories each | 6,591 | 30,010 | 105,562 | 271,254 | only by a swap |
| **Home** | 1 | pieces {p n = recipe, x, z, turn, size, by}, cases (lists), moods, guests, invited, mail, likes, posted, tucks | pieces (300), suitcases (20), 3 moods | 2,460 | 9,311 | 27,779 | 37,627 | mail 12, invited 50, posted daily |
| Tasks | 1 | done, tries, ponds, flags by place | places | 1,953 | 1,953 | 8,433 | 8,433 | no need, bounded |
| Nests | 2 | eggs {e n}, lived by pair, jars | eggs, pairs of friends | 634 | 2,119 | 4,101 | 6,679 | pairs go with the friend; gifts of eggs have no limit |
| HeroStudio | 1 | looks (8 codes), owned, fresh, bag, hands, given | 224 clothes | 551 | 1,769 | 4,508 | 6,074 | given daily |
| Folk | 1 | beaten, met, sack, swaps list, cup, row | 27 champions | 640 | 1,540 | 4,639 | 4,639 | swaps 20, names off after a day |
| Night | 1 | set, laughs, homes by user, wall list | homes (200), wall (12) | 161 | 479 | 4,316 | 4,316 | yes, both |
| Chain (full) | 1 | best, played by recipe | kinds of things | 3,021 | 3,021 | 3,021 | 3,021 | bounded |
| Hud | 1 | hides by user, grown | hidden people | 103 | 103 | 2,528 | 2,528 | 100, the oldest goes |
| Caps | 1 | woken, been, up, sun, day | 62 firsts | 425 | 425 | 1,583 | 1,645 | bounded |
| Chords (full) | 1 | open, met, guest | 30 ways | 956 | 956 | 956 | 956 | bounded |
| Wild (full) | 1 | marks (3), rests, bowl, gate, met, woke, brought | ways, met today | 668 | 668 | 668 | 668 | met each game day |
| Odd (full) | 1 | capped, pictures, photo, lamp, evenings | ways, lands | 616 | 616 | 616 | 616 | bounded |
| Hills (full) | 1 | helped, friends, owed (3), egg, wonders, art (6), hung | hills | 451 | 451 | 451 | 451 | bounded |
| Clouds (full) | 1 | made, paid, used, thanks | 10 coats, 9 lands | 416 | 416 | 426 | 436 | bounded |
| Bag | 1 | six shelves {id = n} | ids | 371 | 371 | 371 | 371 | zeros go |
| Story (full) | 1 | sewn, silver (bits), prints, seen, lands, enough | 9 lands | 354 | 354 | 354 | 354 | bounded |
| Big | 1 | grants, mine | 19 reasons | 30 | 30 | 306 | 306 | bounded |
| Ring | 1 | habit (68 numbers), fights, ties, duels, tricks | 9 tricks | 243 | 243 | 243 | 243 | duels daily |
| Dreams | 1 | depth, seen, paid, week, sewed | places | 191 | 191 | 191 | 191 | paid daily |
| Walk, Land, Plush, Stowaway, Jelly, Hold, Toon, Leap, Dew, Dusk, Settings | 1 | a few numbers each | lands | 638 | 638 | 638 | 638 | bounded or daily |
| Work, Village | 2, 1 | places, crate, line, medals; asks, thanks, past (9), owed | nearly empty here; by the shape 1 to 3 KB in use | 168 | 168 | 168 | 168 | medals of friends who left stay |
| `_meta` | - | created, lastSeen, joins, playSeconds, versions | systems | 418 | 418 | 418 | 418 | - |
| **All** | | | | **22,059** | **56,250** | **172,276** | **352,032** | |

Every one of 400 friends with all 36 memories would add about 170,000: roughly half a megabyte, the most I can see (calculated, not measured).
No section at all: Crumbs, Mount, Powers, Hero, Things.

## Findings

Each followed twice in the code. "Proved" = a spec shows it; the others are from reading alone.

### Loses something

**1. A swap or gift is two saves; a server that dies between them loses the friend or doubles it.** Owner: friends, folk. Proved for `Friends:Move` (SaveLong, "A swap").
- `systems/friends/src/server/init.luau:686-687`, `systems/folk/src/server/Swaps.luau:252` and `:398`.
- How: `_kept` saves both players *before* the move. After it each key is asked for on its own. If the giver's save goes through and the taker's never does, the friend is in neither save; the other way round it is in both. A failed second save alone is tried again at the next autosave; it needs the server to die in that gap too.
- Fix: write the same receipt (id of the swap, the whole friend, for whom) into both saves with the move and let the next join of either finish or drop it.

**2. One value JSON cannot say stops the save of all sections.** Owner: core. Proved for NaN (SaveLong, "One bad value"), with a store that refuses it as I expect Roblox to.
- `core/server/Data.luau:141`: `old.data = data` is written unchecked. No guard against NaN, infinity, a table with numbers and names as keys, holes, Vector3 or the like, tables in themselves, bad text, or 4 MB.
- How: every write of that player fails, the last one too; everything since the last good save is gone, in every section. She sees a notice after two missed autosaves. Holes and mixed keys need not fail; they may come back changed.
- Today **I found no writer that puts such a value into a save**, and the validator keeps it out of what clients send. A fresh save of all systems and the four filled ones have none. The mock store lets NaN and mixed tables pass (`scripts/runtime/MockAdapters.luau:9`), so no spec would notice the first one.
- Fix: check each section before the write, warn with its path, and write the last good copy of that one section; the same check in the mock store.

**3. A thing put into somebody's letterbox is two saves as well.** Owner: home. Read only.
- `systems/home/src/server/init.luau:1101-1105`. Same gap as 1: the thing is in neither save or in both.
- Fix: the same receipt.

### Breaks later: updates that add

**4. The patch of a land has 32 pieces, and 32 is the limit.** Owner: story, content.
- `content/Hearts.luau:49-53, 59, 64`: a piece is bit `2 ^ (index - 1)`. The list has exactly 32 rows. I tried the arithmetic: the 33rd bit is never kept and never found.
- How: with one more row, that piece counts as new every time it is sewn and is announced every time, and never stays.
- Fix: refuse to start with more than 32 rows, and begin a second number for the next ones.

**5. Order is meaning: a coat or a piece of a patch put into the middle changes old saves without a word.** Owner: friends, story, content.
- `systems/friends/src/server/init.luau:378`, `content/Hearts.luau:52`. The book and the patches keep bits by place in the list. A new coat before "frost" turns every frost page into the new one; "six holes" made seven moves every piece behind it.
- Fix: give each row a fixed `bit` of its own in the content file, and a spec that holds today's numbers.

### Breaks later: updates that take out or rename

**6. A removed coat makes friends out of nothing.** Owner: nests, friends. Proved (save_nests: three taps, three friends, the egg still there).
- `systems/nests/src/server/init.luau:387`, `systems/friends/src/server/init.luau:275` and `:307`. `Friends:Join` puts the friend into the save, then stumbles over the coat; `Nests.Open` never reaches the line that removes the egg.
- `sort` (`nests/init.luau:882`) sets eggs of unknown families aside, but does not look at coats or ways. A removed way stops `Join` at its first lines (`friends/init.luau:269`): that egg never opens.
- Fix: check coat and way in `Join` before anything is written, and let `sort` turn unknown ones into none.

**7. A removed thing in a suitcase takes the rest of the case with it.** Owner: home. Proved (save_home).
- `systems/home/src/server/init.luau:594, 635-645`. `unpack` empties the case first and then puts piece after piece; at the unknown one it throws, and that one and all behind it are gone. If the unknown one is the first, the case can never be opened and keeps one of 20 places.
- On the ranch itself an unknown thing stays in the save unseen, which is right.
- Fix: unpack what is known and leave the unknown in the case.

**8. A removed wish stops the wishes of other players on that server.** Owner: village. Proved (save_village; in a run of 70 seconds the job failed 70 times).
- `systems/village/src/shared/Fits.luau:384` indexes a row that is nil; called from `systems/village/src/server/init.luau:474`, once a second in one loop over all players (`:598-602`).
- How: her save holds the old wish; the loop ends at her, every second, for as long as she is there. Whoever comes after her in the list sees no wish and is not paid.
- Fix: when she joins, drop asks whose wish or family is unknown.

**9. The exchange student is lost when its family is taken out.** Owner: chords. The errors were seen in a run; the loss is from reading.
- `systems/chords/src/server/Exchange.luau:274-276`: `guest = false` is written first, then `Give` fails. The body also makes the step of Wild stumble when it appears.
- Fix: drop a guest of an unknown family when she joins and let her have another.

**10. Outfits: a new version of the code or more places.** Owner: hero_studio.
- `systems/hero_studio/src/shared/Look.luau:337`: a code of another VERSION reads as nothing, so raising it shows all saved outfits as the first one.
- `systems/hero_studio/src/shared/Config.luau:4`: missing keys are filled in, lists are not made longer. With LOOKS above 8, an old save keeps 8 places, and saving in the tenth leaves a hole at the ninth.
- Fix: keep a reader for each old version, and lengthen the list in a `Migrate`.

### Harmless

- **A thing in the bag that is not in the game any more** keeps a place in the pocket for ever (`systems/bag/src/server/init.luau:58`). Fix: count known ids only.
- **Counters that ask "is it another day?"** (`~= today`, for instance `systems/jelly/src/server/init.luau:75`, the lost egg in `systems/hills/src/server/init.luau`) pay once more if she changes to a server whose clock is still before midnight. Seconds a day, small sums. Fix: `today > day`.
- **Medals of friends who were given away** stay in Work: a few characters each.
- **A friend from a swap whose coat was removed** never gets its page; one warning, nothing else.

## Checked and in order

- **Ids that are gone.** I put an unknown id into 42 places of a save, one at a time, and ran the whole open world for 70 seconds. Trouble came from findings 8 and 9 and the friend from a swap above. Three more warnings came from values I had made up in a wrong shape; they do not count. The eggs and suitcases do not show there because nobody opened them. Monsters of unknown families are laid aside and come back.
- **Versions.** Every section has its own number and may have a `Migrate`. A save from a newer server is not touched; a migration that fails leaves the stored save as it was. New keys with a default are filled in, also inside.
- **Numbers as keys, holes:** none in what the systems write; users are kept as `u<id>` or as text.
- **Text by players:** only names of friends, filtered, 24 letters. Display names in the mail are Roblox's.
- **Offline earnings:** when it was paid and what was paid are in the same write, so a crash cannot count twice. A clock that jumps back pays nothing.
- **Lights** in Big and Home, monsters in Hold and Friends: one write for each player. Things larger than they were made came back as large.

## The specs

| File | Shows |
|---|---|
| `core/tests/SaveLong.spec.luau` | days 1, 7, 30, 100 come back whole; findings 1 and 2 |
| `systems/home/tests/save_home.spec.luau` | finding 7 |
| `systems/nests/tests/save_nests.spec.luau` | finding 6 |
| `systems/village/tests/save_village.spec.luau` | finding 8 |

They are **green today on purpose**, so that nobody else's run turns red: a known fault passes as long as it is there and fails once it is mended, with the request to make it a plain case. `SAVE_FAULTS=1` runs them as plain cases; then exactly the five faults fail.

## Not covered

- The real store: what Roblox does with NaN, holes and mixed keys is what I know of it, not measured here.
- Whether every system still *plays* right with a full save: 95 seconds of standing still, no client, no phone.
- The 42 places were tried without playing them; a removed id may still trip an action I did not call.
- The size of Work and Village in full use.
