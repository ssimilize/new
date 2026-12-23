--[[
	Marks: what comes onto a shell from outside, the same for all nine: the cracks, the light that falls out of them, and
	the ten patterns the weather leaves. They lie on the plain egg of Shell.luau; the client draws them a little bigger on
	shells that stand out more (World/Egg.luau).

		toon/egg_crack1 _crack2 _crack3    zigzags with light in them (the light is a piece of its own: Neon)
		toon/egg_rays                      blades of light out of the broken edge
		toon/egg_<coat>                    thunder frost rainbow golden shadow candy comet aurora ember prism
]]

local Shell = require(script.Parent.Shell)

type Any = any

local Marks: { [string]: (Any) -> Any } = {}

local TAU = 2 * math.pi
local FACE = math.pi / 2 -- +z

-- A path through a few places, with steps between them, so it lies on the round skin.
local function way(points: { { number } }, steps: number?): { { number } }
	local out = { points[1] }
	for index = 2, #points do
		local a, b = points[index - 1], points[index]
		for step = 1, steps or 2 do
			local t = step / (steps or 2)
			table.insert(out, { a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t })
		end
	end
	return out
end
local function thin(wide: number): (number) -> number
	return function(share)
		return wide * (1 - share * 0.85)
	end
end
local function belly(wide: number): (number) -> number
	return function(share)
		return wide * (0.12 + math.sin(share * math.pi) * 0.88)
	end
end
local function put(
	into: Any,
	piece: Any,
	angle: number,
	y: number,
	lift: number,
	size: number?,
	roll: number?
)
	local r, out, up = Shell.at(y)
	piece = piece:Clone()
	if size then
		piece:Scale(size)
	end
	-- Its flat side looks out of the shell.
	piece:Turn(0, 0, roll or 0):Turn(-math.deg(math.asin(up)), 0, 0):Turn(0, 90 - math.deg(angle), 0)
	into:Add(piece, math.cos(angle) * (r + out * lift), y + up * lift, math.sin(angle) * (r + out * lift))
end

-- ─── Cracks ─────────────────────────────────────────────────────────────────────

local CRACKS = {
	{
		{ { -0.02, 0.3 }, { 0.14, 0.62 }, { 0.06, 0.8 }, { 0.2, 1.12 } },
		{ { -0.02, 0.3 }, { -0.24, 0.16 }, { -0.3, -0.06 } },
		{ { -0.02, 0.3 }, { 0.16, 0.08 }, { 0.1, -0.14 }, { 0.24, -0.32 } },
	},
	{
		{ { -0.02, 0.3 }, { 0.14, 0.62 }, { 0.06, 0.8 }, { 0.24, 1.12 }, { 0.14, 1.32 }, { 0.4, 1.56 } },
		{
			{ -0.02, 0.3 },
			{ -0.24, 0.16 },
			{ -0.32, -0.12 },
			{ -0.62, -0.02 },
			{ -0.8, -0.38 },
			{ -1.1, -0.3 },
		},
		{ { -0.02, 0.3 }, { 0.16, 0.08 }, { 0.1, -0.2 }, { 0.32, -0.46 }, { 0.24, -0.8 }, { 0.42, -1.08 } },
		{ { -0.24, 0.16 }, { -0.44, 0.44 }, { -0.4, 0.7 }, { -0.68, 0.96 } },
		{ { 0.16, 0.08 }, { 0.46, 0.2 }, { 0.66, -0.02 }, { 0.98, 0.18 } },
	},
	{
		{ { -0.02, 0.3 }, { 0.14, 0.62 }, { 0.06, 0.8 }, { 0.24, 1.12 }, { 0.14, 1.32 }, { 0.4, 1.56 } },
		{ { -0.32, 0.1 }, { -0.44, -0.24 }, { -0.62, -0.42 }, { -0.6, -0.72 }, { -0.86, -1 } },
		{ { 0.16, 0.2 }, { 0.1, -0.2 }, { 0.32, -0.46 }, { 0.24, -0.8 }, { 0.42, -1.18 }, { 0.3, -1.4 } },
		{ { -0.44, 0.44 }, { -0.4, 0.7 }, { -0.68, 0.96 }, { -0.6, 1.24 } },
		{ { 1.4, 0.2 }, { 1.3, 0.6 }, { 1.52, 0.84 }, { 1.4, 1.2 } },
		{ { 2.4, 0.1 }, { 2.52, -0.3 }, { 2.36, -0.6 }, { 2.6, -1 } },
		{ { -1.7, 0.2 }, { -1.6, 0.56 }, { -1.84, 0.9 }, { -1.7, 1.2 } },
		{ { -2.5, 0.1 }, { -2.7, -0.3 }, { -2.5, -0.64 } },
	},
}

