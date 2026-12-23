-- What a flight through Neon Stage meets: star, ring, glow ring of the dive, the amp that whistles, nest, weather. All face +z.
local Lux = require(script.Parent.Parent.Lux)

return {
	-- 3.4 studs across: gold with a rim of light and a face that sings along.
	["neon/star"] = function(make)
		local Shape = make.Shape
		local star = Shape.slab(
			Shape.Outline.star(5, 1.62, 0.92, 0.55),
			0.5,
			{ puff = 0.55, rings = 3, colour = 0xFFC62E }
		)
		star:Paint(function(_, y, _, _, _, nz)
			return Shape.Colour.mix(0xFF8A2A, 0xFFE46A, math.clamp(0.5 + y * 0.35 + math.abs(nz) * 0.2, 0, 1))
		end)
		star:Calm(0.8)
		Lux.face(
			Shape,
			star,
			star,
			{ size = 0.5, apart = 0.42, y = 0.16, mouth = "sing", wide = 0.42, low = 0.36, iris = 0x7A3A10 }
		)
		local outline = Shape.Outline.star(5, 1.95, 1.16, 0.55)
		local points = {}
		for i, p in outline do
			points[i] = { p[1], p[2], 0 }
		end
		local rim = Lux.neon(Shape, points, 0.17, { colour = Lux.PINK, closed = true, sides = 6 })
		return Lux.with(make, star, rim)
	end,

	-- A ring that is a note: 8 studs across, its flag waves above it. The crowd sings it back.
	["neon/ring"] = function(make)
		local Shape = make.Shape
		local light =
			Lux.neon(Shape, Lux.ring(3.95, 32), 0.34, { colour = Lux.CYAN, closed = true, sides = 8 })
		light:Add(
			Lux.neon(Shape, Lux.ring(3.2, 28, -0.2), 0.12, { colour = Lux.PINK, closed = true, sides = 4 })
		)
		-- Stem and flag of the note, standing on the right edge.
		light:Add(
			Lux.neon(Shape, { { 3.95, 0.4, 0 }, { 3.95, 7.6, 0 } }, 0.3, { colour = Lux.CYAN, sides = 8 })
		)
		light:Add(
			Lux.neon(
				Shape,
				{ { 3.95, 7.5, 0 }, { 4.7, 6.3, 0.2 }, { 6.1, 5.4, 0.3 }, { 6.2, 3.9, 0.2 } },
				function(t)
					return 0.52 * (1 - t) + 0.12
				end,
				{ colour = Lux.CYAN, sides = 8, smooth = 3 }
			)
		)
		local body = Shape.tube(
			Lux.ring(3.95, 28, -0.34),
			0.42,
			{ closed = true, smooth = 1, sides = 5, colour = Lux.BODY }
		)
		return Lux.with(make, Lux.body(body), light)
	end,

	-- The glow ring of the dive: arrows of light that run into it. 9 studs across.
	["neon/glow"] = function(make)
		local Shape = make.Shape
		local light = Lux.neon(Shape, Lux.ring(3.7, 32), 0.3, { colour = Lux.GOLD, closed = true, sides = 8 })
		for i = 0, 7 do
			local a = i / 8 * 360
			local r = math.rad(a)
			local arrow = Lux.neon(Shape, { { -0.75, 0.5, 0 }, { 0, -0.42, 0 }, { 0.75, 0.5, 0 } }, 0.2, {
				colour = if i % 2 == 0 then Lux.PINK else Lux.CYAN,
				sides = 4,
				smooth = 1,
			})
			light:Add(arrow:Turn(0, 0, a - 90), math.cos(r) * 5.2, math.sin(r) * 5.2, 0)
		end
		local body = Shape.tube(
			Lux.ring(3.7, 28, -0.3),
			0.55,
			{ closed = true, smooth = 1, sides = 5, colour = Lux.BODY }
		)
		return Lux.with(make, Lux.body(body), light)
	end,

	-- In the way: a small amp that whistles and is cross about it. Radius 3.
	["neon/amp"] = function(make)
		local Shape = make.Shape
		local box = Shape.box(
			Vector3.new(5.4, 4.9, 3.4),
			{ round = 1, steps = 2, cells = 3, bulge = 0.35, colour = 0xD8283C }
		)
		box:Paint(function(_, y)
			return Shape.Colour.mix(0xB01038, 0xFF5548, math.clamp(0.5 + y / 5, 0, 1))
		end)
		box:Calm(0.5)
		local more = Shape.new()
		Lux.face(Shape, box, more, {
			size = 1.25,
			apart = 1.1,
			y = 0.85,
			mouth = false,
			iris = 0xFFB02E,
			cheeks = false,
			lift = 0.08,
		})
		for side = -1, 1, 2 do -- brows
			Lux.on(
				box,
				Lux.line(Shape, { { -0.8, -side * 0.34 }, { 0.8, side * 0.34 } }, 0.38),
				side * 1.1,
				1.75,
				more,
				0.24
			)
		end
		-- The mouth is the loudspeaker.
		Lux.on(box, Lux.disc(Shape, 3, 1.9, Lux.INK, 24), 0, -1.05, more, 0.08)
		for k = -1, 1 do
			Lux.on(
				box,
				Lux.line(Shape, { { k * 0.75, -0.62 }, { k * 0.75, 0.62 } }, 0.24, 0xFFE3EC),
				0,
				-1.05,
				more,
				0.2
			)
		end
		more:Add(
			Shape.tube(
				{ { -1.7, 2.5, 0 }, { -1.4, 3.35, 0 }, { 1.4, 3.35, 0 }, { 1.7, 2.5, 0 } },
				0.26,
				{ sides = 6, smooth = 2, colour = Lux.INK }
			)
		)
		-- What it says.
		local light = Shape.new()
		for side = -1, 1, 2 do
			light:Add(Lux.neon(Shape, {
				{ side * 3.3, 1.5, 0 },
				{ side * 4.3, 0.7, 0 },
				{ side * 3.6, 0, 0 },
				{ side * 4.7, -1.1, 0 },
			}, 0.17, { colour = 0xFF5A3C, sides = 5 }))
		end
		return Lux.with(make, box, light, more)
	end,

	-- A nest: a drum on its side, soft inside, sticks in its rim. 7 studs across, its bowl at 1.2.
	["neon/nest"] = function(make)
		local Shape = make.Shape
		local drum = Shape.lathe({
			{ 0, 0.1 },
			{ 2.5, 0 },
			{ 3.1, 0.35 },
			{ 3.35, 1.2 },
			{ 3.35, 2.1 },
			{ 3.05, 2.35 },
			{ 2.6, 2.1 },
			{ 2.1, 1.45 },
			{ 0, 1.1 },
		}, { sides = 24, smooth = 1, colour = 0x5A2BC8 })
		drum:Paint(0xFFD0EA, function(x, y, z, _, ny)
			return ny > 0.35 and x * x + z * z < 8.4 and y > 0.8
		end)
		Lux.lit(drum, function(x, y, z)
			local r = math.sqrt(x * x + z * z)
			return math.min(math.abs(y - 0.5), math.abs(y - 1.95)) + math.max(0, 3 - r)
		end, Lux.PINK, 0.7)
		drum:Calm(0.5)
		local light = Shape.new()
		light:Add(
			Lux.neon(
				Shape,
				Lux.belt(3.36, 24, 0.5),
				0.15,
				{ colour = Lux.PINK, closed = true, sides = 5, out = Lux.outward }
			)
		)
		light:Add(
			Lux.neon(
				Shape,
				Lux.belt(3.45, 24, 1.95),
				0.15,
				{ colour = Lux.CYAN, closed = true, sides = 5, out = Lux.outward }
			)
		)
		for i = 0, 7 do -- the cords of the drum
			local a = i / 8 * 2 * math.pi
			local b = a + math.pi / 8
			drum:Add(Shape.tube({
				{ math.cos(a) * 3.45, 1.85, math.sin(a) * 3.45 },
				{ math.cos(b) * 3.35, 0.6, math.sin(b) * 3.35 },
				{ math.cos(a + math.pi / 4) * 3.45, 1.85, math.sin(a + math.pi / 4) * 3.45 },
			}, 0.09, { sides = 3, colour = Lux.GOLD }):Minor())
		end
		return Lux.with(make, drum, light)
	end,

	-- The weather beside the way, before eggs dresses it: notes that go round. Radius 5.
	["neon/cell"] = function(make)
		local Shape = make.Shape
		local light = Shape.new()
		for i = 0, 4 do
			local a = i / 5 * 2 * math.pi
			local colour = ({ Lux.PINK, Lux.CYAN, Lux.GOLD, Lux.PURPLE, Lux.CYAN })[i + 1]
			local note = Shape.ball(Vector3.new(1.5, 1.15, 0.9), 2):Paint(function(_, _, _, _, _, nz)
				return Shape.Colour.mix(colour, 0xFFFFFF, math.clamp((nz - 0.55) * 1.6, 0, 0.8))
			end)
			note:Add(
				Lux.neon(
					Shape,
					{ { 0.62, 0.1, 0 }, { 0.62, 2.6, 0 }, { 1.5, 1.9, 0 } },
					0.16,
					{ colour = colour, sides = 5 }
				)
			)
			light:Add(
				note:Turn(0, 0, -14 + i * 9),
				math.cos(a) * 3.5,
				math.sin(a) * 3.5 - 0.6,
				math.sin(a * 2) * 0.8
			)
		end
		return { make.Craft.piece(light, "Neon", { light = true }) }
	end,
}
