# Server faults: wild, friends, folk, nests, village, stowaway, odd, chords, tasks, dew, hold, big

25 Dec 2026, read by somebody who did not write them. Nothing in the game was changed.

- **CERTAIN** = a red case in `core/tests/bug3_wild.spec.luau` shows it. 10 cases are red, 4 controls are green (14 in all).
- **READ** = no case of its own: the same lines in the same order as a proven one.
- **SUSPICION** = read once or twice, nothing run. It may be wrong.

Run it: `timeout 110 lune run scripts/runtime/worker -- core/tests/bug3_wild.spec.luau`. The red cases say what should be true, so each turns green when its fault is mended.

| Nr | State | Where | Scenario | Wrong result | Smallest cure |
|---|---|---|---|---|---|
| 1 | CERTAIN | `systems/folk/src/server/Swaps.luau:356-362` | A asks first and lays down a cometkit, B an inklet. B shakes last and leaves while the store writes the first of the two moves. | A has neither, B has both. `_carry` is two `Friends:Move`, and each waits for the store; the way home fails as well because B is away. The comment "in this one frame" is no longer true. B can do it on purpose every time. | When both give: one `Friends:Swap(a, one.id, b, two.id)`, it exists. A present stays a `Move`. |
| 2 | CERTAIN | the same lines | As 1, but B gets into a ring in that moment. | A has neither, B has both; it is written down as a present of A's. | As 1. |
| 3 | CERTAIN | `systems/wild/src/server/init.luau:377`, list at `:58` | She knows all families a way can bring. The bowl's two hours are over, or she brings a lost baby home. | `GetSystem('Nests')` throws, because Nests is not in Wild's OptionalDependencies. Bowl: used up, no egg, no heart. Lost baby: no egg, the way does not rest, and (read) helpers after her in the list get nothing. The same call: `jelly/Hiccups.luau:134`, and the hearts of `stowaway:93`, `odd:116`, `chords:133`. | Add `"Nests"` to `OptionalDependencies`. |
| 4 | CERTAIN | `systems/wild/src/server/LostBaby.luau:206-207` | Her ranch is full, she brings the lost baby home. | `Wild:Give` opens the way again because nothing was given; `Wild:Rest` one line later shuts it for two hours of play. | `Rest` before `Give`, as chords and tasks do. |
| 5 | READ | `systems/stowaway/src/server/init.luau:82,96`; `systems/jelly/src/server/Hiccups.luau:134-135` | As 4 with the stowaway or the hiccups. | As 4: two hours of rest for nothing. The stowaway is gone too. | As 4. |
| 6 | CERTAIN | `systems/big/src/server/init.luau:423-426` (`fit`) | A light of hers burns at a friend's gate. A comet lends her four, she puts all into two things, the comet ends. | `fit` ends every loan below nothing, the gate's too. She has the light in her hand again while it still burns there: one light too many. | `loan.n < 0 and not loan.sky and counts(loan, me)`. |
| 7 | CERTAIN | `systems/village/src/server/init.luau:543-551`, `PlayerRemoving` `:669` | She makes a wish true with 3 lent lights, leaves, is back after 5 seconds and does it again; now 1 is missing. | `lent` still says 3, but Big has forgotten that loan. She is lent 4 and 3 stay in her hand for 92 seconds. After 120 seconds away it is right (control). | `lent[player.UserId] = nil` in `PlayerRemoving`. |
| 8 | CERTAIN | `systems/nests/src/server/init.luau:910` (`sort`) | A lost egg follows her. Its family is out of the game for one version and comes back. | The egg is back but nobody's tail: it cannot be carried or bedded ("walks by itself") nor opened ("It is at home."). Read: only hatching another lost egg frees it. | At the end of `sort`: without a tail, take an egg with `sits`, as `open` does. |
| 9 | CERTAIN | `systems/friends/src/server/init.luau:674`, used by `Swap` `:742` | Her ranch is exactly full (400). She wants to swap one for one. | "The other ranch is full.", although nobody would have one more. | In a swap of two do not ask `Full`; `hand.take` (it asks too) must know that one has gone. |
| 10 | CERTAIN | `systems/nests/src/server/init.luau:292` | The stuff shelf is full (9999). She takes an egg out of its bed. | The 40 it lay in are gone; the comment says "all of it". The bag in this case is a stand-in that takes only what has room, as the real one does. | Refuse while there is no room, or owe the rest as village does. |
| 11 | SUSPICION | `systems/dreams/src/server/init.luau:317` | The guest of a dream was woken kindly, her ranch is full. | `Hold:Offer` says false and nobody looks at it: the guest seems to be lost. | Keep it until there is room, or give hearts. |
| 12 | SUSPICION | `systems/friends/src/server/init.luau:962` | In a fight she whistles for a friend she had set down that fights too. | Nothing asks `blocked`: it may become a kitten in the middle of a round. Whether ring lets such a one fight I have not followed. | Ask `blocked(player, "set")` in the handler. |
| 13 | SUSPICION | `systems/chords/src/server/Exchange.luau:173` | The five of the exchange camp have gone home by their own clock, somebody is still near. | The camp still seems to swap, with nobody sitting there. | Drop the camp when its keys are gone. |
| 14 | SUSPICION | `systems/wild/src/server/init.luau:650-674` (`Wild:Herd`) | The server is at its ceiling of wild ones. | The herd is made before the room for its bodies is asked: an empty herd may stay behind, one more at each try. | Ask for room first, as `Wild:Spawn` does. |
| 15 | SUSPICION | `systems/folk/src/server/init.luau:192,250` | Every fight against a champion or a rival. | `fights[id]` is never cleared: one small entry a fight while the server lives. | Clear it in `Ring.Over`. |

## Looked for and not found

- Among these systems no other `GetSystem` of an undeclared name, and no bus topic that one of them hears and nobody publishes (a scan for names written out; names put together at run time are not seen).
- Tasks: no monster or light lost in the parts named below; pieces give their lights back when they close.

## Not read

- wild: Notice, Scenes, Aloft and the second half of Life. village: shared Fits. tasks: Flags and the kinds other than Bridge, Hole, Keyhole, LookOut, Cork, Pond, Race, Scales and Parcel (there only the list of calls).
- `design/wild/WAYS.md` and `DESIGN.md` were not read; what "should be" comes from the headers and comments of the code.
- No Studio and no real store: that a real write leaves time for 1 and 2 follows from the code of `Handover`, it was not measured. The spec puts the event into the third write of the first move.
- The whole test suite was not run, only this file.
