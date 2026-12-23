--!native
--!optimize 2
--[[
	Thin: takes away the triangles nobody would miss. An edge goes when the skin stays within `far` of where it was; joints,
	borders between colours and hard edges stay. Corners never move, so given normals, bones and pictures stay right.

		Thin.shape(shape, far, { bind?, soft?, most? }) -> shape
			far    studs the skin may move             bind   as in Worker:_add; what bends keeps its rings
			soft   0..2: how different the bones of the two ends may be (0.12)
			most   it goes on, coarser and coarser, until no more triangles than this are left
]]

local Shape = require(script.Parent.Parent.Shape)

type Any = any

local Thin = {}

local sqrt, abs, max, min = math.sqrt, math.abs, math.max, math.min

local function apart(a: number, b: number): boolean
	if a == b then
		return false
	end
	local r = abs(a // 65536 - b // 65536)
	local g = abs(a // 256 % 256 - b // 256 % 256)
	return r + g + abs(a % 256 - b % 256) > 54
end

local function pass(own: Any, limit: number, soft: number, turn: number): number
	local x, y, z, f, faces, q, gone = own.x, own.y, own.z, own.f, own.faces, own.q, own.gone
	local fx, fy, fz, weights = own.fx, own.fy, own.fz, own.weights
	local touched = table.create(#x, false)
	local done = 0

	local function cost(from: number, to: number): number
		local px, py, pz = x[to], y[to], z[to]
		local a, b = (from - 1) * 10, (to - 1) * 10
		local function one(i: number): number
			return px * (q[i + 1] * px + 2 * (q[i + 2] * py + q[i + 3] * pz + q[i + 4]))
				+ py * (q[i + 5] * py + 2 * (q[i + 6] * pz + q[i + 7]))
				+ pz * (q[i + 8] * pz + 2 * q[i + 9])
				+ q[i + 10]
		end
		return one(a) + one(b)
	end

	local function alike(a: number, b: number): boolean
		if not weights then
			return true
		end
		local wa, wb = weights[a], weights[b]
		if wa == wb then
			return true
		end
		local sum = 0
		for bone, share in wa do
			sum += abs(share - (wb[bone] or 0))
		end
		for bone, share in wb do
			if not wa[bone] then
				sum += share
			end
		end
		return sum <= soft
	end

	-- May `from` fall onto `to`? No fold, no pinch, no sliver.
	local function fits(from: number, to: number): boolean
		local px, py, pz = x[to], y[to], z[to]
		local around, shared = {}, 0
		for _, t in faces[from] do
			if gone[t] then
				continue
			end
			local i = t * 3 - 2
			local a, b, c = f[i], f[i + 1], f[i + 2]
			if a == to or b == to or c == to then
				shared += 1
			end
			around[a], around[b], around[c] = true, true, true
		end
		if shared ~= 2 then
			return false
		end
		local common, seen = 0, {}
		for _, t in faces[to] do
			if gone[t] then
				continue
			end
			for i = t * 3 - 2, t * 3 do
				local n = f[i]
				if n ~= from and n ~= to and around[n] and not seen[n] then
					seen[n] = true
					common += 1
				end
			end
		end
		if common ~= 2 then
			return false
		end
		for _, t in faces[from] do
			if gone[t] then
				continue
			end
			local i = t * 3 - 2
			local a, b, c = f[i], f[i + 1], f[i + 2]
			if a == to or b == to or c == to then
				continue
			end
			local ax, ay, az = x[a], y[a], z[a]
			local bx, by, bz = x[b], y[b], z[b]
			local cx, cy, cz = x[c], y[c], z[c]
			if a == from then
				ax, ay, az = px, py, pz
			elseif b == from then
				bx, by, bz = px, py, pz
			else
				cx, cy, cz = px, py, pz
			end
			local ux, uy, uz, vx, vy, vz = bx - ax, by - ay, bz - az, cx - ax, cy - ay, cz - az
			local nx, ny, nz = uy * vz - uz * vy, uz * vx - ux * vz, ux * vy - uy * vx
			local size = sqrt(nx * nx + ny * ny + nz * nz)
			local wx, wy, wz = cx - bx, cy - by, cz - bz
			local long =
				max(ux * ux + uy * uy + uz * uz, vx * vx + vy * vy + vz * vz, wx * wx + wy * wy + wz * wz)
			if size < long * 0.06 or (nx * fx[t] + ny * fy[t] + nz * fz[t]) < size * turn then
				return false
			end
		end
		return true
	end

	for t = 1, #f // 3 do
		if t % 512 == 0 then
			Shape.Rest()
		end
		if gone[t] then
			continue
		end
		for side = 0, 2 do
			local i = t * 3 - 2
			local a, b = f[i + side], f[i + (side + 1) % 3]
			if touched[a] or touched[b] then
				continue
			end
			local ab, ba = cost(a, b), cost(b, a)
			local from, to, least = a, b, ab
			if ba < ab then
				from, to, least = b, a, ba
			end
			if least > limit or not alike(from, to) then
				continue
			end
			if not fits(from, to) then
				from, to, least = to, from, max(ab, ba)
				if least > limit or not fits(from, to) then
					continue
				end
			end
			-- Its triangles go over to the other corner.
			local list = faces[to]
			for _, other in faces[from] do
				if gone[other] then
					continue
				end
				local k = other * 3 - 2
				if f[k] == to or f[k + 1] == to or f[k + 2] == to then
					gone[other] = true
					done += 1
				else
					for j = k, k + 2 do
						if f[j] == from then
							f[j] = to
						end
					end
					list[#list + 1] = other
				end
			end
			local p, r = (from - 1) * 10, (to - 1) * 10
			for j = 1, 10 do
				q[r + j] += q[p + j]
			end
			-- Nobody next to it moves in the same round.
			for _, other in list do
				if not gone[other] then
					local k = other * 3 - 2
					touched[f[k]], touched[f[k + 1]], touched[f[k + 2]] = true, true, true
				end
			end
			touched[from] = true
			if gone[t] then
				break
			end
		end
	end
	return done
end

function Thin.shape(shape: Any, far: number, options: Any?): Any
	local o: Any = options or {}
	local count, triangles = #shape.x, #shape.f // 3
	if triangles < 12 or (far <= 0 and not o.most) then
		return shape
	end
	local x, y, z, f, c = shape.x, shape.y, shape.z, table.clone(shape.f), shape.c
	local own: Any = {
		x = x,
		y = y,
		z = z,
		f = f,
		faces = table.create(count),
		q = table.create(count * 10, 0),
		gone = table.create(triangles, false),
		fx = table.create(triangles, 0),
		fy = table.create(triangles, 0),
		fz = table.create(triangles, 0),
	}
	for n = 1, count do
		own.faces[n] = {}
	end
	local q, fx, fy, fz = own.q, own.fx, own.fy, own.fz
	local function plane(n: number, a: number, b: number, d: number, e: number, much: number)
		local i = (n - 1) * 10
		q[i + 1] += a * a * much
		q[i + 2] += a * b * much
		q[i + 3] += a * d * much
		q[i + 4] += a * e * much
		q[i + 5] += b * b * much
		q[i + 6] += b * d * much
		q[i + 7] += b * e * much
		q[i + 8] += d * d * much
		q[i + 9] += d * e * much
		q[i + 10] += e * e * much
	end
	local edges = {}
	for t = 1, triangles do
		if t % 256 == 0 then
			Shape.Rest()
		end
		local i = t * 3 - 2
		local a, b, d = f[i], f[i + 1], f[i + 2]
		local ux, uy, uz = x[b] - x[a], y[b] - y[a], z[b] - z[a]
		local vx, vy, vz = x[d] - x[a], y[d] - y[a], z[d] - z[a]
		local nx, ny, nz = uy * vz - uz * vy, uz * vx - ux * vz, ux * vy - uy * vx
		local size = sqrt(nx * nx + ny * ny + nz * nz)
		if size > 1e-9 then
			nx, ny, nz = nx / size, ny / size, nz / size
			local e = -(nx * x[a] + ny * y[a] + nz * z[a])
			plane(a, nx, ny, nz, e, 1)
			plane(b, nx, ny, nz, e, 1)
			plane(d, nx, ny, nz, e, 1)
		else
			own.gone[t] = false
		end
		fx[t], fy[t], fz[t] = nx, ny, nz
		for side = 0, 2 do
			local from, to = f[i + side], f[i + (side + 1) % 3]
			table.insert(own.faces[from], t)
			local key = min(from, to) * 1048576 + max(from, to)
			local first = edges[key]
			if first == nil then
				edges[key] = t
			else
				edges[key] = if first > 0 then -(first * 1048576 + t) else 0
			end
		end
	end
	-- Borders of colours, hard edges and open edges: a wall stands on them, so corners only slide along.
	Shape.Rest()
	local k = shape.k
	for key, both in edges do
		local t, other = both, 0
		if both < 0 then
			t, other = -both // 1048576, -both % 1048576
		end
		if t == 0 then
			continue
		end
		local wall = other == 0
		if not wall then
			local dot = fx[t] * fx[other] + fy[t] * fy[other] + fz[t] * fz[other]
			wall = dot < max(k[t], k[other]) or apart(c[t * 3], c[other * 3])
		end
		if wall then
			local a, b = key // 1048576, key % 1048576
			local ex, ey, ez = x[b] - x[a], y[b] - y[a], z[b] - z[a]
			for _, one in if other == 0 then { t } else { t, other } do
				local nx, ny, nz =
					ey * fz[one] - ez * fy[one], ez * fx[one] - ex * fz[one], ex * fy[one] - ey * fx[one]
				local size = sqrt(nx * nx + ny * ny + nz * nz)
				if size > 1e-9 then
					nx, ny, nz = nx / size, ny / size, nz / size
					local e = -(nx * x[a] + ny * y[a] + nz * z[a])
					plane(a, nx, ny, nz, e, 3)
					plane(b, nx, ny, nz, e, 3)
				end
			end
		end
	end
	if o.bind then
		local weights, out = table.create(count), table.create(16, 0)
		for n = 1, count do
			if n % 128 == 1 then
				Shape.Rest()
			end
			local have = {}
			for i = 1, o.bind(x[n], y[n], z[n], out) do
				local bone, share = out[i * 2 - 1], out[i * 2]
				if share > 0.002 then
					have[bone] = (have[bone] or 0) + share
				end
			end
			weights[n] = have
		end
		own.weights = weights
	end

	local soft, left = o.soft or 0.12, triangles
	local limit = far * far
	for _, share in { 0.02, 0.1, 0.3, 0.6, 1, 1 } do
		left -= pass(own, limit * share, soft, 0.55)
		Shape.Rest()
	end
	local most = o.most
	for _ = 1, 26 do
		if not most or left <= most then
			break
		end
		limit = max(limit, 1e-6) * 2
		left -= pass(own, limit, max(soft, 0.5), 0.25)
		Shape.Rest()
	end
	Shape.Rest()
	if left == triangles then
		return shape
	end

	local out = Shape.new()
	out.parts = shape.parts
	local normals = shape.u ~= nil
	if normals then
		out.u, out.v, out.w = {}, {}, {}
	end
	local along = shape.p ~= nil -- where a corner is on a swept blade (Lock)
	if along then
		out.p, out.q, out.h = {}, {}, {}
	end
	local place = table.create(count, 0)
	local g, owner = shape.g, shape.o
	local at, gone = 0, own.gone
	for t = 1, triangles do
		if gone[t] then
			continue
		end
		at += 1
		out.k[at], out.g[at], out.o[at] = k[t], g[t], owner[t]
		for side = 0, 2 do
			local i, to = t * 3 - 2 + side, at * 3 - 2 + side
			local n = f[i]
			if place[n] == 0 then
				place[n] = out:Vertex(x[n], y[n], z[n])
				if normals then
					local m = place[n]
					out.u[m], out.v[m], out.w[m] = shape.u[n], shape.v[n], shape.w[n]
				end
				if along then
					local m = place[n]
					out.p[m], out.q[m], out.h[m] = shape.p[n], shape.q[n], shape.h[n]
				end
			end
			out.f[to], out.c[to] = place[n], c[i]
		end
	end
	if shape._settled then
		out._settled = out.f
	end
	return out:Touch()
end

return Thin
