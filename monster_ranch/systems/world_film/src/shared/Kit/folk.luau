-- The cast. All look towards +z, all wear gloves, none is older than ninety seconds of film.
local Cel = require(script.Parent.Parent.Cel)

-- Two legs with shoes from the hips down to 0.
local function legs(Shape, body, hips, wide, size, swing)
	for side = -1, 1, 2 do
		local out = side * wide * 1.3
		body:Add(Cel.hose(Shape, {
			{ side * wide, hips, 0 },
			{ out * 1.2, hips * 0.5, 0.3 + (swing or 0) * side },
			{ out, 0.3, (swing or 0) * side },
		}, size * 0.17, nil, 1))
		body:Add(Cel.shoe(Shape, size), out, 0, (swing or 0) * side)
	end
	return body
end

local function arm(make, body, extra, points, size, turn, mirror)
	body:Add(Cel.hose(make.Shape, points, size * 0.13))
	local last = points[#points]
	extra:Add(Cel.hand(make, size, turn, mirror), last[1], last[2], last[3])
end

return {
	-- A cat with a cane and a top hat. 9 high.
	["film/cat"] = function(make)
		local Shape = make.Shape
		local cat = Shape.ball(Vector3.new(2.6, 3.2, 2.2), 2):Paint(Cel.BLACK):Move(0, 3.1, 0)
		cat:Add(Shape.ball(Vector3.new(4.2, 3.4, 3.4), 2):Paint(Cel.BLACK), 0, 5.9, 0)
		for side = -1, 1, 2 do
			cat:Add(
				Shape.lathe({ { 0, 1.5 }, { 0.85, 0 }, { 0, -0.2 } }, { sides = 4, colour = Cel.BLACK })
					:Turn(0, 0, -24 * side),
				side * 1.35,
				7,
				0
			)
		end
		cat:Add(
			Shape.lathe(
				{ { 0, 2 }, { 0.9, 2 }, { 0.75, 0.2 }, { 1.5, 0.2 }, { 1.5, 0 }, { 0, 0 } },
				{ sides = 10, colour = Cel.DARK }
			):Turn(0, 0, 14),
			-0.4,
			7.4,
			0
		)
		cat:Add(
			Cel.hose(
				Shape,
				{ { 0, 2.4, -0.9 }, { 0.6, 1.8, -2.6 }, { 1.8, 3.2, -3.2 }, { 1.2, 4.4, -3 } },
				0.2
			)
		)
		legs(Shape, cat, 2, 0.6, 1.4, 0.3)
		local extra = Cel.disc(Shape, 3.1, 2.4, Cel.PAPER, 14):Move(0, 5.5, 1.66)
		extra:Add(
			Cel.face(make, 1.15, { mouth = "smile", wide = 1.8, nose = 0.5, down = 0.75, paper = false })
				:Move(0, 6.05, 1.8)
		)
		arm(make, cat, extra, { { 1, 3.8, 0.2 }, { 2.4, 3.6, 0.6 }, { 2.6, 2.6, 1.2 } }, 1.5, 150, false)
		arm(make, cat, extra, { { -1, 3.8, 0.2 }, { -2.5, 4.4, 0.4 }, { -2.7, 6, 0.6 } }, 1.5, 12, true)
		cat:Add(Cel.hose(Shape, { { 2.7, 2.8, 1.3 }, { 3.2, 0, 1.5 } }, 0.13, Cel.MID))
		return Cel.done(make, cat, { unit = 7, rim = 0.13, shine = false }, extra)
	end,

	-- The constable: all jaw. 8 high.
	["film/bulldog"] = function(make)
		local Shape = make.Shape
		local dog = Shape.ball(Vector3.new(4.6, 4.2, 3.4), 2):Paint(Cel.DARK):Taper(1.25, 0.8):Move(0, 3.3, 0)
		dog:Add(Shape.ball(Vector3.new(4, 2.6, 3), 2):Paint(Cel.PALE), 0, 5.4, 0.5)
		for side = -1, 1, 2 do
			dog:Add(Shape.ball(Vector3.new(1.9, 1.7, 1.6), 2):Paint(Cel.PALE), side * 1, 4.7, 1.5)
		end
		dog:Add(
			Shape.lathe(
				{ { 0, 1.7 }, { 1.2, 1.4 }, { 1.7, 0.3 }, { 2.1, 0 }, { 0, -0.1 } },
				{ sides = 12, smooth = 1, colour = Cel.BLACK }
			),
			0,
			6.3,
			0.2
		)
		legs(Shape, dog, 1.7, 1, 1.6)
		local extra = Cel.face(make, 1, { mouth = "none", brow = 24, nose = 0.9, down = 0.9, look = -60 })
			:Move(0, 5.9, 2.05)
		for k = -1, 1, 2 do
			extra:Add(Cel.flat(Shape, 0.45, 0.7, Cel.PAPER), k * 0.6, 4, 2.3)
		end
		for k = 0, 2 do
			extra:Add(Cel.disc(Shape, 0.4, 0.4, Cel.PAPER, 6), 0, 3.6 - k * 0.75, 1.9)
		end
		arm(make, dog, extra, { { 2.1, 4, 0 }, { 3.6, 3.6, 0.4 }, { 3.6, 5.6, 1 } }, 1.8, -8, false)
		arm(make, dog, extra, { { -2.1, 4, 0 }, { -3.8, 3.4, 0.4 }, { -2.6, 2.4, 1.4 } }, 1.8, -80, true)
		return Cel.done(make, dog, { unit = 7, rim = 0.13, shine = false }, extra:Minor())
	end,

	-- A frog who plays the banjo. 6 high, sits.
	["film/frog"] = function(make)
		local Shape = make.Shape
		local frog = Shape.ball(Vector3.new(4, 3.6, 3.4), 2):Paint(Cel.MID):Move(0, 2.2, 0)
		for side = -1, 1, 2 do
			frog:Add(Shape.ball(1.7, 2):Paint(Cel.MID), side * 1.05, 4.2, 0.3)
			frog:Add(
				Cel.hose(
					Shape,
					{ { side * 1.6, 1, 0 }, { side * 3.2, 1.8, 0.6 }, { side * 2.4, 0.3, 1.6 } },
					0.3,
					Cel.MID
				)
			)
			frog:Add(Cel.shoe(Shape, 1.2, Cel.BLACK), side * 2.4, 0, 1.7)
		end
		local banjo = Shape.lathe(
			{ { 0, 0.35 }, { 1.3, 0.35 }, { 1.4, -0.3 }, { 0, -0.3 } },
			{ sides = 12, colour = Cel.PAPER }
		):Turn(90, 0, 0)
		banjo:Add(Shape.box(Vector3.new(4.4, 0.4, 0.3), { colour = Cel.BLACK }), 3, 0, 0)
		banjo:Add(Shape.box(Vector3.new(0.9, 0.8, 0.4), { colour = Cel.BLACK }), 5.4, 0, 0)
		frog:Add(banjo:Turn(0, 0, 24), -0.7, 1.6, 2.2)
		local extra = Shape.new()
		for side = -1, 1, 2 do
			extra:Add(
				make.Craft.Details.eye(1.15, { look = -35, ink = Cel.INK, white = Cel.PAPER }),
				side * 1.05,
				4.3,
				1.18
			)
		end
		extra:Add(make.Craft.Details.smile(2.8, { ink = Cel.INK }), 0, 3.3, 1.75)
		arm(make, frog, extra, { { 1.7, 2.6, 0.4 }, { 3.4, 2.2, 1.4 }, { 2.4, 2.8, 2.6 } }, 1.3, 40, false)
		arm(make, frog, extra, { { -1.7, 2.6, 0.4 }, { -3, 1.6, 1.4 }, { -1.4, 1.2, 2.8 } }, 1.3, -60, true)
		return Cel.done(make, frog, { unit = 6, rim = 0.12, shine = false }, extra:Minor())
	end,

	-- A daisy that can do the shimmy. 7 high.
	["film/flower"] = function(make)
		local Shape = make.Shape
		local flower =
			Cel.hose(Shape, { { 0, 0, 0 }, { 0.7, 1.8, 0 }, { -0.4, 3.6, 0 }, { 0, 5, 0 } }, 0.24, Cel.DARK)
		flower:Add(
			Shape.slab(Shape.Outline.smooth(Shape.Outline.star(8, 2.7, 1.3), 2), 0.5, { colour = Cel.PAPER }),
			0,
			5.4,
			-0.1
		)
		flower:Add(Shape.ball(Vector3.new(2.6, 2.6, 1.2), 2):Paint(Cel.MID), 0, 5.4, 0.2)
		for side = -1, 1, 2 do
			flower:Add(
				Shape.slab(Shape.Outline.leaf(2.4, 1, 2), 0.2, { colour = Cel.DARK }):Turn(0, 0, -62 * side),
				side * 0.2,
				2 + side * 0.4,
				0
			)
		end
		return Cel.done(
			make,
			flower,
			{ unit = 6, rim = 0.12, shine = false },
			Cel.face(make, 0.9, { wide = 1.5 }):Move(0, 5.75, 0.85)
		)
	end,

	-- The teapot boils over with joy. 5 high.
	["film/teapot"] = function(make)
		local Shape = make.Shape
		local pot = Shape.lathe({
			{ 0, 0 },
			{ 1.4, 0 },
			{ 2.4, 1.2 },
			{ 2.3, 2.6 },
			{ 1.3, 3.5 },
			{ 1.5, 3.8 },
			{ 0.4, 4.3 },
			{ 0.5, 4.8 },
			{ 0, 5 },
		}, {
			sides = 14,
			smooth = 1,
			colour = Cel.PALE,
		})
		pot:Add(
			Shape.tube(
				{ { 2, 1.4, 0 }, { 3.2, 1.9, 0 }, { 3.7, 3.4, 0 } },
				{ 0.7, 0.45, 0.35 },
				{ sides = 6, smooth = 1, colour = Cel.PALE }
			)
		)
		pot:Add(Cel.hose(Shape, { { -2, 3, 0 }, { -3.5, 3, 0 }, { -3.4, 1.2, 0 }, { -2.2, 1, 0 } }, 0.25))
		for side = -1, 1, 2 do
			pot:Add(Cel.shoe(Shape, 1.3, Cel.BLACK):Turn(0, side * 25, 0), side * 1, -0.3, 0.6)
		end
		return Cel.done(
			make,
			pot,
			{ unit = 5, rim = 0.12, shine = false },
			Cel.face(make, 1.1, { mouth = "open", wide = 1.5 }):Move(0, 2.6, 2.35)
		)
	end,

	-- A duck that was hired as an aeroplane. 6 long, flies towards +z.
	["film/duck"] = function(make)
		local Shape = make.Shape
		local duck = Shape.ball(Vector3.new(2.8, 2.6, 4.4), 2):Paint(Cel.PAPER)
		duck:Add(Shape.ball(2.3, 2):Paint(Cel.PAPER), 0, 1.9, 1.9)
		duck:Add(Shape.ball(Vector3.new(1.7, 0.5, 1.7), 2):Paint(Cel.MID), 0, 1.6, 3.2)
		duck:Add(
			Shape.lathe(
				{ { 0, 1.4 }, { 1, 1.1 }, { 1.25, 0 }, { 0, 0 } },
				{ sides = 10, smooth = 1, colour = Cel.BLACK }
			),
			0,
			2.5,
			1.7
		)
		for side = -1, 1, 2 do
			duck:Add(
				Shape.slab(Shape.Outline.leaf(4.4, 1.7, 2), 0.35, { colour = Cel.PALE })
					:Turn(90, 0, 0)
					:Turn(0, 90 * side, 0)
					:Turn(0, 0, 16 * side),
				side * 1,
				0.4,
				-0.2
			)
		end
		return Cel.done(
			make,
			duck,
			{ unit = 5, rim = 0.12, shine = false },
			Cel.face(make, 0.8, { mouth = "none", brow = 16, apart = 1.1 }):Move(0, 2.35, 3)
		)
	end,

	-- A postbox with an opinion. 7 high.
	["film/postbox"] = function(make)
		local Shape = make.Shape
		local box = Shape.lathe({
			{ 0, 0.6 },
			{ 1.9, 0.6 },
			{ 1.9, 1.2 },
			{ 1.6, 1.4 },
			{ 1.7, 5 },
			{ 2.1, 5.2 },
			{ 2, 5.8 },
			{ 0, 6.8 },
		}, {
			sides = 12,
			smooth = 1,
			colour = Cel.BLACK,
		})
		legs(Shape, box, 0.8, 0.7, 1.4)
		local extra = Cel.face(make, 1.1, { mouth = "teeth", paper = true, wide = 1.9 }):Move(0, 4.2, 1.8)
		arm(make, box, extra, { { 1.6, 3.4, 0 }, { 3, 2.8, 0.4 }, { 3.2, 4.4, 0.8 } }, 1.5, -10, false)
		arm(make, box, extra, { { -1.6, 3.4, 0 }, { -3, 4, 0.4 }, { -2, 2.6, 1.6 } }, 1.5, -100, true)
		extra:Add(
			Shape.box(Vector3.new(1.7, 1.1, 0.12), { colour = Cel.PAPER }):Turn(0, 0, 12):Calm(0.9):Minor(),
			3.4,
			5.7,
			1.1
		)
		return Cel.done(make, box, { unit = 6, rim = 0.13, shine = false }, extra)
	end,
}
