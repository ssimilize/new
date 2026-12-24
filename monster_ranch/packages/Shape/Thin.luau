--!native
--!optimize 2
--[[
	Thin: takes triangles away that nobody misses. A body cut out of a field or turned with many sides has far more of them than its form
	needs; where the skin is nearly flat and evenly painted, corners go, and everything stays within `studs` of where it was.

		Thin.Shape(shape, studs, { colour, turn }) -> shape     changes it and gives it back
		Thin.Of(make, studs, options) -> make                   a recipe whose pieces all come out thin:
		                                                        ["pirate/ship"] = { landmark = true, make = Thin.Of(ship, 0.15) }
		Thin.All(recipes, { [name] = studs }) -> recipes        the same for a whole file of them; who is not in the list stays as he is
		    studs    how far the skin may move (0.1 on a thing of 40 studs: nobody sees it)
		    colour   how far the paint may be off, 0 to 255 a channel (14)
		    turn     degrees a triangle may turn (24)

	Edges stay: the edge of a colour, a hard edge, the rim of something open. Call it last, after the paint, once a body: what is
	added to it afterwards is not touched. Small round things look worse for it, giants and land do not.

	How: a corner moves onto one of its neighbours when no plane of the triangles it ever belonged to is further away than `studs`
	(quadrics, one for each corner, summed up), the cheap ones first, in rounds of rising patience.
]]

type Any = any

local CRUMB = 2 -- times `studs`: a body smaller than this goes
local TRIES = 3 -- a body that came out broken: so often with half the way
local LEVELS, PASSES = 5, 6 -- of patience, and how often over everybody at each

local function split(colour: number): (number, number, number)
	return colour // 65536, colour // 256 % 256, colour % 256
end

local function apart(a: number, b: number): number
	if a == b then
		return 0
	end
	local ar, ag, ab = split(a)
	local br, bg, bb = split(b)
	return math.max(math.abs(ar - br), math.abs(ag - bg), math.abs(ab - bb))
end

local Thin = {}

