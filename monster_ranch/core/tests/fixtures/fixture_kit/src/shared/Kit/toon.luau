local Forms = require(script.Parent.Parent.Forms)

local BARK = 0xB5703F

return {
	["toon/fx_island"] = {
		landmark = true,
		make = function(make)
			local c = make.colours
			local isle =
				make.Shape.isle(17, 15, { top = c.base, side = 0xC47A3C, seed = 2, dome = 1.4, lip = 4.4 })
			-- Patches of darker grass, cut out as if with scissors.
			isle:Fine(4):Split(function(x, y, z, _, ny)
				return if ny > 0.8 and y > -0.5 then math.noise(x * 0.16 + 3, z * 0.16) - 0.18 else -1
			end, 0x5CC83F)
			return make.Craft.toon(isle, { unit = 26, line = 0.3, strokes = 9, shine = false })
		end,
	},
	["toon/fx_tree"] = function(make)
		local Shape, c = make.Shape, make.colours
		local tree = Shape.tube({ { 0, 0, 0 }, { -0.7, 3, 0 }, { 0.5, 6, 0.2 }, { 0.2, 8, 0 } }, function(t)
			return 1.05 - 0.55 * t + 0.7 * math.max(0, 0.22 - t) * 4
		end, { sides = 8, smooth = 1, colour = BARK })
		tree:Add(
			Shape.tube(
				{ { -0.1, 4.6, 0 }, { 2, 6, 0.6 }, { 2.7, 7.4, 0.7 } },
				0.36,
				{ sides = 7, colour = BARK }
			)
				:Minor()
		)
		local crown = Shape.bunch({
			{ 0, 0, 0, 3.5 },
			{ 3, -1, 0.7, 2.3 },
			{ -3, -0.6, 0.3, 2.6 },
			{ -0.7, 2.6, 0, 2.6 },
			{ 1.4, 1.7, 1.4, 2 },
		}, { detail = 3, colour = c.base })
		tree:Add(crown, 0, 9.6, 0)
		local pieces = make.Craft.toon(
			tree,
			{ seed = 3, strokes = 3, shine = true, round = { close = 0.08, most = 620 } }
		)
		local fruit = Shape.new()
		for _, at in { { 2.6, 9.5, 2.9 }, { -2.4, 8.4, 2.6 }, { -0.4, 11.4, 2.6 } } do
			fruit:Add(Shape.ball(1.15, 2):Paint(c.accent), at[1], at[2], at[3])
		end
		return make.Craft.pieces(
			pieces,
			make.Craft.toon(fruit:Minor(), { unit = 6, strokes = 0, shine = false })
		)
	end,
	["toon/fx_rock"] = function(make)
		local Shape = make.Shape
		local rock = Shape.ball(Vector3.new(5.4, 4.2, 4.4), 5, 3)
			:Paint(0xA9B4C8)
			:Taper(0.72)
			:Lumps(0.55, 2.4, 5)
			:Bend(12, 160)
		rock:Move(0, 1.7, 0):Flat(0)
		rock:Add(
			Shape.ball(Vector3.new(2.6, 2, 2.3), 4, 3):Paint(0x97A3BA):Lumps(0.25, 1.4, 2),
			2.9,
			0.75,
			1.1
		)
		return make.Craft.toon(
			rock,
			{ seed = 2, strokes = 4, fine = 0.15, round = { close = 0.02, most = 700 } }
		)
	end,
	["toon/fx_cloud"] = function(make)
		local cloud = make.Shape.bunch({
			{ 0, 0.6, 0, 2.9 },
			{ 3.4, 0, 0.4, 2.2 },
			{ -3.3, 0, 0.2, 2.4 },
			{ 5.6, -0.6, 0, 1.4 },
			{ -5.5, -0.6, 0, 1.4 },
			{ -1.3, 1.6, 0.8, 2.1 },
		}, { detail = 4, colour = make.colours.third })
		cloud:Flat(-1.7)
		return make.Craft.toon(cloud, {
			seed = 4,
			shade = 0.17,
			level = -0.05,
			strokes = 3,
			shine = false,
			fine = 0.16,
			round = { close = 0.03, most = 900 },
		})
	end,
	["toon/fx_gate"] = function(make)
		local Shape, c = make.Shape, make.colours
		local points = Forms.ring(20, function(a)
			return 6 + 0.35 * math.sin(a * 3 + 1)
		end)
		local ring = Shape.tube(points, function(t)
			return 1.15 + 0.22 * math.sin(t * 6 * math.pi)
		end, { closed = true, sides = 6, smooth = 1, colour = c.accent })
		ring:Split(function(x, y, z)
			return math.sin(math.atan2(y, x) * 7 + z * 0.5 + math.sqrt(x * x + y * y) * 0.35)
		end, 0xFFFDF5)
		local star = Shape.slab(Shape.Outline.star(5, 2, 1.05, 0.5), 0.5, { puff = 0.5, colour = 0xFFD23F })
		ring:Add(star:Turn(0, 0, 8), 0, 6.8, 1.1)
		return make.Craft.toon(ring, { unit = 11, seed = 5, strokes = 0, level = 0 })
	end,
	["toon/fx_lamp"] = function(make)
		local Shape, c = make.Shape, make.colours
		local lamp = Shape.lathe(
			{ { 1.3, 0 }, { 1.35, 0.35 }, { 0.6, 0.75 }, { 0.34, 1.2 } },
			{ sides = 12, smooth = 2, colour = c.second }
		)
		lamp:Add(
			Shape.tube(
				{ { 0, 0.6, 0 }, { -0.35, 3.4, 0 }, { 0.2, 6.4, 0 }, { 1.7, 7.7, 0 }, { 2.9, 6.9, 0 } },
				function(t)
					return 0.36 - 0.12 * t
				end,
				{ sides = 7, smooth = 3, colour = c.second }
			)
		)
		lamp:Add(
			Shape.lathe(
				{ { 0, 1.1 }, { 0.42, 1 }, { 1.25, -0.1, true }, { 1, -0.15 }, { 0, 0 } },
				{ sides = 14, smooth = 2, colour = c.accent }
			),
			2.9,
			6.2,
			0
		)
		local pieces = make.Craft.toon(lamp, { unit = 5, seed = 2, strokes = 2 })
		local bulb = Shape.ball(1.5, 4):Paint(0xFFE58A):Move(2.9, 5.7, 0)
		return make.Craft.pieces(pieces, { make.Craft.piece(bulb, "Neon", { light = true }) })
	end,
	["toon/fx_house"] = {
		landmark = true,
		make = function(make)
			local Shape, c = make.Shape, make.colours
			local house = Shape.box(
				Vector3.new(7, 6.4, 6),
				{ round = 1.1, steps = 2, cells = 2, bulge = 0.5, colour = 0xFFF0CE }
			)
			house:Taper(1.14, 0.92):Move(0, 3, 0)
			local roof = Shape.lathe({
				{ 0, 7 },
				{ 0.5, 6.2 },
				{ 2, 3 },
				{ 4.6, 0.7 },
				{ 6.1, -0.3 },
				{ 5.9, -0.95 },
				{ 4, -0.5 },
				{ 0, -0.2 },
			}, {
				sides = 15,
				smooth = 2,
				colour = c.accent,
				wave = function(a, t)
					return 1 + 0.05 * math.sin(a * 6) * (if t > 0.3 then 1 else 0)
				end,
			})
			house:Add(roof:Scale(1, 1, 0.92):Bend(24, 20), 0, 6.1, 0)
			house:Add(
				Shape.tube({ { 0, 0, 0 }, { 0.2, 1.6, 0 }, { 0.7, 2.7, 0 } }, function(t)
					return 0.62 + 0.25 * t * t
				end, { sides = 7, smooth = 1, colour = 0xC98B5C }),
				-2.6,
				7.6,
				1
			)
			Forms.hang(
				house,
				Forms.door(Shape, 2.1, 3.5, { frame = 0xC98B5C, door = c.second, knob = 0xFFD23F }),
				-0.9,
				0,
				1.6
			)
			Forms.hang(house, Forms.window(Shape, 1.7, { frame = 0xC98B5C, glass = 0x9BE1FF }), 2, 3.3, 0)
			return make.Craft.toon(house, { seed = 7, strokes = 3, round = { close = 0.08, most = 780 } })
		end,
	},
}
