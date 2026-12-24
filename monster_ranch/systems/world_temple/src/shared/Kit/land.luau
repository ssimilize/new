-- The temple itself: storeys, throne, islands of cloud, what stands far away, and the floor. Towers stand on 0.
local Far = require(game:GetService("ReplicatedStorage").Packages.Far)

local Marble = require(script.Parent.Parent.Marble)

local TAU = 2 * math.pi
local C = CFrame.new

-- Clouds: warm white above, lavender below, a breath of gold where the sun comes from.
local function cloud(Shape: any, balls: any, detail: number, blend: number?): any
	local out = Shape.puff(balls, { detail = detail, blend = blend or 0.1, colour = 0xFFFFFF })
	return out:Paint(function(_, _, _, nx, ny, nz)
		local light = nx * -0.35 + ny * 0.8 + nz * 0.3
		local base = Shape.Colour.mix(0x8E9FF4, 0xFFFDF6, math.clamp(light * 0.95 + 0.2, 0, 1))
		-- Who climbs sees them from below: there the clouds underneath throw a warm light back.
		base = Shape.Colour.mix(base, 0xF6E6FF, math.clamp(-ny - 0.25, 0, 1) * 0.9)
		return Shape.Colour.mix(base, 0xFFD98A, math.clamp(ny * 0.8 - 0.62, 0, 1) * 0.9)
	end):Calm(0.8)
end

local function put(out: any, thing: any, a: number, r: number, y: number, turn: number?)
	return out:Add(
		thing,
		C(math.cos(a) * r, y, math.sin(a) * r) * CFrame.Angles(0, math.pi / 2 - a + (turn or 0), 0)
	)
end

-- ─── The tower ──────────────────────────────────────────────────────────────────────

-- 60 high: three steps, eight columns before a blue wall, a frieze of gold, a flat golden roof.
local function storey(kind: string)
	return function(make)
		local Shape = make.Shape
		local open = kind == "game"
		local out = Shape.lathe({
			{ 0, 0 },
			{ 40, 0, true },
			{ 40, 2.6, true },
			{ 36.5, 2.6, true },
			{ 36.5, 5.2, true },
			{ 33, 5.2, true },
			{ 33, 8, true },
			{ 0, 8 },
		}, { sides = 24, colour = Marble.WHITE })
		-- The wall behind the columns, deep blue as evening, so that the marble stands out.
		out:Add(
			Shape.lathe({ { 19, 8 }, { 19, 44 } }, { sides = 18, open = true, colour = 0x3B6FE0 }):Outward()
		)
		out:Add(Shape.lathe({
			{ 0, 43 },
			{ 31, 43, true },
			{ 31, 45.5, true },
			{ 30, 45.5, true },
			{ 30, 50, true },
			{ 35, 51.5, true },
			{ 35, 53.5, true },
			{ 26, 60, true },
			{ 0, 60 },
		}, { sides = 24, colour = Marble.WHITE }))
		out:Paint(function(x, y, z, _, ny, _, old)
			local r = math.sqrt(x * x + z * z)
			if y > 53 and r < 36 then
				return if ny > 0.9 then Marble.WHITE else Marble.GOLD
			elseif y > 45 and y < 50.5 and r < 30.5 and r > 25 then
				return 0x3F8CF0
			end
			return old
		end)
		-- Golden shields on the frieze and at the edge of the roof.
		for i = 0, 11 do
			local a = i / 12 * TAU
			local sign = if open
				then Marble.disc(Shape, 4.6, 4.6, Marble.GOLD, 10)
				else Marble.flat(Shape, { { -2, -1.8 }, { 2, -1.8 }, { 0, 2 } }, Marble.GOLD)
			put(out, sign, a, 30.4, 47.8)
			local tip = Shape.lathe(
				{ { 1.7, 0 }, { 1.4, 2 }, { 0, 5.4 } },
				{ sides = 5, colour = Marble.GOLD }
			)
			put(out, tip, a + TAU / 24, 33.5, 53)
		end
		for i = 0, 7 do
			local a = (i + 0.5) / 8 * TAU
			put(out, Marble.column(Shape, 35, 3, { sides = 9 }), a, 27.5, 8)
		end
		Marble.stone(out)
		local more = Shape.new()
		for i = 0, 7 do
			-- Between the columns somebody always looks out.
			local a = i / 8 * TAU
			local door = Marble.flat(Shape, {
				{ -5.4, 0 },
				{ 5.4, 0 },
				{ 5.4, 17 },
				{ 3.8, 21 },
				{ 0, 23 },
				{ -3.8, 21 },
				{ -5.4, 17 },
			}, if i % 2 == 0 then 0x1D2F8C else 0xFFC94A)
			put(more, door, a, 19.6, 8)
			if i % 2 == 0 then
				local head = Shape.ball(Vector3.new(9, 8, 5), 3)
					:Paint(if open then 0xFFD0A0 else Marble.WHITE)
				for side = -1, 1, 2 do
					head:Add(
						Shape.ball(Vector3.new(2.8, 3.4, 1.8), 1)
							:Paint(if open then 0xFFD0A0 else Marble.WHITE),
						side * 3,
						3.9,
						0
					)
				end
				Marble.stone(head, { deep = 0.4 })
				Marble.face(Shape, head, head, {
					size = 1.9,
					apart = 1.9,
					y = 0.5,
					iris = if open then 0x3C9A4A else 0x2F7BE6,
					mouth = if i % 4 == 0 then "smile" else "oh",
					wide = 1.7,
					points = 10,
				})
				put(more, head, a, 20.5, 19)
			end
		end
		return Marble.with(make, out, more)
	end
