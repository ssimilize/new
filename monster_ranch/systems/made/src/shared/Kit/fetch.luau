-- What the fetching post makes (content/Works): the cart, the great hammock with its net and the island on its rope. The egg cap is
-- the one of the nests (nest/cap). As in first.luau: things for the hand 2 to 3 studs high, great ones 8; all look to +z and stand on 0.
local Bits = require(game:GetService("ReplicatedStorage").Systems.Decor.Bits)

local V = Vector3.new
local GOLD, BARK, CREAM = Bits.GOLD, Bits.BARK, Bits.CREAM
local RED, BLUE, PINK, CORAL = 0xFF5A5F, 0x3FB4FF, 0xFF9FD0, 0xFF7A6B
local WOOD, ROPE, LEAF = 0xE89A5C, 0xE8C27A, 0x4FBF45
local GRASS, EDGE, EARTH, DEEP = 0x8EE05A, 0x5CBF45, 0xC98A4B, 0xA06A3C
local STONE, WATER = 0xC9B8E8, 0x6FD0FF

local function toon(make, shape, extra, unit, line)
	local pieces = make.Craft.toon(
		Bits.trim(shape),
		{ unit = unit or 3, strokes = 0, shine = false, line = line or 0.1 }
	)
	if extra then
		pieces[1].shape:Add(extra)
	end
	return pieces
end

local function ball(Shape, x, y, z, colour, detail)
	return Shape.ball(V(x, y, z), detail or 1):Soft(180):Paint(colour)
end

local function great(make)
	return { landmark = true, make = make }
end

-- The net of the hammock, from the line between its two hooks: how half as wide it is and how deep it hangs, u = -1..1 along it.
local HOOK, END = 3.7, 2.8 -- studs from the middle to a hook, to the end of the cloth
local function wide(u: number): number
	return 1.9 * math.sqrt(math.max(0, 1 - (u * 0.82) ^ 2))
end
local function cloth(u: number, v: number): (number, number, number)
	return u * END, -4.4 * (1 - 0.55 * u * u) + 0.75 * v * v, v * wide(u)
end

