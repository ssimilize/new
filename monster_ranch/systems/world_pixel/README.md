# Pixel Land

A dream (`content/Dreams.luau`, rules in `design/DREAMS.md`): the inside of an old game, everything a sprite of cubes.
Not in the rotation yet (`ready = false`). Never seen in Studio or on a phone; Spanish and Portuguese without a native reader.

What one tells friends: "I got to the final boss, and he cried because nobody had ever made it that far."

## The picture for the thumbnail

The calm side of the sky, a rainbow over a green hill. Right: the final boss on his castle, violet, horned, crying for joy, who holds out his heart.
Left the hero through golden rings. At 256 pixels one must read: pixels, final boss, tears of joy.

## The climb (about 2.4 s; something with a face every second)

| Share | Moment | What happens | What makes it ours |
|---|---|---|---|
| 0 | the floor | blocks as large as houses, seen from below | they have a face and know what is about to happen to them |
| 0.24 | `snake` | the snake of an old telephone runs in a square round the way, longer and longer | it finds something to bite: "OUCH! MY TAIL!" and the pain runs all the way round |
| 0.5 | `boss` | "FINAL BOSS!": he rises with claws and a bar of hearts | somebody has really come: "YOU CAME!" and he jumps up beside the flyer |
| 0.78 | `player` | he comes along, still in tears, and pulls two pads out of his cloak, a violet one and one that nobody has ever used: "PLAYER 2?" | the final boss does not want to win, he wants somebody to play with |

## The way home

| Share | Moment | What happens |
|---|---|---|
| 0.5 | `umbrella` | the boss sinks beside the flyer under his umbrella and waves: "SAME TIME TOMORROW?" |

There is only one boss (`client/Boss.luau`): body, head, three faces laid on it, two claws, an umbrella, two pads.

## How it is drawn

`shared/Dot.luau`: rows of letters become a slab of cubes, one letter one dot. Large pictures are painted on a canvas out of ovals and
rectangles, then get a dark rim one dot wide. Whatever belongs to the game moves in steps (eight a beat), nothing glides or bends.

## Colours

Sky blue, grass, earth, gold. Violet belongs to the boss alone.

## Rules it must keep

- At most three flashes a second (`python tools/flashes.py`), none with reduced motion: spec `flash`, scenes `flash` and `flash_home`.
- 60,000 triangles, 320 parts in full, 12 as an outline, 22 free studs around the way.
- Whatever moves is put with `stay = true`.
- Own design: the genre, never a game. No block with a question mark, no green pipe, no plumber, no mushroom, no ghost of a maze.

## Measured

30,486 of 60,000 triangles, thin copies for far away included. Flashes on the way: not measured yet (`tools/flashes.py`).
