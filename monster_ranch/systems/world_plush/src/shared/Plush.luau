--[[
	Plush: what many things of Plush Hills have in common: button eyes, sewn mouths, felt, pompoms, threads, cushions.
	A helper of the recipes in Kit/, no recipe itself. `Shape` comes from `make`. Flat things face +z.
]]

type Any = any

local Plush = {}

Plush.PINK = 0xF59BBB
Plush.MINT = 0xA5D6A0
Plush.BUTTER = 0xFBD46D
Plush.LILAC = 0xB39DE6
Plush.CREAM = 0xFFF3E0
Plush.BERRY = 0xD9477F
Plush.SKY = 0x86C5EA
Plush.CORAL = 0xFF8C74
Plush.INK = 0x3E2A50
Plush.RED = 0xE23F56
Plush.NIGHT = 0x3F3D86
Plush.BROWN = 0xB98258
Plush.WHITE = 0xFFFCF4

-- A round thing pressed onto a wall: width, height, how far it stands out.
function Plush.dome(Shape: Any, width: number, height: number, deep: number, colour: any, sides: number?): Any
	return Shape.lathe(
		{ { 0, 1 }, { 0.66, 0.84 }, { 1, 0 } },
		{ sides = sides or 9, colour = colour, open = true, soft = 180 }
	)
		:Turn(90, 0, 0)
		:Scale(width / 2, height / 2, deep)
		:Minor()
		:Calm(0.35)
end

-- A stuffed limb with round ends. r = radius, a number or function(share).
function Plush.limb(Shape: Any, points: any, r: any, colour: any, sides: number?): Any
	return Shape.tube(points, r, { sides = sides or 6, smooth = 2, colour = colour, soft = 180 })
end

-- A thread, thin and without a fuss.
function Plush.thread(Shape: Any, points: any, thick: number, colour: any?, smooth: number?): Any
	return Shape.tube(
		points,
		thick,
		{ sides = 4, smooth = smooth or 1, colour = colour or Plush.RED, soft = 180 }
	)
		:Minor()
		:Calm(0.5)
end

-- A cushion: square 2 is a ball, 4 nearly a box. detail 3 = 180 triangles.
function Plush.cushion(
	Shape: Any,
	x: number,
	y: number,
	z: number,
	colour: any,
	square: number?,
	detail: number?
): Any
	return Shape.ball(Vector3.new(x, y, z), detail or 3, square or 3):Paint(colour):Soft(180)
end

-- A button of `size`, four holes, a cross of thread. thread = false leaves the cross out.
function Plush.button(Shape: Any, size: number, colour: any, thread: any?): Any
	local out = Shape.lathe({
		{ 0, 0.1 },
		{ 0.34, 0.1 },
		{ 0.4, 0.17 },
		{ 0.5, 0.12 },
		{ 0.5, 0 },
	}, { sides = 12, colour = colour, open = true })
		:Turn(90, 0, 0)
		:Scale(size)
	for i = 0, 3 do
		local a = (i + 0.5) * math.pi / 2
		out:Add(
			Plush.dome(Shape, size * 0.13, size * 0.13, size * 0.02, Plush.INK, 6),
			math.cos(a) * size * 0.16,
			math.sin(a) * size * 0.16,
			size * 0.1
		)
	end
	if thread ~= false then
		for _, a in { 45, -45 } do
			out:Add(
				Shape.box(
					Vector3.new(size * 0.34, size * 0.06, size * 0.05),
					{ colour = thread or Plush.CREAM }
				)
					:Turn(0, 0, a),
				0,
				0,
				size * 0.13
			)
		end
	end
	return out
end

