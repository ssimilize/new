-- The castle itself, what stands around it, the gates of the floor, and the moon. Towers stand on 0.
local Far = require(game:GetService("ReplicatedStorage").Packages.Far)

local Stone = require(script.Parent.Parent.Stone)

local TAU = 2 * math.pi
local C = CFrame.new

local function put(out: any, thing: any, a: number, r: number, y: number, turn: number?)
	return out:Add(
		thing,
		C(math.cos(a) * r, y, math.sin(a) * r) * CFrame.Angles(0, math.pi / 2 - a + (turn or 0), 0)
	)
end

-- A round tower: a wall that gets a little narrower, a ring of stone on brackets, battlements.
local function tower(Shape: any, radius: number, high: number, options: any?): any
	local o = options or {}
	local r, h = radius, high
	local out = Shape.lathe({
		{ 0, 0 },
		{ r * 1.12, 0, true },
		{ r * 1.06, h * 0.06 },
		{ r * 0.96, h * 0.5 },
		{ r * 0.98, h - r * 0.75, true },
		{ r * 1.2, h - r * 0.45, true },
		{ r * 1.2, h, true },
		{ 0, h },
	}, { sides = o.sides or 14, colour = o.colour or Stone.WALL })
	if o.crown ~= false then
		out:Add(Stone.crown(Shape, r * 1.2, h, { count = o.teeth or 7, high = r * 0.4, thick = r * 0.26 }))
	end
	return out
end

-- Some stones that stand out of a round wall, darker and lighter: enough to say "stone", few enough to stay calm.
local function stones(
	Shape: any,
	out: any,
	radius: number,
	low: number,
	high: number,
	count: number,
	seed: number
)
	for i = 0, count - 1 do
		local a = (i * 0.381966 + seed) % 1 * TAU
		local y = low + (high - low) * ((i * 0.6180 + seed * 0.7) % 1)
		local wide = 3.4 + (i % 3) * 1.2
		local brick = Stone.box(Shape, wide, 2.4, 1.2, if i % 2 == 0 then 0xBDB2FF else 0xA092EE)
		put(out, brick, a, radius - 0.1, y)
	end
end

-- ─── The tower in the middle ────────────────────────────────────────────────────────

