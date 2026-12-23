# Toon Meadows

The first of nine world packs, and the one to copy: ink and flat colour, the meadow all ranches stand on, a beanstalk with a face in every knot, a ceiling of sleeping clouds.
A pack has no server and no contract; it gives `src/client/Place.luau` to the Stack (`core/client/World/README.md`, section Stack). Rules for packs: `design/CLIENTS.md` section 7.

| File | Holds |
|---|---|
| `src/shared/Kit/items.luau` | star, ring, glow, cloud (hazard), nest, weather cell |
| `src/shared/Kit/beanstalk.luau`, `land.luau`, `folk.luau` | tower; ground, islands, ceiling; inhabitants, mill, washing |
| `src/shared/Ink.luau` | eyes, mouths, cheeks, white sticker edge |
| `src/client/Place.luau` | tower, islands, clouds, silhouette, item names |
| `src/client/Meadow.luau` | only the first world: `workspace.Ground`, plaza, steps to the gates, hills, sleeping giants, Grandpa |
| `src/client/Ceiling.luau` | the floor of the world above: turns so that the way hits the middle of a cloud; the hole has the shape of a flyer |
| `src/client/Moments.luau` | geese at 0.2, windmill at 0.5, underpants at 0.78 |

Numbers: 239 parts in full, 6 as a silhouette, 39 recipes under 60,000 triangles together.

## How to build the next world

1. **Items first**, then the ceiling, then the tower, then the moments, then the islands. The ceiling is looked at longest.
2. Copy this folder. Keep `Place.luau` in its order: tower, near, far, clouds. A world above the first has no meadow: its `Floor` is its own ground, seen from below for three seconds and from above on the dive.
3. Where things go (studs from the tower): tower below 60, near islands 90 to 175, **190 to 290 stays free**, far ones 310 to 430. The spec measures 22 free studs around the way from all eight ranches: copy it.
4. The camera looks along the way and at most 52 degrees up. What it sees: undersides, the outside of the curve (far islands), the ceiling from second 1 on. The tower is only at the left edge. So the far ring must be full, and everything needs a belly: lamps, roots, somebody hanging head down.
5. **A moment is something with a size**: visible 2 s before (100 studs across), 22 studs of room when one is there. Compute it from `since`, never from `dt`: then the gap between the sails is always where the flyer is. Put it square to the way with `look:Cross(Vector3.yAxis)`; the right side of `at.cframe` is tilted.
6. One joke a second. Faces that notice the flyer cost one line (`place:Watch`) and are worth more than ten islands.
7. The dive sees tops, and three worlds at once. Draw for it: the faces mown into the grass are invisible from the ranch.

What cost me time:
- `detail` of `ball`, `bunch`, `puff` is a subdivision: **bigger is finer**, about 20 x d x d triangles; ink doubles it. `sheet` takes `cells = { a, b }`, everything else is ignored silently.
- `Paint` on a coarse mesh gives a muddy gradient, `Split` a crisp edge.
- A hollow thing is a `lathe` or `tube` with `open = true`, and needs both skins, the inner one drawn in the other direction.
- Faces are added to `pieces[1].shape` after the craft: no ink around every eyelash, half the triangles.
- Shadows of the tower and the big islands darken half the map: `shadow = false` for everything above 100 studs.
- In a scene, things that were behind the camera need about a second to move again: `s:Step(2)` after a cut.
- Whatever `Moments` and `Watch` move must be moved with its pivot, or it jumps back when Kit changes its detail.

Pictures: `python tools/shot.py world_toon/climb --strip 4`, `world_toon/dive`, `world_toon/home`, `world_toon/gallery`, `world_toon/items`.
