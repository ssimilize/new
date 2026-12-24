--[[
	Dot: pictures of dots, made thick. A thing of Pixel Land is drawn as rows of letters, one letter for one dot, and becomes a slab of
	cubes: every dot can be counted, nothing is round, nothing is slanted. Front and back carry the same picture.

		Dot.PAL                                    letter -> colour. "." is air
		Dot.sprite(Shape, rows, { size, deep, pal, back })       rows from top to bottom. size = studs per dot, deep = dots of depth.
		                                           Its middle is x = 0, its foot y = 0, z = 0 the middle of its depth
		Dot.layers(Shape, { { rows, z, deep }, ... }, options)   several on top of each other: a nose stands out, a shadow lies behind
		Dot.block(Shape, w, h, d, colour)          a cuboid with a light upper and a dark lower edge
		Dot.ring(Shape, n, thick, deep, paint)     a "circle" out of dots, n across. paint(angle, dot) -> colour or letter
		Dot.canvas(w, h) -> canvas                 to paint larger pictures on: Oval(cx, cy, rx, ry, letter, on), Rect(x0, y0, x1, y1,
		                                           letter, on), Poly(points, letter, on), Put(rows, x, y), Mirror(), Rim(letter),
		                                           Rows(). x to the right, y down, from 1; on = only over this letter
		Dot.lit(shape)                             light from above in three tones, like somebody with four colours would paint it
		Dot.with(make, body)                       the pieces of a recipe
]]

type Any = any

local Dot = {}

Dot.PAL = {
	k = 0x1A1433, -- ink
	w = 0xFFFFFF,
	W = 0xC9D6F2, -- white in the shade
	g = 0x4CC94A,
	G = 0x2A9440,
	l = 0xA6EE5A, -- grass in the light
	b = 0xC9793A, -- earth
	B = 0x8E4A28,
	y = 0xFFCC1A,
	Y = 0xE08A0C,
	h = 0xFFF2A0, -- a shine
	r = 0xF23C4E,
	R = 0xAE1C46,
	p = 0xFF8FB4, -- pink
	v = 0x9A5CEB, -- violet
	V = 0x5E2CA8,
	u = 0xC79CFF,
	c = 0x4FD8F2, -- cyan
	C = 0x1E8ED0,
	o = 0xFF8A2A,
	s = 0xFFD9B0, -- skin
	t = 0x23C6A0, -- teal
	T = 0x128070,
	m = 0x8E98B8, -- stone
	M = 0x58618C,
	n = 0xB9C2DC,
}

function Dot.lit(shape: Any): Any
	local Colour = shape.Colour
	shape:Paint(function(_, _, _, nx, ny, nz, old)
		if ny > 0.7 then
			return Colour.mix(old, 0xFFFFFF, 0.3)
		elseif ny < -0.7 then
			return Colour.mix(old, 0x2A1C68, 0.42)
		elseif math.abs(nx) > 0.7 then
			return Colour.mix(old, 0x2A1C68, 0.24)
		end
		return if nz < -0.7 then Colour.mix(old, 0x2A1C68, 0.08) else old
	end)
	return shape:Calm(0.85)
end

