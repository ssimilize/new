--[[
	Seesaw, the things: plank, block, ramp, the ruler with its nine worlds, the flag, and the empty places.
	Everything is made for the smallest plank (half = 6 studs) and is put into the world bigger, never stretched.
	Origins: toon/plank and toon/plank_end the middle of their upper side; the others where they stand.
]]

local Worlds = require(game:GetService("ReplicatedStorage").Content.Worlds)

local CREAM, WOOD, DARK, GOLD, RED = 0xFFF3DC, 0xE0A45C, 0xB5703F, 0xFFD23F, 0xFF5A5F
local BOARD = 12 / 9 -- nine boards make a plank

local recipes: { [string]: any } = {}

local function board(make: any): any
	return make.Shape
		.box(Vector3.new(BOARD * 1.02, 0.55, 3.7), { round = 0.2, steps = 2, cells = 1, colour = CREAM })
		:Move(0, -0.275, 0)
end

recipes["toon/plank"] = function(make)
	return make.Craft.toon(board(make), { unit = 2.6, strokes = 2, shine = false, seed = 3 })
end

-- Where somebody lands or stands: rounder, with a star.
recipes["toon/plank_end"] = function(make)
	local Shape = make.Shape
	local plate =
		Shape.box(Vector3.new(BOARD * 1.5, 0.8, 4.3), { round = 0.36, steps = 2, cells = 2, colour = RED })
	local star = Shape.slab(Shape.Outline.star(5, 1.05, 0.55, 0.3), 0.2, { puff = 0.25, colour = GOLD })
	plate:Add(star:Turn(-90, 0, 0):Minor(), 0, 0.42, 0)
	return make.Craft.toon(plate:Move(0, -0.4, 0), { unit = 2.8, strokes = 1, seed = 5 })
end

-- Top of the block = 1 stud under the middle of the smallest plank.
recipes["toon/block"] = function(make)
	local Shape, c = make.Shape, make.colours
	local wedge =
		Shape.box(Vector3.new(3.4, 1.5, 3), { round = 0.35, steps = 2, cells = 2, colour = c.second })
	wedge:Taper(0.42, 1.12):Move(0, 0.7, 0)
	local axle = Shape.tube(
		{ { 0, 0.72, -2 }, { 0, 0.72, 2 } },
		0.42,
		{ sides = 8, cap = "round", colour = GOLD }
	)
	wedge:Add(axle)
	local star = Shape.slab(Shape.Outline.star(5, 0.55, 0.28, 0.2), 0.2, { puff = 0.2, colour = CREAM })
	wedge:Add(star:Minor(), 0, 0.5, 1.62)
	return make.Craft.toon(wedge, { unit = 2.6, strokes = 2, seed = 2 })
end

-- Runs up along +x: from the grass at x = -9 to its lip at x = 0, 2.6 studs high.
recipes["toon/ramp"] = {
	landmark = true,
	make = function(make)
		local Shape, c = make.Shape, make.colours
		local side = {}
		for index = 0, 8 do
			local u = index / 8
			table.insert(side, { -9 + 9 * u, 0.12 + 2.48 * u * u * (1.6 - 0.6 * u) })
		end
		local ramp = Shape.new()
		-- Boards laid one behind the other, each a little crooked.
		for index = 1, 8 do
			local a, b = side[index], side[index + 1]
			local dx, dy = b[1] - a[1], b[2] - a[2]
			local plank = Shape.box(
				Vector3.new(math.sqrt(dx * dx + dy * dy) * 1.03, 0.42, 3.9 + 0.35 * math.sin(index * 2.4)),
				{ round = 0.14, steps = 1, cells = 1, colour = if index % 2 == 0 then CREAM else c.second }
			)
			ramp:Add(
				plank:Turn(0, 2.2 * math.sin(index * 3.1), math.deg(math.atan2(dy, dx))),
				(a[1] + b[1]) / 2,
				(a[2] + b[2]) / 2 - 0.16,
				0
			)
		end
		for _, z in { -1.55, 1.55 } do
			ramp:Add(
				Shape.tube(
					{ { -0.5, 2.3, z }, { -0.8, 0, z * 1.15 } },
					0.34,
					{ sides = 7, cap = "round", colour = WOOD }
				)
			)
			ramp:Add(
				Shape.tube(
					{ { -4.2, 1, z }, { -4.4, 0, z * 1.1 } },
					0.3,
					{ sides = 7, cap = "round", colour = WOOD }
				)
			)
		end
		-- A small kick at the lip, painted red: from here on it is air.
		ramp:Add(
			Shape.tube(
				{ { 0, 2.62, -2.2 }, { 0, 2.62, 2.2 } },
				0.34,
				{ sides = 9, cap = "round", colour = RED }
			)
		)
		return make.Craft.toon(ramp, { unit = 3.4, strokes = 3, seed = 4 })
	end,
}