-- 60 high. "gate": a round keep with four turrets. "hall": a hall with balconies and long banners.
local function storey(kind: string)
	return function(make)
		local Shape = make.Shape
		local hall = kind == "hall"
		local out = Shape.lathe({
			{ 0, 0 },
			{ 30, 0, true },
			{ 30, 4, true },
			{ 27, 6, true },
			{ 26, 46, true },
			{ 32, 51, true },
			{ 32, 56, true },
			{ 0, 56 },
		}, { sides = 24, colour = Stone.WALL })
		out:Add(Stone.crown(Shape, 32, 55.6, { count = 14, high = 5, thick = 3.6 }))
		stones(Shape, out, 26.8, 9, 45, 22, if hall then 0.31 else 0)
		local more = Shape.new()
		for i = 0, 3 do
			local a = (i + 0.5) / 4 * TAU
			if hall then
				-- A balcony on brackets with somebody's washing: two pennants.
				local x, z = math.cos(a) * 28, math.sin(a) * 28
				out:Add(
					Shape.lathe(
						{ { 0, 12 }, { 3, 14 }, { 10, 20, true }, { 10, 23, true }, { 0, 23 } },
						{ sides = 14, colour = Stone.PALE }
					),
					x,
					0,
					z
				)
				out:Add(Stone.crown(Shape, 10, 23, { count = 8, high = 2.6, thick = 1.8 }), x, 0, z)
			else
				local x, z = math.cos(a) * 28, math.sin(a) * 28
				out:Add(
					Shape.lathe({
						{ 0, 6 },
						{ 3, 10 },
						{ 8, 18, true },
						{ 8, 52, true },
						{ 9.8, 55, true },
						{ 9.8, 58, true },
						{ 0, 58 },
					}, { sides = 14, colour = Stone.PALE }),
					x,
					0,
					z
				)
				more:Add(
					Stone.lit(
						Stone.cone(Shape, 9.8, 20, if i % 2 == 0 then Stone.BLUE else Stone.RED),
						{ deep = 0.55 }
					),
					x,
					58,
					z
				)
				put(more, Stone.window(Shape, 3.6, 7, { lift = 0.2 }), a, 36.1, 34)
			end
		end
		Stone.lit(out, { deep = 0.6 })
		for i = 0, 3 do
			local a = i / 4 * TAU
			if hall then
				-- Long banners with the coat of arms, a row of high windows between.
				local banner = Stone.flat(
					Shape,
					{ { -5, 0 }, { 5, 0 }, { 5, -24 }, { 0, -30 }, { -5, -24 } },
					if i % 2 == 0 then Stone.RED else Stone.BLUE
				)
				banner:Add(
					Stone.flat(
						Shape,
						{ { -5.4, 0.8 }, { 5.4, 0.8 }, { 5.4, -1.2 }, { -5.4, -1.2 } },
						Stone.GOLD
					),
					0,
					0,
					0.2
				)
				banner:Add(Stone.flat(Shape, Shape.Outline.rect(5.4, 5, 1.6, 2), Stone.CREAM), 0, -12, 0.25)
				for side = -1, 1, 2 do
					banner:Add(Stone.disc(Shape, 0.8, 1.1, Stone.INK, 8), side * 1.1, -11.6, 0.4)
				end
				banner:Add(Stone.bowl(Shape, 1.4, 0.9, Stone.MOUTH, 8), 0, -12.6, 0.4)
				put(more, banner, a, 27.6, 44)
			else
				-- A gate of oak, and somebody who looks out over it.
				local door = Stone.window(
					Shape,
					11,
					20,
					{ frame = 2, rim = Stone.PALE, colour = 0xFFB84A, cross = false, lift = 0.3 }
				)
				for k = -2, 2 do
					door:Add(
						Stone.box(Shape, 0.5, 15 - math.abs(k) * 1.4, 0.5, Stone.IRON),
						k * 2.1,
						7.6,
						0.5
					)
				end
				for k = 0, 2 do
					door:Add(Stone.box(Shape, 10.6, 0.5, 0.5, Stone.IRON), 0, 3 + k * 4.6, 0.55)
				end
				put(more, door, a, 27.6, 6)
				put(more, Stone.window(Shape, 5, 8.5, { lift = 0.25 }), a, 26.9, 33)
			end
			for side = -1, 1, 2 do
				if hall then
					put(more, Stone.window(Shape, 4, 10, { lift = 0.2 }), a + side * 0.42, 26.7, 28)
				end
			end
		end
		for i = 0, if hall then 3 else -1 do
			-- On every balcony stands a kitten in a night-cap and is not afraid at all.
			local a = (i + 0.5) / 4 * TAU
			local head = Shape.ball(Vector3.new(8, 7, 6), 3):Paint(if i % 2 == 0 then 0xFFC078 else 0xFFF0F2)
			for side = -1, 1, 2 do
				head:Add(
					Shape.lathe(
						{ { 1.5, 0 }, { 0, 2.8 } },
						{ sides = 6, colour = if i % 2 == 0 then 0xFFC078 else 0xFFF0F2 }
					),
					side * 2.5,
					2.4,
					0
				)
			end
			Stone.lit(head, { deep = 0.4 })
			Stone.face(Shape, head, head, {
				size = 1.8,
				apart = 1.8,
				y = 0.4,
				iris = 0x2FA85A,
				mouth = if i % 2 == 0 then "smile" else "oh",
				wide = 1.5,
				points = 10,
			})
			put(more, head, a, 33, 28)
		end
		return Stone.with(make, out, more)
	end
