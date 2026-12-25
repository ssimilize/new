--[[
	Kites, recipes of the hill. Everything stands on the origin, front +z. `_plush` = the same, sewn.
	  kites/reel (_plush)      a place: a wooden reel with a rope of many colours, sunk into the grass; 5.6 wide, 0.6 high
	  kites/post (_plush)      ends of the washing line, 15 high; the bird on it is a weathercock
	  kites/heap               a haystack, 15 wide, a dent on top      kites/heap_plush   as many cushions
	  kites/tree (_plush)      26 high, slender: it bows a second before every gust
	  kites/straw              a wisp, for the one who has been in it
	  kites/far_star far_fish far_cloud      the three that one sees from the other end of the land, 26 tall, middle on the origin
]]
local INK, CREAM, WHITE, GOLD, RED, BLUE, PINK, VIOLET, GREEN, WOOD, DARK =
	0x4A2B3C,
	0xFFF4DC,
	0xFFFFFF,
	0xFFC93C,
	0xFF5A5F,
	0x4AA8FF,
	0xFF9AC4,
	0x9B7BFF,
	0x5FD08A,
	0xC98A52,
	0x9A623A
local BAND = { RED, 0xFF9A3C, GOLD, GREEN, BLUE, VIOLET }

local function reel(Shape: any, sides: number): any
	-- wood, and the rope wound flat on it: a ring of each colour
	local profile: { any } = { { 0, 0 }, { 2.8, 0 }, { 2.85, 0.4 }, { 2.62, 0.52, true } }
	for n in BAND do
		local r = 2.56 - (n - 1) * 0.34
		table.insert(profile, { r - 0.02, 0.46, true })
		table.insert(profile, { r - 0.17, 0.72 })
		table.insert(profile, { r - 0.32, 0.46, true })
	end
	table.insert(profile, { 0.4, 0.95 })
	table.insert(profile, { 0, 1 })
	local body = Shape.lathe(profile, { sides = sides, colour = WOOD })
	body:Paint(function(x, _, z)
		local n = math.floor((2.57 - math.sqrt(x * x + z * z)) / 0.34) + 1
		return BAND[n] or WOOD
	end, function(x, y, z)
		return y > 0.44 and x * x + z * z < 2.55 ^ 2 and x * x + z * z > 0.52 ^ 2
	end)
	-- its end lies in the grass towards the wind, a handle on it
	body:Add(
		Shape.tube({ { 0.6, 0.62, 0.4 }, { 1.7, 0.72, 1.9 }, { 1.2, 0.3, 3.2 }, { 0.2, 0.32, 3.6 } }, 0.15, {
			sides = 5,
			smooth = 3,
			colour = RED,
		})
	)
	body:Add(
		Shape.tube(
			{ { -0.75, 0.42, 3.75 }, { 0.75, 0.42, 3.5 } },
			0.26,
			{ sides = 7, cap = "round", colour = GOLD }
		)
	)
	return body
end

