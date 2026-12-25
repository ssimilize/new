--[[
	Skin: what the recipes of all Hills share.

		Skin.soft(x, z, wave, seed) -> -1..1         slow noise: where grass ends, where it is darker
		Skin.toon(make, shape, unit, line, extra?)   the ink of Toon Meadows, for something as large as a hill; extra = drawn on, no ink
		Skin.felt(make, shape, extra?)               clean plush: Plush.plain is made for toys; on a head as large as a house its hollows are grey
		                                             smears, and Snow swallows a seventh of the light
		Skin.eyes(make, skull, options)              both eyes as a thing of their own, so that one head has them shut, peeping and open
		Skin.marks(Shape, skull, options) -> shape   nose, mouth and blush, as thin as its pet has them
		Skin.contour(Form, form, high, from, till, steps) -> points     round it at one height
		Skin.scallop(x, z, many) -> 0..1             the hem of a blanket, round its middle
		Skin.big(make) -> recipe                     a landmark: up to 6,000 triangles
		Skin.line(Shape, points, thick, colour, sides?)      Skin.disc(Shape, wide, tall, colour, points?)      front +z
		Skin.tidy(shape) -> shape                    without the slivers a pattern leaves where its line runs through a corner
		Skin.look(Shape, out, apart, y, z, size)     two button eyes with a light in them, and a blush beside each; front +z
		Skin.lamp(make, body, glow, unit, more?)     ink round the body, and a glow of its own (its Neon piece)
]]

type Any = any

local Skin = {}

function Skin.soft(x: number, z: number, wave: number, seed: number): number
	return math.noise(x / wave, z / wave, seed) * 2
end

function Skin.scallop(x: number, z: number, many: number): number
	return math.abs(math.sin(math.atan2(z, x) * many))
end

-- No second tone: on something as large as a hill its edge is a patch of polygons. The sun does it, softly, and it saves a third.
-- The ink of the workshop makes what looks down much warmer (Paint.Shade, under = 0.9): gold becomes lemon there. Most of that is taken
-- out beforehand.
function Skin.toon(make: Any, shape: Any, unit: number, line: number, extra: Any?): Any
	shape:Soft(75)
	local plain = shape:Clone()
	shape:Paint(function(_, _, _, _, ny, _, colour)
		local under = math.max(0, -ny)
		local r, g, b = colour // 65536, colour // 256 % 256, colour % 256
		r = r * (1 + 0.24 * under) / (1 + 0.855 * under)
		g = g * (1 + 0.15 * under) / (1 + 0.558 * under)
		b = b * (1 + 0.08 * under) / (1 + 0.27 * under)
		return (r + 0.5) // 1 * 65536 + (g + 0.5) // 1 * 256 + (b + 0.5) // 1
	end)
	local pieces = make.Craft.toon(shape, {
		unit = unit,
		line = line,
		strokes = 0,
		shine = false,
		level = -9,
		body = plain,
	})
	if extra then
		pieces[1].shape:Add(extra)
	end
	return pieces
end

function Skin.felt(make: Any, shape: Any, extra: Any?): Any
	shape
		:Shade({
			top = 0.2,
			bottom = 0.02,
			hollow = 0.12,
			contact = 0.05,
			edge = 0.04,
			fall = 0.03,
			warm = 1,
		})
		:Calm(0.3)
	if extra then
		shape:Add(extra)
	end
	return { make.Craft.piece(shape, "SmoothPlastic", { tile = "plush" }) }
end

local INK = 0x1B1B2F

