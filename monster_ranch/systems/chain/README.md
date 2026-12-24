# Chain: things that set each other off

Touch a thing at a home and it does its act; what stands behind it hears that and does its own. Bricks fall, cannons shoot, gongs
wake doors. The page is `design/wild/home/BUILDING.md` 3, 4 and 7, decisions in `design/wild/HOME.md`.

## How it works
1. `shared/Verbs`: one line for each finished piece: its family for the Suction Night and its verbs, the most important first.
   A verb hears some of six signals (push, body, sound, light, wind, water) and says one. Things of the lands go by `home/Kinds`.
2. `shared/Chain`: `run(pieces, start)`, pure. Server and every phone get the same row out of the same list, so one message of
   a few bytes shows it to everybody. Nothing is simulated: a fall is a hinge.
3. `server`: keeps the first touch, pays 15 stars once for each kind of thing, remembers the row with the most kinds (`best`).
4. `client/Row`: plays it as a function of time; getting up is the same film backwards, four times as fast.
5. `client/Brick`: the brick with three faces, given to home through `Home:Rows`.

## Rules one feels
- A thing topples what is at most **four times as high**; a tower counts with all it carries and falls as one. Too heavy: *tink*.
- It falls towards its neighbour, and round a curve up to 50 degrees at each step (a diagonal of the grid counts). Two beside each other: both go.
- Close together it is quick, far apart slow, so distance is rhythm. Each size has its octave, every third link the next note.
- A small thing on a large one stands on a table: tickle it and the table stays. The last one falls off the edge.

## Adding a piece
A new row in `content/Decor` needs one line in `PIECES`; the spec names what is missing.

## Seen and not seen
Truth is in `status/tools.md`. Scene: `python tools/shot.py chain/bricks --size 568x320 --scale 1 --strip 6`.

## What a chain earns
`client/Honours`: a flag for each different thing over the gate (24 at most), a bow on the first link, from 20 flags on a golden brick;
everybody sees them (`global.Chain.best`). `client/Paw`: a hill that would fall on the neighbour is caught at 64 degrees and pushed up again.

## Not built yet
The freeze clapper that holds a chain for four beats, a chain that ends at its own first brick.
