# Odd

One of them is not what it seems: five of the thirty ways to a friend (`design/wild/WAYS.md` 4, rows 9, 14, 16, 17, 28). All are certain, a
slip is a joke, and the server decides by place, size and its own clock.

| way | what gives it away | what one does | server / client |
|---|---|---|---|
| `onYourBack` | two ears too many in my shadow; in water and foil a puddle that shines shows both, upside down; everybody else sees it | two sizes down at once | `Back` |
| `extraPlayer` | somebody in my clothes with a tail, a beat late, no name | three different sizes before it has done the first | `Copy` |
| `shadow` | a long shadow late in the day, and nobody there | stand at its feet as large as it is, three times | `Shadow` |
| `photo` | on the picture stands somebody who was not there | the same picture again | `Photo` |
| `extraLamp` | the ground shakes, all hop, one holds on | tap it while it does | `Lamp` |

- A way opens with so many friends, after so many hours of play, or at once when its cap hangs (`shared/Config` WAYS). The photo also comes
  with the third picture of a land.
- Who comes is the first family she lacks; when she has them all it is an egg in the weather of the moment.
- `Odd:Begin(player, way)` starts one now, for scenes and stories.

## Where it differs from the design

- **Photo.** The hour of the picture counts only until two were wrong: else a slip would cost a day of the land, not twenty seconds. The
  phone learns that the shutter was pressed from the button that vanishes; a cue of hud would be better (`client/Photo` `_pressed`).
- **Lamp.** Only the owner's phone draws it. A guest may shake the yard, but the tap is hers.
- **Copy.** Every phone draws it in the clothes of whoever looks, so nothing about a player is sent.
- **Pointing** pays once for one back and one real day, in the save of whoever pointed (`pointed`).

## Look and test

    python tools/line.py odd + test odd
    python tools/line.py odd + shot odd/back --strip 2 --size 568x320 --limit 1500      also: copy, shadow, photo, lamp
    python tools/line.py odd + shot odd/tour --strip 4 --size 568x320 --limit 2400      those four with one start of the game

`tests/World` is a server in a land of numbers, `tests/Phone` the real lands on a phone, `tests/Film` the same for pictures.
