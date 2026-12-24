--[[
	The land of the hangar: blast doors for a floor, the tower the robot stands in, the gate that counts down, platforms with cranes and
	boxes, a radar that listens, a tank asleep, a satellite, and far away the mother ship, which is a hen on her nest.
	Everything stands on y = 0 with its front to +z, but door, gate, lamps and satellite: they hang about their middle.
]]
local Far = require(game:GetService("ReplicatedStorage").Packages.Far)

local Metal = require(script.Parent.Parent.Metal)
local Skin = require(script.Parent.Parent.Skin)

type Any = any

local TAU = 2 * math.pi
local section = Metal.section

local function up(_: number, y: number, _z: number): number
	return y
end

-- A box with cut corners from y0 to y1.
local function box(
	Shape: Any,
	wide: number,
	deep: number,
	y0: number,
	y1: number,
	colour: any,
	cut: number?
): Any
	local c = cut or math.min(wide, deep) * 0.12
	return Metal.loft(Shape, {
		{ y0, section(wide - c, deep - c, c) },
		{ y0 + c * 0.6, section(wide, deep, c) },
		{ y1 - c * 0.6, section(wide, deep, c) },
		{ y1, section(wide - c, deep - c, c) },
	}, colour)
end

local function drum(Shape: Any, wide: number, y0: number, y1: number, colour: any, sides: number?): Any
	local r, c = wide / 2, math.min(wide, y1 - y0) * 0.08
	return Shape.lathe({
		{ 0, y0 },
		{ r - c, y0, true },
		{ r, y0 + c, true },
		{ r, y1 - c, true },
		{ r - c, y1, true },
		{ 0, y1 },
	}, { sides = sides or 20, colour = colour })
end

local function beam(Shape: Any, from: { number }, to: { number }, thick: number, colour: any): Any
	return Shape.tube({ from, to }, thick, { sides = 4, colour = colour, soft = 20 })
end

-- A yellow edge around a deck, black stripes on all its sides.
local function rim(
	Shape: Any,
	wide: number,
	deep: number,
	y0: number,
	y1: number,
	cut: number,
	step: number
): Any
	local out = Metal.lit(box(Shape, wide, deep, y0, y1, Metal.GOLD, cut), { deep = 0.4 })
	for side = 0, 3 do
		local long, far = if side % 2 == 0 then wide else deep, if side % 2 == 0 then deep else wide
		out:Add(
			Metal.warn(Shape, long - cut * 2, (y1 - y0) * 0.94, step)
				:Move(0, (y0 + y1) / 2, far / 2 + 0.12)
				:Turn(0, side * 90, 0)
		)
	end
	return out
end

-- ─── The floor ──────────────────────────────────────────────────────────────────────

local function arc(Shape: Any, inner: number, outer: number, y: number, sides: number, colour: any): Any
	return Shape.lathe({
		{ inner, -y },
		{ outer - 0.8, -y, true },
		{ outer, 0.8 - y, true },
		{ outer, y - 0.8, true },
		{ outer - 0.8, y, true },
		{ inner, y, true },
		{ inner, -y },
	}, {
		sides = sides,
		colour = colour,
		open = true, -- closed, it has a lid in the middle and one flies through a wall
	}):Outward()
end

local function frame(Shape: Any): Any
	local out = arc(Shape, 18, 22.4, 2.6, 40, Metal.GREY)
	-- Warning stripes all the way round.
	out:Paint(function(x, _, z, _, ny, _, old)
		local a = math.atan2(z, x) / TAU * 40
		return if math.abs(ny) > 0.6 then (if a % 2 < 1 then Metal.GOLD else Metal.INK) else old
	end)
	Metal.lit(out, { deep = 0.4 })
	for i = 0, 7 do
		local a = (i + 0.5) / 8 * TAU
		out:Add(
			Metal.lit(box(Shape, 4.4, 5, -3.6, 3.6, Metal.WHITE, 0.8), { deep = 0.5 })
				:Turn(0, i * 45 + 22.5, 0),
			math.sin(a) * 21.4,
			0,
			math.cos(a) * 21.4
		)
	end
	return out