end

-- The throne, 100 high: steps, a seat, arms, a back with a gable and a sun. The cushions lie on it at 40, front +z.
local function throne(make)
	local Shape = make.Shape
	local out = Shape.new()
	local box = function(x: number, y: number, z: number, px: number, py: number, pz: number, colour: any?)
		out:Add(Marble.box(Shape, x, y, z, colour), px, py + y / 2, pz)
	end
	for i = 0, 2 do
		box(66 - i * 9, 5, 60 - i * 9, 0, i * 5, 4 - i * 2)
	end
	box(40, 22, 34, 0, 15, 0)
	box(44, 3, 38, 0, 34, 0, Marble.GOLD)
	box(40, 58, 7, 0, 37, -15)
	box(30, 46, 1.5, 0, 40, -11.2, 0x3F6FE8)
	for side = -1, 1, 2 do
		box(7, 15, 34, side * 19, 37, 0)
		out:Add(
			Shape.lathe(
				{ { 0, -4.4 }, { 5, -4.4 }, { 5, 4.4 }, { 0, 4.4 } },
				{ sides = 14, colour = Marble.GOLD }
			)
				:Turn(0, 0, 90),
			side * 19,
			53,
			15
		)
		out:Add(Marble.column(Shape, 58, 3.2, { sides = 10 }), side * 22, 37, -13)
	end
	out:Add(Marble.roof(Shape, 56, 13, 17, { thick = 3.2 }), 0, 95, -14)
	Marble.stone(out)
	local more = Shape.new()
	-- A sun behind his head, and it is much too large.
	for i = 0, 15 do
		local a = i / 16 * TAU
		local long = if i % 2 == 0 then 8 else 5.5
		more:Add(
			Marble.flat(
				Shape,
				{ { -1.7, 0 }, { 1.7, 0 }, { 0, long } },
				if i % 2 == 0 then 0xFFC22E else 0xFFDF70
			)
				:Turn(0, 0, math.deg(a) - 90),
			math.cos(a) * 10.5,
			68 + math.sin(a) * 10.5,
			-10.1
		)
	end
	more:Add(Marble.disc(Shape, 19, 19, 0xFFD84F, 24), 0, 68, -10)
	more:Add(Marble.disc(Shape, 15, 15, 0xFFF0A8, 24), 0, 68, -9.9)
	more:Add(Marble.disc(Shape, 7, 7, Marble.GOLD, 16), 0, 101, -6.6)
	-- His sign on the block, so that everybody knows whose it is.
	more:Add(Marble.disc(Shape, 20, 20, 0x3F6FE8, 20), 0, 25, 17.3)
	more:Add(Marble.bolt(Shape, 16, 6, 0.8), 0, 17, 17.8)
	for i, colour in { Marble.RED, Marble.GOLD, 0x8E5BE8 } do
		local cushion = Shape.ball(Vector3.new(24 - i * 3, 5, 20 - i * 3), 4, 3):Paint(colour)
		more:Add(Marble.stone(cushion, { deep = 0.35 }):Turn(0, i * 14, (i - 2) * 4), 0, 34.6 + i * 4.2, 3)
	end
	return Marble.with(make, out, more)
