local Forms = require(script.Parent.Parent.Forms)

local BLACK, DARK, MID, PALE = 0x1C1C1F, 0x3A3A3E, 0x8C8982, 0xEFEBE0

return {
	["film/fx_island"] = {
		landmark = true,
		make = function(make)
			local isle = make.Shape.isle(
				17,
				14,
				{ top = 0xBDB8AC, side = DARK, seed = 8, dome = 1.4, lip = 4.6, teeth = 4 }
			)
			return make.Craft.film(
				isle,
				{ unit = 26, rim = 0.32, shine = false, face = { 0.5, -9, isle:Front(0.5, -9) + 0.6, 3.6 } }
			)
		end,
	},
	["film/fx_tree"] = function(make)
		local Shape = make.Shape
		local tree = Shape.tube({ { 0, 0, 0 }, { 0.5, 3, 0 }, { -0.4, 6, 0 }, { 0, 7.4, 0 } }, function(t)
			return 0.95 - 0.25 * t + math.max(0, 0.2 - t) * 4
		end, { sides = 7, smooth = 2, colour = BLACK })
		tree:Add(Shape.ball(Vector3.new(8.4, 7.6, 7), 3, 2.2):Paint(DARK), 0, 9.6, 0)
		-- Arms of rubber hose, hands on the hips.
		for _, side in { -1, 1 } do
			tree:Add(Shape.tube({
				{ side * 0.6, 4.8, 0.3 },
				{ side * 2.6, 4.7, 0.9 },
				{ side * 2.5, 3, 1.1 },
				{ side * 1.6, 2.6, 1.2 },
			}, 0.24, { sides = 4, smooth = 1, soft = 180, colour = BLACK }):Minor())
		end
		local pieces = make.Craft.film(tree, { face = { 0, 10, 3.55, 2.1 } })
		local hands = Shape.new()
		for _, side in { -1, 1 } do
			local glove = make.Craft.Details.glove(1.7)
			if side < 0 then
				glove:Mirror("x")
			end
			hands:Add(glove:Turn(0, 0, 75 * side), side * 1.9, 2.5, 1.3)
		end
		return make.Craft.pieces(pieces, { make.Craft.piece(hands, "SmoothPlastic") })
	end,
	["film/fx_rock"] = function(make)
		local rock = make.Shape.ball(Vector3.new(5.4, 4.4, 4.4), 6, 2.6):Paint(MID):Taper(0.8):Move(0, 1.9, 0)
		return make.Craft.film(rock, { face = { 0.2, 2.6, 2.05, 1.3 } })
	end,
	["film/fx_cloud"] = function(make)
		local cloud = make.Shape.bunch({
			{ 0, 0.5, 0, 2.8 },
			{ 3.2, 0, 0.3, 2.1 },
			{ -3.2, 0, 0.3, 2.2 },
			{ 5.1, -0.6, 0, 1.3 },
			{ -5.1, -0.6, 0, 1.3 },
			{ 0.9, 1.9, 0, 2 },
		}, { detail = 4, colour = PALE })
		return make.Craft.film(cloud, { face = { 0, 0.7, 2.95, 1.5 } })
	end,
	["film/fx_gate"] = function(make)
		local Shape = make.Shape
		-- A reel standing on its edge; the film hangs out of it.
		local ring = Shape.tube(
			Forms.ring(21, function()
				return 5.9
			end),
			1.35,
			{ closed = true, sides = 9, smooth = 1, flat = 0.75, colour = BLACK }
		)
		for i = 0, 11 do
			local a = i / 12 * 2 * math.pi
			local hole = Shape.box(Vector3.new(1, 0.72, 0.2), { colour = PALE }):Turn(0, 0, math.deg(a))
			ring:Add(hole:Minor(), math.cos(a) * 5.9, math.sin(a) * 5.9, 1)
		end
		local star = Shape.slab(
			Shape.Outline.star(5, 1.9, 0.95, 0.4),
			0.4,
			{ puff = 0.45, colour = make.colours.accent }
		)
		ring:Add(star, 0, 6.2, 1.2)
		return make.Craft.film(ring, { unit = 10, gold = make.colours.accent })
	end,
	["film/fx_lamp"] = function(make)
		local Shape = make.Shape
		local lamp = Shape.lathe(
			{ { 0, 0 }, { 1.4, 0 }, { 1.45, 0.4 }, { 0.5, 0.9 }, { 0.3, 1.4 } },
			{ sides = 14, smooth = 2, colour = BLACK }
		)
		lamp:Add(
			Shape.tube(
				{ { 0, 1, 0 }, { 0.5, 3.2, 0 }, { -0.2, 5.6, 0 } },
				0.28,
				{ sides = 7, smooth = 3, colour = BLACK }
			)
		)
		-- A bowler hat over the light.
		lamp:Add(
			Shape.lathe({
				{ 0, 1.9 },
				{ 1.1, 1.7 },
				{ 1.35, 0.5 },
				{ 1.4, 0.2, true },
				{ 2.2, 0.25 },
				{ 2.2, 0 },
				{ 0, 0 },
			}, { sides = 16, smooth = 2, colour = DARK }),
			-0.2,
			7.6,
			0
		)
		local pieces = make.Craft.film(lamp, { unit = 5 })
		local glow = Shape.ball(2.7, 4):Paint(0xA89E86):Move(-0.2, 6.6, 0)
		local face = Shape.new()
		for _, side in { -1, 1 } do
			face:Add(make.Craft.Details.eye(0.7, { white = 0xFFFFFF }), side * 0.36 - 0.2, 6.8, 1.33)
		end
		face:Add(make.Craft.Details.smile(1.1), -0.2, 6.2, 1.32)
		return make.Craft.pieces(pieces, {
			make.Craft.piece(glow, "Neon", { light = true }),
			make.Craft.piece(face:Minor(), "SmoothPlastic"),
		})
	end,
	["film/fx_house"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local house = Shape.box(
				Vector3.new(6.8, 6.6, 5.8),
				{ round = 1.2, steps = 2, cells = 4, bulge = 0.5, colour = PALE }
			)
				:Taper(1.22, 0.9)
				:Bend(-7, 0)
				:Move(0, 3.1, 0)
			house:Add(
				Shape.lathe(
					{ { 0, 5 }, { 1.2, 4.2 }, { 3, 2.4 }, { 5.7, 0.2 }, { 5.6, -0.6 }, { 0, -0.2 } },
					{ sides = 20, smooth = 2, colour = BLACK }
				):Bend(-18, 0),
				0.3,
				6.2,
				0
			)
			local frame = { frame = BLACK, door = MID, knob = make.colours.accent }
			local z = house:Front(0.15, 4.6)
			Forms.hang(house, Forms.door(Shape, 2.1, 2.7, frame), 0, 0, 1.4)
			return make.Craft.film(house, { gold = make.colours.accent, face = { 0.15, 4.6, z + 0.12, 1.4 } })
		end,
	},
}
