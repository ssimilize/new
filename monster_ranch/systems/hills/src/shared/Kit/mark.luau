--[[
	The ten hearts of a land as toys: they hang from the ten threads round the cord (client/Cord) like the mobile over a cradle, in the order of
	Cords.KINDS. Dark = nobody at the cord has this heart yet (the client tints it). The origin is the upper end of its string; the toy hangs
	under it, down to y = -18; front +z, and it is worth looking at from behind as well.
]]
local Cords = require(script.Parent.Parent.Cords)
local Skin = require(script.Parent.Parent.Skin)

type Any = any

local look, line, tidy = Skin.look, Skin.line, Skin.tidy
local HUES =
	{ 0xFF4A5C, 0xFF8328, 0xFFC21F, 0xB9E34B, 0x4FD07A, 0x35CDF2, 0x4A84FF, 0x8757F2, 0xD65BFF, 0xFF6DB4 }
local INK, GOLD, CREAM = 0x3E2A50, 0xFFC93B, 0xFFF3E0

local function egg(Shape: Any, x: number, y: number, z: number, colour: number, level: number?): Any
	return Shape.ball(Vector3.new(x, y, z), level or 2):Paint(colour):Soft(180)
end

local function smile(Shape: Any, out: Any, y: number, z: number, wide: number)
	for _, side in { -1, 1 } do
		local curve =
			{ { -wide, y, side * (z - 0.1) }, { 0, y - wide * 0.7, side * z }, { wide, y, side * (z - 0.1) } }
		out:Add(line(Shape, curve, wide * 0.3, INK, 5))
	end
end

-- Its eyes look out on both sides: it turns.
local function eyes(Shape: Any, out: Any, x: number, y: number, z: number, size: number)
	look(Shape, out, x, y, z, size)
	local back = Shape.new()
	look(Shape, back, x, y, z, size)
	out:Add(back:Turn(0, 180, 0))
end

