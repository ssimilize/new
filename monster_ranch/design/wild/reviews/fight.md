# Review `fight`: from walking up to a wild monster to the new friend in the hands

Read on 24 Dec 2026, with the files as they lay in the folder (ring's Show, Fighter and Ribbon, hold's Lap and friends had open changes). By reading
only: no probe, no spec, no Studio. All ten findings are followed through both sides; where a part of one is not, it says "unproven".
I found nothing that leaves a player stuck for ever.

## Findings, the worst first

### 1. I had won, pressed "leave" a second too early, and there is no friend (lost, rare)
`systems/ring/src/server/init.luau:553-568`, `938-941`; client `init.luau:245-252`, `346-352`; `Show.luau:906`
The server has decided the last clash 0.05 s before it is seen; the client sets `over` only after it has shown it, about a second later. In
between Leave still sends `Flee`, and `leave()` says `{ won = false }` without looking at `bout.phase`: no stars, no trust, nothing to hold.
On a pad B leaves in the middle of a tie as well, although "any tap" is a shove there.
Mend: `Flee` does nothing when `bout.phase == "over"` (the fight ends by itself in 1.4 s); client: while `show:Nosing()`, B is a shove. Lane: **ring**.

### 2. My house sits down with its three stars, and now my other two can only be kittens (wrong)
`systems/ring/src/server/init.luau:285-293` (`most`), `303-307` (`size`); `shared/Rules.luau:574-575`
Whoever rests keeps its size in Big, and so its lights. `hooks.size` sets the other one down only when `side.act == n`, but after a rest `act` is 0, and
then 2: it never happens before `out()`. With 3 Big and a resting house `most` is 0 for the rest of the fight, against an old hill or a
rival (no cup there) who still has all his bodies; the more she had put into the first one, the surer she loses.
Mend: in `hooks.beat`, for every uid in `result.rests` (not "foe", not in a cup): `Big:SetSize(player, key, 0)`. It runs before `_open` asks `most`. Lane: **ring**.

### 3. In the lake of Jelly the whole fight is played on the ground under the water (wrong)
`systems/ring/src/client/Stand.luau:124-131`, `144`; the same in `systems/hold/src/client/Lap.luau:63`, `638`; `content/lands/jelly.luau:6`, `38-39`
Swimmers are drawn at the surface (`wild/src/client/init.luau:283`), but Stand takes `Land:Height`, which is the floor: -14 in that lake. The herds
jellow 1 and 2 and tempestray 1 and 3 have their homes in it, so a horse (8 studs), the hero and the lens (5 studs up) stand under water; the
sixteen directions of `pick` do not help, since the foe's place stays where it is. How dark it looks is unproven, I have no picture.
Mend: `_height` = the larger one of `Land:Height` and `Land:Water` (then they stand on the water), in Lap too. Lane: **ring** (hold).

### 4. A friend helps me, and his monster stands right before the lens a second time (wrong)
`systems/ring/src/client/init.luau:324-336` (`hide`); `systems/mount/src/client/init.luau:920-923`, `1018-1096`
`hide` takes away the wild one and my own ride, not those of the others in this fight. His client puts his character at `Show:Hero()`, and mine draws his ride
there, in its real size. Both screens reckon the same place from the same row (exactly the same when the foe has the same body as we begin, else near by), so
a house or a hill stands 13 studs from my lens, and his hero inside mine. In a duel as well.
Mend: for every other side of the row put that rider's body far away too (Mount needs `Body(user)`), and give `Show:Hero()` a seat of its own by the
order of the uids. Lane: **ring**, the call in Mount **body**.

### 5. With a slow line I tap "house", see a house, and a kitten fights; it stays wrong through the next beat (wrong)
`systems/ring/src/client/Show.luau:391`, `499-506`, `942-958`, `1057-1076`; client `init.luau:122-133` (`swap`)
The thumb may answer until 0.2 s before the clash, the server listens until 0.05 s before: above 300 ms ping the last taps are refused. The
"no" comes when the phase is "run", where `Back` does nothing, and what the event says of my body is only read in "wait". Nobody puts
it right in `_next`, so the grey silhouette of the ladder is another one than the body I see. A late `Swap` is the same: its "no" is not looked at.
Mend: in `_next`, before `_dress`: for each person whose `event.sides[uid].body` is not `person.size`, `_pop` it to that. Better also: close the thumb by
half the ping earlier. Lane: **ring**.

