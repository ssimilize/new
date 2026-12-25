--[[
	The biggest underpants of the world, and what holds them over the Washing Street of Toon Meadows.

	  toon/undies       underpants with hearts on two pegs, 128 wide, 72 high, a patch on one leg, the waistband sags between the
	                    pegs; both sides are a front. Origin on the rope, in the middle
	  toon/wash_post    a pole for a line 114 over the ground, 120 high; origin on the ground
	  toon/wash_peg     a clothes peg 5 high that bites the end of a rope; origin on the ground
	  toon/wash_swing   the loop of a thick rope one bites into, 15 across; origin in its knot, the loop stands on it (client/Swing turns it)
	  toon/wash_drain   the hole the mole sleeps in, 9 across, its grating pushed aside; origin on the ground
]]
local replicated = game:GetService("ReplicatedStorage")
local Ink = require(replicated.Systems.WorldToon.Ink)
local Plush = require(replicated.Systems.WorldPlush.Plush)

local RED, BLUE, STONE = 0xFF5A66, 0x5CC6FF, 0xB9B4D6

local function toon(make: any, shape: any, unit: number, line: number): any
	return make.Craft.toon(shape, { unit = unit, line = line, strokes = 0, shine = false, shade = 0.24 })
end

-- How low the edge of the waistband hangs, so far from the middle: up at the two pegs, down between them and outside.
local PEGS = 40
local function edge(x: number): number
	local far = math.abs(x)
	return if far < PEGS
		then -1.5 - 6.5 * math.cos(far / PEGS * math.pi / 2) ^ 2
		else -1.5 - 5 * ((far - PEGS) / 16) ^ 1.6
end

