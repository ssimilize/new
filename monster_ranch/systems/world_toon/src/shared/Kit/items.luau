-- What a flight through Toon Meadows meets: star, ring, glow ring of the dive, the grumpy cloud, nest and weather cell.
-- All of them face +z and wear a white rim outside their ink line, so that they stand out before any background.
local Ink = require(script.Parent.Parent.Ink)

return {
	-- 3.4 studs across: caught within 3 studs.
	["toon/star"] = function(make)
		local Shape = make.Shape
		local star = Shape.slab(
			Shape.Outline.star(5, 1.75, 0.98, 0.75),
			0.5,
			{ puff = 0.62, rings = 2, colour = Ink.GOLD }
		)
		star:Split(function(x, y)
			return y * 0.9 - x * 0.35 - 0.62
		end, 0xFFE46B)
		local face = Shape.new()
		for _, side in { -1, 1 } do
			Ink.on(star, Ink.disc(Shape, 0.27, 0.46, Ink.INK, 10):Minor(), side * 0.42, 0.18, face, 0.08)
			Ink.on(star, Ink.disc(Shape, 0.34, 0.2, 0xFF9A5A, 8):Minor(), side * 0.74, -0.16, face, 0.07)
		end
		local z = star:Front(0, -0.2)
		face:Add(Ink.line(Shape, { { -0.2, 0 }, { 0, -0.13 }, { 0.2, 0 } }, 0.07), 0, -0.2, z + 0.08)
		-- The body is light, the ink and the face are not.
		face:Hull(0.11, Ink.INK, { of = star, uneven = 0.3, below = 0.3 })
		face:Hull(0.22, 0xFFFFFF, { of = star, uneven = 0, below = 0 })
		return { make.Craft.piece(star, "Neon", { light = true }), make.Craft.piece(face, "SmoothPlastic") }
	end,

	-- A hoop as big as a door: 8 studs across, striped like a circus ring, three little stars on it.
	["toon/ring"] = function(make)
		local Shape, c = make.Shape, make.colours
		local ring = Shape.tube(
			Ink.ring(22, function(a)
				return 3.95 + 0.07 * math.sin(a * 5 + 1)
			end),
			function(t)
				return 0.5 + 0.07 * math.sin(t * 10 * math.pi)
			end,
			{ closed = true, sides = 5, smooth = 1, colour = c.accent }
		)
		ring:Split(function(x, y, z)
			return math.sin(math.atan2(y, x) * 8 + z * 0.9 + math.sqrt(x * x + y * y) * 0.5)
		end, 0xFFFDF5)
		local plain = ring:Clone()
		local pieces = make.Craft.toon(
			ring,
			{ unit = 7, line = 0.13, strokes = 0, level = -0.05, shine = false, shade = 0.26 }
		)
		Ink.sticker(pieces, plain, 0.13, 0.12)
		return pieces
	end,

	-- The glow ring of the dive: a sunflower of light one falls through, 9 studs across.
	["toon/glow"] = function(make)
		local Shape = make.Shape
		local petals = Shape.new()
		local petal = Shape.slab(Shape.Outline.leaf(2.3, 1.85, 4), 0.26, { colour = 0xFFB52E }):Bend(24, 90)
		for i = 0, 11 do
			local a = i / 12 * 360
			local r = math.rad(a)
			local one = petal:Clone()
			if i % 2 == 1 then
				one:Paint(0xFF7A3D):Scale(0.86)
			end
			petals:Add(one:Turn(0, 0, a - 90), math.cos(r) * 4.35, math.sin(r) * 4.35, 0)
		end
		local pieces = make.Craft.toon(
			petals:Minor(),
			{ unit = 7, line = 0.11, strokes = 0, shine = false, level = -0.2 }
		)
		local light = Shape.tube(
			Ink.ring(18, function()
				return 4.1
			end),
			0.42,
			{ closed = true, sides = 6, smooth = 2, colour = 0xFFD95A }
		)
		return make.Craft.pieces(pieces, { make.Craft.piece(light, "Neon", { light = true }) })
	end,

	-- In the way: a small thundercloud that is in a very bad mood. Radius 3.
	["toon/cloud"] = function(make)
		local Shape = make.Shape
		local cloud = Shape.bunch({
			{ 0, 0.1, 0, 2.05 },
			{ 1.75, -0.35, 0.1, 1.4 },
			{ -1.75, -0.35, 0.05, 1.45 },
			{ 0.85, 1.25, -0.2, 1.25 },
			{ -0.75, 1.4, -0.1, 1.35 },
		}, { detail = 3, colour = 0x8A7BE8 })
		cloud:Flat(-1.45)
		local plain = cloud:Clone()
		local face = Shape.new()
		for _, side in { -1, 1 } do
			Ink.on(
				plain,
				Ink.eye(Shape, 0.95, { look = { -side * 0.5, -0.2 } }),
				side * 0.72,
				0.25,
				face,
				0.12
			)
			face:Add(
				Shape.box(Vector3.new(1.35, 0.34, 0.3), { round = 0.12, colour = Ink.INK })
					:Turn(0, side * 10, side * 24)
					:Minor()
					:Calm(0.9),
				side * 0.72,
				1.05,
				2.1
			)
			Ink.on(plain, Ink.disc(Shape, 0.62, 0.4, 0xFF6F9A, 9):Minor(), side * 1.35, -0.6, face, 0.12)
		end
		face:Add(
			Ink.line(Shape, { { -0.55, -0.26 }, { -0.25, 0.02 }, { 0.2, 0.05 }, { 0.6, -0.3 } }, 0.13),
			0,
			-0.72,
			2.12
		)
		local bolt = Shape.slab({
			{ 0.3, 0.9 },
			{ -0.62, -0.1 },
			{ -0.08, -0.1 },
			{ -0.42, -1.05 },
			{ 0.6, 0.18 },
			{ 0.06, 0.18 },
			{ 0.5, 0.9 },
		}, 0.4, { round = 0.1, steps = 1, colour = Ink.GOLD }):Minor()
		cloud:Add(bolt, 0.9, -2.1, 0.2)
		cloud:Add(bolt:Clone():Scale(0.75):Mirror("x"), -1.05, -1.95, 0.1)
		local pieces = make.Craft.toon(
			cloud,
			{ unit = 5, line = 0.15, strokes = 0, seed = 4, shine = false, shade = 0.3, level = 0 }
		)
		Ink.sticker(pieces, plain, 0.16, 0.13)
		pieces[1].shape:Add(face)
		return pieces
	end,

	-- A nest that somebody loves: twigs, a feather bed, a flower. 7 studs across, its bowl at height 1.2.
	["toon/nest"] = function(make)
		local Shape, c = make.Shape, make.colours
		local nest = Shape.lathe({
			{ 0, 0.15 },
			{ 1.6, 0 },
			{ 2.9, 0.75 },
			{ 3.35, 1.75 },
			{ 3, 2.3 },
			{ 2.35, 1.95 },
			{ 1.9, 1.3 },
			{ 0, 1.05 },
		}, {
			sides = 11,
			colour = 0xD69A54,
			wave = function(a, t)
				return 1 + 0.045 * math.sin(a * 7 + t * 9)
			end,
		})
		nest:Split(function(x, y, z)
			return math.sin(y * 7.5 + math.sin(math.atan2(z, x) * 5) * 0.9) - 0.35
		end, 0xA9672F)
		nest:Paint(0xFFF7E4, function(x, y, z, _, ny)
			return ny > 0.2 and x * x + z * z < 5.2 and y > 0.9
		end)
		local twig = Shape.tube(
			{ { -1.5, 0, 0 }, { 0, 0.28, 0 }, { 1.7, -0.1, 0 } },
			0.2,
			{ sides = 4, smooth = 1, colour = 0xB5703F }
		):Minor()
		for i = 0, 4 do
			local a = i / 5 * 2 * math.pi
			nest:Add(
				twig:Clone():Turn(0, 90 - math.deg(a) + (i % 2 * 40 - 20), (i % 3 - 1) * 16),
				math.cos(a) * 3.15,
				1 + 0.5 * (i % 3),
				math.sin(a) * 3.15
			)
		end
		local flower =
			Shape.slab(Shape.Outline.gear(5, 0.85, 0.42), 0.3, { round = 0.1, steps = 1, colour = c.accent })
				:Minor()
		flower:Add(Shape.ball(0.6, 2):Paint(Ink.GOLD):Minor(), 0, 0, 0.2)
		nest:Add(flower:Turn(-30, 24, 0), 1.35, 1.9, 2.9)
		return make.Craft.toon(nest, { unit = 5.5, line = 0.12, strokes = 0, shine = false })
	end,

	-- The weather beside the way, before eggs dresses it: a wreath of little clouds that chase each other. Radius 5.
	["toon/cell"] = function(make)
		local Shape, c = make.Shape, make.colours
		local balls = {}
		for i = 0, 7 do
			local a = i / 8 * 2 * math.pi
			local r = 1.15 + 0.75 * i / 8
			table.insert(balls, { math.cos(a) * 4.5, math.sin(a) * 4.5, 0.4 * math.sin(a * 3), r })
		end
		local wreath = Shape.bunch(balls, { detail = 2, colour = 0xFFFFFF })
		wreath:Paint(function(x, y, _, _, _, _, colour)
			local share = (math.atan2(y, x) / math.pi + 1) / 2
			return Shape.Colour.mix(colour, c.second, 0.55 * (1 - math.abs(share * 2 - 1)))
		end)
		return make.Craft.toon(
			wreath,
			{ unit = 7, line = 0.18, strokes = 0, shade = 0.22, level = -0.05, shine = false }
		)
	end,
}
