-- What the press makes (content/Works): the medal, the dominoes, the giant spring and the bridge, and the two stones the laid bridge
-- is put together from. As in first.luau: things for the hand 2 to 3 studs high, great ones 8; all look to +z and stand on 0.
local Bits = require(game:GetService("ReplicatedStorage").Systems.Decor.Bits)

local V = Vector3.new
local GOLD, BARK, CREAM, INK = Bits.GOLD, Bits.BARK, Bits.CREAM, Bits.INK
local RED, BLUE, GREEN, PINK, WHITE = 0xFF5A5F, 0x3FB4FF, 0x74DB4C, 0xFF9FD0, 0xFFFFFF
local CORAL, WOOD = 0xFF7A6B, 0xE89A5C -- the brick of systems/chain: what the dominoes turn into
local STONE, PALE, DARK = 0xC9B8E8, 0xE4D8F7, 0xA693CF -- warm lilac stone: seen against grass and water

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
	return Shape.ball(V(x, y, z), detail or 2):Soft(180):Paint(colour)
end

local function great(make)
	return { landmark = true, make = make }
end

local function circle(radius: number, count: number): { { number } }
	local points = {}
	for i = 1, count do
		local a = (i - 1) / count * 2 * math.pi
		points[i] = { math.cos(a) * radius, math.sin(a) * radius }
	end
	return points
end

-- A paw print lying flat, its toes toward -z: one pad and four beans.
local function paw(Shape, into, size: number, x: number, y: number, z: number, colour: any)
	into:Add(ball(Shape, size, size * 0.18, size * 0.8, colour, 1), x, y, z + size * 0.22)
	for i, at in { { -0.55, -0.15 }, { -0.2, -0.45 }, { 0.2, -0.45 }, { 0.55, -0.15 } } do
		into:Add(
			ball(Shape, size * 0.3, size * 0.16, size * 0.36, colour, 1),
			x + at[1] * size,
			y,
			z + at[2] * size - (if i == 2 or i == 3 then size * 0.08 else 0)
		)
	end
end

local function star(radius: number): { { number } }
	local points = {}
	for i = 0, 9 do
		local a = i / 10 * 2 * math.pi + math.pi / 2
		local r = if i % 2 == 0 then radius else radius * 0.5
		points[i + 1] = { math.cos(a) * r, math.sin(a) * r }
	end
	return points
end

local function lamp(Shape, into, x: number, z: number, from: number)
	into:Add(
		Shape.tube({ { 0, 0, 0 }, { 0, 1.5, 0 } }, 0.16, { sides = 6, cap = "round", colour = BARK }),
		x,
		from,
		z
	)
	into:Add(ball(Shape, 0.85, 0.95, 0.85, 0xFFE066, 1), x, from + 1.9, z)
	into:Add(ball(Shape, 0.6, 0.28, 0.6, RED, 1), x, from + 2.42, z)
end

