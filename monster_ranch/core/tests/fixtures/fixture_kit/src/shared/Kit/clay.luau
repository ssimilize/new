local Forms = require(script.Parent.Parent.Forms)

return {
	["clay/fx_island"] = {
		landmark = true,
		make = function(make)
			local Shape, c = make.Shape, make.colours
			-- Slabs pressed on top of each other, each a little off.
			local isle = Shape.new()
			for i, slab in
				{
					{ 16.6, 3.4, 0, c.second, 0, 0 },
					{ 14.6, 4.2, -3, c.base, 0.8, 0.4 },
					{ 11.2, 4.4, -6.7, c.third, -0.7, 0.3 },
					{ 7.6, 4.6, -10.6, c.base, 0.5, -0.4 },
					{ 4.2, 5, -14.6, 0x9C4A38, 0, 0 },
				}
			do
				local r, h = slab[1], slab[2]
				local disc = Shape.lathe({
					{ 0, 0 },
					{ r * 0.88, 0 },
					{ r, -h * 0.35 },
					{ r * 0.97, -h * 0.75 },
					{ r * 0.82, -h },
					{ 0, -h },
				}, {
					sides = if i < 3 then 40 else 30, -- they stand against the sky
					smooth = 2,
					colour = slab[4],
					wave = function(a)
						return 1 + 0.06 * math.sin(a * 2 + i * 1.7) + 0.035 * math.sin(a * 5 + i)
					end,
				})
				isle:Add(disc, slab[5], slab[3] + (if i == 1 then 0.4 else 0), slab[6])
			end
			return make.Craft.clay(
				isle,
				{ unit = 24, dents = 5, print = 0.1, lumps = 0.018, seed = 2, streaks = 0, fine = 0.19 }
			)
		end,
	},
	["clay/fx_tree"] = function(make)
		local Shape, c = make.Shape, make.colours
		-- A rolled sausage and three flattened balls.
		local tree = Shape.tube({ { 0, 0, 0 }, { 0.6, 3, 0 }, { -0.2, 7, 0 } }, function(t)
			return 1 - 0.35 * t + 0.5 * math.max(0, 0.2 - t) * 5
		end, { sides = 10, smooth = 3, cap = "round", colour = 0x8A4630 })
		local green = 0x7FA650
		tree:Add(Shape.ball(Vector3.new(8, 4.2, 7.2), 5, 2.3):Paint(green), 0.3, 6.6, 0)
		tree:Add(
			Shape.ball(Vector3.new(6, 3.6, 5.6), 4, 2.3):Paint(Shape.Colour.light(green, 0.12)),
			-0.6,
			9.2,
			0.2
		)
		tree:Add(
			Shape.ball(Vector3.new(3.6, 3, 3.4), 4, 2.3):Paint(Shape.Colour.light(green, 0.24)),
			0.2,
			11.4,
			0
		)
		for i = 1, 6 do
			local a = i * 1.05 + 0.4
			tree:Add(
				Shape.ball(Vector3.new(1.1, 1.1, 0.6), 2)
					:Paint(if i % 2 == 0 then c.base else c.second)
					:Turn(0, 90 - math.deg(a), 0)
					:Minor(),
				math.cos(a) * (if i % 2 == 0 then 3.8 else 2.8),
				if i % 2 == 0 then 6.6 else 9.3,
				math.sin(a) * (if i % 2 == 0 then 3.5 else 2.7)
			)
		end
		return make.Craft.clay(
			tree,
			{ seed = 3, dents = 3, second = 0x4F7A3A, fine = 0.28, round = { close = 0.02, most = 1750 } }
		)
	end,
	["clay/fx_rock"] = function(make)
		local Shape, c = make.Shape, make.colours
		local rock = Shape.ball(Vector3.new(5.2, 3.8, 4.4), 7, 2.6)
			:Paint(c.accent)
			:Bend(14, 40)
			:Move(0, 1.6, 0)
			:Flat(0)
		rock:Add(Shape.ball(Vector3.new(2.4, 1.8, 2.2), 4, 2.6):Paint(c.third), 2.9, 0.8, 1)
		return make.Craft.clay(rock, {
			seed = 4,
			second = 0x7FC4B4,
			dents = 3,
			print = 0.17,
			fine = 0.2,
			round = { close = 0.01, most = 1700 },
		})
	end,
	["clay/fx_cloud"] = function(make)
		local Shape, c = make.Shape, make.colours
		-- Balls squashed together, seams still there.
		local cloud = Shape.new()
		for i, b in
			{
				{ 0, 0.5, 0, 5.4 },
				{ 3.2, -0.2, 0.3, 4.2 },
				{ -3.2, -0.1, 0.4, 4.4 },
				{ 5.4, -0.7, 0, 2.6 },
				{ -1.2, 1.9, 0.6, 3.4 },
			}
		do
			cloud:Add(
				Shape.ball(Vector3.new(b[4], b[4] * 0.8, b[4] * 0.8), 4, 2.2)
					:Paint(if i % 2 == 0 then c.third else 0xFFF3E0),
				b[1],
				b[2],
				b[3]
			)
		end
		return make.Craft.clay(
			cloud,
			{ seed = 5, dents = 4, print = 0.11, streaks = 0, round = { close = 0.02, most = 2000 } }
		)
	end,
	["clay/fx_gate"] = function(make)
		local Shape, c = make.Shape, make.colours
		-- Two rolls twisted around each other.
		local gate = Shape.new()
		for i, colour in { c.base, c.accent } do
			local points = {}
			for s = 0, 47 do
				local a = s / 48 * 2 * math.pi
				local t = a * 5 + i * math.pi
				local r = 6 + 0.75 * math.cos(t)
				points[s + 1] = { math.cos(a) * r, math.sin(a) * r, 0.75 * math.sin(t) }
			end
			gate:Add(
				Shape.tube(
					points,
					0.95,
					{ closed = true, sides = 10, smooth = 1, colour = colour, parts = 6 }
				)
			)
		end
		return make.Craft.clay(gate, {
			unit = 7,
			seed = 6,
			dents = 2,
			print = 0.12,
			streaks = 0,
			lumps = 0.012,
			fine = 0.6,
			round = { close = 0.02, most = 2350 },
		})
	end,
	["clay/fx_lamp"] = function(make)
		local Shape, c = make.Shape, make.colours
		local lamp = Shape.ball(Vector3.new(3, 1.3, 2.8), 5, 2.4):Paint(c.base):Move(0, 0.45, 0):Flat(0)
		lamp:Add(Shape.tube({ { 0, 0.4, 0 }, { 0.5, 2.6, 0 }, { -0.3, 5.2, 0 } }, function(t)
			return 0.42 + 0.08 * math.sin(t * 9)
		end, { sides = 8, smooth = 3, colour = c.third }))
		-- A pinched cup around the light.
		lamp:Add(
			Shape.lathe(
				{ { 0, 0 }, { 1, 0.2 }, { 1.7, 1.2 }, { 1.95, 2.2 }, { 1.6, 2.1 }, { 1.3, 1.2 }, { 0, 0.6 } },
				{
					sides = 16,
					smooth = 2,
					colour = c.accent,
					wave = function(a, t)
						return 1 + 0.08 * math.sin(a * 5) * math.clamp(t * 2, 0, 1)
					end,
				}
			),
			-0.3,
			5,
			0
		)
		local pieces = make.Craft.clay(lamp, { unit = 5, seed = 2, dents = 3, print = 0.16 })
		return make.Craft.pieces(pieces, {
			make.Craft.piece(Shape.ball(2.2, 4):Paint(0xFFE3A0):Move(-0.3, 6.7, 0), "Neon", { light = true }),
		})
	end,
	["clay/fx_house"] = {
		landmark = true,
		make = function(make)
			local Shape, c = make.Shape, make.colours
			local house = Shape.lathe(
				{ { 0, 0 }, { 3.8, 0 }, { 4.1, 1.4 }, { 3.7, 4 }, { 3, 5.6 }, { 0, 5.8 } },
				{
					sides = 22,
					smooth = 2,
					colour = c.third,
					wave = function(a)
						return 1 + 0.04 * math.sin(a * 2 + 1)
					end,
				}
			)
			-- The roof is one long roll, coiled.
			local coil = {}
			for i = 0, 44 do
				local t = i / 44
				local a = t * 4.2 * 2 * math.pi
				local r = 4.5 * (1 - t) ^ 0.85 + 0.15
				coil[i + 1] = { math.cos(a) * r + t * 0.7, 5.3 + 4.4 * t, math.sin(a) * r }
			end
			house:Add(
				Shape.lathe(
					{ { 0, 0 }, { 4.2, 0 }, { 1.4, 3.4 }, { 0, 4.2 } },
					{ sides = 14, colour = c.base }
				)
					:Move(0.2, 5.3, 0)
			)
			house:Add(Shape.tube(coil, function(t)
				return 0.72 - 0.2 * t
			end, { sides = 12, smooth = 2, cap = "round", colour = c.base }):Minor())
			local pieces = make.Craft.clay(house, {
				seed = 5,
				dents = 3,
				print = 0.12,
				lumps = 0.011,
				streaks = 0,
				fine = 0.24,
				round = { close = 0.02, most = 3400 },
			})
			-- Pressed on afterwards: no thumb has been on the door.
			local front = Shape.new()
			Forms.hang(
				pieces[1].shape,
				Forms.door(Shape, 2.2, 3.5, { frame = c.second, door = c.accent, knob = c.third }),
				-0.7,
				0,
				1.4,
				front
			)
			Forms.hang(
				pieces[1].shape,
				Forms.window(Shape, 1.5, { frame = c.second, glass = 0xBFE3DA }),
				2.1,
				3.3,
				0,
				front
			)
			return make.Craft.pieces(
				pieces,
				make.Craft.clay(front, { unit = 5, dents = 0, streaks = 0, lumps = 0.008, fine = 0.5 })
			)
		end,
	},
}
