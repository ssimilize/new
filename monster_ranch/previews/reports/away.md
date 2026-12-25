# Somebody stays away and comes back

25 Dec 2026, 01:10 to 01:40Z. One night (12 h), three days, two weeks, three months.

- **run** = seen in `core/tests/Away.spec.luau`: a save as of day 5 (42 friends, home step 5, four at work, three eggs, a guest with a present, a sack, a light in the bowl), left on one server, joined on a fresh one. The server for all four gaps, the real client for 12 h (120 s), 14 days (30 s; with the bowl 70 s) and 90 days (45 s).
- **read** = from the code only.
- Seconds count from the join. The client part needs about six seconds from her gate to the first film in the test mock (until the yard has settled); on a phone that stretch will be different, the order will not.
- The tree was moving. Line numbers are of 01:35Z.

## In short

1. **Nothing she owned is lost, with one exception** (fault 1), and nothing piles up without end. A join costs the same after three months as after a minute.
2. **It is loud.** Without a light in the bowl five things speak in the first 20 seconds, with it six; the brief wants one. After that it is quiet: nothing new speaks until second 120, only the light on her shoulder flies ahead.
3. **Three months look exactly like one night.** The same film, the same four lights, the same two pranks in another costume. No line of code asks how long she was away beyond "more than ten minutes" (`home/server/init.luau:1652`). Nobody has missed her.

## What a save does with the time

| What | What she finds | Lost? | Piles up, or all at once? | |
|---|---|---|---|---|
| Work, crates (`work/server/Day.luau:245-267`, `Tables.run`) | Four finished works, crates as full as a lamp of 6 h makes them (step 5) | No. The morning is kept in `save.woke` until she has seen it | No. After 6 h everything stands still: 12 h and 90 days give the same crates | run |
| Eggs in bed | Ripe: one after a night, both after three days. They wait for ever | No | No, one a game night and never more than beds | run |
| Egg on her back | As warm as she left it; it asks for something in the first seconds | No | One wish | run |
| Egg that hops after her | Yesterday's wish has run out, so it "yawns and shakes itself" at once | Its wish | Fault 5 | run |
| Dew | New every day, up to five wait | No | Capped | read |
| Light in the bowl | Somebody sits in it after 2 h; it comes to her at second 6 | **Yes, in one case: fault 1** | One | run |
| Lights lent out, or at a gatepost | Back in her hand. They live in the session only | No | | read |
| Things made large at home | As large as her own lights carry them | A size that was only lent, for good (`home/server/init.luau:2155-2163`). It would have sunk in 90 s anyway | | seed: run, rest: read |
| Seeds | After three days a flower | No, but nobody sees it bloom: fault 6 | No | run |
| Guests | Whoever has a present waits with it; the others are new | No | At most three or four, one round of six hours however many have passed | run |
| Wishes at home (village) | The one at the gate comes within 15 s of the join, each guest has one | No | One of the folk, never more | run |
| Sack | Still tied, at her gate | No | But nobody says so: fault 4 | run |
| Caps, 90 sunrises | One cap at the most: sunrises slept through are over (`caps/server/init.luau:223-247`). It flies when she rides out | No | No | read, save: run |
| Blankets (`wild/server/Blankets.luau:61-80`) | Their days go by the calendar since her first day, so after two weeks most knots and after three months all are loose | No | All at once, but each opens only when she comes near | one of them: run, rest: read |
| Tailor, shop | One piece a day, one a week | What is beyond three (`Wardrobe.WAITS`). Said nowhere, and rightly so | Capped at three | read |
| Letters, gifts by post | In the letterbox, no end | No | Box holds 12 | run |
| Swaps | In the list | To swap back ends after 24 h by the clock (`folk Config.BACK`), also when she was not there | 20 rows | read |
| Row of fires | Starts at none, the best stays | By design, also after five minutes away | | read |
| Champions, tasks, night, dreams, chords, week, wonders | Pay again; one round, not one for each day | No | No | read |
| Prints that fill (ponds) | Full | No | No end | read |
| Giant at home | If he wanted to get up, he does within 20 s: fault 7 | No | Once in a life | run |
| Her ranch | Perhaps another place in the land than last time (`claim`), as at every join | No | | read |
| Release clock (`content/Opening.luau:34`) | `ZERO = nil`: no date, so nothing has opened meanwhile. When there is one, `Opening.due` gives one land, the next seven own days later. **No system calls `due` yet** | No | No | read |

