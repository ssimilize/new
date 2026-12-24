# Foil Fair

Fifth world: a fair at night, blown up and full of light. A pack for the Stack (`core/client/World/README.md`); no server, no contract. Copied from the pattern of `systems/world_toon`.

## What the player sees

- **The floor, from below**: every balloon that anybody ever let go ends here, pressed against the bottom of the sky, half of them awake and curious; between them merry-go-round roofs with unicorns. The way always goes through a crowd of balloons.
- **The tower is a high striker**, 600 studs high. Its puck has a face and races the flyer; whoever breaks through the floor above makes the bell ring.
- **Balloon animals are full of air**: come nearer than 74 studs and they squeak, let go and shoot away; after nine seconds they come home. Bump into a cross balloon (`Flight.Hit`, hazard `balloon`) and everybody within 260 studs lets go.
- **Six moments**, three on every flight. Which ones is decided by the seed of the flight (`Moments.Pick`), so everybody who watches sees the same; a way without a seed is told apart by its height.

| Share | First | Second |
|---|---|---|
| 0.22 | big wheel: nine pets are its cabins, the flyer goes between two spokes | cannon that shoots delighted animals over the way |
| 0.5 | a train winds around the flyer for four beats, its passengers sit backwards and scream; then the rails end | parade: a hippo sings opera, lions drum |
| 0.8 | a mirror ball as big as a house, right in the way; it opens like an egg, inside there is a party | the claws of a prize machine. The prize is the flyer |

## Files

| File | Holds |
|---|---|
| `src/shared/Tin.luau` | printed faces, sausages of a balloon artist, lamps, `sheen` (balloon skin without cuts, half the triangles of `Craft.foil`) |
| `src/shared/Kit/items.luau` | star, ring, glow, balloon (hazard), nest, cell |
| `src/shared/Kit/{tower,ceiling,land,folk,moments}.luau` | everything else |
| `src/client/Place.luau` | striker, islands, animals, silhouette, `Bump()` |
| `src/client/Ceiling.luau` | tiles of the floor, riders, burst |
| `src/client/Moments.luau` | the six; `Moments.Force = 1 or 2` picks for scenes and specs |

## Numbers

37 recipes with about 66,000 triangles (limit 75,000: `Recipes.CARVED`), at most 80,000 of them (45,000 on average over a flight) and twelve large things in one picture (`tests/crowd.spec.luau`); at most 320 parts with moments, 12 as a silhouette. 22 studs around the way stay free, 16 in the moving moments (`tests/way.spec.luau`, slow and fast flights). `tests/client.spec.luau`: budget, puck and bell, animals, ten rounds without a leak.

Pictures: `python tools/shot.py world_foil/climb --strip 3 --size 1136x640` (first moments), `climb2` (second), `dive`, `gallery`, `items`.

## Learnt

- Ink on foil shines like foil: a face is a piece of its own (`SmoothPlastic`). Gold in shadow turns brown: shade it with orange, not with violet.
- Everything on the way is seen from below and behind: faces on the underside, passengers backwards, `lookAt(..., on.UpVector)` for what flies along, or it lies on its side in the picture.
