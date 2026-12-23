local Forms = require(script.Parent.Parent.Forms)

return {
	["fluff/fx_island"] = {
		landmark = true,
		make = function(make)
			local Shape, c = make.Shape, make.colours
			local isle = Shape.puff({
				{ 0, 0, 0, 12 },
				{ 9, 0.4, 2, 7.5 },
				{ -9, 0.2, 1, 7.6 },
				{ 1, 0.4, 8.4, 7.4 },
				{ 0, 0.4, -8.4, 7.4 },
				{ 1, -7, 0, 6.4 },
			}, { detail = 9, blend = 0.3, colour = c.second })
			-- Flat enough to walk on, white above, dusk below the rim (a tuft has one colour: no change where one walks).
			isle:Scale(1, 0.95, 1)
			for n = 1, #isle.y do
				if isle.y[n] > 0 then
					isle.y[n] *= 0.24
				end
			end
			isle:Touch():Move(0, -1.6, 0)
			isle:Paint(function(_, y)
				return Shape.Colour.mix(c.second, 0xFFFFFF, math.clamp((y + 11) / 7, 0, 1))
			end)
			return make.Craft.fluff(isle, { unit = 22, puffs = 230, length = 0.17 })
		end,
	},
	["fluff/fx_tree"] = function(make)
		local Shape, c = make.Shape, make.colours
		local tree = Shape.tube({ { 0, 0, 0 }, { 0.6, 3, 0 }, { 0, 7, 0 } }, function(t)
			return 0.85 - 0.25 * t
		end, { sides = 9, smooth = 2, colour = 0xA48BC9 })
		tree:Add(Shape.ball(8, 5):Paint(c.accent), 0, 8.6, 0)
		tree:Add(Shape.ball(4, 4):Paint(c.third), 2.6, 5.4, 1.6)
		return make.Craft.fluff(tree, {
			locks = 300,
			unit = 9,
			where = function(_, y)
				return y > 3.2
			end,
		})
	end,
	["fluff/fx_rock"] = function(make)
		local rock = make.Shape.ball(Vector3.new(5, 3.8, 4.4), 5):Paint(make.colours.third):Move(0, 1.8, 0)
		return make.Craft.fluff(rock, { puffs = 95, length = 0.3 })
	end,
	["fluff/fx_cloud"] = function(make)
		local cloud = make.Shape.puff({
			{ 0, 0.4, 0, 2.6 },
			{ 3.1, 0, 0.3, 2 },
			{ -3.1, 0, 0.3, 2.1 },
			{ 5, -0.5, 0, 1.2 },
			{ -0.8, 1.6, 0.3, 2 },
		}, { detail = 5, blend = 0.3, colour = 0xFFFFFF })
		return make.Craft.fluff(cloud, { puffs = 95, length = 0.26 })
	end,
	["fluff/fx_gate"] = function(make)
		local Shape, c = make.Shape, make.colours
		local ring = Shape.tube(
			Forms.ring(20, function(a)
				return 5.8 + 0.2 * math.sin(a * 3)
			end),
			1.25,
			{ closed = true, sides = 7, smooth = 1, colour = 0xFFFFFF }
		)
		ring:Paint(function(x, y)
			local share = math.atan2(y, x) / math.pi / 2 + 0.5
			local three = { c.third, c.accent, c.second, c.third }
			local at = share * 3
			local i = math.min(math.floor(at), 2)
			return Shape.Colour.mix(three[i + 1], three[i + 2], at - i)
		end)
		return make.Craft.fluff(ring, { unit = 8, locks = 330, length = 0.17 })
	end,
	["fluff/fx_lamp"] = function(make)
		local Shape, c = make.Shape, make.colours
		local lamp = Shape.ball(Vector3.new(3.2, 1.6, 3), 4):Paint(c.second):Move(0, 0.7, 0)
		lamp:Add(
			Shape.tube(
				{ { 0, 1, 0 }, { 0.4, 3.2, 0 }, { 0, 5.4, 0 } },
				0.24,
				{ sides = 7, smooth = 2, colour = 0xA48BC9 }
			)
		)
		-- A dandelion.
		local seed = Shape.new()
		local spots = Shape.ball(2.2, 3):Spots(46, 3)
		for _, at in spots do
			local tuft = Shape.tube(
				{ { 0, 0, 0 }, { 0, 1.5, 0 } },
				0.16,
				{ sides = 3, cap = "point", colour = 0xFFF6E4 }
			)
			make.Craft.Details.stand(seed, tuft, at, 1, 0, 1, 0.2, 0)
		end
		lamp:Add(seed:Minor(), 0, 6.8, 0)
		local pieces = make.Craft.fluff(lamp, {
			unit = 4,
			locks = 60,
			length = 0.22,
			where = function(_, y)
				return y < 1.6
			end,
		})
		return make.Craft.pieces(
			pieces,
			{ make.Craft.piece(Shape.ball(2, 4):Paint(0xFFF0B8):Move(0, 6.8, 0), "Neon", { light = true }) }
		)
	end,
	["fluff/fx_house"] = {
		landmark = true,
		make = function(make)
			local Shape, c = make.Shape, make.colours
			local house = Shape.ball(Vector3.new(8.2, 7, 7), 6, 2.6):Paint(0xFFF6F0):Move(0, 3, 0):Flat(0)
			house:Add(
				Shape.lathe(
					{ { 0, 4.6 }, { 1.3, 3.8 }, { 3.4, 1.6 }, { 4.9, -0.2 }, { 3.4, -0.8 }, { 0, -0.4 } },
					{ sides = 16, smooth = 2, colour = c.third }
				):Bend(14, 0),
				0,
				5.8,
				0
			)
			local wall = house:Clone()
			local pieces = make.Craft.fluff(house, {
				locks = 590,
				length = 0.11,
				-- Not in front of the door and the window.
				where = function(x, y, z)
					return not (
						z > 1.6
						and (math.abs(x + 0.7) < 1.7 and y < 4.2 or (x - 2) ^ 2 + (y - 3.3) ^ 2 < 1.5)
					)
				end,
			})
			local solid = Shape.new()
			Forms.hang(
				wall,
				Forms.door(Shape, 2.2, 3.4, { frame = 0xA48BC9, door = c.accent, knob = 0xFFF0B8 }),
				-0.7,
				0,
				1.6,
				solid
			)
			Forms.hang(
				wall,
				Forms.window(Shape, 1.6, { frame = 0xA48BC9, glass = 0xFFF0B8 }),
				2,
				3.3,
				0,
				solid
			)
			return make.Craft.pieces(pieces, { make.Craft.piece(solid:Shade(), "SmoothPlastic") })
		end,
	},
}
