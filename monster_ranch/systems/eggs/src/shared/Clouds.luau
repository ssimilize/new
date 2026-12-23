--[[
	Clouds: the weather a flyer can fall through, one for each coat. A cell is a wreath of eight of these around an empty
	middle (World/Cell.luau), so the flyer and the egg stay in sight.

		toon/cloud_<coat>    about three studs wide; +z looks at the camera, +y away from the middle of the wreath
]]

type Any = any

local Clouds: { [string]: (Any) -> Any } = {}

-- Three balls that belong together; dark underneath.
local function puff(Shape: Any, colour: number, dark: number, bumps: { { number } }?): Any
	local cloud = Shape.new()
	for _, at in
		bumps or {
			{ -0.85, -0.15, 0, 1.5 },
			{ 0.8, -0.1, 0.1, 1.6 },
			{ 0, 0.4, 0, 2 },
			{ 0.05, -0.35, 0.35, 1.5 },
		}
	do
		cloud:Add(Shape.ball(Vector3.one * at[4], 2):Paint(colour), at[1], at[2], at[3])
	end
	return cloud:Paint(function(_, y)
		local t = math.clamp((y + 1.1) / 1.9, 0, 1)
		t = t * t * (3 - 2 * t)
		local out = 0
		for _, step in { 65536, 256, 1 } do
			local low, high = dark // step % 256, colour // step % 256
			out += math.floor(low + (high - low) * t + 0.5) * step
		end
		return out
	end)
end

local function slab(Shape: Any, outline: Any, thick: number, colour: number): Any
	return Shape.slab(outline, thick, { colour = colour })
end

local BOLT = {
	{ 0.18, 0.9 },
	{ -0.42, -0.08 },
	{ -0.04, -0.08 },
	{ -0.24, -0.95 },
	{ 0.44, 0.22 },
	{ 0.06, 0.22 },
	{ 0.42, 0.9 },
}

Clouds.thunder = function(make: Any)
	local Shape = make.Shape
	local cloud = puff(Shape, 0x7A74C4, 0x3A2F78)
	local bolt = slab(Shape, BOLT, 0.3, 0xFFE14D):Scale(1.15):Turn(0, 0, 8)
	local light = Shape.new():Add(bolt, 0.05, -0.55, 1.05)
	return { make.Craft.piece(cloud, "SmoothPlastic"), make.Craft.piece(light:Plain("box"), "Neon") }
end

Clouds.frost = function(make: Any)
	local Shape = make.Shape
	local cloud = puff(Shape, 0xFFFFFF, 0xA9DCF7)
	for index = 0, 4 do
		local long = 0.7 + 0.35 * math.sin(index * 2.4)
		cloud:Add(
			Shape.lathe({ { 0, -long }, { 0.17, 0.1 }, { 0, 0.2 } }, { sides = 5, colour = 0xD8F6FF }),
			-0.95 + index * 0.47,
			-0.85,
			0.35
		)
	end
	for arm = 0, 2 do
		cloud:Add(
			Shape.box(Vector3.new(1.5, 0.2, 0.16), { colour = 0x7CCBFF }):Turn(0, 0, arm * 60),
			0,
			0.3,
			1.12
		)
	end
	return { make.Craft.piece(cloud, "SmoothPlastic", { reflectance = 0.06 }) }
end

Clouds.rainbow = function(make: Any)
	local Shape = make.Shape
	local cloud = puff(
		Shape,
		0xFFFFFF,
		0xBFE6FF,
		{ { -1, -0.4, 0.2, 1.3 }, { 1, -0.4, 0.2, 1.3 }, { 0, -0.7, 0.3, 1.1 } }
	)
	for index, colour in { 0xFF5A6E, 0xFFA63D, 0xFFE14D, 0x5BE07A, 0x4FB4FF, 0xB97BFF } do
		local path = {}
		local r = 1.75 - index * 0.17
		for step = 0, 8 do
			local a = step / 8 * math.pi
			path[step + 1] = { math.cos(a) * r, math.sin(a) * r - 0.4, 0 }
		end
		cloud:Add(Shape.tube(path, 0.1, { sides = 4, smooth = 1, colour = colour }))
	end
	return { make.Craft.piece(cloud, "SmoothPlastic", { reflectance = 0.05 }) }
end

Clouds.golden = function(make: Any)
	local Shape = make.Shape
	local cloud = puff(Shape, 0xFFE9A0, 0xF0A22E)
	local sun = Shape.new():Add(slab(Shape, Shape.Outline.star(8, 0.95, 0.58), 0.24, 0xFFC21F), 0, 0.25, 1.05)
	return {
		make.Craft.piece(cloud, "SmoothPlastic"),
		make.Craft.piece(sun:Plain("ball"), "Foil", { reflectance = 0.25 }),
	}
end

Clouds.shadow = function(make: Any)
	local Shape = make.Shape
	local cloud = puff(Shape, 0x4A3B73, 0x1B1430)
	-- Smoke that curls away.
	cloud:Add(
		Shape.tube({ { 0.6, 0.8, 0 }, { 1.3, 1.3, 0 }, { 1.1, 1.9, 0 }, { 0.65, 1.7, 0 } }, { 0.42, 0.12 }, {
			sides = 5,
			smooth = 2,
			colour = 0x5D4A90,
		})
	)
	local eyes = Shape.new()
	for _, side in { -0.34, 0.34 } do
		eyes:Add(
			Shape.ball(Vector3.new(0.34, 0.52, 0.2), 1):Paint(0xD9A8FF):Turn(0, 0, side * 50),
			side,
			0.35,
			1
		)
	end
	return { make.Craft.piece(cloud, "SmoothPlastic"), make.Craft.piece(eyes:Plain("ball"), "Neon") }
