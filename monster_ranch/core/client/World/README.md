# The kit: making the things of a world

A thing is a **recipe**: code that makes a shape, and a craft that dresses it. The server bakes every recipe once when it starts and keeps it; a client gets the things it is about to see (below) and clones them. Where baking fails, a plain version made of up to 12 parts appears by itself.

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
| toon (x2 + strokes) | line strokes shade level shine ink fine | fat simple forms, `bunch` crowns, stripes with `Split` | thin twigs: the ink eats them; soft colour changes |
| jelly (x2) | clear core gloss bubbles glow wobble | closed round forms, gumdrops, few and big | flat walls, things in things, detail inside; `core = false` when thin |
| clay | dents print lumps streaks second fine | rolls, slabs, coils pressed together | clean lettering, doors: give those `dents = 0`; big flat tops: `streaks = 0` |
| plush | seams stitch thread patch button depth fine | cushions, felt leaves; put seams where a tailor would | small parts (stitches of 16 triangles each), hard edges |
| foil | seam rim wrinkles bulbs gloss sky deep fine | `slab` with `puff`: a front and a back sheet | anything not flat front to back: set `seam` or `false` |
| painted (~18 a stroke) | strokes size flow drips accents where | big calm forms; `flow` along the form | faces, windows: keep strokes away with `where` |
| film (x2) | rim face contrast shine gold ink paper | black shapes with faces, gloves, hats; one gold thing | colour: only the exact colour `gold` stays |
| fluff (lock 5, curl 18) | locks length width puffs comb where tufts | crowns, animals; `puffs` (short dense wool) for clouds and grounds | writing, thin things, doors: `where` |
| moon | craters crater veins glow crystals dust facet fine | chunks, blocks, columns; veins lead to the way | smooth curves; many small stones |

Several looks in one thing: `Craft.pieces(Craft.toon(a), { Craft.piece(bulb, "Neon", { light = true }) })`. `Craft.piece(shape, material, { transparency, reflectance, light, blink = 1..3 })`. Each piece is one MeshPart: three at most. Paint a glowing thing darker than it should look.
**Surfaces come by themselves.** Clay, plush, foil, painted, fluff, jelly and moon lay their picture on (`packages/Craft/Tiles`, painted in code): thumb dents, pile, creases, bristles, locks, bubbles, craters. Smooth and painted-in everywhere; with relief and shine on things near the camera, at most three crafts at a time. So do not model prints, pile or bristles any more: spend those triangles on the outline.
- `grain = 2` in the options makes the pattern twice as big, `0.5` half. The usual size follows `unit`.
- A hand-made `Craft.piece` of Plaster, Snow, Foil or Limestone gets the picture too.
- **Eyes, teeth, letters, threads, buttons:** `shape:Bare()` before you `Add` them to a finished piece. No picture lies on them, they stay smooth and in their own colour, and they cost no piece of their own. Glass wants its own piece with `tile = false`.
- A thing `Put` with `colour` goes without its far picture (the engine would ignore the tint).
- `where` (fluff, painted) keeps a door, a window or a face free: also of the tips of the locks beside it.
- `round = true` (or `{ close = studs beside the curve, most = triangles }`) makes low-sided bodies truly round, the worst corners first. For whatever is seen nearer than 40 studs. Walls bulge a little, so set doors and eyes on afterwards (`Front`, `Top`).

