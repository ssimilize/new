# Hero

Everybody on the ranch is their own hero. The characters of Roblox go on walking, unseen; the heroes stand on their feet.
What one wears is chosen in `systems/hero_studio`; what a hero is, how she moves and what a piece must be stands in `design/HERO.md`.

## Where things are

| Part | Place |
|---|---|
| Body, sewing, paint, poses, scenes, sway, mood: numbers only, no Roblox objects | `packages/Wear` |
| The same as instances: one hero, the one who walks, the one who flies, live pictures, awakening | `core/client/Hero` |
| Who is a hero, what they wear, what others see of a dance | `src/client/init` (its header is the API) |
| What happens in the game and what she does about it: one table, `CUES` | `src/client/Feels` |
| Things for her hand and companions, one file each (HERO.md 5e, 5f) | `src/shared/Wear/hand`, `src/shared/Wear/friend` |
| The helper both are built with | `src/shared/Held` |
| The first set, by which all others are judged | the other folders of `src/shared/Wear` |

Hair, wings, clothes and effects have systems of their own: `hero_hair`, `hero_wings`, `hero_wear`, `hero_fx`.

## A new thing for her hand, a new companion

1. One file in `Wear/hand` or `Wear/friend`, with `Held.new` or `Held.friend`. It needs an idea and a life of its own: what it does while she
   stands, runs and falls, and what it does when she uses it.
2. `lune run systems/hero/tools/weigh hand/<id>` (at most 3400 triangles with ink, 2800 for a companion).
3. `lune run systems/hero/tools/view "storm+hand/<id>" held` or `"storm+friend/<id>" friend`: four sides, in seconds. Look at it from the front.
   Signs and letters are painted as seen from behind: turn them round in x.
4. `lune run scripts/test -- hero/held hero/friend`, then the numbers and names of the studio (`systems/hero_studio/README.md`, "A new piece").

## Tools (all without Studio)

| | |
|---|---|
| `view "<look>" [set] [name]` | a look from all sides; `film <name> "pose:sec ..." pictures yaw` for a movement; `ROWS=<file>` tries poses before they are in the kit |
| `puppet <scene> ...`, then `puppet.py` | the timing of a scene as a row of small figures, a hundred in two seconds |
| `clear` | hands and feet that go into her own body, in every pose and scene |
| `reach` | which angles bring a hand to a place |
| `weigh <slot>[/id]` | triangles near and far |
| `swaytest`, `face` | chains at rest; all looks of a face |

## Proofs

`pieces_1` to `pieces_8` measure every piece of every hero system, near and far; `held`, `friend` and `acts` play each thing, companion and scene;
`suit` proves that she is dressed in every look; `client_hero`, `client_everybody`, `client_memory`, `client_awaken`, `client_awaken_gone` run the real client.

## Not measured yet

Only Studio can say: the time of a step with twelve heroes, the memory of twelve far ones on a phone, the frame rate of an awakening.