end

-- The top storey, 30 high: he sits here, on a hoard. Not of gold.
local function hoard(make)
	local Shape = make.Shape
	local out = Shape.lathe({
		{ 0, 0 },
		{ 30, 0, true },
		{ 30, 8, true },
		{ 38, 15, true },
		{ 38, 20, true },
		{ 34, 20, true },
		{ 34, 17, true },
		{ 0, 17 },
	}, { sides = 24, colour = Stone.WALL })
	out:Add(Stone.crown(Shape, 38, 19.6, { count = 14, high = 6, thick = 4 }))
	Stone.lit(out, { deep = 0.6 })
	local more = Shape.new()
	-- A hill of marshmallows, some of them pink, a crown and a cup lost among them.
	for i = 0, 25 do
		local ring = if i < 13 then 0 elseif i < 21 then 1 else 2
		local a = (i * 0.29 + ring * 0.1) * TAU
		local r = 27 - ring * 9 + (i % 3) * 1.4
		local one = Shape.lathe({ { 0, 0 }, { 4.2, 0 }, { 5, 1.6 }, { 5, 5.6 }, { 4.2, 7.2 }, { 0, 7.2 } }, {
			sides = 9,
			smooth = 1,
			colour = if i % 4 == 0 then 0xFFC2D8 else 0xFFF6F0,
		})
		one:Paint(function(_, _, _, _, ny, nz, old)
			return Shape.Colour.mix(old, 0xB79AF2, math.clamp(0.35 - ny * 0.35 - nz * 0.15, 0, 1))
		end)
		more:Add(
			one:Calm(0.8):Turn((i * 53) % 90 - 40, i * 40, (i * 37) % 60 - 30),
			math.cos(a) * r,
			17 + ring * 4.6,
			math.sin(a) * r
		)
	end
	return Stone.with(make, out, more)
end

-- ─── Near ───────────────────────────────────────────────────────────────────────────

local function rock(Shape: any, radius: number, depth: number, seed: number, detail: number?): any
	return Shape.isle(radius, depth, {
		top = 0x2FB08C,
		side = 0x7A68DC,
		seed = seed,
		teeth = 4,
		lip = radius * 0.1,
		dome = radius * 0.06,
		sides = detail or 16,
	})
end

-- An island of rock with a camp fire and logs to sit on. 34 across, its ground at 0.
local function isle(make)
	local Shape = make.Shape
	local out = Stone.lit(rock(Shape, 16, 20, 3), { deep = 0.6 })
	local more = Shape.new()
	for i = 0, 4 do
		local a = i / 5 * TAU
		more:Add(
			Shape.tube(
				{ { math.cos(a) * 3.4, 1, math.sin(a) * 3.4 }, { 0, 4, 0 } },
				0.8,
				{ sides = 6, cap = "flat", colour = Stone.WOOD }
			)
		)
	end
	for side = -1, 1, 2 do
		more:Add(
			Shape.tube({ { -4, 1.6, 0 }, { 4, 1.6, 0 } }, 1.5, { sides = 8, cap = "flat", colour = 0xC67A48 })
				:Turn(0, side * 34, 0),
			side * 8,
			0.4,
			-3
		)
	end
	Stone.lit(more, { deep = 0.5 })
	local fire = Shape.puff(
		{ { 0, 3.6, 0, 2.6 }, { 0.5, 6.4, 0, 1.7 }, { -0.2, 8.6, 0, 0.9 } },
		{ detail = 4, blend = 0.1, colour = 0xFFFFFF }
	)
	fire:Paint(function(_, y)
		return Shape.Colour.mix(0xFFE678, 0xFF6A2E, math.clamp((y - 3) / 6, 0, 1))
	end)
	return Stone.with(make, out, more:Add(fire:Calm(0.95)))
end

