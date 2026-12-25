--[[
	Kit more: what stands in the wagon that hangs the wrong way round, in the kitchen, and the one who stokes.
	Upside: `table` hangs from what is above (its origin), the cloth ends 3.4 over the floor. `sky` lies in the floor; the bars are for a horse.
]]
local Hand = require(script.Parent.Parent.Hand)

local V = Vector3.new
local DEEP, MUSTARD, CREAM, BRASS, RED, NIGHT, STEEL, TEAL, WOOD =
	Hand.DEEP, Hand.MUSTARD, Hand.CREAM, Hand.BRASS, Hand.RED, Hand.NIGHT, Hand.STEEL, Hand.TEAL, Hand.WOOD

local kit: { [string]: any } = {}

kit["train/table"] = {
	most = 5400,
	make = function(make)
		local Shape = make.Shape
		local out = Hand.box(Shape, 20.4, 0.7, 7.2, WOOD, 0.3):Move(0, -11.5, 0)
		for side = -1, 1, 2 do
			for deep = -1, 1, 2 do
				local leg = {
					{ side * 7, -11.3, deep * 2.4 },
					{ side * 7.8, -5.4, deep * 2.6 },
					{ side * 7, 0, deep * 2.4 },
				}
				out:Add(
					Shape.tube(leg, 0.5, { sides = 5, smooth = 1, colour = Shape.Colour.light(WOOD, 0.1) })
				)
			end
		end
		-- The cloth has fallen over the edge, towards the floor: in scallops, a bell at every tip.
		for deep = -1, 1, 2 do
			for n = 0, 7 do
				local x = (n - 3.5) * 2.56
				local flap = Shape.slab(
					Shape.Outline.rect(2.7, 4.4, 1.25, 2),
					0.5,
					{ colour = if n % 2 == 0 then RED else CREAM }
				)
				out:Add(flap, x, -11.6, deep * 3.8)
				out:Add(Shape.ball(0.62, 1):Paint(BRASS), x, -13.8, deep * 3.8)
			end
		end
		return Hand.dress(make, out, 12, 0.13)
	end,
}

-- A birthday cake that ought to stand on that table, and hangs.
kit["train/cake"] = function(make)
	local Shape = make.Shape
	local out = Shape.lathe(
		{ { 0, 0 }, { 2.6, 0 }, { 2.7, -1.6 }, { 1.9, -1.8 }, { 1.9, -3.1 }, { 0, -3.3 } },
		{ sides = 16, smooth = 1, colour = 0xFF8FC0 }
	)
	out:Split(function(_, y)
		return 0.3 - math.abs(y + 1.7)
	end, CREAM)
	for n = 0, 4 do
		local a = n / 5 * 2 * math.pi
		out:Add(Shape.ball(V(0.36, 1.3, 0.36), 1):Paint(TEAL), math.cos(a) * 1.2, -3.8, math.sin(a) * 1.2)
		out:Add(Shape.ball(V(0.4, 0.7, 0.4), 1):Paint(MUSTARD), math.cos(a) * 1.2, -4.8, math.sin(a) * 1.2)
	end
	return Hand.dress(make, out, 5, 0.1)
end

kit["train/skylight"] = function(make)
	local Shape = make.Shape
	local out = Hand.box(Shape, 20.6, 0.1, 7.4, 0x3FB4FF):Move(0, 0.16, 0)
	for n, at in { { -6.4, 1.2, 1 }, { 0.6, -1.4, 1.25 }, { 6.8, 1.4, 0.9 } } do
		local puff = Shape.puff(
			{ { 0, 0, 0, 1.1 }, { 1.2, 0, 0.2, 0.8 }, { -1.2, 0, 0.1, 0.85 } },
			{ detail = 1 }
		)
			:Paint(0xFFFFFF)
			:Scale(at[3], 0.16, at[3])
		out:Add(puff, at[1], 0.24, at[2])
		if n < 3 then
			out:Add(Hand.box(Shape, 0.6, 0.7, 7.6, MUSTARD, 0.2), n * 6.8 - 10.2, 0.35, 0)
		end
	end
	for side = -1, 1, 2 do
		out:Add(Hand.box(Shape, 21, 0.8, 0.8, BRASS, 0.25), 0, 0.3, side * 3.8)
		out:Add(Hand.box(Shape, 0.8, 0.8, 8, BRASS, 0.25), side * 10.2, 0.3, 0)
	end
	return Hand.dress(make, out, 12, 0.1)
