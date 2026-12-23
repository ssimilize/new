--[[
	Clay: what many things of Clay Canyon have in common: eyes that are two pressed balls, mouths made with one thumb,
	rolls, coils, slabs. A helper of the recipes in Kit/, no recipe itself. `Shape` comes from `make`.
]]

type Any = any

local Clay = {}

Clay.RED = 0xD9694A
Clay.OCHRE = 0xE8A33D
Clay.CREAM = 0xF4E1C6
Clay.TEAL = 0x2F8F8B
Clay.BROWN = 0x9C4A38
Clay.INK = 0x4A2218
Clay.PINK = 0xF08C78
Clay.GREEN = 0x7FA650
Clay.WHITE = 0xFFF8EA

-- A ball pressed flat onto a wall, facing +z: width, height, how far it stands out.
function Clay.dome(Shape: Any, width: number, height: number, deep: number, colour: any, sides: number?): Any
	return Shape.lathe(
		{ { 0, 1 }, { 0.62, 0.82 }, { 1, 0 } },
		{ sides = sides or 9, colour = colour, open = true, soft = 180 }
	)
		:Turn(90, 0, 0)
		:Scale(width / 2, height / 2, deep)
		:Minor()
		:Calm(0.35)
end

-- A roll with round ends. r = radius, a number or function(share).
function Clay.roll(Shape: Any, points: any, r: any, colour: any, sides: number?): Any
	return Shape.tube(points, r, { sides = sides or 6, smooth = 2, colour = colour, soft = 180 })
end

-- Two eyes pressed on, facing +z. look = { x, y } from -1 to 1; sleep = two lines instead; wide = rounder with surprise.
function Clay.eye(Shape: Any, size: number, options: any?): Any
	local o = options or {}
	if o.sleep then
		return Clay.roll(Shape, {
			{ -size * 0.5, size * 0.12, 0 },
			{ 0, -size * 0.16, size * 0.08 },
			{ size * 0.5, size * 0.12, 0 },
		}, size * 0.1, Clay.INK, 4)
			:Minor()
			:Calm(0.6)
	end
	local look = o.look or { 0, 0 }
	-- What is large is seen closely: round, not cut.
	local many = if size > 5 then 2 else 1
	local out = Clay.dome(Shape, size, size * 1.1, size * 0.34, o.white or Clay.WHITE, (o.sides or 10) * many)
	local x, y = look[1] * size * 0.17, look[2] * size * 0.2
	local pupil = size * (o.pupil or 0.52)
	out:Add(
		Clay.dome(Shape, pupil, pupil * 1.1, size * 0.17, Clay.INK, (o.sides or 7) * many),
		x,
		y,
		size * 0.27
	)
	out:Add(
		Clay.dome(Shape, size * 0.17, size * 0.17, size * 0.08, 0xFFFFFF, 4 * many),
		x - pupil * 0.2,
		y + pupil * 0.24,
		size * 0.42
	)
	return out
end

-- An open mouth facing +z, its upper edge at y = 0: a hole made with the thumb, a rim, a tongue, teeth.
function Clay.mouth(Shape: Any, width: number, tall: number, options: any?): Any
	local o = options or {}
	local function bowl(w: number, h: number, colour: any): Any
		local out = Shape.new()
		local middle = out:Vertex(0, -h * 0.42, 0)
		for i = 0, 11 do
			local a = i / 12 * 2 * math.pi
			local s = math.sin(a)
			out:Vertex(
				math.cos(a) * w / 2,
				(if o.round then s * h / 2 else (if s > 0 then s * h * 0.12 else s * h))
					- (if o.round then h * 0.42 else 0),
				0
			)
		end
		for i = 1, 12 do
			out:Triangle(middle, middle + i, middle + i % 12 + 1, Shape.Colour.of(colour), -1, 0)
		end
		return out:Calm(0.8)
	end
	local out = bowl(width, tall, o.deep or 0x6E1F1C)
	-- The rim that the thumb pushed up.
	local points = {}
	for i = 0, 11 do
		local a = i / 12 * 2 * math.pi
		local s = math.sin(a)
		points[i + 1] = {
			math.cos(a) * width / 2,
			(if o.round then s * tall / 2 else (if s > 0 then s * tall * 0.12 else s * tall))
				- (if o.round then tall * 0.42 else 0),
			0,
		}
	end
	out:Add(
		Shape.tube(
			points,
			math.max(width * 0.045, tall * 0.05),
			{ closed = true, sides = 3, smooth = 1, colour = o.lip or Clay.BROWN, soft = 180 }
		)
	)
	if o.tongue ~= false then
		out:Add(
			Clay.dome(Shape, width * 0.5, tall * 0.5, width * 0.06, o.tongue or Clay.PINK, 8),
			0,
			-tall * 0.66,
			0.01
		)
	end
	if o.teeth then
		for _, x in if o.teeth == 1 then { 0.12 } else { -0.2, 0.17 } do
			out:Add(
				Shape.box(
					Vector3.new(width * 0.2, tall * 0.26, width * 0.08),
					{ round = width * 0.03, colour = Clay.WHITE }
				),
				x * width,
				-tall * 0.12,
				width * 0.05
			)
		end
	end
	return out:Minor()
