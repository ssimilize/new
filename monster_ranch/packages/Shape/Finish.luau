--!native
--!optimize 2
--[[
	Finish: the end of a shape.

	  Fit()       the plain parts as measured: [index] = { kind, x, y, z, sx, sy, sz, r, colour, volume, area }. A part whose
	              triangles are all gone is missing. r = its axes in columns; a rod stands along its y
	  Problems()  what is wrong with the triangles: { flat, open, twice, inside }, each a count (0 = good)
	              flat    triangles without area        open    edges with one triangle only
	              twice   edges with more than two, or two that disagree      inside  bodies turned inside out
	  Finish(studs)  what an EditableMesh is filled with, moved so that the middle of its bounds is the origin; one
	              picture (Craft.Tiles) covers so many studs, default 6. What is Bare lies on a spot of it where nothing is
	              painted (Shape.STILL, in shares of the picture). Triangles without area stay out: nobody sees them.
	              { vertices, normals, colours, uvs (lists of numbers, 3 3 1 2 each), face, faceNormal, faceColour,
	                faceUv (three each per triangle), triangles, centre = { x, y, z }, size = { x, y, z } }
]]

type Any = any

return function(Shape: Any)
	function Shape.Fit(self: Any): { [number]: Any }
		if self._fit then
			return self._fit
		end
		local x, y, z, f, c, o = self.x, self.y, self.z, self.f, self.c, self.o
		local parts = self.parts
		local count = #parts
		local low, high = table.create(count * 3, math.huge), table.create(count * 3, -math.huge)
		local red, green, blue, area = {}, {}, {}, table.create(count, 0)
		for p = 1, count do
			red[p], green[p], blue[p] = 0, 0, 0
		end
		for t = 1, #o do
			local p = o[t]
			if p > 0 then
				local r = parts[p].r
				local at = p * 3 - 2
				local r1, r2, r3, r4, r5, r6, r7, r8, r9 =
					r[1], r[2], r[3], r[4], r[5], r[6], r[7], r[8], r[9]
				for i = t * 3 - 2, t * 3 do
					local n = f[i]
					local px, py, pz = x[n], y[n], z[n]
					local a = px * r1 + py * r4 + pz * r7
					local b = px * r2 + py * r5 + pz * r8
					local d = px * r3 + py * r6 + pz * r9
					if a < low[at] then
						low[at] = a
					end
					if a > high[at] then
						high[at] = a
					end
					if b < low[at + 1] then
						low[at + 1] = b
					end
					if b > high[at + 1] then
						high[at + 1] = b
					end
					if d < low[at + 2] then
						low[at + 2] = d
					end
					if d > high[at + 2] then
						high[at + 2] = d
					end
				end
				local a, b, d = f[t * 3 - 2], f[t * 3 - 1], f[t * 3]
				local ux, uy, uz = x[b] - x[a], y[b] - y[a], z[b] - z[a]
				local vx, vy, vz = x[d] - x[a], y[d] - y[a], z[d] - z[a]
				local ax, ay, az = uy * vz - uz * vy, uz * vx - ux * vz, ux * vy - uy * vx
				local weight = math.sqrt(ax * ax + ay * ay + az * az)
				local value = c[t * 3]
				red[p] += value // 65536 * weight
				green[p] += value // 256 % 256 * weight
				blue[p] += value % 256 * weight
				area[p] += weight
			end
		end
		local out = {}
		for p = 1, count do
			local at = p * 3 - 2
			if high[at] >= low[at] then
				local r = parts[p].r
				local a, b, d =
					(low[at] + high[at]) / 2,
					(low[at + 1] + high[at + 1]) / 2,
					(low[at + 2] + high[at + 2]) / 2
				local sx, sy, sz = high[at] - low[at], high[at + 1] - low[at + 1], high[at + 2] - low[at + 2]
				local w = math.max(area[p], 1e-9)
				out[p] = {
					kind = parts[p].kind,
					x = a * r[1] + b * r[2] + d * r[3],
					y = a * r[4] + b * r[5] + d * r[6],
					z = a * r[7] + b * r[8] + d * r[9],
					sx = sx,
					sy = sy,
					sz = sz,
					r = r,
					colour = Shape.Colour.rgb(red[p] / w, green[p] / w, blue[p] / w),
					volume = sx * sy * sz,
					area = area[p] / 2, -- of its triangles
				}
			end
		end
		self._fit = out
		return out
	end

	-- A line or a point, against the longest side: a small triangle is fine.
	local function thin(ux: number, uy: number, uz: number, vx: number, vy: number, vz: number): boolean
		local ax, ay, az = uy * vz - uz * vy, uz * vx - ux * vz, ux * vy - uy * vx
		local wx, wy, wz = vx - ux, vy - uy, vz - uz
		local long =
			math.max(ux * ux + uy * uy + uz * uz, vx * vx + vy * vy + vz * vz, wx * wx + wy * wy + wz * wz)
		return long < 1e-10 or math.sqrt(ax * ax + ay * ay + az * az) < long * 1e-3
	end

	local BIG = 1048576

	function Shape.Problems(self: Any): { flat: number, open: number, twice: number, inside: number }
		local x, y, z, f, o = self.x, self.y, self.z, self.f, self.o
		local flat, open, twice, inside = 0, 0, 0, 0
		local root = table.create(#x, 0)
		for n = 1, #x do
			root[n] = n
		end
		local function find(n: number): number
			while root[n] ~= n do
				root[n] = root[root[n]]
				n = root[n]
			end
			return n
		end
		local edges = {}
		for i = 1, #f, 3 do
			local a, b, c = f[i], f[i + 1], f[i + 2]
			local ux, uy, uz = x[b] - x[a], y[b] - y[a], z[b] - z[a]
			if thin(ux, uy, uz, x[c] - x[a], y[c] - y[a], z[c] - z[a]) then
				flat += 1
			end
			root[find(a)] = find(b)
			root[find(b)] = find(c)
			for e = 0, 2 do
				local key = f[i + e] * BIG + f[i + (e + 1) % 3]
				edges[key] = (edges[key] or 0) + 1
			end
		end
		local leaky = {}
		for key, count in edges do
			local a, b = key // BIG, key % BIG
			if count > 1 then
				twice += 1
			end
			if not edges[b * BIG + a] then
				open += 1
				leaky[find(a)] = true
			end
		end
		local volume, sign, skin = {}, {}, {}
		for t = 1, #o do
			local a, b, c = f[t * 3 - 2], f[t * 3 - 1], f[t * 3]
			local body = find(a)
			volume[body] = (volume[body] or 0)
				+ x[a] * (y[b] * z[c] - z[b] * y[c])
				+ y[a] * (z[b] * x[c] - x[b] * z[c])
				+ z[a] * (x[b] * y[c] - y[b] * x[c])
			sign[body] = if o[t] == -1 then -1 else 1
			skin[body] = (skin[body] or 0) + (x[a] - x[b]) ^ 2 + (y[a] - y[b]) ^ 2 + (z[a] - z[b]) ^ 2
		end
		for body, value in volume do
			-- A sheet drawn on both sides holds nothing, give or take the last digit.
			if not leaky[body] and value * sign[body] < -1e-4 * skin[body] ^ 1.5 then
				inside += 1
			end
		end
		return { flat = flat, open = open, twice = twice, inside = inside }
	end

	Shape.STILL = 8 / 256
	local GRAIN = 3 / 256 -- so much of the picture lies on all bare things together: next to nothing, but not a point

	function Shape.Finish(self: Any, studs: number?): Any
		Shape.Rest()
		local LIGHT = 1 / (studs or 6) -- uv per stud: a material repeats every six
		local x, y, z, f, c, g, o = self.x, self.y, self.z, self.f, self.c, self.g, self.o
		local ax, ay, az, bx, by, bz = self:Bounds()
		local mx, my, mz = (ax + bx) / 2, (ay + by) / 2, (az + bz) / 2
		local corners = self:Corners()
		local id, nx, ny, nz = corners.id, corners.x, corners.y, corners.z

		-- Vertices nobody uses stay out.
		local vertices, place = {}, table.create(#x, 0)
		local normals = table.create(#nx * 3, 0)
		local calm = {}
		local face = table.create(#f, 0)
		local made = 0
		for i = 1, #f do
			local n = f[i]
			local at = place[n]
			if at == 0 then
				made += 1
				at = made
				place[n] = at
				vertices[at * 3 - 2], vertices[at * 3 - 1], vertices[at * 3] = x[n] - mx, y[n] - my, z[n] - mz
			end
			face[i] = at
			local t = (i + 2) // 3
			if g[t] > 0 then
				calm[id[i]] = g[t]
			end
		end
		for m = 1, #nx do
			local a, b, d = nx[m], ny[m], nz[m]
			local share = calm[m]
			if share then
				-- Towards the light the paint was made for: the sun then shines on all of it alike.
				a, b, d = a + (-0.25 - a) * share, b + (0.92 - b) * share, d + (0.3 - d) * share
				local size = math.max(math.sqrt(a * a + b * b + d * d), 1e-9)
				a, b, d = a / size, b / size, d / size
			end
			normals[m * 3 - 2], normals[m * 3 - 1], normals[m * 3] = a, b, d
		end

		local colours, known = {}, {}
		local faceColour = table.create(#f, 0)
		local uvs, knownUv = {}, {}
		local faceUv = table.create(#f, 0)
		local tiny = GRAIN / math.max(bx - ax, by - ay, bz - az, 1e-6)
		local spare = {} -- where the triangles without area begin; the normals beside them were made with them
		for i = 1, #f, 3 do
			local a, b, d = f[i], f[i + 1], f[i + 2]
			-- The map lies on the side the triangle faces most, as wide as the shape is.
			local ux, uy, uz = x[b] - x[a], y[b] - y[a], z[b] - z[a]
			local vx, vy, vz = x[d] - x[a], y[d] - y[a], z[d] - z[a]
			if thin(ux, uy, uz, vx, vy, vz) then
				table.insert(spare, i)
			end
			local px, py, pz =
				math.abs(uy * vz - uz * vy), math.abs(uz * vx - ux * vz), math.abs(ux * vy - uy * vx)
			local axis = if px > py and px > pz then 0 elseif py > pz then 1 else 2
			local bare = o[(i + 2) // 3] == -2
			for j = i, i + 2 do
				local colour = c[j]
				local at = known[colour]
				if not at then
					at = #colours + 1
					colours[at] = colour
					known[colour] = at
				end
				faceColour[j] = at
				local n = f[j]
				local key = (n * 3 + axis) * 2 + (if bare then 1 else 0)
				local uv = knownUv[key]
				if not uv then
					uv = #uvs // 2 + 1
					knownUv[key] = uv
					local across, up = if axis == 0 then z[n] else x[n], if axis == 1 then z[n] else y[n]
					if bare then
						across = Shape.STILL + (across - (if axis == 0 then mz else mx)) * tiny
						up = Shape.STILL + (up - (if axis == 1 then mz else my)) * tiny
					else
						across, up = across * LIGHT, up * LIGHT
					end
					uvs[uv * 2 - 1], uvs[uv * 2] = across, up
				end
				faceUv[j] = uv
			end
		end
		local most = #f
		if #spare > 0 then
			id = table.clone(id)
			spare[#spare + 1] = most + 1
			local to = spare[1] - 1
			for n = 1, #spare - 1 do
				local from, till = spare[n] + 3, spare[n + 1] - 1
				if till >= from then
					for _, list in { face, id, faceColour, faceUv } :: { Any } do
						table.move(list, from, till, to + 1)
					end
					to += till - from + 1
				end
			end
			for _, list in { face, id, faceColour, faceUv } :: { Any } do
				for i = most, to + 1, -1 do
					list[i] = nil
				end
			end
			most = to
		end
		return {
			vertices = vertices,
			normals = normals,
			colours = colours,
			uvs = uvs,
			face = face,
			faceNormal = id,
			faceColour = faceColour,
			faceUv = faceUv,
			triangles = most // 3,
			centre = { mx, my, mz },
			size = { bx - ax, by - ay, bz - az },
		}
	end
end
