-- What a flight through the temple meets: star, ring, glow ring of the dive, the vase in the way, nest, weather. All face +z.
local Marble = require(script.Parent.Parent.Marble)

local TAU = 2 * math.pi

return {
	-- 3.4 studs across: a star of gold with a laurel twig on its brow.
	["temple/star"] = function(make)
		local Shape = make.Shape
		local star = Shape.slab(
			Shape.Outline.star(5, 1.75, 1, 0.55),
			0.55,
			{ puff = 0.6, rings = 3, colour = Marble.GOLD }
		)
		star:Paint(function(_, y, _, _, _, nz)
			return Shape.Colour.mix(0xFF8F1E, 0xFFE66E, math.clamp(0.5 + y * 0.35 + math.abs(nz) * 0.2, 0, 1))
		end)
		star:Calm(0.8)
		local more = Shape.new()
		Marble.face(Shape, star, more, {
			size = 0.52,
			apart = 0.42,
			y = 0.18,
			mouth = "smile",
			wide = 0.4,
			low = 0.5,
			iris = 0x7A3A10,
			points = 12,
			cheek = 0xFF9A5A,
		})
		for side = -1, 1, 2 do
			for i = 0, 2 do
				local leaf = Marble.leaf(Shape, 0.8, 0.42, Marble.LEAF)
				more:Add(
					leaf:Turn(0, 0, -side * (62 - i * 26)),
					side * (0.2 + i * 0.32),
					0.92 - i * 0.12,
					0.42
				)
			end
		end
		return Marble.with(make, star, more)
	end,

	-- The ring one flies through: a wreath of laurel around a ring of gold, 8 studs across.
	["temple/ring"] = function(make)
		local Shape = make.Shape
		local points = {}
		for i = 0, 27 do
			local a = i / 28 * TAU
			points[i + 1] = { math.cos(a) * 3.9, math.sin(a) * 3.9, 0 }
		end
		local ring = Shape.tube(points, 0.4, { sides = 7, closed = true, smooth = 1, colour = Marble.GOLD })
		local wreath = Marble.wreath(Shape, 4, 6, 2.5, { open = 2.85, colours = { 0x4FB04C, 0x86CF4A } })
		for _, a in { 0.4, 1.3, 1.85, 2.75, 3.7, 5.6 } do -- berries
			ring:Add(Shape.ball(0.85, 2):Paint(Marble.RED), math.cos(a) * 4.1, math.sin(a) * 4.1, 0.5)
		end
		return Marble.with(make, Marble.stone(ring, { deep = 0.45 }), Marble.stone(wreath, { deep = 0.4 }))
	end,

	-- The glow ring of the dive: a sun with a hole, its rays run into it. 9 studs across.
	["temple/glow"] = function(make)
		local Shape = make.Shape
		local points = {}
		for i = 0, 31 do
			local a = i / 32 * TAU
			points[i + 1] = { math.cos(a) * 3.7, math.sin(a) * 3.7, 0 }
		end
		local light = Shape.tube(points, 0.36, { sides = 8, closed = true, smooth = 1, colour = 0xFFD23E })
		local rays = Shape.new()
		for i = 0, 11 do
			local a = i / 12 * TAU
			local long = if i % 2 == 0 then 2.1 else 1.4
			local ray = Shape.slab(
				{ { -0.55, 0 }, { 0.55, 0 }, { 0, long } },
				0.4,
				{ colour = if i % 2 == 0 then 0xFFA51F else 0xFFE07A }
			)
			rays:Add(ray:Turn(0, 0, math.deg(a) - 90), math.cos(a) * 4.2, math.sin(a) * 4.2, 0)
		end
		return {
			make.Craft.piece(rays:Calm(0.8), "Plaster", { tile = false }),
			make.Craft.piece(light, "Neon", { light = true }),
		}
	end,

	-- In the way: a vase that is fed up. Its handles are its fists. Radius 3.
	["temple/vase"] = function(make)
		local Shape = make.Shape
		local vase = Shape.lathe({
			{ 0, -3.3 },
			{ 1.3, -3.3 },
			{ 1.2, -2.8 },
			{ 2.5, -1.2 },
			{ 2.9, 0.4 },
			{ 2.3, 1.8 },
			{ 1.3, 2.5 },
			{ 1.3, 2.9 },
			{ 1.9, 3.3 },
			{ 1.5, 3.4 },
			{ 0, 2.9 },
		}, { sides = 18, smooth = 2, colour = 0xE2572E })
		vase:Split(function(_, y)
			return y - 2.1
		end, function()
			return 0x2E2348
		end)
		vase:Split(function(_, y)
			return -1.75 - y
		end, function()
			return 0x2E2348
		end)
		Marble.stone(vase, { calm = 0.6, deep = 0.5 })
		local more = Shape.new()
		Marble.face(Shape, vase, more, {
			size = 1.35,
			apart = 0.95,
			y = 0.75,
			iris = 0xFFB02E,
			mouth = false,
			cheeks = false,
			lift = 0.08,
		})
		for side = -1, 1, 2 do
			Marble.on(
				vase,
				Marble.line(Shape, { { -0.85, side * 0.36 }, { 0.85, -side * 0.36 } }, 0.42, 0x2E2348),
				side * 1,
				1.7,
				more,
				0.24
			)
			more:Add(Shape.tube({
				{ side * 1.5, 2.7, 0 },
				{ side * 3.6, 2.6, 0.2 },
				{ side * 3.9, 0.9, 0.4 },
				{ side * 2.7, 0.2, 0.2 },
			}, 0.4, { sides = 7, smooth = 3, colour = 0x2E2348 }))
		end
		Marble.on(
			vase,
			Marble.line(
				Shape,
				{ { -0.8, -0.3 }, { -0.3, 0.12 }, { 0.3, 0.12 }, { 0.8, -0.3 } },
				0.3,
				0x2E2348
			),
			0,
			-0.75,
			more,
			0.1
		)
		return Marble.with(make, vase, more)
	end,

	-- A nest: a capital turned into a bowl, laurel inside. 7 studs across, its bowl at 1.2.
	["temple/nest"] = function(make)
		local Shape = make.Shape
		local bowl = Shape.lathe({
			{ 0, 0 },
			{ 2.2, 0, true },
			{ 2.3, 0.5 },
			{ 3.1, 1.3 },
			{ 3.5, 1.9, true },
			{ 3.5, 2.5, true },
			{ 2.8, 2.5 },
			{ 2.1, 1.45 },
			{ 0, 1.1 },
		}, { sides = 22, smooth = 1, colour = Marble.WHITE })
		bowl:Split(function(_, y)
			return y - 2
		end, function(_, _, _, _, ny)
			return if ny > 0.4 then 0xFFE7B0 else Marble.GOLD
		end)
		Marble.stone(bowl)
		local more = Shape.new()
		for i = 0, 12 do
			local a = i / 13 * TAU
			local leaf = Marble.leaf(Shape, 2, 0.95, if i % 2 == 0 then Marble.LEAF else 0x8CCB4C)
			more:Add(
				leaf:Turn(-52, 0, 0):Turn(0, 90 - math.deg(a), 0),
				math.cos(a) * 2.5,
				2.2,
				math.sin(a) * 2.5
			)
		end
		return Marble.with(make, bowl, more)
	end,

	-- The weather beside the way, before eggs dresses it: small bolts that go round. Radius 5.
	["temple/cell"] = function(make)
		local Shape = make.Shape
		local out = Shape.new()
		for i = 0, 4 do
			local a = i / 5 * TAU
			out:Add(
				Marble.bolt(Shape, 3.4, 1.5, 0.45):Move(0, -1.7, 0):Turn(0, 0, -20 + i * 11),
				math.cos(a) * 3.4,
				math.sin(a) * 3.4,
				math.sin(a * 2)
			)
		end
		return Marble.with(make, out:Calm(0.8))
	end,
}
