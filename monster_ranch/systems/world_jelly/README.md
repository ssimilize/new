# Jelly Lagoon

The second world: everything is clear, wet and wobbles on the beat. A tower of six moulds with things trapped inside, islands of
goo and cake, bubbles with little rooms, a whale one flies through. How worlds are made: `systems/world_toon/README.md`.

| File | Holds |
|---|---|
| `src/shared/Goo.luau` | the look: colours, eyes, mouths, drips, `clear` (glass jelly with a rim and highlights), `glaze` (the same, not see-through, one part) |
| `src/shared/Kit/items.luau` | star, ring, glow, wall (hazard), nest, weather cell |
| `src/shared/Kit/tower.luau` | moulds (white: the colour is a tint), plate, and who sits in them: piano with keys, goldfish, cow, sock, duck |
| `src/shared/Kit/land.luau` | islands, syrup fall, trees, bubble and its three rooms, pools of the ceiling |
| `src/shared/Kit/folk.luau`, `whale.luau` | gummy bears, jellyfish, worms, crab, octopus, starfish, young whale, pudding, spoon; the big whale in pieces |
| `src/client/Place.luau` | tower, near, far; the piano that plays an eighth at a time when somebody is near; young whales on their round |
| `src/client/Ceiling.luau` | pools of goo; a burst runs outwards through them as a wave for four seconds |
| `src/client/Moments.luau` | three acts, two plays each; the height of the flight picks: bears holding hands at 0.13, the whale around 0.5, the pudding and the spoon at 0.9 |
| `src/client/More.luau` | the second plays, without a recipe of their own: cow bomb at 0.3, the juggler at 0.5, synchronised swimming at 0.8 |

**The whale** is hollow (`jelly/whale`, mouth at +z, 200 long) and carried along the way with the flyer: in at a quarter of the world, out at
two thirds, never longer than three seconds. Everything is computed from the second of the climb. Each rib is a string: it sounds
and shines when the flyer passes. The back door opens by the distance to the flyer, so it is never in the way.

Numbers: at most 320 parts in full, 12 as a silhouette, 47 recipes with about 46,000 triangles.
Specs: `tests/client.spec.luau` (budget, who wakes up, the burst), `tests/way.spec.luau` (22 free studs, in at the mouth and out at the door at three speeds, the second plays while they move), `tests/sight.spec.luau` (no wall before the lens), `tests/breath.spec.luau` (the pool in the way gives way like dough, wakes, breaks: `Ceiling.luau`, `place:Dough`).
Pictures: `preview/` items, gallery, climb, breath (the first floor breaks), dough, more (second plays), foot, dive (with the painted sky).
Open: the jelly wall throws the flyer aside, but not yet into a line of stars; that is a change of the flight (`design/lanes/requests/worlds-a.md`).
