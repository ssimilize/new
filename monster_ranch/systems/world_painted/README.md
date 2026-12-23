# Painted Forest

Sixth world: a picture that is being painted while one flies through it. A pack for the Stack (`core/client/World/README.md`); no server, no contract. Copied from the pattern of `systems/world_foil`.

## What the player sees

- **The flyer is the brush.** Everything is a pencil drawing on linen until somebody comes near; then it is painted with a splash and a note, and stays painted. So the climb goes from drawing to colour, and the dive goes through a finished picture.
- **Four seasons, one above the other**: cherry blossom at the foot, summer, autumn, snow under the roof. Leaves, islands, clouds, houses go with them.
- **The tower is a tree that is a brush**: it stands in a glass of water, three rivers of paint run up its trunk, its four crowns have faces that follow the flyer, its bristles touch the floor above.
- **The floor, from below**: the backs of pictures. Somebody painted faces there where nobody should see them. Between them spilt paint hangs through in fat drops with eyes. From above, on the dive: the pictures themselves, laid on with a knife.
- **A blot (hazard) is ink**: the colour goes out of the whole world and seeps back, and up to six things around the flyer are pencil again for five seconds.
- **Six moments**, three on every flight. Which ones is decided by the seed of the flight (`Moments.Pick`), so everybody who watches sees the same; a way without a seed is told apart by its height.

| Share | First | Second |
|---|---|---|
| 0.22 | a brush of 130 studs with its tongue out paints a rainbow screw around the flyer, half a second ahead | dusk falls; fireflies gather, a line lights up between them: a cat's face. It winks; one flies through its mouth, it purrs |
| 0.5 | a picture of a spring in a gold frame hangs in the way. Whoever tears through it turns the year by two seasons for everything that stands here | paper birds; a fox rides the biggest |
| 0.8 | a deer of 100 studs bows its head, the way goes through its antlers, they blossom | a lake: from below a town of cubes hangs down from it, one dives up through the water and the same town stands there in oil |

## Files

| File | Holds |
|---|---|
| `src/shared/Brush.luau` | `paint` (a thing in thick strokes), `sketch` (the same in pencil), `lit` (undersides warm and bright), faces, `stroke`, the deer's `antlers` |
| `src/shared/Kit/items.luau` | star, ring, glow, blot (hazard), nest, cell |
| `src/shared/Kit/{tower,ceiling,land,folk,moments}.luau` | everything else |
| `src/client/Season.luau` | the rule: rows with a drawing and a painted thing, `Put`, `Step`, `Turn` (the year), `Wash` (ink) |
| `src/client/Place.luau` | tower, islands, pictures, leaves, birds, silhouette, `Bump()` |
| `src/client/Ceiling.luau`, `Moments.luau` | tiles and burst; the six moments (`Moments.Force = 1 or 2` picks for scenes and specs) |

## Numbers

55 recipes with 59,843 triangles (limit 60,000 for one system in one world: a new prop must be paid for); at most 320 parts with moments, 12 as a silhouette. One change of a thing every 0.05 s at most. 22 studs around the way stay free, 16 in the moving moments.
Specs: `client` (budget, ten rounds without a leak), `paint` (the rule, the year, its cost), `way` (all eight ranches, slow and fast flights).

Pictures: `python tools/shot.py world_painted/climb --strip 3 --size 1136x640` (first moments), `climb2` (second), `dive`, `foot`, `gallery` (every prop).

## Learnt

- Strokes are cheap at 2 by 3 cells (12 triangles); below twenty of them a thing no longer looks painted, above sixty nobody sees more.
- Colours mixed between corners look like mist. One colour a triangle (`knife` in `Kit/ceiling.luau`) looks painted, for nothing.
- The shadow colour decides what a climber sees: the look's green made everything grey-green. `AIR` in `Place.luau` lays a paper colour over it.
- A picture made of dots is not read in passing. The line between them is.
- What bows towards the way must lean with it: steep flights come from below, flat ones from the side.
