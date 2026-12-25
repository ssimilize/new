--[[
	Goo: what the things of Jelly Lagoon have in common. A helper of the recipes in Kit/. `Shape` and `make` come from the recipe.

		Goo.clear(make, shape, solid?, options)   jelly one looks into: shell, and `solid` in it in a piece of its own
		Goo.glaze(make, shape, solid?, options)   the same light and gloss, but one piece one cannot look through: cheap
		Goo.deep(make, shape, solid?, options)    jelly light goes through: a clear skin over a deeper heart, two pieces { heart, skin }.
		                                          For what is large or stands near; the skin costs its triangles once more
		Goo.look(body, into, { x, y, apart, size, mood, ... })   a face on the skin of a body
		Goo.drip(Shape, r, long, colour)          hangs down from 0, with a heavy round end
		Goo.arc(points, bend)                     points of a closed ring in the plane z = 0
]]

type Any = any

local Goo = {}

Goo.INK, Goo.CREAM, Goo.CHEEK = 0x4A1658, 0xFFF6EC, 0xFF5F9E
Goo.TEAL, Goo.PINK, Goo.LIME, Goo.GOLD, Goo.GRAPE = 0x25E0D0, 0xFF4FA0, 0x9CFF5E, 0xFFB52E, 0x9A6BFF
Goo.RED, Goo.CARAMEL = 0xFF2E55, 0xC8642A

-- A flat disc that faces +z and is never shaded.
function Goo.disc(Shape: Any, width: number, height: number, colour: any, points: number?): Any
	local out = Shape.new()
	local count = points or 10
	local middle = out:Vertex(0, 0, 0)
	for i = 1, count do
		local a = i / count * 2 * math.pi
		out:Vertex(math.cos(a) * width / 2, math.sin(a) * height / 2, 0)
	end
	for i = 1, count do
		out:Triangle(middle, middle + i, middle + i % count + 1, Shape.Colour.of(colour), -1, 0)
	end
	return out:Calm(0.95)
end

-- A line through points { x, y }, flat, facing +z.
function Goo.line(Shape: Any, points: { { number } }, thick: number, colour: any?, fine: boolean?): Any
	local list = {}
	for i, p in points do
		list[i] = { p[1], p[2], p[3] or 0 }
	end
	return Shape.tube(list, function(share)
		return thick * (0.55 + 0.45 * math.sin(share * math.pi))
	end, {
		sides = if fine then 6 else 3,
		smooth = if fine then 4 else 2,
		colour = colour or Goo.INK,
		soft = 180,
	})
		:Calm(0.95)
		:Minor()
end

-- A round wet eye with two lights in it.
function Goo.eye(Shape: Any, size: number, white: boolean?, round: number?): Any
	local out = Shape.new()
	local fine = round or 14
	if white then
		out:Add(Goo.disc(Shape, size * 1.55, size * 1.75, 0xFFFFFF, fine))
	end
	out:Add(Goo.disc(Shape, size, size * 1.2, Goo.INK, fine), 0, 0, size * 0.05)
	out:Add(
		Goo.disc(Shape, size * 0.36, size * 0.4, 0xFFFFFF, round or 8),
		-size * 0.16,
		size * 0.24,
		size * 0.1
	)
	out:Add(
		Goo.disc(Shape, size * 0.16, size * 0.16, 0xFFFFFF, if round then 20 else 6),
		size * 0.2,
		-size * 0.24,
		size * 0.1
	)
	return out:Minor()
end

