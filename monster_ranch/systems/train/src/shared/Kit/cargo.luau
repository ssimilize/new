--[[
	What is in his wagons.
	  sleep    train/guard      a guard in a hammock, asleep, 9 long; origin = where he lies, 4 above the floor, looks to +x
	           train/bubble     the bubble at his nose, 1 wide      train/creak    a strip of loose boards, 22 x 7; origin = its middle
	           train/ducks      a strip of rubber ducks, 22 x 7
	  jars     train/jar        a jar full of Big, 7 high, 5.2 wide (is scaled to 4, 8, 14); origin = its foot      train/stand   what it stands on, 7 wide, 0.6 high
	           train/hoop       a ring that hangs as high as the lid should be; origin = its middle      train/sign  the same jar as a shadow on a board
	  loot     train/small_1..3 teapot, alarm clock, boot, 2 high      train/large_1..3  bath, chair, wardrobe, 7 high
	           train/drawer     a small box with a kitten on it, 5 wide      train/trunk   a large one with a horse on it, 10 wide
	           train/matchbox   a house of one night: a box with a bed in it, 6 long; origin = the ground, open to +z
]]
local Hand = require(script.Parent.Parent.Hand)
local PLUM, MUSTARD, CREAM, BRASS, RED, NIGHT =
	Hand.PLUM, Hand.MUSTARD, Hand.CREAM, Hand.BRASS, Hand.RED, Hand.NIGHT

local kit = {}

kit["train/guard"] = {
	most = 3400,
	make = function(make)
		local Shape = make.Shape
		-- The hammock, full.
		local bag = Shape.ball(Vector3.new(4.6, 3.4, 9.6), 3, 2.4):Paint(Hand.TEAL)
		bag:Split(function(_, _, z)
			return math.sin(z * 1.9)
		end, CREAM)
		bag:Warp(function(x, y, z)
			return x, y + (z / 4.8) ^ 2 * 1.5, z
		end)
		bag:Add(Shape.ball(Vector3.new(4.2, 3.2, 4.6), 3):Paint(PLUM), 0, 1.4, -0.4) -- his belly
		for n = 0, 1 do
			bag:Add(Shape.ball(0.6, 1):Paint(MUSTARD), 1.2, 2.8 - n * 0.2, -1.2 + n * 1.6)
		end
		for side = -1, 1, 2 do
			bag:Add(
				Shape.tube(
					{ { 0, 1.6, side * 4.4 }, { 0, 5, side * 5.6 } },
					0.2,
					{ sides = 5, colour = CREAM }
				)
			)
		end
		bag:Add(
			Shape.puff({ { 0, 0, 0, 0.7 }, { 0.5, 0.1, 0.3, 0.4 }, { 0.5, 0.1, -0.3, 0.4 } }, { detail = 1 })
				:Paint(CREAM),
			2.5,
			0.2,
			1.2
		)
		-- The head on the edge, turned to whoever comes by; a nightcap that hangs down.
		local head = Shape.ball(Vector3.new(3.4, 3.1, 3.2), 3):Paint(0xFFC19A)
		local more = Shape.lathe(
			{ { 0, 3 }, { 0.6, 2.7 }, { 1.5, 0.9 }, { 1.75, 0.2 }, { 0, 0 } },
			{ sides = 12, smooth = 1, colour = RED }
		)
		more:Split(function(_, y)
			return 0.35 - math.abs(y - 1.3)
		end, CREAM)
		more:Bend(70, 180):Turn(-8, 0, 14):Move(-0.2, 0.8, -0.2)
		more:Add(Shape.ball(1.1, 2):Paint(CREAM), -2.9, 1.9, -0.6)
		more:Add(Shape.ball(Vector3.new(1.1, 0.9, 1), 2):Paint(0xFF8A7A), 0, -0.2, 1.6)
		local lying = Hand.face(make, head, 3.2, 0.1, {
			y = 0.3,
			size = 0.95,
			apart = 0.62,
			sides = 10,
			lid = 1,
			iris = 0x3BC27A,
			mouth = "o",
			wide = 0.7,
			drop = 1.25,
			brow = 4,
			hair = NIGHT,
			cheeks = 0xFF9C8C,
			skin = 0xFFB28C,
		}, more)
		for _, piece in lying do
			piece.shape:Turn(8, 78, 10):Move(1.4, 2.6, 3)
		end
		return make.Craft.pieces(Hand.dress(make, bag, 7, 0.12), lying)
	end,
}

kit["train/bubble"] = function(make)
	return {
		make.Craft.piece(
			make.Shape.ball(1, 2):Paint(0xD6F4FF),
			"SmoothPlastic",
			{ transparency = 0.4, reflectance = 0.15, tile = false }
		),
	}
