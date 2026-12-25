# Midnight: what goes wrong when a day, a week or a land day turns while people play (25 Dec 2026)

Read from the code of the set "wild"; what is called certain and has a case is red in `core/tests/bug3_midnight.spec.luau` (7 cases sound, 12 red). No Studio, no picture.
`x/server:N` = systems/x/src/server/init.luau; `x/server/F:N` = that folder.

## In short

- Almost everything is asked lazily ("is the day in the save today's?"), so it comes right through 05:00 without a rejoin, and on every server alike. New Year and the end of February do nothing: all rules count seconds, no rule reads a calendar date.
- The faults sit where something is worked out **once** (at login, at the start of the server, when a hole is entered) and where a **place** follows from the day.
- Giants at dusk, Suction Night, the cups and the dreams appear in a server that has run since yesterday, without a rejoin. **A new land does not.**

## The clocks

| Clock | Turns | Who |
|---|---|---|
| Real day, `Calendar.day` | 05:00 UTC | most of the game |
| Week, `Calendar.week` | Saturday 05:00 UTC | champions, shops, guests' pieces, dream of the week |
| Release day, `Opening.day` | 15:00 UTC (from a Saturday; `ZERO` is nil today: all that is built is open) | what opens |
| Kernel's day, `ctx:Day()` or `now // 86400` | **00:00 UTC** | pulse, odd, leap |
| Land day, `now // 1440` | land midnight (hour 0), not sunrise | small games, work rounds, Muchlings |
| Sunrise, `Firsts.sun` | land hour 6 | caps |

`ctx:Now()` is whole seconds of the server's own clock and may step back; `ctx:Exact()` is Roblox's shared time; `ctx:Every` counts processor time, so no loop stops when the clock steps back.

### Once a real day (05:00)

| What | Where | Reset | The screen |
|---|---|---|---|
| First gong, wonder, called Hill | hills/shared/Pay:15; hills/server:284; hills/server/Marvel:246 | when paid | the sum itself |
| Treats of the wonder | hills/server/Marvel:215 | when asked | - |
| Pull of a cord | hills/server:766; Marvel:355 | when asked | compares the day four times a second (hills/client:302) |
| Lost egg under a Hill | hills/server:432 | when opened | - |
| Lost egg in a mouse hole | tasks/server:406 | when finished | worked out **on entering** (tasks/client/Egg:20): fault 6 |
| Dew | dew/server:31 | when asked | both sides compare the day |
| Dreams: stars of a floor, treat, sewn quarter | dreams/server:523, :232, :785 | when paid | bed asks Opening live |
| Cups, small cup | folk/server/Cups:366, :441 | when asked | live |
| Gifts, swaps | folk/server/Swaps:293 | when asked | - |
| Nine fires | folk/server/Camps:102 | **at the turn**, looked at each step | the fire moves: fault 5 |
| Jar at a fire | folk/server:321 (against the day of the fire) | when won | client:202 |
| Scenes at the gate | home/server:1564 | **only at login after ten minutes away**: fault 1 | home |
| Presents "once", light found, visits | home/server:1439, :1452, :1908 | when asked | - |
| Letterbox | home/server:1118 | when posted, old ones cleared | Box:40 |
| Egg in a bed | nests/shared/Rules:246 (next 05:00) | when asked | live |
| Friends' night | friends/server:504 | login and every minute | live |
| Wild guests (three days) | wild/server:731 | **each minute, live** | herd leaves when nobody looks |
| Own day under the blanket | wild/server/Blankets:61 | each second, live | live |
| First cap of the day | caps/server:233 | each second, live | live |
| Duels, beaten champions | ring/server:613; hold/server:188 | when asked | - |
| Toon reel, sky; the toe and the jar in Jelly | toon/server:67, :208; jelly/server:74 to :172 | when asked | live (jelly/client/Sock:131) |
| Press, parcels | work/server/Press:172 | when asked | live |
| Tailor's offer | hero_studio/shared/Rules:129 | when asked | worked out only when her save changes: suspicion a |
| Night: what is paid | night/server:568 | when paid | live |

