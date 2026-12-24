-- What she has in her hands while she shows a monster its work, once (client/Tools says when and how it lies in them). Studs of the
-- hero, who is 5.2 high; the origin is where the hand is. +Y away from the thumb side of the fist, or up; -Z ahead.
local Bits = require(game:GetService("ReplicatedStorage").Systems.Decor.Bits)

local V = Vector3.new
local GOLD, BARK, CREAM, WHITE = Bits.GOLD, Bits.BARK, Bits.CREAM, Bits.WHITE
local RED, BLUE, GREEN, ORANGE, PINK = 0xFF5A5F, 0x3FB4FF, 0x74DB4C, 0xFF8F2E, 0xFF9FD0
local LEAF, STEEL, ROPE = 0x4FBF45, 0xC9D2E6, 0xE8C07A

local function toon(make, shape)
	return make.Craft.toon(shape, { unit = 1, strokes = 0, shine = false, line = 0.035 })
end
local function ball(Shape, x, y, z, colour, detail)
	return Shape.ball(V(x, y, z), detail or 2):Soft(180):Paint(colour)
end
local function rod(Shape, a, b, radius, colour, sides)
	return Shape.tube({ a, b }, radius, { sides = sides or 7, cap = "round", colour = colour })
end
local function loop(Shape, points, radius, colour)
	table.insert(points, points[1])
	return Shape.tube(points, radius, { sides = 5, smooth = 1, colour = colour })
end

-- The leaf she sails down on: v from its stalk (0) to its tip ahead (1), s from side to side (-1 .. 1).
local function blade(s, v)
	local half = 2.35 * math.max(math.sin(math.pi * v ^ 0.6), 0) ^ 0.7
	local tip = math.max(v - 0.78, 0)
	local y = 2.15
		- 0.8 * s * s * (half / 2.35)
		- 0.55 * (2 * v - 0.9) ^ 2
		+ 6 * tip * tip
		+ 0.09 * math.sin(v * 24) * math.abs(s) ^ 3
		+ 0.16 * math.abs(s)
	return s * half, y, 2.2 - 5.2 * v + 1.1 * math.abs(s) * (1 - v) ^ 4
end

