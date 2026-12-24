-- The halls themselves: rooms of the tower, corners that float, what stands far away, doors, and the pools of the floor. All stand on 0.
-- Every floor is somebody's ceiling: who climbs sees lamps under everything.
local Far = require(game:GetService("ReplicatedStorage").Packages.Far)

local Yellow = require(script.Parent.Parent.Yellow)

local TAU = 2 * math.pi

local function quad(Shape: any, wide: number, deep: number, colour: any): any
	local out = Shape.new()
	local x, z = wide / 2, deep / 2
	local a, b, c, d = out:Vertex(-x, -z, 0), out:Vertex(x, -z, 0), out:Vertex(x, z, 0), out:Vertex(-x, z, 0)
	out:Triangle(a, b, c, Shape.Colour.of(colour), -1, 0)
	out:Triangle(a, c, d, Shape.Colour.of(colour), -1, 0)
	return out:Calm(0.95)
end

local function diamond(Shape: any, wide: number, deep: number, colour: any): any
	local out = Shape.new()
	local a, b = out:Vertex(-wide / 2, 0, 0), out:Vertex(0, 0, deep / 2)
	local c, d = out:Vertex(wide / 2, 0, 0), out:Vertex(0, 0, -deep / 2)
	out:Triangle(a, b, c, Shape.Colour.of(colour), -1, 0)
	out:Triangle(a, c, d, Shape.Colour.of(colour), -1, 0)
	return out:Calm(0.95)
end

-- A floor, its top at 0: carpet above, below a ceiling of cream with `rows` x `cols` lamps.
local function plate(
	Shape: any,
	wide: number,
	thick: number,
	deep: number,
	rows: number,
	cols: number,
	top: any?
): (any, any)
	local body = Yellow.box(Shape, wide, thick, deep, Yellow.CREAM):Move(0, -thick / 2, 0)
	body:Add(quad(Shape, wide - 3, deep - 3, top or Yellow.CARPET):Turn(-90, 0, 0), 0, 0.12, 0)
	if not top then -- the carpet: diamonds, for whoever comes from above
		local m, n = math.floor(wide / 22 + 0.5), math.floor(deep / 22 + 0.5)
		if wide < 40 then
			m, n = 2, 2
		end
		local a, b = (wide - 5) / m, (deep - 5) / n
		for i = 1, m do
			for k = 1, n do
				local x, z = (i - (m + 1) / 2) * a, (k - (n + 1) / 2) * b
				body:Add(diamond(Shape, a, b, if (i + k) % 2 == 0 then Yellow.PAPER else 0xFFEBA6), x, 0.3, z)
			end
		end
	end
	local more = Shape.new()
	for i = 1, rows do
		for j = 1, cols do
			local x, z = ((i - 0.5) / rows - 0.5) * wide, ((j - 0.5) / cols - 0.5) * deep
			local w, d = wide / rows * 0.62, deep / cols * 0.4
			more:Add(quad(Shape, w * 1.24, d * 1.36, 0xFFE08A):Turn(90, 0, 0), x, -thick - 0.1, z)
			more:Add(quad(Shape, w, d, Yellow.LAMP):Turn(90, 0, 0), x, -thick - 0.25, z)
		end
	end
	return body, more
end

-- A door in its frame, flat on a wall: its front at z = 0, `high` high.
local function door(Shape: any, high: number, colour: any): any
	local w = high * 0.46
	local out = Yellow.box(Shape, w * 1.24, high * 1.08, high * 0.05, Yellow.CREAM):Move(0, high * 0.54, 0)
	out:Add(Yellow.box(Shape, w, high, high * 0.05, colour), 0, high / 2, high * 0.02)
	for i = 0, 1 do
		out:Add(
			quad(Shape, w * 0.7, high * 0.34, Shape.Colour.mix(colour, 0xFFFFFF, 0.28)),
			0,
			high * (0.27 + i * 0.44),
			high * 0.05
		)
	end
	return out:Add(Shape.ball(high * 0.07, 2):Paint(0xFFC22E), w * 0.38, high * 0.48, high * 0.06)
end

