--!native
--!optimize 2
--[[
	Lock: a blade that is swept along a curve, thick at the root and sharp at the tip: a lock of hair, a feather, a ribbon,
	a flame, a spike. Its outside is round, its inside flat; strand lines run along it and meet in the tip.

		Lock.make({
			path = { Vector3 },        from root to tip, made soft
			wide = 0.3 or { ... }      whole width, evenly spread over the length; the last one is 0 for a sharp tip
			thick = 0.5                share of the width; also a list
			out = Vector3              where the round side looks at the root (default: away from `from`)
			from = Vector3             the middle it lies around (default: the middle of the head)
			twist = 0                  degrees from root to tip
			rings = 8                  pieces along it
			round = 0.2                the last share of the way ends round like a thumb (then wide ends as it is there), in
			                           `soft` = 4 steps
			lines = { -0.3, 0.35 }     strand lines, across from -1 to 1; lineWide = 0.09 of the width; lineTo = 0.8 of the way
			colour = fn(t, across) -> 0xRRGGBB or a colour;     line = the same for the lines
			flat = false               true: both sides alike (feathers, ribbons)
				grow = 0                   studs larger on every side: what the ink is made of
		}) -> Shape, points            points: the soft curve, for a chain of bones
		                               shape.p .q .h: per vertex how far along (0..1), across (-1..1) and up (below 0: the inside),
		                               for painted ones (Sheet); shape.long: its length
		Lock.along(points, count) -> { Vector3 }     so many points evenly along a curve
		Lock.soft(points, steps) -> { Vector3 }
]]

local Figure = require(script.Parent.Figure)
local Shape = require(script.Parent.Parent.Shape)

type Any = any

local Lock = {}

local V3 = Vector3.new

function Lock.soft(points: { Vector3 }, steps: number): { Vector3 }
	local n, out = #points, {}
	for i = 1, n - 1 do
		local a, b, c, d = points[math.max(i - 1, 1)], points[i], points[i + 1], points[math.min(i + 2, n)]
		-- Curves that go exactly through their points and never swing past them where these are unevenly spread.
		local bc = (c - b).Magnitude
		local m0 = (c - a) * (bc / math.max((b - a).Magnitude + bc, 1e-6))
		local m1 = (d - b) * (bc / math.max((d - c).Magnitude + bc, 1e-6))
		if i == 1 then
			m0 = (c - b) * 1.5 - m1 * 0.5
		end
		if i == n - 1 then
			m1 = (c - b) * 1.5 - m0 * 0.5
		end
		for s = 0, steps - 1 do
			local t = s / steps
			local t2, t3 = t * t, t * t * t
			table.insert(
				out,
				b * (2 * t3 - 3 * t2 + 1) + m0 * (t3 - 2 * t2 + t) + c * (3 * t2 - 2 * t3) + m1 * (t3 - t2)
			)
		end
	end
	table.insert(out, points[n])
	return out
end

