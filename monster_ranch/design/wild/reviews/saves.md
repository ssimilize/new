# Review `saves`: everything that is kept

Read, not run: every finding is followed through the code on both sides; what only the engine can show is marked "unproven". Worst first.

## 1. "I came back and the last minutes are gone": one failed save at the door is never tried again
`core/server/Data.luau:102-122`, `core/server/Kernel.luau:410-415`
**Why:** On leaving, `Data:Save(player, true)` makes one `UpdateAsync`; if it fails, it returns false, nobody looks at the answer, and `Data:Forget` throws the only copy away. A single failure costs up to 90 seconds (the last autosave). When the store is down for five minutes, everybody who leaves in that time loses all since the last save that worked, and nobody is told. The lock also stays, so the next join elsewhere waits three tries (about 9 s).
**Mend:** on release try about 6 times with growing pauses before `Forget`, and count these saves so that `Shutdown` waits for them. After two failed autosaves in a row, one quiet line to the player.
**Lane:** engine

## 2. "My swapped friend is there twice" or "neither of us has it": the two halves of a swap are written separately
`systems/friends/src/server/init.luau:555-556`, `systems/folk/src/server/Swaps.luau:332`, `core/server/Data.luau:95-97`, `core/server/Context.luau:211-219`
**Why:** `Friends:Move` changes both saves in one frame, but they go out as two independent `RequestSave`s, and a request made while that player's save is already running is dropped, not repeated: her half then waits up to 90 s for the autosave. If the server dies, or that player's save at the door fails (finding 1), the giver still has the friend in the store (twice), or the taker never gets it (gone for ever).
**Mend:** engine: remember a dropped request and save once more when the running one ends. Folk: refuse to shake while the last save of either of the two has failed. Two keys never become atomic, but the window shrinks from 90 s to about one.
**Lane:** engine (the dropped request), folk (the refusal)

## 3. "I beat the champion and his prize never came": no free place at home, and it is gone for ever
`systems/folk/src/server/init.luau:241-243`, `systems/home/src/server/init.luau:320-328`
**Why:** `crown` sets `mine.things[who] = true` first and ignores what `Home:Add` answers. It answers nil when there is no free ground within reach of the place (a full ranch). From then on he counts as paid and only gives jars; the result even says `prize = true`.
**Mend:** when `Home:Add` gives nil, `Bag:Add(player, "thing", champion.prize, 1, "champion")`; when that gives 0 too, leave `things[who]` unset, so that he owes it until next time.
**Lane:** folk

## 4. "The visitor gave me something and I have nothing": a full bag eats presents
`systems/home/src/server/init.luau:946-949`, `systems/village/src/server/init.luau:235` (called after `save.asks[name] = nil`, :244)
**Why:** The bag holds 12 things (more with a bigger home); `Bag:Add` then answers 0, and `guest.gift = false` follows all the same. In the village the wish is struck off first, then `pay` puts thing and seed into the same full bag.
**Mend:** home: `if Bag:Room(player, gift.kind) < 1 then ctx:Fail("Your bag is full.") end` before anything is taken. Village: what does not fit goes to `Home:Add`, or the wish stays until there is room.
**Lane:** home, folk (village)

## 5. The server closes and the last ones lose their evening: twenty saves, one after the other
`core/server/Kernel.luau:431-435`, `core/server/Adapters.luau:78-92`
**Why:** `Shutdown` calls `_onPlayerRemoving` for one player after another, and each waits for its `UpdateAsync` (0.3 to 1 s; up to 10 s more when the budget is empty). Twenty take 6 to 20 s on a good day; with a slow store the last ones are beyond the 30 s of `BindToClose`. If the engine also fires `PlayerRemoving` meanwhile, their saves run side by side, which helps (order unproven), but then all hooks run twice, `playSeconds` is added twice (:407) and folk puts the team on the shelf twice.
**Mend:** a flag `record.leaving` at the top of `_onPlayerRemoving` (second call returns); `Shutdown` spawns all of them and waits until no save is in flight, 25 s at most.
**Lane:** engine

## 6. "I came right back and it is a little earlier": rejoining the same server overtakes the save at the door
`core/server/Data.luau:57-63`, `core/server/Adapters.luau:80-88`
**Why:** `Load` accepts a lock with its own `JobId`, and nothing knows that a release save of the same user still waits for budget (up to 10 s). Then the old state is loaded, the late save writes the newer one and clears the lock, and the next autosave overwrites it with the older. Needs an empty budget and a quick return, so rare today; with the retries of finding 1 it becomes common if this is not mended with it.
**Mend:** a table of pending release saves by user id; `Load` waits until its entry is gone.
**Lane:** engine

## 7. A second big one with hiccups stands on the bridge, and the server collects them
`core/server/Kernel.luau:396-412`, `systems/story/src/server/init.luau:209-235`, `:442-446`
**Why:** While the last save is on its way (0.2 to 10 s) `record.ready` stays true, so `ctx:Players()` still names somebody whose hooks have all run. Story's half-second step then makes a new `foes[player]` and spawns the hiccuper with `only = her id` and no `life`: nobody removes it any more (Wild's own cleaning, `wild/init.luau:762-775`, ran before). It hits only who leaves before her first friend, which is most of the leavers: she meets two of them when she returns to this server, and each stays in Wild's 1,000 (`CEILING`), at which `Wild:Spawn` answers nil for everybody.
**Mend:** engine: `record.ready = false` right after the hooks and before `Data:Save` (`_beforeSave` does not need it). That mends all loops at once, also the village's `put` (`village/init.luau:303-319`), which can bring back `global.wishes` of somebody who has gone.
**Lane:** engine (story needs nothing then)