end

-- A line pressed in with a fingernail, facing +z, through { x, y } points.
function Clay.line(Shape: Any, points: any, thick: number, colour: any?): Any
	local list = {}
	for i, p in points do
		list[i] = { p[1], p[2], p[3] or 0 }
	end
	return Shape.tube(list, thick, { sides = 4, smooth = 2, colour = colour or Clay.INK, soft = 180 })
		:Minor()
		:Calm(0.5)
end

-- Puts a flat thing on the front of a body, turned with its skin there.
function Clay.on(body: Any, thing: Any, x: number, y: number, into: Any, lift: number?): Any
	local z, nx, ny, nz = body:Front(x, y)
	if z then
		local turn = math.deg(math.atan2(nx, nz))
		local tilt = -math.deg(math.asin(math.clamp(ny, -1, 1)))
		local up = lift or 0
		into:Add(thing:Turn(tilt, turn, 0), x + nx * up, y + ny * up, z + nz * up)
	end
	return into
end

--[[
	A whole face on the front of a body, as a shape of its own (add it after the craft, so that no thumb goes over it).
	  size    how big one eye is             apart   of the eyes from the middle (0.62 of size)
	  look, sleep, pupil                     as in Clay.eye; one = { sleep = true } for the right eye alone
	  mouth   "smile" "grin" "laugh" "o" "grump" "wave" or false          wide, drop   its width and how far below, in sizes
	  brow    degrees: positive = angry      cheeks  colour, or false
]]
function Clay.face(Shape: Any, body: Any, x: number, y: number, size: number, options: any?): Any
	local o = options or {}
	local out = Shape.new()
	local apart = size * (o.apart or 0.66)
	local up = o.lift or 0
	for _, side in { -1, 1 } do
		local how = if side == 1 and o.one then o.one else o
		local look = how.look or { 0, 0 }
		Clay.on(
			body,
			Clay.eye(Shape, size, {
				look = { look[1] - side * 0.25, look[2] },
				sleep = how.sleep,
				pupil = how.pupil,
				white = o.white,
			}),
			x + side * apart,
			y,
			out,
			up
		)
		if o.brow then
			Clay.on(
				body,
				Clay.roll(
					Shape,
					{ { -size * 0.55, 0, 0 }, { size * 0.55, 0, 0 } },
					size * 0.13,
					o.hair or Clay.INK,
					5
				)
					:Minor()
					:Turn(0, 0, side * o.brow),
				x + side * apart,
				y + size * 0.8,
				out,
				up + size * 0.12
			)
		end
		if o.cheeks ~= false then
			Clay.on(
				body,
				Clay.dome(Shape, size * 0.62, size * 0.46, size * 0.12, o.cheeks or Clay.PINK, 8),
				x + side * (apart + size * 0.55),
				y - size * 0.72,
				out,
				up
			)
		end
	end
	local mouth, wide = o.mouth or "smile", size * (o.wide or 0.9)
	local my = y - size * (o.drop or 0.78)
	if mouth == "smile" then
		Clay.on(
			body,
			Clay.line(Shape, { { -wide / 2, 0 }, { 0, -wide * 0.3 }, { wide / 2, 0 } }, size * 0.09),
			x,
			my,
			out,
			up
		)
	elseif mouth == "grump" then
		Clay.on(
			body,
			Clay.line(
				Shape,
				{ { -wide / 2, -wide * 0.24 }, { 0, 0 }, { wide / 2, -wide * 0.24 } },
				size * 0.1
			),
			x,
			my,
			out,
			up
		)
	elseif mouth == "wave" then
		Clay.on(
			body,
			Clay.line(Shape, {
				{ -wide / 2, 0 },
				{ -wide * 0.25, wide * 0.14 },
				{ 0, -wide * 0.05 },
				{ wide * 0.25, wide * 0.14 },
				{ wide / 2, 0 },
			}, size * 0.09),
			x,
			my,
			out,
			up
		)
	elseif mouth == "grin" or mouth == "laugh" then
		Clay.on(
			body,
			Clay.mouth(
				Shape,
				wide,
				wide * (if mouth == "laugh" then 0.8 else 0.5),
				{ teeth = o.teeth, tongue = o.tongue }
			),
			x,
			my,
			out,
			up + size * 0.05
		)
	elseif mouth == "o" then
		Clay.on(
			body,
			Clay.mouth(Shape, wide * 0.6, wide * 0.75, { round = true, tongue = false }),
			x,
			my,
			out,
			up + size * 0.05
		)
	end
	return out:Minor()