for level, paths in CRACKS do
	Marks["crack" .. level] = function(make: Any)
		local dark, light = make.Shape.new(), make.Shape.new()
		local wide = 0.13 + 0.035 * level
		for _, path in paths do
			local shifted = {}
			for index, point in path do
				shifted[index] = { point[1] + FACE, point[2] }
			end
			Shell.ribbon(dark, way(shifted), thin(wide + 0.13), { colour = 0x2A1A2E, lift = 0.045 })
			Shell.ribbon(light, way(shifted), thin(wide), { colour = 0xFFF4C2, lift = 0.075 })
		end
		if level == 3 then
			local around = {}
			for index = 0, 30 do
				local a = index / 30 * TAU
				around[index + 1] = { a, Shell.edge(a) }
			end
			Shell.ribbon(dark, around, 0.34, { colour = 0x2A1A2E, lift = 0.045 })
			Shell.ribbon(light, around, 0.2, { colour = 0xFFF4C2, lift = 0.08 })
		end
		return {
			make.Craft.piece(light:Plain("ball"), "Neon"),
			make.Craft.piece(dark:Plain("ball"), "SmoothPlastic"),
		}
	end
end

Marks.rays = function(make: Any)
	local light = make.Shape.new()
	for index = 1, 11 do
		local a = index / 11 * TAU + 0.2 * math.sin(index * 5)
		local y = Shell.edge(a)
		local r = Shell.at(y) - 0.2
		local long = 1.5 + 0.8 * math.abs(math.sin(index * 2.3))
		local up = 0.45 + 0.35 * math.sin(index * 1.7)
		local w = 0.07
		local ids = {}
		for corner, at in { { 0, -1 }, { 0, 1 }, { 1, 3.4 }, { 1, -3.4 } } do
			local far = r + at[1] * long
			local turn = a + at[2] * w * (if at[1] == 1 then 0.55 else 1)
			ids[corner] = light:Vertex(math.cos(turn) * far, y + at[1] * long * up, math.sin(turn) * far)
		end
		light:Quad(ids[1], ids[2], ids[3], ids[4], 0xFFFFFF, -1, 0)
		light:Quad(ids[4], ids[3], ids[2], ids[1], 0xFFFFFF, -1, 0)
	end
	return { make.Craft.piece(light:Plain("ball"), "Neon", { transparency = 0.72 }) }
end

-- ─── Weather ────────────────────────────────────────────────────────────────────

-- Icing that has run down from the top. deep = how far.
local function icing(into: Any, colour: number, deep: number, drops: number)
	local sides, rows = 24, 5
	local grid = {}
	for row = 0, rows do
		grid[row] = {}
		for side = 0, sides - 1 do
			local a = side / sides * TAU
			local run = 0.5 + 0.5 * math.cos(a * drops)
			local low = 1.45 - deep * (0.25 + 0.75 * run ^ 1.6 * (0.6 + 0.4 * math.sin(a * 2 + 1)))
			local y = 1.97 + (low - 1.97) * row / rows
			local r, out, up = Shell.at(y)
			local lift = if row == rows then -0.02 else 0.12
			grid[row][side] =
				into:Vertex(math.cos(a) * (r + out * lift), y + up * lift, math.sin(a) * (r + out * lift))
		end
	end
	for row = 1, rows do
		for side = 0, sides - 1 do
			local other = (side + 1) % sides
			into:Quad(
				grid[row][side],
				grid[row - 1][side],
				grid[row - 1][other],
				grid[row][other],
				colour,
				0,
				0
			)
		end
	end
end