function Thin.Shape(shape: Any, studs: number, options: Any?): Any
	local o: Any = options or {}
	local MOST = studs * studs
	local PAINT: number = o.colour or 14
	local TURN = math.cos(math.rad(o.turn or 24))
	local Rest = getmetatable(shape).Rest or function() end

	local x, y, z, f, c = shape.x, shape.y, shape.z, shape.f, shape.c
	local k, owner = shape.k, shape.o
	local vertices, triangles = #x, #f // 3
	local alive = table.create(triangles, true)
	local gone = table.create(vertices, false)
	local fixed = table.create(vertices, false) -- never moves
	local rim = table.create(vertices, false) -- on the rim of something open

	-- The triangles around each corner.
	local around: { { number } } = table.create(vertices)
	for n = 1, vertices do
		around[n] = {}
	end
	for t = 1, triangles do
		for i = t * 3 - 2, t * 3 do
			table.insert(around[f[i]], t)
		end
	end

	-- Two corners in the same place without a common triangle belong to two bodies: nothing to do about them.
	local BIG = vertices + 1
	local edges: { [number]: number } = {}
	for i = 1, #f, 3 do
		for e = 0, 2 do
			local a, b = f[i + e], f[i + (e + 1) % 3]
			local key = a * BIG + b
			edges[key] = (edges[key] or 0) + 1
		end
	end
	for key, count in edges do
		local a, b = key // BIG, key % BIG
		if count > 1 or (edges[b * BIG + a] or 0) > 1 then
			fixed[a], fixed[b] = true, true
		elseif not edges[b * BIG + a] then
			rim[a], rim[b] = true, true
		end
	end

	-- A quadric: ten numbers a corner. a² b² c² d² ab ac ad bc bd cd. And how many planes went into it.
	local q = table.create(vertices * 10, 0)
	local planes = table.create(vertices, 0)
	local function plane(n: number, a: number, b: number, d: number, e: number)
		local i = (n - 1) * 10
		planes[n] += 1
		q[i + 1] += a * a
		q[i + 2] += b * b
		q[i + 3] += d * d
		q[i + 4] += e * e
		q[i + 5] += a * b
		q[i + 6] += a * d
		q[i + 7] += a * e
		q[i + 8] += b * d
		q[i + 9] += b * e
		q[i + 10] += d * e
	end
	local function cost(n: number, at: number): number
		local i = (n - 1) * 10
		local px, py, pz = x[at], y[at], z[at]
		return q[i + 1] * px * px
			+ q[i + 2] * py * py
			+ q[i + 3] * pz * pz
			+ q[i + 4]
			+ 2
				* (q[i + 5] * px * py + q[i + 6] * px * pz + q[i + 7] * px + q[i + 8] * py * pz + q[i + 9] * py + q[i + 10] * pz)
	end
	local function normal(a: number, b: number, d: number): (number, number, number, number)
		local ux, uy, uz = x[b] - x[a], y[b] - y[a], z[b] - z[a]
		local vx, vy, vz = x[d] - x[a], y[d] - y[a], z[d] - z[a]
		local nx, ny, nz = uy * vz - uz * vy, uz * vx - ux * vz, ux * vy - uy * vx
		local size = math.sqrt(nx * nx + ny * ny + nz * nz)
		if size < 1e-12 then
			return 0, 0, 0, 0
		end
		return nx / size, ny / size, nz / size, size
	end
	for i = 1, #f, 3 do
		local a, b, d = f[i], f[i + 1], f[i + 2]
		local nx, ny, nz, size = normal(a, b, d)
		if size > 0 then
			local e = -(nx * x[a] + ny * y[a] + nz * z[a])
			plane(a, nx, ny, nz, e)
			plane(b, nx, ny, nz, e)
			plane(d, nx, ny, nz, e)
			-- The rim is held by a wall that stands on it.
			for s = 0, 2 do
				local p, r = f[i + s], f[i + (s + 1) % 3]
				if not edges[r * BIG + p] then
					local ex, ey, ez = x[r] - x[p], y[r] - y[p], z[r] - z[p]
					local wx, wy, wz = ny * ez - nz * ey, nz * ex - nx * ez, nx * ey - ny * ex
					local long = math.sqrt(wx * wx + wy * wy + wz * wz)
					if long > 1e-12 then
						wx, wy, wz = wx / long, wy / long, wz / long
						local w = -(wx * x[p] + wy * y[p] + wz * z[p])
						plane(p, wx, wy, wz, w)
						plane(r, wx, wy, wz, w)
					end
				end
			end
		end
	end

	-- Where in triangle t is corner n? The place in f and c.
	local function slot(t: number, n: number): number
		local i = t * 3 - 2
		return if f[i] == n then i elseif f[i + 1] == n then i + 1 else i + 2
	end

	-- The paint at a corner: how many different ones, and which. More than two, and the corner stays.
	local function paints(n: number): (number, number, number)
		local one, two = -1, -1
		for _, t in around[n] do
			local colour = c[slot(t, n)]
				+ (if owner[t] == -2 then 16777216 elseif owner[t] == -1 then 33554432 else 0)
			if one < 0 then
				one = colour
			elseif colour // 16777216 ~= one // 16777216 or apart(colour % 16777216, one % 16777216) > 5 then
				if two < 0 then
					two = colour
				elseif
					colour // 16777216 ~= two // 16777216 or apart(colour % 16777216, two % 16777216) > 5
				then
					return 3, one, two
				end
			end
		end
		return if two < 0 then 1 else 2, one, two
	end
	local function same(t: number, i: number, paint: number): boolean
		return (if owner[t] == -2 then 1 elseif owner[t] == -1 then 2 else 0) == paint // 16777216
			and apart(c[i], paint % 16777216) <= 5
	end

	local mark = table.create(vertices, 0)
	local stamp = 0

	-- May n move onto w? Then the paint its triangles take there: for those painted like one, and for those painted like two.
	local function may(
		n: number,
		w: number,
		many: number,
		one: number,
		two: number
	): (boolean, number, number)
		-- The triangles both share, and the neighbours both have.
		local first, second = 0, 0
		for _, t in around[n] do
			local i = t * 3 - 2
			if f[i] == w or f[i + 1] == w or f[i + 2] == w then
				if first == 0 then
					first = t
				elseif second == 0 then
					second = t
				else
					return false, 0, 0
				end
			end
		end
		if first == 0 or (second == 0) ~= (rim[n] and rim[w]) then
			return false, 0, 0
		end
		stamp += 1
		for _, t in around[n] do
			for i = t * 3 - 2, t * 3 do
				mark[f[i]] = stamp
			end
		end
		local shared = 0
		for _, t in around[w] do
			for i = t * 3 - 2, t * 3 do
				local m = f[i]
				if m ~= n and m ~= w and mark[m] == stamp then
					mark[m] = 0
					shared += 1
				end
			end
		end
		if shared ~= (if second == 0 then 1 else 2) then
			return false, 0, 0
		end
		-- The paint.
		local a, b = -1, -1
		for _, t in { first, second } do
			if t > 0 then
				local from, to = slot(t, n), slot(t, w)
				if same(t, from, one) then
					if a >= 0 and apart(a, c[to]) > 5 then
						return false, 0, 0
					end
					a = c[to]
				else
					if b >= 0 and apart(b, c[to]) > 5 then
						return false, 0, 0
					end
					b = c[to]
				end
			end
		end
		if
			a < 0
			or apart(a, one % 16777216) > PAINT
			or (many == 2 and (b < 0 or apart(b, two % 16777216) > PAINT))
		then
			return false, 0, 0
		end
		-- No triangle may fold over or become a splinter.
		for _, t in around[n] do
			if t ~= first and t ~= second then
				local i = t * 3 - 2
				local p, r, s = f[i], f[i + 1], f[i + 2]
				local ax, ay, az, size = normal(p, r, s)
				if size > 0 then
					p, r, s = if p == n then w else p, if r == n then w else r, if s == n then w else s
					local bx, by, bz, now = normal(p, r, s)
					if
						now == 0
						or ax * bx + ay * by + az * bz < math.max(TURN, k[t] + 0.02)
							and ax * bx + ay * by + az * bz < 0.9995
					then
						return false, 0, 0
					end
					local long = math.max(
						(x[p] - x[r]) ^ 2 + (y[p] - y[r]) ^ 2 + (z[p] - z[r]) ^ 2,
						(x[r] - x[s]) ^ 2 + (y[r] - y[s]) ^ 2 + (z[r] - z[s]) ^ 2,
						(x[s] - x[p]) ^ 2 + (y[s] - y[p]) ^ 2 + (z[s] - z[p]) ^ 2
					)
					if now < long * 0.02 then
						return false, 0, 0
					end
				end
			end
		end
		return true, a, b
	end

	-- The bodies, as they were: what comes out of it broken goes back to that.
	local wasF, wasC = table.clone(f), table.clone(c)
	local root = table.create(vertices, 0)
	for n = 1, vertices do
		root[n] = n
	end
	local function find(n: number): number
		while root[n] ~= n do
			root[n] = root[root[n]]
			n = root[n]
		end
		return n
	end
	for i = 1, #f, 3 do
		root[find(f[i])] = find(f[i + 1])
		root[find(f[i + 1])] = find(f[i + 2])
	end

	local cheapest = table.create(vertices, 0) -- what the best neighbour costs at least
	local stuck = table.create(vertices, false) -- nobody would do: ask again when something around it has changed
	local level, pass, changed = 1, 0, 0
	while level <= LEVELS do
		local patience = MOST * (level / LEVELS) ^ 2
		local before = changed
		local busy = table.create(vertices, false)
		pass += 1
		for n = 1, vertices do
			if n % 400 == 0 then
				Rest()
			end
			if gone[n] or fixed[n] or stuck[n] or busy[n] or cheapest[n] >= patience then
				continue
			end
			local many, one, two = paints(n)
			if many > 2 then
				stuck[n] = true
				continue
			end
			local best, price, bestA, bestB = 0, patience, 0, 0
			local least, waits = math.huge, false
			for _, t in around[n] do
				for i = t * 3 - 2, t * 3 do
					local w = f[i]
					if w ~= n then
						local much = 4 * (cost(n, w) + math.max(cost(w, w), 0)) / (planes[n] + planes[w])
						if much < price then
							if busy[w] then
								waits = true
								continue
							end
							local ok, a, b = may(n, w, many, one, two)
							if ok then
								best, price, bestA, bestB = w, much, a, b
							end
						elseif much >= patience and much < least then
							least = much
						end
					end
				end
			end
			if best == 0 then
				if not waits then
					if least == math.huge then
						stuck[n] = true
					else
						cheapest[n] = least
					end
				end
				continue
			end
			local w = best
			local kept = {}
			for _, t in around[n] do
				local i = slot(t, n)
				local p = t * 3 - 2
				if f[p] == w or f[p + 1] == w or f[p + 2] == w then
					alive[t] = false
					for j = p, p + 2 do
						local m = f[j]
						if m ~= n then
							local at = table.find(around[m], t)
							if at then
								table.remove(around[m], at)
							end
						end
					end
				else
					c[i] = if same(t, i, one) then bestA else bestB
					f[i] = w
					table.insert(kept, t)
				end
			end
			for _, t in kept do
				table.insert(around[w], t)
				for j = t * 3 - 2, t * 3 do
					local m = f[j]
					busy[m], stuck[m], cheapest[m] = true, false, 0
				end
			end
			for i = 1, 10 do
				q[(w - 1) * 10 + i] += q[(n - 1) * 10 + i]
			end
			planes[w] += planes[n]
			around[n], gone[n] = {}, true
			busy[w], stuck[w], cheapest[w] = true, false, 0
			changed += 1
		end
		if pass == PASSES or changed - before <= vertices * 0.004 then
			level, pass = level + 1, 0
		end
	end

	-- Body by body: a board that has fallen flat, or turned inside out, is as it was, and may try again with half as much. A crumb
	-- smaller than the skin may move goes.
	local bodies: { [number]: Any } = {}
	for n = 1, vertices do
		local r = find(n)
		local body = bodies[r]
		if not body then
			body =
				{ box = { x[n], y[n], z[n], x[n], y[n], z[n] }, was = 0, now = 0, flat = false, rim = false }
			bodies[r] = body
		end
		local box = body.box
		box[1], box[2], box[3] = math.min(box[1], x[n]), math.min(box[2], y[n]), math.min(box[3], z[n])
		box[4], box[5], box[6] = math.max(box[4], x[n]), math.max(box[5], y[n]), math.max(box[6], z[n])
		body.rim = body.rim or rim[n]
	end
	local function holds(a: number, b: number, d: number, box: { number }): number
		local ax, ay, az = x[a] - box[1], y[a] - box[2], z[a] - box[3]
		local bx, by, bz = x[b] - box[1], y[b] - box[2], z[b] - box[3]
		local dx, dy, dz = x[d] - box[1], y[d] - box[2], z[d] - box[3]
		return ax * (by * dz - bz * dy) + ay * (bz * dx - bx * dz) + az * (bx * dy - by * dx)
	end
	for t = 1, triangles do
		local i = t * 3 - 2
		local body = bodies[find(wasF[i])]
		body.was += holds(wasF[i], wasF[i + 1], wasF[i + 2], body.box)
		if alive[t] then
			local a, b, d = f[i], f[i + 1], f[i + 2]
			body.now += holds(a, b, d, body.box)
			local _, _, _, size = normal(a, b, d)
			local long = math.max(
				(x[a] - x[b]) ^ 2 + (y[a] - y[b]) ^ 2 + (z[a] - z[b]) ^ 2,
				(x[b] - x[d]) ^ 2 + (y[b] - y[d]) ^ 2 + (z[b] - z[d]) ^ 2,
				(x[d] - x[a]) ^ 2 + (y[d] - y[a]) ^ 2 + (z[d] - z[a]) ^ 2
			)
			body.flat = body.flat or size < long * 1e-3
		end
	end
	local all, crumbs = 0, 0
	for _, body in bodies do
		local box = body.box
		body.crumb = math.max(box[4] - box[1], box[5] - box[2], box[6] - box[3]) < studs * CRUMB
		body.back = body.flat or (not body.rim and body.now * math.sign(body.was) < math.abs(body.was) * 0.5)
		all, crumbs = all + 1, crumbs + (if body.crumb then 1 else 0)
	end
	local again: Any = nil
	local moved: { [number]: number } = {}
	for t = 1, triangles do
		local i = t * 3 - 2
		local body = bodies[find(wasF[i])]
		if body.crumb and crumbs < all then
			alive[t] = false
		elseif body.back and (o.tries or 0) < TRIES then
			alive[t] = false
			if not again then
				again = getmetatable(shape).new()
				again.parts = shape.parts
				if shape.u then
					again.u, again.v, again.w = {}, {}, {}
				end
			end
			local count = #again.k + 1
			again.k[count], again.g[count], again.o[count] = k[t], shape.g[t], owner[t]
			for j = i, i + 2 do
				local n = wasF[j]
				if not moved[n] then
					local new = #again.x + 1
					moved[n] = new
					again.x[new], again.y[new], again.z[new] = x[n], y[n], z[n]
					if shape.u then
						again.u[new], again.v[new], again.w[new] = shape.u[n], shape.v[n], shape.w[n]
					end
				end
				table.insert(again.f, moved[n])
				table.insert(again.c, wasC[j])
			end
		elseif body.back then
			alive[t] = true
			for j = i, i + 2 do
				f[j], c[j] = wasF[j], wasC[j]
			end
		end
	end
	if again then
		Thin.Shape(again, studs / 2, { colour = o.colour, turn = o.turn, tries = (o.tries or 0) + 1 })
	end

	-- What is left, without the holes in the lists.
	local place, made = table.create(vertices, 0), 0
	local g = shape.g
	local nx, ny, nz, nf, nc, nk, ng, no = {}, {}, {}, {}, {}, {}, {}, {}
	local u, v, w = shape.u, shape.v, shape.w
	local nu, nv, nw = {}, {}, {}
	for t = 1, triangles do
		if alive[t] then
			local count = #nk + 1
			nk[count], ng[count], no[count] = k[t], g[t], owner[t]
			for i = t * 3 - 2, t * 3 do
				local n = f[i]
				if place[n] == 0 then
					made += 1
					place[n] = made
					nx[made], ny[made], nz[made] = x[n], y[n], z[n]
					if u then
						nu[made], nv[made], nw[made] = u[n], v[n], w[n]
					end
				end
				table.insert(nf, place[n])
				table.insert(nc, c[i])
			end
		end
	end
	if again then
		for n = 1, #again.x do
			nx[made + n], ny[made + n], nz[made + n] = again.x[n], again.y[n], again.z[n]
			if u then
				nu[made + n], nv[made + n], nw[made + n] = again.u[n], again.v[n], again.w[n]
			end
		end
		for t = 1, #again.k do
			table.insert(nk, again.k[t])
			table.insert(ng, again.g[t])
			table.insert(no, again.o[t])
			for j = t * 3 - 2, t * 3 do
				table.insert(nf, again.f[j] + made)
				table.insert(nc, again.c[j])
			end
		end
	end
	shape.x, shape.y, shape.z, shape.f, shape.c, shape.k, shape.g, shape.o = nx, ny, nz, nf, nc, nk, ng, no
	if u then
		shape.u, shape.v, shape.w = nu, nv, nw
	end
	return shape:Touch()
end

function Thin.Of(make: (Any) -> Any, studs: number, options: Any?): (Any) -> Any
	return function(kitchen: Any): Any
		local pieces = make(kitchen)
		for _, piece in if pieces.shape then { pieces } else pieces do
			Thin.Shape(piece.shape, studs, options)
		end
		return pieces
	end
end

function Thin.All(recipes: { [string]: Any }, studs: { [string]: number }): { [string]: Any }
	for name, much in studs do
		local recipe = recipes[name]
		if type(recipe) == "table" then
			recipe.make = Thin.Of(recipe.make, much)
		else
			recipes[name] = Thin.Of(recipe, much)
		end
	end
	return recipes
end

return Thin
