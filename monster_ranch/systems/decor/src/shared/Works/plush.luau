-- Decor of Plush Hills: stuffed, sewn, buttoned, patched. What each does: src/client/Acts/plush.luau.
-- Bodies go through the craft; faces, felt and stitches are put on afterwards: every stitch is where it is wanted.
local Bits = require(script.Parent.Parent.Bits)

local ROSE, SKY, MINT, CREAM, HONEY, PLUM = 0xFF8FBE, 0x6FC3FF, 0x8FE6B4, 0xFFF3DC, 0xFFC95A, 0xB58CF2
local BEAR, RED, LEAF, INK, WHITE = 0xE8A868, 0xF2505F, 0x5CC46E, 0x33233F, 0xFFFFFF
local FELT = 0xFFDDB0

local open, around, ring = Bits.open, Bits.around, Bits.ring

-- More than 2,500 triangles: the stars of the ranch.
local function star(make)
	return { landmark = true, make = make }
end

-- Light and shade for what is sewn on after the craft.
local function shade(make, shape)
	local Colour, light = make.Shape.Colour, make.Shape.LIGHT
	shape:Paint(function(_, _, _, nx, ny, nz, colour)
		local lit = nx * light[1] + ny * light[2] + nz * light[3]
		return Colour.light(
			Colour.dark(colour, 0.2 * math.clamp(0.25 - lit, 0, 1)),
			0.2 * math.clamp(lit - 0.5, 0, 1)
		)
	end)
	return shape:Calm(0.65):Minor()
end

-- The stuffed body, then `on`: the face and all that is sewn to it.
local function plush(make, shape, on, options)
	local o = options or {}
	local pieces =
		make.Craft.plush(shape, { unit = o.unit, seams = false, patch = false, button = false, fine = 9 })
	local body = pieces[1].shape
	body:Calm(o.calm or 0.67)
	if on then
		body:Add(on)
	end
	return pieces
end

local function limb(Shape, points, radius, colour, sides, smooth)
	return Shape.tube(
		points,
		radius,
		{ sides = sides or 8, smooth = smooth or 1, cap = "round", colour = colour, soft = 180 }
	)
end

-- A thread, thin and without a fuss.
local function thread(Shape, points, thick, colour, smooth)
	local list = {}
	for i, p in points do
		list[i] = { p[1], p[2], p[3] or 0 }
	end
	return Shape.tube(
		list,
		thick,
		{ sides = 4, smooth = smooth or 1, cap = "point", colour = colour or INK, soft = 180 }
	)
		:Minor()
		:Calm(0.8)
end

-- A round thing pressed onto a wall, facing +z.
local function dome(Shape, width, height, deep, colour, sides)
	return Shape.lathe(
		{ { 0, 1 }, { 0.72, 0.72 }, { 1, 0 } },
		{ sides = sides or 12, colour = colour, open = true, soft = 180 }
	)
		:Turn(90, 0, 0)
		:Scale(width / 2, height / 2, deep)
		:Calm(0.75)
		:Minor()
end

-- A cushion: a ball with corners.
local function cushion(Shape, w, h, d, colour, detail, square)
	return Shape.ball(Vector3.new(w, h, d), detail or 3, square or 3):Soft(180):Paint(colour)
end

-- The mouth of a cat, a bear, a mouse: two bows side by side.
local function cat(Shape, width, thick)
	local points = {}
	for i = 0, 12 do
		points[i + 1] = { (i / 12 - 0.5) * width, -0.24 * width * math.abs(math.sin(i / 6 * math.pi)) }
	end
	return thread(Shape, points, thick, INK, 0)
end

-- A button facing +z with four holes and a cross of thread.
local function button(Shape, size, colour, tone)
	local out = open(Shape, { { 0, 0.09 }, { 0.36, 0.09 }, { 0.42, 0.17 }, { 0.5, 0 } }, colour, 13, 0)
		:Turn(90, 0, 0)
		:Scale(size)
		:Soft(60)
	for _, turn in { 45, -45 } do
		out:Add(
			Shape.box(Vector3.new(size * 0.38, size * 0.08, size * 0.07), { colour = tone or CREAM })
				:Turn(0, 0, turn),
			0,
			0,
			size * 0.13
		)
	end
	return out:Calm(0.6):Minor()
end

-- An eye: a dark bead on a round of white felt. look; sleep, happy = a sewn bow; cross = a button instead; lash = -1 or 1.
local function eye(Shape, size, options)
	local o = options or {}
	if o.sleep or o.happy then
		local up = if o.happy then 1 else -1
		local points = {}
		for i = 0, 6 do
			local a = i / 6 * math.pi
			points[i + 1] = { -math.cos(a) * size * 0.5, up * math.sin(a) * size * 0.32 }
		end
		local out = thread(Shape, points, size * 0.085, INK, 1)
		if o.sleep then
			for i = -1, 1 do
				out:Add(thread(Shape, {
					{ i * size * 0.3, -size * (0.29 - 0.08 * math.abs(i)) },
					{ i * size * 0.44, -size * (0.52 - 0.12 * math.abs(i)) },
				}, size * 0.055, INK, 0))
			end
		end
		return out:Move(0, -up * size * 0.1, size * 0.05)
	end
	if o.cross then
		return button(Shape, size, INK)
	end
	local look = o.look or { 0, 0 }
	local x, y = look[1] * size * 0.12, look[2] * size * 0.13
	local out = dome(Shape, size, size * 1.12, size * 0.1, WHITE, 16)
	out:Add(dome(Shape, size * 0.74, size * 0.84, size * 0.2, INK, 14), x, y, size * 0.06)
	out:Add(
		Bits.disc(Shape, size * 0.46, size * 0.3, o.iris or 0x6B4FC0, 12),
		x,
		y - size * 0.18,
		size * 0.235
	)
	out:Add(
		Bits.disc(Shape, size * 0.25, size * 0.28, WHITE, 10),
		x - size * 0.13,
		y + size * 0.16,
		size * 0.25
	)
	out:Add(
		Bits.disc(Shape, size * 0.11, size * 0.12, WHITE, 7),
		x + size * 0.14,
		y - size * 0.12,
		size * 0.26
	)
	if o.lash then
		for k = 0, 1 do
			local a = math.rad(28 + 30 * k)
			local c, s = math.cos(a) * o.lash, math.sin(a)
			out:Add(thread(Shape, {
				{ c * size * 0.47, s * size * 0.54, size * 0.04 },
				{ c * size * 0.68, s * size * 0.74, size * 0.06 },
			}, size * 0.04, INK, 0))
		end
	end
	if o.lid then
		-- A lid of felt over the upper half: it does not think much of you.
		local lid = Shape.new()
		local middle = lid:Vertex(0, size * 0.1, size * 0.3)
		for i = 0, 10 do
			local a = i / 10 * math.pi
			lid:Vertex(
				math.cos(a) * size * 0.54,
				size * 0.08 + math.sin(a) * size * 0.52,
				size * (0.3 - 0.2 * math.sin(a))
			)
		end
		for i = 1, 10 do
			lid:Triangle(middle, middle + i, middle + i + 1, Shape.Colour.of(o.lid), -1, 0)
		end
		out:Add(lid:Calm(0.8))
		out:Add(
			thread(
				Shape,
				{ { -size * 0.54, size * 0.08, size * 0.3 }, { size * 0.54, size * 0.08, size * 0.3 } },
				size * 0.045,
				INK,
				0
			)
		)
	end
	return out
end

-- An open mouth of felt with a tongue, its upper edge at y = 0.
local function mouth(Shape, width, tall, options)
	local o = options or {}
	local points = {}
	for i = 0, 17 do
		local a = i / 18 * 2 * math.pi
		local c, s = math.cos(a), math.sin(a)
		points[i + 1] = {
			math.sign(c) * math.abs(c) ^ (if o.round then 1 else 0.8) * width / 2,
			if o.round then s * tall / 2 elseif s > 0 then s * tall * 0.1 else s * tall,
		}
	end
	local out = Shape.slab(points, width * 0.07, { colour = o.deep or 0x8A2447 })
	if o.tongue ~= false then
		out:Add(
			dome(Shape, width * 0.55, tall * 0.5, width * 0.06, 0xFF7F96, 12),
			0,
			-tall * 0.68,
			width * 0.035
		)
	end
	for _, x in o.teeth or {} do
		out:Add(
			dome(Shape, width * 0.2, tall * 0.36, width * 0.05, WHITE, 8),
			x * width,
			-tall * 0.12,
			width * 0.035
		)
	end
	return out:Calm(0.8):Minor()
end

--[[
	A whole face on the front of a body. size = one eye.
	  look, sleep, happy, cross, iris, lash (true), lid    as in eye; one = the same for the eye on the right (+x) alone
	  mood   smile, cat, laugh, o, flat, wobble            wide, drop: of the mouth in eyes
	  brow   degrees, positive = angry      cheeks  colour or false      apart  in eyes      nose  colour
]]
local function face(Shape, body, into, x, y, size, options)
	local o = options or {}
	local apart = size * (o.apart or 0.75)
	for _, side in { -1, 1 } do
		local how = if side == 1 and o.one then o.one else o
		local look = how.look or { 0, 0 }
		Bits.on(
			body,
			eye(Shape, size * (how.size or 1), {
				look = { look[1] - side * 0.2, look[2] },
				sleep = how.sleep,
				happy = how.happy,
				cross = how.cross,
				iris = how.iris,
				lid = how.lid,
				lash = if how.lash then side else nil,
			}),
			x + side * apart,
			y,
			into,
			size * 0.02,
			true
		)
		if o.brow then
			Bits.on(
				body,
				thread(
					Shape,
					{ { -size * 0.42, -size * 0.04 }, { 0, size * 0.05 }, { size * 0.42, -size * 0.04 } },
					size * 0.075,
					INK,
					1
				):Turn(0, 0, side * o.brow),
				x + side * apart,
				y + size * 0.84,
				into,
				size * 0.1,
				true
			)
		end
		if o.cheeks ~= false then
			Bits.on(
				body,
				dome(Shape, size * 0.66, size * 0.44, size * 0.07, o.cheeks or 0xFF7FA0, 14),
				x + side * (apart + size * 0.42),
				y - size * 0.72,
				into,
				0.01,
				true
			)
		end
	end
	local mood, w = o.mood or "smile", size * (o.wide or 0.9)
	local my, r = y - size * (o.drop or 0.72), size * 0.07
	if mood == "laugh" then
		Bits.on(body, mouth(Shape, w * 1.1, w * 0.8, { teeth = o.teeth }), x, my, into, size * 0.06, true)
	elseif mood == "o" then
		Bits.on(
			body,
			mouth(Shape, w * 0.55, w * 0.62, { round = true, tongue = false }),
			x,
			my - w * 0.2,
			into,
			size * 0.06,
			true
		)
	else
		if mood == "cat" then
			Bits.on(body, cat(Shape, w, r), x, my, into, r * 0.7)
		end
		local lines = {
			smile = { { -0.5, 0.02 }, { -0.28, -0.18 }, { 0, -0.25 }, { 0.28, -0.18 }, { 0.5, 0.02 } },
			flat = { { -0.4, -0.02 }, { 0, 0.02 }, { 0.4, -0.06 } },
			wobble = {
				{ -0.55, 0 },
				{ -0.33, 0.12 },
				{ -0.11, -0.08 },
				{ 0.11, 0.12 },
				{ 0.33, -0.08 },
				{ 0.55, 0.06 },
			},
		}
		local points = {}
		for i, p in lines[mood] or {} do
			points[i] = { p[1] * w, p[2] * w }
		end
		if #points > 0 then
			Bits.on(body, thread(Shape, points, r, INK, 1), x, my, into, r * 0.7)
		end
	end
	if o.nose then
		Bits.on(
			body,
			dome(Shape, size * 0.56, size * 0.4, size * 0.2, o.nose, 14),
			x,
			my + size * 0.28,
			into,
			0,
			true
		)
		Bits.on(
			body,
			Bits.disc(Shape, size * 0.17, size * 0.1, WHITE, 7),
			x - size * 0.09,
			my + size * 0.35,
			into,
			size * 0.2,
			true
		)
	end
	return into
