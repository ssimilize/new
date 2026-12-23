-- The ground of Toon Meadows, its hills and islands and what grows on them, its clouds and its ceiling.
local Ink = require(script.Parent.Parent.Ink)

local GRASS, FRESH, EARTH, CLAY = 0x86EC58, 0xC4F76A, 0xE6A468, 0xBE7A4A
local SKYBLUE, PINK, TEAL = 0x5CC6FF, 0xFF7FC0, 0x25E0D0

-- Ground with a hanging foot of earth: the underside is what a climber sees.
local function isle(Shape, radius: number, depth: number, seed: number): any
	local out = Shape.isle(radius, depth, {
		top = GRASS,
		side = EARTH,
		seed = seed,
		dome = radius * 0.1,
		lip = radius * 0.24,
		teeth = 1,
		sides = if radius > 20 then 10 else 8,
	})
	out:Split(function(_, y)
		return -depth * 0.62 - y
	end, CLAY)
	return out
end

-- A stepping stone somebody rounded by walking on it: a cushion, moss where it meets the grass. Painted on its corners.
local function stone(Shape, size: number, colour: number, sides: number, seed: number): any
	local Colour = Shape.Colour
	local out = Shape.new()
	local owner = out:Part("box")
	local light, low = Colour.light(colour, 0.35), Colour.dark(colour, 0.14, 0.6)
	local rows = {
		{ 0, 0.86, light, 0 },
		{ 0.86, 0.74, colour, 0 },
		{ 1.01, 0.36, low, 0.16 },
		{ 1.05, -0.3, 0x4B9A55, 0 },
	}
	local grid = {}
	for k, row in rows do
		grid[k] = {}
		for i = 1, sides do
			local a = i / sides * 2 * math.pi
			local r = (size * 0.5 + 0.3)
				* row[1]
				* (1 + 0.08 * math.sin(a * 2 + seed) + 0.03 * math.sin(a * 3 + seed))
			grid[k][i] = if k == 1 and i > 1
				then grid[1][1]
				else out:Vertex(
					math.cos(a) * r,
					row[2] + row[4] * math.cos(a - seed * 2.4),
					math.sin(a) * r
				)
		end
	end
	for k = 2, #rows do
		for i = 1, sides do
			local n = i % sides + 1
			local from = #out.f
			if k == 2 then
				out:Triangle(grid[1][1], grid[2][n], grid[2][i], colour, -1, owner)
			else
				out:Quad(
					grid[k - 1][i],
					grid[k - 1][n],
					grid[k][n],
					grid[k][i],
					colour,
					if k == 4 then 0.6 else -1,
					owner
				)
			end
			for c = from + 1, #out.f do
				local v = out.f[c]
				local upper = v == grid[k - 1][i] or v == grid[k - 1][n]
				out.c[c] = if k == 4
					then (if upper then 0x86CA62 else rows[4][3])
					else rows[if upper then k - 1 else k][3]
			end
		end
	end
	return out
end

-- Its middle at 0, its top flat enough to stand on, its belly 17 to 20 below.
local function ceiling(Shape): any
	local cloud = Shape.bunch({
		{ 0, 0, 0, 37 },
		{ 38, 2, 9, 27 },
		{ -37, 2, 7, 28 },
		{ 15, 2, -33, 27 },
		{ -20, 2, -31, 25 },
		{ 4, 2, 37, 26 },
	}, { detail = 2, colour = 0xFFF6FC })
	return cloud:Scale(1, 0.52, 1)
end

local function land(distance: (number, number) -> number): any
	return function(make)
		local Shape = make.Shape
		local flat = Shape.sheet(2048, 2048, { cells = { 6, 6 }, thick = 1, colour = 0x86CA62 })
		flat:Paint(function(x, _, z)
			local share = math.clamp(distance(x, z) / 1500, 0, 1) ^ 1.5
			return Shape.Colour.mix(0x86CA62, 0xE4F9FF, share)
		end)
		return { make.Craft.piece(flat, "SmoothPlastic") }
	end
end

