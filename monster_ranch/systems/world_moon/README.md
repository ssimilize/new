# The Moon

The ninth world, the last one before the Deep Sky: no air, black sky, one white lamp, and a night shift that is busy baking.
A pack without server and contract; it gives `src/client/Place.luau` to the Stack (`core/client/World/README.md`, section Stack).
How a pack is made: `systems/world_toon/README.md`.

| File | Holds |
|---|---|
| `src/shared/Kit/items.luau` | star, ring, glow, meteor (hazard), nest, weather cell |
| `src/shared/Kit/tower.luau` | the tower: a pile of old moons, each asleep in its cradle; ladder, nightcap |
| `src/shared/Kit/land.luau` | floor biscuits (from below crust, from above a face), islands, crystals, lamp, flag pole and cloth, dust |
| `src/shared/Kit/folk.luau` | moon hares, baker, hare stuck in the biscuit, mole, goldfish in a helmet, bat, moth, the cow |
| `src/shared/Kit/bakery.luau`, `station.luau` | oven, fresh moon, peel, rack; station of toy blocks, rockets, robot, duck satellite, telescope |
| `src/shared/Stone.luau`, `Hare.luau` | faces in stone, `crescent` (outline), `sickle` (a crescent as a body); every hare |
| `src/client/Place.luau` | tower, islands, far ring, two racing rockets, silhouette, item names |
| `src/client/Ceiling.luau` | two rings of biscuits; turns so that the way hits the middle of one; that one is bitten |
| `src/client/Flag.luau` | the flag shows the player's own pet, the heaviest of today; without a pet the cloth stays empty |
| `src/client/Weather.luau` | the air of the Deep Sky, one kind for each of the eight rules: fireflies, bubbles, honey, sparks with a flash, falling stars, two kinds of petals, leaves, spray. Follows the cue `Worlds.Entered` |
| `src/client/Moments.luau` | cow at 0.22, oven at 0.5 (through the fresh moon), telescope at 0.79 (through it, its owner gets a fright) |

The thing nobody expects: the floor is made of biscuits. From below crust and chocolate; only who dives home sees that each has a face.

Rule of the world: **nothing up here hangs still**. Meteors fall across the way, each with a tail that shows where it comes from.
The motion itself belongs to `flight`: exact change in `design/lanes/requests/worlds-e.md`.

Numbers: at most 320 parts in full, 12 as a silhouette, 42 recipes with about 59,800 triangles (limit 60,000 for one system in one world).
`lune run scripts/kit -- moon/` adds up all systems, so its total is higher: eggs, decor and the plain world count there too.
Specs: `tests/client.spec.luau` (budget, who wakes up, the flag, gone without a trace), `tests/way.spec.luau` (22 free studs from every ranch;
through moon and telescope at three speeds), `tests/weather.spec.luau` (every rule has its own air, a world none). A climb that crosses the Moon in under half a second gets no moments: the Stack skips them.

Scenes: `gallery` (every prop), `rules` (the eight zones side by side), `items`, `climb` (with the painted sky, from the last second of Fluff Peaks), `dive`.
Only Studio can show: real shadows (the renderer paints them softer than `ShadowMap`), and whether the neon of the fresh moon blooms too much.