local function chair(Shape: any, colour: any): any -- 12 high
	local out = Yellow.box(Shape, 7, 1.2, 7, colour):Move(0, 6, 0)
	out:Add(Yellow.box(Shape, 7, 6.4, 1.1, colour), 0, 9.6, -3)
	for i = 0, 3 do
		out:Add(Yellow.box(Shape, 1, 5.6, 1, Yellow.CREAM), (i % 2 - 0.5) * 5.6, 2.8, (i // 2 - 0.5) * 5.6)
	end
	return out
end

-- ─── The tower: a doll's house, open to all sides, rooms round a core ───────────────

-- 60 high.
local function room(kind: string)
	return function(make)
		local Shape = make.Shape
		local out, more = plate(Shape, 70, 5, 70, 2, 2, if kind == "pool" then Yellow.TILE else nil)
		out:Move(0, 5, 0)
		more:Move(0, 5, 0)
		-- The core with a door or a picture on each side.
		for side = 0, 3 do
			local face = Shape.new()
			face:Add(Yellow.wall(Shape, 34, 55, 2, { stripes = 5, back = false }), 0, 0, 0)
			if (side + (if kind == "pool" then 1 else 0)) % 2 == 0 then
				face:Add(door(Shape, 34, if kind == "pool" then Yellow.WATER else Yellow.WOOD), 0, 0, 1.4)
			else
				-- A picture: the sea, and a sail.
				face:Add(Yellow.box(Shape, 20, 15, 1.6, Yellow.CREAM), 0, 30, 1.4)
				face:Add(quad(Shape, 16.5, 11.5, 0x9BE4F0), 0, 30, 2.4)
				face:Add(quad(Shape, 16.5, 4.4, Yellow.WATER), 0, 26.4, 2.5)
				face:Add(Yellow.flat(Shape, { { -3, 27 }, { 4, 27 }, { 0, 35 } }, Yellow.RED), 0, 0, 2.6)
			end
			out:Add(face:Move(0, 5, 17):Turn(0, side * 90, 0))
			-- A post in each corner.
			out:Add(
				Yellow.box(Shape, 5, 55, 5, Yellow.CREAM),
				CFrame.Angles(0, side * math.pi / 2, 0) * CFrame.new(31.5, 32.5, 31.5)
			)
		end
		if kind == "pool" then
			-- Water on the floor, and over two edges of it.
			for side = 0, 3 do
				local strip = quad(Shape, 62, 13, Yellow.WATER):Turn(-90, 0, 0):Move(0, 5.5, 25)
				strip:Add(quad(Shape, 40, 1.6, 0xBFF3EC):Turn(-90, 0, 0), side * 4 - 6, 5.7, 23)
				if side % 2 == 0 then
					strip:Add(Shape.tube({
						{ 0, 5, 33 },
						{ 0, 4, 36.5 },
						{ 0, -4, 37.5 },
						{ 0, -20, 37.6 },
						{ 0, -31, 37.4 },
					}, { 9, 9.4, 9, 8, 5 }, {
						sides = 10,
						smooth = 3,
						flat = 0.16,
						colour = 0x7FE8E0,
						up = Vector3.new(0, 0.3, 1),
					}))
				end
				out:Add(strip:Turn(0, side * 90, 0))
			end
		else
			out:Add(chair(Shape, Yellow.RED):Turn(0, 200, 0), 22, 5, 21)
			-- This one stands on the ceiling, and nobody knows why.
			out:Add(chair(Shape, Yellow.WATER):Turn(180, 30, 0), -23, 59.6, 22)
		end
		return Yellow.with(make, Yellow.lit(out), more)
	end
end

-- The top of the tower: a pool with a rim, a ladder and a diving board. 14 high.
local function roof(make)
	local Shape = make.Shape
	local out, more = plate(Shape, 84, 6, 84, 2, 2, Yellow.TILE)
	out:Move(0, 6, 0)
	more:Move(0, 6, 0)
	for side = 0, 3 do
		out:Add(
			Yellow.box(Shape, 84, 7, 9, Yellow.TILE),
			CFrame.Angles(0, side * math.pi / 2, 0) * CFrame.new(0, 9, 37.5)
		)
	end
	out:Add(quad(Shape, 68, 68, Yellow.WATER):Turn(-90, 0, 0), 0, 10.5, 0)
	for i, r in { 22, 30 } do -- rings in the water
		local ring = {}
		for k = 0, 23 do
			local a = k / 24 * TAU
			ring[k + 1] = { math.cos(a) * r, 10.7, math.sin(a) * r }
		end
		out:Add(
			Shape.tube(ring, 0.7, { sides = 4, closed = true, smooth = 1, colour = 0xBFF3EC, flat = 0.3 })
		)
		out:Add(
			Shape.tube({ { i * 7 - 10.5, 4, 43 }, { i * 7 - 10.5, 18, 42 }, { i * 7 - 10.5, 17, 34 } }, 0.8, {
				sides = 6,
				smooth = 4,
				colour = Yellow.RED,
			})
		)
	end
	out:Add(Yellow.box(Shape, 9, 1.6, 40, Yellow.RED), 30, 20, 30)
	out:Add(Yellow.box(Shape, 8, 10, 8, Yellow.CREAM), 30, 15, 37)
	return Yellow.with(make, Yellow.lit(out), more)
end

-- A duck of rubber, 30 high, floats at 0.
local function duck(make)
	local Shape = make.Shape
	local yellow = 0xFFC92E
	local body = Shape.puff(
		{ { 0, 6, 0, 11 }, { 0, 5, 7, 9 }, { 0, 6, -8, 8 }, { 0, 11, -13, 4.5 } },
		{ detail = 9, blend = 0.14, colour = yellow }
	)
	Yellow.lit(body, { deep = 0.5, calm = 0.75 })
	local head = Shape.ball(15.5, 9):Paint(yellow):Move(0, 21, 6)
	Yellow.lit(head, { deep = 0.5, calm = 0.75 })
	local more = Shape.new()
	for i, y in { 19.4, 17.6 } do
		more:Add(
			Yellow.lit(
				Shape.ball(Vector3.new(8.4 - i * 1, 2.4, 7), 5):Paint(if i == 1 then 0xFF8A2A else 0xE8641E),
				{ deep = 0.4 }
			),
			0,
			y,
			14.4 - i * 0.6
		)
	end
	for side = -1, 1, 2 do
		more:Add(
			Yellow.lit(Shape.ball(Vector3.new(3.4, 7, 11), 5):Paint(0xFFB81E), { deep = 0.5 })
				:Turn(-14, side * 10, 0),
			side * 10.6,
			8.5,
			-1
		)
	end
	Yellow.face(Shape, head, more, {
		size = 3.4,
		apart = 3.5,
		y = 23,
		mouth = false,
		iris = 0x7A3A10,
		points = 20,
		cheek = 0xFF8A5E,
		lift = 0.12,
	})
	return Yellow.with(make, body:Add(head), more)
end

-- ─── Near: a corner of a room, 26 wide, two walls ───────────────────────────────────

local function nook(make)
	local Shape = make.Shape
	local out, more = plate(Shape, 28, 2.4, 28, 1, 2)
	out:Add(Yellow.wall(Shape, 28, 24, 1.8, { stripes = 6 }), 0, 0, -13.1)
	out:Add(Yellow.wall(Shape, 26, 24, 1.8, { stripes = 5 }):Turn(0, 90, 0), -13.1, 0, 0)
	out:Add(door(Shape, 15, Yellow.WOOD), 4, 0, -11.9)
	return Yellow.with(make, Yellow.lit(out), more)
end

-- A plant in a pot, 14 high, that has seen better days and is cheerful all the same.
local function plant(make)
	local Shape = make.Shape
	local out = Shape.lathe({
		{ 0, 0 },
		{ 2.4, 0, true },
		{ 3.2, 4, true },
		{ 3.6, 4, true },
		{ 3.6, 5.2, true },
		{ 0, 5 },
	}, { sides = 16, colour = Yellow.RED })
	for i = 0, 7 do
		local a, up = i / 8 * TAU, if i % 2 == 0 then 8.5 else 5.5
		local r = if i % 2 == 0 then 4.6 else 6.6
		out:Add(Shape.tube({
			{ 0, 4.6, 0 },
			{ math.cos(a) * r * 0.4, 5 + up * 0.8, math.sin(a) * r * 0.4 },
			{ math.cos(a) * r, 5 + up * 0.72, math.sin(a) * r },
			{ math.cos(a) * r * 1.25, 3.4 + up * 0.4, math.sin(a) * r * 1.25 },
		}, function(share)
			return 0.3 + 1.35 * math.sin(math.min(share * 1.15, 1) * math.pi) ^ 0.8
		end, { sides = 6, smooth = 3, flat = 0.3, colour = if i % 2 == 0 then 0x2FBFA0 else 0x5FD38A }))
	end
	return Yellow.with(make, Yellow.lit(out, { deep = 0.5 }))
end

local function seat(make)
	return Yellow.with(make, Yellow.lit(chair(make.Shape, make.Shape.Colour.of(Yellow.WATER))))
end

-- ─── Far ────────────────────────────────────────────────────────────────────────────

-- A hall one looks into: 100 wide, 66 high, 130 deep, its open end +z. Behind its last frame it goes on, paler and paler.
local function hall(make)
	local Shape = make.Shape
	local out, more = plate(Shape, 100, 6, 130, 2, 3)
	local top, under = plate(Shape, 108, 6, 138, 2, 4)
	out:Add(top, 0, 66, 0)
	more:Add(under, 0, 66, 0)
	for side = -1, 1, 2 do
		out:Add(Yellow.wall(Shape, 128, 60, 4, { stripes = 9 }):Turn(0, 90, 0), side * 48, 0, 0)
	end
	-- The end: frame in frame.
	for i = 0, 3 do
		local w, h = 92 - i * 18, 60 - i * 10
		local paper = Shape.Colour.mix(0xF2A73C, 0xFFF3C4, i / 3)
		out:Add(quad(Shape, w, h, paper), 0, h / 2, -60 + i * 0.6)
		if i > 0 then
			out:Add(quad(Shape, w - 4, 3, Yellow.CREAM), 0, h - 1.5, -59.8 + i * 0.6)
		end
	end
	for i = 0, 2 do -- doors along one side
		out:Add(
			door(Shape, 34, if i == 1 then Yellow.WATER else Yellow.WOOD):Turn(0, 90, 0),
			-45.6,
			0,
			i * 38 - 38
		)
	end
	return Yellow.with(make, Yellow.lit(out), more)
end

-- Stairs that end in the air: 90 high.
local function stair(make)
	local Shape = make.Shape
	local out = Shape.new()
	for i = 0, 9 do
		out:Add(
			Yellow.box(Shape, 34, 9, 14, if i % 2 == 0 then Yellow.CREAM else 0xFFE9A8),
			0,
			i * 9 + 4.5,
			40 - i * 10
		)
		out:Add(quad(Shape, 20, 13, Yellow.RED):Turn(-90, 0, 0), 0, i * 9 + 9.15, 40 - i * 10)
	end
	for side = -1, 1, 2 do
		out:Add(
			Shape.tube(
				{ { side * 15, 20, 46 }, { side * 15, 110, -52 } },
				1.6,
				{ sides = 6, colour = Yellow.WOOD }
			)
		)
		for i = 0, 4 do
			out:Add(Yellow.box(Shape, 1.8, 17, 1.8, Yellow.WOOD), side * 15, i * 18 + 16, 40 - i * 20)
		end
	end
	out:Add(door(Shape, 34, Yellow.WATER), 0, 90, -53)
	return Yellow.with(make, Yellow.lit(out))
end

-- A pool that hangs in the air and runs over: 120 wide, with a slide.
local function spill(make)
	local Shape = make.Shape
	local out, more = plate(Shape, 120, 14, 90, 3, 2, Yellow.TILE)
	out:Add(quad(Shape, 104, 74, Yellow.WATER):Turn(-90, 0, 0), 0, 0.8, 0)
	for i, x in { -33, 0, 33 } do -- the water runs over: one curtain, foam at its foot
		local low = -44 - i % 2 * 12
		out:Add(Shape.tube({
			{ x, 0.5, 40 },
			{ x, 0, 46 },
			{ x, -12, 48.5 },
			{ x, low * 0.6, 49 },
			{ x, low, 49 },
		}, { 17.5, 18, 18, 17.5, 16 }, {
			sides = 10,
			smooth = 3,
			flat = 0.12,
			colour = 0xA4F0EA,
			up = Vector3.new(0, 0.3, 1),
		}))
		for k = -1, 1 do
			out:Add(Shape.ball(13 - k * k * 2, 2):Paint(0xFFFFFF), x + k * 10.5, low - 1 + k * k * 2, 49)
		end
	end
	-- The slide, in a curl round its post.
	local curl = {}
	for i = 0, 16 do
		local a = i / 16 * TAU * 1.5
		curl[i + 1] = { 34 + math.cos(a) * 17, 60 - i * 3.3, -14 + math.sin(a) * 17 }
	end
	out:Add(Shape.tube(curl, 6, { sides = 10, smooth = 3, colour = Yellow.RED }))
	out:Add(Yellow.box(Shape, 14, 3, 14, Yellow.CREAM), 48, 64, -14)
	out:Add(Yellow.box(Shape, 5, 64, 5, Yellow.CREAM), 34, 32, -14)
	return Yellow.with(make, Yellow.lit(out), more)
end

-- ─── For the moments ────────────────────────────────────────────────────────────────

-- A door frame one flies through: 80 wide inside, 96 high, its middle at 0. The leaf is a thing of its own.
local function frame(make)
	local Shape = make.Shape
	local out = Shape.new()
	for side = -1, 1, 2 do
		out:Add(Yellow.box(Shape, 10, 116, 12, Yellow.CREAM), side * 45, 0, 0)
		out:Add(Yellow.box(Shape, 4, 104, 15, Yellow.PAPER), side * 45, 0, 0)
	end
	out:Add(Yellow.box(Shape, 100, 10, 12, Yellow.CREAM), 0, 53, 0)
	out:Add(Yellow.box(Shape, 92, 4, 15, Yellow.PAPER), 0, 53, 0)
	out:Add(Yellow.box(Shape, 100, 6, 14, Yellow.CREAM), 0, -55, 0)
	-- A round lamp over it that is on.
	local more = Yellow.disc(Shape, 17, 17, 0xFFE08A, 24):Move(0, 66, 0.2)
	more:Add(Yellow.disc(Shape, 12, 12, Yellow.LAMP, 24), 0, 66, 0.5)
	out:Add(
		Shape.lathe(
			{ { 0, -2 }, { 9, -2, true }, { 9, 0, true }, { 0, 0 } },
			{ sides = 20, colour = Yellow.RED }
		)
			:Turn(90, 0, 0),
		0,
		66,
		0
	)
	return Yellow.with(make, Yellow.lit(out), more)
end

-- One leaf of its door: 39 wide, 94 high, hinged at x = 0, it lies towards +x.
local LEAF = {
	wood = { Yellow.WOOD, 0xFFB45E, 0xF6993F },
	water = { Yellow.WATER, 0x7FE8E0, 0x4FD3CC },
	red = { Yellow.RED, 0xFF8CB0, 0xF7608F },
}
local function leaf(kind: string)
	return function(make)
		local Shape = make.Shape
		local tones = LEAF[kind]
		local wood = tones[1]
		local out = Yellow.box(Shape, 39, 96, 4, wood):Move(20, 0, 0)
		for face = 0, 1 do
			local front = Shape.new()
			for i = 0, 1 do
				front:Add(quad(Shape, 28, 36, tones[2]), 0, i * 45 - 22, 2.2)
				front:Add(quad(Shape, 22, 30, tones[3]), 0, i * 45 - 22, 2.4)
			end
			out:Add(front:Turn(0, face * 180, 0), 20, 0, 0)
			out:Add(Shape.ball(5, 3):Paint(0xFFD23E), 34.5, -2, face * -8 + 4)
		end
		return Yellow.with(make, Yellow.lit(out))
	end
end

-- The corner of a wall: 130 wide, 130 high, its middle at 0; the shadow falls on it.
local function corner(make)
	local Shape = make.Shape
	local out = Yellow.wall(Shape, 130, 130, 8, { stripes = 9 }):Move(0, -65, 0)
	for side = -1, 1, 2 do
		out:Add(Yellow.box(Shape, 7, 130, 12, Yellow.CREAM), side * 65, 0, 0)
	end
	local floor, lamps = plate(Shape, 150, 6, 60, 4, 1)
	return Yellow.with(make, Yellow.lit(out:Add(floor, 0, -65, 0)), lamps:Move(0, -65, 0))
end

-- A washing line: two posts 150 apart, a rope that hangs through, pegs. The rope is at 0 in the middle.
local PEGS = { -52, -26, 0, 26, 52 }
local function rope(x: number): number
	return (x / 75) ^ 2 * 9
end
local function line(make)
	local Shape = make.Shape
	local out = Shape.new()
	local points = {}
	for i = 0, 8 do
		local x = (i / 4 - 1) * 75
		points[i + 1] = { x, rope(x), 0 }
	end
	out:Add(Shape.tube(points, 0.9, { sides = 6, smooth = 2, colour = Yellow.CREAM }))
	for side = -1, 1, 2 do
		out:Add(
			Shape.lathe({ { 0, -70 }, { 3, -70 }, { 2.6, 14 }, { 4.6, 15 }, { 4.6, 19 }, { 0, 21 } }, {
				sides = 12,
				colour = Yellow.WOOD,
			}),
			side * 75,
			0,
			0
		)
		local base = plate(Shape, 34, 5, 34, 1, 1)
		out:Add(base, side * 75, -70, 0)
	end
	for _, x in PEGS do
		for side = -1, 1, 2 do
			out:Add(Yellow.box(Shape, 1.8, 6.5, 2.6, Yellow.WATER), x + side * 5, rope(x) - 1.5, 0)
		end
	end
	return Yellow.with(make, Yellow.lit(out))
end

-- A heart, 10 across, puffed.
local function heart(make)
	local Shape = make.Shape
	local points = {}
	for i = 0, 25 do
		local a = i / 26 * TAU
		points[i + 1] = {
			-16 * math.sin(a) ^ 3 * 0.31,
			(13 * math.cos(a) - 5 * math.cos(2 * a) - 2 * math.cos(3 * a) - math.cos(4 * a)) * 0.31,
		}
	end
	local out = Shape.slab(points, 1.6, { puff = 1.5, rings = 3, colour = 0xFF3F6E })
	return Yellow.with(make, Yellow.lit(out, { deep = 0.4 }))
end

-- ─── The floor: pools of glass and tiles, 88 across, the water at 0 ─────────────────

local function square(half: number): { { number } }
	return Yellow.round(
		{ { -half, -half }, { half, -half }, { half, half }, { -half, half } },
		half * 0.42,
		6
	)
end
-- The rim: a tube along the rounded square.
local function rim(Shape: any, half: number, thick: number, colour: any): any
	local path = {}
	for i, p in square(half) do
		path[i] = { p[1], 0, p[2] }
	end
	return Shape.tube(path, thick, { sides = 8, closed = true, smooth = 1, colour = colour })
end

local function pool(kind: string)
	return function(make)
		local Shape = make.Shape
		local out = rim(Shape, 41, 4.2, Yellow.TILE)
		out:Add(rim(Shape, 36.4, 1.6, Yellow.RED), 0, 0.6, 0)
		local more = Shape.new()
		-- Water above and below: it is glass, and from below it has a face.
		local above = Yellow.flat(Shape, square(39), Yellow.WATER):Turn(-90, 0, 0)
		above:Paint(function(x, _, z, _, _, _, old)
			return if x * x + z * z < 1 then 0x86EAE0 else old
		end)
		more:Add(above, 0, 0.4, 0)
		local below = Yellow.flat(Shape, square(39), Yellow.WATER)
		below:Paint(function(x, y, _, _, _, _, old)
			return if x * x + y * y < 1 then 0x8FF0E4 else old
		end)
		if kind == "smile" then
			for side = -1, 1, 2 do
				below:Add(
					Yellow.eye(Shape, 11, { iris = 0x1A6FB0, points = 36, look = { 0, 0.4 } }),
					side * 12,
					5,
					0.5
				)
				below:Add(Yellow.disc(Shape, 8.5, 5, Yellow.CHEEK, 32), side * 21, -4.5, 0.5)
			end
			below:Add(Yellow.bowl(Shape, 12, 9, Yellow.MOUTH, 32), 0, -4, 0.5)
			below:Add(Yellow.disc(Shape, 7, 4.4, Yellow.TONGUE, 28), 0, -9.8, 0.9)
		end
		more:Add(below:Turn(90, 0, 0), 0, -0.6, 0)
		if kind ~= "smile" then
			-- A swim ring lies on it: from below one sees its shadow through the glass.
			local ring = {}
			for i = 0, 15 do
				local a = i / 16 * TAU
				ring[i + 1] = { 8 + math.cos(a) * 11, 0.6, -6 + math.sin(a) * 11 }
			end
			local float = Shape.tube(ring, 3.2, { sides = 8, closed = true, smooth = 1, colour = Yellow.RED })
			float:Paint(function(x, _, z, _, _, _, old)
				return if (math.atan2(z + 6, x - 8) / TAU * 4) % 1 < 0.5 then Yellow.CREAM else old
			end)
			out:Add(float)
		end
		return Yellow.with(make, Yellow.lit(out, { deep = 0.5 }), more)
	end
end

-- What is left of a pool when somebody came through: the rim, and water that runs down from it.
local function open(make)
	local Shape = make.Shape
	local out = rim(Shape, 41, 4.2, Yellow.TILE)
	out:Add(rim(Shape, 36.4, 1.6, Yellow.RED), 0, 0.6, 0)
	for i = 0, 9 do
		local a = i / 10 * TAU + 0.2
		local far = 37 + 5 * math.abs(math.sin(a * 2))
		local x, z = math.cos(a) * far, math.sin(a) * far
		local long = 9 + i * 7 % 10
		out:Add(
			Shape.lathe({
				{ 0, 1 },
				{ 1.4, 0 },
				{ 1, -long * 0.6 },
				{ 1.9, -long },
				{ 0, -long - 2.4 },
			}, { sides = 7, smooth = 1, colour = 0x5AD8D0 })
				:Flip()
				:Outward(),
			x,
			0,
			z
		)
	end
	return Yellow.with(make, Yellow.lit(out, { deep = 0.5 }))
end

return Far.Recipes({
	["halls/room_hall"] = { landmark = true, make = room("hall") },
	["halls/room_pool"] = { landmark = true, make = room("pool") },
	["halls/roof"] = { landmark = true, make = roof },
	["halls/duck"] = { landmark = true, make = duck },
	["halls/nook"] = nook,
	["halls/plant"] = plant,
	["halls/chair"] = seat,
	["halls/hall"] = { landmark = true, make = hall },
	["halls/stair"] = { landmark = true, make = stair },
	["halls/spill"] = { landmark = true, make = spill },
	["halls/frame"] = { landmark = true, make = frame },
	["halls/leaf_wood"] = { landmark = true, make = leaf("wood") },
	["halls/leaf_water"] = { landmark = true, make = leaf("water") },
	["halls/leaf_red"] = { landmark = true, make = leaf("red") },
	["halls/corner"] = { landmark = true, make = corner },
	["halls/line"] = { landmark = true, make = line },
	["halls/heart"] = heart,
	["halls/pool_smile"] = { landmark = true, make = pool("smile") },
	["halls/pool_ring"] = { landmark = true, make = pool("ring") },
	["halls/pool_open"] = { landmark = true, make = open },
}, { "halls/nook", "halls/chair", "halls/plant", "halls/pool_smile", "halls/pool_ring" }, {
	["halls/hall"] = 0.004,
	["halls/stair"] = 0.004,
	["halls/spill"] = 0.004,
	["halls/room_hall"] = 0.003,
	["halls/room_pool"] = 0.003,
	["halls/roof"] = 0.003,
	["halls/duck"] = 0.003,
})
