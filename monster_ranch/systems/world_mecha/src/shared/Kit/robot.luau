--[[
	The giant of the hangar: a robot like a rooster, 100 high, comb, beak and tail of feathers, with a chick in the cockpit. He is built
	like a doll: every piece hangs on its joint (0, 0, 0), its front +z, and client/Robot.luau puts them together. What stands on the
	left and on the right is the same piece turned round; only his fists are two.

		head on its neck, eyes that lie before it (awake, happy, low), jaw    chest on the waist    hips    shoulder arm forearm fist
		thigh shin foot (hanging down)    wing (out to +x)    tail (back and up)    jet (a flame, down)
]]
local Metal = require(script.Parent.Parent.Metal)

type Any = any

local section = Metal.section

local function up(_: number, y: number, _z: number): number
	return y
end
local function across(x: number): number
	return x
end

-- A plate cut out of an outline, `thick`, with cut edges; its outline stands in y and z afterwards (first number = z).
local function fin(Shape: Any, outline: { any }, thick: number, colour: any, cut: number?): Any
	return Metal.lit(
		Shape.slab(outline, thick, { round = cut or 0.6, steps = 1, colour = colour, soft = 16 })
			:Turn(0, -90, 0)
	)
end

local function rod(Shape: Any, wide: number, long: number, colour: any, sides: number?): Any
	return Shape.lathe({
		{ 0, -long / 2 },
		{ wide / 2 - 0.4, -long / 2, true },
		{ wide / 2, 0.4 - long / 2, true },
		{ wide / 2, long / 2 - 0.4, true },
		{ wide / 2 - 0.4, long / 2, true },
		{ 0, long / 2 },
	}, {
		sides = sides or 14,
		colour = colour,
	})
end

-- ─── Head ───────────────────────────────────────────────────────────────────────────

local FACE = 11.3 -- how far in front his dark face lies