`design/wild/DAY30.md:55` says that one egg has hatched each morning meanwhile. The code lets them all wait, which is better: she sees them hatch. The page should be changed, not the code.

## Her first two minutes, as the code does it

### One night, no light in the bowl (run, 120 s)

| s | |
|---|---|
| 0 to 2 | She stands at (0, 60) in the middle of Toon |
| 2.0 | Put at her own gate, looking out (`Mount.Put` "home") |
| 6 | A cheer: those at home who are smaller than a house and within 34 studs run to her (`home/client/World/Folk.luau:277`) |
| **8.4** | **Film one** takes the camera (`Work.Morning`, the short one): the kitten on the mill opens an eye, everybody comes to the gate, small things fly onto the line |
| 11.0 | Nine treats fly into her bag at once |
| 13.0 | Film one ends, **film two** begins in the same moment (`Home.Wake`) |
| **13.6** | Light one: the guest with the present waves, 2 studs from her |
| **15.0** | Light two: somebody is stuck in a pot, 32 studs |
| **16.6** | Light three: they have built her out of a broom and a pot and dance round it, 14 studs |
| **18.0** | Light four: a ripe egg rocks, 82 studs |
| 19.6 | The camera is hers. The four lights stay until she has been there |
| 39.5 | The light on her shoulder rings and flies ahead; again at 61.5, 83.5, 105.5 |
| 120 | Nothing else. No panel has opened, no line has stood on the glass |

She can move from second 2 to 8.4 and from 19.6 on; a finger anywhere ends either film. The nearest thing to do, the guest, is 2 studs away.

### Three days

The same to the second (server run, client not filmed). Light two: somebody is up on a pile and does not dare to come down. Light three: all cushions on one pile. Both eggs are ripe, and the seed is a flower; nobody says so.

### Two weeks (run, 30 s), three months (run, 45 s)

The same to the second. Two weeks: a ball of wool, and the one made of a broom. Three months: a ball of wool, and pies in a row. The one difference in her life is out in the land, where the blankets are loose.

### Any of them, with a light in the bowl (run, 14 days, 70 s)

| s | |
|---|---|
| 2.0 | At her gate. The bowl stands 9 studs away and reaches 16 (`wild/shared/Config.luau:27`) |
| **6.0** | **A stranger is in her arms.** She has touched nothing, seen nothing and does not know who it is |
| 6 to 28.5 | The holding, until it ends by itself |
| **29.0** | It has joined her: a piece for the hero, three memories. In the same second **film one** begins |
| 34.0 | Film two |
| 34.5 to 41.5 | The four lights |
| 44.0 | The camera is hers |

The guest she lent a light for is the best thing that waited, and it comes before she has opened her eyes.

## What is wrong, worst first

1. **A light in the bowl can bring nobody.** `systems/wild/src/server/init.luau:377` asks for `Nests`, which is missing from `OptionalDependencies` (line 58), so it throws. `Bowl.luau:147-151` has emptied the bowl and set the rest of two hours before. Whoever knows the three of the bowl gets nothing, and the one second step of Wild stops half way. The same line serves every way that brings somebody she knows. The edit was made at 01:09Z by whoever holds `wild` and is not committed; one word mends it. Until then it is the only real loss.
2. **The bowl does not wait for her** (`Bowl.luau:139`). It asks how near she is, and she wakes beside it.
3. **Five things in 20 seconds.** `home/shared/Config.luau:62` allows four, as `DAY30.md:54` and `NUMBERS.md` 20.11 say, and the film of the work comes on top (`Wake.luau:168-176`). The pages and the brief contradict each other; somebody has to decide.
4. **What matters does not get a word.** The first four that answer are heard, in the order in which systems start: guest, prank, prank, egg (`home/server/init.luau:1612-1618`). The sack, the one at the gate and the bowl come after them and are silent on every full morning.
5. **The egg that hops is let down by somebody who was not there** (`nests/server/init.luau:562-565`): the first thing it does is to yawn at her. It is the only place in the game that comes near to a reproach.
6. **The flower blooms before she can see it.** `sprout` in `PlayerAdded` publishes `Bloomed` while her client is still loading (`home/server/init.luau:2165`, `1812`). Two days of light, and no moment.
7. **The one underneath gets up under the film.** Every 20 s of the server, not of hers (`home/server/init.luau:2106-2116`), so anywhere between second 2 and 20; 20 s later he walks off with her. Once in a life.
8. **The sign of every home on step 5 is broken**: `home/shared/Config.luau:42` asks for the icon `cut`, and there is none ("UI.Icon: there is no icon called cut", `core/client/UI/Label.luau:380`). Not about being away, but she wakes in front of it.
9. **Two seconds in the wrong place.** She is put at (0, 60) and only then at her gate. If the cover lifts early she sees Toon first.
10. **To swap back ends while she sleeps** (24 h by the clock).

