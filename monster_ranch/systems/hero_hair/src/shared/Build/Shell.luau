--!native
--!optimize 2
--[[
	Shell: smooth hair in one piece (a candle flame, a bob, a cap of curls, a hood): columns around the head, rows from the
	hair line up to the crown. Its lower edge follows the drawn hair line exactly and is as round as one wants it, with a
	third of the triangles a net (Skin) needs. The form must be seen whole from the middle of the head; what is not (a tip that
	bends over) is a Lock on top of it.

	All fields and places count from the middle of the head: a to her right, b up, c behind her.

		Shell.line({ { degrees, height } ... }) -> fn(degrees) -> height       the same left and right; free = true: both sides on
		                                                                       their own, from -180 to 180
		Shell.make(w, options) -> Shape, in the space of the bind pose
			form(a, b, c)    the outside, as a distance                  line(degrees)   where it begins, as a height
			edge = 0.07      how round its edge is                       thin = 0.3      the edge has this share of the thickness,
			soft = 0.35      and is as thick as the form so many studs further up
			from, to         degrees: only a part of the way around; its ends slip under
			top = 90         degrees up: where it ends; below 90 its upper edge slips under
			step = 6, back = 9     degrees between two columns, in front and behind
			rows = 9
			wall = nil       a thing worn over the hair (an eggshell, a helmet): so thick, its heights are those of the outside
		Shell.put(w, shape, options)     colour, shapes, shade, strands painted on it (below), then w:Put
			colour    0xRRGGBB or fn(a, b, c) -> colour, soft
			shapes    { { field = fn(a, b, c, nx, ny, nz) -> above 0 inside, colour | fn(before, a, b, c) -> colour } }, hard edges
			shade     fn(a, b, c, nx, ny, nz) -> above 0 in the shade, in studs
			strands   { { path = { { turn, height, lift? } }, wide = { half ... }, colour } }   lines that lie on it
			bind, name, finish, ink, thin
		Shell.wave(f)    a tongue of flame: 0..1 across -> 0..1 high, leaning
		Shell.folds({ { from, height, to, height, half width, sag } }) -> field      drawn folds of cloth around her, for `shapes`
		Shell.shadow(w, line, much)     what the edge throws on the forehead (into the picture of the face)
]]

local Build = {}

-- The skull is as wide as it is high: hair that lies on it evenly looks flat on top. So many studs more at the crown.
Build.DOME = 0.17

local V3 = Vector3.new
local deg, rad, atan2, abs, sqrt, sin, cos =
	math.deg, math.rad, math.atan2, math.abs, math.sqrt, math.sin, math.cos

function Build.turn(a: number, c: number): number
	return deg(atan2(a, -c))
end

function Build.line(points: any): (number) -> number
	local free, n = points.free, #points
	return function(t)
		if not free then
			t = abs(t)
		end
		local i = 1
		while i < n - 1 and t > points[i + 1][1] do
			i += 1
		end
		local t0, t1, h0, h1 = points[i][1], points[i + 1][1], points[i][2], points[i + 1][2]
		local wide = t1 - t0
		local s = math.clamp((t - t0) / wide, 0, 1)
		local m0 = if i > 1 then (h1 - points[i - 1][2]) / (t1 - points[i - 1][1]) else (h1 - h0) / wide
		local m1 = if i < n - 1 then (points[i + 2][2] - h0) / (points[i + 2][1] - t0) else 0
		local s2, s3 = s * s, s * s * s
		return (2 * s3 - 3 * s2 + 1) * h0
			+ (s3 - 2 * s2 + s) * wide * m0
			+ (3 * s2 - 2 * s3) * h1
			+ (s3 - s2) * wide * m1
	end
end

function Build.wave(f: number): number
	f -= math.floor(f)
	return if f < 0.7 then (f / 0.7) ^ 1.9 else (1 - (f - 0.7) / 0.3) ^ 1.3
end

local function soft(t: number): number
	t = math.clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end
Build.soft = soft

