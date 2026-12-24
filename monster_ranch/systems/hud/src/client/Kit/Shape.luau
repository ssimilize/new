--!native
--[[
	Shape: what is cut out of cloth, as distances. Pure Luau. Everything in points, y down, from the top left corner.

		Shape.rect(w, h, round, seed?)     cut by hand: no side is quite straight, no corner like the other
		Shape.disc(side)                   a round one
		Shape.toggle(w, h)                 a long button
		Shape.tag(w, h, seed?)             a woven label: both ends folded under
		Shape.pennant(w, h)                straight on top, a soft point below
		Shape.ribbon(w, h)                 it hangs, its end cut like a swallow's tail
		Shape.line(points, w, h)           no piece: a line to sew along (look.kind "thread")
		Shape.mask(cells, side, size)      any outline: a square of side x side numbers 0 to 1, how much of a cell is covered

		shape.w, shape.h
		shape.dist(x, y) -> d, gx, gy      distance to the edge, negative inside; (gx, gy) points outward
		shape.walk(inset) -> { x, y, x, y ... }    once around, `inset` inside the edge, a point every STEP
]]

local Shape = { STEP = 1.5 }

local STEP = Shape.STEP
local FAR = 1e9
local sqrt, abs, max, min, sin, cos, floor, pi =
	math.sqrt, math.abs, math.max, math.min, math.sin, math.cos, math.floor, math.pi

export type Shape = {
	w: number,
	h: number,
	dist: (number, number) -> (number, number, number),
	walk: (number) -> { number },
}

-- The corners one after the other, each with its own radius: top left, top right, bottom right, bottom left.
local function box(w: number, h: number, r: { number }, wave: number, seed: number): Shape
	local a, b, c, d = seed * 1.7 % 6.28, seed * 2.9 % 6.28, seed * 4.3 % 6.28, seed * 5.1 % 6.28
	-- A hand with scissors: long soft waves, a different one on each side.
	local function wander(x: number, y: number): number
		return wave * (sin(x * 0.055 + a) * 0.6 + sin(y * 0.07 + b) * 0.6 + sin((x - y) * 0.031 + c) * 0.7)
	end
	local function dist(x: number, y: number): (number, number, number)
		local px, py = x - w / 2, y - h / 2
		local right, low = px > 0, py > 0
		local round = if low then (if right then r[3] else r[4]) else (if right then r[2] else r[1])
		local qx, qy = abs(px) - w / 2 + round, abs(py) - h / 2 + round
		local sx, sy = if right then 1 else -1, if low then 1 else -1
		if qx > 0 and qy > 0 then
			local long = sqrt(qx * qx + qy * qy)
			return long - round + wander(x, y), qx / long * sx, qy / long * sy
		elseif qx > qy then
			return qx - round + wander(x, y), sx, 0
		end
		return qy - round + wander(x, y), 0, sy
	end
	local function walk(inset: number): { number }
		local out = {}
		local function add(x: number, y: number)
			local much = wander(x, y)
			local _, gx, gy = dist(x, y)
			table.insert(out, x - gx * much)
			table.insert(out, y - gy * much)
		end
		local function side(x0: number, y0: number, x1: number, y1: number)
			local long = sqrt((x1 - x0) ^ 2 + (y1 - y0) ^ 2)
			local steps = max(1, floor(long / STEP + 0.5))
			for i = 0, steps - 1 do
				add(x0 + (x1 - x0) * i / steps, y0 + (y1 - y0) * i / steps)
			end
		end
		local function bend(cx: number, cy: number, radius: number, from: number)
			local steps = max(1, floor(radius * pi / 2 / STEP + 0.5))
			for i = 0, steps - 1 do
				local turn = from + i / steps * pi / 2
				add(cx + cos(turn) * radius, cy + sin(turn) * radius)
			end
		end
		local k = {}
		for i = 1, 4 do
			k[i] = max(r[i], inset + 0.5)
		end
		side(k[1], inset, w - k[2], inset)
		bend(w - k[2], k[2], k[2] - inset, -pi / 2)
		side(w - inset, k[2], w - inset, h - k[3])
		bend(w - k[3], h - k[3], k[3] - inset, 0)
		side(w - k[3], h - inset, k[4], h - inset)
		bend(k[4], h - k[4], k[4] - inset, pi / 2)
		side(inset, h - k[4], inset, k[1])
		bend(k[1], k[1], k[1] - inset, pi)
		return out
	end
	local _ = d
	return { w = w, h = h, dist = dist, walk = walk }