end

-- A seam down the front of a body along { x, y } points: a dark line with stitches across it.
local function seam(make, body, into, points, options)
	local Shape = make.Shape
	local o = options or {}
	local long, gap, colour = o.long or 0.5, o.gap or 0.55, o.colour or CREAM
	local at, line, left = {}, {}, gap / 2
	for i = 2, #points do
		local a, b = points[i - 1], points[i]
		local dx, dy = b[1] - a[1], b[2] - a[2]
		local far = math.sqrt(dx * dx + dy * dy)
		for k = if i == 2 then 0 else 1, 4 do
			local x, y = a[1] + dx * k / 4, a[2] + dy * k / 4
			local z, nx, ny, nz = body:Front(x, y)
			if z then
				table.insert(line, { x + nx * 0.02, y + ny * 0.02, z + nz * 0.02 })
			end
		end
		while left < far do
			local x, y = a[1] + dx * left / far, a[2] + dy * left / far
			local z, nx, ny, nz = body:Front(x, y)
			if z then
				table.insert(at, { x, y, z, nx, ny, nz, dy / far, -dx / far })
			end
			left += gap
		end
		left -= far
	end
	if o.line ~= false and #line > 1 then
		into:Add(
			Shape.tube(line, long * 0.09, { sides = 3, smooth = 0, colour = o.dark or 0x8A5A70, soft = 180 })
				:Calm(0.8)
				:Minor()
		)
	end
	local one = Shape.box(Vector3.new(long, long * 0.2, long * 0.24), { colour = colour }):Calm(0.75):Minor()
	for i, p in at do
		local skew = 0.25 * math.sin(i * 2.4)
		make.Craft.Details.stand(into, one, p, 1, p[7] + p[8] * skew, p[8] - p[7] * skew, 0, 0.03)
	end
	return into
end

-- A patch of felt facing +z, sewn on by hand.
local function patch(Shape, w, h, colour, tone)
	local out = Shape.slab(Shape.Outline.smooth(Shape.Outline.rect(w, h), 1), 0.12, { colour = colour })
	local count = { math.max(2, math.floor(w / 0.42)), math.max(2, math.floor(h / 0.42)) }
	local one = Shape.box(Vector3.new(0.26, 0.07, 0.06), { colour = tone or CREAM })
	for _, side in { -1, 1 } do
		for i = 1, count[1] do
			out:Add(
				one:Clone():Turn(0, 0, 90 + 12 * math.sin(i * 3)),
				(i - 0.5) / count[1] * w * 0.84 - w * 0.42,
				side * h * 0.46,
				0.08
			)
		end
		for i = 1, count[2] do
			out:Add(
				one:Clone():Turn(0, 0, 12 * math.sin(i * 3)),
				side * w * 0.46,
				(i - 0.5) / count[2] * h * 0.84 - h * 0.42,
				0.08
			)
		end
	end
	return out:Calm(0.7):Minor()
end

-- A felt heart or star facing +z.
local function felt(Shape, kind, size, colour, thick)
	local outline = if kind == "heart"
		then {}
		else Shape.Outline.smooth(Shape.Outline.star(5, size * 0.55, size * 0.3), 1)
	if kind == "heart" then
		for i = 0, 17 do
			local a = i / 18 * 2 * math.pi
			outline[i + 1] = {
				size * 0.5 * math.sin(a) ^ 3,
				size
					* (
						0.4 * math.cos(a)
						- 0.155 * math.cos(2 * a)
						- 0.06 * math.cos(3 * a)
						- 0.03 * math.cos(4 * a)
					),
			}
		end
	end
	return Shape.slab(outline, thick or size * 0.16, { puff = size * 0.08, rings = 1, colour = colour })
		:Soft(100)
		:Calm(0.6)
		:Minor()
end

-- A bow of ribbon facing +z: two loops, a knot, two ends.
local function bow(Shape, width, colour)
	local out = Shape.new()
	local deep = Shape.Colour.dark(Shape.Colour.of(colour), 0.18)
	for _, side in { -1, 1 } do
		out:Add(
			Shape.ball(Vector3.new(width * 0.46, width * 0.4, width * 0.2), 2, 2.6)
				:Soft(180)
				:Paint(colour)
				:Turn(0, 0, side * 14),
			side * width * 0.27,
			width * 0.03,
			0
		)
		out:Add(
			Bits.disc(Shape, width * 0.2, width * 0.13, deep, 10):Turn(0, 0, side * 14),
			side * width * 0.27,
			width * 0.03,
			width * 0.105
		)
		out:Add(
			Shape.slab({
				{ 0, 0 },
				{ -width * 0.09, -width * 0.4 },
				{ 0, -width * 0.34 },
				{ width * 0.09, -width * 0.42 },
				{ width * 0.06, 0 },
			}, width * 0.05, { colour = deep }):Turn(0, 0, side * 24),
			side * width * 0.05,
			0,
			-width * 0.02
		)
	end
	return out:Add(Shape.ball(width * 0.2, 2, 2.6):Soft(180):Paint(colour), 0, 0, width * 0.05)
end

-- A tooth of a zipper: brass, square, its corners broken.
local function tooth(Shape)
	return Shape.lathe(
		{ { 0, 0.2 }, { 0.28, 0.2 }, { 0.37, 0.08 }, { 0.36, -0.2 } },
		{ sides = 4, colour = HONEY, soft = 20 }
	)
		:Turn(0, 45, 0)
		:Scale(1, 1, 0.8)
		:Minor()
end

-- A tuft of stuffing that wants out.
local function tuft(Shape, size)
	local out = Shape.new()
	for i, at in
		{ { 0, 0, 0.1, 1 }, { -0.35, 0.1, 0, 0.75 }, { 0.34, -0.06, 0, 0.8 }, { 0.05, 0.34, -0.02, 0.7 } }
	do
		out:Add(
			Shape.ball(size * 0.62 * at[4], 1):Soft(180):Paint(if i % 2 == 0 then 0xF1EEFF else WHITE),
			at[1] * size,
			at[2] * size,
			at[3] * size
		)
	end
	return out
end

-- Round ears of felt with a paler inside.
local function ears(Shape, body, on, x, y, z, size, colour, inner)
	for _, side in { -1, 1 } do
		body:Add(
			Shape.ball(Vector3.new(size, size, size * 0.6), if size > 1.5 then 3 else 2)
				:Soft(180)
				:Paint(colour),
			side * x,
			y,
			z
		)
		on:Add(
			dome(Shape, size * 0.62, size * 0.62, size * 0.1, inner, 14),
			side * x,
			y - size * 0.03,
			z + size * 0.26
		)
	end
end

-- Piping: a cord round a cushion, lying in the plane y = 0.
local function piping(Shape, w, d, thick, colour)
	local points = {}
	for i = 0, 17 do
		local a = (i + 0.5) / 18 * 2 * math.pi
		local c, s = math.cos(a), math.sin(a)
		points[i + 1] =
			{ math.sign(c) * math.abs(c) ^ 0.62 * w / 2, 0, math.sign(s) * math.abs(s) ^ 0.62 * d / 2 }
	end
	return Shape.tube(points, thick, { closed = true, smooth = 0, sides = 3, colour = colour, soft = 180 })
		:Calm(0.7)
		:Minor()
end