end

-- Eight blades like a shutter, an egg painted over them; above and below the same.
local function door(make)
	local Shape = make.Shape
	local out = frame(Shape)
	for i = 0, 7 do
		local blade = Shape.slab(
			{ { 0, 0 }, { 18.4, -7.4 }, { 18.4, 7.8 } },
			1.6,
			{ round = 0.4, steps = 1, colour = if i % 2 == 0 then Metal.WHITE else Metal.GREY, soft = 16 }
		)
		out:Add(
			Metal.lit(blade:Turn(90, 0, 0), { deep = 0.35 }):Turn(0, i * 45, 0),
			0,
			(i % 2) * 0.5 - 0.25,
			0
		)
	end
	local more = Shape.new()
	for side = 0, 180, 180 do
		local egg = Shape.Outline.smooth(
			{ { 0, 11.4 }, { 5.8, 5.4 }, { 7.6, -2.6 }, { 0, -9.4 }, { -7.6, -2.6 }, { -5.8, 5.4 } },
			3
		)
		local sign = Metal.flat(Shape, Metal.offset(egg, 1.1), Metal.TEAL)
		sign:Add(Metal.flat(Shape, egg, Metal.GOLD), 0, 0, 0.12)
		for s = -1, 1, 2 do
			sign:Add(Metal.eye(Shape, 3.8, { iris = 0x3A6AE0, points = 16 }), s * 3, 1.8, 0.24)
		end
		sign:Add(Metal.bowl(Shape, 3.4, 2.6, Metal.MOUTH, 12), 0, -1.8, 0.24)
		more:Add(sign:Turn(-90 + side, 0, 0), 0, if side == 0 then 1.4 else -1.4, 0)
	end
	return Metal.with(make, out, more)
end

local function door_open(make)
	local Shape = make.Shape
	local out = frame(Shape)
	-- The blades have gone into the frame, their tips still look out.
	for i = 0, 7 do
		local blade = Shape.slab(
			{ { 15.6, 0 }, { 18.4, -5 }, { 18.4, 5.4 } },
			1.4,
			{ round = 0.3, steps = 1, colour = Metal.WHITE, soft = 16 }
		)
		out:Add(Metal.lit(blade:Turn(90, 0, 0), { deep = 0.35 }):Turn(0, i * 45, 0))
	end
	return Metal.with(make, out)
end

-- ─── The middle ─────────────────────────────────────────────────────────────────────