-- An eye that is a ball: white, a large iris, a pupil, two lights; for whoever is small but has to be alive. About 90 triangles.
function Goo.ball(Shape: Any, size: number, iris: number): Any
	local out = Shape.new()
	local function high(x: number, y: number): number
		return size * 0.3 * math.sqrt(math.max(0, 1 - (x / (size * 0.5)) ^ 2 - (y / (size * 0.56)) ^ 2))
	end
	local function spot(x: number, y: number, rx: number, ry: number, colour: number, up: number, n: number)
		local tint = Shape.Colour.of(colour)
		local middle = out:Vertex(x, y, high(x, y) + size * up * 1.2)
		for i = 1, n do
			local a = i / n * 2 * math.pi
			local px, py = x + math.cos(a) * rx, y + math.sin(a) * ry
			out:Vertex(px, py, high(px, py) + size * up)
		end
		for i = 1, n do
			out:Triangle(middle, middle + i, middle + i % n + 1, tint, -1, 0)
		end
	end
	local rim = Shape.Colour.of(Goo.INK)
	local n = 12
	local first = out:Vertex(0, 0, high(0, 0))
	for _, r in { 0.7, 1, 1.12 } do
		for i = 1, n do
			local a = i / n * 2 * math.pi
			local x, y = math.cos(a) * size * 0.5 * r, math.sin(a) * size * 0.56 * r
			out:Vertex(x, y, if r > 1 then -size * 0.16 else high(x, y))
		end
	end
	for i = 1, n do
		local k = i % n + 1
		out:Triangle(first, first + i, first + k, 0xFFFFFF, -1, 0)
		for ring = 0, 1 do
			local at = first + ring * n
			local tint = if ring == 0 then 0xFFFFFF else rim
			out:Triangle(at + i, at + n + i, at + n + k, tint, -1, 0)
			out:Triangle(at + i, at + n + k, at + k, tint, -1, 0)
		end
	end
	spot(0, -size * 0.02, size * 0.4, size * 0.45, iris, 0.02, 12)
	spot(0, 0, size * 0.29, size * 0.34, Goo.INK, 0.04, 10)
	spot(-size * 0.12, size * 0.17, size * 0.11, size * 0.12, 0xFFFFFF, 0.06, 6)
	spot(size * 0.13, -size * 0.15, size * 0.06, size * 0.06, 0xFFFFFF, 0.06, 5)
	return out:Calm(0.6):Minor()
end

-- Half a disc, flat side up, with a tongue.
function Goo.mouth(Shape: Any, width: number, tall: number): Any
	local out = Shape.new()
	local middle = out:Vertex(0, 0, 0)
	for i = 0, 8 do
		local a = math.pi + math.pi * i / 8
		out:Vertex(math.cos(a) * width / 2, math.sin(a) * tall, 0)
	end
	for i = 1, 8 do
		out:Triangle(middle, middle + i, middle + i + 1, Shape.Colour.of(Goo.INK), -1, 0)
	end
	out:Add(Goo.disc(Shape, width * 0.52, tall * 0.6, 0xFF7FA8, 8), 0, -tall * 0.62, width * 0.04)
	return out:Calm(0.95):Minor()
end

-- Puts a flat thing on the front of a body, turned with its skin there.
function Goo.on(body: Any, thing: Any, x: number, y: number, into: Any, lift: number?): Any
	local z, nx, ny, nz = body:Front(x, y)
	if z then
		local up = lift or 0.05
		into:Add(
			thing:Turn(-math.deg(math.asin(math.clamp(ny, -1, 1))), math.deg(math.atan2(nx, nz)), 0),
			x + nx * up,
			y + ny * up,
			z + nz * up
		)
	end
	return into
end