-- Hills as one painted sheet, 340 wide and 2 * `deep` deep. `list`: middle, width, height of each. `haze` 0 to 1: how far
-- into the air. Colours are painted on the corners, so every tone runs softly into the next.
local HAZE = 0xC4EAF6
local function hills(Shape, wide: number, rows: number, list: any, deep: number, haze: number): (any, any)
	local Colour = Shape.Colour
	local function high(x: number, z: number): number
		local sum = 0
		for _, hill in list do
			local u = (x - hill[1]) / hill[2]
			local v = (z - 0.12 * hill[1]) / deep
			local d = 1 - u * u - v * v
			if d > 0 then
				sum += (hill[3] * d ^ 0.8) ^ 3
			end
		end
		return sum ^ (1 / 3) + 2.5 * math.noise(x / 46, z / 46, 3.3) - 4
	end
	local function tone(x: number, y: number, z: number): number
		local wave = math.noise(x / 52 + 7.7, z / 30 + y / 40, 1.3) + 0.4 * math.noise(x / 21, y / 17, 5.1)
		local c = Colour.mix(0x7FCE62, 0xB9E672, math.clamp(y / 46, 0, 1))
		c = Colour.mix(c, 0xE6EE8A, 0.6 * math.clamp((wave - 0.05) * 2.2, 0, 1))
		c = Colour.mix(c, 0x55B67A, 0.6 * math.clamp((-wave - 0.05) * 2.2, 0, 1))
		-- Away from the sun it is cool, and mist lies at its foot.
		c = Colour.mix(c, 0x5DB99A, 0.3 * math.clamp(x / 340 + 0.5 - y / 90, 0, 1))
		return Colour.mix(c, HAZE, haze + (1 - haze) * 0.3 * math.clamp(1 - y / 20, 0, 1))
	end
	local out = Shape.new()
	local owner = out:Part("ball")
	local grid = {}
	for r = 0, rows do
		grid[r] = {}
		for i = 0, wide do
			local x, z = (i / wide - 0.5) * 340, (r / rows * 2 - 1) * deep * 1.06
			grid[r][i] = out:Vertex(x, high(x, z), z)
		end
	end
	for r = 1, rows do
		for i = 1, wide do
			local from = #out.f
			out:Quad(grid[r - 1][i - 1], grid[r][i - 1], grid[r][i], grid[r - 1][i], 0xFFFFFF, -1, owner)
			for k = from + 1, #out.f do
				local v = out.f[k]
				out.c[k] = tone(out.x[v], out.y[v], out.z[v])
			end
		end
	end
	return out:Calm(0.8), high
end

-- Light that comes in where it tears: jagged lines from the roof down the walls of a bag.
local function cracks(Shape, r: number, colour): any
	local out = Shape.new()
	for i = 1, 7 do
		local points = {}
		for k = 0, 4 do
			local a = (i / 7 + (if k % 2 == 0 then 0.012 else -0.014) * (1 + i % 3)) * 2 * math.pi
			local wide = r * ({ 0.66, 0.8, 0.9, 0.94, 0.96 })[k + 1]
			points[k + 1] = { math.cos(a) * wide, 90 - k * (9 + i % 4 * 3), math.sin(a) * wide }
		end
		out:Add(Shape.tube(points, function(t)
			return 1.7 * (1 - t) + 0.15
		end, { sides = 3, smooth = 1, colour = colour }))
	end
	return out
end

-- The roof leans to where the flyer is in the picture.
local function lean(shape: any): any
	for i = 1, #shape.z do
		shape.z[i] -= 0.24 * shape.y[i]
	end
	return shape
end