-- The tower behind the robot, 150 high, 60 wide; he stands on its foot, y = 0.
local function tower(make)
	local Shape = make.Shape
	local out = Metal.lit(box(Shape, 62, 50, -12, 0, Metal.GREY, 4), { deep = 0.5 })
	out:Add(rim(Shape, 63, 51, -5.4, -1.8, 4, 3))
	out:Add(
		Metal.lit(
			Metal.loft(Shape, { { -40, section(16, 16, 4) }, { -12, section(50, 40, 10) } }, Metal.DARK),
			{ deep = 0.5 }
		)
	)
	local more = Shape.new()
	for side = -1, 1, 2 do
		-- Two pillars and the ladder of braces between them.
		more:Add(Metal.lit(box(Shape, 8, 8, 0, 150, Metal.WHITE, 1.6), { deep = 0.55 }), side * 22, 0, -20)
		for k = 0, 4 do
			local y = 6 + k * 28
			more:Add(
				Metal.lit(
					beam(Shape, { side * 20, y, -20 }, { -side * 20, y + 28, -20 }, 1.6, Metal.DARK),
					{ deep = 0.4 }
				)
			)
		end
		-- Arms with a platform that hold him by the shoulders.
		for _, y in { 52, 108 } do
			more:Add(rim(Shape, 12, 34, y - 1.6, y + 1.6, 1.2, 2.4), side * 38, 0, -4)
			more:Add(
				Metal.lit(
					beam(Shape, { side * 24, y - 14, -20 }, { side * 38, y - 2, -4 }, 1.4, Metal.DARK),
					{ deep = 0.4 }
				)
			)
			for z = -18, 10, 14 do
				more:Add(
					Metal.lit(
						beam(Shape, { side * 43, y, z }, { side * 43, y + 7, z }, 0.7, Metal.WHITE),
						{ deep = 0.4 }
					)
				)
			end
			more:Add(
				Metal.lit(
					beam(Shape, { side * 43, y + 7, -19 }, { side * 43, y + 7, 11 }, 0.8, Metal.WHITE),
					{ deep = 0.4 }
				)
			)
		end
	end
	for k = 0, 5 do
		more:Add(
			Metal.lit(box(Shape, 44, 6, 5 + k * 28, 9 + k * 28, Metal.TEAL, 1), { deep = 0.5 }),
			0,
			0,
			-20
		)
	end
	-- Lamps on its head.
	more:Add(Metal.lit(box(Shape, 58, 12, 150, 157, Metal.CORAL, 2)), 0, 0, -20)
	local light = Shape.new()
	for i = -2, 2 do
		light:Add(
			Shape.lathe(
				{ { 0, 0.6 }, { 3, 0.4 }, { 3.4, -0.6 } },
				{ sides = 14, colour = 0xFFF6CE, open = true }
			)
				:Outward()
				:Turn(90, 0, 0),
			i * 10,
			153.6,
			-13.4
		)
	end
	out:Add(more)
	return {
		make.Craft.piece(out, "Plaster", { tile = false }),
		make.Craft.piece(light:Calm(1), "Neon", { light = true }),
	}
end

-- ─── The gate ───────────────────────────────────────────────────────────────────────

-- A ring one is shot through, open 44 to every side, eight pieces of armour with a rail of lamps (mecha/lamps_...).
local function gate(make)
	local Shape = make.Shape
	local out = Shape.new()
	for i = 0, 7 do
		local plate = Shape.slab(
			{ { -20.4, 45.6 }, { 20.4, 45.6 }, { 23.4, 53 }, { 17, 58.6 }, { -17, 58.6 }, { -23.4, 53 } },
			13,
			{ round = 1.6, steps = 1, colour = if i % 2 == 0 then Metal.WHITE else Metal.TEAL, soft = 16 }
		)
		Metal.seam(plate, function(x)
			return x
		end, 0, 0.7)
		Metal.band(plate, up, 47.6, 49.4, Metal.DARK)
		out:Add(Metal.lit(plate:Turn(0, 0, i * 45)))
		local joint = Metal.lit(box(Shape, 8, 17, 47, 61, Metal.GOLD, 1.8), { deep = 0.45 })
		for turn = 0, 180, 180 do
			joint:Add(Metal.warn(Shape, 12, 4.4, 2):Turn(0, 0, 90):Move(0, 54, 8.7):Turn(0, turn, 0))
		end
		out:Add(joint:Turn(0, 0, i * 45 + 22.5))
	end
	-- Two places to stand for those who wave.
	for side = -1, 1, 2 do
		out:Add(Metal.lit(box(Shape, 22, 22, -3, 0, Metal.GREY, 1.6), { deep = 0.5 }), side * 68, 0, 4)
	end
	return Metal.with(make, out)
end