local function head(make)
	local Shape = make.Shape
	local out = Metal.loft(Shape, {
		{ 0.4, section(12, 13, 3) },
		{ 3, section(16.5, 18, 4, 0.6) },
		{ 8, section(21, 20.6, 5, 0.4) },
		{ 14.6, section(21.6, 20.6, 6, 0.4) },
		{ 18.6, section(18, 17.6, 6) },
		{ 21.2, section(11, 11.6, 4) },
		{ 22, section(5, 6, 2) },
	}, Metal.WHITE, { soft = 24 })
	Metal.seam(out, across, 0, 0.34)
	Metal.band(out, up, 16.4, 17.5, Metal.TEAL)
	Metal.lit(out)
	local more = Shape.new()
	-- The dark plate in which the eyes glow.
	more:Add(Metal.lit(
		Metal.loft(Shape, {
			{ 3.2, section(11, 3, 0.8), 0, 9.4 },
			{ 5.6, section(16.4, 3.6, 0.8), 0, 9.4 },
			{ 12.6, section(17.6, 3.6, 0.8), 0, 9.4 },
			{ 14.6, section(15, 3, 0.8), 0, 9.2 },
		}, 0x1B2350, { soft = 16 }),
		{ deep = 0.35 }
	))
	for side = -1, 1, 2 do
		-- Guards for his cheeks, like the jaws of a helmet.
		local guard = Shape.slab(
			{ { 5.6, 1.4 }, { 8.4, 0.2 }, { 11.2, 6 }, { 11.4, 12.6 }, { 9.4, 14.4 }, { 8.3, 7.2 } },
			6,
			{
				round = 0.8,
				steps = 1,
				colour = Metal.WHITE,
				soft = 16,
			}
		)
		Metal.seam(guard, up, 6.4, 0.4)
		Metal.lit(guard)
		if side < 0 then
			guard:Mirror("x")
		end
		more:Add(guard, 0, 0, 9.4)
		-- Ears: a hub, and a blade that sweeps back.
		more:Add(
			Metal.lit(rod(Shape, 8.4, 3, Metal.TEAL, 16):Turn(0, 0, 90), { deep = 0.5 }),
			side * 11.6,
			10,
			-0.6
		)
		more:Add(
			Metal.lit(rod(Shape, 4.4, 1.4, Metal.GOLD, 12):Turn(0, 0, 90), { deep = 0.5 }),
			side * 13.3,
			10,
			-0.6
		)
		more:Add(
			fin(Shape, { { 1.4, 11 }, { -2.6, 9.4 }, { -9.6, 21.4 }, { -6.6, 21 } }, 1.3, Metal.WHITE, 0.4),
			side * 13.3,
			0,
			0
		)
	end
	-- The brow: a visor with a keel, it makes him look brave.
	local brow = Metal.loft(Shape, {
		{ 12.2, section(19.6, 5, 1.6, 2.6), 0, 9.6 },
		{ 13.6, section(21.8, 6, 1.8, 3.4), 0, 9.6 },
		{ 16.2, section(19, 5, 1.8, 1.6), 0, 8.4 },
	}, Metal.TEAL, { soft = 14 })
	more:Add(Metal.lit(brow))
	-- The beak, its upper half.
	local beak = Metal.loft(Shape, {
		{ 0, section(8.8, 4.6, 1.5) },
		{ 3.6, section(6.6, 3.6, 1.2), 0, 0.2 },
		{ 7.4, section(1.2, 1.2, 0.3), 0, 1.5 },
	}, Metal.GOLD, { soft = 24 }):Turn(90, 0, 0)
	more:Add(Metal.lit(beak, { deep = 0.5 }), 0, 6, 10)
	-- The comb of a rooster: one plate, five flames.
	local comb = Shape.Outline.smooth({
		{ 10.4, 15.6 },
		{ 11.6, 22.6 },
		{ 8, 21.4 },
		{ 7.6, 29 },
		{ 2.8, 24.6 },
		{ 0.4, 33 },
		{ -3.2, 25.4 },
		{ -7.8, 30.4 },
		{ -8, 22.6 },
		{ -13.4, 23.4 },
		{ -10.6, 13.4 },
	}, 2)
	more:Add(fin(Shape, comb, 3, Metal.CORAL, 0.9))
	for side = -1, 1, 2 do
		-- And his wattles.
		more:Add(
			Metal.lit(
				Shape.slab(
					Shape.Outline.smooth(
						{ { 0.2, 3.4 }, { 2.9, 3.8 }, { 3.7, -1 }, { 2, -3.6 }, { 0.5, -1.4 } },
						2
					),
					1.6,
					{ round = 0.5, steps = 1, colour = Metal.CORAL }
				),
				{ deep = 0.5 }
			),
			side * 2.6 - 2,
			0,
			12.4
		)
	end
	return Metal.with(make, out, more)
end

local function jaw(make)
	local Shape = make.Shape
	local out = Metal.loft(Shape, {
		{ 0, section(7.4, 2, 0.6) },
		{ 3.2, section(5.4, 1.7, 0.5) },
		{ 5.4, section(1.2, 1, 0.3), 0, -0.4 },
	}, 0xF09A1E, { soft = 24 }):Turn(90, 0, 0)
	return Metal.with(make, Metal.lit(out, { deep = 0.5 }))
end

-- His eyes, laid on the dark plate of the head.
local function eyes(kind: string)
	return function(make)
		local Shape = make.Shape
		local out = Shape.new()
		for side = -1, 1, 2 do
			local eye
			if kind == "awake" then
				local line = Metal.round({ { 1.5, 7.2 }, { 6.6, 8.2 }, { 7.8, 12.6 }, { 2, 10.6 } }, 1.1, 3)
				eye = Metal.fill(Shape, Metal.offset(line, 0.45), 0x1FA8B0)
				eye:Add(Metal.fill(Shape, line, Metal.GLOW), 0, 0, 0.12)
				eye:Paint(function(_, y, z, _, _, _, old)
					return if z > 0.1
						then Shape.Colour.mix(0xFFFFFF, 0x54F0DC, math.clamp((12.2 - y) / 4.6, 0, 1))
						else old
				end)
				eye:Add(Metal.disc(Shape, 1.5, 1.7, 0xFFFFFF, 12), 3.4, 9.9, 0.2)
			elseif kind == "happy" then
				eye = Metal.line(
					Shape,
					{ { 1.6, 8.2 }, { 3, 10.8 }, { 6, 11.2 }, { 7.6, 8.8 } },
					1.25,
					0x9CFFEA,
					true
				)
			else
				eye = Metal.line(
					Shape,
					{ { 1.8, 9.4 }, { 3.4, 8.6 }, { 6, 8.6 }, { 7.6, 9.4 } },
					0.95,
					0xFFB648,
					true
				)
			end
			if side < 0 then
				eye:Mirror("x")
			end
			out:Add(eye, 0, 0, FACE)
		end
		return Metal.with(make, out:Calm(1):Plain("box"))
	end
