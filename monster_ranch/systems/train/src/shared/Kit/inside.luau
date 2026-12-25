--[[
	The inside of the train. A wagon is 22 wide, 17 high, 46 long (shared/Room); every piece of it is 23 long, two make a wagon.

	  train/in_wall    one side: panels, a large window without glass, curtains, a pipe. Origin = the floor at its middle, runs along z, looks to +x
	  train/in_floor   boards and a runner; origin = the top of it, runs along z
	  train/in_ceil    ribs and boards; origin = its underside, 17 above the floor
	  train/in_gate    the wall between two wagons with a doorway 9.5 wide and high; origin = the floor, front +z
	  train/in_door    what shuts it: his face on it, very pleased with himself; origin = the floor
	  train/in_eye     a glass eye with a lid that is up; origin = its middle, front +z      train/in_lid   the lid, down
	  train/in_lamp    a lamp on a chain, 4 long; origin = where it hangs, glows
	  train/in_hill    the land that flies by outside: a long low hill, 60 long; origin = its foot, looks to +x
	  train/in_sky     what is behind it, 230 long and 70 high; origin = its middle, looks to +x
]]
local Hand = require(script.Parent.Parent.Hand)
local PLUM, MUSTARD, CREAM, BRASS, RED, NIGHT =
	Hand.PLUM, Hand.MUSTARD, Hand.CREAM, Hand.BRASS, Hand.RED, Hand.NIGHT
local L = 23

local kit = {}

kit["train/in_wall"] = {
	most = 4000,
	make = function(make)
		local Shape, Outline = make.Shape, make.Shape.Outline
		local out = Shape.new()
		local function box(x, y, z, colour, round, at)
			out:Add(Hand.box(Shape, x, y, z, colour, round), at[1], at[2], at[3])
		end
		-- Around the window: under it, over it, beside it.
		box(1.2, 5.2, L, PLUM, nil, { -0.6, 2.6, 0 })
		box(1.2, 4.2, L, 0xB48CF0, nil, { -0.6, 14.9, 0 })
		for side = -1, 1, 2 do
			box(1.2, 7.8, 4.2, 0xB48CF0, nil, { -0.6, 9, side * 9.4 })
			for n = 0, 1 do
				box(0.3, 7.6, 0.8, CREAM, nil, { 0.05, 9, side * (8.4 + n * 1.9) })
			end
		end
		for n = -2, 2 do
			box(0.7, 3.4, 3.7, Hand.DEEP, nil, { 0.1, 2.8, n * 4.55 })
			out:Add(Hand.box(Shape, 0.4, 0.8, 0.8, BRASS):Turn(45, 0, 0), 0.5, 2.8, n * 4.55)
		end
		box(1.1, 0.9, L, MUSTARD, nil, { 0.2, 5.4, 0 })
		box(0.9, 0.9, L, MUSTARD, nil, { 0.1, 12.9, 0 })
		box(0.7, 0.9, L, NIGHT, nil, { 0.1, 0.45, 0 })
		-- A round frame of brass in the hole, and curtains that are too long.
		local frame = {}
		for i, p in Outline.rect(14.8, 7.6, 2.6, 2) do
			frame[i] = { 0.15, p[2] + 9.15, p[1] }
		end
		out:Add(Shape.tube(frame, 0.52, { sides = 5, closed = true, colour = BRASS }))
		for side = -1, 1, 2 do
			out:Add(Shape.sheet(3.4, 9.4, {
				cells = { 7, 3 },
				thick = 0.25,
				at = function(u, v)
					local pull = 1 - 0.55 * math.sin(math.clamp(v * 1.35, 0, 1) * math.pi) ^ 2
					return 0.9 + 0.4 * math.sin(u * math.pi * 5),
						13.2 - v * 9.6,
						side * (7.9 - (u * 3.6) * pull)
				end,
			}):Paint(RED))
			out:Add(Shape.ball(Vector3.new(1, 0.9, 1.6), 1):Paint(MUSTARD), 1.1, 7.2, side * 7)
		end
		out:Add(
			Shape.tube(
				{ { 1, 13.6, -9.4 }, { 1, 13.6, 9.4 } },
				0.28,
				{ sides = 6, cap = "round", colour = BRASS }
			)
		)
		out:Add(
			Shape.tube({ { 0.9, 15.4, -11.5 }, { 0.9, 15.4, 11.5 } }, 0.6, { sides = 6, colour = Hand.TEAL })
		)
		for n = -1, 1 do
			out:Add(
				Shape.lathe({ { 0.9, 0.4 }, { 0.9, -0.4 }, { 0, -0.4 } }, { sides = 8, colour = BRASS })
					:Turn(90, 0, 0),
				0.9,
				15.4,
				n * 7.6
			)
		end
		return Hand.dress(make, out, 12, 0) -- eight at a time: the ink is for who lives here
	end,
}

