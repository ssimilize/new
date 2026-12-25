--[[
	Aunt Pancake's Hollow (shared/Airs has its numbers): the hangar of her weather. Shell, floor, frame and sky are made in the frame of the cave: +z
	is the way out, the floor at 0. Everything else stands on y = 0, front +z; the weathers float, their middle is at 0, 3.4, 0.
]]
local Airs = require(script.Parent.Parent.Airs)
local Skin = require(script.Parent.Parent.Skin)

type Any = any

local big, line, tidy, look = Skin.big, Skin.line, Skin.tidy, Skin.look
local TAU = 2 * math.pi
local WALL, GATE = Airs.WALL + 1.4, Airs.GATE
local INK, WHITE = 0x3E2A50, 0xFFFCF4
local RED, GOLD, BLUE = 0xFF5C6E, 0xFFC93C, 0x3D8BF0

local function gloss(make: Any, shape: Any, more: Any?): Any
	return { make.Craft.piece(shape, "SmoothPlastic", more or { reflectance = 0.05 }) }
end

local function smile(Shape: Any, out: Any, y: number, z: number, wide: number, sad: boolean?)
	local bend = if sad then -0.28 else 0.28
	out:Add(
		line(
			Shape,
			{ { -wide, y, z - 0.06 }, { 0, y - wide * bend * 3, z }, { wide, y, z - 0.06 } },
			wide * 0.3,
			INK,
			5
		)
	)
end

-- ─── The room ─────────────────────────────────────────

local function shell(make: Any): Any
	local Shape = make.Shape
	local mix = Shape.Colour.mix
	local out = Shape.new()
	local ROUND, ROWS = 64, 14
	local function at(up: number, more: number): (number, number)
		local a = up * math.pi / 2
		return (WALL + more) * math.cos(a) ^ 0.5, -1.5 + (47 + more) * math.sin(a) ^ 0.95
	end
	local rows = {}
	for i = 0, ROWS do
		rows[i] = {}
		local far, y = at(i / ROWS, 0)
		for n = 0, ROUND - 1 do
			local a = n / ROUND * TAU
			rows[i][n] = out:Vertex(math.cos(a) * math.max(far, 0.05), y, math.sin(a) * math.max(far, 0.05))
		end
	end
	for i = 0, ROWS - 1 do
		local tone = mix(0x8FD6FF, 0x2F7FE6, (i + 0.5) / ROWS)
		for n = 0, ROUND - 1 do
			local m = (n + 1) % ROUND
			out:Quad(rows[i][n], rows[i][m], rows[i + 1][m], rows[i + 1][n], tone, -1, 0)
		end
	end
	-- Painted on: clouds behind clouds, the nearest are the whitest.
	local function bank(low: number, high: number, many: number, shift: number, colour: number)
		out:Split(function(x, y, z)
			local a = math.atan2(z, x)
			return low
				+ high * math.abs(math.sin(a * many + shift))
				+ high * 0.8 * math.sin(a * 3 + shift * 2)
				- y
		end, colour)
	end
	bank(17, 4, 7, 0.4, 0xA9DDFF)
	bank(9, 3.4, 9, 1.7, 0xD9F1FF)
	bank(2.5, 2.6, 13, 0.2, 0xFFFFFF)
	-- Ribs, as in a real one.
	for k = 0, 7 do
		local a = (k + 0.5) / 8 * TAU
		local points = {}
		for i = 0, 9 do
			local far, y = at(i / 9 * 0.97, -0.5)
			points[i + 1] = { math.cos(a) * far, y, math.sin(a) * far }
		end
		out:Add(
			Shape.tube(
				points,
				0.95,
				{ sides = 6, smooth = 1, colour = if k % 2 == 0 then RED else WHITE, soft = 180 }
			)
		)
	end
	out:Add(
		Shape.lathe(
			{ { 0, 43 }, { 5.5, 43.4 }, { 6.6, 45 }, { 0, 46 } },
			{ sides = 18, smooth = 1, colour = GOLD, soft = 180 }
		)
	)
	return gloss(make, tidy(out):Calm(0.35), { reflectance = 0.03 })
end