-- A fir, 22 high, round like a toy.
local function fir(make)
	local Shape = make.Shape
	local out = Shape.tube({ { 0, 0, 0 }, { 0, 6, 0 } }, 1.2, { sides = 7, colour = Stone.WOOD })
	for i, p in { { 3.4, 6.4, 8 }, { 8.6, 5, 7 }, { 13.4, 3.6, 7.4 } } do
		out:Add(Shape.lathe({
			{ 0, p[1] + 0.8 },
			{ p[2] * 0.8, p[1] - 0.6 },
			{ p[2], p[1] + 0.4 },
			{ p[2] * 0.5, p[1] + p[3] * 0.55 },
			{ 0, p[1] + p[3] },
		}, { sides = 11, smooth = 1, colour = if i % 2 == 0 then 0x35B88C else 0x2A9E86 }))
	end
	return Stone.with(make, Stone.lit(out, { deep = 0.55, calm = 0.7 }))
end

-- A post of the guard: a tower on its own rock, its platform at 0, 13 in radius, with battlements. Its foot is far below.
local function post(make)
	local Shape = make.Shape
	local out = tower(Shape, 12, 54, { sides = 16, teeth = 9 }):Move(0, -54, 0)
	stones(Shape, out, 11.7, -46, -12, 12, 0.2)
	Stone.lit(out, { deep = 0.6 })
	local more = Stone.lit(rock(Shape, 19, 22, 5), { deep = 0.6 }):Move(0, -54, 0)
	for i = 0, 3 do
		local a = i / 4 * TAU + 0.4
		put(more, Stone.window(Shape, 4, 8, { lift = 0.2 }), a, 11.9, -28 - (i % 2) * 12)
	end
	return Stone.with(make, out, more)
end

-- A piece of the castle wall with a walk behind battlements, 160 long, its walk at 0, front +z.
local function wall(make)
	local Shape = make.Shape
	local out = Stone.box(Shape, 150, 40, 14):Move(0, -20, 0)
	out:Add(Stone.box(Shape, 154, 5, 19, Stone.PALE), 0, -4, 0)
	out:Add(Stone.row(Shape, 150, 11, 4, 2.6), 0, -1.6, 8)
	for side = -1, 1, 2 do
		out:Add(tower(Shape, 13, 62, { sides = 14, teeth = 8 }), side * 80, -44, 0)
	end
	for i = 0, 15 do
		local brick = Stone.box(Shape, 7, 3, 1.4, if i % 2 == 0 then 0xBDB2FF else 0xA092EE)
		out:Add(brick, (i * 47 % 132) - 66, -11 - (i * 29 % 24), 7)
	end
	Stone.lit(out, { deep = 0.6 })
	local more = Shape.new()
	for side = -1, 1, 2 do
		more:Add(Stone.lit(Stone.cone(Shape, 15, 30, Stone.RED), { deep = 0.55 }), side * 80, 18, 0)
		more:Add(Stone.window(Shape, 6, 11, { lift = 0.2 }), side * 80, -14, 12.9)
	end
	for i = -1, 1 do
		more:Add(Stone.window(Shape, 7, 13, { lift = 0.2 }), i * 38, -31, 7.1)
	end
	return Stone.with(make, out, more)
end

-- ─── Far ────────────────────────────────────────────────────────────────────────────

