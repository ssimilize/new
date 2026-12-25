# walk: the one underneath

He sleeps under every ranch. With eight lights of the home he gets up and carries it to another land. Page: `design/wild/home/TOGETHER.md` 2 to 4.

| Written | Not yet |
|---|---|
| `shared/Line`: the way along the seams, from 24 ranches to every bed | the measurement of day 1: 300 pieces on one frame, a player on it, under 4 ms on a weak phone |
| `shared/Walk`: deck and feet from his row and the time | the plank from gate to gate, when two meet |
| server: who is on the way, to which bed, saves; `Contract` | |
| client: `Giant` (on his feet, asleep, his faces), `Pads` (cushions beside the gate: stand on one and he goes there), humming | home does not draw him asleep yet: `Giant:Rest` |

## Decided here
- **Up to one who walks:** the end of his tail drags over the ground. Touch it (no button) and it throws whoever it was, a guest too, onto his back,
  up to the size of a house. `Walk.toss` does the sums of Mount's `Motion`; her client flies, the server lets her be so fast for three seconds.
- He costs no lights. Whoever has eight has woken him (home), more is not asked, so nothing has to be lent and given back.
- The first walk begins by itself twenty seconds after he got up (`Home.Rises`), to the nearest open land, if she has not chosen another on the cushions.
- A full land: whoever has slept there longest, ten minutes at least and with nobody at home, goes back to Toon.
- Two never meet: the second one yawns and waits until his way is free, 90 seconds at most. Four are on their feet at once at most.
- He stops for a Hill that is awake within 700 studs. Half of those on deck humming makes him faster.
- While the ranch is away from its hill it is ground of its own, `h_<user>_0` (`Mount:Frames`), walking or lying in a bed.
- A row says `set = { { t, pace } }`, t = seconds since he set off, not `{ s, pace }`: from s alone nobody knows how long he stood.
- He turns round **once** before he lies down, not three times: 50 studs from the middle that would be about 100 studs a second.
- He lies looking the way he will leave (`Line.out`), so he never has to turn when he gets up. `home` has to draw the ranch that way round.
- Round Toon he goes 6 studs outside the seam, not 30: at 30 he would walk through whoever lies in seven of the beds (80 to 100 studs away).
- The longest walk of all takes 5:58 (s1 to b_painted_3), not 5:30: `lune run systems/walk/preview/times`.

## What he is made of
- `shared/Umble`: where eyes, lids, brows, jaw, nose and ears sit, and the nine faces as numbers: asleep, peek, doze, awake, happy, glad, wow, hum, yawn.
  `shared/Pose`: legs with elbow and knee, and how he lies round a ranch. `shared/Head` and `shared/Beast`: the recipes; `shared/Flesh`: the soft
  skin over many lumps they are made of.
- Upper and lower half of his head are one skin cut where the lips meet: change `lips` in `Head` and both still fit. The jaw ends at the corner of his mouth: it is cut round its
  hinge (`under`) and slides behind the cheeks (`tuck`), so nothing gapes there. `peek.py cheeks` shows both cheeks in every face.
- `Giant:Face("peek", 3)` gives him a face for so long; otherwise he makes his own (`_mood`). He blinks, twitches and lets his ears swing in all.
  Whose camera is in front of him within 130 studs is looked at, and greeted with `glad` and lifted ears when it comes (`_her`). `happy` is for a stroked nose:
  whoever finds out about the stroke (home) calls `giant:Face("happy", 3)`.
- Nearer than 260 studs 32 pieces and a patch a land (35,800 triangles), beyond that six plain ones (5,300, `umble_far_*`). Asleep: 23 within 170 studs, two beyond.
- To look at him without the queue: `python systems/walk/tools/peek.py look` (`body`, `rest`, `far`, `near`, `three`, `small`), half a minute, `build/labs/umble_*.png`.
- Walking through the real meadows with a home on his back, in a minute: `tools/stroll.luau`, the four lines are at its top.
- `tests/face.spec`: no skin on his eyes in any face, at any lid; asleep he keeps out of the gate.