-- An eye: a dark button on a round of felt, with the lamp in it. look moves the dark one, sleep = a sewn line with lashes.
function Plush.eye(Shape: Any, size: number, options: any?): Any
	local o = options or {}
	if o.sleep then
		local out = Plush.thread(
			Shape,
			{ { -size * 0.5, size * 0.1, 0 }, { 0, -size * 0.2, size * 0.06 }, { size * 0.5, size * 0.1, 0 } },
			size * 0.075,
			Plush.INK,
			2
		)
		for i = -1, 1 do
			out:Add(
				Plush.thread(
					Shape,
					{ { 0, 0, 0 }, { i * size * 0.13, -size * 0.24, size * 0.03 } },
					size * 0.055,
					Plush.INK
				),
				i * size * 0.3,
				-size * 0.14 + math.abs(i) * size * 0.08,
				size * 0.03
			)
		end
		return out
	end
	local look = o.look or { 0, 0 }
	local out = Plush.dome(Shape, size, size, size * 0.14, o.white or Plush.WHITE, o.sides or 10)
	local pupil = size * (o.pupil or 0.62)
	local x, y = look[1] * size * 0.13, look[2] * size * 0.13
	out:Add(
		Plush.dome(Shape, pupil * 1.26, pupil * 1.26, size * 0.2, o.iris or 0x5B7BE0, 10),
		x,
		y,
		size * 0.07
	)
	out:Add(Plush.dome(Shape, pupil, pupil, size * 0.2, Plush.INK, 9), x, y, size * 0.13)
	for _, lamp in { { -0.2, 0.22, 0.36 }, { 0.2, -0.2, 0.17 } } do
		out:Add(
			Plush.dome(Shape, pupil * lamp[3], pupil * lamp[3], size * 0.06, 0xFFFFFF, 5),
			x + pupil * lamp[1],
			y + pupil * lamp[2],
			size * 0.29
		)
	end
	return out
end

-- An open mouth of felt with a tongue, its upper edge at y = 0.
function Plush.mouth(Shape: Any, width: number, tall: number, options: any?): Any
	local o = options or {}
	local line = {}
	for i = 0, 11 do
		local a = i / 12 * 2 * math.pi
		local s = math.sin(a)
		line[i + 1] = {
			math.cos(a) * width / 2,
			if o.round then s * tall / 2 - tall * 0.4 else (if s > 0 then s * tall * 0.1 else s * tall),
		}
	end
	local out = Shape.slab(line, width * 0.06, { colour = o.deep or 0x7A2348 })
	if o.tongue ~= false then
		out:Add(
			Plush.dome(Shape, width * 0.52, tall * 0.5, width * 0.05, Plush.CORAL, 8),
			0,
			-tall * 0.66,
			width * 0.03
		)
	end
	return out:Minor():Calm(0.4)
end

-- Puts a flat thing on the front of a body, turned with its skin there.
function Plush.on(body: Any, thing: Any, x: number, y: number, into: Any, lift: number?): Any
	local z, nx, ny, nz = body:Front(x, y)
	if z then
		local up = lift or 0
		into:Add(
			thing:Turn(-math.deg(math.asin(math.clamp(ny, -1, 1))), math.deg(math.atan2(nx, nz)), 0),
			x + nx * up,
			y + ny * up,
			z + nz * up
		)
	end
	return into
end