-- ─── The ruler ───────────────────────────────────────────────────────────────────────

recipes["toon/ruler"] = function(make)
	local Shape = make.Shape
	local foot = Shape.lathe(
		{ { 3.3, 0 }, { 3.2, 0.7 }, { 2.3, 1.2 }, { 0, 1.2 } },
		{ sides = 16, smooth = 2, colour = DARK }
	)
	for index = 1, 6 do
		local a = index / 6 * 2 * math.pi + 0.3
		foot:Add(
			Shape.ball(Vector3.new(1.1, 0.8, 1.1), 2, 2):Paint(0xA9B4C8):Minor(),
			math.cos(a) * 3.2,
			0.3,
			math.sin(a) * 3.2
		)
	end
	return make.Craft.toon(foot, { unit = 4, strokes = 3, seed = 6 })
end

-- Five studs of the pole: one world, its colours and its sign. The front is +z, the origin its lower edge.
local SIGNS: { [string]: (any, any) -> any } = {
	toon = function(Shape, c)
		return Shape.slab(
			Shape.Outline.cloud(2.5, 1.5, 4, 1),
			0.34,
			{ puff = 0.3, rings = 1, colour = c.third }
		)
	end,
	jelly = function(Shape, c)
		return Shape.slab(Shape.Outline.drop(1.15, 10), 0.4, { puff = 0.5, rings = 1, colour = c.second })
	end,
	clay = function(Shape, c)
		local rock = Shape.Outline.smooth({
			{ 1.3, -0.95 },
			{ 0.95, 0.1 },
			{ 0.5, 0.2 },
			{ 0.15, 1.05 },
			{ -0.45, 0.9 },
			{ -0.7, -0.1 },
			{ -1.3, -0.95 },
		}, 2)
		return Shape.slab(rock, 0.4, { puff = 0.25, rings = 1, colour = c.third })
	end,
	plush = function(Shape, c)
		return Shape.slab(Shape.Outline.heart(1.15, 12), 0.4, { puff = 0.6, rings = 1, colour = c.third })
	end,
	foil = function(Shape, c)
		return Shape.slab(
			Shape.Outline.star(5, 1.35, 0.7, 0.35),
			0.36,
			{ puff = 0.5, rings = 1, colour = c.base }
		)
	end,
	painted = function(Shape, c)
		return Shape.slab(Shape.Outline.leaf(2.6, 1.3, 8), 0.34, { puff = 0.3, rings = 1, colour = c.third })
			:Turn(0, 0, 32)
	end,
	film = function(Shape, c)
		local reel =
			Shape.slab(Shape.Outline.circle(1.25, 12), 0.3, { puff = 0.1, rings = 1, colour = c.third })
		for index = 1, 5 do
			local a = index / 5 * 2 * math.pi
			reel:Add(
				Shape.slab(Shape.Outline.circle(0.33, 5), 0.16, { colour = c.ink }):Minor(),
				math.cos(a) * 0.72,
				math.sin(a) * 0.72,
				0.16
			)
		end
		return reel
	end,
	fluff = function(Shape, c)
		return Shape.slab(Shape.Outline.gear(6, 1.35, 1), 0.44, { puff = 0.7, rings = 1, colour = c.base })
			:Soft(180)
	end,
	moon = function(Shape, c)
		return Shape.slab(
			Shape.Outline.crescent(1.25, 0.72, 10),
			0.36,
			{ puff = 0.3, rings = 1, colour = c.accent }
		)
	end,
}