end

kit["train/creak"] = function(make)
	local Shape = make.Shape
	local out = Hand.box(Shape, 22, 0.1, 7, NIGHT):Move(0, 0.05, 0)
	local lift = { 0, 5, -4, 7, -3, 0, 6, -6 }
	for n = 1, 8 do
		local board = Hand.box(Shape, 2.3, 0.42, 6.7 - n % 3 * 0.3, if n % 2 == 0 then 0xFFE0A6 else 0xF6CB82)
		for side = -1, 1, 2 do
			board:Add(
				Shape.ball(Vector3.new(0.45, 0.3, 0.45), 1):Paint(Hand.STEEL),
				0.4 * side,
				0.3,
				side * 2.6
			)
		end
		board:Add(
			Hand.box(Shape, 0.18, 0.06, 2.4, 0xB07A34):Turn(0, 14 * (n % 2 * 2 - 1), 0),
			0.2,
			0.22,
			-0.3
		)
		out:Add(board:Turn(0, lift[n] * 0.6, lift[n] * 0.7), (n - 4.5) * 2.72, 0.34, (n % 3 - 1) * 0.2)
	end
	return Hand.dress(make, out, 8, 0.1)
end

kit["train/ducks"] = {
	most = 3700,
	make = function(make)
		local Shape = make.Shape
		local out = Hand.box(Shape, 22, 0.24, 7, 0x58C8F0, 0.1):Move(0, 0.1, 0)
		local rng = make.random
		for row = 0, 1 do
			for n = 0, 5 do
				do
					local duck = Shape.ball(Vector3.new(1.5, 1.1, 1.9), 2)
						:Paint(if (n * 3 + row) % 11 == 6 then 0xFF9EC4 else 0xFFD93B)
					duck:Add(
						Shape.ball(1.05, 2):Paint(if (n * 3 + row) % 11 == 6 then 0xFF9EC4 else 0xFFD93B),
						0,
						0.85,
						0.5
					)
					duck:Add(Shape.ball(Vector3.new(0.6, 0.22, 0.5), 1):Paint(0xFF7A2E), 0, 0.75, 1.1)
					for side = -1, 1, 2 do
						duck:Add(Hand.box(Shape, 0.16, 0.22, 0.12, NIGHT), side * 0.28, 1.05, 0.98)
					end
					out:Add(
						duck:Scale(1.5):Turn(0, rng:Float(-60, 60) + (if n > 2 then -90 else 90), 0),
						(n - 2.5) * 3.5 + row * 1.2 - 0.6,
						1.05,
						(row - 0.5) * 3.2
					)
				end
			end
		end
		return Hand.dress(make, out, 6, 0)
	end,
}

local function jar(Shape: any): any
	return Shape.lathe({
		{ 0, 5.9 },
		{ 1.7, 5.9 },
		{ 1.8, 5.3 },
		{ 2.5, 4.6 },
		{ 2.6, 2.2 },
		{ 2.4, 0.3 },
		{ 1.9, 0 },
		{ 0, 0 },
	}, { sides = 16, smooth = 1, colour = 0xD9F5FF })
end

kit["train/jar"] = function(make)
	local Shape = make.Shape
	local gold = Shape.lathe(
		{ { 0, 4.4 }, { 1.2, 4.6 }, { 2.1, 4.2 }, { 2.25, 2.2 }, { 2.05, 0.5 }, { 0, 0.3 } },
		{
			sides = 14,
			smooth = 1,
			colour = 0xFFC22E,
			wave = function(a)
				return 1 + 0.05 * math.sin(a * 3)
			end,
		}
	)
	local solid = Shape.lathe(
		{ { 0, 7 }, { 1.5, 6.9 }, { 2.1, 6.5 }, { 2.1, 5.7 }, { 0, 5.7 } },
		{ sides = 16, smooth = 1, colour = RED }
	)
	solid:Add(Shape.ball(0.9, 2):Paint(MUSTARD), 0, 7.1, 0)
	solid:Add(
		Shape.lathe(
			{ { 2.4, 0.5 }, { 2.75, 0.3 }, { 2.6, -0.02 }, { 0, -0.02 }, { 0, 0.3 } },
			{ sides = 16, colour = BRASS }
		)
	)
	-- A label with a heart: it was somebody's.
	solid:Add(Shape.slab(Shape.Outline.heart(1.7), 0.3, { colour = RED }), 0, 2.6, 2.7)
	return make.Craft.pieces(Hand.dress(make, solid, 5, 0.1), { make.Craft.lamp(gold, { depth = 0.34 }) }, {
		make.Craft.piece(
			jar(Shape),
			"SmoothPlastic",
			{ transparency = 0.62, reflectance = 0.14, tile = false }
		),
	})
