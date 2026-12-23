# The kit: making the things of a world

A thing is a **recipe**: code that makes a shape, and a craft that dresses it. The server bakes every recipe once when it starts; everybody clones the result. Where baking fails, a plain version made of up to 12 parts appears by itself.

```sh
lune run scripts/kit -- toon/          # triangles, plain parts, compute time, mistakes (WRONG)
python tools/shot.py world_crafts      # the still life in nine crafts; copy that scene for your own world
```
Look at `core/tests/fixtures/fixture_kit/src/shared/Kit/<world>.luau` first: seven finished things in each craft.

## A recipe
`systems/<id>/src/shared/Kit.luau`, or a folder `Kit/` with several files (helpers go beside the folder), returns `{ ["world/name"] = recipe }`. The word before the slash picks the world and its colours. A recipe is `function(make) -> pieces`, or `{ landmark = true, make = function(make) ... end }` for islands and houses. `make` = `{ Shape, Craft, colours = { base, second, third, accent, ink }, world, random, name }`.

- Limits: 2,500 triangles, landmark 6,000, all things of one world 60,000. Specs check every recipe.
- The front is **+z**, y is up, sizes are studs. The origin is the pivot: put it where the thing stands, turns or hangs.
- Paint flat colours only. The craft paints the light: sun from the upper front left, undersides light, because players look up at them during a whole climb.
- Always the same result: no `math.random`. Use `make.random`, `seed`, `math.sin`, `math.noise`.
- Every method changes the shape and returns it. `:Clone()` before you use one twice.
- Beautiful means: one big clear form, two or three smaller ones, everything a little crooked, thick ends, nothing thinner than 0.2 studs. No plain cone, ball or box: `Bend`, `Taper`, `bulge`, `wave` it.

### Three complete ones
```luau
return {
	["toon/mushroom"] = function(make)
		local Shape, c = make.Shape, make.colours
		local stem = Shape.lathe({ { 0.9, 0 }, { 0.6, 1.2 }, { 0.75, 2.8 } }, { sides = 10, smooth = 2, colour = 0xFFF3DC })
		local cap = Shape.lathe({ { 0, 2.4 }, { 1.6, 1.9 }, { 2.6, 0.4 }, { 2.3, -0.3 }, { 0, 0.1 } }, { sides = 16, smooth = 2, colour = c.accent })
		cap:Scatter(Shape.ball(Vector3.new(1.2, 0.5, 1.2), 2):Paint(0xFFFFFF), 7, 4, {
			apart = 1.5,
			where = function(_, y) return y > 0.5 end, -- white dots, not on the rim
		})
		return make.Craft.toon(stem:Add(cap, 0, 2.6, 0):Bend(14, 30), { seed = 2 })
	end,
	["plush/bench"] = function(make)
		local Shape, c = make.Shape, make.colours
		local bench = Shape.box(Vector3.new(7, 1.4, 2.6), { round = 0.6, steps = 2, cells = 3, bulge = 0.25, colour = c.accent }):Move(0, 1.9, 0)
		bench:Add(Shape.box(Vector3.new(7, 2.6, 1), { round = 0.45, steps = 2, cells = 2, bulge = 0.2, colour = c.second }):Turn(-10, 0, 0), 0, 3.6, -1)
		for _, x in { -2.6, 2.6 } do
			bench:Add(Shape.ball(Vector3.new(1.5, 1.7, 1.7), 3, 3):Paint(c.third), x, 0.8, 0)
		end
		return make.Craft.plush(bench, { fine = 0.45, button = c.base, seams = { function(x) return x end } })
	end,
	["foil/arrow"] = function(make)
		local Shape = make.Shape
		local line = { { 0, 2.6 }, { -2.4, 0.2 }, { -1, 0.2 }, { -1, -2.4 }, { 1, -2.4 }, { 1, 0.2 }, { 2.4, 0.2 } }
		local arrow = Shape.slab(Shape.Outline.smooth(line, 3), 0.1, { puff = 1, rings = 4, colour = make.colours.accent })
		return make.Craft.foil(arrow, { bulbs = 0.06, wrinkles = 14 }) -- several pieces: foil, and lamps that blink
	end,
}
```

