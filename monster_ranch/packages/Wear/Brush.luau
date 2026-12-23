--!native
--!optimize 2
--[[
	Brush: paints a small picture into a buffer of RGBA bytes, with smooth edges, without any object of the engine. Points
	are given in studs of the thing painted on: u to the right as one looks at it, v up.

		local b = Brush.new(512, { left = -0.86, top = 0.76, wide = 1.72 }, colour)
		b:Fill(path, paint, { inside = mask, alpha = 1 }) -> mask       a closed path { u, v, u, v ... } or a list of them
		b:Stroke(points, widths, paint, options) -> mask                a line that swells: { { u, v } ... }, { studs ... }
		Brush.ring(path, width) -> paths                 the even outline of a closed path, for Fill
		b:Glow(u, v, ru, rv, colour, alpha)                             a soft spot
		b:Mask(path) -> mask                                            only where it would be: for `inside`
		Brush.smooth(points, closed, steps) -> path                     a soft curve through points { { u, v } ... }
		Brush.oval(u, v, ru, rv, turn, square) -> path                  Brush.star(u, v, r, thin, points, turn) -> path
		b.pixels                                                        side * side * 4 bytes, top row first

	paint: a colour 0xRRGGBB, or { colours = { top, middle?, bottom }, from = v, to = v }: from above to below.
]]

local Brush = {}
Brush.__index = Brush

type Any = any

local floor, ceil, min, max, abs, sqrt = math.floor, math.ceil, math.min, math.max, math.abs, math.sqrt
local sin, cos, pi = math.sin, math.cos, math.pi

function Brush.new(side: number, view: Any, colour: number): Any
	local pixels = buffer.create(side * side * 4)
	local r, g, b = colour // 65536, colour // 256 % 256, colour % 256
	local word = r + g * 256 + b * 65536 + 255 * 16777216
	for i = 0, side * side - 1 do
		buffer.writeu32(pixels, i * 4, word)
	end
	return setmetatable({
		side = side,
		pixels = pixels,
		scale = side / view.wide,
		left = view.left,
		top = view.top,
	}, Brush)
end

-- The same picture once more: features are painted over a ground that is made once.
function Brush:Copy(): Any
	local other = table.clone(self)
	other.pixels = buffer.create(buffer.len(self.pixels))
	buffer.copy(other.pixels, 0, self.pixels)
	return setmetatable(other, Brush)
end

-- ─── Paths ──────────────────────────────────────────────────────────────────────────

function Brush.smooth(points: { Any }, closed: boolean?, steps: number?): { number }
	local n, many = #points, steps or 8
	local out = {}
	local function at(i: number): Any
		if closed then
			return points[(i - 1) % n + 1]
		end
		return points[math.clamp(i, 1, n)]
	end
	for i = 1, if closed then n else n - 1 do
		local a, b, c, d = at(i - 1), at(i), at(i + 1), at(i + 2)
		for s = 0, many - 1 do
			local t = s / many
			local t2, t3 = t * t, t * t * t
			for k = 1, 2 do
				table.insert(
					out,
					0.5
						* (
							2 * b[k]
							+ (c[k] - a[k]) * t
							+ (2 * a[k] - 5 * b[k] + 4 * c[k] - d[k]) * t2
							+ (3 * b[k] - a[k] - 3 * c[k] + d[k]) * t3
						)
				)
			end
		end
	end
	if not closed then
		table.insert(out, points[n][1])
		table.insert(out, points[n][2])
	end
	return out
end

function Brush.oval(u: number, v: number, ru: number, rv: number, turn: number?, square: number?): { number }
	local out, power = {}, 2 / (square or 2)
	local c, s = cos(math.rad(turn or 0)), sin(math.rad(turn or 0))
	for i = 0, 39 do
		local a = i / 40 * 2 * pi
		local p, q = cos(a), sin(a)
		p = math.sign(p) * abs(p) ^ power * ru
		q = math.sign(q) * abs(q) ^ power * rv
		table.insert(out, u + p * c - q * s)
		table.insert(out, v + p * s + q * c)
	end
	return out