end

-- ─── Body ───────────────────────────────────────────────────────────────────────────

local function chest(make)
	local Shape = make.Shape
	local out = Metal.loft(Shape, {
		{ 4, section(19, 14, 4, 0.6) },
		{ 9, section(28, 18.6, 5, 1.2) },
		{ 17, section(35, 21, 6, 1.6) },
		{ 23, section(32, 18.6, 6, 0.8) },
		{ 26.6, section(18, 13, 5) },
	}, Metal.WHITE, { soft = 14 })
	Metal.seam(out, up, 21.6, 0.5)
	Metal.seam(out, across, -13.4, 0.5)
	Metal.seam(out, across, 13.4, 0.5)
	Metal.band(out, up, 7.2, 9.4, Metal.TEAL)
	Metal.lit(out)
	local more = Shape.new()
	more:Add(
		Metal.lit(
			Metal.loft(
				Shape,
				{ { -3, section(13, 10.6, 3) }, { 0.6, section(15.4, 12.4, 3) }, { 5, section(14, 12, 3) } },
				Metal.DARK
			),
			{ deep = 0.5 }
		)
	)
	more:Add(Metal.lit(Metal.loft(Shape, {
		{ 24, section(21, 17, 5, 1) },
		{ 28, section(17, 14, 4, 0.6) },
		{ 28.6, section(14, 11, 3) },
	}, Metal.TEAL)))
	for side = -1, 1, 2 do
		more:Add(Metal.lit(Shape.ball(9.6, 3):Paint(Metal.DARK), { deep = 0.5 }), side * 17.6, 19.4, 0)
		-- Vents that breathe, three in a row.
		for k = 0, 2 do
			local x, y = side * (12.4 - k * 0.3), 22 - k * 2
			local z, nx, ny, nz = out:Front(x, y)
			local vent = Shape.box(Vector3.new(4.6, 1.2, 1.6), { round = 0.35, colour = Metal.GOLD })
			vent:Turn(-math.deg(math.asin(ny or 0)), 0, 0):Turn(0, math.deg(math.atan2(nx or 0, nz or 1)), 0)
			more:Add(Metal.lit(vent, { deep = 0.4 }), x, y, (z or 9) + 0.2)
		end
		-- Two bottles on his back.
		more:Add(Metal.lit(rod(Shape, 8, 17, Metal.GREY, 12), { deep = 0.55 }), side * 6.4, 14, -12.6)
		more:Add(
			Metal.lit(
				Shape.lathe(
					{ { 2.2, 0 }, { 4.4, -5, true }, { 3.6, -5 }, { 1.6, 0 } },
					{ sides = 12, colour = Metal.DARK, open = true }
				):Outward(),
				{ deep = 0.4 }
			),
			side * 6.4,
			5.8,
			-12.6
		)
	end
	-- The cockpit: a round window without glass, so that he can wave.
	local rim = {}
	for i = 0, 23 do
		local a = i / 24 * 2 * math.pi
		rim[i + 1] = { math.cos(a) * 7.9, 13.6 + math.sin(a) * 7.9, 12.8 }
	end
	more:Add(
		Metal.lit(
			Shape.lathe(
				{ { 8.4, 0 }, { 8.6, 4.6, true }, { 7.2, 4.6, true }, { 6.8, 1.6, true }, { 0, 1 } },
				{ sides = 24, colour = 0x1A2458, open = true }
			):Turn(90, 0, 0),
			{ deep = 0.3 }
		),
		0,
		13.6,
		8.2
	)
	more:Add(
		Metal.lit(
			Shape.tube(rim, 1.3, { sides = 8, closed = true, smooth = 1, colour = Metal.CORAL }),
			{ deep = 0.5 }
		)
	)
	for i = 0, 5 do
		local a = (i + 0.5) / 6 * 2 * math.pi
		more:Add(
			Metal.lit(Shape.ball(1.5, 2):Paint(Metal.GOLD), { deep = 0.35 }),
			math.cos(a) * 7.9,
			13.6 + math.sin(a) * 7.9,
			14
		)
	end
	return Metal.with(make, out, more)
