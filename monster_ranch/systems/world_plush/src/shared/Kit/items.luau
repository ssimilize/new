-- What a flight through Plush Hills meets: star, ring, glow ring of the dive, the ball of yarn, nest and weather cell.
-- The sky here is pale and sweet, so what counts has a dark berry edge.
local Plush = require(script.Parent.Parent.Plush)

return {
	-- 3.4 across: a star of light sewn onto a felt one.
	["plush/star"] = function(make)
		local Shape = make.Shape
		local star = Plush.star(Shape, 1.72, 0xFFD84A, 0.7)
		local back = Shape.slab(
			Shape.Outline.star(5, 2.14, 1.34, 0.9),
			0.42,
			{ puff = 0.1, rings = 1, colour = Plush.BERRY }
		)
		for i = 0, 9 do
			local a = (i + 0.5) / 10 * 2 * math.pi
			back:Add(
				Shape.box(Vector3.new(0.12, 0.4, 0.56), { colour = Plush.CREAM })
					:Turn(0, 0, math.deg(a) - 90)
					:Minor(),
				math.cos(a) * 1.6,
				math.sin(a) * 1.6,
				0
			)
		end
		for _, turn in { 0, 180 } do
			back:Add(
				Plush.face(Shape, star, 0, 0.2, 0.5, { mouth = "cat", drop = 0.6, lift = 0.02 })
					:Turn(0, turn, 0)
			)
		end
		return make.Craft.pieces(
			{ make.Craft.piece(star, "Neon", { light = true }) },
			{ make.Craft.piece(back, "Snow") }
		)
	end,
	-- An embroidery hoop, 8 across: a ring wound with ribbon, a bow on it.
	["plush/ring"] = function(make)
		local Shape = make.Shape
		local points = {}
		for i = 0, 23 do
			local a = i / 24 * 2 * math.pi
			points[i + 1] = { math.cos(a) * 4, math.sin(a) * 4, 0 }
		end
		local ring = Shape.tube(
			points,
			0.62,
			{ closed = true, smooth = 1, sides = 7, colour = Plush.BERRY, soft = 180 }
		)
		for i = 0, 11 do
			local a = (i + 0.5) / 12 * 2 * math.pi
			ring:Add(
				Shape.tube(
					{ { 0, -0.36, 0 }, { 0, 0.36, 0 } },
					0.7,
					{ sides = 7, cap = "flat", colour = if i % 2 == 0 then Plush.CREAM else Plush.BUTTER }
				):Turn(0, 0, math.deg(a) + 14),
				math.cos(a) * 4,
				math.sin(a) * 4,
				0
			)
		end
		for _, side in { -1, 1 } do
			ring:Add(
				Plush.cushion(Shape, 2.1, 1.5, 1, Plush.MINT, 2.4, 2):Turn(0, 0, side * 18),
				side * 1.1,
				4.6,
				0.3
			)
		end
		ring:Add(Shape.ball(0.95, 2):Paint(Plush.BUTTER), 0, 4.5, 0.6)
		return Plush.plain(make, ring)
	end,
	-- The glow ring of the dive, 9 across: a daisy of felt with a ring of light.
	["plush/glow"] = function(make)
		local Shape = make.Shape
		local petals, points = Shape.new(), {}
		for i = 0, 11 do
			local a = i / 12 * 360
			local r = math.rad(a)
			petals:Add(
				Plush.cushion(Shape, 2.3, 1.7, 0.7, if i % 2 == 0 then Plush.BERRY else Plush.CREAM, 2.2, 2)
					:Turn(0, 0, a),
				math.cos(r) * 5,
				math.sin(r) * 5,
				-0.2
			)
		end
		for i = 0, 17 do
			local a = i / 18 * 2 * math.pi
			points[i + 1] = { math.cos(a) * 4.05, math.sin(a) * 4.05, 0 }
		end
		return make.Craft.pieces(Plush.plain(make, petals), {
			make.Craft.piece(
				Shape.tube(points, 0.46, { closed = true, smooth = 1, sides = 6, colour = 0xFFDE6A }),
				"Neon",
				{ light = true }
			),
		})
	end,
	-- A ball of wool that nobody has wound up properly, radius 3. It wants to play. It always wants to play.
	["plush/yarn"] = function(make)
		local Shape = make.Shape
		local ball = Shape.ball(5.3, 4):Paint(Plush.RED)
		for i, turn in { { 0, 0, 20 }, { 60, 30, 0 }, { 90, 0, 70 }, { 30, 90, 40 }, { 120, 40, 10 } } do
			local loop = {}
			for k = 0, 13 do
				local a = k / 14 * 2 * math.pi
				loop[k + 1] = { math.cos(a) * 2.68, 0.7 * math.sin(a * 2 + i), math.sin(a) * 2.68 }
			end
			ball:Add(Shape.tube(loop, 0.34, {
				closed = true,
				smooth = 1,
				sides = 5,
				colour = if i % 2 == 0 then 0xC92B48 else 0xF4677A,
				soft = 180,
			}):Turn(turn[1], turn[2], turn[3]))
		end
		-- The end that gets everywhere.
		ball:Add(
			Plush.thread(
				Shape,
				{ { 1, -2.4, 0 }, { 2.2, -3.4, 0.6 }, { 1.2, -4.2, 0 }, { 2.4, -5, -0.4 } },
				0.3,
				0xF4677A,
				3
			)
		)
		local face = Plush.face(
			Shape,
			ball,
			0,
			0.5,
			1.5,
			{ mouth = "laugh", wide = 1.1, drop = 0.55, cheeks = false, brow = 16, lift = 0.05, pupil = 0.55 }
		)
		return Plush.plain(make, ball, face)
	end,
	-- A cushion with a dent that fits one egg, 7 across, its bowl at height 1.2.
	["plush/nest"] = function(make)
		local Shape = make.Shape
		local nest = Shape.lathe({
			{ 0, 0 },
			{ 2.6, 0 },
			{ 3.7, 1.1 },
			{ 3.2, 2.4 },
			{ 2.3, 2 },
			{ 1.4, 1.3 },
			{ 0, 1.2 },
		}, {
			sides = 16,
			smooth = 1,
			colour = Plush.LILAC,
			wave = function(a)
				return 1 + 0.05 * math.sin(a * 8)
			end,
		})
		nest:Split(function(x, _, z)
			return 2.7 - math.sqrt(x * x + z * z)
		end, Plush.CREAM)
		for i = 0, 3 do
			local a = (i + 0.5) / 4 * 2 * math.pi
			nest:Add(Plush.pompom(Shape, 1.1, Plush.BERRY, i, 2), math.cos(a) * 3.6, 0.9, math.sin(a) * 3.6)
		end
		return Plush.craft(make, nest, { unit = 7, stitch = 0.07, fine = 0.5 })
	end,
	-- The weather beside the way, before eggs dresses it: a wreath of stuffing and felt stars. Radius 5.
	["plush/cell"] = function(make)
		local Shape = make.Shape
		local wreath = Shape.new()
		for i = 0, 8 do
			local a = i / 9 * 2 * math.pi
			local z = 0.5 * math.sin(a * 3)
			if i % 3 == 2 then
				wreath:Add(
					Plush.star(Shape, 1.1, Plush.BUTTER):Turn(0, 0, i * 25),
					math.cos(a) * 4,
					math.sin(a) * 4,
					z
				)
			else
				wreath:Add(
					Plush.pompom(Shape, 2.4 + 0.5 * math.sin(i * 2), Plush.WHITE, i, 2),
					math.cos(a) * 4,
					math.sin(a) * 4,
					z
				)
			end
		end
		return Plush.plain(make, wreath)
	end,
}
