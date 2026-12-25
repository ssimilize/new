--!native
--!optimize 2
--[[
	Surface: methods that work on the skin of a shape.

	A field is a function (x, y, z, nx, ny, nz) -> number that says where on the skin a point is: above 0 inside,
	below 0 outside. The line between the two is what these methods cut along: crisp, however few triangles.

	  Split(field, inside, outside)  cuts the triangles along the line; inside and outside are colours, functions like
	                                 those of Paint, or nil. Tones, stripes, snow caps, patterns
	  Fine(longest, where)           halves every edge that is longer: flat places need vertices before Lumps, Dents, Split
	                                 and Shade can do anything there
	  Round({ turn, close, most, where })   splits only edges along which the skin turns by more than `turn` degrees (16) and
	                                 that lie more than `close` studs beside the curve, the worst first, until the shape has
	                                 `most` triangles; the new points go onto the curve. A post of 8 sides becomes truly
	                                 round. Walls bulge by up to 4 % of their radius: before doors, windows and eyes are set on
	  Raise(field, height, { colour, side })   what is inside stands out by `height` with a straight edge (negative:
	                                 a groove): patches, panels, strokes, window frames
	  Trace(field)                   the line itself: { { closed, points = { { x, y, z, nx, ny, nz } } } }, for tubes,
	                                 stitches and lamps along it
	  Front(x, y) -> z, nx, ny, nz   the skin that faces the viewer there; Top(x, z) -> y, ...  what one stands on.
	                                 nil beside the shape. An ink line (Hull) does not count. For doors, windows, faces, flowers
	  Near(x, y, z) -> x, y, z, nx, ny, nz       the nearest point of the skin and its normal
	  Shape.along(loop, spacing)     even steps along such a line: { x, y, z, nx, ny, nz, tx, ty, tz }
	  Spots(count, seed, { apart, where })     places spread over the skin: { x, y, z, nx, ny, nz, colour }
	  Scatter(other, count, seed, { where, size = { low, high }, up, sink, apart, turn })   copies of another shape standing on
	                                 the skin (its y along the normal; up = 1 keeps them upright)
	  Strip(from, direction, length, width, { height, cells, ragged, colour, seed })   a flat ribbon that lies on the skin
	                                 and follows it: brush strokes, ink lines, straps. Gives a new shape
	  Hull(thickness, colour, { uneven, below, treads })   the ink line: the same skin inside out, a little larger.
	                                 treads = 0.6: no line where the skin looks up more than that (one walks there, and a small eye
	                                 would get under it)
]]

type Any = any
type Field = (number, number, number, number, number, number, number) -> number

