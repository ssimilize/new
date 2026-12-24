# Midnight Sea

A dream (`content/Dreams.luau`, rules in `design/DREAMS.md`): the bottom of the deep sea, dark and full of small lights.
Not in the rotation yet (`ready = false`). Never seen in Studio or on a phone; Spanish and Portuguese without a native reader.

What one tells friends: "The monster of the deep sea wears a nightcap, has a bedside lamp on his forehead and is afraid of the dark."

## The picture for the thumbnail

Black blue above, a green glow below. Right: the anglerfish, teeth as long as people, eyes like plates, the lamp warm over his face, a plush whale
in his fin. Left the hero in white. At 256 pixels one must read: deep sea, giant fish with a lamp, frightened.

## The climb (about 2.4 s; one night)

| Share | Moment | What happens | What makes it ours |
|---|---|---|---|
| 0 | the floor | rays from below, side by side | from below every ray smiles; these really do |
| 0.24 | `shoal` | "SHARK!!!" as long as a ship | it is a hundred small fish, they burst and laugh: "JUST US!" |
| 0.5 | `light` | a pretty light in the dark, two eyes, and behind them teeth | he screams louder than we do: "AAAAH!" |
| 0.78 | `night` | his lamp goes out: "IT'S DARK!!" | eighteen jellyfish switch themselves on around the way: "WE GLOW FOR YOU!" |

## The way home

| Share | Moment | What happens |
|---|---|---|
| 0.5 | `guide` | now he is brave: he swims beside the flyer with his lamp, the shoal is an arrow: "I'LL LIGHT THE WAY!" |

There is only one anglerfish (`client/Angler.luau`): head and tail, a jaw that opens, two pairs of eyes, fins, lamp on and off, nightcap, whale.
At home he sits in an open shell under a quilt and cannot sleep.

## Colours

Water from black blue to sea green, everybody's own light in aqua, pink and lamp yellow. Coral red belongs to the anglerfish alone.

## Rules it must keep

- At most three flashes a second (`python tools/flashes.py`), none with reduced motion: spec `flash`, scenes `flash` and `flash_home`.
  The jellyfish switch on one by one and stay on: a rising light, never a blinking one.
- 60,000 triangles, 320 parts in full, 12 as an outline, 22 free studs around the way.
- Whatever moves is put with `stay = true`.
- Own design: the deep sea as a genre. No fish, submarine, town or song of a known film or series; no orange fish with white stripes, no
  yellow submarine, no house in a pineapple.

## Measured

55,724 of 60,000 triangles, thin copies for far away included. Flashes on the way: not measured yet (`tools/flashes.py`).