end

kit["train/stand"] = function(make)
	local Shape = make.Shape
	local out = Shape.lathe(
		{ { 0, 0.6 }, { 3.1, 0.6 }, { 3.5, 0.35 }, { 3.6, 0 }, { 0, 0 } },
		{ sides = 18, colour = PLUM }
	)
	out:Split(function(x, _, z)
		return 0.35 - math.abs(math.sqrt(x * x + z * z) - 3)
	end, MUSTARD)
	return Hand.dress(make, out, 5, 0.1)
end

kit["train/hoop"] = function(make)
	local Shape = make.Shape
	local ring = {}
	for n = 0, 17 do
		local a = n / 18 * 2 * math.pi
		ring[n + 1] = { math.cos(a) * 3.5, 0, math.sin(a) * 3.5 }
	end
	return Hand.dress(make, Shape.tube(ring, 0.3, { sides = 6, closed = true, colour = 0xFFFFFF }), 5, 0.08)
end

-- Small things, 2 high; large ones, 7 high.
kit["train/small_1"] = function(make)
	local Shape = make.Shape
	local pot = Shape.lathe(
		{ { 0, 1.7 }, { 0.5, 1.65 }, { 0.9, 1.2 }, { 1, 0.7 }, { 0.6, 0.05 }, { 0, 0 } },
		{ sides = 12, smooth = 1, colour = 0x58C8F0 }
	)
	pot:Add(Shape.ball(0.36, 1):Paint(RED), 0, 1.85, 0)
	pot:Add(
		Shape.tube(
			{ { 0.8, 0.6, 0 }, { 1.3, 0.9, 0 }, { 1.45, 1.5, 0 } },
			0.2,
			{ sides = 6, smooth = 2, colour = 0x58C8F0 }
		)
	)
	pot:Add(
		Shape.tube(
			{ { -0.8, 1.2, 0 }, { -1.45, 1.1, 0 }, { -1.3, 0.5, 0 }, { -0.8, 0.45, 0 } },
			0.15,
			{ sides = 5, smooth = 2, colour = CREAM }
		)
	)
	return Hand.dress(make, pot, 1.8, 0.06)
end

kit["train/small_2"] = function(make)
	local Shape = make.Shape
	local clock = Shape.lathe(
		{ { 0, 0.4 }, { 0.85, 0.4 }, { 1, 0.2 }, { 1, -0.4 }, { 0, -0.4 } },
		{ sides = 14, colour = RED }
	)
		:Turn(90, 0, 0)
		:Move(0, 1.1, 0)
	clock:Split(function(x, y, z)
		return if z > 0.3 then 0.72 - math.sqrt(x * x + (y - 1.1) ^ 2) else -1
	end, CREAM)
	for side = -1, 1, 2 do
		clock:Add(Shape.ball(Vector3.new(0.7, 0.5, 0.5), 1):Paint(BRASS), side * 0.5, 2.05, 0)
		clock:Add(Shape.ball(0.36, 1):Paint(BRASS), side * 0.6, 0.18, 0)
	end
	clock:Add(Hand.box(Shape, 0.12, 0.55, 0.1, NIGHT), 0, 1.35, 0.45)
	clock:Add(Hand.box(Shape, 0.4, 0.12, 0.1, NIGHT), 0.18, 1.1, 0.45)
	return Hand.dress(make, clock, 1.8, 0.06)
end

kit["train/small_3"] = function(make)
	local Shape = make.Shape
	local boot = Shape.lathe(
		{ { 0, 2 }, { 0.72, 2.05 }, { 0.62, 1.2 }, { 0.65, 0.2 }, { 0, 0.1 } },
		{ sides = 10, smooth = 1, colour = 0x3BC27A }
	)
	boot:Add(Shape.ball(Vector3.new(1.25, 1, 2), 2, 2.4):Paint(0x3BC27A), 0, 0.5, 0.5)
	boot:Add(Hand.box(Shape, 1.3, 0.25, 2.1, MUSTARD, 0.1), 0, 0.1, 0.42)
	boot:Add(Shape.slab(Shape.Outline.star(5, 0.36, 0.18), 0.16, { colour = MUSTARD }), 0, 1.4, 0.7)
	return Hand.dress(make, boot, 1.8, 0.06)
end

