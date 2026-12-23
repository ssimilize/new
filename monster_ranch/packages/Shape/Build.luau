--!native
--!optimize 2
--[[
	Build: the makers of shapes. Everything stands around the origin, y is up, sizes are studs. Every option
	table takes `colour` (default white) and `soft` (degrees from which on an edge is hard, default 50).
	All of them are closed, except bunch, sheet without `thick` and anything with open = true.

	  ball(size, detail, square)   size: diameter or Vector3. detail d gives 20 d^2 triangles (default 4).
	                               square: 2 = round, 4 = a soft cube, 1.4 = a soft diamond
	  box(size, { round, steps, cells, bulge })   round = radius of the edges, bulge = how far the sides swell
	  lathe(profile, { sides, smooth, wave, shift, open })   turned around y. profile = { { radius, height }, ... } from
	                               one end to the other; a point { r, h, true } stays a sharp corner. smooth = steps
	                               between points. wave(angle, share) -> factor of the radius; shift(share) -> dx, dz
	  tube(points, radius, { sides, smooth, closed, cap, flat, up })   points = Vector3 or { x, y, z }; radius = number,
	                               list or function(share). cap = "round" "flat" "point"; flat = thickness against width
	  slab(outline, thick, { round, steps, puff, rings, centre })   a flat outline (see Outline) with depth along z.
	                               puff = how much the faces swell like a pillow (outline seen from its centre)
	  sheet(width, depth, { cells = { a, b }, height, at, thick })   height(u, v) -> y, or at(u, v) -> x, y, z
	  puff(balls, { detail, blend, centre })   one skin over several balls { x, y, z, radius }: clouds, crowns, bushes
	  bunch(balls, { detail, flat })   the same balls { x, y, z, radius, colour }, each for itself: a crease between
	                               them, an ink line around each. What no one sees inside is left out, so it is open
	  isle(radius, depth, { top, side, seed, teeth, lip, dome, sides })   a floating island: a soft top whose edge hangs
	                               over, rock below, and hanging points. The top is at height 0
]]

type Any = any

local TAU = 2 * math.pi

