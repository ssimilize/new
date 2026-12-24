# Jelly Lagoon

The second world: everything is jelly, everything is alive, and in every belly sits something that should not be there. A pack for the
Stack (`core/client/World/README.md`); no server, no contract. How worlds are made: `systems/world_toon/README.md`.

## What the player sees

- **The ground is a jellyfish as large as a village.** From below her light (sixteen rays, four horseshoes), ribbons, eleven arms with pearls; from above her face, wide awake, looking up at whoever falls home. The way goes through her mouth. She blows bubbles of gum: whoever comes bursts one, her eyes squeeze shut, a wave runs through her arms, and two seconds later she blows the next.
- **The tower is four heads one on another**, each on a mould one can look into: a frog that has swallowed a grand piano (it plays when somebody is near), an axolotl with a goldfish, a hippo with somebody's sock, a pufferfish with a duck.
- **At each height one slice of cake** with a gummy bear that is glad to see you, and far out one bubble with somebody in it: a bear in a bathtub, a whale that has not found out yet.
- **Six moments**, three on every flight; the height of the flight picks (`Moments.Pick`):

| Share | First | Second |
|---|---|---|
| start | eight gummy bears hold hands around the way and do the wave | a cow on a diving board jumps: a bomb |
| middle | the whale: in at her mouth, out with a sneeze | an octopus juggles islands, bears and jellyfish |
| end | a pudding that trembles before a spoon | cow, calf and octopus swim in step |

**The whale** is hollow (`jelly/whale`, mouth at +z, 200 long) and carried along the way with the flyer: in at a quarter of the world,
out at two thirds, never longer than three seconds. Everything is computed from the second of the climb. Each rib is a string: it
sounds and shines when the flyer passes. The back door opens by the distance to the flyer, so it is never in the way.

## Files

| File | Holds |
|---|---|
| `src/shared/Goo.luau` | the look: colours, drips, `clear` (glass jelly with a rim and highlights), `glaze` (the same, not see-through, one part) |
| `src/shared/Critter.luau` | the nine animals, eight with carved faces, and `gummy`, the bear for a small place with eyes laid on (a third of the triangles); `wet(make, body, options)` makes any body wet and gives it a face |
| `src/shared/Kit/items.luau` | star, ring, glow, wall (hazard), nest, weather cell |
| `src/shared/Kit/{tower,floor,land,moments,whale}.luau` | heads, moulds and what is in them; the jellyfish; island, bubble, tub, bears; cow, octopus, calf, pudding, spoon; the whale in pieces |
| `src/client/Medusa.luau` | the ground: her pulse, her arms, the bubble, the lids |
| `src/client/Place.luau` | tower, near, far, silhouette; the piano, an eighth at a time; young whales on their round |
| `src/client/Moments.luau`, `More.luau` | the six moments (`Moments.Force = 1 or 2`) |

## Numbers

At most 70,000 triangles (`Recipes.CARVED`, because the giants have carved faces), at most 80,000 (45,000 on average over a flight) and twelve large things in one
picture (`tests/crowd`), 320 parts with moments, 12 as a silhouette. 22 studs around the way stay free, 14 in the moving moments.
Specs: `client` (budget, who wakes up, the bubble), `way` (all eight ranches, in at the mouth and out at the door at three speeds,
the second plays while they move), `sight`, `crowd`.

Pictures: `python tools/shot.py world_jelly/climb --strip 3 --size 1136x640`, `more` (second plays), `dive`, `foot`, `gallery` (every prop).

## Learnt

- A face carved into see-through jelly is lost: heads are opaque and very glossy, only bellies are clear.
- One thing in a mould is a joke, four are a storeroom.
- A carved face costs 2,000 triangles. Eight of them in a ring are too many as soon as other giants stand behind: what is small or already past gets the light copy (`Goo.ball` for eyes, 90 triangles each).

Open: the jelly wall throws the flyer aside, but not yet into a line of stars; that is a change of the flight (`design/lanes/requests/worlds-a.md`).