kit["train/in_floor"] = function(make)
	local Shape = make.Shape
	local out = Shape.new()
	local tints = { 0xD98A46, 0xC97A38, 0xE09A55, 0xCF8240 }
	for n = 0, 7 do
		out:Add(Hand.box(Shape, 2.7, 1, L, tints[n % 4 + 1]), (n - 3.5) * 2.76, -0.5, 0)
	end
	out:Split(function(x, _, z, _, ny)
		return if ny > 0.5 then 0.1 - math.abs((z + math.floor(x / 2.76) * 5.3) % 11.5 - 5.75) else -1
	end, 0x9C5A24)
	out:Add(Hand.box(Shape, 8.4, 0.16, L, MUSTARD), 0, 0.02, 0)
	out:Add(Hand.box(Shape, 7, 0.16, L, 0xD93A5E), 0, 0.07, 0)
	return make.Craft.toon(
		out,
		{ unit = 14, line = 0, treads = -2, strokes = 0, shine = false, shade = 0.12 }
	)
end

kit["train/in_ceil"] = function(make)
	local Shape = make.Shape
	local out = Hand.box(Shape, 23, 1, L, 0x5B3AA0):Move(0, 0.9, 0)
	for n = -1, 1 do
		out:Add(
			Shape.tube({
				{ -11, -2.6, 0 },
				{ -9.4, -0.6, 0 },
				{ -5, 0.1, 0 },
				{ 5, 0.1, 0 },
				{ 9.4, -0.6, 0 },
				{ 11, -2.6, 0 },
			}, 0.62, { sides = 6, smooth = 2, colour = MUSTARD }),
			0,
			0,
			n * 7.66
		)
	end
	for side = -1, 1, 2 do
		out:Add(
			Shape.tube(
				{ { side * 5.4, -0.2, -L / 2 }, { side * 5.4, -0.2, L / 2 } },
				0.42,
				{ sides = 6, colour = BRASS }
			)
		)
	end
	return Hand.dress(make, out, 12, 0)
end

kit["train/in_gate"] = function(make)
	local Shape = make.Shape
	local out = Shape.new()
	for side = -1, 1, 2 do
		out:Add(Hand.box(Shape, 6.6, 17.4, 1.4, 0x8F5BE0), side * 8, 8.7, 0)
		out:Add(Hand.box(Shape, 5, 4, 1.9, Hand.DEEP), side * 8.1, 2.8, 0)
		out:Add(Hand.box(Shape, 6.4, 0.9, 2, MUSTARD), side * 8, 5.5, 0)
		out:Add(
			Shape.lathe(
				{ { 0, 0.5 }, { 1.5, 0.5 }, { 1.7, 0 }, { 1.5, -0.5 }, { 0, -0.5 } },
				{ sides = 12, colour = BRASS }
			):Turn(90, 0, 0),
			side * 8,
			11,
			0.7
		)
		out:Add(
			Shape.lathe({ { 0, 0.5 }, { 1, 0.5 }, { 1, -0.5 }, { 0, -0.5 } }, { sides = 10, colour = RED })
				:Turn(90, 0, 0),
			side * 8,
			11,
			1
		)
	end
	out:Add(Hand.box(Shape, 10, 8.4, 1.4, 0x8F5BE0), 0, 13.6, 0)
	for z = -1, 1, 2 do
		out:Add(Shape.tube({
			{ -5.1, 0, z * 0.7 },
			{ -5.1, 7, z * 0.7 },
			{ -3.4, 9.6, z * 0.7 },
			{ 0, 10.4, z * 0.7 },
			{ 3.4, 9.6, z * 0.7 },
			{ 5.1, 7, z * 0.7 },
			{ 5.1, 0, z * 0.7 },
		}, 0.7, { sides = 6, smooth = 1, colour = BRASS }))
	end
	return Hand.dress(make, out, 12, 0.14)
end

