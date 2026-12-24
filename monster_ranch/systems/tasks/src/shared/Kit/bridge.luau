-- The living bridge: who wants to cross, and what is left of the old one. Front +z, feet at 0. Ducks, geese and sheep are those of the meadow.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Ink = require(ReplicatedStorage.Systems.WorldToon.Ink)

local FUR, PINK, STRAW = 0x9C8FB5, 0xFFB3C7, 0xE8B04B

local function legs(Shape: any, into: any, spots: any, tall: number, thick: number, colour: any)
	for _, at in spots do
		into:Add(Shape.tube({
			{ at[1] * 0.6, tall, at[2] },
			{ at[1], tall * 0.55, at[2] },
			{ at[1] * 1.15, 0, at[2] + 0.1 },
		}, thick, { sides = 4, smooth = 1, colour = colour }))
	end
end

local function eyes(Shape: any, size: number, apart: number, y: number, z: number, look: any?): any
	local face = Shape.new()
	for _, side in { -1, 1 } do
		face:Add(
			Ink.eye(Shape, size, { look = look or { -side * 0.3, 0.1 }, points = 9 }):Turn(0, side * 14, 0),
			side * apart,
			y,
			z
		)
	end
	return face
end

-- A mouse, 4 high, dressed by `more(Shape, mouse)`.
local function mouse(coat: any, more: any): any
	return function(make)
		local Shape = make.Shape
		local body = Shape.lathe(
			{ { 0, 2.6 }, { 0.75, 2.3 }, { 1.15, 1.2 }, { 1.05, 0.3 }, { 0, 0.15 } },
			{ sides = 9, smooth = 2, colour = coat }
		)
		body:Add(Shape.ball(Vector3.new(2.3, 2.1, 2.2), 2):Paint(FUR), 0, 3.3, 0.1)
		body:Add(Shape.ball(Vector3.new(1.2, 0.95, 1.3), 1):Paint(0xF3E6EE), 0, 2.95, 1.05)
		for _, side in { -1, 1 } do
			body:Add(
				Shape.slab(Shape.Outline.circle(0.95, 10), 0.32, { colour = FUR }):Turn(0, side * 12, 0),
				side * 1.15,
				4.35,
				-0.1
			)
			body:Add(Shape.ball(Vector3.new(0.7, 0.45, 1), 1):Paint(PINK), side * 0.55, 0.2, 0.35)
			body:Add(
				Shape.tube(
					{ { side * 0.8, 1.9, 0.3 }, { side * 1.1, 1.5, 0.9 }, { side * 0.5, 1.45, 1.25 } },
					0.2,
					{ sides = 4, smooth = 1, colour = FUR }
				)
			)
		end
		body:Add(
			Shape.tube(
				{ { 0, 0.6, -0.9 }, { 0, 0.5, -1.9 }, { 0.3, 1.2, -2.7 }, { 0.1, 2, -2.9 } },
				0.14,
				{ sides = 4, smooth = 2, colour = PINK }
			)
		)
		if more then
			more(Shape, body)
		end
		local pieces =
			make.Craft.toon(body, { unit = 3, line = 0.09, strokes = 0, shine = false, shade = 0.22 })
		local face = eyes(Shape, 0.62, 0.52, 3.55, 1.02)
		for _, side in { -1, 1 } do
			face:Add(
				Ink.disc(Shape, 1, 1, PINK, 10):Turn(0, side * 12, 0),
				side * 1.15 + side * 0.04,
				4.35,
				0.1
			)
		end
		face:Add(Shape.ball(Vector3.new(0.4, 0.32, 0.36), 1):Paint(PINK), 0, 3.1, 1.72)
		face:Add(Shape.box(Vector3.new(0.3, 0.28, 0.06), { colour = 0xFFFFFF }):Minor(), 0, 2.62, 1.52)
		pieces[1].shape:Add(face)
		return pieces
	end
end

