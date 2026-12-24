-- Islands, what hangs and floats, and the ceiling: ponds that clouds carry, seen from below.
local Far = require(game:GetService("ReplicatedStorage").Packages.Far)

local Skin = require(script.Parent.Parent.Skin)
local Feast = require(script.Parent.Parent.Feast)
local Fox = require(script.Parent.Parent.Fox)

local V = Vector3.new
local cos, sin, pi = math.cos, math.sin, math.pi

local LOOK = { unit = 14, line = 0.3, strokes = 0, shine = false, shade = 0.26, ink = Feast.INK }

-- Moss that hangs over violet rock.
local function ground(Shape: any, radius: number, depth: number, seed: number): any
	local isle = Shape.isle(radius, depth, {
		top = 0x7FD08C,
		side = 0x9A86DC,
		seed = seed,
		dome = radius * 0.08,
		lip = radius * 0.24,
		teeth = 1,
		sides = 9,
	})
	isle:Split(function(_, y)
		return -depth * 0.55 - y
	end, 0x6F5CC0)
	return isle
end

-- A lantern on a rope that hangs from y = 0.
local function hanging(
	Shape: any,
	light: any,
	dark: any,
	x: number,
	y: number,
	z: number,
	long: number,
	size: number
)
	local lamp, cap = Feast.lantern(Shape, size, { ribs = 2, sides = 8, caps = 6 })
	light:Add(lamp, x, y - long, z)
	dark:Add(cap, x, y - long, z)
	dark:Add(Shape.box(V(0.3, long, 0.3), { colour = Feast.STRAW }), x, y - long / 2, z)
end

local DEEP, SHORE = 0x2A48A8, 0x63D3F2

-- A pond in a flower: a lotus 116 across holds it, its water at 0. A belly of water hangs through, clear at its shore and
-- deep in the middle; two rows of petals stand around it, drawn with a line of ink along their rims.
local BELLY = {
	{ 0, -11, 0x1E3A9E },
	{ 13, -10.4, 0x2350BC },
	{ 25, -8.6, 0x2B6FD6 },
	{ 35, -5.8, 0x3F9DEB },
	{ 43, -2, 0x6BD8F5 },
}
local function belly(r: number): number
	return -11 + 9 * (r / 43) ^ 2
end

-- How wide a petal is on its way from root to tip.
local WIDE = { 0.54, 0.79, 0.95, 1, 0.91, 0.69, 0.38, 0 }

