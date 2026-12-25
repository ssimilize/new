# What a cheater can really do (24 December 2026)

An independent review, by reading, of the server side of the open world: a modified client, a second account and a friend, any allowed request with any payload in any order. Nothing in the game was changed. Verdict: **FAIL**. Two holes give wealth without end, one lets a stranger carry somebody off, and the rest is small.

Severity: **wealth** = makes something out of nothing or twice, **hurts** = does something to another player, **skips** = does not play for it, **harmless** = wrong, but not worth a cheat.

| Severity | Number |
|---|---|
| wealth | 5 (two fast, three slow) |
| hurts | 2 (one serious, one small) |
| skips | 5 |
| harmless | 2 |

"Proven" means that a spec does it on the real servers of these systems in the test kernel (some neighbours are stand-ins, said below). "Read" means that I have followed the code from the request to the save and back twice, and nothing was run.

## Findings, the worst first

| # | Severity | Where | What the cheater sends, step by step | What he gets | Smallest fix | System | Proof |
|---|---|---|---|---|---|---|---|
| 1 | wealth (lights) | `systems/village/src/server/init.luau:514-548`, the loan at 535 | 1. A wish at his own gate names a thing and a size, and his free lights are not enough for it. 2. He goes far away. 3. `Village.Fit {user = himself, name}`; the answer is "Not just now." 4. `Big.Size` on his own monster. 5. The same two requests again and again. | A player with 4 lights had 6 more in his hand after one refused request. He was a hill (8 lights) in 300 of 300 looks over ten minutes, and held up to 15 lights. | Call `Big:Shine` only when `Big:SetSize` can succeed, and set the loan back to 0 when it does not. | village | proven: `systems/village/tests/cheat_village.spec.luau` |
| 2 | wealth (stars, home pieces) | `systems/dusk/src/server/init.luau:84-107` and `160-163` | 1. While the giant is there, he helps with one wish for a moment. 2. He leaves: he is thanked. 3. He comes back to the same server and leaves again, without doing anything. | 150 to 500 stars and one piece for the home each time. Six times out and in gave 1200 stars and 6 pieces in one visit. | Keep `visit.paid` by `player.UserId`, as hills does. | dusk | proven: `systems/dusk/tests/cheat_dusk.spec.luau` |
| 3 | hurts | `systems/mount/src/server/init.luau:506-518` | 1. His monster is a house or a hill. 2. He stands next to a stranger (about 14 studs between the bodies). 3. `Mount.Lift {user = stranger}`, although nobody has asked. | Her monster is made a kitten, she sits on his back, her own steps count for nothing, and he carries her where he likes. When she gets off he takes her again half a second later. A hill has 8 seats. | Refuse unless Folk holds an open "ride" question from her to him. | mount | proven: `systems/mount/tests/cheat_mount.spec.luau` |
| 4 | wealth, slow | `systems/home/src/server/init.luau:1508-1546`, paid at 1544 | 1. He is away for ten minutes (`Config.AWAY`). 2. He comes back and wakes at home. 3. `Home.Prank {n = 1}` and `{n = 2}`. 4. Again. | Both gifts of the day (a few treats, or 6 stuff) after every ten minutes away, all day long. 4 of 4 returns on one day paid. | Write the day of the last gift into the save. | home | proven: `systems/home/tests/cheat_home.spec.luau` |
| 5 | wealth, slow | `systems/odd/src/server/Back.luau:147-180`, paid at 171 and 175 | 1. The carrier has the stowaway on her back; the friend sends `Odd.Point`. 2. The carrier leaves and comes back. 3. After 45 seconds a new one sits there, and the friend points again. | A treat and a heart for the friend, about once a minute, for as long as the carrier never makes it fall. 5 of 5 rounds paid. | Remember in the save of whoever points that she was paid this game day. | odd | proven: `systems/odd/tests/cheat_odd.spec.luau` |
| 6 | wealth, slow | `systems/home/src/server/init.luau:127` and `1407-1413` | 1. The guest leaves a light at the gate (`Home.Light`), the owner finds it (`Home.Found`). 2. Both go to another server and do it again. | The treats for both once for each server, not once a day. | Keep the day of the pair in the save of the owner. | home | read |
| 7 | hurts, small | `systems/mount/src/server/init.luau:560-565`, `on` from 338-355 | He stands within 8 studs of the edge of a thing and sends `Mount.Walk` with `on = its key`, also when he only stands beside it. | Nobody else can change the size of this thing while he stays: "Not just now." It holds for things of the land, not for what the other player owns. | Take `on` only when he really is over it (its width without the extra 8 studs, and his height). | mount | read |
| 8 | skips | `systems/mount/src/server/init.luau:308-356`, limits in `src/shared/Contract.luau:12` | `Mount.Walk` with any `y` from -500 to 4000; only x and z are held against his speed. | He is "on top" or "below" without climbing: `toon/src/server/Sky.luau:78`, `toon/src/server/init.luau:205`, `jelly/src/server/init.luau:113` and `146`. Each of these pays once a day, 10 to 30 stars at most where I saw the number. | Limit how fast y may rise, or refuse a y far over the ground when nothing carries him. | mount | read |
| 9 | skips | `systems/leap/src/server/init.luau:99-107`, the client's word at 146 and 180 | Every flight he sends the perfect landing (`off = 0`) and the most stars. | The full pay for ten flights a game day, then a tenth of it without end. A machine can do that all night. | After the tenths a second limit, after which a flight pays nothing until the next game day. | leap | read |
| 10 | skips | `systems/jelly/src/server/Hiccups.luau:131-136` | His own way is still resting. He cures one that was sent for a friend. | `friend == player` skips the question whether he is ready: he gets a new monster or a heart all the same. Only where somebody else is ready. | Ask `Wild:Ready` for the player as well. | jelly | read |
| 11 | skips | `systems/big/src/server/init.luau:317-329` | Before the twelve seconds of dizziness are over he makes the monster small for one request and large again. | The clock begins again each time: a young monster is too large for ever, with a blink. | Let the clock run on for some seconds after it became small. | big | read |
| 12 | skips | `systems/folk/src/server/Swaps.luau:292-315` | With a friend he swaps something back and forth 20 times, then gives presents again. | The three presents a day are counted in the last 20 rows; the old ones have been pushed out. Nothing is doubled by it. | Count the presents of the day in a number of its own. | folk | read |
| 13 | harmless | `core/server/Net.luau:84-89` | Requests with large or wrong payloads as fast as he can. | Each is checked, and each wrong one is logged, before the limit is asked. It costs the server a little. | Ask the limiter first. | core | read |
| 14 | harmless | `systems/home/src/server/init.luau:221-227` | `Home.Visit` to somebody new. | The first question to Roblox (`IsFriendsWith`) waits inside the request, and what was checked before it is not checked again. I found nothing to win by it. | Check once more after the answer. | home | read |

