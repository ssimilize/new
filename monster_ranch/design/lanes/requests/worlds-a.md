# Requests of lane worlds-a

1. **For lane flight: the jelly wall throws into a line of stars** (`systems/flight`). Today `Leg:_pass` shoves the flyer straight away from
   the middle of what was hit (`Config.HAZARDS.wall.shove = 28`), and nothing waits there. Wanted: the throw is a present.
   - `shared/Course.luau`, where a hazard of kind `wall` is placed: give the item `toss = 1 | -1` (from the course's own dice; towards the
     side with more room: `-sign(x)`, dice only for `abs(x) < 4`) and place five plain stars of a chain behind it, at
     `t = wall.t + 0.35 + 0.12 * i`, `x = clamp(wall.x + toss * (9 + 3.2 * i), -ACROSS, ACROSS)`, `y = wall.y + 1.2 * i` for `i = 0..4`. They count like
     every star, so `Tally` and the server's judge need no change; the most a course can pay rises by five stars a wall.
   - `client/Leg.luau` `_pass`, branch `what == "hit"`: `if item.toss then dx, dy, far = item.toss, 0.13, 1.01 end` before the shove is set.
   - Looks: on a hit call the item's `Swap`-free squash (scale 0.6 to 1.25 to 1 in 0.3 s) and `Stage.Sound:Play("wobble")` instead of the plain bump.
   Until then the wall shoves aside as before.