function Build.make(w: any, o: any): any
	local near = w.Head.near
	local form, line = o.form, o.line
	local edge, thin, reach = o.edge or 0.07, o.thin or 0.3, o.soft or 0.35
	local from, to = o.from or -180, o.to or 180
	local whole = to - from >= 360
	local top = o.top or 90
	local pole = top >= 90
	local step, back, rows = o.step or 6, o.back or 9, o.rows or 9
	if w.far then
		step, back, rows = step * 2.4, back * 2, math.ceil(rows * 0.5)
	end
	-- The columns: one in the middle of the face, close in front, wide behind.
	local turns = {}
	do
		local function fill(a: number, b: number, size: number)
			local many = math.max(1, math.ceil((b - a) / size - 0.01))
			for i = 0, many - 1 do
				table.insert(turns, a + (b - a) * i / many)
			end
		end
		local marks = { from }
		for _, m in { -100, 0, 100 } do
			if m > from + 4 and m < to - 4 then
				table.insert(marks, m)
			end
		end
		table.insert(marks, to)
		for i = 1, #marks - 1 do
			fill(marks[i], marks[i + 1], if abs(marks[i] + marks[i + 1]) / 2 < 100 then step else back)
		end
		if not whole then
			table.insert(turns, to)
		end
	end
	local HEAD = w.M.head
	local shape = w.Shape.new()
	local owner = shape:Part("ball")
	local curve = if w.far then 1 else 3 -- rows of the round edge
	local count = #turns
	local first = {}

	-- The outermost place of a field on a ray from the middle.
	local function reachOf(field: any, x: number, y: number, z: number): number
		local r, inner, outer = 2.6, 0.2, 2.6
		for _ = 1, 40 do
			local d = field(x * r, y * r, z * r)
			if abs(d) < 0.0015 then
				break
			end
			if d > 0 then
				outer = r
			else
				inner = r
			end
			r -= d * 0.85
			-- A field steeper than a distance throws it past the place, further every time: then halve.
			if inner > 0.2 and (r <= inner or r >= outer) then
				r = (inner + outer) / 2
			end
			if r < 0.2 then
				return 0.2
			end
		end
		return math.min(r, 2.6)
	end

	local wall = o.wall
	local body = if wall then form else near
	local lines: { { any } } = {}
	for i, turn in turns do
		local s, k = sin(rad(turn)), cos(rad(turn))
		local high = line(turn)
		-- Where the skin (or the outside of what is worn) is at this height.
		local flat = if wall then 2 else 1.6
		for _ = 1, 24 do
			flat = math.max(flat - body(s * flat, high, -k * flat) * 0.9, 0.05)
		end
		local start = atan2(high, flat)
		local skin0 = sqrt(high * high + flat * flat)
		local last = rad(top)
		local column = {}
		-- Partly around: the ends lie under the others.
		local held = 1
		if not whole then
			held = soft(math.min(turn - from, to - turn) / (o.fade or 16))
		end
		local function at(el: number, share: number)
			local x, y, z = s * cos(el), sin(el), -k * cos(el)
			local out = reachOf(form, x, y, z)
			local skin = if wall then out - wall else reachOf(near, x, y, z)
			local r = skin + (out - skin) * share * held - 0.03 * (1 - held)
			table.insert(column, V3(x * r, y * r, z * r))
		end
		do
			local x, y, z = s * cos(start), sin(start), -k * cos(start)
			local r = skin0 - (wall or 0.05)
			table.insert(column, V3(x * r, y * r, z * r))
		end
		local along = edge / skin0
		for q = 1, curve do
			local a = q / (curve + 1) * math.pi / 2
			at(start + along * (1 - cos(a)), thin * sin(a))
		end
		for r = 0, rows - (if pole then 1 else 0) do
			local t = r / rows
			-- Closer together near the edge, where the form swells.
			local el = start + along + (last - start - along) * (0.72 * t + 0.28 * t * t)
			local far = (el - start - along) * skin0
			local share = thin + (1 - thin) * sin(soft(far / reach) * math.pi / 2)
			if not pole and r == rows then
				share = -0.1
			end
			at(el, share)
		end
		lines[i] = column
	end
	local many = #lines[1]
	for i = 1, count do
		for r, p in lines[i] do
			local index = shape:Vertex(p.X + HEAD.X, p.Y + HEAD.Y, p.Z + HEAD.Z)
			if r == 1 then
				first[i] = index
			end
		end
	end
	local colour = w.colours.hair
	for i = 1, if whole then count else count - 1 do
		local a, b = first[i], first[i % count + 1]
		for r = 0, many - 2 do
			shape:Quad(a + r, a + r + 1, b + r + 1, b + r, colour, -1, owner)
		end
	end
	if pole then
		local r = reachOf(form, 0, 1, 0)
		local middle = shape:Vertex(HEAD.X, HEAD.Y + r, HEAD.Z)
		for i = 1, if whole then count else count - 1 do
			shape:Triangle(first[i] + many - 1, middle, first[i % count + 1] + many - 1, colour, -1, owner)
		end
	end
	shape:Touch()
	return shape
