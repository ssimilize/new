-- What a flight through Comic City meets: star, ring, glow ring of the dive, the cross little bomb, nest, weather. All face +z.
local Ink = require(script.Parent.Parent.Ink)

return {
	-- 3.4 studs across: a fat star with a mask.
	["comic/star"] = function(make)
		local Shape = make.Shape
		local star = Shape.slab(
			Shape.Outline.star(5, 1.68, 0.96, 0.5),
			0.5,
			{ puff = 0.5, rings = 3, colour = Ink.YELLOW }
		)
		local face = Ink.mask(Shape, star, {
			size = 0.62,
			y = 0.2,
			wide = 1.2,
			colour = Ink.RED,
			nose = false,
			mouth = "grin",
			cheeks = false,
			low = 0.5,
			lift = 0.04,
		})
		return Ink.make(make, star, { line = 0.11, more = face })
	end,

	-- A bang with a hole: whoever flies through makes the word. 9 studs across, open in the middle (radius 3.3).
	["comic/ring"] = function(make)
		local Shape = make.Shape
		local ring = Shape.tube(
			Ink.ring(3.75, 28),
			0.42,
			{ closed = true, smooth = 1, sides = 6, colour = Ink.YELLOW }
		)
		for i = 0, 11 do
			local a = i / 12 * 360
			local r = math.rad(a)
			local long = if i % 2 == 0 then 1.7 else 1.1
			local tooth = Shape.slab(
				{ { -0.85, 0 }, { 0.85, 0 }, { 0, long } },
				0.5,
				{ colour = if i % 2 == 0 then Ink.RED else Ink.ORANGE }
			)
			ring:Add(tooth:Turn(0, 0, a - 90), math.cos(r) * 3.95, math.sin(r) * 3.95, 0)
		end
		return Ink.make(make, ring, { line = 0.13 })
	end,

	-- The glow ring of the dive: arrows that run into it. 9 studs across.
	["comic/glow"] = function(make)
		local Shape = make.Shape
		local ring =
			Shape.tube(Ink.ring(3.6, 28), 0.36, { closed = true, smooth = 1, sides = 6, colour = Ink.CYAN })
		for i = 0, 7 do
			local a = i / 8 * 360
			local r = math.rad(a)
			local arrow = Shape.slab({
				{ -0.36, 1.1 },
				{ -0.36, 0.1 },
				{ -0.95, 0.1 },
				{ 0, -1 },
				{ 0.95, 0.1 },
				{ 0.36, 0.1 },
				{ 0.36, 1.1 },
			}, 0.45, { colour = if i % 2 == 0 then Ink.PINK else Ink.YELLOW })
			ring:Add(arrow:Turn(0, 0, a - 90), math.cos(r) * 5.3, math.sin(r) * 5.3, 0)
		end
		return Ink.make(make, ring, { line = 0.13 })
	end,

	-- In the way: a round bomb with its fuse alight, and cross about it. Radius 3.
	["comic/bomb"] = function(make)
		local Shape = make.Shape
		local ball = Shape.ball(5.3, 5):Paint(0x4A3FA8)
		local body = ball:Clone()
		body:Add(Shape.tube({ { 0, 2.3, 0 }, { 0, 3.05, 0 } }, 0.8, { sides = 12, colour = Ink.CYAN }))
		local more = Shape.new()
		for side = -1, 1, 2 do
			Ink.on(ball, Ink.disc(Shape, 1.5, 1.6, Ink.INK, 18), side * 0.95, 0.35, more, 0.04)
			Ink.on(ball, Ink.disc(Shape, 1.26, 1.36, 0xFFFFFF, 18), side * 0.95, 0.35, more, 0.08)
			Ink.on(ball, Ink.disc(Shape, 0.62, 0.74, Ink.INK, 14), side * 0.72, 0.3, more, 0.12)
			Ink.on(
				ball,
				Ink.stroke(Shape, { { -0.8, side * 0.3 }, { 0.8, -side * 0.3 } }, 0.42, Ink.INK)
					:Scale(-1, 1, 1)
					:Flip(),
				side * 1,
				1.3,
				more,
				0.16
			)
		end
		Ink.on(
			ball,
			Ink.stroke(
				Shape,
				{ { -0.7, -0.25 }, { -0.35, 0.1 }, { 0, -0.15 }, { 0.35, 0.1 }, { 0.7, -0.25 } },
				0.26,
				Ink.PAPER
			),
			0,
			-1.25,
			more,
			0.1
		)
		-- What it says when it sees somebody: the spark of the fuse.
		more:Add(
			Shape.tube(
				{ { 0, 3, 0 }, { 0.3, 3.7, 0 }, { 1.1, 4, 0 }, { 1.6, 3.6, 0 } },
				0.16,
				{ sides = 6, smooth = 3, colour = Ink.PAPER }
			)
		)
		more:Add(Ink.poly(Shape, Shape.Outline.star(8, 1.25, 0.6, 0), Ink.INK, 0), 1.8, 3.5, 0.2)
		more:Add(Ink.poly(Shape, Shape.Outline.star(8, 1.02, 0.5, 0), Ink.ORANGE, 0), 1.8, 3.5, 0.26)
		more:Add(Ink.poly(Shape, Shape.Outline.star(8, 0.6, 0.3, 0), Ink.YELLOW, 0), 1.8, 3.5, 0.32)
		return Ink.make(make, body, { line = 0.15, more = more })
	end,

	-- A nest: a paper crown of a bang, soft inside. 7 studs across, its bowl at 1.2.
	["comic/nest"] = function(make)
		local Shape = make.Shape
		local bowl = Shape.lathe({
			{ 0, 0.1 },
			{ 2.4, 0 },
			{ 3, 0.4 },
			{ 3.2, 1.3 },
			{ 3, 1.9 },
			{ 2.6, 1.9 },
			{ 2.1, 1.4 },
			{ 0, 1.1 },
		}, { sides = 28, smooth = 1, colour = Ink.CYAN })
		bowl:Paint(0xFFF3D0, function(x, y, z, _, ny)
			return ny > 0.35 and x * x + z * z < 8.6 and y > 0.8
		end)
		for i = 0, 13 do
			local a = i / 14 * 360
			local r = math.rad(a)
			local high = if i % 2 == 0 then 1.9 else 1.2
			local tooth = Shape.slab(
				{ { -0.75, -0.8 }, { 0.75, -0.8 }, { 0, high } },
				0.3,
				{ colour = if i % 2 == 0 then Ink.YELLOW else Ink.RED }
			)
			bowl:Add(tooth:Turn(14, 0, 0):Turn(0, 90 - a, 0), math.cos(r) * 3.2, 1.2, math.sin(r) * 3.2)
		end
		return Ink.make(make, bowl, { line = 0.12 })
	end,

	-- The weather beside the way, before eggs dresses it: a cloud of ink dots and two flashes. Radius 5.
	["comic/cell"] = function(make)
		local Shape = make.Shape
		local cloud = Shape.bunch({
			{ -2.4, 0.4, 0, 1.9 },
			{ 0, 1.2, 0, 2.5 },
			{ 2.5, 0.5, 0, 1.9 },
			{ 0.9, -0.3, 0.6, 1.8 },
			{ -1, -0.4, 0.5, 1.7 },
		}, { detail = 3, colour = 0xFFFFFF })
		local flash = {
			{ 0.4, 1.7 },
			{ -1, -0.2 },
			{ -0.1, -0.2 },
			{ -0.6, -2 },
			{ 1.1, 0.4 },
			{ 0.2, 0.4 },
			{ 1, 1.7 },
		}
		for side = -1, 1, 2 do
			cloud:Add(
				Shape.slab(flash, 0.4, { colour = Ink.YELLOW }):Turn(0, 0, side * 12),
				side * 1.7,
				-3,
				0.4
			)
		end
		return Ink.make(make, cloud, { line = 0.16, level = 0.1 })
	end,
}