-- count: so many evenly, or a list of shares of the way.
function Lock.along(points: { Vector3 }, count: any): { Vector3 }
	local shares = if type(count) == "table" then count else nil
	count = if shares then #shares else count
	local sum = { 0 }
	for i = 2, #points do
		sum[i] = sum[i - 1] + (points[i] - points[i - 1]).Magnitude
	end
	local whole, out, at = sum[#sum], {}, 1
	for i = 0, count - 1 do
		local goal = whole * (if shares then shares[i + 1] else i / (count - 1))
		while at < #points - 1 and sum[at + 1] < goal do
			at += 1
		end
		local t = (goal - sum[at]) / math.max(sum[at + 1] - sum[at], 1e-9)
		out[i + 1] = points[at] + (points[at + 1] - points[at]) * math.clamp(t, 0, 1)
	end
	return out
end

local function pick(list: any, t: number): number
	if type(list) == "number" then
		return list
	end
	local n = #list
	local at = t * (n - 1) + 1
	local i = math.min(math.floor(at), n - 1)
	local s = at - i
	local a, b, c, d = list[math.max(i - 1, 1)], list[i], list[i + 1], list[math.min(i + 2, n)]
	-- Soft, but it never goes below 0.
	return math.max(
		0,
		0.5
			* (
				2 * b
				+ (c - a) * s
				+ (2 * a - 5 * b + 4 * c - d) * s * s
				+ (3 * b - a - 3 * c + d) * s * s * s
			)
	)
end

Lock.pick = pick

local ACROSS = { -1, -0.62, 0, 0.62, 1 }
local HULL = { -1, -0.5, 0.5, 1 }

-- Where the rings go: half of them evenly, half of them where the outline turns, by its width or by its way. So a blade
-- that is wide until just before its tip has no corner there, with the same number of rings.
local STEPS = 36
local function spread(path: { Vector3 }, wide: any, rings: number): { number }
	local points, turns, all = Lock.along(path, STEPS + 1), table.create(STEPS, 0), 1e-6
	local before, way
	for i = 1, STEPS do
		local step = points[i + 1] - points[i]
		local long = math.max(step.Magnitude, 1e-6)
		local slope = math.atan2((pick(wide, i / STEPS) - pick(wide, (i - 1) / STEPS)) / 2, long)
		if before then
			local turn = math.abs(slope - before) + math.acos(math.clamp(way:Dot(step / long), -1, 1)) * 0.7
			turns[i - 1] += turn / 2
			turns[i] += turn / 2
			all += turn
		end
		before, way = slope, step / long
	end
	local out, sum, at = { 0 }, 0, 1
	local even = math.max(0.5, 1 - all) / STEPS -- what hardly turns is spread evenly
	local rest = 1 - even * STEPS
	for r = 1, rings - 1 do
		local goal = r / rings
		while at < STEPS and sum + even + rest * turns[at] / all < goal do
			sum += even + rest * turns[at] / all
			at += 1
		end
		out[r + 1] = (at - 1 + math.clamp((goal - sum) / (even + rest * turns[at] / all), 0, 1)) / STEPS
	end
	out[rings + 1] = 1
	return out
end

function Lock.make(options: Any): (Any, { Vector3 })
	Shape.Rest()
	local path = Lock.soft(options.path, 8)
	local rings = options.rings or 6
	local grow = options.grow or 0
	local round, shares = options.round, table.create(rings + 1)
	local soft = if round then math.min(options.soft or 4, rings - 1) else 0
	for r = 0, rings do
		shares[r + 1] = if not round
			then r / rings
			elseif r <= rings - soft then (1 - round) * r / (rings - soft)
			else 1 - round + round * math.sin((r - rings + soft) / soft * math.pi / 2)
	end
	if not round and rings > 2 then
		shares = spread(path, options.wide or 0.3, rings)
	end
	local spine = Lock.along(path, shares)
	local wide, thick = options.wide or 0.3, options.thick or 0.5
	local from = options.from or Figure.M.head
	local twist = math.rad(options.twist or 0)
	local lines, half = if grow > 0 then {} else options.lines or {}, (options.lineWide or 0.09)
	local lineTo = options.lineTo or 0.8
	local colour, line = options.colour or 0xFFFFFF, options.line or 0x000000
	local flat = options.flat

	-- Where the section has its corners, and which of its pieces are lines.
	local across: { number } = {}
	for _, a in if grow > 0 then HULL else options.across or ACROSS do
		local near = false
		for _, l in lines do
			near = near or math.abs(a - l) < 0.3
		end
		if not near then
			table.insert(across, a)
		end
	end
	for _, l in lines do
		table.insert(across, l - half)
		table.insert(across, l + half)
	end
	table.sort(across)
	local outer = #across
	local isLine = {}
	for i = 1, outer - 1 do
		local middle = (across[i] + across[i + 1]) / 2
		for _, l in lines do
			if math.abs(middle - l) < half * 0.5 then
				isLine[i] = true
			end
		end
	end
	-- The inside: two corners, or the outside once more.
	local section = {}
	for i, a in across do
		section[i] = { a, (1 - math.abs(a) ^ 2.2) ^ 0.75 }
	end
	if flat then
		for i = outer - 1, 2, -1 do
			table.insert(section, { across[i], -section[i][2] })
		end
	else
		table.insert(section, { 0, -0.5 })
	end
	local many = #section

	local shape = Shape.new()
	local pp, qq, hh = {}, {}, {}
	shape.p, shape.q, shape.h = pp, qq, hh
	shape.long = 0
	for i = 2, #path do
		shape.long += (path[i] - path[i - 1]).Magnitude
	end
	local first = {}
	local tangent = (spine[2] - spine[1]).Unit
	local out = options.out or (spine[1] - from)
	out = out - tangent * out:Dot(tangent)
	out = if out.Magnitude < 1e-3 then tangent:Cross(V3(0.3, 0.2, 1)).Unit else out.Unit
	local crease = options.crease or -1
	local owner = shape:Part("tube")
	local tipped = round ~= nil or pick(wide, 1) < 0.004
	for r = 0, rings do
		local t = shares[r + 1]
		local at = spine[r + 1]
		local now = if r == 0
			then tangent
			elseif r == rings then (spine[r + 1] - spine[r]).Unit
			else (spine[r + 2] - spine[r]).Unit
		-- Carried along the curve without turning around it.
		out = out - now * out:Dot(now)
		out = if out.Magnitude < 1e-4 then now:Cross(V3(0.3, 0.2, 1)).Unit else out.Unit
		if r == rings and tipped then
			at += now * grow * (if round then 1 else 1.6)
			first[r] = shape:Vertex(at.X, at.Y, at.Z)
			pp[first[r]], qq[first[r]], hh[first[r]] = 1, 0, 0
			break
		end
		local side = now:Cross(out)
		local c, s = math.cos(twist * t), math.sin(twist * t)
		local o, a = out * c + side * s, side * c - out * s
		local w = pick(wide, t) / 2
		if round and t > 1 - round then
			w *= math.sqrt(math.max(0, 1 - ((t - 1 + round) / round) ^ 2))
		end
		local h = pick(thick, t) * w + grow
		w += grow
		for i, p in section do
			local v = at + a * (p[1] * w) + o * (p[2] * h)
			local index = shape:Vertex(v.X, v.Y, v.Z)
			pp[index], qq[index], hh[index] = t, p[1], p[2]
			if i == 1 then
				first[r] = index
			end
		end
	end
	local function tint(i: number, t: number): number
		local what = if i < outer and isLine[i] and t < lineTo and t > 0.02 then line else colour
		if type(what) == "function" then
			return what(t, if i < outer then (across[i] + across[i + 1]) / 2 else 0)
		end
		return what
	end
	local c = shape.c
	for r = 0, rings - 1 do
		local t0, t1 = shares[r + 1], shares[r + 2]
		local a, b = first[r], first[r + 1]
		for i = 1, many do
			local j = i % many + 1
			local low, high =
				tint(i, t0 + 0.001), tint(i, if isLine[i] and t1 > lineTo then t0 + 0.001 else t1)
			local at = #c
			if r == rings - 1 and tipped then
				shape:Triangle(a + i - 1, a + j - 1, b, low, crease, owner)
				c[at + 1], c[at + 2], c[at + 3] = low, low, high
			else
				shape:Triangle(a + i - 1, a + j - 1, b + j - 1, low, crease, owner)
				shape:Triangle(a + i - 1, b + j - 1, b + i - 1, low, crease, owner)
				c[at + 1], c[at + 2], c[at + 3] = low, low, high
				c[at + 4], c[at + 5], c[at + 6] = low, high, high
			end
		end
	end
	local function lid(start: number, turn: boolean, t: number)
		local tone = tint(many, t)
		for i = 2, many - 1 do
			if turn then
				shape:Triangle(start, start + i, start + i - 1, tone, crease, owner)
			else
				shape:Triangle(start, start + i - 1, start + i, tone, crease, owner)
			end
		end
	end
	lid(first[0], true, 0)
	if not tipped then
		lid(first[rings], false, 1)
	end
	shape:Touch()
	if grow == 0 then
		shape._hull = function(line: number): Any
			local more = table.clone(options)
			more.grow, more.colour, more.line = line, 0, 0
			return (Lock.make(more))
		end
	end
	return shape, path
end

-- A line with corners that stay corners (lightning): thickest in the middle, points at both ends.
function Lock.zig(points: { Vector3 }, wide: number, colour: number | (number) -> number): Any
	local shape = Shape.new()
	local owner = shape:Part("tube")
	local last = #points
	local first = {}
	for i, p in points do
		local before, after = points[math.max(1, i - 1)], points[math.min(last, i + 1)]
		local along = (after - before).Unit
		local a = along:Cross(if math.abs(along.Y) > 0.9 then Vector3.xAxis else Vector3.yAxis).Unit
		local b = along:Cross(a)
		local r = wide * 0.5 * math.sin(math.pi * math.clamp((i - 1) / (last - 1), 0.02, 0.98)) ^ 0.6
		for k = 0, 3 do
			local turn = k * math.pi / 2
			local at = p + a * (math.cos(turn) * r) + b * (math.sin(turn) * r)
			local index = shape:Vertex(at.X, at.Y, at.Z)
			if k == 0 then
				first[i] = index
			end
		end
	end
	for i = 1, last - 1 do
		local tone = if type(colour) == "function" then colour((i - 0.5) / (last - 1)) else colour
		for k = 0, 3 do
			local j = (k + 1) % 4
			shape:Quad(first[i] + k, first[i] + j, first[i + 1] + j, first[i + 1] + k, tone, 0.8, owner)
		end
	end
	shape:Touch()
	return shape
end

return Lock
