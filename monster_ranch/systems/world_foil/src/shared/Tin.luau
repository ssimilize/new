--[[
	Tin: what the things of Foil Fair have in common: printed faces as on a balloon from a fair, sausages of a balloon
	artist, strings, rows of lamps. A helper of the recipes in Kit/. `Shape` and `Craft` come from `make`.
]]

type Any = any

local Tin = {}

-- Few colours, so that the night stays a night: gold and cream for what was built, two blues for what lies in shadow, pink
-- only for whoever is alive.
Tin.GOLD, Tin.CREAM, Tin.PINK, Tin.SILVER = 0xFFC537, 0xFFF4DE, 0xFF4FA8, 0xE6EEF9
Tin.SKY, Tin.BLUE, Tin.ORANGE, Tin.RED = 0xA9C6FF, 0x6E8BFF, 0xFFA63A, 0xFF5470
Tin.INK, Tin.WARM = 0x1A0F42, 0xFFF1B8

-- A flat disc that faces +z.
function Tin.disc(Shape: Any, wide: number, high: number, colour: any, points: number?): Any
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
function Tin.line(Shape: Any, points: { { number } }, thick: number, colour: any?): Any
	local list = {}
	for i, p in points do
		list[i] = { p[1], p[2], p[3] or 0 }
	end
	return Shape.tube(list, function(share)
		return thick * (0.5 + 0.5 * math.sin(share * math.pi))
	end, { sides = 4, smooth = 2, colour = colour or Tin.INK, soft = 180 })
		:Calm(0.95)
		:Minor()
end

-- Puts a flat thing on the front of a body, turned with its skin.
function Tin.on(body: Any, thing: Any, x: number, y: number, into: Any, lift: number?): Any
	local z, nx, ny, nz = body:Front(x, y)
	if z then
		local off = lift or 0.05
		local turn = math.deg(math.atan2(nx, nz))
		local tilt = -math.deg(math.asin(math.clamp(ny, -1, 1)))
		into:Add(thing:Turn(tilt, turn, 0), x + nx * off, y + ny * off, z + nz * off)
	end
	return into
end