return {
	-- An ant with a crumb as large as herself. 4 long.
	["toon/task_ant"] = function(make)
		local Shape = make.Shape
		local ant = Shape.ball(Vector3.new(1.35, 1.2, 1.9), 2):Paint(0x7A3B4E):Move(0, 1.25, -1.5)
		ant:Add(Shape.ball(Vector3.new(0.85, 0.8, 1.1), 1):Paint(0x7A3B4E), 0, 1.15, -0.2)
		ant:Add(Shape.ball(Vector3.new(1.5, 1.4, 1.35), 2):Paint(0x9A4B5E), 0, 1.5, 1.05)
		legs(
			Shape,
			ant,
			{ { 1, 0.5 }, { -1, 0.5 }, { 1.1, -0.2 }, { -1.1, -0.2 }, { 1, -0.9 }, { -1, -0.9 } },
			1.1,
			0.13,
			Ink.INK
		)
		for _, side in { -1, 1 } do
			ant:Add(
				Shape.tube(
					{ { side * 0.3, 2.1, 1.2 }, { side * 0.5, 2.8, 1.5 }, { side * 0.9, 3, 1.9 } },
					0.1,
					{ sides = 4, smooth = 1, colour = Ink.INK }
				)
			)
		end
		-- the crumb: a corner of a biscuit with a strawberry in it
		ant:Add(
			Shape.box(Vector3.new(2.3, 1.3, 2.1), { round = 0.35, steps = 1, colour = STRAW }):Turn(8, 24, -7),
			0,
			2.75,
			-0.75
		)
		ant:Add(Shape.ball(Vector3.new(0.9, 0.8, 0.9), 1):Paint(0xFF4D6D), 0.3, 3.5, -0.6)
		local pieces =
			make.Craft.toon(ant, { unit = 3, line = 0.09, strokes = 0, shine = false, shade = 0.22 })
		pieces[1].shape:Add(eyes(Shape, 0.66, 0.36, 1.72, 1.62))
		return pieces
	end,

	["toon/task_guest"] = mouse(0x4FB6A8, function(Shape, body)
		body:Add(
			Shape.lathe(
				{ { 0, 1.1 }, { 0.62, 1 }, { 0.6, 0.2 }, { 1, 0.1 }, { 1, 0 }, { 0, 0 } },
				{ sides = 9, colour = Ink.INK }
			),
			0.2,
			4.2,
			0
		)
	end),
	["toon/task_groom"] = mouse(0x2B2B4A, function(Shape, body)
		body:Add(
			Shape.lathe(
				{ { 0, 1.5 }, { 0.62, 1.4 }, { 0.6, 0.2 }, { 1, 0.1 }, { 1, 0 }, { 0, 0 } },
				{ sides = 9, colour = Ink.INK }
			),
			0,
			4.2,
			0
		)
		body:Add(Shape.ball(Vector3.new(0.5, 0.5, 0.3), 1):Paint(0xFF4D6D), 0.5, 1.9, 0.95)
	end),
	-- The bride: a veil that is much too long.
	["toon/task_bride"] = mouse(0xFFFFFF, function(Shape, body)
		body:Add(
			Shape.lathe(
				{ { 0.9, 1.4 }, { 1.7, 0.1 }, { 0, 0 } },
				{ sides = 10, smooth = 2, colour = 0xFFFFFF }
			)
		)
		body:Add(Shape.sheet(2, 4.6, {
			cells = { 4, 6 },
			thick = 0.14,
			at = function(u, v)
				local x = (u - 0.5) * (1.3 + v * 1.6)
				return x, 4.4 - v * 4.1 + 0.3 * math.sin(u * 9), -0.6 - v * v * 3.2
			end,
		}):Paint(0xFFF7FB))
		for i = 0, 6 do
			local a = i / 7 * 2 * math.pi
			body:Add(
				Shape.ball(0.5, 1):Paint(if i % 2 == 0 then 0xFF8FA3 else Ink.GOLD),
				math.cos(a) * 0.75,
				4.3,
				math.sin(a) * 0.75
			)
		end
	end),

	-- A snail that carries its house; somebody is at home. 13 long.
	["toon/task_snail"] = function(make)
		local Shape = make.Shape
		local snail = Shape.tube(
			{ { 0, 0.7, -6.5 }, { 0, 1.1, -2.5 }, { 0, 1.3, 2.5 }, { 0, 2.4, 5 }, { 0, 5, 5.9 } },
			function(t)
				return 0.55 + 1.15 * math.sin(math.min(1, t * 1.15) * math.pi * 0.66)
			end,
			{ sides = 8, smooth = 3, colour = 0xFFD9A0 }
		)
		for _, side in { -1, 1 } do
			snail:Add(
				Shape.tube(
					{ { side * 0.6, 5.8, 6 }, { side * 1.4, 8.2, 6.4 } },
					0.28,
					{ sides = 5, smooth = 1, colour = 0xFFD9A0 }
				)
			)
		end
		-- round like a shell, with a door, a roof and a chimney
		local shell = Shape.lathe(
			{ { 0, 2.3 }, { 2.6, 2 }, { 4.1, 0.8 }, { 4.1, -0.8 }, { 2.6, -2 }, { 0, -2.3 } },
			{ sides = 14, smooth = 2, colour = 0xFF7A5C }
		):Turn(0, 0, 90)
		shell:Split(function(_, y, z)
			return math.sin(math.sqrt(y * y + z * z) * 2.2 + math.atan2(y, z))
		end, 0xFFC04A)
		snail:Add(shell, 0, 5.2, -1.4)
		snail:Add(Shape.box(Vector3.new(1.2, 2.4, 1.2), { colour = Ink.BARK }):Turn(9, 0, 0), 0, 9.6, -2.6)
		snail:Add(Shape.box(Vector3.new(1.7, 0.5, 1.7), { colour = Ink.INK }):Turn(9, 0, 0), 0, 10.8, -2.8)
		local pieces =
			make.Craft.toon(snail, { unit = 5, line = 0.16, strokes = 0, shine = false, shade = 0.24 })
		local face = eyes(Shape, 1.5, 1.4, 8.7, 6.9)
		for _, side in { -1, 1 } do
			face:Add(Ink.disc(Shape, 0.7, 0.55, Ink.CHEEK, 8):Turn(0, side * 34, 0), side * 1.05, 4.5, 7.25)
		end
		face:Add(
			Shape.tube(
				{ { -0.75, 4.35, 7.45 }, { 0, 3.9, 7.62 }, { 0.75, 4.35, 7.45 } },
				0.11,
				{ sides = 4, smooth = 2, colour = Ink.INK }
			)
		)
		pieces[1].shape:Add(face)
		local window = Shape.new()
		for _, side in { -1, 1 } do
			window:Add(
				Shape.slab(Shape.Outline.circle(0.95, 10), 0.5, { colour = 0xFFE27A }):Turn(0, 90, 0),
				side * 2.25,
				5.4,
				-1.4
			)
		end
		return make.Craft.pieces(pieces, { make.Craft.piece(window, "Neon", { light = true }) })
	end,

	-- What is left of the bridge on one bank: two crooked posts, four planks that end in the air, a rope that hangs down. Its broken
	-- end looks to +z; origin = the edge of the bank.
	["toon/task_stump"] = function(make)
		local Shape = make.Shape
		local out = Shape.new()
		for i = 0, 3 do
			local reach = ({ 0, 0.5, -0.3, 0.2 })[i + 1]
			out:Add(
				Shape.box(
					Vector3.new(9.4 + reach * 2, 0.7, 1.9),
					{ round = 0.2, steps = 1, colour = if i % 2 == 0 then Ink.BARK else 0xC98A55 }
				):Turn(i * i * 2.4, reach * 9, reach * 5),
				0,
				0.5 - i * i * 0.13,
				-4 + i * 2.2
			)
		end
		for _, side in { -1, 1 } do
			out:Add(
				Shape.lathe(
					{ { 0, 7 }, { 0.9, 6.6 }, { 0.75, 5.6 }, { 0.8, 0 }, { 0.95, -2.5 } },
					{ sides = 8, smooth = 1, colour = 0x9A5B34 }
				):Turn(side * 4, 0, side * -7),
				side * 5,
				0,
				-3.4
			)
			out:Add(Shape.tube({
				{ side * 5.4, 5.6, -3 },
				{ side * 5.7, 4.6, 0.5 },
				{ side * 5.5, 1.2, 3.2 },
				{ side * 5.4, -2, 3.6 },
			}, 0.26, { sides = 5, smooth = 2, colour = Ink.CREAM }))
		end
		return make.Craft.toon(out, { unit = 6, line = 0.18, strokes = 1, shade = 0.24, seed = 4 })
	end,
}
