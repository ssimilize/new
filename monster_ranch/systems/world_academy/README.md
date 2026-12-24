# Star Academy

A dream (`content/Dreams.luau`, rules in `design/DREAMS.md`): a school of magic under a green night.
Not in the rotation yet (`ready = false`). Never seen in Studio or on a phone; Spanish and Portuguese without a native reader.

What one tells friends: "The professor is an owl as high as a tower, he sleeps through his own lesson, and the class turned him into a teapot."

## The picture for the thumbnail

Green northern lights, gold candles. Right: the owl, wide awake, eyes like ponds, his hat askew, wings half open, on a pile of books. Left the
hero. At 256 pixels one must read: school of magic, giant owl, startled.

## The climb (about 2.4 s; one lesson)

| Share | Moment | What happens | What makes it ours |
|---|---|---|---|
| 0 | the floor | round windows of coloured glass from below, a star asleep in each | in the crystal balls between them a pupil presses his nose flat |
| 0.24 | `books` | a flock of books crosses the way like geese | the librarian, a very small mouse, is louder than all of them: "SHHH!" |
| 0.5 | `owl` | "ZZZ...", his bubble grows and bursts, "WHO?!" | his head turns round twice before it finds the flyer |
| 0.78 | `spell` | three pupils cast a spell across the way: "HOCUS POCUS!" | the professor is a teapot now: "OH NO!" |

## The way home

| Share | Moment | What happens |
|---|---|---|
| 0.5 | `broom` | he flies home asleep on a broom that is much too small, the class carries it: "DON'T WAKE HIM!" |

There is only one professor (`client/Owl.luau`): body, a head that turns as often as one likes, two faces, wings, glasses, hat, bubble, and the
teapot he sometimes is.

## Colours

Green night, moss, gold light. Velvet and wine red belong to cloth and books, warm brown to the owl alone.

## Rules it must keep

- At most three flashes a second (`python tools/flashes.py`), none with reduced motion: spec `flash`, scenes `flash` and `flash_home`.
- 60,000 triangles, 320 parts in full, 12 as an outline, 22 free studs around the way.
- Whatever moves is put with `stay = true`.
- Own design: the school of magic as a genre. No school, house colour, crest, spell, scarf or pupil of a known series, no round glasses with a scar.

## Measured

58,302 of 60,000 triangles, thin copies for far away included. Flashes on the way: not measured yet (`tools/flashes.py`).