local function flake(Shape: Any, size: number, colour: number): Any
	local out = Shape.new()
	for arm = 0, 2 do
		out:Add(Shape.box(Vector3.new(size, size * 0.13, 0.05), { colour = colour }):Turn(0, 0, arm * 60))
	end
	for arm = 0, 5 do
		local a = math.rad(arm * 60)
		out:Add(
			Shape.box(Vector3.new(size * 0.3, size * 0.1, 0.05), { colour = colour })
				:Turn(0, 0, arm * 60 + 90),
			math.cos(a) * size * 0.32,
			math.sin(a) * size * 0.32,
			0
		)
	end
	return out
end

Marks.thunder = function(make: Any)
	local dark, bolt = make.Shape.new(), make.Shape.new()
	for index = 0, 5 do
		local a, low = index / 6 * TAU + 0.35, if index % 2 == 0 then 0 else -0.35
		local path = way({
			{ a, 1.5 + low },
			{ a - 0.26, 0.72 + low },
			{ a + 0.1, 0.62 + low },
			{ a - 0.2, -0.3 + low },
			{ a + 0.14, -0.4 + low },
			{ a - 0.06, -1.3 + low },
		})
		Shell.ribbon(dark, path, function(share)
			return 0.44 * (1 - share * 0.75)
		end, { colour = 0x3A2F78, lift = 0.05 })
		Shell.ribbon(bolt, path, function(share)
			return 0.27 * (1 - share * 0.85)
		end, { colour = 0xFFE14D, lift = 0.08 })
	end
	return {
		make.Craft.piece(bolt:Plain("ball"), "Neon"),
		make.Craft.piece(dark:Plain("ball"), "SmoothPlastic"),
	}
end

Marks.frost = function(make: Any)
	local Shape = make.Shape
	local snow = Shape.new()
	icing(snow, 0xFFFFFF, 1.15, 5)
	local ice = flake(Shape, 0.85, 0xE8FAFF)
	for index, at in
		{
			{ FACE + 0.55, -0.45, 1 },
			{ FACE - 0.6, -0.1, 0.8 },
			{ FACE - 0.1, -1.05, 0.75 },
			{ FACE + 1.6, -0.5, 1 },
			{ FACE + 2.7, -0.2, 0.9 },
			{ FACE - 1.7, -0.75, 1 },
			{ FACE + 3.5, -1, 0.7 },
		}
	do
		put(snow, ice, at[1], at[2], 0.09, at[3], index * 17)
	end
	return { make.Craft.piece(snow, "SmoothPlastic", { reflectance = 0.06 }) }
end

Marks.rainbow = function(make: Any)
	local band = make.Shape.new()
	for index, colour in { 0xFF5A6E, 0xFFA63D, 0xFFE14D, 0x5BE07A, 0x4FB4FF, 0xB97BFF } do
		local path = {}
		for step = 0, 24 do
			local a = step / 24 * TAU
			path[step + 1] = { a, 1.02 - index * 0.27 + 0.42 * math.sin(a + 0.6) }
		end
		Shell.ribbon(band, path, 0.28, { colour = colour, lift = 0.07 })
	end
	return { make.Craft.piece(band:Plain("ball"), "SmoothPlastic", { reflectance = 0.08 }) }
end

Marks.golden = function(make: Any)
	local Shape = make.Shape
	local gold = Shape.new()
	local star = Shape.slab(Shape.Outline.star(5, 0.36, 0.17), 0.14, { colour = 0xFFE27A })
	for index = 0, 5 do
		local a = index / 6 * TAU + FACE
		-- A curl on both sides of a star, like the frame of an old mirror.
		for _, side in { -1, 1 } do
			local path = {}
			for step = 0, 12 do
				local t = step / 12
				local turn = t * 5.2
				local r = 0.44 * (1 - t * 0.82)
				path[step + 1] = { a + side * (0.3 - r * math.cos(turn) * 0.6), -0.72 + r * math.sin(turn) }
			end
			Shell.ribbon(gold, path, 0.12, { colour = 0xFFC93C, lift = 0.09 })
		end
		put(gold, star, a, 0.75, 0.08, if index % 2 == 0 then 1.15 else 0.75, 0)
	end
	for _, y in { -1.36, 0.22 } do
		local path = {}
		for step = 0, 24 do
			path[step + 1] = { step / 24 * TAU, y }
		end
		Shell.ribbon(gold, path, 0.13, { colour = 0xFFC93C, lift = 0.09 })
	end
	return { make.Craft.piece(gold:Plain("ball"), "Foil", { reflectance = 0.25 }) }
