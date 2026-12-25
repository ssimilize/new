--[[
	Lamplight's Hollow (shared/Lamps has its numbers): inside a lampshade of green glass he has put up ninety small night lights, and nine large ones
	from the nine lands. Walls, floor, the hundred and the stars are made in the frame of the cave: +z is the way out, the floor at 0. Everything
	else stands on y = 0, front +z. What can go on and off is the Neon piece of each (client/Inside: shine).
]]
local Lamps = require(script.Parent.Parent.Lamps)
local Skin = require(script.Parent.Parent.Skin)

type Any = any

local big, line, tidy, look = Skin.big, Skin.line, Skin.tidy, Skin.look
local TAU = 2 * math.pi
local WALL, TOP = Lamps.WALL + 1.4, 46
local INK, WHITE = 0x3E2A50, 0xFFFCF4
local GOLD, WOOD, RED = 0xF6B73C, 0xB9703C, 0xFF5C6E
local GLOWS = { 0xFFD45E, 0xFF8FB0, 0x7FE8FF, 0xB4F07A, 0xFFA85C, 0xC7A6FF }

local function both(make: Any, out: Any, glow: Any, more: Any?): Any
	return {
		make.Craft.piece(out, "SmoothPlastic", more or { reflectance = 0.04 }),
		make.Craft.piece(glow, "Neon"),
	}
end

local function smile(Shape: Any, out: Any, y: number, z: number, wide: number, x: number?)
	local mid = x or 0
	out:Add(
		line(
			Shape,
			{ { mid - wide, y, z - 0.06 }, { mid, y - wide * 0.8, z }, { mid + wide, y, z - 0.06 } },
			wide * 0.28,
			INK,
			5
		)
	)
end

-- ─── The room ─────────────────────────────────────────

local function round(up: number): (number, number)
	local a = up * math.pi / 2
	return WALL * math.cos(a) ^ 0.45, -1.5 + (TOP + 1.5) * math.sin(a) ^ 0.95
end

-- The heights of the three shelves, and how far in they stand there.
local SHELF = { 13, 20.5, 28 }
local function inner(y: number): number
	for i = 0, 200 do
		local far, high = round(i / 200)
		if high >= y then
			return far
		end
	end
	return WALL
end

local function walls(make: Any): Any
	local Shape = make.Shape
	local mix = Shape.Colour.mix
	local out = Shape.new()
	local ROUND, ROWS = 64, 13
	local rows = {}
	for i = 0, ROWS do
		rows[i] = {}
		local far, y = round(i / ROWS)
		for n = 0, ROUND - 1 do
			local a = n / ROUND * TAU
			-- Pleats, as a lampshade has them.
			local r = math.max(0.05, far - (if n % 2 == 0 then 1.1 * math.min(1, far / 30) else 0))
			rows[i][n] = out:Vertex(math.cos(a) * r, y, math.sin(a) * r)
		end
	end
	for i = 0, ROWS - 1 do
		local tone = mix(0x6E54D6, 0x271F6E, math.clamp((i + 0.5) / ROWS * 1.15, 0, 1))
		for n = 0, ROUND - 1 do
			local m = (n + 1) % ROUND
			out:Quad(
				rows[i][n],
				rows[i][m],
				rows[i + 1][m],
				rows[i + 1][n],
				if n % 2 == 0 then tone else mix(tone, 0xC06AE0, 0.14),
				-1,
				0
			)
		end
	end
	out:Add(
		Shape.lathe(
			{ { WALL - 1.2, 0 }, { WALL - 2, 0.6 }, { WALL - 2, 2.6 }, { WALL - 0.8, 3 } },
			{ sides = 48, open = true, colour = GOLD, soft = 180 }
		):Flip()
	)
	for _, y in SHELF do
		local far = inner(y) - 1
		out:Add(Shape.lathe({
			{ far + 1.6, y },
			{ far - 2.4, y },
			{ far - 2.6, y - 0.5 },
			{ far - 2.2, y - 0.9 },
			{ far + 1.6, y - 1.4 },
		}, { sides = 48, open = true, colour = WOOD, soft = 60 }):Flip())
	end
	out:Add(Shape.ball(2, 1):Paint(0x6E54D6), 0, 50, 0)
	return { make.Craft.piece(tidy(out):Calm(0.3), "SmoothPlastic", { tile = "plush" }) }
end

