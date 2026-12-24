# Requests of lane ranch

Done: 2 (`Ranch.FORECAST`), 8 (she lies down by now, the quilt follows the hill). 5 went to lane effects. The lead took 1, 3, 4, 6, 7.

1. **`systems/decor/src/shared/Config.luau`, blocked circles.** Players can put a toy on top of what stands there from the start. Please add (x, z, radius):
   keepsakes `(-18,-20,4) (-20,-5,4) (-30,-23,4) (-25,8,4) (-42,-25,4) (-36,12,4) (-53,-20,4) (-47,11,4) (-54.5,1,4)` (`World/Marks.luau`);
   lanterns `(28,10) (24,-21) (-9,-8) (5,27) (9,-51)`, radius 2; carrot `(11,-12,2)`, sprinkler `(14,4,2)`, sunflower `(31,-19,2)`, scarecrow `(47,-36,3)`;
   what grows: treehouse `(-3,51,5)`, monument `(-6,-17,4)`. Stand-in: none, they overlap.
2. **`content/Ranch.luau`**: the FORECAST spot eggs asks for (33, 0, 19) is free, I moved my carrot away.
3. **Signs over the ranch at 568 x 320.** The goal board of the seesaw, the feather sign of the flight seat and the height sign lie over each other and cover the middle of the first view
   (`build/shots/small_ranch_sky`). Proposal: at this size only the nearest sign is wide, the others a round picture. Belongs to seesaw, flight and UI.Bubble.
4. **`core/client/UI/Touch.luau`** costs about 0.9 ms a frame here (Lune, busy PC) with some 35 things to touch, more than the whole ranch (0.45 ms). Proposal: look at the far ones only every fourth frame.
5. **Greenish smoke** when somebody lands on the seesaw: `impact` takes the dust of the toon world; cream would look like dust.
6. **Triangles**: `lune run scripts/kit -- toon/` counts the recipes of all systems together, so the limit of a world is broken without anybody being too heavy. Count each system for itself.
7. `systems/*/preview/*` is git-ignored: every scene exists only on this PC. If that is not meant, `!systems/*/preview/*.scene.luau`.
8. **Big Mama's new body** (Staticat from the workshop) sleeps sitting up; the quilt on the hill was drawn for one that lies flat and now covers only her feet. Lane pets-in-game: does `lie` / `sleep` bring
   the belly to the ground? Otherwise I draw a quilt that hangs over her shoulders.
9. **`systems/pets/src/client/Jar.luau`, the filling.** In the first picture of a rich player the jar is a flat, burning yellow block (`build/shots/rich_1`, day and evening). Neon shines twice as
   bright as its colour (`design/engine-facts.md`): `fill.Color = GOLD:Lerp(Color3.new(), 0.45)` gives true gold without a bloom, and `SEEN = 9` stars could be 14 with scale 0.9 to 1.2, so that
   it is stars in there and not a lamp. Not mine, I touched nothing.

## Where each request stands (lane glue, 23 Dec 2026)

1 done (`decor/Config.ROUND`). 2 done. 3 done (`seesaw/Signs.luau`; from afar the goal is a round flag on the pole). 4 done: beyond 60 studs every fourth frame. 5 done (cream dust). 6 done. 7 done. 8 done. 9 done (31cf547).

## 24 Dec 2026

10. **`systems/toys/src/client/init.luau`** (lane props): a name for "put this hat on that head", because neighbours' pets wear theirs now (`Neighbours:_hat`):
    `function Toys:Hat(critter, id, parent) return if hats then Hats.put(ctx, critter, id, parent) else nil end` (returns the function that takes it off). Meanwhile `Neighbours` uses `Toys:_parts().hats.put`,
    which is meant for scenes and specs.