end

local function hips(make)
	local Shape = make.Shape
	local out = Metal.loft(Shape, {
		{ -7, section(10, 9, 3) },
		{ -3, section(17, 12, 3) },
		{ 3.4, section(16, 12, 3) },
		{ 5, section(12, 10, 3) },
	}, Metal.DARK)
	Metal.lit(out, { deep = 0.5 })
	local more = Shape.new()
	for side = -1, 1, 2 do
		-- Plates that hang from his belt.
		local front = Shape.slab(
			{ { 1.6, 3.6 }, { 9.4, 3.6 }, { 10.4, -6 }, { 7.4, -9 }, { 2.6, -7.4 } },
			2,
			{ round = 0.6, steps = 1, colour = Metal.WHITE, soft = 16 }
		)
		Metal.band(front, up, -5.6, -4.2, Metal.TEAL)
		Metal.lit(front)
		if side < 0 then
			front:Mirror("x")
		end
		more:Add(front:Turn(-12, side * 8, 0), 0, 0, 7.4)
		more:Add(
			fin(
				Shape,
				{ { -7, 3.6 }, { 7, 3.6 }, { 8.4, -8 }, { 5, -11 }, { -5, -11 }, { -8.4, -8 } },
				2,
				Metal.WHITE
			),
			side * 11.6,
			0,
			0
		)
		more:Add(
			fin(Shape, { { -3, 1 }, { 3, 1 }, { 3.6, -6.6 }, { -3.6, -6.6 } }, 1, Metal.TEAL, 0.3),
			side * 12.7,
			0,
			0
		)
	end
	more:Add(Metal.lit(Metal.loft(Shape, {
		{ -10, section(3.6, 3, 0.8), 0, 8.4 },
		{ -2, section(5.6, 4, 1.2, 1), 0, 8 },
		{ 4.4, section(6.4, 4, 1.2, 0.6), 0, 7 },
	}, Metal.CORAL)))
	return Metal.with(make, out, more)
end

-- ─── Arms ───────────────────────────────────────────────────────────────────────────

local function shoulder(make)
	local Shape = make.Shape
	local out = Metal.loft(Shape, {
		{ -8.6, section(11, 15, 3), 8.4 },
		{ -2, section(16, 21, 5), 7.6 },
		{ 5, section(16.4, 21, 6), 6.2 },
		{ 9.4, section(9, 13, 4), 4 },
	}, Metal.WHITE, { soft = 14 })
	Metal.band(out, up, -9, -5.6, Metal.CORAL)
	Metal.seam(out, function(_, _, z)
		return z
	end, 0, 0.5)
	Metal.lit(out)
	local more = Shape.new()
	-- His sign: an egg.
	local egg = Shape.Outline.smooth(
		{ { 0, 4.6 }, { 2.6, 1.8 }, { 3.2, -1.4 }, { 0, -4 }, { -3.2, -1.4 }, { -2.6, 1.8 } },
		2
	)
	more:Add(
		Metal.lit(
			Shape.slab(egg, 1.4, { round = 0.4, steps = 1, colour = Metal.GOLD }):Turn(0, 90, 0):Turn(0, 0, 5),
			{ deep = 0.5 }
		),
		14.8,
		1.4,
		0
	)
	-- A second plate that stands out over the first one.
	more:Add(
		fin(
			Shape,
			{ { -9, 7 }, { 9, 7 }, { 11.4, 11.6 }, { 6, 14.6 }, { -6, 14.6 }, { -11.4, 11.6 } },
			2.2,
			Metal.TEAL
		):Turn(0, 0, -34),
		8,
		2.6,
		0
	)
	return Metal.with(make, out, more)
end

