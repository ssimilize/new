# Toon Meadows

The first of nine world packs, and the one to copy: ink and flat colour, the meadow all ranches stand on, a beanstalk with a face in every second knot, a ceiling of sleeping clouds.
The thing nobody expects: the hills around the meadow are a sausage dog. From the ranch one sees his head between two neighbours; only who falls
out of the sky sees all of him, and that he wakes up and wags his tail. In the last 320 studs of the fall the meadow stands up to greet: flowers, houses,
sunflowers and moles shoot out of the ground in a wave that starts where the flyer lands (from further up they are away: nobody would see them; `tests/greeting.spec.luau`).
A pack has no server and no contract; it gives `src/client/Place.luau` to the Stack (`core/client/World/README.md`, section Stack). Rules for packs: `design/CLIENTS.md` section 7.

| File | Holds |
|---|---|
| `src/shared/Kit/items.luau` | star, ring, glow, cloud (hazard), nest, weather cell |
| `src/shared/Kit/beanstalk.luau`, `land.luau`, `folk.luau` | tower; ground, islands, ceiling; inhabitants, mill, washing |
| `src/shared/Kit/meadow.luau` | what fills the ground: river, brooks, street, rails, sheep express, cottages, fields, sunflowers, moles, ducks |
| `src/shared/Kit/carpets.luau` | flower carpets of 90 studs behind the ranches (heart, paw, rainbow, daisy): something to look at in the last seconds of the fall |
| `src/shared/Dog.luau`, `Kit/dog.luau` | the dog: 5,000 studs from nose to tail in one mesh, meadows on his back; head, lids, ears, paws, tail, tag, groves; `dog_far`, all of him in one part |
| `src/shared/Flat.luau` | long flat things in one piece: `ribbon` (a road or river of stripes along points), `arc`, `dash` |
| `src/shared/Ink.luau` | eyes (balls with a lid that lies on them), mouths with a lip, cheeks, white sticker edge; giants take `Craft.Faces` |
| `src/client/Place.luau` | tower, islands, clouds, silhouette, item names |
| `src/client/Meadow.luau` | only the first world: `workspace.Ground`, plaza, villages, brooks, fields, sleeping giants, Grandpa; `Step` drives train, ducks and the mole on his bale from the beat alone; `small` puts what is only there below 360 studs, `greet` lets it grow |
| `src/client/Dog.luau` | he sleeps, an ear twitches, every 40 beats he opens one eye; who falls towards the meadow wakes him: head up, eyes on the flyer, tail on the beat |
| `src/client/Ceiling.luau` | the floor of the world above: turns so that the way hits the middle of a cloud; the hole has the shape of a flyer |
| `src/client/Moments.luau` | three acts, two plays each; the height of the flight picks (`Moments.Pick`): geese at 0.2, windmill at 0.5, underpants at 0.78 |
| `src/client/More.luau` | the second plays, all from animals that are there already: counting sheep at 0.27, the train that chases itself at 0.5, the door of sunflowers at 0.76 |

Numbers: at most 320 parts in full, 12 as a silhouette, 66 recipes with about 64,000 triangles, at most 80,000
triangles (45,000 on average over a flight) and twelve large things in one picture (`tests/crowd.spec.luau`).
Specs: `tests/client.spec.luau` (budget, who wakes up, gone without a trace), `tests/way.spec.luau` (22 free studs from every ranch, the gap in the mill, the second plays while they move), `tests/sight.spec.luau` (nothing fills the picture right before the lens).

## How to build the next world

**The steps**, each one drawn, looked at and committed before the next:

1. **Sky**: `core/client/Stage/Sky/Painters/<id>.luau`, seen with `python tools/sky.py <id>`. It fills half of every picture.
2. **Folder**: copy `system.json`, `src/client/init.luau`, `preview/` and `tests/` of this one to `systems/world_<id>`, change the names
   (`Name = "World<Id>"`), then `lune run scripts/project` and commit `default.project.json` with it. No contract, no server, no central list.
3. **Items first**: star, ring, glow, hazard, nest, cell in `src/shared/Kit/items.luau`, named `<id>/star` ..., all facing +z. Then give `Place.luau`
   only `Id` and `Items`: what else is missing the Stack takes from the plain world, so the game never has a hole.
4. **Ceiling, tower, moments, islands, folk**, in this order: the ceiling is looked at longest. The tower goes into `Kit/tower.luau`: once that file is
   there the plain tower and floor of your world are gone, so add it together with `Build`, `Floor` and `Outline`. Nobody edits `systems/worlds`.
   A second set of moments (`More.luau`): `Moments = Moments.List`, `moment.at` may be a function of the way, `Moments.Force = 2` in specs and scenes.
   `Picture(place)`: what of your world stands on the Tower screen, 16 things at most, the lowest 300 studs seen from +x; without it `Outline` is used.
