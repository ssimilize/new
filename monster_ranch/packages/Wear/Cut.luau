--!native
--!optimize 2
--[[
	Cut: crisp lines on a shape that keeps its smooth normals (Shape.Split forgets given ones where it cuts).

		Cut.split(shape, field, inside, outside)   as Shape.Split: field(x, y, z, nx, ny, nz) is above 0 inside; inside and
		                            outside are a colour, function(x, y, z, nx, ny, nz, colour) -> colour, or nil
		Cut.line(shape, field, width, colour)      a line of that width, in studs, where the field is 0. The field should
		                            grow by about 1 a stud
		Cut.off(shape, field)       leaves out what is inside
		Cut.mirror(shape)           left to right, normals and all
		Cut.tones(shape, options)   the painted light of the hero: two flat tones and one highlight, hard edges
		    light (default 0xRRGGBB rule below), level = where the shade begins (0.06), depth = how dark (1 = usual, 0 = none),
		    shine = 0..1 size of the highlight (0 = none), shade = function(x, y, z, nx, ny, nz) -> number: pushes a place into
	    the shade (above 0) or out of it, lit = function(x, y, z, nx, ny, nz, light) -> number: decides by itself, above 0 is
	    lit; both must run evenly, a jump makes a saw of the edge; tint = function(colour) -> colour for the shade
		Cut.shade(colour, depth) -> colour         the shade of a colour, the way a cartoonist picks it
]]

local Shape = require(script.Parent.Parent.Shape)

type Any = any

local Cut = {}

local floor, sqrt, abs = math.floor, math.sqrt, math.abs
local Colour = Shape.Colour
local BIG = 1048576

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

-- Cuts all triangles along the 0 of the field; gives per triangle whether it is inside.
local function along(shape: Any, field: any): { boolean }
	settle(shape)
	local corners = shape:Corners()
	local x, y, z, f, c = shape.x, shape.y, shape.z, shape.f, shape.c
	local id, of, nx, ny, nz = corners.id, corners.v, corners.x, corners.y, corners.z
	local each = table.create(#of, 0)
	for m = 1, #of do
		local n = of[m]
		each[m] = field(x[n], y[n], z[n], nx[m], ny[m], nz[m])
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
	local u, v, w = shape.u, shape.v, shape.w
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
					local n = shape:Vertex(
						x[a] + (x[b] - x[a]) * t,
						y[a] + (y[b] - y[a]) * t,
						z[a] + (z[b] - z[a]) * t
					)
					cuts[key], shares[key] = n, t
					local la = u[a] * u[a] + v[a] * v[a] + w[a] * w[a]
					local lb = u[b] * u[b] + v[b] * v[b] + w[b] * w[b]
					if la > 0.01 and lb > 0.01 then
						local px, py, pz =
							u[a] + (u[b] - u[a]) * t, v[a] + (v[b] - v[a]) * t, w[a] + (w[b] - w[a]) * t
						local size = sqrt(px * px + py * py + pz * pz)
						if size > 1e-6 then
							u[n], v[n], w[n] = px / size, py / size, pz / size
						end
					end
				end
			end
		end
	end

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

local function fill(shape: Any, side: { boolean }, which: boolean, what: any)
	if what == nil then
		return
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
	for t = 1, #side do
		if side[t] == which then
			for i = t * 3 - 2, t * 3 do
				local n, m = f[i], id[i]
				c[i] = what(x[n], y[n], z[n], nx[m], ny[m], nz[m], c[i])
			end
		end
	end
end

function Cut.split(shape: Any, field: any, inside: any, outside: any): Any
	Shape.Rest()
	local side = along(shape, field)
	fill(shape, side, true, inside)
	fill(shape, side, false, outside)
	return shape
end

function Cut.line(shape: Any, field: any, width: number, colour: any): Any
	local half = width / 2
	-- One side after the other: a line thinner than a triangle would be missed in one go.
	Cut.split(shape, function(x, y, z, nx, ny, nz)
		return field(x, y, z, nx, ny, nz) - half
	end)
	return Cut.split(shape, function(x, y, z, nx, ny, nz)
		local d = field(x, y, z, nx, ny, nz)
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
		if options.shade or options.lit then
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

return Cut
