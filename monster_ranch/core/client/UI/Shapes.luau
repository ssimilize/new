--!strict
--[[
	Shapes: a tiny picture language for the icons and what turns it into pixels. Pure Luau.

	A picture is a list of parts, painted in order in a square from -50 to 50 (y down). Every part gets a thick
	outline, a shaded edge at the lower right, and one of three colours that the interface chooses later:
	  c = 1  the icon's own colour (default)     c = 2  the light second colour     c = 3  the colour of lines

		{ "disc", x, y, radius }                      { "box", x, y, width, height, round, degrees }
		{ "cap", x1, y1, x2, y2, radius }             { "line", { x, y, x, y, ... }, radius }
		{ "poly", { x, y, ... }, round }              { "blob", { x, y, ... } }   smooth through the points
		{ "arc", x, y, radius, from, to, half }       degrees, clockwise from the right
		{ "union", { part, part, ... } }              one outline around all of them
	Named options in the same table: c, line = false (no outline), flat = true (no shaded edge), cut = { part }
	(taken away from this one).

		Shapes.raster(parts, size, line) yields through the function `pause` between rows and returns three
		buffers of RGBA pixels, one per colour.
]]

local Shapes = {}

type Sdf = (number, number) -> number
type Compiled = {
	sdf: Sdf,
	x0: number,
	y0: number,
	x1: number,
	y1: number,
	colour: number,
	line: boolean,
	flat: boolean,
	cx: number,
	cy: number,
	rx: number,
	ry: number,
}

local function segment(px: number, py: number, ax: number, ay: number, bx: number, by: number): number
	local dx, dy = bx - ax, by - ay
	local ex, ey = px - ax, py - ay
	local h = math.clamp((ex * dx + ey * dy) / math.max(dx * dx + dy * dy, 1e-9), 0, 1)
	ex -= dx * h
	ey -= dy * h
	return math.sqrt(ex * ex + ey * ey)
end

-- A closed smooth curve through the points, as a polygon.
function Shapes.smooth(points: { number }, steps: number?): { number }
	local out = {}
	local count = #points // 2
	local each = steps or 4
	local function at(index: number): (number, number)
		local i = (index - 1) % count
		return points[i * 2 + 1], points[i * 2 + 2]
	end
	for index = 1, count do
		local x0, y0 = at(index - 1)
		local x1, y1 = at(index)
		local x2, y2 = at(index + 1)
		local x3, y3 = at(index + 2)
		for step = 0, each - 1 do
			local u = step / each
			local uu, uuu = u * u, u * u * u
			local a, b, c, d = -uuu + 2 * uu - u, 3 * uuu - 5 * uu + 2, -3 * uuu + 4 * uu + u, uuu - uu
			table.insert(out, (a * x0 + b * x1 + c * x2 + d * x3) / 2)
			table.insert(out, (a * y0 + b * y1 + c * y2 + d * y3) / 2)
		end
	end
	return out
end

-- A star with `count` points: outer and inner radius, first point upwards.
function Shapes.star(
	count: number,
	outer: number,
	inner: number,
	x: number?,
	y: number?,
	turn: number?
): { number }
	local out = {}
	for index = 0, count * 2 - 1 do
		local angle = math.rad((turn or 0) - 90 + index * 180 / count)
		local radius = if index % 2 == 0 then outer else inner
		table.insert(out, (x or 0) + math.cos(angle) * radius)
		table.insert(out, (y or 0) + math.sin(angle) * radius)
	end
	return out
end

local function bounds(points: { number }): (number, number, number, number)
	local x0, y0, x1, y1 = math.huge, math.huge, -math.huge, -math.huge
	for index = 1, #points, 2 do
		x0, x1 = math.min(x0, points[index]), math.max(x1, points[index])
		y0, y1 = math.min(y0, points[index + 1]), math.max(y1, points[index + 1])
	end
	return x0, y0, x1, y1
end

local function polygon(points: { number }, round: number): Sdf
	local count = #points
	return function(px, py)
		local best = math.huge
		local inside = false
		local ax, ay = points[count - 1], points[count]
		for index = 1, count, 2 do
			local bx, by = points[index], points[index + 1]
			local dx, dy = ax - bx, ay - by
			local ex, ey = px - bx, py - by
			local h = (ex * dx + ey * dy) / (dx * dx + dy * dy + 1e-9)
			h = if h < 0 then 0 elseif h > 1 then 1 else h
			local fx, fy = ex - dx * h, ey - dy * h
			local distance = fx * fx + fy * fy
			if distance < best then
				best = distance
			end
			if (by > py) ~= (ay > py) and px < dx * (py - by) / dy + bx then
				inside = not inside
			end
			ax, ay = bx, by
		end
		best = math.sqrt(best)
		return (if inside then -best else best) - round
	end
