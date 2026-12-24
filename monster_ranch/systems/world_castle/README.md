# Dragon Castles

A dream (`content/Dreams.luau`, rules in `design/DREAMS.md`): a bright night of violet and rose, castles on needles of rock, a dragon as large as his tower.
Not in the rotation yet (`ready = false`). Never seen in Studio or on a phone; Spanish and Portuguese without a native reader.

What one tells friends: "The dragon roars at you, breathes fire over the whole wall, and it was only to toast the knights' marshmallows."

## The picture for the thumbnail

A night from indigo to rose, a full moon. Right: a crimson dragon with a golden belly, upright on a castle that is too small for him, wings wide open,
roaring. Front left the hero flies up through crowns of gold and past stars. Bottom left a small cat knight with a marshmallow on his lance, bottom
right a baby dragon. At 256 pixels one must read: dragon, moon, castle, somebody flies.

## The climb (about 2.4 s; something with a face every second)

| Share | Moment | What happens | What makes it ours |
|---|---|---|---|
| 0 | the floor | round gates of oak in rings of stone, a lion with a ring in his mouth, a coat of arms with a marshmallow; the one on the way breaks, its ring stays. Between them flames in iron baskets look at the flyer | the coat of arms is a proud marshmallow |
| 0.25 | `guard` | three pairs of guard towers shoot up, on each a small knight; their lances cross over the way: "HALT!" Then they see who it is, lift them and hop | on every lance a marshmallow that is more worried than the flyer |
| 0.5 | `roar` | the dragon leaves his castle and opens his wings before the moon: "ROOOAR!" | the moon was asleep, and wakes up |
| 0.77 | `fire` | he breathes fire along the castle wall, over the heads of six knights | they hold their marshmallows into it: brown, blissful, "TOASTY!" |

## The way home

| Share | Moment | What happens |
|---|---|---|
| 0.5 | `race` | he overtakes the flyer, a knight on his back, looks round and laughs: "RACE YOU!" |

There is only one dragon (`Dragon.Lend`): a moment borrows him, then his castle is empty as long.

## The land

Middle: a tower of castle storeys; on top a hoard, and the hoard is marshmallows. On it the dragon, his tail around it, who looks at whoever comes.
Near: islands of rock with a camp fire and a knight who roasts his own, firs, small clouds; three baby dragons play tag around the tower.
Far: whole castles, bridges between needles of rock. The moon is a thing, not a painting (`Moon.luau`): the painted sky turns with the ranch, and
she has to stand behind the dragon from all eight.

## Colours

Sky indigo to rose and gold; stone violet with rose light from the right; roofs crimson, sky blue and gold; moss of deep green. Crimson and amber belong to the dragon
alone, so he is the first thing one sees; white is only for marshmallows and the moon.

## Rules it must keep

- **Fire never flashes.** It is a thing of clay with ribs of yellow that turns; it grows and shrinks once. At most three flashes a second in the picture
  (`python tools/flashes.py`), none with reduced motion: spec `flash`, scenes `flash` and `flash_home`.
- 60,000 triangles, 320 parts in full, 12 as an outline, 22 free studs around the way.
- Whatever moves is put with `stay = true`: a moment that clears its stage would put a wing of the dragon back on the shelf.
- Own design: no dragon, knight or castle of any film or game. Nobody is hurt, nothing burns that did not want to.

## Measured

59,221 of 60,000 triangles. Flashes in the worst second: 1 on the way up, 1 on the way home (`tools/flashes.py`).
