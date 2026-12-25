--[[
	Kites, recipes of what flies past and hangs on. Each hangs from the origin by a little knot, about 3 tall, front +z; also what the washing line
	shows until sunrise. kites/letter letter_pink, hat_paper hat_party hat_top hat_straw hat_bobble, sock_red sock_blue, shirt pants towel, sheep.
]]
local INK, CREAM, WHITE, GOLD, RED, BLUE, PINK, VIOLET, GREEN, WOOD =
	0x4A2B3C, 0xFFF4DC, 0xFFFFFF, 0xFFC93C, 0xFF5A5F, 0x4AA8FF, 0xFF9AC4, 0x9B7BFF, 0x5FD08A, 0xC98A52

local function toon(name: string, unit: number, build: (any, any) -> any, strokes: number?)
	return function(make)
		return make.Craft.toon(
			build(make.Shape, make.Craft),
			{ unit = unit, seed = #name, strokes = strokes or 0, line = 0.09 }
		)
	end
end

local function line(Shape: any, points: { any }, wide: number, colour: number): any
	return Shape.tube(points, wide, { sides = 5, smooth = 2, cap = "round", colour = colour })
end

-- Two arches and a mouth: it likes to fly.
local function glad(Shape: any, body: any, x: number, y: number, z: number, k: number)
	for _, side in { -1, 1 } do
		body:Add(line(Shape, {
			{ x + side * 0.5 * k - 0.2 * k, y - 0.08 * k, z },
			{ x + side * 0.5 * k, y + 0.14 * k, z + 0.03 },
			{ x + side * 0.5 * k + 0.2 * k, y - 0.08 * k, z },
		}, 0.075 * k, INK))
		body:Add(
			Shape.ball(Vector3.new(0.34 * k, 0.22 * k, 0.1), 1):Paint(PINK):Minor(),
			x + side * 0.86 * k,
			y - 0.24 * k,
			z
		)
	end
	body:Add(line(Shape, {
		{ x - 0.24 * k, y - 0.28 * k, z },
		{ x, y - 0.46 * k, z + 0.04 },
		{ x + 0.24 * k, y - 0.28 * k, z },
	}, 0.075 * k, INK))
end

local function heart(k: number): { { number } }
	local out = {}
	for n = 0, 15 do
		local a = n / 16 * 2 * math.pi
		out[n + 1] = {
			k * 0.96 * math.sin(a) ^ 3,
			k * (0.8 * math.cos(a) - 0.3 * math.cos(2 * a) - 0.12 * math.cos(3 * a)),
		}
	end
	return out
end

local function letter(paper: number, edge: number, seal: number)
	return function(Shape)
		-- A little askew on its knot, a corner blown up; two small wings, or how would it have come here?
		local body =
			Shape.box(Vector3.new(3.4, 2.3, 0.34), { round = 0.14, steps = 1, cells = 3, colour = paper })
		body:Split(function(x, y)
			return math.abs(y - (0.95 - (1 - math.abs(x) / 1.7) * 1.25)) - 0.07
		end, edge)
		body:Add(Shape.slab(heart(0.46), 0.2, { puff = 0.12, colour = seal }), 0, -0.12, 0.2)
		for _, side in { -1, 1 } do
			local wing = Shape.puff({
				{ side * 1.95, 0.35, 0, 0.42 },
				{ side * 2.4, 0.62, 0, 0.36 },
				{ side * 2.72, 0.98, 0, 0.26 },
				{ side * 2.45, 0.24, 0, 0.27 },
			}, { detail = 2, blend = 0.2 })
			body:Add(wing:Scale(1, 1, 0.55):Paint(WHITE), 0, 0, -0.05)
		end
		return body:Warp(function(x, y, z)
			return x, y, z + 0.12 * math.sin(x * 1.3) + 0.05 * x * y
		end):Move(0, -1.5, 0)
	end
end

local function sock(one: number, two: number, toe: number)
	return function(Shape)
		local body = Shape.tube(
			{ { 0, -0.1, 0 }, { 0, -1.5, 0 }, { 0.12, -2.35, 0 }, { 0.75, -2.9, 0 }, { 1.7, -2.95, 0 } },
			{ 0.66, 0.62, 0.74, 0.7, 0.62 },
			{ sides = 10, smooth = 3, cap = "round", colour = one }
		)
		body:Split(function(_, y)
			return if y > -2.1 then math.sin(y * 7) + 0.1 else -1
		end, two)
		body:Split(function(x)
			return x - 1.35
		end, toe)
		body:Add(
			Shape.lathe(
				{ { 0.5, -0.32 }, { 0.84, -0.28 }, { 0.86, 0.2 }, { 0.5, 0.24 }, { 0, 0.05 } },
				{ sides = 12, colour = toe }
			)
		)
		return body:Scale(1, 1, 0.8)
	end
end

-- Crown, brim, band: turned round y, the brim below.
local function hat(rows: { any }, colour: number, band: number?)
	return function(Shape)
		local body = Shape.lathe(rows, { sides = 16, smooth = 1, colour = colour })
		if band then
			body:Split(function(x, y, z)
				return if x * x + z * z < 1.35 ^ 2 then 0.32 - math.abs(y - 0.55) else -1
			end, band)
		end
		return body
	end
end

local things: { [string]: any } = {
	["kites/letter"] = toon("letter", 2.6, letter(CREAM, 0xE2B98A, RED)),
	["kites/letter_pink"] = toon("letter_pink", 2.6, letter(0xFFC4DC, 0xF07FB0, GOLD)),
	["kites/sock_red"] = toon("sock_red", 2.6, sock(RED, CREAM, GOLD)),
	["kites/sock_blue"] = toon("sock_blue", 2.6, sock(BLUE, 0xBFF0FF, VIOLET)),

	["kites/hat_paper"] = toon("hat_paper", 2.6, function(Shape)
		-- folded from a page of the newspaper; the lines are the news
		local body = Shape.slab({
			{ -2.1, 0 },
			{ -1.95, 0.62 },
			{ -1.1, 0.72 },
			{ 0, 2.35 },
			{ 1.1, 0.72 },
			{ 1.95, 0.62 },
			{ 2.1, 0 },
		}, 0.95, { puff = 0.3, colour = WHITE })
		body:Split(function(_, y)
			return if y < 0.62 then 0.5 else -1
		end, 0xBFE4FF)
		for n = 0, 2 do
			local y = 0.98 + n * 0.32
			local wide = 0.72 * (1 - n * 0.27)
			body:Add(line(Shape, { { -wide, y, 0.62 }, { wide, y, 0.62 } }, 0.05, 0x8E93B8):Minor())
		end
		return body:Move(0, -2.6, 0)
	end),
	["kites/hat_party"] = toon("hat_party", 2.4, function(Shape)
		local body = Shape.lathe(
			{ { 0, 0 }, { 1.15, 0, true }, { 0.62, 1.4 }, { 0.1, 2.7 }, { 0, 2.75 } },
			{ sides = 14, colour = VIOLET }
		)
		body:Split(function(x, y, z)
			return math.sin(y * 4.4 + math.atan2(x, z) * 2)
		end, GOLD)
		body:Add(Shape.ball(0.86, 3):Lumps(0.09, 0.3, 3):Paint(PINK), 0, 2.85, 0)
		return body:Move(0, -3, 0)
	end),
	["kites/hat_top"] = toon("hat_top", 2.6, function(Shape)
		local body = hat({
			{ 0, 0 },
			{ 2, 0.12 },
			{ 2.05, 0.3 },
			{ 1.2, 0.34, true },
			{ 1.12, 1.3 },
			{ 1.34, 2.5, true },
			{ 0, 2.55 },
		}, 0x5B4B9E, RED)(Shape)
		body:Add(
			Shape.slab(
				{ { -0.5, -0.4 }, { -0.5, 0.4 }, { 0, 0.12 }, { 0.5, 0.4 }, { 0.5, -0.4 }, { 0, -0.12 } },
				0.3,
				{
					puff = 0.1,
					colour = GOLD,
				}
			),
			0.35,
			0.6,
			1.24
		)
		return body:Turn(0, 0, -7):Move(0, -2.7, 0)
	end),
	["kites/hat_straw"] = toon("hat_straw", 2.6, function(Shape)
		local body = hat({
			{ 0, 0 },
			{ 2.15, -0.1 },
			{ 2.25, 0.08 },
			{ 1.16, 0.3, true },
			{ 1.05, 1.1 },
			{ 0.6, 1.5 },
			{ 0, 1.55 },
		}, 0xFFD978, BLUE)(Shape)
		for n = 0, 4 do
			local a = n / 5 * 2 * math.pi
			body:Add(
				Shape.ball(0.42, 2):Paint(WHITE),
				0.75 + 0.27 * math.cos(a),
				0.68 + 0.27 * math.sin(a),
				1.02
			)
		end
		body:Add(Shape.ball(0.36, 2):Paint(GOLD), 0.75, 0.68, 1.14)
		return body:Turn(4, 0, 6):Move(0, -1.9, 0)
	end),
	["kites/hat_bobble"] = toon("hat_bobble", 2.4, function(Shape)
		local body = Shape.lathe(
			{ { 0, 0.3 }, { 1.2, 0.3, true }, { 1.1, 1.3 }, { 0.6, 1.95 }, { 0, 2.15 } },
			{ sides = 14, smooth = 1, colour = GREEN }
		)
		body:Split(function(x, y, z)
			return 0.17 - math.abs(y - 1.15 - 0.17 * math.sin(math.atan2(x, z) * 7))
		end, WHITE)
		body:Add(
			Shape.lathe(
				{ { 0, 0 }, { 1.3, 0 }, { 1.42, 0.3 }, { 1.3, 0.62 }, { 0, 0.66 } },
				{ sides = 14, colour = CREAM }
			)
		)
		body:Add(Shape.ball(1, 3):Paint(RED), 0, 2.45, 0)
		return body:Move(0, -2.9, 0)
	end),

	["kites/shirt"] = toon("shirt", 3, function(Shape)
		local body = Shape.slab({
			{ -0.75, 0 },
			{ -1.35, 0 },
			{ -2.5, -1 },
			{ -1.95, -1.85 },
			{ -1.35, -1.4 },
			{ -1.5, -3.2 },
			{ 1.5, -3.2 },
			{ 1.35, -1.4 },
			{ 1.95, -1.85 },
			{ 2.5, -1 },
			{ 1.35, 0 },
			{ 0.75, 0 },
			{ 0, -0.38 },
		}, 0.6, { puff = 0.34, colour = GOLD })
		body:Split(function(_, y)
			return if y < -2.75 then 0.3 else -1
		end, 0xFF9A3C)
		glad(Shape, body, 0, -1.5, 0.62, 1)
		return body
	end),
	["kites/pants"] = toon("pants", 3, function(Shape)
		local body = Shape.slab({
			{ -1.45, 0 },
			{ -1.75, -2.5 },
			{ -0.2, -2.6 },
			{ 0, -1.35 },
			{ 0.2, -2.6 },
			{ 1.75, -2.5 },
			{ 1.45, 0 },
		}, 0.7, { puff = 0.4, colour = PINK })
		for _, at in { { -0.85, -0.95 }, { 0.75, -0.8 }, { -1.1, -1.9 }, { 1.05, -1.8 }, { 0.05, -0.75 } } do
			body:Add(Shape.slab(heart(0.27), 0.16, { colour = RED }):Minor(), at[1], at[2], 0.5)
		end
		body:Add(
			Shape.box(Vector3.new(3.1, 0.42, 0.9), { round = 0.12, steps = 1, colour = CREAM }),
			0,
			-0.1,
			0
		)
		return body
	end),
	["kites/towel"] = toon("towel", 3, function(Shape)
		local body =
			Shape.box(Vector3.new(2.7, 3.2, 0.3), { round = 0.1, steps = 1, cells = 4, colour = 0x7FE3DA })
		body:Split(function(_, y)
			return math.sin(y * 3.9 + 0.7)
		end, WHITE)
		for n = -3, 3 do
			body:Add(Shape.box(Vector3.new(0.16, 0.5, 0.12), { colour = 0x2FB6AE }):Minor(), n * 0.4, -1.8, 0)
		end
		return body:Warp(function(x, y, z)
			return x * (1 + 0.06 * y), y, z + 0.28 * math.sin(y * 1.9) + 0.1 * math.sin(x * 2)
		end):Move(0, -1.55, 0)
	end),

	["kites/sheep"] = function(make)
		-- On her back in the wind like a cloud, four feet out, eyes shut: she enjoys it more than anybody.
		local Shape = make.Shape
		local body = Shape.puff({
			{ 0, 0, 0, 1.62 },
			{ -1.25, 0.25, 0, 1.15 },
			{ 1.25, 0.25, 0, 1.15 },
			{ -0.65, 1.05, 0.1, 1.05 },
			{ 0.7, 1.1, 0.1, 1.05 },
			{ -0.7, -0.95, 0, 1.1 },
			{ 0.7, -0.95, 0, 1.1 },
		}, { detail = 3, blend = 0.3 }):Paint(WHITE)
		local FACE = 0x6B5A86
		for _, side in { -1, 1 } do
			for _, up in { -1, 1 } do
				body:Add(Shape.tube({
					{ side * 1.5, up * 0.95, 0.4 },
					{ side * 2.3, up * 1.55, 0.75 },
					{ side * 2.6, up * 1.75, 0.85 },
				}, { 0.36, 0.33, 0.4 }, { sides = 5, smooth = 0, cap = "round", colour = FACE }))
			end
			body:Add(
				Shape.ball(Vector3.new(1.05, 0.5, 0.36), 2):Paint(FACE):Turn(0, 0, side * -24),
				side * 1.2,
				1.15,
				1.55
			)
		end
		body:Add(Shape.ball(Vector3.new(1.7, 1.9, 1.3), 2):Paint(FACE), 0, 0.75, 1.55)
		body:Add(Shape.puff({ { -0.45, 1.75, 1.6, 0.5 }, { 0.4, 1.85, 1.6, 0.55 } }, {
			detail = 2,
			blend = 0.2,
		}):Paint(WHITE))
		-- a blue scarf well under the chin (a red one looked like lips), a bell on it
		body:Add(Shape.tube({ { -1.05, -0.35, 1.2 }, { 0, -0.95, 1.85 }, { 1.05, -0.35, 1.2 } }, 0.22, {
			sides = 6,
			smooth = 1,
			cap = "round",
			colour = BLUE,
		}))
		body:Add(Shape.ball(0.62, 1):Paint(GOLD), 0, -1.3, 1.95)
		local pieces = make.Craft.toon(body, { unit = 4, seed = 4, strokes = 0, line = 0.1 })
		make.Craft.Faces.put(pieces[1].shape, {
			y = 0.95,
			size = 0.62,
			happy = true,
			mouth = "smile",
			wide = 0.9,
			cheeks = PINK,
			sides = 10,
			brow = false,
		})
		return pieces
	end,
	["kites/knot"] = toon("knot", 1, function(Shape)
		-- a bow in the rope between two of them; Kit colours it
		local body = Shape.ball(0.42, 2):Paint(WHITE)
		for _, side in { -1, 1 } do
			body:Add(
				Shape.slab(
					{ { 0, 0 }, { side * 0.95, 0.5 }, { side * 1.1, 0 }, { side * 0.95, -0.5 } },
					0.3,
					{
						puff = 0.14,
						colour = 0xF4F0FF,
					}
				)
			)
		end
		return body
	end),
	["kites/clip"] = toon("clip", 1, function(Shape)
		local body = Shape.box(Vector3.new(0.34, 1.1, 0.5), { round = 0.08, steps = 1, colour = WOOD })
		body:Add(
			Shape.tube({ { -0.24, 0.12, 0 }, { 0.24, 0.12, 0 } }, 0.12, { sides = 5, colour = 0xB8C2D8 })
		)
		return body
	end),
}
return things
