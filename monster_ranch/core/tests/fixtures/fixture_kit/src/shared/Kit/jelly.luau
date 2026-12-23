local Forms = require(script.Parent.Parent.Forms)

return {
	["jelly/fx_island"] = {
		landmark = true,
		make = function(make)
			local c = make.colours
			-- A jelly turned out of its mould: ribs, and a bowl of deeper colour below.
			local isle = make.Shape.lathe({
				{ 0, 1.6 },
				{ 8, 1.4 },
				{ 14.4, 0.1 },
				{ 16.6, -3 },
				{ 15.2, -6 },
				{ 11.5, -9.5 },
				{ 7, -14 },
				{ 3.2, -17.5 },
				{ 0, -18.5 },
			}, {
				sides = 32,
				smooth = 2,
				colour = c.base,
				wave = function(a, t)
					return 1
						+ 0.045 * math.sin(a * 8) * math.sin(math.min(1, t * 1.3) * math.pi)
						+ 0.03 * math.sin(a * 3 + 1)
				end,
			})
			return make.Craft.jelly(
				isle,
				{ unit = 22, glow = c.second, bubbles = 16, gloss = 1, core = 0.12 }
			)
		end,
	},
	["jelly/fx_tree"] = function(make)
		local Shape, c = make.Shape, make.colours
		-- Gumdrops on a stick.
		local tree = Shape.new()
		for i, drop in { { 3.7, 4.1, 3, c.second }, { 3, 3.7, 6, c.accent }, { 2.1, 3.3, 8.8, c.third } } do
			local r, h = drop[1], drop[2]
			tree:Add(
				Shape.lathe({
					{ 0, 0 },
					{ r * 0.8, 0.05 },
					{ r, h * 0.2 },
					{ r * 0.86, h * 0.55 },
					{ r * 0.5, h * 0.92 },
					{ 0, h },
				}, { sides = 13, smooth = 2, colour = drop[4] }),
				0.35 * math.sin(i * 2.2),
				drop[3],
				0.3 * math.cos(i * 1.7)
			)
		end
		tree:Add(Shape.tube({ { 0, 0, 0 }, { 0.25, 1.8, 0 }, { 0, 3.6, 0 } }, function(t)
			return 0.95 - 0.35 * t
		end, { sides = 10, smooth = 2, cap = "round", colour = c.accent }))
		return make.Craft.jelly(tree, { unit = 8, bubbles = 6 })
	end,
	["jelly/fx_rock"] = function(make)
		local Shape, c = make.Shape, make.colours
		local rock =
			Shape.ball(Vector3.new(4.6, 3.4, 4), 5, 3.4):Paint(c.accent):Turn(0, 20, 0):Move(0, 1.6, 0)
		rock:Add(Shape.ball(Vector3.new(2.6, 2.2, 2.5), 4, 3.4):Paint(c.second):Turn(8, -30, 0), 2.8, 1, 1.2)
		return make.Craft.jelly(rock, { gloss = 3 })
	end,
	["jelly/fx_cloud"] = function(make)
		local cloud = make.Shape.puff({
			{ 0, 0.4, 0, 2.6 },
			{ 3.1, -0.2, 0.3, 2 },
			{ -3, 0, 0.3, 2.1 },
			{ 1.3, 1.9, 0, 1.7 },
			{ -1.5, 1.6, 0.6, 1.5 },
		}, { detail = 6, blend = 0.35, colour = 0xFFC9EC })
		return make.Craft.jelly(cloud, { glow = make.colours.second, bubbles = 9, gloss = 4 })
	end,
	["jelly/fx_gate"] = function(make)
		local Shape, c = make.Shape, make.colours
		local ring = Shape.tube(
			Forms.ring(26, function(a)
				return 5.8 + 0.18 * math.sin(a * 2)
			end),
			1.5,
			{ closed = true, sides = 10, smooth = 1, colour = c.second }
		)
		return make.Craft.jelly(ring, { unit = 9, glow = c.accent, gloss = 5, bubbles = 14, core = 0.35 })
	end,
	["jelly/fx_lamp"] = function(make)
		local Shape, c = make.Shape, make.colours
		local lamp = Shape.lathe(
			{ { 0, 0 }, { 1.4, 0 }, { 1.5, 0.4 }, { 1.1, 0.8 }, { 0, 0.95 } },
			{ sides = 14, smooth = 2, colour = c.base }
		)
		lamp:Add(
			Shape.tube(
				{ { 0, 0.5, 0 }, { 0.3, 3, 0 }, { 0, 5.6, 0 } },
				0.3,
				{ sides = 8, smooth = 2, cap = "round", colour = 0xFFF3FA }
			)
		)
		lamp:Add(Shape.ball(3.4, 5):Paint(c.accent), 0, 6.6, 0)
		local pieces = make.Craft.jelly(lamp, { unit = 5, core = 0.3, bubbles = 5 })
		local heart = Shape.ball(1.3, 3):Paint(0xFFF2B0):Move(0, 6.6, 0)
		return make.Craft.pieces(pieces, { make.Craft.piece(heart, "Neon", { light = true }) })
	end,
	["jelly/fx_house"] = {
		landmark = true,
		make = function(make)
			local Shape, c = make.Shape, make.colours
			local house = Shape.lathe(
				{ { 0, 0 }, { 3.9, 0 }, { 4.3, 1 }, { 4, 3.6 }, { 3.4, 5.4 }, { 1.9, 6.8 }, { 0, 7.2 } },
				{
					sides = 24,
					smooth = 2,
					colour = c.third,
					wave = function(a)
						return 1 + 0.03 * math.sin(a * 8)
					end,
				}
			)
			house:Add(
				Shape.lathe(
					{ { 0, 0 }, { 1.2, 0.1 }, { 1.5, 0.9 }, { 0.8, 1.7 }, { 0.25, 2.6 }, { 0, 2.8 } },
					{ sides = 14, smooth = 2, colour = c.second }
				),
				0,
				6.9,
				0
			)
			local pieces = make.Craft.jelly(
				house,
				{ bubbles = 10, gloss = 3, core = 0.16, round = { close = 0.02, most = 1500 } }
			)
			local wall, solid = pieces[1].shape, Shape.new()
			Forms.hang(
				wall,
				Forms.door(Shape, 2.2, 3.4, { frame = c.second, door = 0xFFF0F8, knob = c.accent }),
				-0.5,
				0,
				1,
				solid
			)
			Forms.hang(
				wall,
				Forms.window(Shape, 1.5, { frame = c.second, glass = 0xE6FBFF }),
				2.05,
				3.4,
				0,
				solid
			)
			solid:Shade()
			return make.Craft.pieces(pieces, { make.Craft.piece(solid, "SmoothPlastic") })
		end,
	},
}
