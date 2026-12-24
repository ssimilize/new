--!native
--[[
	Small: little things that hang and sit on heads. Shapes around their own middle; place them with Shape:Add(shape, CFrame).

		Small.ball(w, r, colour, { sides = 14, rows = 8, flat = 1 (its height), front = 1 })
		Small.bead(w, r, colour, { sides = 7, rows = 4, flat = 1 })      a round one with as few triangles as can be
		Small.bell(w, r, colour)      a round bell with its band, a hole and a slit, hanging down from the origin
		Small.ring(w, r, thick, colour, { sides = 20, high = 1, around = 7, half = false })      a round ring around Y
		Small.disc(w, rows, colour, sides)      turned around Z, looking to -Z: rows of { z, radius } from behind to
		      the front; colour may be fn(piece): 1 = between the first two rows
		Small.plate(w, outline, { front = fn(s) -> z, back = fn(s) -> z, rings = 4, middle = { x, y }, colour })
		      a puffy or hollow plate that looks to -Z: outline = { { x, y } } going around, seen from its middle; s = 1 at the
		      edge, 0 in the middle; back = false: none. Without front and back a cushion `thick` = 0.12 deep
		Small.slab(w, outline, { thick = 0.3, rim = 0.12, side, border, face, middle })      a flat slice that looks to -Z and to +Z: a
		      side, a border of `rim` (a share of the way to its middle) and the face within: bread, a sign, a lamp
		Small.smooth(points, steps) -> outline      a soft closed line through a few points; { x, y, true } stays a corner
		Small.at(w, offset, turn) -> { on, at, bind, home }      for w:Put: a place counted from the middle of the head, so that
		      what is painted on the shape is painted in its own space
		Small.on(w, frame, bind) -> { ... }      the same for a place in the space of the bind pose, on a bone of a chain
]]

local Small = {}

function Small.ball(w: any, r: number, colour: any, options: any?): any
	local o = options or {}
	local many = if w.far then 4 else o.rows or 8
	local rows = {}
	for i = 0, many do
		local a = math.pi * i / many
		local wide = math.max(r * math.sin(a), 0.004)
		rows[i + 1] = { -r * (o.flat or 1) * math.cos(a), wide, wide * (o.front or 1) }
	end
	return w.Loft.make(rows, {
		sides = if w.far then 7 else o.sides or 14,
		colour = colour,
		crisp = 80,
		bottom = false,
		top = false,
	})
end

function Small.bead(w: any, r: number, colour: any, options: any?): any
	local o = options or {}
	local sides, rows, flat = if w.far then 5 else o.sides or 7, if w.far then 3 else o.rows or 4, o.flat or 1
	local shape = w.Shape.new()
	local owner = shape:Part("ball")
	local low, high = shape:Vertex(0, -r * flat, 0), shape:Vertex(0, r * flat, 0)
	local rings = {}
	for k = 1, rows - 1 do
		local e = math.pi * (k / rows - 0.5)
		rings[k] = {}
		for i = 1, sides do
			local a = math.pi * 2 * (i + (k % 2) * 0.5) / sides
			rings[k][i] = shape:Vertex(
				math.cos(a) * math.cos(e) * r,
				math.sin(e) * r * flat,
				math.sin(a) * math.cos(e) * r
			)
		end
	end
	for i = 1, sides do
		local n = i % sides + 1
		shape:Triangle(low, rings[1][i], rings[1][n], colour, -1, owner)
		shape:Triangle(high, rings[rows - 1][n], rings[rows - 1][i], colour, -1, owner)
		for k = 1, rows - 2 do
			local a, b = rings[k], rings[k + 1]
			if k % 2 == 1 then
				shape:Triangle(a[i], b[n], a[n], colour, -1, owner)
				shape:Triangle(a[i], b[i], b[n], colour, -1, owner)
			else
				shape:Triangle(a[i], b[i], a[n], colour, -1, owner)
				shape:Triangle(a[n], b[i], b[n], colour, -1, owner)
			end
		end
	end
	shape:Touch()
	return shape:Outward() or shape
end

function Small.bell(w: any, r: number, colour: number): any
	local shape = w.Shape.new():Add(Small.ball(w, r, colour), CFrame.new(0, -r * 0.86, 0))
	local dark = w.Colour.mix(colour, 0x2A1008, 0.8)
	local band = w.Cut.shade(colour, 0.9)
	w.Cut.split(shape, function(_, y)
		return r * 0.09 - math.abs(y + r * 0.72)
	end, band)
	w.Cut.split(shape, function(x, y, z)
		if z > 0 then
			return -r
		end
		local hole = r * 0.15 - math.sqrt(x * x + (y + r * 1.02) ^ 2)
		local slit = math.min(r * 0.065 - math.abs(x), y + r * 1.62, -y - r * 1.02)
		return math.max(hole, slit)
	end, dark)
	return shape