end

-- ─── Kitchen ─────────────────────────────────────────────────────────────────────────

-- Both have their middle at the origin's height 0 = bottom; a cup is 2 high, a pot 6.
kit["train/cup"] = function(make)
	local Shape = make.Shape
	local cup = Shape.lathe(
		{ { 0, 0 }, { 0.6, 0 }, { 0.95, 0.5 }, { 1.12, 1.9 }, { 0.96, 1.9 }, { 0.8, 0.6 }, { 0, 0.5 } },
		{ sides = 14, smooth = 1, colour = 0x58C8F0 }
	)
	cup:Split(function(_, y)
		return 0.17 - math.abs(y - 1.35)
	end, CREAM)
	cup:Add(
		Shape.tube(
			{ { 0.95, 1.5, 0 }, { 1.65, 1.35, 0 }, { 1.55, 0.7, 0 }, { 0.85, 0.6, 0 } },
			0.17,
			{ sides = 6, smooth = 2, colour = CREAM }
		)
	)
	return Hand.dress(make, cup, 1.8, 0.07)
end

kit["train/pan"] = function(make)
	local Shape = make.Shape
	local pot = Shape.lathe({
		{ 0, 0 },
		{ 2.6, 0 },
		{ 3.2, 0.6 },
		{ 3.3, 4.4 },
		{ 3.7, 4.7 },
		{ 3.6, 5 },
		{ 2.9, 4.8 },
		{ 2.8, 1 },
		{ 0, 0.8 },
	}, { sides = 18, smooth = 1, colour = 0xF08A3C })
	pot:Split(function(_, y)
		return 0.3 - math.abs(y - 1.4)
	end, 0xFFC98A)
	for side = -1, 1, 2 do
		pot:Add(Shape.tube({
			{ side * 3.1, 3.6, -0.9 },
			{ side * 4.6, 3.8, -0.8 },
			{ side * 4.6, 3.8, 0.8 },
			{ side * 3.1, 3.6, 0.9 },
		}, 0.32, { sides = 6, smooth = 2, colour = NIGHT }))
	end
	return Hand.dress(make, pot, 5, 0.12)
end

kit["train/stove"] = function(make)
	local Shape = make.Shape
	local out = Hand.box(Shape, 7, 5, 5, TEAL, 0.7):Move(0, 2.7, 0)
	out:Add(Hand.box(Shape, 7.6, 0.7, 5.6, CREAM, 0.25), 0, 5.4, 0)
	-- The oven has a mouth, and it is warm in there.
	out:Add(Hand.box(Shape, 4.6, 2.6, 0.4, NIGHT, 0.5), 0, 2.5, 2.5)
	for n = -1, 1 do
		out:Add(
			Shape.ball(V(1.1, 1.5 + (n + 1) % 2 * 0.5, 0.4), 1):Paint(if n == 0 then 0xFFE14D else 0xFF8A2E),
			n * 1.1,
			2.1,
			2.66
		)
		out:Add(Shape.ball(0.7, 1):Paint(BRASS), n * 2, 4.5, 2.6)
	end
	out:Add(
		Shape.tube(
			{ { 2.4, 5.6, -1.6 }, { 2.4, 11, -1.6 }, { 5.4, 12.6, -1.6 } },
			0.8,
			{ sides = 8, smooth = 2, colour = STEEL }
		)
	)
	return Hand.dress(make, out, 6, 0.12)
end

