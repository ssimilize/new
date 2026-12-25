# Faults in the heart of the game (independent review by reading, 24 December 2026)

Scope: big, mount, ring, wild, friends, hold, home, bag, work, walk. Nothing was mended.
Line numbers are from the evening of 24 December; others edit these files, so go by the function name.

- **PROVEN** = a spec fails because of it, headless, with the real systems on the mocks. Not seen in Studio.
- **READ** = the code was followed twice and no guard was found, but nothing was run.

Specs (each case states what should be true, so it fails until the fault is mended):

| Spec | Result now | Proves |
|---|---|---|
| `systems/friends/tests/bug_friends.spec.luau` | 0 passed, 3 failed | 1, 3, 4 |
| `systems/mount/tests/bug_mount.spec.luau` | 1 passed, 3 failed | 2, 5, 6 (the passing case is the control for 2) |

## 1. Everybody who works as a horse, house or hill is a kitten after each return. PROVEN. Loses something

- **Where:** `systems/work/src/server/Day.luau:306` `Day:Come` -> `:173` `Day:_rise`. Cause: `systems/friends/src/server/init.luau:803` `RegisterKind("m").Look`.
- **Story:** She makes the miller a house with the home's lights and leaves. Ten minutes later she comes back. Work lets its workers rise in its PlayerAdded. `Look` asks `ctx:PlayerByUserId`, which knows nobody until all PlayerAdded hooks are over, so `Big:SetSize` is refused. `_rise` then writes size 0 into the save. The miller makes only kitten works from now on, until she makes it large again by hand. Nothing tells her.
- **Not hit:** a place whose large work is already finished (`done >= 2`) is skipped at that moment.
- **Cause checked:** with `PlayerByUserId` patched in a scratch copy to know the joining player as well, the case passes.
- **Smallest fix:** Friends keeps its own table of owners from its PlayerAdded on, as Home does, and `Look` asks that.
- **Owner:** friends (or work: rise on `Kernel.PlayerReady`).

## 2. A new lead does not take over the size of the old one. PROVEN with a running clock. Looks broken

- **Where:** `systems/mount/src/server/init.luau:391` `refresh`: `last.t == ctx:Exact()`.
- **Story:** She rides as a house, opens the album and taps "Ride" on another friend. Friends has made the old lead small a moment before; Mount recognises that only when two readings of the clock are exactly equal. She sits on a kitten, her lights back in her hand. The same happens when the lead leaves the team (`Friends:Leave`).
- **Why no spec saw it:** the clock of the mocks stands still within a step. Live it is `workspace:GetServerTimeNow()`. My case lets the clock advance by a millionth of a second at each reading. That the live clock moves between two readings in one frame is my assumption, not measured in the engine.
- **Smallest fix:** accept a difference below 0.1 s, or let Friends hand the size over in its message.
- **Owner:** mount.

## 3. A worker taken along keeps its size on the home's lights. PROVEN. Wrong state

- **Where:** `systems/friends/src/server/init.luau:694` `Friends:Order`: `small()` is called for the former team only, not for newcomers.
- **Story:** Her miller works as a house. In the album she taps "Ride" on it. She now rides a house that costs her hand nothing, and the home stays three lights short.
- **Read, not run:** in a ring the size offered counts these lights as if they were in her hand; `fit()` would then pop the body about a second later.
- **Smallest fix:** in `Order`, make every newcomer small before `mine.team` changes, as `Day:Rest` and `Day:Show` do.
- **Owner:** friends.

## 4. A worker sent back works as a house without the lights of one. PROVEN. Wrong state

- **Where:** `Friends:Order` (as above); nobody calls `Day:_rise` for a worker that has just left the team.
- **Story:** The miller goes along as a kitten and is sent home by the album. Its place still says "house" and pays like one, but it stands there as a kitten and holds no light, so the home can spend them a second time.
- **Read, not run:** if it was larger than a kitten while it went along, `Day:Sized` (`Day.luau:486`) writes the place down to a kitten instead.
- **Smallest fix:** on `Friends.Team`, Work calls `_rise` for each place whose worker has just left the team.
- **Owner:** work.

## 5. A film monster runs back across a journey. PROVEN for the server. Looks broken

- **Where:** `systems/mount/src/server/init.luau:206` `Mount:Put` does not clear `here.past`; `:272` `rewound` believes any point of the last seconds. Client: `systems/mount/src/client/init.luau:793` `placed` does not clear `past`.
- **Story:** Riding a film monster she goes home by the button and presses jump again in the air within the next seconds. She is back where she was before the journey, and the server accepts it. In the spec: 1,500 studs away, one second later, the old point is accepted.
- **Read, not run:** the client half, that is, that her own screen really slides there.
- **Smallest fix:** clear both lists in `Put` and `placed` unless `why == "step"`.
- **Owner:** mount.

## 6. Whoever sits behind a friend can begin a fight and is carried away from it. PROVEN. Looks broken

