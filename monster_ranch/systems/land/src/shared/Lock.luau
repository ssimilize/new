--!strict
--[[
	Lock: a fat round lock of fur as a cartoonist draws it: a U with nine points at its end, thick as a cushion, a hand high at its rim in
	dark brown, one line on it that rolls up. Its one side lies over the next lock, as roof tiles do. Used by Kit/hound and Kit/hound_head.

		Lock.curl(shape, at, { root, tip, rim, line })          lays one on a surface; the shape then wants :Soft(62)
		Lock.under(shape, at, colour)                           the plain next layer, for what one sees between two round ends
		Lock.ball(middle, radii, from, long, wide, more?) -> at     hanging down a ball from the direction `from`; more.to: another way than down

	at = { put, long, wide, fat?, lift?, cut?, plain? }
		put(share, side, off) -> x, y, z      share 0 (its root) to 1 (its end) of `long`, side -0.5 to 0.5 of `wide`, off: studs over the surface
		fat     how thick, 1 = a lock 30 studs wide; lift: so much higher at its end, over the row below
		cut     { across, down } into so many pieces, { 8, 4 } when nothing is said; plain: without the line on it
]]

type Any = any

local Lock = {}

local CUT = { 8, 4 }
local STRAIGHT = 0.5 -- of its length; what is below is round
local THICK, FAT, TILT = 1.5, 3.4, 1.7 -- studs: its rim, its middle over the rim, the side that lies on top over the other
local CURL = { { 0.16, -0.35 }, { 0.34, -0.345 } } -- down its one side, around, and in: { how far down, how far across }
for k = 0, 7 do
	local a, r = math.rad(180 - k * 30), 0.34 - 0.026 * k
	table.insert(CURL, { 0.5 + 0.98 * r * math.sin(a), 0.004 * k + r * math.cos(a) })
end

local function smooth(t: number): number
	t = math.clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end

-- Does `side` run to the right hand of who looks at the lock from outside?
local function right(at: Any): boolean
	local ax, ay, az = at.put(0.3, 0, 0)
	local bx, by, bz = at.put(0.3, 0.2, 0)
	local cx, cy, cz = at.put(0.5, 0, 0)
	local ux, uy, uz = at.put(0.3, 0, 1)
	bx, by, bz, cx, cy, cz, ux, uy, uz =
		bx - ax, by - ay, bz - az, cx - ax, cy - ay, cz - az, ux - ax, uy - ay, uz - az
	return (by * cz - bz * cy) * ux + (bz * cx - bx * cz) * uy + (bx * cy - by * cx) * uz < 0
end

-- How far down a column goes, u = -1 to 1 across.
local function down(u: number): number
	return STRAIGHT + (1 - STRAIGHT) * math.sqrt(math.max(0, 1 - u * u))
end

