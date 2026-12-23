local Forms = require(script.Parent.Parent.Forms)

return {
	["moon/fx_island"] = {
		landmark = true,
		make = function(make)
			local c = make.colours
			local isle = make.Shape.isle(
				17,
				17,
				{ top = c.base, side = c.second, seed = 4, dome = 1.2, lip = 2, sides = 26, teeth = 5 }
			)
			return make.Craft.moon(
				isle,
				{ unit = 25, craters = 6, crater = 0.13, crystals = 4, seed = 3, fine = 0.2 }
			)
		end,
	},
	["moon/fx_tree"] = function(make)
		local Shape, c = make.Shape, make.colours
		-- Balanced stones with crystals for leaves.
		local tree = Shape.new()
		for i, s in { { 3.4, 2.4, 1 }, { 2.4, 2.2, 3 }, { 3, 2, 4.8 }, { 1.8, 1.8, 6.4 } } do
			tree:Add(
				Shape.ball(Vector3.new(s[1], s[2], s[1]), 3, 3)
					:Paint(if i % 2 == 0 then c.base else c.second)
					:Turn(8 * i, 30 * i, 0),
				0.3 * math.sin(i * 2),
				s[3],
				0
			)
		end
		for i, s in
			{
				{ 0, 6.8, 0, 5, 0 },
				{ 0.3, 6.4, 0.4, 3.6, -40 },
				{ -0.3, 6.4, 0, 3.8, 38 },
				{ 0.8, 4.6, 0.6, 2.8, -66 },
				{ -0.9, 4.6, 0.3, 2.6, 62 },
				{ 0, 6.6, 0.4, 2.8, -12 },
			}
		do
			local stone = make.Craft.Details.crystal(s[4], s[4] * 0.32, 0x8FC4FF, i)
			stone:Plain("rod")
			tree:Add(stone:Turn(if i == 6 then 40 else 6, 0, s[5]), s[1], s[2], s[3])
		end
		return make.Craft.moon(tree, { unit = 7, craters = 0, crystals = 0, dust = false })
	end,
	["moon/fx_rock"] = function(make)
		local c = make.colours
		local rock = make.Shape.ball(Vector3.new(6, 4.6, 5), 7, 2.5):Paint(c.base):Move(0, 1.9, 0)
		return make.Craft.moon(rock, { seed = 2, craters = 5, crater = 0.24, crystals = 1 })
	end,
	["moon/fx_cloud"] = function(make)
		local Shape, c = make.Shape, make.colours
		-- Rubble that floats together.
		local cloud = Shape.new()
		for i, b in
			{
				{ 0, 0, 0, 4.4 },
				{ 4, 0.6, 0.4, 3 },
				{ -4, -0.3, 0, 3.4 },
				{ 6.4, -0.8, 0, 1.6 },
				{ -1.6, 2.6, 0.4, 2 },
				{ -6.2, 1.2, 0.6, 1.4 },
			}
		do
			cloud:Add(
				Shape.ball(Vector3.new(b[4], b[4] * 0.8, b[4] * 0.9), if b[4] > 3 then 4 else 2, 2.4)
					:Paint(if i % 2 == 0 then c.second else c.base)
					:Lumps(b[4] * 0.1, b[4] * 0.5, i)
					:Turn(20 * i, 50 * i, 0),
				b[1],
				b[2],
				b[3]
			)
		end
		return make.Craft.moon(cloud, { seed = 5, craters = 5, crater = 0.13, crystals = 1, veins = false })
	end,
	["moon/fx_gate"] = function(make)
		local Shape, c = make.Shape, make.colours
		-- Cut blocks in a circle, a thread of light through all of them.
		local gate = Shape.new()
		local count = 11
		for i = 0, count - 1 do
			local a = i / count * 2 * math.pi + math.pi / 2
			local block = Shape.box(
				Vector3.new(2.9 + 0.3 * math.sin(i * 3), 2.6 + 0.5 * math.cos(i * 2), 2.4),
				{ round = 0.2, steps = 1, colour = if i % 3 == 1 then c.second else c.base }
			)
			gate:Add(
				block:Turn(0, 5 * math.sin(i * 4), math.deg(a) + 90),
				math.cos(a) * 5.9,
				math.sin(a) * 5.9,
				0
			)
		end
		local pieces = make.Craft.moon(
			gate,
			{ unit = 9, seed = 7, craters = 2, crater = 0.11, crystals = 0, veins = false, fine = 0.4 }
		)
		local thread = Shape.tube(
			Forms.ring(24, function()
				return 5.9
			end),
			0.13,
			{ closed = true, sides = 4, smooth = 1, colour = 0x4DA3FF }
		)
		local light = Shape.new():Add(thread, 0, 0, 1.22):Add(thread, 0, 0, -1.22)
		return make.Craft.pieces(pieces, { make.Craft.piece(light:Minor(), "Neon", { light = true }) })
	end,
	["moon/fx_lamp"] = function(make)
		local Shape, c = make.Shape, make.colours
		local lamp = Shape.lathe(
			{ { 0, 0 }, { 1.5, 0 }, { 1.4, 0.6 }, { 0.7, 0.9 }, { 0.5, 4.6 }, { 0.9, 5.2 }, { 0, 5.4 } },
			{ sides = 6, soft = 10, colour = c.second }
		)
		local pieces = make.Craft.moon(lamp, { unit = 4, craters = 0, crystals = 0, veins = false })
		local glow = make.Craft.Details.crystal(3.4, 1.5, 0x9FD0FF, 2):Plain("ball"):Move(0, 5.2, 0)
		return make.Craft.pieces(pieces, { make.Craft.piece(glow, "Neon", { light = true }) })
	end,
	["moon/fx_house"] = {
		landmark = true,
		make = function(make)
			local Shape, c = make.Shape, make.colours
			local house = Shape.lathe(
				{ { 0, 0 }, { 4.4, 0 }, { 4.5, 1 }, { 4, 3.4 }, { 2.6, 5.6 }, { 0, 6.6 } },
				{ sides = 22, smooth = 2, colour = c.base }
			)
			house:Add(
				Shape.lathe(
					{ { 0, 0 }, { 1.5, 0 }, { 1.7, 0.7 }, { 0.7, 1.2 }, { 0, 1.3 } },
					{ sides = 8, colour = c.second }
				),
				0,
				6.1,
				0
			)
			local pieces = make.Craft.moon(house, { craters = 4, crater = 0.15, crystals = 2, seed = 9 })
			local solid = Shape.new()
			Forms.hang(
				pieces[1].shape,
				Forms.door(Shape, 2.2, 3.5, { frame = 0x4A5068, door = 0x4DA3FF, knob = 0xFFF3B0 }),
				-0.5,
				0,
				1.4,
				solid
			)
			Forms.hang(
				pieces[1].shape,
				Forms.window(Shape, 1.6, { frame = 0x4A5068, glass = 0xFFF3B0 }),
				2.2,
				3.2,
				0,
				solid
			)
			return make.Craft.pieces(pieces, { make.Craft.piece(solid:Shade(), "SmoothPlastic") })
		end,
	},
}
