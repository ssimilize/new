# Fluff Peaks

World 8: morning in a bed as large as the sky, and nobody wants to get up. Strong pastels on a pale sky, fur that lies one way,
pink pads under every paw, because a climber sees everything from below. Built after `systems/world_toon/README.md`; no server,
no contract.

| File | Holds |
|---|---|
| `src/shared/Wool.luau` | the drawing style: colours, faces, paws, pillows, fur with bare spots; `Wool.AIR`, the warm shade |
| `src/shared/Kit/items.luau` | star, ring, glow, puff (hazard: a pompom in a bad mood), nest (a bunny slipper), cell (a dream catcher) |
| `src/shared/Kit/tower.luau` | three storeys of a llama's neck, her head, an ear, her nightcap |
| `src/shared/Kit/land.luau` | pillow and tuft islands, floor pillow, torn pillow, cat asleep and awake, bear, whale, rabbit, peak, bank |
| `src/shared/Kit/props.luau`, `folk.luau`, `moments.luau` | a bedroom that has gone on growing; ten inhabitants; what the moments need |
| `src/shared/Text.luau` | what is called out, in Spanish and Portuguese |
| `src/client/Place.luau` | neck, islands, beasts, feather rain, silhouette, air, the sneeze after a puff |
| `src/client/Ceiling.luau` | its floor, the ceiling of Film City: pillows with sleeping faces, cats that lie on nothing and wake up |
| `src/client/Moments.luau` | six moments, a flight meets three |
| `core/client/Stage/Sky/Painters/fluff.luau` | the painted sky: banks with golden rims, sleepers, feather cirrus, a sun with a sleeping cap |

**Moments**, one of each pair, picked by the seed of the flight (`Moments.Pick`; by its height while the way has no `Seed`; `Moments.Force = 1 or 2` in specs and scenes):
at 0.22 a pillow fight between two mountains, or three sheep that jump over the way and count (the flyer is number 4); at 0.5
a beast 90 studs across whose ear twitches and who sneezes, or a cat's tail that curls around the flyer; at 0.78 a comb as big
as a bridge (the flyer goes between two teeth), or a baby's mobile with a music box.

**Rule: the world breathes.** Ground, beasts, hills and neck fill and sink together, eight beats a breath. And it is dust: a
puff (`Flight.Hit` with hazard `puff`) makes the flyer sneeze, and three neighbours after them (`Place.Bump()`).
The great sneeze calls `Moments.Lift(100)` when the flight has given that function (`design/lanes/requests/worlds-d.md`);
without it nothing is thrown, only shown.

**Colour**: the look `fluff` has lilac shadows, which turn gold and peach to mud. While the camera is between floor and ceiling
`Place.Step` pushes `Wool.AIR`: warm shade, less haze.

Numbers: 55 recipes, about 60,000 triangles (the limit: a new prop must be paid for), at most 320 parts, 12 as a silhouette.
Specs: `tests/client.spec.luau` (budget, cats, shade, sneezes, ten rounds without a leak), `tests/way.spec.luau` (22 free studs from
every ranch and through all six moments, slow and fast). Scenes: `gallery`, `climb`, `climb_b` (the other moments), `dive`.
