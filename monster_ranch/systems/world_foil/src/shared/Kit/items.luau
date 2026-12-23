-- What a flight through Foil Fair meets: star, ring, glow ring of the dive, the cross balloon, nest and weather cell. All face +z.
local Tin = require(script.Parent.Parent.Tin)

return {
	-- 3.4 studs across: a star full of light in a frame of pink foil.
	["foil/star"] = function(make)
		local Shape = make.Shape
		local star = Shape.slab(
			Shape.Outline.star(5, 1.5, 0.82, 0.6),
			0.4,
			{ puff = 0.5, rings = 2, colour = 0xFFCB3D }
		)
		local frame = Shape.slab(
			Shape.Outline.star(5, 1.95, 1.12, 0.6),
			0.3,
			{ round = 0.12, steps = 1, colour = Tin.PINK }
		):Move(0, 0, -0.32)
		frame:Split(function(x, y)
			return math.sin(math.atan2(y, x) * 20)
		end, 0xFF9AD0)
		local face = Shape.new()
		for _, side in { -1, 1 } do
			Tin.on(star, Tin.disc(Shape, 0.26, 0.44, Tin.INK, 9), side * 0.36, 0.14, face, 0.06)
			Tin.on(star, Tin.disc(Shape, 0.1, 0.13, 0xFFFFFF, 6), side * 0.36 - 0.05, 0.24, face, 0.12)
			Tin.on(star, Tin.disc(Shape, 0.3, 0.2, 0xFF7A5C, 7), side * 0.64, -0.16, face, 0.06)
		end
		Tin.on(star, Tin.line(Shape, { { -0.18, 0 }, { 0, -0.13 }, { 0.18, 0 } }, 0.06), 0, -0.2, face, 0.06)
		frame:Add(face)
		return { make.Craft.piece(star, "Neon", { light = true }), make.Craft.piece(frame, "SmoothPlastic") }
	end,

	-- A hoop of twisted balloon, 8 studs across, with lamps between the twists.
	["foil/ring"] = function(make)
		local Shape = make.Shape
		local ring = Shape.new()
		for i = 0, 7 do
			local from, to = i / 8 * 2 * math.pi, (i + 1) / 8 * 2 * math.pi
			local a, b =
				{ math.cos(from) * 3.95, math.sin(from) * 3.95, 0 },
				{ math.cos(to) * 3.95, math.sin(to) * 3.95, 0 }
			local half = (from + to) / 2
			ring:Add(Tin.sausage(Shape, a, b, 0.62, if i % 2 == 0 then Tin.PINK else Tin.SILVER, {
				bow = { math.cos(half) * 0.32, math.sin(half) * 0.32, 0 },
				sides = 6,
			}))
		end
		local lamps = {}
		for i = 0, 7 do
			local a = i / 8 * 2 * math.pi
			lamps[i + 1] = { math.cos(a) * 3.95, math.sin(a) * 3.95, 0.42 }
		end
		return Tin.with(make, Tin.sheen(make, ring), nil, Tin.lamps(Shape, lamps, 0.62, { 0xFFE27A }))
	end,

	-- The glow ring of the dive: a sign of lamps, arrows of light that point into it. 9 studs across.
	["foil/glow"] = function(make)
		local Shape = make.Shape
		local board = Shape.tube(
			Tin.ring(16, function()
				return 4.3
			end),
			0.62,
			{ closed = true, sides = 4, colour = 0x5B2BC4, flat = 0.5 }
		)
		local light = Shape.tube(
			Tin.ring(20, function()
				return 3.6
			end),
			0.24,
			{ closed = true, sides = 4, colour = Tin.CYAN }
		)
		for i = 0, 7 do
			local a = i / 8 * 360
			local r = math.rad(a)
			local arrow = Shape.slab({ { 0, -0.9 }, { 0.85, 0.5 }, { 0, 0.15 }, { -0.85, 0.5 } }, 0.3, {
				colour = if i % 2 == 0 then 0xFFD35A else 0xFF6BB8,
			})
			light:Add(arrow:Turn(0, 0, a - 90), math.cos(r) * 5.4, math.sin(r) * 5.4, 0)
		end
		local lamps = {}
		for i = 0, 15 do
			local a = i / 16 * 2 * math.pi
			lamps[i + 1] = { math.cos(a) * 4.3, math.sin(a) * 4.3, 0.35 }
		end
		light:Add(Tin.lamps(Shape, lamps, 0.42, { Tin.WARM }))
		return {
			make.Craft.piece(board, "Foil", { reflectance = 0.1 }),
			make.Craft.piece(light, "Neon", { light = true }),
		}
	end,

	-- In the way: a balloon about to lose its temper, plasters on it, its string in a knot. Radius 3.
	["foil/balloon"] = function(make)
		local Shape = make.Shape
		local body = Shape.lathe({
			{ 0, 2.75 },
			{ 1.5, 2.45 },
			{ 2.7, 0.9 },
			{ 2.55, -0.8 },
			{ 1.2, -2.3 },
			{ 0.35, -2.75 },
			{ 0, -2.75 },
		}, { sides = 16, smooth = 2, colour = Tin.RED })
		local face = Tin.face(Shape, body, {
			y = 0.55,
			apart = 0.95,
			size = 0.95,
			mood = "cross",
			mouth = "sad",
			low = 1.25,
			lash = false,
			iris = 0xFF9340,
			cheek = 0xFFB3A0,
		})
		-- Two plasters.
		for _, at in { { 1.15, 1.75, 28 }, { -1.5, -1.1, -50 } } do
			for k = 0, 1 do
				Tin.on(
					body,
					Shape.box(Vector3.new(1.15, 0.36, 0.08), { colour = 0xFFD9A8 })
						:Turn(0, 0, at[3] + k * 90)
						:Minor(),
					at[1],
					at[2],
					face,
					0.06
				)
			end
		end
		local pieces = Tin.skin(make, body, { unit = 5, gloss = 2 })
		pieces[1].shape:Add(make.Craft.Details.knot(1.5, Tin.RED), 0, -2.6, 0)
		pieces[1].shape:Add(Shape.tube({
			{ 0, -3.4, 0 },
			{ 0.5, -4.2, 0.2 },
			{ -0.45, -5, 0 },
			{ 0.3, -5.9, 0.1 },
		}, 0.1, { sides = 3, smooth = 2, colour = Tin.SILVER }):Minor())
		return Tin.with(make, pieces, face)
	end,

	-- A nest of foil, pressed together by somebody in love: ribbons, a heart, a warm floor. 7 studs across, its bowl at 1.2.
	["foil/nest"] = function(make)
		local Shape = make.Shape
		local nest = Shape.lathe(
			{ { 0, 0.1 }, { 1.7, 0 }, { 2.7, 0.8 }, { 3.5, 2.3 }, { 3.1, 2.2 }, { 2.2, 1.4 }, { 0, 1.1 } },
			{
				sides = 14,
				soft = 20,
				colour = Tin.SILVER,
				wave = function(a, t)
					return 1 + 0.06 * math.sin(a * 14) * math.clamp(t * 2, 0, 1)
				end,
			}
		)
		nest:Paint(0xFFE9A0, function(x, y, z, _, ny)
			return ny > 0.4 and x * x + z * z < 5.4 and y > 0.8
		end)
		local more = Shape.new()
		-- A wreath of round balloons around its rim.
		for i = 0, 7 do
			local a = i / 8 * 2 * math.pi + 0.24
			local size = 2 + 0.3 * (i % 3)
			more:Add(
				Shape.ball(size, 2):Paint(({ Tin.PINK, Tin.CYAN, Tin.GOLD, Tin.VIOLET })[i % 4 + 1]),
				math.cos(a) * 3.2,
				1.85 + 0.3 * (i % 2),
				math.sin(a) * 3.2
			)
		end
		more:Add(
			Shape.slab(Shape.Outline.heart(2, 14), 0.1, { puff = 0.5, rings = 2, colour = Tin.PINK })
				:Turn(-24, 0, 0),
			0,
			1.5,
			3.95
		)
		nest:Add(more)
		return Tin.sheen(make, nest, { soft = 60 })
	end,

	-- The weather beside the way, before eggs dresses it: a whirl of foil stars on a ribbon. Radius 5.
	["foil/cell"] = function(make)
		local Shape = make.Shape
		local ribbon = Shape.new()
		for arm = 0, 1 do
			local points = {}
			for k = 0, 7 do
				local t = k / 7
				local a = arm * math.pi + t * math.pi * 1.1
				points[k + 1] = { math.cos(a) * (3.5 + t), math.sin(a) * (3.5 + t), 0.9 * math.sin(t * 6) }
			end
			ribbon:Add(Shape.tube(points, function(t)
				return 0.75 * math.sin((0.08 + t * 0.86) * math.pi)
			end, { sides = 4, smooth = 1, flat = 0.4, colour = if arm == 0 then Tin.CYAN else Tin.PINK }))
		end
		for i = 0, 5 do
			local a = i / 6 * 2 * math.pi + 0.4
			local size = 1 + 0.45 * (i % 3)
			ribbon:Add(
				Shape.slab(
					Shape.Outline.star(5, size, size * 0.55),
					0.12,
					{ puff = 0.3 * size, rings = 1, colour = if i % 2 == 0 then Tin.GOLD else Tin.SILVER }
				):Turn(0, i * 25 - 60, i * 20),
				math.cos(a) * 4.3,
				math.sin(a) * 4.3,
				0.4
			)
		end
		return Tin.sheen(make, ribbon, { soft = 60 })
	end,
}
