--[[
	The engine, as vain as he is: it wears his moustache. Front +z, origin = the rails under its middle, 30 long.

	  train/engine     boiler with a face, chassis, cab, his armchair on the roof, a thin black chimney (its mouth: 0, 25.5, -1)
	  train/funnel     what swallows houses; origin = its foot (0, 16.4, 6.5 of the engine), opens upwards and a little to the front
	  train/axle       two wheels with a star; origin = the axle, 3.1 above the rails
	  train/rod        the rod between them, seen from the side; origin = its middle
	  train/patch      the plaster over the funnel after the pop
]]
local Hand = require(script.Parent.Parent.Hand)
local PLUM, MUSTARD, CREAM, BRASS, RED, NIGHT =
	Hand.PLUM, Hand.MUSTARD, Hand.CREAM, Hand.BRASS, Hand.RED, Hand.NIGHT

local kit = {}

kit["train/engine"] = {
	landmark = true,
	most = 9200, -- the face everybody looks at; there is one of it in the world
	make = function(make)
		local Shape = make.Shape
		local box = function(...)
			return Hand.box(Shape, ...)
		end
		-- A barrel that has eaten too much, with a flat face.
		local body = Shape.lathe({
			{ 0, 13.6 },
			{ 3.4, 13.5 },
			{ 5.4, 12.6 },
			{ 6.7, 9.4 },
			{ 7.1, 3.5 },
			{ 6.8, -3 },
			{ 6.2, -7 },
			{ 0, -7.4 },
		}, { sides = 20, smooth = 1, colour = PLUM }):Turn(90, 0, 0)
		for _, band in { { 8.2, 0.7 }, { -3.2, 0.7 } } do
			body:Split(function(_, _, z)
				return band[2] - math.abs(z - band[1])
			end, MUSTARD)
		end
		body:Split(function(x, y, z)
			return if z > 9.6 then 5.3 - math.sqrt(x * x + y * y) else -1
		end, CREAM)
		body:Split(function(_, y, z)
			return if z < 9.6 then -4 - y else -1
		end, Hand.DEEP)
		body:Move(0, 11, 0)

		local more = Shape.new()
		-- What it stands on; in front the bumper on which two of his people stand.
		more:Add(box(9.6, 2.2, 25, NIGHT, 0.6), 0, 4.2, -1.5)
		more:Add(box(13.4, 1.2, 5, MUSTARD, 0.5), 0, 3.4, 13.4)
		more:Add(box(13.8, 1, 1.4, RED, 0.4), 0, 2.2, 15.4)
		for side = -1, 1, 2 do
			more:Add(Shape.ball(Vector3.new(2, 2, 1.2), 2):Paint(CREAM), side * 4.4, 2.4, 16)
			-- The moustache, wider than the train.
			more:Add(Shape.tube({
				{ side * 0.2, 9.1, 13.9 },
				{ side * 3, 7.7, 14.6 },
				{ side * 6.4, 8, 13.8 },
				{ side * 9.2, 10.2, 12.8 },
				{ side * 9.3, 12.8, 12.6 },
				{ side * 7.7, 12.9, 12.9 },
			}, function(share)
				return 0.3
					+ 1.5
						* math.sin(math.min(1, share * 1.5 + 0.12) * math.pi * 0.62)
						* (1 - share * 0.75)
			end, { sides = 8, smooth = 2, cap = "round", colour = NIGHT }))
			-- Pipes that nobody needs.
			more:Add(Shape.tube({
				{ side * 3, 17, 5 },
				{ side * 7.4, 14, 5.6 },
				{ side * 7.6, 8, 5 },
				{ side * 6.4, 5, 2 },
			}, 0.62, { sides = 7, smooth = 2, colour = BRASS }))
			more:Add(
				Shape.lathe(
					{ { 0, 0.5 }, { 1.1, 0.4 }, { 1.1, -0.4 }, { 0, -0.5 } },
					{ sides = 10, colour = RED }
				)
					:Turn(0, 0, 90),
				side * 8.2,
				11,
				5.4
			)
		end
		-- A nose that is a lamp.
		more:Add(Shape.ball(Vector3.new(3.3, 3, 3), 3):Paint(RED), 0, 10.6, 14.5)
		-- The cab, crooked like everything he has built himself.
		local cab = Shape.box(
			Vector3.new(12.6, 12.6, 8),
			{ round = 1, steps = 1, cells = 3, bulge = 0.35, colour = RED }
		)
		cab:Split(function(_, y)
			return -3.4 - y
		end, Hand.WINE)
		cab:Taper(1.12, 0.94)
		for side = -1, 1, 2 do
			cab:Add(
				Shape.slab(Shape.Outline.rect(4.4, 5, 1.3, 2), 0.5, { colour = Hand.LIGHT }):Turn(0, 90, 0),
				side * 7,
				1.4,
				0
			)
		end
		more:Add(cab, 0, 11.5, -10.4)
		local roof = Shape.box(
			Vector3.new(16.4, 2.2, 10.6),
			{ round = 1, steps = 1, cells = 3, bulge = 0.5, colour = MUSTARD }
		)
		more:Add(roof, 0, 18.7, -10.2)
		-- The armchair on it, for somebody four times as large as he is.
		more:Add(box(6.6, 1.8, 5, RED, 0.8), 0, 20.6, -10)
		more:Add(box(6.8, 7.4, 1.8, RED, 0.8):Turn(-8, 0, 0), 0, 23.6, -12.9)
		for side = -1, 1, 2 do
			more:Add(box(1.5, 2.6, 5, RED, 0.7), side * 3.6, 21.4, -10)
			more:Add(Shape.ball(1.5, 2):Paint(BRASS), side * 3.2, 27.6, -13.4)
		end
		more:Add(Shape.slab(Shape.Outline.star(5, 1.5, 0.75, 0.3), 0.7, { colour = BRASS }), 0, 24.8, -11.9)
		-- The thin black chimney: it coughs.
		more:Add(
			Shape.lathe({
				{ 0, 8 },
				{ 1.5, 8.2 },
				{ 2.3, 8.6 },
				{ 2.2, 7.2 },
				{ 1.05, 6 },
				{ 1.2, 1 },
				{ 1.8, 0 },
				{ 0, -0.2 },
			}, { sides = 10, smooth = 1, colour = NIGHT }):Turn(-5, 0, 6),
			0,
			17.2,
			-1
		)
		-- A bell with a bow.
		more:Add(
			Shape.lathe(
				{ { 0, 1.8 }, { 0.9, 1.5 }, { 1.2, 0.4 }, { 1.7, 0 }, { 0, 0.1 } },
				{ sides = 10, smooth = 1, colour = BRASS }
			),
			0,
			18,
			-4
		)
		return Hand.face(make, body, 26, 0.34, {
			y = 13.6,
			size = 3.9,
			apart = 0.6,
			sides = 14,
			iris = 0x3BC27A,
			angle = 0.55,
			lid = 0.16,
			brow = 16,
			hair = NIGHT,
			thick = 0.24,
			mouth = false,
			cheeks = false,
			skin = MUSTARD,
		}, more)
	end,
}

