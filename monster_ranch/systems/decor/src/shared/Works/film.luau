-- Decor of Film City: a cartoon of 1930, black, grey, cream and one gold thing. What each does: src/client/Acts/film.luau.
-- Every body is drawn here (draw): flat greys, light melted in, a clean line around: ink around what is pale, cream around black.
local Bits = require(script.Parent.Parent.Bits)

local INK, COAL, DARK, MID, LIGHT, PALE, PAPER =
	0x131316, 0x2B2B31, 0x505058, 0x8E8B86, 0xBFBAB0, 0xE4DFD3, 0xFFFBF0

local function star(make)
	return { landmark = true, make = make }
end

-- The gold of the world, a little warmer: the light of the sky takes the red out of it.
local function goldOf(make)
	return make.Shape.Colour.mix(make.colours.accent, 0xFFA61C, 0.45)
end

-- How bright the colour of a body is on the whole: 0 to 1.
local function level(Shape, shape)
	local sum = 0
	for _, colour in shape.c do
		sum += Shape.Colour.bright(colour)
	end
	return sum / math.max(#shape.c, 1)
end

-- Draws one body. rim = thickness of its line (0 = none), line = its colour, soft = from which angle an edge is hard.
local function draw(make, shape, options)
	local o = options or {}
	local Shape = make.Shape
	local mix = Shape.Colour.mix
	local gold = Shape.Colour.of(goldOf(make))
	local line = o.line or (if level(Shape, shape) > 0.36 then INK else PAPER)
	shape:Soft(o.soft or 60)
	local plain = shape:Clone()
	shape:Paint(function(_, _, _, nx, ny, nz, colour)
		local light = 0.62 * ny - 0.4 * nx + 0.3 * nz
		if light > 0.25 then
			return mix(
				colour,
				if colour == gold then 0xFFF3C0 else PAPER,
				0.3 * math.min(1, (light - 0.25) / 0.6)
			)
		end
		return mix(
			colour,
			if colour == gold then 0xB5601A else INK,
			0.42 * math.clamp((0.1 - light) / 0.8, 0, 1)
		)
	end)
	shape:Calm(o.calm or 0.85)
	-- Small things go without: twice the triangles for a line nobody sees.
	if (o.rim or 0.1) > 0.052 then
		shape:Hull(o.rim or 0.1, line, { of = plain, uneven = 0.12, below = 0.1 })
	end
	return shape
end

-- Everything on one part; `glow` = a shape that shines.
local function whole(make, body, glow)
	local pieces = { make.Craft.piece(body, "SmoothPlastic") }
	if glow then
		table.insert(pieces, make.Craft.piece(glow, "Neon", { light = true }))
	end
	return pieces
end

-- Leaves out the triangles for which `hidden(x, y, z)` of their middle is true.
local function drop(shape, hidden)
	local x, y, z, f, c = shape.x, shape.y, shape.z, shape.f, shape.c
	local each = { shape.k, shape.g, shape.o }
	local n = 0
	for t = 1, #f // 3 do
		local a = t * 3 - 2
		local i, j, k = f[a], f[a + 1], f[a + 2]
		if not hidden((x[i] + x[j] + x[k]) / 3, (y[i] + y[j] + y[k]) / 3, (z[i] + z[j] + z[k]) / 3) then
			local to = n * 3 + 1
			f[to], f[to + 1], f[to + 2] = i, j, k
			c[to], c[to + 1], c[to + 2] = c[a], c[a + 1], c[a + 2]
			n += 1
			for _, list in each do
				list[n] = list[t]
			end
		end
	end
	for at = #f, n * 3 + 1, -1 do
		f[at], c[at] = nil, nil
	end
	for _, list in each do
		for at = #list, n + 1, -1 do
			list[at] = nil
		end
	end
	return shape
end

-- A pot without extra rounds, the shading makes it smooth; and without its floor (floor = true: with it).
local function pot(Shape, profile, colour, sides, more)
	local options = more or {}
	options.smooth = options.smooth or 0
	local last, low = profile[#profile], math.huge
	for _, p in profile do
		low = math.min(low, p[2])
	end
	if last[1] == 0 and last[2] == low and not options.floor then
		return Bits.open(
			Shape,
			{ table.unpack(profile, 1, #profile - 1) },
			colour,
			sides,
			options.smooth,
			options
		)
	end
	return Bits.pot(Shape, profile, colour, sides, options)
end

-- A bendy limb of rubber. Its ends are inside other things: no lids (ends = true: with them).
local function hose(Shape, points, r, colour, sides, ends)
	return Shape.tube(points, r or 0.24, {
		sides = math.min(sides or 6, 7),
		smooth = if #points > 3 then 3 else 4,
		cap = "round",
		open = not ends,
		colour = colour or INK,
		soft = 180,
	})
end

-- A shoe too big for its leg; the pale sole is its outline. Its heel at the origin, toe along +z.
local function shoe(make, size, colour)
	local Shape = make.Shape
	local out =
		Shape.ball(Vector3.new(size * 0.96, size * 0.8, size * 1.5), 3, 2.2):Paint(colour or INK):Soft(180)
	-- Thick at the toe, slim at the heel.
	out:Warp(function(x, y, z)
		local toe = math.clamp(z / size + 0.5, 0, 1)
		return x * (0.72 + 0.32 * toe), y * (0.78 + 0.26 * toe), z
	end):Calm(0.6)
	out:Move(0, size * 0.44, size * 0.24)
	drop(out, function(_, y)
		return y < size * 0.13
	end)
	out:Add(
		pot(Shape, {
				{ size * 0.4, size * 0.26 },
				{ size * 0.53, size * 0.2 },
				{ size * 0.56, size * 0.08 },
				{ size * 0.5, 0 },
			}, PALE, 12, { open = true })
			:Scale(1, 1, 1.55)
			:Soft(180)
			:Calm(0.8)
			:Minor(),
		0,
		0,
		size * 0.26
	)
	out:Add(
		Bits.disc(Shape, size * 0.15, size * 0.34, PAPER, 8):Turn(-50, -20, -35),
		-size * 0.24,
		size * 0.75,
		size * 0.66
	)
	return out
end

-- A white glove, fingers up, its palm away from the viewer; way = -1 for the other hand.
local function glove(make, size, way)
	local Shape = make.Shape
	local out = Shape.ball(Vector3.new(size * 0.64, size * 0.62, size * 0.36), 2, 2.4):Move(0, size * 0.42, 0)
	for i = -1, 1 do
		-- Fingers like sausages, open where they grow from the hand.
		out:Add(
			pot(Shape, {
				{ 0, size * (0.56 - 0.05 * i * i) },
				{ size * 0.1, size * (0.48 - 0.05 * i * i) },
				{ size * 0.125, size * 0.3 },
				{ size * 0.09, 0 },
				{ 0, 0 },
			}, PAPER, 5):Turn(0, 0, -17 * i),
			i * size * 0.15,
			size * 0.56,
			0
		)
	end
	out:Add(
		pot(Shape, {
			{ 0, size * 0.44 },
			{ size * 0.1, size * 0.36 },
			{ size * 0.115, size * 0.2 },
			{ size * 0.08, 0 },
			{ 0, 0 },
		}, PAPER, 5):Turn(0, 0, -48),
		size * 0.2,
		size * 0.3,
		size * 0.03
	)
	out:Paint(0xFFFFFF)
	draw(make, out, { rim = 0, soft = 180, line = INK })
	out:Hull(size * 0.04, INK, { uneven = 0 })
	out:Add(
		Shape.ball(Vector3.new(size * 0.6, size * 0.22, size * 0.46), 1):Paint(0xFFFFFF):Soft(180):Calm(0.7),
		0,
		size * 0.06,
		0
	)
	for k = -1, 1 do
		out:Add(
			Bits.disc(Shape, size * 0.04, size * 0.2, INK, 4):Turn(8, 0, 0),
			k * size * 0.12,
			size * 0.44,
			size * (0.19 - 0.02 * k * k)
		)
	end
	if way == -1 then
		out:Mirror("x")
	end
	return out:Minor()
end

-- A light on something wet and black: a long stroke and a short one beside it.
local function shine(Shape, size, turn)
	local out = Bits.disc(Shape, size * 0.24, size, PAPER, 10)
	out:Add(Bits.disc(Shape, size * 0.16, size * 0.5, PAPER, 8), size * 0.3, size * 0.12, 0)
	return out:Turn(0, 0, turn or -35)
end

--[[
	A pair of pie-cut eyes that touch, facing +z, `size` = width of one.
	  look  degrees: where the missing slice points (-40)     lid  0 to 1: how far the lids are down, and tilt = how angry
	  lash = true     shut = true: two happy bows     apart  as a share of size (0.9)
]]
local function eyes(make, size, options)
	local o = options or {}
	local Shape = make.Shape
	local out = Shape.new()
	for _, side in { -1, 1 } do
		local x = side * size * (o.apart or 0.9) / 2
		if o.shut then
			out:Add(Bits.arc(Shape, size * 0.72, size * 0.4, size * 0.15, o.ink or INK), x, -size * 0.1, 0)
			continue
		end
		local grow = if o.odd and side > 0 then 1.22 else 1
		out:Add(
			make.Craft.Details.eye(size * grow, { look = o.look or -40, ink = INK, white = 0xFFFFFF }),
			x * (if o.odd then 1.08 else 1),
			0,
			side * 0.004
		)
		if o.lid then
			-- A lid: the upper slice of the eye in grey, a line along its edge.
			local lid = Shape.new()
			local w, h = size * grow * 0.42, size * grow * 0.6
			local cut = h * (1 - 2 * o.lid)
			local slope = (o.tilt or 0) * -side
			local rim = {}
			for i = 0, 10 do
				local a = i / 10 * math.pi
				rim[i + 1] =
					{ math.cos(a) * w, math.max(math.sin(a) * h, cut + slope * math.cos(a) * w), size * 0.11 }
			end
			local foot = {}
			for i = 0, 10 do
				local px = rim[i + 1][1]
				foot[i + 1] = { px, math.min(cut + slope * px, rim[i + 1][2]), size * 0.11 }
			end
			for i = 1, 10 do
				local a, b, c, d = rim[i], rim[i + 1], foot[i + 1], foot[i]
				if a[2] - d[2] > 0.01 * size or b[2] - c[2] > 0.01 * size then
					local p, q = lid:Vertex(a[1], a[2], a[3]), lid:Vertex(b[1], b[2], b[3])
					local r, s = lid:Vertex(c[1], c[2], c[3]), lid:Vertex(d[1], d[2], d[3])
					if b[2] - c[2] > 0.01 * size then
						lid:Triangle(p, q, r, o.skin or LIGHT, -1, 0)
					end
					if a[2] - d[2] > 0.01 * size then
						lid:Triangle(p, r, s, o.skin or LIGHT, -1, 0)
					end
				end
			end
			lid:Add(Bits.line(Shape, {
				{ -w * 1.08, cut - slope * w, size * 0.13 },
				{ 0, cut, size * 0.13 },
				{ w * 1.08, cut + slope * w, size * 0.13 },
			}, size * 0.1, INK))
			out:Add(lid:Calm(0.95):Minor(), x * (if o.odd then 1.08 else 1), 0, 0)
		end
		if o.lash then
			for i = 0, 2 do
				local a = math.rad(42 + 26 * i)
				local cx, cy = side * math.cos(a), math.sin(a)
				out:Add(
					Bits.line(Shape, {
						{ cx * size * 0.42, cy * size * 0.58 },
						{ cx * size * 0.66 + side * size * 0.04, cy * size * 0.82 },
					}, size * 0.075, o.ink or INK),
					x,
					0,
					0.02
				)
			end
		end
	end
	return out:Minor()
end

-- An open mouth in greys: a round grin with teeth and a tongue, its upper lip at y = 0.
local function grin(Shape, wide, tall, options)
	local o = options or {}
	local out = Shape.new()
	local count = 16
	local function bowl(w, h, colour, z, dy)
		local middle = out:Vertex(0, dy - h * 0.4, z)
		for i = 0, count do
			local a = math.pi + math.pi * i / count
			local c, s = math.cos(a), math.sin(a)
			-- The lip bends up at the corners.
			out:Vertex(math.sign(c) * math.abs(c) ^ 0.8 * w / 2, dy + s * h + 0.16 * h * c * c, z)
		end
		for i = 1, count do
			out:Triangle(middle, middle + i, middle + i + 1, colour, -1, 0)
		end
		out:Triangle(middle, middle + count + 1, middle + 1, colour, -1, 0)
	end
	local edge = math.min(wide, tall) * 0.12
	bowl(wide + edge * 2, tall + edge * 2, INK, 0, edge)
	bowl(wide, tall, 0x34343A, wide * 0.02, 0)
	out:Add(Bits.disc(Shape, wide * 0.52, tall * 0.5, 0xA39E95, 14), 0, -tall * 0.68, wide * 0.035)
	if o.teeth ~= false then
		local w, h = wide * 0.8, tall * 0.26
		local first = out:Vertex(-w / 2, tall * 0.05, wide * 0.05)
		out:Vertex(w / 2, tall * 0.05, wide * 0.05)
		out:Vertex(w * 0.42, -h, wide * 0.05)
		out:Vertex(-w * 0.42, -h, wide * 0.05)
		out:Triangle(first, first + 3, first + 2, PAPER, -1, 0)
		out:Triangle(first, first + 2, first + 1, PAPER, -1, 0)
	end
	return out:Calm(0.95):Minor()
end

-- A pale mask for a black face: two humps above, round cheeks below.
local function mask(Shape, w, h, colour)
	local out = Shape.new()
	local middle = out:Vertex(0, -h * 0.05, 0)
	local count = 32
	for i = 1, count do
		local a = i / count * 2 * math.pi
		local s, c = math.sin(a), math.cos(a)
		local x = math.sign(c) * math.abs(c) ^ 0.72 * w / 2
		local y = math.sign(s) * math.abs(s) ^ 0.72 * h / 2
		if s > 0 then
			y -= h * 0.17 * math.exp(-(x / (w * 0.12)) ^ 2)
			x *= 0.94
		end
		out:Vertex(x, y, 0)
	end
	for i = 1, count do
		out:Triangle(middle, middle + i, middle + i % count + 1, colour or PAPER, -1, 0)
	end
	return out:Calm(0.95):Minor()
end

-- Dots of the printer: the second tone of every large face. `rows` of dots that shrink from left to right.
local function dots(Shape, w, h, cols, rows, size, colour, slant)
	local out = Shape.new()
	for c = 0, cols - 1 do
		for r = 0, rows - 1 do
			local s = size * (1 - 0.7 * c / math.max(cols - 1, 1))
			out:Add(
				Bits.disc(Shape, s, s, colour or MID, 6),
				(c / math.max(cols - 1, 1) - 0.5) * w,
				((r + 0.5 * (c % 2)) / math.max(rows - 0.5, 1) - 0.5) * h + (slant or 0) * c,
				0
			)
		end
	end
	return out
end

-- A bow tie, facing +z. In gold on most.
local function tie(make, size, colour)
	local Shape = make.Shape
	local out = Shape.new()
	for _, side in { -1, 1 } do
		out:Add(Shape.slab(
			Shape.Outline.smooth({
				{ side * size * 0.06, size * 0.1 },
				{ side * size * 0.42, size * 0.3 },
				{ side * size * 0.52, 0 },
				{ side * size * 0.42, -size * 0.3 },
				{ side * size * 0.06, -size * 0.1 },
			}, 2),
			size * 0.2,
			{ colour = colour }
		))
	end
	out:Add(Shape.ball(Vector3.new(size * 0.26, size * 0.32, size * 0.3), 1):Paint(colour))
	return draw(make, out, { rim = size * 0.045 }):Minor()
end

-- A hat with a band; its brim stands on the origin. kind = "top" or "bowler".
local function hat(make, r, band, kind)
	local Shape = make.Shape
	local out = if kind == "bowler"
		then pot(Shape, {
			{ 0, 1.25 * r },
			{ 0.55 * r, 1.12 * r },
			{ 0.85 * r, 0.75 * r },
			{ 0.88 * r, 0.2 * r },
			{ 1.3 * r, 0.24 * r },
			{ 1.36 * r, 0.12 * r },
			{ 1.2 * r, 0 },
			{ 0, 0 },
		}, INK, 15, { smooth = 0 })
		else pot(Shape, {
			{ 0, 1.62 * r },
			{ 0.92 * r, 1.6 * r },
			{ 0.8 * r, 0.8 * r },
			{ 0.8 * r, 0.16 * r },
			{ 1.3 * r, 0.2 * r },
			{ 1.36 * r, 0.1 * r },
			{ 1.2 * r, 0 },
			{ 0, 0 },
		}, INK, 15, { smooth = 0 })
	draw(make, out, { rim = 0.07 * r })
	out:Add(
		Bits.open(
			Shape,
			{ { 0.84 * r, 0.56 * r }, { 0.9 * r, 0.52 * r }, { 0.92 * r, 0.24 * r }, { 0.84 * r, 0.2 * r } },
			band,
			15,
			0
		)
			:Calm(0.7)
			:Minor()
	)
	if kind == "bowler" then
		out:Add(shine(Shape, 0.42 * r, -14):Turn(-18, -24, 0), -0.36 * r, 0.82 * r, 0.76 * r)
	else
		out:Add(shine(Shape, 0.5 * r, -8):Turn(0, -20, 0), -0.36 * r, 1.12 * r, 0.8 * r)
	end
	return out
end

-- A wheel with spokes that show it turns, around x; its middle at the origin.
local function wheel(make, r, wide, tone, side)
	local Shape = make.Shape
	local out = pot(Shape, {
		{ 0, wide / 2 },
		{ r * 0.92, wide / 2 },
		{ r, wide * 0.3 },
		{ r, -wide * 0.3 },
		{ r * 0.92, -wide / 2 },
		{ 0, -wide / 2 },
	}, tone, 14, { floor = true })
	draw(make, out, { rim = 0.05 })
	for _, way in { -1, 1 } do
		if side and way ~= -side then
			continue
		end
		local face = Bits.disc(Shape, r * 1.5, r * 1.5, if level(Shape, out) > 0.3 then COAL else PALE, 12)
		for i = 0, 3 do
			face:Add(Bits.disc(Shape, r * 0.17, r * 1.44, tone, 4):Turn(0, 0, i * 45), 0, 0, 0.012)
		end
		face:Add(Bits.disc(Shape, r * 0.5, r * 0.5, tone, 8), 0, 0, 0.024)
		out:Add(face:Turn(-90 * way, 0, 0), 0, way * (wide / 2 + 0.02), 0)
	end
	return out:Turn(0, 0, 90)
end

return {
	-- A film camera on legs. It has to have everybody in the picture.
	["film/decor_camera"] = function(make)
		local Shape = make.Shape
		local out = Shape.new()
		for i = 0, 2 do
			local a = i / 3 * 2 * math.pi + math.pi / 2
			local c, s = math.cos(a), math.sin(a)
			-- Knees that have stood for a long time, each bent its own way.
			local bend = 0.35 * ({ 1, -1, 1 })[i + 1]
			out:Add(draw(
				make,
				hose(Shape, {
					{ c * 0.3, 4.4, s * 0.3 },
					{ c * 1.35 - s * bend, 3.3, s * 1.35 + c * bend },
					{ c * 1.35 + s * bend, 1.9, s * 1.35 - c * bend },
					{ c * 2, 0.6, s * 2 },
				}, 0.21),
				{ rim = 0.07, soft = 180 }
			))
			out:Add(shoe(make, 1.15):Turn(0, 90 - math.deg(a), 0), c * 1.95, 0, s * 1.95)
			-- Cream spats.
			out:Add(
				Shape.ball(Vector3.new(0.72, 0.5, 0.72), 1):Paint(PALE):Soft(180):Calm(0.8),
				c * 1.98,
				0.92,
				s * 1.98
			)
		end
		out:Add(
			draw(
				make,
				pot(
					Shape,
					{ { 0, 0.42 }, { 0.9, 0.38 }, { 1.12, 0.12 }, { 0.8, -0.3 }, { 0, -0.42 } },
					LIGHT,
					16
				),
				{ rim = 0.08 }
			),
			0,
			4.45,
			0
		)
		return whole(make, out)
	end,
	["film/decor_camera_head"] = star(function(make)
		-- Turns on the legs; looks along +z.
		local Shape = make.Shape
		local gold = goldOf(make)
		local out = draw(
			make,
			Shape.box(Vector3.new(2.5, 2.7, 3.3), { round = 0.4, steps = 2, colour = COAL })
				:Move(0, 1.45, -0.1),
			{ rim = 0.1 }
		)
		-- Two reels like the ears of a mouse, with the film running between them.
		for i, z in { -1.12, 0.92 } do
			local y = 4 + (i - 1.5) * 0.36
			local reel = pot(Shape, {
				{ 0, 0.34 },
				{ 1.12, 0.34 },
				{ 1.28, 0.22 },
				{ 1.28, -0.22 },
				{ 1.12, -0.34 },
				{ 0, -0.34 },
			}, INK, 18, { floor = true })
			draw(make, reel, { rim = 0.09 })
			for _, side in { -1, 1 } do
				local face = Bits.disc(Shape, 2.1, 2.1, PALE, 20)
				for k = 0, 4 do
					local a = k / 5 * 2 * math.pi + i
					face:Add(
						Bits.disc(Shape, 0.58, 0.58, INK, 9),
						math.cos(a) * 0.64,
						math.sin(a) * 0.64,
						0.02
					)
				end
				face:Add(Bits.disc(Shape, 0.42, 0.42, INK, 10), 0, 0, 0.02)
				reel:Add(face:Turn(-90 * side, 0, 0), 0, side * 0.36, 0)
			end
			out:Add(reel:Turn(0, 0, 90), 0, y, z)
		end
		out:Add(draw(
			make,
			hose(Shape, {
				{ 0, 2.6, -1.2 },
				{ 0, 3.2, 0 },
				{ 0, 2.7, 1.1 },
			}, 0.16, DARK, 6),
			{ rim = 0.05, soft = 180 }
		))
		-- The snout with its golden ring: the lens is the one eye.
		local snout = Bits.open(
			Shape,
			{ { 0, 1.32 }, { 1.02, 1.36 }, { 1.24, 1.3 }, { 1.26, 1.06 }, { 0.95, 0.7 }, { 0.9, -0.2 } },
			INK,
			22,
			0
		)
		snout = draw(make, snout, { rim = 0.09 })
		snout:Add(
			Shape.tube(
				Bits.ring(22, 1.17, true),
				0.17,
				{ closed = true, sides = 6, smooth = 0, colour = gold, soft = 180 }
			):Calm(0.7),
			0,
			1.34,
			0
		)
		out:Add(snout:Turn(90, 0, 0), 0, 1.75, 1.55)
		out:Add(
			make.Craft.Details.eye(2.1, { look = 35, ink = INK, white = 0xFFFFFF }):Scale(1.02, 0.78, 1),
			0,
			1.75,
			2.93
		)
		out:Add(Bits.disc(Shape, 0.34, 0.4, 0xFFFFFF, 9), -0.26, 2.06, 3.08)
		out:Add(Bits.line(Shape, { { -0.85, 0.12 }, { 0, 0.36 }, { 0.85, 0.12 } }, 0.2, PAPER), 0, 3.02, 2.2)
		-- A crank it turns itself.
		out:Add(
			draw(
				make,
				hose(
					Shape,
					{ { 1.2, 1.2, -0.3 }, { 1.75, 1.2, -0.3 }, { 1.8, 0.5, -0.1 }, { 2.1, 0.4, 0 } },
					0.12,
					LIGHT,
					6
				),
				{ rim = 0.05, soft = 180 }
			)
		)
		out:Add(
			draw(
				make,
				hose(
					Shape,
					{ { 1.2, 2.2, -0.9 }, { 2.3, 2.2, -0.9 }, { 2.75, 1.3, -0.4 }, { 2.3, 0.75, -0.05 } },
					0.16,
					INK,
					7
				),
				{ rim = 0.06, soft = 180 }
			)
		)
		out:Add(glove(make, 0.95):Turn(0, 90, 150), 2.28, 0.9, -0.05)
		for _, side in { -1, 1 } do
			out:Add(dots(Shape, 1.6, 1.4, 4, 3, 0.3, MID):Turn(0, side * 90, 0), side * 1.27, 1.4, -0.4)
		end
		return whole(make, out)
	end),

	-- A piano that has eaten its own keys and plays with its teeth.
	["film/decor_pianola"] = star(function(make)
		local Shape = make.Shape
		local gold = goldOf(make)
		local box = Shape.box(Vector3.new(6.6, 6.2, 2.3), { round = 0.45, steps = 2, colour = COAL })
			:Move(0, 3.75, -0.7)
		local out = draw(make, box, { rim = 0.11 })
		out:Add(
			draw(
				make,
				Shape.box(Vector3.new(7.1, 0.7, 2.9), { round = 0.3, steps = 2, colour = INK })
					:Move(0, 6.95, -0.65),
				{ rim = 0.1 }
			)
		)
		-- The big pale face above; the throat below, with the upper row of teeth.
		local front = 0.47
		out:Add(mask(Shape, 5.7, 3), 0, 5.05, front)
		out:Add(Bits.disc(Shape, 5.6, 3.3, PAPER, 26), 0, 2.75, front)
		out:Add(Bits.disc(Shape, 5.3, 3, INK, 26), 0, 2.75, front + 0.03)
		out:Add(Bits.disc(Shape, 2.6, 1.3, DARK, 18), 0, 1.95, front + 0.06)
		for i = 0, 6 do
			local x = (i - 3) * 0.62
			out:Add(
				draw(
					make,
					Shape.slab(
						Shape.Outline.rect(0.56, 0.62 - 0.035 * (i - 3) ^ 2, 0.14, 2),
						0.2,
						{ colour = PAPER }
					),
					{ rim = 0.045 }
				):Minor(),
				x,
				3.72 - 0.045 * (i - 3) ^ 2,
				front + 0.14
			)
		end
		out:Add(eyes(make, 1.62, { look = -60, odd = true }), -0.08, 5.3, front + 0.05)
		for _, side in { -1, 1 } do
			-- Brows that follow the tune.
			out:Add(
				Bits.line(Shape, { { -0.62, 0 }, { 0, 0.3 }, { 0.62, 0.04 } }, 0.26, INK)
					:Turn(0, 0, side * -14),
				side * 1.25,
				6.32,
				front + 0.1
			)
			-- Candles, the only gold there is.
			out:Add(
				draw(
					make,
					hose(
						Shape,
						{ { side * 2.75, 5, 0.4 }, { side * 2.85, 4.7, 1.1 }, { side * 2.85, 5.2, 1.25 } },
						0.12,
						LIGHT,
						6
					),
					{ rim = 0.05, soft = 180 }
				)
			)
			out:Add(
				draw(
					make,
					pot(Shape, {
						{ 0, 0.75 },
						{ 0.17, 0.72 },
						{ 0.17, 0 },
						{ 0.4, 0.05 },
						{ 0.3, -0.12 },
						{ 0, -0.12 },
					}, PAPER, 10),
					{ rim = 0.045 }
				),
				side * 2.85,
				5.3,
				1.25
			)
			out:Add(
				pot(Shape, { { 0, 0.72 }, { 0.12, 0.42 }, { 0.2, 0.2 }, { 0.1, 0 }, { 0, -0.04 } }, gold, 8)
					:Soft(180)
					:Calm(0.7)
					:Bend(side * 16, 0),
				side * 2.85,
				6.08,
				1.25
			)
			out:Add(
				draw(
					make,
					hose(Shape, { { side * 2.2, 0.9, -0.5 }, { side * 2.35, 0.6, -0.1 } }, 0.32, INK, 8),
					{ rim = 0.06, soft = 180 }
				)
			)
			out:Add(shoe(make, 1.4):Turn(0, side * 18, 0), side * 2.35, 0, -0.05)
			out:Add(shine(Shape, 0.9, -30), side * 2.72 - 0.05, 3.75, front + 0.02)
		end
		-- The roll: paper with holes, still telling it what to sing.
		local roll = Shape.sheet(2.6, 1.1, {
			cells = { 1, 6 },
			colour = PAPER,
			at = function(u, v)
				return (u - 0.5) * 2.6, 7.36 + 0.75 * math.sin(v * 2.6), -0.6 - 1.4 * v
			end,
		})
		out:Add(roll:Clone():Flip():Calm(0.8):Minor()):Add(roll:Calm(0.8):Minor())
		out:Add(
			draw(
				make,
				Bits.post(Shape, { -1.55, 7.45, -0.55 }, { 1.55, 7.45, -0.55 }, 0.24, LIGHT, 7),
				{ rim = 0.06 }
			)
		)
		return whole(make, out)
	end),
	["film/decor_pianola_teeth"] = star(function(make)
		-- The lower jaw with the keys; it goes up and down.
		local Shape = make.Shape
		local out = draw(
			make,
			Shape.box(Vector3.new(6.2, 0.85, 1.9), { round = 0.36, steps = 2, colour = DARK }),
			{ rim = 0.09 }
		)
		for i = 0, 7 do
			-- White keys, round in front like teeth; one has a cap of gold.
			out:Add(
				draw(
					make,
					Shape.box(Vector3.new(0.68, 0.5, 1.75), {
						round = 0.14,
						steps = 1,
						colour = if i == 5 then goldOf(make) else PAPER,
					}),
					{ rim = 0.04 }
				),
				-2.56 + i * 0.73,
				0.52 + 0.012 * (i - 3.5) ^ 2,
				0.28
			)
			if i % 7 ~= 2 and i < 7 then
				out:Add(
					Shape.box(Vector3.new(0.38, 0.34, 1), { colour = INK }):Calm(0.7),
					-2.195 + i * 0.73,
					0.86,
					-0.06
				)
			end
		end
		out:Add(Bits.disc(Shape, 4.6, 0.22, MID, 14), 0, -0.02, 0.97)
		return whole(make, out)
	end),

	-- A crate full of bananas that looks the other way and whistles. Nobody walks past twice.
	["film/decor_bananas"] = star(function(make)
		local Shape = make.Shape
		local gold = goldOf(make)
		local out =
			draw(make, Shape.box(Vector3.new(3.8, 2.5, 2.8), { colour = COAL }):Move(0, 1.35, 0), { rim = 0 })
		for i, y in { 0.55, 1.45, 2.35 } do
			out:Add(
				draw(
					make,
					Shape.box(
						Vector3.new(4.25 + 0.12 * (i % 2), 0.82, 3.25),
						{ round = 0.16, steps = 1, colour = if i == 2 then PALE else LIGHT }
					):Turn(0, 0, ({ 1.2, -1.4, 0.8 })[i]),
					{ rim = 0.09 }
				),
				0,
				y,
				0
			)
		end
		for _, side in { -1, 1 } do
			for _, y in { 0.55, 2.35 } do
				out:Add(Bits.disc(Shape, 0.2, 0.2, INK, 8), side * 1.85, y, 1.66)
				out:Add(
					Bits.line(Shape, { { -0.45, 0 }, { 0, 0.05 }, { 0.45, 0 } }, 0.05, MID),
					side * 1.15,
					y - 0.2,
					1.65
				)
			end
			-- Hands behind its back: only elbows show.
			out:Add(draw(
				make,
				hose(Shape, {
					{ side * 1.9, 2.2, 0.3 },
					{ side * 3.05, 1.7, 0.2 },
					{ side * 2.6, 1, -0.9 },
					{ side * 1.9, 1, -1.7 },
				}, 0.2, INK, 8),
				{ rim = 0.06, soft = 180 }
			))
		end
		-- The straw inside is dark, so that the bunch stands in something.
		out:Add(
			Shape.box(Vector3.new(3.3, 0.06, 2.3), { colour = COAL }):Calm(0.8):Minor():Turn(0, 0, 0.8),
			0,
			2.78,
			0
		)
		-- The bunch: every banana leans its own way, brown at both ends.
		for i, at in
			{
				{ -1.25, -0.2, -26, 2.5 },
				{ -0.5, -0.5, -10, 2.9 },
				{ 0.35, -0.45, 6, 3 },
				{ 1.15, -0.2, 22, 2.6 },
				{ -0.75, 0.6, -14, 2.2 },
				{ 0.2, 0.75, 4, 2.35 },
				{ 0.95, 0.5, 18, 2.1 },
			}
		do
			local long = at[4]
			local banana = Shape.tube({
				{ 0, -0.6, 0 },
				{ 0.18, long * 0.3, 0 },
				{ 0.1, long * 0.66, 0 },
				{ -0.32, long * 0.9, 0 },
				{ -0.52, long * 1.02, 0 },
			}, function(t)
				return 0.12 + 0.32 * math.sin(math.min(1, t * 1.06) * math.pi) ^ 0.7
			end, { sides = 6, smooth = 2, cap = "round", colour = gold, soft = 180 })
			local tip = long * 0.92
			banana:Paint(function(_, y, _, _, _, _, colour)
				return if y > tip then INK else colour
			end)
			draw(make, banana, { rim = 0.056, soft = 180, line = INK })
			out:Add(banana:Turn(0, i * 47, at[3] * 0.8), at[1], 2.55, at[2])
		end
		-- Eyes that look at anything but the peel, and a small round whistle.
		out:Add(eyes(make, 1.25, { look = 165, lid = 0.18, skin = MID }), -0.15, 1.72, 1.72)
		out:Add(Bits.disc(Shape, 0.52, 0.56, INK, 14), -0.4, 0.62, 1.74)
		out:Add(Bits.disc(Shape, 0.24, 0.28, MID, 10), -0.42, 0.6, 1.77)
		-- Two notes of its whistle.
		for i, at in { { -1.75, 3.35 }, { -2.4, 4.3 } } do
			local note = Shape.ball(Vector3.new(0.42, 0.32, 0.24), 1):Paint(INK):Soft(180)
			note:Add(Bits.post(Shape, { 0.17, 0, 0 }, { 0.17, 0.85, 0 }, 0.045, INK, 4))
			note:Add(Bits.disc(Shape, 0.4, 0.16, INK, 7):Turn(0, 0, -35), 0.33, 0.7, 0.03)
			out:Add(note:Turn(0, 0, i * 14 - 18):Minor(), at[1] - 0.6, at[2], 1.2)
		end
		return whole(make, out)
	end),
	["film/decor_peel"] = function(make)
		-- Stands on its flaps, stalk up, waiting. It has patience and two eyes.
		local Shape = make.Shape
		local gold = goldOf(make)
		local peel = pot(Shape, {
			{ 0, 3.05 },
			{ 0.2, 3.02 },
			{ 0.19, 2.6 },
			{ 0.5, 2.3 },
			{ 0.98, 1.95 },
			{ 1.08, 1.5 },
			{ 0.8, 1 },
			{ 0, 0.85 },
		}, gold, 14, { smooth = 1 })
		peel:Paint(function(_, y, _, _, _, _, colour)
			return if y > 2.7 then INK else colour
		end)
		local flaps = Shape.new()
		-- No flap in front of its mouth.
		Bits.around(5, function(a, i)
			local c, s = math.cos(a), math.sin(a)
			local far = 1.72 + 0.14 * (i % 2)
			flaps:Add(Shape.tube({
				{ c * 0.5, 1.22, s * 0.5 },
				{ c * 1.1, 0.98, s * 1.1 },
				{ c * 1.4, 0.5, s * 1.4 },
				{ c * 1.55, 0.14, s * 1.55 },
				{ c * (far + 0.12), 0.2, s * (far + 0.12) },
			}, function(t)
				return 0.6 * (1 - t) ^ 0.6 + 0.09
			end, {
				sides = 6,
				smooth = 1,
				flat = 0.32,
				up = Vector3.yAxis,
				cap = "round",
				colour = gold,
				soft = 180,
			}))
		end, math.pi / 2 + math.pi / 5)
		flaps:Paint(function(x, _, z, _, ny, _, colour)
			if x * x + z * z > 2.75 then
				return INK
			end
			return if ny < -0.2 then PALE else colour
		end)
		local out = draw(make, peel, { rim = 0.08, soft = 180, line = INK })
		out:Add(draw(make, flaps, { rim = 0.05, soft = 180, line = INK }))
		out:Add(eyes(make, 0.8, { look = 40, lid = 0.16, skin = 0xD9A63A }):Turn(-8, 0, 0), 0, 2.02, 1.08)
		out:Add(
			Bits.line(Shape, { { -0.42, 0.08 }, { -0.12, -0.1 }, { 0.2, -0.06 }, { 0.46, 0.16 } }, 0.12, INK),
			0,
			1.36,
			1.12
		)
		return whole(make, out)
	end,

	-- Push down. Everybody holds their ears, the box first. Then: a flag that says it.
	["film/decor_plunger"] = star(function(make)
		local Shape = make.Shape
		local gold = goldOf(make)
		local out = draw(
			make,
			Shape.box(Vector3.new(3.7, 2.7, 2.9), { round = 0.42, steps = 2, colour = COAL }):Move(0, 1.5, 0),
			{ rim = 0.11 }
		)
		out:Add(
			draw(
				make,
				pot(Shape, { { 0, 0.42 }, { 0.62, 0.4 }, { 0.85, 0.2 }, { 0.9, 0 }, { 0, 0 } }, LIGHT, 16),
				{ rim = 0.07 }
			),
			0,
			2.82,
			0
		)
		out:Add(mask(Shape, 3, 2.1), 0, 1.6, 1.49)
		-- Eyes squeezed shut, teeth together, a drop of sweat.
		for _, side in { -1, 1 } do
			for i = -1, 1, 2 do
				out:Add(
					Bits.line(Shape, { { -side * 0.36, 0 }, { side * 0.36, i * 0.3 } }, 0.15, INK),
					side * 0.68,
					1.95,
					1.56
				)
			end
			out:Add(draw(
				make,
				hose(Shape, {
					{ side * 1.75, 1.1, 0.2 },
					{ side * 3, 1.2, 0.5 },
					{ side * 2.75, 2.3, 0.5 },
					{ side * 2.1, 2.6, 0.35 },
				}, 0.2, INK, 8),
				{ rim = 0.06, soft = 180 }
			))
			out:Add(glove(make, 1.25, side):Turn(0, 0, side * 62), side * 2.45, 2.5, 0.35)
			out:Add(shoe(make, 1):Turn(0, side * 24, 0), side * 1.05, 0, 0.95)
		end
		local teeth = Shape.slab(Shape.Outline.rect(1.5, 0.55, 0.22, 3), 0.08, { colour = INK })
		teeth:Add(Shape.slab(Shape.Outline.rect(1.34, 0.4, 0.16, 3), 0.04, { colour = PAPER }), 0, 0, 0.05)
		for i = -2, 2 do
			teeth:Add(Shape.box(Vector3.new(0.035, 0.4, 0.02), { colour = INK }), i * 0.26, 0, 0.08)
		end
		teeth:Add(Shape.box(Vector3.new(1.34, 0.035, 0.02), { colour = INK }), 0, 0, 0.08)
		out:Add(teeth:Calm(0.9):Minor(), 0, 0.98, 1.56)
		out:Add(Bits.disc(Shape, 0.24, 0.42, PAPER, 9), 1.62, 2.45, 1.5)
		-- Three sticks beside it that have dozed off, their fuse in a curl, a golden spark on its way.
		for i, at in { { 3.45, -0.3, 1.9, -5 }, { 4.35, 0.05, 2.25, 4 }, { 3.9, 0.65, 1.6, 2 } } do
			local stick = pot(Shape, {
				{ 0, at[3] },
				{ 0.38, at[3] - 0.02 },
				{ 0.44, at[3] - 0.14 },
				{ 0.44, 0.12 },
				{ 0.38, 0 },
				{ 0, 0 },
			}, if i == 2 then PALE else LIGHT, 12, { smooth = 0 })
			draw(make, stick, { rim = 0.05 })
			stick:Add(
				Bits.open(Shape, { { 0.46, at[3] * 0.32 }, { 0.46, at[3] * 0.2 } }, INK, 14, 0)
					:Calm(0.8)
					:Minor()
			)
			for _, side in { -1, 1 } do
				stick:Add(
					Bits.line(Shape, { { -0.09, 0 }, { 0, -0.05 }, { 0.09, 0 } }, 0.05, INK),
					side * 0.14,
					at[3] * 0.72,
					0.45
				)
			end
			out:Add(stick:Turn(0, 0, at[4]), at[1], 0, at[2])
		end
		local fuse = {}
		for i = 0, 12 do
			local t = i / 12
			local a = 2.5 + t * 8
			local r = 0.35 * math.sin(t * math.pi)
			fuse[i + 1] = {
				1.7 + 2.6 * t + math.cos(a) * r,
				0.25 + 2.1 * t ^ 2.4 + math.sin(a) * r * 0.8,
				1 - 0.95 * t,
			}
		end
		out:Add(
			Shape.tube(fuse, 0.075, { sides = 5, smooth = 0, colour = INK, soft = 180 }):Calm(0.7):Minor()
		)
		local spark = Shape.new()
		for i = 0, 1 do
			spark:Add(Shape.slab(Shape.Outline.star(8, 0.46, 0.2), 0.1, { colour = gold }):Turn(0, i * 90, 0))
		end
		out:Add(spark:Calm(0.6):Minor(), 2.55, 0.7, 0.75)
		return whole(make, out)
	end),
	["film/decor_plunger_top"] = function(make)
		-- Goes down into the box; its foot at the origin.
		local Shape = make.Shape
		local out = draw(make, Bits.post(Shape, { 0, -1, 0 }, { 0, 2.6, 0 }, 0.18, LIGHT, 9), { rim = 0.06 })
		local bar = Shape.tube(
			{ { -1.6, 2.62, 0 }, { -0.8, 2.78, 0 }, { 0, 2.7, 0 }, { 0.8, 2.78, 0 }, { 1.6, 2.62, 0 } },
			function(t)
				return 0.32 + 0.07 * math.cos(t * 4 * math.pi)
			end,
			{ sides = 8, smooth = 2, cap = "round", colour = goldOf(make), soft = 180 }
		)
		out:Add(draw(make, bar, { rim = 0.07, soft = 180, line = INK }))
		for i = -1, 1, 2 do
			out:Add(Shape.ball(0.62, 1):Paint(INK):Soft(180):Calm(0.7), i * 1.78, 2.6, 0)
		end
		out:Add(Bits.disc(Shape, 0.7, 0.13, PAPER, 8), -0.8, 2.92, 0.33)
		return whole(make, out)
	end,
	["film/decor_flag"] = function(make)
		-- BANG, on a stick, from the origin.
		local Shape = make.Shape
		local out = draw(make, Bits.post(Shape, { 0, 0, 0 }, { 0, 3.6, 0 }, 0.13, INK, 7), { rim = 0.05 })
		local function burst(w, h, turn, colour, z)
			local line = {}
			for i = 0, 23 do
				local a = i / 24 * 2 * math.pi + turn
				local r = if i % 2 == 0 then 1 + 0.12 * math.sin(i * 2.6) else 0.7
				line[i + 1] = { math.cos(a) * r * w, math.sin(a) * r * h }
			end
			return Shape.slab(line, z, { colour = colour })
		end
		out:Add(draw(make, burst(2.7, 1.85, 0, INK, 0.16), { rim = 0.07 }), 0, 4.6, -0.12)
		out:Add(burst(2.35, 1.55, 0.13, goldOf(make), 0.12):Calm(0.7), 0, 4.6, 0.02)
		out:Add(burst(2.05, 1.32, 0, PAPER, 0.1):Calm(0.8), 0, 4.6, 0.12)
		for _, side in { -1, 1 } do
			out:Add(
				dots(Shape, 0.7, 0.8, 3, 3, 0.2, LIGHT)
					:Scale(side, 1, 1)
					:Turn(0, if side < 0 then 180 else 0, 0),
				side * 1.25,
				4.35,
				0.2
			)
		end
		out:Add(eyes(make, 0.82, { look = 60 }), 0, 4.95, 0.21)
		out:Add(grin(Shape, 1.3, 0.78), 0, 4.32, 0.2)
		return whole(make, out)
	end,

	-- A small cloud on a string. It follows whoever is happiest.
	["film/decor_cloud"] = star(function(make)
		-- The middle at the origin.
		local Shape = make.Shape
		-- Every puff is a ball with its own line, so each stands in front of the next.
		local cloud = Shape.new()
		for _, at in
			{
				{ 0, 0.1, 0.1, 3.4, 3, 2.3, 3 },
				{ 1.8, -0.1, -0.05, 2.5, 2.2, 1.9, 3 },
				{ -1.8, -0.1, -0.05, 2.6, 2.2, 1.9, 3 },
				{ 0.95, 1.2, -0.25, 2.1, 2, 1.6, 3 },
				{ -0.8, 1.35, -0.25, 1.9, 1.8, 1.6, 3 },
				{ 2.85, -0.45, -0.1, 1.4, 1.2, 1.2, 2 },
				{ -2.85, -0.45, -0.1, 1.3, 1.2, 1.2, 2 },
			}
		do
			cloud:Add(Shape.ball(Vector3.new(at[4], at[5], at[6]), at[7]):Paint(PAPER), at[1], at[2], at[3])
		end
		Bits.trim(cloud)
		local skin = cloud:Clone()
		local out = draw(make, cloud, { rim = 0.1, soft = 180, calm = 0 })
		-- Drawn curls on the puffs, dots in the shade.
		for _, at in { { 1.95, 0.3, 0.7, 10 }, { -2, 0.35, 0.66, -14 }, { 0.95, 1.55, 0.5, -10 } } do
			Bits.on(
				skin,
				Bits.arc(Shape, at[3], at[3] * 0.32, 0.1, MID):Turn(0, 0, at[4]),
				at[1],
				at[2],
				out,
				0.05
			)
		end
		Bits.on(skin, dots(Shape, 1, 0.5, 4, 2, 0.2, LIGHT), 1.75, -0.5, out, 0.05)
		-- In love with everybody.
		Bits.on(skin, eyes(make, 1.05, { look = 40, lash = true }), 0, 0.55, out, 0.1)
		Bits.on(skin, grin(Shape, 1.05, 0.55, { teeth = false }), 0, -0.22, out, 0.1)
		for _, side in { -1, 1 } do
			Bits.on(skin, Bits.disc(Shape, 0.36, 0.26, LIGHT, 12), side * 0.84, -0.14, out, 0.07)
		end
		-- A bowler on one side, and drops that hang ready.
		out:Add(hat(make, 0.72, goldOf(make), "bowler"):Turn(0, 0, 16), -0.72, 2, 0.05)
		for i, at in { { -1.5, -1.6 }, { 0.2, -1.75 }, { 1.7, -1.55 } } do
			out:Add(
				draw(
					make,
					pot(
						Shape,
						{ { 0, 0.42 }, { 0.1, 0.12 }, { 0.2, -0.1 }, { 0.14, -0.28 }, { 0, -0.34 } },
						LIGHT,
						8
					),
					{ rim = 0.045, soft = 180 }
				):Turn(0, 0, i * 4 - 8),
				at[1],
				at[2] - 0.15 * (i % 2),
				0.2
			)
		end
		return whole(make, out)
	end),
	["film/decor_cloud_peg"] = function(make)
		local Shape = make.Shape
		local gold = goldOf(make)
		-- A mooring post with a coil of string round its neck.
		local out = draw(
			make,
			pot(Shape, {
				{ 0, 1.75 },
				{ 0.5, 1.7 },
				{ 0.78, 1.45 },
				{ 0.5, 1.15 },
				{ 0.46, 0.62 },
				{ 1.5, 0.45 },
				{ 1.85, 0.2 },
				{ 1.85, 0 },
				{ 0, 0 },
			}, COAL, 20, { smooth = 1 }),
			{ rim = 0.09 }
		)
		for i = 0, 1 do
			out:Add(
				Shape.tube(
					Bits.ring(12, 0.56 + 0.03 * i, true),
					0.14,
					{ closed = true, sides = 5, smooth = 0, colour = PALE, soft = 180 }
				)
					:Calm(0.7)
					:Minor(),
				0,
				0.75 + 0.25 * i,
				0
			)
		end
		-- It would like a cloud of its own: two eyes that look up.
		out:Add(eyes(make, 0.44, { look = 90 }), 0, 1.45, 0.76)
		-- An umbrella, closed, leaning, just in case.
		local shade = pot(
			Shape,
			{
				{ 0, 4.5 },
				{ 0.12, 4.4 },
				{ 0.24, 3.9 },
				{ 0.42, 2.4 },
				{ 0.5, 1.5 },
				{ 0.4, 1.3 },
				{ 0, 1.2 },
			},
			INK,
			16,
			{
				smooth = 1,
				wave = function(a)
					return 1 + 0.16 * math.sin(a * 6)
				end,
			}
		)
		draw(make, shade, { rim = 0.06 })
		shade:Add(Bits.post(Shape, { 0, 0, 0 }, { 0, 1.4, 0 }, 0.07, LIGHT, 5):Calm(0.6))
		shade:Add(Bits.open(Shape, { { 0.48, 2.5 }, { 0.5, 2.3 } }, PALE, 16, 0):Calm(0.7):Minor())
		shade:Add(
			draw(
				make,
				hose(
					Shape,
					{ { 0, 4.4, 0 }, { 0, 5.1, 0 }, { 0.3, 5.45, 0 }, { 0.62, 5.15, 0 }, { 0.58, 4.95, 0 } },
					0.13,
					gold,
					7
				),
				{ rim = 0.05, soft = 180, line = INK }
			)
		)
		out:Add(shade:Scale(0.95, 0.84, 0.95):Turn(0, 0, 14), 2.15, 0.02, 0.5)
		-- A puddle, for when it has been sad.
		out:Add(Bits.disc(Shape, 2, 1.1, INK, 18):Turn(-90, 0, 0), -1.9, 0.03, 1.4)
		out:Add(Bits.disc(Shape, 1.8, 0.92, LIGHT, 18):Turn(-90, 0, 0), -1.9, 0.05, 1.4)
		out:Add(Bits.disc(Shape, 0.7, 0.14, PAPER, 9):Turn(-90, 0, 0), -2.1, 0.07, 1.3)
		return whole(make, out)
	end,

	-- Clap! And nobody moves.
	["film/decor_clapper"] = star(function(make)
		local Shape = make.Shape
		local out = draw(
			make,
			Shape.box(Vector3.new(7, 5, 0.8), { round = 0.3, steps = 2, colour = COAL }):Move(0, 4.2, 0),
			{ rim = 0.12 }
		)
		for _, side in { -1, 1 } do
			out:Add(
				draw(
					make,
					hose(
						Shape,
						{ { side * 1.7, 1.9, 0 }, { side * 2.15, 1.3, 0.35 }, { side * 1.8, 0.55, 0 } },
						0.24,
						INK,
						8
					),
					{ rim = 0.07, soft = 180 }
				)
			)
			out:Add(shoe(make, 1.35):Turn(0, side * 22, 0), side * 1.85, 0, 0)
			-- Fists on its hips: it runs this place.
			out:Add(draw(
				make,
				hose(Shape, {
					{ side * 3.4, 4.7, 0 },
					{ side * 4.65, 4.2, 0.35 },
					{ side * 4.2, 3.1, 0.6 },
					{ side * 3.55, 2.9, 0.65 },
				}, 0.2, INK, 8),
				{ rim = 0.06, soft = 180 }
			))
			out:Add(glove(make, 1.2, side):Turn(0, 0, side * 100), side * 3.95, 2.9, 0.7)
		end
		-- The lower half of the stripes.
		for i = 0, 5 do
			out:Add(
				Shape.slab(
					{ { -0.52, -0.42 }, { 0.12, -0.42 }, { 0.56, 0.42 }, { -0.08, 0.42 } },
					0.06,
					{ colour = PAPER }
				)
					:Calm(0.9)
					:Minor(),
				-2.85 + i * 1.14,
				6.1,
				0.43
			)
		end
		out:Add(Shape.box(Vector3.new(6.7, 0.07, 0.05), { colour = PAPER }):Calm(0.9):Minor(), 0, 5.55, 0.43)
		-- The face, cross and proud, on a pale mask; chalk notes in the corners.
		out:Add(mask(Shape, 4.6, 3.3), 0, 3.75, 0.43)
		out:Add(eyes(make, 1.5, { look = -40, lid = 0.2, tilt = -0.3 }), 0, 4.35, 0.48)
		out:Add(grin(Shape, 2.3, 0.95), 0, 3.32, 0.48)
		out:Add(Shape.ball(Vector3.new(0.5, 0.4, 0.4), 2):Paint(INK):Soft(180):Calm(0.7), 0, 3.58, 0.6)
		local star5 =
			Shape.slab(Shape.Outline.star(5, 0.42, 0.18), 0.08, { colour = goldOf(make) }):Calm(0.7):Minor()
		out:Add(star5, 2.8, 5, 0.46)
		for i = 0, 2 do
			out:Add(
				Bits.line(Shape, { { -0.32, 0 }, { 0, 0.05 }, { 0.32 - 0.12 * i, 0 } }, 0.07, PALE),
				-2.8,
				5.2 - 0.27 * i,
				0.44
			)
		end
		return whole(make, out)
	end),
	["film/decor_clapper_arm"] = function(make)
		-- Hinged at its left end.
		local Shape = make.Shape
		local out = draw(
			make,
			Shape.box(Vector3.new(7, 1.1, 0.85), { round = 0.24, steps = 2, colour = COAL })
				:Move(3.5, 0.55, 0),
			{ rim = 0.11 }
		)
		for i = 0, 5 do
			for _, side in { 1, -1 } do
				out:Add(
					Shape.slab(
						{ { -0.08, -0.43 }, { 0.56, -0.43 }, { 0.12, 0.43 }, { -0.52, 0.43 } },
						0.06,
						{ colour = PAPER }
					)
						:Turn(0, if side < 0 then 180 else 0, 0)
						:Calm(0.9)
						:Minor(),
					0.65 + i * 1.14,
					0.55,
					side * 0.46
				)
			end
		end
		-- The hinge: a golden screw.
		local screw = pot(Shape, { { 0, 0.16 }, { 0.26, 0.12 }, { 0.36, 0 }, { 0, 0 } }, goldOf(make), 12)
		draw(make, screw, { rim = 0.05, line = INK })
		screw:Add(Shape.box(Vector3.new(0.42, 0.04, 0.09), { colour = INK }):Turn(0, 30, 0), 0, 0.17, 0)
		out:Add(screw:Turn(90, 0, 0), 0.25, 0.25, 0.44)
		return whole(make, out)
	end,

	-- A gramophone that sings with its horn, its eyes shut.
	["film/decor_gramophone"] = star(function(make)
		local Shape = make.Shape
		local gold = goldOf(make)
		local out = draw(
			make,
			Shape.box(Vector3.new(4.5, 1.9, 4.4), { round = 0.4, steps = 2, colour = COAL }):Move(0, 1.7, 0),
			{ rim = 0.11 }
		)
		out:Add(
			draw(
				make,
				Shape.box(Vector3.new(5, 0.42, 4.9), { round = 0.18, steps = 1, colour = LIGHT })
					:Move(0, 2.6, 0),
				{ rim = 0.07 }
			)
		)
		for _, x in { -1, 1 } do
			out:Add(shoe(make, 1.1):Turn(0, x * 20, 0), x * 1.5, 0, 1.35)
			out:Add(shoe(make, 1):Turn(0, x * 150, 0), x * 1.6, 0, -1.35)
			-- Hands folded in front, as singers do.
			out:Add(draw(
				make,
				hose(Shape, {
					{ x * 2.2, 2, 0.9 },
					{ x * 3, 1.5, 1.8 },
					{ x * 2, 0.85, 2.7 },
					{ x * 0.75, 0.95, 2.75 },
				}, 0.17, INK, 7),
				{ rim = 0.055, soft = 180 }
			))
			out:Add(glove(make, 0.95, x):Turn(0, 0, x * 96), x * 0.8, 0.95, 2.75)
		end
		out:Add(mask(Shape, 3.7, 1.55), 0, 1.78, 2.24)
		out:Add(eyes(make, 1.15, { shut = true, apart = 1.25 }), 0, 1.98, 2.3)
		out:Add(Bits.disc(Shape, 0.42, 0.5, INK, 14), 0, 1.4, 2.29)
		-- The crank, and the neck the horn stands on.
		out:Add(
			draw(
				make,
				hose(
					Shape,
					{ { 2.2, 1.9, -0.8 }, { 3, 1.9, -0.8 }, { 3.1, 2.7, -0.6 }, { 3.55, 2.85, -0.6 } },
					0.13,
					LIGHT,
					7
				),
				{ rim = 0.05, soft = 180 }
			)
		)
		out:Add(draw(make, Shape.ball(0.5, 2):Paint(INK), { rim = 0.05, soft = 180 }), 3.6, 2.85, -0.6)
		out:Add(
			draw(
				make,
				hose(
					Shape,
					{ { 0, 2.7, -1.9 }, { 0, 3.6, -2.5 }, { 0, 4.6, -2.3 }, { 0, 5.1, -1.3 } },
					0.32,
					DARK,
					9
				),
				{ rim = 0.07, soft = 180 }
			)
		)
		-- The arm with the needle.
		out:Add(
			draw(
				make,
				hose(
					Shape,
					{ { 1.7, 2.8, -1.5 }, { 1.75, 3.4, -1.2 }, { 1.2, 3.35, 0.3 }, { 1, 3.12, 0.7 } },
					0.11,
					gold,
					6
				),
				{ rim = 0.045, soft = 180, line = INK }
			)
		)
		return whole(make, out)
	end),
	["film/decor_horn"] = star(function(make)
		-- Opens along +z from the origin: a flower with eight petals, gold outside, deep inside.
		local Shape = make.Shape
		local gold = goldOf(make)
		local function wave(a, t)
			local open = math.max(0, t - 0.35) / 0.65
			return 1 + 0.13 * open * (math.abs(math.sin(a * 4)) - 0.55)
		end
		local shell = Bits.open(Shape, {
			{ 0.36, 0 },
			{ 0.44, 0.7 },
			{ 0.62, 1.3 },
			{ 0.95, 1.9 },
			{ 1.5, 2.5 },
			{ 2.15, 2.95 },
			{ 2.75, 3.2 },
		}, gold, 40, 0, { wave = wave })
		local inner = shell:Clone():Flip()
		inner:Paint(function(px, py, pz)
			local r = math.sqrt(px * px + pz * pz)
			local fold = math.abs(math.sin(math.atan2(pz, px) * 4))
			local deep = math.clamp(1 - r / 2.7, 0, 1)
			local tone = Shape.Colour.mix(0xFFE9A8, gold, math.clamp(1.25 - fold * 1.1, 0, 1))
			return Shape.Colour.mix(
				tone,
				0x3A2410,
				math.clamp(deep * 1.35 - 0.12, 0, 1) * (0.8 + 0.1 * math.sin(py))
			)
		end)
		inner:Calm(0.8):Minor()
		local out = draw(make, shell, { rim = 0.08, soft = 180, line = INK })
		out:Add(inner)
		-- A rolled lip along the petals.
		local lip = {}
		for i = 0, 39 do
			local at = i / 40 * 2 * math.pi
			local r = 2.75 * wave(at, 1)
			lip[i + 1] = { math.cos(at) * (r - 0.05), 3.19, math.sin(at) * (r - 0.05) }
		end
		out:Add(
			Shape.tube(lip, 0.15, { closed = true, sides = 4, smooth = 0, colour = 0xFFE9A8, soft = 180 })
				:Calm(0.7)
		)
		out:Add(
			draw(
				make,
				pot(Shape, { { 0, 0.3 }, { 0.5, 0.3 }, { 0.56, 0.1 }, { 0.5, -0.12 }, { 0, -0.12 } }, INK, 12),
				{ rim = 0.05 }
			)
		)
		out:Turn(90, 0, 0)
		return whole(make, out)
	end),
	["film/decor_record"] = function(make)
		local Shape = make.Shape
		local out = draw(
			make,
			pot(
				Shape,
				{ { 0, 0.2 }, { 1.72, 0.18 }, { 1.84, 0.09 }, { 1.72, 0 }, { 0, 0 } },
				INK,
				24,
				{ smooth = 0 }
			),
			{ rim = 0.06 }
		)
		for i = 0, 0 do
			out:Add(
				Shape.tube(
					Bits.ring(24, 1.5 - 0.3 * i, true),
					0.022,
					{ closed = true, sides = 3, smooth = 0, colour = MID }
				)
					:Calm(0.8)
					:Minor(),
				0,
				0.2,
				0
			)
		end
		-- The label is dizzy.
		local label = Bits.disc(Shape, 1.5, 1.5, PAPER, 18)
		label:Add(eyes(make, 0.44, { look = 200 }), 0, 0.28, 0.02)
		label:Add(
			Bits.line(Shape, { { -0.3, 0 }, { -0.1, 0.09 }, { 0.1, -0.05 }, { 0.3, 0.05 } }, 0.07, INK),
			0,
			-0.38,
			0.03
		)
		label:Add(Bits.disc(Shape, 0.12, 0.12, INK, 7), 0, 0, 0.03)
		out:Add(label:Turn(-90, 0, 0), 0, 0.22, 0)
		-- Two wedges of light that turn with it.
		for i = 0, 1 do
			out:Add(
				Bits.disc(Shape, 0.16, 0.62, LIGHT, 6)
					:Turn(-90, 0, 0)
					:Move(0, 0.215, 1.28)
					:Turn(0, 40 + i * 180, 0)
			)
		end
		return whole(make, out)
	end,

	-- A lamp that looks for a star, and finds one every time.
	["film/decor_spot"] = function(make)
		local Shape = make.Shape
		local out = draw(
			make,
			pot(Shape, {
				{ 0, 1.1 },
				{ 0.55, 1.02 },
				{ 0.8, 0.72 },
				{ 1.9, 0.5 },
				{ 2.3, 0.22 },
				{ 2.3, 0 },
				{ 0, 0 },
			}, COAL, 24, { smooth = 1 }),
			{ rim = 0.1 }
		)
		out:Add(draw(make, Bits.post(Shape, { 0, 0.9, 0 }, { 0, 5.9, 0 }, 0.24, DARK, 9), { rim = 0.07 }))
		-- Rings on the pole, a wheel to raise it by, the fork that holds the lamp.
		for i, y in { 1.5, 3.4, 5.5 } do
			out:Add(
				draw(
					make,
					pot(
						Shape,
						{ { 0, 0.22 }, { 0.4, 0.2 }, { 0.46, 0 }, { 0.4, -0.2 }, { 0, -0.22 } },
						if i == 2 then goldOf(make) else LIGHT,
						12
					),
					{ rim = 0.05, line = INK }
				),
				0,
				y,
				0
			)
		end
		out:Add(draw(
			make,
			hose(Shape, {
				{ -1.75, 7.6, 0 },
				{ -1.8, 6.6, 0 },
				{ -1, 5.95, 0 },
				{ 0, 5.85, 0 },
				{ 1, 5.95, 0 },
				{ 1.8, 6.6, 0 },
				{ 1.75, 7.6, 0 },
			}, 0.2, LIGHT, 8),
			{ rim = 0.07, soft = 180 }
		))
		for _, side in { -1, 1 } do
			out:Add(
				draw(make, Shape.ball(0.66, 2):Paint(INK), { rim = 0.06, soft = 180 }),
				side * 1.86,
				7.6,
				0
			)
		end
		-- Its cable has been stepped on by everybody.
		out:Add(Shape.tube({
			{ 0.6, 0.5, -1.8 },
			{ 1.4, 0.12, -2.6 },
			{ 2.9, 0.1, -1.8 },
			{ 2.8, 0.1, 0.2 },
			{ 3.5, 0.1, 1.2 },
			{ 2.9, 0.1, 2.1 },
		}, 0.1, { sides = 5, smooth = 2, colour = INK, soft = 180 }):Calm(0.7))
		out:Add(
			Shape.box(Vector3.new(0.5, 0.3, 0.4), { round = 0.08, steps = 1, colour = PALE })
				:Calm(0.7)
				:Turn(0, 50, 0),
			2.8,
			0.16,
			2.25
		)
		for i = 0, 2 do
			local a = 0.9 + i * 0.62
			out:Add(
				shine(Shape, 0.55, 0):Turn(-72, 90 - math.deg(a), 0),
				math.cos(a) * 1.55,
				0.66,
				math.sin(a) * 1.55
			)
		end
		return whole(make, out)
	end,
	["film/decor_spot_lamp"] = star(function(make)
		-- Turns around the origin, shines along +z.
		local Shape = make.Shape
		local can = pot(Shape, {
			{ 0, -1.95 },
			{ 0.7, -1.85 },
			{ 1.2, -1.4 },
			{ 1.45, -0.6 },
			{ 1.45, 1.1 },
			{ 1.75, 1.3 },
			{ 1.75, 1.62 },
			{ 1.5, 1.66 },
			{ 1.42, 1.3 },
			{ 0, 1.25 },
		}, COAL, 24, { smooth = 0 }):Turn(90, 0, 0)
		local out = draw(make, can, { rim = 0.1 })
		-- Ribs that let the heat out, on its back.
		for i = -1, 1 do
			out:Add(
				draw(
					make,
					Shape.tube(
						(function()
							local line = {}
							for k = 0, 8 do
								local a = math.rad(35 + 110 * k / 8)
								line[k + 1] = { math.cos(a) * 1.52, math.sin(a) * 1.52, -0.35 + i * 0.52 }
							end
							return line
						end)(),
						0.12,
						{ sides = 6, smooth = 0, cap = "round", colour = PALE, soft = 180 }
					),
					{ rim = 0.04, soft = 180 }
				)
			)
		end
		-- Four flaps around the light, like the leaves of a flower: the upper one is its fringe.
		for i = 0, 3 do
			local flap = Shape.slab(
				Shape.Outline.smooth(
					{ { -0.95, 0 }, { 0.95, 0 }, { 1.2, 0.95 }, { 0.6, 1.2 }, { -0.6, 1.2 }, { -1.2, 0.95 } },
					2
				),
				0.12,
				{ colour = INK }
			)
			draw(make, flap, { rim = 0.06 })
			out:Add(flap:Turn(48, 0, 0):Move(0, 1.62, 1.6):Turn(0, 0, i * 90))
		end
		local glass =
			Bits.open(Shape, { { 0, 0.42 }, { 0.7, 0.36 }, { 1.2, 0.18 }, { 1.45, 0 } }, 0xE8D79A, 24, 0)
				:Turn(90, 0, 0)
				:Move(0, 0, 1.45)
		-- A star itself: big eyes, long lashes.
		out:Add(eyes(make, 1.02, { look = 20, lash = true, lid = 0.12, skin = MID }), 0, 0.18, 1.97)
		out:Add(Bits.arc(Shape, 0.8, -0.26, 0.1, INK), 0, -0.52, 1.92)
		return whole(make, out, glass)
	end),

	-- Sit down, take the megaphone, and everybody has to act.
	["film/decor_director"] = star(function(make)
		local Shape = make.Shape
		local gold = goldOf(make)
		local out = Shape.new()
		-- Crossed legs, back and front.
		for _, z in { -1.3, 1.3 } do
			for _, side in { -1, 1 } do
				out:Add(
					draw(
						make,
						Bits.post(Shape, { -2.2, 0, 0 }, { 2.2, 0, 0 }, 0.2, LIGHT, 6):Turn(0, 0, side * 40),
						{ rim = 0.06 }
					),
					0,
					1.62,
					z + side * 0.16
				)
			end
			out:Add(draw(make, Shape.ball(0.5, 1):Paint(INK), { rim = 0.05, soft = 180 }), 0, 1.62, z * 1.24)
		end
		for _, side in { -1, 1 } do
			out:Add(
				draw(make, Bits.post(Shape, { 0, 0, -1.6 }, { 0, 0, 1.6 }, 0.2, LIGHT, 6), { rim = 0.06 }),
				side * 1.75,
				0.2,
				0
			)
			out:Add(
				draw(
					make,
					Shape.box(Vector3.new(0.62, 0.36, 3.3), { round = 0.16, steps = 1, colour = PALE }),
					{ rim = 0.07 }
				),
				side * 1.85,
				4.45,
				0
			)
			out:Add(
				draw(
					make,
					Bits.post(Shape, { side * 1.85, 2.9, -1.4 }, { side * 1.85, 7.2, -1.62 }, 0.19, LIGHT, 6),
					{ rim = 0.06 }
				)
			)
			out:Add(
				draw(
					make,
					Bits.post(Shape, { side * 1.85, 2.9, 1.3 }, { side * 1.85, 4.4, 1.3 }, 0.19, LIGHT, 6),
					{ rim = 0.06 }
				)
			)
			out:Add(Shape.ball(0.5, 1):Paint(INK):Soft(180):Calm(0.7), side * 1.85, 7.35, -1.62)
		end
		-- Canvas that sags where he has sat for thirty years.
		out:Add(draw(
			make,
			Shape.sheet(3.9, 2.9, {
				cells = { 6, 3 },
				thick = 0.26,
				colour = COAL,
				height = function(u)
					return 2.98 - 0.34 * math.sin(u * math.pi)
				end,
			}),
			{ rim = 0.07 }
		))
		out:Add(
			draw(
				make,
				Shape.box(Vector3.new(4.1, 2.1, 0.36), { round = 0.16, steps = 2, colour = COAL })
					:Move(0, 6.05, -1.5),
				{ rim = 0.09 }
			)
		)
		-- The boss: a pale face, a monocle, a moustache, one brow up.
		out:Add(mask(Shape, 3, 1.75), 0, 6.08, -1.3)
		out:Add(eyes(make, 0.82, { look = -30, lid = 0.24, tilt = 0.1 }), 0, 6.38, -1.25)
		out:Add(
			Shape.tube(
				Bits.ring(16, 0.5),
				0.065,
				{ closed = true, sides = 5, smooth = 0, colour = gold, soft = 180 }
			)
				:Calm(0.7)
				:Scale(0.9, 1.15, 1),
			0.37,
			6.38,
			-1.1
		)
		out:Add(Bits.line(Shape, { { 0.82, 6.2 }, { 1.15, 5.8 }, { 1.05, 5.3 } }, 0.05, gold), 0, 0, -1.2)
		for _, side in { -1, 1 } do
			out:Add(
				Bits.line(Shape, {
					{ side * 0.02, 0 },
					{ side * 0.34, 0.1 },
					{ side * 0.68, -0.04 },
					{ side * 0.88, 0.16 },
				}, 0.2, INK),
				0,
				5.68,
				-1.18
			)
			out:Add(
				Bits.line(Shape, { { -0.3, 0 }, { 0, 0.1 }, { 0.3, 0.02 } }, 0.13, INK),
				side * 0.42,
				7.02 + 0.14 * side,
				-1.22
			)
		end
		-- His beret hangs on the post; the star of his house is on the back.
		out:Add(
			draw(
				make,
				pot(Shape, { { 0, 0.62 }, { 0.62, 0.52 }, { 1.05, 0.2 }, { 0.75, 0 }, { 0, 0 } }, INK, 16),
				{ rim = 0.06 }
			):Turn(0, 0, 22),
			-1.75,
			7.35,
			-1.55
		)
		out:Add(
			Shape.slab(Shape.Outline.star(5, 0.75, 0.34), 0.1, { colour = gold }):Calm(0.6):Minor(),
			0,
			6.05,
			-1.76
		)
		-- An arm grows out of the rest and holds the megaphone up: he never has to lift it.
		out:Add(
			draw(
				make,
				hose(
					Shape,
					{ { 1.9, 4.5, 0.9 }, { 2.9, 4.1, 1.1 }, { 3.35, 4.5, 0.95 }, { 2.75, 4.75, 0.9 } },
					0.17,
					INK,
					7
				),
				{ rim = 0.055, soft = 180 }
			)
		)
		out:Add(glove(make, 1.15):Turn(0, 0, 14), 2.62, 4.25, 0.72)
		-- Coffee number nine.
		local cup = draw(
			make,
			pot(
				Shape,
				{ { 0, 0 }, { 0.32, 0 }, { 0.42, 0.62 }, { 0.36, 0.62 }, { 0.3, 0.45 }, { 0, 0.45 } },
				PAPER,
				12
			),
			{ rim = 0.045 }
		)
		cup:Add(Bits.disc(Shape, 0.6, 0.6, INK, 10):Turn(-90, 0, 0), 0, 0.5, 0)
		out:Add(cup, -2.6, 0, 1.7)
		return whole(make, out)
	end),
	["film/decor_megaphone"] = function(make)
		-- Opens along +z.
		local Shape = make.Shape
		local gold = goldOf(make)
		local cone = pot(Shape, {
			{ 0, -1.5 },
			{ 0.36, -1.5 },
			{ 0.42, -1.3 },
			{ 0.34, -1.1 },
			{ 0.62, -0.2 },
			{ 0.98, 0.8 },
			{ 1.3, 1.3 },
			{ 1.36, 1.42 },
			{ 1.18, 1.36 },
			{ 0.7, 0.4 },
			{ 0, -0.3 },
		}, gold, 18, { smooth = 0 })
		local f = cone.f
		for t = 1, #f, 3 do
			local y = (cone.y[f[t]] + cone.y[f[t + 1]] + cone.y[f[t + 2]]) / 3
			local r = 0
			for k = t, t + 2 do
				r = math.max(r, math.sqrt(cone.x[f[k]] ^ 2 + cone.z[f[k]] ^ 2))
			end
			local tone = if y < -1.15
				then INK
				elseif y > 0 and r < 1.2 and cone.y[f[t]] + 0.9 > r * 1.55 then nil
				else nil
			if tone then
				cone.c[t], cone.c[t + 1], cone.c[t + 2] = tone, tone, tone
			end
		end
		local out = draw(make, cone, { rim = 0.07, line = INK })
		-- Dark inside, with a tongue: it does the talking.
		out:Add(Bits.disc(Shape, 2.1, 2.1, INK, 20):Turn(-90, 0, 0), 0, 1.24, 0)
		out:Add(Bits.disc(Shape, 1.1, 0.8, 0xA39E95, 14):Turn(-90, 0, 0), 0, 1.27, 0.45)
		out:Turn(90, 0, 0)
		for i = 0, 1 do
			out:Add(
				Bits.line(Shape, { { -0.12, 0, 0 }, { 0.12, 0, 0 } }, 0.1, INK),
				0,
				0.9 + 0.32 * i,
				0.4 + 0.6 * i
			)
		end
		return whole(make, out)
	end,

	-- A lamp post who has waited all day for the night, to dance.
	["film/decor_lamp"] = function(make)
		local Shape = make.Shape
		local out = draw(
			make,
			pot(Shape, {
				{ 0, 1 },
				{ 0.62, 0.95 },
				{ 0.8, 0.66 },
				{ 1.4, 0.5 },
				{ 1.72, 0.26 },
				{ 1.75, 0 },
				{ 0, 0 },
			}, COAL, 22, { smooth = 1 }),
			{ rim = 0.09 }
		)
		out:Add(
			Shape.tube(
				Bits.ring(20, 1.44, true),
				0.07,
				{ closed = true, sides = 5, smooth = 0, colour = PALE, soft = 180 }
			):Calm(0.7),
			0,
			0.52,
			0
		)
		-- He has danced so long that the kerb has cracks. A wallflower watches.
		out:Add(
			Bits.line(
				Shape,
				{ { 1.7, 0.03, 0.6 }, { 2.3, 0.03, 1 }, { 2.4, 0.03, 1.4 }, { 3, 0.03, 1.6 } },
				0.09,
				INK
			)
		)
		for i = 0, 1 do
			local a = 1.1 + i * 0.8
			out:Add(
				shine(Shape, 0.42, 0):Turn(-60, 90 - math.deg(a), 0),
				math.cos(a) * 1.15,
				0.68,
				math.sin(a) * 1.15
			)
		end
		return whole(make, out)
	end,
	["film/decor_lamp_body"] = star(function(make)
		-- Sways around its foot, at the origin.
		local Shape = make.Shape
		local gold = goldOf(make)
		local post = hose(
			Shape,
			{ { 0, 0, 0 }, { 0.42, 2.2, 0 }, { -0.36, 4.6, 0 }, { 0.12, 6.6, 0 }, { 0, 7.7, 0 } },
			function(t)
				return 0.36 - 0.1 * math.sin(t * math.pi)
			end,
			INK,
			10
		)
		local out = draw(make, post, { rim = 0.08, soft = 180 })
		-- Rings on the post, light down one side.
		for _, at in { { 0.33, 1.4 }, { -0.12, 3.6 } } do
			out:Add(
				Shape.tube(
					Bits.ring(12, 0.36, true),
					0.11,
					{ closed = true, sides = 5, smooth = 0, colour = LIGHT, soft = 180 }
				):Calm(0.7),
				at[1],
				at[2],
				0
			)
		end
		-- One hand on the hat's brim, one flung out.
		out:Add(
			draw(
				make,
				hose(
					Shape,
					{ { 0, 5.4, 0 }, { 1.4, 4.6, 0.3 }, { 2.5, 5.2, 0.6 }, { 3, 6.2, 0.8 } },
					0.17,
					INK,
					8
				),
				{ rim = 0.06, soft = 180 }
			)
		)
		out:Add(glove(make, 1.3):Turn(0, 0, -24), 3, 6.1, 0.8)
		out:Add(
			draw(
				make,
				hose(
					Shape,
					{ { 0, 5.4, 0 }, { -1.5, 5.3, 0.4 }, { -2.7, 6.8, 0.7 }, { -2.2, 8.8, 0.8 } },
					0.17,
					INK,
					8
				),
				{ rim = 0.06, soft = 180 }
			)
		)
		out:Add(glove(make, 1.3, -1):Turn(0, 0, -28), -2.3, 8.7, 0.75)
		out:Add(tie(make, 1.5, gold), 0.03, 7.25, 0.42)
		-- The collar of the lantern, four thin bars, the hat.
		out:Add(
			draw(
				make,
				pot(
					Shape,
					{ { 0, 0.34 }, { 0.95, 0.34 }, { 1.05, 0.15 }, { 0.5, -0.25 }, { 0, -0.25 } },
					COAL,
					16
				),
				{ rim = 0.06 }
			),
			0,
			7.75,
			0
		)
		out:Add(hat(make, 1.12, gold):Turn(0, 0, 9), -0.12, 10, 0)
		local glow = Shape.ball(Vector3.new(2.7, 2.5, 2.7), 3):Paint(0xE8D79A):Soft(180):Move(0, 9, 0)
		local face = Shape.new()
		Bits.on(glow, eyes(make, 0.98, { look = 30 }), 0, 9.28, face, 0.05)
		Bits.on(glow, grin(Shape, 1.2, 0.6), 0, 8.62, face, 0.05)
		out:Add(face)
		return whole(make, out, glow)
	end),

	-- A steam engine for small passengers; it goes around its own station.
	["film/decor_station"] = star(function(make)
		local Shape = make.Shape
		local gold = goldOf(make)
		local out = Shape.new()
		for _, r in { 5.25, 6.55 } do
			local rail = Shape.tube(
				Bits.ring(36, r, true),
				0.17,
				{ closed = true, smooth = 0, sides = 4, colour = PALE, soft = 180 }
			)
			rail:Paint(function(_, _, _, _, ny)
				return if ny > 0.2 then PAPER else DARK
			end)
			out:Add(rail:Calm(0.7), 0, 0.42, 0)
		end
		-- Sleepers, none quite straight.
		Bits.around(20, function(a, i)
			out:Add(
				Shape.box(Vector3.new(2.3, 0.26, 0.62), { colour = if i % 2 == 0 then DARK else COAL })
					:Calm(0.6)
					:Turn(0, -math.deg(a) + 5 * math.sin(i * 5), 0),
				math.cos(a) * 5.9,
				0.15,
				math.sin(a) * 5.9
			)
		end)
		-- The platform is the size of one suitcase.
		out:Add(
			draw(
				make,
				pot(
					Shape,
					{ { 0, 0.62 }, { 2.3, 0.6 }, { 2.5, 0.42 }, { 2.5, 0 }, { 0, 0 } },
					LIGHT,
					24,
					{ smooth = 0 }
				),
				{ rim = 0.08 }
			)
		)
		out:Add(Bits.open(Shape, { { 2.2, 0.63 }, { 1.9, 0.635 } }, INK, 24, 0):Calm(0.8):Minor())
		local case = draw(
			make,
			Shape.box(Vector3.new(1.2, 0.8, 0.42), { round = 0.12, steps = 1, colour = MID }),
			{ rim = 0.05 }
		)
		case:Add(Bits.arc(Shape, 0.4, 0.22, 0.1, INK), 0, 0.4, 0)
		for _, side in { -1, 1 } do
			case:Add(Shape.box(Vector3.new(0.12, 0.82, 0.46), { colour = INK }), side * 0.36, 0, 0)
		end
		out:Add(case:Turn(0, -20, 0), 1.2, 1.05, 1.1)
		out:Add(draw(make, Bits.post(Shape, { 0, 0.5, 0 }, { 0, 5.1, 0 }, 0.22, INK, 9), { rim = 0.06 }))
		for _, y in { 0.75, 4.7 } do
			out:Add(
				draw(
					make,
					pot(Shape, { { 0, 0.2 }, { 0.42, 0.16 }, { 0.5, -0.1 }, { 0, -0.14 } }, LIGHT, 12),
					{ rim = 0.05 }
				),
				0,
				y,
				0
			)
		end
		-- The clock: its hands are its moustache, and always say ten past ten.
		local clock = pot(
			Shape,
			{ { 0, 0.42 }, { 1.38, 0.42 }, { 1.62, 0.28 }, { 1.62, -0.28 }, { 1.38, -0.42 }, { 0, -0.42 } },
			INK,
			24,
			{ floor = true }
		):Turn(90, 0, 0)
		draw(make, clock, { rim = 0.09 })
		for _, side in { 1, -1 } do
			local face = Bits.disc(Shape, 2.7, 2.7, PAPER, 24)
			for i = 0, 11 do
				local a = i / 12 * 2 * math.pi
				face:Add(
					Bits.disc(Shape, if i % 3 == 0 then 0.13 else 0.07, 0.24, INK, 4)
						:Turn(0, 0, math.deg(a) - 90),
					math.cos(a) * 1.15,
					math.sin(a) * 1.15,
					0.02
				)
			end
			if side > 0 then
				face:Add(eyes(make, 0.72, { look = 120, lid = 0.14 }), 0, 0.3, 0.03)
				for _, way in { -1, 1 } do
					face:Add(
						Bits.line(Shape, {
							{ way * 0.04, -0.34 },
							{ way * 0.4, -0.36 },
							{ way * (if way < 0 then 0.72 else 0.85), -0.08 },
						}, 0.2, INK),
						0,
						0,
						0.06
					)
				end
				face:Add(Bits.disc(Shape, 0.26, 0.24, gold, 10), 0, -0.3, 0.16)
				face:Add(Bits.arc(Shape, 0.42, -0.12, 0.08, INK), 0, -0.66, 0.04)
			else
				for _, way in { -1, 1 } do
					face:Add(
						Bits.line(Shape, { { 0, 0 }, { way * 0.4, 0.3 }, { way * 0.75, 0.55 } }, 0.14, INK),
						0,
						0,
						0.05
					)
				end
			end
			clock:Add(face:Turn(0, if side > 0 then 0 else 180, 0), 0, 0, side * 0.44)
		end
		out:Add(clock, 0, 6.45, 0)
		out:Add(hat(make, 0.72, gold, "bowler"):Turn(0, 0, -14), 0.42, 7.98, 0)
		return whole(make, out)
	end),
	["film/decor_engine"] = star(function(make)
		-- Drives along +z, its wheels on y = 0.
		local Shape = make.Shape
		local gold = goldOf(make)
		local boiler = pot(Shape, {
			{ 0, 1.72 },
			{ 0.88, 1.68 },
			{ 1.06, 1.45 },
			{ 1.06, -1.2 },
			{ 0, -1.2 },
		}, COAL, 18, { smooth = 0 }):Turn(90, 0, 0):Move(0, 1.95, 0.6)
		local out = draw(make, boiler, { rim = 0.08 })
		for _, z in { 0, 1.1 } do
			out:Add(
				Shape.tube(
					Bits.ring(18, 1.1),
					0.09,
					{ closed = true, sides = 5, smooth = 0, colour = PALE, soft = 180 }
				):Calm(0.7),
				0,
				1.95,
				z
			)
		end
		-- The cab with a round window; a roof that bounces.
		out:Add(
			draw(
				make,
				Shape.box(Vector3.new(2.35, 2.5, 1.5), { round = 0.24, steps = 1, colour = DARK })
					:Move(0, 2.45, -1.3),
				{ rim = 0.07 }
			)
		)
		out:Add(
			draw(
				make,
				Shape.box(
					Vector3.new(2.95, 0.4, 2.15),
					{ round = 0.18, steps = 1, bulge = 0.1, colour = INK }
				)
					:Move(0, 3.85, -1.3),
				{ rim = 0.07 }
			)
		)
		out:Add(
			draw(
				make,
				Shape.box(Vector3.new(1.7, 0.42, 4), { round = 0.12, steps = 1, colour = INK })
					:Move(0, 0.95, -0.05),
				{ rim = 0.05 }
			)
		)
		for _, side in { -1, 1 } do
			local window = Bits.disc(Shape, 1, 1.15, INK, 14)
			window:Add(Bits.disc(Shape, 0.8, 0.95, PAPER, 14), 0, 0, 0.02)
			window:Add(Bits.line(Shape, { { -0.2, -0.15 }, { 0.2, 0.25 } }, 0.09, LIGHT), 0, 0, 0.03)
			out:Add(window:Turn(0, side * 90, 0), side * 1.2, 2.75, -1.3)
			for i, z in { -1.35, 0.1, 1.35 } do
				out:Add(
					wheel(make, if i == 3 then 0.52 else 0.68, 0.3, if i == 3 then LIGHT else PALE, side),
					side * 1.05,
					if i == 3 then 0.52 else 0.68,
					z
				)
			end
			out:Add(
				draw(
					make,
					Bits.post(Shape, { side * 1.3, 0.6, -1.5 }, { side * 1.3, 0.75, 0.3 }, 0.1, LIGHT, 6),
					{ rim = 0.04 }
				)
			)
		end
		-- The golden funnel, a bell-shaped one, and a dome behind it.
		local stack = pot(Shape, {
			{ 0, 1.42 },
			{ 0.5, 1.4 },
			{ 0.78, 1.2 },
			{ 0.7, 0.95 },
			{ 0.36, 0.5 },
			{ 0.34, 0 },
			{ 0.5, -0.12 },
			{ 0, -0.12 },
		}, gold, 16, { smooth = 1 })
		draw(make, stack, { rim = 0.07, line = INK })
		stack:Add(Bits.disc(Shape, 0.9, 0.9, INK, 14):Turn(-90, 0, 0), 0, 1.45, 0)
		out:Add(stack, 0, 2.98, 1.4)
		out:Add(
			draw(
				make,
				pot(
					Shape,
					{ { 0, 0.62 }, { 0.32, 0.52 }, { 0.44, 0.2 }, { 0.44, -0.15 }, { 0, -0.15 } },
					LIGHT,
					12
				),
				{ rim = 0.05 }
			),
			0,
			3,
			0.35
		)
		-- He is out of breath and loves it. The cowcatcher is his moustache.
		out:Add(Bits.disc(Shape, 1.86, 1.86, PAPER, 22), 0, 1.98, 2.35)
		out:Add(eyes(make, 0.78, { look = -30 }), 0, 2.3, 2.4)
		out:Add(Shape.ball(Vector3.new(0.42, 0.36, 0.4), 2):Paint(INK):Soft(180):Calm(0.7), 0, 1.86, 2.5)
		out:Add(grin(Shape, 0.9, 0.42), 0, 1.62, 2.4)
		for i = -3, 3 do
			out:Add(
				Bits.post(
					Shape,
					{ i * 0.2, 1.02, 2 },
					{ i * 0.34, 0.16, 2.72 - 0.05 * i * i },
					0.085,
					PALE,
					5
				)
					:Calm(0.7)
			)
		end
		out:Add(
			draw(
				make,
				Shape.box(Vector3.new(2.1, 0.24, 0.3), { round = 0.08, steps = 1, colour = INK }),
				{ rim = 0.045 }
			),
			0,
			1,
			2.05
		)
		return whole(make, out)
	end),
	["film/decor_wagon"] = function(make)
		local Shape = make.Shape
		local out = draw(
			make,
			pot(
				Shape,
				{
					{ 0, 0 },
					{ 1.25, 0 },
					{ 1.42, 0.3 },
					{ 1.62, 1.05 },
					{ 1.5, 1.12 },
					{ 1.3, 0.55 },
					{ 0, 0.5 },
				},
				LIGHT,
				16,
				{
					smooth = 0,
					-- A tub with four sides, the corners soft.
					wave = function(a)
						return 0.9 / math.max(math.abs(math.cos(a)), math.abs(math.sin(a))) ^ 0.7
					end,
				}
			):Scale(0.78, 1, 0.92):Move(0, 0.9, 0),
			{ rim = 0.07 }
		)
		-- A cushion that has been sat on by everybody.
		out:Add(
			draw(make, Shape.ball(Vector3.new(1.75, 0.5, 2.05), 2, 3):Paint(INK), { rim = 0.05, soft = 180 }),
			0,
			1.56,
			0
		)
		for _, side in { -1, 1 } do
			for _, z in { -0.85, 0.85 } do
				out:Add(wheel(make, 0.55, 0.26, PALE, side), side * 1, 0.55, z)
			end
		end
		out:Add(
			draw(
				make,
				hose(Shape, { { 0, 0.8, 1.2 }, { 0, 0.62, 1.55 }, { 0, 0.85, 1.85 } }, 0.1, INK, 6),
				{ rim = 0.04, soft = 180 }
			)
		)
		-- Its face: a bit sick from going round.
		out:Add(eyes(make, 0.5, { look = 215, lid = 0.2 }), 0, 1.55, 1.5)
		out:Add(
			Bits.line(Shape, { { -0.26, 0 }, { -0.09, 0.09 }, { 0.09, -0.04 }, { 0.26, 0.07 } }, 0.07, INK),
			0,
			1.13,
			1.42
		)
		out:Add(
			Shape.slab(Shape.Outline.star(5, 0.3, 0.14), 0.08, { colour = goldOf(make) })
				:Calm(0.6)
				:Minor()
				:Turn(0, 90, 0),
			1.17,
			1.45,
			0
		)
		return whole(make, out)
	end,

	-- A revolving door. Whoever goes in comes out as somebody else.
	["film/decor_door"] = star(function(make)
		local Shape = make.Shape
		local gold = goldOf(make)
		local out = Shape.new()
		for _, x in { 0, math.pi } do
			local wall = Shape.sheet(1, 1, {
				cells = { 10, 1 },
				thick = 0.4,
				colour = DARK,
				at = function(u, v)
					local a = (u - 0.5) * 1.7 + x
					return math.cos(a) * 3.2, (1 - v) * 7, -math.sin(a) * 3.2
				end,
			})
			out:Add(draw(make, wall, { rim = 0.08 }))
			-- Panels: a tall window with a glint, wood below.
			for k = -1, 1 do
				local a = x + k * 0.52
				local pane = Shape.slab(Shape.Outline.rect(1.25, 3.5, 0.55, 2), 0.1, { colour = PAPER })
					:Calm(0.8)
					:Minor()
				pane:Add(
					Shape.slab(Shape.Outline.rect(1.05, 3.3, 0.48, 2), 0.1, { colour = 0xA9B0B8 })
						:Calm(0.8)
						:Minor(),
					0,
					0,
					0.03
				)
				pane:Add(Bits.disc(Shape, 0.16, 1.7, PAPER, 6):Turn(0, 0, -20), -0.12, 0.4, 0.1)
				pane:Add(Bits.disc(Shape, 0.09, 1, PAPER, 6):Turn(0, 0, -20), 0.2, 0.1, 0.1)
				out:Add(pane:Turn(0, 90 + math.deg(a), 0), math.cos(a) * 3.42, 4.45, -math.sin(a) * 3.42)
				local low = Shape.slab(Shape.Outline.rect(1.2, 1.35, 0.15, 1), 0.1, { colour = MID })
					:Calm(0.8)
					:Minor()
				low:Add(Bits.disc(Shape, 0.55, 0.55, COAL, 4), 0, 0, 0.07)
				out:Add(low:Turn(0, 90 + math.deg(a), 0), math.cos(a) * 3.42, 1.4, -math.sin(a) * 3.42)
			end
			-- Posts at both ends of the wall.
			for _, side in { -1, 1 } do
				local a = x + side * 0.85
				out:Add(
					draw(
						make,
						Bits.post(
							Shape,
							{ math.cos(a) * 3.2, 0.2, -math.sin(a) * 3.2 },
							{ math.cos(a) * 3.2, 7, -math.sin(a) * 3.2 },
							0.3,
							INK,
							7
						),
						{ rim = 0.07 }
					)
				)
			end
		end
		-- The roof with its canopy, the bulbs of a theatre along it.
		out:Add(
			draw(
				make,
				pot(Shape, {
					{ 0, 1.75 },
					{ 1.6, 1.62 },
					{ 2.8, 1.2 },
					{ 3.35, 0.95 },
					{ 3.8, 0.85 },
					{ 3.95, 0.45 },
					{ 3.8, 0 },
					{ 0, 0 },
				}, COAL, 26, { smooth = 0 }),
				{ rim = 0.1 }
			),
			0,
			7,
			0
		)
		out:Add(
			draw(
				make,
				pot(
					Shape,
					{ { 0, 0.32 }, { 3.6, 0.3 }, { 3.85, 0.14 }, { 3.85, 0 }, { 0, 0 } },
					LIGHT,
					32,
					{ smooth = 0 }
				),
				{ rim = 0.07 }
			)
		)
		out:Add(Bits.open(Shape, { { 3.3, 0.33 }, { 2.9, 0.335 } }, INK, 32, 0):Calm(0.8):Minor())
		local glow = Shape.new()
		for i = 0, 11 do
			local a = i / 12 * 2 * math.pi
			if math.sin(a) < 0.72 then
				glow:Add(
					Shape.ball(0.44, 1):Turn(31.7, 0, 0):Paint(0xE8D79A):Soft(180):Minor(),
					math.cos(a) * 3.98,
					7.45,
					math.sin(a) * 3.98
				)
			end
		end
		-- The sign over the way in: the face of a doorman who has seen everything.
		local sign = Shape.slab(Shape.Outline.rect(4.9, 2, 0.9, 5), 0.4, { colour = INK })
		draw(make, sign, { rim = 0.1 })
		sign:Add(mask(Shape, 4.3, 1.75), 0, 0, 0.23)
		sign:Add(eyes(make, 1.05, { look = 0, lid = 0.42 }), 0, 0.22, 0.28)
		sign:Add(Bits.line(Shape, { { -0.5, -0.08 }, { 0, 0 }, { 0.5, 0.1 } }, 0.13, INK), 0, -0.58, 0.29)
		for _, side in { -1, 1 } do
			sign:Add(
				Shape.slab(Shape.Outline.star(5, 0.36, 0.16), 0.08, { colour = gold }):Calm(0.6):Minor(),
				side * 1.55,
				-0.1,
				0.29
			)
		end
		out:Add(sign, 0, 8, 3.65)
		out:Add(hat(make, 1.15, gold):Turn(0, 0, -7), 0.2, 8.7, 0)
		return whole(make, out, glow)
	end),
	["film/decor_door_wings"] = function(make)
		-- Turn around y.
		local Shape = make.Shape
		local gold = goldOf(make)
		local out = draw(make, Bits.post(Shape, { 0, 0.35, 0 }, { 0, 6.95, 0 }, 0.24, INK, 9), { rim = 0.06 })
		for i = 0, 3 do
			local pane = Shape.new()
			for _, box in
				{
					{ 0.24, 6.3, 2.72, 3.55, LIGHT },
					{ 2.5, 0.28, 1.45, 6.55, LIGHT },
					{ 2.5, 0.24, 1.45, 2.5, LIGHT },
					{ 2.5, 1.9, 1.45, 1.4, MID },
				}
			do
				pane:Add(Shape.box(Vector3.new(box[1], box[2], 0.2), { colour = box[5] }), box[3], box[4], 0)
			end
			draw(make, pane, { rim = 0.05 })
			for _, side in { -1, 1 } do
				pane:Add(
					Bits.disc(Shape, 1.3, 1, DARK, 4):Turn(0, if side < 0 then 180 else 0, 0),
					1.45,
					1.4,
					side * 0.12
				)
				-- A golden bar to push.
				pane:Add(
					Shape.box(Vector3.new(2.3, 0.17, 0.1), { colour = gold }):Calm(0.7):Minor(),
					1.45,
					3.5,
					side * 0.17
				)
			end
			out:Add(pane:Turn(0, i * 90, 0))
		end
		return whole(make, out)
	end,
}
