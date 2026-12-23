-- Things that stand about in the city, and look at who comes.
local Cel = require(script.Parent.Parent.Cel)

return {
	-- A street lamp under a bowler hat. 9 high.
	["film/lamp"] = function(make)
		local Shape = make.Shape
		local lamp = Shape.lathe(
			{ { 0, 0 }, { 1.4, 0 }, { 1.45, 0.4 }, { 0.5, 0.9 }, { 0.3, 1.4 }, { 0, 1.4 } },
			{ sides = 10, smooth = 1, colour = Cel.BLACK }
		)
		lamp:Add(Cel.hose(Shape, { { 0, 1, 0 }, { 0.5, 3.2, 0 }, { -0.2, 5.6, 0 } }, 0.28))
		lamp:Add(
			Shape.lathe(
				{ { 0, 1.9 }, { 1.1, 1.7 }, { 1.4, 0.2, true }, { 2.2, 0.25 }, { 2.2, 0 }, { 0, 0 } },
				{
					sides = 12,
					smooth = 1,
					colour = Cel.DARK,
				}
			),
			-0.2,
			7.6,
			0
		)
		local glow = Shape.ball(2.7, 3):Paint(0xD8CDB0):Move(-0.2, 6.6, 0)
		local pieces = Cel.done(
			make,
			lamp,
			{ unit = 5, rim = 0.12, shine = false },
			Cel.face(make, 0.8, { wide = 1.4 }):Move(-0.2, 6.8, 1.36)
		)
		return make.Craft.pieces(pieces, { make.Craft.piece(glow, "Neon", { light = true }) })
	end,

	-- A hydrant that has seen too much. 5 high.
	["film/hydrant"] = function(make)
		local Shape = make.Shape
		local body = Shape.lathe({
			{ 0, 0 },
			{ 1.7, 0 },
			{ 1.7, 0.6 },
			{ 1.2, 0.8 },
			{ 1.3, 3.2 },
			{ 1.7, 3.4 },
			{ 1.6, 3.8 },
			{ 0.9, 4.7 },
			{ 0, 5 },
		}, { sides = 12, smooth = 1, colour = Cel.MID })
		for side = -1, 1, 2 do
			body:Add(
				Shape.lathe(
					{ { 0, 0.9 }, { 0.55, 0.8 }, { 0.6, 0 }, { 0, 0 } },
					{ sides = 8, smooth = 1, colour = Cel.BLACK }
				):Turn(0, 0, -90 * side),
				side * 1.2,
				2.1,
				0
			)
		end
		return Cel.done(
			make,
			body,
			{ unit = 5, rim = 0.12, shine = false },
			Cel.face(make, 0.85, { mouth = "sad", brow = -18 }):Move(0, 2.7, 1.34)
		)
	end,

	-- The board of a clapper, 12 wide: the arm is its own thing, hinged at its left end (origin).
	["film/clapper"] = function(make)
		local Shape = make.Shape
		local board = Shape.box(Vector3.new(12, 8, 0.8), { round = 0.3, steps = 1, colour = Cel.BLACK })
			:Move(6, -4.4, 0)
		local extra = Shape.new()
		for k = 0, 5 do
			extra:Add(Cel.flat(Shape, 1, 1.2, Cel.PAPER, 0.25), 1 + k * 1.95, -1.2, 0.47)
		end
		extra:Add(Cel.face(make, 1.9, { mouth = "teeth", paper = true, wide = 2, brow = 14 }), 6, -3.9, 0.55)
		return Cel.done(make, board, { unit = 12, rim = 0.2, shine = false }, extra)
	end,
	["film/clapper_arm"] = function(make)
		local Shape = make.Shape
		local arm = Shape.box(Vector3.new(12, 1.3, 0.8), { round = 0.3, steps = 1, colour = Cel.BLACK })
			:Move(6, 0.65, 0)
		local extra = Shape.new()
		for k = 0, 5 do
			extra:Add(Cel.flat(Shape, 1, 1.2, Cel.PAPER, -0.25), 1 + k * 1.95, 0.65, 0.47)
		end
		return Cel.done(make, arm, { unit = 12, rim = 0.2, shine = false }, extra)
	end,

	-- Sings through its own mouth. 8 high.
	["film/gramophone"] = function(make)
		local Shape = make.Shape
		local box = Shape.box(Vector3.new(4.4, 2.4, 4), { round = 0.4, steps = 1, colour = Cel.DARK })
			:Taper(0.85)
			:Move(0, 1.2, 0)
		box:Add(
			Shape.lathe(
				{ { 0, 0.25 }, { 1.8, 0.2 }, { 1.8, 0 }, { 0, 0 } },
				{ sides = 14, smooth = 1, colour = Cel.BLACK }
			),
			0,
			2.5,
			0.2
		)
		box:Add(Cel.hose(Shape, { { 0, 2.4, -1.6 }, { 0, 4.4, -2 }, { 0, 5.4, -0.8 } }, 0.3, Cel.MID))
		local horn = Shape.lathe(
			{ { 0, 0.4 }, { 0.8, 1.2 }, { 2.6, 3.2 }, { 3, 3.3 }, { 1.4, 1.2 }, { 0.3, -0.4 }, { 0, -0.4 } },
			{
				sides = 16,
				smooth = 1,
				colour = Cel.PALE,
				wave = function(angle)
					return 1 + 0.06 * math.cos(angle * 8)
				end,
			}
		):Turn(68, 0, 0)
		box:Add(horn, 0, 5.4, -0.8)
		local extra = Cel.face(make, 1, { mouth = "none", apart = 1.2 }):Move(0, 7.6, 2.2)
		extra:Add(Cel.disc(Shape, 2.6, 2.6, Cel.INK, 14):Turn(-22, 0, 0), 0, 6.15, 1.5)
		extra:Add(Cel.disc(Shape, 1.2, 0.7, Cel.MID, 10):Turn(-22, 0, 0), 0, 5.7, 1.62)
		return Cel.done(make, box, { unit = 7, rim = 0.14, shine = false }, extra)
	end,

	-- Rings with both arms. 6 high, it stands on its shoes.
	["film/alarm"] = function(make)
		local Shape = make.Shape
		local clock = Shape.lathe({ { 0, 1 }, { 2.2, 0.95 }, { 2.7, 0.5 }, { 2.6, -1 }, { 0, -1.3 } }, {
			sides = 18,
			smooth = 1,
			colour = Cel.BLACK,
		})
			:Turn(90, 0, 0)
			:Move(0, 3.4, 0)
		for side = -1, 1, 2 do
			clock:Add(
				Shape.ball(Vector3.new(1.9, 1.4, 1.9), 2):Paint(Cel.MID):Turn(0, 0, -32 * side),
				side * 1.5,
				6,
				0
			)
			clock:Add(Cel.hose(Shape, { { side * 1.2, 1.4, 0 }, { side * 1.6, 0.5, 0.2 } }, 0.24))
			clock:Add(Cel.shoe(Shape, 1.4), side * 1.6, 0, 0.1)
		end
		local extra = Cel.disc(Shape, 4.2, 4.2, Cel.PAPER, 20):Move(0, 3.4, 1.02)
		extra:Add(Cel.face(make, 1.15, { mouth = "open", brow = -20 }):Move(0, 3.9, 1.1))
		for i = 0, 11 do
			local a = i / 12 * 2 * math.pi
			extra:Add(
				Cel.disc(Shape, 0.24, 0.24, Cel.INK, 4),
				math.cos(a) * 1.85,
				3.4 + math.sin(a) * 1.85,
				1.08
			)
		end
		return Cel.done(make, clock, { unit = 6, rim = 0.13, shine = false }, extra)
	end,

	-- The telephone runs, because it is ringing. 5 high.
	["film/phone"] = function(make)
		local Shape = make.Shape
		local phone = Shape.box(Vector3.new(4, 3, 2.6), { round = 0.7, steps = 1, colour = Cel.BLACK })
			:Taper(0.62)
			:Move(0, 2.7, 0)
		phone:Add(
			Shape.tube(
				{ { -2.4, 4.3, 0 }, { -1.6, 5, 0 }, { 0, 5.2, 0 }, { 1.6, 5, 0 }, { 2.4, 4.3, 0 } },
				function(t)
					return 0.36 + 0.5 * math.abs(t - 0.5) ^ 2 * 4
				end,
				{ sides = 6, smooth = 1, colour = Cel.DARK }
			)
		)
		for side = -1, 1, 2 do
			phone:Add(
				Cel.hose(
					Shape,
					{ { side, 1.4, 0 }, { side * 1.8, 0.8, side * 0.8 }, { side * 1.5, 0.2, side * 1.2 } },
					0.2
				)
			)
			phone:Add(Cel.shoe(Shape, 1.3):Turn(side * -14, 0, 0), side * 1.5, 0, side * 1.2)
		end
		local extra = Cel.disc(Shape, 2.3, 2.3, Cel.PAPER, 16):Move(0, 2.6, 1.42)
		extra:Add(Cel.face(make, 0.8, { mouth = "o", wide = 1.2, down = 0.8 }):Move(0, 2.9, 1.5))
		return Cel.done(make, phone, { unit = 5, rim = 0.12, shine = false }, extra)
	end,

	-- "Action!" 6 long, its mouth towards +z.
	["film/megaphone"] = function(make)
		local Shape = make.Shape
		local horn = Shape.lathe({
			{ 0, 0 },
			{ 0.9, 0 },
			{ 1, 0.5 },
			{ 2.3, 5.6 },
			{ 2.7, 5.8 },
			{ 2.6, 6.2 },
			{ 2, 5.9 },
			{ 0.8, 3 },
			{ 0, 3 },
		}, { sides = 14, smooth = 1, colour = Cel.PALE })
		horn:Split(function(_, y)
			return 0.7 - math.abs(y - 3.6)
		end, Cel.BLACK)
		horn:Turn(90, 0, 0)
		return Cel.done(make, horn, { unit = 6, rim = 0.13, shine = false })
	end,

	-- A glove by itself, for applause: 10 high, the wrist at the origin, the palm towards +z.
	["film/glove"] = function(make)
		local Shape = make.Shape
		local glove = Cel.hand(make, 9, 0):Plain("box")
		-- It shines a little: it is seen from below, against the light.
		glove:Paint(function(_, _, _, _, _, _, colour)
			return Shape.Colour.dark(colour, 0.22)
		end)
		return { make.Craft.piece(glove, "Neon") }
	end,
}
