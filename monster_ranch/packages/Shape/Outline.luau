--!optimize 2
--[[
	Outline: flat closed lines for Shape.slab, as a list of { x, y }, counter-clockwise.

		Outline.circle(radius, points)            Outline.rect(width, height, corner radius, steps)
		Outline.star(points, outer, inner, round) round 0..1 softens tips and notches
		Outline.heart(size)   Outline.leaf(length, width)   Outline.drop(size)   Outline.crescent(radius, bite)
		Outline.cloud(width, height, bumps, seed) Outline.gear(teeth, outer, inner)
		Outline.smooth(list, steps)               a soft line through a few points of your own
]]

local Outline = {}

export type Line = { { number } }

local TAU = 2 * math.pi

function Outline.circle(radius: number, points: number?): Line
	local count = points or 20
	local line = {}
	for index = 1, count do
		local angle = (index - 1) / count * TAU
		line[index] = { math.cos(angle) * radius, math.sin(angle) * radius }
	end
	return line
end

function Outline.rect(width: number, height: number, corner: number?, steps: number?): Line
	local r = math.min(corner or 0, width / 2, height / 2)
	local x, y = width / 2 - r, height / 2 - r
	if r <= 0 then
		return { { -x, -y }, { x, -y }, { x, y }, { -x, y } }
	end
	local count = steps or 3
	local line = {}
	for side = 0, 3 do
		local cx = if side == 0 or side == 3 then x else -x
		local cy = if side < 2 then y else -y
		for step = 0, count do
			local angle = (side + step / count) * TAU / 4
			table.insert(line, { cx + math.cos(angle) * r, cy + math.sin(angle) * r })
		end
	end
	return line
end

-- Closed Catmull-Rom through the points.
function Outline.smooth(list: Line, steps: number?): Line
	local count, n = steps or 4, #list
	local line = {}
	for index = 1, n do
		local a, b = list[(index - 2) % n + 1], list[index]
		local c, d = list[index % n + 1], list[(index + 1) % n + 1]
		for step = 0, count - 1 do
			local t = step / count
			local t2, t3 = t * t, t * t * t
			local point = {}
			for axis = 1, 2 do
				point[axis] = b[axis]
					+ (c[axis] - a[axis]) / 2 * t
					+ (a[axis] - 2.5 * b[axis] + 2 * c[axis] - d[axis] / 2) * t2
					+ ((d[axis] - a[axis]) / 2 + 1.5 * (b[axis] - c[axis])) * t3
			end
			table.insert(line, point)
		end
	end
	return line
end

function Outline.star(points: number, outer: number, inner: number, round: number?): Line
	local soft = round or 0
	local line = {}
	for index = 0, points * 2 - 1 do
		local radius = if index % 2 == 0 then outer else inner
		local angle = index / (points * 2) * TAU + TAU / 4
		table.insert(line, { math.cos(angle) * radius, math.sin(angle) * radius })
	end
	if soft <= 0 then
		return line
	end
	-- Every corner becomes three points on a small curve.
	local n, out = #line, {}
	for index = 1, n do
		local a, b, c = line[(index - 2) % n + 1], line[index], line[index % n + 1]
		local cut = soft * 0.42
		local fromX, fromY = b[1] + (a[1] - b[1]) * cut, b[2] + (a[2] - b[2]) * cut
		local toX, toY = b[1] + (c[1] - b[1]) * cut, b[2] + (c[2] - b[2]) * cut
		table.insert(out, { fromX, fromY })
		table.insert(out, { (fromX + toX) / 4 + b[1] / 2, (fromY + toY) / 4 + b[2] / 2 })
		table.insert(out, { toX, toY })
	end
	return out
end

