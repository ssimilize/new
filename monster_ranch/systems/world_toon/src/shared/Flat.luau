--[[
	Flat: things drawn on the ground, water, roads and rails, as one skin without overlaps: from one side to the other a row
	of stripes, each with its own colour. A helper of the recipes in Kit/. `Shape` comes from `make`.

		Flat.ribbon(Shape, points, stripes, y)
			points    { { x, z, half } }: the middle line and half the width there
			stripes   { { to, colour } } from the left edge (-1) to the right one (1); `to` where each ends
		Flat.arc(radius, from, to, steps, half, wave?)   points on a circle around the map; angles in radians
		Flat.dash(Shape, points, share, first, last, thick, colour, y)   a stroke along the line, `share` of the way to its edge
]]

type Any = any

local Flat = {}

local function sides(points: Any, index: number): (number, number)
	local a, b = points[math.max(1, index - 1)], points[math.min(#points, index + 1)]
	local dx, dz = b[1] - a[1], b[2] - a[2]
	local long = math.max(1e-6, math.sqrt(dx * dx + dz * dz))
	return -dz / long, dx / long -- to the right of the line, seen from above with x to the right and z down
end

function Flat.ribbon(Shape: Any, points: Any, stripes: Any, y: number): Any
	local out = Shape.new()
	local rows = {}
	for index, p in points do
		local nx, nz = sides(points, index)
		local row, at = {}, -1
		for k = 0, #stripes do
			if k > 0 then
				at = stripes[k][1]
			end
			local w = at * p[3]
			row[k] = out:Vertex(p[1] + nx * w, y, p[2] + nz * w)
		end
		rows[index] = row
	end
	for index = 1, #points - 1 do
		for k, stripe in stripes do
			local a, b = rows[index], rows[index + 1]
			out:Quad(a[k - 1], a[k], b[k], b[k - 1], Shape.Colour.of(stripe[2]), -1, 0)
		end
	end
	return out:Calm(0.6)
end

function Flat.arc(radius: number, from: number, to: number, steps: number, half: number, wave: Any?): Any
	local points = {}
	for i = 0, steps do
		local a = from + (to - from) * i / steps
		local r = radius + if wave then wave(a) else 0
		points[i + 1] = { math.cos(a) * r, math.sin(a) * r, half }
	end
	return points
end

function Flat.dash(
	Shape: Any,
	points: Any,
	share: number,
	first: number,
	last: number,
	thick: number,
	colour: any,
	y: number
): Any
	local list = {}
	for index = first, last do
		local p = points[index]
		local nx, nz = sides(points, index)
		local thin = math.sin((index - first + 0.35) / (last - first + 0.7) * math.pi)
		table.insert(list, { p[1] + nx * share * p[3], p[2] + nz * share * p[3], thick * thin })
	end
	return Flat.ribbon(Shape, list, { { 1, colour } }, y)
end

return Flat