-- A printed eye: deep, wet, two lights in it and lashes. look = { x, y } -1 to 1. mood: nil, "shut", "cross", "wide".
function Tin.eye(Shape: Any, size: number, side: number, options: any?): Any
	local o = options or {}
	local out = Shape.new()
	if o.mood == "shut" then
		out:Add(
			Tin.line(
				Shape,
				{ { -size * 0.5, size * 0.1 }, { 0, -size * 0.25 }, { size * 0.5, size * 0.1 } },
				size * 0.11
			)
		)
		return out
	end
	local look = o.look or { 0, 0 }
	if o.mood == "wide" then
		out:Add(Tin.disc(Shape, size * 1.25, size * 1.5, Tin.INK, 14))
		out:Add(Tin.disc(Shape, size * 1.08, size * 1.32, 0xFFFFFF, 14), 0, 0, size * 0.04)
		out:Add(
			Tin.disc(Shape, size * 0.55, size * 0.7, Tin.INK, 10),
			look[1] * size * 0.2,
			look[2] * size * 0.24,
			size * 0.08
		)
	else
		out:Add(Tin.disc(Shape, size, size * 1.3, Tin.INK, 14))
		out:Add(Tin.disc(Shape, size * 0.7, size * 0.5, o.iris or 0x7A4BE0, 10), 0, -size * 0.32, size * 0.03)
	end
	out:Add(
		Tin.disc(Shape, size * 0.38, size * 0.44, 0xFFFFFF, 8),
		-size * 0.14 + look[1] * size * 0.16,
		size * 0.26 + look[2] * size * 0.12,
		size * 0.12
	)
	out:Add(Tin.disc(Shape, size * 0.16, size * 0.18, 0xFFFFFF, 6), size * 0.2, -size * 0.18, size * 0.12)
	if o.mood == "cross" then
		out:Add(
			Shape.box(Vector3.new(size * 1.5, size * 0.34, size * 0.2), { colour = Tin.INK })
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
			out:Add(Tin.line(Shape, {
				{ x * size * 0.46, y * size * 0.62 },
				{ x * size * 0.78, y * size * 0.9 + size * 0.08 },
			}, size * 0.08))
		end
	end
	return out
end

-- A laughing mouth with a tongue, `wide` across, down from y = 0.
function Tin.mouth(Shape: Any, wide: number, tall: number): Any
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
	bowl(wide, tall, Tin.INK, 0)
	bowl(wide * 0.62, tall * 0.55, 0xFF5E8E, 0.03 * wide)
	return out:Calm(0.95):Minor()
end

--[[
	A whole face on the front of a body: two eyes, cheeks, a mouth.
	{ x, y = middle between the eyes, apart, size, mouth = "smile" | "laugh" | "o" | "sad" | "cat", low, mood, look, iris }
]]
function Tin.face(Shape: Any, body: Any, o: any): Any
	local out = Shape.new()
	local size, x, y = o.size, o.x or 0, o.y
	local lift = o.lift or size * 0.13
	for _, side in { -1, 1 } do
		Tin.on(body, Tin.eye(Shape, size, side, o), x + side * o.apart, y, out, lift)
		if o.cheek ~= false then
			Tin.on(
				body,
				Tin.disc(Shape, size * 0.85, size * 0.55, o.cheek or 0xFF7FB6, 8),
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
		thing = Tin.mouth(Shape, size * 1.5, size * 0.95)
	elseif kind == "o" then
		thing = Tin.disc(Shape, size * 0.55, size * 0.7, Tin.INK, 9)
	elseif kind == "sad" then
		thing = Tin.line(Shape, {
			{ -size * 0.6, -size * 0.3 },
			{ 0, 0 },
			{ size * 0.6, -size * 0.3 },
		}, size * 0.12)
	elseif kind == "cat" then
		thing = Tin.line(Shape, {
			{ -size * 0.6, 0 },
			{ -size * 0.3, -size * 0.24 },
			{ 0, 0 },
			{ size * 0.3, -size * 0.24 },
			{ size * 0.6, 0 },
		}, size * 0.1)
	else
		thing = Tin.line(Shape, {
			{ -size * 0.6, 0 },
			{ 0, -size * 0.34 },
			{ size * 0.6, 0 },
		}, size * 0.12)
	end
	return Tin.on(body, thing, x, low, out, lift)
end

-- One sausage of a balloon artist from a to b, pinched at both ends.
function Tin.sausage(Shape: Any, a: { number }, b: { number }, thick: number, colour: any, more: any?): Any
	local o = more or {}
	local mid = o.bow or { 0, 0, 0 }
	return Shape.tube({
		a,
		{ (a[1] + b[1]) / 2 + mid[1], (a[2] + b[2]) / 2 + mid[2], (a[3] + b[3]) / 2 + mid[3] },
		b,
	}, function(t)
		return thick * math.max(0.24, math.sin(math.clamp(t, 0.02, 0.98) * math.pi) ^ 0.36)
	end, { sides = o.sides or 8, smooth = o.smooth or 2, colour = colour, soft = 180 })
end

-- Points of a closed ring in the plane z = 0; bend(angle) -> radius, z.
function Tin.ring(count: number, bend: (number) -> (number, number?)): { { number } }
	local points = {}
	for i = 1, count do
		local a = (i - 1) / count * 2 * math.pi
		local r, z = bend(a)
		points[i] = { math.cos(a) * r, math.sin(a) * r, z or 0 }
	end
	return points
end

-- Lamps on points, all in one shape (one part). Kept small: 20 triangles each.
function Tin.lamps(Shape: Any, points: { { number } }, size: number, colours: { any }): Any
	local bulb = Shape.ball(size, if size < 3 then 0 else 1):Soft(180) -- small ones are only a point of light
	local out = Shape.new()
	for i, p in points do
		out:Add(bulb:Clone():Paint(colours[(i - 1) % #colours + 1]), p[1], p[2], p[3])
	end
	return out:Minor()
end

-- Balloon skin without a seam: the gloss of a mirror and nothing else. For animals and round things.
function Tin.skin(make: Any, shape: Any, more: any?): any
	local o = more or {}
	return make.Craft.foil(shape, {
		unit = o.unit,
		seam = if o.seam == nil then false else o.seam,
		wrinkles = o.wrinkles or 0,
		fine = o.fine or 9,
		gloss = o.gloss or 3,
		rim = o.rim,
		seed = o.seed,
		sky = o.sky,
		deep = o.deep,
	})
end

-- The skin of everything small or many: no cuts, only light from above, a deep belly, a warm glow of the fair from below.
-- Half the triangles of `skin`, and round also where the form is coarse. gloss = how many windows of light, unit = its size.
function Tin.sheen(make: Any, shape: Any, more: any?): any
	local o = more or {}
	local Shape = make.Shape
	local mix = Shape.Colour.mix
	-- Violet makes mud of yellow and green: these darken in their own way.
	local shades = {}
	local function shade(colour: number): number
		local found = shades[colour]
		if not found then
			local r, g, b = colour // 65536, colour // 256 % 256, colour % 256
			found = if r > 230
					and g > 130
					and b < 130
				then 0xFF8A2E
				elseif b > r + 40 then 0x24308C
				else 0x7A2A9C
			shades[colour] = found
		end
		return found
	end
	shape:Soft(o.soft or 180)
	shape:Paint(function(_, _, _, nx, ny, nz, colour)
		local up = ny + 0.25 * nx + 0.12 * nz
		if up > 0.25 then
			return mix(colour, 0xFFFFFF, 0.5 * math.clamp((up - 0.25) / 0.75, 0, 1))
		elseif up > -0.35 then
			return mix(colour, shade(colour), 0.34 * math.clamp((0.25 - up) / 0.6, 0, 1))
		end
		return mix(mix(colour, shade(colour), 0.34), 0xFFD2C4, 0.34 * math.clamp((-0.35 - up) / 0.65, 0, 1))
	end)
	-- Large folds, as on something blown up tight; small ones would be a thing crumpled by hand.
	return { make.Craft.piece(shape, "Foil", { reflectance = 0.14, grain = o.grain or 2.8 }) }
end

-- A window of light on a skin: an oval and a dot. Goes to the prints, not into the skin.
function Tin.glint(Shape: Any, body: Any, x: number, y: number, size: number, into: Any): Any
	Tin.on(body, Tin.disc(Shape, size * 0.5, size, 0xFFFFFF, 8):Turn(0, 0, -34), x, y, into, size * 0.06)
	Tin.on(
		body,
		Tin.disc(Shape, size * 0.26, size * 0.3, 0xFFFFFF, 6),
		x + size * 0.42,
		y + size * 0.62,
		into,
		size * 0.06
	)
	return into
end

-- Pieces with a face (or anything printed, unlit) and lamps added.
function Tin.with(make: Any, pieces: any, face: any?, light: any?): any
	if face then
		-- Its own piece: ink on foil would shine like foil.
		table.insert(pieces, make.Craft.piece(face, "SmoothPlastic"))
	end
	if light then
		table.insert(pieces, make.Craft.piece(light, "Neon", { light = true }))
	end
	return pieces
end

return Tin
