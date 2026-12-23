--!native
--!optimize 2
--[[
	Field: soft forms as distances. A field is a function (x, y, z) -> studs to its surface, below 0 inside. Fields are
	joined, cut and thickened like clay, and Skin puts one even net of triangles over the result: a body without seams, a
	jacket that lies exactly 0.05 over it, a hand whose fingers grow out of the palm.

	  ball(x, y, z, r)      egg(x, y, z, rx, ry, rz)      rod({ x, y, z }, { x, y, z }, r, r2, flat?)   round ends
	                        flat = { x, y, z, share }: pressed along that direction to so much of its thickness
	  box(x, y, z, hx, hy, hz, round)     half sizes
	  block(x, y, z, rx, ry, rz, side, plan?)   an egg with corners: 2 is the egg, 3 a jaw, 5 nearly a box; side as one
	                        sees it from the front, plan as one sees it from above (the same without it)
	  column(rows, round)   rows = { { y, half width, front, back, x?, z?, square? } } from below to above: a body, a skirt,
	                        a boot; front and back are how far it reaches to -Z and +Z; square: 2 round, 3 soft square
	  plane(nx, ny, nz, d)  below 0 where nx x + ny y + nz z < d
	  join(k, a, b, ...)    one form, with a fillet of about k where they meet (0 = a sharp one)
	  both(k, a, b, ...)    what is in all of them            cut(k, a, b)     a without b
	  grow(a, studs)        thicker (or a function of x, y, z for the studs)
	  shell(a, studs)       only a skin of that thickness, inside of the surface
	  put(a, CFrame)        the form somewhere else           flip(a)          mirrored left to right
	  pair(a)               the form and its mirror image     sway(a, fn)      fn(x, y, z) -> x, y, z before it is asked
]]

export type Field = (number, number, number) -> number
type Any = any

local Field = {}

local sqrt, abs, max, min, clamp = math.sqrt, math.abs, math.max, math.min, math.clamp

function Field.ball(cx: number, cy: number, cz: number, r: number): Field
	return function(x, y, z)
		local a, b, c = x - cx, y - cy, z - cz
		return sqrt(a * a + b * b + c * c) - r
	end
end

function Field.egg(cx: number, cy: number, cz: number, rx: number, ry: number, rz: number): Field
	local ax, ay, az = 1 / rx, 1 / ry, 1 / rz
	local bx, by, bz = ax * ax, ay * ay, az * az
	local small = min(rx, ry, rz)
	return function(x, y, z)
		local a, b, c = x - cx, y - cy, z - cz
		local k0 = sqrt(a * a * bx + b * b * by + c * c * bz)
		local k1 = sqrt(a * a * bx * bx + b * b * by * by + c * c * bz * bz)
		if k1 < 1e-6 then
			return -small
		end
		return k0 * (k0 - 1) / k1
	end
end

function Field.rod(a: Any, b: Any, r: number, r2: number?, flat: Any): Field
	local ax, ay, az = a[1], a[2], a[3]
	local dx, dy, dz = b[1] - ax, b[2] - ay, b[3] - az
	local long = max(dx * dx + dy * dy + dz * dz, 1e-9)
	local more = (r2 or r) - r
	local fx, fy, fz, press = 0, 0, 0, 0
	if flat then
		local size = sqrt(flat[1] ^ 2 + flat[2] ^ 2 + flat[3] ^ 2)
		fx, fy, fz = flat[1] / size, flat[2] / size, flat[3] / size
		press = 1 / flat[4] - 1
	end
	return function(x, y, z)
		local px, py, pz = x - ax, y - ay, z - az
		local t = clamp((px * dx + py * dy + pz * dz) / long, 0, 1)
		px, py, pz = px - dx * t, py - dy * t, pz - dz * t
		local thick = r + more * t
		if press == 0 then
			return sqrt(px * px + py * py + pz * pz) - thick
		end
		-- As if the space were stretched along the flat direction, then back to true studs.
		local d = (px * fx + py * fy + pz * fz) * press
		px, py, pz = px + fx * d, py + fy * d, pz + fz * d
		local far = sqrt(px * px + py * py + pz * pz)
		if far < 1e-6 then
			return -thick / (press + 1)
		end
		local lean = abs(px * fx + py * fy + pz * fz) / far
		return (far - thick) / (1 + press * lean)
	end