-- mood: "smile", "laugh", "sleep", "oh"; white = true gives whites to the eyes; round = 36 for what comes near the lens.
function Goo.look(body: Any, into: Any, Shape: Any, o: Any): Any
	local x, y, apart, size = o.x or 0, o.y, o.apart, o.size
	local lift = o.lift or size * 0.12
	for _, side in { -1, 1 } do
		local eye = if o.mood == "sleep"
			then Goo.line(Shape, {
				{ -size * 0.62, size * 0.1 },
				{ -size * 0.28, -size * 0.24 },
				{ size * 0.28, -size * 0.24 },
				{ size * 0.62, size * 0.1 },
			}, size * 0.12, nil, o.round ~= nil)
			else Goo.eye(Shape, size, o.white, o.round)
		Goo.on(body, eye, x + side * apart, y, into, lift)
		if o.cheeks ~= false then
			local cheek = Goo.disc(Shape, size * 0.95, size * 0.55, o.cheek or Goo.CHEEK, o.round or 8)
			Goo.on(
				body,
				if o.round then cheek:Plain("ball") else cheek:Minor(),
				x + side * apart * 1.62,
				y - size * 0.95,
				into,
				lift
			)
		end
	end
	local wide = o.wide or apart * 0.8
	local low = y - size * (o.low or 0.75)
	if o.mood == "laugh" then
		Goo.on(body, Goo.mouth(Shape, wide * 1.5, wide * 1.1), x, low, into, lift + (o.bulge or 0))
	elseif o.mood == "oh" then
		Goo.on(
			body,
			Goo.disc(Shape, wide * 0.7, wide * 0.95, Goo.INK, o.round or 10):Minor(),
			x,
			low - wide * 0.4,
			into,
			lift + (o.bulge or 0)
		)
	else
		Goo.on(
			body,
			Goo.line(Shape, {
				{ -wide * 0.5, 0 },
				{ -wide * 0.2, -wide * 0.24 },
				{ wide * 0.2, -wide * 0.24 },
				{ wide * 0.5, 0 },
			}, size * 0.11, nil, o.round ~= nil),
			x,
			low,
			into,
			lift
		)
	end
	return into
end

function Goo.arc(count: number, bend: (number) -> (number, number?)): { { number } }
	local points = {}
	for i = 1, count do
		local a = (i - 1) / count * 2 * math.pi
		local r, z = bend(a)
		points[i] = { math.cos(a) * r, math.sin(a) * r, z or 0 }
	end
	return points
end

function Goo.drip(Shape: Any, r: number, long: number, colour: any, sides: number?): Any
	return Shape.lathe({
		{ r * 2.3, 0 },
		{ r * 1.05, -long * 0.16 },
		{ r * 0.62, -long * 0.55 },
		{ r * 0.8, -long * 0.8 },
		{ r, -long + r * 0.6 },
		{ r * 0.66, -long - r * 0.35 },
		{ 0, -long - r * 0.7 },
	}, { sides = sides or 7, colour = colour, soft = 180, open = true })
end

-- Around the middle: fn(angle, index) for `count` things.
function Goo.around(count: number, fn: (number, number) -> (), from: number?)
	for i = 1, count do
		fn((i - 1) / count * 2 * math.pi + (from or 0), i)
	end
end

local function dressed(make: Any, shape: Any, options: Any): Any
	local o = table.clone(options or {})
	o.core = false
	o.bubbles = o.bubbles or 0
	o.gloss = o.gloss or 2
	return make.Craft.jelly(shape, o)
end

function Goo.clear(make: Any, shape: Any, solid: Any?, options: Any): Any
	local o = table.clone(options or {})
	o.clear = o.clear or 0.42
	local pieces = dressed(make, shape, o)
	if solid then
		pieces[2].shape:Add(solid)
	end
	return pieces
end

function Goo.glaze(make: Any, shape: Any, solid: Any?, options: Any): Any
	local pieces = dressed(make, shape, options)
	local all = pieces[1].shape
	all:Add(pieces[2].shape)
	if solid then
		all:Add(solid)
	end
	return { make.Craft.piece(all, "SmoothPlastic", { reflectance = 0.04 }) }
end

-- The same shape with some of its triangles.
local function sift(shape: Any, keep: (number) -> boolean): Any
	local out = shape:Clone()
	local f, c, k, g, o = {}, {}, {}, {}, {}
	for t = 1, #shape.o do
		if keep(t) then
			local n = #f
			for i = 1, 3 do
				f[n + i], c[n + i] = shape.f[t * 3 - 3 + i], shape.c[t * 3 - 3 + i]
			end
			table.insert(k, shape.k[t])
			table.insert(g, shape.g[t])
			table.insert(o, shape.o[t])
		end
	end
	out.f, out.c, out.k, out.g, out.o = f, c, k, g, o
	return out:Touch()
