--!native
--!optimize 2
--[[
	Flow: how smooth hair is painted, the same for a cap in one piece (Fan) and for single locks (Mane.clean). Long lines that
	swell and run out, some strong, some a breath; between them slips of a second tone; one or two threads of light; and
	around the whole head one ring of light with a smooth upper edge and a jagged lower one, as drawn hair has it.

		Flow.set(seed, many) -> rows          where the lines of one lock run; the same seed, the same lines
		Flow.lines(rows, q, p, half, long) -> studs inside of the nearest line
		Flow.slips(rows, q, p, half, long)    Flow.threads(rows, q, p, half, long)
		                 q = -1 .. 1 across the lock, p = 0 .. 1 along it, half = its half width there, long = its length, studs
		Flow.many(width) -> how many lines a lock of that width wants
		Flow.ring(w, { at = 52, wide = 6, teeth = 9, part = turn?, gap = 10 }) -> field, core      two fields (x, y, z) for the
		                 rules of a shape, in degrees up the head: the ring and the brighter heart of it
		Flow.pull(knots, { many = 28, ring = 42, wide = 7 }) -> line, slip, thread, ring, heart      hair drawn tight to one or
		                 two knots (unit vectors from the middle of the head): the same lines, all running to the nearest knot,
		                 and a ring of light around it. Fields of (a, b, c, nx, ny, nz), measured from the middle of the head
]]

local Flow = {}

local sin, abs, sqrt, max, min, floor, rad, deg, atan2 =
	math.sin, math.abs, math.sqrt, math.max, math.min, math.floor, math.rad, math.deg, math.atan2
local PI = math.pi

function Flow.many(width: number): number
	return math.clamp(floor(width / 0.19 + 0.35), 0, 6)
end

function Flow.set(seed: number, many: number): any
	local rows = {}
	for i = 1, many do
		local x = (seed * 0.618034 + i * 0.381966) % 1
		local y = (seed * 0.754878 + i * 0.569840) % 1
		rows[i] = {
			-0.86 + 1.72 * (i - 0.5) / many + (x - 0.5) * 0.7 / many, -- where across
			0.02 + 0.2 * y, -- from
			0.6 + 0.34 * x, -- to
			if (i + floor(seed)) % 2 == 0 then 0.0125 else 0.0062, -- how thick
			0.05 * (y - 0.5), -- how far it swings
			(x * 7) % PI,
			0.05 * abs(y - 0.5), -- the same without its sign
		}
	end
	return rows
end

-- The largest of all lines: above 0 inside, below it the distance to the nearest.
function Flow.lines(rows: any, q: number, p: number, half: number, long: number): number
	local best = -0.5
	for i = 1, #rows do
		local row = rows[i]
		local near = (row[7] - abs(q - row[1])) * half
		if near < -0.02 then
			-- Far from it: a distance that is never too long will do, and costs nothing.
			if near > best then
				best = near
			end
			continue
		end
		local a, b = row[2], row[3]
		local t = (p - a) / (b - a)
		local off = abs(q - row[1] - row[5] * sin(p * 6 + row[6])) * half
		local d = if t <= 0
			then -max((a - p) * long, off)
			elseif t >= 1 then -max((p - b) * long, off)
			else row[4] * sin(PI * t ^ 0.7) ^ 0.7 - off
		if d > best then
			best = d
		end
	end
	return best
end

-- Slips of shade: on the dark side of every strong line, as if the lock beside it lay a little higher.
function Flow.slips(rows: any, q: number, p: number, half: number, long: number): number
	local best = -0.5
	for i = 1, #rows do
		local row = rows[i]
		local near = (row[7] - abs(q - row[1])) * half
		if row[4] > 0.01 and near < -0.09 then
			if near > best then
				best = near
			end
		elseif row[4] > 0.01 then
			local a, b = row[2], row[3] - 0.08
			local t = (p - a) / (b - a)
			local x = (q - row[1] - row[5] * sin(p * 6 + row[6])) * half
			local d
			if t <= 0 or t >= 1 then
				d = -max(max(a - p, p - b) * long, abs(x))
			else
				-- Its one edge is the line itself, the other swells.
				local broad = 0.075 * sin(PI * t ^ 1.3)
				d = min(broad + x, 0.004 - x)
			end
			if d > best then
				best = d
			end
		end
	end
	return best
end

