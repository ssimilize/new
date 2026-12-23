--!native
--!optimize 2
--[[
	Cut: crisp lines on a shape that keeps its smooth normals (Shape.Split forgets given ones where it cuts).

		Cut.split(shape, field, inside, outside)   as Shape.Split: field(x, y, z, nx, ny, nz) is above 0 inside; inside and
		                            outside are a colour, function(x, y, z, nx, ny, nz, colour) -> colour, or nil. A last
		                            function(x, y, z) -> boolean says which triangles inside are meant (by their middle)
		Cut.line(shape, field, width, colour)      a line of that width, in studs, where the field is 0. The field should
		                            grow by about 1 a stud
		Cut.off(shape, field)       leaves out what is inside
		Cut.mirror(shape)           left to right, normals and all
		Cut.tones(shape, options)   the painted light of the hero: two flat tones and one highlight, hard edges
		    light (default 0xRRGGBB rule below), level = where the shade begins (0.06), depth = how dark (1 = usual, 0 = none),
		    shine = 0..1 size of the highlight (0 = none), shade = function(x, y, z, nx, ny, nz) -> number: pushes a place into
	    the shade (above 0) or out of it, lit = function(x, y, z, nx, ny, nz, light) -> number: decides by itself, above 0 is
	    lit; both must run evenly, a jump makes a saw of the edge; tint = function(colour) -> colour for the shade
	    drawn = function(x, y, z) -> above 0 in the shade, a distance in studs: the shade is this and nothing else. Clothes
	    and skin are drawn so (Cut.strokes), round small things may leave it to the light. With fine = false nothing is
	    refined for it, and the function gets the normal as well
		Cut.strokes({ { { Vector3 }, { half widths } } }, field?)    such a function: folds, crescents
		Cut.fine(shape, field, size)      smaller triangles along the 0 of a field
		Cut.poly(points) Cut.star(r, thin, points, turn) Cut.ribs(many, radius, wide)     emblems and ribbing
		Cut.shade(colour, depth) -> colour         the shade of a colour, the way a cartoonist picks it
		Cut.record, Cut.play(shape)                the rules written down instead, for a painted piece (Sheet)
]]

local Lock = require(script.Parent.Lock)
local Shape = require(script.Parent.Parent.Shape)

type Any = any

local Cut = {}

local floor, sqrt, abs = math.floor, math.sqrt, math.abs
local Colour = Shape.Colour
local BIG = 1048576
local FAR = 0.3 -- studs: beyond it a stroke or an emblem only says that it is far

local function blend(a: number, b: number, t: number): number
	return if a == b then a else Colour.mix(a, b, t)
end

-- Vertices with one normal only keep it for good; those on a hard edge stay as they are.
local function settle(shape: Any)
	if shape._settled == shape.f then
		return
	end
	local count = #shape.x
	local corners = shape:Corners()
	local first, more = table.create(count, 0), table.create(count, false)
	local of = corners.v
	for m = 1, #of do
		local n = of[m]
		if first[n] == 0 then
			first[n] = m
		else
			more[n] = true
		end
	end
	local u, v, w = table.create(count, 0), table.create(count, 0), table.create(count, 0)
	for n = 1, count do
		local m = first[n]
		if m > 0 and not more[n] then
			u[n], v[n], w[n] = corners.x[m], corners.y[m], corners.z[m]
		end
	end
	shape.u, shape.v, shape.w = u, v, w
	shape._settled = shape.f
end
Cut.settle = settle

local ids, tints, vals, isCut = {}, {}, {}, {}

