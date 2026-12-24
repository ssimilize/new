# Sugar Kingdom

A dream (`content/Dreams.luau`, rules in `design/DREAMS.md`): a kingdom that came out of the oven, under a sky of mint ice cream.
Not in the rotation yet (`ready = false`). Never seen in Studio or on a phone; Spanish and Portuguese without a native reader.

What one tells friends: "There is a pudding who is king, and he tries to be strict, but he wobbles and has to laugh."

It must not look like Jelly Lagoon (`jelly`): that one is clear, wet and violet. This one is baked, whipped and creamy; nothing is see-through.

## The picture for the thumbnail

Mint sky. Right: King Pudding, caramel cap, moustache of whipped cream, crown of golden wafers, laughing with his eyes shut, his cherry in the air.
Left the hero through a doughnut ring. Below cake with icing that runs. At 256 pixels one must read: pudding with a crown and a face, somebody flies.

## The climb (about 2.4 s; something with a face every second)

| Share | Moment | What happens | What makes it ours |
|---|---|---|---|
| 0 | the floor | biscuits and doughnuts; one biscuit goes crunch and keeps the marks of teeth. Cupcakes look down | the biscuit was happy to see somebody |
| 0.24 | `march` | the guard, biscuits in tall chocolate hats, marches over a rainbow of icing, all one way | their captain, half as high, points the other way: "THE OTHER LEFT!" |
| 0.5 | `king` | the king rises out of whipped cream: "BOW DOWN!" | he wobbles, and laughs at himself: "HIHIHI!", his cherry flies off |
| 0.78 | `cherry` | a cake as high as a house has no cherry and is close to tears | his cherry falls on it from the sky: "CHERRY ON TOP!", now it beams |

## The way home

| Share | Moment | What happens |
|---|---|---|
| 0.5 | `slide` | a river of chocolate falls beside the way; captain and guard ride down it in waffles: "WHEEE!" |

There is only one king (`King.Lend`): a moment tells him where he is, how much he wobbles and whether he still has his cherry. His body is
stretched and bent around his foot, crown and cherry come a moment later.

## The land

Middle: two storeys of cake, on them the king, who turns to whoever comes and breathes.
Near: ice-cream cones that dream, towers of macaroons, lollipops; four puddings around the foot of the cake sleep like hills.
Far: the castle of waffle with cones for roofs, slices of cake as high as cliffs with a fall of chocolate, more hills.
In the way: broccoli, the only healthy thing in the kingdom, and offended.

## Colours

Custard yellow, caramel, chocolate, strawberry rose, cream; mint is the air. The red of a cherry is only for cherries and what matters.

## Rules it must keep

- At most three flashes a second (`python tools/flashes.py`), none with reduced motion: spec `flash`, scenes `flash` and `flash_home`.
- 60,000 triangles, 320 parts in full, 12 as an outline, 22 free studs around the way.
- Whatever moves is put with `stay = true`.
- Own design: no character or place of any sweets game or film (no gummy bears either, they live in Jelly Lagoon); no letters on sweets.

## Measured

59,567 of 60,000 triangles. Spec `flash` passes: at most three flashes a second up and home, none with reduced motion.