`Craft.Details` (all `Minor`, y away from the surface): `stitches button knot bulbs drip lock puff crystal eye smile glove`.
**A giant, and whoever is passed closely, gets a carved face:** the option `face` of every craft but film, `Craft.clay(body, { unit = 70, face = { y = 66, size = 20, mouth = "laugh", teeth = 2, nose = true } })`. Eyeballs sit in hollows, lids are folds of the same material and turn around the ball, muzzle, chin and cheeks stand out (`muzzle jaw lump ridge`), the mouth is a hole with tongue and round teeth: it holds from the side and from below. 2,200 to 3,400 triangles; give the body few (a pot of 28 sides, 10 rings) and keep prints off arms and ropes with `where`. Options: head of `packages/Craft/Carve.luau`.
**The small ones get a flat face from `Craft.Faces`,** after the craft, on the first piece: `Craft.Faces.put(pieces[1].shape, { y = 60, size = 22, mouth = "laugh", teeth = 2, brow = -6 })`. Eyes with iris, lights, lid and lash line, never skin through them; moods by `lid angle happy look brow mouth`, `one = { lid = 1 }` winks. In wool give the craft `where = Craft.Faces.free(face)`. A face takes 1000 to 1400 triangles, `sides = 12` for somebody small 600 to 900. All options: head of `packages/Craft/Faces.luau`; four moods: `python tools/shot.py world_faces`.

## Putting things into the world (client)
```luau
local Kit, Life = ctx.World.Kit, ctx.World.Life
Kit:Ready({ "toon/tree" }, 5)                 -- optional: waits; false = some are still plain
local tree = Kit:Put("toon/tree", cframe, { parent = folder, scale = 1.2, colour = tint, shadow = false })
Life:Add(tree, { sway = 3 })                  -- moves around the place it has now
Kit:Drop(tree)                                -- gives it back; the next Put is free
```
**Made of another stuff:** `Kit:Put("toon/tree@jelly", ...)`: the same recipe with every craft in it exchanged for that of the stuff (an id of `content/Stuffs`), its colours kept. No recipe has to be written for it. Nobody has it lying ready: the client makes it when it is first wanted (one after the other, plain until then), and it counts in the memory like any other thing. So for a few things that matter (a house that took a bath, a gift from the Jelly Lagoon), not for a forest.
**What is here and what is not.** All things together are more than 120 MB, a phone has 64 for them. The ranch, Toon Meadows and the flight are always here. The Stack says which worlds are next (`Kit:Soon`), and their things are loaded before they are built. Whatever you `Put` is asked for by its name and comes in about the time of one question to the server; until then it is plain. Decor is only ever asked for like that, and so is what Eggs, HeroStudio, Together, Band, Rides, Milestones and Starbirth keep at home (`MOMENTS` in `Kit.luau`): what stands there is placed anyway, the rest is only seen in a moment. What nobody has used for three minutes goes again, sooner when the room is needed (what one saw of the world just left goes last, for five seconds one still sees it below); what stands somewhere never goes. For you nothing changes: `Put`, and `Drop` when you are done. A thing that is destroyed instead of dropped, or held for no reason, keeps its room.
A moment that must not begin plain says so ahead: `Kit:Expect(names, seconds?)` asks for its things, waits for nothing and keeps them for a minute; say it as often as you like, true = all are here. Good places: somebody comes near, a button shows, the step before this one runs. It takes about a third of a second. `Kit:Ready(names, 3)` waits for them, in a `task.spawn`; without names it waits for all of home and whatever is placed. Proof of all this: `core/tests/sky/KitWorlds.spec` and `KitSoon.spec` (the old game: by name or with --all).

**What is near comes first** (24 Dec 2026: a mushroom before the lens was a pink cylinder for half a minute, for it waited behind all that somebody might see later). What stands nearest to the eye is asked, baked and shown first; the server spends 10 ms of a frame instead of 4 while somebody looks at a gap. Nothing plain is seen nearer than 40 studs: it is not there, then it is real. `Kit:Plain(60)` = how many placed things within 60 studs of the eye are still plain; a cover or a film asks it before it opens. Proof: `core/tests/KitNear.spec`.

`Put` gives a MeshPart or a Model: use `PivotTo`, and never hold on to its children, the plain ones are swapped for the baked ones. `Kit:Get(name)` the same without a place; `Has` `Names(world)` `Watch(thing, fn)`. `colour` multiplies: only darker or tinted. A name without a recipe is an error.
`Life:Add(thing, { bob = studs, drift = studs, sway = degrees, swing = degrees, flap = degrees, spin = turns, hop = studs, breathe = share, blink = beats, period = 4 beats, phase, poses, far }) -> handle`, `handle:Move(cframe)`, `handle:Stop()`. Everything is on the beat, clay moves in 12 poses a second, far things rest. Add it to what stands still by itself, not to what your code moves every frame.

