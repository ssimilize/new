# Kites

On a windy hilltop the hero holds the rope, and her monster is the kite. Its size is how it flies: a kitten shoots up and flutters, a horse lies in
the wind, a house sinks and pulls her over the grass, a hill sits down and she flies herself. (`design/wild/MORE.md` 7)

- Where and when: `src/shared/Config.luau` HILLS. A breeze of four minutes once a day of the land, and whenever a storm is over the hill.
- In: stand on a reel. Out: pull the thumb back for a moment, walk over the edge, the ribbon, or anything that takes her away.
- One thumb: the size ladder. Left and right walks ten studs along the hill and steers.
- What touches hangs on as the tail; the longer the tail, the calmer it flies and the later the rope tears.
- Trees and grass bow one second before a gust: a small one needs a horse, a great one a house. Too small: the rope tears, away into the hay, back in 4.1 s.
- A sheep has to be set down by way of the horse; from the kitten's height straight to the house it bounces.
- At the end the ropes run out, everybody goes up to the clouds, and the tail hangs on the line until sunrise.
- Pays 130 stars for each minute in which something was caught, four minutes a day of the land on each hill, then a tenth.

| File | What |
|---|---|
| `shared/Wind` | gusts and what flies past, from one seed; nothing of it is sent |
| `shared/Flight` | the flight as pure rules, the same on server and screen |
| `shared/Spot` | the eight places, the heaps, sunrise |
| `server/init`, `server/Folk` | who holds a rope, what is caught, pay, the line; children who fly while few are here |
| `client/init` | only the three cloth kites one sees from afar |
| `client/Hill`, `Kite`, `Mine` | the hill near by, one kite, and what only the holder has (thumb, camera, stream) |
| `client/Clip`, `Poses`, `Rope`, `Air` | how a monster lies in the wind, how she holds it, the rope, numbers to places |

Specs: `lune run scripts/runtime/worker -- systems/kites/tests/<name>.spec.luau`. Pictures: `python tools/line.py kites + shot kites/fly --size 568x320 --scale 2`.