--[[
	One petal of a lotus, its root at the origin, growing to +z and up: `long`, `wide`, `rise` = how high its tip stands,
	`rows` = steps along it. Both sides, each with its own colours, and ink around its rim.
]]
local function petal(Shape: any, long: number, wide: number, rise: number, rows: number, line: number): any
	local out = Shape.new()
	local of, mix = Shape.Colour.of, Shape.Colour.mix
	local function at(u: number, v: number, off: number): (number, number, number)
		local k = v * (#WIDE - 1)
		local low = math.min(math.floor(k), #WIDE - 2)
		local w = WIDE[low + 1] + (WIDE[low + 2] - WIDE[low + 1]) * (k - low)
		-- A bowl along and across: its rims stand higher than its middle.
		local x = u * (w * wide / 2 + (if v < 1 then off else 0))
		local z = long * sin(v * 1.35) / sin(1.35) + (if v == 1 then off * 1.6 else 0)
		return x, rise * v ^ 1.8 + wide * 0.13 * u * u * w, z
	end
	local function row(i: number): number
		return 1 - (1 - i / rows) ^ 1.35 -- closer together towards the tip, where it turns
	end
	for side = 1, -1, -2 do
		-- side 1 = what one sees from above: pale at the root, pink at the tip; below the other way round.
		local grid = {}
		for i = 0, rows - 1 do
			grid[i] = {}
			for k = 1, 4 do
				local x, y, z = at((k - 2.5) / 1.5, row(i), 0)
				grid[i][k] = out:Vertex(x, y + side * 0.12, z)
			end
		end
		local x, y, z = at(0, 1, 0)
		local tip = out:Vertex(x, y + side * 0.12, z)
		for i = 0, rows - 1 do
			for k = 1, 3 do
				local a, d = grid[i][k], grid[i][k + 1]
				if i == rows - 1 then
					if side == 1 then
						out:Triangle(a, tip, d, 0xFFFFFF, 180, 0)
					else
						out:Triangle(a, d, tip, 0xFFFFFF, 180, 0)
					end
				elseif side == 1 then
					out:Quad(a, grid[i + 1][k], grid[i + 1][k + 1], d, 0xFFFFFF, 180, 0)
				else
					out:Quad(a, d, grid[i + 1][k + 1], grid[i + 1][k], 0xFFFFFF, 180, 0)
				end
			end
		end
	end
	-- One soft run of colour, no tone of its own for every cell.
	out:Paint(function(x, _, z, _, ny)
		local v, side = z / long, math.abs(x) / wide * 0.5
		if ny > 0 then
			return mix(0xFFF6FA, 0xFF86BE, math.clamp(v * 1.15 - 0.22 + side, 0, 1))
		end
		return mix(0xFF7DB6, 0xFFEAF3, math.clamp(v * 1.2 - side * 0.7, 0, 1))
	end)
	if line == 0 then
		return out
	end
	-- The ink: a band around the rim, seen from both sides.
	local ink = of(0x7A2F78)
	local rim = {}
	for i = 0, rows do
		table.insert(rim, { if i == rows then 0 else -1, row(i) })
	end
	for i = rows - 1, 0, -1 do
		table.insert(rim, { 1, row(i) })
	end
	for side = 1, -1, -2 do
		local inner, outer = {}, {}
		for i, p in rim do
			local x, y, z = at(p[1], p[2], 0)
			inner[i] = out:Vertex(x, y, z)
			x, y, z = at(p[1], p[2], line)
			outer[i] = out:Vertex(x, y, z)
		end
		for i = 1, #rim - 1 do
			if side == 1 then
				out:Quad(inner[i], outer[i], outer[i + 1], inner[i + 1], ink, 180, 0)
			else
				out:Quad(inner[i], inner[i + 1], outer[i + 1], outer[i], ink, 180, 0)
			end
		end
	end
	return out
end

-- `plain`: for who is far away. There are two dozen of them in the ceiling, and a look down shows them all: no ink, no lights on
-- the water, fewer sides.
local function lotus(make: any, plain: boolean): any
	local Shape = make.Shape
	local mix = Shape.Colour.mix
	local water = Shape.new()
	local of, count = Shape.Colour.of, if plain then 12 else 18
	local rows = {}
	for k, row in BELLY do
		rows[k] = {}
		for i = 1, if k == 1 then 1 else count do
			local a = i / count * 2 * pi
			rows[k][i] = water:Vertex(cos(a) * row[1], row[2], sin(a) * row[1])
		end
	end
	for i = 1, count do
		local n = i % count + 1
		water:Triangle(rows[1][1], rows[2][i], rows[2][n], of(BELLY[1][3]), -1, 0)
		for k = 2, #BELLY - 1 do
			-- One tone a ring, its edge drawn in steps: water as it is painted.
			water:Quad(rows[k][i], rows[k + 1][i], rows[k + 1][n], rows[k][n], of(BELLY[k][3]), -1, 0)
		end
	end
	-- From above: deep in the middle, clear at the shore, one tone a ring as well.
	local TOP = { { 0, 0x2B56C6 }, { 20, 0x2F66D6 }, { 31, 0x3F8CEA }, { 39, 0x6FCFF5 }, { 43, 0xD8F6FF } }
	local last
	for k, row in TOP do
		local ring = {}
		for i = 1, if k == 1 then 1 else count do
			local a = (i + 0.5 * (k % 2)) / count * 2 * pi
			local r = row[1] * (1 + 0.035 * sin(a * 5 + k))
			ring[i] = water:Vertex(cos(a) * r, 0.4, sin(a) * r)
		end
		if k == 2 then
			for i = 1, count do
				water:Triangle(last[1], ring[i % count + 1], ring[i], of(row[2]), -1, 0)
			end
		elseif k > 2 then
			for i = 1, count do
				local n = i % count + 1
				if k % 2 == 1 then
					water:Triangle(last[n], ring[n], ring[i], of(row[2]), -1, 0)
					water:Triangle(last[n], ring[i], last[i], of(row[2]), -1, 0)
				else
					water:Triangle(last[i], last[n], ring[n], of(row[2]), -1, 0)
					water:Triangle(last[i], ring[n], ring[i], of(row[2]), -1, 0)
				end
			end
		end
		last = ring
	end
	-- Rings on it, pale and thin, wherever a light touches the water: one below, one above.
	local LIGHTS = { { -15, 4, 11 }, { 17, -15, 9 }, { 7, 24, 8 } }
	for _, at in if plain then {} else LIGHTS do
		for face = -1, 1, 2 do
			local r, count2 = at[3], 14
			local first = #water.x
			for i = 0, count2 - 1 do
				local a = i / count2 * 2 * pi
				for far = 0, 1 do
					local x, z = at[1] + cos(a) * (r + far * 0.9), at[2] + sin(a) * (r + far * 0.9)
					water:Vertex(x, if face < 0 then belly(math.sqrt(x * x + z * z)) - 0.5 else 0.6, z)
				end
			end
			for i = 0, count2 - 1 do
				local a, b = first + i * 2 + 1, first + (i + 1) % count2 * 2 + 1
				if face < 0 then
					water:Quad(a, a + 1, b + 1, b, of(0xD8F6FF), -1, 0)
				else
					water:Quad(a, b, b + 1, a + 1, of(0xBDEBFF), -1, 0)
				end
			end
		end
	end
	local all = water:Calm(0.8)
	-- The flower: nine long petals that lie open, nine short ones that stand up between them.
	local wide = petal(Shape, 27, 34, 9, if plain then 3 else 5, if plain then 0 else 0.9)
	local tall = petal(Shape, 15, 27, 15, if plain then 2 else 4, if plain then 0 else 0.8)
	for i = 0, 8 do
		local turn = 1 + 0.07 * sin(i * 2.4)
		all:Add(wide:Clone():Scale(1, turn, turn):Move(0, -3.4, 38):Turn(0, i * 40, 0))
		all:Add(tall:Clone():Scale(1, 2 - turn, 1):Move(0, -2.4, 38.5):Turn(0, i * 40 + 20, 0))
	end
	-- Leaves of water lilies, from below dark, from above green with a light side, a notch in each; a flower on two.
	for i, at in { { -20, 22, 8 }, { 26, 8, 6.5 }, { -4, -24, 9 }, { -31, -8, 6 }, { 5, -5, 5 } } do
		local points = { { 0, 0 } }
		for k = 0, 11 do
			local a = (0.4 + k * 0.5) + i
			table.insert(points, { cos(a) * at[3], sin(a) * at[3] })
		end
		local under = belly(math.sqrt(at[1] ^ 2 + at[2] ^ 2)) - 0.6
		local leaf = Feast.leaf(Shape, points, 0x1F8F83)
		all:Add(leaf:Clone():Turn(90, 0, 0), at[1], under, at[2])
		all:Add(
			leaf:Turn(-90, 0, 0):Paint(function(x, _, z)
				return mix(0x3FBF86, 0xA6EBA0, math.clamp((x + z) / at[3] * 0.4 + 0.5, 0, 1))
			end),
			at[1],
			0.9,
			at[2]
		)
		if i % 2 == 1 and not plain then
			all:Add(
				Feast.flower(Shape, at[3] * 0.9, 0xFFF3F8, Feast.DEEP):Turn(-80, i * 50, 0),
				at[1],
				1.8,
				at[2]
			)
		end
	end
	-- Lanterns of paper on little rafts; their light shines through the water.
	local light = Shape.new()
	for i, at in LIGHTS do
		local r = math.sqrt(at[1] ^ 2 + at[2] ^ 2)
		light:Add(
			Feast.disc(Shape, 7.6, 7.6, 0xFFA648, 12):Turn(90, 0, 0):Paint(function(x, _, z)
				return mix(0xFFD98A, 0xF07A2C, math.clamp((x * x + z * z) / 13, 0, 1))
			end),
			at[1],
			belly(r) - 0.7,
			at[2]
		)
		local lamp = Shape.lathe(
			{ { 2.6, 1.2 }, { 3, 3.4 }, { 2.7, 6.4 }, { 1.7, 6.6 }, { 0, 5.4 } },
			{ sides = 6, open = true, colour = 0xFF9A3C }
		):Outward()
		lamp:Paint(function(x, y, z)
			-- Bright over its flame, deep at foot and rim.
			local rim = math.sqrt(x * x + z * z)
			if y > 5 and rim < 1.9 then
				return mix(0xFFF0B8, 0xFFB54E, rim / 1.9)
			end
			return mix(0xFFB34A, 0xE8582A, math.clamp(math.abs(y - 3.2) / 3.4, 0, 1))
		end)
		light:Add(lamp:Turn(0, i * 25, 0), at[1], 0, at[2])
		if plain then
			continue
		end
		all:Add(
			Shape.box(V(8, 0.9, 8), { colour = 0x8A4A3C }):Turn(0, i * 30, 0):Minor():Calm(0.8),
			at[1],
			0.9,
			at[2]
		)
	end
	return {
		make.Craft.piece(all, "SmoothPlastic", { tile = false }),
		make.Craft.piece(light, "Neon", { light = true }),
	}
end

local function pond(make: any): any
	return lotus(make, false)
end
local function pond_dim(make: any): any
	return lotus(make, true)
end

-- The roof leans to where the flyer is in the picture (Stack/Dough).
local function lean(shape: any): any
	for i = 1, #shape.z do
		shape.z[i] -= 0.24 * shape.y[i]
	end
	return shape
end

-- Light that comes in where it tears: jagged lines from the roof down the walls of the bag.
local function cracks(Shape: any): any
	local out = Shape.new()
	for i = 1, 7 do
		local points = {}
		for k = 0, 4 do
			local a = (i / 7 + (if k % 2 == 0 then 0.012 else -0.014) * (1 + i % 3)) * 2 * pi
			local wide = 46 * ({ 0.66, 0.8, 0.9, 0.94, 0.96 })[k + 1]
			points[k + 1] = { cos(a) * wide, 90 - k * (9 + i % 4 * 3), sin(a) * wide }
		end
		out:Add(Shape.tube(points, function(t)
			return 1.7 * (1 - t) + 0.15
		end, { sides = 3, smooth = 1, colour = 0xFFE7B0 }))
	end
	return out
end

-- The pond gives way: a bag of water, and in its roof the old catfish who sleeps at its bottom. kind "bag", "nap" or "wide".
local function dough(kind: string): any
	return function(make)
		local Shape = make.Shape
		local bag = Shape.lathe({
			{ 60, 2 },
			{ 63, -7 },
			{ 55, -13 },
			{ 50, 0 },
			{ 47, 20 },
			{ 49, 40 },
			{ 44, 62 },
			{ 43, 78 },
			{ 33, 91 },
			{ 17, 98 },
			{ 0, 100 },
		}, { sides = 20, open = true, soft = 180, colour = 0xFFFFFF })
		bag:Paint(function(_, y)
			local thin = math.clamp(y / 100, 0, 1)
			return Shape.Colour.mix(DEEP, 0x9FEAFF, 0.25 + 0.75 * thin)
		end)
		bag:Calm(0.9)
		if kind == "bag" then
			return { make.Craft.piece(lean(bag), "SmoothPlastic") }
		end
		bag:Turn(-90, 0, 0) -- its roof is the front now
		local awake = kind == "wide"
		local face = Shape.new()
		for side = -1, 1, 2 do
			local eye = if awake
				then Feast.eye(Shape, 13, { 0, 0.2 }, Feast.GOLD)
				else Feast.line(Shape, { { -8, 1.6 }, { -3, -2.2 }, { 3, -2.2 }, { 8, 1.6 } }, 1.7)
			Fox.on(bag, eye, side * (if awake then 12 else 19), if awake then 16 else 7, face, 2)
			Fox.on(
				bag,
				Feast.disc(Shape, 10, 6, 0xFF9CC0, 10):Plain("ball"),
				side * (if awake then 20 else 27),
				if awake then 6 else -7,
				face,
				2
			)
			-- Whiskers, long ones, as he has always worn them.
			local list = {}
			for k, p in { { 11, -7 }, { 20, -13 }, { 29, -12 }, { 35, -5 } } do
				local y = p[2] + (if awake then 9 else 0)
				local z = bag:Front(side * p[1], y) or 60
				list[k] = { side * p[1], y, z + 2.5 }
			end
			face:Add(
				Shape.tube(list, { 1.9, 1.5, 1.1, 0.5 }, { sides = 4, smooth = 2, colour = DEEP })
					:Minor()
					:Calm(0.9)
			)
		end
		-- He has come to the feast: a twisted cloth around his head, its knot at one side.
		local band, high = {}, if awake then 36 else 27
		for k = 0, 8 do
			local x = (k - 4) * 9.6
			local y = high - 11 * (x / 38) ^ 2
			band[k + 1] = { x, y, (bag:Front(x, y) or 60) + 1.6 }
		end
		face:Add(Shape.tube(band, 3.7, { sides = 7, smooth = 1, colour = 0xFFF6EA, soft = 180 })
			:Split(function(x, y, z)
				return sin(x * 0.62 + (y - z * 0.5) * 0.42) - 0.15
			end, Feast.LACQUER)
			:Calm(0.8))
		local kx, ky = 23, high - 2.4
		for k = -1, 1, 2 do
			local tail = Shape.slab(
				{ { -2.4, 0 }, { 2.4, 0 }, { 5, 13 }, { 0.6, 10.4 }, { -3.6, 14 } },
				1.2,
				{ colour = if k > 0 then Feast.LACQUER else 0xFFF6EA }
			)
			Fox.on(bag, tail:Turn(0, 0, -24 - k * 26):Calm(0.8), kx, ky, face, 5)
		end
		Fox.on(bag, Shape.ball(V(9, 8, 6), 2):Paint(Feast.LACQUER):Calm(0.8), kx, ky, face, 5)
		if awake then
			Fox.on(bag, Feast.disc(Shape, 11, 13, 0x7A1838, 14):Minor(), 0, 0, face, 2)
			Fox.on(bag, Feast.disc(Shape, 7, 5, 0xFF6F9A, 10):Minor(), 0, -4, face, 2.6)
		else
			local mouth =
				Feast.line(Shape, { { -15, 1.6 }, { -7, -2 }, { 0, -0.6 }, { 7, -2 }, { 15, 1.6 } }, 1.7)
			Fox.on(bag, mouth, 0, -10, face, 2)
			-- Fast asleep: a leaf has settled on his head.
			local points = { { 0, 0 } }
			for k = 0, 9 do
				table.insert(points, { cos(0.4 + k * 0.61) * 13, sin(0.4 + k * 0.61) * 9 })
			end
			Fox.on(bag, Feast.leaf(Shape, points, 0x46C58F), -13, 41, face, 2)
		end
		local pieces = { make.Craft.piece(lean(face:Turn(90, 0, 0)), "SmoothPlastic") }
		if awake then
			pieces[2] = make.Craft.piece(lean(cracks(Shape)), "Neon", { light = true })
		end
		return pieces
	end
end

-- Two of them make a moon that opens like a paper door.
local function moon(side: number): any
	return function(make)
		local Shape = make.Shape
		local mix = Shape.Colour.mix
		local function fan(r: number, z: number, rows: number, colour: any): any
			-- Half a disc in rings, seen from +z.
			local shape, of = Shape.new(), Shape.Colour.of(colour)
			local middle, last = shape:Vertex(0, 0, z), nil
			for k = 1, rows do
				local ring = {}
				for i = 0, 18 do
					local a = pi / 2 + i / 18 * pi
					ring[i] = shape:Vertex(cos(a) * r * k / rows, sin(a) * r * k / rows, z)
				end
				for i = 0, 17 do
					if last then
						shape:Quad(last[i], ring[i], ring[i + 1], last[i + 1], of, -1, 0)
					else
						shape:Triangle(middle, ring[i], ring[i + 1], of, -1, 0)
					end
				end
				last = ring
			end
			return shape
		end
		local out = fan(10, 0, 3, 0xFFC04E)
		out:Paint(function(x, y)
			-- Rice paper with a light behind it: lightest above its middle.
			return mix(0xFFCF66, 0xF5873C, math.clamp((x * x + (y - 1.5) ^ 2) / 105, 0, 1) ^ 1.3)
		end)
		local mark = Shape.new()
		local function pad(x: number, y: number, w: number, h: number, half: boolean?)
			local points = {}
			local from, to = if half then pi / 2 else 0, if half then 1.5 * pi else 2 * pi
			for i = 0, if half then 10 else 13 do
				local a = from + (to - from) * i / (if half then 10 else 14)
				table.insert(points, { cos(a) * w / 2, sin(a) * h / 2 })
			end
			mark:Add(Feast.leaf(Shape, points, 0xEE7233), x, y, 0.06)
		end
		pad(0, -1.9, 6.6, 5, true)
		pad(-1.75, 3, 2.5, 3.2)
		pad(-4.6, 0.7, 2.3, 2.9)
		out:Add(mark)
		if side > 0 then
			out:Mirror("x")
		end
		local rim = fan(10.35, -0.1, 1, 0x9A2A2A)
		if side > 0 then
			rim:Mirror("x")
		end
		return {
			make.Craft.piece(out:Calm(0.9):Plain("ball"), "Neon", { light = true }),
			make.Craft.piece(rim:Calm(0.9), "SmoothPlastic"),
		}
	end
end

return Far.Recipes(
	Skin.matte({
		-- A garden with a shrine for somebody small. 32 across; its top at 0. Lanterns hang from its rock.
		["shrine/isle"] = {
			landmark = true,
			make = function(make)
				local Shape = make.Shape
				local isle = ground(Shape, 16, 15, 2)
				local roof, rafters =
					Feast.roof(Shape, 14, 5, { lift = 2.6, tiles = 0, sides = 16, steps = 1, rafters = 0 })
				isle:Add(Shape.box(V(8.6, 1.2, 8.6), { colour = Feast.WOOD }), -3, 1.6, -3)
				isle:Add(Shape.box(V(6, 5, 6), { colour = Feast.PAPER }), -3, 4.4, -3)
				for i = 0, 3 do
					local a = math.rad(45 + i * 90)
					isle:Add(
						Shape.box(V(0.9, 6, 0.9), { colour = Feast.LACQUER }),
						-3 + cos(a) * 5,
						4.6,
						-3 + sin(a) * 5
					)
				end
				isle:Add(roof, -3, 8, -3)
				-- A lantern of stone.
				isle:Add(
					Shape.lathe({
						{ 1.5, 0 },
						{ 0.6, 0.9 },
						{ 0.6, 3 },
						{ 1.7, 3.6 },
						{ 1.2, 3.8 },
						{ 1.2, 5.4 },
						{ 2.3, 5.5 },
						{ 0, 7.4 },
					}, { sides = 6, colour = Feast.STONE }),
					7.5,
					0.8,
					5
				)
				local pieces = make.Craft.toon(isle, LOOK)
				local light, dark = Shape.new(), Shape.new()
				light:Add(Shape.box(V(3, 3.4, 0.4), { colour = 0xFFB65C }), -3, 4.4, 0.2)
				light:Add(Shape.box(V(1.6, 1.3, 2.6), { colour = 0xFFB65C }), 7.5, 5.4, 5)
				hanging(Shape, light, dark, -5, -9, 5, 6, 4.6)
				hanging(Shape, light, dark, 6, -8, 2, 9, 3.8)
				dark:Add(rafters, -3, 8, -3)
				pieces[1].shape:Add(dark:Calm(0.85):Minor())
				return make.Craft.pieces(pieces, { make.Craft.piece(light, "Neon", { light = true }) })
			end,
		},
		-- A rock with a gate from which water falls out of the picture. 26 across, 46 of water.
		["shrine/isle_fall"] = {
			landmark = true,
			make = function(make)
				local Shape = make.Shape
				local isle = ground(Shape, 13, 13, 5)
				isle:Add(Feast.arch(Shape, 1.35), 0, 0.6, 0)
				local pieces = make.Craft.toon(isle, LOOK)
				-- Five strands of water, each of another length, that part on their way down and end in spray.
				local fall = Shape.new()
				for k = -2, 2 do
					local long = 25 + 5 * sin(k * 2.3) - 2 * math.abs(k)
					fall:Add(Shape.sheet(1, 1, {
						cells = { 1, 7 },
						thick = 0.6,
						colour = ({ 0xFFFFFF, 0xC4F1FF, 0x9FE4F8 })[(k + 2) % 3 + 1],
						at = function(u, v)
							local x = k * 1.25 + (u - 0.5) * 2.5 * math.min(1, (1 - v) * 1.6 + 0.12)
							if v < 0.3 then
								return x, 1.7 - v * 1.5, 1 + v / 0.3 * 12.4
							end
							local t = (v - 0.3) / 0.7
							return x * (1 + 0.35 * t),
								1.2 - long * t ^ 1.4,
								13.4 + 3 * math.sqrt(t) + 0.12 * k
						end,
					}))
					fall:Add(Shape.ball(1.5 + 0.7 * (k % 2), 1):Paint(0xE9FBFF), k * 2, -0.6 - long, 16.6)
				end
				pieces[1].shape:Add(fall:Calm(0.85):Minor())
				return pieces
			end,
		},
		-- A lantern that floats: paper around a flame, 5 high.
		["shrine/lamp"] = function(make)
			local Shape = make.Shape
			local lamp = Shape.lathe(
				{ { 1.5, -2.2 }, { 1.86, -0.6 }, { 2.1, 1.2 }, { 1.5, 2.4 }, { 0, 2.6 } },
				{ sides = 8, colour = 0xFF9A3C }
			)
			Feast.glow(Shape, lamp, 3, 0xFF7A2A, 0xFFA63E, 4)
			lamp:Add(Feast.disc(Shape, 3, 3, 0xFFE08A, 8):Turn(90, 0, 0):Minor(), 0, -2.2, 0)
			local dark = Shape.new()
			for i = 0, 3 do
				dark:Add(
					Shape.tube(
						{ { 1.62, -2.3, 0 }, { 2.24, 1.2, 0 }, { 1.6, 2.5, 0 } },
						0.14,
						{ sides = 3, smooth = 1, colour = Feast.LACQUER }
					):Turn(0, i * 90 + 22, 0)
				)
			end
			return {
				make.Craft.piece(dark:Calm(0.8), "SmoothPlastic"),
				make.Craft.piece(lamp, "Neon", { light = true }),
			}
		end,
		-- A rope with five lanterns, 60 long from -x to +x, hanging through by 9.
		["shrine/garland"] = function(make)
			local Shape = make.Shape
			local light, dark = Shape.new(), Shape.new()
			local points = {}
			for i = 0, 6 do
				local u = i / 3 - 1
				points[i + 1] = { u * 30, -9 * (1 - u * u), 0 }
			end
			dark:Add(Shape.tube(points, 0.3, { sides = 4, smooth = 1, colour = Feast.STRAW }))
			for i = -2, 2 do
				local u = i / 2.7
				local lamp, cap = Feast.lantern(Shape, 4.6, {
					ribs = 1,
					sides = 7,
					caps = 6,
					tassel = false,
					colour = if i % 2 == 0 then Feast.FLAME else 0xF2659F,
					light = if i % 2 == 0 then 0xFFA63E else 0xFFA6CB,
				})
				light:Add(lamp, u * 30, -9 * (1 - u * u) - 3.6, 0)
				dark:Add(cap, u * 30, -9 * (1 - u * u) - 3.6, 0)
			end
			return {
				make.Craft.piece(dark:Calm(0.8), "SmoothPlastic"),
				make.Craft.piece(light, "Neon", { light = true }),
			}
		end,
		["shrine/pond"] = { landmark = true, make = pond },
		["shrine/pond_dim"] = { landmark = true, make = pond_dim },
		["shrine/pond_bag"] = dough("bag"),
		["shrine/pond_nap"] = dough("nap"),
		["shrine/pond_wide"] = dough("wide"),
		-- Half a moon of paper, as large as a hill, the print of a paw on it: its straight side at x = 0, radius 10, the left one.
		["shrine/moon"] = moon(-1),
		["shrine/moon_right"] = moon(1),
		-- What is left of a pond when somebody has gone through: a crown of water that stands still for a moment.
		["shrine/splash"] = function(make)
			local Shape = make.Shape
			local crown = Shape.lathe(
				{ { 30, -2 }, { 33, 4 }, { 41, 22 }, { 38, 21 }, { 29, 5 }, { 25, -2 }, { 30, -2 } },
				{
					sides = 24,
					open = true,
					colour = SHORE,
				}
			):Outward()
			crown:Warp(function(x, y, z)
				if y > 12 then
					local a = math.atan2(z, x)
					local tip = math.abs(sin(a * 4.5 + 0.3)) ^ 2
					return x * (1 + 0.1 * tip), y - 9 + 20 * tip, z * (1 + 0.1 * tip)
				end
				return x, y, z
			end)
			crown:Split(function(_, y)
				return y - 17
			end, 0xE9FBFF)
			local pieces = { make.Craft.piece(crown:Calm(0.8), "SmoothPlastic") }
			for i = 0, 8 do
				local a = (i + 0.5) / 9 * 2 * pi
				pieces[1].shape:Add(
					Shape.ball(4 + 2 * (i % 3), 1):Paint(if i % 2 == 0 then 0xE9FBFF else SHORE):Minor(),
					cos(a) * 46,
					32 + 7 * sin(i * 2.1),
					sin(a) * 46
				)
			end
			return pieces
		end,
		-- A koi as long as a boat, 30 from nose to tail, swimming to +z.
		["shrine/koi"] = {
			landmark = true,
			make = function(make)
				local Shape = make.Shape
				local fish = Shape.lathe({
					{ 0, 14 },
					{ 2.6, 13 },
					{ 4.3, 9 },
					{ 4.7, 4 },
					{ 3.7, -3 },
					{ 1.7, -9.5 },
					{ 0.9, -11.5 },
					{ 0, -12 },
				}, { sides = 10, colour = 0xFFFFFF, soft = 180 })
					:Turn(90, 0, 0)
					:Scale(0.86, 1, 1)
				fish:Split(function(x, y, z)
					return math.noise(x * 0.16 + 3, y * 0.13, z * 0.15 + 1.7)
						- 0.02
						+ (if z > 9 then 0.16 else 0)
				end, 0xFF5A36)
				for _, row in
					{
						{ 0, 4.2, 1, 90, 0, 1.2 },
						{ 0, -3.6, -2, -90, 0, 0.7 },
					}
				do
					fish:Add(
						Shape.slab(
							Shape.Outline.smooth(
								{ { 4.4, 0 }, { -5, 0 }, { -8.6, 3.6 }, { -3.4, 3 }, { 0.6, 4.2 } },
								1
							),
							0.4,
							{ colour = 0xFFB08A }
						)
							:Turn(0, -90, 0)
							:Scale(1, if row[4] > 0 then row[6] else -row[6], 1)
							:Outward(),
						row[1],
						row[2],
						row[3]
					)
				end
				for side = -1, 1, 2 do
					fish:Add(
						Shape.slab(
							Shape.Outline.smooth(
								{ { 0, 1.6 }, { 0, -1.4 }, { 4.6, -6 }, { 8.4, -5.6 }, { 6, -0.8 } },
								1
							),
							0.4,
							{ colour = 0xFFB08A }
						)
							:Turn(90, 0, 0)
							:Turn(0, if side > 0 then 0 else 180, -side * 24)
							:Outward(),
						side * 3.4,
						-1.6,
						5
					)
				end
				fish:Add(
					Shape.slab(
						Shape.Outline.smooth({
							{ 0, 1 },
							{ -4, 5.6 },
							{ -10, 8.6 },
							{ -6, 0 },
							{ -10, -7 },
							{ -4, -4.6 },
							{ 0, -1 },
						}, 1),
						0.5,
						{ colour = 0xFF7A4A }
					):Turn(0, -90, 0),
					0,
					0,
					-10.6
				)
				local plain = fish:Clone()
				local pieces = make.Craft.toon(fish, LOOK)
				for side = -1, 1, 2 do
					pieces[1].shape:Add(
						Feast.eye(Shape, 2.2, { 0, 0 }):Turn(0, side * 64, 0),
						side * 3.05,
						0.9,
						10.6
					)
					Fox.on(
						plain,
						Feast.disc(Shape, 1.5, 0.9, 0xFF9DB4, 8):Minor(),
						side * 1.6,
						-1.6,
						pieces[1].shape,
						0.1
					)
				end
				return pieces
			end,
		},
		-- Petals as large as a sail: a blossom of the storm. 8 across, to be seen from both sides.
		["shrine/petals"] = function(make)
			local Shape = make.Shape
			local out = Shape.new()
			for side = 0, 1 do
				out:Add(
					Feast.flower(Shape, 9, Feast.INK, Feast.INK):Turn(0, side * 180, 0),
					0,
					0,
					if side == 0 then -0.1 else 0.1
				)
				out:Add(
					Feast.flower(Shape, 8, Feast.BLOSSOM):Turn(0, side * 180, 0),
					0,
					0,
					if side == 0 then 0.12 else -0.12
				)
			end
			local pieces = { make.Craft.piece(out:Calm(0.9), "SmoothPlastic") }
			pieces[1].shape:Plain("ball")
			return pieces
		end,
		-- And what it turns into: the paw of a kitten that wants to catch somebody. Its sole to +z, 8 across.
		["shrine/paw"] = function(make)
			local Shape = make.Shape
			local field = Skin.field({
				{ 0, -1.1, 0, 3 },
				{ -2.75, 1.2, 0.3, 1.5 },
				{ -1, 2.4, 0.4, 1.62 },
				{ 1, 2.4, 0.4, 1.62 },
				{ 2.75, 1.2, 0.3, 1.5 },
				{ 0, -2, -0.6, 2.5, 0, -5.4, -2.2, 1.9 },
			}, 0.16)
			local paw = Skin.make(
				Shape,
				field,
				{ detail = 6, centre = { 0, -0.6, 0 }, reach = 14, near = 0.12, colour = Feast.SNOW }
			):Scale(1, 1, 0.76)
			-- Its palm lies in the shade of the evening: snow turns to dust there, a breath of pink stays clean.
			paw:Paint(function(px, py, pz)
				local rim = math.clamp((math.sqrt(px * px + py * py) - 1.6) / 3.4, 0, 1)
				return Shape.Colour.mix(0xFFF6FA, 0xFFC4DE, math.clamp(rim * 0.75 + (0.4 - pz) * 0.2, 0, 1))
			end)
			local plain = paw:Clone()
			local pieces = make.Craft.toon(
				paw,
				{ unit = 6, line = 0.18, strokes = 0, shine = false, shade = 0.16, ink = Feast.INK }
			)
			local face = pieces[1].shape
			local function cushion(w: number, h: number, bump: number, x: number, y: number)
				local points = {}
				for k = 0, 13 do
					local a = k / 14 * 2 * pi
					-- The large one is a heart upside down, as paws have it.
					local dip = if w > 2 then 1 - 0.2 * math.max(0, -sin(a)) ^ 6 else 1
					points[k + 1] =
						{ cos(a) * w / 2 * (1 + (if w > 2 then -0.1 * sin(a) else 0)), sin(a) * h / 2 * dip }
				end
				local pad = Feast.leaf(Shape, points, Feast.DEEP, bump)
				pad:Paint(function(px, py, pz)
					return Shape.Colour.mix(
						0xDB3279,
						0xFF7DB4,
						math.clamp(0.42 + (py - px * 0.5) / h * 0.7 + pz * 0.3, 0, 1)
					)
				end)
				Fox.on(plain, pad, x, y, face, 0.1)
			end
			cushion(3, 2.4, 0.5, 0, -1.1)
			for _, at in { { -2.8, 1.4 }, { -1.02, 2.75 }, { 1.02, 2.75 }, { 2.8, 1.4 } } do
				cushion(1.24, 1.5, 0.32, at[1], at[2])
			end
			-- It grows out of the blossom it was.
			face:Add(Feast.blossom(Shape, 10, { puff = 0.06 }):Turn(-78, 0, 0), 0, -4.6, -2)
			return pieces
		end,
		-- The great drum once somebody has gone through it: the shell, torn skin at its rim. Radius 3 like drum_small.
		["shrine/drum_torn"] = function(make)
			local Shape = make.Shape
			-- Only its front half: the lens is through before it is a red wall. Inside ribs of gold on dark wood.
			local drum = Shape.lathe({
				{ 2.62, 0.2 },
				{ 2.45, 0.2 },
				{ 2.45, 0.55 },
				{ 2.35, 1.1 },
				{ 2.25, 1.4 },
				{ 2.45, 1.5 },
				{ 2.7, 1.2 },
				{ 2.92, 0.5 },
				{ 2.62, 0.2 },
			}, { sides = 30, open = true, colour = Feast.LACQUER })
			drum:Paint(function(x, y, z, nx, _, nz, colour)
				if x * nx + z * nz > 0 then
					return colour
				end
				if y < 0.6 or y > 1.38 then
					return Shape.Colour.of(Feast.GOLD)
				end
				local side = math.floor((math.atan2(z, x) / (2 * pi) + 1) * 30) % 2
				return Shape.Colour.of(if side == 0 then Feast.WINE else 0x9C2338)
			end)
			drum:Turn(90, 0, 0)
			local pieces = make.Craft.toon(
				drum,
				{ unit = 5, line = 0.15, strokes = 0, shine = false, shade = 0.26, ink = Feast.INK }
			)
			-- What is left of the skin: rags of every length, some thrown far open.
			for i = 0, 12 do
				local a = (i + 0.3 * sin(i * 5)) / 13 * 2 * pi
				local long, wide =
					0.95 + 0.6 * math.abs(sin(i * 2.1)), 0.42 + 0.22 * math.abs(sin(i * 1.3 + 1))
				local open = 40 + 34 * math.abs(sin(i * 1.7)) -- the longer, the wider: the way stays free
				local rag = Shape.slab({
					{ -wide, 0 },
					{ wide, 0 },
					{ wide * 0.7, -long * 0.45 },
					{ wide * 0.95 * sin(i * 3.1), -long },
					{ -wide * 0.35, -long * 0.6 },
					{ -wide * 0.8, -long * 0.72 },
				}, 0.05, { colour = if i % 3 == 0 then 0xE8402F else 0xFFA84E }) -- skin and paint of the drum it was
				pieces[1].shape:Add(
					rag:Turn(open + 14 * long, 0, 0)
						:Move(0, 2.42, 0)
						:Turn(0, 0, math.deg(a))
						:Minor()
						:Calm(0.8),
					0,
					0,
					1.42
				)
			end
			return pieces
		end,
	}, {
		["shrine/pond_bag"] = true,
		["shrine/pond_nap"] = true,
		["shrine/pond_wide"] = true,
		["shrine/koi"] = true,
		["shrine/splash"] = true,
	}),
	{ { "shrine/isle", 0.03 }, { "shrine/isle_fall", 0.03 }, "shrine/garland", { "shrine/pond", 0.03 } },
	{ ["shrine/isle"] = 0.006, ["shrine/isle_fall"] = 0.006, ["shrine/pond"] = 0.006, ["shrine/paw"] = 0.004 },
	{ ["shrine/isle"] = 0.03 }
)