local TOYS: { [string]: (Any, Any, number) -> () } = {
	-- What the Baron did is put right: his hat, and it is glad to be rid of him.
	baron = function(Shape, out)
		out:Add(Shape.lathe({
			{ 0, 4.6 },
			{ 2.9, 4.5 },
			{ 3.2, 4 },
			{ 2.6, -0.6 },
			{ 4.9, -0.7 },
			{ 5.2, -1.2 },
			{ 4.8, -1.6 },
			{ 0, -1.7 },
		}, { sides = 18, smooth = 1, colour = 0x4A3A78, soft = 180 }))
		out:Add(Shape.lathe({ { 2.75, 1.1 }, { 3.05, 0.9 }, { 2.95, -0.4 }, { 2.6, -0.5 } }, {
			sides = 18,
			open = true,
			colour = 0xFF5C78,
			soft = 180,
		}))
		for _, side in { -1, 1 } do -- under it his moustache
			out:Add(Shape.tube({
				{ 0, -2.7, 0 },
				{ side * 1.6, -3.5, 0 },
				{ side * 3.2, -3, 0 },
				{ side * 3.9, -1.9, 0 },
			}, function(u: number): number
				return 0.75 * (1 - u) + 0.14
			end, { sides = 6, smooth = 2, colour = 0x7A4A2C, soft = 180 }))
		end
	end,
	-- Three things of the wrong size: the mouse is the largest.
	wrong = function(Shape, out)
		for i, r in { 3.4, 2.1, 1.2 } do
			local x, y = ({ -1.6, 2.6, 4.4 })[i], ({ 0, -1.7, 1.4 })[i]
			local colour = ({ 0xBFC6D9, 0xFF9A4A, 0x7ED957 })[i]
			local one = egg(Shape, r * 2, r * 1.9, r * 1.9, colour, i == 1 and 3 or 2)
			for _, side in { -1, 1 } do
				one:Add(egg(Shape, r * 1.05, r * 1.05, r * 0.4, colour), side * r * 0.8, r * 0.85, 0)
				one:Add(egg(Shape, r * 0.65, r * 0.65, r * 0.5, 0xFFB3C6), side * r * 0.8, r * 0.85, 0)
			end
			if i < 3 then
				eyes(Shape, one, r * 0.36, r * 0.1, r * 0.92, r * 0.22)
			end
			out:Add(one, x, y, 0)
		end
	end,
	champion = function(Shape, out)
		out:Add(
			Shape.lathe(
				{ { 3.5, -2.6 }, { 3.9, -2.4 }, { 3.9, -0.9 }, { 3.6, -0.7 }, { 3.2, -0.9 }, { 3.2, -2.4 } },
				{
					sides = 20,
					open = true,
					colour = GOLD,
					soft = 180,
				}
			)
		)
		for i = 0, 6 do
			local a = i / 7 * 2 * math.pi
			local x, z = math.cos(a), math.sin(a)
			out:Add(
				Shape.tube(
					{ { x * 3.6, -1.2, z * 3.6 }, { x * 4, 0.9, z * 4 }, { x * 4.3, 3, z * 4.3 } },
					function(u: number): number
						return 1.15 * (1 - u) + 0.2
					end,
					{ sides = 6, colour = GOLD, soft = 180 }
				)
			)
			out:Add(egg(Shape, 1.3, 1.3, 1.3, HUES[i + 1], 1), x * 4.4, 3.4, z * 4.4)
			out:Add(
				egg(Shape, 0.9, 0.9, 0.5, HUES[(i + 4) % 7 + 1], 1):Turn(0, 90 - math.deg(a), 0),
				x * 3.9,
				-1.7,
				z * 3.9
			)
		end
		out:Add(egg(Shape, 6, 4.6, 6, 0xE0486B), 0, 0, 0)
	end,
	-- A friend of each family: a paw.
	family = function(Shape, out)
		out:Add(egg(Shape, 6.4, 5.2, 3, 0x9FDB4A, 3), 0, -1.2, 0)
		for _, side in { -1, 1 } do
			out:Add(egg(Shape, 3.6, 2.8, 1.2, 0xFF9DB8), 0, -1.4, side * 1.15)
			for i = 0, 3 do
				local a = math.rad(-51 + i * 34)
				out:Add(
					egg(Shape, 1.3, 1.5, 0.9, 0xFF9DB8, 1),
					math.sin(a) * 4,
					math.cos(a) * 4 - 0.9,
					side * 0.8
				)
			end
		end
		for i = 0, 3 do
			local a = math.rad(-51 + i * 34)
			out:Add(egg(Shape, 2.4, 2.8, 2, 0x9FDB4A), math.sin(a) * 4, math.cos(a) * 4 - 0.9, 0)
		end
	end,
	-- A mouse hole, and somebody is at home.
	hole = function(Shape, out)
		out:Add(egg(Shape, 8, 8, 3.4, 0x57C06B, 3), 0, 0, 0)
		for _, side in { -1, 1 } do
			out:Add(egg(Shape, 4.8, 5.4, 1.2, 0x2D4A3A), 0, -0.6, side * 1.35)
			for _, eye in { -1, 1 } do
				out:Add(egg(Shape, 1.1, 1.4, 0.5, CREAM, 1), eye * 0.85, 0.1, side * 1.9)
				out:Add(egg(Shape, 0.5, 0.7, 0.3, INK, 1), eye * 0.8, 0, side * 2.15)
			end
			for i = 0, 4 do -- stones round its door
				local a = math.rad(-72 + i * 36)
				out:Add(
					egg(Shape, 1.4, 1.2, 1, 0xE6D9BC, 1),
					math.sin(a) * 2.9,
					math.cos(a) * 3.1 - 0.4,
					side * 1.45
				)
			end
		end
	end,
	-- A Hill that sleeps, with a flower on it.
	hill = function(Shape, out)
		out:Add(egg(Shape, 9, 7.4, 6, 0x5CC9A0, 3), 0, -0.6, 0)
		out:Add(egg(Shape, 9.6, 1.6, 6.8, 0x4FAE57), 0, -3.4, 0)
		for _, side in { -1, 1 } do
			out:Add(egg(Shape, 2.4, 3, 1.4, 0x5CC9A0):Turn(0, 0, side * -18), side * 2.6, 2.9, 0)
			for _, eye in { -1, 1 } do
				local x = eye * 1.5
				local lid = {
					{ x - 0.8, -0.2, side * 2.95 },
					{ x, -0.7, side * 3.05 },
					{ x + 0.8, -0.2, side * 2.95 },
				}
				out:Add(line(Shape, lid, 0.22, INK, 5))
				out:Add(egg(Shape, 1.3, 0.7, 0.3, 0xFF9DB8, 1), eye * 2.6, -1.4, side * 2.6)
			end
		end
		smile(Shape, out, -1.3, 3.05, 0.5)
		for i = 0, 4 do
			local a = i / 5 * 2 * math.pi
			out:Add(egg(Shape, 1.1, 0.5, 1.1, 0xFFD6EA, 1), math.cos(a) * 0.8, 3.4, math.sin(a) * 0.8)
		end
		out:Add(egg(Shape, 0.9, 0.7, 0.9, GOLD, 1), 0, 3.6, 0)
	end,
	-- The game that only this land has: a ball that is glad.
	game = function(Shape, out)
		local ball = Shape.ball(7.6, 4):Soft(180)
		ball:Paint(function(x: number, y: number, z: number)
			local turn = math.floor((math.atan2(z, x) / (2 * math.pi) * 6 + 6.25) % 6)
			return if math.abs(y) > 3.2 then GOLD elseif turn % 2 == 0 then 0x4A84FF else CREAM
		end)
		out:Add(ball)
		eyes(Shape, out, 1.1, 0.5, 3.65, 0.75)
		smile(Shape, out, -0.8, 3.8, 0.6)
	end,
	-- The picture on which one sees what the whole land is: a frame with a hill, a sun and a tail.
	shape = function(Shape, out)
		out:Add(Shape.box(Vector3.new(9.4, 7.4, 0.9)):Paint(0xBFE9FF))
		for _, side in { -1, 1 } do
			out:Add(
				Shape.tube(
					{ { -4.8, side * 3.8, 0 }, { 4.8, side * 3.8, 0 } },
					0.75,
					{ sides = 7, colour = GOLD, soft = 180 }
				)
			)
			out:Add(
				Shape.tube(
					{ { side * 4.8, -3.8, 0 }, { side * 4.8, 3.8, 0 } },
					0.75,
					{ sides = 7, colour = GOLD, soft = 180 }
				)
			)
			for _, end_ in { -1, 1 } do
				out:Add(egg(Shape, 2.1, 2.1, 2.1, 0x8757F2), side * 4.8, end_ * 3.8, 0)
			end
			out:Add(egg(Shape, 6, 3.4, 1.4, 0xFF9A4A), -0.6, -1.7, side * 0.4) -- it lies there and sleeps
			out:Add(egg(Shape, 2.6, 2.4, 1.6, 0xFF9A4A), 2.4, -0.9, side * 0.5)
			out:Add(egg(Shape, 0.8, 1.2, 0.6, 0xFF9A4A, 1), 1.8, 0.4, side * 0.6)
			out:Add(egg(Shape, 0.8, 1.2, 0.6, 0xFF9A4A, 1), 3, 0.4, side * 0.6)
			out:Add(
				line(
					Shape,
					{ { -3, -1.6, side * 0.8 }, { -3.7, -0.3, side * 0.8 }, { -2.8, 0.5, side * 0.8 } },
					0.3,
					0xFF9A4A,
					5
				)
			)
			out:Add(egg(Shape, 1.9, 1.9, 0.6, 0xFFE27A), -2, 2, side * 0.45)
		end
	end,
	-- Won here under a great weather.
	rain = function(Shape, out)
		for _, one in { { 0, 1.2, 5.4 }, { -2.9, 0.2, 4 }, { 2.9, 0.1, 4.2 }, { 1.4, 2.5, 3.4 } } do
			out:Add(egg(Shape, one[3], one[3] * 0.86, one[3] * 0.86, 0xF4F0FF), one[1], one[2], 0)
		end
		eyes(Shape, out, 0.95, 1, 2.3, 0.6)
		smile(Shape, out, 0, 2.4, 0.5)
		for i, drop in { { -2.8, -3 }, { -0.9, -4 }, { 1, -3.1 }, { 2.9, -4.2 } } do
			out:Add(
				Shape.lathe({ { 0, 1.4 }, { 0.55, 0 }, { 0.5, -0.6 }, { 0, -0.9 } }, {
					sides = 8,
					smooth = 1,
					colour = HUES[({ 1, 3, 6, 9 })[i]],
					soft = 180,
				}),
				drop[1],
				drop[2],
				0
			)
		end
	end,
	-- The moon in its night cap.
	dream = function(Shape, out)
		local points = {}
		for i = 0, 8 do
			local a = math.rad(62 + i * 29.5)
			points[i + 1] = { math.cos(a) * 3.1, math.sin(a) * 3.1 - 0.4, 0 }
		end
		out:Add(Shape.tube(points, function(u: number): number
			return 0.25 + 1.55 * math.sin(math.clamp(u, 0, 1) * math.pi)
		end, { sides = 9, smooth = 1, colour = 0xFFE58A, soft = 180 }))
		for _, side in { -1, 1 } do
			out:Add(
				line(
					Shape,
					{ { -3.4, 0.6, side * 1.7 }, { -2.8, 0.2, side * 1.8 }, { -2.1, 0.5, side * 1.65 } },
					0.2,
					INK,
					5
				)
			)
			out:Add(egg(Shape, 0.9, 0.6, 0.4, 0xFF9DB8, 1), -2.7, -0.9, side * 1.65)
		end
		out:Add(
			Shape.lathe(
				{ { 0, 3.8 }, { 0.9, 2 }, { 1.8, 0 }, { 0, -0.1 } },
				{ sides = 12, colour = 0xFF6DB4, soft = 180 }
			):Turn(0, 0, 24),
			-0.4,
			2.8,
			0
		)
		out:Add(egg(Shape, 4, 0.9, 4, CREAM):Turn(0, 0, 24), -0.4, 2.7, 0)
		out:Add(egg(Shape, 1.5, 1.5, 1.5, CREAM), -2.1, 6.4, 0)
		for i, star in { { 2.4, 1.2 }, { 3.6, -1 } } do
			for n = 0, 2 do
				out:Add(
					egg(Shape, 2 - i * 0.3, 0.55, 0.5, 0x9CE8FF, 1):Turn(0, 0, n * 60),
					star[1],
					star[2],
					0
				)
			end
		end
	end,
}