function Lock.curl(out: Any, at: Any, colours: { number })
	local root, tip, rim, line = colours[1], colours[2], colours[3], colours[4]
	local mix = out.Colour.mix
	local fat, lift, long, wide = at.fat or 1, at.lift or 0, at.long, at.wide
	local cut = at.cut or CUT
	local COLS, ROWS = cut[1], cut[2]
	local flip = right(at)
	local function put(share: number, side: number, off: number): number
		return out:Vertex(at.put(share, side, off))
	end
	-- a, b above, c, d below; paler towards the end
	local function quad(a: number, b: number, c: number, d: number, one: number, two: number)
		local n = #out.c
		if flip then
			out:Quad(a, d, c, b, one, -1, 0)
		else
			out:Quad(a, b, c, d, one, -1, 0)
		end
		for q = n + 1, #out.c do
			local whose = out.f[q]
			if whose == c or whose == d then
				out.c[q] = two
			end
		end
	end
	local function high(u: number, v: number): number
		v = math.min(v, 1)
		local full = if v < 0.68
			then 0.15 + 0.85 * smooth(v / 0.68)
			else math.sqrt(1 - ((v - 0.68) / 0.32) ^ 2 * 0.96)
		return lift * v * v + fat * (TILT * u * v + THICK + FAT * math.sqrt(math.max(0, 1 - u * u)) * full)
	end
	local rows, low = {}, {}
	for c = 0, COLS do
		local u = math.sin((c / COLS - 0.5) * math.pi)
		rows[c] = {}
		for r = 0, ROWS do
			local v = r / ROWS
			rows[c][r] = put(down(u) * v, u / 2, if r == 0 then -0.6 * fat else high(u, v))
		end
		low[c] = put(down(u) * 0.985, u / 2 * 0.985, -0.8 * fat)
	end
	for c = 1, COLS do
		for r = 1, ROWS do
			local one, two = mix(root, tip, ((r - 1) / ROWS) ^ 1.3), mix(root, tip, (r / ROWS) ^ 1.3)
			quad(rows[c - 1][r - 1], rows[c][r - 1], rows[c][r], rows[c - 1][r], one, two)
		end
		quad(rows[c - 1][ROWS], rows[c][ROWS], low[c], low[c - 1], rim, rim)
	end
	-- the side that lies on top has its rim too; the other is under its neighbour
	for r = 1, ROWS do
		local v0, v1 = (r - 1) / ROWS, r / ROWS
		local a = put(STRAIGHT * v0, 0.49, -0.8 * fat)
		local b = if r == ROWS then low[COLS] else put(STRAIGHT * v1, 0.49, -0.8 * fat)
		quad(rows[COLS][r - 1], a, b, rows[COLS][r], line, rim)
	end
	if at.plain then
		return
	end
	local last
	for n, one in CURL do
		local v, u = one[1], one[2]
		local next_, before = CURL[math.min(n + 1, #CURL)], CURL[math.max(n - 1, 1)]
		local dv, du = (next_[1] - before[1]) * long, (next_[2] - before[2]) * wide
		local far = math.max(math.sqrt(dv * dv + du * du), 1e-3)
		local thick = 0.62 * fat * math.sin(math.pi * (0.12 + 0.76 * (n - 1) / (#CURL - 1)))
		local pair = {}
		for k, way in { -1, 1 } do
			local vv, uu = v - way * du / far * thick / long, u + way * dv / far * thick / wide
			pair[k] = put(vv, uu, high(uu * 2, vv / down(uu * 2)) + 0.22 * fat)
		end
		if last then
			quad(last[1], last[2], pair[2], pair[1], line, line)
		end
		last = pair
	end
end

function Lock.under(out: Any, at: Any, colour: number)
	local flip = right(at)
	local points = {}
	for n, one in { { 0.5, -0.5 }, { 0.95, -0.42 }, { 1.25, 0 }, { 0.95, 0.42 }, { 0.5, 0.5 } } do
		points[n] = out:Vertex(at.put(one[1], one[2], 0.7 * (at.fat or 1)))
	end
	for n = 3, #points do
		if flip then
			out:Triangle(points[1], points[n - 1], points[n], colour, -1, 0)
		else
			out:Triangle(points[1], points[n], points[n - 1], colour, -1, 0)
		end
	end
end

function Lock.ball(
	middle: Vector3,
	radii: Vector3,
	from: Vector3,
	long: number,
	wide: number,
	more: Any?
): Any
	local n = from.Unit
	local to = (more and more.to) or Vector3.new(0, -1, 0)
	local d = (to - n * to:Dot(n)).Unit
	local a = n:Cross(d)
	local lean = more and more.lean or 0
	local size = (radii.X + radii.Y + radii.Z) / 3
	local at: Any = {
		long = long,
		wide = wide,
		put = function(share: number, side: number, off: number): (number, number, number)
			local v = share * long
			local u = side * wide + lean * share * share * long
			local far = math.sqrt(u * u + v * v) / size
			local way = n
			if far > 1e-5 then
				way = n * math.cos(far) + (d * v + a * u) / (far * size) * math.sin(far)
			end
			local up = Vector3.new(way.X / radii.X, way.Y / radii.Y, way.Z / radii.Z).Unit
			local p = middle + way * radii + up * off
			return p.X, p.Y, p.Z
		end,
	}
	for key, value in more or {} do
		at[key] = value
	end
	return at
end

return Lock