-- Lays the cuts (vertex of an edge by a * BIG + b, its share of the way) into the triangles; per triangle whether `each`
-- is above 0 there.
local function slice(shape: Any, cuts: Any, shares: Any, each: { number }): { boolean }
	local x, y, z, f, c, id = shape.x, shape.y, shape.z, shape.f, shape.c, shape:Corners().id
	local k, g, o = shape.k, shape.g, shape.o
	local nf, nc, nk, ng, no, side = {}, {}, {}, {}, {}, {}
	local made, t = 0, 0
	local function put(a: number, b: number, d: number)
		local n = made * 3
		made += 1
		nf[n + 1], nf[n + 2], nf[n + 3] = ids[a], ids[b], ids[d]
		nc[n + 1], nc[n + 2], nc[n + 3] = tints[a], tints[b], tints[d]
		nk[made], ng[made], no[made] = k[t], g[t], o[t]
		side[made] = vals[a] + vals[b] + vals[d] > 0
	end
	for i = 1, #f, 3 do
		t += 1
		local n, first = 0, 0
		for e = 0, 2 do
			local p, q = i + e, i + (e + 1) % 3
			local a, b = f[p], f[q]
			local va, vb = each[id[p]], each[id[q]]
			n += 1
			ids[n], tints[n], vals[n], isCut[n] = a, c[p], va, false
			local key = if a < b then a * BIG + b else b * BIG + a
			local cut = cuts[key]
			if cut then
				local share = if a > b then 1 - shares[key] else shares[key]
				n += 1
				ids[n], tints[n], isCut[n] = cut, blend(c[p], c[q], share), true
				vals[n] = if va * vb < 0 then 0 else va + (vb - va) * share
				first = if first == 0 then n else first
			end
		end
		if n == 3 then
			put(1, 2, 3)
		elseif n == 6 then
			put(1, 2, 6)
			put(3, 4, 2)
			put(5, 6, 4)
			put(2, 4, 6)
		elseif n == 4 then
			local a, m = first, (first + 1) % 4 + 1
			local p, q = first % 4 + 1, (first + 2) % 4 + 1
			put(a, p, m)
			put(a, m, q)
		else
			local corner = 1
			while isCut[corner] or not isCut[(corner - 2) % 5 + 1] or not isCut[corner % 5 + 1] do
				corner += 1
			end
			local p, q = (corner - 2) % 5 + 1, corner % 5 + 1
			local r = q % 5 + 1
			local s = r % 5 + 1
			put(p, corner, q)
			local a, b, d, e = ids[p], ids[q], ids[r], ids[s]
			local one = (x[a] - x[d]) ^ 2 + (y[a] - y[d]) ^ 2 + (z[a] - z[d]) ^ 2
			local two = (x[b] - x[e]) ^ 2 + (y[b] - y[e]) ^ 2 + (z[b] - z[e]) ^ 2
			if one <= two then
				put(p, q, r)
				put(p, r, s)
			else
				put(p, q, s)
				put(q, r, s)
			end
		end
	end
	shape.f, shape.c, shape.k, shape.g, shape.o = nf, nc, nk, ng, no
	shape:Touch()
	shape._settled = nf
	return side
end

-- A new vertex on the way from a to b, with the normal between theirs.
local function between(shape: Any, a: number, b: number, t: number): number
	local x, y, z, u, v, w = shape.x, shape.y, shape.z, shape.u, shape.v, shape.w
	local n = shape:Vertex(x[a] + (x[b] - x[a]) * t, y[a] + (y[b] - y[a]) * t, z[a] + (z[b] - z[a]) * t)
	local pp, qq, hh = shape.p, shape.q, shape.h
	if pp then
		pp[n], qq[n], hh[n] =
			pp[a] + (pp[b] - pp[a]) * t, qq[a] + (qq[b] - qq[a]) * t, hh[a] + (hh[b] - hh[a]) * t
	end
	local la = u[a] * u[a] + v[a] * v[a] + w[a] * w[a]
	local lb = u[b] * u[b] + v[b] * v[b] + w[b] * w[b]
	if la > 0.01 and lb > 0.01 then
		local px, py, pz = u[a] + (u[b] - u[a]) * t, v[a] + (v[b] - v[a]) * t, w[a] + (w[b] - w[a]) * t
		local size = sqrt(px * px + py * py + pz * pz)
		if size > 1e-6 then
			u[n], v[n], w[n] = px / size, py / size, pz / size
		end
	end
	return n
end

