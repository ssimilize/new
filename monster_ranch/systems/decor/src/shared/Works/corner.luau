-- The shop corner, in the ink of the ranch: a hermit crab who lives in his caravan, the chest that keeps your things, a
-- mirror that likes you. They belong to every ranch and are not for sale (Decor.Corner). Acts/corner.luau plays them.
local Bits = require(script.Parent.Parent.Bits)

local GOLD, BARK, CREAM, INK, WHITE = Bits.GOLD, Bits.BARK, Bits.CREAM, Bits.INK, Bits.WHITE
local CORAL, TEAL, RED, BLUE, PINK, GRASS = 0xFF6F61, 0x2CB7B0, 0xFF4F5A, 0x3FA9FF, 0xFF9FD0, 0x4FBF45
local CRAB, BELLY = 0xFF8A3C, 0xFFD9A0
local SIDES = { -1, 1 }

local function cel(make, shape, shade)
	local Shape = make.Shape
	local L = Shape.LIGHT
	shape:Paint(function(_, _, _, nx, ny, nz, colour)
		local light = nx * L[1] + ny * L[2] + nz * L[3]
		return if light > 0.1 then colour else Shape.Colour.dark(colour, shade or 0.22)
	end)
	return shape:Calm(0.7):Minor()
end

-- Two tones with one clean edge, and ink around it. What is drawn on comes after.
local function toon(make, shape, face, options)
	local o = options or {}
	local Shape = make.Shape
	local L, Colour = Shape.LIGHT, Shape.Colour
	if o.trim ~= false then
		Bits.trim(shape, o.floor)
	end
	local plain = shape:Clone()
	shape:Split(
		function(_, _, _, nx, ny, nz)
			return nx * L[1] + ny * L[2] + nz * L[3] - 0.03
		end,
		nil,
		function(_, _, _, _, _, _, colour)
			local r, _, b = Colour.split(colour)
			local amount = 0.32 * (1.2 - 0.55 * Colour.bright(colour))
			return Colour.dark(colour, amount, math.clamp((r - b) / 170, 0, 0.9))
		end
	)
	shape:Calm(0.8):Hull(o.line or 0.15, INK, { of = plain, uneven = 0.3, below = 0.45 })
	if face then
		shape:Add(face)
	end
	return { make.Craft.piece(shape, "SmoothPlastic") }
end

local function ball(Shape, size, colour, detail)
	return Shape.ball(size, detail or 2):Soft(180):Paint(colour)
end

-- The shell winds around this point; at the end its mouth comes forward to the left.
local CX, CY, GROW, WIDE = 0.9, 6.9, 0.196, 0.55
local function coil(turn)
	local far = 4.3 * math.exp(-GROW * turn)
	local a = -math.pi / 2 + turn
	return CX + far * math.cos(a), CY + far * math.sin(a), far * WIDE
end