end

Marks.shadow = function(make: Any)
	local Shape = make.Shape
	local smoke, glow = Shape.new(), Shape.new()
	for index = 0, 4 do
		local a = index / 5 * TAU + 0.3
		local path = {}
		for step = 0, 14 do
			local t = step / 14
			path[step + 1] =
				{ a + 0.55 * math.sin(t * 4.4 + index), -1.75 + t * (2.5 + 0.5 * math.sin(index * 3)) }
		end
		Shell.ribbon(smoke, path, function(share)
			return 0.7 * (1 - share) + 0.05
		end, { colour = 0x2B2340, lift = 0.06 })
		Shell.ribbon(glow, path, function(share)
			return 0.13 * (1 - share) + 0.03
		end, { colour = 0xB36BFF, lift = 0.09 })
	end
	-- Eyes in the dark, two and two.
	for _, at in { { FACE - 0.3, 0.95 }, { FACE + 1.9, 0.6 }, { FACE - 2, 0.85 } } do
		for _, side in { -0.13, 0.13 } do
			put(
				glow,
				Shape.ball(Vector3.new(0.17, 0.26, 0.08), 1):Paint(0xE9C8FF),
				at[1] + side,
				at[2],
				0.06,
				nil,
				side * 60
			)
		end
	end
	return {
		make.Craft.piece(glow:Plain("ball"), "Neon"),
		make.Craft.piece(smoke:Plain("ball"), "SmoothPlastic"),
	}
end

Marks.candy = function(make: Any)
	local Shape = make.Shape
	local sugar = Shape.new()
	icing(sugar, 0xFF9FD0, 1.45, 6)
	local body = Shell.body(Shape, { sides = 12, smooth = 1 })
	local rods = {}
	for index, colour in { 0xFFFFFF, 0xA8FFDC, 0xFFE14D, 0x7BC8FF, 0xFF5A8E } do
		rods[index] = Shape.box(Vector3.new(0.34, 0.12, 0.12), { colour = colour })
	end
	body:Inflate(0.02)
	local spots = Shape.new():Add(body)
	local before = #spots.f
	spots:Scatter(rods, 42, 7, { size = { 0.8, 1.2 }, apart = 0.42, sink = 0.05 })
	-- Only the sprinkles, not the egg they were strewn on.
	local only = Shape.new()
	for index = before + 1, #spots.f, 3 do
		local ids = {}
		for corner = 0, 2 do
			local n = spots.f[index + corner]
			ids[corner + 1] = only:Vertex(spots.x[n], spots.y[n], spots.z[n])
		end
		only:Triangle(ids[1], ids[2], ids[3], spots.c[index], 0.9, 0)
	end
	sugar:Add(only)
	return { make.Craft.piece(sugar:Plain("ball"), "SmoothPlastic", { reflectance = 0.05 }) }
end

Marks.comet = function(make: Any)
	local Shape = make.Shape
	local tail, head = Shape.new(), Shape.new()
	local star = Shape.slab(Shape.Outline.star(5, 0.42, 0.2), 0.16, { colour = 0xFFF3C0 })
	for index = 0, 3 do
		local a, y = index / 4 * TAU + FACE - 0.4, if index % 2 == 0 then -0.5 else 0.35
		for ring, look in { { 0.5, 0x3D5BFF, 0.05 }, { 0.3, 0xFFB347, 0.08 } } do
			local path = {}
			for step = 0, 9 do
				local t = step / 9
				path[step + 1] = { a + t * (1.25 - ring * 0.12), y + t * 0.95 }
			end
			Shell.ribbon(if ring == 1 then tail else head, path, function(share)
				return look[1] * (1 - share) ^ 0.7 + 0.02
			end, { colour = look[2], lift = look[3] })
		end
		put(head, star, a, y, 0.12, 1, 20)
	end
	return {
		make.Craft.piece(head:Plain("ball"), "Neon"),
		make.Craft.piece(tail:Plain("ball"), "SmoothPlastic"),
	}
end

