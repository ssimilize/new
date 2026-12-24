-- The wooden train that loops the loop, and its rails. The rails lie on y = 0; what drives on them stands on 0 and goes to +z.
local Wood = require(script.Parent.Parent.Wood)

local function wheel(Shape: any, size: number, colour: any): any
	local out = Shape.lathe(
		{
			{ 0, 0.5 },
			{ size * 0.4, 0.5, true },
			{ size * 0.72, 0.28 },
			{ size * 0.92, 0.7, true },
			{ size, 0.5, true },
			{ size, -0.5, true },
			{ 0, -0.5 },
		},
		{ sides = 18, colour = colour }
	)
	out:Split(function(x, y, z)
		return math.min(y - 0.2, size * 0.36 - math.sqrt(x * x + z * z))
	end, function()
		return Wood.YELLOW
	end)
	return out
end

local function wheels(Shape: any, out: any, list: { any })
	for _, w in list do
		for side = -1, 1, 2 do
			out:Add(wheel(Shape, w[2], w[3] or Wood.WOOD):Turn(0, 0, -side * 90), side * 4.4, w[2], w[1])
		end
	end
end

-- 26 long, 19 high. The whole front of the boiler is his face.
local function engine(make)
	local Shape = make.Shape
	local out = Shape.box(Vector3.new(7.4, 2, 24), { round = 0.5, colour = Wood.DARK }):Move(0, 3.4, 0)
	wheels(Shape, out, { { -8, 3.2, Wood.YELLOW }, { -1, 2.4 }, { 6.4, 2.4 } })
	local boiler = Shape.lathe(
		{
			{ 0, -8 },
			{ 4.6, -8, true },
			{ 4.6, 10.4 },
			{ 4.9, 10.8, true },
			{ 4.9, 12, true },
			{ 4.4, 12.6 },
			{ 0, 12.8 },
		},
		{
			sides = 26,
			colour = Wood.RED,
		}
	)
		:Turn(90, 0, 0)
		:Move(0, 8.8, 0)
	boiler:Split(function(_, _, z)
		return z - 10.6
	end, function(_, _, z)
		return if z > 12.2 then Wood.CREAM else Wood.YELLOW
	end)
	for _, band in { 0, 5 } do
		boiler:Split(function(_, _, z)
			return 0.5 - math.abs(z - band)
		end, function()
			return Wood.YELLOW
		end)
	end
	-- The cab, with a roof like a hat that is too large.
	out:Add(Shape.box(Vector3.new(8.4, 10, 7), { round = 0.7, colour = Wood.TEAL }), 0, 9.2, -8)
	out:Add(Shape.box(Vector3.new(10.4, 1.5, 9.6), { round = 0.7, colour = Wood.YELLOW }), 0, 14.8, -8)
	-- Chimney and bell.
	out:Add(
		Shape.lathe(
			{
				{ 0, 12.6 },
				{ 1.4, 12.6 },
				{ 1.3, 15.4 },
				{ 2.5, 17.6 },
				{ 2.6, 18.6, true },
				{ 1.9, 18.6, true },
				{ 1.5, 17.4 },
				{ 0, 17.2 },
			},
			{
				sides = 14,
				colour = Wood.BLUE,
			}
		),
		0,
		0,
		7.4
	)
	out:Add(
		Shape.lathe(
			{ { 0, 13 }, { 1.7, 13, true }, { 1.5, 13.6 }, { 1.1, 15 }, { 0, 15.5 } },
			{ sides = 12, colour = Wood.YELLOW }
		),
		0,
		0,
		1.6
	)
	-- What pushes ducks off the rails.
	out:Add(
		Shape.slab({ { -4.2, 0 }, { 4.2, 0 }, { 3, 2.8 }, { -3, 2.8 } }, 1.4, { colour = Wood.YELLOW })
			:Turn(-24, 0, 0),
		0,
		1,
		13
	)
	Wood.lit(out, { deep = 0.55 })
	Wood.lit(boiler, { deep = 0.5 })
	local more = Shape.new()
	Wood.face(
		Shape,
		boiler,
		more,
		{
			size = 2.6,
			apart = 1.85,
			y = 9.8,
			iris = 0x3A7AE0,
			mouth = "sing",
			wide = 2.6,
			low = 1.9,
			points = 18,
			lift = 0.1,
		}
	)
	for side = -1, 1, 2 do
		more:Add(
			Wood.flat(Shape, Shape.Outline.rect(4, 4, 1, 2), 0xFFE9A8):Turn(0, side * 90, 0),
			side * 4.26,
			10.8,
			-8
		)
	end
	return Wood.with(make, out:Add(boiler), more)
end

-- 16 long, open at the top: its floor lies at 5.
local function wagon(make)
	local Shape = make.Shape
	local out = Shape.box(Vector3.new(7.4, 1.6, 15), { round = 0.4, colour = Wood.DARK }):Move(0, 3.6, 0)
	wheels(Shape, out, { { -4.6, 2.3, Wood.RED }, { 4.6, 2.3, Wood.RED } })
	for _, p in { { 0, 7, 7.2, 1 }, { 0, -7, 7.2, 1 }, { 3.6, 0, 1, 15 }, { -3.6, 0, 1, 15 } } do
		out:Add(
			Shape.box(Vector3.new(p[3], 4.6, p[4]), { round = 0.35, colour = Wood.YELLOW }),
			p[1],
			6.4,
			p[2]
		)
	end
	out:Add(Shape.tube({ { 0, 3.4, 7.4 }, { 0, 3.4, 10.4 } }, 0.4, { sides = 6, colour = Wood.INK }))
	Wood.lit(out, { deep = 0.55 })
	for side = -1, 1, 2 do
		out:Add(
			Wood.flat(Shape, Shape.Outline.star(5, 1.7, 0.8, 0.2), Wood.RED):Turn(0, side * 90, 0),
			side * 4.16,
			6.5,
			0
		)
	end
	return Wood.with(make, out)
end

-- A piece of track, 20 long, with a knob at one end and a bay at the other, as every child knows it.
local function rail(make)
	local Shape = make.Shape
	local out = Shape.slab(
		Shape.Outline.smooth(
			{
				{ -5.6, -10 },
				{ 5.6, -10 },
				{ 5.6, 10 },
				{ 1, 10 },
				{ 1, 10.8 },
				{ 1.8, 12 },
				{ 0, 13 },
				{ -1.8, 12 },
				{ -1, 10.8 },
				{ -1, 10 },
				{ -5.6, 10 },
			},
			1
		),
		1.6,
		{ colour = Wood.WOOD }
	)
		:Turn(90, 0, 0)
		:Move(0, -0.8, 0)
	for side = -1, 1, 2 do
		out:Split(function(x, y)
			return math.min(0.65 - math.abs(x - side * 4.2), math.abs(y + 0.8) - 0.7)
		end, function()
			return Wood.DARK
		end)
	end
	return Wood.with(make, Wood.lit(out, { deep = 0.5 }))
end

-- Its smoke is cotton wool.
local function puff(make)
	local Shape = make.Shape
	local out = Shape.puff(
		{ { 0, 0, 0, 3 }, { -2.8, -0.6, 0.4, 2.1 }, { 2.8, -0.4, 0, 2.3 }, { 0.8, 2, 0.2, 2 } },
		{ detail = 4, blend = 0.12, colour = 0xFFFAF0 }
	)
	return Wood.with(make, Wood.lit(out, { deep = 0.5, calm = 0.75 }))
end

return {
	["toys/engine"] = { landmark = true, make = engine },
	["toys/wagon"] = wagon,
	["toys/rail"] = rail,
	["toys/puff"] = puff,
}
