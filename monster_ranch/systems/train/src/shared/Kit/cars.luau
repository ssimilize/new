--[[
	His three wagons, 26 long, and what runs under and before the train. Front +z, origin = the rails under the middle.

	  train/car_1     patched sacks on the roof, one of them shines      train/car_2   a glass bowl full of Big
	  train/car_3     stolen furniture under a rope; in its sides the air hole (kitten), behind it the platform (horse), 38 long with it
	  train/rail      8 studs of rail with two sleepers; origin = the top of the rails, runs along z
	  train/leg       a trestle, 10 high, for where the ground falls away; origin = the top
	  train/tunnel    a tunnel, painted on boards; origin = the ground in the middle, painted side +z
	  train/handcar   as large as a shoe, for it is one; origin = the rails, 4 long
]]
local Hand = require(script.Parent.Parent.Hand)
local PLUM, MUSTARD, CREAM, BRASS, RED, NIGHT =
	Hand.PLUM, Hand.MUSTARD, Hand.CREAM, Hand.BRASS, Hand.RED, Hand.NIGHT

local kit = {}

local function car(
	Shape: any,
	wall: number,
	dark: number,
	trim: number,
	holes: { number },
	vent: boolean?
): any
	local body = Shape.box(
		Vector3.new(12.2, 11, 25),
		{ round = 1.8, steps = 1, cells = 2, bulge = 0.5, colour = wall }
	)
	body:Split(function(_, y)
		return -2.9 - y
	end, dark)
	body:Split(function(_, y)
		return 0.45 - math.abs(y + 2.9)
	end, trim)
	body:Move(0, 10.6, 0)
	local roof =
		Shape.box(Vector3.new(14, 3, 26.6), { round = 1.3, steps = 1, cells = 2, bulge = 0.8, colour = trim })
	body:Add(roof, 0, 16.6, 0)
	body:Add(Hand.box(Shape, 9, 1.8, 26.4, NIGHT, 0.5), 0, 4.1, 0)
	-- Bellows to whatever goes before it.
	for n = 0, 2 do
		body:Add(
			Hand.box(Shape, 7.4 - n % 2, 8.4 - n % 2, 1.5, if n % 2 == 0 then NIGHT else Hand.DEEP),
			0,
			9.6,
			13 + n * 1.2
		)
	end
	for side = -1, 1, 2 do
		for _, z in holes do
			local pane = Shape.lathe(
				{ { 0, 0.3 }, { 2, 0.3 }, { 2.1, 0.6 }, { 2.6, 0.4 }, { 2.6, -0.3 } },
				{ sides = 11, open = true, colour = BRASS }
			)
			pane:Split(function(x, _, zz)
				return 1.98 - math.sqrt(x * x + zz * zz)
			end, Hand.LIGHT)
			for turn = 0, 90, 90 do
				pane:Add(Hand.box(Shape, 0.4, 0.2, 4, NIGHT):Turn(0, turn, 0), 0, 0.4, 0)
			end
			body:Add(pane:Turn(0, 0, -90 * side), side * 6.45, 11.6, z)
		end
	end
	if vent then
		for side = -1, 1, 2 do
			local hole = Shape.lathe(
				{ { 0, 0.1 }, { 2.3, 0.12 }, { 2.3, -0.3 }, { 0, -0.3 } },
				{ sides = 16, colour = 0x1A0F28 }
			)
			hole:Add(
				Shape.lathe(
					{ { 2.1, 0 }, { 2.3, 0.9 }, { 3, 0.9 }, { 3.3, 0 }, { 3.2, -0.4 }, { 2.1, 0 } },
					{ sides = 16, smooth = 1, colour = RED }
				)
			)
			body:Add(hole:Turn(0, 0, -90 * side), side * 6.5, 7.6, 0)
		end
	end
	return body
end

local function sack(Shape: any, k: number, colour: number): any
	local out = Shape.lathe(
		{ { 0, 0 }, { 1.9, 0.1 }, { 2.4, 1.2 }, { 2, 2.6 }, { 0.6, 3.5 }, { 1.1, 4.3 }, { 0, 4.1 } },
		{ sides = 9, smooth = 0, colour = colour }
	)
	out:Add(
		Shape.slab(Shape.Outline.rect(1.5, 1.4, 0.2, 1), 0.3, { colour = MUSTARD }):Turn(-8, 0, 9),
		0.2,
		1.7,
		2.2
	)
	return out:Scale(k)