-- A whole castle on its rock, 130 high, 100 across: five towers, roofs of blue and red, light in every window.
local function castle(make)
	local Shape = make.Shape
	local out = Stone.box(Shape, 62, 28, 44):Move(0, 14, 0)
	out:Add(Stone.row(Shape, 60, 7, 4.4, 3), 0, 28, 21)
	out:Add(Stone.box(Shape, 34, 52, 30, Stone.PALE), 0, 26, -6)
	out:Add(Stone.row(Shape, 32, 4, 4.4, 3), 0, 52, 8)
	local more = Shape.new()
	for i, p in
		{
			{ -31, 20, 10, 46, 24 },
			{ 31, 20, 10, 38, 22 },
			{ -28, -20, 9, 58, 24 },
			{ 29, -20, 9, 66, 26 },
			{ 2, -8, 11, 84, 32 },
		}
	do
		out:Add(tower(Shape, p[3], p[4], { sides = 12, teeth = 6 }), p[1], 0, p[2])
		more:Add(
			Stone.lit(
				Stone.cone(
					Shape,
					p[3] * 1.1,
					p[5],
					if i % 2 == 1 then Stone.BLUE else Stone.RED,
					{ sides = 11 }
				),
				{ deep = 0.55 }
			),
			p[1],
			p[4],
			p[2]
		)
		more:Add(Stone.window(Shape, 4.4, 8, { lift = 0.3, cross = false }), p[1], p[4] - 21, p[2] + p[3])
		if i >= 4 then
			more:Add(Stone.flag(Shape, 15, 8, Stone.GOLD), p[1], p[4] + p[5] + 2, p[2])
		end
	end
	Stone.lit(out, { deep = 0.6 })
	more:Add(
		Stone.window(Shape, 13, 19, { frame = 2.4, rim = Stone.PALE, colour = 0xFFB84A, lift = 0.4 }),
		0,
		1,
		22.1
	)
	for side = -1, 1, 2 do
		more:Add(Stone.window(Shape, 5, 9, { lift = 0.3, cross = false }), side * 16, 11, 22.1)
		more:Add(Stone.window(Shape, 5, 10, { lift = 0.3, cross = false }), side * 8, 35, 9.1)
	end
	out:Add(Stone.lit(rock(Shape, 56, 62, 7, 20), { deep = 0.6 }):Move(0, 0.4, 0))
	return Stone.with(make, out, more)
end