return {
	-- A golden frame on a ribbon, and in it a whole day: sky, hill, sun and the one who was there.
	["toon/made_medal"] = function(make)
		local Shape = make.Shape
		local medal = Shape.new()
		for _, side in { -1, 1 } do
			local ribbon = Shape.slab(
				{ { -0.3, 0 }, { 0.26, 0 }, { 0.78, 1.1 }, { 0.2, 1.1 } },
				0.14,
				{ colour = if side < 0 then RED else BLUE }
			)
			if side < 0 then
				ribbon:Turn(0, 180, 0)
			end
			medal:Add(ribbon, side * 0.02, 1.72, if side < 0 then -0.04 else 0.04)
		end
		medal:Add(ball(Shape, 0.42, 0.42, 0.3, GOLD, 1), 0, 1.78, 0.02)
		medal:Add(Shape.slab(circle(0.9, 16), 0.34, { round = 0.12, steps = 1, colour = GOLD }), 0, 0.98, 0)
		Bits.around(10, function(a)
			medal:Add(ball(Shape, 0.36, 0.36, 0.3, GOLD, 1), math.cos(a) * 0.9, 0.98 + math.sin(a) * 0.9, 0)
		end, math.pi / 2)
		local picture = Shape.new()
		picture:Add(Bits.disc(Shape, 1.44, 1.44, 0x9FE4FF, 18), 0, 0.98, 0.19)
		picture:Add(Bits.disc(Shape, 0.34, 0.34, 0xFFC53A, 10), 0.34, 1.34, 0.21)
		picture:Add(
			Shape.slab({
				{ -0.66, -0.3 },
				{ -0.3, 0.06 },
				{ 0.1, 0.14 },
				{ 0.66, -0.26 },
				{ 0.36, -0.6 },
				{ -0.36, -0.6 },
			}, 0.05, { colour = GREEN }),
			0,
			0.98,
			0.22
		)
		picture:Add(ball(Shape, 0.5, 0.46, 0.12, PINK, 1), -0.14, 0.98, 0.26)
		for _, side in { -1, 1 } do
			picture:Add(
				ball(Shape, 0.16, 0.24, 0.08, PINK, 1):Turn(0, 0, side * -22),
				-0.14 + side * 0.17,
				1.22,
				0.26
			)
			picture:Add(ball(Shape, 0.07, 0.1, 0.04, INK, 1):Minor(), -0.14 + side * 0.09, 1.01, 0.33)
		end
		return toon(make, medal, picture, 2, 0.07)
	end,

	-- Three of the sleepy bricks, going over one after another; the first one has just woken up.
	["toon/made_dominoes"] = function(make)
		local Shape = make.Shape
		local bricks, faces = Shape.new(), Shape.new()
		for index, row in { { -1.35, 0, CORAL }, { -0.05, 13, 0x49C6FF }, { 1.3, 30, 0xFFC93A } } do
			local x, lean, colour = row[1], row[2], row[3]
			local brick = Shape.box(V(0.92, 1.9, 0.56), { round = 0.12, steps = 1, colour = colour })
				:Move(0, 1.1, 0)
			for _, y in { 0.17, 2.03 } do
				brick:Add(Shape.box(V(1, 0.34, 0.64), { colour = WOOD }), 0, y, 0)
			end
			local face = Shape.new()
			for _, side in { -1, 1 } do
				if index == 3 then
					face:Add(Bits.eye(Shape, 0.34, { look = { 0.2, 0 } }), side * 0.19, 1.4, 0.3)
				else
					face:Add(
						Bits.line(Shape, { { -0.13, 0.03 }, { 0, -0.06 }, { 0.13, 0.03 } }, 0.05),
						side * 0.2,
						1.36,
						0.3
					)
				end
				face:Add(Bits.disc(Shape, 0.2, 0.13, Bits.CHEEK, 8), side * 0.29, 1.1, 0.29)
			end
			face:Add(Bits.disc(Shape, 0.14, if index == 3 then 0.2 else 0.1, INK, 8), 0, 1.04, 0.3)
			-- It goes over about its right foot.
			brick:Move(-0.46, 0, 0):Turn(0, 0, -lean):Move(x + 0.46, 0, 0)
			face:Move(-0.46, 0, 0):Turn(0, 0, -lean):Move(x + 0.46, 0, 0)
			bricks:Add(brick)
			faces:Add(face)
		end
		return toon(make, bricks, faces, 2, 0.07)
	end,

	-- A coil as thick as a tree trunk, red and blue round by round, and on it a cushion with a gold star to land on.
	["toon/made_spring"] = great(function(make)
		local Shape = make.Shape
		local spring = Shape.lathe(
			{ { 0, 0 }, { 3.4, 0 }, { 3.55, 0.35 }, { 3.25, 0.8 }, { 0, 0.8 } },
			{ sides = 14, colour = 0xC98A4B }
		)
		-- One tube for each half round, so that the colours need no cutting.
		for half = 0, 5 do
			local points = {}
			for i = 0, 6 do
				local n = half * 6 + i
				local a = n / 12 * 2 * math.pi
				points[i + 1] = { math.cos(a) * 2.3, 1.2 + n / 36 * 4.5, math.sin(a) * 2.3 }
			end
			spring:Add(Shape.tube(points, 0.55, {
				sides = 6,
				cap = if half == 0 or half == 5 then "round" else nil,
				colour = if half % 2 == 0 then BLUE else RED,
			}))
		end
		spring:Add(
			Shape.lathe({
				{ 0, -0.55 },
				{ 2.9, -0.55 },
				{ 3.55, 0 },
				{ 3.25, 0.62 },
				{ 2, 0.95 },
				{ 0, 1.05 },
			}, { sides = 16, colour = 0xFF6FA8 }),
			0,
			6.4,
			0
		)
		local small = Shape.new()
		small:Add(Shape.slab(star(1.35), 0.3, { colour = GOLD }):Turn(-90, 0, 0), 0, 7.45, 0)
		Bits.around(7, function(a)
			small:Add(ball(Shape, 0.7, 0.22, 0.7, WHITE, 1), math.cos(a) * 2.35, 7.22, math.sin(a) * 2.35)
		end, math.pi / 14)
		Bits.around(6, function(a)
			small:Add(ball(Shape, 0.42, 0.3, 0.42, GOLD, 1), math.cos(a) * 3.15, 0.84, math.sin(a) * 3.15)
		end)
		return toon(make, spring, small, 6, 0.15)
	end),

	-- A humpback of lilac stone over a puddle of sky, two lamps, and on the middle stone her paw in gold.
	["toon/made_bridge"] = great(function(make)
		local Shape = make.Shape
		local bridge = Shape.new()
		local function top(x: number): number
			return 1.5 + 3.3 * math.max(0, 1 - (x / 6) ^ 2)
		end
		-- The deck, stone by stone along the hump.
		for i = -4, 4 do
			local x = i * 1.4
			local slope = math.deg(math.atan2(top(x + 0.55) - top(x - 0.55), 1.1))
			bridge:Add(
				Shape.box(
					V(1.5, 0.85, 4.2),
					{ round = 0.2, steps = 1, colour = if i % 2 == 0 then STONE else PALE }
				)
					:Turn(0, 0, slope),
				x,
				top(x) - 0.4,
				0
			)
		end
		-- The arch under it: wedges in a half round.
		for i = 0, 6 do
			local a = math.pi * (0.14 + 0.72 * i / 6)
			bridge:Add(
				Shape.box(V(1.5, 1.05, 3.7), { colour = if i % 2 == 0 then DARK else STONE })
					:Turn(0, 0, math.deg(a) - 90),
				math.cos(a) * 3.75,
				math.sin(a) * 3.3,
				0
			)
		end
		for _, side in { -1, 1 } do
			bridge:Add(
				Shape.box(V(2.2, 1.9, 4.6), { round = 0.35, steps = 1, colour = DARK }),
				side * 5.4,
				1,
				0
			)
			-- The rail, on both edges.
			local rail = {}
			for i = 0, 8 do
				local x = -5.9 + i * 1.475
				rail[i + 1] = { x, top(x) + 1.05, side * 1.85 }
			end
			bridge:Add(Shape.tube(rail, 0.24, { sides = 6, smooth = 0, cap = "round", colour = CORAL }))
			for i = -1, 1 do
				local x = i * 2.9
				bridge:Add(
					Shape.tube({ { x, top(x), side * 1.85 }, { x, top(x) + 1.05, side * 1.85 } }, 0.2, {
						sides = 5,
						colour = CREAM,
					})
				)
			end
			lamp(Shape, bridge, side * 5.9, 1.9, 1.7)
		end
		local small = Shape.new()
		-- The middle stone, on the front: larger than the others, with the paw.
		small:Add(Shape.box(V(1.9, 1.7, 0.4), { round = 0.18, steps = 1, colour = CREAM }), 0, 3.75, 2.15)
		local print = Shape.new()
		paw(Shape, print, 1.05, 0, 0, 0, GOLD)
		small:Add(print:Turn(90, 0, 0), 0, 3.75, 2.42)
		small:Add(ball(Shape, 7.6, 0.24, 6.2, 0x6FD0FF, 1), 0, 0.14, 0)
		for _, side in { -1, 1 } do
			small:Add(ball(Shape, 0.9, 0.7, 0.9, 0x4FBF45, 1), side * 4.6, 0.4, 3)
			small:Add(ball(Shape, 0.55, 0.42, 0.55, PINK, 1), side * 3.7, 0.45, 3.2)
		end
		return toon(make, bridge, small, 6, 0.15)
	end),

	-- One length of the laid bridge: 14 wide, 10 long, one walks on it at 1.4; low walls that no monster notices.
	["toon/made_bridge_span"] = function(make)
		local Shape = make.Shape
		local span = Shape.box(V(14, 1.4, 10.4), { round = 0.3, steps = 1, colour = STONE }):Move(0, 0.7, 0)
		span:Split(function(x, _, z)
			return math.sin(x * 1.35) * math.sin(z * 1.21) - 0.12
		end, PALE)
		for _, side in { -1, 1 } do
			span:Add(
				Shape.box(V(1, 1.3, 10.4), { round = 0.3, steps = 1, colour = DARK }),
				side * 6.5,
				1.9,
				0
			)
			span:Add(ball(Shape, 1.3, 1.1, 1.3, CORAL, 1), side * 6.5, 2.9, 0)
		end
		return toon(make, span, nil, 6, 0.14)
	end,

	-- The middle length: her paw in gold, as large as a step.
	["toon/made_bridge_paw"] = function(make)
		local Shape = make.Shape
		local span = Shape.box(V(14, 1.4, 10.4), { round = 0.3, steps = 1, colour = PALE }):Move(0, 0.7, 0)
		for _, side in { -1, 1 } do
			span:Add(
				Shape.box(V(1, 1.3, 10.4), { round = 0.3, steps = 1, colour = DARK }),
				side * 6.5,
				1.9,
				0
			)
			lamp(Shape, span, side * 6.5, 0, 2.4)
		end
		local print = Shape.new()
		print:Add(ball(Shape, 8, 0.2, 8, CREAM, 2), 0, 1.4, 0)
		paw(Shape, print, 4.4, 0, 1.55, 0, GOLD)
		return toon(make, span, print, 6, 0.14)
	end,
}
