-- What flies and drives here: a helicopter that would rather be at home, its beam of light, a train of wood, rails that make a loop.
local Far = require(game:GetService("ReplicatedStorage").Packages.Far)

local Bay = require(script.Parent.Parent.Bay)
local Skin = require(script.Parent.Parent.Skin)

local V = Vector3.new

local TEAL = 0x24A89E

-- A carriage, 13 long, 7 wide, drives to +z, its wheels stand at 0.
local function wagon(Shape: any, colour: any, roof: any): any
	local car = Shape.box(V(6.6, 6, 12), { round = 1.4, steps = 1, colour = colour }):Move(0, 4.6, 0)
	car:Split(function(_, y)
		return 3 - y
	end, Bay.CREAM)
	car:Add(Shape.box(V(7.4, 1.2, 12.8), { round = 0.5, steps = 1, colour = roof }), 0, 8, 0)
	for side = -1, 1, 2 do
		for k = -1, 1, 2 do
			car:Add(
				Shape.lathe(
					{ { 0, 0 }, { 1.5, 0 }, { 1.5, 0.9 }, { 0, 1.1 } },
					{ sides = 10, colour = Bay.PLUM }
				)
					:Turn(0, 0, -side * 90),
				side * 2.9,
				1.4,
				k * 3.8
			)
		end
	end
	return car
end

