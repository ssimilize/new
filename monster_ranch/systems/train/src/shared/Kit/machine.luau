--[[
	The engine room: the machine that swallows Big, 18 wide, 16 high. Front looks to -z, to whoever comes in.

	  train/machine     a belly of plum and brass with two worried lamps and a hole where its mouth is (0, 6.4); origin = the floor under its front
	  train/lips        its mouth, a ring 4 wide inside; origin = its middle, front +z; is scaled to the size it breathes in
	  train/tank        a tank of Big, 11 high; origin = the floor     train/lever    origin = its foot, 5 high
	  train/stool       a throne of cushions for him, 5 high; origin = the floor
]]
local Hand = require(script.Parent.Parent.Hand)
local PLUM, MUSTARD, CREAM, BRASS, RED, NIGHT =
	Hand.PLUM, Hand.MUSTARD, Hand.CREAM, Hand.BRASS, Hand.RED, Hand.NIGHT

local kit = {}

kit["train/machine"] = {
	most = 5200,
	make = function(make)
		local Shape = make.Shape
		local belly = Shape.ball(Vector3.new(18, 15.6, 13), 4, 2.5):Paint(PLUM)
		belly:Split(function(_, y)
			return 0.7 - math.abs(y - 3.2)
		end, MUSTARD)
		belly:Split(function(x, y, z)
			return if z > 0 then 4.4 - math.sqrt(x * x + (y + 1.4) ^ 2) else -1
		end, CREAM)
		belly:Split(function(x, y, z)
			return if z > 0 then 3.5 - math.sqrt(x * x + (y + 1.4) ^ 2) else -1
		end, 0x1A0F28)
		belly:Move(0, 7.8, 0)
		local more = Shape.new()
		for side = -1, 1, 2 do
			more:Add(Shape.tube({
				{ side * 5, 13, 1 },
				{ side * 6.4, 16.4, 1 },
				{ side * 9.4, 16.6, 0 },
				{ side * 10.4, 13, -1 },
				{ side * 10.4, 1, -1 },
			}, 1, { sides = 8, smooth = 2, colour = BRASS }))
			for n = 0, 2 do
				more:Add(
					Shape.lathe({ { 1.3, 0.5 }, { 1.3, -0.5 }, { 0, -0.5 } }, { sides = 9, colour = RED }),
					side * 10.4,
					3 + n * 4,
					-1
				)
			end
			more:Add(Shape.ball(Vector3.new(4, 2, 5), 2):Paint(NIGHT), side * 5.4, 0.8, 1.6)
			-- Pistons on its cheeks.
			more:Add(
				Shape.lathe(
					{ { 0, 1.2 }, { 1.5, 1.1 }, { 1.7, 0 }, { 0, -0.2 } },
					{ sides = 10, smooth = 1, colour = 0xFF8FB4 }
				):Turn(80, side * 22, 0),
				side * 6.6,
				7.4,
				5.4
			)
		end
		more:Add(
			Shape.lathe(
				{ { 0, 3 }, { 1, 3 }, { 2.6, 0.4 }, { 3, 0 }, { 0, -0.3 } },
				{ sides = 14, smooth = 1, colour = BRASS }
			),
			0,
			15,
			0
		)
		return Hand.face(make, belly, 16, 0.24, {
			y = 12.2,
			size = 3.1,
			apart = 0.66,
			sides = 16,
			iris = 0xFFB02E,
			angle = -0.7,
			lid = 0.1,
			brow = -14,
			hair = BRASS,
			thick = 0.2,
			mouth = false,
			cheeks = false,
			skin = 0x9A66EA,
		}, more)
	end,
}

kit["train/lips"] = function(make)
	local Shape = make.Shape
	local ring = {}
	for n = 0, 15 do
		local a = n / 16 * 2 * math.pi
		ring[n + 1] = { math.cos(a) * 2.5, math.sin(a) * 2.5, 0 }
	end
	return Hand.dress(make, Shape.tube(ring, 0.72, { sides = 7, closed = true, colour = RED }), 5, 0.12)
end

kit["train/tank"] = function(make)
	local Shape = make.Shape
	local solid = Shape.new()
	for _, y in { 0, 9.6 } do
		solid:Add(
			Shape.lathe(
				{ { 0, 1.4 }, { 2.2, 1.4 }, { 2.7, 0.9 }, { 2.7, 0 }, { 0, 0 } },
				{ sides = 14, colour = BRASS }
			),
			0,
			y,
			0
		)
	end
	local gold = Shape.lathe(
		{ { 0, 9 }, { 1.7, 9 }, { 1.8, 5 }, { 1.7, 1 }, { 0, 1 } },
		{ sides = 12, smooth = 1, colour = 0xFFC22E }
	)
	local glass = Shape.lathe(
		{ { 0, 9.8 }, { 2.2, 9.8 }, { 2.3, 5 }, { 2.2, 1 }, { 0, 1 } },
		{ sides = 14, colour = 0xD9F5FF }
	)
	return make.Craft.pieces(Hand.dress(make, solid, 6, 0.12), { make.Craft.lamp(gold, { depth = 0.35 }) }, {
		make.Craft.piece(glass, "SmoothPlastic", { transparency = 0.66, reflectance = 0.12, tile = false }),
	})
end

kit["train/lever"] = function(make)
	local Shape = make.Shape
	local out = Hand.box(Shape, 1.6, 0.8, 2.2, NIGHT, 0.2):Move(0, 0.4, 0)
	out:Add(
		Shape.tube(
			{ { 0, 0.6, 0 }, { 0.2, 2.6, 0 }, { 0, 4.4, 0 } },
			0.24,
			{ sides = 6, smooth = 1, colour = Hand.STEEL }
		)
	)
	out:Add(Shape.ball(1.3, 2):Paint(RED), 0, 4.7, 0)
	return Hand.dress(make, out, 4, 0.09)
end

kit["train/stool"] = function(make)
	local Shape = make.Shape
	local out = Hand.box(Shape, 5, 1, 5, Hand.WOOD, 0.3):Move(0, 0.5, 0)
	for n, colour in { RED, MUSTARD, Hand.TEAL } do
		out:Add(
			Shape.box(
				Vector3.new(5 - n * 0.4, 1.3, 5 - n * 0.4),
				{ round = 0.6, steps = 1, cells = 2, bulge = 0.35, colour = colour }
			):Turn(0, n * 24, (n % 2 * 2 - 1) * 3),
			0,
			0.6 + n * 1.15,
			0
		)
	end
	return Hand.dress(make, out, 5, 0.1)
end

return kit