local function floor(make: Any): Any
	local Shape = make.Shape
	local out = Shape.new()
	local ROUND, RINGS = 56, 14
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
			local tone = if (n // 4 + i // 2) % 2 == 0 then 0xFFE7B8 else 0xFFD795
			out:Quad(rows[i][n], rows[i][m], rows[i + 1][m], rows[i + 1][n], tone, -1, 0)
		end
	end
	-- The runway, from the door to the gate, and a taxiway round the pads.
	out:Split(function(x, _, z)
		return 2.2 - math.abs(math.sqrt(x * x + z * z) - 38)
	end, 0xFF9FB4)
	out:Split(function(x)
		return 8.4 - math.abs(x)
	end, 0xFFFCF4)
	out:Split(function(x)
		return 7.4 - math.abs(x)
	end, 0x5A6FD8)
	for i = 0, 7 do
		out:Add(Shape.ball(Vector3.new(1.3, 0.16, 5), 2, 5):Paint(WHITE):Soft(180), 0, 0, -36 + i * 9.4)
	end
	for i = -2, 2 do -- where one lands
		out:Add(Shape.ball(Vector3.new(1.2, 0.16, 6), 2, 5):Paint(WHITE):Soft(180), i * 2.6, 0, 45)
	end
	out:Add(Shape.ball(2, 1):Paint(0xFFE7B8), 0, -4, 0)
	return gloss(make, tidy(out):Calm(0.2), { reflectance = 0.06 })
end

local function arch(wide: number, high: number): { { number } }
	local points = { { -wide, 0 } }
	for i = 0, 14 do
		local a = math.pi - i / 14 * math.pi
		points[#points + 1] = { math.cos(a) * wide, high - wide * 0.5 + math.sin(a) * wide * 0.5 }
	end
	points[#points + 1] = { wide, 0 }
	return points
end

-- Round the gate: red and white, with lamps on it, and the rail the doors run on.
local function frame(make: Any): Any
	local Shape = make.Shape
	local out, glow = Shape.new(), Shape.new()
	local points = arch(GATE.wide / 2 + 0.6, GATE.high + 0.8)
	for i = 1, #points - 1 do
		local a, b = points[i], points[i + 1]
		out:Add(
			Shape.tube(
				{ { a[1], a[2], GATE.z }, { b[1], b[2], GATE.z } },
				1.25,
				{ sides = 8, colour = if i % 2 == 0 then WHITE else RED, soft = 180 }
			)
		)
		glow:Add(
			Shape.ball(1.3, 2):Paint(if i % 2 == 0 then 0xFFE27A else 0xFF9AB0),
			b[1],
			b[2],
			GATE.z + 1.3
		)
	end
	return { make.Craft.piece(out, "SmoothPlastic", { reflectance = 0.05 }), make.Craft.piece(glow, "Neon") }
end

-- What is behind it: evening over the lagoon. One of the islands out there has its eyes shut and is whistling.
local function sky(make: Any): Any
	local Shape = make.Shape
	local mix = Shape.Colour.mix
	local out = Shape.new()
	local WIDE, HIGH = 26, 22
	local net = {}
	for i = 0, HIGH do
		net[i] = {}
		for k = 0, WIDE do
			net[i][k] =
				out:Vertex((k / WIDE - 0.5) * (GATE.wide + 1), i / HIGH * (GATE.high + 0.6), GATE.z - 1.4)
		end
	end
	for i = 0, HIGH - 1 do
		local t = (i + 0.5) / HIGH
		local tone = if t < 0.3
			then mix(0x2AA6C9, 0x7FE6E0, t / 0.3)
			elseif t < 0.6 then mix(0xFFD36E, 0xFF9C8A, (t - 0.3) / 0.3)
			else mix(0xFF9C8A, 0x7A6BE0, (t - 0.6) / 0.4)
		for k = 0, WIDE - 1 do
			out:Quad(net[i][k], net[i][k + 1], net[i + 1][k + 1], net[i + 1][k], tone, -1, 0)
		end
	end
	local function paint(x: number, y: number, wide: number, high: number, colour: number)
		out:Split(function(u, v)
			return 1 - ((u - x) / wide) ^ 2 - ((v - y) / high) ^ 2
		end, colour)
	end
	paint(-8, 9.6, 4.4, 4.4, 0xFFF3B8)
	for i, row in { { -13, 17, 4 }, { -9, 18, 3 }, { 7, 19.6, 4.6 }, { 11, 18.4, 3.4 }, { 15, 14, 3 } } do
		paint(row[1], row[2], row[3], 1.4, if i % 2 == 0 then 0xFFE3D8 else 0xFFFFFF)
	end
	paint(9, 7.4, 6.4, 2.1, 0x8BD86A)
	paint(9, 6.1, 7.4, 1, 0xFFE3A8)
	paint(-15, 7.2, 2.4, 1.2, 0x5FBF7E)
	for _, side in { -1, 1 } do
		out:Add(line(Shape, {
			{ 9 + side * 2.2, 7.9, GATE.z - 1.3 },
			{ 9 + side * 1.5, 7.4, GATE.z - 1.25 },
			{ 9 + side * 0.8, 7.9, GATE.z - 1.3 },
		}, 0.14, INK, 4))
	end
	out:Add(Shape.ball(Vector3.new(0.7, 0.8, 0.2), 1):Paint(INK), 9, 6.7, GATE.z - 1.3) -- whistling
	out:Add(
		line(
			Shape,
			{ { 11, 8.6, GATE.z - 1.3 }, { 11, 11, GATE.z - 1.3 }, { 12.2, 10.4, GATE.z - 1.3 } },
			0.14,
			INK,
			4
		)
	)
	out:Add(Shape.ball(Vector3.new(0.9, 0.7, 0.2), 1):Paint(INK), 10.7, 8.6, GATE.z - 1.3)
	out:Add(Shape.ball(1, 1):Paint(0x7FE6E0), 0, 1, GATE.z - 2.4)
	return gloss(make, tidy(out):Soft(180), {})
end

-- One wing of the gate, from x = 0 to its side: ribbed, with a round window and half a star.
local function door(side: number): Any
	return function(make: Any)
		local Shape = make.Shape
		local half = GATE.wide / 2
		local points = { { 0, 0 } }
		for i = 0, 10 do
			local a = math.pi / 2 - i / 10 * math.pi / 2
			points[#points + 1] =
				{ side * math.cos(a) * half, GATE.high - half * 0.5 + math.sin(a) * half * 0.5 }
		end
		points[#points + 1] = { side * half, 0 }
		local out = Shape.slab(points, 0.9, { colour = 0x4F9BF5 }):Soft(40)
		for _, i in { 0, 1, 3, 4 } do
			local x = 1.6 + i * 4.1
			local top = GATE.high - half * 0.5 + math.sqrt(math.max(0, 1 - (x / half) ^ 2)) * half * 0.5 - 1.4
			out:Add(Shape.tube({ { side * x, 1.2, 0.6 }, { side * x, top, 0.6 } }, 0.62, {
				sides = 6,
				colour = if i % 2 == 0 then 0x7DBBFF else 0x3478DD,
				soft = 180,
			}))
		end
		local ring = {}
		for i = 0, 17 do
			local a = i / 18 * TAU
			ring[i + 1] = { side * 9.8 + math.cos(a) * 4, 13 + math.sin(a) * 4, 0.7 }
		end
		out:Add(Shape.tube(ring, 0.75, { closed = true, sides = 7, smooth = 1, colour = GOLD, soft = 180 }))
		out:Add(Shape.ball(Vector3.new(7.4, 7.4, 0.8), 3):Paint(0xFFD9A0):Soft(180), side * 9.8, 13, 0.3)
		out:Add(Shape.ball(Vector3.new(0.8, 3.4, 1), 2):Paint(GOLD):Soft(180), side * 1.4, 9, 1.4)
		return gloss(make, out)
	end
end

-- A pad with a ring of lamps; white, so that its clone says whose it is.
local function pad(make: Any): Any
	local Shape = make.Shape
	local out = Shape.lathe({
		{ 0, Airs.PAD.high },
		{ 4.4, Airs.PAD.high },
		{ 4.5, 0.74 },
		{ 5.3, 0.74 },
		{ 5.4, Airs.PAD.high },
		{ 6, 0.6 },
		{ 6.5, 0 },
	}, { sides = 32, colour = 0xFFFFFF, soft = 40 })
	out:Paint(function(x, _, z)
		local far = math.sqrt(x * x + z * z)
		return if far > 4.4 and far < 5.4 then 0xFFFFFF else 0xD8DCE8
	end)
	local glow = Shape.new()
	for i = 0, 7 do
		local a = i / 8 * TAU
		glow:Add(Shape.ball(0.9, 2):Paint(0xFFFFFF), math.cos(a) * 5.8, 0.75, math.sin(a) * 5.8)
	end
	return { make.Craft.piece(out, "SmoothPlastic", { reflectance = 0.05 }), make.Craft.piece(glow, "Neon") }
end

-- ─── The weathers ─────────────────────────────────────
-- Eight wide, asleep nowhere: they are awake as soon as there is somebody.

local function sun(make: Any): Any
	local Shape = make.Shape
	local out = Shape.ball(5, 4):Paint(0xFFC72E):Soft(180):Move(0, 3.4, 0)
	out:Paint(function(_, y)
		return Shape.Colour.mix(0xFF9A3C, 0xFFDF5A, math.clamp((y - 1) / 4, 0, 1))
	end)
	for i = 0, 9 do
		local a = i / 10 * TAU
		local far = if i % 2 == 0 then 3.5 else 3.3
		out:Add(
			Shape.ball(Vector3.new(1.1, if i % 2 == 0 then 2.6 else 1.7, 1.1), 2)
				:Paint(if i % 2 == 0 then 0xFFB02E else 0xFF8A4C)
				:Soft(180)
				:Turn(0, 0, math.deg(a)),
			-math.sin(a) * far,
			3.4 + math.cos(a) * far,
			-0.2
		)
	end
	look(Shape, out, 0.95, 3.8, 2.28, 0.72)
	smile(Shape, out, 2.9, 2.55, 0.55)
	return { make.Craft.piece(out, "SmoothPlastic", { reflectance = 0.06 }) }
end

local function cloud(Shape: Any, light: number, dark: number): Any
	local mix = Shape.Colour.mix
	local out = Shape.puff({
		{ 0, 3.6, 0, 2.7 },
		{ -2.7, 3, 0, 2 },
		{ 2.8, 3, 0, 2.1 },
		{ -1.3, 4.8, -0.3, 1.8 },
		{ 1.4, 5, -0.2, 2 },
		{ 0, 3, -1.4, 2 },
	}, { detail = 5, blend = 0.5, colour = light }):Soft(180)
	out:Paint(function(_, y)
		return mix(dark, light, math.clamp((y - 1.4) / 3, 0, 1))
	end)
	return out
end

local function rain(make: Any): Any
	local Shape = make.Shape
	local out = cloud(Shape, 0x9CD4FF, 0x4A8FE8)
	local z = out:Front(0.9, 3.9) or 2.6
	look(Shape, out, 0.95, 3.9, z, 0.66)
	smile(Shape, out, 3, z + 0.12, 0.4, true)
	for i = -1, 1 do
		out:Add(
			Shape.lathe(
				{ { 0, 1.1 }, { 0.32, 0.1 }, { 0.42, -0.3 }, { 0, -0.75 } },
				{ sides = 10, smooth = 2, colour = 0x3F9BFF, soft = 180 }
			),
			i * 1.9,
			0.3 - math.abs(i) * -0.3,
			0
		)
	end
	return gloss(make, out, { reflectance = 0.08 })
end

local function snow(make: Any): Any
	local Shape = make.Shape
	local out = cloud(Shape, 0xFFFFFF, 0xBBD3FF)
	local z = out:Front(0.9, 3.9) or 2.6
	look(Shape, out, 0.95, 3.9, z, 0.66)
	smile(Shape, out, 3, z + 0.12, 0.45)
	-- A bobble hat, because it is always cold.
	out:Add(
		Shape.lathe(
			{ { 0, 2.6 }, { 1.1, 2.1 }, { 1.75, 0.9 }, { 1.9, 0 } },
			{ sides = 18, smooth = 2, open = true, colour = 0x2FB8A6, soft = 180 }
		):Turn(0, 0, -14),
		1.1,
		6,
		0
	)
	out:Add(
		Shape.tube(
			{ { 2, 0, 0 }, { 0, 0, 2 }, { -2, 0, 0 }, { 0, 0, -2 } },
			0.42,
			{ closed = true, sides = 7, smooth = 2, colour = WHITE, soft = 180 }
		):Turn(0, 0, -14),
		1.1,
		6.1,
		0
	)
	out:Add(Shape.ball(1.4, 2):Paint(RED):Soft(180), 1.8, 8.9, 0)
	return gloss(make, out)
end

local function storm(make: Any): Any
	local Shape = make.Shape
	local out = cloud(Shape, 0x8E7BE8, 0x40318F)
	local z = out:Front(0.9, 3.9) or 2.6
	look(Shape, out, 0.95, 3.8, z, 0.7)
	for _, side in { -1, 1 } do -- it means to look cross
		out:Add(line(Shape, { { side * 1.6, 5, z - 0.15 }, { side * 0.5, 4.55, z + 0.1 } }, 0.17, INK, 5))
	end
	smile(Shape, out, 2.9, z + 0.12, 0.4, true)
	local glow = Shape.new()
	for _, side in { -1, 1 } do
		glow:Add(
			Shape.slab({
				{ -0.1, 1.5 },
				{ 0.8, 1.5 },
				{ 0.35, 0.4 },
				{ 0.95, 0.4 },
				{ -0.4, -1.7 },
				{ -0.05, -0.2 },
				{ -0.75, -0.2 },
			}, 0.5, { colour = 0xFFE23D }),
			side * 1.7,
			0.4,
			0.2
		)
	end
	return { make.Craft.piece(out, "SmoothPlastic", { reflectance = 0.08 }), make.Craft.piece(glow, "Neon") }
end

-- A whirl that has made itself dizzy.
local function wind(make: Any): Any
	local Shape = make.Shape
	local out = Shape.new()
	for i, row in { { 0.9, 0.5 }, { 1.6, 1.7 }, { 2.4, 3.1 }, { 3.1, 4.7 }, { 2.7, 6.1 } } do
		out:Add(
			Shape.ball(Vector3.new(row[1] * 2, 1.7, row[1] * 1.8), 3)
				:Paint(if i % 2 == 0 then 0x7FF0D2 else 0xD9FFF2)
				:Soft(180)
				:Turn(0, 0, (i % 2 * 2 - 1) * 6),
			0.35 * math.sin(i * 2),
			row[2],
			0
		)
	end
	out:Add(
		Shape.tube(
			{ { 1.4, 6.6, 0 }, { 2, 7.8, 0 }, { 0.9, 8.6, 0 }, { 0.3, 7.8, 0 }, { 1, 7.4, 0 } },
			0.36,
			{ sides = 7, smooth = 3, colour = 0x3FD0AE, soft = 180 }
		)
	)
	look(Shape, out, 0.95, 4.9, 2.72, 0.66)
	smile(Shape, out, 4.1, 2.8, 0.45)
	return gloss(make, out, { reflectance = 0.08 })
end

-- ─── Who is waiting ───────────────────────────────────

local function pot(Shape: Any, colour: number): Any
	local out = Shape.lathe({
		{ 0, 0 },
		{ 2.4, 0 },
		{ 3, 3.2 },
		{ 3.5, 3.3 },
		{ 3.5, 4.2 },
		{ 2.9, 4.2 },
		{ 2.7, 3.7 },
		{ 0, 3.7 },
	}, { sides = 20, colour = colour, soft = 50 })
	out:Paint(function(_, y)
		return if y > 3.6 and y < 3.9 then 0x7A4A38 else colour
	end)
	return out
end

local function flower(up: boolean): Any
	return function(make: Any)
		local Shape = make.Shape
		local out = pot(Shape, 0xFF7F6B)
		local stem = if up
			then { { 0, 3.6, 0 }, { 0.5, 7.5, -0.3 }, { 0, 12, 0 } }
			else { { 0, 3.6, 0 }, { 0.3, 7.6, -0.4 }, { 0.5, 9.4, 1.2 }, { 0.5, 8.3, 3 } }
		out:Add(Shape.tube(stem, 0.42, { sides = 7, smooth = 4, colour = 0x4FB553, soft = 180 }))
		for _, side in { -1, 1 } do
			out:Add(
				Shape.ball(Vector3.new(3.2, 0.5, 1.5), 2)
					:Paint(0x66CC5F)
					:Soft(180)
					:Turn(0, 0, side * (if up then 30 else -32)),
				side * 1.8,
				if up then 7.6 else 5.8,
				-0.2
			)
		end
		local head = Shape.new()
		for i = 0, 11 do
			local a = i / 12 * TAU
			head:Add(
				Shape.ball(Vector3.new(1.5, 2.8, 0.6), 2)
					:Paint(if i % 2 == 0 then 0xFFD23C else 0xFFAE2E)
					:Soft(180)
					:Turn(if up then 0 else 38, 0, math.deg(a)),
				-math.sin(a) * (if up then 2.9 else 2.2),
				math.cos(a) * (if up then 2.9 else 2.2),
				if up then 0 else 0.5
			)
		end
		head:Add(Shape.ball(Vector3.new(4.2, 4.2, 1.8), 3):Paint(0x9A5A34):Soft(180), 0, 0, 0.1)
		if up then
			look(Shape, head, 0.85, 0.35, 0.92, 0.62)
			smile(Shape, head, -0.5, 1.05, 0.5)
		else
			for _, side in { -1, 1 } do
				head:Add(
					line(
						Shape,
						{ { side * 1.3, 0.3, 0.86 }, { side * 0.85, 0, 1 }, { side * 0.4, 0.3, 1 } },
						0.13,
						INK,
						4
					)
				)
			end
			smile(Shape, head, -0.9, 0.98, 0.35, true)
		end
		out:Add(
			head:Turn(if up then -8 else 42, 0, 0),
			if up then 0 else 0.5,
			if up then 12.4 else 7.9,
			if up then 0.5 else 3.4
		)
		return gloss(make, out, {})
	end
end

local WEDGE = { 0xFF5C6E, 0xFFD23C, 0x4CC9F0, 0xFF9AC4 }
local function brolly(up: boolean): Any
	return function(make: Any)
		local Shape = make.Shape
		local out = Shape.tube(
			{ { 0, 10, 0 }, { 0, 1.6, 0 }, { 0.4, 0.5, 0 }, { 1.4, 0.4, 0 }, { 1.8, 1.4, 0 } },
			0.36,
			{ sides = 8, smooth = 2, colour = 0xC97B3F, soft = 180 }
		)
		local roof = if up
			then Shape.lathe({
				{ 0, 12.4 },
				{ 2.4, 12 },
				{ 4.8, 10.6 },
				{ 6.6, 8 },
				{ 6.3, 8 },
				{ 4.6, 10.1 },
				{ 2.3, 11.4 },
				{ 0, 11.7 },
			}, { sides = 32, smooth = 1, colour = WHITE, soft = 180 })
			else Shape.lathe({
				{ 0, 12.4 },
				{ 0.5, 11.6 },
				{ 1.3, 8.4 },
				{ 1.7, 5.6 },
				{ 1.1, 3.8 },
				{ 1.5, 3 },
				{ 0, 3.2 },
			}, { sides = 24, smooth = 1, colour = WHITE, soft = 180 })
		roof:Paint(function(x, _, z)
			return WEDGE[math.floor((math.atan2(z, x) / TAU + 1) * 8) % 4 + 1]
		end)
		out:Add(roof)
		out:Add(Shape.ball(0.9, 2):Paint(GOLD):Soft(180), 0, 12.7, 0)
		if up then
			look(Shape, out, 1.3, 9.9, 5.15, 0.85)
			smile(Shape, out, 8.9, 5.95, 0.6)
		else
			for _, side in { -1, 1 } do
				out:Add(
					line(
						Shape,
						{ { side * 1.05, 6.9, 1.2 }, { side * 0.7, 6.6, 1.46 }, { side * 0.32, 6.9, 1.6 } },
						0.12,
						INK,
						4
					)
				)
			end
			smile(Shape, out, 5.8, 1.72, 0.32, true)
		end
		return gloss(make, out)
	end
end

-- There was somebody here. A carrot, two buttons, his scarf, and it is still warm.
local function puddle(make: Any): Any
	local Shape = make.Shape
	local rim = {}
	for i = 0, 25 do
		local a = i / 26 * TAU
		local far = 5 + 0.7 * math.sin(a * 3) + 0.5 * math.sin(a * 5 + 1)
		rim[i + 1] = { math.cos(a) * far, math.sin(a) * far }
	end
	local out = Shape.slab(rim, 0.36, { colour = 0x9FDCFF }):Soft(180):Turn(-90, 0, 0):Move(0, 0.2, 0)
	out:Add(
		Shape.lathe(
			{ { 0, 3.4 }, { 0.62, 0 }, { 0, -0.2 } },
			{ sides = 10, smooth = 1, colour = 0xFF8A2E, soft = 180 }
		)
			:Turn(0, 0, 76),
		0.8,
		0.9,
		1
	)
	for i = 0, 1 do
		out:Add(
			Shape.ball(Vector3.new(0.9, 0.4, 0.9), 2):Paint(INK):Soft(180),
			-1.6 + i * 1.2,
			0.5,
			-1.4 - i * 0.7
		)
	end
	out:Add(
		Shape.tube(
			{ { -4.4, 0.6, 2 }, { -2.6, 0.6, 3 }, { -0.6, 0.6, 2.4 }, { 0.8, 0.6, 3.4 }, { 3.2, 0.6, 2.8 } },
			0.55,
			{ sides = 7, smooth = 3, colour = RED, soft = 180 }
		)
	)
	for _, side in { -1, 1 } do
		out:Add(
			Shape.tube(
				{ { side * 3.6, 0.4, -1 }, { side * 5.4, 0.9, -2.4 }, { side * 6, 0.6, -3.8 } },
				0.2,
				{ sides = 5, smooth = 1, colour = 0x8E5A34 }
			)
		)
	end
	return gloss(make, out, { reflectance = 0.12 })
end

local function bot(up: boolean): Any
	return function(make: Any)
		local Shape = make.Shape
		local body = if up then 0xFF7FB2 else 0xB08FA8
		local trim = if up then 0x5CE0D8 else 0x7F9AA6
		local out = Shape.ball(Vector3.new(5.6, 5, 4), 4, 5):Paint(body):Soft(60):Move(0, 4, 0)
		local head = Shape.ball(Vector3.new(6.4, 4.4, 4.2), 4, 5):Paint(body):Soft(60)
		head:Add(Shape.ball(Vector3.new(5, 3, 0.8), 3, 5):Paint(0x2A2350):Soft(60), 0, 0, 1.9)
		for _, side in { -1, 1 } do
			head:Add(
				Shape.lathe(
					{ { 0, 0.6 }, { 0.9, 0.5 }, { 1.1, 0 }, { 0, 0 } },
					{ sides = 14, colour = trim, soft = 50 }
				)
					:Turn(0, 0, -side * 90),
				side * 3.1,
				0,
				0
			)
			out:Add(Shape.ball(Vector3.new(1.9, 1.5, 2.6), 3, 4):Paint(trim):Soft(60), side * 1.4, 0.75, 0.3)
			local arm = if up
				then { { side * 2.7, 4.8, 0 }, { side * 4.4, 5.6, 0.2 }, { side * 4.9, 7.6, 0.4 } }
				else { { side * 2.7, 4.8, 0 }, { side * 3.7, 3.6, 0.3 }, { side * 3.6, 1.8, 0.6 } }
			out:Add(Shape.tube(arm, 0.45, { sides = 7, smooth = 2, colour = trim, soft = 180 }))
			out:Add(Shape.ball(1.4, 2):Paint(GOLD):Soft(180), arm[3][1], arm[3][2], arm[3][3])
		end
		head:Add(
			Shape.tube(
				{ { 0, 2.1, 0 }, { if up then 0 else 0.9, 3.8, 0 } },
				0.2,
				{ sides = 6, colour = trim }
			)
		)
		local glow = Shape.new()
		if up then
			for _, side in { -1, 1 } do
				glow:Add(Shape.ball(Vector3.new(0.85, 1.2, 0.3), 2):Paint(0x9CFFE8), side * 1.1, 0.25, 2.3)
			end
			glow:Add(
				Shape.tube(
					{ { -0.6, -0.6, 2.32 }, { 0, -0.95, 2.34 }, { 0.6, -0.6, 2.32 } },
					0.13,
					{ sides = 5, smooth = 1, colour = 0x9CFFE8 }
				)
			)
			glow:Add(Shape.ball(1.1, 2):Paint(0xFFE23D), 0, 4.1, 0)
		else -- a battery with nothing in it
			head:Add(line(Shape, {
				{ -1.2, 0.6, 2.32 },
				{ 1, 0.6, 2.32 },
				{ 1, -0.6, 2.32 },
				{ -1.2, -0.6, 2.32 },
				{ -1.2, 0.6, 2.32 },
			}, 0.12, RED, 4))
			head:Add(Shape.ball(Vector3.new(0.3, 0.6, 0.2), 1):Paint(RED), 1.35, 0, 2.3)
			head:Add(Shape.ball(1.1, 2):Paint(0x7F7A8E):Soft(180), 1, 4, 0)
		end
		local tilt = if up then 0 else 16
		out:Add(head:Turn(tilt, 0, 0), 0, 8.2, if up then 0 else 0.5)
		if up then
			glow:Add(Shape.ball(Vector3.new(1.4, 1.3, 0.3), 2):Paint(0xFF5C6E), 0, -4, 2)
			return {
				make.Craft.piece(out, "SmoothPlastic", { reflectance = 0.06 }),
				make.Craft.piece(glow:Move(0, 8.2, 0), "Neon"),
			}
		end
		return gloss(make, out)
	end
end

-- Its nose to +y, its face to +z, its tail below; 9 wide.
local function kite(make: Any): Any
	local Shape = make.Shape
	local out = Shape.slab({ { 0, 6 }, { 4.4, 1.2 }, { 0, -5.4 }, { -4.4, 1.2 } }, 0.5, { colour = WHITE })
		:Soft(40)
	out:Paint(function(x, y)
		return if x > 0
			then (if y > 1.2 then 0xFF6FA8 else 0xFFD23C)
			else (if y > 1.2 then 0x4CC9F0 else 0x8E7BE8)
	end)
	look(Shape, out, 1.2, 1.7, 0.35, 0.8)
	smile(Shape, out, 0.5, 0.42, 0.55)
	local tail = {}
	for i = 0, 6 do
		tail[i + 1] = { 0.9 * math.sin(i * 1.5), -5.4 - i * 1.5, 0 }
	end
	out:Add(Shape.tube(tail, 0.16, { sides = 5, smooth = 2, colour = INK }))
	for i = 1, 5 do
		for _, side in { -1, 1 } do
			out:Add(
				Shape.ball(Vector3.new(1.6, 0.9, 0.5), 2)
					:Paint(WEDGE[i % 4 + 1])
					:Soft(180)
					:Turn(0, 0, side * 24),
				tail[i + 1][1] + side * 0.8,
				tail[i + 1][2],
				0
			)
		end
	end
	return gloss(make, out, {})
end

-- ─── What stands about ────────────────────────────────

-- A parachute that somebody has packed by sitting on it.
local function drift(make: Any): Any
	local Shape = make.Shape
	local out = Shape.puff({
		{ 0, 0.9, 0, 4.4 },
		{ -3.6, 0.2, 1.4, 3.2 },
		{ 3.8, 0.2, 0.8, 3.3 },
		{ 0.6, 0.2, -3.6, 3.2 },
		{ -0.8, 0.2, 3.8, 3 },
	}, { detail = 5, blend = 0.6, colour = WHITE }):Soft(180)
	out:Paint(function(x, _, z)
		return if math.floor((math.atan2(z, x) / TAU + 1) * 12) % 2 == 0 then 0xFF8A4C else 0xFFF6E0
	end)
	for i = 0, 4 do
		local a = i * 1.26
		out:Add(Shape.tube({
			{ math.cos(a) * 4.5, 2.6, math.sin(a) * 4.5 },
			{ math.cos(a) * 6.6, 1, math.sin(a) * 6.6 },
			{ math.cos(a + 0.2) * 8.2, 0.2, math.sin(a + 0.2) * 8.2 },
		}, 0.13, { sides = 4, smooth = 2, colour = 0xFFF6E0 }))
	end
	return gloss(make, out, {})
end

-- The islands of the lagoon, for pilots. One of them blushes.
local function map(make: Any): Any
	local Shape = make.Shape
	local out = Shape.ball(Vector3.new(15, 11, 0.7), 4, 9):Paint(0x7FD8F0):Soft(40):Move(0, 11, 0)
	out:Add(
		Shape.tube(
			{ { -7.6, 5.4, 0 }, { -7.6, 16.6, 0 }, { 7.6, 16.6, 0 }, { 7.6, 5.4, 0 } },
			0.55,
			{ closed = true, sides = 7, colour = 0xC97B3F, soft = 180 }
		)
	)
	for _, side in { -1, 1 } do
		out:Add(
			Shape.tube(
				{ { side * 5.6, 5.4, 0 }, { side * 6.6, 0, 1.6 } },
				0.45,
				{ sides = 6, colour = 0xC97B3F, soft = 180 }
			)
		)
	end
	for _, row in { { -4.6, 13.8, 1.8 }, { -5, 8.8, 1.3 }, { 0.4, 14.4, 1.2 }, { 5, 8.2, 1.4 } } do
		out:Add(
			Shape.ball(Vector3.new(row[3] * 2.3, row[3] * 1.7, 0.4), 2):Paint(0xFFE3A8):Soft(180),
			row[1],
			row[2],
			0.4
		)
		out:Add(
			Shape.ball(Vector3.new(row[3] * 1.6, row[3] * 1.1, 0.5), 2):Paint(0x6FCB6A):Soft(180),
			row[1],
			row[2],
			0.5
		)
	end
	out:Add(Shape.ball(Vector3.new(6.4, 4.2, 0.5), 3):Paint(0xFFE3A8):Soft(180), 1.8, 10.8, 0.4)
	out:Add(Shape.ball(Vector3.new(5.2, 3.2, 0.7), 3):Paint(0x9BE07A):Soft(180), 1.8, 10.9, 0.5)
	local face = Shape.new()
	look(Shape, face, 0.8, 0.3, 0, 0.5)
	smile(Shape, face, -0.45, 0.06, 0.26, true)
	out:Add(face, 1.8, 10.9, 0.84)
	return gloss(make, out, {})
end

local function bags(make: Any): Any
	local Shape = make.Shape
	local out = Shape.new()
	for i, row in
		{ { 0xFF7F6B, 7, 5, 0, 0 }, { 0x4CC9F0, 5.6, 3.8, 0.4, 5 }, { 0xFFD23C, 4, 2.6, -0.4, 8.8 } }
	do
		local bag =
			Shape.ball(Vector3.new(row[2], row[3], 3), 3, 7):Paint(row[1]):Soft(60):Move(0, row[3] / 2, 0)
		bag:Add(Shape.tube({
			{ -0.8, row[3], 0 },
			{ -0.7, row[3] + 0.7, 0 },
			{ 0.7, row[3] + 0.7, 0 },
			{ 0.8, row[3], 0 },
		}, 0.2, { sides = 6, smooth = 1, colour = INK }))
		bag:Add(
			Shape.ball(Vector3.new(1.5, 1.5, 0.3), 2):Paint(WEDGE[i % 4 + 1]):Soft(180),
			1.2,
			row[3] * 0.6,
			1.45
		)
		bag:Add(
			Shape.slab(Shape.Outline.star(5, 0.9, 0.45), 0.25, { colour = WHITE }),
			-1.4,
			row[3] * 0.4,
			1.5
		)
		out:Add(bag:Turn(0, i * 14 - 26, 0), row[4], row[5], 0)
	end
	return gloss(make, out)
end

local function cone(make: Any): Any
	local Shape = make.Shape
	local out = Shape.lathe({
		{ 0, 5.4 },
		{ 0.5, 5.3 },
		{ 0.75, 4 },
		{ 1.1, 2.6 },
		{ 1.7, 0.7 },
		{ 2.4, 0.6 },
		{ 2.4, 0 },
		{ 0, 0 },
	}, { sides = 20, colour = 0xFF8A2E, soft = 50 })
	out:Paint(function(_, y)
		return if y > 1.6 and y < 2.6 or y > 3.6 and y < 4.3 then WHITE else 0xFF8A2E
	end)
	return gloss(make, out)
end

local function plane(make: Any): Any
	local Shape = make.Shape
	local out = Shape.new()
	for _, side in { -1, 1 } do
		out:Add(
			Shape.slab(
				{ { 0, 5 }, { side * 3.4, -3.4 }, { side * 0.5, -3 } },
				0.24,
				{ colour = if side == 1 then 0xFFFFFF else 0xDCEBFF }
			):Turn(-90, 0, side * 14),
			0,
			1.7,
			0
		)
		out:Add(
			Shape.slab({ { 5, 0 }, { -3.2, 0.1 }, { -3, -1.6 } }, 0.2, { colour = 0xBBD3FF })
				:Turn(0, 90, side * 5),
			side * 0.12,
			1.7,
			0
		)
	end
	return gloss(make, out, {})
end

local function sock(make: Any): Any
	local Shape = make.Shape
	local out = Shape.tube({ { 0, 0, 0 }, { 0, 14, 0 } }, 0.42, { sides = 8, colour = WHITE, soft = 180 })
	out:Add(
		Shape.lathe(
			{ { 0, 0.8 }, { 2.4, 0.7 }, { 2.8, 0 }, { 0, 0 } },
			{ sides = 16, colour = BLUE, soft = 50 }
		)
	)
	local cloth = Shape.lathe({
		{ 1.7, 0 },
		{ 1.55, 2.4 },
		{ 1.3, 5 },
		{ 0.95, 7.6 },
		{ 0.8, 7.6 },
		{ 1.1, 5 },
		{ 1.4, 2 },
		{ 1.6, 0 },
	}, { sides = 18, smooth = 1, colour = WHITE, soft = 180 })
	cloth:Paint(function(_, y)
		return if math.floor(y / 1.55) % 2 == 0 then 0xFF6E4C else WHITE
	end)
	out:Add(cloth:Turn(0, 0, -78), 0.3, 13.2, 0)
	return gloss(make, out, {})
end

return {
	["airs/shell"] = big(shell),
	["airs/floor"] = big(floor),
	["airs/frame"] = frame,
	["airs/sky"] = big(sky),
	["airs/door1"] = door(-1),
	["airs/door2"] = door(1),
	["airs/pad"] = pad,
	["airs/sun"] = sun,
	["airs/rain"] = rain,
	["airs/snow"] = snow,
	["airs/storm"] = storm,
	["airs/wind"] = wind,
	["airs/flower"] = flower(false),
	["airs/flower_up"] = flower(true),
	["airs/brolly"] = brolly(false),
	["airs/brolly_up"] = brolly(true),
	["airs/puddle"] = puddle,
	["airs/bot"] = bot(false),
	["airs/bot_up"] = bot(true),
	["airs/kite"] = kite,
	["airs/drift"] = drift,
	["airs/map"] = map,
	["airs/bags"] = bags,
	["airs/cone"] = cone,
	["airs/plane"] = plane,
	["airs/sock"] = sock,
}
