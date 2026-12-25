# Train

Baron Most's suction train (`design/wild/MORE.md` 5). After every fifth gong (95 minutes) he comes to one of the open lands, lays his rails in front of himself, eats them
up behind and carries off the bigness of a whole village.

## What happens
1. He whistles far away, comes out of a tunnel that two Muchlings have painted on the air, and passes the village slowly: one house after the other shrinks
   and flies into his funnel.
2. Every light on the rails brakes him: three let him crawl, eight stop him dead. Whoever holds him gets help from the village, one every five seconds.
3. A horse hops onto the last platform, a kitten through the hole of the last wagon. Inside it is larger than outside: three wagons of six, then the engine.
4. The tricks of monsters down the wrong way: hic, hic, hic, and everything pops. The houses fly home, everybody on board is a hill for 90 seconds, he flees on
   a handcar as small as a shoe, his hat stays until sunrise.
5. If nobody stops him he goes after nine minutes. The folk hold up their tiny houses until sunrise; one light makes a house of it again.

## How it is made
- `shared/Rails.luau` is made: `sh systems/train/tools/draw.sh` draws it, `tools/map.py <land> build/labs/train_<land>.png` reads what stands there,
  `tools/route.py` lays the ring anew round everything (also round `design/wild/lands/TAKEN.md`), `tools/anchors.json` says roughly where.
- `shared/Way` the place of any stud of rail, `Run` how far he is (a row and the time, nothing is sent while he runs), `Visit` one visit, `Plan` the wagons,
  `Room` where the inside is: far below the land, at rest. Nobody has to balance on a floor that moves.
- A wagon: `shared/Wagons/<Kind>` (new, step, hint; bodies in, facts out), `client/Wagons/<Kind>`, a row in `Config.Kinds`.
- The jars have the key letter `r` (`r_<visit>_<n>`), the matchboxes `r_box_<n>`.

## The six wagons
| wagon | what one does | who should be big? |
|---|---|---|
| `sleep` | cross four pieces of floor between guards who snore | boards bear a kitten, ducks a horse |
| `jars` | slide three jars until every ring sits on its lid | the jars: their light is hers |
| `loot` | carry six things into a drawer and a trunk | as large as the thing |
| `upside` | walk on the ceiling, under hung tables and over windows full of sky | a kitten under the cloth, a horse from bar to bar |
| `kitchen` | catch six of what the cook throws over his shoulder | a kitten the cup, a horse the pot |
| `stoker` | he runs against the wall three times, and is pushed three times | small while he is wild, large while he sees stars |

## The client
- `init`: only what one sees from afar (pin, whistle, smoke). `Rolling` from 640 studs on, `Pop` its end, `Left` what stays, `Inside` with one module a wagon.
- A house that is drawn in: the real one is laid 300 studs under the land (`Land:Lay`), a copy flies. When the server says it is home, the real one
  comes back and grows as everything does.
- Whoever stands in his way is thrown by the client (`Mount:Fling`); the server only weighs lights.

## To look at it
- `sh systems/train/tools/look.sh sleep stoker` puts shapes together in ten seconds, without the game (groups in `tools/groups.luau`).
- Scenes: `train/story` (everything once), `train/wagons` (the other three), `train/boxes` (nobody came), `train/models`.
- `tests/Drive.luau` plays it with the real client and does what `Train:Hint` says.