end

-- ─── Near: an island of cloud with a floor of marble, a broken column and steps. 34 across, its ground at 0 ─

local function isle(make)
	local Shape = make.Shape
	local out = cloud(Shape, {
		{ 0, -7, 0, 11 },
		{ -11, -5, 3, 8 },
		{ 11, -5, 4, 8.5 },
		{ 3, -5, 11, 8 },
		{ -4, -5, -10, 8.5 },
		{ 9, -5, -9, 7 },
		{ -15, -3, -4, 5 },
		{ 15, -3, -2, 5 },
		{ -7, -3, 12, 5 },
		{ 12, -2.5, 10, 4.6 },
	}, 7)
	local floor = Shape.lathe({
		{ 0, -1 },
		{ 13.4, -1, true },
		{ 13.4, 0.4, true },
		{ 11.6, 0.4, true },
		{ 11.6, 1.6, true },
		{ 0, 1.6 },
	}, { sides = 18, colour = Marble.WHITE })
	-- A broken column, and the piece that fell from it.
	floor:Add(
		Shape.lathe({
			{ 0, 0 },
			{ 2.9, 0, true },
			{ 2.9, 1, true },
			{ 2, 1.6 },
			{ 1.9, 9 },
			{ 1.8, 11, true },
			{ 0, 12.4 },
		}, { sides = 10, colour = Marble.WHITE }),
		-7,
		1.6,
		-4
	)
	floor:Add(
		Shape.lathe(
			{ { 0, 0 }, { 1.8, 0, true }, { 1.8, 5, true }, { 0, 5 } },
			{ sides = 10, colour = Marble.WHITE }
		)
			:Turn(0, 0, 90),
		8,
		3.2,
		-4
	)
	Marble.stone(floor)
	local more = Shape.new()
	for i = 0, 7 do
		local a = i / 8 * TAU
		more:Add(
			Marble.flat(Shape, { { -1.2, 0 }, { 1.2, 0 }, { 0, 2.6 } }, Marble.GOLD)
				:Turn(-90, 0, 0)
				:Turn(0, math.deg(-a), 0),
			math.cos(a) * 8.4,
			1.7,
			math.sin(a) * 8.4
		)
	end
	return Marble.with(make, out:Add(floor), more)
end

-- A laurel tree, 20 high: three round crowns, golden berries.
local function laurel(make)
	local Shape = make.Shape
	local trunk = Shape.tube({ { 0, 0, 0 }, { 0.5, 4, 0 }, { -0.4, 8, 0.3 }, { 0.3, 13, 0 } }, function(t)
		return 1.3 - 0.6 * t
	end, { sides = 8, smooth = 2, colour = 0xB9713A })
	local crown = Shape.bunch({
		{ 0, 14, 0, 5.2 },
		{ -4.4, 11.4, 1, 3.7 },
		{ 4.4, 11.8, 0.4, 3.9 },
		{ 0.4, 11, 3.6, 3.5 },
		{ -0.8, 18, 0.2, 3.3 },
	}, { detail = 5, colour = Marble.LEAF })
	crown:Paint(function(_, y, _, _, ny)
		return Shape.Colour.mix(0x2F8C4E, 0x9ADB52, math.clamp((y - 9) / 14 + ny * 0.35, 0, 1))
	end)
	crown:Calm(0.7)
	for _, p in
		{
			{ -5.6, 11.8, 4 },
			{ 2.2, 11.2, 7 },
			{ 5.4, 13, 3.6 },
			{ -1.8, 16.2, 4.4 },
			{ 2, 18.6, 2.6 },
			{ -3, 9.8, 4 },
		}
	do
		crown:Add(Shape.ball(1.5, 2):Paint(Marble.GOLD), p[1], p[2], p[3])
	end
	return Marble.with(make, Marble.stone(trunk, { deep = 0.4 }), crown)
end

-- ─── Far ────────────────────────────────────────────────────────────────────────────