end

function Shape.rect(w: number, h: number, round: number, seed: number?): Shape
	local s = seed or 1
	local most = min(w, h) / 2
	local function corner(i: number): number
		return min(most, round * (0.86 + 0.34 * abs(sin(s * 3.7 + i * 2.1))))
	end
	return box(w, h, { corner(1), corner(2), corner(3), corner(4) }, if most > 14 then 0.75 else 0.4, s)
end

function Shape.disc(side: number): Shape
	local r = side / 2
	local shape: any = box(side, side, { r, r, r, r }, 0, 1)
	shape.round = true
	return shape
end

function Shape.toggle(w: number, h: number): Shape
	local r = min(w, h) / 2
	return box(w, h, { r, r * 0.92, r, r * 0.95 }, 0.25, 2)
end

function Shape.tag(w: number, h: number, seed: number?): Shape
	return box(w, h, { 3, 3, 3, 3 }, 0.3, seed or 1)
end

-- A ribbon that hangs: straight sides, its end cut like the tail of a swallow.
function Shape.ribbon(w: number, h: number): Shape
	local tail = w * 0.36
	local slope = tail / (w / 2) -- the cut rises towards the middle
	local norm = 1 / sqrt(1 + slope * slope)
	local function dist(x: number, y: number): (number, number, number)
		local px = x - w / 2
		local side = if px > 0 then 1 else -1
		local d, gx, gy = abs(px) - w / 2, side, 0
		if -y > d then
			d, gx, gy = -y, 0, -1
		end
		local low = (y - (h - tail + abs(px) * slope)) * norm
		if low > d then
			d, gx, gy = low, -side * slope * norm, norm
		end
		return d, gx, gy
	end
	local function walk(inset: number): { number }
		local out = {}
		local function side(x0: number, y0: number, x1: number, y1: number)
			local steps = max(1, floor(sqrt((x1 - x0) ^ 2 + (y1 - y0) ^ 2) / STEP + 0.5))
			for i = 0, steps - 1 do
				table.insert(out, x0 + (x1 - x0) * i / steps)
				table.insert(out, y0 + (y1 - y0) * i / steps)
			end
		end
		local up = inset / norm
		local a, b = inset, w - inset
		local foot = h - inset * slope - up
		side(a, inset, b, inset)
		side(b, inset, b, foot)
		side(b, foot, w / 2, h - tail - up)
		side(w / 2, h - tail - up, a, foot)
		side(a, foot, a, inset)
		return out
	end
	return { w = w, h = h, dist = dist, walk = walk }
end

-- A pennant: straight on top, a soft point below.
function Shape.pennant(w: number, h: number): Shape
	local cut = h * 0.34
	local slope = cut / (w / 2)
	local norm = 1 / sqrt(1 + slope * slope)
	local function dist(x: number, y: number): (number, number, number)
		local px = x - w / 2
		local side = if px > 0 then 1 else -1
		local d, gx, gy = abs(px) - w / 2, side, 0
		if -y > d then
			d, gx, gy = -y, 0, -1
		end
		-- the two lower sides meet in a round point
		local round = 7
		local low = (y - (h - sqrt(px * px * slope * slope + round * round) + round * 0.4)) * norm
		if low > d then
			d, gx, gy = low, side * slope * norm, norm
		end
		return d, gx, gy
	end
	local function walk(inset: number): { number }
		local out = {}
		local function foot(x: number): number
			local px = x - w / 2
			return h - sqrt(px * px * slope * slope + 49) + 2.8 - inset / norm
		end
		for i = 0, floor((w - inset * 2) / STEP) do
			table.insert(out, inset + i * STEP)
			table.insert(out, inset)
		end
		for i = 0, floor((foot(w - inset) - inset) / STEP) do
			table.insert(out, w - inset)
			table.insert(out, inset + i * STEP)
		end
		for i = 0, floor((w - inset * 2) / STEP) do
			table.insert(out, w - inset - i * STEP)
			table.insert(out, foot(w - inset - i * STEP))
		end
		for i = floor((foot(inset) - inset) / STEP), 1, -1 do
			table.insert(out, inset)
			table.insert(out, inset + i * STEP)
		end
		return out
	end
	return { w = w, h = h, dist = dist, walk = walk }
