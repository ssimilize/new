# Plush: what Plush Hills asks of the hands

Page: `design/wild/lands/plush.md`. Gate: `design/wild/BUILD.md` 6. The land's ground and things are `land`'s; here is what happens there.

**One verb: take the cord in the mouth and walk.** Nothing to aim, no beat, no bar. How far it comes is a question of size: a kitten pulls 0.2,
a horse 1, a house 3, a hill 8, friends set down beside the hook pull with her. So the same cord says something else to every size, and turning
large is the answer one can see. **And holding on is dangerous fun:** what is stretched wants back. Whoever turns small on a taut cord flies with it,
further the larger he was. Every bell rope and washing line is a slingshot; no goal, no reward, no text.

| What | Where in the code | What it asks |
|---|---|---|
| 20 cords | rows in `shared/Config`, rules in `shared/Pull` | zip: a house one yard, a hill all of it. Sock: ten bodies' worth. Thread: only a kitten, else it slips |
| the footprint | `shared/Print` | kitten, horse and house together; friends who stand there take their cord by themselves |
| the toe | `shared/Kick` | rub, it curls, every size gets another kick, a hill a hug |
| the washer | `shared/Wash` | seven rounds, hold on at the jerk of each; every one held throws further. Out at the back, plush |
| the giggle | `shared/Giggle`, `client/Wave` | every four minutes, and after each kick, one wave from feet to pillow: it throws whoever is small |
| the sheep | `shared/Tug` | walk while they get their breath, stand while they heave: a hill alone wins only like that |

A new cord is a row. What it does at its end is a function of the name `does` in the server's `Does`.

## Decided here
- A cord pulls only as far as it is taut: whoever stands beside the hook holds it, no more. The leash is measured from her mouth (`Config.WIDE`).
- A cord that is held does not creep home; only letting go lets go.
- The washer wets by `mount`'s own bath: she is put into the drum at height 0. If `mount` gets a call for it, that line changes.
- The giggle is a top of `land` (`RegisterTop`), like a Hill that lies there: no `Land:Lift` is needed. Terrain cannot move, so a roll of quilt runs along.
- The toe needs no button. Whoever rides about under it tickles.

## Not there yet
The leash (asked of `mount`; until then the cord slips from whoever runs too far), the zip that really opens, the lining under the zip, three friends on each other's backs, the
mobile as a crane, the bear's arms, underbed, hide and seek once a week, ways 6, 11, 12. Nothing has been seen in the game.
