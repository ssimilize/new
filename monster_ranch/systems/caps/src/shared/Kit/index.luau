--[[
	Caps, recipes: one nightcap, sewn by hand, in pieces that take a colour of their own (Kit:Put { colour = ... } multiplies what is
	painted, so everything here is nearly white).

	  caps/cap        the cloth: a long soft cap that hangs over to +x. 1 = the head it sits on is 2 wide; it stands on the origin, front +z
	  caps/trim       its knitted roll, the woolly ball at the tip and a patch
	  caps/<band>     felt sewn onto the cloth, one for each of Rules.Bands
	  caps/bow        a bow for the thread it hangs on, 1 wide, thread along y

	The cloth is made standing upright (height s, angle round it) and then bent over (droop), the felt the same way, so it always lies on it.
]]

local WOOL, FELT = 0xFFFFFF, 0xFFFFFF
local LONG = 3.3 -- from the roll to the tip, along the middle
local TAU = 2 * math.pi

-- How wide it is at height s: full over the roll, soft folds where it bends, thin at the tip.
local function wide(s: number): number
	local t = math.clamp(s / LONG, 0, 1)
	local body = 1.02 * (1 - t) ^ 0.82 + 0.17 * t + 0.11 * math.sin(math.min(1, t * 2.6) * math.pi)
	return body * (1 + 0.05 * math.sin(s * 7.5) * math.sin(t * math.pi))
end

-- Upright -> bent over. The middle runs up, over to the side and down.
local STEPS = 66
local middle: { { number } } = {}
do
	local x, y = 0, 0
	for n = 0, STEPS + 12 do
		local s = n / STEPS * LONG
		local t = math.clamp((s - 0.45) / 2.3, 0, 1)
		local lean = math.rad(158) * t * t * (3 - 2 * t)
		middle[n + 1] = { x, y, lean }
		x += math.sin(lean) * LONG / STEPS
		y += math.cos(lean) * LONG / STEPS
	end
end