return {
	-- Down from a hill, for whoever has nothing on her back: a leaf as wide as she is long, its stalk in both fists. Somebody was asleep
	-- on it.
	["toon/tool_leaf"] = function(make)
		local Shape = make.Shape
		local leaf = Shape.sheet(1, 1, {
			cells = { 10, 14 },
			thick = 0.07,
			colour = GREEN,
			at = function(u, v)
				return blade(2 * u - 1, 0.02 + 0.98 * v)
			end,
		}):Soft(180)
		-- Its ribs, light as in a leaf the sun shines through, below and above.
		local function rib(from, to, radius)
			for _, side in { 0.05, -0.05 } do
				local points = {}
				for i = 0, 5 do
					local u = i / 5
					local x, y, z = blade(from[1] + (to[1] - from[1]) * u, from[2] + (to[2] - from[2]) * u)
					points[i + 1] = { x, y + side, z }
				end
				leaf:Add(Shape.tube(points, function(t)
					return radius * (1.1 - 0.8 * t)
				end, { sides = 5, smooth = 1, colour = 0xB9F07E }))
			end
		end
		rib({ 0, 0.03 }, { 0, 0.97 }, 0.085)
		for _, side in { -1, 1 } do
			for i = 1, 3 do
				local v = 0.02 + i * 0.19
				rib({ 0, v }, { side * 0.86, v + 0.17 }, 0.05)
			end
		end
		local x, y, z = blade(0, 0.05)
		leaf:Add(
			Shape.tube(
				{ { 0, -0.55, 0.08 }, { 0, 0, 0 }, { 0, 0.9, 0.35 }, { 0, 1.35, 1.35 }, { x, y, z } },
				0.1,
				{ sides = 7, smooth = 3, cap = "round", colour = LEAF }
			)
		)
		-- The ladybird does not know yet.
		local bug = ball(Shape, 0.44, 0.3, 0.5, RED)
		bug:Add(ball(Shape, 0.26, 0.22, 0.2, 0x3A2A4A, 1), 0, 0, -0.26)
		for _, at in { { 0.12, 0.05 }, { -0.12, 0.05 }, { 0.09, 0.17 }, { -0.09, 0.17 }, { 0, -0.07 } } do
			bug:Add(ball(Shape, 0.09, 0.05, 0.09, 0x3A2A4A, 1), at[1], 0.13, at[2])
		end
		local bx, by, bz = blade(0.42, 0.42)
		leaf:Add(bug:Turn(0, 38, -14), bx, by + 0.16, bz)
		return toon(make, leaf)
	end,

	-- Garden: a carrot as long as her arm, across both fists; its leaves to the left.
	["toon/tool_carrot"] = function(make)
		local Shape = make.Shape
		local carrot = Shape.lathe({
			{ 0, -0.95 },
			{ 0.05, -0.86 },
			{ 0.16, -0.4 },
			{ 0.25, 0.1 },
			{ 0.29, 0.42 },
			{ 0.2, 0.58 },
			{ 0, 0.62 },
		}, { sides = 10, colour = ORANGE }):Soft(180)
		for i, side in { 0.2, -0.05, -0.35 } do
			carrot:Add(ball(Shape, 0.2, 0.05, 0.07, 0xE36F16, 1), 0.08 * (-1) ^ i, side, 0.22 + side * 0.13)
		end
		for i = 1, 4 do
			local a = i * 1.6
			carrot:Add(
				Shape.tube({ { 0, 0.55, 0 }, { 0.12, 0.9, 0 }, { 0.3, 1.2, 0 } }, function(t)
					return 0.05 + 0.09 * math.sin(t * math.pi)
				end, { sides = 5, smooth = 2, cap = "round", colour = if i % 2 == 0 then LEAF else GREEN }):Turn(
					0,
					math.deg(a),
					0
				)
			)
		end
		return toon(make, carrot:Turn(0, 0, 90))
	end,

	-- Mill: a sail for each arm, a frame with cloth in it, along the arm.
	["toon/tool_sail"] = function(make)
		local Shape = make.Shape
		local sail = rod(Shape, { 0, 0, 0.35 }, { 0, 0, -1.75 }, 0.055, BARK, 6)
		sail:Add(
			Shape.slab(
				{ { 0.05, 0.3 }, { 0.62, 0.3 }, { 0.62, 1.7 }, { 0.05, 1.7 } },
				0.07,
				{ colour = WHITE }
			)
				:Turn(-90, 0, 0)
		)
		for i = 0, 1 do
			sail:Add(Shape.slab(
				{
					{ 0.06, 0.62 + i * 0.7 },
					{ 0.62, 0.62 + i * 0.7 },
					{ 0.62, 0.86 + i * 0.7 },
					{ 0.06, 0.86 + i * 0.7 },
				},
				0.09,
				{
					colour = RED,
				}
			):Turn(-90, 0, 0))
		end
		return toon(make, sail)
	end,

	-- Fetching: the noose, its knot at the hand; and what is left of the rope, wound around the other one.
	["toon/tool_loop"] = function(make)
		local Shape = make.Shape
		local points = {}
		for i = 0, 13 do
			local a = i / 14 * 2 * math.pi
			table.insert(points, { math.sin(a) * 0.62, 0.05 * math.sin(a * 3), -0.95 + math.cos(a) * 0.72 })
		end
		local noose = loop(Shape, points, 0.06, ROPE)
		noose:Add(rod(Shape, { 0, 0, 0.12 }, { 0, 0, -0.24 }, 0.055, ROPE, 5))
		noose:Add(ball(Shape, 0.2, 0.18, 0.2, 0xC98F45, 1), 0, 0, -0.24)
		return toon(make, noose)
	end,
	["toon/tool_coil"] = function(make)
		local Shape = make.Shape
		local coil = Shape.new()
		for i = -1, 1 do
			local points = {}
			for n = 0, 9 do
				local a = n / 10 * 2 * math.pi
				table.insert(points, { math.sin(a) * 0.3, i * 0.11, -0.28 + math.cos(a) * (0.4 + 0.03 * i) })
			end
			coil:Add(loop(Shape, points, 0.06, if i == 0 then 0xD4A657 else ROPE))
		end
		return toon(make, coil)
	end,

	-- Collector: everything there is, in one armful: a star, a shell, a berry, a leaf, a bolt.
	["toon/tool_armful"] = function(make)
		local Shape = make.Shape
		local heap = ball(Shape, 0.7, 0.62, 0.62, RED):Move(-0.3, -0.1, 0)
		heap:Add(ball(Shape, 0.6, 0.6, 0.56, BLUE), 0.34, -0.12, 0.02)
		heap:Add(ball(Shape, 0.5, 0.46, 0.46, GREEN), 0.02, -0.02, -0.26)
		heap:Add(Bits.badge(Shape, "star", 0.85, GOLD, 0.22):Turn(0, 0, 14), 0.02, 0.42, 0)
		heap:Add(ball(Shape, 0.34, 0.34, 0.34, PINK), 0.48, 0.32, 0)
		heap:Add(ball(Shape, 0.4, 0.12, 0.24, LEAF, 1):Turn(0, 0, 40), -0.5, 0.34, 0)
		return toon(make, heap)
	end,

	-- Post: a stamp as large as her fist, and a letter with a heart on it.
	["toon/tool_stamp"] = function(make)
		local Shape = make.Shape
		local stamp = Shape.lathe({
			{ 0, 0.42 },
			{ 0.17, 0.36 },
			{ 0.2, 0.22 },
			{ 0.11, 0.05 },
			{ 0.11, -0.22 },
			{ 0.34, -0.32 },
			{ 0.36, -0.5 },
			{ 0, -0.5 },
		}, { sides = 10, colour = BARK })
		stamp:Add(
			Shape.lathe(
				{ { 0, -0.5 }, { 0.33, -0.5 }, { 0.33, -0.58 }, { 0, -0.58 } },
				{ sides = 10, colour = RED }
			)
		)
		return toon(make, stamp)
	end,
	["toon/tool_letter"] = function(make)
		local Shape = make.Shape
		local letter = Shape.box(V(0.98, 0.7, 0.09), { colour = CREAM })
		letter:Add(
			Shape.slab({ { -0.47, 0.33 }, { 0, -0.04 }, { 0.47, 0.33 } }, 0.05, { colour = WHITE }),
			0,
			0,
			0.06
		)
		letter:Add(Bits.badge(Shape, "heart", 0.26, RED, 0.08), 0, -0.04, 0.1)
		return toon(make, letter)
	end,

	-- Oven: a cloth for her brow.
	["toon/tool_towel"] = function(make)
		local Shape = make.Shape
		local towel = ball(Shape, 0.42, 0.3, 0.3, WHITE)
		towel:Add(
			Shape.slab(
				{ { -0.2, 0 }, { 0.2, 0 }, { 0.26, -0.7 }, { -0.24, -0.62 } },
				0.08,
				{ colour = WHITE }
			)
		)
		towel:Add(
			Shape.slab(
				{ { -0.24, -0.4 }, { 0.24, -0.42 }, { 0.25, -0.54 }, { -0.24, -0.5 } },
				0.1,
				{ colour = BLUE }
			)
		)
		return toon(make, towel)
	end,

	-- Press: a mallet that is too large for her.
	["toon/tool_mallet"] = function(make)
		local Shape = make.Shape
		local mallet = rod(Shape, { 0, -0.3, 0 }, { 0, 1.45, 0 }, 0.075, BARK, 7)
		local head = Shape.lathe({
			{ 0, -0.62 },
			{ 0.36, -0.62 },
			{ 0.42, -0.5 },
			{ 0.36, -0.2 },
			{ 0.36, 0.2 },
			{ 0.42, 0.5 },
			{ 0.36, 0.62 },
			{ 0, 0.62 },
		}, { sides = 12, colour = RED })
		for _, side in { -1, 1 } do
			head:Add(
				Shape.lathe(
					{ { 0, 0.05 }, { 0.38, 0.05 }, { 0.38, -0.05 }, { 0, -0.05 } },
					{ sides = 12, colour = GOLD }
				),
				0,
				side * 0.3,
				0
			)
		end
		return toon(make, mallet:Add(head:Turn(90, 0, 0), 0, 1.45, 0))
	end,

	-- Dye: a paddle taller than she can reach, its blade already pink.
	["toon/tool_paddle"] = function(make)
		local Shape = make.Shape
		local paddle = rod(Shape, { 0, 0.75, 0 }, { 0, -1.5, 0 }, 0.07, BARK, 7)
		paddle:Add(ball(Shape, 0.24, 0.24, 0.24, GOLD, 1), 0, 0.8, 0)
		paddle:Add(Shape.slab(
			{
				{ -0.16, -1.3 },
				{ 0.16, -1.3 },
				{ 0.27, -1.6 },
				{ 0.24, -2.15 },
				{ -0.24, -2.15 },
				{ -0.27, -1.6 },
			},
			0.12,
			{
				colour = PINK,
			}
		))
		return toon(make, paddle)
	end,

	-- Rain: a watering can with a rose like a flower, held by its two sides; it pours ahead.
	["toon/tool_can"] = function(make)
		local Shape = make.Shape
		local can = Shape.lathe({
			{ 0, 0.36 },
			{ 0.26, 0.36 },
			{ 0.32, 0.26 },
			{ 0.36, -0.34 },
			{ 0, -0.34 },
		}, { sides = 12, colour = BLUE })
		can:Add(rod(Shape, { 0, -0.18, -0.3 }, { 0, 0.34, -0.92 }, 0.08, STEEL, 6))
		can:Add(ball(Shape, 0.42, 0.42, 0.16, GOLD):Turn(40, 0, 0), 0, 0.4, -0.98)
		can:Add(
			Shape.tube(
				{ { 0, 0.3, 0.28 }, { 0, 0.5, 0.6 }, { 0, 0.1, 0.72 }, { 0, -0.2, 0.34 } },
				0.055,
				{ sides = 5, smooth = 2, colour = STEEL }
			)
		)
		return toon(make, can)
	end,

	-- Dynamo: the handle of a crank between both fists, its arm down to the axle, a bolt where they meet.
	["toon/tool_crank"] = function(make)
		local Shape = make.Shape
		local crank = rod(Shape, { -0.62, 0, 0 }, { 0.62, 0, 0 }, 0.085, RED, 8)
		for _, side in { -1, 1 } do
			crank:Add(ball(Shape, 0.24, 0.24, 0.24, GOLD, 1), side * 0.66, 0, 0)
		end
		crank:Add(Shape.box(V(0.2, 0.95, 0.12), { colour = STEEL }), 0, -0.48, 0)
		crank:Add(ball(Shape, 0.36, 0.36, 0.3, STEEL), 0, -0.96, 0)
		crank:Add(Bits.badge(Shape, "star", 0.3, GOLD, 0.08), 0, -0.96, 0.17)
		return toon(make, crank)
	end,

	-- Copier: herself, cut out of paper, four in a row, from hand to hand. Two studs long: who holds it stretches it.
	["toon/tool_dolls"] = function(make)
		local Shape = make.Shape
		local row = Shape.new()
		for i, colour in { PINK, BLUE, GOLD, GREEN } do
			local x = (i - 2.5) * 0.5
			row:Add(Bits.disc(Shape, 0.32, 0.32, colour, 9), x, 0.16, 0)
			row:Add(
				Shape.slab({
					{ -0.25, 0.02 },
					{ -0.09, -0.04 },
					{ -0.17, -0.42 },
					{ 0.17, -0.42 },
					{ 0.09, -0.04 },
					{ 0.25, 0.02 },
				}, 0.05, { colour = colour }),
				x,
				0,
				0
			)
		end
		return toon(make, row)
	end,

	-- Tower: a horn made of gold, its mouthpiece at the origin.
	["toon/tool_horn"] = function(make)
		local Shape = make.Shape
		local horn = Shape.lathe({
			{ 0.1, 0 },
			{ 0.13, 0.08 },
			{ 0.075, 0.18 },
			{ 0.12, 0.7 },
			{ 0.22, 1.05 },
			{ 0.52, 1.38 },
			{ 0.46, 1.4 },
			{ 0, 1.0 },
		}, { sides = 14, colour = GOLD })
		horn:Add(
			Shape.lathe(
				{ { 0, 0.05 }, { 0.17, 0.05 }, { 0.17, -0.05 }, { 0, -0.05 } },
				{ sides = 12, colour = RED }
			),
			0,
			0.72,
			0
		)
		return toon(make, horn:Turn(-90, 0, 0))
	end,
}
