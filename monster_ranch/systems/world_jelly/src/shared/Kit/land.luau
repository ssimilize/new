-- Islands, trees, syrup, bubbles and the rooms in them, and the ceiling of goo.
local Goo = require(script.Parent.Parent.Goo)

-- Goo that lies like a blob and drips at its edge. Its top is about flat at 0.
local function blob(
	Shape,
	r: number,
	thick: number,
	colour: any,
	drips: any,
	dripped: any?,
	sides: number?
): any
	local out = Shape.lathe({
		{ 0, r * 0.05 },
		{ r * 0.74, r * 0.03 },
		{ r * 0.96, -thick * 0.22 },
		{ r, -thick * 0.52 },
		{ r * 0.82, -thick * 0.86 },
		{ r * 0.4, -thick },
		{ 0, -thick * 1.06 },
	}, {
		sides = sides or 18,
		colour = colour,
		soft = 180,
		wave = function(a)
			return 1 + 0.06 * math.sin(a * 3 + 1) + 0.05 * math.sin(a * 5)
		end,
	})
	for _, at in drips do
		out:Add(Goo.drip(Shape, at[3], at[4], dripped or colour, 7), at[1] * r, -thick * 0.74, at[2] * r)
	end
	return out
end

local function gumdrop(Shape, r: number, h: number, colour: any, sides: number?): any
	return Shape.lathe({
		{ 0, 0 },
		{ r * 0.86, 0 },
		{ r, h * 0.2 },
		{ r * 0.84, h * 0.58 },
		{ r * 0.46, h * 0.92 },
		{ 0, h },
	}, { sides = sides or 10, colour = colour, soft = 180 })
end

local function cherry(Shape, size: number): any
	local out = Shape.ball(size, 2):Paint(Goo.RED)
	out:Add(
		Shape.tube(
			{ { 0, size * 0.42, 0 }, { size * 0.12, size * 0.9, 0 }, { size * 0.5, size * 1.3, 0 } },
			size * 0.07,
			{ sides = 4, colour = 0x3FBF62 }
		):Minor()
	)
	return out
end

-- The floor of a little room, radius 15: a round carpet on a plate. Everything on it stands on y = 0.
local function room(Shape, carpet: any, ring: any): any
	local out = Shape.lathe(
		{ { 0, 0 }, { 9, 0 }, { 13.6, 0 }, { 14.4, -0.8 }, { 10, -5 }, { 0, -7.4 } },
		{ sides = 16, colour = Goo.CREAM, soft = 60 }
	)
	out:Paint(carpet, function(x, y, z)
		return y > -0.1 and x * x + z * z < 84
	end)
	out:Add(Shape.tube(
		Goo.arc(16, function()
			return 9.4
		end),
		0.5,
		{ closed = true, sides = 4, colour = ring }
	):Turn(90, 0, 0))
	return out
end

local function solid(make, shape: any): any
	return { make.Craft.piece(shape:Shade(), "SmoothPlastic", { reflectance = 0.03 }) }
end

-- Light that comes in where it tears: jagged lines from the roof down the walls of a bag.
local function cracks(Shape, r: number, colour): any
	local out = Shape.new()
	for i = 1, 9 do
		local points = {}
		for k = 0, 4 do
			local a = (i / 9 + (if k % 2 == 0 then 0.012 else -0.014) * (1 + i % 3)) * 2 * math.pi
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

local function dough(mood: string?): any
	return function(make)
		local Shape = make.Shape
		local bag = Shape.lathe({
			{ 61, 1 },
			{ 63, -4 },
			{ 57, -8 },
			{ 50, -2 },
			{ 47, 14 },
			{ 46, 40 },
			{ 44, 64 },
			{ 38, 84 },
			{ 26, 96 },
			{ 0, 100 },
		}, {
			sides = 48,
			open = true,
			soft = 180,
			colour = Goo.PINK,
			wave = function(a)
				return 1 + 0.035 * math.sin(a * 5 + 1) + 0.03 * math.sin(a * 9)
			end,
		})
		bag:Paint(function(x, y, z)
			local thin = math.clamp(y / 100, 0, 1)
			local fold = 0.5 + 0.5 * math.sin(math.atan2(z, x) * 10)
			local deep = Shape.Colour.mix(0xA82A92, 0xFF62B0, thin * 0.7 + 0.45 * fold)
			return Shape.Colour.mix(deep, 0xFFE3BE, math.clamp((thin - 0.7) * 3.2, 0, 0.9))
		end)
		bag:Calm(0.9)
		bag:Turn(-90, 0, 0) -- its roof is the front now
		if not mood then
			return { make.Craft.piece(lean(bag:Turn(90, 0, 0)), "SmoothPlastic") }
		end
		local sleeps = mood == "sleep"
		local face = Goo.look(bag, Shape.new(), Shape, {
			round = 36,
			-- Awake it is smaller: the roof is nearer to the lens by then.
			y = if sleeps then 4 else 21,
			apart = if sleeps then 17 else 10,
			size = if sleeps then 15 else 8,
			mood = mood,
			white = true,
			wide = if sleeps then 13 else 10,
			low = if sleeps then 1.15 else 0.75,
			lift = 2,
			cheek = Goo.CHEEK,
		})
		face:Turn(90, 0, 0)
		local pieces = { make.Craft.piece(lean(face), "SmoothPlastic") }
		if mood ~= "sleep" then
			pieces[2] = make.Craft.piece(lean(cracks(Shape, 45, 0xFFF0B0)), "Neon", { light = true })
		end
		return pieces
	end