-- The picture behind the sign, flat: an inked rim, the sky of that world, a round light in it, its ground as a wavy line.
local function picture(Shape: any, world: any): any
	local Colour, c = Shape.Colour, world.colours
	local dark = world.id == "foil" or world.id == "moon" or world.id == "film"
	local back = Colour.of(if dark then c.ink elseif world.id == "fluff" then c.second else c.base)
	local out = Shape.new()
	local function flat(points: any, colour: number, z: number)
		local middle = out:Vertex(0, -1.5, z)
		for _, at in points do
			out:Vertex(at[1], at[2], z)
		end
		for i = 1, #points do
			out:Triangle(middle, middle + i, middle + i % #points + 1, colour, -1, 0)
		end
	end
	flat(Shape.Outline.rect(3.44, 4.4, 0.78, 3), 0x3A2B3F, 0)
	flat(Shape.Outline.rect(3.16, 4.12, 0.64, 3), if dark then Colour.light(back, 0.1) else back, 0.03)
	local ground = {}
	for i = 0, 10 do
		local x = 1.58 - i * 0.316
		ground[i + 1] = { x, -1.0 + 0.24 * math.sin(x * 1.7 + #world.id) + 0.1 * math.sin(x * 4) }
	end
	for _, at in
		{ { -1.58, -1.5 }, { -1.4, -1.9 }, { -1, -2.06 }, { 1, -2.06 }, { 1.4, -1.9 }, { 1.58, -1.5 } }
	do
		table.insert(ground, at)
	end
	flat(ground, Colour.mix(back, if dark then c.third else c.second, 0.6), 0.09)
	local light, count = out:Vertex(0, 0.35, 0.06), 20
	for i = 1, count do
		local a = i / count * 2 * math.pi
		out:Vertex(math.cos(a) * 1.4, 0.35 + math.sin(a) * 1.4, 0.06)
	end
	for i = 1, count do
		out:Triangle(
			light,
			light + i,
			light + i % count + 1,
			Colour.light(back, if dark then 0.24 else 0.5),
			-1,
			0
		)
	end
	return out:Calm(0.95)
end

for index, world in Worlds.List do
	recipes["toon/ruler_" .. index] = function(make)
		local Shape, c = make.Shape, world.colours
		-- One post from the ground to the ninth world; a groove tells where one ends.
		local post = Shape.box(Vector3.new(4.5, 5, 1.2), { colour = 0xF6CC8E }):Move(0, 2.5, 0)
		post:Add(Shape.box(Vector3.new(4.62, 0.14, 1.32), { colour = 0x9A5E38 }):Minor(), 0, 0.02, 0)
		local marks = Shape.new()
		for _, side in { 0, 180 } do
			local sign = SIGNS[world.id](Shape, c):Scale(1.08)
			post:Add(sign:Move(-0.4, 2.9, 0.86):Turn(0, side, 0):Minor())
			marks:Add(picture(Shape, world):Move(-0.4, 2.55, 0.64):Turn(0, side, 0))
		end
		local pieces = make.Craft.toon(
			post,
			{ unit = 3, line = 0.1, strokes = 0, shine = false, shade = 0.2, seed = index }
		)
		-- The marks, burnt into the wood: a long one at every world, a middle one half way, short ones between.
		for tick = 0, 9 do
			local long = if tick == 0 then 0.95 elseif tick == 5 then 0.7 else 0.42
			for _, z in { 1, -1 } do
				local mark = Shape.new()
				local y, half = tick * 0.5 + 0.16, if tick == 0 then 0.09 else 0.055
				mark:Vertex(2.2 - long, y - half * 0.6, 0)
				mark:Vertex(2.2, y - half, 0)
				mark:Vertex(2.2, y + half, 0)
				mark:Vertex(2.2 - long, y + half * 0.6, 0)
				mark:Quad(1, 2, 3, 4, 0x5B3A26, -1, 0)
				marks:Add(mark:Move(0, 0, 0.63):Turn(0, if z == 1 then 0 else 180, 0))
			end
		end
		pieces[1].shape:Add(marks:Calm(0.8))
		return pieces
	end
end

-- The end of the post, on top of the ninth world: a round head with a golden star that looks both ways.
recipes["toon/ruler_top"] = function(make)
	local Shape = make.Shape
	local top = Shape.slab(
		Shape.Outline.smooth(
			{ { -2.25, 0 }, { 2.25, 0 }, { 2.1, 1.1 }, { 0.9, 2 }, { -0.9, 2 }, { -2.1, 1.1 } },
			3
		),
		1.2,
		{ colour = 0xF6CC8E }
	)
	top:Add(Shape.box(Vector3.new(5.2, 0.5, 1.8), { round = 0.2, steps = 2, colour = RED }), 0, 0.1, 0)
	local star =
		Shape.slab(Shape.Outline.star(5, 1.9, 1, 0.5), 0.8, { puff = 0.35, colour = GOLD, soft = 180 })
	top:Add(star:Turn(0, 0, 8), 0, 3.4, 0)
	return make.Craft.toon(top, { unit = 3, line = 0.12, strokes = 0, shine = true, shade = 0.2, seed = 2 })
end

-- Whoever flew best, as somebody carved it: stands with both arms up on a peg that sticks out of the post to -x.
-- The origin is the edge of the post at the height of that flight.
recipes["toon/best"] = function(make)
	local Shape = make.Shape
	local all = Shape.tube(
		{ { 0.5, -0.25, 0 }, { -3, -0.2, 0 } },
		0.24,
		{ sides = 7, cap = "round", colour = DARK }
	)
	local me = Shape.new()
	me:Add(Shape.lathe({ { 0, 1.5 }, { 0.42, 1.4 }, { 0.62, 0.6 }, { 0.5, 0.15 }, { 0, 0.1 } }, {
		sides = 9,
		smooth = 1,
		colour = 0x4DA3FF,
	}))
	for _, side in { -1, 1 } do
		me:Add(
			Shape.tube({ { side * 0.35, 1.15, 0 }, { side * 0.85, 1.5, 0 }, { side * 1.05, 2.2, 0 } }, 0.2, {
				sides = 6,
				cap = "round",
				smooth = 1,
				colour = 0x4DA3FF,
			})
		)
		me:Add(Shape.ball(0.52, 2):Paint(0xFFE0BD), side * 1.08, 2.35, 0)
		me:Add(Shape.ball(Vector3.new(0.5, 0.36, 0.7), 2):Paint(0x2F3E73), side * 0.3, 0.16, 0.08)
	end
	-- A cape that blows to one side, a helmet with goggles pushed up.
	me:Add(
		Shape.slab(
			{ { -0.4, 1.4 }, { 0.4, 1.4 }, { 0.95, 0.1 }, { 0.3, 0.3 }, { -0.3, -0.05 }, { -0.9, 0.25 } },
			0.14,
			{ colour = RED }
		):Turn(16, 0, 0),
		0,
		0,
		-0.42
	)
	me:Add(Shape.ball(Vector3.new(1.5, 1.4, 1.4), 2):Paint(0xFFE0BD), 0, 2.1, 0)
	local cap = Shape.ball(Vector3.new(1.66, 1.5, 1.56), 2):Paint(GOLD)
	cap:Flat(0.12)
	me:Add(cap, 0, 2.18, -0.06)
	all:Add(me, -1.9, 0, 0)
	local pieces =
		make.Craft.toon(all, { unit = 1.8, line = 0.07, strokes = 0, shine = false, shade = 0.2, seed = 3 })
	do
		local face = Shape.new()
		for _, side in { -1, 1 } do
			local eye = Shape.slab(Shape.Outline.circle(0.13, 8), 0.05, { colour = 0x1B1B2F })
				:Scale(1, 1.35, 1)
			face:Add(eye:Minor(), side * 0.28, 2.02, 0.68)
		end
		pieces[1].shape:Add(face:Move(-1.9, 0, 0))
	end
	return pieces
end

-- Hangs on the pole with its tip at the height; points to -x.
recipes["toon/flag"] = function(make)
	local Shape = make.Shape
	local arrow = Shape.slab(
		Shape.Outline.smooth(
			{ { 0, 0 }, { 1.5, -1.15 }, { 5.2, -1.2 }, { 4.6, 0 }, { 5.2, 1.2 }, { 1.5, 1.15 } },
			1
		),
		0.55,
		{ puff = 0.25, rings = 2, colour = GOLD }
	)
	return make.Craft.toon(arrow, { unit = 2.4, strokes = 0, seed = 1 })
end

-- ─── Empty places ────────────────────────────────────────────────────────────────────

-- A nest of light: a stone ring with a glowing paw in it.
recipes["toon/spot"] = function(make)
	local Shape = make.Shape
	local rim = Shape.lathe(
		{ { 1.6, 0.12 }, { 1.66, 0.4 }, { 2, 0.58 }, { 2.36, 0.4 }, { 2.4, 0 } },
		{ sides = 18, smooth = 2, colour = CREAM, open = true }
	)
	local paw =
		Shape.slab(Shape.Outline.circle(0.72, 12), 0.2, { puff = 0.2 }):Scale(1.15, 0.92, 1):Move(0, -0.35, 0)
	for _, toe in { { -0.92, 0.35, 0.3 }, { -0.35, 0.86, 0.34 }, { 0.35, 0.86, 0.34 }, { 0.92, 0.35, 0.3 } } do
		paw:Add(Shape.slab(Shape.Outline.circle(toe[3], 9), 0.2, { puff = 0.2 }), toe[1], toe[2], 0)
	end
	paw:Paint(0xFFC42E):Turn(-90, 0, 0):Move(0, 0.26, 0)
	return make.Craft.pieces(
		make.Craft.toon(rim, { unit = 2.6, strokes = 0, seed = 1 }),
		{ make.Craft.piece(paw, "Neon", { light = true }) }
	)
end

return recipes