return {
	["corner/decor_wagon"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			-- ── The shell: one long horn, wound up. ──
			local points, radius = {}, {}
			local last = 4.15 * math.pi
			for i = 0, 24 do
				local x, y, r = coil(last * (1 - i / 24))
				points[i + 1], radius[i + 1] = { x, y, -0.4 }, r
			end
			for _, at in { { -1.3, 2.75, 0, 2.5 }, { -2.9, 3, 1.3, 2.6 }, { -3.7, 3.15, 2.5, 2.78 } } do
				table.insert(points, { at[1], at[2], at[3] })
				table.insert(radius, at[4])
			end
			local long = { 0 }
			for i = 2, #points do
				local a, b = points[i - 1], points[i]
				long[i] = long[i - 1]
					+ (Vector3.new(b[1], b[2], b[3]) - Vector3.new(a[1], a[2], a[3])).Magnitude
			end
			local shell = Shape.tube(points, function(share)
				local far = share * long[#long]
				for i = 2, #long do
					if far <= long[i] + 1e-6 then
						return radius[i - 1]
							+ (radius[i] - radius[i - 1]) * (far - long[i - 1]) / (long[i] - long[i - 1])
					end
				end
				return radius[#radius]
			end, { sides = 14, smooth = 0, cap = "flat", colour = CORAL, soft = 180 })
			-- Painted like a tent: coral and cream, ring by ring.
			local soft = Shape.Colour
			local f = shell.f
			for t = 1, #f, 3 do
				local ring = math.min(f[t], f[t + 1], f[t + 2]) // 14
				local tone = soft.of(if ring // 2 % 2 == 0 then CREAM else CORAL)
				shell.c[t], shell.c[t + 1], shell.c[t + 2] = tone, tone, tone
			end
			local small = Shape.new()

			-- ── The mouth of the shell: dark inside, a golden rim. ──
			local way = CFrame.lookAt(Vector3.new(-3.7, 3.15, 2.5), Vector3.new(-3.7 + 0.8, 3.1, 2.5 - 1.2))
			local mouth = Bits.disc(Shape, 5, 5, 0x5A2340, 18, 0x2A1230)
			small:Add(mouth, way * CFrame.new(0, 0, 0.4))
			-- The very middle of the shell is a star.
			small:Add(cel(make, Bits.badge(Shape, "star", 1.05, GOLD, 0.5), 0.14), CX, CY, 0.35)
			shell:Add(
				Shape.tube(
					Bits.ring(20, 2.72),
					0.3,
					{ sides = 6, smooth = 1, closed = true, colour = GOLD, soft = 180 }
				),
				way * CFrame.new(0, 0, 0.55)
			)

			-- ── The board it stands on; the wheels are things of their own: he takes his house along. ──
			shell:Add(
				Shape.tube({ { 3.3, 1.95, -2.7 }, { 3.3, 1.95, 2.2 } }, 0.22, { sides = 6, colour = BARK })
			)
			shell:Add(
				Shape.box(Vector3.new(6, 0.5, 3.6), { round = 0.16, steps = 1 }):Paint(BARK),
				2.6,
				2.2,
				-0.3
			)

			-- ── A round window in the last bend, somebody left the light on. ──
			local pane = Bits.disc(Shape, 1.9, 1.9, 0xFFF3A8, 22, 0xFFC23A)
			pane:Add(Shape.box(Vector3.new(1.9, 0.15, 0.1)):Paint(BARK), 0, 0, 0.05)
			pane:Add(Shape.box(Vector3.new(0.15, 1.9, 0.1)):Paint(BARK), 0, 0, 0.05)
			local wx, wy = 3.95, 6.7
			Bits.on(shell, pane, wx, wy, small, 0.16, true)
			local depth, nx, ny, nz = shell:Front(wx, wy)
			local out = CFrame.lookAt(Vector3.new(wx, wy, depth), Vector3.new(wx - nx, wy - ny, depth - nz))
			shell:Add(
				Shape.tube(
					Bits.ring(20, 1.05),
					0.2,
					{ sides = 6, smooth = 1, closed = true, colour = TEAL, soft = 180 }
				),
				out * CFrame.new(0, 0, 0.12)
			)
			-- Its flower box.
			shell:Add(
				Shape.box(Vector3.new(2.5, 0.62, 0.7), { round = 0.14, steps = 1 }):Paint(BLUE),
				out * CFrame.new(0, -1.55, 0.45)
			)
			for i = -2, 2, 2 do
				small:Add(
					cel(make, Bits.flower(Shape, 0.72, ({ PINK, GOLD, WHITE, RED, PINK })[i + 3])):Turn(
						50,
						0,
						0
					),
					out * CFrame.new(i * 0.5, -1.12 + 0.12 * (i % 2), 0.62)
				)
			end

			-- ── A crooked chimney with a hat of tin. ──
			shell:Add(
				Shape.tube(
					{ { 1.9, 9.6, -0.8 }, { 2.1, 11.2, -0.8 }, { 2.7, 11.9, -0.8 }, { 2.7, 12.9, -0.8 } },
					0.42,
					{ sides = 10, smooth = 2, colour = 0x7F8BB0, soft = 180 }
				)
			)
			shell:Add(
				Bits.open(Shape, { { 0.95, 0 }, { 0.75, 0.4 }, { 0, 0.8 } }, TEAL, 12, 0),
				2.7,
				13.15,
				-0.8
			)

			-- ── A hook for the lantern, a sign with a crown. ──
			shell:Add(
				Shape.tube(
					{ { -2, 8.1, 0.2 }, { -3.2, 9.1, 1.2 }, { -4.5, 9, 2.3 }, { -4.8, 8.4, 2.6 } },
					0.16,
					{ sides = 6, smooth = 2, colour = 0x6B4A8A, soft = 180 }
				)
			)

			-- ── Bunting from the chimney down to the hook. ──
			local from, to = Vector3.new(2.6, 12.4, -0.2), Vector3.new(-4.4, 9, 2.4)
			local line = {}
			for i = 0, 10 do
				local at = from:Lerp(to, i / 10)
				line[i + 1] = { at.X, at.Y - 4 * 0.9 * i / 10 * (1 - i / 10), at.Z }
			end
			small:Add(Shape.tube(line, 0.06, { sides = 4, colour = INK, soft = 180 }))
			for i = 1, 9 do
				local at = line[i + 1]
				local flag = Shape.slab({ { -0.36, 0 }, { 0, -0.85 }, { 0.36, 0 } }, 0.08, {
					colour = ({ RED, GOLD, TEAL, PINK, BLUE })[(i - 1) % 5 + 1],
				})
				small:Add(flag:Turn(0, -18, -24 + 5 * i), at[1], at[2], at[3])
			end

			-- ── A patch of cloth: this shell has seen the world. Steps for small customers. ──
			local patch = Shape.new()
			patch:Add(Bits.disc(Shape, 1.35, 1.25, 0x7C5CFF, 6))
			for i = 0, 5 do
				local a = i / 6 * 2 * math.pi + 0.5
				patch:Add(Bits.line(Shape, {
					{ math.cos(a) * 0.45, math.sin(a) * 0.42, 0.04 },
					{ math.cos(a) * 0.74, math.sin(a) * 0.7, 0.04 },
				}, 0.09, WHITE))
			end
			Bits.on(shell, patch, -0.7, 8.6, small, 0.08)
			for i, at in
				{ { 5.9, 0.6, 0.9 }, { 5, 2.9, 1.1, WHITE }, { 1.2, 2.4, 0.8 }, { 0.6, -3, 1.2, GOLD } }
			do
				small:Add(cel(make, Bits.tuft(Shape, at[3], GRASS, 5, i)), at[1], 0, at[2])
				if at[4] then
					small:Add(
						cel(make, Bits.flower(Shape, 0.85, at[4])):Turn(35, 0, 0),
						at[1],
						at[3],
						at[2] + 0.2
					)
				end
			end
			return toon(make, shell, small, { floor = 0.05, unit = 6 })
		end,
	},

	["corner/decor_wheel"] = function(make)
		local Shape = make.Shape
		local out = Shape.tube(
			Bits.ring(20, 1.75),
			0.27,
			{ sides = 6, smooth = 1, closed = true, colour = TEAL, soft = 180 }
		)
		for i = 0, 3 do
			out:Add(Shape.box(Vector3.new(3.4, 0.3, 0.3)):Paint(CREAM):Turn(0, 0, i * 45 + 12))
		end
		out:Add(ball(Shape, Vector3.new(0.95, 0.95, 0.85), GOLD))
		return toon(make, out, nil, { trim = false, line = 0.12 })
	end,
	-- Teal and cream, with a wavy hem; its rail at the origin.
	["corner/decor_awning"] = function(make)
		local Shape = make.Shape
		local awning = Shape.sheet(6.6, 2.6, {
			cells = { 32, 3 },
			thick = 0.14,
			at = function(u, v)
				local a = (u - 0.5) * 2
				local wave = if v > 0.9 then 0.17 * math.cos(u * 8 * 2 * math.pi) - 0.1 else 0
				return a * (2.8 + 0.75 * v), -0.95 * a * a * (0.7 + 0.5 * v) - 0.55 * v * v + wave, 2.2 * v
			end,
		})
		local f, x, z = awning.f, awning.x, awning.z
		for t = 1, #f, 3 do
			local a, b, c = f[t], f[t + 1], f[t + 2]
			local wide = 2.8 + 0.75 * (z[a] + z[b] + z[c]) / 6.6
			local stripe = math.floor(((x[a] + x[b] + x[c]) / 3 / wide + 1) * 4)
			local tone = Shape.Colour.of(if stripe % 2 == 0 then TEAL else WHITE)
			awning.c[t], awning.c[t + 1], awning.c[t + 2] = tone, tone, tone
		end
		return toon(make, awning:Soft(180), nil, { trim = false, line = 0.12 })
	end,

	-- Hermann. His eyes and claws are things of their own.
	["corner/decor_keeper"] = function(make)
		local Shape = make.Shape
		local body = Shape.puff(
			{ { 0, 2.2, 0, 1.75 }, { 0, 1.6, 0.35, 1.7 } },
			{ detail = 4, blend = 0.4, centre = { 0, 1.9, 0.1 }, colour = CRAB }
		)
		body:Split(function(px, py, pz)
			return 1.25 - math.sqrt((px / 1.15) ^ 2 + ((py - 1.1) / 0.95) ^ 2) - (if pz < 0 then 9 else 0)
		end, BELLY)
		for _, side in SIDES do
			for i = 0, 2 do
				local ahead = 1.1 - i * 1
				body:Add(Shape.tube({
					{ side * 1.1, 1.1, ahead * 0.7 },
					{ side * 2.3, 1.75 - i * 0.1, ahead },
					{ side * 3.05, 0.9, ahead * 1.15 },
					{ side * 3.3, 0, ahead * 1.2 },
				}, function(t)
					return 0.36 - 0.24 * t
				end, { sides = 5, smooth = 1, cap = "point", colour = 0xF0702A, soft = 180 }))
			end
		end
		local small = Shape.new()
		-- A smile that has sold a thousand hats, and the moustache for it.
		Bits.on(body, Bits.mouth(Shape, 1.35, 0.62), 0, 1.62, small, 0.08)
		for _, side in SIDES do
			local tache = Shape.tube({
				{ side * 0.02, 0, 0 },
				{ side * 0.6, -0.12, 0.06 },
				{ side * 1.15, 0.08, 0 },
				{ side * 1.4, 0.5, -0.2 },
				{ side * 1.12, 0.62, -0.15 },
			}, function(t)
				return 0.27 - 0.2 * t
			end, { sides = 5, smooth = 1, cap = "round", colour = 0x7A3B2A, soft = 180 })
			small:Add(cel(make, tache), 0, 1.98, 2.02)
			Bits.on(body, Bits.disc(Shape, 0.62, 0.42, Bits.CHEEK, 14), side * 1.12, 1.7, small, 0.05)
		end
		-- A bow tie: he is at work.
		small:Add(cel(make, Bits.bow(Shape, 1.3, BLUE)), 0, 0.72, 2.12)
		return toon(make, body, small, { floor = -0.1, unit = 4, line = 0.13 })
	end,
	-- Its foot at the origin.
	["corner/decor_eye"] = function(make)
		local Shape = make.Shape
		local body = Shape.tube({ { 0, -0.2, 0 }, { 0.05, 0.6, 0.06 }, { 0, 1.2, 0 } }, function(t)
			return 0.3 - 0.08 * t
		end, { sides = 9, smooth = 2, colour = CRAB, soft = 180 })
		local white = ball(Shape, 1.35, WHITE, 4)
		-- A lid the colour of his skin.
		white:Split(function(_, py, pz)
			return py * 0.9 - pz * 0.5 - 0.3
		end, CRAB)
		body:Add(white, 0, 1.65, 0)
		local small = Shape.new()
		local iris = Bits.disc(Shape, 0.82, 0.92, INK, 18)
		iris:Add(Bits.disc(Shape, 0.68, 0.78, 0x145E5B, 18, 0x4FE0C8), 0, 0, 0.03)
		iris:Add(Bits.disc(Shape, 0.4, 0.48, INK, 14), 0, 0.02, 0.06)
		iris:Add(Bits.disc(Shape, 0.24, 0.27, WHITE, 10), -0.13, 0.2, 0.09)
		iris:Add(Bits.disc(Shape, 0.12, 0.13, WHITE, 8), 0.13, -0.17, 0.09)
		Bits.on(body, iris, 0, 1.58, small, 0.06)
		return toon(make, body, small, { unit = 3, line = 0.12, trim = false })
	end,
	-- The big one, for hats and for waving; its shoulder at the origin, pointing to +x.
	["corner/decor_claw"] = function(make)
		local Shape = make.Shape
		local body = Shape.tube({ { 0, 0, 0 }, { 0.75, -0.25, 0.3 }, { 1.35, 0.3, 0.45 } }, 0.34, {
			sides = 8,
			smooth = 2,
			cap = "round",
			colour = 0xF0702A,
			soft = 180,
		})
		body:Add(ball(Shape, Vector3.new(1.6, 1.9, 1.15), CRAB, 4), 1.55, 1, 0.5)
		body:Add(
			Shape.tube(
				{ { 1.15, 1.3, 0.5 }, { 0.85, 2.1, 0.5 }, { 1.25, 2.85, 0.5 }, { 1.7, 3, 0.5 } },
				function(t)
					return 0.52 - 0.4 * t
				end,
				{ sides = 9, smooth = 2, cap = "round", colour = CRAB, soft = 180 }
			)
		)
		body:Add(Shape.tube({ { 2, 1.3, 0.5 }, { 2.4, 1.95, 0.5 }, { 2.25, 2.55, 0.5 } }, function(t)
			return 0.42 - 0.3 * t
		end, { sides = 9, smooth = 2, cap = "round", colour = CRAB, soft = 180 }))
		local small = Shape.new()
		for _, at in { { 1.2, 0.75, 0.3 }, { 1.7, 0.5, 0.24 }, { 1.85, 1.05, 0.18 } } do
			Bits.on(body, Bits.disc(Shape, at[3], at[3], BELLY, 10), at[1], at[2], small, 0.05)
		end
		return toon(make, body, small, { unit = 3, line = 0.12 })
	end,
	["corner/decor_lantern"] = function(make)
		local Shape = make.Shape
		local body = Bits.open(Shape, { { 0.62, -0.85 }, { 0.2, -0.45 }, { 0, -0.3 } }, TEAL, 12, 0)
		body:Add(Bits.open(Shape, { { 0.5, -2.05 }, { 0.62, -1.9 }, { 0.55, -1.75 } }, TEAL, 12, 0))
		body:Add(
			Shape.tube(Bits.ring(10, 0.2), 0.07, { sides = 5, smooth = 1, closed = true, colour = TEAL }),
			0,
			-0.15,
			0
		)
		local glass = ball(Shape, Vector3.new(1.02, 1.1, 1.02), 0xFFC93C, 3)
		local face = Shape.new()
		for _, side in SIDES do
			Bits.on(glass, Bits.disc(Shape, 0.15, 0.2, INK, 9), side * 0.2, 0.06, face, 0.03)
		end
		Bits.on(glass, Bits.arc(Shape, 0.26, -0.12, 0.06), 0, -0.1, face, 0.03)
		body:Add(glass:Add(face), 0, -1.3, 0)
		return toon(make, body, nil, { unit = 2, line = 0.09, trim = false })
	end,

	-- The chest has eaten all your things, and is proud of how many fit in.
	["corner/decor_chest"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local wood = 0xC4793C
			local body = Shape.box(Vector3.new(5.4, 2.7, 3.5), { round = 0.5, steps = 2, bulge = 0.18 })
				:Paint(wood)
			body:Move(0, 1.75, 0)
			body:Split(function(px)
				return 0.34 - math.abs(math.abs(px) - 1.85)
			end, GOLD)
			body:Split(function(_, py)
				return py - 2.72
			end, GOLD)
			for _, side in SIDES do
				for _, z in SIDES do
					body:Add(ball(Shape, Vector3.new(1.35, 0.95, 1.5), 0x9A5A2E, 2), side * 2, 0.42, z * 1.15)
				end
			end
			local small = Shape.new()
			-- Everything that peeps out.
			local heap = Shape.new()
			heap:Add(ball(Shape, 1.7, RED, 3), -1.5, 3.2, 0.1)
			heap:Add(Bits.badge(Shape, "star", 1.9, GOLD):Turn(-16, 14, 12), 0.1, 3.75, -0.1)
			heap:Add(ball(Shape, Vector3.new(1.5, 1.35, 1.6), 0xFFD84A, 4), 1.5, 3.25, 0.1)
			heap:Add(ball(Shape, Vector3.new(0.75, 0.4, 0.55), 0xFF8A2B, 2), 1.5, 3.25, 0.98)
			heap:Add(
				Shape.tube({ { -0.6, 3, -0.6 }, { -0.75, 4.3, -0.7 } }, 0.13, { sides = 6, colour = WHITE })
			)
			heap:Add(ball(Shape, Vector3.new(1.1, 1.1, 0.45), 0xB07BFF, 3), -0.8, 4.65, -0.7)
			for _, side in SIDES do
				Bits.on(heap, Bits.disc(Shape, 0.2, 0.28, INK, 9), 1.5 + side * 0.3, 3.62, small, 0.06)
			end
			small:Add(cel(make, Bits.badge(Shape, "heart", 0.8, PINK)):Turn(-10, 0, -14), -1.5, 3.45, 1)
			body:Add(heap)
			-- Teeth along the edge, a tongue that hangs out.
			for i = -3, 3 do
				local tooth = Shape.tube({ { 0, 0, 0 }, { 0, 0.5, 0 } }, function(t)
					return 0.29 - 0.17 * t
				end, { sides = 6, cap = "round", smooth = 0, colour = WHITE, soft = 180 })
				if math.abs(i) > 1 then
					small:Add(cel(make, tooth, 0.14), i * 0.72, 3, 1.62)
				end
			end
			local function tongue(wide, colour, ahead)
				local out = Shape.tube(
					{
						{ 0, 3, 1.2 },
						{ 0, 3.2, 1.85 },
						{ 0.05, 2.5, 2.3 },
						{ 0.16, 1.5, 2.4 },
						{ 0.22, 0.9, 2.7 },
					},
					wide,
					{
						sides = 10,
						smooth = 2,
						flat = 0.28,
						up = Vector3.zAxis,
						cap = "round",
						colour = colour,
						soft = 180,
					}
				)
				small:Add(out:Calm(0.8):Minor(), 0, 0, ahead)
			end
			tongue(0.88, INK, -0.1)
			tongue(0.74, 0xFF8FA6, 0.05)
			small:Add(
				Bits.line(
					Shape,
					{ { 0.05, 2.6, 2.6 }, { 0.12, 2, 2.68 }, { 0.17, 1.4, 2.74 } },
					0.09,
					0xD9557A
				)
			)
			for i, at in { { 3.2, 0.9, 1, WHITE }, { -3.1, 1.2, 0.85 }, { -2.7, -1.7, 1.1, PINK } } do
				small:Add(cel(make, Bits.tuft(Shape, at[3], GRASS, 5, i)), at[1], 0, at[2])
				if at[4] then
					small:Add(
						cel(make, Bits.flower(Shape, 0.8, at[4])):Turn(35, 0, 0),
						at[1],
						at[3],
						at[2] + 0.2
					)
				end
			end
			return toon(make, body, small, { floor = 0.05, line = 0.14 })
		end,
	},
	-- Its hinge at the origin; closed it lies towards +z.
	["corner/decor_chest_lid"] = function(make)
		local Shape = make.Shape
		local lid = Shape.tube({ { -2.75, 0, 1.75 }, { 2.75, 0, 1.75 } }, 1.85, {
			sides = 22,
			smooth = 4,
			cap = "flat",
			colour = 0xC4793C,
		})
		lid:Flat(0)
		lid:Soft(40)
		lid:Split(function(px)
			return 0.34 - math.abs(math.abs(px) - 1.85)
		end, GOLD)
		lid:Split(function(_, py)
			return 0.36 - py
		end, GOLD)
		local small = Shape.new()
		Bits.on(
			lid,
			Bits.face(Shape, 2.5, { mood = "laugh", open = true, iris = 0x9B5CFF }),
			0,
			0.75,
			small,
			0.08
		)
		return toon(make, lid, small, { line = 0.14 })
	end,

	-- The mirror thinks you look wonderful. It thinks so of itself too.
	["corner/decor_mirror"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local frame = Shape.tube(
				Bits.ring(24, function(a)
					return 2.35 + 0.95 * math.abs(math.sin(a)) ^ 1.4
				end),
				0.42,
				{ sides = 9, smooth = 1, closed = true, colour = GOLD, soft = 180 }
			):Move(0, 4.6, 0)
			for _, side in SIDES do
				-- Curled feet and shoulders.
				frame:Add(Shape.tube({
					{ side * 1.1, 1.7, 0 },
					{ side * 1.7, 0.8, 0.5 },
					{ side * 2.5, 0.4, 1 },
					{ side * 2.75, 0.95, 1.1 },
					{ side * 2.35, 1.1, 1.05 },
				}, function(t)
					return 0.42 - 0.2 * t
				end, { sides = 8, smooth = 2, cap = "round", colour = GOLD, soft = 180 }))
				frame:Add(Shape.tube({
					{ side * 2.5, 5.4, 0 },
					{ side * 3.4, 6.1, 0 },
					{ side * 3.5, 6.9, 0.1 },
					{ side * 2.95, 6.95, 0.15 },
				}, function(t)
					return 0.36 - 0.18 * t
				end, { sides = 8, smooth = 2, cap = "round", colour = GOLD, soft = 180 }))
			end
			frame:Add(
				Shape.tube(
					{ { 0, 2, -0.3 }, { 0, 0.2, -2 } },
					0.28,
					{ sides = 7, cap = "round", colour = 0xC98A2B }
				)
			)
			-- Her head on top, with a crown.
			local head = ball(Shape, Vector3.new(2.5, 2.1, 1.7), PINK, 4)
			frame:Add(head, 0, 8.4, 0.1)
			local crown = Bits.open(Shape, { { 0.78, 0 }, { 0.95, 0.75 } }, GOLD, 15, 0, {
				wave = function()
					return 1
				end,
			})
			frame:Add(crown, 0, 9.25, 0.1)
			local small = Shape.new()
			Bits.around(5, function(a)
				small:Add(
					cel(make, ball(Shape, 0.36, RED, 2)),
					math.cos(a) * 0.95,
					10.1,
					0.1 + math.sin(a) * 0.95
				)
			end)
			Bits.on(
				frame,
				Bits.face(Shape, 1.55, { mood = "sleep", lash = true, cheeks = false }),
				0,
				8.4,
				small,
				0.07
			)
			-- The glass: morning sky, two lights across it.
			local glass = Shape.slab(
				(function()
					local out = {}
					for i = 0, 25 do
						local a = i / 26 * 2 * math.pi
						local r = 2.2 + 0.95 * math.abs(math.sin(a)) ^ 1.4
						out[i + 1] = { math.cos(a) * r, math.sin(a) * r }
					end
					return out
				end)(),
				0.3,
				{ colour = 0xBDEBFF }
			)
			glass:Paint(function(_, py)
				return Shape.Colour.mix(0x7FC8FF, 0xE6FBFF, math.clamp((py + 3) / 6, 0, 1))
			end)
			small:Add(glass:Calm(0.95):Minor(), 0, 4.6, 0)
			for _, at in { { -0.7, 0.75 }, { 0.35, 0.3 } } do
				small:Add(Bits.disc(Shape, at[2], 4.4, WHITE, 4):Turn(0, 0, -28), at[1], 4.7, 0.22)
			end
			for i, at in { { 2.9, 0.4, 1, WHITE }, { -2.6, 1.3, 0.8 }, { -3.2, 0.1, 1.1, 0xFF9F2E } } do
				small:Add(cel(make, Bits.tuft(Shape, at[3], GRASS, 5, i)), at[1], 0, at[2])
				if at[4] then
					small:Add(
						cel(make, Bits.flower(Shape, 0.8, at[4])):Turn(35, 0, 0),
						at[1],
						at[3],
						at[2] + 0.2
					)
				end
			end
			return toon(make, frame, small, { floor = 0.05, line = 0.13, trim = false })
		end,
	},
}