## Shapes: builders
Options for all: `colour`, `soft` (edges sharper than this many degrees stay hard, 50).
- `ball(size, detail 4, square 2)` 20·detail² triangles; square 3 to 4 = cushion, 1.4 = diamond
- `box(size, { round, steps, cells, bulge })` give a rounded box `cells = 3` before clay, plush, foil or moon
- `lathe({ { radius, height }, ... }, { sides, smooth, wave(angle, share), shift(share), open })` pots, roofs, gumdrops; a point `{ r, h, true }` stays sharp
- `tube(points, radius, { sides, smooth, closed, cap = "round" | "flat" | "point", flat, up })` trunks, rings, arms; radius may be `function(share)`
- `slab(outline, thick, { round, steps, puff, rings })` signs, stars, balloons (`puff`)
- `sheet(width, depth, { cells, height(u, v), at(u, v), thick })` flags, water, leaves
- `puff({ { x, y, z, r }, ... }, { detail, blend })` one skin over all balls; `bunch(same, colour fifth)` a crease between them: toon and film crowns
- `isle(radius, depth, { top, side, seed, teeth, lip, dome, sides })` a floating island, its ground at height 0
- `Shape.new()` an empty one to `Add` to. `Shape.Outline`: circle rect star heart leaf drop crescent gear cloud, `smooth(points, steps)` for your own (counter-clockwise)
## Shapes: methods
- Place: `Move(x, y, z)` `Turn(x, y, z)` degrees `Scale(s | x, y, z)` `Mirror("x")` `Add(other, x, y, z | CFrame)` `Clone()`
- Form: `Bend(degrees, toward)` `Twist(degrees)` `Taper(top, bottom)` `Warp(fn)` `Inflate(studs)` `Lumps(amount, size, seed)` `Dents(count, radius, depth, seed, rim)` `Flat(y)` presses the foot level
- Cut: a *field* `(x, y, z, nx, ny, nz) -> number` is above 0 inside. `Split(field, inside, outside)` crisp colours; `Raise(field, height, { colour, side })` patches, panels, grooves; `Trace(field)` the line itself, `Shape.along(line, spacing)` steps on it. `Fine(longest, where)` first on flat, big faces
- On the skin: `Front(x, y) -> z, normal` and `Top(x, z) -> y, normal` for doors, windows, flowers; `Spots(count, seed, { apart, where })`; `Scatter(other, count, seed, { where, size, up, sink, turn })`; `Strip(from, direction, length, width, { height, colour, ragged })`; `Hull(thickness, colour)` an ink line (crafts do that)
- Colour: `Paint(colour | fn, where)` `Shade(options)` `Dark()`. `Shape.Colour`: of light dark strong mix vary bright
- `Soft(degrees)` 0 = facets, 180 = all round; `Calm(0..1)` the engine's light counts less; `Minor()` not in the plain version (do this for decoration); `Plain("ball" | "box" | "rod")` this shape is one plain part; `Bounds()` `Stats()` `Problems()`
## Crafts: `Craft.<world>(shape, options) -> pieces`
All know `unit` (how big "big" is, in studs; line, print and stroke sizes follow it) and `seed`. All options are listed above each function in `packages/Craft/init.luau`. The number in brackets is what the craft adds.

| Craft | Options | Use it for | It does badly |
|---|---|---|---|
| toon (x2 + strokes) | line strokes shade level shine ink | fat simple forms, `bunch` crowns, stripes with `Split` | thin twigs: the ink eats them; soft colour changes |
| jelly (x2) | clear core gloss bubbles glow wobble | closed round forms, gumdrops, few and big | flat walls, things in things, detail inside; `core = false` when thin |
| clay | dents print lumps streaks second fine | rolls, slabs, coils pressed together | clean lettering, doors: give those `dents = 0`; big flat tops: `streaks = 0` |
| plush | seams stitch thread patch button depth fine | cushions, felt leaves; put seams where a tailor would | small parts (stitches of 20 triangles each), hard edges |
| foil | seam rim wrinkles bulbs gloss sky deep fine | `slab` with `puff`: a front and a back sheet | anything not flat front to back: set `seam` or `false` |
| painted (~18 a stroke) | strokes size flow drips accents where | big calm forms; `flow` along the form | faces, windows: keep strokes away with `where` |
| film (x2) | rim face contrast shine gold ink paper | black shapes with faces, gloves, hats; one gold thing | colour: only the exact colour `gold` stays |
| fluff (lock 5, curl 18) | locks length width puffs comb where | crowns, animals; `puffs` for clouds and grounds | writing, thin things, doors: `where` |
| moon | craters crater veins glow crystals dust facet fine | chunks, blocks, columns; veins lead to the way | smooth curves; many small stones |

Several looks in one thing: `Craft.pieces(Craft.toon(a), { Craft.piece(bulb, "Neon", { light = true }) })`. `Craft.piece(shape, material, { transparency, reflectance, light, blink = 1..3 })`. Each piece is one MeshPart: three at most. Paint a glowing thing darker than it should look.
`Craft.Details` (all `Minor`, y away from the surface): `stitches button knot bulbs drip lock puff crystal eye smile glove`.

## Putting things into the world (client)
```luau
local Kit, Life = ctx.World.Kit, ctx.World.Life
Kit:Ready({ "toon/tree" }, 5)                 -- optional: waits; false = some are still plain
local tree = Kit:Put("toon/tree", cframe, { parent = folder, scale = 1.2, colour = tint, shadow = false })
Life:Add(tree, { sway = 3 })                  -- moves around the place it has now
Kit:Drop(tree)                                -- gives it back; the next Put is free
```
`Put` gives a MeshPart or a Model: use `PivotTo`, and never hold on to its children, the plain ones are swapped for the baked ones. `Kit:Get(name)` the same without a place; `Has` `Names(world)` `Watch(thing, fn)`. `colour` multiplies: only darker or tinted. A name without a recipe is an error.
`Life:Add(thing, { bob = studs, drift = studs, sway = degrees, swing = degrees, flap = degrees, spin = turns, hop = studs, breathe = share, blink = beats, period = 4 beats, phase, poses, far }) -> handle`, `handle:Move(cframe)`, `handle:Stop()`. Everything is on the beat, clay moves in 12 poses a second, far things rest. Add it to what stands still by itself, not to what your code moves every frame.