-- Smaller triangles where the 0 of the field runs in a bow or slips between two corners; where it runs straight the big
-- ones do. field(x, y, z) must be a distance in studs, or less; size = the longest edge there, miss = studs it may be off.
function Cut.fine(shape: Any, field: any, size: number, miss: number?): Any
	local most = miss or 0.012
	for _ = 1, 4 do
		settle(shape)
		local x, y, z, f = shape.x, shape.y, shape.z, shape.f
		local each = table.create(#x, 0)
		for n = 1, #x do
			each[n] = field(x[n], y[n], z[n])
		end
		local cuts, shares, seen, any = {}, {}, {}, false
		for i = 1, #f, 3 do
			for e = 0, 2 do
				local a, b = f[i + e], f[i + (e + 1) % 3]
				if a > b then
					a, b = b, a
				end
				local key = a * BIG + b
				if seen[key] then
					continue
				end
				seen[key] = true
				local va, vb = each[a], each[b]
				local long = sqrt((x[a] - x[b]) ^ 2 + (y[a] - y[b]) ^ 2 + (z[a] - z[b]) ^ 2)
				if long < size or math.min(abs(va), abs(vb)) > long * 0.6 then
					continue
				end
				local here = field((x[a] + x[b]) / 2, (y[a] + y[b]) / 2, (z[a] + z[b]) / 2)
				local near = va * vb < 0 or here * va < 0 or abs(here) < most
				if near and abs(here - (va + vb) / 2) > most then
					cuts[key], shares[key], any = between(shape, a, b, 0.5), 0.5, true
				end
			end
		end
		if not any then
			break
		end
		slice(shape, cuts, shares, table.create(#shape:Corners().v, 0))
		Shape.Rest()
	end
	return shape
end

--[[
	Shade as one draws it: strokes in space, each a path with a width at every point (half of it, studs; 0 = a point), laid
	through the skin. Gives function(x, y, z) -> above 0 inside. With a field of the skin the paths need only be near it: they
	are bowed and laid onto it. A third entry `true` in a stroke leaves it where it is (a ball beside the body: a crescent).
]]
function Cut.strokes(list: { any }, field: any?): (number, number, number) -> number
	local groups = {}
	for _, one in list do
		local path, wide = one[1], one[2]
		if field and not one[3] then
			local fine, widths = {}, {}
			local curve = Lock.soft(path, 5)
			for i, p in curve do
				for _ = 1, 4 do
					local far = field(p.X, p.Y, p.Z)
					local way = Vector3.new(
						field(p.X + 0.01, p.Y, p.Z) - far,
						field(p.X, p.Y + 0.01, p.Z) - far,
						field(p.X, p.Y, p.Z + 0.01) - far
					)
					if way.Magnitude < 1e-6 then
						break
					end
					p -= way.Unit * far
				end
				fine[i] = p
				widths[i] = Lock.pick(wide, (i - 1) / (#curve - 1))
			end
			path, wide = fine, widths
		end
		-- A ball around the whole stroke: whoever is far from it need not ask its pieces.
		local rows, middle, reach = {}, Vector3.zero, 0
		for _, p in path do
			middle += p / #path
		end
		for i, p in path do
			reach = math.max(reach, (p - middle).Magnitude + wide[i])
		end
		table.insert(groups, { middle.X, middle.Y, middle.Z, reach, rows })
		for i = 1, #path - 1 do
			local a, b = path[i], path[i + 1]
			local dx, dy, dz = b.X - a.X, b.Y - a.Y, b.Z - a.Z
			table.insert(rows, {
				a.X,
				a.Y,
				a.Z,
				dx,
				dy,
				dz,
				1 / math.max(dx * dx + dy * dy + dz * dz, 1e-9),
				wide[i],
				wide[i + 1] - wide[i],
			})
		end
	end
	return function(x: number, y: number, z: number): number
		local best = -FAR
		for _, group in groups do
			local gx, gy, gz, reach = x - group[1], y - group[2], z - group[3], group[4] - best
			if gx * gx + gy * gy + gz * gz < reach * reach then
				for _, r in group[5] do
					local px, py, pz = x - r[1], y - r[2], z - r[3]
					local t = math.clamp((px * r[4] + py * r[5] + pz * r[6]) * r[7], 0, 1)
					local ax, ay, az = px - r[4] * t, py - r[5] * t, pz - r[6] * t
					local value = r[8] + r[9] * t - sqrt(ax * ax + ay * ay + az * az)
					if value > best then
						best = value
					end
				end
			end
		end
		return best
	end
end

--[[
	An emblem: a closed outline { { u, v } ... } as function(u, v) -> above 0 inside, a distance in studs. For a picture on the
	back, say: Cut.split(cloth, function(x, y, z) return if z > 0 then star(-x, y - 2.4) else -1 end, colour).
]]
function Cut.poly(points: { { number } }): (number, number) -> number
	local rows, mu, mv, round = {}, 0, 0, 0
	for _, a in points do
		mu, mv = mu + a[1] / #points, mv + a[2] / #points
	end
	for _, a in points do
		round = math.max(round, sqrt((a[1] - mu) ^ 2 + (a[2] - mv) ^ 2))
	end
	for i, a in points do
		local b = points[i % #points + 1]
		local dx, dy = b[1] - a[1], b[2] - a[2]
		rows[i] = { a[1], a[2], dx, dy, 1 / math.max(dx * dx + dy * dy, 1e-12), b[2] }
	end
	return function(u: number, v: number): number
		if (u - mu) ^ 2 + (v - mv) ^ 2 > (round + FAR) ^ 2 then
			return -FAR
		end
		local best, inside = math.huge, false
		for _, r in rows do
			local px, py = u - r[1], v - r[2]
			local t = math.clamp((px * r[3] + py * r[4]) * r[5], 0, 1)
			local ax, ay = px - r[3] * t, py - r[4] * t
			best = math.min(best, ax * ax + ay * ay)
			if (r[2] > v) ~= (r[6] > v) and u < r[1] + r[3] * (v - r[2]) / r[4] then
				inside = not inside
			end
		end
		return if inside then sqrt(best) else -sqrt(best)
	end
end

-- The outline of a star for Cut.poly. thin: how deep it goes in between two points.
function Cut.star(r: number, thin: number, points: number?, turn: number?): { { number } }
	local out, many = {}, (points or 5) * 2
	for i = 0, many - 1 do
		local a = i / many * 2 * math.pi + math.rad(turn or 0)
		local far = if i % 2 == 0 then r else r * thin
		out[i + 1] = { math.sin(a) * far, math.cos(a) * far }
	end
	return out
end

-- Ribs: thin lines so many times around the axis x, z; for a cuff or a hem. radius: how far out they are.
function Cut.ribs(many: number, radius: number, wide: number, x0: number?, z0: number?): any
	return function(x: number, _: number, z: number): number
		local a = math.atan2(x - (x0 or 0), z - (z0 or 0)) / (2 * math.pi) * many
		return wide / 2 - abs(a - floor(a) - 0.5) / many * 2 * math.pi * radius
	end
end

local NONE = {}
-- Cuts all triangles along the 0 of the field; gives per triangle whether it is inside.
local function along(shape: Any, field: any): { boolean }
	settle(shape)
	local corners = shape:Corners()
	local x, y, z, f = shape.x, shape.y, shape.z, shape.f
	local id, of, nx, ny, nz = corners.id, corners.v, corners.x, corners.y, corners.z
	local each = table.create(#of, 0)
	local pp, qq, hh = shape.p or NONE, shape.q or NONE, shape.h or NONE
	for m = 1, #of do
		local n = of[m]
		each[m] = field(x[n], y[n], z[n], nx[m], ny[m], nz[m], pp[n], qq[n], hh[n])
	end
	local snap = {}
	for i = 1, #f, 3 do
		for e = 0, 2 do
			local p, q = id[i + e], id[i + (e + 1) % 3]
			local a, b = each[p], each[q]
			if a * b < 0 then
				local t = a / (a - b)
				if t < 0.08 then
					snap[p] = true
				elseif t > 0.92 then
					snap[q] = true
				end
			end
		end
	end
	for m in snap do
		each[m] = 0
	end
	local cuts, shares = {}, {}
	for i = 1, #f, 3 do
		for e = 0, 2 do
			local p, q = i + e, i + (e + 1) % 3
			local va, vb = each[id[p]], each[id[q]]
			if va * vb < 0 then
				local a, b = f[p], f[q]
				local t = va / (va - vb)
				if a > b then
					a, b, t = b, a, 1 - t
				end
				local key = a * BIG + b
				if not cuts[key] then
					cuts[key], shares[key] = between(shape, a, b, t), t
				end
			end
		end
	end
	return slice(shape, cuts, shares, each)
end

local function fill(shape: Any, side: { boolean }, which: boolean, what: any, only: any?)
	if what == nil then
		return
	end
	if only then
		local x, y, z, f = shape.x, shape.y, shape.z, shape.f
		for t = 1, #side do
			local a, b, d = f[t * 3 - 2], f[t * 3 - 1], f[t * 3]
			if
				side[t] == which
				and not only((x[a] + x[b] + x[d]) / 3, (y[a] + y[b] + y[d]) / 3, (z[a] + z[b] + z[d]) / 3)
			then
				side[t] = not which
			end
		end
	end
	local c = shape.c
	if type(what) ~= "function" then
		local colour = Colour.of(what)
		for t = 1, #side do
			if side[t] == which then
				c[t * 3 - 2], c[t * 3 - 1], c[t * 3] = colour, colour, colour
			end
		end
		return
	end
	local corners = shape:Corners()
	local x, y, z, f = shape.x, shape.y, shape.z, shape.f
	local id, nx, ny, nz = corners.id, corners.x, corners.y, corners.z
	local pp, qq, hh = shape.p or NONE, shape.q or NONE, shape.h or NONE
	for t = 1, #side do
		if side[t] == which then
			for i = t * 3 - 2, t * 3 do
				local n, m = f[i], id[i]
				c[i] = what(x[n], y[n], z[n], nx[m], ny[m], nz[m], c[i], pp[n], qq[n], hh[n])
			end
		end
	end
end

function Cut.split(shape: Any, field: any, inside: any, outside: any, only: any?): Any
	Shape.Rest()
	local side = along(shape, field)
	fill(shape, side, true, inside, only)
	fill(shape, side, false, outside)
	return shape
end

function Cut.line(shape: Any, field: any, width: number, colour: any): Any
	local half = width / 2
	-- One side after the other: a line thinner than a triangle would be missed in one go.
	Cut.split(shape, function(x, y, z, nx, ny, nz, p, q, h)
		return field(x, y, z, nx, ny, nz, p, q, h) - half
	end)
	return Cut.split(shape, function(x, y, z, nx, ny, nz, p, q, h)
		local d = field(x, y, z, nx, ny, nz, p, q, h)
		return if d > half * 0.999 then -(d - half) - 1e-7 else d + half
	end, colour)
end

function Cut.off(shape: Any, field: any): Any
	Shape.Rest()
	local side = along(shape, field)
	local f, c, k, g, o = shape.f, shape.c, shape.k, shape.g, shape.o
	local nf, nc, nk, ng, no = {}, {}, {}, {}, {}
	for t = 1, #side do
		if not side[t] then
			local n = #nk * 3
			for e = 1, 3 do
				nf[n + e], nc[n + e] = f[t * 3 - 3 + e], c[t * 3 - 3 + e]
			end
			table.insert(nk, k[t])
			table.insert(ng, g[t])
			table.insert(no, o[t])
		end
	end
	shape.f, shape.c, shape.k, shape.g, shape.o = nf, nc, nk, ng, no
	shape:Touch()
	shape._settled = nf
	return shape
end

function Cut.mirror(shape: Any): Any
	local settled = shape._settled == shape.f
	local x, u = shape.x, shape.u
	for n = 1, #x do
		x[n] = -x[n]
	end
	if u then
		for n = 1, #u do
			u[n] = -u[n]
		end
	end
	shape:Flip()
	if settled then
		shape._settled = shape.f
	end
	return shape
end

-- ─── Light ──────────────────────────────────────────────────────────────────────────

-- From above and from her right, and as much from behind as from in front: the camera sees her back most of the time, and
-- painted light that knows only the front would leave it dark.
local LX, LY, LZ = 0.5, 0.66, 0.44
Cut.LIGHT = { LX, LY, LZ }
local function both(nz: number): number
	return sqrt(nz * nz + 0.03) - 0.05
end
function Cut.light(nx: number, ny: number, nz: number): number
	return nx * LX + ny * LY + both(nz) * LZ
end

local function toHsl(value: number): (number, number, number)
	local r, g, b = Colour.split(value)
	r, g, b = r / 255, g / 255, b / 255
	local high, low = math.max(r, g, b), math.min(r, g, b)
	local l, d = (high + low) / 2, high - low
	if d < 1e-6 then
		return 0, 0, l
	end
	local s = d / (1 - abs(2 * l - 1) + 1e-9)
	local h
	if high == r then
		h = ((g - b) / d) % 6
	elseif high == g then
		h = (b - r) / d + 2
	else
		h = (r - g) / d + 4
	end
	return h * 60, math.min(s, 1), l
end
local function fromHsl(h: number, s: number, l: number): number
	local c = (1 - abs(2 * l - 1)) * s
	local at = (h % 360) / 60
	local q = c * (1 - abs(at % 2 - 1))
	local r, g, b = 0, 0, 0
	if at < 1 then
		r, g = c, q
	elseif at < 2 then
		r, g = q, c
	elseif at < 3 then
		g, b = c, q
	elseif at < 4 then
		g, b = q, c
	elseif at < 5 then
		r, b = q, c
	else
		r, b = c, q
	end
	local m = l - c / 2
	return Colour.rgb((r + m) * 255, (g + m) * 255, (b + m) * 255)
end
Cut.toHsl, Cut.fromHsl = toHsl, fromHsl

-- Shade is never grey: it goes the short way round the wheel towards violet, a little richer and darker; white gets a
-- clear lavender, yellow and skin a warm rose.
-- Skin: one step rosier, never brown or grey; the same step for every skin.
function Cut.skin(value: number): number
	local r, g, b = Colour.split(value)
	return Colour.rgb(r * 0.965, g * 0.84, b * 0.84)
end

local known: { [number]: number } = {}
function Cut.shade(value: number, depth: number?): number
	local d = depth or 1
	local key = value * 64 + floor(d * 16)
	local out = known[key]
	if out then
		return out
	end
	local h, s, l = toHsl(value)
	local strong = s * (1 - abs(2 * l - 1)) -- how much colour one really sees
	if l > 0.6 and strong < 0.17 then
		out = Colour.mix(value, 0xB7B2E8, math.min(1, 0.78 * d))
	elseif h >= 12 and h <= 75 then -- skin, gold, cream: towards red
		local pale = math.clamp((l - 0.55) / 0.35, 0, 1)
		out = fromHsl(h - (h - 4) * 0.42 * d, s * (1 - 0.3 * pale * d), l * (1 - (0.25 - 0.11 * pale) * d))
	else
		local goal = 262
		local turn = ((goal - h + 540) % 360) - 180
		local most = (if l > 0.66 then 14 else 24) * d -- bright pinks and mints stay themselves
		local low = l * (1 - (if l > 0.66 then 0.22 else 0.29) * d)
		local rich = s * (1 + 0.1 * d)
		if l > 0.6 then
			-- A pale colour keeps the strength one sees: with the same number it would turn into neon.
			local same = strong * (1 + 0.12 * d) / math.max(1 - abs(2 * low - 1), 0.05)
			rich += (same - rich) * math.clamp((l - 0.6) / 0.08, 0, 1)
		end
		out = fromHsl(h + math.clamp(turn, -most, most), math.min(1, rich), low)
	end
	known[key] = out
	return out
end

function Cut.lit(value: number, amount: number): number
	local h, s, l = toHsl(value)
	return Colour.mix(fromHsl(h, s, math.min(0.97, l + (1 - l) * 0.45)), 0xFFFFFF, amount)
end

-- For far away: every triangle is all light or all shade, nothing is cut.
local function whole(shape: Any, options: Any): Any
	local x, y, z, f, c = shape.x, shape.y, shape.z, shape.f, shape.c
	local level, depth = (options.level or 0.06) + 0.04, options.depth or 1
	local u, v, w = shape.u, shape.v, shape.w
	if not u then
		u, v, w = shape:Smooth()
	end
	for i = 1, #f, 3 do
		local a, b, d = f[i], f[i + 1], f[i + 2]
		local nx, ny, nz = (u[a] + u[b] + u[d]) / 3, (v[a] + v[b] + v[d]) / 3, (w[a] + w[b] + w[d]) / 3
		local light = nx * LX + ny * LY + both(nz) * LZ - level
		if options.drawn then
			light = -options.drawn(
				(x[a] + x[b] + x[d]) / 3,
				(y[a] + y[b] + y[d]) / 3,
				(z[a] + z[b] + z[d]) / 3,
				nx,
				ny,
				nz
			)
		elseif options.shade or options.lit then
			local px, py, pz = (x[a] + x[b] + x[d]) / 3, (y[a] + y[b] + y[d]) / 3, (z[a] + z[b] + z[d]) / 3
			light = if options.lit
				then options.lit(px, py, pz, nx, ny, nz, light)
				else light - options.shade(px, py, pz, nx, ny, nz)
		end
		if light < 0 then
			for j = i, i + 2 do
				c[j] = if options.tint then options.tint(c[j]) else Cut.shade(c[j], depth)
			end
		end
	end
	return shape
end

function Cut.tones(shape: Any, options: Any): Any
	options = options or {}
	if options.whole then
		return if (options.depth or 1) > 0 then whole(shape, options) else shape
	end
	local level, depth = options.level or 0.06, options.depth or 1
	local push, tint, own = options.shade, options.tint, options.lit
	local drawn = options.drawn
	if drawn then
		if options.fine ~= false then
			Cut.fine(shape, drawn, options.fine or 0.07, 0.015)
		end
		own = function(x, y, z, nx, ny, nz, _)
			return -drawn(x, y, z, nx, ny, nz)
		end
	end
	if depth > 0 then
		Cut.split(
			shape,
			function(x, y, z, nx, ny, nz)
				local light = nx * LX + ny * LY + both(nz) * LZ - level
				if own then
					return own(x, y, z, nx, ny, nz, light)
				end
				return if push then light - push(x, y, z, nx, ny, nz) else light
			end,
			nil,
			function(_, _, _, _, _, _, colour)
				return if tint then tint(colour) else Cut.shade(colour, depth)
			end
		)
	end
	local shine = options.shine or 0
	if shine > 0 then
		-- Between the eye of a viewer in front (or behind) and the light.
		local hx, hy, hz = 0.32, 0.72, 0.62
		local from = 1 - 0.09 * shine
		Cut.split(shape, function(x, y, z, nx, ny, nz)
			local light = nx * hx + ny * hy + both(nz) * hz - from
			return if push then light - math.max(0, push(x, y, z, nx, ny, nz)) else light
		end, function(_, _, _, _, _, _, colour)
			return Cut.lit(colour, 0.35)
		end)
	end
	return shape
end

--[[
	Cut.record: the same functions for a piece that is painted (Sheet). Nothing is cut: every rule is written down in
	shape.rules, in the space the shape has then, and asked for every pixel. Cut.play cuts what was written down after all.
]]
local record = {}
Cut.record = setmetatable(record, { __index = Cut })

local function note(shape: Any, rule: Any): Any
	local rules = shape.rules or {}
	shape.rules = rules
	table.insert(rules, rule)
	return shape
end

local function paint(what: any): any
	return if what == nil or type(what) == "function" then what else Colour.of(what)
end

function record.split(shape: Any, field: any, inside: any, outside: any, only: any?): Any
	return note(shape, { field = field, inside = paint(inside), outside = paint(outside), only = only })
end

function record.line(shape: Any, field: any, width: number, colour: any): Any
	return note(shape, { field = field, inside = paint(colour), half = width / 2 })
end

function record.fine(shape: Any): Any
	return shape
end

function Cut.play(shape: Any): Any
	local rules = shape.rules
	shape.rules = nil
	for _, rule in rules or {} do
		if rule.half then
			Cut.line(shape, rule.field, rule.half * 2, rule.inside)
		else
			Cut.split(shape, rule.field, rule.inside, rule.outside, rule.only)
		end
	end
	return shape
end

return Cut
