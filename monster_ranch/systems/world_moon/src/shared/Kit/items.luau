-- What a flight over the Moon meets: star, ring, glow ring of the dive, the meteor, nest and weather cell.
-- Before a black sky everything carries its own light: warm is good, orange with teeth is not. All face +z.
local Stone = require(script.Parent.Parent.Stone)

return {
	-- 3.4 studs across. A star biscuit fresh from the oven: it glows, its icing does not.
	["moon/star"] = function(make)
		local Shape = make.Shape
		local star = Shape.slab(
			Shape.Outline.star(5, 1.8, 1.0, 0.7),
			0.5,
			{ puff = 0.6, rings = 2, colour = 0xFFD23A }
		)
		star:Split(function(x, y)
			return y * 0.9 - x * 0.35 - 0.62
		end, 0xFFE98A)
		local face = Shape.new()
		face:Add(Stone.face(Shape, star, 0, 0.16, 0.86, "glad", { cheeks = 0xFF9A5A, lift = 0.08 }))
		face:Hull(0.13, 0x9A4B1E, { of = star, uneven = 0.2, below = 0.2 })
		face:Hull(0.25, 0xFFFFFF, { of = star, uneven = 0, below = 0 })
		return { make.Craft.piece(star, "Neon", { light = true }), make.Craft.piece(face, "SmoothPlastic") }
	end,

	-- A hoop 8 studs across: a month in stone. Eight little moons, from new to full and back, on a thread of light.
	["moon/ring"] = function(make)
		local Shape = make.Shape
		local hoop = Shape.tube(
			Stone.ring(16, 3.95),
			0.34,
			{ closed = true, sides = 5, smooth = 1, colour = 0xCBD3F2 }
		)
		local light = Shape.tube(
			Stone.ring(16, 3.52),
			0.13,
			{ closed = true, sides = 4, smooth = 1, colour = Stone.BLUE }
		)
		for i = 0, 7 do
			local a = i / 8 * 2 * math.pi + math.pi / 2
			local x, y = math.cos(a) * 3.95, math.sin(a) * 3.95
			local moon = Shape.ball(1.72, 2):Paint(if i == 4 then 0x7F8CD0 else 0x4A5596)
			hoop:Add(moon, x, y, 0)
			-- The lit part, front and back: full at the top, new at the bottom.
			local full = math.abs(i / 4 - 1)
			if full > 0.05 then
				local side = if i < 4 then 1 else -1
				local lit = Shape.ball(1.84, 2):Paint(0xFFE9A0):Scale(0.35 + 0.65 * full, 1, 1)
				light:Add(lit, x + side * (1 - full) * 0.36, y, 0)
			end
		end
		local pieces = make.Craft.moon(
			hoop,
			{ unit = 7, craters = 0, crystals = 0, veins = false, dust = false, facet = 40, fine = 0.6 }
		)
		return Stone.join(make, pieces, nil, light)
	end,

	-- The glow ring of the dive, 9 studs across: a wreath of crystals that points inwards, light behind it.
	["moon/glow"] = function(make)
		local Shape = make.Shape
		local wreath = Shape.new()
		for i = 0, 13 do
			local a = i / 14 * 2 * math.pi
			local long = if i % 2 == 0 then 2.7 else 1.8
			local stone = make.Craft.Details.crystal(long, 1.05, if i % 2 == 0 then 0x6FB8FF else 0xB59BFF, i)
			wreath:Add(stone:Turn(0, 0, math.deg(a) - 90), math.cos(a) * 4.3, math.sin(a) * 4.3, 0)
		end
		local light =
			Shape.tube(Stone.ring(20, 4.1), 0.4, { closed = true, sides = 6, smooth = 1, colour = 0x9BE0FF })
		return {
			make.Craft.piece(wreath, "SmoothPlastic"),
			make.Craft.piece(light, "Neon", { light = true }),
		}
	end,

	-- In the way: a meteor that is furious because it is late. Radius 3, its tail up and to the right behind it.
	["moon/meteor"] = function(make)
		local Shape = make.Shape
		local rock = Shape.ball(Vector3.new(5.2, 4.9, 4.8), 4, 2.4):Paint(0x7A4358):Lumps(0.4, 1.8, 3)
		local face = Shape.new()
		for _, side in { -1, 1 } do
			Stone.on(rock, Stone.disc(Shape, 1.25, 1.35, 0xFFF6C8, 12):Minor(), side * 0.95, 0.35, face, 0.12)
			Stone.on(rock, Stone.disc(Shape, 0.55, 0.7, Stone.INK, 9):Minor(), side * 0.75, 0.2, face, 0.2)
			face:Add(
				Shape.box(Vector3.new(1.75, 0.5, 0.45), { round = 0.15, colour = 0x3A1B2C })
					:Turn(0, side * 12, side * 26)
					:Minor()
					:Calm(0.9),
				side * 0.95,
				1.2,
				2.35
			)
		end
		-- Teeth.
		face:Add(Stone.mouth(Shape, 2.3, 0.95), 0, -0.75, 2.42)
		for i = -1, 1 do
			face:Add(Stone.disc(Shape, 0.55, 0.5, 0xFFF6C8, 3):Turn(0, 0, 30):Minor(), i * 0.62, -0.92, 2.5)
		end
		local pieces = make.Craft.moon(rock, {
			unit = 5,
			craters = 4,
			crater = 0.17,
			crystals = 0,
			dust = false,
			glow = 0xFF7A2E,
			seed = 5,
			fine = 0.3,
		})
		local fire = Shape.new()
		for i, tongue in
			{ { 0, 0, 8.6, 1.9 }, { 26, 1.5, 6.2, 1.3 }, { -24, -1.4, 6.6, 1.35 }, { 6, 0.4, 5, 2.4 } }
		do
			local flame = Shape.lathe(
				{ { 0, 0 }, { tongue[4], 1.2 }, { tongue[4] * 0.7, tongue[3] * 0.5 }, { 0, tongue[3] } },
				{ sides = 6, smooth = 1, colour = if i == 4 then 0xFFE07A else 0xFF6A2A }
			)
			fire:Add(flame:Turn(-28, 0, -42 + tongue[1]), 0.6, 0.6, -0.9 - 0.2 * i)
		end
		return Stone.join(make, pieces, face, fire)
	end,

	-- A crater somebody made cosy, 7 studs across: a rim of stone, straw of light, a patchwork blanket. Its bowl at 1.2.
	["moon/nest"] = function(make)
		local Shape = make.Shape
		local nest = Shape.lathe({
			{ 0, 0.1 },
			{ 2.2, 0 },
			{ 3.3, 0.7 },
			{ 3.5, 1.7 },
			{ 2.9, 2.3 },
			{ 2.2, 1.7 },
			{ 1.7, 1.25 },
			{ 0, 1.05 },
		}, {
			sides = 13,
			colour = 0xCDD2EA,
			wave = function(a, t)
				return 1 + 0.06 * math.sin(a * 5 + t * 3)
			end,
		})
		nest:Paint(0x8E7BE0, function(x, y, z, _, ny)
			return ny > 0.2 and x * x + z * z < 5 and y > 0.8
		end)
		local pieces = make.Craft.moon(
			nest,
			{ unit = 5.5, craters = 3, crater = 0.1, crystals = 0, veins = false, seed = 4, fine = 0.3 }
		)
		-- The blanket hangs over the rim.
		local blanket = Shape.tube(
			{ { -0.6, 1.5, 1.5 }, { -0.4, 2.35, 2.7 }, { -0.2, 1.4, 3.75 }, { 0, 0.5, 3.7 } },
			0.95,
			{ sides = 6, smooth = 1, flat = 0.3, colour = 0xFF8FB0 }
		)
		pieces[1].shape:Add(blanket:Shade(), 0.6, 0.1, 0)
		local star = Shape.slab(Shape.Outline.star(5, 0.8, 0.45, 0.5), 0.3, { colour = Stone.GOLD }):Minor()
		local straw = Shape.new():Add(star:Clone():Turn(-20, 20, 10), 2.6, 1.6, 2.6)
		for i = 0, 8 do
			local a = i / 9 * 2 * math.pi
			straw:Add(
				Shape.tube({ { -0.8, 0, 0 }, { 0, 0.2, 0 }, { 0.9, -0.05, 0 } }, 0.11, {
					sides = 3,
					smooth = 1,
					colour = 0xFFE27A,
				}):Turn(0, 90 - math.deg(a) + (i % 3 - 1) * 26, (i % 2) * 14),
				math.cos(a) * 2.5,
				2.05,
				math.sin(a) * 2.5
			)
		end
		return Stone.join(make, pieces, nil, straw)
	end,

	-- The weather beside the way: rubble that has caught a storm and goes round with it. Radius 5.
	["moon/cell"] = function(make)
		local Shape = make.Shape
		local ring = Shape.new()
		for i = 0, 9 do
			local a = i / 10 * 2 * math.pi
			local size = 1.3 + 1.7 * i / 10
			ring:Add(
				Shape.ball(Vector3.new(size * 1.2, size, size), 2, 2.4)
					:Paint(if i % 3 == 0 then 0x9A86F0 else 0xD8DEFA)
					:Turn(i * 40, i * 70, 0),
				math.cos(a) * 4.5,
				math.sin(a) * 4.5,
				0.4 * math.sin(a * 3)
			)
		end
		local pieces = make.Craft.moon(ring, {
			unit = 8,
			craters = 2,
			crater = 0.07,
			crystals = 0,
			veins = false,
			dust = false,
			seed = 2,
			fine = 0.4,
		})
		local light = Shape.new()
		for k = 0, 2 do
			local points = {}
			for i = 0, 8 do
				local a = (k / 3 + i / 8 * 0.28) * 2 * math.pi
				points[i + 1] = { math.cos(a) * (3.4 + i * 0.08), math.sin(a) * (3.4 + i * 0.08), 0 }
			end
			light:Add(Shape.tube(points, function(t)
				return 0.07 + 0.36 * t
			end, { sides = 4, smooth = 1, colour = 0x7CC4FF }))
		end
		return Stone.join(make, pieces, nil, light)
	end,
}