- **Where:** `systems/ring/src/server/init.luau:1061` `Challenge` (and `Enter`, `Duel`) and `systems/mount/src/server/init.luau:142` `Mount:Take`: no question whether she is a passenger (`Mount:Behind`).
- **Story:** She sits on her brother's house and taps a wild one beside the way. The fight begins. He rides on, and her place is his place: six hundred studs away while she is still "in the ring".
- **Read, not run:** when her monster grows in the ring she is put down beside him, wherever he is; if it stays a kitten she ends the fight with him, far from the one she has won.
- **Smallest fix:** `Mount:Take` gets her off first, for every reason.
- **Owner:** mount (or ring: refuse).

## 7. The one in front begins a dream and takes the passenger along. READ. Looks broken

- **Where:** `systems/dreams/src/server/init.luau:315` `enter` -> `Mount:Take(player, "dream")`; neither gets passengers off.
- **Story:** A friend sits behind her when she falls asleep. The friend's place is hers, so the friend is moved to the dream's place in the sky without being in the dream: no world, no floor, no waking. How it looks on the friend's screen was not checked.
- **Smallest fix:** `Mount:Take` with "dream" gets everybody off who sits behind this player.
- **Owner:** mount or dreams.

## 8. A won fight pays nothing when the connection ends in the last seconds. READ. Loses something, rare

- **Where:** `systems/ring/src/server/init.luau:712` `leave(player, true)` from `Ring.PlayerRemoving`.
- **Story:** The last clash is won and the closing film runs. She closes the game, or the server closes. `leave` says nothing, so there are no stars and no heart. `Flee` knows this case ("whoever leaves then has won all the same"), leaving the game does not.
- **Smallest fix:** in `PlayerRemoving`, when `bout.phase == "over"`, settle the fight as won or lost before she is taken out.
- **Owner:** ring.

## 9. An answer after the beat has closed on a tie. READ. Small, rare

- **Where:** `systems/ring/src/server/Bout.luau:439` `Bout:_member` does not ask for `self.nose`.
- **Story:** On a beat that waits for her, her answer closes it early and it is a tie. A second tap within about 0.15 s is still accepted: the body changes, the clash does not.
- **Smallest fix:** `_member` refuses while `self.nose` is set.
- **Owner:** ring.

## 10. A name may land on somebody else's row. READ. Small, rare

- **Where:** `systems/friends/src/server/init.luau:732` `name`: `Text.Filter` waits for Roblox, and the monster is not looked up again afterwards.
- **Story:** She names a friend and it changes hands (a swap) while the filter is asked. The name is written onto the row she no longer has.
- **Smallest fix:** ask `Friends:Get` again after the filter.
- **Owner:** friends.

## To look at, not claimed as faults

- `systems/friends/src/client/init.luau:179` `look`: whether a friend somebody has set down is drawn seems to hang on how far its *owner* is from the camera (170 studs), while it may stand up to 260 studs from the owner (`Config.AWAY`). It could be missing though it stands beside me.
- `lets[...]` in the server of mount is never cleaned: a tiny leak.

## Looked at and found sound

- Big: settling, fitting, forgetting and leaving; the client's wish, send and count.
- Ring: over, leave, stop and stay; client begin, finish and watch; an event that never arrives; a fight begun on foot; changing one's own lead's size during a fight (refused).
- Hold server and client, bag server, walk server and client.
- Home: undo, letterbox, gate, waking, asking again after a lost answer.
- Work client: offers and fetching.

## What was read

**Completely:** `design/wild/CONTRACTS.md`; the server of big, mount, ring (with Bout), friends, hold, work (init, Day), wild (init, Notice), home, bag, walk (each its `init`); ring Rules and Config; the kernel (Context, Kernel, Net, Scheduler); the client `init` of big, mount, hold, ring, friends, walk; ring Show and Doors, friends Pal and Album, home Place.

**In part:** work and home client `init` (from line 60), home Build (to line 330), big Touch, work Tables, NUMBERS.md sections 13, 21 and 22 (long lines cut).

**Not read:**
- NUMBERS.md 14 to 20, RING.md, HOME.md. So question 4, rule against code, was **not** checked systematically.
- mount: Feel, Body, Eye, Rooms, Trail, Motion, Beside, Solids, Frames.
- ring client: Bar, Pour, Fighter, Lens, Spells, Traits, Clashes, Seconds, Magic, Nose, Stand.
- wild: the client, and Life, Scenes, Bowl, LostBaby, Blankets, Aloft.
- hold: Lap, Choice. big: Fill, Lights, Glow, Rim. bag: the client. walk: Giant, Pads, shared.
- home client: Yard, Inside, Near, Folk, Pranks and the rest. work: Press, Party, Uses, Dye, Fetching, Crew, Rounds, Evening, Morning.

**Not done:** no Studio, no whole suite, no `yard check`, no run with 20 players. Question 5 (camera, WalkSpeed, the prompt on E, music) was only seen in passing.