## Why the obvious guard does not stop it

1. **Village.Fit.** The header names this very cheat ("making it fit from afar") and trusts mount to refuse. Mount does refuse, but the light has been lent three lines before that. `ctx:Fail` takes nothing back. The next request adds what was lent before to what is missing now (line 533) and starts the 92 seconds again. The limit for borrowed lights (`BORROW`) leaves out what comes from the sky, and this loan is of that kind.
2. **Dusk.** `visit.paid[player]` is there, but the key is the player object, and whoever comes back is a new object. What she did (`visit.help`) is kept by user id and is still there. An honest player who has to leave twice is paid twice as well. `hills` does the same thing with the user id and is sound (`systems/hills/src/server/init.luau:244-247`).
3. **Mount.Lift.** `Climb` asks through Folk. `Lift` is meant to be the answer to that question, but it never looks whether there was one: it writes the yes into `lets` itself and calls `climb` without `ask`. `Folk:Said` does nothing when there is no question, and says nothing either. What does help her: hiding him (Hud), being in a fight, getting off or growing again, and a shut gate at home.
4. **Pranks.** `one.done` is in the session. The gift depends on the day, but nothing remembers that this day was paid.
5. **Point.** `run.by` belongs to one stowaway on one back. When the carrier leaves the run is gone, and the way does not rest because nobody has won it.
6. **Light at the gate.** `visited` is a table in the memory of one server.

