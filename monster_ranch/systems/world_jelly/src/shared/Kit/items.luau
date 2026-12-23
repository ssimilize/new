-- What a flight through Jelly Lagoon meets: star, ring, glow ring of the dive, the wall that throws, nest and weather cell.
local Goo = require(script.Parent.Parent.Goo)

return {
	-- 3.4 studs across: a gummy star with light in it.
	["jelly/star"] = function(make)
		local Shape = make.Shape
		local star = Shape.slab(
			Shape.Outline.star(5, 1.72, 1.02, 0.85),
			0.5,
			{ puff = 0.7, rings = 2, colour = 0xFFC93D }
		)
		star:Split(function(x, y)
			return y * 0.9 - x * 0.35 - 0.62
		end, 0xFFF08A)
		local face = Shape.new()
		Goo.look(
			star,
			face,
			Shape,
			{ y = 0.16, apart = 0.42, size = 0.36, lift = 0.07, wide = 0.42, low = 0.6 }
		)
		face:Hull(0.13, Goo.PINK, { of = star, uneven = 0, below = 0 })
		face:Hull(0.25, 0xFFFFFF, { of = star, uneven = 0, below = 0 })
		return { make.Craft.piece(star, "Neon", { light = true }), make.Craft.piece(face, "SmoothPlastic") }
	end,

	-- A hoop of gummy with sugar on it, 8 studs across.
	["jelly/ring"] = function(make)
		local Shape = make.Shape
		local ring = Shape.tube(
			Goo.arc(20, function(a)
				return 3.95 + 0.1 * math.sin(a * 5)
			end),
			0.62,
			{ closed = true, sides = 6, smooth = 1, colour = Goo.PINK }
		)
		ring:Split(function(x, y, z)
			return math.sin(math.atan2(y, x) * 5 + z * 0.9)
		end, Goo.TEAL)
		local plain = ring:Clone()
		local sugar = Shape.new()
		Goo.around(20, function(a, i)
			sugar:Add(
				Shape.ball(0.3, 1):Paint(if i % 2 == 0 then 0xFFFFFF else 0xFFF08A):Minor(),
				math.cos(a) * (3.95 + 0.42 * (i % 3 - 1)),
				math.sin(a) * (3.95 + 0.42 * (i % 3 - 1)),
				0.52
			)
		end)
		sugar:Hull(0.2, 0xFFFFFF, { of = plain, uneven = 0, below = 0 })
		return Goo.glaze(make, ring, sugar, { unit = 7, glow = Goo.GOLD, gloss = 3 })
	end,

	-- The glow ring of the dive: gumdrops around a hoop of light, 9 studs across.
	["jelly/glow"] = function(make)
		local Shape = make.Shape
		local drops = Shape.new()
		local sweets = { Goo.PINK, Goo.GOLD, Goo.TEAL, Goo.LIME }
		Goo.around(12, function(a, i)
			local drop = Shape.lathe(
				{ { 0, 0 }, { 0.62, 0.02 }, { 0.72, 0.35 }, { 0.42, 1.05 }, { 0, 1.25 } },
				{ sides = 7, colour = sweets[i % 4 + 1], soft = 180 }
			)
			drops:Add(drop:Turn(0, 0, math.deg(a) - 90), math.cos(a) * 4.3, math.sin(a) * 4.3, 0)
		end)
		local light = Shape.tube(
			Goo.arc(18, function()
				return 4.05
			end),
			0.4,
			{ closed = true, sides = 6, smooth = 1, colour = 0xFFE27A }
		)
		return make.Craft.pieces(
			Goo.glaze(make, drops:Minor(), nil, { unit = 6, gloss = 0 }),
			{ make.Craft.piece(light, "Neon", { light = true }) }
		)
	end,

	-- In the way: a cushion of jelly, 6 across, that cannot wait to be flown into. It throws.
	["jelly/wall"] = function(make)
		local Shape = make.Shape
		local wall = Shape.ball(Vector3.new(6, 5.6, 3.4), 4, 4):Paint(Goo.LIME)
		local plain = wall:Clone()
		local solid = Shape.new()
		Goo.look(wall, solid, Shape, {
			y = 0.75,
			apart = 1.1,
			size = 0.92,
			mood = "laugh",
			white = true,
			wide = 1.5,
			lift = 0.1,
			low = 1,
		})
		-- Brows of somebody who has a plan.
		for _, side in { -1, 1 } do
			Goo.on(
				wall,
				Goo.line(Shape, { { -0.7 * side, 0.36 }, { 0.6 * side, -0.12 } }, 0.2):Mirror("x"),
				side * 1.15,
				2.05,
				solid,
				0.16
			)
			-- Hands on the hips.
			wall:Add(
				Shape.tube(
					{ { side * 2.6, 0.4, 0.3 }, { side * 3.9, -0.3, 0.4 }, { side * 2.7, -1.4, 0.9 } },
					0.42,
					{ sides = 5, smooth = 1, cap = "round", colour = Goo.LIME }
				)
			)
		end
		solid:Hull(0.26, 0xFFFFFF, { of = plain, uneven = 0, below = 0 })
		return Goo.glaze(make, wall, solid, { unit = 5, glow = Goo.TEAL, gloss = 3 })
	end,

	-- A bowl of blancmange with a rim of cream. 7 studs across, its middle at height 1.2.
	["jelly/nest"] = function(make)
		local Shape = make.Shape
		local bowl = Shape.lathe({
			{ 0, 0 },
			{ 2.1, 0 },
			{ 3.1, 0.9 },
			{ 3.4, 1.9 },
			{ 2.7, 2.1 },
			{ 2, 1.35 },
			{ 0, 1.1 },
		}, {
			sides = 18,
			smooth = 1,
			colour = Goo.TEAL,
			wave = function(a)
				return 1 + 0.05 * math.sin(a * 6)
			end,
		})
		local cream = Shape.new()
		Goo.around(9, function(a, i)
			cream:Add(
				Shape.ball(Vector3.new(1.5, 1.05, 1.5), 2):Paint(if i % 3 == 0 then 0xFFC4DE else Goo.CREAM),
				math.cos(a) * 2.95,
				2.1,
				math.sin(a) * 2.95
			)
		end)
		cream:Add(Shape.ball(1, 2):Paint(Goo.RED), 0.4, 2.75, 2.9)
		return Goo.glaze(make, bowl, cream, { unit = 6, glow = Goo.PINK })
	end,

	-- The weather beside the way: a wreath of bubbles, radius 5.
	["jelly/cell"] = function(make)
		local Shape = make.Shape
		local wreath = Shape.new()
		Goo.around(9, function(a, i)
			local r = 1.1 + 0.42 * (i % 3)
			wreath:Add(
				Shape.ball(r * 2, 2):Paint(({ 0xFFFFFF, 0xFFC4DE, 0xBDF7F0 })[i % 3 + 1]),
				math.cos(a) * 4.5,
				math.sin(a) * 4.5,
				0.5 * math.sin(a * 3)
			)
		end)
		return Goo.clear(make, wreath, nil, { unit = 6, clear = 0.25, glow = Goo.GRAPE, gloss = 5 })
	end,
}