local function dough(awake: boolean?): any
	return function(make)
		local Shape = make.Shape
		local bag = Shape.lathe({
			{ 62, -4 },
			{ 55, -13 },
			{ 49, -4 },
			{ 50, 14 },
			{ 45, 24 },
			{ 49, 44 },
			{ 43, 56 },
			{ 45, 76 },
			{ 34, 90 },
			{ 18, 98 },
			{ 0, 100 },
		}, {
			sides = 34,
			open = true,
			soft = 180,
			colour = 0xFFFFFF,
			wave = function(a)
				return 1 + 0.07 * math.abs(math.sin(a * 4 + 0.6))
			end,
		})
		bag:Paint(function(_, y)
			local thin = math.clamp(y / 100, 0, 1)
			if y > 12 and y < 28 or y > 48 and y < 60 then
				return Shape.Colour.mix(0x5F9BE8, 0x9CC8FF, thin) -- the folds
			end
			return Shape.Colour.mix(0x9CC8FF, 0xFFF4CF, thin * thin)
		end)
		bag:Calm(0.9)
		bag:Turn(-90, 0, 0) -- its roof is the front now
		if awake == nil then
			return { make.Craft.piece(lean(bag:Turn(90, 0, 0)), "SmoothPlastic") }
		end
		local face = Shape.new()
		if awake then -- smaller: the roof is nearer to the lens by then
			for _, side in { -1, 1 } do
				Ink.on(bag, Ink.eye(Shape, 9.5, { points = 32 }), side * 9.5, 20, face, 2)
				Ink.on(bag, Ink.disc(Shape, 6, 4, Ink.CHEEK, 32):Plain("ball"), side * 16, 12, face, 2)
			end
			Ink.on(bag, Ink.disc(Shape, 5, 7, Ink.INK, 32):Minor(), 0, 11, face, 2)
		else
			for _, side in { -1, 1 } do
				local lid = Ink.line(Shape, { { -8, 2 }, { -3, -2.4 }, { 3, -2.4 }, { 8, 2 } }, 1.8)
				Ink.on(bag, lid, side * 16, 4, face, 2)
				Ink.on(bag, Ink.disc(Shape, 11, 7, Ink.CHEEK, 32):Plain("ball"), side * 25, -10, face, 2)
			end
			Ink.on(bag, Ink.mouth(Shape, 12, 12, { points = 32 }), 0, -10, face, 2)
		end
		face:Turn(90, 0, 0)
		local pieces = { make.Craft.piece(lean(face), "SmoothPlastic") }
		if awake then
			pieces[2] = make.Craft.piece(lean(cracks(Shape, 46, 0xFFF0B0)), "Neon", { light = true })
		end
		return pieces
	end
end

