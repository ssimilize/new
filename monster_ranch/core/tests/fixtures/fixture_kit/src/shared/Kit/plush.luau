local Forms = require(script.Parent.Parent.Forms)

return {
	["plush/fx_island"] = {
		landmark = true,
		make = function(make)
			local Shape, c = make.Shape, make.colours
			-- A cushion on a cushion.
			local isle = Shape.lathe({
				{ 0, 1.4 },
				{ 9, 1.1 },
				{ 14.5, 0 },
				{ 16.6, -2.6 },
				{ 15, -4.8 },
				{ 11, -5.6 },
				{ 0, -5.4 },
			}, { sides = 26, smooth = 2, colour = c.second })
			isle:Add(
				Shape.lathe(
					{ { 0, -4 }, { 11.4, -4.4 }, { 13, -7.4 }, { 10.6, -11 }, { 6, -14.4 }, { 0, -16 } },
					{ sides = 22, smooth = 2, colour = c.base }
				)
			)
			local function round(y: number)
				return function(_, height)
					return height - y
				end
			end
			local cut = {}
			for i = 0, 2 do
				local a = i / 3 * math.pi + 0.3
				cut[i + 1] = function(x, _, z)
					return x * math.cos(a) + z * math.sin(a)
				end
			end
			return make.Craft.plush(isle, {
				unit = 24,
				seams = { round(-2.6), cut[1], cut[2], cut[3] },
				thread = 0xFFF6E0,
				patch = c.accent,
				button = c.third,
				stitch = 0.045,
				fine = 0.34,
				round = { close = 0.08, most = 1300 },
			})
		end,
	},
	["plush/fx_tree"] = function(make)
		local Shape, c = make.Shape, make.colours
		local tree = Shape.tube({ { 0, 0, 0 }, { 0.2, 2, 0 }, { 0, 4.5, 0 } }, function(t)
			return 1.1 - 0.2 * t
		end, { sides = 10, smooth = 2, cap = "round", colour = 0xC89A7B })
		-- One stuffed leaf, fat enough to hug.
		local crown = Shape.lathe(
			{ { 0, 0 }, { 2.6, 0.2 }, { 4, 2.2 }, { 3.6, 5 }, { 2, 7.8 }, { 0, 9.2 } },
			{ sides = 16, smooth = 2, colour = c.second }
		)
			:Scale(1, 1, 0.82)
			:Bend(14, 0)
		tree:Add(crown, 0, 3.4, 0)
		return make.Craft.plush(tree, {
			thread = 0xFFFFFF,
			patch = c.third,
			button = c.base,
			fine = 0.22,
			round = { close = 0.03, most = 1100 },
			-- The seam runs over the leaf, not down the trunk.
			seams = {
				function(x, y, z)
					return if y > 3.6 then x - 0.4 + 0.3 * math.sin(y * 0.7) + 0.15 * z else 1
				end,
			},
		})
	end,
	["plush/fx_rock"] = function(make)
		local Shape, c = make.Shape, make.colours
		local rock = Shape.ball(Vector3.new(5.4, 3.6, 4.6), 7, 2.4):Paint(c.accent):Move(0, 1.6, 0)
		return make.Craft.plush(rock, { seed = 0.5, patch = c.third, stitch = 0.07, round = true })
	end,
	["plush/fx_cloud"] = function(make)
		local cloud = make.Shape.slab(
			make.Shape.Outline.cloud(12, 6.4, 5, 3),
			0.8,
			{ puff = 2.6, rings = 6, colour = 0xFFFDF8 }
		)
		return make.Craft.plush(cloud, {
			fine = 0.17,
			seams = {
				function(_, _, z)
					return z
				end,
			},
			thread = make.colours.base,
			button = make.colours.accent,
			stitch = 0.07,
		})
	end,
	["plush/fx_gate"] = function(make)
		local Shape, c = make.Shape, make.colours
		local ring = Shape.tube(
			Forms.ring(16, function()
				return 5.9
			end),
			1.6,
			{ closed = true, sides = 14, smooth = 3, colour = c.base }
		)
		-- Sewn from eight pieces of two cloths.
		ring:Split(function(x, y)
			return math.sin(math.atan2(y, x) * 4)
		end, c.third, c.base)
		return make.Craft.plush(ring, {
			fine = 0.17,
			unit = 8,
			seams = {
				function(x, y)
					return math.sin(math.atan2(y, x) * 4) * 1.4
				end,
			},
			thread = 0xFFFFFF,
			stitch = 0.09,
		})
	end,
	["plush/fx_lamp"] = function(make)
		local Shape, c = make.Shape, make.colours
		local lamp = Shape.ball(Vector3.new(3.2, 1.6, 3.2), 5, 2.4):Paint(c.accent):Move(0, 0.7, 0)
		lamp:Add(
			Shape.tube(
				{ { 0, 0.8, 0 }, { 0.3, 3.4, 0 }, { 0, 5.6, 0 } },
				0.45,
				{ sides = 9, smooth = 2, colour = c.third }
			)
		)
		lamp:Add(
			Shape.slab(
				Shape.Outline.star(5, 2.5, 1.35, 0.9),
				0.5,
				{ puff = 0.9, rings = 4, colour = c.third }
			)
				:Turn(0, 0, 10),
			0,
			7.2,
			0
		)
		local pieces = make.Craft.plush(lamp, {
			unit = 5,
			thread = 0xFFFFFF,
			seams = {
				function(_, y, z)
					return if y > 4.8 then z else 1
				end,
			},
			stitch = 0.07,
		})
		local eyes = Shape.new()
		for _, side in { -1, 1 } do
			eyes:Add(Shape.ball(Vector3.new(0.34, 0.5, 0.3), 2):Paint(0x4A3357), side * 0.55, 7.3, 1.1)
		end
		return make.Craft.pieces(pieces, { make.Craft.piece(eyes:Minor(), "SmoothPlastic") })
	end,
	["plush/fx_house"] = {
		landmark = true,
		make = function(make)
			local Shape, c = make.Shape, make.colours
			local house = Shape.box(
				Vector3.new(7.4, 5.8, 6.2),
				{ round = 1.5, steps = 2, cells = 4, bulge = 0.7, colour = 0xFFF1DC }
			):Move(0, 2.8, 0)
			-- The roof is a big triangle cushion.
			local outline = Shape.Outline.smooth({
				{ 5.4, -1.2 },
				{ 5.1, -0.1 },
				{ 0.6, 4.6 },
				{ -0.6, 4.6 },
				{ -5.1, -0.1 },
				{ -5.4, -1.2 },
				{ 0, -1.5 },
			}, 3)
			house:Add(
				Shape.slab(outline, 6.4, { puff = 1, round = 0.9, rings = 4, colour = c.base }),
				0,
				6.4,
				0
			)
			local pieces = make.Craft.plush(house, {
				seams = {
					function(_, y, z)
						return if y > 5.2 then z - 2.7 else 1
					end,
					function(x, y, z)
						return if y > 5.4 and z > 0 then x + 0.25 * math.sin(y * 1.3) else 1
					end,
				},
				stitch = 0.045,
				button = c.accent,
				round = { close = 0.05, most = 1200 },
			})
			local wall, felt = pieces[1].shape, Shape.new()
			Forms.hang(
				wall,
				Forms.door(Shape, 2.2, 3.5, { frame = c.accent, door = c.second, knob = c.third }),
				-0.8,
				0,
				1.6,
				felt
			)
			Forms.hang(
				wall,
				Forms.window(Shape, 1.6, { frame = c.accent, glass = 0xD6F2FF }),
				2,
				3.3,
				0,
				felt
			)
			return make.Craft.pieces(pieces, { make.Craft.piece(felt:Shade(), "Snow") })
		end,
	},
}
