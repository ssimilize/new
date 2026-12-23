-- The ground of Toon Meadows, its hills and islands and what grows on them, its clouds and its ceiling.
local Ink = require(script.Parent.Parent.Ink)

local GRASS, FRESH, EARTH, CLAY = 0x86EC58, 0xC4F76A, 0xE6A468, 0xBE7A4A
local SKYBLUE, PINK, TEAL = 0x5CC6FF, 0xFF7FC0, 0x25E0D0

local function flower(Shape, size: number, colour, petals: number): any
	local out = Shape.slab(Shape.Outline.star(petals, size, size * 0.62), size * 0.22, { colour = colour })
	out:Add(Ink.disc(Shape, size * 0.8, size * 0.8, Ink.GOLD, 8), 0, 0, size * 0.13)
	return out:Minor()
end

-- Ground with a hanging foot of earth: the underside is what a climber sees.
local function isle(Shape, radius: number, depth: number, seed: number): any
	local out = Shape.isle(radius, depth, {
		top = GRASS,
		side = EARTH,
		seed = seed,
		dome = radius * 0.1,
		lip = radius * 0.24,
		teeth = 2,
		sides = if radius > 20 then 13 else 11,
	})
	out:Split(function(_, y)
		return -depth * 0.62 - y
	end, CLAY)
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
	}, { detail = 3, colour = 0xFFF6FC })
	return cloud:Scale(1, 0.52, 1)
end

local function land(distance: (number, number) -> number): any
	return function(make)
		local Shape = make.Shape
		local flat = Shape.sheet(2048, 2048, { cells = { 4, 4 }, thick = 1, colour = 0x7ADE52 })
		flat:Paint(function(x, _, z)
			local share = math.clamp(distance(x, z) / 1500, 0, 1) ^ 0.7
			return Shape.Colour.mix(0x7ADE52, 0xE4F9FF, share)
		end)
		return { make.Craft.piece(flat, "SmoothPlastic") }
	end
end