-- A long temple, 90 wide at its front (+z), 120 deep, on its own cloud.
local function long(make)
	local Shape = make.Shape
	local out = Shape.new()
	for i = 0, 2 do
		out:Add(Marble.box(Shape, 96 - i * 7, 4, 126 - i * 7), 0, i * 4 + 2, 0)
	end
	out:Add(Marble.box(Shape, 58, 36, 88, 0x3B6FE0), 0, 30, 0)
	for i = 0, 5 do
		out:Add(Marble.column(Shape, 37, 3.6, { sides = 8 }), (i - 2.5) * 14.6, 12, 53)
	end
	for side = -1, 1, 2 do
		for i = 0, 3 do
			out:Add(Marble.column(Shape, 37, 3.6, { sides = 7 }), side * 36.5, 12, 33 - i * 27)
		end
	end
	out:Add(Marble.box(Shape, 84, 4, 116), 0, 51, 0)
	out:Add(Marble.box(Shape, 80, 4.5, 112, 0x3F8CF0), 0, 55, 0)
	out:Add(
		Marble.roof(Shape, 88, 122, 21, { thick = 3.4, tiles = 0xF58A3C, field = 0x3F6FE8, rows = 4 }),
		0,
		57,
		0
	)
	Marble.stone(out)
	local more = Shape.new()
	more:Add(
		Marble.flat(
			Shape,
			{ { -7, 0 }, { 7, 0 }, { 7, 20 }, { 4, 25 }, { 0, 27 }, { -4, 25 }, { -7, 20 } },
			0xFFC94A
		),
		0,
		12,
		44.4
	)
	more:Add(Marble.flat(Shape, Shape.Outline.star(5, 6.4, 3.4, 0.4), Marble.GOLD), 0, 64.5, 61)
	for i = -1, 1 do
		more:Add(
			Shape.lathe({ { 2.6, 0 }, { 3, 2 }, { 0, 9 } }, { sides = 6, colour = Marble.GOLD }),
			i * 43,
			if i == 0 then 80 else 58,
			59
		)
	end
	local under = cloud(Shape, {
		{ 0, -16, 0, 34 },
		{ -40, -13, 26, 25 },
		{ 40, -13, 22, 26 },
		{ 0, -14, 50, 27 },
		{ -36, -13, -36, 26 },
		{ 36, -13, -38, 26 },
	}, 6)
	return Marble.with(make, out:Add(under), more)
end

-- A paw of marble as high as a house reaches out of the clouds: nobody knows what belongs to it. 70 high.
local function paw(make)
	local Shape = make.Shape
	local out = Shape.tube({ { 0, -8, -4 }, { 1, 14, -3 }, { 0, 36, 0 } }, function(t)
		return 14 - 2.5 * t
	end, { sides = 16, smooth = 3, colour = Marble.WHITE })
	out:Add(Shape.puff({
		{ 0, 48, 0, 17 },
		{ -14.5, 59, 1, 8 },
		{ -5, 66, 1, 8.6 },
		{ 6.5, 66, 1, 8.6 },
		{ 15.5, 58, 1, 8 },
	}, { detail = 7, blend = 0.12, colour = Marble.WHITE }))
	out:Add(
		Shape.lathe(
			{ { 13.6, 20 }, { 15.2, 21 }, { 15.2, 27 }, { 13.4, 28 } },
			{ sides = 18, open = true, colour = Marble.GOLD }
		):Outward()
	)
	Marble.stone(out)
	local more = Shape.new()
	Marble.on(out, Marble.flat(Shape, Shape.Outline.heart(17, 13), 0xFFB3A8), 0, 46, more, 0.5)
	for _, p in { { -14.5, 60 }, { -5, 68 }, { 6.5, 68 }, { 15.5, 59 } } do
		Marble.on(out, Marble.disc(Shape, 7, 8, 0xFFB3A8, 12), p[1], p[2], more, 0.4)
	end
	more:Add(cloud(Shape, {
		{ 0, -10, 2, 20 },
		{ -20, -8, 4, 14 },
		{ 20, -8, 3, 15 },
		{ 3, -8, 14, 13 },
	}, 6))
	return Marble.with(make, out, more)
end

-- Two columns that carry a beam, and one that carries nothing. 60 high, on a cloud.
local function ruin(make)
	local Shape = make.Shape
	local out = Marble.box(Shape, 78, 5, 24)
	out:Move(0, 0, 0)
	for i, high in { 48, 48, 27 } do
		out:Add(Marble.column(Shape, high, 4.4, { sides = 10 }), (i - 2) * 25, 2.5, 0)
	end
	out:Add(Marble.box(Shape, 38, 6, 12), -12.5, 53.5, 0)
	out:Add(Marble.box(Shape, 41, 3, 15, Marble.GOLD), -12.5, 58, 0)
	Marble.stone(out)
	local under = cloud(Shape, {
		{ 0, -13, 0, 19 },
		{ -30, -10, 3, 15 },
		{ 30, -10, 2, 16 },
		{ 5, -9, 11, 14 },
	}, 6)
	return Marble.with(make, out:Add(under))
