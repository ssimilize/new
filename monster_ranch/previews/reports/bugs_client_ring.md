# Faults in the client halves of ring, hold, powers and leap (independent reader, 25 December 2026, 02:35Z)

Nothing was mended. Line numbers are from 02:30Z; others edit these files, so go by the function name.

- **certain** = a case in `core/tests/bug4_ring.spec.luau` is red because of it: headless, with the real client on the mocks. Not seen in Studio.
- **suspicion** = followed by reading only, nothing was run.

The spec has 12 cases: 7 red (one for each certain fault) and 5 green controls. Run it with
`timeout 170 lune run scripts/runtime/worker -- core/tests/bug4_ring.spec.luau` (about two and a half minutes).

| Nr | | Where | Scenario | What goes wrong | Smallest cure |
|---|---|---|---|---|---|
| 1 | certain | `systems/powers/src/client/Answers.luau:69-84` `Wake`, thrown at `:396` | A monster of ink uses its trick on a thing. Two seconds later ink casts once more (`Config.STUFF.ink.again`) and hits the same thing while it is still awake: a lamp under lightning is awake for 60 s, most other answers for more than 2 s. The same with any second cast on a thing that is awake, also a friend's | The new row takes `base`, `root` and `high` from the old one, but not `low` and `feet`. `_hold` measures only when the root is new, so `one.feet` is nil and `Answers:Step` throws in every frame until that thing sleeps. `Play:Step` then never gets to `Hand:Step`: read, not run: the light of all casts stands still and new ones are not drawn. By the rules that hits everybody who was sent the second cast | Take `low`, `feet` and `moved` over as well. Without `moved`, a thing beyond the 26 nearest or 700 studs stays where the first gesture had it |
| 2 | certain | `systems/ring/src/client/Show.luau:327` `Beat` and `:1524` in `Step` | Her line stalls for more than three seconds while a beat closes | `Step` goes on to the next beat without the event. When it comes it is thrown away as old. The star she has won is not shown (server 1, picture 0). `_catch` does not help, because show and server are in the same beat again. Read, not run: with a body lost in that beat its size and lights stay wrong too, and with the last beat its end is never shown | In `Beat`: when the beat has been left already and was not counted, put stars, size and lights right from the row, as `_catch` does; with `over`, finish |
| 3 | certain | `systems/ring/src/client/init.luau:139` `swap` | She taps the bench three times quickly (there, back, there). The server allows two a second and refuses the third | The answer is not looked at. The other monster stands in the ring, the server fights with the first one, and `tap(0)` still answers for it. It heals with the next beat. `Power` and `Answer` are both taken back in this case, only `Swap` is not | On a no, put back who stood there (as `PowerBack` does) and do not tap |
| 4 | certain | `systems/leap/src/client/Flight.luau:213` `Goal` | She leaps within six seconds after a friend with a Hill, on the same board. Her phone plans the throw of her own kitten, the server says the friend's | Only the end of the way is bent softly. Height and seconds change at once: at 0.3 s of line she jumps 21.9 studs in one frame (2.4 at most in the frames before; alone there is no jolt) | Keep the difference between the old and the new place in that frame, and let it fade as `bend` does |
| 5 | certain | `systems/powers/src/client/init.luau:304` `onAirs` | A friend hangs a wind, a float or a cloud in the air while she is out of sight (more than 260 to 450 studs, by size). She comes there while it still hangs | `Powers:Air` lifts her, but nothing is drawn: airs that hung before are drawn only in the first moment of the session (`_late`). Read, not run: the same when `Play` drops the oldest of more than six casts whose air still hangs | Draw an air that is not in `Play` as soon as she is near it, not only at the start |
| 6 | certain | `systems/ring/src/client/Doors.luau:121` `_welcome` | Roblox does not answer `IsFriendsWith` once | `friends[user]` stays false for the whole session: the prompt to walk into this friend's fights never comes, unless he holds up the paw. The same for two who become friends while they play (read) | On an error set it to nil again, and ask again after a pause |
| 7 | certain | `systems/ring/src/client/Show.luau:275-282` `Row` | A friend beside me has used echo, and leaves the game | His outline hangs in the ring until the fight ends: `glass:Gone` is called, but nothing gives back `magic.traps`. The control in the same case is green: powers that are still running for his body do not throw | `magic:Gone(person.fighter)` and `_untrap` before `Destroy` |
| 8 | suspicion | `systems/hold/src/client/init.luau:251` `request` | The lap gets full while a "Give" is still on its way, and that Give is refused | "Done" is swallowed by `asked` and nobody says it again: she sits there until the server's 45 s are over | Remember that a word was swallowed, and say it when `asked` is free |
| 9 | suspicion | `systems/powers/src/client/init.luau:213` | The server refuses a cast that her phone has shown at the touch | `play:Drop` takes the show back, but not what `_wake` woke: a lamp shines for 60 s for her alone. Seldom, the phone knows her rest | `Drop` lets the answers of this cast sleep |
| 10 | suspicion | `systems/leap/src/client/init.luau:204` `look` | A folded land opens while she stands near its seam | The board was turned when it was put up and stays so until she is 744 studs away; the throw already goes the other way (`Rules.way`) | Put the board up anew when its way has changed |
| 11 | suspicion | `systems/leap/src/server/init.luau:185` with `Flight` | She puts the phone away in the air for a minute | The server has landed her without pay after 6 s. Her flight goes on when she comes back, collects stars and says "Landed" with them, and `Land` is refused three times | Tell `Landed` only the stars the server has paid |
| 12 | suspicion | `systems/ring/src/client/Doors.luau:29-39` | A second wild one bows to her before the first has rested (great weather asks without looking at `p.asked`) | `bowed` holds one only. When the second rests, the first still bows but has no prompt | Keep both by key |

## Looked at and found sound

- ring: how it begins and ends, answers, power and shove taken back, nose to nose, pouring, the ribbon, lens and spot, `Clear` of the magic. After five fights no more things stand in the world than after two (run).
- hold: `close`, what `Lap` and `Choice` give back. A duel cannot begin while a wild one sits in her lap: the server asks `Mount:Busy`, and its `Mount:Take` refuses.
- leap: a no of the server in the air, an answer that comes after the landing, camera, lines and stars given back. Others see her fly, because the hero itself is moved.
- powers: the pool of `Hand` and its hard limits, loops, the lent button and its way back.

## Not covered

- `Shows` and most of `Wonders` in powers, and `Clashes`, `Traits`, `Seconds`, `Signs` and most of `Spells` in ring: what they draw was not read line by line.
- Connections were not counted, and things only over five fights, not fifty; hold and leap were not counted at all.
- Nothing was seen in Studio or on a phone.
