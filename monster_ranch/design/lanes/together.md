Read `design/lanes/README.md` first; it wins where this page says something else (you commit your own files, you may use helpers).

# Lane `together`: friends in the sky, the pet band, rides

Model Opus 5.6, effort high: up to eight players on one server act on each other here; it has to be safe against cheating and warm.

**Yours:** `systems/together/**`, `systems/band/**`, `systems/rides/**` (new: contract, rules, server, client, specs). Bible entry `together` in `design/fathom/systems.json`.

1. **Together**: guest jumps (my giant throws you, yours throws me: both win), the Great Launch every quarter of an hour (everybody's giants on the plaza seesaw, the whole server flies side by side through the tower), the weekly course from Saturday 15:00 UTC with the same stars for everyone and friends as ghosts, waving, high fives, a visit to somebody's ranch that leaves something nice there.
   Nobody can harm, block or shame anybody; whoever comes last gets the loudest cheer. Cross-server parts through the adapters (`core/server/Adapters.luau`, `MockAdapters.network()` in specs).
2. **Band**: every line is an instrument, a place on the plaza is a stage: put up to eight pets on it, conduct with one thumb, the ranch dances, friends add theirs; songs of the nine worlds from `core/client/Stage/Songs`; record eight bars and let the ranch play them. (The sound engine belongs to lane `sound`.)
3. **Rides**: walk the ranch on a giant's head: she carries carefully, looks up at you, ducks under the washing line, wades through the pond, naps with you on top; two friends on one giant; small pets race.

Then: a plaza that lives: a clock everybody watches before the Great Launch, a wall with this week's best chains, a photo of the last launch, somewhere to sit together, games for those who wait (tag with a bubble, a tower of pets).