### 6. The first fight: phone put down for a minute and a half, and the finger points at a house that always says no (not understood)
`systems/ring/src/server/Bout.luau:140`, `180-191`; `systems/big/src/server/init.luau:700-704`; client `Show.luau:350-363`
The lights she has shaken out are a loan of 90 s, but this beat waits without end and `most` is asked only when a beat opens. When they have flown
home the row still says "house", the finger taps it, and `SetSize` answers "You need more Big for that", again and again. Any other body still goes
through and then all is right, so she is not stuck, but this is the child that knows least.
Mend: while `bout.endless`, let `Shake` be called with a long time (`Big:Shake(players, key, 3600)`); `hold` gives them back when it is won, any other end must call `Big:GiveBack` itself. Lane: **ring**.

### 7. A friend joins a beginner's fight, and her last taps bounce back (wrong, small)
`systems/ring/src/server/Bout.luau:97-100`; `server/init.luau:654` against `show()` at `79-153`; client `Show.luau:1005-1013`
With the second player `bout.patient` becomes false, but `row.patient` is written once, in `open()`. So in her first ten fights her screen still holds the
beat open while the server has closed it: her tap there is "Too late", the monster pops back, and the clash is seen some tenths late.
Mend: in `show()`: `row.patient = bout.patient or bout.endless`. Lane: **ring**.

### 8. I set my friend down as a house to climb on; after any fight it is a kitten (wrong)
`systems/ring/src/server/init.luau:487-493`; `systems/friends/src/server/init.luau:485-501`
`out()` makes number 2 and 3 of the team small, whether they hopped in or not. Whoever has been set down (`Friends:Out`) keeps its size by
right, and it is still standing in the meadow as somebody's step when the fight ends or she runs away.
Mend: remember in `hooks.size` which ones hopped in and set only those down. Lane: **ring**.

### 9. The lasso pulls in my second monster, but I still see the first one (wrong, small)
`systems/ring/src/client/Show.luau:954-956`, `199-263`
`_dress` is called only in `_next`, and only when the row of the new beat is there. The clash comes at once, the row with the next flush (up to 0.1 s) and
on its way after it, so without a rest or a pop in between it is usually too late, and `Row` never makes up for it. The false one stands there for a beat.
Mend: in `Show:Row`, when `row.beat == self.beat` and the phase is "wait" and this beat is not dressed yet, call `_dress`. Lane: **ring**.

### 10. The last tie against a film monster: I see that I lose, the film runs back, and the picture is gone (not understood; Film is not in the first release)
`systems/ring/src/client/Show.luau:616-637`; `shared/Config.luau:37` (`OVER = 1.4`); `server/Bout.luau:589`
When the second try of film does not help it either, the clash is shown the wrong way round first, wound back, and played again: 1.7 to 2 s.
The server takes the fight away 1.4 s after the clash, so the true ending is never seen and `Ring.Ended` says nil.
Mend: in `_judge`, `OVER + 0.8` when `result.shows` or a side's `shows` is "film". Lane: **ring**.

## Read and found sound

- The tie: at 50, 150 and 400 ms the ring is met on her own clock, `PING` covers the way, and who taps first, never or twice is settled once; old plans are thrown away by `token`.
- Every end (won, lost, draw, run away, silent, line breaks, wild one removed, server closes) goes through `out()` and `finish()`: ride, camera, controls, ladder, heart and hud are given back once, the wild one is freed.
- Two at one wild one: `Wild:Hold` refuses the second and shows him Join; when the owner leaves, the fight passes to the helper with her stars, and the foe needs fewer.
- Lead and team cannot be changed in between (`Friends.blocked` while Mount says "ring"); second and third fights begin clean, the plants of the last one come home first.
- Hold: a shared one goes home only when the last hand opens, lost answers, 45 s and leaving in the middle all end in `_over`; the first friend comes along whatever happens.
