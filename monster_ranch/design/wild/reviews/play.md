# Review `play`: the free part of the evening

Read on 24 Dec 2026, files as they lay in the folder. Only reading: no spec, no probe, no Studio. "Unproven" stands where I could not follow it to the end.
Lines are of `systems/`. What another review already has is only named here (thumbs 4: no way out; gong 3: the rocks and the hat den on a Hill; saves 11: 400 friends).

## Findings, the worst first

### 1. I ride away with the wardrobe (or the sleeper) on my back, and that place is broken for everybody (stuck, until the server ends)
`tasks/src/server/Kinds/Keyhole.luau:86-100`, `Bedtime.luau:46-59`, `tasks/src/server/init.luau:396-402`
Neither kind joins her to the place, so nothing ticks once nobody is within 260 studs of it. When somebody comes near again, the thing is where its carrier is now, in another land
or a dream, and there it is put down; picking it up again needs a second player at the place. Neither has an `Idle`, and `open()` only runs after a solved round.
Mend: in `Tick`, carrier or thing more than 200 studs away = back to its start (`row.out`, `place.x/z`); and an `Idle` that calls `shelf.Again` when a thing is not at its start. Lane: **games**.

### 2. Somebody lies on the bridge and does nothing: nobody else can play it (stuck, as long as she likes)
`tasks/src/server/Kinds/Bridge.luau:38-41`, `66-85`
Only holding to the end, a body that is too short, or leaving the server ends it; the cork next door frees her after 9 s (`Cork.luau:146`). `sheep_bridge` is part of the first evening.
For everybody else the prompt is simply gone. (That she herself finds no way out is thumbs 4.)
Mend: note the time of the last `Act`; after 15 s without a hold call `up()`. Lane: **games**.

### 3. I left the race, and for three minutes no other activity lets me in (stuck for a while)
`tasks/src/server/Kinds/Race.luau:25-32`, `tasks/src/server/init.luau:488`; client `tasks/src/client/init.luau:72-74`
Riding away does not end a race; Copy does it at `Plan.FAR` (`Copy.luau:59`). Until `LOST` = 180 s every `Begin` that comes is refused, and the refusal is not shown (finding 5).
Mend: in `Race.Tick` free her when she is far from both the last gate and the next one; the cross of thumbs 4 for the race, too. Lane: **games**.

### 4. Look-out: I tap two glitters quickly, it says three of three, and I am still up there (stuck for up to 180 s)
`tasks/src/client/Kinds/LookOut.luau:173-192`, server `Kinds/LookOut.luau:17`, `79-89`
The phone counts a find at once; the server refuses one that comes less than 0.5 s after the last, and `shelf.Act` drops the answer. The glitter is gone on the phone, so it cannot be tapped again.
With more than three sights a fourth tap saves her, though nothing says so; with exactly three only the 180 s end it, and there are no stars.
Mend: the same 0.5 s in `_tap`, or no pause on the server (rate 6 is there already). Lane: **games**.

### 5. I tap the paw and nothing happens (not understood)
`tasks/src/client/init.luau:72-78`; `core/client/NetClient.luau:129-140`
`Begin` and `Act` throw the answer away, and the kernel shows nothing by itself. So "Somebody lies there already.", "The rope is full.", "They hide already.", "Go a little nearer." and "Not just now." are written, but nobody ever reads them.
Folk and nests do it right with their own `ask()`.
Mend: in `shelf.Begin` show the reason as `Hud:Toast`; `Act` may stay silent. Lane: **games**.

### 6. My egg wishes for company, the other player has left, and it wishes for that for ever (stuck, for this egg)
`nests/src/server/init.luau:585`, `666-698`, `639-646`
"egg" is offered because another egg is within 300 studs. When that player goes, the wish stays: in another land it is kept (branch 681-684), and stroking thinks anew only when there is no wish. No further wish is granted then,
so it takes the full time and hatches with less; alone on a server nothing helps. "sky" is the same when the giant leaves, until that weather happens to come.
Mend: in `wishing`, when `may(...)[wish.kind]` has been false for two minutes, `think` again. Lane: **folk** (nests).

### 7. I am in the middle of the burrow, and suddenly I stand outside and all is as before (lost: the round)
`tasks/src/server/Kinds/Hole.luau:100-111`, `Hat.luau:80-92`; also `Copy.luau:59`, `Race.luau:30`, `LookOut.luau:95`
`LOST` = 180 s counts from the beginning, not from the last thing she did. A child who looks around in her first hole is thrown out without a warning, and `fresh` gives her another burrow with all doors shut.
Mend: set `this.at` anew with each door, round, gate or find (the race needs its own start time for the clock); a yawn 15 s before. Lane: **games**.