end

kit["train/car_1"] = {
	most = 5000,
	make = function(make)
		local Shape = make.Shape
		local body = car(Shape, 0xFF8A3D, 0xD55A22, CREAM, { -8, 0, 8 })
		body:Add(sack(Shape, 1.35, PLUM):Turn(0, 20, 4), -1.6, 17.8, 6.5)
		body:Add(sack(Shape, 1.05, Hand.TEAL):Turn(0, -30, -9), 3, 17.8, 1.5)
		body:Add(sack(Shape, 1.2, RED):Turn(0, 60, 6), -2.4, 17.8, -5.5)
		body:Add(
			Shape.tube(
				{ { -6.9, 17, 1 }, { -3.4, 21.6, 1.4 }, { 1, 21.4, 1 }, { 6.9, 17, 0.6 } },
				0.28,
				{ sides = 5, smooth = 2, colour = CREAM }
			)
		)
		return Hand.dress(make, body, 20, 0.26)
	end,
}

kit["train/car_2"] = {
	most = 5000,
	make = function(make)
		local Shape = make.Shape
		local body = car(Shape, Hand.TEAL, 0x0E7F86, MUSTARD, { -8, 0, 8 })
		body:Add(
			Shape.lathe(
				{ { 0, 0 }, { 5.6, 0 }, { 5.9, 0.8 }, { 5.2, 1.4 }, { 0, 1.4 } },
				{ sides = 18, smooth = 1, colour = BRASS }
			),
			0,
			17.6,
			0
		)
		-- Big, as gold as honey, and the bowl over it.
		local gold = Shape.puff(
			{ { 0, 1.4, 0, 3 }, { 1.8, 0.9, 1, 2 }, { -1.9, 1, -0.6, 2.1 }, { 0.4, 3.2, -0.4, 1.8 } },
			{ detail = 2 }
		):Paint(0xFFC22E)
		local bowl = Shape.lathe(
			{ { 0, 9 }, { 2.6, 8.4 }, { 4.6, 6.2 }, { 5.1, 3.4 }, { 4.7, 0 }, { 0, 0 } },
			{ sides = 18, smooth = 2, colour = 0xDDF6FF }
		)
		bowl:Split(function(x, y, z)
			return if x < -1 and z > 1
				then 0.7 - math.abs(math.sqrt((x + 2.6) ^ 2 + (y - 5) ^ 2) - 1.6)
				else -1
		end, 0xFFFFFF)
		body:Add(Shape.ball(1.8, 2):Paint(RED), 0, 28, 0)
		return make.Craft.pieces(
			Hand.dress(make, body, 20, 0.26),
			{ make.Craft.lamp(gold:Move(0, 19.4, 0), { depth = 0.3 }) },
			{
				make.Craft.piece(
					bowl:Move(0, 18.6, 0),
					"SmoothPlastic",
					{ transparency = 0.66, reflectance = 0.12, tile = false }
				),
			}
		)
	end,
}