local function lamps(colour: any, core: any)
	return function(make)
		local Shape = make.Shape
		local out = Shape.new()
		for _ = 1, 8 do
			for x = -12, 12, 12 do
				out:Add(
					Shape.lathe(
						{ { 0, 1 }, { 1.6, 0.8 }, { 2.6, -0.6 } },
						{ sides = 10, smooth = 1, colour = colour, open = true }
					)
						:Outward()
						:Paint(function(px, _, pz)
							return Shape.Colour.mix(
								core,
								colour,
								math.clamp(math.sqrt(px * px + pz * pz) / 2.2, 0, 1)
							)
						end)
						:Turn(90, 0, 0),
					x,
					53.4,
					7
				):Turn(0, 0, 0)
			end
			out:Turn(0, 0, 45)
		end
		return { make.Craft.piece(out:Calm(1), "Neon", { light = true }) }
	end
end

-- ─── Near ───────────────────────────────────────────────────────────────────────────

-- A platform in the air with a crane that lifts an egg, boxes, and engines under it. 64 wide, 60 high.
local function platform(make)
	local Shape = make.Shape
	local out = Metal.lit(box(Shape, 64, 44, -7, 0, Metal.WHITE, 3), { deep = 0.5 })
	out:Add(rim(Shape, 65, 45, -4, -0.8, 3, 2.6))
	local more = Shape.new()
	for i = 0, 3 do
		local x, z = if i % 2 == 0 then -22 else 22, if i < 2 then -13 else 13
		more:Add(
			Metal.lit(
				Shape.lathe(
					{ { 3, -7 }, { 4.6, -9, true }, { 7, -15, true }, { 4, -14 }, { 0, -11 } },
					{ sides = 14, colour = Metal.DARK, open = true }
				):Outward(),
				{ deep = 0.4 }
			),
			x,
			0,
			z
		)
	end
	-- The crane.
	more:Add(Metal.lit(drum(Shape, 14, 0, 6, Metal.DARK), { deep = 0.5 }), -18, 0, -6)
	more:Add(Metal.lit(box(Shape, 7, 7, 6, 40, Metal.CORAL, 1.4)), -18, 0, -6)
	more:Add(Metal.lit(box(Shape, 12, 11, 34, 45, Metal.WHITE, 2)), -18, 0, -6)
	more:Add(
		Metal.fill(Shape, Metal.round({ { -4, 37 }, { 4, 37 }, { 4, 42.6 }, { -4, 42.6 } }, 1, 2), 0x2A4A8E),
		-18,
		0,
		-0.35
	)
	more:Add(
		Metal.lit(
			Metal.loft(Shape, { { 0, section(5, 6, 1.2) }, { 46, section(3, 3.4, 0.8) } }, Metal.CORAL)
				:Turn(0, 0, -78)
		),
		-14,
		41,
		-6
	)
	more:Add(Metal.lit(box(Shape, 10, 8, 37, 44, Metal.DARK, 1.6), { deep = 0.5 }), -28, 0, -6)
	more:Add(beam(Shape, { 28, 50, -6 }, { 28, 34, -6 }, 0.4, Metal.INK))
	-- What it lifts: an egg in a strap.
	local egg = Shape.ball(Vector3.new(13, 16, 13), 5):Paint(0xFFF4E2)
	Metal.band(egg, up, -2, 1, Metal.TEAL)
	Metal.lit(egg, { deep = 0.5 })
	local asleep = Shape.new()
	Metal.face(Shape, egg:Clone(), asleep, {
		size = 2.8,
		apart = 2.6,
		y = 3.4,
		eyes = "shut",
		mouth = "oh",
		wide = 1.6,
		low = 2.6,
		points = 14,
		lift = 0.15,
	})
	egg:Add(asleep)
	more:Add(egg, 28, 26, -6)
	-- Boxes, one with an egg on it, one with an arrow that points the wrong way.
	for i, p in { { 12, 0, 10, Metal.TEAL }, { 25, 0, 8, Metal.GOLD }, { 17, 11, 9, Metal.GREY } } do
		more:Add(
			Metal.lit(box(Shape, 11, 11, 0, 11, p[4], 1), { deep = 0.5 }):Turn(0, i * 14 - 24, 0),
			p[1],
			p[2],
			p[3]
		)
	end
	return Metal.with(make, out, more)