local function post(Shape: any): any
	local body = Shape.tube(
		{ { 0, -1.5, 0 }, { 0.16, 4, 0 }, { -0.12, 9, 0 }, { 0, 14, 0 } },
		{ 0.75, 0.62, 0.54, 0.46 },
		{ sides = 9, smooth = 2, cap = "round", colour = WOOD }
	)
	body:Split(function(_, y)
		return if y > 1 and y < 12.6 then math.sin(y * 1.35) - 0.55 else -1
	end, CREAM)
	body:Add(
		Shape.puff({ { 0.8, 0.2, 0.3, 0.9 }, { -0.7, 0.1, 0.5, 0.8 }, { 0, 0.1, -0.9, 0.8 } }, { detail = 2 })
			:Paint(GREEN)
	)
	body:Add(
		Shape.tube({ { -1.7, 12.9, 0 }, { 1.7, 12.9, 0 } }, 0.3, { sides = 7, cap = "round", colour = DARK })
	)
	-- a fat bird that holds on to its hat
	body:Add(Shape.ball(Vector3.new(2.3, 2.1, 2.3), 4):Paint(BLUE), 0, 15, 0)
	body:Split(function(x, y, z)
		return if y > 13.8 then 0.95 - math.sqrt((x * 0.9) ^ 2 + (y - 14.6) ^ 2 + (z - 1.1) ^ 2) else -1
	end, CREAM)
	body:Add(
		Shape.lathe({ { 0, 0 }, { 0.3, 0 }, { 0, 0.62 } }, { sides = 8, colour = GOLD }):Turn(90, 0, 0),
		0,
		15.1,
		1.08
	)
	for _, side in { -1, 1 } do
		body:Add(Shape.ball(0.34, 2):Paint(INK), side * 0.5, 15.45, 0.92)
		body:Add(Shape.ball(0.13, 1):Paint(WHITE):Minor(), side * 0.5 - 0.06, 15.53, 1.09)
		body:Add(
			Shape.ball(Vector3.new(0.4, 0.95, 1.2), 2):Paint(0x2F86E0):Turn(-28, 0, side * 24),
			side * 1.15,
			14.95,
			-0.1
		)
	end
	for n = -1, 1 do
		body:Add(
			Shape.ball(Vector3.new(0.36, 0.28, 1.5), 2):Paint(0x2F86E0):Turn(-24, n * 22, 0),
			n * 0.42,
			15,
			-1.5
		)
	end
	body:Add(
		Shape.lathe(
			{ { 0, 0 }, { 0.95, 0 }, { 0.5, 0.2, true }, { 0.42, 0.85 }, { 0, 0.9 } },
			{ sides = 12, colour = RED }
		):Turn(-8, 0, 10),
		0.05,
		15.95,
		0
	)
	return body
end

-- Slender, so that it bows to the ground and comes up again. Three crowns, the topmost hangs over like the tip of a cap.
local function tree(Shape: any): any
	local body = Shape.tube(
		{ { 0, -1.5, 0 }, { 0.2, 7, 0 }, { -0.1, 15, 0.1 }, { 0.3, 24, 0 } },
		{ 1.05, 0.75, 0.6, 0.35 },
		{ sides = 8, smooth = 2, colour = WOOD }
	)
	for n, row in { { 0, 10.5, 4.1, 0x4DBB6A }, { 0.1, 16.2, 3.4, 0x5FD08A }, { 0.2, 21.4, 2.6, 0x8BE59A } } do
		local crown = Shape.lathe({
			{ 0, row[3] * 1.35 },
			{ row[3] * 0.62, row[3] * 0.72 },
			{ row[3], -row[3] * 0.35 },
			{ row[3] * 0.86, -row[3] * 0.72 },
			{ 0, -row[3] * 0.5 },
		}, {
			sides = 12,
			smooth = 1,
			colour = row[4],
			wave = function(a)
				return 1 + 0.07 * math.sin(a * 6 + n)
			end,
		})
		body:Add(crown, row[1], row[2], 0)
	end
	body:Add(
		Shape.tube({ { 0.2, 24.4, 0 }, { 0.6, 26, 0 }, { 1.9, 26.5, 0 }, { 2.7, 25.4, 0 } }, function(share)
			return 0.8 * (1 - share * 0.75)
		end, { sides = 7, smooth = 2, cap = "round", colour = 0x8BE59A })
	)
	return body
end

local function far(build: (any) -> any, face: any)
	return function(make)
		local pieces = make.Craft.toon(
			build(make.Shape),
			{ unit = 20, seed = 3, strokes = 0, line = 0.55, shine = false }
		)
		make.Craft.Faces.put(pieces[1].shape, face)
		return pieces
	end
end

local function star(points: number, long: number, short: number): { { number } }
	local out = {}
	for n = 0, points * 2 - 1 do
		local a, r = n / points * math.pi, if n % 2 == 0 then long else short
		out[n + 1] = { math.sin(a) * r, math.cos(a) * r }
	end
	return out
end

