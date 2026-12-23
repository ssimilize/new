-- Who lives in Foil Fair: animals a balloon artist has twisted, and won prizes. All look along +z and stand at 0.
local Tin = require(script.Parent.Parent.Tin)

-- A head: a ball with a snout and a face, its middle at the origin, `d` across.
local function head(Shape, d: number, colour, muzzle, more)
	local ball = Shape.ball(Vector3.new(d, d * 0.94, d * 0.94), 3):Paint(colour)
	local o = more or {}
	if muzzle then
		ball:Add(
			Shape.ball(Vector3.new(d * 0.56, d * 0.42, d * 0.5), 2):Paint(muzzle),
			0,
			-d * 0.16,
			d * 0.36
		)
	end
	local face = Tin.face(Shape, ball, {
		y = d * 0.13,
		apart = d * 0.2,
		size = d * 0.21,
		mouth = o.mouth or "smile",
		low = d * 0.36,
		mood = o.mood,
		look = o.look,
		iris = o.iris,
	})
	if muzzle then
		Tin.on(ball, Tin.disc(Shape, d * 0.17, d * 0.12, Tin.INK, 7), 0, -d * 0.05, face, d * 0.02)
	end
	Tin.glint(Shape, ball, -d * 0.24, d * 0.34, d * 0.13, face)
	return ball, face
end
local function legs(Shape, body, list, thick: number, colour)
	for _, at in list do
		body:Add(
			Tin.sausage(
				Shape,
				{ at[1], at[2], at[3] },
				{ at[1] * 1.15, 0.2, at[3] * 1.08 },
				thick,
				colour,
				{ sides = 6, smooth = 1 }
			)
		)
	end
	return body
end