end

-- A radar, 44 high: a dish with a face that listens.
local function radar(make)
	local Shape = make.Shape
	local out = Metal.lit(
		Metal.loft(Shape, {
			{ -6, section(12, 12, 3) },
			{ 0, section(24, 24, 6) },
			{ 5, section(24, 24, 6) },
			{ 8, section(12, 12, 3) },
		}, Metal.WHITE),
		{ deep = 0.5 }
	)
	out:Add(Metal.lit(drum(Shape, 8, 8, 22, Metal.DARK), { deep = 0.5 }))
	local dish = Shape.lathe({
		{ 0, -4 },
		{ 8, -3 },
		{ 15, 1.6 },
		{ 19, 7.4, true },
		{ 18, 7.8, true },
		{ 13.6, 2.6 },
		{ 7, -1.4 },
		{ 0, -2.2 },
	}, { sides = 32, smooth = 1, colour = Metal.WHITE })
	dish:Turn(90, 0, 0)
	dish:Paint(function(x, y, z, _, _, nz, old)
		local far = math.sqrt(x * x + y * y)
		return if nz < 0 and z < 4 then Metal.TEAL elseif far > 17.6 then Metal.CORAL else old
	end)
	Metal.lit(dish, { deep = 0.42 })
	local more = Shape.new()
	Metal.face(Shape, dish:Clone(), more, {
		size = 6,
		apart = 5.6,
		y = 1.6,
		iris = 0x12879A,
		mouth = "oh",
		wide = 3.4,
		low = 6,
		points = 22,
		lift = 0.4,
	})
	dish:Add(more)
	dish:Add(Metal.lit(beam(Shape, { 0, 0, -1 }, { 0, 0, 14 }, 0.7, Metal.DARK), { deep = 0.4 }))
	dish:Add(Metal.lit(Shape.ball(4, 3):Paint(Metal.CORAL), { deep = 0.4 }), 0, 0, 15)
	out:Add(dish:Turn(-24, 0, 0), 0, 28, 2)
	return Metal.with(make, out)
end

-- A tank, 52 high, round like a pear, asleep. On his belly it says how full he is.
local function tank(make)
	local Shape = make.Shape
	local out = Shape.lathe(
		{ { 0, 6 }, { 11, 8 }, { 15, 16 }, { 14, 28 }, { 11, 38 }, { 6, 44 }, { 0, 45.6 } },
		{ sides = 34, smooth = 1, colour = Metal.WHITE }
	)
	Metal.band(out, up, 12, 15, Metal.CORAL)
	Metal.band(out, up, 38.4, 39.6, Metal.TEAL)
	Metal.lit(out, { deep = 0.5 })
	local more = Shape.new()
	Metal.face(Shape, out:Clone(), more, {
		size = 5,
		apart = 5,
		y = 29,
		eyes = "shut",
		mouth = "oh",
		wide = 2.8,
		low = 5,
		points = 24,
		lift = 0.25,
	})
	for i = 0, 3 do
		local a = i / 4 * TAU + TAU / 8
		more:Add(
			Metal.lit(
				beam(
					Shape,
					{ math.cos(a) * 11, 12, math.sin(a) * 11 },
					{ math.cos(a) * 15, -4, math.sin(a) * 15 },
					1.6,
					Metal.DARK
				),
				{ deep = 0.4 }
			)
		)
	end
	more:Add(Metal.lit(drum(Shape, 38, -7, -3.6, Metal.GREY, 28), { deep = 0.5 }))
	more:Add(
		Metal.lit(
			Shape.tube(
				{ { 0, 45, 0 }, { 0, 51, 0 }, { 7, 52, 0 }, { 17, 46, 0 }, { 17.6, 20, 0 }, { 14, 14, 0 } },
				1.3,
				{ sides = 8, smooth = 3, colour = Metal.GOLD }
			),
			{ deep = 0.45 }
		)
	)
	return Metal.with(make, out, more)
