# Toy Room

A dream (`content/Dreams.luau`, rules in `design/DREAMS.md`): a child's room in the evening, and one is as large as a toy.
Not in the rotation yet (`ready = false`). Never seen in Studio or on a phone; Spanish and Portuguese without a native reader.

What one tells friends: "There is a giant kitten in there, and she grows longer and longer until she boops you."

## The picture for the thumbnail

A warm room, night in the window. Right: the face of a calico kitten as large as the room, pupils wide, one paw with rose beans stretched out to the
lens. Left the hero, as small as a toy, flies up through rainbow rings. Bottom right the red locomotive. At 256 pixels one must read: kitten, paw,
somebody small flies.

## The climb (about 2.4 s; something with a face every second)

| Share | Moment | What happens | What makes it ours |
|---|---|---|---|
| 0 | the floor | toy drums with a paw or a star on their skins; one goes boom, rags of paper hang in it. Rubber ducks look down | the star on the drum smiles |
| 0.24 | `train` | a wooden train loops the loop around the way: "CHOO CHOO!", teddy and robot wave | it wakes the kitten |
| 0.5 | `book` | a picture book falls open, a paper sea with a whale, a ship and a sun stands up in it: "ONCE UPON A TIME..." | over its edge two huge eyes want to hear the story too |
| 0.78 | `boop` | she has grown all the way up here; her pupils get wide, her paw comes and touches: "BOOP!" | she only wants to play |

## The way home

| Share | Moment | What happens |
|---|---|---|
| 0.5 | `hush` | she sleeps again, her face to the ceiling, and Z after Z rises from her; teddy and robot fly along on gliders of exercise paper, a paw before their mouths: "SHHH!" |

There is only one kitten (`Kitten.Lend`): a moment tells her where her head and her paws are, her body is a chain of links that reaches there from
her cushion, however far it is.

## The land

Middle: her cushion, she on it; she turns to whoever comes and follows with her eyes once she is awake.
Near: towers of blocks, balloons with a basket and somebody who waves, mobiles, three mice in paper planes.
Far: shelves on ropes with a doll's house, a rocking horse, a mushroom that glows.

## Colours

The wood of old toys: warm honey, tomato red, teal, sun yellow, a night of deep blue in the window. White is only for paper.

## Rules it must keep

- At most three flashes a second (`python tools/flashes.py`), none with reduced motion: spec `flash`, scenes `flash` and `flash_home`.
- 60,000 triangles, 320 parts in full, 12 as an outline, 22 free studs around the way. The paw stops outside of them.
- Whatever moves is put with `stay = true`.
- Own design: no toy brand (no bricks with studs), no character of any film; no letters on blocks or in the book.

## Measured

58,289 of 60,000 triangles.
