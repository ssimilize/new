# Audit of the calls between the systems of the open world, 24 Dec 2026

1. Read, not run: no test, no Studio. Looked at: about 190 doors between systems (1114 calls), 137 actions, 58 events, 85 topics, 65 cues, 158 places that read or write replicated state, content keys.
2. Broken: 12 places that go wrong when they are reached (numbered below), 3 of them only in the script of the first evening. Beside them the small ones ("low").
3. **Stops the first evening, 1:** `scripts/evening`: the step "problems" (minute 7) asks for kinds that are closed or do not exist, and `Bot:Hold` asks twice (start, 1 and 2).
4. **Stops the first evening, 2:** the shy one in the Hollow has a way that does not exist; `Friends:Join` stops with an error and her hands stay full (hills, 5).
5. **Stops the first evening, 3:** in a fight of three the one that hops in stays a kitten: Big says no to every body it wants (wild, 6).
6. Worst outside Toon: the bath at the gate of Clay stops `Mount` with an error for everybody who walks through it (land, 7).
7. Sound: no cycle of Dependencies, no undeclared GetSystem, all sounds, screens, hud places and memory kinds asked for exist, `Big.Sized` without a player is handled by all who hear it.
8. "uncommitted" = the file was being worked on (git status) when this was written; line numbers move.
9. The sure half of this list again at any time, 5 seconds: `python tools/audit_calls.py [system]` (exit code 1 when something is broken; `--review <system>` shows every door with its calls).
10. What reading cannot tell is at the end.

## start (story, opening, scripts/evening)

| | file:line | wrong | should be |
|---|---|---|---|
| 1 | `scripts/evening/Steps.luau:240` (uncommitted) | the pairs of "problems" hold no kind that can be begun: `noise` `balance` `spot` `fit` have no place in Toon, `light` is `later = true`, and `plug` has no `Begin`, so `Tasks.Begin` (:72) is always refused | open in Toon today: bridge, plug, scales, copy, keyhole, lookout, hole. Ask `Tasks.Begin` only for a kind that has one (Bridge, Copy, Hole, LookOut, Race); the others begin by standing there in the right body |
| 2 | `scripts/evening/Bot.luau:387` (uncommitted) | `Hold.Give { back = true }` after every `Hold.Done`; when there is nothing to give back (cub of a Hill, a wild one with 0 lights) `Done` has already ended it, and `Give` fails with "Your hands are empty." | look at `over` in the answer of `Done`; ask `Give` only when it is not over |
| 3 | `scripts/evening/Steps.luau:381` (uncommitted) | `Hills.Enter` from wherever the bot stood at the Hill (up to 60 studs off it); the door is at 287, -42, wants her within 16 studs and no bigger than a horse, and the photo has just made her a hill | walk to `door` of the Hill (`hills/shared/Config.luau:115`), `bot:Be(1)`, hands free, then ask |
| 4 | `systems/story/src/server/Toon.luau:150` (uncommitted) | the stolen one is won: Hold hears `Ring.Over` before Story and takes it in hands; `_freed` then calls `Wild:Give`, which finds the hands full and lets a friend join at once; when the hold game ends a second one joins. She gets two Mochibuns | when `Hold:Now(player)` already has `row.key`, leave it to Hold (as the bridge does); only otherwise `Friends:Join`. The spec uses a fake Hold and does not see it |
| low | `scripts/evening/Steps.luau`, step "work" | `Work.Show` wants her within 16 studs of the piece; the bot stops up to 20 from the middle of the ranch | walk to the mill (`work_mill` at -14, 4 on the site) first |

## hills

| | file:line | wrong | should be |
|---|---|---|---|
| 5 | `systems/hills/src/server/init.luau:318` | `Hold:Offer(... way = "hollow")`: no such id in `content/Ways.luau`, `Friends:Join` asserts; by then `hands[player]` is gone but `session.now` and `Mount "hold"` are not given back, she cannot do anything any more | `way = "cub"`, or a row `hollow` in `content/Ways` |
| low | `systems/hills/src/server/init.luau:202` | the old door `Story:AddHeart(player, land, HEART, "hill")`; it still works | `Story:Sew(player, land, "hill")` (CONTRACTS, 15:55Z) |
| low | `systems/hills/src/shared/Contract.luau:12` | nobody asks for `Hills.Call`: a land with enough hearts cannot call its Hill by hand | a button of hills (after the first evening) |

## wild (wild, friends)

| | file:line | wrong | should be |
|---|---|---|---|
| 6 | `systems/friends/src/server/init.luau:618`, asked from `systems/ring/src/server/init.luau:287` | `may` is true for the lead, a friend that is set down and one at home. Number two and three of a team in the ring are none of these: `Big:May` answers "This one says no.", `Ring` refuses the beat | `may` also for the team while her owner is in a ring (`Mount:Busy(owner) == "ring"`). No spec of ring lets one hop in with the real Friends: add one |
| 10 | `Friends.Set` (`systems/friends/src/server/init.luau:446`) | no button and no gesture on the client asks for it: nobody can set a friend down, so whatever needs two bodies of one player (scales, `Friends:Out`) cannot be done alone | wild and hud agree who draws it; the row of the team in `hud/client/init.luau` only whistles today |
| low | `Friends.Dress`; event `Friends.Joined` | nobody asks, nobody hears | nothing now |