### 8. I come out of the mouse hole with my stars, and my hero shrugs (wrong)
`tasks/src/client/init.luau:159-167`, `hero/src/client/Feels.luau:46-48`, `core/client/Hero/Mind.luau:56`
"Ended" calls it solved when `open[task].till` is set. Hole, race, look-out and copy pay with `Finish`, which never sets `till`, so each win there is told as "missed" (a shrug) instead of "won".
Mend: remember the task of the `Solved` message, publish "Ended" one step later, and count it as solved if either says so. Lane: **games**.

### 9. The cork: the white hand says "hold", I hold, and he never moves (not understood)
`tasks/src/client/Kinds/Cork.luau:361-375`, `327`; server `Cork.luau:144-157`; `shared/Kinds/Cork.luau:18`
Three lights must pull. A kitten or a horse alone may take the rope, the hand goes on teaching "hold", and only the missing creak and dust tell her that it does not count.
She can do it with three lights (as a house), but nothing says "bigger".
Mend: while my finger is down and all who pull have less than `LIGHTS`, let the ghost point at the house on the ladder; `Big:Tap` must then work on the rope (`big/src/client/init.luau:280` stops it while she is busy). Lane: **games**, with body.

### 10. I helped to cure the hiccups while my hands were full: a new friend, and nobody told me (reward invisible)
`wild/src/server/init.luau:329-332`, `friends/src/server/init.luau:239`; e.g. `jelly/src/server/Hiccups.luau`, `cured`
When `Hold:Offer` refuses (busy, or somebody in her hands already), the friend joins at once. `Friends` fires "Joined" to her phone, and no client listens to it: no picture, no sound, only one more in the album.
Rare, because it needs a helper who is busy. Mend: friends client: on "Joined" a toast with the face and the sound of a gift, unless Hold or the hatching has just shown it. Lane: **wild** (friends).

### 11. The seesaw throws me, I land, hang for a moment, and get no stars (lost, unproven)
`leap/src/client/init.luau:128-136`, `leap/src/server/init.luau:146-155`, `135-142`
The phone tells the landing once and sets `told` before it has the answer. If the server finds it too early it refuses, and then keeps her "leap" until `LATE` has passed and pays 0.
The margin is about 0.3 s, so it needs a line whose delay jumps. Mend: on a refusal ask again after 0.4 s, twice at most. Lane: **tools** (leap).

### 12. The parlour behind the keyhole costs time in every frame (slow, unproven)
`tasks/src/client/Kinds/Keyhole.luau:149-170`, `189`
In each frame every thing is placed anew and its idea veiled anew with another transparency, for as long as she is within 420 studs, and also when all is done. The mouse walks 0.3 studs a frame, so at 30 frames she is half as fast.
Mend: veil ten times a second and only within 120 studs; `most = 18 * dt`. Lane: **games**.

## Read and found sound

1. **Pay:** once a game day for each place (`Tasks:Finish`), once a day or week for folk, camps and cups, once a day in Plush (pockets, chin, seek), the Bell and the toe, once a flight for the leap. I found no way to be paid twice.
2. **With what a newcomer has:** hole, hat, keyhole, bedtime, race, bridge and cork go with three lights and Mama; no family or stuff is asked for. The look-out needs a hill, so borrowed lights. Cork, seek, dash, sumo, trail and scales reset themselves; leaving the server frees every place.
3. **Folk and village:** a sack waits and moves home, a swap is all or nothing, Mama and the last friend stay, losing makes a Muchling easier. A wish at the gate waits until it is met; the three that cannot happen yet are passed over (`Config.SOON`).
4. **Plush and jelly:** the lining lets go of whoever is elsewhere, too large, or through; the Bell has a door, and burst pearls come back on the floor; hiccups pay everybody who helped and whose way is open.
5. **Powers, stowaway, ways:** a chain ends after six steps, airs are capped at 16, a refused cast takes its picture back; the stowaway survives the night; the lost baby and the bowl wait and pay once. Read only in part: clients of village, stowaway and nests, the shows of the powers.

## The two questions

- **The same in the hands:** the mouse hole and the hat den: both times in as a kitten, a closed room below, and one slides a thing until it has the right size.
- **The best one:** the pancake sumo: the streak of butter shows where he will go, so growing and shrinking is a decision each second, and whoever loses is at once in the next round and has lost nothing.
