# Painted Forest

Sixth world: a fox paints a forest, and her own tail is the brush. A pack for the Stack (`core/client/World/README.md`); no server, no contract.

## What the player sees

- **The flyer is the brush.** Everything is a pencil drawing on linen until somebody comes near; then it is painted with a splash and a note, and stays painted. So the climb goes from drawing to colour, and the dive goes through a finished picture.
- **Four seasons, one above the other**: a rabbit in blossom, a bear of leaves, a lion whose mane is autumn, an owl of snow. They sit around a tree that is a brush in a glass of water. Trees, islands, clouds and leaves go with the season of their height.
- **The ground is her palette.** From below wood, wet paint that runs through the thumb hole, two paws. From above every colour in one fat heap with a face, and she herself: a fox with a beret who looks over the edge and follows whoever falls home. The way goes through the thumb hole; a skin of paint is stretched over it and bursts.
- **A blot (hazard) is ink**: the colour goes out of the whole world and seeps back, and up to six things around the flyer are pencil again for five seconds.
- **Six moments**, three on every flight. The seed of the flight decides which (`Moments.Pick`), so everybody who watches sees the same.

| Share | First | Second |
|---|---|---|
| 0.22 | the fox holds her tail with both hands and paints a rainbow screw around the flyer, half a second ahead | dusk falls; fireflies gather, a line lights up between them: a cat's face. It winks; one flies through its mouth, it purrs |
| 0.5 | a picture of a spring in a gold frame hangs in the way. Whoever tears through it turns the year by two seasons for everything that stands here | paper birds; a bear cub rides the biggest |
| 0.8 | a deer of 100 studs bows its head, the way goes through its antlers, they blossom | the great wave rolls over the way, one flies through its curl, it breaks behind |

## Files

| File | Holds |
|---|---|
| `src/shared/Beast.luau` | the five animals: body, carved face, painted (`painted`) and in pencil (`sketch`) |
| `src/shared/Brush.luau` | `paint` (a thing in thick strokes), `sketch` (the same in pencil), flat faces, `stroke`, the deer's `antlers` |
| `src/shared/Kit/items.luau` | star, ring, glow, blot (hazard), nest, cell |
| `src/shared/Kit/{tower,floor,land,moments}.luau` | trunk and seasons; palette, heaps, fox; islands, cub, hedgehog, two portraits; what the moments need |
| `src/client/Season.luau` | the rule: rows with a drawing and a painted thing (each one recipe or four, one a season), `Put`, `Step`, `Turn` (the year), `Wash` (ink) |
| `src/client/Palette.luau` | the ground: how it is held, the skin over the hole, the fox's face and paws |
| `src/client/Place.luau`, `Moments.luau` | tower, islands, portraits, leaves, silhouette, `Bump()`; the six moments (`Moments.Force = 1 or 2`) |

## Numbers

At most 75,000 triangles (`Recipes.CARVED`, because the giants have carved faces), at most 80,000 (45,000 on average over a flight) and fifteen large things in one picture (`tests/crowd`), 320 parts with moments, 12 as a silhouette. One change of a thing every 0.05 s at most. 22 studs around the way stay free, 16 in the moving moments.
Specs: `client` (budget, ten rounds without a leak), `paint` (the rule, the year, its cost), `way` (all eight ranches, slow and fast flights), `sight`, `crowd`.

Pictures: `python tools/shot.py world_painted/climb --strip 3 --size 1136x640` (first moments), `climb2` (second), `dive`, `foot`, `gallery` (every prop).

## Learnt

- Four tones laid by the light (`Craft.painted`, `tones` and `base`) read as paint; one colour with random strokes reads as bark.
- A carved face stays clean when the strokes run away from the nose (`flow`) and thin out towards the eyes (`thin`).
- Dark socks looked like rocks before the lens. A paw is a paw when its pink cushions show.
- `Shape:Split` gives a white shirt front an edge; `Paint` with a rule leaves the teeth of its triangles.
- White needs a warm shade in the look, or it turns to putty: a climber sees undersides only.
- Strokes are cheap at 2 by 3 cells (12 triangles); below twenty of them a thing no longer looks painted.
- What bows towards the way must lean with it: steep flights come from below, flat ones from the side.
