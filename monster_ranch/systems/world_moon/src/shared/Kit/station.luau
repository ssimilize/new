-- The space station: it was built by somebody who had a box of toys and a whole night. And the telescope that looks back.
local Hare = require(script.Parent.Parent.Hare)
local Stone = require(script.Parent.Parent.Stone)

local RED, YELLOW, TEAL, LILAC, WHITE = 0xFF5A5F, 0xFFD23F, 0x2FC4B2, 0xB59BFF, 0xFFF9F0

return {
	-- Blocks, a drum, a spinning top for a roof, a slide for the way home. 60 across; it floats, so it has a belly too.
	["moon/station"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local station, light = Shape.new(), Shape.new()
			local function block(
				size: number,
				colour: any,
				x: number,
				y: number,
				z: number,
				turn: number,
				sign: string?
			)
				station:Add(
					Shape.box(
						Vector3.new(size, size, size),
						{ round = size * 0.09, steps = 1, colour = colour }
					)
						:Turn(turn * 0.4, turn, turn * 0.6),
					x,
					y,
					z
				)
				-- A picture on its front: a star, a heart, a moon.
				if sign then
					local outline = if sign == "star"
						then Shape.Outline.star(5, size * 0.3, size * 0.16, 0.4)
						elseif sign == "heart" then Shape.Outline.heart(size * 0.56)
						else Stone.crescent(size * 0.3, 0.45, 0.85, 8)
					station:Add(
						Shape.slab(outline, size * 0.05, { colour = WHITE })
							:Turn(turn * 0.4, turn, turn * 0.6)
							:Minor(),
						x + math.sin(math.rad(turn)) * size * 0.51,
						y,
						z + math.cos(math.rad(turn)) * size * 0.51
					)
				end
			end
			-- The drum in the middle.
			station:Add(Shape.lathe({
				{ 0, 9 },
				{ 13, 9 },
				{ 14, 8 },
				{ 13, 6 },
				{ 13, -6 },
				{ 14, -8 },
				{ 13, -9 },
				{ 0, -9 },
			}, {
				sides = 18,
				colour = RED,
			}):Paint(YELLOW, function(_, y)
				return math.abs(y) > 6
			end))
			for i = 0, 11 do
				local a, b = i / 12 * 2 * math.pi, (i + 0.5) / 12 * 2 * math.pi
				station:Add(Shape.tube({
					{ math.cos(a) * 13.3, 6.4, math.sin(a) * 13.3 },
					{ math.cos(b) * 13.3, -6.4, math.sin(b) * 13.3 },
				}, 0.4, { sides = 3, smooth = 1, colour = WHITE }):Minor())
			end
			block(12, TEAL, -20, 0, 2, 12, "star")
			block(9.5, YELLOW, -30, 1.4, 3, -16, "heart")
			block(11, LILAC, 19.6, -1, 1, -9, "moon")
			block(8, RED, 28.6, 0.6, 2, 20, "star")
			block(9, TEAL, 0, -13.4, 0, 30, "heart")
			block(6, YELLOW, 1, -20.6, 0, 8, "star")
			-- The roof is a spinning top.
			local top = Shape.lathe({
				{ 0, 26 },
				{ 0.9, 25.6 },
				{ 1, 20 },
				{ 9.6, 17 },
				{ 10.6, 15 },
				{ 7, 11 },
				{ 2, 8.6 },
				{ 0, 8.6 },
			}, { sides = 16, colour = LILAC })
			top:Split(function(_, y)
				return math.sin(y * 1.5)
			end, WHITE)
			station:Add(top)
			-- The key that winds it all up, on the left end.
			station:Add(
				Shape.tube(
					{ { -34, 1.4, 3 }, { -41, 1.4, 3 } },
					0.9,
					{ sides = 6, smooth = 1, colour = Stone.GOLD }
				)
			)
			for _, side in { -1, 1 } do
				station:Add(
					Shape.tube(
						Stone.ring(9, 2.7),
						0.85,
						{ closed = true, sides = 5, smooth = 1, colour = Stone.GOLD }
					),
					-43,
					1.4 + side * 3.1,
					3
				)
			end
			-- Solar sails: two paper fans.
			for _, side in { -1, 1 } do
				for k = -2, 2 do
					station:Add(
						Shape.slab(
							{ { -1.6, 0 }, { 1.6, 0 }, { 2.9, 15 }, { -2.9, 15 } },
							0.5,
							{ colour = if k % 2 == 0 then 0x4DA3FF else WHITE }
						):Turn(0, 0, k * 21),
						side * 21,
						if side < 0 then 6 else 4.6,
						-3
					)
				end
			end
			-- Lit windows, somebody behind one of them.
			for i, at in { { -5, 13 }, { 5, 13 } } do
				light:Add(
					Shape.lathe({ { 0, 0.5 }, { 3, 0.3 }, { 3, -0.3 }, { 0, -0.3 } }, {
						sides = 12,
						colour = 0xFFE27A,
					}):Turn(90, 0, 0),
					at[1],
					0,
					at[2] - 0.8
				)
				station:Add(
					Shape.tube(
						Stone.ring(12, 3.2),
						0.6,
						{ closed = true, sides = 4, smooth = 1, colour = WHITE }
					)
						:Minor(),
					at[1],
					0,
					at[2] - 0.6
				)
				if i == 2 then
					station:Add(Stone.eye(Shape, 1.5, {}), at[1] - 1, -0.4, at[2] + 0.2)
					station:Add(Stone.eye(Shape, 1.5, {}), at[1] + 1, -0.4, at[2] + 0.2)
				end
			end
			for i = 0, 7 do
				local a = i / 8 * 2 * math.pi
				light:Add(
					Shape.ball(1.5, 1):Paint(if i % 2 == 0 then 0x7CD4FF else 0xFF8FC0),
					math.cos(a) * 10.6,
					14.9,
					math.sin(a) * 10.6
				)
			end
			light:Add(Shape.ball(2, 1):Paint(0xFFF3B0), 0, 26.5, 0)
			return {
				make.Craft.piece(station:Shade({ under = 1, fall = 0.05 }), "SmoothPlastic"),
				make.Craft.piece(light, "Neon", { light = true }),
			}
		end,
	},

	-- A tin rocket with a key in its back, 22 long, flies towards +z and is very sure of itself.
	["moon/rocket"] = function(make)
		local Shape = make.Shape
		local rocket = Shape.lathe({
			{ 0, 12 },
			{ 2.6, 9.6 },
			{ 4.4, 5 },
			{ 4.7, 0 },
			{ 3.7, -6 },
			{ 2.6, -7.6 },
			{ 0, -7.6 },
		}, { sides = 14, smooth = 1, colour = WHITE })
		rocket:Split(function(_, y)
			return y - 6.4
		end, RED)
		for i = 0, 2 do
			local a = i / 3 * 360 + 90
			rocket:Add(Shape.slab({ { 0, 4 }, { 4.2, -1.6 }, { 4.4, -6 }, { 0, -3 } }, 0.9, {
				round = 0.3,
				steps = 1,
				colour = RED,
			})
				:Move(3.2, -4, 0)
				:Turn(0, a, 0))
		end
		rocket:Turn(90, 0, 0)
		local face = Shape.new()
		-- Its face is on its nose; seen from in front.
		for _, side in { -1, 1 } do
			face:Add(Stone.eye(Shape, 2.6, { rim = WHITE }):Turn(-58, side * 24, 0), side * 2, 3.7, 4.4)
		end
		rocket:Add(
			Shape.tube({ { 0, 4, -2 }, { 0, 7.2, -2 } }, 0.5, { sides = 5, smooth = 1, colour = Stone.GOLD })
		)
		for _, side in { -1, 1 } do
			rocket:Add(
				Shape.tube(
					Stone.ring(8, 1.5),
					0.5,
					{ closed = true, sides = 4, smooth = 1, colour = Stone.GOLD }
				)
					:Turn(0, 90, 0),
				0,
				8.4,
				-2 + side * 1.7
			)
		end
		rocket:Shade()
		rocket:Add(face)
		local fire = Shape.lathe(
			{ { 0, 0 }, { 2.4, -0.4 }, { 2, -3.4 }, { 0, -8 } },
			{ sides = 7, smooth = 1, colour = 0xFFA83E }
		):Turn(90, 0, 0)
		return {
			make.Craft.piece(rocket, "Metal", { reflectance = 0.08 }),
			make.Craft.piece(fire:Move(0, 0, -7), "Neon", { light = true }),
		}
	end,

	-- A wind-up robot who counts craters and loses count, 11 tall.
	["moon/robot"] = function(make)
		local Shape = make.Shape
		local robot = Shape.box(Vector3.new(5, 4.6, 3.6), { round = 0.7, steps = 1, colour = TEAL })
			:Move(0, 3.9, 0)
		local head = Shape.box(Vector3.new(4.4, 3.2, 3.4), { round = 0.8, steps = 2, colour = 0xD9F4F0 })
			:Move(0, 8, 0)
		local face = Shape.new()
		for _, side in { -1, 1 } do
			robot:Add(
				Shape.box(Vector3.new(1.8, 1.4, 2.8), { round = 0.4, steps = 1, colour = RED }),
				side * 1.3,
				0.7,
				0.3
			)
			robot:Add(
				Shape.tube(
					{ { side * 1.3, 1, 0 }, { side * 1.3, 2.4, 0 } },
					0.5,
					{ sides = 5, smooth = 1, colour = 0x8FA0C8 }
				)
			)
			robot:Add(
				Shape.tube(
					{ { side * 2.4, 5.2, 0 }, { side * 4, 4.6, 0.4 }, { side * 4.3, 3.4, 1.8 } },
					0.5,
					{ sides = 5, smooth = 1, colour = 0x8FA0C8 }
				)
			)
			robot:Add(
				Shape.tube(
					{ { side * 3.6, 2.6, 2 }, { side * 4.3, 3.6, 2.2 }, { side * 5, 2.6, 2 } },
					0.4,
					{ sides = 4, smooth = 1, colour = RED }
				)
			)
			face:Add(Stone.eye(Shape, 1.4, { rim = YELLOW }), side * 1, 8.2, 1.78)
		end
		face:Add(
			Stone.line(Shape, { { -0.8, 0 }, { -0.4, -0.3 }, { 0, 0 }, { 0.4, -0.3 }, { 0.8, 0 } }, 0.12),
			0,
			7,
			1.8
		)
		robot:Add(Shape.slab(Shape.Outline.heart(1.8), 0.4, { colour = RED }):Minor(), 0, 4.4, 1.9)
		robot:Add(head)
		robot:Shade()
		robot:Add(face)
		robot:Add(
			Shape.tube({ { 0, 9.4, 0 }, { 0.3, 11, 0 } }, 0.2, { sides = 4, smooth = 1, colour = 0x8FA0C8 })
		)
		return {
			make.Craft.piece(robot, "SmoothPlastic"),
			make.Craft.piece(Shape.ball(1.1, 1):Paint(0xFF8FC0):Move(0.3, 11.4, 0), "Neon", { light = true }),
		}
	end,

	-- A rubber duck that became a satellite. Nobody knows who started it. 30 across its sails.
	["moon/duck"] = function(make)
		local Shape = make.Shape
		local duck = Shape.ball(Vector3.new(8, 6, 10), 4, 2.2):Paint(YELLOW)
		local head = Shape.ball(6, 4):Paint(YELLOW):Move(0, 5.2, 2.6)
		local face = Stone.face(Shape, head, 0, 5.9, 2.8, "awake", { mouth = false, cheeks = 0xFF9A5A })
		duck:Add(head)
		duck:Add(Shape.ball(Vector3.new(3.2, 1.3, 3), 2):Paint(0xFF8A3D):Turn(8, 0, 0), 0, 4.6, 5.9)
		duck:Add(
			Shape.lathe({ { 0, 2.6 }, { 1.2, 1 }, { 0, 0 } }, { sides = 6, colour = YELLOW }):Turn(-40, 0, 0),
			0,
			1.6,
			-4.4
		)
		for _, side in { -1, 1 } do
			duck:Add(
				Shape.tube(
					{ { side * 3.6, 0, 0 }, { side * 7, 0, 0 } },
					0.45,
					{ sides = 5, smooth = 1, colour = 0xC8CCE0 }
				)
			)
			local sail = Shape.box(Vector3.new(8.6, 0.6, 6.4), { colour = 0x2F62D9 })
			for k = -1, 1 do
				sail:Add(Shape.box(Vector3.new(0.35, 0.8, 6.6), { colour = WHITE }):Minor(), k * 2.8, 0, 0)
			end
			sail:Add(Shape.box(Vector3.new(8.8, 0.8, 0.35), { colour = WHITE }):Minor())
			duck:Add(sail:Turn(24, 0, 0), side * 11, 0, 0)
		end
		duck:Add(
			Shape.lathe({ { 0, 0.3 }, { 1.6, 1.1 }, { 2.4, 2.4 }, { 1.4, 0.7 }, { 0, -0.2 } }, {
				sides = 10,
				colour = WHITE,
			}):Turn(-24, 0, 14),
			-0.6,
			8,
			1.6
		)
		duck:Shade()
		duck:Add(face)
		return {
			make.Craft.piece(duck, "SmoothPlastic"),
			make.Craft.piece(
				Shape.ball(1.1, 1):Paint(0xFF5A5F):Move(-1.2, 10.6, 2.2),
				"Neon",
				{ light = true }
			),
		}
	end,

	-- The telescope that looks back, 104 long along z: one flies in at its big end (-z) and out at the small one. 25 studs
	-- around its axis stay free. Three brass tubes in each other; inside, stars that are only there when one looks.
	["moon/scope"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local scope, light = Shape.new(), Shape.new()
			local rows = {
				{ -52, -20, 38, 0x6C5BD6, 0x32186E, 0x6A35C8 },
				{ -22, 14, 33.5, 0xC8CCE0, 0x5A35C8, 0x3563E0 },
				{ 12, 50, 29.5, 0x4DB6E8, 0x3563E0, 0x52D6EE },
			}
			for i, row in rows do
				local from, to, r, colour = row[1], row[2], row[3], row[4]
				local tube = Shape.lathe({ { r - 0.4, to }, { r, (from + to) / 2 }, { r, from } }, {
					sides = 14,
					open = true,
					colour = colour,
				})
				tube:Add(
					Shape.lathe({ { r - 2, from }, { r - 2.4, to } }, { sides = 14, open = true, smooth = 1 })
						:Paint(function(_, y) -- from the night at the big end to the light at the small one
							return Shape.Colour.mix(
								row[5],
								row[6],
								math.clamp((y - from) / (to - from), 0, 1)
							)
						end)
				)
				scope:Add(tube:Turn(90, 0, 0))
				for _, z in { from, to } do
					scope:Add(
						Shape.tube(
							Stone.ring(14, r + (if i == 1 and z == from then 1.4 else 0.2)),
							if i == 1 and z == from then 3 else 1.9,
							{ closed = true, sides = 6, smooth = 1, colour = 0xFFC94A }
						),
						0,
						0,
						z
					)
				end
				for k = 0, 6 do
					local a = k * 2.4 + i
					light:Add(
						Shape.slab(Shape.Outline.star(4, 1.9, 0.6, 0.1), 0.3, {
							colour = if k % 2 == 0 then 0xFFF3B0 else 0x9BE0FF,
						})
							:Turn(90, 0, 0)
							:Turn(0, 0, math.deg(a) + 90),
						math.cos(a) * (r - 3.2),
						math.sin(a) * (r - 3.2),
						from + (to - from) * (0.15 + 0.12 * k)
					)
				end
			end
			-- Wheels to turn it with, as big as houses.
			for _, side in { -1, 1 } do
				scope:Add(
					Shape.tube(
						Stone.ring(12, 7),
						1.6,
						{ closed = true, sides = 5, smooth = 1, colour = 0xFFC94A }
					)
						:Turn(0, 90, 0),
					side * 37.5,
					0,
					-4
				)
			end
			return {
				make.Craft.piece(scope:Shade({ hollow = 0.2 }), "SmoothPlastic"),
				make.Craft.piece(light, "Neon", { light = true }),
			}
		end,
	},

	-- The one who looks through it, the moment it sees somebody (seven times as big as the others).
	["moon/gazer_oh"] = {
		landmark = true,
		make = function(make)
			local hare, face =
				Hare.make(make, { mood = "oh", arms = "up", ears = 34, stiff = true, colour = 0xDCDFF6 })
			return Hare.stone(make, hare, face)
		end,
	},
}
