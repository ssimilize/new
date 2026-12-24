-- Decor of Fluff Peaks: combed fur, soft snow, wool, breath in the air. What each does: src/shared/Acts/fluff.luau.
-- Fur lies in one direction and takes the light of the body below it: only its tips are seen.
local Bits = require(script.Parent.Parent.Bits)

local SNOW, SHADE, SKY = 0xFFFFFF, 0x9DB4F0, 0x6DB9F7
local WOOD, DARK, RED, ROSE, GOLD = 0xA97450, 0x7C5138, 0xF0506A, 0xFFA9C6, Bits.GOLD
local GRASS, CREAM, PINE = 0x7FD0A2, 0xFFF3DC, 0x3E8F86

-- Snow is never grey: what looks down turns blue.
local function frost(Shape, shape, share)
	local Colour = Shape.Colour
	return shape:Paint(function(_, _, _, _, ny, _, colour)
		local light = math.clamp(0.62 + ny * 0.62, 0, 1)
		return Colour.mix(Colour.mix(colour, SHADE, share or 0.5), colour, light)
	end)
end

--[[
	Fur, combed. Seven triangles a lock.
	  many, long, wide (share of long)    lift  how far the tips stand off (0.3)    wild  how untidy (0.35)
	  comb  { x, y, z } or a function of the place      where  only there      tip  colour of the tips
]]
local function fur(Shape, body, o)
	local Colour = Shape.Colour
	local random = Shape.stream((o.seed or 1) * 7 + 4)
	local out = Shape.new()
	out.u, out.v, out.w = {}, {}, {}
	local lift, wild = o.lift or 0.3, o.wild or 0.35
	for _, at in body:Spots(o.many, o.seed or 1, { where = o.where, apart = o.long * 0.42 }) do
		local x, y, z, nx, ny, nz = at[1], at[2], at[3], at[4], at[5], at[6]
		local comb = o.comb or { 0, -1, 0.12 }
		if type(comb) == "function" then
			comb = comb(x, y, z)
		end
		local dx = comb[1] + (random() - 0.5) * wild * 2
		local dy = comb[2] + (random() - 0.5) * wild
		local dz = comb[3] + (random() - 0.5) * wild * 2
		local along = dx * nx + dy * ny + dz * nz
		dx, dy, dz = dx - nx * along, dy - ny * along, dz - nz * along
		local far = math.max(math.sqrt(dx * dx + dy * dy + dz * dz), 1e-3)
		dx, dy, dz = dx / far, dy / far, dz / far
		local sx, sy, sz = ny * dz - nz * dy, nz * dx - nx * dz, nx * dy - ny * dx
		local l = o.long * (0.75 + 0.5 * random())
		local w = l * (o.wide or 0.6)
		local tone = at[7]
		local tip = if o.tip then Colour.of(o.tip) else Colour.light(tone, 0.22)
		local function point(side, down, up)
			local n = out:Vertex(
				x + sx * side * w + dx * down * l + nx * up * l,
				y + sy * side * w + dy * down * l + ny * up * l,
				z + sz * side * w + dz * down * l + nz * up * l
			)
			-- The light of the body, tipped a little to each side so that a lock reads as one.
			out.u[n], out.v[n], out.w[n] = nx + sx * side * 0.5, ny + sy * side * 0.5, nz + sz * side * 0.5
			return n
		end
		local a, r, b = point(0.42, -0.1, -0.06), point(0, -0.14, 0.05), point(-0.42, -0.1, -0.06)
		local c, e, d =
			point(0.4, 0.45, lift * 0.35), point(0, 0.45, lift * 0.35 + 0.12), point(-0.4, 0.45, lift * 0.35)
		local t = point(0, 1, lift)
		local mid = Colour.mix(tone, tip, 0.35)
		local function face(p, q, s, cp, cq, cs)
			out:Triangle(p, q, s, tone, -1, 0)
			local n = #out.f
			out.c[n - 2], out.c[n - 1], out.c[n] = cp, cq, cs
		end
		face(a, r, e, tone, tone, mid)
		face(a, e, c, tone, mid, mid)
		face(r, b, d, tone, tone, mid)
		face(r, d, e, tone, mid, mid)
		face(c, e, t, mid, mid, tip)
		face(e, d, t, mid, mid, tip)
		local under = Colour.dark(tone, 0.16)
		face(a, t, b, under, under, under)
	end
	return out:Minor()
end

-- Tight curls all over: lambs.
local function wool(Shape, body, many, size, seed)
	local random = Shape.stream(seed or 3)
	for _, at in body:Spots(many, seed or 3, { apart = size * 0.6 }) do
		local s = size * (0.85 + 0.45 * random())
		body:Add(
			Shape.ball(s, 2):Paint(at[7]),
			at[1] - at[4] * s * 0.12,
			at[2] - at[5] * s * 0.12,
			at[3] - at[6] * s * 0.12
		)
	end
	return Bits.trim(body)
end

-- Body with baked light, then what is drawn on it, fur last.
local function made(make, shape, extra, options)
	local o = options or {}
	if o.floor then
		Bits.trim(shape, o.floor)
	end
	local coat = o.fur and fur(make.Shape, shape, o.fur)
	shape:Shade(
		o.shade or { top = 0.06, bottom = 0.1, hollow = 0.35, contact = 0.2, edge = 0.08, fall = 0.05 }
	)
	if coat then
		shape:Add(coat)
	end
	if extra then
		shape:Add(extra)
	end
	return { make.Craft.piece(shape, "SmoothPlastic", { reflectance = o.shine }) }
end

-- Snow left lying where a thing stands, with grass looking out of it. list = { { x, z, size, tuft?, flower? }, ... }
local function drift(Shape, into, list)
	for i, at in list do
		local s = at[3]
		local heap = Shape.ball(Vector3.new(s, s * 0.34, s * 0.78), 2, 2.3):Paint(SNOW)
		heap:Turn(0, i * 50, 0):Move(at[1], s * 0.03, at[2])
		into:Add(frost(Shape, Bits.trim(heap, 0), 0.35):Minor())
		if at[4] then
			into:Add(Bits.tuft(Shape, at[4], GRASS, 5, i * 1.7), at[1] + s * 0.36, 0, at[2] + s * 0.2)
		end
		if at[5] then
			into:Add(
				Bits.flower(Shape, 0.8, at[5]):Turn(34, 0, 0),
				at[1] + s * 0.36,
				(at[4] or 0.5) * 0.85,
				at[2] + s * 0.3
			)
		end
	end
	return into
end

-- A knitted hat with a rolled brim and a bobble; its brim at y = 0.
local function beanie(Shape, radius, colour, other)
	local hat = Shape.new()
	local rows = {}
	for i = 0, 5 do
		local a = i / 5 * math.pi / 2
		rows[i + 1] = { math.max(math.cos(a) * radius, 0), math.sin(a) * radius * 1.05 }
	end
	local dome = Bits.open(Shape, rows, colour, 16, 1)
	dome:Fine(radius * 0.5)
	dome:Split(function(x, y, z)
		return 0.13 * radius - math.abs(y - radius * (0.45 + 0.09 * math.sin(math.atan2(z, x) * 8)))
	end, other)
	hat:Add(dome)
	hat:Add(
		Shape.tube(
			Bits.ring(16, radius * 1.02, true),
			radius * 0.2,
			{ closed = true, sides = 6, smooth = 0, colour = other }
		)
	)
	hat:Add(wool(Shape, Shape.ball(radius * 0.6, 1):Paint(other), 8, radius * 0.4, 5), 0, radius * 1.25, 0)
	return hat
end

-- A big coat button with four holes, facing +z.
local function button(Shape, size, colour)
	local out = Shape.lathe(
		{ { 0, 0.16 }, { 0.3, 0.16 }, { 0.38, 0.26 }, { 0.5, 0.2 }, { 0.5, 0 }, { 0, 0 } },
		{ sides = 14, smooth = 0, colour = colour }
	)
	for i = 0, 3 do
		local a = math.rad(45 + 90 * i)
		out:Add(
			Bits.disc(Shape, 0.13, 0.13, Shape.Colour.dark(Shape.Colour.of(colour), 0.55), 8):Turn(-90, 0, 0),
			math.cos(a) * 0.14,
			0.19,
			math.sin(a) * 0.14
		)
	end
	return out:Scale(size):Turn(90, 0, 0)
end

local function star(make)
	return { landmark = true, make = make }
end