end

-- A satellite, 64 wide; it has seen the flyer coming for a while.
local function satellite(make)
	local Shape = make.Shape
	local out = Metal.lit(box(Shape, 15, 15, -9, 9, Metal.WHITE, 3), { deep = 0.5 })
	local more = Shape.new()
	Metal.face(Shape, out:Clone(), more, {
		size = 4.6,
		apart = 3.4,
		y = 1.6,
		iris = 0xFF6A3E,
		mouth = "smile",
		wide = 3.6,
		low = 4.2,
		points = 20,
		lift = 0.2,
	})
	for side = -1, 1, 2 do
		more:Add(
			Metal.lit(beam(Shape, { side * 7, 0, 0 }, { side * 12, 0, 0 }, 1, Metal.DARK), { deep = 0.4 })
		)
		local panel = Shape.slab(
			Metal.round({ { -11, -8 }, { 11, -8 }, { 11, 8 }, { -11, 8 } }, 1.4, 1),
			1.2,
			{ round = 0.3, steps = 1, colour = 0x2F62D8, soft = 16 }
		)
		for k = -1, 1 do
			Metal.band(panel, function(x)
				return x
			end, k * 5.5 - 0.35, k * 5.5 + 0.35, 0xDCEBFF)
		end
		Metal.band(panel, up, -0.35, 0.35, 0xDCEBFF)
		more:Add(Metal.lit(panel, { deep = 0.35 }):Turn(-16, 0, 0), side * 22.6, 0, 0)
	end
	more:Add(Metal.lit(beam(Shape, { 0, 9, 0 }, { 0, 17, 0 }, 0.6, Metal.DARK), { deep = 0.4 }))
	more:Add(Metal.lit(Shape.ball(3.4, 3):Paint(Metal.CORAL), { deep = 0.4 }), 0, 18, 0)
	more:Add(Metal.lit(drum(Shape, 9, -14, -9, Metal.GOLD, 14), { deep = 0.45 }))
	return Metal.with(make, out, more)
end

-- ─── Far ────────────────────────────────────────────────────────────────────────────