return {
	-- The bed that puts everybody to sleep, giants too. The bed is a bear, and he went first.
	["plush/decor_bed"] = star(function(make)
		local Shape = make.Shape
		local bed = Shape.box(
			Vector3.new(10, 1.9, 12),
			{ round = 0.75, steps = 1, cells = 1, bulge = 0.2, colour = SKY }
		):Move(0, 1.55, 0)
		local head = Shape.ball(Vector3.new(8.4, 6.6, 2.7), 5, 2.5):Soft(180):Paint(BEAR):Move(0, 4.9, -5.9)
		local on = Shape.new()
		face(Shape, head, on, 0, 6, 1.7, { sleep = true, mood = "none", apart = 0.95, cheeks = 0xFF7F96 })
		-- His muzzle, and a nightcap over one ear.
		local muzzle = Shape.ball(Vector3.new(2.7, 1.9, 1.2), 3):Paint(FELT):Move(0, 4.75, -4.55)
		on:Add(muzzle:Clone())
		on:Add(dome(Shape, 0.95, 0.66, 0.32, INK, 16), 0, 5.2, -4.05)
		on:Add(Bits.disc(Shape, 0.26, 0.15, WHITE, 8), -0.16, 5.32, -3.76)
		Bits.on(muzzle, cat(Shape, 1.15, 0.08), 0, 4.62, on, 0.05)
		ears(Shape, head, on, 3.2, 7.75, -5.9, 2.4, BEAR, FELT)
		local cap = limb(
			Shape,
			{ { 0.4, 7.9, -5.8 }, { 1.7, 9.1, -5.8 }, { 3.6, 9.2, -5.6 }, { 4.7, 7.9, -5.1 } },
			function(t)
				return 1.5 * (1 - t) ^ 0.8 + 0.18
			end,
			RED,
			12,
			2
		)
		for _, at in { { 1.2, 9 }, { 2.3, 9.35 }, { 2.4, 8.65 }, { 3.5, 9 } } do
			Bits.on(cap, dome(Shape, 0.5, 0.5, 0.08, CREAM, 10), at[1], at[2], on, 0.01, true)
		end
		on:Add(cap)
		on:Add(
			Shape.tube(
				ring(16, 1.7, true),
				0.4,
				{ closed = true, smooth = 0, sides = 5, colour = CREAM, soft = 180 }
			)
				:Turn(0, 0, -40),
			0.42,
			7.95,
			-5.8
		)
		on:Add(tuft(Shape, 1.3), 4.85, 7.35, -4.95)
		seam(make, head, on, { { 0, 7.1 }, { 0, 8 } }, { long = 0.55, gap = 0.5, dark = 0xB87A44 })
		-- Two pillows, one of them taken.
		on:Add(cushion(Shape, 4.1, 1.5, 2.7, CREAM):Turn(-14, 8, 0), -2.35, 3.05, -3.6)
		on:Add(piping(Shape, 4.05, 2.65, 0.1, ROSE):Turn(-14, 8, 0), -2.35, 3.05, -3.6)
		on:Add(cushion(Shape, 4.1, 1.5, 2.7, HONEY):Turn(-14, -6, 0), 2.35, 3.05, -3.6)
		on:Add(piping(Shape, 4.05, 2.65, 0.1, CREAM):Turn(-14, -6, 0), 2.35, 3.05, -3.6)
		local mouse = Shape.ball(Vector3.new(1.15, 0.95, 1.2), 2):Soft(180):Paint(0xC9C4E8)
		face(Shape, mouse:Clone(), mouse, 0, 0.1, 0.3, { sleep = true, mood = "smile", cheeks = 0xFF9FC0 })
		for _, side in { -1, 1 } do
			mouse:Add(dome(Shape, 0.62, 0.62, 0.12, 0xC9C4E8, 10), side * 0.46, 0.5, -0.05)
			mouse:Add(Bits.disc(Shape, 0.38, 0.38, ROSE, 9), side * 0.46, 0.5, 0.09)
		end
		on:Add(mouse, 2.5, 3.95, -2.95)
		on:Add(cushion(Shape, 1.6, 0.35, 1.2, MINT, 1):Turn(-10, 0, 0), 2.5, 3.85, -2.3)
		-- The quilt: squares, straight ones, with a button where four of them meet.
		local quilt = Shape.box(
			Vector3.new(10.7, 1.45, 7.9),
			{ round = 0.6, steps = 1, cells = 1, bulge = 0.05, colour = ROSE }
		):Move(0, 2.35, 2.35)
		local square = Shape.lathe({ { 0, 0.42 }, { 0.6, 0.38 }, { 0.9, 0.22 }, { 0.99, -0.06 } }, {
			sides = 8,
			smooth = 0,
			soft = 180,
			open = true,
			wave = function(a)
				return 1 / math.max(math.abs(math.cos(a)), math.abs(math.sin(a)))
			end,
		})
		local cloth = { ROSE, CREAM, MINT, PLUM, HONEY }
		for i = 0, 4 do
			for j = 0, 3 do
				on:Add(
					square:Clone():Paint(cloth[(i + j * 2) % 5 + 1]):Scale(0.98, 1, 0.89),
					(i - 2) * 1.98,
					2.92,
					2.35 + (j - 1.5) * 1.8
				)
			end
		end
		for _, at in { { -1.5, 0, RED }, { 0.5, 1, SKY }, { 1.5, -1, RED }, { -0.5, -1, HONEY } } do
			on:Add(button(Shape, 0.72, at[3]):Turn(-90, 0, 0), at[1] * 1.98, 3.12, 2.35 + at[2] * 1.8)
		end
		-- A letter from the maker: three stitches and a heart on the front edge.
		Bits.on(quilt, felt(Shape, "heart", 1.15, RED), 0, 2.4, on, 0.04, true)
		-- And his feet look out at the other end.
		for _, side in { -1, 1 } do
			bed:Add(
				Shape.ball(Vector3.new(2.3, 2.5, 1.6), 3):Paint(BEAR):Turn(0, side * 10, side * -14),
				side * 3.35,
				1.7,
				5.85
			)
			local sole = Shape.new():Add(dome(Shape, 1.15, 1.05, 0.12, 0xFF9FB4, 16), 0, -0.3, 0)
			for k = -1, 1 do
				sole:Add(dome(Shape, 0.42, 0.46, 0.1, 0xFF9FB4, 10), k * 0.52, 0.52 - 0.14 * k * k, -0.03)
			end
			on:Add(sole:Turn(0, side * 10, side * -14), side * 3.45, 1.72, 6.62)
			on:Add(Shape.ball(Vector3.new(1.6, 1.3, 1.6), 2):Soft(180):Paint(BEAR), side * 4.2, 0.6, -5)
		end
		bed:Add(head)
		bed:Add(quilt)
		return plush(make, bed, shade(make, on), { unit = 12 })
	end),

	-- A tomato full of pins. It is softer than it looks, and more afraid than you.
	["plush/decor_tomato"] = star(function(make)
		local Shape = make.Shape
		local function lobes(a)
			return 1 + 0.09 * math.abs(math.sin(a * 3 + 0.5)) - 0.05
		end
		local tomato = open(Shape, {
			{ 0, 2.75 },
			{ 0.9, 3.05 },
			{ 2, 3.3 },
			{ 3.2, 3.1 },
			{ 4.15, 2.45 },
			{ 4.55, 1.55 },
			{ 4.3, 0.7 },
			{ 3.5, 0.12 },
			{ 2.8, 0 },
		}, RED, 42, 0, { wave = lobes })
		local on = Shape.new()
		face(
			Shape,
			tomato,
			on,
			0,
			1.85,
			1.5,
			{ look = { 0.2, 0.9 }, mood = "wobble", wide = 0.95, drop = 0.72, brow = -18, cheeks = 0xFFA0A8 }
		)
		-- Threads pull it into six.
		for i = 0, 5 do
			local a = -0.5 / 3 + i * math.pi / 3
			if math.abs(math.sin(a) - 1) > 0.05 then
				local points = {}
				for k, p in
					{
						{ 0.5, 2.98 },
						{ 2, 3.33 },
						{ 3.2, 3.13 },
						{ 4.15, 2.48 },
						{ 4.58, 1.55 },
						{ 4.33, 0.7 },
					}
				do
					points[k] = { math.cos(a) * p[1] * 0.955, p[2], math.sin(a) * p[1] * 0.955 }
				end
				on:Add(Shape.tube(points, 0.08, { sides = 3, smooth = 1, colour = 0xB92A40, soft = 180 }))
			end
		end
		-- Felt leaves and a stalk with a button.
		for i = 0, 4 do
			local leaf = Shape.slab(
				Shape.Outline.leaf(2.3, 1, 6),
				0.2,
				{ puff = 0.07, rings = 1, colour = if i % 2 == 0 then LEAF else 0x46A85A }
			)
				:Move(0, 1.05, 0)
				:Turn(-82, 0, 0)
			on:Add(leaf:Turn(0, i * 72 + 20, 0), 0, 3.24, 0)
		end
		on:Add(limb(Shape, { { 0, 3, 0 }, { 0.1, 3.7, 0 }, { 0.5, 4.05, 0.1 } }, 0.24, 0x46A85A, 7, 1))
		-- A plaster where the first pin went in.
		for _, turn in { 40, -50 } do
			Bits.on(
				tomato,
				Shape.box(Vector3.new(1.15, 0.36, 0.08), { round = 0.03, steps = 1, colour = 0xFFD9B8 })
					:Turn(0, 0, turn),
				2.65,
				2.35,
				on,
				0.06,
				true
			)
		end
		-- The small strawberry that hangs on every one of these.
		on:Add(
			Shape.tube(
				{ { 2, 3.35, -0.3 }, { 4, 2.9, 0.6 }, { 4.85, 1.5, 1.6 }, { 4.75, 0.9, 2.2 } },
				0.07,
				{ sides = 4, smooth = 2, colour = LEAF, soft = 180 }
			)
		)
		local berry = Bits.pot(
			Shape,
			{ { 0, -0.75 }, { 0.42, -0.35 }, { 0.62, 0.15 }, { 0.42, 0.5 }, { 0, 0.55 } },
			0xFF6F8A,
			14,
			{ smooth = 1 }
		):Soft(180)
		face(Shape, berry:Clone(), berry, 0, 0.02, 0.3, { happy = true, mood = "smile", cheeks = false })
		berry:Add(felt(Shape, "star", 0.95, LEAF, 0.1):Turn(-90, 0, 0), 0, 0.55, 0)
		on:Add(berry:Turn(0, 20, 24), 4.55, 0.68, 2.4)
		return plush(make, tomato, shade(make, on), { unit = 8 })
	end),
	["plush/decor_pin"] = function(make)
		-- Its tip at the origin. White: the row of the piece brings the colour.
		local Shape = make.Shape
		local pin = Shape.tube({ { 0, 0, 0 }, { 0, 0.5, 0 }, { 0, 2.6, 0 } }, function(t)
			return 0.03 + 0.08 * math.min(1, t * 4)
		end, { sides = 7, smooth = 0, colour = 0xF2F4FA, soft = 180 })
		pin:Add(Shape.ball(1.05, 3):Soft(180):Paint(0xFFFFFF), 0, 2.85, 0)
		local on = Shape.new()
		on:Add(
			Shape.lathe(
				{ { 0, 0.1 }, { 0.3, 0.06 }, { 0.3, -0.06 }, { 0, -0.1 } },
				{ sides = 12, colour = 0xD9DCE8 }
			),
			0,
			2.32,
			0
		)
		Bits.on(pin, Bits.disc(Shape, 0.32, 0.22, WHITE, 12):Turn(0, 0, 35), -0.2, 3.05, on, 0.02)
		pin:Paint(function(_, y, _, _, ny, _, colour)
			return if y > 2.2 then Shape.Colour.dark(colour, 0.16 * math.clamp(0.4 - ny, 0, 1)) else colour
		end)
		pin:Calm(0.5)
		return { make.Craft.piece(pin:Add(on:Minor()), "SmoothPlastic", { reflectance = 0.08 }) }
	end,

	-- The biggest ball of wool there is. It would like to be a cat, and it has the needles for it.
	["plush/decor_yarn"] = star(function(make)
		local Shape = make.Shape
		local ball = Shape.ball(5.3, 4):Paint(0xAA80F0)
		local on = Shape.new()
		-- Wound in bundles of three, one over the other.
		for i, way in { { 12, 0, 8 }, { 74, 30, 0 }, { 60, 95, 20 }, { 40, 205, 24 } } do
			for k = -1, 1 do
				local r = 2.62 + 0.035 * i
				local up = k * 0.42
				local rope = Shape.tube(ring(24, math.sqrt(r * r - up * up), true, up), 0.27, {
					closed = true,
					smooth = 0,
					sides = 3,
					soft = 180,
					colour = ({ 0xFF9FD0, 0xC9A0FF, 0xFF8AC6, 0xD9B8FF })[i],
				})
				on:Add(rope:Turn(way[1], 0, way[3]):Turn(0, way[2], 0))
			end
		end
		-- Its face is a round of felt, the ears are too.
		local pad = dome(Shape, 4.1, 3.5, 0.62, 0xE4CCFF, 24):Move(0, 0, 2.5)
		on:Add(pad:Clone())
		face(
			Shape,
			pad,
			on,
			0,
			0.28,
			1.25,
			{ look = { 0, 0.3 }, mood = "cat", nose = 0xFF6FA0, wide = 0.8, drop = 0.7, apart = 0.68 }
		)
		for _, side in { -1, 1 } do
			for k = 0, 1 do
				on:Add(
					thread(
						Shape,
						{ { side * 1.5, -0.45 - 0.3 * k, 2.95 }, { side * 2.4, -0.35 - 0.45 * k, 2.55 } },
						0.05,
						WHITE,
						0
					)
				)
			end
			local ear = Shape.slab(
				{ { -0.75, -0.6 }, { 0.75, -0.6 }, { 0.12, 0.85 }, { -0.12, 0.85 } },
				0.36,
				{ round = 0.12, steps = 1, colour = 0xC9A0FF }
			)
			ear:Add(
				Shape.slab({ { -0.4, -0.35 }, { 0.4, -0.35 }, { 0, 0.42 } }, 0.1, { colour = ROSE }),
				0,
				0,
				0.2
			)
			on:Add(ear:Turn(-12, 0, side * -34), side * 1.6, 2.35, 0.55)
			-- Two needles go right through.
			local needle = Shape.tube(
				{ { 0, 2.3, 0 }, { 0, 3.35, 0 } },
				0.15,
				{ sides = 6, colour = HONEY, soft = 180 }
			)
			needle:Add(Shape.ball(0.6, 2):Soft(180):Paint(RED), 0, 3.4, 0)
			on:Add(needle:Turn(-14, 0, side * 16))
		end
		return plush(make, ball, shade(make, on))
	end),

	-- A kangaroo with room for one more. She boxes a little, on weekends.
	["plush/decor_roo"] = star(function(make)
		local Shape = make.Shape
		local fur = 0xF0A05A
		local roo = Shape.puff(
			{ { 0, 2.75, 0, 2.5 }, { 0, 5.1, 0, 1.65 }, { 0, 6.1, 0.1, 1.25 } },
			{ detail = 5, blend = 0.3, centre = { 0, 3.8, 0 }, colour = fur }
		)
		roo:Split(function(x, y, z)
			return if z > 0 then 1 - (x / 1.55) ^ 2 - ((y - 3.6) / 2.5) ^ 2 else -1
		end, CREAM)
		local head = Shape.puff(
			{ { 0, 8, 0.3, 1.55 }, { 0, 7.5, 1.35, 0.95 } },
			{ detail = 5, blend = 0.3, colour = fur }
		)
		head:Split(function(_, y, z)
			return z - 1.35 - (y - 7.5) * 0.9
		end, CREAM)
		roo:Add(head:Clone())
		roo:Add(
			limb(
				Shape,
				{ { 0, 1.5, -1.6 }, { 0, 0.85, -3.4 }, { 0.5, 0.75, -5 }, { 1.3, 1.3, -5.7 } },
				function(t)
					return 1.15 - 0.72 * t
				end,
				fur,
				9,
				1
			)
		)
		local on = Shape.new()
		face(Shape, head, on, 0, 8.35, 0.95, {
			look = { 0.3, 0.2 },
			lash = true,
			mood = "smile",
			drop = 1.32,
			wide = 0.75,
			apart = 0.8,
			cheeks = 0xFF8A8A,
			brow = -6,
			iris = 0x3C8F5A,
		})
		on:Add(dome(Shape, 0.72, 0.5, 0.26, INK, 14), 0, 7.72, 2.24)
		on:Add(Bits.disc(Shape, 0.2, 0.12, WHITE, 7), -0.12, 7.82, 2.48)
		for _, side in { -1, 1 } do
			-- Long ears, one has a kink.
			local ear = limb(Shape, {
				{ side * 0.7, 9.1, 0 },
				{ side * 1.05, 10.2, -0.1 },
				{ side * (if side > 0 then 2 else 1.3), if side > 0 then 10.7 else 11.4, 0.1 },
			}, function(t)
				return 0.36 + 0.24 * math.sin(t * math.pi)
			end, fur, 7, 1)
			on:Add(ear)
			on:Add(
				limb(Shape, { { side * 0.78, 9.5, 0.36 }, { side * 1.06, 10.25, 0.42 } }, 0.2, 0xFFB0A0, 6, 1):Scale(
					1,
					1,
					1
				)
			)
			-- Boxing gloves, laced.
			on:Add(
				limb(
					Shape,
					{ { side * 1.35, 5.6, 0.4 }, { side * 2.25, 4.75, 0.9 }, { side * 2.1, 5.1, 2 } },
					0.42,
					fur,
					7,
					1
				)
			)
			local glove = Shape.ball(Vector3.new(1.5, 1.45, 1.6), 3):Paint(RED)
			glove:Add(
				Shape.ball(Vector3.new(0.6, 0.75, 0.9), 2):Soft(180):Paint(RED),
				side * -0.62,
				0.3,
				0.05
			)
			glove:Add(
				Shape.tube(
					ring(11, 0.56),
					0.2,
					{ closed = true, smooth = 0, sides = 4, colour = CREAM, soft = 180 }
				),
				0,
				-0.05,
				-0.72
			)
			glove:Add(felt(Shape, "star", 0.62, HONEY), 0, 0.05, 0.8)
			on:Add(glove:Turn(-24, side * -8, 0), side * 2.05, 5.65, 2.7)
			-- Feet as long as skis.
			roo:Add(Shape.ball(Vector3.new(1.45, 1.05, 4.1), 3):Paint(fur), side * 1.7, 0.5, 1.5)
			roo:Add(Shape.ball(Vector3.new(1.6, 2.4, 2.6), 2):Soft(180):Paint(fur), side * 1.75, 1.7, -0.3)
			for k = -1, 1 do
				on:Add(
					dome(Shape, 0.38, 0.36, 0.1, 0xFFB0A0, 9),
					side * 1.7 + k * 0.4,
					0.6,
					3.46 - 0.16 * k * k
				)
			end
		end
		seam(
			make,
			roo,
			on,
			{ { 0, 5.9 }, { 0, 4.4 } },
			{ long = 0.46, gap = 0.44, colour = 0xE07A5A, dark = 0xE8C8A0 }
		)
		-- The pocket of felt, open at its top, with a patch.
		local pocket = open(Shape, {
			{ 0.6, -0.05 },
			{ 1.4, 0.15 },
			{ 2, 0.95 },
			{ 2.2, 2.05 },
			{ 2.28, 2.35 },
			{ 2.05, 2.42 },
			{ 1.8, 1.8 },
			{ 1.5, 1.1 },
			{ 0, 0.8 },
		}, 0xFFB8C8, 24, 0):Soft(100):Scale(1, 1, 0.8)
		on:Add(pocket:Clone(), 0, 1.45, 1.5)
		local band = {}
		for i = 0, 19 do
			local a = i / 20 * 2 * math.pi
			band[i + 1] = { math.cos(a) * 2.2, 3.84, math.sin(a) * 1.76 + 1.5 }
		end
		on:Add(Shape.tube(band, 0.17, { closed = true, smooth = 0, sides = 5, colour = RED, soft = 180 }))
		pocket:Move(0, 1.45, 1.5)
		Bits.on(pocket, patch(Shape, 1.15, 0.95, SKY, WHITE):Turn(0, 0, 10), 0.75, 2.75, on, 0.02, true)
		Bits.on(pocket, felt(Shape, "heart", 0.55, RED), 0.75, 2.75, on, 0.12, true)
		-- One is in there already, next to you.
		local joey = Shape.ball(Vector3.new(1.1, 1.05, 1), 2):Soft(180):Paint(0xFFB878)
		face(Shape, joey:Clone(), joey, 0, 0.05, 0.36, { look = { 0.8, 0.6 }, mood = "o", cheeks = 0xFF8A8A })
		for _, side in { -1, 1 } do
			joey:Add(
				Shape.ball(Vector3.new(0.3, 0.95, 0.2), 2):Soft(180):Paint(0xFFB878):Turn(0, 0, side * -16),
				side * 0.28,
				0.75,
				-0.05
			)
		end
		on:Add(joey:Turn(0, -8, 8), -1.35, 4.15, 2)
		return plush(make, roo, shade(make, on), { unit = 8 })
	end),

	-- A caterpillar to crawl through. Something goes in, a bump runs along, something comes out.
	["plush/decor_tunnel"] = function(make)
		-- One ring of it, standing, its hole along z. White: the row of the piece brings the colour.
		local Shape = make.Shape
		local body = Shape.tube(
			ring(24, 2.6),
			0.95,
			{ closed = true, sides = 9, smooth = 0, colour = 0xFFFFFF, soft = 180 }
		):Move(0, 2.7, 0)
		body:Split(function(_, _, z)
			return 0.2 - math.abs(z)
		end, 0xE2D8E8)
		local on = Shape.new()
		-- Big stitches over the back, buttons on both sides.
		for i = 0, 8 do
			local a = math.rad(10 + 20 * i)
			on:Add(
				Shape.box(Vector3.new(0.12, 0.12, 0.9), { colour = 0xFFFFFF }):Turn(0, 0, math.deg(a) - 90),
				math.cos(a) * 3.56,
				2.7 + math.sin(a) * 3.56,
				0
			)
		end
		for _, side in { -1, 1 } do
			on:Add(button(Shape, 1.05, 0xFFF0C8, 0xB88A9C):Turn(0, side * 90, 0), side * 3.5, 2.6, 0)
			-- Socks and shoes, the whole way down.
			on:Add(
				limb(Shape, { { side * 1.65, 0.95, 0.1 }, { side * 1.75, 0.35, 0.15 } }, 0.42, 0xF2E6F0, 8, 0)
			)
			on:Add(
				Shape.ball(Vector3.new(1.35, 0.85, 1.85), 2):Soft(180):Paint(0xD8B0C8),
				side * 1.75,
				0.36,
				0.4
			)
			on:Add(
				Shape.ball(Vector3.new(1.45, 0.3, 1.95), 1, 3):Soft(180):Paint(0xFFFFFF),
				side * 1.75,
				0.1,
				0.4
			)
		end
		return plush(make, body, shade(make, on))
	end,
	["plush/decor_tunnel_head"] = star(function(make)
		local Shape = make.Shape
		local green = 0x8FE05A
		-- The way in is its mouth.
		local head = Shape.tube(
			ring(28, 2.75),
			1.25,
			{ closed = true, sides = 12, smooth = 0, colour = green, soft = 180 }
		):Move(0, 2.9, 0)
		head:Flat(0)
		head:Split(function(_, y, z)
			return if z > 0 then 1.6 - y else -1
		end, 0xD9FF9A)
		local on = Shape.new()
		on:Add(
			Shape.tube(
				ring(24, 1.95),
				0.36,
				{ closed = true, sides = 5, smooth = 0, colour = 0xFF6F8F, soft = 180 }
			),
			0,
			2.9,
			0.88
		)
		for _, side in { -1, 1 } do
			-- Teeth, big ones: only for show.
			on:Add(
				Shape.box(Vector3.new(0.78, 0.85, 0.3), { round = 0.14, steps = 1, colour = WHITE }),
				side * 0.42,
				4.35,
				0.95
			)
			-- Eyes on two cushions.
			head:Add(Shape.ball(Vector3.new(2.3, 2.3, 1.9), 3):Soft(180):Paint(green), side * 1.3, 6.35, 0.25)
			on:Add(
				eye(Shape, 1.95, { look = { -side * 0.3, -0.7 }, lash = side, iris = 0x3C9F5A }),
				side * 1.3,
				6.42,
				1.12
			)
			on:Add(dome(Shape, 1.45, 0.98, 0.14, 0xFF8FB0, 18):Turn(0, side * 16, 0), side * 2.75, 4.05, 1.12)
			on:Add(
				limb(
					Shape,
					{ { side * 1.35, 7.3, -0.1 }, { side * 1.75, 8.3, -0.2 }, { side * 2.6, 8.9, -0.2 } },
					0.16,
					0x7A4FA0,
					6,
					2
				)
			)
			on:Add(
				Shape.ball(1.05, 2):Soft(180):Paint(if side < 0 then HONEY else ROSE):Lumps(0.06, 0.3, 2),
				side * 2.8,
				9,
				-0.2
			)
			on:Add(
				Shape.ball(Vector3.new(1.6, 0.95, 2.1), 2):Soft(180):Paint(0xFF9F4A),
				side * 1.9,
				0.4,
				0.55
			)
			on:Add(
				Shape.ball(Vector3.new(1.7, 0.32, 2.2), 2, 3):Soft(180):Paint(WHITE),
				side * 1.9,
				0.12,
				0.55
			)
		end
		-- A bow tie, for guests; a patch where someone bit back.
		on:Add(bow(Shape, 2.1, RED), 0, 0.75, 1.35)
		Bits.on(head, patch(Shape, 1.15, 1.05, SKY, WHITE):Turn(0, 0, -16), -2.35, 1.85, on, 0.03, true)
		for i = 0, 4 do
			local a = math.rad(8 - 12 * i)
			on:Add(
				Shape.box(Vector3.new(0.5, 0.11, 0.11), { colour = CREAM }):Turn(0, 0, math.deg(a) + 90 + 90),
				math.cos(a) * 3.3,
				2.9 + math.sin(a) * 3.3,
				1.16
			)
		end
		return plush(make, head, shade(make, on))
	end),

	-- A bear on a drum. Wind it up.
	["plush/decor_music"] = star(function(make)
		local Shape = make.Shape
		local drum = open(Shape, {
			{ 3.4, 0.15 },
			{ 3.5, 0.42 },
			{ 3.2, 0.6 },
			{ 3.15, 1.4 },
			{ 3.2, 1.6 },
			{ 3.1, 1.84 },
			{ 2.7, 1.9 },
			{ 0, 1.9 },
		}, SKY, 34, 0)
		drum:Split(function(x, y, z)
			return if y > 1.8 then 2.35 - math.sqrt(x * x + z * z) else -1
		end, 0xBFE4FF)
		local on = Shape.new()
		for _, at in { { 3.42, 0.34 }, { 3.3, 1.72 } } do
			on:Add(
				Shape.tube(
					ring(30, at[1] + 0.04, true, at[2]),
					0.17,
					{ closed = true, smooth = 0, sides = 5, colour = HONEY, soft = 180 }
				)
			)
		end
		-- Ribbon goes up and down, a felt heart or a note in every field.
		local wave = {}
		for i = 0, 23 do
			local a = i / 24 * 2 * math.pi
			wave[i + 1] = { math.cos(a) * 3.25, if i % 2 == 0 then 1.45 else 0.62, math.sin(a) * 3.25 }
		end
		on:Add(Shape.tube(wave, 0.1, { closed = true, smooth = 0, sides = 4, colour = CREAM, soft = 180 }))
		around(12, function(a, i)
			local z = math.sin(a)
			if z > -0.6 then
				local thing = if i % 2 == 0
					then felt(Shape, "heart", 0.55, RED)
					else dome(Shape, 0.42, 0.42, 0.12, HONEY, 10)
				on:Add(thing:Turn(0, 90 - math.deg(a), 0), math.cos(a) * 3.2, 0.86, z * 3.2)
			end
		end)
		around(4, function(a)
			on:Add(
				Shape.ball(Vector3.new(1, 0.6, 1), 2):Soft(180):Paint(PLUM),
				math.cos(a) * 2.7,
				0.2,
				math.sin(a) * 2.7
			)
		end, 0.8)
		return plush(make, drum, shade(make, on))
	end),
	["plush/decor_music_bear"] = star(function(make)
		-- Turns on the drum; its feet at the origin.
		local Shape = make.Shape
		local bear = Shape.ball(Vector3.new(2.3, 2.7, 2.1), 3):Soft(180):Paint(BEAR):Move(0, 2.05, 0)
		local head = Shape.ball(Vector3.new(3, 2.6, 2.5), 5, 2.2):Paint(BEAR):Move(0, 4.3, 0)
		bear:Add(head:Clone())
		local on = Shape.new()
		local muzzle = Shape.ball(Vector3.new(1.35, 0.95, 0.75), 2):Soft(180):Paint(FELT):Move(0, 3.9, 1.05)
		on:Add(muzzle:Clone())
		face(Shape, head, on, 0, 4.55, 0.72, { happy = true, mood = "none", apart = 0.85, cheeks = 0xFF7F96 })
		on:Add(dome(Shape, 0.46, 0.33, 0.16, INK, 12), 0, 4.12, 1.38)
		on:Add(Bits.disc(Shape, 0.13, 0.08, WHITE, 6), -0.08, 4.18, 1.53)
		Bits.on(muzzle, cat(Shape, 0.56, 0.042), 0, 3.86, on, 0.03)
		ears(Shape, bear, on, 1.15, 5.45, 0, 1.05, BEAR, FELT)
		on:Add(bow(Shape, 1.35, ROSE):Turn(0, 0, 14), -0.85, 5.55, 0.62)
		-- Arms over the head, as she was taught.
		for _, side in { -1, 1 } do
			on:Add(
				limb(
					Shape,
					{ { side * 0.95, 2.95, 0.1 }, { side * 1.95, 3.4, 0.35 }, { side * 2.05, 4.4, 0.45 } },
					0.36,
					BEAR,
					7,
					1
				)
			)
			on:Add(limb(Shape, { { side * 0.45, 0.95, 0 }, { side * 0.5, 0.4, 0.1 } }, 0.38, BEAR, 8, 0))
			on:Add(
				Shape.ball(Vector3.new(0.85, 0.6, 1.25), 2):Soft(180):Paint(ROSE):Turn(0, side * 24, 0),
				side * 0.55,
				0.28,
				0.25
			)
			on:Add(thread(Shape, { { side * 0.2, 0.62, 0.45 }, { side * 0.85, 0.85, 0.35 } }, 0.07, CREAM, 0))
		end
		-- Three skirts, each paler than the one above.
		for k = 0, 2 do
			on:Add(
				Shape.lathe({ { 0.95, 0.35 }, { 1.7, 0.2 }, { 2.35, -0.05 }, { 1.5, 0.08 } }, {
					sides = 32,
					smooth = 0,
					soft = 90,
					colour = ({ ROSE, 0xFFB4D6, 0xFFDCEC })[k + 1],
					wave = function(a, t)
						return 1 + (if t > 0.25 and t < 0.75 then 0.05 else 0.01) * math.sin(a * 8 + k * 2)
					end,
				})
					:Warp(function(x, y, z)
						local r = math.sqrt(x * x + z * z)
						return x, y + 0.1 * math.max(0, r - 1) * math.sin(math.atan2(z, x) * 8 + k * 2), z
					end)
					:Scale(1 + 0.05 * k, 1, 1 + 0.05 * k),
				0,
				1.75 - 0.24 * k,
				0
			)
		end
		on:Add(
			Shape.tube(
				ring(18, 1.12, true, 2.12),
				0.13,
				{ closed = true, smooth = 0, sides = 5, colour = HONEY, soft = 180 }
			)
		)
		Bits.on(bear, felt(Shape, "heart", 0.6, RED), 0, 2.65, on, 0.03, true)
		return plush(make, bear, shade(make, on))
	end),
	["plush/decor_key"] = function(make)
		-- The winding key: turns around z, sits at the origin.
		local Shape = make.Shape
		local key = Shape.tube(
			{ { 0, 0, 0.1 }, { 0, 0, -1.1 } },
			0.17,
			{ sides = 9, colour = HONEY, cap = "round", soft = 180 }
		)
		for _, side in { -1, 1 } do
			local points = {}
			for i = 0, 13 do
				local a = i / 14 * 2 * math.pi
				points[i + 1] =
					{ side * (0.56 + 0.5 * math.cos(a)), 0.46 * math.sin(a) * (1 + 0.25 * math.cos(a)), 0 }
			end
			key:Add(
				Shape.tube(points, 0.17, { closed = true, sides = 6, smooth = 0, colour = HONEY, soft = 180 }),
				0,
				0,
				-1.1
			)
		end
		key:Calm(0.5)
		return { make.Craft.piece(key, "SmoothPlastic", { reflectance = 0.12 }) }
	end,

	-- Pillows, piled up on purpose. The garrison is one rabbit with a saucepan.
	["plush/decor_fort"] = star(function(make)
		local Shape = make.Shape
		local fort, on = Shape.new(), Shape.new()
		local colours = { ROSE, SKY, MINT, HONEY, PLUM, 0xFF9F6B }
		local n = 0
		local function pillow(x, y, z, w, h, d, turn, tilt)
			n += 1
			local roll = (n % 3 - 1) * 4
			local colour = colours[n % 6 + 1]
			fort:Add(
				cushion(Shape, w, h, d, colour, if w > 9 then 4 else 3):Turn(tilt or 0, turn or 0, roll),
				x,
				y,
				z
			)
			if w < 9 then
				on:Add(
					piping(Shape, w * 0.99, d * 0.99, 0.12, CREAM):Turn(tilt or 0, turn or 0, roll),
					x,
					y,
					z
				)
			end
		end
		for row = 0, 2 do
			for _, side in { -1, 1 } do
				pillow(side * 3.7, 0.95 + row * 1.65, 0.6 * (row % 2), 2.3, 1.95, 5, side * 3)
			end
			if row < 2 then -- above them a window to throw through
				pillow(0, 0.95 + row * 1.65, -3.4, 5.6, 1.95, 2.1, 0)
			end
		end
		pillow(0, 5.85, -0.6, 9.4, 1.9, 7.4, 0, 0)
		local body = fort:Clone()
		-- The roof has a face: it holds everything up and is proud of it.
		face(
			Shape,
			body,
			on,
			0,
			6.12,
			1.2,
			{ mood = "smile", look = { 0, -0.6 }, wide = 0.8, drop = 0.4, apart = 1.1, cheeks = 0xFF8FA0 }
		)
		for _, at in { { -3.7, 0.95, 1 }, { 3.7, 2.6, 2 }, { -3.7, 4.25, 3 }, { 3.7, 0.95, 4 } } do
			if at[3] == 2 then
				Bits.on(
					body,
					patch(Shape, 0.95, 0.9, RED, CREAM):Turn(0, 0, 12),
					at[1],
					at[2],
					on,
					0.02,
					true
				)
			elseif at[3] == 4 then
				Bits.on(body, felt(Shape, "star", 1.15, HONEY), at[1], at[2], on, 0.04, true)
			else
				Bits.on(
					body,
					button(Shape, 0.75, if at[3] == 1 then HONEY else RED),
					at[1],
					at[2],
					on,
					0,
					true
				)
			end
		end
		Bits.on(body, tuft(Shape, 0.8), 3.35, 4.45, on, -0.05, true)
		-- The garrison.
		local rabbit = Shape.ball(Vector3.new(1.75, 1.6, 1.5), 3):Paint(0xFFF0F4)
		face(
			Shape,
			rabbit:Clone(),
			rabbit,
			0,
			-0.02,
			0.56,
			{ look = { 0, 0 }, mood = "cat", nose = ROSE, wide = 0.7, drop = 0.66, brow = 20, apart = 0.7 }
		)
		for _, side in { -1, 1 } do
			rabbit:Add(
				limb(
					Shape,
					{ { side * 0.5, 0.55, -0.1 }, { side * 1.05, 0.9, -0.05 }, { side * 1.35, 0.45, 0 } },
					0.22,
					0xFFF0F4,
					7,
					1
				)
			)
			rabbit:Add(
				Shape.ball(Vector3.new(0.5, 0.45, 0.5), 2):Soft(180):Paint(0xFFF0F4),
				side * 0.5,
				-0.66,
				0.5
			)
		end
		local pan = open(Shape, {
			{ 0.8, 0.02 },
			{ 1, 0 },
			{ 0.98, 0.12 },
			{ 0.84, 0.14 },
			{ 0.8, 0.5 },
			{ 0.55, 0.66 },
			{ 0, 0.72 },
		}, 0x8C9CC8, 16, 0)
		pan:Add(Shape.ball(0.42, 2):Soft(180):Paint(RED), 0, 0.82, 0)
		rabbit:Add(pan:Turn(-10, 0, -10), 0.05, 0.48, -0.08)
		on:Add(rabbit:Scale(1.45), 0.2, 1.2, -0.8)
		-- The flag: a pillow, what else.
		on:Add(limb(Shape, { { 2.6, 6, -1 }, { 2.75, 8, -1 }, { 2.9, 10, -1 } }, 0.17, BEAR, 7, 0))
		on:Add(Shape.ball(0.5, 2):Soft(180):Paint(HONEY), 2.92, 10.15, -1)
		local flag = Shape.sheet(2.7, 1.7, {
			cells = { 7, 1 },
			thick = 0.16,
			colour = RED,
			at = function(u, v)
				return u * 2.7, (v - 0.5) * 1.75 * (1 - 0.15 * u), 0.22 * math.sin(u * 6) * u ^ 0.5
			end,
		}):Soft(180)
		local crest = cushion(Shape, 1.05, 0.75, 0.3, CREAM, 2)
		face(Shape, crest:Clone(), crest, 0, 0.05, 0.24, { sleep = true, cheeks = false, mood = "smile" })
		flag:Add(crest, 1.15, 0, 0.3)
		on:Add(flag, 2.92, 9.05, -1)
		-- Slippers wait outside.
		for i = 0, 1 do
			local shoe = Shape.ball(Vector3.new(0.75, 0.5, 1.25), 2):Soft(180):Paint(PLUM)
			shoe:Add(Shape.ball(0.42, 1):Soft(180):Paint(WHITE), 0, 0.26, 0.38)
			on:Add(shoe:Turn(0, 14 - 40 * i, 0), 1.7 + 0.95 * i, 0.22, 2.2 + 0.2 * i)
		end
		return plush(make, fort, shade(make, on), { unit = 10 })
	end),
	["plush/decor_pillow"] = function(make)
		-- What flies in a pillow fight. White: the thrower brings the colour.
		local Shape = make.Shape
		local pillow = cushion(Shape, 2.4, 1.7, 0.95, 0xFFFFFF, 3, 3.4)
		local on = Shape.new()
		face(Shape, pillow, on, 0, 0.12, 0.5, { sleep = true, mood = "smile", cheeks = 0xFFC0D0 })
		on:Add(piping(Shape, 2.38, 1.68, 0.07, 0xF2E6EE):Turn(90, 0, 0))
		return plush(make, pillow, shade(make, on))
	end,

	-- A hammock knitted by somebody's grandmother, between two trees of felt. One of them holds the needles.
	["plush/decor_hammock"] = star(function(make)
		local Shape = make.Shape
		local trees, on = Shape.new(), Shape.new()
		for _, side in { -1, 1 } do
			local trunk = Shape.tube(
				{ { side * 5.6, 0, 0 }, { side * 5.85, 2, 0 }, { side * 5.8, 4, 0 }, { side * 5.4, 6.2, 0 } },
				function(t)
					return 1.05 - 0.35 * t + 0.45 * (1 - t) ^ 5
				end,
				{ sides = 10, smooth = 1, cap = "flat", colour = BEAR, soft = 180 }
			)
			trunk:Split(function(_, y)
				return math.sin(y * 2.6 + 0.6) - 0.55
			end, 0xF7C68A)
			trees:Add(trunk)
			-- The crown is a cloud of stuffing under felt.
			local tone = if side < 0 then 0x9DF0B4 else 0x74E69A
			local x = side * 5.5
			local crown = Shape.ball(Vector3.new(4.3, 4, 3.8), 4):Paint(tone):Move(x, 7.7, 0)
			for _, at in
				{
					{ -1.45, -0.9, 0, 2.3 },
					{ 1.45, -0.9, 0, 2.3 },
					{ 0.75 * side, 1.5, -0.1, 2.5 },
					{ -0.95 * side, 1.15, -0.2, 2 },
				}
			do
				crown:Add(
					Shape.ball(at[4], if at[4] > 2.4 then 3 else 2):Soft(180):Paint(tone),
					x + at[1],
					7.7 + at[2],
					at[3]
				)
			end
			trees:Add(crown:Clone())
			if side < 0 then
				face(
					Shape,
					crown,
					on,
					x,
					7.75,
					1.05,
					{ sleep = true, mood = "o", wide = 0.75, cheeks = 0xFF9FB0 }
				)
			else
				face(
					Shape,
					crown,
					on,
					x,
					7.75,
					1.05,
					{ look = { -0.9, -0.5 }, mood = "smile", wide = 0.9, cheeks = 0xFF9FB0, iris = 0x3C8F5A }
				)
			end
			-- Leaves of felt, apples with a button.
			for i, at in { { -1.2, 8.75 }, { 1.05, 9.1 }, { 0.1, 9.6 }, { -1.75, 6.6 }, { 1.6, 6.5 } } do
				local leaf = Shape.slab(
					Shape.Outline.leaf(0.95, 0.55, 5),
					0.1,
					{ colour = if i % 2 == 0 then 0xB8F09A else LEAF }
				)
				Bits.on(crown, leaf:Turn(0, 0, i * 67), x + at[1], at[2], on, 0.04, true)
			end
			Bits.on(crown, Shape.ball(0.72, 2):Soft(180):Paint(RED), x + side * 1.5, 7, on, 0.1, true)
			Bits.on(
				trunk,
				patch(Shape, 0.85, 0.8, if side < 0 then ROSE else SKY, CREAM):Turn(0, 0, 8),
				side * 5.85,
				2.6,
				on,
				0.03,
				true
			)
			-- Grass at the foot.
			for k = 0, 2 do
				on:Add(
					Bits.tuft(Shape, 0.85, 0x6FD36A, 4, k + 1),
					side * (4.6 + 1.05 * k),
					0,
					0.9 - 0.4 * (k % 2)
				)
			end
		end
		-- The wool it is made of, and the kitten who knows where it is.
		local wool = Shape.ball(1.5, 3):Paint(0xFF7FB4)
		for i = 0, 3 do
			wool:Add(Shape.tube(ring(11, 0.74, true), 0.1, {
				closed = true,
				smooth = 0,
				sides = 3,
				colour = if i % 2 == 0 then 0xFFC0DC else 0xE85A98,
				soft = 180,
			}):Turn(i * 47 + 20, i * 63, 0))
		end
		on:Add(wool, 3.7, 0.72, 1.4)
		on:Add(
			thread(
				Shape,
				{ { 4.2, 1.1, 1.4 }, { 5, 0.9, 1.5 }, { 5.4, 2.6, 1.2 }, { 4.9, 4.4, 0.8 } },
				0.06,
				0xFF7FB4,
				3
			)
		)
		for _, turn in { 28, -20 } do
			local needle = Shape.tube(
				{ { 0, -1.1, 0 }, { 0, 1, 0 } },
				0.08,
				{ sides = 5, colour = HONEY, soft = 180 }
			)
			needle:Add(Shape.ball(0.34, 1):Soft(180):Paint(RED), 0, 1.05, 0)
			on:Add(needle:Turn(0, 0, turn), 4.75, 4.95, 0.78)
		end
		return plush(make, trees, shade(make, on), { unit = 8 })
	end),
	["plush/decor_hammock_net"] = star(function(make)
		-- Hangs between -5 and 5, from the origin's height.
		local Shape = make.Shape
		local function at(u, v)
			local wide = 0.35 + 0.65 * math.sin(u * math.pi) ^ 0.5
			return (u - 0.5) * 8,
				-2.9 * math.sin(u * math.pi) + 0.9 * (2 * v - 1) ^ 2 * wide,
				(v - 0.5) * 3.4 * wide
		end
		local net = Shape.sheet(8, 3.4, { cells = { 18, 4 }, thick = 0.3, colour = ROSE, at = at }):Soft(120)
		net:Split(function(x)
			return math.sin(x * 2.36)
		end, CREAM)
		net:Split(function(x)
			return 0.36 - math.abs(x)
		end, SKY)
		local on = Shape.new()
		for v = 0, 1 do
			-- A thick hem, and a fringe under it.
			local hem = {}
			for i = 0, 14 do
				local x, y, z = at(0.02 + 0.96 * i / 14, v)
				hem[i + 1] = { x, y + 0.02, z }
			end
			on:Add(Shape.tube(hem, 0.2, { sides = 4, smooth = 0, cap = "point", colour = PLUM, soft = 180 }))
			for i = 1, 8 do
				local x, y, z = at(0.08 + 0.84 * (i - 0.5) / 8, v)
				on:Add(
					Shape.lathe(
						{ { 0, 0 }, { 0.1, -0.12 }, { 0.17, -0.6 }, { 0, -0.55 } },
						{ sides = 4, colour = if i % 2 == 0 then CREAM else HONEY, soft = 180 }
					),
					x,
					y - 0.08,
					z + (v - 0.5) * 0.2
				)
			end
		end
		for _, side in { -1, 1 } do
			for k = -1, 1 do
				on:Add(Shape.tube({
					{ side * 5.25, 0.42, 0 },
					{ side * 4.6, 0.2, k * 0.25 },
					{ side * 3.85, 0.05, k * 0.55 },
				}, 0.09, { sides = 4, smooth = 0, colour = 0xD9A05A, soft = 180 }))
			end
			on:Add(Shape.ball(0.55, 2):Soft(180):Paint(HONEY), side * 5.1, 0.4, 0)
		end
		-- A pillow with a cold nose.
		local pillow = cushion(Shape, 1.5, 0.75, 1.7, SKY, 3):Turn(0, 0, -36)
		on:Add(pillow, -2.35, -1.55, 0)
		return plush(make, net, shade(make, on))
	end),

	-- Two socks and a drama in one act.
	["plush/decor_theatre"] = star(function(make)
		local Shape = make.Shape
		local velvet, deep = 0xE8416A, 0xB82850
		local stage = Shape.box(
			Vector3.new(8, 3.1, 2.6),
			{ round = 0.6, steps = 2, cells = 1, bulge = 0.12, colour = velvet }
		):Move(0, 1.6, 0)
		local front = stage:Clone()
		local on = Shape.new()
		for _, side in { -1, 1 } do
			local post = Shape.tube(
				{ { side * 3.6, 2.8, 0 }, { side * 3.6, 5, 0 }, { side * 3.6, 7.9, 0 } },
				0.42,
				{ sides = 8, smooth = 2, colour = CREAM, soft = 180 }
			)
			post:Split(function(x, y, z)
				return math.sin(math.atan2(z, x - side * 3.6) * 2 + y * 2.6)
			end, HONEY)
			on:Add(post)
			-- Curtains with folds, tied with a cord.
			local curtain = Shape.sheet(1.8, 4.6, {
				cells = { 13, 4 },
				thick = 0.2,
				colour = velvet,
				at = function(u, v)
					local pull = 1 - 0.42 * math.exp(-((v - 0.62) / 0.2) ^ 2)
					return side * (3.4 - u * 2.1 * pull),
						7.9 - v * 4.75,
						0.72 + 0.2 * math.sin(u * 19) * (0.5 + 0.5 * pull)
				end,
			}):Soft(120)
			curtain:Paint(function(_, _, z, _, _, _, colour)
				return Shape.Colour.mix(deep, colour, math.clamp((z - 0.5) / 0.45, 0, 1))
			end)
			on:Add(curtain)
			on:Add(
				limb(
					Shape,
					{ { side * 3.5, 4.98, 0.7 }, { side * 2.85, 4.88, 1.08 }, { side * 2.1, 5.02, 0.75 } },
					0.13,
					HONEY,
					6,
					1
				)
			)
			on:Add(
				Shape.lathe(
					{ { 0, 0.25 }, { 0.16, 0.12 }, { 0.12, -0.05 }, { 0.26, -0.7 }, { 0, -0.66 } },
					{ sides = 8, colour = HONEY }
				),
				side * 2.85,
				4.72,
				1.12
			)
		end
		-- The roof: two masks, the one that laughs and the one that does not.
		local roof = Shape.box(
			Vector3.new(9, 1.75, 2.8),
			{ round = 0.75, steps = 2, cells = 1, bulge = 0.14, colour = HONEY }
		):Move(0, 8.45, 0)
		stage:Add(roof:Clone())
		for i, side in { -1, 1 } do
			local mask = Shape.ball(Vector3.new(1.75, 1.95, 0.7), 3, 2.3)
				:Soft(180)
				:Paint(if i == 1 then WHITE else 0xBFD8FF)
			face(Shape, mask:Clone(), mask, 0, 0.16, 0.52, {
				happy = i == 1,
				look = { 0, -0.6 },
				mood = if i == 1 then "laugh" else "wobble",
				brow = if i == 1 then nil else -24,
				wide = 1.1,
				drop = 0.6,
				cheeks = if i == 1 then 0xFF9FB0 else false,
			})
			on:Add(mask:Turn(-6, 0, side * -12), side * 1.05, 8.6, 1.5)
		end
		for i, x in { -3.7, -2.75, 2.75, 3.7 } do
			on:Add(dome(Shape, 0.62, 0.62, 0.3, if i % 2 == 0 then 0xFFF6C0 else 0xFF9FC4, 12), x, 8.45, 1.42)
		end
		-- Scallops of velvet with a fringe.
		for i = -2, 2 do
			on:Add(
				Shape.ball(Vector3.new(1.85, 1.35, 0.5), 2)
					:Soft(180)
					:Paint(if i % 2 == 0 then velvet else 0xFF6F92),
				i * 1.62,
				7.45,
				1.12
			)
			on:Add(Shape.ball(0.36, 1):Soft(180):Paint(HONEY), i * 1.62, 6.75, 1.2)
		end
		-- The front: a big star, and lamps along the edge.
		Bits.on(front, felt(Shape, "star", 2.1, HONEY, 0.3), 0, 1.65, on, 0.08, true)
		for _, side in { -1, 1 } do
			seam(
				make,
				front,
				on,
				{ { side * 1.5, 0.75 }, { side * 1.5, 2.5 } },
				{ long = 0.42, gap = 0.42, dark = deep }
			)
			for k = 0, 1 do
				on:Add(
					dome(Shape, 0.7, 0.62, 0.3, 0xFFF0A0, 12):Turn(-50, 0, 0),
					side * (1.05 + 1.55 * k),
					3.12,
					0.92
				)
			end
		end
		-- The critic: a mouse. He has fallen asleep.
		local mouse = Shape.ball(Vector3.new(1.15, 1.3, 1), 2):Soft(180):Paint(0xB8B2D8)
		face(Shape, mouse:Clone(), mouse, 0, 0.2, 0.32, { sleep = true, mood = "o", cheeks = 0xFF9FC0 })
		ears(Shape, mouse, mouse, 0.46, 0.68, -0.05, 0.6, 0xB8B2D8, ROSE)
		for _, side in { -1, 1 } do
			mouse:Add(
				Shape.ball(Vector3.new(0.32, 0.26, 0.16), 1):Soft(180):Paint(RED):Turn(0, 0, side * 16),
				side * 0.17,
				-0.3,
				0.52
			)
		end
		on:Add(mouse:Turn(0, 14, -12), -3, 0.58, 1.65)
		return plush(make, stage, shade(make, on), { unit = 8 })
	end),
	["plush/decor_sock"] = function(make)
		-- Looks out over the stage; comes up from the origin. White: the row of the piece brings the colour.
		local Shape = make.Shape
		local sock = Shape.tube(
			{ { 0, -1.5, 0 }, { 0, 0.4, 0 }, { 0, 1.6, 0 }, { 0, 2.5, 0.25 } },
			function(t)
				return 0.68 + 0.08 * math.sin(t * 5)
			end,
			{ sides = 12, smooth = 2, cap = "round", colour = 0xFFFFFF, soft = 180 }
		)
		local head = Shape.ball(Vector3.new(1.85, 1.35, 2.1), 4):Paint(0xFFFFFF):Move(0, 2.65, 0.8)
		sock:Split(function(_, y)
			return math.sin(y * 4.2) - 0.15
		end, 0xD9CFE6)
		sock:Add(head:Clone())
		local on = Shape.new()
		-- The mouth is where the thumb goes.
		on:Add(
			Shape.ball(Vector3.new(1.5, 0.5, 1.75), 2):Soft(180):Paint(0xFFFFFF):Turn(22, 0, 0),
			0,
			1.92,
			0.95
		)
		on:Add(
			Shape.ball(Vector3.new(1.4, 0.22, 1.6), 2):Soft(180):Paint(0xA8324F):Turn(12, 0, 0),
			0,
			2.12,
			1.12
		)
		on:Add(
			Shape.ball(Vector3.new(0.6, 0.18, 1.1), 2):Soft(180):Paint(0xFF9FAE):Turn(14, 0, 0),
			0,
			2.2,
			1.4
		)
		for _, side in { -1, 1 } do
			on:Add(Shape.ball(0.86, 2):Soft(180):Paint(0xFFFFFF), side * 0.42, 3.35, 0.85)
			on:Add(eye(Shape, 0.8, { look = { -side * 0.3, 0 } }), side * 0.42, 3.36, 1.2)
			Bits.on(head, dome(Shape, 0.42, 0.3, 0.05, 0xFFA0B4, 10), side * 0.68, 2.6, on, 0.02, true)
			-- Hair of wool.
			for k = 0, 2 do
				on:Add(limb(Shape, {
					{ side * 0.15, 3.25, 0.1 - 0.2 * k },
					{ side * (0.6 + 0.1 * k), 3.75 - 0.12 * k, -0.1 - 0.25 * k },
					{ side * 1.05, 3.2 - 0.25 * k, -0.15 - 0.25 * k },
				}, 0.13, 0xE6A08A, 4, 1))
			end
		end
		on:Add(dome(Shape, 0.36, 0.28, 0.14, 0xFF8FA0, 10), 0, 2.85, 1.82)
		return plush(make, sock, shade(make, on))
	end,

	-- A monster whose mouth is a zipper. It eats hats and gives them back clean.
	["plush/decor_zip"] = star(function(make)
		local Shape = make.Shape
		local green = 0x5FDDB4
		local jaw = open(Shape, {
			{ 2.7, 0 },
			{ 3.45, 0.45 },
			{ 3.75, 1.2 },
			{ 3.7, 1.95 },
			{ 3.45, 2.3 },
			{ 2.95, 2.32 },
			{ 2.7, 1.9 },
			{ 0, 1.7 },
		}, green, 34, 0)
		jaw:Split(function(x, y, z)
			return if z > 0 then 1 - (x / 2) ^ 2 - ((y - 0.9) / 1.05) ^ 2 else -1
		end, 0xD6FFE8)
		jaw:Split(function(x, y, z)
			return if y > 1.6 then 2.93 - math.sqrt(x * x + z * z) else -1
		end, 0x7A2E5F)
		local on = Shape.new()
		-- Teeth of brass on a band of cloth, and the slider that nobody can move.
		on:Add(
			Shape.tube(
				ring(28, 3.3, true, 2.3),
				0.27,
				{ closed = true, smooth = 0, sides = 4, colour = 0xF2477F, soft = 180 }
			)
		)
		around(18, function(a)
			on:Add(tooth(Shape):Turn(0, 90 - math.deg(a), 0), math.cos(a) * 3.32, 2.55, math.sin(a) * 3.32)
		end)
		local pull = Shape.box(Vector3.new(0.85, 0.5, 0.85), { round = 0.14, steps = 1, colour = 0xFFE08A })
		pull:Add(
			Shape.tube(
				ring(10, 0.3),
				0.09,
				{ closed = true, smooth = 0, sides = 5, colour = HONEY, soft = 180 }
			),
			0,
			-0.45,
			0.4
		)
		pull:Add(felt(Shape, "heart", 0.95, RED, 0.2), 0, -1.15, 0.45)
		on:Add(pull:Turn(0, 62, 0), 3.05, 2.35, 1.65)
		-- Its tongue, and what it had for breakfast.
		on:Add(Shape.ball(Vector3.new(2.2, 0.7, 2.9), 3):Paint(0xFF7F9C), 0, 2.1, 1.35)
		on:Add(thread(Shape, { { 0, 2.47, 0.3 }, { 0, 2.46, 2.3 } }, 0.07, 0xE0547F, 1))
		on:Add(
			Shape.lathe(
				{ { 0, 0.6 }, { 0.62, 0.5 }, { 0.68, 0 }, { 1.15, -0.06 }, { 1.15, -0.16 }, { 0, -0.16 } },
				{ sides = 20, colour = 0x5B6BD0, soft = 50 }
			):Turn(-12, 0, 16),
			-1.6,
			2.75,
			0.6
		)
		-- Stubby arms, feet with claws of felt.
		for _, side in { -1, 1 } do
			on:Add(
				limb(
					Shape,
					{ { side * 3.4, 1.6, 0.6 }, { side * 4.15, 1.1, 1 }, { side * 4.05, 0.7, 1.6 } },
					function(t)
						return 0.5 + 0.12 * t
					end,
					green,
					8,
					1
				)
			)
			jaw:Add(Shape.ball(Vector3.new(1.9, 1.1, 2.3), 3):Paint(0x3FC49A), side * 1.85, 0.45, 2.75)
			for k = -1, 1 do
				on:Add(
					dome(Shape, 0.42, 0.4, 0.3, CREAM, 10):Turn(0, k * 16, 0),
					side * 1.85 + k * 0.52,
					0.36,
					3.78 - 0.12 * k * k
				)
			end
		end
		seam(
			make,
			jaw,
			on,
			{ { 0, 0.35 }, { 0, 1.75 } },
			{ long = 0.5, gap = 0.4, colour = 0xF2477F, dark = 0x8FCBB0 }
		)
		Bits.on(jaw, patch(Shape, 1.25, 1.05, HONEY, 0xD0522F):Turn(0, 0, -10), -2.35, 1.25, on, 0.03, true)
		return plush(make, jaw, shade(make, on))
	end),
	["plush/decor_zip_lid"] = star(function(make)
		-- Hinged at its back edge.
		local Shape = make.Shape
		local green = 0x5FDDB4
		local head = open(Shape, {
			{ 0, 3.05 },
			{ 1.2, 2.9 },
			{ 2.4, 2.35 },
			{ 3.25, 1.45 },
			{ 3.65, 0.5 },
			{ 3.5, 0.08 },
			{ 3, 0 },
			{ 2.6, 0.3 },
			{ 0, 0.8 },
		}, green, 34, 1):Move(0, 0, 3.4)
		head:Split(function(x, y, z)
			local r = math.sqrt(x * x + (z - 3.4) ^ 2)
			return if y < 0.75 and r < 2.95 then 1 else -1
		end, 0x7A2E5F)
		local on = Shape.new()
		-- One eye is bigger than the other. Buttons run out sometimes.
		face(Shape, head, on, 0, 1.75, 1.65, {
			look = { 0.1, 0.2 },
			one = { size = 0.72, cross = true },
			mood = "none",
			apart = 0.72,
			cheeks = 0xFF8FB0,
			brow = -12,
		})
		on:Add(
			Shape.tube(
				ring(28, 3.3, true, 0.06),
				0.25,
				{ closed = true, smooth = 0, sides = 4, colour = 0xF2477F, soft = 180 }
			),
			0,
			0,
			3.4
		)
		around(18, function(a)
			on:Add(
				tooth(Shape):Turn(180, 0, 0):Turn(0, 90 - math.deg(a), 0),
				math.cos(a) * 3.32,
				-0.14,
				math.sin(a) * 3.32 + 3.4
			)
		end, 0.1745)
		-- Horns with rings, a mop of wool between them.
		for _, side in { -1, 1 } do
			local horn = Shape.lathe(
				{ { 0, 1.35 }, { 0.22, 0.95 }, { 0.46, 0.2 }, { 0.52, -0.2 }, { 0, -0.3 } },
				{ sides = 10, smooth = 1, colour = HONEY, soft = 100 }
			)
			horn:Split(function(_, y)
				return y - 0.55
			end, CREAM)
			on:Add(horn:Turn(8, 0, side * -26), side * 1.75, 2.75, 3.1)
			on:Add(
				Shape.ball(Vector3.new(1, 0.75, 0.5), 2):Soft(180):Paint(0x3FC49A):Turn(0, 0, side * -20),
				side * 3.3,
				1.75,
				3
			)
		end
		for k = -2, 2 do
			on:Add(limb(Shape, {
				{ k * 0.22, 2.95, 3.5 },
				{ k * 0.38, 3.65 - 0.1 * k * k, 3.6 },
				{ k * 0.62, 3.75 - 0.18 * k * k, 4.05 },
			}, 0.17, if k % 2 == 0 then ROSE else 0xFF6FA8, 6, 1))
		end
		-- Spots of felt.
		for _, at in { { -2.35, 0.95, 0.5 }, { 2.55, 0.85, 0.62 }, { 0, 2.6, 0.5 } } do
			Bits.on(head, dome(Shape, at[3], at[3], 0.06, 0x3FC49A, 12), at[1], at[2], on, 0.01, true)
		end
		return plush(make, head, shade(make, on))
	end),

	-- A teddy as an armchair. It hugs back.
	["plush/decor_chair"] = star(function(make)
		local Shape = make.Shape
		local fur = 0xF2B06F
		local bear = Shape.puff(
			{ { 0, 2.6, -1.4, 2.9 }, { 0, 1.5, -1.2, 2.7 } },
			{ detail = 5, blend = 0.3, colour = fur }
		)
		local head = Shape.ball(Vector3.new(5, 4.3, 4), 5, 2.2):Soft(180):Paint(fur):Move(0, 7, -1.4)
		bear:Add(head:Clone())
		bear:Flat(0)
		local on = Shape.new()
		ears(Shape, bear, on, 1.95, 8.8, -1.5, 1.9, fur, FELT)
		local muzzle = Shape.ball(Vector3.new(2.2, 1.55, 1.2), 3):Paint(FELT):Move(0, 6.3, 0.45)
		on:Add(muzzle:Clone())
		face(Shape, head, on, 0, 7.4, 1.15, {
			look = { 0, -0.5 },
			mood = "none",
			apart = 0.86,
			cheeks = 0xFF8A96,
			iris = 0x7A4A2E,
			brow = -10,
		})
		on:Add(dome(Shape, 0.8, 0.56, 0.28, INK, 16), 0, 6.68, 1)
		on:Add(Bits.disc(Shape, 0.22, 0.13, WHITE, 8), -0.14, 6.78, 1.27)
		Bits.on(muzzle, cat(Shape, 0.95, 0.068), 0, 6.24, on, 0.04)
		-- Reading glasses, pushed down the nose: the paper comes at five.
		for _, side in { -1, 1 } do
			on:Add(
				Shape.tube(
					ring(18, 0.74),
					0.07,
					{ closed = true, smooth = 0, sides = 4, colour = HONEY, soft = 180 }
				)
					:Turn(0, side * 14, 0),
				side * 0.92,
				7.22,
				0.86
			)
			on:Add(
				Shape.tube(
					{ { side * 1.64, 7.3, 0.66 }, { side * 2.3, 7.6, -0.6 } },
					0.06,
					{ sides = 4, colour = HONEY, soft = 180 }
				)
			)
		end
		on:Add(
			Shape.tube(
				{ { -0.2, 7.25, 1 }, { 0, 7.36, 1.04 }, { 0.2, 7.25, 1 } },
				0.06,
				{ sides = 4, smooth = 1, colour = HONEY, soft = 180 }
			)
		)
		-- Legs with soles.
		for _, side in { -1, 1 } do
			bear:Add(Shape.ball(Vector3.new(2.05, 1.95, 4.2), 4):Paint(fur), side * 2, 1, 2)
			local sole = Shape.new():Add(dome(Shape, 0.95, 0.82, 0.1, 0xFF9FB4, 14), 0, -0.2, 0)
			for k = -1, 1 do
				sole:Add(dome(Shape, 0.34, 0.36, 0.08, 0xFF9FB4, 9), k * 0.42, 0.48 - 0.12 * k * k, -0.06)
			end
			on:Add(sole, side * 2, 1.05, 4.02)
		end
		-- The seat, a blanket over one shoulder.
		on:Add(cushion(Shape, 3.3, 1.15, 3, ROSE), 0, 1.55, 1.5)
		on:Add(piping(Shape, 3.28, 2.98, 0.1, CREAM), 0, 1.55, 1.5)
		on:Add(button(Shape, 0.55, HONEY):Turn(-90, 0, 0), 0, 2.1, 1.5)
		seam(make, bear, on, { { 0, 5 }, { 0, 2.6 } }, { long = 0.55, gap = 0.5, dark = 0xC4824A })
		Bits.on(bear, patch(Shape, 1.4, 1.3, SKY, WHITE):Turn(0, 0, 14), 1.5, 3.9, on, 0.03, true)
		Bits.on(bear, felt(Shape, "heart", 1.05, RED), -1.4, 4, on, 0.03, true)
		on:Add(bow(Shape, 2.1, RED), 0, 5.02, 1.12)
		-- A little stuffing at the elbow of time.
		Bits.on(head, tuft(Shape, 0.7), 1.15, 8.72, on, -0.05, true)
		return plush(make, bear, shade(make, on), { unit = 8 })
	end),
	["plush/decor_chair_arm"] = function(make)
		-- From the shoulder at the origin along +z.
		local Shape = make.Shape
		local arm = limb(Shape, { { 0, 0, 0 }, { 0, -0.7, 1.6 }, { 0, -0.8, 3.4 } }, function(t)
			return 0.75 + 0.22 * t
		end, 0xF2B06F, 11, 1)
		local on = Shape.new()
		on:Add(dome(Shape, 1.05, 0.95, 0.1, 0xFF9FB4, 14), 0, -0.82, 4.3)
		-- Stitches around the wrist.
		around(7, function(a)
			on:Add(
				Shape.box(Vector3.new(0.12, 0.1, 0.42), { colour = CREAM }):Turn(0, 0, math.deg(a) - 90),
				math.cos(a) * 0.94,
				-0.78 + math.sin(a) * 0.94,
				2.6
			)
		end)
		return plush(make, arm, shade(make, on))
	end,

	-- It shows the real time and does not think much of it.
	["plush/decor_clock"] = star(function(make)
		local Shape = make.Shape
		local house = Shape.box(
			Vector3.new(4.5, 7, 2.5),
			{ round = 0.55, steps = 2, cells = 1, bulge = 0.12, colour = PLUM }
		):Move(0, 3.6, 0)
		house:Split(function(_, y)
			return 1.55 - y
		end, 0x8A5FD8)
		local on = Shape.new()
		-- The roof: two cushions, tiles of felt along the front.
		for _, side in { -1, 1 } do
			on:Add(cushion(Shape, 4.3, 0.95, 3.6, RED, 3, 3.6):Turn(0, 0, -side * 40), side * 1.35, 7.9, 0)
			for k = 0, 3 do
				local t = k / 3
				on:Add(
					dome(Shape, 0.92, 0.92, 0.14, if k % 2 == 0 then 0xFF9F6B else CREAM, 14),
					side * (0.35 + 2.35 * t),
					8.6 - 1.98 * t,
					1.72
				)
			end
			-- Feet, and fir cones on their chains.
			on:Add(Shape.ball(Vector3.new(1.4, 0.95, 1.8), 2):Soft(180):Paint(HONEY), side * 1.4, 0.32, 0.45)
			local cone = Shape.lathe(
				{ { 0, 0.55 }, { 0.3, 0.4 }, { 0.42, 0 }, { 0.26, -0.45 }, { 0, -0.65 } },
				{ sides = 9, smooth = 0, colour = 0xC07A44, soft = 180 }
			)
			for k = -1, 1 do
				cone:Add(
					Shape.tube(
						ring(8, 0.4 - 0.1 * math.abs(k), true, k * 0.26),
						0.08,
						{ closed = true, smooth = 0, sides = 3, colour = 0xE8A868, soft = 180 }
					)
				)
			end
			on:Add(
				thread(
					Shape,
					{ { side * 2.65, 6.6, 0.9 }, { side * 2.68, 3.6 + side * 0.5, 0.9 } },
					0.06,
					HONEY,
					0
				)
			)
			on:Add(cone, side * 2.68, 2.95 + side * 0.5, 0.9)
		end
		on:Add(felt(Shape, "heart", 1.15, HONEY, 0.3), 0, 8.95, 1.62)
		-- The dial.
		on:Add(
			open(
				Shape,
				{ { 0, 0.34 }, { 1.62, 0.34 }, { 1.7, 0.4 }, { 1.9, 0.34 }, { 1.95, 0 } },
				CREAM,
				30,
				0
			):Turn(90, 0, 0),
			0,
			4,
			1.35
		)
		on:Add(
			Shape.tube(
				ring(28, 1.84),
				0.14,
				{ closed = true, smooth = 0, sides = 4, colour = HONEY, soft = 180 }
			),
			0,
			4,
			1.68
		)
		around(12, function(a, i)
			local big = if i % 3 == 1 then 0.32 else 0.17
			on:Add(
				Bits.disc(Shape, big, big, if i % 3 == 1 then RED else 0x8A5FD8, 9),
				math.sin(a) * 1.42,
				4 + math.cos(a) * 1.42,
				1.71
			)
		end)
		-- What it thinks of it: flat, under the hands.
		for _, side in { -1, 1 } do
			on:Add(
				Bits.eye(Shape, 0.62, { look = { 0.6, 0.35 }, iris = 0x8A5FD8, lid = false }),
				side * 0.5,
				4.3,
				1.7
			)
			local lid = Shape.new()
			local middle = lid:Vertex(0, 0.08, 0)
			for i = 0, 8 do
				local a = i / 8 * math.pi
				lid:Vertex(math.cos(a) * 0.36, 0.08 + math.sin(a) * 0.36, 0)
			end
			for i = 1, 8 do
				lid:Triangle(middle, middle + i, middle + i + 1, Shape.Colour.of(0xF2CFA0), -1, 0)
			end
			on:Add(lid:Calm(0.9), side * 0.5, 4.3, 1.79)
			on:Add(Bits.disc(Shape, 0.8, 0.07, INK, 8), side * 0.5, 4.39, 1.795)
			on:Add(Bits.disc(Shape, 0.4, 0.25, 0xFF9FB0, 12), side * 0.92, 3.75, 1.71)
		end
		on:Add(
			Bits.line(Shape, { { -0.34, -0.06 }, { 0, 0.02 }, { 0.34, -0.1 } }, 0.08, INK):Scale(1, 1, 0.4),
			0,
			3.42,
			1.72
		)
		-- The door of the cuckoo with a balcony.
		on:Add(Bits.arch(Shape, 1.9, 1.95, 0.3, HONEY), 0, 5.92, 1.3)
		on:Add(Bits.arch(Shape, 1.55, 1.7, 0.2, 0x4A2E70), 0, 6.02, 1.42)
		on:Add(
			Shape.box(Vector3.new(2.3, 0.2, 0.75), { round = 0.08, steps = 1, colour = CREAM }),
			0,
			5.98,
			1.62
		)
		for _, side in { -1, 1 } do
			on:Add(
				Shape.box(Vector3.new(0.68, 1.35, 0.1), { round = 0.04, steps = 1, colour = 0xFF9F6B })
					:Turn(0, side * -28, 0),
				side * 1.2,
				6.72,
				1.62
			)
		end
		-- Below: a pocket for its pendulum, a patch, stitches.
		on:Add(Bits.arch(Shape, 1.5, 1.35, 0.14, 0x4A2E70), 0, 0.5, 1.3)
		on:Add(thread(Shape, { { 0, 1.75, 1.42 }, { 0.2, 1.1, 1.44 } }, 0.05, HONEY, 0))
		on:Add(felt(Shape, "heart", 0.62, RED), 0.22, 0.98, 1.46)
		seam(
			make,
			house,
			on,
			{ { -1.95, 1.75 }, { 1.95, 1.75 } },
			{ long = 0.36, gap = 0.44, dark = 0x6A45B8 }
		)
		Bits.on(house, patch(Shape, 0.8, 0.8, MINT, WHITE):Turn(0, 0, 12), -1.5, 0.95, on, 0.02, true)
		Bits.on(house, button(Shape, 0.6, HONEY), 1.5, 1, on, 0.02, true)
		return plush(make, house, shade(make, on), { unit = 7 })
	end),
	["plush/decor_hand"] = function(make)
		-- Points up from the origin, one stud long.
		local Shape = make.Shape
		local hand = Shape.slab({
			{ 0, 1.1 },
			{ -0.2, 0.78 },
			{ -0.08, 0.8 },
			{ -0.07, 0 },
			{ 0, -0.1 },
			{ 0.07, 0 },
			{ 0.08, 0.8 },
			{ 0.2, 0.78 },
		}, 0.12, { round = 0.03, steps = 1, colour = RED })
		hand:Add(dome(Shape, 0.26, 0.26, 0.1, HONEY, 10), 0, 0, 0.05)
		return { make.Craft.piece(hand, "SmoothPlastic") }
	end,
	["plush/decor_cuckoo"] = function(make)
		-- Wide awake, and always surprised by the hour.
		local Shape = make.Shape
		local bird = Shape.ball(Vector3.new(1.35, 1.35, 1.5), 3):Soft(180):Paint(SKY)
		bird:Split(function(x, y, z)
			return if z > 0 then 1 - (x / 0.46) ^ 2 - ((y + 0.4) / 0.42) ^ 2 else -1
		end, 0xD6F0FF)
		local on = Shape.new()
		face(
			Shape,
			bird,
			on,
			0,
			0.2,
			0.56,
			{ look = { 0, 0 }, mood = "none", apart = 0.52, cheeks = 0xFF9FB0, iris = 0x3C6FD0 }
		)
		on:Add(
			Shape.lathe({ { 0, 0.5 }, { 0.2, 0.05 }, { 0, -0.1 } }, { sides = 9, colour = 0xFFA63A })
				:Turn(78, 0, 0),
			0,
			0.06,
			0.7
		)
		on:Add(
			Shape.lathe({ { 0, 0.36 }, { 0.16, 0.05 }, { 0, -0.1 } }, { sides = 8, colour = 0xE8812A })
				:Turn(116, 0, 0),
			0,
			-0.1,
			0.66
		)
		for i = -1, 1 do
			on:Add(limb(Shape, {
				{ i * 0.1, 0.6, 0 },
				{ i * 0.28, 0.95 - 0.08 * math.abs(i), 0 },
				{ i * 0.42, 1.02 - 0.14 * math.abs(i), 0.05 },
			}, 0.09, ROSE, 5, 1))
			if i ~= 0 then
				on:Add(
					Shape.ball(Vector3.new(0.24, 0.6, 0.85), 2):Soft(180):Paint(0x4AA0E8):Turn(0, 0, i * 24),
					i * 0.68,
					-0.1,
					-0.05
				)
			end
		end
		return plush(make, bird, shade(make, on))
	end,
}
