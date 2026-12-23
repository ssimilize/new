local Forms = require(script.Parent.Parent.Forms)

return {
	["painted/fx_island"] = {
		landmark = true,
		make = function(make)
			local c = make.colours
			local isle = make.Shape.isle(
				17,
				15,
				{ top = c.second, side = 0x7A5C86, seed = 5, dome = 1.8, lip = 4.6, teeth = 3 }
			)
			return make.Craft.painted(isle, {
				unit = 26,
				strokes = 120,
				size = 0.27,
				drips = 9,
				accents = { c.third, c.accent, 0xF2C14E },
			})
		end,
	},
	["painted/fx_tree"] = function(make)
		local Shape, c = make.Shape, make.colours
		local tree = Shape.tube({ { 0, 0, 0 }, { -0.8, 3, 0 }, { 0.6, 6, 0 }, { 0, 8, 0 } }, function(t)
			return 1.1 - 0.6 * t + math.max(0, 0.2 - t) * 3
		end, { sides = 9, smooth = 2, colour = 0x6B3F5A })
		local crown = Shape.puff(
			{ { 0, 0, 0, 3.7 }, { 2.5, 0.7, 0.4, 2.5 }, { -2.7, -0.4, 0.3, 2.5 }, { 0.2, 2.8, 0, 2.5 } },
			{ detail = 5, blend = 0.3, colour = c.second }
		)
		tree:Add(crown, 0, 9.4, 0)
		return make.Craft.painted(tree, {
			seed = 3,
			round = { close = 0.05, most = 950 },
			strokes = 38,
			drips = 5,
			accents = { 0xF2C14E, c.base, c.third },
		})
	end,
	["painted/fx_rock"] = function(make)
		local Shape = make.Shape
		local rock =
			Shape.ball(Vector3.new(5.6, 4.2, 4.6), 5, 2.8):Paint(0x6E8FC4):Lumps(0.4, 2.4, 3):Move(0, 1.7, 0)
		return make.Craft.painted(
			rock,
			{ seed = 6, strokes = 30, size = 0.42, drips = 2, accents = { 0xE9D8B4, 0xB06BA0 } }
		)
	end,
	["painted/fx_cloud"] = function(make)
		local cloud = make.Shape.puff({
			{ 0, 0.4, 0, 2.7 },
			{ 3.2, 0, 0.4, 2.1 },
			{ -3.2, 0.1, 0.2, 2.2 },
			{ 5.2, -0.5, 0, 1.3 },
			{ -1, 1.7, 0.4, 2 },
		}, { detail = 5, blend = 0.3, colour = 0xF6EEDC })
		return make.Craft.painted(cloud, {
			seed = 2,
			strokes = 46,
			size = 0.34,
			drips = 6,
			accents = { 0x9DB9E8, 0xF0B8A8 },
			-- Swirls, like wind.
			flow = function(x, y, z)
				local a = math.atan2(y, x) + 0.6
				return -math.sin(a), math.cos(a) * 0.7, 0.2 * z
			end,
		})
	end,
	["painted/fx_gate"] = function(make)
		local Shape, c = make.Shape, make.colours
		local ring = Shape.tube(
			Forms.ring(24, function(a)
				return 5.9 + 0.3 * math.sin(a * 2 + 0.5)
			end),
			function(t)
				return 1.3 + 0.35 * math.sin(t * 2 * math.pi)
			end,
			{ closed = true, sides = 10, smooth = 1, colour = c.third }
		)
		return make.Craft.painted(ring, {
			unit = 9,
			seed = 4,
			strokes = 46,
			size = 0.36,
			drips = 8,
			accents = { 0xF2C14E, c.accent },
			-- Once around.
			flow = function(x, y)
				local r = math.max(math.sqrt(x * x + y * y), 1e-3)
				return -y / r, x / r, 0.25
			end,
		})
	end,
	["painted/fx_lamp"] = function(make)
		local Shape, c = make.Shape, make.colours
		local lamp = Shape.lathe(
			{ { 0, 0 }, { 1.4, 0 }, { 1.2, 0.5 }, { 0.4, 1.1 }, { 0.32, 5.4 }, { 0, 5.5 } },
			{ sides = 9, smooth = 2, colour = 0x2E4FA5 }
		):Bend(10, 180)
		lamp:Add(
			Shape.lathe(
				{ { 0, 3 }, { 1, 2.6 }, { 2, 0.2, true }, { 1.7, 0.1 }, { 0, 0.6 } },
				{ sides = 12, smooth = 2, colour = c.third }
			),
			-0.5,
			5.4,
			0
		)
		local pieces = make.Craft.painted(lamp, { unit = 5, seed = 5, strokes = 26, drips = 5 })
		return make.Craft.pieces(pieces, {
			make.Craft.piece(Shape.ball(1.9, 4):Paint(0xFFE08A):Move(-0.5, 5.4, 0), "Neon", { light = true }),
		})
	end,
	["painted/fx_house"] = {
		landmark = true,
		make = function(make)
			local Shape, c = make.Shape, make.colours
			local house = Shape.box(
				Vector3.new(7, 6, 6),
				{ round = 0.7, steps = 2, cells = 3, bulge = 0.3, colour = 0xF0DDB4 }
			)
				:Taper(1.05, 0.95)
				:Move(0, 2.9, 0)
			house:Add(
				Shape.lathe(
					{ { 0, 6.4 }, { 2.4, 2.8 }, { 5.6, -0.3 }, { 5.2, -0.9 }, { 0, -0.4 } },
					{ sides = 14, smooth = 2, colour = c.third }
				):Bend(16, 170),
				0,
				6,
				0
			)
			Forms.hang(
				house,
				Forms.door(Shape, 2.2, 3.5, { frame = c.accent, door = c.base, knob = 0xF2C14E }),
				-0.9,
				0,
				1.6
			)
			Forms.hang(house, Forms.window(Shape, 1.6, { frame = c.accent, glass = 0xFFE9A8 }), 2, 3.3, 0)
			return make.Craft.painted(house, {
				seed = 8,
				round = { close = 0.05, most = 1250 },
				strokes = 82,
				size = 0.26,
				drips = 8,
				accents = { 0xF2C14E, 0xE9A7A0 },
				-- Not across the door and the window.
				where = function(x, y, z)
					return not (
						z > 2
						and y < 5.4
						and (math.abs(x + 0.9) < 2.4 and y < 4.6 or math.abs(x - 2) < 1.8 and y > 2)
					)
				end,
				-- Down the roof, across the walls.
				flow = function(x, y, z, nx, ny, nz)
					if y > 5.6 then
						return x, -4, z
					end
					return -nz, 0.15 * math.sin(x * 2) + ny * 0, nx
				end,
			})
		end,
	},
}