-- Over the door: six hooks, one for each that has been caught.
kit["train/rack"] = function(make)
	local Shape = make.Shape
	local out = Hand.box(Shape, 19, 0.5, 2.4, WOOD, 0.2)
	out:Add(Hand.box(Shape, 19.4, 0.4, 0.4, BRASS, 0.15), 0, 0.3, 1.2)
	for n = 0, 5 do
		out:Add(
			Shape.lathe({ { 0, 0.12 }, { 1.05, 0.12 }, { 1.05, 0 }, { 0, 0 } }, { sides = 8, colour = DEEP }),
			(n - 2.5) * 3,
			0.25,
			0
		)
	end
	return Hand.dress(make, out, 8, 0)
end

-- ─── Stoker ──────────────────────────────────────────────────────────────────────────

-- As large as a horse, hard above and soft below: his cap is the lid of a boiler. Feet and fists are single things.
kit["train/stoker"] = {
	most = 4200,
	make = function(make)
		local Shape = make.Shape
		local head = Shape.ball(V(7.4, 6.8, 6.6), 4, 2.3):Paint(0xFF9A6B)
		head:Warp(function(x, y, z)
			local k = 1 + 0.12 * math.max(0, -y / 3.4)
			return x * k, y, z * k
		end)
		-- He has soot up to his cheeks, and thinks it is a beard.
		head:Split(function(x, y, z)
			return if z > -1 then -y - 1.2 + 0.35 * math.sin(x * 2.4) else -y - 0.6
		end, NIGHT)
		local more = Shape.lathe(
			{ { 0, 2.2 }, { 0.5, 2.1 }, { 0.6, 1.6 }, { 2.6, 1.2 }, { 3.3, 0.2 }, { 3.5, -0.4 }, { 0, -0.4 } },
			{ sides = 16, smooth = 1, colour = STEEL }
		)
		for n = 0, 7 do
			local a = n / 8 * 2 * math.pi
			more:Add(Shape.ball(0.5, 1):Paint(BRASS), math.cos(a) * 3.3, 0, math.sin(a) * 3.3)
		end
		more:Turn(-7, 0, 5):Move(0, 2.4, -0.2)
		more:Add(Shape.ball(V(1.7, 1.4, 1.5), 2):Paint(0xFF6A58), 0, -0.4, 3.5)
		more:Add(
			Shape.tube(
				{ { -3, -2.7, 1.6 }, { 0, -3.3, 2.9 }, { 3, -2.7, 1.6 } },
				0.6,
				{ sides = 6, smooth = 2, colour = RED }
			)
		)
		local out = Hand.face(make, head, 6.8, 0.16, {
			y = 0.7,
			size = 1.7,
			apart = 0.62,
			sides = 12,
			iris = 0xFFB02E,
			angle = 0.6,
			lid = 0.22,
			brow = 15,
			hair = NIGHT,
			thick = 0.3,
			mouth = false,
			cheeks = false,
			skin = 0xFF9A6B,
		}, more)
		for _, piece in out do
			piece.shape:Move(0, 4.6, 0)
		end
		return out
	end,
}

kit["train/fist"] = function(make)
	local Shape = make.Shape
	local out = Shape.ball(V(2.5, 2.3, 2.5), 2, 2.4):Paint(NIGHT)
	for n = -1, 1 do
		out:Add(Shape.ball(0.9, 1):Paint(Shape.Colour.light(NIGHT, 0.12)), n * 0.75, 0.3, 1.1)
	end
	out:Add(
		Shape.lathe({ { 0.9, 0 }, { 1.1, 0.5 }, { 0.9, 0.9 }, { 0, 0.9 } }, { sides = 10, colour = RED })
			:Turn(-90, 0, 0),
		0,
		0,
		-0.8
	)
	return Hand.dress(make, out, 2.6, 0.1)
end

kit["train/coal"] = function(make)
	local Shape = make.Shape
	local out = Shape.new()
	for n = 0, 10 do
		local a, r = n * 2.4, 3.2 * math.sqrt(n / 11)
		local big = 2.4 - r * 0.35
		out:Add(
			Shape.ball(V(big, big * 0.9, big), 1):Paint(if n % 4 == 1 then 0xFF7A2E else 0x3B2A55),
			math.cos(a) * r,
			1.9 - r * 0.45,
			math.sin(a) * r
		)
	end
	return Hand.dress(make, out, 5, 0.12)
end

return kit
