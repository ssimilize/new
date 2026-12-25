# What a cheater can really do, second half (24 December 2026)

The rest of the server side of the open world, read independently: what `cheats.md` left open, and its four leads. The same cheater: a modified client, a second account and a friend, any allowed request with any payload in any order, leaving, coming back, two servers. Nothing in the game was changed. Verdict: **FAIL**. Four holes give wealth, one of them about a monster a second. A stranger can end somebody's dream, and one player can keep a bridge from everybody.

Severity: **wealth** = makes something out of nothing or twice, **hurts** = does something to another player, **skips** = does not play for it, **harmless** = wrong, but not worth a cheat.

| Severity | Number |
|---|---|
| wealth | 4 (one very fast, two that matter, one small) |
| hurts | 2 |
| skips | 3 |
| harmless | 2 |

"Proven" means that a spec does it with real requests on the real servers of these systems in the test kernel (what was a stand-in or set by hand is said below). "Read" means that I have followed the code from the request to the save and back twice, and nothing was run.

Other sessions edit these files all the time. I compared the lines of findings 1 to 7 with the code at the end; the line numbers are from then.

## Findings, the worst first

| # | Severity | Where | What the cheater sends, step by step | What he gets | Smallest fix | System | Proof |
|---|---|---|---|---|---|---|---|
| 1 | wealth (monsters, stars, trust) | `systems/dreams/src/server/init.luau:282-284` in `wake`, also 264-266; `Enter` 1035-1049; the guest at 883; `systems/hold/src/server/init.luau:123` | 1. The host's wish has come true and he stays on the last floor. 2. A second account at the bed sends `Enter`, `Wake`, `Hold.Give {back = false}`. 3. Again and again. | Each round a new monster of the line and stuff the host chose as first sleeper, also the rarest; 10 stars; the family's full trust. 10 rounds in 10 seconds gave 10 monsters and 100 stars. It goes on for as long as the dream lasts and until his 400 places are full. He walks no floor. | Give the guest only when the dream is over and `floors > 0`, and once for each user and dream (`at.given[user]`), which must survive leaving and coming back. The same mark for the wish's gift (read: whoever has walked one floor gets the gift again at every `Wake`, 253-258). | dreams | proven: `systems/dreams/tests/cheat_dreams.spec.luau` |
| 2 | wealth (stuff) | `systems/night/src/server/init.luau:651-655`, with `paid` 567-582 | 1. Best night 39 or more. 2. Ring for a night whose first wave brings a parcel (a night is always the same, so it is known). 3. Move no light, only touch the runner. 4. `Stop`, wait for dawn, ring again. | 2 stuff about every 29 seconds, without end: about 250 an hour. An honest day ends after 15 paid waves. 20 rings gave 40 stuff, with 0 of 15 waves counted. | Count the parcels of the day in `save.pay`, or give a parcel only to somebody who has moved a light in this wave. | night | proven: `systems/night/tests/cheat_night.spec.luau` |
| 3 | wealth (pages, lights) | `systems/friends/src/server/init.luau:681` and `490-498` | 1. Shortly before 05:00 UTC two friends swap 25 monsters. 2. The day turns. 3. They swap all of them back. | Each keeps the pages of the other's book. In 11 minutes his book went from 2 pages to 27 and his lights from 3 to 4 for good; she has all her 25 again. The same every day, up to all pages the friend has. | Write a time, not a day: `paged = now + 8 hours` or more. Or a limit of pages by swap a day. | friends (the swap itself: folk) | proven: `systems/friends/tests/cheat_friends.spec.luau` |
| 4 | wealth, small | `systems/tasks/src/server/Through.luau:50-52`, `Kinds/Hole.luau:79-88` | He runs through one of the three holes that lead through (`under_the_dog`, `zip`, `under_candy`), finds the lost thing, walks back, does it again. | A treat for every pass, about every 36 seconds, all day: 12 passes, 12 treats. The stars come once a game day, as meant. When the bag is full (30) the rest becomes stitches on the hem. | Give the treat only when `Finish` has paid this time. | tasks | proven: `systems/tasks/tests/cheat_tasks.spec.luau` |
| 5 | hurts | `systems/dreams/src/server/init.luau`: `Enter` 1035-1049, `reach` from 894 | 1. A stranger stands at somebody's bed and sends `Enter`. Nobody is asked and nobody can put him out. 2. On the last floor he sends `Reach` as soon as the rooms are done. | Everybody wakes. If the wish has not been granted yet, the host loses it and the friend she would have had, also with everything done and on her way to it. On earlier floors he chooses the door for all. Read only: at the guard the last body in the list decides (569-592), so somebody who came late and stands there in the guard's own size keeps the room shut; and three strangers fill the dream (4 places). | The last door only for the host while she is in it. `Enter` by the rule her home gate has (all, friends, none). At the guard any body that wins counts. | dreams | proven (the last door), the rest read |
| 6 | hurts | `systems/tasks/src/server/Kinds/Bridge.luau:60-67`, `70-81` | He lies down as a bridge and sends `Tasks.Act {what = "loose"}` every 15 seconds. | Every `Act` counts as a sign of life, also one that changes nothing. Nobody else can begin this bridge: 60 of 60 tries in 15 minutes refused. | Count idle time from the last change, not from the last request; or an upper limit for one bridge. | tasks | proven: `cheat_tasks.spec.luau` |
| 7 | skips | `systems/wild/src/server/LostBaby.luau:203-211`, `run.by` at 227 | His own way is resting. He is the lost baby's hill for one look (half a second) while somebody else brings it home. | At the end he gets a baby like the one who did the work, although his way rests: `Wild:Ready` is not asked. | Ask `Wild:Ready` before `Wild:Give`, as jelly now does in `Hiccups`. | wild | read |
| 8 | skips | `systems/dreams/src/server/init.luau:231-251` | A second account enters somebody's deep weekly dream, is there for one door, and wakes. | The whole depth as his record of the week, and a place on the leaderboard. In an ordinary dream the depth counts as his own too, and his next dreams start deeper. (Without a walked floor it no longer counts: that was mended today.) | Count only floors he walked himself, or no weekly record for guests. | dreams | read |
| 9 | skips | `systems/tasks/src/server/Kinds/LookOut.luau:75-92` | The three things "found" in three requests, without looking. | The full pay in 0.6 seconds, once a game day. | A longer pause between two finds (`Pick.PAUSE`), or a direction in the request that has to fit. | tasks | read |
| 10 | harmless | `systems/tasks/src/server/Kinds/Trail.luau:23-39` | The same trail again and again. | One point of trust with one family each time, without a limit for the day. A trail takes a minute at least. | Trust only when `Finish` has paid. | tasks | read |
| 11 | harmless | `systems/night/src/server/init.luau:190-201`, `323-329` | A friend stands within 64 studs when the bell rings, then walks off; or walks out and in during the night. | The night stays as hard as for two, and his lights go with him. When he comes in again he brings a fresh set: lights the Baron has taken are replaced. The owner loses nothing for good. | Count guests again at the next wave. Remember the lights a guest has already brought. | night | read |

