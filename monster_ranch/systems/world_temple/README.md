# Temple of the Winds

A dream (`content/Dreams.luau`, rules in `design/DREAMS.md`): marble, gold and laurel high over the clouds, on the morning after a storm.
In the rotation (`ready = true`) since 23 December 2026. Never seen in Studio or on a phone; Spanish and Portuguese without a native reader.

What one tells friends: "The god of thunder fills half the sky. Then he turns out to be a hamster on a cushion."

## The picture for the thumbnail

Azure sky, clouds with golden rims. Right: a throne of marble and gold as high as a house, and on it, on a red cushion, the hamster: round cheeks,
laurel wreath, a golden bolt as long as he is held high over his ear. Behind him the thunder he makes of himself: a dark cloud in his
own shape, eyes of gold. Front left the hero flies up through laurel rings and past stars. Bottom right one small winged pony.
At 256 pixels one must read: hamster, bolt, marble temple in the sky, somebody flies.

## The climb (about 2.4 s; something with a face every second)

| Share | Moment | What happens | What makes it ours |
|---|---|---|---|
| 0 | the floor | round marble discs with a sun of gold inlaid; the one on the way breaks, its rim stays. Between them small clouds with cheeks full of wind blow at the flyer | the winds have faces |
| 0.22 | `columns` | four pairs of columns shoot up out of the clouds, one after the other, a gable comes down on the last, one flies through. Not five and not closer: pale columns before blue sky flash. A wind with full cheeks blows beside them | the temple builds itself for you |
| 0.5 | `game` | statues sit round a board on a cloud. From far they jump about and grab a star from each other. When the flyer is near: FREEZE! All marble: the cat with a paw over the board, the bear with both paws up, the bunny with one behind her ear. Only the pupils follow. Behind them, on the inner side, the temple they should be guarding, its front to the flyer | statues cheat when nobody looks |
| 0.74 | `thunder` | the cloud behind the throne comes down beside the way, eyes of gold, "WHO DARES?" It falls apart in two halves: the hamster on a small white cloud, "ME!" There is only one of him: his throne is empty as long | the god is a hamster |

## The way home

| Share | Moment | What happens |
|---|---|---|
| 0.5 | `wreath` | leaves of gold fly together to a victor's wreath, 160 studs wide, round the way: "CHAMPION!" Winged ponies gallop beside the flyer |

The statues on the islands change their pose only while the camera looks elsewhere (`Statues.Loiter`), up and down.

## The land

Middle: a tower of round temples, one on the other, columns, golden roofs, stairs around it; on top the throne with the hamster, who sees everybody.
Near: islands of cloud with a broken column, a laurel tree and a statue that turns its head late. Far: long temples with gables, a paw of marble as high as a
house that lies in the clouds, columns that carry nothing.

## Colours

Sky deep azure to warm gold; marble warm white with **lavender blue shade** (white on white clouds is lost otherwise); gold for whatever is important,
laurel green, one red for cushions and sashes. The storm is the only dark thing, so it is the only one that frightens, for one second.

## Rules it must keep

- **Lightning never flashes.** A bolt is a thing of gold one can hold. What glows, glows on and off softly, in a second or more. At most three flashes a second in
  the picture (`python tools/flashes.py`), none with reduced motion: spec `flash`, scenes `flash` and `flash_home`.
- 60,000 triangles, 320 parts in full, 12 as an outline, 22 free studs around the way.
- Own design: no beard, no eagle, no trident, no name of any god. No film, no game. "FREEZE!" belongs to a game that children play everywhere; no giant doll.

## Measured

59,888 of 60,000 triangles. Flashes in the worst second: 3 up, 3 home. Everything of
marble is dull (`Marble.piece`: Plaster without a picture): on smooth plastic the low sun wipes out every flat eye.
The sky (`core/client/Stage/Sky/Painters/temple.luau`) must not turn: the painted sun stands where the light comes from.
