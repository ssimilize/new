--!native
--!optimize 2
--[[
	Details: the small things that make a craft what it is, as shapes of their own to Add or Scatter. All of them
	are left out of the plain version; threads, buttons and faces carry no picture. y points away from the surface they stand on.

	  stitches(shape, field, { spacing, length, width, colour })   a row of flat threads across the line where field = 0,
	                                         a little askew, each in its own small shadow; they follow the skin
	  button(size, colour, thread)           four holes and a cross of thread
	  knot(size, colour)                     the tied end of a balloon, hanging down
	  bulbs(points, size)                    { shape, shape, shape }: lamps on the points, every third in one shape,
	                                         for three pieces with light = true and blink = 1, 2, 3
	  drip(length, size, colour, seed)       paint running down from the origin
	  lock(length, width, root, tip)         one lock of long fur, seen from outside only
	  puff(size, root, tip)                  one tight curl of wool: half a ball without a floor
	  crystal(length, width, colour, seed)   a cut stone with a slanted top
	  eye(size, { look, ink, white })        a pie-cut eye facing +z
	  smile(width, { ink, open })            a mouth facing +z
	  glove(size, { colour, ink })           a white hand with four fat fingers, pointing up
]]

type Any = any

return function(Shape: Any)
	local Colour = Shape.Colour
	local Details = {}

	-- Puts `piece` on a place with y along the normal and x along the given direction.
	local function stand(
		into: Any,
		piece: Any,
		at: { number },
		size: number,
		dx: number,
		dy: number,
		dz: number,
		lift: number
	)
		local nx, ny, nz = at[4], at[5], at[6]
		local d = dx * nx + dy * ny + dz * nz
		dx, dy, dz = dx - nx * d, dy - ny * d, dz - nz * d
		local long = math.sqrt(dx * dx + dy * dy + dz * dz)
		if long < 1e-6 then
			dx, dy, dz = if math.abs(ny) < 0.9 then nz else 1, 0, if math.abs(ny) < 0.9 then -nx else 0
			long = math.sqrt(dx * dx + dz * dz)
		end
		dx, dy, dz = dx / long, dy / long, dz / long
		local zx, zy, zz = dy * nz - dz * ny, dz * nx - dx * nz, dx * ny - dy * nx
		into:Place(
			piece,
			size,
			at[1] + nx * lift,
			at[2] + ny * lift,
			at[3] + nz * lift,
			dx,
			nx,
			zx,
			dy,
			ny,
			zy,
			dz,
			nz,
			zz
		)
	end
	Details.stand = stand

	function Details.stitches(shape: Any, field: any, options: any): Any
		local length, width = options.length or 0.5, options.width or 0.12
		local thread = Colour.of(options.colour or 0xFFFFFF)
		local out = Shape.new()
		local x, y, z, f, c = shape.x, shape.y, shape.z, shape.f, shape.c
		-- What the cloth looks like there: its shadow is a deeper tone of it.
		local function cloth(at: { number }): number
			local best, colour = math.huge, 0x808080
			for i = 1, #f, 3 do
				local n = f[i]
				local far = (x[n] - at[1]) ^ 2 + (y[n] - at[2]) ^ 2 + (z[n] - at[3]) ^ 2
				if far < best then
					best, colour = far, c[i]
				end
			end
			return colour
		end
		-- Round ends: narrow, wide, wide, narrow.
		local function shadow(share: number): number
			return width * (if share < 0.1 or share > 0.9 then 0.7 else 1.5)
		end
		for _, loop in shape:Trace(field) do
			for i, at in Shape.along(loop, options.spacing or length * 1.3) do
				-- Across the seam, and a little askew: a hand made them.
				local tx, ty, tz = at[7], at[8], at[9]
				local cx, cy, cz = at[5] * tz - at[6] * ty, at[6] * tx - at[4] * tz, at[4] * ty - at[5] * tx
				local skew = 0.32 + 0.3 * math.noise(i * 0.7, 0.3)
				local way = { cx + tx * skew, cy + ty * skew, cz + tz * skew }
				local long = length * (0.95 + 0.2 * math.noise(i * 1.3, 4.1))
				local size = math.sqrt(way[1] ^ 2 + way[2] ^ 2 + way[3] ^ 2)
				local ux, uy, uz = way[1] / size, way[2] / size, way[3] / size
				out:Add(shape:Strip(
					{
						at[1] - ux * long * 0.54,
						at[2] - uy * long * 0.54 - width * 0.22,
						at[3] - uz * long * 0.54,
					},
					way,
					long * 1.08,
					shadow,
					{
						cells = { 1, 2 },
						height = 0,
						lift = width * 0.06,
						colour = Colour.dark(cloth(at), 0.17, 0.5),
					}
				))
				-- The thread comes out of the cloth on one side, lies on it, spans the dent of the seam and goes in on the
				-- other. On either side it lies as high as the cloth is, however fat that is stuffed.
				local line = {}
				for step, far in { -0.5, -0.27, 0.27, 0.5 } do
					far *= long
					local x1, y1, z1, nx, ny, nz =
						shape:Near(at[1] + ux * far, at[2] + uy * far, at[3] + uz * far)
					local lift = width * (if step == 1 or step == 4 then 0.04 else 0.36)
					line[step] = { x1 + nx * lift, y1 + ny * lift, z1 + nz * lift, nx, ny, nz }
				end
				local left, right = line[2], line[3]
				local nx, ny, nz = left[4] + right[4], left[5] + right[5], left[6] + right[6]
				local up = math.max(math.sqrt(nx * nx + ny * ny + nz * nz), 1e-6)
				nx, ny, nz = nx / up, ny / up, nz / up
				local dx, dy, dz = right[1] - left[1], right[2] - left[2], right[3] - left[3]
				local sx, sy, sz = ny * dz - nz * dy, nz * dx - nx * dz, nx * dy - ny * dx
				local across = math.max(math.sqrt(sx * sx + sy * sy + sz * sz), 1e-6)
				sx, sy, sz = sx / across, sy / across, sz / across
				local before
				for step, p in line do
					local half = width * (if step == 1 or step == 4 then 0.26 else 0.5)
					local low = width * 0.3
					local row = {
						out:Vertex(
							p[1] - sx * half - nx * low,
							p[2] - sy * half - ny * low,
							p[3] - sz * half - nz * low
						),
						out:Vertex(p[1], p[2], p[3]),
						out:Vertex(
							p[1] + sx * half - nx * low,
							p[2] + sy * half - ny * low,
							p[3] + sz * half - nz * low
						),
					}
					if before then
						for k = 1, 2 do
							out:Quad(before[k], row[k], row[k + 1], before[k + 1], thread, -1, 0)
						end
					end
					before = row
				end
			end
		end
		return out:Bare()
	end

	function Details.button(size: number, colour: any, thread: any): Any
		local r = size / 2
		local button = Shape.lathe({
			{ r * 0.9, 0 },
			{ r, r * 0.22 },
			{ r * 0.86, r * 0.42 },
			{ r * 0.66, r * 0.26 },
			{ 0, r * 0.26 },
		}, {
			sides = 14,
			colour = colour,
		}):Shade({ hollow = 0.7, fall = 0 })
		for _, turn in { 45, -45 } do
			button:Add(
				Shape.box(Vector3.new(r * 0.75, r * 0.2, r * 0.2), { colour = thread }):Turn(0, turn),
				0,
				r * 0.32,
				0
			)
		end
		return button:Bare()
	end

	function Details.knot(size: number, colour: any): Any
		return Shape.lathe({
			{ 0, 0 },
			{ size * 0.22, -size * 0.12 },
			{ size * 0.2, -size * 0.3 },
			{ size * 0.55, -size * 0.85 },
			{ size * 0.4, -size * 0.8 },
			{ 0, -size * 0.4 },
		}, {
			sides = 8,
			colour = colour,
			soft = 25,
			wave = function(angle, share)
				return 1 + (if share > 0.5 then 0.16 * math.sin(angle * 4) else 0)
			end,
		}):Minor()
	end

	function Details.bulbs(points: { any }, size: number): { Any }
		local bulb = Shape.ball(size, 1):Soft(180):Turn(31.7) -- its roundest side towards the viewer
		local out = { Shape.new(), Shape.new(), Shape.new() }
		for i, point in points do
			local x, y, z = point[1], point[2], point[3]
			if point[4] then
				x, y, z = x + point[4] * size * 0.3, y + point[5] * size * 0.3, z + point[6] * size * 0.3
			end
			out[(i - 1) % 3 + 1]:Add(bulb, x, y, z)
		end
		for _, shape in out do
			shape:Minor()
		end
		return out
	end

	function Details.drip(length: number, size: number, colour: any, seed: number?): Any
		local s = seed or 1
		return Shape.lathe({
			{ size * 1.5, 0 },
			{ size * 0.72, -length * 0.22 },
			{ size * 0.5, -length * 0.6 },
			{ size * 0.95, -length * 0.86 },
			{ size * 0.7, -length * 0.97 },
			{ 0, -length },
		}, {
			sides = 6,
			colour = colour,
			shift = function(share)
				return math.sin(share * 3 + s) * size * 0.25, math.cos(share * 2.3 + s) * size * 0.2
			end,
		}):Minor()
	end

	function Details.lock(length: number, width: number, root: any, tip: any): Any
		local out = Shape.new()
		-- A slim tuft, broad below its middle, that ends in a point bent up a little. Only its outside is drawn (-x).
		local rows = {}
		for i, row in { { 0, 0.62, 0 }, { 0.42, 1, 0.03 }, { 0.78, 0.56, 0.02 } } do
			rows[i] = {
				out:Vertex(row[3] * length, row[1] * length, -row[2] * width / 2),
				out:Vertex(row[3] * length, row[1] * length, row[2] * width / 2),
			}
		end
		local peak = out:Vertex(-length * 0.05, length * 1.12, width * 0.12)
		local low, high = Colour.of(root), Colour.of(tip)
		local tones = { low, Colour.mix(low, high, 0.6), high, high }
		for i = 1, 2 do
			out:Quad(rows[i][1], rows[i][2], rows[i + 1][2], rows[i + 1][1], 0, -1, 0)
		end
		out:Triangle(rows[3][1], rows[3][2], peak, 0, -1, 0)
		for at = 1, #out.c do
			out.c[at] = tones[(out.f[at] - 1) // 2 + 1]
		end
		return out
	end

	-- A thick tuft of wool, one long along y: a dome over its outside (-x) that swings to the side and curls off at its tip.
	-- 21 triangles; the light goes over it as over something round. For whoever is large and shaggy (Craft.fluff, `tufts`).
	function Details.tuft(width: number, root: any, tip: any, swing: number?): Any
		local out = Shape.new()
		local low, high = Colour.of(root), Colour.of(tip)
		out.u, out.v, out.w = {}, {}, {}
		local tones, rows = {}, {}
		local function put(x: number, y: number, z: number, u: number, w: number, share: number): number
			local at = out:Vertex(x, y, z)
			local size = math.sqrt(u * u + w * w)
			out.u[at], out.v[at], out.w[at] = u / size, 0, w / size
			tones[at] = Colour.mix(low, high, share * share * 0.8 + share * 0.2)
			return at
		end
		for i, row in { { 0, 0.7, 0.02 }, { 0.3, 1, 0.2 }, { 0.66, 0.92, 0.24 }, { 0.92, 0.54, 0.13 } } do
			local t, w = row[1], row[2] * width / 2
			local curl, side = -0.1 * t ^ 3, (swing or 0.08) * math.sin(t * 4.6)
			rows[i] = {
				put(curl, t, side - w, -0.35, -1, t),
				put(curl - row[3] * width, t, side - w * 0.42, -1, -0.45, t),
				put(curl - row[3] * width, t, side + w * 0.42, -1, 0.45, t),
				put(curl, t, side + w, -0.35, 1, t),
			}
		end
		local peak = put(-0.14, 1.06, (swing or 0.08) * -1.1, -1, 0, 1)
		for i = 1, 3 do
			for k = 1, 3 do
				out:Quad(rows[i][k], rows[i][k + 1], rows[i + 1][k + 1], rows[i + 1][k], 0, -1, 0)
			end
		end
		for k = 1, 3 do
			out:Triangle(rows[4][k], rows[4][k + 1], peak, 0, -1, 0)
		end
		for at = 1, #out.c do
			out.c[at] = tones[out.f[at]]
		end
		return out
	end

	function Details.puff(size: number, root: any, tip: any): Any
		local out = Shape.new()
		local low, high = Colour.of(root), Colour.of(tip)
		local middle = Colour.mix(low, high, 0.7)
		local rows = {}
		for i, row in { { 0.5, 0 }, { 0.42, 0.27 } } do
			rows[i] = {}
			for k = 1, 6 do
				local a = (k + i * 0.5) / 6 * math.pi * 2
				rows[i][k] =
					out:Vertex(math.cos(a) * row[1] * size, row[2] * size, math.sin(a) * row[1] * size)
			end
		end
		local peak = out:Vertex(0, 0.42 * size, 0)
		for k = 1, 6 do
			local n = k % 6 + 1
			out:Triangle(rows[1][k], rows[2][k], rows[1][n], low, -1, 0)
			out:Triangle(rows[1][n], rows[2][k], rows[2][n], low, -1, 0)
			out:Triangle(rows[2][k], peak, rows[2][n], high, -1, 0)
		end
		for at, n in out.f do
			out.c[at] = if n <= 6 then low elseif n <= 12 then middle else high
		end
		return out
	end

	function Details.crystal(length: number, width: number, colour: any, seed: number?): Any
		local s = seed or 1
		local c = Colour.of(colour)
		local stone = Shape.lathe({
			{ width * 0.32, 0 },
			{ width * 0.5, length * 0.3 },
			{ width * 0.44, length * 0.72 },
			{ 0, length },
		}, {
			sides = 6,
			soft = 0,
			colour = c,
			wave = function(angle)
				return 1 + 0.22 * math.sin(angle * 2 + s)
			end,
			shift = function(share)
				return if share > 0.95 then width * 0.16 * math.cos(s) else 0, 0
			end,
		})
		-- Every facet its own tone, brighter to the tip.
		for t = 1, #stone.f // 3 do
			local tone = Colour.vary(c, math.sin(t * 2.4 + s), 0.16)
			for at = t * 3 - 2, t * 3 do
				local h = stone.y[stone.f[at]] / length
				stone.c[at] = Colour.mix(Colour.dark(tone, 0.22 * (1 - h)), 0xFFFFFF, 0.55 * h * h)
			end
		end
		return stone:Minor():Calm(0.7)
	end

	-- ─── Faces ──────────────────────────────────────────────────────────────────────

	function Details.eye(size: number, options: any): Any
		options = options or {}
		local ink, white = options.ink or 0x0B0B0C, options.white or 0xF6F2E6
		local look = options.look or -40 -- degrees, where the missing slice points
		local out = Shape.new()
		local function disc(width: number, height: number, z: number, colour: any, from: number?, to: number?)
			local first, last = math.rad(from or 0), math.rad(to or 360)
			local steps = 18
			local middle = out:Vertex(0, 0, z + size * 0.03)
			local before
			for i = 0, steps do
				local a = first + (last - first) * i / steps
				local now = if i == steps and not from
					then middle + 1
					else out:Vertex(math.cos(a) * width / 2, math.sin(a) * height / 2, z)
				if before then
					out:Triangle(middle, before, now, Colour.of(colour), -1, 0)
				end
				before = now
			end
		end
		disc(size * 0.88, size * 1.22, 0, ink)
		disc(size * 0.72, size * 1.06, size * 0.03, white)
		disc(size * 0.44, size * 0.74, size * 0.06, ink, look + 28, look + 332)
		return out:Bare():Calm(0.9)
	end

	function Details.smile(width: number, options: any): Any
		options = options or {}
		local ink = options.ink or 0x0B0B0C
		local points = {}
		for i = -4, 4 do
			local u = i / 4
			points[i + 5] = { u * width / 2, (u * u - 1) * width * 0.24, 0 }
		end
		local out = Shape.tube(points, function(share)
			return width * (0.035 + 0.02 * math.sin(share * math.pi))
		end, { sides = 4, smooth = 1, soft = 180, colour = ink, flat = 0.6 })
		for _, side in { -1, 1 } do
			out:Add(
				Shape.tube(
					{ { -width * 0.07, side * width * 0.02, 0 }, { width * 0.07, -side * width * 0.02, 0 } },
					width * 0.035,
					{
						sides = 4,
						soft = 180,
						colour = ink,
					}
				):Turn(0, 0, 60 * side),
				side * width / 2,
				0,
				0
			)
		end
		if options.open then
			local mouth = Shape.new()
			local before
			local middle = mouth:Vertex(0, -width * 0.12, width * 0.02)
			for i = 0, 12 do
				local u = i / 12 * 2 - 1
				local now = mouth:Vertex(u * width * 0.44, (u * u - 1) * width * 0.44 - width * 0.03, 0)
				if before then
					mouth:Triangle(middle, before, now, Colour.of(ink), -1, 0)
				end
				before = now
			end
			mouth:Triangle(middle, before, 2, Colour.of(ink), -1, 0)
			out:Add(mouth)
		end
		return out:Bare():Calm(0.9)
	end

	function Details.glove(size: number, options: any): Any
		options = options or {}
		local colour, ink = options.colour or 0xF6F2E6, options.ink or 0x0B0B0C
		local hand = Shape.ball(Vector3.new(size * 0.62, size * 0.6, size * 0.34), 2, 2.4)
			:Move(0, size * 0.42, 0)
		for i = -1, 1 do
			hand:Add(Shape.tube({
				{ i * size * 0.17, size * 0.55, 0 },
				{ i * size * 0.25, size * (0.98 - 0.06 * i * i), 0 },
			}, size * 0.105, { sides = 4, smooth = 1, soft = 180 }))
		end
		hand:Add(Shape.tube({
			{ size * 0.2, size * 0.32, 0 },
			{ size * 0.44, size * 0.46, size * 0.04 },
			{ size * 0.5, size * 0.64, size * 0.05 },
		}, size * 0.095, { sides = 5, smooth = 1 }))
		hand:Add(
			Shape.lathe(
				{ { size * 0.24, 0 }, { size * 0.29, size * 0.06 }, { size * 0.24, size * 0.14 } },
				{ sides = 6 }
			)
		)
		hand:Paint(colour):Shade({ contact = 0.3 })
		for i = -1, 1 do
			hand:Add(
				Shape.box(Vector3.new(size * 0.03, size * 0.18, size * 0.03), { colour = ink }),
				i * size * 0.13,
				size * 0.42,
				-size * 0.165
			)
		end
		return hand:Hull(size * 0.035, ink, { below = 0.2 }):Minor():Calm(0.8)
	end

	return Details
end