## Why the obvious guard does not stop it

1. **Waking up.** The guest is one monster in one dream, but it is only read, never taken away. `at.floors` guards the wish's gift since today, and does not guard the guest. `Hold` would ask whether the family trusts her, but the guest comes with `hearts = 1`, and that joins whatever the trust.
2. **Parcels.** The line asks `Pay.left > 0`, which looks like the limit of the day. But the number behind it only rises for a wave in which she moved a light.
3. **Swaps.** The comment at line 680 says that two friends could otherwise pass a whole book through in one evening. The guard is the number of the day, and that changes in one second at 05:00 UTC. Presents are limited to three a day; swaps with something on both sides are not.
4. **Holes.** `Finish` keeps the day in the save and is sound. The treat is paid one line beside it.
5. **The last door.** `reach` asks whether the rooms are done and whether the size fits the door. It never asks whose dream it is, nor where the others are.
6. **The bridge.** `Bridge.IDLE` is there, and `Did` starts it again with every request.

The three with the least work: 2, 4 and 7 are one condition each.

## The other leads of the first report

- **Parcels from night 40 on**: true, finding 2.
- **Strangers in a dream**: true, findings 1, 5 and 8. What she had called with her own lights stays hers.
- **Coats through a swap**: true, but harmless. The look enters the other book the next day, and somebody can dress a monster in a coat of his own first. Looks pay nothing: no server code listens to `Friends.Page` for them. What does pay is the page of the monster itself, finding 3.
- **Pulled into a night**: harmless, finding 11. Whoever is pulled in loses nothing, can walk out, and is free three seconds after she is 72 studs away. Until then she cannot ring or knock elsewhere.