## The specs

Each one follows the pattern of `systems/village/tests/save_village.spec.luau`: it passes as long as the hole is there and fails once it is mended, with the words "this hole is mended: make it a plain case". With `CHEATS=1` it runs as a plain case and fails with what is wrong today. I ran all five alone in both ways.

| Spec | What it printed |
|---|---|
| `cheat_village` | pool 4; Fit from afar says 'Not just now.' and leaves 6 lights in her hand; a hill in 300 of 300 looks; up to 15 lights of her 4 |
| `cheat_dusk` | thanked 6 times, 1200 stars, 6 gifts in one visit |
| `cheat_mount` | taken true, shrunk to a kitten true, carried 200 studs, got off true, taken again true |
| `cheat_home` | paid on 4 of 4 returns on one day, 12 things |
| `cheat_odd` | 5 treats and 5 hearts in 225 seconds of waiting |

What they do not show:

- `cheat_village` sets the number of lights and the wish itself. Such a wish comes by the normal way too, but I did not wait for one.
- `cheat_dusk` and `cheat_mount` set the number of lights and use the real neighbours. The mount spec ends the film of the first evening by hand.
- `cheat_home` has stand-ins for land, mount, story and friends, `cheat_odd` for everything around odd.
- In all of them a player comes back to the same server. In Roblox he has to manage that himself, for instance by following a friend who stays.

## Leads that I did not follow twice

These are not counted above.

- **Night parcels**, `systems/night/src/server/init.luau:651-655`: a parcel gives 2 stuff as long as waves still pay today, but only a wave in which she moved a light counts as one. From night 40 on, somebody who moves none might collect parcels without end.
- **Dreams.Enter**, `systems/dreams/src/server/init.luau:1035-1049`: any stranger who stands at the bed can come into somebody's dream. I did not work out what that does to the sleeper's floors or to the weekly record.
- **Coats through a swap**, `systems/friends/src/server/init.luau:752` and `490`: a coat stays on a monster that is swapped, and the look enters the other book the next day. Two friends may fill their books with one coat.
- **Night pulls people in**, `systems/night/src/server/init.luau:196`: whoever is within 64 studs of a bell that rings is in that night until she walks away.

## What was read

**Completely, nothing found:** bag, caps, chain, crumbs, dew, dreams (what it pays), hero, hero_studio, hold, land, nests, plush, powers, ring, settings, stowaway, things (with `core/server/Kit`), toon, walk, work. From the core: Data, Kernel, State, RateLimiter, Context and `packages/T`.

**Completely, with a finding above or a lead:** big, dusk, folk, friends (without Firsts), leap, mount, village.

**Almost completely:**

- chords: all six ways and what they pay; not Sites, and not every line of Braggart and Yawn. Nothing found.
- clouds: the server without about 15 lines, and not Laws. Nothing found.
- jelly: all but the last lines of Hiccups.
- hills: with Marvel; its helpers only in part. Nothing found.
- home, hud, night, odd and wild: the server files that answer requests and pay.
- story: with the seven lands and parties. Nothing found.
- tasks: the server, Boo, Hitch and every `Act`; not each `Begin` and `Tick` of the 24 kinds, nor Flags, House, Sleep, Through and Ways.

**Not read:** Life, Notice, Scenes and Glade of wild, Firsts of friends, and most of the shared rules of night (Play).

**Not run:** the whole suite, `yard check` and Studio, as the brief asked. No spec outside the five above was run.