end

Clouds.candy = function(make: Any)
	local Shape = make.Shape
	local cloud = puff(Shape, 0xFFB3DC, 0xFF6FB5)
	-- A lollipop in the cotton.
	cloud:Add(Shape.tube({ { 0.3, -0.4, 0.9 }, { 0.75, -1.5, 0.9 } }, 0.08, { sides = 5, colour = 0xFFFFFF }))
	local disc = Shape.lathe({ { 0, -0.12 }, { 0.62, -0.12 }, { 0.68, 0 }, { 0.62, 0.12 }, { 0, 0.12 } }, {
		sides = 14,
		colour = 0xFFFFFF,
	}):Turn(90, 0, 0)
	cloud:Add(disc, 0.1, 0.1, 1.05)
	local curl = {}
	for step = 0, 14 do
		local t = step / 14
		local a, r = t * 9, 0.55 * (1 - t * 0.9)
		curl[step + 1] = { math.cos(a) * r, math.sin(a) * r, 0 }
	end
	cloud:Add(Shape.tube(curl, 0.09, { sides = 4, smooth = 1, colour = 0x3FD6C0 }), 0.1, 0.1, 1.2)
	return { make.Craft.piece(cloud, "SmoothPlastic") }
end

Clouds.comet = function(make: Any)
	local Shape = make.Shape
	local cloud = puff(Shape, 0x5F7DFF, 0x2A2F8F)
	local light = Shape.new()
	for index, at in { { 0.35, 0.32 }, { 0, 0.44 }, { -0.35, 0.32 } } do
		light:Add(
			Shape.tube(
				{ { -0.2, at[1] * 0.6, 0 }, { -1.5 - 0.5 * (index % 2), at[1] * 1.4, 0 } },
				{ at[2] * 0.5, 0.03 },
				{
					sides = 4,
					colour = 0xFFB347,
				}
			),
			0.3,
			0.2,
			1
		)
	end
	light:Add(slab(Shape, Shape.Outline.star(5, 0.75, 0.36), 0.3, 0xFFF3C0):Turn(0, 0, 14), 0.45, 0.2, 1.1)
	return { make.Craft.piece(cloud, "SmoothPlastic"), make.Craft.piece(light:Plain("ball"), "Neon") }
end

Clouds.aurora = function(make: Any)
	local Shape = make.Shape
	local cloud = puff(
		Shape,
		0x35507F,
		0x1C2A52,
		{ { -0.8, -0.5, 0, 1.2 }, { 0.75, -0.5, 0, 1.3 }, { 0, -0.35, 0.1, 1.5 } }
	)
	-- Two curtains that wave above it.
	local light = Shape.new()
	for row, look in { { 0x22A67C, 0x2F7FB8, 0.45 }, { 0x6B45C9, 0xB0409A, -0.05 } } do
		local rows = {}
		for step = 0, 2 do
			rows[step] = {}
			for side = 0, 10 do
				local x = (-1.45 + side / 10 * 2.9) * (1 - 0.12 * step)
				rows[step][side] = light:Vertex(
					x,
					-0.45
						+ step
							* ((if row == 1 then 0.72 else 1) * (0.55 + 0.4 * math.sin(side / 10 * math.pi)) + 0.08 * math.sin(
								side * 1.7 + row
							)),
					look[3] + 0.26 * math.sin(side * 1.25 + row * 2)
				)
			end
		end
		for step = 1, 2 do
			for side = 1, 10 do
				local a, b, d, e =
					rows[step - 1][side - 1], rows[step - 1][side], rows[step][side], rows[step][side - 1]
				light:Quad(a, b, d, e, look[step], -1, 0)
				light:Quad(e, d, b, a, look[step], -1, 0)
			end
		end
	end
	return {
		make.Craft.piece(cloud, "SmoothPlastic"),
		make.Craft.piece(light:Plain("box"), "Neon", { transparency = 0.2 }),
	}
end

Clouds.ember = function(make: Any)
	local Shape = make.Shape
	local cloud = puff(Shape, 0x6B4650, 0xD9421F)
	local fire = Shape.new()
	for index, at in { { -0.75, -0.1, 0.8 }, { 0.05, 0.15, 1.15 }, { 0.8, -0.1, 0.75 } } do
		local flame = Shape.lathe({ { 0, -0.4 }, { 0.34, -0.1 }, { 0.26, 0.35 }, { 0, 1 } }, {
			sides = 6,
			smooth = 1,
			colour = if index == 2 then 0xFFD24D else 0xFF8A2E,
		})
		fire:Add(flame:Scale(at[3]):Bend(18 * (index - 2)), at[1], at[2] - 0.2, 0.95)
	end
	return { make.Craft.piece(cloud, "SmoothPlastic"), make.Craft.piece(fire:Plain("ball"), "Neon") }
end

Clouds.prism = function(make: Any)
	local Shape = make.Shape
	local glass = Shape.new()
	for index, colour in { 0xFF9DF0, 0xFFF3B8, 0x9DFFD8, 0x9DD8FF, 0xC9B0FF } do
		local lean = (index - 3) * 24
		local tall = 1.35 + 0.55 * math.abs(math.sin(index * 1.9))
		local stone = Shape.lathe({ { 0, -0.5 }, { 0.42, -0.2 }, { 0.42, tall - 0.5 }, { 0, tall } }, {
			sides = 5,
			colour = colour,
		})
		glass:Add(stone:Turn(0, index * 30, -lean), (index - 3) * 0.42, -0.35, 0.18 * (index % 2))
	end
	return { make.Craft.piece(glass, "SmoothPlastic", { transparency = 0.12, reflectance = 0.3 }) }
end

return Clouds