kit["train/large_1"] = function(make)
	local Shape = make.Shape
	local bath = Shape.lathe({
		{ 0, 1.4 },
		{ 2.6, 1.8 },
		{ 3.6, 5 },
		{ 4.2, 5.2 },
		{ 4.2, 5.7 },
		{ 3.4, 5.6 },
		{ 2.3, 2.4 },
		{ 0, 2 },
	}, { sides = 16, smooth = 1, colour = 0xEAF7FF }):Scale(0.86, 1, 1.15)
	for a = 0, 3 do
		bath:Add(
			Shape.ball(Vector3.new(1.1, 1.9, 1.1), 2):Paint(BRASS),
			(a % 2 * 2 - 1) * 1.7,
			0.9,
			(if a < 2 then -1 else 1) * 2.2
		)
	end
	bath:Add(
		Shape.puff(
			{ { 0, 0, 0, 1.6 }, { 1.4, -0.2, 1.2, 1.2 }, { -1.3, -0.1, -1.3, 1.3 }, { 0.4, 0.8, -1, 1.1 } },
			{ detail = 2 }
		):Paint(0xBFEAFF),
		0,
		5.3,
		0
	)
	bath:Add(
		Shape.tube(
			{ { 0, 4.6, -4.2 }, { 0, 7, -4.4 }, { 0, 7.1, -3 }, { 0, 6.5, -2.8 } },
			0.34,
			{ sides = 6, smooth = 2, colour = BRASS }
		)
	)
	return Hand.dress(make, bath, 7, 0.13)
end

kit["train/large_2"] = {
	most = 3200,
	make = function(make)
		local Shape = make.Shape
		local chair = Shape.box(
			Vector3.new(5.8, 2.2, 5),
			{ round = 0.9, steps = 1, cells = 2, bulge = 0.3, colour = 0x3BC27A }
		):Move(0, 2.4, 0)
		chair:Add(
			Shape.box(
				Vector3.new(5.8, 5.4, 1.8),
				{ round = 0.9, steps = 1, cells = 2, bulge = 0.3, colour = 0x3BC27A }
			):Turn(-9, 0, 0),
			0,
			5,
			-2
		)
		for side = -1, 1, 2 do
			chair:Add(
				Shape.box(
					Vector3.new(1.6, 3.2, 5),
					{ round = 0.7, steps = 1, cells = 2, bulge = 0.2, colour = 0x2FA866 }
				),
				side * 3.1,
				3,
				0
			)
			for z = -1, 1, 2 do
				chair:Add(
					Shape.ball(Vector3.new(0.9, 1.4, 0.9), 1):Paint(Hand.WOOD),
					side * 2.6,
					0.7,
					z * 1.8
				)
			end
		end
		chair:Add(
			Shape.box(Vector3.new(3.4, 2.6, 1.2), { round = 0.6, steps = 1, bulge = 0.3, colour = MUSTARD })
				:Turn(-14, 0, 12),
			0.4,
			4.6,
			-0.7
		)
		return Hand.dress(make, chair, 7, 0.13)
	end,
}

kit["train/large_3"] = function(make)
	local Shape = make.Shape
	local case =
		Shape.box(Vector3.new(5, 7, 3), { round = 0.5, steps = 1, cells = 2, bulge = 0.2, colour = 0xD98A46 })
			:Move(0, 3.9, 0)
	case:Split(function(x, _, z)
		return if z > 1 then 0.1 - math.abs(x) else -1
	end, NIGHT)
	case:Add(Hand.box(Shape, 5.8, 0.8, 3.6, MUSTARD, 0.3), 0, 7.6, 0)
	for side = -1, 1, 2 do
		case:Add(Shape.ball(0.5, 1):Paint(BRASS), side * 0.55, 3.8, 1.75)
		case:Add(Shape.slab(Shape.Outline.heart(1.2), 0.2, { colour = RED }), side * 1.3, 5.6, 1.72)
		case:Add(Shape.ball(Vector3.new(0.9, 0.9, 0.9), 1):Paint(Hand.WOOD), side * 1.9, 0.4, 0)
	end
	case:Add(
		Shape.sheet(1.4, 1.6, { cells = { 4, 3 }, thick = 0.16 }):Paint(0xFF9EC4):Turn(80, 0, 8),
		0.4,
		0.7,
		1.7
	) -- a sleeve that was not quick enough
	return Hand.dress(make, case, 7, 0.13)
end