return {
	-- A little wagon with two cushions for two friends, a drawbar with a ring in front and a flag behind.
	["toon/made_cart"] = function(make)
		local Shape = make.Shape
		local cart = Shape.box(V(2.9, 0.55, 2.5), { round = 0.12, steps = 1, colour = WOOD }):Move(0, 1.15, 0)
		for _, side in { -1, 1 } do
			cart:Add(
				Shape.box(V(0.26, 0.8, 2.6), { round = 0.1, steps = 1, colour = RED }),
				side * 1.45,
				1.75,
				0
			)
		end
		cart:Add(Shape.box(V(2.7, 0.8, 0.24), { colour = RED }), 0, 1.75, -1.24)
		cart:Add(Shape.box(V(2.7, 0.4, 0.24), { colour = RED }), 0, 1.55, 1.24)
		local wheel = Shape.lathe(
			{ { 0, -0.16 }, { 0.5, -0.18 }, { 0.66, 0 }, { 0.5, 0.18 }, { 0, 0.16 } },
			{ sides = 10, colour = BARK }
		):Turn(0, 0, 90)
		for _, side in { -1, 1 } do
			for _, z in { -0.75, 0.75 } do
				cart:Add(wheel, side * 1.78, 0.66, z)
			end
		end
		cart:Add(
			Shape.tube(
				{ { 0, 1.05, 1.2 }, { 0, 0.85, 2.1 }, { 0, 1.15, 2.8 } },
				0.13,
				{ sides = 5, smooth = 1, cap = "round", colour = BARK }
			)
		)
		cart:Add(ball(Shape, 0.5, 0.5, 0.3, GOLD), 0, 1.2, 2.9)
		cart:Add(ball(Shape, 1.15, 0.55, 1.1, BLUE), -0.62, 1.6, -0.4)
		cart:Add(ball(Shape, 1.15, 0.55, 1.1, PINK), 0.62, 1.6, 0.3)
		cart:Add(
			Shape.tube({ { 0, 0, 0 }, { 0, 1.55, 0 } }, 0.07, { sides = 4, colour = CREAM }),
			1.25,
			1.7,
			-1.24
		)
		cart:Add(
			Shape.slab({ { 0, -0.48 }, { 0.8, -0.24 }, { 0, 0 } }, 0.08, { colour = GOLD }),
			1.31,
			3.25,
			-1.24
		)
		local small = Shape.new()
		for _, side in { -1, 1 } do
			for _, z in { -0.75, 0.75 } do
				small:Add(Bits.disc(Shape, 0.42, 0.42, GOLD, 8):Turn(0, side * 90, 0), side * 1.98, 0.66, z)
			end
		end
		return toon(make, cart, small, 2, 0.07)
	end,

	-- Two stout posts that lean apart, roped round and round. The net between them is made_hammock_top.
	["toon/made_hammock"] = great(function(make)
		local Shape = make.Shape
		local posts = Shape.new()
		for _, side in { -1, 1 } do
			posts:Add(
				Shape.tube(
					{ { side * 4.3, 0, 0 }, { side * 3.95, 2.8, 0 }, { side * HOOK, 6.2, 0 } },
					{ 0.62, 0.45, 0.36 },
					{ sides = 7, smooth = 1, colour = WOOD }
				)
			)
			posts:Add(ball(Shape, 1.05, 0.9, 1.05, CORAL), side * HOOK, 6.4, 0)
			for _, z in { -1, 1 } do
				posts:Add(
					Shape.tube(
						{ { side * 4.05, 2.2, 0 }, { side * 4.45, 0, z * 1.5 } },
						0.22,
						{ sides = 5, colour = BARK }
					)
				)
			end
			for i = 0, 2 do
				posts:Add(
					Shape.lathe({ { 0.4, -0.13 }, { 0.54, 0 }, { 0.4, 0.13 } }, { sides = 8, colour = ROPE }),
					side * (HOOK + 0.02 + i * 0.025),
					5.45 - i * 0.28,
					0
				)
			end
		end
		local small = Shape.new()
		for _, side in { -1, 1 } do
			small:Add(Bits.tuft(Shape, 0.9, LEAF, 4, side + 3), side * 4.4, 0, 0.7)
			small:Add(Bits.tuft(Shape, 0.7, GRASS, 3, side + 7), side * 3.7, 0, -0.6)
			small:Add(ball(Shape, 0.4, 0.34, 0.4, if side < 0 then PINK else GOLD), side * 4.9, 0.2, 0.2)
		end
		return toon(make, posts, small, 6, 0.14)
	end),

	-- The net: a striped cloth that sags between ropes, and a pillow. Its origin lies on the line between the two hooks, so that
	-- turned about x it swings; on the posts it hangs at { 0, 5.6, 0 }.
	["toon/made_hammock_top"] = great(function(make)
		local Shape = make.Shape
		local ropes = Shape.new()
		local ALONG, ACROSS = 10, 6
		for _, v in { -1, -0.34, 0.34, 1 } do
			local points = { { -HOOK, 0, 0 } }
			for i = 0, 6 do
				local x, y, z = cloth(i / 3 - 1, v)
				points[#points + 1] = { x, y + 0.04, z }
			end
			points[#points + 1] = { HOOK, 0, 0 }
			local edge = math.abs(v) == 1
			ropes:Add(
				Shape.tube(
					points,
					if edge then 0.17 else 0.08,
					{ sides = if edge then 5 else 3, colour = ROPE }
				)
			)
		end
		local x, y, z = cloth(0.68, 0)
		ropes:Add(ball(Shape, 1.3, 0.7, 2, CREAM, 2), x - 0.1, y + 0.42, z)
		-- The cloth, both of its sides, without ink: a thin sheet would turn black with it.
		local sheet = Shape.new()
		for side = 0, 1 do
			local ids = {}
			for i = 0, ALONG do
				ids[i] = {}
				for j = 0, ACROSS do
					local px, py, pz = cloth(i / ALONG * 2 - 1, j / ACROSS * 2 - 1)
					ids[i][j] = sheet:Vertex(px, py - side * 0.09, pz)
				end
			end
			for i = 0, ALONG - 1 do
				for j = 0, ACROSS - 1 do
					local colour = if j == 0 or j == ACROSS - 1
						then BLUE
						elseif j == 2 or j == 3 then CORAL
						else CREAM
					local a, b, c, d = ids[i][j], ids[i][j + 1], ids[i + 1][j + 1], ids[i + 1][j]
					if side == 0 then
						sheet:Quad(a, b, c, d, colour, -1, 0)
					else
						sheet:Quad(d, c, b, a, colour, -1, 0)
					end
				end
			end
		end
		return toon(make, ropes, sheet:Calm(0.9), 6, 0.12)
	end),

	-- A piece of land out of the lagoon on a rope: a flat lawn at y = 8, 9.2 studs across (home puts its things on it), earth and
	-- stones under it, water that still drips off, and the rope that hangs down to the ground.
	["toon/made_island"] = great(function(make)
		local Shape = make.Shape
		local island = Shape.box(V(9.2, 0.8, 9.2), { round = 0.3, steps = 1, colour = GRASS }):Move(0, 7.6, 0)
		island:Add(Shape.box(V(9.45, 0.36, 9.45), { colour = EDGE }), 0, 7.16, 0)
		local earth = Shape.lathe(
			{ { 0, 3 }, { 1.2, 3.4 }, { 2.7, 4.5 }, { 3.9, 5.9 }, { 4.45, 7.1 }, { 0, 7.1 } },
			{ sides = 12, colour = EARTH }
		)
		-- Round below, square where the lawn lies on it.
		earth:Warp(function(x, h, z)
			local a = math.atan2(z, x)
			local square = 1 / math.max(math.abs(math.cos(a)), math.abs(math.sin(a)))
			local k = 1 + (square - 1) * 0.75 * math.clamp((h - 3.4) / 3.4, 0, 1)
			return x * k, h, z * k
		end)
		earth:Split(function(x, h, z)
			return h - 5.4 - 0.35 * math.sin(2 * x + z)
		end, DEEP)
		island:Add(earth)
		for _, at in
			{ { 2.6, 5, 1.8, 1.3 }, { -2.9, 5.5, -1.2, 1.5 }, { -1, 3.9, 1.6, 1 }, { 1.2, 4, -2, 0.9 } }
		do
			island:Add(ball(Shape, at[4], at[4] * 0.85, at[4], STONE), at[1], at[2], at[3])
		end
		for i, at in { { 3.4, 5.4, -2.2 }, { -3.2, 5.8, 2.4 }, { 0.8, 3.7, 1.4 } } do
			island:Add(Shape.tube({
				at,
				{ at[1] * 1.1, at[2] - 0.8, at[3] * 1.1 },
				{ at[1] * 1.04, at[2] - 1.5 - i * 0.2, at[3] * 1.18 },
			}, { 0.2, 0.13, 0.06 }, { sides = 4, colour = BARK }))
		end
		-- Tied once round its belly, and from there down.
		local belt = {}
		for i = 1, 12 do
			local a = i / 12 * 2 * math.pi
			belt[i] = { math.cos(a) * 2.95, 4.75, math.sin(a) * 2.95 }
		end
		island:Add(Shape.tube(belt, 0.16, { closed = true, sides = 4, colour = ROPE }))
		island:Add(
			Shape.tube(
				{ { 0, 3.15, 0 }, { 0.28, 2.3, 0.1 }, { -0.22, 1.2, 0 }, { 0, 0.3, 0 } },
				0.19,
				{ sides = 5, smooth = 1, colour = ROPE }
			)
		)
		island:Add(ball(Shape, 0.62, 0.55, 0.62, CORAL), 0, 0.3, 0)
		local small = Shape.new()
		-- the water of the lagoon, still running off
		small:Add(
			Shape.slab(
				{ { -0.55, 4.9 }, { 0.3, 5.3 }, { 0.55, 7.9 }, { -0.75, 7.9 } },
				0.16,
				{ colour = WATER }
			),
			-2.3,
			0,
			4.8
		)
		small:Add(ball(Shape, 0.45, 0.6, 0.3, WATER), -2.4, 4.2, 4.8)
		for i, at in { { -4.3, -4.3 }, { 4.3, -4.3 }, { 4.3, 4.3 }, { -4.3, 0.6 } } do
			small:Add(Bits.tuft(Shape, 0.55, LEAF, 3, i), at[1], 8, at[2])
		end
		small:Add(ball(Shape, 0.36, 0.26, 0.36, PINK), 4.25, 8.12, 3.2)
		small:Add(ball(Shape, 0.36, 0.26, 0.36, GOLD), -4.25, 8.12, 3)
		return toon(make, island, small, 6, 0.14)
	end),
}