return {
	-- The famous dog. He knows it. 12 high.
	["foil/dog"] = function(make)
		local Shape = make.Shape
		local dog = Tin.sausage(Shape, { 0, 5.6, -4.4 }, { 0, 5.6, 3.6 }, 1.7, Tin.PINK, {})
		legs(
			Shape,
			dog,
			{ { 1.5, 5, 3.6 }, { -1.5, 5, 3.6 }, { 1.5, 5, -4 }, { -1.5, 5, -4 } },
			1.35,
			Tin.PINK
		)
		dog:Add(
			Tin.sausage(Shape, { 0, 5.6, 3.6 }, { 0, 9.6, 4.8 }, 1.3, Tin.PINK, { sides = 6, smooth = 1 })
		)
		local top, face = head(Shape, 5, Tin.PINK, 0xFFB2DC, { mouth = "laugh" })
		for side = -1, 1, 2 do
			top:Add(
				Tin.sausage(
					Shape,
					{ side * 1.6, 1.6, -0.6 },
					{ side * 4, 4.6, -1.4 },
					1.1,
					Tin.PINK,
					{ sides = 6, smooth = 1 }
				)
			)
		end
		dog:Add(
			Tin.sausage(Shape, { 0, 5.8, -4.6 }, { 0, 10, -6.4 }, 0.85, Tin.PINK, { sides = 6, smooth = 1 })
		)
		dog:Add(Shape.ball(1.8, 1):Soft(180):Paint(Tin.PINK), 0, 10.6, -6.6)
		dog:Add(top, 0, 10.6, 5.6)
		return Tin.with(make, Tin.sheen(make, dog), face:Move(0, 10.6, 5.6))
	end,

	-- The giraffe looks over everything. 28 high.
	["foil/giraffe"] = function(make)
		local Shape = make.Shape
		local one = Tin.sausage(Shape, { 0, 10, -4.6 }, { 0, 11, 3.4 }, 2.2, Tin.GOLD, {})
		legs(
			Shape,
			one,
			{ { 1.7, 9.6, 3 }, { -1.7, 9.6, 3 }, { 1.7, 9.2, -4 }, { -1.7, 9.2, -4 } },
			1.1,
			Tin.GOLD
		)
		for i = 0, 2 do
			one:Add(
				Tin.sausage(
					Shape,
					{ 0, 11.4 + i * 4.2, 3.4 + i * 0.7 },
					{ 0, 15.6 + i * 4.2, 4.1 + i * 0.7 },
					1.3 - 0.1 * i,
					if i % 2 == 0 then Tin.ORANGE else Tin.GOLD,
					{ sides = 6, smooth = 1 }
				)
			)
		end
		local top, face =
			head(Shape, 4.8, Tin.GOLD, 0xFFF1C8, { mood = "wide", mouth = "smile", look = { 0, -0.8 } })
		for side = -1, 1, 2 do
			top:Add(
				Shape.tube(
					{ { side, 1.8, 0 }, { side * 1.3, 4, -0.2 } },
					0.32,
					{ sides = 4, colour = Tin.ORANGE }
				)
			)
			top:Add(Shape.ball(1.2, 1):Soft(180):Paint(Tin.PINK), side * 1.35, 4.4, -0.2)
			top:Add(
				Tin.sausage(
					Shape,
					{ side * 2, 1.2, -0.4 },
					{ side * 4.6, 1.9, -0.8 },
					0.75,
					Tin.GOLD,
					{ sides = 5, smooth = 1 }
				)
			)
		end
		one:Add(top, 0, 25.6, 6)
		return Tin.with(make, Tin.sheen(make, one), face:Move(0, 25.6, 6))
	end,

	-- An elephant with ears like sails: that is how it flies. 12 high.
	["foil/elephant"] = function(make)
		local Shape = make.Shape
		local one = Shape.ball(Vector3.new(8.6, 8.2, 10), 3):Paint(Tin.SKY):Move(0, 5.6, -2)
		legs(
			Shape,
			one,
			{ { 2.3, 4, 0.8 }, { -2.3, 4, 0.8 }, { 2.3, 4, -4.6 }, { -2.3, 4, -4.6 } },
			1.7,
			Tin.SKY
		)
		local top, face = head(Shape, 6.6, Tin.SKY, nil, { mouth = "smile" })
		top:Add(Shape.tube({ { 0, -0.6, 2.8 }, { 0, -2.6, 5 }, { 0, -1.6, 7.6 }, { 0, 1.6, 8 } }, function(t)
			return 1.25 - 0.6 * t
		end, { sides = 7, smooth = 2, colour = Tin.SKY }))
		for side = -1, 1, 2 do
			top:Add(
				Shape.slab(Shape.Outline.circle(4.4, 10), 0.4, { puff = 0.9, rings = 1, colour = 0xFF8FC8 })
					:Turn(0, side * -22, 0),
				side * 5.6,
				0.8,
				-0.8
			)
		end
		one:Add(top, 0, 8.6, 4.4)
		return Tin.with(make, Tin.sheen(make, one), face:Move(0, 8.6, 4.4))
	end,

	-- A rabbit that sits and waves. 13 high.
	["foil/bunny"] = function(make)
		local Shape = make.Shape
		local one = Shape.ball(Vector3.new(6, 6.6, 5.6), 2):Paint(Tin.SILVER):Move(0, 3.2, 0)
		one:Add(Shape.ball(Vector3.new(3.8, 4.4, 1.6), 2):Paint(0xFFC7E6), 0, 3.2, 2.3)
		local top, face = head(Shape, 5.4, Tin.SILVER, 0xFFFFFF, { mouth = "laugh" })
		for side = -1, 1, 2 do
			top:Add(
				Tin.sausage(
					Shape,
					{ side * 1.1, 1.8, 0 },
					{ side * 2.4, 8, -1 },
					1.05,
					if side > 0 then Tin.SILVER else 0xFFC7E6,
					{ sides = 6, smooth = 1 }
				)
			)
			one:Add(Shape.ball(Vector3.new(2.2, 1.6, 3.8), 1):Soft(180):Paint(Tin.SILVER), side * 1.9, 0.8, 2)
		end
		one:Add(
			Tin.sausage(
				Shape,
				{ 2.4, 4.6, 0.6 },
				{ 5.6, 8.4, 1.4 },
				0.85,
				Tin.SILVER,
				{ sides = 6, smooth = 1 }
			)
		)
		one:Add(
			Tin.sausage(Shape, { -2.4, 4.4, 1 }, { -4, 2, 2 }, 0.85, Tin.SILVER, { sides = 6, smooth = 1 })
		)
		one:Add(top, 0, 8.6, 0.4)
		return Tin.with(make, Tin.sheen(make, one), face:Move(0, 8.6, 0.4))
	end,

	-- A lion with a mane like a rosette beats the drum of the fair. 14 high.
	["foil/lion"] = function(make)
		local Shape = make.Shape
		local one = Shape.ball(Vector3.new(6.4, 7, 5.6), 2):Paint(Tin.GOLD):Move(0, 3.6, -1.6)
		local top, face = head(Shape, 6, Tin.GOLD, 0xFFF1C8, { mouth = "laugh" })
		top:Add(
			Shape.slab(Shape.Outline.star(11, 6, 4.6), 0.5, { puff = 1, rings = 1, colour = Tin.RED }),
			0,
			0.2,
			-1
		)
		one:Add(top, 0, 10, 0)
		local drum = Shape.lathe(
			{ { 0, 2 }, { 4.4, 2 }, { 4.8, 1.6 }, { 4.8, -1.6 }, { 4.4, -2 }, { 0, -2 } },
			{ sides = 14, colour = Tin.BLUE, soft = 40 }
		)
		drum:Paint(0xFFF6E0, function(_, y, _, _, ny)
			return ny > 0.8 and y > 1.8
		end)
		one:Add(drum:Turn(24, 0, 0), 0, 3.4, 4.6)
		for side = -1, 1, 2 do
			one:Add(
				Tin.sausage(
					Shape,
					{ side * 2.8, 5.4, -0.6 },
					{ side * 4.4, 7, 3 },
					0.95,
					Tin.GOLD,
					{ sides = 6, smooth = 1 }
				)
			)
			one:Add(
				Shape.tube(
					{ { side * 4.6, 7, 2.6 }, { side * 2.4, 9 - side, 6 } },
					0.3,
					{ sides = 4, colour = Tin.SILVER }
				)
			)
			one:Add(Shape.ball(1.5, 1):Soft(180):Paint(Tin.PINK), side * 2.4, 9 - side, 6)
		end
		return Tin.with(make, Tin.sheen(make, one, { soft = 60 }), face:Move(0, 10, 0))
	end,
}