-- The mother ship: a hen of steel on a nest of beams, 150 wide, 120 high. Her windows are lit, her eyes are shut: she broods.
local function hen(make)
	local Shape = make.Shape
	local field = Skin.field({
		{ 0, 38, 0, 27 },
		{ 0, 40, -26, 20 },
		{ 0, 60, -46, 10, 0, 78, -58, 5 },
		{ 0, 62, 20, 15 },
		{ 0, 82, 24, 14.5 },
	}, 4)
	local out =
		Skin.make(Shape, field, { detail = 9, centre = { 0, 48, 0 }, reach = 70, colour = Metal.WHITE })
	-- Plates, and a line of windows along her side.
	for _, y in { 30, 52, 68 } do
		Metal.seam(out, up, y, 0.9)
	end
	Metal.band(out, up, 20, 27, Metal.TEAL)
	Metal.lit(out, { deep = 0.55 })
	local body = out:Clone()
	local more = Shape.new()
	Metal.face(Shape, body, more, {
		size = 7.6,
		apart = 6.4,
		y = 84,
		eyes = "shut",
		mouth = false,
		points = 24,
		lift = 0.4,
		cheek = 0xFFA08A,
	})
	for side = -1, 1, 2 do
		-- Wings: two rows of plates.
		for k = 0, 3 do
			more:Add(
				Metal.lit(
					Shape.slab({ { -10, 6 }, { 10, 6 }, { 13, -4 }, { 0, -12 }, { -13, -4 } }, 3, {
						round = 0.8,
						steps = 1,
						colour = if k % 2 == 0 then Metal.WHITE else Metal.TEAL,
						soft = 16,
					}):Turn(0, side * 90, 0),
					{ deep = 0.5 }
				),
				side * (28 - k * 0.9),
				45 - (k % 2) * 7,
				13 - k * 13
			)
		end
		for k = 0, 5 do
			local window = Metal.disc(Shape, 3.6, 3.6, 0xFFE08A, 8):Turn(0, side * 90, 0)
			more:Add(window, side * (25.6 - math.abs(k - 2.2) * 0.8), 58 - math.abs(k - 2) * 0.4, 12 - k * 7)
		end
	end
	-- Beak, comb, wattle.
	more:Add(
		Metal.lit(
			Metal.loft(
				Shape,
				{ { 0, section(10, 7, 2) }, { 11, section(1.6, 1.4, 0.4), 0, 2 } },
				Metal.GOLD,
				{ soft = 24 }
			):Turn(90, 0, 0),
			{ deep = 0.45 }
		),
		0,
		79,
		36
	)
	local comb = Shape.Outline.smooth(
		{ { 12, 0 }, { 13, 8 }, { 8, 6 }, { 5, 14 }, { 0, 7 }, { -5, 13 }, { -9, 4 }, { -8, -3 } },
		2
	)
	more:Add(
		Metal.lit(Shape.slab(comb, 4, { round = 1.2, steps = 1, colour = Metal.CORAL }):Turn(0, -90, 0)),
		0,
		95,
		22
	)
	more:Add(Metal.lit(Shape.ball(Vector3.new(4, 8, 4), 3):Paint(Metal.CORAL)), 0, 70, 38)
	-- The nest: beams across each other, and two eggs that look out.
	for i = 0, 14 do
		local a = i / 15 * TAU
		local b = a + 0.85 + 0.14 * math.sin(i * 5)
		local y = 4 + 9 * ((i * 0.618) % 1)
		more:Add(
			Metal.lit(
				beam(
					Shape,
					{ math.cos(a) * 44, y + 3, math.sin(a) * 44 - 6 },
					{ math.cos(b) * 44, y - 3 + 5 * math.sin(i * 3), math.sin(b) * 44 - 6 },
					3.4,
					if i % 3 == 0 then Metal.GOLD else 0xC98A52
				),
				{ deep = 0.5 }
			)
		)
	end
	more:Add(
		Metal.lit(
			Shape.lathe(
				{ { 0, -16 }, { 26, -13 }, { 41, 0 }, { 44, 8 }, { 0, 10 } },
				{ sides = 28, smooth = 1, colour = 0xA8703E }
			),
			{ deep = 0.5 }
		),
		0,
		0,
		-6
	)
	for side = -1, 1, 2 do
		more:Add(
			Metal.lit(Shape.ball(Vector3.new(15, 19, 15), 5):Paint(0xFFF4E2), { deep = 0.5 })
				:Turn(0, 0, -side * 12),
			side * 25,
			20,
			24
		)
	end
	return Metal.with(make, out, more)
end

return Far.Recipes(
	{
		["mecha/door"] = { landmark = true, make = door },
		["mecha/door_open"] = door_open,
		["mecha/tower"] = { landmark = true, make = tower },
		["mecha/gate"] = { landmark = true, make = gate },
		["mecha/lamps_red"] = lamps(0xFF5A3A, 0xFFE0C0),
		["mecha/lamps_green"] = lamps(0x3CE88A, 0xE8FFE0),
		["mecha/platform"] = { landmark = true, make = platform },
		["mecha/radar"] = { landmark = true, make = radar },
		["mecha/tank"] = { landmark = true, make = tank },
		["mecha/satellite"] = satellite,
		["mecha/hen"] = { landmark = true, make = hen },
	},
	{ "mecha/door", "mecha/platform", "mecha/radar", "mecha/tank", "mecha/satellite" },
	{ ["mecha/hen"] = 0.005, ["mecha/tower"] = 0.003 }
)