end

function Small.ring(w: any, r: number, thick: number, colour: any, options: any?): any
	local o = options or {}
	local many = if w.far then 3 else o.around or 7
	local rows = {}
	-- half: only its outer side, for a ring that sits on something.
	local from, way = 0, math.pi * 2
	if o.half then
		from, way = math.pi * 0.3, math.pi * 1.4
	end
	for i = 0, many do
		local a = from + way * i / many
		rows[i + 1] = { -thick * (o.high or 1) * math.sin(a), r - thick * math.cos(a) }
	end
	return w.Loft.make(rows, {
		sides = if w.far then 8 else o.sides or 20,
		colour = colour,
		crisp = 80,
		top = false,
		bottom = false,
	})
end

function Small.disc(w: any, rows: any, colour: any, sides: number?): any
	local own, many = {}, #rows
	for i, row in rows do
		own[many + 1 - i] = { row[1], math.max(row[2], 0.003) }
	end
	local tone = colour
	if type(colour) == "function" then
		tone = function(row)
			return colour(many - row)
		end
	end
	-- Laid down: what was below looks to the front.
	return w.Shape.new():Add(
		w.Loft.make(own, {
			sides = if w.far then 8 else sides or 18,
			colour = tone,
			crisp = 50,
			top = false,
			bottom = false,
		}),
		CFrame.Angles(math.rad(90), 0, 0)
	)
end

function Small.smooth(points: any, steps: number?): any
	local n, out, count = #points, {}, steps or 4
	for i = 1, n do
		local a, b, c, d = points[(i - 2) % n + 1], points[i], points[i % n + 1], points[(i + 1) % n + 1]
		-- At a corner the line comes in and goes out straight.
		local m0x = if b[3] then c[1] - b[1] else (c[1] - a[1]) / 2
		local m0y = if b[3] then c[2] - b[2] else (c[2] - a[2]) / 2
		local m1x = if c[3] then c[1] - b[1] else (d[1] - b[1]) / 2
		local m1y = if c[3] then c[2] - b[2] else (d[2] - b[2]) / 2
		for s = 0, count - 1 do
			local t = s / count
			local t2, t3 = t * t, t * t * t
			local h0, h1, h2, h3 = 2 * t3 - 3 * t2 + 1, t3 - 2 * t2 + t, 3 * t2 - 2 * t3, t3 - t2
			table.insert(out, {
				h0 * b[1] + h1 * m0x + h2 * c[1] + h3 * m1x,
				h0 * b[2] + h1 * m0y + h2 * c[2] + h3 * m1y,
			})
		end
	end
	return out
end

function Small.slab(w: any, outline: any, o: any): any
	local half, rim = (o.thick or 0.3) / 2, 1 - (o.rim or 0.12)
	local mx, my = 0, 0
	if o.middle then
		mx, my = o.middle[1], o.middle[2]
	end
	local shape = w.Shape.new()
	local owner = shape:Part("ball")
	local count = #outline
	for _, z in { -half, half } do
		for _, much in { 1, rim } do
			for _, p in outline do
				shape:Vertex(mx + (p[1] - mx) * much, my + (p[2] - my) * much, z)
			end
		end
	end
	local front, back = shape:Vertex(mx, my, -half), shape:Vertex(mx, my, half)
	local side, border, face = o.side, o.border or o.side, o.face
	for i = 1, count do
		local j = i % count + 1
		local f, g = i + 2 * count, j + 2 * count
		shape:Quad(i, f, g, j, side, -1, owner)
		shape:Quad(i, j, j + count, i + count, border, -1, owner)
		shape:Quad(f, f + count, g + count, g, border, -1, owner)
		shape:Triangle(i + count, j + count, front, face, -1, owner)
		shape:Triangle(f + count, back, g + count, face, -1, owner)
	end
	shape:Touch()
	return shape:Outward() or shape
end