end

-- One slab of clay, pressed flat by hand: its top at 0, r across the middle, `tall` down.
function Clay.slab(Shape: Any, r: number, tall: number, colour: any, seed: number, sides: number?): Any
	return Shape.lathe({
		{ 0, 0 },
		{ r * 0.86, 0 },
		{ r, -tall * 0.34 },
		{ r * 0.97, -tall * 0.72 },
		{ r * 0.82, -tall },
		{ 0, -tall },
	}, {
		sides = sides or 14,
		colour = colour,
		wave = function(a)
			return 1 + 0.07 * math.sin(a * 2 + seed * 1.7) + 0.04 * math.sin(a * 5 + seed)
		end,
	})
end

-- A roll wound up into a snail's house in the plane z = 0: outer radius r, `turns` around, thick at the outside.
function Clay.coil(Shape: Any, r: number, turns: number, thick: number, colour: any, options: any?): Any
	local o = options or {}
	local points, count = {}, math.ceil(turns * (o.steps or 9))
	for i = 0, count do
		local t = i / count
		local a = (o.from or -1.9) + t * turns * 2 * math.pi
		local far = (r - thick) * (1 - t) ^ 0.85
		points[i + 1] = { math.cos(a) * far * (o.side or 1), math.sin(a) * far, (o.rise or 0) * t }
	end
	return Shape.tube(points, function(t)
		return thick * (1 - 0.35 * t)
	end, { sides = o.sides or 6, smooth = 1, colour = colour, soft = 180 })
end

-- Points of a closed ring in the plane z = 0; bend(angle) -> radius, z.
function Clay.ring(count: number, bend: (number) -> (number, number?)): { { number } }
	local points = {}
	for i = 1, count do
		local a = (i - 1) / count * 2 * math.pi
		local r, z = bend(a)
		points[i] = { math.cos(a) * r, math.sin(a) * r, z or 0 }
	end
	return points
end

-- Clay as it comes out of the hand, for most things: few triangles, prints that are seen from afar.
function Clay.craft(make: Any, shape: Any, options: any?): Any
	local o = table.clone(options or {})
	o.streaks = o.streaks or 0
	o.dents = o.dents or 4
	o.print = o.print or 0.16
	o.fine = o.fine or 0.34
	return make.Craft.clay(shape, o)
end

-- The same with a face (or anything else that no thumb went over) on top.
function Clay.done(make: Any, shape: Any, extra: Any?, options: any?): Any
	local pieces = Clay.craft(make, shape, options)
	if extra then
		pieces[1].shape:Add(extra)
	end
	return pieces
end

-- A bird with a tie, wings at `turn` degrees: the only one here who is in a hurry.
function Clay.bird(make: Any, turn: number): Any
	local Shape = make.Shape
	local bird = Shape.ball(Vector3.new(4.4, 4.2, 6.4), 3):Paint(Clay.RED)
	bird:Add(Shape.ball(3.6, 2):Paint(Clay.RED), 0, 1.6, 3)
	bird:Add(
		Shape.lathe({ { 0, 2.2 }, { 0.5, 1.6 }, { 1, 0 }, { 0, 0 } }, { sides = 7, colour = Clay.OCHRE })
			:Turn(96, 0, 0),
		0,
		1.4,
		4.4
	)
	for _, side in { -1, 1 } do
		local wing =
			Shape.ball(Vector3.new(6.4, 0.9, 3.4), 2, 2.3):Paint(Clay.OCHRE):Move(3.2, 0, 0):Turn(0, 0, turn)
		bird:Add(if side == 1 then wing else wing:Mirror("x"), side * 1.6, 0.6, 0)
		bird:Add(
			Shape.ball(Vector3.new(1.5, 0.6, 3.4), 1):Paint(Clay.BROWN):Turn(0, side * 18, 0),
			side * 0.8,
			0.4,
			-3.8
		)
	end
	bird:Add(
		Shape.slab(
			{ { 0, 0.6 }, { -0.6, 0 }, { -0.8, -2.2 }, { 0, -3 }, { 0.8, -2.2 }, { 0.6, 0 } },
			0.5,
			{ colour = Clay.TEAL }
		):Turn(18, 0, 0),
		0,
		-0.4,
		3.7
	)
	local face = Shape.new()
	for _, side in { -1, 1 } do
		face:Add(Clay.eye(Shape, 1.4, { look = { 0, 0 }, pupil = 0.42 }), side * 0.85, 2.3, 4.3)
	end
	return Clay.done(make, bird, face, { unit = 6, dents = 2, print = 0.12, fine = 0.4 })
end

return Clay