end

function Field.box(
	cx: number,
	cy: number,
	cz: number,
	hx: number,
	hy: number,
	hz: number,
	round: number?
): Field
	local r = min(round or 0, hx, hy, hz)
	local ix, iy, iz = hx - r, hy - r, hz - r
	return function(x, y, z)
		local a, b, c = abs(x - cx) - ix, abs(y - cy) - iy, abs(z - cz) - iz
		local p, q, s = max(a, 0), max(b, 0), max(c, 0)
		return sqrt(p * p + q * q + s * s) + min(max(a, b, c), 0) - r
	end
end

function Field.block(
	cx: number,
	cy: number,
	cz: number,
	rx: number,
	ry: number,
	rz: number,
	side: number,
	plan: number?
): Field
	local n, m, small = side, plan or side, min(rx, ry, rz)
	return function(x, y, z)
		local u, v, w = abs(x - cx) / rx, abs(y - cy) / ry, abs(z - cz) / rz
		local r = (u ^ m + w ^ m) ^ (1 / m)
		local far = (r ^ n + v ^ n) ^ (1 / n)
		if far < 1e-3 then
			return -small
		end
		-- How fast it grows here, so that the answer is studs near the surface.
		local out, up = far ^ (1 - n) * r ^ (n - 1), far ^ (1 - n) * v ^ (n - 1)
		if r > 1e-6 then
			out *= r ^ (1 - m)
		end
		local a, b, c = out * u ^ (m - 1) / rx, up / ry, out * w ^ (m - 1) / rz
		return (far - 1) / max(sqrt(a * a + b * b + c * c), 1e-6)
	end
end

-- A soft maximum: where a and b are within k of each other the edge between them is round.
local function smax(a: number, b: number, k: number): number
	if k <= 0 then
		return max(a, b)
	end
	local h = max(k - abs(a - b), 0) / k
	return max(a, b) + h * h * k * 0.25
end
local function smin(a: number, b: number, k: number): number
	if k <= 0 then
		return min(a, b)
	end
	local h = max(k - abs(a - b), 0) / k
	return min(a, b) - h * h * k * 0.25
end
Field.smax, Field.smin = smax, smin

--[[
	The rows as smooth curves over y: for every column of numbers the value at a height, without overshooting much.
]]
local function curve(ys: { number }, vs: { number }): (number) -> number
	local n = #ys
	return function(y: number): number
		if y <= ys[1] then
			return vs[1]
		elseif y >= ys[n] then
			return vs[n]
		end
		local i = 1
		while y > ys[i + 1] do
			i += 1
		end
		local y0, y1 = ys[i], ys[i + 1]
		local h = y1 - y0
		local t = (y - y0) / h
		local v0, v1 = vs[i], vs[i + 1]
		local m0 = if i > 1 then (v1 - vs[i - 1]) / (y1 - ys[i - 1]) else (v1 - v0) / h
		local m1 = if i < n - 1 then (vs[i + 2] - v0) / (ys[i + 2] - y0) else (v1 - v0) / h
		local t2, t3 = t * t, t * t * t
		return (2 * t3 - 3 * t2 + 1) * v0
			+ (t3 - 2 * t2 + t) * h * m0
			+ (3 * t2 - 2 * t3) * v1
			+ (t3 - t2) * h * m1
	end
end
Field.curve = curve

