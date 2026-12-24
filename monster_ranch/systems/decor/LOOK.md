# How good a piece of decor has to look

The owner on 23 Dec 2026: "push prop quality way further, they are not good enough yet". Toon Meadows
(`src/shared/Works/toon.luau`) is the measure: open its pictures first. A piece is done when a child would point at it.

## What made the old ones look cheap, and what to do instead

1. **Corners in the outline.** What stands against the sky or the lawn is round: 18 to 24 sides on big round bodies, 10 to 14 on
   middle ones, detail 5 or 6 for a ball that is a head, 3 for a fist, 2 for a berry. One skin (`Shape.puff`, `blend` 0.3) instead
   of balls stuck together, when it is one animal.
2. **Small flat faces.** `Bits.face` and `Bits.eye` now have a deep iris, two lights, a lid; moods smile laugh sleep wow grump
   tongue cat smirk; `iris`, `lash`, `brows`, `open = true` (laughing with open eyes), `bead`. Lay them on with `Bits.on`: they
   follow the skin. Make them big: the eyes are what is looked at. Every piece has a different expression that fits its joke.
   Not on something steeper than the eye is wide; there pass `flat = true` or make the body rounder there.
3. **Big empty surfaces.** Every body wider than 2 studs carries a second colour and something made: stripes (`Split`), a belly, a
   ribbon, rivets, stitches, a badge (`Bits.badge` heart/star), a bow (`Bits.bow`), painted signs.
4. **One shape and nothing else.** Three sizes in every piece: the big form, the middle ones (feet, handles, hats, a roof), and the
   small ones (toes, buttons, bolts, flowers). At least one small joke to find: somebody at home, a snack hidden, a plaster.
5. **It hovers on the lawn.** What stands on the ground gets a foot: grass and flowers (`Bits.tuft`, `Bits.flower`), pebbles, crumbs,
   a puddle, a rug, whatever that world would leave there.
6. **Dirt.** Dark blotches, streaks, holes, torn triangles, eyes cut by an edge, things that stick through each other: none.

## Triangles

At most 6,000 for a star (`{ landmark = true, make = ... }`), 2,500 for the rest, and **60,000 for all pieces of a world**. Spend them
on outlines and faces. `Bits.trim(shape, floor)` before the craft drops what is hidden inside other bodies or in the ground.
`Bits.open` turns a pot without floor and lid. Balls the size of a toe: detail 1 with `:Soft(180)`. No outline, stitches or craft on
small things: add them after the craft, painted with their own light (see `cel` in toon.luau).

## What must not change

Names of recipes, the origin of every part, where seats, lids, hinges, mouths and moving parts are, and the size of the whole within
half a stud: the acts (`src/shared/Acts/<world>.luau`) reach for them. New parts go into the recipe of the part they move with.
A row in `content/Decor.luau` changes only through the lane.

## Look

`bash systems/decor/look.sh <world> <id,id,id,id> [<id,...> ...]`: two pieces a picture, every group drawn at the same time. At least four rounds
for each piece: look at the picture itself, write down the worst three things, fix them, look again.