end

--[[
	The jelly of the land as the monsters have it (core/client/Critters/Stuffs, Of.jelly): at the edge one looks through the skin, in the
	middle at a deeper heart; the far side from the sun is the bright one; the sun's spot is the engine's own, so it wanders with
	the eye; small bubbles hang between the two. At night the heart shines by itself (`dusk`, World.Kit:Lit).
	  out     so much of the gap lies outside of the body (0); for a tube one flies through
	  shift   { x, y, z }: the heart is not thinner but lies so far beside the skin: for a wide sheet with a seam
	  gap     studs between skin and heart (0.055 of unit)       clear   of the skin (0.54)
	  deep    how much darker the heart is (0.36)                glow    colour that gathers at its foot
	  bubbles how many (7)      dusk   how strongly it shines at night (0.9), false = never
	  face    carved into the heart (Craft.Faces), its skin is drawn in around eyes and mouth so that nothing lies over them
	What `solid` has lies on the skin and belongs to the heart's piece. Gives the pieces, and what stands for the body when something is
	laid on it later.
]]
function Goo.deep(make: Any, shape: Any, solid: Any?, options: Any): (Any, Any)
	local o = options or {}
	local Shape, Colour = make.Shape, make.Shape.Colour
	local ax, ay, az, bx, by, bz = shape:Bounds()
	local unit = o.unit or (bx - ax + by - ay + bz - az) / 3
	local tall = math.max(by - ay, 1e-3)
	local gap = o.gap or unit * 0.055
	local glow = o.glow
	local lx, ly, lz = Shape.LIGHT[1], Shape.LIGHT[2], Shape.LIGHT[3]
	shape:Lumps(unit * (o.wobble or 0.005), unit * 0.5, o.seed or 1)
	-- Thin parts (soles, a badge) have no room for a heart: they stay whole, outside, and get no skin.
	local fit, thin = shape:Fit(), {}
	for p, part in fit do
		thin[p] = math.min(part.sx, part.sy, part.sz)
	end
	local skin: Any = sift(shape, function(t)
		return (thin[shape.o[t]] or math.huge) > gap * 2.6
	end)
	local heart = shape
	local out = o.out or 0
	if out > 0 then
		skin:Inflate(gap * out)
	end
	if o.shift then
		heart:Move(o.shift[1], o.shift[2], o.shift[3])
	else
		local reach = table.create(#heart.x, gap)
		for t = 1, #heart.o do
			local room = thin[heart.o[t]] or math.huge
			local own = if room > gap * 2.6 then math.min(gap * (1 - out), room * 0.24) else 0
			for i = t * 3 - 2, t * 3 do
				reach[heart.f[i]] = own
			end
		end
		local nx, ny, nz = heart:Smooth()
		local x, y, z = heart.x, heart.y, heart.z
		for i = 1, #x do
			x[i] -= nx[i] * reach[i]
			y[i] -= ny[i] * reach[i]
			z[i] -= nz[i] * reach[i]
		end
		heart:Touch()
	end
	local face = o.face and make.Craft.Faces.carve(heart, o.face)
	local function free(x: number, y: number, z: number): boolean
		return not face or face.free(x, y, z)
	end
	-- 0 far from eyes and mouth, 1 on them.
	local wide = (o.face and o.face.size or 0) * 0.55
	local function near(x: number, y: number, z: number): number
		if not face then
			return 0
		end
		local hits = if free(x, y, z) then 0 else 5
		for k = 1, 16 do
			local a, r = k * math.pi / 4, if k > 8 then wide else wide * 0.5
			if not free(x + math.cos(a) * r, y + math.sin(a) * r, z) then
				hits += 1
			end
		end
		return math.min(1, hits / 9)
	end
	if face then
		-- Around eyes and mouth the skin dives under the heart: the face looks out of it.
		local nx, ny, nz = skin:Smooth()
		local x, y, z = skin.x, skin.y, skin.z
		for i = 1, #x do
			local down = gap * 2.2 * near(x[i], y[i], z[i])
			x[i] -= nx[i] * down
			y[i] -= ny[i] * down
			z[i] -= nz[i] * down
		end
		-- And it has a hole where they are: a mouth is deeper than any skin.
		skin = sift(skin, function(t)
			local a, b, c = skin.f[t * 3 - 2], skin.f[t * 3 - 1], skin.f[t * 3]
			return free((x[a] + x[b] + x[c]) / 3, (y[a] + y[b] + y[c]) / 3, (z[a] + z[b] + z[c]) / 3)
		end)
	end
	local deep = o.deep or 0.36
	heart:Paint(function(x, y, z, nx, ny, nz, colour)
		local high = math.clamp((y - ay) / tall, 0, 1)
		local through = math.clamp(0.5 - 0.5 * (nx * lx + ny * ly + nz * lz), 0, 1)
		local low = Colour.mix(Colour.light(colour, 0.12), glow or colour, 0.5)
		-- Bare skin of the heart, around the face, is as light as what lies under the clear skin.
		return Colour.mix(
			Colour.dark(colour, deep * (1 - 0.7 * near(x, y, z))),
			low,
			math.clamp(0.95 - high * 1.5, 0, 1) * 0.8 + through * 0.2
		)
	end)
	heart:Shade({ top = 0.2, bottom = 0, hollow = 0.3, contact = 0.1, fall = 0 })
	local many = o.bubbles or 7
	if many > 0 then
		local bubble = Shape.ball(1, 1):Paint(0xFFFFFF):Soft(180):Minor()
		local random = Shape.stream((o.seed or 1) * 13 + 3)
		for _, at in heart:Spots(many, (o.seed or 1) + 5, { where = free }) do
			local size = gap * (0.35 + 0.6 * random())
			local out = size * 0.5 + (gap - size) * random()
			heart:Place(
				bubble,
				size,
				at[1] + at[4] * out,
				at[2] + at[5] * out,
				at[3] + at[6] * out,
				1,
				0,
				0,
				0,
				1,
				0,
				0,
				0,
				1
			)
		end
	end
	if face then
		face.finish(heart)
	end
	skin:Paint(function(_, y, _, nx, ny, nz, colour)
		local through = math.clamp(0.5 - 0.5 * (nx * lx + ny * ly + nz * lz), 0, 1)
		local low = math.clamp(0.7 - (y - ay) / tall * 1.4, 0, 1)
		return Colour.mix(
			Colour.light(colour, 0.04 + 0.26 * through ^ 1.5),
			glow or Colour.light(colour, 0.3),
			low * 0.3
		)
	end)
	if solid then
		heart:Add(solid)
	end
	local pieces: Any = {
		make.Craft.piece(
			heart,
			"SmoothPlastic",
			{ reflectance = 0.03, dusk = o.dusk ~= false and (o.dusk or 0.9) or nil }
		),
		make.Craft.piece(skin, "SmoothPlastic", {
			transparency = o.clear or 0.54,
			reflectance = 0.05,
			tile = "jelly",
			unit = unit,
		}),
	}
	local on = {
		Front = function(_, x: number, y: number)
			local a, ax_, ay_, az_ = skin:Front(x, y)
			local b, bx_, by_, bz_ = heart:Front(x, y)
			if a and (not b or a > b) then
				return a, ax_, ay_, az_
			end
			return b, bx_, by_, bz_
		end,
		Add = function(_, ...)
			return heart:Add(...)
		end,
	}
	return pieces, on
end

return Goo