-- A round rug over dark boards: the moon in all its shapes goes round a sun that is asleep.
local function floor(make: Any): Any
	local Shape = make.Shape
	local out = Shape.new()
	local ROUND, RINGS = 64, 12
	local rows = {}
	for i = 0, RINGS do
		rows[i] = {}
		for n = 0, ROUND - 1 do
			local a, far = n / ROUND * TAU, math.max(0.05, i / RINGS * 59.4)
			rows[i][n] = out:Vertex(math.cos(a) * far, 0, math.sin(a) * far)
		end
	end
	for i = 0, RINGS - 1 do
		for n = 0, ROUND - 1 do
			local m = (n + 1) % ROUND
			local tone = if i >= 7
				then (if n % 4 < 2 then 0x8A5BD0 else 0x7A4EC2)
				elseif i == 6 then 0xFFC857
				else 0x3F57C9
			out:Quad(rows[i][n], rows[i][m], rows[i + 1][m], rows[i + 1][n], tone, -1, 0)
		end
	end
	-- The moon in all its shapes, sewn on.
	for i = 0, 7 do
		local a = (i + 0.5) / 8 * TAU
		local x, z = math.cos(a) * 22, math.sin(a) * 22
		local bite = ({ 0.55, 0.1, -0.4, -0.75, -1, -0.75, -0.4, 0.1 })[i + 1]
		local side = if i < 4 then 1 else -1
		local rim = {}
		for k = 0, 12 do
			local b = -math.pi / 2 + k / 12 * math.pi
			rim[k + 1] = { side * math.cos(b) * 3.8, math.sin(b) * 3.8 }
		end
		for k = 1, 11 do
			local b = math.pi / 2 - k / 12 * math.pi
			rim[#rim + 1] = { side * math.cos(b) * 3.8 * bite, math.sin(b) * 3.8 }
		end
		out:Add(
			Shape.slab(rim, 0.24, { colour = 0xFFE9A8 })
				:Turn(-90, math.deg(math.atan2(math.cos(a), math.sin(a))), 0),
			x,
			0,
			z
		)
	end
	out:Add(Shape.ball(Vector3.new(16, 0.16, 16), 3):Paint(0xFFB53C):Soft(180))
	out:Add(Shape.ball(Vector3.new(13, 0.24, 13), 3):Paint(0xFFD45E):Soft(180))
	for _, side in { -1, 1 } do
		out:Add(
			Shape.tube(
				{ { side * 3.6, 0.12, 0.4 }, { side * 2.4, 0.12, 1.3 }, { side * 1.2, 0.12, 0.4 } },
				0.24,
				{ sides = 5, smooth = 2, colour = INK }
			)
		)
	end
	out:Add(
		Shape.tube(
			{ { -0.9, 0.05, 2.6 }, { 0, 0.05, 3.2 }, { 0.9, 0.05, 2.6 } },
			0.22,
			{ sides = 5, smooth = 2, colour = INK }
		)
	)
	out:Add(Shape.ball(2, 1):Paint(0x7A4EC2), 0, -4, 0)
	return { make.Craft.piece(tidy(out):Calm(0.2), "SmoothPlastic", { tile = "plush" }) }
end

-- Ninety of them on three shelves, no two neighbours alike.
local function hundred(make: Any): Any
	local Shape = make.Shape
	local out, glow = Shape.new(), Shape.new()
	local FEET = { 0xFF8FA6, 0x5CC8E8, 0xFFF1D9, 0x8BD86A, 0xF6B73C }
	for s, y in SHELF do
		local far = inner(y) - 1.6
		for n = 0, 29 do
			local a = (n + s * 0.33) / 30 * TAU
			local kind = (n * 7 + s * 3) % 5
			local tone = GLOWS[(n * 5 + s) % #GLOWS + 1]
			local foot = Shape.lathe(
				{ { 0, 0.9 }, { 0.55, 0.8 }, { 0.8, 0 } },
				{ sides = 6, open = true, colour = FEET[(n + s) % 5 + 1], soft = 180 }
			)
			local bulb
			if kind == 0 then -- a bulb
				bulb = Shape.lathe(
					{ { 0, 3.6 }, { 0.95, 2.9 }, { 1.05, 2.1 }, { 0.4, 0.8 } },
					{ sides = 7, open = true, colour = tone, soft = 180 }
				)
			elseif kind == 1 then -- a candle
				bulb = Shape.lathe(
					{ { 0, 4 }, { 0.42, 3 }, { 0.2, 2.4 } },
					{ sides = 6, open = true, colour = 0xFFD45E, soft = 180 }
				)
				foot:Add(
					Shape.lathe(
						{ { 0, 2.6 }, { 0.6, 2.5 }, { 0.62, 0.6 } },
						{ sides = 7, open = true, colour = WHITE, soft = 60 }
					)
				)
			elseif kind == 2 then -- a star
				bulb = Shape.slab(Shape.Outline.star(5, 1.5, 0.72), 0.5, { colour = tone }):Move(0, 2.3, 0)
			elseif kind == 3 then -- a shade
				bulb = Shape.lathe(
					{ { 0.6, 3.6 }, { 1.45, 1.8 }, { 0, 2 } },
					{ sides = 8, open = true, colour = tone, soft = 40 }
				)
				foot:Add(Shape.lathe({ { 0.2, 2 }, { 0.2, 0.7 } }, { sides = 5, open = true, colour = GOLD }))
			else -- a moon on a stalk
				bulb = Shape.ball(2.1, 1):Paint(tone):Soft(180):Move(0, 2.4, 0)
			end
			local turn = math.deg(math.atan2(-math.cos(a), -math.sin(a)))
			out:Add(foot:Turn(0, turn, 0), math.cos(a) * far, y, math.sin(a) * far)
			glow:Add(bulb:Turn(0, turn, 0), math.cos(a) * far, y, math.sin(a) * far)
		end
	end
	return both(make, out, glow)
end

-- On the ceiling: stars that only the dark can show, and three pictures in them - a duck, a whale, a kitten.
local PICTURES = {
	{
		-16,
		-8,
		{
			{ -4, 0 },
			{ -2, -2.4 },
			{ 3, -2.4 },
			{ 5, 0.6 },
			{ 1.4, 0.4 },
			{ 0.6, 3.4 },
			{ -1.6, 4.4 },
			{ -3, 3 },
			{ -5, 2.6 },
			{ -2.8, 1.8 },
			{ -4, 0 },
		},
	},
	{
		15,
		-6,
		{
			{ -6, 0 },
			{ -3, 2.6 },
			{ 2, 2.4 },
			{ 5, 0.4 },
			{ 7.4, 2.8 },
			{ 6.6, -0.6 },
			{ 3, -2.2 },
			{ -3, -2.4 },
			{ -6, 0 },
		},
	},
	{
		0,
		15,
		{
			{ -3.4, -2 },
			{ -3.8, 4 },
			{ -1.6, 2.4 },
			{ 1.6, 2.4 },
			{ 3.8, 4 },
			{ 3.4, -2 },
			{ 0, -3.6 },
			{ -3.4, -2 },
		},
	},
}
local function stars(make: Any): Any
	local Shape = make.Shape
	local glow = Shape.new()
	local function up(x: number, z: number): number
		local far = math.sqrt(x * x + z * z)
		local low, high = 0, 1
		for _ = 1, 16 do
			local mid = (low + high) / 2
			if (round(mid)) > far then
				low = mid
			else
				high = mid
			end
		end
		return (select(2, round(low))) - 1
	end
	for i = 1, 46 do
		local a, far = i * 2.39996, 4 + 40 * math.sqrt(i / 46)
		local x, z = math.cos(a) * far, math.sin(a) * far
		local size = 0.7 + (i * 7 % 5) * 0.17
		glow:Add(
			Shape.slab(
				Shape.Outline.star(5, size, size * 0.45),
				0.2,
				{ colour = if i % 3 == 0 then 0xBFF7FF else 0xE9FF9C }
			):Turn(90, i * 40, 0),
			x,
			up(x, z),
			z
		)
	end
	for _, one in PICTURES do
		local points = {}
		for i, p in one[3] do
			local x, z = one[1] + p[1] * 1.25, one[2] + p[2] * 1.25
			points[i] = { x, up(x, z) - 0.3, z }
			glow:Add(Shape.ball(1.05, 1):Paint(0xFFFFFF), points[i][1], points[i][2], points[i][3])
		end
		glow:Add(Shape.tube(points, 0.13, { sides = 4, colour = 0x9CEBFF }))
	end
	return { make.Craft.piece(glow, "Neon") }
end

-- The cord from the ceiling; the star on it hangs at 0, 0, 0.
local function cord(make: Any): Any
	local Shape = make.Shape
	local out = Shape.tube({ { 0, 1.6, 0 }, { 0, 40, 0 } }, 0.22, { sides = 6, colour = 0xFFF1D9 })
	out:Add(Shape.ball(1.2, 2):Paint(GOLD):Soft(180), 0, 1.9, 0)
	out:Add(Shape.slab(Shape.Outline.star(5, 2.3, 1.2), 0.9, { colour = 0xFFD45E }):Soft(60))
	look(Shape, out, 0.55, 0.15, 0.5, 0.4)
	smile(Shape, out, -0.35, 0.56, 0.24)
	out:Add(
		Shape.tube(
			{ { 0, -1.4, 0 }, { 0.2, -2.6, 0 }, { -0.1, -3.6, 0 } },
			0.35,
			{ sides = 6, smooth = 2, colour = RED, soft = 180 }
		)
	)
	return { make.Craft.piece(out, "SmoothPlastic", { reflectance = 0.06 }) }
end

-- ─── Nine lights from nine lands ──────────────────────

-- Toon: a mushroom that has seen this coming.
local function toon(make: Any): Any
	local Shape = make.Shape
	local out = Shape.lathe(
		{ { 0, 6 }, { 1.5, 6 }, { 1.7, 3.6 }, { 2.3, 1 }, { 2, 0 }, { 0, 0 } },
		{ sides = 20, smooth = 2, colour = 0xFFF1D9, soft = 180 }
	)
	look(Shape, out, 0.8, 3.1, 1.84, 0.6)
	smile(Shape, out, 2.2, 2.08, 0.36)
	local glow = Shape.lathe(
		{ { 0, 9.6 }, { 2.4, 9 }, { 4.4, 7.2 }, { 4.9, 5.4 }, { 4.2, 5 }, { 0, 5.6 } },
		{ sides = 26, smooth = 2, colour = 0xFF5145, soft = 180 }
	)
	for i = 0, 5 do
		local a = i / 6 * TAU + 0.5
		out:Add(
			Shape.ball(Vector3.new(1.7, 1.7, 0.6), 2)
				:Paint(WHITE)
				:Soft(180)
				:Turn(-38, math.deg(math.atan2(math.cos(a), math.sin(a))), 0),
			math.cos(a) * 3.8,
			7.7,
			math.sin(a) * 3.8
		)
	end
	out:Add(Shape.ball(Vector3.new(2, 0.5, 2), 2):Paint(WHITE):Soft(180), 0, 9.6, 0)
	return both(make, out, glow)
end

-- Plush: a bear who holds the moon, because it has asked him to.
local function plush(make: Any): Any
	local Shape = make.Shape
	local BEAR, PALE = 0xD08A4E, 0xFFE3BD
	local out = Shape.puff(
		{ { 0, 2.6, 0, 2.5 }, { 0, 6.4, 0, 2.4 } },
		{ detail = 4, blend = 0.3, colour = BEAR }
	)
		:Soft(180)
	for _, side in { -1, 1 } do
		out:Add(Shape.ball(1.9, 2):Paint(BEAR):Soft(180), side * 1.8, 8.3, -0.1)
		out:Add(Shape.ball(Vector3.new(1.1, 1.1, 0.6), 2):Paint(PALE):Soft(180), side * 1.8, 8.3, 0.75)
		out:Add(
			Shape.tube(
				{ { side * 2, 4.2, 0.6 }, { side * 2.7, 3.4, 2.2 }, { side * 1.7, 2.8, 3.4 } },
				0.85,
				{ sides = 8, smooth = 2, colour = BEAR, soft = 180 }
			)
		)
		out:Add(Shape.ball(Vector3.new(2, 1.9, 2.8), 3):Paint(BEAR):Soft(180), side * 1.9, 0.9, 1.6)
		out:Add(Shape.ball(Vector3.new(1.2, 1.1, 0.4), 2):Paint(PALE):Soft(180), side * 1.9, 0.95, 2.95)
	end
	out:Add(Shape.ball(Vector3.new(2, 1.5, 1.3), 2):Paint(PALE):Soft(180), 0, 5.9, 2.1)
	out:Add(Shape.ball(Vector3.new(0.75, 0.5, 0.4), 2):Paint(INK):Soft(180), 0, 6.3, 2.7)
	look(Shape, out, 0.95, 7, 2.1, 0.5)
	local moon = {}
	for i = 0, 9 do
		local a = math.rad(60 + i / 9 * 240)
		moon[#moon + 1] = { math.cos(a) * 2.7, math.sin(a) * 2.7 }
	end
	for i = 0, 8 do
		local a = math.rad(290 - i / 8 * 220)
		moon[#moon + 1] = { 1.3 + math.cos(a) * 2.1, math.sin(a) * 2.1 }
	end
	return both(
		make,
		out,
		Shape.slab(moon, 1.1, { colour = 0xFFD95E }):Soft(60):Move(0.4, 3, 3.6),
		{ tile = "plush" }
	)
end

-- Jelly: somebody in a jar, who lives there of her own free will.
local function jelly(make: Any): Any
	local Shape = make.Shape
	local out = Shape.lathe(
		{ { 0, 0 }, { 3.6, 0 }, { 3.8, 0.8 }, { 3.3, 1.2 }, { 0, 1.2 } },
		{ sides = 22, colour = 0x3FB6B0, soft = 50 }
	)
	out:Add(
		Shape.lathe(
			{ { 0, 11.4 }, { 2.4, 11.4 }, { 2.8, 10.9 }, { 2.8, 10 }, { 0, 10 } },
			{ sides = 22, colour = 0x3FB6B0, soft = 50 }
		)
	)
	out:Add(Shape.ball(1.1, 2):Paint(GOLD):Soft(180), 0, 11.9, 0)
	look(Shape, out, 0.8, 7, 2.02, 0.55)
	smile(Shape, out, 6.3, 2.14, 0.32)
	local glow = Shape.lathe(
		{ { 0, 9 }, { 1.4, 8.6 }, { 2.2, 7.2 }, { 2.4, 5.7 }, { 1.6, 5.4 }, { 0, 5.8 } },
		{ sides = 22, smooth = 2, colour = 0xFF7FC8, soft = 180 }
	)
	for i = 0, 4 do
		local a = i / 5 * TAU + 0.3
		local x, z = math.cos(a) * 1.3, math.sin(a) * 1.3
		glow:Add(
			Shape.tube(
				{ { x, 5.6, z }, { x * 1.3, 4.5, z * 1.1 }, { x * 0.8, 3.4, z * 1.2 }, { x * 1.2, 2.4, z } },
				0.24,
				{ sides = 5, smooth = 2, colour = 0xFFB6E2, soft = 180 }
			)
		)
	end
	local jar = Shape.lathe(
		{ { 2.7, 10 }, { 3.4, 8.6 }, { 3.5, 1.2 } },
		{ sides = 22, smooth = 1, open = true, colour = 0xD9FBFF, soft = 180 }
	)
	return {
		make.Craft.piece(out, "SmoothPlastic", { reflectance = 0.06 }),
		make.Craft.piece(glow, "Neon"),
		make.Craft.piece(jar, "Glass", { transparency = 0.75, tile = false }),
	}
end

-- Clay: a house somebody has made with their thumbs; there is light in all its windows.
local function clay(make: Any): Any
	local Shape = make.Shape
	local out = Shape.lathe(
		{ { 0, 5.4 }, { 3.2, 5.2 }, { 3.6, 2.6 }, { 3.4, 0 }, { 0, 0 } },
		{ sides = 14, smooth = 2, colour = 0xE07A4F, soft = 180 }
	)
	out:Add(
		Shape.lathe(
			{ { 0, 9.6 }, { 0.8, 8.8 }, { 2.6, 6.6 }, { 4.7, 4.7 }, { 4.2, 4.4 }, { 0, 5 } },
			{ sides = 12, smooth = 1, colour = 0x3FA7A0, soft = 180 }
		):Turn(0, 0, -4)
	)
	out:Add(
		Shape.lathe(
			{ { 0, 2.4 }, { 0.8, 2.4 }, { 0.7, 0 } },
			{ sides = 9, open = true, colour = 0xE07A4F, soft = 60 }
		),
		2.2,
		6.6,
		0.4
	)
	for i = 0, 9 do -- thumbs
		local a = i / 10 * TAU
		out:Add(
			Shape.ball(Vector3.new(1.1, 0.8, 0.4), 2)
				:Paint(0xF29A6C)
				:Soft(180)
				:Turn(0, math.deg(math.atan2(math.cos(a), math.sin(a))), 0),
			math.cos(a) * 3.45,
			0.7 + i % 2 * 0.3,
			math.sin(a) * 3.45
		)
	end
	local glow = Shape.new()
	for _, row in { { -1.4, 3.4, 0.95 }, { 1.4, 3.4, 0.95 } } do
		glow:Add(
			Shape.ball(Vector3.new(row[3] * 1.7, row[3] * 1.9, 0.7), 2, 3):Paint(0xFFD45E):Soft(180),
			row[1],
			row[2],
			3.2
		)
	end
	glow:Add(Shape.ball(Vector3.new(1.7, 1, 0.7), 2, 3):Paint(0xFFD45E):Soft(180), 0, 1.5, 3.5)
	for _, side in { -1, 1 } do
		glow:Add(
			Shape.ball(Vector3.new(0.7, 1.7, 1.6), 2, 3):Paint(0xFFB03A):Soft(180),
			side * 3.4,
			3.2,
			-0.4
		)
	end
	return both(make, out, glow, {})
end

-- Film: a lamp from the set. It thinks it is the star.
local function film(make: Any): Any
	local Shape = make.Shape
	local out = Shape.new()
	for i = 0, 2 do
		local a = i / 3 * TAU + math.pi / 6
		out:Add(
			Shape.tube(
				{ { 0, 5, 0 }, { math.cos(a) * 3.2, 0.2, math.sin(a) * 3.2 } },
				0.32,
				{ sides = 6, colour = INK, soft = 180 }
			)
		)
	end
	out:Add(Shape.tube({ { 0, 4.6, 0 }, { 0, 6.4, 0 } }, 0.5, { sides = 8, colour = GOLD, soft = 180 }))
	local head = Shape.lathe({
		{ 0, -2.6 },
		{ 1.9, -2.3 },
		{ 2.4, -0.8 },
		{ 2.7, 1.8 },
		{ 3, 2 },
		{ 3, 2.4 },
		{ 2.5, 2.4 },
		{ 2.3, 1.6 },
		{ 0, 1.5 },
	}, { sides = 24, colour = 0x4B4478, soft = 40 })
	for i = 0, 3 do -- its flaps are lashes
		local a = i / 4 * TAU
		head:Add(
			Shape.ball(Vector3.new(3.6, 0.35, 2.2), 2, 5)
				:Paint(0x2F2A55)
				:Soft(60)
				:Turn(0, 0, 40)
				:Turn(0, math.deg(-a), 0),
			math.cos(a) * 3.8,
			3.2,
			math.sin(a) * 3.8
		)
	end
	head:Add(Shape.slab(Shape.Outline.star(5, 0.9, 0.45), 0.3, { colour = GOLD }):Turn(0, 90, 0), 2.6, 0.2, 0)
	out:Add(head:Turn(78, 0, 0), 0, 8.6, 0)
	local glow = Shape.lathe(
		{ { 0, 0.6 }, { 1.4, 0.4 }, { 2.3, 0 }, { 0, -0.2 } },
		{ sides = 22, smooth = 1, colour = 0xFFF3C2, soft = 180 }
	)
		:Turn(78, 0, 0)
		:Move(0, 9, 1.9)
	look(Shape, out, 0.85, 9.1, 2.62, 0.6)
	smile(Shape, out, 8.2, 2.7, 0.36)
	return both(make, out, glow)
end

-- Painted: a paper lantern with one crane on it, and the frame it hangs in.
local function painted(make: Any): Any
	local Shape = make.Shape
	local out = Shape.new()
	for _, side in { -1, 1 } do
		out:Add(
			Shape.tube(
				{ { side * 4, 0, 0 }, { side * 3.8, 11.6, 0 } },
				0.42,
				{ sides = 6, colour = 0xD7413C, soft = 60 }
			)
		)
		out:Add(Shape.ball(Vector3.new(1.8, 0.9, 3.4), 2, 5):Paint(0x9E2F33):Soft(60), side * 4, 0.4, 0)
	end
	out:Add(
		Shape.tube(
			{ { -5.6, 12.4, 0 }, { -3.4, 11.7, 0 }, { 3.4, 11.7, 0 }, { 5.6, 12.4, 0 } },
			0.55,
			{ sides = 7, smooth = 2, colour = 0xD7413C, soft = 180 }
		)
	)
	out:Add(Shape.tube({ { 0, 11.6, 0 }, { 0, 10.6, 0 } }, 0.14, { sides = 4, colour = INK }))
	for _, y in { 10.4, 4.1 } do
		out:Add(
			Shape.lathe(
				{ { 0, 0.4 }, { 1.5, 0.4 }, { 1.6, -0.2 }, { 0, -0.2 } },
				{ sides = 16, colour = INK, soft = 40 }
			),
			0,
			y,
			0
		)
	end
	out:Add(Shape.tube({ { 0, 4, 0 }, { 0.1, 2.4, 0 } }, 0.34, { sides = 6, colour = 0xFFC857, soft = 180 }))
	local glow = Shape.new()
	local profile = {}
	for i = 0, 14 do
		local a = i / 14 * math.pi
		profile[i + 1] = { 1.4 + 1.9 * math.sin(a) - (if i % 2 == 0 then 0.14 else 0), 10.3 - i / 14 * 6 }
	end
	glow:Add(Shape.lathe(profile, { sides = 22, open = true, colour = 0xFFE7B0, soft = 60 }))
	-- The crane: five strokes.
	for _, stroke in
		{
			{ { -1.4, 6.6, 3 }, { -0.4, 7.2, 3.35 }, { 0.6, 6.6, 3.35 } },
			{ { -0.3, 7.1, 3.36 }, { -0.9, 8.6, 3.1 }, { 0.3, 9, 2.8 } },
			{ { 0.5, 6.7, 3.34 }, { 1.3, 7.6, 3.1 }, { 1.2, 8.4, 2.9 } },
			{ { 0, 6.6, 3.38 }, { -0.3, 5.3, 3.1 } },
		}
	do
		out:Add(Shape.tube(stroke, 0.17, { sides = 5, smooth = 2, colour = INK }))
	end
	out:Add(Shape.ball(0.5, 1):Paint(0xD7413C), 1.2, 8.5, 2.95)
	return both(make, out, glow, {})
end

-- Foil: a balloon that has never come down.
local function foil(make: Any): Any
	local Shape = make.Shape
	local out = Shape.tube(
		{ { 0, 1.4, 0 }, { 0.6, 3.4, 0 }, { -0.5, 5.2, 0 }, { 0, 7, 0 } },
		0.13,
		{ sides = 5, smooth = 3, colour = WHITE }
	)
	out:Add(Shape.ball(Vector3.new(3.2, 2.8, 3.2), 2, 5):Paint(0xFF7FB2):Soft(60), 0, 1.3, 0)
	out:Add(
		Shape.tube(
			{ { -1.7, 1.4, 0 }, { 0, 2.85, 0 }, { 1.7, 1.4, 0 } },
			0.24,
			{ sides = 6, smooth = 1, colour = GOLD, soft = 180 }
		)
	)
	for _, side in { -1, 1 } do
		out:Add(
			Shape.ball(Vector3.new(1.5, 0.9, 0.7), 2):Paint(GOLD):Soft(180):Turn(0, 0, side * 24),
			side * 0.9,
			3.1,
			0
		)
	end
	local puffy = Shape.slab(Shape.Outline.star(5, 4.2, 2.5), 1.9, { colour = 0x6FD6FF }):Soft(180)
	look(Shape, out, 0.95, 10.9, 1.02, 0.65)
	smile(Shape, out, 10, 1.08, 0.42)
	return both(make, out, puffy:Move(0, 10.6, 0), { reflectance = 0.1 })
end

-- Fluff: a cloud on a stand, asleep with the light on.
local function fluff(make: Any): Any
	local Shape = make.Shape
	local out = Shape.lathe(
		{ { 0, 0.8 }, { 2.4, 0.6 }, { 2.7, 0 }, { 0, 0 } },
		{ sides = 20, colour = 0xFFB7D0, soft = 60 }
	)
	out:Add(
		Shape.tube(
			{ { 0, 0.5, 0 }, { 0.9, 3, -0.3 }, { 0, 6, 0 } },
			0.42,
			{ sides = 7, smooth = 3, colour = 0xFFB7D0, soft = 180 }
		)
	)
	local glow = Shape.puff({
		{ 0, 8, 0, 2.6 },
		{ -2.8, 7.4, 0, 1.9 },
		{ 2.8, 7.5, 0, 2 },
		{ -1.1, 9.6, -0.2, 1.8 },
		{ 1.5, 9.5, -0.2, 1.7 },
	}, { detail = 4, blend = 0.5, colour = 0xF3E8FF }):Soft(180)
	local z = (glow:Front(0.9, 8) or 2.6) + 0.02
	for _, side in { -1, 1 } do
		out:Add(
			line(
				Shape,
				{ { side * 1.6, 8.2, z - 0.12 }, { side * 1.05, 7.8, z }, { side * 0.5, 8.2, z } },
				0.15,
				INK,
				5
			)
		)
		out:Add(Shape.ball(Vector3.new(0.8, 0.5, 0.3), 1):Paint(0xFF8FA0):Soft(180), side * 2, 7.2, z - 0.2)
	end
	smile(Shape, out, 7.2, z + 0.02, 0.3)
	for i = 0, 2 do
		out:Add(
			Shape.tube(
				{ { -1.8 + i * 1.8, 6, 0 }, { -1.8 + i * 1.8, 4.6 - i % 2 * 0.7, 0 } },
				0.07,
				{ sides = 4, colour = 0xFFB7D0 }
			)
		)
		out:Add(
			Shape.slab(Shape.Outline.star(5, 0.7, 0.34), 0.25, { colour = GOLD }),
			-1.8 + i * 1.8,
			4.2 - i % 2 * 0.7,
			0
		)
	end
	return both(make, out, glow, {})
end

-- Moon: a rocket which is only waiting for the word.
local function moon(make: Any): Any
	local Shape = make.Shape
	local out = Shape.lathe(
		{ { 0, 13 }, { 0.9, 11.6 }, { 2.1, 8.6 }, { 2.4, 6 }, { 1.7, 3.2 }, { 0, 3 } },
		{ sides = 22, smooth = 2, colour = 0xF4F2FF, soft = 180 }
	)
	out:Paint(function(_, y)
		return if y > 10.4 then RED elseif y < 4 then 0xC9C6E8 else 0xF4F2FF
	end)
	for i = 0, 2 do
		local a = i / 3 * TAU + math.pi / 6
		out:Add(Shape.tube({
			{ math.cos(a) * 1.9, 5.6, math.sin(a) * 1.9 },
			{ math.cos(a) * 3.5, 3.4, math.sin(a) * 3.5 },
			{ math.cos(a) * 3.7, 0.3, math.sin(a) * 3.7 },
		}, 0.55, { sides = 7, smooth = 2, colour = RED, soft = 180 }))
	end
	out:Add(
		Shape.lathe(
			{ { 1.75, 0.2 }, { 1.3, 0.5 }, { 1.3, -0.4 }, { 1.75, -0.4 } },
			{ sides = 20, colour = GOLD, soft = 60 }
		):Turn(90, 0, 0),
		0,
		8,
		2
	)
	local glow = Shape.ball(Vector3.new(2.7, 2.7, 0.9), 3):Paint(0x8CF0FF):Soft(180):Move(0, 8, 2)
	glow:Add(
		Shape.lathe(
			{ { 1.3, 3.2 }, { 1.5, 2.4 }, { 0.8, 1.1 }, { 0, 0.2 } },
			{ sides = 14, smooth = 2, open = true, colour = 0xFFB03A, soft = 180 }
		)
	)
	look(Shape, out, 0.55, 8.1, 2.46, 0.42)
	smile(Shape, out, 7.5, 2.5, 0.25)
	return both(make, out, glow)
end

-- ─── Who is under the bed ─────────────────────────────

-- Round, 25 wide; it stands on six feet, and there is a gap under it. Turned back a little: he has just got up.
local function bed(make: Any): Any
	local Shape = make.Shape
	local mix = Shape.Colour.mix
	local R = Lamps.BED.r
	local out = Shape.lathe(
		{ { 0, 5 }, { R - 0.6, 5 }, { R, 4.4 }, { R - 0.4, 3.6 }, { 0, 3.6 } },
		{ sides = 36, colour = WOOD, soft = 60 }
	)
	for i = 0, 5 do
		local a = (i + 0.5) / 6 * TAU
		out:Add(
			Shape.ball(Vector3.new(2, 4, 2), 2):Paint(GOLD):Soft(180),
			math.cos(a) * (R - 2),
			1.9,
			math.sin(a) * (R - 2)
		)
	end
	out:Add(
		Shape.lathe(
			{ { 0, 9 }, { R - 3, 8.7 }, { R - 1, 7.4 }, { R - 0.6, 5.6 }, { R - 1.4, 4.8 }, { 0, 5 } },
			{ sides = 36, smooth = 1, colour = WHITE, soft = 180 }
		)
	)
	-- The blanket: night sky, with a hem of gold.
	local cover = Shape.lathe(
		{ { 0, 9.5 }, { R - 3, 9.3 }, { R - 0.4, 7.6 }, { R + 0.2, 5 }, { R - 0.3, 3.4 } },
		{ sides = 40, smooth = 2, open = true, colour = 0x4F6BE8, soft = 180 }
	)
	cover:Paint(function(x, y, z)
		if z < -4 then
			return WHITE
		elseif z < -2.6 or y < 4.2 then
			return 0xFFC857
		end
		local a, b = math.floor(x / 3.1 + 0.5), math.floor(z / 3.1 + 0.5)
		return if (a + b) % 2 == 0 then mix(0x4F6BE8, 0x8A6BF0, 0.7) else 0x4F6BE8
	end)
	out:Add(cover)
	for _, side in { -1, 1 } do
		out:Add(
			Shape.ball(Vector3.new(9, 3.4, 5), 3, 3):Paint(0xFFE3EE):Soft(180):Turn(14, side * 8, 0),
			side * 4.8,
			10.2,
			-7.4
		)
	end
	return { make.Craft.piece(out:Calm(0.25), "SmoothPlastic", { tile = "plush" }) }
end

local function peek(make: Any): Any
	local Shape = make.Shape
	local glow, out = Shape.new(), Shape.new()
	for _, side in { -1, 1 } do
		glow:Add(Shape.ball(Vector3.new(1.5, 1.9, 0.5), 2):Paint(0xFFF7C8), side * 1.05, 0, 0)
		out:Add(Shape.ball(Vector3.new(0.75, 1.05, 0.3), 2):Paint(INK), side * 0.95, -0.05, 0.24)
	end
	return both(make, out, glow, {})
end

-- The dark himself. He has a night light too, one never knows. 5 high.
local function shade(make: Any): Any
	local Shape = make.Shape
	local mix = Shape.Colour.mix
	local out = Shape.puff(
		{ { 0, 1.7, 0, 1.75 }, { 0, 3.4, 0.05, 1.5 } },
		{ detail = 4, blend = 0.6, colour = 0x4A3A8C }
	):Soft(180)
	out:Paint(function(_, y)
		return mix(0x2C2260, 0x6B55BE, math.clamp(y / 4.6, 0, 1))
	end)
	local z = out:Front(0.6, 3.5) or 1.4
	for _, side in { -1, 1 } do
		out:Add(
			Shape.ball(Vector3.new(1.05, 1.3, 0.5), 2):Paint(0xFFF7D8):Soft(180),
			side * 0.65,
			3.5,
			z - 0.05
		)
		out:Add(Shape.ball(Vector3.new(0.58, 0.82, 0.3), 2):Paint(INK), side * 0.58, 3.45, z + 0.17)
		out:Add(Shape.ball(0.24, 1):Paint(WHITE), side * 0.58 + 0.12, 3.68, z + 0.31)
		out:Add(
			Shape.ball(Vector3.new(0.6, 0.35, 0.25), 1):Paint(0xFF8FC0):Soft(180),
			side * 1.25,
			2.7,
			z - 0.2
		)
		out:Add(Shape.ball(Vector3.new(1, 0.55, 1.5), 2):Paint(0x3A2E78):Soft(180), side * 0.7, 0.2, 0.6)
	end
	out:Add(
		line(
			Shape,
			{ { -0.24, 2.62, z + 0.12 }, { 0, 2.46, z + 0.14 }, { 0.24, 2.62, z + 0.12 } },
			0.08,
			INK,
			4
		)
	)
	-- A night cap, far too long.
	local cap = Shape.tube(
		{ { 0, 4.5, 0 }, { -0.3, 5.7, -0.1 }, { -1.3, 6.3, -0.2 }, { -2.1, 5.5, -0.2 } },
		0.62,
		{ sides = 9, smooth = 3, colour = 0xFF7F9F, soft = 180 }
	)
	cap:Paint(function(x, y)
		return if math.floor((y - x) * 1.1) % 2 == 0 then 0xFF7F9F else WHITE
	end)
	out:Add(cap)
	local hem = {}
	for i = 0, 11 do
		local a = i / 12 * TAU
		hem[i + 1] = { math.cos(a) * 1.08, 4.5, math.sin(a) * 1.08 }
	end
	out:Add(Shape.tube(hem, 0.36, { closed = true, sides = 7, colour = WHITE, soft = 180 }))
	out:Add(Shape.ball(0.95, 2):Paint(0xFFD45E):Soft(180), -2.2, 4.9, -0.2)
	-- His light.
	out:Add(
		Shape.tube(
			{ { 1.5, 2.2, 0.4 }, { 2.3, 2.5, 1.1 } },
			0.34,
			{ sides = 7, colour = 0x4A3A8C, soft = 180 }
		)
	)
	out:Add(
		Shape.lathe({ { 0, 0.9 }, { 0.6, 0.6 }, { 0.6, 0.45 }, { 0, 0.45 } }, { sides = 10, colour = GOLD }),
		2.4,
		1.9,
		1.3
	)
	out:Add(
		Shape.lathe(
			{ { 0, -0.5 }, { 0.65, -0.5 }, { 0.65, -0.75 }, { 0, -0.75 } },
			{ sides = 10, colour = GOLD }
		),
		2.4,
		1.9,
		1.3
	)
	local glow = Shape.ball(Vector3.new(1, 1.05, 1), 2):Paint(0xFFE27A):Move(2.4, 1.88, 1.3)
	return both(make, out:Calm(0.2), glow, { tile = "plush" })
end

-- ─── What stands about ────────────────────────────────

local function drift(make: Any): Any
	local Shape = make.Shape
	local out = Shape.ball(Vector3.new(14, 5.4, 14), 4, 3):Paint(0x5E7BF0):Soft(180):Move(0, 2.4, 0)
	out:Paint(function(x, _, z)
		local far = math.sqrt(x * x + z * z)
		return if far < 1.4
			then GOLD
			elseif math.floor((math.atan2(z, x) / TAU + 1) * 10) % 2 == 0 then 0xFF9AC4
			else 0x7A6BF0
	end)
	local hem = {}
	for i = 0, 23 do
		local a = i / 24 * TAU
		hem[i + 1] = { math.cos(a) * 6.75, 2.4, math.sin(a) * 6.75 }
	end
	out:Add(Shape.tube(hem, 0.42, { closed = true, sides = 6, colour = GOLD, soft = 180 }))
	return { make.Craft.piece(out, "SmoothPlastic", { tile = "plush" }) }
end

local function bulbs(make: Any): Any
	local Shape = make.Shape
	local out = Shape.lathe(
		{ { 0, 0.4 }, { 3, 0 }, { 3.6, 3.6 }, { 4, 3.9 }, { 3.6, 4.3 }, { 3, 3.6 }, { 0, 3 } },
		{ sides = 18, colour = 0xFF9A5C, soft = 60 }
	)
	for i = 0, 6 do
		local a = i * 2.4
		local far = if i == 0 then 0 else 2
		local one = Shape.lathe(
			{ { 0, 3 }, { 1, 2.4 }, { 1.1, 1.5 }, { 0.5, 0.5 }, { 0.5, -0.4 }, { 0, -0.5 } },
			{ sides = 10, smooth = 1, colour = GLOWS[i % 6 + 1], soft = 180 }
		)
		out:Add(one:Turn(24 * math.sin(a), 0, -24 * math.cos(a)), math.cos(a) * far, 3, math.sin(a) * far)
	end
	return { make.Craft.piece(out, "SmoothPlastic", { reflectance = 0.1 }) }
end

-- Bedtime story, open at the page with the lamp in it.
local function book(make: Any): Any
	local Shape = make.Shape
	local out = Shape.new()
	for _, side in { -1, 1 } do
		out:Add(
			Shape.ball(Vector3.new(4.6, 0.5, 6), 2, 7):Paint(0xE8505F):Soft(60):Turn(0, 0, side * 6),
			side * 2.2,
			0.4,
			0
		)
		out:Add(
			Shape.ball(Vector3.new(4.2, 0.8, 5.5), 2, 6):Paint(0xFFF6E0):Soft(60):Turn(0, 0, side * 6),
			side * 2.1,
			0.8,
			0
		)
		for i = 0, 3 do
			out:Add(
				Shape.ball(Vector3.new(2.6 - i % 2 * 0.7, 0.08, 0.24), 1, 5):Paint(0xB7A6C8),
				side * 2.2,
				1.22 + 0.02 * i,
				-1.6 + i * 1.1
			)
		end
	end
	return { make.Craft.piece(out, "SmoothPlastic") }
end

local function slippers(make: Any): Any
	local Shape = make.Shape
	local out = Shape.new()
	for _, side in { -1, 1 } do
		local one = Shape.ball(Vector3.new(2.6, 0.8, 5), 3):Paint(0x7A6BF0):Soft(180):Move(0, 0.4, 0)
		one:Add(Shape.ball(Vector3.new(2.9, 1.9, 2.9), 3):Paint(0x9C8CFF):Soft(180), 0, 1, 1)
		for _, ear in { -1, 1 } do
			one:Add(
				Shape.ball(Vector3.new(0.7, 1.9, 0.5), 2):Paint(0x9C8CFF):Soft(180):Turn(-14, 0, -ear * 16),
				ear * 0.7,
				2.4,
				0.9
			)
		end
		look(Shape, one, 0.5, 1.3, 2.36, 0.32)
		out:Add(one:Turn(0, side * 9, 0), side * 1.8, 0, 0)
	end
	return { make.Craft.piece(out, "SmoothPlastic", { tile = "plush" }) }
end

return {
	["lamps/walls"] = big(walls),
	["lamps/floor"] = big(floor),
	["lamps/hundred"] = big(hundred),
	["lamps/stars"] = big(stars),
	["lamps/cord"] = cord,
	["lamps/toon"] = toon,
	["lamps/plush"] = plush,
	["lamps/jelly"] = jelly,
	["lamps/clay"] = clay,
	["lamps/film"] = film,
	["lamps/painted"] = painted,
	["lamps/foil"] = foil,
	["lamps/fluff"] = fluff,
	["lamps/moon"] = moon,
	["lamps/bed"] = big(bed),
	["lamps/eyes"] = peek,
	["lamps/shade"] = shade,
	["lamps/drift"] = drift,
	["lamps/bulbs"] = bulbs,
	["lamps/book"] = book,
	["lamps/slippers"] = slippers,
}