### Once a week (Saturday 05:00)

Champions folk/server:255, :285 and hold; belt folk/server/Cups:354; shop hero_studio/shared/Rules:110; piece of a guest home/server:193; dream of the week dreams/server:267 (fault 7); wonders' plan hills/server/Marvel:264. All when asked; land's Hem:99 and Lost:39 follow a rhythm of weeks.

### Once a land day (24 minutes)

Games, boo, hitch, race tasks/shared/Rules:124; work rounds work/server/Day:405; wild meetings wild/server/Meet:327; crumbs/server:54; clouds/server:601; plush/server/Hunt:176; noses mount/server/Noses:89; Muchlings: sack, team and **road** folk/shared/Rules:83 (fault 4); chord lines chords/server/Sites:73 (suspicion c); dusk every third dusk/shared/Visit:26.

### At 00:00 UTC

pulse/server:213; odd/server/Back:151; odd/server/Lamp:99, :116; leap/server:102 (fault 8).

## content/Opening.luau: who asks, and does it appear?

| Row | Who asks | Server that runs since yesterday | Same for all? |
|---|---|---|---|
| dusk (7) | dusk/server:118, each step | appears | yes |
| night (14) | night/server:366, client:179, :235 | appears | needs step 3 of her ranch; guests come along |
| small cup (28), great cup (112) | folk/shared/Rules (cup) | appears | own day 8 and three winners: meant so |
| dreams (35) | dreams/server:780, client/Bed:184 | appears | own day 15; guests come along: meant so |
| caps for all of them | caps/server:175 | appears the same day | yes |
| lands (21, 42, ...) | boot/server/Main.server:24, **once per server** | **does not appear**, fault 2 | **no**: other server, other world |
| shops (77) | nobody | nothing to open yet: only pure rules exist | whoever builds them must ask |
| `Opening.due` (invitations one at a time) | nobody, only its spec | - | - |

No land after the first three is built (`built = false`), so day 21 as it stands opens nothing at all.
Two players on one server always see the same release day; what differs follows from their own day or their ranch, as designed.

## Faults, worst first

**11. Certain, red. Not of midnight, found on the way.** A friend who leaves a dream of the week while another dreams on makes the server stumble: dreams/shared/Solver:69 reads `kit.calls`, and `Weekly.kit()` (dreams/shared/Weekly:49) has none; 26 first floors of 26 weeks gave 61 errors. She is awake, but reads "Something went wrong"; when time is up for two, one error for each. The weekly spec puts `calls = {}` in itself, so it never saw it.
Cure: `calls = {}` in what `Weekly.kit()` gives back.

**1. Certain, red (two cases).** The two scenes at the gate (home/server:1564, called only from `wake`, :1658) come after a login that was ten minutes away or more. Online from 04:30 or for 26 hours: today's two presents never come. Left at 04:59, back at 05:01: none either. Scenes of yesterday that she only helps with after 05:00 use up today's.
Cure: remember the day in the session; when `Calendar.day` is another one and she is not at her ranch, call `prank(player)` again (a look each minute is enough); in `helped` book the day on which the scene was laid.

**2. Certain, red with `painted` set to built; bites on the first day a land opens.** A server from yesterday keeps the land folded (Main.server:17 says so on purpose), but nothing tells the players: `Opening.next` leaves out a row whose day has come, so the number of mornings on the map (hud/client/Screens/Map:97) vanishes and the land stays folded. Friends on a newer server have the land, other guests and other champions (`Calendar.guests` and `champions` follow from `Lands.open`). A full server may live on for days.
Cure, small: when `Opening.open(land, now)` and not `Lands.open(land)`, the map says "Open on a new server" with a button that joins one. Cure, whole: on the Saturday the old servers move their players on, at a quiet moment (this needs a teleport to a new server, which the game does not do today; look at core/server/Handover first).

**3. Certain, red.** home/server:223 asks Roblox once for each pair and never again. Two children who become friends in the game stay strangers to each other's ranch on this server, also after a rejoin: no lantern, no face on the map, not side by side, and wherever home asks for friends at the gate.
Cure: forget all pairs of a player when she leaves (that ends the growth of the list as well), and do not keep a "no" longer than a minute or so.