kit["train/in_door"] = {
	most = 2700,
	make = function(make)
		local Shape, Outline = make.Shape, make.Shape.Outline
		local line = { { -5, 0 }, { 5, 0 }, { 5, 7 } }
		for n = 1, 7 do
			local a = math.pi * n / 8
			table.insert(line, { math.cos(a) * 5, 7 + math.sin(a) * 3.2 })
		end
		table.insert(line, { -5, 7 })
		local door = Shape.slab(line, 1, { round = 0.25, steps = 1, rings = 2, colour = RED })
		local more = Shape.new()
		for _, y in { 1, 8.4 } do
			more:Add(Hand.box(Shape, 8.8, 0.8, 0.5, MUSTARD, 0.2), 0, y, 0.6)
		end
		for side = -1, 1, 2 do
			more:Add(Shape.tube({
				{ side * 0.1, 4, 0.9 },
				{ side * 1.4, 3.5, 1.1 },
				{ side * 3, 3.7, 0.9 },
				{ side * 4, 4.7, 0.8 },
				{ side * 3.6, 5.5, 0.8 },
			}, function(share)
				return 0.12
					+ 0.6
						* math.sin(math.min(1, share * 1.5 + 0.12) * math.pi * 0.62)
						* (1 - share * 0.75)
			end, { sides = 7, smooth = 2, cap = "round", colour = NIGHT }))
		end
		more:Add(Shape.ball(Vector3.new(1.4, 1.2, 1.2), 2):Paint(0xFF7E6B), 0, 4.9, 1)
		more:Add(Shape.slab(Outline.star(5, 0.8, 0.4, 0.3), 0.4, { colour = BRASS }), 0, 9.2, 0.8)
		return Hand.face(make, door, 9, 0.13, {
			y = 6.3,
			size = 1.7,
			apart = 0.62,
			sides = 12,
			iris = 0x3BC27A,
			angle = 0.4,
			lid = 0.24,
			brow = 14,
			hair = NIGHT,
			thick = 0.24,
			mouth = false,
			cheeks = false,
			skin = 0xFFC19A,
		}, more)
	end,
}

kit["train/in_eye"] = function(make)
	local Shape = make.Shape
	local ball = Shape.ball(Vector3.new(2.6, 2.6, 2), 3):Paint(CREAM)
	ball:Add(
		Shape.lathe(
			{ { 1.2, 0.3 }, { 1.6, 0.2 }, { 1.6, -0.4 }, { 1.2, -0.4 }, { 1.2, 0.3 } },
			{ sides = 14, colour = BRASS }
		):Turn(90, 0, 0),
		0,
		0,
		0
	)
	return Hand.face(make, ball, 2.6, 0.08, {
		y = 0,
		x = 0,
		apart = 0,
		size = 1.7,
		sides = 14,
		iris = 0xFFB02E,
		lid = 0,
		mouth = false,
		brow = false,
		cheeks = false,
	})
end

kit["train/in_lid"] = function(make)
	local Shape = make.Shape
	local lid = Shape.ball(Vector3.new(2.9, 2.9, 2.3), 2):Paint(PLUM)
	lid:Add(
		Shape.tube(
			{ { -1.2, -0.2, 0.75 }, { 0, -0.55, 1.2 }, { 1.2, -0.2, 0.75 } },
			0.14,
			{ sides = 5, smooth = 2, colour = NIGHT }
		)
	)
	return Hand.dress(make, lid, 2.6, 0.08)
end

kit["train/in_lamp"] = function(make)
	local Shape = make.Shape
	local shade = Shape.tube({ { 0, 0, 0 }, { 0, -2.6, 0 } }, 0.14, { sides = 5, colour = NIGHT })
	shade:Add(
		Shape.lathe(
			{ { 0, -2.2 }, { 0.5, -2.3 }, { 1.9, -3.7 }, { 2.1, -4 }, { 1.7, -3.8 }, { 0, -2.8 } },
			{ sides = 12, smooth = 1, colour = RED }
		)
	)
	local bulb = Shape.ball(1.7, 3):Paint(0xFFE9A0):Move(0, -4, 0)
	return make.Craft.pieces(Hand.dress(make, shade, 4, 0.1), { make.Craft.lamp(bulb, { depth = 0.25 }) })
end

kit["train/in_hill"] = function(make)
	local Shape = make.Shape
	local out = Shape.puff({
		{ 0, -7, -20, 13 },
		{ -2, -9, -4, 14 },
		{ 0, -8, 12, 15 },
		{ -2, -7, 26, 12 },
	}, { detail = 2 }):Paint(0x62C64C)
	out:Paint(0x8BDD5C, function(_, y)
		return y > 3.4
	end)
	return make.Craft.toon(out, { unit = 20, line = 0, treads = -2, strokes = 0, shine = false, shade = 0.2 })
end

kit["train/in_sky"] = function(make)
	local Shape = make.Shape
	local out = Shape.sheet(230, 70, {
		cells = { 23, 14 },
		at = function(u, v)
			return 0, 35 - v * 70, (0.5 - u) * 230 -- its painted side looks to +x
		end,
	})
	out:Paint(function(_, y)
		return Shape.Colour.light(0x4DB8F2, math.clamp((22 - y) / 40, 0, 0.8))
	end)
	return { make.Craft.piece(out, "Neon", { tile = false }) }
end

return kit
