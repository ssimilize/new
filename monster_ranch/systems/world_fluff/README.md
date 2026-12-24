# Fluff Peaks

World 8: everything here is wool, and all of it has just been woken up. Strong pastels on a quiet sky, fur in soft locks, pink pads
under every paw, because a climber sees everything from below. A pack like `systems/world_toon/README.md`; no server, no contract.

## What the player sees

- **The tower is a herd of llamas**: their necks in one braid without an end, and every two hundred studs one of them looks out and follows the flyer. One has curlers and a cold, one sees nothing until wind blows her fringe up, one sleeps.
- **The ground is a cat** as large as a village. From below a cream belly and two paws that knead; from above a whole cat that has curled up around the necks, opens one eye, then the other, and turns her head after whoever falls home. The way goes between her rump and her nose, where her tail lies; she lifts it like a barrier just before the flyer is there, and keeps it up while somebody hangs there.
- **At each height one knoll** of wool with somebody small on it and a bat asleep below, and one beast far behind on a cloud.
- **Rule: the world breathes**, all of it together, eight beats a breath. And it is dust: a puff (`Flight.Hit` with hazard `puff`) makes the flyer sneeze, and three neighbours after them (`Place.Bump()`).
- The sky has a whorl of combed wool overhead, clouds with fuzzy edges and wool peaks at the horizon.

| Share | First | Second |
|---|---|---|
| 0.22 | two yetis throw pillows over the flyer | llamas jump over the way and count, the flyer is number 4 |
| 0.5 | a mammoth with an itch in the trunk: ah ... CHOO | a cat's tail curls around the flyer |
| 0.78 | a comb as big as a bridge, one goes between two teeth | a baby's mobile with a music box |

The great sneeze calls `Moments.Lift(100)` when the flight has given that function (`design/lanes/requests/worlds-d.md`); without it nothing is thrown, only shown.

## Files

| File | Holds |
|---|---|
| `src/shared/Wool.luau` | what the recipes have in common: colours, small faces, tufts |
| `src/shared/Kit/items.luau` | star, ring, glow, puff (hazard: a pompom in a bad mood), nest, cell (a dream catcher) |
| `src/shared/Kit/{tower,cat,land,props,folk,moments}.luau` | llamas and braid; the cat; knolls, cloud, tree; what stands about; who lives here; what the moments need |
| `src/shared/Text.luau` | what is called out, in Spanish and Portuguese |
| `src/client/Cat.luau` | the ground: her breath, eyes, head, paws, and the tail that opens the way |
| `src/client/Place.luau`, `Moments.luau` | tower, knolls, beasts, silhouette, the sneeze after a puff; the six moments (`Moments.Force = 1 or 2`) |
| `core/client/Stage/Sky/Painters/fluff.luau` | the painted sky |

## Numbers

At most 72,000 triangles (`Recipes.CARVED`), at most 80,000 (45,000 on average over a flight) and twelve large things in one picture (`tests/crowd`), 320 parts, 12 as a silhouette.
Specs: `client`, `way` (22 free studs from every ranch and through all six moments, slow and fast), `sight`, `crowd`. Scenes: `gallery`, `climb`, `climb_b`, `dive`.

## Learnt

- Wool is a silhouette first: locks that stand out at the rim (`tufts` of `Craft.fluff`) say more than any pattern on the skin.
- One creature, whole and in the picture, beats five of which one sees a flank. Fewer things, further apart.
- What nobody can name goes. The first strangers asked "what is that?" four times; those four are gone.
- A sky of the same white as the wool hides it. Clouds got a violet belly, the ground whorls got darker.
- Something that moves out of the way must stay out of it for as long as somebody hangs there (`Cat.Step`, `held`).