## land

| | file:line | wrong | should be |
|---|---|---|---|
| 7 | `content/lands/clay.luau:33` | `bath press 572 112 10`: the id of a bath IS its stuff, and there is no stuff `press`; `Stuffs.ById[...].move` is nil in `mount/server/init.luau:60` and on the client for as long as she is dipped (120 s) | `bath clay 572 112 10` |

## home

| | file:line | wrong | should be |
|---|---|---|---|
| 8 | `systems/home/tools/measure.luau:47` with `systems/folk/src/shared/Cast.luau:35,48,61` (uncommitted) | the prizes `folk/prize_peg`, `_ticket`, `_leaf` are in no size list: the tool measures only `World*` and `Decor`. `Home:Add` (`folk/server/init.luau:306`) answers nil, the prize of a champion is lost without a word | the tool also takes `Systems.Folk.Kit.things`; then make `Measure.luau` again |
| low | `Home.Visit`; topic `Home.Moved`; cue `Home.Placing` | nobody asks for the first, nobody publishes the second, nobody hears the third | nothing now |

## tools (powers, leap, chain)

| | file:line | wrong | should be |
|---|---|---|---|
| 9 | `systems/chain/src/server/init.luau:99` | `ctx:Get("Home")`, `("Mount")`, `("Bag")` on the server: there is no `Get` there, Init fails, Chain is off | `ctx:GetSystem(...)`; all three are in Dependencies already |

## hud

| | file:line | wrong | should be |
|---|---|---|---|
| 10 | `systems/hud/src/client/init.luau:421-432` | the other half of wild 10: the team row whistles and opens the album, and has no way to say `Friends.Set` | hold or drag a face = set it down; or wild draws it |
| low | `home/client/init.luau:337,354`, `folk/client/World/Blanket.luau:124`, `hero_studio/client/Moves.luau:76`, `Show.luau` | they call `ctx.UI.Hud:Add` themselves; the contract says nobody but hud does. It works, but outside the order of `Places` | hud decides: places for them, or the sentence goes |

## hero / body (one line for the two)

| | file:line | wrong | should be |
|---|---|---|---|
| 11 | `systems/hero/src/client/Door.luau:171` | hears the cue `Big.Held (key, at, tall, want)`; Big neither declares nor publishes it: an error in specs, silence in the game, she never reaches for a thing | body declares `Held` in `big/shared/Contract.luau` and publishes it from the finger; until then hero takes the line out |
| 12 | body: `content/Big.luau`, `GRANTS` | the reasons of 17:20Z are missing: `families_9/18/27` is asked by `friends/server/init.luau:352` and silently gives nothing | add `families_*`, `step_*`, `champions_*`; write `Big:Over(player)`: home waits for it (`home/server/init.luau:198-210` asks whether it is there and counts 0 until then) |
| low | `Mount.Foot` | nobody asks for it | nothing now |

## Low, the other lanes

| lane | file:line | wrong | should be |
|---|---|---|---|
| games | `systems/tasks/src/server/init.luau:250` | the old door `Story:AddHeart(..., kind.twelfths, place.kind)`; works through a table in Story | `Story:Sew(player, land, piece)` with `wrong1..3`, `hole1..6`, `game`, `shape` |
| games | `Work.Rest` | nobody asks for it | nothing now |
| folk | `Folk.Return` (`folk/shared/Contract.luau:29`) | swapping back has no button | one line on the blanket, after the first evening |
| engine | `content/Release.luau` | Chain, Night, Village, Walk, Made are in neither list, so they also start in the old game "sky" | put them into `wild` |
| tools | `systems/chain/system.json` | `depends_on` has no `mount` (the code has), and `big`, which the code does not use | as in the code |
| games | `systems/tasks/system.json` | `depends_on` has no `hud` (the client has) | add it |

In all other systems `depends_on` and the code say the same.

## Promised in the contract, not written, and nobody calls it yet

`Mount:Frames` (body), `Bag:Give` for guests' gifts (home). Said and heard by nobody, harmless: cues of Land, Leap and Ring, `Big.Tapped`, `Big.Pool`,
`Dreams.Closed`, `Dreams.Floor`, `Hold.Taken`, `Hold.Over`, topics `Friends.Page`, `Folk.Beaten`, `Folk.Freed`, `Folk.Swapped`, event `Nests.Dyed`.

## What reading cannot tell

- Clients were checked by names (actions, events, cues, screens, sounds, recipes), not line by line: what is drawn, when, and whether a film waits for something that never comes, needs a run.
- Whether two systems want the player in the same second (`Mount:Take`): the rules agree on paper; `LongRun` and the first evening have to show it.
- Order inside one frame between Hold, Story and Folk on `Ring.Over` was worked out from the order of Dependencies (Hold, Story, Folk): it changes when somebody adds a dependency.
