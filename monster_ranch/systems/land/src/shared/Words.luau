--!native
--!optimize 2
--[[
	Words: the ground of a land, written as a list of words (design/wild/lands/*.md, section 2), becomes a function.
	Studs from the middle of the land: x east, z south, water at y 0. Applied from top to bottom, all edges smooth.

	  base h                        the whole land; it rolls a little by itself, what comes later lies flat on it
	  mound x z r h                 adds a hill
	  table x z r h e               h inside r, blended over e outside (small e = a cliff)
	  square x z half h e           the same with corners
	  ring x z r w h e              a band along a circle, w = its whole width
	  ridge x,z x,z .. w h e        a band along a line; more than two points: a soft curve (straight along an edge of the land)
	  ramp x,z,y x,z,y w e          a band that climbs from the first height to the second
	  spiral r0 step a1 w h e       a band along r = r0 - step x degrees, counted from east over north
	  slope hx hz                   tilts by so much at each edge
	  wave s h                      quilt: cushions of s studs, h high

		Words.ground(text) -> field           field.Height(x, z) -> studs
		Words.roads(text) -> { { name, points = { { x, z } }, closed } }, curves already smooth, a point every STEP studs
		Words.rows(text) -> { { word, ... } } numbers as numbers
		Words.curve(points, closed, step) -> points

	A field is cut into cells; each knows the few words that reach it, so a height costs about half a microsecond.
]]

local Words = {}

local noise, abs, clamp, floor, min, max, sqrt, sin, cos, rad =
	math.noise, math.abs, math.clamp, math.floor, math.min, math.max, math.sqrt, math.sin, math.cos, math.rad

local EDGE = 650 -- half a land
local REACH = 715 -- a field is asked this far; beyond, its rim goes on
local CELLS = 22
local CELL = 2 * REACH / CELLS
local STEP = 14 -- studs between the points of a curve
local ROLL, RIPPLE = 2.6, 0.8 -- how much a plain rolls

local BASE, MOUND, TABLE, SQUARE, RING, LINE, SLOPE, WAVE = 1, 2, 3, 4, 5, 6, 7, 8

type Op = { number }
type Segment = { number } -- x1, z1, y1, dx, dz, dy, 1 / length squared
export type Field = { Height: (number, number) -> number }

function Words.rows(text: string): { { any } }
	local rows = {}
	for line in string.gmatch(text, "[^;\n]+") do
		local row = {}
		for word in string.gmatch(line, "%S+") do
			table.insert(row, (tonumber(word) or word) :: any)
		end
		if #row > 0 then
			table.insert(rows, row)
		end
	end
	return rows
end

local function split(word: any): { number }
	local list = {}
	for part in string.gmatch(tostring(word), "[^,]+") do
		table.insert(list, (assert(tonumber(part), "no number: " .. tostring(word))))
	end
	assert(#list > 1, "no point: " .. tostring(word))
	return list
end

-- A soft curve through all points (Catmull-Rom, centripetal enough for points that are never close), one point every `step` studs.
function Words.curve(points: { { number } }, closed: boolean?, step: number?): { { number } }
	local count, every = #points, step or STEP
	if count < 2 then
		return points
	end
	local out = {}
	local function at(i: number): { number }
		return if closed then points[(i - 1) % count + 1] else points[clamp(i, 1, count)]
	end
	for i = 1, if closed then count else count - 1 do
		local a, b, c, d = at(i - 1), at(i), at(i + 1), at(i + 2)
		local long = sqrt((c[1] - b[1]) ^ 2 + (c[2] - b[2]) ^ 2)
		-- the pull at a point is never longer than the shorter piece beside it: no loops
		local before = sqrt((b[1] - a[1]) ^ 2 + (b[2] - a[2]) ^ 2)
		local after = sqrt((d[1] - c[1]) ^ 2 + (d[2] - c[2]) ^ 2)
		local function pull(p: { number }, q: { number }, near: number): (number, number)
			local dx, dz = q[1] - p[1], q[2] - p[2]
			local size = sqrt(dx * dx + dz * dz)
			if size < 1e-6 then
				return 0, 0
			end
			local much = min(long, if near > 0 then near else long) * 0.9 / size
			return dx * much, dz * much
		end
		local m1x, m1z = pull(a, c, before)
		local m2x, m2z = pull(b, d, after)
		local pieces = max(1, floor(long / every + 0.5))
		for k = 0, pieces - 1 do
			local t = k / pieces
			local t2, t3 = t * t, t * t * t
			local h1, h2, h3, h4 = 2 * t3 - 3 * t2 + 1, t3 - 2 * t2 + t, -2 * t3 + 3 * t2, t3 - t2
			table.insert(out, {
				h1 * b[1] + h2 * m1x + h3 * c[1] + h4 * m2x,
				h1 * b[2] + h2 * m1z + h3 * c[2] + h4 * m2z,
			})
		end
	end
	if not closed then
		table.insert(out, { points[count][1], points[count][2] })
	end
	return out
end

local function same(a: { number }, b: { number }): boolean
	return a[1] == b[1] and a[2] == b[2]
end

local function circle(x: number, z: number, r: number): { { number } }
	local points, count = {}, max(12, floor(2 * math.pi * r / STEP))
	for i = 0, count - 1 do
		local a = i / count * 2 * math.pi
		table.insert(points, { x + cos(a) * r, z + sin(a) * r })
	end
	return points
end

local function winding(r0: number, step: number, last: number): { { number } }
	local points = {}
	for a = 0, last, 4 do
		local r = r0 - step * a
		table.insert(points, { cos(rad(a)) * r, -sin(rad(a)) * r })
	end
	return points
end

function Words.roads(text: string): { any }
	local list = {}
	for _, row in Words.rows(text) do
		local name, points, closed = row[1], {}, false
		if row[2] == "ring" then
			points, closed = circle(row[3], row[4], row[5]), true
		elseif row[2] == "spiral" then
			points = winding(row[3], row[4], row[5])
		else
			for i = 2, #row do
				points[i - 1] = split(row[i])
			end
			if #points > 2 and same(points[1], points[#points]) then
				table.remove(points)
				closed = true
			end
			-- a road that ends at a border goes on over it
			for i, p in { points[1], points[#points] } do
				if not closed and max(abs(p[1]), abs(p[2])) > EDGE - 30 then
					local along = if abs(p[1]) > abs(p[2]) then 1 else 2
					local over = { p[1], p[2] }
					over[along] = math.sign(p[along]) * (EDGE + 30)
					table.insert(points, if i == 1 then 1 else #points + 1, over)
				end
			end
			points = Words.curve(points, closed)
		end
		table.insert(list, { name = name, points = points, closed = closed })
	end
	return list
end

local function segments(points: { { number } }, closed: boolean): { Segment }
	local list = {}
	for i = 1, if closed then #points else #points - 1 do
		local a, b = points[i], points[i % #points + 1]
		local dx, dz = b[1] - a[1], b[2] - a[2]
		local y1, y2 = a[3] or 0, b[3] or 0
		local long = dx * dx + dz * dz
		if long > 1e-6 then
			table.insert(list, { a[1], a[2], y1, dx, dz, y2 - y1, 1 / long })
		end
	end
	return list
end
Words.segments = segments

-- The nearest place on these segments: squared distance, height there.
local function nearest(list: { Segment }, x: number, z: number): (number, number)
	local best, y = math.huge, 0
	for _, s in list do
		local px, pz = x - s[1], z - s[2]
		local t = clamp((px * s[4] + pz * s[5]) * s[7], 0, 1)
		local dx, dz = px - s[4] * t, pz - s[5] * t
		local d = dx * dx + dz * dz
		if d < best then
			best, y = d, s[3] + s[6] * t
		end
	end
	return best, y
end
Words.nearest = nearest

-- 1 inside r, 0 from r + e on
local function share(d: number, r: number, e: number): number
	if d <= r then
		return 1
	elseif d >= r + e then
		return 0
	end
	local t = (r + e - d) / e
	return t * t * (3 - 2 * t)
end

local function parse(text: string): { any }
	local ops = {}
	for _, row in Words.rows(text) do
		local word = row[1]
		if word == "base" then
			table.insert(ops, { BASE, row[2] })
		elseif word == "mound" then
			table.insert(ops, { MOUND, row[2], row[3], row[4], row[5] })
		elseif word == "table" then
			table.insert(ops, { TABLE, row[2], row[3], row[4], row[5], row[6] })
		elseif word == "square" then
			table.insert(ops, { SQUARE, row[2], row[3], row[4], row[5], row[6] })
		elseif word == "ring" then
			table.insert(ops, { RING, row[2], row[3], row[4], row[5] / 2, row[6], row[7] })
		elseif word == "slope" then
			table.insert(ops, { SLOPE, row[2] / EDGE, row[3] / EDGE })
		elseif word == "wave" then
			table.insert(ops, { WAVE, row[2], row[3] })
		elseif word == "ridge" then
			local points = {}
			for i = 2, #row - 3 do
				points[i - 1] = split(row[i])
			end
			local closed = #points > 2 and same(points[1], points[#points])
			local edge = false
			for _, p in points do
				edge = edge or max(abs(p[1]), abs(p[2])) > EDGE - 15
			end
			if closed then
				table.remove(points)
			end
			if #points > 2 and not edge then
				points = Words.curve(points, closed)
			end
			local h = row[#row - 1]
			for _, p in points do
				p[3] = h
			end
			table.insert(ops, { LINE, row[#row - 2] / 2, row[#row], segments(points, closed) })
		elseif word == "ramp" then
			table.insert(ops, { LINE, row[4] / 2, row[5], segments({ split(row[2]), split(row[3]) }, false) })
		elseif word == "spiral" then
			local points = winding(row[2], row[3], row[4])
			for _, p in points do
				p[3] = row[6]
			end
			table.insert(ops, { LINE, row[5] / 2, row[7], segments(points, false) })
		else
			error("Words: there is no word " .. tostring(word))
		end
		for _, value in ops[#ops] do
			assert(type(value) ~= "string", "Words: something is wrong in: " .. word)
		end
	end
	return ops
end

-- How far is a point from a square cell around (cx, cz)?
local function gap(x: number, z: number, cx: number, cz: number, half: number): number
	local dx, dz = max(abs(x - cx) - half, 0), max(abs(z - cz) - half, 0)
	return sqrt(dx * dx + dz * dz)
end

-- What of a word reaches this cell: nil, or the word (lines with only their near pieces), and does it cover the cell whole?
local function within(op: any, cx: number, cz: number, half: number): (any, boolean)
	local kind, corner = op[1], half * 1.4143
	if kind == MOUND then
		return if gap(op[2], op[3], cx, cz, half) < op[4] then op else nil, false
	elseif kind == TABLE then
		local d = sqrt((op[2] - cx) ^ 2 + (op[3] - cz) ^ 2)
		return if gap(op[2], op[3], cx, cz, half) < op[4] + op[6] then op else nil, d + corner < op[4]
	elseif kind == SQUARE then
		local d = max(abs(op[2] - cx), abs(op[3] - cz))
		return if d - half < op[4] + op[6] then op else nil, d + half < op[4]
	elseif kind == RING then
		local d = sqrt((op[2] - cx) ^ 2 + (op[3] - cz) ^ 2)
		return if abs(d - op[4]) - corner < op[5] + op[7] then op else nil, abs(d - op[4]) + corner < op[5]
	elseif kind == LINE then
		local near = {}
		for _, s in op[4] do
			local d = nearest({ s }, cx, cz)
			if sqrt(d) - corner < op[2] + op[3] then
				table.insert(near, s)
			end
		end
		return if #near > 0 then { LINE, op[2], op[3], near } else nil, false
	end
	return op, kind == BASE
end

-- With rest it pauses now and then: seven milliseconds of Toon were one long frame on a phone.
function Words.ground(text: string, rest: (() -> ())?): Field
	local ops = parse(text)
	local cells: { { any } } = table.create(CELLS * CELLS)
	for i = 0, CELLS - 1 do
		for j = 0, CELLS - 1 do
			local cx, cz = -REACH + (i + 0.5) * CELL, -REACH + (j + 0.5) * CELL
			local list = {}
			for _, op in ops do
				local here, whole = within(op, cx, cz, CELL / 2)
				if whole then
					table.clear(list)
				end
				if here then
					table.insert(list, here)
				end
			end
			cells[i * CELLS + j + 1] = list
		end
		if rest then
			rest()
		end
	end

	local function Height(x: number, z: number): number
		x, z = clamp(x, -REACH + 1, REACH - 1), clamp(z, -REACH + 1, REACH - 1)
		local list = cells[floor((x + REACH) / CELL) * CELLS + floor((z + REACH) / CELL) + 1]
		local h = 0
		for _, op in list do
			local kind = op[1]
			if kind == TABLE then
				local dx, dz = x - op[2], z - op[3]
				local s = share(sqrt(dx * dx + dz * dz), op[4], op[6])
				h += (op[5] - h) * s
			elseif kind == LINE then
				local d, y = nearest(op[4], x, z)
				local s = share(sqrt(d), op[2], op[3])
				h += (y - h) * s
			elseif kind == RING then
				local dx, dz = x - op[2], z - op[3]
				local s = share(abs(sqrt(dx * dx + dz * dz) - op[4]), op[5], op[7])
				h += (op[6] - h) * s
			elseif kind == SQUARE then
				-- a square with round corners of a quarter of its half
				local soft = op[4] * 0.25
				local dx, dz = max(abs(x - op[2]) - op[4] + soft, 0), max(abs(z - op[3]) - op[4] + soft, 0)
				local s = share(sqrt(dx * dx + dz * dz), soft, op[6])
				h += (op[5] - h) * s
			elseif kind == MOUND then
				local dx, dz = x - op[2], z - op[3]
				local d = (dx * dx + dz * dz) / (op[4] * op[4])
				if d < 1 then
					h += op[5] * (1 - d) * (1 - d)
				end
			elseif kind == BASE then
				h = op[2] + noise(x / 170, z / 170, 3.7) * ROLL * 2 + noise(x / 58, z / 58, 9.1) * RIPPLE * 2
			elseif kind == SLOPE then
				h += op[2] * x + op[3] * z
			else -- WAVE: cushions with creases between them
				local u, v = x / op[2] % 1 * 2 - 1, z / op[2] % 1 * 2 - 1
				h += op[3] * sqrt((1 - u * u) * (1 - v * v))
			end
		end
		return h
	end
	return { Height = Height }
end

Words.EDGE = EDGE
Words.share = share

return Words
