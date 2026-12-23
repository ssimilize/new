--[[
	What a flight brings along itself: the scarf as a parachute, the ring on the pad, a gust, the mouth of a black hole,
	the rocket's tail, a plain egg for a ranch without the eggs, and simple items for a sky without worlds.
	Everything faces +z.
]]

local RED, CREAM, GOLD = 0xFF4D54, 0xFFF7E2, 0xFFCF38

local function circle(radius: number, count: number): { { number } }
	local points = {}
	for index = 1, count do
		local a = index / count * 2 * math.pi
		points[index] = { math.cos(a) * radius, math.sin(a) * radius, 0 }
	end
	return points
end

local function hoop(make, radius: number, thick: number, colour: number, sides: number?)
	return make.Shape.tube(
		circle(radius, sides or 24),
		thick,
		{ closed = true, sides = 6, smooth = 1, colour = colour }
	)
end

return {
	-- The scarf, blown open: 12 studs across, eight gores in two colours. Its pivot is where the lines meet, 8 below.
	["flight/canopy"] = function(make)
		local Shape = make.Shape
		local dome = Shape.lathe({
			{ 0, 4.4 },
			{ 2.4, 4.1 },
			{ 4.6, 2.9 },
			{ 5.9, 0.9 },
			{ 6, 0, true },
			{ 5.5, 0.3 },
			{ 4.2, 2.2 },
			{ 2.2, 3.4 },
			{ 0, 3.7 },
		}, {
			sides = 24,
			smooth = 2,
			colour = RED,
			wave = function(angle)
				return 1 + 0.05 * math.cos(angle * 8)
			end,
		})
		dome:Split(function(x, _, z)
			return math.sin(math.atan2(z, x) * 4)
		end, CREAM)
		dome:Move(0, 8, 0)
		for index = 0, 5 do
			local a = index / 6 * 2 * math.pi
			dome:Add(
				Shape.tube(
					{ { 0, 0, 0 }, { math.cos(a) * 5.7, 8.2, math.sin(a) * 5.7 } },
					0.07,
					{ sides = 3, colour = CREAM }
				):Minor()
			)
		end
		return make.Craft.toon(dome, { unit = 11, line = 0.16, strokes = 0, shine = false })
	end,
	["flight/target"] = function(make)
		return { make.Craft.piece(hoop(make, 5, 0.3, GOLD, 28), "Neon", { light = true }) }
	end,
	-- What opens around the flyer at every catch.
	["flight/pop"] = function(make)
		return {
			make.Craft.piece(
				hoop(make, 4, 0.08, 0xFFE27A, 24),
				"Neon",
				{ light = true, transparency = 0.45 }
			),
		}
	end,
	["flight/gust"] = function(make)
		return {
			make.Craft.piece(
				hoop(make, 4.6, 0.22, 0xE9FBFF, 20),
				"Neon",
				{ light = true, transparency = 0.25 }
			),
		}
	end,
	["flight/hole"] = function(make)
		local Shape = make.Shape
		local ball = Shape.ball(6, 6):Paint(0x140A2E)
		local disc = hoop(make, 4.6, 0.75, 0xB46BFF, 28):Scale(1, 1, 0.3)
		disc:Add(hoop(make, 5.9, 0.3, 0xFF7AE0, 28):Scale(1, 1, 0.3))
		disc:Split(function(x, y)
			return math.sin(math.atan2(y, x) * 3 + math.sqrt(x * x + y * y) * 1.6)
		end, 0xFFD9FF)
		return { make.Craft.piece(ball, "SmoothPlastic"), make.Craft.piece(disc, "Neon", { light = true }) }
	end,
	-- The tiny planet one flies around: sea, land, a wood, one house with a red roof, a snow cap. It rolls along x.
	["flight/planet"] = function(make)
		local Shape = make.Shape
		local ball = Shape.ball(13, 4):Paint(0x58C4F2)
		ball:Split(function(x, y, z)
			return math.sin(x * 0.45 + 1) + math.sin(y * 0.5) * math.sin(z * 0.42 + 2) + 0.25
		end, 0x7ED957)
		ball:Split(function(x)
			return x - 5.6
		end, 0xFFFFFF)
		-- { around, aside, kind }: a place on the surface
		local function set(thing, around: number, aside: number)
			thing:Move(0, 6.2, 0):Turn(0, 0, aside):Turn(around, 0, 0)
			ball:Add(thing, 0, 0, 0)
		end
		for index, place in
			{
				{ 20, 8 },
				{ 34, -14 },
				{ 47, 10 },
				{ 130, -20 },
				{ 150, 6 },
				{ 215, 18 },
				{ 236, -6 },
				{ 300, -16 },
				{ 322, 14 },
			}
		do
			local high = 2.6 + index % 3 * 0.6
			local tree = Shape.lathe(
				{ { 0, 0 }, { 0.3, 0 }, { 0.3, 0.8, true }, { 1.15, 0.8, true }, { 0, high } },
				{ sides = 7, colour = 0x2FA35A }
			)
			set(tree, place[1], place[2])
		end
		local house = Shape.box(Vector3.new(2.2, 1.8, 2), { colour = 0xFFF1D0 }):Move(0, 0.9, 0)
		house:Add(
			Shape.lathe({ { 0, 0 }, { 2, 0, true }, { 0, 1.7 } }, { sides = 4, colour = RED }):Turn(0, 45, 0),
			0,
			1.7,
			0
		)
		set(house, 90, 0)
		return make.Craft.toon(ball, { unit = 13, strokes = 0, shine = false })
	end,
	["flight/egg"] = function(make)
		local Shape, c = make.Shape, make.colours
		local egg = Shape.lathe({
			{ 0, -1.7 },
			{ 0.85, -1.5 },
			{ 1.4, -0.7 },
			{ 1.45, 0.1 },
			{ 1.1, 1.1 },
			{ 0.5, 1.75 },
			{ 0, 1.9 },
		}, { sides = 18, smooth = 2, colour = CREAM })
		egg:Split(function(x, y, z)
			return 0.32 - math.abs(y - 0.1 - 0.22 * math.sin(math.atan2(z, x) * 5))
		end, c.accent)
		egg:Split(function(x, y, z)
			return math.sin(x * 3.4 + 1) * math.sin(y * 3.1) * math.sin(z * 3.2 + 0.6) - 0.5
		end, c.second)
		return make.Craft.toon(egg, { unit = 3.4, strokes = 1 })
	end,
	["flight/star"] = function(make)
		local Shape = make.Shape
		local star =
			Shape.slab(Shape.Outline.star(5, 1.75, 0.95, 0.7), 0.5, { puff = 0.5, rings = 2, colour = GOLD })
		return { make.Craft.piece(star, "Neon", { light = true }) }
	end,
	["flight/ring"] = function(make)
		return make.Craft.toon(
			hoop(make, 3.95, 0.5, make.colours.accent),
			{ unit = 7, strokes = 0, shine = false }
		)
	end,
	["flight/glow"] = function(make)
		return { make.Craft.piece(hoop(make, 4.2, 0.5, 0xFFD95A), "Neon", { light = true }) }
	end,
	["flight/hazard"] = function(make)
		local ball = make.Shape.ball(6, 5):Paint(0x7A6CE0):Lumps(0.6, 2, 3)
		return make.Craft.toon(ball, { unit = 5, strokes = 0, shine = false })
	end,
	["flight/nest"] = function(make)
		local nest = make.Shape.lathe(
			{ { 0, 0 }, { 2.4, 0.2 }, { 3.3, 1.6 }, { 2.9, 2.2 }, { 1.8, 1.1 }, { 0, 0.9 } },
			{ sides = 12, colour = 0xC98B49 }
		)
		return make.Craft.toon(nest, { unit = 5, strokes = 0, shine = false })
	end,
	["flight/cell"] = function(make)
		return {
			make.Craft.piece(
				hoop(make, 4.5, 0.9, 0xDDF3FF, 16),
				"Neon",
				{ light = true, transparency = 0.2 }
			),
		}
	end,
}