## Stack: worlds that are built while one flies through them

`ctx.World.Stack` (`Stack/init.luau`, `Stack/Place.luau`, `Stack/Plain.luau`). `worlds` drives it, packs feed it.

```lua
Stack:Add(pack)                      -- a pack gives itself in, in its Init
Stack:On(way?, down?)                -- the way of this flight; nil = at home. Places and moments are planned from it
Stack:Show(z, t?)                    -- every frame: height in places, second of the course
Stack:Burst(place, cframe, up)       -- the floor of that place breaks there
Stack:Wear(day?, highest?)           -- which floors wear a dream today (`content/Dreams`); what changes is taken down and built anew
Stack:Look(place) -> row             -- what this floor looks like now: a dream or its own world
Stack:Ready(place)  Stack:Preload(place)  Stack:Items(place) -> names for Kit and .colour in the Deep Sky
Stack:Count() -> parts, places in full     Stack.Stats { slices, worst, over, built }     Stack:Clear()
```

A place has five layers, each built by its own coroutine: `floor`, `body`, `moments`, and as a silhouette `farFloor`,
`farBody`. At most two bodies stand. Order of the work: floors on the way, then what has to go, then moments, bodies,
silhouettes. One slice a frame of 1.5 ms: `place:Put` and `place:Breathe` give the frame back. One `Put` is never cut in
two, so a single heavy one can go over; the clock learns from it (`_piece`). At the speed of a dive a place that cannot
be ready 1.4 s ahead stays a silhouette.

```lua
return {
	Id = "toon",
	Floor = fn(place),                 -- what one stands on, or breaks through from below
	Ceiling = fn(place),               -- the floor of the world above, as long as that has no pack
	Build = fn(place),                 -- tower, islands, inhabitants
	Gate = fn(place, position)?,       -- the spot where the way breaks this floor: turn a tile there
	Burst = fn(place, cframe, up)?,    Step = fn(place, beat, dt)?,    FloorStep = fn(place, beat, dt)?,
	Outline = fn(place, "floor" | "body")?,    -- 12 parts at most
	Moments = { { name = "mill", at = 0.5, down = false?, build = fn(place, way, at), step = fn(place, at, since, beat, dt)? } },
	Items = { star = "toon/star", ring = ..., glow = ..., hazard = ..., nest = ..., cell = ...,
		hazards = { wall = "shrine/drum_small" }? },    -- a dream's own thing for a hazard kind of the floor it covers
}
```

`at` of a moment is `{ t, z, cframe, down, data }`: `cframe` lies on the way and looks along it; `since` is 0 when the
flyer is there. `step` is called only after `build` is done.

`place` is the hand of a pack: `At(share, turns, radius, dy)` a spot around the tower, its front towards the way;
`Put(name, cframe, { scale, colour, shadow, live })`; `Watch(thing, { near, turn, hop, tilt, seen, life })` it looks at
the flyer; `Swap(thing, name)`; `Say(at, since, when, sound, { at, pitch, volume })` once, when the moment is there; `hop = true` in `Put`: it jumps when a giant lands; `Clear(at, radius)` makes room; `Few(n)` less on weak phones; `Own(fn)`, `Drop(thing)`;
`Rng Height Floor Data Colours Stage`. All of it goes with its layer. Use nothing else to make things.

**A dream** is a pack like any other whose `Id` is a row of `content/Dreams` instead of `content/Worlds`. A floor wears it for a day: only the look changes, never stars, heights or hazards. `place.Place` says on which floor it stands today, so nothing may count on one height. In a spec: `systems/world_shrine/tests/Dressed.luau`.

A world without a pack is `Plain` in its own craft. Deep Sky zones reuse the packs, tinted by zone. A mistake in a pack
warns once (`[Stack] place 3: ...`) and ends nothing else.
