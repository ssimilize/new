# Clay Canyon

The third world: everything was made by somebody with big thumbs, and it moves in twelve pictures a second. A pack like Toon Meadows
(`systems/world_toon/README.md` says how packs work); no server, no contract.

| File | Holds |
|---|---|
| `src/shared/Clay.luau` | eyes, mouths, rolls, coils, slabs, the craft with few triangles; helper of all recipes |
| `src/shared/Kit/items.luau` | star, ring, glow, lump (hazard), nest, weather cell |
| `src/shared/Kit/tower.luau` | the totem: four pots of 100 studs with faces |
| `src/shared/Kit/land.luau` | the potter's wheel, islands, table hill, cactus, tree, pots, the jug that never runs empty |
| `src/shared/Kit/folk.luau` | snail clouds, goat, llama, worm, tortoise, lizard, owl, armadillo, beetle, birds with ties, the hopper in four pictures |
| `src/shared/Kit/moments.luau` | hand, mountain in three tries, face in the wall in three states, thumb, target, film wheel, pin |
| `src/client/Wheel.luau` | the ground. It turns by the height of whoever comes, not by the clock, so it stands right when he arrives |
| `src/client/Place.luau` | totem, islands, snails, birds, silhouette, item names |
| `src/client/Moments.luau` | three acts of two moments each, see below |
| `src/client/Film.luau` | stop motion: several finished models, one of them on the picture |
| `src/client/Lens.luau` | a lump that hit the flyer sticks to the glass for two seconds |

## What makes it different

- **You are swallowed.** Where the way goes through the wheel somebody has his mouth open (`clay/wheel_face`, up is -x because the flyer comes
  towards +x). After the bang the ropes of clay are bent aside (`clay/wheel_hole`).
- **Everything moves on twos.** `World.Life` does it for things named `clay/`, `Film.Picture` for the rest. Nothing here may glide.
- **The rule of the world: clay sticks.** A lump does not push; it sticks. Seen and heard: a bit of it slides down the glass, beside the middle.
  For the hand: for four beats after a lump the body follows more slowly, every ring caught knocks a piece off. The second half
  needs a hook in the flight: `design/lanes/requests/worlds-b.md`.

## Moments

A flight meets three; its height picks one of each pair (`Moments.Pick`, `Moments.Force = 1 or 2` in specs and scenes).

| Act | First | Second |
|---|---|---|
| 0.32 | **Hands** shape a mountain in three tries, one flies between the fingers | **Film wheel**: twelve figures on a ring that turns; then it turns by one a picture, and they hop |
| 0.58 | **The wall** has a nose and is proud of it, then comes a thumb | **A snail in a hurry** overtakes the flyer, passengers on its house |
| 0.84 | **The goat** practises throwing and hits the llama | **The armadillo** bowls with himself; one pin stays |

## Numbers

55 recipes with about 67,000 triangles (limit 80,000: `Recipes.CARVED`), at most 80,000 of them (45,000 on average over a flight) and fourteen large things in one picture (`tests/crowd.spec.luau`);
at most 320 parts in full, 12 as a silhouette.

## Traps

- **The picture stands still for one second in the floor** (`HOLD` in systems/worlds, first visit): a floor that is closed then is a wall
  before the lens. The mouth in the wheel is a real hole: in that second one looks through him at the hands. `tests/sight.spec.luau` flies with the flight's own camera, up
  and down, and fails when something nearer than 45 studs fills more than 40 % of the picture for longer than 0.25 s.
- A tube without `smooth = 1` makes four pieces of every step: that alone was 60,000 triangles.
- `Split` cuts along a straight line through each triangle: give it plain sums (`y - 30 + 0.1 * x`), not `abs` or `atan2`, on coarse bodies.
- What stands level shows a climber its shoes. `beside(at, side, dy, bend)` in `Moments` leans a thing down to him.
- `clay/hand` is hollow: its clearance is measured at the corners of the mesh (`tests/way.spec.luau`), at every speed.

Pictures: `python tools/shot.py world_clay/climb --strip 4 --size 1136x640`, `world_clay/more` (the second of each pair), `world_clay/foot` (from its foot, from above), `world_clay/breath` (the second at the floor), `world_clay/dive`, `world_clay/gallery`, `world_clay/items`.
