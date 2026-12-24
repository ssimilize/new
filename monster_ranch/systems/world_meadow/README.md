# Block Meadow

A dream (`content/Dreams.luau`, rules in `design/DREAMS.md`): a land where everything is made of cubes, animals and clouds too.
Not in the rotation yet (`ready = false`). Never seen in Studio or on a phone; Spanish and Portuguese without a native reader.

What one tells friends: "Everything there is a cube, except one enormous sheep who wears foam corners so that nobody notices."

## The picture for the thumbnail

A lilac morning over butter yellow. Right: the round sheep, as large as his hill, blushing, his eight corners flying off; a cow on a cow
under a hen who look at him. Left the hero. At 256 pixels one must read: block world, giant round sheep, embarrassed.

## The climb (about 2.4 s; one story)

| Share | Moment | What happens | What makes it ours |
|---|---|---|---|
| 0 | the floor | pieces of meadow from below, roots and earth | carrots with a face hang in it, moles dig through |
| 0.24 | `cows` | cows are stacked, they are cubes after all: "MOO!" "MOOO!" | a hen lands on top, painted like a cow, and is very pleased |
| 0.5 | `round` | a row of sheep like dice, one of them rather large: "NOTHING ROUND HERE!" | he holds his breath, and the corners come off: "OOPS!" |
| 0.78 | `roll` | a ring of logs builds itself round the way | he rolls in it, round and round the flyer: "I CAN ROLL!" |

## The way home

| Share | Moment | What happens |
|---|---|---|
| 0.5 | `down` | he rolls home beside the flyer, "WHEEE!", and the others tumble after him, corner over corner |

On the pieces of land beside the way one sees what people do in a land of cubes: a mine whose rails run over the edge, a square duck with
her duckling, a bunny who builds a house and holds the plan upside down, a rainbow in steps (`shared/Kit/more.luau`).

There is only one of him (`client/Sheep.luau`): body, head, two faces laid on it, eight corners of foam that know where to sit and how to fly off.

## How it is drawn

`shared/Cube.luau`: land out of cubes of 6 to 9 studs (only the faces one sees, no two of quite the same colour), animals out of boxes with
soft edges. The sheep alone is one smooth skin.

## Colours

Lilac sky and lilac shade, grass, earth, wheat. The round one is cream and rose.

## Rules it must keep

- At most three flashes a second (`python tools/flashes.py`), none with reduced motion: spec `flash`, scenes `flash` and `flash_home`.
- 60,000 triangles, 320 parts in full, 12 as an outline, 22 free studs around the way.
- Whatever moves is put with `stay = true`.
- Own design: a world of blocks as a genre. No texture, animal, monster or tool of a known game, no drawn pixels on a cube.

## Measured

50,324 of 60,000 triangles, thin copies for far away included. Flashes on the way: not measured yet (`tools/flashes.py`).
