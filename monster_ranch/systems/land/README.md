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
| `shared/Air` | hour and weather as pure rules: which weather a land has, what the hour does to its light |
| `shared/Spots` | places by kind (home, gate, bath, hole, task, square, door, clear, gap ...) |
| `shared/Rows/<land>` | what stands where, in short lines; the words are explained in `shared/Things` |
| `shared/Things` | turns the rows into things with a number, a size and a key `t_<land>_<n>`; `Things.seams()` is the thread between the lands |
| `shared/Sizes` | generated: how large every recipe is |
| `shared/Dog` | the dog asleep around Toon's lake: his back is ground one can walk on |
| `server/Writer` | writes the terrain in slices, from the start outward, then sets the Workspace attribute `LandReady` |
| `client/Stream` | shows each thing as far as it is large, and swings it to a new size |
| `client/Grass`, `client/Hound`, `client/Far` | tufts, flowers and tiny things around the eye; the dog's body, breath and lids; the far shape of the map |
| `client/Sky`, `client/Lamps` | light and weather of the hour over the eye (`Land:Ask(hour, coat)` for pictures); lanterns that go on in the evening |

## Looking at it without Studio (from `monster_ranch/`)

    lune run systems/land/tools/check                           what stands in a road, in water, in something else
    lune run systems/land/tools/flat -- toon 30 24              free level places
    python systems/land/tools/view.py <views.txt> --reach 1300  pictures, one line a view
    python systems/land/tools/place.py --open                   a Studio place that holds only the land