end

-- A corner to hold a photo: which = 1 upper left, 2 upper right, 3 lower right, 4 lower left.
function Shape.corner(side: number, which: number): Shape
	local right, low = which == 2 or which == 3, which >= 3
	local half = sqrt(0.5)
	local function dist(x: number, y: number): (number, number, number)
		local u, v = if right then side - x else x, if low then side - y else y
		local sx, sy = if right then -1 else 1, if low then -1 else 1
		local slant = (u + v - side) * half
		if -u > slant and -u > -v then
			return -u, -sx, 0
		elseif -v > slant then
			return -v, 0, -sy
		end
		return slant, half * sx, half * sy
	end
	local function walk(inset: number): { number }
		local out = {}
		local far = side - inset * (1 + 2 * half) -- where the slanted seam meets the straight ones
		local steps = max(1, floor((far - inset) / STEP))
		local function add(u: number, v: number)
			table.insert(out, if right then side - u else u)
			table.insert(out, if low then side - v else v)
		end
		for i = 0, steps - 1 do
			add(inset + (far - inset) * i / steps, inset)
		end
		for i = 0, steps - 1 do
			local s = i / steps
			add(far + (inset - far) * s, inset + (far - inset) * s)
		end
		for i = 0, steps - 1 do
			add(inset, far + (inset - far) * i / steps)
		end
		return out
	end
	return { w = side, h = side, dist = dist, walk = walk }
end

-- A line to sew along, not a piece: x, y, x, y ... close together. w, h: the box around it.
function Shape.line(points: { number }, w: number, h: number): any
	return {
		w = w,
		h = h,
		open = true,
		dist = function()
			return FAR, 0, -1
		end,
		walk = function()
			return points
		end,
	}
end

-- ─── Any outline ─────────────────────────────────────────────────────────────────────

-- Squared distances along one line (Felzenszwalb and Huttenlocher): exact, and in one pass.
local function line(f: { number }, n: number, d: { number }, v: { number }, z: { number })
	local k = 1
	v[1], z[1], z[2] = 1, -FAR, FAR
	for q = 2, n do
		local s
		while true do
			local p = v[k]
			s = ((f[q] + q * q) - (f[p] + p * p)) / (2 * q - 2 * p)
			if s <= z[k] and k > 1 then
				k -= 1
			else
				break
			end
		end
		k += 1
		v[k], z[k], z[k + 1] = q, s, FAR
	end
	k = 1
	for q = 1, n do
		while z[k + 1] < q do
			k += 1
		end
		local p = v[k]
		d[q] = (q - p) * (q - p) + f[p]
	end
end

local function spread(grid: { number }, n: number)
	local f, d, v, z = table.create(n, 0), table.create(n, 0), table.create(n, 0), table.create(n + 1, 0)
	for x = 1, n do
		for y = 1, n do
			f[y] = grid[(y - 1) * n + x]
		end
		line(f, n, d, v, z)
		for y = 1, n do
			grid[(y - 1) * n + x] = d[y]
		end
	end
	for y = 1, n do
		for x = 1, n do
			f[x] = grid[(y - 1) * n + x]
		end
		line(f, n, d, v, z)
		for x = 1, n do
			grid[(y - 1) * n + x] = d[x]
		end
	end
end

