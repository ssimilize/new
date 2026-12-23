--!native
--!optimize 2
--[[
	Pattern: what was measured from the drawn sheet of a set (Patterns/<set>.luau, made by tools/pattern.py), for the kit.

		Pattern.rows(p, form, more?) -> rows         a form as Field.column and Loft.make want it; more = so much wider
		Pattern.line(p, name, o?) -> rule            a cut line as a rule for Lay and Cut: studs to the line, above 0 inside
			o.x         the middle of the limb it goes around (her right leg)
			o.up        studs the line is moved up
			o.at        fn(x, y, z) -> x, y, z before it is asked: Pattern.stand for what lies on her shoulders
		Pattern.edge(p, name, top?) -> fn(degrees)   the height of its lower (or upper) line: for hems
		Pattern.stand(w, bind) -> fn                 a place of the bind pose (arms out) -> where it is when she stands as drawn

	A line is a grid of distances, every 3 degrees around and every 0.026 studs up, read smoothly: its curves stay round.
]]
type Any = any
type Rule = (number, number, number, ...any) -> number

local Pattern = {}

local atan2, floor, clamp = math.atan2, math.floor, math.clamp
local V3 = Vector3.new

local LETTERS = 90
local COLUMNS = 120

-- Which letter is which number: 35 to 126 without the two that end a long string.
local VALUE: { [number]: number } = {}
do
	local n = 0
	for code = 35, 126 do
		if code ~= 92 and code ~= 93 then
			VALUE[code] = n
			n += 1
		end
	end
end

local read: { [any]: Any } = setmetatable({}, { __mode = "k" }) :: any
local function grid(line: Any): Any
	local out = read[line]
	if out then
		return out
	end
	local rows = string.split(line.rows, "\n")
	local data = buffer.create(#rows * COLUMNS * 4)
	for r, text in rows do
		for c = 1, COLUMNS do
			local value = (VALUE[string.byte(text, c)] / (LETTERS - 1) * 2 - 1) * line.reach
			buffer.writef32(data, ((r - 1) * COLUMNS + c - 1) * 4, value)
		end
	end
	out = { data = data, many = #rows }
	read[line] = out
	return out
end

function Pattern.rows(p: Any, form: string, more: number?): { Any }
	local out = {}
	local wide = more or 0
	for i, row in p.forms[form] do
		local one = table.clone(row)
		for k = 2, 4 do
			one[k] += wide
		end
		out[i] = one
	end
	return out
end

-- Smooth through four neighbours.
local function four(a: number, b: number, c: number, d: number, t: number): number
	return b + 0.5 * t * (c - a + t * (2 * a - 5 * b + 4 * c - d + t * (3 * (b - c) + d - a)))
end

local function sample(line: Any): (number, number) -> number
	local g = grid(line)
	local data, last, low, step = g.data, g.many - 1, line.low, line.step
	local readf32 = buffer.readf32
	local function row(r: number, c: number, t: number): number
		local at = clamp(r, 0, last) * COLUMNS
		return four(
			readf32(data, (at + (c - 1) % COLUMNS) * 4),
			readf32(data, (at + c % COLUMNS) * 4),
			readf32(data, (at + (c + 1) % COLUMNS) * 4),
			readf32(data, (at + (c + 2) % COLUMNS) * 4),
			t
		)
	end
	return function(degrees: number, y: number): number
		local u, v = (degrees % 360) / 3, clamp((y - low) / step, 0, last)
		local c, r = floor(u), floor(v)
		local s, t = u - c, v - r
		return four(row(r - 1, c, s), row(r, c, s), row(r + 1, c, s), row(r + 2, c, s), t)
	end
end

-- Half widths of a form at a height.
local function widths(rows: { Any }, more: number): (number) -> (number, number, number)
	local n = #rows
	return function(y: number): (number, number, number)
		if y <= rows[1][1] then
			return rows[1][2] + more, rows[1][3] + more, rows[1][4] + more
		end
		for i = 2, n do
			local b = rows[i]
			if y <= b[1] then
				local a = rows[i - 1]
				local t = (y - a[1]) / (b[1] - a[1])
				return a[2] + (b[2] - a[2]) * t + more,
					a[3] + (b[3] - a[3]) * t + more,
					a[4] + (b[4] - a[4]) * t + more
			end
		end
		return rows[n][2] + more, rows[n][3] + more, rows[n][4] + more
	end
end

function Pattern.line(p: Any, name: string, o: Any?): Rule
	local line = p.lines[name] or error("Pattern: there is no line called " .. name, 0)
	local options: Any = o or {}
	local ask, wide = sample(line), widths(p.forms[line.form], line.grow)
	local mx, up, at = options.x or 0, options.up or 0, options.at
	return function(x, y, z)
		if at then
			x, y, z = at(x, y, z)
		end
		y -= up
		local w, f, b = wide(y)
		return ask(math.deg(atan2((x - mx) / w, -z / (if z < 0 then f else b))), y)
	end
end

function Pattern.edge(p: Any, name: string, top: boolean?): (number) -> number
	local line = p.lines[name]
	local ask = sample(line)
	local many = grid(line).many
	local heights = table.create(COLUMNS)
	for c = 0, COLUMNS - 1 do
		local from, to, step = 0, many * 4, 1
		if top then
			from, to, step = many * 4, 0, -1
		end
		local found = line.low
		for i = from, to, step do
			local y = line.low + i * line.step / 4
			if ask(c * 3, y) > 0 then
				found = y
				break
			end
		end
		heights[c + 1] = found
	end
	return function(degrees)
		local u = (degrees % 360) / 3
		local c = floor(u)
		return four(
			heights[(c - 1) % COLUMNS + 1],
			heights[c % COLUMNS + 1],
			heights[(c + 1) % COLUMNS + 1],
			heights[(c + 2) % COLUMNS + 1],
			u - c
		)
	end
end

local PLAINLY = { leftshoulder = V3(4, 0, -13), rightshoulder = V3(4, 0, 13) }
function Pattern.stand(w: Any, bind: any): (number, number, number) -> (number, number, number)
	local Figure = w.Figure
	local now = Figure.solve(CFrame.new(0, Figure.FOOT, 0), PLAINLY, {})
	local warps = {}
	for i in Figure.JOINTS do
		warps[i] = { Figure.warp(now, CFrame.new(), i):GetComponents() }
	end
	local out = table.create(16, 0)
	return function(x, y, z)
		local count = bind(x, y, z, out)
		local px, py, pz, sum = 0, 0, 0, 0
		for i = 1, count do
			local share = out[i * 2]
			if share > 0.001 then
				local m = warps[out[i * 2 - 1]]
				px += share * (m[1] + m[4] * x + m[5] * y + m[6] * z)
				py += share * (m[2] + m[7] * x + m[8] * y + m[9] * z)
				pz += share * (m[3] + m[10] * x + m[11] * y + m[12] * z)
				sum += share
			end
		end
		if sum < 1e-6 then
			return x, y, z
		end
		return px / sum, py / sum, pz / sum
	end
end

return Pattern
