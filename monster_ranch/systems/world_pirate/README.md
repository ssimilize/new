# Pirate Sky

A dream (`content/Dreams.luau`, rules in `design/DREAMS.md`): ships that sail on the clouds of a red evening.
Not in the rotation yet (`ready = false`). Never seen in Studio or on a phone; Spanish and Portuguese without a native reader.

What one tells friends: "Arms as thick as trees came from everywhere, I thought that was it, and then the kraken only wanted a hug."

## The picture for the thumbnail

Coral sky, gold at the horizon. Right: the kraken, turquoise, as large as an island, his eyes shut with joy, a pirate ship in his arms, a hat
much too small on his head. Left the hero through ship's wheels. At 256 pixels one must read: kraken, pirate ship, hug.

## The climb (about 2.4 s; something with a face every second)

| Share | Moment | What happens | What makes it ours |
|---|---|---|---|
| 0 | the floor | gold pieces as large as houses; one bends open like a peel. Between them capybaras in tubs | nobody here is ever in a hurry, whatever happens |
| 0.24 | `pillows` | two galleons fire at each other, right across the way | they fire pillows, asleep: "PILLOW FIGHT!"; it snows feathers |
| 0.5 | `spout` | up through a waterspout full of sharks | they wear swimming rings with a duck's head: "WE CAN'T SWIM!"; one capybara takes his bath in it |
| 0.78 | `hug` | arms come from everywhere and close round the flyer, an eye opens | "HUG!" |

## The way home

| Share | Moment | What happens |
|---|---|---|
| 0.5 | `treasure` | the treasure chest has grown legs and runs, losing gold; captain and sailor row after it: "COME BACK, TREASURE!" |

There is only one kraken (`client/Kraken.luau`): a head, eyes and mouths laid on it, eight arms of 13 pieces each that follow a curve of five
points and stretch like rubber. `Kraken.Arms` says how he holds them at home, `Kraken.Lend` gives him to a moment.

## The land

Middle: the kraken, half asleep, a galleon in his arms like a cushion. He turns to whoever flies round him.
Near: rowing boats, small islands with an X, lighthouses, clouds.
Far: galleons under sail, a mountain that is a capybara asleep with a palm on his back and an orange on his head.
In the way: a puffer fish who has heard enough about capybaras.

## Colours

The kraken is the only large thing in turquoise, against a coral sky. Ships are brown and gold, canvas cream and red.

## Rules it must keep

- At most three flashes a second (`python tools/flashes.py`), none with reduced motion: spec `flash`, scenes `flash` and `flash_home`.
- 60,000 triangles, 320 parts in full, 12 as an outline, 22 free studs around the way. The arms stop outside of them.
- Whatever moves is put with `stay = true`.
- Own design: pirates as a genre, no hero of any series (no straw hat, no scar, no crew of theirs), no skull: the flag shows a capybara.

## Measured

about 55,400 of 60,000 triangles, thin copies for far away included. Flashes on the way: not measured yet (`tools/flashes.py`).
