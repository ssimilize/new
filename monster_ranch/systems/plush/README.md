# Plush: what Plush Hills asks of the hands

Page: `design/wild/lands/plush.md`. Gate: `design/wild/BUILD.md` 6. The land's ground and things are `land`'s; here is what happens there.

**One verb: take the cord in the mouth and walk.** Nothing to aim, no beat, no bar. How far it comes is a question of size: a kitten pulls 0.2,
a horse 1, a house 3, a hill 8, friends set down beside the hook pull with her. So the same cord says something else to every size, and turning
large is the answer one can see. **And holding on is dangerous fun:** what is stretched wants back. Whoever turns small on a taut cord flies with it,
further the larger he was. Every bell rope and washing line is a slingshot; no goal, no reward, no text.

| What | Where in the code | What it asks |
|---|---|---|
| 20 cords | rows in `shared/Config`, rules in `shared/Pull` | zip: a house half of it (enough for a kitten, 18 seconds to turn small), a hill all of it. Sock: ten bodies' worth. Thread: only a kitten, else it slips |
| the footprint | `story` | our three cords there only ring; kitten, horse and house together are the story's |
| hide and seek | `shared/Seek`, `server/Hunt` | the rabbit under the quilt wakes and looks: sit still behind something, or be found and laugh |
| the mouse on the zip | `shared/Slider`, `client/Slider` | runs along with the zip and thinks that he pulls; alone he tries every five seconds |
| the quilt about the zip | `shared/Quilt`, `client/Quilt` | both halves go apart as the zip opens, picture and wall; a house that pulls is carried on the padding (it does not fit between them), a hill wades. `tests/quilt` walks it with every stuff on the true shapes |
| the lining | `shared/Lining` | under the zip: pockets, lint, a knot at the end that opens her chin. Only for kittens; whoever grows bursts out |
| pals | `shared/Pals` | the sheep in the tower shakes herself, the bear hugs who sits still, the turning mobile lifts one onto its cloud |
| up the three friends | `plush/scarf`, `shared/Pals` | plush climbs the scarf on the west side, every size; the pig wobbles and is glad; on top whoever sits still goes up and down on the needle and sees the open lands; the chick tells everybody |
| the toe | `shared/Kick`, `plush/plaster` | rub, it curls, every size gets another kick, a hill a hug. Up the plaster on her sole one gets under the toes: there it tickles twice as much |
| the washer | `shared/Wash` | seven rounds, hold on at the jerk of each; every one held throws further. Out at the back, plush |
| **the game is over** | `shared/Slope`, `server/Sledges`, `client/Slope` | once a week, before she counts: she sits up, and for three minutes the quilt is one slope from her lap to Toon. Whoever steps on it is pulled up and sledges on a hat, a spool or a bear. The heavy one is faster, the small one flies higher; a tap just before a seam throws one high |
| the giggle | `shared/Giggle`, `client/Wave` | every four minutes, and after each kick, one wave from feet to pillow: it throws whoever is small |
| the sheep | `shared/Tug` | walk while they get their breath, stand while they heave: a hill alone wins only like that |

A new cord is a row. What it does at its end is a function of the name `does` in the server's `Does`.

## Decided here

- The wall behind the sleeping rabbit is a quilted headboard (`plush/headboard`, here because WorldPlush is full); land places five of them along the ridge.
- A cord pulls only as far as it is taut: whoever stands beside the hook holds it, no more. The leash is measured from her mouth (`Config.WIDE`).
- A cord that is held does not creep home; only letting go lets go.
- The washer wets by `mount`'s own bath: she is put into the drum at height 0. If `mount` gets a call for it, that line changes.
- The giggle is a top of `land` (`RegisterTop`), like a Hill that lies there: no `Land:Lift` is needed. Terrain cannot move, so a roll of quilt runs along.
- The slope needs no button either: half a second on it, and a fold pulls one up to her lap. At the end one gets off in Toon and is free; back on it, and it goes on.
  Nobody begins in its last 36 seconds, so everybody is down before it falls. Under it one rides as ever. A hill is too heavy for a sledge; he holds the view.
- What the needle shows are the lands that are open (`Lands.open`); in the first release Toon and Jelly, later Foil and the Moon as the page says.
- `Plush:Under(player)` is the side door into the lining (the loop on the patch, lane barons). A house does not fit.
- The toe needs no button. Whoever rides about under it tickles.
- **Carried off** (way 11, `Mother`): from 7 to 9 a Pengling as tall as a house looks under the hats beside Uncle Floe, for whoever knows twenty families (the page says
  forty; the other ways ask for half as well). Kittens who sit still for 2 s, three at most, ride on her feet, 24 s and one leap. Her nest is on the bear's **head**,
  not his shoulder: his head is as wide as he is, there is no room beside it. In the nest she is free: whoever walks over the edge has jumped off. The wishes, always in
  this order: eat (tap), be washed (a kitten that keeps still), be big once, be small again, sleep.
- Her whisker starts a small round of hide and seek at any time. The great round is the wonder of the land (`content/Wonders` says when) and pays once a real day; it laughs first, and that wave carries everybody to her face.
- Sitting still behind a thing for 40 s makes one giggle once; after 65 s one is found anyway. So nobody wins by going to make tea.
- Footprint and sewing belong to `story`. What this land once had of the footprint is gone.
- The sheep of the tower goes by the clock, the same for everybody: she looks for 1.8 s, then shakes for 3. What is of plush sticks to her.
- In the washing machine a tap counts from when the finger came down (0.4 s late at most), and just after the jerk it still belongs to that round. While it
  counts, a finger of light taps on the glass.
- Who came late to hide and seek, or lay under the quilt, gets the share of the looks she was in the game for.
- Who sits behind somebody falls through the zip too, onto her own feet. Whoever is taken out of the land from down there leaves the lining.

## Not there yet
Cords, rope and ducks drawn from `land`'s recipes. Nothing has been seen in Studio yet. Played: the bot tour `labs/plush/tour` does all nine stops on
the servers of the whole game (24 Dec).
- The nest of the mother and the end of the hug lie on the cloth of the bear's head: `lune run labs/plush/head` measures it, `tests/mother` keeps it. The room under the quilt is drawn without the engine by `python labs/plush/room.py`.
- Whoever has her in the mount (`Mount:Take(why, lost)`) may lose her: a ride (`client/Rides`) then ends by itself and touches nothing.
