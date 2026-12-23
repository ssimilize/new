local Forms = require(script.Parent.Parent.Forms)

return {
	["foil/fx_island"] = {
		landmark = true,
		make = function(make)
			local Shape, c = make.Shape, make.colours
			-- A flat round balloon with a cone balloon tied under it.
			local isle = Shape.lathe(
				{ { 0, 1.5 }, { 9, 1.2 }, { 15, -0.2 }, { 17, -2.6 }, { 15, -5 }, { 9, -6.4 }, { 0, -6.8 } },
				{ sides = 40, smooth = 2, colour = c.accent }
			)
			isle:Add(
				Shape.lathe(
					{ { 0, -5 }, { 9.6, -6 }, { 11.4, -8.4 }, { 8.4, -12.4 }, { 3, -17 }, { 0, -18.4 } },
					{ sides = 24, smooth = 2, colour = c.second }
				)
			)
			isle:Add(make.Craft.Details.knot(4, c.second), 0, -18, 0)
			return make.Craft.foil(isle, {
				unit = 24,
				seam = function(_, y)
					return y + 2.6
				end,
				bulbs = 0.035,
				wrinkles = 30,
				fine = 0.24,
				grain = 1.7,
			})
		end,
	},
	["foil/fx_tree"] = function(make)
		local Shape, c = make.Shape, make.colours
		local tree =
			Shape.slab(Shape.Outline.cloud(9.4, 8, 6, 4), 0.1, { puff = 2.5, rings = 4, colour = 0x39E39B })
				:Move(0, 9, 0)
		tree:Add(
			Shape.slab(
				Shape.Outline.smooth(
					{ { 1.5, 0 }, { 0.9, 3 }, { 1, 6 }, { -1, 6 }, { -0.9, 3 }, { -1.5, 0 } },
					3
				),
				0.1,
				{ puff = 0.9, rings = 3, colour = c.second }
			):Move(0, 0, 0)
		)
		return make.Craft.foil(
			tree,
			{ seed = 2, wrinkles = 16, fine = 0.24, round = { close = 0.05, most = 1000 } }
		)
	end,
	["foil/fx_rock"] = function(make)
		local Shape, c = make.Shape, make.colours
		local rock =
			Shape.slab(Shape.Outline.star(5, 3, 1.7, 0.9), 0.1, { puff = 1.5, rings = 6, colour = c.base })
				:Turn(0, 0, 12)
				:Move(0, 2.4, 0)
		return make.Craft.foil(rock, { seed = 3, wrinkles = 26 })
	end,
	["foil/fx_cloud"] = function(make)
		local cloud = make.Shape.slab(
			make.Shape.Outline.cloud(12, 6.4, 5, 3),
			0.1,
			{ puff = 2.7, rings = 4, colour = make.colours.third }
		)
		return make.Craft.foil(
			cloud,
			{ seed = 4, wrinkles = 18, fine = 0.24, round = { close = 0.05, most = 1000 } }
		)
	end,
	["foil/fx_gate"] = function(make)
		local Shape, c = make.Shape, make.colours
		-- A ring balloon, its seam inside and outside.
		local ring = Shape.tube(
			Forms.ring(24, function(a)
				return 5.9 + 0.12 * math.sin(a * 10)
			end),
			1.45,
			{ closed = true, sides = 12, smooth = 2, colour = c.second }
		)
		return make.Craft.foil(ring, { unit = 10, bulbs = 0.1, wrinkles = 5, fine = 0.4, gloss = 2 })
	end,
	["foil/fx_lamp"] = function(make)
		local Shape, c = make.Shape, make.colours
		local lamp = Shape.lathe(
			{ { 0, 0 }, { 1.4, 0 }, { 1.5, 0.5 }, { 0.5, 1.1 }, { 0.3, 5.6 }, { 0, 5.7 } },
			{ sides = 12, smooth = 2, colour = c.third }
		)
		lamp:Add(
			Shape.slab(Shape.Outline.heart(3.6, 24), 0.1, { puff = 1.1, rings = 5, colour = c.second }),
			0,
			7.2,
			0
		)
		return make.Craft.foil(lamp, {
			unit = 5,
			seam = function(_, y, z)
				return if y > 5 then z else 1
			end,
			bulbs = 0.09,
			wrinkles = 10,
		})
	end,
	["foil/fx_house"] = {
		landmark = true,
		make = function(make)
			local Shape, c = make.Shape, make.colours
			local body = Shape.box(
				Vector3.new(7.2, 5.6, 5.4),
				{ round = 1.7, steps = 2, cells = 4, bulge = 0.9, colour = c.base }
			):Move(0, 2.9, 0)
			local outline = Shape.Outline.smooth({
				{ 5.2, -1 },
				{ 4.6, 0.6 },
				{ 0.8, 4.4 },
				{ -0.8, 4.4 },
				{ -4.6, 0.6 },
				{ -5.2, -1 },
				{ 0, -1.4 },
			}, 3)
			body:Add(Shape.slab(outline, 1.4, { puff = 2.7, rings = 5, colour = c.second }), 0, 6.5, 0)
			local pieces = make.Craft.foil(
				body,
				{ bulbs = 0.045, wrinkles = 20, fine = 0.22, round = { close = 0.03, most = 2200 } }
			)
			local wall, solid = pieces[1].shape, Shape.new()
			Forms.hang(
				wall,
				Forms.door(Shape, 2.2, 3.5, { frame = c.second, door = 0x35E0FF, knob = 0xFFFFFF }),
				-0.7,
				0,
				1.6,
				solid
			)
			Forms.hang(
				wall,
				Forms.window(Shape, 1.6, { frame = c.second, glass = 0xFFF6B0 }),
				2,
				3.2,
				0,
				solid
			)
			return make.Craft.pieces(
				pieces,
				{ make.Craft.piece(solid:Shade(), "Foil", { reflectance = 0.12, unit = 5 }) }
			)
		end,
	},
}
