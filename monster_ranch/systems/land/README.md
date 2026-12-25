# Land

The Patchwork: what the ground is and what stands on it, everywhere.

Contract, cheat and budget: `design/wild/CONTRACTS.md`, section land. Messages: `src/shared/Contract.luau`. State and API: the headers of
`src/server/init.luau`, `src/client/init.luau` and `src/shared/Api.luau`.

## How it fits together

| File | What it does |
|---|---|
| `design/wild/lands/<land>.md` | the page: ground words, roads, places. `tools/pages.py` copies the words to `content/lands/<land>.luau`: run it after every change of a page, and never write into the content by hand, the next run takes it away |
| `shared/Words`, `shared/Pages` | read the words; `Pages.MORE` holds free places for games that the pages do not name |
| `shared/Ground` | the pure height, slope, road and look of any x, z; the same on server and client. Heights are kept in pieces of 32 studs. `Ground.RegisterTop(name, fn, x, z, r)`: something one can stand on; say its circle, or it is asked everywhere |
| the quilt of Plush | in `Ground`: between its threads the cloth stands up like a cushion (`stuffed`), flat at every spot of the page, at beds and in `Pages.calm`. Calm takes away the stuffing only, not the hills: a place that has to be level needs `table x z r height way` on the page. Its walls are a pile of blankets in two pinks (`folded`), sewn along |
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
| `shared/Drawn`, `client/Drawn`, `client/Mesh` | the ground near the eye once more, with edges that are curves (for a kitten a cell is twice as long as she is) and the line of its land: a pen that presses and lets go, or a running stitch of whole threads, evenly; the terrain below changes colour in steps of 4 studs. Layers: verge of a road, greens, blooms, prints, banks, roads, patches, their pattern; slot 0 = only its line (a quilted heart, a swirl). `Mesh.make` turns numbers into a part, around the middle of their box. Every cell is cut along the fold of the terrain's own two triangles, or the terrain looks through on slopes. **One height, one skin:** what has the same layer (100s greens, 200s blooms) must not lie in each other, or they flicker; the one that comes first in `Ground.Draw` wins, and where two end at one edge only the first draws its line. A mown lawn is one skin (11) with the dark stripes over it (12) and one line around the whole (198). A thread lies flat on the cloth however it hangs. The threads of a tile are a part of their own (`tile.sewn`): by night they shine, as if somebody had a lamp under the blanket, one square after the other (`Drawn:Night`); only material and colour change, nothing is made at dusk. For the distance there are coarse tiles of 256 and 512 studs from the same rule (`Drawn.tile(.., grain)`, `Drawn.around`, `Config.COARSE`): far away the terrain has no edges, only smears. At every place lies one tile and never two; a coarse one goes when all finer ones in it are there. On the water lies foam (`tile.foam`): three white lines along every shore, the outer two come and go so that a wave runs up, and small drawn waves further out (`Drawn:Waves`); none on ice and in a basin that has run dry. Its material comes from `Palette.Skin`: Rubber in Toon, Plaster in Plush (SmoothPlastic lay on them like glass and mirrored a low sun), Jelly shines; the paint is made stronger for what a matt material swallows (`client/Mesh`) |
| `shared/Seam` | what mends a border between two open lands: patches of cloth and what was lost while sewing |
| `shared/Hem`, `shared/Sampler`, `server/Hem`, `client/Hem` | the cloth at which all servers sew, on the first roll of the land that opens next: `Land:Stitch(player, n, why)`, or a finger with stars. On the shelf once a minute |
| `shared/Golden`, `server/Golden`, `client/Golden` | what the twelve golden kinds of a land do when one touches them: `Land:Touch(key)` (client), topic `Touched` (server), cue `Golden` |
| `shared/Snow`, `client/Snow`, `Kit/stuffing` | what lies on Plush while it snows there (`frost`): a sheet that comes up through the ground, seams first, ways stay free; heaps around the eye, trodden down where somebody walked. Another land: a line in `Snow.LANDS` and three recipes `<land>/stuffing_1..3` |
| `shared/Ice`, `client/Frozen` | snow at the banks and cracks, while the water of her sky is frozen |
| `shared/Express`, `client/Express` | the Sheep Express on the dog, by the clock; `Land:Express(0..4)` is a car of it |
| `shared/Sizes` | generated: how large every recipe is |
| `shared/Dog` | the dog asleep around Toon's lake: his back is ground one can walk on. When the wonder of the day is Toon's (`content/Wonders`, lane hills) he gets up for twelve minutes (`Dog.next`, `Dog.since`, `Dog.set(now)`, `Dog.lying`, `Dog.frame`); whoever has put something on him: `Land:Hound() * where it lay` |
| `shared/DogSkin`, `shared/Lock` | generated: how high he really is, taken from what is drawn (`lune run systems/land/tools/skin -- write` after every change of his pieces in `Kit/hound*`, then stylua). `Lock` is one lock of his fur |
| `server/Writer` | writes the terrain in slices, from the start outward, then sets the Workspace attribute `LandReady` |
| `client/Stream` | shows each thing as far as it is large, and swings it to a new size |
| `client/Grass`, `client/Hound`, `client/Far` | tufts, flowers and tiny things around the eye, which bend aside between it and a kitten (`Grass.aside`) and lie down close before the lens (`Grass.down`); in a round that lies (`Land:Round(id, { x, z, r })`, for a fight) plants fall over and mushrooms and stones go under. For a kitten the round plants of `Kit/near` stand close to her; the dog's body, breath and lids; the far shape of the map |
| `client/Toys` | every other toy of `content/Decor` that stands in a land or on an empty home site: the three nearest are alive, with the act they have on a ranch (`systems/decor`, Acts, `World/Piece`): the swing carries, the piano plays, a giant stamps. `Stream:Lend` makes room for them. A new toy in `Rows` needs nothing more |
| `client/Sky`, `client/Lamps` | light and weather of the hour over the eye (`Land:Ask(hour, coat)` for pictures); lanterns that go on in the evening. By night the painted sky of `Stage/Looks.Night` lies over that of the land (`Air.light` gives `over = "Night"`), the water of the hour comes from Air too (`water`, `glass`). `Land:Dark()` is 0..1, how much night it is; `Land:Sees(land)` the weather her sky shows (`Air.fits`: a weather belongs to its hours) |
| `shared/Front`, `client/Wall` | how a weather comes: in 8 seconds from one side of the land to the other, behind a wall of its colours. `Land:SetWeather(land, coat, seconds, from?)`; `Land:WeatherAt(x, z)` is clear until it has passed there |
| `shared/Over` | a place with a weather of its own, whatever its land has: `Land:Over(name, fn(x, z) -> coat, "clear" or nothing)`, said on both sides; `WeatherAt` and the sky over the eye ask it first, `Land:Weather(land)` does not know of it |
| `client/Signs`, `Kit/signs` | what hangs in the sky while a weather lasts, so that each of the ten has a name at one glance |
| `client/Litter` | what lies round the feet of a kitten: pebbles, petals, dew, ants in a row; nobody larger has any of it |
| `client/Rain` | drops that never fall nearer than 12 studs; rings, dark spots and puddles make the rain, and stay a while (`:Puddle(x, z)`) |
| `client/Glitter` | the way of light on the water from the eye to the moon, and to a low sun |
| `shared/Ripple`, `client/Ripples` | small strokes on the water within 48 studs of a low eye: two sheets that take turns, go with the eye in steps of 32 studs (their pattern repeats) and are made when water is near for the first time; none on ice, they sink with a tide |
| `server/Lost` | what lies under the dog and is only there while he stands (rows with `lost`) |
| fields of blossoms | one in each open land, where a cloud becomes candy floss: the place in `content/Skies` BLOOMS, the swirl in `Ground.Field` and `Palette.Field`, the flowers in `Kit/blossom` and at the end of the rows |
| `Kit/farm` | rows of a vegetable garden, 26 long: carrots, cabbages; one of each row sleeps. Set side by side, 8.8 apart: a lane for a kitten |

