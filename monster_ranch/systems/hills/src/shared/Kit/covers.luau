--[[
	Granny Bun's Hollow (shared/Covers has its numbers): inside her coat of leaves, under a canopy, on warm boards. Walls, roof, floor and the nine
	covers are made in the frame of the cave: +z is the way out, the floor at 0. A flat blanket hangs from 0, 0, 0 down, front +z. Everything
	else stands on y = 0, front +z.
]]
local Skin = require(script.Parent.Parent.Skin)
local Covers = require(script.Parent.Parent.Covers)

type Any = any

local big, line, tidy = Skin.big, Skin.line, Skin.tidy
local TAU = 2 * math.pi
local WALL, ROOF = Covers.WALL + 1.4, Covers.ROOF
local INK, WHITE = 0x3E2A50, 0xFFFCF4

local function plush(make: Any, shape: Any): Any
	return { make.Craft.piece(shape, "SmoothPlastic", { tile = "plush" }) }
end

-- Something round behind it: all that is there of a skin until it is here itself (a skin alone has no plain version).
local function seed(Shape: Any, out: Any, x: number, y: number, z: number): Any
	return out:Add(Shape.ball(2, 1):Paint(0xF2B640), x, y, z)
end

-- ─── The room ─────────────────────────────────────────

-- Her leaves from the inside, row under row, each tip a little in front of the one below it.
local LEAF = { 0x7FB548, 0xA7CB55, 0x5E9A4C, 0xC4D86A }
local function walls(make: Any): Any
	local Shape = make.Shape
	local mix = Shape.Colour.mix
	local out = Shape.new()
	local MANY, COLS, TALL = 20, 6, 9.4
	for row = 0, 4 do
		local top = 45 - row * TALL
		for n = 0, MANY - 1 do
			local from = (n + row % 2 / 2) / MANY * TAU
			local tone = LEAF[(n * 3 + row * 2) % #LEAF + 1]
			local deep = mix(tone, 0x2F6B4A, 0.6)
			local rows = {}
			for i = 0, 3 do
				rows[i] = {}
				local down = i / 3
				for k = 0, COLS do
					local u = k / COLS * 2 - 1
					local a = from + (u * 1.34 + 1) / 2 / MANY * TAU
					local long = TALL * 1.5 * (1 - 0.42 * math.abs(u) ^ 1.6)
					local far = WALL + 1.4 - 2.6 * down ^ 1.4 - 0.9 * (1 - u * u) * down
					rows[i][k] = out:Vertex(math.cos(a) * far, top - long * down, math.sin(a) * far)
				end
			end
			for i = 0, 2 do
				for k = 0, COLS - 1 do
					local rib = k == COLS / 2 - 1 or k == COLS / 2
					local c = mix(deep, tone, (i + 0.6) / 2.6)
					out:Quad(
						rows[i + 1][k],
						rows[i + 1][k + 1],
						rows[i][k + 1],
						rows[i][k],
						if rib then mix(c, 0xE9F2A8, 0.45) else c,
						-1,
						0
					)
				end
			end
		end
	end
	-- Behind them it is dark green.
	out:Add(
		Shape.lathe(
			{ { WALL + 1.5, 50 }, { WALL + 1.5, -1 } },
			{ sides = 40, open = true, colour = 0x3F7A45 }
		)
			:Flip()
	)
	return plush(make, seed(Shape, tidy(out), 0, 8, -WALL - 4):Calm(0.3))
end

-- A canopy: pleats of cream and rose, up to where the moon hangs.
local function roof(make: Any): Any
	local Shape = make.Shape
	local mix = Shape.Colour.mix
	local out = Shape.new()
	local FOLDS, RINGS = 28, 9
	local rows = {}
	for i = 0, RINGS do
		rows[i] = {}
		local share = i / RINGS
		local far = 58.6 * (1 - share) + 1.2
		for k = 0, FOLDS * 4 - 1 do
			local a = k / (FOLDS * 4) * TAU
			local fold = (0.5 + 0.5 * math.cos(k / 4 * TAU)) * 2.2 * (1 - share * 0.8)
			local y = ROOF - 6 + 14 * share ^ 1.5 - fold - 3 * math.sin(share * math.pi)
			rows[i][k] = out:Vertex(math.cos(a) * far, y, math.sin(a) * far)
		end
	end
	for i = 0, RINGS - 1 do
		for k = 0, FOLDS * 4 - 1 do
			local m = (k + 1) % (FOLDS * 4)
			local tone = if (k + 2) // 4 % FOLDS % 2 == 0 then 0xFFE9C9 else 0xF58FA3
			out:Quad(
				rows[i][k],
				rows[i][m],
				rows[i + 1][m],
				rows[i + 1][k],
				mix(tone, 0xC9476B, 0.3 * (1 - i / RINGS)),
				-1,
				0
			)
		end
	end
	return plush(make, seed(Shape, tidy(out), 0, ROOF + 14, 0):Calm(0.3))
end

-- Boards, warm as honey, worn where people walk.
local BOARD = { 0xE8A35A, 0xD98E48, 0xF0B66E, 0xCF7F40, 0xE39A52 }
local function floor(make: Any): Any
	local Shape = make.Shape
	local mix = Shape.Colour.mix
	local out = Shape.new()
	local BROAD = 6.4
	for n = -9, 9 do
		local x0, x1 = n * BROAD - BROAD / 2 + 0.14, n * BROAD + BROAD / 2 - 0.14
		local most = math.max(math.abs(x0), math.abs(x1))
		local edge = 59.4
		if math.min(math.abs(x0), math.abs(x1)) < edge then
			local far = math.sqrt(math.max(16, edge * edge - math.min(most, edge - 1) ^ 2)) + 3
			local cut = (n * 7 % 5 - 2) * 9
			for part = 1, 2 do
				local z0, z1 = if part == 1 then -far else cut + 0.14, if part == 1 then cut - 0.14 else far
				local tone = BOARD[(n * 2 + part * 3) % #BOARD + 1]
				for i = 0, 5 do
					local a, b = z0 + (z1 - z0) * i / 6, z0 + (z1 - z0) * (i + 1) / 6
					local dark = 0.35 * math.clamp((math.sqrt(n * n * BROAD * BROAD + a * a) - 34) / 26, 0, 1)
					out:Quad(
						out:Vertex(x0, -0.05, a),
						out:Vertex(x0, -0.05, b),
						out:Vertex(x1, -0.05, b),
						out:Vertex(x1, -0.05, a),
						mix(mix(tone, 0xFFC98A, i * 7 % 3 * 0.12), 0x9A4F3E, dark),
						-1,
						0
					)
				end
				-- Two wooden pegs at each end, and an eye in some.
				for _, z in { z0 + 1.4, z1 - 1.4 } do
					for _, x in { x0 + 1.3, x1 - 1.3 } do
						if x * x + z * z < 54 * 54 then
							out:Add(Shape.ball(Vector3.new(0.8, 0.3, 0.8), 1):Paint(0x8A4A2E), x, -0.02, z)
						end
					end
				end
			end
		end
	end
	-- What is between them.
	local under = Shape.lathe({ { 0, -0.5 }, { 60, -0.5 } }, { sides = 30, open = true, colour = 0x6E3528 })
	out:Add(under)
	return { make.Craft.piece(out, "SmoothPlastic", { tile = "plush" }) }
end

-- Her moon is the lamp: a fat crescent with a face, asleep, on a ribbon; 13 tall, hangs from 0, 0, 0.
local function moon(make: Any): Any
	local Shape = make.Shape
	local points = {}
	for i = 0, 14 do
		local a = math.rad(58 + i / 14 * 244)
		points[i + 1] = { math.cos(a) * 4.7, -8 + math.sin(a) * 4.7, 0 }
	end
	local glow = Shape.tube(points, function(t)
		return 0.25 + 2.1 * math.sin(math.clamp(t, 0, 1) * math.pi) ^ 0.8
	end, { sides = 12, smooth = 1, colour = 0xFFC247, soft = 180 })
	local more = Shape.tube(
		{ { 0, 14, 0 }, { 0, 0, 0 }, { -0.6, -3.4, 0 } },
		0.22,
		{ sides = 5, smooth = 2, colour = 0xE8566F }
	)
	more:Add(Shape.ball(Vector3.new(3.4, 1.5, 1), 2):Paint(0xE8566F):Soft(180):Turn(0, 0, 24), 1.4, -2.6, 0)
	more:Add(Shape.ball(Vector3.new(3.4, 1.5, 1), 2):Paint(0xE8566F):Soft(180):Turn(0, 0, -24), -1.8, -2.6, 0)
	for _, z in { -1, 1 } do -- one sees it from both sides
		more:Add(
			line(
				Shape,
				{ { -6.1, -6.9, z * 2.15 }, { -5.2, -7.7, z * 2.4 }, { -4.2, -7.2, z * 2.3 } },
				0.3,
				INK,
				5
			)
		)
		more:Add(
			line(
				Shape,
				{ { -5.1, -9.9, z * 2.1 }, { -4.3, -10.4, z * 2.1 }, { -3.6, -9.8, z * 2 } },
				0.24,
				INK,
				5
			)
		)
		more:Add(Shape.ball(Vector3.new(1.4, 0.9, 0.4), 1):Paint(0xFF9D7A):Soft(180), -5.6, -8.8, z * 2.25)
	end
	return { make.Craft.piece(glow, "Neon"), make.Craft.piece(more, "SmoothPlastic") }
end

-- ─── The oven ─────────────────────────────────────────

-- As round as a bun, 22 wide, 26 high with its pipe; the mouth glows and buns come out of it. Its eyes are a piece of their own.
local function oven(make: Any): Any
	local Shape = make.Shape
	local mix = Shape.Colour.mix
	-- Tiles, blue and white, as grandmothers have them: one for each face.
	local out = Shape.new()
	local ROUND, RINGS = 30, 13
	local rows = {}
	for k = 0, RINGS do
		rows[k] = {}
		local b = (k / RINGS - 0.5) * math.pi
		local far, y = math.cos(b) ^ 0.62, 9.6 + 10.4 * math.sign(math.sin(b)) * math.abs(math.sin(b)) ^ 0.85
		for n = 0, ROUND - 1 do
			local a = n / ROUND * TAU
			rows[k][n] = out:Vertex(math.sin(a) * far * 11, y, math.cos(a) * far * 9.6)
		end
	end
	for k = 0, RINGS - 1 do
		for n = 0, ROUND - 1 do
			local m = (n + 1) % ROUND
			local tone = if k < 2 then 0xB6623F elseif (n // 2 + k // 2) % 2 == 0 then 0x5C97E0 else 0xFFF6E4
			if k >= RINGS - 1 then
				tone = 0xF2B640
			end
			out:Quad(rows[k][n], rows[k][m], rows[k + 1][m], rows[k + 1][n], tone, -1, 0)
		end
	end
	out = tidy(out):Soft(180)
	local function front(x: number, y: number): number
		return (out:Front(x, y)) or 8
	end
	local ring, fire = {}, Shape.new()
	for i = 0, 19 do
		local a = i / 20 * TAU
		local x, y = math.cos(a) * 5.6, 6 + math.sin(a) * 4.2
		ring[i + 1] = { x, y, front(x, y) + 0.4 }
	end
	local z = front(0, 6)
	fire:Add(Shape.ball(Vector3.new(10.4, 7.6, 1.6), 3):Paint(0xFF9A3C):Soft(180), 0, 6, z - 0.35)
	fire:Paint(function(x, y)
		return mix(0xFFE08A, 0xFF6A2B, math.clamp(math.sqrt(x * x + (y - 5) ^ 2) / 5, 0, 1))
	end)
	local more =
		Shape.tube(ring, 0.95, { closed = true, sides = 8, smooth = 1, colour = 0xC96A3E, soft = 180 })
	for _, side in { -1, 1 } do
		more:Add(
			Shape.ball(Vector3.new(3, 2, 0.8), 2):Paint(0xFF9DAE):Soft(180),
			side * 7.6,
			9.6,
			front(side * 7.4, 9.6) + 0.2
		)
		more:Add(Shape.ball(Vector3.new(4.4, 2.6, 4.4), 2):Paint(0xB6623F):Soft(180), side * 6, 0.4, 3)
	end
	-- A pipe with a bend, up into the canopy, and a kettle on its head.
	more:Add(
		Shape.tube(
			{ { -4, 16, -2 }, { -4, 22, -2 }, { -5.5, 26, -4 }, { -5.5, 38, -5 } },
			1.5,
			{ sides = 10, smooth = 3, colour = 0x8E99B8, soft = 180 }
		)
	)
	local kettle = Shape.ball(Vector3.new(6, 4.6, 6), 3):Paint(0xE8566F):Soft(180)
	kettle:Add(Shape.ball(Vector3.new(2.6, 1, 2.6), 2):Paint(0xFFD25C):Soft(180), 0, 2.2, 0)
	kettle:Add(
		Shape.tube(
			{ { 2.4, -0.4, 0 }, { 4.2, 0.6, 0 }, { 4.8, 2, 0 } },
			0.55,
			{ sides = 7, smooth = 2, colour = 0xE8566F, soft = 180 }
		)
	)
	kettle:Add(
		Shape.tube(
			{ { -2, 1.6, 0 }, { -1.6, 4, 0 }, { 1.6, 4, 0 }, { 2, 1.6, 0 } },
			0.35,
			{ sides = 6, smooth = 3, colour = 0x7A3B2E, soft = 180 }
		)
	)
	more:Add(kettle, 3.4, 20.6, 0)
	out:Add(more)
	return {
		make.Craft.piece(out:Calm(0.35), "SmoothPlastic", { reflectance = 0.04 }),
		make.Craft.piece(fire, "Neon"),
	}
end

local function eyes(glad: boolean): Any
	return function(make: Any)
		local Shape = make.Shape
		local out = Shape.new()
		for _, side in { -1, 1 } do
			local x, y, z = side * 4.3, 13.4, 9.2
			if glad then
				out:Add(
					line(
						Shape,
						{ { x - 1.6, y - 0.4, z }, { x, y + 1.1, z + 0.4 }, { x + 1.6, y - 0.4, z } },
						0.42,
						INK,
						6
					)
				)
			else
				out:Add(Shape.ball(Vector3.new(3.1, 3.7, 1.4), 3):Paint(INK):Soft(180), x, y, z - 0.1)
				out:Add(Shape.ball(Vector3.new(1.1, 1.3, 0.5), 2):Paint(WHITE), x + 0.55, y + 0.75, z + 0.5)
				out:Add(Shape.ball(Vector3.new(0.5, 0.6, 0.4), 1):Paint(WHITE), x - 0.7, y - 0.9, z + 0.48)
			end
		end
		return { make.Craft.piece(out, "SmoothPlastic") }
	end
end

-- ─── Nine blankets ────────────────────────────────────

-- What it looks like at u, v (-1..1 across, -1..1 down): a square of cloth, one tone for each cell.
local function diamond(u: number, v: number, many: number): number
	return math.abs((u * many) % 2 - 1) + math.abs((v * many) % 2 - 1)
end
local CLOTH: { (number, number) -> number } = {
	function(u, v) -- night: stars
		return if diamond(u, v, 3) < 0.45
			then 0xFFE27A
			elseif diamond(u + 1 / 3, v + 1 / 3, 3) < 0.24 then 0xBFD0FF
			else 0x3A4196
	end,
	function(_, v) -- fluff: soft stripes
		return ({ 0xA8E6CF, 0xFFF7E2, 0x7FD3C3, 0xFFF7E2 })[math.floor((v + 1) * 5) % 4 + 1]
	end,
	function(u, v) -- film: black and white, holes along both sides
		return if math.abs(u) > 0.74
			then (if math.floor((v + 1) * 7) % 2 == 0 and math.abs(u) < 0.9 then 0xFFF7E2 else 0x2B2530)
			elseif math.abs((v * 2) % 1 - 0.5) > 0.42 then 0x2B2530
			else ({ 0xD8D2C4, 0x9C978E, 0xBDB7AB })[math.floor((v + 1) * 2) % 3 + 1]
	end,
	function(u, v) -- foil: folded gold and silver
		local n = math.floor((u + v + 2) * 2.5) + math.floor((u - v + 2) * 2.5)
		return if n % 2 == 0 then 0xF6C445 else 0xE9EEF7
	end,
	function(u, v) -- paint: broad strokes
		return ({ 0xFF6B7C, 0xFFA24A, 0xFFD84F, 0x77D989, 0x5BB4F5, 0xA98BF0 })[math.clamp(
			math.floor((u + 1) * 3 + 0.35 * math.sin(v * 7)),
			0,
			5
		) + 1]
	end,
	function(u, v) -- clay: a zigzag as on a pot
		local n = math.floor((v + 1) * 5 + math.abs((u * 3) % 2 - 1) * 1.4)
		return ({ 0xC8643C, 0xF3C48A, 0x8E3F2F, 0xE89A5B })[n % 4 + 1]
	end,
	function(u, v) -- jelly: waves
		return ({ 0x36C6C9, 0x8CF0DE, 0x5B9BF0 })[math.floor((v + 1) * 5 + 0.7 * math.sin(u * 8)) % 3 + 1]
	end,
	function(u, v) -- toon: spots with a line of ink
		local d = math.sqrt(((u * 1.5) % 1 - 0.5) ^ 2 + ((v * 1.5) % 1 - 0.5) ^ 2)
		return if d < 0.27 then 0xF0433A elseif d < 0.38 then 0x1B1B2F else 0xFFE36B
	end,
	function(u, v) -- plush: patches
		return ({ 0xF59BBB, 0xFFF3E0, 0xB39DE6, 0xFBD46D, 0xA5D6A0 })[(math.floor((u + 1) * 3) * 2 + math.floor(
			(v + 1) * 3
		) * 3) % 5 + 1]
	end,
}
local HEM = { 0xFFE27A, 0xFFFCF4, 0xF2B021, 0xFFFFFF, 0xFFFCF4, 0x8E3F2F, 0xFFFFFF, 0x1B1B2F, 0xE23F56 }

-- As it lies over the heap: n of them under and with it. Its corners reach the boards, one of them where one takes it (Covers.CORNERS).
local function cover(n: number): Any
	return function(make: Any)
		local Shape = make.Shape
		local mix = Shape.Colour.mix
		local out = Shape.new()
		local MANY = 33
		local corner = Covers.CORNERS[n]
		local turned = math.atan2(corner.x, corner.z) - math.pi / 4
		local c, s = math.cos(turned), math.sin(turned)
		local HALF = 18.6 + n * 0.12
		local rows = {}
		for i = 0, MANY do
			rows[i] = {}
			for k = 0, MANY do
				local u, v = i / MANY * 2 - 1, k / MANY * 2 - 1
				-- The hem runs in and out.
				local wave = 1
					+ 0.05 * math.sin(u * 9 + n) * math.abs(v) ^ 3
					+ 0.05 * math.sin(v * 9 + n * 2) * math.abs(u) ^ 3
				local px, pz = u * HALF * wave, v * HALF * wave
				local x, z = px * c + pz * s, -px * s + pz * c
				local fold = 0.3
					* math.sin(math.atan2(z, x) * 11 + n * 1.7)
					* math.clamp((math.sqrt(x * x + z * z) - 10) / 12, 0, 1)
				rows[i][k] = out:Vertex(x, math.max(0.1 + n * 0.05, Covers.mound(x, z, n) + 0.12 + fold), z)
			end
		end
		for i = 0, MANY - 1 do
			for k = 0, MANY - 1 do
				local u, v = (i + 0.5) / MANY * 2 - 1, (k + 0.5) / MANY * 2 - 1
				local edge = i == 0 or k == 0 or i == MANY - 1 or k == MANY - 1
				out:Quad(
					rows[i][k],
					rows[i][k + 1],
					rows[i + 1][k + 1],
					rows[i + 1][k],
					if edge then HEM[n] else mix(CLOTH[n](u, v), 0xFFFFFF, 0.04),
					-1,
					0
				)
			end
		end
		return plush(make, seed(Shape, out, 0, -4, 0):Calm(0.25))
	end
end

-- As it hangs on the wall: 17 wide, 19 long, over a rod. Only its front is there.
local function flat(n: number): Any
	return function(make: Any)
		local Shape = make.Shape
		local out = Shape.new()
		local ACROSS, DOWN = 31, 34
		local rows = {}
		for i = 0, DOWN do
			rows[i] = {}
			for k = 0, ACROSS do
				local u, v = k / ACROSS * 2 - 1, i / DOWN
				local z = 0.7 * math.sin(u * 8 + n) * (0.25 + v)
				rows[i][k] = out:Vertex(u * 8.5, -v * 19 - 0.5 * math.cos(u * 8 + n) * v, z)
			end
		end
		for i = 0, DOWN - 1 do
			for k = 0, ACROSS - 1 do
				local u, v = (k + 0.5) / ACROSS * 2 - 1, (i + 0.5) / DOWN * 2 - 1
				local edge = i == 0 or k == 0 or i == DOWN - 1 or k == ACROSS - 1
				out:Quad(
					rows[i][k],
					rows[i + 1][k],
					rows[i + 1][k + 1],
					rows[i][k + 1],
					if edge then HEM[n] else CLOTH[n](u, v),
					-1,
					0
				)
			end
		end
		out:Add(
			Shape.tube({ { -10, 0, 0 }, { 10, 0, 0 } }, 0.5, { sides = 7, colour = 0xB6623F, soft = 180 })
		)
		for _, side in { -1, 1 } do
			out:Add(Shape.ball(1.7, 2):Paint(0xF2B640):Soft(180), side * 10, 0, 0)
		end
		return plush(make, out:Calm(0.25))
	end
end

-- The corner of the uppermost, with a tassel: here one takes it. 5 across.
local function corner(make: Any): Any
	local Shape = make.Shape
	local out = Shape.ball(3, 3):Paint(0xE23F56):Soft(180):Move(0, 1.6, 0)
	for i = 0, 9 do
		local a = i / 10 * TAU
		out:Add(Shape.tube({
			{ math.cos(a) * 0.8, 1, 0.8 + math.sin(a) * 0.5 },
			{ math.cos(a) * 1.5, 0.7 + math.sin(a) * 0.4, 3 },
			{ math.cos(a) * 2, 0.5 + math.max(0, math.sin(a)) * 0.5, 5 },
		}, 0.42, { sides = 5, smooth = 2, colour = if i % 2 == 0 then 0xFFD25C else 0xFFF3E0, soft = 180 }))
	end
	out:Add(
		Shape.tube(
			{ { -1.3, 1.9, 0.5 }, { 0, 1.5, 1.4 }, { 1.3, 1.9, 0.5 } },
			0.35,
			{ sides = 6, smooth = 2, colour = 0xF2B021 }
		)
	)
	return plush(make, out)
end

-- ─── What stands about ────────────────────────────────

-- A bun that is awake, 6 across, front +z, and knows it is warm.
local function bun(make: Any): Any
	local Shape = make.Shape
	local mix = Shape.Colour.mix
	local out = Shape.puff(
		{ { 0, 2.9, 0, 2.9 }, { 0, 2.3, 0, 3.2 } },
		{ detail = 4, blend = 0.6, colour = 0xF2B04A }
	)
		:Scale(1, 0.85, 1)
	out:Paint(function(x, y, z)
		local a, far = math.atan2(z, x), math.sqrt(x * x + z * z)
		local tone = mix(0xFFEBC0, 0xEE9A2E, math.clamp((y - 0.6) / 3, 0, 1))
		return if y > 3.9 and math.sin(a + far * 2.4) > 0.6 then mix(tone, 0xB9601C, 0.6) else tone
	end)
	out:Soft(180)
	for _, side in { -1, 1 } do
		local z = out:Front(side * 1.15, 2.6) or 2.8
		out:Add(Shape.ball(Vector3.new(0.85, 1.05, 0.4), 2):Paint(INK), side * 1.15, 2.6, z)
		out:Add(Shape.ball(0.3, 1):Paint(WHITE), side * 1.15 + 0.17, 2.85, z + 0.2)
		out:Add(
			Shape.ball(Vector3.new(0.95, 0.5, 0.3), 1):Paint(0xFF8C8C):Soft(180),
			side * 1.9,
			1.85,
			(out:Front(side * 1.9, 1.85) or 2.5)
		)
		out:Add(Shape.ball(Vector3.new(1.3, 0.8, 1.5), 2):Paint(0xD9822E):Soft(180), side * 1.3, 0.25, 1)
	end
	local z = (out:Front(0, 2) or 3) + 0.06
	out:Add(line(Shape, { { -0.42, 2.05, z }, { 0, 1.75, z + 0.04 }, { 0.42, 2.05, z } }, 0.12, INK, 4))
	return { make.Craft.piece(out:Calm(0.2), "SmoothPlastic", { reflectance = 0.03 }) }
end

local function slipper(make: Any): Any
	local Shape = make.Shape
	local out = Shape.puff(
		{ { 0, 1.1, 0, 1.7 }, { 0, 1.6, 2.4, 2.1 }, { 0, 1, -2.6, 1.5 } },
		{ detail = 4, blend = 0.6, colour = 0xE8566F }
	)
	out:Paint(function(_, y, z)
		return if y < 0.2 then 0xB6623F elseif z < 1 and y > 0.9 then 0xFFF3E0 else 0xF0708A
	end)
	out:Soft(180)
	for _, side in { -1, 1 } do -- they are bunnies too
		out:Add(
			Shape.ball(Vector3.new(0.9, 3.4, 0.7), 2):Paint(0xF9E4DC):Soft(180):Turn(-24, 0, -side * 14),
			side * 0.95,
			4.4,
			1.8
		)
		out:Add(Shape.ball(0.5, 1):Paint(INK), side * 0.75, 2.4, 4.35)
	end
	out:Add(Shape.ball(Vector3.new(0.7, 0.5, 0.5), 1):Paint(0xFF8FA8), 0, 1.9, 4.75)
	return plush(make, out)
end

-- Her hot-water bottle in its knitted coat.
local function bottle(make: Any): Any
	local Shape = make.Shape
	local out = Shape.ball(Vector3.new(7, 9, 2.8), 3, 3):Paint(0xFFFFFF):Soft(180):Move(0, 4.6, 0)
	out:Paint(function(_, y)
		return ({ 0xE8566F, 0xFFF3E0, 0xE8566F, 0x5C97E0 })[math.floor(y / 1.15) % 4 + 1]
	end)
	out:Add(Shape.tube({ { 0, 8.6, 0 }, { 0, 10.4, 0 } }, 1.2, { sides = 10, colour = 0xFFF3E0, soft = 180 }))
	out:Add(Shape.ball(Vector3.new(3.2, 1.1, 2.2), 2, 3):Paint(0xF2B021):Soft(180), 0, 10.8, 0)
	for _, side in { -1, 1 } do
		out:Add(
			line(
				Shape,
				{ { side * 1.7, 5.8, 1.4 }, { side * 1.2, 5.45, 1.48 }, { side * 0.7, 5.8, 1.46 } },
				0.16,
				INK,
				4
			)
		)
	end
	out:Turn(-14, 0, 0)
	return plush(make, out)
end

local function cup(make: Any): Any
	local Shape = make.Shape
	local out = Shape.lathe(
		{ { 0, 0.5 }, { 2, 0 }, { 2.9, 1.2 }, { 3.2, 3.8 }, { 2.8, 3.8 }, { 2.5, 3.1 }, { 0, 3.1 } },
		{ sides = 20, smooth = 1, colour = 0xFFF6E4, soft = 60 }
	)
	out:Paint(function(x, y, z)
		return if y > 3.02 and x * x + z * z < 6.6
			then 0x9A5A34
			elseif y > 1.6 and y < 2.6 then 0x5C97E0
			else 0xFFF6E4
	end)
	out:Add(
		Shape.tube(
			{ { 2.9, 3, 0 }, { 4.6, 2.8, 0 }, { 4.4, 1.2, 0 }, { 2.7, 1, 0 } },
			0.4,
			{ sides = 7, smooth = 3, colour = 0xFFF6E4, soft = 180 }
		)
	)
	return { make.Craft.piece(out, "SmoothPlastic", { reflectance = 0.05 }) }
end

local function cushion(make: Any): Any
	local Shape = make.Shape
	local out = Shape.ball(Vector3.new(11, 5, 11), 4, 3):Paint(0xF58FA3):Soft(180):Move(0, 2.4, 0)
	out:Paint(function(x, _, z)
		return if math.max(math.abs(x), math.abs(z)) > 4.5
			then 0xF2B640
			elseif (x // 3 + z // 3) % 2 == 0 then 0xF58FA3
			else 0xFFD9DF
	end)
	out:Add(Shape.ball(Vector3.new(1.6, 0.8, 1.6), 2):Paint(0xF2B640):Soft(180), 0, 4.8, 0)
	return plush(make, out)
end

local kit: Any = {
	["covers/walls"] = big(walls),
	["covers/roof"] = big(roof),
	["covers/floor"] = big(floor),
	["covers/moon"] = moon,
	["covers/oven"] = big(oven),
	["covers/eyes"] = eyes(false),
	["covers/eyes_glad"] = eyes(true),
	["covers/corner"] = corner,
	["covers/bun"] = bun,
	["covers/slipper"] = slipper,
	["covers/bottle"] = bottle,
	["covers/cup"] = cup,
	["covers/cushion"] = cushion,
}
for n = 1, Covers.MANY do
	kit["covers/cover" .. n] = cover(n)
	kit["covers/flat" .. n] = flat(n)
end
return kit