end

-- ─── What builds itself around the way ──────────────────────────────────────────────

-- 90 high, seen from very near: flutes, a ring of laurel.
local function pillar(make)
	local Shape = make.Shape
	local out = Marble.column(Shape, 90, 6.5, { sides = 16, fine = true, back = true })
	for y = 64, 67, 3 do
		out:Add(
			Shape.lathe(
				{ { 5.6, y }, { 6.9, y + 0.8 }, { 5.6, y + 1.6 } },
				{ sides = 14, open = true, colour = Marble.GOLD }
			):Outward()
		)
	end
	return Marble.with(make, Marble.stone(out))
end

-- The gate at the end of the row: a gable over two beams, 118 wide. Its origin is the middle of its lower edge.
local function gable(make)
	local Shape = make.Shape
	local out = Marble.box(Shape, 116, 7, 17):Move(0, 3.5, 0)
	out:Add(Marble.box(Shape, 112, 6, 15, 0x3F8CF0), 0, 10, 0)
	out:Add(Marble.roof(Shape, 122, 19, 27, { thick = 4.4, field = 0x3F6FE8 }), 0, 13, 0)
	Marble.stone(out)
	local more = Shape.new()
	for face = -1, 1, 2 do
		local turn = if face > 0 then 0 else 180
		-- In the gable a sun that is just waking up.
		local sun = Shape.lathe({ { 0, 3 }, { 7, 2.2 }, { 9.5, 0 } }, { sides = 18, colour = 0xFFD23E })
			:Turn(90, 0, 0)
		Marble.face(Shape, sun, sun, {
			size = 3.4,
			apart = 3.2,
			y = 0.8,
			iris = 0xC96A1E,
			mouth = "smile",
			wide = 3,
			low = 3.4,
			points = 14,
			cheek = 0xFF9A5A,
			lift = 0.25,
		})
		for i = 0, 11 do
			local a = i / 12 * TAU
			sun:Add(
				Marble.flat(Shape, { { -1.6, 0 }, { 1.6, 0 }, { 0, 4 } }, Marble.GOLD)
					:Turn(0, 0, math.deg(a) - 90),
				math.cos(a) * 9.8,
				math.sin(a) * 9.8 * 0.9,
				0.3
			)
		end
		more:Add(sun:Scale(0.72):Turn(0, turn, 0), 0, 23, face * 7.6)
		for i = -3, 3 do
			if i ~= 0 then
				more:Add(
					Marble.disc(Shape, 4.4, 4.4, Marble.GOLD, 10):Turn(0, turn, 0),
					i * 15,
					10,
					face * 7.8
				)
			end
		end
	end
	return Marble.with(make, out, more)
end

-- A leaf of the winner's wreath, 30 long, along +y.
local function leaf(make)
	local Shape = make.Shape
	local out = Marble.leaf(Shape, 30, 13, 0xFFC22E, 0.14)
	return Marble.with(make, Marble.stone(out, { deep = 0.5, calm = 0.75 }):Plain("ball"))
end