return {
	-- Rolling hills for the horizon, 300 wide, front +z.
	["toon/downs"] = function(make)
		local Shape = make.Shape
		local downs = Shape.new()
		for _, hill in
			{
				{ 0, -18, 0, 150, 116, GRASS },
				{ -96, -14, 26, 112, 76, 0x66D857 },
				{ 92, -10, 34, 100, 58, FRESH },
			}
		do
			local one = Shape.ball(Vector3.new(hill[4], hill[5] * 1.6, hill[4] * 0.8), 3):Paint(hill[6])
			downs:Add(one, hill[1], hill[2], hill[3])
		end
		return make.Craft.toon(downs, { unit = 90, line = 1.4, strokes = 0, shine = false, shade = 0.28 })
	end,

	-- A giant asleep under the meadow as under a blanket. 170 long, front +z.
	["toon/sleeper"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local body = Shape.puff(
				{ { 58, 6, 0, 46 }, { 14, 4, 0, 44 }, { -28, 2, 0, 36 }, { -62, 0, 0, 28 } },
				{
					detail = 4,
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
		local Shape = make.Shape
		local patch = Shape.slab(Shape.Outline.cloud(100, 66, 7, 4), 0.3, { colour = 0x8FE65A })
			:Turn(-90, 0, 0)
		return { make.Craft.piece(patch, "SmoothPlastic") }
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

	-- Flowers and grass, 16 across: one drawing for a whole bed.
	["toon/flowers"] = function(make)
		local Shape = make.Shape
		local bed = Shape.new()
		for i, at in { { -5, 0, 3.4 }, { 1, 3.6, 4.6 }, { 5.4, -1, 3 } } do
			local x, z, tall = at[1], at[2], at[3]
			bed:Add(
				Shape.tube(
					{ { x, 0, z }, { x + 0.3, tall * 0.5, z }, { x, tall, z } },
					0.26,
					{ sides = 4, colour = 0x2F9E4F }
				):Minor()
			)
			bed:Add(
				flower(Shape, 1.9, ({ 0xFF5A5F, 0xFFFDF5, PINK, 0xB78BFF })[i], 5 + i % 2):Turn(
					-48,
					i * 70,
					0
				),
				x,
				tall,
				z
			)
		end
		for i = 0, 4 do
			local a = i * 2.4
			local blade = Shape.slab(
				Shape.Outline.leaf(3.6, 1.1, 3),
				0.18,
				{ colour = if i % 2 == 0 then 0x4DBD3E else FRESH }
			)
			bed:Add(
				blade:Move(0, 1.7, 0):Turn(-14, i * 77, 12),
				math.cos(a) * (2 + i * 0.8),
				0,
				math.sin(a) * (2 + i * 0.8)
			)
		end
		return make.Craft.toon(bed, { unit = 7, line = 0.14, strokes = 0, shine = false, shade = 0.28 })
	end,

	-- Stepping stones along z, 100 long and 14 wide: from the plaza to a ranch.
	["toon/steps"] = function(make)
		local Shape = make.Shape
		local steps = Shape.new()
		for i = 0, 8 do
			local size = 12 - 3 * (i % 2)
			local stone = Shape.lathe(
				{ { 0, 0.9 }, { size * 0.42, 0.8 }, { size * 0.5, 0.2 }, { size * 0.5, -0.4 } },
				{
					sides = 8,
					colour = if i % 3 == 0 then 0xFFE3A8 elseif i % 3 == 1 then 0xFFF3DC else 0xFFCF8F,
					wave = function(a)
						return 1 + 0.1 * math.sin(a * 2 + i) + 0.06 * math.sin(a * 5 + i)
					end,
				}
			)
			steps:Add(stone, (i % 2 - 0.5) * 5, 0, -45 + i * 11.2)
		end
		return make.Craft.toon(steps, { unit = 9, line = 0.25, strokes = 0, shine = false, shade = 0.28 })
	end,

	-- A quarter of the plaza around the stalk: from 58 to 82 studs, big round slabs in three rows.
	["toon/plaza"] = function(make)
		local Shape = make.Shape
		local plaza = Shape.new()
		for row = 0, 1 do
			local count = 6 + row
			for i = 0, count - 1 do
				local a = (i + 0.5 + row * 0.2) / (count + row * 0.2) * math.pi / 2
				local r = 63 + row * 14
				local tone = (i + row * 2) % 3
				plaza:Add(
					Shape.lathe({ { 0, 0.8 }, { 5.6, 0.7 }, { 6.5, 0.1 }, { 6.5, -0.4 } }, {
						sides = 8,
						colour = if tone == 0 then 0xFFE3A8 elseif tone == 1 then 0xFFF3DC else 0xFFB9A0,
						wave = function(b)
							return 1 + 0.08 * math.sin(b * 3 + i * 2)
						end,
					}),
					math.cos(a) * r,
					0,
					math.sin(a) * r
				)
			end
		end
		return make.Craft.toon(plaza, { unit = 10, line = 0.25, strokes = 0, shine = false, shade = 0.28 })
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
				detail = 3,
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

	-- An island of 34 with roots that look for something to drink.
	["toon/isle_root"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local land = isle(Shape, 17, 17, 3)
			for i = 0, 3 do
				local a = i / 4 * 2 * math.pi + 0.4
				local c, s = math.cos(a), math.sin(a)
				land:Add(Shape.tube({
					{ c * 9, -5, s * 9 },
					{ c * 12, -12, s * 12 },
					{ c * 8, -19 - i, s * 8 },
					{ c * 11, -25 - i * 2, s * 11 },
				}, function(t)
					return 1.5 - 1.1 * t
				end, { sides = 4, smooth = 1, colour = Ink.BARK }))
			end
			land:Add(flower(Shape, 3, 0xFF5A5F, 6):Turn(-60, 30, 0), 9, 3.2, 8)

			return make.Craft.toon(land, { unit = 22, line = 0.4, strokes = 0, shine = false, shade = 0.28 })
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
				{ sides = 7, colour = 0x2F9E4F }
			)
			land:Add(tree, -14, 0, -6)
			land:Add(tree:Clone():Scale(0.72), -3, 1, -15)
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
		}, { detail = 3, colour = 0xFFFFFF })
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
						sides = 8,
						smooth = 2,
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
			for i = 0, 7 do
				local a = i / 8 * 2 * math.pi
				plate:Add(
					Shape.ball(Vector3.new(38, 28 + 5 * (i % 2), 38), 2):Paint(0xFFFFFF),
					math.cos(a) * 52,
					0,
					math.sin(a) * 52
				)
			end
			return make.Craft.toon(plate, { unit = 60, line = 1, strokes = 0, shine = false, shade = 0.2 })
		end,
	},
}