kit["train/car_3"] = {
	most = 8200, -- what lies on its roof is what one laughs at; there is one of it
	make = function(make)
		local Shape = make.Shape
		local body = car(Shape, 0xF25CA2, 0xB8306F, MUSTARD, { -8, 8 }, true)
		-- What he has carried off: a clock, a chair the wrong way up, a lamp, a bath.
		body:Add(Hand.box(Shape, 3.4, 8, 2.8, Hand.WOOD, 0.5):Turn(0, 14, 0), -2.6, 21.6, 6)
		body:Add(
			Shape.lathe(
				{ { 0, 0.3 }, { 1.25, 0.3 }, { 1.25, -0.3 }, { 0, -0.3 } },
				{ sides = 14, colour = CREAM }
			)
				:Turn(90, 14, 0),
			-2.25,
			23.4,
			7.4
		)
		body:Add(
			Shape.lathe(
				{ { 0, 0.4 }, { 3.2, 0.5 }, { 4.2, 3.4 }, { 4.7, 3.6 }, { 4.2, 4 }, { 3.6, 3.4 }, { 0, 1.4 } },
				{ sides = 14, smooth = 1, colour = 0xEAF7FF }
			):Scale(1, 1, 0.72),
			1,
			17.8,
			0
		)
		body:Add(Hand.box(Shape, 4.4, 1, 4.4, 0x3BC27A, 0.4):Turn(0, 25, 8), 1.6, 23.4, -6.8)
		for a = 0, 3 do
			local x, z = (if a % 2 == 0 then -1.6 else 1.6), (if a < 2 then -1.6 else 1.6)
			body:Add(
				Shape.tube({ { x, 0, z }, { x * 1.1, 3, z * 1.1 } }, 0.32, { sides = 5, colour = 0x2A9C5E })
					:Turn(0, 25, 8),
				1.6,
				23.8,
				-6.8
			)
		end
		body:Add(sack(Shape, 1.3, PLUM), -0.4, 17.8, -7)
		body:Add(
			Shape.tube(
				{ { -6.9, 17, -3 }, { -4, 22, -3.4 }, { 2, 22.4, -3 }, { 6.9, 17, -3.4 } },
				0.28,
				{ sides = 5, smooth = 2, colour = CREAM }
			)
		)
		-- The platform, a railing, and a lantern that swings from it.
		body:Add(Hand.box(Shape, 12.4, 1.2, 7.4, Hand.WOOD, 0.4), 0, 4.4, -16)
		for side = -1, 1, 2 do
			for n = 0, 1 do
				body:Add(
					Shape.tube({ { 0, 0, 0 }, { 0, 4, 0 } }, 0.36, { sides = 6, colour = RED }),
					side * 5.7,
					4.8,
					-13.8 - n * 5.2
				)
				body:Add(Shape.ball(1.1, 1):Paint(BRASS), side * 5.7, 9.2, -13.8 - n * 5.2)
			end
			body:Add(
				Shape.tube(
					{ { side * 5.7, 8.4, -13 }, { side * 5.7, 8.4, -19.2 } },
					0.32,
					{ sides = 6, colour = RED }
				)
			)
			body:Add(
				Shape.tube(
					{ { side * 5.7, 6.6, -13 }, { side * 5.7, 6.6, -19.2 } },
					0.26,
					{ sides = 6, colour = RED }
				)
			)
		end
		-- The back door stands open: somebody was too lazy.
		body:Add(Hand.box(Shape, 6.4, 8.6, 0.6, 0x1A0F28, 0.2), 0, 9.8, -12.7)
		body:Add(Hand.box(Shape, 6, 8.4, 0.7, MUSTARD, 0.3):Turn(0, 62, 0), 4.6, 9.7, -15.2)
		return Hand.dress(make, body, 20, 0.26)
	end,
}

kit["train/rail"] = function(make)
	local Shape = make.Shape
	local out = Shape.new()
	for side = -1, 1, 2 do
		for n = 0, 3 do
			out:Add(
				Hand.box(Shape, 0.9, 0.9, 2.04, if n % 2 == 0 then RED else CREAM),
				side * 4.6,
				-0.45,
				n * 2 - 3
			)
		end
	end
	out:Add(Hand.box(Shape, 13, 0.7, 1.7, Hand.WOOD):Turn(0, 3, 0), 0, -1.2, -2)
	out:Add(Hand.box(Shape, 12.4, 0.7, 1.7, 0xB5652C):Turn(0, -4, 0), 0, -1.2, 2)
	return Hand.dress(make, out, 8, 0) -- forty lie there at once
end

kit["train/leg"] = function(make)
	local Shape = make.Shape
	local out = Hand.box(Shape, 12, 1, 1.4, Hand.WOOD, 0.3):Move(0, -0.6, 0)
	for side = -1, 1, 2 do
		out:Add(
			Shape.tube(
				{ { side * 4.6, -0.6, 0 }, { side * 6.4, -10, 0 } },
				0.62,
				{ sides = 6, colour = Hand.WOOD }
			)
		)
		out:Add(
			Shape.tube(
				{ { side * 4.9, -2, 0.4 }, { side * -5.9, -8, 0.4 } },
				0.36,
				{ sides = 5, colour = MUSTARD }
			)
		)
	end
	return Hand.dress(make, out, 8, 0.12)