-- The board of the statues: a round table on a cloud, squares of blue and white, pieces of gold, a bowl of stars. 18 across, its top at 7.
local function board(make)
	local Shape = make.Shape
	local out = Shape.lathe({
		{ 0, 0 },
		{ 4.4, 0, true },
		{ 3.4, 1.4 },
		{ 2.4, 3.6 },
		{ 4, 5.4 },
		{ 9.4, 5.8, true },
		{ 9.4, 7, true },
		{ 0, 7 },
	}, { sides = 22, colour = Marble.WHITE })
	Marble.stone(out)
	local more = Shape.new()
	for x = -2, 2 do
		for z = -2, 2 do
			if math.abs(x) + math.abs(z) < 4 then
				local tile = Marble.flat(
					Shape,
					{ { -1.25, -1.25 }, { 1.25, -1.25 }, { 1.25, 1.25 }, { -1.25, 1.25 } },
					if (x + z) % 2 == 0 then 0x3F8CF0 else 0xFFF3D0
				)
				more:Add(tile:Turn(-90, 0, 0), x * 2.5, 7.1, z * 2.5)
			end
		end
	end
	for i, p in { { -2, 0 }, { 0, 1 }, { 1, -1 }, { 2, 1 }, { -1, -2 } } do
		local piece = Shape.lathe(
			{ { 1, 0 }, { 0.5, 0.9 }, { 0.45, 1.7 }, { 0.8, 2.2 }, { 0, 3 } },
			{ sides = 8, smooth = 1, colour = if i % 2 == 0 then Marble.RED else Marble.GOLD }
		)
		more:Add(Marble.stone(piece, { deep = 0.4 }), p[1] * 2.5, 7.1, p[2] * 2.5)
	end
	out:Add(cloud(Shape, {
		{ 0, -6, 0, 11 },
		{ -14, -5, 4, 9 },
		{ 14, -5, 4, 9 },
		{ 0, -5, 14, 9 },
		{ 0, -5, -13, 9 },
	}, 6))
	return Marble.with(make, out, more)
end

-- ─── The floor, seen from below and from above ──────────────────────────────────────

local function medal(sign: string)
	return function(make)
		local Shape = make.Shape
		local out = Shape.lathe({
			{ 0, -4 },
			{ 30, -4, true },
			{ 31.5, -6.4, true },
			{ 44, -6.4, true },
			{ 46, -4.4 },
			{ 46, -1.6 },
			{ 44, 0, true },
			{ 31, 0, true },
			{ 0, 0 },
		}, { sides = 30, colour = Marble.WHITE })
		out:Paint(function(x, _, z, _, ny, _, old)
			local r = math.sqrt(x * x + z * z)
			return if r < 31.4 and math.abs(ny) > 0.8 then 0x3F8CF0 else old
		end)
		Marble.stone(out, { deep = 0.55 })
		local more = Shape.new()
		-- The same drawing on both sides, laid in gold.
		for face = -1, 1, 2 do
			local art = Shape.new()
			if sign == "sun" then
				for i = 0, 11 do
					local a = i / 12 * TAU
					art:Add(
						Marble.flat(
							Shape,
							{ { -3.2, 0 }, { 3.2, 0 }, { 0, if i % 2 == 0 then 11 else 7.5 } },
							if i % 2 == 0 then 0xFFC22E else 0xFFE07A
						):Turn(0, 0, math.deg(a) - 90),
						math.cos(a) * 15.5,
						math.sin(a) * 15.5,
						0
					)
				end
				local sun = Marble.disc(Shape, 29, 29, 0xFFD23E, 24)
				Marble.face(Shape, sun, sun, {
					size = 5.6,
					apart = 5.4,
					y = 1.4,
					iris = 0xC96A1E,
					mouth = "smile",
					wide = 5,
					low = 6,
					points = 14,
					cheek = 0xFF9A5A,
					lift = 0.3,
				})
				art:Add(sun, 0, 0, 0.3)
			else
				art:Add(Marble.disc(Shape, 46, 46, 0xFFF3D8, 24))
				art:Add(
					Marble.flat(
						Shape,
						{ { -3, -17 }, { 9, 2 }, { 1.5, 1 }, { 6, 17 }, { -9, -2.5 }, { -1.5, -1.5 } },
						Marble.GOLD
					),
					0,
					0,
					0.3
				)
			end
			-- A key pattern on the rim: blocks of gold.
			for i = 0, 17 do
				local a = i / 18 * TAU
				art:Add(
					Marble.flat(
						Shape,
						{ { -3.6, -2.4 }, { 3.6, -2.4 }, { 3.6, 2.4 }, { -3.6, 2.4 } },
						if i % 2 == 0 then Marble.GOLD else 0x3F6FE8
					):Turn(0, 0, math.deg(a) - 90),
					math.cos(a) * 37.6,
					math.sin(a) * 37.6,
					if face < 0 then 2.5 else 0.1
				)
			end
			more:Add(art:Turn(face * -90, 0, 0), 0, if face > 0 then 0.2 else -4.2, 0)
		end
		return Marble.with(make, out, more)
	end
end