local GROW = 1.35 -- as large as a cottage: she reads it from the ground

local function mark(n: number, kind: string)
	return function(make: Any): Any
		local Shape = make.Shape
		local toy, out = Shape.new(), Shape.new()
		TOYS[kind](Shape, toy, HUES[n])
		out:Add(
			Shape.tube({ { 0, 0.4, 0 }, { 0, -4, 0 } }, 0.28, { sides = 5, colour = HUES[n], soft = 180 })
		)
		for _, side in { -1, 1 } do -- the heart it stands for
			out:Add(egg(Shape, 1.9, 1.9, 1.3, HUES[n]), side * 0.72, -2.1, 0)
			out:Add(egg(Shape, 1.4, 2.5, 1.2, HUES[n]):Turn(0, 0, side * -38), side * 0.42, -2.8, 0)
		end
		out:Add(toy, 0, -8.2, 0)
		return { make.Craft.piece(tidy(out):Scale(GROW), "SmoothPlastic", { reflectance = 0.04 }) }
	end
end

-- What they hang from: a hoop with a ribbon round it, on four strings from the knot. The origin is its middle, the knot 24 over it.
local function hoop(make: Any): Any
	local Shape = make.Shape
	local out, ring, ribbon = Shape.new(), {}, {}
	for i = 0, 40 do
		local a = i / 40 * 2 * math.pi
		ring[i + 1] = { math.cos(a) * Cords.HOOP, 0, math.sin(a) * Cords.HOOP }
	end
	for i = 0, 120 do
		local a, b = i / 120 * 2 * math.pi, i / 120 * 2 * math.pi * 20
		local r = Cords.HOOP + math.cos(b) * 1.15
		ribbon[i + 1] = { math.cos(a) * r, math.sin(b) * 1.15, math.sin(a) * r }
	end
	out:Add(Shape.tube(ring, 1, { sides = 6, smooth = 1, cap = "none", colour = CREAM, soft = 180 }))
	out:Add(Shape.tube(ribbon, 0.42, { sides = 4, smooth = 1, cap = "none", colour = 0xFF7DAE, soft = 180 }))
	for i = 0, 3 do
		local a = (i + 0.5) / 4 * 2 * math.pi
		local x, z = math.cos(a) * Cords.HOOP, math.sin(a) * Cords.HOOP
		out:Add(
			Shape.tube(
				{ { x, 0, z }, { x * 0.1, 24, z * 0.1 } },
				0.4,
				{ sides = 4, colour = CREAM, soft = 180 }
			)
		)
		out:Add(egg(Shape, 3.6, 3.6, 3.6, GOLD), x, 0.6, z)
	end
	return { make.Craft.piece(out, "SmoothPlastic") }
end

local kit: { [string]: any } = { ["cord/hoop"] = hoop }
for n, kind in Cords.KINDS do
	kit["cord/mark_" .. n] = mark(n, kind)
end
return kit