-- { y, size, apart, iris, skin, lid, one = { lid }, look, ring, pupil }: sizes as in Craft.Faces.eye. In the frame of the head. The eyes of a pet: a
-- wide iris, a pupil that leaves it room, and a cross of light.
function Skin.eyes(make: Any, skull: Any, o: Any): Any
	local Shape = make.Shape
	local out, size = Shape.new(), o.size
	for _, side in { -1, 1 } do
		local x = side * size * (o.apart or 0.8)
		local z, nx, ny, nz = skull:Front(x, o.y)
		assert(z, "Skin.eyes: no head there")
		local place = CFrame.new(x, o.y, z)
			* CFrame.Angles(0, math.atan2(nx, nz) * 0.62, 0)
			* CFrame.Angles(-math.asin(math.clamp(ny, -1, 1)) * 0.5, 0, 0)
		local gap = 0
		for i = 0, 7 do
			local a = i / 8 * 2 * math.pi
			local at = place * Vector3.new(math.cos(a) * size * 0.5, math.sin(a) * size * 0.56, 0)
			local under = skull:Front(at.X, at.Y)
			gap = math.max(gap, if under then at.Z - under else size * 0.12)
		end
		gap = math.min(gap, size * 0.3)
		local lid = if side == 1 and o.one then o.one.lid else o.lid
		local look = o.look or { 0, 0 }
		local deep = size * 0.2 + gap
		local eye = make.Craft.Faces.eye(size, {
			side = side,
			sides = 20,
			tall = o.tall or 1.16,
			deep = deep,
			lid = lid,
			look = { look[1] - side * 0.16, look[2] },
			iris = o.iris,
			ring = o.ring or 0.4,
			pupil = o.pupil or 0.46,
			skin = o.skin,
			lash = INK,
		})
		if lid < 0.6 then
			local star = {}
			for i = 0, 7 do
				local a, far = i / 8 * 2 * math.pi, if i % 2 == 0 then size * 0.13 else size * 0.028
				star[i + 1] = { math.cos(a) * far, math.sin(a) * far }
			end
			local up = (look[2] or 0) * size * 0.16 + size * 0.13
			eye:Add(
				Shape.slab(star, size * 0.02, { colour = 0xFFF6C8 }):Bare(),
				(look[1] - side * 0.16) * size * 0.09 + size * 0.05,
				up,
				deep * 1.03
			)
		end
		out:Add(eye, place * CFrame.new(0, 0, -gap))
		-- Inside the head, for the plain version one sees until the real one is here.
		out:Add(Shape.ball(size * 0.7, 1):Paint(INK), place * CFrame.new(0, 0, -size * 0.3))
	end
	return { make.Craft.piece(out, "SmoothPlastic") }
end

-- { nose = { y, wide, tall, colour }, mouth = { y, wide, drop, smile }, blush = { x, y, size, colour } }, all in studs.
function Skin.marks(Shape: Any, skull: Any, o: Any): Any
	local out = Shape.new()
	local function on(x: number, y: number, up: number): { number }
		return { x, y, (skull:Front(x, y) or skull:Front(x * 0.9, y) or 0) + up }
	end
	local nose, mouth, blush = o.nose, o.mouth, o.blush
	if nose then
		local at = on(0, nose.y, nose.tall * 0.1)
		out:Add(
			Shape.ball(Vector3.new(nose.wide, nose.tall, nose.tall * 0.8), 2, 2.4):Paint(nose.colour or INK),
			at[1],
			at[2],
			at[3]
		)
	end
	if mouth then
		-- A cat's: two bows that hang from one point under the nose, the corners up. smile = one bow.
		local points = {}
		for i = -8, 8 do
			local u = i / 8
			local down = if mouth.smile
				then mouth.drop * (1 - u * u)
				else mouth.drop * math.abs(math.sin(u * math.pi)) * (1 + 0.25 * math.abs(u))
			table.insert(points, on(u * mouth.wide / 2, mouth.y - down + mouth.drop * 0.35 * u * u, 0.25))
		end
		local thick = mouth.thick or mouth.wide * 0.028
		out:Add(Shape.tube(points, function(t)
			return thick * (0.45 + 0.75 * math.sin(math.clamp(t, 0, 1) * math.pi))
		end, { sides = 5, smooth = 1, colour = INK }))
		if nose then
			out:Add(
				Shape.tube(
					{ on(0, nose.y, 0.2), on(0, (nose.y + mouth.y) / 2, 0.2), on(0, mouth.y, 0.2) },
					thick * 0.8,
					{ sides = 4, smooth = 1, colour = INK }
				)
			)
		end
	end
	if blush then
		local wide = blush.size
		for _, side in { -1, 1 } do
			for k = -2, 2 do
				local x = side * blush.x + k * wide * 0.24
				out:Add(Shape.tube({
					on(x - wide * 0.08, blush.y - wide * 0.24, 0.1),
					on(x, blush.y, 0.1),
					on(x + wide * 0.08, blush.y + wide * 0.24, 0.1),
				}, wide * 0.045, { sides = 4, smooth = 1, colour = blush.colour }))
			end
		end
	end
	return out