end

local KINDS: { [string]: (any) -> (Sdf, number, number, number, number) } = {}

function KINDS.disc(part)
	local x, y, r = part[2], part[3], part[4]
	return function(px, py)
		local dx, dy = px - x, py - y
		return math.sqrt(dx * dx + dy * dy) - r
	end,
		x - r,
		y - r,
		x + r,
		y + r
end

function KINDS.box(part)
	local x, y, w, h = part[2], part[3], part[4] / 2, part[5] / 2
	local r = math.min(part[6] or 0, w, h)
	local turn = math.rad(part[7] or 0)
	local cos, sin = math.cos(turn), math.sin(turn)
	local reachX = math.abs(cos) * w + math.abs(sin) * h
	local reachY = math.abs(sin) * w + math.abs(cos) * h
	return function(px, py)
		local dx, dy = px - x, py - y
		local qx = math.abs(dx * cos + dy * sin) - w + r
		local qy = math.abs(dy * cos - dx * sin) - h + r
		local ox, oy = math.max(qx, 0), math.max(qy, 0)
		return math.sqrt(ox * ox + oy * oy) + math.min(math.max(qx, qy), 0) - r
	end,
		x - reachX,
		y - reachY,
		x + reachX,
		y + reachY
end

function KINDS.cap(part)
	local ax, ay, bx, by, r = part[2], part[3], part[4], part[5], part[6]
	return function(px, py)
		return segment(px, py, ax, ay, bx, by) - r
	end,
		math.min(ax, bx) - r,
		math.min(ay, by) - r,
		math.max(ax, bx) + r,
		math.max(ay, by) + r
end

function KINDS.line(part)
	local points, r = part[2], part[3]
	local x0, y0, x1, y1 = bounds(points)
	return function(px, py)
		local best = math.huge
		for index = 1, #points - 3, 2 do
			best = math.min(
				best,
				segment(px, py, points[index], points[index + 1], points[index + 2], points[index + 3])
			)
		end
		return best - r
	end,
		x0 - r,
		y0 - r,
		x1 + r,
		y1 + r
end

function KINDS.poly(part)
	local points, round = part[2], part[3] or 0
	local x0, y0, x1, y1 = bounds(points)
	return polygon(points, round), x0 - round, y0 - round, x1 + round, y1 + round
end

function KINDS.blob(part)
	return KINDS.poly({ "poly", Shapes.smooth(part[2]), 0 })
end

function KINDS.arc(part)
	local x, y, radius, from, to, half = part[2], part[3], part[4], part[5], part[6], part[7]
	local points = {}
	local steps = math.max(3, math.ceil(math.abs(to - from) / 18))
	for step = 0, steps do
		local angle = math.rad(from + (to - from) * step / steps)
		table.insert(points, x + math.cos(angle) * radius)
		table.insert(points, y + math.sin(angle) * radius)
	end
	return KINDS.line({ "line", points, half })
end

function KINDS.union(part)
	local x0, y0, x1, y1 = math.huge, math.huge, -math.huge, -math.huge
	local list: { Sdf } = {}
	for _, inner in part[2] do
		local sdf, a, b, c, d = KINDS[inner[1]](inner)
		table.insert(list, sdf)
		x0, y0, x1, y1 = math.min(x0, a), math.min(y0, b), math.max(x1, c), math.max(y1, d)
	end
	return function(px, py)
		local best = math.huge
		for _, sdf in list do
			best = math.min(best, sdf(px, py))
		end
		return best
	end,
		x0,
		y0,
		x1,
		y1
end

local function compile(part: any): Compiled
	local kind = KINDS[part[1]]
	assert(kind, "Shapes: no part called " .. tostring(part[1]))
	local sdf, x0, y0, x1, y1 = kind(part)
	if part.cut then
		local solid, hole = sdf, KINDS[part.cut[1]](part.cut)
		sdf = function(px, py)
			return math.max(solid(px, py), -hole(px, py))
		end
	end
	return {
		sdf = sdf,
		x0 = x0,
		y0 = y0,
		x1 = x1,
		y1 = y1,
		colour = part.c or 1,
		line = part.line ~= false,
		flat = part.flat == true or part.c == 3,
		cx = (x0 + x1) / 2,
		cy = (y0 + y1) / 2,
		rx = math.max((x1 - x0) / 2, 1),
		ry = math.max((y1 - y0) / 2, 1),
	}