return function(Shape: Any)
	local Colour = Shape.Colour

	local function limitOf(options: Any, default: number?): number
		local degrees = options.soft or default or 50
		return if degrees <= 0 then 0.99999 else math.cos(math.rad(math.min(degrees, 180)))
	end

	local function tint(options: Any): number
		return if options.colour then Colour.of(options.colour) else 0xFFFFFF
	end

	-- ─── ball ───────────────────────────────────────────────────────────────────────

	local PHI = (1 + math.sqrt(5)) / 2
	local ICO = {
		{ -1, PHI, 0 },
		{ 1, PHI, 0 },
		{ -1, -PHI, 0 },
		{ 1, -PHI, 0 },
		{ 0, -1, PHI },
		{ 0, 1, PHI },
		{ 0, -1, -PHI },
		{ 0, 1, -PHI },
		{ PHI, 0, -1 },
		{ PHI, 0, 1 },
		{ -PHI, 0, -1 },
		{ -PHI, 0, 1 },
	}
	-- stylua: ignore
	local FACES = {
		{ 1, 12, 6 }, { 1, 6, 2 }, { 1, 2, 8 }, { 1, 8, 11 }, { 1, 11, 12 },
		{ 2, 6, 10 }, { 6, 12, 5 }, { 12, 11, 3 }, { 11, 8, 7 }, { 8, 2, 9 },
		{ 4, 10, 5 }, { 4, 5, 3 }, { 4, 3, 7 }, { 4, 7, 9 }, { 4, 9, 10 },
		{ 5, 10, 6 }, { 3, 5, 12 }, { 7, 3, 11 }, { 9, 7, 8 }, { 10, 9, 2 },
	}

	-- Unit balls by detail, made once: { x, y, z, f }.
	local globes: { [number]: Any } = {}
	local function globe(detail: number): Any
		detail = math.clamp(math.floor(detail), 1, 24)
		local known = globes[detail]
		if known then
			return known
		end
		local x, y, z, f = {}, {}, {}, {}
		local seen = {}
		local function vertex(a: number, b: number, c: number): number
			local size = math.sqrt(a * a + b * b + c * c)
			a, b, c = a / size, b / size, c / size
			local key = math.floor(a * 8191 + 8192.5) * 268435456
				+ math.floor(b * 8191 + 8192.5) * 16384
				+ math.floor(c * 8191 + 8192.5)
			local index = seen[key]
			if not index then
				index = #x + 1
				seen[key] = index
				x[index], y[index], z[index] = a, b, c
			end
			return index
		end
		for _, face in FACES do
			local a, b, c = ICO[face[1]], ICO[face[2]], ICO[face[3]]
			local rows = {}
			for i = 0, detail do
				rows[i] = {}
				for j = 0, detail - i do
					local p, q = i / detail, j / detail
					local r = 1 - p - q
					rows[i][j] = vertex(
						a[1] * r + b[1] * p + c[1] * q,
						a[2] * r + b[2] * p + c[2] * q,
						a[3] * r + b[3] * p + c[3] * q
					)
				end
			end
			for i = 0, detail - 1 do
				for j = 0, detail - i - 1 do
					local n = #f
					f[n + 1], f[n + 2], f[n + 3] = rows[i][j], rows[i + 1][j], rows[i][j + 1]
					if j < detail - i - 1 then
						f[n + 4], f[n + 5], f[n + 6] = rows[i + 1][j], rows[i + 1][j + 1], rows[i][j + 1]
					end
				end
			end
		end
		known = { x = x, y = y, z = z, f = f }
		globes[detail] = known
		return known
	end

	-- A shape of the unit ball's triangles, its vertices not placed yet.
	local function fromGlobe(detail: number, options: Any, owner: (Any, number) -> number): (Any, Any)
		local source = globe(detail)
		local self = Shape.new()
		self.x, self.y, self.z = table.clone(source.x), table.clone(source.y), table.clone(source.z)
		self.f = table.clone(source.f)
		local count = #self.f // 3
		self.c = table.create(count * 3, tint(options))
		self.k = table.create(count, limitOf(options))
		self.g = table.create(count, 0)
		self.o = table.create(count, 0)
		local first = owner(self, 0)
		for t = 1, count do
			self.o[t] = first
		end
		return self, source
	end

	function Shape.ball(size: Any, detail: number?, square: number?): Any
		local sx, sy, sz
		if type(size) == "number" then
			sx, sy, sz = size / 2, size / 2, size / 2
		else
			sx, sy, sz = size.X / 2, size.Y / 2, size.Z / 2
		end
		local self = fromGlobe(detail or 4, {}, function(shape)
			return shape:Part("ball")
		end)
		local x, y, z = self.x, self.y, self.z
		local power = square or 2
		for n = 1, #x do
			local a, b, c = x[n], y[n], z[n]
			if power ~= 2 then
				local long = (math.abs(a) ^ power + math.abs(b) ^ power + math.abs(c) ^ power) ^ (1 / power)
				a, b, c = a / long, b / long, c / long
			end
			x[n], y[n], z[n] = a * sx, b * sy, c * sz
		end
		return self
	end

	-- ─── puff ───────────────────────────────────────────────────────────────────────

	function Shape.puff(balls: { { number } }, options: Any): Any
		options = options or {}
		local cx, cy, cz, sum = 0, 0, 0, 0
		for _, ball in balls do
			local weight = ball[4] ^ 3
			cx += ball[1] * weight
			cy += ball[2] * weight
			cz += ball[3] * weight
			sum += weight
		end
		cx, cy, cz = cx / sum, cy / sum, cz / sum
		if options.centre then
			cx, cy, cz = options.centre[1], options.centre[2], options.centre[3]
		end
		local self = fromGlobe(options.detail or 7, options, function(shape)
			local mass = {} -- several balls, one body: see Shade{ whole }
			for _ = 1, #balls do
				shape.parts[shape:Part("ball")].mass = mass
			end
			return 1
		end)
		local x, y, z = self.x, self.y, self.z
		local average = (sum / #balls) ^ (1 / 3)
		local sharp = 1 / (math.max(options.blend or 0.08, 0.005) * average)
		local count = #balls
		local bx, by, bz, inside = {}, {}, {}, {}
		for i, ball in balls do
			bx[i], by[i], bz[i] = ball[1] - cx, ball[2] - cy, ball[3] - cz
			inside[i] = ball[4] ^ 2 - bx[i] ^ 2 - by[i] ^ 2 - bz[i] ^ 2
		end
		local reach = table.create(count, 0)
		local nearest = table.create(#x, 1)
		for n = 1, #x do
			local a, b, c = x[n], y[n], z[n]
			local best, at = average * 0.15, 1
			for i = 1, count do
				local along = a * bx[i] + b * by[i] + c * bz[i]
				local room = along * along + inside[i]
				local far = if room > 0 then along + math.sqrt(room) else 0
				reach[i] = far
				if far > best then
					best, at = far, i
				end
			end
			-- A soft maximum: the skin fills the creases between the balls a little.
			local soft = 0
			for i = 1, count do
				soft += math.exp((reach[i] - best) * sharp)
			end
			best += math.log(math.max(soft, 1)) / sharp
			nearest[n] = at
			x[n], y[n], z[n] = cx + a * best, cy + b * best, cz + c * best
		end
		local f, o = self.f, self.o
		for t = 1, #o do
			o[t] = nearest[f[t * 3 - 2]]
		end
		return self
	end

	-- ─── bunch ──────────────────────────────────────────────────────────────────────

	function Shape.bunch(balls: { { any } }, options: Any): Any
		options = options or {}
		local self = Shape.new()
		local colour, crease = tint(options), limitOf(options)
		local biggest = 0
		for _, ball in balls do
			biggest = math.max(biggest, ball[4])
		end
		local flat = options.flat or 1
		for i, ball in balls do
			local r = ball[4]
			-- Small balls need fewer triangles to look as round.
			local detail = math.max(2, math.floor((options.detail or 5) * (r / biggest) ^ 0.7 + 0.5))
			local form = globe(detail)
			local part = self:Part("ball")
			local tone = if ball[5] then Colour.of(ball[5]) else colour
			local hidden = {}
			local base = #self.x
			for n = 1, #form.x do
				local a, b, c =
					ball[1] + form.x[n] * r, ball[2] + form.y[n] * r * flat, ball[3] + form.z[n] * r
				self:Vertex(a, b, c)
				for j, other in balls do
					if j ~= i then
						local far =
							math.sqrt((a - other[1]) ^ 2 + ((b - other[2]) / flat) ^ 2 + (c - other[3]) ^ 2)
						if far < other[4] * 0.92 then
							hidden[n] = true
							break
						end
					end
				end
			end
			local f = form.f
			for t = 1, #f, 3 do
				if not (hidden[f[t]] and hidden[f[t + 1]] and hidden[f[t + 2]]) then
					self:Triangle(base + f[t], base + f[t + 1], base + f[t + 2], tone, crease, part)
				end
			end
		end
		return self
	end

	-- ─── box ────────────────────────────────────────────────────────────────────────

	function Shape.box(size: Any, options: Any): Any
		options = options or {}
		local hx, hy, hz
		if type(size) == "number" then
			hx, hy, hz = size / 2, size / 2, size / 2
		else
			hx, hy, hz = size.X / 2, size.Y / 2, size.Z / 2
		end
		local round = math.min(options.round or 0, hx, hy, hz)
		local steps = if round > 0 then options.steps or 1 else 0
		local cells = math.max(options.cells or 1, if options.bulge then 3 else 1)
		local bulge = options.bulge or 0
		local self = Shape.new()
		local colour, crease = tint(options), limitOf(options)
		local owner = self:Part(if (options.puff or 0) > 0 then "ball" else "box")
		local count = steps * 2 + cells

		-- Where the grid lines of one axis lie: even over the flat middle, by angle over the round edges.
		local function line(half: number): { number }
			local list, inner = {}, half - round
			for i = 0, count do
				if i <= steps and steps > 0 then
					list[i] = -inner - round * math.tan((1 - i / steps) * math.pi / 4)
				elseif i >= steps + cells and steps > 0 then
					list[i] = inner + round * math.tan((i - steps - cells) / steps * math.pi / 4)
				else
					list[i] = -inner + 2 * inner * (i - steps) / cells
				end
			end
			return list
		end
		local lx, ly, lz = line(hx), line(hy), line(hz)
		local ix, iy, iz = hx - round, hy - round, hz - round
		local seen = {}
		local wide = count + 1
		local function vertex(i: number, j: number, k: number): number
			local key = (i * wide + j) * wide + k
			local index = seen[key]
			if index then
				return index
			end
			local px, py, pz = lx[i], ly[j], lz[k]
			if steps > 0 then
				local qx, qy, qz = math.clamp(px, -ix, ix), math.clamp(py, -iy, iy), math.clamp(pz, -iz, iz)
				local dx, dy, dz = px - qx, py - qy, pz - qz
				local long = math.sqrt(dx * dx + dy * dy + dz * dz)
				if long > 1e-9 then
					px, py, pz = qx + dx / long * round, qy + dy / long * round, qz + dz / long * round
				end
			end
			if bulge ~= 0 then
				local ax, ay, az = px / hx, py / hy, pz / hz
				ax, ay, az = ax * ax, ay * ay, az * az
				local lift = bulge * 1.0
				px *= 1 + lift / hx * (1 - ay) * (1 - az)
				py *= 1 + lift / hy * (1 - ax) * (1 - az)
				pz *= 1 + lift / hz * (1 - ax) * (1 - ay)
			end
			index = self:Vertex(px, py, pz)
			seen[key] = index
			return index
		end
		for a = 0, count - 1 do
			for b = 0, count - 1 do
				local a1, b1, m = a + 1, b + 1, count
				local function face(p: number, q: number, r: number, s: number)
					self:Quad(p, q, r, s, colour, crease, owner)
				end
				face(vertex(m, a, b), vertex(m, a1, b), vertex(m, a1, b1), vertex(m, a, b1))
				face(vertex(0, a, b), vertex(0, a, b1), vertex(0, a1, b1), vertex(0, a1, b))
				face(vertex(b, m, a), vertex(b, m, a1), vertex(b1, m, a1), vertex(b1, m, a))
				face(vertex(b, 0, a), vertex(b1, 0, a), vertex(b1, 0, a1), vertex(b, 0, a1))
				face(vertex(a, b, m), vertex(a1, b, m), vertex(a1, b1, m), vertex(a, b1, m))
				face(vertex(a, b, 0), vertex(a, b1, 0), vertex(a1, b1, 0), vertex(a1, b, 0))
			end
		end
		return self
	end

	-- ─── lathe ──────────────────────────────────────────────────────────────────────

	-- A soft line through the points, broken at the hard ones. Every result keeps the share of its place.
	local function soften(points: { { any } }, steps: number, width: number): { { number } }
		local n = #points
		local out = {}
		if steps <= 1 then
			for i, point in points do
				out[i] = table.clone(point)
			end
			return out :: any
		end
		local hard = width + 1
		for i = 1, n - 1 do
			local b, c = points[i], points[i + 1]
			local a = if i == 1 or b[hard] == true then b else points[i - 1]
			local d = if i == n - 1 or c[hard] == true then c else points[i + 2]
			for step = 0, steps - 1 do
				local t = step / steps
				local t2, t3 = t * t, t * t * t
				local point = {}
				for axis = 1, width do
					point[axis] = b[axis]
						+ (c[axis] - a[axis]) / 2 * t
						+ (a[axis] - 2.5 * b[axis] + 2 * c[axis] - d[axis] / 2) * t2
						+ ((d[axis] - a[axis]) / 2 + 1.5 * (b[axis] - c[axis])) * t3
				end
				table.insert(out, point)
			end
		end
		table.insert(out, table.clone(points[n]))
		return out :: any
	end

	function Shape.lathe(profile: { { any } }, options: Any): Any
		options = options or {}
		local sides = options.sides or 14
		local line = soften(profile, options.smooth or 1, 2)
		local colour, crease = tint(options), limitOf(options)
		local wave, shift = options.wave, options.shift
		local self = Shape.new()
		local count = #line
		local long, biggest = { 0 }, 0
		for i = 1, count do
			biggest = math.max(biggest, line[i][1])
			if i > 1 then
				long[i] = long[i - 1]
					+ math.sqrt((line[i][1] - line[i - 1][1]) ^ 2 + (line[i][2] - line[i - 1][2]) ^ 2)
			end
		end
		local whole = math.max(long[count], 1e-9)
		local tiny = biggest * 1e-3

		-- Plain parts: one ball for something round, else up to three rods, a new one where the width jumps.
		local band = table.create(count, 0)
		local round = line[1][1] <= tiny and line[count][1] <= tiny and (options.smooth or 1) > 1
		if round then
			local ball = self:Part("ball")
			-- Something with a wide flat top is stood on: a disc over the ball keeps the ground where it is.
			local first, last = line[1][2], line[count][2]
			local top, wide = math.max(first, last), 1
			for i = 1, count do
				if line[i][1] > line[wide][1] then
					wide = i
				end
			end
			local level = -math.huge
			for i = 1, count do
				if line[i][1] > 0.85 * biggest then
					level = math.max(level, line[i][2])
				end
			end
			local disc = if top - level < 0.15 * math.abs(first - last) then self:Part("rod") else ball
			for i = 1, count do
				local above = if first > last then i <= wide else i > wide
				band[i] = if above then disc else ball
			end
		else
			local part, base = self:Part("rod"), 0
			local made = 1
			for i = 2, count do
				local middle = (line[i][1] + line[i - 1][1]) / 2
				local tall = math.abs(line[i][2] - line[i - 1][2])
				if tall > biggest * 0.12 then
					if base > 0 and math.abs(middle - base) > 0.4 * math.max(base, middle) and made < 3 then
						part, made = self:Part("rod"), made + 1
						base = middle
					elseif base == 0 then
						base = middle
					end
				end
				band[i] = part
			end
		end

		local rings = {}
		for i = 1, count do
			local r, h = math.max(line[i][1], 0), line[i][2]
			local share = long[i] / whole
			local dx, dz = 0, 0
			if shift then
				dx, dz = shift(share)
				dz = dz or 0
			end
			if r <= tiny then
				rings[i] = self:Vertex(dx, h, dz)
			else
				local ring = table.create(sides, 0)
				for s = 1, sides do
					local angle = (s - 1) / sides * TAU
					local radius = if wave then r * wave(angle, share) else r
					ring[s] = self:Vertex(dx + math.cos(angle) * radius, h, dz + math.sin(angle) * radius)
				end
				rings[i] = ring
			end
		end
		local function join(from: any, to: any, owner: number)
			if type(from) == "number" and type(to) == "number" then
				return
			end
			for s = 1, sides do
				local n = s % sides + 1
				if type(from) == "number" then
					self:Triangle(from, to[n], to[s], colour, crease, owner)
				elseif type(to) == "number" then
					self:Triangle(from[s], from[n], to, colour, crease, owner)
				else
					self:Quad(from[s], from[n], to[n], to[s], colour, crease, owner)
				end
			end
		end
		for i = 2, count do
			join(rings[i - 1], rings[i], band[i])
		end
		if not options.open then
			for _, i in { 1, count } do
				if type(rings[i]) == "table" then
					local dx, dz = 0, 0
					if shift then
						dx, dz = shift(if i == 1 then 0 else 1)
						dz = dz or 0
					end
					local middle = self:Vertex(dx, line[i][2], dz)
					if i == 1 then
						join(middle, rings[1], band[2])
					else
						join(rings[count], middle, band[count])
					end
				end
			end
			self:Outward()
		end
		return self
	end

	-- ─── tube ───────────────────────────────────────────────────────────────────────

	local function unit(a: number, b: number, c: number): (number, number, number)
		local size = math.sqrt(a * a + b * b + c * c)
		if size < 1e-9 then
			return 0, 1, 0
		end
		return a / size, b / size, c / size
	end

	function Shape.tube(points: { any }, radius: any, options: Any): Any
		options = options or {}
		local sides = options.sides or 8
		local closed = options.closed == true
		local flat = options.flat or 1
		local cap = options.cap or "round"
		local colour, crease = tint(options), limitOf(options)
		local list = {}
		for i, point in points do
			list[i] = if type(point) == "table" then point else { point.X, point.Y, point.Z }
		end
		local steps = options.smooth or (if #list > 2 then 4 else 1)
		local line
		if closed then
			-- Once around with neighbours on both sides, then the middle of it.
			local n = #list
			local around = { list[n] }
			for i = 1, n do
				table.insert(around, list[i])
			end
			table.insert(around, list[1])
			table.insert(around, list[2])
			local soft = soften(around, steps, 3)
			line = {}
			local each = math.max(steps, 1)
			for i = 1, n * each do
				line[i] = soft[each + i]
			end
		else
			line = soften(list, steps, 3)
		end
		local count = #line
		local long = { 0 }
		for i = 2, count do
			local a, b = line[i - 1], line[i]
			long[i] = long[i - 1] + math.sqrt((a[1] - b[1]) ^ 2 + (a[2] - b[2]) ^ 2 + (a[3] - b[3]) ^ 2)
		end
		local whole = long[count]
		if closed then
			local a, b = line[count], line[1]
			whole += math.sqrt((a[1] - b[1]) ^ 2 + (a[2] - b[2]) ^ 2 + (a[3] - b[3]) ^ 2)
		end
		whole = math.max(whole, 1e-9)
		local function thick(share: number): number
			if type(radius) == "number" then
				return radius
			elseif type(radius) == "function" then
				return radius(share)
			end
			local place = share * (#radius - 1) + 1
			local low = math.min(math.floor(place), #radius - 1)
			return radius[low] + (radius[low + 1] - radius[low]) * (place - low)
		end

		-- Directions, and a side vector carried along without turning (or held against `up`).
		local tx, ty, tz = {}, {}, {}
		for i = 1, count do
			local a = line[if closed then (i - 2) % count + 1 else math.max(i - 1, 1)]
			local b = line[if closed then i % count + 1 else math.min(i + 1, count)]
			tx[i], ty[i], tz[i] = unit(b[1] - a[1], b[2] - a[2], b[3] - a[3])
		end
		local sx, sy, sz = {}, {}, {}
		local up = options.up
		local ux, uy, uz = 0, 1, 0
		if up then
			ux, uy, uz = up.X, up.Y, up.Z
		elseif math.abs(ty[1]) > 0.9 then
			ux, uy, uz = 0, 0, 1
		end
		for i = 1, count do
			local px, py, pz = ux, uy, uz
			if i > 1 and not up then
				-- The last side, laid flat again.
				local d = sx[i - 1] * tx[i] + sy[i - 1] * ty[i] + sz[i - 1] * tz[i]
				sx[i], sy[i], sz[i] =
					unit(sx[i - 1] - tx[i] * d, sy[i - 1] - ty[i] * d, sz[i - 1] - tz[i] * d)
			else
				sx[i], sy[i], sz[i] =
					unit(ty[i] * pz - tz[i] * py, tz[i] * px - tx[i] * pz, tx[i] * py - ty[i] * px)
			end
		end
		local twist = 0
		if closed and not up then
			-- What is left over after one round is spread over all of it.
			local d = sx[count] * tx[1] + sy[count] * ty[1] + sz[count] * tz[1]
			local ax, ay, az = unit(sx[count] - tx[1] * d, sy[count] - ty[1] * d, sz[count] - tz[1] * d)
			local bx, by, bz =
				ty[1] * sz[1] - tz[1] * sy[1], tz[1] * sx[1] - tx[1] * sz[1], tx[1] * sy[1] - ty[1] * sx[1]
			twist = -math.atan2(ax * bx + ay * by + az * bz, ax * sx[1] + ay * sy[1] + az * sz[1])
		end

		local self = Shape.new()
		-- Plain parts: a new rod about every 50 degrees of bend, at most `parts`.
		local bend = 0
		for i = 2, count do
			bend += math.acos(math.clamp(tx[i] * tx[i - 1] + ty[i] * ty[i - 1] + tz[i] * tz[i - 1], -1, 1))
		end
		local spans = math.clamp(math.ceil(math.deg(bend) / 55), if closed then 6 else 1, options.parts or 8)
		local owner = {}
		for s = 1, spans do
			local a = line[math.floor((s - 1) / spans * (count - 1)) + 1]
			local b = line[if closed and s == spans then 1 else math.floor(s / spans * (count - 1)) + 1]
			local yx, yy, yz = unit(b[1] - a[1], b[2] - a[2], b[3] - a[3])
			local i = math.clamp(math.floor((s - 0.5) / spans * count) + 1, 1, count)
			local d = sx[i] * yx + sy[i] * yy + sz[i] * yz
			local xx, xy, xz = unit(sx[i] - yx * d, sy[i] - yy * d, sz[i] - yz * d)
			local zx, zy, zz = xy * yz - xz * yy, xz * yx - xx * yz, xx * yy - xy * yx
			owner[s] = self:Part("rod", { xx, yx, zx, xy, yy, zy, xz, yz, zz })
		end

		local rings = {}
		local function ring(i: number, along: number, r: number): { number }
			local p = line[i]
			local ax, ay, az = sx[i], sy[i], sz[i]
			local bx, by, bz = ty[i] * az - tz[i] * ay, tz[i] * ax - tx[i] * az, tx[i] * ay - ty[i] * ax
			local turn = twist * (i - 1) / count
			local list2 = table.create(sides, 0)
			for s = 1, sides do
				local angle = (s - 1) / sides * TAU + turn
				local a, b = math.cos(angle) * r, math.sin(angle) * r * flat
				list2[s] = self:Vertex(
					p[1] + ax * a + bx * b + tx[i] * along,
					p[2] + ay * a + by * b + ty[i] * along,
					p[3] + az * a + bz * b + tz[i] * along
				)
			end
			return list2
		end
		local function join(from: { number }, to: { number }, part: number)
			for s = 1, sides do
				local n = s % sides + 1
				self:Quad(from[s], from[n], to[n], to[s], colour, crease, part)
			end
		end
		local function tip(i: number, along: number, of: { number }, last: boolean, part: number)
			local p = line[i]
			local at = self:Vertex(p[1] + tx[i] * along, p[2] + ty[i] * along, p[3] + tz[i] * along)
			for s = 1, sides do
				local n = s % sides + 1
				if last then
					self:Triangle(of[s], of[n], at, colour, crease, part)
				else
					self:Triangle(of[n], of[s], at, colour, crease, part)
				end
			end
		end
		for i = 1, count do
			rings[i] = ring(i, 0, math.max(thick(long[i] / whole), 1e-3))
		end
		for i = 2, count do
			join(
				rings[i - 1],
				rings[i],
				owner[math.clamp(math.ceil((i - 1) / (count - 1) * spans), 1, spans)]
			)
		end
		if closed then
			join(rings[count], rings[1], owner[spans])
		elseif not options.open then
			for _, last in { false, true } do
				local i = if last then count else 1
				local sign = if last then 1 else -1
				local part = owner[if last then spans else 1]
				local r = math.max(thick(if last then 1 else 0), 1e-3)
				local outer = rings[i]
				if cap == "round" and r > 1e-2 then
					local high = r * math.min(1, flat * 1.6)
					local inner = ring(i, sign * high * 0.6, r * 0.8)
					if last then
						join(outer, inner, part)
					else
						join(inner, outer, part)
					end
					tip(i, sign * high, inner, last, part)
				elseif cap == "point" then
					tip(i, sign * r * 2, outer, last, part)
				else
					tip(i, 0, outer, last, part)
				end
			end
		end
		return self
	end

	-- ─── slab ───────────────────────────────────────────────────────────────────────

	local function area(line: { { number } }): number
		local sum = 0
		for i = 1, #line do
			local a, b = line[i], line[i % #line + 1]
			sum += a[1] * b[2] - b[1] * a[2]
		end
		return sum / 2
	end

	-- The outline moved inwards by d, corners kept in place against each other.
	local function inset(line: { { number } }, d: number): { { number } }
		local out, n = {}, #line
		for i = 1, n do
			local a, b, c = line[(i - 2) % n + 1], line[i], line[i % n + 1]
			local ux, uy = b[1] - a[1], b[2] - a[2]
			local vx, vy = c[1] - b[1], c[2] - b[2]
			local ul, vl =
				math.max(math.sqrt(ux * ux + uy * uy), 1e-9), math.max(math.sqrt(vx * vx + vy * vy), 1e-9)
			local px, py = -uy / ul, ux / ul
			local qx, qy = -vy / vl, vx / vl
			local mx, my = px + qx, py + qy
			local scale = 2 / math.max(mx * mx + my * my, 0.5)
			out[i] = { b[1] + mx * scale * d, b[2] + my * scale * d }
		end
		return out
	end

	-- Cuts ears off until nothing is left. Fine for the few dozen points an outline has.
	local function ears(line: { { number } }): { number }
		local left, out = {}, {}
		for i = 1, #line do
			left[i] = i
		end
		local guard = 0
		while #left > 3 and guard < 4000 do
			local cut, best = nil, -1
			local n = #left
			for i = 1, n do
				guard += 1
				local a, b, c = line[left[(i - 2) % n + 1]], line[left[i]], line[left[i % n + 1]]
				local cross = (b[1] - a[1]) * (c[2] - a[2]) - (b[2] - a[2]) * (c[1] - a[1])
				if cross <= 1e-9 then
					continue
				end
				local free = true
				for j = 1, n do
					local p = line[left[j]]
					if p ~= a and p ~= b and p ~= c then
						local d1 = (b[1] - a[1]) * (p[2] - a[2]) - (b[2] - a[2]) * (p[1] - a[1])
						local d2 = (c[1] - b[1]) * (p[2] - b[2]) - (c[2] - b[2]) * (p[1] - b[1])
						local d3 = (a[1] - c[1]) * (p[2] - c[2]) - (a[2] - c[2]) * (p[1] - c[1])
						if d1 >= 0 and d2 >= 0 and d3 >= 0 then
							free = false
							break
						end
					end
				end
				if free then
					-- The roundest ear first, so no splinters are left for the end.
					local side = (c[1] - a[1]) ^ 2 + (c[2] - a[2]) ^ 2
					local quality = cross / (side + 1e-9)
					if quality > best then
						cut, best = i, quality
					end
				end
			end
			if not cut then
				break
			end
			local i, size = cut :: number, #left
			table.insert(out, left[(i - 2) % size + 1])
			table.insert(out, left[i])
			table.insert(out, left[i % size + 1])
			table.remove(left, i)
		end
		if #left == 3 then
			table.insert(out, left[1])
			table.insert(out, left[2])
			table.insert(out, left[3])
		end
		return out
	end

	function Shape.slab(outline: { { number } }, thick: number, options: Any): Any
		options = options or {}
		local line = outline
		if area(line) < 0 then
			line = {}
			for i = #outline, 1, -1 do
				table.insert(line, outline[i])
			end
		end
		local n, half = #line, thick / 2
		local colour, crease = tint(options), limitOf(options)
		local self = Shape.new()
		local owner = self:Part(if (options.puff or 0) > 0 then "ball" else "box")
		local puff = options.puff or 0
		local round = math.min(options.round or 0, half)
		local steps = if round > 0 then options.steps or 2 else 0

		-- Rings from the rim to the middle of one face: { points, height }.
		local rings = {}
		if puff > 0 then
			local cx, cy = 0, 0
			if options.centre then
				cx, cy = options.centre[1], options.centre[2]
			else
				for _, point in line do
					cx += point[1] / n
					cy += point[2] / n
				end
			end
			local many = options.rings or 4
			for ring = 0, many do
				local t = ring / many
				local points = {}
				local size = 1 - t
				for i, point in line do
					points[i] = { cx + (point[1] - cx) * size, cy + (point[2] - cy) * size }
				end
				-- Steep at the seam, flat in the middle: a pillow.
				table.insert(rings, { points, half + puff * (1 - (1 - t) ^ 2.6) ^ 0.62 })
			end
		else
			for step = 0, steps do
				local angle = if steps > 0 then step / steps * math.pi / 2 else 0
				local points = if step == 0 then line else inset(line, round * (1 - math.cos(angle)))
				table.insert(rings, { points, half - round + round * math.sin(angle) })
			end
		end
		local function place(points: { { number } }, h: number): { number }
			local ids = {}
			for i, point in points do
				ids[i] = self:Vertex(point[1], point[2], h)
			end
			return ids
		end
		local front, back = {}, {}
		for r, ring in rings do
			if puff > 0 and r == #rings then
				local point = ring[1][1]
				front[r] = self:Vertex(point[1], point[2], ring[2])
				back[r] = self:Vertex(point[1], point[2], -ring[2])
			else
				front[r] = place(ring[1], ring[2])
				back[r] = if r == 1 and ring[2] < 1e-6 then front[r] else place(ring[1], -ring[2])
			end
		end
		if front[1] ~= back[1] then
			for i = 1, n do
				local j = i % n + 1
				self:Quad(back[1][i], back[1][j], front[1][j], front[1][i], colour, crease, owner)
			end
		end
		for r = 2, #rings do
			local a, b, c, d = front[r - 1], front[r], back[r - 1], back[r]
			for i = 1, n do
				local j = i % n + 1
				if type(b) == "number" then
					self:Triangle(a[i], a[j], b, colour, crease, owner)
					self:Triangle(c[j], c[i], d, colour, crease, owner)
				else
					self:Quad(a[i], a[j], b[j], b[i], colour, crease, owner)
					self:Quad(c[j], c[i], d[i], d[j], colour, crease, owner)
				end
			end
		end
		if puff <= 0 then
			local last = #rings
			local list = ears(rings[last][1])
			for i = 1, #list, 3 do
				self:Triangle(
					front[last][list[i]],
					front[last][list[i + 1]],
					front[last][list[i + 2]],
					colour,
					crease,
					owner
				)
				self:Triangle(
					back[last][list[i + 1]],
					back[last][list[i]],
					back[last][list[i + 2]],
					colour,
					crease,
					owner
				)
			end
		end
		return self
	end

	-- ─── sheet ──────────────────────────────────────────────────────────────────────

	function Shape.sheet(width: number, depth: number, options: Any): Any
		options = options or {}
		local a, b = 6, 6
		if options.cells then
			a, b = options.cells[1], options.cells[2]
		end
		local at = options.at
		local height = options.height
		local colour, crease = tint(options), limitOf(options)
		local self = Shape.new()
		local owner = self:Part(if (options.puff or 0) > 0 then "ball" else "box")
		local rows = {}
		for i = 0, a do
			rows[i] = {}
			for j = 0, b do
				local u, v = i / a, j / b
				if at then
					rows[i][j] = self:Vertex(at(u, v))
				else
					rows[i][j] =
						self:Vertex((u - 0.5) * width, if height then height(u, v) else 0, (v - 0.5) * depth)
				end
			end
		end
		for i = 0, a - 1 do
			for j = 0, b - 1 do
				self:Quad(
					rows[i][j],
					rows[i][j + 1],
					rows[i + 1][j + 1],
					rows[i + 1][j],
					colour,
					crease,
					owner
				)
			end
		end
		local thick = options.thick
		if thick then
			-- A second skin below, and a wall around the rim.
			local nx, ny, nz = self:Smooth()
			local x, y, z = self.x, self.y, self.z
			local count, faces = #x, #self.f
			for n = 1, count do
				self:Vertex(x[n] - nx[n] * thick, y[n] - ny[n] * thick, z[n] - nz[n] * thick)
			end
			local f = self.f
			for i = 1, faces, 3 do
				self:Triangle(f[i] + count, f[i + 2] + count, f[i + 1] + count, colour, crease, owner)
			end
			local rim = {}
			for i = 0, a - 1 do
				table.insert(rim, rows[i][0])
			end
			for j = 0, b - 1 do
				table.insert(rim, rows[a][j])
			end
			for i = a, 1, -1 do
				table.insert(rim, rows[i][b])
			end
			for j = b, 1, -1 do
				table.insert(rim, rows[0][j])
			end
			for i = 1, #rim do
				local p, q = rim[i], rim[i % #rim + 1]
				self:Quad(p, q, q + count, p + count, colour, crease, owner)
			end
			self:Touch()
		end
		return self
	end

	-- ─── isle ───────────────────────────────────────────────────────────────────────

	function Shape.isle(radius: number, depth: number, options: Any): Any
		options = options or {}
		local seed = (options.seed or 1) * 3.17
		local sides = options.sides or 34
		local lip = options.lip or radius * 0.2
		local dome = options.dome or radius * 0.07
		local top = Colour.of(options.top or 0x74DB4C)
		local side = Colour.of(options.side or 0xB98357)
		local crease = limitOf(options, 60)
		local self = Shape.new()
		local crown, stone = self:Part("rod"), self:Part("ball")

		local rim, hang = {}, {}
		for s = 1, sides do
			local angle = (s - 1) / sides * TAU
			local cx, cz = math.cos(angle), math.sin(angle)
			rim[s] = radius * (0.95 + 0.16 * math.noise(cx * 1.1 + seed, cz * 1.1, 0.37))
			-- The edge hangs over in tongues of different length, never in an even row.
			local tongue = math.abs(math.sin(angle * 3.5 + seed + 0.8 * math.sin(angle * 2 + seed))) ^ 0.8
			hang[s] = lip * (0.45 + 0.7 * tongue + 0.5 * math.noise(cx * 1.6, cz * 1.6, seed))
		end
		local function ring(size: number, h: (number) -> number): { number }
			local ids = {}
			for s = 1, sides do
				local angle = (s - 1) / sides * TAU
				ids[s] = self:Vertex(math.cos(angle) * rim[s] * size, h(s), math.sin(angle) * rim[s] * size)
			end
			return ids
		end
		local function bump(size: number): (number) -> number
			return function(s)
				local angle = (s - 1) / sides * TAU
				local r = size * 1.6
				return dome
					* (1 - size * size)
					* (1 + math.noise(math.cos(angle) * r, math.sin(angle) * r, seed + 4))
			end
		end
		local function join(from: any, to: any, colour: number, part: number)
			for s = 1, sides do
				local n = s % sides + 1
				if type(from) == "number" then
					self:Triangle(from, to[n], to[s], colour, crease, part)
				elseif type(to) == "number" then
					self:Triangle(from[s], from[n], to, colour, crease, part)
				else
					self:Quad(from[s], from[n], to[n], to[s], colour, crease, part)
				end
			end
		end
		local rings: { any } = { self:Vertex(0, dome, 0) }
		for _, size in { 0.28, 0.53, 0.76 } do
			table.insert(rings, ring(size, bump(size)))
		end
		table.insert(
			rings,
			ring(0.94, function()
				return 0
			end)
		)
		table.insert(
			rings,
			ring(1.03, function(s)
				return -hang[s] * 0.35
			end)
		)
		table.insert(
			rings,
			ring(1.035, function(s)
				return -hang[s] * 0.75
			end)
		)
		table.insert(
			rings,
			ring(0.95, function(s)
				return -hang[s]
			end)
		)
		for i = 2, #rings do
			join(rings[i], rings[i - 1], top, crown)
		end
		-- Below: rock in rounded steps, each hanging over the next, down to an off-centre foot.
		local under = rings[#rings]
		local offX, offZ = math.cos(seed) * radius * 0.14, math.sin(seed) * radius * 0.14
		local steps = {
			{ 0.8, 0.06, 0 },
			{ 0.86, 0.18, 0 },
			{ 0.79, 0.31, 0 },
			{ 0.64, 0.36, 0 },
			{ 0.67, 0.49, 1 },
			{ 0.57, 0.62, 1 },
			{ 0.39, 0.66, 1 },
			{ 0.41, 0.79, 2 },
			{ 0.3, 0.92, 2 },
			{ 0.12, 0.99, 2 },
		}
		for _, step in steps do
			local ids = {}
			for s = 1, sides do
				local angle = (s - 1) / sides * TAU
				local cx, cz = math.cos(angle), math.sin(angle)
				-- Each step has its own outline and its own slant.
				local rough = 1 + 0.42 * math.noise(cx * 1.3 + seed, cz * 1.3, step[3] * 2.3 + 0.4)
				local down = depth
					* step[2]
					* (1 + 0.32 * math.noise(cx * 0.8, cz * 0.8 + seed, step[3] * 1.9))
				local size = (0.75 * rim[s] + 0.25 * radius) * step[1] * rough
				local lean = step[2]
				ids[s] = self:Vertex(cx * size + offX * lean, -lip * 0.45 - down, cz * size + offZ * lean)
			end
			-- Paler from step to step: whoever climbs looks at them from below.
			join(ids, under, Colour.strong(side, 0.12 * step[3]), stone)
			under = ids
		end
		local foot = self:Vertex(offX * 1.05, -lip * 0.45 - depth * 1.02, offZ * 1.05)
		join(foot, under, Colour.strong(side, 0.24), stone)
		self:Outward()

		-- Hanging points, big and small, around the foot.
		local teeth = options.teeth or 4
		for i = 1, teeth do
			local angle = i / teeth * TAU + seed + math.noise(i * 1.3, seed) * 1.5
			local outer = i % 2 == 0
			local far = radius * (if outer then 0.72 else 0.5)
			local size = radius * (0.1 + 0.045 * (i % 3))
			local long = depth * (0.34 + 0.13 * ((i * 2) % 3))
			local tooth = Shape.lathe({
				{ size * 0.7, 0 },
				{ size, -long * 0.25 },
				{ size * 0.74, -long * 0.6 },
				{ size * 0.3, -long * 0.9 },
				{ 0, -long },
			}, { sides = 9, smooth = 2, colour = side, soft = options.soft or 60 }):Minor()
			local start = -lip * 0.45 - depth * (if outer then 0.2 else 0.5)
			self:Add(tooth, math.cos(angle) * far + offX * 0.4, start, math.sin(angle) * far + offZ * 0.4)
		end
		return self
	end
end