**4. Certain, red.** At every land midnight, each 24 minutes, all Muchlings on the road are suddenly somewhere else: drip 828 studs, nib 1026, tuck 510 (folk/server:98, folk/shared/Rules:83). Whoever walks beside one sees him vanish.
Cure: let the road of the next day begin where the old one ends, or let him creep into his sack for the last seconds and out of it at the new place.

**5. Certain, red.** The fires move at 05:00 (folk/server/Camps:102). Whoever sits at one in a row from fire to fire loses the row: Rows:104 measures to the new place. If she is in a fight just then, the row ends right after it.
Cure: leave a fire where it is as long as somebody has a row at it, or end the row without counting it as lost and say why.

**6. Certain, red.** The lost egg lies in the hole, she sees it at 04:59, comes out at 05:01 and gets nothing: tasks/server:409 asks for the hole of the new day.
Cure: give `Rules.egg` the time at which she went in.

**7. Certain, red, seldom.** Saturday 05:00: she dreams the new dream of the week, then goes along in a friend's that began before five. On waking dreams/server:267 to :274 writes last week over this one and her depth of the new week is gone from the save.
Cure: write `save.week` only if `row.week >= save.week.id`.

**8. Certain, red, small.** The kernel's day ends at 00:00 UTC (core/server/Context:256), the game's at 05:00. Thanks and lamp of odd and the limit of leap come back five hours before all the rest. Pulse counts a day only at login: 26 hours online are one day, and two evenings around 00:00 are two.
Cure: `Calendar.day` in odd and leap. Pulse may keep UTC, as Roblox's own numbers do.

**9. Certain as a rule (red), hardly to be met.** `days[kind] ~= today` pays again when the clock steps back over 05:00, or on another server whose clock is behind: day 8, 7, 8 pays 500 three times. It takes two payments within those two seconds. Nothing breaks. caps (`day > save.day`) is safe.
Cure: `>=` in hills/shared/Pay:16 when it is touched anyway; not worth a round through all systems.

**10. Certain, the first one red, small.** Lists that only grow while a server lives: mount/server/Noses:31 `paid` (a line for each pair that ever touched noses); home/server:123 `friendly` (each pair that ever met: the largest) and :129 `visited`; folk/server/Asks:148 `_left`; mount/server:456 `lets`. About a hundred bytes a line: some megabytes after days, no danger to a server.
Cure: take her lines out when she leaves; `visited` and `paid` can be emptied at the turn of their day.

### Suspicions, not proven

- a. Tailor and shop open over 05:00: the screen keeps yesterday's pieces until her save changes (hero_studio/client/Screens/Tailor:67); sewing one of them is refused.
- b. A champion fight that begins on Friday night and ends after Saturday 05:00 counts for the new week (folk/server:285), so the new champion pays nothing more.
- c. The line of a chord moves at land midnight (chords/server/Sites:74), perhaps in the middle of a chord.
- d. A cord with her hand on it before 05:00 and the wonder after it: that was today's pull (Marvel:355).
- e. An egg put to bed at 04:59 hatches at 05:00 (nests/shared/Rules:246). Perhaps meant so.
- f. A server whose clock is behind at 05:00 writes yesterday's team over today's on the shared shelf (folk/server/Camps:96); servers started later may then show another team. Cure: `now.day >= day`.

## One helper?

Not needed now, and not built: only fault 1 would be cured by it, and that system can look at the day itself. The others each need the time at which something **began**, which no message gives. If more places want it, this is the contract:

    topic   Kernel.DayTurned, no player, { day, was, week, newWeek }    owner: the kernel (packages/Contracts Topics)
            published once each time Calendar.day(ctx:Now()) is greater than ever before on this server, looked at once a second
            never at the start of a server, never backwards; was = the day before (may lie more than one back)
            whoever hears it may pay nothing: it only lays out new things; what pays goes on asking the save
    ctx:Today() -> n    the greatest Calendar.day this server has seen; takes the place of ctx:Day()