## The specs

The pattern of the first five: green as long as the hole is there, red once it is mended ("this hole is mended: make it a plain case"). I ran each alone, both ways. Without the switch all 6 cases pass. With `CHEATS=1` all 6 fail with "expected true to be false", so each one does measure its hole.

| Spec | What it printed |
|---|---|
| `cheat_dreams` | in and out 10 times in 10 seconds, no floor walked: 10 new friends, 10 of them the host's own kind, 100 stars, trust true, the dream still open true |
| `cheat_dreams` | the last floor true, the stranger's door ok true, the host is awake true, her wish came true false |
| `cheat_night` | rung 20 times in 580 seconds, 20 parcels, 40 stuffs, waves counted today 0 of 15, best night still 39 |
| `cheat_friends` | 25 swaps in 175 s, then all of them back; after 653 s she has 25 of her 25 again, his book went from 2 pages to 27, his lights from 3 to 4 |
| `cheat_tasks` | 12 passes through one hole in 432 s, 90 stars (once a game day: 90), 12 things to eat |
| `cheat_tasks` | sheep_bridge asked for 60 times in 15 minutes, refused 60 times: Somebody lies there already. |

What they do not show:

- `cheat_dreams` sets by hand what a host reaches by playing: in the first case that the wish has come true, in the second that it is the last floor, its rooms are done and the small thing is found. In the first case the dream was not really on its last floor. The requests of the stranger are real; both players are set to their day 40.
- `cheat_night` has stand-ins for land, mount, story and friends, starts with best night 39 and sets the size of her body for the bump.
- `cheat_friends` uses the real servers and real requests for every swap; her 25 monsters and those he swaps for them are given at the start.
- `cheat_tasks` uses real big, land and tasks, the rest are stand-ins. The way through the hole is a row of jumps with a second each and 30 seconds for the way back. The 36 seconds are my estimate, not measured in the game.

## Leads that I did not follow twice

Not counted above.

- **The cork**, `systems/tasks/src/server/Kinds/Cork.luau:61-70` and `143-184`: somebody with a house who pulls at the wrong moment each time takes back what the others have won, and each pull keeps the task alive.
- **Things carried round for ever**: the sleeper (`Kinds/Bedtime.luau:41-64`) and the things of the keyhole (`Kinds/Keyhole.luau:79-110`) can stay on somebody's back within 250 and 200 studs of their place, and nobody else can finish.
- **The hiccuping one**, `systems/jelly/src/server/Hiccups.luau`: a kitten that is caught spoils the sneaking of everybody else as well.
- **The first page of friends**, `systems/friends/src/server/Firsts.luau`: a few first times ask for the height of the player, and height is believed (finding 8 of the first report). They are memories and pay nothing.

## What was read

**Completely, nothing found:** wild: Life, Notice, Scenes, Glade. friends: Firsts. clouds: Laws. chords: Sites. hills: the server and Marvel, and of the shared rules Event and Cords. jelly: Hiccups to the end (the hole of the first report is mended). hold. folk: Asks. land: the server and Hem.

**Completely, with a finding above:** tasks: the server, Bodies, Boo, Flags, Hitch, House, Sleep, Slide, Through, Ways and all kinds on the server, with the shared rules of the kinds. night: the server, Play, Light, Pay, Rules, Waves. dreams: the server, Config, Contract, Judge. friends: the server. folk: Swaps. wild: the server and LostBaby.

**Asked and found sound in tasks:** who is paid (only whoever took part, through one function that keeps the game day in the save); two who finish in the same second (each once); somebody who leaves in the middle (his part ends, lights lent into a thing go back through `Big:Forget`); a stranger as helper (he can only add his own light or get in the way, findings 6 and the first two leads). I found no `Tick` that throws.

**Not read:** wild: Aloft, Blankets and Bowl. hills: Hollow (only its list of functions) and the smaller shared files. night: Field, Yard, Crowd, Acts. dreams: Solver, Make, Weekly and the rest of the shared rules.

**Not run:** the whole suite, `yard check` and Studio, as the brief asked. No real client and no real speeds were measured. Nothing was tried on two real servers.