Marks.aurora = function(make: Any)
	local light = make.Shape.new()
	-- Curtains: folded, bright below, fading into violet above.
	for index, row in { { -0.85, 1.05 }, { 0.35, 0.95 } } do
		local sides = 28
		local rows = {}
		for step = 0, 3 do
			rows[step] = {}
			for side = 0, sides - 1 do
				local a = side / sides * TAU
				local fold = math.sin(a * 5 + index * 2)
				local y = row[1] + 0.28 * math.sin(a * 2 + index) + step / 3 * row[2] * (0.75 + 0.25 * fold)
				local r = Shell.at(y) + 0.06 + 0.07 * (fold + 1) * (1 - step / 4)
				rows[step][side] = light:Vertex(math.cos(a) * r, y, math.sin(a) * r)
			end
		end
		for step = 1, 3 do
			local colour = ({ 0x4FE8B5, 0x6FC8E8, 0xB18CFF })[step]
			for side = 0, sides - 1 do
				local other = (side + 1) % sides
				light:Quad(
					rows[step - 1][side],
					rows[step][side],
					rows[step][other],
					rows[step - 1][other],
					colour,
					-1,
					0
				)
			end
		end
	end
	return { make.Craft.piece(light:Plain("ball"), "Neon", { transparency = 0.35 }) }
end

Marks.ember = function(make: Any)
	local fire, dark = make.Shape.new(), make.Shape.new()
	for index = 0, 9 do
		local a = index / 10 * TAU
		local tall = if index % 2 == 0 then 1.9 else 1.25
		local path = {}
		for step = 0, 6 do
			local t = step / 6
			path[step + 1] = { a + 0.2 * math.sin(t * 4 + index), -1.8 + t * tall }
		end
		Shell.ribbon(dark, path, belly(0.78), { colour = 0x5A1E1C, lift = 0.05 })
		Shell.ribbon(fire, path, belly(0.5), {
			colour = function(share)
				return if share < 0.35 then 0xFFE27A elseif share < 0.7 then 0xFFA13D else 0xF0502C
			end,
			lift = 0.08,
		})
	end
	for index = 0, 6 do
		local a = index / 7 * TAU + 0.5
		local y = 0.75 + 0.35 * math.sin(index * 2.2)
		put(fire, make.Shape.ball(Vector3.new(0.16, 0.24, 0.1), 1):Paint(0xFFB84D), a, y, 0.05)
	end
	return {
		make.Craft.piece(fire:Plain("ball"), "Neon"),
		make.Craft.piece(dark:Plain("ball"), "SmoothPlastic"),
	}
end

Marks.prism = function(make: Any)
	-- Cut like a jewel: kites of light from pole to pole, every one another colour.
	local glass = make.Shape.new()
	local COLOURS = { 0xFF9DF0, 0xFFE9A8, 0x9DFFD8, 0x9DD8FF, 0xC9B0FF, 0xFFFFFF }
	local levels = { -1.75, -1.05, -0.2, 0.7, 1.4, 1.85 }
	local sides = 8
	local function corner(level: number, side: number): (number, number, number)
		local a = (side + (if level % 2 == 0 then 0.5 else 0)) / sides * TAU
		local r, out, up = Shell.at(levels[level])
		return math.cos(a) * (r + out * 0.12), levels[level] + up * 0.12, math.sin(a) * (r + out * 0.12)
	end
	for level = 2, #levels - 1 do
		for side = 0, sides - 1 do
			local shift = if level % 2 == 0 then 1 else 0
			local corners = {
				{ corner(level - 1, side + shift) },
				{ corner(level, side) },
				{ corner(level + 1, side + shift) },
				{ corner(level, side + 1) },
			}
			-- Leave a seam between them.
			local mx, my, mz = 0, 0, 0
			for _, at in corners do
				mx, my, mz = mx + at[1] / 4, my + at[2] / 4, mz + at[3] / 4
			end
			local ids = {}
			for index, at in corners do
				ids[index] =
					glass:Vertex(mx + (at[1] - mx) * 0.86, my + (at[2] - my) * 0.86, mz + (at[3] - mz) * 0.86)
			end
			glass:Quad(ids[1], ids[2], ids[3], ids[4], COLOURS[(side * 2 + level * 3) % 6 + 1], 1, 0)
		end
	end
	return {
		make.Craft.piece(glass:Plain("ball"), "SmoothPlastic", { transparency = 0.3, reflectance = 0.35 }),
	}
end

return Marks