return {
	["kites/reel"] = function(make)
		return make.Craft.toon(reel(make.Shape, 18), { unit = 4, seed = 2, strokes = 0, line = 0.1 })
	end,
	["kites/reel_plush"] = function(make)
		return make.Craft.plush(reel(make.Shape, 16), { unit = 4, seed = 2 })
	end,
	["kites/post"] = {
		landmark = true,
		make = function(make)
			return make.Craft.toon(post(make.Shape), { unit = 4, seed = 5, line = 0.11 })
		end,
	},
	["kites/post_plush"] = {
		landmark = true,
		make = function(make)
			return make.Craft.plush(post(make.Shape), { unit = 4, seed = 5 })
		end,
	},

	["kites/tree"] = function(make)
		return make.Craft.toon(tree(make.Shape), { unit = 8, seed = 4, strokes = 2, line = 0.18 })
	end,
	["kites/tree_plush"] = {
		landmark = true,
		make = function(make)
			return make.Craft.plush(tree(make.Shape), { unit = 8, seed = 4 })
		end,
	},

	["kites/heap"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local HAY, HAY2 = 0xFFD45C, 0xEFB13C
			-- Three armfuls on top of each other, each with a ragged skirt over the one below.
			local body = Shape.new()
			for n, row in { { 7.4, 0, 3.1, HAY2 }, { 6, 2.1, 2.9, HAY }, { 4.3, 4.1, 2.4, 0xFFE07A } } do
				local r, low, tall = row[1], row[2], row[3]
				body:Add(
					Shape.lathe({
						{ 0, 0 },
						{ r * 0.86, 0 },
						{ r, 0.35, true },
						{ r * 0.93, tall * 0.55 },
						{ r * 0.72, tall },
						{ 0, tall * (if n == 3 then 0.8 else 1) },
					}, {
						sides = 26,
						smooth = 1,
						colour = row[4],
						wave = function(turn, share)
							local rag = math.sin(turn * 9 + n * 2) * 0.05 + math.sin(turn * 17 + n) * 0.035
							return 1 + rag * (1.3 - share)
						end,
					}):Turn(n * 2 - 4, n * 40, 3 - n * 1.5),
					0.25 * (n - 2),
					low,
					0
				)
			end
			-- wisps that stand out, a daisy, a fork
			for n = 0, 22 do
				local a, up = n * 2.4, 0.4 + (n * 1.37) % 5.2
				local r = 7.4 - up * 0.72 - (up / 5.6) ^ 3
				local sx, sz = math.sin(a), math.cos(a)
				body:Add(Shape.tube({
					{ sx * (r - 0.6), up, sz * (r - 0.6) },
					{ sx * (r + 0.6), up + 0.5, sz * (r + 0.6) },
					{ sx * (r + 1.3) + sz * 0.4, up + 0.2, sz * (r + 1.3) - sx * 0.4 },
				}, function(share)
					return 0.17 * (1 - share * 0.75)
				end, { sides = 4, smooth = 1, colour = if n % 3 == 0 then 0xFFE99A else HAY }):Minor())
			end
			for n = 0, 5 do
				local a = n / 6 * 2 * math.pi
				body:Add(
					Shape.ball(0.8, 1):Paint(WHITE),
					2.4 + 0.55 * math.cos(a),
					3.6 + 0.55 * math.sin(a),
					5.6
				)
			end
			body:Add(Shape.ball(0.75, 2):Paint(0xFF9A3C), 2.4, 3.6, 5.85)
			body:Add(
				Shape.tube(
					{ { -6.2, 0.4, 2.5 }, { -4, 9.4, 0.8 } },
					0.24,
					{ sides = 6, cap = "round", colour = DARK }
				)
			)
			return make.Craft.toon(body, { unit = 7, seed = 8, strokes = 3, line = 0.16 })
		end,
	},
	["kites/heap_plush"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local body = Shape.new()
			local rows = {
				{ 0, 1.3, 0, 6.8, PINK },
				{ 5.2, 1.2, 1.2, 5.2, BLUE },
				{ -5.1, 1.2, 1, 5.4, GOLD },
				{ 1.4, 1.2, 5, 5.2, GREEN },
				{ 2.6, 3.3, 0.6, 5, CREAM },
				{ -2.5, 3.4, 0.4, 5.2, RED },
				{ 0.2, 3.3, 2.9, 4.6, 0xBFE4FF },
				{ 0, 5, -0.4, 4.6, 0xFFC4DC },
			}
			for n, row in rows do
				local cushion = Shape.box(Vector3.new(row[4], 2.5, row[4] * 0.86), {
					round = 1.1,
					steps = 1,
					cells = 2,
					bulge = 0.35,
					colour = row[5],
				}):Turn((n * 7) % 13 - 6, n * 37, (n * 5) % 17 - 8)
				body:Add(cushion, row[1], row[2], row[3])
			end
			return make.Craft.plush(body, { unit = 7, seed = 6 })
		end,
	},
	["kites/straw"] = function(make)
		local Shape = make.Shape
		local body = Shape.new()
		for n = -2, 2 do
			body:Add(
				Shape.tube({ { n * 0.1, 0, 0 }, { n * 0.3, 0.7, 0.1 * n }, { n * 0.62, 1.15, 0 } }, 0.09, {
					sides = 4,
					smooth = 1,
					colour = if n % 2 == 0 then 0xFFD45C else 0xFFE99A,
				})
			)
		end
		return make.Craft.toon(body, { unit = 1, seed = 1, strokes = 0, line = 0.04 })
	end,

	["kites/far_star"] = far(function(Shape)
		local body = Shape.slab(star(5, 13.5, 7.4), 3, { round = 0.8, puff = 2.4, colour = GOLD })
		return body:Split(function(x, y)
			local a = math.atan2(x, y) * 5
			return math.sqrt(x * x + y * y) - 8.6 - 1.4 * math.cos(a)
		end, 0xFF9A3C)
	end, { y = 0.6, size = 3, mouth = "laugh", cheeks = PINK, iris = 0x3B66C9 }),
	["kites/far_fish"] = {
		landmark = true,
		make = far(function(Shape)
			local body = Shape.ball(Vector3.new(17, 21, 7), 5):Paint(0xFF7FA8)
			body:Split(function(x, y)
				return if y < -1 then math.sin(y * 1.15 + math.abs(math.sin(x * 0.62)) * 1.3) else -1
			end, 0xFFB3CE)
			for _, side in { -1, 1 } do
				body:Add(
					Shape.slab(
						{ { 0, 0 }, { side * 6.5, 3.6 }, { side * 7.6, -1.2 }, { side * 5, -4.4 } },
						1.4,
						{ puff = 0.7, colour = VIOLET }
					),
					side * 7.4,
					-0.5,
					0
				)
				body:Add(
					Shape.slab(
						{ { 0, 0 }, { side * 6.4, -3.4 }, { side * 5.2, -8 }, { side * 0.6, -4.6 } },
						1.4,
						{ puff = 0.7, colour = VIOLET }
					),
					0,
					-9,
					0
				)
			end
			body:Add(
				Shape.slab(
					{ { -3.5, 0 }, { -2.4, 4.6 }, { 0, 3 }, { 2.4, 4.6 }, { 3.5, 0 } },
					1.4,
					{ puff = 0.7, colour = VIOLET }
				),
				0,
				9.4,
				0
			)
			return body
		end, { y = 3.6, size = 3.4, mouth = "o", cheeks = 0xFF5A8A, iris = 0x2E8F8A }),
	},
	["kites/far_cloud"] = far(function(Shape)
		local body = Shape.puff({
			{ 0, 0, 0, 7.6 },
			{ -7.6, -1.6, 0, 5.4 },
			{ 7.6, -1.6, 0, 5.4 },
			{ -4.2, 4.6, 0, 5.2 },
			{ 3.8, 5.4, 0, 5.6 },
			{ 0, -3.4, 0, 6.2 },
		}, { detail = 3, blend = 0.22 }):Scale(1, 1, 0.45)
		body:Paint(WHITE)
		-- a rainbow runs down from it
		for n, colour in BAND do
			local x = (n - 3.5) * 1.6
			body:Add(
				Shape.tube(
					{ { x, -7, 0 }, { x * 1.1, -11, 0.6 }, { x * 1.2, -15 - (n % 2) * 1.6, -0.4 } },
					0.78,
					{
						sides = 6,
						smooth = 2,
						cap = "round",
						flat = 0.45,
						colour = colour,
					}
				)
			)
		end
		return body
	end, { y = 1.2, size = 3.1, happy = true, mouth = "smile", cheeks = PINK }),
}