local function read(rows: { string }): (number, number, (number, number) -> string)
	local wide = 0
	for _, row in rows do
		wide = math.max(wide, #row)
	end
	return wide,
		#rows,
		function(x: number, y: number): string
			local row = rows[y]
			if not row or x < 1 or x > #row then
				return "."
			end
			return string.sub(row, x, x)
		end
end

function Dot.sprite(Shape: Any, rows: { string }, options: Any?): Any
	local o = options or {}
	local size, deep, pal = o.size or 1, (o.deep or 2) * (o.size or 1), o.pal or {}
	local wide, high, at = read(rows)
	local out = Shape.new()
	local owner = out:Part("box")
	local function tint(letter: string): any
		return Shape.Colour.of(pal[letter] or Dot.PAL[letter] or 0xFF00FF)
	end
	local ids = {}
	-- Every corner once per face, so that edges stay hard.
	local function corner(face: string, x: number, y: number, z: number): number
		local key = face .. x .. "," .. y .. "," .. z
		if not ids[key] then
			ids[key] = out:Vertex((x - wide / 2) * size, (high - y) * size, z * deep / 2)
		end
		return ids[key]
	end
	local function quad(face: string, p: { { number } }, letter: string)
		local v = {}
		for i, q in p do
			v[i] = corner(face, q[1], q[2], q[3])
		end
		out:Quad(v[1], v[2], v[3], v[4], tint(letter), 0.5, owner)
	end
	-- Front and back: runs of one colour in a row, joined with the same run below.
	local done = {}
	for y = 1, high do
		for x = 1, wide do
			local letter = at(x, y)
			if letter ~= "." and not done[y * 1000 + x] then
				local till = x
				while till < wide and at(till + 1, y) == letter and not done[y * 1000 + till + 1] do
					till += 1
				end
				local low = y
				while low < high do
					local same = true
					for i = x, till do
						if at(i, low + 1) ~= letter or done[(low + 1) * 1000 + i] then
							same = false
							break
						end
					end
					if not same then
						break
					end
					low += 1
				end
				for j = y, low do
					for i = x, till do
						done[j * 1000 + i] = true
					end
				end
				quad(
					"f",
					{ { x - 1, low, 1 }, { till, low, 1 }, { till, y - 1, 1 }, { x - 1, y - 1, 1 } },
					letter
				)
				if o.back ~= false then
					quad(
						"b",
						{ { till, low, -1 }, { x - 1, low, -1 }, { x - 1, y - 1, -1 }, { till, y - 1, -1 } },
						letter
					)
				end
			end
		end
	end
	-- The rims, where a dot has air beside it.
	for y = 1, high do
		local x = 1
		while x <= wide do
			local letter = at(x, y)
			local top, low = letter ~= "." and at(x, y - 1) == ".", letter ~= "." and at(x, y + 1) == "."
			for k, open in { top, low } do
				if open then
					local dy = if k == 1 then -1 else 1
					-- Only where the run begins.
					if not (at(x - 1, y) == letter and at(x - 1, y + dy) == ".") then
						local till = x
						while at(till + 1, y) == letter and at(till + 1, y + dy) == "." do
							till += 1
						end
						if k == 1 then
							quad("t", {
								{ x - 1, y - 1, 1 },
								{ till, y - 1, 1 },
								{ till, y - 1, -1 },
								{ x - 1, y - 1, -1 },
							}, letter)
						else
							quad(
								"l",
								{ { x - 1, y, -1 }, { till, y, -1 }, { till, y, 1 }, { x - 1, y, 1 } },
								letter
							)
						end
					end
				end
			end
			x += 1
		end
	end
	for x = 1, wide do
		for y = 1, high do
			local letter = at(x, y)
			if letter ~= "." then
				for k = -1, 1, 2 do
					if at(x + k, y) == "." and not (at(x, y - 1) == letter and at(x + k, y - 1) == ".") then
						local till = y
						while at(x, till + 1) == letter and at(x + k, till + 1) == "." do
							till += 1
						end
						local e = if k < 0 then x - 1 else x
						quad(
							"s" .. k,
							if k > 0
								then { { e, till, 1 }, { e, till, -1 }, { e, y - 1, -1 }, { e, y - 1, 1 } }
								else {
									{ e, till, -1 },
									{ e, till, 1 },
									{ e, y - 1, 1 },
									{ e, y - 1, -1 },
								},
							letter
						)
					end
				end
			end
		end
	end
	return out
end

function Dot.layers(Shape: Any, list: { any }, options: Any?): Any
	local o = options or {}
	local out = Shape.new()
	for _, row in list do
		local one =
			Dot.sprite(Shape, row[1], { size = o.size, deep = row[3] or o.deep, pal = o.pal, back = row[4] })
		out:Add(one, 0, 0, (row[2] or 0) * (o.size or 1))
	end
	return out
end

function Dot.block(Shape: Any, w: number, h: number, d: number, colour: any): Any
	return Shape.box(Vector3.new(w, h, d), { colour = colour }):Soft(0)
end

function Dot.ring(Shape: Any, n: number, thick: number, size: number, deep: number, paint: any): Any
	local rows = {}
	local r = n / 2
	for y = 1, n do
		local row = {}
		for x = 1, n do
			local dx, dy = x - 0.5 - r, r - (y - 0.5)
			local far = math.sqrt(dx * dx + dy * dy)
			row[x] = if far <= r + 0.05 and far > r - thick
				then paint(math.atan2(dy, dx), far - (r - thick), x, y)
				else "."
		end
		rows[y] = table.concat(row)
	end
	return Dot.sprite(Shape, rows, { size = size, deep = deep }):Move(0, -n * size / 2, 0)
end

local Canvas = {}
Canvas.__index = Canvas

function Dot.canvas(wide: number, high: number): Any
	local dots = {}
	for y = 1, high do
		dots[y] = table.create(wide, ".")
	end
	return setmetatable({ wide = wide, high = high, dots = dots }, Canvas)
end

function Canvas.Fill(self: Any, inside: (number, number) -> boolean, letter: string, on: string?): Any
	for y = 1, self.high do
		for x = 1, self.wide do
			local old = self.dots[y][x]
			if (not on or string.find(on, old, 1, true)) and inside(x, y) then
				self.dots[y][x] = letter
			end
		end
	end
	return self
end

function Canvas.Oval(
	self: Any,
	cx: number,
	cy: number,
	rx: number,
	ry: number,
	letter: string,
	on: string?
): Any
	return self:Fill(function(x, y)
		return ((x - cx) / rx) ^ 2 + ((y - cy) / ry) ^ 2 <= 1
	end, letter, on)
end

function Canvas.Rect(
	self: Any,
	x0: number,
	y0: number,
	x1: number,
	y1: number,
	letter: string,
	on: string?
): Any
	return self:Fill(function(x, y)
		return x >= x0 and x <= x1 and y >= y0 and y <= y1
	end, letter, on)
end

function Canvas.Poly(self: Any, points: { { number } }, letter: string, on: string?): Any
	return self:Fill(function(x, y)
		local inside = false
		local j = #points
		for i = 1, #points do
			local a, b = points[i], points[j]
			if (a[2] > y) ~= (b[2] > y) and x < (b[1] - a[1]) * (y - a[2]) / (b[2] - a[2]) + a[1] then
				inside = not inside
			end
			j = i
		end
		return inside
	end, letter, on)
end

-- Lays rows of letters on it, their upper left dot at x, y; air leaves what is there.
function Canvas.Put(self: Any, rows: { string }, x: number, y: number): Any
	for dy, row in rows do
		for dx = 1, #row do
			local letter = string.sub(row, dx, dx)
			local line = self.dots[y + dy - 1]
			if letter ~= "." and line and line[x + dx - 1] then
				line[x + dx - 1] = letter
			end
		end
	end
	return self
end

-- The left half once more on the right, turned round.
function Canvas.Mirror(self: Any): Any
	for y = 1, self.high do
		for x = 1, self.wide // 2 do
			self.dots[y][self.wide + 1 - x] = self.dots[y][x]
		end
	end
	return self
end

-- A line one dot wide around everything that is there.
function Canvas.Rim(self: Any, letter: string): Any
	local new = {}
	for y = 1, self.high do
		for x = 1, self.wide do
			if self.dots[y][x] == "." then
				for _, d in { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } } do
					local line = self.dots[y + d[2]]
					local there = line and line[x + d[1]]
					if there and there ~= "." then
						table.insert(new, { x, y })
						break
					end
				end
			end
		end
	end
	for _, p in new do
		self.dots[p[2]][p[1]] = letter
	end
	return self
end

function Canvas.Rows(self: Any): { string }
	local rows = {}
	for y, line in self.dots do
		rows[y] = table.concat(line)
	end
	return rows
end

function Dot.with(make: Any, body: Any): { any }
	return { make.Craft.piece(body, "Plaster", { tile = false }) }
end

return Dot