-- A kitten's head and a horse's, flat: who may put something in here.
local function badge(Shape: any, horse: boolean): any
	local out = Shape.ball(Vector3.new(2, if horse then 2.6 else 1.8, 0.5), 2):Paint(CREAM)
	for side = -1, 1, 2 do
		out:Add(
			Shape.ball(Vector3.new(0.7, if horse then 1.3 else 1.1, 0.4), 1)
				:Paint(CREAM)
				:Turn(0, 0, side * -18),
			side * 0.62,
			if horse then 1.5 else 0.95,
			0
		)
		out:Add(
			Shape.ball(Vector3.new(0.3, 0.42, 0.2), 1):Paint(NIGHT),
			side * 0.42,
			if horse then 0.45 else 0.15,
			0.24
		)
	end
	out:Add(
		Shape.ball(Vector3.new(if horse then 1.3 else 0.4, if horse then 0.9 else 0.3, 0.3), 1)
			:Paint(0xFF9EC4),
		0,
		if horse then -0.75 else -0.25,
		0.22
	)
	return out
end

kit["train/drawer"] = function(make)
	local Shape = make.Shape
	local out = Shape.new()
	out:Add(Hand.box(Shape, 5, 0.5, 4, Hand.WOOD, 0.15), 0, 0.3, 0)
	for side = -1, 1, 2 do
		out:Add(Hand.box(Shape, 0.5, 2.4, 4, MUSTARD, 0.15), side * 2.4, 1.3, 0)
	end
	out:Add(Hand.box(Shape, 5, 2.4, 0.5, MUSTARD, 0.15), 0, 1.3, -1.9)
	out:Add(Hand.box(Shape, 5.4, 2.8, 0.5, 0x58C8F0, 0.15), 0, 1.4, 1.9)
	out:Add(badge(Shape, false):Turn(0, 180, 0), 0, 1.4, -2.3)
	out:Add(badge(Shape, false), 0, 1.4, 2.3)
	return Hand.dress(make, out, 4, 0.08)
end

kit["train/trunk"] = {
	most = 2700,
	make = function(make)
		local Shape = make.Shape
		local out = Shape.new()
		out:Add(Hand.box(Shape, 10, 0.6, 7, Hand.WOOD, 0.2), 0, 0.4, 0)
		for side = -1, 1, 2 do
			out:Add(Hand.box(Shape, 0.7, 4.4, 7, PLUM, 0.2), side * 4.9, 2.4, 0)
			out:Add(Hand.box(Shape, 10.2, 4.4, 0.7, PLUM, 0.2), 0, 2.4, side * 3.4)
			out:Add(Hand.box(Shape, 1.1, 4.8, 7.6, MUSTARD, 0.2), side * 3.4, 2.4, 0)
		end
		out:Add(Hand.box(Shape, 8, 3, 5.4, NIGHT), 0, 1.6, 0)
		out:Add(Hand.box(Shape, 10.6, 1, 7.4, PLUM, 0.4):Turn(62, 0, 0), 0, 7.4, 5.4)
		out:Add(badge(Shape, true):Scale(1.3):Turn(0, 180, 0), 0, 2.4, -4)
		return Hand.dress(make, out, 7, 0.13)
	end,
}

kit["train/matchbox"] = function(make)
	local Shape = make.Shape
	local out = Shape.new()
	-- The sleeve lies behind, the tray looks out of it, with a bed in it.
	out:Add(Hand.box(Shape, 4.6, 0.3, 4.4, RED), 0, 2.5, -1.8)
	out:Add(Hand.box(Shape, 4.6, 0.3, 4.4, RED), 0, 0.15, -1.8)
	for side = -1, 1, 2 do
		out:Add(Hand.box(Shape, 0.25, 2.5, 4.4, 0x7A4A2A), side * 2.25, 1.3, -1.8)
		out:Add(Hand.box(Shape, 0.25, 1.5, 6, 0xF6CB82), side * 1.95, 1, 0.6)
	end
	out:Add(Hand.box(Shape, 4, 0.25, 6, 0xF6CB82), 0, 0.4, 0.6)
	out:Add(Hand.box(Shape, 4, 1.5, 0.25, 0xF6CB82), 0, 1, 3.6)
	out:Add(
		Shape.box(Vector3.new(3.3, 0.8, 4.6), { round = 0.3, steps = 1, bulge = 0.2, colour = 0x58C8F0 }),
		0,
		0.9,
		0.6
	)
	out:Add(
		Shape.box(Vector3.new(2.6, 0.7, 1.1), { round = 0.3, steps = 1, bulge = 0.2, colour = CREAM }),
		0,
		1.4,
		-0.4
	)
	out:Add(Shape.slab(Shape.Outline.heart(1.7), 0.2, { colour = CREAM }):Turn(-90, 0, 0), 0, 2.72, -1.8)
	return Hand.dress(make, out, 5, 0.09)
end

return kit