-- Grass that is lighter towards its middle; at its rim it is the grass around it, so that nobody sees where it ends.
local function glade(Shape, wide: number, deep: number, count: number): any
	local patch = Shape.new()
	local owner = patch:Part("box")
	local rows = { { 1, 0x86CA62 }, { 0.72, 0x93D269 }, { 0.36, 0xAEDC76 } }
	for r, row in rows do
		for i = 1, count do
			local a = i / count * 2 * math.pi
			local wave = 1 + 0.12 * math.sin(a * 3 + r) + 0.07 * math.sin(a * 5 + 2)
			patch:Vertex(math.cos(a) * wide * row[1] * wave, 0.05 * r, math.sin(a) * deep * row[1] * wave)
		end
	end
	local middle = patch:Vertex(0, 0.2, 0)
	for r = 1, 3 do
		for i = 1, count do
			local n = i % count + 1
			local a, b = (r - 1) * count + i, (r - 1) * count + n
			local from = #patch.f
			if r < 3 then
				patch:Quad(a, a + count, b + count, b, 0xFFFFFF, -1, owner)
			else
				patch:Triangle(a, middle, b, 0xFFFFFF, -1, owner)
			end
			for k = from + 1, #patch.f do
				local ring = math.min(3, (patch.f[k] - 1) // count + 1)
				patch.c[k] = rows[ring][2]
			end
		end
	end
	return patch
end

return {
	-- Rolling hills for the horizon, 340 wide, front +z: painted meadows, a line of trees, a house. No ink so far away.
	["toon/downs"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local downs, high =
				hills(Shape, 26, 9, { { 0, 150, 52 }, { -104, 92, 34 }, { 98, 104, 40 } }, 62, 0)
			-- Trees in a line that comes over the hill, and a few that stand alone.
			local function crown(x: number, z: number, size: number, tone: number)
				local r = size * 0.5
				local ball = Shape.lathe({
					{ 0, r * 1.12 },
					{ r * 0.62, r * 0.9 },
					{ r * 0.98, r * 0.3 },
					{ r * 0.94, -r * 0.35 },
					{ r * 0.5, -r * 0.95 },
				}, { sides = 9, smooth = 1, open = true, soft = 180, colour = tone })
				local top, low = Shape.Colour.mix(tone, 0xE4F28C, 0.42), Shape.Colour.mix(tone, 0x2C8C6C, 0.4)
				ball:Paint(function(_, y)
					return Shape.Colour.mix(low, top, math.clamp(y / size + 0.5, 0, 1))
				end)
				downs:Add(ball:Calm(0.9), x, high(x, z) + size * 0.36, z)
			end
			for i = 0, 5 do
				local size = 15 - 4 * math.abs(math.sin(i * 1.9))
				crown(-58 + i * 14.5, 16 - i * 3.4 + 3 * math.sin(i * 2.6), size, 0x5FBE62)
			end
			for i, at in { { 74, 26, 17 }, { 128, 12, 13 }, { -118, 22, 16 }, { 14, 44, 12 } } do
				crown(at[1], at[2], at[3], if i % 2 == 0 then 0x74CB62 else 0x57B56A)
			end
			local x, z = 97, 26
			local y = high(x, z)
			downs:Add(Shape.box(Vector3.new(13, 14, 11), { colour = 0xFFF3DC }), x, y + 4, z)
			downs:Add(
				Shape.lathe({ { 0, 11 }, { 12, 0 }, { 0, 0 } }, { sides = 4, colour = 0xF0847C })
					:Turn(0, 45, 0),
				x,
				y + 10.6,
				z
			)
			return { make.Craft.piece(downs, "SmoothPlastic") }
		end,
	},
	-- What stands behind them: taller, paler, almost sky.
	["toon/downs_far"] = {
		landmark = true,
		make = function(make)
			local far =
				hills(make.Shape, 22, 5, { { -20, 150, 74 }, { -120, 100, 50 }, { 104, 120, 60 } }, 60, 0.62)
			return { make.Craft.piece(far, "SmoothPlastic") }
		end,
	},

	-- A giant asleep under the meadow as under a blanket. 170 long, front +z.
	["toon/sleeper"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local body = Shape.puff(
				{ { 58, 6, 0, 46 }, { 14, 4, 0, 44 }, { -28, 2, 0, 36 }, { -62, 0, 0, 28 } },
				{
					detail = 3,
					blend = 0.35,
					colour = GRASS,
				}
			)
			local head = Shape.ball(Vector3.new(66, 58, 60), 3, 2.2):Paint(0xFFC79B):Move(92, 16, 6)
			local face = Shape.new()
			for _, side in { -1, 1 } do
				Ink.on(
					head,
					Ink.line(Shape, { { -6, 2 }, { -3, -1.6 }, { 3, -1.6 }, { 6, 2 } }, 1.2),
					92 + side * 12,
					20,
					face,
					1.2
				)
				Ink.on(head, Ink.disc(Shape, 9, 6, Ink.CHEEK, 9):Minor(), 92 + side * 21, 10, face, 1)
			end
			Ink.on(head, Ink.mouth(Shape, 14, 9), 92, 7, face, 1.2)
			face:Add(Shape.ball(Vector3.new(15, 13, 13), 2):Paint(0xFF8A5B), 92, 14, 38)
			body:Add(head)
			-- A nightcap that is a tent of the meadow scouts.
			local cap = Shape.tube(
				{ { 90, 36, 4 }, { 86, 56, 2 }, { 74, 70, 0 }, { 58, 72, 0 }, { 48, 62, 0 } },
				function(t)
					return 27 * (1 - t) ^ 0.8 + 1.5
				end,
				{ sides = 7, smooth = 1, colour = 0xFF5A5F }
			)
			cap:Split(function(x, y)
				return math.sin((x - y) * 0.2)
			end, 0xFFFDF5)
			cap:Add(Shape.ball(13, 2):Paint(0xFFFDF5), 46, 55, 0)
			body:Add(cap)
			body:Add(face)
			return make.Craft.toon(body, { unit = 70, line = 1.1, strokes = 0, shine = false, shade = 0.28 })
		end,
	},

	-- A patch of other grass, 100 across, for lying on the ground.
	["toon/patch"] = function(make)
		return { make.Craft.piece(glade(make.Shape, 50, 33, 22):Calm(0.4), "SmoothPlastic") }
	end,

	-- A face in the grass, 90 across, for lying on the ground; its chin towards +z.
	["toon/mown"] = function(make)
		local Shape = make.Shape
		local face = Shape.new()
		face:Add(Shape.tube(
			Ink.ring(20, function()
				return 42
			end),
			3,
			{ closed = true, sides = 3, colour = FRESH }
		))
		for _, side in { -1, 1 } do
			face:Add(Ink.disc(Shape, 12, 19, FRESH, 10), side * 15, 10, 0)
		end
		face:Add(
			Shape.tube(
				{ { -23, -8, 0 }, { -12, -21, 0 }, { 12, -21, 0 }, { 23, -8, 0 } },
				3,
				{ sides = 3, smooth = 3, colour = FRESH }
			)
		)
		return { make.Craft.piece(face:Turn(-90, 0, 0):Scale(1, 0.03, 1), "SmoothPlastic") }
	end,

	-- The land behind the ground, 2048 across: from grass into the haze. The map is towards -z ...
	["toon/land_side"] = land(function(x, z)
		return math.max(0, z + 1024) + math.abs(x) * 0.1
	end),
	-- ... and in the corner towards -x and -z.
	["toon/land_corner"] = land(function(x, z)
		return math.sqrt((x + 1024) ^ 2 + (z + 1024) ^ 2) + 60
	end),

	-- A bed of tall flowers and grass, 34 across: one drawing for all of it. Every flower is a cup of five petals.
	["toon/flowers"] = function(make)
		local Shape = make.Shape
		local bed = Shape.new()
		local tones = { 0xFF8A8F, 0xFFFDF5, 0xFFA3CF, 0xC3A6FF, 0xFFD968 }
		for i = 0, 7 do
			local a, r = i * 2.4, 4.6 * math.sqrt(i) + 1
			local x, z = math.cos(a) * r, math.sin(a) * r * 0.72
			local tall = 2.8 + 1.7 * math.abs(math.sin(i * 1.7))
			bed:Add(
				Shape.tube({ { x - 0.4, 0, z }, { x, tall, z } }, 0.24, { sides = 3, colour = 0x4E9E45 })
					:Minor()
			)
			local size = 1.7 + 0.45 * (i % 3)
			local tint = tones[i % 5 + 1]
			local heart = if i % 5 == 4 then 0xF08A3C else Ink.GOLD
			local cup = Shape.lathe(
				{ { size, 0.5 * size }, { size * 0.36, 0.06 * size }, { 0, 0.16 * size } },
				{
					sides = 15,
					open = true,
					soft = 180,
					colour = tint,
					wave = function(b)
						return 0.86 + 0.2 * math.cos(b * 5)
					end,
				}
			)
			cup:Paint(function(cx, _, cz)
				local far = math.sqrt(cx * cx + cz * cz) / size
				return if far < 0.2
					then heart
					else Shape.Colour.mix(heart, tint, math.clamp(far * 1.5 - 0.1, 0, 1))
			end)
			local under = Shape.lathe({ { 0, 0 }, { size, 0.46 * size } }, {
				sides = 15,
				open = true,
				soft = 180,
				colour = Shape.Colour.dark(tint, 0.14),
				wave = function(b)
					return 0.86 + 0.2 * math.cos(b * 5)
				end,
			})
			cup:Add(under)
			bed:Add(cup:Turn(26 + 12 * math.sin(i * 1.7), i * 70, 0):Minor(), x, tall, z)
		end
		for i = 0, 8 do
			local a = i * 2.4 + 1
			local r = 3.4 * math.sqrt(i) + 2
			bed:Add(
				Shape.slab(
					Shape.Outline.leaf(3.8, 1.1, 2),
					0.2,
					{ colour = if i % 2 == 0 then 0x5DB84F else 0x8AD063 }
				)
					:Move(0, 1.7, 0)
					:Turn(-16, i * 77, 12),
				math.cos(a) * r,
				0,
				math.sin(a) * r * 0.72
			)
		end
		return { make.Craft.piece(bed:Calm(0.5), "SmoothPlastic") }
	end,

	-- Stepping stones along z, 100 long and 14 wide: from the plaza to a ranch.
	["toon/steps"] = function(make)
		local Shape = make.Shape
		local steps = glade(Shape, 21, 46, 16) -- the grass is trodden light where everybody walks
		for i = 0, 8 do
			local colour = if i % 3 == 0 then 0xFFE3A8 elseif i % 3 == 1 then 0xFFF3DC else 0xFFCF8F
			local step = stone(Shape, 12 - 3 * (i % 2), colour, 13, i)
			if i % 8 == 0 then
				-- Somebody heavy went in and out here: a print on the first and on the last one.
				local tone = Shape.Colour.dark(colour, 0.2, 0.7)
				local print = Ink.disc(Shape, 4.6, 3.6, tone, 9)
				for toe = 0, 3 do
					local a = math.rad(35 + toe * 36.7)
					print:Add(Ink.disc(Shape, 1.6, 2, tone, 5), math.cos(a) * 3.3, math.sin(a) * 3.1 + 0.4, 0)
				end
				step:Add(print:Turn(-90, 14, 0):Minor(), 0.2, 0.93, 0.9)
			end
			steps:Add(step, (i % 2 - 0.5) * 5, 0, -45 + i * 11.2)
		end
		return { make.Craft.piece(steps:Calm(0.6), "SmoothPlastic") }
	end,

	-- A quarter of the plaza around the stalk: from 58 to 82 studs, big round slabs in two rows.
	["toon/plaza"] = function(make)
		local Shape = make.Shape
		local plaza = Shape.new()
		for row = 0, 1 do
			local count = 6 + row
			for i = 0, count - 1 do
				local a = (i + 0.5 + row * 0.2) / (count + row * 0.2) * math.pi / 2
				local r = 63 + row * 14
				local tone = (i + row * 2) % 3
				local colour = if tone == 0 then 0xFFE3A8 elseif tone == 1 then 0xFFF3DC else 0xFFB9A0
				plaza:Add(stone(Shape, 12.6, colour, 10, i * 2), math.cos(a) * r, 0, math.sin(a) * r)
			end
		end
		return { make.Craft.piece(plaza:Calm(0.6), "SmoothPlastic") }
	end,

	-- A tree like a lollipop that melted a little, 18 tall.
	["toon/lolly"] = function(make)
		local Shape = make.Shape
		local tree = Shape.tube({ { 0, -0.5, 0 }, { 0.8, 4, 0 }, { -0.3, 9, 0 } }, function(t)
			return 1.3 - 0.4 * t
		end, { sides = 5, smooth = 1, colour = Ink.BARK })
		local crown = Shape.bunch(
			{ { 0, 13, 0, 5 }, { 3.6, 10.6, 0.5, 3.2 }, { -3.6, 10.4, 0, 3.4 }, { 0.4, 10.4, 3, 3.1 } },
			{
				detail = 2,
				colour = 0x46C94F,
			}
		)
		crown:Split(function(x, y, z)
			local a = math.atan2(z, x)
			return math.sin(a + y * 0.9) - 0.45
		end, FRESH)
		tree:Add(crown)
		return make.Craft.toon(tree, { unit = 9, line = 0.26, strokes = 0, shine = false, shade = 0.28 })
	end,

	-- An island of 34. From below: two stout roots like the feet of somebody who dangles them, one in a striped sock, and a
	-- bat that hangs between them and sleeps.
	["toon/isle_root"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local land = isle(Shape, 17, 13, 3):Calm(0.45)
			for side = -1, 1, 2 do
				local sock = side == 1
				local x = side * 9
				local leg = Shape.lathe({ { 3.4, 3 }, { 3.1, -3 }, { 3.6, -9 }, { 0, -11 } }, {
					sides = 6,
					open = true,
					colour = if sock then 0xFFFFFF else Ink.BARK,
				})
				-- The foot points outwards.
				leg:Add(
					Shape.ball(Vector3.new(7, 5, 10), 1):Paint(if sock then 0xFF4F58 else Ink.BARK),
					0,
					-9.6,
					3
				)
				if sock then
					for i = 0, 1 do
						leg:Add(
							Shape.lathe(
								{ { 3.7, 1.2 }, { 3.8, -1.2 } },
								{ sides = 6, open = true, colour = 0xFF4F58 }
							),
							0,
							0.4 - i * 4.4,
							0
						)
					end
				else
					leg:Add(Shape.ball(2.6, 1):Paint(Ink.BARK), -1.6, -10, 7.8)
				end
				land:Add(leg:Turn(0, side * 40, side * 8):Calm(0.85), x, -10, 3)
			end
			-- Upside down from the tip: wings folded, ears down.
			local bat = Shape.ball(Vector3.new(6, 9, 5.4), 1):Paint(0x8A66E0)
			for side = -1, 1, 2 do
				bat:Add(
					Shape.lathe({ { 0, -3.4 }, { 1.5, 0 } }, { sides = 3, open = true, colour = 0x5A3FA6 }),
					side * 1.9,
					-3.6,
					0
				)
				bat:Add(
					Shape.lathe({ { 0, 5.4 }, { 2.4, 1.6 }, { 0, -4.6 } }, { sides = 4, colour = 0x5A3FA6 })
						:Scale(0.5, 1, 1.2),
					side * 3,
					1,
					0
				)
			end
			land:Add(bat:Calm(0.85), 0, -18.5, 0)
			local eyes = Shape.new() -- it sleeps on both sides: one passes it on either
			for i = 0, 3 do
				local front = i // 2 * 2 - 1
				eyes:Add(
					Ink.disc(Shape, 1.9, 0.6, Ink.INK, 6):Turn(0, if front == 1 then 0 else 180, 0),
					(i % 2 - 0.5) * 2.6,
					-19.6,
					front * 3.2
				)
			end
			local pieces =
				make.Craft.toon(land, { unit = 22, line = 0.4, strokes = 0, shine = false, shade = 0.28 })
			pieces[1].shape:Add(eyes)
			return pieces
		end,
	},

	-- An island of 34 with a street of lamps hanging under it.
	["toon/isle_lamp"] = {
		landmark = true,
		make = function(make)
			local Shape, Craft = make.Shape, make.Craft
			local land = isle(Shape, 17, 13, 8)
			local lamps = Shape.new()
			for i, at in { { -9, 3, 11 }, { 0, -4, 19 }, { 8.5, 4, 14 } } do
				local x, z, long = at[1], at[2], at[3]
				land:Add(
					Shape.tube({ { x, -4, z }, { x, -4 - long, z } }, 0.28, { sides = 3, colour = Ink.INK })
				)
				land:Add(
					Shape.lathe(
						{ { 0, 2.2 }, { 1.2, 1.7 }, { 3.3, 0 }, { 0, 0 } },
						{ sides = 6, colour = if i == 2 then 0xFF5A5F else SKYBLUE }
					),
					x,
					-5 - long,
					z
				)
				lamps:Add(Shape.ball(3.8, 2), x, -6 - long, z)
			end
			lamps:Paint(0xFFE27A)
			return Craft.pieces(
				Craft.toon(land, { unit = 22, line = 0.4, strokes = 0, shine = false, shade = 0.28 }),
				{ Craft.piece(lamps, "Neon", { light = true }) }
			)
		end,
	},

	-- A big far island, 60 across, whose pond runs over: a waterfall of paint, 76 long.
	["toon/isle_fall"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local land = isle(Shape, 30, 30, 5)
			land:Add(
				Shape.lathe({ { 0, 4.4 }, { 11, 4.2 }, { 12.5, 3 } }, { sides = 9, colour = SKYBLUE }),
				2,
				0,
				8
			)
			local fall = Shape.tube({
				{ 3, 3, 16 },
				{ 3, 3.4, 26 },
				{ 3, -2, 33.5 },
				{ 3, -24, 35 },
				{ 3.5, -50, 35 },
				{ 3, -76, 35 },
			}, function(t)
				return 4.4 + 2.4 * t
			end, { sides = 6, smooth = 1, colour = 0x8FDBFF })
			for i = -1, 1 do
				land:Add(Shape.tube({
					{ 3 + i * 2.6, 6, 26 },
					{ 3 + i * 3.4, -4, 38.6 },
					{ 3 + i * 4, -60 + i * 9, 41 - math.abs(i) },
				}, 0.8, { sides = 3, smooth = 1, colour = 0xFFFFFF }):Minor())
			end
			land:Add(fall)
			land:Add(
				Shape.bunch({ { 0, 0, 0, 7.4 }, { 6, -1, 1, 5.6 } }, { detail = 2, colour = 0xFFFFFF }),
				3,
				-78,
				35
			)
			local tree = Shape.lathe(
				{ { 0, 30 }, { 7, 20 }, { 4, 19 }, { 9, 10 }, { 0, 10 } },
				{ sides = 6, colour = 0x2F9E4F }
			)
			land:Add(tree, -14, 0, -6)
			return make.Craft.toon(land, { unit = 40, line = 0.6, strokes = 0, shine = false, shade = 0.28 })
		end,
	},

	-- A cloud, 40 across, white above and sky below.
	["toon/puffy"] = function(make)
		local Shape = make.Shape
		local cloud = Shape.bunch({
			{ 0, 2, 0, 9 },
			{ 11, 0, 1, 7 },
			{ -11, 0, 0, 7.4 },
			{ 4, 6.4, -1, 6.8 },
			{ 19, -1.4, 0, 4.6 },
			{ -19, -1, 0, 4.8 },
		}, { detail = 2, colour = 0xFFFFFF })
		cloud:Flat(-5)
		return make.Craft.toon(cloud, { unit = 22, line = 0.4, strokes = 0, shine = false, shade = 0.26 })
	end,

	-- The ceiling: clouds as big as houses, 124 across, seen from below. Something pink and sweet drips through from above.
	["toon/ceil"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local cloud = ceiling(Shape)
			for i, at in { { 20, 6, 15 }, { -26, -12, 24 }, { 4, 30, 10 } } do
				local long = at[3]
				cloud:Add(
					Shape.lathe({
						{ 0, 0 },
						{ 9, -1 },
						{ 6, -6 },
						{ 3, -6 - long * 0.5 },
						{ 4.6, -6 - long },
						{ 0, -11 - long },
					}, {
						sides = 7,
						smooth = 1,
						colour = if i == 2 then TEAL else PINK,
					}),
					at[1],
					-17,
					at[2]
				)
			end
			return make.Craft.toon(cloud, { unit = 60, line = 1.1, strokes = 0, shine = false, shade = 0.2 })
		end,
	},
	-- The one in the way, pushed up by a head: a cloud open below, 100 up, seen from inside. It gets thinner, light comes in.
	["toon/dough"] = { landmark = true, make = dough() },
	["toon/dough_nap"] = { landmark = true, make = dough(false) },
	["toon/dough_wide"] = { landmark = true, make = dough(true) },
	-- One of them has a face and sleeps; its nose points down.
	["toon/ceil_nap"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local cloud = ceiling(Shape):Turn(-90, 0, 0) -- its belly is the front now
			local face = Shape.new()
			for _, side in { -1, 1 } do
				Ink.on(
					cloud,
					Ink.line(Shape, { { -7, 2 }, { -3, -2 }, { 3, -2 }, { 7, 2 } }, 1.3),
					side * 14,
					6,
					face,
					1.4
				)
				Ink.on(cloud, Ink.disc(Shape, 11, 7, Ink.CHEEK, 10):Minor(), side * 22, -5, face, 1.2)
			end
			Ink.on(cloud, Ink.mouth(Shape, 12, 12), 0, -4, face, 1.4)
			cloud:Turn(90, 0, 0)
			face:Turn(90, 0, 0)
			local pieces =
				make.Craft.toon(cloud, { unit = 60, line = 1.1, strokes = 0, shine = false, shade = 0.2 })
			pieces[1].shape:Add(face)
			return pieces
		end,
	},
	-- What is left where somebody flew through: a hole in the shape of a flyer with spread arms. Its head points to -z.
	["toon/ceil_hole"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local half = {
				{ 0, -20 },
				{ 4.5, -18 },
				{ 5.8, -13.5 },
				{ 4, -9.5 },
				{ 8, -8 },
				{ 17, -12.5 },
				{ 22, -11.5 },
				{ 23, -7 },
				{ 18, -3.5 },
				{ 8, 0 },
				{ 6.6, 5 },
				{ 7.6, 10 },
				{ 13.5, 18 },
				{ 10, 23 },
				{ 5, 21 },
				{ 0, 10 },
			}
			local hole = {}
			for i = 1, #half do
				hole[i] = { half[i][1] * 1.4, half[i][2] * 1.4 }
			end
			for i = #half - 1, 2, -1 do
				table.insert(hole, { -half[i][1] * 1.4, half[i][2] * 1.4 })
			end
			local plate = Shape.new()
			local rows = {}
			-- outer rim below, hole below, hole above, outer rim above
			for row = 1, 4 do
				rows[row] = {}
				for i, p in hole do
					local far = math.sqrt(p[1] * p[1] + p[2] * p[2])
					local out = if row == 1 or row == 4 then 50 / far else (if row == 2 then 1 else 1.04)
					rows[row][i] = plate:Vertex(p[1] * out, if row <= 2 then -9 else 9, p[2] * out)
				end
			end
			local owner = plate:Part("rod")
			local count = #hole
			for row = 1, 3 do
				for i = 1, count do
					local n = i % count + 1
					local tone = if row == 2 then 0xFFB9DC else 0xFFFFFF
					plate:Quad(
						rows[row][i],
						rows[row][n],
						rows[row + 1][n],
						rows[row + 1][i],
						tone,
						0.6,
						owner
					)
				end
			end
			plate:Outward()
			for i = 0, 6 do
				local a = i / 7 * 2 * math.pi
				plate:Add(
					Shape.ball(Vector3.new(43, 28 + 5 * (i % 2), 43), 2):Paint(0xFFFFFF),
					math.cos(a) * 52,
					0,
					math.sin(a) * 52
				)
			end
			return make.Craft.toon(plate, { unit = 60, line = 1, strokes = 0, shine = false, shade = 0.2 })
		end,
	},
}
