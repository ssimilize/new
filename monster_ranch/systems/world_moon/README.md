# The Moon

The ninth world, the last one before the Deep Sky: no air, black sky, one white lamp, and a night shift that is busy baking.
A pack without server and contract; it gives `src/client/Place.luau` to the Stack (`core/client/World/README.md`, section Stack).
How a pack is made: `systems/world_toon/README.md`.

| File | Holds |
|---|---|
| `src/shared/Kit/items.luau` | star, ring, glow, meteor (hazard), nest, weather cell |
| `src/shared/Giant.luau`, `Kit/tower.luau` | the tower: four giant hares on each other's shoulders (strong, sleepy, baker, small), eyes and lids in the same place; the old moons |
| `src/shared/Kit/floor.luau` | the biscuit (690 studs), the lid in its hole and its fright, crumbs, the face of the Moon asleep and awake |
| `src/shared/Kit/land.luau` | islands, crystals, lamp, flag pole and cloth, dust |
| `src/shared/Kit/folk.luau` | moon hares, baker, hare stuck in the biscuit, mole, goldfish in a helmet, bat, moth, the cow |
| `src/shared/Kit/bakery.luau`, `station.luau` | oven, fresh moon, peel; station of toy blocks, rockets, robot, duck satellite, telescope |
| `src/shared/Stone.luau`, `Hare.luau` | faces in stone with eyes that are balls, `crescent` (outline), `sickle` (a crescent as a body); every small hare |
| `src/client/Place.luau` | the hares who balance and lean over to the flyer, islands, far ring, old moons, two racing rockets, silhouette, item names |
| `src/client/Biscuit.luau` | the ground: turns its hole under the way; the lid sees who comes, breaks, is baked again after 2.2 s; the face wakes when somebody falls towards it and turns its forehead to theirs |
| `src/client/Flag.luau` | the flag shows the player's own pet, the heaviest of today; who has none yet sees Big Mama |
| `src/client/Weather.luau` | the air of the Deep Sky, one kind for each of the eight rules: fireflies, bubbles, honey, sparks with a flash, falling stars, two kinds of petals, leaves, spray. Follows the cue `Worlds.Entered` |
| `src/client/Moments.luau` | cow at 0.22, oven at 0.5 (through the fresh moon), telescope at 0.79 (through it, its owner gets a fright), at 0.93 the old moons asleep in a wreath around the way out, who wake one after another |

The thing nobody expects: the Moon is a biscuit. From below one sees crust, chocolate and the legs of hares who fell in; only who
dives home sees its face, and that it wakes up.

Rule of the world: **nothing up here hangs still**. Meteors fall across the way, each with a tail that shows where it comes from.
The motion itself belongs to `flight`: exact change in `design/lanes/requests/worlds-e.md`.

Numbers: at most 320 parts in full, 12 as a silhouette, about 74,900 triangles in 46 recipes (its limit is 75,000: `Recipes.CARVED`), at
most 80,000 of them (45,000 on average over a flight) and twelve large things in one picture (`tests/crowd.spec.luau`).
`lune run scripts/kit -- moon/` adds up all systems, so its total is higher: eggs, decor and the plain world count there too.
Specs: `tests/client.spec.luau` (budget, who wakes up, the lid, the flag, gone without a trace), `tests/way.spec.luau` (22 free studs from every ranch;
through moon and telescope at three speeds), `tests/weather.spec.luau` (every rule has its own air, a world none). A climb that crosses the Moon in under half a second gets no moments: the Stack skips them.

Scenes: `gallery` (every prop), `rules` (the eight zones side by side), `items`, `climb` (with the painted sky, from the last second of Fluff Peaks), `dive`.
Only Studio can show: real shadows (the renderer paints them softer than `ShadowMap`), and whether the neon of the fresh moon blooms too much.
