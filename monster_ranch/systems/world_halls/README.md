# Lost Halls

A dream (`content/Dreams.luau`, rules in `design/DREAMS.md`): endless yellow rooms, humming lamps, tiled pools, doors that hang in the air. Cute-spooky.
**Being built: `ready = false`.** It stands and its checks are green; it waits for the lead's look.

What one tells friends: "This is where all the lost socks go. The monster round the corner IS a sock, it is a hundred studs tall, and it only looks for its pair."

## The picture for the thumbnail

A yellow hall without end, rows of lamps running into the haze, a pool of turquoise tiles below. Right: round the corner of a yellow wall leans a giant sock,
raspberry with cream stripes, two wet eyes, red cheeks, shy smile. On the wall behind it its shadow: a monster with claws. Front left the hero flies up out of
the pool through swim rings and past stars. Bottom right one small sock that peeks out of a laundry basket.
At 256 pixels one must read: yellow rooms, giant shy sock, scary shadow, somebody flies.

## The climb (about 2.4 s; something with a face every second)

| Share | Moment | What happens | What makes it ours |
|---|---|---|---|
| 0 | the floor | square pools of glass and tiles hang in the air, swim rings and ducks on them; one breaks through the water of the one on the way: PLOP | one swims into the world |
| 0.22 | `doors` | three door frames stand in the air, one behind the other; every door swings open just before one flies through | the halls let you in |
| 0.47 | `shadow` | a wall, and on it the shadow of something with claws and teeth grows: "WHO'S THERE?" | everybody knows this moment |
| 0.7 | `sock` | round the corner comes a sock, a hundred and forty studs tall, blushing: "...HI?", and the monster on the wall is a sock's shadow | the monster is shy |

## The way home

| Share | Moment | What happens |
|---|---|---|
| 0.5 | `pair` | from both sides a giant sock leans in, their heads touch over the way like a heart: "MY PAIR!" One flies through between them |

## The land

Middle: a tower of rooms like a doll's house, one on the other, each turned a little; wallpaper, a door, a chair that stands on the ceiling, a pool on the roof with a
rubber duck as high as a house.
Near: corners of rooms that float, with a plant, a lonely chair or a laundry basket. Behind the corners small socks lean out (`Socks.luau`): whoever comes
near and looks sees one jump back. Far: halls one looks into, stairs to nowhere, pools whose water runs over the edge, washing lines full of socks nobody came for.

## Colours

Everything warm butter yellow, its shade **orange, never green or grey** (yellow gets dirty at once); cream for frames and skirting boards. Against it one cold colour, the
turquoise of the pools (below, so on the way home everything yellow stands before it), and one hot one, the raspberry of socks and swim rings: whatever matters is raspberry.

## Rules it must keep

- **Lamps hum, they never flicker.** What glows, glows on and off softly, in a second or more. At most three flashes a second in the picture (`python tools/flashes.py`), none
  with reduced motion: spec `flash`, scenes `flash` and `flash_home`.
- Spooky for one second, then it is funny. No dark, no blood, no thing that hunts.
- 60,000 triangles, 320 parts in full, 12 as an outline, 22 free studs around the way.
- Own design: the genre is "lost in endless rooms". No known monster of it, no number of a level, no sign or logo, no film, no game.

## Where things are

`Yellow.luau` light, wallpaper, lamps and faces; `Kit/folk` socks, shadows, lamp; `Kit/land` rooms, doors, pools; `Kit/items`; `client/Ceiling` the floor of pools;
`client/Moments`; `client/Socks`. The sky is `core/client/Stage/Sky/Painters/halls.luau`: halls all round, `Turn = 0`, calm at azimuth 300 over 0 to 35.
Pictures: `python tools/shot.py world_halls/{poster,climb,dive,land,folk}`. Three doors, not four, and 84 studs apart: more of them flash too often.