end

-- What is painted on any shape around the head.
function Build.paint(w: any, shape: any, o: any)
	local HEAD = w.M.head
	local HX, HY, HZ = HEAD.X, HEAD.Y, HEAD.Z
	local colour = o.colour
	if type(colour) == "function" then
		shape:Paint(function(x, y, z)
			return colour(x - HX, y - HY, z - HZ)
		end)
		-- Every pixel for itself, not only the corners.
		w.Cut.split(shape, function()
			return 1
		end, function(x, y, z)
			return colour(x - HX, y - HY, z - HZ)
		end)
	elseif colour then
		shape:Paint(function()
			return colour
		end)
	end
	for _, one in o.shapes or {} do
		local inside = one.field
		w.Cut.split(
			shape,
			function(x, y, z, nx, ny, nz)
				return inside(x - HX, y - HY, z - HZ, nx, ny, nz)
			end,
			if type(one.colour) == "function"
				then function(x, y, z, _, _, _, before)
					return one.colour(before, x - HX, y - HY, z - HZ)
				end
				else one.colour
		)
	end
	if o.strands and not w.far then
		local rows: { [number]: any } = {}
		for _, one in o.strands do
			local path, wide = {}, {}
			for i, p in one.path do
				path[i] = if typeof(p) == "Vector3" then p + HEAD else w.Hair.at(p[1], p[2], p[3] or 0.15)
			end
			local list = rows[one.colour] or {}
			rows[one.colour] = list
			local curve = w.Lock.soft(path, 5)
			for i = 1, #curve do
				wide[i] = w.Lock.pick(one.wide, (i - 1) / (#curve - 1))
			end
			table.insert(list, { curve, wide })
		end
		for tone, list in rows do
			w.Cut.split(
				shape,
				w.Cut.strokes(list, o.form and function(x, y, z)
					return o.form(x - HX, y - HY, z - HZ)
				end),
				tone
			)
		end
	end
end

function Build.put(w: any, shape: any, o: any): any
	Build.paint(w, shape, o)
	local HEAD = w.M.head
	local HX, HY, HZ = HEAD.X, HEAD.Y, HEAD.Z
	local shade = o.shade
	return w:Put(shape, {
		name = o.name or "shell",
		finish = o.finish or (if w.awake then "shine" else "hair"),
		bind = o.bind or "neck",
		home = "neck",
		line = o.ink,
		thin = o.thin or 0.6,
		tones = if shade
			then {
				drawn = function(x, y, z, nx, ny, nz)
					return shade(x - HX, y - HY, z - HZ, nx, ny, nz)
				end,
			}
			else o.tones,
		after = o.after,
	})
end

-- Folds of cloth that runs around the head or the neck: { from, height, to, height, half width, sag }, degrees and studs.
function Build.folds(list: any): any
	return function(a: number, b: number, c: number): number
		local t, best = Build.turn(a, c), -1
		local far = math.max(sqrt(a * a + c * c), 0.3)
		for _, one in list do
			local u = (t - one[1]) / (one[3] - one[1])
			if u > 0 and u < 1 then
				local y = one[2] + (one[4] - one[2]) * u + (one[6] or 0) * sin(math.pi * u)
				best = math.max(best, one[5] * sin(math.pi * u ^ 0.8) - abs(b - y))
			else
				-- As far as the nearer end is.
				local over = (if u < 0 then -u else u - 1) * abs(rad(one[3] - one[1])) * far
				local y = if u < 0 then one[2] else one[4]
				best = math.max(best, -sqrt(over * over + (b - y) ^ 2))
			end
		end
		return best
	end
end

function Build.shadow(w: any, line: any, much: number)
	local area = {}
	for i = 0, 44 do
		local x = 0.9 - i * 1.8 / 44
		-- The height of the line there, as the picture sees it.
		local high = 0.4
		for _ = 1, 10 do
			local z = w.Head.front(x, high) or -0.2
			high = line(Build.turn(x, z))
		end
		table.insert(area, -x)
		table.insert(area, high - much)
	end
	for _, v in { 0.9, 0.9, -0.9, 0.9 } do
		table.insert(area, v)
	end
	w.fringe = w.fringe or {}
	table.insert(w.fringe, { area = area })
end

return Build