return function(Shape: Any)
	local Colour = Shape.Colour
	local floor = math.floor

	local function blend(a: number, b: number, t: number): number
		if a == b then
			return a
		end
		local r, g, l = a // 65536, a // 256 % 256, a % 256
		return floor(r + (b // 65536 - r) * t + 0.5) * 65536
			+ floor(g + (b // 256 % 256 - g) * t + 0.5) * 256
			+ floor(l + (b % 256 - l) * t + 0.5)
	end

	local BIG = 1048576 -- more vertices than any shape has: a * BIG + b names an edge

	-- The value of the field at every corner.
	local function values(self: Any, field: Field): { number }
		local corners = self:Corners()
		local x, y, z = self.x, self.y, self.z
		local of, nx, ny, nz = corners.v, corners.x, corners.y, corners.z
		local each = table.create(#of, 0)
		for m = 1, #of do
			local n = of[m]
			each[m] = field(x[n], y[n], z[n], nx[m], ny[m], nz[m], m)
		end
		-- A line that passes very close to a vertex goes through it: no splinters.
		local id, f = corners.id, self.f
		local snap = {}
		for i = 1, #f, 3 do
			for e = 0, 2 do
				local p, q = id[i + e], id[i + (e + 1) % 3]
				local a, b = each[p], each[q]
				if a * b < 0 then
					local t = a / (a - b)
					if t < 0.07 then
						snap[p] = true
					elseif t > 0.93 then
						snap[q] = true
					end
				end
			end
		end
		for m in snap do
			each[m] = 0
		end
		local out = table.create(#f, 0)
		for i = 1, #f do
			out[i] = each[id[i]]
		end
		return out
	end

	-- Puts the new vertices on the edges and makes new triangles between them. Returns per new triangle whether it
	-- is inside.
	local function weave(
		self: Any,
		cuts: { [number]: number },
		shares: { [number]: number },
		value: { number }
	): { boolean }
		local f, c, k, g, o = self.f, self.c, self.k, self.g, self.o
		local x, y, z = self.x, self.y, self.z
		local count = #f
		local nf, nc, nk, ng, no = {}, {}, {}, {}, {}
		local side = {}
		local made = 0
		local t = 0
		local function put(a: number, b: number, d: number, ca: number, cb: number, cd: number, sum: number)
			local n = made * 3
			made += 1
			nf[n + 1], nf[n + 2], nf[n + 3] = a, b, d
			nc[n + 1], nc[n + 2], nc[n + 3] = ca, cb, cd
			nk[made], ng[made], no[made] = k[t], g[t], o[t]
			side[made] = sum > 0
		end
		local ids, tints, vals, isCut = {}, {}, {}, {}
		for i = 1, count, 3 do
			t += 1
			-- The corners of the triangle with the cut points between them.
			local n, first = 0, 0
			for e = 0, 2 do
				local p, q = i + e, i + (e + 1) % 3
				local a, b = f[p], f[q]
				n += 1
				ids[n], tints[n], vals[n], isCut[n] = a, c[p], value[p], false
				local key = if a < b then a * BIG + b else b * BIG + a
				local cut = cuts[key]
				if cut then
					local share = shares[key]
					if a > b then
						share = 1 - share
					end
					n += 1
					ids[n], tints[n], isCut[n] = cut, blend(c[p], c[q], share), true
					vals[n] = if value[p] * value[q] < 0 then 0 else value[p] + (value[q] - value[p]) * share
					first = if first == 0 then n else first
				end
			end
			if n == 3 then
				put(ids[1], ids[2], ids[3], tints[1], tints[2], tints[3], vals[1] + vals[2] + vals[3])
				continue
			end
			if n == 6 then
				put(ids[1], ids[2], ids[6], tints[1], tints[2], tints[6], vals[1] + vals[2] + vals[6])
				put(ids[3], ids[4], ids[2], tints[3], tints[4], tints[2], vals[3] + vals[4] + vals[2])
				put(ids[5], ids[6], ids[4], tints[5], tints[6], tints[4], vals[5] + vals[6] + vals[4])
				put(ids[2], ids[4], ids[6], tints[2], tints[4], tints[6], vals[2] + vals[4] + vals[6])
				continue
			end
			if n == 4 then
				-- One cut, at `first`; the corner across is two further on.
				local a, m = first, (first + 1) % 4 + 1
				local p, q = first % 4 + 1, (first + 2) % 4 + 1
				put(ids[a], ids[p], ids[m], tints[a], tints[p], tints[m], vals[a] + vals[p] + vals[m])
				put(ids[a], ids[m], ids[q], tints[a], tints[m], tints[q], vals[a] + vals[m] + vals[q])
				continue
			end
			-- Two cuts: the corner between them, then the rest along its shorter diagonal.
			local corner = 1
			while isCut[corner] or not isCut[(corner - 2) % 5 + 1] or not isCut[corner % 5 + 1] do
				corner += 1
			end
			local p, q = (corner - 2) % 5 + 1, corner % 5 + 1
			local r = q % 5 + 1
			local s = r % 5 + 1
			put(
				ids[p],
				ids[corner],
				ids[q],
				tints[p],
				tints[corner],
				tints[q],
				vals[p] + vals[corner] + vals[q]
			)
			local a, b, d, e = ids[p], ids[q], ids[r], ids[s]
			local one = (x[a] - x[d]) ^ 2 + (y[a] - y[d]) ^ 2 + (z[a] - z[d]) ^ 2
			local two = (x[b] - x[e]) ^ 2 + (y[b] - y[e]) ^ 2 + (z[b] - z[e]) ^ 2
			if one <= two then
				put(a, b, d, tints[p], tints[q], tints[r], vals[p] + vals[q] + vals[r])
				put(a, d, e, tints[p], tints[r], tints[s], vals[p] + vals[r] + vals[s])
			else
				put(a, b, e, tints[p], tints[q], tints[s], vals[p] + vals[q] + vals[s])
				put(b, d, e, tints[q], tints[r], tints[s], vals[q] + vals[r] + vals[s])
			end
		end
		self.f, self.c, self.k, self.g, self.o = nf, nc, nk, ng, no
		self:Touch()
		return side
	end

	-- Cuts every triangle along the line where the field is 0.
	local function split(self: Any, field: Field): { boolean }
		local value = values(self, field)
		local f = self.f
		local x, y, z = self.x, self.y, self.z
		local cuts = {} -- [edge] = the vertex put on it
		local shares = {} -- [edge] = how far from its lower vertex
		for i = 1, #f, 3 do
			for e = 0, 2 do
				local p, q = i + e, i + (e + 1) % 3
				local va, vb = value[p], value[q]
				if va * vb < 0 then
					local a, b = f[p], f[q]
					local t = va / (va - vb)
					if a > b then
						a, b, t = b, a, 1 - t
					end
					local key = a * BIG + b
					if not cuts[key] then
						cuts[key] = self:Vertex(
							x[a] + (x[b] - x[a]) * t,
							y[a] + (y[b] - y[a]) * t,
							z[a] + (z[b] - z[a]) * t
						)
						shares[key] = t
					end
				end
			end
		end
		return weave(self, cuts, shares, value)
	end

	function Shape.Fine(self: Any, longest: number, where: ((number, number, number) -> boolean)?): Any
		Shape.Rest()
		for _ = 1, 4 do
			local f, x, y, z = self.f, self.x, self.y, self.z
			local cuts, shares = {}, {}
			for i = 1, #f, 3 do
				for e = 0, 2 do
					local a, b = f[i + e], f[i + (e + 1) % 3]
					if a > b then
						a, b = b, a
					end
					local key = a * BIG + b
					if
						not cuts[key]
						and (x[a] - x[b]) ^ 2 + (y[a] - y[b]) ^ 2 + (z[a] - z[b]) ^ 2 > longest * longest
						and (not where or where((x[a] + x[b]) / 2, (y[a] + y[b]) / 2, (z[a] + z[b]) / 2))
					then
						cuts[key] = self:Vertex((x[a] + x[b]) / 2, (y[a] + y[b]) / 2, (z[a] + z[b]) / 2)
						shares[key] = 0.5
					end
				end
			end
			if next(cuts) == nil then
				break
			end
			weave(self, cuts, shares, table.create(#f, 0))
		end
		return self
	end

	-- The skin is taken to be the arc between the normals at both ends of an edge. Where two smooth sides meet in a sharp
	-- edge (the rim of a lid) each says how far it bends the edge, and both count.
	function Shape.Round(self: Any, options: any): Any
		Shape.Rest()
		local with = options or {}
		local limit = math.cos(math.rad(with.turn or 16))
		local close, most, where = with.close or 0, with.most or math.huge, with.where
		for _ = 1, 3 do
			local corners = self:Corners()
			local id, nx, ny, nz = corners.id, corners.x, corners.y, corners.z
			local f, x, y, z = self.f, self.x, self.y, self.z
			local bends, bent = {}, {}
			local order = {}
			for i = 1, #f, 3 do
				for e = 0, 2 do
					local p, q = i + e, i + (e + 1) % 3
					local a, b = f[p], f[q]
					if a > b then
						a, b, p, q = b, a, q, p
					end
					local m, n = id[p], id[q]
					local dx, dy, dz = x[b] - x[a], y[b] - y[a], z[b] - z[a]
					local at = (dx * nx[m] + dy * ny[m] + dz * nz[m]) / 8
					local to = (dx * nx[n] + dy * ny[n] + dz * nz[n]) / 8
					local bend = {
						nx[n] * to - nx[m] * at,
						ny[n] * to - ny[m] * at,
						nz[n] * to - nz[m] * at,
					}
					local key = a * BIG + b
					if not bends[key] then
						bends[key] = { bend }
						table.insert(order, key)
					else
						table.insert(bends[key], bend)
					end
					if nx[m] * nx[n] + ny[m] * ny[n] + nz[m] * nz[n] < limit then
						bent[key] = true
					end
				end
			end
			local wrong = {} -- { edge, how far it is beside the curve, where its new middle goes }
			for _, key in order do
				if not bent[key] then
					continue
				end
				local a, b = key // BIG, key % BIG
				local mx, my, mz = (x[a] + x[b]) / 2, (y[a] + y[b]) / 2, (z[a] + z[b]) / 2
				if where and not where(mx, my, mz) then
					continue
				end
				local one, two = bends[key][1], bends[key][2]
				local bx, by, bz = one[1], one[2], one[3]
				if two then
					bx, by, bz = bx + two[1], by + two[2], bz + two[3]
					local apart = (one[1] - two[1]) ^ 2 + (one[2] - two[2]) ^ 2 + (one[3] - two[3]) ^ 2
					if apart < 0.1 * (bx * bx + by * by + bz * bz) then
						bx, by, bz = bx / 2, by / 2, bz / 2 -- both sides mean the same bend
					end
				end
				local long = math.sqrt((x[a] - x[b]) ^ 2 + (y[a] - y[b]) ^ 2 + (z[a] - z[b]) ^ 2)
				local far = math.sqrt(bx * bx + by * by + bz * bz)
				if far >= close then
					local share = math.min(1, 0.22 * long / math.max(far, 1e-9))
					table.insert(
						wrong,
						{ key, far * share, mx + bx * share, my + by * share, mz + bz * share }
					)
				end
			end
			table.sort(wrong, function(a, b)
				if a[2] ~= b[2] then
					return a[2] > b[2]
				end
				return a[1] < b[1]
			end)
			local room = (most - #f / 3) // 2 -- every cut edge makes two triangles more
			local cuts, shares = {}, {}
			for n = 1, math.min(#wrong, math.max(0, room)) do
				local one = wrong[n]
				cuts[one[1]] = self:Vertex(one[3], one[4], one[5])
				shares[one[1]] = 0.5
			end
			if next(cuts) == nil then
				break
			end
			weave(self, cuts, shares, table.create(#f, 0))
		end
		return self
	end

	-- Colours the triangles of one side.
	local function fill(self: Any, side: { boolean }, which: boolean, what: any)
		if what == nil then
			return
		end
		local c = self.c
		if type(what) ~= "function" then
			local colour = Colour.of(what)
			for t = 1, #side do
				if side[t] == which then
					c[t * 3 - 2], c[t * 3 - 1], c[t * 3] = colour, colour, colour
				end
			end
			return
		end
		local corners = self:Corners()
		local x, y, z, f = self.x, self.y, self.z, self.f
		local id, nx, ny, nz = corners.id, corners.x, corners.y, corners.z
		for t = 1, #side do
			if side[t] == which then
				for i = t * 3 - 2, t * 3 do
					local n, m = f[i], id[i]
					c[i] = Colour.of(what(x[n], y[n], z[n], nx[m], ny[m], nz[m], c[i]))
				end
			end
		end
	end

	function Shape.Split(self: Any, field: Field, inside: any, outside: any): Any
		Shape.Rest()
		local side = split(self, field)
		fill(self, side, true, inside)
		fill(self, side, false, outside)
		return self
	end

	-- The border of the inside: from[i] -> to[i], with the inside to the left.
	local function border(self: Any, side: { boolean }): ({ number }, { number })
		local f = self.f
		local out = {}
		for t = 1, #side do
			if not side[t] then
				for e = 0, 2 do
					out[f[t * 3 - 2 + e] * BIG + f[t * 3 - 2 + (e + 1) % 3]] = true
				end
			end
		end
		local from, to = {}, {}
		for t = 1, #side do
			if side[t] then
				for e = 0, 2 do
					local a, b = f[t * 3 - 2 + e], f[t * 3 - 2 + (e + 1) % 3]
					if out[b * BIG + a] then
						table.insert(from, a)
						table.insert(to, b)
					end
				end
			end
		end
		return from, to
	end

	function Shape.Trace(self: Any, field: Field): { Any }
		Shape.Rest()
		local copy = self:Clone()
		local from, to = border(copy, split(copy, field))
		local nx, ny, nz = copy:Smooth()
		local x, y, z = copy.x, copy.y, copy.z
		local incoming = {}
		local following = {} -- [vertex] = the ones after it; two where the line crosses itself
		for i, a in from do
			incoming[to[i]] = true
			following[a] = following[a] or {}
			table.insert(following[a], to[i])
		end
		local starts = {}
		for a in following do
			table.insert(starts, a)
		end
		-- Open lines first, from their beginning; the order must not depend on the table.
		table.sort(starts, function(a, b)
			local oa, ob = incoming[a] == true, incoming[b] == true
			if oa ~= ob then
				return ob
			end
			return a < b
		end)
		local loops = {}
		for _, start in starts do
			while #following[start] > 0 do
				local points = {}
				local at = start
				repeat
					table.insert(points, { x[at], y[at], z[at], nx[at], ny[at], nz[at] })
					at = table.remove(following[at] or {}) or 0
				until at == 0 or at == start
				if #points > 1 then
					table.insert(loops, { closed = at == start, points = points })
				end
			end
		end
		return loops
	end

	function Shape.along(loop: Any, spacing: number): { { number } }
		local points = loop.points
		local count = #points
		local last = if loop.closed then count else count - 1
		local long = 0
		local parts = {}
		for i = 1, last do
			local a, b = points[i], points[i % count + 1]
			parts[i] = math.sqrt((a[1] - b[1]) ^ 2 + (a[2] - b[2]) ^ 2 + (a[3] - b[3]) ^ 2)
			long += parts[i]
		end
		local many = math.max(1, floor(long / spacing + 0.5))
		local each = long / many
		local out = {}
		local i, before = 1, 0
		for step = 0, if loop.closed then many - 1 else many do
			local goal = math.min((step + (if loop.closed then 0.5 else 0)) * each, long - 1e-6)
			while i < last and before + parts[i] < goal do
				before += parts[i]
				i += 1
			end
			local a, b = points[i], points[i % count + 1]
			local t = math.clamp((goal - before) / math.max(parts[i], 1e-9), 0, 1)
			local point = {}
			for axis = 1, 6 do
				point[axis] = a[axis] + (b[axis] - a[axis]) * t
			end
			local size = math.max(math.sqrt(point[4] ^ 2 + point[5] ^ 2 + point[6] ^ 2), 1e-9)
			point[4], point[5], point[6] = point[4] / size, point[5] / size, point[6] / size
			for axis = 1, 3 do
				point[axis + 6] = (b[axis] - a[axis]) / math.max(parts[i], 1e-9)
			end
			table.insert(out, point)
		end
		return out
	end

	function Shape.Raise(self: Any, field: Field, height: number, options: any): Any
		Shape.Rest()
		options = options or {}
		local side = split(self, field)
		fill(self, side, true, options.colour)
		local from, to = border(self, side)
		local nx, ny, nz = self:Smooth()
		local f, x, y, z = self.f, self.x, self.y, self.z
		local lifted = {}
		local edge = {}
		for i, a in from do
			edge[a], edge[to[i]] = true, true
		end
		for t = 1, #side do
			if side[t] then
				for i = t * 3 - 2, t * 3 do
					local n = f[i]
					local to = lifted[n]
					if not to then
						local px, py, pz = x[n] + nx[n] * height, y[n] + ny[n] * height, z[n] + nz[n] * height
						if edge[n] then
							to = self:Vertex(px, py, pz)
						else
							to = n
							x[n], y[n], z[n] = px, py, pz
						end
						lifted[n] = to
					end
					f[i] = to
				end
			end
		end
		local wall = Colour.of(options.side or options.colour or 0xFFFFFF)
		local crease = math.cos(math.rad(35))
		for i, a in from do
			local b = to[i]
			self:Quad(a, b, lifted[b], lifted[a], wall, crease, 0)
		end
		return self:Touch()
	end

	-- ─── Places on the skin ─────────────────────────────────────────────────────────

	-- A cheap even sequence: the same seed always gives the same places.
	local function stream(seed: number): () -> number
		local state = (seed * 7919 + 104729) % 233280
		return function()
			state = (state * 9301 + 49297) % 233280
			return state / 233280
		end
	end
	Shape.stream = stream

	function Shape.Spots(self: Any, count: number, seed: number, options: any): { { number } }
		Shape.Rest()
		options = options or {}
		local where, apart = options.where, options.apart
		local x, y, z, f = self.x, self.y, self.z, self.f
		local nx, ny, nz = self:Smooth()
		local sums, sum = {}, 0
		for i = 1, #f, 3 do
			local a, b, c = f[i], f[i + 1], f[i + 2]
			local ux, uy, uz = x[b] - x[a], y[b] - y[a], z[b] - z[a]
			local vx, vy, vz = x[c] - x[a], y[c] - y[a], z[c] - z[a]
			local ax, ay, az = uy * vz - uz * vy, uz * vx - ux * vz, ux * vy - uy * vx
			sum += math.sqrt(ax * ax + ay * ay + az * az)
			sums[#sums + 1] = sum
		end
		if #sums == 0 then
			return {}
		end
		local near = apart or 0.75 * math.sqrt(sum / 2 / math.max(count, 1))
		local random = stream(seed)
		-- Places already taken, in a grid of cells as wide as the distance to keep.
		local cells = {}
		local function key(a: number, b: number, c: number): number
			return (floor(a) + 512) * 1048576 + (floor(b) + 512) * 1024 + floor(c) + 512
		end
		local out = {}
		local tries, most = 0, count * 12
		while #out < count and tries < most do
			tries += 1
			if tries % (count * 3) == 0 then
				near *= 0.7 -- too full for that distance
				cells = {}
				for _, spot in out do
					local at = key(spot[1] / near, spot[2] / near, spot[3] / near)
					cells[at] = cells[at] or {}
					table.insert(cells[at], spot)
				end
			end
			local goal = random() * sum
			local low, high = 1, #sums
			while low < high do
				local middle = (low + high) // 2
				if sums[middle] < goal then
					low = middle + 1
				else
					high = middle
				end
			end
			local p, q = random(), random()
			if p + q > 1 then
				p, q = 1 - p, 1 - q
			end
			local r = 1 - p - q
			local a, b, c = f[low * 3 - 2], f[low * 3 - 1], f[low * 3]
			local px, py, pz =
				x[a] * r + x[b] * p + x[c] * q, y[a] * r + y[b] * p + y[c] * q, z[a] * r + z[b] * p + z[c] * q
			local ax, ay, az =
				nx[a] * r + nx[b] * p + nx[c] * q,
				ny[a] * r + ny[b] * p + ny[c] * q,
				nz[a] * r + nz[b] * p + nz[c] * q
			local size = math.max(math.sqrt(ax * ax + ay * ay + az * az), 1e-9)
			ax, ay, az = ax / size, ay / size, az / size
			if where then
				local share = where(px, py, pz, ax, ay, az)
				if share == false or (type(share) == "number" and random() > share) then
					continue
				end
			end
			local cx, cy, cz = px / near, py / near, pz / near
			local free = true
			for dx = -1, 1 do
				for dy = -1, 1 do
					for dz = -1, 1 do
						local cell = cells[key(cx + dx, cy + dy, cz + dz)]
						for _, spot in cell or {} do
							if (spot[1] - px) ^ 2 + (spot[2] - py) ^ 2 + (spot[3] - pz) ^ 2 < near * near then
								free = false
							end
						end
					end
				end
			end
			if free then
				local spot = { px, py, pz, ax, ay, az, self.c[low * 3] }
				local at = key(cx, cy, cz)
				cells[at] = cells[at] or {}
				table.insert(cells[at], spot)
				table.insert(out, spot)
			end
		end
		return out
	end

	-- The outermost skin on a line along the third axis, at (u, v) on the other two. An ink line round it (Hull) is that skin inside out:
	-- what faces away counts only where nothing faces the viewer.
	local function outermost(
		self: Any,
		U: { number },
		V: { number },
		W: { number },
		u: number,
		v: number
	): (number?, number)
		local f = self.f
		local best, at, toward = nil, 0, false
		for i = 1, #f, 3 do
			local a, b, c = f[i], f[i + 1], f[i + 2]
			local au, av, bu, bv, cu, cv = U[a] - u, V[a] - v, U[b] - u, V[b] - v, U[c] - u, V[c] - v
			local p, q, r = bu * cv - bv * cu, cu * av - cv * au, au * bv - av * bu
			local sum = p + q + r
			if (p >= 0 and q >= 0 and r >= 0 or p <= 0 and q <= 0 and r <= 0) and math.abs(sum) > 1e-12 then
				local w = (W[a] * p + W[b] * q + W[c] * r) / sum
				local faces = sum > 0
				if best == nil or (if faces == toward then w > best else faces) then
					best, at, toward = w, i, faces
				end
			end
		end
		return best, at
	end
	local function leaning(self: Any, i: number): (number, number, number)
		local f = self.f
		local nx, ny, nz = self:Smooth()
		local a, b, c =
			nx[f[i]] + nx[f[i + 1]] + nx[f[i + 2]],
			ny[f[i]] + ny[f[i + 1]] + ny[f[i + 2]],
			nz[f[i]] + nz[f[i + 1]] + nz[f[i + 2]]
		local size = math.max(math.sqrt(a * a + b * b + c * c), 1e-9)
		return a / size, b / size, c / size
	end

	function Shape.Front(self: Any, x: number, y: number): (number?, number?, number?, number?)
		local z, at = outermost(self, self.x, self.y, self.z, x, y)
		if z then
			return z, leaning(self, at)
		end
		return nil
	end

	function Shape.Top(self: Any, x: number, z: number): (number?, number?, number?, number?)
		local y, at = outermost(self, self.z, self.x, self.y, z, x)
		if y then
			return y, leaning(self, at)
		end
		return nil
	end

	function Shape.Scatter(self: Any, other: any, count: number, seed: number?, options: any): Any
		Shape.Rest()
		if type(options) == "function" then
			options = { where = options }
		end
		options = options or {}
		local spots = self:Spots(count, seed or 1, options)
		local random = stream((seed or 1) * 31 + 5)
		local low, high = 0.8, 1.2
		if options.size then
			low, high = options.size[1], options.size[2]
		end
		local up, sink, turn = options.up or 0, options.sink or 0, options.turn ~= false
		local list = if other.f then { other } else other
		local pieces = {}
		for i, piece in list do
			pieces[i] = piece:Clone():Minor()
		end
		for i, spot in spots do
			local yx, yy, yz = spot[4] * (1 - up), spot[5] * (1 - up) + up, spot[6] * (1 - up)
			local size = math.max(math.sqrt(yx * yx + yy * yy + yz * yz), 1e-9)
			yx, yy, yz = yx / size, yy / size, yz / size
			-- Any side at a right angle, then a turn around y.
			local ax, ay, az = 0, 0, 1
			if math.abs(yz) > 0.9 then
				ax, az = 1, 0
			end
			local d = ax * yx + ay * yy + az * yz
			ax, ay, az = ax - yx * d, ay - yy * d, az - yz * d
			size = math.sqrt(ax * ax + ay * ay + az * az)
			ax, ay, az = ax / size, ay / size, az / size
			local bx, by, bz = ay * yz - az * yy, az * yx - ax * yz, ax * yy - ay * yx
			local angle = if turn then random() * 2 * math.pi else 0
			local c, s = math.cos(angle), math.sin(angle)
			local xx, xy, xz = ax * c + bx * s, ay * c + by * s, az * c + bz * s
			local zx, zy, zz = xy * yz - xz * yy, xz * yx - xx * yz, xx * yy - xy * yx
			self:Place(
				pieces[(i - 1) % #pieces + 1],
				low + (high - low) * random(),
				spot[1] - yx * sink,
				spot[2] - yy * sink,
				spot[3] - yz * sink,
				xx,
				yx,
				zx,
				xy,
				yy,
				zy,
				xz,
				yz,
				zz
			)
		end
		return self
	end

	-- Gives the nearest point of the skin and its normal: looked for on the triangles around the two nearest vertices.
	local function skin(
		self: Any
	): (number, number, number) -> (number, number, number, number, number, number)
		if self._skin and self._skin.of == self._smooth and self._smooth then
			return self._skin.slide
		end
		local nx, ny, nz = self:Smooth()
		local x, y, z, f = self.x, self.y, self.z, self.f
		local edge = 0
		local around: { { number } } = table.create(#x)
		for n = 1, #x do
			around[n] = {}
		end
		for i = 1, #f, 3 do
			local a, b = f[i], f[i + 1]
			edge += math.sqrt((x[a] - x[b]) ^ 2 + (y[a] - y[b]) ^ 2 + (z[a] - z[b]) ^ 2)
			for j = i, i + 2 do
				table.insert(around[f[j]], i)
			end
		end
		local cell = math.max(edge / math.max(#f / 3, 1) * 1.1, 1e-3)
		local grid = {}
		local function key(a: number, b: number, c: number): number
			return (a + 2048) * 16777216 + (b + 2048) * 4096 + c + 2048
		end
		for n = 1, #x do
			local at = key(floor(x[n] / cell), floor(y[n] / cell), floor(z[n] / cell))
			local list = grid[at]
			if list then
				table.insert(list, n)
			else
				grid[at] = { n }
			end
		end

		-- Nearest point of triangle i, as shares of its corners.
		local function onto(i: number, px: number, py: number, pz: number): (number, number, number)
			local a, b, c = f[i], f[i + 1], f[i + 2]
			local abx, aby, abz = x[b] - x[a], y[b] - y[a], z[b] - z[a]
			local acx, acy, acz = x[c] - x[a], y[c] - y[a], z[c] - z[a]
			local apx, apy, apz = px - x[a], py - y[a], pz - z[a]
			local d1, d2 = abx * apx + aby * apy + abz * apz, acx * apx + acy * apy + acz * apz
			if d1 <= 0 and d2 <= 0 then
				return 1, 0, 0
			end
			local bpx, bpy, bpz = px - x[b], py - y[b], pz - z[b]
			local d3, d4 = abx * bpx + aby * bpy + abz * bpz, acx * bpx + acy * bpy + acz * bpz
			if d3 >= 0 and d4 <= d3 then
				return 0, 1, 0
			end
			local vc = d1 * d4 - d3 * d2
			if vc <= 0 and d1 >= 0 and d3 <= 0 then
				local v = d1 / (d1 - d3)
				return 1 - v, v, 0
			end
			local cpx, cpy, cpz = px - x[c], py - y[c], pz - z[c]
			local d5, d6 = abx * cpx + aby * cpy + abz * cpz, acx * cpx + acy * cpy + acz * cpz
			if d6 >= 0 and d5 <= d6 then
				return 0, 0, 1
			end
			local vb = d5 * d2 - d1 * d6
			if vb <= 0 and d2 >= 0 and d6 <= 0 then
				local w = d2 / (d2 - d6)
				return 1 - w, 0, w
			end
			local va = d3 * d6 - d5 * d4
			if va <= 0 and d4 - d3 >= 0 and d5 - d6 >= 0 then
				local w = (d4 - d3) / (d4 - d3 + d5 - d6)
				return 0, 1 - w, w
			end
			local sum = va + vb + vc
			if sum == 0 then
				return 1, 0, 0
			end
			return va / sum, vb / sum, vc / sum
		end

		local function slide(
			px: number,
			py: number,
			pz: number
		): (number, number, number, number, number, number)
			local cx, cy, cz = floor(px / cell), floor(py / cell), floor(pz / cell)
			local one, two, near, next = 0, 0, math.huge, math.huge
			for reach = 1, 6 do
				for a = cx - reach, cx + reach do
					for b = cy - reach, cy + reach do
						for c = cz - reach, cz + reach do
							local list = grid[key(a, b, c)]
							if list then
								for _, n in list do
									local far = (px - x[n]) ^ 2 + (py - y[n]) ^ 2 + (pz - z[n]) ^ 2
									if far < near then
										one, two, near, next = n, one, far, near
									elseif far < next then
										two, next = n, far
									end
								end
							end
						end
					end
				end
				if near <= (reach * cell) ^ 2 then
					break
				end
			end
			if one == 0 then
				return px, py, pz, 0, 1, 0
			end
			local best, bx, by, bz, lx, ly, lz = math.huge, px, py, pz, 0, 1, 0
			for which = 1, if two > 0 then 2 else 1 do
				for _, i in around[if which == 1 then one else two] do
					local p, q, r = onto(i, px, py, pz)
					local a, b, c = f[i], f[i + 1], f[i + 2]
					local qx, qy, qz =
						x[a] * p + x[b] * q + x[c] * r,
						y[a] * p + y[b] * q + y[c] * r,
						z[a] * p + z[b] * q + z[c] * r
					local far = (qx - px) ^ 2 + (qy - py) ^ 2 + (qz - pz) ^ 2
					if far < best then
						best, bx, by, bz = far, qx, qy, qz
						lx, ly, lz =
							nx[a] * p + nx[b] * q + nx[c] * r,
							ny[a] * p + ny[b] * q + ny[c] * r,
							nz[a] * p + nz[b] * q + nz[c] * r
					end
				end
			end
			local size = math.max(math.sqrt(lx * lx + ly * ly + lz * lz), 1e-9)
			return bx, by, bz, lx / size, ly / size, lz / size
		end
		self._skin = { of = self._smooth, slide = slide }
		return slide
	end

	function Shape.Near(
		self: Any,
		x: number,
		y: number,
		z: number
	): (number, number, number, number, number, number)
		return skin(self)(x, y, z)
	end

	--[[
		from = { x, y, z } on the skin, direction = { x, y, z }. width = number or function(share).
		cells = { across, along }; ragged = how uneven the ends are, as a share of the width; bristles = how much the
		colour differs from streak to streak; height = how far it stands out in the middle;
		lift = how far all of it stands off.
	]]
	function Shape.Strip(
		self: Any,
		from: { number },
		direction: { number },
		length: number,
		width: any,
		options: any
	): Any
		Shape.Rest()
		options = options or {}
		local slide = skin(self)
		local across, along = 3, 5
		if options.cells then
			across, along = options.cells[1], options.cells[2]
		end
		local height, ragged = options.height or 0.1, options.ragged or 0
		local bristles, turn = options.bristles or 0, options.turn or 0
		local base = options.lift or 0
		local colour = Colour.of(options.colour or 0xFFFFFF)
		local random = stream(options.seed or 1)
		local out = Shape.new()
		local px, py, pz, nx, ny, nz = slide(from[1], from[2], from[3])
		local dx, dy, dz = direction[1], direction[2], direction[3]
		local early, late, tone = {}, {}, {}
		for a = 0, across do
			early[a], late[a] = (random() - 0.3) * ragged, (random() - 0.3) * ragged
		end
		for a = 0, across - 1 do
			tone[a] = Colour.vary(colour, random() * 2 - 1, bristles)
		end
		local rows = {}
		local step = length / along
		local wide = if type(width) == "function" then width else nil
		for i = 0, along do
			local d = dx * nx + dy * ny + dz * nz
			dx, dy, dz = dx - nx * d, dy - ny * d, dz - nz * d
			local size = math.max(math.sqrt(dx * dx + dy * dy + dz * dz), 1e-9)
			dx, dy, dz = dx / size, dy / size, dz / size
			local sx, sy, sz = ny * dz - nz * dy, nz * dx - nx * dz, nx * dy - ny * dx
			local share = i / along
			local half = (if wide then wide(share) else width) / 2
			local row = {}
			for a = 0, across do
				local v = a / across * 2 - 1
				local push = if i == 0 then -early[a] elseif i == along then late[a] else 0
				push *= half * 2
				local qx, qy, qz =
					px + sx * half * v + dx * push,
					py + sy * half * v + dy * push,
					pz + sz * half * v + dz * push
				local ax, ay, az, bx, by, bz = slide(qx, qy, qz)
				-- Highest along the middle; the rim lies just under the skin, so no gap shows.
				local rim = (1 - v * v) * (if i == 0 or i == along then 0.35 else 1)
				local lift = height * (rim * 1.05 - 0.05) + base
				row[a] = out:Vertex(ax + bx * lift, ay + by * lift, az + bz * lift)
			end
			rows[i] = row
			if turn ~= 0 then
				local c, s = math.cos(turn / along), math.sin(turn / along)
				dx, dy, dz = dx * c + sx * s, dy * c + sy * s, dz * c + sz * s
			end
			if i < along then
				px, py, pz, nx, ny, nz = slide(px + dx * step, py + dy * step, pz + dz * step)
			end
		end
		for i = 0, along - 1 do
			for a = 0, across - 1 do
				out:Quad(
					rows[i][a],
					rows[i + 1][a],
					rows[i + 1][a + 1],
					rows[i][a + 1],
					tone[a],
					Shape.SOFT,
					0
				)
			end
		end
		return out
	end

	-- ─── Ink ────────────────────────────────────────────────────────────────────────

	function Shape.Hull(self: Any, thickness: number, colour: any, options: any): Any
		Shape.Rest()
		options = options or {}
		local uneven, below, treads = options.uneven or 0.35, options.below or 0.5, options.treads
		local ink = Colour.of(colour or 0x1B1B2F)
		local x, y, z, f = self.x, self.y, self.z, self.f
		local nx, ny, nz = self:Smooth()
		local source = options.of or self
		if source ~= self then
			x, y, z, f = source.x, source.y, source.z, source.f
			nx, ny, nz = source:Smooth()
		end
		local base = #self.x
		local count = #x
		local wave = 0.45 / math.max(thickness, 0.02) * 0.12
		local px, py, pz = table.create(count, 0), table.create(count, 0), table.create(count, 0)
		for n = 1, count do
			local thick = thickness
				* (1 + uneven * 1.6 * math.noise(x[n] * wave + 0.5, y[n] * wave + 0.5, z[n] * wave))
				* (1 - below * ny[n])
				* (if treads then math.clamp((treads - ny[n]) / 0.3, 0, 1) else 1)
			px[n], py[n], pz[n] = x[n] + nx[n] * thick, y[n] + ny[n] * thick, z[n] + nz[n] * thick
		end
		local u, v, w = {}, {}, {}
		for n = 1, count do
			local index = self:Vertex(px[n], py[n], pz[n])
			u[index], v[index], w[index] = -nx[n], -ny[n], -nz[n]
		end
		if not self.u then
			self.u, self.v, self.w =
				table.create(#self.x, 0), table.create(#self.x, 0), table.create(#self.x, 0)
		end
		for index, value in u do
			self.u[index], self.v[index], self.w[index] = value, v[index], w[index]
		end
		for i = 1, #f, 3 do
			local a, b, c = f[i], f[i + 1], f[i + 2]
			if not treads or ny[a] < treads or ny[b] < treads or ny[c] < treads then
				self:Triangle(base + a, base + c, base + b, ink, -1, -1) -- owner -1: inside out on purpose
			end
		end
		return self:Touch()
	end
end