5. **Specs**: in `tests/way.spec.luau` change the lines above `FREE` (`PACK`, `PLACE`, what is hollow or moves) and replace the case of the mill by one for
   your own moments; in `tests/client.spec.luau` change `world_toon` and the place: `Stack:Show(place - 0.9)`, rows `Stack._rows[place]`.
   Keep each file under about 15 s: one client for many ways, `Stack:Clear()` between them; the runner runs files side by side.

**The rules**

- `Place.luau` in its order: tower, near, far, clouds. A world above the first has no meadow: its `Floor` is its own ground, seen from below for three
  seconds and from above on the dive. `Floor` is asked from the world itself; `Ceiling` is only for the world above as long as that has no pack.
- Where things go (studs from the tower): tower below 60, near islands 90 to 175, **190 to 290 stays free**, far ones 310 to 430. The spec measures it.
- The camera looks along the way and at most 52 degrees up. What it sees: undersides, the outside of the curve (far islands), the ceiling from second 1 on.
  The tower is only at the left edge. So what stands far out has to be large, and everything needs a belly: lamps, roots, somebody hanging head down.
- **A moment is something with a size**: visible 2 s before (100 studs across), 22 studs of room when one is there. Compute it from `since`, never from `dt`:
  then the gap between the sails is always where the flyer is. Put it square to the way with `look:Cross(Vector3.yAxis)`; the right side of `at.cframe` is tilted.
- **Seen from below, in the shade, cream and white are a dirty grey.** What hangs over the way (windmill, washing) wears a strong colour: gold, violet, red.
- One joke a second. Faces that notice the flyer cost one line (`place:Watch`) and are worth more than ten islands.
- The dive sees tops, and three worlds at once. Draw for it: the faces mown into the grass are invisible from the ranch.
- Ground that is not empty costs little: a river is eight clones of one `Flat.ribbon` drawn in the frame of the map (`CFrame.Angles(0, -turn * TAU, 0)`), and
  three things that go round (a train, a duck, somebody on a bale) make a plain of 1,000 studs feel lived in.
- Limits: 320 parts in full, 12 as a silhouette, 67,000 triangles, a recipe 2,500 or `landmark = true` 6,000. **Clones are not free**: every one of them is
  drawn, and one picture may hold 80,000 triangles of your world, 45,000 on average over a flight (`tests/crowd.spec.luau`; `trace = true` writes a
  line for every picture to `build/logs/`). What stands ten times weighs 500, not 1,500; few and large beats
  many and small. `lune run scripts/kit -- --of World<Id>` counts.

What cost me time:
- `detail` of `ball`, `bunch`, `puff` is a subdivision: **bigger is finer**, about 20 x d x d triangles a ball; ink doubles it. `sheet` takes `cells = { a, b }`,
  everything else is ignored silently.
- `Paint` on a coarse mesh gives a muddy gradient, `Split` a crisp edge.
- A hollow thing is a `lathe` or `tube` with `open = true`, and needs both skins, the inner one drawn in the other direction.
- Faces are added to `pieces[1].shape` after the craft: no ink around every eyelash, half the triangles.
- What floats above 100 studs throws no shadow by itself (`place:Put` sees to it); lower down say `shadow = false` for everything big.
- In a scene, things that were behind the camera need about a second to move again: `s:Step(2)` after a cut.
- **A floor must not stand before the lens.** At a floor nobody has seen yet the picture holds its breath for a second while the flyer is in it. `place:Dough({ bag,
  asleep, awake }, cframe)` (`core/client/World/Stack/Dough.luau`) is a lid that is pushed up on the beat and wakes before it breaks: lay it in `FloorStep` while somebody comes from
  below, `Step(beat)` it, `Break()` it in `Burst` (`Ceiling.luau` here). Its recipes are bags open below (`open = true`, or a lathe closes them), 100
  tall, faces inwards. Look at it with `world_toon/breath`, test it with `tests/breath.spec.luau`.
- Whatever `Moments` and `Watch` move must be moved with its pivot, or it jumps back when Kit changes its detail.

Pictures: `python tools/shot.py world_toon/climb --strip 4`, `world_toon/more` (second plays), `world_toon/dive`, `world_toon/home`, `world_toon/meadow`, `world_toon/gallery`, `world_toon/items`; about 15 s each,
two at a time.
