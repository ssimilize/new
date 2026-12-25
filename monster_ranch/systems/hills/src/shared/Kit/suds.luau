--[[
	Mizzle's Hollow (shared/Wash has its numbers): where clouds are washed. Felt and stitches. What belongs to the room is made in the frame of the
	cave: +z is the way out, the floor at 0. The machine stands on y = 0 with its front in z = 0; its drum turns round 0. Everything else stands on
	y = 0, front +z.
]]
local Skin = require(script.Parent.Parent.Skin)
local Wash = require(script.Parent.Parent.Wash)

type Any = any

local big, line, tidy = Skin.big, Skin.line, Skin.tidy
local TAU = 2 * math.pi
local WALL, ROOF, M = Wash.WALL + 1.4, Wash.ROOF, Wash.MACHINE
local INK, WHITE = 0x3E2A50, 0xFFFCF4
local RAINBOW = { 0xFF6B7C, 0xFFA24A, 0xFFD84F, 0x77D989, 0x5BB4F5, 0xA98BF0 }

local function plush(make: Any, shape: Any): Any
	return { make.Craft.piece(shape, "SmoothPlastic", { tile = "plush" }) }
end

-- Something round behind it: all that is there of a skin until it is here itself (a skin alone has no plain version).
local function seed(Shape: Any, out: Any, x: number, y: number, z: number): Any
	return out:Add(Shape.ball(2, 1):Paint(0xB7A0F5), x, y, z)
end

-- ─── The room ─────────────────────────────────────────

-- Quilted: every diamond a cushion, a button where four of them meet.
local function walls(make: Any): Any
	local Shape = make.Shape
	local mix = Shape.Colour.mix
	local out = Shape.new()
	local ROUND, RINGS, TALL = 96, 16, 46
	local rows = {}
	local function puff(k: number, i: number): number
		local u, v = k / ROUND * 12, i / RINGS * 4
		return math.abs(math.sin((u + v / 2) * math.pi) * math.sin((u - v / 2) * math.pi)) ^ 0.5
	end
	for i = 0, RINGS do
		rows[i] = {}
		for k = 0, ROUND - 1 do
			local a = k / ROUND * TAU
			local far = WALL + 1.6 - 2.6 * puff(k, i)
			rows[i][k] = out:Vertex(math.cos(a) * far, -2 + i / RINGS * TALL, math.sin(a) * far)
		end
	end
	for i = 0, RINGS - 1 do
		for k = 0, ROUND - 1 do
			local m = (k + 1) % ROUND
			out:Quad(rows[i][m], rows[i + 1][m], rows[i + 1][k], rows[i][k], 0xFFFFFF, -1, 0)
		end
	end
	out:Paint(function(x, y, z)
		local deep = math.clamp((math.sqrt(x * x + z * z) - WALL + 1) / 2.6, 0, 1)
		local tone = mix(0x4F8BE8, 0xB7A0F5, math.clamp(y / 40, 0, 1))
		return mix(tone, 0x2F4FA8, 0.55 * deep ^ 2)
	end)
	return plush(make, seed(Shape, out, 0, 8, -WALL - 2):Calm(0.3))
end