## 8. "I woke somebody kindly and it did not come along": the connection broke in the morning of the dream
`systems/dreams/src/server/init.luau:229-246`
**Why:** With `gone` the whole block is skipped, also `Hold:Offer(player, at.guest)`. The keepsake and the depth are kept, only the friend is lost, although the wish had come true.
**Mend:** in the other branch: `if gone and row.wished and at.guest then Friends:Join(...)`, as `Hold._over` does for somebody who leaves with a `hearts` one in her hands. Dreams leaves before Friends does, so the save is still open.
**Lane:** dreams

## 9. One old save stops everybody's eggs: a family that was taken out or renamed
`systems/nests/src/shared/Rules.luau:92` (loop: `nests/src/server/init.luau:799-812`), `systems/work/src/server/Day.luau:95`
**Why:** `Lines.ById[egg.line].rarity` errors inside the loop over all players, so the eggs of everyone behind her stop warming, silently, as long as she is there. `Day` does the same for a worker, so her work never comes back at joining. Friends keeps the row without looking (`friends/init.luau:701-719`). Nothing is wrong today; it breaks on the first day a line is removed.
**Mend:** at joining, Friends and Nests lay rows with an unknown line or stuff aside in the save (`lost = {}`), as Home already does with unknown recipes (`home/init.luau:1135`); `Day` skips them.
**Lane:** folk (nests), games (work), wild (friends)

## 10. A stranger's name and user id lie in my save for good
`systems/folk/src/server/Swaps.luau:267-281`
**Why:** `_note` stores `user` and `name` (display name) of the other one for the last 20 swaps. The id is needed for one day (`Config.BACK`), the name never: `Return` works with the id. After that it is another person's data in this profile, which a deletion request for that person does not find, and an old name after a rename.
**Mend:** do not store `name` (look it up by id while the row can still be given back); when `BACK` is over, set `user = nil` in the row.
**Lane:** folk

## 11. A new friend is gone without a word when 400 live with me
`systems/friends/src/server/init.luau:212-213`, `systems/hold/src/server/init.luau:120`, `systems/wild/src/server/init.luau:331`
**Why:** `Friends:Join` answers nil at `MOST = 400`. Eggs and sacks look at that and wait; Hold and `Wild:Give` do not: the way counts as used and rests two hours, the friend is nowhere. Far beyond the first evening.
**Mend:** `Hold:Offer` and `Wild:Give` ask `#Friends:List(player) < MOST` first and say "Your ranch is full of friends."; nothing is taken then.
**Lane:** wild (friends, wild), ring (hold)

## 12. "A new one tomorrow" comes at two different hours
`systems/hills/src/server/init.luau:301`, `systems/folk/src/server/Swaps.luau:258-260`, `systems/hero_studio/src/server/Show.luau:104`, `Parcels.luau:56`, `systems/home/src/server/init.luau:986`
**Why:** These five count days from midnight UTC (`ctx:Day()`, `// 86400`); dew, camps, cups, jelly, toon, hold and duels from 05:00 UTC (`Calendar.day`). Between 00:00 and 05:00 the lost egg of a Hollow is back while everything beside it is still yesterday, and the page shows one clock.
**Mend:** `Calendar.day(ctx:Now())` in all five. A stored midnight number costs or gives one day once, nothing more.
**Lane:** hills, folk, studio, home

## 13. Whoever leaves with a light lent out leaves her lights behind in everybody's state
`systems/big/src/server/init.luau:719-727`, `:340-343`, `:193-197`
**Why:** `Big.PlayerRemoving` clears `Global.hands["u<id>"]` first and only then settles her loans; `settle` calls `fit` and `show`, which write the row again, because `ctx:PlayerByUserId` still finds her. The row stays until the server closes and is in the snapshot of everyone who joins. On the screen nothing shows, since `Mount:Seen` does not know her: only growth, a few bytes each.
**Mend:** move the two lines that clear `hands` to the end of `PlayerRemoving`.
**Lane:** body

---

## Read and found sound
1. **Inside one player nothing can vanish or double:** one key holds all sections, and pocket and home, egg and friend, stars and shop, tailor, step and workplace take and give in one frame without a yield. Two servers: the second waits, then takes the lock; the old copy writes nothing more and is sent home.
2. **Loading:** six tries, then a kick, never an empty ranch over a full one; a newer save or a failed migration is left untouched; leaving while it loads gives the lock back. Every section of the open world has a version, Friends, Nests and Work a real way up. Hooks run backwards through the dependencies, so Home, Work, Hold and Dreams still find Friends and Big.
3. **Size after 100 hours (estimated, not measured):** Friends is the largest, 0.2 to 0.5 MB with 400 friends and all memories; Nests up to about 0.12 MB if every lost egg is kept; Home about 30 KB, at most about 0.5 MB with 20 packed suitcases; the rest have fixed keys or a limit (dew 40, swaps 20, marks 3). Far below 4 MB.
4. **Time:** offline work, seeds, eggs in bed, guests and the bowl of stone clamp a clock that runs backwards and do not depend on the order in which systems come back.
5. **The shelf of all servers:** rows hold family, stuff, coat and 68 numbers, no name, no id; every row is checked when it comes back; without a store somebody made up sits there. All servers ask in the same second at 05:00 UTC and nobody looks at the budget (`Camps.luau:76-96`), but what fails costs only the shared choice of the day. A random delay of up to a minute would be kind.
