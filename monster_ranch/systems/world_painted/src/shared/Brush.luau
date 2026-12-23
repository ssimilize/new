--[[
	Brush: what the things of the Painted Forest have in common: painted faces, the pencil drawing that a thing is before
	somebody comes, thick strokes, brushes. A helper of the recipes in Kit/. `Shape` and `Craft` come from `make`.
]]

type Any = any

local Brush = {}

Brush.INK, Brush.LINEN, Brush.WOOD, Brush.GOLD = 0x1C2536, 0xFFF6E0, 0xA9714A, 0xF6C445
Brush.RED, Brush.BLUE, Brush.LEAF, Brush.PINK = 0xE4572E, 0x2E4FA5, 0x6FB36B, 0xF7A8C4
Brush.PENCIL = 0x3E3F58

-- A flat disc that faces +z.
function Brush.disc(Shape: Any, wide: number, high: number, colour: any, points: number?): Any
	local out = Shape.new()
	local middle = out:Vertex(0, 0, 0)
	local count = points or 12
	for i = 1, count do
		local a = i / count * 2 * math.pi
		out:Vertex(math.cos(a) * wide / 2, math.sin(a) * high / 2, 0)
	end
	for i = 1, count do
		out:Triangle(middle, middle + i, middle + i % count + 1, Shape.Colour.of(colour), -1, 0)
	end
	return out:Calm(0.95):Minor()
end