return {
	["toon/undies"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local line = {}
			for i = 0, 10 do -- the waistband, from left to right
				local x = -54 + i * 10.8
				table.insert(line, { x, edge(x) })
			end
			for _, p in
				{
					{ 58, -22 },
					{ 63, -44 },
					{ 65, -62 },
					{ 63, -67 },
					{ 50, -70 },
					{ 36, -71.5 },
					{ 22, -70 },
					{ 9, -66 },
					{ 6, -55 },
					{ 0, -43 },
					{ -6, -55 },
					{ -9, -66 },
					{ -22, -70 },
					{ -36, -71.5 },
					{ -50, -70 },
					{ -63, -67 },
					{ -65, -62 },
					{ -63, -44 },
					{ -58, -22 },
				}
			do
				table.insert(line, p)
			end
			local body = Shape.slab(line, 7, {
				round = 2,
				steps = 1,
				puff = 9,
				rings = 3,
				centre = { 0, -28 },
				colour = 0xFFF6E4,
			})
			body:Split(function(x, y)
				return y - edge(x) + 11
			end, BLUE)
			body:Split(function(x, y)
				return -61 - 4 * math.cos((math.abs(x) - 36) / 30 * math.pi / 2) - y
			end, RED)
			-- One looks in from below: there it is dark, and round.
			for _, side in { -1, 1 } do
				body:Add(
					Shape.lathe({ { 0, 0 }, { 1, 0 } }, { sides = 14, colour = 0xB23A55 })
						:Turn(180, 0, 0)
						:Scale(23, 1, 6.5),
					side * 36,
					-68.5,
					0
				)
			end
			-- What is on the front is on the back as well: some see them from the street, some from the hill.
			local front = Shape.new()
			for _, h in
				{
					{ -44, -27, 15 },
					{ -16, -29, 17 },
					{ 15, -27, 15 },
					{ 43, -29, 17 },
					{ -27, -51, 16 },
					{ 27, -52, 15 },
					{ 50, -51, 13 },
				}
			do
				local heart = Shape.slab(Shape.Outline.heart(h[3], 10), 1.6, { colour = RED })
					:Turn(0, 0, h[1] * 0.25)
				Plush.on(body, heart, h[1], h[2], front, 0.5)
			end
			local patch = Shape.slab(
				{ { -8, -7 }, { 8, -8 }, { 7.5, 8 }, { -8.5, 7 } },
				1.4,
				{ colour = 0xFFB52E }
			)
			for i = 0, 11 do
				local side, k = i // 3, (i % 3 - 1) * 4.6
				local bar = Shape.box(Vector3.new(0.9, 2.8, 0.9), { colour = Ink.INK })
				patch:Add(bar, k, 7.6, 0.8) -- four sides of three stitches: turned on, a quarter each time
				if side < 4 and i % 3 == 2 then
					patch:Turn(0, 0, 90)
				end
			end
			Plush.on(body, patch:Turn(0, 0, 12), -47, -47, front, 0.6)
			body:Add(front)
			body:Add(front:Clone():Turn(0, 180, 0))
			for i, x in { -PEGS, PEGS } do
				for _, side in { -1, 1 } do
					body:Add(
						Shape.slab(
							{ { -2.2, -9 }, { -1.6, 11 }, { 2, 11 }, { 2.4, 1 }, { 1.4, -9 } },
							6,
							{ round = 0.8, steps = 1, colour = if i == 1 then Ink.GOLD else 0x86EC58 }
						):Turn(0, 0, side * -7),
						x + side * 2.6,
						0,
						0
					)
				end
				body:Add(
					Shape.tube({ { x - 4.4, 3, 0 }, { x + 4.4, 3, 0 } }, 1.3, { sides = 6, colour = STONE }),
					0,
					0,
					3
				)
			end
			return toon(make, body, 44, 0.7)
		end,
	},
	["toon/wash_post"] = function(make)
		local Shape = make.Shape
		local post = Shape.tube(
			{ { 0, -4, 0 }, { 0.8, 38, 0 }, { -0.6, 78, 0 }, { 0, 116, 0 } },
			2.6,
			{ sides = 8, smooth = 2, colour = Ink.CREAM }
		)
		post:Split(function(_, y)
			return math.sin(y * 0.26)
		end, RED)
		post:Add(Shape.ball(Vector3.new(8, 7.4, 8), 2):Paint(Ink.GOLD), 0, 118, 0)
		post:Add(Shape.tube({ { -6, 113, 0 }, { 6, 113, 0 } }, 1.2, { sides = 6, colour = Ink.BARK }))
		post:Add(
			Shape.lathe({ { 0, 3 }, { 5, 2.4 }, { 7, -1 } }, { sides = 10, open = true, colour = 0x86EC58 })
		)
		return toon(make, post, 24, 0.4)
	end,
	["toon/wash_swing"] = function(make)
		local Shape = make.Shape
		local ring = {}
		for i = 0, 15 do
			local a = i / 16 * 2 * math.pi
			ring[i + 1] = { math.sin(a) * 6.4, 9.6 - math.cos(a) * 7.6, 0.4 * math.sin(a * 2) }
		end
		-- A rope of two colours, like the posts, and the knot it hangs by.
		local rope =
			Shape.tube(ring, 1.3, { closed = true, sides = 5, smooth = 0, colour = Ink.CREAM, soft = 180 })
		rope:Paint(function(x, y)
			return if math.sin(math.atan2(x, 9.6 - y) * 6) > 0 then RED else Ink.CREAM
		end)
		rope:Add(Shape.ball(Vector3.new(4.8, 4.2, 4.4), 1):Paint(Ink.GOLD):Soft(180), 0, 1.4, 0)
		return toon(make, rope, 6, 0.22)
	end,
	["toon/wash_peg"] = function(make)
		local Shape = make.Shape
		local peg = Shape.new()
		for _, side in { -1, 1 } do
			peg:Add(
				Shape.slab(
					{ { -0.9, 0 }, { -0.6, 5 }, { 0.7, 5 }, { 0.9, 2.4 }, { 0.5, 0 } },
					1.7,
					{ round = 0.3, steps = 1, colour = if side < 0 then BLUE else Ink.GOLD }
				):Turn(0, 0, side * -9),
				side * 0.95,
				0,
				0
			)
		end
		peg:Add(
			Shape.tube({ { -1.5, 2.7, 0 }, { 1.5, 2.7, 0 } }, 0.42, { sides = 5, colour = STONE }),
			0,
			0,
			0.6
		)
		return toon(make, peg, 6, 0.14)
	end,
	["toon/wash_drain"] = function(make)
		local Shape = make.Shape
		local drain = Shape.lathe({ { 3.1, -0.6 }, { 3.2, 0.7 }, { 4.5, 0.6 }, { 4.8, -0.6 } }, {
			sides = 14,
			open = true,
			colour = STONE,
		})
		drain:Add(Shape.lathe({ { 0, 0.12 }, { 3.2, 0.12 } }, { sides = 12, colour = Ink.INK }))
		local lid = Shape.lathe({ { 0, 0.5 }, { 3.4, 0.45 }, { 3.6, 0 } }, { sides = 12, colour = 0x8D88B0 })
		for i = -1, 1 do
			lid:Add(Shape.box(Vector3.new(4 - math.abs(i), 0.2, 0.7), { colour = Ink.INK }), 0, 0.52, i * 1.5)
		end
		drain:Add(lid:Turn(0, 0, 13), 5.6, 0.9, 1.2)
		return toon(make, drain, 8, 0.14)
	end,
}