end

-- How far one is between two teeth of a saw: 0..1.
function Skin.saw(t: number): number
	return math.abs(t % 2 - 1)
end

-- A line round a form at one height, from one angle to another; for hedges, rows and hems.
function Skin.contour(
	Form: Any,
	form: Any,
	high: number,
	from: number,
	till: number,
	steps: number
): { { number } }
	local x, z = form.middle[1], form.middle[2]
	local points = {}
	for i = 0, steps do
		local a = from + (till - from) * i / steps
		local c, s = math.cos(a), math.sin(a)
		local far = Form.edge(form, a, x, z)
		while far > 2 and Form.top(form, x + c * far, z + s * far) < high do
			far -= 1
		end
		if far > 6 then
			table.insert(points, { x + c * far, high, z + s * far })
		end
	end
	return points
end

-- ─── For the rooms ───────────────────────────────────

function Skin.big(make: (Any) -> Any): Any
	return { landmark = true, make = make }
end

function Skin.line(Shape: Any, points: { { number } }, thick: number, colour: number, sides: number?): Any
	return Shape.tube(points, thick, { sides = sides or 5, smooth = 2, colour = colour })
end

-- A flat round thing in the x-y plane, front +z.
function Skin.disc(Shape: Any, wide: number, tall: number, colour: number, points: number?): Any
	local out, count = Shape.new(), points or 16
	local middle = out:Vertex(0, 0, 0)
	for i = 1, count do
		local a = i / count * (2 * math.pi)
		out:Vertex(math.cos(a) * wide / 2, math.sin(a) * tall / 2, 0)
	end
	for i = 1, count do
		out:Triangle(middle, middle + i, middle + i % count + 1, colour, -1, 0)
	end
	return out:Calm(0.95)
end

function Skin.look(Shape: Any, out: Any, apart: number, y: number, z: number, size: number)
	for _, side in { -1, 1 } do
		out:Add(Shape.ball(Vector3.new(size, size * 1.25, size * 0.5), 2):Paint(0x3E2A50), side * apart, y, z)
		out:Add(
			Shape.ball(size * 0.36, 1):Paint(0xFFFCF4),
			side * apart + size * 0.18,
			y + size * 0.3,
			z + size * 0.22
		)
		out:Add(
			Shape.ball(Vector3.new(size * 1.1, size * 0.6, size * 0.3), 1):Paint(0xFF8FA0):Soft(180),
			side * (apart + size * 1.1),
			y - size,
			z - size * 0.12
		)
	end
end

-- Without the slivers a pattern leaves where its line runs through a corner.
function Skin.tidy(shape: Any): Any
	local x, y, z, f = shape.x, shape.y, shape.z, shape.f
	local keep = { f = {}, c = {}, k = {}, g = {}, o = {} }
	for i = 1, #f, 3 do
		local a, b, c = f[i], f[i + 1], f[i + 2]
		local ux, uy, uz = x[b] - x[a], y[b] - y[a], z[b] - z[a]
		local vx, vy, vz = x[c] - x[a], y[c] - y[a], z[c] - z[a]
		local long = math.max(ux * ux + uy * uy + uz * uz, vx * vx + vy * vy + vz * vz)
		local area = (uy * vz - uz * vy) ^ 2 + (uz * vx - ux * vz) ^ 2 + (ux * vy - uy * vx) ^ 2
		if area > 4e-4 and area > (long * 8e-3) ^ 2 then
			for e = 0, 2 do
				table.insert(keep.f, f[i + e])
				table.insert(keep.c, shape.c[i + e])
			end
			local t = (i + 2) // 3
			table.insert(keep.k, shape.k[t])
			table.insert(keep.g, shape.g[t])
			table.insert(keep.o, shape.o[t])
		end
	end
	for key, list in keep do
		shape[key] = list
	end
	return shape:Touch()
end

-- Drawn with ink, and the glow in it in a piece of its own.
function Skin.lamp(make: Any, body: Any, glow: Any, unit: number, more: Any?): Any
	local pieces = Skin.toon(make, body, unit, 0.16, more)
	table.insert(pieces, make.Craft.piece(glow, "Neon"))
	return pieces
end

return Skin