-- A line through points { x, y, z? }, thick in the middle.
function Brush.line(Shape: Any, points: { { number } }, thick: number, colour: any?): Any
	local list = {}
	for i, p in points do
		list[i] = { p[1], p[2], p[3] or 0 }
	end
	return Shape.tube(list, function(share)
		return thick * (0.5 + 0.5 * math.sin(share * math.pi))
	end, { sides = 3, smooth = if #points > 2 then 2 else 1, colour = colour or Brush.INK, soft = 180 })
		:Calm(0.95)
		:Minor()
end

-- Puts a flat thing on the front of a body, turned with its skin.
function Brush.on(body: Any, thing: Any, x: number, y: number, into: Any, lift: number?): Any
	local z, nx, ny, nz = body:Front(x, y)
	if z then
		local off = lift or 0.05
		local turn = math.deg(math.atan2(nx, nz))
		local tilt = -math.deg(math.asin(math.clamp(ny, -1, 1)))
		into:Add(thing:Turn(tilt, turn, 0), x + nx * off, y + ny * off, z + nz * off)
	end
	return into
end

-- A painted eye: deep, wet, two lights in it and lashes. look = { x, y } -1 to 1. mood: nil, "shut", "cross", "wide".
function Brush.eye(Shape: Any, size: number, side: number, options: any?): Any
	local o = options or {}
	local out = Shape.new()
	if o.mood == "shut" then
		out:Add(
			Brush.line(
				Shape,
				{ { -size * 0.5, size * 0.1 }, { 0, -size * 0.25 }, { size * 0.5, size * 0.1 } },
				size * 0.11
			)
		)
		return out
	end
	local look = o.look or { 0, 0 }
	if o.mood == "wide" then
		out:Add(Brush.disc(Shape, size * 1.25, size * 1.5, Brush.INK, 11))
		out:Add(Brush.disc(Shape, size * 1.08, size * 1.32, 0xFFFFFF, 11), 0, 0, size * 0.04)
		out:Add(
			Brush.disc(Shape, size * 0.55, size * 0.7, Brush.INK, 10),
			look[1] * size * 0.2,
			look[2] * size * 0.24,
			size * 0.08
		)
	else
		out:Add(Brush.disc(Shape, size, size * 1.3, Brush.INK, 11))
		out:Add(
			Brush.disc(Shape, size * 0.7, size * 0.5, o.iris or 0x3E6FD0, 10),
			0,
			-size * 0.32,
			size * 0.03
		)
	end
	out:Add(
		Brush.disc(Shape, size * 0.38, size * 0.44, 0xFFFFFF, 8),
		-size * 0.14 + look[1] * size * 0.16,
		size * 0.26 + look[2] * size * 0.12,
		size * 0.12
	)
	out:Add(Brush.disc(Shape, size * 0.16, size * 0.18, 0xFFFFFF, 6), size * 0.2, -size * 0.18, size * 0.12)
	if o.mood == "cross" then
		out:Add(
			Shape.box(Vector3.new(size * 1.5, size * 0.34, size * 0.2), { colour = Brush.INK })
				:Turn(0, 0, side * 24)
				:Calm(0.9)
				:Minor(),
			0,
			size * 0.72,
			size * 0.14
		)
	elseif o.lash ~= false then
		for i = 0, 1 do
			local a = math.rad(28 + 28 * i)
			local x, y = side * math.cos(a), math.sin(a)
			out:Add(Brush.line(Shape, {
				{ x * size * 0.46, y * size * 0.62 },
				{ x * size * 0.78, y * size * 0.9 + size * 0.08 },
			}, size * 0.08))
		end
	end
	return out
end

-- A laughing mouth with a tongue, `wide` across, down from y = 0.
function Brush.mouth(Shape: Any, wide: number, tall: number): Any
	local out = Shape.new()
	local function bowl(w: number, h: number, colour: any, z: number)
		local shape = Shape.new()
		local middle = shape:Vertex(0, -h * 0.4, z)
		for i = 0, 10 do
			local a = math.pi + math.pi * i / 10
			shape:Vertex(math.cos(a) * w / 2, math.sin(a) * h, z)
		end
		for i = 1, 10 do
			shape:Triangle(middle, middle + i, middle + i + 1, Shape.Colour.of(colour), -1, 0)
		end
		shape:Triangle(middle, middle + 11, middle + 1, Shape.Colour.of(colour), -1, 0)
		out:Add(shape)
	end
	bowl(wide, tall, Brush.INK, 0)
	bowl(wide * 0.62, tall * 0.55, 0xFF5E8E, 0.03 * wide)
	return out:Calm(0.95):Minor()
end

--[[
	A whole face on the front of a body: two eyes, cheeks, a mouth.
	{ x, y = middle between the eyes, apart, size, mouth = "smile" | "laugh" | "o" | "sad" | "cat", low, mood, look, iris }
]]
function Brush.face(Shape: Any, body: Any, o: any): Any
	local out = Shape.new()
	local size, x, y = o.size, o.x or 0, o.y
	local lift = o.lift or size * 0.13
	for _, side in { -1, 1 } do
		Brush.on(body, Brush.eye(Shape, size, side, o), x + side * o.apart, y, out, lift)
		if o.cheek ~= false then
			Brush.on(
				body,
				Brush.disc(Shape, size * 0.85, size * 0.55, o.cheek or 0xF28C8C, 8),
				x + side * (o.apart + size * 0.75),
				y - size * 0.95,
				out,
				lift
			)
		end
	end
	local low = y - (o.low or size * 1.05)
	local kind = o.mouth or "smile"
	local thing
	if kind == "laugh" then
		thing = Brush.mouth(Shape, size * 1.5, size * 0.95)
	elseif kind == "o" then
		thing = Brush.disc(Shape, size * 0.55, size * 0.7, Brush.INK, 9)
	elseif kind == "sad" then
		thing = Brush.line(Shape, {
			{ -size * 0.6, -size * 0.3 },
			{ 0, 0 },
			{ size * 0.6, -size * 0.3 },
		}, size * 0.12)
	elseif kind == "cat" then
		thing = Brush.line(Shape, {
			{ -size * 0.6, 0 },
			{ -size * 0.3, -size * 0.24 },
			{ 0, 0 },
			{ size * 0.3, -size * 0.24 },
			{ size * 0.6, 0 },
		}, size * 0.1)
	else
		thing = Brush.line(Shape, {
			{ -size * 0.6, 0 },
			{ 0, -size * 0.34 },
			{ size * 0.6, 0 },
		}, size * 0.12)
	end
	return Brush.on(body, thing, x, low, out, lift)
end

-- Points of a closed ring in the plane z = 0; bend(angle) -> radius, z.
function Brush.ring(count: number, bend: (number) -> (number, number?)): { { number } }
	local points = {}
	for i = 1, count do
		local a = (i - 1) / count * 2 * math.pi
		local r, z = bend(a)
		points[i] = { math.cos(a) * r, math.sin(a) * r, z or 0 }
	end
	return points
end

-- One flies upwards here, so one sees undersides, and the shade of this world is blue: what looks down gets warmer and brighter.
function Brush.lit(shape: Any, much: number?): Any
	local m = much or 1
	return shape:Paint(function(_, _, _, _, ny, _, colour)
		local k = math.clamp(0.35 - ny, 0, 1) * m
		if k <= 0 then
			return colour
		end
		local r, g, b = colour // 65536, colour // 256 % 256, colour % 256
		r = math.min(255, r * (1 + 0.42 * k) + 26 * k)
		g = math.min(255, g * (1 + 0.24 * k) + 14 * k)
		b = math.min(255, b * (1 + 0.16 * k) + 10 * k)
		return math.floor(r) * 65536 + math.floor(g) * 256 + math.floor(b)
	end)
end

--[[
	A thing in thick paint: flat colour, and all light and shadow in strokes, as a painter does it. One part.
	  strokes how many (50)      size  length of a stroke as a share of unit (0.26)      seed   unit
	  tones   { shadow, low, middle, light }: a stroke takes one by where it lies; without it, shades of the thing's own colour
	  accents a few odd strokes  mix   how much of the tone (0.75)     drips how many      ink  colours that get no stroke
	  flow    function(x, y, z, nx, ny, nz) -> dx, dy, dz        where function(x, y, z, nx, ny, nz, colour) -> boolean
	  keep    { { x, y, z, r }, ... }: no strokes there, so that a face stays clean
	face, late = shapes laid over it afterwards, without strokes.
]]
function Brush.paint(make: Any, shape: Any, more: any?, face: any?, late: any?): any
	local o = more or {}
	local Shape, Craft = make.Shape, make.Craft
	local mix, vary = Shape.Colour.mix, Shape.Colour.vary
	local ax, ay, az, bx, by, bz = shape:Bounds()
	local unit = o.unit or (bx - ax + by - ay + bz - az) / 3
	local seed, accents, tones = o.seed or 1, o.accents, o.tones
	local size = unit * (o.size or 0.26)
	local random = Shape.stream(seed * 11 + 2)
	local wave = 1.5 / unit
	shape:Lumps(unit * 0.01, unit * 0.3, seed)
	shape:Shade({
		top = 0.1,
		bottom = 0.1,
		hollow = 0.45,
		contact = 0.3,
		edge = 0.04,
		fall = 0.05,
		under = 0.5,
	})
	if tones and o.blotch ~= false then
		-- The ground under the strokes is dabbed too, never one flat colour.
		local fine = 7 / unit
		shape:Paint(function(x, y, z, nx, ny, nz, colour)
			local level = 0.5
				+ 0.36 * ny
				+ 0.16 * nx
				+ 0.08 * nz
				+ 0.75 * math.noise(x * fine, y * fine + seed, z * fine)
			return mix(colour, tones[math.clamp(math.ceil(level * #tones), 1, #tones)], o.mix or 0.75)
		end)
	end
	shape:Calm(0.5)
	local canvas = shape:Clone()
	local flow = o.flow
		or function(x, y, z, nx, _, nz)
			local turn = math.noise(x * wave, y * wave + seed, z * wave) * 3 + 0.5
			return -nz * math.cos(turn), -math.sin(turn), nx * math.cos(turn)
		end
	local spots = canvas:Spots(o.strokes or 50, seed, {
		where = function(x, y, z, nx, ny, nz)
			for _, k in o.keep or {} do
				if (x - k[1]) ^ 2 + (y - k[2]) ^ 2 + (z - k[3]) ^ 2 < k[4] * k[4] then
					return false
				end
			end
			return o.where == nil or o.where(x, y, z, nx, ny, nz)
		end,
	})
	for i, at in spots do
		local tone = at[7]
		local level = 0.5 + 0.42 * at[5] + 0.2 * at[4] + 0.1 * at[6] + 0.34 * (random() - 0.5)
		if accents and i % 6 == 3 then
			tone = mix(tone, accents[(i // 6) % #accents + 1], 0.85)
		elseif tones then
			tone = mix(tone, tones[math.clamp(math.ceil(level * #tones), 1, #tones)], o.mix or 0.75)
		else
			tone = vary(tone, (level - 0.45) * 2, 0.34)
		end
		local dx, dy, dz = flow(at[1], at[2], at[3], at[4], at[5], at[6])
		local far = math.max(math.sqrt(dx * dx + dy * dy + dz * dz), 1e-6)
		dx, dy, dz = dx / far, dy / far, dz / far
		local long, wide = size * (0.7 + 0.7 * random()), size * (0.27 + 0.16 * random())
		shape:Add(canvas
			:Strip(
				{ at[1] - dx * long / 2, at[2] - dy * long / 2, at[3] - dz * long / 2 },
				{ dx, dy, dz },
				long,
				function(share)
					return wide * (0.7 + 0.3 * math.sin(math.min(share * 2.2, 1) * 1.57)) * (1 - 0.3 * share)
				end,
				{
					cells = { 2, 3 },
					height = size * 0.07,
					ragged = 0.7,
					bristles = 0.2,
					colour = tone,
					turn = (random() - 0.5) * 1.3,
					seed = i + seed * 100,
				}
			)
			:Calm(0.35))
	end
	for i, at in
		canvas:Spots(o.drips or 0, seed + 3, {
			where = function(_, _, _, _, ny)
				return ny < -0.35
			end,
		})
	do
		shape:Add(
			Craft.Details.drip(unit * (0.12 + 0.16 * random()), unit * 0.018, vary(at[7], 0.6, 0.2), i),
			at[1],
			at[2] + unit * 0.01,
			at[3]
		)
	end
	if late then
		shape:Add(late)
	end
	Brush.lit(shape)
	if face then
		shape:Add(face)
	end
	return { Craft.piece(shape, "SmoothPlastic") }
end

-- The same thing before it is painted: linen, a wobbly line of pencil around it, hatching where its shadow will be.
function Brush.sketch(make: Any, shape: Any, more: any?, face: any?): any
	local o = more or {}
	local Shape = make.Shape
	local mix = Shape.Colour.mix
	local ax, ay, az, bx, by, bz = shape:Bounds()
	local unit = o.unit or (bx - ax + by - ay + bz - az) / 3
	shape:Paint(function(_, _, _, _, ny, _, colour)
		return mix(mix(Brush.LINEN, colour, 0.08), 0xE6DDDD, 0.35 * math.clamp(-ny, 0, 1))
	end)
	local canvas = shape:Clone()
	for i, at in
		canvas:Spots(o.hatch or 16, o.seed or 1, {
			where = function(_, _, _, nx, ny)
				return ny - nx * 0.6 < 0.2
			end,
		})
	do
		local long = unit * (0.16 + 0.05 * (i % 3))
		shape:Add(
			canvas
				:Strip(
					{ at[1] + long * 0.35, at[2] + long * 0.35, at[3] },
					{ -0.7, -0.7, 0.05 },
					long,
					unit * 0.014,
					{ cells = { 1, 3 }, height = 0, lift = unit * 0.008, colour = 0x77789A, seed = i }
				)
				:Calm(0.8)
		)
	end
	Brush.lit(shape, 0.9)
	shape:Hull(unit * (o.line or 0.011), Brush.PENCIL, { of = canvas, uneven = 0.9, below = 0.2 })
	if face then
		shape:Add(face)
	end
	return { make.Craft.piece(shape, "SmoothPlastic") }
end

-- A row of thick strokes that somebody has just laid down: a ribbon through points, streaks along it, ragged ends.
-- `points` { x, y, z }, `wide` across the plane given by up (default z).
function Brush.stroke(
	Shape: Any,
	points: { { number } },
	wide: number,
	thick: number,
	colours: { any },
	seed: number?
): Any
	local out = Shape.new()
	local count = #colours
	local random = Shape.stream(seed or 1)
	for k, colour in colours do
		local off = ((k - 0.5) / count - 0.5) * wide
		local list = {}
		local first = 1 + math.floor(random() * 1.6)
		local last = #points - math.floor(random() * 1.6)
		for i = first, last do
			local p = points[i]
			list[#list + 1] = { p[1], p[2], (p[3] or 0) + off }
		end
		local fat = thick * (0.75 + 0.5 * random())
		out:Add(Shape.tube(list, function(t)
			return (wide / count) * 0.62 * math.min(1, 0.3 + t * 5) * math.min(1, 0.25 + (1 - t) * 3)
		end, {
			sides = 5,
			smooth = 1,
			colour = colour,
			flat = fat / wide * count,
			up = Vector3.zAxis,
			soft = 180,
		}))
	end
	return out
end

-- The deer's antlers: two branches, 84 across, 86 high, joined at the origin; a round room of 27 studs around (0, 46) stays
-- free. In blossom or bare.
function Brush.antlers(make: Any, bloom: boolean): any
	local Shape = make.Shape
	local out = Shape.new()
	local buds = {}
	for _, side in { -1, 1 } do
		local function branch(points: { { number } }, from: number, to: number)
			local list = {}
			for i, p in points do
				list[i] = { side * p[1], p[2], p[3] }
			end
			out:Add(Shape.tube(list, function(t)
				return from + (to - from) * t
			end, { sides = 5, smooth = 1, colour = if bloom then 0x8A5A5E else 0xE6D6C0 }))
			table.insert(buds, list[#list])
			if #list > 3 then
				table.insert(buds, list[#list - 1])
			end
		end
		branch(
			{ { 3, 0, 0 }, { 17, 6, -3 }, { 33, 20, -2 }, { 41, 46, 0 }, { 36, 68, 3 }, { 26, 84, 6 } },
			3.6,
			1
		)
		branch({ { 30, 16, -2 }, { 46, 20, 4 }, { 56, 32, 6 } }, 2.2, 0.8)
		branch({ { 40, 42, 0 }, { 54, 50, -4 }, { 60, 64, -4 } }, 2, 0.8)
		branch({ { 37, 64, 3 }, { 48, 74, 6 }, { 50, 86, 6 } }, 1.8, 0.7)
	end
	if bloom then
		for i, at in buds do
			local size = 6.4 + 2.4 * (i % 3)
			local tone = ({ 0xFF9CC0, 0xFFD6E2, 0xF76E9E })[i % 3 + 1]
			for k = 0, 2 do
				local a = k * 2.1 + i
				out:Add(
					Shape.ball(size * (1 - 0.14 * k), if k == 0 then 2 else 1):Paint(tone),
					at[1] + math.cos(a) * size * 0.45 + (if at[1] > 0 then 2 else -2),
					at[2] + math.sin(a) * size * 0.4,
					at[3] + math.sin(a * 2) * size * 0.4
				)
			end
		end
	end
	return Brush.paint(make, out, {
		unit = 60,
		strokes = if bloom then 16 else 12,
		size = 0.14,
		drips = if bloom then 3 else 0,
		accents = if bloom then { 0xFFFFFF, 0xFFE9A8 } else { 0xC9A88A },
	})
end

return Brush