local function arm(make)
	local Shape = make.Shape
	local out = Metal.lit(rod(Shape, 6, 15, Metal.DARK, 12), { deep = 0.5 }):Move(0, -6.4, 0)
	out:Add(
		Metal.lit(
			Metal.loft(
				Shape,
				{ { -11, section(8, 8, 2) }, { -9, section(9.4, 9.4, 2.4) }, { -3, section(9.4, 9.4, 2.4) } },
				Metal.WHITE
			)
		)
	)
	out:Add(Metal.lit(rod(Shape, 6.4, 8.6, Metal.GOLD, 12):Turn(0, 0, 90), { deep = 0.5 }), 0, -14, 0)
	return Metal.with(make, out)
end

local function forearm(make)
	local Shape = make.Shape
	local out = Metal.loft(Shape, {
		{ -19.4, section(9, 9.6, 2.4) },
		{ -18, section(13, 14, 3.4) },
		{ -7, section(14.6, 15.6, 4) },
		{ -1, section(12.6, 13.4, 4) },
		{ 2.4, section(8, 9, 2.4) },
	}, Metal.WHITE, { soft = 14 })
	Metal.band(out, up, -17, -14.4, Metal.TEAL)
	Metal.seam(out, up, -5.4, 0.5)
	Metal.lit(out)
	local more = Shape.new()
	for side = -1, 1, 2 do
		-- Blades like the feathers of a wing that is folded.
		for k = 0, 2 do
			more:Add(fin(Shape, {
				{ side * 6, -15 + k * 4 },
				{ side * 7, -10 + k * 4 },
				{ side * 13.4, -1 + k * 3.4 },
				{ side * 11, -7 + k * 3.8 },
			}, 2.6 - k * 0.6, if k == 1 then Metal.CORAL else Metal.WHITE, 0.5))
		end
	end
	more:Add(Metal.lit(rod(Shape, 8, 3, Metal.DARK, 12), { deep = 0.5 }), 0, -20, 0)
	return Metal.with(make, out, more)
end

-- A fist, knuckles down (-y), the fingers curled over the front, the thumb on +x. For the other hand it is mirrored.
local function fist(left: boolean)
	return function(make)
		local Shape = make.Shape
		local out = Metal.loft(Shape, {
			{ -10.4, section(12.4, 7, 2), 0, -1.6 },
			{ -8.6, section(13.4, 8.6, 2.4), 0, -1.4 },
			{ -2.4, section(11.6, 9, 2.6), 0, -0.6 },
			{ 0, section(8, 7.4, 2) },
		}, Metal.WHITE, { soft = 14 })
		Metal.lit(out)
		local more = Shape.new()
		more:Add(
			Metal.lit(
				Shape.slab(
					Metal.round({ { -5, -8.6 }, { 5, -8.6 }, { 4, -2.6 }, { -4, -2.6 } }, 1, 1),
					1,
					{ round = 0.3, steps = 1, colour = Metal.TEAL }
				),
				{ deep = 0.5 }
			),
			0,
			0,
			-6
		)
		for i = 0, 3 do
			local x = -4.8 + i * 3.2
			-- From the knuckle forward, then up before the palm.
			more:Add(
				Metal.lit(
					Metal.loft(
						Shape,
						{ { 0, section(2.9, 4.4, 0.8) }, { 7, section(2.8, 4.2, 0.8) } },
						Metal.GREY
					)
						:Turn(90, 0, 0)
				),
				x,
				-9.7,
				-1
			)
			more:Add(
				Metal.lit(Metal.loft(Shape, {
					{ -11.4, section(2.8, 3.2, 0.8) },
					{ -10, section(2.9, 4, 0.8) },
					{ -4.6, section(2.6, 3.4, 0.8) },
				}, Metal.GREY)),
				x,
				0,
				6
			)
			more:Add(
				Metal.lit(Shape.ball(Vector3.new(3, 3, 3), 2):Paint(Metal.GOLD), { deep = 0.5 }),
				x,
				-11,
				-1.4
			)
		end
		more:Add(
			Metal.lit(Metal.loft(Shape, {
				{ 0, section(3.8, 3.4, 1) },
				{ 5, section(3.8, 3.4, 1) },
				{ 7.4, section(2.6, 2.6, 0.8) },
			}, Metal.GREY):Turn(0, 0, 74)),
			6.4,
			-6,
			8.4
		)
		out:Add(more)
		if left then
			out:Mirror("x")
		end
		return Metal.with(make, out)
	end