function Shape.mask(cells: { number }, side: number, size: number): Shape
	local n = side + 8 -- air around it, so the line outside has a distance too
	local out, into = table.create(n * n, FAR), table.create(n * n, 0)
	for y = 0, side - 1 do
		for x = 0, side - 1 do
			local cover = cells[y * side + x + 1]
			local i = (y + 4) * n + x + 5
			if cover >= 1 then
				out[i], into[i] = 0, FAR
			elseif cover > 0 then -- the edge runs through this cell
				local a, b = max(0, 0.5 - cover), max(0, cover - 0.5)
				out[i], into[i] = a * a, b * b
			end
		end
	end
	spread(out, n)
	spread(into, n)
	local unit = size / side
	local field = table.create(n * n, 0)
	for i = 1, n * n do
		field[i] = (sqrt(out[i]) - sqrt(into[i])) * unit
	end
	-- Rounded a little: a needle cannot follow every hair.
	for _ = 1, 2 do
		local soft = table.clone(field)
		for y = 1, n - 2 do
			for x = 2, n - 1 do
				local i = y * n + x
				soft[i] = (
					field[i] * 4
					+ (field[i - 1] + field[i + 1] + field[i - n] + field[i + n]) * 2
					+ field[i - n - 1]
					+ field[i - n + 1]
					+ field[i + n - 1]
					+ field[i + n + 1]
				) / 16
			end
		end
		field = soft
	end
	local function at(x: number, y: number): number
		local u, v = x / unit + 3.5, y / unit + 3.5
		local more = 0
		if u < 0 or v < 0 or u > n - 1.001 or v > n - 1.001 then
			local cu, cv = math.clamp(u, 0, n - 1.001), math.clamp(v, 0, n - 1.001)
			more = (abs(u - cu) + abs(v - cv)) * unit
			u, v = cu, cv
		end
		local i, j = floor(u), floor(v)
		local fx, fy = u - i, v - j
		local k = j * n + i + 1
		local top = field[k] + (field[k + 1] - field[k]) * fx
		local low = field[k + n] + (field[k + n + 1] - field[k + n]) * fx
		return top + (low - top) * fy + more
	end
	local function dist(x: number, y: number): (number, number, number)
		local d = at(x, y)
		local gx, gy = at(x + unit, y) - at(x - unit, y), at(x, y + unit) - at(x, y - unit)
		local long = sqrt(gx * gx + gy * gy)
		if long < 1e-6 then
			return d, 0, 0
		end
		return d, gx / long, gy / long
	end
	-- The longest line at this depth: marching squares, then the pieces joined.
	local function walk(inset: number): { number }
		local after: { [number]: { number } } = {}
		local where: { [number]: { number } } = {}
		local function key(x: number, y: number, down: boolean): number
			return (y * n + x) * 2 + (if down then 1 else 0)
		end
		local function value(x: number, y: number): number
			return field[y * n + x + 1] + inset
		end
		local function cross(x: number, y: number, down: boolean): number
			local id = key(x, y, down)
			if not where[id] then
				local a, b = value(x, y), if down then value(x, y + 1) else value(x + 1, y)
				local u = a / (a - b)
				where[id] =
					{ (x + (if down then 0 else u) - 3.5) * unit, (y + (if down then u else 0) - 3.5) * unit }
			end
			return id
		end
		local function join(a: number, b: number)
			after[a] = after[a] or {}
			after[b] = after[b] or {}
			table.insert(after[a], b)
			table.insert(after[b], a)
		end
		for y = 0, n - 2 do
			for x = 0, n - 2 do
				local cuts = {}
				local a, b, c, d =
					value(x, y) < 0, value(x + 1, y) < 0, value(x + 1, y + 1) < 0, value(x, y + 1) < 0
				if a ~= b then
					table.insert(cuts, cross(x, y, false))
				end
				if b ~= c then
					table.insert(cuts, cross(x + 1, y, true))
				end
				if c ~= d then
					table.insert(cuts, cross(x, y + 1, false))
				end
				if d ~= a then
					table.insert(cuts, cross(x, y, true))
				end
				for i = 1, #cuts - 1, 2 do
					join(cuts[i], cuts[i + 1])
				end
			end
		end
		local best, seen = {}, {}
		for start in after do
			if not seen[start] then
				local path, now = {}, start
				while now and not seen[now] do
					seen[now] = true
					table.insert(path, where[now][1])
					table.insert(path, where[now][2])
					local nextOne = nil
					for _, other in after[now] do
						if not seen[other] then
							nextOne = other
							break
						end
					end
					now = nextOne
				end
				if #path > #best then
					best = path
				end
			end
		end
		return best
	end
	return { w = size, h = size, dist = dist, walk = walk }
end

return Shape