--[[
	A whole face on the front of a body, a shape of its own that no seam goes over.
	  size     of one eye          apart   of the eyes from the middle (0.8 of size)     look, sleep, pupil   as in Plush.eye
	  mouth    "smile" "cat" "laugh" "o" "x" "flat" or false        wide, drop   its width and how far below, in sizes
	  nose     colour, or nil      cheeks  colour, or false          brow     degrees, positive = angry
]]
function Plush.face(Shape: Any, body: Any, x: number, y: number, size: number, options: any?): Any
	local o = options or {}
	local out = Shape.new()
	local apart, up = size * (o.apart or 0.8), o.lift or 0
	for _, side in { -1, 1 } do
		local look = o.look or { 0, 0 }
		Plush.on(
			body,
			Plush.eye(Shape, size, {
				look = { look[1] - side * 0.2, look[2] },
				sleep = o.sleep,
				pupil = o.pupil,
				white = o.white,
				sides = o.sides,
			}),
			x + side * apart,
			y,
			out,
			up
		)
		if o.brow then
			Plush.on(
				body,
				Plush.limb(Shape, { { -size * 0.45, 0, 0 }, { size * 0.45, 0, 0 } }, size * 0.1, Plush.INK, 4)
					:Minor()
					:Turn(0, 0, side * o.brow),
				x + side * apart,
				y + size * 0.75,
				out,
				up + size * 0.08
			)
		end
		if o.cheeks ~= false then
			Plush.on(
				body,
				Plush.dome(Shape, size * 0.75, size * 0.55, size * 0.1, o.cheeks or Plush.CORAL, 8),
				x + side * (apart + size * 0.5),
				y - size * 0.8,
				out,
				up
			)
		end
	end
	local mouth, wide = o.mouth or "smile", size * (o.wide or 0.9)
	local my, r = y - size * (o.drop or 0.8), size * 0.075
	local lines = {
		smile = { { { -0.5, 0 }, { 0, -0.3 }, { 0.5, 0 } } },
		cat = { { { -0.5, 0 }, { -0.25, -0.24 }, { 0, 0 } }, { { 0, 0 }, { 0.25, -0.24 }, { 0.5, 0 } } },
		x = { { { -0.3, 0.3 }, { 0.3, -0.3 } }, { { -0.3, -0.3 }, { 0.3, 0.3 } } },
		flat = { { { -0.4, 0.04 }, { 0.4, -0.04 } } },
	}
	if mouth and lines[mouth] then
		local sewn = Shape.new()
		for _, line in lines[mouth] do
			local points = {}
			for i, p in line do
				points[i] = { p[1] * wide, p[2] * wide, 0 }
			end
			sewn:Add(Plush.thread(Shape, points, r, Plush.INK, if #points > 2 then 2 else 1))
		end
		Plush.on(body, sewn, x, my, out, up)
	elseif mouth == "laugh" then
		Plush.on(body, Plush.mouth(Shape, wide, wide * 0.75), x, my, out, up + r)
	elseif mouth == "o" then
		Plush.on(
			body,
			Plush.mouth(Shape, wide * 0.5, wide * 0.6, { round = true, tongue = false }),
			x,
			my,
			out,
			up + r
		)
	end
	if o.nose then
		Plush.on(
			body,
			Plush.dome(Shape, size * 0.62, size * 0.44, size * 0.3, o.nose, 8),
			x,
			my + size * 0.24,
			out,
			up
		)
	end
	return out:Minor()
end

-- A face as a recipe of its own, at the place of its body: one body, several moods. fn(Shape) -> body. In the plain version
-- two dark balls are left of it.
function Plush.mask(fn: (any) -> any, x: number, y: number, size: number, options: any): any
	return function(make)
		local Shape = make.Shape
		local body = fn(Shape)
		local eyes = Shape.new()
		for _, side in { -1, 1 } do
			local a = x + side * size * (options.apart or 0.8)
			local z = body:Front(a, y)
			eyes:Add(Shape.ball(size * 0.4, 1):Paint(Plush.INK), a, y, (z or 0) - size * 0.16)
		end
		return Plush.plain(make, eyes, Plush.face(Shape, body, x, y, size, options))
	end
end

-- A face asleep, sewn onto the front of `head` with thick thread and laid into `into`: two arcs with lashes, a nose, a mouth like a
-- small w, two round cheeks. x, y = the middle between the eyes; size = how wide one eye is; apart = of an eye from the middle.
-- happy = the arcs the other way up, without lashes: somebody who laughs.
function Plush.asleep(Shape: Any, head: Any, into: Any, o: any): Any
	local k = o.size / 18
	local x, y = o.x or 0, o.y
	local apart = o.apart or 15 * k
	for _, side in { -1, 1 } do
		local eye
		if o.happy then
			eye = Shape.tube({
				{ -8 * k, -3 * k, 0 },
				{ -4.4 * k, 2 * k, 0 },
				{ 0, 4 * k, 0 },
				{ 4.4 * k, 2 * k, 0 },
				{ 8 * k, -3 * k, 0 },
			}, 1.6 * k, { sides = 6, smooth = 1, cap = "round", colour = Plush.INK, soft = 180 })
		else
			eye = Shape.tube({
				{ -9 * k, 3 * k, 0 },
				{ -5 * k, -1.4 * k, 0 },
				{ 0, -3 * k, 0 },
				{ 5 * k, -1.4 * k, 0 },
				{ 9 * k, 3 * k, 0 },
			}, 1.35 * k, { sides = 6, smooth = 1, cap = "round", colour = Plush.INK, soft = 180 })
			for i = -1, 1 do
				eye:Add(
					Shape.tube(
						{ { i * 5 * k, -2.4 * k, 0 }, { i * 8 * k, (-7 + math.abs(i) * 1.6) * k, 0.6 * k } },
						0.95 * k,
						{ sides = 5, colour = Plush.INK, soft = 180 }
					)
				)
			end
		end
		Plush.on(head, eye:Minor(), x + side * apart, y, into, 0.6 * k)
		if o.cheeks ~= false then
			Plush.on(
				head,
				Shape.ball(Vector3.new(12, 9, 4) * k, 2):Paint(o.cheeks or 0xF77F9E):Soft(180):Minor(),
				x + side * (apart + 5 * k),
				y - 12 * k,
				into
			)
		end
	end
	if o.nose then
		Plush.on(
			head,
			Shape.ball(Vector3.new(8, 5.4, 5) * k, 2):Paint(o.nose):Soft(180),
			x,
			y - 6 * k,
			into,
			0.6 * k
		)
	end
	if o.mouth ~= false then
		local line = {}
		for i = 0, 8 do
			local u = i / 4 - 1
			line[i + 1] = { u * 6 * k, (0.8 - 2.6 * math.abs(math.sin(u * math.pi))) * k, 0 }
		end
		Plush.on(
			head,
			Shape.tube(
				line,
				0.95 * k,
				{ sides = 5, smooth = 0, cap = "round", colour = o.mouth or 0x8E2C55, soft = 180 }
			):Minor(),
			x,
			y - 11.4 * k,
			into,
			0.5 * k
		)
	end
	return into
end

-- A pompom: a ball that was cut with blunt scissors.
function Plush.pompom(Shape: Any, size: number, colour: any, seed: number?, detail: number?): Any
	return Shape.ball(size, detail or 2):Paint(colour):Lumps(size * 0.07, size * 0.2, seed or 1)
end

-- A felt star, puffed, facing both ways.
function Plush.star(Shape: Any, r: number, colour: any, thick: number?): Any
	return Shape.slab(
		Shape.Outline.star(5, r, r * 0.56, 0.85),
		thick or r * 0.2,
		{ puff = r * 0.22, rings = 1, colour = colour }
	)
end

-- A stuffed toy as most things here are: few big stitches, one seam down the middle unless seams says otherwise.
function Plush.craft(make: Any, shape: Any, options: any?): Any
	local o = table.clone(options or {})
	if o.seams == nil then
		o.seams = {
			function(x)
				return x
			end,
		}
	end
	o.fine = o.fine or 0.6
	o.stitch = o.stitch or 0.085
	o.depth = o.depth or 0.03
	return make.Craft.plush(shape, o)
end

-- The same with a face (or anything else without seams) on top.
function Plush.done(make: Any, shape: Any, extra: Any?, options: any?): Any
	local pieces = Plush.craft(make, shape, options)
	if extra then
		pieces[1].shape:Add(extra)
	end
	return pieces
end

-- Sewn by nobody: the felt and stitches as they are, for things that would only suffer from a seam.
-- A giant is seen from far and still wears the near picture, which has no smaller copies: her pile is coarse, or it turns to grit.
function Plush.plain(make: Any, shape: Any, extra: Any?): Any
	local ax, ay, az, bx, by, bz = shape:Bounds()
	local unit = (bx - ax + by - ay + bz - az) / 3
	shape
		:Shade({
			top = 0.14,
			bottom = 0.05,
			hollow = 0.5,
			contact = 0.24,
			edge = 0.05,
			fall = 0.05,
			warm = 0.4,
		})
		:Calm(0.3)
	if extra then
		shape:Add(extra)
	end
	return { make.Craft.piece(shape, "Snow", { grain = if unit > 60 then 2.4 else nil }) }
end

return Plush