end

-- ─── Legs ───────────────────────────────────────────────────────────────────────────

local function thigh(make)
	local Shape = make.Shape
	local out = Metal.loft(Shape, {
		{ -17, section(8.4, 9, 2.4) },
		{ -13, section(11.6, 12.4, 3) },
		{ -4, section(12.6, 13.4, 4) },
		{ 2.4, section(8, 9, 3) },
	}, Metal.WHITE)
	Metal.seam(out, up, -8, 0.5)
	Metal.lit(out)
	out:Add(Metal.lit(Shape.ball(9, 3):Paint(Metal.DARK), { deep = 0.5 }))
	out:Add(Metal.lit(rod(Shape, 7.4, 11, Metal.DARK, 12):Turn(0, 0, 90), { deep = 0.5 }), 0, -19, 0)
	return Metal.with(make, out)
end

local function shin(make)
	local Shape = make.Shape
	local out = Metal.loft(Shape, {
		{ -25, section(13, 14, 4) },
		{ -22, section(18.6, 20, 5, 1.6) },
		{ -13, section(17.4, 18.4, 5, 2) },
		{ -3, section(12.6, 13.6, 4, 1.4) },
		{ 1.6, section(8, 9, 3) },
	}, Metal.WHITE, { soft = 14 })
	Metal.band(out, up, -21.6, -18.6, Metal.TEAL)
	Metal.seam(out, up, -10.4, 0.5)
	Metal.lit(out)
	local more = Shape.new()
	more:Add(Metal.lit(Metal.loft(Shape, {
		{ -7.4, section(4, 3, 1), 0, 8 },
		{ -1, section(9, 5, 1.6, 1.6), 0, 6.4 },
		{ 5.4, section(6, 4, 1.4, 0.8), 0, 6 },
	}, Metal.CORAL)))
	for side = -1, 1, 2 do
		for k = 0, 1 do
			more:Add(
				fin(
					Shape,
					{ { -5, -16 + k * 4 }, { 4, -16 + k * 4 }, { 4, -13.6 + k * 4 }, { -5, -13.6 + k * 4 } },
					1.2,
					Metal.DARK,
					0.3
				),
				side * (8.6 - k * 0.4),
				0,
				0
			)
		end
	end
	return Metal.with(make, out, more)
end

-- Three toes before, one behind: of course.
local function foot(make)
	local Shape = make.Shape
	local out = Metal.lit(
		Metal.loft(
			Shape,
			{ { -4.4, section(12, 13, 3) }, { -1, section(9.4, 10, 3) }, { 2, section(7, 7, 2) } },
			Metal.DARK
		),
		{ deep = 0.5 }
	)
	local more = Shape.new()
	for i, p in { { -26, 1 }, { 0, 1.12 }, { 26, 1 }, { 180, 0.7 } } do
		local toe = Metal.loft(Shape, {
			{ 0, section(6, 5.4, 1.6) },
			{ 9, section(6.8, 5.8, 1.8), 0, 0.2 },
			{ 13.4, section(5.4, 4.4, 1.4), 0, 0.8 },
			{ 17, section(1.4, 1.4, 0.4), 0, 2 },
		}, Metal.GOLD, { soft = 14 })
		Metal.seam(toe, up, 6, 0.5)
		Metal.band(toe, up, 13.4, 18, Metal.WHITE)
		Metal.lit(toe:Turn(90, 0, 0), { deep = 0.5 })
		more:Add(toe:Scale(p[2], 1, p[2]):Turn(0, p[1], 0), 0, -4.4, if i == 4 then -2 else 2)
	end
	return Metal.with(make, out, more)
end

-- ─── Feathers and fire ──────────────────────────────────────────────────────────────

