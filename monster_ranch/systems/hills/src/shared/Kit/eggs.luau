--[[
	Uncle Floe's Hollow (shared/Eggs has its numbers): an igloo of felt with a knitted floor, warm as a pocket. Dome and floor are made in the
	frame of the cave: +z is the way out, the floor at 0. Everything else stands on y = 0, front +z; the lantern hangs from 0, 0, 0.
]]
local Skin = require(script.Parent.Parent.Skin)
local Eggs = require(script.Parent.Parent.Eggs)

type Any = any

local big, line, tidy = Skin.big, Skin.line, Skin.tidy
local TAU = 2 * math.pi
local WALL = Eggs.WALL + 1.4
local INK, WHITE = 0x3E2A50, 0xFFFCF4

local function plush(make: Any, shape: Any): Any
	return { make.Craft.piece(shape, "SmoothPlastic", { tile = "plush" }) }
end

-- Something round behind it: all that is there of a skin until it is here itself (a skin alone has no plain version).
local function seed(Shape: Any, out: Any, x: number, y: number, z: number): Any
	return out:Add(Shape.ball(2, 1):Paint(0xBFE0FF), x, y, z)
end

local function eyes(Shape: Any, out: Any, apart: number, y: number, z: number, size: number)
	for _, side in { -1, 1 } do
		out:Add(Shape.ball(Vector3.new(size, size * 1.25, size * 0.5), 2):Paint(INK), side * apart, y, z)
		out:Add(
			Shape.ball(size * 0.36, 1):Paint(WHITE),
			side * apart + size * 0.18,
			y + size * 0.3,
			z + size * 0.22
		)
		out:Add(
			Shape.ball(Vector3.new(size * 1.1, size * 0.6, size * 0.3), 1):Paint(0xFF8FA0):Soft(180),
			side * (apart + size * 1.1),
			y - size,
			z - size * 0.12
		)
	end
end

-- ─── The room ─────────────────────────────────────────

