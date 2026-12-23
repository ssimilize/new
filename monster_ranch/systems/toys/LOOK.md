# Food, toys and hats: how they have to look

First read `systems/decor/LOOK.md` (the owner: "push prop quality way further") and look at `build/shots/few_plush_1/*.png`,
`few_jelly_2/*.png`, `few_clay_1/*.png`: that is the bar. These things are small in the world and **big in the picture**: a hat sits on a
giant of forty studs, a food is held before the lens. So: round outlines, a face with a feeling wherever one fits, one joke.

Recipes live in `src/shared/Works/<world>.luau` (returns `{ ["<world>/food_apple"] = function(make) ... }`), in the craft of their world, with
the helpers of `require(script.Parent.Parent.Parent.Decor.Bits)`; look at the head of `systems/decor/src/shared/Works/<world>.luau` for
how that world makes its bodies and copy the few lines you need. Front is +z, up is +y.

| What | Origin | Size | Triangles |
|---|---|---|---|
| `food_<id>` (rows in `content/Foods.luau`) | middle of the underside | about 2 studs across, 1.4 to 2.4 high | 600 to 1,600 |
| `toy_<name>`, kind ball | the middle of the ball | radius 1 exactly, faces and all | 700 to 1,600 |
| `toy_<name>`, kind disc | the middle | radius 1.2, 0.4 high | 900 |
| `toy_feather` | where the string is tied, the feather hangs down | 2.4 long | 700 |
| `toy_spot` | the middle of the lamp, light comes out at -y | 1.6 | 1,200 |
| `hat_<name>` | where it sits, on top of a head of diameter 1 | about 0.8 to 1.3 wide, up to 1.4 high; it reaches 0.1 to 0.25 down over the head | 900 to 2,400 |

Hats fit a cat and a golem: nothing may hang lower than y = -0.3 before the face (z > 0.2), ears stand at x = +-0.35, so leave them
room or be a hat that simply stands on top. Details no thinner than 0.03. Food has no plate unless the dish needs one.
All recipes of a world together stay under 24,000 triangles; a recipe over 2,500 needs `{ landmark = true, make = fn }`.
**Code is a budget too:** at most 14 KB for the file of a world. Share helpers, write tables, no long comments.

Neon burns out in the engine: things that shine take `Craft.Glow.colour`, faces and signs are solid with a rim of light at most.

Look: `bash systems/toys/look.sh toon food_apple,food_carrot,food_honey toy_ball,toy_disc` and `bash systems/toys/look.sh toon -h
hat_party,hat_chef,hat_crown`. At least four rounds each: open the picture, write down the worst three things, mend them, look again.