end

local SHADE = 0.8 -- how bright the shaded edge is
local BLOCK = 4

--[[
	Draws the parts into three square pictures of `size` pixels: own colour, second colour, lines. White pixels,
	grey where shaded, so ImageColor3 colours them. `line` is the width of the outline in the picture's units.
]]
function Shapes.raster(
	parts: { any },
	size: number,
	line: number,
	pause: (() -> ())?
): (buffer, buffer, buffer)
	local cells = size * size
	local cover = { table.create(cells, 0), table.create(cells, 0), table.create(cells, 0) }
	local tone = { table.create(cells, 1), table.create(cells, 1) }
	local span = 100 + 2 * line + 2 -- a little air for the outline
	local unit = span / size
	local scale = 1 / unit
	for _, raw in parts do
		local part = compile(raw)
		local reach = (if part.line then line else 0) + unit
		local fromX = math.max(0, math.floor((part.x0 - reach) * scale + size / 2))
		local toX = math.min(size - 1, math.ceil((part.x1 + reach) * scale + size / 2))
		local fromY = math.max(0, math.floor((part.y0 - reach) * scale + size / 2))
		local toY = math.min(size - 1, math.ceil((part.y1 + reach) * scale + size / 2))
		local sdf, colour, ink = part.sdf, part.colour, cover[3]
		local band = math.min(part.rx, part.ry) * 0.42
		local main, tones = cover[colour], tone[colour]
		-- Most squares of BLOCK pixels lie wholly outside or deep inside: one distance settles all of them.
		local corner = BLOCK * unit * 0.75
		local deep = -(if part.flat or colour == 3 then 0 else band) - corner - unit
		for top = fromY, toY, BLOCK do
			for left = fromX, toX, BLOCK do
				local middle = sdf((left + BLOCK / 2 - size / 2) * unit, (top + BLOCK / 2 - size / 2) * unit)
				if middle > reach + corner then
					continue
				end
				local solid = middle < deep
				for row = top, math.min(top + BLOCK - 1, toY) do
					local y = (row + 0.5 - size / 2) * unit
					for column = left, math.min(left + BLOCK - 1, toX) do
						local cell = row * size + column + 1
						local x, distance, inside = 0, -1, 1
						if not solid then
							x = (column + 0.5 - size / 2) * unit
							distance = sdf(x, y)
							if distance >= reach then
								continue
							end
							if part.line then
								local around = math.clamp((line - distance) * scale + 0.5, 0, 1)
								ink[cell] += (1 - ink[cell]) * around
							end
							inside = math.clamp(0.5 - distance * scale, 0, 1)
						end
						if inside > 0 then
							main[cell] += (1 - main[cell]) * inside
							for index = colour + 1, 3 do
								cover[index][cell] *= 1 - inside -- what lies above it is painted over
							end
							if tones then
								local shade = 1
								if not solid and not part.flat then
									local side = ((x - part.cx) / part.rx * 0.55 + (y - part.cy) / part.ry)
										/ 1.15
									local depth = band * math.clamp(side, 0, 1)
									shade = 1
										- (1 - SHADE) * math.clamp((distance + depth) * scale + 0.5, 0, 1)
								end
								tones[cell] += (shade - tones[cell]) * inside
							end
						end
					end
				end
			end
			if pause then
				pause()
			end
		end
	end
	local out: { buffer } = {}
	for index = 1, 3 do
		local pixels = buffer.create(cells * 4)
		local list, grey = cover[index], tone[index]
		for cell = 1, cells do
			local at = (cell - 1) * 4
			local white = if grey then math.floor(grey[cell] * 255 + 0.5) else 255
			buffer.writeu8(pixels, at, white)
			buffer.writeu8(pixels, at + 1, white)
			buffer.writeu8(pixels, at + 2, white)
			buffer.writeu8(pixels, at + 3, math.floor(list[cell] * 255 + 0.5))
		end
		out[index] = pixels
		if pause then
			pause()
		end
	end
	return out[1], out[2], out[3]
end

return Shapes