end

return {
	-- An island of 34: teal goo with pink running down on all sides.
	["jelly/isle_drip"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local isle = blob(Shape, 17, 10, Goo.TEAL, {
				{ 0, 0.05, 3, 19 },
				{ 0.55, 0.3, 2, 12 },
				{ -0.5, 0.35, 2.3, 9 },
				{ 0.3, -0.55, 1.8, 14 },
				{ -0.45, -0.45, 2, 17 },
			})
			isle:Add(blob(Shape, 14.6, 3.4, Goo.PINK, {}, nil, 16), 0, 0.9, 0)
			Goo.around(6, function(a, i)
				isle:Add(
					Goo.drip(Shape, 1.5, 6 + 3 * (i % 3), Goo.PINK, 6),
					math.cos(a) * 15.6,
					0,
					math.sin(a) * 15.6
				)
			end)
			return Goo.glaze(make, isle, nil, { unit = 24, glow = 0x7CF5FF, gloss = 4 })
		end,
	},
	-- An island of 34: a cake somebody has begun, cherries hang under it.
	["jelly/isle_cake"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local layers = {
				{ 16.6, 3, Goo.CREAM },
				{ 15.6, -0.6, 0xF2B36B },
				{ 16.4, -4.6, Goo.RED },
				{ 15.4, -6.4, 0xF2B36B },
				{ 16.2, -10.4, Goo.CREAM },
			}
			local isle = Shape.new()
			for i, layer in layers do
				local below = if layers[i + 1] then layers[i + 1][2] else -12.6
				isle:Add(Shape.lathe({
					{ 0, layer[2] },
					{ layer[1] - 0.8, layer[2] },
					{ layer[1], layer[2] - 0.9 },
					{ layer[1] - 0.3, below },
					{ 0, below },
				}, {
					sides = 16,
					colour = layer[3],
				}))
			end
			for i, at in { { 6, 7, 11 }, { -8, 4, 17 }, { 2, -8, 8 }, { -3, 10, 23 } } do
				isle:Add(
					Shape.tube(
						{ { at[1], -12, at[2] }, { at[1], -12 - at[3], at[2] } },
						0.35,
						{ sides = 4, colour = 0x3FBF62 }
					)
				)
				isle:Add(Shape.ball(5 + i % 2, 2):Paint(Goo.RED), at[1], -14 - at[3], at[2])
			end
			Goo.around(8, function(a)
				isle:Add(
					Shape.ball(Vector3.new(5, 3.4, 5), 2):Paint(0xFFC4DE),
					math.cos(a) * 12.6,
					3.4,
					math.sin(a) * 12.6
				)
			end)
			return Goo.glaze(make, isle, nil, { unit = 24, gloss = 2, wobble = 0.004 })
		end,
	},
	-- A big far island: a jug that has fallen over long ago; its syrup is still falling, 90 long.
	["jelly/isle_syrup"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local isle = blob(Shape, 30, 15, 0xFFC4DE, {
				{ -0.5, -0.2, 4, 24 },
				{ 0.35, -0.5, 3.4, 16 },
				{ -0.1, 0.4, 4.6, 34 },
			}, Goo.PINK)
			local jug = Shape.lathe({
				{ 0, -17 },
				{ 11, -17 },
				{ 14, -10 },
				{ 13, 4 },
				{ 8, 12 },
				{ 9.4, 17 },
				{ 7.4, 17 },
				{ 6, 11 },
				{ 0, 10 },
			}, { sides = 14, colour = Goo.CREAM, soft = 70 })
			jug:Split(function(_, y)
				return 3.4 - math.abs(y + 6)
			end, Goo.TEAL)
			jug:Add(
				Shape.tube(
					{ { 0, 4, -12 }, { 0, 6, -21 }, { 0, -8, -21 }, { 0, -11, -13 } },
					1.8,
					{ sides = 6, smooth = 1, colour = Goo.CREAM }
				)
			)
			isle:Add(jug:Turn(84, 0, 0), 0, 13.4, 6)
			isle:Add(Shape.tube({
				{ 0, 11, 14 },
				{ 0, 9.6, 24 },
				{ 0, 3, 33 },
				{ 0.6, -24, 35.6 },
				{ -0.4, -58, 35.6 },
				{ 0, -88, 35.6 },
			}, function(t)
				return 5.4 - 1.8 * t + 0.5 * math.sin(t * 26)
			end, { sides = 8, smooth = 2, cap = "round", colour = Goo.GOLD }))
			isle:Add(Shape.ball(Vector3.new(11, 12, 11), 2):Paint(Goo.GOLD), 0, -89, 35.6)
			return Goo.glaze(make, isle, nil, { unit = 40, glow = 0xFFE27A, gloss = 5 })
		end,
	},

	-- Three gumdrops on a stick, 17 tall.
	["jelly/tree"] = function(make)
		local Shape = make.Shape
		local tree = Shape.tube(
			{ { 0, -1, 0 }, { 0.5, 4, 0 }, { 0, 8, 0 } },
			1,
			{ sides = 6, smooth = 1, colour = Goo.CREAM }
		)
		for i, drop in { { 5, 5.6, 3.4, Goo.LIME }, { 4.1, 5, 7.6, Goo.TEAL }, { 3, 5.2, 11.4, Goo.PINK } } do
			tree:Add(
				gumdrop(Shape, drop[1], drop[2], drop[4]),
				0.5 * math.sin(i * 2.2),
				drop[3],
				0.4 * math.cos(i * 1.7)
			)
		end
		return Goo.glaze(make, tree, nil, { unit = 9, gloss = 3 })
	end,
	-- A lollipop, 22 tall, licked on one side.
	["jelly/lolly"] = function(make)
		local Shape = make.Shape
		local sweet =
			Shape.slab(Shape.Outline.circle(6.4, 18), 2.2, { puff = 0.5, rings = 3, colour = Goo.PINK })
		sweet:Split(function(x, y)
			return math.sin(math.sqrt(x * x + y * y) * 1.55 - math.atan2(y, x) * 2)
		end, Goo.CREAM)
		sweet:Move(0, 15.6, 0)
		sweet:Add(Shape.tube({ { 0, -1, 0 }, { 0, 10, 0 } }, 0.7, { sides = 6, colour = 0xFFFFFF }))
		return Goo.glaze(make, sweet, nil, { unit = 9, gloss = 1 })
	end,
	-- A candy cane with a bubble for a lamp, 20 tall.
	["jelly/cane"] = function(make)
		local Shape = make.Shape
		local cane = Shape.tube(
			{ { 0, -1, 0 }, { 0, 9, 0 }, { 0, 16, 0 }, { 2.6, 19.6, 0 }, { 6, 18.6, 0 }, { 7, 15.4, 0 } },
			1,
			{ sides = 6, smooth = 2, cap = "round", colour = 0xFFFFFF }
		)
		cane:Split(function(x, y, z)
			return math.sin((y - x * 0.6) * 1.5 + math.atan2(z, x) * 0.6)
		end, Goo.RED)
		local light = Shape.ball(4.4, 2):Paint(0xFFE27A):Move(7, 11.6, 0)
		return make.Craft.pieces(
			Goo.glaze(make, cane, nil, { unit = 8, gloss = 0 }),
			{ make.Craft.piece(light, "Neon", { light = true }) }
		)
	end,
	["jelly/cherry"] = function(make)
		return Goo.glaze(make, cherry(make.Shape, 8), nil, { unit = 6, gloss = 2 })
	end,

	-- A bubble, 40 across, nothing in it: the rooms stand in it as things of their own.
	["jelly/bubble"] = function(make)
		local ball = make.Shape.ball(40, 4):Paint(0xD9F6FF)
		return Goo.clear(make, ball, nil, { unit = 40, clear = 0.74, glow = Goo.PINK, gloss = 4, wobble = 0 })
	end,
	-- A bedroom: somebody small sleeps in a slipper.
	["jelly/room_bed"] = function(make)
		local Shape = make.Shape
		local all = room(Shape, 0x9A6BFF, Goo.GOLD)
		local slipper = Shape.ball(Vector3.new(9, 5, 15), 3, 2.6):Paint(Goo.PINK):Move(0, 2.4, 0)
		slipper:Add(Shape.ball(Vector3.new(7.4, 3, 7), 2, 2.6):Paint(Goo.CREAM), 0, 4, -3)
		all:Add(slipper)
		local head = Shape.ball(5, 3):Paint(0xBDF7F0)
		local face = Goo.look(head, Shape.new(), Shape, { y = 0.3, apart = 0.95, size = 0.9, mood = "sleep" })
		head:Add(
			Shape.tube({ { 0, 1.4, -0.4 }, { 0, 4, -1 }, { 2.4, 5, -1 }, { 3.6, 3.6, -0.8 } }, function(t)
				return 2.2 * (1 - t) + 0.3
			end, { sides = 7, smooth = 1, colour = Goo.GOLD })
		)
		head:Add(face):Turn(-24, 0, 0)
		all:Add(head, 0, 6, -2)
		all:Add(
			Shape.lathe(
				{ { 0, 0 }, { 1.4, 0 }, { 0.4, 0.6 }, { 0.4, 6 }, { 0, 6 } },
				{ sides = 6, colour = Goo.CREAM }
			),
			8,
			0,
			-4
		)
		all:Add(
			Shape.lathe({ { 0, 9 }, { 1.4, 8.6 }, { 3, 5.6 }, { 0, 5.6 } }, { sides = 8, colour = Goo.GOLD }),
			8,
			0,
			-4
		)
		return solid(make, all)
	end,
	-- A bathroom: the bather sings.
	["jelly/room_bath"] = function(make)
		local Shape = make.Shape
		local all = room(Shape, 0x7CF5FF, Goo.PINK)
		local tub = Shape.lathe(
			{ { 0, 0.6 }, { 4, 0.6 }, { 6, 3 }, { 6.6, 6 }, { 7.2, 6.2 }, { 6, 6.6 }, { 0, 5.6 } },
			{ sides = 14, colour = 0xFFFFFF, soft = 70 }
		):Scale(1.3, 1, 0.9)
		all:Add(tub)
		for i = 0, 6 do
			all:Add(
				Shape.ball(2.2 + 0.8 * (i % 3), 2):Paint(0xE8FBFF),
				-5.4 + i * 1.8,
				6.7,
				1.6 * math.sin(i * 2)
			)
		end
		local head = Shape.ball(Vector3.new(5.6, 5.6, 5.2), 3):Paint(Goo.LIME)
		local face = Goo.look(
			head,
			Shape.new(),
			Shape,
			{ y = 0.7, apart = 1.1, size = 0.9, mood = "laugh", wide = 1.3 }
		)
		head:Add(face)
		head:Add(Shape.ball(Vector3.new(6, 3.4, 5.6), 2):Paint(Goo.PINK), 0, 2.3, -0.4)
		all:Add(head, 0, 9.2, -0.4)
		all:Add(
			Shape.tube(
				{ { 8.4, 4, 0 }, { 8.6, 15, 0 }, { 5.6, 17, 0 }, { 4.6, 15, 0 } },
				0.5,
				{ sides = 5, smooth = 1, colour = Goo.GOLD }
			)
		)
		return solid(make, all)
	end,
	-- A living room: two old sweets drink tea and have seen everything.
	["jelly/room_tea"] = function(make)
		local Shape = make.Shape
		local all = room(Shape, 0xFFC4DE, Goo.TEAL)
		all:Add(
			Shape.lathe(
				{ { 0, 4.6 }, { 4, 4.6 }, { 4, 4 }, { 0.7, 3.6 }, { 0.7, 0.6 }, { 2, 0 }, { 0, 0 } },
				{ sides = 12, colour = 0xF2B36B }
			)
		)
		for _, side in { -1, 1 } do
			local guest = gumdrop(Shape, 3.6, 8.4, if side < 0 then Goo.GRAPE else Goo.GOLD, 12)
			local face = Goo.look(
				guest,
				Shape.new(),
				Shape,
				{ y = 5.4, apart = 0.9, size = 0.8, mood = if side < 0 then "smile" else "laugh", wide = 1 }
			)
			guest:Add(face)
			guest:Add(
				Shape.lathe(
					{ { 0, 1 }, { 1.6, 0.9 }, { 1.8, 0 }, { 0, 0 } },
					{ sides = 8, colour = Goo.PINK }
				),
				0,
				7.7,
				0
			)
			all:Add(guest:Turn(0, side * -42, 0), side * 7.2, 0, -1)
			all:Add(
				Shape.lathe(
					{ { 0, 0 }, { 0.6, 0 }, { 1, 1.3 }, { 0, 1.1 } },
					{ sides = 8, colour = 0xFFFFFF }
				),
				side * 1.9,
				4.6,
				0.6
			)
		end
		all:Add(Shape.ball(Vector3.new(2.6, 2.2, 2.6), 2):Paint(Goo.TEAL), 0, 5.7, -1.4)
		return solid(make, all)
	end,

	-- The ceiling (white: gets its colour as a tint): a pool of goo 124 across that hangs through. Seen from below.
	["jelly/ceil"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local pool = blob(Shape, 62, 24, 0xFFFFFF, {
				{ 0.12, 0.6, 9, 46 },
				{ 0.68, 0.1, 6, 24 },
				{ -0.52, 0.36, 7, 32 },
				{ -0.36, -0.56, 6, 20 },
				{ 0.42, -0.5, 7.4, 36 },
			}, nil, 32)
			return Goo.glaze(make, pool, nil, { unit = 90, glow = Goo.GOLD, gloss = 6 })
		end,
	},
	-- The one in the way, pushed up by a head: a bag open below, 100 up, seen from inside. Thin goo is lighter: it glows at the top.
	["jelly/dough"] = { landmark = true, make = dough() },
	["jelly/dough_nap"] = { landmark = true, make = dough("sleep") },
	["jelly/dough_wide"] = { landmark = true, make = dough("oh") },
	-- One of them has a face and sleeps, nose down; what hangs from its mouth is not goo.
	["jelly/ceil_nap"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local pool = Shape.ball(Vector3.new(122, 34, 116), 4, 2.6):Paint(Goo.GRAPE):Move(0, -9, 0)
			pool:Turn(-90, 0, 0) -- its belly is the front now
			local face = Goo.look(pool, Shape.new(), Shape, {
				y = 8,
				apart = 20,
				size = 13,
				mood = "sleep",
				wide = 17,
				cheek = Goo.PINK,
			})
			pool:Turn(90, 0, 0)
			face:Turn(90, 0, 0)
			face:Add(Goo.drip(Shape, 3, 34, 0xD9F6FF, 7), 8, -24, 9)
			return Goo.glaze(make, pool, face, { unit = 90, glow = Goo.PINK, gloss = 6 })
		end,
	},
	-- Where somebody flew through: a hole in the shape of a flyer, its edge still running. Its head points to -z.
	["jelly/ceil_hole"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local half = {
				{ 0, -21 },
				{ 6, -18 },
				{ 6, -12 },
				{ 9, -9 },
				{ 19, -13 },
				{ 25, -9 },
				{ 20, -3 },
				{ 9, 1 },
				{ 8, 9 },
				{ 14, 20 },
				{ 8, 24 },
				{ 0, 12 },
			}
			local hole = {}
			for i = 1, #half do
				hole[i] = { half[i][1] * 1.4, half[i][2] * 1.4 }
			end
			for i = #half - 1, 2, -1 do
				table.insert(hole, { -half[i][1] * 1.4, half[i][2] * 1.4 })
			end
			hole = Shape.Outline.smooth(hole, 2)
			local pool = Shape.new()
			local rows = {}
			for row, way in { { 0.62, 1, -13 }, { 0, 1.1, -8 }, { 0, 1.02, 3 }, { 0.9, 1, 3 }, { 1, 1, -6 } } do
				rows[row] = {}
				for i, p in hole do
					local far = math.sqrt(p[1] * p[1] + p[2] * p[2])
					local out = way[2] + (61 / far - way[2]) * way[1]
					rows[row][i] = pool:Vertex(p[1] * out, way[3], p[2] * out)
				end
			end
			local owner, count = pool:Part("rod"), #hole
			for row = 1, 5 do
				for i = 1, count do
					local n, m = i % count + 1, row % 5 + 1
					pool:Quad(
						rows[row][i],
						rows[row][n],
						rows[m][n],
						rows[m][i],
						if row == 2 then 0xFFFFFF else 0xFFFFFF,
						-1,
						owner
					)
				end
			end
			pool:Outward()
			for i = 1, count, 4 do
				local p = hole[i]
				pool:Add(Goo.drip(Shape, 2.6, 9 + 7 * (i % 3), 0xFFFFFF, 6), p[1] * 1.14, -8, p[2] * 1.14)
			end
			return Goo.glaze(make, pool, nil, { unit = 90, glow = 0xFFFFFF, gloss = 4, wobble = 0 })
		end,
	},
}