end

-- thin: how deep it goes in between two points (0.1 = a glint, 0.5 = a sticker)
function Brush.star(u: number, v: number, r: number, thin: number, points: number?, turn: number?): { number }
	local out, many = {}, (points or 4) * 2
	for i = 0, many - 1 do
		local a = i / many * 2 * pi + pi / 2 + math.rad(turn or 0)
		local far = if i % 2 == 0 then r else r * thin
		table.insert(out, u + cos(a) * far)
		table.insert(out, v + sin(a) * far)
	end
	return out
end

-- ─── Coverage ───────────────────────────────────────────────────────────────────────

-- How much of every pixel lies inside, exactly: every edge adds the area to its right, a sum along the row does the rest.
function Brush:Mask(paths: Any): Any
	if type(paths[1]) == "number" then
		paths = { paths }
	end
	local side, scale, left, top = self.side, self.scale, self.left, self.top
	local ax, ay, bx, by = math.huge, math.huge, -math.huge, -math.huge
	local all = {}
	for _, path in paths do
		local own = table.create(#path)
		for i = 1, #path, 2 do
			local x, y = (path[i] - left) * scale, (top - path[i + 1]) * scale
			own[i], own[i + 1] = x, y
			ax, bx, ay, by = min(ax, x), max(bx, x), min(ay, y), max(by, y)
		end
		table.insert(all, own)
	end
	local x0, y0 = math.clamp(floor(ax), 0, side), math.clamp(floor(ay), 0, side)
	local wide, tall = math.clamp(ceil(bx), 0, side) - x0, math.clamp(ceil(by), 0, side) - y0
	if wide <= 0 or tall <= 0 then
		return { x = 0, y = 0, wide = 0, tall = 0, data = buffer.create(4) }
	end
	local row = wide + 2
	local data = buffer.create(row * tall * 4)
	local function add(i: number, value: number)
		buffer.writef32(data, i * 4, buffer.readf32(data, i * 4) + value)
	end
	for _, own in all do
		local n = #own
		for i = 1, n, 2 do
			local px, py = own[i] - x0, own[i + 1] - y0
			local qx, qy = own[(i + 1) % n + 1] - x0, own[(i + 2) % n + 1] - y0
			if py == qy then
				continue
			end
			local way = 1
			if py > qy then
				px, py, qx, qy, way = qx, qy, px, py, -1
			end
			local slope = (qx - px) / (qy - py)
			if py < 0 then
				px, py = px - py * slope, 0
			end
			local x = px
			for y = floor(py), min(tall, ceil(qy)) - 1 do
				local start = y * row
				local dy = min(y + 1, qy) - max(y, py)
				if dy <= 0 then
					continue
				end
				local after = x + slope * dy
				local d = dy * way
				local xa, xb = min(x, after), max(x, after)
				x = after
				xa, xb = math.clamp(xa, 0, wide), math.clamp(xb, 0, wide)
				local first = floor(xa)
				local last = ceil(xb)
				if last <= first + 1 then
					local middle = (xa + xb) * 0.5 - first
					add(start + first, d * (1 - middle))
					add(start + first + 1, d * middle)
				else
					local share = 1 / (xb - xa)
					local head = 1 - (xa - first)
					local a0 = 0.5 * share * head * head
					local tail = xb - last + 1
					local am = 0.5 * share * tail * tail
					add(start + first, d * a0)
					if last == first + 2 then
						add(start + first + 1, d * (1 - a0 - am))
					else
						local a1 = share * (1.5 - (xa - first))
						add(start + first + 1, d * (a1 - a0))
						for xi = first + 2, last - 2 do
							add(start + xi, d * share)
						end
						local a2 = a1 + (last - first - 3) * share
						add(start + last - 1, d * (1 - a2 - am))
					end
					add(start + last, d * am)
				end
			end
		end
	end
	for y = 0, tall - 1 do
		local sum = 0
		for x = 0, row - 1 do
			local i = (y * row + x) * 4
			sum += buffer.readf32(data, i)
			buffer.writef32(data, i, min(abs(sum), 1))
		end
	end
	return { x = x0, y = y0, wide = wide, tall = tall, row = row, data = data }
end

local function rgb(value: number): (number, number, number)
	return value // 65536, value // 256 % 256, value % 256
end

function Brush:_lay(mask: Any, paint: any, options: Any)
	local side, scale, top = self.side, self.scale, self.top
	local pixels, data = self.pixels, mask.data
	local alpha = if options and options.alpha then options.alpha else 1
	local clip = options and options.inside
	local flat = type(paint) == "number"
	local r, g, b
	local ar, ag, ab, br, bg, bb, cr, cg, cb
	local from, to = 0, 1
	if flat then
		r, g, b = rgb(paint)
	else
		local colours = paint.colours
		local count = #colours
		ar, ag, ab = rgb(colours[1])
		cr, cg, cb = rgb(colours[count])
		if count > 2 then
			br, bg, bb = rgb(colours[2])
		else
			br, bg, bb = (ar + cr) / 2, (ag + cg) / 2, (ab + cb) / 2
		end
		from, to = (top - paint.from) * scale, (top - paint.to) * scale
	end
	for y = mask.y, mask.y + mask.tall - 1 do
		if not flat then
			local t = math.clamp((y + 0.5 - from) / (to - from), 0, 1) * 2
			if t < 1 then
				r, g, b = ar + (br - ar) * t, ag + (bg - ag) * t, ab + (bb - ab) * t
			else
				t -= 1
				r, g, b = br + (cr - br) * t, bg + (cg - bg) * t, bb + (cb - bb) * t
			end
		end
		local row = (y - mask.y) * mask.row
		local inside = clip and y >= clip.y and y < clip.y + clip.tall
		if clip and not inside then
			continue
		end
		for x = 0, mask.wide - 1 do
			local share = buffer.readf32(data, (row + x) * 4) * alpha
			if share <= 0.002 then
				continue
			end
			if clip then
				local cx = x + mask.x - clip.x
				if cx < 0 or cx >= clip.wide then
					continue
				end
				share *= buffer.readf32(clip.data, ((y - clip.y) * clip.row + cx) * 4)
				if share <= 0.002 then
					continue
				end
			end
			local i = (y * side + x + mask.x) * 4
			if share > 0.998 then
				buffer.writeu8(pixels, i, r + 0.5)
				buffer.writeu8(pixels, i + 1, g + 0.5)
				buffer.writeu8(pixels, i + 2, b + 0.5)
			else
				local or_, og, ob =
					buffer.readu8(pixels, i), buffer.readu8(pixels, i + 1), buffer.readu8(pixels, i + 2)
				buffer.writeu8(pixels, i, or_ + (r - or_) * share + 0.5)
				buffer.writeu8(pixels, i + 1, og + (g - og) * share + 0.5)
				buffer.writeu8(pixels, i + 2, ob + (b - ob) * share + 0.5)
			end
		end
	end
end

function Brush:Fill(path: Any, paint: any, options: Any?): Any
	local mask = self:Mask(path)
	self:_lay(mask, paint, options)
	return mask
end

-- widths: whole width at every point; between them it swells evenly. The ends are round, or sharp where the width is 0.
function Brush.ribbon(points: { Any }, widths: { number }, steps: number?): { number }
	local many = steps or 8
	local line = Brush.smooth(points, false, many)
	local count = #line // 2
	local one, two = {}, {}
	for i = 1, count do
		local x, y = line[i * 2 - 1], line[i * 2]
		local p, q = max(i - 1, 1), min(i + 1, count)
		local dx, dy = line[q * 2 - 1] - line[p * 2 - 1], line[q * 2] - line[p * 2]
		local size = max(sqrt(dx * dx + dy * dy), 1e-9)
		dx, dy = dx / size, dy / size
		local at = (i - 1) / many + 1
		local whole = min(floor(at), #widths)
		local a, b = widths[whole], widths[min(whole + 1, #widths)]
		local t = at - whole
		t = t * t * (3 - 2 * t)
		local half = (a + (b - a) * t) / 2
		table.insert(one, { x - dy * half, y + dx * half })
		table.insert(two, { x + dy * half, y - dx * half })
		if (i == 1 or i == count) and half > 1e-4 then
			local side = if i == 1 then -1 else 1
			local cap = {}
			for s = 1, 5 do
				local a2 = s / 6 * pi
				local across, out = cos(a2) * half, sin(a2) * half * side
				table.insert(cap, { x - dy * across + dx * out, y + dx * across + dy * out })
			end
			if i == 1 then
				table.remove(one, 1)
				for s = #cap, 1, -1 do
					table.insert(one, cap[s])
				end
				table.insert(one, { x - dy * half, y + dx * half })
			else
				for _, point in cap do
					table.insert(one, point)
				end
			end
		end
	end
	local out = {}
	for _, point in one do
		table.insert(out, point[1])
		table.insert(out, point[2])
	end
	for i = #two, 1, -1 do
		table.insert(out, two[i][1])
		table.insert(out, two[i][2])
	end
	return out
end

-- The outline of a closed path as an even line of its own: two paths, one inside the other.
function Brush.ring(path: { number }, width: number): { { number } }
	local n = #path // 2
	local outer, inner = table.create(n * 2), table.create(n * 2)
	local half = width / 2
	for i = 1, n do
		local p, q = (i - 2) % n + 1, i % n + 1
		local dx, dy = path[q * 2 - 1] - path[p * 2 - 1], path[q * 2] - path[p * 2]
		local size = max(sqrt(dx * dx + dy * dy), 1e-9)
		dx, dy = dx / size * half, dy / size * half
		local x, y = path[i * 2 - 1], path[i * 2]
		outer[i * 2 - 1], outer[i * 2] = x + dy, y - dx
		local back = n - i + 1
		inner[back * 2 - 1], inner[back * 2] = x - dy, y + dx
	end
	return { outer, inner }
end

function Brush:Stroke(points: { Any }, widths: any, paint: any, options: Any?): Any
	if type(widths) == "number" then
		widths = { widths, widths }
		for _ = 3, #points do
			table.insert(widths, widths[1])
		end
	end
	return self:Fill(Brush.ribbon(points, widths, 8), paint, options)
end

function Brush:Glow(
	u: number,
	v: number,
	ru: number,
	rv: number,
	colour: number,
	alpha: number,
	options: Any?
)
	local side, scale = self.side, self.scale
	local cx, cy, rx, ry = (u - self.left) * scale, (self.top - v) * scale, ru * scale, rv * scale
	local r, g, b = rgb(colour)
	local pixels = self.pixels
	local clip = options and options.inside
	for y = max(0, floor(cy - ry)), min(side - 1, ceil(cy + ry)) do
		for x = max(0, floor(cx - rx)), min(side - 1, ceil(cx + rx)) do
			local p, q = (x + 0.5 - cx) / rx, (y + 0.5 - cy) / ry
			local far = p * p + q * q
			if far < 1 then
				local share = (1 - far) * (1 - far) * alpha
				if clip then
					local kx, ky = x - clip.x, y - clip.y
					if kx < 0 or ky < 0 or kx >= clip.wide or ky >= clip.tall then
						continue
					end
					share *= buffer.readf32(clip.data, (ky * clip.row + kx) * 4)
				end
				local i = (y * side + x) * 4
				local or_, og, ob =
					buffer.readu8(pixels, i), buffer.readu8(pixels, i + 1), buffer.readu8(pixels, i + 2)
				buffer.writeu8(pixels, i, or_ + (r - or_) * share + 0.5)
				buffer.writeu8(pixels, i + 1, og + (g - og) * share + 0.5)
				buffer.writeu8(pixels, i + 2, ob + (b - ob) * share + 0.5)
			end
		end
	end
end

return Brush
