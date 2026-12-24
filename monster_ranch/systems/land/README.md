# Land

The Patchwork: what the ground is and what stands on it, everywhere.

Contract, cheat and budget: `design/wild/CONTRACTS.md`, section land. Messages: `src/shared/Contract.luau`. State and API: the headers of
`src/server/init.luau`, `src/client/init.luau` and `src/shared/Api.luau`.

## How it fits together

| File | What it does |
|---|---|
| `design/wild/lands/<land>.md` | the page: ground words, roads, places. `tools/pages.py` copies the words to `content/lands/<land>.luau` |
| `shared/Words`, `shared/Pages` | read the words; `Pages.MORE` holds free places for games that the pages do not name |
| `shared/Ground` | the pure height, slope, road and look of any x, z; the same on server and client |
| `shared/Palette` | which material and colour every kind of ground has, and what blooms in it. Terrain has 41 free slots and all are used: a new colour must replace one |
| `shared/Fold` | the ground of a land that is not open yet (`Lands.open`): a rolled hem at the border, cloud behind it. The needles, threads, stitches and who looks out of the cloud: `Things.seams()` |
| `shared/Tide`, `server/Ebb` | a basin whose water can go away for a while (the lagoon in the Long Breath): `Land:RegisterTide("lagoon", clock)` on both sides, `Land:Water(x, z)`; what floats goes down with it |
| `client/Roof` | rooms on the ground: no tufts in them, no rain on whoever looks from inside (`Land:Roof`) |
| `shared/Twelve` | the twelve kinds in each open land that have a golden rim |
| `shared/Air` | hour and weather as pure rules: which weather a land has, what the hour does to its light |
| `shared/Spots` | places by kind (home, gate, bath, hole, task, square, door, clear, gap ...) |
| `shared/Rows/<land>` | what stands where, in short lines; the words are explained in `shared/Things` |
| `shared/Things` | turns the rows into things with a number, a size and a key `t_<land>_<n>`; `Things.seams()` is the thread between the lands |
| `shared/Rows/homes` | the six presents that stand on empty home sites (`Things.presents()`) |
| `shared/Drawn`, `client/Drawn` | the ground near the eye once more, with clean edges and the line of its land; the terrain below changes colour in steps of 4 studs |
| `shared/Express`, `client/Express` | the Sheep Express on the dog, by the clock; `Land:Express(0..4)` is a car of it |
| `shared/Sizes` | generated: how large every recipe is |
| `shared/Dog` | the dog asleep around Toon's lake: his back is ground one can walk on |
| `server/Writer` | writes the terrain in slices, from the start outward, then sets the Workspace attribute `LandReady` |
| `client/Stream` | shows each thing as far as it is large, and swings it to a new size |
| `client/Grass`, `client/Hound`, `client/Far` | tufts, flowers and tiny things around the eye; the dog's body, breath and lids; the far shape of the map |
| `client/Sky`, `client/Lamps` | light and weather of the hour over the eye (`Land:Ask(hour, coat)` for pictures); lanterns that go on in the evening |

## Looking at it without Studio (from `monster_ranch/`)

    lune run systems/land/tools/check                           what stands in a road, in water, in something else
    lune run systems/land/tools/flat -- toon 30 24              free level places
    lune run systems/land/tools/beds                            level places of 145 x 145 for ranches that walk
    lune run systems/land/tools/ride all 5                      rides every road: where nothing new comes for longer than 5 seconds
    lune run systems/land/tools/skyline                         in which directions nothing large stands on the horizon
    lune run systems/land/tools/seen [all]                      things and triangles from a few places, by quality
    lune run systems/land/tools/drawn -- toon -20 60 x.ppm      256 x 256 studs of ground, as terrain and as drawn
    python systems/land/tools/view.py <views.txt> --reach 1300  pictures, one line a view
    python systems/land/tools/place.py --open                   a Studio place that holds only the land
