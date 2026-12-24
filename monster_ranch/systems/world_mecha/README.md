# Robot Hangar

A dream (`content/Dreams.luau`, rules in `design/DREAMS.md`): a launch base over a blue planet, the sun comes up.
Not in the rotation yet (`ready = false`). Never seen in Studio or on a phone; Spanish and Portuguese without a native reader.

What one tells friends: "There is a robot as high as a church, he crows like a rooster, a chick drives him, and he gives you a fist bump with
his rocket fist."

## The picture for the thumbnail

Cobalt sky, the edge of the planet, the sun. Right: the robot, comb, glowing eyes, open beak, the chick waving in his cockpit; his fist, as large as
the hero, comes at the lens. Left the hero through rings of armour. At 256 pixels one must read: giant robot, fist, somebody flies.

## The climb (about 2.4 s; something with a face every second)

| Share | Moment | What happens | What makes it ours |
|---|---|---|---|
| 0 | the floor | round blast doors with an egg painted on them; one opens like a shutter. Marshals on hover plates look down | everybody who works here is a chick |
| 0.24 | `gate` | three gates of armour count down, "3 2 1", their lamps turn from red to green | the marshals dance with their light sticks |
| 0.5 | `swarm` | a swarm of rockets with trails of smoke chases the flyer | they are eggs and only want to come along: "WAIT FOR US!"; they catch up and hatch |
| 0.78 | `fist` | the robot shoots up on four flames and crows: "COCK-A-DOODLE-DOO!"; his forearm leaves him as a rocket | it stops before the flyer, very gently: "FIST BUMP!" |

## The way home

| Share | Moment | What happens |
|---|---|---|
| 0.5 | `battery` | his battery is empty: asleep he hangs on four eggs who carry him home: "LOW BATTERY..." |

There is only one robot (`client/Robot.luau`): 25 pieces on their joints like a doll. `Robot.Pose` takes angles for every joint, `Robot.Lend` gives
him to a moment. What stands left and right is the same piece turned round, so he costs half; only his fists are two.

## The land

Middle: the tower that holds him by the shoulders; he sleeps on his feet until somebody comes.
Near: platforms with a crane that lifts an egg, radars that listen, tanks that snore, satellites, marshals who wave.
Far: the mother ship, a hen of steel who broods on a nest of beams; more towers.
In the way: a mine that got up on the wrong side.

## Colours

Armour white, petrol, the coral of a comb; yellow with black stripes only where it moves. What is alive glows mint. The air is cobalt and peach.

## Rules it must keep

- At most three flashes a second (`python tools/flashes.py`), none with reduced motion: spec `flash`, scenes `flash` and `flash_home`.
- 60,000 triangles, 320 parts in full, 12 as an outline, 22 free studs around the way. The fist stops outside of them.
- Whatever moves is put with `stay = true`.
- Own design: no robot of any film, series or toy line (no golden V on the forehead, no red-blue-yellow, no lion on the chest); no letters.

## Measured

about 49,300 of 60,000 triangles, thin copies for far away included. Flashes on the way: not measured yet (`tools/flashes.py`).
