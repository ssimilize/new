--!native
--!optimize 2
--[[
	Fold: things folded out of paper. Every surface is a flat panel with one tone, hard at the crease, and has two sides: the white
	one, and the printed one that shows wherever a corner is folded over. Nothing here is round.

		local fold = Fold.new(w, { paper, print, dots, thick = 0.02, over = fn })
		fold:Panel({ Vector3 }, { back = true, light = Vector3, name })     a flat convex piece, its corners counter-clockwise seen
		                                    from its good side. back = its good side is the printed one. Panels that share two
		                                    corners are one sheet with a crease there; every other edge is cut. from = a place its
		                                    good side looks away from (along = the axis there, usually upright): order is free then
		fold:Strip(above, below, { back, every = fn(i) -> options }, closed?)     quads between two rows of places, from her left
		                                    to her right as one looks at them (outside = towards the viewer)
		fold:Put(options)                   sews it: w:Put with the painting, the ink and no thinning
			over(colour, x, y, z, front, panel) -> colour     the last word on every point: ink that ran over it
		Fold.tone(colour, level)            0 = in the light, 1 = turned away, 2 = in the shade: violet, as in Toon Meadows

	How it is painted: with p, q = the place on the panel in studs and h = which panel and side; so the picture stays sharp and stays on
	the paper however the arm bends.
]]
type Any = any
local V = Vector3.new
local floor, abs, max, min, sqrt, sin = math.floor, math.abs, math.max, math.min, math.sqrt, math.sin

local Fold = {}
Fold.__index = Fold

-- From her upper right, a little from the front: the shade of all sheets.
Fold.LIGHT = V(0.42, 0.74, -0.52).Unit

