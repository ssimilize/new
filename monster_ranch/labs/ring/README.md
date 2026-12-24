# Ring: can a kitten and a hill fight in one picture?

A lab for risk 3 of `design/wild/DESIGN.md`. Two monsters, four bodies each (2, 8, 26, 96 studs), a beat of 2.4 s.
Answer: **yes, at 96 studs**, with a group photo instead of a side view. Look at `shots/`.

## The camera: a group photo
Everybody has a row, small ones in front, big ones at the back, so far from the lens that a size always takes the same
share of the picture, whoever stands beside it. The size on the screen says the size. FOV 55, all numbers in `Places.luau`.

| | kitten | horse | house | hill |
|---|---|---|---|---|
| studs | 2 | 8 | 26 | 96 |
| share of the picture's height (at its place; the head is nearer) | 28 % | 36 % | 46 % | 64 % |
| row, studs from the lens | 7 | 21 | 54 | 144 |

| mine / wild: lens height, degrees up | kitten | horse | house | hill |
|---|---|---|---|---|
| kitten | 0.9, -1 | 0.9, 3 | 0.9, 8 | 0.9, 16 |
| horse | 0.9, 3 | 3.6, 2 | 3.6, 7 | 3.6, 15 |
| house | 0.9, 8 | 3.6, 7 | 8, 6 | 8, 14 |
| hill | 0.9, 16 | 3.6, 15 | 8, 14 | 8, 15 |

Mine is always left, the wild one right, both turned half to the lens. The lens never turns sideways and never zooms, it
rises, sinks and nods (critically damped, there after 0.45 s): no cut, no swing, a level horizon.
**The height of the hill does not change the picture**, only the room: 96 stands 144 studs from the lens, 72 at 108, 60 at 90.

**A body of "1" is not 1 tall for the eye.** Crown, flames and floating make a yeti 1.6 and a manta 1.25; their faces left the
picture. `Places.fit` makes everybody of a size stand equally tall. `lune run labs/ring/real [own|fit]` counts it: eyes of
the 36 families in the picture, hill against kitten: real ring 5, this camera 30, with `fit` 36.

## Timings
Round 2.4 s = four beats of 0.6. 0 clash; 0.5 the wild one pops; 2.2 answers close, both run; 2.4 clash. A star that shrinks
somebody gets a round of its own: the gag plays out, the loser pops smaller, its lights fly over.
Pop 0.25 s, settled at 0.5 s. Up: crouch 0.07, the new body stands in its row at once but only as tall as looks like the old
one, swells to 112 %, sits down hard, wave of dust, thud. Down: long and thin, whirls 0.12, poof, a small one falls out and
bounces twice. Up is heavy, down is light.
`Stage.Beat` runs at 120 a minute; 2.4 s at 100 does not fit it, so the lab has its own clock.

## Rules, played 20,000 times (`lune run labs/ring/play`)
| 4 lights against 3 | wins: random / reads 70 % / reads all | no winning answer | wild has one choice only |
|---|---|---|---|
| as designed, both must change | 12 / 53 / 88 % | 33 % | 65 % |
| mine may stay | 14 / 87 / 100 % | 0 % | 66 % |
| mine may stay, the wild one only when it has one other body | 14 / 93 / 100 % | 0 % | 33 % |

About 6.5 clashes, 22 s. With 4 against 3 nobody ever reaches 8 lights: no hill in such a fight.
Dull: a wild one without lights stays a kitten, and the last two beats are always "press horse".

## Thrown away
- Flat side view: the kitten is 2 % of the picture, 6 points on a phone.
- Over the hill's shoulder: the same, and one sees the hill from behind.
- The hill bends down: its belly fills the picture, the face is gone; other families bend differently.
- Bodies squeezed to 4, 8, 16, 31 studs: not needed any more.
- Shares of 34, 50, 68, 92 %: right for a slim cat, everybody else loses the head. The real ring still has them (24 Dec).
- Dust, stars and rings as large as the body: a hill hides itself. They are shares of the picture now.
- A `UIScale` over the buttons: moves what hangs on the right edge.
- Pops that travel from row to row: they flew through the lens. Now they swell on the spot (`Fighter:_popping`).

## For the real system
Take `Places` (camera), `Fighter` (pops, stars, lights), `Clashes` (ten little films in shares of the body heights, so they
work for any family and size), `Rules.choices` with `stay`. Critters needs one line: `critter.press` (`patch.json`).

Cost: a full body is about 7 MB and 12,000 to 23,000 triangles (`core/client/Critters/README.md`, not measured here); the
lab keeps eight, the real system must not: only the body worn, the next one light.

## State
All headless; Studio was busy and the PC short of memory, so nothing was seen in the engine's own light.
- `shots/sixteen_pairs.jpg`: the final state (afterwards only the clouds moved behind the hill, not seen again).
- `six_clashes`, `ideas`, `hills_96_72_60`, `kitten_against_hill`: one or two mendings older (heads a little larger, dust too large).
- `fight.mp4`: older as well; the buttons were not at the edge yet. `real_ring.jpg`: systems/ring, 24 Dec, for comparison.
- `Places.fit` was seen with two families; for the other 34 it is only counted (`real.luau`).

## Running it
`python labs/ring/film.py labs/ring/scenes/pairs.luau` (only the sixteen) or `scenes/all.luau` with `--size 568x320 --scale 1 --strip 0`, then `sheet.py pairs` ...
`lune run labs/ring/measure [hill]` the sixteen pairs as numbers. `build.py`, `studio.py`, `lease.sh`: the place for Studio.
`lune run scripts/runtime/worker -- labs/ring/systems/ring_lab/tests/Rules.spec.luau` the spec.