function Outline.heart(size: number, points: number?): Line
	local count = points or 22
	local line = {}
	for index = 0, count - 1 do
		local a = index / count * TAU + TAU / 4
		-- A circle pinched above and drawn out below.
		local x = math.cos(a)
		local y = math.sin(a)
		local dent = math.exp(-(x * 3.2) ^ 2)
		y = if y > 0 then y * (1 - 0.62 * dent) else y * 1.18 - 0.06 * dent
		x *= if y > 0 then 1 else 1 - 0.42 * y * y
		table.insert(line, { x * size / 2, (y + 0.08) * size / 2 })
	end
	return line
end

function Outline.leaf(length: number, width: number, points: number?): Line
	local count = math.max(points or 7, 2) -- with one step it would have no width
	local line = {}
	for index = 0, count do
		local t = index / count
		table.insert(line, { math.sin(t * math.pi) ^ 0.8 * (1 - t * 0.35) * width / 2, t * length })
	end
	for index = count - 1, 1, -1 do
		local t = index / count
		table.insert(line, { -math.sin(t * math.pi) ^ 0.8 * (1 - t * 0.35) * width / 2, t * length })
	end
	return line
end

function Outline.drop(size: number, points: number?): Line
	local count = points or 16
	local line = {}
	for index = 0, count - 1 do
		local a = index / count * TAU + TAU / 4
		local y = math.sin(a)
		local pinch = if y > 0 then (1 - y) ^ 0.75 else 1
		table.insert(line, { math.cos(a) * pinch * size / 2, (if y > 0 then y * 1.5 else y) * size / 2 })
	end
	return line
end

function Outline.crescent(radius: number, bite: number?, points: number?): Line
	local count = points or 11
	local depth = bite or 0.55
	local line = {}
	local open = 1.05 -- radians from the middle of the mouth to a tip
	for index = 0, count do
		local a = open + index / count * (TAU - 2 * open)
		table.insert(line, { math.cos(a) * radius, math.sin(a) * radius })
	end
	local tipX, tipY = math.cos(open) * radius, math.sin(open) * radius
	for index = count - 1, 1, -1 do
		local v = 1 - 2 * index / count
		table.insert(line, { tipX - (radius * (1 - depth) + tipX) * math.sqrt(1 - v * v), tipY * v })
	end
	return line
end

function Outline.gear(teeth: number, outer: number, inner: number): Line
	local line = {}
	for index = 0, teeth - 1 do
		for corner, share in { 0.05, 0.18, 0.45, 0.58 } do
			local angle = (index + share) / teeth * TAU
			local radius = if corner == 2 or corner == 3 then outer else inner
			table.insert(line, { math.cos(angle) * radius, math.sin(angle) * radius })
		end
	end
	return line
end

-- Nearly flat below, with round bumps of different size above, around the middle.
function Outline.cloud(width: number, height: number, bumps: number?, seed: number?): Line
	local count, s = bumps or 4, (seed or 1) * 7.13
	local balls = { { 0, height * 0.02, height * 0.36 } }
	for index = 0, count - 1 do
		local u = index / math.max(count - 1, 1) * 2 - 1
		local arch = math.sqrt(1 - 0.92 * u * u)
		local r = height * (0.2 + 0.13 * arch) * (1 + 0.35 * math.noise(index * 1.7 + 0.3, s))
		table.insert(balls, { u * (width / 2 - r), height * (0.24 * arch - 0.17 * math.abs(u)), r })
	end
	for _, side in { -1, 1 } do
		table.insert(balls, { side * width * 0.2, -height * 0.16, height * 0.24 })
	end
	-- From the middle outwards to the farthest ball; more points than corners, so the notches stay sharp.
	local line = {}
	local points = count * 8 + 8
	for i = 0, points - 1 do
		local angle = i / points * TAU
		local c, d = math.cos(angle), math.sin(angle)
		local far = height * 0.2
		for _, ball in balls do
			local along = c * ball[1] + d * ball[2]
			local room = along * along + ball[3] ^ 2 - ball[1] ^ 2 - ball[2] ^ 2
			if room > 0 then
				far = math.max(far, along + math.sqrt(room))
			end
		end
		line[i + 1] = { c * far, math.max(d * far, -height * 0.4) }
	end
	return line
end

return Outline