function Flow.threads(rows: any, q: number, p: number, half: number, long: number): number
	local best = -0.5
	for i = 1, #rows do
		local row = rows[i]
		local near = (row[7] + 0.3 / #rows - abs(q - row[1])) * half
		if row[4] < 0.01 and near < -0.02 then
			if near > best then
				best = near
			end
		elseif row[4] < 0.01 then
			local a, b = row[2] + 0.14, row[3] - 0.12
			local t = (p - a) / (b - a)
			local off = abs(q - row[1] - 0.3 / #rows - row[5] * sin(p * 6 + row[6])) * half
			local d = if t <= 0 or t >= 1
				then -max(max(a - p, p - b) * long, off)
				else 0.0085 * sin(PI * t) - off
			if d > best then
				best = d
			end
		end
	end
	return best
end

function Flow.ring(w: any, options: any?): (any, any)
	local o: any = options or {}
	local HEAD = w.M.head
	local HX, HY, HZ = HEAD.X, HEAD.Y, HEAD.Z
	local at, wide, teeth = o.at or 52, o.wide or 6, o.teeth or 9
	local part, gap = o.part, o.gap or 10
	local LOW, HIGH = wide + teeth + 5.1, wide + 2.8 -- no point of it is lower or higher
	local function band(up: number, turn: number, share: number): number
		-- It hangs a little lower at the sides and is never equally broad.
		local a = rad(turn)
		local middle = at - 3.5 * sin(a) ^ 2 + 1.6 * sin(3 * a + 0.8)
		local half = wide * share * (0.66 + 0.34 * sin(2 * a + 1.1) * sin(5 * a))
		if part then
			local d = abs((turn - part + 180) % 360 - 180)
			half *= math.clamp((d - gap * 0.4) / gap, 0, 1)
		end
		if half <= 0.2 then
			return -3
		end
		-- The lower edge: every strand ends in a point of its own length.
		local cell = turn / 7.5 + 0.25 * sin(3 * a)
		local n = floor(cell)
		local v = cell - n
		local long = teeth * share * (0.25 + 0.75 * ((n * 0.618034) % 1))
		local point = 1 - abs(v * 2 - 1)
		local low = middle - half - long * point ^ 1.4
		-- The upper one: smooth, with a small step now and then.
		local high = middle + half + 1.2 * ((floor(cell / 2) * 0.381966) % 1)
		return min(high - up, (up - low) * 0.6)
	end
	local function field(share: number, drop: number): any
		return function(x: number, y: number, z: number, nx: number, ny: number, nz: number): number
			x, y, z = x - HX, y - HY, z - HZ
			local flat = sqrt(x * x + z * z)
			local far = sqrt(flat * flat + y * y)
			-- Only on what lies on the head and looks outwards; most of the hair is neither, and is done with here.
			local on = min(((nx * x + ny * y + nz * z) / far - 0.2) * 0.3, 2.05 - far)
			local studs = rad(1) * far
			local up = deg(atan2(y, flat)) + drop
			local near = max(at - LOW - up, up - at - HIGH) * studs * 0.6
			if near > 0.05 or on < -0.05 then
				return min(on, -near)
			end
			return min(band(up, deg(atan2(x, -z)), share) * studs, on)
		end
	end
	return field(1, 0), field(0.42, -1.4)
end

function Flow.pull(knots: { Vector3 }, options: any?): (any, any, any, any, any)
	local o: any = options or {}
	local many, ring, wide = o.many or 28, o.ring or 42, o.wide or 7
	local axes = {}
	for i, k in knots do
		local side = if abs(k.Y) < 0.9 then Vector3.yAxis else Vector3.xAxis
		local u = (side - k * side:Dot(k)).Unit
		axes[i] = { k, u, k:Cross(u), i * 7 }
	end
	-- Where one is, seen from the nearest knot: how far, which strand, how far beside its middle (studs), how broad it is.
	local function place(a: number, b: number, c: number): (number, number, number, number, number)
		local far = sqrt(a * a + b * b + c * c)
		local best, most = nil, -9
		for _, one in axes do
			local k = one[1]
			local much = a * k.X + b * k.Y + c * k.Z
			if much > most then
				best, most = one, much
			end
		end
		local u, v = best[2], best[3]
		local x, y = a * u.X + b * u.Y + c * u.Z, a * v.X + b * v.Y + c * v.Z
		local flat = sqrt(x * x + y * y)
		local cell = atan2(y, x) / (2 * PI) * many
		local n = floor(cell)
		local broad = flat * 2 * PI / many
		return deg(atan2(flat, most)), n + best[4], (cell - n - 0.5) * broad, broad, far
	end
	local function look(n: number): (number, number)
		return (n * 0.618034) % 1, (n * 0.754878) % 1
	end
	local function line(a: number, b: number, c: number): number
		local d, n, off, broad = place(a, b, c)
		local x, y = look(n)
		local from, to = 14 + 14 * y, 62 + 52 * x
		local t = (d - from) / (to - from)
		off = abs(off - (x - 0.5) * 0.55 * broad)
		if t <= 0 or t >= 1 then
			return -max(max(from - d, d - to) * 0.02, off)
		end
		return (if n % 2 == 0 then 0.013 else 0.0065) * sin(PI * t ^ 0.7) ^ 0.7 - off
	end
	local function slip(a: number, b: number, c: number): number
		local d, n, off, broad = place(a, b, c)
		local x, y = look(n)
		local from, to = 14 + 14 * y, 56 + 50 * x
		local t = (d - from) / (to - from)
		off -= (x - 0.5) * 0.55 * broad
		if n % 2 ~= 0 then
			return -max(broad * 0.5 - abs(off), 0.004)
		elseif t <= 0 or t >= 1 then
			return -max(max(from - d, d - to) * 0.02, abs(off))
		end
		return min(min(0.08, broad * 0.4) * sin(PI * t ^ 1.3) + off, 0.004 - off)
	end
	local function thread(a: number, b: number, c: number): number
		local d, n, off, broad = place(a, b, c)
		local x, y = look(n + 3)
		local from, to = 20 + 20 * y, 52 + 40 * x
		local t = (d - from) / (to - from)
		off = abs(off - (0.24 - 0.4 * y) * broad)
		if n % 2 == 0 or t <= 0 or t >= 1 then
			return -max(off, 0.004)
		end
		return 0.0085 * sin(PI * t) - off
	end
	local function light(share: number, drop: number): any
		return function(a: number, b: number, c: number, _: number, ny: number): number
			local d, n, off, broad, far = place(a, b, c)
			local studs = rad(1) * far
			local half = wide * share
			-- Smooth towards the knot, points away from it; only where the lamp reaches.
			local x = (n * 0.618034) % 1
			local point = 1 - min(abs(off) / broad * 2, 1)
			local high = ring + half + 2.2 * half * (0.25 + 0.75 * x) * point ^ 1.4
			local low = ring - half + drop
			return min((d - low) * studs, (high - d) * studs * 0.6, (b / far - 0.02) * 0.6, (ny + 0.1) * 0.3)
		end
	end
	return line, slip, thread, light(1, 0), light(0.42, 0)
end

-- The same, laid of wool: threads as thick as a finger that all run to the nearest knot, a new one squeezed in wherever there is room.
-- groove = the dark between two of them, fluff = the twist of the thread, lit = the light on every turn of it.
function Flow.wool(knots: { Vector3 }, options: any?): (any, any, any, any)
	local o: any = options or {}
	local thick, turnLong = o.thick or 0.115, o.twist or 0.15
	local axes = {}
	for i, k in knots do
		local side = if abs(k.Y) < 0.9 then Vector3.yAxis else Vector3.xAxis
		local u = (side - k * side:Dot(k)).Unit
		axes[i] = { k, u, k:Cross(u) }
	end
	-- How far it is to the middle of the thread (studs), how broad that one is, how far along it, which one.
	local function place(a: number, b: number, c: number): (number, number, number, number)
		local far = sqrt(a * a + b * b + c * c)
		local best, most = axes[1], -9
		for _, one in axes do
			local much = a * one[1].X + b * one[1].Y + c * one[1].Z
			if much > most then
				best, most = one, much
			end
		end
		local u, v = best[2], best[3]
		local x, y = a * u.X + b * u.Y + c * u.Z, a * v.X + b * v.Y + c * v.Z
		local flat = sqrt(x * x + y * y)
		-- Twice as many as soon as they would be too broad.
		local many = 14
		while flat * 2 * PI / many > thick * 1.45 and many < 112 do
			many *= 2
		end
		local cell = atan2(y, x) / (2 * PI) * many
		local n = floor(cell)
		local broad = flat * 2 * PI / many
		return (cell - n - 0.5) * broad, broad, atan2(flat, most) * far, n
	end
	local function groove(a: number, b: number, c: number): number
		local off, broad = place(a, b, c)
		return abs(off) - broad * 0.5 + 0.012
	end
	local function shade(a: number, b: number, c: number): number
		local off, broad = place(a, b, c)
		return -off - broad * 0.16
	end
	local function stroke(share: number, wide: number): any
		return function(a: number, b: number, c: number): number
			local off, broad, long, n = place(a, b, c)
			local t = (long + off * 0.75) / turnLong + n * 0.37 + share
			t = abs(t - floor(t) - 0.5) * turnLong
			return min(wide - t, broad * 0.36 - abs(off))
		end
	end
	return groove, shade, stroke(0, 0.011), stroke(0.5, 0.017)
end

return Flow