-- Two needles of rock and a bridge between them, a small tower on each. 150 wide.
local function bridge(make)
	local Shape = make.Shape
	local out, more = Shape.new(), Shape.new()
	for side = -1, 1, 2 do
		out:Add(tower(Shape, 10, if side < 0 then 44 else 34, { sides = 12, teeth = 6 }), side * 62, 0, 0)
		out:Add(rock(Shape, 22, 58, 8 + side, 14), side * 62, 0, 0)
		more:Add(
			Stone.lit(
				Stone.cone(Shape, 11.5, 22, if side < 0 then Stone.RED else Stone.BLUE, { sides = 11 }),
				{ deep = 0.55 }
			),
			side * 62,
			if side < 0 then 44 else 34,
			0
		)
		more:Add(Stone.window(Shape, 4.6, 8, { lift = 0.3 }), side * 62, 14, 9.8)
	end
	-- The arch: a slab with a round hole below.
	local line = { { -46, 6 }, { -46, -14 } }
	for i = 0, 10 do
		local a = math.pi - i / 10 * math.pi
		line[#line + 1] = { math.cos(a) * 40, -14 + math.sin(a) * 15 }
	end
	line[#line + 1] = { 46, -14 }
	line[#line + 1] = { 46, 6 }
	out:Add(Shape.slab(line, 12, { colour = Stone.PALE }), 0, 0, 0)
	for face = -1, 1, 2 do
		out:Add(Stone.row(Shape, 92, 9, 3.6, 2.4, Stone.WALL), 0, 6, face * 5)
	end
	Stone.lit(out, { deep = 0.6 })
	return Stone.with(make, out, more)
end

-- ─── The floor: round gates of oak in the sky, seen from below and from above ─────────

-- A lion with a ring in his mouth. 34 across, front +z.
local function lion(Shape: any): any
	local mane = Shape.new()
	for i = 0, 10 do
		local a = i / 11 * TAU
		mane:Add(
			Shape.ball(Vector3.new(9.4, 9.4, 5), 3):Paint(if i % 2 == 0 then 0xF09A2A else 0xD9731E),
			math.cos(a) * 11.6,
			math.sin(a) * 11.6 + 1,
			1
		)
	end
	local face = Shape.ball(Vector3.new(24, 22, 12), 5):Paint(Stone.GOLD):Move(0, 0.6, 2)
	Stone.lit(face, { deep = 0.4, calm = 0.8 })
	Stone.lit(mane, { deep = 0.45, calm = 0.8 })
	local more = Shape.new()
	Stone.face(Shape, face, more, {
		size = 5,
		apart = 4.9,
		y = 3.4,
		iris = 0x2F8FE8,
		mouth = false,
		points = 16,
		cheek = 0xFF8A5A,
		lift = 0.3,
	})
	for side = -1, 1, 2 do
		more:Add(Stone.lit(Shape.ball(Vector3.new(8, 6.4, 5), 3):Paint(0xFFE09A)), side * 3.4, -4, 7.4)
		mane:Add(Shape.ball(Vector3.new(6.4, 6.4, 4), 3):Paint(Stone.GOLD), side * 8.6, 10.6, 3)
	end
	more:Add(Shape.ball(Vector3.new(5, 3.2, 3), 3):Paint(0x7E2A4A), 0, -0.8, 9.6)
	-- The ring he holds in his teeth.
	local points = {}
	for i = 0, 15 do
		local a = i / 16 * TAU
		points[i + 1] = { math.cos(a) * 7.4, math.sin(a) * 8.2 - 12.6, 8.6 }
	end
	more:Add(
		Stone.lit(
			Shape.tube(points, 1.25, { sides = 7, closed = true, smooth = 1, colour = 0xDAD6FF }),
			{ deep = 0.5 }
		)
	)
	return mane:Add(face):Add(more)
end

local function gate(sign: string)
	return function(make)
		local Shape = make.Shape
		local out = Shape.lathe({
			{ 0, -4 },
			{ 33, -4, true },
			{ 34, -7, true },
			{ 44, -7, true },
			{ 46, -5 },
			{ 46, -1.6 },
			{ 44, 0, true },
			{ 33, 0, true },
			{ 0, 0 },
		}, { sides = 28, colour = Stone.WALL })
		-- Planks of oak between the ring of stone.
		for k = -3, 3 do
			out:Split(function(x, y, z)
				return if y < -6 or x * x + z * z > 34 * 34 then -1 else 0.55 - math.abs(x - k * 8.4)
			end, function()
				return 0x6E3560
			end)
		end
		out:Paint(function(x, _, z, _, ny, _, old)
			local inside = x * x + z * z < 33.4 * 33.4 and math.abs(ny) > 0.8
			return if inside and old ~= 0x6E3560
				then (if math.floor((x + 100) / 8.4) % 2 == 0 then 0xC47444 else 0xA85A3C)
				else old
		end)
		Stone.lit(out, { deep = 0.4 })
		local more = Shape.new()
		for face = -1, 1, 2 do
			local art = Shape.new()
			-- Two bands of iron with nails of gold, over the planks.
			for side = -1, 1, 2 do
				art:Add(
					Stone.flat(Shape, { { -29, -3 }, { 29, -3 }, { 29, 3 }, { -29, 3 } }, Stone.IRON),
					0,
					side * 16,
					0.2
				)
				for i = -2, 2 do
					art:Add(Stone.disc(Shape, 3, 3, Stone.GOLD, 8), i * 11.4, side * 16, 0.4)
				end
			end
			if sign == "lion" and face < 0 then
				art:Add(lion(Shape), 0, 2, 1)
			else
				local crest = Stone.flat(
					Shape,
					Shape.Outline.smooth(
						{ { -12, 11 }, { 0, 12.4 }, { 12, 11 }, { 11, -2 }, { 0, -14 }, { -11, -2 } },
						2
					),
					Stone.GOLD
				)
				crest:Add(
					Stone.flat(
						Shape,
						Shape.Outline.smooth(
							{ { -10, 9 }, { 0, 10.4 }, { 10, 9 }, { 9, -2 }, { 0, -11.4 }, { -9, -2 } },
							2
						),
						if sign == "lion" then Stone.RED else Stone.BLUE
					),
					0,
					0,
					0.25
				)
				-- The coat of arms: a marshmallow that is very proud.
				crest:Add(Stone.flat(Shape, Shape.Outline.rect(11, 9.6, 3, 3), 0xFFB6CC), 0, 0.6, 0.5)
				for side = -1, 1, 2 do
					crest:Add(Stone.eye(Shape, 2.7, { iris = 0x8A5BFF, points = 12 }), side * 2.4, 1.4, 0.75)
					crest:Add(Stone.disc(Shape, 1.6, 1, Stone.CHEEK, 8), side * 4, -0.6, 0.75)
				end
				crest:Add(Stone.bowl(Shape, 2.8, 1.9, Stone.MOUTH, 10), 0, -0.4, 0.75)
				art:Add(crest:Scale(1.3, 1.3, 1), 0, 0, 0.8)
			end
			-- Stones of the ring, every second one paler.
			for i = 0, 13 do
				local a = i / 14 * TAU
				art:Add(
					Stone.flat(
						Shape,
						{ { -5.4, -4.2 }, { 5.4, -4.2 }, { 6, 4.2 }, { -6, 4.2 } },
						if i % 2 == 0 then 0xC9BFFF else 0x8F80E4
					):Turn(0, 0, math.deg(a) - 90),
					math.cos(a) * 39.2,
					math.sin(a) * 39.2,
					if face < 0 then 3.1 else 0.1
				)
			end
			more:Add(art:Turn(face * -90, 0, 0), 0, if face > 0 then 0.2 else -4.2, 0)
		end
		return Stone.with(make, out, more)
	end
end

-- The one somebody went through: the ring stays, with splinters of oak.
local function hole(make)
	local Shape = make.Shape
	local out = Shape.lathe({
		{ 34, -5.4, true },
		{ 44, -7, true },
		{ 46, -5 },
		{ 46, -1.6 },
		{ 44, 0, true },
		{ 34, -0.6, true },
		{ 34, -5.4, true },
	}, { sides = 28, open = true, colour = Stone.WALL }):Outward()
	for i = 0, 15 do
		local a = i / 16 * TAU + 0.1 * (i % 3)
		local shard = Shape.slab(
			{ { -4.4, 0 }, { 4.4, 0 }, { 1.4, 5 + (i * 5) % 7 } },
			2.6,
			{ colour = if i % 2 == 0 then 0xC47444 else 0x9A4E3C }
		)
		out:Add(
			shard:Turn(90, 0, 0),
			C(math.cos(a) * 35, -3 - i % 2, math.sin(a) * 35) * CFrame.Angles(0, -a - math.pi / 2, 0)
		)
	end
	return Stone.with(make, Stone.lit(out, { deep = 0.5 }):Plain("box"))
end

-- A bit of cloud in moonlight, 24 wide, its top at 0.
local function puff(make)
	local Shape = make.Shape
	local out = Shape.puff({
		{ 0, -5, 0, 6.4 },
		{ -7, -4.6, 1.5, 5 },
		{ 7, -4.8, 1, 5.2 },
		{ 2, -4.4, 5, 4.6 },
		{ -3, -4.4, -4.6, 4.8 },
	}, { detail = 5, blend = 0.1, colour = 0xFFFFFF })
	out:Paint(function(_, _, _, nx, ny, nz)
		local light = nx * -0.35 + ny * 0.8 + nz * 0.3
		return Shape.Colour.mix(0x8A6BE0, 0xF6DCFF, math.clamp(light * 0.8 + 0.35, 0, 1))
	end)
	return Stone.with(make, out:Calm(0.8))
end

-- ─── The moon: 100 across, flat, front +z. She sleeps ────────────────────────────────

local function moon(make)
	local Shape = make.Shape
	local halo = Stone.disc(Shape, 114, 114, 0x9A6AC8, 48)
	local out = Stone.disc(Shape, 100, 100, 0xE6D09A, 48)
	-- Seas in a warmer tone; two of them are closed eyes, one a small mouth.
	for _, p in
		{
			{ -30, 22, 17, 13 },
			{ -10, 34, 11, 8 },
			{ 33, 12, 14, 18 },
			{ 26, -26, 20, 13 },
			{ -34, -12, 11, 14 },
			{ -8, -36, 15, 9 },
			{ 12, 40, 8, 6 },
			{ 40, -8, 6, 6 },
		}
	do
		out:Add(Stone.disc(Shape, p[3], p[4], 0xCFAE72, 16), p[1], p[2], 0.4)
	end
	return { make.Craft.piece(halo:Calm(1):Add(out:Calm(1), 0, 0, 1):Plain("ball"), "Neon", { light = true }) }
end

-- Her face, laid over her: asleep, and wide awake when somebody roars.
local function face(awake: boolean)
	return function(make)
		local Shape = make.Shape
		local out = Shape.new()
		for side = -1, 1, 2 do
			if awake then
				local eye = Stone.disc(Shape, 13, 16, 0x6A4AC0, 20)
				eye:Add(Stone.disc(Shape, 5, 6, 0xFFFFFF, 12), -1.8, 3.6, 0.3)
				out:Add(eye, side * 15, 6, 0)
			else
				out:Add(
					Stone.line(
						Shape,
						{ { -7, 1.6 }, { -3.5, -1.6 }, { 3.5, -1.6 }, { 7, 1.6 } },
						2.2,
						0xD9A060
					),
					side * 15,
					4,
					0
				)
			end
			out:Add(Stone.disc(Shape, 11, 6, 0xFFB8A0, 14), side * 25, -6, 0)
		end
		if awake then
			out:Add(Stone.disc(Shape, 9, 12, 0xA8407A, 16), 0, -12, 0)
		else
			out:Add(
				Stone.line(Shape, { { -5, 1.4 }, { -2, -1.2 }, { 2, -1.2 }, { 5, 1.4 } }, 2, 0xD9A060),
				0,
				-10,
				0
			)
		end
		return Stone.with(make, out:Plain("ball"))
	end
end

return Far.Recipes({
	["castle/storey_gate"] = { landmark = true, make = storey("gate") },
	["castle/storey_hall"] = { landmark = true, make = storey("hall") },
	["castle/hoard"] = { landmark = true, make = hoard },
	["castle/isle"] = isle,
	["castle/fir"] = fir,
	["castle/post"] = { landmark = true, make = post },
	["castle/wall"] = { landmark = true, make = wall },
	["castle/castle"] = { landmark = true, make = castle },
	["castle/bridge"] = { landmark = true, make = bridge },
	["castle/gate_lion"] = { landmark = true, make = gate("lion") },
	["castle/gate_crest"] = { landmark = true, make = gate("crest") },
	["castle/gate_open"] = { landmark = true, make = hole },
	["castle/puff"] = puff,
	["castle/moon"] = moon,
	["castle/moon_asleep"] = face(false),
	["castle/moon_awake"] = face(true),
}, {
	{ "castle/isle", 0.02 },
	"castle/fir",
	{ "castle/puff", 0.014 },
	"castle/gate_lion",
	"castle/gate_crest",
}, {
	["castle/castle"] = 0.012,
	["castle/bridge"] = 0.016,
	["castle/storey_gate"] = 0.01,
	["castle/storey_hall"] = 0.01,
	["castle/gate_lion"] = 0.005,
	["castle/post"] = 0.003,
	["castle/wall"] = 0.004,
	["castle/isle"] = 0.004,
})