-- The one somebody went through: the rim stays, with teeth of marble.
local function hole(make)
	local Shape = make.Shape
	local out = Shape.lathe({
		{ 36, -5.4, true },
		{ 44, -6.4, true },
		{ 46, -4.4 },
		{ 46, -1.6 },
		{ 44, 0, true },
		{ 36, -0.6, true },
		{ 36, -5.4, true },
	}, { sides = 30, open = true, colour = Marble.WHITE }):Outward()
	for i = 0, 14 do
		local a = i / 15 * TAU + 0.1 * (i % 3)
		local shard = Shape.slab(
			{ { -4.4, 0 }, { 4.4, 0 }, { 1.4, 5 + (i * 5) % 6 } },
			3.4,
			{ colour = if i % 3 == 0 then Marble.GOLD else Marble.WHITE }
		)
		out:Add(
			shard:Turn(90, 0, 0),
			C(math.cos(a) * 37, -3 - i % 2, math.sin(a) * 37) * CFrame.Angles(0, -a - math.pi / 2, 0)
		)
	end
	return Marble.with(make, Marble.stone(out, { deep = 0.55 }):Plain("box"))
end

-- A bit of cloud, 24 wide, flat enough to sit on: its top at 0.
local function puff(make)
	return Marble.with(
		make,
		cloud(make.Shape, {
			{ 0, -5, 0, 6.4 },
			{ -7, -4.6, 1.5, 5 },
			{ 7, -4.8, 1, 5.2 },
			{ 2, -4.4, 5, 4.6 },
			{ -3, -4.4, -4.6, 4.8 },
		}, 5)
	)
end

-- A small wind: a cloud with full cheeks that blows. 30 wide, front +z.
local function wind(make)
	local Shape = make.Shape
	local out = cloud(Shape, {
		{ 0, 0, 0, 10 },
		{ -9, -1.5, 2, 7 },
		{ 9, -1.5, 2, 7 },
		{ -6, 7, -2, 6 },
		{ 5, 8, -2, 7 },
		{ 14, 1, -4, 5.5 },
		{ -14, 1, -4, 5.5 },
	}, 7, 0.12)
	local more = Shape.new()
	Marble.face(Shape, out, more, {
		size = 4.4,
		apart = 4.4,
		y = 3.4,
		iris = 0x2F7BE6,
		mouth = "oh",
		wide = 4.6,
		low = 6.2,
		points = 16,
		cheek = 0xFFA79A,
		lift = 0.3,
	})
	-- What it blows: two curls of air.
	for side = -1, 1, 2 do
		more:Add(Shape.tube({
			{ side * 2.4, -3.4, 13 },
			{ side * 4.5, -4, 21 },
			{ side * 9, -2, 25 },
			{ side * 10.5, 2, 22 },
			{ side * 7.6, 2.4, 20 },
		}, function(t)
			return 1.1 * (1 - t) + 0.25
		end, { sides = 6, smooth = 3, colour = 0xD9F1FF }):Calm(0.9))
	end
	return Marble.with(make, out, more)
end

return Far.Recipes({
	["temple/storey_look"] = { landmark = true, make = storey("look") },
	["temple/storey_game"] = { landmark = true, make = storey("game") },
	["temple/throne"] = { landmark = true, make = throne },
	["temple/isle"] = isle,
	["temple/laurel"] = laurel,
	["temple/long"] = { landmark = true, make = long },
	["temple/paw"] = { landmark = true, make = paw },
	["temple/ruin"] = { landmark = true, make = ruin },
	["temple/pillar"] = pillar,
	["temple/gable"] = { landmark = true, make = gable },
	["temple/leaf"] = leaf,
	["temple/board"] = { landmark = true, make = board },
	["temple/medal_sun"] = { landmark = true, make = medal("sun") },
	["temple/medal_bolt"] = { landmark = true, make = medal("bolt") },
	["temple/medal_open"] = { landmark = true, make = hole },
	["temple/puff"] = puff,
	["temple/wind"] = { landmark = true, make = wind },
}, {
	{ "temple/isle", 0.02 },
	"temple/laurel",
	"temple/puff",
	"temple/medal_sun",
	"temple/medal_bolt",
	"temple/wind",
	{ "temple/long", 0.02 },
}, {
	["temple/ruin"] = 0.004,
	["temple/paw"] = 0.008,
	["temple/storey_look"] = 0.008,
	["temple/storey_game"] = 0.008,
	["temple/throne"] = 0.003,
	["temple/medal_sun"] = 0.003,
	["temple/long"] = 0.004,
})