-- What holds the lining: a thread that shines, stitch by stitch through the valleys of the quilt, and a button where two of them cross.
local BUTTONS = { 0xFF7F9E, 0xFFC94D, 0x6FD9A0, 0x67B9FF, 0xC29BFF, 0xFF9D5C }
local function seams(make: Any): Any
	local Shape = make.Shape
	local mix = Shape.Colour.mix
	local thread, buttons = Shape.new(), Shape.new()
	local ROUND, RINGS, TALL, FAR = 96, 16, 46, WALL + 0.35
	-- side: across the stitch, along the wall; deep: into the room.
	local function at(k: number, i: number, side: number, deep: number): number
		local a, far = k / ROUND * TAU + side / FAR, FAR - deep
		return thread:Vertex(math.cos(a) * far, -2 + i / RINGS * TALL, math.sin(a) * far)
	end
	for n = 0, 11 do
		for way = -1, 1, 2 do
			for i = 1, RINGS - 1 do
				local k = n * 8 + way * i
				if i < 6 and (k + way * 0.5 - 24) % ROUND < 2.4 then
					continue -- there is the way out
				end
				-- A ridge of two faces.
				local colour = mix(0xFFB84A, 0x8FA6FF, i / RINGS)
				local rows = {}
				for e, u in { 0.2, 0.8 } do
					local kk, ii = k + way * u, i + u
					rows[e] = { at(kk, ii, 0.55, 0), at(kk, ii, 0, 0.5), at(kk, ii, -0.55, 0) }
				end
				local low, up = rows[1], rows[2]
				thread:Quad(low[1], up[1], up[2], low[2], colour, -1, 0)
				thread:Quad(low[2], up[2], up[3], low[3], colour, -1, 0)
			end
		end
	end
	for v = 1, 3 do
		for n = 0, 11 do
			local a = (n + v % 2 * 0.5) / 12 * TAU -- every other row stands between those of the last one
			local one = Shape.lathe(
				{ { 0, 0.5 }, { 1.15, 0.55 }, { 1.55, 0.95 }, { 2.1, 0.6 }, { 1.9, -0.2 } },
				{ sides = 9, colour = BUTTONS[(n + v * 2) % #BUTTONS + 1], soft = 60 }
			)
			for hole = 0, 3 do
				local b = hole / 4 * TAU + 0.785
				one:Add(
					Shape.box(Vector3.new(0.42, 0.1, 0.42), { colour = INK }),
					math.cos(b) * 0.55,
					0.56,
					math.sin(b) * 0.55
				)
			end
			-- Its face into the room.
			local y = -2 + v * 4 / RINGS * TALL
			buttons:Add(
				one:Turn(90, 0, 0)
					:Turn(0, -math.deg(a) - 90, 0)
					:Move(math.cos(a) * (FAR - 0.4), y, math.sin(a) * (FAR - 0.4))
			)
		end
	end
	return {
		make.Craft.piece(thread, "Neon"),
		make.Craft.piece(buttons, "SmoothPlastic", { reflectance = 0.06 }),
	}
end

-- Over it all the belly of a cloud; it hangs down in heaps.
local function roof(make: Any): Any
	local Shape = make.Shape
	local mix = Shape.Colour.mix
	local out = Shape.new()
	local ROUND, RINGS = 72, 20
	local rows = {}
	-- Round heaps, and smaller ones on them: smooth, or the mesh tears where they meet.
	local function heap(x: number, z: number): number
		local a = 0.5 + 0.5 * math.sin(x * 0.17 + 1.3 * math.sin(z * 0.09)) * math.cos(z * 0.18 + 0.7)
		local b = 0.5 + 0.5 * math.sin(x * 0.33 + 2) * math.sin(z * 0.31 + 0.12 * x)
		return 7 * a ^ 0.7 + 2.4 * b
	end
	for i = 0, RINGS do
		rows[i] = {}
		local far = 58.4 * (1 - i / RINGS) + 0.02
		for k = 0, ROUND - 1 do
			local a = k / ROUND * TAU
			local x, z = math.cos(a) * far, math.sin(a) * far
			rows[i][k] = out:Vertex(x, ROOF + 5 - heap(x, z) - 5 * (far / 58) ^ 4, z)
		end
	end
	for i = 0, RINGS - 1 do
		for k = 0, ROUND - 1 do
			local m = (k + 1) % ROUND
			out:Quad(rows[i][k], rows[i][m], rows[i + 1][m], rows[i + 1][k], 0xFFFFFF, -1, 0)
		end
	end
	out:Paint(function(_, y)
		return mix(0xF3E9FF, 0x7F74E0, math.clamp((y - ROOF + 3) / 8, 0, 1))
	end)
	return plush(make, seed(Shape, tidy(out), 0, ROOF + 12, 0):Soft(180):Calm(0.2))
end

-- Squares of felt, each a little cushion, sewn together with red thread. A square net, five steps to a patch, so that seams are straight.
local PATCH = { 0xFFE3B0, 0x8FCBFF, 0xFF9DBB, 0xFFF1D6, 0xB9A2FF, 0xFFD166, 0xA6E8C0 }
local function floor(make: Any): Any
	local Shape = make.Shape
	local mix = Shape.Colour.mix
	local out = Shape.new()
	local STEP, HALF, EDGE = 2.6, 23, 58.6
	local rows = {}
	for i = -HALF, HALF do
		rows[i] = {}
		for k = -HALF, HALF do
			local x, z = i * STEP, k * STEP
			local far = math.sqrt(x * x + z * z)
			if far > EDGE + STEP * 1.5 then
				continue
			elseif far > EDGE then -- its last ring lies on the wall
				x, z = x / far * EDGE, z / far * EDGE
			end
			local under = z < M.z + 1 and math.abs(x) < M.wide or z < Wash.TONGUE.from and math.abs(x) < 7.8
			local u, v = math.abs((x / 13) % 1 - 0.5) * 2, math.abs((z / 13) % 1 - 0.5) * 2
			local puff = 0.35 * (math.max(u, v) ^ 6)
			rows[i][k] = out:Vertex(x, (if under then 0.4 else Wash.height(x, z)) - puff, z)
		end
	end
	for i = -HALF, HALF - 1 do
		for k = -HALF, HALF - 1 do
			local a, b, c, d = rows[i][k], rows[i][k + 1], rows[i + 1][k + 1], rows[i + 1][k]
			if a and b and c and d then
				local n = (math.floor(i / 5) * 2 + math.floor(k / 5) * 3) % #PATCH + 1
				out:Quad(a, b, c, d, PATCH[n], -1, 0)
			end
		end
	end
	out:Paint(function(x, _, z, _, _, _, colour)
		local far = math.sqrt(x * x + z * z)
		return mix(colour, 0x6E8BE8, 0.45 * math.clamp((far - 46) / 13, 0, 1))
	end)
	-- The thread, one stitch after the other: flat, two triangles each.
	local thread = Shape.new()
	for n = -4, 4 do
		for t = -21, 20 do
			local a, b = n * 13, t * 2.6 + 0.5
			for way = 1, 2 do
				local function at(across: number, along: number): number
					local x, z = a + across, b + along
					if way == 2 then
						x, z = z, x
					end
					return thread:Vertex(x, Wash.height(x, z) - 0.22, z)
				end
				local far = math.sqrt(a * a + b * b)
				local x, z = if way == 1 then a else b, if way == 1 then b else a
				if far < 50 and not (z < Wash.TONGUE.from + 2 and math.abs(x) < M.wide) then
					local p, q, r, u = at(-0.28, 0), at(-0.28, 1.6), at(0.28, 1.6), at(0.28, 0)
					if way == 1 then
						thread:Quad(p, q, r, u, 0xE23F56, -1, 0)
					else
						thread:Quad(u, r, q, p, 0xE23F56, -1, 0)
					end
				end
			end
		end
	end
	out:Add(thread)
	return plush(make, seed(Shape, tidy(out), 0, -5, 0):Calm(0.3))
end

-- ─── The machine ──────────────────────────────────────

local function outline(a: number): (number, number)
	local c, s = math.cos(a), math.sin(a)
	return M.wide * math.sign(c) * math.abs(c) ^ 0.42, M.tall / 2 * (1 + math.sign(s) * math.abs(s) ^ 0.42)
end

local function machine(make: Any): Any
	local Shape = make.Shape
	local mix = Shape.Colour.mix
	local out = Shape.new()
	local ROUND, RINGS = 60, 9
	local rows = {}
	for i = 0, RINGS + 1 do
		local s = math.min(1, i / RINGS)
		rows[i] = {}
		for k = 0, ROUND - 1 do
			local a = k / ROUND * TAU
			local ox, oy = outline(a)
			local ix, iy = math.cos(a) * M.r, M.y + math.sin(a) * M.r
			local z = 0.2 + 1.6 * math.sin(math.min(1, s * 1.15) * math.pi) ^ 0.8 - 3 * s ^ 7
			rows[i][k] = out:Vertex(ix + (ox - ix) * s, iy + (oy - iy) * s, if i > RINGS then -M.deep else z)
		end
	end
	for i = 0, RINGS do
		for k = 0, ROUND - 1 do
			local m = (k + 1) % ROUND
			out:Quad(rows[i][k], rows[i + 1][k], rows[i + 1][m], rows[i][m], 0xFFD25C, -1, 0)
		end
	end
	out:Paint(function(_, y, z)
		return if z < -2.9 then 0xF0A93C else mix(0xFFC04A, 0xFFE58A, math.clamp(y / 30, 0, 1))
	end)
	-- Its lip, and red stitches round it.
	local lip = {}
	for i = 0, 27 do
		local a = i / 28 * TAU
		lip[i + 1] = { math.cos(a) * (M.r + 0.4), M.y + math.sin(a) * (M.r + 0.4), 0.7 }
		if i % 2 == 0 then
			out:Add(
				Shape.ball(Vector3.new(1.5, 0.45, 0.4), 1):Paint(0xE23F56):Turn(0, 0, math.deg(a) + 90),
				math.cos(a) * (M.r + 2.6),
				M.y + math.sin(a) * (M.r + 2.6),
				1.75
			)
		end
	end
	out:Add(Shape.tube(lip, 1.15, { closed = true, sides = 8, smooth = 1, colour = 0xFFFCF4, soft = 180 }))
	-- Cheeks, a drawer for soap that is its fringe, two feet.
	for _, side in { -1, 1 } do
		out:Add(Shape.ball(Vector3.new(4.6, 3.2, 1), 2):Paint(0xFF9DAE):Soft(180), side * 13.2, 17.5, 1.1)
		out:Add(Shape.ball(Vector3.new(6, 3, 6), 2):Paint(0xE58F2E):Soft(180), side * 11.5, 0.6, -2)
	end
	out:Add(Shape.ball(Vector3.new(6.6, 3.4, 1.4), 3, 4):Paint(0x7CC4FF):Soft(180), 0, 28, 0.2)
	out:Add(Shape.ball(Vector3.new(3, 0.9, 0.9), 2):Paint(WHITE):Soft(180), 0, 28, 1.1)
	return { make.Craft.piece(out:Calm(0.35), "SmoothPlastic", { tile = "plush", reflectance = 0.02 }) }
end

-- Two dials: open and curious, or going round and round. In the frame of the machine.
local function eyes(busy: boolean): Any
	return function(make: Any)
		local Shape = make.Shape
		local out = Shape.new()
		for _, side in { -1, 1 } do
			local one = Shape.lathe(
				{ { 0, 1.3 }, { 2.9, 1.15 }, { 3.9, 0.5 }, { 4.1, -0.6 } },
				{ sides = 26, smooth = 1, open = true, colour = WHITE, soft = 180 }
			):Turn(90, 0, 0)
			if busy then
				local points = {}
				for i = 0, 26 do
					local a, r = i * 0.62, 0.2 + i * 0.115
					points[i + 1] = { math.cos(a) * r * side, math.sin(a) * r, 1.42 - 0.03 * r * r / 3 }
				end
				one:Add(Shape.tube(points, 0.34, { sides = 6, smooth = 1, colour = INK }))
			else
				one:Add(Shape.ball(Vector3.new(4.7, 5.4, 1), 3):Paint(INK):Soft(180), -side * 0.4, -0.3, 1.15)
				one:Add(
					Shape.ball(Vector3.new(3.4, 2.4, 0.5), 2):Paint(0x6A4FA8):Soft(180),
					-side * 0.4,
					-1.6,
					1.42
				)
				one:Add(Shape.ball(Vector3.new(1.7, 1.9, 0.5), 2):Paint(WHITE), -side * 0.4 + 0.9, 0.9, 1.6)
				one:Add(Shape.ball(Vector3.new(0.8, 0.9, 0.5), 1):Paint(WHITE), -side * 0.4 - 1.1, -1.4, 1.62)
			end
			out:Add(one, side * 8.4, 25.2, 1.5)
		end
		return { make.Craft.piece(out, "SmoothPlastic") }
	end
end

-- Pink felt from its mouth down to the floor: the way in. In the frame of the cave.
local function tongue(make: Any): Any
	local Shape = make.Shape
	local mix = Shape.Colour.mix
	local out = Shape.new()
	local ACROSS, ALONG = 10, 12
	local rows = {}
	for i = 0, ALONG do
		local t = i / ALONG
		local z = M.z - 1 + t * (Wash.TONGUE.from + 1.6 - M.z)
		local wide = 6.3 * math.sqrt(1 - math.max(0, (t - 0.72) / 0.28) ^ 2 * 0.98)
		rows[i] = {}
		for k = 0, ACROSS do
			local x = (k / ACROSS * 2 - 1) * wide
			rows[i][k] = out:Vertex(x, Wash.height(x, z) + 0.12 - 0.25 * math.exp(-x * x), z)
		end
	end
	for i = 0, ALONG - 1 do
		for k = 0, ACROSS - 1 do
			out:Quad(rows[i][k], rows[i + 1][k], rows[i + 1][k + 1], rows[i][k + 1], 0xFF7F9C, -1, 0)
		end
	end
	out:Paint(function(x)
		return mix(0xD94D78, 0xFF8FA8, math.clamp(math.abs(x) / 2, 0, 1))
	end)
	return plush(make, seed(Shape, tidy(out), 0, -2, Wash.TONGUE.from))
end

-- Turns round z, its mouth at z = 0. One looks into it.
local function drum(make: Any): Any
	local Shape = make.Shape
	local mix = Shape.Colour.mix
	local out = Shape.new()
	local ROUND, RINGS = 36, 7
	local rows = {}
	for i = 0, RINGS do
		rows[i] = {}
		for k = 0, ROUND - 1 do
			local a = k / ROUND * TAU
			local r = if i <= 4 then M.r - 0.1 else (M.r - 0.1) * (RINGS - i) / 3
			local fin = if i > 0 and i < 5 then 1.7 * math.max(0, math.cos(a * 3)) ^ 24 else 0
			rows[i][k] = out:Vertex(
				math.cos(a) * (r - fin),
				math.sin(a) * (r - fin),
				if i <= 4 then -i * 3 else -12 - (i - 4) * 0.3
			)
		end
	end
	for i = 0, RINGS - 1 do
		for k = 0, ROUND - 1 do
			local m = (k + 1) % ROUND
			out:Quad(rows[i][m], rows[i + 1][m], rows[i + 1][k], rows[i][k], 0x8FE0D2, -1, 0)
		end
	end
	out:Paint(function(x, y, z)
		local r = math.sqrt(x * x + y * y)
		local swirl = math.sin(math.atan2(y, x) * 3 + r * 0.7)
		return if z < -11.8
			then (if swirl > 0 then 0x5BC7C0 else 0xBFF3E8)
			else mix(0xA8EFE2, 0x3FA5AE, -z / 13)
	end)
	out:Add(Shape.ball(Vector3.new(4, 4, 1.6), 2):Paint(0xFFD25C):Soft(180), 0, 0, -12.4)
	return { make.Craft.piece(tidy(out), "SmoothPlastic", { reflectance = 0.08 }) }
end

-- The round window, its hinge at 0, 0, 0; it reaches to +x. Shut it stands in z = 0, the hinge Wash.MACHINE.hinge left of the middle.
local HINGE = M.hinge
local function door(make: Any): Any
	local Shape = make.Shape
	local ring = {}
	for i = 0, 27 do
		local a = i / 28 * TAU
		ring[i + 1] = { HINGE + math.cos(a) * M.r, math.sin(a) * M.r, 1.6 }
	end
	local out = Shape.tube(ring, 1, { closed = true, sides = 8, smooth = 1, colour = 0x7CC4FF, soft = 180 })
	out:Add(Shape.ball(Vector3.new(1.6, 4, 1.8), 2):Paint(0xFF6F91):Soft(180), HINGE + M.r + 0.2, 0, 2.6)
	local glass = Shape.lathe(
		{ { 0, 3.4 }, { 5, 2.8 }, { M.r, 0 } },
		{ sides = 26, smooth = 1, open = true, colour = 0xD9F6FF, soft = 180 }
	):Turn(90, 0, 0)
	return {
		make.Craft.piece(out, "SmoothPlastic"),
		make.Craft.piece(
			Shape.new():Add(glass, HINGE, 0, 1.4),
			"Glass",
			{ transparency = 0.72, tile = false }
		),
	}
end

-- Three ropes from wall to wall, over the pegs of shared/Wash.
local function ropes(make: Any): Any
	local Shape = make.Shape
	local P = Wash.PEGS
	local out = Shape.new()
	local function rope(points: { { number } })
		out:Add(Shape.tube(points, 0.34, { sides = 6, smooth = 4, colour = 0xFFE9C4, soft = 180 }))
	end
	local function up(p: Any): { number }
		return { p.x, p.y + 3.6, p.z }
	end
	rope({ { -57, 28, -6 }, up(P[1]), up(P[2]), { 0, 20.4, -9 }, up(P[4]), up(P[5]), { 57, 28, -6 } })
	rope({ { -57, 27, 6 }, { -20, 21.4, 4 }, up(P[3]), { 20, 21.4, 4 }, { 57, 27, 6 } })
	rope({ { -55, 28, 17 }, up(P[6]), { 6, 23, 17 }, { 55, 28, 17 } })
	-- What nobody has fetched: small things, all along.
	for i = 0, 5 do
		local x = 2 + i * 7
		local colour = RAINBOW[i + 1]
		local y = 23.2 + math.max(0, x - 6) ^ 2 * 0.0021
		out:Add(Shape.ball(Vector3.new(3.6, 4.6, 0.7), 2, 3.4):Paint(colour):Soft(180), x, y - 2.2, 17)
		for _, side in { -1, 1 } do
			out:Add(Shape.ball(Vector3.new(0.5, 1.5, 0.9), 1):Paint(0xF2B021), x + side * 1.2, y + 0.1, 17)
		end
	end
	return { make.Craft.piece(out, "SmoothPlastic") }
end

-- Mizzle's own handle, from the inside: from wall to wall, its feet at y = 0. It comes up with every lamb that is clean.
local function rainbow(make: Any): Any
	local Shape = make.Shape
	local out = Shape.new()
	for n, colour in RAINBOW do
		local r, points = 53.5 - n * 2.3, {}
		for i = 0, 18 do
			local a = i / 18 * math.pi
			points[i + 1] = { math.cos(a) * r, math.sin(a) * r * 0.72, 0 }
		end
		out:Add(Shape.tube(points, 1.35, { sides = 8, smooth = 1, colour = colour, soft = 180 }))
	end
	for _, side in { -1, 1 } do
		for i = 0, 4 do
			out:Add(
				Shape.ball(7 + i % 3 * 1.6, 2):Paint(0xFFFFFF):Soft(180),
				side * (45 + math.cos(i * 1.4) * 6),
				1.5 + i % 2 * 2,
				math.sin(i * 1.4) * 4
			)
		end
	end
	return { make.Craft.piece(out, "SmoothPlastic", { tile = "plush" }) }
end

-- ─── Who lives here ───────────────────────────────────

-- A lamb that is a cloud, 8 long, front +z. Grey it wants to be washed; clean it knows what it rains.
local function lamb(wool: number, dark: number, clean: boolean): Any
	return function(make: Any)
		local Shape = make.Shape
		local mix = Shape.Colour.mix
		local out = Shape.ball(Vector3.new(6, 5, 7), 3):Paint(wool):Soft(180):Move(0, 4.4, 0)
		for i = 0, 11 do
			local a, up = i * 2.39996, 1 - i / 11 * 1.5
			local far = math.sqrt(math.max(0, 1 - up * up))
			out:Add(
				Shape.ball(2.9 + i % 3 * 0.5, 2):Paint(wool):Soft(180),
				math.cos(a) * far * 2.5,
				4.5 + up * 2,
				math.sin(a) * far * 3 - 0.3
			)
		end
		out:Paint(function(x, y, z, _, _, _, colour)
			local tone = mix(colour, dark, 0.75 * math.clamp((4.8 - y) / 4, 0, 1))
			-- What it has rolled in.
			return if not clean and math.noise(x / 2.2, y / 2.2, z / 2.2 + 5) > 0.2
				then mix(tone, 0x6B5A6E, 0.6)
				else tone
		end)
		local face = if clean then 0xFFE8D8 else 0xE9D3CC
		out:Add(Shape.ball(Vector3.new(3.4, 3.3, 2.8), 3):Paint(face):Soft(180), 0, 4.7, 3.7)
		out:Add(Shape.ball(Vector3.new(2.9, 1.5, 1.8), 2):Paint(wool):Soft(180), 0, 6.5, 3.5) -- its fringe
		for _, side in { -1, 1 } do
			out:Add(
				Shape.ball(Vector3.new(2.4, 1.1, 0.8), 2):Paint(face):Soft(180):Turn(0, 0, -side * 24),
				side * 2.5,
				5.2,
				3.3
			)
			out:Add(
				Shape.ball(Vector3.new(0.8, 0.45, 0.3), 1):Paint(0xFF9DAE):Soft(180),
				side * 1.15,
				4,
				4.85
			)
			if clean then
				out:Add(Shape.ball(Vector3.new(0.72, 0.95, 0.4), 2):Paint(INK), side * 0.8, 4.8, 4.98)
				out:Add(Shape.ball(0.26, 1):Paint(WHITE), side * 0.8 + 0.14, 5.02, 5.16)
			else -- not in the best of moods
				out:Add(
					line(
						Shape,
						{ { side * 1.25, 5, 4.86 }, { side * 0.85, 4.72, 5.04 }, { side * 0.42, 4.86, 5.1 } },
						0.13,
						INK,
						4
					)
				)
			end
			for _, z in { -1.8, 1.8 } do
				out:Add(
					Shape.ball(Vector3.new(1.3, 2.6, 1.4), 2):Paint(mix(face, 0x8A6A78, 0.35)):Soft(180),
					side * 1.5,
					1.2,
					z
				)
			end
		end
		out:Add(Shape.ball(Vector3.new(0.6, 0.4, 0.3), 1):Paint(0xE5738F), 0, 4.3, 5.1)
		out:Add(Shape.ball(1.6, 2):Paint(wool):Soft(180), 0, 5, -3.9)
		return { make.Craft.piece(out:Calm(0.2), "SmoothPlastic", { tile = "plush" }) }
	end
end

-- It stands on its foot, 6.5 high, and has button eyes; somewhere hangs another one just like it.
local function sock(make: Any): Any
	local Shape = make.Shape
	local out = Shape.tube({ { 0, 6.3, -0.4 }, { 0, 3.6, -0.5 }, { 0, 1.5, 0 }, { 0, 1, 2.6 } }, function(t)
		return 1.35 + 0.25 * math.sin(t * math.pi)
	end, { sides = 12, smooth = 4, colour = WHITE, soft = 180 })
	out:Paint(function(_, y, z)
		return if z > 2.4 or y > 6
			then 0xE23F56
			elseif y > 2 and math.floor(y / 0.9) % 2 == 0 then 0xFF8FA8
			else 0xFFF0DC
	end)
	for _, side in { -1, 1 } do
		out:Add(Shape.ball(Vector3.new(0.8, 0.9, 0.4), 2):Paint(INK), side * 0.62, 4.8, 0.95)
		out:Add(Shape.ball(0.26, 1):Paint(WHITE), side * 0.62 + 0.14, 5, 1.16)
		out:Add(Shape.ball(Vector3.new(0.7, 0.36, 0.2), 1):Paint(0xFF6F91), side * 1.05, 4, 0.84)
	end
	out:Add(line(Shape, { { -0.3, 4.05, 1.02 }, { 0, 3.86, 1.06 }, { 0.3, 4.05, 1.02 } }, 0.11, INK, 4))
	return { make.Craft.piece(out, "SmoothPlastic", { tile = "plush" }) }
end

-- ─── What stands about ────────────────────────────────

local function basket(make: Any): Any
	local Shape = make.Shape
	local out = Shape.lathe(
		{ { 0, 0.4 }, { 5, 0 }, { 6.6, 5 }, { 7.2, 5.4 }, { 7, 6 }, { 6, 5.4 }, { 5.4, 3.4 }, { 0, 3 } },
		{ sides = 26, smooth = 1, colour = 0xD99A54, soft = 60 }
	)
	out:Paint(function(x, y, z)
		local a = math.atan2(z, x)
		return if (math.floor(a / TAU * 26) + math.floor(y / 1.1)) % 2 == 0 then 0xC27F3E else 0xEDB66E
	end)
	for i = 0, 6 do
		local a = i * 2.4
		local far = if i == 0 then 0 else 3.4
		out:Add(
			Shape.ball(Vector3.new(5, 3.4, 4.4), 2, 2.6)
				:Paint(RAINBOW[i % 6 + 1])
				:Soft(180)
				:Turn(i * 17, i * 50, 0),
			math.cos(a) * far,
			5.4 + (if i == 0 then 1.4 else 0),
			math.sin(a) * far
		)
	end
	return plush(make, out)
end

-- Soap: a box with a star on it, and it has spilled a little.
local function box(make: Any): Any
	local Shape = make.Shape
	local out = Shape.ball(Vector3.new(7.4, 10.4, 4.2), 3, 7):Paint(0xFF7FA6):Soft(60):Move(0, 5.2, 0)
	out:Paint(function(_, y)
		return if y > 8.4 then 0xFFD84F elseif y < 1.6 then 0x5BB4F5 else 0xFF7FA6
	end)
	out:Add(Shape.slab(Shape.Outline.star(5, 2.6, 1.3), 0.5, { colour = 0xFFF6C8 }), 0, 5.1, 2.2)
	for i = 0, 5 do
		out:Add(
			Shape.ball(1.3 + i % 3 * 0.6, 2):Paint(0xF4FBFF):Soft(180),
			-2 + i * 1.3,
			0.5,
			3.4 + math.sin(i * 2) * 1.1
		)
	end
	return { make.Craft.piece(out, "SmoothPlastic") }
end

local function peg(make: Any): Any
	local Shape = make.Shape
	local out = Shape.new()
	for _, side in { -1, 1 } do
		out:Add(
			Shape.ball(Vector3.new(1, 1.5, 7), 3, 4)
				:Paint(if side == 1 then 0xF2B55C else 0xE39A3E)
				:Soft(60)
				:Turn(0, side * 6, 0),
			side * 0.75,
			0.8,
			0
		)
	end
	out:Add(
		Shape.lathe(
			{ { 0.9, -1 }, { 1.15, -0.4 }, { 1.15, 0.4 }, { 0.9, 1 }, { 0, 1 } },
			{ sides = 12, colour = 0xC9D3E6 }
		):Turn(0, 0, 90),
		0,
		0.9,
		0.4
	)
	return { make.Craft.piece(out, "SmoothPlastic") }
end

local function iron(make: Any): Any
	local Shape = make.Shape
	local out = Shape.ball(Vector3.new(7, 5, 10.6), 3, 2.6):Paint(0x7CC4FF):Soft(180):Move(0, 2.7, 0)
	out:Paint(function(_, y)
		return if y < 1.2 then 0xDCE6F5 elseif y < 1.7 then 0xF2B021 else 0x7CC4FF
	end)
	out:Add(
		Shape.tube(
			{ { 0, 4.6, -3 }, { 0, 7.6, -2.8 }, { 0, 7.8, 1.6 }, { 0, 4.8, 2.6 } },
			0.85,
			{ sides = 8, smooth = 3, colour = 0xFF6F91, soft = 180 }
		)
	)
	-- It sleeps as well.
	for _, side in { -1, 1 } do
		out:Add(
			line(
				Shape,
				{ { side * 1.9, 3.3, 4.3 }, { side * 1.4, 2.9, 4.75 }, { side * 0.8, 3.2, 4.95 } },
				0.17,
				INK,
				4
			)
		)
	end
	return { make.Craft.piece(out, "SmoothPlastic", { reflectance = 0.05 }) }
end

local function puddle(make: Any): Any
	local Shape = make.Shape
	local out = Shape.ball(Vector3.new(11, 0.5, 8), 3):Paint(0x6EC3FF):Soft(180):Move(0, 0.05, 0)
	out:Add(Shape.ball(Vector3.new(3.4, 0.4, 0.8), 1):Paint(0xFFFFFF):Turn(0, 20, 0), -2, 0.2, -1.6)
	for i = 0, 5 do
		out:Add(
			Shape.ball(0.9 + i % 3 * 0.5, 2):Paint(0xFFFFFF):Soft(180),
			math.cos(i * 1.1) * 4.8,
			0.3,
			math.sin(i * 1.1) * 3.4
		)
	end
	return { make.Craft.piece(out, "SmoothPlastic", { reflectance = 0.1 }) }
end

local function drop(make: Any): Any
	local Shape = make.Shape
	local glow = Shape.lathe(
		{ { 0, 2 }, { 0.5, 0.9 }, { 0.95, -0.1 }, { 0.7, -0.8 }, { 0, -1.05 } },
		{ sides = 12, smooth = 2, colour = 0xBFE8FF, soft = 180 }
	)
	return { make.Craft.piece(glow, "Neon", { transparency = 0.1 }) }
end

-- One round somebody who has stood in a puddle: she falls up in it. 5 across.
local function bubble(make: Any): Any
	local Shape = make.Shape
	local skin = Shape.lathe(
		{ { 0, 4.2 }, { 0.8, 2.6 }, { 2.1, 0.9 }, { 2.6, -0.6 }, { 1.9, -2 }, { 0, -2.6 } },
		{ sides = 18, smooth = 2, colour = 0x9ED8FF, soft = 180 }
	)
	local shine =
		Shape.ball(Vector3.new(0.5, 1.1, 0.4), 1):Paint(0xFFFFFF):Turn(0, 0, 24):Move(-1.4, 0.8, 1.7)
	return {
		make.Craft.piece(skin, "Glass", { transparency = 0.62, reflectance = 0.05 }),
		make.Craft.piece(shine, "Neon", { transparency = 0.15 }),
	}
end

return {
	["suds/walls"] = big(walls),
	["suds/seams"] = big(seams),
	["suds/bubble"] = bubble,
	["suds/roof"] = big(roof),
	["suds/floor"] = big(floor),
	["suds/tongue"] = tongue,
	["suds/machine"] = big(machine),
	["suds/eyes"] = eyes(false),
	["suds/eyes_busy"] = eyes(true),
	["suds/drum"] = drum,
	["suds/door"] = door,
	["suds/ropes"] = big(ropes),
	["suds/rainbow"] = big(rainbow),
	["suds/grey"] = lamb(0xAEB4CC, 0x7F83A6, false),
	["suds/lamb1"] = lamb(0xFFFAFB, 0xFF9CC4, true),
	["suds/lamb2"] = lamb(0xFFFDF4, 0xFFCB5C, true),
	["suds/lamb3"] = lamb(0xFAFFFA, 0x7FDCA0, true),
	["suds/lamb4"] = lamb(0xF8FCFF, 0x74BEFA, true),
	["suds/lamb5"] = lamb(0xFCFAFF, 0xB296F5, true),
	["suds/sock"] = sock,
	["suds/basket"] = basket,
	["suds/box"] = box,
	["suds/peg"] = peg,
	["suds/iron"] = iron,
	["suds/puddle"] = puddle,
	["suds/drop"] = drop,
}
