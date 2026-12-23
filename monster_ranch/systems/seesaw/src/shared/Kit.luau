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
		return Shape.slab(Shape.Outline.cloud(2.5, 1.5, 4, 1), 0.34, { puff = 0.3, colour = c.third })
	end,
	jelly = function(Shape, c)
		return Shape.slab(Shape.Outline.drop(1.15, 10), 0.4, { puff = 0.5, colour = c.second })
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
		return Shape.slab(rock, 0.4, { puff = 0.25, colour = c.third })
	end,
	plush = function(Shape, c)
		return Shape.slab(Shape.Outline.heart(1.15, 12), 0.4, { puff = 0.6, colour = c.third })
	end,
	foil = function(Shape, c)
		return Shape.slab(Shape.Outline.star(5, 1.35, 0.7, 0.35), 0.36, { puff = 0.5, colour = c.base })
	end,
	painted = function(Shape, c)
		return Shape.slab(Shape.Outline.leaf(2.6, 1.3, 8), 0.34, { puff = 0.3, colour = c.third })
			:Turn(0, 0, 32)
	end,
	film = function(Shape, c)
		local reel = Shape.slab(Shape.Outline.circle(1.25, 12), 0.3, { puff = 0.1, colour = c.third })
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
		return Shape.slab(Shape.Outline.gear(6, 1.35, 1), 0.44, { puff = 0.7, colour = c.base }):Soft(180)
	end,
	moon = function(Shape, c)
		return Shape.slab(Shape.Outline.crescent(1.25, 0.72, 10), 0.36, { puff = 0.3, colour = c.accent })
	end,
}

for index, world in Worlds.List do
	recipes["toon/ruler_" .. index] = function(make)
		local Shape, c = make.Shape, world.colours
		local face = if world.id == "foil"
				or world.id == "moon"
				or world.id == "film"
			then c.ink
			elseif world.id == "fluff" then c.second
			else c.base
		local wide = 3.5 + 0.3 * math.sin(index * 2.3)
		local pole = Shape.box(
			Vector3.new(wide, 4.94, 1.5),
			{ round = 0.28, steps = 1, cells = 1, colour = Shape.Colour.of(face) }
		):Move(0, 2.5, 0)
		-- The scale on its right edge.
		for tick = 0, 4 do
			pole:Add(
				Shape.box(
					Vector3.new(if tick == 0 then 1.3 else 0.75, if tick == 0 then 0.3 else 0.2, 0.3),
					{ colour = Shape.Colour.of(if face == c.ink then c.third else 0xFFFFFF) }
				):Minor(),
				wide / 2 - (if tick == 0 then 0.75 else 0.48),
				tick + 0.22,
				0.75
			)
		end
		pole:Add(SIGNS[world.id](Shape, c):Minor(), -0.25, 2.75, 0.85)
		return make.Craft.toon(pole, { unit = 3, strokes = 0, shine = false, seed = index })
	end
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