end

kit["train/tunnel"] = {
	most = 3200,
	make = function(make)
		local Shape, Outline = make.Shape, make.Shape.Outline
		local function hill(k: number, up: number, colour: number, z: number): any
			local line = {}
			for i, p in
				{
					{ -27, -1 },
					{ 27, -1 },
					{ 27, 12 },
					{ 24, 23 },
					{ 18, 33 },
					{ 9, 41 },
					{ 0, 44 },
					{ -9, 42 },
					{ -18, 35 },
					{ -25, 23 },
					{ -27, 11 },
				}
			do
				line[i] = { p[1] * k, (p[2] + 1) * k * up - 1 }
			end
			return Shape.slab(line, if z == 0 then 1.6 else 0.3, { colour = colour }):Move(0, 0, z)
		end
		local board = hill(1, 1, CREAM, 0)
		board:Add(hill(0.985, 0.94, 0x8FDB5B, 0.8))
		board:Add(hill(0.985, 0.74, 0x4FBF4A, 1))
		for n, row in { { 14.6, 0xC9B7E8 }, { 12.2, 0x160B22 } } do
			local line = { { -row[1], -0.9 }, { row[1], -0.9 } }
			for k = 0, 10 do
				local a = math.pi * k / 10
				table.insert(line, { math.cos(a) * row[1], 18 + math.sin(a) * row[1] })
			end
			board:Add(Shape.slab(line, 0.3, { colour = row[2] }), 0, 0, 1 + n * 0.2)
		end
		-- Painted stones around the hole, a painted sun, a drip of paint: he was in a hurry.
		for n = 0, 8 do
			local a = math.pi * n / 8
			board:Add(
				Hand.box(Shape, 0.5, 2.6, 0.5, NIGHT):Turn(0, 0, math.deg(a) - 90),
				math.cos(a) * 13.4,
				18 + math.sin(a) * 13.4,
				1.4
			)
		end
		board:Add(Shape.slab(Outline.star(9, 3.4, 2.2, 0.3), 0.5, { colour = MUSTARD }), -18.6, 24, 1)
		for side = -1, 1, 2 do
			board:Add(
				Shape.tube(
					{ { side * 20, 24, -0.6 }, { side * 21, -1, -11 } },
					0.7,
					{ sides = 6, colour = Hand.WOOD }
				)
			)
		end
		return Hand.dress(make, board, 30, 0.34)
	end,
}

kit["train/handcar"] = function(make)
	local Shape = make.Shape
	-- One of his slippers, with wheels.
	local shoe = Shape.ball(Vector3.new(2.7, 1.9, 4.6), 3, 2.5):Paint(RED):Move(0, 1.5, 0)
	shoe:Split(function(x, y, z)
		return if y > 1.9 then 1 - (x / 1) ^ 2 - ((z + 1) / 1.35) ^ 2 else -1
	end, NIGHT)
	shoe:Add(
		Shape.puff(
			{ { 0, 0, 0, 0.5 }, { 0.4, 0.1, 0.1, 0.34 }, { -0.4, 0.1, 0.1, 0.34 }, { 0, 0.4, 0, 0.36 } },
			{ detail = 1 }
		):Paint(CREAM),
		0,
		2.5,
		1.3
	)
	for side = -1, 1, 2 do
		for z = -1, 1, 2 do
			shoe:Add(
				Shape.lathe(
					{ { 0, 0.25 }, { 0.75, 0.2 }, { 0.75, -0.2 }, { 0, -0.25 } },
					{ sides = 9, colour = MUSTARD }
				):Turn(0, 0, 90),
				side * 1.35,
				0.7,
				z * 1.4
			)
		end
	end
	shoe:Add(Shape.tube({ { 0, 2, 0.6 }, { 0, 4, 0.5 } }, 0.16, { sides = 6, colour = BRASS }))
	return Hand.dress(make, shoe, 3, 0.09)
end

return kit