-- Cushions like blocks of snow, row over row up to the middle; low down they have the colour of the candle.
local SNOW = { 0x9CCBFF, 0xC3E2FF, 0xB5B4FA, 0xDDF0FF, 0x8FB9F5 }
local function dome(make: Any): Any
	local Shape = make.Shape
	local mix = Shape.Colour.mix
	local out = Shape.new()
	local ROWS = 8
	local function at(up: number): (number, number)
		local a = up * math.pi / 2
		return WALL * math.cos(a) ^ 0.55, -1 + 45 * math.sin(a) ^ 0.9
	end
	for row = 0, ROWS - 1 do
		local many = ({ 20, 20, 20, 18, 16, 12, 8, 5 })[row + 1]
		local r0, y0 = at(row / ROWS)
		local r1, y1 = at((row + 1) / ROWS)
		if row == ROWS - 1 then
			r1 = 0.03
		end
		for n = 0, many - 1 do
			local tone = SNOW[(n * 3 + row * 2) % #SNOW + 1]
			local from = (n + row % 2 / 2) / many
			local net = {}
			for i = 0, 4 do
				net[i] = {}
				for k = 0, 4 do
					local u, v = k / 4, i / 4
					local rim = (i == 0 or i == 4 or k == 0 or k == 4)
					local puff = if rim then 0 else 1.5
					local a = (from + u / many) * TAU
					local far = r0 + (r1 - r0) * v
					local y = y0 + (y1 - y0) * v
					-- Inward, and down where it is roof.
					local lean = (row + v) / ROWS
					net[i][k] = out:Vertex(
						math.cos(a) * math.max(0.02, far - puff * (1 - lean)),
						y - puff * lean,
						math.sin(a) * math.max(0.02, far - puff * (1 - lean))
					)
				end
			end
			for i = 0, 3 do
				for k = 0, 3 do
					local rim = i == 0 or i == 3 or k == 0 or k == 3
					local c = mix(tone, 0xFFB27A, 0.5 * math.clamp(1 - y0 / 18, 0, 1))
					out:Quad(
						net[i][k],
						net[i][k + 1],
						net[i + 1][k + 1],
						net[i + 1][k],
						if rim then mix(c, 0x5B6FD6, 0.35) else c,
						-1,
						0
					)
				end
			end
		end
	end
	local back = { { WALL + 1.2, -1.5 } }
	for i = 1, 10 do
		local far, y = at(i / 10)
		back[i + 1] = { if i == 10 then 0 else far + 0.9, y + 0.9 }
	end
	out:Add(Shape.lathe(back, { sides = 32, open = true, colour = 0x6D7FDA }):Flip())
	return plush(make, seed(Shape, tidy(out), 0, 52, 0):Soft(70):Calm(0.3))
end

-- One scarf, knitted round and round: every ring a row of stitches.
local WOOL = {
	0xE8505F,
	0xE8505F,
	0xFFF1D9,
	0xE8505F,
	0xE8505F,
	0x3E8FC9,
	0x3E8FC9,
	0xFFF1D9,
	0xF6B73C,
	0xF6B73C,
	0xFFF1D9,
}
local function floor(make: Any): Any
	local Shape = make.Shape
	local mix = Shape.Colour.mix
	local out = Shape.new()
	local before, many = nil, 0
	local RINGS = 24
	for ring = 0, RINGS do
		local far = ring / RINGS * 59.4
		local now = if ring <= 2 then 12 elseif ring <= 6 then 24 elseif ring <= 14 then 48 else 96
		local row = {}
		for k = 0, now - 1 do
			local a = k / now * TAU
			local r = math.max(0.03, far + (if k % 2 == 0 and ring > 0 and ring < RINGS then -1.15 else 0))
			row[k] = out:Vertex(math.cos(a) * r, 0.02 - 0.1 * (k % 2), math.sin(a) * r)
		end
		if before then
			local tone = WOOL[ring % #WOOL + 1]
			for k = 0, now - 1 do
				local c = if k % 2 == 0 then tone else mix(tone, 0x5A2A50, 0.16)
				local m = (k + 1) % now
				if many == now then
					out:Quad(before[k], before[m], row[m], row[k], c, -1, 0)
				elseif k % 2 == 0 then -- twice as many from here on
					local o = k // 2
					out:Triangle(before[o], row[k + 1], row[k], c, -1, 0)
					out:Triangle(before[o], before[(o + 1) % many], row[k + 1], c, -1, 0)
					out:Triangle(
						before[(o + 1) % many],
						row[(k + 2) % now],
						row[k + 1],
						mix(tone, 0x5A2A50, 0.16),
						-1,
						0
					)
				end
			end
		end
		before, many = row, now
	end
	if out:Volume() ~= 0 then
		local up = 0
		for _, y in (out:Corners() :: Any).y do
			up += y
		end
		if up < 0 then
			out:Flip()
		end
	end
	return plush(make, seed(Shape, tidy(out), 0, -5, 0):Calm(0.3))
end

-- A lantern with a warm window on each side; the flame is a thing of its own.
local function lantern(make: Any): Any
	local Shape = make.Shape
	local out = Shape.tube({ { 0, 12, 0 }, { 0, 0, 0 } }, 0.3, { sides = 5, colour = 0x8E5A34 })
	out:Add(
		Shape.lathe(
			{ { 0, 1 }, { 1.4, 0.4 }, { 4.8, -2.4 }, { 4.6, -3.2 }, { 0, -3.2 } },
			{ sides = 6, colour = 0xE8505F, soft = 40 }
		)
	)
	out:Add(
		Shape.lathe(
			{ { 0, -10.6 }, { 4.4, -10.6 }, { 4.8, -11.6 }, { 3, -12.4 }, { 0, -12.4 } },
			{ sides = 6, colour = 0xE8505F, soft = 40 }
		):Flip()
	)
	for i = 0, 5 do
		local a = i / 6 * TAU
		out:Add(Shape.tube({
			{ math.cos(a) * 4.2, -3, math.sin(a) * 4.2 },
			{ math.cos(a) * 4.2, -10.8, math.sin(a) * 4.2 },
		}, 0.4, { sides = 6, colour = 0xF6B73C, soft = 180 }))
	end
	out:Add(
		Shape.lathe(
			{ { 1.3, -10.6 }, { 1.4, -7.8 }, { 0, -7.6 } },
			{ sides = 12, colour = 0xFFF1D9, soft = 60 }
		)
	)
	return { make.Craft.piece(out, "SmoothPlastic") }
end

local function flame(make: Any): Any
	local Shape = make.Shape
	local out = Shape.lathe(
		{ { 0, -7.6 }, { 1.2, -6.8 }, { 1.3, -5.8 }, { 0.6, -4.5 }, { 0, -3.4 } },
		{ sides = 12, smooth = 2, colour = 0xFFB03A, soft = 180 }
	)
	return { make.Craft.piece(out, "Neon") }
end

-- His rocking chair, as large as a barn, with a cushion that nobody has ever sat on. 22 wide, 27 high. It rocks round 0, 0, 0.
local function chair(make: Any): Any
	local Shape = make.Shape
	local WOOD, DARK = 0xC97B3F, 0x9A5530
	local out = Shape.new()
	for _, side in { -1, 1 } do
		local x = side * 9.4
		out:Add(
			Shape.tube(
				{ { x, 2.6, -12 }, { x, 0.7, -6 }, { x, 0.3, 0 }, { x, 0.7, 6 }, { x, 2.6, 12 } },
				0.85,
				{ sides = 8, smooth = 3, colour = DARK, soft = 180 }
			)
		)
		out:Add(
			Shape.tube(
				{ { x, 0.6, 5.4 }, { x, 7, 6 }, { x, 12.4, 6.4 } },
				0.8,
				{ sides = 8, smooth = 2, colour = WOOD, soft = 180 }
			)
		)
		out:Add(
			Shape.tube(
				{ { x, 0.6, -4.6 }, { x, 8, -5.4 }, { x * 0.98, 18, -8 }, { x * 0.9, 25.6, -11 } },
				0.95,
				{ sides = 8, smooth = 3, colour = WOOD, soft = 180 }
			)
		)
		out:Add(
			Shape.tube(
				{ { x, 13, -6 }, { x, 13.2, 1 }, { x, 12.6, 7.4 } },
				1.15,
				{ sides = 8, smooth = 2, colour = DARK, soft = 180 }
			)
		)
		out:Add(Shape.ball(2.7, 2):Paint(0xF6B73C):Soft(180), x * 0.9, 26.6, -11.4)
	end
	for i = -2, 2 do
		out:Add(
			Shape.tube(
				{ { i * 3.4, 7, -5 }, { i * 3.3, 16, -7.8 }, { i * 3.1, 24, -10.6 } },
				0.55,
				{ sides = 7, smooth = 2, colour = WOOD, soft = 180 }
			)
		)
	end
	out:Add(
		Shape.tube(
			{ { -8.6, 24.4, -10.6 }, { 0, 26.4, -11.2 }, { 8.6, 24.4, -10.6 } },
			1.3,
			{ sides = 9, smooth = 3, colour = DARK, soft = 180 }
		)
	)
	out:Add(Shape.ball(Vector3.new(19.6, 2, 13), 3, 6):Paint(WOOD):Soft(180), 0, 6.2, 0.4)
	-- The cushion: knitted, still with its price on it.
	local cushion = Shape.ball(Vector3.new(17.6, 3.4, 12), 4, 4):Paint(0x3E8FC9):Soft(180)
	cushion:Paint(function(x, _, z)
		return if math.abs(x) > 8 or math.abs(z) > 5.4 then 0xFFF1D9 else 0x3E8FC9
	end)
	out:Add(cushion, 0, 7.8, 0.6)
	out:Add(line(Shape, { { 8, 8, 5.6 }, { 9.4, 7, 7 } }, 0.12, INK, 4))
	out:Add(Shape.ball(Vector3.new(2.6, 3.4, 0.3), 1, 5):Paint(WHITE):Turn(0, 0, 14), 9.8, 5.4, 7.2)
	return { make.Craft.piece(out:Calm(0.35), "SmoothPlastic") }
end

-- ─── Eggs and nests ───────────────────────────────────

-- A coil of wool with feathers in it, 15 wide.
local function nest(make: Any): Any
	local Shape = make.Shape
	local mix = Shape.Colour.mix
	local out = Shape.new()
	for ring = 0, 3 do
		local points = {}
		for i = 0, 17 do
			local a = i / 18 * TAU + ring
			local r = 5.9 + 0.55 * math.sin(a * 3 + ring * 2) + ({ 0.7, 1, 0.5, -0.1 })[ring + 1]
			points[i + 1] =
				{ math.cos(a) * r, 0.5 + ring * 0.72 + 0.25 * math.sin(a * 5 + ring), math.sin(a) * r }
		end
		out:Add(Shape.tube(points, 0.9, {
			closed = true,
			sides = 6,
			smooth = 1,
			colour = ({ 0xB9753F, 0xD99A54, 0xE8505F, 0xE9B878 })[ring + 1],
			soft = 180,
		}))
	end
	out:Add(
		Shape.lathe(
			{ { 0, 0.5 }, { 5.6, 0.9 } },
			{ sides = 16, open = true, colour = mix(0xFFF1D9, 0xE9B878, 0.4) }
		)
	)
	for i = 0, 6 do
		local a = i * 2.4
		out:Add(
			Shape.ball(Vector3.new(0.9, 0.4, 3.2), 2)
				:Paint(if i % 2 == 0 then WHITE else 0xBFE0FF)
				:Soft(180)
				:Turn(-40, math.deg(-a) + 60, 0),
			math.cos(a) * 6.8,
			2.8,
			math.sin(a) * 6.8
		)
	end
	return plush(make, out)
end

-- Round is 1 at the thickest; share 0 foot, 1 tip.
local function belly(share: number): (number, number)
	local a = share * math.pi
	return math.sin(a) * (1 - 0.16 * math.cos(math.pi - a)), 0.5 - 0.5 * math.cos(a)
end

local SHELL: { (number, number) -> number } = {
	function(_, v) -- stripes
		return ({ 0xFFF1D9, 0x4FB3E8, 0xFFF1D9, 0xF6B73C })[math.floor(v * 12) % 4 + 1]
	end,
	function(_, v) -- quite plain, a little too plain
		return if v > 0.02 then 0xFFFDF6 else 0xFFF1D9
	end,
	function(a, v) -- snow: stars on blue
		return if math.floor(a * 24) % 4 == math.floor(v * 16) % 4 and math.floor(v * 16) % 2 == 0
			then WHITE
			else 0x7BB6F2
	end,
	function(a, v) -- a zigzag that ticks
		return ({ 0xE8505F, 0xFFF1D9, 0x8E5ACF })[math.floor(v * 9 + math.abs((a * 8) % 1 - 0.5) * 2) % 3 + 1]
	end,
	function(a, v) -- spots
		local x, y = (a * 7 + math.floor(v * 7) * 0.5) % 1 - 0.5, (v * 7) % 1 - 0.5
		return if x * x + y * y < 0.1 then 0xFF9A3C else 0xFFE16B
	end,
	function(_, v) -- rings: one in the other in the other
		return ({ 0xFF8FB0, 0xFFC2D3, 0xFFE3EA })[math.floor(math.abs(v - 0.5) * 14) % 3 + 1]
	end,
}

local function egg(n: number): Any
	return function(make: Any)
		local Shape = make.Shape
		local out = Shape.new()
		local ROUND, RINGS = 32, 20
		local rows = {}
		for i = 0, RINGS do
			rows[i] = {}
			local r, y = belly(i / RINGS)
			for k = 0, ROUND - 1 do
				local a = k / ROUND * TAU
				rows[i][k] = out:Vertex(
					math.sin(a) * math.max(r, 0.004) * 4.4,
					0.5 + y * 10.6,
					math.cos(a) * math.max(r, 0.004) * 4.4
				)
			end
		end
		for i = 0, RINGS - 1 do
			for k = 0, ROUND - 1 do
				local m = (k + 1) % ROUND
				out:Quad(
					rows[i][k],
					rows[i][m],
					rows[i + 1][m],
					rows[i + 1][k],
					SHELL[n]((k + 0.5) / ROUND, (i + 0.5) / RINGS),
					-1,
					0
				)
			end
		end
		-- It sleeps in there; one sees it on the shell.
		for _, side in { -1, 1 } do
			local z = 4.32
			out:Add(
				line(
					Shape,
					{ { side * 1.75, 6.3, z - 0.32 }, { side * 1.2, 5.85, z }, { side * 0.6, 6.2, z + 0.05 } },
					0.2,
					INK,
					5
				)
			)
			out:Add(
				Shape.ball(Vector3.new(1, 0.6, 0.3), 1):Paint(0xFF8FA0):Soft(180),
				side * 2,
				5.1,
				z - 0.42
			)
		end
		out:Add(Shape.ball(6, 2):Paint(0xFFF1D9), 0, 5.4, 0)
		return { make.Craft.piece(tidy(out):Soft(180), "SmoothPlastic", { reflectance = 0.04 }) }
	end
end

-- The line it opens along: ink, a little outside of the shell.
local function crack(make: Any): Any
	local Shape = make.Shape
	local points = {}
	for i = 0, 27 do
		local a = i / 28 * TAU
		local y = 6.6 + (if i % 2 == 0 then 0.75 else -0.75)
		local best = 4.4
		for s = 0, 40 do
			local r, h = belly(s / 40)
			if math.abs(0.5 + h * 10.6 - y) < 0.25 then
				best = r * 4.4
			end
		end
		points[i + 1] = { math.sin(a) * (best + 0.08), y, math.cos(a) * (best + 0.08) }
	end
	return {
		make.Craft.piece(
			Shape.tube(points, 0.15, { closed = true, sides = 4, colour = INK }),
			"SmoothPlastic"
		),
	}
end

-- The lower half with its jagged edge. White, so that the clone says whose it was.
local function shell(make: Any): Any
	local Shape = make.Shape
	local out = Shape.new()
	local ROUND = 24
	for face = 1, 2 do
		local rows = {}
		for i = 0, 6 do
			rows[i] = {}
			local r, y = belly(i / 6 * 0.42)
			for k = 0, ROUND - 1 do
				local a = k / ROUND * TAU
				local up = if i == 6 then (if k % 2 == 0 then 1 else -0.3) else 0
				local wide = math.max(0.03, r * 4.4 - (if face == 2 then 0.25 else 0))
				rows[i][k] = out:Vertex(math.sin(a) * wide, 0.5 + y * 10.6 + up, math.cos(a) * wide)
			end
		end
		for i = 0, 5 do
			for k = 0, ROUND - 1 do
				local m = (k + 1) % ROUND
				if face == 1 then
					out:Quad(rows[i][k], rows[i][m], rows[i + 1][m], rows[i + 1][k], 0xFFFFFF, -1, 0)
				else
					out:Quad(rows[i + 1][k], rows[i + 1][m], rows[i][m], rows[i][k], 0xE6E0D8, -1, 0)
				end
			end
		end
	end
	return { make.Craft.piece(seed(Shape, tidy(out), 0, 1.6, 0), "SmoothPlastic") }
end

-- ─── Who was in there ─────────────────────────────────
-- 4 to 5 high, on y = 0, front +z.

-- 1: a chick of his own kind, in a scarf.
local function chick(make: Any): Any
	local Shape = make.Shape
	local mix = Shape.Colour.mix
	local out = Shape.puff(
		{ { 0, 1.8, 0, 1.8 }, { 0, 3.5, 0.1, 1.55 } },
		{ detail = 4, blend = 0.6, colour = 0x8C97B8 }
	)
	out:Paint(function(x, y, z)
		local face = (x * x) / 2.2 + (y - 3.4) ^ 2 / 1.5
		return if z > 0.5 and face < 0.75
			then WHITE
			elseif y > 3.6 then 0x4A4F78
			else mix(0xB9C3DC, 0x8C97B8, math.clamp(y / 3, 0, 1))
	end)
	out:Soft(180)
	eyes(Shape, out, 0.62, 3.65, (out:Front(0.62, 3.65) or 1.5), 0.5)
	out:Add(Shape.ball(Vector3.new(0.75, 0.45, 0.9), 2):Paint(0xFF9A3C):Soft(180), 0, 3.15, 1.65)
	local ring = {}
	for i = 0, 13 do
		local a = i / 14 * TAU
		ring[i + 1] = { math.sin(a) * 1.65, 2.5, math.cos(a) * 1.65 }
	end
	out:Add(Shape.tube(ring, 0.42, { closed = true, sides = 7, colour = 0xE8505F, soft = 180 }))
	out:Add(
		Shape.ball(Vector3.new(0.9, 2, 0.4), 2, 3):Paint(0xE8505F):Soft(180):Turn(-16, 0, -10),
		0.9,
		1.5,
		1.95
	)
	for _, side in { -1, 1 } do
		out:Add(
			Shape.ball(Vector3.new(0.6, 2, 1.1), 2):Paint(0x4A4F78):Soft(180):Turn(0, 0, side * 28),
			side * 1.9,
			2,
			0
		)
		out:Add(Shape.ball(Vector3.new(1.1, 0.5, 1.6), 2):Paint(0xFF9A3C):Soft(180), side * 0.75, 0.2, 0.7)
	end
	return plush(make, out:Calm(0.2))
end

-- 2: an egg, sunny side up. It does not know why everybody looks like that.
local function fried(make: Any): Any
	local Shape = make.Shape
	local rim = {}
	for i = 0, 17 do
		local a = i / 18 * TAU
		local r = 2.7 + 0.35 * math.sin(a * 3 + 1) + 0.25 * math.sin(a * 5)
		rim[i + 1] = { math.cos(a) * r, math.sin(a) * r }
	end
	local out = Shape.slab(rim, 0.7, { colour = 0xFFFDF6 }):Soft(180):Move(0, 3.2, 0)
	out:Add(Shape.ball(Vector3.new(3.2, 3.2, 2), 3):Paint(0xFFB52E):Soft(180), 0, 3.3, 0.5)
	eyes(Shape, out, 0.6, 3.55, 1.38, 0.46)
	out:Add(line(Shape, { { -0.3, 2.95, 1.48 }, { 0, 2.72, 1.5 }, { 0.3, 2.95, 1.48 } }, 0.09, INK, 4))
	for _, side in { -1, 1 } do
		out:Add(
			Shape.tube(
				{ { side * 0.8, 1, 0 }, { side * 0.85, 0.3, 0 } },
				0.24,
				{ sides = 6, colour = 0xFF9A3C, soft = 180 }
			)
		)
		out:Add(Shape.ball(Vector3.new(0.9, 0.4, 1.3), 2):Paint(0xFF9A3C):Soft(180), side * 0.85, 0.2, 0.3)
	end
	return { make.Craft.piece(out, "SmoothPlastic", { reflectance = 0.05 }) }
end

-- 3: a snowman, new.
local function snow(make: Any): Any
	local Shape = make.Shape
	local out = Shape.ball(3.7, 3):Paint(0xF4FAFF):Soft(180):Move(0, 1.7, 0)
	out:Add(Shape.ball(2.7, 3):Paint(0xFFFFFF):Soft(180), 0, 4, 0)
	eyes(Shape, out, 0.5, 4.3, 1.2, 0.42)
	out:Add(
		Shape.lathe({ { 0, 1.5 }, { 0.3, 0 }, { 0, 0 } }, { sides = 8, colour = 0xFF8A2E }):Turn(90, 0, 0),
		0,
		3.85,
		1.25
	)
	for i = 0, 1 do
		out:Add(Shape.ball(0.45, 1):Paint(INK), 0, 2.4 - i * 0.9, 1.75)
	end
	for _, side in { -1, 1 } do
		out:Add(
			Shape.tube(
				{ { side * 1.6, 2.2, 0 }, { side * 2.8, 3.1, 0.2 }, { side * 3.1, 3.9, 0.2 } },
				0.16,
				{ sides = 5, smooth = 2, colour = 0x8E5A34 }
			)
		)
		out:Add(Shape.ball(Vector3.new(1.3, 1.3, 1), 2):Paint(0xE8505F):Soft(180), side * 1.4, 4.2, 0)
	end
	out:Add(
		Shape.tube(
			{ { -1.45, 4.4, 0 }, { 0, 5.7, 0 }, { 1.45, 4.4, 0 } },
			0.2,
			{ sides = 6, smooth = 3, colour = 0xE8505F, soft = 180 }
		)
	)
	return plush(make, out)
end

-- 4: somebody's alarm clock. It has wings, and it is always five past.
local function clock(make: Any): Any
	local Shape = make.Shape
	local out = Shape.lathe(
		{ { 0, 1.1 }, { 1.7, 1.05 }, { 2.15, 0.8 }, { 2.3, 0 }, { 2, -0.9 }, { 0, -1.1 } },
		{ sides = 24, smooth = 1, colour = 0xE8505F, soft = 50 }
	)
		:Turn(90, 0, 0)
		:Move(0, 2.9, 0)
	out:Add(
		Shape.lathe(
			{ { 0, 0.25 }, { 1.7, 0.15 } },
			{ sides = 22, open = true, colour = 0xFFFDF6, soft = 180 }
		)
			:Turn(90, 0, 0),
		0,
		2.9,
		0.98
	)
	eyes(Shape, out, 0.62, 3.3, 1.22, 0.44)
	out:Add(line(Shape, { { 0, 2.7, 1.3 }, { 0, 4.1, 1.24 } }, 0.1, INK, 4))
	out:Add(line(Shape, { { 0, 2.7, 1.3 }, { 0.75, 3.5, 1.26 } }, 0.13, INK, 4))
	for _, side in { -1, 1 } do
		out:Add(
			Shape.lathe(
				{ { 0, 0.8 }, { 0.8, 0.45 }, { 1, 0 }, { 0, 0 } },
				{ sides = 14, smooth = 1, colour = 0xF6B73C, soft = 60 }
			):Turn(0, 0, -side * 32),
			side * 1.25,
			4.95,
			0
		)
		out:Add(
			Shape.tube(
				{ { side * 1.1, 1, 0 }, { side * 1.5, 0.2, 0.2 } },
				0.3,
				{ sides = 6, colour = 0xF6B73C, soft = 180 }
			)
		)
		for i = 0, 2 do
			out:Add(
				Shape.ball(Vector3.new(2 - i * 0.35, 0.65, 0.35), 2)
					:Paint(WHITE)
					:Soft(180)
					:Turn(0, 0, side * (30 - i * 26)),
				side * (3 - i * 0.1),
				3.5 - i * 0.55,
				-0.4
			)
		end
	end
	out:Add(Shape.ball(0.6, 1):Paint(0xF6B73C), 0, 5.4, 0)
	return { make.Craft.piece(out, "SmoothPlastic", { reflectance = 0.06 }) }
end

-- 5: a duck that is not coming out altogether, thank you.
local function duck(make: Any): Any
	local Shape = make.Shape
	local out = Shape.puff(
		{ { 0, 1.7, -0.1, 1.7 }, { 0, 3.4, 0.2, 1.4 } },
		{ detail = 4, blend = 0.5, colour = 0xFFD43E }
	):Soft(180)
	eyes(Shape, out, 0.6, 3.6, (out:Front(0.6, 3.6) or 1.5), 0.48)
	out:Add(Shape.ball(Vector3.new(1.3, 0.4, 1.1), 2):Paint(0xFF8A2E):Soft(180), 0, 3.05, 1.75)
	local cap = {}
	for k = 0, 15 do
		local a = k / 16 * TAU
		cap[k + 1] =
			{ math.sin(a) * 1.5, 4.1 + (if k % 2 == 0 then 0.35 else -0.25), 0.2 + math.cos(a) * 1.5 }
	end
	out:Add(
		Shape.lathe(
			{ { 0, 5.4 }, { 0.8, 5.1 }, { 1.35, 4.5 }, { 1.5, 4 } },
			{ sides = 16, smooth = 1, open = true, colour = 0xFFF6E0, soft = 180 }
		),
		0,
		0,
		0.2
	)
	out:Add(Shape.tube(cap, 0.13, { closed = true, sides = 4, colour = 0xFFFDF6 }))
	for _, side in { -1, 1 } do
		out:Add(
			Shape.ball(Vector3.new(0.6, 1.2, 1.7), 2):Paint(0xF6B73C):Soft(180):Turn(20, 0, side * 24),
			side * 1.7,
			1.9,
			-0.2
		)
		out:Add(Shape.ball(Vector3.new(1.1, 0.4, 1.5), 2):Paint(0xFF8A2E):Soft(180), side * 0.75, 0.2, 0.6)
	end
	return plush(make, out:Calm(0.2))
end

-- 6: a smaller egg. Of course.
local function again(make: Any): Any
	local Shape = make.Shape
	local out = Shape.lathe(
		{ { 0, 5 }, { 0.8, 4.7 }, { 1.5, 3.6 }, { 1.85, 2.2 }, { 1.5, 0.9 }, { 0.6, 0.3 }, { 0, 0.25 } },
		{ sides = 20, smooth = 2, colour = 0xFFC2D3, soft = 180 }
	)
	out:Paint(function(_, y)
		return ({ 0xFF8FB0, 0xFFE3EA })[math.floor(y * 1.4) % 2 + 1]
	end)
	eyes(Shape, out, 0.62, 2.9, 1.65, 0.5)
	out:Add(line(Shape, { { -0.3, 2.3, 1.84 }, { 0, 2.08, 1.88 }, { 0.3, 2.3, 1.84 } }, 0.1, INK, 4))
	for _, side in { -1, 1 } do
		out:Add(Shape.ball(Vector3.new(0.9, 0.5, 1.3), 2):Paint(0xD9477F):Soft(180), side * 0.75, 0.2, 0.4)
	end
	return { make.Craft.piece(out, "SmoothPlastic", { reflectance = 0.04 }) }
end

-- ─── What stands about ────────────────────────────────

-- A heap of down, white, one feather stuck in it; 17 across.
local function drift(make: Any): Any
	local Shape = make.Shape
	local out = Shape.puff({
		{ 0, 0.8, 0, 4.6 },
		{ -4, 0.2, 1.4, 3.6 },
		{ 4.2, 0.2, 0.8, 3.7 },
		{ 0.6, 0.2, -4, 3.6 },
		{ -0.8, 0.2, 4.2, 3.4 },
	}, { detail = 5, blend = 0.6, colour = 0xF6FAFF }):Soft(180)
	out:Paint(function(_, y)
		return Shape.Colour.mix(0xA9C8FA, 0xFFFFFF, math.clamp((y + 0.5) / 3.6, 0, 1))
	end)
	out:Add(
		Shape.ball(Vector3.new(1.5, 0.35, 4.6), 2):Paint(0x7BB6F2):Soft(180):Turn(-62, 30, 0),
		1.6,
		6,
		0.8
	)
	return plush(make, out)
end

local function globe(make: Any): Any
	local Shape = make.Shape
	local out = Shape.lathe(
		{ { 0, 2.2 }, { 3.4, 2.2 }, { 4, 1.2 }, { 4.4, 0 }, { 0, 0 } },
		{ sides = 20, colour = 0x8E5A34, soft = 50 }
	)
	out:Add(Shape.ball(Vector3.new(6, 1.6, 6), 2):Paint(WHITE):Soft(180), 0, 2.9, 0)
	out:Add(Shape.lathe({ { 0, 2.2 }, { 1.5, 0 }, { 0, 0 } }, { sides = 9, colour = 0x4CB87A }), 0, 3.4, 0)
	out:Add(Shape.lathe({ { 0, 1.9 }, { 1.1, 0 }, { 0, 0 } }, { sides = 9, colour = 0x66CF90 }), 0, 4.7, 0)
	out:Add(Shape.ball(0.7, 1):Paint(0xFFD43E), 0, 6.7, 0)
	return {
		make.Craft.piece(out, "SmoothPlastic"),
		make.Craft.piece(
			Shape.ball(7.8, 3):Paint(0xDDF0FF):Soft(180):Move(0, 5.4, 0),
			"Glass",
			{ transparency = 0.7, tile = false }
		),
	}
end

local function mitten(make: Any): Any
	local Shape = make.Shape
	local out = Shape.ball(Vector3.new(4.4, 2, 6), 3):Paint(0x3E8FC9):Soft(180):Move(0, 1, 0.6)
	out:Paint(function(x, _, z)
		return if math.abs(x) + math.abs(z - 0.8) < 1.3 then WHITE else 0x3E8FC9
	end)
	out:Add(
		Shape.ball(Vector3.new(1.8, 1.5, 3.2), 2):Paint(0x3E8FC9):Soft(180):Turn(0, 40, 0),
		2.4,
		0.9,
		-0.2
	)
	out:Add(Shape.ball(Vector3.new(4.2, 2.3, 1.8), 2, 3):Paint(0xFFF1D9):Soft(180), 0, 1.1, -2.7)
	return plush(make, out)
end

local function skis(make: Any): Any
	local Shape = make.Shape
	local out = Shape.new()
	for _, side in { -1, 1 } do
		out:Add(Shape.tube({
			{ side * 1.4, 0, 0 },
			{ side * 1.1, 12, -1.6 },
			{ side * 0.9, 15.4, -1.4 },
			{ side * 0.8, 17, 0 },
		}, 0.75, { sides = 7, smooth = 3, colour = if side == 1 then 0xE8505F else 0xF6B73C, soft = 180 }))
		out:Add(Shape.ball(Vector3.new(2, 1.6, 1.2), 2, 3):Paint(INK):Soft(180), side * 1.25, 6, -0.2)
	end
	return { make.Craft.piece(out, "SmoothPlastic", { reflectance = 0.03 }) }
end

-- How to sit: volume one to four.
local function books(make: Any): Any
	local Shape = make.Shape
	local out = Shape.new()
	for i, tone in { 0xE8505F, 0x3E8FC9, 0xF6B73C, 0x4CB87A } do
		local book = Shape.ball(Vector3.new(6.4, 1.5, 4.8), 2, 7):Paint(tone):Soft(60)
		book:Add(Shape.ball(Vector3.new(6, 1, 4.9), 2, 7):Paint(0xFFF6E0):Soft(60), 0.35, 0, 0)
		out:Add(book:Turn(0, i * 23 - 50, 0), 0, i * 1.45 - 0.7, 0)
	end
	return { make.Craft.piece(out, "SmoothPlastic") }
end

local kit: Any = {
	["eggs/dome"] = big(dome),
	["eggs/floor"] = big(floor),
	["eggs/lantern"] = lantern,
	["eggs/flame"] = flame,
	["eggs/chair"] = big(chair),
	["eggs/nest"] = nest,
	["eggs/crack"] = crack,
	["eggs/shell"] = shell,
	["eggs/drift"] = drift,
	["eggs/globe"] = globe,
	["eggs/mitten"] = mitten,
	["eggs/skis"] = skis,
	["eggs/books"] = books,
	["eggs/hatch1"] = chick,
	["eggs/hatch2"] = fried,
	["eggs/hatch3"] = snow,
	["eggs/hatch4"] = clock,
	["eggs/hatch5"] = duck,
	["eggs/hatch6"] = again,
}
for n = 1, #Eggs.List do
	kit["eggs/egg" .. n] = egg(n)
end
return kit