return Far.Recipes(
	Skin.matte({
		-- 13 across, looks along +z: a round toy, one large pane, eyes behind it that look up at something.
		["kaiju/copter"] = function(make)
			local Shape = make.Shape
			local body = Shape.ball(V(9.4, 8.6, 10), 4):Paint(TEAL)
			body:Split(function(_, y)
				return -1.9 - y
			end, Bay.CREAM)
			body:Add(
				Shape.tube(
					{ { 0, 0.8, -4 }, { 0, 1.5, -8.4 }, { 0, 2.6, -11.6 } },
					{ 1.8, 1.1, 0.7 },
					{ sides = 7, smooth = 1, colour = TEAL }
				)
			)
			body:Add(
				Shape.slab({ { -1.5, 0 }, { 1.4, 0 }, { 0.7, 4 }, { -1.6, 4.4 } }, 0.7, { colour = Bay.RED })
					:Turn(0, 90, 0),
				0,
				2.2,
				-11.6
			)
			body:Add(
				Shape.lathe(
					{ { 0, 0 }, { 1.2, 0 }, { 0.8, 1.6 }, { 0, 1.6 } },
					{ sides = 8, colour = Bay.CORAL }
				),
				0,
				4,
				0
			)
			for side = -1, 1, 2 do
				body:Add(
					Shape.tube(
						{ { side * 3, -6, 5.6 }, { side * 3, -6.3, 4 }, { side * 3, -6.3, -4.6 } },
						0.55,
						{ sides = 5, smooth = 1, colour = Bay.CREAM }
					)
				)
				for k = -1, 1, 2 do
					body:Add(
						Shape.tube(
							{ { side * 2, -3, k * 2 }, { side * 3, -6.2, k * 2.4 } },
							0.4,
							{ sides = 4, colour = Bay.CREAM }
						)
					)
				end
			end
			local plain = body:Clone()
			local pieces = make.Craft.toon(body, Bay.look(9, 0.24, { shade = 0.2 }))
			local face = pieces[1].shape
			for side = -1, 1, 2 do
				Bay.on(plain, Bay.eye(Shape, 3.1, { -side * 0.1, 0.8 }), side * 1.8, 0.9, face, 0.3)
				Bay.on(
					plain,
					Bay.line(Shape, { { -1.1, -side * 0.42 }, { 1.1, side * 0.42 } }, 0.34),
					side * 1.9,
					3.2,
					face,
					0.35
				)
			end
			Bay.on(plain, Bay.gasp(Shape, 1.7, 1.5), 0, -1.7, face, 0.3)
			return pieces
		end,
		-- Its blades, 22 across, turn around y.
		["kaiju/rotor"] = function(make)
			local Shape = make.Shape
			local out = Shape.lathe(
				{ { 0, -0.5 }, { 1, -0.4 }, { 0.8, 0.6 }, { 0, 0.8 } },
				{ sides = 7, colour = Bay.GOLD }
			)
			for i = 0, 2 do
				out:Add(
					Shape.slab(Shape.Outline.leaf(10.4, 2.1, 3), 0.35, { colour = Bay.CREAM })
						:Move(5.6, 0, 0)
						:Turn(-90, 0, 0)
						:Turn(0, i * 120, 0)
				)
			end
			out:Split(function(x, _, z)
				return math.sqrt(x * x + z * z) - 8.6
			end, Bay.RED)
			return make.Craft.toon(out, Bay.look(9, 0.18, { shade = 0.1 }))
		end,
		-- Its light: a cone, 40 long, points down.
		["kaiju/beam"] = function(make)
			local Shape = make.Shape
			local cone = Shape.lathe(
				{ { 1.2, 0 }, { 8.5, -40 } },
				{ sides = 12, open = true, colour = 0xFFF0A8 }
			)
			return { make.Craft.piece(cone, "Neon", { light = true, transparency = 0.72 }) }
		end,
		["kaiju/loco"] = function(make)
			local Shape = make.Shape
			local car = Shape.lathe(
				{ { 0, -4 }, { 3.2, -4 }, { 3.4, 3.6 }, { 2.6, 5.2 }, { 0, 5.6 } },
				{ sides = 12, colour = Bay.RED }
			)
				:Turn(90, 0, 0)
				:Move(0, 5, 1.4)
			car:Split(function(_, _, z)
				return 0.7 - math.abs(z - 2.2)
			end, Bay.GOLD)
			car:Add(Shape.box(V(6.8, 7.4, 4.6), { round = 0.8, steps = 1, colour = TEAL }), 0, 6.4, -4)
			car:Add(Shape.box(V(8, 1.2, 6), { round = 0.5, steps = 1, colour = Bay.CREAM }), 0, 10.6, -4)
			car:Add(
				Shape.lathe(
					{ { 0, 0 }, { 0.9, 0 }, { 1, 2.4 }, { 1.7, 3.6 }, { 0, 3.8 } },
					{ sides = 9, colour = Bay.GOLD }
				),
				0,
				8,
				3
			)
			car:Add(
				Shape.slab(
					{ { -3.4, 0 }, { 3.4, 0 }, { 2.4, 2.4 }, { -2.4, 2.4 } },
					1.2,
					{ colour = Bay.GOLD }
				)
					:Turn(14, 0, 0),
				0,
				0.8,
				6.6
			)
			for side = -1, 1, 2 do
				for k, z in { 3.4, -0.6, -4.4 } do
					car:Add(
						Shape.lathe(
							{ { 0, 0 }, { 1.7, 0 }, { 1.7, 0.9 }, { 0, 1.1 } },
							{ sides = 10, colour = if k == 2 then Bay.GOLD else Bay.PLUM }
						):Turn(0, 0, -side * 90),
						side * 2.8,
						1.7,
						z
					)
				end
			end
			local pieces = make.Craft.toon(car, Bay.look(9, 0.22))
			local face = pieces[1].shape
			for side = -1, 1, 2 do
				face:Add(Bay.eye(Shape, 2.1, { -side * 0.1, 0.4 }), side * 1.35, 6, 7.1)
			end
			face:Add(Bay.laugh(Shape, 2.6), 0, 4.2, 7.1)
			return pieces
		end,
		["kaiju/wagon"] = function(make)
			local Shape = make.Shape
			local car = wagon(Shape, Bay.CORAL, TEAL)
			local pieces = make.Craft.toon(car, Bay.look(9, 0.22))
			local light = Shape.new()
			for side = -1, 1, 2 do
				local lit, dark = Shape.new(), Shape.new()
				Bay.windows(
					Shape,
					lit,
					dark,
					{ across = 3, up = 1, step = 3.5, y = 5.3, w = 2.2, h = 2.4, z = 3.45, seed = 1 }
				)
				light:Add(lit:Turn(0, side * 90, 0))
				pieces[1].shape:Add(dark:Turn(0, side * 90, 0):Minor())
			end
			return make.Craft.pieces(pieces, { make.Craft.piece(light, "Neon", { light = true }) })
		end,
		-- Rails that make a loop, 72 from side to side, one goes through its middle; it faces +z.
		["kaiju/loop"] = function(make)
			local Shape = make.Shape
			local rail = Shape.new()
			for side = -1, 1, 2 do
				rail:Add(Shape.tube(
					Bay.ring(30, function()
						return 36, side * 2.4
					end),
					0.75,
					{ closed = true, sides = 5, smooth = 1, colour = Bay.CREAM }
				))
			end
			for i = 0, 23 do
				rail:Add(
					Shape.box(V(1.1, 2.1, 7.8), { colour = if i % 2 == 0 then Bay.CORAL else TEAL })
						:Move(0, 37.3, 0)
						:Turn(0, 0, i * 15)
				)
			end
			return make.Craft.toon(rail, Bay.look(12, 0.3))
		end,
	}),
	{ "kaiju/copter" },
	{ ["kaiju/loco"] = 0.005, ["kaiju/wagon"] = 0.012, ["kaiju/copter"] = 0.004, ["kaiju/loop"] = 0.01 },
	{ ["kaiju/copter"] = 0.02 }
)