## What I would change, smallest first

1. `"Nests"` into the optional dependencies of Wild (fault 1).
2. An icon that exists for step 6 of the home (fault 8).
3. The wish of the hopping egg: at join, a wish that ran out while she was away is simply taken back, with no `Sat` (fault 5).
4. **One word for "she is up": she has taken a step of her own since she was put at her gate, or 25 s have passed.** Home knows it and publishes it. The bowl, the giant and the one who comes to the gate wait for it (faults 2 and 7), and `sprout` tells its flower then (fault 6).
5. **One film, one voice.** If there was work, its film is the morning, and nothing is told after it. Otherwise the camera looks at one thing. All others get their light without camera and sound: `Wake:_end` does that already for whoever taps (`Wake.luau:138-140`). That is `TELLS` split into "told" = 1 and "lit" = 4.
6. **Who is told first**: a list instead of the order of starting: bowl, sack, ripe egg, guest, flower, whoever stands at the gate, pranks last (fault 4).
7. **Somebody has missed her**, from three days on. Everything for it is there:
   - The one thing told is always the prank `doll`: they have built her out of a broom and a pot and dance round it (`home/shared/Pranks.luau:23`). `Pranks.pick` needs the seconds she was away, which `PlayerAdded` already gets.
   - They drop it and all run: `Folk:Called()` (`Folk.luau:468`), what the bell at the gate does, once, from the whole yard and not from 34 studs.
   - Whoever of her team has the most memories arrives first and keeps beside her until she rides.
8. **Somebody has kept something for her**, from two weeks on: in the paws of that first one lies one thing, never more for more days. The best of what exists: the next piece of the tailor that waits anyway, else a picture of the two of them from the memories. No number, no "you were away for", no list.
9. **What has grown**, from three months on: the seed's flower has a second one beside it, and the doll of broom and pot stays in the yard as a piece she may keep. Both say "time has passed here, and it was good to us".
10. When lands open by date: the first morning after a gap shows one land (`Opening.due`) as the one thing told, and nothing of the other two that opened meanwhile until she has been there. Somebody has to call `due`.

Not to be built: days in a row, a sum of what she missed, a gift that grows with the days away, a letter that asks where she was.

## The spec

`core/tests/Away.spec.luau`, about 70 to 90 s on the busy PC, 25 green and 13 red.

| Green | |
|---|---|
| In all four gaps | nothing she owned is gone; what was under way is finished; the one in the bowl is hers (whom she did not know); no counter has run away; no warning; the first thing to do is in reach |
| | a join costs no more than twice a normal one (about 0.1 to 0.2 s for the first three seconds, no trend with the days) |

| Red, and so it should be | Fault |
|---|---|
| At most one speaks in 20 s: 6 do (four gaps) | 2, 3 |
| At most three in two minutes: 8 do (four gaps) | 2, 3 |
| The one who knows all three of the bowl gets something | 1 |
| The egg that hopped after her | 5 |
| The one underneath waits for the end of the film | 7 |
| On her screen: 5 speak in 20 s, without the bowl | 3 |
| On her screen: nothing breaks | 8 |

"Speak" = a film, a light with the camera on it, somebody put into her hands, a line on the glass, and what the server tells her out of itself (all of one second is one). If the pages win and four lights are right, the two numbers in the spec change and nothing else.

`AWAY_LOG=1` prints what happened when. `AWAY_CLIENT=<hours>` runs only the client for another gap, `AWAY_BOWL=1` with the light, `AWAY_SECONDS=120` for the whole two minutes.

Not looked at: two who come back together, a return into a full server, a save from before an update, a gap that ends in the first evening (the story has her then), and all of it on a real phone.