function Small.plate(w: any, outline: any, options: any?): any
	local o = options or {}
	local half = (o.thick or 0.12) / 2
	local function cushion(s: number): number
		return half * (1 - s ^ 2.4) ^ 0.5
	end
	local front = o.front or function(s)
		return -cushion(s)
	end
	local back = o.back or cushion -- false: nobody sees it from behind
	local rings = if w.far then 2 else o.rings or 4
	local points = outline
	if w.far and #outline > 10 then
		points = {}
		for i = 1, #outline, math.ceil(#outline / 10) do
			table.insert(points, outline[i])
		end
	end
	local count = #points
	local mx, my = 0, 0
	if o.middle then
		mx, my = o.middle[1], o.middle[2]
	else
		for _, p in points do
			mx += p[1] / count
			my += p[2] / count
		end
	end
	local shape = w.Shape.new()
	local owner = shape:Part("ball")
	local colour = o.colour or 0xFFFFFF
	local edge = if o.back == false then front(1) else (front(1) + (back :: any)(1)) / 2
	for _, p in points do
		shape:Vertex(p[1], p[2], edge)
	end
	for side = 1, if o.back == false then 1 else 2 do
		local depth = if side == 1 then front else back
		local last = 0
		for r = 1, rings do
			-- Closer together at the edge, where it bends most.
			local s = 1 - (r / rings) ^ 1.35
			local first = #shape.x
			if r == rings then
				local tip = shape:Vertex(mx, my, depth(0))
				for i = 1, count do
					local j = i % count + 1
					if side == 1 then
						shape:Triangle(last + i, tip, last + j, colour, -1, owner)
					else
						shape:Triangle(last + i, last + j, tip, colour, -1, owner)
					end
				end
				break
			end
			for _, p in points do
				shape:Vertex(mx + (p[1] - mx) * s, my + (p[2] - my) * s, depth(s))
			end
			for i = 1, count do
				local j = i % count + 1
				if side == 1 then
					shape:Quad(last + i, first + i, first + j, last + j, colour, -1, owner)
				else
					shape:Quad(last + i, last + j, first + j, first + i, colour, -1, owner)
				end
			end
			last = first
		end
	end
	shape:Touch()
	return shape:Outward() or shape
end

function Small.at(w: any, offset: Vector3, turn: CFrame?): any
	local place = CFrame.new(w.M.head + offset) * (turn or CFrame.identity)
	return { on = "neck", at = w.Figure.bind("neck"):Inverse() * place, bind = "neck", home = "neck" }
end

function Small.on(w: any, frame: CFrame, bind: any): any
	return { on = "neck", at = w.Figure.bind("neck"):Inverse() * frame, bind = bind, home = "neck" }
end

-- A shape somewhere else, with everything that was painted on it: `Shape:Add` leaves the rules of Cut behind (tools/lost finds that).
function Small.move(w: any, shape: any, place: CFrame): any
	local new = w.Shape.new():Add(shape, place)
	local rules = shape.rules
	if not rules then
		return new
	end
	local back = place:Inverse()
	local function asked(what: any): any
		if type(what) ~= "function" then
			return what
		end
		return function(x: number, y: number, z: number, a: number?, b: number?, c: number?, ...: any): any
			local at = back * Vector3.new(x, y, z)
			local way = back:VectorToWorldSpace(Vector3.new(a or 0, b or 0, c or 0))
			return what(at.X, at.Y, at.Z, way.X, way.Y, way.Z, ...)
		end
	end
	new.rules = {}
	for n, rule in rules do
		local one = table.clone(rule)
		one.field, one.only = asked(rule.field), asked(rule.only)
		one.inside, one.outside = asked(rule.inside), asked(rule.outside)
		new.rules[n] = one
	end
	return new
end

-- One shape into another, and its paint with it: its rules are asked only inside the box it fills there.
function Small.join(into: any, shape: any, place: CFrame): any
	local rules = shape.rules
	into:Add(shape, place)
	if not rules then
		return into
	end
	local back, near = place:Inverse(), 0.004
	local low, high = Vector3.one * math.huge, Vector3.one * -math.huge
	for n = 1, #shape.x do
		local at = Vector3.new(shape.x[n], shape.y[n], shape.z[n])
		low, high = low:Min(at), high:Max(at)
	end
	local function asked(what: any, off: (any) -> any): any
		if type(what) ~= "function" then
			return what
		end
		return function(x: number, y: number, z: number, a: number?, b: number?, c: number?, ...: any): any
			local at = back * Vector3.new(x, y, z)
			if
				at.X < low.X - near
				or at.Y < low.Y - near
				or at.Z < low.Z - near
				or at.X > high.X + near
				or at.Y > high.Y + near
				or at.Z > high.Z + near
			then
				return off(...)
			end
			local way = back:VectorToWorldSpace(Vector3.new(a or 0, b or 0, c or 0))
			return what(at.X, at.Y, at.Z, way.X, way.Y, way.Z, ...)
		end
	end
	local function same(colour: any): any
		return colour
	end
	into.rules = into.rules or {}
	for _, rule in rules do
		local one = table.clone(rule)
		local none = if rule.half then 1 else -1 -- (a line is where the field is 0, a patch where it is above 0)
		one.field = asked(rule.field, function()
			return none
		end)
		one.inside, one.outside = asked(rule.inside, same), asked(rule.outside, same)
		if rule.outside ~= nil and type(rule.outside) ~= "function" then
			local colour = rule.outside
			one.outside = asked(function()
				return colour
			end, same)
		end
		table.insert(into.rules, one)
	end
	return into
end

return Small