local function droop(x: number, y: number, z: number): (number, number, number)
	if y <= 0 then
		return x, y, z
	end
	local at = math.min(y / LONG * STEPS, #middle - 1.001)
	local n = math.floor(at)
	local a, b, f = middle[n + 1], middle[n + 2], at - n
	local cx, cy, lean = a[1] + (b[1] - a[1]) * f, a[2] + (b[2] - a[2]) * f, a[3] + (b[3] - a[3]) * f
	return cx + x * math.cos(lean), cy - x * math.sin(lean), z + 0.12 * math.sin(y * 1.4)
end

local function cloth(Shape: any, sides: number, rings: number): any
	local line = { { 0, -0.05 } }
	for n = 0, rings do
		local s = n / rings * LONG
		table.insert(line, { wide(s), s })
	end
	table.insert(line, { 0, LONG + 0.05 })
	return Shape.lathe(line, { sides = sides, colour = WOOL }):Soft(180)
end

-- ─── What is sewn on ─────────────────────────────────────────────────────────────────

local function hypot(x: number, y: number): number
	return math.sqrt(x * x + y * y)
end

-- One figure, around its own middle, half as wide as 1: above 0 inside.
local FIGURES: { [string]: (number, number) -> number } = {
	dots = function(u, v)
		return 0.3 - hypot(u, v)
	end,
	rings = function(u, v)
		return 0.1 - math.abs(hypot(u, v) - 0.26)
	end,
	drops = function(u, v)
		local w = v + 0.08
		return 0.27 - hypot(u * (1 + math.max(0, w) * 2.6), if w > 0 then w * 0.62 else w)
	end,
	paws = function(u, v)
		local best = 0.21 - hypot(u, (v + 0.12) * 1.15)
		for toe = -1, 1 do
			best = math.max(best, 0.1 - hypot(u - toe * 0.23, v - 0.2 + math.abs(toe) * 0.09))
		end
		return best
	end,
	hearts = function(u, v)
		local x, y = u / 0.36, (v + 0.02) / 0.36
		return -((x * x + y * y - 0.72) ^ 3 - 1.5 * x * x * y * y * y)
	end,
	stars = function(u, v)
		local a = math.atan2(u, v)
		return 0.27 + 0.1 * math.cos(5 * a) - hypot(u, v)
	end,
	moons = function(u, v)
		return math.min(0.33 - hypot(u, v), hypot(u - 0.17, v - 0.08) - 0.25)
	end,
}

-- Lines that run round it. angle, height s -> above 0 inside.
local LINES: { [string]: (number, number) -> number } = {
	stripes = function(_, s)
		return math.sin((s - 0.12) * TAU / 0.78) - 0.15
	end,
	twist = function(a, s)
		return math.sin(a * 2 + s * 4.4) - 0.2
	end,
	zigzag = function(a, s)
		local saw = math.abs((a * 6 / TAU) % 1 - 0.5) * 0.62
		return 0.13 - math.abs((s - saw - 0.05) % 0.74 - 0.37)
	end,
	waves = function(a, s)
		return 0.13 - math.abs((s - 0.11 * math.sin(a * 5) - 0.05) % 0.7 - 0.35)
	end,
	checks = function(a, s)
		return math.sin(a * 4) * math.sin((s - 0.1) * TAU / 1.0) - 0.04
	end,
	quilt = function(a, s)
		local one, two = (a * 6 / TAU + s * 1.25) % 1, (a * 6 / TAU - s * 1.25) % 1
		return 0.1 - math.min(math.abs(one - 0.5), math.abs(two - 0.5))
	end,
}

local ROWS = { 0.62, 1.32, 1.98, 2.56 } -- heights of the figures; the higher up, the fewer and the smaller

local function field(band: string): (number, number, number) -> number
	local line, figure = LINES[band], FIGURES[band]
	return function(x, s, z)
		if s < 0.02 or s > LONG - 0.12 then
			return -1
		end
		local a = math.atan2(x, z)
		if line then
			return line(a, s)
		end
		local best = -1
		for n, row in ROWS do
			local size = 0.82 - 0.1 * n
			local many = math.max(3, math.floor(TAU * wide(row) / (size * 1.12)))
			local turn = (a / TAU * many + n % 2 * 0.5) % 1 - 0.5
			best = math.max(best, figure(turn * TAU * wide(row) / many / size, (s - row) / size))
		end
		return best
	end
end

-- Only the triangles that wear this colour: the felt without the cloth.
local MARK = 0x123456
local function only(Shape: any, shape: any): any
	local out, to = Shape.new(), {}
	local owner = out:Part("ball")
	for t = 1, #shape.f // 3 do
		if shape.c[t * 3] == MARK then
			local corner = {}
			for i = 1, 3 do
				local v = shape.f[t * 3 - 3 + i]
				to[v] = to[v] or out:Vertex(shape.x[v], shape.y[v], shape.z[v])
				corner[i] = to[v]
			end
			out:Triangle(corner[1], corner[2], corner[3], FELT, 0.5, owner)
		end
	end
	return out:Touch()
end

local function sewn(band: string): (any) -> any
	return function(make)
		local Shape, Craft = make.Shape, make.Craft
		local felt = cloth(Shape, 24, 20):Inflate(0.012)
		felt:Raise(field(band), 0.045, { colour = MARK, side = MARK })
		felt = only(Shape, felt):Warp(droop):Soft(60)
		-- The same side of it lies in the shade as of the cloth (Craft.toon).
		local light = Shape.LIGHT
		felt:Split(
			function(_, _, _, nx, ny, nz)
				return nx * light[1] + ny * light[2] + nz * light[3] - 0.1
			end,
			nil,
			function(_, _, _, _, _, _, colour)
				return Shape.Colour.dark(colour, 0.2)
			end
		)
		return { Craft.piece(felt:Calm(0.8), "SmoothPlastic") }
	end
end

-- ─── The pieces ──────────────────────────────────────────────────────────────────────

local recipes: { [string]: any } = {
	["caps/cap"] = function(make)
		return make.Craft.toon(
			cloth(make.Shape, 24, 20):Warp(droop),
			{ unit = 2.4, line = 0.045, strokes = 0, shine = false, shade = 0.3 }
		)
	end,
	["caps/trim"] = function(make)
		local Shape = make.Shape
		-- A fat knitted roll, not quite level: eight soft swellings with five points each, so that none of them has a corner.
		local AROUND, RIBS = 40, 8
		local ring = {}
		for n = 0, AROUND - 1 do
			local a = n / AROUND * TAU
			table.insert(ring, { math.sin(a) * 1.03, 0.03 * math.sin(a * 3), math.cos(a) * 1.03 })
		end
		local all = Shape.tube(ring, function(share)
			return 0.27 + 0.022 * math.cos(share * TAU * RIBS)
		end, { sides = 7, smooth = 1, closed = true, colour = WOOL })
		-- The ball at the tip: round, with the dents of wound wool.
		local tx, ty, tz = droop(0, LONG + 0.22, 0)
		local ball = Shape.ball(0.96, 4):Paint(WOOL):Warp(function(x, y, z)
			local wound = 1 + 0.05 * math.sin(x * 9 + y * 5) * math.cos(z * 9 - y * 4)
			return x * wound, y * wound, z * wound
		end)
		all:Add(ball, tx, ty, tz)
		-- Its own shade, along the soft normals: that of Craft.toon follows the dents and shows every facet.
		local light = Shape.LIGHT
		all:Soft(180):Split(
			function(_, _, _, nx, ny, nz)
				return nx * light[1] + ny * light[2] + nz * light[3] - 0.05
			end,
			nil,
			function(_, _, _, _, _, _, colour)
				return Shape.Colour.dark(colour, 0.2)
			end
		)
		return make.Craft.toon(all, { unit = 2.4, line = 0.045, strokes = 0, shine = false, level = -9 })
	end,
	["caps/bow"] = function(make)
		local Shape = make.Shape
		local bow = Shape.ball(Vector3.new(0.3, 0.34, 0.3), 2):Paint(WOOL)
		for side = -1, 1, 2 do
			bow:Add(
				Shape.ball(Vector3.new(0.52, 0.56, 0.26), 2):Paint(WOOL):Turn(0, 0, side * 18),
				side * 0.34,
				0.02,
				0
			)
		end
		return make.Craft.toon(bow, { unit = 1, line = 0.035, strokes = 0, shine = false, shade = 0.25 })
	end,
}
for _, band in { "stripes", "twist", "zigzag", "waves", "checks", "quilt" } do
	recipes["caps/" .. band] = sewn(band)
end
for band in FIGURES do
	recipes["caps/" .. band] = sewn(band)
end

return recipes