local function blade(Shape: Any, long: number, wide: number, colour: any, tip: any): Any
	local out = Shape.slab(
		{
			{ 0, -wide * 0.3 },
			{ long * 0.72, -wide * 0.5 },
			{ long, 0 },
			{ long * 0.8, wide * 0.5 },
			{ 0, wide * 0.36 },
		},
		1.8,
		{
			round = 0.6,
			steps = 1,
			colour = colour,
			soft = 16,
		}
	)
	Metal.band(out, across, long * 0.66, long + 1, tip)
	Metal.seam(out, across, long * 0.3, 0.5)
	return Metal.lit(out)
end

local function wing(make)
	local Shape = make.Shape
	local out = Metal.lit(rod(Shape, 9, 5, Metal.DARK, 14):Turn(90, 0, 0), { deep = 0.5 })
	for k, p in { { 58, 40, 9 }, { 34, 36, 9 }, { 10, 30, 8 }, { -14, 23, 7 } } do
		out:Add(
			blade(
				Shape,
				p[2],
				p[3],
				if k % 2 == 1 then Metal.WHITE else Metal.TEAL,
				if k % 2 == 1 then Metal.CORAL else Metal.WHITE
			):Turn(0, 0, p[1]),
			0,
			0,
			(k - 2.5) * 0.9
		)
	end
	out:Add(Metal.lit(rod(Shape, 5.4, 6.4, Metal.GOLD, 12):Turn(90, 0, 0), { deep = 0.5 }))
	return Metal.with(make, out)
end

local function tail(make)
	local Shape = make.Shape
	local out = Metal.lit(
		Metal.loft(Shape, { { -4, section(9, 6, 2) }, { 4, section(11, 7, 2) } }, Metal.DARK),
		{ deep = 0.5 }
	)
	for i, p in
		{
			{ 0, 1, Metal.CORAL },
			{ -17, 0.92, Metal.TEAL },
			{ 17, 0.92, Metal.TEAL },
			{ -33, 0.78, Metal.GOLD },
			{ 33, 0.78, Metal.GOLD },
		}
	do
		-- Feathers of a rooster: up, back, and over.
		local line = Shape.Outline.smooth({
			{ 0, 1 },
			{ -7, 12 },
			{ -9, 24 },
			{ -16, 33 },
			{ -27, 33 },
			{ -33, 25 },
			{ -24, 27 },
			{ -17.6, 22 },
			{ -15, 10 },
			{ -8, -2 },
		}, 2)
		out:Add(fin(Shape, line, 2.4, p[3], 0.7):Scale(1, p[2], p[2]):Turn(0, 0, p[1]), 0, 0, -1 - i * 0.2)
	end
	return Metal.with(make, out)
end

-- Fire, 22 long, down. Two cones, the inner one white.
local function jet(make)
	local Shape = make.Shape
	local out = Shape.new()
	for k, p in { { 1, 0xFF8A2E }, { 0.62, 0xFFF2C0 } } do
		out:Add(
			Shape.lathe({
				{ 0, -22 * p[1] },
				{ 2.2 * p[1], -13 * p[1] },
				{ 3.2 * p[1], -5 * p[1] },
				{ 2.6 * p[1], 0 },
				{ 0, 0.4 * k },
			}, { sides = 12, smooth = 1, colour = p[2] }),
			0,
			0,
			if k == 2 then 1.6 else 0
		)
	end
	return { make.Craft.piece(out:Calm(1), "Neon", { light = true }) }
end

return {
	["mecha/robot_head"] = { landmark = true, make = head },
	["mecha/robot_jaw"] = jaw,
	["mecha/robot_awake"] = eyes("awake"),
	["mecha/robot_happy"] = eyes("happy"),
	["mecha/robot_low"] = eyes("low"),
	["mecha/robot_chest"] = { landmark = true, make = chest },
	["mecha/robot_hips"] = hips,
	["mecha/robot_shoulder"] = shoulder,
	["mecha/robot_arm"] = arm,
	["mecha/robot_forearm"] = forearm,
	["mecha/robot_fist"] = fist(false),
	["mecha/robot_fist_left"] = fist(true),
	["mecha/robot_thigh"] = thigh,
	["mecha/robot_shin"] = shin,
	["mecha/robot_foot"] = foot,
	["mecha/robot_wing"] = wing,
	["mecha/robot_tail"] = tail,
	["mecha/robot_jet"] = jet,
}