## Looking at it without Studio (from `monster_ranch/`)

    lune run systems/land/tools/check                           what stands in a road, in water, in something else
    lune run systems/land/tools/flat -- toon 30 24              free level places
    lune run systems/land/tools/beds                            level places of 145 x 145 for ranches that walk
    lune run systems/land/tools/ride all 5                      rides every road: where nothing new comes for longer than 5 seconds
    lune run systems/land/tools/skyline                         in which directions nothing large stands on the horizon
    lune run systems/land/tools/seen [all]                      things and triangles from a few places, by quality
    lune run systems/land/tools/drawn -- toon -20 60 x.ppm      256 x 256 studs of ground, as terrain and as drawn
    lune run systems/land/tools/census                          things, recipes and triangles of each open land, and what one holds from every place
    python systems/land/tools/glance/glance.py <views.txt> --reach 480 --size 640x360
                                                                 one sheet of up to eight views in a minute, without the queue. A line of the file:
                                                                 `name x z eye x z look [fov] [grass|her|leanX,Z|snow0.7 tall8]`; `+6` = over the ground there. It has no hours and
                                                                 weathers: light is judged with view.py or in Studio
    python systems/land/tools/view.py <views.txt> --reach 1300  pictures, one line a view
    python systems/land/tools/place.py --open                   a Studio place that holds only the land

A thing that has to make room for a fight or a story steps aside and comes back: `Land:Lay(row, move)` on the client, in every frame if you like.
A story with an hour of its own: `Land:Hour()` on the client is what this player sees, on the server it is the clock of everybody.

What a row can ask of the eye: `within110` = only seen from so near (tiles, planks, handles).

A row that is added goes to the END of its file: things have their number from the order, and what is keyed (`t_toon_132`) would change its name.