kit["train/funnel"] = function(make)
	local Shape = make.Shape
	local horn = Shape.lathe({
		{ 0, 3.6 },
		{ 1.6, 4 },
		{ 3.4, 7 },
		{ 6.4, 10.2 },
		{ 9.4, 11.9 },
		{ 9.8, 12.6 },
		{ 9, 12.8 },
		{ 6, 11.6 },
		{ 3, 8 },
		{ 2.1, 3.6 },
		{ 2.6, 0.9 },
		{ 3.4, 0 },
		{ 0, -0.4 },
	}, {
		sides = 24,
		smooth = 1,
		colour = BRASS,
		wave = function(a, share)
			return 1 + 0.05 * math.sin(a * 8) * (if share < 0.62 then 1 else 0.4)
		end,
	})
	-- Red rays outside, night inside.
	horn:Split(function(x, y, z, _, ny)
		local r = math.sqrt(x * x + z * z)
		return if ny > 0.1 or y < 3 then -1 else math.sin(math.atan2(z, x) * 8 + 0.4) * math.min(1, r / 5)
	end, RED)
	horn:Paint(NIGHT, function(x, y, z, _, ny)
		return ny > 0.1 and y < 10.6 and y > 3 and x * x + z * z < 49
	end)
	horn:Add(
		Shape.lathe(
			{ { 2.9, 0.5 }, { 3.3, 0.9 }, { 2.9, 1.6 }, { 2.3, 1.7 } },
			{ sides = 16, smooth = 1, colour = NIGHT }
		),
		0,
		1.6,
		0
	)
	return Hand.dress(make, horn:Turn(9, 0, 0), 18, 0.3)
end

kit["train/axle"] = function(make)
	local Shape = make.Shape
	local both = Shape.tube({ { -5, 0, 0 }, { 5, 0, 0 } }, 0.5, { sides = 6, colour = NIGHT })
	for side = -1, 1, 2 do
		local wheel = Shape.lathe({
			{ 0, 0.8 },
			{ 2.4, 0.9 },
			{ 3.1, 0.9 },
			{ 3.1, -0.4 },
			{ 3.5, -0.5 },
			{ 3.5, -0.9 },
			{ 0, -0.9 },
		}, { sides = 11, colour = NIGHT })
		wheel:Split(function(x, _, z)
			return 2.35 - math.sqrt(x * x + z * z)
		end, RED)
		wheel:Add(
			Shape.slab(Shape.Outline.star(5, 2.1, 0.95), 0.6, { colour = MUSTARD }):Turn(-90, 0, 0),
			0,
			0.9,
			0
		)
		both:Add(wheel:Turn(0, 0, -90 * side), side * 4.6, 0, 0)
	end
	return Hand.dress(make, both, 7, 0) -- eleven of them: dark wheels need no ink
end

kit["train/rod"] = function(make)
	local Shape = make.Shape
	local rod = Shape.new()
	for side = -1, 1, 2 do
		rod:Add(Hand.box(Shape, 0.6, 0.9, 16.4, BRASS, 0.2), side * 6.2, 0, 0)
		for n = -1, 1 do
			rod:Add(
				Shape.lathe(
					{ { 0, 0.6 }, { 0.9, 0.5 }, { 0.9, -0.5 }, { 0, -0.6 } },
					{ sides = 8, colour = CREAM }
				)
					:Turn(0, 0, 90),
				side * 6.3,
				0,
				n * 7.6
			)
		end
	end
	return Hand.dress(make, rod, 8, 0)
end

kit["train/patch"] = function(make)
	local Shape = make.Shape
	local cross = Shape.new()
	for _, turn in { 45, -45 } do
		cross:Add(
			Shape.slab(Shape.Outline.rect(9, 2.6, 1.2, 3), 0.5, { colour = 0xFFB98C }):Turn(0, 0, turn),
			0,
			0,
			if turn > 0 then 0 else 0.4
		)
	end
	return Hand.dress(make, cross, 6, 0.14)
end

return kit