return {
	-- A snow globe, and inside it: this ranch, with this snow globe, and inside it ...
	["fluff/decor_globe"] = star(function(make)
		local Shape = make.Shape
		local foot = Bits.open(Shape, {
			{ 3.5, 0 },
			{ 3.95, 0.25 },
			{ 3.95, 0.6 },
			{ 3.6, 0.8, true },
			{ 3.45, 1.7 },
			{ 3.2, 1.9, true },
			{ 3.35, 2.15 },
			{ 2.7, 2.4 },
		}, WOOD, 26, 1)
		foot:Paint(function(_, y, _, _, _, _, colour)
			return if y < 0.72 then DARK else colour
		end)
		foot:Add(
			Shape.tube(
				Bits.ring(24, 3.32, true, 2),
				0.2,
				{ closed = true, sides = 6, smooth = 0, colour = GOLD }
			)
		)
		local extra = Shape.new()
		Bits.on(foot, Bits.face(Shape, 2, { mood = "smile", iris = 0x3FA7E8 }), 0, 1.22, extra, 0.06)
		for _, side in { -1, 1 } do
			Bits.on(foot, Bits.badge(Shape, "star", 0.7, GOLD, 0.12), side * 2.1, 1.2, extra, 0.05)
		end
		drift(Shape, extra, { { -3.5, 1.7, 1.9, 0.9 }, { 3.7, 1.1, 1.5, 0.8, 0xA9C8FF }, { 2.9, -2.8, 1.7 } })
		-- The ranch: hill, fence, seesaw, tree, and a globe.
		local home = frost(Shape, Shape.ball(Vector3.new(5.6, 1.5, 5.6), 3):Paint(SNOW), 0.35)
		home:Add(frost(Shape, Shape.ball(Vector3.new(2.6, 2, 2.2), 3):Paint(0xA8E6B8), 0.3), 1.1, 0.5, -1)
		local toys = Shape.new()
		toys:Add(Shape.ball(Vector3.new(1.2, 0.5, 1), 2):Paint(SNOW), 1.1, 1.35, -1)
		toys:Add(
			Shape.box(Vector3.new(2.6, 0.2, 0.6), { round = 0.08, steps = 1, colour = 0xFFB347 })
				:Turn(0, 12, 16),
			-0.7,
			1.35,
			0.9
		)
		toys:Add(
			Shape.lathe({ { 0, 0.75 }, { 0.14, 0.7 }, { 0.5, 0 }, { 0, 0 } }, { sides = 9, colour = RED }),
			-0.7,
			0.6,
			0.9
		)
		-- One small pet has just been weighed.
		local pet = Shape.ball(0.62, 2):Paint(ROSE)
		for _, side in { -1, 1 } do
			pet:Add(
				Shape.ball(Vector3.new(0.16, 0.34, 0.12), 1):Paint(ROSE):Turn(0, 0, -side * 20),
				side * 0.16,
				0.36,
				0
			)
			pet:Add(Bits.disc(Shape, 0.1, 0.15, Bits.INK, 7), side * 0.12, 0.04, 0.31)
		end
		toys:Add(pet, -1.65, 1.42, 1.15)
		for i = -2, 2 do
			toys:Add(
				Shape.slab(
					{ { -0.16, 0 }, { 0.16, 0 }, { 0.16, 0.7 }, { 0, 0.92 }, { -0.16, 0.7 } },
					0.1,
					{ colour = 0xFFF6E8 }
				),
				i * 0.44 - 0.9,
				0.5,
				-1.5 - 0.12 * i * i * 0.3
			)
		end
		for i, r in { 0.75, 0.55, 0.36 } do
			toys:Add(
				Shape.lathe({ { 0, 0.7 }, { r, 0 }, { 0, 0.08 } }, { sides = 9, colour = PINE }),
				-2.0,
				0.75 + i * 0.42,
				-0.4
			)
		end
		local small = Shape.lathe(
			{ { 0, 0.3 }, { 0.36, 0.28 }, { 0.46, 0 }, { 0, 0 } },
			{ sides = 12, colour = WOOD }
		)
		small:Add(Shape.ball(0.8, 2):Paint(0x9AD8FF), 0, 0.6, 0)
		small:Add(Shape.ball(Vector3.new(0.5, 0.2, 0.5), 1):Paint(SNOW), 0, 0.42, 0.18)
		small:Add(Bits.disc(Shape, 0.16, 0.22, SNOW, 8):Turn(-30, -30, 0), -0.17, 0.83, 0.3)
		toys:Add(small:Scale(1.25), 1.05, 0.55, 1.35)
		home:Add(toys)
		-- Flakes that never land.
		for i = 1, 13 do
			local a, h = i * 2.4, -1 + (i * 0.37 % 1) * 3.4
			local r = 2.5 * math.sqrt(math.max(0, 1 - (h / 3.2) ^ 2)) * (0.5 + 0.5 * (i * 0.61 % 1))
			extra:Add(
				Shape.ball(0.16 + 0.06 * (i % 3), 1):Paint(SNOW):Minor(),
				math.cos(a) * r,
				5.2 + h,
				math.sin(a) * r
			)
		end
		foot:Add(home, 0, 2.35, 0)
		-- Light on the glass.
		extra:Add(
			Bits.line(Shape, { { -2.55, 0.9, 1.95 }, { -2.2, 1.75, 1.75 }, { -1.5, 2.45, 1.6 } }, 0.2, SNOW),
			0,
			4.7,
			0
		)
		extra:Add(Bits.disc(Shape, 0.34, 0.42, SNOW, 12):Turn(-6, -52, 0), -2.58, 4.95, 2.05)
		local glass = Shape.ball(6.6, 5):Paint(0xE6F6FF):Move(0, 4.7, 0)
		return make.Craft.pieces(
			made(make, foot, extra),
			{ make.Craft.piece(glass, "SmoothPlastic", { transparency = 0.78, reflectance = 0.08 }) }
		)
	end),

	-- A cloud that somebody has caught in a basket. Jump in: gone. Then: out again.
	["fluff/decor_pit"] = star(function(make)
		local Shape = make.Shape
		-- Woven: every second strand in front, row by row.
		local rows, sides = 7, 34
		local straw, dark = 0xE8B97C, 0xC58E55
		local tub = Shape.new()
		local ring = {}
		for r = 0, rows do
			ring[r] = {}
			local y = r / rows * 2
			local wide = 4.55 + 0.75 * math.sin(y / 2 * math.pi * 0.62)
			for i = 0, sides - 1 do
				local a = i / sides * 2 * math.pi
				local out = wide + (if (i + r) % 2 == 0 then 0.13 else -0.1)
				ring[r][i] = tub:Vertex(math.cos(a) * out, y, math.sin(a) * out)
			end
		end
		for r = 0, rows - 1 do
			for i = 0, sides - 1 do
				local j = (i + 1) % sides
				tub:Quad(
					ring[r][j],
					ring[r][i],
					ring[r + 1][i],
					ring[r + 1][j],
					if (i // 2 + r) % 2 == 0 then straw else dark,
					0.2,
					0
				)
			end
		end
		tub:Add(Bits.open(Shape, { { 5.05, 2 }, { 4.5, 1.8 }, { 4.3, 0.5 }, { 0, 0.45 } }, 0xB88150, 22, 0))
		-- A plaited rim, two strands around each other, and handles.
		for k = 0, 1 do
			local strand = {}
			for i = 0, 39 do
				local a, b = i / 40 * 2 * math.pi, i / 40 * 2 * math.pi * 10 + k * math.pi
				local r = 5.12 + 0.17 * math.cos(b)
				strand[i + 1] = { math.cos(a) * r, 2.12 + 0.17 * math.sin(b), math.sin(a) * r }
			end
			tub:Add(
				Shape.tube(
					strand,
					0.21,
					{ closed = true, sides = 4, smooth = 0, colour = if k == 0 then straw else 0xF5D09B }
				)
			)
		end
		local extra = Shape.new()
		for _, side in { -1, 1 } do
			tub:Add(Shape.tube({
				{ side * 5.1, 1.7, -0.9 },
				{ side * 6, 2.7, -0.6 },
				{ side * 6, 2.7, 0.6 },
				{ side * 5.1, 1.7, 0.9 },
			}, 0.22, { sides = 6, smooth = 2, colour = dark }))
		end
		-- "Do not feed": a ribbon, and a plaster where it has got out before.
		tub:Add(
			Shape.tube(
				Bits.ring(26, 5.36, true, 1.05),
				0.3,
				{ closed = true, sides = 4, smooth = 0, flat = 0.3, up = Vector3.yAxis, colour = SKY }
			)
		)
		tub:Add(Bits.bow(Shape, 2.2, SKY), 0, 1.1, 5.62)
		tub:Add(Bits.badge(Shape, "heart", 0.6, ROSE), 0, 1.15, 6)
		drift(Shape, extra, { { -4.6, 3.2, 2, 1 }, { 4.7, 3, 1.7, 0.8, ROSE }, { 4.4, -3.4, 2 } })
		return made(make, tub, extra)
	end),
	["fluff/decor_pit_cloud"] = star(function(make)
		local Shape = make.Shape
		local list = { { 0, 1.5, 0, 2.2 }, { 0, 0.4, 0, 3 } }
		Bits.around(5, function(a, i)
			table.insert(list, { math.cos(a) * 1.9, 1.35 + 0.25 * (i % 2), math.sin(a) * 1.9, 1.6 })
		end, 0.3)
		Bits.around(9, function(a, i)
			table.insert(list, { math.cos(a) * 3.1, 0.1 + 0.3 * (i % 2), math.sin(a) * 3.1, 1.35 })
		end)
		local cloud = Shape.puff(list, { detail = 9, blend = 0.22, centre = { 0, 0.5, 0 }, colour = SNOW })
		cloud:Flat(-1)
		frost(Shape, cloud, 0.42)
		local face = Shape.new()
		Bits.on(
			cloud,
			Bits.face(Shape, 2.7, { mood = "grump", iris = 0x6B7BEB, cheeks = 0xFFB3CC }),
			0,
			2.05,
			face,
			0.16,
			true
		)
		return made(make, cloud, face, { floor = -0.9 })
	end),

	-- A walrus with a hair dryer for a nose. Pets come out twice their size.
	["fluff/decor_dryer"] = star(function(make)
		local Shape = make.Shape
		local coat, pale = 0x7C8FE0, 0xDCE6FF
		local walrus = Shape.puff(
			{ { 0, 2.1, -0.7, 2.6 }, { 0, 4.7, 0, 2.05 }, { 0, 1.3, -2.8, 1.5 }, { 0, 1.5, 0.6, 2.2 } },
			{ detail = 7, blend = 0.35, centre = { 0, 3, -0.4 }, colour = coat }
		)
		walrus:Flat(0)
		walrus:Split(function(x, y, z)
			return if z > 0 then 1 - (x / 1.65) ^ 2 - ((y - 1.7) / 1.9) ^ 2 else -1
		end, pale)
		local solid = Shape.new()
		for _, side in { -1, 1 } do
			solid:Add(
				Shape.ball(Vector3.new(2.9, 0.7, 1.5), 2, 2.3):Paint(0x6377CC):Turn(0, side * -32, side * -10),
				side * 2.7,
				0.62,
				1.1
			)
			solid:Add(
				Shape.ball(Vector3.new(1.5, 0.5, 2), 1, 2.3):Soft(180):Paint(0x6377CC):Turn(0, side * 34, 0),
				side * 0.8,
				0.5,
				-4.4
			)
			-- Two fat pads with whiskers, a thick tusk out of each.
			solid:Add(
				Shape.ball(Vector3.new(1.95, 1.5, 1.6), 2, 2.2)
					:Soft(180)
					:Paint(pale)
					:Turn(0, side * 14, side * 8),
				side * 0.8,
				4.02,
				1.85
			)
			for k = -1, 1 do
				solid:Add(Bits.line(Shape, {
					{ side * 1.35, 3.95 + k * 0.2, 2.35 },
					{ side * 2.1, 4 + k * 0.36, 2.45 },
					{ side * 2.8, 3.8 + k * 0.5, 2.15 },
				}, 0.09, SNOW))
			end
			solid:Add(
				Shape.tube(
					{ { side * 0.72, 3.7, 2.1 }, { side * 0.8, 2.75, 2.7 }, { side * 0.7, 1.95, 2.8 } },
					function(t)
						return 0.4 - 0.2 * t
					end,
					{ sides = 9, smooth = 1, cap = "round", colour = CREAM }
				)
			)
			-- Raised eyebrows: he takes his work seriously.
			solid:Add(
				Shape.ball(Vector3.new(1, 0.3, 0.34), 1):Soft(180):Paint(pale):Turn(0, side * 18, side * 16),
				side * 0.98,
				6.12,
				1.62
			)
		end
		local extra = Shape.new()
		for _, side in { -1, 1 } do
			Bits.on(
				walrus,
				Bits.eye(Shape, 0.98, { look = { -side * 0.35, -0.3 }, iris = 0x3FC3C9 }),
				side * 0.95,
				5.28,
				extra,
				0.1
			)
			Bits.on(walrus, Bits.disc(Shape, 0.6, 0.36, Bits.CHEEK, 14), side * 1.55, 4.55, extra, 0.08)
		end
		-- A smile under the nose.
		solid:Add(Shape.ball(Vector3.new(1.05, 0.72, 0.66), 2, 2.2):Soft(180):Paint(0x34396B), 0, 4.62, 2.5)
		solid:Add(Bits.disc(Shape, 0.3, 0.17, 0xAEB9F0, 9):Turn(-30, 0, 0), -0.17, 4.83, 2.79)
		solid:Add(Shape.ball(Vector3.new(0.95, 0.8, 0.9), 2, 2.2):Soft(180):Paint(0xF0607F), 0, 3.3, 2.05)
		-- The dryer in his flipper: a red barrel with a cream mouth and a warm coil, a handle, its lead to the plug.
		solid:Add(Shape.tube({ { 1.5, 3.1, 0.7 }, { 2.4, 2.45, 1.4 }, { 3.05, 2.75, 1.75 } }, function(t)
			return 0.62 - 0.14 * t
		end, { sides = 9, smooth = 1, cap = "round", flat = 0.72, colour = 0x6377CC }))
		local gun = Bits.open(Shape, {
			{ 0, -0.95 },
			{ 0.55, -0.85 },
			{ 0.88, -0.35 },
			{ 0.86, 0.35 },
			{ 0.6, 1.05 },
			{ 0.62, 1.5, true },
			{ 0.8, 1.55 },
			{ 0.8, 1.9 },
			{ 0.62, 1.92 },
			{ 0.5, 1.4 },
		}, RED, 16, 0)
		gun:Paint(function(_, y, _, _, _, _, colour)
			return if y > 1.52 then CREAM elseif y < -0.6 then GOLD else colour
		end)
		gun:Add(Bits.disc(Shape, 1.06, 1.06, 0x5A1A2C, 14):Turn(-90, 0, 0), 0, 1.45, 0)
		gun:Add(
			Shape.tube(
				Bits.ring(12, 0.3, true, 1.56),
				0.09,
				{ closed = true, sides = 4, smooth = 0, colour = 0xFFA63D }
			)
				:Calm(1)
				:Minor()
		)
		gun:Turn(90, 0, 0)
		gun:Add(
			Shape.tube(
				{ { 0, -0.6, -0.1 }, { 0, -1.9, -0.35 } },
				0.32,
				{ sides = 8, smooth = 0, cap = "round", colour = RED }
			)
		)
		gun:Add(Bits.badge(Shape, "star", 0.8, GOLD, 0.14):Turn(0, 90, 0), 0.86, 0, 0)

		solid:Add(gun:Turn(-8, 34, 0), 3.2, 4.3, 1.8)
		-- Curlers: he has done his own hair first.
		for i = -1, 1 do
			local curl = Shape.tube(
				{ { -0.5, 0, 0 }, { 0.5, 0, 0 } },
				0.34,
				{ sides = 9, cap = "flat", colour = if i == 0 then ROSE else 0xFFD27A }
			)
			for _, x in { -0.4, 0.4 } do
				curl:Add(
					Shape.tube(Bits.ring(8, 0.38), 0.08, { closed = true, sides = 3, colour = SNOW })
						:Turn(0, 90, 0),
					x,
					0,
					0
				)
			end
			solid:Add(curl:Turn(0, i * 12, -i * 26), i * 1, 7 - 0.26 * math.abs(i), 0.25)
		end
		-- And the plug.
		solid:Add(Shape.tube({
			{ 3, 2.4, 1.3 },
			{ 3.5, 0.9, 0.7 },
			{ 4.3, 0.16, -0.9 },
			{ 4.9, 0.18, -0.2 },
			{ 4.1, 0.25, 0.3 },
		}, 0.12, { sides = 4, smooth = 1, colour = 0x3D4468 }))
		solid:Add(
			Shape.box(Vector3.new(0.6, 0.5, 0.7), { round = 0.14, steps = 1, colour = 0x3D4468 }),
			4,
			0.3,
			0.5
		)
		for _, side in { -1, 1 } do
			solid:Add(Shape.box(Vector3.new(0.1, 0.1, 0.4), { colour = GOLD }), 4 + side * 0.15, 0.32, 1)
		end
		drift(Shape, extra, { { -3.3, -1.6, 2.2, 1 }, { 3.2, -1.2, 1.8 }, { -3, 2.4, 1.4, 0.8, SKY } })
		Bits.trim(solid)
			:Shade({ top = 0.06, bottom = 0.1, hollow = 0.2, contact = 0.1, edge = 0.1, fall = 0.03 })
		extra:Add(solid)
		return made(make, walrus, extra, {
			fur = {
				many = 78,
				long = 1.1,
				wide = 0.62,
				tip = 0xA9B7F5,
				where = function(x, y, z)
					return not (
							z > -0.1
							and (x * x + (y - 4.8) ^ 2 < 3.6 or (x / 1.9) ^ 2 + ((y - 1.7) / 2.1) ^ 2 < 1)
						) and y > 0.5
				end,
			},
		})
	end),

	-- A yeti who has been waiting for somebody to throw snowballs at.
	["fluff/decor_yeti"] = star(function(make)
		local Shape = make.Shape
		local yeti = Shape.puff({
			{ 0, 2.7, 0, 2.75 },
			{ 0, 5.6, 0.1, 2.3 },
			{ -1.4, 1.2, 0.3, 1.5 },
			{ 1.4, 1.2, 0.3, 1.5 },
		}, { detail = 6, blend = 0.4, centre = { 0, 3.8, 0 }, colour = 0xF6FAFF })
		yeti:Flat(0.35)
		frost(Shape, yeti, 0.4)
		local solid = Shape.new()
		-- His face: bare blue skin, a heart-shaped hairline.
		local skin = Shape.ball(Vector3.new(3.5, 2.7, 1.7), 4, 2.2):Paint(SKY)
		skin:Warp(function(x, y, z)
			return x, y - 0.42 * math.max(0, 1 - math.abs(x) / 0.9) * math.max(0, y) / 1.35, z
		end)
		skin:Move(0, 5.75, (yeti:Front(0, 5.6) or 2.3) - 0.45)
		local extra = Shape.new()
		Bits.on(
			skin,
			Bits.face(Shape, 2.5, { mood = "laugh", open = true, iris = 0xF2A73B, cheeks = 0xFF9CC2 }),
			0,
			5.72,
			extra,
			0.06
		)
		for _, side in { -1, 1 } do
			-- One tooth on each side.
			solid:Add(
				Shape.lathe({ { 0, 0 }, { 0.13, 0 }, { 0, 0.32 } }, { sides = 6, colour = SNOW }),
				side * 0.4,
				5.05,
				2.5
			)
			local horn = Shape.tube(
				{ { side * 1.35, 7.1, 0 }, { side * 2.15, 7.75, 0 }, { side * 2.3, 8.6, 0.1 } },
				function(t)
					return 0.42 - 0.34 * t
				end,
				{ sides = 8, smooth = 2, cap = "round", colour = 0xF6E3BC }
			)
			horn:Split(function(x, y)
				return math.sin((math.abs(x) + y * 1.2) * 8) - 0.45
			end, 0xD9B07A)
			solid:Add(horn)
			-- Big feet, three toes each.
			solid:Add(Shape.ball(Vector3.new(2.1, 1.1, 2.5), 3, 2.4):Paint(SKY), side * 1.45, 0.45, 1.15)
			for k = -1, 1 do
				solid:Add(
					Shape.ball(Vector3.new(0.72, 0.68, 0.74), 2):Paint(0x9AD2FF),
					side * 1.45 + k * 0.6,
					0.42,
					2.3 - 0.14 * k * k
				)
			end
		end
		solid:Add(skin)
		-- Somebody gave him a flower once. He keeps it.
		extra:Add(Bits.flower(Shape, 1.3, ROSE):Turn(62, 0, -24), 1.25, 7.2, 2.2)
		-- His heap: the top one has seen what happens to snowballs.
		for i, at in { { 3.5, 0.6, 1.5 }, { 4.75, 0.6, 1.2 }, { 4.2, 0.6, 2.5 }, { 4.15, 1.5, 1.75 } } do
			local ball = frost(Shape, Shape.ball(1.25, 2):Paint(SNOW), 0.45)
			if i == 4 then
				local worry = Shape.new()
				Bits.on(ball, Bits.face(Shape, 0.8, { mood = "wow", cheeks = false }), 0, 0.05, worry, 0.03)
				ball:Add(worry)
			end
			solid:Add(ball, at[1], at[2], at[3])
		end
		drift(Shape, extra, { { -2.9, 2, 1.8, 0.9 }, { 4.2, 1.7, 3.6 }, { -2.8, -1.7, 2 } })
		Bits.trim(solid)
			:Shade({ top = 0.05, bottom = 0.1, hollow = 0.2, contact = 0.15, edge = 0.08, fall = 0.03 })
		extra:Add(solid)
		return made(make, yeti, extra, {
			fur = {
				many = 135,
				long = 1.35,
				wide = 0.62,
				lift = 0.26,
				wild = 0.3,
				tip = SNOW,
				comb = function(x, y)
					-- From a parting on his head to both sides, then down.
					return if y > 6.6 then { x * 0.9 + 0.1, -0.4, 0.3 } else { 0, -1, 0.05 }
				end,
				where = function(x, y, z)
					return not (z > 0.6 and (x / 1.7) ^ 2 + ((y - 5.7) / 1.3) ^ 2 < 1)
				end,
			},
		})
	end),
	["fluff/decor_yeti_arm"] = function(make)
		-- From the shoulder at the origin along +z.
		local Shape = make.Shape
		local arm = Shape.tube({ { 0, 0, -0.3 }, { 0, -0.6, 1.4 }, { 0, -0.2, 3 } }, function(t)
			return 0.78 + 0.2 * t
		end, { sides = 10, smooth = 2, cap = "round", colour = 0xF6FAFF })
		frost(Shape, arm, 0.55)
		local hand = Shape.ball(Vector3.new(1.5, 1.1, 1.5), 3):Paint(SKY):Move(0, -0.1, 3.75)
		for k = -1, 1 do
			hand:Add(
				Shape.ball(Vector3.new(0.56, 0.56, 0.95), 2):Paint(SKY):Turn(0, k * 24, 0),
				k * 0.52,
				-0.08,
				4.5 - 0.1 * k * k
			)
		end
		hand:Add(Shape.ball(Vector3.new(0.6, 0.8, 0.6), 2):Paint(SKY), 0.35, 0.45, 3.8)
		-- Pads.
		hand:Add(Shape.ball(Vector3.new(0.9, 0.3, 0.8), 2):Paint(0xB5DEFF), 0, -0.6, 3.8)
		hand:Shade({ top = 0.05, bottom = 0.08, hollow = 0.2, contact = 0.1, edge = 0.08 })
		return made(
			make,
			arm,
			hand,
			{ fur = { many = 46, long = 0.95, wide = 0.62, comb = { 0, -0.5, 1 }, tip = SNOW, lift = 0.28 } }
		)
	end,
	["fluff/decor_snowball"] = function(make)
		local Shape = make.Shape
		return made(make, frost(Shape, Shape.ball(1.2, 3):Paint(SNOW):Lumps(0.05, 0.4, 2), 0.45))
	end,

	-- A hot spring of cocoa. The marshmallows are the good seats.
	["fluff/decor_cocoa"] = star(function(make)
		local Shape = make.Shape
		local cup = Bits.open(Shape, {
			{ 3.6, 0 },
			{ 4.2, 0.4 },
			{ 4.85, 1.5 },
			{ 5.05, 2.75 },
			{ 4.95, 3.02 },
			{ 4.7, 3.02 },
			{ 4.5, 2.5 },
		}, RED, 30, 1)
		-- A knitted pattern: a zigzag under the rim, a stitch in every corner.
		local zig = {}
		for i = 0, 35 do
			local a, r = i / 36 * 2 * math.pi, if i % 2 == 0 then 5.06 else 5
			zig[i + 1] = { math.cos(a) * r, if i % 2 == 0 then 2.62 else 2.22, math.sin(a) * r }
		end
		cup:Add(Shape.tube(zig, 0.075, { closed = true, sides = 4, smooth = 0, colour = SNOW }))
		cup:Add(Shape.tube({
			{ 4.7, 2.6, 0 },
			{ 6.3, 2.75, 0 },
			{ 6.75, 1.7, 0 },
			{ 6, 0.8, 0 },
			{ 4.4, 0.8, 0 },
		}, 0.42, { sides = 8, smooth = 3, colour = RED }))
		-- Cocoa with a swirl of cream, and what ran over.
		cup:Add(Bits.open(Shape, { { 4.62, 2.62 }, { 3, 2.64 }, { 0, 2.66 } }, 0x8A4F35, 24, 0))
		local extra = Shape.new()
		local swirl = {}
		for i = 0, 24 do
			local a = i * 0.44
			local r = 0.35 + i * 0.13
			swirl[i + 1] = { math.cos(a) * r, 2.7, math.sin(a) * r }
		end
		extra:Add(Shape.tube(swirl, function(t)
			return 0.32 * math.sin(math.min(1, t * 1.05 + 0.12) * math.pi) + 0.02
		end, { sides = 4, smooth = 0, flat = 0.35, up = Vector3.yAxis, colour = 0xEBC7A4 })
			:Calm(0.6)
			:Minor())
		for _, at in { { 2.62, 1.3 }, { 2.25, 0.75 }, { -0.55, 1.05 }, { 0.75, 0.7 } } do
			local a = at[1]
			local c, s = math.cos(a), math.sin(a)
			cup:Add(Shape.tube({
				{ c * 4.6, 2.72, s * 4.6 },
				{ c * 5.02, 3, s * 5.02 },
				{ c * 5.12, 2.4, s * 5.12 },
				{ c * (5.1 - at[2] * 0.12), 2.6 - at[2], s * (5.1 - at[2] * 0.12) },
			}, function(t)
				return 0.2 + 0.09 * t
			end, { sides = 6, smooth = 2, cap = "round", colour = 0x7A432C }))
		end
		-- A cinnamon stick and a candy cane to stir with.
		cup:Add(
			Shape.tube(
				{ { -2.6, 1.8, -1.2 }, { -4.6, 4.9, -1.9 } },
				0.32,
				{ sides = 8, cap = "flat", colour = 0xB9713F }
			)
		)
		local cane = Shape.tube({
			{ 2.2, 1.6, -2.6 },
			{ 3.5, 4.8, -3.4 },
			{ 3.9, 5.9, -3.6 },
			{ 4.8, 6.1, -3.7 },
			{ 5.1, 5.3, -3.7 },
		}, 0.26, { sides = 6, smooth = 6, cap = "round", colour = SNOW })
		cane:Split(function(x, y, z)
			return math.sin((x + y * 1.3 + z * 0.4) * 5.2)
		end, RED)
		cup:Add(cane)
		Bits.on(cup, Bits.face(Shape, 2.9, { mood = "sleep", cheeks = 0xFFB0A8 }), 0, 1.2, extra, 0.09)
		-- A gingerbread friend leans on the cup: one bite is missing.
		local ginger = Shape.new()
		for _, b in
			{
				{ 0, 1.75, 1.15 },
				{ 0, 0.85, 1.1 },
				{ -0.65, 1.05, 0.6 },
				{ 0.65, 1.05, 0.6 },
				{ -0.4, 0.3, 0.66 },
				{ 0.4, 0.3, 0.66 },
			}
		do
			ginger:Add(
				Shape.ball(Vector3.new(b[3], b[3], 0.34), if b[3] > 1 then 2 else 1, 2.4)
					:Soft(180)
					:Paint(0xD08A4C),
				b[1],
				b[2],
				0
			)
		end
		for _, side in { -1, 1 } do
			ginger:Add(Bits.disc(Shape, 0.14, 0.2, Bits.INK, 8), side * 0.22, 1.82, 0.2)
		end
		ginger:Add(Bits.arc(Shape, 0.4, -0.16, 0.06, SNOW), 0, 1.6, 0.2)
		for k = 0, 1 do
			ginger:Add(Shape.ball(0.2, 1):Paint(if k == 0 then SKY else GOLD), 0, 1.05 - k * 0.36, 0.2)
		end
		extra:Add(ginger:Scale(0.95):Turn(-20, -34, 0), -3.6, 0, 3.7)
		drift(Shape, extra, { { 3.9, 2.9, 2, 0.9 }, { -4.4, 2.6, 1.7 }, { -4, -2.6, 2.2, 1 } })
		return made(make, cup, extra, { shine = 0.02 })
	end),
	["fluff/decor_mallow"] = function(make)
		-- Swims with y = 0 at the cocoa.
		local Shape = make.Shape
		local mallow = Bits.pot(Shape, {
			{ 0, 0.86 },
			{ 0.62, 0.84 },
			{ 1, 0.6 },
			{ 1.08, 0.1 },
			{ 1, -0.4 },
			{ 0, -0.5 },
		}, SNOW, 16, { smooth = 1 })
		mallow:Paint(function(_, y)
			return Shape.Colour.mix(0xD79C7A, SNOW, math.clamp((y + 0.1) / 0.32, 0, 1))
		end)
		local face =
			Bits.face(Shape, 1.05, { mood = "smile", iris = 0xB06A3B }):Turn(-48, 0, 0):Move(0, 0.74, 0.82)
		return made(make, mallow, face)
	end,

	-- An igloo. Small from outside.
	["fluff/decor_igloo"] = star(function(make)
		local Shape = make.Shape
		local Colour = Shape.Colour
		local rows = {}
		for i = 0, 6 do
			local a = i / 6 * math.pi / 2
			rows[i + 1] = { math.max(4.72 * math.cos(a), 0), 5 * math.sin(a) }
		end
		local dome = Bits.open(Shape, rows, 0x7FB2EC, 16, 0)
		-- Every block of its own.
		local blocks = Shape.new()
		local random = Shape.stream(5)
		local function block(place, a0, a1, e0, e1, tone)
			local g = {}
			for r = 0, 1 do -- 0 the foot of the block, 1 its face
				for v = 0, 1 do
					for u = 0, 2 do
						local pad = if r == 1 then 0.075 else 0.02
						local a = a0 + pad + (a1 - a0 - 2 * pad) * u / 2
						local e = (if v == 0 then e0 + pad * 0.7 else e1 - pad * 0.7)
						local x, y, z = place(a, e, if r == 1 then 0.3 else -0.05)
						g[r * 100 + v * 10 + u] = blocks:Vertex(x, y, z)
					end
				end
			end
			local low = Colour.dark(tone, 0.1)
			local function quad(a, b, c, d, colour)
				blocks:Quad(g[a], g[b], g[c], g[d], colour, 0.55, 0)
			end
			for u = 0, 1 do
				quad(101 + u, 100 + u, 110 + u, 111 + u, tone)
				quad(1 + u, 0 + u, 100 + u, 101 + u, low)
				quad(111 + u, 110 + u, 10 + u, 11 + u, Colour.light(tone, 0.4))
			end
			quad(110, 100, 0, 10, low)
			quad(12, 2, 102, 112, low)
		end
		local function round(a, e, out)
			local r = 4.72 + out
			return math.cos(e) * math.cos(a) * r, math.sin(e) * (5 + out), math.cos(e) * math.sin(a) * r
		end
		for row, many in { 15, 14, 12, 9, 5 } do
			local e0, e1 = math.rad((row - 1) * 16.6), math.rad(row * 16.6)
			for i = 1, many do
				local a = (i + 0.5 * (row % 2)) / many * 2 * math.pi
				local tone = Colour.mix(0xA9D8FA, 0xEAF7FF, random())
				block(round, a, a + 2 * math.pi / many, e0, e1, tone)
			end
		end
		-- The porch: an arch of blocks around a warm door.
		for i = 0, 8 do
			local function porch(a, e, out)
				local r = 1.62 + out * 0.9 + (e * 0.2)
				return math.cos(a) * r, 1.3 + math.sin(a) * r, 4.1 + e * 2
			end
			local a0 = math.rad(-46) + i / 9 * math.rad(272)
			-- Two rings, so that the porch has depth.
			for k = 0, 1 do
				block(function(a, e, out)
					local x, y = porch(a, 0, if out > 0 then 0.75 else -0.1)
					return x, math.max(y, 0), 3.7 + k * 0.95 + (1 - e) * 0.95
				end, a0, a0 + math.rad(272) / 9, 0, 1, Colour.mix(0xC9E8FF, SNOW, random()))
			end
			local x0, y0 = math.cos(a0 + 0.26), math.sin(a0 + 0.26)
			blocks:Add(
				Shape.box(
					Vector3.new(1.05, 0.7, 0.5),
					{ round = 0.16, steps = 1, colour = Colour.mix(0xD5EEFF, SNOW, random()) }
				):Turn(0, 0, math.deg(a0 + 0.26) - 90),
				x0 * 1.95,
				math.max(1.3 + y0 * 1.95, 0.3),
				5.6
			)
		end
		local extra = Shape.new()
		extra:Add(Bits.disc(Shape, 3.7, 3.7, 0xFFC765, 24, 0xE86F3C), 0, 1.35, 5.3)
		-- Somebody is at home, and somebody, and somebody.
		for _, at in { { -0.85, 0.95, 0.4 }, { 0.05, 1.7, 0.52 }, { 0.9, 0.85, 0.36 } } do
			local shade = Bits.disc(Shape, at[3] * 3.1, at[3] * 3, 0x9C4326, 16)
			for _, side in { -1, 1 } do
				shade:Add(
					Bits.disc(Shape, at[3] * 0.62, at[3] * 0.95, SNOW, 10),
					side * at[3] * 0.48,
					at[3] * 0.4,
					0.03
				)
				shade:Add(
					Bits.disc(Shape, at[3] * 0.32, at[3] * 0.55, Bits.INK, 8),
					side * at[3] * 0.4,
					at[3] * 0.4,
					0.06
				)
				shade:Add(
					Bits.disc(Shape, at[3] * 0.8, at[3] * 0.95, 0x9C4326, 9),
					side * at[3] * 1.05,
					at[3] * 1.35,
					-0.02
				)
			end
			extra:Add(shade, at[1], at[2], 5.34)
		end
		for _, side in { -1, 1 } do
			Bits.on(
				dome,
				Bits.eye(Shape, 1.35, { look = { -side * 0.25, -0.5 }, iris = 0x4B8BF0 }),
				side * 1.25,
				3.95,
				extra,
				0.42,
				true
			)
			Bits.on(dome, Bits.disc(Shape, 1, 0.6, 0xFFB3CC, 16), side * 2.5, 3, extra, 0.4, true)
		end
		dome:Add(blocks)
		dome:Add(beanie(Shape, 1.5, RED, SNOW):Turn(0, 0, -7), 0.1, 4.95, 0)
		-- Skis in the snow, and a mat.
		for i, x in { 4.6, 5.3 } do
			local ski = Shape.slab(
				{ { -0.26, 0 }, { 0.26, 0 }, { 0.26, 3.6 }, { 0.12, 4.1 }, { -0.12, 4.1 }, { -0.26, 3.6 } },
				0.14,
				{ colour = if i == 1 then 0xFFB347 else 0x54C6B4 }
			)
			dome:Add(ski:Turn(-4, -20, if i == 1 then -7 else 6), x, 0, 2.6)
		end
		dome:Add(
			Shape.box(Vector3.new(2.6, 0.16, 1.2), { round = 0.07, steps = 1, colour = 0xF2917A }),
			0,
			0.08,
			6.6
		)
		extra:Add(Bits.badge(Shape, "heart", 0.8, SNOW, 0.06):Turn(-90, 0, 0), 0, 0.2, 6.6)
		drift(
			Shape,
			extra,
			{ { 4.95, 2.7, 2.4 }, { -3.1, 5, 2.2, 1, SKY }, { 2.9, 5.2, 1.7 }, { -5, 1.4, 2, 0.9 } }
		)
		return made(make, dome, extra, { shine = 0.03 })
	end),

	-- Sheep jump over the gate. Nobody has ever counted to the end.
	["fluff/decor_gate"] = star(function(make)
		local Shape = make.Shape
		local gate, extra = Shape.new(), Shape.new()
		local function log(a, b, r, colour, sides)
			local out = Shape.tube({ a, b }, r, { sides = sides or 9, cap = "flat", colour = colour or WOOD })
			return out
		end
		for _, side in { -1, 1 } do
			gate:Add(log({ side * 2.7, 0, 0 }, { side * 2.6, 3.5, 0 }, 0.46))
			for k = 0, 2 do
				extra:Add(
					Bits.line(Shape, { { 0, 0 }, { 0.05, 0.4 }, { 0, 0.8 } }, 0.07, DARK),
					side * 2.66 + (k - 1) * 0.2,
					0.7 + k * 0.7,
					0.43
				)
			end
			gate:Add(
				frost(Shape, Shape.ball(Vector3.new(1.45, 0.75, 1.4), 2, 2.3):Paint(SNOW), 0.4),
				side * 2.6,
				3.65,
				0
			)
			-- Rope around the ends of the rails.
			for i = 0, 2 do
				gate:Add(
					Shape.tube(
						Bits.ring(8, 0.55, true),
						0.11,
						{ closed = true, sides = 4, smooth = 0, colour = CREAM }
					),
					side * 2.66,
					0.85 + i * 0.95,
					0
				)
			end
		end
		for i = 0, 2 do
			gate:Add(
				log(
					{ -3.3, 0.8 + i * 0.95, 0.42 },
					{ 3.3, 0.9 + i * 0.95 - 0.06 * i, 0.42 },
					0.24,
					0xD09A6B,
					7
				)
			)
			extra:Add(
				frost(Shape, Shape.ball(Vector3.new(2.6 - 0.4 * i, 0.2, 0.44), 1):Soft(180):Paint(SNOW), 0.3):Minor(),
				0.9 - i * 1.1,
				1.05 + i * 0.95,
				0.44
			)
		end
		-- The board that counts, in chalk, and an owl who should be awake.
		gate:Add(log({ 4.7, 0, -0.1 }, { 4.6, 4.8, -0.1 }, 0.3))
		gate:Add(
			Shape.box(Vector3.new(3.6, 2.7, 0.4), { round = 0.18, steps = 1, colour = WOOD }),
			4.6,
			5.2,
			0.1
		)
		gate:Add(
			Shape.box(Vector3.new(3.1, 2.2, 0.24), { round = 0.05, steps = 1, colour = 0x35508A }),
			4.6,
			5.2,
			0.28
		)
		for group = 0, 2 do
			local x, y = 3.55 + group % 2 * 1.15, 5.72 - group // 2 * 0.95
			for i = 0, 3 do
				extra:Add(
					Bits.line(Shape, { { 0, -0.27 }, { 0.03, 0.27 } }, 0.05, SNOW),
					x + i * 0.2,
					y,
					0.41
				)
			end
			extra:Add(Bits.line(Shape, { { -0.12, -0.2 }, { 0.72, 0.2 } }, 0.05, SNOW), x, y, 0.43)
		end
		for i = 0, 2 do
			local s = 0.17 + 0.08 * i
			extra:Add(
				Bits.line(Shape, { { -s, s }, { s, s }, { -s, -s }, { s, -s } }, 0.045, 0xFFE08A),
				4.95 + i * 0.42,
				4.62 + i * 0.16,
				0.41
			)
		end
		local owl = Shape.ball(Vector3.new(1.35, 1.6, 1.25), 3):Paint(0xB79BE8)
		owl:Add(Shape.ball(Vector3.new(0.95, 0.95, 0.4), 2):Paint(0xEADFFF), 0, -0.22, 0.48)
		for _, side in { -1, 1 } do
			owl:Add(Shape.ball(Vector3.new(0.35, 0.95, 0.75), 2):Paint(0x9A7BD6), side * 0.64, -0.1, -0.05)
			owl:Add(Shape.ball(Vector3.new(0.24, 0.16, 0.34), 1):Paint(0xFFB347), side * 0.25, -0.76, 0.42)
		end
		owl:Add(
			Shape.lathe({ { 0, 0.3 }, { 0.12, 0 }, { 0, 0 } }, { sides = 6, colour = 0xFFB347 })
				:Turn(110, 0, 0),
			0,
			0.12,
			0.62
		)
		local nap = Shape.new()
		Bits.on(owl, Bits.face(Shape, 1.05, { mood = "sleep", cheeks = ROSE }), 0, 0.22, nap, 0.05)
		-- Its nightcap.
		owl:Add(
			Shape.tube(
				{ { 0, 0.62, 0 }, { 0.1, 1.25, 0 }, { 0.6, 1.55, 0.1 }, { 0.95, 1.05, 0.2 } },
				function(t)
					return 0.52 * (1 - t) + 0.07
				end,
				{ sides = 9, smooth = 2, cap = "round", colour = SKY }
			)
		)
		owl:Add(
			Shape.tube(
				Bits.ring(12, 0.5, true, 0.62),
				0.13,
				{ closed = true, sides = 5, smooth = 0, colour = SNOW }
			)
		)
		owl:Add(Shape.ball(0.34, 2):Paint(SNOW), 0.98, 0.95, 0.2)
		owl:Add(nap)
		gate:Add(owl:Turn(0, -8, 5), 4.5, 7.3, 0.1)
		drift(Shape, extra, { { -2.8, 0.8, 2, 0.9 }, { 2.8, 0.6, 1.8, 0.8, 0xFFE08A }, { 4.8, 0.4, 1.6, 1 } })
		return made(make, gate, extra)
	end),
	["fluff/decor_sheep"] = star(function(make)
		-- Feet on the origin.
		local Shape = make.Shape
		local skin, hoof = 0xFFE3C2, 0x7D70AE
		local body = Shape.puff(
			{ { 0, 1.75, 0.1, 1 }, { 0, 1.75, -0.8, 0.95 } },
			{ detail = 3, blend = 0.3, centre = { 0, 1.75, -0.4 }, colour = SNOW }
		)
		wool(Shape, body, 24, 1.08, 3)
		frost(Shape, body, 0.5)
		local solid = Shape.new()
		for _, side in { -1, 1 } do
			for _, z in { -1, 0.5 } do
				solid:Add(Shape.tube({ { side * 0.45, 0.1, z }, { side * 0.45, 1.2, z } }, function(t)
					return 0.27 - 0.05 * t
				end, { sides = 7, cap = "round", colour = hoof }))
			end
		end
		-- A big pale face: that is what one counts.
		local head = Shape.puff(
			{ { 0, 0.15, 0, 1.06 }, { 0, -0.36, 0.42, 0.78 } },
			{ detail = 5, blend = 0.35, centre = { 0, 0, 0.1 }, colour = skin }
		)
		local drawn = Shape.new()
		Bits.on(
			head,
			Bits.face(Shape, 1.56, { mood = "smile", iris = 0x8A5BD6, cheeks = false }),
			0,
			0.02,
			drawn,
			0.04
		)
		Bits.on(head, Bits.disc(Shape, 0.34, 0.22, 0xF0708F, 12), 0, -0.02, drawn, 0.09)
		for _, side in { -1, 1 } do
			head:Add(
				Shape.ball(Vector3.new(1, 0.4, 0.52), 2):Soft(180):Paint(0xFFC2C4):Turn(0, 0, side * -22),
				side * 1.25,
				0.2,
				-0.15
			)
			Bits.on(head, Bits.disc(Shape, 0.42, 0.27, 0xFF9DB4, 12), side * 0.68, -0.3, drawn, 0.05)
		end
		-- Curls between the ears, a collar, a bell.
		for _, at in
			{
				{ 0, 1.02, 0, 0.95 },
				{ -0.55, 0.88, 0, 0.75 },
				{ 0.55, 0.88, 0, 0.75 },
				{ 0.05, 0.92, 0.5, 0.6 },
				{ 0, 0.8, -0.6, 1 },
			}
		do
			head:Add(frost(Shape, Shape.ball(at[4], 2):Paint(SNOW), 0.35), at[1], at[2], at[3])
		end
		Bits.trim(head)
			:Shade({ top = 0.12, bottom = 0.08, hollow = 0.12, contact = 0.08, fall = 0, warm = 1 })
		head:Add(drawn)
		-- She looks at who counts her, whichever way she jumps (the act turns her).
		solid:Add(
			Shape.tube(
				Bits.ring(12, 0.68, true),
				0.13,
				{ closed = true, sides = 5, smooth = 0, colour = RED }
			)
				:Turn(38, 0, 0),
			0,
			1.68,
			1
		)
		solid:Add(Shape.ball(0.48, 2):Paint(GOLD), 0, 1.22, 1.72)
		Bits.trim(solid):Shade()
		solid:Add(head:Turn(0, -32, 0), -0.1, 2.5, 1.35)
		local extra = solid:Turn(0, -40, 0)
		body:Turn(0, -40, 0)
		return made(make, body, extra)
	end),

	-- A dandelion taller than you. Blow!
	["fluff/decor_dandelion"] = star(function(make)
		local Shape = make.Shape
		local Colour = Shape.Colour
		local green = 0x6CC06A
		local stem = Shape.tube(
			{ { 0, 0, 0 }, { 0.55, 2.4, 0.1 }, { 0.35, 5, 0 }, { 0, 7.4, 0 } },
			function(t)
				return 0.36 - 0.1 * t
			end,
			{ sides = 9, smooth = 3, colour = green }
		)
		stem:Paint(function(_, y, _, _, _, _, colour)
			return Colour.mix(colour, 0xC4E88F, math.clamp(y / 8, 0, 1))
		end)
		-- Leaves with teeth, each with a pale rib.
		for i = 0, 6 do
			local a = i * 51.4 + 12
			local long = 3.4 + 0.7 * math.sin(i * 2.1)
			local leaf = Shape.sheet(1.5, long, {
				cells = { 2, 7 },
				thick = 0.2,
				colour = if i % 2 == 0 then green else 0x58AE60,
				at = function(u, v)
					local side = (0.5 - u) * 2
					local wide = (0.24 + 0.6 * math.sin(math.min(1, v * 1.02) * math.pi) ^ 0.8)
						* (1 + 0.24 * math.sin(v * 22))
					return side * wide,
						0.15 + 2.1 * math.sin(v * 2.3) * (1 - 0.35 * v) * 0.62 + 0.22 * math.abs(side),
						v * long
				end,
			})
			leaf:Paint(function(x, _, _, _, _, _, colour)
				return if math.abs(x) < 0.05 then 0xCFF0A8 else colour
			end)
			stem:Add(leaf:Turn(0, a, 0))
		end
		-- The collar under its chin, then the head.
		for i = 0, 8 do
			local a = i / 9 * 2 * math.pi
			stem:Add(
				Shape.ball(Vector3.new(0.4, 0.95, 0.22), 1)
					:Soft(180)
					:Paint(green)
					:Turn(-38, 0, 0)
					:Turn(0, 90 - math.deg(a), 0),
				math.cos(a) * 0.62,
				7.28,
				math.sin(a) * 0.62
			)
		end
		local head = Shape.ball(Vector3.new(2.1, 2, 2), 4):Paint(0xFFE9B8):Move(0, 8, 0)
		local extra = Shape.new()
		Bits.on(head, Bits.face(Shape, 1.6, { mood = "wow", iris = 0x62B34C }), 0, 8.02, extra, 0.05)
		stem:Add(head)
		-- A ladybird on its way up.
		local bug = Shape.ball(Vector3.new(0.5, 0.62, 0.36), 2):Paint(RED)
		bug:Add(Shape.ball(0.3, 1):Soft(180):Paint(Bits.INK), 0, 0.33, 0)
		for _, side in { -1, 1 } do
			bug:Add(Bits.disc(Shape, 0.14, 0.16, Bits.INK, 7), side * 0.12, -0.04, 0.185)
		end
		stem:Add(bug, 0.52, 3.8, 0.36)
		drift(Shape, extra, { { -1.6, 1.6, 1.7, 0.8 }, { 1.9, 1.1, 1.4 }, { 0.4, -2, 1.8 } })
		return made(make, stem, extra)
	end),
	["fluff/decor_seed"] = function(make)
		-- Its foot at the origin, its star of hair above.
		local Shape = make.Shape
		local seed = Bits.post(Shape, { 0, -0.1, 0 }, { 0, 1.65, 0 }, 0.05, 0xE8DCC0, 3)
		seed:Add(Shape.ball(Vector3.new(0.2, 0.46, 0.2), 1):Soft(180):Paint(0xB98A5A), 0, 0.22, 0)
		-- A little umbrella of down: flat hairs, a bright dot at the end of each.
		for i = 0, 8 do
			local a = i / 9 * 2 * math.pi
			local c, s = math.cos(a), math.sin(a)
			local r = 0.72 + 0.06 * (i % 2)
			seed:Add(
				Shape.tube({ { 0, 1.6, 0 }, { c * r, 2.02, s * r } }, 0.055, { sides = 3, colour = SNOW })
			)
			seed:Add(Shape.ball(0.24, 1):Soft(180):Paint(SNOW), c * r, 2.04, s * r)
		end
		seed:Add(Shape.ball(0.26, 1):Soft(180):Paint(SNOW), 0, 1.95, 0)
		return { make.Craft.piece(seed:Calm(0.6), "SmoothPlastic") }
	end,

	-- The northern lights hang in the antlers of a sleeping reindeer.
	["fluff/decor_aurora"] = star(function(make)
		local Shape = make.Shape
		local Colour = Shape.Colour
		local horn = 0xD9C6F7
		local frame, extra = Shape.new(), Shape.new()
		for _, side in { -1, 1 } do
			local beam = Shape.tube({
				{ side * 0.6, 10.7, -0.1 },
				{ side * 2, 10.6, -0.1 },
				{ side * 4.2, 9.9, 0 },
				{ side * 5.5, 7.6, 0 },
				{ side * 5.6, 4, 0 },
				{ side * 5.1, 0, 0 },
			}, function(t)
				return 0.36 + 0.38 * t
			end, { sides = 9, smooth = 2, cap = "round", colour = horn })
			-- Its prongs, thinner towards the tips.
			for _, p in
				{
					{ { 1.9, 10.6 }, { 2.1, 11.6 }, { 1.7, 12.6 } },
					{ { 3.7, 10.1 }, { 4.5, 11.1 }, { 4.6, 12.3 } },
					{ { 5.2, 8.4 }, { 6.5, 8.9 }, { 7.1, 10 } },
					{ { 5.6, 5.2 }, { 6.7, 5.6 }, { 7.2, 6.5 } },
				}
			do
				beam:Add(Shape.tube({
					{ side * p[1][1], p[1][2], 0 },
					{ side * p[2][1], p[2][2], 0 },
					{ side * p[3][1], p[3][2], 0.1 },
				}, function(t)
					return 0.4 - 0.26 * t
				end, { sides = 6, smooth = 2, cap = "point", colour = horn }))
			end
			beam:Paint(function(_, y, _, _, ny, _, colour)
				local tone = Colour.mix(0x8FA6EE, colour, math.clamp(y / 9, 0, 1))
				return if ny > 0.72 then SNOW else tone
			end)
			frame:Add(beam)
			frame:Add(
				frost(
					Shape,
					Shape.puff(
						{ { 0, 0.1, 0, 1.3 }, { side * 1.1, 0, 0.3, 0.9 }, { -side * 0.9, 0, 0.4, 0.8 } },
						{ detail = 3, blend = 0.3, colour = SNOW }
					),
					0.45
				),
				side * 5.1,
				0,
				0
			)
			-- Lanterns and icicles for the way home.
			for k, at in { { 7.05, 9.7 }, { 7.15, 6.2 } } do
				extra:Add(
					Shape.tube(
						{ { side * at[1], at[2], 0.05 }, { side * at[1], at[2] - 0.7, 0.05 } },
						0.04,
						{ sides = 3, colour = 0x6B6FA8 }
					)
				)
				extra:Add(
					Bits.badge(Shape, "star", 0.9, if k == 1 then 0xFFE08A else ROSE, 0.26),
					side * at[1],
					at[2] - 1.05,
					0.05
				)
			end
		end
		-- The reindeer, sound asleep.
		local fawn = 0xC58E68
		local head = Shape.puff(
			{ { 0, 10.6, 0.5, 1.3 }, { 0, 10, 1.35, 0.8 } },
			{ detail = 5, blend = 0.35, centre = { 0, 10.4, 0.7 }, colour = fawn }
		)
		head:Split(function(x, y, z)
			return if z > 0.7 then 1 - (x / 0.95) ^ 2 - ((y - 9.75) / 0.62) ^ 2 else -1
		end, 0xF6E2C8)
		for _, side in { -1, 1 } do
			head:Add(
				Shape.ball(Vector3.new(1.25, 0.55, 0.4), 2):Paint(fawn):Turn(0, side * 18, side * -8),
				side * 1.65,
				10.45,
				0.35
			)
			head:Add(
				Shape.ball(Vector3.new(0.8, 0.3, 0.2), 2):Paint(0xF2B9A0):Turn(0, side * 18, side * -8),
				side * 1.68,
				10.43,
				0.52
			)
			Bits.on(head, Bits.eye(Shape, 0.9, { happy = true }):Mirror("y"), side * 0.62, 10.82, extra, 0.08)
			Bits.on(head, Bits.disc(Shape, 0.5, 0.32, Bits.CHEEK, 14), side * 0.98, 10.35, extra, 0.07)
		end
		head:Add(Shape.ball(Vector3.new(0.72, 0.56, 0.5), 2):Paint(RED), 0, 10.2, 2.12)
		extra:Add(Bits.disc(Shape, 0.18, 0.13, SNOW, 9):Turn(-22, -18, 0), -0.13, 10.33, 2.36)
		extra:Add(Bits.arc(Shape, 0.7, -0.2, 0.08, Bits.INK), 0, 9.72, 2.06)
		-- A snow bed on its head, and a bird in it.
		head:Add(frost(Shape, Shape.ball(Vector3.new(1.7, 0.7, 1.5), 2):Paint(SNOW), 0.4), 0, 11.78, 0.35)
		local bird = Shape.ball(Vector3.new(0.7, 0.62, 0.72), 2):Paint(SKY)
		bird:Add(
			Shape.lathe({ { 0, 0.24 }, { 0.09, 0 }, { 0, 0 } }, { sides = 5, colour = 0xFFB347 })
				:Turn(90, 0, 0),
			0,
			0,
			0.34
		)
		for _, side in { -1, 1 } do
			bird:Add(Bits.disc(Shape, 0.12, 0.17, Bits.INK, 8):Turn(0, side * 22, 0), side * 0.15, 0.1, 0.35)
		end
		head:Add(bird, 0.2, 12.3, 0.45)
		frame:Add(head)
		drift(Shape, extra, { { -3.4, 1, 1.5, 0.9 }, { 3.5, 1.1, 1.4, 0.8, 0xA9C8FF } })
		return made(make, frame, extra)
	end),
	["fluff/decor_ray"] = function(make)
		-- One ribbon of light in folds, hanging from the origin; tinted.
		local Shape = make.Shape
		local ray = Shape.sheet(1, 1, {
			cells = { 6, 9 },
			thick = 0.1,
			colour = SNOW,
			at = function(u, v)
				local long = 6.7 + 0.5 * math.sin(u * 6.28)
				return (u - 0.5) * (1.3 + 0.24 * v), -v * long, (0.1 + 0.26 * v) * math.sin(u * 9 + v * 3.4)
			end,
		})
		ray:Paint(function(_, y)
			return Shape.Colour.mix(0xFFFFFF, 0x9A9A9A, math.clamp(-y / 7.4, 0, 1))
		end)
		return { make.Craft.piece(ray, "Neon", { transparency = 0.32 }) }
	end,

	-- Ten pins, all of them penguins, all of them volunteers.
	["fluff/decor_lane"] = star(function(make)
		local Shape = make.Shape
		local lane =
			Shape.box(Vector3.new(6.4, 0.5, 13), { round = 0.2, steps = 2, cells = 1, colour = 0xA6DBFF })
				:Move(0, 0.25, 0)
		local extra = Shape.new()
		for i = -1, 1 do
			extra:Add(
				Shape.box(Vector3.new(1.05, 0.03, 12.4), { colour = 0xCDEDFF }):Minor(),
				i * 2.14,
				0.51,
				0
			)
		end
		for _, side in { -1, 1 } do
			-- A bank somebody has patted into shape.
			local bank = {}
			for i = 0, 8 do
				bank[i + 1] = { side * (3.55 + 0.08 * math.sin(i * 2)), 0.5, -6.3 + i * 1.58 }
			end
			lane:Add(frost(
				Shape,
				Shape.tube(bank, function(t)
					return 0.68 + 0.13 * math.sin(t * 34 + side)
				end, { sides = 7, smooth = 1, cap = "round", colour = SNOW }),
				0.45
			))
		end
		-- Arrows, dots and the line nobody steps over.
		for i = -2, 2 do
			extra:Add(
				Shape.slab(
					{ { -0.3, -0.42 }, { 0, -0.2 }, { 0.3, -0.42 }, { 0, 0.5 } },
					0.05,
					{ colour = 0x4E8FE8 }
				)
					:Turn(-90, 0, 0)
					:Minor(),
				i * 1.08,
				0.53,
				2.2 + 0.6 * math.abs(i)
			)
			extra:Add(Bits.disc(Shape, 0.26, 0.26, 0x4E8FE8, 10):Turn(-90, 0, 0), i * 1.08, 0.53, 4.6)
		end
		extra:Add(Shape.box(Vector3.new(6, 0.05, 0.22), { colour = RED }):Minor(), 0, 0.53, 5.4)
		-- The biggest fan looks over the wall.
		local wall = frost(
			Shape,
			Shape.box(Vector3.new(7.8, 3.3, 1.1), { round = 0.5, steps = 2, cells = 3, colour = SNOW })
				:Lumps(0.12, 1.6, 4),
			0.45
		)
		lane:Add(wall, 0, 1.6, -6.4)
		local bear = Shape.puff(
			{ { 0, 5, -6.7, 1.9 }, { 0, 4.45, -5.6, 1 } },
			{ detail = 5, blend = 0.3, centre = { 0, 4.8, -6.3 }, colour = 0xFFFDF6 }
		)
		frost(Shape, bear, 0.45)
		for _, side in { -1, 1 } do
			bear:Add(Shape.ball(Vector3.new(1, 1, 0.6), 2):Paint(0xFFFDF6), side * 1.4, 6.5, -6.7)
			bear:Add(
				Shape.ball(Vector3.new(0.58, 0.58, 0.3), 1):Soft(180):Paint(ROSE),
				side * 1.4,
				6.47,
				-6.42
			)
			bear:Add(
				frost(Shape, Shape.ball(Vector3.new(1.4, 1, 1.2), 2, 2.3):Paint(0xFFFDF6), 0.35),
				side * 2.7,
				3.35,
				-6
			)
			for k = -1, 1 do
				bear:Add(
					Shape.ball(Vector3.new(0.24, 0.42, 0.24), 1):Soft(180):Paint(0x6E7BB8),
					side * 2.7 + k * 0.38,
					3.1,
					-5.45 - 0.06 * k * k
				)
			end
			Bits.on(
				bear,
				Bits.eye(Shape, 0.95, { look = { -side * 0.2, -0.6 }, iris = 0x5E86E8 }),
				side * 0.82,
				5.55,
				extra,
				0.08
			)
			Bits.on(bear, Bits.disc(Shape, 0.66, 0.4, Bits.CHEEK, 14), side * 1.35, 4.95, extra, 0.07)
		end
		bear:Add(
			Shape.ball(Vector3.new(0.78, 0.52, 0.5), 2):Paint(0x3B4266),
			0,
			4.98,
			(bear:Front(0, 4.98) or -4.6) + 0.02
		)
		Bits.on(bear, Bits.mouth(Shape, 0.85, 0.55), 0, 4.5, extra, 0.06)
		lane:Add(bear)
		-- Balls on a rack, one of them has a bite.
		for i = 0, 2 do
			lane:Add(
				frost(Shape, Shape.ball(1.15, 2):Paint(({ SNOW, ROSE, 0xFFE08A })[i + 1]), 0.4),
				4.9,
				0.55,
				5.4 - i * 1.2
			)
			for k = 0, 2 do
				extra:Add(
					Bits.disc(Shape, 0.15, 0.15, 0x3B4266, 8):Turn(-52, 34, 0),
					5.02 + (k - 1) * 0.2,
					1.02 - 0.09 * (k % 2),
					5.72 - i * 1.2
				)
			end
		end
		drift(
			Shape,
			extra,
			{ { 4.9, 4.2, 3 }, { -4.4, 4.6, 1.9, 1, SKY }, { -4.5, -3, 2, 0.9 }, { 4.6, -4.4, 2.2 } }
		)
		return made(make, lane, extra, { shine = 0.04 })
	end),
	["fluff/decor_penguin"] = function(make)
		-- Feet on the origin.
		local Shape = make.Shape
		local coat = 0x3F5497
		local bird = Bits.open(Shape, {
			{ 0.55, 0.08 },
			{ 0.92, 0.5 },
			{ 0.95, 1 },
			{ 0.74, 1.6 },
			{ 0.76, 2.1 },
			{ 0.52, 2.6 },
			{ 0, 2.75 },
		}, coat, 16, 1)
		-- One white front from the brow to the feet.
		bird:Fine(0.7)
		bird:Split(function(x, y, z)
			if z < 0 then
				return -1
			end
			local belly = 1 - (x / 0.68) ^ 2 - ((y - 0.85) / 0.78) ^ 2
			local brow = math.max(
				1 - ((x - 0.24) / 0.34) ^ 2 - ((y - 2.08) / 0.4) ^ 2,
				1 - ((x + 0.24) / 0.34) ^ 2 - ((y - 2.08) / 0.4) ^ 2
			)
			return math.max(belly, brow)
		end, SNOW)
		local extra = Shape.new()
		for _, side in { -1, 1 } do
			Bits.on(
				bird,
				Bits.eye(Shape, 0.46, { look = { -side * 0.2, 0.1 }, iris = 0x4E9BE8 }),
				side * 0.27,
				2.14,
				extra,
				0.04
			)
			Bits.on(bird, Bits.disc(Shape, 0.24, 0.15, Bits.CHEEK, 9), side * 0.5, 1.86, extra, 0.04)
			bird:Add(
				Shape.ball(Vector3.new(0.26, 1.25, 0.66), 2):Paint(coat):Turn(0, 0, side * 26),
				side * 0.98,
				1.15,
				0
			)
			bird:Add(Shape.ball(Vector3.new(0.58, 0.22, 0.8), 1):Paint(0xFFB347), side * 0.38, 0.1, 0.42)
		end
		bird:Add(Shape.ball(Vector3.new(0.42, 0.24, 0.5), 1):Paint(0xFFB347), 0, 1.88, 0.8)
		-- Dressed as a pin: two red stripes around the neck.
		for i = 0, 1 do
			bird:Add(
				Shape.tube(
					Bits.ring(12, 0.775, true, 1.5 + i * 0.17),
					0.055,
					{ closed = true, sides = 3, smooth = 0, colour = RED }
				)
			)
		end
		bird:Add(
			Shape.tube(
				{ { 0, 2.7, 0 }, { 0.02, 2.95, 0.05 }, { 0.16, 3.05, 0.12 } },
				0.05,
				{ sides = 4, smooth = 1, colour = coat }
			)
		)
		return made(make, bird, extra)
	end,

	-- A snowman who falls apart when hugged, and puts himself together again. Not always in order.
	["fluff/decor_snowman1"] = function(make)
		local Shape = make.Shape
		local ball =
			Shape.ball(Vector3.new(4.7, 4, 4.5), 6):Paint(SNOW):Lumps(0.07, 1.2, 3):Move(0, 1.85, 0):Flat(0)
		frost(Shape, ball, 0.5)
		local extra = Shape.new()
		for i = 0, 1 do
			Bits.on(
				ball,
				button(Shape, 0.7, if i == 0 then SKY else 0xFFC24A),
				0,
				1.75 + i * 1.05,
				extra,
				0.02,
				true
			)
		end
		drift(
			Shape,
			extra,
			{ { 1.9, 1.5, 1.8, 0.9 }, { -2.2, 0.9, 1.4 }, { -1.4, -1.8, 2, 0.9 }, { 2.3, -0.6, 1.4 } }
		)
		return made(make, ball, extra)
	end,
	["fluff/decor_snowman2"] = star(function(make)
		local Shape = make.Shape
		local ball = Shape.ball(Vector3.new(3.5, 3, 3.3), 5):Paint(SNOW):Lumps(0.05, 1, 5)
		frost(Shape, ball, 0.5)
		local extra = Shape.new()
		Bits.on(ball, button(Shape, 0.62, RED), 0, -0.35, extra, 0.02, true)
		for _, side in { -1, 1 } do
			-- Twigs in mittens.
			extra:Add(
				Shape.tube(
					{ { side * 1.4, 0.3, 0 }, { side * 2.5, 0.75, 0.3 }, { side * 3.2, 1.6, 0.4 } },
					0.15,
					{ sides = 6, smooth = 2, colour = DARK }
				)
			)
			extra:Add(
				Shape.tube(
					{ { side * 2.3, 0.7, 0.25 }, { side * 2.8, 0.55, 0.6 } },
					0.09,
					{ sides = 4, colour = DARK }
				)
			)
			local mitten = Shape.ball(Vector3.new(0.95, 1.1, 0.55), 2, 2.3):Paint(PINE)
			mitten:Add(
				Shape.ball(Vector3.new(0.42, 0.62, 0.42), 2):Paint(PINE):Turn(0, 0, side * 38),
				-side * 0.5,
				-0.02,
				0
			)
			mitten:Add(
				Shape.tube(
					Bits.ring(10, 0.3, true, -0.5),
					0.14,
					{ closed = true, sides = 5, smooth = 0, colour = SNOW }
				)
			)
			mitten:Add(Bits.badge(Shape, "heart", 0.42, ROSE, 0.1), 0, 0.12, 0.27)
			extra:Add(mitten:Turn(0, 0, -side * 24), side * 3.42, 2.05, 0.42)
		end
		-- A knitted scarf with stripes and fringes.
		local scarf = Shape.tube(
			Bits.ring(16, 1.12, true, function(a)
				return 1.25 + 0.06 * math.sin(a * 3)
			end),
			0.42,
			{ closed = true, sides = 8, smooth = 0, colour = RED }
		)
		scarf:Split(function(x, _, z)
			return math.sin(math.atan2(z, x) * 6) - 0.3
		end, 0xFFD9C2)
		local tail =
			Shape.box(Vector3.new(0.85, 2, 0.32), { round = 0.13, steps = 1, cells = 1, colour = RED })
		for i = -1, 1 do
			tail:Add(
				Shape.box(Vector3.new(0.89, 0.3, 0.36), { round = 0.1, steps = 1, colour = 0xFFD9C2 }),
				0,
				i * 0.62,
				0
			)
		end
		for i = -1, 1 do
			tail:Add(Bits.post(Shape, { i * 0.27, -0.9, 0 }, { i * 0.3, -1.3, 0 }, 0.1, 0xFFD9C2, 5))
		end
		scarf:Add(tail:Turn(-14, 0, 12), 0.85, 0.35, 1.68)
		scarf:Shade()
		extra:Add(scarf)
		return made(make, ball, extra)
	end),
	["fluff/decor_snowman3"] = star(function(make)
		local Shape = make.Shape
		local head = Shape.ball(Vector3.new(2.75, 2.5, 2.6), 5):Paint(SNOW)
		frost(Shape, head, 0.45)
		local extra = Shape.new()
		Bits.on(
			head,
			Bits.face(Shape, 1.75, { mood = "tongue", iris = 0x7A5CD6, cheeks = ROSE, look = { 0, 0.25 } }),
			0,
			0.1,
			extra,
			0.05
		)
		-- The carrot, and who has been at it.
		local carrot = Shape.tube({ { 0, 0.1, 1 }, { 0, 0.12, 1.75 }, { 0.12, 0.26, 2.35 } }, function(t)
			return 0.25 * (1 - t) + 0.04
		end, { sides = 8, smooth = 1, cap = "round", colour = 0xFF8A3A })
		carrot:Split(function(_, _, z)
			return math.sin(z * 15) - 0.86
		end, 0xD9632A)
		extra:Add(carrot)
		-- A flowerpot for a hat, still in use.
		local pot = Bits.open(
			Shape,
			{ { 0.8, 0 }, { 0.98, 1.25 }, { 1.24, 1.25, true }, { 1.27, 1.7 }, { 1.05, 1.72 }, { 1, 1.45 } },
			0xE0744F,
			18,
			0
		)
		pot:Add(Bits.open(Shape, { { 1.02, 1.5 }, { 0, 1.62 } }, 0x6B4633, 14, 0))
		pot:Add(Bits.badge(Shape, "heart", 0.6, 0xFFD9C2, 0.12), 0, 0.68, 0.92)
		pot:Add(
			Shape.tube(
				{ { 0, 1.5, 0 }, { 0.14, 2.2, 0.05 }, { 0, 2.8, 0.1 } },
				0.09,
				{ sides = 5, smooth = 2, colour = 0x58B45F }
			)
		)
		for _, side in { -1, 1 } do
			pot:Add(
				Shape.ball(Vector3.new(0.75, 0.14, 0.4), 2):Paint(0x6CC96F):Turn(0, 0, side * 24),
				side * 0.42,
				2.05,
				0.05
			)
		end
		-- A sunflower with a face of its own.
		local bloom = Shape.new()
		Bits.around(10, function(a, i)
			bloom:Add(
				Shape.ball(Vector3.new(0.34, 0.6, 0.14), 1)
					:Soft(180)
					:Paint(if i % 2 == 0 then 0xFFD23F else 0xFFB52E)
					:Turn(0, 0, math.deg(a) - 90),
				math.cos(a) * 0.55,
				math.sin(a) * 0.55,
				0
			)
		end)
		local eye = Shape.ball(Vector3.new(0.85, 0.85, 0.34), 2):Paint(0x9A5B34)
		local grin = Shape.new()
		Bits.on(eye, Bits.face(Shape, 0.62, { mood = "smile", cheeks = false }), 0, 0, grin, 0.03)
		eye:Add(grin)
		bloom:Add(eye, 0, 0, 0.08)
		pot:Add(bloom:Turn(-8, 0, 0), 0, 3, 0.15)
		pot:Shade()
		extra:Add(pot:Turn(0, 0, -8), 0.1, 0.95, 0)
		return made(make, head, extra)
	end),

	-- A small mammoth with a big trunk: everybody gets a shower of snow.
	["fluff/decor_mammoth"] = star(function(make)
		local Shape = make.Shape
		local coat, pale, skin = 0xB07452, 0xE0AC80, 0xD39A78
		local body = Shape.puff({
			{ 0, 3.5, -1.2, 2.5 },
			{ 0, 4.9, 1.1, 2.1 },
			{ 0, 3, 0.6, 2 },
			{ 0, 5.4, -0.9, 1.6 },
		}, { detail = 6, blend = 0.4, centre = { 0, 4, -0.2 }, colour = coat })
		local solid, extra = Shape.new(), Shape.new()
		for _, side in { -1, 1 } do
			for _, z in { -2.2, 0.9 } do
				solid:Add(Shape.tube({ { side * 1.35, 0.1, z }, { side * 1.3, 2.4, z } }, function(t)
					return 0.92 - 0.1 * t
				end, { sides = 11, smooth = 1, colour = coat }))
				for k = -1, 1 do
					solid:Add(
						Shape.ball(Vector3.new(0.5, 0.5, 0.36), 1):Soft(180):Paint(CREAM),
						side * 1.35 + k * 0.5,
						0.25,
						z + 0.8 - 0.14 * k * k
					)
				end
			end
			-- Ears as big as he can carry.
			solid:Add(
				Shape.ball(Vector3.new(0.5, 2.6, 2.2), 3):Paint(coat):Turn(0, side * 52, side * 12),
				side * 2.45,
				5.1,
				0.75
			)
			solid:Add(
				Shape.ball(Vector3.new(0.3, 1.9, 1.5), 2):Paint(0xF0B49A):Turn(0, side * 52, side * 12),
				side * 2.58,
				5.05,
				0.98
			)
			local tusk = Shape.tube({
				{ side * 0.95, 3.7, 2.6 },
				{ side * 1.7, 2.6, 3.7 },
				{ side * 2, 2.6, 5 },
				{ side * 1.6, 3.6, 5.9 },
			}, function(t)
				return 0.38 - 0.27 * t
			end, { sides = 8, smooth = 2, cap = "round", colour = CREAM })
			solid:Add(tusk)
			solid:Add(
				Shape.tube(Bits.ring(10, 0.4), 0.1, { closed = true, sides = 5, colour = GOLD })
					:Turn(40, side * 30, 0),
				side * 1.2,
				3.3,
				3.05
			)
			Bits.on(
				body,
				Bits.eye(Shape, 1.15, { look = { -side * 0.2, 0.2 }, iris = 0x58A85A }),
				side * 1.2,
				5.45,
				extra,
				0.1
			)
			Bits.on(body, Bits.disc(Shape, 0.72, 0.44, 0xFF9C94, 14), side * 1.6, 4.6, extra, 0.1)
		end
		-- He showers others, so he knows: always wear a cap.
		local cap = Bits.open(
			Shape,
			{ { 1.75, 0 }, { 1.95, 0.5 }, { 1.7, 1.15 }, { 0.9, 1.6 }, { 0, 1.7 } },
			0xFF9FC8,
			22,
			1
		)
		for i = 0, 14 do
			local a = i * 2.4
			local e = math.rad(12 + (i * 23) % 62)
			local dot = Bits.disc(Shape, 0.42, 0.42, SNOW, 10)
			dot:Turn(-math.deg(e) * 0.95, 90 - math.deg(a), 0)
			cap:Add(
				dot,
				math.cos(a) * math.cos(e) * 2,
				0.28 + math.sin(e) * 1.45,
				math.sin(a) * math.cos(e) * 2
			)
		end
		Bits.around(16, function(a)
			cap:Add(Shape.ball(0.66, 1):Soft(180):Paint(0xFFC4DE), math.cos(a) * 1.72, 0, math.sin(a) * 1.72)
		end)
		solid:Add(cap:Turn(-8, 0, 6), 0, 6.45, 0.75)
		-- His duck rides along.
		local duck = Shape.ball(Vector3.new(1.05, 0.8, 1.3), 2):Paint(0xFFD83D)
		duck:Add(Shape.ball(0.75, 2):Paint(0xFFD83D), 0, 0.6, 0.32)
		duck:Add(Shape.ball(Vector3.new(0.4, 0.16, 0.4), 1):Paint(0xFF8A3A), 0, 0.54, 0.74)
		for _, side in { -1, 1 } do
			duck:Add(Bits.disc(Shape, 0.13, 0.19, Bits.INK, 8):Turn(0, side * 24, 0), side * 0.16, 0.72, 0.68)
		end
		solid:Add(duck:Turn(0, 24, 0), 0.1, 6.35, -2)
		solid:Add(
			Shape.tube(
				{ { 0, 4, -3.5 }, { 0.2, 3.3, -4.2 }, { 0, 2.5, -4.3 } },
				0.16,
				{ sides = 6, smooth = 2, cap = "round", colour = skin }
			)
		)
		Bits.trim(solid):Shade({ warm = 1 })
		drift(Shape, extra, { { -2.6, 2.2, 2, 0.9 }, { 2.7, 1.9, 1.7 }, { 2.3, -3, 2.2, 1, SKY } })
		extra:Add(solid)
		return made(make, body, extra, {
			fur = {
				many = 140,
				long = 1.45,
				wide = 0.55,
				lift = 0.2,
				wild = 0.22,
				tip = pale,
				where = function(x, y, z)
					return y < 6.4 and not (z > 1.1 and x * x / 6 + (y - 5.3) ^ 2 / 2.4 < 1)
				end,
			},
		})
	end),
	["fluff/decor_trunk"] = function(make)
		-- Out of the forehead, between the eyes, over the origin: down, and curled up at its end to one side. In rings.
		local Shape = make.Shape
		local Colour = Shape.Colour
		local coat = 0xB07452
		local bones = {
			{ 0, 0.95, -0.75, 0.62 },
			{ 0, 0.35, 0, 0.86 },
			{ 0, -0.7, 0.62, 0.84 },
			{ 0, -1.9, 1.05, 0.72 },
			{ 0.15, -2.9, 1.85, 0.62 },
			{ 0.7, -3.1, 2.95, 0.55 },
			{ 1.3, -2.3, 3.6, 0.5 },
			{ 1.5, -1.3, 3.55, 0.56 },
		}
		-- The curve through them, then points on it that are equally far apart: every second one is a crease.
		local fine, long = {}, { 0 }
		for i = 0, 140 do
			local at = i / 140 * (#bones - 1)
			local n = math.min(math.floor(at), #bones - 2)
			local t = at - n
			local p, a, b, q =
				bones[math.max(n, 1)], bones[n + 1], bones[n + 2], bones[math.min(n + 3, #bones)]
			local row = {}
			for k = 1, 4 do
				local bend = (2 * p[k] - 5 * a[k] + 4 * b[k] - q[k]) * t * t
				local rest = (3 * a[k] - p[k] - 3 * b[k] + q[k]) * t * t * t
				row[k] = 0.5 * (2 * a[k] + (b[k] - p[k]) * t + bend + rest)
			end
			fine[i + 1] = row
			local old = fine[i]
			if old then
				long[i + 1] = long[i]
					+ math.sqrt((row[1] - old[1]) ^ 2 + (row[2] - old[2]) ^ 2 + (row[3] - old[3]) ^ 2)
			end
		end
		local rows, wide = {}, {}
		local count, at = 25, 1
		for i = 0, count - 1 do
			while at < #fine and long[at] < i / (count - 1) * long[#fine] - 1e-6 do
				at += 1
			end
			local row = fine[at]
			rows[i + 1] = { row[1], row[2], row[3] }
			wide[i + 1] = row[4] * (if i > 4 and i < count - 1 and i % 2 == 0 then 0.83 else 1)
		end
		local trunk = Shape.tube(rows, wide, { sides = 12, smooth = 0, cap = "round", colour = coat })
		trunk:Soft(180)
		local deep = Colour.dark(coat, 0.34)
		trunk:Paint(function(x, y, z, _, _, _, colour)
			local best, near = 1e9, 1
			for i, row in rows do
				local far = (x - row[1]) ^ 2 + (y - row[2]) ^ 2 + (z - row[3]) ^ 2 - wide[i] ^ 2
				if far < best then
					best, near = far, i
				end
			end
			return if near > 5 and near < count and near % 2 == 1 then deep else colour
		end)
		-- Two nostrils that look up.
		local holes = Shape.new()
		for _, side in { -1, 1 } do
			local x, z = 1.46 + side * 0.17, 3.58
			local y, nx, _, nz = trunk:Top(x, z)
			holes:Add(
				Bits.disc(Shape, 0.2, 0.27, 0x6A3D30, 9)
					:Turn(-90 + math.deg(math.asin(nz or 0)), 0, -math.deg(math.asin(nx or 0))),
				x,
				(y or -0.8) + 0.03,
				z
			)
		end
		trunk:Add(holes)
		return made(make, trunk)
	end,
}