local KEEP = { { 1, 1, 1 }, { 0.93, 0.895, 0.955 }, { 0.79, 0.735, 0.9 } }
function Fold.tone(colour: number, level: number): number
	local keep = KEEP[level + 1]
	return floor((colour // 65536) * keep[1] + 0.5) * 65536
		+ floor((colour // 256 % 256) * keep[2] + 0.5) * 256
		+ floor((colour % 256) * keep[3] + 0.5)
end

local function key(p: Vector3): string
	return floor(p.X * 500 + 0.5) .. " " .. floor(p.Y * 500 + 0.5) .. " " .. floor(p.Z * 500 + 0.5)
end

function Fold.new(w: Any, o: Any): Any
	return setmetatable({
		w = w,
		o = o,
		thick = o.thick or 0.02,
		panels = {},
		places = {}, -- [n] = { at, normal, out }
		of = {}, -- key -> n
		edges = {}, -- "a b" -> { panels }
	}, Fold)
end

function Fold:_place(p: Vector3): number
	local k = key(p)
	local n = self.of[k]
	if not n then
		n = #self.places + 1
		self.of[k] = n
		self.places[n] = { at = p, normal = Vector3.zero, out = Vector3.zero }
	end
	return n
end

function Fold:Panel(points: { Vector3 }, options: Any?): Any
	local o = options or {}
	local n = #points
	-- Newell: right for four corners that do not lie quite in one plane.
	local normal, middle = Vector3.zero, Vector3.zero
	for i, p in points do
		normal += p:Cross(points[i % n + 1])
		middle += p / n
	end
	if normal.Magnitude < 1e-7 then
		return nil
	end
	normal = normal.Unit
	if o.from then
		-- Its good side looks away from that place (counted across `along`, usually upright).
		local along = o.along or V(0, 1, 0)
		local away = middle - o.from
		away -= along * away:Dot(along)
		if normal:Dot(away) < 0 then
			local turned = table.create(n)
			for i = 1, n do
				turned[i] = points[n + 1 - i]
			end
			points, normal = turned, -normal
		end
	end
	local A = (points[2] - points[1])
	A = (A - normal * A:Dot(normal)).Unit
	local B = normal:Cross(A)
	local panel = {
		index = #self.panels + 1,
		normal = normal,
		at = middle,
		A = A,
		B = B,
		ids = {},
		flat = {},
		back = o.back == true,
		light = o.light,
		name = o.name,
		o = o,
	}
	for i, p in points do
		local id = self:_place(p)
		panel.ids[i] = id
		panel.flat[i] = { (p - middle):Dot(A), (p - middle):Dot(B) }
		-- (Each corner counts with its own angle: a fan of slivers does not pull the edge its way.)
		local a, b = points[(i - 2) % n + 1] - p, points[i % n + 1] - p
		local angle = math.acos(math.clamp(a.Unit:Dot(b.Unit), -1, 1))
		self.places[id].normal += normal * angle
	end
	for i = 1, n do
		local a, b = panel.ids[i], panel.ids[i % n + 1]
		local k = min(a, b) * 65536 + max(a, b)
		local list = self.edges[k] or {}
		self.edges[k] = list
		table.insert(list, { panel = panel, i = i })
	end
	table.insert(self.panels, panel)
	return panel
end

function Fold:Strip(above: { Vector3 }, below: { Vector3 }, options: Any?, closed: boolean?)
	local o = options or {}
	local n = #above
	for i = 1, if closed then n else n - 1 do
		local j = i % n + 1
		local own = if o.every then o.every(i) or o else o
		local a, b, c, d = above[i], below[i], below[j], above[j]
		if (a - d).Magnitude < 1e-3 then
			self:Panel({ a, b, c }, own)
		elseif (b - c).Magnitude < 1e-3 then
			self:Panel({ a, b, d }, own)
		elseif own.cross then
			-- Folded once more from corner to corner.
			if (i + own.cross) % 2 == 0 then
				self:Panel({ a, b, c }, own)
				self:Panel({ a, c, d }, own)
			else
				self:Panel({ a, b, d }, own)
				self:Panel({ b, c, d }, own)
			end
		else
			self:Panel({ a, b, c, d }, own)
		end
	end
end

-- What every edge is: cut, a ridge, a valley, or softly bent. And where the ink stands out at the cut ones.
function Fold:_settle()
	for _, list in self.edges do
		if #list == 1 then
			local panel, i = list[1].panel, list[1].i
			local n = #panel.ids
			local a, b = self.places[panel.ids[i]], self.places[panel.ids[i % n + 1]]
			local out = (b.at - a.at):Cross(panel.normal)
			if out.Magnitude > 1e-6 then
				out = out.Unit
				a.out += out
				b.out += out
			end
			panel.edge = panel.edge or {}
			panel.edge[i] = "cut"
		else
			for _, one in list do
				local other = if list[1] == one then list[2].panel else list[1].panel
				local bend = one.panel.normal:Dot(other.normal)
				one.panel.edge = one.panel.edge or {}
				one.panel.edge[one.i] = if bend > 0.999
					then "flat"
					elseif bend > 0.9 then "soft" -- bent, never creased: only its tone tells it
					elseif (other.at - one.panel.at):Dot(one.panel.normal) < 0 then "ridge"
					else "valley"
			end
		end
	end
	for _, place in self.places do
		place.normal = if place.normal.Magnitude > 1e-4 then place.normal.Unit else V(0, 1, 0)
		place.out = if place.out.Magnitude > 1e-4 then place.out.Unit else Vector3.zero
	end
end

function Fold:_shape(): Any
	local w, half = self.w, self.thick / 2
	local shape = w.Shape.new()
	shape.p, shape.q, shape.h, shape.long = {}, {}, {}, 1
	local owner = shape:Part("box")
	for _, panel in self.panels do
		for side = 0, 1 do
			local ids = {}
			for i, id in panel.ids do
				local place = self.places[id]
				-- The two sides lie a sheet apart; at a sharp crease a little more, or they would meet.
				local much = half / max(place.normal:Dot(panel.normal), 0.5)
				local at = place.at + place.normal * (if side == 0 then much else -much)
				local n = shape:Vertex(at.X, at.Y, at.Z)
				shape.p[n], shape.q[n], shape.h[n] =
					panel.flat[i][1], panel.flat[i][2], panel.index * 2 + side
				ids[i] = n
			end
			local colour = if (side == 1) ~= panel.back then self.o.print else self.o.paper
			for i = 2, #ids - 1 do
				if side == 0 then
					shape:Triangle(ids[1], ids[i], ids[i + 1], colour, 1, owner)
				else
					shape:Triangle(ids[1], ids[i + 1], ids[i], colour, 1, owner)
				end
			end
		end
	end
	shape._hull = function(line: number): Any
		return self:_ink(line)
	end
	return shape
end

function Fold:_ink(line: number): Any
	local shape = self.w.Shape.new()
	local owner = shape:Part("box")
	local front, behind = {}, {}
	shape.u, shape.v, shape.w = {}, {}, {}
	local much = line + self.thick / 2
	for i, place in self.places do
		local edge = place.out * line * 1.05
		for side = 1, -1, -2 do
			local at = place.at + place.normal * (much * side) + edge
			local n = shape:Vertex(at.X, at.Y, at.Z)
			shape.u[n], shape.v[n], shape.w[n] =
				place.normal.X * side, place.normal.Y * side, place.normal.Z * side
			if side == 1 then
				front[i] = n
			else
				behind[i] = n
			end
		end
	end
	for _, panel in self.panels do
		local ids = panel.ids
		for i = 2, #ids - 1 do
			shape:Triangle(front[ids[1]], front[ids[i]], front[ids[i + 1]], 0, 1, owner)
			shape:Triangle(behind[ids[1]], behind[ids[i + 1]], behind[ids[i]], 0, 1, owner)
		end
		for i = 1, #ids do
			if panel.edge[i] == "cut" then
				local a, b = ids[i], ids[i % #ids + 1]
				shape:Triangle(front[a], behind[a], behind[b], 0, 1, owner)
				shape:Triangle(front[a], behind[b], front[b], 0, 1, owner)
			end
		end
	end
	shape._settled = shape.f
	return shape
end

-- How far a place on a panel is from its edges: { cut, ridge, valley }.
local function edges(panel: Any, p: number, q: number): (number, number, number)
	local cut, ridge, valley = 9, 9, 9
	local flat = panel.flat
	local n = #flat
	for i = 1, n do
		local kind = panel.edge[i]
		if kind == "flat" or kind == "soft" then
			continue
		end
		local a, b = flat[i], flat[i % n + 1]
		local dx, dy = b[1] - a[1], b[2] - a[2]
		local long = sqrt(dx * dx + dy * dy)
		local t = ((p - a[1]) * dx + (q - a[2]) * dy) / (long * long)
		local d = abs((p - a[1]) * dy - (q - a[2]) * dx) / long
		if kind == "cut" then
			cut = min(cut, d)
		else
			-- A crease is drawn by hand: it thins out and stops before the corner.
			local ends = min(t, 1 - t) * long
			d += max(0, 0.05 - ends) * 0.25
			if kind == "ridge" then
				ridge = min(ridge, d)
			else
				valley = min(valley, d)
			end
		end
	end
	return cut, ridge, valley
end
Fold.edges = edges

function Fold:_paint(): any
	local w, o = self.w, self.o
	local mix = w.Colour.mix
	local over = o.over
	local far = w.far
	local rows = {}
	for _, panel in self.panels do
		for side = 0, 1 do
			local printed = (side == 1) ~= panel.back
			local normal = if side == 0 then panel.normal else -panel.normal
			-- (Painted light: as much from behind as from in front. The camera is behind her most of the time.)
			local from = panel.light or o.light
			local light = if from
				then normal:Dot(from)
				else normal.X * Fold.LIGHT.X + normal.Y * Fold.LIGHT.Y - abs(normal.Z) * Fold.LIGHT.Z
			local level = panel.o.level or (if light > 0.38 then 0 elseif light > -0.12 then 1 else 2)
			if side == 1 and not panel.o.level then
				level = max(level, 1) -- inside it is never quite light
			end
			local base = Fold.tone(if printed then o.print else o.paper, level)
			rows[panel.index * 2 + side] = {
				panel = panel,
				printed = printed,
				front = side == 0,
				level = level,
				base = base,
				dots = Fold.tone(o.dots, level),
				lip = mix(base, 0xFFFFFF, 0.75),
				ridge = mix(base, w.ink, 0.86),
				valley = mix(base, w.ink, 0.9),
				deep = Fold.tone(base, 1),
			}
		end
	end
	local STEP = o.step or 0.062
	return function(p: number, q: number, h: number): number
		local row = rows[floor(h + 0.5)]
		local panel = row.panel
		local colour = row.base
		if row.printed then
			-- Dots in rows that stand between each other, larger towards one end of the sheet: a cheap print, seen near.
			local u, v = (p * 0.8 + q * 0.6) / STEP, (q * 0.8 - p * 0.6) / STEP
			local line = floor(v)
			u += line % 2 * 0.5
			local du, dv = u % 1 - 0.5, v % 1 - 0.5
			local size = math.clamp(0.33 + 0.16 * sin(p * 2.3 + q * 1.7 + panel.index), 0.16, 0.47)
			if du * du + dv * dv < size * size then
				colour = row.dots
			end
		end
		local at = nil
		if o.draw then
			at = panel.at + panel.A * p + panel.B * q
			colour = o.draw(colour, at.X, at.Y, at.Z, row.front, panel, p, q, row.level) or colour
		end
		local cut, ridge, valley = edges(panel, p, q)
		if far then
			if min(ridge, valley) < 0.012 then
				colour = row.valley
			end
		else
			if valley < 0.05 then
				colour = if valley < 0.0105 then row.valley else row.deep
			elseif ridge < 0.0095 then
				colour = row.ridge
			elseif ridge < 0.028 then
				colour = row.lip -- the paper is worn there
			end
			if cut < 0.02 then
				colour = row.lip
			end
		end
		if over then
			at = at or panel.at + panel.A * p + panel.B * q
			colour = over(colour, at.X, at.Y, at.Z, row.front, panel, row.level) or colour
		end
		return colour
	end
end

function Fold:Put(options: Any): Any
	self:_settle()
	local put = table.clone(options)
	put.base = self:_paint()
	put.tones = false
	put.thin = false
	put.line = if options.line == nil then 0.032 else options.line
	return self.w:Put(self:_shape(), put)
end

return Fold