function Field.column(rows: { { number } }, round: number?): Field
	local ys, wide, front, back, cx, cz, square = {}, {}, {}, {}, {}, {}, {}
	local straight, plain = true, true
	for i, one in rows do
		ys[i], wide[i], front[i], back[i] = one[1], one[2], one[3], one[4] or one[3]
		cx[i], cz[i], square[i] = one[5] or 0, one[6] or 0, one[7] or 2
		straight = straight and cx[i] == 0 and cz[i] == 0
		plain = plain and square[i] == 2
	end
	local w, f, b = curve(ys, wide), curve(ys, front), curve(ys, back)
	local mx, mz, e = curve(ys, cx), curve(ys, cz), curve(ys, square)
	local low, high = ys[1], ys[#ys]
	local k = round or 0.1
	return function(x, y, z)
		local at = clamp(y, low, high)
		if not straight then
			x -= mx(at)
			z -= mz(at)
		end
		local rx = w(at)
		local rz = if z < 0 then f(at) else b(at)
		local p, q = abs(x) / rx, abs(z) / rz
		local side
		if plain then
			local k0 = sqrt(p * p + q * q)
			local k1 = sqrt(p * p / (rx * rx) + q * q / (rz * rz))
			side = if k1 < 1e-6 then -min(rx, rz) else k0 * (k0 - 1) / k1
		else
			local power = e(at)
			local sum = p ^ power + q ^ power
			local k0 = sum ^ (1 / power)
			if k0 < 1e-4 then
				side = -min(rx, rz)
			else
				-- The slope of k0, to make studs of it.
				local s = sum ^ (1 / power - 1)
				local gx, gz = p ^ (power - 1) * s / rx, q ^ (power - 1) * s / rz
				side = (k0 - 1) / max(sqrt(gx * gx + gz * gz), 1e-4)
			end
		end
		return smax(side, max(y - high, low - y), k)
	end
end

function Field.plane(nx: number, ny: number, nz: number, d: number): Field
	local size = sqrt(nx * nx + ny * ny + nz * nz)
	nx, ny, nz, d = nx / size, ny / size, nz / size, d / size
	return function(x, y, z)
		return nx * x + ny * y + nz * z - d
	end
end

function Field.join(k: number, ...: Field): Field
	local list = { ... }
	local count = #list
	if count == 2 then
		local a, b = list[1], list[2]
		return function(x, y, z)
			return smin(a(x, y, z), b(x, y, z), k)
		end
	end
	return function(x, y, z)
		local best = list[1](x, y, z)
		for i = 2, count do
			best = smin(best, list[i](x, y, z), k)
		end
		return best
	end
end

function Field.both(k: number, ...: Field): Field
	local list = { ... }
	local count = #list
	return function(x, y, z)
		local best = list[1](x, y, z)
		for i = 2, count do
			best = smax(best, list[i](x, y, z), k)
		end
		return best
	end
end

function Field.cut(k: number, a: Field, b: Field): Field
	return function(x, y, z)
		return smax(a(x, y, z), -b(x, y, z), k)
	end
end

function Field.grow(a: Field, studs: Any): Field
	if type(studs) == "function" then
		return function(x, y, z)
			return a(x, y, z) - studs(x, y, z)
		end
	end
	return function(x, y, z)
		return a(x, y, z) - studs
	end
end

function Field.shell(a: Field, studs: number): Field
	return function(x, y, z)
		local d = a(x, y, z)
		return max(d, -d - studs)
	end
end

function Field.put(a: Field, place: CFrame): Field
	local px, py, pz, xx, yx, zx, xy, yy, zy, xz, yz, zz = place:Inverse():GetComponents()
	return function(x, y, z)
		return a(px + xx * x + yx * y + zx * z, py + xy * x + yy * y + zy * z, pz + xz * x + yz * y + zz * z)
	end
end

function Field.flip(a: Field): Field
	return function(x, y, z)
		return a(-x, y, z)
	end
end

function Field.pair(a: Field): Field
	return function(x, y, z)
		return min(a(x, y, z), a(-x, y, z))
	end
end

function Field.sway(a: Field, fn: (number, number, number) -> (number, number, number)): Field
	return function(x, y, z)
		return a(fn(x, y, z))
	end
end

return Field
